# SESSION REPORT — 2026-07-27 (calendar 2026-07-26), final-verifier pass

**Repo** `/Users/davidstephan/Documents/AUSPAC` · **HEAD** `4e3d4db` (main, pushed) ·
**Role** final verifier over three analyst passes (A = COMFX/§4.3, B = M7/FEER, C = shock scales
/forecast fan) plus the S0 landing note and the gate-runner pass.
**Tree left DIRTY, no commit / no stash / no push / no branch** — see §5 for the exact state.
**`dynare/au_pac.mod` is bit-identical to `HEAD` (`git diff --stat` empty).** Every model-side claim
below is therefore a claim about the *committed* model, not about a work-in-progress tree.

**Sign convention.** Unless a line says otherwise this report uses **MODEL sign**: `s_gap` UP =
DEPRECIATION (`au_pac.mod:1436`), the commodity term enters with a minus (`:1404`), so a commodity
boom drives `s_gap` **negative**. Appreciation-positive numbers (the convention used by the A/B/M6
deliverables) are `−1×` these and are labelled **[apprec+]** wherever they appear.

---

## 0. Bottom line

1. **Nothing IRF-moving landed. Confirmed first-hand, not taken on report.** `au_pac.mod` at HEAD;
   the only tracked-file diffs in the tree are 3 cosmetic vintage-stamp lines in
   `dynare/CURRENT_IRF_PINS.txt` and a 1-byte timestamp change in `documentation/rdp/main.pdf`
   (this pass's rebuild). **[stated]**
2. **All eight gates re-run by me, serially, all PASS at exactly their committed values** — VAR
   `1.000000`, HYBRID `1.087599` ≤ `1.088043`, full-MCE `2.216785` ≤ `2.221267`, GN identity
   max dev `1.11e-16`, plus the four earlier-run gates unchanged (§1.10). **[stated]**
3. **The commodity impact elasticity re-measured from scratch in all three regimes reproduces the
   committed pins to < 3e-7, by two independent routes in REGIME=0 (agreement 8.9e-16), and the pin
   file's sign guard reads `SIGN OK` in all three regimes.** **[stated]**
4. **No closed item moved.** All ten greps at value, and the stronger statement holds: the `.mod`
   is at HEAD, so no closed item *could* have moved (§1.3). **[stated]**
5. **THE FORECAST QUESTION: still BLOCKED for the unconditional baseline and the density fan;
   CLEARED for the conditional/scenario mode.** C's diagnosis is right and I reproduced its
   decisive external falsification from raw data — but **none of the fixes that would unblock it
   landed** (`CFG.rho_af` is still `0.5` at `run_forecast.m:23`; the draw basis and the `c` set are
   untouched). Full answer, with the verbatim caveats, in **§2**. **[stated]**
6. **COMFX stays OFF and I independently confirmed the criterion that kills it.** At the honestly
   estimated `beta_s_news` the committed commodity→CPI impact pin flips sign in REGIME=0
   (`pi_au` Q1 `+0.1116 → −0.1082 %/q` at `beta_s_news = 0.2163`) — A's K6 finding, re-derived by
   me on the exact backward state space (§1.6). **[stated]**
7. **Four owed items I am escalating rather than fixing** — the unlanded S1 comment retractions
   (`au_pac.mod:1438/:1440/:3094` publish a demonstrably false "REPORTING-ONLY → zero IRF" claim,
   and `:3085` a stale 91.5%), the RDP's retracted `+0.0624` comparator at
   `S11_properties.tex:551`, the untracked `results_comfx_news.txt`, and the stale `1 s.d.`
   convention label that propagates into the published pin file. §6 says why I did not self-approve
   any of them.

---

## 1. Independent spot-checks

### 1.1 Commodity→FX impact elasticity, re-measured from scratch (all three regimes)

Deliberately **not** a re-run of `repin_irf.m`: I wrote `dynare/v_final_verify_pcom.m` so that an
arithmetic error inside `repin_irf`'s own scaling would surface as a disagreement instead of being
reproduced. Two routes per regime where available: **(A)** `oo_.irfs` × `10/σ_pcom`; **(B)**
REGIME=0 only, the exact backward state space `T = −(J0\J−1)`, `R = −(J0\Jexo)` from
`au_pac.dynamic_g1` at `oo_.dr.ys`, fired at an **absolute** 10 — route (B) touches `M_.Sigma_e`
nowhere at all. Artefact: `dynare/v_final_verify_pcom.txt`.

| regime | route | Q1 elasticity (pp/pp, model sign) | committed pin | delta |
|---|---|---|---|---|
| REGIME=0 (VAR) | (A) `oo_.irfs` | **−0.018837** | −0.018837 | +1.0e-07 |
| REGIME=0 (VAR) | (B) exact `T,R` | **−0.018837** | −0.018837 | — |
| REGIME=1 (full-MCE) | (A) | **−0.018437** | −0.018437 | −3.0e-07 |
| REGIME=2 (HYBRID) | (A) | **−0.019518** | −0.019518 | +4.1e-08 |

- **Cross-route agreement in REGIME=0: `|A − B| = 8.9e-16`.** The `Σ_e`-free route and the
  `Σ_e`-scaled route give the same number, which is a direct check both of `repin_irf`'s scaling
  arithmetic and of the claim that this pin is invariant to `eps_pcom`'s declared stderr
  (`6.4933`, confirmed at `au_pac.mod:4472`). **[stated]**
- Residual deltas are print-rounding of the committed 6-dp values, not drift. **[inferred]**
- The whole early profile reproduces, not just impact: R0 Q1/Q2/Q4 `−0.1884 / −0.5810 / −1.6935 pp`;
  R2 `−0.1952 / −0.4124 / −0.6807`; R1 `−0.1844 / −0.3838 / −0.7156` — every one exact against
  `CURRENT_IRF_PINS.txt` lines 29, 92, 102. **[stated]**
- Q13 totals per 10 % shock: **R0 −4.2112 pp, R2 −0.9258 pp, R1 −0.8667 pp** — exactly B's §1.2/§1.3
  "actual" column in all three regimes. R0/R2 = **4.55**, within 2.5 % of `1/(1−ρ_s) = 4.44`, which
  independently corroborates B's Task-3 root cause (the `ρ_s` level amplifier) without using B's
  scripts. **[stated]**

### 1.2 Sign guard

All three guard lines in `dynare/CURRENT_IRF_PINS.txt` (lines 30, 93, 103) read
**`[SIGN OK: s_gap<0 = AUD appreciates on impact]`**. No `WRONG SIGN` reading anywhere in the file.
My own measurement reproduces the guard's verdict in all three regimes. **[stated]**

### 1.3 Closed items — none moved

Greps at the values the brief specifies, all confirmed in place:

| item | line | value |
|---|---|---|
| `beta_s_tot` | `au_pac.mod:1406` | `0.0003` |
| `kappa_nfa` | `:4372` | `0.00` |
| `kappa_w` | `:1235` | `351.7` |
| `sigma_q` | `:1134` | `0.0042` |
| `alpha_c_r` | `:1358` | `0` |
| `lambda_hyst` | `:1755` | `0` |
| `b_fill_n` | `:1307` | `0.00` |
| `lambda_rw_lvl` | `:1339` | `0.055` |
| `a_to_stamp` | `:4329` | `1.50` |
| `theta_cost` | `:1604` | `0` |

**Stronger and decisive:** `git diff --stat HEAD -- dynare/au_pac.mod` is **empty**, so no parameter,
equation, shock declaration or gate flag in the model file changed this session. The grep table is a
consistency check on the committed values, not on a mutated tree. **[stated]**

### 1.4 COMFX — neither activated nor removed; state verified

The ruling was **stay-off-estimated**, so both branches of the brief's instruction are inapplicable;
what I verified instead is that the block is in exactly the state that ruling implies.

- `@#ifndef COMFX / @#define COMFX = 0` at `au_pac.mod:99–100` — **default 0**. **[stated]**
- Every COMFX object is inside `@#if COMFX == 1`: the `rp_com` variable declaration (`:351`), the
  `beta_s_news`/`rho_rp_com` parameter declarations (`:1446`), the `rp_com` law of motion (`:3070`),
  both `s_gap` entry forms (`:3077` quasi-differenced for `PVMODE_iuip==0`, `:3083` degenerate for
  `PVMODE_iuip==1`), and the steady-state assignment (`:3844`). **No orphan** parameter, variable,
  state, gate flag or dangling comment outside the guard. **[stated]**
- Values still at their committed spec-reproduction settings: `beta_s_news = 0.0395` (`:1484`),
  `rho_rp_com = 0.35` (`:1485`). **S3 (the ruled-in inert relabel to `0.1829` + the UNIDENTIFIED
  relabel of `rho_rp_com` with its mandatory `[0.35, 0.90]` band) did NOT land** — owed, §6.
  **[stated]**
- **The RDP never mentions COMFX** (zero hits for `COMFX`, `beta_s_news`, `rho_rp_com`, `rp_com`
  across `documentation/rdp/`), which is correct for a default-off, unshipped block. **[stated]**
- **But the RDP does publish the number A retracts.** `S11_properties.tex:551` states
  `beta_s_tot` is held at `0.0003` "rather than at its significant data point (`+0.0624`,
  `t = 3.10`, `N = 175`)". Under A's ruling the impact comparator is **0.22–0.27 [apprec+]** and
  `0.0624` is retracted, which also moves the published undershoot from ~3.3× to ~12×. **Not
  edited by me** — see §6 item (2) for why. **[stated]**

### 1.5 Shock stderrs, and the pin-scaling audit

- **No declared stderr changed** — the `.mod` is at HEAD (§1.3), so the "which pins were predicted
  to move" question does not arise this cycle. **[stated]**
- I nevertheless ran the audit the brief's PIN-SCALING HAZARD asks for, and it **confirms C's
  correction and falsifies the register's own warning**: `repin_irf.m:183` fires
  `eps_lambdaN_LR` at an **absolute `0.01`**, while its declared stderr is **`0.001`**
  (`au_pac.mod:4470`) — i.e. the "+1 % permanent TFP" pins are fired at **10 s.d.**, not 1 s.d.,
  and are therefore **invariant** to that stderr. The forward-regime normalisation
  (`repin_irf.m:201`, `s = 0.25/σ_eps_i`) targets an absolute 0.25/q and is likewise invariant.
  **Conclusion: no pin in `CURRENT_IRF_PINS.txt` depends on any declared stderr.** **[stated]**
- **Consequence C did not name:** the stale `eps_lambdaN_LR = 1 s.d.` label is not only a comment
  (`repin_irf.m:32`) — it is also a `pp()` call at `:49` that **prints into the published pin file's
  header**. So the convention block of `CURRENT_IRF_PINS.txt` currently mis-describes a published
  number by a factor of 10. The body line is self-documenting and correct ("`eps_lambdaN_LR` one-off
  0.01, random-walk level"), so no pin *value* is wrong. This is **not** the trivial comment fix C
  filed it as: correcting `:49` re-writes pin-file text and must be done inside a repin cycle. Owed,
  §6. **[stated]**

### 1.6 The criterion that kills COMFX, re-derived by me (K6)

This is the substantive basis for "stay-off", so I did not take it on report.
`dynare/v_final_verify_k6.m` builds **once** with `-DREGIME=0 -DCOMFX=1`, then sweeps
`beta_s_news` by overwriting `M_.params` and **rebuilding the exact `T,R`** each time (the same
device `repin_irf.m` uses for its `rho_hstar` permanent-step override), so the only thing changing
across rows is the coefficient. `rho_rp_com` held at `0.35`. Artefact:
`dynare/v_final_verify_k6.txt`.

| `beta_s_news` | `s_gap` Q1 elasticity (model sign) | `pi_au` Q1 (%/q) | `piQ` Q1 (%/q) | K6 |
|---|---|---|---|---|
| 0.0000 | **−0.018837** | **+0.1116** | +1.4091 | silent |
| 0.0395 (committed) | **−0.062352** | +0.0715 | +1.3497 | silent |
| 0.1829 (A's primary) | −0.220328 | **−0.0743** | +1.1341 | **FIRES** |
| 0.2163 (A's corroborating) | −0.257123 | **−0.1082** | +1.0839 | **FIRES** |
| 0.2206 (A's tightest) | −0.261860 | −0.1126 | +1.0774 | **FIRES** |

Four things fall out, all first-hand:

1. **Internal validity of the harness.** At `beta_s_news = 0` with `COMFX=1` the elasticity is
   `−0.018837` — *exactly* the committed COMFX=0 pin. The COMFX block is inert at a zero
   coefficient, so the sweep is measuring the coefficient and nothing else. **[stated]**
2. **The register's COMFX-on figure reproduces exactly.** `0.0395 → −0.062352`, matching the
   register's `R0 +0.062352 [apprec+]` to 6 dp. **[stated]**
3. **K6 fires, as A said, and at A's magnitude.** `pi_au` Q1 goes `+0.1116 → −0.1082` at
   `beta_s_news = 0.2163` — A quoted "+0.112 → −0.108". The committed pin
   (`CURRENT_IRF_PINS.txt:27`, "`pi_au` peak +0.112 %/q @Q1") **flips sign**: the model would say a
   commodity boom is *disinflationary on impact*. **[stated]**
4. **A's mapping from the data to the parameter checks out.** `beta_s_news` 0.1829→0.2206 maps to an
   impact elasticity of **0.220→0.262 [apprec+]**, i.e. squarely inside A's estimated
   **0.22–0.27** band. So the honest magnitude and the sign flip are the *same* setting: you cannot
   buy the data's impact FX response without losing the commodity→CPI impact sign. **[stated]**

**Scope limit, stated rather than glossed:** I verified K6 in **REGIME=0 only**. A reports the flip
in all three regimes; the two forward regimes are **[stated, A's artefact
`dynare/a_comfx_activate_measure.txt`, not independently re-run by me]**. The REGIME=0 result is
sufficient on its own — that is the regime whose commodity pins are committed and against which the
`beta_s_news` residual calibration was defined.

### 1.7 C's decisive external falsification, reproduced from raw data

C's blocking argument for the fan does not depend on the model, so I recomputed it from the source
file rather than from C's scripts: `data/rba_h1_gdp_2026q1.csv`, series `GGDPCVGDP` (real GDP, chain
volume, SA), 267 levels → **266** quarterly growth observations, `400·Δlog`:

| statistic | my value | C's value |
|---|---|---|
| `sd` full sample | **4.5383** | 4.54 |
| ⇒ Gaussian 80 % width `2×1.2816×sd` | **11.633 pp** | 11.63 |
| `sd` ex-`|g|>15` (261 obs) | **3.8404** | 3.84 |
| ⇒ 80 % width | **9.844 pp** | 9.84 |
| empirical p10–p90 spread, full | **9.741 pp** | (not reported) |
| empirical p10–p90 spread, ex-COVID | **9.378 pp** | (not reported) |

Against the published round (`dynare/forecast_round.txt` lines 31–33, read by me): GDP-growth
**P90 +17.66 / P10 −15.38 at T+1 = 33.04 pp**. So the *conditional one-step* interval is
**2.8–3.4× the unconditional realised spread**, and **3.4–3.5×** on the empirical-quantile version
(which is the fairer comparison, since the realised distribution is right-skewed). C's arithmetic is
exact and its conclusion is, if anything, understated. **[stated]**

I also re-read the flags off the published round directly: `eps_10y` 32.5×, `eps_n_nm` 19.1×,
`eps_q` 12.9×, `eps_w` 5.0×, `eps_ib_nm` 3.7× (lines 53–63), and the baseline URATE at
**−1.99 / −2.03 pp** at T+2/T+4 (line 10). All as reported. **[stated]**

### 1.8 Spot-checks of the analysts' documentary claims

- **A's premise correction is right.** `data/pac_blocks/estimate_comfx_news.m` **is** committed — in
  `1207ab2`. C1's "specified but not written" note is stale. **[stated]**
- **But its output is not in the repository.** `data/pac_blocks/results_comfx_news.txt` exists on
  disk and is **untracked**, caught by `.gitignore:19` (`*.txt`). The repo convention is to
  force-add estimator outputs — **99** `results_*` files under `data/pac_blocks/` are tracked
  despite that rule. So the artefact cited at `au_pac.mod:1480` and in register §4.3 is currently a
  citation to a file no fresh clone would have. Same class as the §5.15/§5.17 defects (a
  load-bearing claim cited to an artefact the repo does not carry) — though milder, because the
  estimator *is* committed and A reports it reproduces bit-identically. **New finding, mine.**
  **[stated]** Owed, §6.
- **B's provenance finding on `alpha_s_nfa` is right as to the file.** `dynare/diag_sgap_loop.m` was
  deleted in `c1ef051` ("remove non-production scratch scripts"), 30 lines, so the artefact cited at
  `au_pac.mod:1402` for "the sweep shows the NFA/reval leg is STABILISING" is not in the working
  tree at all. Its *contents* (that it swept only `alpha_s_pi × kappa_w`) I did not re-read — that
  remains **[stated, B's report]**. **[stated for the deletion; B's for the contents]**
- **C's claim that the `c` calibration set excludes the headline series is right.**
  `run_forecast.m:105`: `kv_cal = {'pi_au','yhat_au','i_au','dln_c'}` — the output-gap *level*, no
  GDP-growth row. **[stated]**
- **C's claim about the wrong statistic is right.** `run_forecast.m:200` flags on
  `prov.ratio > 3 || < 1/3`, and `prov.ratio` is a replay **level** s.d. over a declared innovation
  stderr — a persistence detector, not a scale detector. **[stated]**

### 1.9 Trivial things I fixed; non-trivial things I did not

**Fixed:** nothing needed fixing in the verification path — every number I re-measured reproduced,
and the two scripts I added are new files, not edits.

**Recorded rather than fixed** (all four escalated in §6, with the reasoning): the unlanded S1
comment retractions; the RDP's retracted comparator; the untracked `results_comfx_news.txt`; the
`1 s.d.` label that propagates into the pin file. I judged none of these to be inside the
"fix trivial issues yourself" clause: three of them are the *scheduled content* of landing steps the
adjudicator sequenced separately (S1 and S3), one rewrites a published paper's number on the
strength of an unratified, untracked estimate, and one cannot be done without a repin cycle. A
verifier that lands the work it is verifying destroys the attribution the landing order exists to
protect.

### 1.10 Gate battery — every number, re-run first-hand this pass

Run **serially** (the gate-runner pass documented a genuine race: five concurrent `dynare
au_pac.mod` invocations share `dynare/au_pac/` regardless of `-DREGIME`, and produced a bogus FAIL).
Each build ~10 s.

| # | gate | result | committed | verdict |
|---|---|---|---|---|
| 1 | `check_bk_var` (VAR / REGIME=0) | max\|eig\| = **1.000000**; `backward=1 ss=1 eig=1 irf=1 nom=1 revert=1 nonmon=1` | 1.000000 | **PASS** |
| 2 | `check_bk` (HYBRID / REGIME=2, default) | max\|eig\| = **1.087599** ≤ band **1.088043** (headroom **0.000444**, unchanged) | 1.087599 | **PASS** |
| 3 | `DYN_FLAGS="-DREGIME=1" check_bk` (full-MCE) | max\|eig\| = **2.216785** ≤ band **2.221267**; log line `Calling Dynare with arguments: -DREGIME=1 nograph` **verified present** (the `DYN_FLAGS`-replaces-not-appends false-PASS trap checked for, did not occur) | 2.216785 | **PASS** |
| 4 | `assert_ss_resid` (gates 2, 3) | **4.441e-16** (tol 1e-6) | 4.441e-16 | **PASS** |
| 5 | `check_gn_residuals` | all five PAC blocks sum to **1.000000000000000**; max dev **1.11e-16** (Employment) | 1.11e-16 | **PASS** |
| 6 | commodity sign guard ×3 | `SIGN OK` in R0/R1/R2 (§1.2) | — | **PASS** |
| 7 | `repin_irf` + `derive_nominal_pins` (4/4) + `derive_supply_pins` | run in the gate-runner pass; pin diff = 3 cosmetic vintage lines, **zero numeric pins moved** | — | **PASS** (not re-run by me; §5) |
| 8 | `C21_fragility_register_run`, `irf_uncertainty_bands` | byte-identical to committed / to pre-run snapshot; pin at **p52.0** of the draw distribution, INSIDE the 16–84 band | — | **PASS** (not re-run by me; §5) |

Gates 1–5 are mine this pass. Gates 7–8 are the gate-runner's; I did not re-run them because
nothing changed after them, and I verified that claim the strong way — `git status` shows no tracked
file touched by any of my four gate runs or by my `-DCOMFX=1` build (in particular no
`check_bk_report*.txt` was clobbered, which is the hazard register §1 warns about for non-default
flag runs). **[stated]**

`check_gn_residuals` note for the next runner: it resolves `fullfile(pwd,'dynare','au_pac.mod')`, so
it must be launched from the **repo root** (`matlab -sd /Users/davidstephan/Documents/AUSPAC -batch
"addpath('dynare'); check_gn_residuals"`), not from `dynare/`. Launching it with
`-sd dynare` errors out. **[stated]**

---

## 2. THE FORECAST QUESTION — answered

> **Is the unconditional forecast now cleared for decision use?**
>
> **No. It is still BLOCKED, and it is blocked for the same reason it was at session start: none of
> the fixes that would unblock it has landed.** What changed this session is that the block is now
> *diagnosed to a line of code* and *externally falsified*, rather than merely suspected — so it is
> a one-line-away block, not an open research question.

**Split the verdict by mode, because they do not share a fate:**

| mode | verdict | why |
|---|---|---|
| **Conditional / scenario** (`run_forecast.m` section 2) | **CLEARED for decision use** | Its behaviour never depended on the terminal add-factor decay or on the density-draw basis. C's Task-5 Branch analysis clears it explicitly; nothing I measured contradicts that. **[stated / [inferred] for "nothing contradicts"]** |
| **Unconditional baseline** (section 1) | **BLOCKED** | `CFG.rho_af` is still `0.5` at `run_forecast.m:23` (verified by me), against a measured residual AR(1) of 0.925–1.002. The published baseline still prints URATE **−1.99 / −2.03 pp** at T+2/T+4 — a negative unemployment rate — plus a 10y yield to 11.08 % and a cash rate to 8.01 %. **[stated]** |
| **Density fan** | **BLOCKED, and formally falsified** | The published T+1 GDP-growth 80 % interval is **33.04 pp** against a realised *unconditional* spread of **9.84–11.63 pp** (Gaussian) / **9.38–9.74 pp** (empirical quantiles), which I recomputed from `data/rba_h1_gdp_2026q1.csv` myself (§1.7). A conditional one-step interval that is 2.8–3.5× the unconditional spread of its own target is arithmetically wrong, not conservative. **[stated]** |

**What must land before the unconditional mode is usable** (C's Branch 3 + 4a + 4b + 4c; none has
landed, all four verified unlanded by me — `run_forecast.m`, `D26_oos_harness.m` and
`forecast_shock_scale.m` are all at HEAD):

1. `CFG.rho_af` `0.5 → 0.9`. Acceptance, predicted before the run: min URATE `−2.03 → +3.13`,
   max 10y `11.08 → 6.83`, max cash `8.01 → 5.71`.
2. Controlled-shock draw basis `sd(u_k) → sd(Δu_k)` in `forecast_shock_scale.m`. Acceptance: GDPg
   T+1 width `33.10 → 11.01 pp` — below the 11.63 pp unconditional spread.
3. Per-variable `c` from `read_oos_rmse` instead of the median over
   `{pi_au, yhat_au, i_au, dln_c}`. (The median is being pushed up by `dln_c`, the one variable
   whose raw fan is too *narrow*: dropping it moves the median `0.815 → 0.580`.)
4. **Suppress the GDP-growth fan** until a GDP-growth row exists in
   `results_forecast_eval_mh.csv` — it is the headline series and the only one with no OOS yardstick
   anywhere in the repo.

**Explicitly NOT required, and explicitly NOT to be done as a fix:** re-declaring any shock stderr.
It moves the published fan by exactly zero (`forecast_shock_scale` overwrites every controlled
shock), every declared stderr is within 0.2–3.4× on the correct innovation basis, and it would
cascade into paper Table 7.5 and `paper_irf_peaks.txt` for no gain. **[stated, C; the
`Σ_e`-invariance of the pins independently confirmed by me at §1.5]**

**The caveats that must be published with the round once it is unblocked — verbatim, from C's
Task 5, to be carried word-for-word rather than paraphrased:**

> "**Residual caveat that must be published anyway: wage growth stays at −3.9% to −9.4% at every
> `rho_af`, because `eps_w`'s terminal residual is −13.9 pp annualised.** Ship the baseline with
> that one series flagged, not the whole table."

> "**4d (disclose, do not fix):** the URATE fan on the innovation basis is 0.98 pp vs a 6.10 pp OOS
> yardstick — the model is genuinely far worse at unemployment than its innovations imply. This is
> the existing `u_meas_rep` finding and the pending `.mod` measurement-shock escalation. Keep the
> existing caveat text."

And the stop rule, also verbatim:

> "*If the executor of 3/4 cannot reproduce the acceptance numbers in §4.2 and §3.4 to within
> rounding, stop — the diagnosis is wrong and the block should stand.*"

**One thing the principal should not be told, because it is false:** that the fan is "honestly
wide". It is not. Five of eleven replay shocks carry a `<-- FLAG` ratio, but those ratios are
computed as a near-random-walk **level** s.d. over an **innovation** stderr (`run_forecast.m:200`,
verified by me), so they fire on persistence, not on scale. On the innovation basis all eleven sit
within 0.2–3.4× of their declared values. The width is a construction error in the draw, not model
uncertainty. **[stated]**

**Also closed by this session, and worth telling the principal because it removes a decision from
their queue:** register §1's third owed human decision ("gate use of the current forecast round —
`eps_10y` (32.5×) and `eps_q` (12.9×) are undiagnosed") is no longer a decision under uncertainty.
`eps_10y` is **not** an independent finding — 78 % of its ratio is `eps_q` propagating through the
belief VAR (dropping `yhat_au` from the observable set collapses `2.1292 → 0.4720`), and it
contributes only 0.8–1.0 % of the GDP-growth fan and 0–0.2 % of the URATE fan, so it does not drive
the published fan at all. **[stated, C]**

---

## 3. The joint commodity→FX profile — the thread that links A and B

This is the substantive result of the session, and it only exists when A and B are read together.
Neither report on its own states it. **Both halves are about the same equation (`[name='s_gap']`),
the same shock (`eps_pcom`), and the same defect class — a phase error — and they point in
*opposite* directions at different horizons.**

**The picture, in one table.** Model numbers are mine (§1.1) plus B's per-horizon window
elasticities; data numbers are the two comparators. All **[apprec+]**, and note carefully that the
two comparator columns are **different objects** (see the warning below).

| horizon | object | data comparator | REGIME=0 | full-MCE | HYBRID | verdict |
|---|---|---|---|---|---|---|
| **impact (Q1)** | elasticity of `s_gap` to the *impact* commodity shock | **0.22–0.27** (A; tightest 0.2206, HAC se 0.0739, t = 2.99, filter-free, 1993Q2+) | **0.0188** | **0.0184** | **0.0195** | **UNDERSHOOT ≈ 12×**, uniform across regimes |
| **medium (Q8–Q16)** | elasticity of the RER gap to the *contemporaneous* commodity gap | **0.0673** full / **0.0513** 1993Q2+ (B, paired LPs on the same AU-exogenous US$ surprise, HAC NW) | **0.7677** = 11.4×/15.0×, t = **+9.2**, **REJECTED** | 0.1626 = 2.4×/3.2×, t = +1.25, not rejected | 0.1720 = 2.6×/3.4×, t = +1.37, not rejected | **OVERSHOOT, REGIME=0 only** |

**Read it as one defect, not two.** The model's commodity→FX response is **too small on impact and
too large in the middle** — a **phase shift**, exactly as §4.3 was rewritten to say on 2026-07-26,
but now with both ends measured against a properly-constructed comparator and with the two
horizons' *owners* separately identified:

- **The impact end is owned by the absent fast channel.** `beta_s_tot`'s direct leg delivers all of
  the Q1 response (B's Q1 decomposition: `beta_s_tot` +0.3000, PPP −0.1116, everything else exactly
  0), and `beta_s_tot` is closed at 0.0003 on a *total*-response sweep. The NFA/FEER leg contributes
  **0.0 % at Q1** — it is fully (−1)-dated, so it cannot help at impact even in principle.
- **The medium end is owned by the FEER route, and only in REGIME=0.** B's chain: commodity
  persistence (root 0.90; `pcom_gap` still 4.93 at Q13 on a 10 pp shock) → ToT windfall into
  `tb_gap` net of the foreign-owner income leakage (+0.0457 pp of GDP per pp, 36 % of gross) → NIIP
  integration (`1/θ_nfa = 20`) → `s_gap`, where **`ρ_s = 0.775` turns the flow coefficient
  `alpha_s_nfa = 0.002` into a level elasticity of `0.002/(1−0.775) = 0.00889` = **0.889 pp of RER
  per pp-of-GDP of NIIP**. Static gain `G_FEER = 0.812 pp/pp`. The forward regimes escape this
  because their branch has **no `ρ_s`** — which is why they land at 0.163–0.172 instead of 0.768.
  My own R0/R2 Q13 ratio of **4.55 ≈ 1/(1−ρ_s) = 4.44** (§1.1) is an independent fingerprint of
  exactly this amplifier.

**Three consequences that follow only from the joint reading:**

1. **The two regimes CLAUDE.md designates for IRF/scenario work are the *good* ones at the medium
   horizon.** Their overshoot is 2.4–3.4× and is **not statistically rejected** (|t| ≤ 2.1 through
   h = 14). REGIME=0 — the production VAR, the regime every committed commodity pin is quoted from —
   is the one formally rejected at +9.2 HAC s.e. "Overshoot" is the right word for R0 and the wrong
   word for R1/R2, where the honest finding is **mis-shaped, not mis-scaled**.
2. **Fixing the impact end with COMFX would have made the medium end worse, and that is now
   measurable.** At the honest `beta_s_news` the impact elasticity reaches 0.220–0.262 [apprec+]
   (§1.6) — the data's value — but the same setting flips the commodity→CPI impact pin negative
   (K6) and, in REGIME=0, pushes the Q4 elasticity to 0.188 > 0.170 (K3). The channel cannot buy the
   impact response at a price the rest of the model will pay. **The impact gap is now ~12×, i.e.
   worse than the ~3.3× on record, and there is no available instrument for it.** That is the
   honest state of §4.3.
3. **The register's `0.0624` was doing double duty and must be retired in that role.** It is
   neither of the two comparators above. A's 0.22–0.27 is an **impact, level-of-TWI-per-ln-pcom**
   object; B's 0.0673/0.0513 is a **Q8–Q16 RER-gap-per-contemporaneous-commodity-gap** object.
   ⚠ **They are different objects. Do not average them, do not substitute one for the other, and do
   not let `0.0624`'s numerical proximity to B's `0.0673` invite the conflation** — only B's is
   comparable to the model's `apprec_h/pcom_gap_h`, and it is a *medium-horizon* comparator, so
   quoting it against an *impact* elasticity is precisely the error that made the impact undershoot
   look like 3.3× instead of 12×.

**A fourth point, for calibration hygiene.** B's filter-free cross-check is the cleanest statement
of the medium-horizon problem: REGIME=0's **transitory** Q13 elasticity (0.8551) is **8.0× the
model's own estimated *permanent* Dutch-disease elasticity** `theta_rer_com = 0.107`
(`au_pac.mod:1436`, the cointegrating `ln_TWI ~ ln_pcom` levels elasticity). A transitory shock
moving the RER eight times as much as a permanent one is internally incoherent regardless of any
external comparator. **[stated, B]**

**FIX-A** (`alpha_s_nfa*(…) → (1−ρ_s)*alpha_s_nfa*(…)` in the `PVMODE_iuip==0` branch) is
adjudicated correct on the merits and **deferred**, on four preconditions none of which is met. It
is the one change in the whole three-item review that would have been IRF-moving. Its deferral is
what makes the S0 "separation satisfied vacuously" ruling true rather than lucky.

---

## 4. RDP rebuild

Rebuilt once: `documentation/rdp/build.sh` (tectonic), log
`documentation/rdp/_build_logs/build_20260726T192405.log`.

- **Build successful**, `main.pdf` written, **196 pages**.
- **Zero undefined references, zero undefined citations, zero multiply-defined labels** —
  `grep -icE "undefined|multiply.defined"` on the fresh log returns **0**. **[stated]**
- Remaining warnings are cosmetic and pre-existing: five `Overfull \hbox` in `tab_data_series`, one
  `Underfull \hbox` in `tab_F_growth_neutral`, and two out-of-page-boundary link annotations from
  `xdvipdfmx`. None is a reference error.
- **Sweep for changed published numbers: performed, and the answer is that no published number
  changed this cycle**, because nothing landed (§0.1). The sweep did, however, surface **one number
  that a landing step is scheduled to change and that is therefore now on notice**:
  `sections/S11_properties.tex:551`'s `+0.0624, t = 3.10, N = 175`. I did **not** edit it — §6(2).
  I also checked the adjacent risk: no RDP file mentions `alpha_s_nfa`, `91.5`, or the NFA block's
  "REPORTING-ONLY" framing, so B's corrections have **no** RDP surface at all. The nine `report-only`
  hits in `documentation/rdp/` are all about genuinely report-only objects (`piQ_phil_rep`,
  `u_meas_rep`, the nominal `P·Q` overlay, `theta_yed`) and none of them is the NFA claim. **[stated]**
- `main.pdf` is 1 byte larger than the committed copy (embedded timestamp). No content diff was
  intended and none is expected. **[inferred]**

---

## 5. What actually changed

**Tracked files (2):**

| file | change |
|---|---|
| `dynare/CURRENT_IRF_PINS.txt` | **3 lines, all cosmetic vintage-stamp text** (`2026-07-26 M6 per-regime commodity pins` → `2026-07-27 gate-runner re-verify pass (S0 comment-only cycle: nothing IRF-moving landed)`) at the file header and the two section labels. **Zero numeric pin values moved anywhere in the file** — confirmed by `git diff`, and independently by my own re-measurement of the guarded quantity (§1.1). Produced by the gate-runner pass, not by me. |
| `documentation/rdp/main.pdf` | rebuilt this pass; 1571698 → 1571699 bytes (timestamp). 196 pp, zero undefined refs. |

**`dynare/au_pac.mod`: NOT modified. No `.mod` file was modified by any of the four analyst/verifier
passes this session.**

**Untracked files added by me (2):** `dynare/v_final_verify_pcom.m` (+ `.txt` output),
`dynare/v_final_verify_k6.m` (+ `.txt` output). Both are read-only diagnostics; nothing in the
production path reads them.

**Untracked, from the earlier passes (11 scripts + this directory):**
`data/pac_blocks/estimate_comfx_decay_test.m`, `data/pac_blocks/m7_rer_horizon_lp.m`,
`dynare/a_comfx_activate_measure.m`, `dynare/c_shock_diag{,2,3,4}.m`, `dynare/m7_feer_diag.m`,
`dynare/m7_feer_regime.m`, `dynare/m7_fixA_pins.m`, `dynare/m7_lobe_check.m`,
`dynare/m7_model_vs_data.m`, `research/sessions_archive/session_2026-07-27/`.

⚠ **Every one of the analysts' evidence *outputs* is `.txt` and therefore gitignored**
(`.gitignore:19`): `results_comfx_decay_test.txt`, `results_comfx_news.txt`,
`a_comfx_activate_measure.txt`, `m7_*_out.txt`, `c_shock_diag*.txt`, `v_final_verify_*.txt`. If the
human wants the evidence base preserved they must `git add -f` them explicitly — the repo already
does exactly this for 99 `results_*` files under `data/pac_blocks/`. **[stated]**

**No commit, no stash, no push, no branch. The tree is left dirty, as instructed.**

---

## 6. Owed

**Owed at commit time (process):**

- **(0) The four-leg Tier-3 run.** Owed on the resulting clean tree after the human commit. Last
  full PASS 9/9 at `d1997bf` (§5.8); the brief records a PASS 9/9 at HEAD `4e3d4db`. It git-mutates
  the tree, so it needs a clean checkout and cannot be run from here. **Nothing this session
  touched a model equation** (unlike M6), so the Tier-3 leg is confirmatory rather than
  load-bearing this cycle — but it is still owed.
- **(0b) Decide what to keep from 13 untracked scripts + 7 ignored `.txt` outputs** (§5). At minimum
  `git add -f data/pac_blocks/results_comfx_news.txt` — see (3).

**Owed, specified, NOT self-approved by me (with the reason):**

1. **S1 — the comment retractions. Adjudicated to land *unconditionally*; did not land.** Three
   demonstrably false or stale statements are sitting in the production `.mod`:
   - `au_pac.mod:1438` — "**Whole NFA block is REPORTING-ONLY (feeds nothing live) -> zero IRF.**"
     **False.** `s_gap` reads `−alpha_s_nfa*(nfa_gdp(-1) − nfa_bar(-1))` in *both* branches, and
     that leg carries **63.31 %** of the Q13 commodity appreciation in REGIME=0 / **78.09 %**
     (HYBRID) / **84.25 %** (full-MCE). `:1440`'s "report-only" on `theta_nfa` is the same error.
   - `au_pac.mod:3094` — the external-position section header, "`REPORTING-ONLY (kappa_nfa=0)`".
     Misleading in the same way. *(Note: `:3125` already carries the correct rider — "NOT
     report-only — `s_gap` reads `−alpha_s_nfa*nfa_gdp(-1)` (live FEER stabiliser); only the
     `kappa_nfa=0` wealth leg is off" — so the file currently **contradicts itself** across 30
     lines. That makes the retraction more urgent, not less.)*
   - `au_pac.mod:3085` — "one of which (NFA/FEER) delivers **91.5 %** of this branch's own Q13
     commodity response". **Stale by one commit:** 91.5 % is the *pre-M6* figure (it describes the
     branch before `beta_s_tot` was wired into it). Post-M6 it is **78.09 %** (R2) / **84.25 %**
     (R1). `:1430–1431`'s "~78 %" is the correct one.
   - Register §5.18's M7 bullet repeats the same stale 91.5 % and needs the same correction (done in
     the register this pass — see §7).
   **Why I did not land it:** it is the scheduled content of landing step S1, which the adjudicator
   gave its own step and a precautionary three-gate re-run. It is comment-only and provably
   gate-free, so it costs about one minute plus the three gates I have already run — but a verifier
   who lands the work it is verifying destroys the attribution the landing order exists to protect.
   **Recommend: land it as its own commit, then re-run gates 1–3.**
2. **The RDP's retracted comparator.** `documentation/rdp/sections/S11_properties.tex:551` publishes
   `beta_s_tot`'s "significant data point (`+0.0624`, `t = 3.10`, `N = 175`)". Under A's ruling the
   impact comparator is **0.22–0.27 [apprec+]** (undershoot 3.3× → ~12×) and `0.0624` is retracted.
   **Why I did not edit it:** (i) the replacement rests on an estimate whose supporting script
   (`estimate_comfx_decay_test.m`) is **untracked** and whose ruling is one of the three decisions
   the register says are owed to a human; (ii) writing an unratified number into a published paper
   is worse than leaving a flagged one; (iii) the object-identity hazard in §3(3) makes this a
   passage that must be rewritten carefully, not patched. **Recommend: rewrite it in the same commit
   that lands A's comparator correction, and say explicitly which object each number is.** Draft
   language is in A's report; the object-identity warning in §3(3) must travel with it.
3. **`data/pac_blocks/results_comfx_news.txt` is untracked** while its estimator is committed and
   `au_pac.mod:1480` and register §4.3 both cite it. `git add -f` at commit time. Consider the same
   for `results_comfx_decay_test.txt` (A's new decisive artefact) and B's `m7_*_out.txt`. **New
   finding, mine.**
4. **S3 — the inert `beta_s_news` relabel. Ruled in; did not land.** `0.0395 → 0.1829` inside
   `@#if COMFX == 1`, plus `rho_rp_com` **stays 0.35** but relabelled **UNIDENTIFIED** with a
   mandatory `[0.35, 0.90]` sensitivity band on any future activation. Acceptance test is an
   **empty pin diff at `COMFX=0`**. **Why I did not land it:** it changes a parameter *value*, and
   the adjudicator routed it to its own step with a zero-delta proof; my §1.6 sweep confirms the
   value matters the moment anyone sets `-DCOMFX=1`, so it is not "just a comment". Also note the
   0.0395 it replaces is a moment-match to the comparator now retracted, which is exactly why the
   relabel matters. **[stated]**
5. **`repin_irf.m:32` and `:49` — the `eps_lambdaN_LR = 1 s.d.` label.** Actual firing is an
   absolute `0.01` (`:183`) against a declared stderr of `0.001`, i.e. **10 s.d.** `:32` is a pure
   comment, but **`:49` prints into the published pin file's header**, so correcting it re-writes
   pin-file text and must be done inside a repin cycle. Also fix the register's PIN-SCALING warning,
   which cites `eps_lambdaN_LR` as the example of a `Σ_e`-dependent pin — it is not; **no pin
   depends on any declared stderr** (§1.5). **[stated]** *(Register updated this pass; the code
   comment and the pin header are still owed.)*
6. **The forecast device fixes** — C's Branch 3 + 4a + 4b + 4c, with 4d and the wage-growth series
   disclosed verbatim (§2). No `.mod`, no gate, no pin. **This is the item the principal is waiting
   on.**
7. **FIX-A** — deferred, four preconditions unmet (principal sign-off on the re-calibration
   classification and on moving two RDP headline numbers; the four NOT-MEASURED blocks measured;
   A's §9 diagnosis landed first; lands alone with a full battery and a STOP if HYBRID moves at all
   from `1.087599`). Kept on file, exact, one line. **Do not land it in the same cycle as anything
   else IRF-moving.**
8. **Carried, unchanged from the register:** `check_bk.m`'s `DYN_FLAGS` composition trap (still
   unfixed, and the per-regime report files still have no guard); `irf_uncertainty_bands.m`'s
   `rel_se = 1.1171` needs re-sourcing; the `u_meas_rep` measurement-shock escalation; the AC-B5
   ratification (which C's Branch 3 would dispose of by removing the deviation); the four
   NOT-MEASURED blocks behind FIX-A.

---

## 7. Register changes made this pass

`research/open project issues.md` updated in place, keeping its voice:

- **Header** — Last-updated line and the whole **Current status** block rewritten to this pass, with
  the gate numbers re-run first-hand and the DIRTY-tree statement corrected (the M6 work *is*
  committed at `4e3d4db`; the dirty tree is now only the pin vintage stamp + the rebuilt PDF +
  untracked diagnostics).
- **§1** — the shock-scale item **re-scoped** (ratios closed as the wrong statistic; the blocking
  reason restated as the fan-width construction error, with the external falsification); the **M7**
  item **updated** (attribution confirmed/corrected, mechanism named, FIX-A specified and deferred
  with its four preconditions); the third owed human decision replaced by the concrete unblock
  instruction; five new owed items added (§6 items 1, 2, 3, 4, 5).
- **§4.3** — updated: the ONE OPEN QUESTION is **answered** (the decay test ran; K5 retired), the
  comparator corrected `0.0624 → 0.22–0.27` with the undershoot restated as **~12×**, and the item
  **stays NOT CLOSED** on the impact-magnitude gap with the explicit finding that COMFX is not the
  instrument for it.
- **§5.18** — the stale **91.5 %** corrected to 78.09 % (R2) / 84.25 % (R1) in place, and the
  "+0.0624 / ~3.3×" framing in its "What M6 does NOT fix" bullet marked retracted.
- **§5.17** — forward reference repointed: M7's *diagnosis* now closes at §5.21, its *remedy* stays
  open in §1.
- **Closing "Long-standing" do-not-re-chase line** — extended with the five things this cycle
  retires: COMFX (dead on K6), K5 (retired as a criterion), K1 (retired as a constraint on the
  commodity block), the declared stderrs (vindicated on the innovation basis), plus `alpha_c_r = 0`
  load-bearing and HILDA/microdata out of scope.
- **New closed entries, new stable IDs, none reused: §5.20** (COMFX Phase-A: K5 retired,
  `rho_rp_com` not identified, comparator retracted, K6/K3 the real blocker),
  **§5.21** (M7 attribution + the FEER mechanism; remedy explicitly *not* closed),
  **§5.22** (shock-scale ratios: declared stderrs vindicated, `eps_10y` closed as downstream of
  `eps_q`, the fan falsified externally).
- **Tier-3** noted as owed at commit time in both the header and §5.20–5.22.

---

## 8. Evidence classes

**[stated]** — everything in §1.1–§1.3, §1.5–§1.8, §1.10 (my own runs, greps and `git` queries);
§2's unlanded-fix verifications and the realised-spread computation; §4's build log facts; §5's
`git status`/`git diff`; §3's model columns (mine) and both comparator columns (A's and B's
artefacts, quoted as theirs).

**[inferred]** — that the < 3e-7 pin deltas are print-rounding rather than drift; that the
conditional/scenario mode is unaffected by the two device defects (C argues it; I did not
independently exercise that mode); that `main.pdf`'s 1-byte growth is timestamp-only; that the
medium-horizon "re-rise" in A's LP profile and B's FEER route are the same phenomenon (both reports
mark this **[inferred]** and I did not test it).

**[assumed-absent]** — no GDP-growth row exists in `results_forecast_eval_mh.csv`, hence no OOS
yardstick anywhere in the repo for the published fan's headline series; no ratified provenance
artefact exists for `alpha_s_nfa = 0.002` (the cited `diag_sgap_loop.m` was deleted at `c1ef051`
and I confirmed the deletion, though not its contents); no joint covariance ever existed for the
overlapping-LP fit that K5 was computed from.

**Not verified by me, flagged as such:** A's K6/K3 results in the two *forward* regimes (I verified
REGIME=0); B's static-gain simulation cross-check and the `w_x_res = 0` counterfactual; C's `pv_i`
and fan variance decompositions; the contents (as opposed to the deletion) of `diag_sgap_loop.m`.
