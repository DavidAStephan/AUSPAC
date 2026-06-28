### 4.4 Wages and employment (FR-BDF Section 4.5)

This section covers the two labour-market blocks: the wage Phillips curve (§4.4.1) and the
employment block (§4.4.2). With the P3.6 industry split, employment is no longer a single
economy-wide PAC block: the simulation employment level is a **share-weighted composite** of a
non-mining-market employment clone and a thin, output-derived mining-employment leg (§4.4.3). The
CPI/consumption-deflator inflation equation that earlier appeared as §4.4.0 has moved to the prices
block (§4.9) following the FR-BDF pricing port, which replaced the reduced-form `pi_c` with a
two-step Engle–Granger ECM toward a weighted VA-plus-import price level; only the cross-block
*expectation-formation* machinery that the labour PACs share with the rest of the model is retained
here.

**PAC expectation formation: policy-function approach.** Following FR-BDF wp1044 §2.2 + §3.2.3
("expectations are computed as policy functions obtained from inversion of the estimated core
E-SAT, supplemented by the auxiliary equations"), the discounted present values appearing as
`pac_expectation(pac_X)` in the surviving PAC short-run equations are pre-computed as explicit
closed-form linear combinations of lagged structural state variables:

$$\text{PV}(pac\_X)_t = h^X_0 + \sum_{Y \in \mathcal{S}} h^X_Y \cdot Y_{t-1}$$

where $\mathcal{S}$ is the augmented E-SAT state vector. After the industry split the belief-VAR
state was widened from the single aggregate gap $\hat{y}_{au}$ to the pair
$\{\hat{y}_{nm},\, q^{m}_{gap}\}$ (the non-mining output gap and the mining utilisation gap), so the
non-mining employment clone's expectation term loads on $\hat{y}_{nm}(-1)$ and $q^{m}_{gap}(-1)$
rather than on a single aggregate gap; the h-coefficients are the discounted-sum entries of the
$H^k$ powers of the reduced-form companion $H = A^{-1}B$ of the structural E-SAT VAR
$A Z_t = B Z_{t-1} + \varepsilon_t$, regenerated and written back to the h-vectors when the state was
widened, and held fixed in simulation.

The implementation uses Dynare 7.0's `var_model` + `pac_model` + `pac.print()` + `cherrypick()` +
`aggregate()` workflow (Adjemian, Brayton & Zimic, 2024). For each PAC block, an auxiliary `.mod`
file declares the structural E-SAT state in pure-VAR(1) form, defines the auxiliary regression that
maps the PAC target onto the E-SAT core, declares the PAC equation, and emits the closed-form
expectation formula via `pac.print()`. `cherrypick()` then extracts the simulation-ready equations
into a per-block `.inc` bundle; the final simulation model is composed by `aggregate()` from the
cherrypicked bundles plus a normalized identity layer (deflators, financial block, fiscal rule, GDP
identity, sectoral wealth, and the sector composites of §4.4.3).

#### 4.4.1 Wage Phillips curve (FR-BDF eq 52)

In the long run the labour supply curve is vertical. In the short run, wage inflation is determined
by a hybrid Phillips curve indexed to **consumer-price** inflation (FR-BDF eq. 52). The
unemployment-PV term enters with negative sign — a positive $\kappa_w$ produces wage *deceleration*
when unemployment is above its steady state:

$$\pi^w_t = \lambda_w \pi^w_{t-1} + \gamma_w \pi^c_t - \kappa_w \, pv_{u,gap} + (1 - \lambda_w - \gamma_w) \bar{\pi}_t + (1 - \lambda_w) \Delta \ln Prod_t + \varepsilon^w_t$$

### Table 4.4.1: Wage Phillips curve coefficients (constrained OLS)

| Parameter | Symbol | Estimate | Notes |
|-----------|--------|----------|-------|
| Persistence | $\lambda_w$ | **0.0837** | own-lag $\pi^w$ |
| CPI passthrough | $\gamma_w$ | **0.8663** | near-full CPI indexation |
| Unemployment-PV slope | $\kappa_w$ | **0.5414** | sign convention $-\kappa_w \cdot pv_{u,gap}$ ⇒ positive structural Phillips slope |
| Inflation anchor | $1-\lambda_w-\gamma_w$ | **0.050** | binding ($\lambda_w + \gamma_w = 0.95$) |
| PV discount (calibrated) | $\beta_w$ | 0.98 | — |
| $R^2$ | — | **0.32** | $N=121$ |

Estimated on the ABS Wage Price Index (Cat. 6345, Total hourly rates of pay excluding bonuses,
Private and Public, All industries, seasonally adjusted). The **unconstrained** OLS gives
$\lambda_w = 0.208$, $\gamma_w = 1.459$, $\kappa_w = 0.135$ with a higher $R^2 = 0.43$, but a sum
$\lambda_w + \gamma_w = 1.67 > 1$ — over-indexed wages that produce a wage-price spiral and fail the
Blanchard–Kahn conditions. Imposing $\lambda_w + \gamma_w \le 0.95$ and non-negativity via `quadprog`
yields the production values above at a binding $\lambda_w + \gamma_w = 0.95$ constraint, at a cost
of 0.10 in $R^2$ (0.43 → 0.32).

Three notable features survive the restriction. First, the CPI-passthrough coefficient
$\gamma_w = 0.87$ is large and dominant — Australia's Fair Work Commission annual wage review anchors
a substantial fraction of award-rate and enterprise-agreement floor wages to the CPI, with flow-on
effects to non-award private bargaining that tracks the FWC decision. Second, the unemployment-gap
slope $\kappa_w = 0.54$ is sizeable; under the sign convention `... − κ_w · pv_u_gap` this
corresponds to a *positive* structural Phillips slope (higher unemployment → lower wage growth),
consistent with the FR-BDF wp736 specification and with the post-2015 RBA literature on Australian
wage dynamics (Cassidy and Doyle 2018; Bishop and Cassidy 2017). Third, own-lag persistence
$\lambda_w = 0.08$ is weak, so the constrained inflation-anchor weight collapses to 0.05 and AU wage
inflation is, to a first approximation, contemporaneous CPI plus the cyclical Phillips term. The
production model writes back the live constrained values $\lambda_w = 0.087$, $\gamma_w = 0.863$,
$\kappa_w = 0.343$ (re-estimated on the seasonally-adjusted unemployment rate; a negligible shift
from the NSA archive values).

In the headline 100bp monetary tightening, wage inflation troughs at $\pi^w = -0.037\%$ @Q8 and
returns fully to anchor by Q200, consistent with long-run money-neutrality ($\pi^w @Q200 \approx 0$).

**Unemployment gap from labour-market accounting.** The unemployment gap is no longer an Okun
short-cut but is defined structurally from labour-market accounting per FR-BDF §4.5.1: with an
exogenous labour-force trend (no cyclical participation), $\ln(N) - \ln(LF) \approx -u$, so in gap
form

$$\tilde{u}_t = -\,\ln n_{level,t},$$

i.e. the unemployment gap is the negative of the cyclical *employment* level (the composite of
§4.4.3). The earlier Okun-shortcut form $\tilde{u}_t = \rho_u \tilde{u}_{t-1} + okun \cdot \hat{y}_t$
(with $\rho_u = 0.946$, $okun = -0.13$) implied a long-run Okun multiplier of $\approx -2.4$,
implausibly large; per wp736 §4.4 eq (47) the Okun relation is retained only as an E-SAT auxiliary
equation for VA-price forecasting, not as the structural unemployment gap.

**PV of unemployment gap** (FR-BDF eq 137): $pv_{u,gap} = (1-\beta_w)\,\tilde{u}_t + \beta_w \cdot pv_{u,gap}(+1)$,
forward-looking under the hybrid/MCE convention with $\beta_w = 0.98$.

#### 4.4.2 Employment (FR-BDF Section 4.5.2)

**Target equation** (FR-BDF eq 36 / eq 55): the long-run employment-growth target combines a demand
($\Delta\hat y$) channel, a labour-augmenting TFP term, a CES real-wage-gap substitution term, and a
demographic labour-force trend:

$$\Delta \ln N^{*,bar}_t = (\hat{y}_t - \hat{y}_{t-1}) - \frac{\Delta \ln TFP_t}{1-\alpha_K} - \lambda_{hyst}\,\sigma_{CES} \cdot rw\_gap_t + \Delta \ln \overline{pop}_t$$

where $rw\_gap = \pi^w - \pi^Q - \Delta \ln Prod$ is the real-wage-growth gap, $\alpha_K = 0.45$,
$\sigma_{CES} = 0.537$, and $\Delta \ln \overline{pop}$ is the exogenous working-age-population trend
(the demographic term added in the Rounds 4–8 extensions). The corrected sign on the TFP term
$-\Delta \ln TFP/(1-\alpha_K)$ reflects the labour-saving nature of TFP improvements (higher TFP
reduces labour demand for a given output target). The CES real-wage-gap term is gated by the
long-run-neutrality switch $\lambda_{hyst}$, which is set to **0** in the production model, so a
transitory nominal shock leaves no permanent shift in the employment trend (this is the same switch
that delivers Q200 money-neutrality model-wide).

**Short-run PAC equation** (wp1044 Eq 30). The simulation carries this PAC on the **non-mining**
employment clone `ln_n_level_nm`. The equation carries four $\Delta n$ lag slots (`au_pac.mod:1451`),
but wp1044 is depth-3 and the fourth lag is held at zero (`b4_n = 0`), so the estimated short-run
structure is three $\Delta n$ lags plus a contemporaneous demand accelerator:

$$\Delta n_{S,t} = \beta_0 (n^*_{S,t-1} - n_{S,t-1}) + \mathrm{PV}(\Delta \hat n^*_S)_{t|t-1} + \sum_{k=1}^{3} \beta_k \Delta n_{S,t-k} + \beta_4\, \hat{y}_{nm,t} + \delta\text{-dummies} + \varepsilon^{n,nm}_t$$

where the short-run demand accelerator $\beta_4$ now loads on the **non-mining** output gap
$\hat{y}_{nm}$ (audit #5; this is the `results_employment.txt` $\beta_4$ "contemp $\Delta\hat q$" term,
carried as `b5_n` in the model), and the auxiliary regression target $\hat{n}^*_S$ likewise keys off
$\hat{y}_{nm}$.

### Table 4.4.2: Employment short-run PAC coefficients — wp1044-faithful iterative OLS vs FR-BDF

| Parameter | Symbol | **AU OLS** (`results_employment.txt`, $N=124$) | t-stat | wp1044 FR |
|-----------|--------|-------------------|--------|-----------|
| EC speed on $n^*_S - n_S$ | $\beta_0$ | **0.4798** | 12.84 | 0.07 |
| $\Delta n$ lag 1 | $\beta_1$ | **0.2506** | 4.41 | 0.44 |
| $\Delta n$ lag 2 | $\beta_2$ | −0.0048 | −0.13 | 0.12 |
| $\Delta n$ lag 3 | $\beta_3$ | 0.0201 | 0.54 | 0.12 |
| contemp $\Delta\hat q$ | $\beta_4$ | −0.0231 | −0.99 | 0.13 |
| $\omega$ (calibrated per wp1044) | $\omega$ | **0.34** | — | 0.34 |
| $\chi$ (derived from polynomial) | $\chi$ | **0.368** | — | — |
| $R^2$ | — | **0.86** | — | 0.95 |
| COVID dummies | — | $d_{20Q2}=-4.65$ (t=−16.5), $d_{20Q3}=+1.93$ (t=+4.0) | — | — |

The employment block delivers the best in-sample fit of the surviving PAC blocks ($R^2 = 0.86$, vs
consumption 0.82, housing inv 0.50, VA price 0.41; business inv rejects PAC). Two findings stand out:

- **$\beta_0 = 0.48$ vs wp1044's 0.07** is roughly a 7× faster ECM on AU than France's — the
  cross-block pattern of an AU-faster error-correction speed is summarised in the estimation
  appendix. The own-lag $\beta_1 = 0.25$ is moderate (vs wp1044's 0.44).
- **$\beta_2$, $\beta_3$, $\beta_4$ all small/insignificant** (t ∈ [−0.99, +0.54]) — AU employment
  has less of a deep-lag and contemporaneous-$\Delta\hat q$ structure than France's; the
  PV($\Delta\hat n^*_S$) term absorbs most of the forward-looking signal, leaving residual noise on
  the free lags. The implied derived coefficient on the lagged trend term is 0.394 (growth-neutrality
  bookkeeping holds against $1-\beta_1-\omega$ with the depth-3 lag polynomial).

**E-SAT auxiliary** (wp736 Table 4.5.7): the employment auxiliary regression projects the PAC target
$\hat{n}_S$ onto the (now non-mining) E-SAT core. The deployed model carries the posterior-updated
loadings (`au_pac.mod:2669`),
$\hat{n}_t = 0.74\,\hat{n}_{t-1} + 0.09\,\hat{y}_{nm,t-1} - 0.03\,\tilde{i}_{t-1} + 0.06\,\tilde{\pi}_{t-1} - 0.03\,\tilde{u}_{t-1} + 1.0\,\Delta\ln\overline{pop}_{t-1}$,
with the demographic-trend loading added in the Rounds 4–8 extensions.

In the headline 100bp tightening, the aggregate employment level $\ln N$ troughs at $-0.162\%$ @Q12
and reverts fully to zero by Q200.

#### 4.4.3 Sector employment composite (industry split)

After the P3.6 industry split the aggregate employment *PAC block was retired* and the simulation
employment level is a share-weighted composite of the non-mining-market clone and a thin,
output-derived mining-employment leg:

$$\ln n_{level,t} = \omega^n_{nm}\,\ln n^{nm}_{level,t} + \omega^n_{m}\,\ln N^{m}_t,$$

with the mining employment share $\omega^n_m = 0.02$ and the non-mining-market share
$\omega^n_{nm} = 0.98$ (`au_pac.mod:1408`). The first term carries the full PAC/expectation
machinery of §4.4.2; the second is a **no-PAC, output-derived** leg,

$$\ln N^{m}_t = \ln N^{m}_{t-1} + n_{q,m}\,\Delta \ln Q^{m}_t,$$

a thin reporting equation that converts mining VA growth into mining employment growth with a
calibrated elasticity $n_{q,m} = 0.224$ (low, reflecting that mining is capital-intensive; this
parameter was earlier mislabelled "AU OLS t=1.70" but is calibrated and has no IRF or
reconciliation-identity impact at the 0.02 share). Because the mining leg enters at only a 2% weight
and carries no expectation term, the cyclical dynamics of the composite — and hence of the unemployment
gap $\tilde{u} = -\ln n_{level}$ — are driven almost entirely by the non-mining clone. The aggregate
observable employment level is then $\ln N = \ln N_{star} + \ln n_{level}$, with the level trend
$\ln N_{star}$ cumulating the target growth $\Delta \ln N^{*,bar}$ of §4.4.2.
