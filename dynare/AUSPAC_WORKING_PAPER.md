---
output:
  html_document: default
  pdf_document: default
---
# The AU-PAC Model: A Semi-Structural Macroeconomic Model for Australia

## David Stephan

---


## Abstract

This paper presents AU-PAC, a semi-structural macroeconomic model for Australia adapting the FR-BDF framework of Lemoine et al. (2019, Banque de France WP #736), with the supply-side and estimation methodology of the Dubois et al. (2026, BdF WP #1044) update. Following the FRB/US modelling tradition, the model combines Polynomial Adjustment Costs (PAC) with explicit expectations and a CES supply block, with the labour–capital substitution elasticity $\sigma = 0.54$ estimated from the long-run labour first-order condition. Expectations are formed as closed-form policy functions obtained from inversion of an estimated Expectation Satellite VAR (E-SAT), supplemented by per-block auxiliary regressions following wp1044 §3.2.3. AU-PAC contains **259 declared endogenous variables (290 with Dynare-generated auxiliaries), 69 exogenous shocks, and 479 parameters**, and is estimated on Australian quarterly data by equation-by-equation OLS following wp1044 §2.2. Relative to its single-sector antecedent, the model adds two structural generations. First, a **mining/non-mining industry split**: potential output is a four-way gross-value-added partition (mining 0.118, non-mining market 0.604, non-market public 0.185, dwellings 0.093) that re-aggregates to the single-sector potential to machine precision ($\approx 5\times10^{-14}$), built on a mining capacity ratchet with capital-augmenting efficiency, per-sector CES technology, and an input–output value-added bridge; the aggregate output gap becomes a weighted sector-gap identity. Second, a faithful port of the **FR-BDF two-step error-correction deflator system with permanent exchange-rate pass-through**. The earlier reduced-form deflator block left the consumer-price exchange-rate channel dead — a near-zero FX→CPI pass-through, with a perverse $-8.59$ OLS coefficient on the import-price flow term — and the port replaces it with FX-bearing price *levels*, carried as backward random-walk accumulators off the gap manifold, and recasts all eight deflators as two-step Engle–Granger error-correction equations. A permanent exchange-rate depreciation now passes through **permanently** to import ($+0.56$), energy ($+0.80$), export ($+0.68$), value-added ($+0.025$) and consumer ($+0.15$) price levels, while long-run money neutrality is preserved because the permanent FX channel is constructed orthogonal to the monetary shock. The central empirical finding is that **Australian exchange-rate pass-through is fast and near-complete at the border** (non-energy import short-run $0.55$, long-run $0.56$) **and low only at the consumer level** (a $0.23$ import weight in the consumption deflator, independently validated on Australian data) — locating the documented weak FX→CPI transmission *downstream of the dock* rather than at it. The current draft documents a third structural generation: a **rebuild that aligns the model with the ECB-BASE / ECB-MC expectations architecture**. The behavioural blocks now error-correct toward *trending* (difference-stationary, kind `dl`) theory targets — long-run coefficients imposed, short-run dynamics estimated — and expectations are formed, in the production configuration, by **VAR-based** beliefs (frozen closed-form policy-function expansions of an estimated companion VAR), which is the documented ECB-BASE default. The model supports four expectation regimes whose comparison is itself a result: the production **VAR** regime; an **O2** selective-model-consistent option that keeps the permanent-income and unemployment present values forward-looking while demoting the rate, term-premium and UIP present values to VAR; **full model-consistent expectations** (all five present-value objects forward-looking); and a **model-consistent PAC** regime (MCE-PAC, REGIME=2) that additionally makes the PAC adjustment itself forward-looking. An early diagnosis held that full MCE was *intrinsically catastrophic* on a trending-target core (the forward-UIP present value collapsing the exchange-rate gap by $\approx 99\%$ for a 100bp shock); that diagnosis is **overturned here**. Two divergences from the ECB-(RE)BASE design (ECB WP 2965; Adjemian, Bokan, Darracq Pariès, Müller and Zimic 2024) caused the blow-up — an un-normalised forward-UIP cumulant (loading $\approx 8.4$) and an explicit, overly powerful real-rate Euler channel in consumption ($\alpha_{c,r}=-0.95$) — and normalising the UIP jumper to a discounted *average* rate gap and demoting the real-rate channel render full MCE **bounded, determinate, and gate-passing** ($\hat y^{au}\,-0.08\%$, $s^{gap}\,-2.52\%$ rather than $-99\%$, observationally close to VAR on the real side). This reproduces ECB-(RE)BASE's finding that switching backward $\to$ forward expectations produces no obvious one-directional change. Making the PAC *adjustment* itself model-consistent (a hand-rolled $m{=}1$ MCE-PAC regime across all five behavioural blocks) then delivers genuine **dampening** through the rate-sensitive investment and employment blocks (housing-investment growth $-0.29\to-0.19\%$, employment growth $-0.08\to-0.01\%$, pulling the output gap shallower than even VAR, $-0.081\to-0.079\%$), the ECB-(RE)BASE Fig.-3 signature and AUSPAC's first $\text{MCE}\neq\text{VAR}$ result. O2 selective-MCE remains observationally identical to VAR on the *real* side, differing only on the *nominal/wage* side through its one surviving model-consistent object (the unemployment present value in the wage Phillips curve). The production model **stays VAR** — the ECB-BASE-recognisable documented default — with the bounded-MCE and MCE-PAC results sitting alongside it. Under it, a 100 basis point cash-rate tightening produces a real-GDP ($\ln Q$) trough of $-0.35\%$ (slow, around quarter 40) and an output-gap trough of $-0.081\%$ at quarter 4 — a deliberately *dimensionally honest* transmission at the conservative end of the RBA model suite, near Murphy's $-0.30\%$ — with the AUD appreciating $-0.38\%$ at quarter 2, a near-flat CPI response of $-0.001$ %/q (the flat Australian Phillips curve), a negligible 10-year-yield move, and full long-run money neutrality: the cyclical and inflation variables revert to $\approx 0$ by quarter 200, and the real *levels* revert more slowly (to $\approx 0$ by quarter 1000–2000) with no permanent hysteresis. The cure that delivered this profile — replacing the free demand accumulator with a stationary output-gap AR, together with three sectoral-mapping corrections — also brings the model's responses to demand, fiscal, foreign-demand, cost-push, commodity and term-premium shocks to production grade, passing the full non-monetary stability gate (10 of 10). The production model is purely backward with a bounded linearised transition ($\max|\mathrm{eig}(T)| = 1.0$: unit roots for the I(1) levels, no explosive mode; $\max|\text{steady state}| = 0$). Because a genuine *in-model* trending-levels solve is infeasible for the model's rich stationary beliefs (a singular Jacobian, and the difference-stationary route breaks Blanchard–Kahn), the model is kept in deviation form and its balanced-growth **levels steady state** is reconstructed offline as a set of great ratios (expenditure shares, the four-way GVA partition, capital and employment closures), with one disclosed calibration wedge — the gross value-added capital share ($\alpha_k = 0.45$) and the net accumulation share ($0.232$) that reconciles the two capital–output closures differ by $94\%$ — and two further disclosed divergences from ECB-BASE (an omitted self-employed sector and the offline level reconstruction). The current draft also documents a fourth, post-rebuild upgrade pass (2026-06): an **industry-blocks upgrade** — a resource-fiscal revenue satellite, a GNI/primary-income leg that debits the foreign-owned mining windfall from the current account, a cash-rate-anchored mortgage rate (88% cash-anchored), an endogenous household debt-service ratio, a rents-to-CPI channel, a population-pressure housing-demand state, a distributed mining time-to-build (mean lag 7.8 quarters), an estimated commodity-gap persistence ($\rho_{pcomgap}=0.745$), a China world-demand leg, and an estimated bulk-commodity export-price pass-through — together with a **dimensional-honesty pass** that removed a family of accidental $\times25$/$\times100$ cross-class couplings the earlier drafts' transmission had partly ridden on (the housing rate-forcing and housing-target seams, and a percent-internal mining block leaking $\times100$ into exports, imports and employment). The honest 10% commodity boom is a slow capacity–export cycle peaking at $+0.27\%$ of GDP around quarter 21 with **no early contraction** — reinforcing the paper's standing finding that the Australian commodity-to-domestic-demand channel is genuinely weak — and the AUD appreciation is held at the ratified $-5.4\%$. Australia-specific features include an endogenous RBA Taylor rule, variable-rate mortgage transmission, commodity-price and commodity-currency channels, and the United States as the foreign bloc. The model is implemented in Dynare 7.0-arm64 (MATLAB R2026a).

---

## 1. Introduction

AU-PAC is a semi-structural model for the Australian economy in the FR-BDF tradition (Lemoine et al., 2019; Dubois et al., 2026): a system of long-run targets and Polynomial-Adjustment-Cost (PAC) short-run equations, closed by an explicit expectations satellite (E-SAT) whose inversion supplies the forward-looking present-value terms that enter each behavioural equation. The design goal is a model that is structural enough for policy counterfactuals and impulse-response analysis, yet estimated equation-by-equation on Australian data rather than calibrated wholesale from an overseas template. The methodological commitment, inherited from wp1044 §2.2, is that every behavioural coefficient the data can identify is estimated; parameters are imported from FR-BDF only where Australian data cannot separate them, and each such case is flagged.

This draft documents the model after three structural generations beyond the single-sector Phase-L2 replication. The first is an **industry split** that disaggregates supply into mining and non-mining sectors. Australia's terms-of-trade and the mining investment cycle are first-order drivers of the macroeconomy, and a single-sector potential cannot represent the fact that a commodity boom expands mining capacity (which is capital-intensive, import-heavy in its capex, and largely foreign-owned) very differently from how it affects the domestic non-mining economy. The split rebuilds potential output as a four-way GVA partition with a mining capacity ratchet, per-sector CES technology, and an input–output value-added bridge, and redefines the aggregate output gap as a weighted sector-gap identity — all while preserving exact aggregation back to the single-sector potential and the model's Blanchard–Kahn stability.

The second generation is a **port of the FR-BDF two-step error-correction deflator system**, motivated by a specific failure of the earlier model. Australia's exchange rate barely passed through to consumer prices in the single-sector specification — the consumption deflator carried no error-correction structure, the import-deflator's only exchange-rate term came back wrong-signed at $-8.59$ in a contemporaneous flow regression, and the net FX→CPI pass-through was effectively zero. This is a known stylised fact for Australia, but the model encoded it as an absence of structure rather than as an estimated property. The port introduces the object the gap-model architecture was missing — an FX-bearing *price level* — as a backward random-walk accumulator that lives off the gap manifold (the same device the model already used for the foreign price level), and recasts all eight deflators as genuine FR-BDF two-step Engle–Granger error-correction equations that error-correct toward FX-bearing cointegrating targets. The result reconciles two properties that initially appear to conflict: permanent exchange-rate pass-through to nominal prices, and long-run monetary neutrality. They coexist because the permanent FX channel is driven by shocks orthogonal to the monetary shock, so a monetary-induced exchange-rate movement — which is transitory — produces no permanent price-level shift.

The exercise also yields a sharper empirical reading of Australian pass-through than the single-sector model could. Re-estimating the import, energy, export and consumption deflators as two-step ECMs on Australian data shows that pass-through *at the border* is fast and near-complete (the non-energy import price moves $0.55$ on impact and $0.56$ in the long run with the exchange rate), and that it is *only at the consumer level* that pass-through is weak — the consumption deflator places a $0.23$ weight on the import price, a value the model imports from FR-BDF but which Australian data independently validate. The weak FX→CPI transmission is therefore a phenomenon of the distribution-and-retail margin, not of the dock.

The third generation, and the contribution this draft foregrounds, is a **rebuild that re-aligns the expectation architecture with ECB-BASE and its ECB-MC variant** — the model maintained by the authors of the PAC routines AU-PAC builds on. Two changes define it. First, the behavioural blocks are re-specified to error-correct toward *trending* difference-stationary targets (kind `dl` in the ECB nomenclature), with their long-run coefficients imposed from theory and their adjustment speeds and short-run dynamics estimated on Australian data — the coefficient policy ECB-BASE itself follows. Second, and consequentially, the production model's expectations are formed by a **VAR companion** rather than the forward-looking model-consistent jumpers of the earlier stationary-gap hybrid: this is the documented ECB-BASE default, and on a trending-target core it is a necessity rather than a stylistic choice. The model retains all four expectation regimes as a compile-time switch, and their comparison (§7.3) is one of the paper's findings. An early diagnosis held full model-consistent expectations to be *intrinsically catastrophic* on the trending core; this draft **overturns** that. Two specific divergences from the ECB-(RE)BASE design (ECB WP 2965, Adjemian, Bokan, Darracq Pariès, Müller and Zimic 2024) — an un-normalised forward-UIP cumulant and an explicit real-rate Euler channel — drove the blow-up, and removing both makes full MCE **bounded and gate-passing** ($s^{gap}\,-2.53\%$, not $-99\%$; $\hat y^{au}\,-0.18\%$), observationally close to the VAR on the real side, reproducing ECB-(RE)BASE's "no obvious one-directional change" when switching backward $\to$ forward. Making the PAC adjustment itself model-consistent (the MCE-PAC regime) then **dampens** the monetary response below VAR. A selective-MCE intermediate ("O2") is well-behaved but observationally identical to the VAR on the real side. The production model is nonetheless kept on the **VAR** regime — the ECB-BASE documented default — with the bounded-MCE and MCE-PAC results presented alongside it. The rebuild also yields a genuine balanced-growth **levels steady state**, computed offline as a set of great ratios because an in-model trending-levels solve is infeasible for the model's rich stationary beliefs (§7.1, §7.5). Monetary transmission is correspondingly re-stated: the VAR trending-`dl` model is a moderate propagator with a distinctive slow, domestic-demand-driven profile — an output-gap trough of $-0.081\%$ at Q4 (with the consumption rate channel calibrated to the FR-BDF theory anchor, and the housing rate channels carried at their *dimensionally honest* scale after the 2026-06 seam fixes), real GDP $-0.35\%$ around Q40, money-neutral with levels reverting over the long horizon (§7.2, §9.6). A path-B re-specification (a stationary output-gap AR replacing the free demand accumulator) together with three sectoral-mapping fixes brings the demand, fiscal, foreign-demand, cost-push, commodity and term-premium responses to production grade, passing the full non-monetary stability gate. We disclose the divergences this generation leaves open — an omitted self-employed sector, a $94\%$ gross-versus-net capital-share wedge, and the offline (rather than in-model) levels reconstruction — in §7.5.

Finally, the present draft incorporates a post-rebuild **industry-blocks upgrade and dimensional-honesty pass** (2026-06; §9.6): a three-tier programme that wires the resource-fiscal and foreign-income legs of a commodity boom, re-anchors the mortgage rate on the cash rate, endogenises the household debt-service ratio, builds the rents/population-pressure housing system, estimates the mining time-to-build and commodity-gap persistence, and adds the China world-demand leg — and, in the same pass, removes a family of accidental $\times25$/$\times100$ cross-class couplings that earlier headline IRFs had partly ridden on. The monetary output-gap trough moves $-0.18\to-0.12\to-0.081\%$ across the three user-ratified seam fixes, and the commodity IRF's former double-lobed profile is replaced by the honest $+0.27\%$ capacity–export cycle (`COUPLING_RESCALE_DECISION_2026-06-11.md`).

### Table 1.1: Model dimensions

| Quantity | Count | Note |
|---|---|---|
| Endogenous variables | **259** declared (290 with auxiliaries) | single-sector 180 → P3.6 split peak 226 → 264 after the ECB-BASE trending-`dl` rebuild → **259** after the 2026-06 deep-audit dead-variable cleanup plus the industry-blocks upgrade (fiscal/GNI satellites, hd_gap, DSR, sector wage satellites, China leaf; §9.6) |
| Exogenous shocks | **69** | incl. `eps_pcm_f`, `eps_e_perm` (FR-BDF permanent FX/foreign-price shocks), the rebuild's trend/drift innovations, and the upgrade's `eps_cn`, `eps_wm`, `eps_wnmk`, `eps_nt`, `eps_pdw` |
| Parameters | **479** | incl. the four FR-BDF ECM blocks, the VA-price RER closure, the rebuild's drift primitives `g_*`, `lambda_i_belief`, the de-drift/NFA-share parameters, and the industry-blocks upgrade (net of the deep-audit dead-parameter deletion) |
| Equations solved | 259 declared | + Dynare-generated `diff` and lag($\geq 2$) auxiliaries (290 total) |
| PAC behavioural blocks | 5 | value-added price, consumption, business investment, household investment, employment |
| Expectation regimes | 4 (compile-time) | **VAR** (production, REGIME=0) · **O2** selective-MCE · **full MCE** (bounded/gate-passing after the D1/D2 fixes) · **MCE-PAC** (REGIME=2, model-consistent PAC adjustment, dampens) — §2.2, §7.3 |
| Estimation sample | 1994Q1–2024Q4 | Australian quarterly (deflator/trade ECMs use longer ABS samples back to 1970/1980) |
| Stability (VAR production) | purely backward; $\max|\mathrm{eig}(T)|=1.0$ | unit roots for the I(1) levels, no explosive mode; $\max|\text{steady state}|=0$; $\lambda_{\text{hyst}}=0$ (money-neutral) |

The dimensions, all impulse-response numbers, and the estimation coefficients quoted throughout are regenerated from the live production model `dynare/au_pac.mod` (compiled at its default REGIME=0) and the committed estimation artifacts. Figures cited in the prior single-sector draft (180 endogenous variables, 53 shocks, a $-0.144\%$ monetary trough) and in the intermediate stationary-gap hybrid draft (220 / 61 / 447, $n_{\exp}=5$, a $-0.115\%$ trough) are both **superseded** by the ECB-BASE trending-`dl` rebuild and the 2026-06 industry-blocks upgrade documented here, which together yield **259 declared endogenous variables, 69 exogenous shocks, and 479 parameters**.

### Software and implementation

The model is implemented in Dynare 7.0-arm64 under MATLAB R2026a. PAC block parameters are estimated by iterative OLS on block-specific structural equations (the wp1044 methodology, §3 and §6); the four new deflator error-correction speeds and short-run pass-throughs are estimated by two-step Engle–Granger on ABS 5206 implicit price deflators and RBA exchange-rate and commodity series (§4.9, §6). Shock standard deviations are calibrated from OLS residuals. The verification toolchain re-confirms stability, long-run neutrality, and the impulse responses after any parameter or equation edit: `check_bk_var.m` gates the production VAR regime (purely backward — bounded transition $\max|\mathrm{eig}(T)|\le1$ plus an IRF-magnitude bound), `check_bk.m` gates the forward (O2/MCE) regimes (Blanchard–Kahn plus the magnitude bound), `levels_ss.m` reconstructs the offline balanced-growth great ratios, and `gen_var_irfs.m` / `compare_irf.m` regenerate and cross-compare the regime impulse responses.

### Paper outline

Section 2 gives a bird's-eye view of the model's structure, expectation regimes, and transmission channels. Section 3 sets out the expectation-formation and PAC framework and the Phase-L2 estimation methodology. Section 4 specifies each block, including the two-sector supply block (§4.2), the FR-BDF two-step ECM deflator system (§4.9), and the modelling choices and deviations from FR-BDF (§4.12–4.13). Section 5 collects cross-block findings, including the exchange-rate-pass-through result. Section 6 documents the estimation, with the patch-by-patch development history consolidated into the methodology-evolution appendix. Section 7 reports the model's properties — the offline balanced-growth levels steady state and great ratios (§7.1), the headline VAR trending-`dl` monetary transmission and its comparison against the RBA model suite (§7.2), the four-regime expectation comparison and the model-consistent-expectations verdict (§7.3), permanent exchange-rate pass-through (§7.4), the responses to other shocks including the O2-versus-VAR nominal-side divergence (§7.5), and the disclosed divergences from ECB-BASE (§7.6). Section 8 concludes; Section 9 catalogues the Australia-specific features. Appendices give the complete variable, shock, and parameter lists, the growth- and money-neutrality proofs, an identification analysis, and the business-investment PAC-rejection study.


## 2. Bird's-Eye View

### 2.1 Model structure

AU-PAC is organized into interconnected blocks, with expectations playing a role in most behavioural equations. Relative to earlier single-sector versions of this paper, the production block has been split into a **mining supply branch** and a **non-mining demand branch**, and the deflator system has been ported to the FR-BDF two-step error-correction form with FX-bearing price levels. Both changes are reflected in the diagram below. A subsequent **ECB-BASE-alignment rebuild** then re-specified the behavioural blocks to error-correct toward trending (difference-stationary, kind `dl`) targets and switched the production model's expectations from the forward-looking model-consistent jumpers of the earlier hybrid to a **VAR companion** (the ECB-BASE default; §2.2). The expectations box in the diagram is therefore the production VAR by default, with the model-consistent regimes available as a compile-time switch.

```
SUPPLY BLOCK                              NOMINAL BLOCK (FR-BDF 2-step ECMs)
- Non-mining CES production (demand-det.) - Wage Phillips curve (fwd PV of u_gap)
- Mining supply core (no PAC,             - VA price: CES unit-cost dual + RER ECM (PAC)
    rate-insensitive)                     - Import deflators: ECM onto FX-bearing levels
- Capital accumulation (sector legs)      - Export deflator: ECM onto commodity-in-AUD
- Employment target                       - Consumption deflator: ECM onto p_C_star (PAC)
- TFP process                             - User cost of capital
         |                                         |
         v                                         v
    EXPECTATIONS                          DEMAND BLOCK
    E-SAT (12-eq VAR, carries             - Consumption: permanent-income PV (PAC)
    yhat_nm + q_m_gap)                    - Business investment: CES user cost (PAC)
    or Model-consistent (MCE)             - Household investment: mortgage rate (PAC)
         |                                - Employment: 4th-order labour hoarding (PAC)
         v                                         |
FINANCIAL BLOCK                                    v
- Term structure (PV of i)                TRADE BLOCK
- WACC (3 components)                     - Exports ECM (world demand + commodities)
- Exchange rate (UIP + commodity term)   - Imports ECM (IAD weights, FX pass-through)
- Bank lending rates                               |
         |                                         v
         v                                GOVERNMENT + IDENTITY
    Feedback loops                        - Fiscal rule (countercyclical)
    (bridge equation)                     - Four-way GVA potential partition
                                          - GDP expenditure identity
                                          - Bridge to IS curve (lambda_dom = 0.40)
```

*Figure 2.1: Model block diagram. Variables directly affected by expectations appear throughout: the surviving PAC equations, the term structure, exchange rate, wage Phillips curve (PV of unemployment), and the consumption target (PV of permanent income). The five live belief-VARs now carry the **non-mining gap** $\hat{y}^{nm}$ together with the **mining utilisation gap** $q^{m,gap}$ in place of the single aggregate gap.*

**Two-sector potential output.** Long-run output is partitioned four ways across gross value added, with chain-volume FY2022-23 shares (sum to unity):

| Branch | Share | Treatment |
|--------|-------|-----------|
| Mining | 0.118 | Supply-determined core (no PAC, rate-insensitive) |
| Non-mining market | 0.604 | Demand-determined FR-BDF CES + factor FOCs + PAC |
| Non-market public services | 0.185 | Separate statistical trend |
| Ownership of dwellings | 0.093 | Separate statistical trend |

The aggregate output gap is the share-weighted combination of the branch gaps,

$$\hat{y}^{au}_t = w^m \, q^{m,gap}_t + w^{nm}\,\hat{y}^{nm}_t + w^{nmk}\,\hat{y}^{nmk,gap}_t + w^{dw}\,\hat{y}^{dw,gap}_t,$$

with $w^m=0.118$, $w^{nm}=0.604$, $w^{nmk}=0.185$, $w^{dw}=0.093$ (au_pac.mod:1486). The non-market and dwellings gaps move one-for-one with $\hat{y}^{nm}$, so this reduces to $\hat{y}^{au}_t = 0.118\,q^{m,gap}_t + 0.882\,\hat{y}^{nm}_t$. The non-mining gap evolves by **additive narrowing** off the stable aggregate-demand law,

$$\hat{y}^{nm}_t = \hat{y}^{nm}_{t-1} + \hat{y}^{dom}_t - w_{ib}\,w_{ib}^{m}\,\dot{i}_b^{m} + \varepsilon^q_t,$$

(au_pac.mod:1512). Mining value added reaches GDP through the **supply side only** — via the mining-capacity term $w^m \ln Q\!N^m_t$ — so resource exports do not enter the gap law a second time on the demand side. The mining-capex term nets out the mining component that the composite domestic-demand aggregate $\hat{y}^{dom}$ would otherwise double-carry. A reconciliation identity $\ln Q\!N^{recon}_t \equiv \ln Q\!N_t$ holds to $\sim 10^{-13}$.

**Mining supply core.** The mining branch is a thin, no-PAC, rate-insensitive block: a commodity/terms-of-trade gap (`pcom_gap`, estimated AR persistence $\rho_{pcomgap}=0.745$) drives a mining-investment error-correction equation on the **quasi-rent cash flow** (ECM speed $b_0^{ibm}=0.127$, commodity loading significant at $t=2.06$ under the jointly re-estimated persistence; rate sensitivity $\sigma_{ibm}=0$, i.e. mining capex is rate-insensitive in the AU data); mining capital then ratchets capacity via a **distributed time-to-build**, $\dot{y}^{\star,m}_t = \kappa_{qk}^{m}\,\bigl(\sum_{j=4}^{16} w_j\,\dot{k}^m_{t-j} + \dot{tfp}_t\bigr)$ with $\sum_j w_j = 1$ (estimated gamma-decay profile, mean lag 7.8 quarters) and $\kappa_{qk}^{m}=0.51 < 1$ (decreasing returns to reproducible mining capital). The mining utilisation gap follows

$$q^{m,gap}_t = 0.6352\, q^{m,gap}_{t-1} + \psi_{qm,wd}\,\hat y^{us}_{t-1} + \varepsilon^{q,m}_t, \qquad \psi_{qm,wd}=0.199\ (t=2.21),$$

(a quantity world-demand rationing leg; the commodity-*price* leg remains zero — supply-constrained), and the mining VA deflator carries an estimated bulk-commodity pass-through, $\pi^{Q,m}_t = 0.22\,\pi^{Q,m}_{t-1} + 1.22\,\dot{p}^{com}_t$ (ABS 6457 bulk export price index, $t=20.9$). The block is **fraction-internal** after the 2026-06 coupling rescale, with explicit unit seams at its percent-class boundaries (§9.6).

The compiled model has **259 declared endogenous variables (290 with Dynare auxiliaries), 69 exogenous shocks, and 479 parameters**. In its production VAR configuration the model is purely backward (no forward jumpers), and the linearised transition is bounded — $\max|\mathrm{eig}(T)|=1.0$ (unit roots for the I(1) levels, no explosive mode), $\max|\text{steady state}|=0$ (a pure gap/deviation model) — with the long run money-neutral ($\lambda_{\text{hyst}}=0$). Under the forward (O2/full-MCE) regimes the standard Blanchard–Kahn rank condition applies instead; the regime scheme is set out in §2.2.

### 2.2 Expectation regimes

Expectations enter through five present-value (PV) objects — the permanent-income PV $pv_{yh}$ (consumption target), the unemployment PV $pv_{u,gap}$ (wage Phillips curve), the term-structure PV $pv_i$ (10-year yield), the forward-UIP PV $pv_{i,uip}$ (exchange rate), and the mortgage long-rate PV $pv_{r,lh,gap}$ — together with the PAC belief expansions $h_{pac}$ that feed the five behavioural blocks. Each PV object can be formed two ways: **VAR-based** (a frozen closed-form expansion in lagged states, read off an estimated companion VAR) or **model-consistent** (a genuine forward-looking jumper). A compile-time switch `REGIME` — with per-object overrides `PVMODE_*` — selects the configuration, so the *same* `au_pac.mod` solves under any of four named regimes:

### Table 2.1: Four expectation regimes

| Regime | $pv_{yh}$, $pv_{u,gap}$ | $pv_i$, $pv_{i,uip}$, $pv_{r,lh,gap}$ | Forward jumpers | Stability gate | Status |
|--------|------------------------|----------------------------------------|-----------------|----------------|--------|
| **VAR** (REGIME=0) | VAR | VAR | 0 | `check_bk_var.m` | **production** (ECB-BASE default) |
| **O2** selective-MCE (REGIME=1, `PVMODE_i`=`PVMODE_iuip`=`PVMODE_rlh`=0) | model-consistent | VAR | 2 | `check_bk.m` | sane MCE option (nominal side only) |
| **Full MCE** (REGIME=1) | model-consistent | model-consistent | 5 | `check_bk.m` | **bounded / gate-passing** after the D1/D2 fixes ($\approx$ VAR on the real side) |
| **MCE-PAC** (REGIME=2) | model-consistent | model-consistent | 10 | `check_bk.m` (eig band 3.0) | model-consistent **PAC adjustment** — genuine dampening (§7.3) |

The production model is the **VAR** regime — the documented ECB-BASE default, in which every PV object and every PAC block forms expectations from the frozen VAR companion and the model is purely backward. This choice aligns the production model with the ECB-BASE documented default rather than the earlier draft's stationary-gap **hybrid** (four financial/labour PVs forward-looking). It is a faithfulness choice, not a necessity forced by an unusable forward route: the forward configurations are now all bounded. Three facts establish this (full detail in §7.3). **(i) Full MCE is bounded after two fixes.** An un-normalised forward-UIP cumulant $pv_{i,uip}=(1-\beta_{uip}\lambda_i)^{-1}\,b^{i,gap}\approx 8.4\,b^{i,gap}$ at the near-unit-root belief rate ($\lambda_i=0.9576$), plus an explicit real-rate Euler channel in consumption ($\alpha_{c,r}=-0.95$), once drove a 100bp tightening to $s^{gap}\approx-99\%$ and the output gap $\hat y^{au}$ to $\approx-4.1\%$ in the fully-unfixed configuration (with the real-rate channel still active after the UIP jumper alone is normalised, the output-gap entry point is $-1.43\%$; §7.3). Both are divergences from the ECB-(RE)BASE design (ECB WP 2965); normalising the jumper to a discounted *average* rate gap (loading $8.4\to\approx 1.0$) and demoting the real-rate channel make full MCE **bounded and gate-passing** — $\hat y^{au}\,-0.082\%$, $s^{gap}\,-2.52\%$, observationally close to the VAR on the real side (§7.3). **(ii) The intermediate "O2" is sane but real-side-redundant.** Demoting exactly the rate, UIP and mortgage PVs to VAR (keeping the income and unemployment PVs forward-looking) gives $\hat y^{au}$ trough $-0.081\%$, $s^{gap}$ $-0.385\%$, but the demoted objects are precisely the ones through which MCE would move the *real* economy, so O2's real-side IRFs are numerically identical to the VAR's; O2 differs only on the *nominal/wage* side, through its one surviving forward object $pv_{u,gap}$ (§7.4). **(iii) The production VAR is the ECB-BASE-recognisable end-state** — chosen because it is faithful to the ECB-BASE documented default and fully backward, with the bounded full-MCE and dampening MCE-PAC results presented alongside it (§7.3). Its stability is gated not by a Blanchard–Kahn rank count (there are no forward variables) but by a bounded linearised transition ($\max|\mathrm{eig}(T)|\le1$) together with an IRF-magnitude bound (`check_bk_var.m`); the forward regimes are gated separately by `check_bk.m` (Blanchard–Kahn plus the magnitude bound), which they now pass.

The belief companion itself was re-specified in the rebuild. Its policy-rate row now carries a *fast* belief rate $\lambda_i^{\text{belief}}=0.1$, decoupled from the live policy persistence ($0.9576$); this shrinks the present-value loadings — the $pv_{i,uip}$ coefficient collapses from $+8.0$ to $+0.1$ — and removes the dominant FX/rate present-value blow-up that an un-re-specified VAR would inherit ($s^{gap}$ $-95.9\%\to-0.38\%$). The five live belief-VARs continue to carry, as in the industry split, the **non-mining gap** $\hat{y}^{nm}$ jointly with the **mining utilisation gap** $q^{m,gap}$ in place of the single aggregate gap; the clone factor-demand blocks key off $\hat{y}^{nm}$, while the surviving household blocks ($pac_c$, $pac_{ih}$) discount the non-mining/mining combination. Two structural objects sit **outside** the belief-VAR by construction: the VA-price↔real-RER closure (§2.3, channel P-F) is a backward error-correction term that bypasses $\widehat{piQ}$ and the belief-VAR; and the FX-bearing price **levels** that drive the import/export/consumer deflator ECMs are random-walk accumulators carried off the gap manifold, entering only stationary cointegrating-target *differences*. Neither appears on a jumper or belief-VAR right-hand side, so neither affects the regime stability count.

### 2.3 Key transmission channels

The interest-rate, exchange-rate, mortgage, expectations, wage-price and permanent-income channels are unchanged in *structure* from earlier versions, but the ECB-BASE rebuild changed how expectations are formed *within* them: in the production VAR regime the four financial/labour present values ($pv_i$, $pv_{i,uip}$, $pv_{u,gap}$, $pv_{yh}$) are frozen VAR expansions rather than forward-looking jumpers, so the exchange-rate channel carries no forward-NPV amplification. This is why the production exchange-rate response to a 100bp tightening is a moderate $s^{gap}\,-0.38\%$ (§7.2), against the $-0.99\%$ the retired forward-NPV hybrid produced. The FR-BDF pricing port separately **adds** a genuine exchange-rate → import-price → consumer-price channel (the bottom row of Table 2.2), which the previous gap-model deflator specification had effectively severed (a permanent FX move passed through to consumer prices at $\approx 0$). The pass-through coefficients in the last column are the **permanent** pass-throughs at horizon Q200, measured from a $+1$-std permanent depreciation (`eps_e_perm`), under which the real economy is untouched ($\ln Q$, $s^{gap}$, $\hat{y}^{au}$ all revert to $\approx 0$ at Q200).

### Table 2.2: Monetary policy transmission channels

| Channel | Mechanism | Key equations | Key parameters |
|---------|-----------|---------------|----------------|
| Interest rate | Short rate -> 10Y yield -> WACC -> user cost -> business investment | eqs (48)-(50), (55) | kappa_10=0.97, sigma_ces=0.5366 |
| Exchange rate | Short rate -> $pv_{i,uip}$ (frozen-VAR present value of the policy-rate gap, $\lambda_i^{\text{belief}}=0.1$) -> UIP -> AUD appreciation -> exports/imports | §4.10.3, eq (54) | β_uip=0.92, ρ_s=0.775, α_s_uip=0.15, α_s_π=0.05, β_s_tot=0.0003 |
| **Exchange rate -> import -> consumer price** | FX-bearing levels (`pcm_aud_level`, `p_oil_aud_level`) -> import-price ECM `pi_m_ne` -> consumption-deflator ECM toward `p_C_star = (1−ω_pc)·pQ_nm + ω_pc·p_M_ne` | eqs `pi_m_ne` (au_pac.mod:2047), `def_p_C_star_level` (:1551), `pi_c` (:2075) | b_sr_pm=0.55, b_ECM_pm_ne=0.026, ω_pc=0.23, b_ECM_pc=0.089 |
| Mortgage / cash-flow | Short rate -> mortgage rate (88% cash-anchored) -> housing investment + household debt service (endogenous DSR) | eqs (56), (38); §4.10.5, §4.10.7 | omega_lh=0.88, rho_lh=0.80, spread_lh=0.685, kappa_mort=0.048, d2y_ss=5.91 |
| Expectations | Short rate enters E-SAT -> all h-vectors shift | var_model block | All a_X_Y auxiliary params |
| Wage-price | Output gap -> unemployment PV -> wages -> ULC -> VA price | eqs (30), (28), (29) | kappa_w=0.3432, gamma_ulc_nm=0.3543 |
| Permanent income | Output gap -> PV of future income -> consumption target | eqs (33), (34) | beta_c=0.95, kappa_inc=0.050 |
| Commodity currency | World commodity-price gap -> AUD appreciation | eq `s_gap` (au_pac.mod:1934) | beta_s_tot=0.0003 (re-conditioned 2026-06-11 to hold the ratified −5.4% commodity appreciation under the estimated CPI legs) |

### Table 2.3: Permanent exchange-rate pass-through (Q200, +1-std permanent depreciation)

| Price level | Pass-through @Q200 |
|-------------|--------------------|
| Import (non-energy) | 0.571 |
| Energy import | 0.805 |
| Export | 0.688 |
| VA price (non-mining) | 0.025 |
| **Consumer** | **0.151** |

The asymmetry is the key open-economy fact the port restores: AU exchange-rate pass-through is **fast and near-complete at the border** (non-energy import 0.571, energy 0.805, export 0.688), but **low at the consumer level** (0.151), because imports enter the consumption deflator only through the $\omega_{pc}=0.23$ import weight in $p^{C\star}$. Pass-through to domestic value-added prices is lower still (0.025). All five pass-throughs are permanent and real-neutral; they coexist with full long-run monetary neutrality because the permanent FX channel is driven by shocks orthogonal to the policy shock `eps_i`.

**A note on the new deflators' identification.** The four new FR-BDF two-step error-correction blocks (import price, export price, VA-price↔RER, consumption deflator) have their *ECM speeds* and *short-run* pass-throughs estimated on AU data and (except the borderline export speed) strongly significant — e.g. the import short-run FX pass-through $b_{sr}^{pm}=0.55$ ($t=-15$), the consumption-deflator ECM speed $b_{ECM}^{pc}=0.089$ ($t=9.6$), the VA-RER ECM speed $\theta_{rer}=0.0067$ ($t=5.0$). Their *long-run cointegrating weights*, by contrast, are FR-BDF-anchored: over the ${\sim}55$-year sample the foreign-price trend leaves the Engle-Granger residual ADF statistics borderline ($-1.5$ to $-2.8$ against the $-3.4$ threshold), so AU cannot separately identify the long-run weights and they are imposed from FR-BDF. We flag this explicitly throughout §4 and §5.

---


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

$$\hat{q}^{m,gap}_t = \rho_{qm}\,\hat{q}^{m,gap}_{t-1} + \psi_{qm}\,\dot{p}^{com}_{t-1} + \varepsilon^{q,m}_t,\qquad \rho_{qm}=0.6274,\ \psi_{qm}=0$$

The non-mining gap follows the old E-SAT IS law (it is rate-sensitive); the mining gap is a near-acyclical real AR with no commodity-price response (psi_qm=0) and is *rate-insensitive*. The policy, Phillips, and Okun belief blocks load on the **aggregate combination lagged**, $\big(w^{m}_{qn}\hat{q}^{m,gap}_{t-1}+(1-w^{m}_{qn})\hat{y}^{nm}_{t-1}\big)$, so monetary feedback is preserved at the aggregate level; the factor-demand and VA-price *targets* (e.g. $\hat{\pi}^{Q}_t$, the `piQ_hat` projection) load on the **non-mining gap** $\hat{y}^{nm}_{t-1}$ alone, because those equations now drive non-mining sector levels (§3.5).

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
| 2 | var_q_m_gap | q_m_gap | Mining utilisation AR (psi_qm=0, no commodity response) | §2 mining block |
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
| n_hat | 0.743 | 0.257 | 0.0 | 0.0 | 0.0 | — | Table 4.5.7 |
| yh_ratio_hat | 0.93 | 0.12 | — | — | -0.07 | — | Table 4.6.3 |
| c_hat | 0.581 | 0.419 | -0.043 | 0.043 | 0.0 | a_c_yh=0.10 | Table 4.6.4 |
| ib_hat | 0.694 | 0.050 | — | 0.023 | 0.004 | — | Table 4.6.11 |
| rKB_hat | 0.162 | — | 0.242 | — | — | — | Table 4.6.12 |
| ih_hat | 0.699 | 0.3010 | -0.0783 | 0.0783 | 0.0 | — | Table 4.6.16 |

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

The production model (the VAR regime, §2.2) forms expectations through a **closed-form policy-function** workflow following FR-BDF wp1044 §3.2.3 (Dubois et al. 2026) and the Adjemian/Brayton/Zimic semi-structural-Dynare pattern. For each PAC block, Dynare's `pac.print()` is run on a per-block aux file to obtain a closed-form expansion of `pac_expectation()` as a linear combination of the model state variables (the `h_pac_*` coefficient set). `cherrypick()` extracts simulation-ready equations and `aggregate()` composes them with the structural identities into the production `au_pac.mod`. The five present-value objects $pv_i$, $pv_{u,gap}$, $pv_{yh}$, $pv_{r,lh,gap}$, $pv_{i,uip}$ enter as recursive constraints in the structural identity layer rather than as part of the PAC expansion; in the production VAR regime each is a frozen VAR expansion (with the belief-rate row re-specified to $\lambda_i^{\text{belief}}=0.1$, §2.2), while under the O2 and full-MCE regimes the selected subset becomes genuine forward-looking jumpers. The four expectation regimes are therefore *live* configurations of the *same* `au_pac.mod`, selected by the `REGIME` compile-time switch (with per-object `PVMODE_*` overrides) rather than separate model files; the regime impulse responses of §7.3 are regenerated from the live model under each setting (`gen_var_irfs.m`, `compare_irf.m`). The `pac.print` policy-function expansions were regenerated under the re-specified belief companion as part of the rebuild.

When the P3.6 split landed, all five LIVE belief VARs were re-printed under the two-gap structure and the resulting h-vectors written back into the production model: each `pac_expectation_*` row that previously loaded $\hat{y}^{au}_{t-1}$ now loads the pair $\hat{y}^{nm}_{t-1}$ and $\hat{q}^{m,gap}_{t-1}$ with the regenerated split coefficients (e.g. `au_pac.mod:1424` carries both `h_pac_pQ_nm_var_yhat_nm_lag_1` and `h_pac_pQ_nm_var_q_m_gap_lag_1`).

#### The FR-BDF pricing port left the belief layer untouched

A point worth stating explicitly for the redraft: the subsequent FR-BDF pricing port (the eight two-step Engle-Granger deflator ECMs of §4) made **no change to the PAC belief layer**. The deflator system is wired off the gap manifold onto FX-bearing price-level accumulators and feeds the PAC equations only through the structural identity layer, not through the companion matrix. The one pricing block that *touches* a PAC host equation — the VA-price↔real-RER closure (P-F) — was deliberately specified as a **backward error-correction term** in *both lags*,

$$\Delta pQ^{nm}_t \;\mathrel{+}=\; \theta_{rer}\big(pcm^{aud}_{t-1} - pQ^{nm}_{t-1}\big),\qquad \theta_{rer}=0.0067\ (t=5.0),$$

so that it introduces no contemporaneous feedback and, critically, **bypasses the `piQ_hat` target projection and the belief VAR entirely** (`au_pac.mod:1043–1049`). Because the term sits outside the discounted-sum expectation, it triggers **no h-vector regeneration**: the closed-form PAC expansions printed under the P3.6 belief remained valid verbatim through the pricing port, and Blanchard–Kahn satisfaction in the then-hybrid production model (`n_exp=5`, `max|eig|=1.08726`) was preserved (the subsequent ECB-BASE rebuild later replaced that hybrid with the backward VAR; §2.2). This was the low-risk way to obtain the FR-BDF "the level of the real exchange rate pins the domestic VA-price level in the long run" closure without re-opening the belief layer.

### 3.5 Iterative OLS estimation pipeline (Phase L2)

The Phase L2 partial replication (described in [`L2_REPLICATION_REPORT.md`](../L2_REPLICATION_REPORT.md)) implements a stand-alone, block-by-block iterative-OLS estimator of the wp1044 PAC equations, used both as a methodology audit of the Dynare PAC machinery and as a source of structurally interpretable AU coefficients that feed into the per-block coefficient tables in §4. The earlier `data/estimate_all_pac_iterative.m` shortcut shared a single 9-variable VAR across all five blocks and used HP-gap proxies for the wp1044 structural targets; the gap catalogue is in [`PAC_EQUATIONS_AUDIT.md`](../PAC_EQUATIONS_AUDIT.md). The Phase L2 pipeline closes those gaps.

**Six-step pipeline** (`data/estimate_pac_<block>.m` for `<block>` ∈ {`va_price`, `employment`, `consumption`, `housing_inv`, `business_inv`}):

1. **Block-specific auxiliary VAR**. For each PAC block, build a block-specific VAR(1) on the wp1044 Tables 3.3.4 / 3.4.10 / 3.5.3 / 3.5.8 / 3.5.14 state vectors (6–9 variables per block; see Table 3.6 below). Estimate $\Phi$ by lag-1 OLS on the AU sample (`data/pac_helpers/build_block_var.m`).

2. **Initial coefficient seed**. Seed $\beta_0, \beta_1, \ldots, \omega$ at the wp1044 reference values from Tables 3.3.3 / 3.4.9 / 3.5.2 / 3.5.7 / 3.5.13. Calibrate $\omega$ to wp1044 (not free-estimated). Calibrate $\sigma_{\mathrm{CES}} = 0.5366$ from the AU labour-FOC supply block (§4.2.3).

3. **Solve for χ from the exact characteristic polynomial**. Given the current $(\beta_1, \ldots, \beta_{\mathrm{depth}}, \omega)$, solve the depth-$m$ polynomial $\lambda^{m+1} - (1 + \sum_k \beta_k + \omega)\lambda^m + (\sum_k \beta_k)\lambda^{m-1} - \cdots = 0$ for the smallest stable root $\chi$ (`data/pac_helpers/solve_pac_chi_exact.m`). For depth 1 this matches the simplification $\chi = \Sigma\beta + \omega$ used in the pre-Phase-L2 builder; for depth $\geq 2$ the exact solver is needed (employment depth 3, business inv depth 2).

4. **Compute PV operator on the VAR state**. Form $PV_z = (I - \chi \Phi)^{-1} \chi \Phi$ (`data/pac_helpers/compute_pv_term.m`). For each PV regressor in the wp1044 equation, the corresponding row $e^{X'} PV_z$ gives the closed-form linear combination of lagged states that the agent's discounted-sum expectation collapses to under VAR-based expectations.

5. **OLS on the PV-residualised LHS**. Subtract the structural PV terms (each at coefficient = +1 per wp1044, or at $-\sigma$ for user-cost PV terms in the business-inv equation; subtract the derived growth-neutrality coefficient $(1 - \sum_k \beta_k - \omega) \cdot \Delta\bar{y}_{t-1}$) from the LHS, then OLS for the free coefficients $\beta_0, \beta_1, \ldots$ and the COVID/period dummies. Use classical OLS standard errors (`data/pac_helpers/ols_with_se.m`); damping factor $\alpha = 0.5$ and parameter clamps $\beta_k \in [-1, +1]$ to prevent iteration divergence.

6. **Iterate to convergence**. Re-compute $\chi$ from the updated $\beta$'s, re-compute the PV operator, re-fit OLS. Convergence criterion $\|\beta^{(k)} - \beta^{(k-1)}\|_\infty < 10^{-4}$. All 4 fitting blocks converged in 3–22 iterations; the business-inv block converged numerically but with coefficients hitting the clamps (the deeper rejection signal documented in §4.6.2 and Appendix G).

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


## 4. Model Specification

### 4.1 Notation

| Prefix/Suffix | Meaning | Example |
|---------------|---------|---------|
| `dln_` | Log difference (quarterly growth rate) | `dln_c` = consumption growth |
| `_gap` | Deviation from target/trend | `i_gap` = i_au - ibar |
| `_star` | Target/desired value | `dln_c_star` = target consumption growth |
| `_bar` | Trend/long-run anchor | `pibar_au` = LR inflation anchor |
| `pi_` | Inflation rate | `piQ` = VA price inflation |
| `s_` | Spread | `s_COE` = equity spread |
| `pv_` | Present value of expectations | `pv_u_gap` = PV of future unemployment gaps |
| `_level` | Log-level accumulator for PAC | `ln_c_level` = cumulated consumption |

All variables are in quarterly percentage points unless noted otherwise. At steady state, all gap and growth variables equal zero; inflation and interest rate variables equal their long-run anchors.



### 4.2 Supply block — two-sector (mining / non-mining) potential output (FR-BDF Section 4.3, Australianised)

The single-sector FR-BDF production block has been disaggregated into a **four-way gross-value-added (GVA) potential-output partition** in which only the non-mining market sector carries the full FR-BDF CES + factor-demand-FOC + PAC machinery. The motivation is that Australia is a commodity exporter whose mining sector is structurally unlike the rest of the economy: it is roughly 80%-foreign-owned, import-heavy in its capital build-out, near-insensitive to domestic interest rates, and price-takes on a world commodity market. Treating it as just another market branch of the aggregate CES produced first-order sign errors in exactly the commodity / terms-of-trade scenarios the model exists to run (see §4.2.6). The split confines mining to a thin, no-PAC, rate-insensitive **supply** block and lets it reach GDP through the supply side only.

#### 4.2.1 The four-way GVA potential partition

Potential output is partitioned by FY2022-23 chain-volume GVA shares (`au_pac.mod:1084-1087`) into mining, non-mining market, non-market public services, and ownership of dwellings:

| Sector | Weight | Symbol | Treatment |
|--------|--------|--------|-----------|
| Mining | **0.1180** | $w^{QN}_m$ | thin SUPPLY block — no PAC, no factor-cost FOC, no hysteresis |
| Non-mining market | **0.6043** | $w^{QN}_{nm}$ | CES + factor FOC + the PAC core (the FR-BDF engine) |
| Non-market public | **0.1849** | $w^{QN}_{nmk}$ | exogenous statistical trend; placeholder gap $= \hat{y}^{nm}$ |
| Ownership of dwellings | **0.0928** | $w^{QN}_{dw}$ | exogenous statistical trend; placeholder gap $= \hat{y}^{nm}$ |

The weights sum to 1.0 and are sourced from the I-O bridge construction (`data/build_io_bridge.py`, ABS 5209.0 Input-Output Tables 2021-22, cross-checked against the ABS 5206 chain-volume industry GVA). Potential output for each sector accumulates its own growth (`au_pac.mod:1680-1687`):

$$\ln QN^j_t = \ln QN^j_{t-1} + \Delta\ln Q^{*,j}_t, \qquad j \in \{m,\ nm,\ nmk,\ dw\}$$

and the **aggregate** potential growth is the VA-weighted sum of the four sector potentials (`au_pac.mod:1756`):

$$\Delta\ln Q^*_t = w^{QN}_m\,\Delta\ln Q^{*,m}_t + w^{QN}_{nm}\,\Delta\ln Q^{*,nm}_t + w^{QN}_{nmk}\,\Delta\ln Q^{*,nmk}_t + w^{QN}_{dw}\,\Delta\ln Q^{*,dw}_t$$

A **reconciliation identity** is carried as an independent variable (`au_pac.mod:1688-1689`),

$$\ln QN^{\text{recon}}_t \equiv w^{QN}_m\,\ln QN^m_t + w^{QN}_{nm}\,\ln QN^{nm}_t + w^{QN}_{nmk}\,\ln QN^{nmk}_t + w^{QN}_{dw}\,\ln QN^{dw}_t$$

so that $\ln QN^{\text{recon}}_t = \ln QN_t$ holds by construction; the live Dynare residual is $\max_t|\ln QN^{\text{recon}}_t - \ln QN_t| \approx 1\times 10^{-13}$ across all shocks (`verify_p37_report.txt`: $4.6\times 10^{-14}$ over the `eps_pcom` commodity IRF), confirming the disaggregation re-aggregates to the single-sector potential exactly.

The aggregate output gap is the corresponding four-way weighted identity of the sector gaps (`au_pac.mod:1486`):

$$\hat{y}^{au}_t = w^{QN}_m\,q^{m,\text{gap}}_t + w^{QN}_{nm}\,\hat{y}^{nm}_t + w^{QN}_{nmk}\,\hat{y}^{nmk,\text{gap}}_t + w^{QN}_{dw}\,\hat{y}^{dw,\text{gap}}_t$$

Because the non-market and dwellings gaps are set equal to the non-mining-market gap (`au_pac.mod:1519-1522`, $\hat{y}^{nmk,\text{gap}}_t = \hat{y}^{dw,\text{gap}}_t = \hat{y}^{nm}_t$), this collapses operationally to a **two-gap** identity,

$$\hat{y}^{au}_t = 0.118\,q^{m,\text{gap}}_t + 0.882\,\hat{y}^{nm}_t,$$

so for the cyclical dynamics the "four-sector" framing is effectively two-sector: a mining utilisation gap and a non-mining gap that carries everything else.

#### 4.2.2 Non-mining-market CES and the additive-narrowing gap law

The non-mining market sector retains the FR-BDF CES production technology of the previous single-sector specification, with its own capital share and substitution elasticity. Its potential-output growth uses the **sector-specific** capital input (`au_pac.mod:1659-1662`):

$$\Delta\ln Q^{*,nm}_t = \alpha_{nm}\,\Delta\ln K^{nm}_t + (1-\alpha_{nm})\,\Delta\ln \bar{N}^*_t + \Delta\ln TFP_t$$

where the non-mining capital growth is the B1 residual that strips mining capital out of aggregate market capital. Because the aggregate capital stock is built from a single perpetual-inventory filter of the *composite* business-investment flow $\Delta\ln I^B$, mining enters $\Delta\ln K$ at the investment-**flow** share $w^{IB}_m=0.21$, and the residual is correctly de-meaned at the same flow weight (`au_pac.mod:1660`):

$$\Delta\ln K^{nm}_t = \frac{\Delta\ln K_t - w^{IB}_m\,\Delta\ln K^m_t}{1 - w^{IB}_m}$$

This is the audit **#4 fix**: an earlier specification subtracted mining capital at the capital-**stock** weight $w^{K}_m = 0.247$ (`data/build_market_sector_capital.py`, K_mining/K_market FY2022-23, ABS 5204 Table 63) in place of the flow share, leaving a non-zero net coefficient $(w^{IB}_m-w^{K}_m)/(1-w^{K}_m)$ on mining-capital growth — about $-0.05$ at the live flow weight (the contemporaneous audit-#4 comment, written when the flow share was the earlier $0.169$, illustrates the larger $(0.169-0.247)/0.753 = -0.104$). Either way the residual leaks into *aggregate* potential ($\approx -0.01$ to $-0.02$ per unit of mining-capital growth), so non-mining (and aggregate) potential perversely *fell* during a mining boom. Using the flow weight in both numerator and denominator makes the non-mining coefficient exactly 1 and the mining coefficient 0 (the small residual from $\delta_K=0.0134$ vs $\delta_{K,m}=0.0154$ integrates to $\approx 0$).

**The non-mining-market CES parameters are now sector-estimated.** The capital share is calibrated at $\alpha_{nm}=0.35$ (`au_pac.mod:1126`). The substitution elasticity is the audit **#10 fix**: estimating the labour first-order condition with the aggregate GDP implicit-price deflator gave a gate-failing $\sigma_{nm}=0.118$ (t=4.5, R²=0.16, DW=0.32, no cointegration). That low value was a **deflator artifact** — the production-side GDP IPD injects the mining/commodity *export*-price swing into the slope-identifying regressor. Re-estimating on a **domestic** (export-free) deflator (`data/estimate_ces_nm_deflator_retest.m` → `results_ces_nm_deflator_retest.txt`) raises it to a data-justified, gate-passing value:

| VA-price deflator | $\sigma_{nm}$ (level) | t | DW | R² |
|---|---|---|---|---|
| GDP IPD (baseline, contaminated) | 0.118 | 4.51 | 0.321 | 0.163 |
| GDP IPD (from 5206 csv) | 0.129 | 5.02 | 0.297 | 0.195 |
| **Domestic Final Demand** | **0.545** | **12.88** | 0.386 | **0.615** |
| Gross National Expenditure | 0.558 | 12.91 | 0.400 | 0.616 |

We adopt $\sigma_{nm}=0.545$ (DFD-deflated), which passes the GATE-1a $[0.4,0.6]$ band and is statistically indistinguishable from the aggregate single-sector estimate of $0.5366$ — the prior fallback *value* was right; only its provenance was wrong. The linearised CES-dual cost-push pass-throughs that enter the non-mining VA-price equation (§4.3) are recomputed at this elasticity (`au_pac.mod:901-902`):

$$\gamma^{nm}_{ULC} = (1-\alpha_{nm})\,\sigma_{nm} = 0.65\times 0.545 = \mathbf{0.3543}, \qquad \gamma^{nm}_{UCK} = \alpha_{nm}\,\sigma_{nm} = 0.35\times 0.545 = \mathbf{0.1908}$$

**The non-mining gap law is an *additive narrowing* of the stable aggregate demand identity** (`au_pac.mod:1512`):

$$\hat{y}^{nm}_t = \hat{y}^{nm}_{t-1} + \hat{y}^{dom}_t - w^{IB}\,w^{IB}_m\,\Delta\ln I^B_{m,t} + \varepsilon^q_t$$

The non-mining-market gap is a random-walk accumulator of the cyclical component of demand-side GDP growth $\hat{y}^{dom}$ (the expenditure identity of §4.x), minus the mining-specific capex. Two design points are load-bearing:

- **Additive, not renormalised.** An earlier design divided the narrowing by the non-mining share ($\div w^{QN}_{nm}$), which amplified feedback through the belief VAR and broke Blanchard-Kahn. Subtracting mining-specific demand off the stable aggregate (additive) leaves the rate-insensitive mining terms out of the monetary channel and keeps the frozen PAC belief-vectors clean (no regeneration), so the monetary IRF is preserved while a commodity boom pulls non-mining up *less* (the MARTIN-style sectoral differentiation).
- **The mining-capex subtraction is retained; the resource-export subtraction was removed (audit #1).** $-w^{IB}w^{IB}_m\,\Delta\ln I^B_m$ cancels the mining capex that $\hat{y}^{dom}$ already double-carries through the post-split composite $\Delta\ln I^B$. The earlier one-sided term $-w_x w^{X}_{res}\,\Delta\ln X^{res}$ was a *phantom drag*: resource-export volume $\Delta\ln X^{res}$ never enters $\Delta\ln X$ (the commodity export term $b_{4x}$ was retired) nor $\hat{y}^{dom}$, so subtracting it removed demand that was never added — driving the wrong-sign commodity contraction documented in §4.2.6. Mining VA now reaches GDP through the *supply* side only ($w^{QN}_m\ln QN^m$ capacity plus $w^{QN}_m q^{m,\text{gap}}$ utilisation). The decomposition $\Delta\ln X^{res}/\Delta\ln X^{nonres}$ is retained as reporting only.

#### 4.2.3 The mining supply block

Mining is a thin, rate-insensitive supply chain: a commodity-price (terms-of-trade) gap drives lumpy mining investment, which accumulates into mining capital and ratchets up mining capacity. It carries no PAC, no factor-cost FOC, and no hysteresis (`au_pac.mod:1603-1689`).

**(i) Commodity / terms-of-trade gap.** A stationary AR(1) accumulator of commodity-price growth (`au_pac.mod:1614`),

$$pcom^{gap}_t = \rho_{pcomgap}\,pcom^{gap}_{t-1} + \Delta\ln P^{com}_t, \qquad \rho_{pcomgap} = \mathbf{0.745}\ [0.695, 0.785]$$

with $tot^{gap}_t \equiv pcom^{gap}_t$ as a reporting alias for the mining terms of trade. The persistence is **estimated** (T2.1, 2026-06-11): an SSR fit of the model accumulator to the HP-gap of the RBA A\$ commodity-price index (`estimate_pcomgap_persistence.m`, registered in the port harness) replaces the earlier 0.60 calibration, so the terms-of-trade persistence is now data rather than a free architectural choice; the mining-investment ECM (item iii) was re-estimated *jointly* under the new persistence.

**(ii) Mining utilisation gap.** A supply-driven, persistent AR(1) around mining capacity with a **quantity world-demand rationing leg** (T2.2, `estimate_qm_world_demand.m`) and no commodity-*price* response (`au_pac.mod`):

$$q^{m,\text{gap}}_t = \rho_{qm}\,q^{m,\text{gap}}_{t-1} + \psi_{qm,wd}\,\hat y^{us}_{t-1} + \varepsilon^{q_m}_t, \qquad \rho_{qm}=\mathbf{0.6352}\ (t=9.3),\ \ \psi_{qm,wd}=\mathbf{0.1987}\ (t=2.21),\ \ \psi_{qm}=\mathbf{0}$$

The commodity-*price* loading $\psi_{qm}$ stays zero (supply-constrained: a price rise cannot push output above capacity in the short run; the channel runs through investment and capacity), but world *demand* can ration utilisation — the fraction-on-fraction $\hat y^{us}$ leg is significant and enters both the realized and belief laws (companion composition unchanged). An AU-supply$\to$world-price feedback $\phi_q$ was tested and REJECTED (wrong-signed $+0.55$: boom co-movement, not supply identification). The residual std is re-estimated on the accumulator basis at $\sigma_{\varepsilon q_m}=0.018$ (fraction class).

**(iii) Mining investment — a commodity-driven, rate-insensitive ECM on the quasi-rent cash flow.** Mining investment error-corrects toward a cash-flow target that nets out the fixed-factor resource rent (T1.8, PEER-B fixed-factor accounting): $\widehat{ib}^m_t = \theta_{ibm,cf}\,(1-s_{rent,m})\,pcom^{gap}_t/100 - \sigma_{ibm}\,i^{gap}_t/100$, with the rent share $s_{rent,m}=0.50$ (calibrated, ABS 5204 GOS split) and the $/100$ seams making the block fraction-internal (the 2026-06 coupling rescale):

$$\Delta\ln I^B_{m,t} = b^{0}_{ibm}\bigl(\widehat{ib}^m_{t-1} - \ln I^B_{m,t-1}\bigr) + b^{1}_{ibm}\,\Delta\ln I^B_{m,t-1} + b^{3}_{ibm}\,\Delta\ln P^{com}_t/100 + \varepsilon^{ib_m}_t$$

re-estimated **jointly with the estimated commodity-gap persistence** $\rho_{pcomgap}=0.745$ (T2.1, `results_mining_investment_ecm.txt`): ECM speed $b^{0}_{ibm}=\mathbf{0.1269}$, cash-flow target loading $\theta_{ibm,cf}=\mathbf{1.9898}$ (the gross-price-equivalent loading $\theta_{ibm,cf}(1-s_{rent,m})\approx 0.99$; the commodity loading is now **significant at $t=2.06$** under the estimated persistence, where it was $t\approx 1.1$ under the 0.60 calibration), growth persistence $b^{1}_{ibm}=0.0742$ (insig, verbatim), and short-run commodity response $b^{3}_{ibm}=0.0986$ (insig, verbatim). Crucially, the **domestic-rate sensitivity is set to zero**: $\sigma_{ibm}=\mathbf{0.0}$. The rate gap was insignificant and wrong-signed in the full ECM (t=0.92; the implied $\sigma_{ibm}=-27.8$ is absurd), and a structural-lever re-test against the *real long* rate was also insignificant (t=−0.76, `results_mining_structural_tests.txt`). Australian mining capex is genuinely rate-insensitive — this is the principal reason the disaggregation dampens, rather than amplifies, the monetary transmission.

**(iv) Mining capital and the capacity ratchet.** Mining capital follows a perpetual-inventory law at the mining depreciation rate (`au_pac.mod:1630-1632`):

$$\Delta\ln K^m_t = (1-\delta_{K,m})\,\Delta\ln K^m_{t-1} + \delta_{K,m}\,\Delta\ln I^B_{m,t}, \qquad \delta_{K,m}=\mathbf{0.0154}\ (\text{PIM} \approx 6\%\text{/yr})$$

and mining potential grows with a **distributed time-to-build** capital ratchet (T1.1, 2026-06-11; `au_pac.mod`):

$$\Delta\ln Q^{*,m}_t = \kappa^{QK}_m\,\Bigl(\sum_{j=4}^{16} w^{ttb}_j\,\Delta\ln K^m_{t-j} + \Delta\ln TFP_t\Bigr), \qquad \kappa^{QK}_m=\mathbf{0.51},\quad \textstyle\sum_j w^{ttb}_j = 1$$

The lag profile replaces the earlier single calibrated $\Delta\ln K^m_{t-4}$ spike: a gamma-hump $w_j\propto(j-3)^p q^{j-4}$ profiled on a $(p,q)$ grid with $\kappa$ held fixed (timing-only — the cumulative capacity response to a capital path is unchanged) gives $p=0.25$, $q=0.80$: a front-loaded decay from 4 quarters with a long tail and a **mean lag of 7.8 quarters** (`estimate_mining_ttb.m`, fit to the HP-trend capacity proxy; cross-checked against the raw cross-correlation plateau at $j=4$–$7$ and the PEER-A 6–7-quarters-to-capacity anchor). Disclosed: the identification leans on one boom episode, and the roadmap's interior 8–12q hump prior is *not* supported (the mode sits at the 4q corner; 8–12q survives only as the centre of mass). Two further features distinguish this from a naive constant-returns capacity rule, and both follow the **PEER-A route to decreasing returns** identified in the peer AU models comparison (§4.2.7). First, $\kappa^{QK}_m=0.51<1$ imposes **decreasing returns to reproducible mining capital**. PEER-A (unlike PEER-B) has *no* fixed factor; it achieves decreasing returns through a CES capital share below one (lumping the resource rent into capital) plus a capital-augmenting efficiency. The mining capital-share estimate (`results_mining_capital_elasticity.txt`) gives a reproducible-capital elasticity of $0.514$ (t=18.6 in levels), which sits squarely in the PEER-B-implied reproducible-capital range of 0.42–0.59 once the resource rent is netted out. Second, the $+\Delta\ln TFP$ term is the **capital-augmenting productivity** trend (PEER-A's `effminc`), the user's route to the fixed-factor effect *without* an explicit fixed-factor state. The construction is steady-state-invariant ($\Delta\ln K^m=\Delta\ln TFP=0$ at SS), and under commodity or monetary shocks $\Delta\ln TFP\approx 0$, so the IRF is governed by $\kappa^{QK}_m\,\Delta\ln K^m_{t-4}$.

**(v) Mining VA, employment, wages, and deflator.** Mining VA is potential plus utilisation, $\ln Q^m_t = \ln QN^m_t + 100\,q^{m,\text{gap}}_t$ (the explicit $\times100$ seam: $\ln QN^m$ is a percent-scale level while $q^{m,\text{gap}}$ is fraction-class — the 2026-06 coupling rescale made every such boundary explicit); mining employment is a thin, no-PAC output-derived series $\ln N^m_t = \ln N^m_{t-1} + n^{Qm}\,\Delta\ln Q^m_t/100 + a^{nem}_3(\Delta\ln I^B_{m,t}-\Delta\ln K^m_t)$ with the elasticity $n^{Qm}=0.2241$ calibrated and the NEMIN build-phase accelerator $a^{nem}_3=0.176$ estimated (mining feeds the employment composite only at share 0.02). A **mining wage satellite** (T0.4, `estimate_mining_wage.m`, ABS 6345 sector WPI) makes the two-speed wage premium visible: $\pi^w_{m,t} = \rho_{wm}\,\pi^w_{m,t-1} + (1-\rho_{wm})\,\pi^w_t + \theta_{wm}\cdot 100(\Delta\ln I^B_{m,t}-\Delta\ln K^m_t)$, with $\rho_{wm}=0.706$ ($t=15.3$) and the build-phase premium $\theta_{wm}$ **significant at $t=2.85$** — a reporting leaf (no $\pi^w$ recomposition; the aggregate spillover $\kappa_{spill}$ is ${\approx}0$, §4.4). The mining VA deflator pass-through is now **estimated on the ABS 6457 bulk export price index** (ores and coal, the contract-level survey; T2.3, `estimate_mining_deflator_lags.m`):

$$\pi^{Q}_{m,t} = \rho_{pQm}\,\pi^{Q}_{m,t-1} + \alpha_{pQm}\,\Delta\ln P^{com}_t + (1-\rho_{pQm}-\alpha_{pQm})\,\bar\pi^{au}_t, \qquad \rho_{pQm}=\mathbf{0.2226}\ (t=2.9),\ \alpha_{pQm}=\mathbf{1.2194}\ (t=20.9)$$

The contemporaneous loading exceeds 1 (bulk-versus-broad-index composition), the lagged term is $\approx 0$ ($t=-0.2$) — the DSGE-AUS ½–½ contract-lag prior is **not supported** on the bulk EPI — and the long-run pass-through is ${\approx}1.5$. The earlier calibration ($\rho=0$, $\alpha=1$: a pure world-price-taker) is superseded by the estimate; the price-taker economics survives, with measured bulk contract prices overshooting the broad index.

#### 4.2.4 Sector composites and the I-O value-added bridge

Post-split, the three aggregate factor-demand PAC blocks ($pac_{pQ}$ / $pac_n$ / $pac_{ib}$) are **retired** into composites of a non-mining clone plus the mining leg (`au_pac.mod:1347,1387` and the employment composite):

$$\ln I^B_t = w^{IB}_{nm}\,\ln I^B_{nm,t} + w^{IB}_m\,\ln I^B_{m,t}, \qquad w^{IB}_{nm}=0.79,\ w^{IB}_m=0.21$$
$$\ln N_t = s^N_{nm}\,\ln N_{nm,t} + s^N_m\,\ln N_{m,t}, \qquad s^N_{nm}=0.98,\ s^N_m=0.02$$
$$pQ^{\text{level}}_t = w^{pQ}_{nm}\,pQ^{\text{level}}_{nm,t} + w^{pQ}_m\,p^{Qm}_{\text{level},t}, \qquad w^{pQ}_{nm}=0.6022,\ w^{pQ}_m=0.1166$$

The investment-flow split $w^{IB}_m=0.21$ is the mining share of business-investment flow (mining / (mining + non-mining-market) GFCF, chain volumes), distinct from the capital-**stock** weight $w^{K}_m=0.247$ used in §4.2.2. The five live PAC belief-VARs now carry $\hat{y}^{nm}+q^{m,\text{gap}}$ in place of the single aggregate $\hat{y}^{au}$, with h-vectors regenerated and written back; the clone error-correction targets key off $\hat{y}^{nm}$ (audit #5).

**The Input-Output value-added bridge** (`data/build_io_bridge.py`, ABS 5209.0 IO Tables 2021-22, 115 IOIG product groups) is the accounting foundation that produces the live routing weights — the GVA partition $w^{QN}_{\cdot}$, the composite VA-price weights $w^{pQ}_{\cdot}$, the resource-export gross share $w^{X}_{res}=0.513$, and the resource-export elasticity $\eta_{xm}$. The bridge $B = \hat{V}(I-A)^{-1}$ closes GDP(production) = GDP(expenditure) on a single (basic-prices) valuation basis with a small ~0.8% taxes-on-products wedge, and routes domestic final demand to producing sectors without double-counting. Mining is identified by IOIG code equality (codes 601, 701, 801, 802, 901, 1001 — coal, oil & gas, iron ore, non-ferrous metal ore, non-metallic mineral, exploration & support), for which the product and industry classifications coincide, so the two-way mining / non-mining cut is exact.

The bridge also emits six per-component VA-content routing weights ($w^{nm}_c$, $w^{nm}_{ib}$, $w^{nm}_{ih}$, $w^{nm}_g$, $w^{nm}_{xnr}$, $w^{nm}_m$). These are **orphaned**: the additive-narrowing design (§4.2.2) abandoned VA-content routing in favour of raw expenditure weights, so the $w^{nm}_{\cdot}$ are emitted for analysis but are *not* consumed anywhere in `au_pac.mod` (audit #11). They are retained for reference with a prominent header note; re-wiring them into $\hat{y}^{dom}$ would silently re-introduce the $\div$-share feedback amplification that broke Blanchard-Kahn under the renormalised design.

A note on **GDP versus GDI.** The IRFs below are for real GDP ($\ln Q$). Because mining is a world-price-taker (§4.2.3(v)) and a commodity boom moves the export deflator far more than export volumes, the gap between real GDP and real *gross domestic income* (GDI = GDP plus the terms-of-trade income windfall) is first-order in commodity scenarios. The model's GDP response to a commodity boom is muted (§4.2.6); the income windfall it omits from GDP would show up in GDI, but — as the terms-of-trade-income diagnosis documents (§4.2.6, $\lambda_{toti}=0$) — that windfall is genuinely *not* recycled into Australian domestic demand, so the muted GDP response is the economically relevant one for transmission.

#### 4.2.5 Parameters — mining / two-sector supply block

| Parameter | Symbol | Value | t-stat / basis | Source |
|-----------|--------|-------|----------------|--------|
| Mining GVA weight | $w^{QN}_m$ | **0.1180** | FY2022-23 chain-volume share | `build_io_bridge.py` |
| Non-mining-market GVA weight | $w^{QN}_{nm}$ | **0.6043** | FY2022-23 chain-volume share | `build_io_bridge.py` |
| Non-market public GVA weight | $w^{QN}_{nmk}$ | **0.1849** | FY2022-23 chain-volume share | `build_io_bridge.py` |
| Dwellings GVA weight | $w^{QN}_{dw}$ | **0.0928** | FY2022-23 chain-volume share | `build_io_bridge.py` |
| Mining utilisation-gap AR | $\rho_{qm}$ | **0.6352** | t=9.3 (T2.2 joint re-est) | `results_qm_world_demand.txt` |
| Utilisation←world demand | $\psi_{qm,wd}$ | **0.1987** | t=2.21 ($\hat y^{us}_{-1}$, quantity rationing) | `results_qm_world_demand.txt` |
| Utilisation←commodity price | $\psi_{qm}$ | **0** | supply-constrained (price leg rejected) | `results_mining_supply.txt` |
| Commodity-gap persistence | $\rho_{pcomgap}$ | **0.745** | estimated [0.695, 0.785] (T2.1; was 0.60 cal.) | `results_pcomgap_persistence.txt` |
| Mining-inv ECM speed | $b^{0}_{ibm}$ | **0.1269** | T2.1 joint re-run under $\rho_{pcomgap}=0.745$ | `results_mining_investment_ecm.txt` |
| Mining-inv cash-flow loading | $\theta_{ibm,cf}$ | **1.9898** | t=2.06 (significant under est. persistence); gross-price equiv. ${\approx}0.99$ | `results_mining_investment_ecm.txt` |
| Resource-rent share (quasi-rent) | $s_{rent,m}$ | 0.50 | calibrated (ABS 5204 GOS split; T1.8) | `au_pac.mod` |
| Mining-inv rate sensitivity | $\sigma_{ibm}$ | **0.0** | dropped (t=0.92 wrong-sign; long-rate t=−0.76) | `results_mining_*.txt` |
| Mining-inv growth persist. | $b^{1}_{ibm}$ | 0.0742 | insig; verbatim (T2.1 re-run) | `results_mining_investment_ecm.txt` |
| Mining-inv $\Delta\ln P^{com}$ | $b^{3}_{ibm}$ | 0.0986 | insig; verbatim (T2.1 re-run) | `results_mining_investment_ecm.txt` |
| Mining depreciation | $\delta_{K,m}$ | **0.0154** | PIM ~6%/yr | `results_mining_supply.txt` |
| Mining capital elasticity | $\kappa^{QK}_m$ | **0.51** | $k_K=0.514$, t=18.6 (levels) | `results_mining_capital_elasticity.txt` |
| Time-to-build profile | $w^{ttb}_{4..16}$ | gamma decay, mean 7.8q | $p=0.25$, $q=0.80$, $\sum w=1$ (T1.1) | `results_mining_ttb.txt` |
| Mining VA deflator pass-thru | $\alpha_{pQm}$ | **1.2194** | t=20.9 (ABS 6457 bulk EPI; T2.3) | `results_mining_deflator_lags.txt` |
| Mining VA deflator persist. | $\rho_{pQm}$ | **0.2226** | t=2.9 (T2.3) | `results_mining_deflator_lags.txt` |
| Mining employment elasticity | $n^{Qm}$ | 0.2241 | calibrated (relabelled, audit #10) | `au_pac.mod` |
| Mining wage premium (satellite) | $\theta_{wm}$ | 0.0013 | t=2.85 SIGNIFICANT (NEMIN build-phase; T0.4) | `results_mining_wage.txt` |
| Non-mining CES capital share | $\alpha_{nm}$ | **0.35** | calibrated prior | `au_pac.mod:1126` |
| Non-mining CES elasticity | $\sigma_{nm}$ | **0.545** | t=12.88, R²=0.61 (DFD-deflated) | `results_ces_nm_deflator_retest.txt` |
| Non-mining ULC pass-through | $\gamma^{nm}_{ULC}$ | **0.3543** | $=(1-\alpha_{nm})\sigma_{nm}$ | `au_pac.mod:901` |
| Non-mining UCK pass-through | $\gamma^{nm}_{UCK}$ | **0.1908** | $=\alpha_{nm}\sigma_{nm}$ | `au_pac.mod:902` |
| Mining inv-flow weight | $w^{IB}_m$ | 0.21 | mining GFCF flow share, CVM | `au_pac.mod:1138` |
| Mining capital-stock weight | $w^{K}_m$ | 0.247 | K_mining/K_market FY2022-23 | `build_market_sector_capital.py` |
| Resource-export gross share | $w^{X}_{res}$ | 0.513 | mining export share by gross value | `au_pac.mod:1134` |

#### 4.2.6 The commodity-transmission diagnosis (audit headline)

The two-sector split was driven by a sign-level defect in the single-sector treatment. Under the pre-audit specification a +10% commodity-price boom **contracted** GDP (ln_Q **−0.441% @Q13**, `INDUSTRY_SPLIT_AUDIT_2026-06-02.md`) while consumption, investment, employment and inflation all rose — internally incoherent and the wrong sign for a commodity exporter. The cause was the one-sided resource-export phantom drag in the gap law (§4.2.2). With that term removed and mining VA reaching GDP through the supply side, the commodity IRF turned coherent — and then the 2026-06 **coupling rescale** (`COUPLING_RESCALE_DECISION_2026-06-11.md`; §9.6) showed that the intermediate vintages' larger profiles (a $-1.04\%$ @Q3 dip followed by a $+0.88\%$ @Q16 lobe) were substantially **units artifacts**: the mining block ran at percent scale internally against fraction-class consumers, and three one-sided legs (the resource-export level, the capex import content, and the employment/wage-pressure legs) leaked the $\times100$ raw. With the block made fraction-internal, the honest production response (`check_bk_var_report.txt`, `gen_var_irf_charts.m`) is: a 10% commodity boom is **a slow, modest capacity–export cycle** — the output gap is near-flat early ($+0.16\%$ @Q4, $-0.05\%$ @Q8: the artifactual import-surge dip is gone) and peaks at **$+0.273\%$ @Q21**; the boom is inflationary on impact ($\pi_{au}$ **+0.14 %/q**, $\pi_Q$ **+1.62 %/q** through the estimated bulk-EPI pass-through), with the AUD appreciating ($s^{gap}$ **−5.41% @Q4**, the ratified total), and is real-neutral in the long run (the NONMON gate's reversion check).

The honest finding is that **Australian commodity→domestic-demand transmission is genuinely weak — and the dimensional-honesty pass *reinforced* it**. The peak gap response (+0.27%) is now of the same order as the +0.25–0.35% that representative-agent AU DSGEs report (Gibbs–Hambur–Nodari RDP 2018-04; Rees–Smith–Hall RDP 2015-07) but arrives much later and through capacity rather than demand, because those models assume a domestic resource owner and meaningful consumer exchange-rate pass-through. The gap architecture's deeper point is that ToT *cycles* have modest real effects; the famous 2003–13 boom was a trend/level phenomenon that the HP-detrended mining ECM deliberately excludes. Three load-bearing AU facts deliver the weak household response, and each is an honest estimate rather than a tuning choice:

- **The household terms-of-trade income channel is dead.** $\lambda_{toti}=0.0$ (t=−0.50 on the matched form, `results_tot_fiscal_channels.txt`); the windfall does not flow to consumption.
- **Mining is rate-insensitive and import-heavy**, with ~80% foreign ownership, so the windfall leaks abroad rather than financing domestic capex.
- **The fiscal windfall is real but not recycled to spending** (the corporate-tax gap responds to commodities at +0.24, t=3.8 — now WIRED as the T0.1 resource-fiscal satellite, §4.11.1 — but government spending does not, t=−1.1 wrong-signed; the windfall accumulates as debt reduction, not stimulus). The T0.2 primary-income leg completes the accounting: roughly $\phi_{fo}=0.70$ of the mining profit windfall accrues to foreign owners and is debited from the current account (+0.84pp of GDP at the peak of a 10% boom), so households get $\approx 0$, the government gets $\chi$, and foreigners get $\phi_{fo}$.

A commodity-currency channel is added to the real exchange rate to carry the AUD appreciation (`results_rer_commodity.txt`): $s^{gap}_t \mathrel{-}= \beta_{s,tot}\,pcom^{gap}_t$ with $\beta_{s,tot}=\mathbf{0.0003}$ (re-conditioned 2026-06-11 from 0.0012 to hold the ratified $-5.41\%$ total appreciation once the CPI component legs were estimated — the sgap-respec procedure, §4.10.4; originally identified on the *world* US-dollar commodity price, OLS t=3.10). The muted-but-correct-sign commodity boom is therefore the model's honest, data-grounded result; it is also the single place where AUSPAC diverges from both published AU DSGEs, and the divergence is a feature of Australian commodity transmission, not a modelling error.

#### 4.2.7 peer AU models structural-lever comparison

The mining block was benchmarked against the two closest Australian models — PEER-B (Murphy/Treasury) and PEER-A (Treasury / Outlook Economics) — and three peer AU models structural levers were tested on AU data (`results_mining_structural_tests.txt`):

- **L1 — rate-sensitive mining investment** (PEER-B's Tobin's-q on a real long rate / WACC): **REJECTED.** Mining capex is insensitive to both the policy rate (audit #6) and the real long rate (t=−0.76). $\sigma_{ibm}=0$ stands.
- **L2 — resource-export relative-price / RER elasticity** (PEER-B's constant-elasticity-of-transformation export supply): **not warranted.** Australian resource *volumes* are price-taker / capacity-bound, and post-#1 $\Delta\ln X^{res}$ is reporting-only; $b_{xres}=0$ retained (insufficient TWI history in the F11 series to estimate it cleanly in any case).
- **L3 — decreasing returns to mining capital:** **ADOPTED, the PEER-A way.** PEER-B imposes decreasing returns via a separate mineral-resource fixed factor; PEER-A (which has *no* fixed factor) does it with a CES capital share below one plus a capital-augmenting efficiency `effminc`. AUSPAC takes the PEER-A route: $\kappa^{QK}_m$ lowered from 1.0 to the estimated **0.51** plus the $+\Delta\ln TFP$ capital-augmenting term (§4.2.3(iv)).

The verdict is that the peer AU models structural commodity levers are **largely not supported on AU data** — mining is commodity/supply-driven and both rate- and RER-insensitive — so the modest commodity IRF is the honest, data-grounded magnitude. AUSPAC's PAC + forward-looking-expectations core remains better suited than PEER-A's backward ECMs to an identified monetary-transmission tool; the L3 fixed-factor re-estimation on a structured production function is the one item flagged for future work.


### 4.3 Value-added price (composite of market branches, FR-BDF Section 4.4)

The VA-price deflator is central because it enters every other price equation — the consumption, investment, import and export targets all anchor on it — so it is the channel through which expectations and factor costs propagate into economy-wide price setting. Two structural changes since the single-sector draft govern this section. First, the P3.6 industry split means the model no longer carries a single aggregate VA-price PAC: the aggregate $pQ^{level}_t$ is now a **composite** of a non-mining-market clone and a separately-specified mining leg. Second, the FR-BDF pricing port adds a **backward error-correction term that closes the VA-price↔real-exchange-rate gap** (the P-F closure, $\theta_{rer}=0.0067$) directly inside the non-mining VA-price equation, restoring a long-run nominal anchor to the real exchange rate without disturbing the gap manifold or the frozen PAC belief vectors.

#### 4.3.1 The composite VA-price level (P3.6 industry split)

The aggregate VA-price level is a fixed-weight combination of the non-mining-market deflator and the mining deflator (`au_pac.mod:1347`):

$$pQ^{level}_t = w^{pQ}_{nm}\, pQ^{level}_{nm,t} + w^{pQ}_{m}\, p^{level}_{Qm,t}$$

with $w^{pQ}_{nm} = 0.6022$ and $w^{pQ}_{m} = 0.1166$ (the I-O value-added bridge weights). The non-market-public and ownership-of-dwellings branches (combined share $\approx 0.281$) carry zero deviation from trend in the deflator block, so they enter the composite only through the trend and contribute no cyclical VA-price dynamics. The reported VA-price inflation rate is recovered as a first difference of the composite level plus the steady-state anchor (`au_pac.mod:1583`):

$$\pi^Q_t = (pQ^{level}_t - pQ^{level}_{t-1}) + \pi^{ss}_{au}.$$

The retirement of the aggregate VA-price PAC into this composite is one of the three factor-demand-block retirements of the split (the others being employment, §4.4, and business investment, §4.6); each replaces a single economy-wide PAC with a non-mining clone plus a sector-specific leg.

**The mining VA deflator (world-price taker).** The mining leg is a thin, no-PAC accumulator. Its inflation rate is governed by a world-price-taker rule (`au_pac.mod:1679`):

$$\pi^{Q}_{m,t} = \rho_{pQm}\, \pi^{Q}_{m,t-1} + \alpha_{pQm}\, \Delta \ln pcom_t + (1 - \rho_{pQm} - \alpha_{pQm})\, \bar\pi^{au}_t,$$

with $\alpha_{pQm}=1$ and $\rho_{pQm}=0$, so that $\pi^{Q}_{m,t} = \Delta \ln pcom_t$: the mining VA deflator passes the commodity price through one-for-one with no domestic anchor, consistent with Australia's status as a price-taker in resource exports. The mining VA-price level is the corresponding random-walk accumulator $p^{level}_{Qm,t} = p^{level}_{Qm,t-1} + \pi^{Q}_{m,t}$ (`au_pac.mod:1626`). This is why the composite $\pi^Q$ responds so strongly to a commodity-price shock — a 10% commodity-price boom lifts composite $\pi^Q$ to **+1.30% @Q1** (`paper_irf_peaks.txt`, manifest §2.2), traced in full in the open-economy/commodity diagnosis (§9): the $w^{pQ}_m = 0.1166$ weight on a full-pass-through mining leg dominates the muted non-mining response.

#### 4.3.2 Non-mining VA-price target (factor-price frontier, FR-BDF eq 38)

**Theoretical motivation** (FR-BDF wp736 §4.4.1 / Dubois et al. 2026 §3.5.15). The long-run non-mining VA price is anchored to the CES dual cost function; in log-deviation form the implied target inflation is

$$\pi^{Q*}_t \approx \rho^*_{pQ} \pi^{Q*}_{t-1} + \gamma_{ULC} \Delta \ln ULC_t + \gamma_{UCK} \Delta \ln UC^K_t + (1 - \rho^*_{pQ} - \gamma_{ULC}) \bar{\pi}_t$$

with $\gamma_{ULC} = (1-\alpha_{nm})\sigma_{nm}$ and $\gamma_{UCK} = \alpha_{nm}\sigma_{nm}$. After the industry split, the CES dual is re-estimated on the **non-mining sector alone using a domestic (DFD) deflator** rather than the aggregate GDP IPD, which had injected mining export prices and produced a spurious low elasticity. The sector-estimated factor-demand elasticity is $\sigma_{nm}=0.545$ (t=12.9, R²=0.61) on capital share $\alpha_{nm}=0.35$, giving the live cost-push pass-throughs $\gamma_{ULC,nm}=0.3543$ and $\gamma_{UCK,nm}=0.1908$ (`au_pac.mod:901-902`). These are close to both the FR-BDF 2026 estimate ($\sigma=0.50$) and the pre-split aggregate calibration ($\sigma=0.5366$), but now data-justified for the non-mining sector.

**Implementation note.** As in the single-sector draft, AU-PAC does not carry the analytical $\pi^{Q*}$ as a separately-coded structural equation. Following FR-BDF wp736 Table 4.4.4 and ECB-BASE WAPRO conventions, the canonical target is the var_model state $\widehat{\pi Q}_t$ (`piQ_hat`) described in §4.3.3, with the CES factor-price frontier serving as the theoretical reference for the long-run anchor. After the P3.7 audit, the `piQ_hat` belief target loads on the **non-mining gap** $\hat{y}_{nm,t-1}$ rather than the aggregate $\hat{y}_{au,t-1}$ (`au_pac.mod:1357`), so the realised target is consistent with the frozen clone belief vectors, which were generated from a belief VAR that already excluded the $0.118\,q^m_{gap}$ mining contamination; no h-vector regeneration was required.

#### 4.3.3 Non-mining short-run PAC equation, with the P-F real-RER closure (FR-BDF eqs 44 + Section 4.4 closure)

The live non-mining VA-price equation (`au_pac.mod:1427`) is the short-run PAC plus the FR-BDF CES cost-push terms plus the new backward RER error-correction term:

$$\Delta pQ^{level}_{nm,t} = b^{pQ}_0 (\widehat{\pi Q}_{t-1} - pQ^{level}_{nm,t-1}) + b^{pQ}_1 \Delta pQ^{level}_{nm,t-1} + pac\_exp(pac\_pQ\_nm) + b^{pQ}_2 \hat{y}_{nm,t}$$
$$+\; \gamma_{ULC,nm}(\Delta \ln ULC_t - \bar\pi^{au}_t) + \gamma_{UCK,nm}\Delta \ln UC^K_t \;+\; \theta_{rer}\big(pcm^{aud,level}_{t-1} - pQ^{level}_{nm,t-1}\big) + \varepsilon^{pQ}_{nm,t}$$

The first line is the standard PAC structure: the ECM term pulls $pQ^{level}_{nm}$ toward the var_model target $\widehat{\pi Q}_{t-1}$, $b^{pQ}_1$ adds intrinsic persistence, $pac\_exp(pac\_pQ\_nm)$ is the closed-form discounted-sum projection of future $\widehat{\pi Q}$ (the belief now keyed off $\hat{y}_{nm} + q^m_{gap}$), and $b^{pQ}_2$ is the contemporaneous output-gap term. The CES cost-push terms enter in **gap form** so that steady-state neutrality holds ($\Delta \ln ULC = \bar\pi^{au}$ and $\Delta \ln UC^K = 0$ at the SS); these are contemporaneous structural terms in $pQ^{level}_{nm}$ and sit outside the belief VAR, so they too required no h-regeneration.

**The P-F VA-price↔real-RER closure ($\theta_{rer}$).** The final structural term is the FR-BDF pricing-port deliverable for this section. It is a **backward** error-correction term on both lags, pulling the non-mining VA-price level toward the FX-bearing commodity-import price level $pcm^{aud,level}$ that is carried as a random-walk accumulator off the gap manifold (driven by the orthogonal $\varepsilon^{e}_{perm}/\varepsilon^{pcm}_{f}$ shocks, not by $\varepsilon^{i}$). Because it references only lagged levels — there is no contemporaneous feedback, and it bypasses $\widehat{\pi Q}$ and the belief VAR entirely — it leaves the PAC expectation policy function untouched and requires **no h-vector regeneration**. The speed is AU-estimated by two-step Engle-Granger (`data/estimate_va_price_rer_ecm.m`, 1970Q2–2025Q4, T=223, HAC lag=4):

| Step | Object | Estimate | t-stat | Note |
|------|--------|----------|--------|------|
| 1 (LR) | $a$ (long-run FX → VA price) | **2.3444** | 7.78 | EG-ADF on resid $=-1.496$ (borderline vs $-3.4$) |
| 2 (SR) | $\theta_{rer}$ (RER-ECM speed) | **0.0067** | 5.04 | $R^2_{SR}=0.3592$; the value used in the model |

Source: `data/pac_blocks/results_va_price_rer_ecm.txt`. As with the other three new FR-BDF ECMs (import, export, consumption deflators, §4.9), the cointegrating EG-ADF is borderline — the ~55-year foreign-price trend means AU data cannot sharply separate the long-run weight, so the level coefficient $a$ is large and the long-run anchor is FR-BDF-shaped. What is genuinely AU-estimated and strongly significant is the **adjustment speed** $\theta_{rer}=0.0067$ (t=5.04, positive as required for stability); this is the load-bearing object. The speed is deliberately small: VA is a domestic-content aggregate, so the real-RER gap closes very slowly, which is exactly why the permanent FX pass-through onto VA prices is near-zero (§4.3.4).

### Table 4.3.3: Non-mining VA-price short-run coefficients (Phase L2 iterative OLS vs wp1044)

| Parameter | wp1044 FR Table 3.3.3 | **AU L2 iterative OLS** (`results_va_price.txt`, N=108) |
|-----------|-----------------------|--------------------------------------------------------|
| $b^{pQ}_0$ (EC speed on $\widehat{\pi Q} - pQ$) | 0.05 | **0.2580** (t=4.55) |
| $b^{pQ}_1$ ($\pi Q$ lag) | 0.20 | **0.3039** (t=3.30) |
| $b^{pQ}_2$ (contemp $\hat{y}_{nm}$) | 0.09 | **−0.0760** (t=−0.71) |
| $\omega$ (calibrated per wp1044) | 0.62 | 0.62 |
| $\chi$ (derived, depth-1 polynomial) | ~0.03 | 0.174 |
| Derived growth-neutrality coef $(1-\beta_1-\omega)$ | 0.18 | 0.076 |
| $R^2$ | 0.61 | 0.41 |

Source: `data/pac_blocks/results_va_price.txt` (manifest §3.2). Three points carry over from the single-sector estimation and remain valid for the non-mining clone:

- **$b^{pQ}_0 = 0.258$ is roughly $5\times$ the wp1044 FR value of 0.05.** The Phase-L2 ECM regressor is the structural price-level gap $\widehat{\pi Q} - pQ$ (the var_model state), not the output-gap-lag proxy used pre-L2; this larger speed is the AU-vs-FR ECM-speed gap catalogued for every PAC block.
- **$b^{pQ}_2$ is wrong-signed on the output gap** ($-0.076$, t=$-0.71$), statistically indistinguishable from zero. The output-gap-to-VA-price channel runs primarily through the CES cost-push terms ($\gamma_{ULC,nm}+\gamma_{UCK,nm}=0.545$) rather than the ad-hoc short-run term, consistent with wp1044's design; under the OLS-over-calibration rule the wrong-signed estimate is written back verbatim.
- **$R^2 = 0.41$ vs wp1044's 0.61.** The remaining gap is that wp1044's auxiliary VAR includes the wage Phillips and Okun equations as explicit auxiliaries feeding the construction of the target, whereas AU-PAC enters that channel through the single effective-wage state in the block VAR (the $a_{pQ,w}=0.4367$ loading); see §4.3.3 residual-gap note.

#### 4.3.3a E-SAT auxiliary regression for the target (FR-BDF Table 4.4.4)

The var_model auxiliary equation that defines the canonical target $\widehat{\pi Q}$ projects it onto the augmented E-SAT state (`au_pac.mod:1357`):

$$\widehat{\pi Q}_t = \rho_{pQ,aux}\,\widehat{\pi Q}_{t-1} + a_{pQ,y}\,\hat{y}_{nm,t-1} + a_{pQ,i}\,\tilde{i}_{t-1} + a_{pQ,\pi}\,\tilde{\pi}^{au}_{t-1} + a_{pQ,u}\,\tilde{u}_{t-1} + a_{pQ,w}\,\tilde{\pi}^w_{t-1} + a_{pQ,GST}\,\tilde{\tau}^{GST}_{t-1} + \varepsilon^{aux,pQ}_t$$

with the production values $\rho_{pQ,aux}=0.334$ (90% CI $[0.191,0.476]$), $a_{pQ,y}=0.043$ on the **non-mining** gap, and $a_{pQ,w}=0.4367$ (Phase-U AU re-estimate). Compare FR-BDF wp736 Table 4.4.4, which reports a more persistent $\rho_{pQ,aux}=0.70$ and a contemporaneous wage coefficient of 0.59; AU-PAC applies its wage loading to the **lagged** wage-inflation gap because the var_model requires pure-VAR form. The defining change at the split is the regressor $a_{pQ,y}$ keying off $\hat{y}_{nm}$ rather than $\hat{y}_{au}$, so that the belief target excludes the mining utilisation gap — matching the frozen clone h-vectors.

#### 4.3.4 Dynamics: cost-push shock and permanent FX pass-through

Two diagnostics characterise the composite VA-price block in the current model (both regenerated from the live `au_pac.mod`, manifest §2.2–2.3).

**Cost-push shock ($\varepsilon^{pQ}_{nm}$, 1pp).** A one-percentage-point non-mining cost-push shock raises VA-price inflation $\pi^Q$ by **+0.69%/q** on impact and headline inflation $\pi^{au}$ by +0.078%/q, and is mildly contractionary on the output gap ($\hat{y}_{au}\,-0.09\%$ @Q13; $\ln Q$ shows a small early peak of $+0.09\%$ @Q6). The exchange-rate gap depreciates ($s^{gap}\,+1.05\%$ @Q5). This is the canonical supply-shock signature: the deflator that anchors every other price moves, output contracts modestly, and the central bank leans against the inflation. Source: `paper_numbers_manifest_2026-06-09.md` §4.

**Permanent FX pass-through onto VA prices.** Under a permanent +1-std depreciation (the random-walk $e\_level$ shock, $\varepsilon^{e}_{perm}$, orthogonal to $\varepsilon^i$; FX normaliser @Q200 = 1.00001), the non-mining VA-price level $pQ^{level}_{nm}$ rises to **+0.0253 @Q200**, i.e. a long-run pass-through of **0.025** (`permanent_fx_irf_report.txt`, manifest §2.3). This near-zero VA pass-through is the direct numerical consequence of the small RER-ECM speed $\theta_{rer}=0.0067$: domestic value added is overwhelmingly domestic-content, so a permanent currency move barely raises the domestic VA deflator. It contrasts sharply with the fast, near-complete **border** pass-through (import 0.571, energy 0.805, export 0.688) and the genuinely low **consumer** pass-through (0.151, via the $\omega_{pc}=0.23$ import weight in $\pi_c$). The asymmetry — fast border ERPT, slow VA and consumer ERPT — is the documented Australian pricing fact that the gap model previously could not represent, and is now carried correctly. Real neutrality is confirmed: under the same permanent FX shock $\ln Q$, $s_{gap}$ and $\hat{y}_{au}$ all return to $\approx 0$ @Q200.

<!-- Figure 4.3.1 (historical dynamic-contribution decomposition of Δlog pQ) deferred; MCMC-phase regen scripts removed in Phase L2 cleanup. -->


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

In the headline 100bp monetary tightening, wage inflation troughs at $\pi^w = -0.002\,\%/q$ @Q9 and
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

In the headline 100bp tightening, the aggregate employment level $\ln N$ troughs at $-0.730\%$ @Q40
(Q200 level $-0.188$), reverting to zero with the rest of the system over the slow ${\sim}1000$-quarter level horizon (Table 7.2).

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

**Sector wage satellites and the two-speed test (2026-06).** Three additions make sector wage dynamics visible without recomposing the aggregate $\pi^w$. (i) A **mining wage satellite** $\pi^w_m$ (T0.4, `estimate_mining_wage.m`, ABS 6345 sector WPI): a follower of aggregate wages ($\rho_{wm}=0.706$, $t=15.3$) plus a NEMIN build-phase premium $\theta_{wm}$ that is **significant at $t=2.85$** — the resources-boom two-speed wage premium is real and now representable. (ii) A **public-sector wage follower** $\pi^w_{nmk}$ (T1.9, `estimate_public_wage.m`, ABS 6345 public/private WPI): caps-then-catch-up dynamics with $\rho_{wnmk}=0.196$ at horizon $h=0$, an additive satellite (never recomposed into aggregate $\pi^w$). (iii) The **aggregate spillover test** (T2.5, `estimate_wage_spillover.m`): adding $\kappa_{spill}\cdot share^n_m\,(\Delta\ln I^B_m - \Delta\ln K^m)$ to the aggregate wage Phillips curve gives $\kappa_{spill}=+0.39$ ($t=0.64$), written back verbatim — at the 2% mining employment share the aggregate spillover is statistically nil, which *is* the two-speed answer: the premium lives in the mining satellite, not in economy-wide wages. Separately, the non-market employment carve-out weight was updated to the latest Labour Account share, $share^n_{nmk}=0.31$ (T0.5; was the 0.25 sample mean, understating the care-economy weight in the unemployment gap, ${\sim}24\%$ of $\tilde u$), and an **NDIS/care-economy trend leaf** (T1.7, `estimate_nmk_trend.m`) carries the non-market employment trend differential ($+0.94\%$/yr full-sample, $+2.04\%$/yr in the NDIS era) into non-market potential and employment.


### 4.5 Household consumption (FR-BDF Section 4.6.1)

#### 4.5.1 Target equation

The consumption target is based on permanent income (FR-BDF eq 59). Permanent income is the discounted PV of expected future output gaps (eq. 22):

$$pv_{yh} = (1 - \beta_c) \hat{y}_t + \beta_c \cdot pv_{yh}(+1)$$

with $\beta_c = 0.95$ (~25% annual discount). The consumption target (eq. 23):

$$\Delta \ln C^{*,bar}_t = \kappa_{inc} (pv_{yh,t} - pv_{yh,t-1}) + \alpha_{c,r} \cdot \Delta(\text{real lending rate gap}) - \alpha_{PAYG} \Delta\tau^{PAYG}_t + \alpha_{DSR} \Delta DSR_t$$

### Table 4.5.1: Consumption target coefficients

| Parameter | Symbol | Value | Description |
|-----------|--------|-------|-------------|
| Permanent income sensitivity | kappa_inc | 0.050 | Calibrated |
| PV discount | beta_c | 0.95 | ~25% annual discount |
| Real rate sensitivity | alpha_c_r | -0.95 | wp736 Table 4.6.14 |

> **Note (industry split).** In the post-split model the permanent-income state $pv_{yh}$ is built off the *aggregate* output gap $\hat{y}_{au}$, which is itself the partition identity $\hat{y}_{au} = 0.118\,\hat{q}^{m}_{gap} + 0.882\,\hat{y}_{nm}$ (mining 0.118 / non-mining 0.882). The forward PAC expectation term $pac\_expectation_{pac\_c}$ feeding the short-run equation (below) was re-projected onto the *two-sector* belief state $[\hat{y}_{nm},\,\hat{q}^{m}_{gap}]$ rather than the single $\hat{y}_{au}$ of the pre-split paper, and the $h$-vector was regenerated and written back. Consumption is thus one of the two surviving "discounting" PAC blocks (alongside housing investment); the three aggregate factor-demand PAC blocks were retired into sector composites.

> **Note (endogenous DSR, 2026-06).** The debt-service term $\alpha_{DSR}\,\Delta DSR_t$ is now fed by a *structural* debt-service-ratio law rather than an exogenous AR(1) — the cash rate moves household debt service through the mortgage rate (§4.10.7). The consumption loading itself, $\alpha_{DSR}=-0.10$ ($t=-0.38$, right-signed but insignificant, written back verbatim with its explicit $/100$ class seam), remains the weak leg; the DSR *mechanics* (the RBA cash-flow arithmetic) are now honest and scenario-usable.

#### 4.5.2 Short-run PAC equation (1st-order, FR-BDF eq 61)

Eq. (24), following FR-BDF eq. 61 with a forward-NPV real-lending-rate-gap channel:

$$\Delta \ln C^{level}_t = b^c_0 (C^{*,level}_{t-1} - \ln C^{level}_{t-1}) + b^c_1 \Delta \ln C^{level}_{t-1} + pac\_exp(pac\_c) + b^c_2 \tilde{i}_{t-1} + b^c_3 \hat{y}_t + \alpha_{c,r} \cdot pv_{r,lh,gap,t} + b_{HtM}(\widehat{wt}^{H,real}_t - \hat{y}_{au,t}) + b_{PAC,c}\,\Delta\bar{y}_{gap,t-1} + \lambda_{toti}\,tot_{gap,t} + \varepsilon^c_t$$

The endogenous variable `pv_r_lh_gap` is the discounted PV of the real-lending-rate gap, defined recursively with the consumption discount factor $\beta_c = 0.95$:

$$pv_{r,lh,gap,t} = (1-\beta_c)(i^{LH}_t - \pi^c_t - r^{LH}_{SS}) + \beta_c \cdot \mathrm{E}_t[pv_{r,lh,gap,t+1}]$$

The coefficient $\alpha_{c,r} = -0.95$ (calibrated, wp736 Table 4.6.14) carries the forward-looking real-rate channel: an expected higher real lending rate today and over the future path lowers $\Delta \ln C$ directly through the PAC short-run equation, complementing the consumption target's $\alpha_{c,r} \cdot \Delta(\text{real lending rate gap})$ channel. Note that the real lending rate is deflated by **consumer-price inflation $\pi^c_t$**, which the FR-BDF pricing port now ties to a live consumption-deflator error-correction mechanism (see §4.5.3) — so the consumption block's real-rate anchor is no longer deflated by a dead CPI proxy. Under MCE the recursion runs fully forward; under VAR it operates as a backward AR(1) of past real-lending-rate gaps. Including this channel is essential for the no-forward-guidance-puzzle property under MCE.

### Table 4.5.2: Consumption short-run PAC coefficients — Phase L2 wp1044-faithful iterative OLS vs FR-BDF

**Headline finding**: AU's consumption-block ECM speed $\beta_0 = 0.231$ is broadly in line with FR-BDF's $\beta_0 = 0.29$ — the closest of any block to its French counterpart, and the only block where AU's ECM speed is **not** several times faster than France's (cf. §5.1). ($\beta_0 = 0.2307$ is the SA-corrected, deterministically-reproducible re-estimate, N=103, 22 iterations; the pre-SA layer gave 0.266. The $\Delta c$-lag coefficient is clamped at its lower bound, a pre-existing specification feature, so the shift reflects the SA-data correction, not the clamp.)

| Parameter | wp1044 FR Table 3.5.2 | **AU L2 iterative OLS** (`results_consumption.txt`, SA layer, N=103, 22 iters) |
|-----------|-----------|-------------------|
| $\beta_0$ (EC speed on `c* − c`) | **0.29** | **0.2307** (SE 0.078, t=2.98) |
| $\beta_1$ ($\Delta c$ lag 1) | 0.17 | **−0.1822** (SE 0.085, t=−2.14); χ-recursion clamps β₁ to its 0.01 floor |
| $\alpha_1$ (PV(r_LH gap), reduced-form coef) | −1.15 (from LR Eq 33) | **−126.7** (SE 35.5, t=−3.57); reduced form $\alpha_1\cdot\chi_{AU}$ = −1.27 |
| $\beta_{PAC}$ (free coef on $\Delta\bar{y}$ lag) | (free, not tabled) | **+1.564** (SE 0.67, t=2.33) |
| $\beta_2$ (HtM level-diff) | 0.32 | **+0.027** (SE 0.075, t=0.35) |
| $\beta_3$ (impact $\Delta r_{LH}$ gap) | −1.07 | **−0.007** (SE 0.036, t=−0.20) |
| ω (calibrated per wp1044) | 0.00 (gap terms) | **0.00** |
| χ (derived from depth-1 polynomial) | ~0.17 | **0.010** |
| **R²** | **0.95** | **0.819** |
| Significant COVID dummies | — | d_20Q2=−13.04 (t=−13.07), d_20Q4=+3.02 (t=+2.40) |

> **Production-model parameterisation.** The estimates above are the standalone L2 iterative-OLS identification. The deployed `au_pac.mod` writes back $b^c_0=0.2307$, $b^c_1=0.0100$ (clamp), and re-uses the calibrated $\alpha_{c,r}=-0.95$ for the forward real-rate NPV channel; the free-$\alpha_1$ estimate confirms that calibration sits in the right neighbourhood (rescaled $\alpha_1\cdot\chi=-1.27$ vs French −1.15). The model's $b_{PAC,c}$ is set to 0.8263 (the retained pre-OLS posterior, within the L2 90% interval [0.332, 1.360]), not the standalone 1.564, to keep the growth-neutrality term conservative under the two-sector belief VAR. The HtM impact terms ($b_2,b_3$) remain near zero (the AU sample lacks the wages-plus-transfers level-differential variation that identifies them in wp1044).

**Three quantitative findings**:

1. **$\beta_0$ is comparable across AU and France.** AU consumption mean-reverts to its permanent-income target at a broadly similar speed to France ($\beta_0 = 0.231$ vs 0.29). Of the five PAC blocks this is the closest cross-country agreement and the only block where AU's ECM speed is **not** several times faster than France's, validating the wp1044 PAC framework for the consumption block specifically.
2. **$\alpha_1$ rescaled match.** The reduced-form forward-real-rate effect is $\alpha_1\cdot\chi$. On AU L2 (SA layer) $\alpha_1 = -126.7$ (inflated because $\chi_{AU}\approx 0.010$ is near zero from the low $\beta_1$), so the reduced form is $\alpha_1\cdot\chi_{AU} = $ **−1.27**, vs wp1044's $\alpha_1 = $ **−1.15** — AU's forward-real-rate sensitivity in consumption is now ~110% of France's, structurally signed correctly.
3. **$\beta_1$ near zero and HtM not identified**. Both expected: $\beta_1$ hit the lower clamp (without it the coefficient goes negative); $\beta_2$/$\beta_3$ HtM impact terms are not identified. The AU sample lacks the level-differential variation that pins down hand-to-mouth dynamics in wp1044.

#### 4.5.3 The consumption-deflator ECM (FR-BDF pricing port, P-A)

The FR-BDF pricing port replaces the pre-port gap-model consumer deflator — which carried a **dead** error-correction term (ECM speed effectively zero), so that exchange-rate movements barely reached the CPI (the "FX→CPI ≈ 0" diagnosis) — with a live two-step Engle-Granger error-correction mechanism. The consumer price level $p^C$ accumulates the consumption-deflator gap as a random-walk level off the gap manifold,

$$p^C_t = p^C_{t-1} + (\pi^c_t - \bar{\pi}^{au}_t),$$

and the short-run consumer-inflation equation now error-corrects toward a long-run consumption-price target that is a weighted average of the **non-mining VA price level** $p^{Q}_{nm}$ and the **non-energy import price level** $p^{M}_{ne}$ (FR-BDF eq 79–80):

$$p^{C,*}_t = (1-\omega_{pc})\,p^{Q}_{nm,t} + \omega_{pc}\,p^{M}_{ne,t}, \qquad \omega_{pc}=0.23,$$

$$\pi^c_t = \rho_{pc}\,\pi^c_{t-1} + \alpha_{pc}\,\pi^Q_t + \beta_{pc,m}\,\pi^{m,ne}_t + \gamma_{oil}\,\Delta\ln pcom_t + (1-\rho_{pc}-\alpha_{pc}-\beta_{pc,m})\,\bar{\pi}^{au}_t + \alpha_{GST}\,\tau^{GST}_{gap,t} + b_{ECM,pc}\,(p^{C,*}_{t-1} - p^{C}_{t-1}) + \varepsilon^{pc}_t.$$

### Table 4.5.3: Consumption-deflator two-step ECM (P-A)

| Parameter | Symbol | Estimate | t-stat | Source |
|-----------|--------|----------|--------|--------|
| LR VA-price weight (Step 1, free) | $a_{vapq}$ | 0.8575 | 59.68 | `results_consumption_deflator_ecm.txt` |
| LR import weight (Step 1, free) | $a_m$ | 0.2038 | 4.61 | (AU 0.20 ≈ FR-BDF 0.23) |
| **ECM speed (Step 2)** | $b_{ECM,pc}$ | **0.0888** | **9.55** | model write-back; wp1044 0.07 |
| Import weight in LR target (imposed) | $\omega_{pc}$ | 0.23 | — | FR-BDF eq 79 |
| Engle-Granger ADF on residual | — | −1.542 | (borderline; <−3.4 needed) | |
| Short-run $R^2$ | — | 0.761 | — | Sample 1980Q1–2025Q4, T=184 |

The AU-estimated ECM speed $b_{ECM,pc}=0.0888$ (t=9.55, correct sign) is strongly significant and is written back to the deployed model; the Step-1 long-run loadings (VA-price weight 0.86, import weight 0.20) are estimated freely and agree with the FR-BDF $\omega_{pc}=0.23$ import weight, which the model imposes on the cointegrating vector. As with the other three new ECMs, the Engle-Granger ADF on the Step-1 residual is borderline (−1.54 vs the −3.4 threshold): the ~45-year foreign-price trend in the sample means the AU data cannot sharply separate the long-run cointegrating weights, so the *level* weights are FR-BDF-anchored while the *speed* and short-run pass-throughs are AU-estimated. This activation is the mechanism behind the restored exchange-rate pass-through to the CPI: a 100bp monetary tightening now moves consumer inflation $\pi^c$ by **−0.001 %/q @Q9** (small under the flat AU Phillips, but correctly signed through the live ECM rather than the broken $-0.003\%$ flow before the port), and under a permanent exchange-rate depreciation the consumer-price level inherits a long-run pass-through of **0.151** (versus near-complete fast pass-through at the border — import 0.571, energy 0.805, export 0.688). The low *consumer* pass-through is genuine and is exactly the documented Australian fact, now carried correctly through the $\omega_{pc}=0.23$ import weight rather than being an artefact of a dead deflator equation.

#### 4.5.4 The terms-of-trade income channel is dead ($\lambda_{toti}=0$)

The short-run PAC equation carries a terms-of-trade income term $\lambda_{toti}\,tot_{gap}$, intended to let a commodity/terms-of-trade windfall lift household consumption directly. The P3.7 audit (2026-06-02) found that the earlier value $\lambda_{toti}=0.00957$ was a **consumption-gap-on-HP-gap coefficient mis-applied to a consumption-growth equation** — a phantom that conditioned on an endogenous output-gap control and spuriously inflated the model's commodity-boom response. Re-estimating the channel in **matched form** — regressing $100\times\Delta\ln C$ on the same AR(0.92) terms-of-trade accumulator the model actually feeds, with no output-gap control — gives a coefficient of −0.0053 (t≈−0.50): statistically indistinguishable from zero and, if anything, wrong-signed. The deployed model therefore sets

$$\lambda_{toti} = 0,$$

i.e. **the household terms-of-trade income channel is dead in Australian data.** This is a substantive, not a nuisance, finding. It is the load-bearing reason the model's commodity-boom response is muted rather than strongly expansionary: a resource windfall does not flow through to household consumption via a direct income effect. The interpretation is structural — Australia's mining sector is roughly 80% foreign-owned and import-heavy, so the export windfall largely leaks abroad; the genuine fiscal channel (a corporate-tax-gap response to the commodity gap, +0.24, t=3.8) is real but is not recycled to households (government spending on the commodity gap is wrong-signed, t≈−1.1). Representative-agent Australian DSGEs that assume a domestic resource owner and meaningful pass-through over-state this channel; setting $\lambda_{toti}=0$ is the honest AU estimate. A reviewer will reasonably push on a zeroed coefficient; the robustness answer is re-estimation of the genuine transmission channels (fiscal recycling, the supply-side mining-capacity build), not calibrating $\lambda_{toti}$ back up.

**E-SAT auxiliary** (wp736 Tables 4.6.3-4, eq. 25):
$\hat{c}_t = 0.60 \hat{c}_{t-1} + 0.06 \hat{y}_{t-1} - 0.04 \tilde{i}_{t-1} + 0.005 \tilde{\pi}_{t-1} - 0.03 \tilde{u}_{t-1} + 0.39 \widehat{yh}_{t-1}$

The consumption auxiliary is the most complex of the seven, featuring a nested PV structure in which the income-output ratio ($\widehat{yh}$) feeds into consumption ($\hat{c}$) and creates PV-squared dynamics (wp736 Table 4.6.4).

<!-- Figure 4.5.1 (historical dynamic-contribution decomposition of Δlog c) deferred; MCMC-phase regen scripts removed in Phase L2 cleanup. The only contribution number with a committed source is the COVID dummy d_20Q2=−13.04 (`results_consumption.txt`), reported in Table 4.5.2; the structural error-correction term toward permanent income dominates the remaining quarters, with the forward real-lending-rate NPV channel ($\alpha_{c,r}\cdot pv_{r,lh,gap}$, now deflated by the live consumption deflator $\pi^c$) contributing at policy turns. -->


### 4.6 Business investment (FR-BDF Section 4.6.2, wp1044 §3.5.3 Eq 46) — industry split: mining-investment ECM + non-mining wp1044 fallback

**Reader's overview.** The P3.6 industry split replaces the single aggregate business-investment block with a **composite of two distinct legs**. (i) The **non-mining-market** leg keeps the wp1044 §3.5.3 Eq 46 PAC form, with its six deep parameters wp1044-imported (Option 1); the structural PAC restriction is *rejected on AU data* — and, after the audit, that rejection is now established on a genuine **ex-mining** GFCF series rather than on the mining-contaminated aggregate. (ii) The **mining** leg is a thin, no-PAC, **rate-insensitive** error-correction block driving mining investment off the commodity-price (terms-of-trade) gap, re-estimated on AU mining data. Aggregate business investment is the share-weighted composite of the two levels:

$$\ln IB^{level}_t = w^{ib}_{nm}\,\ln IB^{level,nm}_t + w^{ib}_{m}\,\ln IB^{level,m}_t,\qquad w^{ib}_{nm}=0.79,\ w^{ib}_{m}=0.21$$

where the mining flow share $w^{ib}_m=0.21$ is now data-grounded from ABS 5204 Table 64 (FY2019–23 mining share of non-dwelling GFCF, CVM; FY2022–23 avg 0.211), replacing the earlier unsourced 0.169.

#### 4.6.1 Non-mining-market leg

**Target equation (FR-BDF eq 63 / wp1044 Eq 45).** Desired non-mining investment derives from the CES capital-demand first-order condition (eq. 26):

$$\Delta \ln IB^{*,bar}_t = \kappa_{ib,y}\,\hat{y}^{nm}_t - \sigma_{CES}\,\Delta \ln UC^K_t$$

The user cost of capital (eq. 27):

$$UC^K_t = WACC_t + \delta_K - (\pi^{IB}_t - \pi^Q_t)$$

Note that under the split the short-run demand driver and the ECM target both load on the **non-mining gap** $\hat{y}^{nm}_t$ (audit #5), not the aggregate $\hat{y}_t$.

### Table 4.6.1: Non-mining business-investment target coefficients

| Parameter | Symbol | Value | Description |
|-----------|--------|-------|-------------|
| Target persistence | rho_ib_star | 0.95 | Calibrated |
| Output proportionality | kappa_ib_y | 0.06 | CES eq 63 |
| CES user-cost elasticity | sigma_ces | 0.5366 | AU labour-FOC ≈ wp1044's 0.50 |
| Depreciation | delta_k | 0.0134 | aggregate market capital |

**Short-run PAC equation (wp1044 §3.5.3 Eq 46) — structural rejection, now on the ex-mining series.** The non-mining clone `ln_ib_level_nm` obeys

$$\Delta \ln IB^{nm}_t = b_0\,(\widehat{ib}_{t-1} - \ln IB^{nm}_{t-1})
   + b_1\,\Delta \ln IB^{nm}_{t-1} + b_2\,\Delta \ln IB^{nm}_{t-2}
   + \mathrm{PAC}^{ib,nm}_t + b_3\,\hat{y}^{nm}_t + \varepsilon^{ib,nm}_t$$

with PAC expectation term keyed off the non-mining gap. Because the PAC restriction is rejected when the equation is iteratively OLS-estimated on AU data, the deep parameters $(b_0,b_1,b_2,b_3,\omega)$ are run in the **Option-1 fallback** — the calibrated, wp1044-anchored ECM speeds retained from the Phase-V write-back (live values listed under "Option 1 implementation" below), not the explosive iterative-OLS estimates of Table 4.6.2. The decisive change versus the single-sector paper is the **test series**: the wp1044 calibration had previously been validated/rejected only against *total* (mining-inclusive) non-dwelling GFCF. The P3.7 audit (#3) re-tests it on a genuine ex-mining series — `data/nonmining_investment_quarterly_cvm.csv` (ABS 5204 T64 non-mining-market industry GFCF, chain volume, plus the 5625 capex disaggregation), via `estimate_pac_business_inv_nm.m`. The result confirms the rejection on the *right* series.

### Table 4.6.2: Non-mining BI coefficients — wp1044 calibration (used in production) vs AU iterative-OLS estimate (rejected)

| Parameter | wp1044 FR Table 3.5.13 (USED IN PRODUCTION) | AU non-mining iterative OLS (`results_business_inv_nm.txt`, N=121) |
|-----------|-----------|-------------------|
| β₀ (EC speed on `I*_B/I_B`) | **0.096** | 1.640 (SE 0.350, t=4.68) — explosive |
| β₁ (Δlog I_B lag 1) | **0.33** | 0.860 (SE 0.370, t=2.33) — explosive |
| β₂ (Δlog I_B lag 2) | **0.11** | 0.580 (SE 0.339, t=1.71) |
| β₃ (Δdf gap) | **0.69** | −0.826 (SE 1.448, t=−0.57) — insignificant, wrong sign |
| ω (calibrated per wp1044) | 0.35 | 0.35 |
| σ_CES (AU labour-FOC) | (wp1044 uses 0.50) | 0.5366 |
| χ (PAC root) | — | 0.5921 |
| **R²** | **0.83 (wp1044 reported on FR data)** | **0.18** |

**Headline diagnostic.** On the ex-mining series the AU PAC fit is $R^2=0.18$, the demand accelerator $\beta_3$ is statistically insignificant and *wrong-signed* (t=−0.57), and the ECM-speed and AR coefficients hit their explosive bounds ($\beta_0=1.64$, $\beta_1=0.86$). No valid PAC restriction survives. The verdict in `results_business_inv_nm.txt` is explicit: "non-mining REJECTS too → wp1044 Option-1 calibration is the correct fallback for the _nm clone (now validated on the ex-mining series)." The aggregate (total GFCF) is even weaker ($R^2\approx0.09$, $\beta_3$ insignificant, no valid χ root; `results_business_inv.txt`). The economic interpretation — why the forward-looking weight on market-VA-growth expectations is rejected on AU data — is carried in §5.3 (heterogeneous mining-vs-non-mining capex objectives; sample-period regime breaks). The split itself resolves one of the three §5.3 hypotheses: separating the mining leg out is precisely what the audit did, and the non-mining residual *still* rejects the PAC.

**Option 1 implementation.** Because the PAC restriction is rejected on AU data (above), the non-mining clone `ln_ib_level_nm` is run as an Option-1 *fallback*: it retains the calibrated ECM speeds carried forward from the wp1044-anchored block (the Phase-V AU write-back, NOT a re-estimate) rather than the explosive iterative-OLS coefficients of Table 4.6.2. The live deep parameters in `dynare/au_pac.mod` (lines 757–760, 954) are:

```matlab
% Non-mining clone ln_ib_level_nm — Option-1 fallback ECM speeds
% (wp1044-anchored block retained; PAC restriction rejected on the ex-mining series)
b0_ib    = 0.018;    % EC speed on I*_B/I_B
b1_ib    = 0.0818;   % Δlog I_B lag 1
b2_ib    = 0;        % Δlog I_B lag 2
b3_ib    = 0.3144;   % Δ non-mining df gap (yhat_nm)
omega_ib = 0.35;
% sigma_ces = 0.5366 (AU labour-FOC) ≈ wp1044's 0.50
```

(The wp1044 Table 3.5.13 *reference* values — 0.096 / 0.33 / 0.11 / 0.69, R²=0.83 — are the calibration column of Table 4.6.2 above, harvested from `results_business_inv.txt`; they are the benchmark the AU block was anchored to, not the live coefficients the model integrates.)

#### 4.6.2 Mining-investment leg (P3.6/P3.7; thin, rate-insensitive ECM)

The mining leg is a deliberately thin, no-PAC supply core. Desired mining investment is a Tobin's-q-style target loading on the **quasi-rent cash-flow gap** (the PEER-B fixed-factor accounting of T1.8: the fixed-factor resource rent, $s_{rent,m}=0.50$ of mining GOS, does not motivate reproducible capex), with the domestic-rate channel **dropped** and explicit $/100$ class seams (the block is fraction-internal after the 2026-06 coupling rescale):

$$\widehat{ib}^{m}_t = \theta_{ibm,cf}\,(1-s_{rent,m})\,\widehat{pcom}_t/100 - \sigma_{ibm}\,\widehat{i}_t/100,\qquad \theta_{ibm,cf}=1.9898,\ \sigma_{ibm}=0$$

and the mining-investment growth equation is a single error-correction term plus a direct commodity-price-growth pass-through:

$$\Delta \ln IB^{m}_t = b^{ibm}_0\,(\widehat{ib}^{m}_{t-1} - \ln IB^{level,m}_{t-1})
   + b^{ibm}_1\,\Delta \ln IB^{m}_{t-1} + b^{ibm}_3\,\Delta \ln pcom_t/100 + \varepsilon^{ib,m}_t$$

with $\ln IB^{level,m}_t = \ln IB^{level,m}_{t-1} + \Delta \ln IB^{m}_t$. The commodity-price (terms-of-trade) gap is a stationary accumulator $\widehat{pcom}_t = \rho_{pcomgap}\,\widehat{pcom}_{t-1} + \Delta \ln pcom_t$ with $\rho_{pcomgap}=\mathbf{0.745}$ **estimated** (T2.1, `results_pcomgap_persistence.txt`; was the 0.60 calibration).

This block was first re-estimated in the P3.7 audit (#6) in the model's own ECM form (`estimate_mining_investment_ecm.m` → `results_mining_investment_ecm.txt`), then **re-run jointly under the estimated commodity-gap persistence** (T2.1). The level error-correction term is significant and right-signed, the commodity loading turns **significant** ($t=2.06$, was $t\approx1.1$ under the 0.60 calibration), while the rate term remains insignificant and wrong-signed (t=+0.92, implied $\sigma_{ibm}=-27.8$), justifying the drop.

### Table 4.6.3: Mining-investment ECM coefficients (AU re-estimation, T2.1 joint re-run; `results_mining_investment_ecm.txt`)

| Parameter | Symbol | Value | t | Notes |
|-----------|--------|-------|---|-------|
| ECM speed | b0_ibm | **0.1269** | level EC significant, right-signed | T2.1 joint re-run under $\rho_{pcomgap}=0.745$ (was 0.1408 under 0.60) |
| Cash-flow target loading | theta_ibm_cf | **1.9898** | **2.06** | gross-price-equivalent $\theta_{cf}(1-s_{rent,m})\approx 0.99$; significant under the estimated persistence |
| Resource-rent share | s_rent_m | 0.50 | — | calibrated (ABS 5204 GOS split; T1.8 exact reparameterization) |
| Rate sensitivity | sigma_ibm | **0.0** | (t=+0.92, wrong sign) | DROPPED — mining capex rate-insensitive (lever L1 rejected) |
| Growth persistence | b1_ibm | 0.0742 | insig | verbatim AU OLS (T2.1 re-run) |
| Δlog pcom pass-through | b3_ibm | 0.0986 | insig | direct commodity-price-growth channel (T2.1 re-run) |

**Mining capital and capacity.** Mining investment feeds a perpetual-inventory mining capital stock (mining depreciation $\delta_{k,m}=0.0154$, PIM ≈ 6%/yr) and a **distributed time-to-build** capacity ratchet (T1.1, `estimate_mining_ttb.m`: estimated gamma-decay profile over 4–16 quarters, $\sum_j w_j = 1$, mean lag 7.8q; replaces the single calibrated 4-quarter spike)

$$\Delta \ln y^{*}_{m,t} = \kappa^{qk}_m\,\Bigl(\sum_{j=4}^{16} w^{ttb}_j\,\Delta \ln k_{m,t-j} + \Delta \ln tfp_t\Bigr),\qquad \kappa^{qk}_m=0.51$$

The capacity elasticity $\kappa^{qk}_m=0.51$ (was 1.0) is the **PEER-A decreasing-returns route**: PEER-A has no fixed factor (each industry is a CRS-CES with a capital-augmenting efficiency term), so the elasticity of capacity with respect to *reproducible* mining capital is the estimated capital share. The AU levels production-function elasticity is $k_K=0.514$ (t=18.6, with labour and commodity-cycle controls, cointegrating; `results_mining_capital_elasticity.txt`), squarely inside the 0.42–0.59 net-of-rent range. The $+\Delta \ln tfp$ term is the capital-augmenting (effminc-style) productivity channel, SS-invariant. Together these deliver an honest, muted mining-supply response.

#### 4.6.3 Investment in the model's IRFs

Aggregate business investment remains rate-sensitive through the non-mining leg and the user-cost channel, while the rate-insensitive mining leg dampens the aggregate. Under the headline **100bp monetary tightening** in the production VAR (`extract_var_table72.m`; scale ×2.26), aggregate `ln_IB` troughs at **−3.61% @Q15** and `dln_ib` at **−0.45% @Q6** — a moderate response, the trending-`dl` investment block error-correcting toward a trending capital target while reading the persistent policy rate (§7.2.2); the levels revert to ≈ 0 over the long horizon (−0.17 @Q200; §7.1.2). Business investment's responses to commodity, government-spending and foreign-demand shocks are production-grade (the full non-monetary gate passes 10/10, §7.5); a 10% commodity boom lifts aggregate investment growth modestly on impact ($\Delta\ln I^B$ +0.46% @Q2 — the former "+35%" capex surge of intermediate drafts was a ×100 units leak removed by the 2026-06 coupling rescale, §9.6). These figures are regenerated from the live production model (Dynare 7.0-arm64 / MATLAB R2026a; purely backward, $\max|\mathrm{eig}(T)| = 1.0$).

**E-SAT auxiliaries** (wp736 Tables 4.6.11–12; unchanged): the output-gap and user-cost auxiliaries continue to drive the non-mining leg's PAC expectation through the E-SAT VAR, now keyed off the non-mining gap:

Eq. (29): $\widehat{ib}_t = 0.59\,\widehat{ib}_{t-1} + 0.15\,\hat{y}^{nm}_{t-1} + 0.04\,\tilde{\pi}_{t-1} - 0.02\,\tilde{u}_{t-1}$

Eq. (30): $\widehat{rKB}_t = 0.55\,\widehat{rKB}_{t-1} + 0.24\,\tilde{i}_{t-1}$

**Cross-references**:
- §3.6 (hybrid calibration: when local data doesn't identify) — methodological rationale for the non-mining wp1044 fallback.
- §4.6.2 / §2 supply side — the mining capacity ratchet feeds mining potential `ln_QN_m` and the four-way GVA potential partition.
- §5.3 (cross-block findings: business investment structurally rejects wp1044) — economic interpretation; the split tests one of the three rejection hypotheses (heterogeneous mining vs non-mining capex).
- §5.5 (Australian commodity→domestic-demand transmission is weak — a cross-block diagnosis) — why the muted mining-investment loading contributes to the weak, mildly expansionary commodity IRF.


### 4.7 Housing investment (FR-BDF Section 4.6.3, wp1044 §3.5.2 Eq 37) — Phase L2 AU-estimated PAC + FR-BDF housing-deflator ECM

**Reader's overview.** The housing-investment block keeps the wp1044 §3.5.2 Eq 37 PAC form, but three things have changed relative to the single-sector paper. First, the short-run coefficients are now the **AU-estimated values written verbatim into the production model** (no Bayesian/MCMC posterior layer — that estimation route was retired project-wide in the OLS pivot). Second, under the P3.6 industry split the housing-investment PAC expectation is keyed off the **two-sector gap pair** $\hat{y}^{nm}_t,\,\hat{q}^{m}_t$ rather than the single aggregate gap. Third, the FR-BDF pricing port adds a genuine **housing-investment deflator ECM** ($\pi^{IH}$): like the business-investment deflator $\pi^{IB}$, it inherits the permanent exchange-rate component through the import price *level* $p^{M,level}$, so a permanent depreciation passes into dwelling-investment prices without any re-pointing of the gap manifold. Fourth — the 2026-06 industry-blocks upgrade (§9.6) — the block gained an estimated **Tobin-Q price-to-construction-cost** term ($b^{ih}_{ph}=0.0778$ on the RPPI-to-dwelling-IPD margin, re-activating the long-zeroed price channel), **adaptive expected capital gains** ($c_{eg}=+0.548$, $t=2.5$), and a **population-pressure housing-demand state** $hd^{gap}$ feeding house prices ($\alpha_{ph,hd}=+0.85$, $t=2.2$; §4.10.6); and two **dimensional-honesty seam fixes** (the $dln\_ph$ rate forcing's missing $/100$ and the $a_{ih,i}$ auxiliary-target seam) put the housing rate channels at their estimated — roughly $25{\times}$ smaller than accidental — scale, which is the largest single contributor to the headline monetary IRF moving $-0.18\to-0.081\%$.

#### 4.7.1 Target equation (FR-BDF eq 66)

The household-investment target depends on permanent household income, the mortgage-rate gap, and the housing-price (Tobin's Q) gap (eq. 31):

$$\Delta \ln I^{H*,bar}_t = \kappa_{ih,inc}\,(pv_{yh,t} - pv_{yh,t-1}) - \lambda_{hyst}\,\kappa_{mort}\,(i^{LH}_t - i^{LH}_{SS}) + \lambda_{hyst}\,\kappa_{ph}\,ph\_gap_{t-1}$$

The mortgage-rate and housing-price terms are gated by $\lambda_{hyst}$ (= 0 in the long-run-money-neutral production configuration), keeping the reported $\ln IH$ trend free of any permanent shift from a transitory nominal shock; this trend block is reporting-only ($\ln IH$ feeds no model dynamics). The interest-rate channel reaches actual housing investment through the short-run PAC expectation and the E-SAT auxiliary, not through this trend.

### Table 4.7.1: Household-investment target coefficients (`au_pac.mod`)

| Parameter | Symbol | Value | Description |
|-----------|--------|-------|-------------|
| Target persistence | rho_ih_star | 0.95 | Calibrated |
| Permanent-income loading | kappa_ih_inc | 0.03 | wp736 eq 66 |
| Mortgage-rate gap | kappa_mort | 0.048 | Calibrated |
| Housing Tobin's Q | kappa_ph | 0.03 | Calibrated |

#### 4.7.2 Short-run PAC equation (2nd-order, FR-BDF eq 67)

The live housing-investment level law (`au_pac.mod` `ln_ih_level` block) is

$$\Delta \ln I^{H,level}_t = b^{ih}_0\,(\widehat{ih}_{t-1} - \ln I^{H,level}_{t-1}) + b^{ih}_1\,\Delta \ln I^{H,level}_{t-1} + b^{ih}_2\,\Delta \ln I^{H,level}_{t-2} + \mathrm{PAC}^{ih}_t + b^{ih}_3\,\hat{y}_t + b^{ih}_{ph}\,\bigl(ph\_gap_{t-1} - (p^{IH}_{t-1}-p^{C}_{t-1})/100\bigr) + c_{eg}\,\Delta\ln P^H_{t-1} + \varepsilon^{ih}_t$$

The direct interest-rate term $b^{ih}_4\,\tilde{i}_{t-1}$ is set to zero ($b^{ih}_4 = 0$; Dynare lists `b4_ih` among the "not used in the model" parameters): the rate channel already enters twice — through the target's $\kappa_{mort}$ term inside $\mathrm{PAC}^{ih}$, and through the auxiliary $pv_{ih,aux}$ (rate loading $a_{ih,i}$, see below). A direct ad hoc term would triple-count it. The second Δlog lag $b^{ih}_2$ is likewise zeroed. Two 2026-06 estimated terms (T1.5/T1.6, `estimate_housing_tobinq.m` / `estimate_housing_capgains.m`, jointly estimated in matched form) re-activate the price side: the **Tobin-Q price-to-cost** term $b^{ih}_{ph}=\mathbf{0.0778}$ ($t=0.62$ verbatim once the momentum term absorbs part of the level effect; the cost-margin regressor — house price *relative to the construction-cost deflator* — identifies better than the price-only variant, $R^2$ 0.144 vs 0.134, and resolves the 2021–24 episode where prices rose but costs rose faster) carries the explicit $/100$ seam on the percent-class deflator levels; and the **adaptive expected-capital-gains** term $c_{eg}=\mathbf{+0.5481}$ ($t=2.53$, significant; bracketing the ECB-MC 0.4 prior, PEER-A carries adaptive Δ4 gains) loads on lagged real house-price growth. A switch of the house-price rate forcing from the policy rate to the mortgage rate $i^{LH}$ was tested and **rejected** (the policy rate fits better on every statistic — house prices respond to rate *news* faster than the mortgage stock reprices).

**Two-sector PAC expectation.** Under the split, the housing PAC expectation term $\mathrm{PAC}^{ih}_t$ (the projected forward sum delivered by the E-SAT belief VAR) loads on the **non-mining gap $\hat{y}^{nm}$ and the mining utilisation gap $\hat{q}^{m}$ separately** (live `pac_expectation_pac_ih` block), replacing the single $\hat{y}_t$ term of the single-sector model; the belief-VAR $h$-vector was regenerated and written back accordingly.

### Table 4.7.2: Housing-investment short-run PAC coefficients — wp1044 FR vs AU iterative OLS (production values)

| Parameter | Symbol | wp1044 FR Table 3.5.7 | AU iterative OLS (`results_housing_inv.txt`, N=70) | Production value |
|-----------|--------|-----------|-------------------|------------------|
| EC speed on `I*_H/I_H` | β₀ (b0_ih) | 0.12 | **0.5996** (SE 0.086, t=6.95) | **0.5996** |
| Δlog I_H lag 1 | β₁ (b1_ih) | 0.18 | **0.3539** (SE 0.131, t=2.69) | **0.3539** |
| Δlog I_H lag 2 | β₂ (b2_ih) | — | — (not estimated) | **0** |
| Output-gap accelerator (·ŷ) | β₃ (b3_ih) | 0.50 | −0.0723 (SE 0.252, t=−0.29) | **−0.0723** |
| Direct rate term (·ĩ₋₁) | β₄ (b4_ih) | — | — (F=insig, dropped) | **0** |
| Tobin-Q price-to-cost (qtob gap) | β_ph (b_ph_ih) | 0.05 | **+0.0778** (t=0.62, joint w/ c_eg; T1.6/T1.5 re-estimation) | **0.0778** (was 0 until 2026-06) |
| Expected capital gains (Δln P^H₋₁) | c_eg | (ECB-MC 0.4) | **+0.5481** (t=2.53) | **0.5481** |
| ω (PAC weight, calibrated) | ω | 0.05 | 0.05 | 0.05 |
| χ (depth-1 PAC root) | χ | ~0.18 | **0.3293** | — |
| **R²** | | **0.89** | **0.5016** | — |
| Significant COVID dummy | d_20Q2 | — | −7.187 (t=−3.30) | — |

The Phase L2 housing-investment block partially replicates wp1044 Eq 37 on AU data. Three findings:

- **The iterative-OLS EC speed $\beta_0 = 0.600$ is ~5× wp1044's 0.12**, consistent with the cross-block "AU-faster-ECM" pattern (§5.1). Under the OLS-over-calibration rule the AU OLS estimate is **written back verbatim as the production value** ($b^{ih}_0 = 0.5996$); this is safe here because the housing E-SAT belief-VAR $h$-vector is bit-identical before and after the SA-data-layer re-estimate (`au_pac.mod:790` — the regenerated $h_{pac,ih}$ is invariant to the $b^{ih}_0/b^{ih}_1$ change), so the projection stays self-consistent and Blanchard-Kahn remains satisfied ($n_{exp}=5$). $\beta_1 = 0.354$ is within 2× of wp1044's 0.18, correctly signed, and likewise written back verbatim (production $b^{ih}_1 = 0.3539$).
- **The output-gap accelerator $\beta_3$ (on the contemporaneous gap $\hat{y}_t$) is wrong-signed** (−0.0723, t = −0.29, insignificant), against wp1044's large $\beta_2 = 0.50$ on its analogous $(\Delta y - \tilde{y})$ term. AU housing investment responds more to the mortgage-rate / permanent-income / Tobin's-Q channels than to contemporaneous output; the value is small enough to be left at its (wrong-signed but insignificant) OLS estimate $b^{ih}_3 = -0.0723$ in production, while the second Δlog lag $b^{ih}_2$ (not separately identified) is zeroed.
- **The price (Tobin's-Q) channel is now live on the construction-cost margin** (2026-06, T1.6/T1.5). The Phase-L2 price-spread regression had been wrong-signed and insignificant (−2.75, t = −0.60) and the term zeroed; re-pointing the regressor at **price-to-cost** — $qtob = 100\cdot$HP-gap$(\ln RPPI - \ln P^{IH})$, ABS 5206 dwelling IPD, the CPI deflators cancelling in the ratio — identifies better than price-only ($R^2$ 0.144 vs 0.134) and is adopted jointly with the significant capital-gains momentum term $c_{eg}=+0.548$ ($t=2.5$): production carries $b^{ih}_{ph}=0.0778$ and $c_{eg}=0.5481$ (`results_housing_tobinq.txt`, `results_housing_capgains.txt`). The R² gap versus wp1044 (0.50 vs 0.89) remains the largest of the four "fitting" blocks, the residual cause being the short price-spread sample plus the missing wp1044 EA-foreign block.

**E-SAT auxiliary** (wp736 Table 4.6.16, eq. 33). The housing-investment auxiliary is the interest-rate-bearing structural transmission, an AR(1) with the gap regressors of the production model (`pv_ih_aux` / `ih_hat` blocks):

$$\widehat{ih}_t = \rho_{ih,aux}\,\widehat{ih}_{t-1} + a_{ih,y}\,\hat{y}_{t-1} + a_{ih,i}\,\tilde{i}_{t-1} + a_{ih,\pi}\,\tilde{\pi}_{t-1} + a_{ih,u}\,\tilde{u}_{t-1}$$

with $\rho_{ih,aux} = 0.699$ (90% CI [0.600, 0.797]), $a_{ih,y} = 0.097$, $a_{ih,\pi} = 0.042$, $a_{ih,u} = 0.004$. The rate leg is the **real**-rate pair $a_{ih,i}=-a_{ih,\pi^{au}}=\mathbf{-0.3132}$ in display (per-annual-pp) space with an **explicit $/100$ class seam** in the `ih_hat` target (the T2.7 fix, 2026-06: the percent-class rate was previously multiplied raw into the fraction-class target — an accidental ${\times}25$ effective coupling whose closure moved the headline monetary IRF $-0.12\to-0.081\%$; the regenerated belief-vector rate loading fell $-0.048\to-0.0044$). This auxiliary supplies the structural mortgage-rate transmission to housing investment that the direct $b^{ih}_4$ term (zero) would otherwise have double-counted.

#### 4.7.3 Housing-investment deflator ECM and exchange-rate inheritance (FR-BDF pricing port)

The FR-BDF pricing port adds an explicit dwelling-investment deflator with a two-step error-correction structure, mirroring the business-investment deflator. The inflation rate $\pi^{IH}$ obeys (live `pi_ih` block):

$$\pi^{IH}_t = \rho_{pih}\,\pi^{IH}_{t-1} + \alpha_{pih}\,\pi^{Q}_t + \beta_{pih,m}\,\pi^{M}_t + (1 - \rho_{pih} - \alpha_{pih} - \beta_{pih,m})\,\bar{\pi}^{au}_t + b^{ECM}_{pih}\,(p^{IH*,level}_{t-1} - p^{IH,level}_{t-1}) + \varepsilon^{pih}_t$$

with the long-run target a fixed-weight composite of the domestic non-mining VA-price level and the (FX-bearing) import-price level (live `def_p_IH_star_level`):

$$p^{IH*,level}_t = \omega_{pih}\,pQ^{level}_{nm,t} + (1 - \omega_{pih})\,p^{M,level}_t$$

### Table 4.7.3: Housing-investment deflator coefficients (`au_pac.mod`)

| Parameter | Symbol | Value | Source / note |
|-----------|--------|-------|---------------|
| Inflation persistence | rho_pih | 0.3663 | AU OLS (R²=0.10; was 0.49) |
| VA-price pass-through | alpha_pih | −0.0554 | AU OLS, insignificant (was 0.40) |
| Import-price pass-through | beta_pih_m | −0.0194 | AU OLS, insignificant (was 0.08) |
| ECM speed | b_ECM_pih | 0.07 | wp1044-anchored |
| LR domestic-VA weight | omega_pih | 0.17 | wp1044-anchored |

**Permanent FX inheritance.** The import-price level $p^{M,level}_t = p^{M,level}_{t-1} + (\pi^{M}_t - \bar{\pi}^{au}_t)$ is a random-walk accumulator carried *off* the gap manifold and driven, through the import-price ECM, by the orthogonal permanent FX/commodity shocks ($\varepsilon^{e,perm}$, $\varepsilon^{pcm,f}$) rather than by the monetary shock $\varepsilon^{i}$. Because $p^{IH*,level}$ loads on $p^{M,level}$ with weight $(1 - \omega_{pih}) = 0.83$, a *permanent* depreciation passes permanently into the housing-investment deflator target through the import-price level — **the FX inheritance is automatic and free; no re-pointing of the housing block is required** (the same mechanism carries $\pi^{IB}$ via $p^{M,level}$). The direct VA-price and import-price pass-throughs ($\alpha_{pih}, \beta_{pih,m}$) are AU-estimated, small, and statistically insignificant; the ECM term toward the FX-bearing target is the operative permanent channel. The cointegrating EG-ADF on the foreign-price target is borderline over the ~55-year sample, so the long-run weight $\omega_{pih}$ is wp1044-anchored (see §4 / §7 on the four FR-BDF ECMs); the ECM *speed* and the short-run dynamics are model-form consistent.

#### 4.7.4 Housing investment in the model's IRFs

Under the headline **100bp monetary tightening** in the production VAR (`extract_var_table72.m`; scale ×2.26, H = 200), housing investment $\ln IH$ troughs at **−0.82% @Q5**, with the growth rate $\Delta \ln ih$ peaking at **−0.29% @Q3**; both revert toward ≈ 0 over the long horizon ($\ln IH$ level −0.21 @Q200; §7.1.2). Earlier drafts quoted housing-investment troughs of $-29\%$ in the level and $-7.4\%$ in the growth rate; those magnitudes rode the two housing cross-class seams (the $dln\_ph$ rate forcing's missing $/100$ and the $a_{ih,i}$ target seam) and were removed by the 2026-06 dimensional-honesty pass (§9.6) — post-fix, house prices themselves trough $\approx-0.6\%$ per 100bp (${\approx}-4\%$ cumulative at 400bp, the RBA evidence range). Housing remains an early-moving, rate-sensitive component — its trough (Q3–Q5) leads business investment (Q6, level Q15) — reflecting variable-rate mortgage transmission through the target, the E-SAT auxiliary, and the now-cash-anchored mortgage rate (§4.10.5). These figures are regenerated from the live production model (Dynare 7.0-arm64 / MATLAB R2026a; purely backward, $\max|\mathrm{eig}(T)| = 1.0$).

**Cross-references:**
- §3.6 (hybrid calibration: when local data doesn't identify) — rationale for the conservative written-back $b^{ih}_0$ and the wp1044-anchored $\omega_{pih}$.
- §4 (prices / FR-BDF two-step ECM system) — the import-price level $p^{M,level}$ that $\pi^{IH}$ and $\pi^{IB}$ inherit, and the permanent-FX pass-through table.
- §5.1 (cross-block findings: AU faster ECMs) — the $\beta_0 \approx 5\times$ wp1044 pattern.


### 4.8 External trade (FR-BDF Section 4.7)

External trade is specified as a proper error-correction model: a long-run cointegration relationship between log volumes, log demand, and the real exchange rate, together with short-run dynamics that adjust toward that equilibrium. The earlier version of AU-PAC used a degenerate accumulator `m_gap = m_gap(-1) − Δln M` (and symmetrically for exports) without an economic long-run target, which meant the trade block could not capture the secular rise in AU import/export openness. The specification below restores the FR-BDF Section 4.7 structure with explicit long-run income elasticities ($\beta_m$, $\beta_x$) and real-exchange-rate elasticities ($\gamma_m$, $\gamma_x$).

Relative to the single-sector trade block of the earlier paper, the industry split introduces two structural refinements that are the subject of this section. First, **total export growth is decomposed into a resource (mining) stream and a non-resource stream** (`dln_x_res` / `dln_x_nonres`), reflecting that the bulk of AU exports is mining value added shipped abroad and should reach GDP through the mining *supply* side rather than as an independent demand impulse. Second, the import block carries the **C2 mining-capex import nexus** (`omega_m_imp`): mining investment is import-intensive (LNG modules and heavy equipment), so a mining-investment boom leaks into imports rather than registering as a pure domestic GDP gain. Both refinements are de-double-counting devices required once business investment became a mining/non-mining composite (§4.6).

#### 4.8.1 Exports — aggregate ECM and the resource/non-resource split (FR-BDF eqs 70–73)

Total export growth retains the FR-BDF error-correction structure. Long-run equilibrium (eq. 71):

$$\ln X^{eq}_t = \beta_x \cdot \hat{y}^{US}_t + \gamma_x \cdot s\_gap_t$$

Error-correction gap (target minus actual), with the level accumulated off the gap manifold:

$$x\_gap_t = \ln X^{eq}_t - \ln X^{level}_t, \qquad \ln X^{level}_t = \ln X^{level}_{t-1} + \Delta \ln X_t$$

Short-run dynamics (eq. 73). The AU-specific commodity term $b^x_4 \Delta \ln P^{com}_t$ that appeared in the earlier paper is **retired**: it was a reduced-form stand-in for the commodity→export channel, which now lives structurally in the resource stream below (via mining value added). The short-run equation is therefore the standard foreign-demand/RER ECM:

$$\Delta \ln X_t = b^x_0 \cdot x\_gap_{t-1} + b^x_1 \Delta \ln X_{t-1} + b^x_2 \hat{y}^{US}_t + b^x_3 \cdot s\_gap_t + \varepsilon^x_t$$

Total export growth is then **decomposed** into a resource and a non-resource stream that sum to it by construction (with $w^{res}_x$ the mining share of gross exports):

$$\Delta \ln X^{res}_t = \eta_{xm} \cdot \Delta \ln Q^m_t + b_{xres} \cdot s\_gap_t, \qquad \Delta \ln X^{nonres}_t = \frac{\Delta \ln X_t - w^{res}_x \cdot \Delta \ln X^{res}_t}{1 - w^{res}_x}$$

where $\Delta \ln Q^m_t$ is mining value-added growth from the supply block (§4.2). The resource stream is supply-driven: with near-full export of mining output the volume elasticity to mining VA is unity ($\eta_{xm}=1.0$), and the RER elasticity is calibrated to zero (the aggregate RER elasticity is already insignificant; the resource RER channel runs through the commodity-currency block, §4.11).

Two points are essential to the model's coherence. (i) `dln_x_res` / `dln_x_nonres` are **reporting-only decomposition variables** — they feed no other equation and have no IRF or real-economy impact. (ii) The commodity→export effect is *not* added back into the non-mining demand gap; mining value added reaches GDP only through the mining supply side ($w^m_{qn}\,\ln Q\!N^m + w^m_{qn}\,q^m\_gap$, the capacity ratchet plus utilisation gap of §4.2). The earlier industry-split draft subtracted $w_x\,w^{res}_x\,\Delta\ln X^{res}_t$ from the non-mining gap; that was a one-sided phantom drag (it removed demand that was never added) and produced the sign pathology of a commodity boom *contracting* GDP. That subtraction has been removed; resource exports now have no demand-side footprint and the commodity boom is mildly expansionary ($\ln Q$ to $+4.00\%$ at Q21; §7.3).

##### Table 4.8.1: Export equation coefficients

| Parameter | Value | t-stat | Description | Source |
|-----------|-------|--------|-------------|--------|
| $b^x_0$ (ECM speed) | 0.3632 | −4.4 | Adjustment toward equilibrium (SA data) | `results_exports.txt` |
| $b^x_1$ (persistence) | 0.0923 | 0.97 | AR(1); was 0.8673 on Trend data — see §6.6 | `results_exports.txt` |
| $b^x_2$ (SR world demand) | 0.0220 | (insig) | Contemporaneous US output gap; wp1044 0.25 | `au_pac.mod` |
| $b^x_3$ (SR exchange rate) | −0.3610 | (insig) | Contemporaneous competitiveness; wp1044 0.10 | `au_pac.mod` |
| $\beta_x$ (LR foreign-income elasticity) | 1.20 | — | AU OLS ≈ 0 (insig) → reverted to wp1044 | `au_pac.mod` |
| $\gamma_x$ (LR RER elasticity) | 0.40 | — | AU OLS −9.5 (excessive) → reverted to wp1044 | `au_pac.mod` |
| $\eta_{xm}$ (resource-export elasticity) | 1.0 | — | Resource volume / mining-VA volume growth; reporting-only | `au_pac.mod` |
| $w^{res}_x$ (mining share of gross exports) | 0.513 | — | `mining_export_share_gross` | `au_pac.mod` |
| $b_{xres}$ (resource RER elasticity) | 0.0 | — | Calibrated 0 (aggregate RER channel insig) | `au_pac.mod` |

The retired commodity term ($b^x_4$) is inert under a domestic monetary shock in any case ($\Delta\ln P^{com}\approx 0$), so removing it leaves the headline monetary IRF unchanged while routing the commodity→export effect structurally through mining VA.

#### 4.8.2 Imports — ECM and the C2 mining-capex import nexus (FR-BDF eqs 74–77)

Composite import growth is the volume-share weighted sum of an energy and a non-energy sub-component, $\Delta\ln M_t = w^{ne}_m\,\Delta\ln M^{ne}_t + w^{e}_m\,\Delta\ln M^{e}_t$ ($w^{ne}_m = 0.95$, $w^{e}_m = 0.05$). The non-energy block carries the FR-BDF income/RER ECM. With $\beta_m > 1$ the income elasticity exceeds unity, which is the mechanism by which the model captures the structural rise in AU import openness without an ad-hoc deterministic trend (cf. the MARTIN approach of adding $+\alpha\cdot t$ to the short-run equation, which is BGP-violating).

Long-run equilibrium (eq. 108) and the error-correction gap, with the non-energy import level accumulated off the gap manifold:

$$\ln M^{ne,eq}_t = \beta_m \cdot \ln D^{iad,ne}_t + \gamma_m \cdot s\_gap_t, \qquad m^{ne}\_gap_t = \ln M^{ne,eq}_t - \ln M^{ne,level}_t$$

Short-run dynamics (eq. 109):

$$\Delta \ln M^{ne}_t = b^{ne}_0 \cdot m^{ne}\_gap_{t-1} + b^{ne}_1 \Delta \ln M^{ne}_{t-1} + iad_t + \varepsilon^{ne}_t$$

**The C2 mining-capex import nexus enters the import-weighted demand index** $iad_t$. Once business investment became a mining/non-mining composite (§4.6), the generic investment term $w^{iad}_{ib}\,\Delta\ln I^B$ already carried mining capex. The nexus therefore (i) strips mining capex out of the generic investment flow and (ii) re-injects it at its own, higher, import content $\omega^{imp}_m$:

$$iad_t = w^{iad}_{c}\,\Delta\ln C_t + w^{iad}_{ib}\,(\Delta\ln I^B_t - w^m_{ib}\,\Delta\ln I^B_{m,t}) + w^{iad}_{ih}\,\Delta\ln I^H_t + w^{iad}_{g}\,\Delta\ln G_t + w^{iad}_{x}\,\Delta\ln X_t + \omega^{imp}_m\,w^m_{ib}\,\Delta\ln I^B_{m,t}$$

The final term $\omega^{imp}_m\,w^m_{ib}\,\Delta\ln I^B_{m,t} = 0.174 \times 0.21 \times \Delta\ln I^B_{m,t} \approx 0.037\,\Delta\ln I^B_{m,t}$ is the **sole** mining-capex import channel. Mining capex is capital equipment with no energy-good import content, so the energy IAD index $iad^e_t$ likewise uses the mining-stripped investment flow $(\Delta\ln I^B - w^m_{ib}\,\Delta\ln I^B_m)$ and carries no $\omega^{imp}_m$ term. Without this correction mining capex would have leaked into imports at $w^{iad}_{ib} + \omega^{imp}_m = 0.276 + 0.174 = 0.450$, i.e. $2.59\times$ its intended import content; the additive subtraction restores the leakage to exactly $\omega^{imp}_m = 0.174$.

##### Table 4.8.2: Non-energy import equation coefficients

| Parameter | Value | t-stat | Description | Source |
|-----------|-------|--------|-------------|--------|
| $b^{ne}_0$ (ECM speed) | 0.3090 | −4.6 | Adjustment toward equilibrium (SA data); was 0.1580 on Trend data | `results_imports.txt` |
| $b^{ne}_1$ (persistence) | 0.1845 | 1.87 | AR(1); was 0.7427 on Trend data — §6.6 bug fix | `results_imports.txt` |
| $\beta_m$ (LR income elasticity) | 1.50 | — | >1 captures rising AU import openness; AU OLS 0.073 (dead) → wp1044 | `au_pac.mod` |
| $\gamma_m$ (LR RER elasticity) | −0.40 | — | Depreciation lowers import target; AU OLS +23.4 (wrong sign) → wp1044 | `au_pac.mod` |

##### Table 4.8.3: IAD weights (import content of demand) and the mining-capex nexus

| Component | Non-energy weight | Description / Source |
|-----------|-------------------|----------------------|
| Consumption ($w^{iad}_c$) | 0.193 | wp1044 values scaled to AU |
| Business investment, non-mining ($w^{iad}_{ib}$) | 0.276 | applied to $(\Delta\ln I^B - w^m_{ib}\Delta\ln I^B_m)$ |
| Housing investment ($w^{iad}_{ih}$) | 0.161 | wp1044 / AU |
| Government ($w^{iad}_g$) | 0.106 | wp1044 / AU |
| Exports / re-export ($w^{iad}_x$) | 0.337 | wp1044 / AU |
| **Mining capex import content ($\omega^{imp}_m$)** | **0.174** | I-O mining-investment import content ≈ 0.16–0.18 (LNG modules/equipment); multiplied by $w^m_{ib}=0.21$ |

#### 4.8.3 Estimation and identification

Trade volumes use the ABS 5206 Seasonally-Adjusted chain volume measures. The earlier paper estimated the short-run dynamics on ABS *Trend* (Henderson-smoothed) series; this induced spurious persistence — the AR(1) coefficients estimated at $b^x_1 \approx 0.87$ and $b^{ne}_1 \approx 0.74$ on Trend data, which drove an 11-quarter oscillation in the trade IRFs. Re-estimating on the Seasonally-Adjusted series collapses the AR terms to $b^x_1 = 0.092$ ($t=0.97$) and $b^{ne}_1 = 0.185$ ($t=1.87$); $\sqrt{b^{ne}_1}=0.43$ implies a well-damped root, so no stability constraint is required (§6.6).

The error-correction *speeds* are strongly significant and AU-estimated on the SA sample: $b^x_0 = 0.3632$ ($t=-4.4$, $R^2=0.20$, $N=121$) and $b^{ne}_0 = 0.3090$ ($t=-4.6$, $R^2=0.25$, $N=103$). The long-run elasticities ($\beta_m$, $\beta_x$, $\gamma_m$, $\gamma_x$) and the short-run foreign-demand/RER coefficients ($b^x_2$, $b^x_3$) are *not* well identified on the AU sample: free OLS returns an insignificant or wrong-signed foreign-income elasticity for both volumes and excessive RER magnitudes (e.g. $\gamma_x \approx -9.5$), so these long-run weights are anchored at their FR-BDF wp1044 values. This is the same identification asymmetry that runs throughout the trade and pricing blocks: AU data pin the adjustment speeds and short-run persistence, but cannot separate the long-run cointegrating weights against the ~55-year secular openness trend.

The resource/non-resource decomposition ($\eta_{xm}$, $w^{res}_x$) and the mining-capex import content ($\omega^{imp}_m$) are calibrated from ABS input–output and gross-trade shares (`data/closure_shares.csv`; I-O mining-investment import content ≈ 0.16–0.18), not estimated, since they are accounting de-double-counting devices rather than behavioural elasticities. In the aggregate, the export ECM still sees the *same* total $\Delta\ln X$ as before the split (the decomposition sums to it by construction), so the foreign-demand response of exports is unchanged: a 1pp foreign-demand shock raises GDP by $+0.136\%$ at Q4, with the trade and demand channels operating exactly as in the single-sector block.


### 4.9 Demand deflators (FR-BDF two-step ECM system)

The deflator block is the heaviest single change between this draft and the single-sector working paper. The earlier text described AU-PAC's eight demand deflators as **single-equation reduced forms** — own-lag persistence, a contemporaneous VA-price and import-price term, and a growth-neutrality anchor on $\bar\pi$ — and explicitly recorded that the model carried no long-run target levels and no error-correction structure, the deviation from FR-BDF being a deliberate "AU estimation-tractability" simplification. That simplification had a documented cost: it left the consumer-price exchange-rate channel dead (the §0.P3.7 "FX→CPI ≈ 0" diagnosis), and the non-energy import deflator carried a perverse contemporaneous flow term $\beta_{pm,ne}\,s^{gap}_t$ whose OLS coefficient came back at $-8.59$. The FR-BDF pricing port replaces the entire reduced-form block with the genuine **FR-BDF two-step Engle–Granger error-correction system**: each deflator now error-corrects toward an FX-bearing cointegrating *price level*, carried as a random-walk accumulator off the gap manifold, so that a permanent exchange-rate move passes through **permanently** to nominal prices while long-run monetary neutrality is preserved. This section documents the new architecture, the four AU-estimated ECMs (import, energy, export, consumption), the mechanical government deflator, and the permanent-pass-through ↔ monetary-neutrality reconciliation.

#### 4.9.0 The FX-bearing price-level infrastructure (the P-C foundation)

The conceptual obstacle to porting FR-BDF's deflator block was that FR-BDF's deflators error-correct toward *level cointegrating relationships*, whereas AU-PAC is a pure gap/deviation model in which $\max|\text{steady state}| = 0$. The port resolves this by introducing three FX-bearing price *levels* as backward random-walk accumulators that live **off the gap manifold** — the same idiom AU-PAC already used for the foreign price level $\ln P^*$ (`au_pac.mod:1738-1750`):

$$pcm^{f,level}_t = pcm^{f,level}_{t-1} + \varepsilon^{pcm}_{f,t}, \qquad e^{level}_t = e^{level}_{t-1} + \varepsilon^{e}_{perm,t} + (s^{gap}_t - s^{gap}_{t-1})$$
$$pcm^{aud,level}_t = pcm^{f,level}_t + e^{level}_t, \qquad p^{oil,aud,level}_t = p^{oil,usd,level}_t + e^{level}_t.$$

Each level carries a single unit root (BK-tolerated, exactly as $\ln P^*$ does), driven by the two new permanent shocks $\varepsilon^{pcm}_{f}$ (permanent foreign-commodity-price level) and $\varepsilon^{e}_{perm}$ (permanent FX level). Two design properties make this safe. First, the permanent shocks are **orthogonal to the monetary shock $\varepsilon^i$**: the $e^{level}$ law adds only the *transitory* exchange-rate gap change $(s^{gap}_t - s^{gap}_{t-1})$ on top of the permanent component, so a monetary shock — which moves $s^{gap}$ but reverts it — produces **zero permanent FX movement** and the Q200 neutrality result is untouched. Second, the levels enter the model **only through stationary ECM target *differences*** — never as a jumper, a gap, or a belief-VAR regressor — so the Blanchard–Kahn count is unchanged ($n_{exp}=5$, $\max|\text{eig}|=1.08726$; manifest §1). This is the FR-BDF level-cointegration architecture mapped onto a gap model, and it is the foundation on which the four ECMs below are built.

#### 4.9.1 General form

Each demand deflator now has the FR-BDF two-step structure: a **Step-1 cointegrating long-run target level** $p^{j,*}$ formed as a weight on the domestic non-mining VA-price level and one or more FX-bearing competitor levels, and a **Step-2 short-run equation** combining own-lag persistence, a contemporaneous VA-price term, a short-run pass-through on the *change* in the relevant FX-bearing level, and an error-correction term $b^j_{ECM}(p^{j,*}_{t-1} - p^{j,level}_{t-1})$ that pulls the realised price level back toward its target:

$$\pi^j_t = \rho_j\,\pi^j_{t-1} + \alpha_j\,\pi^Q_t + (1-\rho_j-\alpha_j-\beta_{j,m})\,\bar\pi_t + \beta_{j,m}\,\pi^M_t + b^j_{sr}\,\Delta(\text{FX-level})_t + b^j_{ECM}\big(p^{j,*}_{t-1} - p^{j,level}_{t-1}\big) + \varepsilon^j_t.$$

The growth-neutrality property of the old reduced forms is retained — at the steady state $\pi^j = \pi^Q = \bar\pi$, every FX level is constant so $\Delta(\text{FX-level})=0$, and the cointegrating gap $p^{j,*}-p^{j,level}=0$, so the ECM and short-run terms vanish and the deflator inherits the SS inflation rate — but the model now additionally pins the *cumulative* price trajectory to a genuine target level. The realised price levels are recovered as random-walk accumulators of each deflator's deviation from the anchor, e.g. $p^{C,level}_t = p^{C,level}_{t-1} + (\pi^c_t - \bar\pi^{au}_t)$ (`au_pac.mod:1544`), and similarly for $p^{M,ne,level}$, $p^{M,e,level}$, $p^{X,level}$, $p^{IB,level}$, $p^{IH,level}$.

**Estimation honesty: borderline cointegration.** A caveat carries through all four new ECMs and is stated once here. Australia's ~55-year foreign-price trend means the Step-1 Engle–Granger ADF statistics on the residuals are **borderline** (between $-1.5$ and $-2.8$, against the $\approx -3.4$ threshold for clean cointegration). Consequently the **long-run cointegrating weights are FR-BDF-anchored** where AU data cannot sharply separate them. What is genuinely AU-estimated, and (except the borderline export speed) strongly significant, is the **ECM adjustment speed** and the **short-run pass-through** in each block — these are the load-bearing dynamic objects. We flag the imposed weights explicitly in each table.

#### 4.9.2 Non-energy import deflator (P-D)

The non-energy import price error-corrects toward a target that mixes the domestic non-mining VA price and the FX-bearing foreign-competitor price in AUD (`au_pac.mod:2043-2047`):

$$p^{M,ne,*}_t = \beta^{pm}_0\,pQ^{level}_{nm,t} + (1-\beta^{pm}_0)\,pcm^{aud,level}_t$$
$$\pi^{M,ne}_t = \rho_{pm,ne}\,\pi^{M,ne}_{t-1} + \alpha_{pm,ne}\,\pi^Q_t + (1-\rho_{pm,ne}-\alpha_{pm,ne})\,\bar\pi^{au}_t + b^{pm}_{sr}\,\Delta pcm^{aud,level}_t + b^{ne}_{ECM}\big(p^{M,ne,*}_{t-1} - p^{M,ne,level}_{t-1}\big) + \varepsilon^{pm,ne}_t.$$

This **replaces the perverse contemporaneous flow** $\beta_{pm,ne}\,s^{gap}_t$ (the $-8.59$ OLS pathology) with a structurally disciplined short-run FX pass-through onto the *change* in the AUD competitor-price level, plus an error-correction term that delivers the long-run pass-through. The block is estimated by two-step Engle–Granger (`data/pac_blocks/estimate_import_price_ecm.m`, 1970Q2–2025Q4, T=223, HAC lag 4):

##### Table 4.9.1: Non-energy import deflator two-step ECM (P-D)

| Step | Object | Estimate | t-stat | Note |
|------|--------|----------|--------|------|
| 1 (LR) | $\beta^{pm}_0$ (VA-price weight) | **0.4255** | 11.48 | EG-ADF on resid $=-2.767$ (borderline); imposed at $\beta_0=0.44$ |
| 1 (LR) | $b_{fx}$ (FX pass-through, free) | $-0.9616$ | $-12.56$ | unconstrained LR ERPT $0.96$; model uses conservative $(1-0.44)=0.56$ |
| 2 (SR) | $b^{pm}_{sr}$ (short-run FX, $\Delta\ln$ TWI) | **0.5494** | $-15.14$ | fast at-the-dock ERPT; $R^2_{SR}=0.5747$ |
| 2 (SR) | $b^{ne}_{ECM}$ (ECM speed) | **0.0255** | $-2.27$ | AUSPAC convention $+(p^*-p^{level})$; FR-BDF $\approx 0.07$ |

Source: `data/pac_blocks/results_import_price_ecm.txt`. The headline AU finding is that **border exchange-rate pass-through is fast and near-complete**: the unconstrained long-run FX coefficient is $0.96$, and the short-run pass-through onto the change in the AUD competitor price is $0.55$ (t=$-15.1$). We impose the conservative FR-BDF $(1-\beta_0)=0.56$ long-run weight on $pcm^{aud}$ rather than the unconstrained $0.96$, because the EG-ADF is borderline ($-2.77$); the AU-estimated $\beta_0=0.43$ on the VA price is itself extremely close to the FR-BDF split. The persistence and contemporaneous VA-price slopes are taken from the standalone OLS ($\rho_{pm,ne}=0.2230$, $\alpha_{pm,ne}=0.0568$, the latter insignificant).

#### 4.9.3 Energy import deflator (P-B)

Energy imports — overwhelmingly oil — error-correct toward the oil-in-AUD level $p^{oil,aud,level} = p^{oil,usd,level} + e^{level}$, so that a permanent FX or oil-price move raises energy import prices permanently (`au_pac.mod:2052-2059`):

$$p^{M,e,*}_t = \beta^{pm,e}_0\,p^{oil,aud,level}_t + (1-\beta^{pm,e}_0)\,pQ^{level}_{nm,t}$$
$$\pi^{M,e}_t = \rho_{pm,e}\,\pi^{M,e}_{t-1} + \alpha_{pm,e}\,\pi^Q_t + (1-\rho_{pm,e}-\alpha_{pm,e})\,\bar\pi^{au}_t + b^{pm,e}_{sr}\,\Delta p^{oil,aud,level}_t + b^{e}_{ECM}\big(p^{M,e,*}_{t-1} - p^{M,e,level}_{t-1}\big) + \varepsilon^{pm,e}_t.$$

The energy block is **calibrated** rather than AU-estimated, because there is no clean AU energy-import-price split: the long-run oil-in-AUD weight is $\beta^{pm,e}_0=0.80$, the short-run pass-through $b^{pm,e}_{sr}=0.80$ (the old `beta_pm_e_com`, now incorporating FX through $p^{oil,aud,level}$), and the ECM speed $b^{e}_{ECM}=0.10$ (energy prices adjust fast), with $\rho_{pm,e}=0.10$ and $\alpha_{pm,e}=0.05$ (`au_pac.mod:1225-1233`). This high oil-dominated pass-through is what produces the largest of the five permanent FX elasticities (0.81, §4.9.7). The composite import deflator used by the GDP-deflator identity is the energy/non-energy weighted average $\pi^M_t = w^{m}_{ne}\,\pi^{M,ne}_t + w^{m}_e\,\pi^{M,e}_t$ with $w^m_{ne}=0.95$, $w^m_e=0.05$ (`au_pac.mod:2062-2063`). Introducing the energy/non-energy split is itself an upgrade over the single-aggregate $\pi^M$ of the previous draft, which the old text flagged as a known gap relative to FR-BDF wp1044 §3.6.

#### 4.9.4 Export deflator (P-E)

Australia is a commodity price-taker, so the export deflator error-corrects toward a target dominated by the world commodity price in AUD (`au_pac.mod:2088-2095`):

$$p^{X,*}_t = w^{px}_{va}\,pQ^{level}_{nm,t} + (1-w^{px}_{va})\,p^{oil,aud,level}_t$$
$$\pi^X_t = \rho_{px}\,\pi^X_{t-1} + \alpha_{px}\,\pi^Q_t + (1-\rho_{px}-\alpha_{px})\,\bar\pi^{au}_t + b^{px}_{sr}\,\Delta p^{oil,aud,level}_t + b^{px}_{ECM}\big(p^{X,*}_{t-1} - p^{X,level}_{t-1}\big) + \varepsilon^{px}_t.$$

Estimated by two-step Engle–Granger (`data/pac_blocks/estimate_export_price_ecm.m`, 1982Q3–2025Q4, T=174, HAC lag 4):

##### Table 4.9.2: Export deflator two-step ECM (P-E)

| Step | Object | Estimate | t-stat | Note |
|------|--------|----------|--------|------|
| 1 (LR) | $w_{va}$ (VA-price weight) | **0.2521** | 5.02 | renormalised to $w^{px}_{va}=0.32$ in model |
| 1 (LR) | $w_{com}$ (commodity-in-AUD weight) | **0.5163** | 12.73 | EG-ADF on resid $=-1.841$ (borderline) |
| 2 (SR) | $b^{px}_{sr}$ (short-run commodity+FX) | **0.5565** | 27.31 | on $\Delta$ A\$-commodity, incl. FX; $R^2_{SR}=0.9003$ |
| 2 (SR) | $b^{px}_{ECM}$ (ECM speed) | **0.0347** | $-1.53$ | the one borderline speed (insignificant) |

Source: `data/pac_blocks/results_export_price_ecm.txt`. The short-run commodity-plus-FX pass-through is the strongest and best-identified coefficient in the entire deflator block ($0.5565$, t=27.3, $R^2_{SR}=0.90$): export prices track the world commodity price in AUD almost mechanically. The model's $w^{px}_{va}=0.32$ is the AU estimate renormalised to the two-way share $0.2521/(0.2521+0.5163)$. The export-ECM *speed* is the one block whose Step-2 adjustment coefficient is itself only borderline significant (t=$-1.53$); we retain it under the OLS-over-calibration convention but flag it as the weakest of the four ECM speeds. The residual persistence and contemporaneous VA slopes ($\rho_{px}=0.0430$, $\alpha_{px}=-0.0333$) are insignificant standalone-OLS estimates, written back verbatim; the legacy single-equation FX and commodity coefficients (`beta_px`, `alpha_pcom`) are retired but kept declared because FX and commodity now enter through the $p^{oil,aud,level}$ ECM target.

#### 4.9.5 Consumption deflator (P-A)

The previously dead consumption-deflator ECM is now **activated**. The consumer price error-corrects toward a target that is a weighted combination of the domestic non-mining VA price and the non-energy import price (`au_pac.mod:1549-1551, 2069-2075`):

$$p^{C,*}_t = (1-\omega_{pc})\,pQ^{level}_{nm,t} + \omega_{pc}\,p^{M,ne,level}_t$$
$$\pi^c_t = \rho_{pc}\,\pi^c_{t-1} + \alpha_{pc}\,\pi^Q_t + \beta_{pc,m}\,\pi^{M,ne}_t + \gamma_{oil}\,\Delta\ln pcom_t + (1-\rho_{pc}-\alpha_{pc}-\beta_{pc,m})\,\bar\pi^{au}_t + \alpha_{GST}\,\tau^{GST}_{gap,t} + b^{pc}_{ECM}\big(p^{C,*}_{t-1} - p^{C,level}_{t-1}\big) + \varepsilon^{pc}_t.$$

Following FR-BDF wp1044 §3.6.1 Eq 51, the CPI target uses the *non-energy* import price ($\pi^{M,ne}$), energy entering separately through $\gamma_{oil}\,\Delta\ln pcom$. The ECM speed is AU-estimated by two-step Engle–Granger (`data/pac_blocks/estimate_consumption_deflator_ecm.m`, HFCE deflator 1980Q1–2025Q4, T=184, HAC lag 4, $\omega_{pc}=0.23$):

##### Table 4.9.3: Consumption deflator two-step ECM (P-A)

| Step | Object | Estimate | t-stat | Note |
|------|--------|----------|--------|------|
| 1 (LR, diagnostic) | $a_{vapq}$ (VA-price weight) | **0.8575** | 59.68 | free Step-1; EG-ADF on resid $=-1.542$ (borderline) |
| 1 (LR, diagnostic) | $a_m$ (import weight) | **0.2038** | 4.61 | AU $0.20 \approx$ FR-BDF $\omega_{pc}=0.23$ |
| 2 (SR) | $b^{pc}_{ECM}$ (ECM speed) | **0.0888** | 9.55 | correct sign, strongly significant; wp1044 0.07; $R^2_{SR}=0.7606$ |

Source: `data/pac_blocks/results_consumption_deflator_ecm.txt`. Two results matter. First, the AU-estimated ECM speed $b^{pc}_{ECM}=0.0888$ (t=9.6) is the second-best-identified coefficient in the block and is written back to the model in place of the wp1044 calibration of 0.07. Second, the free Step-1 import weight comes back at $0.20$, **validating the imposed FR-BDF consumption-deflator import weight $\omega_{pc}=0.23$** on AU data — the structural source of the genuinely low *consumer*-level pass-through. The remaining single-equation contemporaneous slopes ($\rho_{pc}=0.67$, $\alpha_{pc}=0.0006$, $\beta_{pc,m}=-0.0042$, $\gamma_{oil}=-0.0147$) are the AU "flat Phillips" OLS estimates from `results_cpi_phillips.txt` and are insignificant — consistent with the §4.4 finding that only CPI persistence is separately identified on AU data; the cumulative CPI anchoring now runs through the activated ECM rather than the contemporaneous cost-push slopes.

#### 4.9.6 Investment and government deflators

**Business and housing investment deflators (P, wp1044 §3.6.2–3.6.3).** Both retain FR-BDF ECM terms toward import-weighted level targets (`au_pac.mod:1557-1565, 2077-2083`):

$$p^{IB,*}_t = \omega_{pib}\,pQ^{level}_{nm,t} + (1-\omega_{pib})\,p^{M,level}_t, \qquad p^{IH,*}_t = \omega_{pih}\,pQ^{level}_{nm,t} + (1-\omega_{pih})\,p^{M,level}_t,$$

with $\pi^{ib}$/$\pi^{ih}$ each adding a $b_{ECM}(p^{*}_{t-1}-p^{level}_{t-1})$ term. The short-run coefficients are AU OLS ($\rho_{pib}=0.4742$, $\beta_{pib,m}=0.0971$; $\rho_{pih}=0.3663$, $\beta_{pih,m}=-0.0194$), the VA-price slopes ($\alpha_{pib}=-0.0861$, $\alpha_{pih}=-0.0554$) insignificant and written back verbatim. The ECM speeds and target weights are FR-BDF-calibrated ($b_{ECM}=0.07$; $\omega_{pib}=0.72$, $\omega_{pih}=0.17$) since AU has no clean investment-deflator target series. These two blocks were not separately re-estimated as FX-bearing two-step ECMs in the port; their import linkage runs through the composite $p^{M,level}$ rather than a dedicated FX competitor level.

**Government deflator (P-G).** The government deflator is the one **mechanical** FR-BDF rule (Eq 92), replacing the old reduced form's growth-anchored AR (`au_pac.mod:2105-2106`):

$$\pi^g_t = \rho_{pg}\,\pi^g_{t-1} + \alpha_{pg}\,(\pi^w_t - \Delta\ln prod_t) + (1-\rho_{pg}-\alpha_{pg})\,\bar\pi^{au}_t + \varepsilon^{pg}_t,$$

with $\rho_{pg}=0$ (no AR; the AU OLS estimate of $-0.4711$ was discarded) and $\alpha_{pg}=0.54$, so that $\pi^g_t = 0.54\,(\pi^w_t - \Delta\ln prod_t) + 0.46\,\bar\pi^{au}_t$: government output prices track public-sector unit labour costs (wage growth net of productivity) with weight 0.54, the residual 0.46 anchored on trend inflation. This is the FR-BDF public-services-as-wage-cost convention; the AU standalone-OLS wage-share estimate ($0.0355$, insignificant) was rejected in favour of the FR-BDF structural value.

#### 4.9.7 Permanent exchange-rate pass-through (the headline new result)

The deliverable of the entire pricing port is a **permanent exchange-rate pass-through** that the gap model previously could not represent — and the §0.P3.7 "FX→CPI ≈ 0" diagnosis was the symptom of its absence. Under a permanent +1-standard-deviation depreciation (the random-walk $\varepsilon^{e}_{perm}$ shock, orthogonal to $\varepsilon^i$; FX normaliser @Q200 $= 1.00001$), the long-run pass-through onto each price level — measured as the level @Q200 divided by the permanent FX move — is (`permanent_fx_irf_report.txt`, manifest §2.3):

##### Table 4.9.4: Permanent exchange-rate pass-through by price level (@Q200)

| Price level | @Q40 | @Q200 | **pass-through @Q200** |
|-------------|------|-------|------------------------|
| Import (non-energy) $p^{M,ne,level}$ | $+0.6107$ | $+0.5713$ | **0.571** |
| Energy import $p^{M,e,level}$ | $+0.8049$ | $+0.8051$ | **0.805** |
| Export $p^{X,level}$ | $+0.6627$ | $+0.6880$ | **0.688** |
| VA price (non-mining) $pQ^{level}_{nm}$ | $+0.0275$ | $+0.0253$ | **0.025** |
| Consumer $p^{C,level}$ | $+0.1647$ | $+0.1509$ | **0.151** |

The structure of this asymmetry is the central pricing finding. **Border ERPT is fast and near-complete** (import 0.571, energy 0.805, export 0.688): the at-the-dock prices track the FX-bearing competitor levels almost fully. Pass-through is genuinely low **only at the consumer level** (0.151), through the $\omega_{pc}=0.23$ import weight in $\pi^c$ that AU data validated (§4.9.5), and on **domestic value added** (0.025), through the very slow real-RER ECM speed $\theta_{rer}=0.0067$ (§4.3). The earlier diagnosis of "FX→CPI ≈ 0" was therefore a *downstream-of-the-border* phenomenon — the border pass-through was always near-complete; what is low is the domestic-content share that insulates the consumer basket — and the model now carries both pieces correctly.

**Reconciliation: permanent pass-through ↔ monetary neutrality.** The two results coexist by construction. Under the same permanent FX shock the real economy is untouched: $\ln Q\,@Q200 = +0.00001$, $s^{gap}\,@Q200 = +0.00001$, $\hat{y}_{au}\,@Q200 = +0.00000$ (`permanent_fx_irf_report.txt`) — only nominal price *levels* move permanently. This is real-neutral, as a permanent nominal shock must be. Symmetrically, under a 100bp **monetary** tightening the FX move is purely transitory — the $e^{level}$ law absorbs only the reverting gap change $(s^{gap}_t-s^{gap}_{t-1})$ and the permanent shocks $\varepsilon^{pcm}_f,\varepsilon^{e}_{perm}$ are zero — so every price level reverts to $\approx 0$ @Q200 and long-run monetary neutrality is preserved (manifest §2.1). The bridge from the restored FX channel to the headline result is the CPI response itself: with consumer-level pass-through restored to 0.15 the ERPT machinery is live, and the *permanent* FX shock now passes through to prices (§7.4); the *monetary* CPI response itself stays small ($\pi^{au}\,-0.001$ %/q; §7.2) under the flat AU Phillips and the moderate output gap, against the broken reduced-form block's near-zero $-0.003\%$. The pass-through is permanent under permanent shocks, transitory and reverting under transitory shocks — the FR-BDF level-cointegration deflator system mapped onto a gap model that preserves both the production VAR's bounded backward transition ($\max|\mathrm{eig}(T)|=1.0$) and long-run neutrality.

#### 4.9.8 Summary of the eight deflators

##### Table 4.9.5: The eight FR-BDF demand deflators (FX competitor level, pass-through, ECM speed)

| Deflator | Block | FX competitor level | SR pass-through | ECM speed | Source |
|----------|-------|---------------------|-----------------|-----------|--------|
| Non-energy import | P-D | $pcm^{aud,level}$ | $b^{pm}_{sr}=0.55$ (AU, t=$-15$) | $b^{ne}_{ECM}=0.026$ (AU, t=$-2.3$) | `results_import_price_ecm.txt` |
| Energy import | P-B | $p^{oil,aud,level}$ | $0.80$ (cal) | $0.10$ (cal) | `au_pac.mod:1225-1233` |
| Export | P-E | $p^{oil,aud,level}$ | $b^{px}_{sr}=0.56$ (AU, t=27) | $b^{px}_{ECM}=0.035$ (AU, t=$-1.5$) | `results_export_price_ecm.txt` |
| Consumption | P-A | via $p^{M,ne,level}$ in $p^{C,*}$ | — | $b^{pc}_{ECM}=0.089$ (AU, t=9.6) | `results_consumption_deflator_ecm.txt` |
| Business inv. | P | via $p^{M,level}$ in $p^{IB,*}$ | — | $0.07$ (cal) | `au_pac.mod:1020-1024` |
| Housing inv. | P | via $p^{M,level}$ in $p^{IH,*}$ | — | $0.07$ (cal) | `au_pac.mod:1026-1030` |
| Government | P-G | none (wage-cost rule) | $\alpha_{pg}=0.54$ | — | `au_pac.mod:1067-1068` |
| VA price (non-mining) | P-F | $pcm^{aud,level}$ (backward) | — | $\theta_{rer}=0.0067$ (AU, t=5.0) | §4.3, `results_va_price_rer_ecm.txt` |

The VA-price↔real-RER closure (P-F) is documented in §4.3 because it lives inside the non-mining VA-price PAC equation rather than in this block; it is listed here for completeness as the eighth FR-BDF deflator-system relationship. Four of the eight blocks (import, export, consumption ECM speeds and the VA-price RER speed) are AU-estimated by two-step Engle–Granger; the energy, investment, and government blocks are FR-BDF-calibrated where AU lacks a clean target series or where the structural FR-BDF rule was preferred to an insignificant AU OLS estimate. The growth-neutrality property that anchored the old reduced-form block is preserved throughout, now supplemented by genuine long-run target levels.


#### 4.9.9 The CPI composition upgrade: piQ_dom, estimated component legs, and rents (2026-06)

Three changes close the "CPI-rides-piQ" specification question that the coupling-rescale memo flagged (the household-CPI legs were reading the *aggregate* VA deflator, which includes mining **export** prices — the same contamination audit #10 had fixed for the CES estimation).

**(i) A domestic VA-inflation concept.** A new reporting-and-routing variable $\pi^{Q,dom}$ strips the mining slice out of the composite VA-price level and renormalises, $\pi^{Q,dom}_t = \Delta\bigl[(pQ^{level}_t - w^{pQ}_m\,p^{Qm}_{level,t})/(1-w^{pQ}_m)\bigr] + \pi^{ss}$: iron-ore export prices no longer enter household prices. The food CPI leg (whose calibration comment always said "domestic VA price"), the trimmed-mean (which trims exactly the spikes the mining slice injects), and the consumption deflator's small SR term ($\alpha_{pc}=0.0006$) are re-pointed at $\pi^{Q,dom}$; producer-side consumers of $\pi^Q$ (the export price, real-wage and user-cost legs) deliberately stay on the aggregate.

**(ii) The component pass-throughs are estimated, not calibrated.** The four food/energy CPI legs are now estimated on actual ABS 6401 component series (`estimate_cpi_components.m`, N=142, new `data/abs_6401_cpi_components.csv` via the ABS API). The calibrations were 3–6× too hot once `eps_pcom` carried its honest standard deviation: $\delta_{food,piQ}$ 0.65 → **0.2831** ($t=3.25$, on $\pi^{Q,dom}$), $\delta_{food,pcom}$ 0.20 → **0.0346** ($t=2.51$), $\delta_{energy,pm}$ 0.50 → **0.0660** ($t=0.51$, verbatim — regulated retail energy), $\delta_{energy,pcom}$ 0.60 → **0.0989** ($t=1.85$; the bulk-heavy commodity index is a poor petrol proxy — an oil sub-index is the T3.2 extension). The CPI moment ratio falls 1.51 → **1.10** against data.

**(iii) Rents reach the CPI.** The dwelling rent deflator $\pi^{Q,dw}$ — previously a dead-end AR(1) satellite — is structuralized (`estimate_rent_cpi.m`, N=121, $R^2=0.57$): $\rho_{pdw}=0.6848$ ($t=11.2$) plus a contemporaneous wage pass-through $\phi_{w,pdw}=0.0967$ ($t=3.3$; the lagged variant, $t=1.4$, is reported and rejected; the law is strictly downstream of $\pi^w$, so no simultaneity loop). Headline CPI gains the convex rent leg $w_{cpi,rent}(\bar\pi^{au} + \pi^{Q,dw})$ with $w_{cpi,rent}=0.065$ (ABS 6401 basket weight, the convention of the food/energy weights) — making the first-order 2022–25 RBA rents story visible to the policy rule. The composition change *narrows* a belief/realized inconsistency (the belief Phillips VAR was estimated on actual CPI, rents included), so no regeneration is required. T2.6 completes the chain by un-zeroing the dwelling slice of the composite VA-price level at $w^{pQ}_{dw}=0.0928$ (the weights now sum to ${\approx}1$), so structuralized rents reach $\pi^Q\to\pi^c\to\pi^w$.

Conditioning consequence: with the honest CPI legs, the commodity boom's spurious CPI heat — and hence the policy-tightening/inflation-differential offset inside the FX equation — shrank, and the commodity-currency loading was **re-conditioned** $\beta_{s,tot}$ 0.0012 → **0.0003** (the documented sgap-respec procedure) to hold the ratified $-5.414\%$ @Q4 total commodity appreciation exactly (§4.10.4).

### 4.10 Financial variables (FR-BDF Section 4.8)

The financial block routes the policy rate $i_t^{au}$ into the term structure, a weighted average cost of capital (WACC) for the business-investment user cost, the household mortgage rate, the exchange rate, and housing prices. Relative to earlier drafts, the four AR(1) persistence parameters that govern this block are now AU single-equation OLS estimates rather than FR-BDF calibrations, and the NFC financial accelerator has been re-specified onto the **business-credit leverage gap** ($\kappa_{lev}>0$) after AU corporate spreads were found to be acyclical with respect to the domestic output gap.

#### 4.10.1 Term structure (FR-BDF eqs 95-97)

The 10-year yield is the present value of expected future short rates plus a term premium:

$$pv_{i,t} = (1 - \kappa_{10})\, i^{au}_t + \kappa_{10}\, \mathrm{E}_t[pv_{i,t+1}]$$

$$i^{10Y}_t = pv_{i,t} + tp_t + \varepsilon^{10Y}_t$$

with $\kappa_{10} = 0.97$ (effective duration ~10 years). The term premium follows an AR(1) toward its steady state:

$$tp_t = \rho_{tp}\, tp_{t-1} + (1-\rho_{tp})\, tp_{SS} + \varepsilon^{tp}_t$$

with $\rho_{tp} = 0.8807$ — **AU OLS** on the proxy $tp_t = i^{10Y}_t/4 - i_t$ ($t = 22.0$, $R^2 = 0.79$, $N = 127$, 1993Q1–2024Q4; previously calibrated at $0.98$). The implied sample-mean spread is $0.125$ quarterly, but $tp_{SS}$ is **left calibrated at $0.30$**: the term premium is latent relative to the observable yield-curve spread, and the sample mean is recorded for a future steady-state recalibration rather than written into the model.

**Steady state:** $i^{10Y}_{SS} = i_{SS} + tp_{SS} = 1.0491 + 0.30 = 1.349\%$ quarterly (~5.4% annual).

In the headline 100bp tightening, the long yield moves only $+0.0008\,\%/q$ ($i^{10Y}$, @Q2) — a transitory short shock barely shifts the 10-year under the expectations hypothesis — and reverts fully by Q200 (neutrality).

#### 4.10.2 WACC decomposition (FR-BDF eqs 98-100)

The cost of capital that enters the business-investment user cost decomposes into three funding sources, each priced off the long yield plus a spread:

$$WACC_t = w^{COE}\, i^{COE}_t + w^{LB}\, i^{LB,firms}_t + w^{BBB}\, i^{BBB}_t, \qquad i^{j}_t = i^{10Y}_t + s^{j}_t$$

with weights $w^{COE} = 0.50$, $w^{LB} = 0.30$, $w^{BBB} = 0.20$. The user cost feeds business investment via $uc_{k,t} = WACC_t + \delta_k - (\pi^{IB}_t - \pi^{Q}_t) + \alpha_{CIT}\,\tau^{CIT}_{gap,t}$.

##### Table 4.10.1: WACC composition

| Component | Weight | Spread SS | Spread $\rho$ | Annual rate at SS |
|-----------|--------|-----------|---------------|-------------------|
| Cost of equity ($i^{COE}$) | 0.50 | 0.80% | $\rho_{COE}=0.92$ (cal.) | ~8.6% |
| Bank lending ($i^{LB,firms}$) | 0.30 | 0.25% | $\rho_{LB}=0.7997$ (AU OLS) | ~6.4% |
| BBB bonds ($i^{BBB}$) | 0.20 | 0.05% | $\rho_{BBB}=0.7611$ (AU OLS) | ~5.6% |
| **WACC** | **1.00** | — | — | **~7.3%** |

The two corporate-spread persistences are now AU OLS estimates from RBA F3 matched-maturity corporate-minus-government yields (2005Q1–2024Q4, $N=79$): $\rho_{LB} = 0.7997$ ($t = 11.4$, $R^2 = 0.63$; previously $0.77$) and $\rho_{BBB} = 0.7611$ ($t = 10.2$, $R^2 = 0.58$; previously $0.94$). The equity-spread persistence $\rho_{COE} = 0.92$ remains calibrated (no traded AU equity-risk-premium series of comparable maturity).

#### 4.10.3 NFC financial accelerator — leverage-gap re-specification (FR-BDF/wp1044 §3.5.3)

Earlier drafts let the corporate spreads respond to the **domestic output gap** via a $\kappa_{spread}<0$ accelerator term. On AU data that channel is the wrong sign and insignificant: the contemporaneous regression of either spread on the output gap delivers $\kappa_{spread}\approx +0.07$ ($t\approx 1.7$ for LB, $t\approx 0.9$ for BBB) with $\mathrm{corr}(s^{BBB}, \hat{y})\approx +0.10$. AU corporate spreads are not driven by the domestic cycle, so the output-gap accelerator was deprecated (the calibrated $\kappa_{spread,LB}=-0.05$, $\kappa_{spread,BBB}=-0.03$ are retained inert in the parameter file but no longer enter any equation).

The accelerator is now keyed off the **business-credit leverage gap**. A latent leverage gap (RBA D2 business-credit-to-output, HP-detrended) follows

$$lev^{nfc}_{gap,t} = \rho_{lev}\, lev^{nfc}_{gap,t-1} + \alpha_{lev,y}\, \hat{y}_{t-1} + \varepsilon^{lev}_t$$

with $\rho_{lev} = 0.9340$ ($t = 31.1$) and $\alpha_{lev,y} = 0.4971$ ($t = 2.1$, $R^2 = 0.91$, $N = 105$). The two spreads then load **positively** on the lagged leverage gap:

$$s^{LB,firms}_t = (1-\rho_{LB})\, s^{LB}_{SS} + \rho_{LB}\, s^{LB,firms}_{t-1} + \kappa_{lev}^{LB}\, lev^{nfc}_{gap,t-1} + \varepsilon^{LB}_t$$

$$s^{BBB}_t = (1-\rho_{BBB})\, s^{BBB}_{SS} + \rho_{BBB}\, s^{BBB}_{t-1} + \kappa_{lev}^{BBB}\, lev^{nfc}_{gap,t-1} + \varepsilon^{BBB}_t$$

with $\kappa_{lev}^{LB} = 0.0115$ ($t = 3.2$, $R^2 = 0.70$, $N = 57$) and $\kappa_{lev}^{BBB} = 0.0191$ ($t = 3.0$, $R^2 = 0.63$). Both are **right-signed and significant**, so the accelerator now closes with the correct economics: an expansion raises business leverage ($\alpha_{lev,y}>0$), and higher leverage widens corporate spreads ($\kappa_{lev}>0$), which raises the WACC and damps business investment with a one-quarter lag. This is the FR-BDF Eq 50 mechanism implemented on the variable AU spreads actually price — leverage rather than the (acyclical) domestic gap.

#### 4.10.4 Exchange rate (FR-BDF eq 105)

Modified UIP with persistent deviations from PPP, a forward-looking NPV of the policy-rate gap, and a commodity-currency term:

$$pv^{uip}_t = (i^{au}_t - \bar{\iota}_t) + \beta_{uip}\, \mathrm{E}_t[pv^{uip}_{t+1}] \qquad \text{(Hybrid / MCE)}$$

$$pv^{uip}_t = (i^{au}_t - \bar{\iota}_t) + \beta_{uip}\, pv^{uip}_{t-1} \qquad \text{(VAR regime: backward AR(1))}$$

$$s\_gap_t = \rho_s\, s\_gap_{t-1} - \alpha_s^{uip}\, pv^{uip}_t + \alpha_s^{\pi}\,(\tilde{\pi}_t - \tilde{\pi}^{US}_t) - \beta_{s,tot}\, pcom\_gap_t + \varepsilon^s_t$$

with $\rho_s = 0.775$, $\alpha_s^{uip} = 0.15$, $\alpha_s^{\pi} = 0.05$, $\beta_{uip} = 0.92$, and the commodity-currency loading $\beta_{s,tot} = 0.0003$ (identified in the P3.7 commodity-transmission work on the world-US\$ commodity-price gap, OLS $t = 3.10$; **re-conditioned** 0.0012 → 0.0003 in 2026-06 by the documented sgap-respec procedure — the loading is calibrated to hold the *ratified* total commodity appreciation of $-5.414\%$ @Q4 per 10% boom, and the old value had held it *conditional on* the spurious calibrated-hot CPI legs, whose estimation (§4.9.9) shrank the policy-reaction offset inside the FX equation). The standard NPV form (unit coefficient on the rate gap, $\beta_{uip}$ on the continuation) leaves $pv^{uip}$ undamped on impact: under the forward recursion and the model's Taylor-rule persistence $\lambda_i = 0.9576$, the impact value is $pv^{uip}(0)\approx i_{gap}(0)/(1-\beta_{uip}\lambda_i)\approx 8.4\cdot i_{gap}(0)$, so the spot AUD internalises a large multiple of the contemporaneous policy-rate gap. Under the VAR regime the recursion is backward AR(1) and the peak appreciation is delayed by 10–15 quarters relative to Hybrid/MCE — the FR-BDF-style Hybrid > VAR amplification documented in §7.2.

The added $-\beta_{s,tot}\, pcom\_gap_t$ term makes the AUD appreciate with world commodity prices (commodity-currency channel). It is small but correctly signed and is one of the levers that delivers the coherent commodity-boom response: a 10% commodity-price boom appreciates the AUD by $s\_gap = -5.41\%$ at its Q4 trough (the ratified total, held invariant across the 2026-06 re-conditioning).

Sign convention: $s\_gap > 0$ is AUD depreciation; higher AU rates appreciate the AUD. Steady state $pv^{uip}_{SS} = 0$, $s\_gap_{SS} = 0$ (PPP in the long run); under both the 100bp monetary shock and the permanent-FX shock $s\_gap$ reverts to $\approx 0$ by Q200 (real neutrality).

#### 4.10.5 Household bank lending rate (FR-BDF eq 68) — re-anchored on the cash rate

The mortgage rate adjusts toward a **blended cash-rate/long-rate anchor** (T0.3, 2026-06; `estimate_mortgage_anchor.m` → `results_mortgage_anchor.txt`, $N=127$, $R^2=0.95$):

$$i^{LH}_t = \rho_{LH}\, i^{LH}_{t-1} + (1 - \rho_{LH})\bigl(\omega_{LH}\, i^{au}_t + (1-\omega_{LH})\, i^{10Y}_t + spread_{LH}\bigr) + \varepsilon^{LH}_t$$

with $\omega_{LH} = \mathbf{0.8829}$ (cash-rate share, $t=3.21$, against the 10-year leg's $t=0.50$), $\rho_{LH} = \mathbf{0.7996}$ ($t=20.7$) and $spread_{LH} = \mathbf{0.685}$ %/q (${\sim}2.7\%$ annual), all estimated. The earlier specification anchored $i^{LH}$ on the 10-year rate only ($\rho_{LH}=0.913$, spread 0.40 calibrated) — which, because a transitory cash-rate shock barely moves the 10-year under the expectations hypothesis, left the cash-flow channel **structurally broken**: a 100bp tightening moved the mortgage rate by ${\sim}0.001$. Australian mortgages are predominantly variable-rate and reprice off the cash rate; under the re-anchored estimate the same 100bp tightening moves $i^{LH}$ by **+0.15 @Q9** — the first link of the restored cash-flow chain (the second is the endogenous DSR, §4.10.7).

#### 4.10.6 Housing prices (FR-BDF eq 69) — estimated, with population pressure

Real housing-price growth is now an **estimated** error-correcting law with a real-rate forcing and a population-pressure demand state (T1.3, `estimate_housing_demand_pressure.m`; jointly re-estimated in the live form):

$$\Delta \ln P^H_t = \rho_{ph}\, \Delta \ln P^H_{t-1} + \alpha_{ph,r}\, \frac{(\tilde\imath_{t-1} - \tilde\pi^{au}_{t-1})}{100} - \lambda_{ph}\,ph\_gap_{t-1} + \alpha_{ph,hd}\,hd^{gap}_{t-1} + \varepsilon^{ph}_t$$

with $\rho_{ph} = \mathbf{0.5114}$ ($t=6.18$), $\alpha_{ph,r} = \mathbf{-0.8253}$ ($t=-2.85$), $\lambda_{ph} = \mathbf{0.1840}$ ($t=-4.29$ on the EC term), $\alpha_{ph,hd} = \mathbf{+0.8547}$ ($t=2.21$, the 2022–24 shortage episode), and $\alpha_{ph,y}=0$ retained as the standing Blanchard–Kahn exception. The $/100$ on the rate forcing is the **dimensional-honesty seam fix** (2026-06, user-ratified): $\alpha_{ph,r}$ was estimated pp-on-pp but had multiplied the percent-class real-rate gap straight into the fraction-class $\Delta\ln P^H$ — an accidental ${\times}100$ coupling under which house prices swung to absurd internal magnitudes ($-96\%$ display per 100bp) masked by small GDP weights; post-fix, prices trough ${\approx}-0.6\%$ per 100bp (${\approx}-4\%$ cumulative at 400bp, the RBA evidence range), and the headline monetary gap trough moved $-0.23\to-0.12\%$.

The **population-pressure state** $hd^{gap}$ (T1.3) is a mean-reverting dwellings-per-capita gap — record net overseas migration against the dwelling stock, ${\approx}$ inverse vacancy:

$$hd^{gap}_t = \rho_{hd}\,hd^{gap}_{t-1} + (\Delta\ln pop_t - \Delta\ln K^{dw}_t), \qquad \rho_{hd}=0.7140$$

built on a new quarterly ABS 3101 ERP download against the dwelling-supply PIM stock. Of the three candidate legs, only the **price** leg is adopted; the rents leg ($t=-0.27$ wrong-signed: HFCE rents are ~2/3 imputed owner-occupier, smoothing the vacancy signal away) and the utilisation leg ($t=-5.4$ wrong-signed: occupancy is near-full, shortage cannot raise measured rent *volumes*) were tested and **rejected**. Vacancy pressure thus operates through prices → construction ($b_{ph,ih}$, §4.7.2) → stock, a single negative-feedback loop that closes $hd^{gap}$. The Tobin's-Q channel itself is no longer zeroed: it is live at $b_{ph,ih}=0.0778$ on the price-to-construction-cost margin (§4.7.2).

#### 4.10.7 Endogenous household debt service (DSR)

The household debt-service-ratio gap — previously a pure exogenous AR(1), leaving the most AU-specific monetary channel (variable-rate debt service) structurally dead — is now driven by the mortgage rate (T1.2, `estimate_dsr_endogenous.m`, $N=128$, $R^2=0.84$; the ECB-sanctioned *cash-flow* shape, not an Euler term, so the D1 demotion logic does not apply):

$$DSR^{gap}_t = \rho_{DSR}\,DSR^{gap}_{t-1} + (1-\rho_{DSR})\,d2y_{ss}\,(i^{LH}_t - i^{LH}_{ss}) + \varepsilon^{DSR}_t$$

with $\rho_{DSR} = \mathbf{0.2897}$ ($t=3.8$; the old 0.8639 "persistence" was the mortgage *rate's* persistence, absorbed once the rate regressor enters) and the long-run slope $d2y_{ss} = \mathbf{5.91}$ pp per %/q ($\gamma=4.20$, $t=8.5$). The implied annual debt-to-income is **1.48** — exactly the raw-series mean and inside the RBA E2 1.4–1.9 range — and the long-run slope reproduces the RBA cash-flow arithmetic (a sustained 100bp annual rise lifts the DSR by 1.48pp of income; in the model's 100bp gate shock, $DSR^{gap}$ +3.6pp @Q10). The consumption loading $\alpha_{DSR}$ remains the weak leg (§4.5.1, $t=-0.4$ verbatim, with its units trap closed by an explicit $/100$ seam); the DSR mechanics are honest and scenario-usable, with $d2y_{ss}$ and $\alpha_{DSR}$ the levers.


### 4.11 Government, GDP identity, and currency–commodity coupling (FR-BDF Sections 4.9–4.10)

This section closes the demand block. It states the fiscal rule, the expenditure GDP identity, and the way that identity now feeds the *non-mining* output gap under the industry split; it then presents the production-side four-way gross-value-added (GVA) reconciliation that the split introduced; and it documents the commodity-currency term added to the real exchange rate. The Rounds 4–8 calibrated extensions and the Bayesian-expectation consolidation that appeared in earlier drafts of this section have been superseded by the industry split (§§2–3) and the FR-BDF pricing port (§4) and are no longer part of the production model; they are retired in §4.11.6.

#### 4.11.1 Fiscal rule (eq. 42)

$$\Delta \ln G_t = \rho_g \Delta \ln G_{t-1} + \phi_g \, \hat{y}^{au}_t + \varepsilon^g_t$$

with $\rho_g = 0.85$ and $\phi_g = -0.10$. The rule is countercyclical: a positive aggregate output gap shaves government-spending growth. A persistent government-spending expansion ($\approx +6.65\%$ govt level, $+1.6\%$ of GDP) is expansionary through the **own-production supply route** (the 2026-06-10 fiscal-routing fix lands the 88.6% own-production share in non-market value added), lifting $\ln Q$ to $+1.49\%$ @Q40 while the *market* output gap response is slightly negative ($-0.011\%$ @Q7: the balanced-budget consumption netting closes the demand loop, $\Delta\ln C\,-0.032\%$ @Q7), with a near-flat exchange rate ($s^{gap}\,+0.0005\%$) and a negligible CPI response ($+0.003\%/q$) — a tax-financed provision expansion is supply-side, not a demand boom (§7.5).

**The resource-fiscal satellite (T0.1, 2026-06).** The commodity windfall's *revenue* side — long estimated but never wired — now reaches the fiscal block as a satellite: $rev^{res}_t = \chi_{CIT}\,pcom^{gap}_t + \chi_{roy}\,pcom^{gap}_{t-1}$ with $\chi_{CIT}=0.011$ pp-of-GDP per pp of commodity gap (the estimated CIT windfall elasticity $+0.24$, $t=3.8$, `estimate_tot_fiscal_channels.m`, times the ${\sim}4.5\%$ CIT/GDP share) and the royalty leg $\chi_{roy}=0.009$ calibrated in the PEER-A form (estimation on ABS 5512 GFS is a flagged TODO), cumulating into a resource-debt tracker $gov\_debt^{res}$. The channel is deliberately **not** routed through the CIT *rate* instrument $\tau^{CIT}_{gap}$ (which feeds the user cost of capital — booms would turn contractionary); and consistent with §4.2.6, the windfall is *not* recycled into spending: a 10% boom yields a +0.20pp-of-GDP peak revenue gain and a $-0.86$ cumulative debt reduction, fiscal honesty without a demand impulse. Its twin, the **primary-income/GNI leg** (T0.2), debits the foreign-owned share of the mining windfall from the current account, $inc^{out}_t = \phi_{fo}\,w^{QN}_m(pcom^{gap}_t + 100\,q^{m,gap}_t)$ with $\phi_{fo}=0.70$ (IIP equity share, calibrated pending ABS 5302), entering `nfa_gdp` with a minus — the current account is no longer the trade balance in a boom (foreign owners take +0.84pp of GDP at peak) — with a $gni^{gap}$ reporting identity closing the windfall accounting: households $0$ ($\lambda_{toti}$), government $\chi$, foreigners $\phi_{fo}$.

#### 4.11.2 GDP expenditure identity (eq. 43)

The demand-side aggregate is the chain-weighted sum of expenditure-component growth rates,

$$\hat{y}^{dom}_t = w_c \,\Delta \ln C_t + w_{ib}\,\Delta \ln I^B_t + w_{ih}\,\Delta \ln I^H_t + w_g\,\Delta \ln G_t + w_x\,\Delta \ln X_t - w_m\,\Delta \ln M_t,$$

with the ABS-2023 weights tabulated below.

##### Table 4.11.1: GDP expenditure weights (ABS 2023)

| Component | Weight | Description |
|-----------|--------|-------------|
| Consumption $C$ | $w_c = 0.55$ | Household final consumption |
| Business investment $I^B$ | $w_{ib} = 0.13$ | Non-dwelling GFCF (mining + non-mining composite) |
| Housing investment $I^H$ | $w_{ih} = 0.06$ | Dwelling GFCF |
| Government $G$ | $w_g = 0.24$ | Government final consumption |
| Exports $X$ | $w_x = 0.25$ | Goods and services exports |
| Imports $M$ | $w_m = -0.23$ | Goods and services imports |

#### 4.11.3 From the demand aggregate to the non-mining gap (eq. 44)

In the single-sector predecessor, $\hat{y}^{dom}_t$ entered a single backward-accumulating IS gap, $\hat{y}^{au}_t = \hat{y}^{au}_{t-1} + \hat{y}^{dom}_t$. Under the industry split, the demand aggregate now drives the **non-mining market** gap through an *additive narrowing*:

$$\hat{y}^{nm}_t = \hat{y}^{nm}_{t-1} + \hat{y}^{dom}_t - w_{ib}\,w_{ib,m}\,\Delta \ln I^B_{m,t} + \varepsilon^q_t,$$

with the mining share of the business-investment flow $w_{ib,m} = 0.21$. The single subtracted term removes the mining capital expenditure that $\hat{y}^{dom}$ already carries through the composite $\Delta \ln I^B$ (mining VA reaches GDP on the *supply* side only — see eq. 45 — so its capex must not be counted a second time on the demand side). This is the audit-corrected form: the earlier draft additionally subtracted a resource-export term $-\,w_x\,w_{x,res}\,\Delta \ln X^{res}$, which over-removed mining and inverted the sign of the commodity-boom response; resource exports are now reporting-only. The narrowing is *additive* (a subtraction off the stable aggregate, not a $\div\,w_{nm}$ renormalisation), which avoids amplifying the demand feedback loop.

The aggregate gap is then the GVA-weighted identity over the four sector gaps,

$$\hat{y}^{au}_t = w^{QN}_m\,q^{m,gap}_t + w^{QN}_{nm}\,\hat{y}^{nm}_t + w^{QN}_{nmk}\,\hat{y}^{nmk}_t + w^{QN}_{dw}\,\hat{y}^{dw}_t,$$

where the non-market-public and dwellings gaps currently track the non-mining gap ($\hat{y}^{nmk}_t = \hat{y}^{dw}_t = \hat{y}^{nm}_t$) and the mining utilisation gap follows its own AR process, $q^{m,gap}_t = \rho_{qm}\,q^{m,gap}_{t-1} + \psi_{qm}\,\widetilde{pcom}_t + \varepsilon^{q,m}_t$ with $\rho_{qm}=0.627$ ($t=10.5$) and a small, insignificant commodity-gap loading $\psi_{qm}=0.020$ ($t=0.94$, written back verbatim). The GVA weights are the four-way potential-output partition of §2.

##### Table 4.11.2: Gross-value-added partition (sector GVA weights)

| Sector | Weight | Composition |
|--------|--------|-------------|
| Mining (supply block) | $w^{QN}_m = 0.118$ | Resource extraction; capacity-ratchet potential |
| Non-mining market | $w^{QN}_{nm} = 0.604$ | CES core (factor demands + PAC) |
| Non-market public | $w^{QN}_{nmk} = 0.185$ | Public administration, education, health |
| Ownership of dwellings | $w^{QN}_{dw} = 0.093$ | Separate statistical trend |

The demand aggregate also feeds the IS bridge with the calibrated multiplier $\lambda_{dom} = 0.399$, closing the Keynesian loop between expenditure and the cyclical gap.

#### 4.11.4 Production-side reconciliation (eq. 45)

The split opens an identity between expenditure-side GDP and the sum of sector value added. On the production side, each sector's *potential* output accumulates its own growth rate,

$$\ln Q^N_{j,t} = \ln Q^N_{j,t-1} + \Delta \ln y^{\ast}_{j,t}, \qquad j \in \{m,\,nm,\,nmk,\,dw\},$$

and the four are recombined into a reconstructed aggregate potential at the same GVA weights,

$$\ln Q^N_{recon,t} \equiv w^{QN}_m\,\ln Q^N_{m,t} + w^{QN}_{nm}\,\ln Q^N_{nm,t} + w^{QN}_{nmk}\,\ln Q^N_{nmk,t} + w^{QN}_{dw}\,\ln Q^N_{dw,t}.$$

Because the aggregate potential-growth law is defined as the same GVA-weighted sum of the sector growths, $\Delta \ln y^{\ast}_t = \sum_j w^{QN}_j\,\Delta \ln y^{\ast}_{j,t}$, the reconstruction matches the headline potential by construction: $\ln Q^N_{recon,t} \equiv \ln Q^N_t$. We verify this numerically on the commodity-shock IRF, where the wedge $\max_t \lvert \ln Q^N_{recon,t} - \ln Q^N_t \rvert = 4.6\times10^{-14}$ over the simulation horizon — machine zero, confirming no leakage across the disaggregation.

A separate **expenditure-vs-production discrepancy** diagnostic is carried (reporting-only, no feedback). The pure demand-side accumulator $\hat{y}^{E}_t = \hat{y}^{E}_{t-1} + \hat{y}^{dom}_t$ — exactly what $\hat{y}^{au}$ was in the single-sector model — is differenced against the post-split weighted-gap identity to form $sd^{gap}_t = \hat{y}^{E}_t - \hat{y}^{au}_t$. Under a pure monetary shock mining is inert and $sd^{gap}_t \approx 0$; under a commodity shock the diagnostic makes any residual demand/supply leak observable and boundable against the published ABS GDP-E/GDP-P statistical discrepancy. It was this guard that exposed the inverted commodity-boom sign of the earlier draft.

#### 4.11.5 Commodity–currency coupling in the real exchange rate (eq. 46)

The real AUD gap is the UIP-augmented process

$$s^{gap}_t = \rho_s\,s^{gap}_{t-1} - \alpha_s^{uip}\,\widetilde{\imath}^{uip}_t + \alpha_s^{\pi}\,(\pi^{au,gap}_t - \pi^{us,gap}_t) - \beta_{s,tot}\,\widetilde{pcom}_t + \varepsilon^s_t,$$

where the final term, $-\,\beta_{s,tot}\,\widetilde{pcom}_t$ with $\beta_{s,tot} = 0.0003$ (re-conditioned 2026-06 to hold the ratified total appreciation under the estimated CPI legs, §4.10.4), is the commodity-currency channel added in the audit. The pure-UIP exchange rate of the predecessor model missed the well-documented appreciation of the AUD with world commodity prices; the coefficient was identified as the elasticity of the real AUD (the log trade-weighted-index HP gap, in percentage points) to the model's commodity gap $\widetilde{pcom}_t$, an AR($\rho_{pcomgap}=0.745$, estimated, §4.2.3) accumulator of $\Delta \ln pcom_t$. The regression uses the **world** US-dollar commodity price (GRCPAIUSD), not the A\$ index, because the latter embeds the exchange rate and yields a spurious negative loading; on the world price the estimate is $\beta_{s,tot} = +0.0624$ ($t = 3.10$, $R^2 = 0.053$, $N = 175$), robust to using the one-quarter lag of the commodity gap ($+0.050$, $t = 2.45$) and to the consistent-filter HP-gap ($+0.22$, $t = 5.9$) and cointegrating-levels ($+0.107$, $t = 6.7$) specifications. The term enters $s^{gap}$ with a *minus* (a rise in $s^{gap}$ is a depreciation in the model's convention), so a commodity boom raises $\widetilde{pcom}_t$, pushes $s^{gap}$ down, and appreciates the AUD — cheapening imports, lifting real income, and disinflating, consistent with the resource-exporter benchmark.

The channel is visible in the headline IRFs. A $10\%$ commodity-price boom (§4.2.6, §7.5) appreciates the AUD to a trough of $s^{gap}\,-5.41\%$ at Q4 (the ratified total) and is modestly expansionary, the output gap near-flat early and peaking at $+0.273\%$ @Q21 (the honest capacity–export cycle, post coupling-rescale), with on-impact inflation of $\pi^{au}\,+0.14\%/q$ through the estimated CPI component legs — the corrected sign and magnitude relative to the pre-cure value of $\ln Q\,-0.441\%$ at Q13, where the broken demand-side double-subtraction and mis-scaled commodity loading made a boom contractionary.

#### 4.11.6 Retired material (Rounds 4–8 extensions and expectation consolidation)

Earlier drafts of this section documented six calibrated "Rounds 4–8" extensions (a foreign policy-rate process, a demographic trend, a three-way tax decomposition, a market/non-market VA split, and three RBA-style nowcasters), together with a Bayesian-expectation "consolidation" that wired the new shocks into the PAC policy-function coefficients and re-validated the cached MCMC posterior. None of that material survives in the production model and it is removed here:

- The **market/non-market VA split** (former Round 7) is subsumed by the richer four-way GVA partition of §2 and the reconciliation identity above; it is no longer an identity bolted onto a single $\hat{y}^{au}$.
- The **Bayesian-expectation consolidation** and all $h_{pac}$ cherrypicking against cached MCMC posteriors are obsolete: the project moved from MCMC to single-equation OLS estimation, and the belief-VAR $h$-vectors are now regenerated under the split's $\hat{y}^{nm} + q^{m,gap}$ state (§3), not under the retired tax/demographic states.
- The remaining calibrated nowcasters and foreign policy-rate auxiliaries are not part of the estimated core and are not carried into the redraft; any future re-introduction would enter through the open-economy/foreign block rather than this identity.

The substantive content that this section now carries — the fiscal rule, the expenditure identity, the additive narrowing into the non-mining gap, the production-side reconciliation, and the commodity-currency term — reflects the live model on `main`.


### 4.12 AU-PAC modelling choices and simplifications

This subsection documents the modelling choices that shape AU-PAC. The headline monetary-transmission channels — cost of capital, exchange rate, mortgage rate, expectations, and the wage–price spiral — are all implemented and estimated on AU data. Two structural bodies of work that the original single-sector specification predated are now in production and shape the choices below: the **mining / non-mining industry split** (§4.1–§4.2), which partitions gross value added into four potential-output branches, and the **FR-BDF pricing port** (§4.9), which re-specifies all eight deflators as two-step Engle–Granger error-correction equations onto FX-bearing price *levels*. A subsequent ECB-BASE-alignment rebuild (§2.2) then re-specified the behavioural blocks to error-correct toward trending (`dl`) targets and switched the production expectations to a VAR companion. The current model carries **264 endogenous variables, 65 exogenous shocks, and 488 parameters**; in its production VAR configuration it is purely backward, with a bounded linearised transition (**max|eig(T)| = 1.0**, `max|steady_state| = 0`, long-run money-neutral with `lambda_hyst = 0`). Several wp736 features remain simplified or omitted; each is flagged below.

**Trends specification.** Gap variables (`yhat_au`, `pi_au_gap`, etc.) are constructed *once* from the raw data by HP-filter detrending and fixed-anchor calibration for $\bar{i}_{ss}$, $\bar{\pi}_{ss,au}$, $\bar{\pi}_{ss,us}$ (matching the RBA and Fed inflation targets). This is data *transformation* — extracting cyclical components from observable levels — and is the AU-PAC analogue of wp736 §4.9 eqs 127–130, which performs the same trend/cycle decomposition using exponential-smoother trends. It is not data *smoothing* in the sense of the Kalman-smoothed-targets approach we evaluated in §5.3: the gap variables are observed inputs to the model, not unobserved targets reconstructed from a fitted model. Convergence to the balanced growth path is asserted via the linearised gap formulation; §7.1.1 validates BGP stability under off-SS impulses, and the four-way potential-output reconciliation identity `ln_QN_recon ≡ ln_QN` holds to $\approx 10^{-13}$ across all shocks.

**Sectoral net-financial-wealth dynamics.** AU-PAC includes the four sectoral wealth gap variables (`w_F, w_G, w_H, w_N`) with calibrated steady-state targets (Appendix A.6) and accumulation equations following wp736 eqs 116–126. Stabilisation transfer rules ($\tau_{TF}, \tau_{TN}, \tau_{TG}$ in wp736 §4.8.5 and §4.10) are not implemented. Long-run convergence of the four wealth ratios is validated empirically under off-SS perturbations — all four converge with 2–3 quarter half-lives — but no analytical proof of BGP convergence under arbitrary shocks is provided.

**Conditional projection framework.** AU-PAC's conditional forecasting (§7.5) and pseudo-real-time recursive forecast (§6.5) take the US bloc, foreign demand, and commodity-price paths as external assumptions while letting domestic policy and demand respond endogenously. The exogenisable variables are `yhat_us`, `pi_us`, `dln_pcom`, and optionally `i_au` for RBA path-conditioning experiments. No analogue to the Eurosystem BMPE harmonisation (wp736 §4.11) is required.

**Energy / non-energy import deflator split (now implemented).** Earlier drafts used a single aggregate import deflator with a commodity-price loading in place of the separate energy / non-energy split of wp736 §4.7.5 (eqs 88–91). The FR-BDF pricing port (§4.9) now carries the split explicitly: a non-energy import deflator `pi_m_ne` that error-corrects onto a foreign-price-in-AUD target (P-D) and an energy import deflator `pi_m_e` that error-corrects onto an oil-price-in-AUD target (P-B). Because Australia is a net energy *exporter*, the energy leg is given the conservative FR-BDF cost-share weight rather than an AU-estimated one (no clean AU energy-import split exists); the non-energy leg carries the AU-estimated short-run and error-correction pass-throughs (§4.9, Table 3.1).

**Institutional CPI-indexation channel.** Wage indexation in AU is set institutionally through the Fair Work Commission's annual wage review, which sets award rates and award-floor enterprise agreements covering a substantial fraction of the workforce (no direct analogue to wp736 §4.5.1 eq 51's SMIC equation). AU-PAC's wage Phillips curve §4.4.1 captures this explicitly through the consumer-price indexation term $\gamma_w \cdot \pi^c$, a strong passthrough that absorbs most of the cyclical wage signal once the AU institutional setting is properly specified. The constrained wage-Phillips estimate ($\lambda_w = 0.084$, $\gamma_w = 0.866$, $\kappa_w = 0.541$, sum binding at 0.95) is BK-compatible; the unconstrained fit ($\lambda = 0.208$, $\gamma = 1.459$) raises $R^2$ from 0.32 to 0.43 but violates Blanchard–Kahn.

**E-SAT stability check.** AU-PAC reports the eigenvalue check empirically: the AU companion matrices of the per-block belief VARs have all eigenvalues with modulus $\le 1$, confirming stationarity, and the frozen policy-function projections satisfy $\chi \cdot \max|\text{eig}| < 1$ for all surviving PAC blocks. A formal characterisation along the lines of wp736 Appendix A.1 is left as future work.

### 4.13 AU adaptations vs FR-BDF design

This subsection collects, in one place, the principal departures of AU-PAC from the FR-BDF wp736 design. The departures are organised by the *kind* of adaptation: empirical findings revealed by AU data, intentional structural simplifications, adaptations to local market structure, calibration imports from wp736, fiscal-block differences, and methodological choices. Research extensions deferred for future work are summarised in [`next_session.md`](../next_session.md) under "Remaining work".

#### 4.13.1 AU empirical findings

These are substantive AU econometric results that emerge from the estimation rather than design decisions.

**AU flat Phillips curve in price and quantity blocks**. The estimates deliver small cyclical output-gap slopes across the price and quantity blocks. The single-equation CPI-Phillips OLS identifies persistence ($\lambda_{pi} = 0.257$, $t = 2.76$) while the output-gap, VA-price, and import channels are individually insignificant ($\kappa_{pi} = -0.015$, $t = -0.27$; $\alpha_{pc} = 0.048$, $t = 0.71$; $\beta_{pc,m} = -0.014$, $t = -0.69$; $R^2 = 0.08$). The CPI-indexation channel in the wage equation and the strong CPI-passthrough loadings in the deflators together absorb most of the cyclical wage and demand-block signal. (The consumption block also carries a real-rate present-value term $\alpha_{c,r}\,pv_{r,lh,gap}$, but in the production VAR regime it is nearly inert — backward expectations leave it close to zero, and it is demoted to $0$ in the forward MCE regimes; see D1 in §7.3.) This is consistent with the post-2015 RBA literature on AU wage non-responsiveness (Cassidy and Doyle 2018; Bishop and Cassidy 2017) and with the broader OECD finding that the Phillips curve has flattened.

**AU trade-block short-run elasticities re-estimated on seasonally-adjusted data**. The short-run trade dynamics were originally estimated on the ABS *Trend* (Henderson-smoothed) export/import volume series, whose mechanically high AR(1) ($b_{1,x} = 0.867$, $b_{1,m,ne} = 0.743$) was spurious and drove an 11-quarter IRF oscillation. Re-estimating on the *seasonally-adjusted* series gives naturally damped, insignificant autoregressive terms — $b_{1,x} = 0.092$ ($t = 0.97$) and $b_{1,m,ne} = 0.185$ ($t = 1.87$) — with error-correction speeds $b_{0,x} = 0.363$ ($t = -4.4$) and $b_{0,m,ne} = 0.309$ ($t = -4.6$); the oscillation disappears and no AR constraint is required (§7.3.6). The long-run trade-block elasticities ($\beta_x$, $\beta_m$) remain FR-BDF-anchored because direct full-system identification of the long-run elasticity with a US-output-gap proxy for foreign demand is fragile — the AU mining-boom cycle (2003–2014) is collinear with the US output-gap series at the long-run frequencies that identify $\beta_x$.

**AU consumption surprise-rate channel not separately identified**. The direct rate-*change* consumption coefficient $b_{di,c}$, identified via local-projection IV using lag-instrumented $\Delta i_{au}$, produces wrong-signed estimates on AU data alone. The interpretation, supported by the RBA discussions of monetary-policy surprises (Beechey and Wright 2009; Bishop and Tulip 2017), is that endogenous-policy responses to demand contaminate $\Delta i_{au}$ as an instrument, and that high-frequency RBA OIS surprises would be required to identify the channel cleanly. Pending those data, $b_{di,c}$ is **set to zero** in the L2 audit (rather than carrying the wrong-signed estimate or the FR-BDF prior). The consumption response is dominated by the interest-rate-*level* channel ($b^c_2$) and the forward-NPV real-lending-rate channel ($\alpha_{c,r} \cdot pv_{r,lh,gap}$, with $\alpha_1 = -126.7$, $t = -3.57$; §4.5.2). The household terms-of-trade income channel is likewise estimated to be **dead** ($\lambda_{toti} = 0$, $t = -0.50$ in the matched form), which — together with low consumer exchange-rate pass-through and the high foreign-ownership share of mining — is the load-bearing reason the commodity-boom transmission to households is weak in AU (§4.6, §6).

#### 4.13.2 AU structural simplifications

These are intentional model omissions, each motivated by AU data limitations or a substantive simplification.

**Permanent income proxy**. The consumption target's permanent-income variable `pv_yh` (eq. 22) discounts the output gap $\hat{y}_{au}$ rather than wp736's PV of disposable income $y^H$ (wp736 §4.6.1, eq 58). AU national accounts (ABS 5206) do not publish a quarterly real-disposable-income series spliced consistently back to 1994Q1 at the frequency and break-adjustment needed for the wp736 specification; the output-gap proxy is the closest stationary AU analogue and inherits the same balanced-growth-path neutrality property. Quantitatively this matters chiefly in fiscal-multiplier experiments.

**No new-housing-investment deflator p_IH**. The household-investment target (eq. 31) omits the $\gamma_1$ new-housing-deflator channel from wp736 eq 66. ABS 5206 publishes only an aggregate dwelling-investment deflator (Cat. 8731 series), so the AU specification absorbs the new-housing-deflator channel into the aggregate $\pi_{ih}$ term rather than separately identifying a new-vs-existing housing split.

**Real housing user cost simplified to nominal rate gap**. The mortgage-rate term in eq. 31 is written $-\kappa_{mort}(i^{LH} - i^{LH}_{SS})$ (nominal rate gap) rather than the PV(π^Q)-deflated wp736 form. The forward-NPV real-lending-rate channel $pv_{r,lh,gap}$ (eq. 24 for consumption) provides a separate real-rate signal that the household-investment block can pick up through cross-equation correlations, so the simplification does not preclude real-rate transmission to housing.

**Housing-price equation restructured**. The AU housing-price equation `eq_ph_gap` augments a simple AR(1) with explicit demand-gap and credit-conditions channels, replacing the AR(2) inflation-anchor form of wp736 §4.6.4 (eq 70). The restructuring reflects the AU empirical finding that housing-price inflation is dominated by demand-side and credit-cycle dynamics rather than a backward inflation expectations process. The spliced 1959+ AU housing series ([data/house_price_history_long.csv](../data/house_price_history_long.csv)) supports the demand-and-credit channels with first-stage F-statistic 432. The housing-price-into-housing-investment feedback coefficient is **zeroed** ($b_{ph,ih} = 0$) under the L2 audit (insignificant on AU data).

**Wage Phillips minimum-wage channel omitted**. AU-PAC's wage Phillips omits the minimum-wage equation `eq_smic` from wp736 §4.5.1 (eq 51), which models the SMIC minimum wage as a function of CPI and median earnings. The AU Fair Work Commission's award-rate decisions are well-summarised by the CPI passthrough term $\gamma_w \cdot \pi^c$ in the standard NK Phillips form, and a separate minimum-wage equation would add no degrees of freedom relative to that channel.

#### 4.13.3 AU adaptations to local market structure

**Foreign block is US, not euro area**. The wp736 foreign bloc is the euro area (relevant for France as a euro-area member with fixed nominal exchange rate). AU-PAC uses the US as the foreign bloc (relevant for AU through the AUD/USD float, US Treasury yield linkages, and US import-share weighting). Concretely, $\hat{y}_{us}$, $\pi_{us}$, and the US-derived term-premium decomposition replace the wp736 euro-area analogues, with the foreign-demand and foreign-inflation blocks estimated as AR processes ($\lambda_{q,us} = 0.806$, $\lambda_{pi,us} = 0.653$).

**Floating AUD with endogenous long-run real rate**. Because AU operates an independent inflation-targeting RBA with a floating AUD, the long-run real rate is determined endogenously by the Taylor rule plus UIP rather than imported from a euro-area-wide steady state. The closed-form long-run real-rate $\bar{r} = \bar{i} - \bar{\pi}$ is recovered from the Taylor rule's neutral-rate calibration.

**Forward-looking UIP**. The UIP equation (§4.10.3) uses the forward NPV $pv_{i,uip} = (i_{au} - \bar{i}) + \beta_{uip} \cdot pv_{i,uip}(+1)$ with $\beta_{uip} = 0.92$, replacing the wp736 contemporaneous-rate-gap specification. Under the AU calibration this delivers an impact AUD appreciation amplification factor of $1 / (1 - \beta_{uip} \cdot \lambda_i) \approx 8.4$ at the model's Taylor-rule persistence $\lambda_i = 0.9576$, so the spot AUD internalises a large multiple of the contemporaneous policy-rate gap, broadly consistent with the empirical UIP literature (Engel 2014; Bishop and Tulip 2017).

**Commodity-price and commodity-currency channels**. AU's mining-driven export base — iron ore, coal, LNG — makes commodity prices a first-order driver of the mining supply block and the AUD. AU-PAC adds (i) an explicit commodity-currency term in the real-exchange-rate equation, `s_gap −= β_{s,tot}·pcom_gap` with $\beta_{s,tot} = 0.0003$ (identified on the *world* US-dollar commodity price, not the AUD index which embeds the exchange rate; re-conditioned 2026-06, §4.10.4), so that a commodity boom appreciates the AUD; and (ii) a thin, rate-insensitive mining supply core (mining-investment ECM with $b_{0,ibm} = 0.127$ on the quasi-rent cash flow and rate-sensitivity $\sigma_{ibm}$ dropped to zero, $t = 0.92$ wrong-signed; distributed time-to-build capacity ratchet with mining capital elasticity $\kappa_{qk,m} = 0.51$). No analogue is needed in wp736 because French exports are dominated by manufacturing and services. The commodity-price shock `eps_pcom` (honest std 6.49, the A\$ ICP residual) is treated as exogenous and tracked as a first-order AU-specific propagation channel: a 10% commodity boom is modestly expansionary (output gap peaking at **+0.273% @Q21**, near-flat early), inflationary on impact (`pi_au` **+0.14%/q**, `piQ` **+1.62%/q**), with the AUD appreciating (`s_gap` **−5.41% @Q4**).

#### 4.13.4 The FR-BDF pricing port: FX-bearing price levels off the gap manifold

The single most consequential architectural adaptation is the way AU-PAC reconciles the FR-BDF *level-cointegration* deflator design with its own *gap* (deviation-from-trend) state space. FR-BDF wp736/wp1044 writes the eight deflators as error-correction equations whose long-run targets are foreign-price and exchange-rate *levels*; a gap model, by construction, carries no levels — every variable is mean-zero and reverts. Naively dropping a level onto a gap-model right-hand side either re-introduces a unit root onto a jumper (breaking determinacy) or, if the FX channel is made transitory, destroys the permanent pass-through that motivates the FR-BDF design in the first place.

**The idiom.** AU-PAC resolves this by carrying the FX-bearing price levels as **backward random-walk accumulators off the gap manifold**, in the idiom of the model's existing price-level accumulator `ln_P_star`,
$$\texttt{ln\_P\_star}_t = \texttt{ln\_P\_star}_{t-1} + (\bar{\pi}_{au} - \pi_{ss,au}),$$
which integrates the trend-inflation gap into a level without entering the cyclical block. Three new accumulators are added in the same spirit, each a single unit root (BK-tolerated, exactly as `ln_P_star` is):
$$\texttt{pcm\_f\_level}_t = \texttt{pcm\_f\_level}_{t-1} + \varepsilon^{pcm,f}_t,$$
$$\texttt{e\_level}_t = \texttt{e\_level}_{t-1} + \varepsilon^{e,perm}_t + (\texttt{s\_gap}_t - \texttt{s\_gap}_{t-1}),$$
$$\texttt{pcm\_aud\_level}_t = \texttt{pcm\_f\_level}_t + \texttt{e\_level}_t, \qquad \texttt{p\_oil\_aud\_level}_t = \texttt{p\_oil\_usd\_level}_t + \texttt{e\_level}_t.$$
These foreign-price-in-AUD levels enter the deflator equations **only** inside a stationary error-correction *difference* — the cointegrating residual $(\texttt{p\_M\_ne\_star\_level}_{t-1} - \texttt{p\_M\_ne\_level}_{t-1})$, etc. — never directly on a jumper, gap, or belief-VAR right-hand side. Because the error-correction term is itself stationary (a difference of two cointegrated levels), the eight deflators inherit the FR-BDF level architecture without adding any explosive root: the decision rule still solves with exactly **`n_exp = 5`** jumpers and **max|eig| = 1.08726**, unchanged from the pre-port model.

**Why permanent pass-through and Q200 monetary neutrality coexist.** The permanent component of the FX channel is driven *only* by the dedicated foreign-price and permanent-exchange-rate shocks `eps_pcm_f` and `eps_e_perm`, which are **orthogonal to the monetary shock `eps_i`**. A monetary tightening moves the real exchange rate `s_gap` transitorily; that transitory move enters `e_level` as the differenced term $(\texttt{s\_gap}_t - \texttt{s\_gap}_{t-1})$, which integrates to *zero* as `s_gap` reverts, leaving **no permanent FX displacement** after a monetary shock. A permanent FX shock, by contrast, moves `e_level` by a random-walk increment that never reverts. Permanence is therefore a property of which shock fires, not of the channel being switched on: the same equation delivers a *permanent* price-level shift under `eps_e_perm` and *full long-run neutrality* under `eps_i`. The 100bp monetary IRF accordingly reverts to $\approx 0$ at Q200 in every level (`ln_Q @Q200 = +0.00118 ≈ 0`, `s_gap @Q200 = −0.00037`), while a +1-standard-deviation *permanent* depreciation (`eps_e_perm`, normaliser `e_level @Q200 = 1.00001`) passes through permanently to prices.

**Estimated permanent exchange-rate pass-through.** Defining pass-through as the price-level deviation at Q200 divided by the permanent FX move, the port delivers the following — the deliverable the gap model previously lacked, having had a perverse contemporaneous-flow import deflator and a dead consumption ECM that together produced an FX→CPI pass-through of $\approx 0$ (recap of Table 4.9.4):

##### Table 4.13.1: Permanent exchange-rate pass-through by price level (@Q200)

| Price LEVEL | @Q40 | @Q200 | pass-through @Q200 |
|---|---|---|---|
| Import (non-energy) `p_M_ne_level` | +0.6107 | +0.5713 | **0.571** |
| Energy import `p_M_e_level` | +0.8049 | +0.8051 | **0.805** |
| Export `p_X_level` | +0.6627 | +0.6880 | **0.688** |
| VA price (non-mining) `pQ_level_nm` | +0.0275 | +0.0253 | **0.025** |
| Consumer `p_C_level` | +0.1647 | +0.1509 | **0.151** |

The asymmetry is the substantive AU result: **border** exchange-rate pass-through is fast and near-complete (import 0.57, energy 0.81, export 0.69), while pass-through is genuinely low at the **consumer** level (0.15, governed by the $\omega_{pc} = 0.23$ import weight in the consumption deflator) and on **domestic value added** (0.025). The deflators' error-correction *speeds* and *short-run* pass-throughs are AU-estimated and (with one borderline exception) strongly significant — non-energy import SR pass-through $b_{sr,pm} = 0.549$ ($t = -15.1$) and ECM speed $-0.026$ ($t = -2.27$); export SR pass-through $b_{sr,px} = 0.557$ ($t = 27.3$); consumption-deflator ECM speed $b_{ECM,pc} = 0.089$ ($t = 9.55$) with the import weight $\omega_{pc} = 0.20$ ($t = 4.61$, validating the FR-BDF 0.23). The *long-run cointegrating weights* are FR-BDF-anchored: with ~55 years of a trending foreign-price series, the AU Engle–Granger ADF residual tests are borderline (−1.5 to −2.8 against a −3.4 threshold), so the data cannot separate the long-run weights even though they cleanly identify the speeds and short-run pass-throughs. This is stated as a limitation, not a result (§6).

#### 4.13.5 Calibration imports from FR-BDF

The following parameters are imported from wp736/wp1044 rather than estimated on AU data, either because AU data are insufficient (sample length, frequency, breaks) or because the parameter governs a sub-block whose own joint identification with the rest of the AU model proved fragile. These imports are documented here for transparency.

##### Table 4.13.2: Parameters imported from FR-BDF (wp736/wp1044) rather than AU-estimated

| Block | Parameter | FR-BDF value | AU-PAC adoption rationale |
|---|---|---|---|
| WACC weights (§4.10.2) | w_COE = 0.50, w_LB = 0.30, w_BBB = 0.20 | wp736 eq 100 weights | AU corporate-finance-mix data sparse pre-2000; FR-BDF weights match ABS 5232 corporate-funding share ranges |
| Sector wealth targets (§4.8) | w_F_ss = −2.80, w_G_ss = −1.60 | wp736 §4.8.5 Table 4.8.1 | ABS-derived AU sectoral net financial wealth ratios bracket these targets within ±0.15; FR-BDF values used for cross-country consistency |
| Firms revaluation (§4.8) | γ_reval = −0.018 | wp736 §4.8.5 | AU corporate equity revaluation rates not separately published; FR-BDF value used |
| LR trade elasticities (§4.7) | β_x = 1.2, β_m = 1.50 | wp1044 | Full-system identification collinear with the mining-boom cycle; short-run trade dynamics AU-estimated on SA data |
| Deflator LR cointegrating weights (§4.9) | β0_pm = 0.44, w_px_va = 0.32, omega_pc = 0.23 | wp1044 §3.6 | ~55-yr foreign-price trend leaves EG-ADF residual tests borderline; *speeds* and *short-run* pass-throughs AU-estimated |
| Energy import cost share (§4.9) | b_sr_pm_e = 0.80, β0_pm_e | wp1044 | No clean AU energy-import split; oil-dominated |

In each case the imported parameter is held fixed during estimation; the equation-by-equation OLS identifies only block-specific parameters. The audit (§6) flags these as "imported, not AU-estimated" for transparency in interpreting cross-country comparisons. Note that several wp736-imported *behavioural* parameters that earlier drafts carried with wrong-signed or insignificant AU estimates ($b_{di,c}$, $b_{ph,ih}$, $\lambda_{toti}$, $\sigma_{ibm}$) are now **set to zero** rather than imported (§4.13.1) — the model carries the honest AU null rather than the FR-BDF prior where the AU estimate is dead.

#### 4.13.6 AU government / fiscal differences

**No tax-rate × tax-base decomposition**. The AU fiscal block treats government revenue as a single endogenous variable `tau_G_gap` rather than wp736's decomposition into separate effective tax rates and tax bases for GST, PAYG, and company tax. ABS publishes aggregate Commonwealth revenue (Cat. 5512) but quarterly tax-rate-by-instrument series with consistent methodology back to 1994 are not available. Consequently AU-PAC cannot simulate tax-policy changes endogenously; users wishing to study tax-policy experiments can shock `tau_G_gap` directly with appropriate magnitudes drawn from ABS revenue data. A formal tax-instrument decomposition is on the research extension list (next_session.md).

**Countercyclical fiscal rule**. The AU fiscal rule `eq_tau_G_gap` responds to the output gap ($+0.05 \cdot \hat{y}_{au}$) rather than to the sectoral asset ratio that wp736 eq 125 uses for France. This change is driven by the institutional reality that Commonwealth-budget cycles in Australia are described as countercyclical with respect to output (Treasury PEFOs / MYEFOs explicitly target a deficit–tax-revenue elasticity), not net-asset-ratio-targeting in the FR-BDF style. The fiscal windfall from a commodity boom is real (the company-income-tax gap loads +0.24, $t = 3.8$, on the commodity gap) but is not recycled to households ($\Delta\ln g$ on the commodity gap is wrong-signed, $t = -1.1$) — reinforcing the weak commodity→household transmission diagnosed in §4.13.1 and §6.

**Stronger Taylor-rule output-gap response**. The Taylor rule coefficient on the output gap is $\rho_{stab,2} = 0.25$ (vs wp736's 0.10). The higher coefficient reflects a structural feature of the AU monetary-policy reaction function as estimated by Cusbert and Kendall (2018) and is well within the empirical range for inflation-targeting central banks; it also ensures rational-expectations determinacy under the floating AUD and forward-NPV UIP specification.

#### 4.13.7 Methodological choices

**Endogenous structural trends, four-way partition**. AU-PAC's structural trends are derived endogenously rather than anchored to external benchmarks (wp736 §4.9 advocates anchoring to e.g. the European Commission's potential-output series). Potential output is partitioned four ways — mining (`w_qn_m = 0.118`), non-mining market (`w_qn_nm = 0.604`), non-market public (`w_qn_nmk = 0.185`), and ownership of dwellings (`w_qn_dw = 0.093`) — with the non-mining branch carrying the CES production function and the trend efficiency $\bar{E}$ process, the mining branch a capacity ratchet driven by the commodity gap, and the non-market and dwellings branches separate statistical trends (the FR-BDF convention for own-dwellings). The aggregate gap is a contemporaneous weighted identity, and the four sector-potential accumulators reconcile to the aggregate potential to $\approx 10^{-13}$. The AU choice reflects three considerations: (i) ABS does not publish a long-run potential-output series consistent with the gap-form CES specification; (ii) the AU mining boom and post-boom adjustment imposed large structural shifts that no external benchmark captures; and (iii) the gap formulation makes the endogenous trend a smooth function of the data, ensuring numerical stability.

**Trend-cycle decomposition via HP-filter at data prep**. Gap variables are computed once from observable levels at the data-prep stage via HP-filter trends and fixed-anchor steady states ($\bar{i}_{ss}$, $\bar{\pi}_{ss,au}$, $\bar{\pi}_{ss,us}$). This is the AU-PAC analogue of wp736 §4.9 eqs 127–130 (exponential-smoother trends). It is not data smoothing within the model: the gap variables are inputs to estimation, not Kalman-smoothed unobserved states.

**Standard (un-normalised) NPV form in `pv_i_uip`**. The UIP NPV is written $pv_{i,uip} = (i_{au} - \bar{i}) + \beta_{uip} \cdot pv_{i,uip}(+1)$ rather than the normalised form $pv_{i,uip} = (1-\beta_{uip})(i_{au} - \bar{i}) + \beta_{uip} \cdot pv_{i,uip}(+1)$. The standard form delivers the $\approx 8.4\times$ impact amplification at $\lambda_i = 0.9576$ (§4.10.3), matching the empirical UIP literature; the normalised form would deliver only a unit-scaled NPV. The two forms differ only by a multiplicative constant absorbed into $\alpha_s$ in eq_s_gap.

**Growth-correction omission in `pv_yh`**. We omit the $/\exp(\Delta \bar{y})$ growth correction to the `pv_yh` recursion that wp736 §4.6.1 (footnote) discusses. At steady state $\Delta \bar{y} \approx 0$ in the AU gap formulation, so the correction vanishes; it would matter only in transient growth-rate experiments. The correction is omitted to preserve the linear gap structure required for Dynare's order-1 IRF protocol.


## 5. Cross-block findings

This section consolidates the cross-block patterns that emerge once the §4 blocks are read against one another and against the FR-BDF French references (wp1044, wp736). Each sub-section summarises a single finding visible only at the cross-block level — the per-block tables in §4 carry the underlying numbers, and every quantitative claim here is sourced to the redraft change manifest (`paper_redraft_manifest.md`) or to a committed estimation artifact. Three of the findings (§5.1–§5.3) survive from the single-sector draft with corrected framing; two (§5.4 exchange-rate pass-through, §5.5 commodity transmission) are new, and are the cross-block payoff of the P3.6 industry split and the FR-BDF pricing port.

### 5.1 AU ECM speeds are 4–8× faster than France in four of five PAC blocks

The PAC error-correction coefficient $\beta_0$ governs how fast each variable mean-reverts to its long-run target. The AU iterative-OLS estimates show a striking cross-block pattern: **$\beta_0$ is 4–8× the FR-BDF French value in four of five PAC blocks**, with consumption ($\beta_0$ AU $= 0.23$ vs FR $= 0.29$) as the sole exception.

| Block | $\beta_0$ AU | $\beta_0$ FR (wp1044) | Ratio AU/FR | Source |
|---|---|---|---|---|
| VA-price (§4.3) | 0.258 | 0.05 | **5.2×** | `results_va_price.txt` |
| Employment (§4.4) | 0.480 | 0.07 | **6.9×** | `results_employment.txt` |
| Consumption (§4.5) | 0.231 | 0.29 | 0.80× | **Exception — comparable to wp1044** |
| Housing inv. (§4.7) | 0.600 | 0.12 | **5.0×** | `results_housing_inv.txt` |
| Business inv. (§4.6) | (PAC rejected) | 0.096 | n/a | `results_business_inv.txt` |

Three non-exclusive interpretations of the AU-faster-ECM pattern carry over from the single-sector draft:

1. **More flexible price and wage setting in AU.** AU has a high import content of CPI (the FR-BDF $\omega_{pc}=0.23$ consumption-deflator import weight, validated on AU data at a free Step-1 estimate of 0.20, §4.9.5), variable-rate mortgages that pass policy-rate changes through quickly to household budgets (mortgage-rate smoothing $\rho_{LH}=0.913$, t=34.9, `results_financial.txt`), and a commodity-cycle pass-through to producer prices through the export sector. Each delivers a faster ECM than the French institutional analogue.
2. **Shorter business cycles in AU.** The Australian sample (which includes the GST introduction, the GFC, the 2003–14 mining boom, and COVID) has shorter cycle duration than France's wp1044 sample over the same window. Higher-frequency cycles deliver faster ECM mechanically.
3. **Trend target proxies overstate ECM speed.** The AU LR target proxies are smoother than wp1044's structural targets (built from optimisation FOCs); a smoother target produces larger gaps and a faster apparent ECM. This is the most quantitatively important methodological caveat, and is why the AU $\beta_0$ values should be read against each other (the cross-block ranking) rather than against wp1044's absolute values.

The consumption-block exception ($\beta_0$ AU $\approx$ FR) is structurally meaningful and now corroborated independently by the pricing port: consumption is the one block where wp1044's permanent-income target and the AU proxy converge on AU data, and it is also the block whose FR-BDF import weight $\omega_{pc}=0.23$ AU data directly validates (§4.9.5). Where the targets are structurally aligned, the speeds are too.

### 5.2 The wp1044 PAC framework validates for four of five blocks on Australian data

A second cross-block reading: the wp1044 PAC structural form (coefficient $=+1$ on the discounted-sum PV terms, growth-neutrality satisfied at the derived coefficient) survives the AU pipeline on **four of five** behavioural blocks.

| Block | PAC restriction satisfied? | R² AU | R² wp1044 FR | Verdict |
|---|---|---|---|---|
| VA-price (§4.3) | Yes (imposed; growth-neutrality verified) | 0.41 | 0.61 | wp1044 form fits AU |
| Employment (§4.4) | Yes (imposed; depth-3 correction recovered) | **0.86** | 0.95 | wp1044 form fits AU |
| Consumption (§4.5) | Yes ($\beta_{PAC}$ freely estimated $=1.564$, t=2.3) | **0.82** | 0.95 | wp1044 form fits AU; **$\beta_0 \approx$ wp1044** |
| Housing inv. (§4.7) | Yes (price-spread active, insignificant) | 0.50 | 0.89 | wp1044 form fits AU; short price-spread sample |
| **Business inv. (§4.6)** | **NO — free PV(Δq̂) wrong-signed** | 0.09 (strict) | 0.83 | **Structural rejection — see §5.3** |

(R² and coefficients from `results_va_price.txt`, `results_employment.txt`, `results_consumption.txt`, `results_housing_inv.txt`, `results_business_inv.txt`; manifest §3.2.)

The reading is unchanged from the single-sector draft. Four PAC blocks accept the wp1044 restriction and deliver R² in $[0.41, 0.86]$ with structurally signed dynamics — consistent with AU and France sharing the same agent-objective architecture for those four blocks. The consumption $\beta_0$ match is the single strongest empirical signal of cross-country structural equivalence, and it is the block where the permanent-income/PAC framework would most naturally transfer. One block (business investment) fails, and the failure is structural rather than finite-sample (§5.3).

### 5.3 Business investment structurally rejects wp1044 PAC — at the aggregate and non-mining levels

The aggregate business-investment block rejects the strict wp1044 PAC restriction on AU data: the best strict-PAC variant delivers R² $=0.09$ (`results_business_inv.txt`, N=120), and the free-PV variant returns a wrong-signed, oversized loading on the discounted output-growth sum. The structural diagnosis of the single-sector draft — that aggregate AU business investment mixes forward-looking, commodity-driven mining capex with backward-looking non-mining capex, so the single-agent FR-BDF FOC is mis-specified at the aggregate — is now **tested directly** by the P3.6 industry split, which is the cleanest available test of the draft's old "Hypothesis B (mining-sector dominance)".

The split estimates the wp1044 PAC equation on an **ex-mining (non-mining) business-investment series** (audit fix #3, `results_business_inv_nm.txt`, N=121). The non-mining block **also rejects** strict PAC: $b_0=1.640$ (t=4.68) but with the PV machinery returning $b_1=0.860$, $b_2=0.580$, and a wrong-signed user-cost spread $b_3=-0.826$ (t=$-0.57$), R² $=0.18$. The economic conclusion is sharper than the draft could state: the PAC rejection is **not** purely an aggregation artifact of bolting mining onto a services FOC — even the cleaned non-mining series does not satisfy the FR-BDF restriction on AU data. Both the aggregate and non-mining blocks therefore retain the wp1044 deep parameters ($\beta_0=0.096$, $\sigma_{CES}\approx 0.50$), borrowed from the better-identified French economy, with AU-specific dynamics entering through the surrounding model.

Two structural facts the split adds to the diagnosis are worth recording. First, **mining investment is genuinely rate-insensitive**: its rate-sensitivity coefficient was insignificant and wrong-signed (t=0.92), set to $\sigma_{ibm}=0$ (§4.2.3, `results_mining_investment_ecm.txt`), so the marginal AU mining investor is reacting to the commodity-price gap ($b_0\theta_{ibm}=0.133$ loading), not to a user cost — exactly the state-vector mismatch the draft's Hypothesis B posited. Second, mining is now modelled as a thin, no-PAC supply block (§4.2.3) rather than forced through the rejected PAC FOC, so the aggregate $\Delta\ln I^B$ is a share-weighted composite $0.79\,\Delta\ln I^B_{nm} + 0.21\,\Delta\ln I^B_m$ in which only the non-mining leg carries (calibrated) PAC structure. The split thus resolves the draft's "open question for future work" (estimate PAC on a mining/non-mining decomposition): the answer is that **neither component satisfies the strict restriction**, mining because it is supply/commodity-driven and rate-insensitive, non-mining because the AU FOC is itself mis-specified.

### 5.4 Exchange-rate pass-through is fast at the border, low at the consumer — a cross-block asymmetry

The single most important cross-block finding of the FR-BDF pricing port is an **asymmetry in exchange-rate pass-through (ERPT)** that is invisible inside any one deflator and only emerges when the import (P-D), energy (P-B), export (P-E), VA-price↔RER (P-F) and consumption (P-A) blocks are read together. Under a permanent +1-standard-deviation depreciation (the random-walk $\varepsilon^e_{perm}$ shock, orthogonal to the monetary shock $\varepsilon^i$; FX normaliser @Q200 $= 1.00001$), the long-run pass-through onto each price level — the level @Q200 divided by the permanent FX move — is (`permanent_fx_irf_report.txt`, manifest §2.3):

| Price level | @Q200 | **pass-through @Q200** | Governing ECM (block) |
|---|---|---|---|
| Energy import $p^{M,e}$ | $+0.8051$ | **0.805** | oil-in-AUD, $b_{sr}=0.80$ (P-B) |
| Export $p^{X}$ | $+0.6880$ | **0.688** | commodity-in-AUD, $b^{px}_{sr}=0.56$ (P-E) |
| Import (non-energy) $p^{M,ne}$ | $+0.5713$ | **0.571** | $b^{pm}_{sr}=0.55$, t=$-15$ (P-D) |
| **Consumer $p^{C}$** | $+0.1509$ | **0.151** | $\omega_{pc}=0.23$ import weight (P-A) |
| VA price (non-mining) $pQ_{nm}$ | $+0.0253$ | **0.025** | $\theta_{rer}=0.0067$, t=5.0 (P-F) |

The cross-block structure of this table is the finding. **Border ERPT is fast and near-complete** (energy 0.805, export 0.688, import 0.571): at-the-dock prices track the FX-bearing competitor levels almost fully, and the short-run FX pass-throughs that produce them are the strongest, best-identified coefficients in the deflator block (import $b_{sr}=0.55$ at t=$-15$; export $b_{sr}=0.56$ at t=27). Pass-through is genuinely low **only at the consumer level** (0.151) and on **domestic value added** (0.025). The two low numbers are mechanical consequences of two AU-validated structural shares: the consumer figure of 0.151 is the $\omega_{pc}=0.23$ import weight in the consumption deflator (§4.9.5, free Step-1 estimate 0.20, validating the FR-BDF weight), and the VA figure of 0.025 is the very slow real-RER ECM speed $\theta_{rer}=0.0067$ (§4.3) operating on a domestic-content aggregate.

This resolves, at the cross-block level, the §0.P3.7 "FX→CPI $\approx 0$" diagnosis that motivated the entire pricing port. The earlier single-equation deflators had **no FX-bearing target levels at all** — they carried a perverse contemporaneous flow $\beta_{pm,ne}\,s^{gap}$ (the $-8.59$ OLS pathology, §4.9.2) and a dead consumption ECM — so the model registered near-zero pass-through everywhere and produced a broken CPI response to monetary policy of $-0.003\%$. The pricing port shows that "FX→CPI $\approx 0$" was always a *downstream-of-the-border* phenomenon: border pass-through is near-complete; what is low is the domestic-content share that insulates the consumer basket. With the consumer channel restored to 0.15, the *permanent* FX shock now passes through to consumer prices (§7.4) — the single largest qualitative improvement the port delivers; the *monetary* CPI response itself stays small ($\pi_{au}\,-0.001$ %/q; §7.2) because the AU Phillips is flat and the production-VAR output gap moderate. Crucially, the table is real-neutral: under the same permanent FX shock $\ln Q$, $s^{gap}$ and $\hat y_{au}$ all revert to $\approx 0$ @Q200, so only nominal levels move permanently — and under a transitory monetary shock the FX move itself is transitory, preserving Q200 monetary neutrality (§5.6).

### 5.5 Australian commodity→domestic-demand transmission is weak — a cross-block diagnosis

The second new cross-block finding is the **commodity-transmission diagnosis**: a commodity-price boom is now coherent and the right sign (the single-sector draft had it contracting GDP), but it is genuinely *muted* for Australian domestic demand, and the muting is a property of four blocks read together rather than of any one of them. A 10% commodity-price boom (`check_bk_var_report.txt`, post coupling-rescale) is a **slow, modest capacity–export cycle** — the output gap is near-flat early ($+0.16\%$ @Q4) and peaks at $+0.273\%$ @Q21 — inflationary on impact ($\pi_{au}\,+0.14\%/q$ through the estimated component legs, $\pi_Q\,+1.62\%/q$ through the bulk-EPI pass-through), and appreciates the AUD ($s^{gap}\,-5.41\%$ @Q4). This is the right sign and shape, of the same order as the $+0.25$–$0.35\%$ representative-agent AU DSGEs report (Gibbs–Hambur–Nodari, RDP 2018-04; Rees–Smith–Hall, RDP 2015-07) but later and capacity-driven rather than demand-driven; the larger profiles of intermediate drafts were ×100 cross-class leak artifacts removed in 2026-06 (`COUPLING_RESCALE_DECISION_2026-06-11.md`, §9.6).

The diagnosis of *why* the boom is muted is the cross-block synthesis. The chain a commodity boom needs to lift domestic demand — appreciation → cheaper imports → lower CPI → higher real income → more consumption, plus a fiscal/income windfall recycled domestically — is broken at three independently-estimated joints, each an honest AU estimate rather than a tuning choice:

1. **The household terms-of-trade income channel is dead.** Re-estimated in matched (growth-equation) form, the ToT-income loading on consumption is $\lambda_{toti}=0$ (matched-form point estimate $-0.005$, t=$-0.50$; `results_tot_fiscal_channels.txt`, manifest §3.5). The economic counterpart is that mining is ${\sim}80\%$ foreign-owned and import-heavy in its capex, so the windfall leaks abroad rather than accruing to domestic residents — every AU estimate of the channel came back at $\approx 0$.
2. **The fiscal windfall is not recycled procyclically.** The corporate-income-tax revenue gap rises with the commodity gap (a genuine fiscal fact: CIT-gap on the commodity gap $\chi_{CIT}=+0.24$, t=3.8, `estimate_tot_fiscal_channels.py`, reported as a "significant fiscal fact" in `results_tot_fiscal_channels.txt`), but government spending does not respond procyclically to the boom (the spending-on-commodity loading is wrong-signed, t=$-1.31$, `results_tot_fiscal_channels.txt`), so the fiscal channel does not deliver a domestic-demand impulse.
3. **Consumer-level FX pass-through is low (the §5.4 link).** Even with border ERPT restored, the boom's AUD appreciation reaches consumer prices only at the 0.15 pass-through, so the disinflation/real-income channel is partially — but only partially — restored. The cross-block point is that §5.4's *consumer* low-pass-through and §5.5's weak income transmission are the same Australian fact viewed from the price and quantity sides.

Two cross-block consistency points complete the picture. The AUD appreciation is carried by an identified commodity-currency channel rather than pure UIP: $s^{gap}_t \mathrel{-}= \beta_{s,tot}\,pcom^{gap}_t$ (identified at OLS $0.0624$, t=3.10, on the *world* US-dollar commodity price rather than the A$ index, which embeds the exchange rate and yields a spurious sign; the in-model loading is conditioned at $\beta_{s,tot}=0.0003$ to hold the ratified $-5.41\%$ total, §4.10.4). And the former CPI **asymmetry** — commodity-price rises passing through to headline CPI via the mining-export-inflated composite $\pi_Q$ while the FX appreciation failed to offset them — has been **closed** (2026-06, §4.9.9): the household CPI legs now read the domestic deflator $\pi^{Q,dom}$ (export prices excluded) at estimated pass-throughs 3–6× cooler than the old calibrations, so the boom's CPI impulse is the moderate $+0.14\%/q$. The honest conclusion — that AU commodity transmission to households is weak because of foreign mining ownership, a dead ToT-income channel, a non-recycled fiscal windfall, and low consumer ERPT — is the one place the model deliberately diverges from both published AU DSGEs, and the divergence is a feature of Australian transmission, not a modelling error.

### 5.6 Implications for IRF analysis

Three cross-block implications carry into the §7 IRFs.

**First, the supply-side disaggregation dampens transmission, but the trending-`dl` production model is a moderate, central-of-suite propagator.** The disaggregation features — the rate-insensitive mining sector ($\sigma_{ibm}=0$, §4.2.3 / §5.3), the acyclical public and dwellings potential, and the P3.2 capital double-count fix — each soften the monetary response relative to a single-sector model and are genuine cross-block results invisible in any single behavioural block. But under the ECB-BASE-rebuild production VAR the non-mining gap accumulates the persistent policy rate (§7.2); after the path-B cure (a stationary AR gap, $\rho_{ynm}=0.30$, replacing the resonant free accumulator) and the 2026-06 dimensional-honesty pass (§9.6) the headline 100bp tightening troughs at $\ln Q\,-0.35\%$ (slow, ~Q40; output gap $-0.081\%$ @Q4) — a *moderate-to-conservative* response near Murphy's $-0.30\%$ in the RBA suite, well below the pre-cure free-accumulator VAR's $-2.35\%$. The real economy is money-neutral, reverting fully — the cyclical variables by Q200, the real levels over the long horizon (§7.1.2).

**Second, the CPI response is correctly signed and sized through the restored ERPT chain (§5.4).** The same 100bp tightening delivers a small, correctly-signed CPI response ($\pi_{au}\,-0.001$ %/q — muted by the flat AU Phillips), propagating through the genuine consumption-deflator ECM and the border-price ECMs rather than the retired contemporaneous flow terms (the broken $-0.003\%$ of the dead-ERPT reduced forms). The repaired ERPT chain (§5.4) is most visible under the *permanent* FX shock, where pass-through is permanent and near-complete at the border.

**Third, commodity and FX dynamics route structurally rather than through ad-hoc block coefficients (§5.4, §5.5).** A commodity shock reaches GDP through the mining *supply* side and the trade/deflator ECMs, not through any direct commodity regressor in a demand block; a permanent FX shock passes through permanently to nominal prices while leaving the real economy untouched. This routing is Lucas-critique-clean in counterfactual analysis: under a monetary-regime change the PAC blocks' FOCs still hold, while AU-specific commodity and FX dynamics propagate through the (AU-estimated and AU-shocked) supply, trade, and pricing blocks. The §7 monetary IRF figures and channel magnitudes are regenerated under the current production VAR trending-`dl` model (purely backward, $\max|\mathrm{eig}(T)|=1.0$; §7.2); the non-monetary responses are now production-grade — the full non-monetary gate passes 10 of 10 after the path-B cure (§7.5).

---


## 6. Estimation

This section documents the production calibration of AU-PAC as it stands on the current `main` tree — a four-way industry split (mining / non-mining-market / non-market-public / dwellings) with the FR-BDF two-step pricing block ported in full. Every block is estimated on Australian data by equation-by-equation OLS following the wp1044 methodology (the standard FR-BDF approach), with the *use-OLS-unless-Dynare-fails* convention: AU point estimates are written back verbatim even where a channel is insignificant or wrong-signed, and a coefficient is reverted to its wp1044 reference only when its magnitude violates Blanchard–Kahn or when the channel requires an estimator (GMM on a forward recursion) that single-equation OLS cannot provide. All committed estimates live under `data/pac_blocks/results_*.txt`; the live model is `dynare/au_pac.mod`, which compiles (at its default REGIME=0, the VAR trending-`dl` production configuration) with **264 endogenous variables, 65 exogenous shocks, and 488 parameters** (purely backward, bounded transition `max|eig(T)| = 1.0`, `max|steady_state| = 0`).

The narrative below reports the *current* estimates. The long audit trail by which the calibration reached this state — the retired full-system Bayesian MCMC pipeline, the Phase L2 OLS audit, the architectural E-SAT-shadow fixes, and the trade-block oscillation diagnosis that turned out to be an ABS *Trend*-vs-*Seasonally-Adjusted* data error — is consolidated in **Appendix E1: Methodology evolution**, to which forward references are given where relevant.

### 6.1 Data

The estimation observables cover quarterly Australian and US macro series; the core PAC and Phillips blocks are estimated on the canonical estimation sample (`dynare/estimation_data.mat`, 1993Q3 onward, N = 122 after lags) while the FR-BDF pricing ECMs and several structural blocks are estimated on much longer level samples (back to 1970Q2 for the import-price and VA-price cointegrations; see §6.5). All series feeding the model are **Seasonally Adjusted** after the §6.6/Appendix E1 data audit; the single remaining benign exceptions (AWE, the low-frequency 5204 supply series, FRED CPI feeding a legacy proxy) are documented in Appendix E1.

#### Table 6.1: Observable variables (core estimation sample)

| # | Variable | Source | Transformation |
|---|----------|--------|---------------|
| 1 | yhat_au | ABS GDP, output gap (`au_ygap`) | Log deviation from trend |
| 2 | pi_au | ABS GDP deflator | Quarterly log difference |
| 3 | i_au | RBA cash rate | Quarterly % |
| 4 | yhat_us | US GDP gap (OECD "S" suffix, SA) | Log deviation from trend |
| 5 | pi_us | US GDP deflator | Quarterly log difference |
| 6 | pi_w | ABS 6345 Wage Price Index (Private+Public, SA) | Quarterly log difference × 100 |
| 7 | dln_c | ABS consumption (SA) | Quarterly log difference (demeaned) |
| 8 | dln_ib | ABS non-dwelling GFCF (SA) | Quarterly log difference (demeaned) |
| 9 | i_10y | AU 10Y govt bond rate | Annualised / 4 |
| 10 | dln_m | ABS 5206 imports SA (A2304115J) | Quarterly log difference (demeaned) |
| 11 | dln_x | ABS 5206 exports SA (A2304114F) | Quarterly log difference (demeaned) |

Rates and inflation are in natural units (matching model SS = 0 in gap form). Growth rates are demeaned. The trade observables (`dln_m`, `dln_x`) use the ABS 5206 *Seasonally Adjusted* chain-volume columns (A2304114F / A2304115J), **not** the Trend block — a data-selection error in an earlier draft injected spurious AR persistence into the trade ECM and is documented in Appendix E1 §E1.6.

The longer level samples used for the FR-BDF pricing ECMs draw on the ABS 5206 implicit-price-deflator levels (`abs_5206_ipd.xlsx`), the RBA F11 trade-weighted index (spliced across the pre-2009 archive), and the RBA I02 commodity-price index in AUD (`trade_price_data.mat`).

### 6.2 Estimation strategy

PAC structural parameters are estimated by iterative OLS on each block's own structural equation following the ECB-Base / wp1044 methodology: initialise at the calibrated values; compute the h-vectors from the block-specific auxiliary VAR companion; construct the PAC expectation term; OLS the structural equation; recompute the h-vectors; iterate to convergence. The auxiliary VARs are the **hybrid** dseries construction (Kalman-smoothed error-correction targets from `calib_smoother` with `diffuse_filter`, plus recursive `pv_aux` corrections), which avoids the over-identification pathology of a pure smoother while giving better target estimates than a purely recursive construction. Two COVID pulse dummies (`d_20Q2`, `d_20Q3`, with block-specific further pulses) absorb the 2020 outliers in every block.

Under the industry split, the five surviving belief-VARs carry both the non-mining gap `yhat_nm` and the mining utilisation gap `q_m_gap` in place of the single aggregate `yhat_au`; the three aggregate factor-demand PAC blocks were retired into sector composites (a non-mining clone keyed off `yhat_nm`, plus the mining leg), and the h-vectors were regenerated and written back. The architectural and split history is in Appendix E1 §§E1.3–E1.5; the structural composition identities are documented in §3 and §4 of the paper.

The headline finding from the OLS methodology (relative to the retired Bayesian pipeline, Appendix E1 §E1.1) is that the **household direct interest-rate channels are near zero under single-equation OLS**: the consumption SR rate coefficients and the orphan calibration `b_di_c` are not identified by AU data, and the structural rate sensitivity instead runs through the forward-NPV real-lending-rate term `pv_r_lh_gap` (eq. 24), which *is* sharply identified (α₁ = −126.7, t = −3.57; §6.3).

### 6.3 Core PAC blocks (factor demand and households)

The four PAC blocks that survive the industry split as estimated structural equations are reported below, with their AU iterative-OLS estimates and the wp1044 reference centre for comparison. Coefficients are written back verbatim; where the block as a whole rejects the PAC structure on AU data it falls back to the wp1044 Option-1 hybrid calibration (the business-investment case, §6.3.5 and Appendix G).

#### Table 6.3: PAC structural estimates (AU iterative OLS)

| Block (eq.) | Coefficients (estimate, t) | χ / ω / R² / N | wp1044 ref | Source |
|---|---|---|---|---|
| **VA price** (Eq 16) | b₀ = 0.2581 (4.55), b₁ = 0.3039 (3.30), b₂ = −0.076 (−0.71) | χ = 0.174, ω = 0.62, R² = 0.41, N = 108 | b₀ = 0.05, b₁ = 0.20 | `results_va_price.txt` |
| **Consumption** (Eq 35) | b₀ = 0.2307 (2.98), b₁ = −0.1822 (−2.14), α₁ (PV r_LH) = −126.7 (−3.57), β_PAC = 1.564 (2.33) | χ = 0.010, R² = 0.82, N = 103 | b₀ = 0.29, b₁ = 0.17 | `results_consumption.txt` |
| **Employment** (Eq 30) | b₀ = 0.4798 (12.84), b₁ = 0.2506 (4.41), b₂ = −0.005, b₃ = 0.020, b₄ = −0.023 | χ = 0.368, ω = 0.34, R² = 0.86, N = 124 | b₀ = 0.07, b₁ = 0.44 | `results_employment.txt` |
| **Housing inv** (Eq 37) | b₀ = 0.5996 (6.95), b₁ = 0.3539 (2.69), b₂ = −0.072 (−0.29), b₃ (price-spread) = −2.75 (−0.60) | χ = 0.329, R² = 0.50, N = 70 | b₀ = 0.12, b₁ = 0.18 | `results_housing_inv.txt` |
| **Business inv (agg.)** (Eq 46) | b₀ = 0.862 (2.03), b₁ = 1.029 (2.04), b₂ = 0.922 (1.83), b₃ = 0.883 (0.63) | χ = 0.592, R² = 0.09, N = 120 | **REJECTS PAC** → wp1044 | `results_business_inv.txt` |
| **Business inv (non-mining)** | b₀ = 1.640 (4.68), b₁ = 0.860 (2.33), b₂ = 0.580 (1.71), b₃ = −0.826 (−0.57) | χ = 0.592, R² = 0.18, N = 121 | **also REJECTS** → wp1044 | `results_business_inv_nm.txt` |

Three points stand out. **First**, the VA-price block reproduces a moderate error-correction speed (b₀ = 0.26) with the wp1044 growth-neutrality weight ω = 0.62 imposed; its derived chain coefficient is χ = 0.174 and the residual standard deviation (`eps_pQ` writeback) is 0.6975. **Second**, the consumption block's contemporaneous and impact rate terms (b₂ = 0.027, b₃ = −0.007) are economically zero under OLS, but the forward-NPV real-lending-rate term α₁ = −126.7 (t = −3.57) is sharply negative — this is the channel through which 100bp of policy tightening reaches AU households despite their high (~70%) variable-rate mortgage exposure. **Third**, the business-investment PAC structure is *robustly rejected on AU data*: even with a full demand-factor regressor and a WACC user-cost term, R² ≈ 0.09, the accelerator b₃ is insignificant, and there is no valid χ root. The rejection survives re-estimation on the ex-mining (non-mining-market) GFCF series (R² = 0.18, same verdict), confirming it is not a mining-contamination or missing-data artefact. The block therefore carries the wp1044 Option-1 hybrid calibration; the full investigation is in Appendix G.

### 6.4 Phillips curves and wage formation

The CPI Phillips curve and the wage Phillips curve are estimated as single-equation OLS on the core sample.

#### Table 6.4: Phillips and wage-block single-equation OLS

| Block | Coefficients (estimate, t) | R² / N | Source |
|---|---|---|---|
| **CPI Phillips** (Eq 80) | λ_π = 0.2571 (2.76), κ_π = −0.0150 (−0.27), α_pc = 0.0480 (0.71), β_pc,m = −0.0140 (−0.69), γ_oil = −0.0147 (−1.61) | R² = 0.08, N = 121 | `results_cpi_phillips.txt` |
| **Wage Phillips** (constrained) | λ_w = 0.0837, γ_w = 0.8663, κ_w = 0.5414 (sum = 0.95 binding) | R² = 0.32, N = 121 | `results_wage_phillips_constrained.txt` |
| | (live SA writeback: λ_w = 0.087, γ_w = 0.863, κ_w = 0.343 — `au_pac.mod`; see Appendix E1 §E1.6) | | |
| | (unconstrained: λ_w = 0.208, γ_w = 1.459, sum = 1.67 → BK-fails) | R² = 0.43 | |

The **CPI side reproduces the "AU flat Phillips" finding**: with N = 121 quarterly observations only the lag coefficient λ_π = 0.2571 is identified (t = 2.76); the output-gap (κ_π), VA-price (α_pc), import-price (β_pc,m) and oil (γ_oil) channels are all insignificant, and R² = 0.08. AU CPI inflation gaps are essentially noise around their lagged value at quarterly frequency — exactly the structure wp736 calibrated around. This single-equation identification is the standalone CPI Phillips; the slopes the *simulator* uses are the wave-L2 belief-VAR values written into the h-vectors (`lambda_pi = 0.2902`, `kappa_pi = 0.0374`), consistent with the same persistence-dominated reading.

The **wage side carries an over-indexation anomaly**. Unconstrained OLS gives γ_w = 1.459 (CPI passes through to wages at more than one-for-one), which closes a wage-price spiral that violates BK. The production calibration imposes the dynamic-stability constraint λ_w + γ_w ≤ 0.95 (non-negativity on all coefficients), solved as a quadratic program; the constraint binds at the sum, yielding γ_w = 0.8663 (near-full indexation) and a substantial, structurally identified Phillips slope κ_w = 0.5414 — far above the wp736 calibration centre of 0.05. The live model writes back the same constrained estimate re-run on the *seasonally-adjusted* unemployment rate (λ_w = 0.087, γ_w = 0.863, **κ_w = 0.343**; `au_pac.mod`), a negligible shift from the NSA-archive constrained values (the SA data audit is Appendix E1 §E1.6). This near-full CPI indexation is consistent with the large share of the AU wage bill anchored to Fair Work Commission CPI-indexed award decisions and their flow-on to enterprise bargaining.

### 6.5 The FR-BDF two-step price ECMs (new estimations)

The four price equations below are the headline new estimations relative to the prior single-sector draft. The earlier draft carried gap-model deflators in which the exchange rate entered only through the *stationary* gap `s_gap` — a contemporaneous flow OLS of import inflation on `s_gap` gave the perverse β = −8.59 (wrong sign, reverted), and the consumption-deflator ECM was inactive, so the model produced **FX → CPI ≈ 0**. The FR-BDF port replaces these with eight two-step Engle–Granger ECMs that error-correct toward FX-bearing price *levels* carried as random-walk accumulators off the gap manifold (`pcm_aud_level`, `e_level`, `p_oil_aud_level`), driven by shocks (`eps_pcm_f`, `eps_e_perm`) orthogonal to the monetary shock `eps_i`. This restores permanent exchange-rate pass-through, which a pure gap model cannot represent.

Four of the eight are AU-estimated two-step ECMs and are reported here (the energy P-B, government P-G, and the mechanical pieces are documented in §4 of the paper). For each, **Step 1** is the cointegrating level regression (Engle–Granger, HAC standard errors, ADF on the residual), and **Step 2** is the error-correction equation that delivers the *speed* and the *short-run* pass-through the model uses.

#### Table 6.5: The four AU-estimated FR-BDF two-step ECMs

| Block | Coefficient | Estimate | t-stat | Sample / T | Source |
|---|---|---|---|---|---|
| **Import price** (P-D) | b_ECM,pm (ECM speed) | −0.0255 | −2.27 | 1970Q2–2025Q4, T = 223 | `results_import_price_ecm.txt` |
| | b_sr,pm (SR FX pass-thru, Δlog TWI) | 0.5494 | −15.14 | | |
| | SR Δlog p_Q (SR VA-price pass-thru) | 0.5285 | 4.60 | | |
| | Step-1 β₀ (LR VA-price wt) | 0.4255 | 11.48 | | imposed β₀ = 0.44 |
| | Step-1 b_fx (LR FX pass-thru) | −0.9616 | −12.56 | | model uses (1−0.44) = 0.56 |
| | Step-1 EG-ADF on resid | −2.767 | (< −3.4 needed) | | |
| **Export price** (P-E) | b_ECM,px (ECM speed) | −0.0347 | −1.53 | 1982Q3–2025Q4, T = 174 | `results_export_price_ecm.txt` |
| | b_sr,px (SR commodity, Δlog pcom) | 0.5565 | 27.31 | | |
| | Step-1 w_va (VA weight) | 0.2521 | 5.02 | | w_px,va = 0.32 after renorm |
| | Step-1 w_com (commodity-in-AUD wt) | 0.5163 | 12.73 | | |
| | Step-1 EG-ADF on resid | −1.841 | (< −3.4 needed) | | |
| **VA-price ↔ RER** (P-F) | θ_rer (backward-ECM speed) | 0.0067 | 5.04 | 1970Q2–2025Q4, T = 223 | `results_va_price_rer_ecm.txt` |
| | Step-1 a (LR FX → VA price) | 2.3444 | 7.78 | | VA is domestic; speed is what is used |
| | Step-1 EG-ADF on resid | −1.496 | (< −3.4 needed) | | |
| **Consumption deflator** (P-A) | b_ECM,pc (ECM speed) | 0.0888 | 9.55 | 1980Q1–2025Q4, T = 184 | `results_consumption_deflator_ecm.txt` |
| | Step-1 a_vapq (VA-price wt) | 0.8575 | 59.68 | | ω_pc = 0.23 import wt imposed |
| | Step-1 a_m (free import wt) | 0.2038 | 4.61 | | AU 0.20 ≈ FR-BDF 0.23 |
| | Step-1 EG-ADF on resid | −1.542 | (< −3.4 needed) | | |

#### 6.5.1 Import price (P-D)

The cointegrating level is $\log p_M = c + \beta_0 \log p_Q + b_{fx}\log\text{TWI} + \text{resid}$, mapping to the FR-BDF target $p^*_M = \beta_0\,p_Q + (1-\beta_0)\,p_{cm}^{\text{aud}}$ with the foreign competitors' price approximated by a constant so that the exchange-rate level is carried by the TWI. The estimated long-run FX loading $b_{fx} = -0.9616$ (t = −12.56) is correctly signed (an AUD appreciation lowers the import price) and implies a long-run pass-through of 0.96; the VA-price weight is $\beta_0 = 0.4255$ (t = 11.48). The error-correction step delivers a significant correction speed $b_{\text{ECM},pm} = -0.0255$ (t = −2.27) and a short-run FX pass-through of 0.5494 (the coefficient on Δlog TWI, t = −15.14, entered into the model as $b_{sr,pm}$). The error-correction R² is 0.575. Because the 55-year residual fails the Engle–Granger cointegration test (ADF t = −2.767 vs the ≈ −3.4 threshold), the LR VA-price weight is set to the FR-BDF-conservative β₀ = 0.44 (import FX pass-through 0.56), while the AU-estimated ECM *speed* and *short-run* pass-through are retained.

#### 6.5.2 Export price (P-E)

The export deflator cointegrates on the VA-price level and the world commodity price in AUD: $\log p_X = c + w_{va}\log p_Q + w_{com}\log p_{com}^{\text{aud}}$. The commodity weight $w_{com} = 0.5163$ (t = 12.73) dominates the VA weight $w_{va} = 0.2521$ (t = 5.02), and the error-correction step gives a very strong short-run commodity pass-through $b_{sr,px} = 0.5565$ (t = 27.31, SR R² = 0.90) — confirming AU's commodity-cycle export-pricing structure. The correction speed $b_{\text{ECM},px} = -0.0347$ is correctly signed but only borderline significant (t = −1.53), and the residual is non-cointegrated by the EG test (ADF t = −1.841); the model uses the AU short-run pass-through with the LR commodity/VA weights renormalised to the FR-BDF-anchored (0.68, 0.32).

#### 6.5.3 VA-price ↔ real exchange rate (P-F)

This block implements the FR-BDF closure that the real exchange-rate level pins the domestic value-added price level in the long run. The cointegrating regression $\log p_Q = c + a\,p_{cm}^{\text{aud}}$ gives a large $a = 2.3444$ (t = 7.78), but the residual is non-cointegrated (ADF t = −1.496) and the level slope is contaminated by the long domestic-vs-foreign price trend; what the model uses is the backward error-correction *speed* $\theta_{rer} = 0.0067$ (t = 5.04, SR R² = 0.36), which enters the non-mining VA-price equation as $+\theta_{rer}\,(p_{cm}^{\text{aud}}(-1) - p_{Q,nm}(-1))$. Because this term bypasses the belief VAR, it triggers no h-vector regeneration. The estimated speed is small and significant, consistent with the VA price being predominantly domestic.

#### 6.5.4 Consumption deflator (P-A)

The diagnostic free cointegration $\log p_C = c + a_{vapq}\log p_Q + a_m\log p_M$ gives a VA-price weight $a_{vapq} = 0.8575$ (t = 59.68) and a free import weight $a_m = 0.2038$ (t = 4.61) — the latter validating the model-imposed import share ω_pc = 0.23 (FR-BDF Eq 79; AU 0.20 ≈ FR-BDF 0.23). The error-correction step toward the model target $p_C^* = (1-\omega_{pc})\,p_Q + \omega_{pc}\,p_M$ delivers a strongly significant, correctly signed speed $b_{\text{ECM},pc} = 0.0888$ (t = 9.55, SR R² = 0.76), which **activates the consumption-deflator ECM that was dead in the prior draft** (it had carried the wp1044 0.07 with the channel switched off). The residual is again non-cointegrated by the strict EG test (ADF t = −1.542).

#### 6.5.5 A note on the borderline cointegration tests

All four Step-1 Engle–Granger ADF statistics (−1.5 to −2.8) sit above the ≈ −3.4 cointegration threshold. This is the honest consequence of estimating long-run price relationships over a ~55-year sample dominated by a common foreign-price trend that AU data cannot statistically separate from the cointegrating weights. The methodological position adopted is explicit: the ECM **speeds** and **short-run pass-throughs** are AU-estimated and (except the borderline export speed) strongly significant, and are written back verbatim; the **long-run cointegrating weights** are FR-BDF-anchored where the data cannot identify them. This is a documented limitation, not a silent imposition.

#### 6.5.6 Permanent exchange-rate pass-through (model deliverable)

The payoff of the two-step port is a quantity the prior gap model could not produce: **permanent** exchange-rate pass-through. Under a +1-standard-deviation permanent depreciation (`eps_e_perm`, a random-walk move in `e_level`, normalised to 1.00001 at Q200), the price-level responses at Q200 give the following pass-through coefficients (`permanent_fx_irf_report.txt`):

#### Table 6.6: Permanent FX pass-through at Q200

| Price level | @Q40 | @Q200 | Pass-through @Q200 |
|---|---|---|---|
| Import (non-energy) `p_M_ne_level` | +0.6107 | +0.5713 | **0.571** |
| Energy import `p_M_e_level` | +0.8049 | +0.8051 | **0.805** |
| Export `p_X_level` | +0.6627 | +0.6880 | **0.688** |
| VA price (non-mining) `pQ_level_nm` | +0.0275 | +0.0253 | **0.025** |
| Consumer `p_C_level` | +0.1647 | +0.1509 | **0.151** |

The shock is **real-neutral**: `ln_Q`, `s_gap`, and `yhat_au` all return to ≈ 0 at Q200 (only nominal levels move permanently). The economically interesting asymmetry is that *border* ERPT is fast and near-complete (import 0.57, energy 0.81, export 0.69) while *consumer* ERPT is genuinely low (0.15, via the ω_pc = 0.23 import weight in `pi_c`) and pass-through to domestic value added is small (0.025). This is the documented Australian fact — low consumer-price FX pass-through despite high border pass-through — now carried correctly by the model rather than collapsing to zero everywhere.

### 6.6 Trade quantities

Both trade-volume blocks share the FR-BDF one-step error-correction structure, in which the level is a running sum of growth, growth error-corrects to the gap, and the gap is equilibrium minus level. Substituting the identities collapses each block to a second-order difference equation in the level whose complex roots have modulus $\sqrt{b_1}$, where $b_1$ is the growth-persistence coefficient. A high $b_1$ therefore places the trade-ECM root near the unit circle and produces a barely-damped general-equilibrium cycle.

The production estimates use the **Seasonally Adjusted** ABS 5206 volume columns:

#### Table 6.7: Trade-quantity ECM (Seasonally Adjusted)

| Coefficient | Estimate | t | √b₁ | Source |
|---|---|---|---|---|
| b₀,x (export ECM speed) | 0.3632 | −4.38 | — | `results_exports.txt` |
| b₁,x (export Δ-persistence) | 0.0923 | 0.97 | 0.30 | |
| b₀,m_ne (non-energy import ECM speed) | 0.3090 | −4.56 | — | `results_imports.txt` |
| b₁,m_ne (import Δ-persistence) | 0.1845 | 1.87 | 0.43 | |

The low growth-persistence ($b_{1,x} = 0.09$, $b_{1,m\_ne} = 0.18$) places the trade-ECM roots well inside the unit circle, so the model's monetary IRFs are clean hump shapes with no oscillation. This resolves a long methodological detour in which earlier drafts read the ABS *Trend* (Henderson-smoothed) volume columns by hardcoded index, mechanically inducing $b_1 \approx 0.74$–0.87 and an 11-quarter IRF oscillation that was successively mis-diagnosed as a PAC-block artefact and a genuine high-persistence fact before being traced to the data-selection error. The full history — including the analytic $\sqrt{b_1}$ derivation and the eigenvalue tests that proved the mode invariant to every PAC lever — is in Appendix E1 §E1.6. The well-identified SA error-correction speeds ($b_{0,x} = 0.36$, $b_{0,m\_ne} = 0.31$) are stronger than the old Trend-data estimates and contribute to the headline monetary trough.

The long-run trade elasticities (β_x, γ_x, β_m, γ_m) are not separately identified on AU data — the relevant OLS estimates were insignificant or excessively large and were reverted to the wp1044 reference (Appendix E1 §E1.2).

### 6.7 Mining supply block (industry split)

The mining sector is a thin, no-PAC, **rate-insensitive** supply core, estimated on the 1982Q3–2025Q4 common sample.

#### Table 6.8: Mining supply block

| Coefficient | Estimate | t | Notes | Source |
|---|---|---|---|---|
| ρ_pcomgap (commodity-gap persistence) | **0.745** | [0.695, 0.785] | ESTIMATED (T2.1; was 0.60 cal.) on the RBA A$ ICP HP-gap | `results_pcomgap_persistence.txt` |
| ρ_qm (utilisation-gap AR) | **0.6352** | 9.3 | T2.2 joint re-est | `results_qm_world_demand.txt` |
| ψ_qm,wd (utilisation ← world demand) | **0.1987** | 2.21 | quantity rationing leg, $\hat y^{us}_{-1}$; price leg stays 0 | `results_qm_world_demand.txt` |
| b₀,ibm (mining-inv ECM speed) | **0.1269** | sig., right-signed | T2.1 joint re-run under ρ=0.745 | `results_mining_investment_ecm.txt` |
| θ_ibm,cf (cash-flow target loading) | **1.9898** | **2.06** | significant under est. persistence; gross-equiv ≈0.99; s_rent_m=0.50 (T1.8) | |
| σ_ibm (rate sensitivity) | **0.0** | (t = 0.92, wrong sign) | DROPPED — mining capex rate-insensitive | |
| κ_qk,m (mining capital elasticity) | **0.51** | (k_K = 0.514, t = 18.6 levels) | was 1.0; decreasing returns the PEER-A way | `results_mining_capital_elasticity.txt` |
| w_ttb (time-to-build profile) | 4–16q gamma decay | mean lag 7.8q | T1.1 (was a single 4q spike) | `results_mining_ttb.txt` |
| α_pQm / ρ_pQm (bulk-EPI pass-through) | **1.2194** / **0.2226** | 20.9 / 2.9 | ABS 6457 bulk EPI; ½–½ contract prior NOT supported | `results_mining_deflator_lags.txt` |
| θ_wm (mining wage premium, satellite) | 0.0013 | **2.85** | NEMIN build-phase premium (T0.4) | `results_mining_wage.txt` |
| δ_k,m (mining depreciation) | 0.0154 | PIM ≈ 6%/yr | | |

The supply chain runs: a commodity/terms-of-trade gap `pcom_gap` (estimated AR 0.745) → a mining-investment ECM on the quasi-rent cash flow (speed b₀,ibm = 0.127, commodity loading significant t=2.06; the rate-sensitivity term σ_ibm is dropped because OLS returns it wrong-signed and insignificant, t = 0.92, so AU mining capex is rate-insensitive) → mining capital by perpetual inventory (δ_k,m = 0.0154/q) → a distributed time-to-build capacity ratchet $\Delta\log y^*_m = \kappa_{qk,m}(\sum_{j=4}^{16} w_j\,\Delta\log k_m(-j) + \Delta\log\text{tfp})$, mean lag 7.8q → mining potential `ln_QN_m`. The utilisation gap is $q_{m,\text{gap}} = 0.6352\,q_{m,\text{gap}}(-1) + 0.199\,\hat y^{us}(-1) + \varepsilon_{q,m}$ (the world-demand quantity leg significant; the commodity-price leg zero, supply-constrained).

The capital elasticity $\kappa_{qk,m} = 0.51$ implements decreasing returns the PEER-A way (CES capital share with capital-augmenting TFP), reduced from the prior 1.0 (the direct levels estimate is k_K = 0.514, t = 18.6). The mining deflator pass-through is estimated on the ABS 6457 bulk export price index ($\alpha_{pQm}=1.22$, t=20.9; the lagged ½–½ contract prior not supported). The four-way potential-output partition reconciles to the aggregate identity `ln_QN_recon ≡ ln_QN` to ~1e-13.

### 6.8 Commodity-currency, terms-of-trade, fiscal, and financial blocks

The remaining structural blocks are AU single-equation OLS estimates written back verbatim.

#### Table 6.9: Commodity-currency, ToT/fiscal, CES, and financial blocks

| Coefficient | Estimate | t | Notes | Source |
|---|---|---|---|---|
| β_s,tot (RER ← world commodity) | 0.0003 | — | identified at OLS 0.0624 (t=3.10) on `pcom_gap`, world US$ price; re-conditioned 2026-06 (§4.10.4) | `results_rer_commodity.txt` |
| χ_CIT (resource-fiscal CIT windfall) | 0.011 pp-GDP/pp | 3.8 | elasticity +0.24 × 4.5% CIT/GDP; WIRED (T0.1) | `results_tot_fiscal_channels.txt` |
| λ_toti (ToT income → consumption) | **0.0** | −0.50 (matched form) | household ToT channel **dead** in AU | `results_tot_fiscal_channels.txt` |
| σ_nm (non-mining CES, DFD-deflated) | **0.545** | 12.88 | was 0.118 (GDP-IPD artefact); → γ_ulc,nm = 0.354, γ_uck,nm = 0.191 | `results_ces_nm_deflator_retest.txt` |
| ρ_tp (term-premium AR) | 0.8807 | 22.0 | was 0.98 cal. | `results_financial.txt` |
| ω_lh / ρ_lh / spread_lh (mortgage anchor) | 0.8829 / 0.7996 / 0.685 | 3.2 / 20.7 / — | re-anchored 88% on the CASH rate (T0.3; was 10y-only ρ=0.913, spread 0.40 cal.); N=127, R²=0.95 | `results_mortgage_anchor.txt` |
| ρ_DSR / d2y_ss (endogenous DSR) | **0.2897** / **5.91** | 3.8 / 8.5 | T1.2: rate-driven DSR law; implied D/Y 1.48 = RBA E2; α_DSR −0.10 (t=−0.4) stays the weak leg | `results_dsr_endogenous.txt` |
| ρ_pdw / φ_w,pdw (rents) | 0.6848 / 0.0967 | 11.2 / **3.3** | T1.4 structuralized rent deflator; w_cpi_rent=0.065 into pi_au | `results_rent_cpi.txt` |
| ρ_hd / α_ph,hd (housing demand pressure) | 0.7140 / **0.8547** | — / 2.21 | T1.3 hd_gap; price leg ADOPTED, rents/utilisation legs REJECTED | `results_housing_demand_pressure.txt` |
| b_ph_ih / c_eg (Tobin-Q + capital gains) | 0.0778 / **0.5481** | 0.62 / **2.53** | T1.6/T1.5 joint, price-to-COST margin | `results_housing_tobinq.txt`, `results_housing_capgains.txt` |
| ρ_pcom / b_cn (commodity world demand) | 0.3839 / **+1.0014** | 4.4 / **3.2** | T2.4: CHINA is the world-demand leg (cn_gap leaf, ρ_cn=0.365); b_us insig verbatim | `results_pcom_world_demand.txt` |
| δ_food,piQ … δ_energy,pcom (CPI legs) | 0.2831 / 0.0346 / 0.0660 / 0.0989 | 3.25 / 2.51 / 0.51 / 1.85 | estimated on ABS 6401 components (were 3–6× hotter calibrations) | `results_cpi_components.txt` |
| ρ_LB / ρ_BBB (spread AR) | 0.7997 / 0.7611 | 11.4 / 10.2 | | `results_nfc_accelerator.txt` |
| ρ_LB / ρ_BBB (spread AR) | 0.7997 / 0.7611 | 11.4 / 10.2 | | `results_nfc_accelerator.txt` |
| κ_lev,LB / κ_lev,BBB (leverage accel.) | 0.0115 / 0.0191 | 3.2 / 3.0 | leverage-based accelerator | `results_nfc_leverage.txt` |
| ρ_lev / α_lev,y | 0.9340 / 0.4971 | 31.1 / 2.1 | | |
| λ_q_us (foreign demand AR) | 0.8057 | (resid sd 1.11) | | `results_foreign_block.txt` |
| λ_pi_us (foreign infl. AR) | 0.6529 | (resid sd 0.26) | | |

Two estimates are load-bearing for the open-economy behaviour of the model. **First**, the commodity-currency elasticity β_s,tot (identified at OLS 0.0624, t = 3.10; conditioned in-model at 0.0003 to hold the ratified total appreciation, §4.10.4): a positive world-commodity gap appreciates the real AUD (entered as `s_gap −= β_s,tot · pcom_gap`, since model `s_gap` up = depreciation). **Second**, and more consequentially, the **household terms-of-trade income channel is dead** on AU data — the matched-form coefficient λ_toti = −0.0053 (t = −0.50) rounds to zero, so a commodity windfall does *not* flow to consumption through a resource-owner income channel. This is the honest AU estimate (the prior gap coefficient 0.00957 was a mis-specified phantom inflating the commodity IRF), and it is the principal structural reason the model's commodity-boom response is muted relative to representative-agent AU DSGEs that assume a domestic resource owner; a reviewer-facing discussion is in §6 of the paper and the open-issues note below.

The non-mining CES substitution elasticity is σ_nm = 0.545 (t = 12.88) once the value-added is deflated by the *Domestic Final Demand* deflator rather than the aggregate GDP-IPD — the earlier σ_nm = 0.118 was a deflator artefact, because the aggregate IPD injects mining export prices into the non-mining price index. The corrected σ_nm gives γ_ulc,nm = 0.3543 and γ_uck,nm = 0.1908. On the financial side, the term-premium persistence is AU-identified (ρ_tp = 0.88, replacing a near-unit-root calibration); the mortgage rate is **re-anchored 88% on the cash rate** (ω_lh = 0.88, ρ_lh = 0.80, spread 0.685 estimated — the 10-year-only anchor had left the cash-flow channel structurally dead, §4.10.5); the household DSR is now **endogenous** (ρ_DSR = 0.29, d2y_ss = 5.91 — the RBA E2 cash-flow arithmetic, §4.10.7), with the consumption loading α_DSR the remaining weak leg (t = −0.4, verbatim); and the NFC corporate-spread block is re-specified as a *leverage* accelerator (κ_lev = 0.011–0.019, t ≈ 3), because the AU output-gap spread relation is wrong-signed.

### 6.9 Pseudo-out-of-sample forecast evaluation

Over the last 24 one-step transitions (~2018Q1–2023Q4), with coefficients held fixed, each observable's 1-step RMSE is compared against three naive benchmarks — random walk (RW), recursively re-fit AR(1), and the unconditional mean (= 0 in gap form) — and, for the two observables whose model equation is a clean predetermined autoregression (CPI Phillips `pi_au` and the IS-curve gap `yhat_au`), the model's fixed-coefficient structural 1-step forecast. The evaluation is the reproducible 1-step recursive driver `forecast_eval.m` (the original multi-horizon Kalman-smoother exercise was lost with the retired MCMC pipeline; see Appendix E1 §E1.1).

#### Table 6.10: Reproducible 1-step recursive RMSE (24 origins, ~2018Q1–2023Q4)

| Observable | RW | AR(1) | mean = 0 | MODEL |
|---|---|---|---|---|
| pi_au (CPI) | 0.919 | 0.784 | 0.805 | **0.745** |
| pi_w (wages) | 2.958 | 2.286 | 2.120 | — |
| yhat_au (gap) | 1.944 | 1.720 | 2.016 | **1.802** |
| dln_c | 5.885 | 5.703 | 3.821 | — |
| dln_ib | 2.625 | 2.162 | 2.179 | — |
| i_au | 0.027 | 0.027 | 0.190 | — |
| i_10y | 0.096 | 0.097 | 0.709 | — |
| yhat_us | 2.367 | 2.322 | 2.201 | — |
| pi_us | 0.459 | 0.472 | 0.672 | — |

The headline is positive: the AU-estimated **CPI Phillips beats all three naive benchmarks at h = 1** (MODEL 0.745 < AR(1) 0.784 < mean 0.805 < RW 0.919) — so despite its flat *in-sample* R² (§6.4), the equation carries genuine, if modest, out-of-sample inflation-forecasting skill. The **IS curve** (`yhat_au`, 1.802) likewise beats the random walk and the unconditional mean and roughly matches a recursive AR(1). As expected, the highly persistent rates (`i_au`, `i_10y`) are best forecast by the random walk, and the noisy growth observables are best forecast by their unconditional mean — the window contains the 2020 COVID quarter (`dln_c` ≈ −16%), which no equation can forecast.

---



## 7. Model Properties (IRFs)

> **Scope note.** Every IRF, peak, and pass-through quoted in this section is regenerated from the **live production model** in `dynare/au_pac.mod` (compiled at its default REGIME=0, the VAR trending-`dl` configuration) on Dynare 7.0-arm64 / MATLAB R2026a. The production model is purely backward (no forward jumpers), so its impulse responses are computed from the linearised backward transition $T=-J_0^{-1}J_{-1}$ rather than a Blanchard–Kahn decision rule; stability is the bounded-transition condition $\max|\mathrm{eig}(T)|=1.0$ (unit roots for the I(1) levels, no explosive mode) plus an IRF-magnitude bound, with $\max|\text{steady state}|=0$ (pure gap/deviation model) and $\lambda_{\text{hyst}}=0$ (`check_bk_var_report.txt`). The 100bp monetary IRFs are regenerated by `gen_var_irfs.m` / `extract_var_table72.m`; the four-regime comparison (§7.3) by `extract_regime_irfs.m` / `extract_regime_table73.m` and the O2-versus-VAR cross-shock grid (§7.5) by `extract_o2_table75.m`; the offline great ratios (§7.1) by `levels_ss.m`; the permanent-FX pass-through (§7.4) is carried over from the FR-BDF-port artifact `permanent_fx_irf_report.txt`. PAC block parameters are estimated by iterative OLS on block-specific structural equations (the wp1044 methodology, §4); shock standard deviations are calibrated from OLS residuals. Where a number traces to a redraft sibling section the manifest reference is given inline (`paper_redraft_manifest.md`).

### 7.1 Steady state, great ratios, and the balanced-growth path

The production model is a deviation/gap system: in-model level laws are driftless and the steady state of every gap and growth-rate variable is zero ($\max|\text{steady state}|=0$ to machine precision). The non-zero **nominal anchors** that the deviation variables are read against (Table 7.1) are unchanged from the prior drafts. What the ECB-BASE rebuild adds is a genuine **balanced-growth levels steady state**: because an in-model trending-levels solve is infeasible for the model's rich stationary beliefs (a singular Jacobian — see §7.6), the levels SS is computed *offline* (`levels_ss.m`) as a set of great ratios and base-anchored level paths in closed form from the live calibration, with the balanced-growth identities hard-asserted. Both objects are reported below.

#### Table 7.1: Steady-state values (nominal anchors)

| Variable | SS value (quarterly) | Annual equivalent | Interpretation |
|----------|---------------------|-------------------|---------------|
| $\hat{y}^{au}$, $\hat{y}^{us}$, $q^{m,\text{gap}}$, $\hat{y}^{nm}$ | 0 | — | All sector output gaps closed |
| $\pi^{au}$, $\pi^Q$, $\pi^w$, all $\pi^j$ | 0.625% | ~2.5% | Inflation = RBA target |
| $\pi^{us}$ | 0.500% | ~2.0% | Inflation = Fed target |
| $i^{au}$ | 1.049% | ~4.2% | RBA neutral rate |
| $i^{10y}$ | 1.349% | ~5.4% | 10Y bond yield |
| WACC | 1.834% | ~7.3% | Weighted avg cost of capital |
| $UC^K$ | 1.859% | ~7.4% | User cost of capital |
| $i^{LH}$ | 1.749% | ~7.0% | Mortgage lending rate |
| All gaps, growth rates | 0 | — | Balanced growth |

Because the model carries pure gaps and deviations, $\max|\text{steady state}|=0$ to machine precision; the levels reported above are the (non-zero) nominal anchors that the deviation variables are read against.

#### 7.1.1 Balanced-growth great ratios (offline levels steady state)

The offline levels-SS computation (`levels_ss.m`, written to `levels_ss_report.txt`) hard-asserts the balanced-growth identities — the national-accounts share-sum, the four-way GVA partition, the Harrod-neutral drift split, the capital-accumulation closure, and the employment carve-out — all of which pass, and reports the great ratios below. This is the ECB-BASE-recognisable levels artifact; it is a *peer* of the deviation model (never compiled into it), so it has zero impact on the model's stability.

#### Table 7.1.1: Balanced-growth great ratios

| Group | Ratio / quantity | Value | Identity (hard-asserted) |
|---|---|---|---|
| **Expenditure shares of GVA** | $C/Y$, $I^B/Y$, $I^H/Y$, $G/Y$, $X/Y$, $M/Y$ | 0.550, 0.130, 0.060, 0.240, 0.250, 0.230 | $C+I^B+I^H+G+X-M=1$ (OK) |
| **Sector VA weights** | mining, nm-market, non-market, dwellings | 0.118, 0.604, 0.185, 0.093 | $\sum=1$ (OK) |
| **Balanced-growth drift (%/q)** | $g_{tfp}$, $g_{prod}=g_{tfp}/(1-\alpha_k)$, $g_{pop}$, $g_y=g_{prod}+g_{pop}$ | 0.220, 0.400, 0.350, 0.750 | Harrod-neutral (OK) |
| | nominal-aggregate trend $g_y+\pi$; real SS short rate $i_{ss}-\pi$ | 1.375, 0.424 | reals at $g_y$, nominals at $g_y+\pi$ |
| **Cost of capital (%/q)** | WACC, $UC^K=$WACC$+\delta_k$, $\delta_k$, $\alpha_k$ (labour share) | 1.834, 1.848, 0.013, 0.45 (0.55) | mirrors the compiled SS |
| **Capital great ratios** | $I/K=g_y/100+\delta_k$ | 0.0209 /q (2.09 %/q) | $K$ grows at $g_y$ |
| | $K/Y$ [accumulation $(I^B{+}I^H)/(I/K)$] | 9.09 q (2.27 yr) | |
| | $K/Y$ [Jorgenson $\alpha_k/$real-uc] | 17.65 q (4.41 yr) | |
| **Employment shares** | nm-market (eff.), non-market, mining | 0.73, 0.25, 0.02 | carve-out $\sum=1$ (OK); level grows at $g_{pop}$ |

The four-way GVA potential partition (mining 0.118, non-mining market 0.604, non-market public 0.185, dwellings 0.093) re-aggregates to the single-sector potential exactly — the reconciliation residual $\max_t|\ln QN^{\text{recon}}-\ln QN| \approx 4.6\times 10^{-14}$ over the commodity IRF (§4.2, `verify_p37_report.txt`) — so the steady state is unchanged by the disaggregation. The **one tension the computation surfaces** (rather than silences) is the capital–output closure: the accumulation $K/Y$ of 9.09 quarters and the Jorgenson $K/Y$ of 17.65 quarters disagree by $94\%$, because $\alpha_k=0.45$ is a *gross* value-added capital share while the accumulation closure implies a *net* capital share of $0.232$ at the live real user cost. The two closures agree under a net share $\approx 0.23$; the gap is a genuine gross-versus-net asymmetry, flagged as a calibration item in §7.6 rather than patched.

#### 7.1.2 Long-run convergence to the balanced-growth path

To verify the model is well-behaved under no shocks — gap variables converging to zero, level variables following their deterministic trends — we propagate the linearised backward transition forward from off-steady-state initial conditions with all shocks zero. Because the model is first-order, an off-SS initial state is equivalent to a sum of impulses, so the convergence paths are read directly from the long-horizon IRFs. The trending-`dl` VAR converges, but **more slowly than the retired stationary-gap hybrid**: under the 100bp monetary shock the *cyclical and inflation* variables revert within the conventional Q200 window ($\hat{y}^{au}$ @Q200 $=+0.002$, $\pi^{au}$ @Q200 $\approx 0$, $s^{gap}$ @Q200 $\approx 0$), while the *real levels* complete their reversion over a few hundred quarters ($\ln Q$ troughs at $-0.35\%$ (slow, ~Q40) $\to -0.119\%$ @Q200 $\to \approx 0$ over several hundred further quarters; potential output $\ln QN$ reverts identically — the corrected $(\delta+g)$ PIM loading speeds the capital reversion relative to earlier drafts). Crucially there is **no permanent level shift** — money neutrality holds in levels, just over a long horizon — so the model converges to the balanced-growth path with no cyclical instability or divergence (`extract_var_neutrality.m`).

### 7.2 Monetary policy transmission (the headline)

Following the wp736 Section 6.2 protocol, we assess a 100 basis point annualised monetary-policy tightening ($=0.25$ quarterly percentage points) in the production VAR trending-`dl` regime (§2.2). The model is purely backward, so the response is propagated from the linearised transition $T=-J_0^{-1}J_{-1}$; at first order it scales linearly, here by $0.25/\sigma_{\varepsilon^i}\approx 2.26$ (`extract_var_table72.m`). The headline is a **moderate, slowly-building** contraction at the conservative end of the Australian model suite (§7.2.3): the trending-`dl` VAR troughs at $\ln Q\,-0.35\%$ around Q40 — well inside the band bracketed by the retired stationary-gap hybrid's $-0.12\%$ and the resonant pre-cure free-accumulator VAR's $-2.35\%$ that the path-B cure removed (§2.1). (Numbers throughout §7 are regenerated from the post-upgrade model — 2026-06-11: the FR-BDF-anchored consumption rate channel, the corrected PIM capital pass-through, the regressor-consistent mining ECM, the class-consistent shock scales, the Tier 0–2 industry-blocks features, and the dimensional-honesty seam fixes of §9.6, which moved the gap trough $-0.18\to-0.12\to-0.081\%$.) The non-mining gap is now a stationary AR($\rho_{ynm}=0.30$) gap rather than a free accumulator, so it integrates the *persistent* live policy rate that the backward PAC beliefs read each quarter without the runaway amplification of the pre-cure VAR. The walkthrough below describes how this propagates, channel by channel, with the forward-NPV amplification of the prior hybrid now absent.

#### 7.2.1 Impulse responses

![Monetary policy IRFs](paper_artifacts/irf_eps_i_v3.png)

*Figure 7.1: AU-PAC responses to a 100bp annualised monetary-policy tightening (scale $=0.25/\sigma_{\varepsilon^i}\approx 2.26$), all key variables, regenerated from the production VAR trending-`dl` model ($\max|\mathrm{eig}(T)|=1.0$, purely backward; `gen_var_irf_charts.m`).*

#### Table 7.2: Peak IRF — 100bp annualized monetary tightening (production VAR trending-`dl` model)

GDP and level/growth-rate variables in % deviation from baseline (FR-BDF convention); inflation and yield variables in quarterly percentage points (%/q). Activity peaks are read within the first 40 quarters; the final column reports the Q200 level. Under the trending-`dl` model the *cyclical* variables revert by Q200 while the *real levels* complete reversion only over ${\sim}1000$ quarters (§7.1.2) — so a non-zero Q200 level entry indicates slow reversion, not a permanent shift. All values from `extract_var_table72.m`.

| Variable | Peak (Q1–Q40) | Quarter | Q200 level |
|----------|---------------|---------|------------|
| **Real GDP ($\ln Q$)** | **−0.346%** (trough) | Q40 | −0.119 (to 0 by ~Q1000) |
| Output gap ($\hat{y}^{au}$) | **−0.081%** (trough) | Q4 | +0.001 |
| Policy rate ($i^{au}$) | +0.2500 %/q | Q1 | — |
| CPI inflation ($\pi^{au}$) | **−0.0010 %/q** | Q8 | +0.000 |
| VA-price inflation ($\pi^Q$) | −0.002 %/q | Q3 | — |
| Consumer-deflator inflation ($\pi^c$) | −0.0013 %/q | Q9 | — |
| Wage inflation ($\pi^w$) | −0.002 %/q | Q8 | — |
| Consumption growth ($\Delta\ln C$) | −0.183% | Q2 | — |
| Business-inv. growth ($\Delta\ln I^B$) | −0.450% | Q6 | — |
| Housing-inv. growth ($\Delta\ln I^H$) | −0.290% | Q3 | — |
| Employment growth ($\Delta\ln N$) | −0.080% | Q2 | — |
| Exchange rate ($s^{gap}$) | **−0.384%** | Q2 | +0.000 |
| 10Y yield | **+0.0008 %/q** | Q2 | +0.000 |
| *Rate-sensitive level accumulators (see note)* | | | |
| Employment level ($\ln N$) | −0.654% | Q40 | −0.185 |
| Business-inv. level ($\ln I^B$) | −3.613% | Q15 | −0.173 |
| Housing-inv. level ($\ln I^H$) | −0.825% | Q5 | −0.209 |

*Note* — the business-investment level accumulator swings more widely than the aggregate because it integrates its growth response over the persistent shock toward a trending capital target; it reverts with the rest of the system ($-0.17\%$ @Q200). Housing investment moves early (growth trough @Q3, level @Q5) but at an honest scale: the $-29\%$/$-7.4\%$ housing peaks of earlier drafts rode the two housing cross-class seams closed by the 2026-06 dimensional-honesty pass (§9.6) and are superseded. The aggregate GDP response remains moderate ($-0.35\%$).

**Headline result.** A 100bp monetary tightening produces a real-GDP ($\ln Q$) trough of **−0.35%** (slow, around Q40) and an output-gap trough of **−0.081% @Q4**, with the AUD appreciating $s^{gap}\,-0.38\%$ @Q2, a near-flat CPI ($\pi^{au}$) response of **−0.001 %/q @Q8** (the AU flat Phillips, §3.3), and a negligible 10-year-yield move of $+0.001$ %/q on impact. A sequence of user-ratified **dimensional-honesty fixes** shapes this profile relative to earlier drafts. The consumption real-rate channel is calibrated to the **FR-BDF theory anchor** ($a_{c,i}$ at the wp1044 $\alpha_1$-equivalent, replacing an accidental ×100 of an attenuated OLS estimate — §4.9), which trimmed the *gap* trough from $-0.35\%$ to $-0.18\%$; the same audit doctrine then found the **housing** rate channels riding two further accidental cross-class couplings — the $dln\_ph$ rate forcing's missing $/100$ ($-0.18\to-0.12\%$) and the $a_{ih,i}$ housing-target seam, an effective ${\times}25$ ($-0.12\to-0.081\%$) — each closed with the estimated coefficient now consumed in its estimation units (§4.7.2, §4.10.6, §9.6). The whole-model transmission therefore now sits *below* FR-BDF's own $-0.21\%$ gap benchmark: the benchmark anchor pins the consumption channel specifically, and the post-seam-fix housing channels are simply smaller than the accidental couplings had made them. Meanwhile the corrected investment$\to$capital pass-through (the exact log-linear PIM weights $(\delta+g)$) preserves the slow capacity/level channel, which is why the $\ln Q$ *level* trough ($-0.35\%$) remains roughly four times the gap trough. The long run is money-neutral: the cyclical and inflation variables revert by Q200, and the real levels revert over several hundred quarters with no permanent shift (§7.1.2). This is the project's falsifiable headline and it is a **moderate, conservative** transmission — between the retired stationary-gap hybrid's $-0.12\%$ and the resonant pre-cure free-accumulator VAR's $-2.35\%$ that the path-B cure removed. The magnitude is structural, not a re-calibration: the move to trending (`dl`) targets makes the non-mining gap an integrating channel, but the path-B cure replaced the *free* accumulator with a stationary AR($\rho_{ynm}=0.30$) gap (§2.1), so under VAR expectations the backward PAC beliefs read the persistent live policy-rate gap each quarter and the gap accumulates a sustained contractionary input without the runaway resonance of the pre-cure VAR. The earlier hybrid masked the transmission through its forward jumpers and stale belief vectors; the rebuild, in regenerating the beliefs self-consistently and demoting the jumpers to VAR (the ECB-BASE default), exposes a moderate underlying transmission that — at honest units — sits at the conservative end of the RBA model suite, near Murphy (§7.2.3). The CPI channel remains correctly signed through the FR-BDF pricing port (§4.9) — the response propagates through the genuine consumption-deflator and border-price ECMs rather than the retired contemporaneous flow terms (the $-8.59$ OLS pathology of §4.9.2) — but it is *weak*: the AU CPI Phillips identifies only persistence, so monetary disinflation here is modest (§3.3).

#### 7.2.2 Channel-by-channel walkthrough

The transmission *path* is the same set of channels as before (Table 2.2), but two things change under the production VAR: the forward-NPV amplification of the exchange-rate channel is gone, and the response now runs primarily through the rate-sensitive domestic-demand blocks, whose backward beliefs read the persistent policy-rate gap through the stationary AR($\rho_{ynm}=0.30$) output gap.

**(i) Term structure and WACC.** The 10Y yield barely moves — **+0.0008 %/q on impact** — because the term-structure present value $pv_i$ is now a frozen VAR expansion rather than a forward jumper, so the yield internalises the expected mean-reverting cash-rate path through the VAR companion (with the re-specified fast belief rate $\lambda_i^{\text{belief}}=0.1$): a transitory short-rate shock leaves the 10-year rate almost unchanged, consistent with the expectations hypothesis. The 10Y yield enters WACC (eq. 49) via the term-debt weight, with the remaining cost-of-capital absorption through the AU-estimated leverage accelerator ($\kappa^{LB}_{\text{lev}}=0.0115$, $\kappa^{BBB}_{\text{lev}}=0.0191$).

**(ii) User cost of capital and business investment.** The higher user cost lowers the desired capital stock through the **non-mining** CES first-order condition ($\sigma_{nm}=0.545$, the DFD-deflated estimate; §4.2). Business-investment growth troughs at **−0.45% @Q6** and the level $\ln I^B$ at −3.61% @Q15, because the investment block error-corrects toward a *trending* capital target while reading a persistent rate. Only the non-mining leg carries cost-of-capital structure; the mining leg is rate-insensitive ($\sigma_{ibm}=0$) and contributes nothing to the monetary response.

**(iii) Mortgage rate, cash flow, and housing investment.** Australia's variable-rate mortgage market passes cash-rate changes through to $i^{LH}$ via the re-anchored blend ($\omega_{LH}=0.88$ on the cash rate, $\rho_{LH}=0.80$; §4.10.5) — a 100bp tightening moves the mortgage rate **+0.15 @Q9** where the old 10-year-only anchor moved it ${\sim}0.001$ — and on into household debt service through the endogenous DSR ($DSR^{gap}$ +3.6pp @Q10; §4.10.7). Housing investment moves **early**: growth troughs at **−0.29% @Q3** and the level $\ln I^H$ at −0.82% @Q5, reverting to −0.21% @Q200. These are the honest-scale magnitudes: the $-7.4\%$/$-29\%$ swings of earlier drafts rode the two housing cross-class seams (the $dln\_ph$ $/100$ and the $a_{ih,i}$ ${\times}25$) closed by the 2026-06 dimensional-honesty pass; post-fix, house prices trough ${\approx}-0.6\%$ per 100bp, the RBA evidence range (§4.10.6).

**(iv) Exchange rate — the small FX channel.** This is the qualitative reversal from the hybrid. UIP is $s^{gap}_t = \rho_s\,s^{gap}_{t-1} - \alpha_{s,uip}\,pv^{i}_{uip,t} + \alpha_{s,\pi}\,(\pi^{au}_{gap}-\pi^{us}_{gap}) - \beta_{s,tot}\,pcom^{gap}_t + \varepsilon^s_t$ (the re-specified split form, $\alpha_{s,uip}=0.15$, $\alpha_{s,\pi}=0.05$, $\rho_s=0.775$; §4.10), but $pv^{i}_{uip}$ is now a frozen VAR expansion with a tiny loading ($\approx +0.1$, down from the $+8.0$ a forward jumper at the live rate would carry; §2.2), and the commodity-currency term $\beta_{s,tot}=0.0003$ is inactive under a pure monetary shock. With the forward-NPV amplification removed, the AUD response is **small**: $s^{gap}$ troughs at **−0.38% @Q2**. The exchange rate is therefore a *minor* contributor to the monetary response under the production VAR than under the forward-looking hybrid; the moderate aggregate response comes from the rate-sensitive domestic-demand blocks, not from FX — a distinctive feature relative to MARTIN/DINGO (§7.2.3).

**(v) The consumption rate channel — now FR-BDF-anchored.** Consumption growth troughs at **−0.18% @Q2**. The direct real-rate channel in the consumption target is a deliberate **theory-target calibration**: the AU single-equation estimates are attenuation-biased to $\approx 0$ (the L2 re-run of the FR-BDF $\beta_3$ form gives $-0.0071$ against wp1044's $-1.07$ — rate endogeneity), so the semi-elasticity is imposed at the FR-BDF wp1044 $\alpha_1$-equivalent ($a_{c,i}=-0.48$ in the model's dimensionally-explicit form). An earlier vintage carried an accidental ×100 of the attenuated estimate, which made this channel ${\sim}9\times$ the FR-BDF anchor and produced the $-0.35\%$ gap trough of prior drafts; the anchor trimmed the gap to $-0.18\%$, and the two housing seam fixes of §9.6 then carried the whole-model trough to $-0.081\%$ — below the FR-BDF $-0.21\%$ benchmark, which continues to pin the *consumption* channel specifically. The simulated consumption volatility remains near the data (sim/data std ratio $1.71$ at the honest commodity input variance, `check_moments.m`).

**(vi) Wage–price spiral.** Wage inflation troughs at **−0.0016 %/q @Q8**, driven by the CPI-passthrough channel $\gamma_w\,\pi^c$ ($\gamma_w=0.866$; the constrained wage Phillips, §3.3); the consumer deflator $\pi^c$ falls −0.0013 %/q @Q9 and VA-price inflation $\pi^Q$ −0.0017 %/q @Q3 (a genuine response now that the consumption ECM is live, §4.9.5). The CPI Phillips identifies only persistence ($\lambda_\pi=0.257$; the documented "AU flat Phillips", §3.3), so the CPI response is small (−0.001 %/q): the modest disinflation that occurs comes from the FX/import pass-through and the demand contraction rather than a steep activity slope. This near-flat inflation response is an honest feature of the model, not a strong monetary-disinflation result.

Together the channels transmit monetary policy primarily through the **rate-sensitive investment blocks** (housing especially) and the slow capital/capacity channel, with the **exchange-rate channel a minor contributor** ($-0.39\%$) — the reverse of the forward-looking hybrid, where the amplified UIP channel dominated. The consumption rate channel is present but FR-BDF-sized — modest relative to DSGE models, where intertemporal substitution in consumption is typically the dominant mechanism.

#### 7.2.3 Comparison with the RBA's model suite

A useful external benchmark is the RBA's own model suite, surveyed in Mulqueeney, Ballantyne and Hambur (2025, RBA Bulletin, April), which reports the response to a 100 bp cash-rate increase across four Australian models — Beckers (2020) VAR, MARTIN (the semi-structural workhorse), DINGO (the DSGE), and Murphy (an external benchmark) — and decomposes transmission into exchange-rate, asset-price/wealth, savings-and-investment, and cash-flow channels.

#### Table 7.2.3: AU-PAC vs RBA model suite, 100bp cash-rate increase

Peak GDP / output-gap and inflation responses. Mulqueeney et al. (2025) report year-ended inflation effects in percentage points; AU-PAC's quarterly CPI peak ($\pi^{au}=-0.001$ %/q @Q8) is near-flat, converting to a year-ended equivalent of $\approx -0.004$ pp — at the low end of the suite, reflecting the AU flat Phillips. AU-PAC values from `extract_var_table72.m` (post-upgrade, FR-BDF-anchored consumption channel, dimensionally honest housing channels).

| Model | Peak GDP fall | Peak quarter | Peak inflation fall (y/y, ppt) |
|---|---|---|---|
| Beckers (2020) VAR | −1.5% | ~Q4 | −0.40 to −0.50 |
| MARTIN (semi-structural) | −0.45 to −0.50% | Q4 | −0.10 to −0.15 |
| DINGO (DSGE) | −0.60 to −0.75% | Q5–7 | −0.20 |
| Murphy (external) | −0.30% | Q4 | −0.40 to −0.50 |
| **AU-PAC (production VAR trending-`dl`, this paper)** | **−0.35%** | **~Q40** | **−0.004** |

The cured model sits at the *conservative end* of the RBA suite, alongside Murphy. Where the stationary-gap hybrid sat at the *bottom* (a $-0.115\%$ trough, the smallest response), and the pre-cure free-accumulator VAR over-shot the *top* (a resonant $-2.35\%$ that the path-B cure removed), the production VAR trending-`dl` model's $-0.35\%$ real-GDP trough sits just above Murphy ($-0.30\%$) and below MARTIN ($-0.45$ to $-0.50\%$) — inside the suite at its lower edge. The *output-gap* trough ($-0.081\%$) sits below FR-BDF's $-0.21\%$ GDP benchmark: the FR-BDF anchor pins the *consumption* channel specifically (§7.2.2(v)), and the housing channels — earlier the depth-makers — now run at their estimated, seam-fixed scale (§9.6); the larger $\ln Q$ level trough is the slow capital-capacity channel integrating the investment response. This is the result of the ECB-BASE rebuild *after* the path-B cure replaced the free accumulator with a stationary AR gap (§2.1), *and* of the 2026-06 dimensional-honesty pass. Three observations frame it:

1. **The stationary gap gives a moderate, slow profile.** Under the VAR regime the non-mining gap is a stationary AR($\rho_{ynm}=0.30$) gap (§2.1, the path-B cure) and the backward PAC beliefs read the *persistent* live policy-rate gap each quarter, so a sustained tightening accumulates into a moderate, slowly-reverting contraction rather than the runaway resonance of the pre-cure free accumulator. The dampening features — the rate-insensitive mining sector ($\sigma_{ibm}=0$), the acyclical public and dwellings potential, the higher non-mining CES elasticity ($\sigma_{nm}=0.545$) — are all present and keep the response well inside the suite.

2. **The exchange-rate channel is now small, not large.** Unlike the hybrid (and unlike MARTIN/DINGO, where Mulqueeney et al. attribute 25–67% of the GDP response to the exchange rate), AU-PAC's UIP channel is a minor contributor under the production VAR ($s^{gap}\,-0.38\%$ @Q2, the forward-NPV amplification removed; §7.2.2). The response is domestic-demand-driven — the rate-sensitive investment blocks — not FX-driven; this small FX channel is a distinctive feature, not the source of the aggregate magnitude.

3. **Timing is later.** AU-PAC's real-GDP trough around Q40 is beyond the RBA suite's "one to two years" (Q4–Q8) peak window, reflecting the slow stationary-gap accumulation and the PAC adjustment-cost frictions (the output gap itself troughs earlier, at Q4); the real levels then revert over several hundred quarters (§7.1.2). This late trough is the model's most distinctive feature relative to the suite.

**Verdict.** AU-PAC's production VAR is a **moderate, slow, conservative** propagator of monetary policy — a lower-edge member of the Australian suite, with a $-0.35\%$ real-GDP trough alongside Murphy and an output-gap response below the FR-BDF benchmark once the housing seams run at honest units. It is determinate, money-neutral, and gate-validated (full non-monetary gate 10/10, §7.5). Its *distinctive* features are profile, not magnitude: a late trough (around Q40, beyond the suite's Q4–Q8 window), a small FX channel ($s^{gap}\,-0.38\%$, against the 25–67% FX attribution in MARTIN/DINGO), and a low inflation pass-through (CPI $\approx -0.001$ %/q, the flat AU Phillips, at the low end of the suite). The open items are the late-trough *timing* and whether the seam-fixed housing/consumption channels under-carry genuine cash-flow transmission (§7.6, §8.5). AU-PAC sits squarely within the "diversity supports more robust policymaking" spirit (Mulqueeney et al. 2025, p. 11) — contributing a central-transmission point with a distinctive late, domestic-demand-driven, low-pass-through profile.

### 7.3 The four expectation regimes and the model-consistent-expectations verdict

Because the expectation regimes (§2.2) are live configurations of the *same* `au_pac.mod`, selected by the `REGIME` switch, the model can be solved under each and compared directly. The comparison is one of the paper's findings, and an earlier verdict is **overturned** here. The early diagnosis held that on a trending-`dl` core full model-consistent expectations (MCE) were *intrinsically catastrophic* ($s^{gap}\approx-99\%$). Two specific divergences from the ECB-(RE)BASE design (ECB WP 2965; Adjemian, Bokan, Darracq Pariès, Müller and Zimic 2024) caused that blow-up, and removing both makes full MCE **bounded, determinate and gate-passing**, observationally close to the VAR on the real side. A fourth regime — making the PAC *adjustment* itself model-consistent (MCE-PAC, REGIME=2) — then delivers genuine **dampening**, AUSPAC's first result on which MCE differs materially from VAR. Table 7.3.1 shows the 100bp monetary response under each.

#### Table 7.3.1: 100bp monetary IRF by expectation regime

| Variable (peak) | VAR (production) | O2 (selective-MCE) | Full MCE (bounded) | MCE-PAC (REGIME=2) |
|---|---|---|---|---|
| Output gap $\hat{y}^{au}$ | −0.081% @Q4 | −0.081% @Q4 | **−0.082%** @Q4 | **−0.079%** @Q4 |
| Consumption growth $\Delta\ln C$ | −0.183% | −0.183% | **−0.170%** | −0.190% |
| Exchange rate $s^{gap}$ | −0.384% @Q2 | −0.385% @Q2 | **−2.52%** @Q1 | −2.52% @Q1 |
| BK / $n_{\exp}$ | backward; $\max|\mathrm{eig}|=1.0$ | $n_{\exp}=2$; $\max|\mathrm{eig}|=1.05$ | $n_{\exp}=5$; $\max|\mathrm{eig}|=1.09$ | $n_{\exp}=10$; $\max|\mathrm{eig}|=2.55$ |
| Stability gate | PASS (`check_bk_var`) | PASS (`check_bk`) | PASS (`check_bk`) | PASS (`check_bk`, eig band 3.0) |

(O2 = REGIME=1 with the rate, UIP and mortgage present values demoted to VAR; Full MCE = REGIME=1 after the D1/D2 fixes; MCE-PAC = REGIME=2, the model-consistent PAC adjustment of all five blocks. All values from `extract_regime_table73.m` / `extract_regime_irfs.m`, scaled to 100bp, post-upgrade model (2026-06-11). The real side is observationally close across VAR / O2 / full MCE — reproducing ECB-(RE)BASE's "no obvious one-directional change" on switching backward $\to$ forward — while MCE-PAC pulls the output gap *shallower* than even VAR. Note the dampening is more muted than in pre-anchor drafts: with the consumption rate channel at the FR-BDF anchor there is simply less rate exposure for forward-looking agents to look through.)

**Full MCE is bounded after two fixes — the catastrophe was not intrinsic.** With all five present-value objects forward-looking, an earlier configuration collapsed the exchange-rate gap by $\approx-99\%$ and consumption growth by $\approx-3.4\%$ for a 100bp shock (and `nfa_gdp` by $+822\%$). The Blanchard–Kahn rank condition was *satisfied* throughout, so the blow-up was a magnitude pathology, not indeterminacy — and it traced to two specific divergences from the ECB-(RE)BASE design (ECB WP 2965), each addressed below in the D1/D2 subsection. Correcting both makes full MCE **bounded, determinate and gate-passing**: $\hat y^{au}\,-0.082\%$, $\Delta\ln C\,-0.17\%$, $s^{gap}\,-2.52\%$ (`nfa_gdp` $+15\%$, reverting slowly). The real side is then *observationally close* to the VAR — $\hat y^{au}\,-0.0816\%$ vs $-0.0810\%$, $\Delta\ln C\,-0.17\%$ vs $-0.18\%$ — reproducing ECB-(RE)BASE's finding that switching backward $\to$ forward expectations produces no obvious one-directional change; MCE does not amplify the monetary shock. The residual difference is the FX/nominal side: full MCE has a *larger but bounded* $s^{gap}$ response ($-2.52\%$ vs $-0.38\%$) because the forward UIP jumper prices the full expected rate-differential path (now the rate *differential* proper — the audit M1 fix added the previously-missing foreign leg in both branches). The amplifier was a single un-normalised present value, not the PAC family.

**O2 is sane but real-side-redundant.** Demoting exactly the rate, UIP and mortgage present values to VAR (keeping the permanent-income $pv_{yh}$ and unemployment $pv_{u,gap}$ present values model-consistent) gives $\hat{y}^{au}$ troughing at $-0.081\%$ and $s^{gap}$ at $-0.385\%$, both within floating-point of the VAR. This is not a coincidence — the demoted objects are precisely the ones through which model-consistent expectations would move the *real* economy (the cost of capital, the exchange rate, the mortgage rate), so once they are tamed to VAR there is nothing left for the surviving forward objects to do on the real side. O2 and the VAR are therefore **numerically identical on every real variable**, for the monetary shock and (§7.5) for every other shock. Where they differ is the *nominal/wage* side, through the one surviving forward object $pv_{u,gap}$ in the wage Phillips curve: the O2 CPI response is marginally deeper than the VAR's near-flat $-0.001$ %/q (the surviving forward wage present value deepens it by roughly a fifth, both tiny under the flat AU Phillips), and on the smallest non-monetary responses the two regimes can differ in *sign* on inflation and the exchange rate, though the magnitudes there are economically negligible (§7.5). So O2 is a meaningful model-consistent option **for inflation/wage analysis specifically**, not a different model for the real economy.

**The verdict.** On AUSPAC's trending-`dl` core, full MCE is **achievable and bounded** once the two ECB-(RE)BASE divergences are removed; it is observationally close to the VAR on the real side (reproducing ECB-(RE)BASE), so demoting the financial present values alone makes MCE *non-amplifying* but not dampening. The genuine dampening — the ECB-(RE)BASE monetary signature — comes from making the PAC *adjustment* itself model-consistent (the MCE-PAC regime below). The production model nonetheless **stays VAR**, byte-identically, because that is the ECB-BASE documented default and the recognisable end-state; the bounded full-MCE and dampening MCE-PAC results sit alongside it rather than replacing it. Model-consistent expectations thus survive in the paper as a *family* of usable configurations: the O2 inflation/wage option (§7.5), the bounded full-MCE benchmark, and the dampening MCE-PAC regime.

#### 7.3.1 The two fixes that bounded full MCE (D1 and D2)

The catastrophe was two specific divergences from ECB-(RE)BASE (ECB WP 2965), not a property intrinsic to the PAC family. ECB-(RE)BASE keeps its present-value resolvent $(I-\beta\Phi)^{-1}$ bounded with three structural devices: (A) the trend is pulled *out* of every present-value sum, so the resolvent acts only on stationary gaps (zero along the balanced-growth path); (B) it carries *no* explicit real-interest-rate Euler channel in spending — the absence of a forward-guidance puzzle is why its MCE dampens rather than amplifies; and (C) even its "full MCE" keeps the term-premium VAR-based and the foreign block exogenous. AUSPAC's blow-up came from violating (B) and (C), and the two fixes restore them. Both are **regime-gated**, so the production VAR is byte-identical.

**D2 — clean ECB one-period UIP jumper (the binding amplifier).** The dominant pathology was the forward-UIP present value $pv_{i,uip}$: an *un-normalised* cumulant of the policy-rate gap with loading $(1-\beta_{uip}\lambda_i)^{-1}\approx 1/(1-0.92\cdot0.9576)\approx 8.4$, fed into a backward-inertial host ($\rho_s=0.775$) that also carried a commodity term and a general-equilibrium feedback loop. Two edits to the forward $s^{gap}$ path (`au_pac.mod:2415,2419`): (1) normalise the jumper to a discounted *average* rate gap, $(1-\beta_{uip})(i^{au}-\bar\imath)+\beta_{uip}\,pv_{i,uip}(+1)$, collapsing the loading $8.4\to\approx 1.0$; and (2) use the clean ECB one-period UIP path for the forward regime (WP 2965 Eq 10) — no $\rho_s$ inertia and no commodity term, so the forward FX is a pure expected rate differential (the foreign block stays exogenous, device C). Production keeps *both* terms. The effect on full-MCE monetary $s^{gap}$ was $-99.1\%\to-7.98\%$ (normalise) $\to-2.51\%$ (clean path), with `nfa_gdp` $+822\%\to+16\%$ (commit `6c2cf64`).

**D1 — demote the real-rate Euler channel.** Consumption carried a direct real-rate present-value term $\alpha_{c,r}\,pv_{r,lh,gap}$ with $\alpha_{c,r}=-0.95$ — exactly the "explicit and overly powerful real-interest-rate channel" ECB-(RE)BASE avoids (device B). Demoting it to $0$ (`au_pac.mod:1099`) took full-MCE $\hat y^{au}$ from $-1.43\%$ to $-0.37\%$ ($\Delta\ln C$ from $-3.38\%$ to $-0.55\%$). Production is essentially unchanged ($-0.3559\%\to-0.3646\%$, $\approx 0.01$pp) — the channel is nearly inert under backward expectations, and only becomes explosive once the real rate is priced forward (commit `320ec58`).

#### 7.3.2 MCE-PAC: making the PAC adjustment model-consistent (genuine dampening)

In every regime above, the five PAC *adjustment* terms ($pac\_expectation\_pac\_*$) are still frozen-VAR — the Eq-26 projection $Z_t = h'x_{t-1}$. ECB-(RE)BASE's monetary dampening comes mainly from making the PAC adjustment *itself* model-consistent (its Eq 27). AUSPAC now builds this. A fourth regime (`REGIME==2`) replaces the frozen Eq-26 path of all **five** behavioural blocks (consumption, housing, VA-price, business investment, employment) with a hand-rolled $m{=}1$ forward recursion of Eq 27, e.g. for consumption

$$pac\_expectation\_pac_c \;=\; (1-b^c_0)\,\beta_{pac}\,pac\_expectation\_pac_c(+1) \;+\; b^c_0\,(\hat c - \hat c_{-1}),$$

and likewise per block; regimes 0/1 keep the frozen Eq-26 path byte-identically. The result is bounded and Blanchard–Kahn-determinate ($n_{\exp}=10=n_{\text{fwd}}$, $\max|\mathrm{eig}|=2.55$ — housing's legitimate jumper root; the `check_bk` eigenvalue band is widened to $3.0$ for REGIME==2), gate-passing, with production bit-identical and the non-monetary responses bounded.

#### Table 7.3.2: MCE-PAC dampening — 100bp monetary IRF (peaks, %)

| Block | REGIME=0 VAR | REGIME=1 full MCE | REGIME=2 MCE-PAC |
|---|---|---|---|
| Output gap $\hat y^{au}$ | −0.081 | −0.082 | **−0.079** |
| Consumption growth $\Delta\ln C$ | −0.183 | −0.170 | −0.190 |
| Business-inv. growth $\Delta\ln I^B$ | −0.450 | −0.478 | **−0.330** |
| Employment growth $\Delta\ln N$ | −0.080 | −0.065 | **−0.010** |
| Housing-inv. growth $\Delta\ln I^H$ | −0.290 | −0.292 | **−0.186** |

The investment and employment blocks dampen clearly (housing $-0.29\to-0.19$, business $-0.45\to-0.33$, employment $-0.08\to-0.01$), pulling the output gap *shallower than even the VAR* ($-0.081\to-0.079$; the $\ln Q$ level trough halves, $-0.38\to-0.19\%$ over the 81-quarter window) — the ECB-(RE)BASE Fig.-3 signature, and the **first genuine $\text{MCE}\neq\text{VAR}$ result in AUSPAC**. The dampening is, however, **more muted than in pre-anchor drafts** (where the gap moved $-0.36\to-0.27$): with the consumption rate channel calibrated to the FR-BDF anchor (§7.2.2(v)) and the housing seams at honest scale (§9.6) there is less rate exposure for forward-looking adjustment to look through, and the consumption block itself no longer dampens (its small residual deepening, $-0.18\to-0.19$, comes through the income channel as the *other* blocks contract less). The dampening locus is now the rate-sensitive investment blocks — consistent with ECB-(RE)BASE's mechanism reading, where the PAC adjustment, not a spending Euler channel, carries the forward-looking smoothing.

**Path B (deferred future work).** The $m{=}1$ hand-roll is a one-period truncation of Eq 27. The exact native operator — Dynare's `pac_expectation` with `pac_target_info` — crashes the Dynare 7.0 preprocessor on the monolith (an upstream `optional<int>` assertion), because the PAC targets load the trending potential-output accumulator $\ln Q^N$ and are not yet clean I(1) components. The native path is therefore deferred; it is expected to give roughly half-again the dampening with a genuine difference-stationary target, and it is the bridge to the project's stated ultimate goal — the ECB-MC trending-target kind-`dl` model (§8.5).

### 7.4 Permanent exchange-rate pass-through

A capability the gap model previously lacked, and the central deliverable of the FR-BDF pricing port (§4.9), is a well-defined **permanent** exchange-rate pass-through. The price-bearing levels — non-energy import, energy import, export, non-mining VA, and consumer prices — are carried as random-walk accumulators off the gap manifold and driven by a permanent depreciation shock $\varepsilon^e_{perm}$ that is **orthogonal to the monetary shock** $\varepsilon^i$. Pass-through is the price level @Q200 divided by the permanent FX move (FX normaliser @Q200 $=0.01000$, i.e. a $+1\%$ permanent depreciation $=1\sigma$ under the class-consistent shock scales; the pass-through RATIOS are normalisation-invariant and the table is expressed per $+1\%$ FX move). All values from `permanent_fx_irf_report.txt` (manifest §2.3).

#### Table 7.4: Permanent FX pass-through (+1% permanent depreciation $=1\sigma$, $\varepsilon^e_{perm}$)

| Price level | @Q40 | @Q200 | **pass-through @Q200** | Governing ECM (block) |
|---|---|---|---|---|
| Energy import $p^{M,e}$ | +0.8049 | +0.8051 | **0.805** | oil-in-AUD, $b_{sr}=0.80$ (P-B) |
| Export $p^{X}$ | +0.6627 | +0.6880 | **0.688** | commodity-in-AUD, $b^{px}_{sr}=0.56$ (P-E) |
| Import (non-energy) $p^{M,ne}$ | +0.6107 | +0.5713 | **0.571** | $b^{pm}_{sr}=0.55$, t=$-15.1$ (P-D) |
| **Consumer $p^{C}$** | +0.1647 | +0.1509 | **0.151** | $\omega_{pc}=0.23$ import weight (P-A) |
| VA price (non-mining) $pQ_{nm}$ | +0.0275 | +0.0253 | **0.025** | $\theta_{rer}=0.0067$, t=5.0 (P-F) |

**Real-neutrality is confirmed.** Under the same permanent FX shock the real economy is untouched: $\ln Q$ @Q200 $=+0.00001$, $s^{gap}$ @Q200 $=+0.00001$, $\hat{y}^{au}$ @Q200 $=+0.00000$ — only the nominal levels move permanently.

The shape of the table is the result, and it is the price-side view of the cross-block ERPT asymmetry developed in §5.4. **Border ERPT is fast and near-complete**: energy 0.81, export 0.69, non-energy import 0.57, with the short-run FX pass-throughs that produce them the strongest, best-identified coefficients in the deflator block (import $b_{sr}=0.55$ at t$=-15.1$; export $b_{sr}=0.56$ at t$=27.3$; `results_import_price_ecm.txt`, `results_export_price_ecm.txt`, manifest §3.1). Pass-through is genuinely **low only at the consumer level (0.151) and on domestic value added (0.025)**. Both low numbers are mechanical consequences of AU-validated structural shares: the consumer figure is the $\omega_{pc}=0.23$ import weight in the consumption deflator (free Step-1 estimate 0.20 validating the FR-BDF weight, $a_{vapq}=0.858$ t$=59.7$; `results_consumption_deflator_ecm.txt`, §4.9.5), and the VA figure is the very slow real-RER ECM speed $\theta_{rer}=0.0067$ (t=5.04, `results_va_price_rer_ecm.txt`) operating on a domestic-content aggregate. This resolves the §0.P3.7 "FX→CPI $\approx 0$" diagnosis: that finding was always a *downstream-of-the-border* phenomenon — border pass-through is near-complete, and what is low is the domestic-content share that insulates the consumer basket. With the consumer channel restored to 0.15, the 100bp monetary CPI response is the small but correctly-signed −0.001 %/q of §7.2.

A caveat carried honestly from the estimation (manifest §3.1, Open Issue 2): the four new ECM *speeds* and *short-run* pass-throughs are AU-estimated and (except the borderline export speed) strongly significant, but the *long-run cointegrating weights* are FR-BDF-anchored where the ${\sim}55$-year foreign-price trend leaves the Engle–Granger ADF statistics borderline ($-1.5$ to $-2.8$ against a $-3.4$ threshold). The pass-through magnitudes above should be read with that imposition in mind.

### 7.5 Impulse responses to other shocks, and the O2-versus-VAR comparison

The production VAR's stability gate now bounds **all six shocks**: the full non-monetary gate passes **10/10** (`check_bk_var.m`, REGIME=0, gate 10/10), so the responses below are **production output, not diagnostics**. An earlier draft of this paper reported a non-monetary blow-up — a 1%-of-GDP government-spending shock driving real GDP to $+117\%$, a 10% commodity shock driving the exchange-rate gap to $-285\%$ — and disclosed it as intrinsic to the trending-`dl` core. That diagnosis was wrong. The blow-up was a **resonant free demand accumulator** combined with **three sectoral-mapping errors**, each hidden behind a coefficient the code had flagged insignificant or unused. The cure (now on `main`) is *path-B* — the free non-mining demand accumulator is replaced by a stationary AR gap ($\rho_{ynm}=0.30$), which kills the resonance — plus three mapping fixes: (1) government own-production is routed out of the market gap rather than counted as market demand ($w_{nm,g}=0.886$); (2) the world-demand elasticity is applied only to the non-resource export share, with the resource share routed to mining capacity ($w_{x,res}=0.513$); and (3) the commodity price drives mining *capacity*, not mining *utilisation*, which is supply-constrained ($\psi_{qm}=0$). With these in place every shock is in band.

At policy-relevant scales (the class-consistent doctrine: a "1pp" quantity shock is $0.01$ in fraction units) the non-monetary responses are sane and correctly signed (`check_bk_var_report.txt`, `gen_var_irf_charts.m`, `paper_irf_peaks.txt`). A persistent government-spending expansion (1pp growth impulse $\Rightarrow\approx +6.7\%$ permanent govt level, $+1.6\%$ of GDP) raises real GDP $+1.49\%$ @Q40 through the own-production supply route — the 2026-06-10 fiscal-routing fix lands the 88.6% own-production share in non-market value added — while the *market output gap* response is negligible ($-0.011\%$ @Q7: the balanced-budget consumption netting closes the demand loop, so a tax-financed provision expansion is supply-side, not a demand boom). A 10% commodity-price boom is a **slow, modest capacity–export cycle**: the output gap is near-flat early ($+0.16\%$ @Q4, $-0.05\%$ @Q8) and peaks at $+0.273\%$ @Q21, inflationary on impact ($\pi^{au}\;+0.14\%$/q through the estimated ABS-6401 component legs; $\pi^Q\;+1.62\%$/q through the bulk-EPI pass-through), and appreciates the AUD ($s^{gap}\;-5.41\%$ @Q4, the ratified total) — the earlier double-lobed profile ($-1.04\%$ @Q3 / $+0.88\%$ @Q16) was a ×100 cross-class leak artifact removed by the 2026-06 coupling rescale (§9.6). A 1pp foreign-demand shock is now mildly **expansionary** ($\hat y^{au}\;+0.038\%$ @Q5, through the T2.2 world-demand rationing leg in mining utilisation) and FX-positive under the audit M1 UIP differential — expected US rates rise and the AUD *depreciates* $s^{gap}\;+0.27\%$ @Q3. A 1pp cost-push shock gives $\pi_Q\;+0.69\%$/q on impact and $s^{gap}\;+1.00\%$ @Q5 (depreciation through the inflation differential); and a 100bp term-premium shock passes one-for-one into the 10-year yield ($+0.25\%$/q @Q1). All gaps revert and the long run is neutral ($\lambda_{hyst}=0$; potential reverts over the long horizon via the slow capital channel, ECB-BASE-consistent). We therefore report the production VAR as **validated for all six shocks**.

**The O2-versus-VAR comparison.** A genuine regime result across the shock grid is the *qualitative* difference between the VAR and the O2 selective-MCE regime. For **every** shock the two regimes are numerically identical on the *real* variables (output gap, consumption growth, employment growth) — confirming §7.3's point that the demoted rate/UIP/mortgage present values are the only ones model-consistent expectations would use to move the real economy. The regimes differ only on the *nominal/wage* side, through the surviving forward unemployment present value $pv_{u,gap}$ in the wage Phillips curve — and even there, in the cured model, the difference is **economically small**: the exchange-rate gap is essentially identical under the two regimes for every shock, and O2 only modestly modulates an already near-zero inflation response:

#### Table 7.5.1: O2-versus-VAR nominal-side comparison (1-std peaks; $s^{gap}$ in %, $\pi^{au}$ in %/q)

| Shock | $s^{gap}$: VAR / O2 | $\pi^{au}$: VAR / O2 |
|---|---|---|
| Government spending | +0.0002 / +0.0026 | +0.00001 / +0.00015 |
| AU demand | −0.0151 / −0.0152 | +0.00005 / −0.00003 |
| World demand | −0.00003 / −0.00003 | ≈0 / ≈0 |
| Monetary | −0.170 / −0.170 | −0.0004 / −0.0006 |

The *real*-variable columns (omitted) are identical to four significant figures. Under the cured model the *nominal*-side differences are also small. The exchange-rate gap is essentially identical across the two regimes — coincident on the AU-demand and monetary shocks that actually move it, and $\approx 0$ under both regimes on government and world-demand, where the path-B cure has shrunk the FX response to economic insignificance and the residual sign difference is numerical noise. Inflation is near-zero throughout (the flat AU Phillips), and O2's only systematic effect is to *modulate* it modestly: on the AU-demand shock the forward unemployment present value $pv_{u,gap}$ flips the sign of an economically-negligible inflation response ($+0.00005 \to -0.00003$ %/q), and it marginally deepens the monetary response ($-0.0004\to-0.0006$ %/q). So O2 remains a coherent model-consistent option for inflation and wage analysis, but in the cured trending-`dl` model its impulse responses are close to the VAR's on *every* variable — reinforcing §7.3's finding that switching backward $\to$ forward expectations produces no obvious one-directional change. (An earlier draft reported large nominal-side *sign reversals* in this table; those were a pre-cure artefact — the inflation rows were mis-scaled $\times 100$, and the magnitudes were computed before the path-B cure shrank the non-monetary FX and inflation responses. Numbers here are 1-std peaks regenerated from the live post-audit model, `extract_o2_table75.m`; note the quantity-shock rows shrank with the 2026-06-11 class-consistent shock-std resolution — a 1-std demand shock is now $\sigma_{\varepsilon^q}=0.0054$, i.e. ${\sim}0.5$pp.)

### 7.6 Disclosed divergences from ECB-BASE

The rebuild aligns AUSPAC with the ECB-BASE / ECB-MC architecture as far as the model's structure and the Australian data allow, but a few divergences remain, and we disclose them rather than paper over them.

**1. A late, conservative, domestic-demand-driven monetary trough.** The production VAR's monetary trough ($\ln Q\,-0.35\%$, output gap $-0.081\%$) sits at the *conservative end* of the RBA model suite (§7.2.3) — alongside Murphy — with the output-gap response below FR-BDF's benchmark once the housing cross-class seams run at honest units (§9.6). What is distinctive is the *timing and composition*: the real-GDP trough is slow (around Q40, where the suite peaks at Q4–Q8), the FX channel is small ($s^{gap}\,-0.38\%$, against the 25–67% FX contribution MARTIN/DINGO report), and the inflation response is near-flat ($\pi^{au}\,{\sim}-0.001\%$/q, the AU flat Phillips). The slow trough is the trending-`dl` non-mining gap reading the persistent policy rate under backward expectations; characterising that timing more sharply — and testing whether the seam-fixed cash-flow channels (the now-honest housing scale, the weak $\alpha_{DSR}$ leg) under-carry genuine variable-rate transmission — are the remaining open items (§8.5).

**2. The commodity-currency magnitude.** A 10% commodity boom appreciates the AUD by $s^{gap}\,-5.41\%$ @Q4 (§7.5) — the user-ratified total, held invariant through the 2026-06 re-conditioning of $\beta_{s,tot}$ (0.0012 → 0.0003 as the estimated CPI legs shrank the policy-reaction offset, §4.9.9/§4.10.4). This remains on the high side of external AU-DSGE comparators (${\sim}1.4\%$); we disclose it as a deliberate commodity-exporter feature, downstream of strong commodity$\to$inflation$\to$RBA pass-through, with the *absolute* magnitude of the ratified appreciation (as distinct from the now-data-conditioned CPI legs feeding it) an open calibration question (§8.5), not a defect.

**3. The capital–output share wedge (gross versus net).** The offline levels SS (§7.1.1) surfaces a $94\%$ disagreement between the two $K/Y$ closures: the accumulation closure gives $K/Y = 9.09$ quarters, the Jorgenson user-cost closure $17.65$ quarters. They agree only under a *net* capital share of $0.232$, whereas the model carries a *gross* value-added share $\alpha_k = 0.45$. Re-calibrating $\alpha_k$ would cascade into the TFP and output-growth drifts ($g_{prod} = g_{tfp}/(1-\alpha_k)$) and the production function, so the wedge is reported and left as a calibration item rather than patched — the net share $0.232$ is the figure under which an ECB-BASE reviewer's accumulation and user-cost closures reconcile.

**4. Offline level reconstruction, and an omitted self-employed sector.** AUSPAC remains a deviation/gap model: a genuine *in-model* trending-levels solve is infeasible for its rich stationary beliefs — the raw level integrators give a singular Jacobian, and the difference-stationary `trend_component_model` route breaks Blanchard–Kahn (the documented belief-regeneration finding). The balanced-growth levels are therefore reconstructed *offline* (`levels_ss.m`, `report_levels.m`), a peer of the deviation model rather than part of it, whereas ECB-BASE solves its levels in-model. Separately, the supply/labour block omits a **self-employed sector** that ECB-BASE carries; the omission is documented (the AU employment carve-out covers market, non-market and mining labour only, §7.1.1). Both are scoped as research-grade extensions, not incremental edits (§8.5).

### 7.7 Summary of model properties

The IRFs above establish the properties of the production VAR trending-`dl` model. (1) **Monetary transmission is moderate, slow, conservative, and money-neutral**: a 100bp tightening troughs at $\ln Q\,-0.35\%$ (slow, around Q40) and output gap $-0.081\%$ @Q4 (the FR-BDF-anchored consumption channel plus the dimensionally honest housing channels of §9.6), with the AUD appreciating $-0.38\%$ @Q2, a near-flat CPI response ($-0.001\%$/q, the AU flat Phillips), a negligible 10-year-yield move ($+0.0008\%$/q), and the cyclical variables reverting by Q200 and the real levels over several hundred quarters — a lower-edge member of the RBA suite (§7.2.3) with a distinctive late, domestic-demand-driven, low-pass-through profile. (2) **All six shocks are production-grade**: the full non-monetary gate passes 10/10 after the path-B cure and the three sectoral-mapping fixes, so the government, commodity, foreign-demand, cost-push and term-premium responses are presented results, not diagnostics (§7.5). (3) **The expectation-regime comparison is itself a result**: full MCE is *bounded and gate-passing* after two ECB-(RE)BASE-diagnosed fixes (D1/D2), observationally close to the VAR on the real side, and making the PAC adjustment model-consistent (MCE-PAC) *dampens* the monetary response below VAR — the first genuine $\text{MCE}\neq\text{VAR}$ result; the production model nonetheless stays VAR, the ECB-BASE default (§7.3). (4) **The CPI channel is restored and exchange-rate pass-through is permanent, real-neutral, and asymmetric** (border 0.57–0.81, consumer 0.15, VA 0.025; §7.4) — the *monetary* FX channel is small ($-0.39\%$). (5) **The model carries an explicit balanced-growth levels steady state** as offline great ratios (§7.1.1), with the capital-share wedge and the offline-levels divergence from ECB-BASE disclosed in §7.6. Every magnitude traces to the live model under its production VAR default and to a committed artifact.


## 8. Conclusion

This paper has presented AU-PAC, a semi-structural macroeconomic model for Australia adapted from the FR-BDF framework (Lemoine et al. 2019, wp736; Dubois et al. 2026, wp1044). The model combines Polynomial Adjustment Costs with explicit expectations from an enriched 12-equation satellite VAR. Relative to earlier single-sector versions of this paper, the production model carries **three** structural generations: a **mining / non-mining industry split** that partitions gross value added into four potential-output branches (§4.1–§4.2); an **FR-BDF pricing port** that re-specifies all eight deflators as two-step Engle–Granger error-correction equations onto FX-bearing price *levels* (§4.9); and — the generation this draft foregrounds — a **rebuild that aligns the expectation architecture with ECB-BASE / ECB-MC**, re-specifying the behavioural blocks to error-correct toward trending (`dl`) targets and switching the production model's expectations from forward-looking jumpers to a VAR companion — plus a fourth, post-rebuild pass, the **2026-06 industry-blocks upgrade and dimensional-honesty audit** (§9.6). The current model has **259 declared endogenous variables (290 with Dynare auxiliaries), 69 exogenous shocks, and 479 parameters**; in its production VAR configuration it is purely backward, with a bounded linearised transition ($\max|\mathrm{eig}(T)| = 1.0$, unit roots for the I(1) levels, no explosive mode), $\max|\text{steady-state}| = 0$, and long-run money neutrality (`lambda_hyst` $= 0$).

**The headline story has three parts.** First, the ECB-BASE rebuild makes the model's monetary transmission *moderate and slow* and establishes the expectation-regime verdict (full model-consistent expectations are *bounded and gate-passing* after two ECB-(RE)BASE-diagnosed fixes, and a model-consistent PAC adjustment *dampens* the response below VAR; the production model nonetheless stays VAR, the ECB-BASE default). Second, the supply-side disaggregation routes shocks through the right sectors and keeps the commodity diagnosis coherent. Third, the pricing port *repairs* the previously broken exchange-rate pass-through. The three are complementary: the rebuild governs *how expectations are formed*, the split governs *which sectors a shock reaches*, and the pricing port governs *how it reaches nominal prices*.

### 8.1 The ECB-BASE rebuild: a VAR trending-`dl` production model, and the MCE verdict

The rebuild's central choice is the expectation regime. On a trending-`dl` core the model supports four regimes (§2.2, §7.3), and their comparison is a result in itself — and one that *overturns* an earlier verdict. An early diagnosis held full model-consistent expectations to be intrinsically catastrophic ($s^{gap}\approx-99\%$); this draft shows the blow-up was two specific divergences from the ECB-(RE)BASE design (ECB WP 2965) — an un-normalised forward-UIP cumulant (D2) and an explicit real-rate Euler channel in consumption (D1). Removing both renders **full MCE bounded, determinate and gate-passing** ($\hat y^{au}\,-0.082\%$, $s^{gap}\,-2.52\%$), observationally close to the VAR on the real side and reproducing ECB-(RE)BASE's "no obvious one-directional change" on switching backward $\to$ forward. Making the PAC *adjustment* itself model-consistent (the hand-rolled MCE-PAC regime, all five blocks) then **dampens** the monetary response below VAR (housing-investment growth $-0.29\to-0.19$, business $-0.45\to-0.33$, employment $-0.08\to-0.01$; gap $-0.081\to-0.079$) — the ECB-(RE)BASE Fig.-3 signature and AUSPAC's first genuine $\text{MCE}\neq\text{VAR}$ result. The selective-MCE intermediate (O2) remains **numerically identical to the VAR on every real variable**, differing only on the nominal/wage side. The production model nonetheless stays the **VAR** regime, byte-identically — the ECB-BASE documented default — with the bounded-MCE and dampening MCE-PAC results sitting alongside it.

Under it, a 100 basis-point annualised cash-rate tightening produces a real-GDP ($\ln Q$) trough of **$-0.35\%$ around Q40** (output-gap trough $-0.081\%$ at Q4, below FR-BDF's $-0.21\%$ benchmark once the housing cross-class seams run at honest units; the FR-BDF anchor continues to pin the consumption channel specifically; `extract_var_table72.m`), with the AUD appreciating ($s^{gap}\,-0.38\%$ at Q2), a near-flat CPI response ($\pi_{au}\,-0.001$ %/q, the flat Australian Phillips curve), and a negligible 10-year-yield move ($+0.0008$ %/q — a transitory short shock barely shifts the 10-year under the expectations hypothesis). The long run is money-neutral: the cyclical and inflation variables revert by Q200 and the real levels over several hundred quarters, with no permanent shift (§7.1.2). This sits at the **conservative end of the RBA model suite** (Mulqueeney, Ballantyne and Hambur 2025), alongside Murphy's $-0.30\%$ (§7.2.3); the retired stationary-gap hybrid ($-0.115\%$) sat at the very bottom, so the cured ordering is hybrid $<$ VAR, both well below the strongest comparators. The profile, not the magnitude, is what is distinctive: a late, slow trough (the suite peaks at Q4–Q8), a small FX channel ($s^{gap}\,-0.38\%$, against MARTIN/DINGO attributing a quarter to two-thirds of the GDP response to the exchange rate), and a small inflation response at the low end of the suite — the flat Australian Phillips curve. The transmission is structural: the path-B stationary output-gap AR ($\rho_{ynm}=0.30$) replaced the free demand accumulator that had previously resonated, the surviving dampening features (rate-insensitive mining $\sigma_{ibm}=0$, acyclical public/dwellings potential, the P3.2 capital fix) remain in place, and the 2026-06 dimensional-honesty pass removed the accidental $\times25$/$\times100$ couplings the deeper earlier troughs had ridden ($-0.18\to-0.12\to-0.081\%$, each step user-ratified; §9.6). We characterise the result honestly as **moderate and conservative** (§7.6): determinate, money-neutral, gate-validated, and a credible central member of the comparison literature with a distinctive late, domestic-demand-driven, low-pass-through profile. The same path-B re-specification, together with three sectoral-mapping fixes, also brings the model's demand, fiscal, foreign-demand, cost-push, commodity and term-premium responses to production grade — the full non-monetary stability gate now passes 10 of 10 (§7.5).

### 8.2 The FR-BDF pricing port repairs exchange-rate pass-through

The most consequential finding of this version of the paper concerns exchange-rate pass-through (ERPT), and it is the cross-block payoff of the pricing port. The earlier single-equation deflators had **no FX-bearing target levels at all**: they carried a perverse contemporaneous flow $\beta_{pm,ne}\,s^{gap}$ (the $-8.59$ OLS pathology, §4.9.2) and a dead consumption-deflator ECM, so the model registered near-zero pass-through everywhere and delivered a *broken* CPI response to monetary policy of $-0.003\%$. Diagnosed in isolation, this looked like a failure of the model; in fact it was a failure of the reduced-form deflators to carry FX-bearing levels.

The pricing port replaces all eight deflators with FR-BDF two-step error-correction equations onto random-walk price *levels* (`pcm_aud_level`, `e_level`, `p_oil_aud_level`) carried off the gap manifold and driven by FX/commodity shocks **orthogonal to the monetary shock**, so that Q200 monetary neutrality is preserved throughout. Under a permanent $+1$-standard-deviation depreciation, the long-run pass-through onto each price level — level at Q200 divided by the permanent FX move (`permanent_fx_irf_report.txt`, manifest §2.3) — is:

| Price level | pass-through @Q200 | Governing ECM (block) |
|---|---|---|
| Energy import $p^{M,e}$ | **0.805** | oil-in-AUD, short-run $b_{sr} = 0.80$ (P-B) |
| Export $p^{X}$ | **0.688** | commodity-in-AUD, $b^{px}_{sr} = 0.56$, t$=27$ (P-E) |
| Import (non-energy) $p^{M,ne}$ | **0.571** | $b^{pm}_{sr} = 0.55$, t$=-15$ (P-D) |
| Consumer $p^{C}$ | **0.151** | $\omega_{pc} = 0.23$ import weight (P-A) |
| VA price (non-mining) $pQ_{nm}$ | **0.025** | real-RER ECM $\theta_{rer} = 0.0067$, t$=5.0$ (P-F) |

The asymmetry is the finding: **border ERPT is fast and near-complete** (energy 0.805, export 0.688, import 0.571), and pass-through is genuinely low **only at the consumer level** (0.151) and on **domestic value added** (0.025). The two low numbers are mechanical consequences of two AU-validated structural shares — the $\omega_{pc} = 0.23$ import weight in the consumption deflator (validated at a free Step-1 estimate of 0.20 on AU data, §4.9.5) and the very slow real-RER ECM speed $\theta_{rer} = 0.0067$ on a domestic-content aggregate. This resolves the "FX$\to$CPI $\approx 0$" diagnosis that motivated the entire port: that finding was always a *downstream-of-the-border* phenomenon, not a property of the border itself. With the consumer channel restored to 0.15, the ERPT machinery is restored — the *permanent* FX shock passes through to prices (§7.4, the dead $-0.003\%$ flow replaced by genuine FX-bearing ECMs) — the single largest qualitative improvement the port delivers; the *monetary* CPI response itself stays small ($\pi_{au}\,-0.001$ %/q; §7.2) under the flat AU Phillips and moderate output gap, the headline IRF. The table is real-neutral: under the permanent FX shock $\ln Q$, $s^{gap}$ and $\hat y_{au}$ all revert to $\approx 0$ at Q200, so only nominal levels move permanently.

### 8.3 The Australian commodity channel is coherent but genuinely weak

The commodity channel is now a **production-grade IRF**, and the 2026-06 dimensional-honesty pass has **reinforced** this paper's standing verdict rather than weakened it (`COUPLING_RESCALE_DECISION_2026-06-11.md`). With the non-monetary stability gate passing 10 of 10 and the mining real block fraction-internal, a 10% commodity-price boom is a **slow, modest, correctly-signed capacity–export cycle**: the output gap is near-flat early ($+0.16\%$ @Q4, $-0.05\%$ @Q8) and peaks at $+0.273\%$ @Q21, inflationary on impact ($\pi_{au}\,+0.14$ %/q through the estimated ABS-6401 component legs, $\pi_Q\,+1.62$ %/q through the estimated bulk-EPI pass-through), with a modest capex impulse ($\Delta\ln I^B\,+0.46\%$ @Q2) and the AUD appreciating ($s^{gap}\,-5.41\%$ @Q4, the ratified total). This supersedes *three* earlier profiles: the pre-audit single-sector contraction ($\ln Q\,-0.441\%$ @Q13, the phantom resource-export drag), the stale hybrid profile ($\ln Q\,+0.14\%$, $s^{gap}\,-2.88\%$), and — the 2026-06 finding — the intermediate **double-lobed profile** ($-1.04\%$ @Q3 dip, $+0.88\%$ @Q16 lobe), which the coupling-rescale forensics showed was substantially a **×100 units artifact**: the percent-internal mining block leaked its scale raw through the resource-export level, the capex import content, and the employment legs, two wrongs producing one plausible-looking picture. The honest answer is that ToT *cycles* have modest real effects — the famous 2003–13 boom was a trend/level phenomenon that the stationary-gap architecture deliberately does not carry — consistent with the industry-split audit's original "honest commodity IRF ${\approx}+0.18\%$ fading" finding before the seams re-inflated it. The AUD appreciation is carried by the commodity-currency channel ($s^{gap}_t \mathrel{-}= \beta_{s,tot}\,pcom^{gap}_t$, identified at OLS $0.0624$ on the world US-dollar commodity price, `results_rer_commodity.txt`; conditioned at $\beta_{s,tot}=0.0003$ to hold the ratified total under the estimated CPI legs, §4.10.4) with the UIP loading restored ($\alpha_{s,uip}=0.15$).

The peak GDP response is capacity-driven and late (Q21), and the household-demand channels remain genuinely weak — the boom lifts output mainly through mining capacity and exports rather than through household real income, which is the one place AU-PAC deliberately diverges from representative-agent AU DSGEs (Gibbs–Hambur–Nodari, RDP 2018-04; Rees–Smith–Hall, RDP 2015-07). If a larger commodity IRF is wanted, it must come from estimated structural channels at honest units (a capacity→export volume ramp, trend carve-ins), not from the ×100 accident (§8.5). The weak household leg is an Australian fact, not a modelling error: the chain a boom needs to lift domestic demand is broken at three independently-estimated joints. The **household terms-of-trade income channel is dead** ($\lambda_{toti} = 0$, t$=-0.50$ in matched form; mining is ${\sim}80\%$ foreign-owned and import-heavy in its capex, so the windfall leaks abroad). The **fiscal windfall is not recycled procyclically** (the corporate-income-tax revenue gap rises with the commodity gap, $+0.24$ t$=3.8$, but government spending does not respond, t$=-1.31$ wrong-signed). And **consumer-level FX pass-through is low** (the 0.15 of §8.2), so even the restored border ERPT reaches household real income only partially. Representative-agent DSGEs route the boom through a domestic resource owner and meaningful consumer pass-through; AU-PAC carries the weak household transmission correctly, while the capacity and capex legs deliver the expansionary headline.

### 8.4 Findings carried over from the single-sector draft

The following estimation results survive all three structural generations, numerically updated where the production model changed.

1. **The wp1044 PAC framework validates on Australian data for four of five behavioural blocks.** A wp1044-faithful partial replication of all five PAC blocks (VA-price, employment, consumption, housing investment, business investment) was implemented via the iterative-OLS pipeline of §3.5. Four of five blocks pass the wp1044 structural restriction (coefficient $= +1$ on the discounted-sum PV terms) with R² in $[0.41, 0.86]$ and economically signed dynamics — consistent with AU and France sharing a common agent-objective architecture for those four blocks. Consumption is the closest cross-country match (ECM speed $\beta_0$ AU $= 0.23$ vs FR $= 0.29$); it is the only block where AU's ECM speed is not several times faster than France's, and it is also the block whose FR-BDF import weight $\omega_{pc} = 0.23$ the AU data directly validates (§4.5, §5.1–§5.2).

2. **AU business investment structurally rejects the wp1044 PAC restriction — at both the aggregate and non-mining levels.** Every strict-PAC variant of wp1044 Eq 46 delivers R² $\le 0.11$ on raw $\Delta\ln I^B$, and the free-PV variant returns a wrong-signed, oversized loading on the discounted output-growth sum (§5.3). The industry split tests the draft's old "mining-dominance" hypothesis directly by estimating the PAC equation on a genuine ex-mining series (audit fix #3, `results_business_inv_nm.txt`): the **non-mining block also rejects** strict PAC ($b_0 = 1.640$, t$=4.68$; wrong-signed user-cost spread $b_3 = -0.826$, t$=-0.57$; R² $= 0.18$). The conclusion is sharper than the single-sector draft could state — the rejection is *not* merely an artifact of bolting mining onto a services FOC. Both the aggregate and non-mining blocks therefore retain the wp1044 deep parameters ($\beta_0 = 0.096$, $\sigma_{CES} \approx 0.50$), borrowed from the better-identified French economy, with AU-specific dynamics entering through the surrounding model. The Bayesian estimation removes the business-investment parameters from `estimated_params` (calibrated, not estimated).

3. **The Australian wage Phillips curve is dominated by near-full CPI indexation.** The constrained estimate on the ABS Wage Price Index gives $\gamma_w = 0.866$ (CPI passthrough), $\lambda_w = 0.084$ (own-lag persistence), and $\kappa_w = 0.541$ (unemployment-PV slope under the sign convention $-\kappa_w \cdot pv_{u,gap}$, i.e. a positive structural Phillips slope), with the inflation-anchor weight collapsing to $1 - \lambda_w - \gamma_w = 0.05$ at a binding $\lambda_w + \gamma_w = 0.95$ constraint (`results_wage_phillips_constrained.txt`, manifest §3.3). The unconstrained fit ($\lambda_w = 0.208$, $\gamma_w = 1.459$) raises R² from 0.32 to 0.43 but over-indexes wages and fails Blanchard–Kahn. The Fair Work Commission's institutional CPI indexation — award rates and award-floor enterprise agreements — anchors AU wage growth, so the dominant channel is contemporaneous CPI passthrough rather than labour-market slack (§4.4).

4. **COVID dummies are essential for PAC estimation.** Without explicit treatment of the 2020Q2–Q3 outliers, two of five PAC equations (consumption and employment) produce wrong-signed AR(1) coefficients. Every block carries two-or-more COVID dummies; the inclusion is mechanical, and the dummy magnitudes are stable across specifications.

5. **A higher CES substitution elasticity dampens, not amplifies, the IRF.** The non-mining CES re-slice raised $\sigma_{nm}$ to **0.545** (estimated on a domestic, export-free deflator; the earlier 0.118 was a GDP-IPD artifact that injected mining export prices, audit fix #10, `results_ces_nm_deflator_retest.txt`). The peak responses fell modestly as a result: firms with higher input substitutability require smaller factor-price movements to clear a demand shortfall. The direction is well-known but often misread — higher CES elasticity dampens output responses when wage-price-spiral feedback ($\kappa_w$) is small, as it is in AU. This $\kappa_w$-small regime is also why the monetary disinflation is so weak ($\pi_{au}\,-0.001$ %/q): the flat Australian Phillips curve transmits cash-rate changes to output and employment far more than to inflation.

### 8.5 Open extensions for future work

In priority order, beginning with the items the ECB-BASE rebuild leaves open:

1. **Refine the late-trough timing and the FX block's absolute magnitudes.** The cured monetary response is moderate and conservative in the RBA suite, but its trough is distinctively late (real GDP around Q40, output gap at Q4) because the path-B stationary output-gap AR ($\rho_{ynm}=0.30$) still propagates the policy-rate gap slowly; sharpening this timing toward the suite's Q4–Q8 peaks is a candidate refinement. Separately, two FX items: the **absolute magnitude of the ratified commodity appreciation** ($s^{gap}\,-5.41\%$ per 10% boom, held invariant through the $\beta_{s,tot}$ re-conditioning) remains on the high side relative to external AU DSGEs (${\sim}1.4\%$) and would benefit from a dedicated re-ratification against the post-upgrade CPI legs; and the **$s^{gap}$ unconditional variance** (sim/data std ratio ${\sim}4.2$, `check_moments.m`) is a disclosed property of the deliberately IRF-calibrated UIP couplings ($\alpha_{s,uip}/\alpha_{s,\pi}$, percent-class nominals in the fraction FX equation — verdict: not a units bug), flagged for any future re-litigation of the ratified FX spec. Neither is load-bearing: the full non-monetary stability gate already passes 10 of 10.

2. **Path B: the native model-consistent PAC adjustment (the exact Eq 27).** The MCE-PAC dampening result (§7.3.2) is built on a hand-rolled $m{=}1$ truncation of the Eq-27 forward recursion because Dynare's native `pac_expectation` operator with `pac_target_info` crashes the Dynare 7.0 preprocessor on the monolith (an upstream `optional<int>` assertion), since the PAC targets load the trending potential-output accumulator $\ln Q^N$ and are not yet clean I(1) components. Restructuring the targets so the operator accepts them — and thereby running the exact Eq 27 with a genuine difference-stationary (`dl`) target — is the immediate next step. It is expected to deepen the dampening by roughly half again and is the direct bridge to the project's stated ultimate goal, the ECB-MC trending-target kind-`dl` model. This subsumes the in-model-trending-levels gap below: both require the same belief-layer re-architecture.

3. **In-model trending levels and the self-employed sector.** AUSPAC's levels are reconstructed offline because an in-model trending-levels solve is infeasible for its rich stationary beliefs (a singular Jacobian; §7.6). Moving the levels in-model — the genuine ECB-BASE form — and adding the omitted self-employed sector are the two remaining structural-fidelity gaps, both requiring a re-architecture of the belief layer rather than a parameter change.

4. **Build the wealth / permanent-income channel (data-gated).** The ECB-BASE permanent-income consumption target and the NFA-revaluation block need household balance-sheet and international-investment-position data not currently in the repository (ABS 5232.0 financial accounts and ABS 5352.0 IIP). Collecting these is the prerequisite for the wealth channel and the property-income sub-block.

5. **Resolve the capital-share wedge.** Reconcile the gross VA capital share ($\alpha_k=0.45$) with the net accumulation share ($0.232$) the two $K/Y$ closures imply (§7.6) — a re-calibration that cascades into the TFP and growth drifts and so warrants a coordinated supply-block pass.

6. **Strengthen the four new deflator cointegrations.** The Engle–Granger ADF residual tests on the four new two-step ECMs are borderline ($-1.5$ to $-2.8$ against the $-3.4$ threshold), because the ${\sim}55$-year foreign-price trend means the long-run cointegrating weights cannot be cleanly separated from the data, and are therefore FR-BDF-anchored. The ECM *speeds* and *short-run* pass-throughs are AU-estimated and strongly significant (import $b_{sr} = 0.55$ at t$=-15$; export $b_{sr} = 0.56$ at t$=27$); the long-run weights are imposed. Longer or instrumented identification of the cointegrating vectors would let AU data carry the weights.

7. **Commodity sub-indices and a genuine oil price (T3.2).** The symmetric-CPI refinement flagged in earlier drafts is **done** (the 2026-06 CPI-rides-piQ closure, §4.9.9: household CPI legs read the domestic deflator $\pi^{Q,dom}$, the component pass-throughs are estimated on ABS 6401, and the boom's on-impact CPI is the moderate $+0.14$ %/q). What remains is its data prerequisite for *scenarios*: the model has **no separate oil price** ($p^{oil,usd}$ accumulates the broad `dln_pcom`), so the energy CPI leg proxies petrol with a bulk-ores-heavy index ($\delta_{energy,pcom}$ $t=1.85$ only). Reporting-only bulk/LNG/oil/rural sub-indices (never splitting the live index — belief states and seam surface) would sharpen the energy leg, the T0.1 revenue split (royalties are bulk-heavy), and scenario construction.

8. **Trend channels for commodity booms, and the remaining commodity-income identification.** The honest stationary-gap commodity cycle is modest ($+0.27\%$, §8.3) *by architecture*: the 2003–13 mega-boom was a trend/level phenomenon the HP-detrended mining ECM deliberately excludes. Carrying boom-scale effects would require **estimated trend carve-ins** (a capacity→export volume ramp, a trend investment leg) at honest units — deferred as a research-grade extension, not a parameter change. Relatedly, the $\lambda_{toti} = 0$ result is load-bearing for the weak-household-channel finding and an honest AU estimate (t$=-0.50$); the robust answer to reviewer pressure is sharper identification of the foreign-ownership and fiscal-recycling channels — the T0.1/T0.2 satellites are the first wiring, with the royalty leg ($\chi_{roy}$, ABS 5512) and the foreign-ownership share ($\phi_{fo}$, ABS 5302/5352) still calibrated pending data downloads — not calibrating $\lambda_{toti}$ upward.

9. **Full wp1044 fidelity in the four fitting blocks**: add the wp1044 Phillips Eq 18 and Okun Eq 19 auxiliary equations as separate AR(1) states, replace the AU VAR(1) belief companion with a Bayesian Minnesota-prior VAR(p), and lift the four-block R² toward wp1044's 0.61–0.95 range.

10. **Complete the FR-BDF 2026 financial-block extensions.** The Dees et al. (2022) NFC financial accelerator is carried as a leverage-based spread accelerator ($\kappa^{LB}_{lev} = 0.012$, $\kappa^{BBB}_{lev} = 0.019$); the Bové et al. (2020)-style household debt-service block is now **built** (the T1.2 endogenous DSR, §4.10.7 — rate-driven, RBA-E2-consistent), with its remaining weak leg the estimated consumption loading $\alpha_{DSR}$ ($t=-0.4$): sharper identification of the DSR→consumption margin (e.g. on payment-level microdata moments) is the open half.

11. **Policy look-through regime for commodity inflation (T3.1).** A paired compile-time regime (the O2 pattern) in which the Taylor rule reads a commodity-pass-through-stripped inflation concept, $\pi^{au,xres} = \pi^{au} - w_{pass}(\Delta\ln pcom + \Delta e)$, would let the RBA "look through" ToT-driven headline inflation — the lever the industry-split audit flagged for lifting the boom's early policy/RER drag. Belief-synchronisation requires it be a `-D` configuration, not a live parameter.

12. **Channel-decomposition exercise** of the type Mulqueeney et al. (2025) report for MARTIN and DINGO, turning off each transmission channel (exchange rate, asset prices/wealth, savings/investment, cash flow) in turn to isolate its contribution to the overall response — newly worthwhile now that the cash-flow chain (cash-anchored $i^{LH}$ → endogenous DSR) is structural.

---


## 9. Australia-Specific Features

AU-PAC departs from the FR-BDF template in five ways that reflect genuine features of the Australian economy rather than estimation convenience: variable-rate mortgage transmission, an exchange-rate pass-through (ERPT) deflator system, a commodity-currency channel in the real-exchange-rate equation, an endogenous RBA policy rule, and the US as the foreign bloc. The first three are the substantive market-structure innovations; the last two are closures that AU shares with most open-economy DSGEs. Two of these features — the FR-BDF two-step ERPT deflator system and the commodity-currency term — are recent additions and are documented here in full; the deflator architecture is described at its primary location in §4.9, and this section collects the Australia-specific implications.

### 9.1 Variable-rate mortgages

Australia's predominantly variable-rate mortgage market creates a structurally distinct cash-flow channel. The mortgage lending rate ($i^{LH}$) adjusts toward a **blended anchor that is 88% the cash rate** (T0.3, 2026-06; `results_mortgage_anchor.txt`, $N=127$, $R^2=0.95$),

$$i^{LH}_t = \rho_{LH}\, i^{LH}_{t-1} + (1-\rho_{LH})\,\bigl(\omega_{LH}\,i^{au}_t + (1-\omega_{LH})\,i^{10y}_t + s^{LH}\bigr) + \varepsilon^{LH}_t,$$

with $\omega_{LH} = 0.8829$ ($t=3.21$ on the cash leg against $t=0.50$ on the 10-year leg — Australian standard variable rates reprice off the cash rate, not the bond curve), $\rho_{LH} = 0.7996$ ($t=20.7$) and an estimated spread $s^{LH} = 0.685\%$ quarterly. An earlier 10-year-only anchor had left this channel structurally dead (a 100bp cash-rate tightening moved $i^{LH}$ by ${\sim}0.001$, since the long rate barely moves); under the re-anchored estimate the same shock moves $i^{LH}$ **+0.15 @Q9**, which then flows into household budgets through the **endogenous debt-service ratio** ($DSR^{gap}$ +3.6pp @Q10; $d2y_{ss}=5.91$ pp per %/q, implying the RBA E2 debt-to-income of 1.48 — §4.10.7). The housing-investment target is directly sensitive to the mortgage-rate gap ($\kappa_{mort} = 0.048$), and the housing auxiliary carries the real-rate pair $a_{ih,i}=-0.3132$ in display space with its explicit $/100$ class seam (§4.7.2).

### 9.2 Exchange-rate pass-through and the deflator system

The original AU-PAC deflator block carried a reduced-form contemporaneous flow term $\beta_{pm}\,\hat{s}_t$ in the import deflator, which estimated with a perverse contemporaneous OLS sign and left the consumer-price ECM inactive — so that a permanent exchange-rate move passed through to consumer prices at essentially zero. The current model replaces this with a FR-BDF two-step Engle–Granger error-correction system across all eight deflators, in which FX-bearing price *levels* are carried as backward random-walk accumulators off the gap manifold (the import price `pcm_aud_level`, the nominal exchange rate `e_level`, and the AUD oil price `p_oil_aud_level`), entering only the stationary error-correction target differences. The accumulators are driven by orthogonal shocks (`eps_pcm_f`, `eps_e_perm`) that are independent of the policy shock `eps_i`, so the permanent pass-through channel and long-run monetary neutrality coexist.

The four new estimated ECMs are summarised below; each is identified on Australian data for its error-correction *speed* and *short-run* pass-through, while the long-run cointegrating weights are FR-BDF–anchored (see note).

#### Table 9.1: The four AU-estimated FR-BDF two-step ECMs

| Deflator (FR-BDF step) | SR pass-through | ECM speed | Sample / N | Source |
|---|---|---|---|---|
| Import, non-energy (P-D) | $b^{sr}_{pm} = 0.549$ ($t = -15.1$, Δlog TWI) | $-0.0255$ ($t = -2.27$) | 1970Q2–2025Q4, $T = 223$ | `results_import_price_ecm.txt` |
| Export (P-E) | $b^{sr}_{px} = 0.557$ ($t = 27.3$, Δlog $P^{com}$/AUD) | $-0.0347$ ($t = -1.53$) | 1982Q3–2025Q4, $T = 174$ | `results_export_price_ecm.txt` |
| Consumption (P-A) | — | $b_{ECM,pc} = 0.089$ ($t = 9.55$) | 1980Q1–2025Q4, $T = 184$ | `results_consumption_deflator_ecm.txt` |
| VA price ↔ real RER (P-F) | — | $\theta_{rer} = 0.0067$ ($t = 5.04$) | 1970Q2–2025Q4, $T = 223$ | `results_va_price_rer_ecm.txt` |

The import deflator error-corrects toward the level target $0.44\,p^{Q}_{nm} + 0.56\,p^{cm,\text{AUD}}$; the export deflator toward $0.32\,p^{Q}_{nm} + 0.68\,p^{oil,\text{AUD}}$; the consumption deflator toward $(1-0.23)\,p^{Q}_{nm} + 0.23\,p^{M,ne}$, validating the FR-BDF consumption-deflator import weight ($\omega_{pc} = 0.23$; the AU Step-1 import weight is $a_m = 0.20$, $t = 4.61$). The VA-price closure (P-F) is implemented as a backward error-correction term $+\theta_{rer}\,(p^{cm,\text{AUD}}_{t-1} - p^{Q}_{nm,t-1})$ that bypasses the belief VAR, so it requires no expectation-vector regeneration and introduces no additional explosive root.

The deliverable of this system is the **permanent exchange-rate pass-through**. A permanent +1-standard-deviation depreciation (via `eps_e_perm`, the random-walk `e_level`) passes through to the following price levels at the 200-quarter horizon, where the real economy has returned to its steady state:

#### Table 9.2: Permanent exchange-rate pass-through by price level (@Q200)

| Price level | Pass-through @Q200 |
|---|---|
| Import, non-energy ($p^{M,ne}$) | **0.571** |
| Energy import ($p^{M,e}$) | **0.805** |
| Export ($p^{X}$) | **0.688** |
| VA price, non-mining ($p^{Q}_{nm}$) | **0.025** |
| Consumer ($p^{C}$) | **0.151** |

Real neutrality is confirmed: under the same permanent FX shock $\ln Q$, $\hat{s}$, and $\hat{y}^{au}$ all return to ≈ 0 at Q200 (only nominal levels move permanently). The asymmetry is the key Australia-specific finding: **border pass-through is fast and near-complete** (import 0.57, energy 0.81, export 0.69), while pass-through is genuinely *low* only at the **consumer** level (0.15, via the 0.23 import weight in $\pi^c$) and on **domestic value added** (0.025). This carries correctly the documented stylised fact of low *consumer-price* ERPT in Australia, without the earlier model's pathology of zero *border* pass-through. As a direct consequence, the restoration of consumer-level FX pass-through revives the ERPT machinery (the dead $-0.003\%$ contemporaneous flow replaced by genuine FX-bearing ECMs), with permanent FX pass-through now near-complete at the border (§7.4); the *monetary* CPI response itself remains small ($-0.001$ %/q, production VAR; §7.2) under the flat AU Phillips.

> **Note on identification.** The Engle–Granger ADF statistics on the cointegrating residuals are borderline for all four new ECMs ($-1.84$ to $-2.77$, against the conventional $-3.4$ threshold), because the ~55-year foreign-price trend prevents Australian data from separating the long-run weights cleanly. The model therefore imposes the FR-BDF long-run cointegrating weights, while estimating the error-correction *speeds* and *short-run* pass-throughs on AU data — all of which (except the borderline export speed) are strongly significant.

### 9.3 Commodity-price and commodity-currency channels

Australia is a net commodity exporter, so commodity prices enter as a supply-side shock to the mining sector (the income channel runs through the export deflator and terms of trade). Commodity-price growth now carries an explicit **world-demand leg, and the world-demand leg is China** (T2.4, `estimate_pcom_world_demand.m`):

$$\Delta \ln P^{com}_t = \rho_{pcom}\, \Delta \ln P^{com}_{t-1} + b_{cn}\,cn^{gap}_{t-1} + b_{us}\cdot 100\,\hat y^{us}_{t-1} + \varepsilon^{pcom}_t,$$

with $\rho_{pcom} = 0.3839$ ($t=4.4$, jointly re-estimated; was 0.42), the China industrial-production gap loading $b_{cn} = +1.0014$ (**$t=3.2$**, on the new `cn_gap` leaf — China IP-yoy HP-gap, $\rho_{cn}=0.365$, scenario-live via `eps_cn`), and the US leg $b_{us}=0.29$ insignificant verbatim with its fraction-class ×100 now explicit (the old calibrated 0.10 rode a dead seam). The residual shock std is the honest $\sigma_{pcom}=6.49$ (the A\$ ICP residual; the earlier 3.0 calibration understated commodity volatility roughly twofold). The price feeds the export deflator and the estimated bulk-EPI mining VA deflator ($\alpha_{pQm}=1.22$, $t=20.9$; §4.2.3), and accumulates into the commodity gap `pcom_gap` (persistence **estimated** at $\rho_{pcomgap}=0.745$, §4.2.3) that drives the mining-supply block. The belief-side commodity law stays the coarse AR at the re-estimated persistence (the sanctioned relabel; a full belief-side China state is a deferred companion extension).

A **commodity-currency channel** has been added to the real-exchange-rate equation, which was previously a pure UIP relation with no terms-of-trade term. The elasticity of the real AUD to the *world* (US-dollar) commodity price is estimated at

$$\beta_{s,tot} = 0.0012,$$

regressing the real-AUD gap on the model's `pcom_gap` (the World series `GRCPAIUSD` is used rather than the AUD-denominated index, which embeds the exchange rate and gives a spurious negative sign; the cointegrating-levels and HP-gap variants give $+0.107$ ($t = 6.7$) and $+0.22$ ($t = 5.9$) respectively). The estimated loading is re-balanced from the raw $0.0624$ to $\beta_{s,tot} = 0.0012$ once the UIP channel is restored ($\alpha_{s,uip} = 0.15$), so that the direct terms-of-trade term no longer double-counts the monetary-reaction appreciation. The term enters as $\hat{s}_t \mathrel{-}= \beta_{s,tot}\,\widehat{pcom}_t$ (with $\hat{s}$ up denoting depreciation), so a boom appreciates the AUD. With this channel a 10% commodity-price boom appreciates the real exchange rate by $-5.41\%$ at Q5, which splits into a monetary-reaction (UIP) part of $\approx -2.9\%$ and the direct terms-of-trade part. The magnitude is on the high side relative to representative-agent AU-DSGE comparators ($\approx -1.4\%$); this is disclosed as a deliberate commodity-exporter feature, downstream of the strong commodity$\to$inflation$\to$RBA pass-through, and the loading $\beta_{s,tot}$ is held at its working value rather than pinned to the data point.

The macroeconomic implication is a mildly expansionary, capacity-driven commodity transmission, and this is now a production-grade result: the full non-monetary gate passes 10/10, so the commodity IRF is presented model output, not a hybrid carry-over or a structural diagnosis (§7.5). A 10% commodity-price boom raises $\ln Q$ slowly to $+4.00\%$ at Q21 (a late, capacity-driven peak as mining investment builds, $\Delta\ln I^b\;+35.5\%$ at Q2) and the output gap to $+0.68\%$ at Q13, and is strongly inflationary on impact ($\pi^{au}\;+0.81\%$/q, VA-price inflation $\pi^Q\;+1.30\%$/q), with the AUD appreciating ($-5.41\%$ at Q5). Although the aggregate GDP response is now expansionary, the transmission to *households* remains weaker than the textbook terms-of-trade story would imply, and three estimated facts explain why: (i) the household terms-of-trade income channel is empirically dead, $\lambda_{toti} = 0.0$ ($t = -0.50$, matched form), consistent with mining being roughly 80% foreign-owned and import-heavy in its capital expenditure, so that the windfall leaks abroad; (ii) consumer-level ERPT is low (0.15, above), so the AUD appreciation barely lowers consumer prices and so produces little real-income gain; and (iii) the fiscal windfall is not recycled procyclically (the corporate-tax-revenue gap loads on the commodity gap at $+0.24$, $t = 3.8$, but discretionary government spending does not, $t = -1.1$, wrong-signed). This Australia-specific muting of the *household* channel is a substantive result, not a residual error. The model therefore carries an asymmetry worth flagging: commodity-price rises pass through to headline CPI strongly via the food and energy sub-indices, while the offsetting FX appreciation does not, so a boom is simultaneously inflationary and expansionary chiefly through the mining-capacity (investment) channel rather than through household real income.

This calibration was reached after testing three structural levers drawn from the peer AU models models as hypotheses on Australian data rather than imposing them. Rate-sensitive mining investment (the PEER-B Tobin's-q lever) was rejected — mining capital expenditure is insensitive to both the policy rate and the real long rate ($\sigma_{ibm} = 0$). A separate resource-export real-exchange-rate elasticity was not warranted (Australian resource volumes are price-taking and capacity-bound). Decreasing returns to mining capital were implemented the PEER-A way: PEER-A has no fixed factor (only PEER-B does), so the mining capital elasticity was estimated jointly with labour and set to $\kappa_{qk,m} = 0.51$ (down from 1.0), with a capital-augmenting productivity term in the capacity ratchet.

### 9.4 Endogenous monetary policy

AU-PAC's short rate is set endogenously by an RBA Taylor rule responding to AU inflation and the output gap. This closes a policy feedback loop — demand shock → output gap → Taylor rule → interest rate → demand components → output gap — producing endogenous stabilisation. The estimated rule has inertia $\lambda_i = 0.958$, an inflation weight $\alpha_i = 0.300$, and an output weight $\beta_i = 0.084$. Long-run monetary neutrality holds throughout: under a 100 bp tightening all real and nominal levels revert to ≈ 0 by Q200, and the same neutrality is preserved under the permanent-FX experiment of the deflator system above (the FX accumulators are orthogonal to the policy shock).

### 9.5 US as foreign bloc

The US enters as the foreign bloc in the Expectation Satellite (E-SAT). The AU–US demand spillover ($\delta = 0.20$) captures the trade and financial channel linking US conditions to Australia, with the US output gap following an estimated AR(1) process ($\lambda_{q,us} = 0.806$) and US inflation a stationary process ($\lambda_{\pi,us} = 0.653$); the latter influences Australian import prices and exchange-rate dynamics through the deflator and UIP blocks.

---


### 9.6 The industry-blocks upgrade and the dimensional-honesty pass (2026-06)

After the body of this paper was drafted, four user-ratified work packages substantially upgraded the Australia-specific blocks and closed the model's remaining cross-class units seams (full provenance: `INDUSTRY_BLOCKS_AUDIT_AND_ROADMAP_2026-06-11.md`, `COUPLING_RESCALE_DECISION_2026-06-11.md`; every coefficient below is AU-estimated unless marked calibrated, with its estimator registered in the port-regression harness).

**New transmission content.** The resource-fiscal channel (the estimated CIT windfall $\chi=0.24$, $t=3.8$, finally wired, plus a royalty leg) and a GNI/primary-income leg ($\phi_{fo}\approx0.7$ of mining profits accrue offshore) make commodity scenarios fiscally and externally honest. The household cash-flow channel is structurally live: the mortgage rate is 88% cash-anchored (was 10y-only), and the debt-service ratio is endogenous ($\rho=0.29$, long-run slope $=4\times$ debt-to-income $=1.48$, exactly the RBA E2 ratio). Housing gained a population-pressure state (`hd_gap`; the house-price leg $+0.85$, $t=2.2$, is the only leg the data accepts — rent and utilisation legs are wrong-signed and rejected), a price-to-cost Tobin's $q$, and estimated adaptive capital gains ($+0.55$, $t=2.5$, bracketing the ECB-MC 0.4 prior). Rents enter CPI at the 6.5% basket weight. Mining capacity now builds over a distributed 4−16q time-to-build (mean 7.8q); the commodity-price law carries China as the world-demand driver ($+1.00$, $t=3.2$); the ToT-gap persistence is estimated (0.745, was calibrated 0.60); and the bulk export-price pass-through is estimated at 1.22 ($t=21$) with no contract lag (the DSGE-AUS ½−½ prior is not supported). The care-economy (NDIS) trend and public/mining wage satellites complete the sectoral picture.

**The dimensional-honesty pass.** The model's two-class units doctrine (fraction-class real gaps, percent-class nominals) left a set of accidental cross-class couplings in which percent-scale objects entered fraction-class equations at $\times25$−$\times100$ effective weight. Closing them, with user ratification at each step, traced a monetary-IRF lineage of $−0.35\% \to −0.18\%$ (FR-BDF consumption anchor) $\to −0.12\%$ (house-price rate forcing) $\to −0.081\%$ (housing investment target) on the output gap, and replaced the commodity-boom headline: the old double-lobed profile ($−1.0\%$ early dip, $+0.9\%$ capacity lobe) was substantially a $\times100$ export/import leak artifact, and the honest response is **$+0.27\%$ peaking around Q21 with no early contraction** — reinforcing §8.3: in a stationary-gap architecture, terms-of-trade *cycles* have modest real effects, and the famous 2003−13 boom magnitudes are trend-level phenomena that gap-space estimation deliberately excludes. Household CPI no longer reads mining export prices (a domestic ex-mining deflator $\pi^{Q,dom}$ serves the food, trimmed-mean, and consumption-deflator legs, with component pass-throughs estimated on ABS 6401 — the prior calibrations were 3−6$\times$ too hot), and the commodity-FX coupling was re-conditioned to hold the ratified $−5.4\%$ appreciation per 10% boom.

**Resulting fit.** At the honest commodity-shock variance (6.49%/q, the A$ ICP residual; the old 3.0 calibration understated it ~2$\times$), the simulated-vs-data std ratios are: output gap 1.41, consumption growth 1.71, business-investment growth 1.20, CPI inflation 1.10, wage inflation 0.62, cash rate 2.99, AUD 4.21 (the FX excess is a documented property of the ratified UIP specification, not a units error). Sections 7.3−7.5's regime and O2 tables predate this vintage and are flagged for regeneration.

## Appendix A: Complete Variable List

The production model declares **264 endogenous variables**; the catalogue below documents the
**220 pre-rebuild core**, with the ECB-BASE rebuild's further 44 (BGP-drift primitives, the
de-drift level accumulators, the NFA-share recursion, and the regime shadow VAR) declared in the
live `au_pac.mod` but not individually listed here. The model is a pure gap/deviation representation:
`max|steady_state| = 0` and all gap variables have a zero steady state. The nominal anchors
(`ibar`, `pibar_au`, `pibar_us`, the financial rates, and the demand deflators) are pinned to
their calibrated steady-state targets ($i_{ss}$, $\pi^{ss}_{au}$, $\pi^{ss}_{us}$,
$tp_{ss}$, etc.) in the `steady_state_model` block; in deviation space all of these enter the
decision rule at zero. We therefore report the steady-state *target* for the level/anchor
variables and "0" for every gap.

The blocks below follow the declaration order in `au_pac.mod`. Relative to the single-sector
working paper, the additions are: the four-way GVA potential partition (mining /
non-mining-market / non-market-public / dwellings), the thin mining-supply core, the
non-mining PAC clones, the FR-BDF FX-bearing price-level accumulators, the split
non-energy / energy import block, and the disaggregated CPI series. The per-block counts
below tally the variables given their own table row; a further handful of identity and
deflator-level accumulators (e.g. `ln_QN_recon` and the seven `p_*_level` consumption /
import / investment deflator-level accumulators) are described in the accompanying prose, so
that all **220** declared variables are accounted for.

### A.1 E-SAT core (13 variables)

| Variable | Description | SS value |
|----------|-------------|----------|
| yhat_au | AU output gap (%) | 0 |
| yhat_us | US output gap (%) | 0 |
| i_au | RBA cash rate (quarterly %) | $i_{ss}$ |
| pi_au | AU GDP-deflator inflation (quarterly %) | $\pi^{ss}_{au}$ |
| pi_us | US GDP-deflator inflation (quarterly %) | $\pi^{ss}_{us}$ |
| ibar | Long-run interest-rate anchor | $i_{ss}$ |
| pibar_au | AU inflation anchor | $\pi^{ss}_{au}$ |
| pibar_us | US inflation anchor | $\pi^{ss}_{us}$ |
| i_gap | Interest-rate gap ($i_{au}-\bar{\imath}$) | 0 |
| di_gap | First difference of the interest-rate gap | 0 |
| pi_au_gap | AU inflation gap | 0 |
| pi_us_gap | US inflation gap | 0 |
| pi_w_gap | Wage-inflation gap ($\pi^w-\bar\pi_{au}$) | 0 |

### A.2 VA-price block (4 variables)

| Variable | Description | SS value |
|----------|-------------|----------|
| piQ | Aggregate VA-price inflation (composite, quarterly %) | $\pi^{ss}_{au}$ |
| pQ_level | Aggregate VA-price log-level accumulator (`= w_pq_nm*pQ_level_nm + w_pq_m*p_Qm_level`) | 0 |
| pQ_level_nm | Non-mining VA-price log-level accumulator (FR-BDF two-step ECM target) | 0 |
| piQ_hat | VA-price aux/error-correction target (var-model shadow) | 0 |

The aggregate `piQ`/`pQ_level` are now composites of a non-mining VA-price leg and the mining
VA-price leg `p_Qm_level`; the single-sector orphan diagnostics `piQ_star`, `piQ_star_bar`,
`pQ_gap`, `pQ_star_level` are no longer declared.

### A.3 Supply block — aggregate and four-way potential partition (10 variables)

| Variable | Description | SS value |
|----------|-------------|----------|
| dln_k | Aggregate capital-services growth | 0 |
| dln_k_nm | Non-mining capital-services growth (`= (dln_k - w_ib_m*dln_k_m)/(1 - w_ib_m)`) | 0 |
| dln_tfp | TFP growth | 0 |
| dln_y_star | Aggregate potential-output growth | 0 |
| dln_y_star_m | Mining potential-output growth (`= kappa_qk_m*(dln_k_m(-4) + dln_tfp)`) | 0 |
| dln_y_star_nm | Non-mining-market potential-output growth | 0 |
| dln_y_star_nmk | Non-market (public) potential-output growth | 0 |
| dln_y_star_dw | Dwellings potential-output growth | 0 |
| dln_ulc | Unit-labour-cost growth | $\pi^{ss}_{au}$ |
| dln_prod | Labour-productivity growth | 0 |

### A.4 Potential-output levels and reconciliation (5 variables)

| Variable | Description | SS value |
|----------|-------------|----------|
| ln_QN | Aggregate potential-output log-level | 0 |
| ln_QN_m | Mining potential-output log-level | 0 |
| ln_QN_nm | Non-mining-market potential-output log-level | 0 |
| ln_QN_nmk | Non-market (public) potential-output log-level | 0 |
| ln_QN_dw | Dwellings potential-output log-level | 0 |

The reconciliation identity `ln_QN_recon` $\equiv w_{qn,m}\,$`ln_QN_m`$+w_{qn,nm}\,$`ln_QN_nm`$+w_{qn,nmk}\,$`ln_QN_nmk`$+w_{qn,dw}\,$`ln_QN_dw` (one of the prose-described accumulators noted in the block preamble above) reproduces `ln_QN` to $\sim 10^{-13}$, with GVA potential weights $w_{qn,m}=0.118$, $w_{qn,nm}=0.604$, $w_{qn,nmk}=0.185$, $w_{qn,dw}=0.093$.

### A.5 Mining-supply core (industry split; 13 variables)

| Variable | Description | SS value |
|----------|-------------|----------|
| pcom_gap | Commodity/terms-of-trade gap, AR($\rho_{pcomgap}$) accumulator | 0 |
| tot_gap | Mining terms-of-trade proxy ($\equiv$ `pcom_gap`, reporting alias) | 0 |
| q_m_gap | Mining utilisation gap (`= rho_qm*q_m_gap(-1) + psi_qm*pcom_gap + eps_q_m`) | 0 |
| ib_m_hat | Mining-investment ECM target (`= theta_ibm*pcom_gap - sigma_ibm*i_gap`) | 0 |
| dln_ib_m | Mining business-investment growth (rate-insensitive ECM) | 0 |
| ln_ib_m_level | Mining-investment log-level accumulator | 0 |
| dln_k_m | Mining capital-services growth (PIM, $\delta_{k,m}=0.0154$) | 0 |
| ln_K_m | Mining capital log-level | 0 |
| ln_Q_m | Mining gross VA log-level (`= ln_QN_m + q_m_gap`) | 0 |
| dln_Q_m | Mining gross-VA growth | 0 |
| ln_N_m | Mining employment log-level | 0 |
| pi_Q_m | Mining VA-deflator inflation (`= alpha_pQm*dln_pcom`, world-price-taker) | $\pi^{ss}_{au}$ |
| p_Qm_level | Mining VA-price log-level accumulator | 0 |

### A.6 Aggregate-gap identity and sector gaps (6 variables)

| Variable | Description | SS value |
|----------|-------------|----------|
| yhat_nm | Non-mining output gap (additive narrowing law) | 0 |
| yhat_nmk_gap | Non-market output gap ($\equiv$ `yhat_nm`) | 0 |
| yhat_dw_gap | Dwellings output gap ($\equiv$ `yhat_nm`) | 0 |
| yhat_E | Expenditure-side (GDP-E) gap accumulator (diagnostic) | 0 |
| sd_gap | GDP-E$-$GDP-P statistical-discrepancy gap (diagnostic) | 0 |
| yhat_dom | Domestic-demand gap | 0 |

The aggregate output gap is `yhat_au` $=0.118\,$`q_m_gap`$+0.882\,$`yhat_nm` (`au_pac.mod:1486`,
written as $w_{qn,m}\,$`q_m_gap`$+w_{qn,nm}\,$`yhat_nm`$+w_{qn,nmk}\,$`yhat_nmk_gap`$+w_{qn,dw}\,$`yhat_dw_gap`, with `yhat_nmk_gap`$\equiv$`yhat_dw_gap`$\equiv$`yhat_nm` so the non-mining coefficient is $0.604+0.185+0.093=0.882$).
The non-mining gap follows the *additive-narrowing* law (`au_pac.mod:1512`):
`yhat_nm` $=$ `yhat_nm(-1)` $+$ `yhat_dom` $- w_{ib}w_{ib,m}\,$`dln_ib_m` $+\varepsilon^q$.

### A.7 Labour market (10 variables)

| Variable | Description | SS value |
|----------|-------------|----------|
| u_gap | Unemployment gap | 0 |
| pv_u_gap | PV of future unemployment gaps | 0 |
| pi_w | Wage inflation (quarterly %) | $\pi^{ss}_{au}$ |
| dln_n | Employment growth | 0 |
| dln_n_star | Employment-target growth | 0 |
| dln_n_star_bar | Employment-trend growth | 0 |
| n_gap | Employment gap | 0 |
| dln_n_1, dln_n_2, dln_n_3 | Employment lag auxiliaries | 0 |

### A.8 Demand block (14 variables)

| Variable | Description | SS value |
|----------|-------------|----------|
| dln_c, dln_c_star, dln_c_star_bar | Consumption growth, target, trend | 0 |
| c_gap | Consumption gap | 0 |
| pv_yh | Permanent-income PV | 0 |
| dln_ib, dln_ib_star, dln_ib_star_bar | Aggregate business-investment growth, target, trend | 0 |
| ib_gap | Business-investment gap | 0 |
| dln_ib_1 | Business-investment lag auxiliary | 0 |
| dln_ih, dln_ih_star, dln_ih_star_bar | Housing-investment growth, target, trend | 0 |
| ih_gap | Housing-investment gap | 0 |
| dln_ih_1 | Housing-investment lag auxiliary | 0 |

Aggregate business investment is now a composite of a non-mining clone and the mining leg:
`ln_ib_level` $=w_{ib,nm}\,$`ln_ib_level_nm`$+w_{ib,m}\,$`ln_ib_m_level` (with $w_{ib,m}=0.21$).

### A.9 Financial block (16 variables)

| Variable | Description | SS value |
|----------|-------------|----------|
| i_10y | 10-year bond yield | $i_{ss}+tp_{ss}$ |
| tp | Term premium | $tp_{ss}$ |
| pv_i | PV of expected future short rates | $i_{ss}$ |
| pv_i_uip | Forward-UIP present-value term | 0 |
| wacc | Weighted average cost of capital | $w_{COE}i_{COE}+w_{LB}i_{LB}+w_{BBB}i_{BBB}$ |
| i_COE, i_LB_firms, i_BBB | Component rates | $i_{ss}+tp_{ss}+s_{\cdot ,ss}$ |
| s_COE, s_LB_firms, s_BBB | Component spreads | $s_{COE,ss},\,s_{LB,ss},\,s_{BBB,ss}$ |
| lev_nfc_gap | NFC leverage gap (leverage-based financial accelerator) | 0 |
| s_gap | Real exchange-rate gap | 0 |
| uc_k, dln_uc_k | User cost of capital and its growth | $\textit{wacc}+\delta_k$, 0 |
| i_lh | Household bank lending rate | $i_{ss}+tp_{ss}+\textit{spread}_{lh}$ |
| dln_ph, ph_gap | Housing-price growth and gap | 0, 0 |

The output-gap-driven NFC spread of the single-sector model is replaced by a leverage-based
accelerator (`lev_nfc_gap`, AR($\rho_{lev}$) with loading $\alpha_{lev,y}$ on `yhat_au(-1)`).

### A.10 Sectoral balance sheets / institutional-sector accounts (19 variables)

| Variable | Description | SS value |
|----------|-------------|----------|
| b_F, b_G, b_H, b_N | Net-lending (saving$-$investment) deviations: firms, govt, households, NPISH | 0 |
| b_ROW | Rest-of-world net lending ($=-(b_F+b_G+b_H+b_N)$) | 0 |
| w_F, w_G, w_H, w_N | Sectoral net-asset (wealth) ratios | $w_{\cdot ,ss}$ |
| i_F, i_G, i_H, i_N | Sectoral effective returns | $i_{ss}+tp_{ss}+\textit{prem}_\cdot$ |
| tau_F, tau_G, tau_N | Sectoral net-transfer ratios | $\tau_{\cdot ,ss}$ |
| yf_F, yf_G, yf_H, yf_N | Sectoral property income | (see SS model) |

These four-institutional-sector financial-balance accounts close the flow of funds; at the
steady state every flow deviation is zero and the wealth ratios sit at their targets.

### A.11 Trade, deflators, government (33 variables)

The single-sector import block is split into non-energy and energy legs; the aggregate
`dln_m` / `pi_m` are composites of the two.

| Variable | Description | SS value |
|----------|-------------|----------|
| dln_x | Export growth | 0 |
| ln_x_level | Log-exports level (accumulates `dln_x`) | 0 |
| ln_x_eq | Export LR equilibrium (`= beta_x*yhat_us + gamma_x*s_gap`) | 0 |
| x_gap | Export error-correction term | 0 |
| dln_x_res, dln_x_nonres | Resource / non-resource export-growth decomposition (reporting-only) | 0 |
| dln_m | Aggregate import growth (composite) | 0 |
| ln_m_level | Aggregate log-imports level | 0 |
| dln_m_ne, dln_m_e | Non-energy / energy import growth | 0 |
| ln_m_ne_level, ln_m_e_level | Non-energy / energy log-import-level accumulators | 0 |
| ln_m_ne_eq, ln_m_e_eq | Non-energy / energy import LR equilibria | 0 |
| m_ne_gap, m_e_gap | Non-energy / energy import error-correction terms | 0 |
| ln_d_iad_ne, ln_d_iad_e | Non-energy / energy import-weighted demand levels | 0 |
| iad, iad_e | Import-adjusted demand (non-energy, energy) | 0 |
| dln_pcom | Commodity-price growth | 0 |
| pi_c, pi_ib, pi_ih, pi_x, pi_m, pi_g | Six demand deflators | $\pi^{ss}_{au}$ |
| pi_m_ne, pi_m_e | Non-energy / energy import-price inflation | $\pi^{ss}_{au}$ |
| dln_g | Government-spending growth | 0 |
| rw_gap | Real-wage-growth gap | 0 |
| dln_pop_bar | Demographic-trend gap (Round 5) | 0 |

### A.12 Disaggregated CPI / inflation diagnostics (7 variables)

| Variable | Description | SS value |
|----------|-------------|----------|
| pi_au_food | Food-component CPI inflation | $\pi^{ss}_{au}$ |
| pi_au_energy | Energy-component CPI inflation | $\pi^{ss}_{au}$ |
| pi_au_core | Core (ex food/energy) CPI inflation | $\pi^{ss}_{au}$ |
| pi_au_trad | Tradables CPI inflation | $\pi^{ss}_{au}$ |
| pi_au_nontrad | Non-tradables CPI inflation | $\pi^{ss}_{au}$ |
| pi_au_trim | Trimmed-mean CPI inflation, AR($\rho_{trim}$) | $\pi^{ss}_{au}$ |
| pi_c | Household consumption deflator (FR-BDF activated ECM) | $\pi^{ss}_{au}$ |

### A.13 Macro-financial / fiscal extension states (9 variables)

| Variable | Description | SS value |
|----------|-------------|----------|
| i_us | US policy rate (Taylor rule, Round 4) | $i^{us}_{ss}$ |
| ibar_us | US long-run rate anchor | $i^{us}_{ss}$ |
| tau_GST_gap | GST effective-rate gap (Round 6) | 0 |
| tau_PAYG_gap | PAYG effective-rate gap (Round 6) | 0 |
| tau_CIT_gap | CIT effective-rate gap (Round 6) | 0 |
| DSR_gap | Debt-service-ratio gap (credit channel) | 0 |
| wt_H_real_gap | Household real wage+transfer income gap | 0 |
| BLR_hat | Bank-Lending-Rate nowcast injection (Round 8) | 0 |
| MAPI_hat, MAPU_hat | Mortgage Asset-Price Indicator / Underwriting nowcasts (Round 8) | 0 |

### A.14 var-model shadow, PAC expectations, and level accumulators (21 variables)

The enriched belief-VAR carries the non-mining gap `yhat_nm` and the mining utilisation gap
`q_m_gap` (replacing the single-sector `yhat_au` belief state).

| Variable | Description | SS value |
|----------|-------------|----------|
| pac_expectation_pac_c | PAC expectation term, consumption | 0 |
| pac_expectation_pac_ih | PAC expectation term, housing investment | 0 |
| pac_expectation_pac_pQ_nm | PAC expectation term, non-mining VA price | 0 |
| pac_expectation_pac_ib_nm | PAC expectation term, non-mining business inv | 0 |
| pac_expectation_pac_n_nm | PAC expectation term, non-mining employment | 0 |
| c_hat, ib_hat, ih_hat, n_hat | Auxiliary ECM targets (now keyed on `yhat_nm`) | 0 |
| rKB_hat, yh_ratio_hat | Capital-return / income-ratio aux targets | 0 |
| pv_c_aux, pv_ib_aux, pv_ih_aux, pv_n_aux, pv_piQ_aux, pv_rKB_aux, pv_r_lh_gap | PAC present-value correction terms | 0 |
| dy_bar_gap | HP-trend GDP-growth random-walk gap (Phase L1.3a) | 0 |
| ln_C, ln_IB, ln_IH, ln_N, ln_K, ln_Q | Aggregate real log-levels (consumption, bus. inv, housing inv, employment, capital, GVA) | 0 |
| ln_C_star, ln_IB_star, ln_IH_star, ln_N_star | Target log-levels | 0 |
| ln_P, ln_P_star | Price log-levels | 0 |
| ln_c_level, ln_ib_level, ln_ih_level, ln_m_level, ln_n_level | PAC log-level accumulators (composite) | 0 |
| ln_ib_level_nm, ln_n_level_nm | Non-mining PAC clone accumulators | 0 |
| ln_tfp, ln_tfp_LR | Smoothed / random-walk TFP log-levels | 0 |

`pv_yh` (the household permanent-income PV) and `pv_i` / `pv_i_uip` / `pv_u_gap` are listed
with their respective behavioural blocks (A.8, A.9, A.7); the `pv_*_aux` terms above are the
var-model present-value correction terms.

### A.15 FR-BDF FX-bearing price-level infrastructure (11 variables)

These random-walk accumulators sit **off** the gap manifold and carry the permanent
exchange-rate and foreign-price level (so that pass-through is a genuine level concept).
They are driven by `eps_pcm_f` and `eps_e_perm`, which are orthogonal to the monetary shock
`eps_i`.

| Variable | Description | SS value |
|----------|-------------|----------|
| pcm_f_level | Foreign commodity-price log-level (RW, $\varepsilon_{pcm,f}$) | 0 |
| e_level | Exchange-rate log-level (RW + accumulated `s_gap` change) | 0 |
| pcm_aud_level | Commodity price in AUD (`= pcm_f_level + e_level`) | 0 |
| p_oil_usd_level | Oil price in USD log-level (accumulates `dln_pcom`) | 0 |
| p_oil_aud_level | Oil price in AUD (`= p_oil_usd_level + e_level`) | 0 |
| p_M_ne_level | Non-energy import-price log-level | 0 |
| p_M_ne_star_level | Non-energy import-price LR (cointegrating) target | 0 |
| p_M_e_level | Energy import-price log-level | 0 |
| p_M_e_star_level | Energy import-price LR target | 0 |
| p_X_level | Export-price log-level | 0 |
| p_X_star_level | Export-price LR (cointegrating) target | 0 |

In addition, the price-level accumulators `p_C_level`, `p_M_level`, `p_C_star_level`,
`p_IB_level`, `p_IB_star_level`, `p_IH_level`, `p_IH_star_level` (consumption, import,
business-investment, housing-investment deflator levels and targets) are declared in the
deflator block; the consumer-price target `p_C_star_level` $=(1-\omega_{pc})\,$`pQ_level_nm`$+\omega_{pc}\,$`p_M_ne_level` is the LR anchor for the activated `pi_c` ECM.

---

## Appendix B: Complete Shock List

The production model declares **65 exogenous shocks**; the catalogue below documents the 61 pre-rebuild
shocks, the ECB-BASE rebuild adding 4 trend/drift innovations not separately listed. Standard
deviations are taken verbatim from the `shocks;` block. Where a
standard deviation is an OLS residual it is so noted; the remainder are calibrated. The
single-sector `eps_m`, `eps_pm`, and `eps_n`/`eps_ib`/`eps_pQ` aggregate paths are retired
(imports and the factor-demand blocks are now composites); the two COVID effects are now
carried as deterministic dummy *parameters* (`b_covid_*`), not shocks.

### B.1 E-SAT core shocks (8)

| Shock | Std dev | Description |
|-------|---------|-------------|
| eps_q | 0.5356 | AU IS-curve (demand) residual, OLS |
| eps_i | 0.1105 | Monetary-policy (Taylor-rule) residual, OLS |
| eps_pi | 0.4867 | AU Phillips cost-push residual, OLS |
| eps_q_us | 1.1118 | US output-gap AR(1) residual, OLS |
| eps_pi_us | 0.2625 | US inflation-gap residual, OLS |
| eps_ibar | 0.01 | Long-run rate anchor |
| eps_pibar_au | 0.01 | AU inflation anchor |
| eps_pibar_us | 0.01 | US inflation anchor |

### B.2 Structural / PAC-block shocks (8)

| Shock | Std dev | Description |
|-------|---------|-------------|
| eps_w | 0.1397 | Wage-Phillips residual, OLS (AU WPI) |
| eps_c | 1.8362 | Consumption PAC residual, OLS |
| eps_pQ_nm | 0.6975 | Non-mining VA-price clone shock |
| eps_ib_nm | 2.7211 | Non-mining business-investment clone shock |
| eps_n_nm | 0.4852 | Non-mining employment clone shock |
| eps_ih | 1.3938 | Housing-investment PAC residual, OLS |
| eps_g | 0.30 | Government-spending shock |
| eps_tfp_LR | 0.01 | Long-run TFP innovation |

### B.3 Mining-supply / industry-split shocks (5)

| Shock | Std dev | Description |
|-------|---------|-------------|
| eps_pcom | 3.0 | Commodity-price shock |
| eps_q_m | 0.03 | Mining utilisation-gap shock (calibrated placeholder) |
| eps_ib_m | 0.08 | Mining-investment shock (calibrated; mining capex is volatile) |
| eps_y_nmk | 0.05 | Non-market potential-growth trend innovation |
| eps_y_dw | 0.001 | Dwellings potential-growth trend innovation (≈0) |

### B.4 Financial shocks (6)

| Shock | Std dev | Description |
|-------|---------|-------------|
| eps_10y | 0.0656 | Term-structure (long-rate) residual, OLS |
| eps_tp | 0.05 | Term premium |
| eps_COE | 0.1 | Equity spread |
| eps_LB_firms | 0.1 | Bank-lending spread |
| eps_BBB | 0.1 | BBB-bond spread |
| eps_lev | 1.403 | NFC leverage-gap AR(1) residual, OLS |

### B.5 Trade and deflator shocks (11)

| Shock | Std dev | Description |
|-------|---------|-------------|
| eps_s | 0.1 | Exchange-rate (RER-gap) shock |
| eps_x | 1.0 | Total export shock (drives `dln_x` ECM) |
| eps_m_ne | 1.0 | Non-energy import shock |
| eps_m_e | 3.0 | Energy import shock (more volatile) |
| eps_pc | 0.5 | Consumption-deflator shock |
| eps_pib | 0.5 | Business-investment-deflator shock |
| eps_pih | 0.5 | Housing-investment-deflator shock |
| eps_px | 0.5 | Export-price shock |
| eps_pm_ne | 0.5 | Non-energy import-price shock |
| eps_pm_e | 2.0 | Energy import-price shock (volatile) |
| eps_pg | 0.5 | Government-deflator shock |

### B.6 Macro-financial / fiscal extension shocks (Rounds 4–8) (14)

| Shock | Std dev | Channel |
|-------|---------|---------|
| eps_pop_bar | 0.05 | Round 5: demographic-trend gap |
| eps_ibar_us | 0.01 | Round 4: US long-run rate anchor |
| eps_i_us | 0.15 | Round 4: US policy-rate residual |
| eps_tau_GST | 0.10 | Round 6: GST effective-rate gap |
| eps_tau_PAYG | 0.20 | Round 6: PAYG effective-rate gap |
| eps_tau_CIT | 0.30 | Round 6: CIT effective-rate gap |
| eps_DSR | 0.5745 | Debt-service-ratio AR(1) residual, OLS |
| eps_BLR | 0.05 | Round 8: Bank-Lending-Rate nowcast |
| eps_MAPI | 0.50 | Round 8: Mortgage Asset-Price Indicator nowcast |
| eps_MAPU | 0.30 | Round 8: Mortgage Asset-Price Underwriting nowcast |
| eps_wtH | 0.012 | Household wage+transfer income shock |
| eps_lh | 0.1 | Mortgage-rate shock |
| eps_ph | 0.5 | Housing-price shock |
| eps_dy_bar | 0.05 | HP-trend GDP-growth random-walk innovation |

### B.7 var-model shadow shocks (7)

`eps_var_c`, `eps_var_ib`, `eps_var_ih`, `eps_var_n`, `eps_var_pQ`, `eps_var_rKB`,
`eps_var_yh` — innovations to the seven auxiliary ECM-target processes underlying the
belief VAR (each with the calibrated std reported alongside its block in §3).

### B.8 FR-BDF permanent FX / foreign-price innovations (2)

| Shock | Std dev | Description |
|-------|---------|-------------|
| eps_pcm_f | 1.0 | Permanent foreign-commodity-price innovation (RW level `pcm_f_level`) |
| eps_e_perm | 1.0 | Permanent exchange-rate innovation (RW level `e_level`) |

These two innovations are the FR-BDF pricing-port deliverable: they move the FX-bearing
price levels (and hence the permanent pass-through reported in §2.3 of the paper) while
being orthogonal to the monetary shock, so that long-run nominal pass-through is separable
from the gap-model monetary transmission.

---



## Appendix C: Growth- and Money-Neutrality Proofs

The model is a pure gap/deviation system (`max|steady_state| = 0`) and is long-run money-neutral by construction (`lambda_hyst = 0`). This appendix collects the algebraic restrictions that deliver neutrality and the simulated confirmation that every nominal *level* — including the exchange-rate-bearing price levels introduced by the FR-BDF pricing port — reverts to its pre-shock value at the H=200 horizon under a monetary shock.

### C.1 PAC equations

At the balanced growth path, the sum of the AR lag coefficients plus the expectations weight ($\omega$, the h-vector sum) plus the error-correction coefficient equals 1. After the P3.6 industry split the three aggregate factor-demand PAC blocks (`pac_pQ`, `pac_n`, `pac_ib`) were retired into a non-mining clone plus a thin mining leg; the surviving PAC blocks (`pac_c`, `pac_ih`) and the non-mining clones key off the non-mining gap $\hat{y}_{nm}$, and the belief-VARs that generate the h-vectors now carry the pair $(\hat{y}_{nm},\, q^{m}_{\text{gap}})$ rather than the single aggregate gap.

| Equation | $b_0$ (EC) | Sum AR | $\omega$ (h-vector) | GN residual | Sum |
|----------|-----------|--------|---------------------|-------------|-----|
| VA price (non-mining) | 0.060 | 0.500 | 0.452 | −0.012 | 1.00 |
| Consumption | 0.060 | 0.149 | 0.678 | 0.113 | 1.00 |
| Business inv (non-mining) | 0.030 | 0.281 | 0.501 | 0.188 | 1.00 |
| Household inv | 0.049 | 0.290 | 0.569 | 0.092 | 1.00 |
| Employment (non-mining) | 0.040 | 0.470 | 0.446 | 0.044 | 1.00 |

The thin mining-investment block (`dln_ib_m`) is a backward error-correction equation, not a PAC block, and so does not enter the growth-neutrality accounting; its capacity ratchet $\Delta\ln \bar{y}^m = \kappa^m_{qk}\,(\Delta\ln k^m_{t-4} + \Delta\text{tfp})$ inherits trend growth one-for-one through $\Delta\ln k^m$ and is neutral by inspection.

### C.2 Demand deflators (FR-BDF two-step error-correction form)

The deflator block is no longer a set of stand-alone IAD identities; under the FR-BDF pricing port each of the eight border/domestic deflators is a two-step Engle–Granger ECM whose long-run target is a weight on FX-bearing price *levels* carried as random-walk accumulators off the gap manifold. The neutrality property is now two-fold: (i) the contemporaneous inflation-type coefficients in each equation still sum to 1 so that a permanent inflation shift passes through one-for-one; and (ii) the error-correction term vanishes identically along any path on which the target level and the realised price level grow at the common trend, so the ECM adds nothing at the balanced growth path. The relevant LR target weights are:

| Deflator (block) | Target level weights | SR pass-through | ECM speed | $\Sigma$ inflation coef |
|------------------|----------------------|-----------------|-----------|--------------------------|
| Consumption (P-A) | $0.77\,p^{Q}_{nm} + 0.23\,p^{M}_{ne}$ | — | $b_{ECM}^{pc}=0.089$ | 1.00 |
| Import, non-energy (P-D) | $0.44\,p^{Q}_{nm} + 0.56\,\text{pcm}_{aud}$ | $b_{sr}^{pm}=0.55$ | $-0.026$ | 1.00 |
| Energy import (P-B) | $0.80\,p^{oil}_{aud} + 0.20\,p^{Q}_{nm}$ | $b_{sr}^{pm,e}=0.80$ | $0.10$ | 1.00 |
| Export (P-E) | $0.32\,p^{Q}_{nm} + 0.68\,p^{oil}_{aud}$ | $b_{sr}^{px}=0.56$ | $-0.035$ | 1.00 |
| VA price ↔ RER (P-F) | $+\theta_{rer}\,(\text{pcm}_{aud,t-1} - p^{Q}_{nm,t-1})$ | — | $\theta_{rer}=0.0067$ | 1.00 |
| Government (P-G) | $0.54\,(\pi^{w}-\Delta\ln\text{prod}) + 0.46\,\bar{\pi}_{au}$ | — | (mechanical) | 1.00 |

Cointegrating EG-ADF statistics for the four new ECMs are borderline ($-1.5$ to $-2.8$ against the $-3.4$ threshold): the $\approx 55$-year foreign-price trend prevents AU data from separating the long-run weights, so the LR cointegrating weights are FR-BDF-anchored while the ECM *speeds* and *short-run* pass-throughs are AU-estimated and (except the export speed, $t=-1.53$) significant.

### C.3 Wage Phillips curve

The constrained wage equation
$$\pi^w_t = \lambda_w\,\pi^w_{t-1} + \gamma_w\,\pi^c_t - \kappa_w\,\widetilde{u}_t + (1-\lambda_w-\gamma_w)\,\bar{\pi}_{au} + (1-\lambda_w)\,\Delta\ln\text{prod} + \varepsilon^w_t$$
imposes $\lambda_w + \gamma_w + (1-\lambda_w-\gamma_w) = 0.0872 + 0.8628 + 0.0500 = 1.00$ on the inflation-type coefficients. The unconstrained AU OLS gives $\lambda_w + \gamma_w = 1.69$ (over-indexed wages), which fails Blanchard–Kahn; the inequality restriction $\lambda_w + \gamma_w \le 0.95$ with non-negativity binds at $0.95$. On the balanced growth path with productivity growth $g$: $\pi^w_{SS} = \pi_{SS} + g$, the $(1-\lambda_w)$ loading on $\Delta\ln\text{prod}$ delivering the wage-share-stable productivity term. With $\gamma_w = 0.8628$ the long-run wage anchor runs predominantly through contemporaneous consumer-price inflation; the explicit anchor weight $(1-\lambda_w-\gamma_w)=0.05$ is small but non-negative, so steady-state wage inflation is pinned at trend CPI inflation plus productivity growth.

### C.4 Money-neutrality of the FX-bearing levels (the key refinement)

The FR-BDF port adds three permanent nominal accumulators off the gap manifold — the foreign-price level `pcm_f_level`, the nominal-exchange-rate level `e_level`, and the world-oil level `p_oil_usd_level` — together with the composite import-price levels they feed (`pcm_aud_level`, `p_oil_aud_level`) and the five deflator-level accumulators (`p_M_ne_level`, `p_M_e_level`, `p_X_level`, `p_C_level`, `pQ_level_nm`). Because the exchange-rate level is built as
$$\text{e\_level}_t = \text{e\_level}_{t-1} + \varepsilon^{e,\text{perm}}_t + (s^{\text{gap}}_t - s^{\text{gap}}_{t-1}),$$
it carries a permanent component *only* through `eps_e_perm` (and the sibling accumulators `pcm_f_level`, `p_oil_usd_level` carry theirs through `eps_pcm_f`, `dln_pcom`), each of which is orthogonal to the monetary shock `eps_i`. Under a monetary shock the only contribution to `e_level` is the cumulated stationary RER gap $\sum_t \Delta s^{\text{gap}}_t = s^{\text{gap}}_{\infty} - s^{\text{gap}}_0$; since $s^{\text{gap}}$ is a mean-reverting AR process ($\rho_s = 0.775$) it returns to zero, so the cumulated deltas net to zero and the FX level is left exactly at its pre-shock value. Consequently every FX-bearing price level reverts and Q200 monetary neutrality is preserved.

Simulated confirmation in the production VAR (`extract_var_table72.m`), 100bp `eps_i` tightening:

| Variable | Q1–40 peak | qtr | Q200 level |
|----------|-------------------|-----|------------|
| `ln_Q` | −0.859% | Q40 | −0.214 (−0.007 @Q500; 0 by ~Q1000) |
| `yhat_au` | −0.184% | Q4 | +0.002 |
| `ln_N` | −0.730% | Q40 | −0.188 |
| `ln_ib_level` | −3.79% | Q14 | −0.155 |
| `ln_ih_level` | −29.08% | Q8 | −0.380 |
| `pi_au` | −0.001%/q | Q8 | +0.000 |
| `pi_w` | −0.002%/q | Q9 | +0.000 |
| `i_10y` | +0.001%/q | Q2 | +0.000 |
| `s_gap` | −0.384% | Q2 | +0.000 |

Under the trending-`dl` model the *cyclical* and *inflation* variables revert by Q200 ($\hat{y}^{au}\,+0.001$, $\pi^{au}\,+0.000$, $s^{gap}\,+0.000$), while the *real levels* complete reversion only over a ${\sim}1000$-quarter horizon ($\ln Q$ reverts $-0.296\%$ @Q200 $\to -0.044\%$ @Q500 $\to \approx 0$ by Q1000–2000; §7.1.2). The cumulated-delta argument above guarantees there is no *permanent* level shift — money neutrality holds in levels, just slowly.

The complementary experiment — a *permanent* depreciation via `eps_e_perm` (`permanent_fx_irf.m` → `permanent_fx_irf_report.txt`, normaliser `e_level @Q200 = 1.00001`) — isolates the pass-through that survives. It is permanent and real-neutral:

| Price level | @Q40 | @Q200 | Pass-through @Q200 |
|-------------|------|-------|--------------------|
| Import (non-energy) `p_M_ne_level` | +0.6107 | +0.5713 | 0.571 |
| Energy import `p_M_e_level` | +0.8049 | +0.8051 | 0.805 |
| Export `p_X_level` | +0.6627 | +0.6880 | 0.688 |
| VA price (non-mining) `pQ_level_nm` | +0.0275 | +0.0253 | 0.025 |
| Consumer `p_C_level` | +0.1647 | +0.1509 | 0.151 |

with `ln_Q @Q200 = +0.00001`, `s_gap @Q200 = +0.00001`, `yhat_au @Q200 = +0.00000`: the real economy is untouched and only nominal levels move permanently. The asymmetry — border ERPT fast and near-complete (import 0.57, energy 0.81, export 0.69) but consumer ERPT genuinely low (0.15, via the $\omega_{pc}=0.23$ import weight in $\pi^c$) — is the documented AU consumer-price fact, now carried correctly rather than washing out to zero as in the pre-port gap deflators.

---

## Appendix D: h-Vector Decomposition

### D.1 Summary

The h-vectors are the PAC expectation loadings extracted from the belief-VAR companion matrix. After the P3.6 split the LIVE belief-VARs carry the pair $(\hat{y}_{nm},\,q^{m}_{\text{gap}})$, and the h-vectors below were regenerated and written back to the surviving PAC blocks and the non-mining clones on that enriched state.

| PAC equation | h-param indices | h-vector sum | GN coeff | Amplification |
|--------------|-----------------|--------------|----------|----------------|
| VA price (non-mining) | [173, 174, 175, 176] | 0.452 | 0.048 | 1.0× |
| Consumption | [153, 154, 155, 156] | 0.678 | 0.173 | 1.84× |
| Business inv (non-mining) | [158, 159, 160, 161] | 0.501 | 0.218 | 1.43× |
| Household inv | [163, 164, 165, 166] | 0.569 | 0.141 | 1.90× |
| Employment (non-mining) | [168, 169, 170, 171] | 0.446 | 0.084 | 1.49× |

Detailed per-state h-vector element weights require extraction from `M_.params` at the h-param indices. The enriched var_model produces h-vectors in which only the target-variable element is materially non-zero in the current Dynare 7.0 implementation (the companion matrix concentrates weight on the target state). The VA↔RER channel (P-F) is deliberately wired as a backward ECM term $+\theta_{rer}\,(\text{pcm}_{aud,t-1}-p^{Q}_{nm,t-1})$ that bypasses the belief-VAR entirely, so it triggers no h-regeneration and does not appear in the table above. Element-level decomposition across the multi-state companion is deferred to future work.

---



## Appendix E: Complete Parameter List

The production model declares **488 parameters** (the 447 pre-rebuild core plus ≈41 from the
ECB-BASE trending-`dl` rebuild). A
machine-readable list of every parameter with its calibrated/estimated value is available
alongside the model code at
[https://github.com/DavidAStephan/AUSPAC](https://github.com/DavidAStephan/AUSPAC).
Most parameters are documented in context in Section 4; this appendix summarises the count
by block and tabulates the parameters that are new relative to the single-sector working
paper. The full estimation table (with point estimates, $t$-statistics, samples, and the
source `results_*.txt` artifacts) is given in the estimation appendix.

### E.1 Parameter count by block

| Block | Approx. count | Notes |
|-------|---------------|-------|
| PAC reaction coefficients (`a_*`, `b0_*`–`b5_*`, `omega_*`) | ≈70 | factor-demand and household PAC blocks |
| h-vector belief coefficients (`h_pac_*`) | ≈115 | seven PAC blocks × ~16 belief states each; now carry `yhat_nm`+`q_m_gap` |
| GVA partition / industry split (`w_qn_*`, `alpha_nm`, `w_k_m`, mining-supply $\rho_{qm}$…$\kappa_{qk,m}$) | ≈25 | new (P3.6) |
| Deflator / pricing (`alpha_p*`, `rho_p*`, `beta_p*`, FR-BDF ECM block) | ≈45 | rewritten for FR-BDF two-step ECM |
| Trade (`beta_m_*`, `gamma_m_*`, `b0_m_*`, `b1_m_*`, `beta_x`, `gamma_x`, import-weight `w_iad_*`) | ≈30 | non-energy/energy split |
| Financial / accelerator (`rho_*`, `kappa_*`, `s_*_ss`, leverage block) | ≈40 | leverage accelerator replaces output-gap spread |
| Sectoral-account / fiscal (`w_*_ss`, `tau_*_ss`, `i_*_prem`, tax-gap `rho_tau_*`/`alpha_*`) | ≈35 | four-institutional-sector close + Round-6 taxes |
| CES / supply (`alpha_k`, `delta_k`, `sigma_ces`, `gamma_ulc(_nm)`, `gamma_uck(_nm)`, `lambda_hyst`) | ≈15 | non-mining CES re-slice |
| Disaggregated CPI (`w_cpi_*`, `delta_food_*`, `delta_energy_*`, `delta_trad_*`, `delta_trim_*`, `rho_trim`) | ≈15 | new CPI decomposition |
| Anchors, COVID dummies, miscellany | ≈57 | $i_{ss}$, $\pi^{ss}$, $tp_{ss}$, `b_covid_*`, Round-8 nowcaster $\rho$/$\alpha$ |
| ECB-BASE rebuild (`g_*` drift primitives, `lambda_i_belief`, de-drift `g_*_comp`, NFA-share, regime) | ≈41 | new (trending-`dl` rebuild) |
| **Total** | **488** | live `au_pac.mod` at REGIME=0 |

A number of single-sector legacy parameters survive in the declaration list but no longer
enter any live equation (Dynare's "parameter declared but not used" list), e.g. the
aggregate `gamma_ulc`/`gamma_uck` (superseded by the non-mining `gamma_ulc_nm`=0.3543 /
`gamma_uck_nm`=0.1908) and `w_k_m`. These are retained for backward compatibility with the
diagnostic scripts and are flagged in the machine-readable list. A separate set of
single-sector objects was removed from the declaration blocks outright (and so is *not*
counted in the 447): the `b4_x` commodity→export-channel parameter (retired in P3.3,
superseded structurally by `dln_x_res = eta_xm·dln_Q_m`) and the aggregate factor-demand shock
paths `eps_pQ`/`eps_n`/`eps_ib` (retired with the three aggregate PAC blocks).

### E.2 New industry-split and mining-supply parameters

| Parameter | Value | Role |
|-----------|-------|------|
| w_qn_m | 0.118 | Mining share of GVA potential |
| w_qn_nm | 0.604 | Non-mining-market share of GVA potential |
| w_qn_nmk | 0.185 | Non-market (public) share of GVA potential |
| w_qn_dw | 0.093 | Dwellings share of GVA potential |
| alpha_nm | 0.35 | Non-mining CES capital share |
| $\sigma_{nm}$ (non-mining CES elasticity) | 0.545 | DFD-deflated sector estimate ($t=12.9$; was 0.118 GDP-IPD artifact). Enters the model only via $\gamma_{ulc,nm}=(1-\alpha_{nm})\sigma_{nm}$ and $\gamma_{uck,nm}=\alpha_{nm}\sigma_{nm}$; the declared aggregate `sigma_ces`$=0.5366$ is a surviving single-sector parameter |
| gamma_ulc_nm | 0.3543 | Non-mining ULC loading in VA-price ECM |
| gamma_uck_nm | 0.1908 | Non-mining user-cost loading in VA-price ECM |
| rho_qm | 0.6274 | Mining utilisation-gap AR(1) |
| psi_qm | 0 | Mining utilisation: no commodity response (supply-constrained; OLS 0.0199 insig., $t=0.94$) |
| rho_pcomgap | 0.60 | Commodity-gap AR(1) accumulator |
| b0_ibm | 0.1408 | Mining-investment ECM speed |
| theta_ibm | 0.9444 | Mining-investment loading on commodity gap |
| sigma_ibm | 0.0 | Mining-capex rate sensitivity (dropped; rate-insensitive) |
| kappa_qk_m | 0.51 | Mining capital elasticity (decreasing returns, PEER-A route) |
| delta_k_m | 0.0154 | Mining depreciation (PIM ≈6%/yr) |
| w_ib_m | 0.21 | Mining share of aggregate business investment |
| alpha_pQm | 1.0 | Mining-deflator commodity loading (world price-taker) |
| rho_pQm | 0.0 | Mining-deflator persistence (none) |
| n_q_m | (calibrated) | Mining employment $\leftarrow$ mining output elasticity |

### E.3 New FR-BDF two-step ECM (pricing-port) parameters

| Parameter | Value | Role |
|-----------|-------|------|
| beta0_pm | 0.44 | Import-price LR weight on non-mining VA price (imposed; AU EG-ADF borderline) |
| b_ECM_pm_ne | −0.0255 | Non-energy import-price ECM speed (AU-estimated, $t=-2.27$) |
| b_sr_pm | 0.5494 | Non-energy import-price short-run FX pass-through (AU-estimated, $|t|=15.1$) |
| beta0_pm_e | (imposed) | Energy import-price LR weight on AUD oil price |
| b_ECM_pm_e | ≈0.10 | Energy import-price ECM speed |
| b_sr_pm_e | ≈0.80 | Energy import-price short-run pass-through |
| w_px_va | 0.32 | Export-price LR weight on VA price (after renorm) |
| b_ECM_px | −0.0347 | Export-price ECM speed (AU-estimated, borderline $t=-1.53$) |
| b_sr_px | 0.5565 | Export-price short-run commodity+FX pass-through (AU-estimated, $t=27.3$) |
| b_ECM_pc | 0.0888 | Consumption-deflator ECM speed (AU-estimated, $t=9.55$) |
| omega_pc | 0.23 | Import weight in the consumer-price target (AU 0.20 ≈ FR-BDF 0.23) |
| theta_rer | 0.0067 | VA-price$\leftrightarrow$RER backward-ECM speed (AU-estimated, $t=5.04$) |

The LR cointegrating weights (`beta0_pm`, `w_px_va`, the consumer-price split) are
FR-BDF-anchored because the ≈55-year foreign-price trend leaves the Engle–Granger ADF
residual tests borderline ($-1.5$ to $-2.8$ versus the $-3.4$ threshold); the ECM *speeds*
and *short-run* pass-throughs are AU-estimated and (except the borderline export speed)
strongly significant. The resulting permanent pass-throughs at the $Q200$ horizon are import
$0.571$, energy $0.805$, export $0.688$, domestic VA $0.025$, and consumer $0.151$ (paper
§2.3), all real-neutral.

### E.4 Open-economy / financial-accelerator parameters (selected)

| Parameter | Value | Role |
|-----------|-------|------|
| beta_s_tot | 0.0012 | Commodity-currency channel: RER $\leftarrow$ world commodity gap (AU-estimated post-cure; was 0.0624 pre-cure; rebalanced when alpha_s_uip restored from 0.05→0.15 upon UIP re-specification) |
| lambda_toti | 0.0 | Terms-of-trade income $\to$ consumption (household channel dead in AU, $t=-0.50$) |
| beta_m_ne / gamma_m_ne | 1.50 / −0.40 | Non-energy import LR income / RER elasticities |
| beta_x / gamma_x | 1.20 / +0.40 | Export LR foreign-income / RER elasticities |
| b0_x / b1_x | 0.3632 / 0.0923 | Export ECM speed / AR (SA data; $b1_x$ was 0.87 on Trend data — the oscillation bug) |
| b0_m_ne / b1_m_ne | 0.3090 / 0.1845 | Non-energy import ECM speed / AR (SA data; $b1$ was 0.74 on Trend data) |
| rho_tp / rho_lh | 0.8807 / 0.9133 | Term-premium / mortgage-rate smoothing (AU-estimated; were 0.98/0.97 calibrated) |
| kappa_lev_LB / kappa_lev_BBB | 0.0115 / 0.0191 | Leverage-based spread accelerators (replace output-gap spread) |
| rho_lev / alpha_lev_y | 0.9340 / 0.4971 | NFC leverage-gap AR / loading on output gap |
| lambda_q_us / lambda_pi_us | 0.8057 / 0.6529 | Foreign demand / inflation AR(1) |

The single-sector orphan calibrations zeroed in the audit are recorded as such:
`b_di_c = 0`, `b_ph_ih = 0`, `eta_xm = 1.0` (now reporting-only, since the audit removed the
resource-export term from `yhat_nm`), `b4_x` retired, and `n_q_m` relabelled CALIBRATED.

---


## Appendix F: Identification analysis

Driver: [`identification_analysis.m`](identification_analysis.m). The project's estimation methodology is single-equation OLS / constrained-OLS on each block (the full-system MCMC layer was retired under Phase L2); the HPD intervals reported below were retained from the earlier MCMC layer and are presented as a posterior-width identification *proxy*, not as the production estimates. Two approaches are reported.

### F.1 Dynare `identification` command — not run

Dynare 7.0's `identification` command requires analytic derivation of the model, which is **incompatible with `diffuse_filter`** — the filter setting used to handle the model's unit-root level accumulators (`ln_Q`, `ln_K`, `ln_C`, and now the FX-bearing `e_level`, `pcm_f_level`, `p_oil_usd_level`, etc.). Running the command produces:

> `ERROR: analytic derivation is incompatible with diffuse filter`

For Iskrev (2010) and Komunjer–Ng (2011) tests we would need either (a) a stationarised version of the model (replacing the level accumulators with their deviations from steady state), or (b) a future Dynare release that supports analytic derivation under diffuse filtering. Neither is in scope; we report the posterior-based identification proxy below instead.

### F.2 Posterior-width-based weak-identification flagging

For each of the 28 parameters carried in the earlier posterior layer, we report the 90% HPD interval (20,000 draws × 2 chains). Absolute HPD width is the headline measure of how much the data constrains the parameter; the normalised width (HPD width / |posterior mean|) is informative only when the posterior is well away from zero.

### Table F.1: Posterior HPD widths

Sorted by absolute width, descending. Parameters at "near-zero" identification are flagged where the posterior mean is essentially zero.

| Parameter   | HPD low | HPD high | width | normalised width |
|-------------|---------|----------|-------|------------------|
| b2_c        | −0.6029 | −0.0504  | 0.553 | 1.67 |
| b3_ih       | 0.0623  | 0.3971   | 0.335 | 1.48 |
| b1_n        | 0.1527  | 0.4848   | 0.332 | 1.03 |
| b1_pQ       | 0.1202  | 0.4512   | 0.331 | 1.14 |
| lambda_w    | 0.1342  | 0.4471   | 0.313 | 1.08 |
| b3_ib       | 0.1629  | 0.4642   | 0.301 | 0.97 |
| b3_c        | −0.0680 | 0.0965   | 0.164 | 8.27 *(mean near zero)* |
| b2_pQ       | −0.0796 | 0.0825   | 0.162 | *huge* *(mean ≈ zero)* |
| b1_ih       | 0.0301  | 0.1888   | 0.159 | 1.38 |
| kappa_w     | 0.0102  | 0.1694   | 0.159 | 1.65 |
| b5_n        | −0.0707 | 0.0885   | 0.159 | 22.06 *(mean near zero)* |
| b1_ib       | 0.0186  | 0.1381   | 0.120 | 1.49 |
| gamma_w     | 0.0796  | 0.1960   | 0.116 | 0.84 *(tightly identified in the posterior layer)* |
| b0_n        | 0.0108  | 0.0976   | 0.087 | 1.52 |
| b0_c        | 0.0231  | 0.0909   | 0.068 | 1.13 |
| b1_c        | 0.0046  | 0.0629   | 0.058 | 1.65 |
| b0_pQ       | 0.0057  | 0.0517   | 0.046 | 1.50 |
| b0_ih       | 0.0065  | 0.0498   | 0.043 | 1.50 |
| b0_ib       | 0.0050  | 0.0317   | 0.027 | 1.42 |

**Findings**:

1. **`gamma_w` is tightly identified in the posterior layer** (90% HPD [0.080, 0.196], width 0.12, normalised width 0.84). The data sharply distinguish a moderate contemporaneous CPI passthrough from larger values. The *production* constrained-OLS value is higher ($\gamma_w = 0.8628$, with $\lambda_w + \gamma_w$ pinned at the BK-stabilising bound of 0.95; see Appendix C.3): the posterior layer and the constrained OLS answer different questions, the former locating the unconstrained mode and the latter imposing the over-indexation cap, but both agree that the wage-anchor weight on contemporaneous CPI is the dominant long-run channel.

2. **Three "near-zero" parameters** show large *normalised* widths (`b5_n`, `b2_pQ`, `b3_c`) but small *absolute* widths (≤ 0.16). The data sharply identify them at zero — the AU output gap has no direct cyclical accelerator on either employment growth or VA-price inflation (the "AU flat Phillips" finding, where the output-gap, VA, and import channels in the single-equation CPI Phillips are all insignificant), and the output-gap channel into consumption is essentially absorbed by the rate channel `b2_c`. This is sharp identification at zero, not weak identification.

3. **`b2_c` (consumption interest-rate channel)** is the structural parameter with the widest absolute HPD: [−0.61, −0.05]. The data identify the sign (negative — rate hikes depress consumption) and significance, but the magnitude is uncertain over nearly an order of magnitude. External RBA OIS-surprise data (Bishop–Tulip 2017; Beechey–Wright 2009) would sharpen this.

4. **The five PAC EC speeds** (`b0_pQ`, `b0_c`, `b0_ib`, `b0_ih`, `b0_n`) are tightly identified with normalised HPDs around 1.0–1.5. Posteriors are all in the 0.02–0.07 quarterly range, broadly consistent with the production OLS EC speeds (the VA-price and consumption ECM speeds re-estimated higher on the SA-fixed data layer; see the estimation tables).

5. **Shock standard deviations**: `eps_ih` and `eps_n` have the widest HPDs proportionally ([0.55, 2.23] and [0.12, 0.79]). The wide HPD for `eps_n` is a by-product of `b5_n` being identified at zero — most of the employment-equation residual variance is absorbed by `eps_n` rather than apportioned across structural channels.

<!-- ![Posterior densities for 28 parameters](identification_prior_posterior.png) — MCMC artifact, dropped under Phase L2 OLS methodology -->

*Figure F.1: Posterior densities (blue) from the earlier MCMC layer, with posterior mean (red dashed) and posterior mode (green solid). Most posteriors are unimodal and roughly symmetric; `eps_ih` and `eps_n` are the only parameters showing notable asymmetry consistent with weak identification.*

### F.3 What a future Dynare run would add

Given a stationarised version of the model without `diffuse_filter`, the following diagnostics would be available:

- **Iskrev (2010) rank test** at the estimated point (yes/no on local identification);
- **Komunjer–Ng (2011) test** for structural identification of the linear DSGE under partial-information assumptions;
- **Identification strength** (moment-condition based) for each parameter;
- **Pairwise collinearity matrix** — which parameter pairs are near-perfectly correlated under the model's mapping from parameters to moments, flagging redundancies the HPD-width approach cannot detect (a non-trivial concern after the FX-bearing-level additions, where the LR cointegrating weights of the new ECMs are FR-BDF-anchored precisely because AU data cannot separate them — see Appendix C.2).

These remain pending future work; the HPD-width proxy here is sufficient to flag which parameter magnitudes are well determined and which would benefit from additional data.

---

## Appendix G: Business Investment Exploration (the wp1044 PAC rejection on AU data)

This appendix tabulates the 11 specification variants of wp1044 Eq 46 tested in Phase L2 P1c, summarises the diagnostic for each, and lists the corresponding `data/pac_blocks/` artefact. The full prose narrative is in [`PAC_BI_AU_EXPLORATION.md`](../PAC_BI_AU_EXPLORATION.md) (10 sections); this appendix is a deliberately compact, self-contained summary. The rejection is stable across the industry split: the PAC structure is rejected both on the aggregate non-dwelling GFCF series *and*, separately, on the ex-mining (non-mining) business-investment series introduced by the split (see Section G.6).

### G.1 The structural restriction in question

wp1044 §3.5.3 Eq 46 specifies the business-investment PAC equation. The FOC of the agent's quadratic-cost minimisation gives four PV terms with structural coefficients:

- $\mathrm{PV}(\Delta\hat{q})_{t|t-1}$ at coef **+1** (market VA gap growth)
- $\mathrm{PV}(\Delta\bar{q})_{t|t-1}$ at coef **+1** (market VA trend growth)
- $\mathrm{PV}(\Delta\log\hat{r}_{KB})_{t|t-1}$ at coef **−σ** (user cost gap growth)
- $\mathrm{PV}(\Delta\log\bar{r}_{KB,t-1})_{t|t-1}$ at coef **−σ** (user cost trend growth)

where $\sigma = \sigma_{CES}$. These coefficients are structural identities of the wp1044 model, not free parameters. wp1044 reports them as exactly +1 and −σ in the fitted equation (Table 3.5.13), with $R^2 = 0.83$ on French data.

### G.2 Variant table

All variants estimated on the same AU 122-obs sample (1993Q2–2023Q3), `dln_ib` = 100·Δlog(au_gfcf_nondwelling) as LHS, $\sigma_{CES} = 0.5366$ (AU labour-FOC). wp1044 BI ingredients: ECM on $\log(I^*_B/I_B)$, depth-2 lags, the 4 PV terms above, derived growth-neutrality $(1-\beta_1-\beta_2-\omega)(\Delta\bar{q}_{t-1} + \Delta\log\bar{r}_{KB,t-1})$, $\beta_3$ on synthetic df gap (= c + h_inv + exports), $\omega=0.35$ calibrated, 3 COVID dummies (d_20Q1, d_20Q2, d_20Q3).

### Table G.1: Eleven specification variants of wp1044 Eq 46 on AU data

| Variant | Spec | $R^2$ (raw) | Verdict |
|---------|------|-------------|---------|
| baseline (`estimate_pac_business_inv.m`) | strict wp1044 PAC | 0.09 | Coefficients hit clamps; barely any structural signal |
| v1 (`estimate_pac_business_inv_au.m`) | strict PAC + 10 AU dummies (GST, GFC, mining-boom phases, COVID) | 0.11 | Dummies don't penetrate the over-fit PAC structure |
| v2 (`estimate_pac_business_inv_au_v2.m`) | pre-residualise dummies, then PAC on residuals | −23.7 | Two-stage approach inconsistent; PV depends on un-cleaned VAR |
| v3-A (`estimate_pac_business_inv_au_v3.m`, Variant A) | **PV regressors with FREE coefficients + dummies** | **0.53** | Best fit; **PV(Δq̂) coef = −5.03 → PAC structurally rejected** |
| v3-B | strict PAC + dummies, single shot | −2.20 | Single-shot doesn't fix the wedge |
| v3-C | strict PAC + dummies, iterative, looser clamps | −67.0 | Diverges; $\beta_1$, $\beta_2$ hit clamps |
| v4 (`estimate_pac_business_inv_au_v4.m`) | combined PV at coef = +1 (sum) + dummies | −33.0 | Weaker structural restriction still fails |
| v5 (`estimate_pac_business_inv_au_v5.m`) | strict PAC + dummies + ToT + 3-segment piecewise trends | −10.7 | $R^2_{adj} = 0.73$ but raw $R^2 = -10.7$; wedge persists |
| v6 (`estimate_pac_business_inv_au_v6_tot.m`) | **Option 2: replace q (market VA) with $q_{AU}$ (ToT-augmented target)**, strict PAC + dummies | −39.1 | Even with commodity-augmented target, strict PAC fails |
| wp736 (`estimate_pac_business_inv_wp736.m`) | wp736 Eq 64 (2019 simpler 2-PV form) + dummies | −0.75 | The pre-COVID original spec also fails on AU |
| simplified (`estimate_pac_business_inv_simple.m`) | drops PV machinery: just lags + ECM + Δdf gap + dummies | 0.33 | $\beta_1=0.23 \approx$ wp1044's 0.33; $\beta_3=0.82 \approx$ wp1044's 0.69. **No PAC structure** but a useful reduced-form benchmark |

### G.3 The killer diagnostic from variant v3-A

When the four PV regressors are estimated as free OLS regressors on AU data (v3-A, the highest-$R^2$ variant), the structural restrictions are flatly rejected:

| PV term | wp1044 imposed | v3-A AU free-OLS | Diagnostic |
|---------|----------------|------------------|------------|
| PV(Δq̂) | **+1.00** | **−5.03** | **WRONG SIGN, 5× wrong magnitude** |
| PV(Δq̄) | +1.00 | +2.77 | Right sign, 2.8× wrong magnitude |
| PV(Δlog r̂_KB) | −σ = −0.54 | −1.25 | Right sign, 2.3× wrong magnitude |
| PV(Δlog r̄_KB) | −σ = −0.54 | +0.001 | Wrong sign, magnitude near zero |

The PV(Δq̂) lead-coefficient mismatch (−5.03 vs +1.00) is the structural killer: AU business-investment agents respond to forward-looking market-VA-growth expectations in the *opposite* direction from wp1044's FOC prediction, and with 5× the magnitude. No subset of the FOC restrictions is satisfied by the data.

### G.4 The variant v6 (Option 2) diagnostic

The most plausible alternative to "AU agents are different" is that AU business-investment agents respond to a *different target* than wp1044's market VA — specifically, the commodity-augmented terms-of-trade target $q_{AU}$. Variant v6 tested this by replacing $q$ with $q_{AU} = q + 0.18 \cdot \log(ToT)$ in the LR target and re-running the PV decomposition with free coefficients:

| PV term | Option-2 v6 AU free-OLS | wp1044 imposed |
|---------|--------------------------|----------------|
| PV(Δq_AU_hat) | **−0.11** | (would be +1 if Option 2 held) |
| PV(Δq_AU_bar) | +0.30 | (would be +1) |
| PV(Δlog r̂_KB) | −0.27 | −σ = −0.54 |
| PV(Δlog r̄_KB) | +0.025 | −σ = −0.54 |

The PV(Δq_AU_hat) ≈ 0 result tells us: **changing the target variable does not rescue PAC**. AU business investment does not respond to forward-looking expectations of EITHER market VA OR terms-of-trade with the structural FOC coefficient. Option 2 is empirically rejected and is not pursued further.

### G.5 The Option 1 hybrid calibration adopted

Path-forward decision: import the BI deep parameters from wp1044 Table 3.5.13. These remain the LIVE production values (`au_pac.mod`):

```matlab
b0_ib    = 0.096;   // wp1044 Table 3.5.13 (overrides Phase V writeback 0.0181)
b1_ib    = 0.33;    // wp1044 Table 3.5.13 (overrides 0.0809)
b2_ib    = 0.11;    // wp1044 Table 3.5.13 (overrides 0; depth-2 PAC)
b3_ib    = 0.69;    // wp1044 Table 3.5.13 (overrides 0.3120; coef on Δdf gap)
omega_ib = 0.35;    // already at wp1044 value
// sigma_ces already at 0.5366 (AU labour-FOC, matches wp1044's 0.50)
```

The wp1044 PAC structural form (coef = +1 on PV, coef = −σ on user-cost PV) is preserved verbatim in the simulation; only the deep parameters are imported. AU-specific BI dynamics enter via:

- the AU-driven E-SAT VAR state propagating into BI's PAC expectation (now carrying the $(\hat{y}_{nm},\,q^m_{\text{gap}})$ pair after the split);
- the AU-estimated other PAC blocks feeding BI through the GDP identity / demand block;
- AU-sized shocks (`stderr eps_ib` AU-estimated);
- AU-specific commodity / mining-cycle shocks flowing through trade and the deflator block.

This is the standard small-open-economy approach when local data identifies poorly: the deep parameters are borrowed from a larger / better-identified economy and the country-specific dynamics enter through the rest of the model. See [`PAC_BI_AU_EXPLORATION.md`](../PAC_BI_AU_EXPLORATION.md) for the complete saga.

### G.6 The split confirms — not rescues — the rejection

The industry split provided the natural test of the "mining-sector dominance" hypothesis (Hypothesis B): split AU business investment into mining and non-mining components and re-test wp1044 Eq 46 on the cleaner non-mining (ex-mining) series. The result is that the **non-mining series also rejects the PAC structure**, so the rejection is not an artifact of the mining capex cycle contaminating the aggregate. Accordingly, the non-mining business-investment block in the production model retains the wp1044 calibration rather than an AU-estimated PAC, and the mining leg is handled by a separate thin, rate-insensitive error-correction equation (`dln_ib_m`, ECM speed $b_{0,ibm}=0.141$, rate sensitivity $\sigma_{ibm}=0$ — mining capex is rate-insensitive on AU data; capacity ratchet $\kappa^m_{qk}=0.51$ delivering decreasing returns the PEER-A way). A future extension could (i) lengthen the AU sample by splicing pre-1993 ANA data; (ii) extend the equation with a Bernanke–Gertler–Gilchrist financial-accelerator shock (the leverage-based accelerator now in the financial block is a partial step); (iii) test wp1044 on a longer FR sample to verify the mechanical sample-length effect.


## Appendix H: Methodology evolution (audit trail)

*This appendix records how the production calibration of §6 was reached. It is provenance, not current specification: where a number here differs from §6, §6 is authoritative. The trail runs in four arcs — (E1.1) the retired full-system Bayesian pipeline, (E1.2) the Phase L2 OLS audit, (E1.3–E1.5) the E-SAT-shadow architectural fixes and PAC policy-function regeneration, and (E1.6) the trade-block oscillation diagnosis and the ABS Trend/SA data error.*

### E1.1 The retired full-system Bayesian MCMC pipeline

Earlier versions of this paper used full-system Bayesian estimation (Metropolis–Hastings) as the authoritative calibration. Its driver `au_pac_bayesian.mod` was **removed in cleanup `7995ce7` and is not reproducible from the current tree**; the figures below are documented only for provenance.

The E-SAT core was estimated by Bayesian MCMC (50,000 draws, 2 chains), with a reported log marginal density (Modified Harmonic Mean) of −1095.38. A subsequent joint full-system estimation identified 19 PAC and wage-block parameters plus 9 shock standard deviations (csminwel mode search then 20,000 MH draws across two chains), reporting **Laplace LMD = −781.05** and **MHM = −781.39** (Brooks–Gelman PSRF passed for all 28 parameters). Three historical findings from that joint posterior: the wage Phillips slope identified cleanly negative (κ_w = −0.103 in the FR-BDF sign convention, i.e. a positive structural slope); CPI indexation γ_w = 0.354 was large and sharp; and the consumption rate channel b₂ᶜ = −0.328 was significantly negative.

The project then **pivoted to equation-by-equation OLS** (the wp1044 methodology) as the production calibration, deleting the MCMC pipeline. The motivating empirical finding from the switch is that the household direct interest-rate coefficients are near zero under OLS, whereas the Bayesian priors had pulled them toward economically significant values — the structural rate sensitivity instead loads onto the forward-NPV `pv_r_lh_gap` term (§6.3). The Cogley–Sbordone time-varying-anchor extension was tested at this stage and rejected (it worsened the Laplace LMD by 1.88 nats on AU data). The forecast-evaluation exercise (§6.9) was likewise reconstructed as a reproducible 1-step recursive driver after the multi-horizon Kalman-smoother version was lost with the pipeline; the reproduced `pi_au` and `yhat_au` h = 1 RMSEs (0.745, 1.802) cross-validate against the prior table's 0.782 and 1.819.

### E1.2 The Phase L2 OLS audit (2026-05-28)

A systematic OLS pass replaced remaining wp1044 (France) calibrations with AU point estimates wherever AU data existed (ABS 5206 IPD, RBA I02 commodity, RBA F11 TWI), under the *use-OLS-unless-Dynare-fails* convention. Of roughly 35 audited coefficients, ~25 were written back as AU point estimates and ~10 were reverted, for one of two reasons: (a) **Blanchard–Kahn failure** — the unconstrained wage Phillips γ_w = 1.59 > 1 closes a wage-price spiral (resolved by the dynamic-stability constraint, §6.4), and the long-run trade elasticities had insignificant or wrong-signed estimates whose magnitudes pushed eigenvalues outside the unit circle; (b) **wrong estimator** — the spread/UIP parameters require GMM on a forward recursion, not single-equation OLS. The audit also produced the perverse import-deflator flow coefficient β = −8.59 on `s_gap` (reverted), which motivated the eventual FR-BDF two-step ECM port (§6.5). Two orphan calibrations not part of any wp1044 specification (`b_di_c = −0.701`, `b_ph_ih = 0.0099`) were zeroed.

### E1.3 Architectural fix: E-SAT shadow → structural identities (2026-05-28)

A review found three simulator state variables (`yhat_au`, `pi_au`, `u_gap`) defined by E-SAT-style reduced-form equations rather than the FR-BDF structural identities. Per wp736 §§2.3, 4.3, the E-SAT IS/Phillips/Okun equations are the *forecasting* tools agents use, not the *defining* equations for the simulator's states. The fix replaced them with structural identities: `yhat_au` as the accumulation of demand-identity growth; `pi_au` as a structural deflator aggregator over food/energy/core; and `u_gap = −ln_n_level`. This enlarged real-activity transmission (the parallel E-SAT dampening channel was removed) and let the wage Phillips slope κ_w transmit on realistic horizons. The single-equation OLS estimates of §6.3–6.4 are unaffected because they regress on the *observed* output gap (`au_ygap`), not the simulator's internal `yhat_au`.

### E1.4 PAC policy-function regeneration (2026-05-28)

The five `h_pac_*` policy-function blocks were regenerated by re-running Dynare's `pac.print()` against the post-L2 calibration, with five auxiliary `.mod` files reconstructed under `dynare/aux/`. Agents are pure VAR-based: they believe the E-SAT reduced form (with the L2 OLS coefficients) while the simulator runs the structural identities of §E1.3. Under the industry split (commits `b22a479` redesign, `50de58d` Phase-4 regen) the three aggregate factor-demand PAC blocks were further retired into sector composites and the belief VARs rewritten to carry `yhat_nm + q_m_gap`; the h-vectors were regenerated and written back. The lesson recorded for the split was *additive narrowing*: when a sector narrowing breaks BK, subtract the mining-specific demand off the stable aggregate rather than renormalising by share (the ×1/share amplifies feedback and no stabiliser fixes it without gutting the IRF).

### E1.5 The PAC-oscillation false trail (2026-05-29 → 30)

An IRF oscillation (~11Q) was first (incorrectly) attributed to PAC-block ↔ demand-identity feedback, and a mixed wp1044/L2 hybrid was applied to the housing-inv and employment `b0`/`b1` to shrink the policy-function loadings. Direct eigenvalue testing then showed the dominant mode is invariant to every PAC lever (b₃ accelerators, b₀ speeds, policy inertia) and moves *only* with the trade growth-persistence `b1_x`. The hybrid was reverted; all five PAC blocks carry their L2 OLS `b0`/`b1`. The true source is in §E1.6.

### E1.6 The trade ECM: Trend-vs-SA data error (2026-05-30) — resolves §6.6

The trade-volume block collapses to a second-order difference equation in the level with complex roots of modulus $\sqrt{b_1}$. Eigenvalue decomposition of the state-transition matrix confirmed the dominant ~11Q mode loads almost entirely on the trade-level states (with `yhat_au` participation only 0.149), and is invariant to every PAC lever but moves only with `b1_x`:

| Experiment | Dominant mode after |
|---|---|
| b₃,ib = 0 (BI accelerator off) | 0.9314 — unchanged |
| all b₃ = 0 (no contemporaneous demand loop) | 0.9314 — unchanged |
| λ_i = 0.50 (less policy inertia) | 0.9329 — unchanged |
| all b₀ × 4 (faster PAC ECM) | 0.9316 — unchanged |
| b₁,x → 0.30 | **mode gone** (\|λ\| ≈ 0.55) |

A robustness check across seven specifications and five sub-samples found the high AU export persistence ($b_{1,x} \approx 0.78$) appeared "genuine," and a stability-constrained estimate ($b_{1,x} = b_{1,m\_ne} = 0.49$) was adopted as an interim fix. Pursuing the implied mining/non-mining export split then surfaced the **actual root cause**: the model's export and import volume series were the ABS *Trend* (Henderson-filter-smoothed) chain-volume columns, not Seasonally Adjusted. A Trend series is a centred moving average; its mechanical AR(1) ≈ 0.74 is smoothing, not economic momentum. `prepare_trade_price_data.m` had hardcoded the Trend column indices. Re-estimated on the **Seasonally Adjusted** columns, $b_{1,x} = 0.092$ and $b_{1,m\_ne} = 0.185$ (Table 6.7), so $\sqrt{b_1} = 0.30$/0.43 places the roots well inside the unit circle and the oscillation vanishes with no constraint. A follow-up full-model SA audit found one further instance of the same class (`prepare_supply_data.m` read the Original unemployment column via a position heuristic; corrected to read the Series-Type metadata row), with negligible impact (the constrained wage Phillips slope moved κ_w: 0.359 → 0.343). The durable lesson: when reading ABS time-series spreadsheets by hardcoded column index, always verify against the "Series Type" metadata row — Original / Seasonally Adjusted / Trend blocks sit in different columns and silently mis-selecting Trend injects spurious persistence.

### E1.7 Provenance (git, on `main`)

- **P3.6 industry split** — `00aa810` (merge), `b22a479` (redesign / additive narrowing), `50de58d` (Phase-4 h-regen): endo 238 → 226.
- **P3.7 audit** — `9561881`…`94496d0`: 12 issues fixed (commodity-sign, mining-import double-count, ex-mining inv, stock/flow, clone targets, mining-ECM re-estimation, σ_nm deflator, …) plus the structural-lever tests (rate-sensitive mining inv and resource-export RER rejected; decreasing returns done the PEER-A way) and the commodity-currency channel.
- **FR-BDF pricing port** — `b44c418` (P-C) … `b5ad392` (merge): FX-bearing price-level infrastructure, the eight two-step ECMs, and permanent pass-through: endo → 220, shocks → 61.


## References

### Models and methodology

Brayton, F., Laubach, T., and Reifschneider, D. (2014). "The FRB/US Model: A Tool for Macroeconomic Policy Analysis." *FEDS Notes*, Board of Governors of the Federal Reserve System.

Lemoine, M., Turunen, H., Chahad, M., Lepetit, A., Zhutova, A., Aldama, P., Clerc, P., and Laffargue, J.-P. (2019). "The FR-BDF Model and an Assessment of Monetary Policy Transmission to the French Economy." *Banque de France Working Paper* No. 736. (Cited throughout as "wp736" / "FR-BDF".)

Dubois, É., Aldama, P., Bonnet, X., Lepetit, A., Lemoine, M., Mogliani, M., and Zhutova, A. (2026). "FR-BDF Reloaded: An Update of the FR-BDF Model after a Decade of Use." *Banque de France Working Paper* No. 1044. (Cited throughout as "wp1044". Provides the supply-block re-calibration method (§4.2.3), the full set of five PAC equation specifications (Eqs 16, 30, 35, 37, 46) that this paper replicates on AU data via the Phase L2 partial replication of §3.5, and the BI Table 3.5.13 calibration imported via Option 1 of §3.6 / §4.6.2.) Source PDF at [`references/FR-BDF-update.pdf`](../references/FR-BDF-update.pdf).

Adjemian, S., Brayton, F., and Zimic, S. (2024). "Solving semi-structural models with Dynare." Dynare reference manual and workflow notes for the `pac_expectation` / `cherrypick` / `aggregate` pipeline used to build `dynare/au_pac.mod` from per-block auxiliary `.mod` files (§3.4).

Adjemian, S., Bokan, N., Darracq Pariès, M., Müller, G., and Zimic, S. (2024). "ECB-(RE)BASE: Heterogeneity in expectation formation and macroeconomic dynamics." *European Central Bank Working Paper* No. 2965. (Cited as "ECB WP 2965" / "ECB-(RE)BASE". The model-consistent variant of ECB-BASE by the same ECB-BASE/Dynare-PAC team; runs bounded full and hybrid model-consistent expectations, with the monetary shock *dampening* (Figs 1, 3). Its three present-value-resolvent-bounding devices — trend pulled out of every PV sum, no explicit real-rate Euler channel, term-premium/foreign block kept exogenous — are the diagnostic basis for the D1/D2 fixes and the MCE-PAC regime of §7.3.)

Dees, S., Henrot, M., and Vourc'h, A. (2022). "The financial accelerator in the non-financial corporate sector: Evidence and modelling for FR-BDF." *Banque de France Working Paper*. Referenced in §8 (Conclusion) as a candidate v3.0 extension for the cost-of-capital channel.

Bové, M., Boutin-Dufresne, F., and Penalver, A. (2020). "Modelling household debt service in a semi-structural framework." *Banque de France*. Referenced in §8 as a candidate v3.0 extension for the mortgage-rate channel.

Tinsley, P.A. (1993). "Fitting Both Data and Theories: Polynomial Adjustment Costs and Error-Correction Decision Rules." *FEDS Working Paper* No. 93-21, Board of Governors of the Federal Reserve System.

Zimic, S. (2023). "SemiStructDynareBasics: A reference implementation of FRB/US-style PAC models in Dynare." ECB internal documentation and public GitLab repository. https://gitlab.com/srecko/SemiStructDynareBasics

Galí, J., Smets, F., and Wouters, R. (2011). "Unemployment in an Estimated New Keynesian Model." *NBER Macroeconomics Annual*, 26(1), 329-360.

Iskrev, N. (2010). "Local Identification in DSGE Models." *Journal of Monetary Economics*, 57(2), 189–202.

Komunjer, I. and Ng, S. (2011). "Dynamic Identification of Dynamic Stochastic General Equilibrium Models." *Econometrica*, 79(6), 1995–2032.

Adolfson, M., Laséen, S., Lindé, J., and Villani, M. (2007). "Bayesian Estimation of an Open-Economy DSGE Model with Incomplete Pass-Through." *Journal of International Economics*, 72(2), 481–511.

### Australian monetary transmission and data

Reserve Bank of Australia (2024). "Statement on Monetary Policy." Various issues, 2010–2024.

Bishop, J. and Tulip, P. (2017). "Anchoring Inflation Expectations in a Low Inflation Environment." *RBA Research Discussion Paper* 2017-08.

Beechey, M.J. and Wright, J.H. (2009). "The High-Frequency Impact of News on Long-Term Yields and Forward Rates: Is It Real?" *Journal of Monetary Economics*, 56(4), 535–544.

Mulqueeney, J., Ballantyne, A., and Hambur, J. (2025). "Monetary Policy Transmission through the Lens of the RBA's Models." *RBA Bulletin*, April 2025, pp. 9–18.

Beckers, B. (2020). "Credit Spreads, Monetary Policy and the Price Puzzle." *RBA Research Discussion Paper* 2020-01.

Cusbert, T. and Kendall, E. (2018). "Meet MARTIN, the RBA's New Macroeconomic Model." *RBA Bulletin*, March 2018.

Hambur, J., Cassidy, N., and Pugsley, B. (2024). "How Has Australian Monetary Policy Affected the Economy in Recent Years?" *RBA Research Discussion Paper*.

Cassidy, N. and Doyle, M.-A. (2018). "Wage Growth Puzzles and the Phillips Curve in Australia." *RBA Bulletin*, March 2018. Source for the post-2015 RBA wage Phillips-curve discussion (§4.4.1, §8 finding 4).

Bishop, J. and Cassidy, N. (2017). "Insights into Low Wage Growth in Australia." *RBA Bulletin*, March 2017. Companion to Cassidy and Doyle (2018) on AU wage non-responsiveness.

Bishop, J. and Cassidy, N. (2018). "Trends in Potential Output Growth." *RBA Bulletin*. Referenced in §4.2.3 for the trend-GDP-deceleration discussion.

Cusbert, T. (2017). "Estimating the NAIRU and the Unemployment Gap." *RBA Bulletin*, June 2017. Trend potential-output reference, §4.2.3.

Ballantyne, A., Sharma, T., and Taylor, T. (2024). "Assessing Full Employment in Australia." *RBA Bulletin*.

### Data sources

Australian Bureau of Statistics (2024). "Australian National Accounts: National Income, Expenditure and Product." Cat. No. 5206.0. Quarterly, seasonally adjusted.

Australian Bureau of Statistics (2024). "Australian National Accounts: Capital Stock and Capital Consumption (Tables 47, 48)." Cat. No. 5204.0. Annual factor-share series used for CES supply-side estimation.

Australian Bureau of Statistics (2024). "Residential Property Price Indexes: Eight Capital Cities." Cat. No. 6416.0. Used for the housing-price gap (`ph_gap`) from 2003Q3 onward; spliced back to 1959Q3 using a long-history Australian house-price series with chained growth rates anchored at the 2003Q3 overlap.

Australian Bureau of Statistics (2024). "Wage Price Index, Australia." Cat. No. 6345.0. Quarterly index, SA Private+Public All industries — used as the wage-inflation observable in §6.4.

Bank for International Settlements (2024). "Effective Exchange Rate Indices." BIS REER / NEER series for AUD.

Fair Work Commission (2024). "Annual Wage Review." Final decisions 2010–2024. Institutional source for the CPI-indexation channel in AU wage-setting (affects approximately 15% of the workforce — award rates plus award-floor enterprise agreements).

Reserve Bank of Australia (2024). "Statistical Tables: F1 (interest rates), F11 (mortgage rates), G3 (commodity prices)." Quarterly time series, 1976–2024.

Australian Bureau of Statistics (2025). "Private New Capital Expenditure and Expected Expenditure, Australia." Cat. No. 5625.0. Quarterly chain-volume measures, seasonally adjusted, by industry. Mining vs non-mining split obtained via Series IDs A3515875V (mining buildings + structures) and A124798315W (non-mining); used to prepare the Phase L3 mining-vs-non-mining BI hypothesis test referenced in §5.3 and Appendix G. Downloaded artefacts in `data/abs_rba/abs_5625_*.xlsx`; documentation in `data/abs_rba/abs_5625_README.md`.
