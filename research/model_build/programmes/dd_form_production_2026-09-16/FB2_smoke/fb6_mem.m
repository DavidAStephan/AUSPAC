% ROW FB.6 — HOW MUCH MEMORY DOES A FORWARD SOLVE ACTUALLY NEED?
% The question is feasibility, not speed: an 8 GB machine running at 4 GB swap cannot be fixed by
% closing apps if the peak requirement exceeds what closing them frees. T from the environment.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
set(0,'DefaultFigureVisible','off');
root = fullfile(fileparts(fileparts(fileparts(fileparts(fileparts(fileparts(mfilename('fullpath'))))))), 'dd_twin');
assert(isfolder(root), 'fb6: dd_twin not at %s', root);
addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes')); addpath(fullfile(root,'model'));
global M_ options_ %#ok<NUSED>
cd(fullfile(root,'model'));
T = str2double(getenv('FB6T')); if ~isfinite(T), T = 200; end
fprintf('FB6 pid %d  T=%d  -- setup starting\n', feature('getpid'), T);
S0 = pf_exhibit_setup(T/2);
fprintf('FB6 setup done, ramp starting\n');
t0 = tic; [oo, d] = pf_solve_ramp(T, S0.a, S0.fullb); el = toc(t0);
fprintf('FB6 T=%d ramp=%.2f s mode=%s relres=%.3e endo=%d periods=%d unknowns=%d\n', ...
        T, el, d.pereq_mode, d.relres, M_.endo_nbr, T, M_.endo_nbr*T);
fprintf('FB6 DONE\n');
