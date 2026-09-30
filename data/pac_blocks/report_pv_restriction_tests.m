function report_pv_restriction_tests()
%REPORT_PV_RESTRICTION_TESTS  Audit C1 (2026-07-11): free-coefficient test of
%the structural +1 PV-coefficient restriction, for all five live PAC blocks
%listed in the paper's Table 3.3 (03-methodology.md).
%
%   The paper's central empirical warrant for the PAC framework is "the +1
%   PV-coefficient restriction was tested for all five blocks; four pass"
%   (03-methodology.md Table 3.3). No estimator in the repo actually ran that
%   test: every block imposes +1 BY SUBTRACTION (the PV forcing term is
%   subtracted from the LHS before OLS), and even the NLS/Dynare cross-check
%   hardcodes the coefficient (nls/nls_consumption.mod, cpv2_c = 1.0).
%
%   This driver re-runs each of the five block estimators with the
%   AUSPAC_PV_DUMP env var set, which makes each estimator additionally save
%   its final-iteration restricted design (X, LHS) plus the structural PV
%   term subtracted from the LHS. It then calls
%   pac_helpers/pv_restriction_test.m on each dump to free that one
%   coefficient and run a Wald/HAC-Wald/nested-F test of H0: coef = 1, and
%   writes a consolidated report.
%
%   Mechanics mirror report_hac_tstats.m exactly: results_*.{mat,txt} files
%   the estimators would overwrite are snapshotted first and RESTORED
%   afterwards (onCleanup-guarded), so the committed restricted point
%   estimates/pins are bit-unchanged by running this report. The pv_dump_*.mat
%   scratch files are deleted afterwards too.
%
%   Output: data/pac_blocks/results_pv_restriction_test.txt AND (repo
%   convention for cross-cutting audit reports) archive/pv_restriction_test_report.txt
%   -- identical content, two locations for discoverability next to both the
%   estimator-side (data/pac_blocks/results_hac_tstats.txt) and model-side
%   (archive/check_moments_report.txt) report families.

here    = fileparts(mfilename('fullpath'));          % .../data/pac_blocks
datadir = fileparts(here);                            % .../data
rootdir = fileparts(datadir);                          % repo root
addpath(fullfile(datadir, 'pac_helpers'));

% {estimator script, dump file, results basename(s) to protect}
jobs = { ...
  'estimate_pac_va_price',       'pv_dump_va_price.mat',       {'results_va_price'}; ...
  'estimate_pac_consumption',    'pv_dump_consumption.mat',    {'results_consumption'}; ...
  'estimate_pac_business_inv_nm','pv_dump_business_inv_nm.mat',{'results_business_inv_nm'}; ...
  'estimate_pac_housing_inv',    'pv_dump_housing_inv.mat',    {'results_housing_inv'}; ...
  'estimate_pac_employment',     'pv_dump_employment.mat',     {'results_employment'} ...
};

% --- snapshot every results file the estimators will overwrite; guarantee restore ---------
bakdir = fullfile(tempdir, ['auspac_pvtest_bak_' char(datetime('now','Format','yyyyMMddHHmmss'))]);
mkdir(bakdir);
for j = 1:size(jobs,1)
    for b = 1:numel(jobs{j,3})
        for ext = {'.txt', '.mat'}
            f = fullfile(here, [jobs{j,3}{b} ext{1}]);
            if exist(f, 'file'), copyfile(f, fullfile(bakdir, [jobs{j,3}{b} ext{1}])); end
        end
    end
end
dumps   = cellfun(@(d) fullfile(here, d), jobs(:,2), 'UniformOutput', false);
cleanup = onCleanup(@() local_restore(bakdir, here, jobs, dumps)); %#ok<NASGU>

setenv('AUSPAC_PV_DUMP', '1');

L_txt = {};
L_txt{end+1} = '+1 PV-coefficient restriction test — audit finding C1 (2026-07-11)';
L_txt{end+1} = sprintf('Generated %s by report_pv_restriction_tests.m', char(datetime('now')));
L_txt{end+1} = '';
L_txt{end+1} = 'Every PAC block imposes its theoretical present-value forcing-term coefficient at';
L_txt{end+1} = 'exactly +1 BY SUBTRACTION (LHS = dep.var - PV_term - other imposed terms) before';
L_txt{end+1} = 'running OLS on the remaining free regressors. This is algebraically equivalent to';
L_txt{end+1} = 'constraining the coefficient on PV_term to 1 in a regression of the ORIGINAL';
L_txt{end+1} = 'dependent variable on [free regressors, PV_term]. This report undoes ONLY that one';
L_txt{end+1} = 'subtraction per block (every other imposed structural term -- growth-neutrality';
L_txt{end+1} = 'derived coefficients, trend/user-cost PV legs -- stays imposed exactly as in the';
L_txt{end+1} = 'production spec), re-estimates with PV_term free, and tests H0: coef = 1 via a';
L_txt{end+1} = 'classical Wald test, a Newey-West HAC Wald test (Bartlett kernel,';
L_txt{end+1} = 'L = floor(4*(n/100)^(2/9))), and a nested F-test against the restricted RSS.';
L_txt{end+1} = 'PURE DIAGNOSTIC: does not alter any committed coefficient, pin, or .mod parameter.';
L_txt{end+1} = '';

results = {};

for j = 1:size(jobs,1)
    script = jobs{j,1};
    fprintf('\n=== [%d/%d] re-running %s for the PV-restriction dump ===\n', j, size(jobs,1), script);
    run_isolated(fullfile(here, [script '.m']));

    dumpf = fullfile(here, jobs{j,2});
    assert(exist(dumpf, 'file') == 2, 'PV-restriction dump not produced: %s', dumpf);
    D = load(dumpf);
    R = pv_restriction_test(D.X, D.LHS_restricted, D.PV_term, D.pv_name, D.block);
    results{end+1} = R; %#ok<AGROW>

    L_txt{end+1} = repmat('-', 1, 100); %#ok<AGROW>
    L_txt{end+1} = sprintf('%s  [%s]', R.block, script); %#ok<AGROW>
    L_txt{end+1} = sprintf('Free regressor tested: %s (production spec imposes coef = +1 by subtraction)', R.pv_name); %#ok<AGROW>
    L_txt{end+1} = sprintf('N = %d, k(unrestricted) = %d', R.n, R.k_u); %#ok<AGROW>
    L_txt{end+1} = sprintf('  free coefficient        = %10.4f', R.coef); %#ok<AGROW>
    L_txt{end+1} = sprintf('  classical SE             = %10.4f   t(vs 1) = %7.2f   p = %.4f', R.se_cl, R.t_cl_vs1, R.p_cl); %#ok<AGROW>
    L_txt{end+1} = sprintf('  HAC (NW, L=%-2d) SE       = %10.4f   t(vs 1) = %7.2f   p = %.4f', R.nw_lags, R.se_nw, R.t_nw_vs1, R.p_nw); %#ok<AGROW>
    L_txt{end+1} = sprintf('  Wald chi2(1, classical)  = %10.4f   p = %.4f', R.wald_chi2_cl, R.p_wald_cl); %#ok<AGROW>
    L_txt{end+1} = sprintf('  Nested F(1,%d)           = %10.4f   p = %.4f   (RSS_r=%.4f, RSS_u=%.4f)', ...
        R.n - R.k_u, R.F_stat, R.p_F, R.rss_r, R.rss_u); %#ok<AGROW>
    if R.weak_id
        weak_msg = '  <- WEAK IDENTIFICATION: freed coefficient poorly pinned down by AU data, treat verdict as low-power';
    else
        weak_msg = '';
    end
    L_txt{end+1} = sprintf('  R^2(PV_term ~ other regressors) = %.4f, coef 95%% CI(NW) = [%.2f, %.2f]%s', ...
        R.r2_pv_on_X, R.coef - R.ci95_halfwidth_nw, R.coef + R.ci95_halfwidth_nw, weak_msg); %#ok<AGROW>
    L_txt{end+1} = sprintf('  VERDICT (5%%): %s', R.verdict); %#ok<AGROW>
    L_txt{end+1} = ''; %#ok<AGROW>
end

L_txt{end+1} = repmat('=', 1, 100);
L_txt{end+1} = 'HEADLINE SUMMARY vs paper Table 3.3 ("Four of five pass" claim)';
L_txt{end+1} = sprintf('%-40s %10s %10s %8s %8s %8s   %s', 'block', 'coef', 'se(NW)', 't(NW)', 'p(NW)', 'N', 'verdict (5%, HAC)');
n_pass = 0; n_weak = 0;
for r = 1:numel(results)
    R = results{r};
    if R.reject_5pct_nw
        v = 'REJECTS +1';
    else
        v = 'passes (fails to reject +1)';
        n_pass = n_pass + 1;
        if R.weak_id, n_weak = n_weak + 1; end
    end
    if R.weak_id
        v = [v ' [WEAK ID, R2=' sprintf('%.2f', R.r2_pv_on_X) ']']; %#ok<AGROW>
    end
    L_txt{end+1} = sprintf('%-40s %10.4f %10.4f %8.2f %8.4f %8d   %s', ...
        R.block, R.coef, R.se_nw, R.t_nw_vs1, R.p_nw, R.n, v); %#ok<AGROW>
end
L_txt{end+1} = '';
L_txt{end+1} = sprintf('%d of %d blocks fail to reject the +1 restriction at 5%% (HAC); %d of those %d are weakly', ...
    n_pass, numel(results), n_weak, n_pass);
L_txt{end+1} = 'identified (either R^2(PV_term ~ other regressors) > 0.90, i.e. collinear with the rest of';
L_txt{end+1} = 'the design, OR the freed coefficient''s own 95% HAC CI has half-width > 10, i.e. the';
L_txt{end+1} = 'PV_term itself carries almost no identifying variation -- e.g. a block whose converged';
L_txt{end+1} = 'discount chi sits at/near its lower clamp) -- a non-rejection there is low statistical';
L_txt{end+1} = 'power, not confirmatory evidence for +1.';
L_txt{end+1} = 'Table 3.3 (03-methodology.md) claims "Four of five pass" (all but business investment).';
L_txt{end+1} = 'Compare the count above to that claim; see report header for methodology, and';
L_txt{end+1} = 'pac_helpers/pv_restriction_test.m for the exact nested-test construction.';

txt = strjoin(L_txt, newline);
out1 = fullfile(here, 'results_pv_restriction_test.txt');
out2 = fullfile(rootdir, 'archive', 'pv_restriction_test_report.txt');
fid = fopen(out1, 'w'); fprintf(fid, '%s\n', txt); fclose(fid);
fid = fopen(out2, 'w'); fprintf(fid, '%s\n', txt); fclose(fid);
fprintf('\n%s\n\nWrote %s\nWrote %s\n', txt, out1, out2);
end

function run_isolated(script_path)
% Runs an estimator script in THIS function's workspace so its `clear`/`clc`
% cannot touch the caller's loop state.
run(script_path);
end

function local_restore(bakdir, here, jobs, dumps)
setenv('AUSPAC_PV_DUMP', '');                        % un-gate the dumps
for j = 1:size(jobs,1)
    for b = 1:numel(jobs{j,3})
        for ext = {'.txt', '.mat'}
            f = fullfile(bakdir, [jobs{j,3}{b} ext{1}]);
            if exist(f, 'file'), copyfile(f, fullfile(here, [jobs{j,3}{b} ext{1}])); end
        end
    end
end
for d = 1:numel(dumps)
    if exist(dumps{d}, 'file'), delete(dumps{d}); end
end
fprintf('pre-run results files RESTORED; PV-restriction dumps deleted.\n');
end
