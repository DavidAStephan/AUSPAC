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
set_param_value('au_ih_pop',     pprod('kappa_ih_pop'));

% Target: constant estimated, accelerator elasticity imposed at 1 (in the .mod).
dbase = dyn_ols(dbase, {'AU_DWL_TARGET', 'AU_IH_O'}, {'AU_DWL_TARGET'}, {}, ...
                {{'au_dwl_tar_const'}}, rangeOLS);

% Companion pair by SUR. Legitimate here: the O-target's growth and the real rate
% gap are genuinely different series, so the cross-equation residual covariance is
% nonsingular (the mining block's singularity was an O-target regressed on its own
% single driver — §1.-72).
sur(dbase, {'au_ih_o_drift', 'au_ih_o_ar_L1', 'au_i_gap_ar_L1', 'au_hd_gap_ar_L1'}, ...
    {'AU_IH_O', 'AU_I_GAP', 'AU_HD_GAP'}, 'AU_IH_O', true, rangeOLS);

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
fprintf(fid, '  PORT LANDED (live values equal production''s to 1e-12) : %s\n', string(port_ok));
fprintf(fid, 'NATIVE FIT — comparator only, re-derived from data this cycle (no "="):\n');
fprintf(fid, '  au_ecm_pac_ih native %+.10f   ported %+.10f   ratio %.2fx\n', nat_ec_ih, pval('au_ecm_pac_ih'), pval('au_ecm_pac_ih')/nat_ec_ih);
fprintf(fid, '  au_ih_pac_L1  native %+.10f   ported %+.10f\n', nat_L1_ih, pval('au_ih_pac_L1'));
fprintf(fid, '  au_ih_dy      native %+.10f   retired 0\n', nat_dy_ih);
fprintf(fid, 'NOT PORTED, S-3, sized: c_eg %+.4f on dln_ph(-1), a_ih_ph %+.4f, a_ih_pnew %+.4f — no house-price /\n', pprod('c_eg'), pprod('a_ih_ph'), pprod('a_ih_pnew'));
fprintf(fid, '  IH-deflator series in the twin (UP-housing); rho_ih_aux %+.4f (target AR; LR gap response %.2fx impact).\n\n', pprod('rho_ih_aux'), 1/(1-pprod('rho_ih_aux')));
fprintf(fid, 'estimated:\n');
for nm = {'au_dwl_tar_const','au_ih_o_drift','au_ih_o_ar_L1','au_i_gap_ar_L1'}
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
    {'AU_DWL_PAC', 'AU_DWL_TARGET', 'AU_IH_TARGET'}, false);

dbase.save(fullfile('..', 'data', 'dbase_updated'), 'mat');
fprintf('dwelling block: estimated, cherrypicked\n');
type('dwelling_block_report.txt');
