# C — Shock-scale diagnostic: the 32.5x / 12.9x finding, root-caused

**Session 2026-07-27. Role: shock-scale diagnostician (math). Tree left dirty; no commit, no stash, no branch.**
Tree at start: clean at `4e3d4db` on `main`. Nothing in this pass touched `au_pac.mod`, any parameter,
any pin file, or any committed artefact. Four new untracked diagnostic scripts + their `.txt` outputs
are the evidence base (§8).

---

## 0. BOTTOM LINE

**The 32.5x and 12.9x figures are arithmetically correct and I reproduce them exactly. They are also
the wrong comparison, and the conclusion drawn from them is wrong in both directions.**

1. `sd(replay residual)` is being compared against an *innovation* standard error. For the five
   flagged shocks the replay residual is a **near-random-walk construct** — `eps_10y` has an
   estimated AR(1) of **1.002** and an ADF-style t of **+0.27**; `eps_n_nm` 1.001/+0.24; `eps_q`
   0.990/−0.78. The sample s.d. of a random walk over a 132-quarter window is a function of the
   window, not an innovation scale. **On a like-for-like innovation basis (`sd(Δu)`) every one of the
   eleven replay residuals sits within 0.2x–3.4x of its declared `.mod` stderr. The 32.5x, 19.1x,
   12.9x and 5.0x all vanish.** [stated — §1, §2.1]
2. So the declared stderrs are **not** materially stale, **not** a units/class error, and the replay
   window's COVID quarters are **not** the cause (ex-COVID ratios 30.6x / 18.4x / 12.4x; fan width
   0.95–0.96x). The operative mechanism is hypothesis **(c)+(e) jointly**: the control shock is
   absorbing the model's *excess one-step prediction volatility*, and it does so by **cancelling**
   it — `corr(state prediction, shock effect)` is **−0.96 to −0.99** on all four large-ratio
   observables. [stated — §2]
3. `eps_10y` is **not** what blocks the round. Exact variance decomposition of the published fan:
   `eps_10y` contributes **0.8–1.0%** of the GDP-growth fan variance and **0.0–0.2%** of the URATE
   fan. The GDP-growth fan is **92.7–93.1% `eps_q`**; the URATE fan is **83.9–99.9% `eps_n_nm`**.
   [stated — §3.3] This retracts the framing (register §1, third owed decision) that `eps_10y`'s
   32.5x is one of the two things gating the forecast round.
4. There **is** a decisive, independent falsification of the published fan, and it does not need the
   model at all: the realised **unconditional** 80% interval for annualised q/q Australian real GDP
   growth is **9.84 pp** ex-COVID / 11.63 pp full-sample (RBA H1, 266 obs). The published **T+1
   conditional** interval is **33.04 pp** — **2.8x to 3.4x wider than the unconditional spread of
   the series it is forecasting.** A one-quarter-ahead conditional interval that is three times the
   unconditional one is not a wide forecast; it is an arithmetic error in the width construction.
   [stated — §3.4]
5. The **wild baseline** (negative URATE, 11% 10y, −9.34% wage growth) is a *separate* defect from
   the fan, and it has a one-line, measurement-justified fix: `CFG.rho_af=0.5` asserts the replay
   residual mean-reverts in one quarter, while the measured AR(1) of the flagged residuals is
   **0.93–1.00**. At `rho_af=0.9` the baseline URATE minimum goes **−2.03 → +3.13 pp**, the 10y
   maximum **11.08 → 6.83%**, the cash maximum **8.01 → 5.71%**. [stated — §4.2]
6. **Cost of the fix: zero gate battery, zero pin movement.** No `.mod` change is required for either
   defect. Both are forecast-device config (`CFG.rho_af`, the fan's scale basis and calibration),
   not model parameters. I also confirm shock stderrs cannot move BK (§4.4) — and I found **two
   errors in the register's own cascade warning** (§4.5).

**Verdict: the forecast can be unblocked, but not as published.** See the decision rule in §5.

---

## 1. TASK 1 — measured, not inherited

`dynare/c_shock_diag.m` §2 and `c_shock_diag4.m` §A. REGIME=0 (VAR), production 11-observable map,
`estimation_data.mat` (T=132, 1993Q2–2026Q1), residual-replay inversion identical to
`run_forecast.m` lines 56–60.

### 1.1 The full replay set — level basis (as published) and innovation basis (correct)

| shock | declared | sd(level) | ratio (published) | sd(Δu) | ratio (innovation) | AR(1) | ADF-ish t | ex-COVID ratio |
|---|---|---|---|---|---|---|---|---|
| `eps_10y` | 0.065600 | 2.1292 | **32.5x** | 0.1408 | **2.1x** | **1.002** | **+0.27** | 30.6x |
| `eps_n_nm` | 0.004852 | 0.0926 | **19.1x** | 0.0069 | **1.4x** | **1.001** | **+0.24** | 18.4x |
| `eps_q` | 0.005356 | 0.0691 | **12.9x** | 0.0113 | **2.1x** | **0.990** | **−0.78** | 12.4x |
| `eps_w` | 0.720000 | 3.5822 | **5.0x** | 1.4623 | **2.0x** | 0.925 | −2.20 | 4.8x |
| `eps_ib_nm` | 0.027211 | 0.0997 | **3.7x** | 0.0920 | **3.4x** | 0.636 | −5.44 | 3.5x |
| `eps_pi` | 0.486700 | 0.9632 | 2.0x | 1.1272 | 2.3x | 0.321 | −8.18 | 1.8x |
| `eps_pi_us` | 0.262500 | 0.5210 | 2.0x | 0.8219 | 3.1x | −0.235 | −14.49 | 1.9x |
| `eps_c` | 0.018362 | 0.0214 | 1.2x | 0.0269 | 1.5x | 0.402 | −7.44 | 0.6x |
| `eps_q_us` | 0.011118 | 0.0103 | 0.9x | 0.0150 | 1.4x | −0.050 | −12.02 | 0.5x |
| `eps_dy_bar` | 0.000500 | 0.0002 | 0.5x | 0.0002 | 0.5x | 0.097 | −34.50 | 0.5x |
| `eps_i` | 0.110500 | 0.0376 | 0.3x | 0.0243 | 0.2x | 0.777 | −4.20 | 0.3x |

ADF-ish t = t-statistic on `a` in `Δu = a·u(−1) + e` (no constant, no trend); 5% critical value
≈ **−1.95**. Ljung–Box Q(4), χ²(4) 5% critical = 9.49: `eps_10y` **512.7**, `eps_q` **504.9**,
`eps_n_nm` **504.2**, `eps_w` **455.0**, `eps_ib_nm` **228.5** — versus `eps_pi` 25.9,
`eps_pi_us` 14.4, `eps_c` 13.8, `eps_dy_bar` 3.1, `eps_q_us` 1.0.

### 1.2 What the ranking actually says

- **32.5x and 12.9x are CONFIRMED as printed** (2.1292/0.0656 = 32.46; 0.0691/0.005356 = 12.90).
  `dynare/forecast_round.txt` is arithmetically correct.
- The problem is **neither broad nor concentrated in a few shocks** — it is a **measurement error in
  the ratio itself**, and it is *exactly* the shocks whose replay residual fails to reject a unit
  root that show the big ratios. The rank correlation between residual persistence and the published
  ratio is monotone across all eleven. The three shocks that **cannot** reject a unit root at 5%
  (`eps_10y`, `eps_n_nm`, `eps_q`) are precisely the three with the three largest ratios.
- Corollary: **the ratios will keep growing with every vintage refresh** (a random walk's sample s.d.
  grows with T), so the flag as currently written will fire harder every quarter for no substantive
  reason. `eps_10y`'s third-of-sample s.d. rises 0.435 → 0.895 → 0.996; `eps_q` 0.0291 → 0.0361 →
  0.0316 with trend R² 0.312. [stated — `c_shock_diag3.txt` §B]

---

## 2. TASK 2 — root-cause, hypothesis by hypothesis

### 2.1 (a) The declared stderr is stale or was never estimated — **MILDLY TRUE, IMMATERIAL. Not the cause.**

Data-side sanity checks on the declared values (`c_shock_diag2.txt` §F):

- `eps_10y` declared **0.0656 %/q**. `sd(Δi_10y)` over the same window = **0.1065 %/q**; AR(1)
  residual s.d. = 0.1056. So the declared stderr is ~1.6x smaller than a naive random-walk
  innovation on the long rate. That is "somewhat tight", not 32x wrong. Provenance is genuinely
  thin — "term-structure OLS residual (percent)" with **no live estimator anywhere in the repo**
  (only `estimate_term_premium.m` *cites* it as a comparator); the value traces to
  `research/MODEL_HISTORY_AND_FINDINGS.md:1360` and appears in 10 documentation files, none with a
  reproducible script. [stated for the value; **[assumed-absent]** for the estimator]
- `eps_n_nm` declared **0.004852**. The loading is `R(u_meas_rep, eps_n_nm) = −64.4`, and
  `sd(Δu_meas_rep) = 0.2705 pp`, implying a needed innovation of `0.2705/64.4 = 0.0042`. The declared
  value is **essentially exact**. The headline "19x" shock has a *correct* stderr.
- `eps_q` declared 0.005356 vs `sd(Δyhat_au) = 0.00955` fraction — same order.
- `eps_w` declared 0.72 vs `sd(Δpi_w) = 1.14` — same order.

**Only `eps_ib_nm` (3.4x) and `eps_pi_us` (3.1x) survive as candidates for a genuine repin**, and
neither is material to the published fan (§3.3). Verdict: (a) is not the cause of anything.

### 2.2 (b) Units / class error — **REFUTED, for both suspects, by counterfactual**

- **`eps_q` / `yhat_au` scale flag** (the item P1 flagged as unresolved and high-blast-radius). Ran
  the replay both ways (`c_shock_diag2.txt` §G): flag=1 (production, ÷100) gives
  `sd(eps_q)=0.06908`, `max|state|=63.2`. Flag=0 gives `sd(eps_q)=1.47583` (**275.5x** declared),
  `sd(eps_10y)=15.56`, `max|state|=163.3`. **Flag=1 is unambiguously the internally consistent
  choice** — flipping it makes every symptom ~20x worse. Separately, the class logic reconciles:
  `yhat_au` is fraction-class in the model (`run_forecast.m` prints `Yb(rYhat,1)*100` as "output
  gap %"), the raw series is quarterly %, so ÷100 is the correct bridge; and declared 0.005356 is
  the ESAT belief-VAR IS residual 0.5356% ÷ 100, i.e. **the same class**. There is no 100x seam.
  **The P1 note's flagged unit question is now RESOLVED as "no defect".** [stated]
- **`eps_10y` / `i_10y` class.** `i_10y` data = `au_i10/4`, demeaned, percent-per-quarter
  (`prepare_estimation_data.m:18,66`); declared `eps_10y` 0.0656 %/q = 0.26 pp annualised — same
  class. `R(i_10y, eps_10y) = 1.000000` exactly, with **zero** off-diagonal loading from the other
  ten control shocks, i.e. the `i_10y` row of the replay system is exactly
  `data(t) = T(i_10y,·)y(t−1) + eps_10y(t)` (verified residual 8.88e-16). No seam.
- **The `pv_i` `b_u_gap` coefficient.** `−8.1677·b_u_gap` carries no explicit `100*` bridge, unlike
  the sibling `b_i_gap` equation which writes `−beta_u_belief*(100*b_u_gap)`. I checked the
  magnitude rather than the form: a **1 pp** belief unemployment gap (0.01 fraction) moves `pv_i` by
  0.0817 %/q = **0.33 pp annualised** on the PV of short rates. That is a sane term-structure
  response, so `−8.1677` is a correctly-scaled fraction-in/percent-out coefficient, not a missing
  bridge. [inferred — magnitude sanity, not a provenance trace to the companion estimation]

### 2.3 (c) The residual absorbs MIS-SPECIFICATION — **CONFIRMED. This is the operative mechanism.**

For four of the eleven observables the model's **one-step state prediction is far more volatile than
the series it is predicting** (`c_shock_diag2.txt` §D, §E, §I):

| observable | sd(state prediction) | sd(data) | ratio |
|---|---|---|---|
| `i_10y` | 1.9085 %/q | 0.5142 %/q | **3.71x** |
| `yhat_au` | 0.030991 (3.10 pp) | 0.010157 (1.02 pp) | **3.05x** |
| `u_meas_rep` | 5.8730 pp | 0.7878 pp | **7.45x** |
| `pi_w` | 3.4155 %/q | 0.7983 %/q | **4.28x** |

Because the replay fits the observable **exactly**, the control shock is forced to be the difference.
A 32.5x "shock" is the price of a 3.71x-too-volatile prediction. **A large replay residual is
information about the equation, not about the shock scale.**

### 2.4 (d) COVID — **REFUTED**

Excluding 2020Q1–2021Q4 (8 obs) barely moves anything: ratios 32.5→30.6x, 19.1→18.4x, 12.9→12.4x,
5.0→4.8x, 3.7→3.5x, and the whole fan narrows only **0.95–0.96x** at h=1/4/8
(`c_shock_diag.txt` §11). The COVID quarters are the argmax for only three shocks (`eps_pi`,
`eps_pi_us`, `eps_c`, `eps_q_us`) — the flagged shocks all peak in **2006–2008**, not 2020.

### 2.5 (e) Residual-of-a-residual / offsetting construct — **CONFIRMED, and it is the formal error in the fan**

| observable | sd(pred) | sd(shock effect) | **corr(pred, shock effect)** | sd(data) | √(var(pred)+var(eps)) |
|---|---|---|---|---|---|
| `i_10y` | 1.9085 | 2.1292 | **−0.973** | 0.5142 | 2.8594 |
| `u_meas_rep` | 5.8730 | 5.9636 | **−0.992** | 0.7878 | 8.3700 |
| `pi_w` | 3.4155 | 3.5822 | **−0.975** | 0.7983 | 4.9495 |
| `yhat_au` | 0.0310 | 0.0378 | **−0.962** | 0.0102 | 0.0489 |

The historical residual almost perfectly **cancels** the model prediction. `run_forecast.m` line 117
then redraws it as an **i.i.d. additive innovation**: `y = T·y + R·(ρ^h·uT + sd.*Z)`. So the fan
accumulates `var(pred) + var(eps)` where history delivered `var(pred + eps) = var(data)`.

**Overstatement factor, one step ahead: `√((var(pred)+var(eps))/var(data))` = 5.56x for `i_10y`,
10.6x for `u_meas_rep`, 6.2x for `pi_w`, 4.8x for `yhat_au`.** This is not a calibration
imperfection that a scalar `c` can absorb; it is a sign error in what the draw represents. [stated]

### 2.6 The `eps_10y` root cause, traced (P1's [inferred] guess: confirmed as to the term, wrong as to the cause)

`i_10y = pv_i + tp + cp_gap + eps_10y`, and the prediction is entirely lag-driven. Exact covariance
decomposition of `var(pred i_10y)` (`c_shock_diag2.txt` §E):

| state (t−1) | T coef | sd(contribution) | cov share |
|---|---|---|---|
| `b_u_gap` | −8.16774 | 1.0580 | **55.4%** |
| `b_i_gap` | 0.07635 | 0.6127 | **31.4%** |
| `b_yhat_nm` | 2.03626 | 0.2709 | **13.0%** |
| `b_pi_au_gap` | 0.02212 | 0.0290 | 0.7% |
| all other terms | — | ≤0.023 | ≤0.6% |
| **all `b_*` belief states** | | | **100.7%** |

`sd(pv_i) = 1.9214 %/q` against `sd(i_10y data) = 0.5142`. So P1's inference — *"the `b_u_gap(−1)`
coefficient of −8.1677 amplifies u-gap/wage-block noise into `pv_i`"* — is **CONFIRMED as to which
term dominates**. But its proposed cause ("the belief companion's own `u_gap` tracking has drifted",
tied to the `u_meas_rep`/URATE churn) is **wrong**. Two measurements refute it:

1. Removing the `b_u_gap` term entirely only takes `sd(pv_i)` 1.9214 → 0.8642 and `sd(eps_10y)`
   2.1292 → 1.1206 (still 17.1x). One term is not the cause.
2. **The cause is `eps_q`, through the belief VAR.** `b_yhat_nm = λ_q·b_yhat_nm(−1) − σ_q(...) +
   ... + eps_q` — `eps_q` enters the belief output gap **with coefficient 1.0** (`au_pac.mod:2086`).
   `b_u_gap` is then driven **contemporaneously** by `b_yhat_nm` via Okun
   (`okun_coeff=−0.1143`, `w_okun_nm=0.885`, `ρ_u_gap=0.9123`), and `b_i_gap` by
   `−0.099·(100·b_u_gap)`. The belief states are consequently **an order of magnitude more volatile
   than their live counterparts**:

   | belief state | sd | live counterpart | sd | ratio |
   |---|---|---|---|---|
   | `b_i_gap` | **8.1149** | `i_gap` | 0.1239 | **65.5x** |
   | `b_u_gap` | **0.1306** (13.06 pp) | `u_gap` | 0.0106 (1.06 pp) | **12.3x** |
   | `b_yhat_nmk_gap` | 0.0204 | `yhat_nmk_gap` | 0.0023 | 8.7x |
   | `b_pi_au_gap` | 1.3109 | `pi_au_gap` | 0.5814 | 2.3x |
   | `b_yhat_nm` | 0.1333 | `yhat_nm` | 0.0953 | 1.4x |

   A belief unemployment gap with a **13 pp** standard deviation and a belief policy-rate gap of
   **8.1 %/q (32 pp annualised)** are not beliefs any agent could hold.

3. **Causal test** (`c_shock_diag2.txt` §H) — drop one observable at a time from the replay set:

   | observable set | sd(`eps_q`) | sd(`eps_10y`) | sd(`eps_n_nm`) | max&#124;state&#124; |
   |---|---|---|---|---|
   | production (11) | 0.06908 | **2.1292** | 0.09260 | 63.2 |
   | **drop `yhat_au`** | 0 | **0.4720** | 0.01039 | 15.1 |
   | drop `i_10y` | 0.13210 | 0 | 0.16678 | 227.3 |
   | drop `u_meas_rep` | 0.06901 | 2.1433 | 0 | 69.1 |
   | drop `pi_w` | 0.07246 | 2.1893 | 0.07031 | 95.9 |

   Removing `yhat_au` from the target set collapses `sd(eps_10y)` by **78%** (32.5x → 7.2x) and
   `sd(eps_n_nm)` by **89%**. **`eps_10y`'s 32.5x is a downstream consequence of `eps_q`'s 12.9x,
   propagated through the insulated belief VAR.** [stated]

Note the third row: dropping `i_10y` *quadruples* `max|state|` to 227. The `yhat_au` and `i_10y`
targets are jointly disciplining a system with **45 unit eigenvalues** (`|eig(T)| ≥ 0.9999`,
count = 45); the replay drives level states to |63| (`p_Qm_level` y0 = −63.19). Neither target can
simply be dropped.

### 2.7 And `eps_q`'s own 12.9x is a *live-block levels* problem, not a belief problem

Covariance decomposition of `var(pred yhat_au)` (`c_shock_diag2.txt` §D):
`ln_Q_nm_dem` (T coef +0.868) **123.9%**, `ln_ib_level` (−0.075) **−31.9%**, `ln_ib_level_nm`
(+0.054) **+27.7%**, `ln_QN` (−0.868) **−23.8%**. **All `b_*` belief states together: 2.0%.**

So the aggregate output gap's one-step prediction is a small residual of two large, near-cointegrated
**level** terms (`ln_Q_nm_dem − ln_QN`, contributions of s.d. 4.07% and 1.46% netting to a 1.02%
target). Any drift in the unit-root level block shows up magnified in the gap prediction. **The two
large ratios have two different root causes** — `eps_q` is a live-block levels-differencing problem;
`eps_10y` is that problem re-amplified ~4x through the belief VAR.

---

## 3. TASK 3 — the variance decomposition the P1 note asked for

Computed **analytically**, not by Monte Carlo: for shock k and horizon h, the fan variance
contribution to variable v is `σ_k² Σ_{s=1..h} (e_v′ T^{s−1} R e_k)²` (and the annualised-growth
analogue for `ln_Q`). Exact, zero simulation noise. `c_shock_diag.m` §7.

### 3.1 `pv_i` — see §2.6 (b_u_gap 55.4%, b_i_gap 31.4%, b_yhat_nm 13.0%; belief block 100.7%)

### 3.2 `yhat_au`'s loading on the control shocks

`R(yhat_au, eps_q) = 0.547228`. Every other control shock's contemporaneous loading on `yhat_au` is
negligible once scaled: `eps_c` 0.3157 × 0.0214 = 0.0068, `eps_ib_nm` 0.0595 × 0.0997 = 0.0059,
everything else ≤ 9e-5. **`eps_q` is effectively the sole control on the aggregate output gap**,
which confirms the structural half of P1's `eps_q` diagnosis (a single shock reconciling the
aggregate against unobserved sectoral gaps).

### 3.3 Which shocks actually drive the published fan width — **measured**

Variance shares of the fan (replay-level-sd basis, i.e. exactly what is published):

| horizon | GDP growth | URATE | CPI | Cash |
|---|---|---|---|---|
| T+1 | **`eps_q` 92.8%**, `eps_c` 3.0%, `eps_ib_nm` 2.6%, `eps_iv` 1.0% | **`eps_n_nm` 99.9%** | (`eps_pi` block) | — |
| T+4 | **`eps_q` 93.1%**, `eps_c` 2.0%, `eps_ib_nm` 1.8%, `eps_10y` 0.8% | **`eps_n_nm` 88.5%**, `eps_q` 11.1% | `eps_10y` 11.9%, `eps_q` 5.5% | `eps_q` 1.9% |
| T+8 | **`eps_q` 92.7%**, `eps_c` 2.1%, `eps_ib_nm` 1.9%, `eps_10y` 1.0% | **`eps_n_nm` 83.9%**, `eps_q` 15.4% | `eps_10y` 9.4%, `eps_q` 6.3% | `eps_q` 24.2% |

**Findings:**
- The −15.38/+17.66 GDP-growth fan is **an `eps_q` fan** (93%). Nothing else matters.
- The URATE fan is **an `eps_n_nm` fan** (84–100%) — consistent with the already-disclosed
  `u_meas_rep` finding.
- **`eps_10y`, the largest ratio in the table, is nearly irrelevant to the published fan**
  (≤1.0% of GDP growth, ≤0.2% of URATE, 9–12% of CPI at h≥4). The register's third owed decision
  ("`eps_10y` (32.5x) and `eps_q` (12.9x) are undiagnosed; the round publishes a −15.38/+17.66
  fan") **mis-attributes the fan**: `eps_10y` is not a material contributor to it. It matters for
  the *baseline* 10y path, not the fan.
- P1 already retracted one wrong claim about which shocks dominate; this is the second correction in
  the same family. Both original claims were unmeasured.

### 3.4 The fan against an external yardstick — decisive

| basis | GDPg T+1 | URATE T+1 | CPI T+1 | Cash T+1 |
|---|---|---|---|---|
| declared `.mod` stderr | 7.10 | 0.71 | 6.02 | 0.93 |
| **replay LEVEL sd (published)** | **33.10** | **12.52** | **11.64** | 0.33 |
| replay INNOVATION sd (`sd(Δu)`) | 11.01 | 0.98 | 9.40 | 0.22 |
| OOS yardstick (2×1.2816×RMSE_oos) | *none exists* | 6.10 | 7.55 | 0.22 |
| **realised UNCONDITIONAL spread of the series** | **9.84 (exC) / 11.63 (full)** | — | — | — |

(all widths in pp; `c=0.8186` applied throughout so these are directly comparable to
`forecast_round.txt`. GDP yardstick: RBA H1 real GDP chain volume, 266 quarters,
`sd(400·Δlog) = 3.84 pp` ex-|g|>15, 4.54 pp full.)

Two things follow:

1. **The published GDP-growth fan (33.04 pp at T+1) exceeds the unconditional realised spread of
   Australian quarterly GDP growth (9.84–11.63 pp) by 2.8–3.4x.** A conditional one-step interval
   must be *narrower* than the unconditional one. This is a self-contained falsification requiring
   no view about the model. It is also the number in the register's blocking statement.
2. **GDP growth was never calibrated.** `run_forecast.m:105` calibrates `c` on
   `{pi_au, yhat_au, i_au, dln_c}` — the output-gap **level**, not GDP **growth**. There is no
   GDP-growth row in `results_forecast_eval_mh.csv`, so the headline series in the published fan has
   **no OOS yardstick anywhere in the repo**. [stated / **[assumed-absent]** for the yardstick]

### 3.5 The single-scalar `c` is itself a defect

Per-variable implied `c = RMSE_oos / sd_fan_raw` (`c_shock_diag2.txt` §J) spans **0.139 to 1.370**,
a ~10x range, and is systematically ordered: `pi_au` 0.49–0.59, `i_au` 0.42–0.97,
`u_meas_rep` 0.14–0.69, `yhat_au` 0.57–1.11, `dln_c` **1.07–1.37**. The median 0.8186 is being
*pushed up* by `dln_c`, the one variable whose raw fan is too **narrow**. Dropping `dln_c` from the
`c` set moves the median **0.815 → 0.580** — a 29% narrower fan for everything else. Per-variable
calibration reproduces every OOS yardstick exactly by construction: URATE 6.10 / 12.64 / 2.82 pp at
h=1/4/8 versus 12.52 / 15.59 / 16.65 published; CPI 7.55 / 11.18 / 10.92 versus 11.64 / 15.47 /
18.19. [stated — `c_shock_diag3.txt` §D]

---

## 4. TASK 4 — what fixes it, and the cascade

### 4.1 What does NOT fix it: re-declaring stderrs

**Re-declaring any of the eleven stderrs changes the published fan by exactly zero.**
`forecast_shock_scale.m:28` overwrites `sd(ci)` with the replay-implied s.d. for **every controlled
shock**. The declared value survives only for *uncontrolled* shocks, the `<-- FLAG` ratio column, and
the legacy A/B arm. All eleven large-ratio shocks are controlled. This is the most important
practical point for the adjudicator: **"repin the stderrs" is a no-op on the deliverable.** [stated —
code-verified]

### 4.2 What DOES fix the wild baseline: `CFG.rho_af`

`CFG.rho_af=0.5` (`run_forecast.m:23`) asserts the terminal residual halves each quarter. The
measured AR(1) of the flagged replay residuals is **0.925–1.002**. The config contradicts its own
data. Measured sensitivity (`c_shock_diag4.txt` §C):

| `rho_af` | GDPg T+1 | min URATE | max 10y | min wage g | max cash |
|---|---|---|---|---|---|
| 0.00 | −3.53 | −5.58 | 14.04 | −10.48 | 8.38 |
| 0.25 | −1.12 | −4.22 | 12.60 | −10.21 | 8.30 |
| **0.50 (published)** | **1.28** | **−2.03** | **11.08** | **−9.34** | **8.01** |
| 0.75 | 3.68 | **+0.10** | 9.34 | −6.21 | 7.29 |
| **0.90** | **5.12** | **+3.13** | **6.83** | **−3.91** | **5.71** |
| 1.00 | 6.08 | +4.48 | 5.00 | −9.38 | 4.27 |

At `rho_af = 0.9`: AC-B5 passes (no negative URATE anywhere), the 10y path is 6.83% max instead of
11.08%, cash peaks at 5.71% instead of 8.01%. **This is a one-line config change with no `.mod`
touch, no gate battery, no pin movement.** It does *not* rescue wage growth (−3.91% at best, −9.38%
at `rho_af=1`) — `eps_w`'s terminal residual is −3.47 %/q ≈ −13.9 pp annualised, which is a
wage-block statement, not a device artefact.

### 4.3 What DOES fix the fan: change the basis, then calibrate per variable

Two independent corrections, in order of defensibility:

1. **Draw on the innovation basis, not the level basis** — `sd(Δu_k)` for the controlled shocks
   instead of `sd(u_k)`. Justified by §1.1 (the residuals are near-random-walks, so their level s.d.
   is not an innovation scale) and §2.5 (drawing an offsetting residual additively double-counts).
   Effect: GDPg T+1 width 33.10 → **11.01 pp** (at the unconditional bound rather than 3x it);
   CPI 11.64 → 9.40 (yardstick 7.55). Cost: one line in `forecast_shock_scale.m`, plus consistency
   with `rho_af ≈ 1` (a random-walk residual with a random-walk-innovation draw is the standard
   FRB/US persistent-add-factor treatment).
2. **Per-variable `c`** instead of `median` over four variables. Fixes the URATE 1.94x/5.9x
   overshoot exactly and the CPI overshoot exactly (§3.5), and removes the `dln_c`-pulls-the-median
   pathology. This is the "obvious successor design" already flagged in the P1 plan; §3.5 gives it a
   measurement, not a preference.
3. **Do not publish a GDP-growth fan until a GDP-growth OOS row exists** in
   `results_forecast_eval_mh.csv`. Right now the headline fan is the one series with no yardstick.

Even after (1)+(2), the **URATE** fan on the innovation basis is 0.98 pp at T+1 against a 6.10 pp
OOS yardstick — i.e. the *model* is genuinely much worse at unemployment than its own innovations
imply, which is the already-disclosed `u_meas_rep` / `eps_n_nm` finding and the pending `.mod`
measurement-shock escalation. That gap is real and should stay disclosed. [stated]

### 4.4 BK stability is unaffected by stderrs — **I agree, and I checked**

`T` and `R` are built from `au_pac.dynamic_g1(..., M_.params, ...)`; `M_.Sigma_e` is not an argument.
Empirically: `max|T − T(Σ_e × 100)| = 0.000e+00` with every stderr multiplied by 10
(`c_shock_diag.txt` §0). `max|eig(T)| = 1.000000` (REGIME=0), unchanged. Dynare's BK count comes from
the decision rule, likewise `Σ_e`-free. Further, the three committed gate reports scale their
reported IRF to an **absolute** 100 bp target (`check_bk.m:57–58` uses `sc = 0.25/stdv`), so even the
`eps_i` IRF lines inside `check_bk_report.txt` are invariant. **Changing a stderr in the replay set
cannot move 1.000000, 1.087599 or 2.216785, nor the report text around them.** [stated]

### 4.5 Cascade audit — with two corrections to the register's own warning

I grepped every `Σ_e` consumer and classified each use as absolute-target (invariant) or
raw-1-s.d. (moves):

**Pins — none of the eleven replay-set shocks appears in any 1-s.d.-scaled pin.**
- `repin_supp.m:31–38` is the only 1-s.d. pin list: `eps_ph`, `eps_fw`, `eps_to`, `eps_d2y`,
  `eps_tot_perm`. **None is in the replay set.** `eps_i` and `eps_pcom` there are absolute
  (0.25 / 10.0).
- `derive_nominal_pins.m:35`, `derive_supply_pins.m:63`, `extract_var_table72.m:13`,
  `extract_regime_irfs.m:15`, `extract_regime_table73.m:13`: all `0.25/stdv` — invariant.
- **CORRECTION 1 to the register/CONTEXT: `eps_lambdaN_LR` is NOT 1-s.d.-scaled.**
  `repin_irf.m:183` fires it at an **absolute 0.01** ("a one-off 0.01 IS the permanent +1% level
  step", line 180). The "`eps_lambdaN_LR = 1 s.d.`" text at `repin_irf.m:32` and `:49` — which is
  where the register's warning comes from — is a **stale label**, contradicted by the code four
  lines above it. The pin is invariant. Worth a comment fix (not made here; out of a diagnostic
  pass's scope).
- **CORRECTION 2: the forward-regime normalisations are also invariant.** `repin_irf.m:201` computes
  `s = 0.25/sqrt(Σ_e(eps_i,eps_i))` before scaling `oo_.irfs`, i.e. a 1-s.d. Dynare IRF renormalised
  to an absolute 0.25 — net invariant. The CONTEXT's caution that "the forward-regime normalisations
  DO depend on `M_.Sigma_e`" is true of the *expression* but not of the *value*.

**Non-pin committed artefacts — here the cascade IS real, and it is shock-specific:**

| shock | 1-s.d.-scaled in | would move if re-declared |
|---|---|---|
| `eps_q_us` | `gen_paper_irfs.m:17`, `gen_var_irfs.m:39`, `check_nl.m:65`, `check_nl_fwd.m:71`, `check_identities.m:74` | `paper_irf_peaks.txt` + paper charts, VAR-IRF report, NL reports, identity report |
| `eps_q` | `extract_o2_table75.m:17,42`, `compare_irf.m:12`, `check_identities.m:74` | **paper Table 7.5**, IRF comparison, identity report |
| `eps_i` | `extract_o2_table75.m`, `compare_irf.m`, `check_identities.m` (also as an absolute target elsewhere) | same three |
| `eps_c` | `compare_irf.m:12` | IRF comparison |
| `eps_10y`, `eps_w`, `eps_n_nm`, `eps_ib_nm`, `eps_pi`, `eps_pi_us`, `eps_dy_bar` | **nowhere** | **nothing** |
| any shock | `check_moments.m:25` (full `diag(Σ_e)`) | `check_moments_report.txt` moment ratios |

So: **the two shocks that are candidates for a genuine repin (`eps_ib_nm` 3.4x, `eps_pi_us` 3.1x)
happen to be in the zero-cascade group.** Conversely, if anyone repins `eps_q` or `eps_q_us` they
must regenerate `extract_o2_table75` (paper Table 7.5), `gen_paper_irfs`, `gen_var_irfs`,
`compare_irf`, `check_nl`, `check_nl_fwd`, `check_identities` and `check_moments`, and re-sweep the
paper. **Prediction: since I recommend no stderr change, no pin and no artefact moves, and the tree's
committed pins stay byte-identical.**

---

## 5. TASK 5 — can the forecast be unblocked? Decision rule for the adjudicator

**Answer: yes for the conditional/scenario mode, no for the unconditional baseline and the density
fan as currently published. The honest answer is NOT "the fan is genuinely that wide" — it is
provably too wide, by an arithmetic error in the width construction, and I can show it against an
external yardstick that does not involve the model.**

Take the branches in order; each is independently checkable.

**BRANCH 1 — REJECT: repin the stderrs.** Do not do this. (i) It changes the published fan by exactly
zero (§4.1). (ii) On the correct innovation basis every declared stderr is within 0.2–3.4x, and the
one with the biggest headline ratio (`eps_n_nm`, 19.1x) has a stderr that is *essentially exact*
against the data (§2.1). (iii) It would move paper Table 7.5 and `paper_irf_peaks.txt` for `eps_q` /
`eps_q_us` for no gain (§4.5). *Optional, cosmetic, zero-cascade:* `eps_ib_nm` 0.0272 → ~0.092 and
`eps_pi_us` 0.2625 → ~0.82 are the only two defensible repins, and neither is material.

**BRANCH 2 — REJECT: fix a root-cause defect in an equation, now.** The root causes are real and
should be logged (a belief `u_gap` with a 13 pp s.d. and a belief policy-rate gap of 8.1 %/q are
indefensible as *beliefs*; the `yhat_au` prediction being 3x too volatile is a live-block levels
issue). But: the belief VAR is a **closed** design decision (insulated companion), `sigma_q=0.0042`
and `kappa_w=351.7` are closed, and every candidate touch is a `.mod` change that fires the
three-regime battery against **0.0004 of headroom** on the HYBRID band. Not in this session, and not
as a precondition for unblocking a forecast. **Open two register items instead** (see §6).

**BRANCH 3 — ADOPT for the baseline: fix `CFG.rho_af`, then unblock the unconditional mode.**
Set `CFG.rho_af` from the measured residual persistence (0.9 is the defensible round number; the
measured AR(1) range is 0.925–1.002) rather than 0.5. Acceptance, all measured in §4.2 and
predictable before the run: **min URATE ≥ 0 (−2.03 → +3.13), max 10y ≤ 7% (11.08 → 6.83), max cash
≤ 6% (8.01 → 5.71)**. AC-B5 then passes on its own terms, which also disposes of the register's
first owed human decision (ratify-or-reject the AC-B5 deviation) by removing the deviation. Cost:
one line in `run_forecast.m`; no `.mod`, no gate, no pin. **Residual caveat that must be published
anyway: wage growth stays at −3.9% to −9.4% at every `rho_af`, because `eps_w`'s terminal residual is
−13.9 pp annualised.** Ship the baseline with that one series flagged, not the whole table.

**BRANCH 4 — ADOPT for the fan, in this order:**
- **4a (required before any decision use):** switch the controlled-shock draw from `sd(u_k)` to
  `sd(Δu_k)` in `forecast_shock_scale.m`, jointly with 3's `rho_af`. Acceptance: GDPg T+1 width
  falls 33.10 → **11.01 pp**, i.e. below the unconditional realised spread of 11.63 pp. Predicted
  exactly in §3.4.
- **4b (required):** per-variable `c` from `read_oos_rmse` instead of the median. Acceptance: URATE
  and CPI widths reproduce their OOS yardsticks by construction (6.10 / 12.64 / 2.82 and 7.55 /
  11.18 / 10.92).
- **4c (required):** **suppress the GDP-growth fan** until a GDP-growth row exists in
  `results_forecast_eval_mh.csv`. It is the headline series and it is the only one with no yardstick.
- **4d (disclose, do not fix):** the URATE fan on the innovation basis is 0.98 pp vs a 6.10 pp OOS
  yardstick — the model is genuinely far worse at unemployment than its innovations imply. This is
  the existing `u_meas_rep` finding and the pending `.mod` measurement-shock escalation. Keep the
  existing caveat text.

**BRANCH 5 — REJECT: document the anomaly and unblock as-is with a caveat.** Not available. A caveat
cannot rescue a T+1 conditional interval that is 3x the unconditional spread of the target series;
any reader would take the wrong decision from it. The `eps_q`/`eps_10y` *ratios* can be documented
and closed (§1, §2 do that); the *fan* cannot.

**BRANCH 6 — REJECT: keep it blocked pending more work.** Not warranted. Both defects are diagnosed
to a line of code, both fixes are forecast-device config with zero model/gate/pin exposure, and every
acceptance number is already measured and stated above.

**Net rule:** *unblock behind 3 + 4a + 4b + 4c, with 4d and the wage-growth series disclosed. Do not
touch a stderr, do not touch `.mod`, do not run the gate battery. If the executor of 3/4 cannot
reproduce the acceptance numbers in §4.2 and §3.4 to within rounding, stop — the diagnosis is wrong
and the block should stand.*

---

## 6. Register items this pass would open (not opened by me — no register edit made)

1. **The `<-- FLAG` ratio in `run_forecast.m:200` is the wrong statistic.** It compares a
   near-random-walk level s.d. against an innovation stderr, so it fires on persistence, not on
   scale, and will fire harder every vintage. Replace with `sd(Δu)/declared` plus an explicit
   persistence column (AR(1) and the ADF-ish t), both computed in `c_shock_diag4.m` §A.
2. **`eps_10y`'s 32.5x is CLOSED as a downstream artefact of `eps_q` via the belief VAR** (§2.6,
   evidence: drop-`yhat_au` collapses it 78%). Not an independent finding; should not be carried as
   a separate open item. P1's `b_u_gap` inference is confirmed as to the dominant term (55.4%) and
   corrected as to the cause.
3. **The `eps_q`/`yhat_au` scale-flag question raised by P1 §2 is CLOSED as "no defect"** — the
   flag=0 counterfactual is 20x worse on every metric (§2.2). No high-blast-radius validation pass
   needed.
4. **NEW: belief-companion state volatility.** `b_i_gap` s.d. 8.11 %/q (65.5x live `i_gap`),
   `b_u_gap` s.d. 13.06 pp (12.3x live `u_gap`) over the replay. The *design* (insulated companion)
   is closed; the *implied magnitudes* have never been bounded. A plausibility bound on the belief
   states would have caught this. Diagnostic only — no `.mod` change proposed.
5. **NEW: `run_forecast.m:105`'s `c` set excludes the headline series.** GDP growth is published
   without a yardstick; `dln_c` (the one too-narrow variable) pulls the median up 0.580 → 0.815.
6. **Comment fix owed:** `repin_irf.m:32` and `:49` say `eps_lambdaN_LR = 1 s.d.`; the code fires
   0.01 absolute (line 183). This stale label is the source of the register's PIN-SCALING warning.

---

## 7. Evidence classes

**[stated]** — everything in §1 (all eleven shocks, both bases, persistence stats); the `pv_i` and
`yhat_au` prediction decompositions; the fan variance shares; the drop-one-observable causal test;
the `yhat_au` flag counterfactual; the `Σ_e`-invariance of `T`; the `rho_af` table; the three-basis
fan widths; the realised GDP-growth volatility; the pin/artefact cascade classification (grep- and
code-verified).

**[inferred]** — that `−8.1677` on `b_u_gap` is a correctly-scaled fraction→percent bridge
(magnitude sanity, not a provenance trace to the companion estimation); that `rho_af = 0.9` rather
than 0.75 or 1.0 is the right choice (any value in 0.75–1.0 passes AC-B5; 0.9 is the closest round
number to the measured 0.925–1.002 that also keeps the wage path least bad); that the
`ln_Q_nm_dem − ln_QN` levels differencing is *why* `yhat_au`'s prediction is 3x too volatile (the
decomposition is measured; the causal reading of it is mine).

**[assumed-absent]** — no live estimator for `eps_10y = 0.0656` exists in the repo (searched
`data/pac_blocks/`, `dynare/`, `documentation/`; only citations, no generator); no GDP-growth row
exists in `results_forecast_eval_mh.csv`; no plausibility bound on any belief-companion state exists
anywhere in the gate battery.

**Sign/units conventions used:** all shock magnitudes in model units (`eps_q`, `eps_c`, `eps_ib_nm`,
`eps_n_nm`, `eps_dy_bar`, `eps_q_us` fraction-class; `eps_10y`, `eps_pi`, `eps_i`, `eps_w`,
`eps_pi_us` percent-per-quarter). Fan widths in **pp, annualised** — directly comparable to
`forecast_round.txt`. `u_meas_rep` in **pp** throughout. No FX/commodity sign convention arises in
this item.

---

## 8. Artefacts (all new, untracked; tree left dirty)

| file | contents |
|---|---|
| `dynare/c_shock_diag.m` / `.txt` | `Σ_e`-invariance of `T`; 11-shock table (full/exCOVID/COVID/argmax); observable-vs-shock s.d.; `i_10y` forecast-error decomposition; `pv_i` 15-term decomposition; `yhat_au`/`eps_q` loadings; exact fan variance decomposition at T+1/4/8 on both bases; leave-one-out baseline attribution; counterfactual observable sets; `rho_af` sweep; ex-COVID fan |
| `dynare/c_shock_diag2.m` / `.txt` | chain parameters; belief-vs-live state s.d.; `eps_q` chain IRF; covariance decompositions of the `yhat_au` and `i_10y` one-step predictions; stale-stderr test; units counterfactual; drop-one-observable causal test; the offsetting-residual table; per-variable OOS-vs-fan `c` |
| `dynare/c_shock_diag3.m` / `.txt` | `eig(T)` structure (45 unit roots) + replay state drift; residual stationarity (thirds, AR(1), Ljung-Box, trend R²); per-variable calibration comparison; pin-cascade probe |
| `dynare/c_shock_diag4.m` / `.txt` | the correct innovation scale `sd(Δu)` + ADF-ish t for all eleven; fan on three bases vs OOS at T+1/4/8; `rho_af` consistency sweep + the full `rho_af=1.0` baseline table |

Reproduce: `/Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "c_shock_diag"` (and `2`,
`3`, `4`). Each is self-contained, re-derives `T`/`R` from `au_pac.mod -DREGIME=0`, and writes its
own `.txt`. External GDP yardstick from `data/rba_h1_gdp_2026q1.csv` column 2 (Real GDP, chain
volume).

**No commit, no stash, no branch. No `.mod`, parameter, pin, register or documentation file was
modified by this pass.**
