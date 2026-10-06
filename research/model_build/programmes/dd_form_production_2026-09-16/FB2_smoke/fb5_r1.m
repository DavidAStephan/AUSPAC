% ROW FB.5 — does deferring the R1 Newton step to the LAST terminal fixed-point pass change anything?
% Run three times: (A) pre-patch baseline, (B) patched with PF_R1_LAST unset, (C) patched with PF_R1_LAST=1.
% (B) must equal (A) exactly, or the refactor itself is the defect.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
set(0,'DefaultFigureVisible','off');
root = fullfile(fileparts(fileparts(fileparts(fileparts(fileparts(fileparts(mfilename('fullpath'))))))), 'dd_twin');
assert(isfolder(root), 'fb5_r1: dd_twin not at %s', root);
addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes')); addpath(fullfile(root,'model'));
global M_ options_ FB5_R1COUNT %#ok<NUSED,GVMIS>
cd(fullfile(root,'model'));
T = 200; S0 = pf_exhibit_setup(T/2);
tag = getenv('FB5TAG'); assert(~isempty(tag), 'FB5TAG required');
FB5_R1COUNT = 0;
t0 = tic; [oo, d] = pf_solve_ramp(T, S0.a, S0.fullb); el = toc(t0);
r1n = FB5_R1COUNT;
path = oo.endo_simul;
fprintf('FB5R1 tag=%-8s elapsed=%6.2f s  R1steps=%4d  mode=%-14s relres=%.4e  termfp=%g  modes=%s\n', ...
        tag, el, r1n, d.pereq_mode, d.relres, d.termfp, strjoin(cellstr(d.rungmodes),'|'));
out = fullfile(fileparts(mfilename('fullpath')), sprintf('fb5_r1_%s.mat', tag));
save(out, 'path', 'd', 'el', 'r1n', '-v7.3');
base = fullfile(fileparts(mfilename('fullpath')), 'fb5_r1_A.mat');
if ~strcmp(tag,'A') && exist(base,'file')
    R = load(base); dd = max(abs(path(:) - R.path(:))); sc = max(abs(R.path(:)));
    rb = 0; if isfield(R,'r1n'), rb = R.r1n; end
    fprintf('FB5R1 vs A: max abs path diff %.4e (rel %.4e) | relres %.4e -> %.4e | termfp %g -> %g | R1steps %d -> %d | elapsed %.2f -> %.2f s\n', ...
            dd, dd/sc, R.d.relres, d.relres, R.d.termfp, d.termfp, rb, r1n, R.el, el);
end
fprintf('FB5R1 DONE\n');
