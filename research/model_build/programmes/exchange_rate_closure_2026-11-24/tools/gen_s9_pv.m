% gen_s9_pv.m -- PROGRAMME SW stage S9 (2026-11-26): R0 belief-forecast literals for the comparator exchange-rate options, from the reference's
% belief companion by archive/aux/build_pv_var.m's own construction, run in a SCRATCH copy (nothing under archive/ changes).
% CONTROLS first: the live joint's stored AU_PV_I_UIP (0.08*e_i'(I-0.92*Phi)^-1*Phi) and AU_PV_PID (0.08*e_pd'(I-0.92*Phi)^-1*Phi^2) literals are
% recomputed, with the full companion and with the three anchors removed, and must match to 1e-9 (the second validates the anchor-free companion
% the undiscounted sums need: (I - Phi) is singular with the near-unit-root anchors in).
% NEW (dd names, unit bridges as the stored literals): FR-BDF's undiscounted sums of the expected rate-gap spread and of the expected inflation-gap
% differential, on last quarter's states and on this quarter's (FR-BDF 2026, t|t); ECB-BASE's ten-year expected inflation, discounted at R0's own
% ten-year kappa 0.97 like AU_PV_I. Output: s9_literals.txt (one 'NAME = expr' line each).
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare aux_consumption.mod nograph nolog
[A0, ~, AR, ~] = get_companion_matrix('esat_consumption', 'var');
names = cellfun(@(x) strtrim(char(x)), M_.var.esat_consumption.list_of_variables_in_companion_var, 'UniformOutput', false);
k = numel(names); if ndims(AR) == 3, AR1 = AR(:,:,1); else, AR1 = AR; end; AR1 = AR1(1:k,1:k); if isempty(A0), A0 = eye(k); end
Phi = A0(1:k,1:k) \ AR1; idx = @(nm) find(strcmp(names, nm), 1);
ai = cellfun(idx, {'ibar','pibar_au','pibar_us'}); keep = setdiff(1:k, ai);
Phia = Phi; Phia(ai,:) = 0; Phia(:,ai) = 0;
fprintf('companion %d states; max|eig| full %.6f, anchor-free %.6f; gap rows loading on anchors: %.3e\n', k, max(abs(eig(Phi))), ...
        max(abs(eig(Phia))), max(max(abs(Phi(keep, ai)))));
% the dd translation of each companion state (lagged form), from the stored literals' names and unit bridges
map = containers.Map( ...
 {'g_gap','s_gap','s_gap_lag','yhat_nm','q_m_gap','yhat_nmk_gap','yhat_dw_gap','i_gap','pi_au_gap','u_gap','yhat_us','pi_us_gap','pi_m','dln_pcom'}, ...
 {'AU_BS_G_GAP(-1)','AU_BS_S_GAP(-1)/100','AU_BS_S_GAP_LAG(-1)/100','AU_BS_YHAT_NM(-1)','AU_BS_QM_GAP(-1)','AU_BS_YHAT_NMK_GAP(-1)', ...
  'AU_BS_YHAT_DW_GAP(-1)','AU_I_GAP(-1)','AU_BS_PI_GAP(-1)','AU_BS_U_GAP(-1)/100','AU_BS_YHAT_US(-1)/100','AU_PI_US_GAP(-1)', ...
  '(AU_PI_M(-1)-au_pi_ss)','100*AU_DPCOM(-1)'});
e = @(nm) full(sparse(idx(nm), 1, 1, k, 1));
e_i = e('i_gap'); e_pd = e('pi_au_gap') - e('pi_us_gap'); e_pi = e('pi_au_gap');
e_us = 0.5*e('pi_us_gap') + 0.5*e('yhat_us');   % the reference's US rule (build_pv_var.m:69-72)
% ---- CONTROLS against the stored literals (domestic terms; the US leg of AU_PV_I_UIP was rewritten by row UIP and is not compared)
st_uip = struct('g_gap',0.253693928187,'s_gap',0.010729372277,'s_gap_lag',-0.038491623043,'yhat_nm',2.049440936593,'q_m_gap',0.055964094429, ...
    'yhat_nmk_gap',0.068317768005,'yhat_dw_gap',0.114143322430,'i_gap',0.432276770508,'pi_au_gap',0.034114627263,'u_gap',-7.892865301408, ...
    'pi_m',0.000762089630,'dln_pcom',0.000232911872);
st_pid = struct('g_gap',0.071562680483,'s_gap',0.040101634678,'s_gap_lag',-0.143864614406,'yhat_nm',0.652924298682,'q_m_gap',0.115550508608, ...
    'yhat_nmk_gap',0.054426004609,'yhat_dw_gap',0.385315463554,'i_gap',-0.023401214297,'pi_au_gap',0.010569995831,'u_gap',0.355721859695, ...
    'yhat_us',0.095586534056,'pi_us_gap',-0.085398297156,'pi_m',0.001170092152,'dln_pcom',0.000453129969);
for P = {Phi, Phia}
    Pm = P{1};
    h1 = 0.08*(e_i'/(eye(k) - 0.92*Pm))*Pm; h1(ai) = 0;
    h2 = 0.08*(e_pd'/(eye(k) - 0.92*Pm))*Pm^2; h2(ai) = 0;
    d1 = cellfun(@(f) abs(h1(idx(f)) - st_uip.(f)), fieldnames(st_uip)); d2 = cellfun(@(f) abs(h2(idx(f)) - st_pid.(f)), fieldnames(st_pid));
    fprintf('CONTROL (%s): AU_PV_I_UIP max |diff| %.2e over %d terms; AU_PV_PID max |diff| %.2e over %d terms\n', ...
            ternary(isequal(Pm, Phi), 'full companion', 'anchor-free'), max(d1), numel(d1), max(d2), numel(d2));
    assert(max(d1) < 1e-9 && max(d2) < 1e-9, 'gen_s9_pv: a CONTROL failed: the companion or the name map is not the one the stored literals were built from');
    un = setdiff(names(abs(h1) > 1e-12 | abs(h2) > 1e-12), keys(map));
    for u = un(:)', fprintf('   unmapped %-14s h_uip %+.6e  h_pid %+.6e\n', u{1}, h1(idx(u{1})), h2(idx(u{1}))); end
end
% ---- NEW literals, on the anchor-free companion (validated above)
IA = inv(eye(k) - Phia);
L = struct();
L.FRBDF_I    = lit(e_i'*IA*Phia,          names, map, false);   % sum_{j>=0} E_{t-1} i_gap(t+j)
L.FRBDF_IUS  = lit(e_us'*(IA - eye(k)),   names, map, false);   % sum_{j>=1} E_{t-1} us gap(t+j), the US leg's expected part
L.FRBDF_P    = lit(e_pd'*IA*Phia^2,       names, map, false);   % sum_{j>=0} E_{t-1} (pi_au - pi_us)(t+j+1), ex-ante
L.FRBDF_I_TT = lit(e_i'*IA,               names, map, true);    % sum_{j>=0} E_t i_gap(t+j): this quarter's states (FR-BDF 2026)
L.FRBDF_IUS_TT = lit(e_us'*IA,            names, map, true);    % sum_{j>=1} E_t us gap(t+j) = e_us'*Phi^(j-1)*z(t)
L.FRBDF_P_TT = lit(e_pd'*IA*Phia,         names, map, true);    % sum_{j>=0} E_t (pi_au - pi_us)(t+j+1)
L.ECB_PI10   = lit(0.03*(e_pi'/(eye(k) - 0.97*Phia))*Phia^2, names, map, false);   % R0's ten-year expected inflation gap, kappa 0.97 like AU_PV_I
fid = fopen('s9_literals.txt', 'w'); fn = fieldnames(L);
for j = 1:numel(fn), fprintf(fid, '%s = %s\n', fn{j}, L.(fn{j})); fprintf('%s : %d terms\n', fn{j}, numel(strfind(L.(fn{j}), '*'))); end
fclose(fid);
fprintf('sum of the undiscounted rate weights on i_gap(-1): %.4f (against 0.432/0.08 = %.4f discounted)\n', e_i'*IA*Phia*e_i, 0.432276770508/0.08);
fprintf('GEN S9 PV: DONE\n');

function s = lit(h, names, map, current)
% a dd expression from a 1 x k loading row; current = true reads this quarter's states (drops every '(-1)')
terms = {};
for j = 1:numel(h)
    if abs(h(j)) <= 1e-12, continue, end
    if strcmp(names{j}, 'piQ'), fprintf('   (piQ dropped, as the stored dd literals do: loading %+.3e)\n', h(j)); continue, end
    assert(isKey(map, names{j}), 'gen_s9_pv: no dd name for the state %s (loading %.3e)', names{j}, h(j));
    x = map(names{j}); if current, x = strrep(x, '(-1)', ''); end
    terms{end+1} = sprintf('%+.12f*%s', h(j), x); %#ok<AGROW>
end
s = strjoin(terms, '');
if startsWith(s, '+'), s = s(2:end); end
end

function r = ternary(c, a, b), if c, r = a; else, r = b; end, end
