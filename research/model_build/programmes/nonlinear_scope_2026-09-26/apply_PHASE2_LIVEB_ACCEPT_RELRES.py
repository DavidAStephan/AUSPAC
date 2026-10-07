#!/usr/bin/env python3
"""apply_PHASE2_LIVEB_ACCEPT_RELRES.py -- HARNESS FIX for the principal, the third of the accept_relres family
(apply_HY_ACCEPT_RELRES.py register 1.-650, apply_PF_FULLB_ACCEPT_RELRES.py register 1.-652; the 1.-95/R4-4 class: a
STOPPING rule read as the CORRECTNESS test). Register 1.-655.

WHY (measured, battery L161A and scratch clone fpclone): under NL4-E1+E2a+E2d, pf_phase2_probe's LIVE SEED ramp
`pf_solve_ramp(2*T, a, LIVEB)` stalls a rung on the stall rule, SPLITs and returns a TRUNCATED path (dynatol.f 1.195e-11
on the short horizon vs 9.16e-11 at 2T; 219 iter, ok = false) whose own relres is 8.781e-15. The seed assert checks only
relres, so the truncated path passes; pf_solve_fp then pads it flat to 2T as its warm start and the first Newton step
diverges (err 182.9 -> NaN, "terminal-condition fixed point: relres Inf" = the L161A D1 kill). With accept_relres on
LIVEB (scratch clone, nothing else changed) the seed reaches 2T (relres 1.998e-14) and the fixed point converges
(relres 1.190e-14), every host classifying REAL with the record's margins.

SAME CLASS, SECOND SITE (measured on the E1-only clone, cc7aa7aa, with edit 1 alone): LEG B's probe-local
`fullb` (:756, the live trend-ON legs, termPE = PESTAR) ramps T and 2T without the option; its 2T ramp truncates to 39
quarters and the ASYMPTOTIC-DRIFT table indexes past it ("Index must not exceed 39"); LEG B also reads converged = false
(209 iter) at relres 2.186e-14, which fails allpass on its own. The E1-only clone's live-seed ramp is
NON-CONVERGED->ACCEPT-RELRES at every rung: the class is present from NL4-E1 on; E1's gates-only runs never ran this probe.

Edits (probes/pf_phase2_probe.m only; each anchor exactly once; sentinel refuses a second run):
  1. LIVEB gains 'accept_relres', 1e-10 -- as seedopt (N1.6d) and S.fullb (1.-652). Acts ONLY on a rung the stall rule
     would fail AND whose relres < 1e-10 (the RELWALL the seed is asserted on); byte-identical where every rung converges.
  1b. LEG B's `fullb` (:756) gains the same option (its ladder/LEG C copies inherit it; pf_solve_auspac ignores it).
  2. the seed assert ALSO requires a complete path (no rampfail, 2T columns) -- the check pf_uref_auspac.m:71 already makes.
     This TIGHTENS a wall: a truncated seed now fails AT the seed with its own message instead of downstream as relres Inf.
The HISTORICAL (trend-OFF) seed's options are NOT touched: that leg is the pinned 1.-85/1.-88 record and its stopping
mode is part of the pin (the probe's own comment at :268-270).
Run from the repo root:  python3 research/model_build/programmes/nonlinear_scope_2026-09-26/apply_PHASE2_LIVEB_ACCEPT_RELRES.py [--root <auspac dir>]"""
import pathlib, sys
R = pathlib.Path(__file__).resolve().parents[2] / 'auspac'
if '--root' in sys.argv:
    R = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]).resolve()
SENT = 'LIVEB accept_relres (register 1.-655)'
p = R / 'probes' / 'pf_phase2_probe.m'
t = p.read_text()
if SENT in t:
    sys.exit('apply_PHASE2_LIVEB_ACCEPT_RELRES: pf_phase2_probe.m already carries the sentinel')
a1 = "LIVEB = struct('tolmode','relative','auxinit',true);\n"
a2 = ("assert(dP.relres < RELWALL, ...\n"
      "       'pf_phase2_probe: the seed solve missed the RELATIVE correctness wall (relres %.3e >= %.0e)', ...\n"
      "       dP.relres, RELWALL);\n")
a3 = "fullb = struct('tolmode','relative','auxinit',true,'termPE',PESTAR);   % §1.-95: live legs\n"
if t.count(a1) != 1 or t.count(a2) != 1 or t.count(a3) != 1:
    sys.exit(f'apply_PHASE2_LIVEB_ACCEPT_RELRES: anchors found {t.count(a1)}/{t.count(a2)}/{t.count(a3)} times, expected 1/1/1')
t = t.replace(a1, "LIVEB = struct('tolmode','relative','auxinit',true,'accept_relres',1e-10);   % " + SENT
              + ": rungs judged on the correctness wall (N1.2b/N1.6d)\n")
t = t.replace(a2, a2 + "rfP = 0; if isfield(dP, 'rampfail'), rfP = dP.rampfail; end   % " + SENT + "\n"
              "assert(rfP == 0 && size(ooP.endo_simul, 2) >= a.mlP + 2*T, ...\n"
              "       'pf_phase2_probe: the seed ramp returned a TRUNCATED path (rampfail at rung %d, %d columns) -- a relres on a short horizon is not a 2T seed', ...\n"
              "       rfP, size(ooP.endo_simul, 2));\n")
t = t.replace(a3, "fullb = struct('tolmode','relative','auxinit',true,'termPE',PESTAR,'accept_relres',1e-10);   % §1.-95: live legs; " + SENT + "\n")
p.write_text(t)
print('apply_PHASE2_LIVEB_ACCEPT_RELRES: edited probes/pf_phase2_probe.m (LIVEB + LEG B fullb options, seed completeness assert)')
