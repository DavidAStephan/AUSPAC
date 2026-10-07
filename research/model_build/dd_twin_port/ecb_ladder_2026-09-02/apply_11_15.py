#!/usr/bin/env python3
"""apply_11_15.py -- ROW 11.15 HARNESS REPAIR (no model change). Two solver-route defects measured on the 11.14 model
(research/model_build/dd_twin_port/lean/ROW_11.15.md, M5 and M6), each repaired only where it bites, so every solve that does not hit it is
byte-identical.

  R1  pf_solve_auspac.m -- Dynare 7.0's lin_solve.m:39-42 returns x = 0 whenever norm(b,2) < sqrt(eps), an ABSOLUTE
      short-circuit. With the 'relative' stopping wall dynatol.f = 1e-13*max|endo| (~2.4e-9) an iterate with
      norm_inf >= dynatol.f and norm_2 < sqrt(eps) gets a ZERO Newton step at every later iteration (M5: 11.14 PF
      eps_i, 201 iterations frozen at relres 1.310e-10; one J\\res step -> 7.6e-16). The repair takes the Newton step
      Dynare refused -- mldivide on the same stacked system -- ONLY in that dead zone and ONLY when Dynare did not
      converge, and reports how many steps it took (d.polish). No wall moves: the stopping rule is still dynatol.f,
      the correctness test is still the caller's d.relres. Negative controls (opt.maxit) are exempt unless the caller
      opts in (opt.polish = true, which pf_solve_pereq does because its bursts ARE maxit = 1).
  R2  pf_solve_ramp.m -- the horizon ramp chains rungs 50 apart with an extrapolated warm start and no line search.
      M6: on 11.14 the HY no-shock rung 100 warm start carries residual 20.7 in the grown tail and the first Newton
      step drives AU_IB_NM non-finite (DIVERGED), while base's is 3.4 and converges. The repair: a rung that does not
      reach CONVERGED/STALLED is retried from the last good rung at the MIDPOINT horizon, halving down to a 10-quarter
      step; a failure below that is still reported as rampfail, never swallowed. Rungs that succeed are untouched.
  R3  pf_solve_pereq.m -- opts its bursts into R1 (o.polish = true).

Usage: python3 apply_11_15.py --root <repo-or-scratch-root> [--apply]   (dry run without --apply)
Every anchor is asserted to occur exactly once; a file already carrying its replacement is a NOOP (checked in both
nesting directions, the 11.14 lesson).
"""
import argparse, hashlib, os, sys

R1_OLD = """oo = perfect_foresight_solver(M_, options_, oo);
d  = pf_resid_auspac(oo, Tn, a);
"""
R1_NEW = """oo = perfect_foresight_solver(M_, options_, oo);

% ---- ROW 11.15 R1: take the Newton step Dynare's lin_solve REFUSES --------------------------------------------
% ⚠ MEASURED, research/model_build/dd_twin_port/lean/ROW_11.15.md M5. Dynare 7.0 `lin_solve.m:39-42` returns x = 0 whenever
% norm(b,2) < sqrt(eps) = 1.49e-8 -- an ABSOLUTE test on the 2-norm. The 'relative' wall above is
% dynatol.f = TOL_REL*max|endo| ~ 2.4e-9 on the infinity norm. An iterate between the two gets a ZERO step
% at every later iteration: 11.14's PF eps_i sat 201 iterations at relres 1.310e-10 "identical at maxit
% 5/20/50/200", and ONE mldivide step on the same stacked system took it to 7.6e-16. Earlier stalls in this
% file's history attributed to the stopping rule may include this class (not re-measured).
% Fires ONLY when Dynare did not converge AND the iterate is in that dead zone; no wall moves -- the status
% it sets is Dynare's own criterion (norm_inf < dynatol.f) evaluated after the refused step.
% Negative controls stop Newton short on purpose via opt.maxit and are EXEMPT unless opt.polish is set.
polish = ~(isfield(opt, 'maxit') && ~isempty(opt.maxit));
if isfield(opt, 'polish') && ~isempty(opt.polish), polish = logical(opt.polish); end
npolish = 0;
if polish && ~oo.deterministic_simulation.status && M_.maximum_lead > 0
    for kp = 1:5
        yyp = oo.endo_simul(:, a.mlP+(1:Tn));
        [resp, Jp] = perfect_foresight_problem(yyp(:), oo.endo_simul(:, a.mlP), oo.endo_simul(:, a.mlP+Tn+1), ...
                         oo.exo_simul, M_.params, oo.steady_state, Tn, M_, options_);
        if any(~isfinite(resp)) || norm(resp, Inf) < options_.dynatol.f || norm(resp, 2) >= sqrt(eps)
            break                                   % converged, or not the dead zone: Dynare's own verdict stands
        end
        oo.endo_simul(:, a.mlP+(1:Tn)) = yyp - reshape(Jp \\ resp, size(yyp));
        npolish = kp;
    end
    if npolish > 0
        yyp = oo.endo_simul(:, a.mlP+(1:Tn));
        resp = perfect_foresight_problem(yyp(:), oo.endo_simul(:, a.mlP), oo.endo_simul(:, a.mlP+Tn+1), ...
                   oo.exo_simul, M_.params, oo.steady_state, Tn, M_, options_);
        oo.deterministic_simulation.status = all(isfinite(resp)) && norm(resp, Inf) < options_.dynatol.f;
    end
end
d  = pf_resid_auspac(oo, Tn, a);
d.polish = npolish;
"""

R2_OLD = """prev = []; prevT = 0;
oo = []; d = struct('ok', false);
modes = strings(0);
for r = 1:numel(rungs)
    Th = rungs(r);
    o  = opt;
"""
R2_NEW = """prev = []; prevT = 0;
oo = []; d = struct('ok', false);
modes = strings(0);
% ⚠ ROW 11.15 R2 (research/model_build/dd_twin_port/lean/ROW_11.15.md M6): a rung that fails is retried from the last GOOD rung at the
% MIDPOINT horizon, halving down to MINSTEP quarters. Measured need: on the 11.14 model the HY no-shock rung 100
% warm start (pf_grow_continue's 50-quarter extrapolation) carried residual 20.7 in the grown tail and the first
% undamped Newton step drove AU_IB_NM non-finite. A rung that succeeds is untouched, so a ramp that never fails
% is byte-identical; a failure at a step below MINSTEP is still reported as rampfail.
MINSTEP = 10;
r = 0;
while r < numel(rungs)
    r  = r + 1;
    Th = rungs(r);
    o  = opt;
"""
R2b_OLD = """    if ~okrung
        d.rampfail  = Th;   % which rung died — reported, never swallowed
        d.rungmodes = modes;
        return
    end
"""
R2b_NEW = """    if ~okrung
        mid = prevT + floor((Th - prevT) / 2);
        if Th ~= Tn || isempty(maxit_final)
            if (Th - prevT) >= 2*MINSTEP && mid > prevT
                modes(end) = modes(end) + "->SPLIT";  %#ok<AGROW>
                rungs = [rungs(1:r-1), mid, rungs(r:end)];
                r = r - 1;
                continue
            end
        end
        d.rampfail  = Th;   % which rung died — reported, never swallowed
        d.rungmodes = modes;
        return
    end
"""

R3_OLD = """o = opt;
o.maxit = inner;
"""
R3_NEW = """o = opt;
o.maxit = inner;
o.polish = true;   % ROW 11.15 R1: a burst IS maxit = inner, so it must opt in to the refused-step repair
"""

EDITS = [
    ('auspac/model/pf_solve_auspac.m',  [(R1_OLD, R1_NEW)]),
    ('auspac/model/pf_solve_ramp.m',  [(R2_OLD, R2_NEW), (R2b_OLD, R2b_NEW)]),
    ('auspac/model/pf_solve_pereq.m', [(R3_OLD, R3_NEW)]),
]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--root', required=True)
    ap.add_argument('--apply', action='store_true')
    args = ap.parse_args()
    root = os.path.abspath(args.root)
    n_ok = n_noop = 0
    for rel, subs in EDITS:
        p = os.path.join(root, rel)
        s = open(p, encoding='utf-8').read()
        for old, new in subs:
            if s.count(new) == 1:
                print('NOOP  %s (replacement already present)' % rel); n_noop += 1; continue
            c = s.count(old)
            if c != 1:
                print('FAIL  %s anchor count %d (expected 1)' % (rel, c)); sys.exit(1)
            s = s.replace(old, new); n_ok += 1
            print('OK    %s' % rel)
        if args.apply:
            open(p, 'w', encoding='utf-8').write(s)
            print('      wrote %s sha1 %s' % (rel, hashlib.sha1(s.encode('utf-8')).hexdigest()))
    print('%s: %d OK, %d NOOP' % ('APPLIED' if args.apply else 'DRY RUN', n_ok, n_noop))


if __name__ == '__main__':
    main()
