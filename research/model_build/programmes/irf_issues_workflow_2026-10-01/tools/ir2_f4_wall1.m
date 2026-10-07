function ir2_f4_wall1()
% ir2_f4_wall1 -- IR2.F4 (F7), DIAGNOSIS ONLY. Re-does pilot_gate.m WALL 1's replication (its data steps copied, gates/pilot_gate.m:80-
% 160; NOTHING written in the tree it runs in) and measures, for AU_S_GAP and AU_PIW_GAP:
%   (1) the replication gap at the gate's own solver setting (solve_algo default, dynatol.f 1e-9, x 1e-12), at tighter dynatol.f, and
%       under solve_algo 9 -- does the gap scale with the tolerance (solver precision) or not (a defect)?
%   (2) the contemporaneous Jacobian J = dF/dy(t) at each replication quarter: cond(J), and the amplification of a residual-sized
%       solver error into the variable, a_v = || e_v' J^-1 ||_1 (worst over the window), with the equations that carry it.
% CWD: <tree>/auspac/model. Writes IRF4_OUT (a file path). Last line 'IR2.F4 WALL1: DONE'.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'ir2_f4_wall1: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'blocks')); addpath(fullfile(root, 'gates'));
fd = fopen(getenv('IRF4_OUT'), 'w'); c1 = onCleanup(@() fclose(fd));
global M_ options_ oo_ %#ok<GVMIS>
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
[~, sha] = system('git hash-object consumption_joint.mod');
fprintf(fd, 'ir2_f4_wall1 | %s | tree %s | joint sha1 %s | AUSPAC_DATA_END=[%s]\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), root, strtrim(sha), getenv('AUSPAC_DATA_END'));
alg0 = options_.solve_algo;
% ---- pilot_gate.m's data steps (copied)
dbase = dseries(fullfile(root, 'data', 'dbase_updated.mat'));
for r = {'res_AU_HH_COR','res_AU_IB_M','res_AU_IB_NM','res_AU_IH','res_AU_N_MKT','res_AU_PQ_NM','res_AU_I10Y','res_AU_S_GAP','res_AU_W', ...
         'res_AU_X_NR','res_AU_X_RES','res_AU_M','res_AU_G','res_AU_U_GAP','res_AU_KB','res_AU_KH','res_AU_HD_GAP'}
    if ismember(r{1}, dbase.name), dbase{r{1}} = []; end
end
dbase = equation.evaluate(dbase, pe_eval_names());
dbase = dbase(dates('1994Q1'):dbase.dates(end));
mv = intersect(dbase.name, [M_.endo_names; M_.exo_names]); obs = all(isfinite(dbase{mv{:}}.data), 2);
lastobs = dbase.dates(find(obs, 1, 'last')); firstinv = max(dates('1995Q1'), dbase.dates(find(obs, 1, 'first')));
[dbase, info] = checkdatabaseforinversion(dbase(firstinv:lastobs), M_);
[residuals, ~] = calibrateresiduals(dbase(firstinv+2:lastobs), info, M_);
start_date = dates('2013Q1'); end_date = dates('2015Q4');
if end_date > lastobs, end_date = lastobs; start_date = lastobs - 11; end
dbase_full = merge(dbase, residuals); innovations = dbase_full{M_.exo_names{:}};
all_vars = [setdiff(M_.exo_names, residuals.name); M_.endo_names]; dbase_mod = dbase{all_vars{:}};
init = dbase_mod(firstobservedperiod(dbase_mod):start_date-1); nq = length(start_date:end_date); inn = innovations(start_date:end_date);
fprintf(fd, 'inversion %s..%s | replication %s..%s\n', char(firstinv), char(lastobs), char(start_date), char(end_date));
% ---- (1) replication gap vs solver setting
CASES = {alg0, 1e-9, 1e-12; alg0, 1e-11, 1e-14; alg0, 1e-13, 1e-16; 9, 1e-9, 1e-12; 9, 1e-12, 1e-15};
V = {'AU_S_GAP', 'AU_PIW_GAP', 'AU_PI_GAP', 'AU_PQ'};
fprintf(fd, '\n(1) replication gap (abs; AU_PQ in log) by solver setting\n');
for c = 1:size(CASES, 1)
    options_.solve_algo = CASES{c, 1}; options_.dynatol.f = CASES{c, 2}; options_.dynatol.x = CASES{c, 3}; options_.simul.maxit = 200;
    try
        txt = evalc('sim = simul_backward_model(init, nq, inn);');
        g = nan(1, numel(V));
        for k = 1:numel(V)
            a = sim{V{k}}(start_date:end_date).data; b = dbase{V{k}}(start_date:end_date).data;
            if strcmp(V{k}, 'AU_PQ'), a = log(a); b = log(b); end
            g(k) = max(abs(a - b), [], 'includenan');
        end
        nf = contains(txt, 'Newton failed');
        fprintf(fd, '   solve_algo %2d dynatol.f %.0e x %.0e : S_GAP %.3e  PIW_GAP %.3e  PI_GAP %.3e  log PQ %.3e%s\n', CASES{c, :}, g, repmat('  [Newton failed]', 1, nf));
        if c == 1, Y = oo_.endo_simul; Xs = oo_.exo_simul; end
    catch err
        fprintf(fd, '   solve_algo %2d dynatol.f %.0e x %.0e : THREW %s\n', CASES{c, :}, strtok(err.message, newline));
    end
end
options_.solve_algo = alg0; options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12;
% ---- (2) contemporaneous Jacobian along the gate-setting replication path
fprintf(fd, '\n(2) contemporaneous Jacobian along the replication (gate setting); oo_.endo_simul %dx%d, endo_nbr %d\n', size(Y), M_.endo_nbr);
dres = str2func([M_.fname '.dynamic_resid']); dg1 = str2func([M_.fname '.dynamic_g1']);   % +backward_model/initialize.m:195-196
n0 = size(Y, 2) - nq; iS = find(strcmp(M_.endo_names, 'AU_S_GAP')); iW = find(strcmp(M_.endo_names, 'AU_PIW_GAP'));
etag = eqnames();
worst = struct('aS', 0, 'aW', 0, 'cond', 0, 'q', 0, 'rowS', []);
for t = 1:nq
    it = n0 + t;
    [~, J] = backward_model.dynamic_model(Y(:, it), dres, dg1, Y(:, it-1), Xs(it, :), M_.params, oo_.steady_state, ...
                                          M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr);
    J = full(J); Ji = inv(J); aS = norm(Ji(iS, :), 1); aW = norm(Ji(iW, :), 1); cj = cond(J);
    fprintf(fd, '   %s  cond(J) %.3e   a(S_GAP) %.3e   a(PIW_GAP) %.3e\n', char(start_date + (t-1)), cj, aS, aW);
    if aS > worst.aS, worst = struct('aS', aS, 'aW', aW, 'cond', cj, 'q', t, 'rowS', Ji(iS, :)); end
end
[~, o] = sort(abs(worst.rowS), 'descend');
fprintf(fd, '   worst quarter %s: the equations whose residual moves AU_S_GAP most (|d S_GAP / d residual|):\n', char(start_date + (worst.q-1)));
for i = 1:10, fprintf(fd, '      %-28s %+.4e\n', etag{o(i)}, worst.rowS(o(i))); end
fprintf(fd, '   amplification x dynatol.f (1e-9) = %.3e (the gap the solver tolerance alone can leave in AU_S_GAP per quarter)\n', 1e-9 * worst.aS);
fprintf(fd, '\nIR2.F4 WALL1: DONE\n');
end

function n = eqnames()
global M_ %#ok<GVMIS>
n = arrayfun(@int2str, (1:M_.endo_nbr)', 'UniformOutput', false);
if isfield(M_, 'equations_tags')
    for i = 1:size(M_.equations_tags, 1)
        if strcmpi(M_.equations_tags{i, 2}, 'name'), n{M_.equations_tags{i, 1}} = M_.equations_tags{i, 3}; end
    end
end
end
