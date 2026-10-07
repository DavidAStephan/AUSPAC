% p1115_hyramp -- ROW 11.15 M6: WHERE and HOW does the HY no-shock ramp die at rung 100 on the 11.14 model?
% p1114_fwd reported only "ok 0 relres Inf rampfail T=100". pf_solve_ramp accepts a rung only on CONVERGED or
% STALLED, so rung 100 was NON-CONVERGED (60 bursts) or DIVERGED (relres non-finite). This probe re-runs the
% ramp's own construction rung by rung (pf_solve_pereq, pereq = 0, pf_grow_continue warm start -- the ramp's
% code path, reproduced not modified), prints each rung's mode and descent history, and at the failing rung
% names the first non-finite / largest relative-residual equation and period. It also records, at the rung-50
% solution fed into rung 100, the lin_solve short-circuit quantities of M5 (norm_inf, norm_2 vs sqrt(eps)).
% MEASUREMENT ONLY; scratch clone (SCR), writes only its report. LAB names the clone.
assert(exist('SCR','var') == 1 && exist('LAB','var') == 1);
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; set(0,'DefaultFigureVisible','off');
root = fullfile(SCR,'auspac'); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes')); addpath(fullfile(root,'model')); addpath(fullfile(root,'gates'));
cd(fullfile(root,'model')); global M_ options_ oo_ %#ok<GVMIS>
fid = fopen(sprintf('/Users/davidstephan/Documents/AUSPAC/research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_11_14/p1115_hyramp_report_%s.txt', LAB),'w');
rep = @(varargin) fprintf(fid, varargin{:});
T = 200;
% ---- HY construction: p1114_fwd.m's HY section, verbatim in effect
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
enames = M_.endo_names; xnamesB = M_.exo_names;
[initH, innov0H, exonH, lastH] = auspac_baseline(2*T); ishkH = find(strcmp(exonH,'res_AU_I_GAP'));
BinitH = zeros(numel(enames), M_.maximum_lag); for i = 1:numel(enames), BinitH(i,:) = initH{enames{i}}(lastH-M_.maximum_lag+1:lastH).data; end
XallH = zeros(2*T, numel(xnamesB)); for j = 1:numel(xnamesB), XallH(:,j) = innov0H{xnamesB{j}}.data; end
build_joint_mce(struct('mode','hybrid','fin',true));
dynare('consumption_joint_hyb', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
[~, h] = system(sprintf('shasum %s | cut -c1-40', fullfile(root,'model','consumption_joint_hyb.mod'))); rep('p1115_hyramp LAB=%s  consumption_joint_hyb.mod sha1: %s', LAB, h);
a0h = pf_map_auspac(enames, xnamesB, initH, lastH, BinitH, XallH, ishkH, 0.25);
opt = struct('tolmode','relative','auxinit',true);

% ---- the ramp, rung by rung (pf_solve_ramp.m:49-81 reproduced)
rungs = unique([50:50:T, T]); prev = []; prevT = 0;
for r = 1:numel(rungs)
    Th = rungs(r); o = opt;
    if ~isempty(prev), o.guess = pf_grow_continue(prev, a0h.mlP, prevT, Th, a0h.mldP); end
    o.pereq = 0;
    [oo, d] = pf_solve_pereq(Th, a0h, o);
    rep('\nrung T=%d: mode %s outer %d relres %.3e @ %s Q%d absres %.3e @ %s Q%d\n', Th, d.pereq_mode, d.outer, d.relres, d.releq, d.relper, d.absres, d.eq, d.per);
    rep('   hist [outer absres relres dyn_ok]:\n'); rep('   %3d %.3e %.3e %d\n', d.hist.');
    % the short-circuit quantities at the returned iterate
    try
        yy = oo.endo_simul(:, a0h.mlP+(1:Th));
        res = perfect_foresight_problem(yy(:), oo.endo_simul(:,a0h.mlP), oo.endo_simul(:,a0h.mlP+Th+1), oo.exo_simul, M_.params, oo.steady_state, Th, M_, options_);
        rep('   at returned iterate: norm_inf %.3e norm_2 %.3e (sqrt(eps) %.3e) tolf %.3e nonfinite %d\n', norm(res,Inf), norm(res,2), sqrt(eps), d.tolf, sum(~isfinite(res)));
        if any(~isfinite(res))
            R = reshape(res, M_.endo_nbr, Th); [ee, tt] = find(~isfinite(R));
            [tt, ord] = sort(tt); ee = ee(ord);
            for q = 1:min(8, numel(ee)), rep('   first non-finite: %s Q%d\n', a0h.eqname{ee(q)}, tt(q)); end
            Y = oo.endo_simul(:, a0h.mlP+(1:Th)); [ve, vt] = find(~isfinite(Y)); [vt, o2] = sort(vt); ve = ve(o2);
            for q = 1:min(8, numel(ve)), rep('   first non-finite VARIABLE: %s Q%d\n', M_.endo_names{ve(q)}, vt(q)); end
        end
    catch ME
        rep('   residual not computable: %s\n', ME.message);
    end
    if ~any(strcmp(d.pereq_mode, {'CONVERGED','STALLED'}))
        % what does the WARM START look like on the failing rung? its residual before any Newton step
        g = o.guess; oo_g = oo; oo_g.endo_simul(:, 1:size(g,2)) = g;
        yy = oo_g.endo_simul(:, a0h.mlP+(1:Th));
        res = perfect_foresight_problem(yy(:), oo_g.endo_simul(:,a0h.mlP), oo_g.endo_simul(:,a0h.mlP+Th+1), oo_g.exo_simul, M_.params, oo_g.steady_state, Th, M_, options_);
        R = reshape(abs(res), M_.endo_nbr, Th); [mx, lin] = max(R(:)); [ee, tt] = ind2sub(size(R), lin);
        rep('   warm-start residual on this rung: norm_inf %.3e @ %s Q%d ; norm_2 %.3e ; periods >%d max %.3e, <=%d max %.3e\n', ...
            mx, a0h.eqname{ee}, tt, norm(res,2), prevT, max(max(R(:, prevT+1:end))), prevT, max(max(R(:, 1:prevT))));
        break
    end
    prev = oo.endo_simul; prevT = Th;
end
fclose(fid); fprintf('done\n');
