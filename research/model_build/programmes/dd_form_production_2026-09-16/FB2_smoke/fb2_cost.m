% ROW FB.2 — isolate PER-CALL cost from PER-STEP cost. Same model, same guess, same horizon;
% only Dynare's maxit changes. If cost is per-CALL, t(maxit=k) ~ t(maxit=1). If per-STEP, t ~ k.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
set(0,'DefaultFigureVisible','off');
root = fullfile(fileparts(fileparts(fileparts(fileparts(fileparts(fileparts(mfilename('fullpath'))))))), 'auspac');
assert(isfolder(root), 'fb2_cost: auspac not at %s', root);
addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes')); addpath(fullfile(root,'model'));
global M_ options_ %#ok<NUSED>
cd(fullfile(root,'model'));
T = 100; S0 = pf_exhibit_setup(T/2);
b0 = S0.fullb; b0.tolrel = 1e-15; b0.polish = true;
g = [];                       % identical cold start for every trial
fprintf('FB2COST  maxit |  elapsed s | dynare iters | s per iter\n');
for mx = [1 2 4 8]
    o = b0; o.maxit = mx; if ~isempty(g), o.guess = g; end
    t0 = tic; [oo, d] = pf_solve_auspac(T, S0.a, o); el = toc(t0);
    fprintf('FB2COST  %5d | %9.3f | %12g | %9.4f\n', mx, el, d.iter, el/max(d.iter,1));
    if isempty(g), g = oo.endo_simul; end   % after trial 1, every later trial starts from the SAME path
end
fprintf('FB2COST DONE\n');
