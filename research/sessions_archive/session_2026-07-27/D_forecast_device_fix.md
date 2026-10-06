# D — Forecast device fix: executable design

**Session 2026-07-27 (written 2026-07-26 clock). Role: forecast device-fix designer (math/econometrics).
Deliverable: a mechanical recipe. No code written, no script run, nothing landed by this pass.**

> **I deliberately did not run MATLAB/Dynare in this pass.** Every claim below is code-read or
> arithmetic on already-measured artefacts (`c_shock_diag4.txt`, `forecast_round.txt`,
> `results_forecast_eval_mh.csv`). Rationale: this is a multi-agent session and every
> `dynare au_pac.mod` compiles into the shared `dynare/au_pac/` directory; the 2026-07-27
> parallel-gate corruption is the precedent. The recipe therefore states **acceptance bands and
> pre-registered comparators**, not guessed numbers, wherever a number requires a fresh solve.
> Where a number is already measured I cite the artefact and line.

---

## 0. WHAT I VERIFIED BEFORE DESIGNING (and three corrections to the plan)

### 0.1 The four established facts — all confirmed

| claim | verdict | evidence |
|---|---|---|
| "repin the stderrs" is a provable no-op | **CONFIRMED** | `forecast_shock_scale.m:27–28`: `sd = sd_dec; sd(ci) = std(UV(ci,:),0,2);` — every controlled shock's declared value is overwritten before use. All eleven flagged shocks are in `ci`. The declared value survives only in `prov.declared` (the FLAG column, `run_forecast.m:198–202`) and the `'declared'` legacy A/B arm. **Do not propose stderr repinning.** |
| `CFG.rho_af = 0.5` at `run_forecast.m:23` | **CONFIRMED** verbatim: `CFG.rho_af=0.5; CFG.H=12; CFG.N=3000;` | measured residual AR(1) 0.925–1.002 for the five flagged shocks (`c_shock_diag4.txt` §A: `eps_10y` 1.002, `eps_n_nm` 1.001, `eps_q` 0.990, `eps_w` 0.925, `eps_ib_nm` 0.636) |
| `kv_cal` excludes the headline series | **CONFIRMED** | `run_forecast.m:105`: `kv_cal = {'pi_au','yhat_au','i_au','dln_c'}`. `u_meas_rep` is computed at `:144–149` but explicitly *excluded* from the median (`c_u_diag`, "diagnostic, NOT in the median"). |
| no GDP-growth row in `results_forecast_eval_mh.csv` | **CONFIRMED** | 40 data rows, `var ∈ {pi_au, yhat_au, i_au, dln_c, u_meas_rep}` only. `forecast_backtest_mh.m:76` fixes that list. |
| model-free falsification 33.04 vs 11.63/9.84 pp | **CONFIRMED as printed** | `forecast_round.txt:31,33`: P90 17.66, P10 −15.38 at T+1 ⇒ 33.04 pp. `c_shock_diag4.txt` §B gives the analytic 33.10 at `c=0.8186`. |

### 0.2 CORRECTION 1 — `rho_af` is duplicated in **TWELVE** places, not four, and the adjudicator's list omits the one that matters most

The four sites named in the brief are real but incomplete. Two additional classes were missed:
(i) `forecast_backtest_mh.m:73` — **the script that WRITES `results_forecast_eval_mh.csv`**, i.e. the
very yardstick 4b calibrates `c` against; (ii) two sites that spell the variable `rho`, not `rho_af`,
so a `grep rho_af` does not find them.

Complete, grep-verified inventory (all TRACKED, all clean at HEAD):

| # | site | literal | class |
|---|---|---|---|
| 1 | `run_forecast.m:23` | `CFG.rho_af=0.5` | production round (baseline + scenario + fan) |
| 2 | **`forecast_backtest_mh.m:73`** | `rho_af=0.5` | **emits `results_forecast_eval_mh.{txt,csv}` — the 4b yardstick** |
| 3 | `D26_oos_harness.m:120` | `rho_af   = 0.5` | annual-origin OOS harness |
| 4 | `forecast_backtest_divisions.m:64` | `rho_af=0.5` | division-level backtest |
| 5 | `forecast_backtest_industry.m:102` | `rho_af=0.5` | industry-level backtest |
| 6 | `forecast_optcontrol.m:62` | `CFG.rho_af = 0.5` | optimal-control mode; comment says "matches run_forecast.m" — it would silently stop matching |
| 7 | `forecast_density.m:26` | `rho_af=0.5` | legacy standalone fan |
| 8 | `forecast_conditional.m:28` | `rho_af=0.5` | legacy standalone conditional |
| 9 | `forecast_baseline.m:39` | `rho_af=0.5` | legacy standalone baseline |
| 10 | `forecast_backtest.m:22` | `rho_af=0.5` | legacy backtest |
| 11 | **`forecast_currentvintage.m:180`** | `rho=0.5` | **current-vintage round — missed by a `rho_af` grep** |
| 12 | **`forecast_ragged.m:62`** | `rho=0.5` | **ragged-edge round — missed by a `rho_af` grep** |

Two further sites are **deliberate literals that must NOT be converted**:

- `forecast_backtest_mh.m:83` (`eval_loop(..., 0, ...)`) and `D26_oos_harness.m:222` (`R*(0^h)*uvT`)
  — the `rho_af = 0` sensitivity arms. Their entire purpose is to be independent of the production
  value. Converting them destroys the published `ρ_af=0` sensitivity (paper `tab_oos_quarterly.tex:81`,
  `tab_oos_annual.tex:64`, `G_oos.tex:89`).
- `s2_proof_oneorigin_u_obs.m:156` (`for rho_af = [0.5 0]`) — a frozen two-arm proof artefact
  documenting a specific historical finding. Leave it, but add a one-line comment that its `0.5`
  is a historical constant, not the production value.
- `c_shock_diag.m:157,252`, `c_shock_diag4.m:73` — diagnostics that *sweep* ρ. Leave untouched;
  they are this design's pre-registered comparators and must stay reproducible as written.

**Consequence for the plan as written:** editing only `run_forecast.m:23` forecasts at 0.9 while
sites 2–5 measure the yardstick at 0.5 — the exact mixed-convention failure the adjudicator flagged.
Editing sites 1–5 but not 6 makes `forecast_optcontrol.m` silently diverge from a baseline whose
comment asserts it matches. **All twelve must move together, from one source.**

### 0.3 CORRECTION 2 — regenerating the tracked OOS artefacts cascades into the RDP paper

`results_forecast_eval_mh.txt` and `.csv` are both **TRACKED**. The `.txt` is the cited source of:

| consumer | what moves |
|---|---|
| `documentation/rdp/tables/tab_oos_quarterly.tex:36–66` | all **40** hardcoded RMSE / m-RW / m-AR1 cells |
| `documentation/rdp/tables/tab_oos_quarterly.tex:69–70` | the note's "add-factor decay $\rho_{af}=0.50$" |
| `documentation/rdp/tables/tab_oos_quarterly.tex:75–76` | "beats the RW in 7 of 20 cells and the AR(1) in 5 of 20" |
| `documentation/rdp/appendix/G_oos.tex:26` | "$\rho_{af}=0.50$" |
| `documentation/rdp/appendix/G_oos.tex:60` | "7 of 20 cells and the AR(1) in 5 of 20" |
| `documentation/rdp/tables/tab_oos_annual.tex` | the D26 annual-origin cells (D26 also runs at 0.5) |
| `documentation/AUSPAC_WORKING_PAPER.tex:11385`, `.md:6946`, `paper_sections/17-model-properties.md:479` | "$\rho_{af}=0.5$" prose |
| `documentation/rdp/main.pdf` | rebuild |

The plan as written did not mention this. **Design decision (mine):** regenerate the tracked pair in
place at the selected ρ (Step 6), archive the ρ=0.50 bytes, insert a machine-visible STALE banner in
the two `.tex` files, and open a register item for the paper resweep. **Rejected alternative:** emit
the calibration CSV under a ρ-suffixed filename and leave the tracked pair at 0.50. That keeps the
paper valid but leaves **two live OOS yardstick files on disk** — precisely the mixed-convention
hazard requirement (A) exists to close. One tracked yardstick, stamped with the production ρ, is the
safer invariant. The paper staleness is a disclosure, not a defect in the device.

### 0.4 CORRECTION 3 — `read_oos_rmse` parses the header ρ but never asserts on it

`read_oos_rmse.m:37–38` reads `rho_af` into `hdr` and `:43–49` asserts on `mode` and `nobs` **only**.
So today, and after any of the four/twelve edits, `run_forecast` can happily calibrate a ρ=0.9 fan
against a ρ=0.50 yardstick with **no error**. This is not hypothetical — it is the default outcome of
the plan as written. **The guard is mandatory** (Step 6.4) and is the single most important line in
this whole fix.

### 0.5 CORRECTION 4 — C's "innovation basis" is the i.i.d. form, and its horizon profile is measurably wrong

`c_shock_diag4.m:51–58` computes `Vg = Σ_k sd(k)² Σ_{s=1..h} (IRF_{v,s,k})²`. That is exactly
`Σ_m T^m R Σ R' T^{m'}` — the **i.i.d.** accumulation. So every number in `c_shock_diag4.txt` §B,
including the 11.01 pp T+1 figure and the T+4/T+8 rows, is the i.i.d. form. **C never implemented the
persistent process.** Requirement (B) is confirmed as an unmet gap, not a hypothetical.

And the i.i.d. form's *horizon profile* is falsified by the very yardstick 4b calibrates to.
Ratios of `c_shock_diag4.txt` §B "replay INNOVATION sd" to the OOS yardstick in the same block:

| reported series | h=1 | h=4 | h=8 |
|---|---|---|---|
| CPI | 9.40/7.55 = **1.25** | 10.47/11.18 = **0.94** | 11.29/10.92 = **1.03** |
| Cash | 0.22/0.22 = **1.00** | 0.57/3.77 = **0.15** | 1.04/7.06 = **0.15** |
| URATE | 0.98/6.10 = **0.16** | 1.75/12.64 = **0.14** | 2.09/2.82 = **0.74** |

CPI is essentially right at every horizon. **Cash is 1.00× at h=1 and 0.15× at h≥4** — the i.i.d. fan
has almost no medium-horizon interest-rate uncertainty while the realised OOS error is 2.75 pp RMSE
at h=8. A horizon-constant scalar cannot repair a profile that is off by 6.7× in *shape*. This is the
independent, measured reason the persistent form is required: it is the only element of the design
that changes the fan's **growth rate in h**, and it changes it in exactly the direction the OOS
profile demands.

---

## 1. THE DESIGN — three objects, stated as maths first

Notation: `T`, `R` from the REGIME=0 backward solve (`run_forecast.m:32–35`); `ci` the 11 controlled
shock columns (`forecast_obsmap('production')`); `UV` (ne×Tn) the replay shock panel; `uT = UV(:,Tn)`;
`R_c` = `R(:,ci)`, `R_x` = `R` with the `ci` columns zeroed; `s` = `sqrt(diag(M_.Sigma_e))`.

**Convention check, verified:** the forecast step index is the same in both machines.
`run_forecast.m:86` applies `rho^(h-1)` for `h=2..H+1`, i.e. `ρ^s` at forecast step `s=1..H`.
`forecast_backtest_mh.m:215` applies `rho_af^h` for `h=1..Hmax`, i.e. `ρ^s` at step `s`. **Identical.**
Calibrating `c` against the harness is therefore convention-coherent — after ρ is single-sourced.

### 1.1 Object A — the persistent add-factor process (fixes plan items 3 and 4a *jointly*)

For controlled shocks `k ∈ ci`:

```
u_k,s = ρ · u_k,s−1 + σ_k(ρ) · Z_k,s ,     s = 1..H ,     u_k,0 = uT_k
```

For uncontrolled shocks `k ∉ ci`: `u_k,s = s_k · Z_k,s` (i.i.d., `.mod` stderr). This split is not a
convenience — `uT_k = 0` identically for `k ∉ ci` by construction of the replay
(`run_forecast.m:57`: `uv=zeros(ne,1); uv(ci)=u`), so there is **no add-factor to persist** for those
shocks; they are genuine structural innovations and must stay i.i.d.

**The baseline is the conditional mean of this process:** `E[u_k,s] = ρ^s uT_k` for `k ∈ ci`, `0`
otherwise — **byte-identical to the current baseline recursion** at `run_forecast.m:86`. This is why
`c_shock_diag4.txt` §C is a valid pre-registered acceptance table for the baseline: Object A changes
the *fan*, not the *baseline path*.

**Why this and not "i.i.d. `sd(Δu)` bolted onto `ρ^s uT`":** the two forms give the *identical*
distribution at `s=1` (both are `σ·Z_1` added to the same mean), which is exactly why C's single
33.10 → 11.01 acceptance figure cannot discriminate them (requirement B). At `s≥2` the i.i.d. form
throws away the accumulated deviation of the add-factor from its mean path. Concretely, writing
`v_s = u_s − ρ^s uT`, the persistent form has `v_s = ρ v_{s−1} + σZ_s` so
`sd(v_s) = σ·√(Σ_{j=0}^{s−1} ρ^{2j})`; at ρ=0.9 that is **1.00 / 1.35 / 1.73 / 2.07** at s = 1/2/4/8
versus a flat **1.00** for the i.i.d. form. The i.i.d. form under-widens by a factor of 2 at two
years while passing any T+1-only test.

**σ estimator — internally consistent with the imposed ρ (this improves on C's `sd(Δu)`):**

```
σ̂_k(ρ) = std( UV(k,2:Tn) − ρ · UV(k,1:Tn−1) )
```

This is the residual s.d. of *the process actually being simulated*. C's `sd(Δu_k)` is the ρ=1 special
case. If the true AR(1) is `ρ_true`, then `sd(Δu) = σ·√(2/(1+ρ_true))`, so at ρ_true=0.9 `sd(Δu)`
overstates σ by 2.6% and at ρ_true=0.5 by 15.5%. Using `σ̂_k(ρ_af)` makes one number (ρ_af) govern
both the mean decay and the innovation scale — no free parameter, no incoherence. Practical
consequence: at ρ_af=0.9 the widths will land **near** C's §B "innovation" row (within a few percent),
not on it. **C's §B numbers are the right construction, not the target** — see §4 acceptance bands.

### 1.2 Object B — the analytic fan variance (pre-flight, calibration basis, and MC self-check)

Let the deviation of the simulated path from the baseline be `d_s = y_s − Yb(:,s+1)`. Then

```
A_0 = R_c·diag(σ̂) + R_x·diag(s)
A_m = T·A_{m−1} + ρ^m · R_c·diag(σ̂)                     (m ≥ 1)
Var(d_s) = Σ_{m=0}^{s−1} A_m A_m'
```

Derivation: `d_s = Σ_{j=1}^{s} A_{s−j} Z_j`, where the controlled block's loading at lag `m` is
`Σ_{a=0}^{m} ρ^{m−a} T^a R_c diag(σ̂)` (the AR(1)-shock impulse response, which satisfies the
recursion above) and the uncontrolled block's is `T^m R_x diag(s)`.

**Setting ρ = 0 in the `A_m` recursion collapses it to `T^m R diag(sd)` — the i.i.d. form.** One code
path, two settings. This gives the exact discrimination test requirement (B) demands:
at `s = 1` the two forms share `A_0` and must agree to machine precision; at `s ≥ 2` they must differ.

Reported-scale loadings (state `d_s`, so `c` cancels — see §1.3):

| reported series | functional of `d_s` |
|---|---|
| CPI inflation (ann pp) | `4 · e_{pi_au}' d_s` |
| Cash rate (ann pp) | `4 · e_{i_au}' d_s` |
| Unemployment rate (pp) | `1 · e_{u_meas_rep}' d_s` |
| Real GDP growth (ann pp) | `400 · (e_{ln_Q}' d_s − e_{ln_Q}' d_{s−1})` — **suppressed, diagnostic only** |

Gaussian 80% width: `W_v(s) = 2 · 1.2816 · c_v · sqrt( f_v' Var(d_s) f_v )` (for GDPg build the
difference row `L_m = 400·(A_m(rQ,:) − A_{m−1}(rQ,:))`, `A_{−1}=0`, and use `Σ_m L_m L_m'`).

### 1.3 Object C — per-variable, horizon-CONSTANT `c` (fixes 4b, and closes a trap in it)

**Trap in 4b as written.** C §3.5's "per-variable c reproduces every OOS yardstick exactly by
construction: URATE 6.10 / 12.64 / 2.82" is arithmetically exact — check: `2·1.2816·2.381736 = 6.104`,
`·4.931092 = 12.640`, `·1.101976 = 2.824`. It is exact *because the `c` there varies with h as well as
with v*. A per-(variable, horizon) `c` sets `W_v(h) ≡ 2·1.2816·RMSE_oos(v,h)` identically — the fan
stops being a model object and becomes a re-plot of the OOS RMSE table. Under that design **requirement
(B) is untestable**: the persistent and i.i.d. forms give bit-identical published widths, because `c`
absorbs every difference. The adjudicator's "check at h = 1, 4 and 8" would be checking an identity.

**Design (mine):** `c` is per-variable and **constant in h**:

```
c_v = median over h ∈ {1,2,4,8} of  [ RMSE_oos(v,h,'full') / sqrt(e_v' Var(d_h) e_v) ]
```

computed in **model units** (both numerator and denominator), so no ×4 / ×100 bridge enters and the
`dsc` column of the CSV is never used for calibration. (This is the same ratio the current code forms
at `run_forecast.m:138–140`, but with the analytic `sqrt(e_v'Var e_v)` replacing the Monte-Carlo
`std(DEVv)` — removing MC noise from `c` entirely and making the round deterministic in `c`.)

Under a horizon-constant `c_v`, `median_h W_v(h)/yardstick_v(h) = 1` by construction but the **profile
in h is the model's own**, so the h=1/4/8 comparison is a genuine test of Object A. That is exactly
requirement (B)'s intent.

Series → calibration variable map:

| reported fan | `c` from | published? |
|---|---|---|
| CPI inflation | `pi_au` | yes, if STOP-7 passes |
| Cash rate | `i_au` | yes, if STOP-7 passes |
| Unemployment rate | `u_meas_rep` | yes, if STOP-7 passes |
| Real GDP growth | *no OOS row exists* | **NO — suppressed (4c)** |

`yhat_au` and `dln_c` keep their `c` cells as printed diagnostics; they have no reported fan.

**Mandatory disclosure that this design creates.** A single scalar `c` rescales every shock draw, so
the fan remains a coherent *joint* distribution. Per-variable `c` does not: it produces three
independently-calibrated **marginal** intervals. No joint probability statement may be read off the
chart ("chance that GDP is below x *and* CPI above y"), and the fan must not be fed to
`forecast_optcontrol.m` or any consumer requiring a joint density. This must appear in the round's
header text, not in a footnote.

---

## 2. THE PRE-REGISTERED ρ DECISION RULE (requirement C — skill, not plausibility)

**Grid** `Γ = {0, 0.25, 0.50, 0.75, 0.90, 0.95, 1.00}` — *exactly* `c_shock_diag4.m:73`'s sweep, so
every candidate already has a pre-computed baseline acceptance row (`c_shock_diag4.txt` §C). Do not
add grid points; that would break pre-registration.

**Criterion.** For each ρ ∈ Γ, run the OOS loop over the 5 vars × h ∈ {1,2,4,8} × 2 splits. The RW and
AR(1) benchmarks are re-fitted from data only (`forecast_backtest_mh.m:210–211`) and are therefore
**ρ-invariant** — so the criterion below is a pure model-skill statistic:

```
L(ρ; split) = (1/20) · Σ_{v,h} ln( RMSE_M(v,h,split;ρ) / RMSE_RW(v,h,split) )
```

Mean log relative RMSE: unit-free, one equal-weighted cell per (var, h), immune to `u_meas_rep`'s
large pp scale dominating a raw-RMSE average. Also record `n_beatRW(ρ)` = #cells with ratio < 1 on the
full split (**status quo at ρ=0.50 is 7 of 20** — `tab_oos_quarterly.tex:75`, independently derivable
from the committed CSV's `m_rw` column).

**Decision — evaluate in order, first match wins. Print every branch test with its numbers.**

| # | condition | action |
|---|---|---|
| D1 | `ρ* ≤ 0.50` where `ρ* = argmin_Γ L(ρ;full)` | **ESCALATE.** OOS skill does not support persisting the add-factor at all. Adopting 0.9 anyway would be moment-matching a config to make a failing baseline pass — the COMFX/0.0395 pattern. **Block stands.** |
| D2 | `L(0.90) > L(0.50)` | **ESCALATE.** 0.9 is the value the plan, the register (§1 table, §5.22(a)) and the report all publish; if it is worse than status quo on skill it cannot be shipped, whatever else wins. |
| D3 | `\|argmin_full − argmin_exCOVID\|` > one grid step | **ESCALATE.** The choice is a COVID artefact. |
| D4 | `n_beatRW(ρ*) < 7` | **ESCALATE.** The published headline skill count must not deteriorate to buy a narrower fan. |
| D5 | `ρ* ∈ {0.75, 0.90, 0.95}` and `L(0.90) ≤ L(ρ*) + 0.010` | **ADOPT ρ_af = 0.90.** (0.9 within 1% average RMSE of the grid optimum ⇒ prefer the pre-registered value.) Baseline acceptance = C's 0.90 row, verbatim. |
| D6 | `ρ* ∈ {0.75, 0.95}` and `L(0.90) > L(ρ*) + 0.010` | **ADOPT ρ_af = ρ\*.** Baseline acceptance = C's row for that ρ. If ρ*=0.75, additionally flag that min URATE is **+0.10 pp** — AC-B5 passes by 0.10 pp, which is not a margin; say so in the round. |
| D7 | `ρ* = 1.00` and `L(1.00) < L(0.90) − 0.010` | **ESCALATE.** A unit-root add-factor makes the projection non-mean-reverting and is a device-*design* decision, not a config fix; it is also strictly worse on the already-published wage caveat (min π_w **−9.38** vs **−3.91** at 0.9, `c_shock_diag4.txt` §C). |
| D8 | `ρ* = 1.00` and `L(1.00) ≥ L(0.90) − 0.010` | **ADOPT ρ_af = 0.90** (flat top; parsimony + the pre-registered wage tie-break). |

**Pre-registered baseline acceptance rows** (`c_shock_diag4.txt` §C — GDPg T+1, min URATE, max 10y,
min π_w, max cash, over the reported horizons T+1/2/4/6/8/12):

| ρ | GDPg T+1 | min URATE | max 10y | min π_w | max cash |
|---|---|---|---|---|---|
| 0.50 (current) | 1.28 | **−2.03** | 11.08 | −9.34 | 8.01 |
| 0.75 | 3.68 | +0.10 | 9.34 | −6.21 | 7.29 |
| **0.90** | **5.12** | **+3.13** | **6.83** | **−3.91** | **5.71** |
| 0.95 | 5.60 | +3.56 | 5.49 | −5.92 | 4.50 |
| 1.00 | 6.08 | +4.48 | 5.00 | −9.38 | 4.27 |

**NAIRU anchor trap.** `c_shock_diag4.m:68` hardcodes `nb = 4.1920` for the URATE column, whereas
`run_forecast.m:64–69` reads `nairu_bar.mat` at the jump-off quarter. They currently agree
(`forecast_round.txt:3,83`: `NAIRU_bar(T)=4.1920`). **Assert `abs(nb_path(1) − 4.1920) < 5e-4`; if it
differs, shift the URATE acceptance by `nb_path(1) − 4.1920` before comparing.** Otherwise a NAIRU
refresh silently breaks a pre-registered acceptance number.

---

## 3. THE RECIPE — execute in order, serially, never two Dynare runs at once

**Every step that runs MATLAB compiles `au_pac.mod` into the shared `dynare/au_pac/` directory.
Run one at a time. If any run behaves oddly, `rm -rf dynare/au_pac` and redo it alone.**
Invocation: `/Applications/MATLAB_R2026a.app/bin/matlab -sd /Users/davidstephan/Documents/AUSPAC/dynare -batch "<script>"`.

Scratch dir for baselines and evidence:
`/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/<session>/scratchpad/D_fix/` (create it).

---

### STEP 0 — byte baselines (no MATLAB)

```
mkdir -p <SCRATCH>/D_fix/base
cd /Users/davidstephan/Documents/AUSPAC
cp dynare/results_forecast_eval_mh.csv dynare/results_forecast_eval_mh.txt \
   dynare/forecast_round.txt dynare/D26_oos_results.txt <SCRATCH>/D_fix/base/ 2>/dev/null
git status --porcelain > <SCRATCH>/D_fix/base/git_status_before.txt
```

**Acceptance 0:** `base/` contains at least the two `results_forecast_eval_mh.*` files.
Record `git status --porcelain | wc -l` — this is the dirty-file count you must be able to explain at
the end. **Do not run any git command that mutates state.**

---

### STEP 1 — create the single source: `dynare/forecast_cfg.m`

Repo precedent for shared config is a function returning the canonical object
(`forecast_obsmap.m`). Follow it exactly — a function, not a `.mat`, not a script, so there is no
load-order or stale-cache failure mode.

```matlab
function C = forecast_cfg()
%FORECAST_CFG  Canonical AU-PAC forecast-DEVICE configuration. SINGLE SOURCE OF TRUTH.
% Every production forecast/backtest/OOS script reads rho_af from here. Before 2026-07-27 the
% value was duplicated as a literal in TWELVE tracked scripts (run_forecast.m:23,
% forecast_backtest_mh.m:73, D26_oos_harness.m:120, forecast_backtest_divisions.m:64,
% forecast_backtest_industry.m:102, forecast_optcontrol.m:62, forecast_density.m:26,
% forecast_conditional.m:28, forecast_baseline.m:39, forecast_backtest.m:22,
% forecast_currentvintage.m:180, forecast_ragged.m:62), so the forecast and the OOS yardstick it
% calibrates against could silently disagree. See research/sessions_archive/session_2026-07-27/D_forecast_device_fix.md.
%
% rho_af = per-quarter decay of the terminal residual add-factor, AND (from 2026-07-27) the AR(1)
%   coefficient of the persistent add-factor process whose innovation s.d. is estimated AT this
%   same rho (forecast_shock_scale.m mode 'replay_af'). One number governs mean decay and scale.
%   SELECTED BY OOS SKILL over the pre-registered grid {0,0.25,0.5,0.75,0.9,0.95,1.0}; see
%   dynare/results_forecast_rho_sweep.txt for the criterion and the winning value's evidence.
%   Measured replay-residual AR(1) of the five flagged shocks: 0.925-1.002 (c_shock_diag4.txt A).
% NOTE: the rho_af = 0 SENSITIVITY arms (forecast_backtest_mh.m:83, D26_oos_harness.m:222) are
%   deliberate literals and must NOT read this field.
C.rho_af   = 0.5;      % <-- Step 5 sets this to the OOS-selected value. 0.5 during Steps 1-3.
C.H        = 12;
C.N        = 3000;
C.Hset_oos = [1 2 4 8];
C.rho_grid = [0 0.25 0.5 0.75 0.9 0.95 1.0];
end
```

**Acceptance 1:** `matlab -batch "disp(forecast_cfg())"` prints `rho_af: 0.5000`. No other change yet.

---

### STEP 2 — wire all twelve sites, plus promote the two recursions to files. ρ STILL 0.5.

**2a.** Replace the literal at each of the twelve sites with a read from `forecast_cfg()`. Pattern:

```matlab
% before:  rho_af=0.5; Hset=[1 2 4 8]; Hmax=max(Hset);
% after:
CFGF=forecast_cfg(); rho_af=CFGF.rho_af; Hset=CFGF.Hset_oos; Hmax=max(Hset);   % single-sourced (D fix)
```

`run_forecast.m:23` becomes `CFGF=forecast_cfg(); CFG.rho_af=CFGF.rho_af; CFG.H=CFGF.H; CFG.N=CFGF.N;`
(keep the `CFG.` struct so the rest of the script is untouched).
`forecast_optcontrol.m:62` becomes `CFG.rho_af = forecast_cfg().rho_af;   % single-sourced`.
Sites 11 and 12 spell the variable `rho`: `rho = forecast_cfg().rho_af;`.

**2b.** Do **not** touch `forecast_backtest_mh.m:83`, `D26_oos_harness.m:222`,
`s2_proof_oneorigin_u_obs.m:156`, or any `c_shock_diag*.m`. Add a one-line comment at each of the
first three: `% DELIBERATE literal: rho_af=0 sensitivity arm / frozen proof -- do NOT single-source.`

**2c.** Promote `forecast_backtest_mh.m`'s two local functions to standalone files, verbatim,
so the ρ sweep in Step 4 provably uses the same recursion as the tracked emitter:

- `dynare/forecast_replay_loop.m` ← body of `forecast_backtest_mh.m:190–197` (`replay_loop`)
- `dynare/forecast_eval_loop.m`   ← body of `forecast_backtest_mh.m:204–229` (`eval_loop`)

Copy the bodies character-for-character; change only the `function` line and add a header comment.
Delete the local copies and let `forecast_backtest_mh.m` call the new files. **No logic edit.**

**Acceptance 2:**
`grep -rn "rho_af *= *0\.5\|rho *= *0\.5" dynare/*.m | grep -v c_shock_diag | grep -v s2_proof`
returns **zero** lines. And `grep -c "forecast_cfg" dynare/*.m` shows a hit in all twelve files.

---

### STEP 3 — prove the refactor is a NO-OP (this is STOP-1)

Run **serially**, one at a time:

1. `matlab -sd dynare -batch "run_forecast"` → `dynare/forecast_round.txt`
2. `matlab -sd dynare -batch "forecast_backtest_mh"` → `results_forecast_eval_mh.{txt,csv}`

Then diff against `base/`, ignoring only the generated-timestamp line:

```
diff <(grep -v '^# mode=' <SCRATCH>/D_fix/base/results_forecast_eval_mh.csv) \
     <(grep -v '^# mode=' dynare/results_forecast_eval_mh.csv)
diff <SCRATCH>/D_fix/base/results_forecast_eval_mh.txt dynare/results_forecast_eval_mh.txt
diff <SCRATCH>/D_fix/base/forecast_round.txt dynare/forecast_round.txt
```

Also verify the header still stamps `rho_af=0.50` and `nobs=132`.

**Acceptance 3 (STOP-1):** all three diffs are **empty** except the `# mode=...generated=` line of the
CSV. Any other difference means the refactor changed behaviour — **STOP and report the diff.** Do not
proceed to Step 4 with an unexplained diff; every later acceptance number rests on this.

*(`forecast_round.txt` should be bit-identical: `rng(20260628)` is fixed at `run_forecast.m:102`, so
the Monte Carlo is deterministic.)*

---

### STEP 4 — measure OOS skill across the pre-registered ρ grid (requirement C evidence)

New script `dynare/d_rho_af_oos_sweep.m` — **untracked evidence, writes a new file only**:

1. Copy `forecast_backtest_mh.m:1–72` structurally (Dynare solve, `T`,`R`, both obs maps, `D2`,
   `t0set = qidx(2015,1):qidx(2023,4)`, `covid`, `replay_loop` for the 11-obs production panel).
2. `vars = {'pi_au','yhat_au','i_au','dln_c','u_meas_rep'}` (same as `:76`), `Hset = [1 2 4 8]`.
3. For each `ra` in `forecast_cfg().rho_grid`: call `forecast_eval_loop(YP11,UV11,T,R,D2,oi11,kv,t0set,covid,ra,Hset,4,5)`
   → `RM,RR,RA,CNT`. `RR`/`RA` are ρ-invariant — **assert** `max|RR(:,:,:;ra) − RR(:,:,:;0.5)| < 1e-12`
   for every `ra`. (If this fails, the benchmark is contaminated by the model and the whole criterion
   is void → STOP.)
4. `L(ra,split) = mean over the 20 (v,h) cells of log(RM./RR)`; `nbeat(ra,split) = sum(RM./RR < 1)`.
5. Write `dynare/results_forecast_rho_sweep.txt`: for each ρ — `L_full`, `ΔL_full = L−L(0.5)`,
   `L_exCOVID`, `ΔL_exC`, `nbeat_full`, `nbeat_exC`; then the full 5×4 `m/RW` matrix for ρ=0.5 and for
   the argmin; then the D1–D8 branch tests each printed with its numbers and the resulting verdict.
6. Print `rho_star_full`, `rho_star_exC`, and the literal `VERDICT: ADOPT rho_af=<x>` or
   `VERDICT: ESCALATE (branch D<k>)`.

**Acceptance 4:**
(i) the ρ=0.50 column of the sweep reproduces the committed CSV's `m_rw` values to `1e-6`
    (`RM(v,h,'full')/RR(v,h,'full')` vs the CSV's `m_rw` column) — this proves the sweep harness is
    the production harness;
(ii) `nbeat_full(0.5) == 7` (matches `tab_oos_quarterly.tex:75`);
(iii) the RW-invariance assertion in (3) passed;
(iv) the script printed exactly one `VERDICT:` line.

Any failure of (i)–(iii) → **STOP** (the yardstick is not the yardstick).

---

### STEP 5 — apply the decision rule

Read the `VERDICT:` line.

- **ESCALATE** → go to §5 (Escalation branch). **Do not edit `forecast_cfg.m`. Do not regenerate the
  tracked CSV. The block stands.** Everything from Step 6 on is skipped.
- **ADOPT ρ_af = x** → set `C.rho_af = x;` in `forecast_cfg.m` and update its comment with the
  measured `ΔL` and `nbeat` that justified it. Proceed.

**Acceptance 5:** `forecast_cfg().rho_af == x`, and `x ∈ {0.75, 0.90, 0.95}`.
(By construction of D1/D7 no other value can reach here. If it did, **STOP**.)

---

### STEP 6 — regenerate the tracked OOS yardstick at the selected ρ, and close the mixed-convention hole

**6.1** Archive the ρ=0.50 bytes as recoverable provenance for the paper:

```
cp dynare/results_forecast_eval_mh.csv dynare/results_forecast_eval_mh_rho050.csv
cp dynare/results_forecast_eval_mh.txt dynare/results_forecast_eval_mh_rho050.txt
```
(Untracked snapshots. Note `.gitignore:19` excludes `*.txt`; if these are to survive they need
`git add -f` by a human — record that in the register, do not run git.)

**6.2** Re-run `matlab -sd dynare -batch "forecast_backtest_mh"` (serially). It now picks up ρ=x from
`forecast_cfg()` and re-stamps the header.

**6.3** Verify the regeneration:
- header reads `rho_af=<x>` with the right two decimals, `mode=production`, `nobs=132`, `origins=36`;
- 40 data rows, same 5 vars × 4 h × 2 splits;
- the `m_rw`/`m_ar1` values match the Step-4 sweep's ρ=x column to `1e-6` (**cross-check between two
  independent code paths**);
- `nbeat_full ≥ 7`.

**6.4 — MANDATORY GUARD (correction 3; this is the fix's keystone).** Add to `read_oos_rmse.m`, after
the existing `nobs` assertion at `:47–49`:

```matlab
    % D fix 2026-07-27: the artefact's add-factor convention MUST equal the caller's, or a fan
    % calibrated on this yardstick mixes two conventions (the failure mode that blocked the round).
    assert(isfield(hdr,'rho_af') && ~isnan(hdr.rho_af), 'read_oos_rmse:no_rho_af', ...
        '%s header has no parsable rho_af= field -- regenerate with forecast_backtest_mh.m.', path);
    assert(abs(hdr.rho_af - forecast_cfg().rho_af) < 1e-9, 'read_oos_rmse:rho_af_mismatch', ...
        ['OOS artefact %s was built at rho_af=%.4f but forecast_cfg() says %.4f. The fan calibration ' ...
         'would mix two add-factor conventions -- regenerate it (forecast_backtest_mh.m).'], ...
        path, hdr.rho_af, forecast_cfg().rho_af);
```

**Acceptance 6a:** with the guard in place, `read_oos_rmse('results_forecast_eval_mh_rho050.csv',132)`
**must throw** `read_oos_rmse:rho_af_mismatch`, and `read_oos_rmse('results_forecast_eval_mh.csv',132)`
must succeed. **This is a falsification test of the guard itself — run it, don't assume it.** If the
first call succeeds, the guard is not wired.

**6.5 — paper staleness banner (correction 2).** Insert at the top of both
`documentation/rdp/tables/tab_oos_quarterly.tex` and `documentation/rdp/appendix/G_oos.tex`:

```
%% !! STALE AS OF 2026-07-27 !! Every RMSE / m-RW / m-AR1 cell below, and every "rho_af=0.50"
%% statement, was measured at the SUPERSEDED production add-factor decay 0.50. Production is now
%% rho_af=<x> (dynare/forecast_cfg.m, selected on OOS skill -- see
%% dynare/results_forecast_rho_sweep.txt and research/sessions_archive/session_2026-07-27/D_forecast_device_fix.md).
%% Regenerate from dynare/results_forecast_eval_mh.txt before the next PDF build. The rho_af=0
%% SENSITIVITY rows are unaffected (that arm is a deliberate literal, not the production value).
```

Do **not** rewrite the 40 cells in this pass unless explicitly scoped to — that is a paper-refresh
task with its own resweep and PDF rebuild. **Register item owed** (§7 item 3).

---

### STEP 7 — build the persistent-add-factor engine (Object A + Object B)

**7.1** Extend `forecast_shock_scale.m` with a third mode `'replay_af'` and richer provenance
(this also closes C §6 item 1 — the wrong FLAG statistic):

```matlab
        case 'replay_af'
            % D fix 2026-07-27: innovation s.d. of the PERSISTENT add-factor process actually
            % simulated, u_s = rho*u_{s-1} + sigma*Z, estimated AT the imposed rho. The rho=1 case
            % is sd(diff(u)); the level s.d. std(UV) is NOT an innovation scale for a residual that
            % cannot reject a unit root (c_shock_diag4.txt A: AR(1) 0.99-1.00 on eps_10y/eps_n_nm/eps_q).
            rho = forecast_cfg().rho_af;
            sd = sd_dec;
            sd(ci) = std(UV(ci,2:end) - rho*UV(ci,1:end-1), 0, 2);
```

and add to `prov`: `level` (`std(UV(ci,:),0,2)`), `innov` (the `'replay_af'` value), `ar1`
(`arrayfun` of `u(1:end-1)\u(2:end)`), `ratio_innov` (`innov./declared`), keeping `declared`,
`replay`, `ratio` for backward compatibility with the legacy A/B arm.

**7.2** New file `dynare/forecast_fan_var.m` — the analytic variance engine, ρ-parameterised so the
same code produces both forms:

```matlab
function [Am, V] = forecast_fan_var(T, R, ci, sd, rho, H)
%FORECAST_FAN_VAR  Analytic loadings and variance of the fan's deviation from the baseline.
% Persistent add-factor on the CONTROLLED block only (uncontrolled shocks have uT=0 identically,
% so they are genuine i.i.d. innovations). rho=0 collapses to the i.i.d. form T^m*R*diag(sd).
%   Am{m+1} = loading of d_s on Z_{s-m};  V{s} = Var(d_s) = sum_{m=0}^{s-1} Am{m+1}*Am{m+1}'.
    n = size(T,1); ne = size(R,2);
    Rc = zeros(n,ne); Rc(:,ci) = R(:,ci);      % controlled columns
    Rx = R; Rx(:,ci) = 0;                      % uncontrolled columns
    S  = diag(sd);
    Am = cell(H,1);
    Am{1} = Rc*S + Rx*S;                       % == R*S : the two forms share A_0 (h=1 identity)
    for m = 1:H-1
        Am{m+1} = T*Am{m} + (rho^m)*(Rc*S);
    end
    V = cell(H,1); acc = zeros(n,n);
    for s = 1:H
        acc = acc + Am{s}*Am{s}.';
        V{s} = acc;
    end
end
```

**Acceptance 7 (STOP-5a — the exact h=1 identity, and the discrimination test STOP-6):**
in a scratch script, with the same `sd = σ̂(ρ_af)`:
- `[~,Vp] = forecast_fan_var(T,R,ci,sd,rho_af,12)` and `[~,Vi] = forecast_fan_var(T,R,ci,sd,0,12)`;
- **assert `max(abs(Vp{1}-Vi{1})) < 1e-12`** — the two forms MUST coincide at h=1. This proves the
  initialisation is at `u_0 = uT` and not at zero. If it fails, the implementation is wrong.
- **assert `Vp{s}(v,v) > Vi{s}(v,v)` strictly for `s ∈ {2,4,8}` and `v ∈ {pi_au, i_au, u_meas_rep}`**,
  and print the width ratios `sqrt(Vp/Vi)` at s = 1/2/4/8. If any h≥2 ratio is within `1e-6` of 1,
  the persistent term is not being applied → **STOP-6**.
- Print the pure add-factor input ratio `sqrt(Σ_{j<s} ρ^{2j})` = 1.000 / 1.345 / 1.731 / 2.071 at
  ρ=0.9 for s=1/2/4/8, as the theoretical reference the output ratios should be broadly consistent
  with (they are not required to equal it — `T`-accumulation and sign cancellation intervene).

---

### STEP 8 — rewire the round: `run_forecast.m`

Ordered edits. Nothing in the baseline (`:86`) or scenario (`:88–93`) blocks changes — verify that by
Acceptance 8a.

**8a. Baseline acceptance FIRST, before touching the fan.** With `forecast_cfg().rho_af = x` and no
fan change yet, run `run_forecast` and check the baseline table against §2's pre-registered row for
ρ=x, after the NAIRU shift:

```
assert |GDPg(T+1)   − row.GDPg | ≤ 0.02
assert |min URATE   − (row.URATE + (nb_path(1) − 4.1920))| ≤ 0.02
assert |max 10y     − row.y10  | ≤ 0.02
assert |min wage g  − row.piw  | ≤ 0.02
assert |max cash    − row.cash | ≤ 0.02
```
over the reported horizons T+1/2/4/6/8/12 only (that is the set `c_shock_diag4.m:68` uses: `HZ=[2 3 5 7 9 13]`).

**This is STOP-4 and it is the load-bearing reproduction test of C's diagnosis.** Failure means the
diagnosis is wrong → stop, block stands.

At ρ=0.90 specifically: **5.12 / +3.13 / 6.83 / −3.91 / 5.71**, and `min URATE > 0` ⇒ the AC-B5
deviation is *removed*, which disposes of register §1 owed decision 1 (see §7).

**8b. Draw basis.** Replace `run_forecast.m:97–98` with

```matlab
[sd_af,   prov] = forecast_shock_scale('replay_af', UV, ci, M_);   % production (persistent process)
[sd_repl, prov_lvl] = forecast_shock_scale('replay',   UV, ci, M_);% legacy level basis, A/B only
[sd_decl, ~ ]   = forecast_shock_scale('declared', UV, ci, M_);
```

**8c. Persistent recursion in the ensemble.** Replace the inner draw at `:117`. The add-factor now
carries state across `h`, so it must be initialised per Monte-Carlo path:

```matlab
    for m=1:N
        y=y0; lnq_prev=y(rQ);
        uaf = uT;                                   % persistent add-factor state, init at u_T
        ...
        for h=2:H+1
            uaf(ci)  = rho*uaf(ci) + sd(ci).*Z(ci,h-1,m);        % controlled: AR(1) at rho
            uoth     = sd.*Z(:,h-1,m); uoth(ci) = 0;             % uncontrolled: i.i.d.
            y = T*y + R*(uaf + uoth);
```
with `uaf(~ci)` never written (it is 0 from `uT`). Keep the paired-`Z` discipline and the AC-C7
checksum assertion at `:129` exactly as is.

*Self-check:* at `h=2` (forecast step 1) this gives `uaf(ci) = rho*uT(ci) + sd.*Z_1`, whose mean is
`rho^1*uT(ci)` — matching the baseline at `:86`. The legacy arm keeps `(rho^(h-1))*uT + sd.*Z`.

**8d. Analytic `c`, per variable, horizon-constant.** Replace `:105–149`:

```matlab
kv_cal = {'pi_au','yhat_au','i_au','dln_c','u_meas_rep'};       % u_meas_rep now IN the set
r_cal  = cellfun(@(v) row(v), kv_cal);
Hset_cal = CFGF.Hset_oos;                                        % [1 2 4 8]
[~, Vaf] = forecast_fan_var(T, R, ci, sd_af, rho, H);
OOS = read_oos_rmse('results_forecast_eval_mh.csv', Tn);          % now rho-guarded
cells = zeros(numel(kv_cal), numel(Hset_cal));
for j=1:numel(kv_cal)
  for hi=1:numel(Hset_cal)
      h = Hset_cal(hi);
      sd_an = sqrt(Vaf{h}(r_cal(j), r_cal(j)));                   % analytic, model units, no MC noise
      cells(j,hi) = OOS.rmse(kv_cal{j}, h, 'full') / max(sd_an, 1e-12);
  end
end
c_v = median(cells, 2);                                           % PER VARIABLE, CONSTANT IN h
```

Then apply per reported series (`c_pi = c_v(1)`, `c_i = c_v(3)`, `c_u = c_v(5)`):

```matlab
CP_prod = (1-c_pi)*CPx + c_pi*FAN.replay_af.CP;
CA_prod = (1-c_i )*CAx + c_i *FAN.replay_af.CA;
UR_prod = (1-c_u )*URx + c_u *FAN.replay_af.UR;
```
(The `(1-c)X + cF` form is exact because the recursion is linear in the draws — the existing comment
at `:152–154` already establishes this; it is unchanged by making `c` variable-specific.)

**MC-vs-analytic cross-check (STOP-5b):** for each of `pi_au, i_au, u_meas_rep` and `h ∈ {1,2,4,8}`,
assert `|std(DEV_mc) / sqrt(V{h}(v,v)) − 1| ≤ 0.05`. At N=3000 the sampling s.e. of a Gaussian s.d. is
~1.3%, so 5% is ~4σ. Failure = an implementation bug in 8c, not noise.

**8e. Suppress the GDP-growth fan (4c).** Remove `'Real GDP growth', GD_prod` from the plotted loop at
`:193`. In its place print, in the fan section:

```
Real GDP growth   | FAN SUPPRESSED. There is no GDP-growth row in results_forecast_eval_mh.csv --
                  | the calibration variables are pi_au / yhat_au / i_au / dln_c / u_meas_rep, so the
                  | headline series is the ONE series with no out-of-sample yardstick anywhere in the
                  | repo. Its previously-published T+1 80% interval (33.04 pp) exceeded the realised
                  | UNCONDITIONAL 80% spread of AU quarterly GDP growth (9.84 pp ex-COVID / 11.63 pp
                  | full sample, RBA H1 GGDPCVGDP, 266 obs) by 2.8-3.5x. The BASELINE GDP-growth path
                  | above is unaffected and is published. Restore this fan only when a GDP-growth row
                  | exists in the OOS artefact.
```

Keep the *raw* GDPg width as a printed diagnostic (STOP-8) but never as a P10/P90 row.

**8f. Fix the FLAG statistic** (`:198–202`) to use `prov.ratio_innov` and add `AR(1)` and level-ratio
columns, with the header line:
`shock | declared | sd(level) | sd(innov@rho) | innov/decl | AR(1)  <-- FLAG on innov/decl only`.
The level column stays visible but is explicitly labelled *not* a scale statistic. Rationale, to be
printed: a near-random-walk residual's level s.d. is a window-length artefact and grows with every
vintage, so the old FLAG fires on persistence and will fire harder each quarter for no substantive
reason (`c_shock_diag.md` §6 item 1; thirds of sample for `eps_10y`: 0.435 → 0.895 → 0.996).

**8g. Header and disclosure text.** The round header must now state, in this order:
`add-factor: persistent AR(1) rho=<x> (single-sourced, forecast_cfg.m; selected on OOS skill, dL=<..>)`;
`fan: per-variable c (CPI <c_pi>, cash <c_i>, urate <c_u>), horizon-constant, analytic basis`;
`fan = three independently-calibrated MARGINAL intervals, NOT a joint density -- no joint probability
statement may be read from it, and it must not be fed to forecast_optcontrol.m`;
then the two verbatim caveats from C §5 / SESSION_REPORT §2:

> "**Residual caveat that must be published anyway: wage growth stays at −3.9% to −9.4% at every
> `rho_af`, because `eps_w`'s terminal residual is −13.9 pp annualised.** Ship the baseline with
> that one series flagged, not the whole table."

> "**4d (disclose, do not fix):** the URATE fan on the innovation basis is 0.98 pp vs a 6.10 pp OOS
> yardstick — the model is genuinely far worse at unemployment than its innovations imply. This is
> the existing `u_meas_rep` finding and the pending `.mod` measurement-shock escalation. Keep the
> existing caveat text."

**Requirement 4d, restated precisely for this design.** Under per-variable `c` the URATE *published*
width no longer shows the gap — `c_u` absorbs it (expect `c_u ≈ 3–6`). The disclosure must therefore
report the gap explicitly as a number, not leave it implicit: print
`URATE innovation-vs-OOS gap: raw model-implied 80% width <w> pp at T+1 vs OOS-implied <y> pp
(ratio <w/y>); the published URATE fan is the OOS width, reached by c_u=<c_u>. A c of this size means
the URATE fan is an OOS-error band, not a model-implied density.` The old text (`:188–192`) said the
fan was "several pp wide"; that framing is now wrong and must be replaced, not appended to.

---

### STEP 9 — final acceptance sheet

Run `run_forecast` once more (serially) and record, in one table:

| check | test | source of the comparator |
|---|---|---|
| A1 | baseline row matches §2's pre-registered ρ=x row, ±0.02, NAIRU-shifted | `c_shock_diag4.txt` §C |
| A2 | `min URATE > 0` over T+1..T+12 | AC-B5 |
| A3 | analytic h=1 identity `Vp{1}==Vi{1}` to 1e-12 | STOP-5a |
| A4 | persistent > i.i.d. strictly at h=2,4,8 for `pi_au`,`i_au`,`u_meas_rep` | STOP-6 |
| A5 | MC/analytic s.d. within 5% for the 3 published vars × h=1,2,4,8 | STOP-5b |
| A6 | width/yardstick ratio ∈ [0.67, 1.50] at h=1,2,4,8 for each published var | STOP-7 |
| A7 | raw (c=1) GDPg 80% width at T+1 ≤ 11.63 pp | STOP-8, external falsification |
| A8 | `read_oos_rmse` throws on the archived ρ=0.50 CSV, succeeds on the live one | STOP-3 |
| A9 | `git diff --name-only` lists **zero** `*.mod` and zero pin/gate files | STOP-9 |
| A10 | `nbeat_full ≥ 7` in the regenerated CSV | STOP-2/D4 |

**Requirement (B) is satisfied only by A3 + A4 + A6 read together**, and A6 is the horizon test the
adjudicator asked for: it is evaluated against **every regenerated OOS row**, not against C's
ρ=0.50-era 6.10 / 12.64 / 2.82 and 7.55 / 11.18 / 10.92 figures, which will not reproduce verbatim
and are **not the target**.

**STOP-7 partial-failure branch (pre-registered, so it is not a judgement call at run time):**
if exactly **one** of {CPI, Cash, URATE} falls outside `[0.67, 1.50]` at any of h=1,2,4,8, that one
series' fan is **suppressed** exactly like GDP growth, with the measured ratio profile printed as the
reason. If **two or more** fail, the fan as a whole is not publishable: **STOP, the density fan stays
BLOCKED**, and only the baseline (A1/A2) and the already-cleared conditional mode are released. Given
§0.5's measured i.i.d. profile (Cash 1.00/0.15/0.15) this branch has a real chance of firing for Cash
even under the persistent form — that is the honest possibility this design refuses to paper over.

---

## 4. STOP CONDITIONS — any ONE halts the unblock

| # | condition | consequence |
|---|---|---|
| **STOP-1** | Step 3's no-op diff is non-empty beyond the CSV timestamp line | refactor changed behaviour; every later acceptance is void. Fix or revert the refactor. |
| **STOP-2** | Step 4's ρ=0.50 column fails to reproduce the committed `m_rw` to 1e-6, or `nbeat_full(0.5) ≠ 7`, or the RW-invariance assertion fails | the sweep harness is not the production harness; the skill criterion is void. |
| **STOP-3** | `read_oos_rmse` does not throw on a ρ-mismatched artefact | the mixed-convention hole is still open. Nothing may be published. |
| **STOP-4** | baseline at ρ=x deviates >0.02 from §2's pre-registered row (NAIRU-shifted) | C's diagnosis is wrong. **Block stands** — this is the verbatim register stop rule. |
| **STOP-5a** | `Vp{1} ≠ Vi{1}` to 1e-12 | the add-factor is not initialised at `u_T`; the T+1 fan is wrong. |
| **STOP-5b** | MC/analytic s.d. mismatch >5% for any published var at h∈{1,2,4,8} | implementation bug in the persistent recursion. |
| **STOP-6** | persistent and i.i.d. widths agree to 1e-6 at any h≥2 | requirement (B) is not met — the i.i.d. form is still live and silently under-widens h≥4. |
| **STOP-7** | ≥2 of {CPI, Cash, URATE} outside [0.67, 1.50] × yardstick at any h∈{1,2,4,8} | fan not publishable; **density fan stays BLOCKED**. (Exactly 1 ⇒ suppress that series and publish the rest, disclosed.) |
| **STOP-8** | raw GDPg 80% width at T+1 > 11.63 pp | the width construction is still wrong somewhere; the model-free falsification has not been cleared. |
| **STOP-9** | `git diff --name-only` shows any `*.mod`, `CURRENT_IRF_PINS.txt`, `check_bk_report*.txt`, or `aux/kappa_c_gn_regen.txt` change | scope breach: the fix has touched the gated model. Revert that file. |
| **ESC** | any of D1–D4, D7 fires in Step 5 | **ESCALATE (§5). Nothing lands. Block stands.** |

And the standing rules: **no `git commit`/`stash`/`push`/`branch`**; **never two Dynare runs at once**;
do not re-litigate `theta_cost=0`, `lambda_hyst=0`, `kappa_nfa=0`, `lambda_rw_lvl=0.055`, `b_fill_n=0`,
`a_to_stamp=1.50`, the +1 PV restriction, the insulated belief VAR, the hand-rolled m=1 MCE recursion,
`kappa_w=351.7`, `sigma_q=0.0042`, `beta_s_tot=0.0003`, `alpha_c_r=0`.

---

## 5. ESCALATION BRANCH (requirement C's failure mode)

If D1, D2, D3, D4 or D7 fires, **do not adjust the criterion, do not extend the grid, do not switch
splits, and do not adopt 0.9 anyway.** Write `research/sessions_archive/session_2026-07-27/D_escalation.md` containing:

1. The full ρ-sweep table: `L_full`, `ΔL_full`, `L_exC`, `ΔL_exC`, `nbeat_full`, `nbeat_exC` for all
   seven grid points, plus the 5×4 `m/RW` matrices at ρ=0.50 and at ρ*.
2. Which branch fired, with its numbers.
3. The statement of the conflict, in these terms: *the residual-persistence measurement (AR(1)
   0.925–1.002) says persist the add-factor; the out-of-sample skill measurement says it does not
   help. Two measurements disagree. Choosing 0.9 because it turns a negative unemployment rate
   positive would be selecting a device parameter on baseline plausibility after the skill test
   failed — the same construction that killed COMFX's 0.0395 (SESSION_REPORT §1.6, register §5.20).*
4. **The pre-registered alternative to escalate WITH — do not implement it, propose it.** A single
   scalar ρ across all eleven shocks is itself a mis-specification: the measured replay-residual AR(1)
   spans −0.235 (`eps_pi_us`) to 1.002 (`eps_10y`) (`c_shock_diag4.txt` §A). The coherent successor is
   a **per-shock** decay `ρ_k = clip(AR1̂_k, 0, 0.99)` with `σ̂_k = std(u_k(t) − ρ_k u_k(t−1))`, which
   is measured rather than chosen and is standard FRB/US per-equation add-factor practice. It is
   cheap (no `.mod`, no gate) but it invalidates every pre-registered acceptance number in
   `c_shock_diag4.txt` §C, so it needs its own designed acceptance set — hence a decision, not a
   patch.
5. The consequent status: **unconditional baseline BLOCKED, density fan BLOCKED, conditional/scenario
   mode remains CLEARED** (its behaviour never depended on ρ_af or on the draw basis —
   `run_forecast.m:88–93` solves `eps_i` to hit an imposed cash path each quarter; the add-factor
   enters only through `uo` and is common to baseline and scenario, so the *effect* rows
   `GDPg(Yc)−GDPg(Yb)` are near-invariant to ρ).

Leave `forecast_cfg().rho_af = 0.5`, leave the tracked CSV at ρ=0.50, leave the paper untouched, and
report.

---

## 6. THE `.mod` / GATE / PIN NON-EXPOSURE CLAIM — VERIFIED, NOT ASSUMED

**Files this fix writes.** New: `forecast_cfg.m`, `forecast_fan_var.m`, `forecast_replay_loop.m`,
`forecast_eval_loop.m`, `d_rho_af_oos_sweep.m`. Edited: the twelve ρ sites, `forecast_shock_scale.m`,
`read_oos_rmse.m`, `run_forecast.m`, `forecast_backtest_mh.m`, plus two `.tex` comment banners.
**Zero `.mod` files.** No parameter, no `shocks;` block, no `stderr`.

**Four independent verifications that the gate battery and the pins cannot move:**

1. **No stderr is changed at all.** This design does not repin any `stderr` — §0.1 establishes the
   repin is a no-op on the deliverable anyway. So even C §4.5's shock-specific artefact cascade
   (`extract_o2_table75` / paper Table 7.5 for `eps_q`, `gen_paper_irfs` for `eps_q_us`, …) is not
   engaged: nothing in `M_.Sigma_e` moves.
2. **The gate scripts do not read any forecast artefact.**
   `grep -ln forecast dynare/{check_*,repin_*,derive_*,extract_*,gen_*}.m` returns **nothing**. The
   battery is `gate_all_regimes.sh` → `check_bk_var` (REGIME=0) / `check_bk` (REGIME=2, REGIME=1),
   plus `check_gn_residuals` and `aux/check_tier3_sync.sh`; all read `au_pac.mod`, none reads
   `results_forecast_eval_mh.*`, `forecast_round.txt`, or `forecast_cfg.m`.
3. **The pin writers are disjoint from the forecast device.** `CURRENT_IRF_PINS.txt` is written by
   `repin_irf.m`, `derive_nominal_pins.m`, `derive_supply_pins.m`, `irf_uncertainty_bands.m`,
   `make_rdp_irf_figs.m`, `c17_uip_sweep.m`, `m6_verify.m`, `m6_final_verify.m`,
   `a_comfx_activate_measure.m` — **none of which is edited here, and none of which reads a forecast
   file**. `check_tier3_sync.sh` requires `au_pac.mod` clean in the working tree; that precondition is
   preserved because no step touches it.
4. **The gate numbers are `Σ_e`-free by construction and already measured invariant.** `T` and `R`
   come from `au_pac.dynamic_g1(..., M_.params, ...)` — `M_.Sigma_e` is not an argument; C §4.4
   measured `max|T − T(Σ_e×100)| = 0.000e+00`. The gate values **VAR 1.000000; HYBRID 1.087599 ≤
   1.088043 (0.000444 headroom); full-MCE 2.216785 ≤ 2.221267; GN 1.11e-16** cannot be reached by any
   edit in this design's file list. **Therefore: do not run the gate battery for this fix.** Running
   it would burn ~30 s per regime and three Dynare compiles for a guaranteed no-change, and every
   extra Dynare invocation is a chance to corrupt `dynare/au_pac/` for a sibling process.

**What this fix DOES dirty, and must report:** two tracked artefacts
(`dynare/results_forecast_eval_mh.csv`, `.txt`), two tracked `.tex` files (comment banners only),
sixteen tracked `.m` files, one untracked round output, plus new untracked scripts and the ρ-sweep
evidence file. **No pin, no `.mod`, no gate report.** STOP-9 is the mechanical check of that claim.

---

## 7. REGISTER ITEMS THIS FIX OPENS OR CLOSES (do not edit the register from this pass — list only)

1. **CLOSES register §1 owed human decision 1** *(ratify-or-reject the AC-B5 deviation)* — **only if
   A2 passes**, i.e. `min URATE > 0`. At ρ=0.90 the pre-registered value is **+3.13 pp**, so the
   deviation is *removed* rather than ratified, exactly as the register anticipated ("landing the
   `rho_af` fix below disposes of this by removing the deviation"). If ESC fires, the decision stays
   owed.
2. **CLOSES the "URATE fan overshoot accepted as-is" judgement call** (register §5.14 tail: 11.85 pp
   vs 6.10 pp at T+1, 16.64 vs 2.82 at T+8, "a judgment call, not a passed acceptance check") — the
   per-variable `c` plus STOP-7 replaces the judgement with a pass/fail band. But **note the new
   disclosure debt it creates**: with `c_u ≈ 3–6` the URATE fan *is* the OOS error band, not a
   model-implied density (Step 8g).
3. **NEW, owed: the RDP OOS surface is stale.** `tab_oos_quarterly.tex` (40 cells + two ρ statements +
   the 7/20 and 5/20 counts), `G_oos.tex` (ρ statement + the same counts), `tab_oos_annual.tex`,
   `AUSPAC_WORKING_PAPER.tex:11385`, `AUSPAC_WORKING_PAPER.md:6946`,
   `paper_sections/17-model-properties.md:479`, and `main.pdf` all describe ρ_af=0.50. Banners inserted
   (Step 6.5); regeneration + PDF rebuild owed. The `ρ_af=0` sensitivity rows are unaffected.
4. **NEW: `rho_af` was duplicated in twelve tracked scripts, two of them invisible to a `rho_af`
   grep** (`forecast_currentvintage.m:180`, `forecast_ragged.m:62` spell it `rho`). Fixed by
   `forecast_cfg.m`; recorded so the *class* of defect is on the register, since the same pattern will
   recur for `H`, `N` and the observable map.
5. **NEW: `read_oos_rmse` parsed but never asserted the artefact's `rho_af`.** A ρ=0.9 fan could be
   calibrated against a ρ=0.50 yardstick with no error. Guard added and falsification-tested
   (Acceptance 6a).
6. **NEW: `D26_oos_harness.m`, `forecast_backtest_divisions.m`, `forecast_backtest_industry.m` outputs
   are now stale** at ρ=0.50 relative to production. They are not paper-facing (`D26_oos_results.txt`
   is untracked and `.gitignore`d), but they should be re-run at the selected ρ before anyone cites
   them. Not in this fix's critical path.
7. **CARRIED, unchanged: the GDP-growth OOS row does not exist.** 4c suppresses the fan; the real fix
   is to add `ln_Q`-growth to `forecast_backtest_mh.m:76`'s `vars` list with the right differencing
   and display scale. That is a new measurement, not a config change, and is the single highest-value
   follow-on: it would restore the headline fan and give the external falsification an internal
   counterpart.
8. **CARRIED from C §6: belief-companion state volatility** (`b_i_gap` s.d. 8.11 %/q = 65.5× live
   `i_gap`; `b_u_gap` s.d. 13.06 pp = 12.3× live) and **`repin_irf.m:32,49`'s stale
   "`eps_lambdaN_LR` = 1 s.d." label** (the code fires 0.01 absolute at `:183`). Neither is touched
   here.

---

## 8. EVIDENCE CLASSES

**[stated]** — the twelve-site ρ inventory with line numbers and the two `rho`-spelled sites; that
`forecast_backtest_mh.m:73` is the CSV emitter; the `forecast_shock_scale.m:27–28` overwrite; that
`read_oos_rmse.m:43–49` asserts only `mode` and `nobs`; that `c_shock_diag4.m:51–58` implements the
i.i.d. accumulation; the step-index equivalence between `run_forecast.m:86` and
`forecast_backtest_mh.m:215`; the i.i.d. width/yardstick profile table in §0.5 (arithmetic on
`c_shock_diag4.txt` §B); `nbeat_full(0.5) = 7 of 20` and the 40-cell paper cascade with file:line;
that no `check_*`/`repin_*`/`derive_*`/`extract_*`/`gen_*` script reads a forecast artefact; that
`NAIRU_bar(T) = 4.1920` in both `forecast_round.txt:3,83` and `c_shock_diag4.m:68`; the algebra of
§1.1 (`sd(v_s)` = 1.000/1.345/1.731/2.071 at ρ=0.9) and §1.2 (`A_m` recursion); that a
per-(variable,horizon) `c` makes the published width identically `2·1.2816·RMSE_oos` (verified
arithmetically against C §3.5's URATE 6.10/12.64/2.82).

**[inferred]** — that the persistent form will move the Cash and URATE horizon profiles toward the OOS
profile enough to clear STOP-7 (the direction is certain, the magnitude is not measured — hence
STOP-7's suppression branch); that `c_u` will land in ≈3–6 (extrapolated from the i.i.d. ratios 0.16 /
0.14 / 0.74); that ρ* will land in [0.75, 1.00] given AR(1) 0.925–1.002 (this is precisely what
requirement C forbids assuming, hence the D1–D8 rule rather than an assertion); that the conditional
mode's *effect* rows are near-invariant to ρ_af.

**[assumed-absent]** — no GDP-growth OOS row anywhere in the repo; no live estimator for
`eps_10y = 0.0656`; no plausibility bound on any belief-companion state; no existing repo mechanism
for shared forecast-device config before `forecast_cfg.m` (the only precedent is `forecast_obsmap.m`,
which single-sources the *observable map* only).

**Nothing was run, nothing was edited, nothing was committed by this pass.** No MATLAB, no Dynare, no
git-mutating command. The tree is exactly as this pass found it.
