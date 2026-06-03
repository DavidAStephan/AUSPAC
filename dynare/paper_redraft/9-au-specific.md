## 9. Australia-Specific Features

AU-PAC departs from the FR-BDF template in five ways that reflect genuine features of the Australian economy rather than estimation convenience: variable-rate mortgage transmission, an exchange-rate pass-through (ERPT) deflator system, a commodity-currency channel in the real-exchange-rate equation, an endogenous RBA policy rule, and the US as the foreign bloc. The first three are the substantive market-structure innovations; the last two are closures that AU shares with most open-economy DSGEs. Two of these features — the FR-BDF two-step ERPT deflator system and the commodity-currency term — are recent additions and are documented here in full; the deflator architecture is described at its primary location in §4.9, and this section collects the Australia-specific implications.

### 9.1 Variable-rate mortgages

Australia's predominantly variable-rate mortgage market creates the strongest housing channel among all demand components. The mortgage lending rate ($i^{LH}$) adjusts toward the 10-year rate plus a spread,

$$i^{LH}_t = \rho_{LH}\, i^{LH}_{t-1} + (1-\rho_{LH})\,(i^{10y}_t + s^{LH}) + \varepsilon^{LH}_t,$$

with persistence $\rho_{LH} = 0.913$ estimated from RBA F5 standard-variable-rate data (constrained spread form on `FILRHLBVS`, $N = 127$, $t = 34.9$, $R^2 = 0.91$) and a steady-state spread of $s^{LH} = 0.40\%$ quarterly. The estimated persistence implies a half-life of approximately 8 quarters — substantially faster than the prior calibrated value of 0.97 would have implied (≈ 23 quarters), and consistent with the rapid pass-through of policy-rate changes to household budgets that variable-rate mortgages produce. The housing-investment target is directly sensitive to the mortgage-rate gap ($\kappa_{mort} = 0.048$), and the housing auxiliary equation carries a large interest-rate loading ($a_{ih,i} = -0.15$).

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

Real neutrality is confirmed: under the same permanent FX shock $\ln Q$, $\hat{s}$, and $\hat{y}^{au}$ all return to ≈ 0 at Q200 (only nominal levels move permanently). The asymmetry is the key Australia-specific finding: **border pass-through is fast and near-complete** (import 0.57, energy 0.81, export 0.69), while pass-through is genuinely *low* only at the **consumer** level (0.15, via the 0.23 import weight in $\pi^c$) and on **domestic value added** (0.025). This carries correctly the documented stylised fact of low *consumer-price* ERPT in Australia, without the earlier model's pathology of zero *border* pass-through. As a direct consequence, the restoration of consumer-level FX pass-through lifts the headline-CPI response to a 100 bp tightening from a broken $-0.003\%$ to $-0.024\%$.

> **Note on identification.** The Engle–Granger ADF statistics on the cointegrating residuals are borderline for all four new ECMs ($-1.84$ to $-2.77$, against the conventional $-3.4$ threshold), because the ~55-year foreign-price trend prevents Australian data from separating the long-run weights cleanly. The model therefore imposes the FR-BDF long-run cointegrating weights, while estimating the error-correction *speeds* and *short-run* pass-throughs on AU data — all of which (except the borderline export speed) are strongly significant.

### 9.3 Commodity-price and commodity-currency channels

Australia is a net commodity exporter, so commodity prices enter as a supply-side shock to the mining sector (the income channel runs through the export deflator and terms of trade). Commodity prices follow an exogenous AR(1) process,

$$\Delta \ln P^{com}_t = \rho_{pcom}\, \Delta \ln P^{com}_{t-1} + \varepsilon^{pcom}_t,$$

with $\rho_{pcom} = 0.42$ estimated from IMF / RBA commodity-price data, reflecting the high quarterly volatility of Australia's broad commodity basket. The price feeds the export deflator and the world-price-taker mining VA deflator, and accumulates into the commodity gap `pcom_gap` (an AR(0.92) accumulator) that drives the mining-supply block.

A **commodity-currency channel** has been added to the real-exchange-rate equation, which was previously a pure UIP relation with no terms-of-trade term. The elasticity of the real AUD to the *world* (US-dollar) commodity price is estimated at

$$\beta_{s,tot} = 0.0624 \quad (t = 3.10),$$

regressing the real-AUD gap on the model's `pcom_gap` (the World series `GRCPAIUSD` is used rather than the AUD-denominated index, which embeds the exchange rate and gives a spurious negative sign; the cointegrating-levels and HP-gap variants give $+0.107$ ($t = 6.7$) and $+0.22$ ($t = 5.9$) respectively). The term enters as $\hat{s}_t \mathrel{-}= \beta_{s,tot}\,\widehat{pcom}_t$ (with $\hat{s}$ up denoting depreciation), so a boom appreciates the AUD. With this channel a 10% commodity-price boom appreciates the real exchange rate by $-2.88\%$ at Q8 — the correct sign and a plausible upper-end magnitude.

The macroeconomic implication is a deliberately *muted* commodity transmission. Under the current model a 10% commodity-price boom is mildly expansionary ($\ln Q$ rising slowly to $+0.14\%$ at Q40), strongly inflationary on impact ($\pi^{au}\;+0.80\%$, VA-price inflation $\pi^Q\;+1.30\%$), with the AUD appreciating. This is weaker than published representative-agent AU DSGEs (which place GDP at $+0.25$ to $+0.35\%$), and the divergence is a substantive Australia-specific result, not a residual error. Three estimated facts break the textbook terms-of-trade transmission to households: (i) the household terms-of-trade income channel is empirically dead, $\lambda_{toti} = 0.0$ ($t = -0.50$, matched form), consistent with mining being roughly 80% foreign-owned and import-heavy in its capital expenditure, so that the windfall leaks abroad; (ii) consumer-level ERPT is low (0.15, above), so the AUD appreciation barely lowers consumer prices and so produces little real-income gain; and (iii) the fiscal windfall is not recycled procyclically (the corporate-tax-revenue gap loads on the commodity gap at $+0.24$, $t = 3.8$, but discretionary government spending does not, $t = -1.1$, wrong-signed). The model therefore carries an asymmetry worth flagging: commodity-price rises pass through to headline CPI strongly via the food and energy sub-indices, while the offsetting FX appreciation does not, so a boom is simultaneously inflationary and only weakly expansionary.

This calibration was reached after testing three structural levers drawn from the peer AU models models as hypotheses on Australian data rather than imposing them. Rate-sensitive mining investment (the PEER-B Tobin's-q lever) was rejected — mining capital expenditure is insensitive to both the policy rate and the real long rate ($\sigma_{ibm} = 0$). A separate resource-export real-exchange-rate elasticity was not warranted (Australian resource volumes are price-taking and capacity-bound). Decreasing returns to mining capital were implemented the PEER-A way: PEER-A has no fixed factor (only PEER-B does), so the mining capital elasticity was estimated jointly with labour and set to $\kappa_{qk,m} = 0.51$ (down from 1.0), with a capital-augmenting productivity term in the capacity ratchet.

### 9.4 Endogenous monetary policy

AU-PAC's short rate is set endogenously by an RBA Taylor rule responding to AU inflation and the output gap. This closes a policy feedback loop — demand shock → output gap → Taylor rule → interest rate → demand components → output gap — producing endogenous stabilisation. The estimated rule has inertia $\lambda_i = 0.958$, an inflation weight $\alpha_i = 0.300$, and an output weight $\beta_i = 0.084$. Long-run monetary neutrality holds throughout: under a 100 bp tightening all real and nominal levels revert to ≈ 0 by Q200, and the same neutrality is preserved under the permanent-FX experiment of the deflator system above (the FX accumulators are orthogonal to the policy shock).

### 9.5 US as foreign bloc

The US enters as the foreign bloc in the Expectation Satellite (E-SAT). The AU–US demand spillover ($\delta = 0.20$) captures the trade and financial channel linking US conditions to Australia, with the US output gap following an estimated AR(1) process ($\lambda_{q,us} = 0.806$) and US inflation a stationary process ($\lambda_{\pi,us} = 0.653$); the latter influences Australian import prices and exchange-rate dynamics through the deflator and UIP blocks.

---
