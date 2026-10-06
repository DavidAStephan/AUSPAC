# S2 Design Verification (adversarial, quantitative) — register item 4.7

**Verifier:** Stage-2 design verifier (math), orchestrated session 2026-07-25
**Target:** `research/model_build/ll_production/stages012_2026-07-25/S2_design_u_gap_oos.md`
**Tree state:** main, HEAD `e6cfa91`. No `.mod`, no data, no script modified by this verification.

---

## 0. VERDICT

**NOT APPROVED AS-IS — 9 required corrections.** The design's *central architectural claim is
correct and now independently confirmed*: adding `u_meas_rep <- eps_n_nm` as an 11th controlled
observable converts `u_gap` from a free-drifting latent state (corr with measured u = **−0.26**,
range −10.1 to +14.7 pp) into a data-disciplined one (corr = **+0.935**, range −2.13 to +2.78 pp).
The benchmark path is also genuinely externalised. But four quantitative claims in the spec are
false at HEAD, one acceptance criterion is unachievable, one is mis-specified against the wrong
artifact, the comparability consequence is understated by an order of magnitude, and the u-column
result the design would publish is dominated by an add-factor artefact the spec never tests for.

Everything below is measured, not argued. Probe: one REGIME=0 compile at HEAD, both the 10-obs
and the proposed 11-obs replay run over the on-disk panel, plus the full
`forecast_backtest_mh.m` evaluation loop under both maps. Raw output:
`…/scratchpad/s2v_probe.txt`, `…/scratchpad/s2v_hp.m`, `…/scratchpad/s2v_dryrun.m`.

---

## 1. Question 1 — Benchmark validity: **PASSES** (with two required disclosures)

Traced end-to-end. Under the proposed design the u-column benchmark path is:

```
ABS 6202 A84423050A  (data/model_data_quarterly.csv, measured, 1978Q1–2026Q1)
   -> HP(1e5) two-sided filter          [a filter on measured data only]
   -> u_obs = u_q - NAIRU_bar           [pp gap]
   -> estimation_data.mat field         [data file]
   -> D2 row 11                         [data matrix]
   -> RW      = D2(11, o)               <- data
   -> AR(1)   = OLS on D2(11, 1:o)      <- data
   -> actual  = D2(11, o+h)             <- data
```

No `YP`, no `UV`, no `T`/`R` product enters any of the three. The model column
(`yf(oi(11))`) is the only model-derived object. **[stated]** This is the whole point of item 4.7
and the design achieves it, *provided* spec §9 step 4.3's instruction to "**delete** every use of
`YP(rU,·)` in benchmark construction" is executed literally in `D26_oos_harness.m` — that is
where the leak currently lives (lines 125, 131: `uc = YP(rU,1:t0)`, `rw_u = YP(rU,t0)`).

Two properties the spec asserts but does not quantify, both of which must be stated in the
results file rather than asserted:

- **The full-sample HP trend is a look-ahead, not a model leak.** At origin `t0` the benchmark
  uses `NAIRU_bar` built with data through 2026Q1. It is shared by model and benchmarks, so it
  is not an unfair benchmark advantage, but the "measured data only" claim should read
  "measured data only, full-vintage two-sided filter".
- **"gap-space errors ≈ u-rate-level errors … the trend moves by basis points over 2 years" is
  optimistic but survives.** Measured at λ = 1e5 over the 36 evaluation origins: mean |Δtrend|
  = 0.023 pp at h=1, 0.095 pp at h=4, **0.200 pp at h=8** (max 0.268). The gap-space RW is
  therefore a *drift-adjusted* RW, not a level RW: its RMSE is **0.9 % lower at h=1 and 4.0 %
  lower at h=8** than a pure level RW (0.3916 vs 0.3949 pp; 1.2196 vs 1.2707 pp). The
  direction is conservative (the benchmark is slightly harder to beat), so the design is safe,
  but the appendix must print the 4.0 % number instead of the word "basis points".

---

## 2. Question 2 — Jump-off math: **algebra CORRECT, but the spec omits the finding that kills its own interpretation**

### 2.1 What checks out

The spec's §3.1 algebra is verbatim the code in `forecast_backtest_mh.m` lines 37–40 /
`run_forecast.m` line 34 and the 11-obs system behaves exactly as claimed:

| Claim (spec) | Measured at HEAD | Verdict |
|---|---|---|
| `R(u_meas_rep, eps_n_nm)` = −64.4 | **−64.4** | ✓ |
| `R(u_meas_rep, eps_lfp)` = +100 | **+100** | ✓ |
| `R(u_meas_rep, eps_ustar)` = −0.0817 | **−0.0817** | ✓ |
| zero impact on all ten existing observables | all **exactly 0** | ✓ |
| rcond(B11) = 4.5e-3 | **4.473e-3** (cond 152.3) | ✓ |
| ten observables still hit exactly | fit resid **1.51e-14** (10-obs: 3.78e-15) | ✓ (A1 passes) |
| no pathological re-attribution | max\|state\| **115.6 → 114.6, ratio 0.992** | ✓ (A5 passes, improves) |
| `u_gap` becomes data-disciplined | corr(u_gap, u_obs) **−0.2644 → +0.9346** | ✓ (A6 passes, margin 3.5 %) |

The `eps_lfp`-rejection algebra in §3.3 is also correct, and for a reason the spec did not
state: `R(lfp_gap, eps_n_nm) = −2.2e-17` (exactly zero), so under `eps_n_nm` control
`lfp_gap` follows `lfp_gap = (ρ_lfp − φ_lfp·α_lfp_u)·lfp_gap(−1) + α_lfp_u·u_obs(−1)/100`
— a stable AR(1) driven by the *data* (ρ_lfp = 0.85, α_lfp_u = −0.15, φ_lfp = 0.50, .mod:1220–21,
2681, 2745), whereas under `eps_lfp` control `lfp_gap = u_obs/100 + ln_n_level` inherits the free
employment drift. The choice is sound.

### 2.2 What the spec never tested — and it is decisive

§3.3's verification is an **impact-matrix probe only**. It never ran the replay, so it could not
see the size of the shocks the exact-hit requirement demands. Running it:

```
eps_n_nm implied by the 11-obs replay:  sd = 0.09260 , max|.| = 0.19074
declared stderr (au_pac.mod:4272)    :       0.004852
                                     ->  sd = 19.1 x stderr ,  max = 39.3 sd
```

**[stated]** The observable is being hit by driving a *structural* non-market-employment
innovation to 19–39 standard deviations, every quarter, for 132 quarters. That is the model
telling us its employment block cannot reconcile the ABS unemployment rate with the other ten
observables. Three consequences the design must own:

1. **The published u forecast is an add-factor artefact, not a model forecast.** The terminal
   add-factor `uT` now carries an `eps_n_nm` element of ~0.09, decayed at ρ_af = 0.5. Its
   direct h=1 contribution to `u_meas_rep` is `64.4 × 0.5 × 0.0926 = 2.98 pp`; the measured h=1
   RMSE of the u column is **2.38 pp** — i.e. essentially all of it. The column's non-monotonic
   profile (below) is the ρ_af transient decaying, not forecast difficulty.
2. **The density fan is now wrong for unemployment.** `run_forecast.m` draws from
   `M_.Sigma_e`, where `eps_n_nm` has stderr 0.004852 — 19× smaller than the replay-implied
   innovation. The published URATE P10/P90 band will be materially too narrow, and the spec
   forbids fixing it in the `.mod`.
3. **§3.3's "fallback (not needed on the probe evidence)" is the wrong conclusion from the
   probe that was actually run.** The evidence that would have argued for a measurement shock
   on the `u_meas_rep` equation is exactly the evidence the impact-only probe cannot produce.

---

## 3. Question 3 — Comparability of the other columns: **FAILS as specified**

The spec's §3.1 concedes "every uncontrolled state" changes, but nowhere states that the four
**already-published evaluated columns move**, and §5.3's Appendix-G drafting instructions only
touch the u text. Measured, same compile, same panel, `forecast_backtest_mh.m` loop, full sample:

| var | h | RMSE 10-obs | RMSE 11-obs | Δ | m/RW 10-obs | m/RW 11-obs |
|---|---|---|---|---|---|---|
| pi_au | 1 | 0.7558 | 0.7363 | −2.6 % | 0.96 | 0.94 |
| pi_au | 4 | 1.1836 | 1.0902 | **−7.9 %** | 1.39 | 1.28 |
| yhat_au | 4 | 4.5077 | 4.0450 | **−10.3 %** | 1.95 | 1.75 |
| yhat_au | 8 | 5.7922 | 5.2110 | **−10.0 %** | 2.10 | 1.89 |
| **i_au** | **1** | **0.3358** | **0.0845** | **−74.8 %** | **3.88** | **0.98** |
| i_au | 2 | 0.8566 | 0.2928 | **−65.8 %** | 5.35 | 1.83 |
| dln_c | 2 | 3.3600 | 3.1163 | −7.3 % | 0.72 | 0.66 |
| **summary (4 legacy vars)** | | | | | **beats RW 5/16** | **beats RW 6/16** |

Underlying cause, measured: the 11th shock is contemporaneously orthogonal to the ten (so `B` is
block-triangular and the *impact* attribution is untouched — the spec is right about that), but
from t=2 the re-attributed state feeds back through `T(oi,:)·y_{t−1}`. Measured change in the
original ten replay shocks, as a multiple of each shock's own 10-obs sd:
`eps_i` **2.22×**, `eps_c` **1.33×**, `eps_w` 0.34×, `eps_10y` 0.10×, `eps_q` 0.06×,
`eps_pi` 0.055×, `eps_ib_nm` 0.04×; `eps_q_us`/`eps_pi_us`/`eps_dy_bar` exactly 0.
Jump-off state vector: max\|y0₁₁ − y0₁₀\| = **9.71**.

So **every cell of the table changes**, the summary line changes, and the narrative changes
(i_au h=1 flips from a 3.88 loss to a 0.98 win). The spec's "+ u rows, header note" instruction
for `tab_oos_quarterly.tex` (§5.1) and its §5.3 drafting list are therefore insufficient.

---

## 4. Question 4 — `.mod` touches: **the "no `.mod` edit" claim is CONFIRMED**; three `.mod`-adjacent consequences are missed

Confirmed by inspection and by the compile: `u_meas_rep` is declared unconditionally
(`au_pac.mod:299`, *above* the `@#if BEVERIDGE >= 1` block that starts at line 300), defined at
2752–55, initialised at 3614, present in `stoch_simul` (4355); `eps_n_nm` is a declared varexo
(1713) with a shocks-block stderr (4272). `B11` is invertible at REGIME=0. **No `.mod` edit is
required** and A8 is achievable. Not missed, but not stated either:

- **`.mod:4391`** puts `eps_n_nm` in the `'Private demand'` shock group; `run_ops_layer.m:50`
  mirrors it. Once `eps_n_nm` is the control shock for measured unemployment, every OPS/shock
  decomposition will label measured-u surprises as private-demand shocks. Flag or exclude.
- **`.mod:4272` stderr 0.004852** is inconsistent by 19× with the replay-implied innovation
  (§2.2). The design forbids changing it, so the inconsistency must be documented where the
  fan chart is published.
- `varobs` (4366) is indeed unread by the migrated scripts — but `D26_oos_harness.m`,
  `forecast_eval.m`, `forecast_backtest_divisions.m` and `forecast_backtest_industry.m` all
  contain the *string* `varobs` in prose that will become wrong; §9 step 4.4 covers only D26.

---

## 5. Additional blockers found outside the four questions

### 5.1 The data-panel state is not what the spec believes, and step 2 is a one-way door

| Object | Actual state at HEAD |
|---|---|
| `dynare/estimation_data.mat` (on disk, mtime 2026-07-24) | **132 obs, 1993Q2–2026Q1** |
| Committed `results_forecast_eval_mh.txt` | **"data 1993Q2..2024Q4"**, 127-obs panel, 12/16 |
| Committed `forecast_round.txt` | **"T=127 obs"** |
| What re-running `prepare_estimation_data.m` produces *now* | **127 obs, 1993Q2–2024Q4** (dry-run, non-destructive) |

The binding constraint on a rebuild is `dy_bar_gap`, whose last non-NaN is **2024Q4**
(`trend_series.mat`); `pi_au` binds at 2025Q3 and `dataset.csv` itself ends 2025Q4. The on-disk
132-obs / 2026Q1 panel therefore **cannot be reproduced from the raw inputs on disk**, and
`dataset.csv`, `estimation_data.mat`, `estimation_meta.mat` are all **gitignored**
(`.gitignore:25,39`) — there is no git recovery.

§9 step 2's "Re-run the builder; confirm … 127 obs (1993Q2–2024Q4)" would therefore silently roll
the panel back from 2026Q1 to 2024Q4 and destroy an unreproducible artifact. Simultaneously,
§0/§3.2's "the committed 2026Q1 jump-off row" is a *different* artifact
(`forecast_currentvintage.m`, which builds its own panel from `dataset.csv` + five hand-entered
quarters and never reads `estimation_data.mat`). The spec conflates the two panels.

**A2 and §3.2 are mutually exclusive.** A2 (legacy10 reproduces the committed
`results_forecast_eval_mh.txt` bit-identically) is achievable *only* on the 127-obs panel; the
2026Q1 jump-off exists *only* on the 132-obs panel. Evidence that A2 fails on the current panel:
my legacy-10 reproduction gives pi_au h=1 RMSE **0.7558** and **5/16** vs the committed
**0.6347** and **12/16**.

### 5.2 `forecast_currentvintage.m` is already broken at HEAD and step 6 does not fit it

- It uses a **2-column map with only 9 observables** (`ok9=1:9`; `dy_bar_gap` excluded) plus a
  separate `fr` scale vector — `forecast_obsmap('production')` (3-column, 11 rows) is **not
  drop-in**, contrary to §9 step 6.1's "`D2` build loops over 11 rows automatically".
- `ay24 = RAW(end,1); % existing au_ygap @2024Q4` (line 33) assumed `dataset.csv` ended 2024Q4.
  It now has **132 rows ending 2025Q4**, so `RAW=[RAW;NEW]` yields 137 rows = 1993Q1–**2027Q1**
  with 2025Q1–Q4 duplicated, while the report text still hard-codes "jump-off 2026Q1". This is
  a pre-existing defect that must be fixed *before* an 11-obs migration, or the regenerated
  `forecast_currentvintage.txt` will be garbage attributed to this change.
- §9 step 6.1's "minus the **end value** of `nairu_bar` (flat extrapolation … the trend moves
  < 0.05 pp/yr)": **false**. Measured HP(1e5) trend 2024Q4 → 2026Q1 = 4.3594 → 4.1920, i.e.
  **0.134 pp/yr**, 2.7× the claimed bound. And no extrapolation is needed: `A84423050A` is on
  disk through 2026Q1, so the trend is defined there.

### 5.3 Published URATE level: two uncontrolled offsets, and A5 targets the wrong artifact

`run_forecast.m:40` and `forecast_currentvintage.m:72` publish
`URATE = u_star_ss + 100·u_gap` with `u_star_ss = 4.5` **constant**, while the new observable is a
gap to a **time-varying** HP NAIRU. Decomposing:

```
URATE(t) = 4.5 + u_obs(t) - 100·(1-phi_lfp)·lfp_gap(t)
         = u_q(t) + [4.5 - NAIRU_bar(t)] - 50·lfp_gap(t)
```

- `4.5 − NAIRU_bar` measured: **+0.31 pp at 2026Q1**, +0.14 pp at 2024Q4, but **−0.75 pp at
  2015Q4** and **−0.94 pp at 2008Q3**. The published unemployment *level* is only accidentally
  near-right at the current vintage.
- The participation wedge `50·lfp_gap` reaches **0.85 pp** in the 11-obs replay.
- Measured at the 132-obs jump-off: URATE(T) = **4.325** vs data 4.176 (Δ 0.149) — passes, but
  by cancellation of a +0.31 and a −0.16 term, not by design.
- **A5 is mis-specified**: it demands `|URATE(T) − 4.18| ≤ 0.3` "in regenerated
  `forecast_round.txt` at the 2026Q1 jump-off". `forecast_round.txt` has no 2026Q1 jump-off
  (its committed header says T=127 = 2024Q4, where the ABS value is 4.007, not 4.18).

### 5.4 Sanity check in step 2 is wrong

§9 step 2: "`mean(u_meas_rep)` should be small (|mean| < 1 pp) and **2020Q2 should be the max**".
At λ = 1e5 the maximum of `u_q − NAIRU_bar` over 1993Q2–2024Q4 is **+2.438 pp at 1993Q4**
(2020Q2 = +1.972; 1993Q2 = +2.357). 2020Q2 is the max only at λ ≈ 1600. Mean is fine
(**+0.022 pp**). A coder following the assert literally will stop on a correct build.

### 5.5 The u verdict the design would publish

Measured, 11-obs, 36 quarterly origins, full sample:

```
u_meas_rep  h=1  RMSE 2.3817 pp   m/RW 6.08   m/AR1 6.23
u_meas_rep  h=2  RMSE 4.7687 pp   m/RW 7.58   m/AR1 7.97
u_meas_rep  h=4  RMSE 4.9311 pp   m/RW 5.29   m/AR1 5.90
u_meas_rep  h=8  RMSE 1.1020 pp   m/RW 0.90   m/AR1 1.12
```

§4's "[inferred] expected outcome" (loses at h=1–2, competes at h=4–8) understates the loss by
roughly a factor of five and misses the shape: RMSE **rises** from h=1 to h=4 then collapses at
h=8. That is not a forecast-difficulty profile; it is `ρ_af^h · uT` decaying (§2.2). Publishing
6.08 as a model-skill statement without that decomposition would be a new honesty defect of the
same class as the one item 4.7 exists to fix.

---

## 6. REQUIRED CORRECTIONS

1. **Resolve the panel contradiction before any coding.** Decide explicitly between (a) the
   132-obs / 2026Q1 on-disk panel — then **delete acceptance A2**, replace it with a
   *same-session* legacy10-vs-production A/B on the current panel (the protocol used in this
   verification), and state that the committed `results_forecast_eval_mh.txt` is stale for
   vintage reasons predating this change; or (b) a 127-obs / 2024Q4 rebuild — then say so, and
   say that the 2026Q1 production jump-off is being surrendered. Do not leave both in the doc.
2. **Make §9 step 2 non-destructive.** Forbid a blind `prepare_estimation_data.m` re-run: the
   on-disk 132-obs panel is unreproducible from disk (`dy_bar_gap` binds at 2024Q4;
   `dataset.csv` and both `.mat` files are gitignored). Specify instead: load the existing
   `estimation_data.mat`, append the `u_meas_rep` field and `meta.varnames` entry, save; and
   add a hard assert that the ten existing arrays are bit-identical before/after.
3. **Add the shock-magnitude finding to §3.3 and decide what to do about it.** Record
   sd(eps_n_nm) = 0.0926 = 19.1× the declared stderr (max 39.3 sd). Then choose, and justify:
   (i) accept it and document the fan-width inconsistency at every URATE publication point;
   (ii) report the u column at ρ_af = 0.5 **and** ρ_af = 0 so the add-factor transient is
   separated from model dynamics; or (iii) escalate to the §3.3 fallback (a measurement shock
   on the `u_meas_rep` equation, `.mod` change, full gate battery, fresh decision). The
   impact-only probe cannot adjudicate this and must not be cited as if it had.
4. **State the comparability consequence explicitly and propagate it.** Add to §3.1/§5.1: all
   four legacy columns change (i_au h=1 RMSE −75 %, m/RW 3.88 → 0.98; yhat_au h=8 −10 %;
   pi_au h=4 −7.9 %); the full-sample summary moves. Add to §5.1/§5.3 the artifacts that carry
   hard-coded 10-obs numbers and must be regenerated or re-labelled:
   `G_oos.tex` line 48 ("the 12/16 headline") and the ex-COVID paragraph (lines 42–49);
   `D26_oos_harness.m` lines 380–385 (hard-coded cross-reference block);
   `run_forecast.m:89` (19/24, already noted); `documentation/AUSPAC_WORKING_PAPER.md:6948`
   and `documentation/paper_sections/17-model-properties.md:481`;
   `research/blocks/industry/INDUSTRY_BACKTEST_C6_NOTE.md` (which cross-checks the un-migrated
   `forecast_backtest_industry.m` against the now-regenerated results file — a mixed-vintage
   claim once this lands).
5. **Fix `forecast_currentvintage.m`'s pre-existing splice bug before migrating it**, and
   rewrite §9 step 6 for its actual structure (2-column 9-observable map + `fr` scale vector,
   not a 3-column 11-row map). Replace the "flat extrapolation of `nairu_bar`, < 0.05 pp/yr"
   instruction with the measured 0.134 pp/yr and the fact that `A84423050A` already covers
   2026Q1, so the trend is read, not extrapolated.
6. **Repair the URATE level convention.** Either publish `URATE = NAIRU_bar(t) + u_meas_rep(t)`
   (data-consistent), or keep `u_star_ss` and document the two offsets with their measured
   ranges (`4.5 − NAIRU_bar` ∈ [−0.94, +0.31] pp over 2008–2026; participation wedge up to
   0.85 pp). Whichever is chosen, decide explicitly whether the published series should key off
   `u_gap` (current, wedge-carrying) or `u_meas_rep` (the controlled, data-matched object).
7. **Re-specify A5.** Name the correct artifact and the correct jump-off quarter, and set the
   target to that quarter's ABS value (2024Q4 = 4.007 on the 127-obs panel; 2026Q1 = 4.176 on
   the 132-obs panel). As written it names `forecast_round.txt` and 4.18, which do not co-occur.
8. **Fix the §9 step 2 sanity assert:** the HP(1e5) sample maximum is **1993Q4 (+2.44 pp)**, not
   2020Q2. Note also that the first in-sample observation is +2.36 pp, so the replay opens by
   forcing a >2 pp measured-u gap for several years — worth a one-line acknowledgement, and
   worth stating whether `u_obs` is demeaned like the other ten observables (measured mean
   +0.022 pp, so the choice is immaterial numerically but must not be left silent).
9. **Rewrite §4's expected-outcome paragraph with the measured numbers** (m/RW 6.08 / 7.58 /
   5.29 / 0.90 at h = 1/2/4/8) and require Appendix G to report the ρ_af decomposition
   alongside them. Add the measured gap-vs-level RW figure (4.0 % at h=8) in place of "basis
   points", and add `eps_n_nm`'s shock-group membership (`.mod:4391`, `run_ops_layer.m:50`) to
   the files-touched / flag list.

**Not required, but recommended:** state in §6 that the "no `.mod` edit" constraint has now been
verified by an actual 11-obs replay (not just a compile), and that A1/A5-state/A6 all pass with
the margins recorded in §2.1 above — those are the design's genuine wins and should be quotable.

---

## 7. What would change this verdict

Corrections 1, 2 and 3 are load-bearing; 4–9 are accuracy and scope. If the panel question is
resolved in favour of the 132-obs 2026Q1 panel, A2 replaced with a same-session A/B, step 2 made
non-destructive, and the 19-sd shock magnitude either accepted-with-documentation or escalated to
a measurement shock, the design is sound and the implementation recipe is safe to hand to a coder.
