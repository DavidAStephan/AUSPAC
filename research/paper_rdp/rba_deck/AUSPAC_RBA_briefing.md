---
title: "AU-PAC"
subtitle: "A semi-structural, multi-industry macro model of Australia — design, structure, and properties"
author: "David Stephan"
date: "July 2026"
institute: "Briefing for colleagues at the Reserve Bank of Australia"
---

<!-- WITHDRAWN 2026-10-09 (row DB6.2, register §1.-777): describes the frozen feature reference, not the model of record; see README.md -->


# Roadmap

## What this briefing covers

1. **Model design & the PAC idea** — what AU-PAC is, and the polynomial-adjustment-cost engine at its core
2. **The five-way industry split** — why we disaggregate, and how the blocks re-aggregate
3. **Key behavioural equations** — supply, labour, demand, policy, external
4. **Model properties** — impulse responses and what they tell us

::: notes
Aimed at a technical RBA audience already fluent in MARTIN-style semi-structural modelling. Lineage: FR-BDF (Banque de France), ECB-BASE, ECB-MC.
:::

# Part I — Model design & the PAC idea

## AU-PAC at a glance

- **Class & lineage** — a *semi-structural* macro model of Australia in the **FR-BDF tradition** (Lemoine et al. 2019), with the expectations design of **ECB-BASE** and the consumption/wealth arc of **ECB-MC**. Theory-imposed long-run targets + PAC short-run dynamics + an explicit expectations satellite.
- **Scale** — **405 endogenous variables · 92 structural shocks · 668 parameters**.
- **Defining feature** — a **five-way gross-value-added supply partition** (mining, non-mining market, non-market/public, dwellings, agriculture) with the aggregate output gap closed as a *production/demand residual*.
- **Solver** — Dynare 7.0 / MATLAB R2026a. **No numerical steady-state solve**: the steady state is closed-form, and growth- & money-neutrality hold *by construction*.
- **Estimation** — **equation-by-equation OLS** (single-equation, iterative/constrained), following FR-BDF; the belief-VAR satellite is a Normal–inverse-Wishart SUR (Gibbs, Minnesota priors).

## Design philosophy

- **Pure-gap / de-drift system.** Every variable is either a *stationary deviation* (zero at steady state) or a *trending $I(1)$ level* with a de-trended companion. Neutrality is mechanical, not estimated ($\lambda_{\text{hyst}}=0$).
- **A disciplined three-tier coefficient policy:**
  - **Impose** — long-run cointegrating weights and the "+1" PAC restriction (theory).
  - **Estimate** — adjustment speeds and short-run dynamics, on Australian data.
  - **Calibrate** — *only* where AU data cannot identify a parameter.
- **Faithfulness over convenience.** The production default runs *backward-looking* VAR expectations (as ECB-BASE does), even though the model is fully capable of model-consistent expectations — so that policy IRFs are not an artefact of a forward-solver choice.

## The PAC idea — economic intuition

Agents minimise a discounted quadratic loss that penalises **both** deviations from a forward-looking target **and** up to $m$ *differences* of the decision variable:

$$C_t=\sum_{i=0}^{\infty}\beta^{i}\Big[\big(y_{t+i}-y^{\star}_{t+i}\big)^2+\sum_{k=1}^{m}b_k\big((1-L)^k y_{t+i}\big)^2\Big]$$

- Penalising **higher-order differences** — not just the level change — means agents dislike changing the *rate* of adjustment, not only its *level*.
- This delivers **richer, multi-lag dynamics** than a simple partial-adjustment / single-quadratic setup (which collapses to one lag).
- The order $m$ is block-specific: $m=1$ for prices & consumption, $m=2$ for investment, $m=4$ for employment.

## PAC — from cost to estimating equation {.eqwide}

The first-order condition is an **error-correction equation** with AR lags and a **discounted sum of expected future target changes**:

$$\Delta y_t = a_0\underbrace{\big(y^{\star}_{t-1}-y_{t-1}\big)}_{\text{error correction}}+ \sum_{k=1}^{m-1}a_k\,\Delta y_{t-k}+ \underbrace{\sum_{i=0}^{\infty}d_i\,\Delta y^{\star}_{t+i}}_{\text{forward target changes}}$$

- The forward weights are **derived, not estimated**: $d_i=\dfrac{c_y}{c_y+c_\Delta}\,\chi^{\,i}$, where $\chi$ is the smallest stable root of the depth-$m$ cost polynomial.
- Re-written through a present-value operator, the coefficient on $\mathrm{PV}(\Delta y^{\star})$ is **structurally $+1$**.

## The "+1" restriction is *imposed* — by design

- FR-BDF and the ECB models **impose** the unit forward-restriction; the forcing term carries *no free scalar*. Rationale: expectation-channel IRFs are the object of interest and are mechanically wrong at a coefficient $\neq 1$; a freely-fitted weight is not policy-invariant (Lucas critique); only the unit restriction is consistent with balanced growth.
- **On AU data, a free forward coefficient does *not* land on 1.** The well-identified VA-price and employment blocks estimate a forward weight **above one** — a symptom of *generated-regressor bias* (the PV term is itself a first-stage VAR construct). So the restriction is imposed on structural grounds, not inferred.
- **Business investment fails PAC identification outright** on AU data → its deep parameters are imported from the better-identified French model (wp1044), preserving the +1 form. *(more in Part III)*

## Expectations: one model, three regimes

Selected by a single compile-time switch; the *same* `.mod` file solves under all three.

| Regime | Real-side PVs & PAC | Financial PVs | $\max\lvert\text{eig}\rvert$ | Status |
|---|---|---|---|---|
| **VAR** (0) | backward VAR | backward VAR | 1.000 | **Production default** |
| **HYBRID** (2) | backward VAR | model-consistent | 1.088 | BK-default gate |
| **Full MCE** (1) | model-consistent | model-consistent | 2.058 | Bounded, determinate |

- **Headline finding:** forward jumpers *amplify* monetary transmission — the 100 bp output-gap trough deepens **VAR $-0.339\%$ → MCE $-0.378\%$ → HYBRID $-0.386\%$** — and it is the **financial** forward jumpers (term structure, UIP, mortgage rate), not the real-side ones, that do the deepening.

# Part II — The five-way industry split

## Why disaggregate — Australia-specific structure

::: columns
:::: {.column width="52%"}
- **Mining is structurally *unlike* the rest** — ~80% foreign-owned, import-heavy capex, near-insensitive to domestic rates, a price-taker on world markets. Treating it as one more CES branch produced *sign errors* in exactly the commodity scenarios the model exists to run.
- **Dutch disease is a relative-price phenomenon**, not an output loss — a permanent commodity-price rise is a permanent real *appreciation* (a trend), not a stationary-gap event.
- **Non-market / public services are acyclical & demand-determined.**
- **Dwellings** are a quasi-industry producing imputed rent.
- **Agriculture** is weather-driven — kept *out* of the cyclical monetary gap.
::::
:::: {.column width="48%"}
![](assets/industry_shares.png)
::::
:::

## The five value-added blocks

| Block | VA weight | What makes it distinctive |
|---|---:|---|
| **Non-mining market** (ex-agriculture) | **0.583** | The *only* block carrying the full FR-BDF engine: CES + factor-demand FOC + PAC core |
| **Non-market / public** | **0.185** | Demand-determined (human-use-cost style); near-acyclical |
| **Mining** | **0.118** | Thin, rate-insensitive *supply* chain; forward-PAC capex on a commodity cash-flow target |
| **Dwellings** | **0.093** | "Production-of-Rent" capacity; capital elasticity $\kappa_{qh}\approx 1$ |
| **Agriculture** | **0.021** | AR(1) weather gap; no output/rate/price loading |

Weights are **calibrated** from the ABS input-output tables (5209.0, cross-checked against 5206.0 industry GVA); $\;\Sigma\,w=1$.

## Aggregation & neutrality {.eqwide}

Headline real GDP is the VA-weighted sum over the five branches, plus the non-mining residual gap and inventories:

$$\ln Q_t = w_m \ln Q^m_t + \big(w_{nm}\ln Q\!N^{nm}_t + \widetilde y^{\,nm}_t\big) + w_{nmk}\ln Q^{nmk}_t + w_{dw}\ln Q^{dw}_t + iv\_gap_t + w_{ag}\ln Q^{ag}_t$$

- The aggregate **output gap is a residual**: $\;\hat y^{au}_t=\ln Q_t-\ln Q^N_t\;$ (the "F2 flip") — realised, not its own random walk.
- **Potential** is built bottom-up: $\Delta\ln Q^{*}_t=\sum_j w_j\,\Delta\ln Q^{*,j}_t$, accumulated to an $I(1)$ level. On the balanced-growth path each block grows at $g_y=g_{\text{prod}}+g_{\text{pop}}=0.40+0.35=0.75\%$/qtr.
- **No leakage:** the disaggregated potential re-aggregates to single-sector potential with a live residual at **machine zero** ($\sim 10^{-13}$).

## Cross-industry linkages

- **Mining → rest of economy** runs through four thin channels, *not* a demand multiplier:
  - **Income** — small: household terms-of-trade income, muted by 70% foreign ownership.
  - **Exchange rate / Dutch disease** — permanent real appreciation via the trend $\bar s_t=-\theta_{\text{rer,com}}\,\overline{pcom}_t$, $\theta_{\text{rer,com}}=0.107$.
  - **Fiscal** — the corporate-tax windfall accumulates as *debt reduction*, not new spending.
  - **Mining VA deflator** — commodity pass-through $\alpha_{pQm}=1.22$: a boom moves *nominal* GDP far more than *real* (the GDP–GDI wedge).
- **Non-market** is demand-determined (EC speed $0.05$); government spending is expansionary through the **supply route** (own-production), closed *balanced-budget* by an income-netting object.
- Block demands are **subtracted additively, never renormalised** — renormalising by $1/\text{share}$ amplifies feedback.

## The Australian signature: commodity transmission is *weak & late*

- A **+10% commodity-price shock** raises the output gap **+0.20% only at Q36** and real GDP **+0.55% at Q42** — arriving through **capacity, not demand**, with an early activity *dip*.
- Contrast: it moves the *deflator* immediately (+1.4 pp annualised at Q1) and the real AUD sharply (–4.1% at Q13, an appreciation).
- This is the single place AU-PAC diverges from published Australian DSGEs — and we argue it is a *feature* of Australian commodity transmission (foreign ownership, import-heavy capex, price-taking), not a modelling error.

# Part III — Key behavioural equations

## Supply core — the value-added price PAC (keystone) {.eqwide}

$$\Delta pQ^{\,nm}_t = b^{pQ}_0\big(\widehat{\pi Q}_{t-1}-pQ^{cyc}_{t-1}\big) + b^{pQ}_1\,\Delta pQ^{cyc}_{t-1} + \underbrace{\text{pac\_exp}_t}_{+1\text{ PAC}} + b^{pQ}_2\,\hat y^{nm}_t + \gamma_{ULC}\,\widetilde{\Delta ULC}_t + \gamma_{UCK}\,\Delta UC^K_t + \theta_{rer}(\cdots)$$

- **EC speed $b^{pQ}_0=0.258$** ($t=4.6$, $\approx 5\times$ FR-BDF) · persistence $b^{pQ}_1=0.304$.
- **Cost-push is CES-derived, not free:** $\gamma_{ULC}=(1-\alpha)\sigma=0.354$, $\gamma_{UCK}=\alpha\sigma=0.191$ (with $\sigma_{nm}=0.545$, $\alpha=0.35$).
- **Output-gap slope $b^{pQ}_2=-0.076$ (insignificant)** — the Phillips slope is empirically *flat*; activity reaches prices through **marginal cost**, not a slack term.

*The keystone: GDP-deflator inflation error-corrects to a factor-price-frontier (ULC + user-cost) target with a forward PAC term.*

## Labour — wage Phillips & employment PAC {.eqwide}

**Wage Phillips** (on the national-accounts AENA compensation-per-employee measure):
$$\pi^w_t = \lambda_w\,\pi^w_{t-1} + \gamma_w\,\pi^c_t - \kappa_w\,pv_{u,\text{gap},t} + (1-\lambda_w-\gamma_w)\,\bar\pi^{au}_t + (1-\lambda_w)\Delta\ln\text{Prod}_t + \cdots$$

- $\lambda_w=0.356$ · **CPI-indexation dropped** ($\gamma_w=0$, insignificant) · slack slope $\approx 0.34\%$/q per pp (effective $\approx 0.64\%$/q on the unemployment gap).

**Employment PAC** ($m=4$, error-correction to E-SAT desired employment):
$$\Delta n^{nm}_t = b^n_0\big(\hat n_{t-1}-n^{nm}_{t-1}\big)+\textstyle\sum_{k=1}^{4}b^n_k\Delta n^{nm}_{t-k}+\mathrm{PV}(\Delta\hat n)_t+b^n_5\,\hat y^{nm}_t$$

- **$b^n_0=0.503$** ($t=13.8$, $\approx 7\times$ the French value). Unemployment is the accounting *negative of cyclical employment* — **no Okun shortcut**: $\;\tilde u_t=-\ln n^{\text{lev}}_t+\phi_{lfp}\,lfp^{\text{gap}}_t,\;\phi_{lfp}=0.5$.

## Demand — consumption (permanent income) {.eqwide}

Short-run PAC level equation, error-correcting to a wealth-and-income-anchored (ECB-MC OCOR) target:

$$\Delta\ln C_t = b^c_0\big(\hat c_{t-1}-\ln C_{t-1}\big)+b^c_1\Delta\ln C_{t-1}+\text{pac\_exp}_c+b^c_3\,\hat y^{au}_t+b_{\text{HtM}}(\widehat{wt}^{H}_t-\hat y^{au}_t)+\alpha_{c,w}\,\text{wealth}^{\text{gap}}_t+\cdots$$

- **Unit elasticity to permanent income imposed** ($a_{c,y}=0.419=1-\rho$), FR-BDF/ECB convention.
- Short-run EC speed $b^c_0=0.201$ ($t=2.9$) · hand-to-mouth MPC $b_{\text{HtM}}=0.32$ (imposed, wp1044).
- **The real rate reaches consumption through the user-cost legs of the *target*** — the short-run Euler term is demoted to zero ($\alpha_{c,r}=0$) to avoid an MCE explosion.

## Demand — business investment (PAC *rejected* on AU data) {.eqwide}

$$\Delta\ln IB^{nm}_t = b_0\big(\widehat{ib}_{t-1}-\ln IB^{nm}_{t-1}\big)+b_1\Delta\ln IB^{nm}_{t-1}+b_2\Delta\ln IB^{nm}_{t-2}+\mathrm{PAC}^{ib}_t+b_3\,\hat y^{nm}_t+\lambda_{kacc}\big[k^{*}_{t-1}-k^{nm}_{t-1}\big]$$

- **Strict PAC is *rejected* on Australian data.** Free ex-mining OLS is explosive ($b_0=1.61$, $R^2=0.18$, wrong-signed accelerator; free forward coefficient $=-5.0$ vs the imposed $+1$ — see Appendix G).
- **Resolution:** import the deep parameters from wp1044 — $b_0=0.096,\;b_1=0.33,\;b_2=0.11,\;b_3=0.69$ — plus a small Tobin's-Q capital accelerator $\lambda_{kacc}=0.05$, preserving the structural form.
- **Mining capex is rate-insensitive** ($\sigma_{ibm}=0$) — a principal reason the disaggregation *dampens* monetary transmission.

## Policy — Taylor rule on the *unemployment* gap {.eqwide}

$$i^{\text{gap}}_t = \lambda_i\,i^{\text{gap}}_{t-1} + (1-\lambda_i)\big(\alpha_i\,\tilde\pi^{au}_{t-1} - \beta_u\,u^{\text{gap}}_{t-1}\big) + \varepsilon^{i}_t,\qquad i^{au}_t=i^{\text{gap}}_t+\bar\iota_t$$

- **Leans against the unemployment gap $u-u^{*}$, not the output gap** — the MARTIN convention.
- Smoothing $\lambda_i=0.958$ (half-life $\approx 16$ q) · inflation response $\alpha_i=0.30$ · **unemployment response $\beta_u=64.4$** (deployed) $\equiv 0.64\%$/q per pp of gap.
- Nominal anchoring is carried by a near-unit-root **neutral-rate anchor** $\bar\iota_t$, not the gap.

**Term structure** — expectations hypothesis + estimated term premium:
$$i^{10Y}_t = pv_{i,t}+tp_t+cp^{\text{gap}}_t,\qquad pv_{i,t}=(1-\kappa_{10})\,i^{au}_t+\kappa_{10}\,\mathrm{E}_t[pv_{i,t+1}],\quad\kappa_{10}=0.97$$

*The belief short rate is a deliberately-detuned monotone AR(1) ($\rho=0.85$); an AR(2) reversal kills the long rate.*

## External — commodity-currency UIP & Dutch disease {.eqwide}

$$s^{\text{gap}}_t = \rho_s\,s^{\text{gap}}_{t-1} - \alpha^{uip}_s\,pv^{uip}_t + \alpha^{\pi}_s(\tilde\pi^{au}_t-\tilde\pi^{us}_t) - \beta_{s,\text{tot}}\,\widetilde{pcom}_t - \alpha^{rl}_s\,\Delta r^{\text{long}}_t - \alpha^{nfa}_s(\cdots)$$

- $s^{\text{gap}}>0$ = AUD depreciation. Persistence $\rho_s=0.775$.
- **UIP strength $\alpha^{uip}_s=0.0185$** (post-audit "Fix-C" retune) · PPP loading $0.01$ · forward-PV discount $\beta_{uip}=0.92$.
- **Two-part commodity response:** a small *transitory* FX gap ($\beta_{s,\text{tot}}$), plus a **permanent Dutch-disease trend** $\bar s_t=-\theta_{\text{rer,com}}\,\overline{pcom}_t$, $\theta_{\text{rer,com}}=0.107$ ($t=6.7$) — routed through the *trend*, never the stationary gap.

# Part IV — Model properties (impulse responses)

## Reading the IRFs

- **Conventions.** 100 bp monetary shock ($=0.25/\sigma\cdot\varepsilon_i$); 10% commodity-price shock; 1 pp for fiscal/foreign/cost-push; horizons in **quarters**; responses in **% deviation** (inflation in %/q, annualised where noted). Shown for the **production (VAR) regime** unless stated.
- **What "good behaviour" means here:** money- and growth-neutral in the long run; monetary contraction lowers activity, inflation, the exchange rate and the long rate with sensible timing; commodity and fiscal shocks have the *Australian* signature (weak commodity demand-transmission; supply-routed fiscal).

## Monetary transmission across the three regimes

![](assets/irf_regime_monetary.png)

- Output-gap trough $\approx -0.34\%$ (VAR) at **Q7**, real-GDP trough $-0.37\%$ at **Q8**; both revert fully.
- Forward jumpers **deepen and prolong** the trough (HYBRID / MCE) — a clean, interpretable expectations channel.

## The six structural shocks at a glance

![](assets/irf_shock_gallery.png)

- **Monetary & term-premium** contract activity and inflation. **Fiscal & government** expand activity with *muted* inflation (supply-routed, balanced-budget).
- **Cost-push** is almost pure inflation (+2.5 pp p.a. peak) with little activity. **Commodity** raises activity only slowly — its impact is on prices and the currency.

## The commodity shock in detail (+10% price)

| Variable | Peak response | Quarter |
|---|---:|---:|
| Real GDP $\ln Q$ | **+0.55%** | Q42 |
| Output gap $\hat y^{au}$ | +0.20% (early dip $-0.08$) | Q36 |
| VA-price inflation $\pi Q$ | **+1.41 pp** (ann.) | Q1 |
| Business investment $\Delta\ln ib$ | +0.66% | Q2 |
| Real AUD $s^{\text{gap}}$ | **–4.15%** (appreciation) | Q13 |
| Housing wealth gap | +0.41% | Q5 |

*Fast on prices and the currency; slow on real activity — transmission is via capacity, not a domestic demand boom.*

## Summary — what to take away

- **A disciplined semi-structural model**: theory-imposed long-run targets, PAC short-run dynamics estimated on AU data, calibration only where unidentified.
- **PAC gives interpretable, higher-order dynamics** with a policy-invariant (+1) expectations channel — and one regime switch spans VAR → HYBRID → full MCE.
- **The five-way split is load-bearing**, not cosmetic: it re-aggregates exactly, and it is what makes commodity and fiscal transmission behave the *Australian* way.
- **Properties are sensible and neutral in the long run**; the model's genuine point of difference from AU DSGEs — weak, late commodity demand-transmission — is a defensible structural feature.

## Caveats & honest limits

- **Business investment fails single-equation PAC identification** on AU data → parameters imported from wp1044 (documented, Appendix G).
- **Wage/price Phillips slopes are empirically flat** — the slack channel is weak; inflation is cost-driven. Consistent with AU evidence, but worth stress-testing.
- **Full-MCE has $\max\lvert\text{eig}\rvert>1$ locally** but is bounded & Blanchard–Kahn determinate; the production model runs VAR expectations deliberately.
- **Some IRF magnitudes are vintage-sensitive** and flagged `[GT?]` in the paper (e.g. the commodity deflator peak, the non-market potential response).

## References & further reading

- **Working paper:** *AU-PAC: A Semi-Structural Macroeconomic Model for Australia* (this project) — full equation set, parameter tables, and identification diagnostics (Appendices A–H).
- **Lineage:** Lemoine et al. (2019), *FR-BDF*, Banque de France WP 736 · Dubois et al. (2026), WP 1044 · ECB-BASE (Angelini et al.) · ECB-MC.
- **Australian comparator:** RBA MARTIN.

*Questions & discussion welcome.*
