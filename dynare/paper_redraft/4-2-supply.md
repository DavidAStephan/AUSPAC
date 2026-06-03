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

$$pcom^{gap}_t = \rho_{pcomgap}\,pcom^{gap}_{t-1} + \Delta\ln P^{com}_t, \qquad \rho_{pcomgap} = 0.92$$

with $tot^{gap}_t \equiv pcom^{gap}_t$ as a reporting alias for the mining terms of trade. The persistence is calibrated.

**(ii) Mining utilisation gap.** A supply-driven, persistent AR(1) around mining capacity with a small (insignificant) commodity response, estimated on AU data (`results_mining_supply.txt`, `au_pac.mod:1518`):

$$q^{m,\text{gap}}_t = \rho_{qm}\,q^{m,\text{gap}}_{t-1} + \psi_{qm}\,pcom^{gap}_t + \varepsilon^{q_m}_t, \qquad \rho_{qm}=\mathbf{0.6274}\ (t=10.52),\ \ \psi_{qm}=\mathbf{0.0199}\ (t=0.94)$$

The commodity loading $\psi_{qm}$ is insignificant (t<1): mining VA is essentially capacity-determined, not demand-determined. Under the OLS-over-calibration discipline the estimate is written back verbatim and flagged as honest-but-weak; the residual std $\sigma_{\varepsilon q_m}=0.03$ remains a placeholder.

**(iii) Mining investment — a commodity-driven, rate-insensitive ECM.** Mining investment error-corrects toward a Tobin's-q-type target $\widehat{ib}^m_t = \theta_{ibm}\,pcom^{gap}_t - \sigma_{ibm}\,i^{gap}_t$ (`au_pac.mod:1620-1622`):

$$\Delta\ln I^B_{m,t} = b^{0}_{ibm}\bigl(\widehat{ib}^m_{t-1} - \ln I^B_{m,t-1}\bigr) + b^{1}_{ibm}\,\Delta\ln I^B_{m,t-1} + b^{3}_{ibm}\,\Delta\ln P^{com}_t + \varepsilon^{ib_m}_t$$

re-estimated in the model's ECM form (audit #6, `results_mining_investment_ecm.txt`): ECM speed $b^{0}_{ibm}=\mathbf{0.1408}$ ($=-a_3$, t=−2.24/−2.94 on the level error-correction term), target loading $\theta_{ibm}=\mathbf{0.9444}$ (so the data commodity loading is $b^{0}_{ibm}\theta_{ibm}=0.133$), growth persistence $b^{1}_{ibm}=0.0289$ (t=0.35, insig), and short-run commodity response $b^{3}_{ibm}=0.1207$ (t=1.20). Crucially, the **domestic-rate sensitivity is set to zero**: $\sigma_{ibm}=\mathbf{0.0}$. The rate gap was insignificant and wrong-signed in the full ECM (t=0.92; the implied $\sigma_{ibm}=-27.8$ is absurd), and a structural-lever re-test against the *real long* rate was also insignificant (t=−0.76, `results_mining_structural_tests.txt`). Australian mining capex is genuinely rate-insensitive — this is the principal reason the disaggregation dampens, rather than amplifies, the monetary transmission.

**(iv) Mining capital and the capacity ratchet.** Mining capital follows a perpetual-inventory law at the mining depreciation rate (`au_pac.mod:1630-1632`):

$$\Delta\ln K^m_t = (1-\delta_{K,m})\,\Delta\ln K^m_{t-1} + \delta_{K,m}\,\Delta\ln I^B_{m,t}, \qquad \delta_{K,m}=\mathbf{0.0154}\ (\text{PIM} \approx 6\%\text{/yr})$$

and mining potential grows with a four-quarter-lagged capital ratchet (`au_pac.mod:1641-1642`):

$$\Delta\ln Q^{*,m}_t = \kappa^{QK}_m\,\bigl(\Delta\ln K^m_{t-4} + \Delta\ln TFP_t\bigr), \qquad \kappa^{QK}_m=\mathbf{0.51}$$

Two features distinguish this from a naive constant-returns capacity rule, and both follow the **PEER-A route to decreasing returns** identified in the peer AU models comparison (§4.2.7). First, $\kappa^{QK}_m=0.51<1$ imposes **decreasing returns to reproducible mining capital**. PEER-A (unlike PEER-B) has *no* fixed factor; it achieves decreasing returns through a CES capital share below one (lumping the resource rent into capital) plus a capital-augmenting efficiency. The mining capital-share estimate (`results_mining_capital_elasticity.txt`) gives a reproducible-capital elasticity of $0.514$ (t=18.6 in levels), which sits squarely in the PEER-B-implied reproducible-capital range of 0.42–0.59 once the resource rent is netted out. Second, the $+\Delta\ln TFP$ term is the **capital-augmenting productivity** trend (PEER-A's `effminc`), the user's route to the fixed-factor effect *without* an explicit fixed-factor state. The construction is steady-state-invariant ($\Delta\ln K^m=\Delta\ln TFP=0$ at SS), and under commodity or monetary shocks $\Delta\ln TFP\approx 0$, so the IRF is governed by $\kappa^{QK}_m\,\Delta\ln K^m_{t-4}$.

**(v) Mining VA, employment, and deflator (reporting).** Mining VA is potential plus utilisation, $\ln Q^m_t = \ln QN^m_t + q^{m,\text{gap}}_t$ (`au_pac.mod:1669`); mining employment is a thin, no-PAC output-derived series $\ln N^m_t = \ln N^m_{t-1} + n^{Qm}\,\Delta\ln Q^m_t$ with the elasticity $n^{Qm}=0.2241$ **relabelled as calibrated** (audit #10 — there is no estimation script behind it; mining is capital-intensive, so it feeds the employment composite only at share 0.02). The mining VA deflator is a **world-price-taker** rule with full commodity pass-through and no domestic anchor (`au_pac.mod:1679`):

$$\pi^{Q}_{m,t} = \rho_{pQm}\,\pi^{Q}_{m,t-1} + \alpha_{pQm}\,\Delta\ln P^{com}_t + (1-\rho_{pQm}-\alpha_{pQm})\,\bar\pi^{au}_t, \qquad \rho_{pQm}=0,\ \alpha_{pQm}=1$$

so $\pi^{Q}_{m,t}=\Delta\ln P^{com}_t$ exactly (both calibrated; mining is a price-taker on the world market).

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
| Mining utilisation-gap AR | $\rho_{qm}$ | **0.6274** | t=10.52 (AU OLS) | `results_mining_supply.txt` |
| Utilisation←commodity gap | $\psi_{qm}$ | **0.0199** | t=0.94 (insig; verbatim) | `results_mining_supply.txt` |
| Commodity-gap persistence | $\rho_{pcomgap}$ | 0.92 | calibrated | `au_pac.mod:1096` |
| Mining-inv ECM speed | $b^{0}_{ibm}$ | **0.1408** | t=−2.24/−2.94 (=−$a_3$) | `results_mining_investment_ecm.txt` |
| Mining-inv target loading | $\theta_{ibm}$ | **0.9444** | $b^0\theta=0.133$ | `results_mining_investment_ecm.txt` |
| Mining-inv rate sensitivity | $\sigma_{ibm}$ | **0.0** | dropped (t=0.92 wrong-sign; long-rate t=−0.76) | `results_mining_*.txt` |
| Mining-inv growth persist. | $b^{1}_{ibm}$ | 0.0289 | t=0.35 (insig; verbatim) | `au_pac.mod:1112` (re-est. ECM form) |
| Mining-inv $\Delta\ln P^{com}$ | $b^{3}_{ibm}$ | 0.1207 | t=1.20 | `au_pac.mod:1113` (re-est. ECM form) |
| Mining depreciation | $\delta_{K,m}$ | **0.0154** | PIM ~6%/yr | `results_mining_supply.txt` |
| Mining capital elasticity | $\kappa^{QK}_m$ | **0.51** | $k_K=0.514$, t=18.6 (levels) | `results_mining_capital_elasticity.txt` |
| Mining VA deflator pass-thru | $\alpha_{pQm}$ | 1.0 | calibrated (world-price taker) | `au_pac.mod:1166` |
| Mining VA deflator persist. | $\rho_{pQm}$ | 0.0 | calibrated | `au_pac.mod:1167` |
| Mining employment elasticity | $n^{Qm}$ | 0.2241 | calibrated (relabelled, audit #10) | `au_pac.mod:1162` |
| Non-mining CES capital share | $\alpha_{nm}$ | **0.35** | calibrated prior | `au_pac.mod:1126` |
| Non-mining CES elasticity | $\sigma_{nm}$ | **0.545** | t=12.88, R²=0.61 (DFD-deflated) | `results_ces_nm_deflator_retest.txt` |
| Non-mining ULC pass-through | $\gamma^{nm}_{ULC}$ | **0.3543** | $=(1-\alpha_{nm})\sigma_{nm}$ | `au_pac.mod:901` |
| Non-mining UCK pass-through | $\gamma^{nm}_{UCK}$ | **0.1908** | $=\alpha_{nm}\sigma_{nm}$ | `au_pac.mod:902` |
| Mining inv-flow weight | $w^{IB}_m$ | 0.21 | mining GFCF flow share, CVM | `au_pac.mod:1138` |
| Mining capital-stock weight | $w^{K}_m$ | 0.247 | K_mining/K_market FY2022-23 | `build_market_sector_capital.py` |
| Resource-export gross share | $w^{X}_{res}$ | 0.513 | mining export share by gross value | `au_pac.mod:1134` |

#### 4.2.6 The commodity-transmission diagnosis (audit headline)

The two-sector split was driven by a sign-level defect in the single-sector treatment. Under the pre-audit specification a +10% commodity-price boom **contracted** GDP (ln_Q **−0.441% @Q13**, `INDUSTRY_SPLIT_AUDIT_2026-06-02.md`) while consumption, investment, employment and inflation all rose — internally incoherent and the wrong sign for a commodity exporter. The cause was the one-sided resource-export phantom drag in the gap law (§4.2.2). With that term removed, mining VA reaching GDP through the supply side, and the mining block re-estimated, the commodity IRF is now **coherent and the right sign** (`paper_irf_peaks.txt`): a 10% commodity boom is **mildly expansionary** ($\ln Q$ rising slowly to **+0.14% @Q40**), strongly inflationary on impact ($\pi_{au}$ **+0.80%**, $\pi_Q$ **+1.30%**), with the AUD appreciating ($s^{gap}$ **−2.88% @Q8**), and is real-neutral in the long run.

The honest finding is that **Australian commodity→domestic-demand transmission is genuinely weak**. The boom is muted (ln_Q +0.14%) relative to representative-agent AU DSGEs that report +0.25–0.35% (Gibbs–Hambur–Nodari RDP 2018-04; Rees–Smith–Hall RDP 2015-07), because those models assume a domestic resource owner and meaningful consumer exchange-rate pass-through. Three load-bearing AU facts deliver the muted response, and each is an honest estimate rather than a tuning choice:

- **The household terms-of-trade income channel is dead.** $\lambda_{toti}=0.0$ (t=−0.50 on the matched form, `results_tot_fiscal_channels.txt`); the windfall does not flow to consumption.
- **Mining is rate-insensitive and import-heavy**, with ~80% foreign ownership, so the windfall leaks abroad rather than financing domestic capex.
- **The fiscal windfall is not recycled** (the corporate-tax gap responds to commodities at +0.24, t=3.8, but government spending does not, t=−1.1 wrong-signed).

A commodity-currency channel is added to the real exchange rate to carry the AUD appreciation (`results_rer_commodity.txt`): $s^{gap}_t \mathrel{-}= \beta_{s,tot}\,pcom^{gap}_t$ with $\beta_{s,tot}=\mathbf{0.0624}$ (t=3.10), estimated on the *world* US-dollar commodity price (not the A$ index). The muted-but-correct-sign commodity boom is therefore the model's honest, data-grounded result; it is also the single place where AUSPAC diverges from both published AU DSGEs, and the divergence is a feature of Australian commodity transmission, not a modelling error.

#### 4.2.7 peer AU models structural-lever comparison

The mining block was benchmarked against the two closest Australian models — PEER-B (Murphy/Treasury) and PEER-A (Treasury / Outlook Economics) — and three peer AU models structural levers were tested on AU data (`results_mining_structural_tests.txt`):

- **L1 — rate-sensitive mining investment** (PEER-B's Tobin's-q on a real long rate / WACC): **REJECTED.** Mining capex is insensitive to both the policy rate (audit #6) and the real long rate (t=−0.76). $\sigma_{ibm}=0$ stands.
- **L2 — resource-export relative-price / RER elasticity** (PEER-B's constant-elasticity-of-transformation export supply): **not warranted.** Australian resource *volumes* are price-taker / capacity-bound, and post-#1 $\Delta\ln X^{res}$ is reporting-only; $b_{xres}=0$ retained (insufficient TWI history in the F11 series to estimate it cleanly in any case).
- **L3 — decreasing returns to mining capital:** **ADOPTED, the PEER-A way.** PEER-B imposes decreasing returns via a separate mineral-resource fixed factor; PEER-A (which has *no* fixed factor) does it with a CES capital share below one plus a capital-augmenting efficiency `effminc`. AUSPAC takes the PEER-A route: $\kappa^{QK}_m$ lowered from 1.0 to the estimated **0.51** plus the $+\Delta\ln TFP$ capital-augmenting term (§4.2.3(iv)).

The verdict is that the peer AU models structural commodity levers are **largely not supported on AU data** — mining is commodity/supply-driven and both rate- and RER-insensitive — so the modest commodity IRF is the honest, data-grounded magnitude. AUSPAC's PAC + forward-looking-expectations core remains better suited than PEER-A's backward ECMs to an identified monetary-transmission tool; the L3 fixed-factor re-estimation on a structured production function is the one item flagged for future work.
