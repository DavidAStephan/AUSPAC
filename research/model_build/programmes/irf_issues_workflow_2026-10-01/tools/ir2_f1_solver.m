function ir2_f1_solver()
% ir2_f1_solver -- IR2.F1 (F2): the backward solver at real launches. For each T0 launch (AUSPAC_LAUNCH, the record model and calibration),
% simulate the no-shock R0 baseline with Dynare's default solve_algo and with each alternative; record errorcode/message (the Newton shim
% on the path surfaces the real message) and, where the default and an alternative both converge, the max |difference| of the paths.
% Includes two CONTROL launches that converge (2015Q4, 2026Q2), on which a fallback must be bit-identical. Writes evidence/ir2/F1/ only.
% CWD: auspac/model. Judge by solver_log.txt's last line 'IR2.F1: DONE'.
% 2026-10-06 correction: simul_backward_model does NOT throw on a Newton failure -- it prints 'Newton failed' and returns NaN from that
% period on -- and MATLAB's max() omits NaN, so the first version scored NaN paths 'ok, diff 0'. A run is now 'ok' only if the whole
% forecast block is finite; the failing period is read from the captured text. The first version's grid is kept as *_v1_nanblind.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'ir2_f1_solver: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity'));
here = fileparts(mfilename('fullpath')); addpath(fullfile(here, 'newton_shim'));
od = fullfile(here, '..', 'evidence', 'ir2', 'F1'); if ~isfolder(od), mkdir(od); end
fl = fopen(fullfile(od, 'solver_log.txt'), 'w'); c1 = onCleanup(@() fclose(fl));
fc = fopen(fullfile(od, 'solver_grid.csv'), 'w'); c2 = onCleanup(@() fclose(fc));
fprintf(fc, 'origin,solve_algo,status,n_nonfinite,first_failed_period,max_abs_diff_vs_default,seconds\n');
global M_ options_ %#ok<GVMIS,NUSED>
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
alg0 = options_.solve_algo;
fprintf(fl, 'ir2_f1_solver | %s | default solve_algo %d\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), alg0);
ORIG = {'2010Q3', '2011Q1', '2020Q3', '2020Q4', '2023Q1', '2015Q4', '2026Q2'};
ALGS = [alg0, 0, 2, 3, 9, 14];
H = 40;   % the forecast evaluation's own horizon and launch options (forecast_eval_origin.m:15, :47); an H = 12 default-options run reproduced nothing (solver_log_H12_defaults.txt)
c0 = onCleanup(@() setenv('AUSPAC_LAUNCH', ''));
for io = 1:numel(ORIG)
    if strcmp(ORIG{io}, '2026Q2'), setenv('AUSPAC_LAUNCH', ''); else, setenv('AUSPAC_LAUNCH', ORIG{io}); end
    try
        [~, init, innov0, ~, last] = evalc_tb(H);
    catch err
        fprintf(fl, '\n== %s: auspac_baseline FAILED: %s\n', ORIG{io}, err.message); fprintf(fc, '%s,NA,BASELINE_FAILED,,\n', ORIG{io}); continue
    end
    ref = [];
    for ia = 1:numel(ALGS)
        options_.solve_algo = ALGS(ia); t0 = tic;
        try
            [txt, s] = evalc_sim(init, H, innov0);
            X = s.data(end-H+1:end, :); nbad = nnz(~isfinite(X));
            fp = regexp(txt, 'Newton failed in period (\S+)', 'tokens', 'once'); if isempty(fp), fp = {''}; end
            if nbad == 0
                if ia == 1, ref = X; dd = 0; elseif isempty(ref), dd = NaN; else, dd = max(abs(X(:) - ref(:)), [], 'includenan'); end
                st = 'ok';
            else, dd = NaN; st = 'NEWTON_FAILED'; if ia == 1, ref = []; end
            end
            fprintf(fc, '%s,%d,%s,%d,%s,%.3e,%.1f\n', ORIG{io}, ALGS(ia), st, nbad, fp{1}, dd, toc(t0));
            fprintf(fl, '%s solve_algo %2d: %s (nonfinite %d, first failed %s), max|diff vs default| %.3e\n', ORIG{io}, ALGS(ia), st, nbad, fp{1}, dd);
            em = regexp(txt, 'errorcode=\d+ in period \d+', 'match', 'once'); if ~isempty(em), fprintf(fl, '      %s\n', em); end
        catch err
            msg = regexprep(err.message, '\s+', ' ');
            fprintf(fc, '%s,%d,ERROR,,,,%.1f\n', ORIG{io}, ALGS(ia), toc(t0));
            fprintf(fl, '%s solve_algo %2d: ERROR -- %s\n', ORIG{io}, ALGS(ia), msg(1:min(end, 300)));
        end
    end
    options_.solve_algo = alg0;
end
fprintf(fl, '\nIR2.F1: DONE\n');
end

function varargout = evalc_tb(H)
txt = evalc('[o1, o2, o3, o4] = auspac_baseline(H, struct(''res_carry'', ''rebase'', ''trend'', true));'); %#ok<NASGU>
varargout = {txt, o1, o2, o3, o4};
end

function varargout = evalc_sim(init, H, innov0)
txt = evalc('s = simul_backward_model(init, H, innov0);');
varargout = {txt, s};
end
