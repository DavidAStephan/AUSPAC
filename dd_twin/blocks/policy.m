% dd-twin policy block estimation (register §1.-70 Step 2). Runs with CWD =
% dd_twin/blocks/. Estimates the realized policy-rate law by dyn_ols on the twin's
% bridge and cherrypicks it to ../simulation/estimation/policy/ so AU_I_GAP becomes
% ENDOGENOUS in the joint model — without that the monetary experiment has nothing
% to propagate through.
% Reads ../data/dbase_updated.mat (written by the consumption block), so it runs
% AFTER consumption and leaves dbase_updated in place for the gate.

dbase = dseries(fullfile('..', 'data', 'dbase_updated.mat'));
dbase.AU_I_GAP_LAG = dbase.AU_I_GAP.lag(1);   % the AR(2) pair's lag state

rangeOLS = dates('1995Q1'):dates('2026Q1');

if isfolder(sprintf('%s/+policy', pwd())), rmdir('+policy', 's'); end
if isfolder(sprintf('%s/policy', pwd())), rmdir('policy', 's'); end

dynare('policy', 'nopreprocessoroutput', 'notime')

dyn_ols(dbase, {}, {'AU_I_GAP_RULE'}, {}, {{'au_i_gap_rule_L1', 'au_i_gap_rule_L2'}}, rangeOLS);

fid = fopen('policy_block_report.txt', 'w');
fprintf(fid, 'dd-twin policy block — REALIZED policy-rate process (Step 2 minimal addition)\n');
fprintf(fid, 'run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
fprintf(fid, 'estimated (dyn_ols, %s..%s):\n', char(rangeOLS(1)), char(rangeOLS(end)));
fprintf(fid, '  au_i_gap_rule_L1             = %+.10f   (production belief a1_i = 0.93)\n', pval('au_i_gap_rule_L1'));
fprintf(fid, '  au_i_gap_rule_L2             = %+.10f   (production belief a2_i = 0.00)\n', pval('au_i_gap_rule_L2'));
fprintf(fid, '\nDISCLOSED: this is a reduced-form AR(2), NOT a Taylor rule. The twin has no\n');
fprintf(fid, 'output gap, inflation or unemployment for a rule to respond to yet. Production''s\n');
fprintf(fid, 'live rule reacts to the downturn a tightening causes and so DAMPS the response;\n');
fprintf(fid, 'the twin''s does not. That is a missing-block difference, not a form change.\n');
fprintf(fid, '\nPOLICY BLOCK: ESTIMATED\n');
fclose(fid);

cherrypick('policy', fullfile('..', 'simulation', 'estimation', 'policy'), ...
    {'AU_I_GAP_RULE', 'AU_I_GAP_LAG'}, false);

dbase.save(fullfile('..', 'data', 'dbase_updated'), 'mat');

fprintf('policy block: estimated, cherrypicked\n');
type('policy_block_report.txt');
