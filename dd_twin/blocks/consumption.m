% dd-twin consumption block — FIDELITY-PORTED driver (register §1.-136, rule P48).
% Successor to the estimable-pilot driver: the companion laws and host speeds are
% now PORTED from production (READ from dynare/aux/model_object.json, never typed);
% the trend drift/AR and the target constant stay natively estimated (dd-form
% objects with no production counterpart). Native speed estimates are ARCHIVED in
% the block report before overwrite. Runs with CWD = dd_twin/blocks/.
% RNG seeded: sur/dyn_ols are deterministic but the seed is kept so the pilot's
% reproducibility contract is unchanged.

rng(20260820, 'twister');

% ---- ARCHIVE the native estimates BEFORE anything overwrites them -------------
% Read from the tracked twin model object (the compiled record of the native
% vintage); export_twin_model_object.m regenerates it only after the joint build.
%
% ⚠⚠⚠ THIS ARCHIVE SELF-ERASES, and P55 fixes the CONSEQUENCE rather than pretending
% otherwise (driver §5's queued one-liner; the class was found at P54). The seal cycle
% RE-EXPORTS aux/twin_model_object.json at the END of every cycle, so from the next run
% on, `native` holds the PORTED value, not the native one. It is inert TODAY only because
% this block's two archived values happen to equal their ported ones — check the report:
% ARCHIVED au_ecm_pac_consumption +0.2006 is byte-identical to PORTED +0.2006. The moment
% they diverge it becomes a false number in a tracked artefact.
% THE HAZARD IS CLOSED TWO WAYS BELOW, and neither invents a number:
%   (1) the section header now contains the word "comparator", which check_provenance.py's
%       HEADER_RULES classifies to NOTHING — Check V compares every TAGGED value line
%       against the live value, so a classified archive line carrying a superseded number
%       would be a hard FAIL, not a note;
%   (2) the values print WITHOUT "=", so they cannot be read as a value line at all.
% ⛔ WHAT IS *NOT* FIXED, and is recorded rather than hidden: this block has no
% pac.estimate.nls call any more (the host speeds are fully ported), so there is no native
% estimate to RE-DERIVE FROM DATA the way blocks/policy.m, blocks/prices.m and
% blocks/wages.m now do. Re-deriving it means restoring an NLS run purely to produce a
% comparator, which is a behaviour change and not this rule's scope. Sized: two numbers,
% both currently coincident with their ported values.
TJ = jsondecode(fileread(fullfile('..', 'aux', 'twin_model_object.json')));
tnat = @(nm) TJ.param(find(strcmp({TJ.param.name}, nm), 1)).value;
native = struct('au_ecm_pac_consumption', tnat('au_ecm_pac_consumption'), ...
                'au_hh_cor_pac_L1',       tnat('au_hh_cor_pac_L1'));

dbase = dseries(fullfile('..', 'data', 'dbase.mat'));
% The O-target block is written in LOGS (composite-target API constraint).
dbase.AU_HH_COR_tmp = log(dbase.AU_HH_COR);

% ---- PORT: production values READ from model_object.json (never typed) --------
PJ = jsondecode(fileread(fullfile('..', '..', 'dynare', 'aux', 'model_object.json')));
pprod = @(nm) PJ.param(find(strcmp({PJ.param.name}, nm), 1)).value;

port = struct();
% companion (belief-VAR) laws — au_pac.mod b_* block
port.lambda_q         = pprod('lambda_q');
port.sigma_q          = pprod('sigma_q');
port.a1_i             = pprod('a1_i');
port.a2_i             = pprod('a2_i');
port.alpha_i_belief   = pprod('alpha_i_belief');
port.beta_u_belief    = pprod('beta_u_belief');
port.lambda_pi_belief = pprod('lambda_pi_belief');
port.kappa_pi_belief  = pprod('kappa_pi_belief');
port.rho_u_gap        = pprod('rho_u_gap');
port.rho_tau_PAYG     = pprod('rho_tau_PAYG');
port.alpha_tau        = pprod('alpha_tau');
port.rho_yh_aux       = pprod('rho_yh_aux');
port.a_yh_y           = pprod('a_yh_y');
port.a_yh_u           = pprod('a_yh_u');
port.w_qn_c_sum       = pprod('w_qn_m') + pprod('w_qn_nm') + pprod('w_qn_nmk') + pprod('w_qn_dw');
% Okun map: okun_coeff*(w_okun_m+w_okun_nm+w_okun_nmk), *100 = the visible
% fraction->percent bridge (AU_U_GAP percent, AU_Y_GAP fraction).
port.au_okun_map      = pprod('okun_coeff') * (pprod('w_okun_m') + pprod('w_okun_nm') + pprod('w_okun_nmk')) * 100;
% host speeds + short-run leg (§1.-136: PORTED; b2_c asserted closed below)
port.au_ecm_pac_consumption = pprod('b0_c');
port.au_hh_cor_pac_L1       = pprod('b1_c');
port.b3_c                   = pprod('b3_c');
% P52: the income OBJECT — production's own-production share of G (au_pac.mod:1640),
% the w_nm_g in ln_QN_g's law (:2435); the level base is exp(AU_YSTAR_L) - w_nm_g*AU_G.
port.w_nm_g                 = pprod('w_nm_g');
port.phi_fo_w_qn_m          = pprod('phi_fo') * pprod('w_qn_m');   % P63: the mining slice of the income base
% P53: the host's wage-bill leg (au_pac.mod:2134) — production's labour-income
% transmission into consumption (its target legs are composition terms, its belief
% companion holds wt_H_real_gap as a pure sink: FINDINGS_P52.md §2).
port.alpha_c_wb             = pprod('alpha_c_wb');

% ---- P52: the income base on DATA (the identity, evaluated on the dbase) ---------
% AU_HH_YPOT = private domestic potential income, $bn. Both inputs are in dbase.mat at
% this chain position (AU_YSTAR_L is built at the data stage, blocks/supply re-asserts
% the CES on it). Needed by dyn_ols below AND by the baseline inversion's history.
dbase.AU_HH_YPOT = dseries(exp(dbase.AU_YSTAR_L.data).*(1 - port.phi_fo_w_qn_m*dbase.AU_QNM_CYC.data) - port.w_nm_g*dbase.AU_G.data, dbase.dates(1), 'AU_HH_YPOT');
assert(all(dbase.AU_HH_YPOT.data(isfinite(dbase.AU_HH_YPOT.data)) > 0), ...
    'P52: the private potential-income base must be positive everywhere it is defined.');

% ---- assertions: the port's premises, checked against the compiled model ------
assert(pprod('a2_i') == 0, ...
    'P48: a2_i ~= 0 — AU_I_GAP_LAG must become a target component; the omission premise died.');
assert(pprod('a_c_u') == 0, ...
    'P48: a_c_u ~= 0 — the target u leg must gain a direct piece.');
assert(pprod('b2_c') == 0, ...
    'P48: b2_c ~= 0 — the CLOSED NEGATIVE ruling has been superseded; stop and re-read the register.');
assert(pprod('rho_c_aux') == 0, ...
    'P48: rho_c_aux ~= 0 — the static-legs target shape is no longer equivalent to c_hat; stop.');
assert(abs(pprod('beta_pac') - 0.98) < 1e-12, ...
    'P48: production beta_pac moved off 0.98 — re-derive the twin discount before minting.');
assert(pprod('b_HtM') == 0 && pprod('b_HtM_tr') == 0 && pprod('b_HtM_pr') == 0, ...
    'P53: a production HtM host leg is nonzero — the host port is no longer complete with alpha_c_wb alone.');
% P53 K6: the netted wage-bill object must be mean-zero on the twin's own data.
wb_raw = diff(log(dbase.AU_HH_DIR.data)); wb_net = wb_raw - diff(dbase.AU_YSTAR_L.data);
wb_ok  = isfinite(wb_net);
% the declared level object (its history is needed by the baseline inversion)
% P57 (R3): the level is RE-CENTRED to its launch-quarter value — a constant, no economics.
wb_lvl_raw = log(dbase.AU_HH_DIR.data) - dbase.AU_YSTAR_L.data;
wb_launch  = wb_lvl_raw(find(isfinite(wb_lvl_raw), 1, 'last'));
assert(isfinite(wb_launch), 'P57: no finite launch value for the wage-bill level');
dbase.AU_WB_L = dseries(wb_lvl_raw - wb_launch, dbase.dates(1), 'AU_WB_L');
assert(abs(dbase.AU_WB_L.data(find(isfinite(dbase.AU_WB_L.data),1,'last'))) < 1e-12, 'P57: AU_WB_L is not zero at launch after re-centring');
fprintf('P57 AU_WB_L re-centred: launch value %+.6f -> level at launch %+.3e\n', wb_launch, dbase.AU_WB_L.data(find(isfinite(dbase.AU_WB_L.data),1,'last')));
fprintf('P53 wage-bill object on dbase: mean raw %+.5f, mean NET of trend %+.5f (K6 wall 1e-3)\n', mean(wb_raw(isfinite(wb_raw))), mean(wb_net(wb_ok)));
assert(abs(mean(wb_net(wb_ok))) < 1e-3, 'P53 K6: the netted wage-bill object is not mean-zero on the dbase.');
assert(pprod('a_c_y') == 1 && pprod('chi_inc_norm') == 1, ...
    'P52: production a_c_y/chi_inc_norm moved off 1 — the unit-elastic level base is no longer its log-linearisation; re-derive.');
% b_i_gap slack leg: production writes -beta_u_belief*(100*b_u_gap), b_u_gap in
% FRACTION. Twin AU_U_GAP is PERCENT, so the mapped leg -beta_u_belief*AU_U_GAP is
% algebraically identical: beta_u_belief*(100*u_frac) == beta_u_belief*u_pct.

% direct target legs (production c_hat) — equation space
% a_c_i/a_c_pi are DISPLAY SPACE in au_pac.mod (x100; /100 in the equation):
direct_i  = pprod('a_c_i')  / 100;
direct_pi = pprod('a_c_pi') / 100;
% the BELIEF c_hat income combo weight: a_c_y*((1-phi_fo)*w_qn_m + w_qn_nm +
% w_qn_nmk + w_qn_dw)  [aux_consumption.mod var_c — the h-relevant object; the
% LIVE :2140 leg reads de-drifted POTENTIAL levels the twin does not carry, whose
% permanent-income content lives in the dd trend AU_HH_OCOR_L — disclosed]
direct_y   = pprod('a_c_y') * ((1 - pprod('phi_fo'))*pprod('w_qn_m') + pprod('w_qn_nm') + pprod('w_qn_nmk') + pprod('w_qn_dw'));
direct_tau = pprod('a_c_PAYG');
a_c_yh     = pprod('a_c_yh');

% ---- companion-state series the dbase does not carry ---------------------------
ygap = dbase.AU_Y_GAP.data; ugap = dbase.AU_U_GAP.data;
yh   = nan(size(ygap)); okg = find(isfinite(ygap) & isfinite(ugap)); yh(okg(1)) = 0;
for t = okg(1)+1:okg(end)
    yh(t) = port.rho_yh_aux*yh(t-1) + port.a_yh_y*port.w_qn_c_sum*ygap(t-1) + port.a_yh_u*(ugap(t-1)/100);
end
dbase.AU_YH_RATIO     = dseries(yh, dbase.dates(1), 'AU_YH_RATIO');
dbase.res_AU_YH_RATIO = dseries(zeros(size(yh)), dbase.dates(1), 'res_AU_YH_RATIO');
% tau gap: unobserved directly — built recursively from production's LIVE law
% (au_pac.mod:3348, rho_tau_PAYG + alpha_tau*yhat_au(-1)) on the twin's Y-gap
% data, zero innovations — the same construction as AU_YH_RATIO above. This
% gives the state an honest history (WALL 6's contribution metric is
% |w*h|*std(state); a zero series would sit in Check J's 'state never moves'
% blind spot) and res_c_taupayg = 0 fits the live law exactly by construction.
taug = nan(size(ygap)); taug(okg(1)) = 0;
for t = okg(1)+1:okg(end)
    taug(t) = pprod('rho_tau_PAYG')*taug(t-1) + pprod('alpha_tau')*ygap(t-1);
end
dbase.AU_TAU_PAYG_GAP = dseries(taug, dbase.dates(1), 'AU_TAU_PAYG_GAP');
dbase.res_c_taupayg   = dseries(zeros(size(yh)), dbase.dates(1), 'res_c_taupayg');
% rate-belief second state
igl = [nan; dbase.AU_I_GAP.data(1:end-1)];
dbase.AU_I_GAP_LAG    = dseries(igl, dbase.dates(1), 'AU_I_GAP_LAG');

rangeOLS    = dates('1995Q1'):dates('2026Q1');
rangeExtVar = dates('1995Q1'):dates('2026Q1');

if isfolder(sprintf('%s/+consumption', pwd())), rmdir('+consumption', 's'); end
if isfolder(sprintf('%s/consumption', pwd())), rmdir('consumption', 's'); end

dynare('consumption', 'nopreprocessoroutput', 'notime')
% P57 (R3): the re-centring constant, set once the block is compiled (a parameter must exist before set_param_value).
set_param_value('au_wb_l_launch', wb_launch);
for fn = fieldnames(port)', set_param_value(fn{1}, port.(fn{1})); end

% Target: constant estimated, income elasticity imposed at 1 (in the .mod).
dbase = dyn_ols(dbase, {'AU_HH_OCOR_TARGET', 'AU_HH_OCOR_L'}, {'AU_HH_OCOR_TARGET'}, {}, {{'au_consumption_tar_const'}}, rangeOLS);

% Trend drift/persistence: the ONLY companion equation still estimated — the
% I(1) trend is a dd-form object with no production counterpart. The gap-state
% SUR of the pilot is GONE: those laws are PORTED (§1.-136).
sur(dbase, {'au_hh_ocor_drift', 'au_hh_ocor_ar_L1'}, ...
    {'AU_HH_OCOR_L'}, 'AU_HH_OCOR_L', true, rangeExtVar);

% ---- pv-anchor weights from the PORTED companion (rule P48 E4) -----------------
% Reduced form F = A0 \ A1 over x = [YH, Y, U, I, ILAG, PI, TAU] (contemporaneous
% legs in A0: Okun in the U row, slack in the I row). wpv' = (1-beta) e_yh'
% inv(I - beta F) is the discounted forecast weight of the yh channel.
betaC = pval('au_beta_discount_consumption');
n  = 7; iYH=1; iY=2; iU=3; iI=4; iIL=5; iPI=6; iTAU=7;
A0 = eye(n); A1 = zeros(n);
A1(iYH,[iYH iY iU])   = [port.rho_yh_aux, port.a_yh_y*port.w_qn_c_sum, port.a_yh_u/100];
A1(iY, [iY iI iPI])   = [port.lambda_q, -port.sigma_q, port.sigma_q];
A0(iU, iY)            = -port.au_okun_map;          % contemporaneous Okun
A1(iU, iU)            = port.rho_u_gap;
A0(iI, iU)            = port.beta_u_belief;          % contemporaneous slack
A1(iI, [iI iIL iPI])  = [port.a1_i, port.a2_i, port.alpha_i_belief];
A1(iIL, iI)           = 1;
A1(iPI, [iY iPI])     = [port.kappa_pi_belief, port.lambda_pi_belief];
A1(iTAU, iTAU)        = port.rho_tau_PAYG;
F   = A0 \ A1;
wpv = (1 - betaC) * ((zeros(1,n) + (1:n == iYH)) / (eye(n) - betaC*F));
assert(abs(wpv(iTAU)) < 1e-14, 'P48: the yh pv chain reached TAU — no such path exists in F; the map is wrong.');
assert(abs(wpv(iIL)) < 1e-14 || port.a2_i ~= 0, 'P48: pv weight on ILAG with a2_i = 0 — the map is wrong.');

% combined target-leg weights: direct production c_hat leg + a_c_yh * pv share
% ---- LIVE target weights: EXACTLY what the shared parameters held before this step, so the
% joint model is bit-unchanged and the experiment is single-variable on the belief side.
set_param_value('au_c_tw_i_live',   direct_i   + a_c_yh*wpv(iI));
set_param_value('au_c_tw_pi_live',  direct_pi  + a_c_yh*wpv(iPI));
set_param_value('au_c_tw_yh_live',               a_c_yh*wpv(iYH));
set_param_value('au_c_tw_u_live',                a_c_yh*wpv(iU));

% ---- ⭑⭑⭑ BELIEF target weights: production's COMPANION var_c, PORTED, no pv chain.
% The companion has NO pv collapse -- that is the LIVE form's construction -- so the belief
% weights are the DIRECT legs alone. a_c_i/a_c_pi are DISPLAY SPACE in au_pac.mod (x100), and
% direct_i/direct_pi already carry the /100, which is why they equal the companion's own
% -0.011455847255369929 / +0.011455847255369929 (aux_consumption.mod:96-97) exactly.
set_param_value('au_c_tw_i',   direct_i);
set_param_value('au_c_tw_pi',  direct_pi);
set_param_value('au_c_tw_yh',  a_c_yh);            % 1.0, NOT a_c_yh*wpv(iYH) = 0.0862
set_param_value('au_c_tw_tau', direct_tau);
% Self-asserting: the belief legs must equal production's COMPANION values, not its live ones.
assert(abs(pval('au_c_tw_yh') - 1.0) < 1e-12, ...
    'M2/c: the belief yh weight must be the companion a_c_yh = 1.0, not the live/PV 0.0862');
assert(abs(pval('au_c_tw_i')  - pprod('a_c_i')/100)  < 1e-15 && ...
       abs(pval('au_c_tw_pi') - pprod('a_c_pi')/100) < 1e-15, ...
    'M2/c: belief rate/inflation weights must be production display-space a_c_i,a_c_pi over 100');
% ⚠ a_c_y = 0 and a_c_u = 0 in the COMPANION, so those legs are GONE from the belief target.
% direct_y is retained ONLY to size the disclosure in the report below; it is not wired.
assert(pprod('a_c_u') == 0, 'M2/c: a_c_u came alive in the compiled model -- port it.');
% P49: the LIVE target's y leg — pv chain only (the belief a_c_y combo stays in
% the MINT target above; the live potential-level income leg is stage-5 work).
set_param_value('au_c_tw_y_live', a_c_yh*wpv(iY));
% ⛔ au_c_tw_y / au_c_tw_u are RETIRED with the belief legs they carried (companion
% a_c_y = a_c_u = 0). A declared-but-unread parameter is what Check N S3 exists to catch.

% ---- host speeds PORTED (natives archived above) — then mint -------------------
set_param_value('au_ecm_pac_consumption', port.au_ecm_pac_consumption);
set_param_value('au_hh_cor_pac_L1',       port.au_hh_cor_pac_L1);

dbase = equation.evaluate(dbase, {'AU_HH_TARGET'});
dbase.res_AU_HH_COR = dseries(nan(dbase.nobs, 1), dbase.dates(1), 'res_AU_HH_COR');
pac.initialize('pac_consumption');
pac.update.expectation('pac_consumption');

% pac.print CRASHES on a composite target in this Dynare vintage (see the pilot's
% note) — the .inc artefacts are on disk before the crash. Unchanged.
try
    pac.print('pac_consumption', 'AU_CONSUMPTION_PAC');
    pacprint_ok = true;
catch ME_print
    pacprint_ok = false;
    fprintf('NOTE pac.print failed on the composite target: %s\n', ME_print.message);
end

% ---- block report --------------------------------------------------------------
fid = fopen('consumption_block_report.txt', 'w');
fprintf(fid, 'dd-twin consumption block — FIDELITY-PORTED (register §1.-136, rule P48; income object P52)\n');
fprintf(fid, 'companion: esat_consumption (var_model, 8 members — production belief-VAR laws, state-mapped)\n\n');
fprintf(fid, 'estimated (the disclosed exception: dd-form objects with no production counterpart):\n');
for nm = {'au_consumption_tar_const','au_hh_ocor_drift','au_hh_ocor_ar_L1'}
    fprintf(fid, '  %-28s = %+.10f\n', nm{1}, pval(nm{1}));
end
fprintf(fid, '\nARCHIVED NATIVE — comparator only, and ⚠⚠⚠ IT SELF-ERASES (rule P55; the class\n');
fprintf(fid, 'was found at P54). These are read from aux/twin_model_object.json, which the seal\n');
fprintf(fid, 'cycle RE-EXPORTS at the end of every cycle — so from the next run on this "archive"\n');
fprintf(fid, 'is the PORTED value. It is inert today ONLY because the two coincide. Printed\n');
fprintf(fid, 'without "=" and under a header that classifies to nothing, so no provenance claim\n');
fprintf(fid, 'is ever read off a superseded number. ⛔ It is NOT re-derived from data the way\n');
fprintf(fid, 'policy/prices/wages now are: this block has no pac.estimate.nls call left, and\n');
fprintf(fid, 'restoring one purely to produce a comparator is a behaviour change, recorded and\n');
fprintf(fid, 'not taken here.\n');
fprintf(fid, '  au_ecm_pac_consumption   archived %+.10f\n', native.au_ecm_pac_consumption);
fprintf(fid, '  au_hh_cor_pac_L1         archived %+.10f\n', native.au_hh_cor_pac_L1);
fprintf(fid, '\nPORTED (READ from dynare/aux/model_object.json — companion laws, host speeds):\n');
for fn = fieldnames(port)'
    fprintf(fid, '  %-28s = %+.16f\n', fn{1}, pval(fn{1}));
end
fprintf(fid, '\nimposed (coefficient policy: targets imposed, disclosed):\n');
for nm = {'au_hh_ypot','au_beta_discount_consumption'}
    fprintf(fid, '  %-28s = %+.16f\n', nm{1}, pval(nm{1}));
end
fprintf(fid, '\ncombined target-leg weights (direct c_hat leg + a_c_yh x pv-anchor, DERIVED):\n');
for nm = {'au_c_tw_i','au_c_tw_pi','au_c_tw_yh','au_c_tw_tau', ...
          'au_c_tw_i_live','au_c_tw_pi_live','au_c_tw_yh_live','au_c_tw_u_live','au_c_tw_y_live'}
    fprintf(fid, '  %-28s = %+.16f\n', nm{1}, pval(nm{1}));
end
fprintf(fid, '\ndropped companion legs (disclosed; production h_pac_c shares in brackets):\n');
fprintf(fid, '  b_yhat_nm: delta*b_yhat_us [0.6%%], phi_g_belief*b_g_gap [0.4%%]\n');
fprintf(fid, '  b_pi_au_gap: alpha_pc/beta_pc_m/gamma_oil legs [<0.01%% each]\n');
fprintf(fid, '  c_hat wealth/HtM legs (a_c_w, beta_cl/ct/cp): states absent — stage 5\n');
fprintf(fid, '  P52 income base: the phi_fo*w_qn_m mining slice (0.0826 of the base) needs a mining-\n');
fprintf(fid, '   capacity state — owed to port #2 (mining); w_gi*n_gi govt investment (0.00077) — no\n');
fprintf(fid, '   public GFCF in the twin. The base is exp(AU_YSTAR_L) - w_nm_g*AU_G, read LAGGED.\n');
fprintf(fid, '  P53 host wage-bill leg alpha_c_wb*diff(AU_WB_L(-1)), AU_WB_L = log(AU_HH_DIR) - AU_YSTAR_L: the\n');
fprintf(fid, '   (w_sav_T/w_sav_L)*diff(tr_H_real_gap) transfers term is dropped (no transfers in the twin);\n');
fprintf(fid, '   dbase mean of the object: raw %+.5f, net of trend %+.5f (K6 wall 1e-3).\n', mean(wb_raw(isfinite(wb_raw))), mean(wb_net(wb_ok)));
fprintf(fid, '\nderived (P57, REORDER_RULE_R3 — the wage-bill level''s launch value, a re-centring CONSTANT\n');
fprintf(fid, 'with no economics: AU_WB_L = log(AU_HH_DIR) - AU_YSTAR_L - au_wb_l_launch, so the level is\n');
fprintf(fid, 'zero at launch and the PF cold path''s zero-initialised lag auxiliary is consistent — P53''s K1):\n');
fprintf(fid, '  %-28s = %+.16f\n', 'au_wb_l_launch', pval('au_wb_l_launch'));
fprintf(fid, '   Twin own-production share at launch: w_nm_g*G/Y* = %.4f (production 0.1154).\n', ...
        port.w_nm_g * dbase.AU_G.data(find(isfinite(dbase.AU_G.data),1,'last')) / exp(dbase.AU_YSTAR_L.data(find(isfinite(dbase.AU_YSTAR_L.data),1,'last'))));
fprintf(fid, '  (tau_PAYG: the LIVE alpha_tau stabiliser law IS ported — the Zimic rename\n');
fprintf(fid, '   idiom carries it to the joint while the companion mints off the belief AR)\n');
fprintf(fid, '\nminted PAC expectation parameters:\n');
for i = 1:numel(M_.param_names)
    nm = M_.param_names{i};
    if startsWith(nm, 'h_pac_consumption_') || contains(nm, 'growth_neutrality')
        fprintf(fid, '  %-56s = %+.16f\n', nm, M_.params(i));
    end
end
fprintf(fid, '\nunrolled PAC expectation (the SHAPE is the thing to read — it must load\n');
fprintf(fid, 'GROWTH states, not log levels):\n%s\n', ...
        fileread(fullfile('consumption','model','pac-expectations','pac_consumption-expression.inc')));
fprintf(fid, 'growth-neutrality term:\n%s\n', ...
        fileread(fullfile('consumption','model','pac-expectations','pac_consumption-growth-neutrality-correction.inc')));
fprintf(fid, '\npac.print on the composite target succeeded: %s\n', string(pacprint_ok));
fprintf(fid, '\nCONSUMPTION BLOCK: PORTED + MINTED\n');
fclose(fid);

% Cherry-pick for the aggregate simulation model. The target equation must come
% across explicitly (§1.-74); AU_YH_RATIO and AU_TAU_PAYG_GAP are cherrypicked
% because their companion laws are their ONLY laws — every other companion state
% keeps its live law from its own block in the joint model.
cherrypick('consumption', fullfile('..', 'simulation', 'estimation', 'consumption'), ...
    {'AU_CONSUMPTION_PAC', 'AU_HH_OCOR_TARGET', 'AU_HH_YPOT', 'AU_WB_L', 'AU_HH_TARGET_LIVE', 'AU_YH_RATIO', 'AU_TAU_PAYG_LIVE'}, false);

dbase.save(fullfile('..', 'data', 'dbase_updated'), 'mat');
fprintf('consumption block: ported, minted, cherrypicked, dbase_updated saved\n');
type('consumption_block_report.txt');
