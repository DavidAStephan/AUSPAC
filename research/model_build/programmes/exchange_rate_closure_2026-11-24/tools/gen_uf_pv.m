% gen_uf_pv.m -- PROGRAMME SW stage S11, ROW UF (2026-11-26): the R0 belief-forecast literal of the DISCOUNTED expected real short-rate spread,
% SUM_b(t) = sum_{j>=0} 0.92^j E_t[ (i - i*)(t+j) - (pi - pi*)(t+j+1) ], on THIS quarter's states, from the reference's belief companion by
% archive/aux/build_pv_var.m's own construction, run in a SCRATCH copy (tools/gen_s9_pv.m's setting; nothing under archive/ changes).
% WHY DISCOUNTED (evidence/UF3_pf_gates.txt): the forward regimes' model-consistent UNDISCOUNTED sum failed forward walls W1 (the grown no-shock
% solve diverged) and W3e (the horizon witness moved 0.78): it accumulates any spread that is not exactly zero over the whole horizon (on the
% forward no-shock path it starts at +76.6). The discount is the model's own UIP discount, beta_uip 0.92 (archive/au_pac.mod:1293, the same
% 0.92 the stored AU_PV_I_UIP / AU_PV_PID literals use), so R0's literal and the forward recursion AU_PV_FRB = x + 0.92*AU_PV_FRB(+1) are
% the same object under two expectation formations.
% CONTROLS first (as gen_s9_pv.m): the stored AU_PV_I_UIP and AU_PV_PID literals recomputed to 1e-9, full and anchor-free companion; and the
% undiscounted TT literals of stage S9 reproduced at beta = 1 (evidence/S9_r0_literals.txt). Output: uf_literals.txt.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare aux_consumption.mod nograph nolog
[A0, ~, AR, ~] = get_companion_matrix('esat_consumption', 'var');
names = cellfun(@(x) strtrim(char(x)), M_.var.esat_consumption.list_of_variables_in_companion_var, 'UniformOutput', false);
k = numel(names); if ndims(AR) == 3, AR1 = AR(:,:,1); else, AR1 = AR; end; AR1 = AR1(1:k,1:k); if isempty(A0), A0 = eye(k); end
Phi = A0(1:k,1:k) \ AR1; idx = @(nm) find(strcmp(names, nm), 1);
ai = cellfun(idx, {'ibar','pibar_au','pibar_us'});
Phia = Phi; Phia(ai,:) = 0; Phia(:,ai) = 0;
map = containers.Map( ...
 {'g_gap','s_gap','s_gap_lag','yhat_nm','q_m_gap','yhat_nmk_gap','yhat_dw_gap','i_gap','pi_au_gap','u_gap','yhat_us','pi_us_gap','pi_m','dln_pcom'}, ...
 {'AU_BS_G_GAP','AU_BS_S_GAP/100','AU_BS_S_GAP_LAG/100','AU_BS_YHAT_NM','AU_BS_QM_GAP','AU_BS_YHAT_NMK_GAP', ...
  'AU_BS_YHAT_DW_GAP','AU_I_GAP','AU_BS_PI_GAP','AU_BS_U_GAP/100','AU_BS_YHAT_US/100','AU_PI_US_GAP', ...
  '(AU_PI_M-au_pi_ss)','100*AU_DPCOM'});
e = @(nm) full(sparse(idx(nm), 1, 1, k, 1));
e_i = e('i_gap'); e_pd = e('pi_au_gap') - e('pi_us_gap');
e_us = 0.5*e('pi_us_gap') + 0.5*e('yhat_us');   % the reference's US rule (build_pv_var.m:69-72)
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
    fprintf('CONTROL: AU_PV_I_UIP max |diff| %.2e over %d terms; AU_PV_PID max |diff| %.2e over %d terms\n', max(d1), numel(d1), max(d2), numel(d2));
    assert(max(d1) < 1e-9 && max(d2) < 1e-9, 'gen_uf_pv: a CONTROL failed: the companion or the name map is not the one the stored literals were built from');
end
sumh = @(b) e_i'/(eye(k) - b*Phia) - b*e_us'/(eye(k) - b*Phia) - (e_pd'/(eye(k) - b*Phia))*Phia;   % the loading row of SUM_b on z(t)
% CONTROL 2: at beta = 1 the combined row equals stage S9's undiscounted TT literals (FRBDF_I_TT - FRBDF_IUS_TT - FRBDF_P_TT)
s9 = [9.598199081907-0.985699850652, -1.165117911247+1.877736873027, 62.737650021990-10.540191458033, 1.716430731253-2.228911691849, ...
      1.862061063153-1.606495768350, 7.378426972287-11.891280922779, 9.011436297255+0.541649009481, 0.854400008531-0.376975141182, ...
      -205.479402649678-12.350718713724, 7.399539232499-4.960522394514-2.001385914469, -1.440507058485+1.881014116969, ...
      0.021222548474-0.034202857432, 0.006656581790-0.010727934877];
s9n = {'g_gap','s_gap_lag','yhat_nm','q_m_gap','yhat_nmk_gap','yhat_dw_gap','i_gap','pi_au_gap','u_gap','yhat_us','pi_us_gap','pi_m','dln_pcom'};
h1u = sumh(1); d9 = max(abs(arrayfun(@(j) h1u(idx(s9n{j})) - s9(j), 1:numel(s9n))));
fprintf('CONTROL 2: beta = 1 reproduces stage S9''s undiscounted TT row to %.2e (13 states)\n', d9);
assert(d9 < 1e-8, 'gen_uf_pv: CONTROL 2 failed: the combined row at beta = 1 is not stage S9''s');
hb = sumh(0.92); hb(ai) = 0;
s = lit(hb, names, map);
fid = fopen('uf_literals.txt', 'w'); fprintf(fid, 'FRB_SUM_092_TT = %s\n', s); fclose(fid);
fprintf('FRB_SUM_092_TT: %d terms; loading on AU_I_GAP %.6f (undiscounted %.6f)\n', numel(strfind(s, '*')), hb(idx('i_gap')), h1u(idx('i_gap')));
fprintf('GEN UF PV: DONE\n');

function s = lit(h, names, map)
terms = {};
for j = 1:numel(h)
    if abs(h(j)) <= 1e-12, continue, end
    if strcmp(names{j}, 'piQ'), fprintf('   (piQ dropped, as the stored dd literals do: loading %+.3e)\n', h(j)); continue, end
    assert(isKey(map, names{j}), 'gen_uf_pv: no dd name for the state %s (loading %.3e)', names{j}, h(j));
    terms{end+1} = sprintf('%+.12f*%s', h(j), map(names{j})); %#ok<AGROW>
end
s = strjoin(terms, '');
if startsWith(s, '+'), s = s(2:end); end
end
