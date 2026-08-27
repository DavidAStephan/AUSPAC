% dd-twin dwelling investment block estimation (register §1.-73 Step 4).
% Runs with CWD = dd_twin/blocks/, after consumption/policy/mining/business_inv.
% Cherrypicks to ../simulation/estimation/dwelling/ and re-saves dbase_updated.
% RNG seeded: pac.estimate.nls 'annealing' is stochastic.

rng(20260820, 'twister');

dbase = dseries(fullfile('..', 'data', 'dbase_updated.mat'));
dbase.AU_IH_tmp = log(dbase.AU_IH);   % the O-target block is written in logs

% Ranges DERIVED from where every input of this block is observed. Dwelling
% investment ends 2025Q4, a quarter before the consumption panel.
ok       = find(isfinite(dbase.AU_IH.data) & isfinite(dbase.AU_I_GAP.data) ...
              & isfinite(dbase.AU_YER.data) & isfinite(dbase.AU_ELS_L.data) ...
              & isfinite(dbase.AU_HD_GAP.data));   % §1.-77; +AU_HD_GAP §1.-96 — every block
                                                   % that reads a supply state must add it to
                                                   % its DERIVED range mask (README)
rangeOLS = max(dbase.dates(ok(1)), dates('1995Q1')):dbase.dates(ok(end));
rangePAC = (rangeOLS(1)+5):rangeOLS(end);

if isfolder(sprintf('%s/+dwelling', pwd())), rmdir('+dwelling', 's'); end
if isfolder(sprintf('%s/dwelling', pwd())), rmdir('dwelling', 's'); end

dynare('dwelling', 'nopreprocessoroutput', 'notime')

% ---- P61 (R3): production values READ from model_object.json (never typed) ------------
PJ    = jsondecode(fileread(fullfile('..', '..', 'dynare', 'aux', 'model_object.json')));
pprod = @(nm) PJ.param(find(strcmp({PJ.param.name}, nm), 1)).value;
assert(pprod('b2_ih') == 0 && pprod('b_ph_ih') == 0, 'P61: a dead dwelling host leg came alive — port it.');
set_param_value('au_ih_ygap_sr', pprod('b3_ih'));

% ---- THE SHARED BELIEF CORE. Its coefficients are LITERALS generated from the compiled
% production model into belief_core_vals.inc, so they cannot drift; this asserts a sample of
% them anyway, because a generated file that stops being regenerated is exactly the staleness
% hazard the twin's guards exist for.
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
% ⭑ C7 makes the four VA weights LOAD-BEARING IN A CHERRYPICKED EQUATION (AU_IH_HAT), so they
% now reach the joint model and must sum to EXACTLY 1 -- that is what keeps a_ih_y's unit
% long-run restriction intact while the elasticity is redistributed over four states.
assert(abs(pval('bc_w_qn_m') + pval('bc_w_qn_nm') + pval('bc_w_qn_ag') ...
         + pval('bc_w_qn_nmk') + pval('bc_w_qn_dw') - 1) < 1e-12, ...
    'C7: the four-sector VA weights do not sum to 1 -- a_ih_y would no longer be a unit LR elasticity');
assert(bc_ok, 'belief core: a generated coefficient does not match the compiled production model — regenerate with make_belief_core.py');
dbase = belief_core_dbase(dbase, pprod);

% ---- THE BLOCK'S OWN TARGET LAW (production's var_ih). PORTED, not estimated.
set_param_value('au_ih_hat_rho', pprod('rho_ih_aux'));
set_param_value('au_ih_hat_y',   pprod('a_ih_y'));
% ⭑ THE RATE/INFLATION PAIR, READ FROM THE SATELLITE AND NOT FROM THE COMPILED MODEL.
% ⛔ pprod('a_ih_i') returns 0 -- the LIVE value, which is the WRONG OBJECT for a belief
% equation (the live target routes the rate through uc_h_gap; the companion has no uc_h_gap and
% carries the channel here instead). Check N adjudicates the divergence DELIBERATE:
% dynare/aux/satellite_fidelity_pin.txt:57-58. Using pprod here silently re-creates the exact
% defect this port exists to fix -- see PORT_SPEC_ih.md §8.2(a).
set_param_value('au_ih_hat_i',   psat('aux_housing_inv.mod', 'a_ih_i'));
set_param_value('au_ih_hat_pi',  psat('aux_housing_inv.mod', 'a_ih_pi'));
assert(abs(pval('au_ih_hat_i')  - (-0.004966)) < 1e-12 && ...
       abs(pval('au_ih_hat_pi') -   0.003132)  < 1e-12, ...
    ['var_ih: the satellite rate/inflation pair moved. aux_housing_inv.mod:110 is the source ' ...
     'of record; re-read it and re-pin this assert deliberately.']);
% ⭑ AND THE SAME NUMBER BY A SECOND ROUTE, as a live cross-check: the twin's a_ih_uc_w is
% a_ih_uc/100 and production's satellite a_ih_i are the SAME OBJECT (register §1.-50(a)).
assert(abs(pval('a_ih_uc_w') - pval('au_ih_hat_i')) < 1e-9, ...
    'var_ih: a_ih_uc_w (%.9f) and the satellite a_ih_i (%.9f) should be the same object', ...
    pval('a_ih_uc_w'), pval('au_ih_hat_i'));
assert(abs(pval('au_ih_hat_rho') + pval('au_ih_hat_y') - 1) < 1e-12, ...
    'var_ih: rho_ih_aux + a_ih_y must be exactly 1 (unit long-run weight) — production changed shape');
% AU_IH_HAT is a CONSTRUCTED companion state, so PAC's NLS needs a history: run its own law on
% the observed forcing (the AU_Q_GAP idiom). A zero series would mint a loading of exactly zero.
% ⚠ THE HISTORY MUST MATCH THE EQUATION, or the NLS reads a series the equation cannot
% generate. It now carries all three forcing legs (PORT_SPEC_ih.md §8.2(b)).
rho_ihh = pprod('rho_ih_aux'); a_ihh = pprod('a_ih_y');
ai_ihh  = pval('au_ih_hat_i'); api_ihh = pval('au_ih_hat_pi');
% ⭑ C7: the forcing is the FOUR-SECTOR COMBO, matching the equation. A history built on
% AU_Y_GAP alone would be a series the equation cannot generate.
f_ihh   = pval('bc_w_qn_m')*dbase.AU_QM_GAP.data ...
        + (pval('bc_w_qn_nm') + pval('bc_w_qn_ag'))*dbase.AU_YHAT_NM.data ...   % M5 STEP E
        + pval('bc_w_qn_nmk')*dbase.AU_YHAT_NMK_GAP.data ...
        + pval('bc_w_qn_dw')*dbase.AU_YHAT_DW_GAP.data;
fi_ihh  = dbase.AU_I_GAP.data;
fpi_ihh = dbase.AU_PI_GAP.data;
ihh     = nan(size(f_ihh));
i0      = find(isfinite(f_ihh), 1);
ihh(1:i0) = f_ihh(i0);
for t = i0+1:numel(f_ihh)
    if isfinite(f_ihh(t-1))
        ihh(t) = rho_ihh*ihh(t-1) + a_ihh*f_ihh(t-1);
        % the rate/inflation legs are guarded SEPARATELY: a non-finite i_gap or pi_au_gap early
        % in the sample must not blank the income leg that drives 97 % of this series.
        if isfinite(fi_ihh(t-1)),  ihh(t) = ihh(t) + ai_ihh*fi_ihh(t-1);  end
        if isfinite(fpi_ihh(t-1)), ihh(t) = ihh(t) + api_ihh*fpi_ihh(t-1); end
    else
        ihh(t) = ihh(t-1);
    end
end
dbase.AU_IH_HAT = dseries(ihh, dbase.dates(1), 'AU_IH_HAT');
assert(std(dbase.AU_IH_HAT.data(isfinite(dbase.AU_IH_HAT.data))) > 0, 'AU_IH_HAT has no variation');
set_param_value('au_ih_pop',     pprod('kappa_ih_pop'));

% Target: constant estimated, accelerator elasticity imposed at 1 (in the .mod).
dbase = dyn_ols(dbase, {'AU_DWL_TARGET', 'AU_IH_O'}, {'AU_DWL_TARGET'}, {}, ...
                {{'au_dwl_tar_const'}}, rangeOLS);

% Companion pair by SUR. Legitimate here: the O-target's growth and the real rate
% gap are genuinely different series, so the cross-equation residual covariance is
% nonsingular (the mining block's singularity was an O-target regressed on its own
% single driver — §1.-72).
% au_i_gap_ar_L1 is GONE: the shared belief core supplies AU_I_GAP with production's own
% b_i_gap law (ported coefficients), so there is no native AR speed left to estimate here.
% ⚠ AU_I_GAP IS NO LONGER ESTIMATED HERE. It is a shared-core state carrying production's
% ported b_i_gap law, and estimating a ported law would be the §1.-136 violation the whole
% programme exists to avoid.
sur(dbase, {'au_ih_o_drift', 'au_ih_o_ar_L1', 'au_hd_gap_ar_L1'}, ...
    {'AU_IH_O', 'AU_HD_GAP'}, 'AU_IH_O', true, rangeOLS);

% PAC host by NLS on the composite target.
% The host now error-corrects to the FULL composite target (§1.-74), so the target
% variable itself has to be on the database before NLS — it is an endogenous defined
% by the target equation, so equation.evaluate builds it from the pieces just fitted.
dbase = equation.evaluate(dbase, {'AU_IH_TARGET'});
dbase.res_AU_IH = dseries(nan(dbase.nobs, 1), dbase.dates(1), 'res_AU_IH');
pac.initialize('pac_ih');
pac.update.expectation('pac_ih');
pac.estimate.nls('AU_DWL_PAC', eparams_h, dbase, rangePAC, 'annealing');

% ---- the NATIVE fit (comparator), then the PORT, then the RE-MINT (§1.-143(5)) ---------
nat_ec_ih = pval('au_ecm_pac_ih'); nat_L1_ih = pval('au_ih_pac_L1'); nat_dy_ih = pval('au_ih_dy');
set_param_value('au_ecm_pac_ih', pprod('b0_ih'));
set_param_value('au_ih_pac_L1',  pprod('b1_ih'));
set_param_value('au_ih_dy',      0);
pac.update.expectation('pac_ih');
port_ok = abs(pval('au_ecm_pac_ih') - pprod('b0_ih')) < 1e-12 && abs(pval('au_ih_pac_L1') - pprod('b1_ih')) < 1e-12 ...
       && pval('au_ih_dy') == 0 && abs(pval('au_ih_ygap_sr') - pprod('b3_ih')) < 1e-12 && abs(pval('au_ih_pop') - pprod('kappa_ih_pop')) < 1e-12;

try
    pac.print('pac_ih', 'AU_DWL_PAC');
    pacprint_ok = true;
catch ME_print
    pacprint_ok = false;   % expected on a composite target (print_expectations.m:442)
    fprintf('NOTE pac.print failed on the composite target: %s\n', ME_print.message);
end

fid = fopen('dwelling_block_report.txt', 'w');
fprintf(fid, 'dd-twin dwelling investment — COMPOSITE (Design II) target\n');
fprintf(fid, 'run stamp: %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
fprintf(fid, 'estimation range: target/companion %s..%s, host %s..%s (DERIVED)\n\n', ...
        char(rangeOLS(1)), char(rangeOLS(end)), char(rangePAC(1)), char(rangePAC(end)));
fprintf(fid, 'PER-BLOCK PRECONDITION (§1.-72), read off the compiled model:\n');
fprintf(fid, '  a_ih_i  = 0        a_ih_pi = 0       a_ih_u = 0       -> DEAD, not declared\n');
fprintf(fid, '  a_ih_uc = -0.4966  a_ih_hd = 0.301   a_ih_ph = 0.0434 a_ih_pnew = 0.1736 -> LIVE\n');
fprintf(fid, '  verdict: DESIGN II. The live content is entirely HOUSING-SPECIFIC — the\n');
fprintf(fid, '  rate/inflation/slack legs consumption loads are all zero here, so a composite\n');
fprintf(fid, '  built by analogy with consumption would have declared the wrong components.\n\n');
fprintf(fid, '=== PORTED (READ from dynare/aux/model_object.json — never typed; rule P61 under R3) ====\n');
fprintf(fid, '  %-24s = %+.10f   <- b0_ih\n', 'au_ecm_pac_ih', pval('au_ecm_pac_ih'));
fprintf(fid, '  %-24s = %+.10f   <- b1_ih (b2_ih = 0 asserted)\n', 'au_ih_pac_L1', pval('au_ih_pac_L1'));
fprintf(fid, '  %-24s = %+.10f   <- b3_ih on diff(AU_Y_GAP) (aggregate gap change, fraction)\n', 'au_ih_ygap_sr', pval('au_ih_ygap_sr'));
fprintf(fid, '  %-24s = %+.10f   <- kappa_ih_pop on diff(AU_POP_L) (production: TREND dln_pop_bar — disclosed)\n', 'au_ih_pop', pval('au_ih_pop'));
fprintf(fid, '  %-24s = %+.10f   <- RETIRED: production has no GDP-growth host leg\n', 'au_ih_dy', pval('au_ih_dy'));
fprintf(fid, '  %-24s = %+.10f   <- rho_ih_aux  (var_ih own lag; rho + a_ih_y == 1 asserted)\n', 'au_ih_hat_rho', pval('au_ih_hat_rho'));
fprintf(fid, '  %-24s = %+.10f   <- a_ih_y      (the FULL income elasticity; the a_ih_y*w_qn_nm variant was REFUSED)\n', 'au_ih_hat_y', pval('au_ih_hat_y'));
fprintf(fid, '  %-24s = %+.10f   <- a_ih_i  READ FROM THE SATELLITE aux_housing_inv.mod:110 via psat(), NOT pprod()\n', 'au_ih_hat_i', pval('au_ih_hat_i'));
fprintf(fid, '  %-24s = %+.10f   <- a_ih_pi READ FROM THE SATELLITE (the signed pair). ⛔ pprod() returns 0 for both --\n', 'au_ih_hat_pi', pval('au_ih_hat_pi'));
fprintf(fid, '       the LIVE model retires them because it routes the rate through uc_h_gap, which the COMPANION\n');
fprintf(fid, '       does not carry. Check N adjudicates the divergence DELIBERATE (satellite_fidelity_pin.txt:57-58).\n');
fprintf(fid, 'imposed (disclosed):\n');
fprintf(fid, '  %-24s = %+.10f   the ll component''s target weight, 1 BY CONSTRUCTION (production''s companion\n', 'au_ih_hat_w', pval('au_ih_hat_w'));
fprintf(fid, '       target IS ih_hat). Written as a NAMED parameter so pilot_gate WALL 6 can read the channel.\n');
fprintf(fid, '  the FOUR-SECTOR VA WEIGHTS (C7), all READ from model_object.json by make_belief_core.py:\n');
fprintf(fid, '  %-24s = %+.10f   <- w_qn_m\n',   'bc_w_qn_m',   pval('bc_w_qn_m'));
fprintf(fid, '  %-24s = %+.10f   <- w_qn_nm\n',  'bc_w_qn_nm',  pval('bc_w_qn_nm'));
fprintf(fid, '  %-24s = %+.10f   <- w_qn_ag  (production writes (w_qn_nm + w_qn_ag); the satellites\n', 'bc_w_qn_ag', pval('bc_w_qn_ag'));
fprintf(fid, '       fold agriculture into non-mining, which is why aux_*.mod carry w_qn_nm = %.4f)\n', pval('bc_w_qn_nm')+pval('bc_w_qn_ag'));
fprintf(fid, '  %-24s = %+.10f   <- w_qn_nmk\n', 'bc_w_qn_nmk', pval('bc_w_qn_nmk'));
fprintf(fid, '  %-24s = %+.10f   <- w_qn_dw\n',  'bc_w_qn_dw',  pval('bc_w_qn_dw'));
fprintf(fid, '       sum = %.12f (asserted EXACTLY 1: a_ih_y stays a UNIT long-run elasticity)\n', ...
        pval('bc_w_qn_m')+pval('bc_w_qn_nm')+pval('bc_w_qn_ag')+pval('bc_w_qn_nmk')+pval('bc_w_qn_dw'));
fprintf(fid, '  PORT LANDED (live values equal production''s to 1e-12) : %s\n', string(port_ok));
fprintf(fid, 'NATIVE FIT — comparator only, re-derived from data this cycle (no "="):\n');
fprintf(fid, '  au_ecm_pac_ih native %+.10f   ported %+.10f   ratio %.2fx\n', nat_ec_ih, pval('au_ecm_pac_ih'), pval('au_ecm_pac_ih')/nat_ec_ih);
fprintf(fid, '  au_ih_pac_L1  native %+.10f   ported %+.10f\n', nat_L1_ih, pval('au_ih_pac_L1'));
fprintf(fid, '  au_ih_dy      native %+.10f   retired 0\n', nat_dy_ih);
fprintf(fid, 'NOT PORTED, S-3, sized: c_eg %+.4f on dln_ph(-1), a_ih_ph %+.4f, a_ih_pnew %+.4f — no house-price /\n', pprod('c_eg'), pprod('a_ih_ph'), pprod('a_ih_pnew'));
fprintf(fid, '  IH-deflator series in the twin (UP-housing); rho_ih_aux %+.4f (target AR; LR gap response %.2fx impact).\n\n', pprod('rho_ih_aux'), 1/(1-pprod('rho_ih_aux')));
fprintf(fid, 'estimated:\n');
for nm = {'au_dwl_tar_const','au_ih_o_drift','au_ih_o_ar_L1'}
    fprintf(fid, '  %-24s = %+.10f\n', nm{1}, pval(nm{1}));
end
fprintf(fid, '\nimposed (disclosed):\n');
fprintf(fid, '  %-24s = %+.10f   (unit LR elasticity; production imposes a_ih_y == 1-rho_ih_aux)\n', ...
        'au_dwl_scale', pval('au_dwl_scale'));
fprintf(fid, '  %-24s = %+.10f   (= a_ih_uc/100, production a_ih_uc = -0.4966; the /100 is\n', ...
        'a_ih_uc_w', pval('a_ih_uc_w'));
fprintf(fid, '                              the percent/q -> fraction bridge, in ONE place)\n');
fprintf(fid, '  %-24s = %+.10f   (= a_ih_hd, production''s own loading on hd_gap, NO bridge —\n', ...
        'a_ih_hd_w', pval('a_ih_hd_w'));
fprintf(fid, '                              both sides FRACTION class; §1.-96)\n');
fprintf(fid, '\n(the old "comparators vs production" table is the NATIVE FIT section above since P61)\n');
if false
fprintf(fid, '  au_ecm_pac_ih vs b0_ih            : %+.4f vs +0.5397\n', pval('au_ecm_pac_ih'));
fprintf(fid, '  au_ih_pac_L1  vs b1_ih            : %+.4f vs +0.2910\n', pval('au_ih_pac_L1'));
fprintf(fid, '  au_ih_dy      vs b3_ih            : %+.4f vs +0.2179 (GDP growth vs output-gap change)\n', ...
        pval('au_ih_dy'));
end
fprintf(fid, '\nSUBSTITUTED, disclosed: AU_I_GAP (real CASH-rate gap) for production''s uc_h_gap\n');
fprintf(fid, '(a real HOUSING-LOAN-rate gap). Tighter than it looks — Australian mortgages are\n');
fprintf(fid, 'predominantly variable-rate and priced off the cash rate — but it drops the\n');
fprintf(fid, 'property-tax lever and the capital-gains term. Observed GDP stands in for\n');
fprintf(fid, 'ln_Leff_cyc as the scale driver (same substitution class as business investment).\n');
fprintf(fid, 'DISCLOSED ABSENCES, all LIVE in production and all needing data the bridge has not\n');
fprintf(fid, 'got: hd_gap (a_ih_hd = 0.301, dwellings per capita), ph_gap (a_ih_ph = 0.0434) and\n');
fprintf(fid, 'the new-dwelling relative price (a_ih_pnew = 0.1736). They are NOT wired at zero —\n');
fprintf(fid, 'a component over a weight the twin cannot construct would be a Check-J channel.\n');
fprintf(fid, '\nFIRST LIVE POLICY-RATE CHANNEL INTO TWIN INVESTMENT. §1.-72 measured that no policy\n');
fprintf(fid, 'innovation could then reach investment by any path (mining sigma_ibm = 0; AU_RKB_GAP\n');
fprintf(fid, 'driven by its own residual AT THAT TIME). This component opened the first one.\n');
fprintf(fid, '⚠ CORRECTED AT §1.-97: the tail "It is NOT a term structure" [superseded] read as a\n');
fprintf(fid, 'standing claim that the twin had none. §1.-74 built blocks/financial.mod — AU_RKB_GAP\n');
fprintf(fid, 'reads AU_I10Y_GAP at 0.6811 and the twin HAS a term structure. Found by Check T.\n');
fprintf(fid, '\nminted PAC expectation parameters:\n');
for i = 1:numel(M_.param_names)
    nm = M_.param_names{i};
    if startsWith(nm, 'h_pac_ih') || contains(nm, 'growth_neutrality')
        fprintf(fid, '  %-52s = %+.16f\n', nm, M_.params(i));
    end
end
incp = fullfile('dwelling','model','pac-expectations','pac_ih-expression.inc');
if isfile(incp), fprintf(fid, '\nunrolled PAC expectation:\n%s\n', fileread(incp)); end
fprintf(fid, '\npac.print on the composite target succeeded: %s\n', string(pacprint_ok));
fprintf(fid, '\n§1.-77 — THE SCALE DRIVER IS NOW EFFECTIVE TREND LABOUR SUPPLY. Until then this\n');
fprintf(fid, 'block''s own comment said "matching production''s ln_Leff_cyc(-1)" while the\n');
fprintf(fid, 'equation read observed GDP — a comment claiming a port that had not been made.\n');
fprintf(fid, 'Production: ih_hat = rho*ih_hat(-1) + ln_Leff_cyc(-1)*a_ih_y + ... with\n');
fprintf(fid, 'a_ih_y = 1 - rho_ih_aux = 0.3010 EXACTLY, a unit long-run elasticity\n');
fprintf(fid, '(au_pac.mod:2192). ⚠ Production is explicit about why it is the EXOGENOUS labour\n');
fprintf(fid, 'trend and NOT capital-inclusive potential: "housing chased its own capital ->\n');
fprintf(fid, '+1.43 overshoot". The twin honours that distinction — dwelling reads AU_ELS_L,\n');
fprintf(fid, 'business investment reads AU_YSTAR_L, exactly as production splits them.\n');
% §1.-96: the two persistences of the scarcity gap, side by side. The PERCEIVED one is
% estimated here; the REALIZED one is production's rho_hd, ported into supply.mod. They
% are different objects and the gap between them is REPORTED, never assumed away.
Chd = load(fullfile('..', 'data', 'supply_calib.mat'));
fprintf(fid, '\nTHE SCARCITY GAP (§1.-96), perceived vs realized persistence:\n');
fprintf(fid, '  au_hd_gap_ar_L1 = %+.10f   PERCEIVED (estimated here, a speed)\n', pval('au_hd_gap_ar_L1'));
fprintf(fid, '  au_rho_hd       = %+.10f   REALIZED  (ported, au_pac.mod:2533, a theory persistence)\n', Chd.au_rho_hd);
fprintf(fid, '  a_ih_hd_w       = %+.10f   the loading, RAW and lagged — production''s own\n', pval('a_ih_hd_w'));
fprintf(fid, '    (a_ih_hd = 0.301, au_pac.mod:2192). FRACTION class both sides, so NO /100\n');
fprintf(fid, '    bridge — unlike a_ih_uc_w = %+.6f, which carries one because AU_I_GAP is\n', pval('a_ih_uc_w'));
fprintf(fid, '    PERCENT. Two ll components, two unit classes, each bridge at its own weight.\n');
fprintf(fid, '  ⚠ NOT ported, and why: a_ih_ph (0.0434, house-price gap) and a_ih_pnew (0.1736,\n');
fprintf(fid, '    new-dwelling relative price) need a house-price index and an IH deflator, and\n');
fprintf(fid, '    NEITHER exists anywhere in data/ (all three quarterly files checked). Disclosed\n');
fprintf(fid, '    absences, unchanged. a_ih_i/a_ih_pi/a_ih_u are 0 in the live model — DEAD, and\n');
fprintf(fid, '    declaring any of them would be the Check-J invented-weight failure mode.\n');

fprintf(fid, '\nDWELLING BLOCK: PORTED\n');
fclose(fid);

% ⚠ THE COMPOSITE TARGET'S OWN EQUATION MUST BE CHERRYPICKED EXPLICITLY (§1.-74).
% The pe_* component auxiliaries come across automatically with the host, but the
% target equation does not — and since the host now error-corrects to the target
% variable, omitting it leaves the joint model DECLARING that variable with no
% equation to define it.
cherrypick('dwelling', fullfile('..', 'simulation', 'estimation', 'dwelling'), ...
    {'AU_DWL_PAC', 'AU_DWL_TARGET', 'AU_IH_TARGET_LIVE', 'AU_IH_HAT'}, false);   % the LIVE target via Zimic rename, never the belief form; AU_IH_HAT because its companion law is its ONLY law (the AU_YH_RATIO case) — a state left out here is resolved exogenous-from-dbase and the channel is dead

dbase.save(fullfile('..', 'data', 'dbase_updated'), 'mat');
fprintf('dwelling block: estimated, cherrypicked\n');
type('dwelling_block_report.txt');
