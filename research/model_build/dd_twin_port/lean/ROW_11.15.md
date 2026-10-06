<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 4875e556 | twin mod_sha1 (real tree): 96e41f2110c7 (L75R) | written: 2026-09-13, extended 2026-09-14 -->
# ROW 11.15 — WHY THE FORWARD SOLVERS FAIL ON THE 11.14 MODEL → a HARNESS REPAIR (no model change). Tag `L76H`
Evidence: `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_11_14/` (`p1114_fwd*`, `p1115_*`). Script `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/apply_11_15.py`
(4 anchors, dry run on HEAD 4/4 OK, re-run NOOP). Snapshot `research/model_build/dd_twin_port/lean/snap_11.15/` (the three harness files at HEAD):
```
432422e68969b3bfaa12db45cc10749c395529a5  pf_solve_twin.m   -> 3df057b6af9b2fb3d36fae74ac528d7d3bac89a9
75b090613e6abcceb2ab356538b1cc1dbb531ac7  pf_solve_ramp.m   -> 4286bf2ed09294a397b4379c8e1ee43ae76059c5
449e665c8317e82688cc6c9ab2b438290a488742  pf_solve_pereq.m  -> ca64c9ee5eb293a2a50150ec7fa56321d3762a95
```
Scratch clones: `B1115` = the real tree at L75R (base; `consumption_joint_mce.mod` sha1 79d470c9…, equal to the real tree);
`S1114` = 11.14 in its **recursion form** (M3; every forward number identical to the L75A form, so the measurements transfer —
stated, not re-proved on the L75A form). ⚠ `S1113` is **not** a base clone: it carries 8.3's `au_s_rlong`.

## Measured (2026-09-13 / 09-14)
| # | test | result | what it rules out / in |
|---|---|---|---|
| M1 | bounded solution exists? | PF `eps_i` path bounded, production-like; HY no-shock `pf_solve_pereq` 1.6e-12 bounded | "no solution" (unlike 8.3, §1.-418) |
| M2 | launch-state intercept (`apply_11_14b.py`) | identical to the digit | the target's LEVEL (host residual absorbs it) |
| M3 | target as the recursion `AU_PQ_O(-1) + au_piss_au/100` | identical to the digit | conditioning of the target's own cancellation |
| M4 | WHERE the PF stall sits (`p1115_where_report.txt`) | relres 1.310e-10 @ `AU_WB_L` Q14; absres 4.76e-09 @ `AU_COE` Q9; **identical at maxit 5/20/50/200** | Newton still converging |
| ⭐ **M5** | **Dynare `lin_solve` short-circuit** (`p1115_linsolve_report_{S1114,B1115}.txt`) | at the stalled iterate **‖res‖₂ 1.304e-08 < √eps 1.490e-08** while **‖res‖∞ 4.758e-09 ≥ dynatol.f 2.356e-09**; `lin_solve(J,res)` returns **exactly 0**; **one** `J\res` step → **relres 7.6e-16**, reported legs move ≤ 1.8e-10 (RER 5e-12). Base control: not in the zone, converged in 5 iterations at 1.8e-14, polish moves nothing | ⇒ **the PF D1 kill is a zero-step dead zone in Dynare 7.0 `lin_solve.m:39-42`** (`if norm(b) < sqrt(eps), x = 0`), an absolute 2-norm test sitting above the twin's relative ∞-norm stopping wall |
| ⭐ **M6** | HY ramp death (`p1115_hyramp_report_{S1114,B1115}.txt`) | 11.14: rung 50 STALLED 4.5e-14; **rung 100 DIVERGED on burst 1**, first non-finite `AU_IAD_L`/`AU_IB_NM` **Q97** (grown tail). Warm-start residual in Q51–100 **20.7 @ `AU_KB` Q100** (Q1–50: 0.57). Base: warm start 3.4, rung 100 converges in 6 bursts | ⇒ a **basin failure of the ramp's 50-quarter extrapolated warm start** (`pf_grow_continue`) under undamped Newton — a different mechanism from M5, and not a property of the model (M1) |
| ⭐ **M7** | R0 `eps_g/imports_pct` +0.3814 → −0.3939 (`p1115_imports_report_{S1114,B1115}.txt`) | early hump **+0.3814 @Q4 in BOTH** (path identical to 3 d.p. through Q7); base already has a later trough **−0.3438 @Q22**; 11.14 deepens it to **−0.3939 @Q23**. The class table reads `argmax|x|`, which flips hump → trough. Decomposition closes (1.6e-10 / 6.1e-10); the extra trough is `diff(IAD_L)` (−0.31 → −0.32 @Q20, `AU_IB_NM` and `AU_HH_COR` legs) plus the ECM on `AU_IAD_L` | ⇒ **not a lost sign on the class-relevant lobe; an extremum crossing between two lobes at ratio 0.968** |

⛔ **M4's reading is WITHDRAWN.** It said the floor was "ULPs of a 1e7 nominal level". After §1.-94's rescale `AU_COE`'s scale is
~3.6e3 and `max|endo|` ~1.5e4; 4.76e-9 is ~2,600 ULPs of that equation, not the floor. The model does **not** raise the accuracy
floor (M5: 7.6e-16 on 11.14 vs 6e-16 base). ⇒ the principal's "scale-aware relres wall" question filed at M4 is **moot**: no wall
needs to move.

📐 **M7 and R50.** R50 (§1.-409) scores a class-sign loss `LOBE-CROSSING` (OPEN, not a kill) when the before-value is known, the
ratio ≥ KNIFE 0.95, and **the argmax quarter moved**. Here: known (+0.3814), ratio **0.968**, argmax **Q4 → Q23** — all three
hold. But `class_table_probe.m` prints R0 cells at **production's certificate quarter** (`qused = cq`, `:227`), so the scoreboard
read `@Q15` before and after and `check_three_regime.py:629`'s `qnow != wq` could not fire. ⇒ **on R0 cells R50's quarter clause
is unreachable** — an instrument wiring defect, filed as **row 11.16**. ⚠ Not fixed here: every pinned `D3_VAL` R0 quarter is a
cert-q, so switching the printed quarter without a same-battery re-pin would read every R0 cell as "moved" and grant false
exemptions. Nothing is exempted by this row; 11.14 is not re-landed by it.

## The repair (`apply_11_15.py`) — no wall, tolerance, pin or model moves
- **R1** `pf_solve_twin.m`: when Dynare did **not** converge **and** the iterate is in the dead zone (‖res‖∞ ≥ dynatol.f, ‖res‖₂ < √eps,
  all finite), take the Newton step `lin_solve` refused (`J\res` on the same stacked system), ≤ 5 times; status re-evaluated by
  **Dynare's own criterion** (‖res‖∞ < dynatol.f); `d.polish` reports the count. Negative controls (`opt.maxit`) exempt unless
  `opt.polish`. Models without leads skipped.
- **R2** `pf_solve_ramp.m`: a rung that fails is retried from the last good rung at the **midpoint** horizon, halving down to 10
  quarters; below that, `rampfail` exactly as before. Legacy negative-control final rung never split.
- **R3** `pf_solve_pereq.m`: bursts (`maxit = inner`) opt in to R1.

**Scratch result on 11.14** (`p1115_fix_report_S1114.txt`): PF `eps_i` **ok 1, relres 7.647e-16, polish 1**, path identical
(RER −0.4918 @Q7; `AU_PI_C` −0.0457/−0.0186/+0.0180); HY no-shock ramp **ok 1, 8.1e-14**, rungs
`STALLED,DIVERGED->SPLIT,STALLED×4`. ⚠ That probe's HY `eps_i` line shocked only `res_AU_I_GAP` (not the class arm's belief-state
innovation) — its RER −0.001 is **not** a class-table number and is not quoted.

## Predictions for `L76H` (base model, repaired harness; base = `L75R`)
| # | prediction | a miss means |
|---|---|---|
| H1 | model untouched: `mod_sha1 96e41f2110c7`, endo 388 / param 736; PILOT ALL PASS; `dynare/` clean | the battery did not measure the base |
| H2 | R0 column and every R0 token **byte-identical** to L75R (R0 never calls the PF harness) | an unseen caller |
| H3 | PF/HY cells equal to L75R at the printed 4 d.p. — R1/R2 fire only on solves that failed or froze, and a frozen iterate already sat within ~1e-9 of the floor. ⚠ Base HY rung 50 **was** in the dead zone (M6 base: ‖res‖₂ 2.9e-10, dyn_ok 0, relres 9.9e-13), so HY iterates move at ~1e-12 — invisible at 4 d.p. | a printed PF/HY cell moves ⇒ a solve that "passed" was not at its solution |
| H4 | scoreboard `NO KILL`; D2 14/15/17 unchanged; D1 no new refusal; D5 walls as L75R | any kill is a harness regression → revert from `snap_11.15/` |
| H5 | negative controls still fail on cue (they pass `opt.maxit`, exempt from R1) — PF gates / spiral control tokens as L75R | a control that stops failing ⇒ R1 leaked into a control |

## ✅ ADJUDICATION — `L76H`, 2026-09-14. **ROW 11.15 LANDS** (instrument; register §1.-420). Evidence `ROW_11_15/`.
| # | MET? | evidence (diffed report by report against the L75R copies in `B1115`) |
|---|---|---|
| H1 | **MET** | `mod_sha1 96e41f2110c7`, endo 388, param 736; PILOT report differs only in its stamp; `dynare/` clean |
| H2 | **MET** | `monetary_irf`, shock battery, phase attribution, equivalence: stamp-only diffs; R0 class-table column identical |
| H3 | **MET** | every printed PF/HY class cell equal to 4 d.p. ⭐ PF/HY `eps_pQ_nm` had been REFUSED (PF frozen 3.651e-11 @ 201 iter; HY 1.014e-10) and accepted via `FB-PEREQ` — now primary, tags gone; HY RUN A/D shocked 3.0e-12/2.7e-11 → 8e-16; all other moves at 1e-16..1e-13 |
| H4 | **MET** | `NO KILL`; D1–D6 lines identical to L75R; guard sweep identical (ledger count aside) |
| H5 | **MET** | `pf_phase2` stages built to fail still `false / Inf / 201`; rb3a cold maxit-3 control unchanged; `hz_ok` (pre-R4-4 disclosure) NaN → 5.974e-05 = the pinned LEG C `hz`, because the frozen solve's `ok` is now true |

## Next
1. ~~`L76H` adjudicated~~ — LANDED above; the human commits (`apply_11_15.py`, three harness files, this row, §1.-420, ledger 11.15/11.16).
2. Row **11.16** (instrument): R0 cells carry the twin's own argmax quarter beside the cert-q; R50 reads it; `D3_VAL` re-pinned in
   the same battery; selftest control for an R0 crossing.
3. Then 11.14 re-applied (`apply_11_14.py`) on the repaired harness: D1/D5/E2-E3 re-measured; `eps_g/imports_pct` scored under R50
   as wired by 11.16 — still OPEN, adjudication owed, never silently exempt.
