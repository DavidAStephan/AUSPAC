## 7. Model Properties (IRFs)

> **Scope note.** Every IRF, peak, and pass-through quoted in this section is regenerated from the **live two-sector, FR-BDF-pricing production model** in `dynare/au_pac.mod` on Dynare 7.0-arm64 / MATLAB R2026a, not from the single-sector draft. The model solves with the Blanchard–Kahn condition satisfied — decision rule solved, $n_{\exp}=5$ explosive eigenvalues, $\max|\text{eig}|=1.08726$, $\max|\text{steady state}|=0$ (pure gap/deviation model), $\lambda_{\text{hyst}}=0$ so the long run is money-neutral (`check_bk_report.txt`, manifest §1). PAC block parameters are estimated by iterative OLS on block-specific structural equations (the wp1044 methodology, §4); shock standard deviations are calibrated from OLS residuals. Headline numbers are read from `validate_wave1_report.txt` (100bp monetary, H=200) and `paper_irf_peaks.txt` (per-shock peaks); the permanent-FX pass-through is from `permanent_fx_irf_report.txt`. Where a number traces to a redraft sibling section the manifest reference is given inline (`paper_redraft_manifest.md`).

### 7.1 Steady state

At the balanced growth path (gap model, all growth rates $=0$):

#### Table 7.1: Steady-state values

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

Because the model carries pure gaps and deviations, $\max|\text{steady state}|=0$ to machine precision; the levels reported above are the (non-zero) nominal anchors that the deviation variables are read against. The four-way GVA potential partition (§4.2: mining 0.118, non-mining market 0.604, non-market public 0.185, dwellings 0.093) re-aggregates to the single-sector potential exactly — the reconciliation residual $\max_t|\ln QN^{\text{recon}}-\ln QN| \approx 4.6\times 10^{-14}$ over the commodity IRF (§4.2, `verify_p37_report.txt`) — so the steady state is unchanged by the disaggregation.

#### 7.1.1 Long-run convergence to balanced growth path

To verify that the model is well-behaved under no shocks — that the gap variables converge to zero and the level variables follow their deterministic trends — we run the linearised decision rule forward from off-steady-state initial conditions with all shocks set to zero. Because the model is solved to first order, an off-SS initial state is mathematically equivalent to a sum of impulses, so the convergence paths are visualised directly from the model's long-horizon (H=200) IRFs. Across the headline experiments below, every gap variable returns to within floating-point noise of zero by Q200 — $\ln Q$ @Q200 $=+0.00118$, $\hat{y}^{au}$ @Q200 $=+0.00001$, $\pi^{au}$ @Q200 $\approx 0$ under the 100bp monetary shock (`validate_wave1_report.txt`) — confirming BK stability and convergence to the balanced growth path with no cyclical instability or divergence.

### 7.2 Monetary policy transmission (the headline)

Following the wp736 Section 6.2 protocol, we assess a 100 basis point annualised monetary-policy tightening ($=0.25$ quarterly percentage points). At order $=1$ IRFs scale linearly: they are computed from Dynare's 1-s.d. responses multiplied by $0.25/\sigma_{\varepsilon^i}$, i.e. a scale of $\approx 2.26$ (`paper_irf_peaks.txt`). The walkthrough describes the single-regime policy-function architecture of §3.4 — the current production model.

#### 7.2.1 Impulse responses

![Monetary policy IRFs](paper_artifacts/irf_eps_i_v3.png)

*Figure 7.1: AU-PAC responses to a 100bp annualised monetary-policy tightening (scale $=0.25/\sigma_{\varepsilon^i}\approx 2.26$), all key variables, regenerated from the two-sector FR-BDF-pricing model (BK satisfied, $n_{\exp}=5$, $\max|\text{eig}|=1.08726$).*

#### Table 7.2: Peak IRF — 100bp annualized monetary tightening (live two-sector FR-BDF-pricing model)

GDP and growth-rate variables in % deviation from baseline (FR-BDF convention); inflation and yield variables in annualised pp. Activity peaks are read within the first 40 quarters; the final column reports the Q200 level (the long-run-neutrality check). All values from `validate_wave1_report.txt` and `paper_irf_peaks.txt` (manifest §2.1–§2.2).

| Variable | Peak (Q1–Q40) | Quarter | Q200 level (neutrality) |
|----------|---------------|---------|-------------------------|
| **Real GDP ($\ln Q$)** | **−0.1148%** (trough) | Q10 | **+0.00118 ≈ 0** |
| Output gap ($\hat{y}^{au}$) | **−0.0791%** (trough) | Q10 | +0.00001 |
| CPI inflation ($\pi^{au}$, y/y) | **−0.0242 pp** | Q8 | −0.00000 |
| VA-price inflation ($\pi^Q$, y/y) | +0.0142 pp | Q1 | — |
| Consumer-deflator inflation ($\pi^c$) | −0.0304 pp | Q8 | — |
| Consumption growth ($\Delta\ln C$) | −0.0408% | Q1 | — |
| Business-inv. growth ($\Delta\ln I^B$) | −0.0524% | Q8 | −0.00001 |
| Housing-inv. growth ($\Delta\ln I^H$) | −0.0520% | Q4 | +0.00000 |
| Employment growth ($\Delta\ln N$) | −0.0103% | Q5 | — |
| Employment level ($\ln N$) | −0.16243% | Q12 | +0.00001 |
| Business-inv. level ($\ln I^B$) | −0.46025% | Q14 | +0.00009 |
| Housing-inv. level ($\ln I^H$) | −0.20124% | Q10 | −0.00005 |
| Wage inflation ($\pi^w$, y/y) | −0.0371 pp | Q8 | −0.00000 |
| Exchange rate ($s^{gap}$, %) | **−0.9896%** | Q8 | −0.00037 |
| 10Y yield (annualised) | **+0.1044 pp** | Q1 | +0.00002 |

**Headline result.** A 100bp monetary tightening produces an $\ln Q$ trough of **−0.115% @Q10** and a CPI ($\pi^{au}$) response of **−0.024% @Q8**, with **full long-run neutrality** — every level reverts to $\approx 0$ by Q200. This is the project's falsifiable headline and it differs from the single-sector draft on two counts. First, the real-GDP trough is **shallower** (−0.115% vs the draft's −0.144%, a $\approx 21\%$ dampening; §5.6): the dampening comes from the rate-insensitive mining sector ($\sigma_{ibm}=0$, §4.2.3), the acyclical public and dwellings potential, and the P3.2 capital double-count fix — none visible in any single behavioural block, and none breaking money-neutrality. Second, the **CPI channel is now correctly signed and sized** (−0.024% vs the broken −0.003% of the dead-ERPT reduced forms): the FR-BDF pricing port (§4.9) restored consumer-level FX pass-through, so the response propagates through the genuine consumption-deflator ECM and the border-price ECMs rather than through the retired contemporaneous flow terms (the −8.59 OLS pathology of §4.9.2).

#### 7.2.2 Channel-by-channel walkthrough

The aggregate **−0.115% real-GDP** trough (Q10), **−0.079% output-gap** trough (Q10), and **−0.024 pp CPI** decline (Q8) decompose across the transmission channels of Table 2.2. Under the equation-by-equation OLS calibration the direct consumption rate channel is near-zero (the L2 SA estimates give a HtM coefficient $b_1=-0.182$, t=$-2.14$, and no significant direct impact-rate sensitivity; `results_consumption.txt`, manifest §3.2), and transmission operates primarily through the exchange rate ($s^{gap}\,-0.99\%$) and investment.

**(i) Term structure and WACC.** The 10Y yield rises **+0.104 pp on impact** because the term-structure NPV (eq. 48) $i^{10y}_t = (1-\kappa_{10})\,i_t + \kappa_{10}\,\mathrm{E}_t[i^{10y}_{t+1}] + s^{10y}_t$ with $\kappa_{10}=0.97$ internalises the expected mean-reverting cash-rate path on impact. The 10Y yield enters the weighted-average cost of capital (eq. 49) via the term-debt weight; the remaining cost-of-capital absorption goes through the bank-lending and equity-cost spreads, which now widen through the AU-estimated leverage accelerator ($\kappa^{LB}_{\text{lev}}=0.0115$, $\kappa^{BBB}_{\text{lev}}=0.0191$; manifest §3.5) rather than an output-gap proxy.

**(ii) User cost of capital and business investment.** WACC enters the user-cost identity $UC^K_t = WACC_t + \delta_K - (\pi^{IB}_t - \pi^Q_t)$. The higher user cost lowers the desired capital stock through the **non-mining** CES first-order condition with the re-sliced elasticity $\sigma_{nm}=0.545$ (the DFD-deflated estimate, t=12.88, replacing the GDP-IPD artifact of 0.118; §4.2 / manifest §3.4). Aggregate business-investment growth troughs at **−0.052% @Q8** and the level $\ln I^B$ at −0.46% @Q14. Because aggregate business investment is now the share-weighted composite $\Delta\ln I^B = 0.79\,\Delta\ln I^B_{nm} + 0.21\,\Delta\ln I^B_m$ (§5.3), only the non-mining leg carries cost-of-capital structure; the mining leg is rate-insensitive ($\sigma_{ibm}=0$) and contributes nothing to the monetary response.

**(iii) Mortgage rate and housing investment.** Australia's variable-rate mortgage market passes cash-rate changes through quickly to $i^{LH}$ with smoothing $\rho_{LH}=0.913$ (t=34.9, `results_financial.txt`, manifest §3.5). The household-investment PAC equation absorbs the higher mortgage rate via its long-run target and the cyclical accelerator. Housing-investment growth troughs at **−0.052% @Q4**, and the level $\ln I^H$ continues to decline through the horizon (trough −0.20% @Q10) — the longest-lagged response in the demand block, consistent with Australia's outsized housing-construction cycle.

**(iv) Exchange rate (forward-NPV UIP plus commodity currency).** UIP is written $s^{gap}_t = \rho_s\,s^{gap}_{t-1} - \alpha_s\,pv^{i}_{uip,t} + \alpha_s\,(\pi^{au}_{gap}-\pi^{us}_{gap}) - \beta_{s,tot}\,pcom^{gap}_t + \varepsilon^s_t$, where $pv^{i}_{uip}$ is the forward NPV of the policy-rate gap and the commodity-currency term $\beta_{s,tot}=0.0624$ (t=3.10, on the *world* US-dollar commodity price; `results_rer_commodity.txt`, manifest §3.5) is inactive under a pure monetary shock. The forward recursion lets the spot AUD internalise the expected rate path immediately, and $s^{gap}$ troughs at **−0.99% @Q8**. The appreciation depresses export volumes and dampens imports through the trade ECMs (§4.8); net trade contributes a small early-quarter negative to GDP.

**(v) Permanent income and consumption.** Under the L2 OLS calibration the consumption block's direct rate sensitivity is small: $b_0=0.231$ (ECM speed, t=2.98), $b_1=-0.182$ (HtM, t=$-2.14$), a permanent-income PV loading $\alpha_1=-126.7$ (t=$-3.57$) and a freely-estimated PAC coefficient $\beta_{PAC}=1.564$ (t=2.33; `results_consumption.txt`, manifest §3.2). Consumption growth troughs at **−0.041% @Q1** — a general-equilibrium income effect via the output gap feeding the permanent-income target rather than a direct rate response. This remains the headline OLS finding: Australian consumption does not respond *directly* to interest rates in the wp1044 structural equation, so monetary transmission operates primarily through the exchange rate and investment.

**(vi) Wage–price spiral.** Wage inflation troughs at **−0.037 pp @Q8**, driven by the CPI-passthrough channel $\gamma_w\,\pi^c$ with the BK-constrained estimate $\gamma_w=0.866$ (the constrained wage Phillips, $\lambda_w=0.084$, $\kappa_w=0.541$, sum binding at 0.95; `results_wage_phillips_constrained.txt`, manifest §3.3); the consumer-deflator $\pi^c$ falls −0.030 pp @Q8 (a genuine response now that the consumption ECM is live, §4.9.5). VA-price inflation ($\pi^Q$) ticks **up +0.014 pp on impact** through the ULC cost-push channel before the demand-side deflationary forces dominate. The CPI Phillips itself identifies only persistence ($\lambda_\pi=0.257$, t=2.76; output-gap, VA-price and import channels insignificant; `results_cpi_phillips.txt`, manifest §3.3) — the documented "AU flat Phillips" — so the bulk of the −0.024% CPI response comes from the restored FX/import pass-through rather than a steep activity slope.

Together the channels transmit monetary policy primarily through the **exchange-rate channel** ($-0.99\%$) and the **cost-of-capital / investment channels** (business-inv. growth $-0.052\%$, housing-inv. growth $-0.052\%$), with a near-zero direct consumption rate channel — a striking contrast to DSGE models where intertemporal substitution in consumption is typically the dominant mechanism.

#### 7.2.3 Comparison with the RBA's model suite

A useful external benchmark is the RBA's own model suite, surveyed in Mulqueeney, Ballantyne and Hambur (2025, RBA Bulletin, April), which reports the response to a 100 bp cash-rate increase across four Australian models — Beckers (2020) VAR, MARTIN (the semi-structural workhorse), DINGO (the DSGE), and Murphy (an external benchmark) — and decomposes transmission into exchange-rate, asset-price/wealth, savings-and-investment, and cash-flow channels.

#### Table 7.3: AU-PAC vs RBA model suite, 100bp cash-rate increase

Peak GDP / output-gap and inflation responses. Mulqueeney et al. (2025) report year-ended inflation effects in percentage points; AU-PAC's quarterly CPI peak ($\pi^{au}=-0.0242$ @Q8) is converted to a year-ended equivalent by multiplying by 4 ($\approx -0.097$ pp). AU-PAC values from `validate_wave1_report.txt` / manifest §2.1.

| Model | Peak GDP fall | Peak quarter | Peak inflation fall (y/y, ppt) |
|---|---|---|---|
| Beckers (2020) VAR | −1.5% | ~Q4 | −0.40 to −0.50 |
| MARTIN (semi-structural) | −0.45 to −0.50% | Q4 | −0.10 to −0.15 |
| DINGO (DSGE) | −0.60 to −0.75% | Q5–7 | −0.20 |
| Murphy (external) | −0.30% | Q4 | −0.40 to −0.50 |
| **AU-PAC (OLS calibration, this paper)** | **−0.115%** | **Q10** | **−0.097** |

AU-PAC's peak GDP magnitude sits at the bottom of the RBA suite, for four reasons, the first two now sharpened by the two-sector split:

1. **Supply-side disaggregation dampens transmission ($\approx 21\%$).** The shallower −0.115% trough (vs the single-sector −0.144%) is a genuine cross-block result (§5.6): the rate-insensitive mining sector ($\sigma_{ibm}=0$), the acyclical public and dwellings potential, and the P3.2 capital double-count fix together dampen the response without breaking money-neutrality. This is a structural Australian feature — roughly an eighth of GVA (mining 0.118) is by construction outside the cash-rate channel.

2. **Non-mining CES with $\sigma_{nm}=0.545$.** The re-sliced non-mining elasticity (DFD-deflated, t=12.88; §4.2 / manifest §3.4) lets firms reallocate factors readily, so factor prices move less to clear a given demand shortfall — a higher CES elasticity *dampens* the output response when the wage-price-spiral feedback is small ($\kappa_w$ small for AU, §3.3).

3. **Estimated PAC coefficients remain moderate.** The L2 OLS estimates (manifest §3.2) give error-correction speeds in $\approx[0.23,0.60]$ (consumption 0.231, VA-price 0.258, employment 0.480, housing 0.600), AR coefficients in $[0.09,0.35]$, and the near-zero direct consumption rate sensitivity ($b_1=-0.182$) removes the strongest demand-side channel. Business investment additionally retains wp1044's deep parameters because it structurally rejects strict PAC on AU data (R²$=0.09$, §5.3).

4. **Linearised gap formulation.** AU-PAC's output is $\hat{y}^{au}$, the *gap* from a slowly-moving balanced-growth path; RBA models report responses against the baseline level. The peak-gap reading is therefore a lower bound on the cumulative GDP impact.

**Timing.** RBA models report peak effects "around one to two years" (Q4–Q8). AU-PAC's troughs sit at Q10 — just beyond the upper end of that range, broadly comparable to MARTIN/DINGO's horizon. **Exchange-rate channel.** Mulqueeney et al. (2025, Graphs 6–7) attribute 25–67% of the GDP response and one-third to two-thirds of the inflation response in MARTIN/DINGO to the exchange-rate channel; AU-PAC's UIP channel works in the same direction (AUD appreciation $-0.99\%$ @Q8) and, given the near-zero consumption channel, the exchange-rate weight in AU-PAC is even larger proportionally. **Cash-flow channel.** The RBA finds the aggregate cash-flow channel small; under AU-PAC's OLS calibration the consumption direct-rate channel is effectively absent, making AU-PAC *more* consistent with that finding than a Bayesian-regularised calibration would be. **Verdict.** AU-PAC's output-gap trough (−0.079% @Q10) and real-GDP trough (−0.115% @Q10) are the smallest peak demand response among comparable Australian models, reflecting PAC adjustment-cost frictions, the supply-side disaggregation, and the OLS calibration that lets AU data speak without Bayesian regularisation. AU-PAC sits within the "diversity supports more robust policymaking" spirit (Mulqueeney et al. 2025, p. 11) rather than aiming to match the average. Refinements that would narrow the gap include the financial-block extensions (NFC leverage accelerator, DSR-based mortgage block; manifest §3.5) and rate-channel identification from RBA OIS-surprise data.

### 7.3 Permanent exchange-rate pass-through

A capability the gap model previously lacked, and the central deliverable of the FR-BDF pricing port (§4.9), is a well-defined **permanent** exchange-rate pass-through. The price-bearing levels — non-energy import, energy import, export, non-mining VA, and consumer prices — are carried as random-walk accumulators off the gap manifold and driven by a permanent depreciation shock $\varepsilon^e_{perm}$ that is **orthogonal to the monetary shock** $\varepsilon^i$. Pass-through is the price level @Q200 divided by the permanent FX move (FX normaliser @Q200 $=1.00001$). All values from `permanent_fx_irf_report.txt` (manifest §2.3).

#### Table 7.4: Permanent FX pass-through (+1-std permanent depreciation, $\varepsilon^e_{perm}$)

| Price level | @Q40 | @Q200 | **pass-through @Q200** | Governing ECM (block) |
|---|---|---|---|---|
| Energy import $p^{M,e}$ | +0.8049 | +0.8051 | **0.805** | oil-in-AUD, $b_{sr}=0.80$ (P-B) |
| Export $p^{X}$ | +0.6627 | +0.6880 | **0.688** | commodity-in-AUD, $b^{px}_{sr}=0.56$ (P-E) |
| Import (non-energy) $p^{M,ne}$ | +0.6107 | +0.5713 | **0.571** | $b^{pm}_{sr}=0.55$, t=$-15.1$ (P-D) |
| **Consumer $p^{C}$** | +0.1647 | +0.1509 | **0.151** | $\omega_{pc}=0.23$ import weight (P-A) |
| VA price (non-mining) $pQ_{nm}$ | +0.0275 | +0.0253 | **0.025** | $\theta_{rer}=0.0067$, t=5.0 (P-F) |

**Real-neutrality is confirmed.** Under the same permanent FX shock the real economy is untouched: $\ln Q$ @Q200 $=+0.00001$, $s^{gap}$ @Q200 $=+0.00001$, $\hat{y}^{au}$ @Q200 $=+0.00000$ — only the nominal levels move permanently.

The shape of the table is the result, and it is the price-side view of the cross-block ERPT asymmetry developed in §5.4. **Border ERPT is fast and near-complete**: energy 0.81, export 0.69, non-energy import 0.57, with the short-run FX pass-throughs that produce them the strongest, best-identified coefficients in the deflator block (import $b_{sr}=0.55$ at t$=-15.1$; export $b_{sr}=0.56$ at t$=27.3$; `results_import_price_ecm.txt`, `results_export_price_ecm.txt`, manifest §3.1). Pass-through is genuinely **low only at the consumer level (0.151) and on domestic value added (0.025)**. Both low numbers are mechanical consequences of AU-validated structural shares: the consumer figure is the $\omega_{pc}=0.23$ import weight in the consumption deflator (free Step-1 estimate 0.20 validating the FR-BDF weight, $a_{vapq}=0.858$ t$=59.7$; `results_consumption_deflator_ecm.txt`, §4.9.5), and the VA figure is the very slow real-RER ECM speed $\theta_{rer}=0.0067$ (t=5.04, `results_va_price_rer_ecm.txt`) operating on a domestic-content aggregate. This resolves the §0.P3.7 "FX→CPI $\approx 0$" diagnosis: that finding was always a *downstream-of-the-border* phenomenon — border pass-through is near-complete, and what is low is the domestic-content share that insulates the consumer basket. With the consumer channel restored to 0.15, the 100bp monetary CPI response is the −0.024% of §7.2.

A caveat carried honestly from the estimation (manifest §3.1, Open Issue 2): the four new ECM *speeds* and *short-run* pass-throughs are AU-estimated and (except the borderline export speed) strongly significant, but the *long-run cointegrating weights* are FR-BDF-anchored where the $\sim$55-year foreign-price trend leaves the Engle–Granger ADF statistics borderline ($-1.5$ to $-2.8$ against a $-3.4$ threshold). The pass-through magnitudes above should be read with that imposition in mind.

### 7.4 Impulse responses to other shocks

All shocks are sized at policy-relevant magnitudes rather than 1 s.d. At order $=1$ IRFs scale exactly by the ratio target/$\sigma_{\text{shock}}$. Peaks are from `paper_irf_peaks.txt` (manifest §2.2).

#### 7.4.1 Foreign demand shock ($\varepsilon^{q,us}$) — 1pp US output gap

![Foreign demand shock](paper_artifacts/irf_eps_q_us_v3.png)

*Figure 7.2: 1pp US output-gap shock (scale $=1.0/\sigma_{q,us}\approx 0.90$). Real GDP $\ln Q$ peaks at **+0.136% @Q4** and the output gap at +0.097% @Q4; business-investment growth peaks at +0.087% @Q4 and export growth lifts via the trade ECM. CPI is mildly higher ($\pi^{au}\,+0.009\%$ @Q2) and the AUD depreciates slightly ($s^{gap}\,-0.136\%$ @Q12). The impulse routes mostly through direct trade rather than the housing channel.*

#### 7.4.2 Government spending shock ($\varepsilon^g$) — 1% of GDP

![Government spending shock](paper_artifacts/irf_eps_g_v3.png)

*Figure 7.3: 1% of GDP government-spending shock (scale $=1.0/\sigma_g\approx 3.33$). The output gap peaks at **+0.802% @Q10** and real GDP at **+1.187% @Q11** — a peak GDP multiplier above unity — with business-investment growth +0.481% @Q7 and a small exchange-rate appreciation ($s^{gap}\,-0.184\%$ @Q17) providing partial crowding-out. Imports rise as domestic demand pulls in foreign goods through the income-elasticity channel of the trade ECM (§4.8). The above-unity multiplier reflects the real-side ECM speeds and the domestic-demand feedback, and may warrant a sensitivity check on the government-spending share.*

#### 7.4.3 Commodity price shock ($\varepsilon^{pcom}$) — 10% increase

![Commodity price shock](paper_artifacts/irf_eps_pcom_v3.png)

*Figure 7.4: 10% commodity-price increase (scale $=10/\sigma_{pcom}\approx 3.33$). Real GDP $\ln Q$ rises slowly to **+0.141% @Q40** (mildly expansionary), the AUD appreciates ($s^{gap}\,-2.88\%$ @Q8 via the estimated commodity-currency channel $\beta_{s,tot}=0.0624$), and the shock is strongly inflationary on impact ($\pi^{au}\,+0.80\%$ @Q1, $\pi^Q\,+1.30\%$ @Q1, $\Delta\ln I^B\,+0.371\%$ @Q2).*

The commodity row is now **coherent and the right sign** — the single-sector draft had a commodity boom *contracting* GDP by −0.441% @Q13 (the #1 audit bug); the two-sector supply block (§4.2) routes the boom to GDP through the mining *supply* side, where it belongs. But the boom is **muted** for Australian domestic demand, and the muting is a genuine cross-block diagnosis (§5.5), not a residual error: the GDP response (+0.14%) sits below the +0.25–0.35% that representative-agent AU DSGEs report (Gibbs–Hambur–Nodari, RDP 2018-04; Rees–Smith–Hall, RDP 2015-07). The chain a boom needs to lift domestic demand is broken at three independently-estimated, honestly-AU joints: (i) the **household terms-of-trade income channel is dead** ($\lambda_{toti}=0$, t=$-0.50$ in matched form; `results_tot_fiscal_channels.txt`, manifest §3.5) — mining is $\sim$80%-foreign-owned and import-heavy, so the windfall leaks abroad; (ii) the **fiscal windfall is not recycled procyclically** (the spending-on-commodity loading is wrong-signed, t$\approx-1.3$); and (iii) **consumer-level FX pass-through is low** (the §7.3 / §5.4 link, 0.15), so the AUD appreciation only partially disinflates and lifts real income. The honest conclusion — AU commodity transmission to households is weak because of foreign mining ownership, a dead ToT-income channel, a non-recycled fiscal windfall, and low consumer ERPT — is the one place the model deliberately diverges from both published AU DSGEs, and the divergence is a feature of Australian transmission rather than a modelling error. An optional symmetric-CPI refinement (routing food/energy CPI off the non-mining VA deflator and adding an FX offset) would tame the hot $\pi^{au}$ but would not make GDP expansionary, because the FX→real-income channel is genuinely weak (manifest Open Issue 3).

#### 7.4.4 Cost-push shock ($\varepsilon^{pQ}_{nm}$) — 1pp non-mining VA-price inflation

![Cost-push shock](paper_artifacts/irf_eps_pQ_nm_v3.png)

*Figure 7.5: 1pp non-mining VA-price cost-push shock (scale $=1.0/\sigma_{pQ}\approx 1.43$). The non-mining VA-price block absorbs $\varepsilon^{pQ}_{nm}$ into $\pi^Q$ on impact (**+0.688 pp @Q1**, with general-equilibrium amplification above the unit shock) and into the CPI gap (**$\pi^{au}\,+0.078$ pp @Q1**, $\pi^c\,+0.119$ pp @Q3). Under the flat AU Phillips and high policy smoothing the real-activity response is small: real GDP $\ln Q$ troughs at only **−0.037% @Q12** and the output gap at −0.026% @Q11, with $s^{gap}$ near-flat (+0.025% @Q5).*

Two AU institutional features distinguish this from the FR-BDF benchmark (wp736 §5.2.6 reports −0.45% real GDP at Q8 in France). First, **very high policy smoothing** ($\lambda_i$ high for AU vs wp1044's 0.89) means even a structurally correct CPI signal cannot translate into a sharp short-horizon tightening. Second, the **AU CPI Phillips is flat** ($\lambda_\pi=0.257$, output-gap/VA/import channels insignificant; `results_cpi_phillips.txt`, §3.3), so the VA→CPI passthrough is weak. Together these produce a real-GDP response to a +1pp cost-push that is muted relative to FR-BDF: CPI rises on impact and the policy rate tightens with a lag (the qualitative pattern matches FR-BDF), but the near-zero real-activity magnitude reflects the AU institutional features (flat Phillips, weak VA→CPI passthrough, high policy smoothing).

#### 7.4.5 Term premium shock ($\varepsilon^{tp}$) — 100bp annualized

![Term premium shock](paper_artifacts/irf_eps_tp_v3.png)

*Figure 7.6: 100bp annualised term-premium shock (scale $=0.25/\sigma_{tp}=5.0$), feeding the 10Y yield through eq. 48 (+0.250 pp @Q1) without a short-rate move. The financing-cost effect now reaches the real side through the amplified demand blocks: real GDP $\ln Q$ troughs at **−0.101% @Q8**, the output gap at −0.070% @Q8, business-investment growth at −0.047% @Q6, and consumption growth at −0.042% @Q1, with $\pi^Q\,+0.034$ pp on impact — modest relative to the direct cash-rate shock but no longer floating-point noise. The term-premium AR is the AU-estimated $\rho_{tp}=0.881$ (t=22.0, `results_financial.txt`, manifest §3.5), replacing the prior 0.98 calibration.*

#### 7.4.6 Output-gap overview — all shocks (policy-relevant sizes)

![Output gap overview](paper_artifacts/irf_overview_output_v3.png)

*Figure 7.7: Output-gap responses to all shocks at policy-relevant sizes (monetary 100bp, foreign demand 1pp, government 1pp, commodity 10%, TFP 1 s.d., term premium 100bp), regenerated from the live two-sector FR-BDF-pricing model.*

### 7.5 Summary of model properties

The IRFs above establish four properties of the production model that the single-sector draft could not. (1) **Monetary transmission is dampened and money-neutral**: a 100bp tightening troughs at $\ln Q\,-0.115\%$ @Q10 and reverts fully to zero by Q200, the dampening attributable to the supply-side disaggregation (§5.6). (2) **The CPI channel is restored**: $\pi^{au}\,-0.024\%$ flows through genuine deflator ECMs rather than the dead-ERPT reduced forms. (3) **Exchange-rate pass-through is permanent, real-neutral, and asymmetric**: fast at the border (0.57–0.81), low at the consumer (0.15) and on domestic VA (0.025). (4) **Commodity dynamics are coherent and the right sign** but honestly muted for domestic demand. Every magnitude in this section traces to the live model (BK satisfied, $n_{\exp}=5$, $\max|\text{eig}|=1.08726$) and to a committed artifact, and the activity variables all satisfy long-run neutrality at Q200.
