<!-- model-sha1: 3ccc44b8f67598b087c466f3abcf4408c64c9b5b | repo-head: 67313c58 | written: 2026-10-06 (IR2.F4: F7; Tier 0; nothing built in the main tree) -->
# ROW IR2.F4 (F7) — the pilot gate's WALL 1 misses on `AU_S_GAP` in post-COVID T2 builds

Evidence here:
- `wall1_record.txt` (record model);
- `wall1_T2_2020Q2.txt` (a 2020Q2 T2 build rebuilt with the evaluation's own `run_origin.sh`, clone kept in the session scratchpad,
  main tree witness-checked untouched);
- `T2_2020Q2/` (that build's `pilot_gate_report.txt` and logs);
- the table in §1, read from the evaluation's 58 kept `runs/exante/T2/<origin>/pilot_gate_report.txt`.

Tool: `tools/ir2_f4_wall1.m`. It re-does WALL 1's replication from `pilot_gate.m`'s copied data steps and writes nothing in the tree.
It reproduces the gate's number exactly in both trees: 2.737e-9 on the record, 1.536e-6 at 2020Q2.

## 1. The pattern across builds `[stated]`
| T2 builds (data end) | WALL 1 `AU_S_GAP` | `AU_PIW_GAP` |
|---|---|---|
| 2010Q1–2019Q1 | 2.2e-9 … 1.2e-8 | 3.0e-9 … 1.4e-8 |
| 2019Q2–2020Q1 | 3.0e-8 … 9.1e-8 | 8e-9 … 1.8e-8 |
| **2020Q2–2022Q1** | **1.03e-6 … 1.54e-6** (wall 1e-6: FAIL) | 1.3e-7 … 2.1e-7 |
| 2022Q2–2024Q2 | 8.5e-7 falling to 1.4e-7 | 1.1e-7 … 1.9e-8 |
| record (2026Q2) | 2.7e-9 | 4.3e-9 |

The replication window is the same history in every build (2013Q1–2015Q4). The FX law's coefficients are ported or calibrated, and
equal in every build. What differs is the ~14 % of parameters each T2 build re-estimates on its own sample (E2 audit), and those
estimates change while the COVID quarters dominate a short post-2020 sample.

## 2. Measurements `[stated]`
| | record | T2 2020Q2 |
|---|---|---|
| gap at the gate's setting (`solve_algo` 4, `dynatol.f` 1e-9) | 2.7e-9 | **1.54e-6** |
| `solve_algo` 4, `dynatol.f` 1e-11 | 9.6e-11 | **5.2e-8** |
| `solve_algo` 4, `dynatol.f` 1e-13 | throws (unreachable) | throws (unreachable) |
| `solve_algo` 9, 1e-9 | 6.0e-10 | 3.2e-7 |
| `solve_algo` 9, 1e-12 | 1.3e-13 | **2.0e-11** |
| cond(J) along the window, contemporaneous Jacobian | 1.2–1.5e6 | 1.7–2.0e6 |
| amplification a(`AU_S_GAP`) = ‖e_S′ J⁻¹‖₁ | 319 | 389 |
| main carrier of that row | the CPI-level equation `AU_PQ` (+105), `AU_PV_U` (−38), `pe_pq_o` / `AU_PQ_NM` (+32), `AU_W` (+13) | the same; one auxiliary lag identity rises from 9.8 to 70.9 |

- **The gap scales with the solver tolerance** in both trees (×30 smaller for ×100 tighter `dynatol.f`; ×10⁵ smaller under 9 at
  1e-12). It is the solver's achieved precision, not a property of the solution.
- **The law is not near-singular.** The Jacobian's condition and the amplification change by +23 %, not by the 560× the gap does.
  Where Newton stops inside its tolerance band, and how the error accumulates over the 12 quarters, decides the realised gap.
- **The gate's own sizing argument fails for this variable.** `pilot_gate.m:74-75` says "1e-9 absolute is … three orders below the
  1e-6 replication wall". For `AU_S_GAP` the per-quarter tolerance-only bound is a × 1e-9 = 3.2e-7 (record) and 3.9e-7 (2020Q2),
  under a factor of 3 below the wall before any accumulation. The argument holds for log-space variables with an order-1 row, not for
  `AU_S_GAP`. That variable is percent-class, so the same 1e-6 is also 100× tighter on it in log-equivalent terms (CLAUDE.md
  "Conventions").
- **WALL 1 is also NaN-blind.** Its `gap = max(abs(a - b))` omits NaN; this is the IR2.F1 D1 exposure. Production's accidental throw
  covers it today.

## 3. Classification `[inferred from 2]`
**(i) instrument.** WALL 1's 1e-6 is not "solver-tolerance-sized" for `AU_S_GAP` at the gate's `dynatol.f` 1e-9. The post-COVID builds
fail on solver precision. This is not a replication defect and not a near-singular FX law. The record passes by a factor of 365, so
production is not affected today; the defect is that the wall can fail a correct build.

## 4. Candidate menu for IR3.F (a wall-definition question: never widen a wall without a ruling)
| candidate | kind | note |
|---|---|---|
| **(a) tighten the replication solve, not the wall:** WALL 1's simulation runs at `dynatol.f` 1e-11 / x 1e-14 (reachable in both trees; 1e-13 is not), wall unchanged at 1e-6; correct the "three orders" comment to the measured amplification | gate instrument | 2020Q2 gap 1.5e-6 → 5.2e-8 (19× inside the wall); record 2.7e-9 → 9.6e-11; must be proven reachable on every post-COVID build and the record at IR4.5 (the gate's other walls are untouched) |
| (b) a derived per-variable wall, max(1e-6, k·a_v·dynatol.f), the `phase_attribution.m` K2 idiom | wall definition | a per-quarter bound does not cover the 12-quarter accumulation (2020Q2 needs k > 4); loosens a wall, so it needs a ruling |
| (c) run the replication solve under `solve_algo` 9 at 1e-12 | gate instrument | the largest margin (2e-11), but a second solver in the gate |
| (d) leave it; the failure is confined to research T2 builds | — | the forecast evaluation's 8 post-COVID origins stay unrunnable on this wall |
| (+) `'includenan'` in WALL 1's `max` (and an explicit finiteness test) | hardening | pairs with IR4.2's wrapper; no number changes |

**Recommendation:** (a) + (+), as IR4.5 (F7 if ruled).
