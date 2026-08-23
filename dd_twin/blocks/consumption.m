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
set_param_value('au_c_tw_i',   direct_i   + a_c_yh*wpv(iI));
set_param_value('au_c_tw_pi',  direct_pi  + a_c_yh*wpv(iPI));
set_param_value('au_c_tw_yh',               a_c_yh*wpv(iYH));
set_param_value('au_c_tw_y',   direct_y   + a_c_yh*wpv(iY));
set_param_value('au_c_tw_u',                a_c_yh*wpv(iU));
set_param_value('au_c_tw_tau', direct_tau);
% P49: the LIVE target's y leg — pv chain only (the belief a_c_y combo stays in
% the MINT target above; the live potential-level income leg is stage-5 work).
set_param_value('au_c_tw_y_live', a_c_yh*wpv(iY));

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
fprintf(fid, 'dd-twin consumption block — FIDELITY-PORTED (register §1.-136, rule P48)\n');
fprintf(fid, 'companion: esat_consumption (var_model, 8 members — production belief-VAR laws, state-mapped)\n\n');
fprintf(fid, 'estimated (the disclosed exception: dd-form objects with no production counterpart):\n');
for nm = {'au_consumption_tar_const','au_hh_ocor_drift','au_hh_ocor_ar_L1'}
    fprintf(fid, '  %-28s = %+.10f\n', nm{1}, pval(nm{1}));
end
fprintf(fid, '\nARCHIVED NATIVE (pre-§1.-136 twin estimates, superseded by the port):\n');
fprintf(fid, '  au_ecm_pac_consumption       = %+.10f\n', native.au_ecm_pac_consumption);
fprintf(fid, '  au_hh_cor_pac_L1             = %+.10f\n', native.au_hh_cor_pac_L1);
fprintf(fid, '\nPORTED (READ from dynare/aux/model_object.json — companion laws, host speeds):\n');
for fn = fieldnames(port)'
    fprintf(fid, '  %-28s = %+.16f\n', fn{1}, pval(fn{1}));
end
fprintf(fid, '\nimposed (coefficient policy: targets imposed, disclosed):\n');
for nm = {'au_hh_dir','au_beta_discount_consumption'}
    fprintf(fid, '  %-28s = %+.16f\n', nm{1}, pval(nm{1}));
end
fprintf(fid, '\ncombined target-leg weights (direct c_hat leg + a_c_yh x pv-anchor, DERIVED):\n');
for nm = {'au_c_tw_i','au_c_tw_pi','au_c_tw_yh','au_c_tw_y','au_c_tw_u','au_c_tw_tau','au_c_tw_y_live'}
    fprintf(fid, '  %-28s = %+.16f\n', nm{1}, pval(nm{1}));
end
fprintf(fid, '\ndropped companion legs (disclosed; production h_pac_c shares in brackets):\n');
fprintf(fid, '  b_yhat_nm: delta*b_yhat_us [0.6%%], phi_g_belief*b_g_gap [0.4%%]\n');
fprintf(fid, '  b_pi_au_gap: alpha_pc/beta_pc_m/gamma_oil legs [<0.01%% each]\n');
fprintf(fid, '  c_hat wealth/HtM legs (a_c_w, beta_cl/ct/cp): states absent — stage 5\n');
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
    {'AU_CONSUMPTION_PAC', 'AU_HH_OCOR_TARGET', 'AU_HH_TARGET_LIVE', 'AU_YH_RATIO', 'AU_TAU_PAYG_LIVE'}, false);

dbase.save(fullfile('..', 'data', 'dbase_updated'), 'mat');
fprintf('consumption block: ported, minted, cherrypicked, dbase_updated saved\n');
type('consumption_block_report.txt');
