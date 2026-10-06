% fb45_harness -- ROWS FB.4 / FB.5 (register 1.-617). One pf_solve_ramp at T = 200 on the exhibit setup (the FB.5 smoke construction,
% research/model_build/programmes/dd_form_production_2026-09-16/FB2_smoke/fb5_r1.m), run three times with FB45TAG:
%   A  pre-patch baseline;  B  patched, PF_R1_LAST unset (FB.4: the path must be BYTE-IDENTICAL to A);
%   C  patched, PF_R1_LAST=1 (FB.5: the path must equal A to the 1e-10 correctness wall; termfp and the R1 count are read).
% Wall clock is printed but NOT a metric (the machine swaps: 8 GB RAM, ~7.6 GB swap in use); the deterministic metrics decide.
% Run from the repo root: FB45TAG=A matlab -batch "addpath('research/model_build/programmes/dd_form_production_workflow_2026-09-25/tools'); fb45_harness"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
set(0,'DefaultFigureVisible','off');
root = '/Users/davidstephan/Documents/AUSPAC/dd_twin';
outdir = '/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/dd_form_production_workflow_2026-09-25/evidence/fb45';
addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes')); addpath(fullfile(root,'model'));
global M_ options_ %#ok<NUSED,GVMIS>
cd(fullfile(root,'model'));
T = 200; S0 = pf_exhibit_setup(T/2);
tag = getenv('FB45TAG'); assert(~isempty(tag), 'FB45TAG required');
t0 = tic; [oo, d] = pf_solve_ramp(T, S0.a, S0.fullb); el = toc(t0);
path = oo.endo_simul;
fprintf('FB45 tag=%s elapsed=%.2f s mode=%s relres=%.4e termfp=%g iter=%g r1_total=%g modes=%s\n', tag, el, d.pereq_mode, d.relres, ...
        d.termfp, getf(d, 'iter'), getf(d, 'r1_total'), strjoin(cellstr(d.rungmodes), '|'));
save(fullfile(outdir, sprintf('fb45_%s.mat', tag)), 'path', 'd', 'el', '-v7.3');
base = fullfile(outdir, 'fb45_A.mat');
if ~strcmp(tag, 'A') && exist(base, 'file')
    R = load(base); dd = max(abs(path(:) - R.path(:))); sc = max(abs(R.path(:)));
    fprintf('FB45 %s vs A: max abs path diff %.4e (rel %.4e) | relres %.4e -> %.4e | termfp %g -> %g | iter %g -> %g | r1_total %g -> %g\n', ...
            tag, dd, dd/sc, R.d.relres, d.relres, R.d.termfp, d.termfp, getf(R.d, 'iter'), getf(d, 'iter'), getf(R.d, 'r1_total'), getf(d, 'r1_total'));
end
fprintf('FB45 DONE\n');

function v = getf(s, f), v = NaN; if isfield(s, f), v = s.(f); end, end
