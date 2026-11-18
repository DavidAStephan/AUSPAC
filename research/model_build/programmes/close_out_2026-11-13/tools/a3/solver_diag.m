% solver_diag -- programme A3 (2026-11-18): why battery A3F1's raw simul_backward_model calls stop at Q2 of the no-shock launch. A read. CWD = auspac/model.
% For each parameter setting (SD_SETS "label:p=v,p=v;label2:...", the first label may carry no assignment) the launch is rebuilt (auspac_baseline) and
% the R0 no-shock path is solved for SD_T quarters with Dynare's default solve_algo 4 and with 9, 0 and 2 (the R180 fallbacks), each by the RAW
% simul_backward_model. Printed: which solver converges, and the largest gap between the converged solvers' paths over every original endogenous variable
% (absolute, and relative to 1e-6 + |value|). Output SD_OUT.
assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'solver_diag: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes')); addpath(fullfile(root,'aux','newton_diag'));
global M_ options_ %#ok<NUSED>
T = 12; if ~isempty(getenv('SD_T')), T = str2double(getenv('SD_T')); end
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
p0 = M_.params; a0 = options_.solve_algo; fid = fopen(getenv('SD_OUT'), 'w');
sets = strsplit(getenv('SD_SETS'), ';'); en = M_.endo_names(1:M_.orig_endo_nbr);
for is = 1:numel(sets)
    lv = strsplit(sets{is}, ':'); M_.params = p0;
    if numel(lv) > 1 && ~isempty(strtrim(lv{2}))
        for kv = strsplit(lv{2}, ','), p = strsplit(kv{1}, '='); j = find(strcmp(M_.param_names, strtrim(p{1})), 1);
            assert(~isempty(j), 'solver_diag: %s is not a parameter', p{1}); M_.params(j) = str2double(p{2}); end
    end
    [init, innov0, ~, last] = auspac_baseline(T); rs = (last+1):(last+T); A = [4 9 0 2]; X = cell(1, 4); msg = cell(1, 4);
    for k = 1:4
        options_.solve_algo = A(k);
        try
            s = simul_backward_model(init, T, innov0); nm = intersect(en, s.name, 'stable'); Y = s{nm{:}}(rs).data;
            if all(isfinite(Y(:))), X{k} = Y; msg{k} = 'converged'; else, msg{k} = sprintf('%d non-finite values', nnz(~isfinite(Y))); end
        catch err
            m = regexp(err.message, 'errorcode=\d+ in\s+period \d+', 'match', 'once'); if isempty(m), m = strtok(err.message, newline); end
            msg{k} = ['THREW ' m];
        end
    end
    options_.solve_algo = a0;
    fprintf(fid, 'SET %-10s | algo 4: %s | 9: %s | 0: %s | 2: %s\n', lv{1}, msg{:});
    ok = find(~cellfun(@isempty, X));
    for i = 2:numel(ok)
        D = abs(X{ok(i)} - X{ok(1)}); R = D ./ (1e-6 + abs(X{ok(1)})); [da, ia] = max(D(:)); [dr, ir] = max(R(:)); [~, ca] = ind2sub(size(D), ia); [~, cr] = ind2sub(size(D), ir);
        fprintf(fid, '    algo %d against algo %d over %d variables x %d quarters: largest absolute gap %.3e (%s), largest relative gap %.3e (%s)\n', A(ok(i)), A(ok(1)), size(D, 2), T, da, nm{ca}, dr, nm{cr});
    end
end
fclose(fid); fprintf('SOLVER_DIAG: DONE\n');
