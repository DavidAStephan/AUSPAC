% ROW FB.2 SMOKE — does opt-in `inner` reach the SAME fixed point with fewer solver invocations?
% Run twice from the shell with PF_INNER unset and PF_INNER=4; this script writes a .mat each time
% and the second run compares. Horizon deliberately short: this is a machinery test, not economics.
addpath('/Applications/MATLAB_R2026a.app/bin'); %#ok<MCAP>
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
set(0,'DefaultFigureVisible','off');
root = fileparts(fileparts(fileparts(fileparts(fileparts(mfilename('fullpath'))))));  % .../AUSPAC/research
root = fullfile(fileparts(root), 'dd_twin');
addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes')); addpath(fullfile(root,'model'));
global M_ options_ %#ok<NUSED>
cd(fullfile(root,'model'));

T  = 100;
S0 = pf_exhibit_setup(T/2);
b  = S0.fullb;                       % trend-ON live legs, the configuration the battery ramps
tag = getenv('PF_INNER'); if isempty(tag), tag = '1'; end
fprintf('FB2SMOKE inner=%s T=%d\n', tag, T);
t0 = tic;
[oo, d] = pf_solve_ramp(T, S0.a, b);
el = toc(t0);
fprintf('FB2SMOKE mode=%s ok=%d relres=%.6e absres=%.6e iter=%g outer=%g elapsed=%.1f s\n', ...
        d.pereq_mode, d.ok, d.relres, d.absres, d.iter, d.outer, el);
fprintf('FB2SMOKE rungmodes: %s\n', strjoin(cellstr(d.rungmodes), ' | '));
path = oo.endo_simul;
out = fullfile(fileparts(mfilename('fullpath')), sprintf('fb2_smoke_inner%s.mat', tag));
save(out, 'path', 'd', 'el', '-v7.3');
fprintf('FB2SMOKE wrote %s\n', out);

ref = fullfile(fileparts(mfilename('fullpath')), 'fb2_smoke_inner1.mat');
if ~strcmp(tag,'1') && exist(ref,'file')
    R = load(ref);
    dd = max(abs(path(:) - R.path(:)));
    sc = max(abs(R.path(:)));
    fprintf('FB2SMOKE COMPARE vs inner=1: max abs path diff %.6e (rel %.6e)\n', dd, dd/sc);
    fprintf('FB2SMOKE COMPARE relres %.6e -> %.6e | iter %g -> %g | elapsed %.1f -> %.1f s\n', ...
            R.d.relres, d.relres, R.d.iter, d.iter, R.el, el);
    fprintf('FB2SMOKE COMPARE modes "%s" -> "%s"\n', strjoin(cellstr(R.d.rungmodes),' | '), strjoin(cellstr(d.rungmodes),' | '));
end
fprintf('FB2SMOKE DONE\n');
