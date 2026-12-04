function bv_pv()
% bv_pv -- PROBE BV-P2, row BV2 of programme OB (register 1.-1238; specs/BV_SPEC.md sections 3, 4, 6 and 7). Run R3.
% The companion, its moments and the four typed present-value literals, for the ported core and for each adoption set, by
% archive/aux/build_pv_var.m's and gen_uf_pv.m's own constructions on a SCRATCH copy of archive/aux/aux_consumption.mod (Dynare runs in
% $BV_SCRATCH, default build/BV/tmp/bv_pv_scratch -- the programme's run contract keeps temporary files there; nothing under archive/ or
% auspac/ is written).
%
% Invocation (repo root, one MATLAB, after R1 and R2 and tools/bv_gen_scratch.py A / B):
%     $AUSPAC_MATLAB -batch "addpath('<P>/build/BV/probes'); bv_pv"
% Inputs:   evidence/BV_record_literals.json (R1), evidence/bv_est_resid.mat (R2), evidence/BV_gen_<A|B>/belief_core_vals.inc (R3a, if the set exists).
% Outputs:  evidence/BV_companion.txt; evidence/BV_literals_<SET>.json for PORTED, A, B (if present) and PLANT_A1 -- only when K-PV passes.
% Token:    'PROBE BV-P2: DONE' -- ONLY when K-PV passes (a failed control prints 'PROBE BV-P2: STOP (K-PV FAIL)' instead);
%           verdict lines 'K-PV: PASS|FAIL', 'K-RKBB <SET>: PASS|REDERIVE|FAIL' and 'SPECTRAL WALL <SET>: PASS|FAIL'.
%
% SETS. PORTED (the live belief_core_vals.inc); A and B (their regenerated cores); PLANT_A1 (a1_i 0.85, for run R5); PLANT_BU (beta_u_belief x2, the
% planted SCALE control); READ_LIVE_RULE (the believed rule at the live rule's coefficients at belief timing; a read for the principal, K-RKBB only).
% THE OVERRIDE MAP (BV_SPEC section 4): the satellite does not use the dd names and beta_u_belief carries a x100 scale; every satellite assignment
% is asserted to occur exactly once in CODE (comments stripped of // and %), and only the assignments whose dd-derived value differs from the
% ported one are rewritten. Each set runs as its own file aux_bv_<set>.mod (no package-cache clash between sets).
% CONTROLS (K-PV, any failure -> no literal JSON is written):
%   at the ported core: AU_PV_I_UIP's 13 companion loadings and AU_PV_PID's 14 reproduced to 1e-9 (gen_uf_pv.m:34-41), the 12 typed AU_PV_FRB
%   loadings and AU_PV_I's 13 to 5e-13 (the joint's 12 decimals), the US-inflation loadings and the ROW UIP / MC9 / MC2 closed forms to 5e-13;
%   THE COMPANION CONTROL, every set: the dd fifteen-state reduced form assembled HERE from the set's bc_* values equals D*Phi_sat*D^-1 on the
%   shared states to 1e-12 (relative to max(1,|cell|)), D = 100 on u_gap, yhat_us, s_gap, s_gap_lag, 1/100 on dln_pcom (the satellite's
%   dln_pcom is PERCENT, the dd AU_DPCOM FRACTION: the gamma_oil cell is 100*gamma_oil in dd), 1 elsewhere -- except the documented alpha_pc cell
%   (pi, pibar_au), where sat - dd = -alpha_pc; the satellite's other states load nothing in shared rows but (pi, piQ) = alpha_pc;
%   THE PLANTED SCALE CONTROL: PLANT_BU's change in AU_PV_I's AU_BS_U_GAP loading agrees between the satellite and the dd companion within 1 %.
% REPORTED (not walls, BV_SPEC section 7): eigenvalues; the reference's three retention filters (spectral radius < 0.99, kappa_pi >= 0, a monotone
% believed-rate response); the only automatic wall is spectral radius < 1. Moments: the unconditional sd (Lyapunov, the structural residual
% covariance of bv_est_resid.mat mapped through A0) beside the data sd; the sustained response (I - Phi)^-1 and the discounted sums at 0.92, 0.95,
% 0.97, 0.98 to the rate and exchange-rate innovations. K-RKBB per set: w = AU_PV_I's weight on AU_I_GAP(-1) inside [0.1521, 0.2371]
% (apply_review_rows.m:176 and :958 hold the 0.0442 literal within 10 %) -> PASS, 0.0442 kept. OUTSIDE -> REDERIVE (PROVISIONAL DECISION of
% 2026-12-03, the main session under the principal's "land under provisional rulings"; BV_SPEC section 11): the literal is a DERIVED constant and
% follows its source, so the set ships the ROW 2.2 derivation au_rkb_i10y*(0.25 + 0.75*w) (business_inv.m:51-52) to 4 decimals as
% business_inv.m:56 and apply_review_rows.m:171 (rkbb_ship) types it, re-minting business investment in the pilot; FAIL only if that literal
% would itself miss one of the two 10 % walls. A FILTER MISS (spectral radius >= 0.99, kappa_pi < 0, a non-monotone believed-rate response) is
% REPORTED with the responsible row (the adopted row whose reversion to the ported values moves the failing statistic most) FOR THE PRINCIPAL;
% the only automatic wall is spectral radius < 1 (SPECTRAL WALL; bv_ws.sh and the apply scripts refuse a set that fails it).

global M_ %#ok<GVMIS>
t00 = tic;
here = fileparts(mfilename('fullpath'));
P = fileparts(fileparts(fileparts(here)));
REPO = P; for k = 1:4, REPO = fileparts(REPO); end
if ~isempty(getenv('BV_ROOT')), REPO = getenv('BV_ROOT'); end
EV = getenv('BV_EV'); if isempty(EV), EV = fullfile(P, 'evidence'); end
dyn = getenv('AUSPAC_DYNARE'); if isempty(dyn), dyn = '/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'; end
addpath(dyn); dynare_config;
SCR = getenv('BV_SCRATCH'); if isempty(SCR), SCR = fullfile(fileparts(here), 'tmp', 'bv_pv_scratch'); end   % build/BV/tmp/ (the run contract)
if ~isfolder(SCR), mkdir(SCR); end
orig = pwd; cln = onCleanup(@() cd(orig)); %#ok<NASGU>
fid = fopen(fullfile(EV, 'BV_companion.txt'), 'w'); assert(fid > 0, 'bv_pv: cannot write BV_companion.txt in %s', EV);
pr = @(varargin) local_pr(fid, varargin{:});
pr('PROBE BV-P2 (bv_pv.m) -- row BV2, programme OB (register 1.-1238; specs/BV_SPEC.md). Repository %s; scratch %s\n', REPO, SCR);
pr('run %s\n\n', char(datetime('now')));

sat0 = fileread(fullfile(REPO, 'archive', 'aux', 'aux_consumption.mod'));
REC = jsondecode(fileread(fullfile(EV, 'BV_record_literals.json')));
joint = fileread(fullfile(REPO, 'auspac', 'model', 'consumption_joint.mod'));
al = local_jp(joint, 'au_alpha_i_us'); be = local_jp(joint, 'au_beta_i_us'); lamj = local_jp(joint, 'au_lambda_pi_us'); kapj = local_jp(joint, 'au_kappa_pi_us');
rkb = local_jp(joint, 'au_rkb_i10y');
assert(all(isfinite([al be lamj kapj rkb])), 'bv_pv: a US-rule parameter or au_rkb_i10y is not a numeric literal in the joint');
lams = local_satval(sat0, 'lambda_pi_us'); kaps = local_satval(sat0, 'kappa_pi_us'); alpc = local_satval(sat0, 'alpha_pc');
[V0, tag0] = local_vals(fullfile(REPO, 'auspac', 'blocks', 'belief_core_vals.inc'));
assert(isempty(tag0), 'bv_pv: the live belief_core_vals.inc carries an estimate overlay; PORTED must be the reference core');

% ---------------------------------------------------------------- the override map, asserted once in code for every name
MAP = {'lambda_q', @(V) V.bc_lambda_q; 'sigma_q', @(V) V.bc_sigma_q; 'delta', @(V) V.bc_delta; 'a1_i', @(V) V.bc_a1_i; 'a2_i', @(V) V.bc_a2_i; ...
       'alpha_i', @(V) V.bc_alpha_i_belief; 'beta_u_belief', @(V) 100*V.bc_beta_u_belief; 'lambda_q_us', @(V) V.bc_lambda_q_us_belief; ...
       'lambda_pi', @(V) V.bc_lambda_pi_belief; 'kappa_pi', @(V) V.bc_kappa_pi_belief; 'beta_pc_m', @(V) V.bc_beta_pc_m_belief; ...
       'gamma_oil', @(V) V.bc_gamma_oil_belief; 'rho_u_gap', @(V) V.bc_rho_u_gap; 'okun_coeff', @(V) V.bc_okun_coeff; ...
       'rho_qm', @(V) V.bc_rho_qm_belief; 'psi_qm_wd', @(V) V.bc_psi_qm_wd_belief; 'psi_qm', @(V) V.bc_psi_qm; 'rho_nmk', @(V) V.bc_rho_nmk; ...
       'beta_nmk_xed', @(V) V.bc_beta_nmk_xed; 'beta_nmk_c', @(V) V.bc_beta_nmk_c; 'rho_dw', @(V) V.bc_rho_dw; ...
       'w_qn_nm', @(V) V.bc_w_qn_nm + V.bc_w_qn_ag; 'rho_g_belief', @(V) V.bc_rho_g_belief; 'phi_g_belief', @(V) V.bc_phi_g_belief; ...
       'rho_s_belief', @(V) V.bc_rho_s_belief; 'b_pm_s_belief', @(V) V.bc_b_pm_s_belief; 'rho_pm', @(V) V.bc_rho_pm; 'rho_pcom', @(V) V.bc_rho_pcom};
for k = 1:size(MAP, 1)
    [n, ln] = local_satcount(sat0, MAP{k,1});
    assert(n == 1, 'bv_pv: the satellite assignment %s occurs %d times in code (lines %s), expected 1', MAP{k,1}, n, mat2str(ln));
    sv = local_satval(sat0, MAP{k,1}); dv = MAP{k,2}(V0);
    assert(abs(sv - dv) <= 1e-12*max(1, abs(sv)), 'bv_pv: the map is wrong for %s: satellite %.15g, dd-derived %.15g', MAP{k,1}, sv, dv);
end
pr('OVERRIDE MAP: %d satellite assignments, each once in code, each equal to its dd-derived reference value (beta_u_belief = 100 x bc_beta_u_belief)\n\n', size(MAP, 1));

% ---------------------------------------------------------------- sets
SETS = struct('name', {}, 'V', {}, 'resid', {});
SETS(end+1) = struct('name', 'PORTED', 'V', V0, 'resid', 'PORTED');
for sn = {'A', 'B'}
    p = fullfile(EV, ['BV_gen_' sn{1}], 'belief_core_vals.inc');
    if isfile(p)
        [Vs, tg] = local_vals(p); assert(strcmp(tg, sn{1}), 'bv_pv: %s is not the regenerated core of set %s', p, sn{1});
        SETS(end+1) = struct('name', sn{1}, 'V', Vs, 'resid', sn{1}); %#ok<AGROW>
    else
        pr('SET %s: ABSENT (%s not found: no adopted row, or tools/bv_gen_scratch.py %s not run)\n', sn{1}, p, sn{1});
    end
end
Vp = V0; Vp.bc_a1_i = 0.85; SETS(end+1) = struct('name', 'PLANT_A1', 'V', Vp, 'resid', 'PORTED');
Vb = V0; Vb.bc_beta_u_belief = 2*V0.bc_beta_u_belief; SETS(end+1) = struct('name', 'PLANT_BU', 'V', Vb, 'resid', 'PORTED');
tr = local_jp(joint, 'au_taylor_rho'); tp = local_jp(joint, 'au_taylor_pi_r'); tu = local_jp(joint, 'au_taylor_u_r');
if all(isfinite([tr tp tu]))
    Vl = V0; Vl.bc_a1_i = tr; Vl.bc_alpha_i_belief = tp; Vl.bc_beta_u_belief = -tu;
    SETS(end+1) = struct('name', 'READ_LIVE_RULE', 'V', Vl, 'resid', 'PORTED');
else
    pr('READ_LIVE_RULE: not run (au_taylor_rho / au_taylor_pi_r / au_taylor_u_r are not numeric literals in the joint)\n');
end
RS = load(fullfile(EV, 'bv_est_resid.mat')); RS = RS.RES;

% ---------------------------------------------------------------- per set: satellite companion, dd companion, literals
DD = {'AU_YHAT_NM','AU_I_GAP','AU_I_GAP_LAG','AU_PI_GAP','AU_U_GAP','AU_QM_GAP','AU_YHAT_NMK_GAP','AU_YHAT_DW_GAP', ...
      'AU_S_GAP','AU_S_GAP_LAG','AU_G_GAP','AU_YHAT_US','AU_DPCOM','AU_PIBAR','AU_PI_M'};
SN = {'yhat_nm','i_gap','i_gap_lag','pi_au_gap','u_gap','q_m_gap','yhat_nmk_gap','yhat_dw_gap','s_gap','s_gap_lag','g_gap','yhat_us','dln_pcom','pibar_au','pi_m'};
DS = [1 1 1 1 100 1 1 1 100 100 1 100 1/100 1 1];
assert(isequal(RS.names, DD), 'bv_pv: bv_est_resid.mat is not in the dd state order');
KEY = {'g_gap','AU_BS_G_GAP'; 's_gap','AU_BS_S_GAP'; 's_gap_lag','AU_BS_S_GAP_LAG'; 'yhat_nm','AU_BS_YHAT_NM'; 'q_m_gap','AU_BS_QM_GAP'; ...
       'yhat_nmk_gap','AU_BS_YHAT_NMK_GAP'; 'yhat_dw_gap','AU_BS_YHAT_DW_GAP'; 'i_gap','AU_I_GAP'; 'pi_au_gap','AU_BS_PI_GAP'; 'u_gap','AU_BS_U_GAP'; ...
       'yhat_us','AU_BS_YHAT_US'; 'pi_us_gap','AU_PI_US_GAP'; 'pi_m','AU_PI_M'; 'dln_pcom','AU_DPCOM'; 'ibar','AU_IBAR'};
R31 = {'AU_BS_G_GAP','AU_BS_S_GAP','AU_BS_S_GAP_LAG','AU_BS_YHAT_NM','AU_BS_QM_GAP','AU_BS_YHAT_NMK_GAP','AU_BS_YHAT_DW_GAP', ...
       'AU_I_GAP','AU_BS_PI_GAP','AU_BS_U_GAP','AU_BS_YHAT_US','AU_IBAR','AU_PI_M','AU_DPCOM'};
R32 = [R31(1:11), {'AU_PI_US_GAP','AU_PI_M','AU_DPCOM'}];
FRB12 = [R31(1:10), {'AU_PI_M','AU_DPCOM'}];
kpv = true; OUT = struct();
for s = 1:numel(SETS)
    S = SETS(s).name; V = SETS(s).V;
    pr('==================== SET %s\n', S);
    % the satellite with the changed assignments only
    txt = sat0; nch = 0;
    for k = 1:size(MAP, 1)
        v1 = MAP{k,2}(V); v0 = MAP{k,2}(V0);
        if v1 ~= v0
            txt = local_satset(txt, MAP{k,1}, v1); nch = nch + 1;
            pr('  override %-14s %.15g -> %.15g\n', MAP{k,1}, v0, v1);
        end
    end
    fn = ['aux_bv_' lower(S)]; d = fullfile(SCR, fn);
    if isfolder(d), rmdir(d, 's'); end
    mkdir(d); fw = fopen(fullfile(d, [fn '.mod']), 'w'); fprintf(fw, '%s', txt); fclose(fw);
    cd(d); dynare([fn '.mod'], 'nograph', 'nolog', 'noclearall');
    [A0s, ~, AR, ~] = get_companion_matrix('esat_consumption', 'var');
    nm = cellfun(@(x) strtrim(char(x)), M_.var.esat_consumption.list_of_variables_in_companion_var, 'UniformOutput', false);
    cd(orig);
    k = numel(nm); if ndims(AR) == 3, AR1 = AR(:, :, 1); else, AR1 = AR; end
    AR1 = AR1(1:k, 1:k); if isempty(A0s), A0s = eye(k); end
    Phi = A0s(1:k, 1:k) \ AR1;
    ix = @(n) find(strcmp(nm, n), 1);
    pr('  satellite: %d overrides, %d companion states, spectral radius %.6f\n', nch, k, max(abs(eig(Phi))));
    % ---- the dd companion and THE COMPANION CONTROL
    [Pd, A0d] = local_dd(V, DD);
    sidx = cellfun(ix, SN);
    Pm = diag(DS) * Phi(sidx, sidx) / diag(DS);
    tol = 1e-12*max(1, abs(Pd));
    dlt = Pm - Pd; ipi = find(strcmp(DD, 'AU_PI_GAP')); ipb = find(strcmp(DD, 'AU_PIBAR'));
    exc = dlt(ipi, ipb) - (-alpc); dlt(ipi, ipb) = 0;
    other = setdiff(1:k, sidx); osh = Phi(sidx, other); iq = find(strcmp(nm(other), 'piQ'));
    oq = NaN; if ~isempty(iq), oq = osh(strcmp(SN, 'pi_au_gap'), iq) - alpc; osh(strcmp(SN, 'pi_au_gap'), iq) = 0; end
    cc = all(abs(dlt(:)) <= tol(:)) && abs(exc) <= 1e-12 && all(abs(osh(:)) <= 1e-12) && (isnan(oq) || abs(oq) <= 1e-12);
    [mx, im] = max(abs(dlt(:)) - tol(:)); [ri, ci] = ind2sub(size(dlt), im);
    pr('  COMPANION CONTROL: max cell excess over tolerance %.2e (%s <- %s), the alpha_pc cell %.2e, other states in shared rows %.2e, (pi, piQ) %.2e -> %s\n', ...
       mx, DD{ri}, DD{ci}, exc, max([0; abs(osh(:))]), oq, local_tern(cc, 'PASS', 'FAIL'));
    if ~cc, kpv = false; end
    % ---- eigenvalues, filters, moments
    ev = eig(Pd); rho = max(abs(ev));
    s_i = A0d \ local_e(DD, 'AU_I_GAP'); s_s = A0d \ local_e(DD, 'AU_S_GAP');
    irf = zeros(41, 1); x = s_i; for h = 1:41, irf(h) = x(2); x = Pd*x; end
    mono = all(diff(abs(irf)) <= 1e-14) && all(sign(irf(abs(irf) > 1e-14)) == sign(irf(1)));
    pr('  dd companion: spectral radius %.6f (WALL < 1: %s); the reference''s retention filters (reported): < 0.99 %s, kappa_pi >= 0 %s, monotone believed-rate response %s\n', ...
       rho, local_tern(rho < 1, 'PASS', 'FAIL'), local_tern(rho < 0.99, 'yes', 'NO'), local_tern(V.bc_kappa_pi_belief >= 0, 'yes', 'NO'), local_tern(mono, 'yes', 'NO'));
    if ismember(S, {'A', 'B'}) && (rho >= 0.99 || ~mono || V.bc_kappa_pi_belief < 0)
        local_resp(EV, S, V, V0, DD, rho, mono, pr);
    end
    pr('  eigenvalues: %s\n', strjoin(arrayfun(@(z) sprintf('%.4f%+.4fi', real(z), imag(z)), ev(:)', 'UniformOutput', false), ' '));
    if rho < 1
        E = RS.(SETS(s).resid); Sg = cov(E); Q = A0d \ Sg / A0d';
        Sx = reshape((eye(numel(DD)^2) - kron(Pd, Pd)) \ Q(:), numel(DD), numel(DD));
        pr('  unconditional sd (Lyapunov; residual covariance of set %s, %d quarters) beside the data sd:\n', SETS(s).resid, size(E, 1));
        for j = 1:numel(DD), pr('    %-16s model %.5g   data %.5g\n', DD{j}, sqrt(max(Sx(j, j), 0)), RS.sd_data(j)); end
        Ls = (eye(numel(DD)) - Pd) \ [s_i, s_s];
        pr('  sustained response (I - Phi)^-1 to a unit rate / exchange-rate innovation:\n');
        for j = 1:numel(DD), pr('    %-16s rate %+.5g   exchange rate %+.5g\n', DD{j}, Ls(j, 1), Ls(j, 2)); end
        for bta = [0.92 0.95 0.97 0.98]
            Lb = (eye(numel(DD)) - bta*Pd) \ [s_i, s_s];
            pr('  discounted at %.2f: rate -> I_GAP %+.4f PI_GAP %+.4f YHAT_NM %+.5f U_GAP %+.4f | exchange rate -> PI_M %+.5f PI_GAP %+.5f\n', bta, ...
               Lb(2, 1), Lb(4, 1), Lb(1, 1), Lb(5, 1), Lb(15, 2), Lb(4, 2));
        end
    end
    % ---- the four literals (archive/aux/build_pv_var.m and gen_uf_pv.m constructions)
    I = eye(k); ai = [ix('ibar'), ix('pibar_au'), ix('pibar_us')];
    Pa = Phi; Pa(ai, :) = 0; Pa(:, ai) = 0;
    ee = @(n) full(sparse(ix(n), 1, 1, k, 1));
    eus = 0.5*ee('pi_us_gap') + 0.5*ee('yhat_us'); epd = ee('pi_au_gap') - ee('pi_us_gap');
    hpvi = 0.03*(ee('i_gap')'/(I - 0.97*Phi))*Phi; hpvi(ai) = 0; hpvi(ix('ibar')) = hpvi(ix('ibar')) + 1;
    huip = 0.08*(ee('i_gap')'/(I - 0.92*Phi))*Phi - 0.08*(eus'*((I - 0.92*Phi)\I - I)); huip(ai) = 0;
    hpid = 0.08*(epd'/(I - 0.92*Phi))*Phi^2; hpid(ai) = 0;
    hfrb = ee('i_gap')'/(I - 0.92*Pa) - 0.92*eus'/(I - 0.92*Pa) - (epd'/(I - 0.92*Pa))*Pa; hfrb(ai) = 0;
    mapped = [cellfun(ix, KEY(:,1))', ai, ix('piQ')];
    for hh = {hpvi, huip, hpid, hfrb}
        h = hh{1}; h(mapped) = 0;
        if any(abs(h) > 1e-12)
            pr('  K-PV: a literal loads a satellite state with no dd name: %s\n', strjoin(reshape(nm(abs(h) > 1e-12), 1, []), ', ')); kpv = false;
        end
    end
    pr('  piQ loadings dropped (as the stored literals): AU_PV_I %+.3e, AU_PV_I_UIP %+.3e, AU_PV_PID %+.3e, AU_PV_FRB %+.3e\n', hpvi(ix('piQ')), huip(ix('piQ')), hpid(ix('piQ')), hfrb(ix('piQ')));
    Lit = struct('pv_i', local_keyed(hpvi, ix, KEY, R31), 'pv_i_uip', local_keyed(huip, ix, KEY, R32), 'pv_pid', local_keyed(hpid, ix, KEY, R32), ...
                 'pv_frb', local_keyed(hfrb, ix, KEY, FRB12));
    root = V.bc_lambda_q_us_belief;
    uipc = 0.08*(0.5*0.92*kaps/((1 - 0.92*lams)*(1 - 0.92*root)) + 0.5*(1/(1 - 0.92*root) - 1));
    mc9 = 100*(-0.92*be/(1 - 0.92*root) + kapj*(1 - 0.92^2*al)/((1 - 0.92*lamj)*(1 - 0.92*root)));
    mc2 = (lamj - 0.92*al)/(1 - 0.92*lamj);
    w = Lit.pv_i.AU_I_GAP; rf22 = rkb*(0.25 + 0.75*w); rf5 = rkb*(0.25 + 0.75*(0.03 + 0.97*w));
    krk = abs(rf22 - 0.0442) <= 0.0442*0.10 && abs(rf5 - 0.0442) <= 0.0442*0.10;
    if krk
        krs = 'PASS'; ship = 0.0442;
    else   % PROVISIONAL DECISION 2026-12-03: re-derive the literal from the new companion (ROW 2.2's own derivation), never drop the set for it
        ship = round(rf22*1e4)/1e4;
        if ship > 0 && ship < 1 && abs(rf22 - ship) <= 0.10*ship && abs(rf5 - ship) <= 0.10*ship, krs = 'REDERIVE'; else, krs = 'FAIL'; end
    end
    pr('  literals in their stored timing (12 decimals as typed):\n');
    pr('    AU_PV_I     (lagged, financial.mod; the joint re-dates it by ROW MC5): %s\n', local_littxt(Lit.pv_i, R31));
    pr('    AU_PV_I_UIP (lagged; the AU_PI_US_GAP entry is the ported-rule companion value, the joint carries ROW MC2''s %+.12f): %s\n', ...
       -0.08*al*(1/(1 - 0.92*lamj) - 1), local_littxt(Lit.pv_i_uip, R32));
    pr('    AU_PV_PID   (lagged): %s\n', local_littxt(Lit.pv_pid, R32));
    pr('    AU_PV_FRB   (this quarter; + rows MC9 / MC2 closed forms on the root %.10g: AU_BS_YHAT_US %+.12f, AU_PI_US_GAP %+.12f): %s\n', root, mc9, mc2, local_littxt(Lit.pv_frb, FRB12));
    pr('    ROW UIP constant (the reference rule leg of the literal US loading) %.12f at the root %.10g\n', uipc, root);
    pr('K-RKBB %s: %s (w %.6f; ROW 2.2 reduced form %.5f, ROW MC5 %.5f against 0.0442 +-10 %%; window for w [0.1521, 0.2371]); the set ships %.4f%s\n', ...
       S, krs, w, rf22, rf5, ship, local_tern(strcmp(krs, 'REDERIVE'), ' -- RE-DERIVED: business_inv.m:56 and rkbb_ship follow the new companion (provisional decision 2026-12-03, disclosed)', ''));
    pr('SPECTRAL WALL %s: %s (spectral radius %.6f, wall < 1; the 0.99 filter is reported, not a wall)\n', S, local_tern(rho < 1, 'PASS', 'FAIL'), rho);
    % ---- controls at the ported core
    if strcmp(S, 'PORTED')
        c = [local_maxd(Lit.pv_i, REC.pv_i, R31([1:11, 13, 14])), local_maxd(Lit.pv_i_uip, REC.pv_i_uip, R32([1:11, 13, 14])), ...
             local_maxd(Lit.pv_pid, REC.pv_pid, R32), local_maxd(Lit.pv_frb, REC.pv_frb, FRB12)];
        cpi = abs(Lit.pv_i_uip.AU_PI_US_GAP - (-0.08*0.5*(1/(1 - 0.92*lams) - 1)));
        cmc2 = abs(REC.pv_i_uip.AU_PI_US_GAP - (-0.08*al*(1/(1 - 0.92*lamj) - 1)));
        cuip = abs(uipc - REC.uip_const); c9 = abs(mc9 - REC.pv_frb.AU_BS_YHAT_US); c2 = abs(mc2 - REC.pv_frb.AU_PI_US_GAP);
        okc = c(1) <= 5.01e-13 && c(2) <= 1e-9 && c(3) <= 1e-9 && c(4) <= 5.01e-13 && cpi <= 5.01e-13 && cmc2 <= 5.01e-13 && cuip <= 5.01e-13 && c9 <= 5.01e-13 && c2 <= 5.01e-13;
        pr('  CONTROLS at the ported core: AU_PV_I %.2e (13 terms, 5e-13), AU_PV_I_UIP %.2e (13, 1e-9), AU_PV_PID %.2e (14, 1e-9), AU_PV_FRB %.2e (12, 5e-13);\n', c);
        pr('    the ported-rule US-inflation loading %.2e, ROW MC2 %.2e, ROW UIP constant %.2e, ROW MC9 %.2e, MC2 (FRB) %.2e -> %s\n', cpi, cmc2, cuip, c9, c2, local_tern(okc, 'PASS', 'FAIL'));
        if ~okc, kpv = false; end
    end
    OUT.(S) = struct('Lit', Lit, 'root', root, 'uipc', uipc, 'w', w, 'rf22', rf22, 'rf5', rf5, 'krk', krk, 'krs', krs, 'ship', ship, 'rho', rho, ...
                     'mono', mono, 'a1', V.bc_a1_i, ...
                     'hdd_u', 0.03*(local_e(DD, 'AU_I_GAP')'/(eye(numel(DD)) - 0.97*Pd))*Pd);
    pr('\n');
end
% ---------------------------------------------------------------- THE PLANTED SCALE CONTROL
iu = strcmp(DD, 'AU_U_GAP');
dsat = OUT.PLANT_BU.Lit.pv_i.AU_BS_U_GAP - OUT.PORTED.Lit.pv_i.AU_BS_U_GAP;
ddd = 100*(OUT.PLANT_BU.hdd_u(iu) - OUT.PORTED.hdd_u(iu));
okp = abs(dsat - ddd) <= 0.01*abs(dsat) && abs(dsat) > 0;
pr('PLANTED SCALE CONTROL (beta_u_belief x2): the change in AU_PV_I''s AU_BS_U_GAP/100 loading, satellite %+.6e, dd companion %+.6e, residual %+.2e (%.2f %% of the change) -> %s\n', ...
   dsat, ddd, dsat - ddd, 100*abs(dsat - ddd)/max(abs(dsat), eps), local_tern(okp, 'PASS', 'FAIL (a x100 map error disagrees by 99 %)'));
if ~okp, kpv = false; end
pr('K-PV: %s\n', local_tern(kpv, 'PASS', 'FAIL -- no literal is re-derived; stop (BV_SPEC section 7)'));
% ---------------------------------------------------------------- the literal JSONs
if kpv
    for S = intersect({'PORTED', 'A', 'B', 'PLANT_A1'}, fieldnames(OUT)', 'stable')
        o = OUT.(S{1});
        local_json(fullfile(EV, ['BV_literals_' S{1} '.json']), S{1}, o);
        pr('wrote BV_literals_%s.json (K-RKBB %s, ships %.4f, w %.6f, root %.10g, spectral radius %.6f)\n', S{1}, o.krs, o.ship, o.w, o.root, o.rho);
    end
end
if kpv
    pr('(%.0f s)\nPROBE BV-P2: DONE\n', toc(t00));
else
    pr('(%.0f s)\nPROBE BV-P2: STOP (K-PV FAIL: a control failed, no literal JSON written; no DONE token)\n', toc(t00));
end
fclose(fid);
end

% ================================================================= local functions
function local_pr(fid, fmt, varargin)
s = sprintf(fmt, varargin{:}); fprintf(fid, '%s', s); fprintf('%s', s);
end

function s = local_tern(c, a, b)
if c, s = a; else, s = b; end
end

function v = local_jp(t, n)
m = regexp(t, ['(?m)^' n '\s*=\s*([-+0-9.eE]+)\s*;'], 'tokens');
if numel(m) == 1, v = str2double(m{1}{1}); else, v = NaN; end
end

function [V, tag] = local_vals(p)
t = fileread(p);
tk = regexp(t, '(?m)^(bc_\w+)\s*=\s*([-+0-9.eE]+)\s*;', 'tokens');
V = struct(); for k = 1:numel(tk), V.(tk{k}{1}) = str2double(tk{k}{2}); end
assert(numel(fieldnames(V)) >= 40, 'bv_pv: only %d bc_* values in %s', numel(fieldnames(V)), p);
g = regexp(t, 'ROW BV2 ESTIMATE OVERLAY \(set (\w+),', 'tokens', 'once');
if isempty(g), tag = ''; else, tag = g{1}; end
end

function c = local_code(ln)
k = [strfind(ln, '//'), strfind(ln, '%')];
if isempty(k), c = ln; else, c = ln(1:min(k)-1); end
end

function [n, lines] = local_satcount(t, nm)
L = regexp(t, '\n', 'split'); n = 0; lines = [];
for j = 1:numel(L)
    c = numel(regexp(local_code(L{j}), ['(?<![A-Za-z0-9_])' nm '\s*=\s*[-+]?[0-9.]+([eE][-+]?[0-9]+)?\s*;'], 'match'));
    if c > 0, n = n + c; lines(end+1) = j; end %#ok<AGROW>
end
end

function v = local_satval(t, nm)
L = regexp(t, '\n', 'split'); v = NaN;
for j = 1:numel(L)
    m = regexp(local_code(L{j}), ['(?<![A-Za-z0-9_])' nm '\s*=\s*([-+]?[0-9.]+([eE][-+]?[0-9]+)?)\s*;'], 'tokens', 'once');
    if ~isempty(m), v = str2double(m{1}); return, end
end
end

function t = local_satset(t, nm, v)
L = regexp(t, '\n', 'split'); hit = 0;
for j = 1:numel(L)
    c = local_code(L{j});
    rx = ['(?<![A-Za-z0-9_])' nm '\s*=\s*[-+]?[0-9.]+([eE][-+]?[0-9]+)?\s*;'];
    if ~isempty(regexp(c, rx, 'once'))
        L{j} = [regexprep(c, rx, sprintf('%s = %.17g;', nm, v), 'once') L{j}(numel(c)+1:end)]; hit = hit + 1;
    end
end
assert(hit == 1, 'bv_pv: the override of %s hit %d lines', nm, hit);
t = strjoin(L, newline);
end

function e = local_e(DD, n)
e = zeros(numel(DD), 1); e(strcmp(DD, n)) = 1;
end

function [Pd, A0] = local_dd(V, DD)
% the dd fifteen-state reduced form, from the bc_* values (belief_core_eqns.inc, law by law); the Okun and policy legs are contemporaneous
n = numel(DD); A0 = eye(n); A1 = zeros(n); ix = @(s) find(strcmp(DD, s), 1);
A1(ix('AU_YHAT_NM'), [ix('AU_YHAT_NM') ix('AU_I_GAP') ix('AU_PI_GAP') ix('AU_YHAT_US') ix('AU_G_GAP')]) = ...
    [V.bc_lambda_q, -V.bc_sigma_q, V.bc_sigma_q, V.bc_delta/100, V.bc_phi_g_belief];
A1(ix('AU_I_GAP'), [ix('AU_I_GAP') ix('AU_I_GAP_LAG') ix('AU_PI_GAP')]) = [V.bc_a1_i, V.bc_a2_i, V.bc_alpha_i_belief];
A0(ix('AU_I_GAP'), ix('AU_U_GAP')) = V.bc_beta_u_belief;
A1(ix('AU_I_GAP_LAG'), ix('AU_I_GAP')) = 1;
k = V.bc_kappa_pi_belief;
A1(ix('AU_PI_GAP'), [ix('AU_PI_GAP') ix('AU_QM_GAP') ix('AU_YHAT_NM') ix('AU_YHAT_NMK_GAP') ix('AU_YHAT_DW_GAP') ix('AU_DPCOM') ix('AU_PI_M') ix('AU_PIBAR')]) = ...
    [V.bc_lambda_pi_belief, k*V.bc_w_qn_m, k*(V.bc_w_qn_nm + V.bc_w_qn_ag), k*V.bc_w_qn_nmk, k*V.bc_w_qn_dw, 100*V.bc_gamma_oil_belief, ...
     V.bc_beta_pc_m_belief, -V.bc_beta_pc_m_belief];
A1(ix('AU_U_GAP'), ix('AU_U_GAP')) = V.bc_rho_u_gap;
A0(ix('AU_U_GAP'), [ix('AU_QM_GAP') ix('AU_YHAT_NM') ix('AU_YHAT_NMK_GAP')]) = -V.bc_okun_map*[V.bc_w_okun_m, V.bc_w_okun_nm, V.bc_w_okun_nmk];
A1(ix('AU_QM_GAP'), [ix('AU_QM_GAP') ix('AU_DPCOM') ix('AU_YHAT_US')]) = [V.bc_rho_qm_belief, 100*V.bc_psi_qm, V.bc_psi_qm_wd_belief/100];
A1(ix('AU_YHAT_NMK_GAP'), [ix('AU_YHAT_NMK_GAP') ix('AU_YHAT_US') ix('AU_YHAT_NM')]) = [V.bc_rho_nmk, V.bc_beta_nmk_xed/100, V.bc_beta_nmk_c];
A1(ix('AU_YHAT_DW_GAP'), ix('AU_YHAT_DW_GAP')) = V.bc_rho_dw;
A1(ix('AU_S_GAP'), ix('AU_S_GAP')) = V.bc_rho_s_belief;
A1(ix('AU_S_GAP_LAG'), ix('AU_S_GAP')) = 1;
A1(ix('AU_G_GAP'), ix('AU_G_GAP')) = V.bc_rho_g_belief;
A1(ix('AU_YHAT_US'), ix('AU_YHAT_US')) = V.bc_lambda_q_us_belief;
A1(ix('AU_DPCOM'), ix('AU_DPCOM')) = V.bc_rho_pcom;
A1(ix('AU_PIBAR'), ix('AU_PIBAR')) = V.bc_lambda_pibar;
A1(ix('AU_PI_M'), [ix('AU_PI_M') ix('AU_S_GAP') ix('AU_S_GAP_LAG')]) = [V.bc_rho_pm, V.bc_b_pm_s_belief/100, -V.bc_b_pm_s_belief/100];
Pd = A0 \ A1;
end

function L = local_keyed(h, ix, KEY, keys)
L = struct();
for j = 1:numel(keys)
    sname = KEY{strcmp(KEY(:,2), keys{j}), 1};
    L.(keys{j}) = h(ix(sname));
end
end

function d = local_maxd(a, b, keys)
d = max(cellfun(@(kk) abs(a.(kk) - b.(kk)), keys));
end

function s = local_littxt(L, keys)
s = strjoin(cellfun(@(kk) sprintf('%+.12f*%s', L.(kk), kk), keys, 'UniformOutput', false), '');
end

function local_json(path, S, o)
num = @(x) sprintf('%.17g', x);
obj = @(L) ['{' strjoin(cellfun(@(kk) sprintf('"%s": %s', kk, num(L.(kk))), fieldnames(L)', 'UniformOutput', false), ', ') '}'];
s = sprintf(['{\n "set": "%s",\n "written_by": "bv_pv.m (PROBE BV-P2)",\n "k_pv": "PASS",\n "krkbb": "%s",\n "rkbb_ship": %s,\n "root": %s,\n "a1_i": %s,\n "uip_const": %s,\n' ...
             ' "w": %s,\n "rkbb_22": %s,\n "rkbb_mc5": %s,\n "spectral_radius": %s,\n "spectral_wall": "%s",\n "monotone_rate": %s,\n "pv_i": %s,\n "pv_i_uip": %s,\n "pv_pid": %s,\n "pv_frb": %s\n}\n'], ...
            S, o.krs, sprintf('%.4f', o.ship), num(o.root), num(o.a1), num(o.uipc), num(o.w), num(o.rf22), num(o.rf5), num(o.rho), ...
            local_tern(o.rho < 1, 'PASS', 'FAIL'), local_tern(o.mono, 'true', 'false'), ...
            obj(o.Lit.pv_i), obj(o.Lit.pv_i_uip), obj(o.Lit.pv_pid), obj(o.Lit.pv_frb));
f = fopen(path, 'w'); assert(f > 0, 'bv_pv: cannot write %s', path); fprintf(f, '%s', s); fclose(f);
end

function local_resp(EV, S, V, V0, DD, rho, mono, pr)
% FILTER MISS (BV_SPEC section 7, revision 1; provisional decision 2026-12-03): REPORTED with the responsible row, FOR THE PRINCIPAL, never dropped.
% Each adopted row's ESTIMATED coefficients (evidence/bv_est_<S>.json) are put back to the ported values one row at a time; the row whose reversion
% lowers the spectral radius most is named, and every row whose reversion restores a monotone believed-rate response.
p = fullfile(EV, ['bv_est_' S '.json']);
if ~isfile(p), pr('  FILTER MISS (set %s): %s absent, the responsible row is not computed\n', S, p); return, end
J = jsondecode(fileread(p)); C = J.coefficients; if iscell(C), C = [C{:}]; end
est = C(strcmp({C.status}, 'ESTIMATED')); rows = unique({est.row}, 'stable');
best = ''; bdr = 0;
for r = 1:numel(rows)
    Vr = V; nm = {est(strcmp({est.row}, rows{r})).name};
    for j = 1:numel(nm), Vr.(nm{j}) = V0.(nm{j}); end
    Vr.bc_okun_map = Vr.bc_okun_coeff * (Vr.bc_w_okun_m + Vr.bc_w_okun_nm + Vr.bc_w_okun_nmk) * 100;   % the generator's own formula
    [Pr, A0r] = local_dd(Vr, DD); rr = max(abs(eig(Pr)));
    s = A0r \ local_e(DD, 'AU_I_GAP'); irf = zeros(41, 1); for h = 1:41, irf(h) = s(2); s = Pr*s; end
    mr = all(diff(abs(irf)) <= 1e-14) && all(sign(irf(abs(irf) > 1e-14)) == sign(irf(1)));
    pr('  FILTER MISS (set %s), row %-6s reverted to the ported values (%s): spectral radius %.6f -> %.6f, monotone believed-rate response %s -> %s\n', ...
       S, rows{r}, strjoin(nm, ', '), rho, rr, local_tern(mono, 'yes', 'NO'), local_tern(mr, 'yes', 'NO'));
    if rho - rr > bdr, bdr = rho - rr; best = rows{r}; end
end
pr('  FOR THE PRINCIPAL (set %s): a retention filter of the reference fails (spectral radius %.6f vs 0.99; monotone %s; kappa_pi %.4g); the row that moves the\n', ...
   S, rho, local_tern(mono, 'yes', 'NO'), V.bc_kappa_pi_belief);
pr('    spectral radius most is %s (-%.6f on reversion). REPORTED, NOT DROPPED: the only automatic wall is spectral radius < 1 (R89, BV_SPEC section 7)\n', ...
   local_tern(isempty(best), '(none lowers it)', best), bdr);
end
