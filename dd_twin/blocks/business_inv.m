% dd-twin non-mining business investment block estimation (register §1.-70 Step 4).
% Runs with CWD = dd_twin/blocks/, after consumption and mining. Cherrypicks to
% ../simulation/estimation/business_inv/ and re-saves dbase_updated.
% RNG seeded: pac.estimate.nls 'annealing' is stochastic.

rng(20260820, 'twister');

dbase = dseries(fullfile('..', 'data', 'dbase_updated.mat'));
dbase.AU_IB_NM_tmp = log(dbase.AU_IB_NM);   % the O-target block is written in logs

% Ranges DERIVED from where every input of this block is observed.
ok       = find(isfinite(dbase.AU_IB_NM.data) & isfinite(dbase.AU_RKB_GAP.data) ...
              & isfinite(dbase.AU_ELS_L.data) & isfinite(dbase.AU_Y_GAP.data));   % §1.-77
rangeOLS = max(dbase.dates(ok(1)), dates('1995Q1')):dbase.dates(ok(end));
rangePAC = (rangeOLS(1)+5):rangeOLS(end);

if isfolder(sprintf('%s/+business_inv', pwd())), rmdir('+business_inv', 's'); end
if isfolder(sprintf('%s/business_inv', pwd())), rmdir('business_inv', 's'); end

dynare('business_inv', 'nopreprocessoroutput', 'notime')

% Target: constant estimated, scale elasticity imposed at 1 (in the .mod). The DEMAND
% ACCELERATOR is a HOST leg (au_binv_ygap) and is estimated by NLS with the rest of the
% host — production puts it there too (§1.-77). ⚠ It loads the CHANGE in the output gap,
% not its level: §1.-78 corrected that, and the correction is what makes the baseline
% usable. See the report block and the host equation in business_inv.mod.
dbase = dyn_ols(dbase, {'AU_BINV_TARGET', 'AU_IB_NM_O'}, {'AU_BINV_TARGET'}, {}, ...
                {{'au_binv_tar_const'}}, rangeOLS);

% Companion pair by SUR. Legitimate here, unlike on the mining block: the O-target's
% growth and the user-cost gap are genuinely different series, so the cross-equation
% residual covariance is nonsingular.
sur(dbase, {'au_ib_nm_o_drift', 'au_ib_nm_o_ar_L1', 'au_rkb_ar_L1'}, ...
    {'AU_IB_NM_O', 'AU_RKB_GAP'}, 'AU_IB_NM_O', true, rangeOLS);

% PAC host by NLS on the composite target.
% The host now error-corrects to the FULL composite target (§1.-74), so the target
% variable itself has to be on the database before NLS — it is an endogenous defined
% by the target equation, so equation.evaluate builds it from the pieces just fitted.
dbase = equation.evaluate(dbase, {'AU_IB_NM_TARGET'});
dbase.res_AU_IB_NM = dseries(nan(dbase.nobs, 1), dbase.dates(1), 'res_AU_IB_NM');
pac.initialize('pac_binv');
pac.update.expectation('pac_binv');
pac.estimate.nls('AU_BINV_PAC', eparams_b, dbase, rangePAC, 'annealing');

try
    pac.print('pac_binv', 'AU_BINV_PAC');
    pacprint_ok = true;
catch ME_print
    pacprint_ok = false;   % expected on a composite target (print_expectations.m:442)
    fprintf('NOTE pac.print failed on the composite target: %s\n', ME_print.message);
end

fid = fopen('business_inv_block_report.txt', 'w');
fprintf(fid, 'dd-twin non-mining business investment — COMPOSITE (Design II) target\n');
fprintf(fid, 'run stamp: %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
fprintf(fid, 'estimation range: target/companion %s..%s, host %s..%s (DERIVED)\n\n', ...
        char(rangeOLS(1)), char(rangeOLS(end)), char(rangePAC(1)), char(rangePAC(end)));
fprintf(fid, 'form: Design II BECAUSE production''s sigma_nm = 0.5366 is LIVE — the target\n');
fprintf(fid, 'carries real gap content, unlike mining (sigma_ibm = 0). §1.-72 per-block ruling.\n\n');
fprintf(fid, 'estimated:\n');
for nm = {'au_binv_tar_const','au_ib_nm_o_drift','au_ib_nm_o_ar_L1', ...
          'au_ecm_pac_binv','au_ib_nm_pac_L1'}
    fprintf(fid, '  %-24s = %+.10f\n', nm{1}, pval(nm{1}));
end
fprintf(fid, '\nperceived companion law (estimated here, NOT cherrypicked — the LIVE AU_RKB_GAP law\n');
fprintf(fid, 'is blocks/financial.mod''s realized one under the SAME parameter name; Check V found\n');
fprintf(fid, 'this line tagging 0.5073 as if live against financial''s 0.2498, §1.-102):\n');
fprintf(fid, '  %-24s = %+.10f   (perceived AR(1) of the user-cost gap, companion only)\n', ...
        'au_rkb_ar_L1', pval('au_rkb_ar_L1'));
fprintf(fid, '\nimposed (disclosed):\n');
fprintf(fid, '  %-24s = %+.10f   (unit scale elasticity on AU_ELS_L)\n', 'au_binv_scale', pval('au_binv_scale'));
fprintf(fid, '\n§1.-77 — THE DEMAND ACCELERATOR MOVED FROM THE TARGET TO THE HOST, and that is\n');
fprintf(fid, 'where production has it. Until §1.-77 the twin had NO output leg in this host and\n');
fprintf(fid, 'its accelerator was smuggled into the O-target as observed GDP; §1.-72 recorded\n');
fprintf(fid, 'that approvingly ("the twin''s response DOES come through the ACCELERATOR").\n');
fprintf(fid, 'Moving the target driver to the trend REMOVED that channel and the monetary\n');
fprintf(fid, 'response collapsed -0.0176%% -> -0.0010%%. The repair is production''s own form:\n');
fprintf(fid, '  dln_ib = b0*(ib_hat(-1)-level(-1)) + b1*d(-1) + b2*d(-2) + pac\n');
fprintf(fid, '           + b3_ib*(yhat_nm_dem(-1) - yhat_nm_dem(-2))/w_qn_nm      au_pac.mod:2231\n');
fprintf(fid, 'with the OUTPUT GAP as a SHORT-RUN HOST leg and the target carrying only the trend\n');
fprintf(fid, 'and the user cost. Trend in the target, actual in the short-run leg — the §1.-76\n');
fprintf(fid, 'rule, now applied to a third block.\n');
fprintf(fid, '  %-24s = %+.10f   (ESTIMATED; production CALIBRATES b3_ib = 0.69 — a\n', 'au_binv_ygap', pval('au_binv_ygap'));
fprintf(fid, '                              comparator, never a wall)\n');
fprintf(fid, '\n⚠⚠⚠ §1.-78 CORRECTS §1.-77 ON THIS LEG''S FORM, AND THE CORRECTION IS LOAD-BEARING.\n');
fprintf(fid, '§1.-77 shipped the LEVEL of the output gap, au_binv_ygap*AU_Y_GAP(-1), and disclosed\n');
fprintf(fid, 'one deviation from production: the LAG. That was the wrong deviation to name.\n');
fprintf(fid, 'Production''s BUSINESS-INVESTMENT host reads the CHANGE in the gap, lagged\n');
fprintf(fid, '(au_pac.mod:2231); its DWELLING host reads a CHANGE contemporaneously (:2185).\n');
fprintf(fid, '§1.-77 took the timing from one host and the object from neither, and shipped a\n');
fprintf(fid, 'LEVEL IN A GROWTH EQUATION — the class production itself retired, in its own words\n');
fprintf(fid, 'at :2185: "in a growth equation a level gap implies a long-run level effect OUTSIDE\n');
fprintf(fid, 'the target". Here it closes a POSITIVE FEEDBACK LOOP through the demand identity.\n');
fprintf(fid, 'MEASURED on the shipped model by parameter override alone, before the change\n');
fprintf(fid, '(T_valid = tot_parking''s own definition — last quarter every demand share stays\n');
fprintf(fid, 'inside [0.5x, 2x] of its launch value):\n');
fprintf(fid, '     import elasticity    accelerator    T_valid\n');
fprintf(fid, '     1.6407  (free)       LEVEL           132\n');
fprintf(fid, '     1.0     (imposed)    LEVEL            34\n');
fprintf(fid, '     1.6407  (free)       OFF             162\n');
fprintf(fid, '     1.0     (imposed)    OFF             163\n');
fprintf(fid, 'Read the last two rows first: WITH THE LOOP CUT THE IMPORT ELASTICITY BARELY\n');
fprintf(fid, 'MATTERS (162 vs 163). The over-unit elasticity was DAMPING an instability this leg\n');
fprintf(fid, 'creates, not causing one — so §1.-77''s attribution of the degenerate baseline to\n');
fprintf(fid, '"the ESTIMATED import elasticity on absorption (1.73)" is REFUTED by measurement.\n');
fprintf(fid, 'The leg now carries (AU_Y_GAP(-1) - AU_Y_GAP(-2)): production''s object at\n');
fprintf(fid, 'production''s lag. A PORT, not a tuning.\n');
fprintf(fid, '  %-24s = %+.10f   (PORTED: = -sigma_nm/100, production sigma_nm = 0.5366; the /100 is\n', ...
        'sigma_nm_w', pval('sigma_nm_w'));
fprintf(fid, '                              the percent/q -> fraction bridge, in ONE place)\n');
fprintf(fid, '\nSUBSTITUTED, disclosed: observed GDP for production''s ln_QN_nm_cyc (de-drifted\n');
fprintf(fid, 'POTENTIAL non-market output) as the scale driver, and a real 10y gap for the real\n');
fprintf(fid, 'WACC. The twin''s target therefore inherits demand cycles production''s does not.\n');
fprintf(fid, '\nminted PAC expectation parameters:\n');
for i = 1:numel(M_.param_names)
    nm = M_.param_names{i};
    if startsWith(nm, 'h_pac_binv') || contains(nm, 'growth_neutrality')
        fprintf(fid, '  %-52s = %+.16f\n', nm, M_.params(i));
    end
end
incp = fullfile('business_inv','model','pac-expectations','pac_binv-expression.inc');
if isfile(incp), fprintf(fid, '\nunrolled PAC expectation:\n%s\n', fileread(incp)); end
fprintf(fid, '\npac.print on the composite target succeeded: %s\n', string(pacprint_ok));
fprintf(fid, '\n§1.-77 — THE SCALE DRIVER IS NOW POTENTIAL OUTPUT, NOT OBSERVED GDP. Production''s\n');
fprintf(fid, 'live target is ib_hat = rho*ib_hat(-1) + (1-rho)*(ln_QN_nm_cyc(-1) -\n');
fprintf(fid, 'sigma_nm*rKB_hat(-1)) (au_pac.mod:2147), and ln_QN_nm_cyc is DE-DRIFTED NON-MINING\n');
fprintf(fid, 'POTENTIAL OUTPUT. With observed GDP here the twin had NO channel by which a\n');
fprintf(fid, 'supply-side shift could reach demand — which is exactly why its NAIRU-shock\n');
fprintf(fid, 'response was wrong-signed on all seven certified legs at §1.-76.\n');
fprintf(fid, '⚠⚠ THIS PORTS THE EQUATION, AND THE EQUATION AND ITS COMMENT DISAGREE IN\n');
fprintf(fid, 'PRODUCTION. au_pac.mod:2489 says ib_hat "keys off THIS (exogenous) instead of\n');
fprintf(fid, 'potential, so capital can''t chase its own output contribution -> the deepening\n');
fprintf(fid, 'loop is broken". The equation at :2147 keys off the CAPITAL-INCLUSIVE potential\n');
fprintf(fid, '(dln_y_star_nm carries alpha_nm*dln_k_nm, :2425) and the loop closes through\n');
fprintf(fid, 'dln_k_nm <- dln_k <- dln_ib. The compiled model is authoritative for model state\n');
fprintf(fid, 'and prose never is, so the twin follows the equation. FLAGGED for the principal\n');
fprintf(fid, 'in register §1.-77 as a PRODUCTION READING; nothing in dynare/ was touched.\n');
fprintf(fid, 'The consequence is arithmetic: long-run desired capital solves\n');
fprintf(fid, 'k = leff - sigma_nm*rKB/(1-alpha_nm), so the USER-COST elasticity is\n');
fprintf(fid, '0.5366/0.65 = 0.8255 rather than sigma_nm = 0.5366 — a 53.8%% amplification.\n');
fprintf(fid, 'The labour-supply elasticity is 1 either way, so the BGP is unaffected.\n');
fprintf(fid, '\nBUSINESS INV BLOCK: ESTIMATED\n');
fclose(fid);

% AU_RKB_GAP is NOT cherrypicked here any more (§1.-74 Phase A): its REALIZED law now
% lives in blocks/financial.mod, tied to the twin's term structure, which is what makes
% the investment rate channel live. What stays in this file is the agents' PERCEIVED
% AR(1) — the same belief/realized split the policy block makes for AU_I_GAP.
% ⚠ THE COMPOSITE TARGET'S OWN EQUATION MUST BE CHERRYPICKED EXPLICITLY (§1.-74).
% The pe_* component auxiliaries come across automatically with the host, but the
% target equation does not — and since the host now error-corrects to the target
% variable, omitting it leaves the joint model DECLARING that variable with no
% equation to define it.
cherrypick('business_inv', fullfile('..', 'simulation', 'estimation', 'business_inv'), ...
    {'AU_BINV_PAC', 'AU_BINV_TARGET', 'AU_IB_NM_TARGET'}, false);

dbase.save(fullfile('..', 'data', 'dbase_updated'), 'mat');
fprintf('business_inv block: estimated, cherrypicked\n');
type('business_inv_block_report.txt');
