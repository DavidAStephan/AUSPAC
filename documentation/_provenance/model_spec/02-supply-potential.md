# Supply side: five-way potential output, aggregation and gap-as-residual

> Provenance spec for the AU-PAC working-paper rewrite. Every number is transcribed from `dynare/au_pac.mod` or a `data/pac_blocks/results_*.txt` with a `file:line` cite. This block covers the **supply-side closure**: the five-way GVA potential partition, the aggregate potential-growth law, the reconciliation identity `ln_QN_recon ≡ ln_QN`, the bottom-up GDP build `ln_Q`, and the **F2 gap-as-residual** flip `yhat_au = ln_Q − ln_QN`. The five *sector* potential laws (mining ratchet, non-mining CES, non-market demand-determined, dwellings production-of-rent, agriculture) and the effective-labour-supply objects (`ln_N_eff`, `ln_Leff_cyc`, `dln_emprate`, …) are documented in their own block specs; here they are treated as inputs.

## Purpose and role in the model

The supply side determines **potential output** `ln_QN` and, jointly with the demand/expenditure side, the **output gap** `yhat_au`. AU-PAC disaggregates the single-sector FR-BDF production block into a **five-way gross-value-added (GVA) partition** — mining / non-mining-market (ex-agriculture) / non-market public / ownership-of-dwellings / agriculture — because Australia is a net commodity exporter whose mining sector is structurally unlike the rest (≈80% foreign-owned, import-heavy capex, rate-insensitive, world-price-taking). Only the non-mining-market branch carries the full FR-BDF CES + factor-FOC + PAC engine; the others are thinner supply/statistical-trend blocks.

Two architectural choices define this block:

1. **Aggregate potential is the VA-weighted sum of the five sector potentials** (`dln_y_star`, au_pac.mod:2410), accumulated into the headline `ln_QN` (au_pac.mod:2034). An independent reconciliation variable `ln_QN_recon` (au_pac.mod:2297) re-sums the *level* potentials at the same weights and equals `ln_QN` by construction (machine-zero residual).
2. **The gap is a residual, not an accumulator (the "F2 flip").** Realised GDP `ln_Q` is built **bottom-up** from sector value-added contributions plus inventories (au_pac.mod:2303); potential is the weighted sum; the gap is whatever is left over: `yhat_au = ln_Q − ln_QN` (au_pac.mod:1932). This makes the realised gap a *production/demand hybrid residual* rather than its own random-walk state.

The block is **long-run neutral**: the hysteresis switch `lambda_hyst = 0` (au_pac.mod:1428) so no transitory gap leaks permanently into trend. Potential reads **actual** capital (the standard supply-side convention — `ln_QN_nm` uses `ln_K_nm`, `ln_QN_dw` uses `ln_K_dw`, `ln_QN_nmk` uses `ln_K_g`), not an exogenous capital supply.

## Variables (name | meaning | units class)

| Variable | Meaning | Units class |
|---|---|---|
| `ln_QN` | Aggregate potential output (level, I(1) trending at `g_y`) | fraction-x100 (log) |
| `ln_QN_cyc` | De-drifted aggregate potential (= `ln_QN` − trend; SS=0) | fraction-x100 (log) |
| `ln_QN_recon` | Reconstructed potential = Σ w·ln_QN_j (recon check, ≡ `ln_QN`) | fraction-x100 (log) |
| `ln_Q` | Realised GDP, built bottom-up from sector VAs + inventories | fraction-x100 (log) |
| `yhat_au` | Aggregate output gap = `ln_Q − ln_QN` (the F2 residual) | fraction-x100 (log dev) |
| `dln_y_star` | Aggregate potential growth (VA-weighted sum of sector growths) | fraction-x100 (log diff) |
| `ln_QN_m` / `dln_y_star_m` | Mining sector potential level / growth | fraction-x100 |
| `ln_QN_nm` / `dln_y_star_nm` | Non-mining-market potential level / growth (CES) | fraction-x100 |
| `ln_QN_nmk` / `dln_y_star_nmk` | Non-market public potential level / growth | fraction-x100 |
| `ln_QN_dw` / `dln_y_star_dw` | Ownership-of-dwellings potential level / growth | fraction-x100 |
| `ln_QN_ag` / `dln_y_star_ag` | Agriculture (farm) potential level / growth | fraction-x100 |
| `ln_Q_m`, `ln_Q_nmk`, `ln_Q_dw`, `ln_Q_ag` | Realised sector VAs (= potential + sector gap) | fraction-x100 |
| `yhat_nm_resid` | Realised non-mining-market gap (the cyclical workhorse; in GDP-share units) | fraction-x100 |
| `q_m_gap` | Mining utilisation gap (enters `ln_Q_m`) | fraction-x100 |
| `yhat_ag_gap` | Agriculture weather/rainfall gap (acyclical) | fraction-x100 |
| `iv_gap` | Inventories (changes-in-inventories) contribution to GDP | fraction-x100 |
| `dln_n_star_bar` | Trend (supply) employment growth (LR-neutral; `lambda_hyst`-gated) | fraction-x100 |

Note on `yhat_au` magnitude reading: a value of `−0.30` means a −0.30% output gap (the log-deviation is reported as a percent in IRF tables).

## Equations (live transcription → LaTeX → plain-English)

### E1 — Aggregate potential-growth law (au_pac.mod:2408–2410)

Live:
```
dln_y_star = w_qn_m*dln_y_star_m + w_qn_nm*dln_y_star_nm + w_qn_nmk*dln_y_star_nmk
           + w_qn_dw*dln_y_star_dw + w_qn_ag*dln_y_star_ag;
```
$$\Delta\ln Q^*_t = w^{QN}_m\,\Delta\ln Q^{*,m}_t + w^{QN}_{nm}\,\Delta\ln Q^{*,nm}_t + w^{QN}_{nmk}\,\Delta\ln Q^{*,nmk}_t + w^{QN}_{dw}\,\Delta\ln Q^{*,dw}_t + w^{QN}_{ag}\,\Delta\ln Q^{*,ag}_t$$

Aggregate potential growth is the GVA-weighted sum of the five sector potential growths. On the balanced-growth path each sector grows at `g_y`, so with Σw=1 the aggregate trend is exactly `g_y` (SS value pinned at au_pac.mod:3188).

### E2 — Aggregate potential level (au_pac.mod:2033–2036)

Live:
```
ln_QN     = ln_QN(-1) + dln_y_star;
ln_QN_cyc = ln_QN_cyc(-1) + (dln_y_star - g_y);   // de-drift (SS=0)
```
$$\ln Q^N_t = \ln Q^N_{t-1} + \Delta\ln Q^*_t, \qquad \ln Q^{N,cyc}_t = \ln Q^{N,cyc}_{t-1} + (\Delta\ln Q^*_t - g_y)$$

Potential is the cumulant of its growth. `ln_QN` is a trending I(1) level (drift `g_y`); `ln_QN_cyc` is its de-drifted (SS=0) companion that downstream gap-based ECM targets read.

### E3 — Reconciliation identity (au_pac.mod:2296–2297)

Live:
```
ln_QN_recon = w_qn_m*ln_QN_m + w_qn_nm*ln_QN_nm + w_qn_nmk*ln_QN_nmk
            + w_qn_dw*ln_QN_dw + w_qn_ag*ln_QN_ag;
```
$$\ln Q^{N,\text{recon}}_t \equiv w^{QN}_m\ln Q^N_{m,t} + w^{QN}_{nm}\ln Q^N_{nm,t} + w^{QN}_{nmk}\ln Q^N_{nmk,t} + w^{QN}_{dw}\ln Q^N_{dw,t} + w^{QN}_{ag}\ln Q^N_{ag,t}$$

An independent variable that re-sums the five sector *level* potentials at the same GVA weights. Because each `ln_QN_j` is the cumulant of `dln_y_star_j` and `dln_y_star` (E1) is the weighted sum of those same growths, `ln_QN_recon ≡ ln_QN` holds to floating point (live residual ≈ 1×10⁻¹³ across all shocks; the old paper reports 4.6×10⁻¹⁴ on the commodity IRF). This is a no-leakage check on the disaggregation, not a behavioural equation.

### E4 — Bottom-up realised GDP (au_pac.mod:2299–2303)

Live:
```
ln_Q = w_qn_m*ln_Q_m + w_qn_nm*ln_QN_nm + yhat_nm_resid + w_qn_nmk*ln_Q_nmk
     + w_qn_dw*ln_Q_dw + iv_gap + w_qn_ag*ln_Q_ag;
```
$$\ln Q_t = w^{QN}_m\ln Q^m_t + \big(w^{QN}_{nm}\ln Q^N_{nm,t} + \hat y^{nm,\text{resid}}_t\big) + w^{QN}_{nmk}\ln Q^{nmk}_t + w^{QN}_{dw}\ln Q^{dw}_t + iv^{\text{gap}}_t + w^{QN}_{ag}\ln Q^{ag}_t$$

Realised GDP is a genuine VA sum: mining VA (`ln_Q_m = ln_QN_m + q_m_gap`), non-mining-market potential **plus its residual gap** `yhat_nm_resid` (the latter already in GDP-share units, which is why it is added not weighted), non-market VA, dwellings VA, the inventories contribution `iv_gap`, and agriculture VA (`ln_Q_ag = ln_QN_ag + yhat_ag_gap`). The cyclical content is dominated by `yhat_nm_resid` plus `w_qn_m·q_m_gap` and the small `w_qn_ag·yhat_ag_gap` + `iv_gap`; non-market and dwellings contribute almost no cycle.

### E5 — The F2 gap-as-residual flip (au_pac.mod:1930–1932)

Live:
```
yhat_au = ln_Q - ln_QN;
```
$$\hat y^{au}_t = \ln Q_t - \ln Q^N_t$$

The aggregate output gap is the **residual** of the bottom-up GDP build (E4) and the weighted-sum potential (E1/E2) — *not* an independent accumulator. This is the "F2 flip": the realised gap reconciles the production aggregate with the expenditure side, making it a production/demand hybrid. `yhat_au` feeds consumption (au_pac.mod:1803), the labour-hoarding/hours accelerator (`alpha_h_y`), automatic stabilisers (`alpha_tau`, `phi_g`), and investment.

### E6 — LR-neutral trend employment (the `lambda_hyst` gate) (au_pac.mod:2477)

Live:
```
dln_n_star_bar = dln_pop_bar + dln_emprate + dln_lfp_star - lambda_hyst*sigma_ces*rw_gap;
```
$$\Delta\ln \bar N^*_t = \Delta\ln \overline{pop}_t + \Delta emprate_t + \Delta\ln lfp^*_t - \lambda_{hyst}\,\sigma_{ces}\,rw^{gap}_t$$

Trend (supply) employment growth = labour-supply headcount growth = population × participation × (1−u*), i.e. `dln_pop_bar` (population) + `dln_emprate` (the NAIRU (1−u*) margin) + `dln_lfp_star` (participation, extensive margin). The `−lambda_hyst·sigma_ces·rw_gap` term is the *only* channel by which a transitory real-wage gap could leak into trend; with `lambda_hyst = 0` it is dead, so the model is long-run neutral. (`lambda_hyst` also gates two reporting-only investment-trend bars, `dln_ib_star_bar` au_pac.mod:2568 and `dln_ih_star_bar` au_pac.mod:2575 — both inert at 0.)

## Parameters (name | value | role | status | source)

### Five-way GVA potential weights (Σ = 1.0000)

| Name | Value | Role | Status | Source |
|---|---|---|---|---|
| `w_qn_m` | 0.1180 | Mining VA share | CALIBRATED — I-O-bridged FY GVA share (10yr avg) | au_pac.mod:1314 |
| `w_qn_nm` | 0.5830 | Non-mining-market (ex-ag) VA share | CALIBRATED — I-O bridge; LOAD-BEARING for GDP-P=GDP-E recon (au_pac.mod:1302) | au_pac.mod:1315 |
| `w_qn_nmk` | 0.1849 | Non-market public (pubadm+edu+health) VA share | CALIBRATED — I-O bridge | au_pac.mod:1316 |
| `w_qn_dw` | 0.0928 | Ownership-of-dwellings VA share | CALIBRATED — separate statistical trend | au_pac.mod:1317 |
| `w_qn_ag` | 0.0213 | Agriculture+forestry+fishing VA share (carved from w_qn_nm) | CALIBRATED — 10yr-avg chain-vol VA share (I-O cross-check 0.0217) | au_pac.mod:1385; results_farm_gap.txt |

Sum = 0.1180+0.5830+0.1849+0.0928+0.0213 = **0.99999…≈1.0** (verified). All five are calibrated VA shares from the I-O bridge (`data/build_io_bridge.py`, ABS 5209.0 I-O Tables, cross-checked vs ABS 5206 chain-volume industry GVA) — not estimated. They are **load-bearing**: the comment at au_pac.mod:1302-1303 warns that `Σ wᵢ·mᵢ ≈ w_qn_nm` must hold for the GDP-P=GDP-E reconciliation, else `yhat_nm_resid` responds under permanent trend shocks.

### Balanced-growth trend rates (%/quarter) (au_pac.mod:1114–1129)

| Name | Value | Role | Status | Source |
|---|---|---|---|---|
| `g_lambdaN` | 0.40 | Labour-augmenting (Harrod-neutral) tech growth = labour-productivity growth | CALIBRATED — re-scaled 2026-06-25 from Hicks-residual 0.22 (Harrod-neutral unification) | au_pac.mod:1118 |
| `g_pop` | 0.35 | Population/labour-force trend growth | CALIBRATED | au_pac.mod:1119 |
| `g_prod` | =`g_lambdaN`=0.40 | Labour productivity growth | DERIVED | au_pac.mod:1120 |
| `g_y` | =`g_prod`+`g_pop`=0.75 | Master BGP real-aggregate drift | DERIVED | au_pac.mod:1121 |
| `g_c=g_ib=g_ih=g_world=g_x=g_m=g_g` | =`g_y`=0.75 | All real-aggregate LR drifts pinned to BGP | IMPOSED — balanced growth | au_pac.mod:1122–1128 |
| `g_qm` | =`g_y`=0.75 | Mining-capacity potential drift | IMPOSED — supply BGP | au_pac.mod:1387 |
| `g_qnm` | =(g_y − w_qn_m·g_qm − (w_qn_nmk+w_qn_dw+w_qn_ag)·g_y)/w_qn_nm = **g_y** | Non-mining-mkt potential drift, **offset** so VA-weighted `dln_y_star` stays exactly `g_y` | DERIVED-offset | au_pac.mod:1388 |

The `g_qnm` offset is the key construction trick: it guarantees the VA-weighted aggregate potential trend (E1) is *exactly* `g_y` regardless of the individual sector drifts; with `g_qm=g_y` and Σw=1 it resolves to `g_qnm=g_y`, but the formula keeps the aggregate trend exact if any sector drift is re-pinned.

### Hysteresis / neutrality

| Name | Value | Role | Status | Source |
|---|---|---|---|---|
| `lambda_hyst` | **0** | LR-neutrality switch: gap→trend leakage off (=1 recovers hysteresis) | IMPOSED — LR money-neutrality; "DO NOT restore" (mandate 62e5262) | au_pac.mod:1428 |
| `sigma_ces` | 0.5366 | Aggregate single-sector CES elasticity (used in the gated trend-emp leg only) | ESTIMATED — labour-FOC, t≈12.9 (see CES block) | au_pac.mod:1310 |

### Sector elasticities feeding the sector potential laws (documented fully in their own specs)

| Name | Value | Role | Status | Source |
|---|---|---|---|---|
| `sigma_nm` | 0.545 | Non-mining-market CES substitution elasticity (bites in aggregator) | ESTIMATED — domestic-deflator labour FOC, t=12.88, R²=0.615 | au_pac.mod:1074; results_ces_nm_deflator_retest.txt |
| `alpha_nm` | 0.35 | Non-mining-market CES capital share | CALIBRATED | au_pac.mod:1353 |
| `kappa_qk_m` | 0.51 | Mining capacity elasticity to reproducible capital (CRS-CES capital share) | CALIBRATED — ABS 5204 GOS split | au_pac.mod:1333 |
| `kappa_qk_g` | 0.1079 | Public-capital output elasticity = CFC/(COE+CFC) | CALIBRATED | au_pac.mod:1337 |
| `kappa_qh` | 0.95 | Ownership-of-dwellings VA elasticity to dwelling capital (~1; Production-of-Rent) | CALIBRATED — validates PEER-A | au_pac.mod:1376 |

## Shocks (name | what it perturbs | std)

This closure block has **no shocks of its own** — `dln_y_star`, `ln_QN`, `ln_QN_recon`, `ln_Q` and `yhat_au` are all identities. Supply shocks enter through the *sector* potential laws and labour-supply objects (documented in their own specs):

| Shock | Perturbs | std (source) |
|---|---|---|
| `eps_y_nmk` | Non-market potential growth `dln_y_star_nmk` | see non-market spec |
| `eps_y_ag` | Agriculture potential growth `dln_y_star_ag` | see agriculture spec |
| `eps_ag` | Agriculture weather gap `yhat_ag_gap` | σ=0.05854 (results_farm_gap.txt) |
| `eps_q` | Non-mining-market demand/gap forcing (into `yhat_nm`→`yhat_nm_resid`) | see gap-law spec |
| `eps_q_m` | Mining utilisation gap `q_m_gap` | σ≈0.018 (mining spec) |
| `eps_lambdaN_LR`, `eps_gprod` | Labour-augmenting technology `ln_lambdaN_LR` (→ all sector potentials) | see CES/TFP spec |
| `eps_tot_perm` | Permanent commodity-price trend `pcom_bar` (→ mining capacity, s_bar) | see commodity spec |

## Reference-model counterpart

- **FR-BDF (wp736, §4.3) / wp1044 update.** AU-PAC's CES + factor-FOC + PAC supply engine is the FR-BDF block, but FR-BDF is single-sector. AU-PAC confines that full engine to the non-mining-market branch and adds four thinner branches around it. *AU differs:* the five-way GVA partition and the reconciliation identity are an AU addition driven by the commodity-exporter structure.
- **ECB-BASE / ECB-MC (wp3119).** AU aligns on the gap-based, de-drifted (SS=0) trend architecture and LR neutrality. ECB-BASE is single-sector market output; AU adds the sectoral split. The gap-as-residual flip is AU's own closure (ECB-MC accumulates the gap demand-side).
- **PEER-A (Murphy / Outlook).** The closest AU comparator. AU borrows PEER-A's structure for several branches: agriculture as **GAG = GAGU (potential) + GRAIN (weather)** (au_pac.mod:2256-2265, results_farm_gap.txt), dwellings as a single demand-determined **Production-of-Rent** quasi-industry (`kappa_qh≈0.95` validates PEER-A's capital elasticity ≈1), and non-market as a demand-determined HUC industry. *AU differs:* AU keeps the FR-BDF/ECB CES + PAC core for the non-mining market (PEER-A is CES + ECM-everywhere with adaptive expectations ≈ AU's VAR regime).
- **PEER-B.** AU adopts PEER-B's "housing-land FF grows with working-age population, efficiency λ with labour efficiency" for the dwellings land leg, and PEER-B's balanced-growth handling of mining productivity (lambdaN passes at +1, not attenuated). Potential reading **actual** capital is the universal convention across FR-BDF/ECB-BASE/ECB-MC/peer AU models (memory: project_capital_in_potential_output).

## Staleness vs old paper

The old paper's §4.2.1, §4.2.4/§4.11.4 and §9.0 already describe the five-way split, the reconciliation identity and the F2 flip correctly *in prose*. The defects are **stale line citations**, **stale variable naming in the CES equation**, and **missing/over-stated features**:

1. **WRONG line citations throughout §4.2.** The old paper cites `au_pac.mod:1862` for `yhat_au` (×3: §4.2 intro, §4.2.1), `au_pac.mod:2300` for `dln_y_star`, `au_pac.mod:2176` for `ln_QN_recon`, `au_pac.mod:1872` for the non-mining gap, `au_pac.mod:2032-2140` for sector accumulation. The LIVE lines are: `yhat_au` = **1932**, `dln_y_star` = **2410**, `ln_QN_recon` = **2297**, `ln_Q` = **2303**, weights = **1314-1317,1385**. All must be re-cited (≈80 commits of drift since 2026-06-19).

2. **The CES potential equation (§4.2.2, eq at line 491) is STALE in two ways.** (a) It still writes `+ ln_TFP` and `− kappa_unm·u*_gap/100`; the LIVE `ln_QN_nm` (au_pac.mod:2221) uses `+ ln_lambdaN` (labour-augmenting, inside `ln_N_eff+ln_lambdaN`) and **kappa_unm is RETIRED** (au_pac.mod:1141) — the NAIRU now enters via effective labour supply `dln_emprate`, not an additive shifter. (b) The TFP→GDP rebuild made +1% TFP→GDP exactly 1:1 (k*→0) and the three sector residuals zeroed (memory: project_tfp_potential_frbdf_rebuild); the old paper predates this.

3. **`lambda_hyst` under-documented as a live, load-bearing neutrality switch.** The old paper mentions `lambda_hyst = 0` only in passing (§4.12, line 1806). It should be documented HERE as the gate on `dln_n_star_bar` (au_pac.mod:2477) and the two investment-trend bars, with the "DO NOT restore" mandate (62e5262) and the verified LR-neutrality (VAR `ln_QN_cyc` −0.09%@Q40→0%@Q1000; memory: project_potential_output_hysteresis).

Secondary/missing items: the old paper's §4.2.3 mining block (`pcom_gap = rho_pcomgap·lag + dln_pcom`, ρ=0.745) is **superseded** by the P1-P3 commodity refactor (`pcom_bar`/`pcom_level`/`pcom_gap` level-EC at `lambda_pcom=0.10`, au_pac.mod:2051-2056) and the `s_bar` Dutch-disease RER trend (au_pac.mod:2065) — both absent from §4.2. The non-market branch is now **demand-determined** (au_pac.mod:2149, `dln_y_star_nmk` reads the aggregate-potential drag `(1-kappa_qk_g)·(dln_y_star(-1)-g_y)`), not the old exogenous statistical trend the §4.2.1 table implies. The dwellings/farm/mining/non-market potential laws all now carry the **effective-labour-supply legs** (`dln_pop_bar + dln_emprate + dln_lfp_star + dln_h_star + dln_lambdaN`) for 1:1 response to population/NAIRU/participation/hours/productivity — entirely post-paper.

## Reusable framing (old-paper prose worth keeping)

- **§4.2 intro (line 453):** the motivation for the split — mining is "roughly 80%-foreign-owned, import-heavy in its capital build-out, near-insensitive to domestic interest rates, and price-takes on a world commodity market", and treating it as another CES branch "produced first-order sign errors in exactly the commodity / terms-of-trade scenarios the model exists to run." Excellent, keep verbatim.
- **§4.2.1 (line 485):** the characterisation of the F2 flip as "the **F2 production/demand hybrid**: the realised gap reconciles the bottom-up production aggregate with the expenditure side rather than being an independent random-walk accumulator." Keep.
- **§4.11.4 (line 1770):** the reconciliation-identity exposition and the "machine zero, confirming no leakage across the disaggregation" framing, plus the `sd_gap` expenditure-vs-production discrepancy diagnostic that "exposed the inverted commodity-boom sign of the earlier draft." Keep (update the line cites).
- **§9.0 (line 2604):** the compact one-paragraph statement of the five weights with the agriculture carve-out rationale ("weather-driven farm shocks no longer move the market-sector employment trend"). Keep — but drop the stale `kappa_w = 34.32` (live is **24.5**, au_pac.mod:1138) and the stale `theta_g_nmk = 0.7551` framing (now demand-determined).
- The §4.2.1 sector table (Sector | Weight | Treatment) is a good template — refresh the "Treatment" column for the non-market (now demand-determined) and dwellings (Production-of-Rent + effective-labour land leg) rows.
