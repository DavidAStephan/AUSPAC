<!-- model-sha1: 7081edc06668620ebf632719895dbc87e5244a00 | repo-head: 3ea9cfb | flags:  | written: 2026-10-27 -->
<!-- NB stamped with the WORKING-TREE hash (SP.D landed); auspac_model_object.json is stale (0b94a213). The Tier 0 reads it for au_delta_k_m and au_g_ib only; SP.D moved neither. -->
# SCOPE SP.K: the SP.M8 capital stocks re-anchored to ABS (RULING R351, register §1.-1042; doctrine R272)

**What this is.** A Tier 0 scope, MATLAB-free, written while MATLAB was busy. Nothing under `auspac/`, `archive/`, `data/` or the register was edited.
- Tool: `tools/sp_k_stocks_t0.py <repo> [--csv out.csv] [--after <dbase.mat>]`
- Evidence: `evidence/sp_k_t0/sp_k_stocks_t0.txt` (the printout) and `sp_k_stocks_t0.csv` (every candidate history, residual and knock-on, quarterly)
- Claims are marked **[stated]** when the code or the printout shows them directly, and **[inferred]** otherwise.

⚠ **Name collision.** The id `SP.K` is already taken: `PREREG_SP_K0…K6.md`, `apply_SP_K4…K6c.py`, `evidence/sp_k/` and `tools/sp_k_t0.sh` belong to the SP.K programme of 2026-10-15 (business-investment host, R248).
This scope uses `sp_k_stocks_*` and `evidence/sp_k_t0/`, which collide with nothing. **Recommendation:** give the row an id of its own, e.g. **SP.KS** (`PREREG_SP_KS.md`, `apply_SP_KS.py`,
switch `AUSPAC_KS_STOCKS`). `SP.KS` does not appear anywhere in the register [stated, grep].

---

## 0. The answer in one paragraph

The stocks miss ABS for three separable reasons, measured below.
1. **The flow covers less than the stock it is anchored to.** `k_nonmining_market` (and so `k_market`) contains the whole economy's ownership transfer costs (OTC): 20.2 % of the stock in 1993 and 10.7 % in 2025. No model flow carries OTC. `AU_IB_NM` and `AU_IB_M` equal the ABS GFCF of exactly the 15 non-mining industries and of mining (June-year ratio 1.000 in every year), so the market flow is 0.889 of the market GFCF the anchored stock implies.
2. **One constant depreciation rate cannot follow ABS's rising rates.** ABS's own quarterly rate for non-mining rises from 0.0118 (1994) to 0.0179 (2025); for dwellings from 0.0049 to 0.0085. The compiled rates are constant (0.0134, 0.00718). A single rate can hit ABS 1993 from the 2025 anchor (0.0135 for AU_KB, 0.0072 for AU_KH, both almost exactly the compiled rates), but it cannot hit the mid-sample path: AU_KB / k_market is 0.855 in 2005.
3. **AU_KB is not the sum of its parts.** AU_KB and AU_KB_NM are two independent level perpetual inventories at the same rate δ_k. Their difference is therefore a mining stock depreciated at 0.0134 instead of mining's ABS rate of about 0.016. Back-cast from the 2025 anchor, it goes negative from 1993Q1 to 2001Q2 (minimum −269.6 $bn), and it is 482.5 $bn off the SP.DN3 mining stock in 1993Q1. The csv partition itself is exact by construction.

**The design (candidate A)** applies SP.DN3's B2 idiom to each stock, so each stock equals ABS at all 33 June benchmarks:
- AU_KB_NM and AU_KH each get B2 on their own flow.
- AU_KB is built as AU_KB_NM + AU_KM_ABS, an exact identity, so the implied mining stock is the DN3 stock and positive throughout.

**No .mod declaration changes:** `res_AU_KB`, `res_AU_KH` and `res_AU_KB_NM` already exist (`consumption_joint.mod:2075-2077`, `blocks/supply.mod:210-212`) and are zero in projection.

**Launch levels are kept exactly** for AU_KB_NM and AU_KH. AU_KB is −0.18 % and AU_K −0.11 %, because the mining part runs forward at δ_k_m after the last benchmark.

**The main knock-on is not capital itself but measured efficiency.** The capital history re-normalises the CES:
- γ moves −2.3927 → −2.4699 and AU_EFF_L / AU_ELS_L shift by +0.063 to +0.121 (launch +0.121).
- Potential output barely moves (sd 0.0006; launch +0.0011, output gap −0.11 pp).
- The CES capital elasticity at launch rises 0.337 → 0.361.

**Two in-pilot controls would abort the pilot unless the row restates them:**
- `pilot_gate` WALL 7, which requires the capital residuals to be machine zero;
- `supply.m` L2-C3's correlation band [0.40, 0.95]. The record sits at 0.9435 and candidate A reads 0.9783.

The flow-consistent alternative (candidate B: non-mining stock ex-OTC) moves the launch level of non-mining capital by −10.7 %. It is a question for the principal, not this row.

---

## 1. The objects

### 1.1 Equations [stated, `auspac/model/consumption_joint.mod`]

| line | equation | notes |
|---|---|---|
| 3028-3029 | `AU_KB = (1-au_delta_k)*AU_KB(-1) + AU_IB_M + AU_IB_NM + res_AU_KB` | business (market) capital, $bn, level PIM; au_delta_k = 0.0134 (:1892) |
| 3031-3032 | `AU_KH = (1-au_delta_h)*AU_KH(-1) + AU_IH + res_AU_KH` | dwellings; au_delta_h = 0.00718 (:1891) |
| 3034-3035 | `AU_K = AU_KB + AU_KH` | residual-free identity (Check H set) |
| 3061-3062 | `AU_KB_NM = AU_IB_NM + (1-au_delta_k)*AU_KB_NM(-1) + res_AU_KB_NM` | non-mining market capital, the **same** δ_k |
| 2075-2077 | `res_AU_KB`, `res_AU_KB_NM`, `res_AU_KH` declared varexo | exist; the block comment calls them "so the identity can be INVERTED and walled" (`supply.mod:430-436`) |
| 2296-2297, 2318 | `AU_KM_L = au_g_km/100 + AU_DLN_KM + AU_KM_L(-1)`; `AU_DLN_KM = (1-δ_km-g)DLN_KM(-1) + (δ_km+g)(dlog IB_M - g) + res_AU_DLN_KM` | the mining stock (δ_k_m 0.0154, :1345). Since SP.DN3 `AU_KM_L = log(AU_KM_ABS)` in $bn (`blocks/mining.m:199-203`). **Not linked to AU_KB** |
| 1880-1881, 1390 | `au_ces_gamma_l`, `au_ces_kl0_nm`, `au_q_gap_launch` | literals derived from the capital history (below) |

### 1.2 Readers [stated unless marked]

- **AU_K → potential.** `AU_YSTAR_L` is a CES in log AU_K and AU_ELS_L (:3044, σ 0.5366, α 0.35, γ = au_ces_gamma_l). From there:
  - AU_Y_GAP (:3230), AU_PROD_TR (:3047, the price-target markup base);
  - AU_HH_YPOT (:2213, the consumption target's income);
  - the government targets (:2843, :2858, :2864), AU_QN_NMK_L (:3017), AU_IV_L (:3122).
  - LR rows: `AU_K`, `AU_YSTAR_L` and `K_over_YSTAR` (`probes/lr_probe.m:537`, = dlog AU_K − 100·d AU_YSTAR_L) are R96 family objects (`aux/check_lr_neutrality.py:75`).
- **AU_KB_NM:**
  - `AU_QN_NM_L` (:3071, the sector CES with au_ces_kl0_nm), which feeds AU_YHAT_NM_DEM (:3254);
  - `AU_Q_GAP` (:2396), read by the IB_NM host at `au_binv_kacc` = **0** (:2384; R242, `business_inv_block_report.txt:23`), so q is **inert** in the joint;
  - LR rows: `AU_KB_NM` is an R96 family object, plus the R143/R203 LR4 rows (HY/MCE only).
- **AU_KH:**
  - `AU_HD_GAP` (:3059, AR 0.714 on −(dlog KH − g)). It is read by the IH PAC expectation (`pe_ih_o`, `pe_ih_hat`, :2507/:2510) and by house prices `AU_DLN_PH` at au_alpha_ph_hd 0.8547 (:2537).
  - `AU_KDW_L = log AU_KH` (:3167) → `AU_Q_DW` at κ_qh = 1 (:3260, so dwellings GVA is capital-driven) → AU_Q_NM (:3251) and AU_C_RENT_K (:3182).
- **AU_KB** has no reader except AU_K. The "two capital objects" hazard: `AU_DLN_KAGG` is ported unwired (`supply.mod:818`), and `supply.m:576-610` controls L2-C1 and L2-C3 police it.
- **The slow capital mode.** The R96/R99 family is "the business capital stock's return through potential" (`check_lr_neutrality.py:65-70`), so AU_K / AU_KB_NM / K_over_YSTAR / AU_YSTAR_L / AU_YER / AU_IB are exactly the objects this row can touch through the re-estimated blocks and the launch CES elasticity [inferred].

### 1.3 How the history is built now [stated, `auspac/data/build_dbase.m`]

- **:631-647.** `AU_KB = pim_stock_end(AU_IB_M + AU_IB_NM, delta_k, k_market(2025), 2025Q2)` and `AU_KH = pim_stock_end(AU_IH, delta_h, k_dwellings(2025), 2025Q2)`. Each is one anchor at the last June benchmark (SP.M8, R311), forward from it, and back by the exact inverse `K(t-1) = (K(t) - I(t))/(1-δ)` (`pim_stock_end`, :1784). AU_K = KB + KH.
- **:662.** `AU_KB_NM = pim_stock_end(AU_IB_NM, delta_k, k_nonmining_market(2025), 2025Q2)`. This is an independent PIM, not a share of AU_KB.
- **:1037-1053 (SP.DN3).** `AU_KM_ABS = pim_stock_bench(AU_IB_M, delta_k_m, all June benchmarks, k_mining)` (:1797), which drives the mining law. It is built about 400 lines **after** AU_KB.
- **Knock-ons in the same file:**
  - :739-750 AU_HD_GAP history (AR on dlog KH);
  - :767-773 ibase = 2012Q3 (closest-to-NAIRU quarter, K-free) and γ = YER/K at ibase;
  - :779-783 efficiency = the CES inverted at actual K, then a broken deterministic trend;
  - :805-842 AU_YSTAR_L, AU_QN_NM_L, au_ces_kl0_nm = log(KB_NM/K) at ibase, written to `supply_calib.mat`.
- `blocks/business_inv.m:80-84` re-centres AU_Q_GAP at launch (au_q_gap_launch).

### 1.4 The flows [stated]

| flow | source | what it is |
|---|---|---|
| `AU_IB_M` (:153) | `data/mining_investment_quarterly_cvm.csv` (`data/build_mining_investment_quarterly.m`) | Denton proportional-first-difference interpolation of ABS 5204 mining GFCF (annual benchmark), with the 5625 capex mining column as indicator (R309) |
| `AU_IB_NM` (:164) | `data/build_nonmining_investment_quarterly.m` | Denton of the **sum of 15 market-industry GFCF totals** (5204 cols 6, 17, …, 100 — agriculture to other services ex mining / public admin / education / health / ownership of dwellings / OTC), 5625 non-mining capex as indicator |
| `AU_IH` (:198) | `data/dwelling_data_quarterly.csv` `I_dw_cvm_sa` | quarterly dwelling GFCF |

Tier 0 D3 confirms the June-year sums exactly [stated]: IB_M / ABS mining 1.000 and IB_NM / ABS 15 industries 1.000 in every year; IH / ABS dwellings 0.981 (range 0.959–0.996).

---

## 2. Diagnosis (Tier 0, `evidence/sp_k_t0/sp_k_stocks_t0.txt`)

### C0: the record reproduces [stated]

- pim_stock_end at 2025Q2 reproduces AU_KB / AU_KH / AU_KB_NM / AU_K to 0.0.
- ibase = 2012Q3 with |log(YER/K) − γ| = 0.0.
- AU_YSTAR_L and AU_QN_NM_L reproduce to 8.9e-16; au_ces_kl0_nm to 0.0.
- AU_EFF_L, re-derived from the efficiency inversion and its broken-trend OLS (hours from `data/labour_macro_series.csv`), reproduces to 2.4e-15.

**Everything below is about the record.**

### D1: where it misses [stated]

| June | KB/k_market | KB_NM/k_nm | KH/k_dw | KB − KB_NM | k_mining |
|---|---|---|---|---|---|
| 1993 | 0.929 | 1.226 | 0.994 | −260.9 | 214.5 |
| 2001 | 0.866 | 0.999 | 0.942 | −5.4 | 285.5 |
| 2005 | 0.856 | 0.936 | 0.941 | +110.7 | 333.8 |
| 2014 | 0.919 | 0.930 | 0.960 | +888.1 | 998.8 |
| 2025 | 1.000 | 1.000 | 1.000 | +1138.1 | 1138.1 |

Annual growth against ABS:
- AU_KB_NM: corr **0.350**, drift −0.64 pp/yr.
- AU_KB: corr 0.893.
- AU_KH: corr 0.818.

The implied mining stock is non-positive in 34 quarters (1993Q1–2001Q2).

### D4: aggregation and partition [stated]

- `k_market = k_mining + k_nonmining_market` exactly (0.0); it is built that way by `data/build_market_sector_capital.m`.
- The workbook recipe (ALL INDUSTRIES − dwellings − public admin − education − health) reproduces the csv k_market to 1.8e-12.
- **The market stock = the 16 market industries + whole-economy OTC.** OTC is 313 $bn in 1993 (20.2 % of k_nm) and 387 $bn in 2025 (10.7 %).
- The csv's non-mining stock also carries chain-volume non-additivity: nm − 15 industries − OTC = −95.7 $bn in 1993, shrinking to 0 at the 2025 reference year.

### D3: flows [stated]

The market flow (IB_M + IB_NM) is 0.889 of the ABS market GFCF (range 0.820–0.927). The missing part is OTC GFCF: 38–42 $bn a year, which no model flow carries.

### D2: depreciation, quarterly [stated]

**ABS's own rate** (ABS stock with ABS GFCF), mean 1994–2025, with [1994, 2010, 2025]:

| stock | mean | 1994 | 2010 | 2025 |
|---|---|---|---|---|
| market | 0.0149 | 0.0116 | 0.0158 | 0.0184 |
| mining | 0.0161 | 0.0166 | 0.0162 | 0.0168 |
| non-mining (csv) | 0.0148 | 0.0109 | 0.0157 | 0.0189 |
| non-mining, 15 industries | 0.0142 | 0.0118 | 0.0152 | 0.0179 |
| OTC | 0.0250 | | | |
| dwellings | 0.0071 | 0.0049 | 0.0075 | 0.0085 |

**The rate implied by the model's flows** (the B2 bisection):

| stock | mean | range | 2025 |
|---|---|---|---|
| KB | 0.0119 | 0.0085–0.0155 | |
| KB_NM | 0.0113 | 0.0075–0.0152 | |
| KH | 0.0067 | 0.0043–0.0081 | |
| KM | 0.0154 | 0.0137–0.0166 | |
| 15-industry stock | 0.0138 | 0.0105–0.0172 | |

The 15-industry rate is close to ABS's own 0.0142 (§4).

**Verdict:**
- **Mining:** a pure rate mismatch inside AU_KB (δ_k 0.0134 against about 0.016). This is what makes the implied mining stock negative.
- **Non-mining:** coverage (OTC, plus CVM non-additivity) on top of a rate that rises with the asset mix. The model-flow implied rate is pulled down to 0.0075 early in the sample because the stock holds OTC the flow does not.
- **Dwellings:** almost pure time variation of the rate (mean right, path not) [inferred from the table].
- **No single re-calibrated δ fixes any of the three** (D1/D2) [stated].

---

## 3. Design

### Candidate A (recommended): B2 per stock, aggregation exact

```
AU_KB_NM  = pim_stock_bench(AU_IB_NM, delta_k,   June benchmarks, k_nonmining_market/1000)   % every benchmark exact; forward at δ_k
AU_KH     = pim_stock_bench(AU_IH,    delta_h,   June benchmarks, k_dwellings/1000)          % forward at δ_h
AU_KM_ABS = pim_stock_bench(AU_IB_M,  delta_k_m, June benchmarks, k_mining/1000)             % = the DN3 stock (rebuilt here: 0.0 diff)
AU_KB     = AU_KB_NM + AU_KM_ABS                                                             % aggregation identity on the whole history
AU_K      = AU_KB + AU_KH
```

The laws are unchanged. Their existing residuals carry the gap: `res_X = K(t) − (1−δ)K(t−1) − I(t)`.

- **AU_KB_NM and AU_KH:** within each June year this is a **pure depreciation wedge**, (δ_model − d_y)·K(t−1). Tier 0 shows res/K(−1) constant inside every year to the printed digits [stated, csv]. After the last benchmark (2025Q3–launch) it is exactly 0, because the forward path is the law.
- **AU_KB:** res_KB = res_KB_NM + (δ_k − d_m,y)·KM(−1). After 2025Q2 this is (δ_k − δ_k_m)·KM(−1) = −2.29 $bn/q, and it is the only non-zero post-benchmark residual. In projection `auspac_baseline.m:156` zeroes every `res_*`, and neither the `'rebase'` RB list (:358-365) nor the `'hosts'` list (:573) carries a capital residual. So projection AU_KB again accumulates mining at δ_k. That is a pre-existing projection inconsistency (two mining capital laws), now visible as a 2.3 $bn/q launch-window residual [stated / inferred]. It is disclosed; candidate C below removes it.

**No .mod change.** Varexo, equations and declarations are all unchanged. `mod_sha1` changes only through the derived parameter literals [stated: the joint carries them literally, :1390, :1880-1881]:

| parameter | record | candidate A |
|---|---|---|
| au_ces_gamma_l | −2.392711 | **−2.469851** |
| au_ces_kl0_nm | −0.777182 | **−0.775924** |
| au_q_gap_launch | 0.680377 | ≈ **+0.1208 higher** (0.8012) |

au_qm_els0 and au_elsqmt_launch are both re-centred at launch on AU_ELS_L (`supply.m:631`, `consumption.m:144`), so they move by about +0.12. Re-estimated coefficients are reported, not predicted.

### Candidate A2 (rejected)

B2 on AU_KB's own flow and k_market. The benchmarks are exact, but between benchmarks KB ≠ KB_NM + KM (gap up to 0.18 % of KB), so the aggregation does not hold.

### Candidate B (for the principal, not this row)

AU_KB_NM benchmarked on the 15-industry ABS stock, which is what its flow covers (ex OTC):
- implied rate mean 0.0138 (range 0.0105–0.0172), which matches ABS's own;
- residual mean −2.04 $bn/q (against A's +3.47);
- **but** the launch level of non-mining capital moves −10.7 % (3623.7 → 3237.1 at 2025Q2; launch 3770.3 → 3404.0). That re-opens R311's anchor choice (k_nonmining_market).

**Question for the principal:** is whole-economy OTC business capital for the CES? FR-BDF's production-function capital is productive capital, but I have not verified how FR-BDF treats transfer costs, so this is [unverified].

### Candidate C (follow-up, .mod change)

Replace the AU_KB law by the identity `AU_KB = AU_KB_NM + exp(AU_KM_L)` and drop `res_AU_KB`. Projection then has one mining capital object (the DN3 law, δ_k_m) instead of two.
- It changes dynamics: the response of AU_K to mining investment goes through the linearised law at weight δ_km + g = 0.0209, against I/K = 0.0173 at launch [Tier 0 of SP.DN3, `n3_t0.txt`].
- So it can move the eps_* LR rows. It is filed, not bundled. One change at a time.

### δ re-calibration (follow-up)

ABS's own 2025 rates (non-mining 0.018–0.019, dwellings 0.0085) are above the compiled δ_k 0.0134 and δ_h 0.00718. Projection accumulates at the compiled rates. A coefficient row under "calibrate where unidentified, disclose" is a separate question.

---

## 4. Tier 0 numbers for candidate A [stated, printout §A/§K]

### The stocks

| stock | at the 33 benchmarks | annual growth vs ABS | residual mean / sd / max ($bn/q) | sd as % of K | 2025Q3–launch | quarterly dlog corr vs record | 1993Q1 level (record) | launch level (record) | launch q/q growth (record) |
|---|---|---|---|---|---|---|---|---|---|
| AU_KB_NM | exact (0.0) | exact (0.0) | +3.47 / 5.43 / 10.64 | 0.26 % | 0.0 | 0.447 | 1549.7 (1910.4) | 3770.34 (3770.34, 0.0 %) | +0.965 % (+0.965 %) |
| AU_KH | exact | exact | +0.55 / 2.24 / 4.59 | 0.12 % | 0.0 | 0.819 | 1481.9 (1477.7) | unchanged (3172.39) | +0.487 % (unchanged) |
| AU_KB | 9.1e-13 | 4.4e-16 | +2.34 / 5.96 / 9.98 | 0.23 % | −2.28 (−2.29 at launch) | 0.899 | 1762.6 (1640.8) | 4916.13 (4925.07, −0.18 %) | +0.783 % (+0.827 %); last 4q +3.19 % (+3.37 %) |
| AU_K | | | | | | | | 8088.5 (8097.5, −0.11 %) | |

Aggregation and positivity:
- **Aggregation:** KB − KB_NM − KM_ABS max 4.5e-13 (identity).
- **Implied mining stock:** min 212.9 $bn, **positive throughout**.

### Knock-ons (exact recomputations; MATLAB measures the re-estimates)

**Efficiency (AU_EFF_L = AU_ELS_L)**
- The level shifts **+0.0951 (1993Q1), +0.0632 (2008Q3), +0.0761 (ibase 2012Q3), +0.1208 (launch)**; sd 0.0185.
- Regime slopes move 0.837 / 0.167 / 0.130 → 0.732 / 0.195 / **0.211 %/q**. The post-2008 trend efficiency now grows faster than the RBA 0.175 that projection imposes (`auspac_bgp_rate.m`, eff_regime `'rba'`), so the projection drift is unchanged [stated].

**Potential (AU_YSTAR_L)**
- Change sd 0.0006, max 0.0021, launch +0.0011.
- AU_Y_GAP launch −0.0121 → −0.0132 (−0.11 pp); 1995Q1+ sd 0.0102 → 0.0099; corr 0.9986.
- WALL 9 recomputed: mean −0.00005, drift −0.00071 (walls 5e-3 / 2e-2), so it **passes**.
- AU_PROD_TR launch +0.0011.

**CES capital elasticity at launch:** 0.3369 → **0.3608** (it equals α at ibase by construction).

**The O-targets** read AU_ELS_L one-for-one with sample-mean constants (au_binv_scale, au_dwl_scale, au_ibm_leff, au_xnr_leff = 1).
- At launch the target shift is ΔELS(launch) − mean ΔELS(1995+) = **+0.040**. The `'rebase'` add-factors absorb that level for IB_M, IB_NM, IH, X_NR, M, G, HH [inferred from `auspac_baseline.m:358-365`].
- AU_Q_M, AU_Q_AG, AU_NLEAF_* carry AU_QADJ_* / AU_NADJ_* add-factors, which absorb it on history and hold it at launch [stated in their equations].
- The EC-gap histories gain a time-varying component of sd 0.019. This is the channel through which the PAC/EC estimates can move.

**Sector potential and q-gap**
- AU_QN_NM_L: Δ launch +0.0014, sd 0.025, max 0.075 (into AU_QADJ_NM on history).
- AU_Q_GAP: still 0 at launch; history change sd 0.084; gap sd 0.157 → 0.118. Inert at au_binv_kacc = 0.

**Dwellings**
- AU_HD_GAP: launch +0.01322 → +0.01407 (+0.00085); sd 0.0059 → **0.0082** (+39 %). Read by the IH PAC h-vector and by house prices (α_ph_hd 0.8547), both estimated on this history.
- AU_KDW_L: launch unchanged; history change sd 0.020.

**Two controls that would abort the pilot unless restated:**
- **supply.m L2-C3:** corr(AU_DLN_KAGG, dlog AU_KB − g_ib) record **0.9435**, A **0.9783**, against the band [0.40, 0.95] (`supply.m:582`, `auspac_bar`, an assert). mean|diff| 0.0019 → 0.0026.
- **pilot_gate WALL 7:** |res_AU_KB| / |res_AU_KH| < 1e-9 (`pilot_gate.m:461-466`). Candidate A has max 9.98 / 4.59 $bn.

Candidate B is in §3.

---

## 5. The minimal row (proposed id SP.KS; switch `AUSPAC_KS_STOCKS`, default ON, `0` = the record)

### Code, where

1. **`auspac/data/build_dbase.m`**
   - Reorder so the three stocks are built at :645-662 in this order: KB_NM, KM_KS, KH, KB = KB_NM + KM_KS, K = KB + KH. `pim_stock_bench` (:1797) is a local function, so it is callable there unchanged.
   - KM_KS = `pim_stock_bench(AU_IB_M, pprod('delta_k_m'), bq, k_mining)`. Hoist the DN3 benchmark list (`dn3_bq/dn3_bn` idiom) to a shared `ks_bq` built from `m8_C`.
   - At the DN3 site (:1045), when both switches are ON, assert `AU_KM_ABS == KM_KS` to 1e-12 instead of building a second copy.
   - When KS is ON and DN3 is OFF, KB still uses KM_KS (the switches are independent). Disclose it.
   - **P1 asserts** (beside :664): every stock = ABS at every benchmark to 1e-9 $bn; annual growth = ABS to 1e-12; `max|AU_KB − AU_KB_NM − KM_KS| < 1e-12`; `KM_KS > 0` and `AU_KB − AU_KB_NM > 0` on the whole panel; all finite.
   - Print a build line (the ratios to the record at 1993Q1 / launch).
   - Nothing else changes downstream: γ, efficiency, ELS, YSTAR, QN_NM_L, kl0 and HD_GAP are already computed from these stocks and re-derive automatically [stated, :739-842].
2. **`auspac/gates/pilot_gate.m` WALL 7, restated.** This is the SP.DN3 "seam restated" pattern. The residuals are no longer zero by construction; the wall becomes:
   - **(a)** on the post-benchmark window (2025Q3–launch): |res_AU_KB_NM|, |res_AU_KH| < 1e-9 and |res_AU_KB − (δ_k − δ_k_m)·AU_KM_ABS(−1)| < 1e-9. That window is the law itself, the quarters the projection continues from.
   - **(b)** the residual is a **pure depreciation wedge**: within every June year, res_X(t)/X(t−1) is constant to 1e-9 for KB_NM and KH, and for KB after removing the mining wedge.
   - **(c)** the June levels equal ABS to 1e-9.
   - Keep the negative control: a δ error of 1e-4 puts about 0.38 $bn into window (a), which is 4e8× the wall.
   - Add `res_AU_KB_NM` to the walled set. `res_AU_KB_NM` is not on the dbase, so calibrateresiduals solves it: no edit to the `dbase{...} = []` lists (`pilot_gate.m:103-104`, `auspac_baseline.m:106-107`) [inferred from the DN3 note in `apply_SP_DN3.py`].
3. **`auspac/blocks/supply.m` L2-C3, restated** (:576-590). The band text says "the disclosure must be re-read, not the band widened". On the ABS history the linearised recursion tracks the exact PIM at 0.978, so the restated disclosure reads: "related and now close on the ABS history; still a different object (BGP weight, mean|diff| 0.0026/q); AU_DLN_KAGG stays unwired (L2-C1 unchanged)."
   - Proposed band [0.40, 0.99], with the OFF switch keeping [0.40, 0.95].
   - ⚖ This edits the wording of a ruled disclosure, so **name it in the prereg for the principal**.
4. **No change** to `consumption_joint.mod`, `supply.mod`, `business_inv.m`, `auspac_baseline.m`, `mining.*`, `wages.m`.
5. **Offline mirror.** `tools/sp_k_stocks_t0.py <repo> --after <pilot dbase>` checks AU_KB / KB_NM / KH / K against candidate A to 1e-9, plus the aggregation and benchmarks. Its negative control on today's record dbase prints **FAIL** (387 / 361 / 127 $bn) [stated].

### Controls

- **C0.** `AUSPAC_KS_STOCKS=0` gives the record dbase. For KB / KB_NM / KH / K / γ / kl0 / EFF / YSTAR this is 0.0 (Tier 0 C0, run on today's record).
- **P1.** Benchmarks exact (1e-9 $bn); annual growth = ABS (1e-12); aggregation identity 1e-12; implied mining stock > 0 throughout; KM_KS = AU_KM_ABS 1e-12 (Tier 0: 0.0, 9.1e-13, 4.4e-16, 4.5e-13, min 212.9, 0.0).
- **P2.** WALL 7 restated, (a)–(c) above, in-pilot.
- **P3 (REPORTED, recompute offline with `--after`).** γ −2.469851, kl0 −0.775924, ΔELS launch +0.1208, ΔYSTAR launch +0.0011, HD_GAP launch +0.01407. A block-frame difference of more than 1e-6 from these means the pilot read something the scope did not: STOP and trace (the SP.W1 Tier-0-frame lesson).

### Bars (fixed before the run; not predictions)

1. **Pilot ALL PASS**, with WALL 7 and L2-C3 restated and every other wall untouched.
2. **C1: the declared changes only.**
   - No declaration change (dimension triple unchanged).
   - `mod_sha1` changes through parameter literals only.
   - Declared moves: au_ces_gamma_l, au_ces_kl0_nm, au_q_gap_launch, au_qm_els0, au_elsqmt_launch.
   - Every other parameter move is **REPORTED** (re-estimates on the new ELS / HD_GAP / Y_GAP histories).
3. **Check H PASS.** AU_K, AU_YSTAR_L, AU_QN_NM_L, AU_Q_GAP and AU_KDW_L are residual-free and are rebuilt from the same stocks and constants [inferred]. **Check RC PASS** after the recalibration (`mod_sha1` changes, so a stale `rebase_calibration.txt` fails S2 — good).
4. **Screen:**
   - W3e TRUE;
   - **no NEW R0 LR FAIL row vs `auspac/aux/lr_pin.txt`** (diff every FAIL row; the M8 lesson);
   - no R0 panel sign change above 0.05.
5. **Launch trigger → STOP to the principal:** |YUP| above twice the control's (control = the live record after SPDL1, YUP −0.0856), or the GDP / consumption level path Q1–Q4 moving more than 1 pp from the control.
6. **REPORTED:**
   - the imports EC (au_ecm_pac_m 0.1240, its R89 adoption knife-edge since SP.M8) and Check MF S5g;
   - the dwelling PAC fit and the AU_DLN_PH fit (HD_GAP sd +39 %);
   - every EC speed and target constant that moves;
   - the launch CES elasticity;
   - the mining NLS (AU_KB is not read there; expect nothing) [inferred].

### R0 LR rows that could tip (from the record's `probes/lr_neutrality_report.txt`, mod 0b94a213, T = 200; |dev − req|/tol or the settlement ratio)

**Outside the R96/R143 family, so a new FAIL KILLS:**
- LR3 eps_ustar_B **AU_IH** at 0.88 tol. AU_IH is not an R96 object.
- **LR4 eps_pibar_perm R0 AU_KB_NM** at 0.84 tol. R143 covers only the HY and MCE AU_KB_NM / HY AU_K rows (`check_lr_neutrality.py:93`), so this R0 row is not in the family even though it is the slow capital mode.
- LR3 eps_s AU_NFA_GDP at 0.76 tol (eps_s is not a family arm).
- LR3 eps_pibar_au AU_M at 0.68 tol.
- The LR2 AU_K rows: eps_eff_bar 0.9664 (0.67 tol), eps_ustar_A 1.0049 against 1.0383 (0.67), eps_part_bar 0.9676 (0.65). These are permanent supply arms, so the launch CES elasticity (0.337 → 0.361) is the direct lever on them [inferred].

**Family rows** (inherit the 3× tol cap and R99 no-worse-than-record via LR_REF):
- eps_g K_over_YSTAR at 1.00 tol (PASS today; LR_REF −0.008881);
- the 29 R0 rows now CONVERGING under R75 (eps_pibar_au AU_KB_NM 6.9×, AU_K 4.3×, eps_ustar_B AU_K 4.0×, eps_i AU_KB_NM 3.4×, …).
- (the one R0 MOVING row, eps_pibar_au AU_IH at 1.41×, is already pinned LR_OPEN, owner Phase N2, in `lr_pin.txt`.)
- A tip within max(3× tol, |LR_REF|) is disclosed; beyond it, a kill.

**Already OPEN:** eps_pibar_au R0 AU_IB (R278 family) and AU_W_G_GAP (R350, 0.97 tol on the record).

### Risks

1. **Measured efficiency moves more than capital.** ELS +0.06 to +0.12 is the data re-normalising TFP; it is not a defect. It reaches every O-target constant and every EC gap history (sd 0.019). The SP.M8 precedent is that a capital-history row flipped the imports EC adoption (t 1.85 → 1.96, Check MF S5g); expect knife-edges to move. Under R272 the remedy is to re-specify, never to revert to the proxy.
2. **The launch CES elasticity +7 %** acts on every permanent-supply LR row and on the R96 slow mode [inferred]. Diagnose in R0 first (22 s).
3. **The two restated controls (WALL 7, L2-C3).** Each must be restated in the apply script with an OFF-switch path that keeps the old assert, as DN3 did for the mining SEAM.
4. **Post-benchmark mining wedge** (−2.29 $bn/q in res_AU_KB, 2025Q3–launch). This is disclosed; candidate C is the fix.
5. **The OTC question (candidate B)** stays open. Candidate A keeps 10.7 % of non-flow capital in the 2025 anchor, as R311 ruled. Its residual mean (+3.47 $bn/q) is OTC net investment plus the rate mismatch.
6. **Build order.** AU_KB now depends on the mining stock, which `build_dbase.m` builds about 400 lines later. The hoist must not change DN3's output (assert 1e-12).

### Hand acts at landing (not done by a script)

- `export_auspac_model_object` (it is already stale today);
- Check T / structure pin unchanged (no declaration change) [inferred];
- the LR pin re-pin only if a family row is disclosed;
- DD-DESC prose for the capital construction;
- `build_joint_mce.m` regeneration;
- `supply_construction_report` re-read (its capital comparison now reads 1.000 at every benchmark);
- the SP.M8 record of "matched only at 2025" closed in the register.

---

## 6. Evidence index

| claim | where |
|---|---|
| C0, D1–D4, A, B, K numbers | `evidence/sp_k_t0/sp_k_stocks_t0.txt` (sections C0, D1–D4, A, B, K) |
| quarterly candidate histories, residuals, ΔELS/ΔYSTAR/ΔQN_NM_L/ΔQ_GAP/ΔHD_GAP | `evidence/sp_k_t0/sp_k_stocks_t0.csv` |
| SP.DN3 method and its B2 numbers | `apply_SP_DN3.py`, `PREREG_SP_D.md`, `evidence/sp_d_t0/n3_t0.txt` |
| the side finding this scopes | `evidence/sp_d_t0/n3_t0_sidefinding_kb.txt` |
| SP.M8 anchor and its imports knife-edge | `PREREG_SP_M8.md` (Addendum A) |
