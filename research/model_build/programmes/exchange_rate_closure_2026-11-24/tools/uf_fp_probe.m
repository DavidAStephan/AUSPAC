function uf_fp_probe()
% uf_fp_probe -- row UF (register §1.-1210): what the forward solves spend their passes on, and whether pf_solve_auspac's ROW UF COST rule
% (AU_PV_FRB's terminal assigned after the flat set, its move judged in flow units) reaches the SAME fixed point in fewer passes than the UFL1
% record's rule (PF_FRB_PLAIN=1). HY at T (env UFP_T, default 200, the scenario tool's horizon), set up by the scenario tool's own route
% (fwd_setup, timed: 1054 s under the record's rule), on the +100 bp problem (res_AU_I_GAP +0.25 %/q at Q1):
%   direct: ONE pf_solve_auspac call from the no-shock path (the MCE route's shape: full Newton inside every pass), its per-pass trace d.fptr,
%           under both rules;
%   ramp:   pf_solve_ramp (the HY route: per-equation bursts at maxit 1) under the new rule, its last rung's passes per burst
%           d.termfp_bursts (the record's rule measured 514 s on the first run of this probe, evidence/UF_fp_probe_run1.log).
% Prints PROBE lines. Judge by the PROBE END line, never the exit code.
here = fileparts(mfilename('fullpath')); repo = here; for k = 1:5, repo = fileparts(repo); end
root = fullfile(repo, 'auspac');
addpath(root); addpath(auspac_paths('dynare')); dynare_config; set(0, 'DefaultFigureVisible', 'off');
addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'model')); addpath(fullfile(root, 'scenario'));
cd(fullfile(root, 'model')); global M_ options_ oo_ %#ok<GVMIS,NUSED>
T = 200; if ~isempty(getenv('UFP_T')), T = str2double(getenv('UFP_T')); end
setenv('PF_FRB_PLAIN', '');
fprintf('PROBE MARK setup\n'); t0 = tic;
F = fwd_setup('HY', T);
fprintf('PROBE setup HY T=%d (new rule): %.1f s (record rule 1054.1 s)\n', T, toc(t0));
opt = struct('tolmode', 'relative', 'auxinit', true, 'accept_relres', 1e-10);   % fwd_setup's HY options, verbatim
j = find(strcmp(F.xnames, 'res_AU_I_GAP'), 1); assert(isscalar(j), 'uf_fp_probe: res_AU_I_GAP not among the exogenous names');
a1 = F.a; a1.Xall(1, j) = a1.Xall(1, j) + 0.25;
iv = {'1', ''}; lab = {'record', 'new'}; ood = cell(1, 2);
for v = 1:2
    setenv('PF_FRB_PLAIN', iv{v});
    fprintf('PROBE MARK direct-%s\n', lab{v}); t1 = tic;
    b = opt; b.guess = F.oo0.endo_simul; [ood{v}, dd] = pf_solve_auspac(T, a1, b);
    fprintf('PROBE direct %s rule: %.1f s | relres %.3e | passes %d | last move %.2e | Newton %d | R1 %d\n', lab{v}, toc(t1), dd.relres, dd.termfp, dd.fpmv, dd.newton, dd.r1);
    for r = 1:size(dd.fptr, 1), fprintf('PROBE   pass %2d  other %.2e  frb %.2e  flat %.2e  R1 %d\n', dd.fptr(r, :)); end
end
setenv('PF_FRB_PLAIN', '');
fprintf('PROBE MARK ramp-new\n'); t2 = tic;
[oor, dr] = pf_solve_ramp(T, a1, opt);
nb = NaN; if isfield(dr, 'termfp_bursts'), nb = dr.termfp_bursts; end
fprintf('PROBE ramp new rule: %.1f s (record rule 513.7 s) | relres %.3e | rungfail %d | rungs %s\n', toc(t2), dr.relres, isfield(dr, 'rampfail'), strjoin(cellstr(dr.rungmodes), ','));
fprintf('PROBE ramp new rule: last rung passes per burst %s\n', mat2str(nb));
w = F.mlP + (1:T);
rd = @(x, y) max(abs(x.endo_simul(:, w) - y.endo_simul(:, w)) ./ max(1, abs(x.endo_simul(:, w))), [], 'all');
fprintf('PROBE direct record vs new: worst relative deviation over Q1-%d %.3e\n', T, rd(ood{1}, ood{2}));
fprintf('PROBE ramp new vs direct record: worst relative deviation over Q1-%d %.3e\n', T, rd(oor, ood{1}));
fprintf('PROBE ramp new vs direct new: worst relative deviation over Q1-%d %.3e\n', T, rd(oor, ood{2}));
fprintf('PROBE END\n');
end
