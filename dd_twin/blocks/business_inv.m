% dd-twin non-mining business investment block estimation (register §1.-70 Step 4).
% Runs with CWD = dd_twin/blocks/, after consumption and mining. Cherrypicks to
% ../simulation/estimation/business_inv/ and re-saves dbase_updated.
% RNG seeded: pac.estimate.nls 'annealing' is stochastic.

rng(20260820, 'twister');

dbase = dseries(fullfile('..', 'data', 'dbase_updated.mat'));
dbase.AU_IB_NM_tmp = log(dbase.AU_IB_NM);   % the O-target block is written in logs

% Ranges DERIVED from where every input of this block is observed.
ok       = find(isfinite(dbase.AU_IB_NM.data) & isfinite(dbase.AU_RKB_GAP.data) ...
              & isfinite(dbase.AU_YER.data));
rangeOLS = max(dbase.dates(ok(1)), dates('1995Q1')):dbase.dates(ok(end));
rangePAC = (rangeOLS(1)+5):rangeOLS(end);

if isfolder(sprintf('%s/+business_inv', pwd())), rmdir('+business_inv', 's'); end
if isfolder(sprintf('%s/business_inv', pwd())), rmdir('business_inv', 's'); end

dynare('business_inv', 'nopreprocessoroutput', 'notime')

% Target: constant estimated, accelerator elasticity imposed at 1 (in the .mod).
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
for nm = {'au_binv_tar_const','au_ib_nm_o_drift','au_ib_nm_o_ar_L1','au_rkb_ar_L1', ...
          'au_ecm_pac_binv','au_ib_nm_pac_L1'}
    fprintf(fid, '  %-24s = %+.10f\n', nm{1}, pval(nm{1}));
end
fprintf(fid, '\nimposed (disclosed):\n');
fprintf(fid, '  %-24s = %+.10f   (unit CES accelerator elasticity)\n', 'au_binv_scale', pval('au_binv_scale'));
fprintf(fid, '  %-24s = %+.10f   (= -sigma_nm/100, production sigma_nm = 0.5366; the /100 is\n', ...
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
