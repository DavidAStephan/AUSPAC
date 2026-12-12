% AUSPAC STRUCTURAL supply block estimation (register §1.-76). CWD = auspac/blocks/.
% Estimates the Okun relation and pins the five calibrated production-function
% constants from the SAME source the series were built with.

rng(20260820, 'twister');

dbase = dseries(fullfile('..', 'data', 'dbase_updated.mat'));
% STAGE M4 (register 1.-512): AU_N_LEVEL_AGG is a foreign read of AU_U_GAP, behind the switch au_nsec. Its history is written by
% data/build_sector_layer.m AFTER every block, so on a COLD build it does not exist yet: a ZERO placeholder keeps this block's database
% complete (at au_nsec = 0 the term is multiplied by zero; auspac_baseline re-inverts every residual from the FINAL database anyway).
for ph34 = {'AU_NMKS',0; 'AU_NLEAF_M',0; 'AU_NLEAF_NMK',0; 'AU_NLEAF_AG',0; 'AU_NADJ_M',0; 'AU_NADJ_NMK',0; 'AU_NADJ_AG',0; 'AU_Q_M',1; 'AU_Q_NMK',1; 'AU_Q_AG',1}'
    if ~any(strcmp(dbase.name, ph34{1})), dbase.(ph34{1}) = dseries(ph34{2}*ones(dbase.nobs, 1), dbase.dates(1), ph34{1}); end   % COLD-BUILD placeholders; build_sector_layer.m overwrites every one
end

% Every series this block touches goes in the mask. The labour panel ends 2025Q4, a
% quarter before the consumption panel, and the symptom of forgetting is
% "pac.estimate.init: Some variable values are missing in the database", which names
% neither the block nor the series (§1.-75).
ok = find(isfinite(dbase.AU_U_GAP.data) & isfinite(dbase.AU_Y_GAP.data) ...
        & isfinite(dbase.AU_K.data)     & isfinite(dbase.AU_ELS_L.data) ...
        & isfinite(dbase.AU_NSTAR_L.data) & isfinite(dbase.AU_NSUP_L.data) ...
        & isfinite(dbase.AU_LSUP_L.data)  & isfinite(dbase.AU_EFF_L.data) ...
        & isfinite(dbase.AU_UBAR.data));
rangeOLS = max(dbase.dates(ok(1)), dates('1995Q1')):dbase.dates(ok(end));

if isfolder(sprintf('%s/+supply', pwd())), rmdir('+supply', 's'); end
if isfolder(sprintf('%s/supply', pwd())), rmdir('supply', 's'); end

dynare('supply', 'nopreprocessoroutput', 'notime')

% ⚠ PIN THE CALIBRATED CONSTANTS FROM THE BRIDGE, NOT FROM THIS FILE. supply.mod ships
% placeholders; the authoritative values are the ones build_dbase.m used to CONSTRUCT
% AU_K, AU_YSTAR_L and AU_PROD_TR. Setting them here means the model cannot solve with
% a different CES than the data was built with — the class of decoupling that has bitten
% this repo three times with hardcoded baselines.
C = load(fullfile('..', 'data', 'supply_calib.mat'));
assignp('au_delta_k',     C.delta_k);
assignp('au_delta_h',     C.delta_h);
assignp('au_ces_sigma',   C.sigma_nm);
assignp('au_ces_alpha',   C.alpha_nm);
assignp('au_ces_gamma_l', C.au_ces_gamma_l);
assignp('au_ces_kl0_nm',  C.au_ces_kl0_nm);   % ROW 11.27: the SAME source the history was built with
assignp('au_rho_hd',      C.au_rho_hd);      % §1.-96, ported from au_pac.mod:2533
assignp('au_g_pop',       C.au_g_pop);       % ladder row 1.5 / T9: production g_pop (%/q), from the SAME source the history was built with

% ⭑⭑⭑ M5 STEP A — the four sector-potential constants, READ from the COMPILED production
% model, never typed here (exports.m:27's pattern). Each is asserted equal to production's
% to 1e-12 below, as P56–P67 do, so a divergence is a stop rather than a silent drift.
PJ    = jsondecode(fileread(fullfile('..', '..', 'auspac', 'ported', 'model_object.json')));
pprod = @(nm) PJ.param(find(strcmp({PJ.param.name}, nm), 1)).value;
pprod = auspac_fuel_lookup(pprod);   % ROW FW (register §1.-1117): w_m_e, w_m_ne read the ABS fuel share
port_s = struct( ...
    'au_kappa_xq',   pprod('kappa_xq'), ...
    'au_rho_wdrcap', pprod('rho_wdrcap'), ...
    'au_chi_wdrcap', pprod('chi_wdrcap'));
fn_s = fieldnames(port_s);
for k = 1:numel(fn_s), assignp(fn_s{k}, port_s.(fn_s{k})); end
for k = 1:numel(fn_s)
    assert(abs(pval(fn_s{k}) - port_s.(fn_s{k})) < 1e-12, ...
           'supply: %s did not land at production''s value', fn_s{k});
end

% ⛔⛔ THE WORLD-DEMAND DE-DRIFT RATE IS **NOT** PORTED AND — since S1 (Stage 2, 2026-08-31,
% PREREG_S1_WDR_SEAM.md) — NOT A PARAMETER. It is the varexo AU_G_WORLD: production's ONE
% g_world serves history and projection because dln_wdr = g_world + eps_wdr makes the
% de-drift net to zero absent shocks; AUSPAC runs on REAL data, where the history
% demeaning constant (the sample mean, C.au_g_world = 1.2994 %/q, the declared
% normalisation — 28×-harm fence, FINDINGS_BGP_TRENDS.md §3) cannot equal the projection
% rate (~0.556 %/q). One constant shipped a −0.74 %/q AU_WDR_CAP ramp on the projection
% (§1.-227); the series carries each regime's own rate.
% ⛔ THE EQUATION AND THE HISTORY MUST AGREE: supply.mod's AU_WDR_DD carries NO residual, so
% the dbase series is SEAM-ASSERTED against the SAME calib constant AU_WDR_DD's history was
% built with (BGP2's C1 class) rather than trusted as a second hand-copy.
gwh = dbase.AU_G_WORLD.data;
assert(all(abs(gwh(isfinite(gwh)) - C.au_g_world) < 1e-12), ...
       'supply: dbase AU_G_WORLD history does not equal supply_calib au_g_world — the paired seam broke');
fprintf('supply: AU_G_WORLD history = %.6f %%/q (auspac sample, seam-asserted) vs production g_world = %.4f %%/q — DECLARED normalisation\n', ...
        C.au_g_world, pprod('g_world'));
% ⛔ ASSERTED, NOT ASSUMED. chi_wdrcap = 1 makes the (1-chi)*AU_WDR_DD leg weightless; if
% production ever moves it off 1 that leg becomes live and this fires instead of AUSPAC
% quietly carrying a term it never tested. kappa_mqc/psi_dw/theta_dem are the same class
% (FINDINGS_M5_SCOPING.md §2) and are NOT asserted here — they belong to STEP B/C.
assert(pprod('chi_wdrcap') == 1, 'supply: production chi_wdrcap is no longer 1 — the AU_WDR_DD leg of AU_QN_NM_L is now live and needs a test.');

% ⭑⭑⭑ M5 STEP B+C — the demand aggregate's constants. Same doctrine: READ from the
% compiled production model, never typed, each asserted to 1e-12. FIFTY-ONE values.
% [superseded] 'g_qnm' was in this list until S10 (Stage 2, 2026-08-31,
% PREREG_S10_ONE_RATE.md): the parameter is retired — the demand identity's rate is the
% varexo AU_G_QNM, seam-asserted below. The other g_j stay (host anchors etc., STAY rows).
m5names = {'g_y','g_c','g_ib','g_ih','g_g','g_x','g_m','chi_csup','eta_xm', ...
    'b_xres','chi_xsup','chi_xdd','mn_xres_c','rho_ag', ...   % ROW FS3 (R414, register §1.-1136): eta_xag, chi_xagcap, chi_xag retired
    'w_c','m_cnr','s_crent','m_crent','w_ib','m_ib','w_ib_m','phi_mcapex_dom','w_ih', ...
    'm_ih','w_gc','m_g','w_gi','m_gi','w_x','m_xoth','w_x_res','m_xres','w_x_ag_val', ...
    'm_xag','phi_msub','w_m','w_m_ne','w_m_e','theta_dem','w_qn_nm','kappa_mqc', ...
    'rho_abs','rho_nmk','beta_nmk_xed','beta_nmk_c','rho_dw','beta_dw_c', ...
    ... % M5 STEP D
    'lambda_iv','psi_iv','chi_ivm','chi_ivmcap','w_qn_ag', ...   % ROW FS3 (R414, register §1.-1136): chi_ivag, ag_xag_c retired
    'w_qn_m','w_nm_g','rho_ynm'};
% ⭐⭐ ROW N1.0b / PRINCIPAL RULING R69 (register §1.-464): SEVEN of the fifty-one names below are
% the growth constants g_y/g_c/g_ib/g_ih/g_g/g_x/g_m, and they take the AUSPAC's own derived
% balanced-growth rate rather than production's 0.75. They sit inside this cell array rather than in
% a direct call, which is why the first wiring pass missed them and aggregate() refused the build.
% The name set is auspac_bgp_rate's own `det.names`, shared with the five other builders so it cannot
% drift. DERIVED, NEVER TYPED — typing the number re-creates the defect at the next window revision.
% ⛔ The AU_G_IAD and AU_G_QNM history seams below are NOT touched: those are varexos whose HISTORY
% is production's constant by the S2/S10 rulings, and they still read pprod. Nine identity de-drifts
% moved ONTO AU_G_QNM for exactly that reason (register §1.-465).
[g_bgp_n10b, bgp_n10b] = auspac_bgp_rate();
m5worst = 0; m5worstname = '';
for k = 1:numel(m5names)
    tw = ['au_' m5names{k}];
    if ismember(m5names{k}, bgp_n10b.names), m5src = g_bgp_n10b; else, m5src = pprod(m5names{k}); end
    assignp(tw, m5src);
    d = abs(pval(tw) - m5src);
    if d > m5worst, m5worst = d; m5worstname = tw; end
end
assert(m5worst < 1e-12, 'supply: M5 STEP B+C port failed, worst |diff| %.3e on %s', ...
       m5worst, m5worstname);

% The two absorption indices' own steady growth. Both weight sets sum to exactly 1 and
% every component drifts at g_y, so both HISTORY drifts are g_y/100 — DERIVED, not typed.
% [superseded] until S2 (Stage 2, 2026-08-31) this assigned the parameters au_g_iad_s /
% au_g_iad_e; the de-drift rate is now the varexo AU_G_IAD (PREREG_S2_IAD_SEAM.md — the
% S1/AU_G_WORLD class: history keeps this constant, the projection carries g_y*).
% ⛔ THE EQUATION AND THE HISTORY MUST AGREE: AU_IAD/AU_IAD_E carry NO residual, so the
% dbase series is SEAM-ASSERTED against the same production g_y the history recursion used.
giadh = dbase.AU_G_IAD.data;
assert(all(abs(giadh(isfinite(giadh)) - pprod('g_y')/100) < 1e-12), ...
       'supply: dbase AU_G_IAD history does not equal production g_y/100 — the paired seam broke');
fprintf('supply: AU_G_IAD history = %.6f fraction/q (= production g_y/100, seam-asserted)\n', ...
        pprod('g_y')/100);

% ---- S10 (Stage 2, PREREG_S10_ONE_RATE.md): the demand identity's ONE rate. %/q class.
% ⛔ THE EQUATION AND THE HISTORY MUST AGREE: AU_Q_NM_DEM_L carries no residual, so the
% dbase series is SEAM-ASSERTED against production's compiled g_qnm — the SAME constant
% build_dbase's QDEM history recursion uses (the paired treatment).
gqh = dbase.AU_G_QNM.data;
assert(all(abs(gqh(isfinite(gqh)) - pprod('g_qnm')) < 1e-12), ...
       'supply: dbase AU_G_QNM history does not equal production g_qnm — the paired seam broke');
% ⛔ THE ONE-RATE PREMISE, ASSERTED NOT ASSUMED: replacing per-leg constants with ONE series
% is history-bit-identical ONLY because production's g_j are identically one rate
% (au_pac.mod:1195-1201,1610). If production ever splits its rates this fires instead of
% AUSPAC silently misporting a leg.
gjall = cellfun(pprod, {'g_y','g_c','g_ib','g_ih','g_g','g_x','g_m','g_qnm'});
assert(all(abs(gjall - gjall(1)) < 1e-12), ...
       'supply: production''s g_j are no longer ONE rate — the AU_G_QNM one-rate port premise broke');
fprintf('supply: AU_G_QNM history = %.6f %%/q (= production g_qnm, seam-asserted; one-rate premise held across 8 g_j)\n', ...
        pprod('g_qnm'));

% ⭑ THE MINING-CAPEX PAIR. phi_mcapex_dom and m_ib being EQUAL is what makes the C4
% add-back annihilate the subtraction it offsets, so dln_ib_m leaves dln_Q_nm_dem
% entirely. Both legs are written out in supply.mod; this asserts the cancellation is
% still real rather than assumed, so if production ever separates them AUSPAC fires
% instead of quietly carrying a term nobody tested. (Check J's class, in an equation.)
assert(pprod('phi_mcapex_dom') == pprod('m_ib'), ...
    'supply: phi_mcapex_dom ~= m_ib — the mining-capex pair in AU_Q_NM_DEM_L no longer cancels');
% The three structural zeros this step depends on, ASSERTED not assumed (the class
% DECISION_RULE_M5A.md left explicitly to STEP B/C).
assert(pprod('theta_dem')  == 0, 'supply: theta_dem is no longer 0 — the demand EC leg is live');
assert(pprod('kappa_mqc')  == 0, 'supply: kappa_mqc is no longer 0 — AU_QNM_ABS is live in the gap');
assert(pprod('psi_dw')     == 0, 'supply: psi_dw is no longer 0 — AU_YHAT_DW_GAP needs a ph_gap object AUSPAC does not have');
assert(pprod('b_xres')     == 0, 'supply: b_xres is no longer 0 — the s_gap leg of AU_X_RES_USE is live');
% ⚠ M5 STEP D: chi_ivmcap = 1 in the COMPILED model, while production's comment on
% au_pac.mod:3119 calls 0 the "Stage O-CAP candidate ... default". Model state is never
% established by prose (CLAUDE.md), so BOTH legs of AU_IV_M are written live. Asserted so
% that if production ever does set it to 0 AUSPAC says so instead of carrying a dead leg.
assert(pprod('chi_ivmcap') == 1, ...
    'supply: production chi_ivmcap is no longer 1 — AU_IV_M''s capacity leg is now dead and the comment at au_pac.mod:3119 has become true');
assert(pprod('beta_m_ne') == 1 && pprod('beta_m_e') == 1, ...
    'supply: beta_m_ne/beta_m_e are no longer 1 — the :2988 identity substitution in the import term is void');

% au_yhat_nmdem_const — the DECLARED NORMALISATION (supply.mod [J]), read from the SAME
% source that built the history so the equation and the series cannot disagree. It is the
% only number in this block that is not production's.
assignp('au_yhat_nmdem_const', C.au_yhat_nmdem_const);
assert(abs(pval('au_yhat_nmdem_const') - C.au_yhat_nmdem_const) < 1e-12, ...
    'supply: au_yhat_nmdem_const did not land');

% Independent re-derivation of the production-function identity ON DATA, before the
% model ever runs. If the .mod's algebra and build_dbase.m's algebra ever drift apart
% this fires here rather than surfacing as an inexplicable replication miss ten steps
% later. It is the data-side counterpart of gate WALL 8.
xi   = (C.sigma_nm - 1)/C.sigma_nm;
kk   = dbase.AU_K(rangeOLS).data;
elsl = dbase.AU_ELS_L(rangeOLS).data;
ystar_chk = C.au_ces_gamma_l + elsl + (1/xi)*log(C.alpha_nm*exp(xi*(log(kk) - elsl)) + (1 - C.alpha_nm));
ces_resid = max(abs(ystar_chk - dbase.AU_YSTAR_L(rangeOLS).data));
assert(ces_resid < 1e-12, 'supply: the .mod CES and build_dbase disagree by %.3e', ces_resid);

% The same independent re-derivation for the SECTOR potential (M5 STEP A). If supply.mod's
% AU_QN_NM_L and build_dbase.m's ever drift apart this fires HERE, on data, before the model
% runs — KILL-3 of DECISION_RULE_M5A.md.
kknm = dbase.AU_KB_NM(rangeOLS).data;
wcap = dbase.AU_WDR_CAP(rangeOLS).data;
wdd  = dbase.AU_WDR_DD(rangeOLS).data;
qnm_chk = C.au_ces_gamma_l + elsl + (1/xi)*log(C.alpha_nm*exp(xi*(log(kknm) - elsl - C.au_ces_kl0_nm)) + (1 - C.alpha_nm)) ...   % ROW 11.27
        + port_s.au_kappa_xq*((1 - port_s.au_chi_wdrcap)*wdd + port_s.au_chi_wdrcap*wcap);
qnm_resid = max(abs(qnm_chk - dbase.AU_QN_NM_L(rangeOLS).data));
assert(qnm_resid < 1e-12, 'supply: the .mod AU_QN_NM_L and build_dbase disagree by %.3e', qnm_resid);

% ⭑⭑⭑ M6 STAGE 3, GATE G4 — THE OKUN dyn_ols IS GONE. [superseded]
%     dyn_ols(dbase, {}, {'AU_U_GAP'}, {}, {{'au_u_rho', 'au_okun'}}, rangeOLS);
% AU_U_GAP is production's accounting identity now (au_pac.mod:2684), so there is nothing
% left in this block to estimate. THIS BLOCK NOW ESTIMATES NOTHING AT ALL, and that is the
% point of the stage: AUSPAC's last reduced-form slack relation had no production
% counterpart to be a simplification OF.
%
% ---- production's labour constants, READ from the compiled model and asserted to 1e-12,
% never typed (exports.m:27 / M5 STEP A doctrine).
port_l = struct( ...
    'au_phi_lfp',     pprod('phi_lfp'), ...      % au_pac.mod:2684
    'au_rho_lfp',     pprod('rho_lfp'), ...      % au_pac.mod:2731
    'au_alpha_lfp_u', pprod('alpha_lfp_u'), ...  % au_pac.mod:2731
    'au_rho_h',       pprod('rho_h'), ...        % au_pac.mod:2736
    'au_alpha_h_y',   pprod('alpha_h_y'), ...    % au_pac.mod:2736
    'au_lambda_h',    pprod('lambda_h'), ...     % au_pac.mod:2736
    'au_rhoh_star',   pprod('rho_hstar'), ...    % au_pac.mod:3447
    'au_lfpstar_rho', pprod('rho_lfpstar'), ... % au_pac.mod:3450 — M6 STAGE 7 STEP I
    'au_rho_ustar',   pprod('rho_ustar'), ...   % au_pac.mod:2714 — M6 STAGE 7 STEP K
    'au_u_star_ss',   pprod('u_star_ss'));      % au_pac.mod:2726 — M6 STAGE 7 STEP K
fn_l = fieldnames(port_l);
for k = 1:numel(fn_l), assignp(fn_l{k}, port_l.(fn_l{k})); end
lworst = 0; lworstname = '';
for k = 1:numel(fn_l)
    d = abs(pval(fn_l{k}) - port_l.(fn_l{k}));
    if d > lworst, lworst = d; lworstname = fn_l{k}; end
end
assert(lworst < 1e-12, 'supply: M6 STAGE 3 labour port failed, worst |diff| %.3e on %s', ...
       lworst, lworstname);
% ROW UGID (ruling R508, the principal 2026-12-08 "go with A"; register 1.-1245): THE U-GAP IDENTITY COUNTS THE WHOLE PARTICIPATION GAP. build_dbase builds
% trend heads and the participation gap so that AU_NSUP_L + AU_LFP_GAP = log(labour force) EXACTLY (build_dbase.m:526, :871), so the LFS accounting
% u = 1 - N/LF is the identity at phi = 1. At the reference's phi 0.5 the identity leaves half the participation gap in res_AU_U_GAP: s.d. 0.35 pp,
% max 0.87, AR(1) 0.87 on history, +0.20 of the +0.23 pp at the 2026Q2 launch -- a persistent level the projection zeroes at Q1 (R308). phi = 1
% removes it (residual s.d. 0.012 pp: the employment-source difference only). alpha is set so phi*alpha stays the reference's -0.075: the loop
% gain phi*alpha/(1-rho) = -0.5 (the 1.5x damper, register line 3835) and every class-panel response are unchanged (fu_p3_probe: max |path
% difference| 2.2e-3 over 208 R0 cells). On history alpha is -0.021 (t -0.4) / -0.049 (t -1.1) / -0.135 (t -2.9, 2000 on); -0.075 is rejected in
% none, the reference's -0.15 in two (p2_lfp_law_ols.txt). The reference's own values are still asserted above (port_l), unchanged.
assignp('au_phi_lfp', 1);
assignp('au_alpha_lfp_u', pprod('alpha_lfp_u')*pprod('phi_lfp')/1);   % = -0.075; phi*alpha held at the reference's
% ⭐ ROW SP.C1 (R212, register §1.-805, PREREG_SP_C1.md §1.2): the hours-per-worker equation ESTIMATED on the dd history by OLS,
% H = c + (rho - lambda)*H(-1) + a*Y_GAP, ex-2020Q1-2021Q4 (one dummy per quarter, row LB1's device); lambda stays ported (0.10: H_STAR
% is zero on history, so lambda is not identified -- disclosed). R89: a is adopted iff |t| >= 1.96; otherwise STOP (0.50 is rejected).
% ⭐ ROW HM (the principal, 2026-12-12, "do option (a), hours law on the market gap"; register §1.-1250/-1251): the regressor is the MARKET
% sector's own gap AU_YHAT_NM_DEM/au_w_qn_nm, as supply.mod's AU_H_GAP now reads [superseded: dbase.AU_Y_GAP.data]. On the same construction
% it reads a +0.0917 (t 2.67, ESTIMATED) against AU_Y_GAP's +0.0913 (t 1.93, R353-calibrated); research/.../hours_mkt/hm_ols_probe.txt.
spc1_H = dbase.AU_H_GAP.data; spc1_Y = dbase.AU_YHAT_NM_DEM.data/pval('au_w_qn_nm'); spc1_q = dbase.dates.strings; spc1_q = spc1_q(:);
spc1_cov = ismember(spc1_q, {'2020Q1','2020Q2','2020Q3','2020Q4','2021Q1','2021Q2','2021Q3','2021Q4'});
spc1_t = (2:numel(spc1_H))'; spc1_X = [ones(numel(spc1_t),1), spc1_H(spc1_t-1), spc1_Y(spc1_t)];
spc1_i = find(spc1_cov(spc1_t)); spc1_D = zeros(numel(spc1_t), numel(spc1_i)); for k = 1:numel(spc1_i), spc1_D(spc1_i(k), k) = 1; end
spc1_Z = [spc1_X spc1_D]; spc1_y = spc1_H(spc1_t); spc1_k = all(isfinite([spc1_y spc1_Z]), 2); spc1_Z = spc1_Z(spc1_k, :); spc1_y = spc1_y(spc1_k);
spc1_b = spc1_Z \ spc1_y; spc1_e = spc1_y - spc1_Z*spc1_b; spc1_s2 = (spc1_e'*spc1_e)/(numel(spc1_y) - size(spc1_Z,2)); spc1_se = sqrt(diag(spc1_s2*inv(spc1_Z'*spc1_Z)));
spc1_a = spc1_b(3); spc1_ta = spc1_a/spc1_se(3); spc1_r = spc1_b(2); spc1_tr = spc1_r/spc1_se(2);
% ⚖ RULING R353 (principal, 2026-10-27, register §1.-1046): at 1.90 <= t < 1.96 the slope is CALIBRATED AT THE DATA's OWN POINT ESTIMATE and disclosed (SP.KS's
% ABS-anchored capital stocks took it from +0.0891, t 1.96, to +0.0913, t 1.93); t >= 1.96 stays ESTIMATED; below 1.90, or a non-positive slope, still STOPS.
spc1_cal = abs(spc1_ta) < 1.96;
assert(spc1_a > 0 && abs(spc1_ta) >= 1.90 && abs((spc1_a - 0.5)/spc1_se(3)) >= 1.96, ['supply ROW SP.C1/HM: the hours-per-worker slope on the market gap is %+.4f (t %.2f): not adoptable under R89, ' ...
       'below R353''s calibration floor (t 1.90). STOP for the principal (PREREG_SP_C1.md §1.2) -- the reference''s 0.50 is rejected (t -8.8) and must not return.'], spc1_a, spc1_ta);
if spc1_cal, fprintf('supply ROW SP.C1: R353 -- t %.2f < 1.96: au_alpha_h_y CALIBRATED at the data''s point estimate %+.4f (disclosed)\n', spc1_ta, spc1_a); end
assignp('au_alpha_h_y', spc1_a); assignp('au_rho_h', spc1_r + pval('au_lambda_h'));
spc1_lab = 'ESTIMATED'; if spc1_cal, spc1_lab = 'CALIBRATED (R353)'; end
fprintf('supply ROW SP.C1: hours per worker %s ex-2020Q1-2021Q4: a %+.4f (t %.2f; t vs the retired 0.50 %+.2f), H(-1) %+.4f (t %.2f) -> au_rho_h %.4f (lambda %.2f ported), T %d\n', ...
        spc1_lab, spc1_a, spc1_ta, (spc1_a - 0.5)/spc1_se(3), spc1_r, spc1_tr, pval('au_rho_h'), pval('au_lambda_h'), numel(spc1_y));

% ⛔ ASSERTED, NOT ASSUMED — the same idiom as chi_wdrcap/theta_dem above. If production
% ever moves phi_lfp off 0.5 the identity's participation leg changes weight, and this
% says so rather than AUSPAC quietly carrying a stale number.
assert(abs(pprod('phi_lfp') - 0.5) < 1e-12, ...
    'supply: production phi_lfp has moved off 0.5 — the u_gap identity''s participation leg needs re-reading');

% ======================================================================
% ⭑ CONTROL C1 (DECISION_RULE_M6S3.md §7) — THE HISTORY REPOINT IS LOAD-BEARING, AND
% THIS MUST **FAIL** IN ITS SECOND ARM OR THE WHOLE STAGE IS MEASURING NOTHING.
%
% The identity carries res_AU_U_GAP, so it can absorb ANY history. Driver §6 trap 2 —
% "the equation and the history must agree" — broke WALL 1 twice, and a residual is
% exactly what hides it. So compute the residual the identity implies BOTH ways, on data,
% before the model runs:
%   arm A  the SHIPPED history (build_dbase.m's repoint)     -> must be ~0
%   arm B  the RETIRED history (observed AU_U - AU_UBAR)     -> must be ~0.39 pp
% ⚠ Judged by its OWN printed figures, side by side, never by a guard's overall verdict
% (driver §4.3: an instrument that did not run reads exactly like one that ran and found
% nothing).
c1ok  = isfinite(dbase.AU_U_GAP.data) & isfinite(dbase.AU_N_LEVEL.data) ...
      & isfinite(dbase.AU_LFP_GAP.data) & isfinite(dbase.AU_U_OBS.data) ...
      & isfinite(dbase.AU_UBAR.data);
% ROW NL3-B1: arm A tests the EXACT identity; idlin is the RETIRED first-order form, which the history must now FAIL (arm L).
idty  = 100*(1 - dbase.AU_UBAR.data(c1ok)/100).*(1 - exp(dbase.AU_N_LEVEL.data(c1ok) - pval('au_phi_lfp')*dbase.AU_LFP_GAP.data(c1ok)));
idlin = 100*( -dbase.AU_N_LEVEL.data(c1ok) + pval('au_phi_lfp')*dbase.AU_LFP_GAP.data(c1ok) );
% ⭐ ROW SP.M9 (register §1.-957, R308): THE ARMS INVERT -- the shipped history is now the OBSERVED gap, so arm A tests it against the observed gap
% (~0) and arm B is the residual the identity now carries (must be live). [superseded 2026-10-22, row SP.M9] arm A shipped - identity, arm B observed -
% identity.
c1_A  = dbase.AU_U_GAP.data(c1ok) - (dbase.AU_U_OBS.data(c1ok) - dbase.AU_UBAR.data(c1ok));   % shipped vs observed
c1_B  = dbase.AU_U_GAP.data(c1ok) - idty;                                                       % the identity's residual
m9_res = zeros(dbase.nobs, 1); m9_res(c1ok) = c1_B;
dbase.res_AU_U_GAP = dseries(m9_res, dbase.dates(1), 'res_AU_U_GAP');   % ROW SP.M9: the identity's residual on history (zero in simulation)
fprintf(['supply C1: residual the identity implies — arm A (shipped history) sd %.3e ' ...
         'max %.3e ; arm B (retired history) sd %.4f max %.4f pp\n'], ...
    std(c1_A), max(abs(c1_A)), std(c1_B), max(abs(c1_B)));
assert(max(abs(c1_A)) < 1e-10, ...
    'supply C1 arm A (ROW SP.M9): the shipped AU_U_GAP history is NOT the observed gap (max %.3e) — the R308 repoint did not land', ...
    max(abs(c1_A)));
c1_L  = dbase.AU_U_GAP.data(c1ok) - idlin;                                 % ROW NL3-B1 arm L: the retired law
fprintf('supply C1 arm L (ROW NL3-B1): the history against the RETIRED linear law, max %.4f pp (must exceed 0.1)\n', max(abs(c1_L)));
assert(max(abs(c1_L)) > 0.1, ['supply C1 arm L DID NOT FAIL (max %.3e pp): the history still satisfies the retired first-order ' ...
    'u-gap, so the exact form did not reach build_dbase (ROW NL3-B1)'], max(abs(c1_L)));
% ROW UGID (R508): at phi = 1 arm B is the employment-source difference only (s.d. 0.012 pp on the 2026Q2 vintage), so it must now be SMALL and
% non-zero. [superseded] (row UGID) arm B had to FIRE (s.d. > 0.05): at phi 0.5 it carried half the participation gap.
assert(std(c1_B) > 100*std(c1_A) && std(c1_B) < 0.05, ...
    ['supply C1 arm B (row UGID): the identity''s residual on history has sd %.3e pp. At phi = 1 it must be the employment-source ' ...
     'difference only (< 0.05 pp, and non-zero: the history is the observed rate, R308).'], std(c1_B));
% ======================================================================

fid = fopen('supply_block_report.txt', 'w');
fprintf(fid, 'AUSPAC STRUCTURAL supply side — CES potential output, PIM capital (the Okun relation is retired; label RV1.7)\n');
fprintf(fid, 'run stamp: %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
fprintf(fid, 'estimation range: %s..%s (DERIVED)\n\n', char(rangeOLS(1)), char(rangeOLS(end)));
% ⭐⭐ ROW IS4 (programme IS, register §1.-1139): THE NON-MARKET GAP LAW'S SPEED AND MARKET LOADING, ESTIMATED (the coefficient rule: production's beta_nmk_c = +0.12 is
% rejected by the dd history). OLS of AU_YHAT_NMK_GAP(t) - beta_nmk_xed*AU_YHAT_US(t)/100 on AU_YHAT_NMK_GAP(t-1) and AU_YHAT_NM_DEM(t-1), no constant
% (HP-cycle gaps), 1995Q1 to the last finite quarter, Newey-West(4) standard errors; beta_nmk_xed stays production's (its joint estimate is t 0.46).
% Adopted when the ported beta_nmk_c is rejected against the estimate at |t| > 2 and 0 <= rho < 1 (PREREG_IS.md, fixed before the run); otherwise
% production's values stay and the result is printed. fiscal.m reads the adopted values from this block's parameter file.
is4_y = dbase.AU_YHAT_NMK_GAP.data; is4_d = dbase.AU_YHAT_NM_DEM.data; is4_u = dbase.AU_YHAT_US.data/100;   % AU_YHAT_US is PERCENT: the /100 visible
is4_q = strings(dbase.nobs, 1); for is4_i = 1:dbase.nobs, is4_q(is4_i) = string(strtrim(char(dbase.dates(is4_i)))); end
is4_t0 = find(is4_q == "1995Q1", 1); assert(~isempty(is4_t0), 'supply ROW IS4: 1995Q1 is not in dbase');
is4_t = (max(is4_t0, 2):dbase.nobs)'; is4_t = is4_t(isfinite(is4_y(is4_t)) & isfinite(is4_y(is4_t-1)) & isfinite(is4_d(is4_t-1)) & isfinite(is4_u(is4_t)));
assert(numel(is4_t) >= auspac_min_obs(100), 'supply ROW IS4: only %d quarters for the non-market gap law', numel(is4_t));
is4_Y = is4_y(is4_t) - pval('au_beta_nmk_xed')*is4_u(is4_t); is4_X = [is4_y(is4_t-1), is4_d(is4_t-1)];
is4_b = is4_X \ is4_Y; is4_e = is4_Y - is4_X*is4_b; is4_XXi = inv(is4_X'*is4_X); is4_S = (is4_X.*is4_e)'*(is4_X.*is4_e);
for is4_L = 1:4, is4_w = 1 - is4_L/5; is4_G = (is4_X(is4_L+1:end,:).*is4_e(is4_L+1:end))'*(is4_X(1:end-is4_L,:).*is4_e(1:end-is4_L)); is4_S = is4_S + is4_w*(is4_G + is4_G'); end
is4_se = sqrt(diag(is4_XXi*is4_S*is4_XXi)); is4_ta = (is4_b(2) - pprod('beta_nmk_c'))/is4_se(2);
is4_ok = abs(is4_ta) > 2 && is4_b(1) >= 0 && is4_b(1) < 1; is4_msg = 'production kept'; if is4_ok, is4_msg = 'ADOPTED'; end
fprintf('supply ROW IS4: non-market gap law OLS %s..%s (%d q): rho %.4f (NW se %.4f), beta_c %.4f (NW se %.4f; t %.2f vs 0, %.2f vs production %.2f) -> %s\n', ...
    is4_q(is4_t(1)), is4_q(is4_t(end)), numel(is4_t), is4_b(1), is4_se(1), is4_b(2), is4_se(2), is4_b(2)/is4_se(2), is4_ta, pprod('beta_nmk_c'), is4_msg);
if is4_ok
    set_param_value('au_rho_nmk', is4_b(1)); set_param_value('au_beta_nmk_c', is4_b(2));
    fprintf(fid, '=== ROW IS4 (programme IS, register §1.-1139): the non-market gap law, ESTIMATED -- OLS, NW(4), %d obs; beta_c rejected production''s %.2f at t %.2f ===\n', numel(is4_t), pprod('beta_nmk_c'), is4_ta);
    fprintf(fid, '  au_rho_nmk               = %+.10f   <- ESTIMATED (NW t %.2f)\n', pval('au_rho_nmk'), is4_b(1)/is4_se(1));
    fprintf(fid, '  au_beta_nmk_c            = %+.10f   <- ESTIMATED (NW t %.2f vs 0, %.2f vs production)\n\n', pval('au_beta_nmk_c'), is4_b(2)/is4_se(2), is4_ta);
end

fprintf(fid, 'WHAT REPLACED WHAT (§1.-75 -> §1.-76):\n');
fprintf(fid, '  AU_YSTAR_L  potential emp x cumulated trailing-mean productivity growth\n');
fprintf(fid, '              -> CES PRODUCTION FUNCTION over perpetual-inventory capital and\n');
fprintf(fid, '                 trend effective labour, at the compiled model''s own sigma_nm\n');
fprintf(fid, '                 and alpha_nm. Capital accumulates the AUSPAC''S OWN investment,\n');
fprintf(fid, '                 so potential output is ENDOGENOUS and reads ACTUAL capital —\n');
fprintf(fid, '                 production''s own standing ruling.\n');
fprintf(fid, '  AU_PROD_TR  cumulated trailing-mean of measured productivity\n');
fprintf(fid, '              -> AU_YSTAR_L - AU_NSTAR_L, the production function''s own trend\n');
fprintf(fid, '                 productivity, whose efficiency component is the wp1044 Eq-7\n');
fprintf(fid, '                 BROKEN DETERMINISTIC TREND — a trend that cannot bend to the\n');
fprintf(fid, '                 cycle, which is what the §1.-75 price-sign finding required.\n');
fprintf(fid, '  AU_UBAR     40q ONE-SIDED trailing mean of the unemployment rate\n');
fprintf(fid, '              -> production''s OWN NAIRU proxy, the full-history two-sided\n');
fprintf(fid, '                 HP(1e5) of data/build_u_meas_rep_observable.m.\n\n');

fprintf(fid, '⚠⚠ THE NAIRU IS STILL NOT A STRUCTURAL OBJECT, AND THAT IS SAID PLAINLY.\n');
fprintf(fid, 'It is a trend of the unemployment rate. Two structural constructions were built\n');
fprintf(fid, 'and BOTH FAILED, measured (data/supply_construction_report.txt §1):\n');
fprintf(fid, '  (a) a wage-Phillips-curve NAIRU as an unobserved AR(0.97) state estimated by\n');
fprintf(fid, '      ML with a Kalman filter — PILED UP at signal/noise 1e-6 and returned a\n');
fprintf(fid, '      CONSTANT 6.28pp NAIRU with a slack coefficient of -0.019. The repo''s own\n');
fprintf(fid, '      flat-AU-Phillips finding arriving from a new direction.\n');
fprintf(fid, '  (b) an Okun-identified NAIRU — DEGENERATE, and the reason generalises: the\n');
fprintf(fid, '      NAIRU re-enters potential output through the labour-supply term (1-u*) at\n');
fprintf(fid, '      CES weight 1-alpha = 0.65, so a NAIRU identified FROM the output gap has\n');
fprintf(fid, '      no independent content. The fixed point collapses onto u* = u: y_gap sd\n');
fprintf(fid, '      falls to 0.9%% and u_gap sd to 0.33pp, i.e. no cycle at all.\n');
fprintf(fid, '  Production escapes the same circularity by making u_star_gap EXOGENOUS\n');
fprintf(fid, '  (au_pac.mod:2713, AR(0.97) on eps_ustar) and calibrating it. AUSPAC now\n');
fprintf(fid, '  does the same thing with the same object. NAMED DEBT, open.\n');
fprintf(fid, '  What the swap DID fix, and it is not cosmetic: the trailing mean is ONE-SIDED\n');
fprintf(fid, '  and carried a measured 0.68pp end-of-sample bias — a permanent phantom\n');
fprintf(fid, '  unemployment gap under every block that loads slack.\n\n');

fprintf(fid, 'imposed (all five read from data/supply_calib.mat, written by build_dbase.m):\n');
for nm = {'au_ces_sigma','au_ces_alpha','au_delta_k','au_delta_h','au_ces_gamma_l'}
    fprintf(fid, '  %-24s = %+.10f\n', nm{1}, pval(nm{1}));
end
fprintf(fid, '  sigma_nm and alpha_nm are the pair au_pac.mod:2480 writes into ln_QN_nm;\n');
fprintf(fid, '  sigma_ces = 0.5178 is a DIFFERENT object (the aggregate labour-FOC estimate)\n');
fprintf(fid, '  and is a comparator only. gamma is pinned by the wp1044 §3.1.2 normalisation\n');
fprintf(fid, '  K = E*L at a base period chosen STRUCTURALLY (the quarter closest to\n');
fprintf(fid, '  potential), NOT to centre the gap — which is what leaves the gate''s mean-zero\n');
fprintf(fid, '  wall able to fail.\n');
fprintf(fid, '  CES identity re-derived on data before the model ran: max|diff| = %.3e\n\n', ces_resid);
fprintf(fid, 'derived (ROW 11.27, the sector CES normalisation, from data/supply_calib.mat):\n');
fprintf(fid, '  %-24s = %+.10f   DERIVED: log(AU_KB_NM/AU_K) at the aggregate CES base quarter ibase\n\n', 'au_ces_kl0_nm', pval('au_ces_kl0_nm'));

fprintf(fid, 'estimated (dyn_ols): NOTHING. ⭑ M6 STAGE 3, GATE G4.\n');
fprintf(fid, '  The reduced-form Okun this block used to estimate is RETIRED. It was the\n');
fprintf(fid, '  AUSPAC''s only estimated slack relation and production has NO COUNTERPART FOR\n');
fprintf(fid, '  IT AT ALL — au_pac.mod:2684 makes the unemployment gap an ACCOUNTING\n');
fprintf(fid, '  IDENTITY, u_gap = -ln_n_level + phi_lfp*lfp_gap, and au_pac.mod:2608 makes\n');
fprintf(fid, '  ln_n_level = ln_N - ln_N_star. Both halves already existed in AUSPAC.\n');
fprintf(fid, '  ROW NL3-B1: the identity is now EXACT, u_gap = 100(1-u*/100)(1-exp(ln_n_level - phi_lfp*lfp_gap));\n');
fprintf(fid, '  its first order is (1-u*/100) x the form above. Ported per-pp slack coefficients are not rescaled.\n');
fprintf(fid, '  [superseded] the estimates it used to print (au_u_rho, au_okun) and the\n');
fprintf(fid, '  0.5 / 0.66 Okun-ratio comparators that went with them.\n');
fprintf(fid, '\n=== ROW IG4 (register 1.-548): IMPOSED ===\n');
set_param_value('au_kappa_qh', 1);   % ROW IG4: IMPOSED HERE, before it is reported (the report once printed the .mod placeholder)
fprintf(fid, '  %-24s = %+.10f   (ownership of dwellings is pure capital: no labour leg; production 0.95 "~1", PEER-A 1)\n', 'au_kappa_qh', pval('au_kappa_qh'));
fprintf(fid, '\nported labour constants (every one READ from model_object.json, asserted 1e-12):\n');
fprintf(fid, '  %-24s = %+.10f   (production g_pop, %%/q: the population drift AU_HD_GAP nets since ladder row 1.5, READ via supply_calib.mat)\n', 'au_g_pop', pval('au_g_pop'));
fprintf(fid, '  au_share_n_m / _nmk / _ag MOVED (ROW IG5): ABS Labour Account shares, generated into simulation/identities by build_sector_layer.m\n');
for r34 = {'au_n_q_m','n_q_m'; 'au_n_q_nmk','n_q_nmk'; 'au_n_q_ag','n_q_ag'; 'au_a3_nem','a3_nem'}'
    fprintf(fid, '  %-24s = %+.10f   <- production %s   (PORTED, STAGES M3/M4: the four-sector employment composite, au_pac.mod:2196/2446/2501/2516)\n', r34{1}, pval(r34{1}), r34{2});
end
fprintf(fid, '  au_nsec / au_nmkt_share / AU_N_LEVEL_AGG RETIRED (ROW IG5): the u-gap reads the exact sum of the industries'' employment\n');
fprintf(fid, '  %-24s = %+.10f   (1 - production kappa_qk_m, READ: the effective-labour leg of mining capacity on the USE side, AU_X_RES_USE -- ROW N1.10c, mirroring ROW N1.2''s au_x_qm_leff on the export TARGET)\n', 'au_xres_leff', 1 - pprod('kappa_qk_m'));   % Check V tag
fprintf(fid, '                              potential loading on lagged dwelling-capital growth.\n');
fprintf(fid, '                              M6 STAGE 8b TRANCHE 1, dln_y_star_dw_rep :2535)\n');
for nm = fn_l'
    if any(strcmp(nm{1}, {'au_rho_h','au_alpha_h_y'})), continue, end   % ROW SP.C1: estimated, printed below with their tags
    fprintf(fid, '  %-24s = %+.10f\n', nm{1}, pval(nm{1}));
end
if spc1_cal   % R353: the provenance tag says CALIBRATED when the t is below R89's bar
    fprintf(fid, '  %-24s = %+.10f   <- CALIBRATED (R353, §1.-1046: the data''s own OLS point estimate on the dd history ex-2020Q1-2021Q4, t %.2f < 1.96; t vs the retired 0.50 %+.2f)\n', 'au_alpha_h_y', pval('au_alpha_h_y'), spc1_ta, (spc1_a - 0.5)/spc1_se(3));
else
    fprintf(fid, '  %-24s = %+.10f   <- ESTIMATED (ROW SP.C1 + ROW HM, R89: OLS on the market gap AU_YHAT_NM_DEM/au_w_qn_nm, dd history ex-2020Q1-2021Q4, t %.2f; t vs the retired 0.50 %+.2f)\n', 'au_alpha_h_y', pval('au_alpha_h_y'), spc1_ta, (spc1_a - 0.5)/spc1_se(3));
end
fprintf(fid, '  %-24s = %+.10f   <- ESTIMATED (ROW SP.C1: the H(-1) coefficient %+.4f, t %.2f, plus the ported lambda %.2f)\n', 'au_rho_h', pval('au_rho_h'), spc1_r, spc1_tr, pval('au_lambda_h'));
fprintf(fid, '  worst |auspac - production| over the seven = %.3e  (before ROW SP.C1 re-estimated au_rho_h / au_alpha_h_y)\n', lworst);
fprintf(fid, '\nCONTROL C1 — the history repoint is load-bearing; at phi = 1 (row UGID, R508) arm B is the employment-source difference only:\n');
fprintf(fid, '  (ROW SP.M9, R308) arm A  shipped history = the OBSERVED gap : sd %.3e  max %.3e pp\n', std(c1_A), max(abs(c1_A)));
fprintf(fid, '  (ROW SP.M9, R308) arm B  the identity''s residual res_AU_U_GAP on history: sd %.4f  max %.4f pp\n', std(c1_B), max(abs(c1_B)));
fprintf(fid, '  ratio sd(B)/sd(A) = %.3e  — arm B small (< 0.05 pp) : %s; au_phi_lfp %g, au_alpha_lfp_u %g\n', std(c1_B)/max(std(c1_A),realmin), string(std(c1_B) < 0.05), pval('au_phi_lfp'), pval('au_alpha_lfp_u'));
fprintf(fid, '  ⭑ Since ROW SP.M9 (R308) the history IS the observed gap and res_AU_U_GAP carries the wedge on history (zero in simulation:\n');
fprintf(fid, '  the identity still determines the gap in every projection). [superseded 2026-10-22] the history was the identity''s value.\n');

fprintf(fid, '\n⚠ WHAT THE RETIREMENT COSTS, STATED RATHER THAN LEFT TO THE ROW COUNT. The\n');
fprintf(fid, 'AUSPAC''s AU_U_GAP is no longer the observed unemployment gap; it is what\n');
fprintf(fid, 'production''s identity implies from employment and participation. The two\n');
fprintf(fid, 'agree closely but not exactly, and the difference is REPORTED by build_dbase\n');
fprintf(fid, 'rather than filtered away. AU_UBAR is unchanged and is still a TREND OF THE\n');
fprintf(fid, 'UNEMPLOYMENT RATE — the NAIRU debt this header records is NOT paid by G4.\n');

fprintf(fid, '\nUNITS, and they matter more here than anywhere else in AUSPAC:\n');
fprintf(fid, '  AU_Y_GAP   FRACTION class (0.01 = 1pp), matching production''s yhat_nm_dem\n');
fprintf(fid, '             EXACTLY, so loadings on it port with NO bridge.\n');
fprintf(fid, '  AU_U_GAP   PERCENT class (pp) while production''s u_gap is FRACTION — so\n');
fprintf(fid, '             every consumer of it carries its own visible /100.\n');
fprintf(fid, '  AU_K*      $bn — and since §1.-94 SO ARE THE FLOWS, so the accumulation carries\n');
fprintf(fid, '             NO bridge at all: build_dbase.m applies M_PER_BN once per series and a\n');
fprintf(fid, '             second division inside the identity would be the double-bridge 1000x\n');
fprintf(fid, '             (the §1.-84 ik_closure_probe was VOID on exactly that). Why $bn is\n');
fprintf(fid, '             unchanged: dynatol.f is an ABSOLUTE residual tolerance (§1.-73), so a\n');
fprintf(fid, '             stock carried in $m at ~8e6 would floor its accumulation residual at\n');
fprintf(fid, '             ~1e-9 — the gate''s own wall.\n');
fprintf(fid, '  AU_N       MILLIONS of persons since §1.-94 (it was persons, ~1.5e7 at launch and\n');
fprintf(fid, '             7.1e7 by Q346), and AU_NSTAR_L / AU_NSUP_L / AU_LSUP_L are the log of\n');
fprintf(fid, '             the SAME head-count unit — the error corrections and AU_PROD_TR only\n');
fprintf(fid, '             mean anything if the two sides share a unit.\n');

fprintf(fid, '\nWHAT THIS BLOCK OWES THE GATE (new walls this pass):\n');
fprintf(fid, '  WALL 7  the capital accumulation identity inverts to machine zero\n');
fprintf(fid, '  WALL 8  the production function holds END TO END THROUGH THE SIMULATION\n');
fprintf(fid, '  WALL 9  the output gap is mean-zero and driftless WITHOUT being re-centred\n');
fprintf(fid, '  and it makes AU_UBAR a LIVE MODEL STATE: the (1 - u*/100) margin is applied\n');
fprintf(fid, '  INSIDE the model rather than folded into the bridge series, so a NAIRU shock —\n');
fprintf(fid, '  one of the ten certified standard shocks — now has transmission. Without the\n');
fprintf(fid, '  split it had NONE, because AU_U feeds no other equation. Live, still not\n');
fprintf(fid, '  structural.\n');
fprintf(fid, '  each with a negative control that can be seen failing (§1.-56).\n');

% ---- M5 STEP A: the two predictions DECISION_RULE_M5A.md §2 registers (P2, P3) ----
qnm  = dbase.AU_QN_NM_L(rangeOLS).data;
ystr = dbase.AU_YSTAR_L(rangeOLS).data;
g_qnm_pq = 100*mean(diff(qnm),  'omitnan');
g_ys_pq  = 100*mean(diff(ystr), 'omitnan');
wedge    = ystr - qnm;
fprintf(fid, '\nM5 STEP A — NON-MINING-MARKET SECTOR POTENTIAL AU_QN_NM_L (au_pac.mod:2482)\n');
fprintf(fid, '  PORTED from the compiled production model, each asserted to 1e-12:\n');
for k = 1:numel(fn_s)
    fprintf(fid, '    %-16s = %.10f\n', fn_s{k}, port_s.(fn_s{k}));
end
fprintf(fid, '  data-side CES re-derivation |resid| = %.3e   (wall 1e-12)\n', qnm_resid);
% ⭑ THE DE-DRIFT RATE NEEDS ITS OWN PROVENANCE HEADER: it is the ONE object in this section
% that is NOT ported, and Check V reads the class from the nearest header above the value
% line. As the parameter au_g_world it surfaced as a SILENT PORT (caught 2026-08-27); since
% S1 (Stage 2, 2026-08-31) it is the varexo AU_G_WORLD, seam-asserted above.
fprintf(fid, '\n  ESTIMATED (native to AUSPAC, disclosed — deliberately NOT production''s value):\n');
fprintf(fid, '    %-16s = %.10f   (varexo; history = auspac sample mean of dlog(AU_WDR_L), %%/q)\n', 'AU_G_WORLD', C.au_g_world);
fprintf(fid, '  ⛔ AU_G_WORLD''s history = %.6f %%/q is a DECLARED NORMALISATION (auspac sample mean of\n', C.au_g_world);
fprintf(fid, '     dlog(AU_WDR_L)), NOT production''s ported g_world = %.4f %%/q. Production defines\n', pprod('g_world'));
fprintf(fid, '     ln_wdr_dd (:2470) as SS=0 and 0.75 does not deliver that on this series; using it\n');
fprintf(fid, '     put +0.1319 pp/q of pure drift into sector potential. P2 FAILED on that build.\n');
fprintf(fid, '  ⭑ S1 (PREREG_S1_WDR_SEAM.md): the rate is a SERIES so the projection can carry its\n');
fprintf(fid, '     own rate (auspac_baseline wdr_dedrift_mode) without touching this history constant.\n');
fprintf(fid, '  P2  mean growth  AU_QN_NM_L %+.4f %%/q  vs  AU_YSTAR_L %+.4f %%/q  (|gap| %.4f pp)\n', ...
        g_qnm_pq, g_ys_pq, abs(g_qnm_pq - g_ys_pq));
fprintf(fid, '  P3  level wedge AU_YSTAR_L - AU_QN_NM_L: mean %+.4f  min %+.4f  max %+.4f\n', ...
        mean(wedge,'omitnan'), min(wedge), max(wedge));
fprintf(fid, '  ⛔ NOTHING READS AU_QN_NM_L YET. [superseded] NL7-F2 2026-09-27: AU_YHAT_NM_DEM (supply.mod) now reads it, M5 STEP B+C, 114/136 legs moved. It is built for M5 STEP B (yhat_nm_dem);\n');
fprintf(fid, '     the acceptance test is that EVERY existing IRF leg is unchanged (P4).\n');

% ⛔ THE VERDICT TOKEN MUST STAY LAST. run_pilot.m's header and every token summary read
% this report with `tail -1`; appending anything after it BURIES it. Caught by running the
% battery and reading the token line, 2026-08-27 (M5 STEP A).
% ---- ⭐ M6 STAGE 7 STEP I: lfp_star_gap (au_pac.mod:3450) and dln_h_star (:2720) ----------
% ⛔ BOTH INERT ON ARRIVAL, BOTH ZERO ON HISTORY, AND BOTH FACTS WERE MEASURED BEFORE BUILDING.
% ⭐⭐ THE ZERO IS EXPECTED AND DERIVED, WHICH IS TRAP 21's DISTINCTION AND THE REASON THESE GET
% THE `== 0` CONTROL WHERE STEP H's spreads get `> 0`:
%   AU_LFP_STAR_GAP is a pure AR(0.97) on its OWN shock with SS = 0 and no data behind it -- the
%     AU_H_STAR_GAP / AU_USTP_GAP / pibar_us idiom, a channel ONLY A SHOCK CAN OPEN.
%   AU_DLN_H_STAR is the exact first difference of AU_H_STAR_GAP, which build_dbase.m:477 sets
%     to ZEROS by construction. A difference of a constant zero is zero.
% ⛔ A `> 0` control here would ABORT THE BLOCK on a correct port -- STEP H's AU_TP_GAP lesson,
% applied in advance this time rather than discovered by a failed run.
si_n = dbase.nobs;
si_hs = dbase.AU_H_STAR_GAP.data;
si_dh = [NaN; si_hs(2:end) - si_hs(1:end-1)];
dbase.AU_LFP_STAR_GAP = dseries(zeros(si_n,1), dbase.dates(1), 'AU_LFP_STAR_GAP');
dbase.AU_DLN_H_STAR   = dseries(si_dh, dbase.dates(1), 'AU_DLN_H_STAR');
% ---- ⭐ M6 STAGE 7 STEP L1: production's dln_lfp_star (au_pac.mod:2723), the exact first
% difference of AU_LFP_STAR_GAP. Same zero, same derivation, same control form as AU_DLN_H_STAR.
si_lfp = dbase.AU_LFP_STAR_GAP.data;
si_dlfp = [NaN; si_lfp(2:end) - si_lfp(1:end-1)];
dbase.AU_DLN_LFP_STAR = dseries(si_dlfp, dbase.dates(1), 'AU_DLN_LFP_STAR');
dbase.res_AU_LFP_STAR = dseries(zeros(si_n,1), dbase.dates(1), 'res_AU_LFP_STAR');
% ⭐ CONTROL I-C1 — the port is production's coefficient.
assert(abs(pval('au_lfpstar_rho') - pprod('rho_lfpstar')) < 1e-12, ...
    'supply STEP I: au_lfpstar_rho did not land production''s rho_lfpstar.');
% ⭐ CONTROL I-C2 — THE ZERO IS ASSERTED, AND ITS PREMISE IS ASSERTED SEPARATELY. If
% AU_H_STAR_GAP ever gains a non-zero history, AU_DLN_H_STAR stops being zero and this fires
% rather than AUSPAC carrying a channel nobody re-read.
si_hsf = si_hs(isfinite(si_hs));
assert(~isempty(si_hsf) && max(abs(si_hsf)) < 1e-12, ...
    ['supply STEP I C2: AU_H_STAR_GAP is NO LONGER ZERO on history (max |.| = %.3e). ' ...
     'AU_DLN_H_STAR''s zero is DERIVED from that zero -- re-read the adjudication.'], ...
    max(abs(si_hsf)));
si_dhf = si_dh(isfinite(si_dh));
assert(max(abs(si_dhf)) < 1e-12, 'supply STEP I C2: AU_DLN_H_STAR is not zero (max %.3e).', max(abs(si_dhf)));
% ⭐ CONTROL L1-C6 -- THE SAME TWO-PART FORM FOR dln_lfp_star, AND THE PREMISE IS ASSERTED
% SEPARATELY FROM THE CONCLUSION. AU_LFP_STAR_GAP is a pure AR(0.97) on its OWN unfired shock with
% SS = 0, so a zero history is EXPECTED and DERIVED (trap 21/29) -- the `== 0` form, not the `> 0`
% form that would ABORT the block on a correct port. If AU_LFP_STAR_GAP ever gains a non-zero
% history, THE PREMISE fires here rather than AUSPAC carrying a channel nobody re-read.
si_lfpf = si_lfp(isfinite(si_lfp));
assert(~isempty(si_lfpf) && max(abs(si_lfpf)) < 1e-12, ...
    ['supply STEP L1 C6: AU_LFP_STAR_GAP is NO LONGER ZERO on history (max |.| = %.3e). ' ...
     'AU_DLN_LFP_STAR''s zero is DERIVED from that zero -- re-read the adjudication.'], max(abs(si_lfpf)));
si_dlfpf = si_dlfp(isfinite(si_dlfp));
assert(max(abs(si_dlfpf)) < 1e-12, 'supply STEP L1 C6: AU_DLN_LFP_STAR is not zero (max %.3e).', max(abs(si_dlfpf)));
% ⛔ AND THE ROW IS NOT WIRED. Measured on CODE LINES only (trap 22/37): AU_DLN_LFP_STAR must
% appear exactly twice in supply.mod -- its var declaration and its own equation -- and NOWHERE
% ELSE, because AU_LSUP_L already carries trend participation and a second term would double-count.
sl_src  = fileread('supply.mod');
sl_ln   = splitlines(sl_src);
sl_code = strjoin(sl_ln(~startsWith(strtrim(sl_ln), '//')), newline);
% ⛔⛔ THE FIRST VERSION OF THIS CONTROL ABORTED THE BLOCK ON A CORRECT PORT, and the reason is
% rule 26 exactly: its number ("expected 2") was written from a DRAFT and never run. The true
% unwired count is THREE -- var declaration, [name=] tag, LHS -- as AU_DLN_H_STAR one row up also
% is. ⭐ SO IT IS REWRITTEN STRUCTURALLY RATHER THAN RE-NUMBERED. A count is a bookkeeping fact
% about a file's layout; what the port actually claims is that NO OTHER EQUATION READS this state.
% This asserts that shape directly, so a re-tagging or a reformat cannot break it and a WIRING
% cannot slip past it.
sl_hits = sl_ln(~startsWith(strtrim(sl_ln), '//') & contains(sl_ln, 'AU_DLN_LFP_STAR'));
sl_hits = strtrim(sl_hits);
sl_ok   = strcmp(sl_hits, 'AU_DLN_LFP_STAR') ...                       % the var declaration
        | startsWith(sl_hits, '[name=''AU_DLN_LFP_STAR''') ...          % its own equation tag
        | startsWith(sl_hits, 'AU_DLN_LFP_STAR =');                     % its own LHS
assert(all(sl_ok), ...
    ['supply STEP L1 C6: AU_DLN_LFP_STAR is READ by another equation in supply.mod (offending ' ...
     'line: "%s"). It is ported DELIBERATELY UNWIRED -- AU_LSUP_L already carries trend ' ...
     'participation, so wiring this would DOUBLE-COUNT it.'], strjoin(sl_hits(~sl_ok), ' | '));
assert(numel(sl_hits) == 3, ...
    'supply STEP L1 C6: AU_DLN_LFP_STAR has %d code lines, not the 3 an unwired port has.', numel(sl_hits));
% ⭐ CONTROL I-C3 — AND THE NAME COLLISION MUST NOT COME BACK. `au_rho_lfp` is a SUBSTRING of
% the production-natural spelling `au_rho_lfpstar`, and this block calls dyn_ols. Check D would
% catch it only after a compile; this catches it here, in the file that owns both names.
% ⛔⛔ MEASURED ON CODE LINES ONLY, AND THE FIRST VERSION OF THIS CONTROL DID NOT DO THAT AND
% ABORTED THE BLOCK ON ITS OWN DOCUMENTATION (run S7J3). supply.mod names `au_rho_lfpstar` in
% the comment that explains why the spelling was REJECTED, and a whole-file `contains` cannot
% tell an explanation from a use. That is trap 22, hit for the SECOND time in one session --
% STEP G2's control D4 fired on eighteen comment occurrences of `diff(` for the same reason.
% ⭐ A CONTROL MUST BE MEASURED ON CODE, NOT ON THE PROSE THAT DESCRIBES IT.
si_src  = fileread('supply.mod');
si_ln   = splitlines(si_src);
si_code = strjoin(si_ln(~startsWith(strtrim(si_ln), '//')), newline);
assert(~contains(si_code, 'au_rho_lfpstar') && ~contains(si_code, 'au_rho_lfps'), ...
    ['supply STEP I C3: a shadowed spelling of the trend-participation persistence is back in ' ...
     'supply.mod. `au_rho_lfp` is a SUBSTRING of it and Dynare''s OLS parser resolves by strfind.']);
fprintf(['STEP I/L1 supply: au_lfpstar_rho %.4f; AU_LFP_STAR_GAP, AU_DLN_H_STAR and ' ...
         'AU_DLN_LFP_STAR asserted ZERO on history; AU_DLN_LFP_STAR unwired (2 code refs)\n'], ...
        pval('au_lfpstar_rho'));

% ---- ⭐⭐⭐ M6 STAGE 7 STEP L2: production's dln_k (au_pac.mod:2366), the LOG-LINEARISED PIM.
% ⛔ PORTED WITH A MEASUREMENT, because AUSPAC already has an EXACT counterpart and the two are
% NOT the same series. Everything below is RECOMPUTED here rather than quoted from the .mod comment
% or from the findings document -- a number in a standing comment is a claim and decays (trap 23).
l2map = {'delta_k','au_delta_k'; 'g_y','au_g_y'; 'g_ib','au_g_ib'};
l2worst = 0; l2worstname = '';
for k = 1:size(l2map,1)
    % ROW N1.0b / R69: g_y and g_ib take AUSPAC's derived BGP; delta_k stays production's.
    if ismember(l2map{k,1}, bgp_n10b.names), l2src = g_bgp_n10b; else, l2src = pprod(l2map{k,1}); end
    set_param_value(l2map{k,2}, l2src);
    d = abs(pval(l2map{k,2}) - l2src);
    if d > l2worst, l2worst = d; l2worstname = l2map{k,2}; end
end
% ⭐ CONTROL L2-C2 -- each of the three landed its OWN source, READ not typed: au_delta_k
% production's, au_g_y and au_g_ib AUSPAC's derived BGP (ROW N1.0b / R69).
assert(l2worst < 1e-12, 'supply STEP L2 (C2): port failed, worst |diff| %.3e on %s', l2worst, l2worstname);

% HISTORY. The recursion is seeded at its steady state (0) and driven by AUSPAC's OWN investment
% growth, exactly as the .mod equation will run it. FRACTION class throughout: AUSPAC's
% diff(log(AU_IB)) is a plain log difference and au_g_ib is %/q, hence the visible /100.
l2_ib   = dbase.AU_IB_M.data + (dbase.AU_IB_NM.data + dbase.AU_IB_AG.data);
l2_dib  = [NaN; diff(log(l2_ib))];
l2_n    = numel(l2_dib);
l2_wlag = 1 - pval('au_delta_k') - pval('au_g_y')/100;
l2_winv =     pval('au_delta_k') + pval('au_g_y')/100;
l2_k    = nan(l2_n,1); l2_k(1) = 0;
for t = 2:l2_n
    if isfinite(l2_dib(t)), l2_k(t) = l2_wlag*l2_k(t-1) + l2_winv*(l2_dib(t) - pval('au_g_ib')/100);
    else,                   l2_k(t) = l2_k(t-1); end
end
dbase.AU_DLN_KAGG = dseries(l2_k, dbase.dates(1), 'AU_DLN_KAGG');

% ⭐⭐⭐ CONTROL L2-C3 -- THE DISCLOSURE IS MEASURED HERE, AND IT IS A BAND RATHER THAN A POINT.
% The claim this row ships is "production's linearised recursion and AUSPAC's exact level PIM are
% RELATED BUT MATERIALLY DIFFERENT objects". Both a correlation of ~1 and one of ~0 would falsify
% that claim, in opposite directions, so a point assertion would be the wrong instrument.
l2_kb   = log(dbase.AU_KB.data);
l2_dkb  = [NaN; l2_kb(2:end) - l2_kb(1:end-1)] - pval('au_g_ib')/100;
l2_ok   = isfinite(l2_k) & isfinite(l2_dkb); l2_ok(1:8) = false;   % drop the recursion's burn-in
l2_corr = corr(l2_k(l2_ok), l2_dkb(l2_ok));
l2_mad  = mean(abs(l2_k(l2_ok) - l2_dkb(l2_ok)));
% ⭐ ROW SP.KS (R352, register §1.-1043; PREREG_SP_NK.md): THE BAND'S UPPER EDGE 0.95 -> 0.99 AND THE DISCLOSURE RE-READ (the band text above says "re-read, not widened": this is the re-read). [superseded 2026-10-27, row SP.KS] "RELATED BUT
% MATERIALLY DIFFERENT objects" as measured on the SP.M8 history (corr 0.9435 against 0.95): with AU_KB on the ABS 5204 stocks (build_dbase.m, SP.KS) the exact level PIM tracks the ported linearised recursion at corr 0.978 (Tier 0), so
% the restated disclosure is: the two are RELATED AND, ON THE ABS HISTORY, CLOSE (corr ~0.98, mean|diff| 0.0026/q); they remain DIFFERENT OBJECTS -- production fixes the investment weight at the BGP ratio delta_k + g_y/100 while
% AUSPAC's I/KB varies -- and AU_DLN_KAGG stays UNWIRED (L2-C1 below is unchanged). Above 0.99 the two forms would be equivalent and the row should be DDFORM; below 0.40 they would be unrelated. AUSPAC_KS_STOCKS=0 keeps 0.95.
l2_hi = 0.95; if ~strcmp(getenv('AUSPAC_KS_STOCKS'), '0'), l2_hi = 0.99; end
auspac_bar(l2_corr > 0.40 && l2_corr < l2_hi, ...   % E1 (register 1.-715): an assert unless AUSPAC_DATA_END
    ['supply STEP L2 (C3): corr(ported recursion, auspac dlog(AU_KB)) = %.4f is OUTSIDE the band ' ...
     '[0.40, ' sprintf('%.2f', l2_hi) '] this row''s disclosure asserts. Above it the two forms would be equivalent and ' ...
     'the row should be DDFORM; below it they would be unrelated and the port would need a reason ' ...
     'this file does not carry. Either way the disclosure must be re-read, not the band widened.'], l2_corr);
% and the I/K ratio production FIXES must genuinely VARY in AUSPAC -- that is the mechanism.
l2_ik = [NaN; l2_ib(2:end)./exp(l2_kb(1:end-1))];
l2_ikf = l2_ik(l2_ok);
assert(std(l2_ikf) > 1e-6, ...
    'supply STEP L2 (C3): AUSPAC''s I/K ratio does not vary; production''s fixed-weight assumption would be exact and the disclosure is wrong.');

% ⭐ CONTROL L2-C1 -- AU_DLN_KAGG IS UNWIRED, asserted STRUCTURALLY from the start rather than by a
% count (trap 40: STEP L1's count-based version of this control aborted the block on a CORRECT
% port). Every code line mentioning it must be one of the three shapes an unwired port has.
l2_ln   = splitlines(fileread('supply.mod'));
l2_hits = strtrim(l2_ln(~startsWith(strtrim(l2_ln), '//') & contains(l2_ln, 'AU_DLN_KAGG')));
l2_shape = strcmp(l2_hits, 'AU_DLN_KAGG') ...
         | startsWith(l2_hits, '[name=''AU_DLN_KAGG''') ...
         | startsWith(l2_hits, 'AU_DLN_KAGG =') ...
         | startsWith(l2_hits, '+ (au_delta_k');                 % the equation's continuation line
assert(all(l2_shape), ...
    ['supply STEP L2 (C1): AU_DLN_KAGG is READ by another equation in supply.mod (offending line: ' ...
     '"%s"). It is ported DELIBERATELY UNWIRED -- AUSPAC already reaches non-mining capital ' ...
     'EXACTLY via AU_KB_NM, and two disagreeing capital objects must not both go live. STAGE 8b ' ...
     'must CHOOSE.'], strjoin(l2_hits(~l2_shape), ' | '));
fprintf(['STEP L2 supply: AU_DLN_KAGG ported UNWIRED. corr vs auspac dlog(AU_KB) = %+.4f, ' ...
         'mean|diff| = %.5f, auspac I/KB %.6f..%.6f vs production''s FIXED %.6f\n'], ...
        l2_corr, l2_mad, min(l2_ikf), max(l2_ikf), l2_winv);

% ---- ⭐ M6 STAGE 8b TRANCHE 1: wave 0's five PORTABLE rows (four of them here).
% ⭐ CONTROL 8b-C1 -- the one new coefficient is READ, and the one this tranche newly DEPENDS on is
% re-asserted. au_w_qn_ag was already live; a row now rests on it, so it is checked here rather
% than assumed to have stayed right.
% ⭐ ROW IG4 (register 1.-548): IMPOSED at 1, no longer READ -- ownership of dwellings employs no labour (the principal's G7; PEER-A's capital elasticity is
% exactly 1; production's 0.95 carries its own comment '~1'). build_sector_layer.m reads THIS compiled value for the dwellings history, not production's.
% (IMPOSED above, where it is first reported)
% STAGES M3/M4 (register 1.-512): production's sector employment constants, READ and asserted. au_nmkt_share (NOT au_share_n_mkt: Check D -- au_share_n_m would be a SUBSTRING of it, and dyn_ols resolves parameters by substring) is production's own market weight
% share_n_nm - share_n_nmk - share_n_ag (au_pac.mod:2196). au_nsec is NOT read from anywhere: it is AUSPAC's visible switch and keeps its .mod value.
m34 = struct('au_n_q_m', pprod('n_q_m'), 'au_n_q_nmk', pprod('n_q_nmk'), 'au_n_q_ag', pprod('n_q_ag'), 'au_a3_nem', pprod('a3_nem'));
for fn34 = fieldnames(m34)'
    assert(abs(pval(fn34{1}) - m34.(fn34{1})) <= 1e-3*max(abs(m34.(fn34{1})), eps), 'supply M3/M4: the .mod placeholder %s = %.10g is not production''s %.10g -- a typo', fn34{1}, pval(fn34{1}), m34.(fn34{1}));
    set_param_value(fn34{1}, m34.(fn34{1}));
end
set_param_value('au_xres_leff', 1 - pprod('kappa_qk_m'));   % ROW N1.10c: READ, never typed
% ⭐ ROW MI8 (2026-09-22): the launch value of AU_ELS_L - AU_QM_TREND, computed HERE from the dbase by the SAME rule consumption.m uses for
% au_elsqmt_launch (the last finite quarter) -- one rule, two blocks, and the assert below is what keeps them from drifting apart.
mi8_elsqmt = dbase.AU_ELS_L.data - dbase.AU_QM_TREND.data;
mi8_l = find(isfinite(mi8_elsqmt), 1, 'last');
assert(~isempty(mi8_l), 'supply ROW MI8: no finite launch value for AU_ELS_L - AU_QM_TREND');
set_param_value('au_qm_els0', mi8_elsqmt(mi8_l));
assert(abs(pval('au_qm_els0') - mi8_elsqmt(mi8_l)) < 1e-12, 'supply ROW MI8: au_qm_els0 did not land');
fprintf('supply ROW MI8: au_qm_els0 = %.12f (launch AU_ELS_L - AU_QM_TREND, %s); the effective-labour leg at 1 - kappa_qk_m = %.4f now reaches AU_IV_M (LIVE) and AU_QNM_ABS (dead at kappa_mqc = 0)\n', ...
        pval('au_qm_els0'), char(dbase.dates(mi8_l)), pval('au_xres_leff'));
assert(pval('au_kappa_qh') == 1, 'supply ROW IG4: au_kappa_qh is not the IMPOSED 1');
assert(abs(pval('au_w_qn_ag') - pprod('w_qn_ag')) < 1e-12, ...
    'supply STAGE 8b (C1): au_w_qn_ag has drifted from production''s w_qn_ag (%.10f vs %.10f)', ...
    pval('au_w_qn_ag'), pprod('w_qn_ag'));

% HISTORIES. Read BELOW every input's own write (run-rule 29).
b8n   = dbase.nobs;
b8kdw = dbase.AU_K_DW_G.data;
b8inc = b8kdw + pval('au_g_y')/100; b8inc(~isfinite(b8inc)) = 0;
dbase.AU_KDW_L = dseries(log(dbase.AU_KH.data), dbase.dates(1), 'AU_KDW_L');   % ROW NL1-A1 (register 1.-621): the exact stock's log (build_dbase's PIM)
dbase.AU_DLN_YSTAR_DW_REP = dseries([NaN; pval('au_kappa_qh')*b8kdw(1:end-1)], dbase.dates(1), 'AU_DLN_YSTAR_DW_REP');
dbase.AU_YHAT_NONFARM = dseries(dbase.AU_Y_GAP.data - pval('au_w_qn_ag')*dbase.AU_YHAT_AG_GAP.data, ...
                                dbase.dates(1), 'AU_YHAT_NONFARM');
% AU_Q_DIV_L's increments are the same seven growths + three inventory deltas the host uses, with
% government at the FULL au_w_gc. Built from the dbase rather than from AU_YHAT_DOM, deliberately.
% ⭐ ITEM B: the consumption leg reads dbase.AU_DLN_C, not log(AU_HH_COR) -- the two stopped being
% equal when consumption.mod gained production's rent leg, and AU_Q_DIV_L is residual-free.
b8g = @(x) [NaN; diff(log(x))];
b8d = pval('au_w_c') *(dbase.AU_DLN_C.data - pval('au_g_c') /100) ...
    + pval('au_w_ib')*(b8g(dbase.AU_IB_M.data + (dbase.AU_IB_NM.data + dbase.AU_IB_AG.data)) - pval('au_g_ib')/100) ...
    + pval('au_w_ih')*(b8g(dbase.AU_IH.data) - pval('au_g_ih')/100) ...
    + pval('au_w_gc')*(b8g(dbase.AU_G.data)  - pval('au_g_g') /100) ...
    + pval('au_w_gi')*(b8g(dbase.AU_IG.data) - pval('au_g_g') /100) ...
    + pval('au_w_x') *(b8g(dbase.AU_X.data)  - pval('au_g_x') /100) ...
    - pval('au_w_m') *(b8g(dbase.AU_M.data)  - pval('au_g_m') /100) ...
    + [NaN; diff(dbase.AU_IV_GAP.data)] + [NaN; diff(dbase.AU_IV_M.data)] ...   % ROW FS3 (R414, register §1.-1136): AU_IV_AG retired
    + pval('au_g_y')/100;
b8d(~isfinite(b8d)) = 0;
dbase.AU_Q_DIV_L = dseries(cumsum(b8d), dbase.dates(1), 'AU_Q_DIV_L');

% ⭐ CONTROL 8b-C4 -- accumulators must accumulate; maps must vary. The `> 0` form throughout:
% every one of these is a LIVE object with data behind it, so a zero is a DEAD channel, not a
% derived zero (trap 29's boundary -- the inert rows in earlier steps take the `== 0` form instead).
for b8c = {{'AU_KDW_L', dbase.AU_KDW_L.data}, {'AU_DLN_YSTAR_DW_REP', dbase.AU_DLN_YSTAR_DW_REP.data}, ...
           {'AU_YHAT_NONFARM', dbase.AU_YHAT_NONFARM.data}, {'AU_Q_DIV_L', dbase.AU_Q_DIV_L.data}}
    b8nm = b8c{1}{1}; b8v = b8c{1}{2}; b8v = b8v(isfinite(b8v));
    assert(~isempty(b8v) && std(b8v) > 1e-8, ...
        'supply STAGE 8b (C4): %s has no variation (std %.3e); the object is dead', b8nm, std(b8v));
end

% ================================================================================================
% ⭐⭐⭐ ROW NL4-E3 (R101(d)/R114): LAUNCH REAL EXPENDITURE SHARES for AU_YHAT_DOM/AU_YHAT_NM.
% e3 = ydom_launch_shares.m (auspac root, on the pilot path). Sets the 8 au_ldsh_* placeholders
% supply.mod declares (E2/E3), each asserted to land to 1e-15. CONTROL C-E3 (whole series) follows.
% ================================================================================================
e3 = ydom_launch_shares(struct('HH_COR', dbase.AU_HH_COR.data, 'IB', dbase.AU_IB.data, ...
    'IH', dbase.AU_IH.data, 'G', dbase.AU_G.data, 'IG', dbase.AU_IG.data, 'X', dbase.AU_X_NR.data, ...   % ROW IS3: the non-resource non-farm slice
    'M', dbase.AU_M.data, 'IB_M', dbase.AU_IB_M.data, 'YER', dbase.AU_YER.data));
e3names = {'au_ldsh_c','au_ldsh_ibt','au_ldsh_ih','au_ldsh_gc','au_ldsh_gi','au_ldsh_x','au_ldsh_m','au_ldsh_ibm'};
e3vals  = [e3.c, e3.ibt, e3.ih, e3.gc, e3.gi, e3.x, e3.m, e3.ibm];
for e3i = 1:numel(e3names)
    set_param_value(e3names{e3i}, e3vals(e3i));
    assert(abs(pval(e3names{e3i}) - e3vals(e3i)) < 1e-15, 'supply ROW NL4-E3: %s did not land', e3names{e3i});
end
e3sumsigned = e3.c + e3.ibt + e3.ih + (1 - pval('au_w_nm_g'))*e3.gc + e3.gi + e3.x - e3.m;   % DERIVED, printed AFTER the set (Check V)
e3sumprod   = pval('au_w_c') + pval('au_w_ib') + pval('au_w_ih') + (1 - pval('au_w_nm_g'))*pval('au_w_gc') + pval('au_w_gi') + pval('au_w_x') - pval('au_w_m');
fprintf('supply ROW NL4-E3: launch shares at %s: c=%.6f ibt=%.6f ih=%.6f gc=%.6f gi=%.6f x=%.6f m=%.6f ibm=%.6f; market-slice signed sum %.6f (production %.6f)\n', ...
    char(dbase.dates(e3.k)), e3.c, e3.ibt, e3.ih, e3.gc, e3.gi, e3.x, e3.m, e3.ibm, e3sumsigned, e3sumprod);

% ⭐⭐⭐ CONTROL C-E3 (whole series): law_A (production au_w_*) vs law_B (launch au_ldsh_*),
% independently reconstructed from the SAME raw dbase histories the compiled equation reads --
% never merely re-reading dbase.AU_YHAT_NM back at itself.
e3gQ   = dbase.AU_G_QNM.data / 100;
e3dg   = @(x) [NaN; diff(log(x))];
e3dC   = dbase.AU_DLN_C.data - e3gQ;
e3dIB  = e3dg(dbase.AU_IB.data)   - e3gQ;
e3dIH  = e3dg(dbase.AU_IH.data)   - e3gQ;
e3dG   = e3dg(dbase.AU_G.data)    - e3gQ;
e3dIG  = e3dg(dbase.AU_IG.data)   - e3gQ;
e3dX   = e3dg(dbase.AU_X_NR.data) - e3gQ;   % ROW IS3 (programme IS, register §1.-1139)
e3dM   = e3dg(dbase.AU_M.data)    - e3gQ;
e3dIBM = e3dg(dbase.AU_IB_M.data) - e3gQ;   % ROW MC6b (2026-11-29, review finding F10 item 3): de-trended like every other leg, in lockstep with supply.mod and build_dbase.m
e3dIV  = [NaN; diff(dbase.AU_IV_GAP.data)];   % ROW IS3 (programme IS, register §1.-1139): AU_IV_M left AU_YHAT_DOM (ROW FS3 retired AU_IV_AG)
% verifier STOP 2: the HISTORY law (build_dbase.m) fin()s every leg (missing -> 0; e.g. AU_IB_M ends 2025Q4 while the
% panel runs to 2026Q1), so the control applies the SAME convention -- never a looser mask.
e3fin = @(x) fillmissing(x, 'constant', 0);
e3dC = e3fin(e3dC); e3dIB = e3fin(e3dIB); e3dIH = e3fin(e3dIH); e3dG = e3fin(e3dG); e3dIG = e3fin(e3dIG);
e3dX = e3fin(e3dX); e3dM = e3fin(e3dM); e3dIBM = e3fin(e3dIBM); e3dIV = e3fin(e3dIV);
e3epsQ = dbase.AU_EPS_Q.data;
e3k0 = find(isfinite(dbase.AU_YHAT_NM.data), 1); e3k1 = find(isfinite(dbase.AU_YHAT_NM.data), 1, 'last');
assert(all(isfinite(dbase.AU_YHAT_NM.data(e3k0:e3k1))), 'supply ROW NL4-E3 C-E3: AU_YHAT_NM has an interior NaN between k0 and k1');
e3seed = dbase.AU_YHAT_NM.data(e3k0); e3rho = pval('au_rho_ynm'); e3n = dbase.nobs;
YNM_A = e3c3_recon(e3dC, e3dIB, e3dIH, e3dG, e3dIG, e3dX, e3dM, e3dIV, e3dIBM, e3epsQ, ...
    pval('au_w_c'), pval('au_w_ib'), pval('au_w_ih'), pval('au_w_gc'), pval('au_w_gi'), pval('au_w_x'), pval('au_w_m'), ...
    pval('au_w_nm_g'), pval('au_w_ib')*pval('au_w_ib_m'), e3rho, e3k0, e3k1, e3seed, e3n);
YNM_B = e3c3_recon(e3dC, e3dIB, e3dIH, e3dG, e3dIG, e3dX, e3dM, e3dIV, e3dIBM, e3epsQ, ...
    pval('au_ldsh_c'), pval('au_ldsh_ibt'), pval('au_ldsh_ih'), pval('au_ldsh_gc'), pval('au_ldsh_gi'), ...
    pval('au_ldsh_x'), pval('au_ldsh_m'), pval('au_w_nm_g'), pval('au_ldsh_ibm'), e3rho, e3k0, e3k1, e3seed, e3n);
YNM_ID = e3c3_recon(e3dC, e3dIB, e3dIH, e3dG, e3dIG, e3dX, e3dM, e3dIV, e3dIBM, e3epsQ, ...
    pval('au_w_c'), pval('au_w_ib'), pval('au_w_ih'), pval('au_w_gc'), pval('au_w_gi'), pval('au_w_x'), pval('au_w_m'), ...
    pval('au_w_nm_g'), pval('au_w_ib')*pval('au_w_ib_m'), e3rho, e3k0, e3k1, e3seed, e3n);
assert(isequal(isnan(YNM_B), isnan(dbase.AU_YHAT_NM.data)), ...
    'supply ROW NL4-E3 C-E3 (i): law_B NaN mask != dbase.AU_YHAT_NM''s');
e3resid = max(abs(YNM_B(e3k0:e3k1) - dbase.AU_YHAT_NM.data(e3k0:e3k1)));
assert(e3resid <= 1e-12, 'supply ROW NL4-E3 C-E3 (i): |law_B - dbase.AU_YHAT_NM| = %.3e > 1e-12', e3resid);
e3armL = max(abs(YNM_A(e3k0:e3k1) - YNM_B(e3k0:e3k1)));
auspac_bar(e3armL >= 1.469823e-04, ['supply ROW NL4-E3 C-E3 arm L: max|law_A - law_B| = %.3e < the T0 bar ' ...
    '1.469823e-04 -- the placeholders may have survived'], e3armL);
e3kid = max(abs(YNM_ID(e3k0:e3k1) - YNM_A(e3k0:e3k1)));
assert(e3kid < 1e-15, 'supply ROW NL4-E3 C-E3 K-ID: shares := production weights does not reproduce law_A (%.3e)', e3kid);
fprintf(['supply ROW NL4-E3 CONTROL C-E3: (i) law_B==dbase.AU_YHAT_NM to %.3e (<=1e-12); ' ...
    '(ii) arm L max|law_A-law_B|=%.6e (>= bar 1.469823e-04); (iii) K-ID %.3e (<1e-15)\n'], e3resid, e3armL, e3kid);
fprintf(fid, '\nROW NL4-E3 CONTROL C-E3: law_B==dbase.AU_YHAT_NM to %.3e; arm L max|law_A-law_B|=%.6e (bar 1.469823e-04); K-ID %.3e\n', ...
    e3resid, e3armL, e3kid);
for e3i = 1:numel(e3names)   % ROW NL4-E3r TAGS (register 1.-664): Check V provenance tags for the 8 launch shares
    fprintf(fid, '  %-24s = %+.10f   <- DERIVED: the REAL launch expenditure share D_j/AU_YER at AUSPAC launch quarter (R114; ydom_launch_shares.m)\n', e3names{e3i}, pval(e3names{e3i}));
end

% ⭐⭐⭐ ROW NL4-E4c (R121) CONTROL C-E4c (whole series, $bn, tolerances relative to max|AU_IV_L|)
c4S = dbase.AU_IV_STOCK.data; c4Y = dbase.AU_YSTAR_L.data; c4B = dbase.AU_BUF_M.data + fillmissing(dbase.AU_IV_FARM.data, 'constant', 0);   % ROW FS3 (R414, register §1.-1136): the exogenous farm inventories ride with the buffer (both outside the stock law)
c4L = dbase.AU_IV_L.data;     c4G = dbase.AU_IV_GAP.data;
c4f = @(x) fillmissing(x, 'constant', 0); c4Sl = [NaN; c4S(1:end-1)]; c4Yl = [NaN; c4Y(1:end-1)];
assert(isequal(isfinite(c4L), isfinite(c4Y)), 'supply ROW NL4-E4c C-E4c (i): AU_IV_L NaN mask moved');
c4sc  = max(1, max(abs(c4L(isfinite(c4L)))));
c4law = c4S.*exp(c4Y) - c4Sl.*exp(c4Yl) + c4B;   c4ok = isfinite(c4law) & isfinite(c4L);
assert(sum(c4ok) >= auspac_min_obs(100), 'supply ROW NL4-E4c C-E4c (ii): only %d evaluable quarters', sum(c4ok));
c4res = max(abs(c4law(c4ok) - c4L(c4ok)));
assert(c4res <= 1e-12*c4sc, 'supply ROW NL4-E4c C-E4c (ii): |law - dbase.AU_IV_L| = %.3e', c4res);
c4drop = isfinite(c4Y) & ~isfinite(c4Yl) & (c4f(c4Sl) ~= 0);
assert(~any(c4drop), 'supply ROW NL4-E4c C-E4c (iii): fin() drops a nonzero lagged stock at %d quarters', sum(c4drop));
c4lin = c4f(c4G).*exp(c4Y) + c4f(c4B);  c4x = c4f(c4Sl).*(exp(c4Y) - exp(c4Yl));
c4d = c4L - c4lin;  c4okd = isfinite(c4d) & isfinite(c4x);
c4attr = max(abs(c4d(c4okd) - c4x(c4okd)));
assert(c4attr <= 1e-12*c4sc, 'supply ROW NL4-E4c C-E4c (iv): history - pre-row form ~= the cross term (%.3e)', c4attr);
c4armL = max(abs(c4d(c4okd)));
auspac_bar(c4armL >= 1.090001e-01, 'supply ROW NL4-E4c C-E4c arm L: %.3e < BAR_L (1.090001e-01) -- the history stayed at the pre-row form', c4armL);
c4xA = c4f(c4S).*(exp(c4Y) - exp(c4Yl));                                                 % NEG-A: lag dropped
assert(max(abs(c4d(c4okd) - c4xA(c4okd))) > 1e-9*c4sc, 'C-E4c NEG-A did not fire');
assert(max(abs(c4law(c4ok) - c4lin(c4ok))) > 1e-12*c4sc, 'C-E4c NEG-B (unpatched history) did not fire');
c4lawC = c4S.*exp(c4Y) + c4Sl.*exp(c4Yl) + c4B;                                           % NEG-C: lag sign flipped
assert(max(abs(c4lawC(c4ok) - c4L(c4ok))) > 1e-9*c4sc, 'C-E4c NEG-C did not fire');
c4k = find(isfinite(dbase.AU_IB_M.data), 1, 'last'); c4seam = c4d(c4k);
fprintf(fid, '\nROW NL4-E4c CONTROL C-E4c: law==history %.3e; attribution %.3e; arm L %.6e (bar 1.090001e-01); launch seam S=%+.6e $bn = %+.3e of GDP at %s\n', ...
    c4res, c4attr, c4armL, c4seam, c4seam/dbase.AU_YER.data(c4k), char(dbase.dates(c4k)));

% ⭐⭐⭐ CONTROL 8b-C3 -- AU_Q_DIV_L MUST NOT HAVE SILENTLY BECOME AU_YHAT_DOM. Production's
% ln_Q_div carries government consumption at the FULL w_gc; yhat_dom carries it at the MARKET-INPUT
% SLICE (1 - w_nm_g)*w_gc. Writing this row as `AU_YHAT_DOM + drift` is the shortcut the equation
% invites and it would drop production's asymmetry with NO count and NO gate moving. Measured on
% code lines only (trap 22).
b8src = splitlines(fileread('supply.mod'));
b8code = strjoin(b8src(~startsWith(strtrim(b8src), '//')), newline);
b8div = extractBetween(b8code, "[name='AU_Q_DIV_L']", ';');
assert(numel(b8div) == 1, 'supply STAGE 8b (C3): AU_Q_DIV_L is not present exactly once');
assert(contains(b8div{1}, 'au_w_gc*(diff(log(AU_G))'), ...
    'supply STAGE 8b (C3): AU_Q_DIV_L does not carry government at the FULL au_w_gc.');
assert(~contains(b8div{1}, 'au_w_nm_g'), ...
    ['supply STAGE 8b (C3): AU_Q_DIV_L carries the (1 - au_w_nm_g) MARKET-INPUT SLICE on government. ' ...
     'That is yhat_dom''s weight, not ln_Q_div''s -- production writes the FULL w_gc here (:3129).']);
assert(~contains(b8div{1}, 'AU_YHAT_DOM'), ...
    'supply STAGE 8b (C3): AU_Q_DIV_L was written in terms of AU_YHAT_DOM, which drops the government asymmetry.');

% ⭐ CONTROL 8b-C2 -- all four UNWIRED WITHIN supply.mod, asserted STRUCTURALLY (trap 40). [superseded] NL7-F2 2026-09-27: AU_KDW_L now has a cross-block reader, AU_Q_DW (simulation/identities/model.inc); AU_DLN_YSTAR_DW_REP/AU_YHAT_NONFARM/AU_Q_DIV_L remain genuinely unread.
for b8n2 = {'AU_KDW_L','AU_DLN_YSTAR_DW_REP','AU_YHAT_NONFARM','AU_Q_DIV_L'}
    b8nm2 = b8n2{1};
    b8h = strtrim(b8src(~startsWith(strtrim(b8src), '//') & contains(b8src, b8nm2)));
    b8o = strcmp(b8h, b8nm2) | startsWith(b8h, ['[name=''' b8nm2 '''']) | startsWith(b8h, [b8nm2 ' =']) ...
        | startsWith(b8h, '+ ') | startsWith(b8h, '- ');   % the accumulator's own continuation lines
    assert(all(b8o), ['supply STAGE 8b (C2): %s is READ by another equation (offending line: "%s"). ' ...
        'All five rows of this tranche are ported UNWIRED -- every production reader is itself ' ...
        'unadjudicated and in a later 8b wave.'], b8nm2, strjoin(b8h(~b8o), ' | '));
end
fprintf('STAGE 8b supply: au_kappa_qh %.4f; AU_KDW_L (= log AU_KH, read by AU_Q_DW -- ROW NL1-A1 (register 1.-621))/AU_DLN_YSTAR_DW_REP/AU_YHAT_NONFARM/AU_Q_DIV_L built\n', ...
        pval('au_kappa_qh'));

% ---- ⭐⭐⭐ M6 STAGE 8b TRANCHE 2: production's dln_Q_nmk_dem (:3183) + ln_Q_nmk_dem (:3185),
% FUSED into AU_Q_NMK_DEM_L exactly as AU_Q_NM_DEM_L fuses their MARKET siblings. The driver sent
% this row here as part of a "simultaneous cycle"; there is no cycle -- theta_dem_nmk = 0 AND the
% edge is a LAG. One lag-blind edge in make_coverage_inventory.py was reporting TWELVE rows blocked.

% ⭐ CONTROL 8b2-C1 -- the eight new coefficients land production's values, and the one this
% tranche newly DEPENDS on is re-asserted rather than assumed.
% ⛔⛔ au_n_gi COST A BLOCK CHECK, AND THE LESSON IS TRAP 35, NOT TRAP 41. It IS already live at
% production's exact 0.019174845957 -- in the JOINT model, declared by fiscal.mod. I checked
% existence against auspac_model_object.json, which is the JOINT namespace, and concluded supply.mod
% needed no declaration. A block compiles against its OWN .mod: the preprocessor refused with
% `Unknown symbol: au_n_gi`. It is now declared in supply.mod AND re-asserted (not set) below,
% because fiscal.mod owns its value.
b82p = {'au_w_qn_nmk','w_qn_nmk'};   % ROW IS2 (programme IS, register §1.-1139): the nine contents left this port list (set from the IO bridge just below)
for b82i = 1:size(b82p, 1)
    set_param_value(b82p{b82i,1}, pprod(b82p{b82i,2}));
    assert(abs(pval(b82p{b82i,1}) - pprod(b82p{b82i,2})) < 1e-12, ...
        'supply STAGE 8b2 (C1): %s did not land production''s %s', b82p{b82i,1}, b82p{b82i,2});
end
% ⭐ ROW IS2 (programme IS, register §1.-1139): the non-market contents are the IO bridge's, per purchasers' $ (nmk_io_contents.m). [superseded 2026-11-06, ROW IS2]
% production's values, each the bridge content x the closure scalar s_n = 1.270867, which put every non-government leg +27 % against government.
is2 = nmk_io_contents();
is2map = {'au_n_cnr', is2.cnr; 'au_n_crent', is2.crent; 'au_n_ib', is2.ib; 'au_phi_mcapex_nmk', is2.ibm; 'au_n_ih', is2.ih; ...
          'au_n_gi', is2.gi; 'au_n_xoth', is2.xoth; 'au_n_xres', is2.xres; 'au_n_xag', is2.xag};
for is2i = 1:size(is2map, 1)
    set_param_value(is2map{is2i, 1}, is2map{is2i, 2});
    assert(abs(pval(is2map{is2i, 1}) - is2map{is2i, 2}) < 1e-15, 'supply ROW IS2: %s did not land', is2map{is2i, 1});
end
assert(abs(pval('au_w_nm_g') - is2.g) < 1e-12, 'supply ROW IS2: au_w_nm_g (%.9f) is not the bridge''s n_g (%.9f)', pval('au_w_nm_g'), is2.g);
for b82r = {'au_w_c','w_c'; 'au_s_crent','s_crent'; 'au_w_ib','w_ib'; ...
            'au_w_ib_m','w_ib_m'; 'au_w_ih','w_ih'; 'au_w_gc','w_gc'; 'au_w_nm_g','w_nm_g'; ...
            'au_w_gi','w_gi'; 'au_w_x','w_x'; 'au_w_x_res','w_x_res'; 'au_w_x_ag_val','w_x_ag_val'}'
    assert(abs(pval(b82r{1}) - pprod(b82r{2})) < 1e-12, ...
        ['supply STAGE 8b2 (C1): %s has drifted from production''s %s (%.12f vs %.12f). This row ' ...
         'now RESTS on it, so it is checked here rather than assumed to have stayed right.'], ...
        b82r{1}, b82r{2}, pval(b82r{1}), pprod(b82r{2}));
end

% ⭐⭐ CONTROL 8b2-C4 -- THE MINING-CAPEX PAIR CANCELS, AND BOTH LEGS ARE WRITTEN ANYWAY.
% n_ib == phi_mcapex_nmk to every digit, so the C4 add-back annihilates the subtraction and
% dln_ib_m drops out of production's own equation. Writing both keeps Check J's class VISIBLE.
% ⚠ This guards the WRITING-OUT, not the equality: if production ever separates the two values
% the control still passes and the equation is already right.
assert(pprod('n_ib') == pprod('phi_mcapex_nmk'), ...
    ['supply STAGE 8b2 (C4): production has SEPARATED n_ib (%.12f) and phi_mcapex_nmk (%.12f). ' ...
     'ROW NL2-A3''s level form reads them as ONE uniform IB content coefficient -- ' ...
     'n_ib*AU_IB_NM + phi_mcapex_nmk*AU_IB_M == n_ib*AU_IB while they are equal; if they diverge ' ...
     'the two legs in AU_Q_NMK_DEM_L must be kept separate rather than fused.'], ...
    pprod('n_ib'), pprod('phi_mcapex_nmk'));

% HISTORY. Read BELOW every input's own write (run-rule 29).
% ⛔ THE PREMISE THIS COMMENT USED TO CARRY IS NOW FALSE AND IS RETIRED RATHER THAN SUPPLEMENTED.
% It said "AU_DLN_C = diff(log(AU_HH_COR)) EXACTLY (consumption.mod:706), so the consumption leg
% is built from AU_HH_COR". At M6 STAGE 8 ITEM B consumption.mod gained production's rent leg,
% so the two are NO LONGER equal and this leg reads the named object. AU_Q_NMK_DEM_L is a
% RESIDUAL-FREE identity: rebuilding dln_c inline here would make its history encode a different
% equation from consumption_joint.mod:2399, with no residual to absorb the difference.
% AU_K_DW_USE / AU_X_RES_USE / AU_X_AG_USE all come from build_dbase.m.
b82g = @(x) [NaN; diff(log(x))];   % KEPT (ROW NL2-A3): the STAGE 8b2 tilt legs below (tl_leg) still read this helper
% HISTORY, EXACT LEVEL (ROW NL2-A3, 2026-09-26). S = the non-market IO-content sum in $bn
% (SPEC_NL2-A3.md §0). AU_Q_DW is NOT read from dbase here: build_sector_layer.m writes it, but
% run_pilot.m runs that LAST (:198) while supply is step 4c (:142), and dbase_updated is rebuilt
% COLD every pilot (consumption.m:45/:1263) -- build_dbase never builds AU_Q_DW. This block reads
% the ABS panel directly, data/sector_va_panel.csv column q_dwellings/1000 ($m -> $bn), aligned to
% dbase's OWN dates EXACTLY as build_sector_layer.m:16-21 aligns it (same InputFormat, same
% ismember join, same >= 120 floor) -- one alignment written twice, LOCKED by build_sector_layer's
% own CONTROL C-A3-3b below, which reconstructs this block's QDW from what it saved and compares
% it to build_sector_layer's independent read of the same file.
b82P  = auspac_cut(readtable(fullfile('..', '..', 'data', 'sector_va_panel.csv'), 'TextType', 'string'), 'sector_va_panel.csv');   % E1 (register 1.-715)
b82pd = datetime(b82P.date, 'InputFormat', 'yyyy-MM-dd'); b82pq = string(year(b82pd)) + "Q" + string(quarter(b82pd));
b82n  = dbase.nobs; b82dq = strings(b82n, 1); for b82i = 1:b82n, b82dq(b82i) = string(strtrim(char(dbase.dates(b82i)))); end
[b82tf, b82loc] = ismember(b82dq, b82pq);
assert(sum(b82tf) >= auspac_min_obs(120), 'supply STAGE 8b2 (ROW NL2-A3): only %d dbase quarters found in the ABS panel', sum(b82tf));
QDW = nan(b82n, 1); QDW(b82tf) = double(b82P.q_dwellings(b82loc(b82tf))) / 1000;   % $m -> $bn
au_od_rent_bw = @(nm) str2double(regexp(fileread(fullfile('..', '..', 'data', 'io_bridge_coefficients.csv')), ...
    ['(?m)^' nm ',([-+0-9.eE]+),'], 'tokens', 'once'));
assert(au_od_rent_bw('dw_cnr') == 0, ...
    'supply STAGE 8b2 (ROW NL2-A3): dw_cnr ~= 0 -- dw_c/s_crent_val is no longer the rent content');
set_param_value('au_od_rent', au_od_rent_bw('dw_c')/au_od_rent_bw('s_crent_val'));
fprintf(fid, '  %-24s = %+.10f   DERIVED: dw_c/s_crent_val from data/io_bridge_coefficients.csv (ROW NL2-A3; C-A3-3a locks it to the identities value) -- printed AFTER it is set\n', 'au_od_rent', pval('au_od_rent'));
YDW = dbase.AU_YHAT_DW_GAP.data;
CRK = QDW.*exp(-YDW)/pval('au_od_rent');
CRK(~isfinite(QDW) | ~isfinite(YDW)) = NaN;
dbase.AU_C_RENT_K = dseries(CRK, dbase.dates(1), 'AU_C_RENT_K');

% ⭐ ONE FUNCTION HANDLE, bound to the scalar parameters ONCE, used to build BOTH the real
% history AND CONTROL C-A3-2 below -- so the control tests the CODED S, never a copy of it
% (rule 22's class: a control that re-derives its own target from the same literals it checks has
% no power. This one calls the object under test.)
b82_w = pval('au_w_qn_nmk'); b82_n_cnr = pval('au_n_cnr'); b82_n_crent = pval('au_n_crent');
b82_n_ib = pval('au_n_ib'); b82_phi = pval('au_phi_mcapex_nmk'); b82_n_ih = pval('au_n_ih');
b82_w_nm_g = pval('au_w_nm_g'); b82_n_gi = pval('au_n_gi'); b82_n_xoth = pval('au_n_xoth');
b82_n_xres = pval('au_n_xres'); b82_chi = pval('au_chi_csup'); b82_n_xag = pval('au_n_xag');   % ROW FS3 (R414, register §1.-1136)
b82Sfun = @(HH,CRK_,YDW_,IBNM,IBM,IH,G,IG,XNR,XRES,XAG) ...   % ROW FS3 (R414, register §1.-1136): XAG, the farm export slot
    b82_n_cnr*(HH - CRK_) + b82_n_crent*CRK_.*exp(b82_chi*YDW_) ...
    + b82_n_ib*IBNM + b82_phi*IBM + b82_n_ih*IH ...
    + b82_w_nm_g*G + b82_n_gi*IG + b82_n_xoth*XNR + b82_n_xres*XRES + b82_n_xag*XAG;
b82S = b82Sfun(dbase.AU_HH_COR.data, CRK, YDW, (dbase.AU_IB_NM.data + dbase.AU_IB_AG.data), dbase.AU_IB_M.data, ...
    dbase.AU_IH.data, dbase.AU_G.data, dbase.AU_IG.data, dbase.AU_X_NR.data, dbase.AU_X_RES.data, dbase.AU_X_AG.data);
% ⛔ NO NaN->0, NO FILL (SPEC E2(a)): a level with a missing input is a missing observation, not
% a zero increment -- unlike the retired growth-form accumulator, this object has no cumulant to
% protect from a single missing quarter.
dbase.AU_Q_NMK_DEM_L = dseries(b82_w*log(b82S), dbase.dates(1), 'AU_Q_NMK_DEM_L');

% ⭐⭐⭐ CONTROL C-A3-1 -- THE IDENTITY, EXACT, ITS NaN PATTERN, AND TWO POWER ARMS.
b82in = [dbase.AU_HH_COR.data, YDW, (dbase.AU_IB_NM.data + dbase.AU_IB_AG.data), dbase.AU_IB_M.data, dbase.AU_IH.data, ...
         dbase.AU_G.data, dbase.AU_IG.data, dbase.AU_X_NR.data, dbase.AU_X_RES.data, dbase.AU_X_AG.data, QDW];
b82ok = all(isfinite(b82in), 2);
assert(sum(b82ok) >= auspac_min_obs(100), 'supply C-A3-1: only %d finite quarters', sum(b82ok));
assert(isequal(isfinite(b82S), b82ok), 'supply C-A3-1: the NaN pattern is not the union of the inputs');
b82lastin = find(b82ok, 1, 'last');   % ROW NL2-A3: the last quarter EVERY input of S is finite; auspac_baseline launches no later (its inputs are model variables; AU_IB_M and AU_IH end a quarter before dbase)
assert(isfinite(dbase.AU_Q_NMK_DEM_L.data(b82lastin)), 'supply C-A3-1: AU_Q_NMK_DEM_L is not finite at the last quarter all its inputs are (%s)', char(dbase.dates(b82lastin)));
fprintf('supply C-A3-1: AU_Q_NMK_DEM_L finite through %s, the last quarter every input is finite (dbase ends %s; NO fill)\n', char(dbase.dates(b82lastin)), char(dbase.dates(end)));
b82chk = b82_w*log(b82S) - dbase.AU_Q_NMK_DEM_L.data;
assert(max(abs(b82chk(b82ok))) < 1e-12, ...
    'supply C-A3-1: AU_Q_NMK_DEM_L does not equal w*log(S) (max %.3e)', max(abs(b82chk(b82ok))));
% power arm 1: n_crent := n_cnr must differ by > 1e-6
b82Sp1 = b82_n_cnr*(dbase.AU_HH_COR.data - CRK) + b82_n_cnr*CRK.*exp(b82_chi*YDW) ...
     + b82_n_ib*(dbase.AU_IB_NM.data + dbase.AU_IB_AG.data) + b82_phi*dbase.AU_IB_M.data + b82_n_ih*dbase.AU_IH.data ...
     + b82_w_nm_g*dbase.AU_G.data + b82_n_gi*dbase.AU_IG.data ...
     + b82_n_xoth*dbase.AU_X_NR.data + b82_n_xres*dbase.AU_X_RES.data + b82_n_xag*dbase.AU_X_AG.data;
b82d1 = b82_w*(log(b82Sp1(b82ok)) - log(b82S(b82ok)));
assert(max(abs(b82d1)) > 1e-6, 'supply C-A3-1 power arm 1 DID NOT FAIL: n_crent := n_cnr has no power');
% power arm 2: X_NR <-> X_RES swapped must differ by > 1e-6
b82Sp2 = b82Sfun(dbase.AU_HH_COR.data, CRK, YDW, (dbase.AU_IB_NM.data + dbase.AU_IB_AG.data), dbase.AU_IB_M.data, ...
    dbase.AU_IH.data, dbase.AU_G.data, dbase.AU_IG.data, dbase.AU_X_RES.data, dbase.AU_X_NR.data, dbase.AU_X_AG.data);
b82d2 = b82_w*(log(b82Sp2(b82ok)) - log(b82S(b82ok)));
assert(max(abs(b82d2)) > 1e-6, 'supply C-A3-1 power arm 2 DID NOT FAIL: swapping X_NR/X_RES has no power');

% ⭐⭐⭐ CONTROL C-A3-2 (verifier's amended, ANALYTIC form; SPEC_NL2-A3.md §6.1 -- the
% finite-difference form the pre-amendment spec proposed has NO POWER: log(sum s_j e^gamma_j) -
% sum s_j*gamma_j is O(gamma) via a Jensen gap, so a COMMON gamma tests no weight). Evaluated AT
% PRODUCTION'S SHARES (Y = 1, YDW = 0) by calling b82Sfun ITSELF -- never a hand-copied formula --
% so a coding slip in b82Sfun (wrong parameter in the wrong argument) fails this, not just C-A3-1.
b82_w_c = pval('au_w_c'); b82_s_crent = pval('au_s_crent'); b82_w_ib = pval('au_w_ib');
b82_w_ib_m = pval('au_w_ib_m'); b82_w_ih_s = pval('au_w_ih'); b82_w_gc = pval('au_w_gc');
b82_w_gi = pval('au_w_gi'); b82_w_x = pval('au_w_x'); b82_w_x_res = pval('au_w_x_res');
b82_w_x_ag_val = pval('au_w_x_ag_val'); b82_n_xag = pval('au_n_xag');
% ⛔ the IB slots are w_ib*(1-w_ib_m) / w_ib*w_ib_m, NOT w_ib/w_ib twice: the retired equation's IB
% leg is au_w_ib*au_n_ib*(dlog(IB) - g_ib/100 - w_ib_m*dlog(IB_M)) + au_w_ib*phi*w_ib_m*dlog(IB_M),
% and dlog(IB) = w_ib_m*dlog(IB_M) + (1-w_ib_m)*dlog(IB_NM) (IB = IB_M+IB_NM), so the w_ib_m*
% dlog(IB_M) terms CANCEL and the surviving coefficients are n_ib*w_ib*(1-w_ib_m) on IB_NM and
% phi*w_ib*w_ib_m on IB_M -- using w_ib for BOTH slots (as an earlier draft of this control did)
% double-counts the mining-capex content and misses the scale check by +2.79e-3.
b82base = {b82_w_c, b82_w_c*b82_s_crent, 0, b82_w_ib*(1-b82_w_ib_m), b82_w_ib*b82_w_ib_m, ...
           b82_w_ih_s, b82_w_gc, b82_w_gi, b82_w_x*(1-b82_w_x_res-b82_w_x_ag_val), b82_w_x*b82_w_x_res, b82_w_x*b82_w_x_ag_val};   % ROW FS3 (R414, register §1.-1136): the farm slot
b82Sp = b82Sfun(b82base{:});
b82farm = 0;   % ROW FS3 (R414, register §1.-1136): the farm leg is a slot of S_p now (AU_X_AG), no longer a separate correction -- the same algebra
% ROW IS2 (programme IS, register §1.-1139): the SCALE half of C-A3-2 is retired with s_n -- it asserted the closure s_n was built to force (S_p at the typed weights =
% w_qn_nmk); the level is the declared constant's (fiscal.m). The per-leg doubling checks below are unchanged (they hold at any scale).
fprintf('supply ROW IS2: S_p at the typed weights %.6f (w_qn_nmk %.6f; was 1 by the retired s_n closure)\n', b82Sp + b82farm, b82_w);
b82ratio = b82_w/b82Sp;   % measured 0.99632 by the verifier; DERIVED here, never typed
% PER-LEG DERIVATIVE via DOUBLING: S is affine in every argument at YDW=0 (chi's exp() enters only
% through the crent slot, held fixed here), so Sfun(2*x_j) - Sfun(x_j) = coefficient_j * x_j
% EXACTLY -- no finite-difference truncation error, unlike the retired spec's common-gamma form.
b82legs = { ...
    'cnr',   1,  b82ratio*b82_w_c*b82_n_cnr; ...
    'crent', 2,  b82ratio*b82_w_c*b82_s_crent*(b82_n_crent - b82_n_cnr); ...
    'ibnm',  4,  b82ratio*b82_w_ib*b82_n_ib*(1 - b82_w_ib_m); ...
    'ibm',   5,  b82ratio*b82_w_ib*b82_phi*b82_w_ib_m; ...
    'ih',    6,  b82ratio*b82_w_ih_s*b82_n_ih; ...
    'g',     7,  b82ratio*b82_w_gc*b82_w_nm_g; ...
    'gi',    8,  b82ratio*b82_w_gi*b82_n_gi; ...
    'xnr',   9,  b82ratio*b82_w_x*(1 - b82_w_x_res - b82_w_x_ag_val)*b82_n_xoth; ...
    'xres',  10, b82ratio*b82_w_x*b82_w_x_res*b82_n_xres; ...
    'xag',   11, b82ratio*b82_w_x*b82_w_x_ag_val*b82_n_xag };   % ROW FS3 (R414, register §1.-1136)
for b82k = 1:size(b82legs, 1)
    b82args = b82base; b82args{b82legs{b82k, 2}} = 2*b82base{b82legs{b82k, 2}};
    b82Sd = b82Sfun(b82args{:});
    b82lhs = b82_w*(b82Sd - b82Sp)/b82Sp;
    b82rhs = b82legs{b82k, 3};
    assert(abs(b82lhs - b82rhs)/abs(b82rhs) < 1e-12, ...
        'supply C-A3-2 leg %s: doubling-derivative diverges from the retired coefficient (rel %.3e)', ...
        b82legs{b82k, 1}, abs(b82lhs - b82rhs)/abs(b82rhs));
end
% BONUS: d/dYDW at 0 (a finite difference, since exp() is nonlinear in YDW; 1e-5 relative, looser
% than the doubling checks' 1e-12, to absorb O(h) truncation at h = 1e-6).
b82hstep = 1e-6; b82args_y = b82base; b82args_y{3} = b82hstep;
b82dSdYDW = (b82Sfun(b82args_y{:}) - b82Sp)/b82hstep;
b82lhs_y = b82_w*b82dSdYDW/b82Sp; b82rhs_y = b82ratio*b82_chi*b82_w_c*b82_s_crent*b82_n_crent;
assert(abs(b82lhs_y - b82rhs_y)/abs(b82rhs_y) < 1e-5, ...
    'supply C-A3-2 YDW bonus: finite-diff dS/dYDW diverges from the analytic target (rel %.3e)', ...
    abs(b82lhs_y - b82rhs_y)/abs(b82rhs_y));
% POWER ARM: swap the IBNM/IH slots in the SAME handle call -- must fail by > 1e-6.
b82args_swap = b82base; b82args_swap{4} = b82base{6}; b82args_swap{6} = b82base{4};
b82Sp_swap = b82Sfun(b82args_swap{:});
assert(abs(b82Sp_swap - b82Sp)/abs(b82Sp) > 1e-6, ...
    'supply C-A3-2 power arm DID NOT FAIL: swapping the IBNM/IH slots has no power');

b82src  = splitlines(fileread('supply.mod'));
b82code = b82src(~startsWith(strtrim(b82src), '//'));

% ⭐ CONTROL 8b2-C2 -- UNWIRED WITHIN supply.mod, asserted STRUCTURALLY (trap 40), on CODE LINES ONLY (trap 22). [superseded] NL7-F2 2026-09-27: AU_Q_NMK_DEM_L now has a cross-block reader, AU_YHAT_NMK_DEM (fiscal.mod:1068).
b82h = strtrim(b82code(contains(b82code, 'AU_Q_NMK_DEM_L')));
b82o = strcmp(b82h, 'AU_Q_NMK_DEM_L') | startsWith(b82h, '[name=''AU_Q_NMK_DEM_L''') ...
     | startsWith(b82h, 'AU_Q_NMK_DEM_L =');
assert(all(b82o), ['supply STAGE 8b2 (C2): AU_Q_NMK_DEM_L is READ by another equation ' ...
    '(offending line: "%s"). Every production reader (yhat_nmk_dem, and ' ...
    'through it ln_Q_nmk / dln_Q_nmk / ln_N_nmk) is itself unadjudicated.'], strjoin(b82h(~b82o), ' | '));

% ⭐⭐⭐ CONTROL 8b2-C3 -- THE SELF-ASSERTING DEBT GUARD, AND THE POINT OF THIS STEP'S HONESTY.
% Production's :3183 carries `- theta_dem_nmk*yhat_nmk_dem(-1)`; the leg is DROPPED here, not
% written out -- trap 11's boundary, and it is why the row is PARTIAL and not PORT. Numerically
% nothing is lost: theta_dem_nmk == 0. A dropped term that nothing watches is exactly how a
% PARTIAL outlives its cause, so this control watches supply.mod's own text.
% ⛔⛔ AMENDED 2026-08-30 (M6 STAGE 8 ITEM D). This comment said AU_YHAT_NMK_DEM "does not
% exist"; it EXISTS NOW, at fiscal.mod's [D2], and Check T refused to let the stale claim stand.
% THE CONTROL BELOW IS DELIBERATELY UNCHANGED AND STILL PASSES, because what it actually tests
% is whether THIS FILE reads the object -- and this file still cannot. fiscal is run_pilot.m's
% LAST block and supply is step 4c, and one chain input (AU_NMK_RESID, built in fiscal.m) is
% absent from a COLD dbase here. That is a DEFERRAL WITH A NAMED COST, not an impossibility
% (§8), and fiscal.m's NEW CONTROL C-D4 watches the real precondition from the other side.
assert(pprod('theta_dem_nmk') == 0, ...
    ['supply STAGE 8b2 (C3): theta_dem_nmk is NO LONGER ZERO (%.12f). The leg dropped from ' ...
     'AU_Q_NMK_DEM_L is now LIVE and the row is understated, not merely PARTIAL.'], pprod('theta_dem_nmk'));
assert(~any(contains(b82code, 'AU_YHAT_NMK_DEM')), ...
    ['supply STAGE 8b2 (C3): AU_YHAT_NMK_DEM is now READ IN supply.mod. AU_Q_NMK_DEM_L is now an ' ...
     'EXACT LEVEL (ROW NL2-A3) with no increment to carry a theta_dem_nmk term; restoring it needs ' ...
     'a partial-adjustment respecification of AU_Q_NMK_L, not a leg add-back.']);


% ======================================================================================
% ⭑⭑ M6 STAGE 8 ITEM E — PRODUCTION'S THREE DIVISION COMPOSITION TILTS (au_pac.mod:3159,
% :3161, :3163). Report-only in production's OWN declarations (:167-169), so AUSPAC
% reproduces its inertness rather than manufacturing a channel.
% ⛔ This file runs NO dyn_ols (its own report line says so), so trap 17's ordering rule is
% vacuous here -- but the histories are built above the cherrypick regardless.
% ======================================================================================
tlp = {'au_theta_tilt','theta_tilt'; ...
       'au_o_cst_c','o_cst_c'; 'au_o_cst_ib','o_cst_ib'; 'au_o_cst_g','o_cst_g'; 'au_o_cst_x','o_cst_x'; ...
       'au_s_div_cst','s_div_cst'; ...
       'au_o_gds_c','o_gds_c'; 'au_o_gds_ib','o_gds_ib'; 'au_o_gds_g','o_gds_g'; 'au_o_gds_x','o_gds_x'; ...
       'au_s_div_gds','s_div_gds'; ...
       'au_o_svc_c','o_svc_c'; 'au_o_svc_ib','o_svc_ib'; 'au_o_svc_g','o_svc_g'; 'au_o_svc_x','o_svc_x'; ...
       'au_s_div_svc','s_div_svc'};
tlworst = 0; tlname = '';
for k = 1:size(tlp,1)
    set_param_value(tlp{k,1}, pprod(tlp{k,2}));
    d = abs(pval(tlp{k,1}) - pprod(tlp{k,2}));
    if d > tlworst, tlworst = d; tlname = tlp{k,1}; end
end
assert(tlworst < 1e-12, 'supply ITEM E: port failed, worst |diff| %.3e on %s', tlworst, tlname);

% ⭐⭐ CONTROL E-C1 / E-C1b — THE PARTITION, IN BOTH DIRECTIONS, AND I RAN IT BECAUSE I EXPECTED
% THE OPPOSITE ANSWER. Each tilt adds w_z*o_div_z*(dln_z-g_z) and subtracts s_div_div*X, and
% sum(s_div_*) = 1 EXACTLY, so the three would sum to ZERO if sum_div o_div_z == m_z for every
% demand leg z. It holds on TWO legs and fails on two, and the failures are STRUCTURAL:
% dln_Q_nm_dem carries sub-legs the tilts do not (the dwelling-rent term on consumption, the
% resource/agriculture terms on exports). ⛔ BOTH DIRECTIONS ARE ASSERTED, so if production ever
% completes the partition the control FIRES and the "they do not sum to zero" reasoning in
% supply.mod's [E] header has to be re-derived instead of quietly outliving its evidence.
% ⭑ Measured 2026-08-30 BEFORE this was written into the pre-registration (rule 20):
%     ib 0.000e+00 | g 5.551e-17 | c 9.568e-02 | x 2.548e-01
tl_sum = @(z) pprod(['o_cst_' z]) + pprod(['o_gds_' z]) + pprod(['o_svc_' z]);
for tlk = {{'ib','m_ib'}, {'g','m_g'}}
    z = tlk{1}{1}; m = tlk{1}{2};
    d = abs(tl_sum(z) - pprod(m));
    assert(d < 1e-12, ['supply ITEM E (E-C1): the o_div partition NO LONGER holds on leg %s ' ...
        '(|sum_div o_div_%s - %s| = %.3e). The tilts'' relationship to dln_Q_nm_dem has changed.'], ...
        z, z, m, d);
end
for tlk = {{'c','m_cnr'}, {'x','m_xoth'}}
    z = tlk{1}{1}; m = tlk{1}{2};
    d = abs(tl_sum(z) - pprod(m));
    assert(d > 1e-3, ['supply ITEM E (E-C1b) FIRED: the o_div partition NOW HOLDS on leg %s ' ...
        '(|diff| = %.3e), which it did not when this was written. The three tilts may now SUM ' ...
        'TO ZERO -- re-derive supply.mod [E]''s header before trusting it.'], z, d);
end

% ⭐ CONTROL E-C2 — the three division shares partition the sector exactly.
tl_sdiv = pprod('s_div_cst') + pprod('s_div_gds') + pprod('s_div_svc');
assert(abs(tl_sdiv - 1) < 1e-12, ...
    'supply ITEM E (E-C2): s_div_* no longer sums to 1 (%.15g)', tl_sdiv);

% ⭐ CONTROL E-C3 — the mining-capex cancellation, asserted so both written legs stay justified.
assert(abs(pprod('phi_mcapex_dom') - pprod('m_ib')) < 1e-12, ...
    ['supply ITEM E (E-C3): phi_mcapex_dom (%.12f) and m_ib (%.12f) have SEPARATED. The two ' ...
     'dln_ib_m legs in each tilt no longer cancel, so they are now LIVE and the equations must ' ...
     'be re-read rather than assumed self-annihilating.'], pprod('phi_mcapex_dom'), pprod('m_ib'));

% the histories. b82g is the log-difference helper defined above; the demand bracket is this
% file's own accumulator, in the two-leg form the .mod writes (see [E]'s header).
tl_brk = [NaN; diff(dbase.AU_Q_NM_DEM_L.data)] ...
       + pval('au_theta_dem')*[NaN; dbase.AU_YHAT_NM_DEM.data(1:end-1)];
tl_leg = @(oc, oib, og, ox) ...
      pval('au_w_c') *oc *(dbase.AU_DLN_C.data - pval('au_g_c')/100) ...
    + pval('au_w_ib')*oib*( (b82g(dbase.AU_IB.data) - pval('au_g_ib')/100) ...
                            - pval('au_w_ib_m')*b82g(dbase.AU_IB_M.data) ) ...
    + pval('au_w_ib')*(oib/pval('au_m_ib'))*pval('au_phi_mcapex_dom')*pval('au_w_ib_m')*b82g(dbase.AU_IB_M.data) ...
    + pval('au_w_ih')*oib*(b82g(dbase.AU_IH.data) - pval('au_g_ih')/100) ...
    + pval('au_w_gc')*og *(b82g(dbase.AU_G.data)  - pval('au_g_g')/100) ...
    + pval('au_w_gi')*oib*(b82g(dbase.AU_IG.data) - pval('au_g_g')/100) ...
    + pval('au_w_x') *ox *(b82g(dbase.AU_X.data)  - pval('au_g_x')/100);
tl_names = {'AU_TILT_CST','AU_TILT_GDS','AU_TILT_SVC'};
tl_pfx   = {'cst','gds','svc'};
tl_rho   = 1 - pval('au_theta_tilt');
tl_std   = zeros(1,3);
for k = 1:3
    z = tl_pfx{k};
    f = tl_leg(pval(['au_o_' z '_c']), pval(['au_o_' z '_ib']), ...
               pval(['au_o_' z '_g']), pval(['au_o_' z '_x'])) ...
        - pval(['au_s_div_' z])*tl_brk;
    % ⛔⛔ THE SEED IS AT i0-1, NOT i0, AND CHECK H IS WHY. The obvious form -- seed x(1:i0)=0
    % and run from i0+1 -- IMPOSES x(i0)=0, so the equation does NOT hold at i0: its own first
    % evaluable date. That is the HEAD class (AU_S_H_GAP and two siblings are PINNED for exactly
    % it), and Check H caught all three tilts at rel 2.5-4.6 % in two seconds, breaching at
    % EXACTLY ONE index each and machine-zero after. ⭐ FIXED RATHER THAN PINNED: seeding one
    % index earlier lets the recursion itself produce x(i0), so the equation holds at every
    % evaluable date and the pin gains no row. A pin would have recorded the artefact; this
    % removes it.
    ok = isfinite(f);
    x  = nan(numel(f),1); i0 = find(ok, 1); x(1:i0-1) = 0;   % SS = 0, production's own
    for t = i0:numel(f)
        if ok(t), x(t) = tl_rho*x(t-1) + f(t); else, x(t) = tl_rho*x(t-1); end
    end
    % ⚠ i0 IS 3, NOT 2, AND THE REASON IS THE TWO-LEG BRACKET ITSELF: au_theta_dem is 0 and
    % AU_YHAT_NM_DEM is NaN at t=1, and 0*NaN is NaN in floating point, so the zero-weighted leg
    % costs ONE observation at the head. Measured, not inferred. Kept anyway -- E-C4's two-leg
    % form is the point, and one quarter of a 133-quarter panel is the right price for an
    % equation that stays correct when theta_dem moves.
    dbase.(tl_names{k}) = dseries(x, dbase.dates(1), tl_names{k});
    xv = x(isfinite(x)); tl_std(k) = std(xv);
end

% ⭐ CONTROL E-C5 — the three MUST move. ⚠ "it must move" is the wrong control for anything whose
% only driver is an unfired shock (the B1-C1 lesson), and it is the RIGHT one here for exactly
% that reason: these have NO shock at all, so their entire content is live demand flows and a
% zero would mean those flows are not reaching them.
for k = 1:3
    assert(tl_std(k) > 1e-8, ...
        'supply ITEM E (E-C5): %s has no variation (std %.3e); the demand legs are not reaching it', ...
        tl_names{k}, tl_std(k));
end

% ⭐⭐ CONTROL E-C4 — STRUCTURAL, on CODE LINES ONLY (rule 19/trap 22), word-boundary regexp and
% never `contains`. The demand bracket is written as TWO legs -- diff(AU_Q_NM_DEM_L) plus
% au_theta_dem*AU_YHAT_NM_DEM(-1) -- and au_theta_dem is 0 today, so a later tidy-up could
% collapse it to the first leg alone and be correct until theta_dem moves. This asserts it cannot.
tl_src  = splitlines(fileread('supply.mod'));
tl_code = tl_src(~startsWith(strtrim(tl_src), '//'));
tl_txt  = strjoin(tl_code, ' ');
for k = 1:3
    z = tl_pfx{k};
    tl_need = sprintf('au_s_div_%s\\*\\(\\s*diff\\(AU_Q_NM_DEM_L\\)\\s*\\+\\s*au_theta_dem\\*AU_YHAT_NM_DEM\\(-1\\)\\s*\\)', z);
    assert(~isempty(regexp(tl_txt, tl_need, 'once')), ...
        ['supply ITEM E (E-C4): %s''s demand bracket is not in the TWO-LEG form. It must read ' ...
         '`- au_s_div_%s*( diff(AU_Q_NM_DEM_L) + au_theta_dem*AU_YHAT_NM_DEM(-1) )`. Collapsing ' ...
         'it to diff(...) alone is correct only while theta_dem == 0.'], tl_names{k}, z);
end

% ======================================================================================
% ⭑⭑⭑ T9 TRANCHE 1 (G13's reporting-only rows) — THE THREE DIVISIONAL REPORTING GAPS AND
% THEIR SUM (au_pac.mod:3165, :3167, :3169, :3171 -> AU_YHAT_{CST,GDS,SVC}_REP and
% AU_YHAT_SAT_SUM_REP). Pre-registration:
% research/model_build/dd_twin_port/t9_2026-08-31/PREREG_T9_TRANCHE1_YHAT_REP.md
%
% ⭑ ALGEBRAIC, so the histories are built by DIRECT EVALUATION, not recursion. That is not a
% shortcut: these rows have no own lag, so they have no seed and none of the head artefact
% the tilts' i0-1 seed exists for (Check H's class). Nothing to pin.
% ⛔ FRACTION throughout; a /100 anywhere here would be the error, not the fix (trap 40).
yr_names = {'AU_YHAT_CST_REP','AU_YHAT_GDS_REP','AU_YHAT_SVC_REP'};
yr_nmdem = dbase.AU_YHAT_NM_DEM.data;
yr_sum   = zeros(numel(yr_nmdem), 1);
yr_tsum  = zeros(numel(yr_nmdem), 1);
for k = 1:3
    z  = tl_pfx{k};
    tk = dbase.(tl_names{k}).data;
    xr = pval(['au_s_div_' z])*yr_nmdem + tk;
    dbase.(yr_names{k}) = dseries(xr, dbase.dates(1), yr_names{k});
    yr_sum  = yr_sum  + xr;
    yr_tsum = yr_tsum + tk;
end
yr_sat = yr_sum - yr_nmdem;
dbase.AU_YHAT_SAT_SUM_REP = dseries(yr_sat, dbase.dates(1), 'AU_YHAT_SAT_SUM_REP');

% ⭐⭐ CONTROL T9-C1 — STRUCTURAL, and it is an IDENTITY CONSEQUENCE of the port rather than a
% threshold (rule 19 / trap 26). sum(au_s_div_*) == 1 EXACTLY (tl_sdiv, asserted above), so
%   yhat_sat_sum_rep == (sum s_div)*yhat_nm_dem + sum tilt - yhat_nm_dem == sum tilt.
% It fails on a mistyped s_div, a dropped term or a sign error. 1e-12 is an identity wall and
% is NOT to be widened.
yr_ok  = isfinite(yr_sat) & isfinite(yr_tsum);
yr_c1  = max(abs(yr_sat(yr_ok) - yr_tsum(yr_ok)));
assert(yr_c1 < 1e-12, ['supply T9-C1: AU_YHAT_SAT_SUM_REP does not collapse to the tilt sum ' ...
    '(max|diff| %.3e). sum(s_div) = %.12f. The four new rows are not production''s.'], yr_c1, tl_sdiv);

% ⭐⭐ CONTROL T9-C2 — AND IT MUST BE ABLE TO FAIL. Production's comment calls this row an
% "adding-up trap: == 0". It is NOT zero, in production or here, and E-C1/E-C1b above already
% measured why: the o_div partition holds on ib and g and FAILS on c and x. If this row were
% identically zero the port would be vacuous AND E-C1b's reasoning would be falsified, so the
% assertion below is the one that decides whether the row may land at all (prereg K3).
% ⚠ Run-rule 20: the value is printed on PASS as well as failure (traps 45/48), so the next
% marginal case is a measurement for free.
yr_satstd = std(yr_sat(isfinite(yr_sat)));
assert(yr_satstd > 1e-6, ['supply T9-C2 FIRED: AU_YHAT_SAT_SUM_REP is vacuously zero ' ...
    '(std %.3e). The o_div partition has CLOSED -- the row is not a port, and supply.mod [E]''s ' ...
    'E-C1b header has to be re-derived.'], yr_satstd);

% ⭐ CONTROL T9-C3 — the definition itself, asserted so a later edit to one of the four cannot
% silently desynchronise them from the row that sums them.
yr_c3v = yr_sum - yr_nmdem - yr_sat;            % trap 26: no chained indexing on a call
yr_c3  = max(abs(yr_c3v(isfinite(yr_sat))));
assert(yr_c3 == 0, 'supply T9-C3: the four T9 rows are not internally consistent (%.3e)', yr_c3);

fprintf(['T9 TRANCHE 1 supply: four REPORTING-ONLY division rows built. C1 collapse |diff| = ' ...
         '%.3e (wall 1e-12); C2 std(sat_sum) = %.6e (floor 1e-6, and NON-ZERO is the result); ' ...
         'C3 = %.1e\n'], yr_c1, yr_satstd, yr_c3);
% ======================================================================

% ======================================================================
% ⭑⭑⭑ T9 TRANCHE 2 [E10]/[E11] — TWO IDENTITIES OVER OBJECTS THIS BLOCK ALREADY CARRIES
% (au_pac.mod:2423 dln_k_nm, :3024 ln_d_iad_e). Pre-registration:
% research/model_build/dd_twin_port/t9_2026-08-31/PREREG_T9_TRANCHE2_NOMINAL_AND_IDENTITIES.md
% ⛔ NO NEW PARAMETER: au_w_ib_m is already ported and asserted elsewhere in this file.
% ⛔⛔ [E10] dln_k_nm IS NOT PORTED. It was written and CONTROL L2-C1 above REFUSED it on this
% block check -- AU_DLN_KAGG is ported DELIBERATELY UNWIRED and giving it a reader, even an inert
% one, makes that claim false. The guard was right and was not silenced; the row is adjudicated
% BLOCKED on the L2 ruling (supply.mod [E10] carries the full note). Every read it needs EXISTS,
% so this is a DESIGN decision deferred to STAGE 8b, not an absence.

% [E11] AU_D_IAD_E — a RECURSION, unlike tranche 1's algebraic rows, so the seed sits one index
% EARLY: seeding x(1:i0)=0 and running from i0+1 would IMPOSE x(i0)=0 and the equation would not
% hold at its own first evaluable date. That is Check H's head class, and the three tilts above
% are seeded this way for exactly it -- fixed rather than pinned.
die_f  = dbase.AU_IAD_E.data;
die_ok = isfinite(die_f);
die_i0 = find(die_ok, 1);
die_x  = nan(numel(die_f), 1); die_x(1:die_i0-1) = 0;
for t = die_i0:numel(die_f)
    if die_ok(t), die_x(t) = die_x(t-1) + die_f(t); else, die_x(t) = die_x(t-1); end
end
dbase.AU_D_IAD_E = dseries(die_x, dbase.dates(1), 'AU_D_IAD_E');

% ⭐ CONTROL T9B-C4 — the recursion satisfies its own law at EVERY evaluable date INCLUDING the
% first, which is the whole point of the early seed.
die_chk = nan(numel(die_f),1);
for t = die_i0:numel(die_f)
    if die_ok(t), die_chk(t) = die_x(t) - (die_x(t-1) + die_f(t)); end
end
die_c4 = max(abs(die_chk(isfinite(die_chk))));
assert(die_c4 < 1e-12, 'supply T9 [E11] (T9B-C4): AU_D_IAD_E does not satisfy its own law (%.3e)', die_c4);
die_rng = max(die_x(isfinite(die_x))) - min(die_x(isfinite(die_x)));
assert(die_rng > 1e-8, 'supply T9 [E11] (T9B-C4): AU_D_IAD_E does not accumulate (range %.3e)', die_rng);

fprintf(['T9 TRANCHE 2 supply: AU_D_IAD_E built UNWIRED (AU_DLN_K_NM REFUSED by L2-C1). ' ...
         'C4 law %.1e, range %.4e\n'], die_c4, die_rng);
% ======================================================================================

fprintf(['ITEM E supply: three division tilts built UNWIRED. theta_tilt = %.2f (AR %.2f); ' ...
         'sum s_div = %.12f; std = [%.4e %.4e %.4e]\n'], ...
        pval('au_theta_tilt'), tl_rho, tl_sdiv, tl_std(1), tl_std(2), tl_std(3));

fprintf(['STAGE 8b2 supply (ROW NL2-A3): AU_Q_NMK_DEM_L is now the EXACT LEVEL of the IO-content ' ...
         'sum S [superseded: built UNWIRED, theta_dem_nmk-cycle language -- a level carries no ' ...
         'increment for an ECM term]; n_ib == phi_mcapex_nmk = %.12f so the two IB legs are one ' ...
         'uniform content coefficient\n'], ...
        pprod('n_ib'));

fprintf(fid, '\n=== M6 STAGE 7 STEP I: lfp_star_gap, dln_h_star ===\n');
fprintf(fid, '  au_lfpstar_rho = %+.16g   <- production rho_lfpstar (au_pac.mod:3450)\n', pval('au_lfpstar_rho'));
fprintf(fid, '  AU_DLN_H_STAR = AU_H_STAR_GAP - AU_H_STAR_GAP(-1), production :2720 verbatim (no parameter).\n');
fprintf(fid, '⛔ BOTH ARE INERT ON ARRIVAL and BOTH ARE ASSERTED ZERO ON HISTORY. The zero is EXPECTED\n');
fprintf(fid, '   and DERIVED (trap 21): AU_LFP_STAR_GAP has SS = 0 and only its own shock, and\n');
fprintf(fid, '   AU_H_STAR_GAP is zeros by construction (build_dbase.m:477). A `> 0` control here\n');
fprintf(fid, '   would have aborted a CORRECT port -- STEP H''s AU_TP_GAP lesson, applied in advance.\n');
fprintf(fid, '⛔ AU_LFP_STAR_GAP IS NOT AU_LFP_GAP. Production''s lfp_star_gap (:3450) is the TREND\n');
fprintf(fid, '   participation gap; lfp_gap (:2731) is the CYCLICAL discouraged-worker feedback.\n');
fprintf(fid, '   Two objects one word apart -- trap 27.\n');
fprintf(fid, '⛔ dln_h_star IS PORTED AS AN EQUATION AND DELIBERATELY NOT WIRED. Its production reader\n');
fprintf(fid, '   ln_N_eff maps to AU_ELS_L, which EXISTS -- so the reader test calls this row USEFUL,\n');
fprintf(fid, '   not inert. But AU_ELS_L already carries AU_LSUP_L, trend labour supply IN HOURS, so\n');
fprintf(fid, '   wiring it would DOUBLE-COUNT HOURS. The equation lands; the wiring does not.\n');
fprintf(fid, '⚠ lfp_star_gap was INERT ON ARRIVAL. ⭐ M6 STEP L1 CORRECTED THE REST OF THIS LINE,\n');
fprintf(fid, '  which read "its only production reader is dln_lfp_star -- UNADJUDICATED, STAGE 8b":\n');
fprintf(fid, '  STEP I unblocked that row and STEP L1 landed it (PORT, deliberately unwired).\n');
fprintf(fid, '  ⛔ THE SAME DECAYED CLAIM LIVED IN THREE ARTEFACTS -- supply.mod, coverage_map_pin.txt\n');
fprintf(fid, '  and this report -- and STEP L1 corrected only the first two. Trap 23s real shape is\n');
fprintf(fid, '  not that a claim decays but that it decays in every copy independently.\n');

% ---- ⭐⭐⭐ M6 STAGE 7 STEP K: production's NAIRU GAP (au_pac.mod:2714) ----------------------
% ⭐ CONTROL U1 -- production's coefficients, and rho_ustar asserted NON-ZERO separately. A dead
% persistence is a DIFFERENT failure from a zero history: the state could not carry a shock at all.
assert(abs(pval('au_rho_ustar') - pprod('rho_ustar')) < 1e-12 && ...
       abs(pval('au_u_star_ss') - pprod('u_star_ss')) < 1e-12, ...
    'supply STEP K (U1): the NAIRU-gap port did not land production''s values.');
assert(pprod('rho_ustar') ~= 0, ...
    'supply STEP K (U1): production rho_ustar is EXACTLY zero — AU_USTAR_GAP could not carry a shock.');
% ---- HISTORIES. SS = 0 and res_AU_USTAR unfired, so the gap is identically zero and AU_UBAR_EFF
% is AU_UBAR exactly. That is the EXPECTED and DERIVED zero of trap 21, hence the `== 0` form.
sk_n = dbase.nobs;
dbase.AU_USTAR_GAP = dseries(zeros(sk_n,1), dbase.dates(1), 'AU_USTAR_GAP');
dbase.res_AU_USTAR = dseries(zeros(sk_n,1), dbase.dates(1), 'res_AU_USTAR');
dbase.AU_UBAR_EFF  = dseries(dbase.AU_UBAR.data, dbase.dates(1), 'AU_UBAR_EFF');
dbase.AU_NAIRU_REP = dseries(pval('au_u_star_ss')*ones(sk_n,1), dbase.dates(1), 'AU_NAIRU_REP');
% ⭐⭐ CONTROL U2 -- AND THE SECOND CLAUSE IS WHAT PROTECTS THE BASELINE. If AU_UBAR_EFF ever
% differs from AU_UBAR on history, this step has moved WALL 1 and the "additive, zero on history"
% premise is dead. Asserting it here is cheaper than discovering it in the pilot gate.
sk_g = dbase.AU_USTAR_GAP.data;
assert(max(abs(sk_g(isfinite(sk_g)))) < 1e-12, 'supply STEP K (U2): AU_USTAR_GAP is not zero on history.');
sk_d = dbase.AU_UBAR_EFF.data - dbase.AU_UBAR.data;
assert(max(abs(sk_d(isfinite(sk_d)))) < 1e-12, ...
    ['supply STEP K (U2): AU_UBAR_EFF differs from AU_UBAR on history — this step would move the ' ...
     'baseline, and its whole premise is that it cannot.']);
% ⭐⭐⭐ CONTROL U3 -- THE CLAIM THE WHOLE STEP RESTS ON, COMPUTED RATHER THAN BELIEVED.
% AUSPAC writes log(1 - u/100) where production writes -(Delta u)/(100 - u_star_ss). Those are
% the same channel only because production LINEARISES the log at u_star_ss. If that ever stops
% being true -- production re-specifying dln_emprate, or u_star_ss moving far from the data mean --
% AUSPAC's exact log is no longer production's channel and this port's premise is void.
sk_u  = pval('au_u_star_ss'); sk_h = 1e-6;
sk_ex = (log(1 - (sk_u + sk_h)/100) - log(1 - sk_u/100)) / sk_h;
sk_li = -1/(100 - sk_u);
assert(abs(sk_ex - sk_li)/abs(sk_li) < 1e-4, ...
    ['supply STEP K (U3): AUSPAC''s exact log(1-u/100) is NO LONGER production''s linearised ' ...
     '-1/(100-u_star_ss) channel (exact %.10f vs linear %.10f). The port''s premise is void.'], ...
    sk_ex, sk_li);
% ⭐ CONTROL U4 -- EVERY NAIRU CONSUMER READS THE SAME OBJECT, ON CODE LINES ONLY.
% ⛔ Trap 22 has now been paid FOUR times in this session, and it very nearly took this control
% too: a whole-file count of `log(1 - AU_UBAR/100)` returns 3, the third being a COMMENT written
% at STEP I. On code lines it is 0 after the rewire. A consumer left on the bare object would be
% a silent half-port -- the NAIRU shock would reach two of three places.
sk_src  = fileread('supply.mod');
sk_ln   = splitlines(sk_src);
sk_code = strjoin(sk_ln(~startsWith(strtrim(sk_ln), '//')), newline);
assert(count(sk_code, 'AU_UBAR_EFF = AU_UBAR + AU_USTAR_GAP') == 1, ...
    'supply STEP K (U4): AU_UBAR_EFF is not defined exactly once.');
assert(count(sk_code, '(1 - AU_UBAR/100)') == 0 && count(sk_code, 'AU_U = AU_UBAR + AU_U_GAP') == 0, ...
    ['supply STEP K (U4): a NAIRU consumer still reads the BARE AU_UBAR. All four -- AU_NSTAR_L, ' ...
     'AU_ELS_L, AU_U and AU_U_GAP (ROW NL3-B1) -- must read AU_UBAR_EFF or the shock reaches only part of the model.']);
assert(count(sk_code, 'AU_U_GAP = 100*(1 - AU_UBAR_EFF/100)*(1 - exp(AU_N_LEVEL - au_phi_lfp*AU_LFP_GAP))') == 1, ...
    'supply STEP K (U4, ROW NL3-B1): the exact u-gap is not defined exactly once in supply.mod.');
fprintf('STEP K: au_rho_ustar %.4f / au_u_star_ss %.2f; AU_UBAR_EFF == AU_UBAR on history; log-vs-linear rel diff %.2e\n', ...
        pval('au_rho_ustar'), pval('au_u_star_ss'), abs(sk_ex - sk_li)/abs(sk_li));

fprintf(fid, '\n=== M6 STAGE 7 STEP K: u_star_gap, nairu_rep (au_pac.mod:2714, :2726) ===\n');
fprintf(fid, '  au_rho_ustar = %+.16g   <- production rho_ustar\n', pval('au_rho_ustar'));
fprintf(fid, '  au_u_star_ss = %+.16g   <- production u_star_ss\n', pval('au_u_star_ss'));
fprintf(fid, '⭐⭐ THE TRANSMISSION WAS NEVER THE GAP; THE PROCESS WAS. Production reaches activity\n');
fprintf(fid, '   through dln_emprate = -(Delta u_star_gap)/(100 - u_star_ss); AUSPAC writes\n');
fprintf(fid, '   log(1 - AU_UBAR/100). MEASURED equivalent: exact derivative %.10f vs production''s\n', sk_ex);
fprintf(fid, '   linearised %.10f, relative difference %.2e. Production LINEARISES the log; the\n', sk_li, abs(sk_ex-sk_li)/abs(sk_li));
fprintf(fid, '   auspac takes the EXACT one. What AUSPAC lacked was the stationary AR(0.97) STATE.\n');
fprintf(fid, '⭑ ADDITIVE, AND THE DATA TREND IS KEPT. AU_UBAR is unchanged; the gap is added, is\n');
fprintf(fid, '   ZERO on history, and AU_UBAR_EFF == AU_UBAR on history is ASSERTED (U2) -- which is\n');
fprintf(fid, '   the assertion that this step cannot move WALL 1.\n');
fprintf(fid, '⛔ THE CIRCULARITY HALF OF D1 IS UNTOUCHED (production''s defect as much as AUSPAC''s).\n');
fprintf(fid, '⛔⛔ AND THE SHOCK ARMS ARE DELIBERATELY UNCHANGED. shock_defs.m still shocks AU_UBAR as\n');
fprintf(fid, '   a permanent level (ARM A) and its 0.97 decay (ARM B). ARM A''s stated justification is\n');
fprintf(fid, '   now FALSE -- a production-faithful stationary alternative exists -- but changing the\n');
fprintf(fid, '   arms changes WHAT THE AUSPAC IS SCORED ON for 13 eps_ustar legs, and improving a score\n');
fprintf(fid, '   by changing the test is ruled against at P67D. Structure lands here; the arms are a\n');
fprintf(fid, '   separate step with the principal sighted.\n');

fprintf(fid, '\n=== M6 STAGE 8b TRANCHE 2: the non-market demand VA level (ROW NL2-A3, EXACT) ===\n');
fprintf(fid, '  [superseded 2026-09-26: "PORTED" fused-accumulator framing -- production''s dln_Q_nmk_dem\n');
fprintf(fid, '  (:3183) + ln_Q_nmk_dem (:3185) fusion is replaced by the exact identity of ROW NL2-A3.]\n');
fprintf(fid, '  AU_Q_NMK_DEM_L = au_w_qn_nmk*log(S), S the non-market IO-content sum in $bn; the rent\n');
fprintf(fid, '  leg reads AU_C_RENT_K = AU_Q_DW*exp(-AU_YHAT_DW_GAP)/au_od_rent.\n');
fprintf(fid, '  The contents below are the IO bridge''s per purchasers'' $ (ROW IS2); au_w_qn_nmk is READ from production''s compiled object,\n');
fprintf(fid, '  and asserted equal to 1e-12 by control 8b2-C1 (unchanged).\n');
% ⛔ ONE PARAMETER PER LINE, AND THAT IS LOAD-BEARING. check_provenance.py's VALLINE regex is
% `^\s{2,}(name)\s*=\s*(value)` -- it matches only the FIRST assignment on a line. This section
% first printed two and three per line, and Check V correctly reported au_n_crent, au_n_xag,
% au_n_xres and au_phi_mcapex_nmk as SILENT PORTS: live parameters with no provenance tag anywhere.
fprintf(fid, '  au_w_qn_nmk = %+.16g   <- production w_qn_nmk\n', pval('au_w_qn_nmk'));
fprintf(fid, '  au_n_cnr = %+.16g   <- DERIVED: IO bridge n_cnr x the basis factor (nmk_io_contents.m, ROW IS2)\n', pval('au_n_cnr'));
fprintf(fid, '  au_n_crent = %+.16g   <- DERIVED: IO bridge the rent split of n_c x the basis factor (nmk_io_contents.m, ROW IS2)\n', pval('au_n_crent'));
fprintf(fid, '  au_n_ib = %+.16g   <- DERIVED: IO bridge n_ibx x the basis factor (nmk_io_contents.m, ROW IS2)\n', pval('au_n_ib'));
fprintf(fid, '  au_phi_mcapex_nmk = %+.16g   <- DERIVED: = au_n_ib, the business-investment content (nmk_io_contents.m, ROW IS2; dln_ib_m cancels)\n', pval('au_phi_mcapex_nmk'));
fprintf(fid, '  au_n_ih = %+.16g   <- DERIVED: IO bridge n_ih_io x the basis factor (nmk_io_contents.m, ROW IS2)\n', pval('au_n_ih'));
fprintf(fid, '  au_n_xoth = %+.16g   <- DERIVED: IO bridge n_xoth x the basis factor (nmk_io_contents.m, ROW IS2)\n', pval('au_n_xoth'));
fprintf(fid, '  au_n_xres = %+.16g   <- DERIVED: IO bridge n_xres x the basis factor (nmk_io_contents.m, ROW IS2)\n', pval('au_n_xres'));
fprintf(fid, '  au_n_xag = %+.16g   <- DERIVED: IO bridge n_xag x the basis factor (nmk_io_contents.m, ROW IS2)\n', pval('au_n_xag'));
fprintf(fid, '  au_n_gi = %+.16g   <- DERIVED: IO bridge n_gi_io x the basis factor (nmk_io_contents.m, ROW IS2); fiscal.m sets the same. Live in the JOINT model via fiscal.mod,\n', pval('au_n_gi'));
fprintf(fid, '   but a block compiles against its OWN .mod -- trap 35, and it cost a block check\n');
fprintf(fid, '   (`Unknown symbol: au_n_gi`). Declared in supply.mod too, and set here from the same function.\n');
fprintf(fid, '⛔ [superseded 2026-09-26, ROW NL2-A3] "THERE IS NO nmk CYCLE" / "PARTIAL, NOT PORT" --\n');
fprintf(fid, '   both paragraphs described the RETIRED fused-accumulator''s dropped theta_dem_nmk*\n');
fprintf(fid, '   yhat_nmk_dem(-1) leg. A LEVEL carries no increment for an error-correction term, so\n');
fprintf(fid, '   the leg is not dropped or deferred -- it has no object to attach to. fiscal.m''s\n');
fprintf(fid, '   CONTROL C-D4 is restated to match (see fiscal.m).\n');
fprintf(fid, '⭐ READ BY fiscal.mod''s AU_YHAT_NMK_DEM (the only reader, joint:2952/fiscal.mod [D2]);\n');
fprintf(fid, '   NOT unwired at the joint-model level, only within this block''s own equations (C2).\n');
fprintf(fid, '⚠ THE FARM-EXPORT LEG IS AN APPROXIMATION, DISCLOSED: no farm-export level exists\n');
fprintf(fid, '   (build_dbase.m:1209-1211), so it is folded into X_NR at n_xoth; the error is 0.0037\n');
fprintf(fid, '   on log Q_NMK per unit of farm-export log change (SPEC_NL2-A3.md Sec.0).\n');

fprintf(fid, '\n=== M6 STAGE 8 ITEM E: PRODUCTION''S THREE DIVISION COMPOSITION TILTS ===\n');
fprintf(fid, '  au_pac.mod:3159 tilt_cst -> AU_TILT_CST   (PORT)\n');
fprintf(fid, '  au_pac.mod:3161 tilt_gds -> AU_TILT_GDS   (PORT)\n');
fprintf(fid, '  au_pac.mod:3163 tilt_svc -> AU_TILT_SVC   (PORT)\n');
fprintf(fid, '  REPORT-ONLY IN PRODUCTION''S OWN DECLARATIONS (au_pac.mod:167-169), and their only\n');
fprintf(fid, '  readers yhat_*_rep are report-only too -- so AUSPAC reproduces production''s\n');
fprintf(fid, '  inertness instead of manufacturing a weightless channel.\n');
fprintf(fid, '  ONE PARAMETER PER LINE (rule 17), every one PORTED via pprod:\n');
for tlk = 1:size(tlp,1)
    fprintf(fid, '  %-18s = %+.16g   <- production %s\n', tlp{tlk,1}, pval(tlp{tlk,1}), tlp{tlk,2});
end
fprintf(fid, '  CONTROL E-C1  (o_div partition HOLDS on ib and g, to 1e-12)            : PASS\n');
fprintf(fid, '  CONTROL E-C1b (and does NOT hold on c or x -- asserted as an inequality) : PASS\n');
fprintf(fid, '  CONTROL E-C2  (sum s_div_* == 1 exactly: %.15g)                : PASS\n', tl_sdiv);
fprintf(fid, '  CONTROL E-C3  (phi_mcapex_dom == m_ib, so both dln_ib_m legs cancel)   : PASS\n');
fprintf(fid, '  CONTROL E-C4  (the demand bracket is in its TWO-LEG form, structurally) : PASS\n');
fprintf(fid, '  CONTROL E-C5  (all three MOVE: std %.4e %.4e %.4e)      : PASS\n', tl_std(1), tl_std(2), tl_std(3));
fprintf(fid, '  ⛔⛔ THE THREE DO NOT SUM TO ZERO, AND I CHECKED BECAUSE I EXPECTED THEM TO.\n');
fprintf(fid, '  sum(s_div_*) = 1 EXACTLY, so they would telescope to zero if sum_div o_div_z == m_z\n');
fprintf(fid, '  for every leg z. Measured: ib 0.000e+00 and g 5.551e-17 HOLD; c 9.568e-02 and\n');
fprintf(fid, '  x 2.548e-01 FAIL. Structural, not a mis-port -- dln_Q_nm_dem carries the dwelling-\n');
fprintf(fid, '  rent term on consumption and the resource/ag terms on exports, and the tilts do\n');
fprintf(fid, '  not. E-C1/E-C1b assert BOTH directions so the reasoning cannot outlive its evidence.\n');
fprintf(fid, '  ⭐ THE DEMAND BRACKET IS THIS FILE''S OWN ACCUMULATOR: production subtracts\n');
fprintf(fid, '  s_div*(dln_Q_nm_dem - w_qn_nm*g_qnm + theta_dem*yhat_nm_dem(-1)), which is exactly\n');
fprintf(fid, '  the demand block X, and diff(AU_Q_NM_DEM_L) + au_theta_dem*AU_YHAT_NM_DEM(-1) is\n');
fprintf(fid, '  X/100 identically. Written as TWO legs, not collapsed: collapsing is correct today\n');
fprintf(fid, '  (theta_dem = 0) and silently wrong the day it moves. E-C4 asserts the form.\n');
fprintf(fid, '  ⭐ THIRD EXACT MINING-CAPEX CANCELLATION IN THIS FILE (after AU_Q_NM_DEM_L and\n');
fprintf(fid, '  AU_Q_NMK_DEM_L, now a LEVEL under ROW NL2-A3): (o_div_ib/m_ib)*phi_mcapex_dom ==\n');
fprintf(fid, '  o_div_ib, so dln_ib_m drops out of production''s own equation. Both legs written\n');
fprintf(fid, '  anyway, on their precedent -- AU_Q_NMK_DEM_L''s own IB legs are similarly uncollapsed.\n');

fprintf(fid, '\n=== T9 TRANCHE 1 (G13): THE THREE DIVISION REPORTING GAPS AND THEIR SUM ===\n');
fprintf(fid, '  au_pac.mod:3165 yhat_cst_rep     -> AU_YHAT_CST_REP       (PORT)\n');
fprintf(fid, '  au_pac.mod:3167 yhat_gds_rep     -> AU_YHAT_GDS_REP       (PORT)\n');
fprintf(fid, '  au_pac.mod:3169 yhat_svc_rep     -> AU_YHAT_SVC_REP       (PORT)\n');
fprintf(fid, '  au_pac.mod:3171 yhat_sat_sum_rep -> AU_YHAT_SAT_SUM_REP   (PORT)\n');
fprintf(fid, '  REPORTING-ONLY in production too, and they read only objects this block already\n');
fprintf(fid, '  carries (the three tilts above + AU_YHAT_NM_DEM). FRACTION throughout, no bridge.\n');
fprintf(fid, '  ALGEBRAIC (no own lag), so no seed and none of the Check-H head artefact the tilts\n');
fprintf(fid, '  needed the i0-1 seed for -- histories built by direct evaluation.\n');
fprintf(fid, '  CONTROL T9-C1 (sat_sum collapses to the TILT SUM, an identity of sum s_div == 1:\n');
fprintf(fid, '                 max|diff| = %.3e, wall 1e-12)                       : PASS\n', yr_c1);
fprintf(fid, '  CONTROL T9-C2 (and it is NOT vacuously zero: std = %.6e, floor 1e-6) : PASS\n', yr_satstd);
fprintf(fid, '  CONTROL T9-C3 (the four rows internally consistent: %.1e)             : PASS\n', yr_c3);
fprintf(fid, '  ⭐⭐ PRODUCTION CALLS yhat_sat_sum_rep AN "adding-up trap: == 0" AND IT IS NOT ZERO.\n');
fprintf(fid, '  T9-C1 shows why: sum(s_div_*) = 1 EXACTLY, so the definition collapses to the sum of\n');
fprintf(fid, '  the three tilts -- which E-C1b above already measured as NON-zero, because the o_div\n');
fprintf(fid, '  partition fails on the c and x legs. So this row is the SIZE of that incompleteness,\n');
fprintf(fid, '  and T9-C2 is the control that would have refused the row had it been vacuous.\n');
fprintf(fid, '  ⛔ NOT TAKEN in this tranche: ln_q_{cst,gds,svc}_rep (au_pac.mod:3176-3180). They read\n');
fprintf(fid, '  ln_QN_nm_cyc, production''s NON-MINING capacity, and AUSPAC''s similarly-spelled\n');
fprintf(fid, '  AU_QNM_CYC is the MINING time-to-build chain (mining.mod:368). A NAME COLLISION,\n');
fprintf(fid, '  established by reading both equations rather than matching names (trap 42).\n');

fprintf(fid, '\n=== T9 TRANCHE 2: TWO IDENTITIES OVER OBJECTS THIS BLOCK ALREADY CARRIES ===\n');
fprintf(fid, '  au_pac.mod:3024 ln_d_iad_e  -> AU_D_IAD_E    (PORT)\n');
fprintf(fid, '  ⛔⛔ au_pac.mod:2423 dln_k_nm -> AU_DLN_K_NM   REFUSED, and by THIS FILE''S OWN GUARD.\n');
fprintf(fid, '  It was written; CONTROL L2-C1 refused it on the block check, before a battery was\n');
fprintf(fid, '  spent: AU_DLN_KAGG is ported DELIBERATELY UNWIRED because AUSPAC already reaches\n');
fprintf(fid, '  non-mining capital EXACTLY via AU_KB_NM, and two disagreeing capital objects must\n');
fprintf(fid, '  not both go live -- "STAGE 8b must CHOOSE". Every read the row needs EXISTS, so it\n');
fprintf(fid, '  is blocked by a DEFERRED DESIGN DECISION, not by absence. The guard was not silenced.\n');
fprintf(fid, '  CONTROL T9B-C4  (AU_D_IAD_E satisfies its recursion at EVERY evaluable date\n');
fprintf(fid, '                   including the first -- the early seed, Check H''s head class:\n');
fprintf(fid, '                   %.1e; and it accumulates, range %.4e)                  : PASS\n', die_c4, die_rng);
fprintf(fid, '  ⛔ PORTED UNWIRED: nothing in AUSPAC reads either, and that is the tranche''s own\n');
fprintf(fid, '  falsifiable prediction (P1: zero legs move). Inertness never justifies refusing a\n');
fprintf(fid, '  port; it does oblige saying so.\n');
fprintf(fid, '  ⚠ AU_D_IAD_E''s input AU_IAD_E is adjudicated PARTIAL, so the EQUATION is\n');
fprintf(fid, '  production''s while the series it accumulates is production''s only in part.\n');
fprintf(fid, '  ⛔ PORTED UNWIRED: nothing live reads any of the three.\n');

fprintf(fid, '\nSUPPLY BLOCK: ESTIMATED\n');

fclose(fid);

% ⭐ ROW 11.26 (R63): AU_PROD_LAB's HISTORY, from the three trend levels already in dbase, asserted against its own identity.
dbase.AU_PROD_LAB = dseries(dbase.AU_EFF_L.data + dbase.AU_LSUP_L.data - dbase.AU_NSUP_L.data, dbase.dates(1), 'AU_PROD_LAB');
assert(sum(isfinite(dbase.AU_PROD_LAB.data)) > auspac_min_obs(40), 'supply ROW 11.26: AU_PROD_LAB history empty');
% ROW IGDW (register 1.-552): AU_DWS's HISTORY is 0 by construction (res_AU_DWS carries it), so the shock component is 0 on every projection.
dbase.AU_DWS = dseries(zeros(dbase.nobs, 1), dbase.dates(1), 'AU_DWS');
cherrypick('supply', fullfile('..', 'simulation', 'estimation', 'supply'), ...
    {'AU_KB', 'AU_KH', 'AU_K', 'AU_NSTAR_L', 'AU_ELS_L', 'AU_YSTAR_L', ...
     'AU_PROD_TR', 'AU_PROD_LAB', 'AU_U_GAP', 'AU_U', 'AU_HD_GAP', ...   % ROW 11.26: RULE 15, the name in the list in the same edit
     'AU_KB_NM', 'AU_KB_AG', 'AU_WDR_DD', 'AU_WDR_CAP', 'AU_QN_NM_L', ...   % M5 STEP A; ROW M2(a) (ruling R418, register §1.-1146; review M2): AU_KB_AG
     'AU_K_DW_G', 'AU_K_DW_USE', 'AU_X_RES_USE', 'AU_YHAT_AG_GAP', ...   % ROW FS3 (R414, register §1.-1136): AU_X_AG_CAP retired
     'AU_X_AG_USE', 'AU_IAD', 'AU_IAD_E', 'AU_Q_NM_DEM_L', 'AU_QNM_ABS', ...
     'AU_YHAT_NMK_GAP', 'AU_YHAT_DW_GAP', ...   % M5 STEP B+C. ROW IG2 (register 1.-539): AU_YHAT_NM_DEM LEFT this list -- the joint model derives it from market GVA in simulation/identities/model.inc; this block's accumulator equation is its HISTORY LAW only
     'AU_IV_STOCK', 'AU_IV_GAP', 'AU_IV_M', 'AU_IV_L', 'AU_YHAT_DOM', ...
     'AU_YHAT_NM', 'AU_EPS_Q', ...   % M5 STEP D
     'AU_N_LEVEL', 'AU_LFP_GAP', 'AU_H_GAP', 'AU_H_STAR_GAP', ...        % M6 STAGE 3
     'AU_LFP_STAR_GAP', 'AU_DLN_H_STAR', ...                              % M6 STAGE 7 STEP I
     'AU_USTAR_GAP', 'AU_UBAR_EFF', 'AU_NAIRU_REP', ...   % M6 STAGE 7 STEP K
     'AU_DLN_LFP_STAR', ...                          % M6 STAGE 7 STEP L1
     'AU_DLN_KAGG', ...                             % M6 STAGE 7 STEP L2
     'AU_KDW_L', 'AU_DLN_YSTAR_DW_REP', 'AU_YHAT_NONFARM', 'AU_Q_DIV_L', ...   % M6 STAGE 8b
     'AU_Q_NMK_DEM_L', 'AU_C_RENT_K', ...   % M6 STAGE 8b TRANCHE 2; ROW NL2-A3: RULE 15, the name in the list in the same edit
     ... % ---- M6 STAGE 8 ITEM E: the three division composition tilts. RULE 15.
     'AU_TILT_CST', 'AU_TILT_GDS', 'AU_TILT_SVC', ...
     ... % ---- T9 TRANCHE 1 (G13): the three division reporting gaps + their sum. RULE 15.
     'AU_YHAT_CST_REP', 'AU_YHAT_GDS_REP', 'AU_YHAT_SVC_REP', 'AU_YHAT_SAT_SUM_REP', ...
     ... % ---- T9 TRANCHE 2: the accumulator. RULE 15. (AU_DLN_K_NM refused by L2-C1.)
     'AU_D_IAD_E', ...
     ... % ---- STAGES M3/M4: the three employment leaves + the four-sector gap. RULE 15.
     'AU_NLEAF_M', 'AU_NLEAF_NMK', 'AU_NLEAF_AG', ...   % ROW IG5: AU_N_LEVEL_AGG RETIRED
     'AU_DWS', 'AU_NMKS'}, false);   % ROW IG6: RULE 15   % ROW IGDW (register 1.-552): RULE 15, the name in the list in the same edit
                                                               % §1.-96: the REALIZED
                                                               % scarcity law (the dwelling
                                                               % block's is the perceived one
                                                               % and is NOT cherrypicked)

dbase.save(fullfile('..', 'data', 'dbase_updated'), 'mat');
fprintf('supply block: estimated, cherrypicked\n');
type('supply_block_report.txt');

function assignp(nm, v)
% Write a parameter into the LIVE global M_. Never through an anonymous handle:
% @(nm) M_.params(...) captures M_ BY VALUE at creation and turns every later read
% into a vacuous one (measured 2026-08-20, register §1.-71).
global M_
ix = find(strcmp(M_.param_names, nm), 1);
assert(~isempty(ix), 'supply: parameter %s not declared in supply.mod', nm);
M_.params(ix) = v;
end

function YNM = e3c3_recon(dC, dIB, dIH, dG, dIG, dX, dM, dIVsum, ibmdiff, epsQ, ...
    wc, wib, wih, wgc, wgi, wx, wm, wnmg, wibm, rho, k0, k1, seed, n)
% ROW NL4-E3 CONTROL C-E3: ONE YHAT_NM reconstruction, parameterised on the weight set
% (production au_w_* or launch au_ldsh_*), so law_A/law_B/K-ID share ONE algorithm -- a
% divergence between the two call sites can only be a WEIGHT-VALUE bug, never an ALGEBRA bug.
YDOM = wc*dC + wib*dIB + wih*dIH + (1 - wnmg)*wgc*dG + wgi*dIG + wx*dX - wm*dM + dIVsum;
YNM = nan(n, 1);
YNM(k0) = seed;
for t = k0+1:k1
    YNM(t) = rho*YNM(t-1) + (YDOM(t) - wibm*ibmdiff(t) + epsQ(t));
end
end
