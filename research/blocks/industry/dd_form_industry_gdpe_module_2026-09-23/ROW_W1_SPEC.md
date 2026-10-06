# ROW W1 — the probe's residual SCALE FLOOR (register §1.-529). Instrument only; no model change.
<!-- written 2026-09-23 BEFORE the landing battery L117A; model of record consumption_joint.mod md5 1b33f84ecf77 -->

## What W1 fixes, and what it does NOT
`pf_resid_twin.m` divides each equation's residual by the largest |value| of its own variables (§1.-81) and guarded only an EXACTLY zero
scale. An identity whose variables all sit near zero reads relres ~1e-3 on a correct solve — §1.-216's finding (`AU_SUP_REC_E`, NBT1),
named there as "a scale FLOOR, so an equation whose own variables sit at the solver's noise level is judged ABSOLUTELY", and never built.

**The change.** `S = max(S, dynatol.f / RELWALL_REF)` with `RELWALL_REF = 1e-10`, the wall every caller asserts (30+ sites, all 1e-10).
Equivalently the standard mixed test: an equation passes iff `|r| < 1e-10·S` **or** `|r| < dynatol.f`. The floor is DERIVED from the
stopping rule the solve itself was given; nothing is typed. Factored into `dd_twin/model/pf_relres_field.m` so it can be self-tested
without a model; `pf_resid_twin.m` also returns the UNFLOORED worst (`d.relraw`) and every equation the floor binds on, and
`pf_phase2_probe.m` prints them on separate `W1 FLOOR` lines under the LIVE SEED and terminal-fixed-point lines.

⛔ **Disclosed deviation from the workflow's self-test sentence.** The workflow asks that "the `sup_rec_E` case reproduced synthetically
(absolute residual 1.7e-10) must pass under the floor". MEASURED from `FINDINGS_M6_S8_C_D.md:144`: NBT1's stopping rule was
`dynatol.f = 5.858e-11`, so its absolute residual 1.746e-10 was **2.98× outside the solver's own stopping rule** (the harness then had no
post-terminal Newton step; ROW 11.15's R1 device added one on 2026-09-14). A derived floor cannot pass it; only a typed factor ≥ 2.98 could,
and that is the tuning W1 is forbidden to do. The self-test therefore records NBT1 as STILL FAILING (control C2) and tests the class the
floor exists for — a near-zero identity at the solve's achieved absolute residual inside its stopping rule (C3: fails unfloored, passes
floored). ⚠ Whether a re-ported `sup_rec_E` would pass today is NOT known; it would be decided by its own battery.

⚠ **Stated limit.** For a floored equation the wall is only as tight as `dynatol.f` (9.8e-11 on L116B's LIVE SEED). That is the solver's
own promise, not a new tolerance, and the unfloored field is printed so nothing is hidden.

## Self-test (run before the battery) — `dd_twin/probes/w1_floor_selftest.m`, report beside it: **8/8 PASS**
C1 NBT1 reproduced unfloored (2.600e-03) · C2 NBT1 WITH the floor still fails (2.98e-10) · C3 the class passes floored, fails unfloored ·
C4 unit-scale 1e-3 fails · C5 the §1.-111 early-stop class on a large equation fails and the floor is inert there · C6 a near-zero equation at
2×dynatol.f fails · C7 the exact-zero guard is kept · C8 the argmax is taken over the floored field and the raw worst is reported beside it.
(C8's first version expected the wrong equation — my arithmetic in the control, not the instrument; corrected before the battery.)

## Predictions for L117A (the unchanged model; written before it)
- P1 Every `pf_resid_twin` caller's VERDICT is unchanged: pilot, PF battery, shock battery, attribution, equivalence, coherence, class table, LR.
- P2 The LIVE SEED and terminal-fixed-point `CORRECTNESS relres` lines: the printed value is unchanged IF their argmax equation is not floored
  (L116B: `AU_Q_NM @Q378`, a level, 2.198e-15 / 2.104e-15). If a floored equation held the max, the printed value FALLS and the new line
  shows the old value as the UNFLOORED worst — disclosed, not a kill (the verdict is `true` either way).
- P3 New `W1 FLOOR` lines appear; I do not predict how many equations the floor binds on (it is a count of small-scale equations, measured).
- P4 Every negative control still FIRES: pf_gates NC3 (L116B 1.65e-03), rb3a K5 (9.45e-04), h4's NC — their values may fall where their
  argmax is a floored equation, but a cold maxit-3 solve is far outside `dynatol.f`.
- P5 Scoreboard = L116B: D0 OPEN 12 standing / no new failure; D1–D5 PASS; D2′ PASS; guards: only Z and Q fail.
- P6 The L117A token block differs from L116B's only where W1 printed or a relres value fell under P2.

## Kill clauses
Any wall verdict changes on the unchanged model; any negative control stops firing; the self-test fails.

## OUTCOME (2026-09-23, battery L117A stopped after its PF phase-2 probe): **WITHDRAWN — the premise is refuted by the row's own measurement**
Evidence: `evidence/W1_L117A_pf_phase2_report.txt` (the probe report with the floor in place) and `evidence/w1_floor_selftest_report.txt` (8/8).
- The floor changed no verdict (P1/P2 held): LIVE SEED relres 2.198e-15 and terminal fixed point 2.104e-15, both on `AU_Q_NM`, unfloored.
- ⭐ **But every one of the 630 equation-instances the floor bound on already converges RELATIVELY on its own scale: unfloored worst
  1.791e-15, median 1.498e-18.** On today's harness — which since ROW 11.15 (2026-09-14) takes an explicit Newton step after every terminal
  update — small-scale equations reach machine precision relative to themselves. The floor protects nothing measured.
- It would have cost power: the terminal-fixed-point solve's stopping rule is 9.927e-09 (max|endo| ~1e5 over 2T), so its floor was 99 and
  396 equations would have been judged only to 9.9e-9 absolute — undoing §1.-95's relative test for most small equations.
- And it could not rescue the case it was written for (C2: NBT1's residual was 2.98× its own stopping rule).
- ⇒ NBT1's `sup_rec_E` failure was most likely **Newton truncation under the pre-R1 harness**, not a scale artefact `[inferred]`; if a future
  near-zero identity fails the relative wall, that is the wall working, to be diagnosed, not floored.
- IG0 does not need W1: `AU_SD`'s equation carries `AU_Q_WEDGE` and `AU_TLS` (~45 $bn).
Reverted: `pf_resid_twin.m`, `pf_phase2_probe.m` to HEAD; `pf_relres_field.m` and `w1_floor_selftest.m` deleted (a superseded tool that
still runs is a hazard). Model md5 unchanged at 1b33f84ecf77. L117A wrote no `.done` token and is not a scored battery.
