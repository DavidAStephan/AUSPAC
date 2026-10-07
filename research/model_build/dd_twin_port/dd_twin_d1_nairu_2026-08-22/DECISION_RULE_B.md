# DECISION RULE — D1 step 3, B under `PROBE A: MARGINAL`: the derived wall for the BACKWARD Newton

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 4a473631 (WORKING TREE DIRTY — §1.-89..93 uncommitted) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

**Pre-registered BEFORE any run and not edited after.** Probe A (`nairu_probe_A_report.txt`)
read `MARGINAL`: D = 312 exactly; `maxit` 200 → 1000 leaves D at 312; `dynatol.f`
1e-9 → 1e-8 solves the FULL horizon (D = 347 = T+1); no gap variable grows
geometrically (20q ratios 0.95–1.02). The death is the §1.-73/§1.-81 ABSOLUTE-
TOLERANCE class on the backward Newton: by Q312 the trended levels (`AU_N` ~1.2e8,
`AU_COE` ~1e9) put the double-precision floor above the typed 1e-9, and the port merely
moved the §1.-88 rounding coin. Per the rule's MARGINAL clause, B's first candidate is
the SOLVER, not a NAIRU law. This is the §1.-81 doctrine (derived wall + RELATIVE
residual as the correctness test) extended from the PF solver to the backward one —
the §1.-86 E2 backward leg already did it once, ad hoc.

## The change (harness only; no model equation or parameter moves)

1. **`auspac/model/bw_resid_auspac.m`** (new): the relative residual of a BACKWARD
   path — every equation's residual divided by the scale of the variables it contains
   (read from the compiled sparse Jacobian, exactly `pf_resid_twin`'s construction),
   evaluated through `perfect_foresight_problem` on the lead-0 compile (PF ≡ backward,
   §1.-80 Phase 0), auxiliaries reconstructed by the model's own
   `dynamic_set_auxiliary_series`.
2. **The derived wall replaces the typed 1e-9** in `twin_baseline.m` and
   `pilot_gate.m`: `dynatol.f = max(1e-9, 8*eps(S))`, with `S` the largest absolute
   endogenous level on the database at the launch point times a growth headroom
   `exp(0.012*T)` (a BOUND above every derived drift — the largest is `AU_WDR_L`'s
   1.064 %/q — stated as a bound, not a calibration; `T` = 0 for history-only sims).
   Every parity script inherits it through `twin_baseline` (global `options_`).
3. **NEW WALL R (relative residual) with a visible control**: `tot_parking` asserts
   `bw_resid_twin` relres < 1e-10 on sim0 and sim1; `pilot_gate` asserts it on the
   WALL-1 replication path. Control: the same residual on a DELIBERATELY perturbed
   path (one endogenous × (1 + 1e-6)) must read ≥ 1e-7 — the wall seen firing
   without a warm-iteration-cap control that cannot fail (§1.-88 lesson).

## What must hold

* On the PORTED twin (currently applied): `tot_parking` T_shk = 346 (no step-down),
  T2/T3 EVALUATED and inside their walls, `ALL WALLS PASS`; WALL R < 1e-10; control
  fires. **K6 of the §1.-90 ladder then reads PASS** — the kill was the
  absolute-tolerance class, a harness defect the §1.-90 rule itself said is "fixed
  and recorded instead". Lifting the kill is NOT taken here — it is presented to the
  principal (it changes stage 3's state).
* On the GREEN twin (after reverting the port): every battery report content-identical
  to the §1.-88 reference except stamps and the new WALL R lines; WALL R < 1e-10 on
  every path; control fires. If a green-state number moves, the harness change does
  not stand.

## Verdict

`B1 HARNESS: PASS — ported K6 green, green state unchanged, WALL R fires` or
`B1 HARNESS: STOPPED — <reason>`.
