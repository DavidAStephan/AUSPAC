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

In the headline 100bp tightening, the long yield jumps $+0.104\%$ on impact ($i^{10Y}$, Q1) and reverts fully by Q200 (neutrality).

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

$$s\_gap_t = \rho_s\, s\_gap_{t-1} - \alpha_s\, pv^{uip}_t + \alpha_s\,(\tilde{\pi}_t - \tilde{\pi}^{US}_t) - \beta_{s,tot}\, pcom\_gap_t + \varepsilon^s_t$$

with $\rho_s = 0.775$, $\alpha_s = 0.15$, $\beta_{uip} = 0.92$, and the commodity-currency loading $\beta_{s,tot} = 0.0624$ (**AU OLS**, $t = 3.10$, on the world-US\$ commodity-price gap $pcom\_gap$; estimated as part of the P3.7 commodity-transmission work). The standard NPV form (unit coefficient on the rate gap, $\beta_{uip}$ on the continuation) leaves $pv^{uip}$ undamped on impact: under the forward recursion and the model's Taylor-rule persistence $\lambda_i = 0.9576$, the impact value is $pv^{uip}(0)\approx i_{gap}(0)/(1-\beta_{uip}\lambda_i)\approx 8.4\cdot i_{gap}(0)$, so the spot AUD internalises a large multiple of the contemporaneous policy-rate gap. Under the VAR regime the recursion is backward AR(1) and the peak appreciation is delayed by 10–15 quarters relative to Hybrid/MCE — the FR-BDF-style Hybrid > VAR amplification documented in §7.2.

The added $-\beta_{s,tot}\, pcom\_gap_t$ term makes the AUD appreciate with world commodity prices (commodity-currency channel). It is small but correctly signed and is one of the levers that delivers the coherent commodity-boom response: a 10% commodity-price boom appreciates the AUD by $s\_gap\approx -2.88\%$ at its Q8 trough.

Sign convention: $s\_gap > 0$ is AUD depreciation; higher AU rates appreciate the AUD. Steady state $pv^{uip}_{SS} = 0$, $s\_gap_{SS} = 0$ (PPP in the long run); under both the 100bp monetary shock and the permanent-FX shock $s\_gap$ reverts to $\approx 0$ by Q200 (real neutrality).

#### 4.10.5 Household bank lending rate (FR-BDF eq 68)

The mortgage rate adjusts sluggishly to the long bond rate:

$$i^{LH}_t = \rho_{LH}\, i^{LH}_{t-1} + (1 - \rho_{LH})(i^{10Y}_t + spread_{LH}) + \varepsilon^{LH}_t$$

with $\rho_{LH} = 0.9133$ — **AU OLS** in the constrained form $(i^{LH}_t - i^{10Y}_t) = \rho_{LH}(i^{LH}_{t-1} - i^{10Y}_{t-1}) + c$ on the RBA F5 standard variable mortgage rate ($t = 34.9$, $R^2 = 0.91$, $N = 127$; previously calibrated at $0.97$). Standard variable rates track the cash rate with substantial lag because of fixed-rate and discount carve-outs in the mortgage book. The spread $spread_{LH} = 0.40\%$ quarterly (~1.6% annual) is **left calibrated** at its steady-state level (the OLS-implied spread is $0.517$, recorded for a future SS recalibration).

#### 4.10.6 Housing prices (FR-BDF eq 69)

Real housing-price growth follows an AR(1) with demand and rate channels:

$$\Delta \ln P^H_t = \rho_{ph}\, \Delta \ln P^H_{t-1} + \alpha_{ph,y}\, \hat{y}_t + \alpha_{ph,r}\, \tilde{i}_{t-1} + \varepsilon^{ph}_t$$

$$ph\_gap_t = 0.98\, ph\_gap_{t-1} + \Delta \ln P^H_t$$

with $\rho_{ph} = 0.6$, $\alpha_{ph,y} = 0.15$, $\alpha_{ph,r} = -0.7$ (calibrated; AU OLS on a real-house-price series is deferred). The price gap $ph\_gap$ accumulates the growth deviations and feeds the housing-investment block. The orphan price-spread term $b_{ph,ih}\,ph\_gap_{t-1}$ in the housing-investment ECM was zeroed in the Phase-L2 audit ($b_{ph,ih}=0$, previously a calibrated $0.0099$): there is no AU $p^{SH}/p^{IH}$ series to identify it, and the Tobin's-Q price channel of wp1044 §4.6/Eq 67 is the intended replacement.
