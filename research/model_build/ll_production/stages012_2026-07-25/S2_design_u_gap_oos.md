# S2 Design — Register item 4.7: make u_gap externally evaluable out-of-sample

**Author:** Stage-2 architect (orchestrated session 2026-07-25)
**Status:** DESIGN — decisions made, implementation not started. A Sonnet coder follows §9 mechanically.
**Register item:** `research/open project issues.md` item 4.7 (quote the filename — it contains spaces).

---

## 0. Verdict in one paragraph

Measured unemployment joins the residual-replay observable set as an **11th controlled
observable**: the model variable is the existing report-only `u_meas_rep` (participation-adjusted
measured u-rate gap, pp), the data counterpart is the ABS 6202 SA unemployment rate
(`A84423050A`, already in `data/model_data_quarterly.csv` through 2026Q1) minus a slow HP(1e5)
NAIRU trend, and the controlling shock is the non-market employment innovation `eps_n_nm`
(numerically verified: contemporaneous loading −64.4 pp on `u_meas_rep`, exactly zero impact
loading on all ten existing observables, 11×11 inversion matrix rcond 4.5e-3 — comfortably
invertible). This becomes **THE production
forecast mode** — not a parallel eval-only mode — because `run_forecast.m` already *publishes*
an unemployment-rate forecast off the replay `u_gap` that D26 proved drifts by double digits at
stress jump-offs; an eval-only fork would leave a known-defective published number in
production and make Appendix G assess a mode nobody runs. **No `.mod` edit is needed**
(`u_meas_rep` and `eps_n_nm` both already exist; `varobs` is an estimation-only interface the
replay never reads), so the full gate battery is NOT triggered. RW/AR(1) benchmarks are re-fit
on the measured series itself, making the unemployment columns of Appendix G externally
interpretable for the first time; if the model loses to a random walk on unemployment, the
appendix says so plainly, matching its existing culture. The committed 2026Q1 jump-off row
gains an 11th element (2026Q1 SA u-rate 4.18%) and `forecast_round.txt` /
`forecast_currentvintage.txt` / `results_forecast_eval_mh.txt` regenerate (human commits).

---

## 1. The defect being fixed (evidence base)

- [stated] `appendix/G_oos.tex` (lines 70–99): u_gap columns marked structurally
  uninterpretable; "making $u^{gap}$ externally evaluable requires adding measured unemployment
  to the observable set, which changes the residual-replay jump-off and therefore the
  production forecast mode itself. That change is scoped but not made here."
- [stated] `research/model_build/programmes/fix_workflow_2026-07-23/D26-oos-validation.md` §4: `u_gap` is a latent
  state; the replay drives 10 shocks to hit 10 observables and `u_gap` free-drifts (+13.72 pp
  at the 2008Q3 jump-off, ~−9 pp wrong-signed at COVID). The RW/AR benchmarks were built from
  the same model path (`YP(rU,1:t0)`), so the "spectacular" 0.12 ratio at h=8 was a
  catastrophically wrong benchmark, not skill. Only RMSE_model (7.52 pp at h=1) was
  interpretable, and it showed severe miscalibration.
- [stated] `dynare/run_forecast.m` line 40: production already publishes
  `URATE = u_star_ss + 100*u_gap` in `forecast_round.txt` baseline/scenario/fan tables — i.e.
  production unemployment output is currently built on the very state D26 showed drifts.
- [stated] `dynare/au_pac.mod`:
  - line 2681: `u_gap = -ln_n_level + phi_lfp*lfp_gap` (fraction class, 0.01 = 1pp);
  - line 2755: `u_meas_rep = 100*(-ln_n_level + lfp_gap)` — "report-only:
    participation-adjusted **measured** unemployment-rate gap (pp)" — the model's designed
    counterpart of the ABS measured rate;
  - line 2142: `eps_n_nm` loads contemporaneously on `diff(ln_n_level_nm)` (the employment
    PAC), and `ln_n_level` (line 2060) is the share-weighted employment composite → within-
    period response of `u_meas_rep` to `eps_n_nm`;
  - line 4366: `varobs yhat_au pi_au i_au yhat_us pi_us pi_w dln_c dln_ib i_10y dy_bar_gap;`
    — consumed by no forecast script (each carries its own inline `map`); estimation-only.
- [stated] Data: `data/model_data_manifest.csv` row `A84423050A,M,absxlsx,
  abs_rba/abs_6202_labour_force.xlsx` (ABS 6202 unemployment rate, persons, SA);
  `data/model_data_quarterly.csv` carries it quarterly with last observation
  **2026-01-01 = 4.1756%** — i.e. through the committed 2026Q1 jump-off, no new pull needed.
  `get_series('A84423050A')` is the doctrine-compliant read channel (ABS for all AU data;
  estimators read `get_series`).
- [stated] The legacy `extended_dataset.csv · au_urate` used by the D26 harness is **FRED**
  (`LRUNTTTTAUQ156S`, `download_extended_data.m` line 121), stale at 2024Q4, and
  policy-noncompliant for AU data — it is retired from this role by this design.
- [verified numerically, this session] 11×11 impact-matrix probe (scratchpad
  `s2_check_B11.m`, REGIME=0 compile at HEAD): see §3.3 for the numbers.

---

## 2. Decision 1 — Observable object, mapping, and WHICH mode it becomes

### 2.1 The observable

| Field | Choice |
|---|---|
| Model variable | `u_meas_rep` (existing endo; pp gap; SS = 0) |
| Data series | ABS 6202 `A84423050A`, quarterly (monthly SA rate, quarterly-averaged by `build_model_data.m`), via `get_series('A84423050A')` |
| Transform | `u_obs(t) = u_q(t) − NAIRU_bar(t)`, where `NAIRU_bar` = two-sided HP trend, **λ = 100,000**, fitted on the full available `A84423050A` history, then restricted to the estimation sample |
| Units / map flag | pp (percent class). Map scale flag **0** (no ÷100) — `u_meas_rep` is already ×100 internally |
| Controlling shock | `eps_n_nm` (see §3.3 for verification and fallback) |

**Why `u_meas_rep` and not `u_gap`.** `u_meas_rep` is the model's own declared measurement
counterpart of the ABS rate (participation-adjusted, full `lfp_gap` weight). Controlling it
forces `ln_n_level` to track measured unemployment, which pulls the live `u_gap`
(= `−ln_n_level + 0.5·lfp_gap`) to within the model's own participation wedge of the data —
exactly the drift channel D26 diagnosed. Mapping data straight onto `u_gap` would instead
conflate the measured rate with the model's live slack concept and erase the participation
wedge the model deliberately carries.

**Why a slow HP(1e5) trend and not the constant `u_star_ss = 4.5`.** The AU u-rate fell from
10.9% (1993) to ~4.1% (2026); any constant NAIRU misstates one end of the sample by 3–6 pp.
Because the replay hits the observable *exactly*, a mis-trended observable would inject years
of large persistent `eps_n_nm`, polluting every state that feeds off `u_gap` (Taylor rule,
wage-Phillips PV, all PAC h-vectors). λ = 100,000 is slow enough to be a NAIRU proxy
(consistent with the model's slow NAIRU concept, `rho_ustar = 0.97`) without absorbing
business-cycle frequency the way HP(1600) would. Constructed-filter observables are house
style (`yhat_au`, `dy_bar_gap` are both filter outputs). Choice of λ is [inferred/design];
a constant-4.5 variant is carried as a sensitivity line in the eval results (§5.2), and the
full-sample (non-recursive) trend is the same pseudo-real-time convention the appendix already
declares for `yhat_au`.

### 2.2 Production mode, not a parallel eval mode — and how the cutover is contained

**Decision: the 11-observable replay becomes THE production forecast mode.** Reasons, in
order of weight:

1. **Production is already exposed.** `run_forecast.m` publishes unemployment baseline,
   scenario deltas, and fan charts off the replay `u_gap`. D26 measured that state at
   +13.7 pp (GFC) and wrong-signed (COVID) at historical jump-offs. Keeping production at 10
   observables preserves a known-defective *published* number; a parallel eval mode fixes the
   appendix while leaving the operational defect live.
2. **Evaluation must assess the mode actually used.** Appendix G's honesty culture (report
   the unfavourable scheme, mark invalid columns) is violated by benchmarking a forecast
   configuration that production doesn't run.
3. **The register scoped it this way.** Item 4.7: fixing it "changes the jump-off and
   therefore the production forecast mode." This design owns that consequence rather than
   engineering around it.
4. **No data-availability cost.** ABS 6202 leads the national accounts by ~2 months; the 11th
   observable is *less* ragged than `dln_c`/`dln_ib`, so the ragged-edge machinery is not
   stressed (2026Q1 value already on disk).

**Containment.** The inline 10-row `map` literal is duplicated across ~12 forecast scripts.
Editing all of them in one pass is needless blast radius. The cutover set is the four scripts
that either publish production numbers or feed Appendix G:

| Script | Role | Action |
|---|---|---|
| `dynare/run_forecast.m` | production runbook (publishes URATE) | migrate to 11-obs |
| `dynare/forecast_currentvintage.m` | committed 2026Q1 jump-off | migrate to 11-obs |
| `dynare/forecast_backtest_mh.m` | quarterly-origin scheme (36) → Appendix G | migrate + add u to evaluated vars |
| `dynare/D26_oos_harness.m` | annual-origin scheme (8) → Appendix G | migrate + external u benchmarks |

The canonical map moves into **one new helper, `dynare/forecast_obsmap.m`**, returning the
11-row map (with a `legacy10` flag reproducing the old mode for one deprecation cycle). The
remaining scripts (`forecast_backtest.m`, `forecast_baseline.m`, `forecast_conditional.m`,
`forecast_density.m`, `forecast_ragged.m`, `forecast_backtest_industry.m`,
`forecast_backtest_divisions.m`, `forecast_optcontrol.m`, `forecast_histreplay.m`) keep their
inline 10-map **unchanged** this cycle, each gaining a one-line header note: their committed
outputs remain valid as historical diagnostics of the 10-obs mode, and they migrate to
`forecast_obsmap()` on next touch. This keeps the diff reviewable and avoids regenerating
eight committed diagnostic artifacts in the same commit as the mode change.

---

## 3. Decision 2 — Jump-off mechanics

### 3.1 What changes algebraically

Nothing structural. The replay loop is unchanged:

```
u_t  = B \ (obs_t − T(oi,:)·y_{t−1})     % B now 11×11 = R(oi, ci)
y_t  = T·y_{t−1} + R·uv_t
```

with `map` gaining row 11 `{'u_meas_rep','eps_n_nm',0}` and `D2` gaining the `u_obs` row.
The system stays square and exactly-identified; the 10 original observables are still hit
exactly (fit residual ~1e-15, unchanged property). What changes numerically: the whole shock
attribution `UV`, hence **every uncontrolled state**, the jump-off `y0`, and the terminal
add-factor vector `uT` (which now includes an `eps_n_nm` element that decays at ρ_af = 0.5
like the rest). `u_gap` at the jump-off is now data-disciplined instead of free-drifting —
that is the entire point, and it is why the production forecast changes.

### 3.2 The committed 2026Q1 jump-off row

- `forecast_currentvintage.m` gains the u-rate in its authoritative-pull panel: 2025Q1–2026Q1
  quarterly SA rates from `get_series('A84423050A')` (already on disk through 2026Q1 = 4.18%;
  the ABS 6202 vintage file `data/abs_rba/abs_6202_labour_force_jun2026.xlsx` is the raw
  source). The `NAIRU_bar` used at the ragged edge is the same full-history HP(1e5) trend
  object saved by the builder (§9 step 2) — not re-fitted inside the forecast script.
- Unemployment moves OUT of the "NOT reliably fetchable → model-imputed" list in that
  script's header (it was never listed there — it simply wasn't an input at all; now it is an
  observed column, observed through the jump-off quarter, so the ragged-edge `ok` set gains
  a fully-observed row).
- The committed outputs `forecast_currentvintage.txt` and `forecast_round.txt` are
  **superseded** and regenerate under the 11-obs mode. Expect the published URATE path to
  move toward 4.1–4.2% at the jump-off (it is now anchored on data); the audit sections of
  both scripts print the replay-fit line over 11 observables. The old committed versions need
  no archival copy — git history is the archive. The human commits the regenerated files.
- `data/FORECASTING_DATA_UPDATE_GUIDE.md` §1's table ("The ten forecast observables") gains
  row 11 and the section is retitled to eleven; the update workflow gains the one-line 6202
  refresh (already covered by the existing `download_abs_rba.m` + `build_model_data.m` path).

### 3.3 Controlling shock: verification and fallback

Probe run at HEAD (REGIME=0, `scratchpad/s2_check_B11.m`; exit 0, this session):

```
R(u_meas_rep, eps_n_nm)  = -64.4        % contemporaneous loading, pp per unit shock (= -100 x market emp. share x within-period PAC pass-through)
R(u_meas_rep, eps_ustar) = -0.0817      % loads, but tiny -> would need huge shocks (ineligible in practice)
R(u_meas_rep, eps_lfp)   = +100         % loads via lfp_gap -- eligible but REJECTED (below)
R(u_gap,      eps_n_nm)  = -0.644       % live slack gap moves with it (fraction class)
cond(B10) = 2.77     rcond(B10) = 0.199      % production 10x10 today
cond(B11) = 152.3    rcond(B11) = 4.5e-3     % with row 11 -- comfortably invertible
R(<each of the 10 existing observables>, eps_n_nm) = 0   % all ten, exactly
```

Three candidate shocks load contemporaneously; `eps_n_nm` is chosen on attribution grounds,
not by elimination:

- **`eps_n_nm` (chosen):** controls `u_meas_rep` through `ln_n_level` — the very state whose
  free drift D26 diagnosed (+13.7 pp at GFC). Forcing `−ln_n_level + lfp_gap` to the data via
  employment kills the drift at its source, so the live `u_gap = −ln_n_level + 0.5·lfp_gap`
  tracks the data up to the model's own (small) participation wedge. Economically: conditional
  on the other ten observables, a measured-u surprise is read as a labour-demand
  (Okun-residual) innovation — precisely the D26 §7 recommendation. Bonus property: its
  impact loadings on all ten existing observables are exactly zero, so the 11th row appends
  to the inversion without perturbing the impact attribution of the original ten.
- **`eps_lfp` (rejected):** loads +100, but it would hit the observable by moving `lfp_gap`
  while leaving `ln_n_level` free to drift; algebra: controlled `−L + F = d` with `F`
  absorbing the drift means `u_gap = d − 0.5·F` still inherits *half* of any employment-state
  drift, and `lfp_gap` would be driven to absurd (double-digit pp) participation gaps at the
  D26 stress dates. Cures the symptom in `u_meas_rep`, not the disease in `u_gap`.
- **`eps_ustar` (rejected):** loading −0.08 → ~12× larger shocks than `eps_n_nm` for the same
  fit, degrading conditioning; and it would attribute cyclical u surprises to NAIRU movements,
  contradicting the model's slow-NAIRU concept (`rho_ustar = 0.97`).

**Fallback (not needed on the probe evidence):** if a future re-spec zeroes the `eps_n_nm`
loading, the recipe's hard assert (§9 step 3) fails loudly; the recovery path is a fresh
measurement shock on the `u_meas_rep` equation (a `.mod` change → full gate battery + a new
design decision) — do not silently substitute `eps_lfp` or `eps_w`.

---

## 4. Decision 3 — Benchmarks (the actual fix for Appendix G)

All three forecasts — model, RW, AR(1) — are evaluated against the **measured** series
`u_obs` in gap space (pp). Benchmarks never touch the model path again.

Let `t0` be the origin, `h` the horizon, `u_obs` the measured HP(1e5)-gap series (§2.1):

- **Model:** `û_m(t0+h) = Yf(row('u_meas_rep'), t0+h)` from the 11-obs replay forecast with
  add-factor decay ρ_af = 0.5 (production practice, identical to the other variables).
- **RW:** `û_rw(t0+h) = u_obs(t0)`.
- **AR(1):** intercept + slope re-fit by OLS on `u_obs(1..t0)` (expanding window at each
  origin), iterated forward h steps: `û_ar(t0+h) = a + b·û_ar(t0+h−1)`, `û_ar(t0) = u_obs(t0)`.
  This is byte-for-byte the existing benchmark code path in `forecast_backtest_mh.m` — the
  u-variable simply joins the `vars` list.
- **Errors:** `e = forecast − u_obs(t0+h)`; RMSE over origins; ratios m/RW, m/AR1; ratio < 1
  = model beats benchmark. Display units pp, scale 1.

Because `NAIRU_bar` is smooth (λ = 1e5), gap-space errors ≈ u-rate-level errors at h ≤ 8
(the trend moves by basis points over 2 years); the results file states this in one line, so
the column reads externally as "forecasting the ABS unemployment rate". A sensitivity block
re-runs the u-row only with the constant-NAIRU transform `u_obs = u_q − 4.5` (same replay
mechanics) to show the trend choice does not drive the verdict.

**Expected outcome [inferred, to be honest about in advance]:** the quarterly SA u-rate is
close to a random walk at short horizons, so the model plausibly loses to RW at h = 1–2 and
competes at h = 4–8 through mean reversion. If it loses across the board, Appendix G says so
in the same register as the existing "0 of 6" annual-scheme sentence. No cell suppression.

---

## 5. Decision 4 — Re-runs and Appendix G changes

### 5.1 What re-runs

| Artifact | Change |
|---|---|
| `dynare/results_forecast_eval_mh.txt` | regenerated: 11-obs replay; `vars` = {pi_au, yhat_au, i_au, dln_c, **u_meas_rep**}; table becomes 5 vars × 4 horizons × 2 splits; SUMMARY line becomes x/20 (RW) and x/20 (AR1); header states the mode change and the u-observable definition; adds the gap≈level note and the constant-NAIRU sensitivity block |
| `dynare/D26_oos_results.txt` | regenerated by the amended `D26_oos_harness.m`: 11-obs replay; u benchmarks from `u_obs` data (not `YP`); the INVALID markers and §4-style caveat *for u_gap* are replaced by a valid `u_meas_rep` row; `dln_Q` remains internal-consistency-only (unchanged caveat); episode-replay unemployment lines become meaningful and are reported |
| `dynare/forecast_round.txt` | regenerated (production baseline/scenario/fan now data-anchored on u); audit line re-pointed at `results_forecast_eval_mh.txt` (the 19/24 quote from the un-migrated `forecast_backtest.txt` is dropped) |
| `dynare/forecast_currentvintage.txt` | regenerated with the 11th column through 2026Q1 |
| `documentation/rdp/tables/tab_oos_quarterly.tex` | hand-updated from the regenerated results file (house practice — no generator exists): + u rows, header note |
| `documentation/rdp/tables/tab_oos_annual.tex` | hand-updated: u_gap rows → valid u_meas_rep rows, INVALID footnote removed |
| `appendix/G_oos.tex` | rewritten where it discusses u (see §5.3) |
| `data/FORECASTING_DATA_UPDATE_GUIDE.md` | 10→11 observables; new row; provenance note |
| `research/open project issues.md` | item 4.7 moves to §5 Closed with a summary |

Quarterly scheme = 36 origins re-run once (single compile + replay, ~4 min). Annual scheme =
8 origins re-run once (~5 min including compile). Both single-shot batch jobs.

### 5.2 Not re-run (and why that is sound)

The eight legacy diagnostic scripts keep their committed 10-obs outputs (flagged as such).
They benchmark variables whose observables did not change; their conclusions are about the
10-obs mode and remain labelled as such until each is migrated on next touch. IRF pins,
`CURRENT_IRF_PINS.txt`, and all Tier-3 gates are untouched — no `.mod`, no parameter, no
solution change (§6).

### 5.3 Appendix G text changes (drafting instructions, not final prose)

1. **Preamble (lines 10–22):** "ten observables" → "eleven observables"; add one sentence:
   measured unemployment (ABS 6202 SA rate, expressed as a gap to a slow HP trend) was added
   to the observable set on 2026-07-25 precisely to cure the u_gap evaluability defect this
   appendix previously reported; both schemes below are re-run under the 11-observable mode.
2. **Quarterly section:** add the u row commentary. If the model beats RW nowhere on u, the
   sentence pattern to follow is the existing output-gap one ("the output gap does not beat a
   random walk at any horizon"): state it, no softening. If it wins somewhere, say where and
   attribute the mechanism (Okun mean-reversion), not "skill" generically.
3. **Annual section (lines 70–81):** delete the u_gap invalidity paragraph; replace with the
   valid result + one retained sentence recording that the pre-2026-07-25 version of this
   table was structurally uninterpretable for u and why (audit trail). `dln_Q` caveat stays.
4. **"What the validation evidence supports" (lines 82–99):** update the refuted-claim list
   (unemployment is now evaluable; report its verdict whichever way it lands); **delete** the
   final "scoped but not made here" limitation and replace with the residual limitation that
   the NAIRU trend is a full-sample filter (same pseudo-real-time caveat as `yhat_au`).
5. Keep the pseudo-OOS vintage caveat paragraph as-is (it now also covers the u trend).

---

## 6. Decision 5 — Safety: no `.mod` change, no gate battery

- [stated] `u_meas_rep` (au_pac.mod:2752–2755) and `eps_n_nm` (declared varexo, shocks block
  stderr 0.004852) both exist at HEAD. The forecast scripts build their observable map in
  MATLAB from `M_.endo_names`/`M_.exo_names`; the `.mod` `varobs` statement (line 4366) is not
  read by any forecast script (verified by grep — only estimation-side and comments).
- Therefore: **no `.mod` edit, no re-solve, no change to T/R, IRFs, pins, or any gate.**
  The Tier-3 sync gate, BK checks, and the three-regime battery are NOT triggered. This was
  a design constraint and it is satisfied, not merely asserted: the probe compiled the
  unmodified model and built the 11×11 map from existing objects.
- If any coder finds themselves editing `au_pac.mod` while implementing §9, **stop** — the
  design is being violated; report back rather than proceeding (a `.mod` edit would trigger
  the full gate battery and needs a fresh decision).
- Numerical safety: rcond(B11) = 4.5e-3 (vs 0.199 for B10) — worse than the 10×10 but far
  from singular; the −64.4 own-loading dominates its column and the 11th shock's impact row
  is zero on the other ten observables. The recipe adds permanent asserts so a future
  parameter change that degrades this fails loudly (§9 step 3).
- Do-not-touch list honored: no contact with theta_cost, lambda_hyst, kappa_nfa, beta_s_tot,
  lambda_rw_lvl, b_fill_n, a_to_stamp, the +1 PV restriction, the belief VAR, the m=1 MCE
  recursion, alpha_c_r. `u_star_ss = 4.5` is read but not modified.

---

## 7. Acceptance criteria (all must pass before the human is asked to commit)

1. **A1 — replay exactness:** in each migrated script, max jump-off fit residual over all 11
   observables ≤ 1e-10 (same standard as today's 10).
2. **A2 — no-regression identity:** running `forecast_obsmap('legacy10')` through
   `forecast_backtest_mh.m` reproduces the committed `results_forecast_eval_mh.txt` numbers
   bit-identically (proves the refactor is pure).
3. **A3 — external benchmarks:** in both harnesses, the u-row RW and AR(1) forecasts are
   functions of `u_obs` data only (assert: benchmark code path references no `YP` row for u).
4. **A4 — invertibility asserts live:** `assert(abs(R(row('u_meas_rep'),col('eps_n_nm'))) > 1e-6)`
   and `assert(rcond(B) > 1e-7)` present and passing in `forecast_obsmap.m`'s consumers.
5. **A5 — jump-off sanity:** in regenerated `forecast_round.txt`, |URATE(T) − 4.18| ≤ 0.3 pp
   at the 2026Q1 jump-off (data-anchored), and `max|state|` does not exceed its 10-obs value
   by more than 25% (no pathological re-attribution).
6. **A6 — u state vs data:** full-replay `u_meas_rep` path matches `u_obs` exactly (it is
   controlled); live `u_gap` path correlates with `u_obs`/100 at r ≥ 0.9 over 2000–2024
   (the participation wedge is the only difference; if r < 0.9, investigate before shipping).
7. **A7 — honest reporting:** the regenerated appendix contains the u verdict in plain
   language whichever direction it goes; the word "INVALID" no longer appears for u in
   `D26_oos_results.txt`; the "scoped but not made here" sentence is gone.
8. **A8 — no `.mod` diff:** `git diff --stat dynare/au_pac.mod` is empty.
9. **A9 — docs sync:** guide says eleven; register item 4.7 closed with pointer to this file.

---

## 8. Files touched (complete list for the diff review)

New: `dynare/forecast_obsmap.m`.
Modified code: `data/prepare_estimation_data.m`, `dynare/run_forecast.m`,
`dynare/forecast_currentvintage.m`, `dynare/forecast_backtest_mh.m`,
`dynare/D26_oos_harness.m`, + one-line header notes in the eight legacy forecast scripts.
Regenerated data/results: `dynare/estimation_data.mat`, `dynare/estimation_meta.mat`,
`dynare/results_forecast_eval_mh.txt`, `dynare/D26_oos_results.txt`,
`dynare/forecast_round.txt`, `dynare/forecast_currentvintage.txt`.
Docs: `documentation/rdp/appendix/G_oos.tex`, `documentation/rdp/tables/tab_oos_quarterly.tex`,
`documentation/rdp/tables/tab_oos_annual.tex`, `data/FORECASTING_DATA_UPDATE_GUIDE.md`,
`research/open project issues.md`. NOT touched: `dynare/au_pac.mod`, all pins, all gates.

---

## 9. Implementation recipe (mechanical, for a Sonnet coder)

Work on the main tree. NO git commit/stash/branch — the human commits. Run MATLAB as
`/Applications/MATLAB_R2026a.app/bin/matlab -sd /Users/davidstephan/Documents/AUSPAC/dynare -batch "script"`.
Do not run two Dynare compiles concurrently.

**Step 1 — `dynare/forecast_obsmap.m` (new).**
```matlab
function map = forecast_obsmap(mode)
% FORECAST_OBSMAP  Canonical residual-replay observable/shock map (S2 design 2026-07-25).
% map columns: {model var, controlling shock, scale flag (1 = data is %x100 -> /100)}.
% 'production' (default) = 11 observables incl. measured unemployment (u_meas_rep <- ABS 6202
% A84423050A minus HP(1e5) NAIRU trend, pp, eps_n_nm). 'legacy10' = pre-2026-07-25 mode,
% kept ONE deprecation cycle for bit-identity checks (acceptance A2). See
% research/model_build/ll_production/stages012_2026-07-25/S2_design_u_gap_oos.md.
if nargin < 1, mode = 'production'; end
map = {'yhat_au','eps_q',1;'pi_au','eps_pi',0;'i_au','eps_i',0;'yhat_us','eps_q_us',1; ...
       'pi_us','eps_pi_us',0;'pi_w','eps_w',0;'dln_c','eps_c',1;'dln_ib','eps_ib_nm',1; ...
       'i_10y','eps_10y',0;'dy_bar_gap','eps_dy_bar',1};
if strcmp(mode,'production'), map(end+1,:) = {'u_meas_rep','eps_n_nm',0}; end
end
```

**Step 2 — `data/prepare_estimation_data.m`: build the u observable.**
After the existing observable construction, before the save:
```matlab
% --- u_meas_rep observable (S2 design 2026-07-25): ABS 6202 SA u-rate minus slow HP NAIRU ---
[ud, uv] = get_series('A84423050A');            % quarterly SA unemployment rate (%)
nairu_bar = hp_trend_loc(uv, 1e5);              % full-history two-sided HP, lambda=1e5
u_all = uv - nairu_bar;                          % gap, pp
% align to the estimation sample dates (same date-matching used for the other series)
u_meas_rep = <align u_all onto base_dates(first_valid:last_valid)>;
assert(~any(isnan(u_meas_rep)), 'u_meas_rep observable has NaNs in-sample');
```
- Copy `hp_trend(y,lambda)` from `data/compute_trend_objects.m` (line 308) in as local
  function `hp_trend_loc`.
- Add `'u_meas_rep'` to the `save(outfile, ...)` list (line 218) and to `meta.varnames`.
- Also save the trend for the forecast scripts:
  `save(fullfile(projectdir,'dynare','nairu_bar.mat'),'ud','nairu_bar');`
- Re-run the builder; confirm `estimation_data.mat` gains the field with 127 obs
  (1993Q2–2024Q4) and print first/last values for the log.
- Sanity: `mean(u_meas_rep)` should be small (|mean| < 1 pp) and 2020Q2 should be the max.

**Step 3 — `dynare/forecast_backtest_mh.m`.**
1. Replace the inline `map={...}` with `map = forecast_obsmap('production');` and add,
   immediately after `B=R(oi,ci);`:
   ```matlab
   assert(abs(R(row('u_meas_rep'),col('eps_n_nm'))) > 1e-6, 'u_meas_rep<-eps_n_nm loading vanished');
   assert(rcond(B) > 1e-7, 'observable/shock map near-singular');
   ```
2. `vars={'pi_au','yhat_au','i_au','dln_c','u_meas_rep'}; dsc=[1 100 4 100 1]; uns={'% q/q','pp','ann. pp','% q/q','pp'};`
3. Header/footer text: "10 observables" → "11 observables"; add two lines defining the u
   observable (series, HP(1e5) trend) and the gap≈level equivalence note; keep the
   "GDP growth is not among the observables" note.
4. Add the constant-NAIRU sensitivity: after the main loop, recompute the u-row only with
   `u_obs_c = (u_rate − 4.5)` (load rate = `u_meas_rep + nairu_bar` in-sample from
   `nairu_bar.mat`), re-running the full replay with that observable variant, and print a
   4-line supplementary block labelled "sensitivity: constant NAIRU 4.5".
5. Run; inspect `results_forecast_eval_mh.txt`; check acceptance A1, A3, A5-analog (N counts:
   u rows have N=36/28 at h≤4, 32/24 at h=8 like the others).
6. **A2 check:** temporarily set `map = forecast_obsmap('legacy10')` (and the old 4-var
   `vars`), rerun, diff against `git show HEAD:dynare/results_forecast_eval_mh.txt` —
   must be identical. Then restore 'production' and rerun. Do not commit the intermediate.

**Step 4 — `dynare/D26_oos_harness.m`.**
1. Same map/assert swap as step 3.1.
2. Replace the `ext.au_urate` block (lines ~85–90): load `u_obs` from `estimation_data.mat`
   field `u_meas_rep` (it IS the aligned observable now); delete the FRED
   `extended_dataset.csv` read. `ugap_act = u_obs/…` — keep everything in pp.
3. Var 3 becomes `u_meas_rep`: model forecast row = `row('u_meas_rep')`; RW =
   `u_obs(t0)`; AR(1) re-fit on `u_obs(1..t0)` (mirror the code pattern used for yhat/pi in
   that script). **Delete** every use of `YP(rU,·)` in benchmark construction (acceptance A3).
4. Update the report text: remove INVALID markers/§4-style caveat for u; keep the dln_Q
   internal-consistency caveat; episode replays now print model-vs-actual u paths (both are
   meaningful now); update the "varobs" wording (u is an observable of the forecast map —
   note the `.mod` varobs statement is unchanged and irrelevant here).
5. Run; inspect `D26_oos_results.txt`.

**Step 5 — `dynare/run_forecast.m`.**
1. Map/assert swap (step 3.1). `D2` build loops over 11 rows automatically via `no=size(map,1)`.
2. Audit section: replace the stale `forecast_backtest.txt` 19/24 line with the current
   summary line read from `results_forecast_eval_mh.txt`; fit line says 11 obs.
3. Run; check acceptance A5 (URATE jump-off vs 4.18, max|state| growth ≤ 25%) and A6
   (correlation check — 6 lines of MATLAB in the audit block, print r).

**Step 6 — `dynare/forecast_currentvintage.m`.**
1. Map/assert swap. Extend `RAW`/`names` with the u column: in-sample from
   `estimation_data.mat`'s `u_meas_rep`; 2025Q1–2026Q1 from `get_series('A84423050A')` minus
   the **end value** of `nairu_bar` (flat extrapolation of the slow trend at the ragged edge —
   state this in a comment; the trend moves < 0.05 pp/yr).
2. The new-quarter panel `NEW` gains the 5 u values; the observed-row set for the ragged
   replay includes u for all five quarters.
3. Run; regenerated `forecast_currentvintage.txt` shows the 2026Q1 jump-off with u observed.
4. Header comment: add u-rate to the "pulled" list with its provenance.

**Step 7 — legacy script flags.** Add to the header comment block of each of:
`forecast_backtest.m`, `forecast_baseline.m`, `forecast_conditional.m`, `forecast_density.m`,
`forecast_ragged.m`, `forecast_backtest_industry.m`, `forecast_backtest_divisions.m`,
`forecast_optcontrol.m`, `forecast_histreplay.m` (if present):
`% NOTE (2026-07-25): LEGACY 10-obs map. Production is 11-obs (u_meas_rep) via forecast_obsmap.m -- migrate on next touch. See research/model_build/ll_production/stages012_2026-07-25/S2_design_u_gap_oos.md.`
No other change; do NOT re-run them.

**Step 8 — tables + Appendix G.** Update `tab_oos_quarterly.tex` and `tab_oos_annual.tex`
by hand from the regenerated results files (keep the header-comment provenance lines,
updating the source notes). Rewrite `G_oos.tex` per §5.3. Rebuild the RDP PDF with the
existing `make_rdp_*` tooling and confirm it compiles clean.

**Step 9 — docs + register.** Update `data/FORECASTING_DATA_UPDATE_GUIDE.md` (§3.2 items).
In `"research/open project issues.md"` move item 4.7 to the Closed section with: what was
added (11th observable, eps_n_nm, external benchmarks), the u verdict as it landed, and a
pointer here. Do not renumber other items.

**Step 10 — final sweep.** Verify acceptance A1–A9 in order; write a short completion note
(paths + verdicts) back to the orchestrator; leave the tree uncommitted for the human.

---

## 10. Non-goals / explicitly out of scope

- No Bayesian-estimation change: the `.mod` `varobs` stays 10; adding u there is a separate
  estimation-design question (likelihood re-weighting) nobody has asked for.
- No Beveridge-block activation (`u_meas_bev` stays report-only; BEVERIDGE default unchanged).
- No re-estimation of Okun/wage-Phillips parameters off the new replay path — the replay is
  an evaluation/forecast device; estimation reads `get_series`, not replay states.
- No true real-time vintages (per-origin ABS vintages are not held; unchanged limitation).
- No migration of the eight legacy diagnostic scripts this cycle (flag-only, §2.2).
