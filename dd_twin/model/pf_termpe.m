function [pes, tbl] = pf_termpe(binfo, Y, mlP, Tn)
% pf_termpe — the twin's PF TERMINAL CONDITION for the ten forward expectation states,
% derived from the model's own no-shock path. Register §1.-81.
%
% THE OBJECT. `build_joint_mce` rewrites every PAC host to production's m=1 recursion
%
%     PE_t = (1-ec)*beta*PE_{t+1} + ec*(TARGET_t - TARGET_{t-1})
%
% whose forward solution is  PE_t = sum_k ((1-ec)*beta)^k * ec * dTARGET_{t+k}.  §1.-80
% pinned PE_{T+1} = 0. That is the correct terminal condition for a STATIONARY target and
% the wrong one here: the twin is in dd/LEVELS space and its targets DRIFT (§1.-72 — no
% balanced growth path), so for a target growing at g the stationary expectation is
%
%     PE* = ec*g / (1 - (1-ec)*beta)
%
% and a wrong terminal value decays backward at (1-ec)*beta per quarter, which at
% beta = 0.98 and the twin's own estimated speeds is slow — half-lives of 4 to 14
% quarters, so at the slow end a terminal error is still 13% of itself 40 quarters
% earlier. MEASURED at §1.-81 on the converged T=80 path: every one of the ten PE states
% is dragged essentially to zero by its own terminal quarter (|PE_T - PE*|/|PE*| between
% 0.89 and 1.18 across the ten hosts), so the mis-specification is real and visible
% inside the window, not confined to the last few quarters.
%
% ⚠ WHAT IT IS *NOT*. It is NOT why the 2T solve failed — that was an absolute
% convergence wall below the double-precision floor (`pf_solve_twin`'s header). §1.-80
% named the terminal condition by elimination and the elimination was wrong. It is fixed
% here because it is wrong, not because it was the blocker.
%
% ⚠ g IS MEASURED, NEVER TYPED, and it is measured from THAT HOST'S OWN TARGET on the
% twin's own no-shock baseline — the §1.-70 pinning doctrine ("pin to the model's own
% sustained moments") applied to a boundary condition. It is taken over the last 20
% quarters of the supplied path, i.e. as far from the launch transient as the path goes.
%
% INPUTS   binfo  from build_joint_mce (hosts, ec parameter names, target names, beta)
%          Y      a converged no-shock endo_simul, ny x (mlP+Tn+mldP)
% OUTPUTS  pes    terminal PE, ordered as find(startsWith(M_.endo_names,'PE_MCE_'))
%          tbl    per-host record, for the report

global M_
ipe = find(startsWith(M_.endo_names, 'PE_MCE_'));
pes = zeros(numel(ipe), 1);
tbl = struct('host', {}, 'ec', {}, 'g', {}, 'pestar', {}, 'pe_T_zeroterm', {});

for k = 1:binfo.n_hosts
    pv = sprintf('PE_MCE_%s', binfo.hosts{k});
    iP = find(strcmp(M_.endo_names, pv), 1);
    iT = find(strcmp(M_.endo_names, binfo.target{k}), 1);
    ec = M_.params(strcmp(M_.param_names, binfo.ec{k}));
    tgt = Y(iT, mlP+(1:Tn));
    dT  = diff(tgt);
    K   = min(20, numel(dT));
    g   = mean(dT(end-K+1:end));
    aa  = (1-ec)*binfo.beta;
    ps  = ec*g/(1-aa);
    j   = find(ipe == iP, 1);
    assert(~isempty(j), 'pf_termpe: %s is not in the PE index set', pv);
    pes(j) = ps;
    tbl(end+1) = struct('host', binfo.hosts{k}, 'ec', ec, 'g', g, 'pestar', ps, ...
                        'pe_T_zeroterm', Y(iP, mlP+Tn)); %#ok<AGROW>
end
end
