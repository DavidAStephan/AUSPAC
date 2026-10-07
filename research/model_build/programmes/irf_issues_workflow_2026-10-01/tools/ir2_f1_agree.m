function ir2_f1_agree()
% ir2_f1_agree -- IR2.F1 (F2) fallback measurements, DIAGNOSIS ONLY. At each T0 launch (H = 40, rebase/trend, the evaluation's recipe):
%  (1) every solve_algo, scored FINITE-ONLY (simul_backward_model does not throw on a Newton failure once the shim is on the path);
%  (2) agreement with the reference solver (default 4 where it converges, else 9) on the four scored variables (log AU_YER, log AU_PQ:
%      log points x100; AU_U, AU_I_AU: their own units) and scale-relative over every variable, |x - ref| / max(1, |ref|);
%  (3) candidate (b): solve_algo 4 with looser and tighter dynatol at the failing launches.
% 2026-10-06 v2: the reference tolerances are read from options_ AFTER auspac_baseline (which sets dynatol 1e-9/1e-12, maxit 200,
% auspac_baseline.m:83-85); v1 (agree_*_v1_tol1e-5.*) reset to the bare .mod defaults 1e-5/1e-5 after every case, a confound.
% Writes evidence/ir2/F1/agree.csv and agree_log.txt (last line 'IR2.F1 AGREE: DONE'). CWD: auspac/model.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'ir2_f1_agree: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity'));
here = fileparts(mfilename('fullpath')); addpath(fullfile(here, 'newton_shim'));
od = fullfile(here, '..', 'evidence', 'ir2', 'F1');
fl = fopen(fullfile(od, 'agree_log.txt'), 'w'); c1 = onCleanup(@() fclose(fl));
fc = fopen(fullfile(od, 'agree.csv'), 'w'); c2 = onCleanup(@() fclose(fc));
fprintf(fc, 'origin,case,solve_algo,dynatol_f,dynatol_x,status,first_failed,ref,d_logYER_x100,d_logPQ_x100,d_U,d_I_AU,d_rel_all,worst_var\n');
global M_ options_ %#ok<GVMIS,NUSED>
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
alg0 = options_.solve_algo;
fprintf(fl, 'ir2_f1_agree v2 | %s | bare .mod defaults: solve_algo %d dynatol.f %g dynatol.x %g maxit %d\n', ...
        char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), alg0, options_.dynatol.f, options_.dynatol.x, options_.simul.maxit);
ORIG = {'2010Q3', '2011Q1', '2020Q3', '2020Q4', '2023Q1', '2015Q4', '2026Q2'};
H = 40; c0 = onCleanup(@() setenv('AUSPAC_LAUNCH', ''));
for io = 1:numel(ORIG)
    if strcmp(ORIG{io}, '2026Q2'), setenv('AUSPAC_LAUNCH', ''); else, setenv('AUSPAC_LAUNCH', ORIG{io}); end
    evalc('[init, innov0, ~, last] = auspac_baseline(H, struct(''res_carry'', ''rebase'', ''trend'', true));');
    f0 = options_.dynatol.f; x0 = options_.dynatol.x;   % auspac_baseline's production setting
    if io == 1, fprintf(fl, 'after auspac_baseline: dynatol.f %g dynatol.x %g maxit %d (the reference for every case)\n', f0, x0, options_.simul.maxit); end
    CASES = {'algo', 4, f0, x0; 'algo', 9, f0, x0; 'algo', 2, f0, x0; 'algo', 0, f0, x0; 'algo', 3, f0, x0; 'algo', 14, f0, x0; ...
             'tol', 4, 1e-5, 1e-5; 'tol', 4, 1e-7, 1e-9; 'tol', 4, 1e-11, 1e-14};
    S = cell(size(CASES, 1), 1); ok = false(size(S)); fp = repmat({''}, size(S));
    for ic = 1:size(CASES, 1)
        options_.solve_algo = CASES{ic, 2}; options_.dynatol.f = CASES{ic, 3}; options_.dynatol.x = CASES{ic, 4};
        try
            txt = evalc('s = simul_backward_model(init, H, innov0);');
            S{ic} = s; ok(ic) = all(isfinite(s.data(end-H+1:end, :)), 'all');
            t = regexp(txt, 'Newton failed in period (\S+)', 'tokens', 'once'); if ~isempty(t), fp{ic} = t{1}; end
        catch err
            fp{ic} = ['THROW ' strtok(err.message, newline)];
        end
        options_.solve_algo = alg0; options_.dynatol.f = f0; options_.dynatol.x = x0;
    end
    iref = 1; if ~ok(1), iref = 2; end
    rn = {'default4', 'algo9'}; rn = rn{iref};
    for ic = 1:size(CASES, 1)
        st = 'FAILED'; d = nan(1, 5); wv = '';
        if ok(ic)
            st = 'ok';
            if ok(iref), [d, wv] = agreement(S{ic}, S{iref}, last, H); end
        end
        fprintf(fc, '%s,%s,%d,%g,%g,%s,%s,%s,%.3e,%.3e,%.3e,%.3e,%.3e,%s\n', ORIG{io}, CASES{ic, 1}, CASES{ic, 2}, CASES{ic, 3}, CASES{ic, 4}, ...
                st, fp{ic}, rn, d, wv);
        fprintf(fl, '%s %-4s algo %2d tol %g/%g: %-6s %-8s vs %s  YER %.1e PQ %.1e U %.1e I %.1e | rel-all %.1e (%s)\n', ORIG{io}, ...
                CASES{ic, 1}, CASES{ic, 2}, CASES{ic, 3}, CASES{ic, 4}, st, fp{ic}, rn, d, wv);
    end
end
fprintf(fl, '\nIR2.F1 AGREE: DONE\n');
end

function [d, wv] = agreement(a, b, last, H)
q = (last+1):(last+H);
d = [max(abs(100*log(a.AU_YER(q).data) - 100*log(b.AU_YER(q).data))), max(abs(100*log(a.AU_PQ(q).data) - 100*log(b.AU_PQ(q).data))), ...
     max(abs(a.AU_U(q).data - b.AU_U(q).data)), max(abs(a.AU_I_AU(q).data - b.AU_I_AU(q).data)), 0];
A = a.data(end-H+1:end, :); B = b.data(end-H+1:end, :);
R = abs(A - B) ./ max(1, abs(B)); [m, k] = max(max(R, [], 1)); d(5) = m; wv = a.name{k};
end
