### 4.11 Government, GDP identity, and currency–commodity coupling (FR-BDF Sections 4.9–4.10)

This section closes the demand block. It states the fiscal rule, the expenditure GDP identity, and the way that identity now feeds the *non-mining* output gap under the industry split; it then presents the production-side four-way gross-value-added (GVA) reconciliation that the split introduced; and it documents the commodity-currency term added to the real exchange rate. The Rounds 4–8 calibrated extensions and the Bayesian-expectation consolidation that appeared in earlier drafts of this section have been superseded by the industry split (§§2–3) and the FR-BDF pricing port (§4) and are no longer part of the production model; they are retired in §4.11.6.

#### 4.11.1 Fiscal rule (eq. 42)

$$\Delta \ln G_t = \rho_g \Delta \ln G_{t-1} + \phi_g \, \hat{y}^{au}_t + \varepsilon^g_t$$

with $\rho_g = 0.85$ and $\phi_g = -0.10$. The rule is countercyclical: a positive aggregate output gap shaves government-spending growth. A $1\,\text{pp}$ government-spending shock is expansionary, lifting $\ln Q$ to a peak of $+1.187\%$ at Q11, with the AUD depreciating mildly ($s^{gap}\,-0.184\%$) and a negligible CPI response ($\pi^{au}\,-0.007\%$) — the Keynesian demand multiplier feeds output before it touches prices.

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

$$s^{gap}_t = \rho_s\,s^{gap}_{t-1} - \alpha_s\,\widetilde{\imath}^{uip}_t + \alpha_s\,(\pi^{au,gap}_t - \pi^{us,gap}_t) - \beta_{s,tot}\,\widetilde{pcom}_t + \varepsilon^s_t,$$

where the final term, $-\,\beta_{s,tot}\,\widetilde{pcom}_t$ with $\beta_{s,tot} = 0.0624$, is the commodity-currency channel added in the audit. The pure-UIP exchange rate of the predecessor model missed the well-documented appreciation of the AUD with world commodity prices; the coefficient is estimated as the elasticity of the real AUD (the log trade-weighted-index HP gap, in percentage points) to the model's commodity gap $\widetilde{pcom}_t$, an AR($\rho_{pcomgap}=0.92$) accumulator of $\Delta \ln pcom_t$. The regression uses the **world** US-dollar commodity price (GRCPAIUSD), not the A\$ index, because the latter embeds the exchange rate and yields a spurious negative loading; on the world price the estimate is $\beta_{s,tot} = +0.0624$ ($t = 3.10$, $R^2 = 0.053$, $N = 175$), robust to using the one-quarter lag of the commodity gap ($+0.050$, $t = 2.45$) and to the consistent-filter HP-gap ($+0.22$, $t = 5.9$) and cointegrating-levels ($+0.107$, $t = 6.7$) specifications. The term enters $s^{gap}$ with a *minus* (a rise in $s^{gap}$ is a depreciation in the model's convention), so a commodity boom raises $\widetilde{pcom}_t$, pushes $s^{gap}$ down, and appreciates the AUD — cheapening imports, lifting real income, and disinflating, consistent with the resource-exporter benchmark.

The channel is visible in the headline IRFs. A $10\%$ commodity-price boom (§4) appreciates the AUD to a trough of $s^{gap}\,-2.88\%$ at Q8 and is mildly expansionary, with $\ln Q$ drifting up to $+0.14\%$ by Q40 and on-impact inflation of $\pi^{au}\,+0.80\%$ — the corrected sign relative to the pre-audit value of $\ln Q\,-0.441\%$ at Q13, where the broken demand-side double-subtraction made a boom contractionary. The muted magnitude of the GDP response is itself a substantive AU finding (weak commodity-to-household transmission), documented in the open-economy section.

#### 4.11.6 Retired material (Rounds 4–8 extensions and expectation consolidation)

Earlier drafts of this section documented six calibrated "Rounds 4–8" extensions (a foreign policy-rate process, a demographic trend, a three-way tax decomposition, a market/non-market VA split, and three RBA-style nowcasters), together with a Bayesian-expectation "consolidation" that wired the new shocks into the PAC policy-function coefficients and re-validated the cached MCMC posterior. None of that material survives in the production model and it is removed here:

- The **market/non-market VA split** (former Round 7) is subsumed by the richer four-way GVA partition of §2 and the reconciliation identity above; it is no longer an identity bolted onto a single $\hat{y}^{au}$.
- The **Bayesian-expectation consolidation** and all $h_{pac}$ cherrypicking against cached MCMC posteriors are obsolete: the project moved from MCMC to single-equation OLS estimation, and the belief-VAR $h$-vectors are now regenerated under the split's $\hat{y}^{nm} + q^{m,gap}$ state (§3), not under the retired tax/demographic states.
- The remaining calibrated nowcasters and foreign policy-rate auxiliaries are not part of the estimated core and are not carried into the redraft; any future re-introduction would enter through the open-economy/foreign block rather than this identity.

The substantive content that this section now carries — the fiscal rule, the expenditure identity, the additive narrowing into the non-mining gap, the production-side reconciliation, and the commodity-currency term — reflects the live model on `main`.
