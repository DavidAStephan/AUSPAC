<!-- model-sha1: 3ccc44b8f67598b087c466f3abcf4408c64c9b5b | repo-head: 67313c58 | written: 2026-10-06 (IR2.F1: F2; Tier 0; nothing built) -->
# ROW IR2.F1 (F2) — the backward solver at real launches

Evidence here:
- `agree.csv` / `agree_log.txt` (v2, the measurement of record);
- `solver_grid.csv` / `solver_log.txt` (finite-aware grid);
- `harness_repro/` (the forecast evaluation's own harness with the Newton shim, 2011Q1 and 2020Q3).

Tools: `tools/ir2_f1_agree.m`, `tools/ir2_f1_solver.m`, `tools/ir2_f1_state.m`, all DIAGNOSIS ONLY with the shim on the path.

Kept and superseded (do not read as results):
- `*_v1_nanblind.*`: every run scored "ok, diff 0". Two defects caused this, see §4.
- `agree_*_v1_tol1e-5.*`: the reference ran at the bare `.mod` tolerances, not production's.

## 1. Reproduction `[stated]`
The recipe is the forecast evaluation's T0: today's model and calibration, launched with `TWIN_LAUNCH`, H = 40, `res_carry` rebase,
trend on. The tolerances are production's: `twin_baseline.m:83-85` sets `dynatol.f` 1e-9, `dynatol.x` 1e-12, `maxit` 200. The bare
`.mod` defaults are 1e-5 / 1e-5 / 50.

| launch | default `solve_algo` 4 | errorcode / period | 9 | 3 | 0 | 2 | 14 |
|---|---|---|---|---|---|---|---|
| 2010Q3 | **fails** in 2010Q4 (h1) | 4 "spurious convergence" / 55 | ok | ok | ok | ok | ok |
| 2011Q1 | **fails** in 2011Q2 (h1) | 4 / 57 | ok | ok | ok | ok | ok |
| 2020Q3 | ok | — | ok | ok | ok | ok | ok |
| 2020Q4 | **fails** in 2021Q1 (h1) | 4 / 96 | ok | ok | ok | ok | ok |
| 2023Q1 | **fails** in 2023Q2 (h1) | 4 / 105 | ok | ok | ok | ok | ok |
| 2015Q4 (control) | ok | — | ok | ok | ok | ok | **fails** 2024Q3 |
| 2026Q2 (record, control) | ok | — | ok | ok | ok | ok | ok |

- **2020Q3 is a different object.** The forecast converges there. The evaluation's T0 failure at 2020Q3 is in its WALL4 inversion
  check, which re-simulates the eight history quarters. Newton fails at 2019Q3 inside that history (`harness_repro/run_2020Q3.log`,
  errorcode 4, period 90). This is the harness, not the forecast. FINDINGS F2's "5 T0 launches" is corrected to **4 forecast launches
  plus 1 harness history re-simulation**.
- **The inversion step does not cause the failure.** An earlier hypothesis was that the WALL4 step mutates Dynare's global state. It
  was tested (`ir2_f1_state.m`): the only fields it changes are `oo_.endo_simul` and `oo_.exo_simul`, and the forecast fails without
  it. The hypothesis is withdrawn.

## 2. Candidates measured `[stated]` (`agree_log.txt`)
### (b) Tolerance, default solver
`solve_algo` 4 at `dynatol` 1e-5/1e-5, 1e-7/1e-9 and 1e-11/1e-14 **fails at every failing launch**. **(b) rescues nothing.**

### Where the default converges (2020Q3, 2015Q4, 2026Q2)
Every converging alternative agrees with the default on the scored variables to:
- log GDP ≤ 2.2e-7 (×100);
- log CPI ≤ 7.9e-7 (×100);
- unemployment ≤ 7.5e-7 pp;
- cash rate ≤ 1.4e-7.

The worst scale-relative difference over all variables is ≤ 6.3e-7 (always `AU_U_GAP` or `AU_DSR_GAP`).

This is the **default's own tolerance error**: the default re-solved at 1e-11/1e-14 moves by the same amount (2026Q2: unemployment
4.4e-7, against 4.4e-7 for `solve_algo` 9). So the alternatives sit nearer the exact solution, and the forecast evaluation's C5 figure
(4.4e-7) has its explanation. At the bare `.mod` tolerance of 1e-5 the default is off by up to 1e-2 pp in unemployment. Production
never runs there, because `twin_baseline` sets 1e-9.

### Where the default fails (2010Q3, 2011Q1, 2020Q4, 2023Q1)
Agreement of the alternatives with 9:
- 3: identical (0.0) at every launch. It is not an independent check.
- 0: ≤ 1.5e-7 relative (≤ 1.2e-7 on the scored variables).
- 14: ≤ 1.5e-9.
- 2: ≤ 1.0e-6 on log CPI ×100, so the loosest.

### (c) A better initial guess
Not measured. It needs a patched Dynare routine, which is outside production. (a) makes it unnecessary.

## 3. Production callers `[stated]`
85 files under `dd_twin/` call `simul_backward_model` directly. The production paths are:
- `twin_baseline` users;
- `scenario/condition_path.m`, `scenario_run.m`, `optcontrol_run.m`, `scenario_bands.m`;
- `gates/pilot_gate.m`;
- `probes/class_table_probe.m`, `parity/shock_run_arm.m`, `parity/monetary_irf.m`;
- `probes/unconditional_close.m`.

The rest are research probes. Most callers do not test finiteness; 0 of 4 scenario files do.

## 4. Two instrument defects found on the way `[stated]`; these bound what the fallback must do
- **D1. A Newton failure does not throw once the routine is present.**
  - `backward_model.simul_nonlinear_model` catches the failure, prints "Newton failed in period …", truncates `oo_.endo_simul` and
    `break`s. The caller receives NaN from that period on, with no error.
  - Production Dynare 7.0 arm64 throws only BY ACCIDENT: the failure branch calls a routine the release lacks
    (`dynamic_backward_model_for_simulation`), so the throw is "Undefined function".
  - With the shim on the path, or with a Dynare release that ships the routine, every caller that relies on the throw silently
    receives NaN paths.
  - The forecast evaluation's WALL4 is an example: `max(abs(...))` omits NaN, so with the shim 2020Q3 reports "WALL4 … 1.615e-09 : 1 …
    WALLS PASS" on a history simulation that failed at 2019Q3 (`harness_repro/walls_2020Q3.txt`). The evaluation's recorded results are
    NOT affected, because it ran without the shim and every failure threw.
- **D2. MATLAB's `max` omits NaN.**
  - My first grid scored all-NaN paths "ok, max|diff| 0" and concluded that every solver converged everywhere. That was wrong.
  - Fixed by an explicit finiteness test, and by `'includenan'` for the difference.

## 5. Classification `[inferred from 1–4]`
- **(ii) tool defect.** Production depends on Dynare's default trust region, which stops at a spurious point in the first forecast
  quarter at 4 of 7 tested launches, although a solution exists. Five other algorithms find that solution, and they agree with each
  other and with a tighter-tolerance default to below the production tolerance's own error.
- **Not a model defect.** R130 (§1.-665) filed the same signature on the E4b model; this extends it to the record model at real
  launches. R130's ruling closed E4b. It said nothing on a fallback, so nothing here re-opens it.

## 6. Candidate menu for IR3.F (IR4.2's bar: every converging run bit-identical; the failing launches converge and agree with 9 to ≤ 1e-6)
| candidate | kind | note |
|---|---|---|
| **(a) one wrapper `dd_twin/aux/twin_simul_bw.m`** — call the default first; if the call throws OR returns any non-finite value in the simulated block, retry with 9, then 0, then 2 (never 14, which fails the 2015Q4 control; never 3, which is identical to 9 and checks nothing); print `TWIN_SIMUL_BW: solve_algo <k> (fallback after <reason>)`; restore `options_.solve_algo` in an `onCleanup`; **throw** if every solver fails, so D1's silent-NaN can never reach a caller | tool | bit-identical by construction where the default converges (it acts only on failure); point the production callers (§3) at it; the research probes stay as they are |
| (b) tighter or looser `dynatol` | — | measured: rescues nothing |
| (c) a better initial guess | — | needs a patched Dynare routine; not pursued |
| (d) make 9 the default everywhere | tool | rejected: it moves every converging run by ~5e-7 (C5 fails its 1e-9 bar), so every pin, class table and scenario example changes for no gain |

**Scope note.** The forecast evaluation found 9 also failing on post-COVID **T2** builds (2022Q2 re-fit, Newton failed at iteration
9). Those are separate per-origin estimated builds whose gate and re-fit stall. That is not this record-model fragility, and (a) does
not claim to fix it.

**Recommendation:** (a), as IR4.2.
