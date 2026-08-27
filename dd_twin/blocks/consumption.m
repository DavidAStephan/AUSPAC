% dd-twin consumption block — FIDELITY-PORTED driver (register §1.-136, rule P48).
% Successor to the estimable-pilot driver: the companion laws and host speeds are
% now PORTED from production (READ from dynare/aux/model_object.json, never typed);
% the trend drift/AR and the target constant stay natively estimated (dd-form
% objects with no production counterpart). Native speed estimates are ARCHIVED in
% the block report before overwrite. Runs with CWD = dd_twin/blocks/.
% RNG seeded: sur/dyn_ols are deterministic but the seed is kept so the pilot's
% reproducibility contract is unchanged.

rng(20260820, 'twister');

% ⭑⭑⭑ M3 STAGE C (2026-08-27, register §1.-178; DECISION_RULE_M3C.md): this block's companion is
% now the SHARED BELIEF CORE. It was the LAST of the six still carrying its own duplicate laws
% for the five core states, which is why STAGE B's four-sector un-collapse never reached it and
% `c` stayed the only LIVE block below 90 % (FINDINGS_M3_STAGE_B.md §7.1).
%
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
% ⭑⭑⭑ M3 STAGE C: the TEN companion-law coefficients that used to live in `port` are GONE from
% it. The five laws they parameterised are now the SHARED BELIEF CORE's, at the core's own bc_*
% literals -- which dd_twin/aux/nc_m3c_control.py verified equal to these ten, |diff| 0.00e+00,
% BEFORE the migration. They survive as the LOCAL struct `bel` because the pv chain below still
% needs the SEVEN-STATE reduced form, and that chain must NOT move (see its own comment).
bel = struct();
bel.lambda_q         = pprod('lambda_q');
bel.sigma_q          = pprod('sigma_q');
bel.a1_i             = pprod('a1_i');
bel.a2_i             = pprod('a2_i');
bel.alpha_i_belief   = pprod('alpha_i_belief');
bel.beta_u_belief    = pprod('beta_u_belief');
bel.lambda_pi_belief = pprod('lambda_pi_belief');
bel.kappa_pi_belief  = pprod('kappa_pi_belief');
bel.rho_u_gap        = pprod('rho_u_gap');
% Okun map: okun_coeff*(w_okun_m+w_okun_nm+w_okun_nmk), *100 = the visible
% fraction->percent bridge (AU_U_GAP percent, AU_Y_GAP fraction).
bel.au_okun_map      = pprod('okun_coeff') * (pprod('w_okun_m') + pprod('w_okun_nm') + pprod('w_okun_nmk')) * 100;
% companion (belief-VAR) laws still owned by THIS block
port.rho_tau_PAYG     = pprod('rho_tau_PAYG');
port.alpha_tau        = pprod('alpha_tau');
port.rho_yh_aux       = pprod('rho_yh_aux');
port.a_yh_y           = pprod('a_yh_y');
port.a_yh_u           = pprod('a_yh_u');
% ⚠ M3 STAGE C C6: `w_qn_c_sum` IS NO LONGER A TWIN PARAMETER. AU_YH_RATIO now carries
% production's FOUR-SECTOR split at the core's bc_w_qn_* weights (consumption.mod), so the
% collapsed sum has exactly one reader left -- the SEVEN-STATE pv chain below -- and it stays a
% LOCAL. ⭑ Keeping the pv chain on the collapsed number is DELIBERATE and is what makes this
% step single-variable on the belief side: that chain sets the LIVE weights au_c_tw_*_live, and
% moving it would change the joint model's live target as a side effect.
% ⛔ RECORDED, NOT FIXED: the pv chain therefore still collapses the combo AND still drops
% agriculture (0.9787 against the satellite's 1.0000). Its whole effect is on the four
% au_c_tw_*_live weights; it is a separate change with its own measurement.
bel.w_qn_c_sum        = pprod('w_qn_m') + pprod('w_qn_nm') + pprod('w_qn_nmk') + pprod('w_qn_dw');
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

% ---- M3 STAGE C: the SHARED BELIEF CORE's own histories, built FIRST ------------
% Each is the state's OWN PORTED LAW run on observed forcing, with a variation assert inside (a
% zero series would mint a loading of exactly zero -- Check J's class). ⚠ THIS CALL MUST COME
% BEFORE AU_YH_RATIO's history below, which reads AU_YHAT_NMK_GAP and AU_YHAT_DW_GAP under C6.
% It takes `pprod` and not `pval`, so it does not need the block compiled; the bc_* asserts that
% DO need pval stay after dynare().
dbase = belief_core_dbase(dbase, pprod);

% ---- companion-state series the dbase does not carry ---------------------------
% ⭑⭑ M3 STAGE C C6b: THE HISTORY FOLLOWS THE **LIVE** LAW, which is production's au_pac.mod:2137
% `yh_ratio_hat = rho_yh_aux*yh_ratio_hat(-1) + yhat_au(-1)*a_yh_y + u_gap(-1)*a_yh_u`, with the
% twin's AGGREGATE AU_Y_GAP standing in for yhat_au at FULL weight. That is the AU_TAU_PAYG_GAP
% precedent exactly: this state has a belief law and a live law that DIFFER (production's own
% split), the joint model runs the live one, res_AU_YH_RATIO is set to zero below, and the
% history must therefore fit the LIVE law by construction or the baseline inversion inherits the
% wedge. ⭑ The MINT does not read this series -- it reads the companion matrix (§1.-99) -- so
% the belief law's four-sector form is unaffected by this choice.
% ⚠ WEIGHT 1.0, NOT the retired w_qn_c_sum = 0.9787: production's live leg is a_yh_y*yhat_au and
% `def_yhat_au` (aux_consumption.mod:180) sums the five VA weights to exactly 1. The old 0.9787
% DROPPED AGRICULTURE, and that 2.13 % under-load is paid here.
ygap = dbase.AU_Y_GAP.data; ugap = dbase.AU_U_GAP.data;
% The satellite's own w_qn_nm is 0.6043 (aux_consumption.mod:135) = compiled w_qn_nm + w_qn_ag
% EXACTLY -- the agriculture fold. It is asserted rather than trusted because the BELIEF law in
% consumption.mod writes (bc_w_qn_nm + bc_w_qn_ag) on the strength of it.
assert(abs((pprod('w_qn_nm') + pprod('w_qn_ag')) - 0.6043) < 1e-12, ...
    ['M3C C6: w_qn_nm + w_qn_ag = %.10f, not the satellite''s 0.6043 ' ...
     '(aux_consumption.mod:135). The agriculture fold has moved; re-read it deliberately.'], ...
    pprod('w_qn_nm') + pprod('w_qn_ag'));
assert(abs(pprod('w_qn_m') + pprod('w_qn_nm') + pprod('w_qn_ag') + pprod('w_qn_nmk') ...
         + pprod('w_qn_dw') - 1) < 1e-12, ...
    'M3C C6: the five VA weights do not sum to 1 — a_yh_y would be RE-SCALED, not redistributed');
yh   = nan(size(ygap)); okg = find(isfinite(ygap) & isfinite(ugap)); yh(okg(1)) = 0;
for t = okg(1)+1:okg(end)
    yh(t) = port.rho_yh_aux*yh(t-1) + port.a_yh_y*ygap(t-1) + port.a_yh_u*(ugap(t-1)/100);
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

% ---- ⭑⭑⭑ M3 STAGE C: THE SHARED BELIEF CORE ------------------------------------------------
% Its coefficients are LITERALS generated from the compiled production model into
% belief_core_vals.inc, so they cannot drift; this asserts a sample of them anyway, because a
% generated file that stops being regenerated is exactly the staleness hazard the twin's guards
% exist for. Same assert block as blocks/dwelling.m and blocks/prices.m.
bc_ok = abs(pval('bc_a1_i') - pprod('a1_i')) < 1e-12 ...
     && abs(pval('bc_beta_u_belief') - pprod('beta_u_belief')) < 1e-12 ...
     && abs(pval('bc_lambda_q') - pprod('lambda_q')) < 1e-12 ...
     && abs(pval('bc_kappa_pi_belief') - pprod('kappa_pi_belief')) < 1e-12 ...
     && abs(pval('bc_okun_map') - pprod('okun_coeff')*(pprod('w_okun_m')+pprod('w_okun_nm')+pprod('w_okun_nmk'))*100) < 1e-12 ...
     && abs(pval('bc_w_qn_m')   - pprod('w_qn_m'))   < 1e-12 ...
     && abs(pval('bc_w_qn_nm')  - pprod('w_qn_nm'))  < 1e-12 ...
     && abs(pval('bc_w_qn_ag')  - pprod('w_qn_ag'))  < 1e-12 ...
     && abs(pval('bc_w_qn_nmk') - pprod('w_qn_nmk')) < 1e-12 ...
     && abs(pval('bc_w_qn_dw')  - pprod('w_qn_dw'))  < 1e-12;
assert(bc_ok, 'belief core: a generated coefficient does not match the compiled production model — regenerate with make_belief_core.py');
% ⭑⭑⭑ AND THE ONE THIS BLOCK OWES THAT THE OTHERS DO NOT. The pv chain above still runs on the
% SEVEN-STATE reduced form built from `bel`, deliberately: it sets the LIVE target weights
% au_c_tw_*_live, and re-deriving it on the fourteen-state core would move the joint model's
% live target as a SIDE EFFECT, so the belief-side experiment would stop being single-variable
% (the discipline consumption.mod records for M2). The price of keeping it is that `bel` and the
% core's bc_* are two copies of the same ten numbers, so they are asserted EQUAL here -- the
% MATLAB half of what dd_twin/aux/nc_m3c_control.py's L2 leg checks offline before any edit.
belmap = {'lambda_q','bc_lambda_q'; 'sigma_q','bc_sigma_q'; 'a1_i','bc_a1_i'; 'a2_i','bc_a2_i'; ...
          'alpha_i_belief','bc_alpha_i_belief'; 'beta_u_belief','bc_beta_u_belief'; ...
          'lambda_pi_belief','bc_lambda_pi_belief'; 'kappa_pi_belief','bc_kappa_pi_belief'; ...
          'rho_u_gap','bc_rho_u_gap'; 'au_okun_map','bc_okun_map'};
for k = 1:size(belmap,1)
    assert(abs(bel.(belmap{k,1}) - pval(belmap{k,2})) < 1e-12, ...
        ['M3C: the pv chain''s `bel.%s` (%.16g) has drifted from the shared core''s `%s` (%.16g). ' ...
         'They are the SAME production coefficient by two routes and must never differ.'], ...
        belmap{k,1}, bel.(belmap{k,1}), belmap{k,2}, pval(belmap{k,2}));
end
% (the core's dbase histories are built ABOVE, before AU_YH_RATIO's, which reads two of them.)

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
A1(iYH,[iYH iY iU])   = [port.rho_yh_aux, port.a_yh_y*bel.w_qn_c_sum, port.a_yh_u/100];
A1(iY, [iY iI iPI])   = [bel.lambda_q, -bel.sigma_q, bel.sigma_q];
A0(iU, iY)            = -bel.au_okun_map;          % contemporaneous Okun
A1(iU, iU)            = bel.rho_u_gap;
A0(iI, iU)            = bel.beta_u_belief;          % contemporaneous slack
A1(iI, [iI iIL iPI])  = [bel.a1_i, bel.a2_i, bel.alpha_i_belief];
A1(iIL, iI)           = 1;
A1(iPI, [iY iPI])     = [bel.kappa_pi_belief, bel.lambda_pi_belief];
A1(iTAU, iTAU)        = port.rho_tau_PAYG;
F   = A0 \ A1;
wpv = (1 - betaC) * ((zeros(1,n) + (1:n == iYH)) / (eye(n) - betaC*F));
assert(abs(wpv(iTAU)) < 1e-14, 'P48: the yh pv chain reached TAU — no such path exists in F; the map is wrong.');
assert(abs(wpv(iIL)) < 1e-14 || bel.a2_i ~= 0, 'P48: pv weight on ILAG with a2_i = 0 — the map is wrong.');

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
fprintf(fid, 'companion: esat_consumption (var_model, 14 members — the SHARED BELIEF CORE''s ELEVEN\n');
fprintf(fid, '           readable states plus this block''s own AU_HH_OCOR_L / AU_YH_RATIO /\n');
fprintf(fid, '           AU_TAU_PAYG_GAP; M3 STAGE C, was 8 hand-rolled members)\n\n');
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
% ⭑ M3 STAGE C. This section's header carries the word "PERCEIVED", which check_provenance.py's
% HEADER_RULES classifies to NOTHING (a PERCEIVED companion law is not a claim about a live twin
% parameter). That is deliberate and load-bearing here: the ten names below are NO LONGER twin
% parameters of this block -- they were retired with its duplicate laws -- so a PORTED tag on
% them would be a provenance claim about something this block does not own.
fprintf(fid, '\nM3 STAGE C — the ten PERCEIVED companion-law coefficients this block used to own,\n');
fprintf(fid, 'now supplied by the SHARED BELIEF CORE (belief_core_vals.inc, generated from the compiled\n');
fprintf(fid, 'production model). Printed as core-literal beside the pv chain''s local copy; consumption.m\n');
fprintf(fid, 'ASSERTS every pair equal to 1e-12, and dd_twin/aux/nc_m3c_control.py checked the same\n');
fprintf(fid, 'ten offline, |diff| 0.00e+00, BEFORE the migration:\n');
% ⚠ THE VALUE LINES BELOW CARRY AN "=" ON PURPOSE, and it is not cosmetic. dd_twin/pval_block.m
% is how parity/monetary_irf.m and probes/phase_probe.m read a PERCEIVED companion coefficient --
% those laws are never cherrypicked, so they are absent from the joint model's M_ and the block
% report is their only source of record. Its regex needs `<name> = <value>`. Printing these ten
% WITHOUT an "=" is what aborted the first M3 STAGE C pilot run at monetary_irf.m:491.
% The "perceived" in each tail is what keeps Check V from reading them as a live-parameter claim.
for k = 1:size(belmap,1)
    fprintf(fid, '  %-22s = %+.16f   (perceived core literal; pv-chain copy %+.16f)\n', ...
            belmap{k,2}, pval(belmap{k,2}), bel.(belmap{k,1}));
end
% ⭑⭑⭑ M4 STEP B PAID THIS OFF, AND THE OLD TEXT IS CORRECTED RATHER THAN DELETED. It read:
% "AU_S_GAP / AU_S_GAP_LAG / AU_PIBAR are the three core states LEFT OUT of eqtags: their only
% production route is var_pi_m (aux_consumption.mod:216 -> :192), which the core does NOT emit
% (M4). They mint EXACTLY 0.000000 ... their weight stays MISSING against the milestone M4."
% ⛔ EVERY CLAUSE OF THAT IS NOW FALSE, and a block report that still said it would be a stale
% claim in a generated artefact -- this project's dominant failure mode, in the one place a
% reader trusts most. The exclusion named its own ending condition and M4 STEP B ended it.
fprintf(fid, '  ⭑ AU_S_GAP / AU_S_GAP_LAG / AU_PIBAR / AU_PI_M are IN eqtags as of M4 STEP B.\n');
% ⚠ THE SCOPE IS WRITTEN INTO THE SENTENCE, NOT LEFT TO THE READER. Check T resolves drivers in
% the COMPILED JOINT MODEL, where AU_PIBAR and AU_S_GAP both have live laws and move; the claim
% below is about belief_core_eqns.inc's OWN equations. consumption.mod:228-232 already records
% that this scope must be stated -- the §1.-173 belief-vs-live class -- and the first draft of
% this line did not state it and was flagged. Fixed at the site rather than pinned away.
fprintf(fid, '   Until then NO EQUATION IN belief_core_eqns.inc READ THEM (a statement about the\n');
fprintf(fid, '   BELIEF CORE only -- in the JOINT model all three have live laws and move): their\n');
fprintf(fid, '   only production route is var_pi_m (aux_consumption.mod:216 -> :192), which the core\n');
fprintf(fid, '   did not emit -- so they minted EXACTLY 0.000000 and were left out, not shipped weightless.\n');
fprintf(fid, '   belief_core_eqns.inc now emits var_pi_m (two coefficients READ from the satellite,\n');
fprintf(fid, '   ruled DECISION_RULE_M4B.md §0), so all four mint non-zero and c MISSING falls to 0.\n');
fprintf(fid, '   ⛔ The /100 on (AU_S_GAP - AU_S_GAP_LAG) is LOAD-BEARING: b_pm_s_belief is\n');
fprintf(fid, '   calibrated on production''s FRACTION s_gap and AU_S_GAP is PERCENT.\n');
fprintf(fid, '  ⭑ AMENDMENT C6: AU_YH_RATIO (production''s var_yh, aux_consumption.mod:227-228) now\n');
fprintf(fid, '   carries the FOUR-SECTOR VA combination, not the collapse onto AU_Y_GAP. The retired\n');
fprintf(fid, '   w_qn_c_sum = %.10f DROPPED AGRICULTURE; the satellite''s own w_qn_nm = 0.6043 is the\n', bel.w_qn_c_sum);
fprintf(fid, '   compiled w_qn_nm + w_qn_ag = %.10f + %.10f EXACTLY, and the five weights sum to %.16f.\n', ...
        pprod('w_qn_nm'), pprod('w_qn_ag'), pprod('w_qn_m')+pprod('w_qn_nm')+pprod('w_qn_ag')+pprod('w_qn_nmk')+pprod('w_qn_dw'));
fprintf(fid, '   ⛔ RECORDED, NOT FIXED: the SEVEN-STATE pv chain that sets au_c_tw_*_live still uses\n');
fprintf(fid, '   the collapsed w_qn_c_sum, deliberately — moving it would change the joint model''s LIVE\n');
fprintf(fid, '   target as a side effect and this step would stop being single-variable on the belief\n');
fprintf(fid, '   side. Its whole effect is on the four au_c_tw_*_live weights; a separate measurement.\n');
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
    {'AU_CONSUMPTION_PAC', 'AU_HH_OCOR_TARGET', 'AU_HH_YPOT', 'AU_WB_L', 'AU_HH_TARGET_LIVE', 'AU_YH_RATIO_LIVE', 'AU_TAU_PAYG_LIVE'}, false);
% ⭑⭑ M3 STAGE C C6b: `AU_YH_RATIO` -> `AU_YH_RATIO_LIVE`. This state now has TWO laws, because
% PRODUCTION has two: the COMPANION's four-sector var_yh (aux_consumption.mod:227-228), which the
% mint must see, and the LIVE au_pac.mod:2137, which loads the aggregate yhat_au and is what the
% joint model must run. Cherrypicking the belief form -- which C6 did before this split -- put
% AU_YHAT_NMK_GAP and AU_YHAT_DW_GAP into a LIVE equation, and both are EXOGENOUS in the joint
% model, so 27.8 % of the live income channel was multiplied by states that do not move.
% Same Zimic idiom as AU_TAU_PAYG_LIVE and AU_HH_TARGET_LIVE, two lines up.

dbase.save(fullfile('..', 'data', 'dbase_updated'), 'mat');
fprintf('consumption block: ported, minted, cherrypicked, dbase_updated saved\n');
type('consumption_block_report.txt');
