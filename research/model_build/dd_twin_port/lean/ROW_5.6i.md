<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1: 737d70bf9331 | repo-head: 753c2db | written: 2026-09-07 -->
# ROW 17 (ledger 5.6i) — WHAT IN THE RAMP REFUSES eps_c UNDER HY: THE SEED, OR THE SOLVER?
Tag: L49A (battery of record — PROBE-ONLY, no `.mod`, no coefficient, no battery owed)
Clauses: dd_twin/aux/STANDING_CLAUSES.md @ 10cca76e
Files: dd_twin/probes/epsc_ramp_seed_probe.m, dd_twin/probes/run_epsc_ramp_seed_probe.m, dd_twin/probes/epsc_ramp_seed_report.txt, research/model_build/dd_twin_port/lean/ROW_5.6i.md
Snapshot: research/model_build/dd_twin_port/lean/snap_5.6i/

## Object
§1.-355 measured that `eps_c` refuses **only** in `HY ∧ ramp` — HY-direct converges, PF-ramp converges, and a direct solve at **T=100**, the very rung the ramp dies at, converges in both regimes. It named the remaining candidate as *"the ramp's cold-grown start"* and filed it **unmeasured**.

⛔ **AND THAT FILING WAS ALREADY ONE CONFOUND SHORT — READ OFF `pf_solve_ramp.m` ITSELF.** The ramp's rung 100 differs from §1.-355's converging cell `C100` in **TWO** ways, not one:
1. **SEED** — `pf_grow_continue`d from the **rung-50** solution (`pf_solve_ramp.m:60`) versus a **truncated converged T=200** path;
2. **SOLVER** — `pf_solve_pereq` with `o.pereq = 0`, i.e. **run to the per-equation fixed point with no stopping tolerance** (`:67`), versus `pf_solve_twin` stopped by `dynatol`.
⇒ naming the seed alone would **repeat 5.6e's own confound one level down**, which is the whole reason 5.6e exists. So this row crosses them.

**FOUR CELLS, all HY, all T = 100, all at the SAME impulse (0.01920320477, computed once):**
| cell | seed | solver | role |
|---|---|---|---|
| **R1** | grow-continued from rung 50 | `pf_solve_pereq` | ⭐ in-run CONTROL — **the ramp's own rung 100, reproduced outside the ramp**; must REFUSE with B's rung mode |
| **R2** | truncated converged T=200 | `pf_solve_pereq` | isolates the **SEED** (solver held at the ramp's) |
| **R3** | grow-continued from rung 50 | `pf_solve_twin` | isolates the **SOLVER** (seed held at the ramp's) |
| **R4** | truncated converged T=200 | `pf_solve_twin` | ⭐ in-run CONTROL — §1.-355's `C100`; must CONVERGE at `relres ≈ 8.140e-16` |

## Predictions
| # | prediction (band) | what else would produce this |
|---|---|---|
| P1 | ⭐ **CONTROLS, BOTH DIRECTIONS, MUST BE ABLE TO FAIL**: **R1 REFUSES** reproducing §1.-349/§1.-355's rung-100 failure mode, and **R4 CONVERGES** reproducing `C100` (`iter 5, relres 8.140e-16`, parsed from the COMMITTED `epsc_path_regime_report.txt`, never a memory) | if either control disagrees with the entry it reproduces, **the cells are not the same object and no attribution may be read** — report that and stop |
| P2 | **SEED**: R2 converges and R3 refuses ⇒ the grow-continued rung-50 start is the operative factor and the per-equation solver is exonerated | R3 converging too would exonerate the seed as well |
| P3 | **SOLVER**: R3 converges and R2 refuses ⇒ `pf_solve_pereq`'s fixed-point path is the operative factor | — |
| P4 | ⛔ **KILL, PRE-REGISTERED AT 5.6e's COST**: if **BOTH** R2 and R3 refuse, **neither factor alone is sufficient** and the answer is an **INTERACTION** — report it as such, **never collapsed onto one conjunct**. If **BOTH converge**, the ramp's refusal is carried by neither, and the remaining suspect is the **rung-50 solve itself**, which must then be named and filed, not guessed | a single failing cell out of four licenses only *"this factor alone is not sufficient"* per converging cell |
| P5 | ⭐ **THE VERDICT MUST NOT TURN ON ONE CONSTANT (M10's lesson, §1.-358).** Convergence here is binary rather than quarter-indexed, so the window trap cannot bite — but the IMPULSE can. Every cell is re-run at **0.5× and 2×** the arm's own impulse and the four-cell verdict is reported as **impulse-invariant or not**; a verdict that flips with the impulse attributes nothing | a knife-edge in the impulse would make any single-impulse verdict a truncation artefact of a different kind |
| P6 | ⛔ **KILL / SCOPE**: no `.mod`, no coefficient, no pin, no wall, no leg scored; `mod_sha1 737d70bf9331` and `consumption_joint_hyb.mod` byte-identical at entry and exit; `dynare/` clean. **No tolerance, `maxit` or wall is changed to make any cell converge** (clause 4) | a cell that converges only after a tolerance moves is not evidence about seed or solver |

## VERDICT — 2026-09-07 (probe tag **L52P**, PROBE-ONLY; `L49A` the battery of record)
| # | MET? | evidence |
|---|---|---|
| P1 | ⭐ **MET, both controls, both directions** | **R1 `mode=DIVERGED`** — the ramp's own rung-100 failure reproduced **outside the ramp**, against `hyb_class_shocks_report.txt`'s committed `STALLED -> DIVERGED`; **R4 `converged=1 iter=5 relres=8.140e-16`** — §1.-355's `C100` reproduced **to the digit**. Both parsed from `git show HEAD:`, never from memory |
| **P1b** | ⭐⭐ **THE CONSTRUCTION CONTROLS, REPAIRED AND NOW LOAD-BEARING** | `R1/R3 GUESS CHECK: size=411x102 (== M_.endo_nbr 411), column spread 5.655e+03`; `R2/R4 … 5.029e+03`; and the contrast's own premise **`SEEDS DIFFER: max|G_grow − SEED_NS100| = 7.727e+02`**. All three **assert** — a malformed, column-constant or identical seed now stops the row |
| P2 | ⭐ **MET — the branch is SEED** | **R2 (the ramp's own `pf_solve_pereq`, converged T=200 seed): `mode=STALLED`, `relres 8.140e-16`** — converges, to the **same fixed point as R4**. **R3 (`pf_solve_twin`, the ramp's grow-continued seed): `converged=0, iter=201, relres=Inf`** — refuses. Hold the seed, swap the solver ⇒ still refuses; hold the solver, fix the seed ⇒ converges |
| P3 | **NOT the branch** | `pf_solve_pereq` is **exonerated**: given a converged seed it reaches the same `8.140e-16` the direct solver reaches |
| P4 | ⛔→✅ **kill clause not tripped** | neither BOTH-refuse (interaction) nor BOTH-converge; the four-cell table prints every branch and collapses none |
| P5 | ⭐ **MET — IMPULSE-INVARIANT** | **0.5× → SEED, 1.0× → SEED, 2.0× → SEED.** Pre-registered *because* M10 (§1.-358) had just been overturned twice by a constant in its own instrument |
| P6 | **MET** | `mod_sha1 737d70bf9331` and `consumption_joint_hyb.mod d953e60ac85b` identical entry and exit; `dynare/` clean; no pin, no wall, no leg scored; **no tolerance, `maxit` or wall changed** |

**Clause line:** clauses 1–5 not engaged. ⚖ **LAND.** **Settles:**
1. ✅ **§1.-355's REMAINING CANDIDATE IS MEASURED, AND IT IS THE SEED.** `eps_c` refuses under HY because of the **start `pf_solve_ramp` builds for its own rung 100** — `pf_grow_continue`d from the rung-50 solution — and **not** because of `pf_solve_pereq`.
2. ⛔⭐⭐ **THE FILED CANDIDATE WAS ONE CONFOUND SHORT, AND READING THE SOLVER'S SOURCE IS WHAT FOUND IT.** §1.-355 named *"the ramp's cold-grown start"*; `pf_solve_ramp.m:53-80` shows rung 100 differs from the converging cell in **TWO** ways — the **seed** *and* the **solver** (`pf_solve_pereq` at `o.pereq = 0`, no stopping tolerance). Naming the seed alone would have **repeated 5.6e's own confound one level down**, inside the row filed to close it.
3. ⛔⭐⭐⭐ **A CONTROL FAILED ON EVERY CELL AND THE RUN PRINTED `PASS` — THE SIXTEENTH FINDING OF ITS FAMILY, AND THE VERIFIER FOUND IT.** `guess_check` compared the seed's row count against `a_arm.Binit` — the **mapped backward subset** (342 rows, `pf_map_twin.m:38` drops the deleted endogenous) — where a guess is a **full `endo_simul`** (411). **Unsatisfiable**: it printed `MALFORMED … : 0` on all six cell-groups, **returned early so the non-flatness test never ran**, and its return was **discarded at both call sites** so the failure could not move the token. ⇒ it now checks `M_.endo_nbr`, tests **column spread** (a dropped or padded seed is column-constant), **asserts**, and gained the contrast's own premise (`SEEDS DIFFER`). ⚠ **It was guarding this row's named hazard** — `pf_solve_ramp.m:52` discards `opt.guess` unconditionally — so had the seeds not reached the solver, every cell would have been meaningless and nothing would have said so.
4. ⭐ **THE CHAIN IS COMPLETE, AND NO STEP OVER-CLAIMED.** §1.-349 saw a refusal it could not attribute (regime × path × horizon confounded); §1.-355 isolated it to `HY ∧ ramp` and **refused to collapse the conjunction**; this row isolates *within* the ramp to the seed, with the solver measured out.
5. ⚠ **AND "SEED" IS ITSELF A SMALL BUNDLE — NAMED, NOT ABSORBED.** R1/R3's seed is grow-continued from a **SHOCKED** rung-50 solve; R2/R4's is a **NO-SHOCK** T=200 path truncated. So the crossing separates **seed from solver** cleanly but does **not** separate *grow-continued vs truncated* from *shocked vs no-shock* **inside** the winning conjunct. That third factor is **unmeasured** and is stated here rather than folded into the headline.
6. ⚠ **FURTHER LIMITS.** This is **sufficiency at T = 100**, the rung where the ramp actually dies — the rung set is `pf_solve_ramp`'s own `unique([50:50:Tn, Tn])`, not a chosen constant. It does **not** show the grow-continued seed is bad in general: PF's ramp uses the identical construction and **converges** (§1.-355 cell D), so the object stays a **conjunction of the hybrid model with that seed**, now with the solver removed. R2's `STALLED` counts as ok by **the ramp's own rule** (`pf_solve_ramp.m:68`), not by `d.ok`, which the ramp's own comment says is routinely false at a fixed point.
7. ⚖ **WHAT IT DOES NOT LICENSE.** It does **not** authorise changing the HY exhibit's solver path — that changes how every HY number is produced, which is a ruling, not a row. It makes §1.-351's `eps_c`/HY D-table cell **reachable by a documented route**; filling it is still its own row.

**Next:** `5.6g`, `5.6h`, `4b-M1`, `3.8C`, and 5.3's owed ticket mappings. Phase 3's park binds builds and is untouched.
