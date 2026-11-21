% hh3_long_scan_probe -- full battery HHF1 (2026-11-21), second read. auspac_baseline returns at T=600 and throws at T=700 in ROW HH3's second
% pass. Which objects are leaving the balanced path? In R0, at T = LS_T (default 600):
%   ON   the on-model no-shock path (every switch as compiled, references from auspac_baseline);
%   OFF  the same launch with the switches in LS_OFF set to zero (default: the row's two, = the second pass's own model).
% For each path, every endogenous object's move over the last three windows of 100 quarters; listed are the objects whose last move is
% larger than the one before it and above LS_TOL (default 1e-3), largest growth ratio first. Levels that grow on trend are excluded by
% scanning the quarterly CHANGE of any object whose path at Q(T) exceeds 50 in absolute value or whose name is a known level.
% A read. CWD = auspac/model. ENV: LS_OUT, LS_T, LS_OFF, LS_TOL.
assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'hh3_long_scan_probe: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_ %#ok<NUSED>
T = 600; if ~isempty(getenv('LS_T')), T = str2double(getenv('LS_T')); end
tol = 1e-3; if ~isempty(getenv('LS_TOL')), tol = str2double(getenv('LS_TOL')); end
off = 'au_hh3_on,au_hh_np'; if ~isempty(getenv('LS_OFF')), off = getenv('LS_OFF'); end
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
[initB, innov0B, ~, lastB] = auspac_baseline(T);
rs = (lastB+1):(lastB+T); en = M_.endo_names(1:M_.orig_endo_nbr);
fid = fopen(getenv('LS_OUT'), 'w');
P0 = M_.params;
for pass = 1:2
    M_.params = P0; lab = 'ON (as compiled)';
    if pass == 2
        lab = ['OFF (' off ' = 0)'];
        for kv = strsplit(off, ','), j = find(strcmp(M_.param_names, strtrim(kv{1})), 1); assert(~isempty(j), 'hh3_long_scan_probe: %s is not a parameter', kv{1}); M_.params(j) = 0; end
    end
    try
        s0 = auspac_simul_bw(initB, T, innov0B);
    catch err
        m = regexprep(err.message, '\s+', ' '); fprintf(fid, '\n== %s, T=%d: THROWS -- %s\n', lab, T, m(1:min(end, 400))); continue
    end
    fprintf(fid, '\n== %s, T=%d: objects whose move over Q%d..Q%d exceeds the move over Q%d..Q%d and %.0e\n', lab, T, T-100, T, T-200, T-100, tol);
    fprintf(fid, '%-22s %12s %12s %12s %12s %8s\n', 'object', sprintf('at Q%d', T), 'move -3', 'move -2', 'move -1', 'ratio');
    R = {};
    for k = 1:numel(en)
        if ~any(strcmp(s0.name, en{k})), continue, end
        a = s0{en{k}}(rs).data; if any(~isfinite(a)), fprintf(fid, '%-22s NON-FINITE\n', en{k}); continue, end
        if abs(a(T)) > 50 && all(a(T-300:T) > 0) && abs(a(T)/a(T-100) - 1) > 0.3, a = log(a); a = [0; diff(a)]; nm = ['dlog ' en{k}]; else, nm = en{k}; end
        d = [a(T-200) - a(T-300), a(T-100) - a(T-200), a(T) - a(T-100)];
        if abs(d(3)) > tol && abs(d(3)) > abs(d(2)), R(end+1, :) = {nm, a(T), d(1), d(2), d(3), abs(d(3))/max(abs(d(2)), 1e-12)}; end %#ok<SAGROW>
    end
    if isempty(R), fprintf(fid, '  (none)\n'); continue, end
    [~, ix] = sort(cellfun(@(x) abs(x), R(:, 5)), 'descend'); R = R(ix, :);
    for k = 1:min(size(R, 1), 45), fprintf(fid, '%-22s %+12.5g %+12.5g %+12.5g %+12.5g %8.2f\n', R{k, :}); end
    fprintf(fid, '  %d object(s) listed of %d flagged\n', min(size(R, 1), 45), size(R, 1));
end
M_.params = P0; fclose(fid); fprintf('HH3 LONG SCAN PROBE: DONE\n');
