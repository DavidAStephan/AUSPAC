function report_hac_tstats()
%REPORT_HAC_TSTATS  Deep-review M7.5: Newey-West HAC vs classical t-stats.
%
%   Re-runs the KEY pac_blocks regressions' INFERENCE with Newey-West
%   (Bartlett-kernel) HAC standard errors, lag truncation L =
%   floor(4*(N/100)^(2/9)), and writes a classical-vs-HAC comparison to
%   data/pac_blocks/results_hac_tstats.txt.
%
%   Mechanics: each covered estimator has a gated dump (env var
%   AUSPAC_HAC_DUMP) that saves its FINAL design matrix + LHS right after the
%   final OLS. This function sets the env var, re-runs each estimator
%   in-process, loads the dump, and recomputes the same OLS via
%   pac_helpers/ols_full(X, y, L) — so the coefficients are identical to the
%   production output by construction and ONLY the SEs/t-stats are added.
%   Estimated VALUES are never changed. All results_*.{mat,txt} files the
%   estimators overwrite are snapshotted first and RESTORED afterwards
%   (onCleanup-guarded), so the committed outputs stay bit-identical.
%
%   Headline coefficients covered (M7.5 list): b0_c (consumption ECM speed),
%   b0_n/b1_n (employment), b0_ih/b1_ih (housing), b0_x/b1_x (exports),
%   b0_pQ (VA-price), and the wage-Phillips slack slope kappa_w (+lambda_w),
%   the latter on the UNCONSTRAINED wage OLS (classical/HAC inference does
%   not apply where the QP constraints bind).
%
%   Caveat carried from ols_full: the HAC meat treats the NaN-dropped rows as
%   time-contiguous (true here: NaNs are sample-edge lags/diffs only). SEs on
%   generated regressors (HP-1600 gaps, first-stage PV terms) remain
%   first-stage-uncertainty-blind; HAC fixes serial correlation only.

here    = fileparts(mfilename('fullpath'));         % .../data/pac_blocks
datadir = fileparts(here);                           % .../data
addpath(fullfile(datadir, 'pac_helpers'));

% {estimator script, dump file, results basename to protect, headline {col, model param, sign}}
jobs = { ...
  'estimate_pac_consumption',           'hac_dump_consumption.mat',   'results_consumption', ...
      {{2,'b0_c',  1}}; ...
  'estimate_pac_employment',            'hac_dump_employment.mat',    'results_employment', ...
      {{2,'b0_n',  1}, {3,'b1_n',  1}}; ...
  'estimate_pac_housing_inv',           'hac_dump_housing_inv.mat',   'results_housing_inv', ...
      {{2,'b0_ih', 1}, {3,'b1_ih', 1}}; ...
  'estimate_trade_exports',             'hac_dump_exports.mat',       'results_exports', ...
      {{2,'b0_x', -1}, {5,'b1_x',  1}}; ...
  'estimate_pac_va_price',              'hac_dump_va_price.mat',      'results_va_price', ...
      {{2,'b0_pQ', 1}}; ...
  'estimate_wage_phillips_constrained', 'hac_dump_wage_phillips.mat', 'results_wage_phillips_constrained', ...
      {{1,'lambda_w', 1}, {3,'kappa_w (slack slope)', 1}} ...
};

% --- snapshot every results file the estimators will overwrite; guarantee restore ---------
bakdir = fullfile(tempdir, ['auspac_hac_bak_' char(datetime('now','Format','yyyyMMddHHmmss'))]);
mkdir(bakdir);
for j = 1:size(jobs,1)
    for ext = {'.txt', '.mat'}
        f = fullfile(here, [jobs{j,3} ext{1}]);
        if exist(f, 'file'), copyfile(f, fullfile(bakdir, [jobs{j,3} ext{1}])); end
    end
end
dumps   = cellfun(@(d) fullfile(here, d), jobs(:,2), 'UniformOutput', false);
cleanup = onCleanup(@() local_restore(bakdir, here, jobs, dumps)); %#ok<NASGU>

setenv('AUSPAC_HAC_DUMP', '1');

L_txt = {};
L_txt{end+1} = 'HAC (Newey-West, Bartlett kernel) vs CLASSICAL t-stats — deep-review M7.5';
L_txt{end+1} = sprintf('Generated %s by report_hac_tstats.m', char(datetime('now')));
L_txt{end+1} = 'Lag truncation L = floor(4*(N/100)^(2/9)) per regression. Coefficients are the';
L_txt{end+1} = 'production values (final-iteration OLS re-solved on the dumped X/y; identical by';
L_txt{end+1} = 'construction). HAC V = n/(n-k) (X''X)^-1 [G0 + sum w_l (G_l+G_l'')] (X''X)^-1.';
L_txt{end+1} = 'NOTE: HAC fixes serial correlation only; generated-regressor (HP gaps, PV terms)';
L_txt{end+1} = 'first-stage uncertainty is still unaccounted for in BOTH columns.';
L_txt{end+1} = '';

head = {};                                           % headline summary rows

for j = 1:size(jobs,1)
    script = jobs{j,1};
    fprintf('\n=== [%d/%d] re-running %s for the HAC dump ===\n', j, size(jobs,1), script);
    run_isolated(fullfile(here, [script '.m']));

    dumpf = fullfile(here, jobs{j,2});
    assert(exist(dumpf, 'file') == 2, 'HAC dump not produced: %s', dumpf);
    D  = load(dumpf);
    R0 = ols_full(D.X, D.y);                         % classical (gets N after NaN drop)
    L  = floor(4 * (R0.n/100)^(2/9));
    R  = ols_full(D.X, D.y, L);

    L_txt{end+1} = repmat('-', 1, 100); %#ok<AGROW>
    L_txt{end+1} = sprintf('%s  [%s]', D.block, script); %#ok<AGROW>
    L_txt{end+1} = sprintf('N = %d, k = %d, NW lags = %d', R.n, R.k, L); %#ok<AGROW>
    L_txt{end+1} = sprintf('%-32s %10s %10s %8s %10s %8s %9s', ...
        'regressor', 'coef', 'se(cl)', 't(cl)', 'se(NW)', 't(NW)', 'seNW/cl'); %#ok<AGROW>
    for c = 1:R.k
        L_txt{end+1} = sprintf('%-32s %10.4f %10.4f %8.2f %10.4f %8.2f %9.2f', ...
            D.names{c}, R.b(c), R.se(c), R.tstat(c), R.se_nw(c), R.tstat_nw(c), ...
            R.se_nw(c)/R.se(c)); %#ok<AGROW>
    end
    for h = 1:numel(jobs{j,4})
        spec = jobs{j,4}{h};                          % {col, param, sign}
        c = spec{1}; sgn = spec{3};
        head(end+1, :) = {spec{2}, sgn*R.b(c), R.se(c), sgn*R.tstat(c), ...
                          R.se_nw(c), sgn*R.tstat_nw(c), L, R.n}; %#ok<AGROW>
    end
end

L_txt{end+1} = repmat('=', 1, 100);
L_txt{end+1} = 'HEADLINE SUMMARY (model-parameter names; sign convention as in au_pac.mod)';
L_txt{end+1} = sprintf('%-24s %10s %10s %8s %10s %8s %6s %5s   %s', ...
    'param', 'coef', 'se(cl)', 't(cl)', 'se(NW)', 't(NW)', 'NWlag', 'N', 'flag');
for h = 1:size(head,1)
    tcl = head{h,4}; tnw = head{h,6};
    if abs(tcl) >= 1.96 && abs(tnw) < 1.96
        flag = '<- loses 5% significance under HAC';
    elseif abs(tnw) < abs(tcl)
        flag = '';
    else
        flag = '(HAC tighter)';
    end
    L_txt{end+1} = sprintf('%-24s %10.4f %10.4f %8.2f %10.4f %8.2f %6d %5d   %s', ...
        head{h,1}, head{h,2}, head{h,3}, tcl, head{h,5}, tnw, head{h,7}, head{h,8}, flag); %#ok<AGROW>
end

txt = strjoin(L_txt, newline);
fid = fopen(fullfile(here, 'results_hac_tstats.txt'), 'w');
fprintf(fid, '%s\n', txt);
fclose(fid);
fprintf('\n%s\n\nWrote %s\n', txt, fullfile(here, 'results_hac_tstats.txt'));
end

function run_isolated(script_path)
% Runs an estimator script in THIS function's workspace so its `clear`/`clc`
% cannot touch the caller's loop state.
run(script_path);
end

function local_restore(bakdir, here, jobs, dumps)
setenv('AUSPAC_HAC_DUMP', '');                       % un-gate the dumps
for j = 1:size(jobs,1)
    for ext = {'.txt', '.mat'}
        b = fullfile(bakdir, [jobs{j,3} ext{1}]);
        if exist(b, 'file'), copyfile(b, fullfile(here, [jobs{j,3} ext{1}])); end
    end
end
for d = 1:numel(dumps)
    if exist(dumps{d}, 'file'), delete(dumps{d}); end
end
fprintf('pre-run results files RESTORED; HAC dumps deleted.\n');
end
