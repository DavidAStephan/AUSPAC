## 2. Bird's-Eye View

### 2.1 Model structure

AU-PAC is organized into interconnected blocks, with expectations playing a role in most behavioural equations. Relative to earlier single-sector versions of this paper, the production block has been split into a **mining supply branch** and a **non-mining demand branch**, and the deflator system has been ported to the FR-BDF two-step error-correction form with FX-bearing price levels. Both changes are reflected in the diagram below.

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

**Mining supply core.** The mining branch is a thin, no-PAC, rate-insensitive block: a commodity/terms-of-trade gap (`pcom_gap`, AR persistence near unity) drives a mining-investment error-correction equation (ECM speed $b_0^{ibm}=0.141$; rate sensitivity $\sigma_{ibm}=0$, i.e. mining capex is rate-insensitive in the AU data); mining capital then ratchets capacity via $\dot{y}^{\star,m}_t = \kappa_{qk}^{m}\,(\dot{k}^m_{t-4} + \dot{tfp}_t)$ with $\kappa_{qk}^{m}=0.51 < 1$ (decreasing returns to reproducible mining capital). The mining utilisation gap follows

$$q^{m,gap}_t = 0.6274\, q^{m,gap}_{t-1} + 0.0199\,\text{pcom\_gap}_t + \varepsilon^{q,m}_t,$$

(au_pac.mod:1518), and the mining VA deflator is a world price-taker, $\pi^{Q,m}_t = \dot{p}^{com}_t$.

The compiled model has **220 endogenous variables, 61 exogenous shocks, and 447 parameters**; the decision rule solves with Blanchard-Kahn satisfied (5 explosive eigenvalues, $\max|\text{eig}|=1.08726$, $\max|\text{steady state}|=0$, a pure gap/deviation model), and the long run is money-neutral.

### 2.2 Expectation regimes

The model can be solved under three expectation regimes (following wp736 Section 6):

### Table 2.1: Three expectation regimes

| Regime | Financial expectations | Non-financial expectations | Forward vars | Status |
|--------|----------------------|--------------------------|-------------|------|
| **VAR-based** | Backward (AR(1) policy functions, incl. UIP NPV) | Backward (PAC h-vectors from var_model) | 0 | historical (`au_pac_var.mod` removed in `e695b7b`) |
| **Hybrid** | Forward (pv_i, pv_i_uip, pv_u_gap, pv_yh) | Backward (PAC h-vectors from var_model) | 4 | **production** (`au_pac.mod`) |
| **Full MCE** | Forward (all leads) | Forward (pac_expectation expands to leads) | 31 | historical (`au_pac_mce.mod` removed in `e695b7b`) |

The production model is the single **Hybrid** regime; the VAR-based and full-MCE variants were expectation-regime comparison artefacts of the earlier development line and are no longer in the tree (removed in `e695b7b`; their §7 figures regenerate from saved `.mat` artefacts). Under the baseline configuration, the surviving PAC expectations use closed-form policy-function formulas in lagged structural state variables (§4.4.0), while the term structure ($pv_i$, eq. 48), UIP NPV ($pv_{i,uip}$, §4.10.3 — forward NPV of the policy-rate gap), unemployment PV, and permanent-income PV all use forward-looking recursive forms. Under full model-consistent expectations (MCE), all expectations are forward-looking. The forward-NPV UIP is what produces the FR-BDF-style amplification of the exchange-rate channel documented in §7.2.

The industry split changes **what the belief-VARs forecast, not how**. The five live belief-VARs that feed the surviving PAC blocks now carry the non-mining gap $\hat{y}^{nm}$ jointly with the mining utilisation gap $q^{m,gap}$ in place of the single aggregate gap; the h-vectors were regenerated and written back accordingly. The clone factor-demand blocks key off $\hat{y}^{nm}$, while the surviving household blocks ($pac_c$, $pac_{ih}$) discount the non-mining/mining combination. Two of the deflator additions sit **outside** the belief-VAR by construction: the VA-price↔real-RER closure (§2.3, channel P-F) is a backward error-correction term that bypasses $\widehat{piQ}$ and the belief-VAR, so it triggers no h-vector regeneration and adds no explosive root; and the FX-bearing price **levels** that drive the new import/export/consumer ECMs are random-walk accumulators carried off the gap manifold, entering only stationary cointegrating-target *differences* — so they never appear on a jumper or belief-VAR right-hand side and $n_{exp}$ remains 5.

### 2.3 Key transmission channels

The interest-rate, exchange-rate, mortgage, expectations, wage-price and permanent-income channels are unchanged in structure from earlier versions; the FR-BDF pricing port **adds** a genuine exchange-rate → import-price → consumer-price channel (the bottom row), which the previous gap-model deflator specification had effectively severed (a permanent FX move passed through to consumer prices at $\approx 0$). The pass-through coefficients in the last column are the **permanent** pass-throughs at horizon Q200, measured from a $+1$-std permanent depreciation (`eps_e_perm`), under which the real economy is untouched ($\ln Q$, $s^{gap}$, $\hat{y}^{au}$ all revert to $\approx 0$ at Q200).

### Table 2.2: Monetary policy transmission channels

| Channel | Mechanism | Key equations | Key parameters |
|---------|-----------|---------------|----------------|
| Interest rate | Short rate -> 10Y yield -> WACC -> user cost -> business investment | eqs (48)-(50), (55) | kappa_10=0.97, sigma_ces=0.5366 |
| Exchange rate | Short rate -> forward NPV pv_i_uip -> UIP -> AUD appreciation -> exports/imports | §4.10.3, eq (54) | β_uip=0.92, ρ_s=0.775, α_s=0.15 |
| **Exchange rate -> import -> consumer price** | FX-bearing levels (`pcm_aud_level`, `p_oil_aud_level`) -> import-price ECM `pi_m_ne` -> consumption-deflator ECM toward `p_C_star = (1−ω_pc)·pQ_nm + ω_pc·p_M_ne` | eqs `pi_m_ne` (au_pac.mod:2047), `def_p_C_star_level` (:1551), `pi_c` (:2075) | b_sr_pm=0.55, b_ECM_pm_ne=0.026, ω_pc=0.23, b_ECM_pc=0.089 |
| Mortgage | Short rate -> 10Y yield -> bank lending -> housing investment | eqs (56), (38) | spread_lh=0.40, kappa_mort=0.048 |
| Expectations | Short rate enters E-SAT -> all h-vectors shift | var_model block | All a_X_Y auxiliary params |
| Wage-price | Output gap -> unemployment PV -> wages -> ULC -> VA price | eqs (30), (28), (29) | kappa_w=0.3432, gamma_ulc_nm=0.3543 |
| Permanent income | Output gap -> PV of future income -> consumption target | eqs (33), (34) | beta_c=0.95, kappa_inc=0.050 |
| Commodity currency | World commodity-price gap -> AUD appreciation | eq `s_gap` (au_pac.mod:1934) | beta_s_tot=0.0624 |

### Table 2.3: Permanent exchange-rate pass-through (Q200, +1-std permanent depreciation)

| Price level | Pass-through @Q200 |
|-------------|--------------------|
| Import (non-energy) | 0.571 |
| Energy import | 0.805 |
| Export | 0.688 |
| VA price (non-mining) | 0.025 |
| **Consumer** | **0.151** |

The asymmetry is the key open-economy fact the port restores: AU exchange-rate pass-through is **fast and near-complete at the border** (non-energy import 0.571, energy 0.805, export 0.688), but **low at the consumer level** (0.151), because imports enter the consumption deflator only through the $\omega_{pc}=0.23$ import weight in $p^{C\star}$. Pass-through to domestic value-added prices is lower still (0.025). All five pass-throughs are permanent and real-neutral; they coexist with full long-run monetary neutrality because the permanent FX channel is driven by shocks orthogonal to the policy shock `eps_i`.

**A note on the new deflators' identification.** The four new FR-BDF two-step error-correction blocks (import price, export price, VA-price↔RER, consumption deflator) have their *ECM speeds* and *short-run* pass-throughs estimated on AU data and (except the borderline export speed) strongly significant — e.g. the import short-run FX pass-through $b_{sr}^{pm}=0.55$ ($t=-15$), the consumption-deflator ECM speed $b_{ECM}^{pc}=0.089$ ($t=9.6$), the VA-RER ECM speed $\theta_{rer}=0.0067$ ($t=5.0$). Their *long-run cointegrating weights*, by contrast, are FR-BDF-anchored: over the $\sim$55-year sample the foreign-price trend leaves the Engle-Granger residual ADF statistics borderline ($-1.5$ to $-2.8$ against the $-3.4$ threshold), so AU cannot separately identify the long-run weights and they are imposed from FR-BDF. We flag this explicitly throughout §4 and §5.

---
