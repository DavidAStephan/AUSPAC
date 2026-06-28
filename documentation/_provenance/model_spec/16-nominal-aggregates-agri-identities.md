# Nominal P·Q aggregates, GDP identities and agriculture

> Provenance spec for the GROUND-UP working-paper rewrite. Backbone source: `dynare/au_pac.mod` (read directly; all line cites verified at commit on branch `main`, snapshot 2026-06-28). Estimation evidence: `data/pac_blocks/results_*.txt`. Old-paper cross-reference: `documentation/AUSPAC_WORKING_PAPER.md` §4.2.3a, §4.11.2–§4.11.6.

## Purpose and role in the model

This block ties the model's real volumes and deflators into accounting identities and a thin weather-driven industry:

1. **Native nominal P·Q hub** (`ln_YEN`, `ln_CN`, `ln_IBN`, `ln_IHN`, `ln_GN`, `ln_XN`, `ln_MN`, plus the stationary `tbn_gdp`): trending I(1) *nominal* expenditure aggregates, each = real log volume + deflator-level/100. Report-only overlay (feeds no behavioural equation); decomposes any IRF into its real and price parts.
2. **Nominal value-added and expenditure SHARE deviations** (`share_*_nom`): first-order leaf reporting of how the *nominal* composition reweights when relative prices/volumes move; with two closure-check sums (`share_VA_sum_nom`, `share_E_sum_nom`).
3. **GDP-expenditure identity and GDP-E == GDP-P reconciliation** (`yhat_dom`, `ln_Q_E`, `yhat_E`, `ln_Q_div`, `yhat_div`, `sd_gap`): a full-coverage import-netted expenditure-GDP level that error-corrects to the bottom-up production GDP, with the gap between them carried as the statistical discrepancy `sd_gap` (report-only diagnostic).
4. **Agriculture (farm) quasi-industry** (`dln_y_star_ag`, `ln_QN_ag`, `yhat_ag_gap`, `ln_Q_ag`, `dln_Q_ag`, `ln_N_ag`) and the **non-farm reconciliation** (`ln_Q_nonfarm`, `yhat_nonfarm`, `ln_N_nonfarm`, `dln_prod_nf`): a thin PEER-A-style GAG = GAGU + GRAIN sector carved from non-mining market at VA weight `w_qn_ag`. Farm VA reaches GDP and employment on the supply side, but the weather gap is stripped out (via `yhat_nonfarm`) before it can move the employment trend or the monetary IRF.
5. **Inventories / stockbuilding** (`iv_stock`, `iv_gap`): a cyclical inventory-stock/GDP gap that error-corrects to trend and contributes its flow (`iv_gap`) into the bottom-up GDP level.

The keystone *live* identity for the whole model is the bottom-up GDP build `ln_Q` (au_pac.mod:2303) and the gap-as-residual flip `yhat_au = ln_Q - ln_QN` (au_pac.mod:1932) — the farm VA, inventories flow and market residual all enter GDP there. Everything else in this block is report-only.

## Variables (name | meaning | units class)

| Name | Meaning | Units class |
|------|---------|-------------|
| `ln_YEN` | Nominal GDP (trending I(1) level) | fraction-x100 (log) |
| `ln_CN` | Nominal household consumption | fraction-x100 (log) |
| `ln_IBN` | Nominal business investment | fraction-x100 (log) |
| `ln_IHN` | Nominal housing investment | fraction-x100 (log) |
| `ln_GN` | Nominal government (consumption deflator) | fraction-x100 (log) |
| `ln_XN` | Nominal exports | fraction-x100 (log) |
| `ln_MN` | Nominal imports | fraction-x100 (log) |
| `tbn_gdp` | Nominal trade balance / GDP (stationary, SS=0) | percent-x1 (pp of GDP) |
| `share_Qm_nom` | Nominal mining VA share deviation | percent-x1 (pp) |
| `share_Qnm_nom` | Nominal non-mining-market VA share deviation | percent-x1 (pp) |
| `share_Qnmk_nom` | Nominal non-market public VA share deviation | percent-x1 (pp) |
| `share_Qdw_nom` | Nominal dwellings VA share deviation | percent-x1 (pp) |
| `share_Qag_nom` | Nominal agriculture VA share deviation | percent-x1 (pp) |
| `share_VA_sum_nom` | VA-side closure check (~0) | percent-x1 (pp) |
| `share_x_nom` | Nominal export share deviation | percent-x1 (pp) |
| `share_m_nom` | Nominal import share deviation | percent-x1 (pp) |
| `share_c_nom` | Nominal consumption share deviation | percent-x1 (pp) |
| `share_ib_nom` | Nominal business-investment share deviation | percent-x1 (pp) |
| `share_ih_nom` | Nominal housing-investment share deviation | percent-x1 (pp) |
| `share_g_nom` | Nominal govt-consumption share deviation | percent-x1 (pp) |
| `share_ig_nom` | Nominal govt-investment share deviation | percent-x1 (pp) |
| `share_E_sum_nom` | Expenditure-side closure check (~`sd_gap`) | percent-x1 (pp) |
| `yhat_dom` | Demand-aggregate gap (chain expenditure growth, govt market-input slice) | fraction-x1 |
| `ln_Q_E` | GDP-E de-drifted level accumulator (EC-anchored to `ln_Q`) | fraction-x100 (log) |
| `yhat_E` | GDP-E output gap = `ln_Q_E − ln_QN` | fraction-x1 |
| `ln_Q_div` | Free gross-expenditure Divisia level (no EC anchor) | fraction-x100 (log) |
| `yhat_div` | Divisia gap = `ln_Q_div − ln_QN` | fraction-x1 |
| `sd_gap` | Statistical discrepancy = `yhat_E − yhat_au` | fraction-x1 |
| `dln_y_star_ag` | Farm potential growth (GAGU; BGP = `g_y`) | fraction-x1 |
| `ln_QN_ag` | Farm potential level (GAGU; de-drifted, SS=0) | fraction-x100 (log) |
| `yhat_ag_gap` | Farm weather gap (GRAIN; acyclical AR(1)) | fraction-x1 |
| `ln_Q_ag` | Realized farm VA = GAGU + GRAIN | fraction-x100 (log) |
| `dln_Q_ag` | Farm VA growth | fraction-x1 |
| `ln_N_ag` | Farm employment Leontief leaf (deviation) | fraction-x100 (log) |
| `ln_Q_nonfarm` | Non-farm GVA level (= `ln_Q − w_qn_ag·ln_Q_ag`) | fraction-x100 (log) |
| `yhat_nonfarm` | Non-farm output gap (LIVE: drives the employment trend) | fraction-x1 |
| `ln_N_nonfarm` | Non-farm employment (deviation) | fraction-x100 (log) |
| `dln_prod_nf` | Non-farm labour-productivity growth | fraction-x1 |
| `iv_stock` | Cyclical inventory-stock/GDP gap (AR with EC) | percent-x1 (pp of GDP) |
| `iv_gap` | Changes-in-inventories/GDP = Δ`iv_stock` (the GDP flow contribution) | percent-x1 (pp of GDP) |

Note on units doctrine: real volume *levels* are log-class (a fraction in log points → ×100 to pp); deflator *levels* (`pQ_level`, `p_C_level`, …) are percent-class (accumulate %/q inflation), so they are divided by 100 to bridge into the log-class nominal sum. The share-deviation equations carry the `100·w·(vol−ln_Q) + w·(price−pQ_level)` form precisely because of this two-class split (au_pac.mod:2305-2310).

## Equations (live transcription → LaTeX → plain-English)

### 1. Bottom-up GDP build (the live keystone) — au_pac.mod:2303

Live:
```
ln_Q = w_qn_m * ln_Q_m + w_qn_nm * ln_QN_nm + yhat_nm_resid + w_qn_nmk * ln_Q_nmk + w_qn_dw * ln_Q_dw + iv_gap + w_qn_ag * ln_Q_ag;
```
$$\ln Q_t = w^{QN}_m \ln Q^m_t + w^{QN}_{nm}\ln Q\!N^{nm}_t + \widetilde y^{nm,resid}_t + w^{QN}_{nmk}\ln Q^{nmk}_t + w^{QN}_{dw}\ln Q^{dw}_t + iv\_gap_t + w^{QN}_{ag}\ln Q^{ag}_t$$
Headline real GDP is the GVA-weighted sum over the five sector value-added branches plus the market residual gap and the inventory flow. The aggregate output gap is then the residual `yhat_au = ln_Q − ln_QN` (au_pac.mod:1932) — the F2 gap-as-residual flip.

### 2. Native nominal P·Q hub — au_pac.mod:2644-2659

Live:
```
ln_YEN =  ln_Q + pQ_level/100;            // nominal GDP = real GDP x GDP deflator
ln_XN  =  ln_x_level + p_X_level/100;     // nominal exports
ln_MN  =  ln_m_level + p_M_level/100;     // nominal imports
ln_CN  =  ln_C  + p_C_level/100;          // nominal consumption
ln_IBN =  ln_IB + p_IB_level/100;         // nominal business investment
ln_IHN =  ln_IH + p_IH_level/100;         // nominal housing investment
ln_GN  =  ln_G  + p_Qg_level/100;         // nominal government
tbn_gdp =  w_x*(ln_XN - ln_YEN) - w_m*(ln_MN - ln_YEN);   // nominal trade balance / GDP; SS=0
```
$$\ln Y^{EN}_t = \ln Q_t + \tfrac{pQ^{lvl}_t}{100}, \quad \ln C^N_t = \ln C_t + \tfrac{p^{C,lvl}_t}{100}, \quad \ldots, \quad \ln G^N_t = \ln G_t + \tfrac{p^{Qg,lvl}_t}{100}$$
$$tbn\_gdp_t = w_x(\ln X^N_t - \ln Y^{EN}_t) - w_m(\ln M^N_t - \ln Y^{EN}_t)$$
Each nominal aggregate is its real log volume plus its own deflator level (÷100 for the class bridge); these trend at `g_y + pi_ss_au/100` (`log_trend_var LT_YEN`, au_pac.mod:1690). The nominal trade-balance-to-GDP ratio is stationary (SS=0) so it is *not* trended. Report-only.

### 3. Nominal VA share deviations + closure — au_pac.mod:2311-2326

Live (representative):
```
share_Qm_nom   = 100*w_qn_m  *(ln_Q_m   - ln_Q) + w_qn_m  *(p_Qm_level  - pQ_level);
share_Qnm_nom  = 100*w_qn_nm *(ln_QN_nm - ln_Q) + w_qn_nm *(pQ_level_nm - pQ_level);
share_Qnmk_nom = 100*w_qn_nmk*(ln_Q_nmk - ln_Q) + w_qn_nmk*(p_Qg_level  - pQ_level);
share_Qdw_nom  = 100*w_qn_dw *(ln_Q_dw  - ln_Q) + w_qn_dw *(p_Qdw_level - pQ_level);
share_Qag_nom  = 100*w_qn_ag *(ln_Q_ag  - ln_Q) + w_qn_ag *(pQ_level_nm - pQ_level);
share_VA_sum_nom = share_Qm_nom + share_Qnm_nom + share_Qnmk_nom + share_Qdw_nom + share_Qag_nom;
share_x_nom = 100*w_x*(ln_x_level - ln_Q) + w_x*(p_X_level - pQ_level);
share_m_nom = 100*w_m*(ln_m_level - ln_Q) + w_m*((w_m_ne*p_M_ne_level + w_m_e*p_M_e_level) - pQ_level);
```
$$share^{nom}_{j,t} = 100\,w_j\,(\text{vol}_{j,t} - \ln Q_t) + w_j\,(\text{price}_{j,t} - pQ^{lvl}_t)$$
The first-order movement of each nominal VA/trade share when relative prices and volumes move. Agriculture uses the non-mining VA deflator `pQ_level_nm` as its price proxy (au_pac.mod:2320). `share_VA_sum_nom` is a closure check (~0; residual = `yhat_nm_resid + iv_gap` + a `w_pq`-vs-`w_qn` weighting wedge).

### 4. Nominal expenditure share deviations + closure — au_pac.mod:2330-2340

Live:
```
share_c_nom  = 100*w_c *(ln_C  - ln_Q) + w_c *(p_C_level  - pQ_level);
share_ib_nom = 100*w_ib*(ln_IB - ln_Q) + w_ib*(p_IB_level - pQ_level);
share_ih_nom = 100*w_ih*(ln_IH - ln_Q) + w_ih*(p_IH_level - pQ_level);
share_g_nom  = 100*w_gc*(ln_G  - ln_Q) + w_gc*(p_Qg_level - pQ_level);   // govt consumption
share_ig_nom = 100*w_gi*(ln_IG - ln_Q) + w_gi*(p_Qg_level - pQ_level);   // govt investment
share_E_sum_nom = share_c_nom + share_ib_nom + share_ih_nom + share_g_nom + share_ig_nom + share_x_nom - share_m_nom;
```
$$share^{E}_{sum,t} = share^{c}_t + share^{ib}_t + share^{ih}_t + share^{g}_t + share^{ig}_t + share^{x}_t - share^{m}_t \;(\approx sd\_gap_t)$$
Expenditure-side nominal share deviations (govt split into consumption `w_gc` and investment `w_gi`, both at the govt deflator `p_Qg_level`). The closure sum nets imports with a minus and equals the statistical discrepancy up to the gross-vs-VA wedge.

### 5. GDP-E (expenditure approach) reconciliation — au_pac.mod:2845, 2859-2875

Live:
```
yhat_dom =  w_c*(dln_c-g_c) + w_ib*(dln_ib-g_ib) + w_ih*(dln_ih-g_ih) + (1-w_nm_g)*w_gc*(dln_g-g_g) + w_gi*(dln_ig-g_g) + w_x*(dln_x-g_x) - w_m*(dln_m-g_m) + (iv_gap - iv_gap(-1));
ln_Q_E = ln_Q_E(-1) + w_c*(dln_c-g_c) + w_ib*(dln_ib-g_ib) + w_ih*(dln_ih-g_ih) + w_gc*(dln_g-g_g) + w_gi*(dln_ig-g_g) + w_x*(dln_x-g_x) - w_m*(dln_m-g_m) + (iv_gap-iv_gap(-1)) - theta_E*(ln_Q_E(-1) - ln_Q(-1)) + g_y;
yhat_E = ln_Q_E - ln_QN;
ln_Q_div = ln_Q_div(-1) + w_c*(dln_c-g_c) + ... + (iv_gap-iv_gap(-1)) + g_y;   // free, no EC
yhat_div = ln_Q_div - ln_QN;
sd_gap = yhat_E - yhat_au;
```
$$\ln Q^E_t = \ln Q^E_{t-1} + \sum_i w_i(\Delta\ln X_{i,t}-g_i) + \Delta iv\_gap_t - \theta_E(\ln Q^E_{t-1}-\ln Q_{t-1}) + g_y$$
$$sd\_gap_t = \hat y^E_t - \hat y^{au}_t$$
The expenditure-GDP level is a full-coverage import-netted Divisia accumulator that error-corrects (`theta_E`) to the bottom-up production GDP, so `sd_gap` (the GDP-E−GDP-P statistical discrepancy) stays bounded/stationary. `ln_Q_div` is the *free* (no-EC) gross-expenditure Divisia, whose gap `yhat_div` does NOT match the production gap (the intrinsic gross-vs-VA wedge). `yhat_dom` is the live demand aggregate that feeds the IS bridge / belief proxy (govt entering at its *market-input* slice `(1−w_nm_g)·w_gc + w_gi`, distinct from `ln_Q_E`'s full-expenditure govt weight). All of `ln_Q_E/yhat_E/ln_Q_div/yhat_div/sd_gap` are report-only.

### 6. Inventories / stockbuilding — au_pac.mod:2852-2855

Live:
```
iv_stock = (1 - lambda_iv) * iv_stock(-1) + psi_iv * yhat_au(-1) + eps_iv;
iv_gap = iv_stock - iv_stock(-1);   // changes-in-inventories/GDP = the stock flow (the ln_Q contribution)
```
$$iv\_stock_t = (1-\lambda_{iv})\,iv\_stock_{t-1} + \psi_{iv}\,\hat y^{au}_{t-1} + \varepsilon^{iv}_t, \qquad iv\_gap_t = iv\_stock_t - iv\_stock_{t-1}$$
The cyclical inventory-stock/GDP gap builds procyclically (`psi_iv` on the lagged output gap) and reverts to trend (`lambda_iv`). The flow `iv_gap` is the change-in-inventories that enters the GDP build (au_pac.mod:2303); because the stock reverts, the cumulative flow is zero so inventories have NO permanent GDP-level effect.

### 7. Agriculture (farm) quasi-industry — au_pac.mod:2258-2269

Live:
```
dln_y_star_ag = g_y + dln_pop_bar + dln_emprate + dln_lfp_star + dln_h_star + dln_lambdaN + eps_y_ag;
ln_QN_ag = ln_QN_ag(-1) + dln_y_star_ag;   // ag potential level (GAGU); de-drifted, SS=0
yhat_ag_gap = rho_ag * yhat_ag_gap(-1) + eps_ag;   // GRAIN/weather gap (rainfall-driven, ACYCLICAL)
ln_Q_ag = ln_QN_ag + yhat_ag_gap;   // realized farm VA = GAGU + GRAIN = GAG
dln_Q_ag = ln_Q_ag - ln_Q_ag(-1);
ln_N_ag = ln_N_ag(-1) + n_q_ag * (dln_Q_ag - g_y - dln_lambdaN - dln_pop_bar - dln_emprate - dln_lfp_star - dln_h_star);
```
$$\Delta\ln Q^{*,ag}_t = g_y + \Delta\overline{pop}_t + \Delta emprate_t + \Delta lfp^*_t + \Delta h^*_t + \Delta\lambda^N_t + \varepsilon^{y,ag}_t$$
$$\hat y^{ag,gap}_t = \rho_{ag}\,\hat y^{ag,gap}_{t-1} + \varepsilon^{ag}_t, \qquad \ln Q^{ag}_t = \ln Q\!N^{ag}_t + \hat y^{ag,gap}_t$$
$$\ln N^{ag}_t = \ln N^{ag}_{t-1} + n_{q,ag}\big(\Delta\ln Q^{ag}_t - g_y - \Delta\lambda^N_t - \Delta\overline{pop}_t - \Delta emprate_t - \Delta lfp^*_t - \Delta h^*_t\big)$$
Farm potential (GAGU) trends at the full effective-labour-supply rate `g_y` plus the population/NAIRU/participation/hours deviations (so a permanent population or NAIRU shock passes through; these deviations are 0 ex-shock → bit-identical). Realized farm VA adds an **acyclical** weather gap (GRAIN) that is a pure AR(1) in a rainfall innovation — carrying NO output-, rate-, or commodity-price loading — so a drought/bumper-harvest moves farm VA without moving the cyclical (monetary) gap. The Leontief employment leaf nets the full labour-supply trend so the cyclical leaf →0 under a trend shock (trend farm headcount lives in `ln_N_star`).

### 8. Non-farm reconciliation — au_pac.mod:2881-2887

Live:
```
ln_Q_nonfarm = ln_Q - w_qn_ag * ln_Q_ag;             // non-farm GVA level (deviation)
yhat_nonfarm = yhat_au - w_qn_ag * yhat_ag_gap;      // NON-FARM output gap (strips the eps_ag weather spike)
ln_N_nonfarm = ln_N - share_n_ag * ln_N_ag;          // non-farm employment (deviation)
dln_prod_nf  = (ln_Q_nonfarm - ln_Q_nonfarm(-1)) - (ln_N_nonfarm - ln_N_nonfarm(-1));
```
$$\hat y^{nonfarm}_t = \hat y^{au}_t - w^{QN}_{ag}\,\hat y^{ag,gap}_t$$
The non-farm pivot strips the weather-driven farm sector out of the headline. `yhat_nonfarm` is **LIVE** — it (not `yhat_au`) is what the employment trend and non-mining potential read, so the farm weather spike does NOT contaminate the labour trend or the monetary IRF (monetary transmission bit-identical to the pre-agriculture model). The other three non-farm measures are report-only.

## Parameters (name | value | role | status | source)

| Name | Value | Role | Status | Source |
|------|-------|------|--------|--------|
| `w_qn_m` | 0.1180 | Mining GVA weight | CALIBRATED (I-O bridge) | au_pac.mod:1314 |
| `w_qn_nm` | 0.5830 | Non-mining-mkt (ex-ag) GVA weight | CALIBRATED (I-O bridge) | au_pac.mod:1315 |
| `w_qn_nmk` | 0.1849 | Non-market public GVA weight | CALIBRATED (I-O bridge) | au_pac.mod:1316 |
| `w_qn_dw` | 0.0928 | Dwellings GVA weight | CALIBRATED (I-O bridge) | au_pac.mod:1317 |
| `w_qn_ag` | 0.0213 | Agriculture GVA weight (carved from `w_qn_nm`) | CALIBRATED (ABS 5206 10yr-avg; I-O cross-check 0.0217) | au_pac.mod:1385; results_farm_gap.txt:5 |
| `rho_ag` | 0.6766 | Farm weather-gap AR(1) persistence | ESTIMATED t=11.0, R²=0.458, N=143 | au_pac.mod:1389; results_farm_gap.txt:6,9 |
| `n_q_ag` | 0.25 | Farm Leontief employment loading | CALIBRATED-unidentified (bumper harvest raises yield not headcount) | au_pac.mod:1390 |
| `share_n_ag` | 0.026 | Farm share of TOTAL employment | CALIBRATED (ABS Labour Account; > VA share, labour-intensive) | au_pac.mod:1366 |
| `g_qm` | `= g_y` | Mining-capacity potential growth | IMPOSED (BGP) | au_pac.mod:1387 |
| `g_qnm` | `= (g_y − w_qn_m·g_qm − (w_qn_nmk+w_qn_dw+w_qn_ag)·g_y)/w_qn_nm` | Non-mining-mkt potential growth (offset so VA-weighted Σ ≡ g_y) | IMPOSED (potential-preservation closure) | au_pac.mod:1388 |
| `rho_iv` | 0.3278 | Inventory-rate gap AR (legacy; superseded by stock-EC) | ESTIMATED t=4.68, R²=0.130, N=205 | au_pac.mod:1399; results_inventories_ecm.txt:8 |
| `psi_iv` | 0.1978 | Inventory STOCK output-gap accelerator | ESTIMATED t=7.58, R²=0.789, N=205 | au_pac.mod:1400; results_inventories_stock_ec.txt:10 |
| `lambda_iv` | 0.2553 | Inventory STOCK-EC reversion speed (half-life 2.4q) | ESTIMATED (=1−φ, φ t=20.93) | au_pac.mod:1401; results_inventories_stock_ec.txt:9 |
| `theta_E` | 0.10 | GDP-E error-correction speed to `ln_Q` (makes `sd_gap` stationary) | CALIBRATED-unidentified (diagnostic-only EC) | au_pac.mod:1240 |
| `theta_dem` | 0.05 | Market demand→potential cointegration EC speed | CALIBRATED (trend-cointegration fix) | au_pac.mod:1238 |
| `kappa_mqc` | 0.0 | RETIRED (×100 mining-capacity inflation now fixed at source) | RETIRED | au_pac.mod:1233 |
| `w_c` | 0.55 | Consumption expenditure weight | CALIBRATED (ABS 2023) | au_pac.mod:1290 |
| `w_ib` | 0.13 | Business-investment expenditure weight | CALIBRATED (ABS 2023) | au_pac.mod:1291 |
| `w_ih` | 0.06 | Housing-investment expenditure weight | CALIBRATED (ABS 2023) | au_pac.mod:1292 |
| `w_gc` | 0.20 | Govt consumption (GFCE) weight | CALIBRATED | au_pac.mod:1295 |
| `w_gi` | 0.04 | Govt investment (GFCF) weight | CALIBRATED | au_pac.mod:1296 |
| `w_x` | 0.25 | Export weight | CALIBRATED (ABS 2023) | au_pac.mod:1299 |
| `w_m` | 0.23 | Import weight | CALIBRATED (ABS 2023) | au_pac.mod:1300 |
| `w_nm_g` | 0.581727 | G→non-market routing share (used in `yhat_dom` govt market slice) | CALIBRATED (I-O VA content of G) | au_pac.mod:1402 |
| `w_m_ne` / `w_m_e` | (in import block) | Non-energy/energy import deflator split (used in `share_m_nom`) | see import block spec | au_pac.mod:2326 |

> Estimation note: the *live* inventory law is the STOCK-EC form (`lambda_iv`, `psi_iv` from `results_inventories_stock_ec.txt`), which supersedes the older flow-AR `rho_iv` estimate (`results_inventories_ecm.txt`). The flow-AR `rho_iv` parameter is still declared but the live equation (au_pac.mod:2853) uses `lambda_iv`/`psi_iv`. The flow-AR `psi_iv` was weak/insignificant (t=0.78) — the STOCK accelerator (t=7.58) is the kept one.

## Shocks (name | what it perturbs | std)

| Name | Perturbs | Std | Source | Class |
|------|----------|-----|--------|-------|
| `eps_ag` | Farm weather/GRAIN gap (`yhat_ag_gap`) | 0.05854 | au_pac.mod:3850; results_farm_gap.txt:7 | fraction (=5.854 pp /100) |
| `eps_y_ag` | Farm potential-growth (GAGU) | 0.002 | au_pac.mod:3851 | fraction; small, CALIBRATED |
| `eps_iv` | Inventory STOCK-EC residual | 0.00432 | au_pac.mod:3852; results_inventories_stock_ec.txt:11 | fraction (=0.432 pp) |

`eps_ag`/`eps_y_ag` are in the "Commodity/mining" shock-group; `eps_iv` is in the "Private demand" group (au_pac.mod:3920,3924). The nominal-aggregate and GDP-E/reconciliation variables carry NO own shocks (they are pure identities / report-only accumulators).

## Reference-model counterpart

- **FR-BDF (wp736) / FR-BDF-update (wp1044)** — single-sector; carries the GDP expenditure identity (wp736 §4.10, eq. 43 in old-paper numbering) but no industry split, no agriculture sector, and no native nominal-P·Q overlay. The AUSPAC nominal hub adopts the ECB-MC `DE_YEN/…` idiom rather than an FR-BDF construct. *(ref confirmed via old-paper §4.11 cross-reference; PDF page TBD.)*
- **ECB-MC (wp3119)** — the nominal-P·Q overlay (`ln_YEN = ln_Q + pQ_level/100`, the `DE_YEN/…` family) and the inventory STOCK-EC (DE_SIVR form) are explicitly modelled on ECB-MC (results_inventories_stock_ec.txt:1 cites "ECB DE_SIVR form"; old-paper §4.11.6 cites the ECB-MC `DE_YEN` idiom). AUSPAC keeps these report-only (the endogenous-nominal-shares migration is scoped but not live).
- **PEER-A** — the agriculture quasi-industry directly mirrors PEER-A's GAG = GAGU (underlying potential) + GRAIN (rainfall/weather) decomposition; the inventory output-gap accelerator and the demand-determined treatment are PEER-A-flavoured. AUSPAC differs by carving farm out of the non-mining-MARKET branch (PEER-A treats it as its own I-O industry) and by the non-farm pivot `yhat_nonfarm` (so the weather gap never reaches the employment trend — an AUSPAC-specific clean-split device).
- **PEER-B / ECB-BASE** — no separate agriculture sector; the GDP-E==GDP-P reconciliation diagnostic (`sd_gap`) and the Divisia free-vs-anchored split (`ln_Q_div` vs `ln_Q_E`) are AUSPAC additions built to bound the published ABS GDP-E/GDP-P statistical discrepancy. *(PEER-B/ECB-BASE PDFs not opened for this block — ref TBD if a closer claim is needed.)*

## Staleness vs old paper

The old §4.2.3a, §4.11.2–§4.11.6 prose is broadly structurally correct but has several now-WRONG specifics:

1. **Farm potential law is WRONG in old §4.2.3a (eq. for `Δln Q*,ag`).** Old paper states `Δln Q*,ag_t = g_y + ε^{y,ag}_t` (line 563). The LIVE equation (au_pac.mod:2259) is `dln_y_star_ag = g_y + dln_pop_bar + dln_emprate + dln_lfp_star + dln_h_star + dln_lambdaN + eps_y_ag` — i.e. farm potential now trends with the FULL effective-labour-supply (population + NAIRU-in-labour-supply `dln_emprate` + participation `dln_lfp_star` + hours `dln_h_star` + `dln_lambdaN`). This is the 2026-06-24 population-scale + NAIRU-in-labour-supply rebuild; the old single-term form predates it. The farm-employment Leontief leaf `ln_N_ag` (au_pac.mod:2269) is likewise NOT documented with its full labour-supply-net form.

2. **Old §4.11.2 / Table 4.11.1 expenditure identity is STALE on the govt term.** Old `yhat_dom` (line 1719) writes a single `w_g·Δln G` govt term. The LIVE `yhat_dom` (au_pac.mod:2845) splits govt into a market-input consumption slice `(1−w_nm_g)·w_gc·(Δln g − g_g)` PLUS investment `w_gi·(Δln ig − g_g)`, and adds the inventory flow `(iv_gap − iv_gap(-1))`. The old single-`w_g` form and the import sign convention (`w_m = −0.23` in the table) do not match the live de-drifted, govt-split, inventory-carrying equation.

3. **Old §4.11.6 nominal hub is INCOMPLETE: it omits the entire `share_*_nom` overlay (15 share variables) and the govt consumption/investment split in the nominal aggregates.** The old section lists only the 7 nominal levels + `tbn_gdp`; the live model (au_pac.mod:2311-2340) adds eleven nominal VA + expenditure share-deviation variables with two closure checks (`share_VA_sum_nom`, `share_E_sum_nom`). Also `ln_GN` now uses the govt consumption deflator `p_Qg_level` (au_pac.mod:2657) and the nominal aggregates trend at `g_y + pi_ss_au/100` (`LT_YEN`, au_pac.mod:1690) — trending-levels infrastructure the old prose treats only as scoped.

4. **Old §4.11.4 reconciliation describes `yhat_E = yhat_E(-1) + yhat_dom` (a pure accumulator).** The LIVE `ln_Q_E` (au_pac.mod:2861) is a de-drifted Divisia LEVEL with a `−theta_E·(ln_Q_E − ln_Q)` error-correction anchor and a `+g_y` drift, and there is now a SEPARATE free Divisia primitive `ln_Q_div`/`yhat_div` (au_pac.mod:2868-2871) distinguishing the gross-vs-VA wedge. The old "pure demand accumulator" description is superseded.

5. **`rho_qm`/`psi_qm` values in old §4.11.3 are STALE.** Old text (line 1746) cites `ρ_qm=0.627 (t=10.5)`, `ψ_qm=0.020 (t=0.94)`. The LIVE values are `rho_qm = 0.6352` (au_pac.mod:1319) and `psi_qm = 0.0` (au_pac.mod:1321 — the mining utilisation response to commodity PRICE was set to zero; commodity runs only through investment→capacity). The `psi_qm_wd = 0.1987` world-demand rationing leg is the live quantity channel, not documented in the old section. (This is a mining-block detail bleeding into the GDP identity prose.)

6. **Minor: old §4.11.6 quotes the monetary nominal-GDP decomposition as `≈ −0.37% = real −0.27% + price −0.12%`.** This pre-dates the kappa_w wage-Phillips slope-on-PV fix (production CPI now ≈ −0.18 to −0.30 p.a. depending on regime); the nominal-GDP real/price split should be re-quoted from a fresh IRF run, not carried verbatim.

## Reusable framing (old-paper prose worth keeping)

- **§4.2.3a agriculture framing** (lines 561, 565): the GAG = GAGU + GRAIN PEER-A analogy; the "acyclical weather gap — carries no output-, rate-, or commodity-price loading — so a drought or bumper harvest moves farm VA without spuriously moving the cyclical (monetary) gap"; and the two carve-outs (employment carve `share_n_ag`; non-farm pivot `yhat_nonfarm`) with the bit-identical-monetary claim. All still accurate in spirit (update the potential-law equation per staleness #1).
- **§4.11.4 reconciliation framing** (lines 1768-1772): the `ln_QN_recon ≡ ln_QN` machine-zero verification (`max |recon − ln_QN| = 4.6e-14`) and the role of `sd_gap` as the guard that exposed the inverted commodity-boom sign in an earlier draft — strong, keep. (Re-cite the `ln_Q_E` form per staleness #4.)
- **§4.11.6 nominal-overlay framing** (lines 1786-1791): the "report-only overlay, downstream of real volumes and deflators, feeds no behavioural equation, so adding them is bit-identical" sentence is exactly right and worth keeping verbatim. The "first stage of the broader nominal-P·Q migration (endogenous nominal shares not yet live)" framing is still accurate.
- **§4.2.4 I-O bridge framing** (lines 577-579): the `B = V̂(I−A)⁻¹` bridge closing GDP(production) = GDP(expenditure) on a single basic-prices valuation with a ~0.8% taxes-on-products wedge, and the orphaned VA-content weights note — useful background for the GVA partition that this block re-aggregates.
- **GDP-vs-GDI note** (§4.2.4 line 581): the muted-GDP / income-windfall-in-GDI distinction (commodity boom moves the export deflator far more than volumes; the windfall is not recycled, λ_toti=0) is a clean motivation for why the nominal overlay matters and is worth retaining.
