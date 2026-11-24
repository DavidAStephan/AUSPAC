function [F, last, bdesc, fwdmod] = fwd_setup(regime, T)
% fwd_setup -- THE forward-regime (MCE / HY) setup shared by the scenario tool (scenario_run_fwd.m) and the optimal-control tool
% (optcontrol_run.m): the class table's baselines and solve routes (auspac/probes/class_table_probe.m, the idiom copied), in ONE place
% so the two tools cannot solve against different no-shock paths. Factored out of scenario_run_fwd.m on 2026-09-30 without changing a
% line of the route (register §1.-712).
%   MCE = pf_exhibit_setup(T) (auspac_baseline at 2T under AUSPAC_REBASE_SET=ref, the legs-OFF calibration pair, terminal PE derived once
%         at 2T), solved by pf_solve_auspac with the 2T-seeded retry and the per-equation fallback;
%   HY  = its own auspac_baseline(2T) (the default pair) with build_joint_mce('hybrid', fin on) and the ramp solver, per-equation fallback.
% CWD must be auspac/model. Returns F (T, regime, a, mlP, enames, xnames, solve, oo0), the launch quarter, the baseline's resolved
% description and the forward .mod's name. Every no-shock reference is walled at relres < 1e-10.
global M_ options_ oo_ %#ok<GVMIS,NUSED>
setenv('PF_SETUP_CACHE', '1'); setenv('AUSPAC_RES_CARRY', '');
F = struct('T', T, 'regime', regime);
switch regime
  case 'MCE'
    S0 = pf_exhibit_setup(T);
    F.a = S0.a; F.mlP = S0.mlP; F.enames = M_.endo_names; F.xnames = S0.xnames; last = S0.last; bdesc = S0.bdesc;
    b0 = S0.fullb; b0.guess = S0.ooT0.endo_simul; [oo0, d0] = pf_solve_auspac(T, S0.a, b0);
    if ~(d0.relres < 1e-10), b0.guess = S0.oo2T0.endo_simul; [oo0, d0] = pf_solve_auspac(T, S0.a, b0); end
    assert(d0.relres < 1e-10, 'fwd_setup: the MCE no-shock reference failed its wall (relres %.3e)', d0.relres);
    F.solve = @(a) mce_solve(T, a, S0, oo0); fwdmod = 'consumption_joint_mce.mod';
  case 'HY'
    dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
    options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
    enB = M_.endo_names; xnB = M_.exo_names;
    [initH, innov0H, exonH, last, bdesc] = auspac_baseline(2*T);
    Binit = zeros(numel(enB), M_.maximum_lag);
    for i = 1:numel(enB), Binit(i, :) = initH{enB{i}}(last-M_.maximum_lag+1:last).data; end
    Xall = zeros(2*T, numel(xnB)); for j = 1:numel(xnB), Xall(:, j) = innov0H{xnB{j}}.data; end
    build_joint_mce(struct('mode', 'hybrid', 'fin', true));
    dynare('consumption_joint_hyb', 'nopreprocessoroutput', 'notime');
    options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
    F.a = pf_map_auspac(enB, xnB, initH, last, Binit, Xall, find(strcmp(exonH, 'res_AU_I_GAP')), 0.25);
    F.mlP = F.a.mlP; F.enames = M_.endo_names; F.xnames = xnB;
    opt = struct('tolmode', 'relative', 'auxinit', true, 'accept_relres', 1e-10);
    F.a = pf_emref_attach(F.a, T, opt);   % ROW EM (register §1.-1206): the integral's references from the HY EM-off no-shock path at this horizon (pf_emref_attach)
    [oo0, d0] = pf_solve_ramp(T, F.a, opt);
    assert(~isfield(d0, 'rampfail') && d0.relres < 1e-10, 'fwd_setup: the HY no-shock reference failed its wall');
    F.solve = @(a) hy_solve(T, a, opt, oo0); fwdmod = 'consumption_joint_hyb.mod';
  otherwise
    error('fwd_setup: regime must be ''MCE'' or ''HY'' (got ''%s'')', regime);
end
F.oo0 = oo0;
end

function [oo, d] = mce_solve(T, a, S0, oo0)
% the class table's MCE route: primary from the no-shock path, retry from the 2T-seeded path, then the per-equation fallback
b = S0.fullb; b.guess = oo0.endo_simul; [oo, d] = pf_solve_auspac(T, a, b);
if ~(d.relres < 1e-10) && isfield(S0, 'oo2T0')
    b.guess = S0.oo2T0.endo_simul; [oo, d] = pf_solve_auspac(T, a, b);
end
if ~(d.relres < 1e-10)
    b2 = S0.fullb; b2.guess = oo0.endo_simul; b2.pereq = 0; [oo, d] = pf_solve_pereq(T, a, b2);
end
end

function [oo, d] = hy_solve(T, a, opt, oo0)
% the class table's HY route: the ramp, then the per-equation fallback seeded with the no-shock path
[oo, d] = pf_solve_ramp(T, a, opt);
if isfield(d, 'rampfail') || ~(d.relres < 1e-10)
    b2 = opt; b2.guess = oo0.endo_simul; b2.pereq = 0; [oo, d] = pf_solve_pereq(T, a, b2);
end
end
