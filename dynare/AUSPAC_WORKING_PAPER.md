---
output:
  html_document: default
  pdf_document: default
---
# The AU-PAC Model: A Semi-Structural Macroeconomic Model for Australia

## David Stephan

---


## Abstract

This paper presents AU-PAC, a semi-structural macroeconomic model for Australia adapting the FR-BDF framework of Lemoine et al. (2019, Banque de France WP #736), with the supply-side and estimation methodology of the Dubois et al. (2026, BdF WP #1044) update. Following the FRB/US modelling tradition, the model combines Polynomial Adjustment Costs (PAC) with explicit expectations and a CES supply block, with the aggregate (single-sector) labour–capital substitution elasticity $\sigma = 0.54$ estimated from the long-run labour first-order condition (distinct from the five-way-split non-mining-market CES elasticity $\sigma_{nm}=0.545$ introduced below). Expectations are formed as closed-form policy functions obtained from inversion of an estimated Expectation Satellite VAR (E-SAT), supplemented by per-block auxiliary regressions following wp1044 §3.2.3. AU-PAC contains **373 declared endogenous variables (418 with Dynare-generated auxiliaries), 80 exogenous shocks, and 553 parameters**, and is estimated on Australian quarterly data by equation-by-equation OLS following wp1044 §2.2. Relative to its single-sector antecedent, the model adds several structural generations. First, a **multi-sector industry split**: potential output is a five-way gross-value-added partition (mining 0.118, non-mining market ex-agriculture 0.583, non-market public 0.185, dwellings 0.093, agriculture 0.0213) — agriculture carved from the non-mining market block — that re-aggregates to the single-sector potential to machine precision ($\approx 5\times10^{-14}$), built on a mining capacity ratchet with capital-augmenting efficiency, a genuine nonlinear CES non-mining-market technology (substitution elasticity $\sigma_{nm}=0.545$ biting in the aggregator), and an input–output value-added bridge; the aggregate output gap becomes a weighted sector-gap identity, with a gap-as-residual flip ($\hat y^{au}=\ln Q - \ln Q^N$) so the realised gap is a production/demand-hybrid residual rather than a free accumulator. Second, a faithful port of the **FR-BDF two-step error-correction deflator system with permanent exchange-rate pass-through**. The earlier reduced-form deflator block left the consumer-price exchange-rate channel dead — a near-zero FX→CPI pass-through, with a perverse $-8.59$ OLS coefficient on the import-price flow term — and the port replaces it with FX-bearing price *levels*, carried as backward random-walk accumulators off the gap manifold, and recasts all eight deflators as two-step Engle–Granger error-correction equations. A permanent exchange-rate depreciation now passes through **permanently** to import ($+0.56$), energy ($+0.80$), export ($+0.68$), value-added ($+0.025$) and consumer ($+0.15$) price levels, while long-run money neutrality is preserved because the permanent FX channel is constructed orthogonal to the monetary shock. The central empirical finding is that **Australian exchange-rate pass-through is fast and near-complete at the border** (non-energy import short-run $0.55$, long-run $0.56$) **and low only at the consumer level** (a $0.23$ import weight in the consumption deflator, independently validated on Australian data) — locating the documented weak FX→CPI transmission *downstream of the dock* rather than at it. The third structural generation is a **rebuild that aligns the model with the ECB-BASE / ECB-MC expectations architecture**. The behavioural blocks now error-correct toward *trending* (difference-stationary, kind `dl`) theory targets — long-run coefficients imposed, short-run dynamics estimated — and expectations are formed, in the production configuration, by **VAR-based** beliefs (frozen closed-form policy-function expansions of an estimated companion VAR), which is the documented ECB-BASE default. The model now supports exactly **three** expectation regimes, selected at compile time by `-DREGIME=N`, whose comparison is itself a result: the production **VAR** regime (REGIME=0, purely backward, $\max|\mathrm{eig}(T)|=1.0$); **full model-consistent expectations** (REGIME=1, all present-value objects forward-looking); and a **HYBRID** regime (REGIME=2, the default of the BK gate) in which only the financial-market jumpers (the rate, UIP and real-long-rate present values) are forward-looking while the real side and the PAC adjustment stay VAR ($n_{\mathrm{exp}}=3$, $\max|\mathrm{eig}|=1.086982$). An early diagnosis held that full MCE was *intrinsically catastrophic* on a trending-target core (the forward-UIP present value collapsing the exchange-rate gap by $\approx 99\%$ for a 100bp shock); that diagnosis is **retired**. Two divergences from the ECB-(RE)BASE design (ECB WP 2965; Adjemian, Bokan, Darracq Pariès, Müller and Zimic 2024) had caused the blow-up — an un-normalised forward-UIP cumulant (loading $\approx 8.4$) and an explicit, overly powerful real-rate Euler channel in consumption ($\alpha_{c,r}=-0.95$, since demoted to $0$) — and once the UIP jumper is normalised to a discounted *average* rate gap and the real-rate channel demoted, full MCE is **bounded, determinate, and gate-passing**. Under the new wealth/income consumption arc (below) the regime ordering is monotonic in the degree of forward-lookingness — a 100bp tightening yields an output-gap trough of $-0.329\%$ under VAR, $-0.465\%$ under full MCE and $-0.482\%$ under HYBRID: the forward financial-market jumpers *amplify* transmission (HYBRID is the deepest, where only they are forward), and full MCE's additional real-side forward-smoothing only partly offsets that amplification, leaving full MCE deeper than the backward VAR but just shy of HYBRID. The production model **stays VAR** — the ECB-BASE-recognisable documented default — with the bounded full-MCE and HYBRID results sitting alongside it. The fourth structural generation, and the largest new content of this draft, is a **wealth/income → consumption arc** that gives the consumption block the full ECB-MC household income-and-wealth structure in gap space. Consumption now error-corrects toward an I(1) cointegrating target that carries wealth and permanent-income terms in ECB-MC `DE_HH_OCOR` form — a composite **wealth gap** (housing $\times 1.00$ plus financial wealth $\times 0.50$; NFA leg off) loaded at $a_{c,w}=0.05$ and the labour and transfer income gaps loaded at $\beta_{cl}=0.03$ and $\beta_{ct}=0.02$ (the property leg, wrong-signed on Australian data, is dropped) — so wealth carries a genuine long-run marginal propensity to consume for the first time, while the old short-run wealth term ($\alpha_{c,w}$) is **retired** to avoid double counting. The short-run equation carries three hand-to-mouth income legs — labour ($b_{HtM}=0.32$), transfer ($b_{HtM,tr}=0.05$) and property ($b_{HtM,pr}=0.05$) — fed by three estimated ECB-MC income-source processes: a labour-income gap, a transfer gap, and a property-income gap (dividends, rent and net interest, ABS 5206 = ECB `DE_HH_DINP`; $\rho_{prop}=0.644$, $t=7.2$, with a significant house-price valuation loading $\alpha_{prop,ph}=0.256$, $t=3.0$). A stock–flow-consistent saving→wealth loop closes the accounting: a household saving-rate gap ($s^H = \text{income} - \text{consumption}$, ECB `GSN`) feeds the financial-wealth *stock* gap (ECB `DE_HH_FWN`; $\rho_{fw}=0.802$, $t=13.7$, with a significant rate sensitivity $\alpha_{fw,i}=-0.675$, $t=-2.56$) through a saving inflow $\omega_{sav}=0.10$, so income → saving → wealth → consumption now forms a closed gap-space loop. A house-price boom raises the wealth gap $+0.67\%$, lifting real consumption $+0.18\%$ at quarter 8 and output $+0.059\%$ (all reverting); a financial-wealth boom lifts consumption $+0.032\%$; and a labour-income boom raises saving and hence financial wealth $+0.076\%$ — the SFC tie. A fifth generation bundles the **export and exchange-rate fixes** and the **native nominal aggregates**: the short-run export-vs-FX coefficient $b_{3,x}$ is corrected from a wrong-signed, insignificant Australian estimate ($-0.361$) to the wp1044 theory value $+0.10$, fixing two sign bugs (depreciation now raises exports, a commodity boom now expands rather than contracts GDP) and de-muting monetary transmission; a small calibrated FX competitiveness stabiliser ($\alpha_{s,nfa}=0.002$, the ECB `DE_NFAN` net-foreign-assets→FX→exports loop) is added, while the NFA→consumption channel stays off ($\kappa_{nfa}=0$, Australian-data rejected); and native first-class nominal expenditure aggregates ($\ln Y^{EN}, C^N, IB^N, IH^N, G^N, X^N, M^N$ plus the nominal trade balance) are carried as a report-only overlay ahead of a separate nominal-$P\cdot Q$ migration. Under the production VAR regime, a 100 basis point cash-rate tightening now produces a real-GDP ($\ln Q$) trough of $-0.324\%$ and an output-gap trough of $-0.329\%$, at quarters 7–8 — deeper and earlier than the prior draft's $-0.35\%$/$-0.081\%$ (quarter 40 / quarter 4), the wealth/income consumption arc, the $b_{3,x}$ export fix, and the 2026-06-22 ABS-data housing/consumption re-estimations having de-muted and pulled forward the real-side transmission — a deliberately *dimensionally honest* transmission in the central-to-lower part of the RBA model suite, with the AUD appreciating $-0.55\%$ at quarter 5, a near-flat CPI response of $-0.024$ %/q (the flat Australian Phillips curve), a small 10-year-yield move, and full long-run money neutrality: the cyclical and inflation variables revert to $\approx 0$ by quarter 200, and the real *levels* revert more slowly (to $\approx 0$ by quarter 1000–2000) with no permanent hysteresis. The cure that delivered this profile — replacing the free demand accumulator with a stationary output-gap AR, together with three sectoral-mapping corrections — also brings the model's responses to demand, fiscal, foreign-demand, cost-push, commodity and term-premium shocks to production grade, passing the full non-monetary stability gate (10 of 10). The production model is purely backward with a bounded linearised transition ($\max|\mathrm{eig}(T)| = 1.0$: unit roots for the I(1) levels, no explosive mode; $\max|\text{steady state}| = 0$). Because the production model runs in deviation/gap form — trending I(1) levels are carried alongside as bit-identical reporting companions, and the native trending-target solve is deferred behind an upstream Dynare 7.0 preprocessor limitation rather than an intrinsic Blanchard–Kahn property — its balanced-growth **levels steady state** is reconstructed offline as a set of great ratios (expenditure shares, the five-way GVA partition, capital and employment closures), with one disclosed calibration wedge — the gross value-added capital share ($\alpha_k = 0.45$) and the net accumulation share ($0.232$) that reconciles the two capital–output closures differ by $94\%$ — and two further disclosed divergences from ECB-BASE (an omitted self-employed sector and the offline level reconstruction). The current draft also documents a post-rebuild upgrade pass (2026-06): an **industry-blocks upgrade** — a resource-fiscal revenue satellite, a GNI/primary-income leg that debits the foreign-owned mining windfall from the current account, a cash-rate-anchored mortgage rate (88% cash-anchored), an endogenous household debt-service ratio, a rents-to-CPI channel, a population-pressure housing-demand state, a distributed mining time-to-build (mean lag 7.8 quarters), an estimated commodity-gap persistence ($\rho_{pcomgap}=0.745$), a China world-demand leg, and an estimated bulk-commodity export-price pass-through — together with a **dimensional-honesty pass** that removed a family of accidental $\times25$/$\times100$ cross-class couplings the earlier drafts' transmission had partly ridden on (the housing rate-forcing and housing-target seams, and a percent-internal mining block leaking $\times100$ into exports, imports and employment); and a **government rebuild** (behavioural government-consumption and -investment processes, level error-correction to potential, and a debt-stabilising transfer rule in a report-only financing block), alongside trending I(1) `dd`-levels infrastructure carried bit-identically alongside the stationary gaps in preparation for an eventual levels conversion. The honest 10% commodity boom is a slow capacity–export cycle peaking at $+0.27\%$ of GDP around quarter 21 with **no early contraction** — reinforcing the paper's standing finding that the Australian commodity-to-domestic-demand channel is genuinely weak — and the AUD appreciation is held at the ratified $-5.4\%$. Australia-specific features include an endogenous RBA Taylor rule, variable-rate mortgage transmission, commodity-price and commodity-currency channels, and the United States as the foreign bloc. The model is implemented in Dynare 7.0-arm64 (MATLAB R2026a).

---



## 1. Introduction

AU-PAC is a semi-structural model for the Australian economy in the FR-BDF tradition (Lemoine et al., 2019; Dubois et al., 2026): a system of long-run targets and Polynomial-Adjustment-Cost (PAC) short-run equations, closed by an explicit expectations satellite (E-SAT) whose inversion supplies the forward-looking present-value terms that enter each behavioural equation. The design goal is a model that is structural enough for policy counterfactuals and impulse-response analysis, yet estimated equation-by-equation on Australian data rather than calibrated wholesale from an overseas template. The methodological commitment, inherited from wp1044 §2.2, is that every behavioural coefficient the data can identify is estimated; parameters are imported from FR-BDF only where Australian data cannot separate them, and each such case is flagged.

This draft documents the model after four structural generations beyond the single-sector Phase-L2 replication. The first is an **industry split** that disaggregates supply, now into a **five-way GVA partition**: mining, non-mining market (ex-agriculture), the non-market sector (health, education, government), ownership of dwellings (a quasi-industry producing the imputed-rent flow), and agriculture (carved out of the non-mining market). Australia's terms-of-trade and the mining investment cycle are first-order drivers of the macroeconomy, and a single-sector potential cannot represent the fact that a commodity boom expands mining capacity (which is capital-intensive, import-heavy in its capex, and largely foreign-owned) very differently from how it affects the domestic non-mining economy. The split rebuilds potential output as the value-added-weighted sum of the five sectors — with VA weights mining $0.118$, non-mining market $0.583$, non-market $0.185$, dwellings $0.093$, and agriculture $0.021$ — carrying a mining capacity ratchet, a genuine nonlinear CES aggregator for the non-mining-market sector (the elasticity $\sigma_{nm}=0.545$ bites in the aggregator), and an input–output value-added bridge. The aggregate output gap is redefined as a gap-as-residual identity, $\hat y^{au}=\ln Q-\ln Q^{N}$ (the F2 flip), so that the realised gap is a production/demand residual rather than a free accumulator — all while preserving exact aggregation back to the single-sector potential and the model's Blanchard–Kahn stability.

The second generation is a **port of the FR-BDF two-step error-correction deflator system**, motivated by a specific failure of the earlier model. Australia's exchange rate barely passed through to consumer prices in the single-sector specification — the consumption deflator carried no error-correction structure, the import-deflator's only exchange-rate term came back wrong-signed at $-8.59$ in a contemporaneous flow regression, and the net FX→CPI pass-through was effectively zero. This is a known stylised fact for Australia, but the model encoded it as an absence of structure rather than as an estimated property. The port introduces the object the gap-model architecture was missing — an FX-bearing *price level* — as a backward random-walk accumulator that lives off the gap manifold (the same device the model already used for the foreign price level), and recasts all eight deflators as genuine FR-BDF two-step Engle–Granger error-correction equations that error-correct toward FX-bearing cointegrating targets. The result reconciles two properties that initially appear to conflict: permanent exchange-rate pass-through to nominal prices, and long-run monetary neutrality. They coexist because the permanent FX channel is driven by shocks orthogonal to the monetary shock, so a monetary-induced exchange-rate movement — which is transitory — produces no permanent price-level shift.

The exercise also yields a sharper empirical reading of Australian pass-through than the single-sector model could. Re-estimating the import, energy, export and consumption deflators as two-step ECMs on Australian data shows that pass-through *at the border* is fast and near-complete (the non-energy import price moves $0.55$ on impact and $0.56$ in the long run with the exchange rate), and that it is *only at the consumer level* that pass-through is weak — the consumption deflator places a $0.23$ weight on the import price, a value the model imports from FR-BDF but which Australian data independently validate. The weak FX→CPI transmission is therefore a phenomenon of the distribution-and-retail margin, not of the dock.

The third generation is a **rebuild that re-aligns the expectation architecture with ECB-BASE and its ECB-MC variant** — the model maintained by the authors of the PAC routines AU-PAC builds on. Two changes define it. First, the behavioural blocks are re-specified to error-correct toward *trending* difference-stationary targets (kind `dl` in the ECB nomenclature), with their long-run coefficients imposed from theory and their adjustment speeds and short-run dynamics estimated on Australian data — the coefficient policy ECB-BASE itself follows. Second, and consequentially, the production model's expectations are formed by a **VAR companion** rather than the forward-looking model-consistent jumpers of the earlier stationary-gap hybrid: this is the documented ECB-BASE default, and on a trending-target core it is a necessity rather than a stylistic choice. The model now carries exactly **three expectation regimes** as a single compile-time switch (`-DREGIME=N`): VAR (backward, the production default, REGIME=0), full model-consistent expectations (REGIME=1), and a hybrid in which only the financial-market jumpers are forward-looking while the real side and PAC adjustment remain VAR (REGIME=2). Their comparison (§7.3) is one of the paper's findings. An early diagnosis held full model-consistent expectations to be *intrinsically catastrophic* on the trending core; this draft **overturns** that. Two specific divergences from the ECB-(RE)BASE design (ECB WP 2965, Adjemian, Bokan, Darracq Pariès, Müller and Zimic 2024) — an un-normalised forward-UIP cumulant and an explicit real-rate Euler channel — drove the blow-up, and removing both makes full MCE **bounded and gate-passing** ($\hat y^{au}\,-0.46\%$, $s^{gap}\approx-2.6\%$, not $-99\%$). The regime ordering is monotonic in the degree of forward-lookingness — VAR $<$ full MCE $\lesssim$ HYBRID (VAR $\hat y^{au}\,-0.33\%$, full MCE $-0.46\%$, HYBRID $-0.48\%$): the financial-market jumpers amplify the monetary response (deepest in HYBRID, where only they are forward), and full MCE's additional real-side forward-smoothing only partly offsets that amplification, leaving full MCE deeper than the backward VAR but just shy of HYBRID. The production model is nonetheless kept on the **VAR** regime — the ECB-BASE documented default — with the bounded full-MCE and hybrid results presented alongside it. The rebuild also yields a genuine balanced-growth **levels steady state**, computed offline as a set of great ratios because the production model runs in deviation form, with the native trending-target solve deferred behind an upstream Dynare 7.0 preprocessor limitation rather than an intrinsic Blanchard–Kahn property (§7.1, §7.6). Monetary transmission is correspondingly re-stated: the VAR trending-`dl` model is a moderate propagator with a distinctive slow, domestic-demand-driven profile — an output-gap trough of $-0.329\%$ at Q8 (real GDP $-0.324\%$ at Q7, exchange-rate gap $-0.550\%$ at Q5), money-neutral with the gap and levels reverting over the long horizon (§7.2, §9.6). A path-B re-specification (a stationary output-gap AR replacing the free demand accumulator) together with three sectoral-mapping fixes brings the demand, fiscal, foreign-demand, cost-push, commodity and term-premium responses to production grade, passing the full non-monetary stability gate. We disclose the divergences this generation leaves open — an omitted self-employed sector, a $94\%$ gross-versus-net capital-share wedge, and the offline (rather than in-model) levels reconstruction — in §7.5.

The fourth generation, and the change this draft foregrounds, is a **wealth- and income-driven consumption arc** that ports the ECB-MC household structure into the consumption block in gap space (§4.5). The earlier model had no long-run wealth channel: consumption error-corrected toward a target that omitted household balance sheets. The rebuild adds, in layers, (A) a property-income gap (dividends, rent and net interest; ABS 5206, the ECB `DE_HH_DINP` object), (B) a financial-wealth gap (equities and superannuation; ABS 5232) which combines with the housing-price gap into a composite wealth gap (the ECB total wealth `TWR = FWN + HWN`), (C) a bounded *cointegrating* wealth and income loading placed in the I(1) consumption target itself (the ECB `DE_HH_OCOR` form), so that wealth now carries a genuine long-run marginal propensity to consume for the first time, and (D) a stock-flow-consistent saving$\to$wealth loop, in which the household saving-rate gap (income gaps net of consumption, the ECB `GSN = DIN - CON`) feeds the financial-wealth stock. Three distinct income sources — labour, transfers and property — drive both the short-run hand-to-mouth consumption legs and the long-run target. The earlier short-run wealth term is correspondingly *retired*: wealth now enters only the cointegrating target, as in ECB-MC, rather than the short-run equation. A house-price boom raises the wealth gap and lifts consumption and output ($\ln C\,+0.18\%$, $\hat y^{au}\,+0.059\%$, both reverting); the saving$\to$wealth tie closes the household-sector accounting in gap space.

The same generation corrects the **export and exchange-rate block** (§4.x). The short-run export-versus-exchange-rate coefficient `b3_x`, previously estimated wrong-signed and insignificant on Australian data at $-0.36$, is reset to its wp1044 theory value $+0.10$; the wrong sign had produced two transmission bugs (a depreciation that *lowered* exports, and a commodity boom that *contracted* GDP) and had inflated the net-foreign-asset response to a monetary shock four- to five-fold. The fix de-mutes monetary transmission (it started the de-muting that the subsequent ABS-data re-estimations completed; production trough $-0.257\to-0.329\%$, hybrid $-0.30\to-0.48\%$ across the full 2026-06 generation) and restores the expected commodity and depreciation signs. A small competitiveness stabiliser — net foreign assets feeding back to the exchange rate (the ECB `DE_NFAN` loop, calibrated at $0.002$) — is added, while the converse net-foreign-asset$\to$consumption channel is left switched off (it is rejected on Australian data and would break gap reversion). The draft also exposes **native nominal aggregates** ($\ln Y^{N}$, $\ln C^{N}$, $\ln I_{B}^{N}$, $\ln I_{H}^{N}$, $\ln G^{N}$, $\ln X^{N}$, $\ln M^{N}$ and the nominal trade balance) as a first-class report-only overlay, ahead of the separate nominal-$P\cdot Q$ migration; trending I(1) levels are carried alongside the stationary gaps as bit-identical `dd`-conversion infrastructure (§9.6).

These generations sit on top of a post-rebuild **industry-blocks upgrade and dimensional-honesty pass** (2026-06; §9.6): a three-tier programme that wires the resource-fiscal and foreign-income legs of a commodity boom, re-anchors the mortgage rate on the cash rate, endogenises the household debt-service ratio, builds the rents/population-pressure housing system, estimates the mining time-to-build and commodity-gap persistence, and adds the China world-demand leg — and, in the same pass, removes a family of accidental $\times25$/$\times100$ cross-class couplings that earlier headline IRFs had partly ridden on. The commodity IRF's former double-lobed profile is replaced by the honest $+0.27\%$ capacity–export cycle (`COUPLING_RESCALE_DECISION_2026-06-11.md`).

### Table 1.1: Model dimensions

| Quantity | Count | Note |
|---|---|---|
| Endogenous variables | **373** declared (418 with auxiliaries) | single-sector 180 → P3.6 split peak 226 → 264 after the ECB-BASE trending-`dl` rebuild → 259 after the 2026-06 deep-audit cleanup → **373** after the five-way industry split, the wealth/income consumption arc states (`wt_H_real_gap`, `tr_H_real_gap`, `prop_H_real_gap`, `fwstock_gap`, `wealth_gap`, `s_H_gap`), the native nominal aggregates, and the `dd`-levels infrastructure |
| Exogenous shocks | **80** | incl. `eps_pcm_f`, `eps_e_perm` (FR-BDF permanent FX/foreign-price shocks), the rebuild's trend/drift innovations, the income/wealth innovations (`eps_wtH`, `eps_tr`, `eps_prop`, `eps_fw`), and the nominal/farm/government innovations |
| Parameters | **553** | incl. the four FR-BDF ECM blocks, the VA-price RER closure, the rebuild's drift primitives `g_*`, the de-drift/NFA-share parameters, the consumption-arc loadings (`a_c_w`, `beta_cl`, `beta_ct`, the income-process and SFC parameters), and the export/FX fixes (`b3_x`, `alpha_s_nfa`) |
| Equations solved | 373 declared | + Dynare-generated `diff` and lag($\geq 2$) auxiliaries (45 aux; 418 total) |
| PAC behavioural blocks | 5 | value-added price, consumption, business investment, household investment, employment |
| Expectation regimes | 3 (compile-time, `-DREGIME=N`) | **VAR** (backward, production, REGIME=0; $\max|\mathrm{eig}(T)|=1.0$) · **full MCE** (REGIME=1, bounded/gate-passing after the D1/D2 fixes) · **HYBRID** (REGIME=2, financial-market jumpers forward only, $n_{\exp}=3$, $\max|\mathrm{eig}|=1.087$) — §2.2, §7.3 |
| Estimation sample | 1994Q1–2024Q4 | Australian quarterly (deflator/trade ECMs use longer ABS samples back to 1970/1980) |
| Stability (VAR production) | purely backward; $\max|\mathrm{eig}(T)|=1.0$ | unit roots for the I(1) levels, no explosive mode; $\max|\text{steady state}|=0$; $\lambda_{\text{hyst}}=0$ (money-neutral) |

The dimensions, all impulse-response numbers, and the estimation coefficients quoted throughout are regenerated from the live production model `dynare/au_pac.mod` (compiled at its production REGIME=0) and the committed estimation artifacts. Figures cited in the prior single-sector draft (180 endogenous variables, 53 shocks, a $-0.144\%$ monetary trough), the intermediate stationary-gap hybrid draft (220 / 61 / 447, $n_{\exp}=5$, a $-0.115\%$ trough), and the 2026-06 industry-blocks draft (259 / 69 / 479, a $-0.081\%$ trough) are all **superseded** by the five-way industry split, the wealth/income consumption arc, and the export/FX fixes documented here, which together yield **373 declared endogenous variables, 80 exogenous shocks, and 553 parameters**, and a production monetary output-gap trough of $-0.329\%$.

### Software and implementation

The model is implemented in Dynare 7.0-arm64 under MATLAB R2026a. PAC block parameters are estimated by iterative OLS on block-specific structural equations (the wp1044 methodology, §3 and §6); the four new deflator error-correction speeds and short-run pass-throughs are estimated by two-step Engle–Granger on ABS 5206 implicit price deflators and RBA exchange-rate and commodity series (§4.9, §6). Shock standard deviations are calibrated from OLS residuals. The verification toolchain re-confirms stability, long-run neutrality, and the impulse responses after any parameter or equation edit: `check_bk_var.m` gates the production VAR regime (`-DREGIME=0`, purely backward — bounded transition $\max|\mathrm{eig}(T)|\le1$ plus an IRF-magnitude bound), `check_bk.m` gates the forward regimes (`-DREGIME=1` full MCE and the default `-DREGIME=2` hybrid; Blanchard–Kahn $n_{\exp}=n_{\mathrm{fwd}}$ plus the magnitude bound), `levels_ss.m` reconstructs the offline balanced-growth great ratios, and `gen_var_irfs.m` / `extract_regime_irfs.m` / `compare_irf.m` regenerate and cross-compare the regime impulse responses.

### Paper outline

Section 2 gives a bird's-eye view of the model's structure, expectation regimes, and transmission channels. Section 3 sets out the expectation-formation and PAC framework and the Phase-L2 estimation methodology. Section 4 specifies each block, including the five-way supply block (§4.2), the wealth- and income-driven consumption block (§4.5), the FR-BDF two-step ECM deflator system (§4.9), and the modelling choices and deviations from FR-BDF (§4.12–4.13). Section 5 collects cross-block findings, including the exchange-rate-pass-through result. Section 6 documents the estimation, with the patch-by-patch development history consolidated into the methodology-evolution appendix. Section 7 reports the model's properties — the offline balanced-growth levels steady state and great ratios (§7.1), the headline VAR trending-`dl` monetary transmission and its comparison against the RBA model suite (§7.2), the three-regime expectation comparison and the model-consistent-expectations verdict (§7.3), permanent exchange-rate pass-through (§7.4), the responses to other shocks (§7.5), and the disclosed divergences from ECB-BASE (§7.6). Section 8 concludes; Section 9 catalogues the Australia-specific features. Appendices give the complete variable, shock, and parameter lists, the growth- and money-neutrality proofs, an identification analysis, and the business-investment PAC-rejection study.




## 2. Bird's-Eye View

### 2.1 Model structure

AU-PAC is organized into interconnected blocks, with expectations playing a role in most behavioural equations. Relative to earlier single-sector versions of this paper, the production block has been split into **five gross-value-added branches** — mining, non-mining market, non-market public services, ownership of dwellings, and agriculture — and the deflator system has been ported to the FR-BDF two-step error-correction form with FX-bearing price levels. Both changes are reflected in the diagram below. A subsequent **ECB-BASE-alignment rebuild** then re-specified the behavioural blocks to error-correct toward trending (difference-stationary, kind `dl`) targets and switched the production model's expectations from the forward-looking model-consistent jumpers of the earlier hybrid to a **VAR companion** (the ECB-BASE default; §2.2). The expectations box in the diagram is therefore the production VAR by default, with the model-consistent regimes available as a compile-time switch. A further generation of work then built out the **household wealth/income → consumption arc** (an ECB-MC-style OCOR cointegrating target with housing and financial wealth plus three labour/transfer/property income sources, closed by a stock-flow-consistent saving→wealth loop; §4.5) and corrected the export–FX block (§2.3), so that consumption now carries a genuine long-run marginal propensity to consume out of wealth for the first time.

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
    E-SAT (12-eq VAR, carries             - Consumption: OCOR wealth/income target (PAC)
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
    (bridge equation)                     - Five-way GVA potential partition
                                          - GDP expenditure identity
                                          - Bridge to IS curve (lambda_dom = 0.40)
```

*Figure 2.1: Model block diagram. Variables directly affected by expectations appear throughout: the surviving PAC equations, the term structure, exchange rate, wage Phillips curve (PV of unemployment), and the consumption target (now an OCOR wealth/income cointegrating target; §4.5). The five live belief-VARs now carry the **non-mining gap** $\hat{y}^{nm}$ together with the **mining utilisation gap** $q^{m,gap}$ in place of the single aggregate gap.*

**Five-branch potential output.** Long-run output is partitioned five ways across gross value added, with chain-volume shares that sum to unity:

| Branch | Share | Treatment |
|--------|-------|-----------|
| Mining | 0.118 | Supply-determined core (no PAC, rate-insensitive) |
| Non-mining market (ex-agriculture) | 0.583 | Demand-determined FR-BDF nonlinear CES + factor FOCs + PAC |
| Non-market public services | 0.185 | Separate statistical trend |
| Ownership of dwellings | 0.093 | Separate statistical trend (quasi-industry, production-of-rent) |
| Agriculture | 0.021 | Carved from non-mining market; weather/world-price driven |

The aggregate gap is recovered as a **residual** under the F2 gap-as-residual flip — $\hat{y}^{au}_t = \ln Q_t - \ln Q\!N_t$, with $\ln Q\!N_t$ the value-added-weighted sum of the branch potentials and $\ln Q_t$ the bottom-up output — so the realized gap is a residual rather than an accumulator. The non-mining-market potential is a **genuine nonlinear CES** aggregator (the elasticity $\sigma_{nm}=0.545$, $t=12.9$, bites inside the aggregator rather than collapsing to Cobb-Douglas). Up to that residual reconciliation, the gap remains the share-weighted combination of the branch gaps,

$$\hat{y}^{au}_t = w^m \, q^{m,gap}_t + w^{nm}\,\hat{y}^{nm}_t + w^{nmk}\,\hat{y}^{nmk,gap}_t + w^{dw}\,\hat{y}^{dw,gap}_t + w^{ag}\,\hat{y}^{ag,gap}_t,$$

with $w^m=0.118$, $w^{nm}=0.583$, $w^{nmk}=0.185$, $w^{dw}=0.093$, $w^{ag}=0.021$ (au_pac.mod). The non-market and dwellings gaps move one-for-one with $\hat{y}^{nm}$. The non-mining gap evolves by **additive narrowing** off the stable aggregate-demand law,

$$\hat{y}^{nm}_t = \hat{y}^{nm}_{t-1} + \hat{y}^{dom}_t - w_{ib}\,w_{ib}^{m}\,\dot{i}_b^{m} + \varepsilon^q_t,$$

(au_pac.mod:1512). Mining value added reaches GDP through the **supply side only** — via the mining-capacity term $w^m \ln Q\!N^m_t$ — so resource exports do not enter the gap law a second time on the demand side. The mining-capex term nets out the mining component that the composite domestic-demand aggregate $\hat{y}^{dom}$ would otherwise double-carry. A reconciliation identity $\ln Q\!N^{recon}_t \equiv \ln Q\!N_t$ holds to $\sim 10^{-13}$.

**Mining supply core.** The mining branch is a thin, no-PAC, rate-insensitive block: a commodity/terms-of-trade gap (`pcom_gap`, estimated AR persistence $\rho_{pcomgap}=0.745$) drives a mining-investment error-correction equation on the **quasi-rent cash flow** (ECM speed $b_0^{ibm}=0.127$, commodity loading significant at $t=2.06$ under the jointly re-estimated persistence; rate sensitivity $\sigma_{ibm}=0$, i.e. mining capex is rate-insensitive in the AU data); mining capital then ratchets capacity via a **distributed time-to-build**, $\dot{y}^{\star,m}_t = \kappa_{qk}^{m}\,\bigl(\sum_{j=4}^{16} w_j\,\dot{k}^m_{t-j} + \dot{tfp}_t\bigr)$ with $\sum_j w_j = 1$ (estimated gamma-decay profile, mean lag 7.8 quarters) and $\kappa_{qk}^{m}=0.51 < 1$ (decreasing returns to reproducible mining capital). The mining utilisation gap follows

$$q^{m,gap}_t = 0.6352\, q^{m,gap}_{t-1} + \psi_{qm,wd}\,\hat y^{us}_{t-1} + \varepsilon^{q,m}_t, \qquad \psi_{qm,wd}=0.199\ (t=2.21),$$

(a quantity world-demand rationing leg; the commodity-*price* leg remains zero — supply-constrained), and the mining VA deflator carries an estimated bulk-commodity pass-through, $\pi^{Q,m}_t = 0.22\,\pi^{Q,m}_{t-1} + 1.22\,\dot{p}^{com}_t$ (ABS 6457 bulk export price index, $t=20.9$). The block is **fraction-internal** after the 2026-06 coupling rescale, with explicit unit seams at its percent-class boundaries (§9.6).

The compiled model has **373 declared endogenous variables (418 with Dynare auxiliaries), 80 exogenous shocks, and 553 parameters**. The growth since the earlier 259/69/479 draft reflects the industry five-way split, the native nominal aggregates, the wealth/income → consumption arc states, and the dd-levels infrastructure (§2.1, §4.5). In its production VAR configuration the model is purely backward (no forward jumpers), and the linearised transition is bounded — $\max|\mathrm{eig}(T)|=1.0$ (unit roots for the I(1) levels, no explosive mode), $\max|\text{steady state}|=0$ (a pure gap/deviation model) — with the long run money-neutral ($\lambda_{\text{hyst}}=0$). Under the forward (full-MCE/HYBRID) regimes the standard Blanchard–Kahn rank condition applies instead; the regime scheme is set out in §2.2.

### 2.2 Expectation regimes

Expectations enter through five present-value (PV) objects — the permanent-income PV $pv_{yh}$ (consumption target), the unemployment PV $pv_{u,gap}$ (wage Phillips curve), the term-structure PV $pv_i$ (10-year yield), the forward-UIP PV $pv_{i,uip}$ (exchange rate), and the mortgage long-rate PV $pv_{r,lh,gap}$ — together with the PAC belief expansions $h_{pac}$ that feed the five behavioural blocks. Each PV object can be formed two ways: **VAR-based** (a frozen closed-form expansion in lagged states, read off an estimated companion VAR) or **model-consistent** (a genuine forward-looking jumper). A single compile-time switch `-DREGIME=N` — with per-object overrides `PVMODE_*` derived from it — selects the configuration, so the *same* `au_pac.mod` solves under any of **three** named regimes:

### Table 2.1: Three expectation regimes

| Regime | $pv_{yh}$, $pv_{u,gap}$ | $pv_i$, $pv_{i,uip}$, $pv_{r,lh,gap}$ | Forward jumpers | $\max|\mathrm{eig}|$ | Stability gate | Status |
|--------|------------------------|----------------------------------------|-----------------|----------|----------------|--------|
| **VAR** (REGIME=0) | VAR | VAR | 0 | 1.000000 | `check_bk_var.m` | **production** (ECB-BASE default) |
| **Full MCE** (REGIME=1) | model-consistent | model-consistent | 10 | 1.962 | `check_bk.m` | **bounded / gate-passing** after the D1/D2 fixes |
| **HYBRID** (REGIME=2) | VAR | model-consistent | 3 | 1.086982 | `check_bk.m` | usable **financial-forward** option ($n_{\text{exp}}{=}n_{\text{fwd}}{=}3$) |

The production model is the **VAR** regime — the documented ECB-BASE default, in which every PV object and every PAC block forms expectations from the frozen VAR companion and the model is purely backward. This choice aligns the production model with the ECB-BASE documented default rather than the earlier draft's stationary-gap **hybrid**. It is a faithfulness choice, not a necessity forced by an unusable forward route: both forward configurations are now bounded and gate-passing. The earlier draft's four-regime taxonomy (VAR / selective-MCE "O2" / full-MCE / MCE-PAC) and its "full-MCE is intrinsically catastrophic ($s^{gap}\approx-99\%$)" framing are **retired**: the selective-MCE and MCE-PAC variants are now subsumed into the single HYBRID configuration, and full MCE is bounded. Two facts establish the current taxonomy (full detail in §7.3). **(i) Full MCE is bounded.** What once drove a 100bp tightening to $s^{gap}\approx-99\%$ and the output gap to $\approx-4.1\%$ was two divergences from the ECB-(RE)BASE design (ECB WP 2965): an un-normalised forward-UIP cumulant $pv_{i,uip}=(1-\beta_{uip}\lambda_i)^{-1}\,b^{i,gap}\approx 8.4\,b^{i,gap}$ at a near-unit-root belief rate, and an explicit real-rate Euler channel in consumption ($\alpha_{c,r}=-0.95$). The 2026-06 re-spec of $s^{gap}$ (UIP loading normalised, $\alpha_{c,r}$ demoted to $0$) makes full MCE **bounded and gate-passing** — $\hat y^{au}\,-0.465\%$, with $n_{\text{exp}}=10$ and $\max|\mathrm{eig}|=1.962$ (§7.3). **(ii) HYBRID is the usable forward configuration** — only the three financial-market PVs ($pv_i$, $pv_{i,uip}$, $pv_{r,lh,gap}$) are forward-looking jumpers, while the real-side income/unemployment PVs and the PAC blocks stay VAR. It passes `check_bk.m` with $n_{\text{exp}}=n_{\text{fwd}}=3$ and $\max|\mathrm{eig}|=1.086982$. The production VAR's stability is gated not by a Blanchard–Kahn rank count (there are no forward variables) but by a bounded linearised transition ($\max|\mathrm{eig}(T)|\le1$) together with an IRF-magnitude bound (`check_bk_var.m`); the two forward regimes are gated separately by `check_bk.m` (Blanchard–Kahn plus the magnitude bound), which they both pass.

The belief companion itself was re-specified in the rebuild. Its policy-rate row now carries a *fast* belief rate $\lambda_i^{\text{belief}}=0.1$, decoupled from the live policy persistence ($0.9576$); this shrinks the present-value loadings — the $pv_{i,uip}$ coefficient collapses from $+8.0$ to $+0.1$ — and removes the dominant FX/rate present-value blow-up that an un-re-specified VAR would inherit ($s^{gap}$ $-95.9\%\to-0.38\%$). This is a **deliberate departure from the FR-BDF/ECB-MC belief–live-consistency convention**, in which the satellite's policy-rate row reproduces the model's own rule (FR-BDF eq. 93 is literally the E-SAT core short-rate equation); here the agents' belief about rate persistence ($0.1$, half-life $0.30$q) is detuned from the live RBA rule ($0.9576$, half-life $16$q) precisely to break the $i^{gap}\!\to\!pv_{i,uip}\!\to\!s^{gap}\!\to\!$ trade $\to\hat{y}\to$ Taylor resonance that a consistent belief would re-ignite ($78$–$131\times$ amplification of the present-value loadings). The detuning is internally consistent — the belief layer is **one-way coupled**: the live general-equilibrium states never feed the companion (the eight GE-feedback gaps are read from insulated shadow states $b_*$ that bake $\lambda_i^{\text{belief}}$), so the frozen $h$-vectors, the $b_*$ laws and the companion are all at $0.1$ together and no live equation outside the present-value chain inherits the belief rate. The five live belief-VARs continue to carry, as in the industry split, the **non-mining gap** $\hat{y}^{nm}$ jointly with the **mining utilisation gap** $q^{m,gap}$ in place of the single aggregate gap; the clone factor-demand blocks key off $\hat{y}^{nm}$, while the surviving household blocks ($pac_c$, $pac_{ih}$) discount the non-mining/mining combination. Two structural objects sit **outside** the belief-VAR by construction: the VA-price↔real-RER closure (§2.3, channel P-F) is a backward error-correction term that bypasses $\widehat{piQ}$ and the belief-VAR; and the FX-bearing price **levels** that drive the import/export/consumer deflator ECMs are random-walk accumulators carried off the gap manifold, entering only stationary cointegrating-target *differences*. Neither appears on a jumper or belief-VAR right-hand side, so neither affects the regime stability count. A third, related simplification is by design: the belief companion forecasts the *gap* targets but **omits the long-run level content that the live PAC hosts error-correct toward** — the I(1) potential-output term in the consumption target, the household wealth/permanent-income legs, and the WACC-spread + term-premium components of the business-investment user cost ($rKB$) and the house-price/Tobin-Q term in dwelling investment ($ih$). The hosts still error-correct toward the *full realised* target levels (which retain that content); only the forward forecast-of-the-change is blind to it. Closing this seam would require the ECB device-A construction (the trend held external to the present-value sum), which is Blanchard–Kahn-infeasible to retrofit on the stationary-gap manifold; ECB-MC itself omits the house-price state from its residential-investment belief, so the simplification is within the reference family.

### 2.3 Key transmission channels

The interest-rate, exchange-rate, mortgage, expectations, wage-price and permanent-income channels are unchanged in *structure* from earlier versions, but the ECB-BASE rebuild changed how expectations are formed *within* them: in the production VAR regime the four financial/labour present values ($pv_i$, $pv_{i,uip}$, $pv_{u,gap}$, $pv_{yh}$) are frozen VAR expansions rather than forward-looking jumpers, so the exchange-rate channel carries no forward-NPV amplification. This is why the production exchange-rate response to a 100bp tightening is a moderate $s^{gap}\,-0.38\%$ (§7.2), against the $-0.99\%$ the retired forward-NPV hybrid produced. Two later changes added depth to the real side. First, the **wealth/income → consumption arc** (new in this revision) gives consumption a long-run cointegrating MPC out of housing and financial wealth (§4.5), so a tightening now propagates through a genuine wealth/income channel as well as the permanent-income target; this de-mutes the real-side IRF. Second, correcting the short-run export-vs-FX elasticity $b_3^x$ from a wrong-signed estimate to its theory value (§2.3, FX block) removed two sign bugs and further de-muted transmission, moving the production output-gap trough from the earlier $-0.081\%$ to $-0.2718\%$ (§7.2). The FR-BDF pricing port separately **adds** a genuine exchange-rate → import-price → consumer-price channel (the bottom row of Table 2.2), which the previous gap-model deflator specification had effectively severed (a permanent FX move passed through to consumer prices at $\approx 0$). The pass-through coefficients in the last column are the **permanent** pass-throughs at horizon Q200, measured from a $+1$-std permanent depreciation (`eps_e_perm`), under which the real economy is untouched ($\ln Q$, $s^{gap}$, $\hat{y}^{au}$ all revert to $\approx 0$ at Q200).

### Table 2.2: Monetary policy transmission channels

| Channel | Mechanism | Key equations | Key parameters |
|---------|-----------|---------------|----------------|
| Interest rate | Short rate -> 10Y yield -> WACC -> user cost -> business investment | eqs (48)-(50), (55) | kappa_10=0.97, sigma_ces=0.5366 |
| Exchange rate | Short rate -> $pv_{i,uip}$ (frozen-VAR present value of the policy-rate gap, $\lambda_i^{\text{belief}}=0.1$) -> UIP -> AUD appreciation -> exports/imports, with an NFA→competitiveness stabiliser | §4.10.3, eq (54) | β_uip=0.92, ρ_s=0.775, α_s_uip=0.15, α_s_π=0.05, β_s_tot=0.0003, α_s_nfa=0.002 |
| **Exchange rate -> import -> consumer price** | FX-bearing levels (`pcm_aud_level`, `p_oil_aud_level`) -> import-price ECM `pi_m_ne` -> consumption-deflator ECM toward `p_C_star = (1−ω_pc)·pQ_nm + ω_pc·p_M_ne` | eqs `pi_m_ne` (au_pac.mod:2047), `def_p_C_star_level` (:1551), `pi_c` (:2075) | b_sr_pm=0.55, b_ECM_pm_ne=0.026, ω_pc=0.23, b_ECM_pc=0.089 |
| Mortgage / cash-flow | Short rate -> mortgage rate (88% cash-anchored) -> housing investment + household debt service (endogenous DSR) | eqs (56), (38); §4.10.5, §4.10.7 | omega_lh=0.88, rho_lh=0.80, spread_lh=0.685, kappa_mort=0.048, d2y_ss=5.91 |
| Expectations | Short rate enters E-SAT -> all h-vectors shift | var_model block | All a_X_Y auxiliary params |
| Wage-price | Output gap -> unemployment PV -> wages -> ULC -> VA price | eqs (30), (28), (29) | kappa_w=34.32, gamma_ulc_nm=0.3543 |
| Permanent income | Output gap -> PV of future income -> consumption target | eqs (33), (34) | beta_c=0.95, kappa_inc=0.050 |
| **Wealth / income (OCOR)** | Housing + financial wealth and labour/transfer income -> I(1) consumption target $\hat c$ (cointegrating MPC out of wealth); 3 HtM income legs in the short run; SFC saving->wealth loop | §4.5; eqs `c_hat`, `diff(ln_c_level)`, `wealth_gap`, `fwstock_gap`, `s_H_gap` | a_c_w=0.05, beta_cl=0.03, beta_ct=0.02, b_HtM=0.32, b_HtM_tr=0.05, b_HtM_pr=0.05, omega_sav=0.10 |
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

#### Estimation (historical Bayesian posterior; superseded by the OLS pivot)

E-SAT was originally estimated using Bayesian methods (Metropolis-Hastings, 50,000 draws, 2 chains) on quarterly Australian data from 1993Q1 to 2024Q4; Table 3.1 reports that posterior. **This Bayesian/MCMC pipeline was retired project-wide in the OLS pivot** (§4.11.6, Appendix E1 §E1.1): the production belief-VAR coefficients are now equation-by-equation OLS estimates (or, where unidentified, calibrated), written back verbatim into `au_pac.mod`. Table 3.1 is therefore the *historical* posterior, retained for provenance — it is **not** the production calibration, and several entries differ materially (see the reconciliation note below).

### Table 3.1: E-SAT posterior estimates (historical MH pipeline — see reconciliation note)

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

**Reconciliation note (production calibration vs Table 3.1).** Under the OLS pivot the production model writes back the following equation-by-equation OLS / calibrated values, which differ from the historical MH posteriors above: `sigma_q` $0.166\to\mathbf{0.0648}$ (real-rate IS slope; note this is a cross-class percent-on-percent coupling re-scaled ~$100\times$ in the effective fraction-unit application, so the effective belief response is *not* smaller), `lambda_q` $0.448\to\mathbf{0.6959}$, `beta_i` $0.135\to\mathbf{0.0837}$, and `kappa_pi` $+0.058\to\mathbf{-0.0336}$ (the AU OLS Phillips slope is insignificant and wrong-signed; it is kept under the "never impose a stylised fact against the estimate" rule, §4.11). The Taylor-inertia row is dual: the *live* RBA rule uses `lambda_i`$=\mathbf{0.9576}$ while the *belief companion* is detuned to `lambda_i`$^{\text{belief}}=\mathbf{0.1}$ (§2.2). `delta` ($0.199$), `alpha_i` ($0.279\!\approx\!0.3001$) and `lambda_pi` ($0.263\!\approx\!0.2588$) are effectively unchanged. The belief companion is thus a single-equation-OLS / calibrated reduced form, **not** a system-Bayesian (Normal-inverse-Wishart SUR) estimate as the ECB-MC / FR-BDF satellites are — a deliberate methodological choice, not an oversight.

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

#### The multi-sector belief state (P3.6 industry split, now five-way)

The single most consequential change to the belief layer relative to the original single-sector draft is that the agents' output-gap belief is now **multi-sector**. Following the P3.6 industry split and the subsequent agriculture carve-out (§§1–3), the aggregate Australian output gap is no longer a primitive state in the belief VAR. Instead the companion matrix carries the sectoral real-gap states — the **non-mining-market gap** $\hat{y}^{nm}_t$, the **mining utilisation gap** $\hat{q}^{m,gap}_t$, the **non-market (public) gap** $\hat{y}^{nmk}_t$, and the **dwellings gap** $\hat{y}^{dw}_t$ — and the headline aggregate gap re-enters as a *non-`var_model` linear-combination alias*

$$\hat{y}^{au}_t \;=\; w^{m}_{qn}\,\hat{q}^{m,gap}_t \;+\; w^{nm}_{qn}\,\hat{y}^{nm}_t \;+\; w^{nmk}_{qn}\,\hat{y}^{nmk}_t \;+\; w^{dw}_{qn}\,\hat{y}^{dw}_t,$$

with the GVA weights $w^{m}_{qn}=0.118$, $w^{nm}_{qn}=0.583$ (non-mining-market ex-agriculture), $w^{nmk}_{qn}=0.185$ (non-market public), $w^{dw}_{qn}=0.093$ (ownership of dwellings), and the carved agriculture share $w^{ag}_{qn}=0.0213$ entering the realized GDP identity directly (`def_yhat_au`, `aux/aux_consumption.mod:138`). This is the full five-way value-added partition of §1.1 (mining + non-mining-market + non-market + dwellings + agriculture); the belief companion carries the four cyclical sector gaps while the near-acyclical agriculture leg loads the realized aggregate without its own belief state. This extends the P3.1 demote/alias pattern so that the aggregate gap can appear contemporaneously in the PAC host equations without being a companion-matrix self-reference. The cyclical gaps obey distinct laws of motion (the non-mining and mining laws are shown here; the non-market and dwellings legs are near-acyclical AR(1) processes, $\rho_{nmk}=0.2134$, $\rho_{dw}=0.945$):

$$\hat{y}^{nm}_t = \lambda_q\,\hat{y}^{nm}_{t-1} - \sigma_q(i^{gap}_{t-1}-\pi^{gap}_{t-1}) + \delta\,\hat{y}^{US}_{t-1} + \varepsilon^q_t$$

$$\hat{q}^{m,gap}_t = \rho_{qm}\,\hat{q}^{m,gap}_{t-1} + \psi_{qm}\,\dot{p}^{com}_{t-1} + \psi^{wd}_{qm}\,\hat{y}^{US}_{t-1} + \varepsilon^{q,m}_t,\qquad \rho_{qm}=0.6352,\ \psi_{qm}=0,\ \psi^{wd}_{qm}=0.1987$$

The non-mining-market gap follows the old E-SAT IS law (it is rate-sensitive); the mining gap is a near-acyclical real AR with no direct commodity-price response ($\psi_{qm}=0$), driven only by a world-demand leg ($\psi^{wd}_{qm}=0.1987$ on $\hat{y}^{US}$), and is *rate-insensitive*. The policy, Phillips, and Okun belief blocks load on the **aggregate combination lagged**, $\big(w^{m}_{qn}\hat{q}^{m,gap}_{t-1}+w^{nm}_{qn}\hat{y}^{nm}_{t-1}+w^{nmk}_{qn}\hat{y}^{nmk}_{t-1}+w^{dw}_{qn}\hat{y}^{dw}_{t-1}\big)$, so monetary feedback is preserved at the aggregate level; the factor-demand and VA-price *targets* (e.g. $\hat{\pi}^{Q}_t$, the `piQ_hat` projection) load on the **non-mining gap** $\hat{y}^{nm}_{t-1}$ alone, because those equations now drive non-mining sector levels (§3.5).

The economic effect of the split on the belief layer is small but real. Re-printing the belief VARs under the multi-gap structure, the frozen single-sector $\hat{y}^{au}$ h-vector loading splits *proportionally* across the four sector pieces (the non-mining piece carries the bulk, $\approx w^{nm}_{qn}$; the mining, non-market, and dwellings pieces enter mainly through the policy channel); because $\hat{q}^{m,gap}$, $\hat{y}^{nmk}$, and $\hat{y}^{dw}$ follow the slower sector ARs rather than the IS law, the regenerated aggregate-equivalent loading drifts from the frozen single-sector value by only $7\times10^{-5}$ to $3\times10^{-4}$, and other companion-matrix entries by $3\times10^{-4}$ to $1\times10^{-3}$. The belief layer is therefore a *bounded* change; the headline economic divergence in the IRFs comes from the structural surgery (the additive narrowing, the FR-BDF pricing port, and the wealth/income→consumption arc of §4.5), not from the belief rewrite.

The enriched system is declared as a single `var_model` in Dynare. The live consumption-block declaration (`aux/aux_consumption.mod:102`) orders the four sector-gap states first, and now also carries the **labour-income belief state** `var_wt_H_real_gap` (see §3.2 below and the wealth/income consumption arc of §4.5):

```
var_model(model_name = esat_consumption,
    eqtags = ['var_yhat_nm', 'var_q_m_gap',           // 4 real-gap states (5-way split,
              'var_yhat_nmk_gap', 'var_yhat_dw_gap',  //   ag carved into the realized identity)
              'var_i_gap', 'var_pi_au_gap', 'var_u_gap',
              'var_yhat_us', 'var_pi_us_gap',          // foreign + policy states
              'var_ibar', 'var_pibar_au', 'var_pibar_us',
              'var_piQ', 'var_pi_m', 'var_dln_pcom',
              'var_tau_PAYG_gap',
              'var_wt_H_real_gap',                      // NEW: labour-income gap belief state
              'var_yh', 'var_c']);
```

**Five PAC equations are LIVE under the production model** and share belief VARs built on this multi-gap structure: the two household blocks (`pac_c` consumption, `pac_ih` housing investment), which stay aggregate and discount the combination $\hat{y}^{au}$, and three non-mining clones (`pac_pQ_nm` VA-price, `pac_n_nm` employment, `pac_ib_nm` business investment), which key off the non-mining gap $\hat{y}^{nm}$ and drive the non-mining sector levels. The three single-sector aggregate factor-demand blocks (`pac_pQ`/`pac_n`/`pac_ib`) are *retired* into sector composites (§3.5); their aux files are retained and re-printed only as the round-trip oracle that verifies the rewrite machinery. The consumption belief VAR is the one block whose companion was *extended* by the wealth/income arc: it now carries `var_wt_H_real_gap` (the household labour-income gap) as a forecastable state that the `pac_expectation_pac_c` row loads directly (`au_pac.mod:1735`), while the transfer/property income gaps, the wealth composite, and the financial-wealth stock enter the *realized* consumption laws only — a documented belief seam (§4.5).

### Table 3.3: Enriched var_model equations (companion matrix)

The companion below is shown for the **consumption** belief block (`esat_consumption`), the largest live companion and the one extended by the wealth/income arc; the other four live blocks share the same state ordering through `var_tau_PAYG_gap` and substitute their own target projection (e.g. `var_piQ_hat` for the VA-price clone) for the consumption-specific `var_wt_H_real_gap` / `var_yh` / `var_c` tail.

| # | Tag | Variable | Equation type | wp736 ref |
|---|-----|----------|--------------|------------|
| 1 | var_yhat_nm | yhat_nm | Non-mining-market IS curve (lagged) | E-SAT eq 1 |
| 2 | var_q_m_gap | q_m_gap | Mining utilisation AR (psi_qm=0; world-demand leg psi_qm_wd=0.1987) | §2 mining block |
| 3 | var_yhat_nmk_gap | yhat_nmk_gap | Non-market (public) gap AR(1), rho_nmk=0.2134 (near-acyclical) | §2 non-market block |
| 4 | var_yhat_dw_gap | yhat_dw_gap | Dwellings gap AR(1), rho_dw=0.945 (slow) | §2 dwellings block |
| 5 | var_i_gap | i_gap | Taylor rule (lagged, on 4-way combination) | E-SAT eq 3 |
| 6 | var_pi_au_gap | pi_au_gap | Phillips curve (lagged, on combination) | E-SAT eq 2 |
| 7 | var_u_gap | u_gap | Okun's law (on combination) | Table 4.5.2 |
| 8 | var_yhat_us | yhat_us | US IS (AR(1)) | E-SAT eq 4 |
| 9 | var_pi_us_gap | pi_us_gap | US Phillips (AR(1)) | E-SAT eq 5 |
| 10–12 | var_ibar / var_pibar_au / var_pibar_us | anchors | LR-rate / AU- / US-target AR(1) | E-SAT eqs 6–8 |
| 13 | var_piQ | piQ | VA-inflation reduced form | Table 4.4.4 |
| 14 | var_pi_m | pi_m | Import-price reduced form | — |
| 15 | var_dln_pcom | dln_pcom | Commodity-price AR(1) | — |
| 16 | var_tau_PAYG_gap | tau_PAYG_gap | PAYG tax-gap AR(1) | Round 6 |
| 17 | var_wt_H_real_gap | wt_H_real_gap | Household labour-income gap (rho_wtH=0.50, on combination + u_gap + tau) | §4.5 income block |
| 18 | var_yh | yh_ratio_hat | Permanent-income ratio projection | Table 4.6.4 |
| 19 | var_c | c_hat | Consumption target projection | Table 4.6.4 |

The aggregate output gap $\hat{y}^{au}$ enters the PAC *host* equations contemporaneously through the `def_yhat_au` identity and is therefore **not** a companion-matrix row; this is what allows the combination-alias to appear on the right-hand side of the host PAC equations without a self-reference. The block-specific belief VARs (consumption, housing, and the three clones) share this state ordering through `var_tau_PAYG_gap`, substituting the block-relevant target projection for the consumption tail. The labour-income gap `var_wt_H_real_gap` is the only income/wealth state promoted to a *belief* companion row; the transfer and property income gaps (`tr_H_real_gap`, `prop_H_real_gap`), the wealth composite (`wealth_gap`), and the financial-wealth stock (`fwstock_gap`) of §4.5 enter the realized laws only (the documented belief seam: the realized `c_hat` law loads all five income/wealth gaps, the `var_c` companion does not).

### Table 3.4: Auxiliary equation coefficients

Each target-projection auxiliary equation takes the form $\hat{X}_t = \rho_X \hat{X}_{t-1} + a_{X,y} \hat{y}^{nm}_{t-1} + a_{X,i} \tilde{i}_{t-1} + a_{X,\pi} \tilde{\pi}_{t-1} + a_{X,u} \tilde{u}_{t-1} + \ldots$ — note the non-mining gap $\hat{y}^{nm}_{t-1}$ now carries the `a_{X,y}` loading on the three clone targets (audit fix #5: `piQ_hat`, `ib_hat`, `n_hat` re-pointed to $\hat{y}^{nm}$ to match the belief VAR; `au_pac.mod:1357`).

| Auxiliary | Own lag (rho) | $\hat{y}^{nm}$ | i_gap | pi_gap | u_gap | Other | wp736 ref (France) |
|-----------|--------------|-------|-------|--------|-------|-------|------------|
| piQ_hat | 0.334 | 0.043 | -0.021 | 0.007 | -0.021 | a_pQ_w=0.437 (Phase U) | Table 4.4.4 (FR rho=0.70) |
| n_hat | 0.743 | 0.257 | 0.0 | 0.0 | 0.0 | — | Table 4.5.7 |
| yh_ratio_hat | 0.93 | 0.12 | — | — | -0.07 | — | Table 4.6.3 |
| c_hat | 0.581 | 0.419 | -0.48 | 0.48 | 0.0 | a_c_yh=0.10; a_c_PAYG=-0.1; **OCOR: a_c_w=0.05, beta_cl=0.03, beta_ct=0.02, beta_cp=0.0** | Table 4.6.4 |
| ib_hat | 0.694 | 0.050 | — | 0.023 | 0.004 | — | Table 4.6.11 |
| rKB_hat | 0.162 | — | 0.242 | — | — | — | Table 4.6.12 |
| ih_hat | 0.699 | 0.3010 | -0.0783 | 0.0783 | 0.0 | — | Table 4.6.16 |

(The `c_hat` i_gap/pi_gap entries are the model coefficients $a_{c,i}=-0.48$, $a_{c,\pi}=+0.48$ applied to the $/100$-scaled gaps — the FR-BDF real-rate user-cost pair; earlier drafts displayed the post-scaling magnitudes $\mp 0.0048$.)

Persistence parameters and auxiliary coefficients are estimated on AU observable target proxies via Bayesian shrinkage; the wp736 references provide the cross-equation specification. (Household blocks `c_hat`/`yh_ratio_hat`/`ih_hat` discount the aggregate combination through the policy/wage states; the three clone targets load on the non-mining gap directly.)

**The consumption target `c_hat` is the one auxiliary that the wealth/income arc of §4.5 extends.** As a bounded ECB-MC *DE\_HH\_OCOR* form, the realized cointegrating target now carries — additively, in gap space — a wealth anchor and two income legs on top of the permanent-income/policy states above:

$$\hat{c}^*_t \;=\; \rho_c\,\hat{c}^*_{t-1} + a_{c,y}\,\hat{y}^{H}_{t-1} + a_{c,i}\,\tilde{i}_{t-1} + a_{c,\pi}\,\tilde\pi_{t-1} + a_{c,yh}\,\widehat{yh}_{t-1} + a_{c,\tau}\,\tilde\tau^{PAYG}_{t-1} \;+\; \underbrace{a_{c,w}\,\widehat{W}_{t-1} + \beta_{cl}\,\widehat{wt}^{H}_{t-1} + \beta_{ct}\,\widehat{tr}^{H}_{t-1} + \beta_{cp}\,\widehat{pr}^{H}_{t-1}}_{\text{wealth/income legs (§4.5)}},$$

with $a_{c,w}=0.05$ (wealth composite $\widehat{W}=$ `wealth_gap`; effective cointegrating loading $a_{c,w}/(1-\rho_c)\approx 0.12$), $\beta_{cl}=0.03$ (labour permanent-income leg), $\beta_{ct}=0.02$ (transfer leg), and $\beta_{cp}=0.0$ (property leg dropped — wrong-signed/insignificant on AU). This gives consumption a genuine long-run cointegrating MPC out of wealth for the first time; the short-run SR wealth term `alpha_c_w` is correspondingly **retired** (ECB-MC places wealth in the target only). Because only the labour-income gap `wt_H_real_gap` is promoted to a belief companion row (Table 3.3, #17), the wealth composite and the transfer/property income gaps enter the *realized* `c_hat` law but not the `var_c` belief companion — the documented belief seam (no `h_pac_c` regeneration). The full coefficient set and the supporting income/wealth/saving processes are tabulated in §4.5.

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

The production model (the VAR regime, §2.2) forms expectations through a **closed-form policy-function** workflow following FR-BDF wp1044 §3.2.3 (Dubois et al. 2026) and the Adjemian/Brayton/Zimic semi-structural-Dynare pattern. For each PAC block, Dynare's `pac.print()` is run on a per-block aux file to obtain a closed-form expansion of `pac_expectation()` as a linear combination of the model state variables (the `h_pac_*` coefficient set). `cherrypick()` extracts simulation-ready equations and `aggregate()` composes them with the structural identities into the production `au_pac.mod`. The five present-value objects $pv_i$, $pv_{u,gap}$, $pv_{yh}$, $pv_{r,lh,gap}$, $pv_{i,uip}$ enter as recursive constraints in the structural identity layer rather than as part of the PAC expansion; in the production VAR regime each is a frozen VAR expansion (with the belief-rate row re-specified to $\lambda_i^{\text{belief}}=0.1$, §2.2), while under the full-MCE and HYBRID regimes the selected subset becomes genuine forward-looking jumpers. There are now **exactly three expectation regimes**, selected by a single `-DREGIME=N` compile-time switch on the *same* `au_pac.mod` (the per-object `PVMODE_*` modes are *derived* from `REGIME`, not set independently):

- **REGIME=0 — VAR (production default).** All five PV objects are backward VAR expansions ($n_{exp}=0$, purely backward, $\max|\mathrm{eig}(T)|=1.0$). Gate: `check_bk_var.m`.
- **REGIME=1 — full-MCE.** All five PV objects *and* the PAC blocks are forward-looking. This regime is **bounded and Blanchard–Kahn-satisfying** ($n_{exp}=5$, $\max|\mathrm{eig}|\approx 1.087$) — the earlier "full MCE is intrinsically catastrophic / blows up by $-99\%$" diagnostic predated the 2026 $s^{gap}$ FX re-specification and the wealth/income consumption arc and is **retired** (§7.3).
- **REGIME=2 — HYBRID (financial-markets-only forward).** Only the financial jumpers $pv_i$, $pv_{i,uip}$, $pv_{r,lh,gap}$ are forward; the real side and the PAC blocks stay VAR ($n_{exp}=$ `nfwd` $=3$, $\max|\mathrm{eig}|=1.086982$). Gate: `check_bk.m` (the default gate). This is the usable forward regime for AU monetary transmission.

The three regimes are therefore *live* configurations of one model file, not separate models; the regime impulse responses of §7.3 are regenerated from the live model under each setting (`extract_regime_irfs.m`, `gen_var_irfs.m`, `compare_irf.m`). The `pac.print` policy-function expansions were regenerated under the re-specified belief companion as part of the rebuild. The retired "O2" selective-MCE configuration and the separately-named "MCE-PAC" regime of earlier drafts have been collapsed into this 3-regime taxonomy.

When the P3.6 split landed (and again as the agriculture carve and the wealth/income arc were added), all five LIVE belief VARs were re-printed under the multi-gap structure and the resulting h-vectors written back into the production model: each `pac_expectation_*` row that previously loaded $\hat{y}^{au}_{t-1}$ now loads the four sector gaps $\hat{y}^{nm}_{t-1}$, $\hat{q}^{m,gap}_{t-1}$, $\hat{y}^{nmk}_{t-1}$, $\hat{y}^{dw}_{t-1}$ with the regenerated split coefficients, and the consumption row additionally loads the labour-income belief state $\widehat{wt}^{H}_{t-1}$ (`au_pac.mod:1735`).

#### The FR-BDF pricing port left the belief layer untouched

A point worth stating explicitly for the redraft: the subsequent FR-BDF pricing port (the eight two-step Engle-Granger deflator ECMs of §4) made **no change to the PAC belief layer**. The deflator system is wired off the gap manifold onto FX-bearing price-level accumulators and feeds the PAC equations only through the structural identity layer, not through the companion matrix. The one pricing block that *touches* a PAC host equation — the VA-price↔real-RER closure (P-F) — was deliberately specified as a **backward error-correction term** in *both lags*,

$$\Delta pQ^{nm}_t \;\mathrel{+}=\; \theta_{rer}\big(pcm^{aud}_{t-1} - pQ^{nm}_{t-1}\big),\qquad \theta_{rer}=0.0067\ (t=5.0),$$

so that it introduces no contemporaneous feedback and, critically, **bypasses the `piQ_hat` target projection and the belief VAR entirely** (`au_pac.mod:1043–1049`). Because the term sits outside the discounted-sum expectation, it triggers **no h-vector regeneration**: the closed-form PAC expansions printed under the P3.6 belief remained valid verbatim through the pricing port, and Blanchard–Kahn satisfaction in the then-hybrid production model (`n_exp=5`, `max|eig|≈1.087`) was preserved (the subsequent ECB-BASE rebuild later made the backward VAR the production default — REGIME=0, $\max|\mathrm{eig}|=1.0$ — while keeping the hybrid live as REGIME=2; §2.2). The same no-regeneration property held when the wealth/income consumption arc was added: it too enters the realized identity layer only (§4.5), so the printed PAC expansions remained valid (the documented belief seam). This was the low-risk way to obtain the FR-BDF "the level of the real exchange rate pins the domestic VA-price level in the long run" closure without re-opening the belief layer.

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

The "ŷ" entry above is the standalone Phase-L2 estimation gap (an HP/observable output-gap proxy); in the production model it is the multi-gap (five-way) belief of §3.2 — the clones load $\hat{y}^{nm}$, the household blocks the four-way combination $\hat{y}^{au}$. Each block's auxiliary equations (wp1044 Eqs 17, 31, 33, 36, 45) project the structural target onto these states. Where AU data does not have direct observables for wp1044 state components (notably the wp1044 EA-foreign block — replaced with US — and wp1044's wage-Phillips Eq 18 + Okun Eq 19 aux structure — proxied by `π̃_w_eff`), the AU state vector substitutes the closest direct AU observable; these substitutions are documented in `PAC_EQUATIONS_AUDIT.md` per block.

### 3.6 Hybrid calibration: when local data doesn't identify

For four of five PAC blocks (§4.3–§4.6.1), the Phase L2 iterative-OLS pipeline of §3.5 produces structurally interpretable coefficients on AU data: the PAC expectation coefficient is structurally imposed at +1 per the FOC derivation, and the free coefficients $\beta_0, \beta_1, \ldots$ converge to values that are economically signed, statistically significant, and (in the case of the consumption $\beta_0$) quantitatively close to wp1044's French estimate. The model is then used as-estimated: the AU L2 coefficients enter the production `au_pac.mod` **as the production values, written back verbatim** (the §6.4 Bayesian full-system refinement of earlier drafts was retired project-wide in the OLS pivot — §4.11.6, Appendix E1 §E1.1 — so there is no joint-posterior layer on top), and produce IRFs in §7.

For the fifth block (business investment), the same pipeline produces a structural rejection. The full diagnostic is in §4.6.2 and Appendix G; the summary is: 11 specification variants tested, none deliver R² > 0 on raw `dln_ib` under strict-PAC (coef=+1) constraints, and when PV terms are free-estimated the lead PV(Δq̂) coefficient comes out at −5.03 instead of +1. This is not a finite-sample noise issue: the coefficient mismatch is order-of-magnitude, persists across spec changes including replacing the target variable (q → terms-of-trade-augmented q_AU) and lag-structure changes, and is documented at length in [`PAC_BI_AU_EXPLORATION.md`](../PAC_BI_AU_EXPLORATION.md). The same rejection holds when the equation is re-estimated on the *non-mining* (ex-mining GFCF) investment series, ruling out aggregation across the rate-insensitive mining capex as the cause. Three non-exclusive hypotheses for *why* AU BI rejects the wp1044 PAC restriction are catalogued in §5.3.

**Decision rule** (small-open-economy modelling tradition): when local data does not identify the deep parameters of a single block and the production model's purpose is IRF / counterfactual / policy analysis (rather than nowcasting/forecasting that single series), it is standard to **import the deep parameters from a larger or better-identified economy** and let the country-specific dynamics enter through the rest of the model. Concretely for AUSPAC: the BI block's six deep parameters $(\beta_0, \beta_1, \beta_2, \beta_3, \omega, \sigma_{\mathrm{CES}})$ are set to their wp1044 Table 3.5.13 values; the wp1044 PAC structural form (coef = +1 on PV(Δq̂) + PV(Δq̄), coef = $-\sigma$ on PV(Δlog r̂_KB) + PV(Δlog r̄_KB)) is preserved in the simulation; AU-specific dynamics enter the BI block through (i) the AU-driven E-SAT VAR state that propagates into BI's PAC expectation, (ii) the other 4 PAC blocks' AU-estimated dynamics that feed BI via the GDP identity / demand block, (iii) AU-sized shocks (`stderr eps_ib = 2.7211` AU-estimated), and (iv) AU-specific commodity and mining-cycle shocks that flow through trade and the deflator block — and, post-split, through the separately-estimated mining-investment ECM (§2), so that the rate-insensitive mining-capex cycle is no longer forced through the imported non-mining BI parameters.

**Pros and cons**:

- *Pros*: Strict PAC preserved; IRFs through the BI expectation channel are structurally correct (coefficient = +1 on PV terms); Lucas-critique-immune in counterfactual analysis; defensible cross-country tradition (the small-open-economy literature, e.g. the BoC MUSE and BoE LENS papers, also import parameters from large-country reference models when local data doesn't identify).
- *Cons*: BI dynamics in the AU model are imported, not estimated; AU mining-cycle dynamics are not directly captured in the *non-mining* BI block's own coefficients (they enter via the dedicated mining-investment ECM and the E-SAT VAR's response to commodity shocks); the model fits AU history less well on `dln_ib` than a free-OLS reduced form would (the diagnostic free-OLS reduced form is preserved in `data/pac_blocks/estimate_pac_business_inv_au_v3.m` Variant A and gives R² = 0.53; it is **not** used in the production model, but is available for historical-decomposition exercises).

**Disclosure**: the historical Bayesian estimation file `au_pac_bayesian.mod` (which removed the six BI parameters from `estimated_params`, treating them as calibrated, while the other four PAC blocks were refined through the joint posterior) was **retired with the MCMC pipeline in commit 7995ce7** and is no longer part of the build. Under the production OLS pivot the equivalent design holds without a posterior layer: the six BI deep parameters are calibrated (imported from wp1044, above), while the other four PAC blocks carry their AU equation-by-equation OLS estimates written back verbatim into `au_pac.mod`. This is the design behind the IRFs in §7 and the cross-block findings in §5.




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



### 4.2 Supply block — five-way (mining / non-mining-market / non-market / dwellings / agriculture) potential output (FR-BDF Section 4.3, Australianised)

The single-sector FR-BDF production block has been disaggregated into a **five-way gross-value-added (GVA) potential-output partition** in which only the non-mining market sector carries the full FR-BDF CES + factor-demand-FOC + PAC machinery. The motivation is that Australia is a commodity exporter whose mining sector is structurally unlike the rest of the economy: it is roughly 80%-foreign-owned, import-heavy in its capital build-out, near-insensitive to domestic interest rates, and price-takes on a world commodity market. Treating it as just another market branch of the aggregate CES produced first-order sign errors in exactly the commodity / terms-of-trade scenarios the model exists to run (see §4.2.6). The split confines mining to a thin, no-PAC, rate-insensitive **supply** block and lets it reach GDP through the supply side only. Three further branches are then carved off the aggregate: a non-market public-services branch (health/education/government), an ownership-of-dwellings quasi-industry (production of imputed rent), and — newest — an **agriculture (farm) quasi-industry** carved out of the non-mining-market slice. The output gap itself is no longer accumulated branch-by-branch but is the **gap-as-residual (F2) flip** $\hat{y}^{au}_t = \ln Q_t - \ln QN_t$ (`au_pac.mod:1862`): realised GDP is built bottom-up from VA branches and potential is the VA-weighted sum, so the gap is a *residual* of the two, not its own accumulator.

#### 4.2.1 The five-way GVA potential partition

Potential output is partitioned by FY2022-23 chain-volume GVA shares (`au_pac.mod:1284-1287,1369`) into mining, non-mining market (ex-agriculture), non-market public services, ownership of dwellings, and agriculture:

| Sector | Weight | Symbol | Treatment |
|--------|--------|--------|-----------|
| Mining | **0.1180** | $w^{QN}_m$ | thin SUPPLY block — no PAC, no factor-cost FOC, no hysteresis |
| Non-mining market (ex-ag) | **0.5830** | $w^{QN}_{nm}$ | genuine nonlinear CES + factor FOC + the PAC core (the FR-BDF engine) |
| Non-market public | **0.1849** | $w^{QN}_{nmk}$ | exogenous statistical trend; behavioural govt own-production leg (§4.2 G) |
| Ownership of dwellings | **0.0928** | $w^{QN}_{dw}$ | exogenous statistical trend; dwelling-investment-driven capacity |
| Agriculture (farm) | **0.0213** | $w^{QN}_{ag}$ | quasi-industry (PEER-A GAG = GAGU + GRAIN); rainfall/weather gap, acyclical |

The weights sum to 1.0 and are sourced from the I-O bridge construction (`data/build_io_bridge.py`, ABS 5209.0 Input-Output Tables 2021-22, cross-checked against the ABS 5206 chain-volume industry GVA). The non-mining-market weight is now stated **ex-agriculture** at $w^{QN}_{nm}=0.5830$ (the agriculture slice $w^{QN}_{ag}=0.0213$, I-O nominal cross-check 0.0217, was carved off the earlier composite 0.6043). Potential output for each sector accumulates its own growth (`au_pac.mod:2032-2140`):

$$\ln QN^j_t = \ln QN^j_{t-1} + \Delta\ln Q^{*,j}_t, \qquad j \in \{m,\ nm,\ nmk,\ dw,\ ag\}$$

and the **aggregate** potential growth is the VA-weighted sum of the five sector potentials (`au_pac.mod:2300`):

$$\Delta\ln Q^*_t = w^{QN}_m\,\Delta\ln Q^{*,m}_t + w^{QN}_{nm}\,\Delta\ln Q^{*,nm}_t + w^{QN}_{nmk}\,\Delta\ln Q^{*,nmk}_t + w^{QN}_{dw}\,\Delta\ln Q^{*,dw}_t + w^{QN}_{ag}\,\Delta\ln Q^{*,ag}_t$$

A **reconciliation identity** is carried as an independent variable (`au_pac.mod:2176`),

$$\ln QN^{\text{recon}}_t \equiv w^{QN}_m\,\ln QN^m_t + w^{QN}_{nm}\,\ln QN^{nm}_t + w^{QN}_{nmk}\,\ln QN^{nmk}_t + w^{QN}_{dw}\,\ln QN^{dw}_t + w^{QN}_{ag}\,\ln QN^{ag}_t$$

so that $\ln QN^{\text{recon}}_t = \ln QN_t$ holds by construction; the live Dynare residual is $\max_t|\ln QN^{\text{recon}}_t - \ln QN_t| \approx 1\times 10^{-13}$ across all shocks (`verify_p37_report.txt`: $4.6\times 10^{-14}$ over the `eps_pcom` commodity IRF), confirming the disaggregation re-aggregates to the single-sector potential exactly.

The aggregate output gap is **not** a weighted identity of the branch gaps but the gap-as-residual flip — realised GDP minus aggregate potential (`au_pac.mod:1862,2182`):

$$\hat{y}^{au}_t = \ln Q_t - \ln QN_t,$$

where realised GDP $\ln Q_t = w^{QN}_m\,\ln Q^m_t + w^{QN}_{nm}\,\ln QN^{nm}_t + \hat{y}^{nm,\text{resid}}_t + w^{QN}_{nmk}\,\ln Q^{nmk}_t + w^{QN}_{dw}\,\ln Q^{dw}_t + iv^{\text{gap}}_t + w^{QN}_{ag}\,\ln Q^{ag}_t$ is built bottom-up from the branch VAs plus the inventories gap. Operationally the cyclical content of the gap is dominated by the non-mining-market residual gap $\hat{y}^{nm,\text{resid}}_t$ (which carries the demand-side dynamics) plus the mining utilisation gap $q^{m,\text{gap}}_t$ at weight $w^{QN}_m=0.118$, the agriculture/weather gap $w^{QN}_{ag}\,\hat{y}^{ag,\text{gap}}_t$ at weight 0.0213, and the inventories gap; the non-market and dwellings branches contribute almost no cyclical gap. This residual construction is the **F2 production/demand hybrid**: the realised gap reconciles the bottom-up production aggregate with the expenditure side rather than being an independent random-walk accumulator.

#### 4.2.2 Non-mining-market CES and the demand-error-correcting gap law

The non-mining market sector retains the FR-BDF CES production technology of the previous single-sector specification, with its own capital share and substitution elasticity, and — since the industry-split refinement — is carried as a **genuinely nonlinear CES** in intensive (capital-deepening) form rather than its log-linear approximation (`au_pac.mod:2112`):

$$\ln QN^{nm}_t = \ln N^{\text{eff}}_t + \frac{\sigma_{nm}}{\sigma_{nm}-1}\log\!\Big[\alpha_{nm}\,e^{\frac{\sigma_{nm}-1}{\sigma_{nm}}(\ln K^{nm}_t-\ln N^{\text{eff}}_t)} + (1-\alpha_{nm})\Big] + \ln TFP_t + \kappa_{xq}\,\ln WDR^{dd}_t - \kappa_{unm}\,u^{*,\text{gap}}_t/100$$

so that the substitution elasticity $\sigma_{nm}=0.545$ now *bites in the aggregator* (the term inside the log is the only place capital and effective labour combine), with $\alpha_{nm}=0.35$ the capital share and $\ln N^{\text{eff}}$ effective (labour-augmenting) labour. To first order ($g'(0)=\alpha_{nm}$) this log-linearises exactly to the earlier $\alpha_{nm}\Delta\ln K^{nm}+(1-\alpha_{nm})\Delta\ln\bar N^*+\Delta\ln TFP$ growth form, so the order-1 IRFs are unchanged while the level pins to zero with no extra constant. The non-mining capital growth $\Delta\ln K^{nm}$ is the B1 residual that strips mining capital out of aggregate market capital. Because the aggregate capital stock is built from a single perpetual-inventory filter of the *composite* business-investment flow $\Delta\ln I^B$, mining enters $\Delta\ln K$ at the investment-**flow** share $w^{IB}_m=0.21$, and the residual is correctly de-meaned at the same flow weight (`au_pac.mod:1660`):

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

**The non-mining gap law is a *demand-error-correcting* narrowing of the stable aggregate demand identity** (`au_pac.mod:1872`):

$$\hat{y}^{nm}_t = \rho_{ynm}\,\hat{y}^{nm}_{t-1} + \hat{y}^{dom}_t - w^{IB}\,w^{IB}_m\,\Delta\ln I^B_{m,t} + \varepsilon^q_t, \qquad \rho_{ynm}=\mathbf{0.30}$$

The non-mining-market gap is a **stationary AR(1)** in the cyclical component of demand-side GDP growth $\hat{y}^{dom}$ (the expenditure identity of §4.x), minus the mining-specific capex. The persistence $\rho_{ynm}=0.30$ deliberately *decouples* the realised gap from the belief-VAR persistence $\lambda_q$ so the gap mean-reverts to zero; on top of it the demand-side VA growth $\Delta\ln Q^{nm,\text{dem}}$ carries a **trend-cointegration error-correction** $-\theta_{dem}\,\hat{y}^{nm,\text{resid}}_{t-1}$ with $\theta_{dem}=\mathbf{0.05}$ (`au_pac.mod:2804`), so demand error-corrects back to potential and the residual gap cointegrates under permanent trend shocks (population/TFP) — the fix that cured a latent permanent-gap drift (the realised gap AR fell from 0.9975 to 0.964). Two further design points are load-bearing:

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

**(v) Mining VA, employment, wages, and deflator.** Mining VA is potential plus utilisation, $\ln Q^m_t = \ln QN^m_t + 100\,q^{m,\text{gap}}_t$ (the explicit $\times100$ seam: $\ln QN^m$ is a percent-scale level while $q^{m,\text{gap}}$ is fraction-class — the 2026-06 coupling rescale made every such boundary explicit); mining employment is a thin, no-PAC output-derived series $\ln N^m_t = \ln N^m_{t-1} + n^{Qm}\,\Delta\ln Q^m_t/100 + a^{nem}_3(\Delta\ln I^B_{m,t}-\Delta\ln K^m_t)$ with the elasticity $n^{Qm}=0.2414$ (AU OLS, t=2.07) and the NEMIN build-phase accelerator $a^{nem}_3=0.176$ estimated (mining feeds the employment composite only at share 0.02). A **mining wage satellite** (T0.4, `estimate_mining_wage.m`, ABS 6345 sector WPI) makes the two-speed wage premium visible: $\pi^w_{m,t} = \rho_{wm}\,\pi^w_{m,t-1} + (1-\rho_{wm})\,\pi^w_t + \theta_{wm}\cdot 100(\Delta\ln I^B_{m,t}-\Delta\ln K^m_t)$, with $\rho_{wm}=0.706$ ($t=15.3$) and the build-phase premium $\theta_{wm}$ **significant at $t=2.85$** — a reporting leaf (no $\pi^w$ recomposition; the aggregate spillover $\kappa_{spill}$ is ${\approx}0$, §4.4). The mining VA deflator pass-through is now **estimated on the ABS 6457 bulk export price index** (ores and coal, the contract-level survey; T2.3, `estimate_mining_deflator_lags.m`):

$$\pi^{Q}_{m,t} = \rho_{pQm}\,\pi^{Q}_{m,t-1} + \alpha_{pQm}\,\Delta\ln P^{com}_t + (1-\rho_{pQm}-\alpha_{pQm})\,\bar\pi^{au}_t, \qquad \rho_{pQm}=\mathbf{0.2226}\ (t=2.9),\ \alpha_{pQm}=\mathbf{1.2194}\ (t=20.9)$$

The contemporaneous loading exceeds 1 (bulk-versus-broad-index composition), the lagged term is $\approx 0$ ($t=-0.2$) — the DSGE-AUS ½–½ contract-lag prior is **not supported** on the bulk EPI — and the long-run pass-through is ${\approx}1.5$. The earlier calibration ($\rho=0$, $\alpha=1$: a pure world-price-taker) is superseded by the estimate; the price-taker economics survives, with measured bulk contract prices overshooting the broad index.

#### 4.2.3a The agriculture (farm) quasi-industry

Agriculture is carved out of the non-mining-market slice as a thin PEER-A-style quasi-industry (GAG = GAGU + GRAIN), at VA weight $w^{QN}_{ag}=\mathbf{0.0213}$ (I-O nominal cross-check 0.0217; `estimate_farm_gap.m`, ABS 5206 chain-volume SA). It carries no PAC and no factor-cost FOC — farm output is rainfall/weather-driven, not interest-rate- or domestic-demand-driven. Farm potential (GAGU) grows on the balanced-growth path and farm realised VA adds an **acyclical weather gap** (GRAIN) that is a pure AR(1) in a rainfall innovation (`au_pac.mod:2138-2144`):

$$\Delta\ln Q^{*,ag}_t = g_y + \varepsilon^{y,ag}_t, \qquad \hat{y}^{ag,\text{gap}}_t = \rho_{ag}\,\hat{y}^{ag,\text{gap}}_{t-1} + \varepsilon^{ag}_t, \qquad \ln Q^{ag}_t = \ln QN^{ag}_t + \hat{y}^{ag,\text{gap}}_t$$

with $\rho_{ag}=\mathbf{0.6766}$ ($t=11.0$, the PEER-A GRAIN distributed-lag rainfall persistence). The weather gap is **acyclical** — it carries no output-, rate-, or commodity-price loading — so a drought or bumper harvest moves farm VA (and thence aggregate GDP at the 0.0213 weight) without spuriously moving the cyclical (monetary) gap. Two carve-outs make the split clean: (i) the employment carve $share^n_{ag}=\mathbf{0.026}$ (farm share of *total* employment, ABS Labour Account; exceeds the VA share because agriculture is labour-intensive, with a low Leontief loading $n_{q,ag}=0.25$ since a bumper harvest raises yield not headcount), and (ii) the **non-farm pivot** $\hat{y}^{\text{nonfarm}}_t = \hat{y}^{au}_t - w^{QN}_{ag}\,\hat{y}^{ag,\text{gap}}_t$, which is what the employment trend and non-mining potential ($\Delta\ln Q^{*,nm}$, $\Delta\ln N^{*,bar}$) read — so the farm weather spike does **not** contaminate the trend-labour or the monetary IRF (the monetary transmission is bit-identical to the pre-agriculture model). Farm VA reaches GDP through the supply side ($w^{QN}_{ag}\,\ln Q^{ag}$) and employment through the $share^n_{ag}$ carve into the composite (§4.4.3).

#### 4.2.4 Sector composites and the I-O value-added bridge

Post-split, the three aggregate factor-demand PAC blocks ($pac_{pQ}$ / $pac_n$ / $pac_{ib}$) are **retired** into composites of a non-mining clone plus the mining leg (`au_pac.mod:1347,1387` and the employment composite):

$$\ln I^B_t = w^{IB}_{nm}\,\ln I^B_{nm,t} + w^{IB}_m\,\ln I^B_{m,t}, \qquad w^{IB}_{nm}=0.79,\ w^{IB}_m=0.21$$
$$\ln N_t = s^N_{nm}\,\ln N_{nm,t} + s^N_m\,\ln N_{m,t}, \qquad s^N_{nm}=0.98,\ s^N_m=0.02$$
$$pQ^{\text{level}}_t = w^{pQ}_{nm}\,pQ^{\text{level}}_{nm,t} + w^{pQ}_m\,p^{Qm}_{\text{level},t}, \qquad w^{pQ}_{nm}=0.6022,\ w^{pQ}_m=0.1166$$

The investment-flow split $w^{IB}_m=0.21$ is the mining share of business-investment flow (mining / (mining + non-mining-market) GFCF, chain volumes), distinct from the capital-**stock** weight $w^{K}_m=0.247$ used in §4.2.2. The five live PAC belief-VARs now carry $\hat{y}^{nm}+q^{m,\text{gap}}$ in place of the single aggregate $\hat{y}^{au}$, with h-vectors regenerated and written back; the clone error-correction targets key off $\hat{y}^{nm}$ (audit #5).

**The Input-Output value-added bridge** (`data/build_io_bridge.py`, ABS 5209.0 IO Tables 2021-22, 115 IOIG product groups) is the accounting foundation that produces the live routing weights — the GVA partition $w^{QN}_{\cdot}$, the composite VA-price weights $w^{pQ}_{\cdot}$, the resource-export gross share $w^{X}_{res}=0.513$, and the resource-export elasticity $\eta_{xm}$. The bridge $B = \hat{V}(I-A)^{-1}$ closes GDP(production) = GDP(expenditure) on a single (basic-prices) valuation basis with a small ~0.8% taxes-on-products wedge, and routes domestic final demand to producing sectors without double-counting. Mining is identified by IOIG code equality (codes 601, 701, 801, 802, 901, 1001 — coal, oil & gas, iron ore, non-ferrous metal ore, non-metallic mineral, exploration & support), for which the product and industry classifications coincide, so the two-way mining / non-mining cut is exact.

The bridge also emits six per-component VA-content routing weights ($w^{nm}_c$, $w^{nm}_{ib}$, $w^{nm}_{ih}$, $w^{nm}_g$, $w^{nm}_{xnr}$, $w^{nm}_m$). These are **orphaned**: the additive-narrowing design (§4.2.2) abandoned VA-content routing in favour of raw expenditure weights, so the $w^{nm}_{\cdot}$ are emitted for analysis but are *not* consumed anywhere in `au_pac.mod` (audit #11). They are retained for reference with a prominent header note; re-wiring them into $\hat{y}^{dom}$ would silently re-introduce the $\div$-share feedback amplification that broke Blanchard-Kahn under the renormalised design.

A note on **GDP versus GDI.** The IRFs below are for real GDP ($\ln Q$). Because mining is a world-price-taker (§4.2.3(v)) and a commodity boom moves the export deflator far more than export volumes, the gap between real GDP and real *gross domestic income* (GDI = GDP plus the terms-of-trade income windfall) is first-order in commodity scenarios. The model's GDP response to a commodity boom is muted (§4.2.6); the income windfall it omits from GDP would show up in GDI, but — as the terms-of-trade-income diagnosis documents (§4.2.6, $\lambda_{toti}=0$) — that windfall is genuinely *not* recycled into Australian domestic demand, so the muted GDP response is the economically relevant one for transmission.

#### 4.2.5 Parameters — mining / five-way supply block

| Parameter | Symbol | Value | t-stat / basis | Source |
|-----------|--------|-------|----------------|--------|
| Mining GVA weight | $w^{QN}_m$ | **0.1180** | FY2022-23 chain-volume share | `build_io_bridge.py` |
| Non-mining-market GVA weight (ex-ag) | $w^{QN}_{nm}$ | **0.5830** | FY2022-23 chain-volume share (ex-agriculture) | `build_io_bridge.py` |
| Non-market public GVA weight | $w^{QN}_{nmk}$ | **0.1849** | FY2022-23 chain-volume share | `build_io_bridge.py` |
| Dwellings GVA weight | $w^{QN}_{dw}$ | **0.0928** | FY2022-23 chain-volume share | `build_io_bridge.py` |
| Agriculture GVA weight | $w^{QN}_{ag}$ | **0.0213** | farm VA share (carved from $w^{QN}_{nm}$; I-O nominal cross-check 0.0217) | `estimate_farm_gap.m` |
| Agriculture employment share | $share^n_{ag}$ | **0.026** | farm share of total employment (ABS Labour Account) | `au_pac.mod:1340` |
| Farm weather-gap AR | $\rho_{ag}$ | **0.6766** | t=11.0 (PEER-A GRAIN rainfall distributed lag) | `estimate_farm_gap.m` |
| Non-mining gap AR | $\rho_{ynm}$ | **0.30** | calibrated; decoupled from belief $\lambda_q$ (mean-reverts to 0) | `au_pac.mod:1022` |
| Demand-trend cointegration speed | $\theta_{dem}$ | **0.05** | demand error-corrects to potential (cures permanent-gap drift) | `au_pac.mod:1205` |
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
| Mining employment elasticity | $n^{Qm}$ | **0.2414** | AU OLS, t=2.07 (joint with $a^{nem}_3$) | `au_pac.mod:1347` |
| Mining wage premium (satellite) | $\theta_{wm}$ | 0.0013 | t=2.85 SIGNIFICANT (NEMIN build-phase; T0.4) | `results_mining_wage.txt` |
| Non-mining CES capital share | $\alpha_{nm}$ | **0.35** | calibrated prior | `au_pac.mod:1126` |
| Non-mining CES elasticity | $\sigma_{nm}$ | **0.545** | t=12.88, R²=0.61 (DFD-deflated) | `results_ces_nm_deflator_retest.txt` |
| Non-mining ULC pass-through | $\gamma^{nm}_{ULC}$ | **0.3543** | $=(1-\alpha_{nm})\sigma_{nm}$ | `au_pac.mod:901` |
| Non-mining UCK pass-through | $\gamma^{nm}_{UCK}$ | **0.1908** | $=\alpha_{nm}\sigma_{nm}$ | `au_pac.mod:902` |
| Mining inv-flow weight | $w^{IB}_m$ | 0.21 | mining GFCF flow share, CVM | `au_pac.mod:1138` |
| Mining capital-stock weight | $w^{K}_m$ | 0.247 | K_mining/K_market FY2022-23 | `build_market_sector_capital.py` |
| Resource-export gross share | $w^{X}_{res}$ | 0.513 | mining export share by gross value | `au_pac.mod:1134` |

#### 4.2.6 The commodity-transmission diagnosis (audit headline)

The industry split was driven by a sign-level defect in the single-sector treatment. Under the pre-audit specification a +10% commodity-price boom **contracted** GDP (ln_Q **−0.441% @Q13**, `INDUSTRY_SPLIT_AUDIT_2026-06-02.md`) while consumption, investment, employment and inflation all rose — internally incoherent and the wrong sign for a commodity exporter. The cause was the one-sided resource-export phantom drag in the gap law (§4.2.2). With that term removed and mining VA reaching GDP through the supply side, the commodity IRF turned coherent — and then the 2026-06 **coupling rescale** (`COUPLING_RESCALE_DECISION_2026-06-11.md`; §9.6) showed that the intermediate vintages' larger profiles (a $-1.04\%$ @Q3 dip followed by a $+0.88\%$ @Q16 lobe) were substantially **units artifacts**: the mining block ran at percent scale internally against fraction-class consumers, and three one-sided legs (the resource-export level, the capex import content, and the employment/wage-pressure legs) leaked the $\times100$ raw. With the block made fraction-internal, the honest production response (`check_bk_var_report.txt`, `gen_var_irf_charts.m`) is: a 10% commodity boom is **a slow, modest capacity–export cycle** — the output gap is modest early ($+0.231\%$ @Q4, the artifactual import-surge dip is gone) and peaks at **$+0.27\%$ @Q21**; the boom is inflationary on impact ($\pi_{au}$ **+0.107 %/q** @Q1, $\pi_Q$ **+1.62 %/q** through the estimated bulk-EPI pass-through), with the AUD appreciating ($s^{gap}$ **−5.4663% @Q4**, the ratified $\approx -5.4\%$ total), and is real-neutral in the long run (the NONMON gate's reversion check).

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

with the **estimated** ABS 6457 bulk-EPI loadings $\alpha_{pQm}=1.2194$ ($t=20.9$) and $\rho_{pQm}=0.2226$ ($t=2.9$) of §4.2.3(v), so the mining VA deflator passes the commodity price through with a long-run pass-through of $\approx 1.5$ and a contemporaneous overshoot above one (bulk contract prices overshooting the broad index), with only a near-zero domestic anchor — consistent with Australia's status as a price-taker in resource exports. The earlier pure-world-price-taker calibration ($\alpha_{pQm}=1$, $\rho_{pQm}=0$) is superseded; the price-taker economics survives. The mining VA-price level is the corresponding random-walk accumulator $p^{level}_{Qm,t} = p^{level}_{Qm,t-1} + \pi^{Q}_{m,t}$ (`au_pac.mod:1626`). This is why the composite $\pi^Q$ responds so strongly to a commodity-price shock — a 10% commodity-price boom lifts composite $\pi^Q$ to **+1.62 %/q** (§4.2.6), traced in full in the open-economy/commodity diagnosis (§9): the $w^{pQ}_m = 0.1166$ weight on a near-full-pass-through mining leg dominates the muted non-mining response.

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

**Cost-push shock ($\varepsilon^{pQ}_{nm}$, 1pp).** A one-percentage-point non-mining cost-push shock raises VA-price inflation $\pi^Q$ by **+0.69%/q** on impact and headline inflation $\pi^{au}$ by +0.078%/q, and is mildly contractionary on the output gap ($\hat{y}_{au}\,-0.09\%$ @Q13; $\ln Q$ shows a small early peak of $+0.09\%$ @Q6). The exchange-rate gap depreciates ($s^{gap}\,+1.00\%$ @Q5). This is the canonical supply-shock signature: the deflator that anchors every other price moves, output contracts modestly, and the central bank leans against the inflation. Source: `paper_numbers_manifest_2026-06-09.md` §4.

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
when unemployment is above its steady state — and two FR-BDF refinements (audit fixes W3 and W8b)
were added: a **trend-NAIRU** leg $+\kappa_w\,(\tilde u^*/100)$, so that slack is measured as the
cyclical unemployment gap *net of* the NAIRU deviation (a higher NAIRU $\Rightarrow$ less slack
$\Rightarrow$ higher wages), and a backward **wage-norm error-correction** $-\lambda_{rw}\,rw\_gap_{t-1}$
that disinflates wages when last quarter's real wage ran above productivity:

$$\pi^w_t = \lambda_w \pi^w_{t-1} + \gamma_w \pi^c_t - \kappa_w \, pv_{u,gap} + \kappa_w\,\tilde u^*_t/100 + (1 - \lambda_w - \gamma_w) \bar{\pi}_t + (1 - \lambda_w) \Delta \ln Prod_t - \lambda_{rw}\,rw\_gap_{t-1} + \varepsilon^w_t$$

where $\tilde u^*$ is the trend-NAIRU deviation (an exogenous AR(1), $\rho_{u^*}=0.97$, SS = 0) and
$rw\_gap = \pi^w - \pi^Q - \Delta\ln Prod$ is the real-wage-growth gap (predetermined, 0 at SS).

### Table 4.4.1: Wage Phillips curve coefficients (constrained OLS)

| Parameter | Symbol | Estimate | Notes |
|-----------|--------|----------|-------|
| Persistence | $\lambda_w$ | **0.0872** | own-lag $\pi^w$ |
| CPI passthrough | $\gamma_w$ | **0.8628** | near-full CPI indexation |
| Unemployment-PV slope | $\kappa_w$ | **34.32** | OLS slope 0.3432 (per pp u-rate, t=−2.96 SIG) $\times100$ units fix; sign convention $-\kappa_w \cdot pv_{u,gap}$ ⇒ positive structural Phillips slope |
| Trend-NAIRU leg | $+\kappa_w\tilde u^*/100$ | **34.32** | W3: same $\kappa_w$, slack = cyclical − NAIRU |
| Wage-norm EC speed | $\lambda_{rw}$ | **0.03** | W8b: real-wage-gap dampener (FR-BDF wage norm) |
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

**The slack-slope units fix ($\kappa_w$).** The live $\kappa_w=34.32$ is the constrained OLS slack
slope of $0.3432$ per percentage-point unemployment (t=$-2.96$, statistically significant) rescaled
by $\times 100$, because the live equation applies $\kappa_w$ to the **fraction-class** present-value
term $pv_{u,gap}$ (where one unit of fraction $=$ 100 percentage points, with an Okun-style $\approx
1{:}1$ scaling). An earlier draft imposed a near-flat Phillips curve ($\kappa_w \approx 0.34$ against
the fraction-class regressor), which muted the slack channel by roughly $100\times$ and made CPI VA-price
monetary transmission near-zero ($\pi^{au}\approx -0.001\,\%/q$). Restoring the units-consistent slope
($\kappa_w=34.32$) re-activates the wage-Phillips slack channel without disturbing the GDP-gap IRF; the
lesson — never impose a stylised "flat Phillips" fact against a *significant* estimate — is documented
in the deep-audit record.

Three notable features survive the restriction. First, the CPI-passthrough coefficient
$\gamma_w = 0.87$ is large and dominant — Australia's Fair Work Commission annual wage review anchors
a substantial fraction of award-rate and enterprise-agreement floor wages to the CPI, with flow-on
effects to non-award private bargaining that tracks the FWC decision. Second, the underlying
unemployment-gap slope of $0.34$ per pp (live $\kappa_w = 34.32$ after the fraction-class units fix)
is significant (t=$-2.96$); under the sign convention `... − κ_w · pv_u_gap` this
corresponds to a *positive* structural Phillips slope (higher unemployment → lower wage growth),
consistent with the FR-BDF wp736 specification and with the post-2015 RBA literature on Australian
wage dynamics (Cassidy and Doyle 2018; Bishop and Cassidy 2017). Third, own-lag persistence
$\lambda_w = 0.08$ is weak, so the constrained inflation-anchor weight collapses to 0.05 and AU wage
inflation is, to a first approximation, contemporaneous CPI plus the cyclical Phillips term. The
production model writes back the live constrained values $\lambda_w = 0.0872$, $\gamma_w = 0.8628$,
$\kappa_w = 34.32$ (the slack slope $0.3432$ re-estimated on the seasonally-adjusted unemployment
rate, then $\times100$ units-rescaled to the fraction-class $pv_{u,gap}$).

In the headline 100bp monetary tightening, wage inflation troughs at $\pi^w = -0.0501\,\%/q$ @Q7
(`gen_var_irfs.m` cross-check) and returns fully to anchor by Q200, consistent with long-run
money-neutrality ($\pi^w @Q200 \approx 0$).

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
employment level is a share-weighted composite of the non-mining-market clone plus three thin,
output-derived legs (mining, non-market public, and agriculture). With the non-market and
agriculture carves added, the live composite is the four-way (`au_pac.mod:1798`):

$$\ln n_{level,t} = (share^n_{nm} - share^n_{nmk} - share^n_{ag})\,\ln n^{nm}_{level,t} + share^n_{nmk}\,\ln N^{nmk}_t + share^n_m\,\ln N^{m}_t + share^n_{ag}\,\ln N^{ag}_t,$$

with the additive carve-out weights $share^n_{nm}=0.98$, $share^n_{nmk}=\mathbf{0.31}$ (non-market public
persons, ABS Labour Account; carved off the clone, so the effective clone weight is $\approx 0.64$),
$share^n_m=0.02$ (mining) and $share^n_{ag}=0.026$ (agriculture). The clone term carries the full
PAC/expectation machinery of §4.4.2; the others are **no-PAC, output-derived** legs. The mining leg is

$$\ln N^{m}_t = \ln N^{m}_{t-1} + n_{q,m}\,\Delta \ln Q^{m}_t,$$

a thin reporting equation that converts mining VA growth into mining employment growth with an
elasticity $n_{q,m} = 0.2414$ (AU OLS, t=2.07; low, reflecting that mining is capital-intensive;
NEMIN build-phase accelerator $a^{nem}_3=0.176$ on top). The non-market public leg $\ln N^{nmk}$ and
the agriculture leg $\ln N^{ag}$ (Leontief loading $n_{q,ag}=0.25$) are likewise thin output-derived
series with no PAC. Because all three thin legs together enter at small additive weights (mining 2%,
agriculture 2.6%) and carry no expectation term — and the larger non-market leg ($share^n_{nmk}=0.31$)
is acyclical/care-economy-driven — the cyclical dynamics of the composite, and hence of the
unemployment gap $\tilde{u} = -\ln n_{level}$, are driven predominantly by the non-mining clone. The
aggregate observable employment level is then $\ln N = \ln N_{star} + \ln n_{level}$, with the level
trend $\ln N_{star}$ cumulating the target growth $\Delta \ln N^{*,bar}$ of §4.4.2.

**Sector wage satellites and the two-speed test (2026-06).** Three additions make sector wage dynamics visible without recomposing the aggregate $\pi^w$. (i) A **mining wage satellite** $\pi^w_m$ (T0.4, `estimate_mining_wage.m`, ABS 6345 sector WPI): a follower of aggregate wages ($\rho_{wm}=0.706$, $t=15.3$) plus a NEMIN build-phase premium $\theta_{wm}$ that is **significant at $t=2.85$** — the resources-boom two-speed wage premium is real and now representable. (ii) A **public-sector wage follower** $\pi^w_{nmk}$ (T1.9, `estimate_public_wage.m`, ABS 6345 public/private WPI): caps-then-catch-up dynamics with $\rho_{wnmk}=0.196$ at horizon $h=0$, an additive satellite (never recomposed into aggregate $\pi^w$). (iii) The **aggregate spillover test** (T2.5, `estimate_wage_spillover.m`): adding $\kappa_{spill}\cdot share^n_m\,(\Delta\ln I^B_m - \Delta\ln K^m)$ to the aggregate wage Phillips curve gives $\kappa_{spill}=+0.39$ ($t=0.64$), written back verbatim — at the 2% mining employment share the aggregate spillover is statistically nil, which *is* the two-speed answer: the premium lives in the mining satellite, not in economy-wide wages. Separately, the non-market employment carve-out weight was updated to the latest Labour Account share, $share^n_{nmk}=0.31$ (T0.5; was the 0.25 sample mean, understating the care-economy weight in the unemployment gap, ${\sim}24\%$ of $\tilde u$), and an **NDIS/care-economy trend leaf** (T1.7, `estimate_nmk_trend.m`) carries the non-market employment trend differential ($+0.94\%$/yr full-sample, $+2.04\%$/yr in the NDIS era) into non-market potential and employment.




### 4.5 Household consumption (FR-BDF Section 4.6.1)

#### 4.5.1 Target equation: a wealth-anchored OCOR cointegrating target

The consumption block has been substantially restructured (2026-06) to carry the full ECB-MC household income-and-wealth structure in gap space. The pre-port specification anchored consumption to a single permanent-income state and routed *all* wealth effects (where present at all) through a short-run term. The current block instead places **wealth and the household income sources in the I(1) cointegrating *target*** — the ECB-MC `DE_HH_OCOR` form — so that wealth now carries a genuine long-run marginal propensity to consume for the first time, while the short-run equation (§4.5.2) carries the hand-to-mouth income legs.

The consumption target $\hat c_t$ (the I(1) cointegrating object the level $\ln C$ error-corrects toward) is an AR(1) in permanent income, the user-cost (real-rate) pair, the income-output ratio, the PAYG tax wedge, **plus the new wealth and income-source legs**:

$$\hat c_t = \rho^{c}_{aux}\,\hat c_{t-1} + a_{c,y}\,(\ln Q^{N}_{cyc,t-1} - \ln Q^{N}_{g,t-1}) + a_{c,i}\,\tfrac{\tilde\imath_{t-1}}{100} + a_{c,\pi}\,\tfrac{\tilde\pi^{au}_{t-1}}{100} + a_{c,yh}\,\widehat{yh}_{t-1} + a_{c,PAYG}\,\tau^{PAYG}_{gap,t-1}$$
$$\qquad +\; \underbrace{a_{c,w}\,wealth^{gap}_{t-1} + \beta_{cl}\,\widehat{wt}^{H,real}_{t-1} + \beta_{ct}\,\widehat{tr}^{H,real}_{t-1} + \beta_{cp}\,\widehat{prop}^{H,real}_{t-1}}_{\text{ECB-MC OCOR wealth + income legs (new)}} + \varepsilon^{var\_c}_t$$

The income base $\ln Q^{N}_{cyc} - \ln Q^{N}_{g}$ is net of the own-production G slice (a balanced-budget stand-in); $\tilde\imath$ and $\tilde\pi^{au}$ enter as the user-cost (real-rate) pair $a_{c,i}=-a_{c,\pi}$ (deflated to fractions by $/100$). The **wealth/income legs are entered in *additive gap-space form***, not the ECB-MC levels $(\,\text{income}-\text{wealth}\,)$ homogeneity-degree-1 normalisation: in AUSPAC every term is already a detrended, SS-zero deviation, so the ECB subtraction is unnecessary and would entangle the wealth sign (a net loading $a_{c,w}-\sum\beta<0$ would flip the wealth$\to$target response negative). The additive form gives wealth a clean positive loading $a_{c,w}$ with an effective long-run cointegrating MPC of $a_{c,w}/(1-\rho^{c}_{aux}) = 0.12$. This is the **first time wealth carries a genuine LR cointegrating MPC** in AUSPAC.

### Table 4.5.1: Consumption target ($\hat c$) coefficients (OCOR cointegrating target)

| Parameter | Symbol | Value | Description |
|-----------|--------|-------|-------------|
| Target persistence | rho_c_aux | 0.581 | AR(1) on the target |
| Permanent-income elasticity | a_c_y | 0.419 | =1−rho_c_aux (unit perm-income) |
| User-cost (rate) leg | a_c_i | −0.48 | display ×100; FR-BDF anchor (wp1044 α₁=−1.15) |
| User-cost (inflation) leg | a_c_pi | 0.48 | =−a_c_i (real rate = (i_gap−π_au_gap)/100) |
| Income-output ratio leg | a_c_yh | 0.10 | calibrated (unit 0.419 breaks BK) |
| PAYG tax wedge | a_c_PAYG | −0.1 | tax wedge on the target |
| **Wealth anchor (OCOR)** | **a_c_w** | **0.05** | composite-wealth leg; eff. LR MPC a_c_w/(1−rho_c_aux)=0.12 |
| **Labour permanent-income leg** | **beta_cl** | **0.03** | wt_H_real_gap leg (ECB DE_HH labour source) |
| **Transfer leg** | **beta_ct** | **0.02** | tr_H_real_gap leg (≈¼ labour share; countercyclical) |
| **Property leg** | **beta_cp** | **0.0** | DROPPED — wrong-signed/insig on AU (gross −0.008 t=−0.4) |

> **Note (industry split).** In the post-split model the permanent-income base $\ln Q^{N}_{cyc}-\ln Q^{N}_{g}$ is the *aggregate* potential-cycle gap of the **five-way** GVA partition (mining 0.118 / non-mining-market ex-agriculture 0.583 / non-market 0.185 / dwellings 0.093 / agriculture 0.021), no longer the old single-sector or two-sector gap. The forward PAC expectation term $pac\_expectation_{pac\_c}$ feeding the short-run equation (below) is projected onto the sectoral belief state $[\hat{y}_{nm},\,\hat{q}^{m}_{gap},\,\hat{y}_{nmk},\,\hat{y}_{dw},\dots]$ and the $h$-vector was regenerated and written back. Consumption remains one of the two surviving "discounting" PAC blocks (alongside housing investment); the three aggregate factor-demand PAC blocks were retired into sector composites.

> **Note (belief seam, no regen).** The realized target law above loads the new wealth/income gaps, but the *belief companion* `var_c` (in `aux_consumption.mod`) does **not** — the $h\_pac\_c$ literals feeding $pac\_expectation_{pac\_c}$ are unchanged and no `build_pv_var` regeneration was triggered. This is a documented realized-vs-belief seam (it mirrors the pre-existing asymmetry whereby $\hat c$ already loads the I(1) $\ln Q^{N}_{cyc}$ that the belief omits). With $a_{c,w}=\beta_{c\ast}=0$ the entire arc collapses to bit-identical, which is how it was staged.

> **Note (endogenous DSR, 2026-06).** The debt-service term $\alpha_{DSR}\,\Delta DSR_t$ is now fed by a *structural* debt-service-ratio law rather than an exogenous AR(1) — the cash rate moves household debt service through the mortgage rate (§4.10.7). The consumption loading itself, $\alpha_{DSR}=-0.10$ ($t=-0.38$, right-signed but insignificant, written back verbatim with its explicit $/100$ class seam), remains the weak leg; the DSR *mechanics* (the RBA cash-flow arithmetic) are now honest and scenario-usable.

#### 4.5.2 Short-run PAC equation (1st-order, FR-BDF eq 61) with three hand-to-mouth income legs

Eq. (24), following FR-BDF eq. 61, with the level $\ln C$ error-correcting toward the OCOR target $\hat c$ of §4.5.1 and carrying **three hand-to-mouth (liquidity-constrained) income legs** — one for each ECB-MC household income source (labour, transfers, property):

$$\Delta \ln C^{level}_t = b^c_0 (\hat c_{t-1} - \ln C^{level}_{t-1}) + b^c_1 \Delta \ln C^{level}_{t-1} + pac\_exp(pac\_c) + b^c_2\,\tfrac{\tilde\imath_{t-1}}{100} + b^c_3 \hat{y}_{au,t} + \alpha_{c,r}\, pv_{r,lh,gap,t}$$
$$\qquad +\; \underbrace{b_{HtM}(\widehat{wt}^{H,real}_t - \hat{y}_{au,t}) + b_{HtM,tr}(\widehat{tr}^{H,real}_t - \hat{y}_{au,t}) + b_{HtM,pr}(\widehat{prop}^{H,real}_t - \hat{y}_{au,t})}_{\text{three HtM income-source legs}} + \alpha_{c,w}\,wealth^{gap}_t + b_{PAC,c}\,\Delta\bar{y}_{gap,t-1} + \lambda_{toti}\,tot_{gap,t} + \varepsilon^c_t$$

Two coefficients in this short-run equation have been **retired to zero** in the restructured block:

- **$\alpha_{c,w}=0$ (SR wealth term RETIRED, Layer C1, 2026-06).** Wealth was moved out of the short-run equation entirely and into the OCOR cointegrating target (§4.5.1, $a_{c,w}=0.05$) — the ECB-MC convention is to place wealth in the target *only*. Keeping a short-run $\alpha_{c,w}\,wealth^{gap}$ term *and* the target leg would double-count the channel. The symbol survives in the code for staging continuity (it multiplies $wealth^{gap}$ with a zero coefficient) but is economically dead.
- **$\alpha_{c,r}=0$ (real-rate Euler DEMOTED, D1).** The forward-summed real-lending-rate channel was demoted from its calibrated $-0.95$ to zero. That term was the dominant *amplifier* that made full-MCE consumption explode (the ECB-(RE)BASE diagnosis: their consumption block carries no direct real-rate term, which is precisely why their full/hybrid MCE *dampens* rather than amplifies). With $\alpha_{c,r}=0$ the real-rate channel now reaches consumption only through the user-cost legs of the OCOR target ($a_{c,i}/a_{c,\pi}$) and through housing/income wealth, which is the ECB-MC routing.

The `pv_r_lh_gap` object (the discounted PV of the real-lending-rate gap, defined recursively with the consumption discount factor $\beta_c=0.95$, $pv_{r,lh,gap,t}=(1-\beta_c)(i^{LH}_t-\pi^c_t-r^{LH}_{SS})+\beta_c\,\mathrm{E}_t[pv_{r,lh,gap,t+1}]$) is retained in the equation but is now inert ($\alpha_{c,r}=0$); it remains one of the financial forward jumpers active under the HYBRID and full-MCE regimes (§7), where it is *kept* on the VAR belief in HYBRID. The real lending rate is deflated by **consumer-price inflation $\pi^c_t$**, which the FR-BDF pricing port ties to the live consumption-deflator error-correction mechanism of §4.5.3.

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

#### Short-run income / wealth legs (deployed `au_pac.mod`)

The deployed short-run equation carries the three hand-to-mouth income legs and the (now zero) short-run wealth term:

| Parameter | Symbol | Value | Description |
|-----------|--------|-------|-------------|
| Labour HtM leg | b_HtM | 0.32 | MPC on the labour-income gap (wt_H_real_gap), wp1044 anchor |
| **Transfer HtM leg** | **b_HtM_tr** | **0.05** | extra MPC on transfer income (W8a; transfers have higher MPC) |
| **Property HtM leg** | **b_HtM_pr** | **0.05** | MPC on property income (Layer A; single-eq insig, calibrated conservative) |
| **SR wealth term** | **alpha_c_w** | **0.0 (RETIRED)** | wealth moved to the OCOR target (§4.5.1); kept here double-counts |
| Real-rate Euler (forward NPV) | alpha_c_r | **0 (DEMOTED, D1)** | was −0.95; the full-MCE amplifier — removed |
| ToT income channel | lambda_toti | 0.0 | dead on AU (§4.5.4) |
| Disposable-income leg | b_di_c | 0 | orphan (wp1044 Eq 35 has no di_gap channel) |

> **Production-model parameterisation.** The estimates in Table 4.5.2 are the standalone L2 iterative-OLS identification. The deployed `au_pac.mod` writes back $b^c_0=0.2307$, $b^c_1=0.0100$ (clamp), and sets the forward real-rate NPV channel to $\alpha_{c,r}=0$ (demoted from the old calibrated $-0.95$; the free-$\alpha_1$ estimate $\alpha_1\cdot\chi=-1.27$ vs French $-1.15$ still records that the *level* of the channel sits in the right neighbourhood, but it is now routed through the OCOR target's user-cost legs $a_{c,i}/a_{c,\pi}$, ECB-MC style, rather than a short-run forward amplifier). The model's $b_{PAC,c}$ is set to 0.8263 (the retained pre-OLS posterior, within the L2 90% interval [0.332, 1.360]), not the standalone 1.564, to keep the growth-neutrality term conservative under the sectoral belief VAR. The labour HtM leg is set to its wp1044 anchor $b_{HtM}=0.32$ (the AU short-run identification $b_3=0.027$, $t=0.35$, lacks the wages-plus-transfers level-differential variation that pins down hand-to-mouth dynamics, so the theory value is imposed); the transfer and property HtM legs $b_{HtM,tr}=b_{HtM,pr}=0.05$ are small, calibrated-conservative refinements on top.

**Three quantitative findings**:

1. **$\beta_0$ is comparable across AU and France.** AU consumption mean-reverts to its permanent-income target at a broadly similar speed to France ($\beta_0 = 0.231$ vs 0.29). Of the five PAC blocks this is the closest cross-country agreement and the only block where AU's ECM speed is **not** several times faster than France's, validating the wp1044 PAC framework for the consumption block specifically.
2. **$\alpha_1$ rescaled match (historical evidence; channel since demoted).** The reduced-form forward-real-rate effect is $\alpha_1\cdot\chi$. On AU L2 (SA layer) $\alpha_1 = -126.7$ (inflated because $\chi_{AU}\approx 0.010$ is near zero from the low $\beta_1$), so the reduced form is $\alpha_1\cdot\chi_{AU} =$ **−1.27**, vs wp1044's $\alpha_1 =$ **−1.15** — i.e. the AU estimate of the forward-real-rate sensitivity in consumption is ~110% of France's and structurally signed correctly. In the *deployed* model this short-run channel has nonetheless been demoted to $\alpha_{c,r}=0$ (the D1 fix, to align with ECB-MC consumption, which carries no direct real-rate Euler term); the estimate is retained here only as evidence that the channel's *level* was identified in the right neighbourhood.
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

#### 4.5.5 The three household income sources (labour, transfers, property)

The OCOR target and the short-run HtM legs both read three real income-source gaps — the AUSPAC counterparts of the ECB-MC household-income decomposition (`DE_HH` labour `DINL`, transfer `DINT`, property `DINP`). Each is a stationary AR(1) with cyclical/policy forcing, SS-zero, and feeds consumption with a source-specific MPC:

$$\widehat{wt}^{H,real}_t = \rho_{wtH}\,\widehat{wt}^{H,real}_{t-1} + \alpha_{wtH,y}\,\hat{y}_{au,t-1} + \alpha_{wtH,u}\,u^{gap}_{t-1} + \alpha_{wtH,\tau}\,\tau^{PAYG}_{gap,t-1} + \varepsilon^{wtH}_t \quad\text{(labour)}$$
$$\widehat{tr}^{H,real}_t = \rho_{tr}\,\widehat{tr}^{H,real}_{t-1} + \alpha_{tr,u}\,u^{gap}_{t-1} + \alpha_{tr,\tau}\,\tau^{PAYG}_{gap,t-1} + \varepsilon^{tr}_t \quad\text{(transfers, countercyclical)}$$
$$\widehat{prop}^{H,real}_t = \rho_{prop}\,\widehat{prop}^{H,real}_{t-1} + \alpha_{prop,y}\,\hat{y}_{au,t-1} + \alpha_{prop,ph}\,ph^{gap}_{t-1} + \alpha_{prop,i}\,\tfrac{\tilde\imath_{t-1}}{100} + \varepsilon^{prop}_t \quad\text{(property = dividends + imputed rent + net interest)}$$

### Table 4.5.5: Household income-source gap processes

| Source | Persistence | Forcing | Source |
|--------|-------------|---------|--------|
| Labour (`wt_H_real_gap`) | rho_wtH=0.50 | alpha_wtH_y=0.50, alpha_wtH_u=0.30, alpha_wtH_tau=−0.40 | W8(a) calibrated |
| Transfers (`tr_H_real_gap`) | rho_tr=0.50 | alpha_tr_u=0.30 (countercyclical), alpha_tr_tau=−0.40 | W8(a) calibrated |
| Property (`prop_H_real_gap`) | **rho_prop=0.644** (t=7.2) | alpha_prop_y=0.377 (t=1.1), **alpha_prop_ph=0.256** (t=3.0 SIG), alpha_prop_i=0.50 | Layer A, ABS 5206 A2302916W |

The **property-income process is estimated** on the ABS 5206 Household Income Account (dividends + imputed rent + net interest received, the ECB `DE_HH_DINP` source): persistence $\rho_{prop}=0.644$ ($t=7.2$) and the housing/rent-valuation loading $\alpha_{prop,ph}=0.256$ ($t=3.0$, significant) are AU-estimated; the cyclical $\alpha_{prop,y}$ is weak ($t=1.1$) and the interest-income loading $\alpha_{prop,i}=0.50$ is held conservative. The labour and transfer processes are calibrated (W8a): labour is procyclical ($\alpha_{wtH,y}=0.50$) and transfers are countercyclical ($\alpha_{tr,u}=0.30$: unemployment up $\to$ benefits up), with both reduced by a higher PAYG wedge. Note that the property leg in the OCOR target was *dropped* ($\beta_{cp}=0$, Table 4.5.1) and the property HtM leg held to $b_{HtM,pr}=0.05$ — the single-equation property MPC is wrong-signed/insignificant on AU data (gross $-0.008$, $t=-0.4$), so the property *income process* is live but its consumption pass-through is minimal.

#### 4.5.6 The composite wealth gap (housing + financial)

The OCOR wealth leg $a_{c,w}\,wealth^{gap}$ reads a stationary, $\rho_w$-smoothed composite of the in-model wealth gaps (ECB-MC `TWR = FWN + HWN`, total net worth = financial + housing):

$$wealth^{gap}_t = \rho_w\,wealth^{gap}_{t-1} + (1-\rho_w)\big(\kappa_{ph}\,ph^{gap}_{t-1} + \kappa_{fw}\,fwstock^{gap}_{t-1} + \kappa_{nfa}\,nfa^{gdp}_{t-1}\big)$$

### Table 4.5.6: Composite wealth gap weights

| Parameter | Symbol | Value | Description |
|-----------|--------|-------|-------------|
| Wealth-stock smoothing | rho_w | 0.90 | predetermined, slow-moving stock |
| Housing weight | kappa_ph | 1.00 | dwelling-price gap (HWN) |
| Financial weight | kappa_fw | 0.50 | financial-wealth stock fwstock_gap (FWN) |
| External (NFA) weight | **kappa_nfa** | **0.00 (OFF, D3 RETIRED)** | NFA→consumption AU-rejected + reversion-unsafe |

The housing leg ($\kappa_{ph}=1.00$, the dwelling-price gap $ph^{gap}$) and the financial leg ($\kappa_{fw}=0.50$, on the financial-wealth stock $fwstock^{gap}$ of §4.5.7) are the two live wealth channels. The external NFA leg is **permanently off** ($\kappa_{nfa}=0$, the D3 channel retired 2026-06-19): a direct NFA$\to$consumption leg is reversion-unsafe (the NFA accumulator permanently shifts under shocks, so loading it onto a consumption level breaks the gap-reversion gate) *and* AU-data-rejected (the financial-wealth MPC came back $t=-0.2$, wrong-signed). The faithful ECB-MC external channel is *indirect* (NFA $\to$ net interest income $\to$ property income $\to$ OCOR), whose active half AUSPAC already carries via $\alpha_{prop,i}$ in the property-income process.

#### 4.5.7 The SFC saving$\to$wealth loop (the income–saving–wealth accounting tie)

Layer D-lite closes the income$\to$saving$\to$wealth accounting in gap space. The household saving-rate gap is disposable-income gaps minus the consumption gap (ECB-MC `GSN = DIN − CON`):

$$s^{H}_{gap,t} = w^{sav}_{L}\,\widehat{wt}^{H,real}_t + w^{sav}_{T}\,\widehat{tr}^{H,real}_t + w^{sav}_{P}\,\widehat{prop}^{H,real}_t - c^{share}_{sav}\,\ln C^{level}_t$$

and the financial-wealth *stock* gap is its revalued lag plus the saving inflow (ECB-MC `DE_HH_FWN` = revalued lag + net-lending B9N):

$$fwstock^{gap}_t = \rho_{fw}\,fwstock^{gap}_{t-1} + \alpha_{fw,y}\,\hat{y}_{au,t-1} + \alpha_{fw,i}\,\tfrac{\tilde\imath_{t-1}}{100} + \omega_{sav}\,s^{H}_{gap,t-1} + \varepsilon^{fw}_t$$

### Table 4.5.7: SFC financial-wealth stock and saving-rate gap

| Parameter | Symbol | Value | Description |
|-----------|--------|-------|-------------|
| Fin-wealth persistence | **rho_fw** | **0.802** (t=13.7) | equities/super sticky; ABS 5232 A83722657A |
| Fin-wealth rate loading | **alpha_fw_i** | **−0.675** (t=−2.56 SIG) | wealth FALLS with rates (equity/bond valuation) |
| Fin-wealth cyclical loading | alpha_fw_y | 0.10 | procyclical prior (B-EST −0.08 insig → small +) |
| Saving inflow weight | omega_sav | 0.10 | SFC tie: saving flow into the stock (slow secular) |
| Labour saving share | w_sav_L | 0.71 | labour share of gross disposable income |
| Transfer saving share | w_sav_T | 0.12 | transfer share of GDI |
| Property saving share | w_sav_P | 0.10 | property share of GDI |
| Consumption share | c_share_sav | 0.88 | = 1 − AU saving ratio (~0.12) |

The financial-wealth stock dynamics are **estimated** on ABS 5232 (A83722657A): persistence $\rho_{fw}=0.802$ ($t=13.7$) and the rate loading $\alpha_{fw,i}=-0.675$ ($t=-2.56$, significant) — financial wealth *falls* with the policy rate via equity/bond revaluation, which is the wealth channel of monetary policy. The saving inflow $\omega_{sav}=0.10$ is deliberately small: per-quarter valuation moves (~0.7%/100bp) dwarf saving flows (~0.06%), so saving is the slow secular accumulation, not the cyclical driver, and the stock reverts at the valuation root $\rho_{fw}=0.802$ (reversion-safe in both regimes). The income shares $w^{sav}_{L,T,P}=0.71/0.12/0.10$ and $c^{share}_{sav}=0.88$ are ABS 5206 GDI shares; the $s^{H}_{gap}$ line is the AUSPAC deviation-form rendering of the ECB-MC nominal-disposable-income identity (`DINL/DINT/DINP → DIN`, minus `CON`). A root-0.95 saving-dominated accumulator was tested and *rejected* (saving rises in downturns, so a saving-dominated stock would rise under tightening — wrong sign, plus a slow tail that broke HYBRID reversion).

**Wealth/income$\to$consumption IRF signatures.** A house-price boom raises $wealth^{gap}$ by $+0.67\%$ $\to$ feeds $\hat c$ $\to$ $\ln C$ $+0.18\%$ @Q8 $\to$ output gap $\hat y^{au}$ $+0.059\%$ (all revert). A financial-wealth boom ($\varepsilon^{fw}$) lifts $\ln C$ by $+0.032\%$. A labour-income boom raises saving $\to$ financial wealth $+0.076\%$ (the SFC tie closing). These channels are the load-bearing reason the production monetary IRF de-muted to a $-0.2718\%$ output-gap trough (§7): the wealth/income arc plus the $b3_x$ export fix pulled the real-side transmission trough earlier (Q8) and deeper than the old single-sector $-0.081\%$ @Q4.

**E-SAT auxiliary** (wp736 Tables 4.6.3-4, eq. 25):
$\hat{c}_t = 0.60 \hat{c}_{t-1} + 0.06 \hat{y}_{t-1} - 0.04 \tilde{i}_{t-1} + 0.005 \tilde{\pi}_{t-1} - 0.03 \tilde{u}_{t-1} + 0.39 \widehat{yh}_{t-1}$

The consumption auxiliary is the most complex of the seven, featuring a nested PV structure in which the income-output ratio ($\widehat{yh}$) feeds into consumption ($\hat{c}$) and creates PV-squared dynamics (wp736 Table 4.6.4).

<!-- Figure 4.5.1 (historical dynamic-contribution decomposition of Δlog c) deferred; MCMC-phase regen scripts removed in Phase L2 cleanup. The only contribution number with a committed source is the COVID dummy d_20Q2=−13.04 (`results_consumption.txt`), reported in Table 4.5.2; the structural error-correction term toward the OCOR permanent-income-and-wealth target dominates the remaining quarters, with the new wealth/income legs (the OCOR $a_{c,w}\,wealth^{gap}$ + $\beta_{cl/ct}$ income legs, and the short-run HtM income legs $b_{HtM}/b_{HtM,tr}/b_{HtM,pr}$) contributing at house-price and labour-income turns. The forward real-lending-rate NPV channel $\alpha_{c,r}\cdot pv_{r,lh,gap}$ is now inert in the realized path ($\alpha_{c,r}=0$, D1) and is active only as a financial forward jumper under the HYBRID/full-MCE regimes. -->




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

with PAC expectation term keyed off the non-mining gap. Because the PAC restriction is rejected when the equation is iteratively OLS-estimated on AU data, the deep parameters $(b_0,b_1,b_2,b_3,\omega)$ are run in the **Option-1 fallback** — the wp1044 Table 3.5.13 calibration imported verbatim ($b_0/b_1/b_2/b_3 = 0.096/0.33/0.11/0.69$; live values listed under "Option 1 implementation" below), not the explosive iterative-OLS estimates of Table 4.6.2. The decisive change versus the single-sector paper is the **test series**: the wp1044 calibration had previously been validated/rejected only against *total* (mining-inclusive) non-dwelling GFCF. The P3.7 audit (#3) re-tests it on a genuine ex-mining series — `data/nonmining_investment_quarterly_cvm.csv` (ABS 5204 T64 non-mining-market industry GFCF, chain volume, plus the 5625 capex disaggregation), via `estimate_pac_business_inv_nm.m`. The result confirms the rejection on the *right* series.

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

**Option 1 implementation.** Because the PAC restriction is rejected on AU data (above), the non-mining clone `ln_ib_level_nm` is run as an Option-1 *fallback*: the **wp1044 Table 3.5.13 calibration is imported verbatim** into the production model (Phase L2 P1c, `43ed22c`), rather than the explosive iterative-OLS coefficients of Table 4.6.2. The Option-1 fallback *is* the French calibration: there is no separate AU write-back of the ECM speeds. The live deep parameters in `dynare/au_pac.mod` (lines 3688–3691; `omega_ib`, `sigma_ces` at 1103/1279) are:

```matlab
% Non-mining clone ln_ib_level_nm — Option-1 fallback = wp1044 calibration imported
% (PAC restriction rejected on the ex-mining series → French BI calibration imported verbatim)
b0_ib    = 0.096;    % EC speed on I*_B/I_B   (wp1044 Table 3.5.13)
b1_ib    = 0.33;     % Δlog I_B lag 1         (wp1044 Table 3.5.13)
b2_ib    = 0.11;     % Δlog I_B lag 2         (wp1044 Table 3.5.13, depth-2 PAC)
b3_ib    = 0.69;     % Δ non-mining df gap (yhat_nm)  (wp1044 Table 3.5.13)
omega_ib = 0.35;
% sigma_ces = 0.5366 (AU labour-FOC) ≈ wp1044's 0.50
```

(These are the same 0.096 / 0.33 / 0.11 / 0.69 values as the wp1044 calibration column of Table 4.6.2 above, R²=0.83 on FR data, harvested from `results_business_inv.txt`. Under the Option-1 decision they are now the live coefficients the model integrates — the AU iterative-OLS estimates of the right-hand column are rejected.)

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

Aggregate business investment remains rate-sensitive through the non-mining leg and the user-cost channel, while the rate-insensitive mining leg dampens the aggregate. Under the headline **100bp monetary tightening** in the production VAR (REGIME=0; scale ×2.26), aggregate `ln_IB` troughs at **−3.61% @Q15** and `dln_ib` at **−0.45% @Q6** — a moderate response, the trending-`dl` investment block error-correcting toward a trending capital target while reading the persistent policy rate (§7.2.2); the levels revert to ≈ 0 over the long horizon (−0.17 @Q200; §7.1.2). These investment-component peaks sit underneath the de-muted aggregate output response (the production output gap now troughs at **−0.329% @Q8**, deepened from the prior draft's −0.081% by the wealth/income→consumption arc and the `b3_x` export-sign fix; §7.2). Business investment's responses to commodity, government-spending and foreign-demand shocks are production-grade (the full non-monetary gate passes 10/10, §7.5); a 10% commodity boom lifts aggregate investment growth modestly on impact ($\Delta\ln I^B$ +0.46% @Q2 — the former "+35%" capex surge of intermediate drafts was a ×100 units leak removed by the 2026-06 coupling rescale, §9.6). These figures are regenerated from the live production model (Dynare 7.0-arm64 / MATLAB R2026a; purely backward, $\max|\mathrm{eig}(T)| = 1.0$).

**E-SAT auxiliaries** (wp736 Tables 4.6.11–12; unchanged): the output-gap and user-cost auxiliaries continue to drive the non-mining leg's PAC expectation through the E-SAT VAR, now keyed off the non-mining gap:

Eq. (29): $\widehat{ib}_t = 0.59\,\widehat{ib}_{t-1} + 0.15\,\hat{y}^{nm}_{t-1} + 0.04\,\tilde{\pi}_{t-1} - 0.02\,\tilde{u}_{t-1}$

Eq. (30): $\widehat{rKB}_t = 0.55\,\widehat{rKB}_{t-1} + 0.24\,\tilde{i}_{t-1}$

**Cross-references**:
- §3.6 (hybrid calibration: when local data doesn't identify) — methodological rationale for the non-mining wp1044 fallback.
- §4.6.2 / §2 supply side — the mining capacity ratchet feeds mining potential `ln_QN_m` and the **five-way** GVA potential partition (mining, non-mining-market ex-agriculture, non-market public, dwellings, agriculture).
- §5.3 (cross-block findings: business investment structurally rejects wp1044) — economic interpretation; the split tests one of the three rejection hypotheses (heterogeneous mining vs non-mining capex).
- §5.5 (Australian commodity→domestic-demand transmission is weak — a cross-block diagnosis) — why the muted mining-investment loading contributes to the weak, mildly expansionary commodity IRF.


### 4.7 Housing investment (FR-BDF Section 4.6.3, wp1044 §3.5.2 Eq 37) — Phase L2 AU-estimated PAC + FR-BDF housing-deflator ECM

**Reader's overview.** The housing-investment block keeps the wp1044 §3.5.2 Eq 37 PAC form, but three things have changed relative to the single-sector paper. First, the short-run coefficients are now the **AU-estimated values written verbatim into the production model** (no Bayesian/MCMC posterior layer — that estimation route was retired project-wide in the OLS pivot). Second, under the industry split the housing-investment PAC expectation is keyed off the **multi-sector gap vector** — non-mining-market $\hat{y}^{nm}$, mining utilisation $\hat{q}^{m}$, non-market $\hat{y}^{nmk}$ and dwellings $\hat{y}^{dw}$ — rather than the single aggregate gap. Third, the FR-BDF pricing port adds a genuine **housing-investment deflator ECM** ($\pi^{IH}$): like the business-investment deflator $\pi^{IB}$, it inherits the permanent exchange-rate component through the import price *level* $p^{M,level}$, so a permanent depreciation passes into dwelling-investment prices without any re-pointing of the gap manifold. Fourth — the 2026-06 industry-blocks upgrade (§9.6) — the block gained an estimated **Tobin-Q price-to-construction-cost** term ($b^{ih}_{ph}=0.0778$ on the RPPI-to-dwelling-IPD margin, re-activating the long-zeroed price channel), **adaptive expected capital gains** ($c_{eg}=+0.548$, $t=2.5$), a unit **population-pressure** desired-stock term ($\kappa_{ih,pop}\,\Delta\ln\overline{pop}$, $\kappa_{ih,pop}=1.0$) entering the level law, and a **population-pressure housing-demand state** $hd^{gap}$ feeding house prices ($\alpha_{ph,hd}=+0.85$, $t=2.2$; §4.10.6); and two **dimensional-honesty seam fixes** (the $dln\_ph$ rate forcing's missing $/100$ and the $a_{ih,i}$ auxiliary-target seam) put the housing rate channels at their estimated — roughly $25{\times}$ smaller than accidental — scale. That seam pass moved the then-current headline monetary IRF $-0.18\to-0.081\%$; the production headline output-gap trough has since deepened to **$-0.2718\%$ @Q8** (the wealth/income→consumption arc and the `b3_x` export-sign fix de-muted real-side transmission; §7.2), but the housing block itself is unchanged by that arc — there is **no wealth-arc spillover into the housing or business-investment level laws** (the household wealth/income gaps feed consumption only).

#### 4.7.1 Target equation (FR-BDF eq 66)

The household-investment target depends on permanent household income, the mortgage-rate gap, and the housing-price (Tobin's Q) gap (eq. 31):

$$\Delta \ln I^{H*,bar}_t = \kappa_{ih,inc}\,(pv_{yh,t} - pv_{yh,t-1}) - \lambda_{hyst}\,\kappa_{mort}\,(i^{LH}_t - i^{LH}_{SS}) + \lambda_{hyst}\,\kappa_{ph}^{hyst}\,ph\_gap_{t-1}$$

The mortgage-rate and housing-price terms are gated by $\lambda_{hyst}$ (= 0 in the long-run-money-neutral production configuration), keeping the reported $\ln IH$ trend free of any permanent shift from a transitory nominal shock; this trend block is reporting-only ($\ln IH$ feeds no model dynamics). The interest-rate channel reaches actual housing investment through the short-run PAC expectation and the E-SAT auxiliary, not through this trend. (The hysteresis Tobin's-Q loading is the live `kappa_ph_hyst` parameter, renamed 2026-06-19 from `kappa_ph` to break a name collision with the wealth-composite weight `kappa_ph=1.00` of §4.5.)

### Table 4.7.1: Household-investment target coefficients (`au_pac.mod`)

| Parameter | Symbol | Value | Description |
|-----------|--------|-------|-------------|
| Target persistence | rho_ih_star | 0.95 | Calibrated |
| Permanent-income loading | kappa_ih_inc | 0.03 | wp736 eq 66 |
| Mortgage-rate gap | kappa_mort | 0.048 | Calibrated |
| Housing Tobin's Q (hysteresis) | kappa_ph_hyst | 0.03 | Calibrated (renamed from `kappa_ph`) |

#### 4.7.2 Short-run PAC equation (2nd-order, FR-BDF eq 67)

The live housing-investment level law (`au_pac.mod` `ln_ih_level` block) is

$$\Delta \ln I^{H,level}_t = b^{ih}_0\,(\widehat{ih}_{t-1} - \ln I^{H,level}_{t-1}) + b^{ih}_1\,\Delta \ln I^{H,level}_{t-1} + b^{ih}_2\,\Delta \ln I^{H,level}_{t-2} + \mathrm{PAC}^{ih}_t + b^{ih}_3\,\hat{y}_t + b^{ih}_{ph}\,\bigl(ph\_gap_{t-1} - (p^{IH}_{t-1}-p^{C}_{t-1})/100\bigr) + c_{eg}\,\Delta\ln P^H_{t-1} + \kappa_{ih,pop}\,\Delta\ln\overline{pop}_t + \varepsilon^{ih}_t$$

The final $\kappa_{ih,pop}\,\Delta\ln\overline{pop}_t$ term ($\kappa_{ih,pop}=1.0$, unit pass-through) routes population-driven desired-stock growth directly into housing-investment growth — the demand-side counterpart to the population-pressure house-price state $hd^{gap}$ (§4.10.6).

The direct interest-rate term $b^{ih}_4\,\tilde{i}_{t-1}$ is set to zero ($b^{ih}_4 = 0$; Dynare lists `b4_ih` among the "not used in the model" parameters): the rate channel already enters twice — through the target's $\kappa_{mort}$ term inside $\mathrm{PAC}^{ih}$, and through the auxiliary $pv_{ih,aux}$ (rate loading $a_{ih,i}$, see below). A direct ad hoc term would triple-count it. The second Δlog lag $b^{ih}_2$ is likewise zeroed. Two 2026-06 estimated terms (T1.5/T1.6, `estimate_housing_tobinq.m` / `estimate_housing_capgains.m`, jointly estimated in matched form) re-activate the price side: the **Tobin-Q price-to-cost** term $b^{ih}_{ph}=\mathbf{0.0778}$ ($t=0.62$ verbatim once the momentum term absorbs part of the level effect; the cost-margin regressor — house price *relative to the construction-cost deflator* — identifies better than the price-only variant, $R^2$ 0.144 vs 0.134, and resolves the 2021–24 episode where prices rose but costs rose faster) carries the explicit $/100$ seam on the percent-class deflator levels; and the **adaptive expected-capital-gains** term $c_{eg}=\mathbf{+0.5481}$ ($t=2.53$, significant; bracketing the ECB-MC 0.4 prior, PEER-A carries adaptive Δ4 gains) loads on lagged real house-price growth. A switch of the house-price rate forcing from the policy rate to the mortgage rate $i^{LH}$ was tested and **rejected** (the policy rate fits better on every statistic — house prices respond to rate *news* faster than the mortgage stock reprices).

**Multi-sector PAC expectation.** Under the industry split, the housing PAC expectation term $\mathrm{PAC}^{ih}_t$ (the projected forward sum delivered by the E-SAT belief VAR) loads on the **four sectoral gaps separately** (live `pac_expectation_pac_ih` block): the non-mining-market gap $\hat{y}^{nm}$ (h-loading 0.130), the mining utilisation gap $\hat{q}^{m}$ (0.025), the non-market gap $\hat{y}^{nmk}$ (0.034) and the dwellings gap $\hat{y}^{dw}$ (0.020), replacing the single $\hat{y}_t$ term of the single-sector model; the belief-VAR $h$-vector was regenerated and written back accordingly.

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

with $\rho_{ih,aux} = 0.699$ (90% CI [0.600, 0.797]), $a_{ih,y} = 0.3010$ (= $(1-\rho_{ih,aux})$, a unit income elasticity), $a_{ih,\pi} = +0.3132$ and $a_{ih,u} = 0$. In the live realized `ih_hat` block the income regressor is the cyclical non-mining VA gap $\ln QN^{cyc}_{t-1}$ (not the contemporaneous aggregate $\hat{y}_t$). The rate leg is the **real**-rate pair $a_{ih,i}=-a_{ih,\pi^{au}}=\mathbf{-0.3132}$ in display (per-annual-pp) space with an **explicit $/100$ class seam** in the `ih_hat` target (the T2.7 fix, 2026-06: the percent-class rate was previously multiplied raw into the fraction-class target — an accidental ${\times}25$ effective coupling whose closure moved the then-current headline monetary IRF $-0.12\to-0.081\%$; the regenerated belief-vector rate loading fell $-0.048\to-0.0044$). This auxiliary supplies the structural mortgage-rate transmission to housing investment that the direct $b^{ih}_4$ term (zero) would otherwise have double-counted.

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
| ECM speed | b_ECM_pih | 0.0080 | AU two-step EG (t=1.38 weak; was wp1044 0.07) |
| LR domestic-VA weight | omega_pih | 0.9626 | AU two-step EG (ABS 5206 IPD, T=184; t=107; was wp1044 0.17) |

**Permanent FX inheritance.** The import-price level $p^{M,level}_t = p^{M,level}_{t-1} + (\pi^{M}_t - \bar{\pi}^{au}_t)$ is a random-walk accumulator carried *off* the gap manifold and driven, through the import-price ECM, by the orthogonal permanent FX/commodity shocks ($\varepsilon^{e,perm}$, $\varepsilon^{pcm,f}$) rather than by the monetary shock $\varepsilon^{i}$. The dwelling-deflator target $p^{IH*,level}$ still loads on $p^{M,level}$ with weight $(1 - \omega_{pih})$, so a *permanent* depreciation still passes through the import-price level with **no re-pointing of the housing block required** (the same automatic mechanism carries $\pi^{IB}$ via $p^{M,level}$). The size of that FX channel, however, is now **small** for dwellings: under the AU two-step EG re-estimate the long-run weight on the domestic VA price is $\omega_{pih}=0.9626$ (t=107; the dwelling deflator tracks the GDP deflator ~1:1, dwellings being domestically produced), leaving only $(1-\omega_{pih})=0.037$ on the FX-bearing import-price level — versus the wp1044-anchored 0.17/0.83 split of earlier drafts. The direct VA-price and import-price pass-throughs ($\alpha_{pih}, \beta_{pih,m}$) are AU-estimated, small, and statistically insignificant; the ECM term toward the (now domestically-dominated) target is the operative permanent channel. Because $\pi^{IH}$ is reporting-only ($\ln IH$ feeds no model dynamics), the re-estimate is bit-identical for the gap manifold; the ECM *speed* ($b^{ECM}_{pih}=0.0080$, t=1.38 weak) and the short-run dynamics remain model-form consistent.

#### 4.7.4 Housing investment in the model's IRFs

Under the headline **100bp monetary tightening** in the production VAR (REGIME=0; scale ×2.26, H = 200), housing investment $\ln IH$ troughs at **−1.18% @Q8**, with the growth rate $\Delta \ln ih$ peaking at **−0.31% @Q4**; both revert toward ≈ 0 over the long horizon ($\ln IH$ level −0.43 @Q81; §7.1.2). These component peaks sit beneath the de-muted aggregate output-gap trough of **−0.329% @Q8** (§7.2) — the housing block's own deepening (the 2026-06-22 re-estimation onto measured ABS dwelling investment lowered $b^{ih}_0$ from 0.60 to 0.32, slowing dwelling adjustment) contributes to that aggregate. Earlier drafts quoted housing-investment troughs of $-29\%$ in the level and $-7.4\%$ in the growth rate; those magnitudes rode the two housing cross-class seams (the $dln\_ph$ rate forcing's missing $/100$ and the $a_{ih,i}$ target seam) and were removed by the 2026-06 dimensional-honesty pass (§9.6) — post-fix, house prices themselves trough $\approx-0.6\%$ per 100bp (${\approx}-4\%$ cumulative at 400bp, the RBA evidence range). Housing remains an early-moving, rate-sensitive component — its trough (Q3–Q5) leads business investment (Q6, level Q15) — reflecting variable-rate mortgage transmission through the target, the E-SAT auxiliary, and the now-cash-anchored mortgage rate (§4.10.5). These figures are regenerated from the live production model (Dynare 7.0-arm64 / MATLAB R2026a; purely backward, $\max|\mathrm{eig}(T)| = 1.0$).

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

The short-run exchange-rate elasticity $b^x_3$ is the **headline 2026-06 trade fix**. The free AU estimate came back at $b^x_3 = -0.3610$ — wrong-signed (a depreciation *lowering* exports) and insignificant — and that sign error propagated into two pathologies: a depreciation made exports *fall*, and a commodity boom (which appreciates the AUD) made GDP *contract*; it also inflated the NFA monetary response 4–5×. We therefore **impose the wp1044 theory value $b^x_3 = +0.10$** (a depreciation raises exports), matching the sibling competitiveness loadings elsewhere in the trade and FX blocks. The correction *de-mutes* monetary transmission — the production-VAR headline output-gap trough moves from $-0.2568\%$ to $-0.2718\%$ and the HYBRID trough from $-0.30\%$ to $-0.4278\%$ (§7.2) — because the export channel now transmits the policy-induced AUD appreciation into a (correctly-signed) demand drag rather than a perverse offset.

Total export growth is then **decomposed** into a resource and a non-resource stream that sum to it by construction (with $w^{res}_x$ the mining share of gross exports):

$$\Delta \ln X^{res}_t = \eta_{xm} \cdot \Delta \ln Q^m_t + b_{xres} \cdot s\_gap_t, \qquad \Delta \ln X^{nonres}_t = \frac{\Delta \ln X_t - w^{res}_x \cdot \Delta \ln X^{res}_t}{1 - w^{res}_x}$$

where $\Delta \ln Q^m_t$ is mining value-added growth from the supply block (§4.2). The resource stream is supply-driven: with near-full export of mining output the volume elasticity to mining VA is unity ($\eta_{xm}=1.0$), and the RER elasticity is calibrated to zero (the aggregate RER elasticity is already insignificant; the resource RER channel runs through the commodity-currency block, §4.11).

Two points are essential to the model's coherence. (i) `dln_x_res` / `dln_x_nonres` are **reporting-only decomposition variables** — they feed no other equation and have no IRF or real-economy impact. (ii) The commodity→export effect is *not* added back into the non-mining demand gap; mining value added reaches GDP only through the mining supply side ($w^m_{qn}\,\ln Q\!N^m + w^m_{qn}\,q^m\_gap$, the capacity ratchet plus utilisation gap of §4.2). The earlier industry-split draft subtracted $w_x\,w^{res}_x\,\Delta\ln X^{res}_t$ from the non-mining gap; that was a one-sided phantom drag (it removed demand that was never added) and produced the sign pathology of a commodity boom *contracting* GDP. That subtraction has been removed; resource exports now have no demand-side footprint and, with the $b^x_3$ sign corrected, the commodity boom is mildly expansionary (output gap $+0.273\%$ at Q21, $\ln Q$ rising on the slow capacity–export cycle; §7.3).

##### Table 4.8.1: Export equation coefficients

| Parameter | Value | t-stat | Description | Source |
|-----------|-------|--------|-------------|--------|
| $b^x_0$ (ECM speed) | 0.3632 | −4.4 | Adjustment toward equilibrium (SA data) | `results_exports.txt` |
| $b^x_1$ (persistence) | 0.0923 | 0.97 | AR(1); was 0.8673 on Trend data — see §6.6 | `results_exports.txt` |
| $b^x_2$ (SR world demand) | 0.0220 | (insig) | Contemporaneous US output gap; wp1044 0.25 | `au_pac.mod` |
| $b^x_3$ (SR exchange rate) | **+0.10** | (imposed) | Contemporaneous competitiveness; wp1044 theory value (free AU OLS −0.3610 wrong-signed+insig, the headline 2026-06 fix) | `au_pac.mod` |
| $\beta_x$ (LR foreign-income elasticity) | 1.0 | — | THEORY unit foreign-demand elasticity imposed (AU OLS ≈ 0 insig; was 1.2 wp1044) | `au_pac.mod` |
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

The error-correction *speeds* are strongly significant and AU-estimated on the SA sample: $b^x_0 = 0.3632$ ($t=-4.4$, $R^2=0.20$, $N=121$) and $b^{ne}_0 = 0.3090$ ($t=-4.6$, $R^2=0.25$, $N=103$). The long-run elasticities ($\beta_m$, $\beta_x$, $\gamma_m$, $\gamma_x$) and the short-run foreign-demand/RER coefficients ($b^x_2$, $b^x_3$) are *not* well identified on the AU sample: free OLS returns an insignificant or wrong-signed foreign-income elasticity for both volumes and excessive RER magnitudes (e.g. $\gamma_x \approx -9.5$), and a *wrong-signed* short-run competitiveness coefficient ($b^x_3 = -0.3610$, the pathology corrected to the imposed $+0.10$ above), so these long-run weights and the short-run FX loading are anchored at their FR-BDF wp1044 theory values. This is the same identification asymmetry that runs throughout the trade and pricing blocks: AU data pin the adjustment speeds and short-run persistence, but cannot separate the long-run cointegrating weights against the ~55-year secular openness trend.

The resource/non-resource decomposition ($\eta_{xm}$, $w^{res}_x$) and the mining-capex import content ($\omega^{imp}_m$) are calibrated from ABS input–output and gross-trade shares (`data/closure_shares.csv`; I-O mining-investment import content ≈ 0.16–0.18), not estimated, since they are accounting de-double-counting devices rather than behavioural elasticities. In the aggregate, the export ECM still sees the *same* total $\Delta\ln X$ as before the split (the decomposition sums to it by construction), so the foreign-demand response of exports is unchanged: a 1pp foreign-demand shock (`eps_q_us`) raises the output gap by $+0.0373\%$ at Q4 and depreciates the AUD ($s^{gap}\,+0.2637\%$ @Q3, via the foreign-UIP differential), with the trade and demand channels operating exactly as in the single-sector block.


### 4.9 Demand deflators (FR-BDF two-step ECM system)

The deflator block is the heaviest single change between this draft and the single-sector working paper. The earlier text described AU-PAC's eight demand deflators as **single-equation reduced forms** — own-lag persistence, a contemporaneous VA-price and import-price term, and a growth-neutrality anchor on $\bar\pi$ — and explicitly recorded that the model carried no long-run target levels and no error-correction structure, the deviation from FR-BDF being a deliberate "AU estimation-tractability" simplification. That simplification had a documented cost: it left the consumer-price exchange-rate channel dead (the §0.P3.7 "FX→CPI ≈ 0" diagnosis), and the non-energy import deflator carried a perverse contemporaneous flow term $\beta_{pm,ne}\,s^{gap}_t$ whose OLS coefficient came back at $-8.59$. The FR-BDF pricing port replaces the entire reduced-form block with the genuine **FR-BDF two-step Engle–Granger error-correction system**: each deflator now error-corrects toward an FX-bearing cointegrating *price level*, carried as a random-walk accumulator off the gap manifold, so that a permanent exchange-rate move passes through **permanently** to nominal prices while long-run monetary neutrality is preserved. This section documents the new architecture, the four AU-estimated ECMs (import, energy, export, consumption), the mechanical government deflator, and the permanent-pass-through ↔ monetary-neutrality reconciliation.

#### 4.9.0 The FX-bearing price-level infrastructure (the P-C foundation)

The conceptual obstacle to porting FR-BDF's deflator block was that FR-BDF's deflators error-correct toward *level cointegrating relationships*, whereas AU-PAC is a pure gap/deviation model in which $\max|\text{steady state}| = 0$. The port resolves this by introducing three FX-bearing price *levels* as backward random-walk accumulators that live **off the gap manifold** — the same idiom AU-PAC already used for the foreign price level $\ln P^*$ (`au_pac.mod:1738-1750`):

$$pcm^{f,level}_t = pcm^{f,level}_{t-1} + \varepsilon^{pcm}_{f,t}, \qquad e^{level}_t = e^{level}_{t-1} + \varepsilon^{e}_{perm,t} + (s^{gap}_t - s^{gap}_{t-1})$$
$$pcm^{aud,level}_t = pcm^{f,level}_t + e^{level}_t, \qquad p^{oil,aud,level}_t = p^{oil,usd,level}_t + e^{level}_t.$$

Each level carries a single unit root (BK-tolerated, exactly as $\ln P^*$ does), driven by the two new permanent shocks $\varepsilon^{pcm}_{f}$ (permanent foreign-commodity-price level) and $\varepsilon^{e}_{perm}$ (permanent FX level). Two design properties make this safe. First, the permanent shocks are **orthogonal to the monetary shock $\varepsilon^i$**: the $e^{level}$ law adds only the *transitory* exchange-rate gap change $(s^{gap}_t - s^{gap}_{t-1})$ on top of the permanent component, so a monetary shock — which moves $s^{gap}$ but reverts it — produces **zero permanent FX movement** and the Q200 neutrality result is untouched. Second, the levels enter the model **only through stationary ECM target *differences*** — never as a jumper, a gap, or a belief-VAR regressor — so the Blanchard–Kahn count is left unchanged in *every* regime (production VAR $\max|\text{eig}(T)|=1.0$, purely backward; HYBRID $n_{exp}=3$, $\max|\text{eig}|=1.086982$; full MCE $n_{exp}=5$, $\max|\text{eig}|=1.087$). This is the FR-BDF level-cointegration architecture mapped onto a gap model, and it is the foundation on which the four ECMs below are built.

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

$$s\_gap_t = \rho_s\, s\_gap_{t-1} - \alpha_s^{uip}\, pv^{uip}_t + \alpha_s^{\pi}\,(\tilde{\pi}_t - \tilde{\pi}^{US}_t) - \beta_{s,tot}\, pcom\_gap_t - \alpha_s^{nfa}\, nfa\_gdp_{t-1} + \varepsilon^s_t$$

with $\rho_s = 0.775$, $\alpha_s^{uip} = 0.15$, $\alpha_s^{\pi} = 0.05$, $\beta_{uip} = 0.92$, the commodity-currency loading $\beta_{s,tot} = 0.0003$, and the **D2 FX competitiveness stabiliser $\alpha_s^{nfa} = 0.002$** added in 2026-06 (the ECB-MC `DE_NFAN` net-foreign-asset → exchange-rate loop: a low NFA position depreciates the AUD, which lifts net exports and lets NFA recover; lagged so the steady state is zero). The loading is small and calibrated — like $\beta_{s,tot}$ it sits in the fraction class — because the channel is unidentified on the short AU NFA sample; it closes the external-balance feedback that the pure-UIP exchange rate previously lacked. The commodity loading $\beta_{s,tot} = 0.0003$ (identified in the P3.7 commodity-transmission work on the world-US\$ commodity-price gap, OLS $t = 3.10$; **re-conditioned** 0.0012 → 0.0003 in 2026-06 by the documented sgap-respec procedure — the loading is calibrated to hold the *ratified* total commodity appreciation of $-5.414\%$ @Q4 per 10% boom, and the old value had held it *conditional on* the spurious calibrated-hot CPI legs, whose estimation (§4.9.9) shrank the policy-reaction offset inside the FX equation). The standard NPV form (unit coefficient on the rate gap, $\beta_{uip}$ on the continuation) leaves $pv^{uip}$ undamped on impact: under the forward recursion and the model's Taylor-rule persistence $\lambda_i = 0.9576$, the impact value is $pv^{uip}(0)\approx i_{gap}(0)/(1-\beta_{uip}\lambda_i)\approx 8.4\cdot i_{gap}(0)$, so the spot AUD internalises a large multiple of the contemporaneous policy-rate gap. Under the VAR regime the recursion is backward AR(1) and the peak appreciation is delayed by 10–15 quarters relative to Hybrid/MCE — the FR-BDF-style Hybrid > VAR amplification documented in §7.2.

The added $-\beta_{s,tot}\, pcom\_gap_t$ term makes the AUD appreciate with world commodity prices (commodity-currency channel). It is small but correctly signed and is one of the levers that delivers the coherent commodity-boom response: a 10% commodity-price boom appreciates the AUD by $s\_gap = -5.41\%$ at its Q4 trough (the ratified total, held invariant across the 2026-06 re-conditioning).

Sign convention: $s\_gap > 0$ is AUD depreciation; higher AU rates appreciate the AUD. Steady state $pv^{uip}_{SS} = 0$, $s\_gap_{SS} = 0$ (PPP in the long run); under both the 100bp monetary shock and the permanent-FX shock $s\_gap$ reverts to $\approx 0$ by Q200 (real neutrality). The companion **D3 NFA→consumption leg is retired permanently** ($\kappa_{nfa} = 0$): a direct loading of the net-foreign-asset gap onto consumption is AU-data-rejected and, because `nfa_gdp` shifts persistently under shocks, would break the gap-reversion property; the NFA position therefore feeds the model only through the (stationary, lagged) D2 competitiveness term above and not through household demand. In the headline 100bp tightening the FX trough is $s\_gap = -0.3832\%$ @Q2 (production VAR); the forward-financial HYBRID regime amplifies it to $-2.6134\%$ @Q2 with the NFA/GDP position troughing at $-1.14\%$ before reverting (§7.2).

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

This section closes the demand block. It states the fiscal rule, the expenditure GDP identity, and the way that identity now feeds the *non-mining* output gap under the industry split; it then presents the production-side five-way gross-value-added (GVA) reconciliation that the split introduced; and it documents the commodity-currency term added to the real exchange rate. The Rounds 4–8 calibrated extensions and the Bayesian-expectation consolidation that appeared in earlier drafts of this section have been superseded by the industry split (§§2–3) and the FR-BDF pricing port (§4) and are no longer part of the production model; they are retired in §4.11.6.

#### 4.11.1 Fiscal rule (eq. 42)

$$\Delta \ln G_t = \rho_g \Delta \ln G_{t-1} + \phi_g \, \hat{y}^{au}_t + b_{0,g}\,(\hat g_{t-1} - \ln G_{t-1}) + \varepsilon^g_t$$

with $\rho_g = 0.85$ and $\phi_g = -0.10$. The rule is countercyclical: a positive aggregate output gap shaves government-spending growth. Relative to the earlier draft, government spending is now a genuine **behavioural level-error-correcting process**: the added term $b_{0,g}\,(\hat g_{t-1} - \ln G_{t-1})$ with $b_{0,g} = 0.05$ pulls the spending level back toward a potential anchor $\hat g_t$ (a de-drifted copy of aggregate potential $\ln Q\!N$, error-correcting like every other ECB-MC component), which kills the permanent demand drift that an `eps_g` impulse otherwise injected and makes the long run steady-state-neutral. **Government investment is split out of government consumption** as its own behavioural flow $\Delta\ln I^G_t = g_g + \rho_{ig}(\Delta\ln I^G_{t-1} - g_g) + b_{ig}(\hat g_{t-1} - \ln I^G_{t-1}) + \varepsilon^{ig}_t$ (with $\rho_{ig} = 0.85$, $b_{ig} = 0.05$, the mirror of the consumption level-EC), driving a public-capital PIM ($\ln K^g$); total government demand $w_g = 0.24$ now decomposes into a consumption weight $w_{gc} = 0.20$ and an investment weight $w_{gi} = 0.04$. A persistent government-spending expansion ($+1.6\%$ of GDP) is expansionary through the **own-production supply route** (the fiscal-routing fix lands the non-market own-production share $\theta_{g,nmk} = w_{nm,g}\,w_{gc}/w^{QN}_{nmk} = 0.7551$ of the spending flow in non-market value-added growth), lifting $\ln Q$ to $+1.49\%$ @Q40 while the *market* output gap response is slightly negative ($-0.011\%$ @Q7: the balanced-budget consumption netting closes the demand loop), with a near-flat exchange rate and a negligible CPI response — a tax-financed provision expansion is supply-side, not a demand boom (§7.5).

**Debt-stabilising transfer rule (report-only financing block).** The financing side now closes as a stock-flow-consistent rule: transfers error-correct toward a debt target, $\tau^G_t = \tau^G_{SS} + \kappa_{debt}\,(w_G(-1) - w^{G}_{SS})$ with $\kappa_{debt} = 0.05$ and the net-government-wealth target $w^{G}_{SS} = -1.6$, so the report-only financing block ($\tau_*/b_*/w_*$) is internally consistent and the government net-wealth ratio reverts via the rule. The whole financing block is reporting-only (it feeds no live behavioural equation), so adding the rule is bit-identical to the headline IRFs; the live fiscal-debt channel (sovereign premium, a true debt accumulator, an NFA→consumption link) stays data-gated.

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
| Government $G$ | $w_g = 0.24$ | Government demand ($= w_{gc} = 0.20$ consumption $+\, w_{gi} = 0.04$ investment) |
| Exports $X$ | $w_x = 0.25$ | Goods and services exports |
| Imports $M$ | $w_m = -0.23$ | Goods and services imports |

#### 4.11.3 From the demand aggregate to the non-mining gap (eq. 44)

In the single-sector predecessor, $\hat{y}^{dom}_t$ entered a single backward-accumulating IS gap, $\hat{y}^{au}_t = \hat{y}^{au}_{t-1} + \hat{y}^{dom}_t$. Under the industry split, the demand aggregate now drives the **non-mining market** gap through an *additive narrowing*:

$$\hat{y}^{nm}_t = \hat{y}^{nm}_{t-1} + \hat{y}^{dom}_t - w_{ib}\,w_{ib,m}\,\Delta \ln I^B_{m,t} + \varepsilon^q_t,$$

with the mining share of the business-investment flow $w_{ib,m} = 0.21$. The single subtracted term removes the mining capital expenditure that $\hat{y}^{dom}$ already carries through the composite $\Delta \ln I^B$ (mining VA reaches GDP on the *supply* side only — see eq. 45 — so its capex must not be counted a second time on the demand side). This is the audit-corrected form: the earlier draft additionally subtracted a resource-export term $-\,w_x\,w_{x,res}\,\Delta \ln X^{res}$, which over-removed mining and inverted the sign of the commodity-boom response; resource exports are now reporting-only. The narrowing is *additive* (a subtraction off the stable aggregate, not a $\div\,w_{nm}$ renormalisation), which avoids amplifying the demand feedback loop.

Under the F2 gap-as-residual flip the realised aggregate gap is the residual $\hat{y}^{au}_t = \ln Q_t - \ln Q\!N_t$ (a production/demand hybrid, not a backward accumulator), where $\ln Q$ is built bottom-up as the GVA-weighted sum over the **five** sector value-added branches,

$$\ln Q_t = w^{QN}_m\,\ln Q^m_t + w^{QN}_{nm}\,\ln Q\!N^{nm}_t + \widetilde{y}^{nm,resid}_t + w^{QN}_{nmk}\,\ln Q^{nmk}_t + w^{QN}_{dw}\,\ln Q^{dw}_t + iv\_gap_t + w^{QN}_{ag}\,\ln Q^{ag}_t,$$

so that $\hat{y}^{au}$ inherits each sector's utilisation gap (e.g. $w^{QN}_{ag}\,\hat{y}^{ag}$). The non-market-public and dwellings gaps currently track the non-mining gap and the mining utilisation gap follows its own AR process, $q^{m,gap}_t = \rho_{qm}\,q^{m,gap}_{t-1} + \psi_{qm}\,\widetilde{pcom}_t + \varepsilon^{q,m}_t$ with $\rho_{qm}=0.627$ ($t=10.5$) and a small, insignificant commodity-gap loading $\psi_{qm}=0.020$ ($t=0.94$, written back verbatim). The GVA weights are the **five-way** potential-output partition of §2 — agriculture is now carved out of the non-mining market branch (an exogenous, weather-driven satellite), so the non-mining-market weight falls from $0.604$ to $0.583$.

##### Table 4.11.2: Gross-value-added partition (sector GVA weights, five-way split)

| Sector | Weight | Composition |
|--------|--------|-------------|
| Mining (supply block) | $w^{QN}_m = 0.1180$ | Resource extraction; capacity-ratchet potential |
| Non-mining market (ex-agriculture) | $w^{QN}_{nm} = 0.5830$ | Genuine nonlinear CES core (factor demands + PAC; $\sigma_{nm}=0.545$) |
| Non-market public | $w^{QN}_{nmk} = 0.1849$ | Public administration, education, health |
| Ownership of dwellings | $w^{QN}_{dw} = 0.0928$ | Separate statistical trend (production of rent) |
| Agriculture | $w^{QN}_{ag} = 0.0213$ | Forestry/fishing carve-out; weather-driven satellite (I-O cross-check 0.0217) |

The demand aggregate also feeds the IS bridge with the calibrated multiplier $\lambda_{dom} = 0.399$, closing the Keynesian loop between expenditure and the cyclical gap.

#### 4.11.4 Production-side reconciliation (eq. 45)

The split opens an identity between expenditure-side GDP and the sum of sector value added. On the production side, each sector's *potential* output accumulates its own growth rate,

$$\ln Q^N_{j,t} = \ln Q^N_{j,t-1} + \Delta \ln y^{\ast}_{j,t}, \qquad j \in \{m,\,nm,\,nmk,\,dw,\,ag\},$$

and the five are recombined into a reconstructed aggregate potential at the same GVA weights,

$$\ln Q^N_{recon,t} \equiv w^{QN}_m\,\ln Q^N_{m,t} + w^{QN}_{nm}\,\ln Q^N_{nm,t} + w^{QN}_{nmk}\,\ln Q^N_{nmk,t} + w^{QN}_{dw}\,\ln Q^N_{dw,t} + w^{QN}_{ag}\,\ln Q^N_{ag,t}.$$

Because the aggregate potential-growth law is defined as the same GVA-weighted sum of the sector growths, $\Delta \ln y^{\ast}_t = \sum_j w^{QN}_j\,\Delta \ln y^{\ast}_{j,t}$, the reconstruction matches the headline potential by construction: $\ln Q^N_{recon,t} \equiv \ln Q^N_t$. We verify this numerically on the commodity-shock IRF, where the wedge $\max_t \lvert \ln Q^N_{recon,t} - \ln Q^N_t \rvert = 4.6\times10^{-14}$ over the simulation horizon — machine zero, confirming no leakage across the disaggregation.

A separate **expenditure-vs-production discrepancy** diagnostic is carried (reporting-only, no feedback). The pure demand-side accumulator $\hat{y}^{E}_t = \hat{y}^{E}_{t-1} + \hat{y}^{dom}_t$ — exactly what $\hat{y}^{au}$ was in the single-sector model — is differenced against the post-split weighted-gap identity to form $sd^{gap}_t = \hat{y}^{E}_t - \hat{y}^{au}_t$. Under a pure monetary shock mining is inert and $sd^{gap}_t \approx 0$; under a commodity shock the diagnostic makes any residual demand/supply leak observable and boundable against the published ABS GDP-E/GDP-P statistical discrepancy. It was this guard that exposed the inverted commodity-boom sign of the earlier draft.

#### 4.11.5 Commodity–currency coupling in the real exchange rate (eq. 46)

The real AUD gap is the UIP-augmented process

$$s^{gap}_t = \rho_s\,s^{gap}_{t-1} - \alpha_s^{uip}\,\widetilde{\imath}^{uip}_t + \alpha_s^{\pi}\,(\pi^{au,gap}_t - \pi^{us,gap}_t) - \beta_{s,tot}\,\widetilde{pcom}_t - \alpha_s^{nfa}\,nfa\_gdp_{t-1} + \varepsilon^s_t,$$

where the commodity-currency term $-\,\beta_{s,tot}\,\widetilde{pcom}_t$ with $\beta_{s,tot} = 0.0003$ (re-conditioned 2026-06 to hold the ratified total appreciation under the estimated CPI legs, §4.10.4) is the channel added in the audit, and the final term $-\,\alpha_s^{nfa}\,nfa\_gdp_{t-1}$ with $\alpha_s^{nfa} = 0.002$ is the D2 net-foreign-asset competitiveness stabiliser (§4.10.4). The pure-UIP exchange rate of the predecessor model missed the well-documented appreciation of the AUD with world commodity prices; the coefficient was identified as the elasticity of the real AUD (the log trade-weighted-index HP gap, in percentage points) to the model's commodity gap $\widetilde{pcom}_t$, an AR($\rho_{pcomgap}=0.745$, estimated, §4.2.3) accumulator of $\Delta \ln pcom_t$. The regression uses the **world** US-dollar commodity price (GRCPAIUSD), not the A\$ index, because the latter embeds the exchange rate and yields a spurious negative loading; on the world price the estimate is $\beta_{s,tot} = +0.0624$ ($t = 3.10$, $R^2 = 0.053$, $N = 175$), robust to using the one-quarter lag of the commodity gap ($+0.050$, $t = 2.45$) and to the consistent-filter HP-gap ($+0.22$, $t = 5.9$) and cointegrating-levels ($+0.107$, $t = 6.7$) specifications. The term enters $s^{gap}$ with a *minus* (a rise in $s^{gap}$ is a depreciation in the model's convention), so a commodity boom raises $\widetilde{pcom}_t$, pushes $s^{gap}$ down, and appreciates the AUD — cheapening imports, lifting real income, and disinflating, consistent with the resource-exporter benchmark.

The channel is visible in the headline IRFs. A $10\%$ commodity-price boom (§4.2.6, §7.5) appreciates the AUD to a trough of $s^{gap}\,-5.4663\%$ at Q4 (the ratified $\approx -5.4\%$ total) and is modestly expansionary, the output gap near-flat early ($+0.2308\%$ @Q4) and peaking at $\approx +0.273\%$ @Q21 (the honest capacity–export cycle, post coupling-rescale), with on-impact inflation of $\pi^{au}\,+0.107\%/q$ through the estimated CPI component legs — the corrected sign and magnitude relative to the pre-cure value of $\ln Q\,-0.441\%$ at Q13, where the broken demand-side double-subtraction, mis-scaled commodity loading, *and* the wrong-signed export-FX coefficient ($b^x_3 = -0.3610$, §4.8) together made a boom contractionary.

#### 4.11.6 Native nominal aggregates (P·Q overlay)

The model now carries a first-class set of **nominal** expenditure aggregates as trending I(1) levels, each the real volume plus its own deflator level (in log points), in the ECB-MC `DE_YEN/...` idiom:

$$\ln Y^{EN}_t = \ln Q_t + pQ^{level}_t/100, \quad \ln C^N_t = \ln C_t + p^{C,level}_t/100, \quad \ln I^{BN}_t = \ln I^B_t + p^{IB,level}_t/100,$$
$$\ln I^{HN}_t = \ln I^H_t + p^{IH,level}_t/100, \quad \ln G^N_t = \ln G_t + p^{Qg,level}_t/100, \quad \ln X^N_t = \ln X^{level}_t + p^{X,level}_t/100, \quad \ln M^N_t = \ln M^{level}_t + p^{M,level}_t/100,$$

together with a stationary nominal trade-balance-to-GDP ratio $tbn\_gdp_t = w_x(\ln X^N_t - \ln Y^{EN}_t) - w_m(\ln M^N_t - \ln Y^{EN}_t)$ (steady-state zero). Nominal GDP $\ln Y^{EN}$ decomposes a 100bp tightening into its real and price parts ($\approx -0.37\%$ = real $-0.27\%$ + price $-0.12\%$). These aggregates are a **report-only overlay**: they are downstream of the real volumes and deflators and feed no behavioural equation, so adding them is bit-identical to the headline IRFs. They are the first stage of the broader nominal-P·Q migration (endogenous *nominal* expenditure shares replacing the fixed real-volume weights of §4.11.2), which is scoped separately and is *not* yet live.

#### 4.11.7 Retired material (Rounds 4–8 extensions and expectation consolidation)

Earlier drafts of this section documented six calibrated "Rounds 4–8" extensions (a foreign policy-rate process, a demographic trend, a three-way tax decomposition, a market/non-market VA split, and three RBA-style nowcasters), together with a Bayesian-expectation "consolidation" that wired the new shocks into the PAC policy-function coefficients and re-validated the cached MCMC posterior. None of that material survives in the production model and it is removed here:

- The **market/non-market VA split** (former Round 7) is subsumed by the richer five-way GVA partition of §2 and the reconciliation identity above; it is no longer an identity bolted onto a single $\hat{y}^{au}$.
- The **Bayesian-expectation consolidation** and all $h_{pac}$ cherrypicking against cached MCMC posteriors are obsolete: the project moved from MCMC to single-equation OLS estimation, and the belief-VAR $h$-vectors are now regenerated under the split's $\hat{y}^{nm} + q^{m,gap}$ state (§3), not under the retired tax/demographic states.
- The remaining calibrated nowcasters and foreign policy-rate auxiliaries are not part of the estimated core and are not carried into the redraft; any future re-introduction would enter through the open-economy/foreign block rather than this identity.

The substantive content that this section now carries — the fiscal rule, the expenditure identity, the additive narrowing into the non-mining gap, the production-side reconciliation, and the commodity-currency term — reflects the live model on `main`.


### 4.12 AU-PAC modelling choices and simplifications

This subsection documents the modelling choices that shape AU-PAC. The headline monetary-transmission channels — cost of capital, exchange rate, mortgage rate, expectations, the wage–price spiral, and now a full household income/wealth→consumption arc (§4.5) — are all implemented and estimated on AU data. Several structural bodies of work that the original single-sector specification predated are now in production and shape the choices below: the **industry split** (§4.1–§4.2), which partitions gross value added into *five* potential-output branches (mining, non-mining market, non-market public, ownership of dwellings, and agriculture), with the non-mining-market branch a **genuine nonlinear CES** aggregator ($\sigma_{nm}=0.545$ bites); the **FR-BDF pricing port** (§4.9), which re-specifies all eight deflators as two-step Engle–Granger error-correction equations onto FX-bearing price *levels*; the **wealth/income→consumption arc** (§4.5), which wires the ECB-MC household income and wealth structure into an OCOR cointegrating consumption target plus a stock-flow-consistent saving→wealth loop; and the **native nominal aggregates** (§4.11.6). A subsequent ECB-BASE-alignment rebuild (§2.2) then re-specified the behavioural blocks to error-correct toward trending (`dl`) targets and switched the production expectations to a VAR companion. The current model carries **373 declared endogenous variables (418 with auxiliaries), 80 exogenous shocks, and 553 parameters**; in its production VAR configuration it is purely backward, with a bounded linearised transition (**max|eig(T)| = 1.0**, `max|steady_state| = 0`, long-run money-neutral with `lambda_hyst = 0`). Several wp736 features remain simplified or omitted; each is flagged below.

**Trends specification.** Gap variables (`yhat_au`, `pi_au_gap`, etc.) are constructed *once* from the raw data by HP-filter detrending and fixed-anchor calibration for $\bar{i}_{ss}$, $\bar{\pi}_{ss,au}$, $\bar{\pi}_{ss,us}$ (matching the RBA and Fed inflation targets). This is data *transformation* — extracting cyclical components from observable levels — and is the AU-PAC analogue of wp736 §4.9 eqs 127–130, which performs the same trend/cycle decomposition using exponential-smoother trends. It is not data *smoothing* in the sense of the Kalman-smoothed-targets approach we evaluated in §5.3: the gap variables are observed inputs to the model, not unobserved targets reconstructed from a fitted model. Convergence to the balanced growth path is asserted via the linearised gap formulation; §7.1.1 validates BGP stability under off-SS impulses, and the five-way potential-output reconciliation identity `ln_QN_recon ≡ ln_QN` holds to $\approx 10^{-13}$ across all shocks.

**Sectoral net-financial-wealth dynamics.** AU-PAC includes the four sectoral wealth gap variables (`w_F, w_G, w_H, w_N`) with calibrated steady-state targets (Appendix A.6) and accumulation equations following wp736 eqs 116–126. Stabilisation transfer rules ($\tau_{TF}, \tau_{TN}, \tau_{TG}$ in wp736 §4.8.5 and §4.10) are not implemented. Long-run convergence of the four wealth ratios is validated empirically under off-SS perturbations — all four converge with 2–3 quarter half-lives — but no analytical proof of BGP convergence under arbitrary shocks is provided.

**Conditional projection framework.** AU-PAC's conditional forecasting (§7.5) and pseudo-real-time recursive forecast (§6.5) take the US bloc, foreign demand, and commodity-price paths as external assumptions while letting domestic policy and demand respond endogenously. The exogenisable variables are `yhat_us`, `pi_us`, `dln_pcom`, and optionally `i_au` for RBA path-conditioning experiments. No analogue to the Eurosystem BMPE harmonisation (wp736 §4.11) is required.

**Energy / non-energy import deflator split (now implemented).** Earlier drafts used a single aggregate import deflator with a commodity-price loading in place of the separate energy / non-energy split of wp736 §4.7.5 (eqs 88–91). The FR-BDF pricing port (§4.9) now carries the split explicitly: a non-energy import deflator `pi_m_ne` that error-corrects onto a foreign-price-in-AUD target (P-D) and an energy import deflator `pi_m_e` that error-corrects onto an oil-price-in-AUD target (P-B). Because Australia is a net energy *exporter*, the energy leg is given the conservative FR-BDF cost-share weight rather than an AU-estimated one (no clean AU energy-import split exists); the non-energy leg carries the AU-estimated short-run and error-correction pass-throughs (§4.9, Table 3.1).

**Institutional CPI-indexation channel.** Wage indexation in AU is set institutionally through the Fair Work Commission's annual wage review, which sets award rates and award-floor enterprise agreements covering a substantial fraction of the workforce (no direct analogue to wp736 §4.5.1 eq 51's SMIC equation). AU-PAC's wage Phillips curve §4.4.1 captures this explicitly through the consumer-price indexation term $\gamma_w \cdot \pi^c$, a strong passthrough that absorbs most of the cyclical wage signal once the AU institutional setting is properly specified. The constrained wage-Phillips persistence/indexation estimates ($\lambda_w = 0.0872$, $\gamma_w = 0.8628$, sum binding at $\approx 0.95$) are BK-compatible; the slack slope is $\kappa_w = 34.32$, the OLS estimate $0.3432$ per pp of unemployment ($t=-2.96$, **significant**) re-scaled $\times 100$ to apply to the fraction-class slack the live equation feeds it (1 fraction $= 100$pp, Okun $\approx 1{:}1$) — a units fix that *un-mutes* a previously near-flat slope (the wage-Phillips slack is genuinely identified; only the CPI-direct channel is flat). The unconstrained fit ($\lambda = 0.208$, $\gamma = 1.459$) raises $R^2$ from 0.32 to 0.43 but violates Blanchard–Kahn.

**E-SAT stability check.** AU-PAC reports the eigenvalue check empirically: the AU companion matrices of the per-block belief VARs have all eigenvalues with modulus $\le 1$, confirming stationarity, and the frozen policy-function projections satisfy $\chi \cdot \max|\text{eig}| < 1$ for all surviving PAC blocks. A formal characterisation along the lines of wp736 Appendix A.1 is left as future work.

### 4.13 AU adaptations vs FR-BDF design

This subsection collects, in one place, the principal departures of AU-PAC from the FR-BDF wp736 design. The departures are organised by the *kind* of adaptation: empirical findings revealed by AU data, intentional structural simplifications, adaptations to local market structure, calibration imports from wp736, fiscal-block differences, and methodological choices. Research extensions deferred for future work are summarised in [`next_session.md`](../next_session.md) under "Remaining work".

#### 4.13.1 AU empirical findings

These are substantive AU econometric results that emerge from the estimation rather than design decisions.

**AU flat Phillips curve in price and quantity blocks**. The estimates deliver small cyclical output-gap slopes across the price and quantity blocks. The single-equation CPI-Phillips OLS identifies persistence ($\lambda_{pi} = 0.257$, $t = 2.76$) while the output-gap, VA-price, and import channels are individually insignificant ($\kappa_{pi} = -0.015$, $t = -0.27$; $\alpha_{pc} = 0.048$, $t = 0.71$; $\beta_{pc,m} = -0.014$, $t = -0.69$; $R^2 = 0.08$). The CPI-indexation channel in the wage equation and the strong CPI-passthrough loadings in the deflators together absorb most of the cyclical wage and demand-block signal. (The consumption block previously carried a real-rate present-value term $\alpha_{c,r}\,pv_{r,lh,gap}$; under the D1 demotion this coefficient is now set to $\alpha_{c,r} = 0$ in *all* regimes — the forward-summed real-rate Euler term was the amplifier that made full-MCE blow up, and ECB-MC consumption carries no direct real-rate term — so the consumption block's cyclical sensitivity now runs through the rate-level channel and the wealth/income arc of §4.5 rather than a real-rate Euler; see D1 in §7.3.) This is consistent with the post-2015 RBA literature on AU wage non-responsiveness (Cassidy and Doyle 2018; Bishop and Cassidy 2017) and with the broader OECD finding that the Phillips curve has flattened.

**AU trade-block short-run elasticities re-estimated on seasonally-adjusted data**. The short-run trade dynamics were originally estimated on the ABS *Trend* (Henderson-smoothed) export/import volume series, whose mechanically high AR(1) ($b_{1,x} = 0.867$, $b_{1,m,ne} = 0.743$) was spurious and drove an 11-quarter IRF oscillation. Re-estimating on the *seasonally-adjusted* series gives naturally damped, insignificant autoregressive terms — $b_{1,x} = 0.092$ ($t = 0.97$) and $b_{1,m,ne} = 0.185$ ($t = 1.87$) — with error-correction speeds $b_{0,x} = 0.363$ ($t = -4.4$) and $b_{0,m,ne} = 0.309$ ($t = -4.6$); the oscillation disappears and no AR constraint is required (§7.3.6). The long-run trade-block elasticities ($\beta_x$, $\beta_m$) remain FR-BDF-anchored because direct full-system identification of the long-run elasticity with a US-output-gap proxy for foreign demand is fragile — the AU mining-boom cycle (2003–2014) is collinear with the US output-gap series at the long-run frequencies that identify $\beta_x$.

**AU consumption surprise-rate channel not separately identified**. The direct rate-*change* consumption coefficient $b_{di,c}$, identified via local-projection IV using lag-instrumented $\Delta i_{au}$, produces wrong-signed estimates on AU data alone. The interpretation, supported by the RBA discussions of monetary-policy surprises (Beechey and Wright 2009; Bishop and Tulip 2017), is that endogenous-policy responses to demand contaminate $\Delta i_{au}$ as an instrument, and that high-frequency RBA OIS surprises would be required to identify the channel cleanly. Pending those data, $b_{di,c}$ is **set to zero** in the L2 audit (rather than carrying the wrong-signed estimate or the FR-BDF prior). The consumption response is now dominated by the interest-rate-*level* channel ($b^c_2 = -0.71$ display) and the new household income/wealth arc (the three hand-to-mouth income legs and the OCOR wealth-anchored cointegrating target, §4.5); the earlier forward-NPV real-lending-rate channel ($\alpha_{c,r} \cdot pv_{r,lh,gap}$) is retired ($\alpha_{c,r} = 0$, D1). The household terms-of-trade income channel is likewise estimated to be **dead** ($\lambda_{toti} = 0$, $t = -0.50$ in the matched form), which — together with low consumer exchange-rate pass-through and the high foreign-ownership share of mining — is the load-bearing reason the commodity-boom transmission to households is weak in AU (§4.6, §6).

#### 4.13.2 AU structural simplifications

These are intentional model omissions, each motivated by AU data limitations or a substantive simplification.

**Permanent income proxy**. The consumption target's permanent-income variable `pv_yh` (eq. 22) discounts the output gap $\hat{y}_{au}$ rather than wp736's PV of disposable income $y^H$ (wp736 §4.6.1, eq 58). AU national accounts (ABS 5206) do not publish a quarterly real-disposable-income series spliced consistently back to 1994Q1 at the frequency and break-adjustment needed for the wp736 specification; the output-gap proxy is the closest stationary AU analogue and inherits the same balanced-growth-path neutrality property. Quantitatively this matters chiefly in fiscal-multiplier experiments.

**No new-housing-investment deflator p_IH**. The household-investment target (eq. 31) omits the $\gamma_1$ new-housing-deflator channel from wp736 eq 66. ABS 5206 publishes only an aggregate dwelling-investment deflator (Cat. 8731 series), so the AU specification absorbs the new-housing-deflator channel into the aggregate $\pi_{ih}$ term rather than separately identifying a new-vs-existing housing split.

**Real housing user cost simplified to nominal rate gap**. The mortgage-rate term in eq. 31 is written $-\kappa_{mort}(i^{LH} - i^{LH}_{SS})$ (nominal rate gap) rather than the PV(π^Q)-deflated wp736 form. Real-rate transmission to housing now runs primarily through the re-anchored cash-rate mortgage rate (§4.10.5) and the endogenous debt-service ratio (§4.10.7), the load-bearing AU-specific cash-flow chain, rather than the (now-retired, $\alpha_{c,r}=0$) consumption real-lending-rate NPV.

**Housing-price equation restructured**. The AU housing-price equation `eq_ph_gap` augments a simple AR(1) with explicit demand-gap and credit-conditions channels, replacing the AR(2) inflation-anchor form of wp736 §4.6.4 (eq 70). The restructuring reflects the AU empirical finding that housing-price inflation is dominated by demand-side and credit-cycle dynamics rather than a backward inflation expectations process. The spliced 1959+ AU housing series ([data/house_price_history_long.csv](../data/house_price_history_long.csv)) supports the demand-and-credit channels with first-stage F-statistic 432. The housing-price-into-housing-investment (Tobin's-Q) feedback coefficient, **zeroed in the earlier L2 audit, is now live** at $b_{ph,ih} = 0.0778$ on the price-to-construction-cost margin (§4.10.6), closing the vacancy-pressure → price → construction → stock loop.

**Wage Phillips minimum-wage channel omitted**. AU-PAC's wage Phillips omits the minimum-wage equation `eq_smic` from wp736 §4.5.1 (eq 51), which models the SMIC minimum wage as a function of CPI and median earnings. The AU Fair Work Commission's award-rate decisions are well-summarised by the CPI passthrough term $\gamma_w \cdot \pi^c$ in the standard NK Phillips form, and a separate minimum-wage equation would add no degrees of freedom relative to that channel.

#### 4.13.3 AU adaptations to local market structure

**Foreign block is US, not euro area**. The wp736 foreign bloc is the euro area (relevant for France as a euro-area member with fixed nominal exchange rate). AU-PAC uses the US as the foreign bloc (relevant for AU through the AUD/USD float, US Treasury yield linkages, and US import-share weighting). Concretely, $\hat{y}_{us}$, $\pi_{us}$, and the US-derived term-premium decomposition replace the wp736 euro-area analogues, with the foreign-demand and foreign-inflation blocks estimated as AR processes ($\lambda_{q,us} = 0.806$, $\lambda_{pi,us} = 0.653$).

**Floating AUD with endogenous long-run real rate**. Because AU operates an independent inflation-targeting RBA with a floating AUD, the long-run real rate is determined endogenously by the Taylor rule plus UIP rather than imported from a euro-area-wide steady state. The closed-form long-run real-rate $\bar{r} = \bar{i} - \bar{\pi}$ is recovered from the Taylor rule's neutral-rate calibration.

**Forward-looking UIP**. The UIP equation (§4.10.3) uses the forward NPV $pv_{i,uip} = (i_{au} - \bar{i}) + \beta_{uip} \cdot pv_{i,uip}(+1)$ with $\beta_{uip} = 0.92$, replacing the wp736 contemporaneous-rate-gap specification. Under the AU calibration this delivers an impact AUD appreciation amplification factor of $1 / (1 - \beta_{uip} \cdot \lambda_i) \approx 8.4$ at the model's Taylor-rule persistence $\lambda_i = 0.9576$, so the spot AUD internalises a large multiple of the contemporaneous policy-rate gap, broadly consistent with the empirical UIP literature (Engel 2014; Bishop and Tulip 2017).

**Commodity-price and commodity-currency channels**. AU's mining-driven export base — iron ore, coal, LNG — makes commodity prices a first-order driver of the mining supply block and the AUD. AU-PAC adds (i) an explicit commodity-currency term in the real-exchange-rate equation, `s_gap −= β_{s,tot}·pcom_gap` with $\beta_{s,tot} = 0.0003$ (identified on the *world* US-dollar commodity price, not the AUD index which embeds the exchange rate; re-conditioned 2026-06, §4.10.4), so that a commodity boom appreciates the AUD; and (ii) a thin, rate-insensitive mining supply core (mining-investment ECM with $b_{0,ibm} = 0.127$ on the quasi-rent cash flow and rate-sensitivity $\sigma_{ibm}$ dropped to zero, $t = 0.92$ wrong-signed; distributed time-to-build capacity ratchet with mining capital elasticity $\kappa_{qk,m} = 0.51$). No analogue is needed in wp736 because French exports are dominated by manufacturing and services. The commodity-price shock `eps_pcom` (honest std 6.49, the A\$ ICP residual) is treated as exogenous and tracked as a first-order AU-specific propagation channel: a 10% commodity boom is modestly expansionary (output gap **+0.2308% @Q4**, peaking at **≈+0.273% @Q21**, near-flat early), inflationary on impact (`pi_au` **+0.107%/q**), with the AUD appreciating (`s_gap` **−5.4663% @Q4**, the ratified ≈−5.4% total).

#### 4.13.4 The FR-BDF pricing port: FX-bearing price levels off the gap manifold

The single most consequential architectural adaptation is the way AU-PAC reconciles the FR-BDF *level-cointegration* deflator design with its own *gap* (deviation-from-trend) state space. FR-BDF wp736/wp1044 writes the eight deflators as error-correction equations whose long-run targets are foreign-price and exchange-rate *levels*; a gap model, by construction, carries no levels — every variable is mean-zero and reverts. Naively dropping a level onto a gap-model right-hand side either re-introduces a unit root onto a jumper (breaking determinacy) or, if the FX channel is made transitory, destroys the permanent pass-through that motivates the FR-BDF design in the first place.

**The idiom.** AU-PAC resolves this by carrying the FX-bearing price levels as **backward random-walk accumulators off the gap manifold**, in the idiom of the model's existing price-level accumulator `ln_P_star`,
$$\texttt{ln\_P\_star}_t = \texttt{ln\_P\_star}_{t-1} + (\bar{\pi}_{au} - \pi_{ss,au}),$$
which integrates the trend-inflation gap into a level without entering the cyclical block. Three new accumulators are added in the same spirit, each a single unit root (BK-tolerated, exactly as `ln_P_star` is):
$$\texttt{pcm\_f\_level}_t = \texttt{pcm\_f\_level}_{t-1} + \varepsilon^{pcm,f}_t,$$
$$\texttt{e\_level}_t = \texttt{e\_level}_{t-1} + \varepsilon^{e,perm}_t + (\texttt{s\_gap}_t - \texttt{s\_gap}_{t-1}),$$
$$\texttt{pcm\_aud\_level}_t = \texttt{pcm\_f\_level}_t + \texttt{e\_level}_t, \qquad \texttt{p\_oil\_aud\_level}_t = \texttt{p\_oil\_usd\_level}_t + \texttt{e\_level}_t.$$
These foreign-price-in-AUD levels enter the deflator equations **only** inside a stationary error-correction *difference* — the cointegrating residual $(\texttt{p\_M\_ne\_star\_level}_{t-1} - \texttt{p\_M\_ne\_level}_{t-1})$, etc. — never directly on a jumper, gap, or belief-VAR right-hand side. Because the error-correction term is itself stationary (a difference of two cointegrated levels), the eight deflators inherit the FR-BDF level architecture without adding any explosive root: in the production VAR regime the transition stays purely backward (**max|eig(T)| = 1.0**), and under the forward HYBRID regime the decision rule solves with **max|eig| = 1.086982** and the Blanchard–Kahn count exactly matched ($n_{exp} = n_{fwd} = 3$ jumpers), unchanged from the pre-port model.

**Why permanent pass-through and Q200 monetary neutrality coexist.** The permanent component of the FX channel is driven *only* by the dedicated foreign-price and permanent-exchange-rate shocks `eps_pcm_f` and `eps_e_perm`, which are **orthogonal to the monetary shock `eps_i`**. A monetary tightening moves the real exchange rate `s_gap` transitorily; that transitory move enters `e_level` as the differenced term $(\texttt{s\_gap}_t - \texttt{s\_gap}_{t-1})$, which integrates to *zero* as `s_gap` reverts, leaving **no permanent FX displacement** after a monetary shock. A permanent FX shock, by contrast, moves `e_level` by a random-walk increment that never reverts. Permanence is therefore a property of which shock fires, not of the channel being switched on: the same equation delivers a *permanent* price-level shift under `eps_e_perm` and *full long-run neutrality* under `eps_i`. The 100bp monetary IRF accordingly reverts toward $\approx 0$ at Q200 in every level (the real GDP level is still slowly reverting in-window after a much shallower, earlier trough — production-VAR $\ln Q$ troughs at $-0.2696\%$ @Q8, $s\_gap$ at $-0.3832\%$ @Q2 — and converges over several hundred quarters), while a +1-standard-deviation *permanent* depreciation (`eps_e_perm`, normaliser `e_level @Q200 = 1.00001`) passes through permanently to prices.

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
| LR trade elasticities (§4.8) | β_x = 1.0 (theory unit), β_m = 1.50; SR FX b_x3 = +0.10 | wp1044 | Full-system identification collinear with the mining-boom cycle; SR trade dynamics AU-estimated on SA data, but the wrong-signed SR export-FX coefficient (free OLS −0.3610) imposed at the +0.10 theory value (the 2026-06 export fix) |
| Deflator LR cointegrating weights (§4.9) | β0_pm = 0.44, w_px_va = 0.32, omega_pc = 0.23 | wp1044 §3.6 | ~55-yr foreign-price trend leaves EG-ADF residual tests borderline; *speeds* and *short-run* pass-throughs AU-estimated |
| Energy import cost share (§4.9) | b_sr_pm_e = 0.80, β0_pm_e | wp1044 | No clean AU energy-import split; oil-dominated |

In each case the imported parameter is held fixed during estimation; the equation-by-equation OLS identifies only block-specific parameters. The audit (§6) flags these as "imported, not AU-estimated" for transparency in interpreting cross-country comparisons. Note that several wp736-imported *behavioural* parameters that earlier drafts carried with wrong-signed or insignificant AU estimates ($b_{di,c}$, $\lambda_{toti}$, $\sigma_{ibm}$, and the consumption real-rate Euler $\alpha_{c,r}$) are now **set to zero** rather than imported (§4.13.1) — the model carries the honest AU null rather than the FR-BDF prior where the AU estimate is dead. Conversely, the Tobin's-Q housing feedback $b_{ph,ih}$, zeroed in the earlier audit, has since been re-estimated and is now live at $0.0778$ (§4.10.6).

#### 4.13.6 AU government / fiscal differences

**No tax-rate × tax-base decomposition**. The AU fiscal block treats government revenue as a single endogenous variable `tau_G_gap` rather than wp736's decomposition into separate effective tax rates and tax bases for GST, PAYG, and company tax. ABS publishes aggregate Commonwealth revenue (Cat. 5512) but quarterly tax-rate-by-instrument series with consistent methodology back to 1994 are not available. Consequently AU-PAC cannot simulate tax-policy changes endogenously; users wishing to study tax-policy experiments can shock `tau_G_gap` directly with appropriate magnitudes drawn from ABS revenue data. A formal tax-instrument decomposition is on the research extension list (next_session.md).

**Countercyclical fiscal rule**. The AU fiscal rule `eq_tau_G_gap` responds to the output gap ($+0.05 \cdot \hat{y}_{au}$) rather than to the sectoral asset ratio that wp736 eq 125 uses for France. This change is driven by the institutional reality that Commonwealth-budget cycles in Australia are described as countercyclical with respect to output (Treasury PEFOs / MYEFOs explicitly target a deficit–tax-revenue elasticity), not net-asset-ratio-targeting in the FR-BDF style. The fiscal windfall from a commodity boom is real (the company-income-tax gap loads +0.24, $t = 3.8$, on the commodity gap) but is not recycled to households ($\Delta\ln g$ on the commodity gap is wrong-signed, $t = -1.1$) — reinforcing the weak commodity→household transmission diagnosed in §4.13.1 and §6.

**Stronger Taylor-rule output-gap response**. The Taylor rule coefficient on the output gap is $\rho_{stab,2} = 0.25$ (vs wp736's 0.10). The higher coefficient reflects a structural feature of the AU monetary-policy reaction function as estimated by Cusbert and Kendall (2018) and is well within the empirical range for inflation-targeting central banks; it also ensures rational-expectations determinacy under the floating AUD and forward-NPV UIP specification.

#### 4.13.7 Methodological choices

**Endogenous structural trends, five-way partition**. AU-PAC's structural trends are derived endogenously rather than anchored to external benchmarks (wp736 §4.9 advocates anchoring to e.g. the European Commission's potential-output series). Potential output is partitioned **five** ways — mining (`w_qn_m = 0.1180`), non-mining market ex-agriculture (`w_qn_nm = 0.5830`), non-market public (`w_qn_nmk = 0.1849`), ownership of dwellings (`w_qn_dw = 0.0928`), and agriculture (`w_qn_ag = 0.0213`) — with the non-mining branch carrying a **genuine nonlinear CES** production function ($\sigma_{nm}=0.545$, t=12.9) and the trend efficiency $\bar{E}$ process, the mining branch a capacity ratchet driven by the commodity gap, agriculture a weather-driven satellite carved from the market branch, and the non-market and dwellings branches separate statistical trends (the FR-BDF convention for own-dwellings). The aggregate gap is the F2 gap-as-residual flip $\hat{y}^{au} = \ln Q - \ln Q\!N$, and the five sector-potential accumulators reconcile to the aggregate potential to $\approx 10^{-13}$. The AU choice reflects three considerations: (i) ABS does not publish a long-run potential-output series consistent with the gap-form CES specification; (ii) the AU mining boom and post-boom adjustment imposed large structural shifts that no external benchmark captures; and (iii) the gap formulation makes the endogenous trend a smooth function of the data, ensuring numerical stability.

**Trend-cycle decomposition via HP-filter at data prep**. Gap variables are computed once from observable levels at the data-prep stage via HP-filter trends and fixed-anchor steady states ($\bar{i}_{ss}$, $\bar{\pi}_{ss,au}$, $\bar{\pi}_{ss,us}$). This is the AU-PAC analogue of wp736 §4.9 eqs 127–130 (exponential-smoother trends). It is not data smoothing within the model: the gap variables are inputs to estimation, not Kalman-smoothed unobserved states.

**`ll`→`dd` levels machinery (infrastructure, not yet live)**. To move AU-PAC toward the ECB-BASE hybrid `dd`/`ll` (deviation/levels) form, the model now carries trending I(1) *levels* alongside the stationary gaps — the FX-bearing price-level accumulators of §4.13.4, the native nominal aggregates of §4.11.6, the de-drifted expenditure/government level accumulators (`ln_C`, `ln_IB`, `ln_IH`, `ln_G`, `ln_IG`, `ln_x_level`, `ln_m_level`), and per-component balanced-growth drift parameters ($g_y = 0.75$ %/q and its component splits). These were built across Phases 0–3 as **bit-identical infrastructure**: each block carries its own drift parameter (set to zero in the production gap model) and a de-drift consumer, so that a later phase can flip its own component to a trending target without an atomic, model-wide conversion. Production therefore still runs in pure gap/deviation form (every behavioural variable mean-zero, `max|steady_state| = 0`); the `dd` conversion of the deflator and quantity blocks is scoped but **not yet switched on**.

**Standard (un-normalised) NPV form in `pv_i_uip`**. The UIP NPV is written $pv_{i,uip} = (i_{au} - \bar{i}) + \beta_{uip} \cdot pv_{i,uip}(+1)$ rather than the normalised form $pv_{i,uip} = (1-\beta_{uip})(i_{au} - \bar{i}) + \beta_{uip} \cdot pv_{i,uip}(+1)$. The standard form delivers the $\approx 8.4\times$ impact amplification at $\lambda_i = 0.9576$ (§4.10.3), matching the empirical UIP literature; the normalised form would deliver only a unit-scaled NPV. The two forms differ only by a multiplicative constant absorbed into $\alpha_s$ in eq_s_gap.

**Growth-correction omission in `pv_yh`**. We omit the $/\exp(\Delta \bar{y})$ growth correction to the `pv_yh` recursion that wp736 §4.6.1 (footnote) discusses. At steady state $\Delta \bar{y} \approx 0$ in the AU gap formulation, so the correction vanishes; it would matter only in transient growth-rate experiments. The correction is omitted to preserve the linear gap structure required for Dynare's order-1 IRF protocol.




## 5. Cross-block findings

This section consolidates the cross-block patterns that emerge once the §4 blocks are read against one another and against the FR-BDF French references (wp1044, wp736). Each sub-section summarises a single finding visible only at the cross-block level — the per-block tables in §4 carry the underlying numbers, and every quantitative claim here is sourced to the ground-truth manifest (`paper_GROUND_TRUTH_2026-06-19.md`) or to a committed estimation artifact. The model is now a **five-way GVA split** (mining, non-mining-market ex-agriculture, non-market public, dwellings, and agriculture) rather than the single-sector draft these findings were first written against; the cross-block readings carry over to the disaggregated model with the numbers re-pinned. Three of the findings (§5.1–§5.3) survive from the single-sector draft with corrected framing; three (§5.4 exchange-rate pass-through, §5.5 commodity transmission, §5.7 the wealth-anchored consumption MPC) are the cross-block payoff of the industry split, the FR-BDF pricing port, and the wealth/income→consumption arc.

### 5.1 AU ECM speeds are 4–8× faster than France in four of five PAC blocks

The PAC error-correction coefficient $\beta_0$ governs how fast each variable mean-reverts to its long-run target. The AU iterative-OLS estimates show a striking cross-block pattern: **$\beta_0$ is 4–8× the FR-BDF French value in four of five PAC blocks**, with consumption ($\beta_0$ AU $= 0.231$ vs FR $= 0.29$) as the sole exception.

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

The consumption-block exception ($\beta_0$ AU $= 0.231$ $\approx$ FR $0.29$) is structurally meaningful and now corroborated independently by the pricing port: consumption is the one block where wp1044's permanent-income target and the AU proxy converge on AU data, and it is also the block whose FR-BDF import weight $\omega_{pc}=0.23$ AU data directly validates (§4.9.5). Where the targets are structurally aligned, the speeds are too. The consumption block is also the one that has changed most since the single-sector draft: its long-run target $\hat c$ now carries the full ECB-MC household income+wealth structure (housing and financial wealth plus three income sources), so the $\beta_0$ that governs the ECM speed acts on a much richer cointegrating target than the bare permanent-income proxy of the earlier draft (§4.5, §5.7).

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

This resolves, at the cross-block level, the §0.P3.7 "FX→CPI $\approx 0$" diagnosis that motivated the entire pricing port. The earlier single-equation deflators had **no FX-bearing target levels at all** — they carried a perverse contemporaneous flow $\beta_{pm,ne}\,s^{gap}$ (the $-8.59$ OLS pathology, §4.9.2) and a dead consumption ECM — so the model registered near-zero pass-through everywhere and produced a broken CPI response to monetary policy of $-0.003\%$. The pricing port shows that "FX→CPI $\approx 0$" was always a *downstream-of-the-border* phenomenon: border pass-through is near-complete; what is low is the domestic-content share that insulates the consumer basket. With the consumer channel restored to 0.15, the *permanent* FX shock now passes through to consumer prices (§7.4) — the single largest qualitative improvement the port delivers; the *monetary* CPI response itself stays small ($\pi_{au}\,-0.0111$ %/q at Q9; §7.2) because the AU Phillips is flat and the production-VAR output gap moderate. Crucially, the table is real-neutral: under the same permanent FX shock $\ln Q$, $s^{gap}$ and $\hat y_{au}$ all revert to $\approx 0$ @Q200, so only nominal levels move permanently — and under a transitory monetary shock the FX move itself is transitory, preserving Q200 monetary neutrality (§5.6).

### 5.5 Australian commodity→domestic-demand transmission is weak — a cross-block diagnosis

The second new cross-block finding is the **commodity-transmission diagnosis**: a commodity-price boom is now coherent and the right sign (the single-sector draft had it contracting GDP, a bug traced to the wrong-signed export-vs-FX coefficient $b_{3,x}$, since corrected to $+0.10$; §5.6), but it is genuinely *muted* for Australian domestic demand, and the muting is a property of four blocks read together rather than of any one of them. A 10% commodity-price boom (`check_bk_var_report.txt`, post coupling-rescale and the $b_{3,x}$ fix) is a **slow, modest capacity–export cycle** — the output gap is modest early ($+0.2308\%$ @Q4, with no early contraction) and peaks at ${\approx}+0.27\%$ @Q21 — inflationary on impact ($\pi_{au}\,+0.107\%/q$ @Q1 through the estimated component legs, $\pi_Q$ through the bulk-EPI pass-through), and appreciates the AUD ($s^{gap}\,-5.47\%$ @Q4, ratified ${\approx}-5.4\%$). This is the right sign and shape, of the same order as the $+0.25$–$0.35\%$ representative-agent AU DSGEs report (Gibbs–Hambur–Nodari, RDP 2018-04; Rees–Smith–Hall, RDP 2015-07) but later and capacity-driven rather than demand-driven; the larger profiles of intermediate drafts were ×100 cross-class leak artifacts removed in 2026-06 (`COUPLING_RESCALE_DECISION_2026-06-11.md`, §9.6).

The diagnosis of *why* the boom is muted is the cross-block synthesis. The chain a commodity boom needs to lift domestic demand — appreciation → cheaper imports → lower CPI → higher real income → more consumption, plus a fiscal/income windfall recycled domestically — is broken at three independently-estimated joints, each an honest AU estimate rather than a tuning choice:

1. **The household terms-of-trade income channel is dead.** Re-estimated in matched (growth-equation) form, the ToT-income loading on consumption is $\lambda_{toti}=0$ (matched-form point estimate $-0.005$, t=$-0.50$; `results_tot_fiscal_channels.txt`, manifest §3.5). The economic counterpart is that mining is ${\sim}80\%$ foreign-owned and import-heavy in its capex, so the windfall leaks abroad rather than accruing to domestic residents — every AU estimate of the channel came back at $\approx 0$.
2. **The fiscal windfall is not recycled procyclically.** The corporate-income-tax revenue gap rises with the commodity gap (a genuine fiscal fact: CIT-gap on the commodity gap $\chi_{CIT}=+0.24$, t=3.8, `estimate_tot_fiscal_channels.py`, reported as a "significant fiscal fact" in `results_tot_fiscal_channels.txt`), but government spending does not respond procyclically to the boom (the spending-on-commodity loading is wrong-signed, t=$-1.31$, `results_tot_fiscal_channels.txt`), so the fiscal channel does not deliver a domestic-demand impulse.
3. **Consumer-level FX pass-through is low (the §5.4 link).** Even with border ERPT restored, the boom's AUD appreciation reaches consumer prices only at the 0.15 pass-through, so the disinflation/real-income channel is partially — but only partially — restored. The cross-block point is that §5.4's *consumer* low-pass-through and §5.5's weak income transmission are the same Australian fact viewed from the price and quantity sides.

Two cross-block consistency points complete the picture. The AUD appreciation is carried by an identified commodity-currency channel rather than pure UIP: $s^{gap}_t \mathrel{-}= \beta_{s,tot}\,pcom^{gap}_t$ (identified at OLS $0.0624$, t=3.10, on the *world* US-dollar commodity price rather than the A$ index, which embeds the exchange rate and yields a spurious sign; the in-model loading is conditioned at $\beta_{s,tot}=0.0003$ to hold the ratified $-5.4\%$ total, §4.10.4). The exchange-rate equation also now carries a small calibrated **net-foreign-asset competitiveness stabiliser** $s^{gap}_t \mathrel{-}= \alpha_{s,nfa}\,nfa\_gdp_{t-1}$ ($\alpha_{s,nfa}=0.002$, the ECB-MC `DE_NFAN` nfa→FX→exports→NFA loop; §4.10.4), which together with the $b_{3,x}=+0.10$ export fix makes the commodity boom's external response coherent rather than the wrong-signed, NFA-inflated profile of the earlier draft. And the former CPI **asymmetry** — commodity-price rises passing through to headline CPI via the mining-export-inflated composite $\pi_Q$ while the FX appreciation failed to offset them — has been **closed** (2026-06, §4.9.9): the household CPI legs now read the domestic deflator $\pi^{Q,dom}$ (export prices excluded) at estimated pass-throughs 3–6× cooler than the old calibrations, so the boom's CPI impulse is the moderate $+0.14\%/q$. The honest conclusion — that AU commodity transmission to households is weak because of foreign mining ownership, a dead ToT-income channel, a non-recycled fiscal windfall, and low consumer ERPT — is the one place the model deliberately diverges from both published AU DSGEs, and the divergence is a feature of Australian transmission, not a modelling error.

### 5.6 Implications for IRF analysis

Three cross-block implications carry into the §7 IRFs.

**First, the supply-side disaggregation shapes transmission, and the trending-`dl` production model is a moderate, central-of-suite propagator.** The disaggregation features — the rate-insensitive mining sector ($\sigma_{ibm}=0$, §4.2.3 / §5.3), the acyclical public and dwellings potential, the genuine nonlinear non-mining CES ($\sigma_{nm}=0.545$, t=12.9), and the capital double-count fix — are genuine cross-block results invisible in any single behavioural block. Under the ECB-BASE-rebuild production VAR the non-mining gap is a stationary AR ($\rho_{ynm}=0.30$, replacing the resonant free accumulator that was cured by path-B), and the realized output gap is now a **residual** ($\hat y_{au}=\ln Q-\ln Q^N$, the F2 gap-as-residual flip) rather than an accumulator. After the path-B cure and the wealth/income→consumption arc plus the $b_{3,x}$ export fix (which together **de-muted** real-side transmission and pulled the trough early), the headline 100bp tightening troughs at $\ln Q\,-0.2696\%$ @Q8 (output gap $-0.2718\%$ @Q8; §7.2) — a *moderate-to-conservative* response near Murphy's $-0.30\%$ in the RBA suite, deeper than the over-muted earlier draft ($\ln Q\,-0.346\%$ at the slow ~Q40 trough with a shallow $-0.081\%$ @Q4 gap) on the gap but with the level trough pulled forward and shallower, and well below the pre-cure free-accumulator VAR's $-2.35\%$. The real economy is money-neutral, reverting fully — the cyclical variables by Q200, the real levels over the long horizon (§7.1.2).

**Second, the CPI response is correctly signed and sized through the restored ERPT chain (§5.4).** The same 100bp tightening delivers a small, correctly-signed CPI response ($\pi_{au}\,-0.0111$ %/q at Q9, with the VA-price deflator $\pi_Q\,-0.0840$ ann.\ pp @Q4 — muted by the flat AU Phillips), propagating through the genuine consumption-deflator ECM and the border-price ECMs rather than the retired contemporaneous flow terms (the broken $-0.003\%$ of the dead-ERPT reduced forms). The repaired ERPT chain (§5.4) is most visible under the *permanent* FX shock, where pass-through is permanent and near-complete at the border.

**Third, commodity and FX dynamics route structurally rather than through ad-hoc block coefficients (§5.4, §5.5).** A commodity shock reaches GDP through the mining *supply* side and the trade/deflator ECMs, not through any direct commodity regressor in a demand block; a permanent FX shock passes through permanently to nominal prices while leaving the real economy untouched. This routing is Lucas-critique-clean in counterfactual analysis: under a monetary-regime change the PAC blocks' FOCs still hold, while AU-specific commodity and FX dynamics propagate through the (AU-estimated and AU-shocked) supply, trade, and pricing blocks. The §7 monetary IRF figures and channel magnitudes are regenerated under the current production VAR trending-`dl` model (purely backward, $\max|\mathrm{eig}(T)|=1.0$; §7.2); the non-monetary responses are now production-grade — the full non-monetary gate passes 10 of 10 after the path-B cure (§7.5). Note that under the three expectation regimes (VAR / full-MCE / HYBRID, §2.2; the prior "four regimes, full-MCE catastrophic" framing is retired — full-MCE is bounded) the forward financial jumpers now *amplify* the monetary response rather than dampen it: HYBRID troughs at $\hat y_{au}\,-0.482\%$ and full-MCE at $-0.465\%$, both deeper than the production VAR's $-0.329\%$, reversing the earlier draft's "MCE-PAC dampens below VAR" reading (§7.3).

### 5.7 Household wealth now carries a genuine long-run cointegrating MPC

The newest cross-block finding is structural: the wealth/income→consumption arc (§4.5) gives Australian household wealth a **long-run cointegrating marginal propensity to consume for the first time** in the model's lineage. In the single-sector draft wealth entered consumption (if at all) only as a short-run flow term; the AU first-difference wealth-effect regression was wrong-signed and was rejected, and the consumption target $\hat c$ was a bare permanent-income proxy. The restructured block follows the ECB-MC `DE_HH_OCOR` form and puts wealth and income **into the I(1) cointegrating target itself** rather than the short-run equation:
$$\hat c_t = \rho_{c}\,\hat c_{t-1} + a_{c,y}\,(\ln Q^N_{cyc}-\ln Q^N_g)_{t-1} + a_{c,w}\,\mathit{wealth\_gap}_{t-1} + \beta_{cl}\,\mathit{wt\_H}_{t-1} + \beta_{ct}\,\mathit{tr\_H}_{t-1} + \dots$$
with $a_{c,w}=0.05$, $\rho_{c}=0.581$, giving an effective cointegrating wealth loading $a_{c,w}/(1-\rho_{c})=0.12$. The composite $\mathit{wealth\_gap}$ blends housing ($\kappa_{ph}=1.00$) and financial wealth ($\kappa_{fw}=0.50$) into the ECB `TWR=FWN+HWN` total (NFA leg off, $\kappa_{nfa}=0$), and three ECB income sources enter the target/short-run legs — labour ($\beta_{cl}=0.03$; $b_{HtM}=0.32$ hand-to-mouth), transfer ($\beta_{ct}=0.02$; $b_{HtM,tr}=0.05$) and property ($b_{HtM,pr}=0.05$; the cointegrating property leg $\beta_{cp}=0.0$ was dropped, wrong-signed on AU). The short-run wealth term $\alpha_{c,w}$ is **retired** (set to 0): with wealth in the cointegrating target the old short-run loading would double-count.

The cross-block payoff is twofold. *First*, the block now closes a stock–flow-consistent (SFC) saving→wealth loop: the household saving-rate gap $\mathit{s\_H\_gap}$ (ECB `GSN=DIN-CON`; income gaps minus a consumption share, weights $0.71/0.12/0.10$ on labour/transfer/property and $c_{share}=0.88$) feeds a financial-wealth stock $\mathit{fwstock\_gap}$ (ECB `DE_HH_FWN`: $\rho_{fw}=0.802$, t=13.7; rate-sensitive revaluation $\alpha_{fw,i}=-0.675$, t=$-2.56$; saving inflow $\omega_{sav}=0.10$), which feeds back into the wealth composite and hence the target. Income→saving→wealth→consumption now closes in gap space rather than leaking out of an open consumption equation. *Second*, the channel is the right sign and magnitude: a house-price boom lifts $\mathit{wealth\_gap}$ by $+0.67\%$, raising $\ln C$ by $+0.18\%$ @Q8 and the output gap by $+0.059\%$ (all reverting); a financial-wealth boom raises $\ln C$ by $+0.032\%$; and a labour-income boom routes through saving to lift financial wealth by $+0.076\%$ — the SFC tie made visible. This wealth-anchored consumption MPC is the substantive reason the monetary trough deepened from the over-muted earlier draft ($-0.081\%$ gap) to $-0.2718\%$ (§5.6): tightening now bites household balance sheets and income, not just the permanent-income proxy.

---




## 6. Estimation

This section documents the production calibration of AU-PAC as it stands on the current `main` tree — a five-way industry split (mining / non-mining-market / non-market-public / dwellings / agriculture, with agriculture carved from the non-mining-market aggregate) with the FR-BDF two-step pricing block ported in full and the full ECB-MC household income+wealth→consumption arc layered on top (§6.3). Every block is estimated on Australian data by equation-by-equation OLS following the wp1044 methodology (the standard FR-BDF approach), with the *use-OLS-unless-Dynare-fails* convention: AU point estimates are written back verbatim even where a channel is insignificant or wrong-signed, and a coefficient is reverted to its wp1044 reference only when its magnitude violates Blanchard–Kahn or when the channel requires an estimator (GMM on a forward recursion) that single-equation OLS cannot provide. All committed estimates live under `data/pac_blocks/results_*.txt`; the live model is `dynare/au_pac.mod`, which compiles (at its default REGIME=0, the VAR trending-`dl` production configuration) with **373 endogenous variables (418 with auxiliaries), 80 exogenous shocks, and 553 parameters** (purely backward, bounded transition `max|eig(T)| = 1.0`, `max|steady_state| = 0`). Expectations are now selected at compile time by exactly **three** regime switches (`-DREGIME=0/1/2`: VAR-backward production / bounded full-MCE / financial-markets-forward HYBRID); the earlier "four-regime" taxonomy and the "full-MCE catastrophic" finding are retired.

The narrative below reports the *current* estimates. The long audit trail by which the calibration reached this state — the retired full-system Bayesian MCMC pipeline, the Phase L2 OLS audit, the architectural E-SAT-shadow fixes, and the trade-block oscillation diagnosis that turned out to be an ABS *Trend*-vs-*Seasonally-Adjusted* data error — is consolidated in **Appendix E1: Methodology evolution**, to which forward references are given where relevant.

### 6.1 Data

The estimation observables cover quarterly Australian and US macro series; the core PAC and Phillips blocks are estimated on the canonical estimation sample (`dynare/estimation_data.mat`, 1993Q3 onward, N = 122 after lags) while the FR-BDF pricing ECMs and several structural blocks are estimated on much longer level samples (back to 1970Q2 for the import-price and VA-price cointegrations; see §6.5). All series feeding the model are **Seasonally Adjusted** after the §6.6/Appendix E1 data audit; the single remaining benign exceptions (AWE, the low-frequency 5204 supply series, FRED CPI feeding a legacy proxy) are documented in Appendix E1.

The household income+wealth→consumption arc (§6.3) draws on two further ABS sources. The **ABS 5206 Household Income Account** supplies the three disposable-income components mapped to the ECB-MC `DE_HH_DINP` decomposition — labour compensation, social-assistance transfers, and property income (dividends + imputed rent + net interest received, A2302916W) — plus the household saving ratio (ABS 5206) used to pin the saving-rate accounting tie (`s_H_gap`). The **ABS 5232 Australian National Accounts: Finance and Wealth** supplies the household financial-wealth stock (equities, superannuation; A83722657A), mapped to the ECB-MC total-wealth `TWR = FWN + HWN` together with the dwelling-price gap. These series feed the new property-income, financial-wealth, and saving-rate gap processes estimated in §6.3.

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

The headline finding from the OLS methodology (relative to the retired Bayesian pipeline, Appendix E1 §E1.1) is that the **household direct interest-rate channels are near zero under single-equation OLS**: the consumption SR rate coefficients (`b2_c`, `b3_c`) and the orphan calibration `b_di_c` are not identified by AU data. The earlier draft routed structural rate sensitivity through the forward-NPV real-lending-rate term `pv_r_lh_gap` (the live OLS gave α₁ = −126.7, t = −3.57); in the current calibration that real-rate Euler term has been **demoted to zero** (`alpha_c_r = 0`, the D1 fix — it was the forward-summed amplifier that drove the full-MCE blow-up under the old expectations taxonomy). Monetary transmission to households now reaches consumption through (i) the *cash-flow* channels of the re-anchored variable-rate mortgage and the endogenous DSR (§6.8), and (ii) the new income+wealth gaps in the OCOR cointegrating target and the hand-to-mouth legs estimated in §6.3, whose rate sensitivity is carried by the financial-wealth gap `fwstock_gap` (`alpha_fw_i = −0.675`, t = −2.56).

### 6.3 Core PAC blocks (factor demand and households)

The four PAC blocks that survive the industry split as estimated structural equations are reported below, with their AU iterative-OLS estimates and the wp1044 reference centre for comparison. Coefficients are written back verbatim; where the block as a whole rejects the PAC structure on AU data it falls back to the wp1044 Option-1 hybrid calibration (the business-investment case, §6.3.5 and Appendix G).

#### Table 6.3: PAC structural estimates (AU iterative OLS)

| Block (eq.) | Coefficients (estimate, t) | χ / ω / R² / N | wp1044 ref | Source |
|---|---|---|---|---|
| **VA price** (Eq 16) | b₀ = 0.2581 (4.55), b₁ = 0.3039 (3.30), b₂ = −0.076 (−0.71) | χ = 0.174, ω = 0.62, R² = 0.41, N = 108 | b₀ = 0.05, b₁ = 0.20 | `results_va_price.txt` |
| **Consumption** (Eq 35) | b₀ = 0.2307 (2.98), b₁ = 0.0100 (clamp), b₂ = −0.71 (disp.), b₃ = 0.0265; α₁ (PV r_LH, *demoted* α_c_r = 0) | χ = 0.010, R² = 0.82, N = 103 | b₀ = 0.29, b₁ = 0.17 | `results_consumption.txt` |
| **Employment** (Eq 30) | b₀ = 0.4798 (12.84), b₁ = 0.2506 (4.41), b₂ = −0.005, b₃ = 0.020, b₄ = −0.023 | χ = 0.368, ω = 0.34, R² = 0.86, N = 124 | b₀ = 0.07, b₁ = 0.44 | `results_employment.txt` |
| **Housing inv** (Eq 37) | b₀ = 0.5996 (6.95), b₁ = 0.3539 (2.69), b₂ = −0.072 (−0.29), b₃ (price-spread) = −2.75 (−0.60) | χ = 0.329, R² = 0.50, N = 70 | b₀ = 0.12, b₁ = 0.18 | `results_housing_inv.txt` |
| **Business inv (agg.)** (Eq 46) | b₀ = 0.862 (2.03), b₁ = 1.029 (2.04), b₂ = 0.922 (1.83), b₃ = 0.883 (0.63) | χ = 0.592, R² = 0.09, N = 120 | **REJECTS PAC** → wp1044 | `results_business_inv.txt` |
| **Business inv (non-mining)** | b₀ = 1.640 (4.68), b₁ = 0.860 (2.33), b₂ = 0.580 (1.71), b₃ = −0.826 (−0.57) | χ = 0.592, R² = 0.18, N = 121 | **also REJECTS** → wp1044 | `results_business_inv_nm.txt` |

Three points stand out. **First**, the VA-price block reproduces a moderate error-correction speed (b₀ = 0.26) with the wp1044 growth-neutrality weight ω = 0.62 imposed; its derived chain coefficient is χ = 0.174 and the residual standard deviation (`eps_pQ` writeback) is 0.6975. **Second**, the consumption block's contemporaneous and impact rate terms are economically zero under OLS, and the forward-NPV real-lending-rate term `pv_r_lh_gap` (which the earlier draft estimated at α₁ = −126.7, t = −3.57) has been **demoted to zero** (`alpha_c_r = 0`): it was the forward-summed real-rate amplifier that destabilised the full-MCE expectations regime. The error-correction speed b₀ = 0.2307 is retained, but the consumption block has been substantially restructured around the ECB-MC household income+wealth arc — a wealth-anchored cointegrating (OCOR) target and three hand-to-mouth income legs — documented in §6.3.6, which is now the principal route by which 100bp of policy tightening reaches AU households despite their high (~70%) variable-rate mortgage exposure (alongside the mortgage cash-flow and DSR channels of §6.8). **Third**, the business-investment PAC structure is *robustly rejected on AU data*: even with a full demand-factor regressor and a WACC user-cost term, R² ≈ 0.09, the accelerator b₃ is insignificant, and there is no valid χ root. The rejection survives re-estimation on the ex-mining (non-mining-market) GFCF series (R² = 0.18, same verdict), confirming it is not a mining-contamination or missing-data artefact. The block therefore carries the wp1044 Option-1 hybrid calibration; the full investigation is in Appendix G.

#### 6.3.6 Household income+wealth arc (ECB-MC port)

The most consequential new content in the consumption block is the port of the ECB-MC household income+wealth structure into gap space (the modelling derivation is in §4.5 of the paper; here we report only the estimated legs and their data sources). Three changes matter for estimation. First, **wealth now enters the I(1) cointegrating consumption target** `c_hat` (the ECB `DE_HH_OCOR` "other-consumption" form) rather than the short-run equation: `c_hat` loads a composite wealth gap and the labour and transfer permanent-income gaps with calibrated cointegrating coefficients `a_c_w = 0.05`, `beta_cl = 0.03`, `beta_ct = 0.02` (the property leg `beta_cp = 0.0` is dropped — wrong-signed and insignificant on AU, gross −0.008, t = −0.4). Wealth therefore has, for the first time, a genuine long-run cointegrating marginal propensity to consume. Second, the **short-run wealth term is retired** (`alpha_c_w = 0`): wealth lives in the target only, as in ECB-MC, so as not to double-count. Third, three **hand-to-mouth income legs** enter the short-run equation — labour `b_HtM = 0.32`, transfer `b_HtM_tr = 0.05`, property `b_HtM_pr = 0.05` (the last two small/calibrated, since their direct single-equation MPCs are insignificant: property −0.004, t = −0.26).

The wealth and income *gap processes* feeding these legs carry the newly estimated parameters reported in Table 6.3b. The property-income gap and the financial-wealth gap are AU-estimated on the ABS 5206 and ABS 5232 series; the labour, transfer, and saving-rate gaps and the wealth composite are calibrated to ECB-MC-consistent priors (their direct OLS legs being either insignificant or cycle-confounded).

#### Table 6.3b: Household income+wealth gap processes (AU OLS / calibrated)

| Process (= ECB-MC object) | Coefficient | Value | t-stat | Source / status |
|---|---|---|---|---|
| **Property income** `prop_H_real_gap` (DE_HH_DINP) | ρ_prop (persistence) | 0.644 | 7.2 | EST, ABS 5206 A2302916W |
| | α_prop,ph (← house-price gap) | 0.256 | **3.0** | EST, SIG (rent/dividend valuation) |
| | α_prop,y (← output gap) | 0.377 | 1.1 | EST (procyclical) |
| | α_prop,i (← rate gap) | 0.50 | (1.68, t=2.3 confounded) | calibrated conservative |
| **Financial wealth** `fwstock_gap` (DE_HH_FWN, TWR=FWN+HWN) | ρ_fw (persistence) | 0.802 | 13.7 | EST, ABS 5232 A83722657A |
| | α_fw,i (← rate gap) | −0.675 | **−2.56** | EST, SIG (equity/bond valuations fall with rates) |
| | α_fw,y (← output gap) | 0.10 | (−0.08 insig) | calibrated small + |
| | ω_sav (saving inflow, SFC tie) | 0.10 | — | calibrated (revaluation ≫ flows) |
| **Labour income** `wt_H_real_gap` (DE_WAN) | ρ_wtH / α_wtH,y | 0.50 / 0.50 | — | calibrated |
| **Saving-rate gap** `s_H_gap` (GSN = DIN − CON) | w_sav,L / w_sav,T / w_sav,P | 0.71 / 0.12 / 0.10 | — | ABS 5206 income shares |
| | c_share_sav (= 1 − saving ratio) | 0.88 | — | ABS 5206 saving ratio ≈ 0.12 |
| **Wealth composite** `wealth_gap` (TWR) | ρ_w / κ_ph / κ_fw / κ_nfa | 0.90 / 1.00 / 0.50 / 0.0 | — | calibrated (NFA leg off) |

Two of these legs are sharply identified and economically load-bearing. The **property-income gap** error-corrects with persistence ρ_prop = 0.644 (t = 7.2) and loads the dwelling-price gap with a significant α_prop,ph = 0.256 (t = 3.0) — capturing the rent-and-dividend valuation channel by which a housing boom raises household property income. The **financial-wealth gap** is highly persistent (ρ_fw = 0.802, t = 13.7, reflecting sticky equity/superannuation holdings) and falls with the policy rate (α_fw,i = −0.675, t = −2.56) — the equity/bond-revaluation channel that, via the wealth composite and the OCOR target, restores a financial-wealth transmission channel of monetary policy that the prior consumption block lacked. The saving-rate gap `s_H_gap` (= ECB `GSN = DIN − CON`, income gaps minus consumption with ABS 5206 income shares 0.71/0.12/0.10 and c_share_sav = 0.88) feeds back into the financial-wealth stock through the saving inflow ω_sav = 0.10, closing the income→saving→wealth accounting tie (Layer D-lite) in gap space. The whole arc is shipped as a documented belief seam: the realized laws load the wealth and income gaps, but the consumption belief companion (`var_c`) does not, so no h-vector regeneration is triggered. The external/NFA leg of the wealth composite stays off permanently (κ_nfa = 0): an NFA→consumption channel is reversion-unsafe (NFA permanently shifts under shocks) and AU-data-rejected (the direct financial-wealth MPC `alpha_c_fw` is wrong-signed, t = −0.2).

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
| b₂,x (export ← world demand, contemp.) | 0.0220 | (insig) | — | wp1044 0.25 |
| b₃,x (SR export ← FX) | **+0.10** (imposed; AU OLS −0.3610 wrong-signed/insig) | (insig) | — | wp1044 theory value |
| b₀,m_ne (non-energy import ECM speed) | 0.3090 | −4.56 | — | `results_imports.txt` |
| b₁,m_ne (import Δ-persistence) | 0.1845 | 1.87 | 0.43 | |

The low growth-persistence ($b_{1,x} = 0.09$, $b_{1,m\_ne} = 0.18$) places the trade-ECM roots well inside the unit circle, so the model's monetary IRFs are clean hump shapes with no oscillation. This resolves a long methodological detour in which earlier drafts read the ABS *Trend* (Henderson-smoothed) volume columns by hardcoded index, mechanically inducing $b_1 \approx 0.74$–0.87 and an 11-quarter IRF oscillation that was successively mis-diagnosed as a PAC-block artefact and a genuine high-persistence fact before being traced to the data-selection error. The full history — including the analytic $\sqrt{b_1}$ derivation and the eigenvalue tests that proved the mode invariant to every PAC lever — is in Appendix E1 §E1.6. The well-identified SA error-correction speeds ($b_{0,x} = 0.36$, $b_{0,m\_ne} = 0.31$) are stronger than the old Trend-data estimates and contribute to the headline monetary trough.

The long-run trade elasticities (β_x, γ_x, β_m, γ_m) are not separately identified on AU data — the relevant OLS estimates were insignificant or excessively large and were reverted to the wp1044 reference (Appendix E1 §E1.2).

The **short-run export-vs-FX response b₃,x has been corrected** from the AU SA-OLS point estimate (−0.3610) to the wp1044 theory value (+0.10). The negative AU estimate was wrong-signed and insignificant, and it caused two sign pathologies in general equilibrium — an AUD depreciation *lowered* exports, and a commodity boom *contracted* GDP — while inflating the model's net-foreign-asset response to a monetary shock by a factor of 4–5. Imposing the correctly-signed value (consistent with the sibling export parameters γ_x and b₂,x, all wp1044-anchored) removes both sign reversals and **de-mutes monetary transmission**: the production (VAR) monetary output trough deepens from −0.2568% to −0.2718%, and the HYBRID trough from ≈ −0.30% to −0.43% (§7). A second, smaller external fix adds an FX competitiveness stabiliser to the exchange-rate gap (`s_gap −= α_s,nfa·nfa_gdp(−1)`, α_s,nfa = 0.002, calibrated — the ECB-MC `DE_NFAN` NFA→FX→exports→NFA loop), while the direct NFA→consumption leg stays retired (κ_nfa = 0, AU-data-rejected and reversion-unsafe).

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

The capital elasticity $\kappa_{qk,m} = 0.51$ implements decreasing returns the PEER-A way (CES capital share with capital-augmenting TFP), reduced from the prior 1.0 (the direct levels estimate is k_K = 0.514, t = 18.6). The mining deflator pass-through is estimated on the ABS 6457 bulk export price index ($\alpha_{pQm}=1.22$, t=20.9; the lagged ½–½ contract prior not supported). The five-way potential-output partition (mining `w_qn_m` = 0.118, non-mining-market ex-agriculture `w_qn_nm` = 0.583, non-market public `w_qn_nmk` = 0.185, dwellings `w_qn_dw` = 0.093, agriculture `w_qn_ag` = 0.021) reconciles to the aggregate identity `ln_QN_recon ≡ ln_QN` to ~1e-13; agriculture (employment carve `share_n_ag` = 0.026) is carved from the former non-mining-market aggregate, and the non-mining-market potential is a genuine nonlinear CES in which σ_nm = 0.545 bites in the aggregator.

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

> **Scope note.** Every IRF, peak, and pass-through quoted in this section is regenerated from the **live production model** in `dynare/au_pac.mod` (compiled at its production REGIME=0, the VAR trending-`dl` configuration) on Dynare 7.0-arm64 / MATLAB R2026a. The production model is purely backward (no forward jumpers), so its impulse responses are computed from the linearised backward transition $T=-J_0^{-1}J_{-1}$ rather than a Blanchard–Kahn decision rule; stability is the bounded-transition condition $\max|\mathrm{eig}(T)|=1.0$ (unit roots for the I(1) levels, no explosive mode) plus an IRF-magnitude bound, with $\max|\text{steady state}|=0$ (pure gap/deviation model) and $\lambda_{\text{hyst}}=0$ (`check_bk_var_report.txt`). The 100bp monetary IRFs are regenerated by `gen_var_irfs.m` and the three-regime comparison (§7.3) by `extract_regime_irfs.m`, which writes `regime_irf_{VAR,MCE,HYBRID}.csv`; the offline great ratios (§7.1) by `levels_ss.m`; the permanent-FX pass-through (§7.4) is carried over from the FR-BDF-port artifact `permanent_fx_irf_report.txt`. PAC block parameters are estimated by iterative OLS on block-specific structural equations (the wp1044 methodology, §4); shock standard deviations are calibrated from OLS residuals. Where a number traces to a redraft sibling section the manifest reference is given inline (`paper_GROUND_TRUTH_2026-06-19.md`).

### 7.1 Steady state, great ratios, and the balanced-growth path

The production model is a deviation/gap system: in-model level laws are driftless and the steady state of every gap and growth-rate variable is zero ($\max|\text{steady state}|=0$ to machine precision). The non-zero **nominal anchors** that the deviation variables are read against (Table 7.1) are unchanged from the prior drafts. What the ECB-BASE rebuild adds is a genuine **balanced-growth levels steady state**: because the production model runs in deviation form (the trending levels are carried alongside as bit-identical reporting companions, and the native trending-target solve is upstream-blocked — see §7.6), the levels SS is computed *offline* (`levels_ss.m`) as a set of great ratios and base-anchored level paths in closed form from the live calibration, with the balanced-growth identities hard-asserted. Both objects are reported below.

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

The offline levels-SS computation (`levels_ss.m`, written to `levels_ss_report.txt`) hard-asserts the balanced-growth identities — the national-accounts share-sum, the five-way GVA partition, the Harrod-neutral drift split, the capital-accumulation closure, and the employment carve-out — all of which pass, and reports the great ratios below. This is the ECB-BASE-recognisable levels artifact; it is a *peer* of the deviation model (never compiled into it), so it has zero impact on the model's stability.

#### Table 7.1.1: Balanced-growth great ratios

| Group | Ratio / quantity | Value | Identity (hard-asserted) |
|---|---|---|---|
| **Expenditure shares of GVA** | $C/Y$, $I^B/Y$, $I^H/Y$, $G/Y$, $X/Y$, $M/Y$ | 0.550, 0.130, 0.060, 0.240, 0.250, 0.230 | $C+I^B+I^H+G+X-M=1$ (OK) |
| **Sector VA weights** | mining, nm-market (ex-ag), non-market, dwellings, agriculture | 0.118, 0.583, 0.185, 0.093, 0.021 | $\sum=1$ (OK) |
| **Balanced-growth drift (%/q)** | $g_{tfp}$, $g_{prod}=g_{tfp}/(1-\alpha_k)$, $g_{pop}$, $g_y=g_{prod}+g_{pop}$ | 0.220, 0.400, 0.350, 0.750 | Harrod-neutral (OK) |
| | nominal-aggregate trend $g_y+\pi$; real SS short rate $i_{ss}-\pi$ | 1.375, 0.424 | reals at $g_y$, nominals at $g_y+\pi$ |
| **Cost of capital (%/q)** | WACC, $UC^K=$WACC$+\delta_k$, $\delta_k$, $\alpha_k$ (labour share) | 1.834, 1.848, 0.013, 0.45 (0.55) | mirrors the compiled SS |
| **Capital great ratios** | $I/K=g_y/100+\delta_k$ | 0.0209 /q (2.09 %/q) | $K$ grows at $g_y$ |
| | $K/Y$ [accumulation $(I^B{+}I^H)/(I/K)$] | 9.09 q (2.27 yr) | |
| | $K/Y$ [Jorgenson $\alpha_k/$real-uc] | 17.65 q (4.41 yr) | |
| **Employment shares** | nm-market (eff.), non-market, mining | 0.73, 0.25, 0.02 | carve-out $\sum=1$ (OK); level grows at $g_{pop}$ |

The five-way GVA potential partition (mining 0.118, non-mining market ex-agriculture 0.583, non-market public 0.185, dwellings 0.093, agriculture 0.021 — the last carved from the non-mining market block) re-aggregates to the single-sector potential exactly — the reconciliation residual $\max_t|\ln QN^{\text{recon}}-\ln QN| \approx 4.6\times 10^{-14}$ over the commodity IRF (§4.2, `verify_p37_report.txt`) — so the steady state is unchanged by the disaggregation. The non-mining-market potential is a genuine nonlinear CES aggregator ($\sigma_{nm}=0.545$, t$=12.9$), not a Cobb–Douglas reduction, so the substitution elasticity bites in the supply block. The **one tension the computation surfaces** (rather than silences) is the capital–output closure: the accumulation $K/Y$ of 9.09 quarters and the Jorgenson $K/Y$ of 17.65 quarters disagree by $94\%$, because $\alpha_k=0.45$ is a *gross* value-added capital share while the accumulation closure implies a *net* capital share of $0.232$ at the live real user cost. The two closures agree under a net share $\approx 0.23$; the gap is a genuine gross-versus-net asymmetry, flagged as a calibration item in §7.6 rather than patched.

#### 7.1.2 Long-run convergence to the balanced-growth path

To verify the model is well-behaved under no shocks — gap variables converging to zero, level variables following their deterministic trends — we propagate the linearised backward transition forward from off-steady-state initial conditions with all shocks zero. Because the model is first-order, an off-SS initial state is equivalent to a sum of impulses, so the convergence paths are read directly from the long-horizon IRFs. The trending-`dl` VAR converges: under the 100bp monetary shock the *output gap* reverts within the conventional window ($\hat{y}^{au}$ troughs at $-0.329\%$ @Q8 and is back through zero by ${\sim}$Q26, reaching $+0.059\%$ at Q81 before settling), while the *real level* completes its reversion only over a few hundred quarters ($\ln Q$ troughs at $-0.324\%$ @Q7 and is still reverting at $-0.222\%$ at Q81 $\to \approx 0$ over several hundred further quarters; potential output $\ln QN$ reverts identically — the corrected $(\delta+g)$ PIM loading speeds the capital reversion relative to earlier drafts). Crucially there is **no permanent level shift** — money neutrality holds in levels, just over a long horizon — so the model converges to the balanced-growth path with no cyclical instability or divergence (`gen_var_irfs.m`, `regime_irf_VAR.csv`).

### 7.2 Monetary policy transmission (the headline)

Following the wp736 Section 6.2 protocol, we assess a 100 basis point annualised monetary-policy tightening ($=0.25$ quarterly percentage points) in the production VAR trending-`dl` regime (§2.2). The model is purely backward, so the response is propagated from the linearised transition $T=-J_0^{-1}J_{-1}$; at first order it scales linearly, here by $0.25/\sigma_{\varepsilon^i}\approx 2.26$ (`gen_var_irfs.m`, `regime_irf_VAR.csv`). The headline is a **moderate** contraction at the conservative-to-central part of the Australian model suite (§7.2.3): the trending-`dl` VAR troughs at $\ln Q\,-0.324\%$ and output gap $-0.329\%$ at Q7–Q8 — well inside the band bracketed by the retired stationary-gap hybrid's $-0.12\%$ and the resonant pre-cure free-accumulator VAR's $-2.35\%$ that the path-B cure removed (§2.1). (Numbers throughout §7 are regenerated from the post-upgrade model — 2026-06-22 (ABS-data re-estimations of the housing and consumption blocks; the inventory stock-EC, import Trend-fix and saving-share fixes) on top of 2026-06-19: the wealth/income$\to$consumption arc (the OCOR wealth-anchored target plus the three income sources and the SFC saving$\to$wealth loop, §4.5), the corrected export-vs-FX response $b^x_3=+0.10$ (§5.4), the FR-BDF-anchored consumption rate channel, the corrected PIM capital pass-through, the regressor-consistent mining ECM, the class-consistent shock scales, the five-way industry split, and the dimensional-honesty seam fixes of §9.6.) Relative to the prior draft's shallow, slow $-0.35\%$@Q40 / $-0.081\%$@Q4 profile, two changes **de-muted and pulled forward** the real-side response: the new wealth/income consumption arc gives the household block a genuine cyclical channel, and the export-vs-FX fix removed a wrong-signed leg that had been partly cancelling the contraction; together they deepened the gap trough to $-0.329\%$ and moved it from Q4/Q40 to Q8. The non-mining gap remains a stationary AR($\rho_{ynm}=0.30$) gap rather than a free accumulator, so it integrates the *persistent* live policy rate that the backward PAC beliefs read each quarter without the runaway amplification of the pre-cure VAR. The walkthrough below describes how this propagates, channel by channel, with the forward-NPV amplification of the prior hybrid now absent.

#### 7.2.1 Impulse responses

![Monetary policy IRFs](paper_artifacts/irf_eps_i_v3.png)

*Figure 7.1: AU-PAC responses to a 100bp annualised monetary-policy tightening (scale $=0.25/\sigma_{\varepsilon^i}\approx 2.26$), all key variables, regenerated from the production VAR trending-`dl` model ($\max|\mathrm{eig}(T)|=1.0$, purely backward; `gen_var_irf_charts.m`).*

#### Table 7.2: Peak IRF — 100bp annualized monetary tightening (production VAR trending-`dl` model)

GDP and level/growth-rate variables in % deviation from baseline (FR-BDF convention); inflation and yield variables in quarterly percentage points (%/q). Activity peaks are read within the first 40 quarters; the final column reports the end-of-window (Q81) level. Under the trending-`dl` model the *output gap* reverts within the window while the *real level* completes reversion only over several hundred quarters (§7.1.2) — so a non-zero Q81 level entry indicates slow reversion, not a permanent shift. Headline activity/price values from `gen_var_irfs.m` / `regime_irf_VAR.csv`; the rate-sensitive accumulator rows are carried from the prior `extract_var_table72.m` artifact and flagged for re-pin (§ todos).

| Variable | Peak (Q1–Q40) | Quarter | Q81 level |
|----------|---------------|---------|------------|
| **Real GDP ($\ln Q$)** | **−0.324%** (trough) | Q7 | −0.222 (to 0 over several hundred q) |
| Output gap ($\hat{y}^{au}$) | **−0.329%** (trough) | Q8 | +0.059 |
| Policy rate ($i^{au}$) | +0.2500 %/q | Q1 | — |
| CPI inflation ($\pi^{au}$) | **−0.0244 %/q** | Q4 | +0.000 |
| VA-price inflation ($\pi^Q$) | −0.1279 (ann pp) | Q4 | — |
| Wage inflation ($\pi^w$) | −0.0728 %/q | Q4 | — |
| Consumption growth ($\Delta\ln C$) | −0.160% | Q2 | — |
| Business-inv. growth ($\Delta\ln I^B$) | −0.298% | Q5 | — |
| Housing-inv. growth ($\Delta\ln I^H$) | −0.305% | Q4 | — |
| Employment growth ($\Delta\ln N$) | −0.073% | Q2 | — |
| Exchange rate ($s^{gap}$) | **−0.550%** | Q5 | +0.000 |
| 10Y yield | **−0.0181 %/q** | Q16 | +0.000 |
| *Rate-sensitive level accumulators (re-pinned 2026-06-22)* | | | |
| Employment level ($\ln N$) | −0.496% | Q6 | −0.324 |
| Business-inv. level ($\ln I^B$) | −3.697% | Q10 | −0.899 |
| Housing-inv. level ($\ln I^H$) | −1.184% | Q8 | −0.430 |

*Note* — the business-investment level accumulator swings more widely than the aggregate because it integrates its growth response over the persistent shock toward a trending capital target; it reverts with the rest of the system. Housing investment moves early (growth trough @Q3, level @Q5) but at an honest scale: the $-29\%$/$-7.4\%$ housing peaks of earlier drafts rode the two housing cross-class seams closed by the 2026-06 dimensional-honesty pass (§9.6) and are superseded. The level-accumulator rows pre-date the 2026-06-19 wealth/income and export-fix regen and are carried forward pending a fresh re-pin; the aggregate GDP response is the de-muted $-0.27\%$.

**Headline result.** A 100bp monetary tightening produces a real-GDP ($\ln Q$) trough of **−0.324% @Q7** and an output-gap trough of **−0.329% @Q8**, with the AUD appreciating $s^{gap}\,-0.550\%$ @Q5, a near-flat CPI ($\pi^{au}$) response of **−0.0244 %/q @Q4** (the AU flat Phillips, §3.3), and a small 10-year-yield move of $-0.018$ %/q. This is the de-muted profile: relative to the prior draft's $-0.35\%$@Q40 / $-0.081\%$@Q4, the gap trough is now roughly $3\times$ deeper and four quarters earlier, and the $\ln Q$ level and the gap now trough *together* at Q7–Q8 rather than the level lagging the gap by tens of quarters. Two structural changes drive the de-muting. First, the **wealth/income$\to$consumption arc** (§4.5) gives the household block a genuine cyclical channel: a tightening lowers the property-income gap and the financial-wealth stock (via $\alpha_{fw,i}=-0.675$) and tightens the saving constraint, so consumption contracts more and feeds back through the OCOR wealth-anchored target rather than only through the small FR-BDF real-rate semi-elasticity. Second, the **export-vs-FX fix** ($b^x_3:\,-0.361\to+0.10$, §5.4) removed a wrong-signed short-run leg under which a monetary-induced appreciation had *raised* exports and partly cancelled the contraction; with the sign corrected the appreciation now subtracts from net exports as it should. The corrected investment$\to$capital pass-through (the exact log-linear PIM weights $(\delta+g)$) preserves the slow capacity/level channel, which is why the $\ln Q$ level reverts only over several hundred quarters even though the gap closes inside the window. The long run is money-neutral: the output gap reverts within the window and the real level over several hundred quarters with no permanent shift (§7.1.2). This is the project's falsifiable headline and it is a **moderate** transmission — between the retired stationary-gap hybrid's $-0.12\%$ and the resonant pre-cure free-accumulator VAR's $-2.35\%$ that the path-B cure removed — now sitting in the central-to-lower part of the RBA model suite, between Murphy and MARTIN on depth (§7.2.3). The CPI channel remains correctly signed through the FR-BDF pricing port (§4.9) — the response propagates through the genuine consumption-deflator and border-price ECMs rather than the retired contemporaneous flow terms (the $-8.59$ OLS pathology of §4.9.2) — but it is *weak*: the AU CPI Phillips identifies only persistence, so monetary disinflation here is modest (§3.3).

#### 7.2.2 Channel-by-channel walkthrough

The transmission *path* is the same set of channels as before (Table 2.2), but two things change under the production VAR: the forward-NPV amplification of the exchange-rate channel is gone, and the response now runs through both the rate-sensitive domestic-demand blocks and the newly cyclical household wealth/income channel, whose backward beliefs read the persistent policy-rate gap through the stationary AR($\rho_{ynm}=0.30$) output gap.

**(i) Term structure and WACC.** The 10Y yield barely moves — **−0.0181 %/q at its Q16 trough**, against the $+25$bp ($+0.25$ %/q) cash-rate impulse — because the term-structure present value $pv_i$ is now a frozen VAR expansion rather than a forward jumper, so the yield internalises the expected mean-reverting cash-rate path through the VAR companion (with the re-specified fast belief rate $\lambda_i^{\text{belief}}=0.1$): a transitory short-rate shock leaves the 10-year rate almost unchanged, consistent with the expectations hypothesis. The 10Y yield enters WACC (eq. 49) via the term-debt weight, with the remaining cost-of-capital absorption through the AU-estimated leverage accelerator ($\kappa^{LB}_{\text{lev}}=0.0115$, $\kappa^{BBB}_{\text{lev}}=0.0191$).

**(ii) User cost of capital and business investment.** The higher user cost lowers the desired capital stock through the **non-mining** CES first-order condition ($\sigma_{nm}=0.545$, the DFD-deflated estimate; §4.2). Business-investment growth troughs at **−0.30% @Q5** and the level $\ln I^B$ at −3.70% @Q10, because the investment block error-corrects toward a *trending* capital target while reading a persistent rate. Only the non-mining leg carries cost-of-capital structure; the mining leg is rate-insensitive ($\sigma_{ibm}=0$) and contributes nothing to the monetary response.

**(iii) Mortgage rate, cash flow, and housing investment.** Australia's variable-rate mortgage market passes cash-rate changes through to $i^{LH}$ via the re-anchored blend ($\omega_{LH}=0.88$ on the cash rate, $\rho_{LH}=0.80$; §4.10.5) — a 100bp tightening moves the mortgage rate **+0.15 @Q9** where the old 10-year-only anchor moved it ${\sim}0.001$ — and on into household debt service through the endogenous DSR ($DSR^{gap}$ +3.6pp @Q10; §4.10.7). Housing investment moves **early**: growth troughs at **−0.29% @Q3** and the level $\ln I^H$ at −0.82% @Q5, reverting to −0.21% @Q200. These are the honest-scale magnitudes: the $-7.4\%$/$-29\%$ swings of earlier drafts rode the two housing cross-class seams (the $dln\_ph$ $/100$ and the $a_{ih,i}$ ${\times}25$) closed by the 2026-06 dimensional-honesty pass; post-fix, house prices trough ${\approx}-0.6\%$ per 100bp, the RBA evidence range (§4.10.6).

**(iv) Exchange rate — the small FX channel.** This is the qualitative reversal from the hybrid. UIP is $s^{gap}_t = \rho_s\,s^{gap}_{t-1} - \alpha_{s,uip}\,pv^{i}_{uip,t} + \alpha_{s,\pi}\,(\pi^{au}_{gap}-\pi^{us}_{gap}) - \beta_{s,tot}\,pcom^{gap}_t - \alpha_{s,nfa}\,nfa^{gdp}_{t-1} + \varepsilon^s_t$ (the re-specified split form, $\alpha_{s,uip}=0.15$, $\alpha_{s,\pi}=0.05$, $\rho_s=0.775$; §4.10.4), but $pv^{i}_{uip}$ is now a frozen VAR expansion with a tiny loading ($\approx +0.1$, down from the $+8.0$ a forward jumper at the live rate would carry; §2.2), and the commodity-currency term $\beta_{s,tot}=0.0003$ is inactive under a pure monetary shock. The new term is the **D2 competitiveness stabiliser** $\alpha_{s,nfa}=0.002$ (the ECB-MC `DE_NFAN` net-foreign-asset $\to$ FX $\to$ exports $\to$ NFA loop, small and calibrated): a rise in net foreign assets appreciates the AUD, closing the external loop. With the forward-NPV amplification removed, the AUD response is **modest**: $s^{gap}$ troughs at **−0.550% @Q5**. The exchange rate is therefore a *minor* contributor to the monetary response under the production VAR than under the forward-looking hybrid; the moderate aggregate response comes from the rate-sensitive domestic-demand and household-wealth blocks, not from FX — a distinctive feature relative to MARTIN/DINGO (§7.2.3). The transmission of the appreciation into net exports is now correctly signed: the **export-vs-FX response $b^x_3$** was re-imposed at the wp1044 theory value $+0.10$ (from a wrong-signed, insignificant AU estimate of $-0.361$, §4.8.1), so the appreciation reduces exports rather than — as in the bugged vintage — raising them.

**(v) The consumption channel — now wealth- and income-anchored.** Consumption growth troughs at **−0.160% @Q2**. The consumption block has been substantially restructured into the ECB-MC household income+wealth form (§4.5). The **direct real-rate Euler channel is demoted** ($\alpha_{c,r}=0$, the D1 fix; it was $-0.95$, the forward-summed amplifier that made full MCE blow up). In its place, wealth and permanent income now enter the I(1) cointegrating **OCOR target** $\hat c$ (the ECB `DE_HH_OCOR` form): $\hat c$ loads the wealth-gap composite ($a_{c,w}=0.05$, effective cointegrating MPC $a_{c,w}/(1-\rho_{c,aux})\approx0.12$), a labour permanent-income leg ($\beta_{cl}=0.03$) and a transfer leg ($\beta_{ct}=0.02$); the property leg was dropped ($\beta_{cp}=0$, wrong-signed on AU). The wealth composite $wealth^{gap}=\rho_w\,wealth^{gap}_{-1}+(1-\rho_w)(\kappa_{ph}\,ph^{gap}+\kappa_{fw}\,fwstock^{gap})$ ($\rho_w=0.90$, $\kappa_{ph}=1.00$ housing, $\kappa_{fw}=0.50$ financial; the NFA leg $\kappa_{nfa}=0$ off) is the ECB `TWR`=`FWN`+`HWN` total-wealth-ratio. The short-run equation carries **three hand-to-mouth income legs** on the income-source gaps — labour $b_{HtM}=0.32$, transfer $b_{HtM,tr}=0.05$, property $b_{HtM,pr}=0.05$ — and the **SR wealth term is retired** ($\alpha_{c,w}=0$; wealth lives in the OCOR target only, matching ECB-MC, so it is not double-counted). Under a tightening the financial-wealth stock falls (the SFC `DE_HH_FWN` process loads $\alpha_{fw,i}=-0.675$, t$=-2.56$), the property-income and labour-income gaps weaken, and the saving constraint feeds back through the SFC loop ($s_H^{gap}\to fwstock^{gap}$, §4.5), so the consumption contraction is deeper and more cyclical than the old FR-BDF-real-rate-only response — this is the main de-muting channel behind the new $-0.329\%$ gap trough. The simulated consumption volatility remains near the data (sim/data std ratio $1.71$ at the honest commodity input variance, `check_moments.m`).

**(vi) Wage–price spiral.** Wage inflation troughs at **−0.0728 %/q @Q4**, driven by the CPI-passthrough channel $\gamma_w\,\pi^c$ ($\gamma_w=0.866$; the wage Phillips, §3.3) on a now data-driven slack slope ($\kappa_w=34.32$, the ×100 units fix on the significant OLS estimate $0.3432$, t$=-2.96$, §4.9); VA-price inflation $\pi^Q$ falls $-0.0840$ ann pp @Q4 (a genuine response now that the consumption ECM is live, §4.9.5). The CPI Phillips identifies only persistence ($\lambda_\pi=0.257$; the documented "AU flat Phillips", §3.3), so the CPI response is small ($-0.0111$ %/q @Q9): the modest disinflation that occurs comes from the FX/import pass-through and the demand contraction rather than a steep activity slope. This near-flat inflation response is an honest feature of the model, not a strong monetary-disinflation result.

Together the channels transmit monetary policy through the **rate-sensitive investment blocks** (housing especially), the **newly cyclical household wealth/income channel**, and the slow capital/capacity channel, with the **exchange-rate channel a minor contributor** ($-0.38\%$) — the reverse of the forward-looking hybrid, where the amplified UIP channel dominated. The consumption channel is now genuinely cyclical — through wealth and income, not a powerful intertemporal-substitution Euler term — distinguishing it from DSGE models where the real-rate channel typically dominates.

#### 7.2.3 Comparison with the RBA's model suite

A useful external benchmark is the RBA's own model suite, surveyed in Mulqueeney, Ballantyne and Hambur (2025, RBA Bulletin, April), which reports the response to a 100 bp cash-rate increase across four Australian models — Beckers (2020) VAR, MARTIN (the semi-structural workhorse), DINGO (the DSGE), and Murphy (an external benchmark) — and decomposes transmission into exchange-rate, asset-price/wealth, savings-and-investment, and cash-flow channels.

#### Table 7.2.3: AU-PAC vs RBA model suite, 100bp cash-rate increase

Peak GDP / output-gap and inflation responses. Mulqueeney et al. (2025) report year-ended inflation effects in percentage points; AU-PAC's quarterly CPI peak ($\pi^{au}=-0.0244$ %/q @Q4) is near-flat, converting to a year-ended equivalent of $\approx -0.10$ pp — at the low end of the suite, reflecting the AU flat Phillips. AU-PAC values from `gen_var_irfs.m` / `regime_irf_VAR.csv` (post-upgrade: wealth/income consumption arc, export-vs-FX fix, dimensionally honest channels).

| Model | Peak GDP fall | Peak quarter | Peak inflation fall (y/y, ppt) |
|---|---|---|---|
| Beckers (2020) VAR | −1.5% | ~Q4 | −0.40 to −0.50 |
| MARTIN (semi-structural) | −0.45 to −0.50% | Q4 | −0.10 to −0.15 |
| DINGO (DSGE) | −0.60 to −0.75% | Q5–7 | −0.20 |
| Murphy (external) | −0.30% | Q4 | −0.40 to −0.50 |
| **AU-PAC (production VAR trending-`dl`, this paper)** | **−0.32%** | **Q8** | **−0.10** |

The model sits in the *central-to-lower* part of the RBA suite. Where the stationary-gap hybrid sat at the *bottom* (a $-0.115\%$ trough, the smallest response), and the pre-cure free-accumulator VAR over-shot the *top* (a resonant $-2.35\%$ that the path-B cure removed), the production VAR trending-`dl` model's $-0.324\%$ real-GDP trough now sits just past Murphy ($-0.30\%$) and above MARTIN ($-0.45$ to $-0.50\%$) — solidly inside the suite (mid-to-lower), and the output gap troughs *together* with the level at $-0.329\%$ @Q7–Q8 rather than tens of quarters behind it. The de-muting relative to the prior $-0.35\%$@Q40 / $-0.081\%$@Q4 profile is structural, from the wealth/income consumption arc (§4.5) and the export-vs-FX sign fix (§5.4): both gave the real side genuine cyclical exposure that the earlier draft's seam-fixed channels had muted, and both pulled the trough forward to the suite's conventional Q4–Q8 window. Three observations frame it:

1. **The stationary gap with a cyclical household block gives a moderate, central-timing profile.** Under the VAR regime the non-mining gap is a stationary AR($\rho_{ynm}=0.30$) gap (§2.1, the path-B cure) and the backward PAC beliefs read the *persistent* live policy-rate gap each quarter, so a sustained tightening accumulates into a moderate contraction rather than the runaway resonance of the pre-cure free accumulator. The dampening features — the rate-insensitive mining sector ($\sigma_{ibm}=0$), the acyclical public and dwellings potential, the higher non-mining CES elasticity ($\sigma_{nm}=0.545$) — are all present and keep the response well inside the suite, while the wealth/income consumption arc supplies the cyclical depth that pulls the trough into the conventional window.

2. **The exchange-rate channel is small, not large.** Unlike the hybrid (and unlike MARTIN/DINGO, where Mulqueeney et al. attribute 25–67% of the GDP response to the exchange rate), AU-PAC's UIP channel is a minor contributor under the production VAR ($s^{gap}\,-0.38\%$ @Q2, the forward-NPV amplification removed; §7.2.2). The response is domestic-demand-driven — the rate-sensitive investment blocks and the household wealth/income channel — not FX-driven; this small FX channel is a distinctive feature, not the source of the aggregate magnitude (and, post the $b^x_3$ fix, the appreciation now subtracts from net exports with the correct sign).

3. **Timing is now central.** AU-PAC's real-GDP trough at Q8 sits at the back end of the RBA suite's "one to two years" (Q4–Q8) peak window — a marked change from the prior draft's slow $\sim$Q40 trough, brought forward by the new cyclical consumption arc; the real level then reverts over several hundred quarters (§7.1.2). The trough is no longer the model's most distinctive feature relative to the suite.

**Verdict.** AU-PAC's production VAR is a **moderate, lower-edge** propagator of monetary policy in the Australian suite, with a $-0.27\%$ real-GDP trough between Murphy and MARTIN on depth and a central Q8 timing. It is determinate, money-neutral, and gate-validated (full non-monetary gate 10/10, §7.5). Its *distinctive* features are now composition, not timing or magnitude: a small FX channel ($s^{gap}\,-0.38\%$, against the 25–67% FX attribution in MARTIN/DINGO), a genuinely cyclical wealth/income consumption channel (§4.5), and a low inflation pass-through (CPI $\approx -0.011$ %/q, the flat AU Phillips, at the low end of the suite). The open items are whether the cash-flow and wealth channels carry the full magnitude of variable-rate transmission (§7.6, §8.5). AU-PAC sits squarely within the "diversity supports more robust policymaking" spirit (Mulqueeney et al. 2025, p. 11) — contributing a central-transmission point with a distinctive domestic-demand-and-wealth-driven, low-pass-through profile.

### 7.3 The three expectation regimes and the model-consistent-expectations verdict

Because the expectation regimes (§2.2) are live configurations of the *same* `au_pac.mod`, selected by the compile-time `-DREGIME=N` switch, the model can be solved under each and compared directly. There are exactly **three** regimes: **REGIME=0 VAR** (the purely backward production default), **REGIME=1 full MCE** (every present-value object forward-looking), and **REGIME=2 HYBRID** (only the financial-market jumpers — the rate, UIP and mortgage present values $pv_i$, $pv^i_{uip}$, $pv_{r,lh,gap}$ — forward, the real side and the PAC adjustment kept VAR). The comparison is one of the paper's findings, and two earlier verdicts are **overturned** here. The early diagnosis held that on a trending-`dl` core full MCE was *intrinsically catastrophic* ($s^{gap}\approx-99\%$): that is retired — after two ECB-(RE)BASE-diagnosed fixes (D1/D2, below) full MCE is **bounded, determinate and gate-passing**. And the regime ordering is **monotonic in the degree of forward-lookingness**: under the latest (2026-06-22 ABS-data) re-estimations the VAR trough is $\hat y^{au}\,-0.329\%$, against which **HYBRID amplifies** ($-0.482\%$) and **full MCE also amplifies** ($-0.465\%$, deeper than the VAR and just shy of HYBRID). The economic reading is that the financial-market jumpers — the UIP/rate present values pricing the full expected tightening path — **amplify** the contraction, visible in pure form in HYBRID where only those jumpers are forward; full MCE *additionally* makes the real-side present values forward, and that real-side forward-smoothing (agents anticipating the within-window reversion) only *partly* offsets the financial amplification, leaving full MCE deeper than the backward VAR but a touch shallower than HYBRID. So the ordering by depth is **VAR $<$ full MCE $\lesssim$ HYBRID**. (A transient 2026-06-21/22 report had full MCE printing *shallower* than the VAR at $-0.295\%$; that was a tooling artifact — the contemporaneous VA→CPI deflator identity introduced in commit `b9655bc` had silently broken the full-MCE forward decision rule, so the IRF extractor fell back to a backward recursion that drops the forward leads and collapses the jumpers to a myopic value near VAR. The deflator is now a unified FR-BDF Eq-80 ECM (the V3 fast pass-through plus a lagged price-level error-correction anchor) that serves all three regimes, so REGIME=1 solves cleanly and MCE shares the production deflator; the genuine full-MCE response is $-0.465\%$, §7.3.1.) Table 7.3.1 shows the 100bp monetary response under each.

#### Table 7.3.1: 100bp monetary IRF by expectation regime

| Variable (peak) | VAR (REGIME=0, production) | Full MCE (REGIME=1, bounded) | HYBRID (REGIME=2, financial-forward) |
|---|---|---|---|
| Output gap $\hat{y}^{au}$ | **−0.329%** @Q8 | **−0.465%** @Q6 | **−0.482%** @Q8 |
| Real GDP $\ln Q$ | **−0.324%** @Q7 | **−0.462%** @Q6 | **−0.476%** @Q8 |
| VA-price infl. $\pi^Q$ (ann pp) | −0.1279 @Q4 | −0.1550 @Q2 | −0.1486 @Q4 |
| Exchange rate $s^{gap}$ | **−0.550%** @Q5 | **−2.762%** @Q2 | **−2.688%** @Q2 |
| `nfa_gdp` | (report-only) | **−1.226%** (end $-0.032\%$) | **−1.167%** (end $-0.050\%$) |
| BK / $n_{\exp}$ | backward; $\max|\mathrm{eig}|=1.0$ | $n_{\exp}=n_{\text{fwd}}=10$; $\max|\mathrm{eig}|=1.962$ | $n_{\exp}=n_{\text{fwd}}=3$; $\max|\mathrm{eig}|=1.086982$ |
| Stability gate | PASS (`check_bk_var`) | PASS (`check_bk`) | PASS (`check_bk`) |

(Full MCE = REGIME=1 after the D1/D2 fixes; HYBRID = REGIME=2, only the financial-market present values forward, the real-side and PAC adjustment kept VAR. Output-gap / $\ln Q$ / $\pi^Q$ values from `extract_regime_irfs.m` → `regime_irf_{VAR,MCE,HYBRID}.csv` (2026-06-22, with the unified FR-BDF Eq-80 deflator serving all three regimes), scaled to 100bp; the $s^{gap}$ and `nfa_gdp` peaks from the BK reports. The real side is ordered VAR $<$ full MCE $<$ HYBRID in depth — the forward financial jumpers amplify. `check_bk.m` defaults to `-DREGIME=2`; all three regimes are now gated together by `gate_all_regimes.sh`.)

**Full MCE is bounded after two fixes — the catastrophe was not intrinsic.** With all present-value objects forward-looking, an earlier configuration collapsed the exchange-rate gap by $\approx-99\%$ and consumption growth by $\approx-3.4\%$ for a 100bp shock (and `nfa_gdp` by $+822\%$). The Blanchard–Kahn rank condition was *satisfied* throughout, so the blow-up was a magnitude pathology, not indeterminacy — and it traced to two specific divergences from the ECB-(RE)BASE design (ECB WP 2965; Adjemian, Bokan, Darracq Pariès, Müller and Zimic 2024), each addressed below in the D1/D2 subsection. Correcting both makes full MCE **bounded, determinate and gate-passing**: $\hat y^{au}\,-0.465\%$, $\ln Q\,-0.462\%$, $\pi^Q\,-0.155$ ann pp ($n_{\exp}=n_{\text{fwd}}=10$, $\max|\mathrm{eig}|=1.962$). The real side **amplifies** — *deeper* than the VAR ($-0.465\%$ vs $-0.329\%$): pricing the full expected rate-differential path appreciates the AUD more ($s^{gap}\,-2.62\%$) and subtracts from net exports with the correct sign (an amplification, visible in pure form in HYBRID below); full MCE *also* makes the real-side present values forward, and that real-side forward-smoothing — agents anticipating the within-window reversion — only *partly* offsets the financial amplification, leaving full MCE a touch shallower than HYBRID but still deeper than the backward VAR. (A transient 2026-06-21/22 report printed full MCE *shallower* than VAR at $-0.295\%$; that was a measurement artifact — the `b9655bc` contemporaneous VA→CPI deflator identity had silently broken the full-MCE forward decision rule (NaN $\max|\mathrm{eig}|$), so the IRF extractor's backward fallback dropped the forward leads and collapsed the jumpers to a near-VAR myopic value. The deflator is now a unified FR-BDF Eq-80 ECM serving all three regimes — MCE shares the production deflator — restoring the genuine $-0.465\%$; §7.3.1.) Either way the original catastrophe was a magnitude pathology, not a property of forward expectations.

**HYBRID is the usable forward regime.** Demoting everything *except* the three financial-market present values to VAR — keeping $pv_i$, $pv^i_{uip}$ and $pv_{r,lh,gap}$ forward while the real-side spending blocks and all five PAC adjustment terms stay backward — gives the HYBRID regime (REGIME=2): $\hat y^{au}\,-0.482\%$ @Q8, $\ln Q\,-0.476\%$ @Q8, $s^{gap}\,-2.688\%$ @Q2, and `nfa_gdp` $-1.167\%$ (reverting to $-0.050\%$). It is the **deepest of the three** precisely because the financial jumpers carry the bulk of the AU transmission (the FX and term-structure channels) while the real-side blocks retain their backward inertia, so the financial amplification lands *without* the additional forward real-side smoothing that makes full MCE a touch shallower than HYBRID (both forward regimes remaining deeper than the VAR). HYBRID is Blanchard–Kahn-determinate with $n_{\exp}=n_{\text{fwd}}=3$ and $\max|\mathrm{eig}|=1.086982$ (the financial jumper roots), gate-passing, and is the regime `check_bk.m` solves by default — the natural forward-looking counterpart to the backward production VAR.

**The verdict.** On AUSPAC's trending-`dl` core, full MCE is **achievable and bounded** once the two ECB-(RE)BASE divergences are removed, and the financial-markets-only HYBRID is the usable forward configuration. The regime ordering is **VAR $<$ full MCE $\lesssim$ HYBRID** (VAR $-0.329\%$, full MCE $-0.465\%$, HYBRID $-0.482\%$): both forward regimes **amplify** the monetary contraction relative to the VAR, HYBRID most. The decomposition is the result: the forward financial-market jumpers amplify (they price the persistent expected tightening into a larger AUD appreciation and, via the corrected $b^x_3$ leg, a correctly-signed net-export contraction) — and in HYBRID, where *only* those jumpers are forward, that amplification is unopposed and deepest; full MCE additionally makes the real-side present values forward, and the resulting forward-smoothing only *partly* offsets the financial amplification, leaving full MCE just shy of HYBRID and still well above the VAR. So forward expectations are, on net, **amplifying** for AU monetary transmission — the financial-jumper channel dominates the real-side smoothing. This is where AU-PAC **diverges from FR-BDF** (Lemoine et al. 2019, wp736 §6.2): there the forward financial variables amplify (hybrid *above* VAR, peak GDP $\approx 0.3\%$ vs $\approx 0.2\%$), which AU-PAC reproduces — but FR-BDF's forward *non-financial* variables dampen *strongly*, pulling full MCE *below* the backward VAR (to roughly half), whereas in AU-PAC the real-side smoothing is too weak to overcome the financial amplification, so full MCE stays *above* the VAR. The weakness of AU-PAC's real-side (permanent-income) look-through — consumption error-corrects to an output-driven target rather than to a forward present value of income, and the one forward income object reaches output only weakly (§4.5) — is why FR-BDF's real-side dampening does not carry through. The production model nonetheless **stays VAR**, byte-identically, because that is the ECB-BASE documented default and the recognisable end-state; the bounded full-MCE and the HYBRID results sit alongside it rather than replacing it. Model-consistent expectations thus survive in the paper as a *family* of usable configurations: the bounded full-MCE benchmark and the financial-markets-only HYBRID regime.

#### 7.3.1 The two fixes that bounded full MCE (D1 and D2)

The catastrophe was two specific divergences from ECB-(RE)BASE (ECB WP 2965), not a property intrinsic to the PAC family. ECB-(RE)BASE keeps its present-value resolvent $(I-\beta\Phi)^{-1}$ bounded with three structural devices: (A) the trend is pulled *out* of every present-value sum, so the resolvent acts only on stationary gaps (zero along the balanced-growth path); (B) it carries *no* explicit real-interest-rate Euler channel in spending — the absence of a forward-guidance puzzle keeps the forward real-rate term from compounding into a blow-up; and (C) even its "full MCE" keeps the term-premium VAR-based and the foreign block exogenous. AUSPAC's blow-up came from violating (B) and (C), and the two fixes restore boundedness. Both are **regime-gated**, so the production VAR is byte-identical. (Note these fixes make full MCE *bounded*; under the current wealth/income arc the bounded full-MCE response is nonetheless *deeper* than the VAR, §7.3 — the financial jumpers amplify once they have real-side traction.)

**D2 — clean ECB one-period UIP jumper (the binding amplifier).** The dominant pathology was the forward-UIP present value $pv_{i,uip}$: an *un-normalised* cumulant of the policy-rate gap with loading $(1-\beta_{uip}\lambda_i)^{-1}\approx 1/(1-0.92\cdot0.9576)\approx 8.4$, fed into a backward-inertial host ($\rho_s=0.775$) that also carried a commodity term and a general-equilibrium feedback loop. Two edits to the forward $s^{gap}$ path (`au_pac.mod:2415,2419`): (1) normalise the jumper to a discounted *average* rate gap, $(1-\beta_{uip})(i^{au}-\bar\imath)+\beta_{uip}\,pv_{i,uip}(+1)$, collapsing the loading $8.4\to\approx 1.0$; and (2) use the clean ECB one-period UIP path for the forward regime (WP 2965 Eq 10) — no $\rho_s$ inertia and no commodity term, so the forward FX is a pure expected rate differential (the foreign block stays exogenous, device C). Production keeps *both* terms. The effect on full-MCE monetary $s^{gap}$ was $-99.1\%\to-7.98\%$ (normalise) $\to-2.51\%$ (clean path), with `nfa_gdp` $+822\%\to+16\%$ (commit `6c2cf64`).

**D1 — demote the real-rate Euler channel.** Consumption carried a direct real-rate present-value term $\alpha_{c,r}\,pv_{r,lh,gap}$ with $\alpha_{c,r}=-0.95$ — exactly the "explicit and overly powerful real-interest-rate channel" ECB-(RE)BASE avoids (device B). It is now demoted to $0$ ($\alpha_{c,r}=0$ in the live model; the real-rate channel is replaced by the wealth/income arc of §4.5, which puts cyclical exposure in the OCOR target rather than a forward-summed Euler term). This took the earlier full-MCE $\hat y^{au}$ from $-1.43\%$ to a bounded value, with production essentially unchanged under backward expectations — the channel is nearly inert backward and only became explosive once the real rate was priced forward (commit `320ec58`).

#### 7.3.2 Forward expectations amplify, not dampen (the reversed signature)

The prior draft carried a fourth regime ("MCE-PAC") in which the five PAC *adjustment* terms ($pac\_expectation\_pac\_*$) were themselves made model-consistent (a hand-rolled $m{=}1$ forward recursion of ECB-(RE)BASE Eq 27), and reported that this *dampened* the monetary response below the VAR — pulling the output gap to $-0.079\%$ against the VAR's then-$-0.081\%$. **That finding is superseded.** The live taxonomy is now three regimes (§7.3), and under the 2026-06-19 wealth/income consumption arc the direction is reversed: making the financial-market expectations forward-looking **amplifies** the monetary contraction. The output gap deepens monotonically with the degree of forward-lookingness —

#### Table 7.3.2: Monetary IRF by expectation regime (100bp, peaks, %)

| Block | REGIME=0 VAR | REGIME=1 full MCE | REGIME=2 HYBRID |
|---|---|---|---|
| Output gap $\hat y^{au}$ | **−0.329** @Q8 | **−0.465** @Q6 | **−0.482** @Q8 |
| Real GDP $\ln Q$ | **−0.324** @Q7 | **−0.462** @Q6 | **−0.476** @Q8 |
| VA-price infl. $\pi^Q$ (ann pp) | −0.1279 @Q4 | −0.1550 @Q2 | −0.1486 @Q4 |

— so the output gap deepens **monotonically in the degree of forwardness**: $-0.329$ (VAR) $< -0.465$ (full MCE) $\lesssim -0.482$ (HYBRID). The amplification locus is the financial-market jumpers (the UIP/rate present values), which price the persistent expected tightening into a larger AUD appreciation and, via the corrected $b^x_3$ leg, a correctly-signed net-export contraction; in HYBRID, where *only* those jumpers are forward, that amplification is unopposed and gives the deepest trough. Full MCE additionally makes the *real-side* present values forward, and the resulting forward-smoothing (agents anticipating the within-window reversion) only *partly* offsets the financial amplification, leaving full MCE a touch shallower than HYBRID but still deeper than the backward VAR. So the dominant forward channel is FX amplification, with the full-MCE real-side smoothing too weak to overturn it — forward expectations are, on net, amplifying. (Values from `regime_irf_{VAR,MCE,HYBRID}.csv`, 2026-06-22, after the REGIME=1 deflator regression fix; the HYBRID column is the live REGIME=2.)

**Path B (deferred future work).** A fully native PAC adjustment — Dynare's `pac_expectation` with `pac_target_info` — remains deferred: it crashes the Dynare 7.0 preprocessor on the monolith (an upstream `optional<int>` assertion), because the PAC targets load the trending potential-output accumulator $\ln Q^N$ and are not yet clean I(1) components. The native path is the bridge to the project's stated ultimate goal — the ECB-MC trending-target kind-`dl` model (§8.5).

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

The shape of the table is the result, and it is the price-side view of the cross-block ERPT asymmetry developed in §5.4. **Border ERPT is fast and near-complete**: energy 0.81, export 0.69, non-energy import 0.57, with the short-run FX pass-throughs that produce them the strongest, best-identified coefficients in the deflator block (import $b_{sr}=0.55$ at t$=-15.1$; export $b_{sr}=0.56$ at t$=27.3$; `results_import_price_ecm.txt`, `results_export_price_ecm.txt`, manifest §3.1). Pass-through is genuinely **low only at the consumer level (0.151) and on domestic value added (0.025)**. Both low numbers are mechanical consequences of AU-validated structural shares: the consumer figure is the $\omega_{pc}=0.23$ import weight in the consumption deflator (free Step-1 estimate 0.20 validating the FR-BDF weight, $a_{vapq}=0.858$ t$=59.7$; `results_consumption_deflator_ecm.txt`, §4.9.5), and the VA figure is the very slow real-RER ECM speed $\theta_{rer}=0.0067$ (t=5.04, `results_va_price_rer_ecm.txt`) operating on a domestic-content aggregate. This resolves the §0.P3.7 "FX→CPI $\approx 0$" diagnosis: that finding was always a *downstream-of-the-border* phenomenon — border pass-through is near-complete, and what is low is the domestic-content share that insulates the consumer basket. With the consumer channel restored to 0.15, the 100bp monetary CPI response is the small but correctly-signed −0.0244 %/q of §7.2.

A caveat carried honestly from the estimation (manifest §3.1, Open Issue 2): the four new ECM *speeds* and *short-run* pass-throughs are AU-estimated and (except the borderline export speed) strongly significant, but the *long-run cointegrating weights* are FR-BDF-anchored where the ${\sim}55$-year foreign-price trend leaves the Engle–Granger ADF statistics borderline ($-1.5$ to $-2.8$ against a $-3.4$ threshold). The pass-through magnitudes above should be read with that imposition in mind.

### 7.5 Impulse responses to other shocks, and the cross-regime comparison

The production VAR's stability gate now bounds **all six shocks**: the full non-monetary gate passes **10/10** (`check_bk_var.m`, REGIME=0, gate 10/10), so the responses below are **production output, not diagnostics**. An earlier draft of this paper reported a non-monetary blow-up — a 1%-of-GDP government-spending shock driving real GDP to $+117\%$, a 10% commodity shock driving the exchange-rate gap to $-285\%$ — and disclosed it as intrinsic to the trending-`dl` core. That diagnosis was wrong. The blow-up was a **resonant free demand accumulator** combined with **three sectoral-mapping errors**, each hidden behind a coefficient the code had flagged insignificant or unused. The cure (now on `main`) is *path-B* — the free non-mining demand accumulator is replaced by a stationary AR gap ($\rho_{ynm}=0.30$), which kills the resonance — plus three mapping fixes: (1) government own-production is routed out of the market gap rather than counted as market demand ($w_{nm,g}=0.886$); (2) the world-demand elasticity is applied only to the non-resource export share, with the resource share routed to mining capacity ($w_{x,res}=0.513$); and (3) the commodity price drives mining *capacity*, not mining *utilisation*, which is supply-constrained ($\psi_{qm}=0$). With these in place every shock is in band.

At policy-relevant scales (the class-consistent doctrine: a "1pp" quantity shock is $0.01$ in fraction units) the non-monetary responses are sane and correctly signed (`check_bk_var_report.txt`; the peaks below are the stable post-cure values cross-checked against the BK report — the secondary peak/chart generators `gen_paper_irfs.m` / `gen_paper_irf_charts.m` need a regime/scale/shock-name repair before any *fresh* non-monetary re-pin, §todos). A persistent government-spending expansion (1pp growth impulse $\Rightarrow\approx +6.7\%$ permanent govt level, $+1.6\%$ of GDP) raises real GDP $+1.49\%$ @Q40 through the own-production supply route — the 2026-06-10 fiscal-routing fix lands the 88.6% own-production share in non-market value added — while the *market output gap* response is negligible ($-0.011\%$ @Q7: the balanced-budget consumption netting closes the demand loop, so a tax-financed provision expansion is supply-side, not a demand boom). A 10% commodity-price boom is a **slow, modest capacity–export cycle**: the output gap is near-flat early ($+0.16\%$ @Q4, $-0.05\%$ @Q8) and peaks at $+0.273\%$ @Q21, inflationary on impact ($\pi^{au}\;+0.14\%$/q through the estimated ABS-6401 component legs; $\pi^Q\;+1.62\%$/q through the bulk-EPI pass-through), and appreciates the AUD ($s^{gap}\;-5.41\%$ @Q4, the ratified total) — the earlier double-lobed profile ($-1.04\%$ @Q3 / $+0.88\%$ @Q16) was a ×100 cross-class leak artifact removed by the 2026-06 coupling rescale (§9.6). A 1pp foreign-demand shock is now mildly **expansionary** ($\hat y^{au}\;+0.038\%$ @Q5, through the T2.2 world-demand rationing leg in mining utilisation) and FX-positive under the audit M1 UIP differential — expected US rates rise and the AUD *depreciates* $s^{gap}\;+0.27\%$ @Q3. A 1pp cost-push shock gives $\pi_Q\;+0.69\%$/q on impact and $s^{gap}\;+1.00\%$ @Q5 (depreciation through the inflation differential); and a 100bp term-premium shock passes one-for-one into the 10-year yield ($+0.25\%$/q @Q1). All gaps revert and the long run is neutral ($\lambda_{hyst}=0$; potential reverts over the long horizon via the slow capital channel, ECB-BASE-consistent). We therefore report the production VAR as **validated for all six shocks**.

**Cross-regime non-monetary responses.** The live expectation taxonomy is now three regimes (VAR / full MCE / HYBRID, §7.3), so the prior draft's "O2 selective-MCE" cross-shock grid is retired as a named regime. The qualitative finding it documented survives: for the production VAR, every non-monetary shock is in band and the long run is neutral. A fresh non-monetary cross-regime grid (VAR vs HYBRID across the six shocks) was *not* regenerated this revision — the cross-shock generators are pending the regime/scale/shock-name repair noted above — so we do not re-tabulate the per-shock nominal-side comparison here (§todos). What is established and current is the monetary case (§7.3): the financial-markets-forward HYBRID regime *amplifies* the FX and output responses relative to the VAR, the reverse of the prior draft's near-coincidence reading, because the wealth/income consumption arc gives the forward financial jumpers real-side traction. Under the production VAR all gaps revert and the long run is neutral ($\lambda_{hyst}=0$).

### 7.6 Disclosed divergences from ECB-BASE

The rebuild aligns AUSPAC with the ECB-BASE / ECB-MC architecture as far as the model's structure and the Australian data allow, but a few divergences remain, and we disclose them rather than paper over them.

**1. A moderate, lower-edge, domestic-demand-and-wealth-driven monetary trough.** The production VAR's monetary trough ($\ln Q\,-0.324\%$ @Q7, output gap $-0.329\%$ @Q8) sits in the *central-to-lower* part of the RBA model suite (§7.2.3) — between Murphy and MARTIN on depth. What is distinctive is the *composition*: the FX channel is modest ($s^{gap}\,-0.55\%$, against the 25–67% FX contribution MARTIN/DINGO report), the household response now runs through a genuinely cyclical wealth/income channel (§4.5) rather than a powerful intertemporal-substitution Euler term, and the inflation response is near-flat ($\pi^{au}\,{\sim}-0.024\%$/q, the AU flat Phillips). The trough timing (Q8) is now within the suite's conventional Q4–Q8 window, no longer the late ($\sim$Q40) outlier of the prior draft — the wealth/income consumption arc pulled it forward. The remaining open items are whether the cash-flow and wealth channels carry the full magnitude of variable-rate transmission, and whether the financial-jumper amplification under HYBRID (§7.3) is the right end-state for forward analysis (§8.5).

**2. The commodity-currency magnitude.** A 10% commodity boom appreciates the AUD by $s^{gap}\,-5.41\%$ @Q4 (§7.5) — the user-ratified total, held invariant through the 2026-06 re-conditioning of $\beta_{s,tot}$ (0.0012 → 0.0003 as the estimated CPI legs shrank the policy-reaction offset, §4.9.9/§4.10.4). This remains on the high side of external AU-DSGE comparators (${\sim}1.4\%$); we disclose it as a deliberate commodity-exporter feature, downstream of strong commodity$\to$inflation$\to$RBA pass-through, with the *absolute* magnitude of the ratified appreciation (as distinct from the now-data-conditioned CPI legs feeding it) an open calibration question (§8.5), not a defect.

**3. The capital–output share wedge (gross versus net).** The offline levels SS (§7.1.1) surfaces a $94\%$ disagreement between the two $K/Y$ closures: the accumulation closure gives $K/Y = 9.09$ quarters, the Jorgenson user-cost closure $17.65$ quarters. They agree only under a *net* capital share of $0.232$, whereas the model carries a *gross* value-added share $\alpha_k = 0.45$. Re-calibrating $\alpha_k$ would cascade into the TFP and output-growth drifts ($g_{prod} = g_{tfp}/(1-\alpha_k)$) and the production function, so the wedge is reported and left as a calibration item rather than patched — the net share $0.232$ is the figure under which an ECB-BASE reviewer's accumulation and user-cost closures reconcile.

**4. The levels representation is bit-identical scaffolding, not a live trending-levels solve; and the native trending-target MCE is upstream-blocked.** AU-PAC's production dynamics run in stationary-gap/deviation form: the behavioural hosts (`ln_c_level`, `ln_ib_level`, `ln_n_level`, …) are de-drifted (SS=0) and error-correct toward *stationary reduced-form* targets rather than ECB-MC's *trending structural* cointegrations. Trending I(1) levels are carried *alongside* the gaps — each reconstructed as `ln_X = ln_X_star + (de-drifted host)` and declared on a Dynare trend-var (`log_trend_var`) — but **bit-identically**: they are reporting/accounting companions (and the live equations that read a trending price level read it only in a *stationary relative-price difference*, where the trend cancels), so the conversion is **not yet live**. Two things keep it deferred, and — correcting earlier drafts — *neither is a blanket "the difference-stationary route breaks Blanchard–Kahn":* (i) a fully **native** trending-target MCE (Dynare's `pac_expectation` with `pac_target_info` and a `trend_component_model` companion) crashes the Dynare 7.0 preprocessor on the multi-sector potential-output target $\ln Q^N$ (an upstream `optional<int>` assertion) and requires an all-I(1) companion that AU-PAC's rich *stationary* belief VARs cannot supply — a hand-rolled $m{=}1$ MCE-PAC ships as the working substitute (§7.3.2); and (ii) several of the per-block trending cointegrations (business investment, housing) are *rejected on AU data*, so forcing them would impose structure the data does not support. The balanced-growth **levels steady state** (the great ratios) is therefore computed *offline* (`levels_ss.m`, `report_levels.m`), a peer of the deviation dynamics, whereas ECB-BASE solves its SS levels in-model. Separately, the supply/labour block omits a **self-employed sector** that ECB-BASE carries (the AU employment carve-out covers market, non-market and mining labour only, §7.1.1). These are scoped as research-grade extensions (§8.5).

### 7.7 Summary of model properties

The IRFs above establish the properties of the production VAR trending-`dl` model. (1) **Monetary transmission is moderate, central-timing, and money-neutral**: a 100bp tightening troughs at $\ln Q\,-0.324\%$ and output gap $-0.329\%$ together at Q7–Q8 (the wealth/income consumption arc of §4.5 plus the corrected export-vs-FX leg of §5.4, and the 2026-06-22 ABS-data housing/consumption re-estimations, de-muted and pulled forward the prior $-0.35\%$@Q40 / $-0.081\%$@Q4 profile), with the AUD appreciating $-0.55\%$ @Q5, a near-flat CPI response ($-0.024\%$/q, the AU flat Phillips), a small 10-year-yield move ($-0.018\%$/q), and the output gap reverting within the window and the real level over several hundred quarters — a lower-edge member of the RBA suite (§7.2.3) with a distinctive small-FX, wealth/income-driven, low-pass-through profile. (2) **All six shocks are production-grade**: the full non-monetary gate passes 10/10 after the path-B cure and the three sectoral-mapping fixes, so the government, commodity, foreign-demand, cost-push and term-premium responses are presented results, not diagnostics (§7.5). (3) **The expectation-regime comparison is itself a result**: the live taxonomy is three regimes (VAR / full MCE / HYBRID), full MCE is *bounded and gate-passing* after two ECB-(RE)BASE-diagnosed fixes (D1/D2), and the regime ordering is **VAR $<$ full MCE $\lesssim$ HYBRID** (VAR $-0.329\%$, full MCE $-0.465\%$, HYBRID $-0.482\%$): both forward regimes amplify the response, HYBRID's financial-market jumpers most, while full MCE's *additional* real-side forward-smoothing only partly offsets that amplification, leaving full MCE deeper than the backward VAR but just shy of HYBRID; the production model nonetheless stays VAR, the ECB-BASE default (§7.3). (4) **The CPI channel is restored and exchange-rate pass-through is permanent, real-neutral, and asymmetric** (border 0.57–0.81, consumer 0.15, VA 0.025; §7.4) — the *monetary* FX channel is modest ($-0.55\%$). (5) **The model carries an explicit balanced-growth levels steady state** as offline great ratios over the five-way GVA partition (§7.1.1), with the capital-share wedge and the offline-levels divergence from ECB-BASE disclosed in §7.6. Every magnitude traces to the live model under its production VAR default and to a committed artifact.




## 8. Conclusion

This paper has presented AU-PAC, a semi-structural macroeconomic model for Australia adapted from the FR-BDF framework (Lemoine et al. 2019, wp736; Dubois et al. 2026, wp1044). The model combines Polynomial Adjustment Costs with explicit expectations from an enriched satellite VAR. Relative to earlier single-sector versions of this paper, the production model carries **four** structural generations: a **five-way industry split** that partitions gross value added into mining, non-mining market, non-market (health/education/government), ownership-of-dwellings and agriculture potential-output branches (§4.1–§4.2), with a genuinely nonlinear CES aggregator on the non-mining market branch; an **FR-BDF pricing port** that re-specifies all eight deflators as two-step Engle–Granger error-correction equations onto FX-bearing price *levels* (§4.9); a **rebuild that aligns the expectation architecture with ECB-BASE / ECB-MC**, re-specifying the behavioural blocks to error-correct toward trending (`dl`) targets and switching the production model's expectations from forward-looking jumpers to a VAR companion; and — the generation this draft foregrounds — a **wealth/income $\to$ consumption arc** that gives the household block the full ECB-MC income-and-wealth structure (an OCOR wealth-anchored cointegrating target, three income sources, and a stock-flow-consistent saving $\to$ wealth loop; §4.5), together with the **`b3_x` export-elasticity fix** that repairs two sign bugs and de-mutes monetary transmission (§4.6). The current model has **373 declared endogenous variables (418 with Dynare auxiliaries), 80 exogenous shocks, and 553 parameters**; in its production VAR configuration it is purely backward, with a bounded linearised transition ($\max|\mathrm{eig}(T)| = 1.0$, unit roots for the I(1) levels, no explosive mode), $\max|\text{steady-state}| = 0$, and long-run money neutrality (`lambda_hyst` $= 0$).

**The headline story has four parts.** First, the ECB-BASE rebuild makes the model's monetary transmission *moderate and slow* and establishes the expectation-regime verdict, now collapsed to exactly **three compile-time regimes** (VAR, full-MCE, HYBRID): full model-consistent expectations are *bounded and gate-passing* after two ECB-(RE)BASE-diagnosed fixes, and the forward financial jumpers *deepen* the response *relative to* VAR rather than dampening it; the production model nonetheless stays VAR, the ECB-BASE default. Second, the supply-side disaggregation routes shocks through the right sectors and keeps the commodity diagnosis coherent. Third, the pricing port *repairs* the previously broken exchange-rate pass-through. Fourth — the new generation — the wealth/income consumption arc gives the household block a genuine long-run wealth-anchored marginal propensity to consume and a stock-flow-consistent saving channel, while the `b3_x` export fix restores the correct sign of the FX $\to$ exports and commodity $\to$ GDP channels. The four are complementary: the rebuild governs *how expectations are formed*, the split governs *which sectors a shock reaches*, the pricing port governs *how it reaches nominal prices*, and the consumption arc governs *how income and balance-sheet wealth reach household demand*.

### 8.1 The ECB-BASE rebuild: a VAR trending-`dl` production model, and the three-regime verdict

The rebuild's central choice is the expectation regime. On a trending-`dl` core the model now supports exactly **three** compile-time regimes (§2.2, §7.3), selected by a single `-DREGIME=N` switch — **0 = VAR** backward (the production default, purely backward, $\max|\mathrm{eig}(T)|=1.0$), **1 = full-MCE** (all present-value objects forward), and **2 = HYBRID** (financial-markets-only forward: the $i$, UIP and long-rate jumpers, with the real side and PAC blocks left on the VAR companion; $n_{exp}=3$, $\max|\mathrm{eig}|=1.086982$). Their comparison is a result in itself — and one that *overturns* an earlier verdict. An early diagnosis held full model-consistent expectations to be intrinsically catastrophic ($s^{gap}\approx-99\%$); that framing is now **retired**. The blow-up was two specific divergences from the ECB-(RE)BASE design (ECB WP 2965) — an un-normalised forward-UIP cumulant (D2) and an explicit real-rate Euler channel in consumption (D1, $\alpha_{c,r}$ since demoted to 0). Removing both renders **full MCE bounded, determinate and gate-passing** ($\hat y^{au}\,-0.465\%$ at Q6, $s^{gap}\approx-2.6\%$). The HYBRID regime — the usable forward configuration — is similarly bounded and gate-passing ($\hat y^{au}\,-0.482\%$ at Q8). The expectation comparison gives a **monotonic** ordering, VAR $<$ full MCE $\lesssim$ HYBRID (VAR $-0.329\%$, full MCE $-0.465\%$, HYBRID $-0.482\%$): the forward financial-market jumpers **amplify** the response through the FX/rate channels — unopposed in HYBRID, which is the deepest — while full MCE *additionally* makes the real side forward, and that real-side forward-smoothing only *partly* offsets the financial amplification, leaving full MCE just shy of HYBRID but still deeper than the backward VAR. So forward expectations amplify on net: the financial channel dominates the real-side smoothing — in contrast to FR-BDF, where the real-side dampening is strong enough to pull full MCE *below* the VAR (§7.3). The production model nonetheless stays the **VAR** regime, byte-identically — the ECB-BASE documented default — with the bounded full-MCE and HYBRID results sitting alongside it.

Under it, a 100 basis-point annualised cash-rate tightening produces a real-GDP ($\ln Q$) trough of **$-0.270\%$ at Q8** (output-gap trough $-0.272\%$ at Q8; the FR-BDF anchor continues to pin the consumption channel specifically; `extract_regime_irfs.m`), with the AUD appreciating ($s^{gap}\,-0.38\%$ at Q2), a near-flat CPI response ($\pi_{au}\,-0.011$ %/q, the flat Australian Phillips curve), and a negligible 10-year-yield move ($-0.016$ %/q — a transitory short shock barely shifts the 10-year under the expectations hypothesis). The long run is money-neutral: the cyclical and inflation variables revert by Q200 and the real levels over several hundred quarters, with no permanent shift (§7.1.2). This sits in the **middle-to-conservative end of the RBA model suite** (Mulqueeney, Ballantyne and Hambur 2025), now nearer MARTIN/DINGO on depth than the earlier draft, alongside Murphy's $-0.30\%$ (§7.2.3). The profile, not the magnitude, is what is distinctive: a trough that is moderate in depth but pulled *early* relative to the earlier draft (Q8, after the wealth/income arc and the `b3_x` export fix de-muted the real-side transmission), a small FX channel ($s^{gap}\,-0.38\%$, against MARTIN/DINGO attributing a quarter to two-thirds of the GDP response to the exchange rate), and a small inflation response at the low end of the suite — the flat Australian Phillips curve. The transmission is structural: the path-B stationary output-gap AR ($\rho_{ynm}=0.30$) replaced the free demand accumulator that had previously resonated, the surviving dampening features (rate-insensitive mining $\sigma_{ibm}=0$, acyclical public/dwellings potential, the P3.2 capital fix) remain in place, and the 2026-06 dimensional-honesty pass removed the accidental $\times25$/$\times100$ couplings the deeper earlier troughs had ridden (§9.6); the `b3_x` export-elasticity fix then de-muted the real side from $-0.257\%$ to $-0.272\%$ in production (and $\approx-0.30\%$ to $-0.428\%$ in HYBRID; §4.6). We characterise the result honestly as **moderate and conservative** (§7.6): determinate, money-neutral, gate-validated, and a credible central member of the comparison literature with a distinctive low-pass-through profile. The same path-B re-specification, together with three sectoral-mapping fixes, also brings the model's demand, fiscal, foreign-demand, cost-push, commodity and term-premium responses to production grade — the full non-monetary stability gate now passes 10 of 10 (§7.5).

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

The asymmetry is the finding: **border ERPT is fast and near-complete** (energy 0.805, export 0.688, import 0.571), and pass-through is genuinely low **only at the consumer level** (0.151) and on **domestic value added** (0.025). The two low numbers are mechanical consequences of two AU-validated structural shares — the $\omega_{pc} = 0.23$ import weight in the consumption deflator (validated at a free Step-1 estimate of 0.20 on AU data, §4.9.5) and the very slow real-RER ECM speed $\theta_{rer} = 0.0067$ on a domestic-content aggregate. This resolves the "FX$\to$CPI $\approx 0$" diagnosis that motivated the entire port: that finding was always a *downstream-of-the-border* phenomenon, not a property of the border itself. With the consumer channel restored to 0.15, the ERPT machinery is restored — the *permanent* FX shock passes through to prices (§7.4, the dead $-0.003\%$ flow replaced by genuine FX-bearing ECMs) — the single largest qualitative improvement the port delivers; the *monetary* CPI response itself stays small ($\pi_{au}\,-0.011$ %/q; §7.2) under the still-flat AU Phillips and moderate output gap, the headline IRF. The table is real-neutral: under the permanent FX shock $\ln Q$, $s^{gap}$ and $\hat y_{au}$ all revert to $\approx 0$ at Q200, so only nominal levels move permanently.

### 8.3 The Australian commodity channel is coherent but genuinely weak

The commodity channel is now a **production-grade IRF**, and the 2026-06 dimensional-honesty pass has **reinforced** this paper's standing verdict rather than weakened it (`COUPLING_RESCALE_DECISION_2026-06-11.md`). With the non-monetary stability gate passing 10 of 10 and the mining real block fraction-internal, a 10% commodity-price boom is a **slow, modest, correctly-signed capacity–export cycle**: the output gap is modestly positive early ($+0.231\%$ @Q4) and peaks at ${\approx}+0.27\%$ @Q21, inflationary on impact ($\pi_{au}\,+0.107$ %/q through the estimated ABS-6401 component legs, $\pi_Q$ through the estimated bulk-EPI pass-through), with a modest capex impulse ($\Delta\ln I^B\,+0.46\%$ @Q2) and the AUD appreciating ($s^{gap}\,-5.47\%$ @Q4, the ratified total). Critically, the corrected `b3_x` export elasticity ($+0.10$, §4.6) means the boom no longer wrong-signs into a GDP *contraction* — the commodity IRF is now unambiguously expansionary, which it was not before the fix. This supersedes *three* earlier profiles: the pre-audit single-sector contraction ($\ln Q\,-0.441\%$ @Q13, the phantom resource-export drag), the stale hybrid profile ($\ln Q\,+0.14\%$, $s^{gap}\,-2.88\%$), and — the 2026-06 finding — the intermediate **double-lobed profile** ($-1.04\%$ @Q3 dip, $+0.88\%$ @Q16 lobe), which the coupling-rescale forensics showed was substantially a **×100 units artifact**: the percent-internal mining block leaked its scale raw through the resource-export level, the capex import content, and the employment legs, two wrongs producing one plausible-looking picture. The honest answer is that ToT *cycles* have modest real effects — the famous 2003–13 boom was a trend/level phenomenon that the stationary-gap architecture deliberately does not carry — consistent with the industry-split audit's original "honest commodity IRF ${\approx}+0.18\%$ fading" finding before the seams re-inflated it. The AUD appreciation is carried by the commodity-currency channel ($s^{gap}_t \mathrel{-}= \beta_{s,tot}\,pcom^{gap}_t$, identified at OLS $0.0624$ on the world US-dollar commodity price, `results_rer_commodity.txt`; conditioned at $\beta_{s,tot}=0.0003$ to hold the ratified total under the estimated CPI legs, §4.10.4) with the UIP loading restored ($\alpha_{s,uip}=0.15$).

The peak GDP response is capacity-driven and late (Q21), and the household-demand channels remain genuinely weak — the boom lifts output mainly through mining capacity and exports rather than through household real income, which is the one place AU-PAC deliberately diverges from representative-agent AU DSGEs (Gibbs–Hambur–Nodari, RDP 2018-04; Rees–Smith–Hall, RDP 2015-07). If a larger commodity IRF is wanted, it must come from estimated structural channels at honest units (a capacity→export volume ramp, trend carve-ins), not from the ×100 accident (§8.5). The weak household leg is an Australian fact, not a modelling error: the chain a boom needs to lift domestic demand is broken at three independently-estimated joints. The **household terms-of-trade income channel is dead** ($\lambda_{toti} = 0$, t$=-0.50$ in matched form; mining is ${\sim}80\%$ foreign-owned and import-heavy in its capex, so the windfall leaks abroad). The **fiscal windfall is not recycled procyclically** (the corporate-income-tax revenue gap rises with the commodity gap, $+0.24$ t$=3.8$, but government spending does not respond, t$=-1.31$ wrong-signed). And **consumer-level FX pass-through is low** (the 0.15 of §8.2), so even the restored border ERPT reaches household real income only partially. Representative-agent DSGEs route the boom through a domestic resource owner and meaningful consumer pass-through; AU-PAC carries the weak household transmission correctly, while the capacity and capex legs deliver the expansionary headline.

### 8.4 Findings carried over from the single-sector draft

The following estimation results survive all three structural generations, numerically updated where the production model changed.

1. **The wp1044 PAC framework validates on Australian data for four of five behavioural blocks.** A wp1044-faithful partial replication of all five PAC blocks (VA-price, employment, consumption, housing investment, business investment) was implemented via the iterative-OLS pipeline of §3.5. Four of five blocks pass the wp1044 structural restriction (coefficient $= +1$ on the discounted-sum PV terms) with R² in $[0.41, 0.86]$ and economically signed dynamics — consistent with AU and France sharing a common agent-objective architecture for those four blocks. Consumption is the closest cross-country match (ECM speed $\beta_0$ AU $= 0.23$ vs FR $= 0.29$); it is the only block where AU's ECM speed is not several times faster than France's, and it is also the block whose FR-BDF import weight $\omega_{pc} = 0.23$ the AU data directly validates (§4.5, §5.1–§5.2).

2. **AU business investment structurally rejects the wp1044 PAC restriction — at both the aggregate and non-mining levels.** Every strict-PAC variant of wp1044 Eq 46 delivers R² $\le 0.11$ on raw $\Delta\ln I^B$, and the free-PV variant returns a wrong-signed, oversized loading on the discounted output-growth sum (§5.3). The industry split tests the draft's old "mining-dominance" hypothesis directly by estimating the PAC equation on a genuine ex-mining series (audit fix #3, `results_business_inv_nm.txt`): the **non-mining block also rejects** strict PAC ($b_0 = 1.640$, t$=4.68$; wrong-signed user-cost spread $b_3 = -0.826$, t$=-0.57$; R² $= 0.18$). The conclusion is sharper than the single-sector draft could state — the rejection is *not* merely an artifact of bolting mining onto a services FOC. Both the aggregate and non-mining blocks therefore retain the wp1044 deep parameters ($\beta_0 = 0.096$, $\sigma_{CES} \approx 0.50$), borrowed from the better-identified French economy, with AU-specific dynamics entering through the surrounding model. The Bayesian estimation removes the business-investment parameters from `estimated_params` (calibrated, not estimated).

3. **The Australian wage Phillips curve is dominated by near-full CPI indexation.** The constrained estimate on the ABS Wage Price Index gives $\gamma_w = 0.866$ (CPI passthrough), $\lambda_w = 0.084$ (own-lag persistence), and a wage-slack slope $\kappa_w = 34.32$ (the significant OLS estimate $0.3432$, t$=-2.96$, restored to its correct units after a $\times100$ scale fix; under the sign convention $-\kappa_w \cdot pv_{u,gap}$, a positive structural Phillips slope), with the inflation-anchor weight collapsing to $1 - \lambda_w - \gamma_w = 0.05$ at a binding $\lambda_w + \gamma_w = 0.95$ constraint (`results_wage_phillips_constrained.txt`). The Fair Work Commission's institutional CPI indexation — award rates and award-floor enterprise agreements — anchors AU wage growth, so the dominant channel is contemporaneous CPI passthrough; labour-market slack now enters at its estimated strength (the slack channel *is* significant once the units mismatch that had muted it $\sim100\times$ is corrected), lifting the monetary CPI disinflation modestly from a near-dead $-0.001$ %/q to $-0.011$ %/q (§4.4).

4. **COVID dummies are essential for PAC estimation.** Without explicit treatment of the 2020Q2–Q3 outliers, two of five PAC equations (consumption and employment) produce wrong-signed AR(1) coefficients. Every block carries two-or-more COVID dummies; the inclusion is mechanical, and the dummy magnitudes are stable across specifications.

5. **A higher CES substitution elasticity dampens, not amplifies, the IRF.** The non-mining CES re-slice raised $\sigma_{nm}$ to **0.545** (t$=12.9$, estimated on a domestic, export-free deflator; the earlier 0.118 was a GDP-IPD artifact that injected mining export prices, audit fix #10, `results_ces_nm_deflator_retest.txt`). It is a genuinely nonlinear aggregator: the substitution elasticity bites in the non-mining market potential branch of the five-way split, not merely as a log-linear share. The peak responses fell modestly as a result: firms with higher input substitutability require smaller factor-price movements to clear a demand shortfall. The direction is well-known but often misread — higher CES elasticity dampens output responses when wage-price-spiral feedback ($\kappa_w$) is small, as it is in AU. This $\kappa_w$-small regime is also why the monetary disinflation is weak ($\pi_{au}\,-0.011$ %/q): the flat Australian Phillips curve transmits cash-rate changes to output and employment far more than to inflation.

### 8.5 Open extensions for future work

In priority order, beginning with the items the ECB-BASE rebuild leaves open:

1. **Refine the FX block's absolute magnitudes.** The cured monetary response is moderate and conservative in the RBA suite, and the wealth/income arc and `b3_x` fix have pulled the trough early (now Q8 for both real GDP and the output gap), so the earlier "distinctively late trough" concern is largely resolved. Two FX items remain: the **absolute magnitude of the ratified commodity appreciation** ($s^{gap}\,-5.47\%$ per 10% boom, held invariant through the $\beta_{s,tot}$ re-conditioning) remains on the high side relative to external AU DSGEs (${\sim}1.4\%$) and would benefit from a dedicated re-ratification against the post-upgrade CPI legs; and the **$s^{gap}$ unconditional variance** (sim/data std ratio ${\sim}4.2$, `check_moments.m`) is a disclosed property of the deliberately IRF-calibrated UIP couplings ($\alpha_{s,uip}=0.15$, $\alpha_{s,\pi}=0.05$, percent-class nominals in the fraction FX equation — verdict: not a units bug), flagged for any future re-litigation of the ratified FX spec. The new D2 NFA $\to$ FX competitiveness stabiliser ($\alpha_{s,nfa}=0.002$ on lagged `nfa_gdp`, §4.6) is calibrated and small; a dedicated identification of this loop is a candidate refinement. Neither is load-bearing: the full non-monetary stability gate already passes 10 of 10.

2. **Path B: the native model-consistent PAC adjustment (the exact Eq 27).** The MCE-PAC dampening result (§7.3.2) is built on a hand-rolled $m{=}1$ truncation of the Eq-27 forward recursion because Dynare's native `pac_expectation` operator with `pac_target_info` crashes the Dynare 7.0 preprocessor on the monolith (an upstream `optional<int>` assertion), since the PAC targets load the trending potential-output accumulator $\ln Q^N$ and are not yet clean I(1) components. Restructuring the targets so the operator accepts them — and thereby running the exact Eq 27 with a genuine difference-stationary (`dl`) target — is the immediate next step. It is expected to deepen the dampening by roughly half again and is the direct bridge to the project's stated ultimate goal, the ECB-MC trending-target kind-`dl` model. This subsumes the in-model-trending-levels gap below: both require the same belief-layer re-architecture.

3. **In-model trending levels and the self-employed sector.** AUSPAC's levels are reconstructed offline because the production model runs in deviation form and the native trending-target solve is upstream-blocked (the Dynare 7.0 preprocessor crash on $\ln Q^N$; §7.6). The `ll`$\to$`dd` conversion *infrastructure* is now built bit-identically through Phases 0–3 (de-drift parameters, per-component consumer hooks, reporting companions; §4.12), so the remaining gap is the live turn-on (item 4(ii)) rather than the scaffolding. Adding the omitted self-employed sector is the second structural-fidelity gap, requiring a re-architecture of the belief layer rather than a parameter change.

4. **The wealth / permanent-income channel is now built — what remains is the nominal P·Q migration and the in-model levels conversion, the live frontier.** The ECB-MC household income-and-wealth structure is now *live* (§4.5): the consumption block carries an OCOR wealth-anchored cointegrating target (housing plus financial-wealth composite, $a_{c,w}=0.05$, plus labour and transfer permanent-income legs $\beta_{cl}=0.03$, $\beta_{ct}=0.02$), three income sources (labour, transfer, property), and a stock-flow-consistent saving $\to$ financial-wealth loop ($s^H_{gap}\to$ `fwstock_gap`, $\omega_{sav}=0.10$), all estimated or anchored on the now-downloaded ABS 5206/5232 data. The NFA $\to$ consumption leg stays switched off ($\kappa_{nfa}=0$, AU-data-rejected and reversion-unsafe). The two remaining structural-fidelity frontiers are now: (i) the **nominal P·Q migration** — moving the aggregates off fixed expenditure shares onto endogenous nominal $P\cdot Q$ aggregation (the native first-class nominal aggregates $\ln Y^{EN}$, $\ln C^N$, $\ln I^{BN}$, $\ln I^{HN}$, $\ln G^N$, $\ln X^N$, $\ln M^N$ are already carried as a report-only overlay; the endogenous-share migration is the next step); and (ii) the **in-model trending-levels (dd) conversion** — the `ll`$\to$`dd` infrastructure is built bit-identically through Phases 0–3 but the conversion is not yet live (the production model stays in gap/deviation form).

5. **Resolve the capital-share wedge.** Reconcile the gross VA capital share ($\alpha_k=0.45$) with the net accumulation share ($0.232$) the two $K/Y$ closures imply (§7.6) — a re-calibration that cascades into the TFP and growth drifts and so warrants a coordinated supply-block pass.

6. **Strengthen the four new deflator cointegrations.** The Engle–Granger ADF residual tests on the four new two-step ECMs are borderline ($-1.5$ to $-2.8$ against the $-3.4$ threshold), because the ${\sim}55$-year foreign-price trend means the long-run cointegrating weights cannot be cleanly separated from the data, and are therefore FR-BDF-anchored. The ECM *speeds* and *short-run* pass-throughs are AU-estimated and strongly significant (import $b_{sr} = 0.55$ at t$=-15$; export $b_{sr} = 0.56$ at t$=27$); the long-run weights are imposed. Longer or instrumented identification of the cointegrating vectors would let AU data carry the weights.

7. **Commodity sub-indices and a genuine oil price (T3.2).** The symmetric-CPI refinement flagged in earlier drafts is **done** (the 2026-06 CPI-rides-piQ closure, §4.9.9: household CPI legs read the domestic deflator $\pi^{Q,dom}$, the component pass-throughs are estimated on ABS 6401, and the boom's on-impact CPI is the moderate $+0.107$ %/q). What remains is its data prerequisite for *scenarios*: the model has **no separate oil price** ($p^{oil,usd}$ accumulates the broad `dln_pcom`), so the energy CPI leg proxies petrol with a bulk-ores-heavy index ($\delta_{energy,pcom}$ $t=1.85$ only). Reporting-only bulk/LNG/oil/rural sub-indices (never splitting the live index — belief states and seam surface) would sharpen the energy leg, the T0.1 revenue split (royalties are bulk-heavy), and scenario construction.

8. **Trend channels for commodity booms, and the remaining commodity-income identification.** The honest stationary-gap commodity cycle is modest ($+0.27\%$, §8.3) *by architecture*: the 2003–13 mega-boom was a trend/level phenomenon the HP-detrended mining ECM deliberately excludes. Carrying boom-scale effects would require **estimated trend carve-ins** (a capacity→export volume ramp, a trend investment leg) at honest units — deferred as a research-grade extension, not a parameter change. Relatedly, the $\lambda_{toti} = 0$ result is load-bearing for the weak-household-channel finding and an honest AU estimate (t$=-0.50$); the robust answer to reviewer pressure is sharper identification of the foreign-ownership and fiscal-recycling channels — the T0.1/T0.2 satellites are the first wiring, with the royalty leg ($\chi_{roy}$, ABS 5512) and the foreign-ownership share ($\phi_{fo}$, ABS 5302/5352) still calibrated pending data downloads — not calibrating $\lambda_{toti}$ upward.

9. **Full wp1044 fidelity in the four fitting blocks**: add the wp1044 Phillips Eq 18 and Okun Eq 19 auxiliary equations as separate AR(1) states, replace the AU VAR(1) belief companion with a Bayesian Minnesota-prior VAR(p), and lift the four-block R² toward wp1044's 0.61–0.95 range.

10. **Complete the FR-BDF 2026 financial-block extensions.** The Dees et al. (2022) NFC financial accelerator is carried as a leverage-based spread accelerator ($\kappa^{LB}_{lev} = 0.012$, $\kappa^{BBB}_{lev} = 0.019$); the Bové et al. (2020)-style household debt-service block is now **built** (the T1.2 endogenous DSR, §4.10.7 — rate-driven, RBA-E2-consistent), with its remaining weak leg the estimated consumption loading $\alpha_{DSR}$ ($t=-0.4$): sharper identification of the DSR→consumption margin (e.g. on payment-level microdata moments) is the open half.

11. **Policy look-through regime for commodity inflation (T3.1).** A paired compile-time `-DREGIME`-style configuration in which the Taylor rule reads a commodity-pass-through-stripped inflation concept, $\pi^{au,xres} = \pi^{au} - w_{pass}(\Delta\ln pcom + \Delta e)$, would let the RBA "look through" ToT-driven headline inflation — the lever the industry-split audit flagged for lifting the boom's early policy/RER drag. Belief-synchronisation requires it be a `-D` configuration, not a live parameter.

12. **Channel-decomposition exercise** of the type Mulqueeney et al. (2025) report for MARTIN and DINGO, turning off each transmission channel (exchange rate, asset prices/wealth, savings/investment, cash flow) in turn to isolate its contribution to the overall response — newly worthwhile now that both the cash-flow chain (cash-anchored $i^{LH}$ → endogenous DSR) and the asset-price/wealth chain (the OCOR wealth-anchored consumption target and the SFC saving $\to$ wealth loop, §4.5) are structural. A house-price boom now flows wealth $\to$ consumption $\to$ output ($\hat y^{au}\,+0.059\%$), and a labour-income boom raises saving and hence financial wealth ($+0.076\%$), so the wealth and income legs are now live channels to decompose rather than absent ones.

---




## 9. Australia-Specific Features

AU-PAC departs from the FR-BDF template in six ways that reflect genuine features of the Australian economy rather than estimation convenience: a five-way industry partition built around a net-commodity-exporting supply side, variable-rate mortgage transmission, an exchange-rate pass-through (ERPT) deflator system, a commodity-currency channel in the real-exchange-rate equation, an endogenous RBA policy rule, and the US as the foreign bloc. The first four are the substantive market-structure innovations; the last two are closures that AU shares with most open-economy DSGEs. The model is no longer single- or two-sector: aggregate GDP is now a value-added-weighted sum across mining, non-mining market, non-market (health/education/government), ownership of dwellings, and agriculture, with a gap-as-residual (F2) closure $\hat y^{au}_t = \ln Q_t - \ln Q^N_t$ (§9.0 below). The FR-BDF two-step ERPT deflator system and the commodity-currency term are documented here in full; the deflator architecture is described at its primary location in §4.9, and this section collects the Australia-specific implications.

### 9.0 The five-way industry partition and the gap-as-residual closure

AU-PAC's supply side is partitioned into five value-added blocks whose nominal weights sum to one, reflecting the distinctive composition of a net-commodity-exporting economy. The weights (AU-estimated/I-O-bridged) are mining $w^{QN}_m = 0.1180$, non-mining market (ex-agriculture) $w^{QN}_{nm} = 0.5830$, non-market public services (public administration, education, health) $w^{QN}_{nmk} = 0.1849$, ownership of dwellings $w^{QN}_{dw} = 0.0928$, and agriculture (forestry and fishing, ANZSIC A) $w^{QN}_{ag} = 0.0213$ (nominal I-O cross-check 0.0217; employment carve $\textit{share}_{n,ag} = 0.026$). Agriculture was carved out of the non-mining-market block (which previously read $0.604$), so that weather-driven farm shocks no longer move the market-sector employment trend.

The aggregate is a genuine value-added sum, $\ln Q$ reconstructed to floating-point identity from the five blocks. The non-mining-market potential is a *genuine nonlinear* CES aggregator (the substitution elasticity $\sigma_{nm} = 0.545$, $t = 12.9$, bites in the aggregator rather than being linearised away), with the non-mining gap a stationary AR process ($\rho_{ynm} = 0.30$) that error-corrects to potential through a trend-cointegration term ($\theta_{dem} = 0.05$). The realised aggregate output gap is the **residual** of the F2 gap-as-residual flip, $\hat y^{au}_t = \ln Q_t - \ln Q^N_t$ — a production/demand hybrid in which the gap is a residual, not an accumulator — and the wage-Phillips slack slope is $\kappa_w = 34.32$ (the $\times 100$ units-corrected counterpart of the significant OLS slope $0.3432$, $t = -2.96$, applied against the fraction-class slack object). Mining (§9.3), non-market public services (driven by the own-production government loading $\theta_{g,nmk} = 0.7551$, §9.6), dwellings (the production-of-rent quasi-industry, §9.1), and agriculture together make the sectoral picture complete.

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

$$\beta_{s,tot} = 0.0003,$$

regressing the real-AUD gap on the model's `pcom_gap` (the World series `GRCPAIUSD` is used rather than the AUD-denominated index, which embeds the exchange rate and gives a spurious negative sign; the cointegrating-levels and HP-gap variants give $+0.107$ ($t = 6.7$) and $+0.22$ ($t = 5.9$) respectively). The estimated loading is re-balanced from the raw $0.0624$ to $\beta_{s,tot} = 0.0003$ once the UIP channel is restored ($\alpha_{s,uip} = 0.15$), so that the direct terms-of-trade term no longer double-counts the monetary-reaction appreciation. The term enters as $\hat{s}_t \mathrel{-}= \beta_{s,tot}\,\widehat{pcom}_t$ (with $\hat{s}$ up denoting depreciation), so a boom appreciates the AUD. With this channel a 10% commodity-price boom appreciates the real exchange rate by $-5.47\%$ at Q4, which splits into a monetary-reaction (UIP) part and the direct terms-of-trade part. The magnitude is on the high side relative to representative-agent AU-DSGE comparators ($\approx -1.4\%$); this is disclosed as a deliberate commodity-exporter feature, downstream of the strong commodity$\to$inflation$\to$RBA pass-through, and the loading $\beta_{s,tot}$ is held at its working value rather than pinned to the data point.

The macroeconomic implication is a mildly expansionary, capacity-driven commodity transmission, and this is now a production-grade result: the full non-monetary gate passes 10/10, so the commodity IRF is presented model output, not a hybrid carry-over or a structural diagnosis (§7.5). A 10% commodity-price boom raises the output gap to $+0.2308\%$ at Q4 and then to a late, capacity-driven peak of $\approx +0.27\%$ at Q21 as mining investment builds (with no early contraction), and is inflationary on impact ($\pi^{au}\;+0.107\%$/q at Q1), with the AUD appreciating ($-5.47\%$ at Q4). Although the aggregate GDP response is now expansionary, the transmission to *households* remains weaker than the textbook terms-of-trade story would imply, and three estimated facts explain why: (i) the household terms-of-trade income channel is empirically dead, $\lambda_{toti} = 0.0$ ($t = -0.50$, matched form), consistent with mining being roughly 80% foreign-owned and import-heavy in its capital expenditure, so that the windfall leaks abroad; (ii) consumer-level ERPT is low (0.15, above), so the AUD appreciation barely lowers consumer prices and so produces little real-income gain; and (iii) the fiscal windfall is not recycled procyclically (the corporate-tax-revenue gap loads on the commodity gap at $+0.24$, $t = 3.8$, but discretionary government spending does not, $t = -1.1$, wrong-signed). This Australia-specific muting of the *household* channel is a substantive result, not a residual error. The model therefore carries an asymmetry worth flagging: commodity-price rises pass through to headline CPI strongly via the food and energy sub-indices, while the offsetting FX appreciation does not, so a boom is simultaneously inflationary and expansionary chiefly through the mining-capacity (investment) channel rather than through household real income.

**The export-vs-FX correction and the NFA competitiveness stabiliser.** Two further Australia-specific fixes complete the external block. First, the short-run export response to the real exchange rate, $b^{sr}_x$, was corrected from the AU point estimate $-0.3610$ (wrong-signed and insignificant) to the wp1044 theory value $+0.10$. The wrong-signed estimate had produced two sign bugs — a depreciation that made exports *fall*, and a commodity boom that made GDP *contract* — and had inflated the NFA response to a monetary shock four-to-five-fold. Imposing the theory sign (consistent with the sibling import and FX equations) restores a correctly-signed competitiveness channel and de-mutes monetary transmission (production output gap $-0.2568 \to -0.2718\%$; HYBRID $-0.30 \to -0.43\%$; §9.4 below). The remaining export coefficients are $b^0_x = 0.3632$ (SA-OLS cyclical reversion, $t = -4.4$), $b^1_x = 0.0923$, $b^2_x = 0.0220$, and a calibrated real-exchange-rate elasticity $\gamma_x = 0.4$ (the level elasticity is not separately identified on AU data). Second, a small FEER-anchored competitiveness stabiliser ties net foreign assets back to the exchange rate: $\hat{s}_t \mathrel{-}= \alpha_{s,nfa}\,\textit{nfa\_gdp}_{t-1}$ with $\alpha_{s,nfa} = 0.002$ (calibrated), so that a rise in NFA appreciates the AUD, lowers exports, and closes the external loop (the ECB-MC `DE_NFAN` channel). The complementary leg — net foreign assets feeding *consumption* — remains switched off ($\kappa_{nfa} = 0$ permanently), as that channel is rejected on Australian data and is not reversion-safe in the stationary-gap architecture.

This calibration was reached after testing three structural levers drawn from the peer AU models models as hypotheses on Australian data rather than imposing them. Rate-sensitive mining investment (the PEER-B Tobin's-q lever) was rejected — mining capital expenditure is insensitive to both the policy rate and the real long rate ($\sigma_{ibm} = 0$). A separate resource-export real-exchange-rate elasticity was not warranted (Australian resource volumes are price-taking and capacity-bound). Decreasing returns to mining capital were implemented the PEER-A way: PEER-A has no fixed factor (only PEER-B does), so the mining capital elasticity was estimated jointly with labour and set to $\kappa_{qk,m} = 0.51$ (down from 1.0), with a capital-augmenting productivity term in the capacity ratchet.

### 9.4 Endogenous monetary policy

AU-PAC's short rate is set endogenously by an RBA Taylor rule responding to AU inflation and the output gap. This closes a policy feedback loop — demand shock → output gap → Taylor rule → interest rate → demand components → output gap — producing endogenous stabilisation. The estimated rule has inertia $\lambda_i = 0.958$, an inflation weight $\alpha_i = 0.300$, and an output weight $\beta_i = 0.084$. Under the corrected export channel (§9.3) a 100 bp tightening lowers the output gap by $-0.2718\%$ at Q8 (production VAR, REGIME=0) — deeper and earlier than the prior draft's $-0.081\%$ at Q4 — with real GDP $\ln Q$ at $-0.2696\%$ at Q8 and the real exchange rate $\hat{s}$ at $-0.3832\%$ at Q2; the forward-financial HYBRID regime (REGIME=2) is deeper still ($-0.4278\%$ on the gap). Long-run monetary neutrality holds throughout: under the same tightening all real and nominal levels revert to ≈ 0 (the output gap has effectively returned by Q81 and the real level reverts slowly thereafter), and the same neutrality is preserved under the permanent-FX experiment of the deflator system above (the FX accumulators are orthogonal to the policy shock).

### 9.5 US as foreign bloc

The US enters as the foreign bloc in the Expectation Satellite (E-SAT). The AU–US demand spillover ($\delta = 0.20$) captures the trade and financial channel linking US conditions to Australia, with the US output gap following an estimated AR(1) process ($\lambda_{q,us} = 0.806$) and US inflation a stationary process ($\lambda_{\pi,us} = 0.653$); the latter influences Australian import prices and exchange-rate dynamics through the deflator and UIP blocks.

---


### 9.6 The industry-blocks upgrade and the dimensional-honesty pass (2026-06)

After the body of this paper was drafted, a series of user-ratified work packages substantially upgraded the Australia-specific blocks, carved the supply side into the five-way partition of §9.0, wired the wealth/income→consumption arc, and closed the model's remaining cross-class units seams (full provenance: `INDUSTRY_BLOCKS_AUDIT_AND_ROADMAP_2026-06-11.md`, `COUPLING_RESCALE_DECISION_2026-06-11.md`, plus the 2026-06-18/19 wealth-income-consumption plan and layer-scoping docs; every coefficient below is AU-estimated unless marked calibrated, with its estimator registered in the port-regression harness). These changes grew the model from 259 declared endogenous variables / 69 shocks / 479 parameters to **373 declared endogenous variables (418 with auxiliaries) / 80 shocks / 553 parameters**, and collapsed the expectation taxonomy from four compile-time configurations to exactly **three** regimes selected by `-DREGIME=N`: VAR backward (REGIME=0, production; max$|$eig$(T)|=1.000000$), full-MCE (REGIME=1, *bounded* and gate-passing — the earlier "full MCE is intrinsically catastrophic / $-99\%$" framing is retired), and HYBRID (REGIME=2, financial-markets-only forward jumpers; $n_{exp}=3$, max$|$eig$|=1.086982$).

**New transmission content.** The resource-fiscal channel (the estimated CIT windfall $\chi=0.24$, $t=3.8$, finally wired, plus a royalty leg) and a GNI/primary-income leg ($\phi_{fo}\approx0.7$ of mining profits accrue offshore) make commodity scenarios fiscally and externally honest. The household cash-flow channel is structurally live: the mortgage rate is 88% cash-anchored (was 10y-only), and the debt-service ratio is endogenous ($\rho=0.29$, long-run slope $=4\times$ debt-to-income $=1.48$, exactly the RBA E2 ratio). Housing gained a population-pressure state (`hd_gap`; the house-price leg $+0.85$, $t=2.2$, is the only leg the data accepts — rent and utilisation legs are wrong-signed and rejected), a price-to-cost Tobin's $q$, and estimated adaptive capital gains ($+0.55$, $t=2.5$, bracketing the ECB-MC 0.4 prior). Rents enter CPI at the 6.5% basket weight. Mining capacity now builds over a distributed 4−16q time-to-build (mean 7.8q); the commodity-price law carries China as the world-demand driver ($+1.00$, $t=3.2$); the ToT-gap persistence is estimated (0.745, was calibrated 0.60); and the bulk export-price pass-through is estimated at 1.22 ($t=21$) with no contract lag (the DSGE-AUS ½−½ prior is not supported). The care-economy (NDIS) trend and public/mining wage satellites complete the sectoral picture.

**The wealth/income→consumption arc.** The single biggest structural addition since the drafting of this paper is a full household income-and-wealth block in gap space, mirroring the ECB-MC household accounts (the detailed coefficients and equations are in §4.5). Three income sources now feed consumption — labour (`wt_H_real_gap`, $\rho=0.50$), transfers (`tr_H_real_gap`), and property income (`prop_H_real_gap`, ABS 5206 = ECB `DE_HH_DINP`; $\rho_{prop}=0.644$, $t=7.2$, with a significant house-price/rent valuation loading $\alpha_{prop,ph}=0.256$, $t=3.0$) — each entering the short-run equation through a hand-to-mouth leg ($b_{HtM}=0.32$ labour, $b_{HtM,tr}=0.05$ transfer, $b_{HtM,pr}=0.05$ property). Crucially, *wealth* now enters the I(1) cointegrating *target* (the ECB `DE_HH_OCOR` form) rather than the short-run equation: the consumption target gains $a_{c,w}\,\textit{wealth\_gap}_{t-1} + \beta_{cl}\,\textit{wt\_H\_real\_gap}_{t-1} + \beta_{ct}\,\textit{tr\_H\_real\_gap}_{t-1}$ with $a_{c,w}=0.05$, $\beta_{cl}=0.03$, $\beta_{ct}=0.02$ ($\beta_{cp}=0.0$, the property leg dropped as wrong-signed on AU), giving households a genuine long-run cointegrating marginal propensity to consume out of wealth for the first time. The reduced-form short-run wealth term ($\alpha_{c,w}$) is correspondingly *retired* to zero — wealth lives in the target only, as in ECB-MC, so the two do not double-count — and the real-rate Euler term is demoted ($\alpha_{c,r}=0$). The wealth composite itself is housing plus financial wealth, $\textit{wealth\_gap}=\rho_w\,\textit{wealth\_gap}_{-1}+(1-\rho_w)(\kappa_{ph}\,ph^{gap}+\kappa_{fw}\,\textit{fwstock\_gap}+\kappa_{nfa}\,\textit{nfa\_gdp})$ with $\rho_w=0.90$, $\kappa_{ph}=1.00$, $\kappa_{fw}=0.50$, $\kappa_{nfa}=0$ (= ECB `TWR`=`FWN`+`HWN`; the NFA leg off, per §9.3). A stock-flow-consistent saving→wealth loop closes the accounting: the financial-wealth stock `fwstock_gap` ($\rho_{fw}=0.802$, $t=13.7$; rates lower it via valuations, $\alpha_{fw,i}=-0.675$, $t=-2.56$) accumulates a saving inflow $\omega_{sav}\,s^H_{t-1}$ ($\omega_{sav}=0.10$), where the household saving-rate gap $s^H_{gap}$ is the ECB `GSN`=`DIN`−`CON` identity (income gaps weighted $0.71/0.12/0.10$ labour/transfer/property, less a consumption share $0.88$). A house-price boom thus raises `wealth_gap` $+0.67\%$ → consumption $+0.18\%$ at Q8 → the output gap $+0.059\%$, all reverting; a financial-wealth boom raises consumption $+0.032\%$; and a labour-income boom feeds saving into financial wealth $+0.076\%$ (the SFC tie). This arc, together with the §9.3 export correction, is what de-mutes the real-side monetary transmission relative to the prior draft.

**Native nominal aggregates.** The model now carries first-class nominal expenditure aggregates as a report-only overlay — nominal GDP, consumption, business and housing investment, government, exports and imports ($\ln Y^{EN}$, $\ln C^N$, $\ln I^{BN}$, $\ln I^{HN}$, $\ln G^N$, $\ln X^N$, $\ln M^N$) plus a nominal trade balance — so that price×quantity outturns are available natively. The deeper nominal-P·Q migration to endogenous nominal shares is a separate, pending work package; the dd-levels machinery (trending I(1) levels carried alongside the stationary gaps) is likewise scaffolded bit-identically but not yet switched live (the production model remains in gap/deviation form).

**The dimensional-honesty pass.** The model's two-class units doctrine (fraction-class real gaps, percent-class nominals) left a set of accidental cross-class couplings in which percent-scale objects entered fraction-class equations at $\times25$−$\times100$ effective weight. Closing them, with user ratification at each step, traced a monetary-IRF lineage of $−0.35\% \to −0.18\%$ (FR-BDF consumption anchor) $\to −0.12\%$ (house-price rate forcing) $\to −0.081\%$ (housing investment target) on the output gap; the subsequent wealth/income consumption arc and the $b^{sr}_x$ export correction (§9.3) then *de-muted* the real-side transmission, deepening the production-VAR trough to its current $−0.329\%$ at Q8 and pulling it earlier. The same pass replaced the commodity-boom headline: the old double-lobed profile ($−1.0\%$ early dip, $+0.9\%$ capacity lobe) was substantially a $\times100$ export/import leak artifact, and the honest response is **$+0.27\%$ peaking around Q21 with no early contraction** — reinforcing §8.3: in a stationary-gap architecture, terms-of-trade *cycles* have modest real effects, and the famous 2003−13 boom magnitudes are trend-level phenomena that gap-space estimation deliberately excludes. Household CPI no longer reads mining export prices (a domestic ex-mining deflator $\pi^{Q,dom}$ serves the food, trimmed-mean, and consumption-deflator legs, with component pass-throughs estimated on ABS 6401 — the prior calibrations were 3−6$\times$ too hot), and the commodity-FX coupling was re-conditioned to hold the ratified $−5.4\%$ appreciation per 10% boom.

**Resulting fit.** At the honest commodity-shock variance (6.49%/q, the A$ ICP residual; the old 3.0 calibration understated it ~2$\times$), the simulated-vs-data std ratios are: output gap 1.41, consumption growth 1.71, business-investment growth 1.20, CPI inflation 1.10, wage inflation 0.62, cash rate 2.99, AUD 4.21 (the FX excess is a documented property of the ratified UIP specification, not a units error). Sections 7.3−7.5's IRF tables have been re-pinned to this vintage (the three-regime taxonomy of §9.6 replaces the earlier four-configuration / O2 presentation); note in particular the reversal relative to the prior draft's dampening narrative — the forward regimes are now *deeper* than VAR (HYBRID $-0.4278\%$ versus VAR $-0.2718\%$ on the monetary output gap), as the financial-market jumpers amplify rather than dampen.



## Appendix A: Complete Variable List

The production model declares **373 endogenous variables** (**418 including the 45 Dynare
auxiliary variables** generated for leads/lags), up from the 259 declared in the single-sector
working paper. The catalogue below documents the behavioural and identity core; the further
ECB-BASE rebuild additions (BGP-drift primitives, the de-drift level accumulators, the
trending I(1) `log_deflator` levels, the NFA-share recursion, and the regime shadow VAR) are
described in the new sub-sections A.16–A.18 and declared in the live `au_pac.mod`. The model is a
pure gap/deviation representation: `max|steady_state| = 0` and all gap variables have a zero
steady state. The nominal anchors (`ibar`, `pibar_au`, `pibar_us`, the financial rates, and the
demand deflators) are pinned to their calibrated steady-state targets ($i_{ss}$, $\pi^{ss}_{au}$,
$\pi^{ss}_{us}$, $tp_{ss}$, etc.) in the `steady_state_model` block; in deviation space all of
these enter the decision rule at zero. The trending I(1) levels (Section A.18) are declared via
Dynare `log_trend_var`/`log_deflator` and are detrended internally, so they enter the *detrended*
decision rule at their SS=0 deviation. We therefore report the steady-state *target* for the
level/anchor variables and "0" for every gap.

The blocks below follow the declaration order in `au_pac.mod`. Relative to the single-sector
working paper, the additions are: the **five-way** GVA potential partition (mining /
non-mining-market / non-market-public / dwellings / **agriculture**, the last carved from the
non-mining-market slice); the thin mining-supply core; the non-mining PAC clones; the FR-BDF
FX-bearing price-level accumulators; the split non-energy / energy import block; the
disaggregated CPI series; the **wealth/income → consumption arc** (the three household income
gaps, the financial-wealth stock, the wealth composite, and the saving-rate gap — Section A.13b);
the **native nominal aggregates** `ln_{YEN,CN,IBN,IHN,GN,XN,MN}` (Section A.17); and the **dd-levels
trending-I(1) infrastructure** carried alongside the gaps (Section A.18). The per-block counts
below tally the variables given their own table row; a further handful of identity and
deflator-level accumulators (e.g. `ln_QN_recon` and the consumption / import / investment
deflator-level accumulators) are described in the accompanying prose. With the new sub-sections,
all **373** declared variables (418 including auxiliaries) are accounted for.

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

### A.3 Supply block — aggregate and five-way potential partition (10 variables)

The GVA potential is now split **five ways**: mining / non-mining-market (ex-agriculture) /
non-market-public / dwellings / agriculture. The non-mining-market potential is a *genuine
nonlinear CES* aggregator (the elasticity $\sigma_{nm}=0.545$, $t=12.9$, bites in the
combination of capital and effective labour, not just a Cobb–Douglas log-sum).

| Variable | Description | SS value |
|----------|-------------|----------|
| dln_k | Aggregate capital-services growth | 0 |
| dln_k_nm | Non-mining capital-services growth (`= (dln_k - w_ib_m*dln_k_m)/(1 - w_ib_m)`) | 0 |
| dln_tfp | TFP growth | 0 |
| dln_y_star | Aggregate potential-output growth | 0 |
| dln_y_star_m | Mining potential-output growth (`= kappa_qk_m*(dln_k_m(-4) + dln_tfp)`) | 0 |
| dln_y_star_nm | Non-mining-market potential-output growth (nonlinear CES, $\sigma_{nm}=0.545$) | 0 |
| dln_y_star_nmk | Non-market (public) potential-output growth | 0 |
| dln_y_star_dw | Dwellings potential-output growth | 0 |
| dln_ulc | Unit-labour-cost growth | $\pi^{ss}_{au}$ |
| dln_prod | Labour-productivity growth | 0 |

### A.4 Potential-output levels and reconciliation (6 variables)

| Variable | Description | SS value |
|----------|-------------|----------|
| ln_QN | Aggregate potential-output log-level | 0 |
| ln_QN_m | Mining potential-output log-level | 0 |
| ln_QN_nm | Non-mining-market (ex-agriculture) potential-output log-level | 0 |
| ln_QN_nmk | Non-market (public) potential-output log-level | 0 |
| ln_QN_dw | Dwellings potential-output log-level | 0 |
| ln_QN_ag | Agriculture (farm) potential-output log-level | 0 |

The reconciliation identity `ln_QN_recon` $\equiv w_{qn,m}\,$`ln_QN_m`$+w_{qn,nm}\,$`ln_QN_nm`$+w_{qn,nmk}\,$`ln_QN_nmk`$+w_{qn,dw}\,$`ln_QN_dw`$+w_{qn,ag}\,$`ln_QN_ag` (one of the prose-described accumulators noted in the block preamble above) reproduces `ln_QN` to $\sim 10^{-13}$, with the **five-way** GVA potential weights $w_{qn,m}=0.1180$, $w_{qn,nm}=0.5830$ (non-mining-market ex-agriculture), $w_{qn,nmk}=0.1849$, $w_{qn,dw}=0.0928$, $w_{qn,ag}=0.0213$ (agriculture, I–O cross-check 0.0217). The aggregate gap is the F2 *gap-as-residual* `yhat_au` $=$ `ln_Q` $-$ `ln_QN` (a production/demand hybrid; the realized gap is a residual, not an accumulator).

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

### A.6 Aggregate-gap identity and sector gaps (7 variables)

| Variable | Description | SS value |
|----------|-------------|----------|
| yhat_nm | Non-mining-market output gap (stationary AR, $\rho_{ynm}=0.30$) | 0 |
| yhat_nmk_gap | Non-market output gap ($\equiv$ `yhat_nm`) | 0 |
| yhat_dw_gap | Dwellings output gap ($\equiv$ `yhat_nm`) | 0 |
| yhat_ag_gap | Agriculture (rainfall/weather) output gap, acyclical (GRAIN; driven by `eps_ag`) | 0 |
| yhat_E | Expenditure-side (GDP-E) gap accumulator (diagnostic) | 0 |
| sd_gap | GDP-E$-$GDP-P statistical-discrepancy gap (diagnostic) | 0 |
| yhat_dom | Domestic-demand gap | 0 |

The aggregate output gap is the F2 residual `yhat_au` $=$ `ln_Q` $-$ `ln_QN`, which equals
$w_{qn,m}\,$`q_m_gap`$+w_{qn,nm}\,$`yhat_nm`$+w_{qn,nmk}\,$`yhat_nmk_gap`$+w_{qn,dw}\,$`yhat_dw_gap`$+w_{qn,ag}\,$`yhat_ag_gap`, with `yhat_nmk_gap`$\equiv$`yhat_dw_gap`$\equiv$`yhat_nm` so the combined non-mining-market/non-market/dwellings coefficient is $0.5830+0.1849+0.0928=0.8607$, plus the mining weight $0.1180$ and the agriculture weight $0.0213$.
The non-mining-market gap is a stationary AR with $\rho_{ynm}=0.30$ and a trend-cointegration
error-correction loading $\theta_{dem}=0.05$ onto potential (so the residual cointegrates under
permanent trend shocks). The agriculture gap `yhat_ag_gap` is acyclical (a rainfall/weather
"GRAIN" innovation `eps_ag`) and feeds the aggregate only through its small VA weight.

### A.6b Agriculture (farm) industry and non-farm reconciliation (9 variables)

The farm sector (PEER-A style, $GAG=GAGU+GRAIN$) is carved out of the non-mining-market slice
with VA weight $w_{qn,ag}=0.0213$ and employment carve $\text{share\_n\_ag}=0.026$. Farm VA is a
supply potential (`GAGU` $=$ `ln_QN_ag`) plus the rainfall/weather gap (`GRAIN` $=$
`yhat_ag_gap`). The *non-farm* measures (aggregate minus farm) are read by the employment trend so
that farm weather does not move the labour-market trend (`dln_n_star_bar`/`dln_y_star_nm` read
`yhat_nonfarm`); `ln_Q_nonfarm`/`ln_N_nonfarm`/`dln_prod_nf` are report-only.

| Variable | Description | SS value |
|----------|-------------|----------|
| ln_Q_ag | Agriculture gross-VA log-level (`= ln_QN_ag + yhat_ag_gap`) | 0 |
| dln_Q_ag | Agriculture gross-VA growth | 0 |
| ln_N_ag | Agriculture employment log-level | 0 |
| ln_Q_nonfarm | Non-farm GVA log-level (report-only) | 0 |
| yhat_nonfarm | Non-farm output gap (LIVE; drives the employment trend) | 0 |
| ln_N_nonfarm | Non-farm employment log-level (`= ln_N - share_n_ag*ln_N_ag`) | 0 |
| dln_prod_nf | Non-farm labour-productivity growth (report-only, $=g_y-g_{pop}$) | 0 |

(`ln_QN_ag` and `yhat_ag_gap` are listed in A.4 and A.6 above.)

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
| s_gap | Real exchange-rate gap (UIP $\alpha_{s,uip}=0.15$, inflation-diff $\alpha_{s,\pi}=0.05$, ToT $\beta_{s,tot}=0.0003$, NFA stabiliser $\alpha_{s,nfa}=0.002$; $\rho_s=0.775$) | 0 |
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
`dln_m` / `pi_m` are composites of the two. The short-run export-vs-FX coefficient $b_{3,x}$ has
been corrected from the wrong-signed/insignificant AU estimate $-0.3610$ to the wp1044 theory
value $+0.10$; this repairs two sign bugs (a depreciation no longer makes exports *fall*, and a
commodity boom no longer makes GDP *contract*) and de-mutes monetary transmission. A small,
calibrated FX-competitiveness stabiliser $-\alpha_{s,nfa}\,$`nfa_gdp(-1)` ($\alpha_{s,nfa}=0.002$,
the ECB DE_NFAN NFA→FX→exports→NFA loop) enters `s_gap`; the NFA→consumption leg stays off
($\kappa_{nfa}=0$ permanently, AU-data-rejected).

| Variable | Description | SS value |
|----------|-------------|----------|
| dln_x | Export growth ($b_{0,x}=0.3632$, $b_{1,x}=0.0923$, $b_{2,x}=0.0220$; short-run FX leg $b_{3,x}=+0.10$) | 0 |
| ln_x_level | Log-exports level (accumulates `dln_x`) | 0 |
| ln_x_eq | Export LR equilibrium (`= beta_x*yhat_us + gamma_x*s_gap`, $\gamma_x=0.4$) | 0 |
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
| dln_g | Government-consumption-spending growth (level-EC to potential `g_hat`) | 0 |
| dln_ig | Government **investment** (GFCF) growth | 0 |
| ln_IG | Government-investment log-level (feeds public capital `ln_K_g` via PIM) | 0 |
| rw_gap | Real-wage-growth gap | 0 |
| dln_pop_bar | Demographic-trend gap (Round 5) | 0 |

Government is now behavioural: the consumption-spending process error-corrects to potential
(`g_hat`), public investment (`dln_ig`/`ln_IG`) drives the public-capital stock `ln_K_g`, and a
debt-stabilising transfer rule closes a report-only financing block ($\tau_*/b_*/w_*$). The
own-production loading of $G$ onto non-market VA growth is $\theta_{g,nmk}=0.7551$.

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
| BLR_hat | Bank-Lending-Rate nowcast injection (Round 8) | 0 |
| MAPI_hat, MAPU_hat | Mortgage Asset-Price Indicator / Underwriting nowcasts (Round 8) | 0 |

(The household labour-income gap `wt_H_real_gap` is now part of the wealth/income → consumption
arc and is documented with its companion income/wealth states in A.13b below.)

### A.13b Wealth/income → consumption arc (6 variables)

This block is the major new structural generation: the consumption block now carries the full
ECB-MC household income-and-wealth structure in gap space (a "lite" stock–flow-consistent loop).
Three income sources (labour, transfer, property) drive both the short-run hand-to-mouth
consumption legs and the household saving-rate gap; the saving inflow feeds a financial-wealth
stock; and a wealth composite (housing + financial) anchors the I(1) cointegrating consumption
*target* `c_hat` in an ECB **OCOR** form (wealth enters the target only — the old short-run wealth
loading `alpha_c_w` is retired, set to 0, to avoid double-counting).

| Variable | Description | SS value |
|----------|-------------|----------|
| wt_H_real_gap | Household real **labour-income** gap (ECB DE_HH labour leg; $\rho_{wtH}=0.50$, $\alpha_{wtH,y}=0.50$) | 0 |
| tr_H_real_gap | Household real **transfer-income** gap (PAYG/benefit leg) | 0 |
| prop_H_real_gap | Household real **property-income** gap (dividends + rent + net interest; ABS 5206 = ECB DE_HH_DINP; $\rho_{prop}=0.644$, $\alpha_{prop,ph}=0.256$) | 0 |
| fwstock_gap | Household **financial-wealth stock** gap (ABS 5232 equities/super; ECB DE_HH_FWN = revalued lag + saving inflow; $\rho_{fw}=0.802$, $\alpha_{fw,i}=-0.675$, $\omega_{sav}=0.10$) | 0 |
| wealth_gap | **Wealth composite** ($=\rho_w$`wealth_gap`$(-1)+(1-\rho_w)(\kappa_{ph}$`ph_gap`$+\kappa_{fw}$`fwstock_gap`$+\kappa_{nfa}$`nfa_gdp`$)$; ECB TWR=FWN+HWN; $\rho_w=0.90$, $\kappa_{ph}=1.00$, $\kappa_{fw}=0.50$, $\kappa_{nfa}=0$) | 0 |
| s_H_gap | Household **saving-rate** gap ($=\sum_i w_{sav,i}\,$income gap $- c_{share,sav}\,$`ln_c_level`; ECB GSN=DIN−CON; $w_{sav,L/T/P}=0.71/0.12/0.10$, $c_{share,sav}=0.88$) | 0 |

The arc closes the income → saving → wealth → consumption accounting tie: `s_H_gap` (income gaps
minus consumption) feeds the saving inflow $\omega_{sav}$ into `fwstock_gap`, which (revalued, and
together with housing `ph_gap`) forms `wealth_gap`, which anchors the consumption target `c_hat`
via the OCOR loadings $a_{c,w}=0.05$ (wealth), $\beta_{cl}=0.03$ (labour permanent-income),
$\beta_{ct}=0.02$ (transfer); the property leg $\beta_{cp}=0$ is dropped (wrong-signed on AU). In
the short run, three hand-to-mouth legs ($b_{HtM}=0.32$ labour, $b_{HtM,tr}=0.05$ transfer,
$b_{HtM,pr}=0.05$ property) load the income gaps directly. The NFA leg of the wealth composite is
off ($\kappa_{nfa}=0$, AU-data-rejected and reversion-unsafe), so the external/NFA →
consumption channel stays inactive. This is shipped as a documented belief seam (the realized law
loads the wealth/income gaps, but the belief companion VAR does not, so no PAC re-generation is
required).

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
| c_hat, ib_hat, ih_hat, n_hat | Auxiliary ECM targets (keyed on `yhat_nm`; `c_hat` is the I(1) consumption target, now extended with the OCOR wealth/income legs of A.13b — $\rho_{c,aux}=0.581$, $a_{c,w}=0.05$, $\beta_{cl}=0.03$, $\beta_{ct}=0.02$, $\beta_{cp}=0$) | 0 |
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

### A.16 Public capital, inventories, and NFA (4 variables)

| Variable | Description | SS value |
|----------|-------------|----------|
| dln_k_g | Public-capital-services growth (driven by govt investment `ln_IG`) | 0 |
| ln_K_g | Public-capital log-level (PIM; reporting leaf) | 0 |
| iv_stock | Cyclical inventory STOCK/GDP gap (ECB DE_SIVR; `iv_gap` is its flow) | 0 |
| nfa_gdp | Net-foreign-assets / GDP gap (ECB DE_NFAN; feeds the FX stabiliser, report-only into consumption) | 0 |

### A.17 Native nominal aggregates (8 variables)

The model now carries first-class nominal $P\!\cdot\!Q$ aggregates (the ECB DE_YEN / XTN / MTN
hub) as trending I(1) levels alongside the real quantities, plus a stationary nominal
trade-balance ratio. These are a report-only overlay (the full nominal-share migration to
endogenous nominal shares is separate and pending); each nominal level is a clean log-class object
(real log-level plus deflator/100) trending at $g_y+\pi^{ss}_{au}/100$.

| Variable | Description | SS value |
|----------|-------------|----------|
| ln_YEN | Nominal GDP log-level (ECB DE_YEN) | 0 |
| ln_CN | Nominal consumption log-level | 0 |
| ln_IBN | Nominal business-investment log-level | 0 |
| ln_IHN | Nominal housing-investment log-level | 0 |
| ln_GN | Nominal government-spending log-level | 0 |
| ln_XN | Nominal exports log-level (ECB DE_XTN) | 0 |
| ln_MN | Nominal imports log-level (ECB DE_MTN) | 0 |
| tbn_gdp | Nominal trade balance / GDP (stationary) | 0 |

### A.18 dd-levels trending-I(1) infrastructure (Layer-B ECB-BASE form)

The ll→dd levels migration carries the model's I(1) levels *trending* (rather than de-drifted to
SS=0), via Dynare `log_trend_var`/`log_deflator`: the declared log-trends ($g_y$, $g_{qm}$,
$g_{qnm}$, $g_x$, $g_g$, $g_{pop}$, $g_{ib}$, $g_{ih}$, $\pi^{ss}_{au}$, and the zero-growth
real-relative-price trend) detrend each accumulator internally, so the *detrended* system is
bit-identical to the de-drifted gap model — but the levels now read as genuine trending I(1)
objects. The conversion is **not yet live** in production (REGIME=0 stays in gap/deviation form);
this is the bit-identical scaffolding (Phases 0–3). The trending companions include the
de-drifted cyclical states `ln_QN_g_target`, `ln_QN_nm_cyc`, `ln_QN_cyc`, `ln_QN_m_cyc`,
`pQ_level_nm_cyc`, `ln_ib_m_cyc`; the CES input levels `ln_K_nm`, `ln_N_eff`; the shared potential
intercept `ln_pot_trend` and non-market residual level `ln_nmk_resid`; the de-drifted world-demand
`ln_wdr_dd`; and the trending output/expenditure/capital/employment levels driven through the
`log_deflator` trends (`ln_Q`, `ln_C`, `ln_IB`, `ln_IH`, `ln_G`, `ln_IG`, `ln_N`, `ln_K`, the
sector `ln_QN_*`/`ln_Q_*`, `g_hat`, the price levels, and the nominal aggregates of A.17). At the
detrended steady state all of these sit at 0.

---



## Appendix B: Complete Shock List

The production model declares **80 exogenous shocks** (`M_.exo_nbr = 80`). Standard
deviations are taken verbatim from the `shocks;` block. Where a
standard deviation is an OLS residual it is so noted; the remainder are calibrated. The
single-sector `eps_m`, `eps_pm`, and `eps_n`/`eps_ib`/`eps_pQ` aggregate paths are retired
(imports and the factor-demand blocks are now composites); the two COVID effects are now
carried as deterministic dummy *parameters* (`b_covid_*`), not shocks. The shock count grew
from the prior draft's 69 to **80** with the five-way industry split (mining + non-mining
market + non-market + dwellings + agriculture), the native nominal-`P·Q` aggregates, and —
the largest single addition — the wealth/income → consumption arc, which contributes the
new household-income and financial-wealth innovations `eps_wtH`, `eps_tr`, `eps_prop`,
`eps_fw`. The std-unit doctrine of the `shocks;` block is two-class: PERCENT/q for rates,
inflation and price-growth innovations (display ×1) and FRACTION for real-quantity log-deviation
innovations (display ×100); estimated percent-class residuals entering fraction-class equations
are divided by 100 in the block.

### B.1 E-SAT core shocks (8)

| Shock | Std dev | Description |
|-------|---------|-------------|
| eps_q | 0.005356 | AU IS-curve (demand) residual, OLS (0.5356% → fraction) |
| eps_i | 0.1105 | Monetary-policy (Taylor-rule) residual, OLS (percent) |
| eps_pi | 0.4867 | AU Phillips cost-push residual, OLS (percent) |
| eps_q_us | 0.011118 | US output-gap AR(1) residual, OLS (→ fraction) |
| eps_pi_us | 0.2625 | US inflation-gap residual, OLS (percent) |
| eps_ibar | 0.01 | Long-run rate anchor (percent) |
| eps_pibar_au | 0.01 | AU inflation anchor (percent) |
| eps_pibar_us | 0.01 | US inflation anchor (percent) |

### B.2 Structural / PAC-block shocks (10)

| Shock | Std dev | Description |
|-------|---------|-------------|
| eps_w | 0.1397 | Wage-Phillips residual, OLS (AU WPI; percent) |
| eps_c | 0.018362 | Consumption PAC residual, OLS (→ fraction) |
| eps_pQ_nm | 0.6975 | Non-mining VA-price shock (percent) |
| eps_ib_nm | 0.027211 | Non-mining business-investment residual, OLS (→ fraction) |
| eps_n_nm | 0.004852 | Non-mining employment residual, OLS (→ fraction) |
| eps_ih | 0.013938 | Housing-investment PAC residual, OLS (→ fraction) |
| eps_g | 0.003 | Government-CONSUMPTION growth shock (→ fraction) |
| eps_ig | 0.006 | Government-INVESTMENT growth shock (≈2× eps_g; calibrated) |
| eps_tfp_LR | 0.001 | Long-run (permanent) TFP level innovation (fraction) |
| eps_iv | 0.00483 | Inventories (stockbuild) residual, OLS (→ fraction) |

### B.3 Industry-split (five-way) supply shocks (12)

The model is no longer single- or two-sector. GDP is the value-added-weighted sum of five
industry blocks — mining, non-mining market (ex-agriculture), non-market (health / education /
government), ownership-of-dwellings, and agriculture (carved from the non-mining market) — so
each block now carries its own utilisation-gap and trend innovations.

| Shock | Std dev | Description |
|-------|---------|-------------|
| eps_pcom | 6.4933 | Commodity-price (A\$ ICP residual) shock, OLS (percent) |
| eps_cn | 2.0853 | China industrial-production yoy-gap innovation (percent) |
| eps_q_m | 0.01797 | Mining utilisation-gap residual, OLS (→ fraction) |
| eps_ib_m | 0.07706 | Mining-investment residual, OLS (→ fraction; mining capex volatile) |
| eps_y_nmk | 0.0005 | Non-market potential-growth trend innovation (→ fraction) |
| eps_nmk | 0.00824 | Non-market utilisation-gap residual, OLS (→ fraction) |
| eps_nt | 0.000698 | Care-economy (NDIS) trend innovation, Labour Account (→ fraction) |
| eps_pdw | 0.3622 | Dwelling rent-deflator shock (percent, %/q) |
| eps_q_dw | 0.00239 | Dwelling utilisation-gap residual, OLS (→ fraction) |
| eps_ag | 0.05854 | Agriculture weather / GRAIN innovation, drives `yhat_ag_gap` (→ fraction) |
| eps_y_ag | 0.002 | Agriculture potential-growth (GAGU) innovation (calibrated; → fraction) |
| eps_tfp_LR | (see B.2) | (permanent TFP innovation; listed once under B.2) |

### B.4 Financial shocks (8)

| Shock | Std dev | Description |
|-------|---------|-------------|
| eps_10y | 0.0656 | Term-structure (long-rate) residual, OLS (percent) |
| eps_tp | 0.05 | Term premium (percent, calibrated) |
| eps_ustp | 0.06 | US 10Y term-premium gap (W6-D2; percent, calibrated) |
| eps_lh | 0.0882 | Mortgage-rate (lending-spread) residual, OLS (percent) |
| eps_COE | 0.1 | Equity spread (percent) |
| eps_LB_firms | 0.1 | Bank-lending spread (percent) |
| eps_BBB | 0.1 | BBB-bond spread (percent) |
| eps_lev | 1.403 | NFC leverage-gap AR(1) residual, OLS (pp; reporting satellite) |

### B.5 Trade and deflator shocks (12)

| Shock | Std dev | Description |
|-------|---------|-------------|
| eps_s | 0.03 | Exchange-rate (RER-gap) shock (≈ AUD-TWI std 3%; → fraction) |
| eps_x | 0.01 | Total export shock (drives `dln_x` ECM; → fraction) |
| eps_m_ne | 0.01 | Non-energy import shock (→ fraction) |
| eps_m_e | 0.03 | Energy import shock (more volatile; → fraction) |
| eps_wdr | 0.005 | World-demand (export-market) trend innovation (→ fraction) |
| eps_pc | 0.5 | Consumption-deflator shock (percent) |
| eps_pib | 0.5 | Business-investment-deflator shock (percent) |
| eps_pih | 0.5 | Housing-investment-deflator shock (percent) |
| eps_px | 0.5 | Export-price shock (percent) |
| eps_pm_ne | 0.5 | Non-energy import-price shock (percent) |
| eps_pm_e | 2.0 | Energy import-price shock (volatile; percent) |
| eps_pg | 0.5 | Government-deflator shock (percent) |

### B.6 Macro-financial / fiscal extension shocks (Rounds 4–8) (12)

| Shock | Std dev | Channel |
|-------|---------|---------|
| eps_pop_bar | 0.0005 | Round 5: demographic / population-trend gap (→ fraction) |
| eps_ibar_us | 0.01 | Round 4: US long-run rate anchor (percent) |
| eps_i_us | 0.15 | Round 4: US policy-rate residual (percent) |
| eps_tau_GST | 0.001 | Round 6: GST effective-rate gap (→ fraction) |
| eps_tau_PAYG | 0.002 | Round 6: PAYG effective-rate gap (→ fraction) |
| eps_tau_CIT | 0.003 | Round 6: CIT effective-rate gap (→ fraction) |
| eps_DSR | 0.4688 | Debt-service-ratio AR(1) residual, OLS (pp) |
| eps_BLR | 0.05 | Round 8: Bank-Lending-Rate nowcast |
| eps_MAPI | 0.50 | Round 8: Mortgage Asset-Price Indicator nowcast |
| eps_MAPU | 0.30 | Round 8: Mortgage Asset-Price Underwriting nowcast |
| eps_ph | 0.016239 | Housing-price residual, OLS (→ fraction) |
| eps_dy_bar | 0.0005 | HP-trend GDP-growth random-walk innovation (→ fraction) |

### B.7 Labour-market (NAIRU / participation / hours / wages) shocks (5)

The W3–W4 trend-NAIRU, participation, hours and sectoral-wage extensions add their own
innovations alongside the aggregate wage-Phillips residual `eps_w` (listed in §B.2).

| Shock | Std dev | Description |
|-------|---------|-------------|
| eps_ustar | 0.1 | W3 trend-NAIRU innovation (pp class; calibrated) |
| eps_lfp | 0.001 | W4 participation-gap innovation (→ fraction; calibrated) |
| eps_h | 0.005 | W4 hours-per-worker-gap innovation (→ fraction; calibrated) |
| eps_wm | 0.09 | Mining-wage satellite residual (percent) |
| eps_wnmk | 0.1766 | Public-wage follower residual, quarterly WPI (percent, %/q) |

### B.8 Wealth / income → consumption arc shocks (4)

The wealth/income → consumption arc (ECB-MC household income+wealth structure, ported in gap
space) supplies the three household income-source innovations — labour, transfer and property —
plus the financial-wealth-stock innovation that closes the saving → wealth SFC loop. Together
with the housing-price shock `eps_ph` (§B.6), these innovations drive the OCOR wealth-anchored
consumption target and the saving-rate gap `s_H_gap`.

| Shock | Std dev | Description |
|-------|---------|-------------|
| eps_wtH | 0.012 | Household LABOUR-income gap innovation `wt_H_real_gap` (→ fraction) |
| eps_tr | 0.008 | TRANSFER-income gap innovation `tr_H_real_gap` (W8a; → fraction) |
| eps_prop | 0.015 | PROPERTY-income gap innovation `prop_H_real_gap` (Layer A; ABS 5206; → fraction) |
| eps_fw | 0.020 | FINANCIAL-wealth stock-gap innovation `fwstock_gap` (Layer B/D; equities volatile; → fraction) |

### B.9 var-model shadow shocks (7)

`eps_var_c`, `eps_var_ib`, `eps_var_ih`, `eps_var_n`, `eps_var_pQ`, `eps_var_rKB`,
`eps_var_yh` — innovations to the seven auxiliary ECM-target processes underlying the
belief VAR (each with the calibrated std reported alongside its block in §3). Under
REGIME=0 (production VAR) and the real-side legs of REGIME=2 (HYBRID), the policy/GE-decoupled
belief companion reads these shadow innovations rather than the live gaps.

### B.10 FR-BDF / nominal-`P·Q` permanent FX, foreign-price and terms-of-trade innovations (3)

| Shock | Std dev | Description |
|-------|---------|-------------|
| eps_pcm_f | 1.0 | Permanent foreign-commodity-price innovation (RW level `pcm_f_level`; percent) |
| eps_e_perm | 0.01 | Permanent exchange-rate innovation (RW level `e_level`; → fraction) |
| eps_tot_perm | 0.50 | Permanent terms-of-trade / commodity relative-price LEVEL innovation (nominal-`P·Q` migration; percent) |

These permanent innovations move the FX-bearing price levels (and hence the permanent
pass-through reported in §2.3 of the paper) while being orthogonal to the monetary shock, so
that long-run nominal pass-through is separable from the gap-model monetary transmission.
`eps_tot_perm` is the first nominal-`P·Q`-migration innovation: it feeds the price-level
channels (`p_oil_usd_level`, `pi_Q_m`) rather than the real cycle (`pcom_gap`), driving a
permanent nominal-share reweighting with a neutral real output gap; its standard deviation is
a calibration placeholder.

---

### Shock-count reconciliation

The ten sub-sections above account for all **80** declared exogenous shocks:
8 (B.1 E-SAT) + 10 (B.2 structural/PAC) + 12 (B.3 industry split) + 8 (B.4 financial) +
12 (B.5 trade/deflator) + 12 (B.6 macro-financial/fiscal) + 5 (B.7 labour) + 4 (B.8 wealth/income
→ consumption) + 7 (B.9 var-model shadow) + 3 (B.10 permanent FX / nominal-`P·Q`) = 81 entries,
of which one — the permanent-TFP innovation `eps_tfp_LR` — is cross-listed in both B.2 and B.3,
giving 80 distinct shocks (`M_.exo_nbr = 80`).

---





## Appendix C: Growth- and Money-Neutrality Proofs

The model is a pure gap/deviation system (`max|steady_state| = 0`) and is long-run money-neutral by construction (`lambda_hyst = 0`). This appendix collects the algebraic restrictions that deliver neutrality and the simulated confirmation that every nominal *level* — including the exchange-rate-bearing price levels introduced by the FR-BDF pricing port and the native nominal expenditure aggregates `ln_{YEN,CN,IBN,IHN,GN,XN,MN}` — reverts to its pre-shock value at the H=200 horizon under a monetary shock. The system carries 373 declared endogenous variables (418 with auxiliaries), 80 shocks and 553 parameters; the production solution (`-DREGIME=0`, backward VAR) has `max|eig(T)| = 1.000000` (unit roots but no explosive root), and the two forward configurations (`-DREGIME=1` full-MCE, `-DREGIME=2` HYBRID financial-markets-only forward) are both bounded with `max|eig| = 1.086982 ≤ 1.088167`. The wealth/income→consumption arc added since the prior draft introduces six new household gap states — labour, transfer and property income gaps (`wt_H_real_gap`, `tr_H_real_gap`, `prop_H_real_gap`), the financial-wealth stock gap (`fwstock_gap`), the wealth composite (`wealth_gap`) and the saving-rate gap (`s_H_gap`) — each of which is a stationary deviation pinned to zero in steady state, so the neutrality accounting below extends to them by construction (§C.5).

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

The consumption PAC block is unchanged in its *growth-neutrality* accounting (the row above) even though it has been substantially restructured by the wealth/income arc. The restructuring adds, to the I(1) cointegrating *target* $\hat{c}_t$, an ECB-MC `DE_HH_OCOR`-style set of *additive* gap-space legs — a wealth anchor $a_{c,w}\,\text{wealth\_gap}_{t-1}$ ($a_{c,w}=0.05$) and two permanent-income legs $\beta_{cl}\,\text{wt\_H\_real\_gap}_{t-1}+\beta_{ct}\,\text{tr\_H\_real\_gap}_{t-1}$ ($\beta_{cl}=0.03$, $\beta_{ct}=0.02$; the property leg $\beta_{cp}=0$ was dropped as wrong-signed on AU) — and, to the realised short-run law, three hand-to-mouth income legs $b_{\text{HtM}}(\text{wt\_H\_real\_gap}-\hat{y}^{au})$, $b_{\text{HtM},tr}(\cdots)$, $b_{\text{HtM},pr}(\cdots)$ with $b_{\text{HtM}}=0.32$, $b_{\text{HtM},tr}=b_{\text{HtM},pr}=0.05$. Because every added regressor is a *stationary deviation* (zero at the balanced growth path), each new term vanishes identically along the BGP and contributes nothing to the GN residual; the retired short-run wealth term ($\alpha_{c,w}=0$) and the demoted real-rate Euler term ($\alpha_{c,r}=0$) likewise drop out. The PAC summation $b_0+\sum\text{AR}+\omega+\text{GN}=1$ therefore continues to hold over the surviving $\hat{c}$-error-correction, lagged-difference and h-vector pieces; §C.5 verifies that the new gap states themselves revert.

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

Simulated confirmation in the production VAR (`-DREGIME=0`; `gen_var_irfs.m` + `regime_irf_VAR.csv`), 100bp `eps_i` tightening (`max|eig(T)| = 1.000000`):

| Variable | Q1–40 peak | qtr | end-window level (Q81) |
|----------|-------------------|-----|------------|
| `ln_Q` | −0.324% | Q7 | −0.222 (still reverting; →0 over several hundred q) |
| `yhat_au` | −0.329% | Q8 | +0.059 (gap overshoots slightly +, →0) |
| `dln_c` | −0.160% | Q2 | →0 |
| `i_au` | +0.25%/q | Q1 | →0 (the 100bp impulse) |
| `pi_au` | −0.0244%/q | Q4 | +0.000 |
| `pi_w` | −0.0728%/q | Q4 | +0.000 |
| `i_10y` | −0.0181%/q | Q16 | +0.000 |
| `s_gap` | −0.550% | Q5 | +0.000 |

Under the trending-`dl` model the *cyclical* and *inflation* variables revert within the simulation window ($\hat{y}^{au}$ overshoots to $+0.053\%$ @Q81 on its way to zero, $\pi^{au}\,+0.000$, $s^{gap}\,+0.000$), while the *real GDP level* completes reversion only over a multi-hundred-quarter horizon ($\ln Q$ is still at $-0.222\%$ @Q81 and reverts to $\approx 0$ over several hundred quarters; §7.1.2). The cumulated-delta argument above guarantees there is no *permanent* level shift — money neutrality holds in levels, just slowly. (The trough is now at Q7–Q8 and roughly $-0.33\%$ rather than the prior draft's $-0.08\%$ @Q4 / $-0.35\%$ @Q40; the de-muting follows the `b3_x` export-elasticity correction $-0.361\to+0.10$ and the wealth/income consumption arc — neither of which touches the neutrality property, only the *depth* and *timing* of the transient.)

The complementary experiment — a *permanent* depreciation via `eps_e_perm` (`permanent_fx_irf.m` → `permanent_fx_irf_report.txt`, normaliser `e_level @Q200 = 1.00001`) — isolates the pass-through that survives. It is permanent and real-neutral:

| Price level | @Q40 | @Q200 | Pass-through @Q200 |
|-------------|------|-------|--------------------|
| Import (non-energy) `p_M_ne_level` | +0.6107 | +0.5713 | 0.571 |
| Energy import `p_M_e_level` | +0.8049 | +0.8051 | 0.805 |
| Export `p_X_level` | +0.6627 | +0.6880 | 0.688 |
| VA price (non-mining) `pQ_level_nm` | +0.0275 | +0.0253 | 0.025 |
| Consumer `p_C_level` | +0.1647 | +0.1509 | 0.151 |

with `ln_Q @Q200 = +0.00000`, `s_gap @Q200 = -0.00000`, `yhat_au @Q200 = +0.00000`: the real economy is untouched and only nominal levels move permanently. The asymmetry — border ERPT fast and near-complete (import 0.571, energy 0.805, export 0.688) but consumer ERPT genuinely low (0.151, via the $\omega_{pc}=0.23$ import weight in $\pi^c$) — is the documented AU consumer-price fact, now carried correctly rather than washing out to zero as in the pre-port gap deflators.

### C.5 Neutrality of the income/wealth gap blocks and the nominal aggregates

The wealth/income→consumption arc and the native nominal expenditure aggregates are the two largest additions since the prior draft. Neither disturbs growth- or money-neutrality, for two distinct reasons.

**(i) The six household gap states are stationary deviations.** Each is a mean-reverting AR process driven only by *other* stationary gaps, with steady-state value zero (the initial-value block sets `wt_H_real_gap = tr_H_real_gap = prop_H_real_gap = fwstock_gap = wealth_gap = s_H_gap = 0`). Explicitly:
$$\text{wt\_H\_real\_gap}_t = \rho_{wtH}\,\text{wt\_H\_real\_gap}_{t-1} + \alpha_{wtH,y}\,\hat{y}^{au}_{t-1} + \alpha_{wtH,u}\,u^{gap}_{t-1} + \alpha_{wtH,\tau}\,\tau^{PAYG,gap}_{t-1} + \varepsilon^{wtH}_t,\quad \rho_{wtH}=0.50,\ \alpha_{wtH,y}=0.50,$$
and analogously for the transfer gap and the property-income gap ($\rho_{\text{prop}}=0.644$, $\alpha_{\text{prop},ph}=0.256$, plus loadings on $\hat{y}^{au}$ and the rate gap). The financial-wealth stock obeys
$$\text{fwstock\_gap}_t = \rho_{fw}\,\text{fwstock\_gap}_{t-1} + \alpha_{fw,y}\,\hat{y}^{au}_{t-1} + \alpha_{fw,i}\,(i^{gap}_{t-1}/100) + \omega_{sav}\,\text{s\_H\_gap}_{t-1} + \varepsilon^{fw}_t,\quad \rho_{fw}=0.802,\ \alpha_{fw,i}=-0.675,\ \omega_{sav}=0.10,$$
the saving-rate gap is a contemporaneous combination of stationary income gaps net of consumption,
$$\text{s\_H\_gap}_t = w_{sav,L}\,\text{wt\_H\_real\_gap}_t + w_{sav,T}\,\text{tr\_H\_real\_gap}_t + w_{sav,P}\,\text{prop\_H\_real\_gap}_t - c_{share,sav}\,\ln c\_level_t,$$
($w_{sav,L/T/P}=0.71/0.12/0.10$, $c_{share,sav}=0.88$), and the composite is a fixed-weight average of reverting gaps,
$$\text{wealth\_gap}_t = \rho_w\,\text{wealth\_gap}_{t-1} + (1-\rho_w)\big(\kappa_{ph}\,\text{ph\_gap}_{t-1} + \kappa_{fw}\,\text{fwstock\_gap}_{t-1} + \kappa_{nfa}\,\text{nfa\_gdp}_{t-1}\big),\quad \rho_w=0.90,\ \kappa_{ph}=1.00,\ \kappa_{fw}=0.50,\ \kappa_{nfa}=0.$$
Every right-hand-side driver ($\hat{y}^{au}$, $u^{gap}$, $\tau^{PAYG,gap}$, $i^{gap}$, `ph_gap`, `s_H_gap`) is itself a reverting gap, so the block is a finite cascade of stable AR maps and reverts to zero after any transient shock. The SFC saving→wealth loop (`s_H_gap` → `fwstock_gap` → `wealth_gap` → $\hat{c}$ → consumption → saving) closes through this cascade and therefore inherits reversion: a labour-income boom raises saving, lifts the financial-wealth stock $+0.076\%$, but unwinds completely. The `kappa_nfa = 0` switch keeps the only *potentially non-reverting* driver — the net-foreign-asset ratio `nfa_gdp`, which shifts permanently under a monetary shock — out of the wealth composite, so no permanent NFA level can leak into consumption (D3 retired; the external/NFA→consumption leg stays report-only). The verification IRFs confirm the round trip: a house-price boom feeds `wealth_gap` $+0.67\%$ and consumption $\ln C\,+0.18\%$ @Q8 but both return to zero. Because the legs the arc adds to the consumption target $\hat{c}$ and short-run law are *additive in gap space* (not the ECB income–wealth levels normalisation), they vanish at the BGP and add nothing to the §C.1 growth-neutrality residual.

**(ii) The nominal aggregates are sums of a real level and a price level, each already proven neutral.** Each native nominal aggregate is defined as the real-quantity level plus the matching deflator level (in the `/100` class bridge), e.g.
$$\ln\text{YEN}_t = \ln Q_t + \text{pQ\_level}_t/100,\qquad \ln\text{CN}_t = \ln C_t + \text{p\_C\_level}_t/100,\qquad \ln\text{XN}_t = \ln x\_level_t + \text{p\_X\_level}_t/100,$$
and symmetrically for `ln_MN`, `ln_IBN`, `ln_IHN`, `ln_GN` (and the nominal trade balance). Under a monetary shock the real legs ($\ln Q$, $\ln C$, $\ln x\_level$, …) revert in levels by the slow cumulated-delta argument of §C.4, while the price legs are exactly the FX-bearing accumulators whose monetary reversion §C.4 establishes; their sum therefore reverts and the nominal aggregates carry no permanent monetary level shift. Under a *permanent* FX move they inherit the same partial pass-through tabulated above. The nominal aggregates are a report-only overlay (the endogenous nominal-share P·Q migration is separate and not yet live), so they feed nothing back into the gap manifold and cannot disturb the solution; their steady-state initialisation is `ln_{YEN,CN,IBN,IHN,GN,XN,MN} = 0` by construction.

---



## Appendix D: h-Vector Decomposition

### D.1 Summary

The h-vectors are the PAC expectation loadings extracted from the belief-VAR companion matrix. After the industry split the LIVE belief-VARs are no longer the minimal pair $(\hat{y}_{nm},\,q^{m}_{\text{gap}})$: the consumption companion now spans **19 state loadings plus a constant** over the full five-way industry gap set (mining $q^{m}_{\text{gap}}$, non-mining market $\hat{y}_{nm}$, non-market $\hat{y}^{nmk}_{\text{gap}}$, dwellings $\hat{y}^{dw}_{\text{gap}}$, with agriculture folded into the non-mining trend), the foreign-demand gap $\hat{y}_{us}$, the policy/inflation block ($i_{\text{gap}}$, $\pi^{au}_{\text{gap}}$, $\pi^{us}_{\text{gap}}$, $\bar\imath$, $\bar\pi_{au}$, $\bar\pi_{us}$, $\pi^{Q}$, $\pi^{m}$, $\Delta\ln p^{com}$), the slack and fiscal states ($u_{\text{gap}}$, $\tau^{PAYG}_{\text{gap}}$), the household income/permanent-income legs ($y^{h}_{\text{ratio}}$, $\hat{wt}^{H}_{\text{real}}$) and the target's own lag $\hat{c}$. The five surviving PAC blocks carry, respectively, **19 (consumption), 18 (VA price non-mining), 18 (business investment non-mining), 17 (employment non-mining) and 16 (household investment) belief-VAR state loadings** (each plus a constant); the non-mining clones (`piQ_hat`/`ib_hat`/`n_hat`) re-point to $\hat{y}_{nm}$ and are aligned with these companions.

| PAC equation | belief-VAR states (+const) | h-param block (decl. order) | h-vector sum | GN coeff | Amplification |
|--------------|----------------------------|-----------------------------|--------------|----------|----------------|
| VA price (non-mining) | 18 | `h_pac_pQ_nm_*` | 0.452 | 0.048 | 1.0× |
| Consumption | 19 | `h_pac_c_*` | 0.678 | 0.173 | 1.84× |
| Business inv (non-mining) | 18 | `h_pac_ib_nm_*` | 0.501 | 0.218 | 1.43× |
| Household inv | 16 | `h_pac_ih_*` | 0.569 | 0.141 | 1.90× |
| Employment (non-mining) | 17 | `h_pac_n_nm_*` | 0.446 | 0.084 | 1.49× |

The numeric h-vector-sum / GN-coefficient / amplification columns above are the values printed against the **prior** (minimal-pair) belief-VAR; they have not been re-extracted via `pac.print()` against the current enriched, five-way companion (the literal `h_pac_*` loadings shipped in the model give materially different per-block sums — e.g. the live `h_pac_c` literals sum to ≈0.063 in raw units rather than the 0.678 shown — so the table values are indicative of the structure, not the current magnitudes). A `pac.print()` re-extraction is required to refresh those three columns; this is flagged rather than silently overwritten because the print runs MATLAB/Dynare. The VA↔RER channel is deliberately wired as a backward ECM term $+\theta_{rer}\,(\text{pcm}_{aud,t-1}-p^{Q}_{nm,t-1})$ that bypasses the belief-VAR entirely, so it triggers no h-regeneration and does not appear in the table above.

### D.2 The consumption belief seam (wealth/income arc)

The wealth/income→consumption arc (Layers A–D; see §4.5) introduces a **deliberate, documented belief seam** in the consumption block. The realized consumption law of motion loads the new income and wealth gaps — directly through the three hand-to-mouth income legs $b_{HtM}(\hat{wt}^{H}_{\text{real}}-\hat{y}^{au})+b_{HtM,tr}(\hat{tr}^{H}_{\text{real}}-\hat{y}^{au})+b_{HtM,pr}(\hat{pr}^{H}_{\text{real}}-\hat{y}^{au})$, and indirectly through the I(1) OCOR cointegrating target $\hat{c}$, which now carries $a_{c,w}\,\text{wealth}_{\text{gap}}(-1)+\beta_{cl}\,\hat{wt}^{H}_{\text{real}}(-1)+\beta_{ct}\,\hat{tr}^{H}_{\text{real}}(-1)$ (with $a_{c,w}=0.05$, $\beta_{cl}=0.03$, $\beta_{ct}=0.02$; the property leg $\beta_{cp}=0$ is dropped, wrong-signed on AU). The SR wealth term $\alpha_{c,w}$ has been **retired** ($=0$): wealth now enters only through the OCOR target, matching the ECB-MC `DE_HH_OCOR` convention.

The **belief companion** `var_c` (the `pac_expectation_pac_c` projection) was **not** regenerated when these states were added. Concretely, the belief-VAR carries `wt_H_real_gap` as a state but with a **zero loading** (`h_pac_c_var_wt_H_real_gap_lag_1 = 0`, since the household income gap enters the realized law directly through $b_{HtM}$, not through the cointegrating target), and it does **not** carry the transfer gap `tr_H_real_gap`, the property gap `prop_H_real_gap`, the wealth composite `wealth_gap`, the financial-wealth stock `fwstock_gap`, or the saving-rate gap `s_H_gap` at all. In other words, the realized expectation feeds on the wealth/income arc but the agent's projected expectation $\mathbb{E}_t\,\widetilde{\Delta\ln C}$ does not internalise it — exactly the "realized-loads / belief-doesn't" pattern that the housing-wealth leg first introduced.

This is the model's only material expectation seam and it is shipped knowingly: a full `h_pac_c` regeneration would require re-templating the consumption aux `.mod` and re-running the cherrypick/aggregate pipeline against the enriched state, and the arc's IRF signatures (house-price boom → wealth_gap +0.67% → $\ln C$ +0.18% @ Q8 → $\hat{y}^{au}$ +0.059%, all reverting; financial-wealth boom → $\ln C$ +0.032%) are well-behaved and bounded under the un-regenerated belief. The seam is therefore documented as a known semi-structural approximation rather than a defect, consistent with the broader caveat (§D.3) that the aggregate aux `h_pac` literals were printed against a placeholder VAR and are not fully self-consistent with the runtime `*_hat` processes.

### D.3 Caveat on h-vector self-consistency

Element-level decomposition across the multi-state companion is deferred to future work. The `h_pac_*` coefficients shipped in the model were generated by `pac.print()` against the placeholder belief-VAR, so the policy-function projection is not fully self-consistent with the runtime `*_hat` process (full consistency requires re-templating the aux `.mod` files and re-running cherrypick/aggregate). The non-mining clones (`piQ_hat`/`ib_hat`/`n_hat` re-pointed to $\hat{y}_{nm}$) **are** aligned with their belief-VARs; the aggregate-aux mismatch and the consumption wealth/income seam (§D.2) are the two standing approximations. This appendix reports the model as estimated under `-DREGIME=0` (the VAR / production regime), in which these h-vectors are the operative backward expectation; under `-DREGIME=1` (full-MCE, bounded) and `-DREGIME=2` (HYBRID, financial-markets-only forward) the financial jumpers replace the corresponding backward projections, but the consumption/real-side h-vectors above remain the backward expectation in both VAR and HYBRID.

---





## Appendix E: Complete Parameter List

The production model declares **553 parameters** (the 488 of the prior single-sector/`dl`-rebuild
draft plus ≈65 from the wealth/income$\to$consumption arc, the five-way industry split's
agriculture carve-out, the native nominal aggregates, and the export/FX fixes). A
machine-readable list of every parameter with its calibrated/estimated value is available
alongside the model code at
[https://github.com/DavidAStephan/AUSPAC](https://github.com/DavidAStephan/AUSPAC).
Most parameters are documented in context in Section 4; this appendix summarises the count
by block and tabulates the parameters that are new relative to the single-sector working
paper. The full estimation table (with point estimates, $t$-statistics, samples, and the
source `results_*.txt` artifacts) is given in the estimation appendix. The model is now a
**five-way industry split** (mining, non-mining-market, non-market, dwellings, agriculture)
with a full household **wealth/income$\to$consumption** block, and is compiled in one of
**three expectation regimes** (`-DREGIME=0` VAR-backward production, `1` full-MCE, `2` HYBRID);
the parameter declaration is identical across regimes.

### E.1 Parameter count by block

| Block | Approx. count | Notes |
|-------|---------------|-------|
| PAC reaction coefficients (`a_*`, `b0_*`–`b5_*`, `omega_*`) | ≈70 | factor-demand and household PAC blocks |
| h-vector belief coefficients (`h_pac_*`) | ≈115 | seven PAC blocks × ~16 belief states each; now carry `yhat_nm`+`q_m_gap` |
| GVA partition / industry split (`w_qn_*` incl. `w_qn_ag`, `share_n_ag`, `alpha_nm`, `w_k_m`, mining-supply $\rho_{qm}$…$\kappa_{qk,m}$) | ≈27 | five-way split (agriculture carved from non-mining-market) |
| Wealth/income$\to$consumption arc (`a_c_w`, `beta_c{l,t,p}`, `b_HtM{,_tr,_pr}`, income `rho_*`/`alpha_*`, `rho_fw`/`alpha_fw_*`/`omega_sav`, `w_sav_*`/`c_share_sav`, `rho_w`/`kappa_{ph,fw,nfa}`) | ≈30 | new (Layers A–D-lite; OCOR target + SFC saving$\to$wealth loop) |
| Deflator / pricing (`alpha_p*`, `rho_p*`, `beta_p*`, FR-BDF ECM block) | ≈45 | rewritten for FR-BDF two-step ECM |
| Trade (`beta_m_*`, `gamma_m_*`, `b0_m_*`, `b1_m_*`, `b0_x`–`b3_x`, `gamma_x`, `alpha_s_nfa`, import-weight `w_iad_*`) | ≈32 | non-energy/energy split; `b3_x` corrected, D2 FX stabiliser added |
| Financial / accelerator (`rho_*`, `kappa_*`, `s_*_ss`, leverage block) | ≈40 | leverage accelerator replaces output-gap spread |
| Sectoral-account / fiscal (`w_*_ss`, `tau_*_ss`, `i_*_prem`, tax-gap `rho_tau_*`/`alpha_*`, behavioural G/IG + `theta_g_nmk`, debt rule) | ≈37 | four-institutional-sector close + Round-6 taxes + behavioural government |
| CES / supply (`alpha_k`, `delta_k`, `sigma_ces`, `gamma_ulc(_nm)`, `gamma_uck(_nm)`, `lambda_hyst`, `rho_ynm`, `theta_dem`, `kappa_w`) | ≈18 | non-mining CES re-slice; trend-cointegration + wage-Phillips |
| Disaggregated CPI (`w_cpi_*`, `delta_food_*`, `delta_energy_*`, `delta_trad_*`, `delta_trim_*`, `rho_trim`) | ≈15 | new CPI decomposition |
| Anchors, COVID dummies, miscellany | ≈57 | $i_{ss}$, $\pi^{ss}$, $tp_{ss}$, `b_covid_*`, Round-8 nowcaster $\rho$/$\alpha$ |
| ECB-BASE rebuild (`g_*` drift primitives, `lambda_i_belief`, de-drift `g_*_comp`, NFA-share, regime) + nominal-aggregate overlay (`ln_{YEN,CN,IBN,IHN,GN,XN,MN}` weights) | ≈47 | trending-`dl` rebuild + native nominal aggregates |
| **Total** | **553** | live `au_pac.mod` (regime-independent) |

A number of single-sector legacy parameters survive in the declaration list but no longer
enter any live equation (Dynare's "parameter declared but not used" list), e.g. the
aggregate `gamma_ulc`/`gamma_uck` (superseded by the non-mining `gamma_ulc_nm`=0.3543 /
`gamma_uck_nm`=0.1908) and `w_k_m`. These are retained for backward compatibility with the
diagnostic scripts and are flagged in the machine-readable list. A separate set of
single-sector objects was removed from the declaration blocks outright (and so is *not*
counted in the 553): the `b4_x` commodity→export-channel parameter (retired in P3.3,
superseded structurally by `dln_x_res = eta_xm·dln_Q_m`) and the aggregate factor-demand shock
paths `eps_pQ`/`eps_n`/`eps_ib` (retired with the three aggregate PAC blocks).

### E.2 New industry-split and mining-supply parameters

| Parameter | Value | Role |
|-----------|-------|------|
| w_qn_m | 0.1180 | Mining share of GVA potential |
| w_qn_nm | 0.5830 | Non-mining-market share of GVA potential (ex-agriculture; was 0.604 in the four-way split before agriculture was carved out) |
| w_qn_nmk | 0.1849 | Non-market (public health/education/government) share of GVA potential |
| w_qn_dw | 0.0928 | Ownership-of-dwellings (quasi-industry, production-of-rent) share of GVA potential |
| w_qn_ag | 0.0213 | Agriculture share of GVA potential (carved from non-mining-market; I-O cross-check 0.0217) |
| share_n_ag | 0.026 | Agriculture employment-share carve-out from non-mining-market |
| rho_ynm | 0.30 | Non-mining-market output-gap AR(1) (stationary residual) |
| theta_dem | 0.05 | Demand$\to$potential trend-cointegration speed (gap cointegrates under permanent pop/TFP trends) |
| kappa_w | 34.32 | Wage-Phillips slack slope ($\times100$ units fix on the significant OLS 0.3432, $t=-2.96$) |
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
| beta_s_tot | 0.0003 | Commodity-currency channel: RER $\leftarrow$ world commodity gap (AU-estimated and re-conditioned post-cure; was 0.0624 pre-cure, then 0.0012, re-conditioned to 0.0003 on the CPI/UIP re-spec so the ratified $\approx-5.4\%$ commodity appreciation is preserved once `alpha_s_uip` was restored to 0.15) |
| alpha_s_uip / alpha_s_pi | 0.15 / 0.05 | RER UIP loading / inflation-differential loading (entangled `alpha_s` split on the s_gap re-spec) |
| rho_s | 0.775 | RER (s_gap) AR(1) smoothing |
| alpha_s_nfa | 0.002 | **D2 FX competitiveness stabiliser** (new): $s^{gap}\mathrel{-}=\alpha_{s,nfa}\cdot nfa\_gdp(-1)$, closing the ECB `DE_NFAN` net-foreign-assets$\to$FX$\to$exports$\to$NFA loop (small, calibrated, fraction class) |
| lambda_toti | 0.0 | Terms-of-trade income $\to$ consumption (household channel dead in AU, $t=-0.50$) |
| beta_m_ne / gamma_m_ne | 1.50 / −0.40 | Non-energy import LR income / RER elasticities |
| beta_x / gamma_x | 1.20 / +0.40 | Export LR foreign-income / RER elasticities |
| b0_x / b1_x | 0.3632 / 0.0923 | Export ECM speed / AR (SA data; $b1_x$ was 0.87 on Trend data — the oscillation bug) |
| b2_x / **b3_x** | 0.0220 / **+0.10** | Export short-run dynamics / **short-run export-vs-FX loading, CORRECTED from −0.3610** (wp1044 theory value). The AU estimate was wrong-signed and insignificant and produced two sign bugs (depreciation$\to$exports *fell*; commodity boom$\to$GDP *contracted*) and inflated the NFA monetary response 4–5×; the fix de-mutes monetary transmission (production $-0.2568\to-0.2718\%$; HYBRID $-0.30\to-0.43\%$) |
| b0_m_ne / b1_m_ne | 0.3090 / 0.1845 | Non-energy import ECM speed / AR (SA data; $b1$ was 0.74 on Trend data) |
| rho_tp / rho_lh | 0.8807 / 0.9133 | Term-premium / mortgage-rate smoothing (AU-estimated; were 0.98/0.97 calibrated) |
| kappa_lev_LB / kappa_lev_BBB | 0.0115 / 0.0191 | Leverage-based spread accelerators (replace output-gap spread) |
| rho_lev / alpha_lev_y | 0.9340 / 0.4971 | NFC leverage-gap AR / loading on output gap |
| lambda_q_us / lambda_pi_us | 0.8057 / 0.6529 | Foreign demand / inflation AR(1) |

The single-sector orphan calibrations zeroed in the audit are recorded as such:
`b_di_c = 0`, `b_ph_ih = 0`, `eta_xm = 1.0` (now reporting-only, since the audit removed the
resource-export term from `yhat_nm`), `b4_x` retired, and `n_q_m` relabelled CALIBRATED. The
**D3** NFA$\to$consumption channel is also retired permanently: `kappa_nfa = 0` (AU-data-rejected
and reversion-unsafe).

### E.5 New wealth / income $\to$ consumption arc parameters

The consumption block now carries the full ECB-MC household income-and-wealth structure in gap
space (Layers A–D-lite; see §4.5). Wealth enters the **I(1) cointegrating target** `c_hat`
in the ECB `DE_HH_OCOR` form (additive gap-space normalisation, not the ECB
$(\text{income}-\text{wealth})$ levels form), so the housing+financial wealth composite now has a
genuine long-run cointegrating MPC for the first time; the short-run Euler wealth term `alpha_c_w`
is **retired** (wealth lives in the target only). The arc is shipped as a documented belief seam
(no `h_pac_c` regeneration: the realised consumption law loads the wealth/income gaps, the belief
companion `var_c` does not).

| Parameter | Value | Role |
|-----------|-------|------|
| a_c_w | 0.05 | Wealth anchor in the OCOR target `c_hat` (effective cointegrating loading $a_{c,w}/(1-\rho_{c,aux})=0.12$) |
| beta_cl | 0.03 | Labour permanent-income leg in the OCOR target |
| beta_ct | 0.02 | Transfer-income leg in the OCOR target |
| beta_cp | 0.0 | Property-income leg in the OCOR target — **dropped** (wrong-signed/insignificant on AU: gross $-0.008$ $t=-0.4$, net $-0.044$) |
| rho_c_aux | 0.581 | Consumption-target AR(1) persistence |
| a_c_y / a_c_i | 0.419 / −0.48 | Target loadings on permanent-income gap ($=1-\rho_{c,aux}$) / nominal-rate gap |
| a_c_pi / a_c_yh / a_c_PAYG | 0.48 / 0.10 / −0.1 | Target loadings on inflation gap / household-income ratio / PAYG-tax gap |
| **alpha_c_w** | **0.0 (RETIRED)** | Short-run Euler wealth term — removed (Layer C1); wealth now lives in the OCOR target only |
| alpha_c_r | 0 | Real-rate Euler loading — **demoted** (was −0.95, the full-MCE amplifier; D1 fix) |
| b_HtM | 0.32 | Short-run hand-to-mouth loading on the **labour**-income gap (`wt_H_real_gap`) |
| b_HtM_tr | 0.05 | Short-run hand-to-mouth loading on the **transfer**-income gap (`tr_H_real_gap`) |
| b_HtM_pr | 0.05 | Short-run hand-to-mouth loading on the **property**-income gap (`prop_H_real_gap`) |
| b0_c / b1_c | 0.2307 / 0.0100 | Consumption ECM speed / lagged-growth clamp |
| b2_c / b3_c | −0.71 / 0.0265 | Nominal-rate gap loading (display $\times100$) / output-gap loading |
| kappa_inc / beta_c | 0.05 / 0.95 | Permanent-income smoothing / discount factor in the target |

**Income-source gap processes** (the three ECB income sources, ABS 5206 = ECB `DE_HH_DINP`):

| Parameter | Value | Role |
|-----------|-------|------|
| rho_wtH / alpha_wtH_y | 0.50 / 0.50 | **Labour** real-income gap AR(1) / loading on output gap |
| alpha_wtH_u / alpha_wtH_tau | 0.30 / −0.40 | Labour income loadings on unemployment gap / PAYG-tax gap |
| rho_tr | 0.50 | **Transfer** real-income gap AR(1) |
| alpha_tr_u / alpha_tr_tau | 0.30 / −0.40 | Transfer income loadings on unemployment gap / PAYG-tax gap |
| rho_prop | 0.644 | **Property** real-income gap AR(1) (ABS 5206 A2302916W, $t=7.2$, estimated) |
| alpha_prop_y / alpha_prop_ph / alpha_prop_i | 0.377 / 0.256 / 0.50 | Property income loadings on output gap / house-price gap ($t=3.0$, significant) / nominal-rate gap |

**Wealth composite and the SFC saving$\to$wealth loop** (Layer D-lite; ECB `TWR`=`FWN`+`HWN`,
`DE_HH_FWN`, `GSN`=`DIN`−`CON`):

| Parameter | Value | Role |
|-----------|-------|------|
| rho_w | 0.90 | Composite wealth-gap (`wealth_gap`) AR(1) smoothing |
| kappa_ph / kappa_fw / kappa_nfa | 1.00 / 0.50 / 0.00 | Housing / financial-stock / NFA loadings in the wealth composite (NFA leg off, see D3) |
| rho_fw | 0.802 | Financial-wealth **stock** gap (`fwstock_gap`) AR(1) revaluation ($t=13.7$) |
| alpha_fw_i / alpha_fw_y | −0.675 / 0.10 | `fwstock_gap` loadings on nominal-rate gap (equity/bond valuations fall with rates, $t=-2.56$, significant) / output gap |
| omega_sav | 0.10 | Saving-inflow weight into `fwstock_gap` (the SFC tie: saving accumulates into financial wealth) |
| w_sav_L / w_sav_T / w_sav_P | 0.71 / 0.12 / 0.10 | Labour / transfer / property income shares in the saving-rate gap `s_H_gap` (ABS 5206 shares) |
| c_share_sav | 0.88 | Consumption share in `s_H_gap` ($=1-$ AU saving ratio $\approx0.12$; closes `GSN`=`DIN`−`CON`) |

The arc adds the endogenous states `wt_H_real_gap`, `tr_H_real_gap`, `prop_H_real_gap`,
`fwstock_gap`, `wealth_gap`, and `s_H_gap`, plus the shocks `eps_wtH`, `eps_tr`, `eps_prop`,
`eps_fw` (consumption $c_{hat}$ pre-existing but heavily extended). In monetary IRFs the arc
de-mutes real-side transmission and pulls the output-gap trough early (production peak
$\hat y^{au}=-0.2718\%$ @ Q8 vs the old $-0.081\%$ @ Q4); a house-price boom now routes
`wealth_gap` $+0.67\%\to\ln C$ $+0.18\%$ @ Q8 $\to\hat y^{au}$ $+0.059\%$, all reverting.

### E.6 Native nominal aggregates

The model now declares native first-class nominal aggregates as a report-only overlay:
`ln_YEN`, `ln_CN`, `ln_IBN`, `ln_IHN`, `ln_GN`, `ln_XN`, `ln_MN` and the nominal trade balance
(price $\times$ quantity built from the corresponding real volumes and deflators). The full
nominal-P$\cdot$Q migration (endogenous nominal shares) is a separate, pending project and does
**not** yet feed the real block. The dd-levels machinery (trending I(1) levels carried alongside
the stationary gaps) is likewise present as bit-identical infrastructure (Phases 0–3) but the
gap$\to$levels conversion is not yet live in the production regime.

---




## Appendix F: Identification analysis

Driver: [`identification_analysis.m`](identification_analysis.m). The project's estimation methodology is single-equation OLS / constrained-OLS on each block (the full-system MCMC layer was retired under Phase L2); the HPD intervals reported below were retained from the earlier MCMC layer and are presented as a posterior-width identification *proxy*, not as the production estimates. Two approaches are reported.

### F.1 Dynare `identification` command — not run

Dynare 7.0's `identification` command requires analytic derivation of the model, which is **incompatible with `diffuse_filter`** — the filter setting used to handle the model's unit-root level accumulators (`ln_Q`, `ln_K`, `ln_C`, the FX-bearing `e_level`, `pcm_f_level`, `p_oil_usd_level`, and the dd-levels infrastructure carried alongside the gaps). The 373-endogenous / 553-parameter system (compiled at `-DREGIME=0`, the production VAR-expectation regime) is large; running the command produces:

> `ERROR: analytic derivation is incompatible with diffuse filter`

For Iskrev (2010) and Komunjer–Ng (2011) tests we would need either (a) a stationarised version of the model (replacing the level accumulators with their deviations from steady state), or (b) a future Dynare release that supports analytic derivation under diffuse filtering. Neither is in scope; we report the posterior-based identification proxy below instead.

### F.2 Posterior-width-based weak-identification flagging

For each of the 28 parameters carried in the earlier posterior layer, we report the 90% HPD interval (20,000 draws × 2 chains). Absolute HPD width is the headline measure of how much the data constrains the parameter; the normalised width (HPD width / |posterior mean|) is informative only when the posterior is well away from zero.

The 28-parameter posterior layer in Table F.1 predates the current 553-parameter, 5-way-industry, wealth/income→consumption specification — it is retained as a historical identification proxy for the core PAC error-correction speeds and Phillips/wage slopes that survive into the production model. The identification status of the newer income/wealth and saving-loop parameters (added with the 2026 wealth/income→consumption arc) is documented separately in §F.2.1 below, where it is read off single-equation $t$-statistics on the relevant ABS series rather than from joint posterior widths.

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

### F.2.1 Identification of the wealth/income→consumption arc

The income-, wealth-, and saving-loop parameters introduced with the 2026 consumption restructuring (Layers A–D; see §4.5) are not in the legacy posterior layer of Table F.1. They split cleanly into two identification classes, with status read off single-equation OLS on the relevant ABS series.

**Estimated and significant on AU data** (these are *data-identified*, not calibrated):

| Parameter | Block | Value | $t$-stat | Source / status |
|-----------|-------|-------|----------|-----------------|
| `rho_prop`     | property-income gap (Layer A) | 0.644  | 7.2   | ABS 5206 A2302916W; persistence sharply identified |
| `alpha_prop_ph`| property-income gap (Layer A) | 0.256  | 3.0   | housing/rent-valuation loading on `ph_gap`, **SIG** |
| `rho_fw`       | financial-wealth stock (Layer D-lite) | 0.802  | 13.7  | ABS 5232 A83722657A; very tightly identified |
| `alpha_fw_i`   | financial-wealth stock (Layer D-lite) | −0.675 | −2.56 | wealth falls with rates (equity/bond revaluation), **SIG** — the wealth channel of monetary policy |

These four carry their own $t$-statistics from single-equation regressions and are sharply enough identified to enter as estimates; `alpha_prop_y` (property-income procyclicality, 0.377, $t=1.1$) is correctly signed but weakly identified, so it is retained at its point estimate rather than constrained.

**Calibrated-small (weakly or not identified jointly, set conservatively):** the OCOR cointegrating wealth/income loadings `a_c_w = 0.05`, `beta_cl = 0.03` (labour permanent-income leg), `beta_ct = 0.02` (transfer leg) are calibrated to RBA marginal-propensity-to-consume-out-of-wealth anchors (Dvornak–Kohler), because the additive gap-space OCOR target cannot separate them from the dominant output-gap and rate channels in `c_hat` under AU sample length. `beta_cp = 0.0` (property leg in the target) and the symmetric SR `b_HtM_pr = 0.05` are the same Layer-A finding — the *property* leg into consumption is wrong-signed/insignificant on AU (gross −0.008, $t=-0.4$; net −0.044), so it is dropped from the target and held minimal in the short run. The income-process persistences `rho_wtH = 0.50`, `rho_tr` and the saving-loop weights (`omega_sav = 0.10`, `w_sav_{L,T,P} = 0.71/0.12/0.10`, `c_share_sav = 0.88`) are likewise calibrated structural-accounting (SFC) anchors rather than free estimates. Because these calibrated loadings are small and the underlying gaps revert (`rho_w = 0.90`, `rho_fw = 0.802 < 1`), they neither breach the Blanchard–Kahn stability band (max$|\mathrm{eig}(T)| = 1.0$ at REGIME=0) nor materially widen the identified-parameter set; the genuine LR cointegrating MPC enters only through the four data-identified parameters above plus the bounded calibrated wealth loading.

For completeness, the supply-side slopes that bound the wealth/income transmission are themselves sharply identified: the non-mining-market CES substitution elasticity `sigma_nm = 0.545` ($t = 12.9$) and the wage-Phillips slope `kappa_w = 34.32` (the ×100-units restatement of the significant OLS slope 0.3432, $t = -2.96$) are both well determined, so the de-muted monetary IRF (production −0.329% peak) does not rest on weakly-identified slopes.

<!-- ![Posterior densities for 28 parameters](identification_prior_posterior.png) — MCMC artifact, dropped under Phase L2 OLS methodology -->

*Figure F.1: Posterior densities (blue) from the earlier MCMC layer, with posterior mean (red dashed) and posterior mode (green solid). Most posteriors are unimodal and roughly symmetric; `eps_ih` and `eps_n` are the only parameters showing notable asymmetry consistent with weak identification.*

### F.3 What a future Dynare run would add

Given a stationarised version of the model without `diffuse_filter`, the following diagnostics would be available:

- **Iskrev (2010) rank test** at the estimated point (yes/no on local identification);
- **Komunjer–Ng (2011) test** for structural identification of the linear DSGE under partial-information assumptions;
- **Identification strength** (moment-condition based) for each parameter;
- **Pairwise collinearity matrix** — which parameter pairs are near-perfectly correlated under the model's mapping from parameters to moments, flagging redundancies the HPD-width approach cannot detect. This is a non-trivial concern after both the FX-bearing-level additions (where the LR cointegrating weights of the FX/trade ECMs are FR-BDF/wp1044-anchored precisely because AU data cannot separate them — see Appendix C.2) and the wealth/income→consumption arc (where the additive OCOR loadings `a_c_w`, `beta_cl`, `beta_ct` are calibrated rather than estimated precisely because they are collinear with the dominant output-gap and rate channels in the cointegrating consumption target `c_hat`; see §F.2.1).

These remain pending future work; the HPD-width proxy here is sufficient to flag which parameter magnitudes are well determined and which would benefit from additional data.

---



## Appendix G: Business Investment Exploration (the wp1044 PAC rejection on AU data)

This appendix tabulates the 11 specification variants of wp1044 Eq 46 tested in Phase L2 P1c, summarises the diagnostic for each, and lists the corresponding `data/pac_blocks/` artefact. The full prose narrative is in [`PAC_BI_AU_EXPLORATION.md`](../PAC_BI_AU_EXPLORATION.md) (10 sections); this appendix is a deliberately compact, self-contained summary. The rejection is stable across the industry split — which in the production model is now a five-way value-added partition (mining, non-mining market, non-market public, dwellings, agriculture): the PAC structure is rejected both on the aggregate non-dwelling GFCF series *and*, separately, on the ex-mining (non-mining) business-investment series introduced by the split (see Section G.6).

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

- the AU-driven E-SAT VAR state propagating into BI's PAC expectation (now carrying the full post-split block $(\hat{y}_{nm},\,q^m_{\text{gap}},\,\hat{y}^{nmk}_{\text{gap}},\,\hat{y}^{dw}_{\text{gap}})$ — non-mining-market, mining-capacity, non-market and dwellings gaps);
- the AU-estimated other PAC blocks feeding BI through the GDP identity / demand block;
- AU-sized shocks (`stderr eps_ib` AU-estimated);
- AU-specific commodity / mining-cycle shocks flowing through trade and the deflator block.

This is the standard small-open-economy approach when local data identifies poorly: the deep parameters are borrowed from a larger / better-identified economy and the country-specific dynamics enter through the rest of the model. See [`PAC_BI_AU_EXPLORATION.md`](../PAC_BI_AU_EXPLORATION.md) for the complete saga.

### G.6 The split confirms — not rescues — the rejection

The industry split provided the natural test of the "mining-sector dominance" hypothesis (Hypothesis B): split AU business investment into mining and non-mining components and re-test wp1044 Eq 46 on the cleaner non-mining (ex-mining) series. The result is that the **non-mining series also rejects the PAC structure**, so the rejection is not an artifact of the mining capex cycle contaminating the aggregate. Accordingly, the non-mining business-investment block in the production model retains the wp1044 calibration rather than an AU-estimated PAC, and the mining leg is handled by a separate thin, rate-insensitive error-correction equation (`dln_ib_m`, ECM speed $b_{0,ibm}=0.1269$, $t=-2.51$; rate sensitivity $\sigma_{ibm}=0$ — mining-investment domestic-rate sensitivity is dropped, insignificant $t=0.92$ and wrong-signed, so mining capex is rate-insensitive on AU data; capacity ratchet $\kappa^m_{qk}=0.51$ delivering decreasing returns the PEER-A way). The split that hosts this test is now five-way at the value-added frontier — mining ($w^{QN}_m=0.118$), non-mining market ex-agriculture ($w^{QN}_{nm}=0.583$), non-market public ($w^{QN}_{nmk}=0.185$), ownership of dwellings ($w^{QN}_{dw}=0.093$) and agriculture ($w^{QN}_{ag}=0.021$, carved from the non-mining market) — but the BI rejection is anchored on the mining vs non-mining-business split, which is the relevant cut for wp1044 Eq 46. A future extension could (i) lengthen the AU sample by splicing pre-1993 ANA data; (ii) extend the equation with a Bernanke–Gertler–Gilchrist financial-accelerator shock (the leverage-based accelerator now in the financial block is a partial step); (iii) test wp1044 on a longer FR sample to verify the mechanical sample-length effect.




## Appendix H: Methodology evolution (audit trail)

*This appendix records how the production calibration of §6 was reached. It is provenance, not current specification: where a number here differs from §6, §6 is authoritative. The trail runs in several arcs — (E1.1) the retired full-system Bayesian pipeline, (E1.2) the Phase L2 OLS audit, (E1.3–E1.5) the E-SAT-shadow architectural fixes and PAC policy-function regeneration, (E1.6) the trade-block oscillation diagnosis and the ABS Trend/SA data error, and (E1.8–E1.13) the 2026-06 generation: the industry five-way split, the four→three expectation-regime collapse, the wealth/income→consumption arc, the export/FX sign fixes, the nominal-aggregate and dd-levels infrastructure, and the re-pinned dimensions and IRFs.*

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

### E1.8 The industry split: two-sector → five-way GVA partition (2026-06)

The model described in earlier drafts of this paper was single-sector (then briefly two-sector, mining vs non-mining). It is now a **five-way value-added partition** with GDP formed as a VA-weighted sum of sector gross value added (`ln_QN_recon == ln_QN` to 4.6 × 10⁻¹³). The five blocks and their VA weights (`au_pac.mod`) are: **mining** `w_qn_m = 0.1180`; **non-mining market ex-agriculture** `w_qn_nm = 0.5830` (down from the 4-way 0.604 once agriculture was carved out); **non-market public** (health/education/government) `w_qn_nmk = 0.1849`; **ownership of dwellings** (a quasi-industry, "production of rent") `w_qn_dw = 0.0928`; and **agriculture** `w_qn_ag = 0.0213` (independent I-O cross-check 0.0217), carved from the non-mining market with an employment carve `share_n_ag = 0.026`.

The non-mining-market potential was promoted from a log-linear surrogate to a **genuine nonlinear CES aggregator** in which the elasticity `σ_nm = 0.545` (t = 12.9) bites in the production function rather than only in a first-order approximation (`f2d1614`); the mining, dwellings and non-market potentials were likewise given explicit level production functions (`877816a`, bit-identical at the linearisation point). The agriculture carve (PEER-A `GAG = GAGU + GRAIN`) was shipped report-only (`7e1a732`) then made live (`9f6c834`); the key fix was to read the *non-farm* potential into the employment-trend growth terms so that farm weather shocks do not move the aggregate employment trend (monetary IRF bit-identical). The dwellings quasi-industry follows the PEER-A Production-of-Rent block (`bf3ca76`). The recorded lesson from the carve-outs is again *additive narrowing*: subtract the narrowed sub-sector off the stable aggregate rather than renormalising by share.

The aggregation also changed shape. Under the **F2 gap-as-residual flip**, the realized output gap is the residual `yhat_au = ln_Q − ln_QN`, a production/demand hybrid, rather than a separately accumulated state. A trend-cointegration error-correction term (`θ_dem = 0.05`) ties demand to potential so that the residual gap cointegrates under permanent trend (population/TFP) shocks, and the wage-Phillips slack slope was rescaled to its significant OLS estimate (`κ_w = 34.32`, the ×100 units correction of the t = −2.96 estimate 0.3432).

### E1.9 The expectation regimes: four → three (2026-06)

Earlier drafts described **four** compile-time expectation configurations (VAR / O2 / Full-MCE / MCE-PAC) and characterised full mind's-eye (MCE) rational expectations as *catastrophic* (a ≈ −99% blow-up). Both claims are now retired. The configuration space was collapsed to **exactly three regimes** selected by a single `-DREGIME=N` switch (PVMODE is now derived from REGIME, with per-object overrides; the old "O2" label was retired):

- **REGIME=0 — VAR (backward, production headline):** purely backward beliefs; `max|eig(T)| = 1.000000`.
- **REGIME=1 — full-MCE:** every present-value object solved forward. This is now **bounded and gate-passing**, not catastrophic — the prior blow-up predated the 2026-06-09 `s_gap` re-specification (`α_s_uip = 0.15`), and once that was in place full-MCE solves cleanly and ≈ HYBRID.
- **REGIME=2 — HYBRID:** financial-market objects only forward (the `pv_i` / `pv_i_uip` / `pv_r_lh_gap` jumpers), with the real side and the PAC blocks left backward-VAR; `n_exp == nfwd = 3`, `max|eig| = 1.086982`.

`check_bk.m` now defaults to `-DREGIME=2`. The O2 and MCE-PAC narratives survive only as historical discussion; the live taxonomy is three regimes, and (see E1.13) the forward regimes are now *deeper* than VAR, not shallower.

### E1.10 The wealth/income → consumption arc (2026-06, the largest change)

The consumption block, previously a reduced-form target with no genuine long-run wealth channel, was rebuilt to carry the full ECB-MC household income-and-wealth structure in gap space, in four layers (the §4.5 rewrite). The arc was built and gate-verified incrementally and is fully on `main`.

- **Layer A — property income** (`6176bc1`; ABS 5206 = ECB `DE_HH_DINP`, dividends + rent + net interest): a `prop_H_real_gap` process with `ρ_prop = 0.644` (ABS 5206 series A2302916W, t = 7.2) and `α_prop_ph = 0.256` (t = 3.0, significant — housing/rent valuation), entering short-run consumption through a hand-to-mouth leg `b_HtM_pr = 0.05`.
- **Layer B — financial wealth** (`e398951`; ABS 5232 = ECB total-wealth `TWR = FWN + HWN`, equities/super): a financial-wealth gap, later renamed `fwstock_gap` when Layer D added the saving inflow.
- **Layer C — bounded OCOR** (`97ea418`): the substantive change. Wealth was moved out of the short-run consumption equation and into the **I(1) cointegrating target** `c_hat` (the ECB `DE_HH_OCOR` form), in an *additive gap-space* variant (not the ECB income−wealth levels normalisation): `c_hat += a_c_w·wealth_gap(−1) + β_cl·wt_H_real_gap(−1) + β_ct·tr_H_real_gap(−1) + β_cp·prop_H_real_gap(−1)`, with **a_c_w = 0.05** (effective cointegrating MPC `a_c_w/(1−ρ_c_aux) = 0.12`), **β_cl = 0.03** (labour permanent-income leg), **β_ct = 0.02** (transfer leg) and **β_cp = 0.0** (property leg dropped — wrong-signed and insignificant on AU data: gross −0.008 t = −0.4). This was shipped as a documented belief seam (no `h_pac_c` regeneration: the realized law loads the wealth/income gaps but the belief companion VAR does not). Wealth now has a genuine long-run cointegrating MPC for the first time.
- **Layer D-lite — the SFC saving→wealth loop** (`b9635c6`): a household saving-rate gap `s_H_gap = w_sav_L·wt + w_sav_T·tr + w_sav_P·prop − c_share_sav·ln_c_level` (= ECB `GSN = DIN − CON`, with `w_sav_L/T/P = 0.71/0.12/0.10` and `c_share_sav = 0.88 = 1 −` the AU saving ratio ≈ 0.12) feeds the financial-wealth *stock* `fwstock_gap = ρ_fw·fwstock_gap(−1) + α_fw_y·yhat_au(−1) + α_fw_i·(i_gap(−1)/100) + ω_sav·s_H_gap(−1) + ε_fw` (= ECB `DE_HH_FWN`, revaluation lag plus saving inflow), with `ρ_fw = 0.802` (t = 13.7), `α_fw_i = −0.675` (t = −2.56, significant — equity/bond valuations fall as rates rise) and the saving-inflow weight `ω_sav = 0.10`. This closes the income → saving → wealth accounting tie in gap space.

A key empirical correction is recorded here: the original short-run wealth term `α_c_w` was **retired** (set to 0 — the C1 step), because the ECB-MC specification puts wealth in the cointegrating target only; carrying it in both the target and the short-run equation double-counts. The earlier first-difference rejection of the wealth effect was itself a mis-specification — a wealth effect is a *level* effect — and the new level-spec OLS gives the correct sign. The composite `wealth_gap = ρ_w·wealth_gap(−1) + (1−ρ_w)·(κ_ph·ph_gap(−1) + κ_fw·fwstock_gap(−1) + κ_nfa·nfa_gdp(−1))` with `ρ_w = 0.90`, `κ_ph = 1.00`, `κ_fw = 0.50`, `κ_nfa = 0` (= ECB `TWR = FWN + HWN`; the NFA leg is off). The three income sources are the labour gap `wt_H_real_gap` (`ρ_wtH = 0.50`, `α_wtH_y = 0.50`), the transfer gap `tr_H_real_gap`, and the property gap of Layer A. The new endogenous states added by the arc are `wt_H_real_gap`, `tr_H_real_gap`, `prop_H_real_gap`, `fwstock_gap`, `wealth_gap` and `s_H_gap` (with `c_hat` heavily extended). The behavioural signatures: a house-price boom lifts `wealth_gap` ≈ +0.67% → `ln_C` +0.18% @ Q8 → `yhat_au` +0.059%; a financial-wealth boom lifts `ln_C` +0.032%; a labour-income boom raises saving and hence financial wealth +0.076% (all revert).

### E1.11 Export/FX sign fixes (2026-06)

Two long-standing export/FX defects were corrected. First, the short-run export-vs-FX coefficient `b3_x` was **changed from −0.3610 to +0.10** (`31fa92b`, the wp1044 theory value). The AU OLS estimate was wrong-signed and insignificant and was the source of two visible sign bugs — a depreciation made exports *fall*, and a commodity boom made GDP *contract* — and it inflated the NFA monetary response four-to-five-fold. Correcting it de-mutes monetary transmission (production peak −0.2568% → −0.2718%; HYBRID −0.30% → −0.43%) and restores the expected commodity and FX signs. Second, a **D2 FX competitiveness stabiliser** was added, `s_gap += −α_s_nfa·nfa_gdp(−1)` with `α_s_nfa = 0.002` (`51207b8`; the ECB `DE_NFAN` net-foreign-assets → FX → exports → NFA loop, small and calibrated). The contemporaneous **D3 channel was retired permanently** (`κ_nfa = 0`): the NFA → consumption link is rejected on AU data and is reversion-unsafe (it permanently shifts `nfa_gdp` under shocks, breaking gap reversion).

### E1.12 Nominal aggregates and the dd-levels infrastructure (2026-06)

Two infrastructure additions were shipped report-only (no live IRF impact yet). First, native first-class **nominal aggregates** `ln_YEN`, `ln_CN`, `ln_IBN`, `ln_IHN`, `ln_GN`, `ln_XN`, `ln_MN` and a nominal trade balance (`8dc5c46`); the heavier nominal-P·Q migration to endogenous nominal shares is a separate, pending project. Second, the **dd-levels machinery**: trending I(1) levels are now carried alongside the stationary gaps (the capital side at `g_y`, `4d27f2f`; the employment side at `g_pop`, `3c57210`; the deflator/FX block, `0109e8d`), as bit-identical scaffolding for an eventual log-deviation → trending-levels conversion. Production still runs in gap/deviation form; the conversion is not yet live.

### E1.13 Re-pinned dimensions and IRFs (2026-06-19)

The growth from these blocks moves every headline number. The model now declares **373 endogenous variables** (418 with auxiliaries), **80 exogenous shocks** and **553 parameters**, up from the 259 / 290-with-aux / 69 / 479 of the Jun-11 draft (which were themselves already several generations on from the 180 / 53 and 220 / 61 lineage). The production-regime stability is unchanged (`max|eig(T)| = 1.000000`, purely backward).

The production-regime monetary IRF was re-pinned from a fresh compile (`regime_irf_VAR.csv`, `gen_var_irfs.m`/`gen_paper_irfs.m`, and the BK reports), most recently **2026-06-22** after the ABS-data housing/consumption re-estimations (the inventory stock-EC, import Trend-fix and saving-share fixes): a 100 bp `eps_i` tightening now troughs at **ŷᵃᵘ = −0.329% @ Q8** and **ln Q = −0.324% @ Q7** (with `s_gap = −0.550% @ Q5`), superseding the 2026-06-19 vintage (ŷᵃᵘ −0.2718% / ln Q −0.2696%, s_gap −0.3832%) and the prior draft's −0.081% gap @ Q4 / −0.346% ln Q @ Q40. The wealth/income consumption arc, the `b3_x` export fix, and the ABS re-estimations together de-mute the real-side transmission and pull the trough early. The corresponding forward regimes are **full-MCE −0.465% @ Q6** and **HYBRID −0.482% @ Q8** (`s_gap ≈ −2.76%`/`−2.69% @ Q2`, `nfa_gdp` peak −1.23%/−1.17%). The ordering is **VAR < full MCE ≲ HYBRID**: both forward regimes amplify, HYBRID's financial-market jumpers most (−0.48%, deepest), while full MCE's *additional* real-side forward-smoothing only partly offsets the amplification, leaving it just shy of HYBRID but still deeper than the backward VAR (−0.46% vs −0.33%) — the forward channel is amplifying on net. (A transient 2026-06-21/22 report printed full-MCE *shallower* than VAR at −0.295%; that was a measurement artifact — commit `b9655bc`'s contemporaneous VA→CPI deflator identity had silently broken the full-MCE forward decision rule, so the IRF extractor's backward fallback dropped the forward leads and collapsed the jumpers to a near-VAR myopic value. The deflator is now a unified FR-BDF Eq-80 ECM serving all three regimes, restoring the genuine −0.465%.) A `gen_paper_irfs.m` units fix (the percent-class rate/inflation rows were spuriously ×100) accompanied this re-pin. The non-monetary signs are likewise now correct: a 10% commodity boom is expansionary (ŷᵃᵘ +0.23% @ Q4, slow capacity cycle peaking ≈ +0.27% @ Q21, with `s_gap −5.47% @ Q4`) rather than contractionary.

### E1.7 Provenance (git, on `main`)

- **P3.6 industry split** — `00aa810` (merge), `b22a479` (redesign / additive narrowing), `50de58d` (Phase-4 h-regen): endo 238 → 226.
- **P3.7 audit** — `9561881`…`94496d0`: 12 issues fixed (commodity-sign, mining-import double-count, ex-mining inv, stock/flow, clone targets, mining-ECM re-estimation, σ_nm deflator, …) plus the structural-lever tests (rate-sensitive mining inv and resource-export RER rejected; decreasing returns done the PEER-A way) and the commodity-currency channel.
- **FR-BDF pricing port** — `b44c418` (P-C) … `b5ad392` (merge): FX-bearing price-level infrastructure, the eight two-step ECMs, and permanent pass-through: endo → 220, shocks → 61.
- **Industry five-way split (2026-06)** — `bf3ca76` (dwellings Production-of-Rent quasi-industry), `7e1a732` / `9f6c834` (agriculture report-only then live carve), `db779d5` / `f2d1614` (non-mining-market potential → genuine nonlinear CES, σ_nm bites in the aggregator), `877816a` (mining/dwellings/non-market explicit level production functions): five-way GVA partition, GDP = VA-weighted sum.
- **Wealth/income → consumption arc (2026-06)** — `6176bc1` (Layer A property income), `e398951` (Layer B financial wealth), `97ea418` (Layer C bounded OCOR target), `b9635c6` (Layer D-lite SFC saving→wealth loop), `8340e65` (C3 forward-PV OCOR assessed cosmetic, not built).
- **Export/FX fixes (2026-06)** — `31fa92b` (b3_x −0.361 → +0.10), `51207b8` (D2 FX competitiveness stabiliser α_s_nfa = 0.002; D3 κ_nfa retire).
- **Nominal aggregates & dd-levels (2026-06)** — `8dc5c46` / `a173d42` (native nominal aggregates + offline reporting), `4d27f2f` / `3c57210` (capital/employment trending I(1) levels), `0109e8d` (deflator/FX trending-levels block): all bit-identical infrastructure.
- **Expectation-regime collapse (4 → 3)** — single `-DREGIME=N` switch (0 = VAR / 1 = full-MCE / 2 = HYBRID); PVMODE derived from REGIME; O2 retired; full-MCE bounded.

After these arcs the model declares **373 endogenous variables** (418 with auxiliaries), **80 shocks** and **553 parameters**.




## References

### Models and methodology

Brayton, F., Laubach, T., and Reifschneider, D. (2014). "The FRB/US Model: A Tool for Macroeconomic Policy Analysis." *FEDS Notes*, Board of Governors of the Federal Reserve System.

Lemoine, M., Turunen, H., Chahad, M., Lepetit, A., Zhutova, A., Aldama, P., Clerc, P., and Laffargue, J.-P. (2019). "The FR-BDF Model and an Assessment of Monetary Policy Transmission to the French Economy." *Banque de France Working Paper* No. 736. (Cited throughout as "wp736" / "FR-BDF".)

Dubois, É., Aldama, P., Bonnet, X., Lepetit, A., Lemoine, M., Mogliani, M., and Zhutova, A. (2026). "FR-BDF Reloaded: An Update of the FR-BDF Model after a Decade of Use." *Banque de France Working Paper* No. 1044. (Cited throughout as "wp1044". Provides the supply-block re-calibration method (§4.2.3), the full set of five PAC equation specifications (Eqs 16, 30, 35, 37, 46) that this paper replicates on AU data via the Phase L2 partial replication of §3.5, and the BI Table 3.5.13 calibration imported via Option 1 of §3.6 / §4.6.2.) Source PDF at [`references/FR-BDF-update.pdf`](../references/FR-BDF-update.pdf).

Adjemian, S., Brayton, F., and Zimic, S. (2024). "Solving semi-structural models with Dynare." Dynare reference manual and workflow notes for the `pac_expectation` / `cherrypick` / `aggregate` pipeline used to build `dynare/au_pac.mod` from per-block auxiliary `.mod` files (§3.4).

Adjemian, S., Bokan, N., Darracq Pariès, M., Müller, G., and Zimic, S. (2024). "ECB-(RE)BASE: Heterogeneity in expectation formation and macroeconomic dynamics." *European Central Bank Working Paper* No. 2965. (Cited as "ECB WP 2965" / "ECB-(RE)BASE". The model-consistent variant of ECB-BASE by the same ECB-BASE/Dynare-PAC team; runs bounded full and hybrid model-consistent expectations, with the monetary shock *dampening* (Figs 1, 3). Its three present-value-resolvent-bounding devices — trend pulled out of every PV sum, no explicit real-rate Euler channel, term-premium/foreign block kept exogenous — are the diagnostic basis for the D1/D2 fixes and the bounded full-MCE and HYBRID regimes of §7.3. Note that the early "full MCE intrinsically catastrophic / $\approx-99\%$" reading is *retired*: under the corrected UIP normalisation and the demoted real-rate channel ($\alpha_{c,r}=0$), the same family's two divergences are removed and full MCE is bounded and gate-passing, as the team's own runs are.)

Angelini, E., Bokan, N., Ciccarelli, M., Lalik, M., and Zimic, S. (2025). "The ECB-Multi Country Model: A semi-structural model for forecasting and policy analysis for the largest euro area countries." *European Central Bank Working Paper* No. 3119. (Cited throughout as "ECB-MC" / "wp3119". Source PDF at [`references/ecb-mc.pdf`](../references/ecb-mc.pdf). The multi-country semi-structural PAC sibling of ECB-BASE; its Appendix E (German `DE` block) equations and Appendix F variable definitions are the per-domain template the wealth/income→consumption arc of §4.5 ports into gap space — specifically the household other-consumption cointegrating target `DE_HH_OCOR`, the household income decomposition `DE_HH_DINL/DINT/DINP` (labour/transfer/property, with property = dividends + rent + net interest), the total-wealth identity `DE_HH_TWR = DE_HH_FWN + DE_HWN` (financial + housing net worth), the financial-wealth stock law `DE_HH_FWN` (revalued lag + net-lending inflow), the saving-rate identity `DE_HH_GSN = DIN − CON`, and the net-foreign-assets competitiveness loop `DE_NFAN` (§4.5, §4.8). ECB-MC also supplies the bottom-up Divisia-GDP / residual-identity-gap convention used in the five-way value-added split and the gap-as-residual flip of §4.1.)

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

Dvornak, N. and Kohler, M. (2007). "Housing Wealth, Stock Market Wealth and Consumption: A Panel Analysis for Australia." *Economic Record*, 83(261), 117–130 (originally *RBA Research Discussion Paper* 2003-07). Source for the Australian marginal-propensity-to-consume-out-of-wealth anchor (~0.03–0.04) used to calibrate the OCOR cointegrating-target wealth loading $a_{c,w}=0.05$ (effective long-run MPC $a_{c,w}/(1-\rho^c_{aux})=0.12$) of §4.5.1, after the AU first-difference wealth-effect regression came back wrong-signed and the level-spec OLS gave the correct positive sign but only at $t=0.69$ (so the channel is calibrated to this RBA anchor rather than free-estimated). The same anchor supports the housing leg of the composite wealth gap $\kappa_{ph}=1.00$.

### Data sources

Australian Bureau of Statistics (2024). "Australian National Accounts: National Income, Expenditure and Product." Cat. No. 5206.0. Quarterly, seasonally adjusted. In addition to the expenditure aggregates and CVM volumes, the Household Income Account of this release supplies the income-decomposition series for the wealth/income→consumption arc of §4.5: the property-income gap (dividends + imputed rent + net interest received, the ECB-MC `DE_HH_DINP` source; Series ID A2302916W) used to estimate $\rho_{prop}=0.644$ ($t=7.2$) and $\alpha_{prop,ph}=0.256$ ($t=3.0$), and the gross-disposable-income shares $w^{sav}_{L,T,P}=0.71/0.12/0.10$ and consumption share $c^{share}_{sav}=0.88$ used in the saving-rate-gap identity $s^H_{gap}$.

Australian Bureau of Statistics (2024). "Australian National Accounts: Finance and Wealth (Household Balance Sheet)." Cat. No. 5232.0. Quarterly household financial-asset and net-worth series. Source for the financial-wealth (equities + superannuation) stock used in the Layer-B/Layer-D-lite financial-wealth gap `fwstock_gap` of §4.5.7 (Series ID A83722657A): the estimated persistence $\rho_{fw}=0.802$ ($t=13.7$) and the significant policy-rate revaluation loading $\alpha_{fw,i}=-0.675$ ($t=-2.56$). It combines with the housing-price gap into the composite wealth gap (the ECB-MC total net worth `DE_HH_TWR = FWN + HWN`) of §4.5.6 at weight $\kappa_{fw}=0.50$.

Australian Bureau of Statistics (2024). "Australian National Accounts: Capital Stock and Capital Consumption (Tables 47, 48)." Cat. No. 5204.0. Annual factor-share series used for CES supply-side estimation.

Australian Bureau of Statistics (2024). "Residential Property Price Indexes: Eight Capital Cities." Cat. No. 6416.0. Used for the housing-price gap (`ph_gap`) from 2003Q3 onward; spliced back to 1959Q3 using a long-history Australian house-price series with chained growth rates anchored at the 2003Q3 overlap.

Australian Bureau of Statistics (2024). "Wage Price Index, Australia." Cat. No. 6345.0. Quarterly index, SA Private+Public All industries — used as the wage-inflation observable in §6.4.

Bank for International Settlements (2024). "Effective Exchange Rate Indices." BIS REER / NEER series for AUD.

Fair Work Commission (2024). "Annual Wage Review." Final decisions 2010–2024. Institutional source for the CPI-indexation channel in AU wage-setting (affects approximately 15% of the workforce — award rates plus award-floor enterprise agreements).

Reserve Bank of Australia (2024). "Statistical Tables: F1 (interest rates), F11 (mortgage rates), G3 (commodity prices)." Quarterly time series, 1976–2024.

Australian Bureau of Statistics (2025). "Private New Capital Expenditure and Expected Expenditure, Australia." Cat. No. 5625.0. Quarterly chain-volume measures, seasonally adjusted, by industry. Mining vs non-mining split obtained via Series IDs A3515875V (mining buildings + structures) and A124798315W (non-mining); used to prepare the Phase L3 mining-vs-non-mining BI hypothesis test referenced in §5.3 and Appendix G. Downloaded artefacts in `data/abs_rba/abs_5625_*.xlsx`; documentation in `data/abs_rba/abs_5625_README.md`.


