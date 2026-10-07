% ROW FB.5 — WHERE DOES THE TIME GO? L104R's pf leg: 31 min wall, 8.5 min inside Dynare's solver.
% 73 % is outside perfect_foresight_solver and nothing measured so far says what it is.
% MATLAB's own profiler on ONE ramp call settles it. No hypothesis is being tested here.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
set(0,'DefaultFigureVisible','off');
root = fullfile(fileparts(fileparts(fileparts(fileparts(fileparts(fileparts(mfilename('fullpath'))))))), 'auspac');
assert(isfolder(root), 'fb5: auspac not at %s', root);
addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes')); addpath(fullfile(root,'model'));
global M_ options_ %#ok<NUSED>
cd(fullfile(root,'model'));
T = 200; S0 = pf_exhibit_setup(T/2);      % setup OUTSIDE the profiled region
profile off; profile clear; profile on -history -detail builtin;
t0 = tic; [~, d] = pf_solve_ramp(T, S0.a, S0.fullb); el = toc(t0);
profile off;
fprintf('FB5 ramp T=%d elapsed %.2f s mode=%s relres=%.3e\n', T, el, d.pereq_mode, d.relres);
p = profile('info');
[~, ix] = sort([p.FunctionTable.TotalTime], 'descend');
fprintf('FB5 %-42s %9s %9s %8s\n', 'function', 'total s', 'self s', 'calls');
tot = 0;
for k = ix(1:min(22, numel(ix)))
    F = p.FunctionTable(k);
    self = F.TotalTime - sum([F.Children.TotalTime]);
    fprintf('FB5 %-42s %9.2f %9.2f %8d\n', F.FunctionName, F.TotalTime, self, F.NumCalls);
    tot = tot + self;
end
fprintf('FB5 self-time shown: %.2f s of %.2f s elapsed\n', tot, el);

% line-level detail for pf_solve_auspac: which lines hold the 23 s of self time?
k = find(strcmp({p.FunctionTable.FunctionName}, 'pf_solve_auspac'), 1);
if ~isempty(k)
    L = p.FunctionTable(k).ExecutedLines;    % [line, hits, total time]
    [~, jx] = sort(L(:,3), 'descend');
    fprintf('FB5LINE  pf_solve_auspac hot lines (line, hits, seconds)\n');
    for q = jx(1:min(14, numel(jx)))'
        fprintf('FB5LINE  line %4d  hits %7d  %8.2f s\n', L(q,1), L(q,2), L(q,3));
    end
end
fprintf('FB5 DONE\n');
