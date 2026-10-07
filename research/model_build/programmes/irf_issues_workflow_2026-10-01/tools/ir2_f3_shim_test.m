function ir2_f3_shim_test()
% ir2_f3_shim_test -- IR2.F3 (F6), DIAGNOSIS ONLY: the three behaviours of a backward Newton failure at the 2011Q1 T0 launch (IR2.F1):
% production path (no helper), the plain shim, and the fail-loud prototype. Writes evidence/ir2/F3/shim_test.txt. CWD: auspac/model.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'ir2_f3_shim_test: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity'));
here = fileparts(mfilename('fullpath')); od = fullfile(here, '..', 'evidence', 'ir2', 'F3'); if ~isfolder(od), mkdir(od); end
fd = fopen(fullfile(od, 'shim_test.txt'), 'w'); c1 = onCleanup(@() fclose(fd));
global M_ options_ %#ok<GVMIS,NUSED>
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
setenv('AUSPAC_LAUNCH', '2011Q1'); c0 = onCleanup(@() setenv('AUSPAC_LAUNCH', '')); H = 40;
evalc('[init, innov0, ~, last] = auspac_baseline(H, struct(''res_carry'', ''rebase'', ''trend'', true));');
fprintf(fd, 'ir2_f3_shim_test | %s | launch %s | solve_algo %d\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), char(last), options_.solve_algo);
V = {'production (no helper)', ''; 'plain shim', fullfile(here, 'newton_shim'); 'fail-loud prototype', fullfile(here, 'proto_f3')};
for v = 1:size(V, 1)
    if ~isempty(V{v, 2}), addpath(V{v, 2}, '-begin'); end
    w = which('dynamic_backward_model_for_simulation'); if isempty(w), w = '<absent>'; end
    try
        evalc('s = simul_backward_model(init, H, innov0);');
        fprintf(fd, '%-24s [%s]: RETURNED, non-finite %d of %d\n', V{v, 1}, w, nnz(~isfinite(s.data(end-H+1:end, :))), numel(s.data(end-H+1:end, :)));
    catch err
        fprintf(fd, '%-24s [%s]: THREW: %s\n', V{v, 1}, w, regexprep(err.message, '\s+', ' '));
    end
    if ~isempty(V{v, 2}), rmpath(V{v, 2}); end
end
% the prototype is inert on success: the 2026Q2 record launch, with and without it, must be bit-identical
setenv('AUSPAC_LAUNCH', ''); evalc('[init, innov0] = auspac_baseline(H, struct(''res_carry'', ''rebase'', ''trend'', true));');
a = simul_backward_model(init, H, innov0); addpath(V{3, 2}, '-begin'); b = simul_backward_model(init, H, innov0); rmpath(V{3, 2});
fprintf(fd, 'record launch 2026Q2 with/without the prototype: bit-identical %d\n', isequaln(a.data, b.data));
fprintf(fd, '\nIR2.F3 SHIM: DONE\n');
end
