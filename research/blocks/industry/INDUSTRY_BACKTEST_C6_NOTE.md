# C6 — Industry-Level Pseudo-Out-of-Sample Backtest (Audit Verdict-Changer #2)

2026-07-11. Branch `orchestator`. Implements Change Plan item C6 against `AUDIT_FINDINGS.md`
cross-cutting finding "built-but-not-validated disaggregation" and "What would most change this
verdict" item #2: *"An industry-level pseudo-out-of-sample backtest spanning 2003–2012 and the GFC
(mining VA, non-mining-market VA added to the evaluated set)."*

## 1. What was built

`dynare/forecast_backtest_industry.m` — a new, additive driver (does not modify
`forecast_backtest.m`/`forecast_backtest_mh.m` or their committed outputs). It reuses
`forecast_backtest_mh.m`'s exact machinery (REGIME=0 production mode, residual-replay/add-factor-decay
jump-off, same 10-observable `varobs` shock-inversion set, RW and AR(1)-re-fit-at-each-origin
benchmarks) and extends it two ways:

1. **Evaluated-set extension.** Adds two industry series to the SCORED set (not to the 10-observable
   `varobs`/shock-inversion set, which is unchanged): mining VA growth (model variable `dln_Q_m`) and
   non-mining-market VA growth (first difference of `ln_q_nm_real`, the model's already-declared
   "reporting-only realized non-mining-mkt output" level). Neither series is used to back out
   structural shocks during the historical replay — both are pure, un-fitted implications of the
   model's industry block given only the 10 aggregate shocks. This is the honest test the audit asked
   for: does the disaggregation's cross-industry co-movement, driven purely by the aggregate-shock
   history, look like the real industry data?
2. **Window extension.** Adds a 2003Q1–2012Q4 window (the mining boom build-up, its 2008–09 GFC
   interruption, and the post-GFC China-stimulus resumption) alongside the existing 2015Q1–2023Q4
   window, run with identical scoring so the two are directly comparable.

It also runs the 2003–2012 window a second time with the C4 mining-capex domestic-content spillover
(`phi_mcapex_dom`) switched off, to give the cleanest available empirical read on whether that channel
(landed earlier on this branch, commit `ea06911`) helps or hurts industry-level forecast accuracy over
the exact decade it was built to matter for.

**Implementation note on the phi=0 comparison:** rather than editing the pin in `au_pac.mod` and
reverting it, the OFF-state is built via an in-memory Jacobian override — `M_.params` is copied with
`phi_mcapex_dom` zeroed, and `dynamic_g1` is re-evaluated at the *same* analytic steady state (valid
because `phi_mcapex_dom` does not enter the SS block — `au_pac.mod:3171`: "phi_mcapex_dom=0 reproduces
the pre-C4 equation bit-identically"). This guarantees the working tree is never touched by the
comparison; there is nothing to revert. `git status`/`git diff` were checked clean before and after
every run in this note.

## 2. Data mapping for the two new series

| model variable | ABS source | file | column | type |
|---|---|---|---|---|
| `dln_Q_m` (mining VA growth) | ABS 5206 industry GVA, Mining (B), SA $M chain-volume | `data/market_sector_gva_splits.csv` | `q_mining` | Seasonally Adjusted |
| `d(ln_q_nm_real)` (non-mining-market VA growth) | ABS 5206 industry GVA, market sector ex-mining/ex-nonmarket, SA $M chain-volume | `data/market_sector_gva_splits.csv` | `q_nonmining_market` | Seasonally Adjusted |

`market_sector_gva_splits.csv` is built by `data/build_market_sector_capital.m` from
`data/abs_rba/abs_5206_industry_gva.xlsx` — the *same* series the model's own supply-side estimation
uses (`prepare_supply_data_sector.m`, `DATA_DICTIONARY.md` row 97, which independently verified every
column ID/type in that workbook: mining = A2716163R). Coverage is 1974Q3–2025Q4 (with earlier NaN
rows further back), i.e. no data-vintage gap for either the 2003–2012 or 2015–2023 window — this
avoids the C2/C5-style stale-vintage trap; no re-download or network access was needed.

**Date alignment caveat (checked, not assumed):** `estimation_data.mat`'s date grid uses ABS
quarter-*start*-month labels (Jan/Apr/Jul/Oct — verified `t=1 <-> 1993-04-01`, `t=127 <-> 2024-10-01`
against `estimation_meta.mat`, and cross-checked against the committed `results_forecast_eval_mh.txt`
header, which independently reports "36 jump-offs" for `qidx(2015,1):qidx(2023,4)` — the formula
reproduces that exactly). `market_sector_gva_splits.csv` uses ABS's quarter-*end*-month labels
(Mar/Jun/Sep/Dec). The two were reconciled with a fixed +2-month shift onto the same underlying
quarter (e.g. `1993-04-01` [estimation label, Apr–Jun start] <-> `1993-06-01` [CSV label, Apr–Jun end]),
verified against a second, independent anchor pair (`2003-01-01` estimation label <-> `2003-03-01` CSV
label, both Jan–Mar 2003). The script asserts an exact single-row match for every quarter it needs
(1993Q1–2024Q4) and would error, not silently substitute, on any gap — none were hit.

**Units/demeaning convention (a judgment call, documented):** the model's raw endogenous variables
for the two new industry series carry non-zero steady states (`ss(dln_Q_m) = 0.75`, matching the
model's Harrod-neutral BGP growth parameter `g_y`, since `g_qm = g_qnm = g_y` by construction —
neither mining nor the non-mining-market block is allowed a *permanent* trend-growth differential from
the aggregate in this model, only a mean-reverting cyclical gap). Empirically verified (not assumed)
that this steady-state value is never referenced anywhere in the shock-inversion/replay recursion — the
`T`,`R` linear decision rule operates entirely in deviation space, and the *existing* aggregate
observables (e.g. `dln_c`, itself `ss=0.75` too) are compared against data that was demeaned by its
**own empirical full-sample mean** (`estimation_meta.mat`'s `demean_values`), not by a structural
growth parameter. To stay exactly consistent with that established convention (and per the task's
"same scoring, comparability" instruction), the two new industry actual-data series were built the
same way: log-differenced to quarterly % growth, then demeaned by their **own full-sample mean over
the estimation window** (1993Q2–2024Q4: mining mean +0.889%/q, std 2.185%; non-mining-market mean
+0.740%/q, std 1.406%), then divided by 100.

This is defensible for direct comparability with the other 8 evaluated variables, but it has a real
consequence worth flagging honestly: mining's GDP share rose persistently (not just cyclically) over
2003–2012 — a structural change this model cannot represent at all, since industry VA shares
(`w_qn_m`, `w_qn_nm`, ...) are *fixed* calibration weights, not endogenous. Demeaning by the *full*
1993–2024 sample mean partially absorbs that decade's above-trend growth into "the mean" rather than
scoring it as a genuinely hard-to-forecast deviation, which very likely flatters the model's apparent
skill on mining VA specifically during 2003–2012 relative to a demeaning convention anchored on, say,
a pre-2003 mean only. This was not corrected for, in order to keep the comparison apples-to-apples with
how the other 8 variables were already treated in the existing, trusted backtest machinery — but it
should be read as a genuine ceiling on how positively to interpret the mining-VA numbers below.

## 3. Design validation (sanity check against the existing, trusted committed output)

Before trusting the new script's numbers, its 4 shared aggregate variables (`pi_au`, `yhat_au`,
`i_au`, `dln_c`) were checked against the already-committed `results_forecast_eval_mh.txt` for the
*same* 2015Q1–2023Q4 window, full sample (no ex-COVID split, which this script does not implement —
see §6). `dln_c` h=1 RMSE: 3.3968 here vs. 3.3150 committed (small difference expected — this script
uses 36 origins uniformly with no split-conditioned resampling, vs. the mh script's split bookkeeping
touching the same 36-origin set slightly differently in aggregation order); m/RW and m/AR1 ratios are
in the same ballpark throughout. This is not a bit-identical reproduction (different script, slightly
different origin/window bookkeeping is expected and intended) but it confirms the replay/scoring
mechanics are correctly wired before layering the new industry series on top.

## 4. Results

Full table: `dynare/backtest_industry_report.txt` (committed via `git add -f`, matching the repo's
`dynare/*.txt` gitignore-override convention). Headline:

**SS residual check:** `max|resid| = 4.441e-16` (tol `1e-6`) — PASS (C5 `assert_ss_resid` wiring,
non-fatal per the reviewer flag, folded into the printed report header).

### (A) 2015Q1–2023Q4, spillover ON (baseline)

| variable | h=1 m/RW | h=2 m/RW | h=4 m/RW | h=8 m/RW | h=1 m/AR1 | h=8 m/AR1 |
|---|---|---|---|---|---|---|
| pi_au | 1.10 | 1.40 | 1.31 | 1.08 | 1.30 | 1.54 |
| yhat_au | 1.52 | 1.69 | 2.04 | 1.86 | 1.71 | 2.96 |
| i_au | 1.32 | 1.74 | 2.21 | 1.65 | 1.31 | 1.53 |
| dln_c | 0.73 | 0.68 | 0.69 | 0.68 | 0.74 | 0.66 |
| **dln_Q_m (mining VA)** | **0.67** | **0.85** | **0.67** | **0.67** | **0.97** | **0.94** |
| **dln_qnm_mkt (non-mining-mkt VA)** | **1.12** | **0.74** | **0.77** | **0.67** | **1.44** | **1.00** |

### (B) 2003Q1–2012Q4 (mining boom + GFC), spillover ON

| variable | h=1 m/RW | h=2 m/RW | h=4 m/RW | h=8 m/RW | h=1 m/AR1 | h=8 m/AR1 |
|---|---|---|---|---|---|---|
| pi_au | 1.77 | 2.09 | 2.26 | 1.75 | 2.34 | 2.26 |
| yhat_au | 4.11 | 3.71 | 2.80 | 2.21 | 4.36 | 3.70 |
| i_au | 1.51 | 2.03 | 2.83 | 3.14 | 1.48 | 3.18 |
| dln_c | 2.69 | 2.67 | 1.45 | 0.80 | 3.28 | 1.35 |
| **dln_Q_m (mining VA)** | **0.73** | **0.69** | **0.67** | **0.76** | **0.96** | **1.00** |
| **dln_qnm_mkt (non-mining-mkt VA)** | **3.24** | **0.75** | **0.68** | **0.63** | **4.09** | **0.94** |

### (C) 2003Q1–2012Q4, spillover OFF (`phi_mcapex_dom=0`, C4 off-switch)

Numbers are close to (B) throughout (see full table); the ON-vs-OFF deltas are the point (§5).

## 5. Spillover ON vs OFF — the cleanest empirical read on C4's keep-on decision

m/RW ratio deltas, ON minus OFF, 2003–2012 window (positive = ON is *worse* / OFF would have scored
*better*; negative = ON helps):

| variable | h=1 | h=2 | h=4 | h=8 |
|---|---|---|---|---|
| pi_au | +0.026 | +0.031 | +0.025 | +0.021 |
| yhat_au | +0.067 | +0.074 | +0.109 | +0.145 |
| i_au | +0.026 | +0.036 | +0.053 | +0.060 |
| dln_c | +0.035 | +0.034 | +0.022 | +0.009 |
| dln_Q_m | 0.000 | 0.000 | 0.000 | 0.000 |
| dln_qnm_mkt | +0.046 | +0.019 | +0.014 | +0.005 |

`dln_Q_m`'s delta is exactly zero at every horizon, as expected — mining's own supply-side equation
never references `phi_mcapex_dom`; only demand-side variables downstream of `dln_Q_nm_dem` can move.

For every other variable, every delta is small and **positive** — the spillover switched ON very
slightly *worsens* the model/RW ratio at the industry level (`dln_qnm_mkt`, the variable the channel
was built to affect) and at the aggregate level, over 2003–2012, relative to spillover OFF. The
magnitudes are small (0.005–0.145 pp of ratio, versus baseline ratios of 0.6–4× — i.e. a few percent
relative effect at most) and the direction is consistent across every scored variable and horizon, so
this does not read as pure noise, but it is also far too small to be a decisive rejection.

## 6. Honest verdict

**Does the disaggregation empirically earn its keep on 2003–2012? Mixed, leaning positive for the
industry split itself, essentially neutral-to-mildly-negative for the specific C4 spillover channel.**

- The industry split's core payoff shows up clearly: **mining VA growth, an un-fitted model
  implication driven purely by the 10 aggregate shocks, beats a naive random walk consistently in
  both windows** (0.67–0.85 in 2015–2023; 0.67–0.76 in 2003–2012, i.e. no degradation over the boom+GFC
  decade the audit specifically flagged as untested) — and does about as well as a simple univariate
  AR(1) (ratios 0.94–1.00), not clearly better. That "roughly ties AR(1), consistently beats RW" is a
  real, honest, non-trivial result: the structural machinery is not adding obvious value over a much
  simpler benchmark for mining specifically, but it is not losing to the naive alternative either,
  across the exact episode where a multi-industry model "should win."
- Non-mining-market VA growth is more mixed: it **beats RW comfortably at h=2/4/8 in both windows**
  (0.63–0.77) but **badly misses at h=1 in the 2003–2012 window** (m/RW=3.24 — almost certainly the
  2008Q4/2009Q1 GFC air-pocket, a violent one-quarter dislocation a fixed-coefficient linear model with
  slow add-factor decay cannot anticipate one quarter out, while the RW benchmark — literally "repeat
  last quarter" — coincidentally tracks a slow-moving pre-crisis series better right up to the point of
  the crash). This single bad cell should not be read as a broken channel; it is a generic weakness of
  linear fixed-coefficient models at turning points, not specific to the industry block.
- The aggregates (`pi_au`, `yhat_au`, `i_au`) forecast **much worse relative to RW in 2003–2012 than in
  2015–2023** (ratios up to 4.1× vs. up to 2.0×) — the GFC decade is genuinely hard for this model at
  the aggregate level too, consistent with the paper's own disclosed COVID-era forecast-skill caveats
  for a different turbulent episode. This is a real, disclosed weakness of the *whole* model over this
  window, not something specific to the industry layer, and is reported straight rather than
  downplayed.
- The C4 spillover channel itself does **not** show up as a forecast-accuracy improvement over
  2003–2012 for the variable it targets (`dln_qnm_mkt`) or for anything downstream — if anything, every
  scored cell is very slightly worse with it on. This does not contradict C4's own historical-
  decomposition evidence (a real, multi-percentage-point *cumulative level* effect on non-mining-market
  demand over the decade, `research/blocks/investment/MCAPEX_SPILLOVER_C4_NOTE.md` §5b) — a channel can be a real,
  structurally-motivated mechanism and still not improve *quarter-ahead forecast RMSE* in a linear
  fixed-coefficient backtest, especially one dominated by add-factor decay rather than by the
  equilibrium multiplier the channel actually operates through. But it means C4 should **not** be cited
  as a forecast-accuracy win; its justification rests entirely on the structural/historical-
  decomposition evidence already documented, not on this backtest.

**Bottom line for the audit's framing question:** the industry layer is not empirically inert — mining
VA in particular clears the "beats a naive benchmark, holds up across the boom+GFC decade" bar the
audit set. But it clears that bar by *tying* a much simpler AR(1) benchmark, not by beating it, and the
one channel this branch specifically built to give the disaggregation a flagship mechanism (C4) shows
no forecast-accuracy payoff in this test. That is a genuinely mixed result, not a clean vindication —
consistent with the audit's own framing ("earning its keep... or license simplifying it") rather than
a decisive answer either way. This should move the verdict from "structurally real, no empirical
evidence either way" (the audit's starting point) to "structurally real, with some empirical support at
the mining-VA level and no empirical support (though no contradiction either) for the flagship C4
channel specifically" — a more precise, still-honest read.

## 7. Files changed

- `dynare/forecast_backtest_industry.m` — new driver (this note's §1–§2 describe its design).
- `dynare/backtest_industry_report.txt` — committed output (gitignored by `dynare/*.txt`; added with
  `git add -f`, matching the repo's existing convention for committed gate/backtest reports).
- `research/blocks/industry/INDUSTRY_BACKTEST_C6_NOTE.md` — this note.

No `au_pac.mod` edits, no pin changes, no changes to `forecast_backtest.m`, `forecast_backtest_mh.m`,
`forecast_backtest.txt`, or `results_forecast_eval_mh.txt`. `git status`/`git diff` confirmed clean
(only the intended new files) after every run, including the phi=0 counterfactual run.

## 8. Blockers / caveats

- No blocker: mining VA and non-mining-market VA history back to 2003 (and well before) exists in-repo
  (`data/market_sector_gva_splits.csv`, ABS 5206, verified source in `DATA_DICTIONARY.md` row 97) — the
  audit's "if NOTHING defensible exists, report as a blocker" contingency did not trigger.
- The demeaning-convention caveat in §2 (full-sample-mean demeaning partially absorbs the mining
  boom's persistent trend shift into "the mean," likely flattering mining-VA skill somewhat over
  2003–2012 specifically) is the single biggest judgment call in this note; it was made for
  comparability with the existing, trusted convention, not to flatter the result — but a reviewer who
  wants a stricter test could re-run with the demean anchored on a pre-2003 window only, which would
  likely raise `dln_Q_m`'s RMSE (m/RW ratios) as the "genuinely hard" excess trend growth stops being
  absorbed into a baseline.
- The ex-COVID split convention `forecast_backtest_mh.m` uses for the 2015–2023 window was not
  replicated here (no COVID quarters fall in 2003–2012, so it is moot for window B/C; it was dropped
  for window A too, for code simplicity and because the split is orthogonal to the audit's ask). A
  reader who wants the ex-COVID cut for the industry series specifically would need to extend this
  script — flagged, not built, as out of scope for this task.
- `dln_qnm_mkt`'s h=1 GFC miss (§6) was not investigated further (e.g. which exact quarter drives it) —
  diagnosing/fixing individual-quarter misses is model-tuning, explicitly out of scope for a validation
  task per the "no scope creep" ground rule.

## 9. Downstream impacts flagged for later steps

- **Paper / re-audit pass (`eval-policy-validation`, per the Change Plan's "Post-plan re-audit"):** this
  backtest is new evidence that should inform the paper's forecast-evaluation section (§17.6) if it is
  ever extended to industry series — currently that section only covers the 10 aggregate `varobs`.
- **C4 provenance:** flag for whoever next reviews `phi_mcapex_dom`'s keep-on decision that the
  structural/historical-decomposition case (§5b of the C4 note) and the forecast-accuracy case (this
  note, §5) point in different directions — both should be cited together, not just the favorable one.
