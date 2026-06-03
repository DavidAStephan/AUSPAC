## 3. Expectation Formation, PAC Framework, and Phase L2 Methodology

### 3.1 The E-SAT expectation satellite model

The Expectation SATellite model (E-SAT) is a structural VAR with 11 core equations. Agents with limited information form expectations by forecasting from this small model. The core equations relate the Australian output gap, inflation, and interest rate to their US counterparts:

**Australian IS curve** (eq. 1):

$$\hat{y}_t = \lambda_q \hat{y}_{t-1} + \delta \hat{y}^{US}_t - \sigma_q (i_{t-1} - \bar{i}_{t-1} - \pi^{gap}_{t-1}) + \lambda_{dom} \hat{y}^{dom}_t + \varepsilon^q_t$$

**Deviation from FR-BDF wp736**: the final term $\lambda_{dom} \hat{y}^{dom}_t$ is AU-PAC-specific and has no counterpart in FR-BDF's IS curve, which uses only $\hat{y}^{US}$ (the foreign-output spillover) and the lagged real interest gap. We include $\hat{y}^{dom}$ — an expenditure-share-weighted aggregate of contemporaneous domestic-demand growth ($w_c \dot{c} + w_{ib} \dot{i_b} + w_{ih} \dot{i_h} + w_g \dot{g} + w_x \dot{x} - w_m \dot{m}$, see §4.10 below) — to close the Keynesian multiplier loop. Without this term the structural feedback from consumption/investment shocks back to the output gap, and hence into the Taylor rule, runs only through the foreign-output channel, which empirically understates aggregate-demand transmission in an open small commodity economy where domestic absorption is the dominant gap-mover. The Bayesian posterior mean for $\lambda_{dom}$ is 0.40, four times the prior centre of 0.10, indicating the data strongly supports a substantial domestic-demand feedback (§5).

**Australian Phillips curve** (eq. 2):

$$\pi^{gap}_t = \lambda_\pi \pi^{gap}_{t-1} + \kappa_\pi \hat{y}_{t-1} + \varepsilon^\pi_t$$

**Taylor rule** (eq. 3):

$$i^{gap}_t = \lambda_i i^{gap}_{t-1} + (1-\lambda_i)(\alpha_i \pi^{gap}_{t-1} + \beta_i \hat{y}_{t-1}) + \varepsilon^i_t$$

**US IS curve** (eq. 4): $\hat{y}^{US}_t = \lambda_{q,US} \hat{y}^{US}_{t-1} + \varepsilon^{q,US}_t$

**US Phillips curve** (eq. 5): $\pi^{gap,US}_t = \lambda_{\pi,US} \pi^{gap,US}_{t-1} + \kappa_{\pi,US} \hat{y}^{US}_{t-1} + \varepsilon^{\pi,US}_t$

Plus three anchor equations (eqs. 6-8) for the long-run interest rate, AU inflation target, and US inflation target, each following AR(1) processes toward steady state.

#### Bayesian estimation

E-SAT was estimated using Bayesian methods (Metropolis-Hastings, 50,000 draws, 2 chains) on quarterly Australian data from 1993Q1 to 2024Q4.

### Table 3.1: E-SAT posterior estimates

| Parameter | Description | Prior | Posterior mean |
|-----------|-------------|-------|---------------|
| delta | AU-US demand spillover | Beta(0.20, 0.10) | 0.199 |
| lambda_q | AU output gap persistence | Beta(0.50, 0.15) | 0.448 |
| sigma_q | Real rate sensitivity | Gamma(0.20, 0.10) | 0.166 |
| lambda_i | Taylor rule inertia | Beta(0.80, 0.05) | 0.828 |
| alpha_i | Taylor rule inflation weight | Normal(0.30, 0.15) | 0.279 |
| beta_i | Taylor rule output weight | Normal(0.15, 0.10) | 0.135 |
| lambda_pi | AU inflation persistence | Beta(0.30, 0.10) | 0.263 |
| kappa_pi | Phillips curve slope | Gamma(0.06, 0.03) | 0.058 |
| lambda_q_us | US output gap persistence | Beta(0.80, 0.10) | 0.806 |
| lambda_pi_us | US inflation persistence | Beta(0.65, 0.10) | 0.653 |
| kappa_pi_us | US Phillips slope | Gamma(0.02, 0.01) | 0.013 |

Convergence confirmed by Geweke tests (all p > 0.10) and Brooks-Gelman diagnostics. Acceptance rates: 46.1-46.3%.

### Table 3.2: Steady-state values

| Variable | SS value (quarterly) | Annual equivalent | Description |
|----------|---------------------|-------------------|-------------|
| i_ss | 1.049% | ~4.2% | RBA neutral rate |
| pi_ss_au | 0.625% | ~2.5% | RBA inflation target midpoint |
| pi_ss_us | 0.500% | ~2.0% | Fed inflation target |

#### Companion matrix

The E-SAT model can be written in structural VAR form $AZ_t = BZ_{t-1} + \varepsilon_t$, yielding the reduced form $Z_t = HZ_{t-1} + \eta_t$ where $H = A^{-1}B$. The $i$-step-ahead forecast is $Z^e_{t+i} = H^i Z_t$, enabling computation of discounted present values of any variable.

### 3.2 Enriched E-SAT: the var_model architecture

AU-PAC enlarges the E-SAT state vector with auxiliary equations for each PAC target variable. Following wp736 Tables 4.4.4, 4.5.7, 4.6.3–4, 4.6.11–12, and 4.6.16, these auxiliary equations capture how the macro state (output gap, interest-rate gap, inflation gap, unemployment gap) feeds into each target variable's dynamics.

#### The two-sector belief state (P3.6 industry split)

The single most consequential change to the belief layer relative to the original single-sector draft is that the agents' output-gap belief is now **two-sector**. Following the P3.6 industry split (§§1–3), the aggregate Australian output gap is no longer a primitive state in the belief VAR. Instead the companion matrix carries two real-gap states — the **non-mining gap** $\hat{y}^{nm}_t$ and the **mining utilisation gap** $\hat{q}^{m,gap}_t$ — and the headline aggregate gap re-enters as a *non-`var_model` linear-combination alias*

$$\hat{y}^{au}_t \;=\; w^{m}_{qn}\,\hat{q}^{m,gap}_t \;+\; (1-w^{m}_{qn})\,\hat{y}^{nm}_t,\qquad w^{m}_{qn}=0.118,$$

i.e. the mining GVA share (`def_yhat_au`, `aux/aux_pQ_nm.mod:140`). This extends the P3.1 demote/alias pattern so that the aggregate gap can appear contemporaneously in the PAC host equations without being a companion-matrix self-reference. The two gaps obey distinct laws of motion:

$$\hat{y}^{nm}_t = \lambda_q\,\hat{y}^{nm}_{t-1} - \sigma_q(i^{gap}_{t-1}-\pi^{gap}_{t-1}) + \delta\,\hat{y}^{US}_{t-1} + \varepsilon^q_t$$

$$\hat{q}^{m,gap}_t = \rho_{qm}\,\hat{q}^{m,gap}_{t-1} + \psi_{qm}\,\dot{p}^{com}_{t-1} + \varepsilon^{q,m}_t,\qquad \rho_{qm}=0.6274,\ \psi_{qm}=0.0199$$

The non-mining gap follows the old E-SAT IS law (it is rate-sensitive); the mining gap is a near-acyclical real AR driven by the commodity-price gap and is *rate-insensitive*. The policy, Phillips, and Okun belief blocks load on the **aggregate combination lagged**, $\big(w^{m}_{qn}\hat{q}^{m,gap}_{t-1}+(1-w^{m}_{qn})\hat{y}^{nm}_{t-1}\big)$, so monetary feedback is preserved at the aggregate level; the factor-demand and VA-price *targets* (e.g. $\hat{\pi}^{Q}_t$, the `piQ_hat` projection) load on the **non-mining gap** $\hat{y}^{nm}_{t-1}$ alone, because those equations now drive non-mining sector levels (§3.5).

The economic effect of the split on the belief layer is small but real. Re-printing the belief VARs under the two-gap structure, the frozen single-sector $\hat{y}^{au}$ h-vector loading splits *proportionally* into a non-mining piece (the bulk, $\approx (1-w^{m}_{qn})$) plus a small mining-gap piece ($\approx w^{m}_{qn}$, entering only through the policy channel); because $\hat{q}^{m,gap}$ follows the slower mining AR rather than the IS law, the regenerated aggregate-equivalent loading drifts from the frozen single-sector value by only $7\times10^{-5}$ to $3\times10^{-4}$, and other companion-matrix entries by $3\times10^{-4}$ to $1\times10^{-3}$. The belief layer is therefore a *bounded* change; the headline economic divergence in the IRFs comes from the structural surgery (the additive narrowing and the FR-BDF pricing port), not from the belief rewrite.

The enriched system is declared as a single `var_model` in Dynare. The live declaration (e.g. `aux/aux_pQ_nm.mod:110`) orders the two-gap states first:

```
var_model(model_name = esat_pQ,
    eqtags = ['var_yhat_nm', 'var_q_m_gap',           // 2 real-gap states (split)
              'var_i_gap', 'var_pi_au_gap', 'var_u_gap',
              'var_yhat_us', 'var_pi_us_gap',          // foreign + policy states
              'var_ibar', 'var_pibar_au', 'var_pibar_us',
              'var_piQ', 'var_pi_m', 'var_dln_pcom',
              'var_pi_w_gap', 'var_tau_GST_gap',
              'var_piQ_hat']);
```

**Five PAC equations are LIVE under the production model** and share belief VARs built on this two-gap structure: the two household blocks (`pac_c` consumption, `pac_ih` housing investment), which stay aggregate and discount the combination $\hat{y}^{au}$, and three non-mining clones (`pac_pQ_nm` VA-price, `pac_n_nm` employment, `pac_ib_nm` business investment), which key off the non-mining gap $\hat{y}^{nm}$ and drive the non-mining sector levels. The three single-sector aggregate factor-demand blocks (`pac_pQ`/`pac_n`/`pac_ib`) are *retired* into sector composites (§3.5); their aux files are retained and re-printed only as the round-trip oracle that verifies the rewrite machinery.

### Table 3.3: Enriched var_model equations (companion matrix)

| # | Tag | Variable | Equation type | wp736 ref |
|---|-----|----------|--------------|------------|
| 1 | var_yhat_nm | yhat_nm | Non-mining IS curve (lagged) | E-SAT eq 1 |
| 2 | var_q_m_gap | q_m_gap | Mining utilisation AR (commodity-driven) | §2 mining block |
| 3 | var_i_gap | i_gap | Taylor rule (lagged, on combination) | E-SAT eq 3 |
| 4 | var_pi_au_gap | pi_au_gap | Phillips curve (lagged, on combination) | E-SAT eq 2 |
| 5 | var_u_gap | u_gap | Okun's law (on combination) | Table 4.5.2 |
| 6 | var_yhat_us | yhat_us | US IS (AR(1)) | E-SAT eq 4 |
| 7 | var_pi_us_gap | pi_us_gap | US Phillips (AR(1)) | E-SAT eq 5 |
| 8–10 | var_ibar / var_pibar_au / var_pibar_us | anchors | LR-rate / AU- / US-target AR(1) | E-SAT eqs 6–8 |
| 11 | var_piQ | piQ | VA-inflation reduced form | Table 4.4.4 |
| 12 | var_pi_m | pi_m | Import-price reduced form | — |
| 13 | var_dln_pcom | dln_pcom | Commodity-price AR(1) | — |
| 14 | var_pi_w_gap | pi_w_gap | Wage-inflation reduced form | — |
| 15 | var_tau_GST_gap | tau_GST_gap | GST tax-gap AR(1) | Round 6 |
| 16 | var_piQ_hat | piQ_hat | VA-price target projection (loads $\hat{y}^{nm}$) | Table 4.4.4 |

The aggregate output gap $\hat{y}^{au}$ enters the PAC *host* equations contemporaneously through the `def_yhat_au` identity and is therefore **not** a companion-matrix row; this is what allows the combination-alias to appear on the right-hand side of the host PAC equations without a self-reference. The block-specific belief VARs (consumption, housing, and the three clones) share this state ordering, substituting the block-relevant target projection for `var_piQ_hat`.

### Table 3.4: Auxiliary equation coefficients

Each target-projection auxiliary equation takes the form $\hat{X}_t = \rho_X \hat{X}_{t-1} + a_{X,y} \hat{y}^{nm}_{t-1} + a_{X,i} \tilde{i}_{t-1} + a_{X,\pi} \tilde{\pi}_{t-1} + a_{X,u} \tilde{u}_{t-1} + \ldots$ — note the non-mining gap $\hat{y}^{nm}_{t-1}$ now carries the `a_{X,y}` loading on the three clone targets (audit fix #5: `piQ_hat`, `ib_hat`, `n_hat` re-pointed to $\hat{y}^{nm}$ to match the belief VAR; `au_pac.mod:1357`).

| Auxiliary | Own lag (rho) | $\hat{y}^{nm}$ | i_gap | pi_gap | u_gap | Other | wp736 ref (France) |
|-----------|--------------|-------|-------|--------|-------|-------|------------|
| piQ_hat | 0.334 | 0.043 | -0.021 | 0.007 | -0.021 | a_pQ_w=0.437 (Phase U) | Table 4.4.4 (FR rho=0.70) |
| n_hat | 0.743 | 0.094 | -0.031 | 0.057 | -0.029 | — | Table 4.5.7 |
| yh_ratio_hat | 0.93 | 0.12 | — | — | -0.07 | — | Table 4.6.3 |
| c_hat | 0.581 | 0.058 | -0.043 | 0.010 | -0.036 | a_c_yh=0.10 | Table 4.6.4 |
| ib_hat | 0.694 | 0.050 | — | 0.023 | 0.004 | — | Table 4.6.11 |
| rKB_hat | 0.162 | — | 0.242 | — | — | — | Table 4.6.12 |
| ih_hat | 0.699 | 0.097 | -0.152 | 0.042 | 0.004 | — | Table 4.6.16 |

Persistence parameters and auxiliary coefficients are estimated on AU observable target proxies via Bayesian shrinkage; the wp736 references provide the cross-equation specification. (Household blocks `c_hat`/`yh_ratio_hat`/`ih_hat` discount the aggregate combination through the policy/wage states; the three clone targets load on the non-mining gap directly.)

### 3.3 PAC microfoundations

The PAC framework derives behavioral equations from agents minimizing a cost function that penalizes deviations from a target $y^*_t$ and $m$ differences of the decision variable $y_t$:

$$C_t = \sum_{i=0}^{\infty} \beta^i \left[(y_{t+i} - y^*_{t+i})^2 + \sum_{k=1}^{m} b_k ((1-L)^k y_{t+i})^2\right]$$

The first-order condition yields an error-correction equation (eq. 9):

$$\Delta y_t = a_0 (y^*_{t-1} - y_{t-1}) + \sum_{k=1}^{m-1} a_k \Delta y_{t-k} + \sum_{i=0}^{\infty} d_i \Delta y^*_{t+i}$$

where $a_0$ is the error-correction speed, $a_k$ are AR lag coefficients, and $\omega = \sum d_i$ is the share of nonstationary expectations. **Growth neutrality** requires $1 - \sum a_k - \omega = 0$ on the balanced growth path.

The forward-sum coefficients $d_i$ have a closed-form expression $d_i = \frac{c_y}{c_y + c_\Delta}\chi^i$ where $\chi$ is the smallest stable root of the depth-$m$ characteristic polynomial $\lambda^{m+1} - (1 + \sum a_k + \omega)\lambda^m + (\sum a_k)\lambda^{m-1} - \cdots = 0$. Re-writing the forward sum as a PV operator on the state via the VAR companion matrix $\Phi$, this normalises so that **the coefficient on $\mathrm{PV}(\Delta y^*)$ in the estimated regression is structurally = +1** (Lemoine et al. 2019, §3, Eqs 7–8; reproduced as wp1044 §3.2). This coefficient-of-+1 restriction is the testable structural restriction of the PAC framework: if the estimated coefficient diverges from +1 (or, worse, takes the wrong sign), the underlying agent optimisation is rejected and the equation becomes reduced-form.

For an IRF / counterfactual / policy-analysis model (which AUSPAC is), the coefficient-of-+1 restriction matters for three reasons: (i) the IRFs through the expectation channel are mechanically wrong if coef ≠ +1; (ii) the Lucas critique then applies to the equation (the estimated relationship becomes policy-regime dependent); (iii) there is no balanced-growth-path consistency in steady state (the variable doesn't track its target's long-run growth rate). The Phase L2 partial replication tested this restriction explicitly on AU data for all 5 PAC blocks. **Four of five blocks pass** (VA-price, employment, consumption, housing inv — see §4.3–§4.6.1 for per-block coefficient comparisons against wp1044 Tables 3.3.3 / 3.4.9 / 3.5.2 / 3.5.7). **One block fails on every variant tested** (business investment — see §4.6.2 + §5.3 + Appendix G); for that block the paper adopts the **Option 1 hybrid calibration** documented in §3.6. The single-equation re-estimations on the *non-mining* business-investment series (the ex-mining GFCF reconstruction) reject the strict-PAC restriction as well, confirming the rejection is not an aggregation artefact (§4.6.2).

Under VAR-based expectations, the infinite sum collapses to $k_0 Z_{t-1}$ where $k_0$ is the h-vector computed from the var_model companion matrix. Dynare's `pac_expectation()` command automates this computation in the production model. The Phase L2 iterative-OLS pipeline (§3.5) implements the same PV operator in MATLAB for stand-alone block-by-block estimation.

### Table 3.5: PAC equation specifications (LIVE blocks)

| Equation | Order m | AR lags | Discount beta | Discounted gap | Status |
|----------|---------|---------|---------------|----------------|--------|
| VA price (non-mining clone `pac_pQ_nm`) | 1 | 1 | 0.98 | $\hat{y}^{nm}$ | LIVE |
| Consumption (`pac_c`) | 1 | 1 | 0.98 | $\hat{y}^{au}$ (combination) | LIVE |
| Business inv (non-mining clone `pac_ib_nm`) | 2 | 2 | 0.98 | $\hat{y}^{nm}$ | LIVE |
| Household inv (`pac_ih`) | 2 | 2 | 0.98 | $\hat{y}^{au}$ (combination) | LIVE |
| Employment (non-mining clone `pac_n_nm`) | 4 | 4 | 0.98 | $\hat{y}^{nm}$ | LIVE |

The three aggregate single-sector factor-demand blocks (`pac_pQ`/`pac_n`/`pac_ib`) are retired into sector composites (§3.5); the corresponding aggregate levels are reconstructed as fixed-weight blends of the non-mining clone and the mining leg. The household consumption and housing-investment blocks remain aggregate (households consume and build regardless of the producing sector) and discount the combination gap $\hat{y}^{au}$.

### 3.4 Expectation architecture (Phase T policy-function workflow)

The current production model uses a **single-regime, closed-form policy-function** workflow following FR-BDF wp1044 §3.2.3 (Dubois et al. 2026) and the Adjemian/Brayton/Zimic semi-structural-Dynare pattern. For each PAC block, Dynare's `pac.print()` is run on a per-block aux file to obtain a closed-form expansion of `pac_expectation()` as a linear combination of the model state variables (the `h_pac_*` coefficient set). `cherrypick()` extracts simulation-ready equations and `aggregate()` composes them with the structural identities into the production `au_pac.mod`. Forward-looking objects $pv_i$, $pv_{u,gap}$, $pv_{yh}$, $pv_{r,lh,gap}$, $pv_{i,uip}$ enter as recursive constraints in the structural identity layer rather than as part of the PAC expansion. This replaces a previous three-regime workflow (VAR / Hybrid / MCE) that ran the same model under alternative `pac_expectation()` settings; the historical comparison artefacts retained for paper §7.2 figures (`saved_irfs_{var,hybrid,mce}.mat`) come from that earlier workflow and are kept as a documentation of the architectural evolution.

When the P3.6 split landed, all five LIVE belief VARs were re-printed under the two-gap structure and the resulting h-vectors written back into the production model: each `pac_expectation_*` row that previously loaded $\hat{y}^{au}_{t-1}$ now loads the pair $\hat{y}^{nm}_{t-1}$ and $\hat{q}^{m,gap}_{t-1}$ with the regenerated split coefficients (e.g. `au_pac.mod:1424` carries both `h_pac_pQ_nm_var_yhat_nm_lag_1` and `h_pac_pQ_nm_var_q_m_gap_lag_1`).

#### The FR-BDF pricing port left the belief layer untouched

A point worth stating explicitly for the redraft: the subsequent FR-BDF pricing port (the eight two-step Engle-Granger deflator ECMs of §4) made **no change to the PAC belief layer**. The deflator system is wired off the gap manifold onto FX-bearing price-level accumulators and feeds the PAC equations only through the structural identity layer, not through the companion matrix. The one pricing block that *touches* a PAC host equation — the VA-price↔real-RER closure (P-F) — was deliberately specified as a **backward error-correction term** in *both lags*,

$$\Delta pQ^{nm}_t \;\mathrel{+}=\; \theta_{rer}\big(pcm^{aud}_{t-1} - pQ^{nm}_{t-1}\big),\qquad \theta_{rer}=0.0067\ (t=5.0),$$

so that it introduces no contemporaneous feedback and, critically, **bypasses the `piQ_hat` target projection and the belief VAR entirely** (`au_pac.mod:1043–1049`). Because the term sits outside the discounted-sum expectation, it triggers **no h-vector regeneration**: the closed-form PAC expansions printed under the P3.6 belief remained valid verbatim through the pricing port, and BK satisfaction (`n_exp=5`, `max|eig|=1.08726`) was preserved. This was the low-risk way to obtain the FR-BDF "the level of the real exchange rate pins the domestic VA-price level in the long run" closure without re-opening the belief layer.

### 3.5 Iterative OLS estimation pipeline (Phase L2)

The Phase L2 partial replication (described in [`L2_REPLICATION_REPORT.md`](../L2_REPLICATION_REPORT.md)) implements a stand-alone, block-by-block iterative-OLS estimator of the wp1044 PAC equations, used both as a methodology audit of the Dynare PAC machinery and as a source of structurally interpretable AU coefficients that feed into the per-block coefficient tables in §4. The earlier `data/estimate_all_pac_iterative.m` shortcut shared a single 9-variable VAR across all five blocks and used HP-gap proxies for the wp1044 structural targets; the gap catalogue is in [`PAC_EQUATIONS_AUDIT.md`](../PAC_EQUATIONS_AUDIT.md). The Phase L2 pipeline closes those gaps.

**Six-step pipeline** (`data/estimate_pac_<block>.m` for `<block>` ∈ {`va_price`, `employment`, `consumption`, `housing_inv`, `business_inv`}):

1. **Block-specific auxiliary VAR**. For each PAC block, build a block-specific VAR(1) on the wp1044 Tables 3.3.4 / 3.4.10 / 3.5.3 / 3.5.8 / 3.5.14 state vectors (6–9 variables per block; see Table 3.6 below). Estimate $\Phi$ by lag-1 OLS on the AU sample (`data/pac_helpers/build_block_var.m`).

2. **Initial coefficient seed**. Seed $\beta_0, \beta_1, \ldots, \omega$ at the wp1044 reference values from Tables 3.3.3 / 3.4.9 / 3.5.2 / 3.5.7 / 3.5.13. Calibrate $\omega$ to wp1044 (not free-estimated). Calibrate $\sigma_{\mathrm{CES}} = 0.5366$ from the AU labour-FOC supply block (§4.2.3).

3. **Solve for χ from the exact characteristic polynomial**. Given the current $(\beta_1, \ldots, \beta_{\mathrm{depth}}, \omega)$, solve the depth-$m$ polynomial $\lambda^{m+1} - (1 + \sum_k \beta_k + \omega)\lambda^m + (\sum_k \beta_k)\lambda^{m-1} - \cdots = 0$ for the smallest stable root $\chi$ (`data/pac_helpers/solve_pac_chi_exact.m`). For depth 1 this matches the simplification $\chi = \Sigma\beta + \omega$ used in the pre-Phase-L2 builder; for depth $\geq 2$ the exact solver is needed (employment depth 3, business inv depth 2).

4. **Compute PV operator on the VAR state**. Form $PV_z = (I - \chi \Phi)^{-1} \chi \Phi$ (`data/pac_helpers/compute_pv_term.m`). For each PV regressor in the wp1044 equation, the corresponding row $e^{X'} PV_z$ gives the closed-form linear combination of lagged states that the agent's discounted-sum expectation collapses to under VAR-based expectations.

5. **OLS on the PV-residualised LHS**. Subtract the structural PV terms (each at coefficient = +1 per wp1044, or at $-\sigma$ for user-cost PV terms in the business-inv equation; subtract the derived growth-neutrality coefficient $(1 - \sum_k \beta_k - \omega) \cdot \Delta\bar{y}_{t-1}$) from the LHS, then OLS for the free coefficients $\beta_0, \beta_1, \ldots$ and the COVID/period dummies. Use classical OLS standard errors (`data/pac_helpers/ols_with_se.m`); damping factor $\alpha = 0.5$ and parameter clamps $\beta_k \in [-1, +1]$ to prevent iteration divergence.

6. **Iterate to convergence**. Re-compute $\chi$ from the updated $\beta$'s, re-compute the PV operator, re-fit OLS. Convergence criterion $\|\beta^{(k)} - \beta^{(k-1)}\|_\infty < 10^{-4}$. All 4 fitting blocks converged in 3–21 iterations; the business-inv block converged numerically but with coefficients hitting the clamps (the deeper rejection signal documented in §4.6.2 and Appendix G).

Outputs per block: `data/pac_blocks/results_<block>.{mat,txt}` containing $\hat\beta, \hat{\sigma}_\beta, \hat\chi, R^2, N$, the active VAR state names, and a comparison row against the wp1044 reference values. The per-block `.txt` artefacts are the source-of-truth for every coefficient quoted in Tables 4.3.2 / 4.4.4 / 4.5.2 / 4.6.1.x / 4.6.2.

### Table 3.6: Block-specific VAR states used in Phase L2

| Block | wp1044 reference | State vector (AU L2 implementation) | nstate |
|---|---|---|---|
| VA-price (Eq 16) | Table 3.3.4 | [ŷ, ĩ_gap, π̃_Q_gap, ŷ_us, π̃_us, û, π̃_w_eff, π̄_Q_bar] | 8 |
| Employment (Eq 30) | Table 3.4.10 | [ŷ, ĩ_gap, π̃_Q_gap, ŷ_us, π̃_us, n̂_S] | 6 |
| Consumption (Eq 35) | Table 3.5.3 | [ŷ, ĩ_gap, π̃_gap, ŷ_us, π̃_us, ŷ_H_gap, Δw_eff, û] + 8 same-vector lag-1 stacks | 16 (with lags) |
| Housing inv (Eq 37) | Table 3.5.8 | [ŷ, ĩ_gap, π̃_Q_gap, ŷ_us, π̃_us, p̂_SH−p̂_IH gap, ŷ_H_gap] | 7 |
| Business inv (Eq 46) | Table 3.5.14 | [ŷ, ĩ_gap, π̃_Q_gap, ŷ_us, π̃_us, q̂, r̂_KB] | 7 |

The "ŷ" entry above is the standalone Phase-L2 estimation gap (an HP/observable output-gap proxy); in the production model it is the two-gap belief of §3.2 — the clones load $\hat{y}^{nm}$, the household blocks the combination $\hat{y}^{au}$. Each block's auxiliary equations (wp1044 Eqs 17, 31, 33, 36, 45) project the structural target onto these states. Where AU data does not have direct observables for wp1044 state components (notably the wp1044 EA-foreign block — replaced with US — and wp1044's wage-Phillips Eq 18 + Okun Eq 19 aux structure — proxied by `π̃_w_eff`), the AU state vector substitutes the closest direct AU observable; these substitutions are documented in `PAC_EQUATIONS_AUDIT.md` per block.

### 3.6 Hybrid calibration: when local data doesn't identify

For four of five PAC blocks (§4.3–§4.6.1), the Phase L2 iterative-OLS pipeline of §3.5 produces structurally interpretable coefficients on AU data: the PAC expectation coefficient is structurally imposed at +1 per the FOC derivation, and the free coefficients $\beta_0, \beta_1, \ldots$ converge to values that are economically signed, statistically significant, and (in the case of the consumption $\beta_0$) quantitatively close to wp1044's French estimate. The model is then used as-estimated: the AU L2 coefficients enter the production `au_pac.mod` as calibration starting values, are refined in §6.4's Bayesian full-system estimation, and produce IRFs in §7.

For the fifth block (business investment), the same pipeline produces a structural rejection. The full diagnostic is in §4.6.2 and Appendix G; the summary is: 11 specification variants tested, none deliver R² > 0 on raw `dln_ib` under strict-PAC (coef=+1) constraints, and when PV terms are free-estimated the lead PV(Δq̂) coefficient comes out at −5.03 instead of +1. This is not a finite-sample noise issue: the coefficient mismatch is order-of-magnitude, persists across spec changes including replacing the target variable (q → terms-of-trade-augmented q_AU) and lag-structure changes, and is documented at length in [`PAC_BI_AU_EXPLORATION.md`](../PAC_BI_AU_EXPLORATION.md). The same rejection holds when the equation is re-estimated on the *non-mining* (ex-mining GFCF) investment series, ruling out aggregation across the rate-insensitive mining capex as the cause. Three non-exclusive hypotheses for *why* AU BI rejects the wp1044 PAC restriction are catalogued in §5.3.

**Decision rule** (small-open-economy modelling tradition): when local data does not identify the deep parameters of a single block and the production model's purpose is IRF / counterfactual / policy analysis (rather than nowcasting/forecasting that single series), it is standard to **import the deep parameters from a larger or better-identified economy** and let the country-specific dynamics enter through the rest of the model. Concretely for AUSPAC: the BI block's six deep parameters $(\beta_0, \beta_1, \beta_2, \beta_3, \omega, \sigma_{\mathrm{CES}})$ are set to their wp1044 Table 3.5.13 values; the wp1044 PAC structural form (coef = +1 on PV(Δq̂) + PV(Δq̄), coef = $-\sigma$ on PV(Δlog r̂_KB) + PV(Δlog r̄_KB)) is preserved in the simulation; AU-specific dynamics enter the BI block through (i) the AU-driven E-SAT VAR state that propagates into BI's PAC expectation, (ii) the other 4 PAC blocks' AU-estimated dynamics that feed BI via the GDP identity / demand block, (iii) AU-sized shocks (`stderr eps_ib = 2.7211` AU-estimated), and (iv) AU-specific commodity and mining-cycle shocks that flow through trade and the deflator block — and, post-split, through the separately-estimated mining-investment ECM (§2), so that the rate-insensitive mining-capex cycle is no longer forced through the imported non-mining BI parameters.

**Pros and cons**:

- *Pros*: Strict PAC preserved; IRFs through the BI expectation channel are structurally correct (coefficient = +1 on PV terms); Lucas-critique-immune in counterfactual analysis; defensible cross-country tradition (the small-open-economy literature, e.g. the BoC MUSE and BoE LENS papers, also import parameters from large-country reference models when local data doesn't identify).
- *Cons*: BI dynamics in the AU model are imported, not estimated; AU mining-cycle dynamics are not directly captured in the *non-mining* BI block's own coefficients (they enter via the dedicated mining-investment ECM and the E-SAT VAR's response to commodity shocks); the model fits AU history less well on `dln_ib` than a free-OLS reduced form would (the diagnostic free-OLS reduced form is preserved in `data/pac_blocks/estimate_pac_business_inv_au_v3.m` Variant A and gives R² = 0.53; it is **not** used in the production model, but is available for historical-decomposition exercises).

**Disclosure**: the Bayesian estimation file `au_pac_bayesian.mod` removes the six BI parameters from `estimated_params`, treating them as calibrated. The other four PAC blocks remain in `estimated_params` and are refined from their AU L2 starting values through the joint posterior. This is the design adopted for the production paper, the IRFs in §7, and the cross-block findings in §5.
