<!-- model-sha1: 3ccc44b8f67598b087c466f3abcf4408c64c9b5b | repo-head: 67313c58 | written: 2026-10-05 (IR0.4) -->
# IR0.4 — re-verification of every R and I item of FINDINGS.md

**Instruments.** Twin numbers: `tools/reverify_ir0.py` over `research/comparators/comparator_overlays_2026-09-29/auspac_ddform.csv` (the L169A
record CSV; all 36 rec169 arm reports carry mod sha1 3ccc44b8…), full table in **`reverify_numbers.md`** (189 claims). Paper numbers:
`tools/reverify_papers_ir0.py` over `research/comparators/comparator_irfs_2026-09-26/all_models.csv`, full table in **`reverify_papers.md`**. Code
claims: Dynare's own `dd_twin/model/consumption_joint/model/json/modfile-original.json` (the compiled equation list of the record; its
line numbers are one below the `.mod` lines FINDINGS cites, same equations) and `model_facts.py` for values. h = 0 at impact everywhere
(the CSVs' `h` column; `SUMMARY_peaks.md` uses the same convention).

**Arm ambiguity.** Most R claims do not say whether the reviewer read the real-held arm or its `_neer` (nominal-held) clone. The script
tries both, and every regime the finding allows, and reports which candidate reproduces the number. Tolerance: max(0.0055, 3 %).

## Result

**189 twin claims: 177 MATCH, 12 DIFFERS** `[stated]`. Of the 12:

| claim | what the twin shows | verdict |
|---|---|---|
| M1 "R0 output gap −0.75 at Q1" | −0.75 at h=1 (MATCH); −0.598 at h=0 | the reviewer's "Q1" is h=1; no change |
| M3 "FR-BDF 6.2.5 twin HY FX −0.24 at impact" | −0.24 at h=0 (MATCH); −0.397 at h=1 | as stated (h=0); no change |
| M4 "\|FX\| ≤ 0.07" (HY, MCE) | HY max 0.040, MCE 0.029 | claim is an upper bound and holds; no change |
| **M4 "business investment −1.4"** | business-investment trough R0 −2.32@6, HY −2.27@6, MCE −1.26@5; **total**-investment trough R0 −1.435@6, HY −1.414@6, MCE −0.758@5 | the reviewer's number is the TOTAL-investment trough, compared like-for-like with the paper's TOTAL investment −0.60 (D.7 has no business-investment panel); only the label is wrong. [corrected 2026-10-05 at IR1.7: the first reading here called it a business-investment misquote] |
| M7 investment-shock row read as employment | the row reproduces on **unemployment** (−0.440@2, +0.474@13) | the row's variable is unemployment; no change |
| M17 "total investment ≈ −0.4" | −0.387..−0.416 | "≈" holds; no change |
| M17 "output gap +0.62" | +0.620 at **h=15** (end of the hold, `_neer` R0/HY); the peak is +1.19@1 | reviewer read h=15; recorded |
| C1 "output gap +0.16..0.20", "policy +0.10..0.14" @99 | 0.157/0.170/0.200; 0.100/0.128/0.142 | ranges hold; no change |
| **C1 "world demand GDP real-held +0.64"** | peak **+0.674..+0.693**@3 | **DIFFERS slightly**; the point (nominal-held +0.98 vs real-held) stands |

**Paper side** (`reverify_papers.md`), every quoted paper number reproduces (REBASE Fig 8 CPI −0.19..−0.21 at h=5–7, GDP-deflator
−0.33..−0.37, policy −0.25..−0.29; FR-BDF 5.2.7 CPI −0.062@11; the monetary overshoots REBASE +0.071@39 / Hybrid +0.073@31, ECB-BASE
none (max −0.014), FR-BDF 2026 +0.009..+0.043; FX jumps REBASE +2.45@0, FR-BDF 2026 +1.477@0, FR-BDF 6.2.5 hybrid −3.079@0; ECB-BASE D.7
FX +4.004@0, exports −0.803, imports +0.131, GDP −0.274; REBASE Fig 10 consumption −0.16..−0.26 @39; REBASE Fig 12 Hybrid GDP +0.592@39;
FR-BDF 5.2.6 GDP deflator +1.02@0, peak +1.589@2; **ECB-BASE D.9 GDP deflator +1.044 pp ann. @0** (C3); **FR-BDF 2019 5.2.2 long rate
0.330 @5 from 0.999 @0, i.e. ≈ 0.80/q** (C3)) `[stated]`, **except**:

- **M8:** "+0.11..+0.26 (FR-BDF)" is FR-BDF's **GDP** at impact (+0.110 / +0.115 / +0.262), and "+1.06 at h=0 (REBASE)" is REBASE Fig 14's
  **GDP** (that figure has no exports panel). The papers' **exports** at impact are **+0.82..+0.97** (FR-BDF 2019 5.2.3 +0.834, FR-BDF
  2026 4.6.1 +0.820/+0.969). The finding stands on both objects (twin exports +0.005@0, GDP +0.001@0) and is larger than stated for exports.
- **M10:** REBASE Fig 5's pre-move troughs are −0.60 (Backward), −0.61 (Hybrid) and **−1.18 (Full MCE)**. The twin's MCE −2.19@15 is
  therefore ≈ **1.85×** the paper's own Full-MCE line, not 3.5–5× (that ratio compared MCE with the backward/hybrid lines).

## I items and code claims (quoted from the compiled equation list)

- **M1 H1-a** `[stated]` — `AU_PIW_GAP = res_AU_PIW_GAP + 100*(diff(log(AU_W)) − diff(AU_PROD_LAB)) − AU_PIBAR` (`.mod` :2570);
  `AU_PROD_LAB = AU_EFF_L + AU_LSUP_L − AU_NSUP_L` (:3017); the price host `diff(log(AU_PQ_NM)) = … + AU_PIW_GAP*au_pq_ulc_sr/100 + …`
  (:2560); `au_pq_ulc_sr` = **0.3488** (model_facts). So a level step in `AU_EFF_L` enters `diff(AU_PROD_LAB)` in one quarter only:
  the algebra of H1-a is as written. Whether it CAUSES the positive CPI lobe is IR2.A1's measurement, not this file's `[inferred]`.
- **M2 H2-a** `[stated]` — `AU_E_L = AU_E_L(−1) + res_AU_E_L + ΔAU_S_GAP + ΔAU_S_BAR − au_lambda_ppp*(AU_PCM_AUD_L(−1) − AU_PQ_NM_CYC(−1)
  − AU_S_BAR(−1))` (:2663), `AU_PCM_AUD_L = AU_PCM_F_L + AU_E_L`, `AU_PQ_NM_CYC` a cumulated price-level deviation (:2654);
  `au_lambda_ppp` = **0.0937**/q; `au_taylor_rho` = **0.9525** (FINDINGS "0.953").
- **M3** — the R0 `AU_S_GAP` law has backward persistence `au_s_rho` = **0.775** and a UIP coefficient `au_s_uip` = 0.0185 on `AU_PV_I_UIP`
  (:2387). The forward regimes' laws are generated by `build_joint_mce.m` and are IR2.A3's object.
- **M4 H4** `[stated]` — the UIP leg `AU_PV_I_UIP` (:2471) is a weighted sum of belief states (`AU_BS_I_GAP`, `AU_BS_PI_GAP`, gaps, US
  rates, `AU_DPCOM`, …) and contains **no** term-premium or 10-year term; `AU_I10Y_GAP = AU_PV_I + AU_TP_GAP + res` (:2384). A term-premium
  shock reaches the exchange rate only indirectly.
- **M5** `[stated]` — `AU_P_OIL_USD_L = AU_P_OIL_USD_L(−1) + 100*AU_DPCOM + 100*ΔAU_PCOM_BAR` (:2342) reads no fuel price; export prices
  (`AU_PI_X` :2600, `AU_P_X_STAR_L` :2606) read `AU_P_OIL_AUD_L = AU_P_OIL_USD_L + AU_E_L` (:2696). The fuel price's only readers are
  `AU_P_FUEL_AUD_L` (:2669) → `AU_P_M_E_STAR_L` (:2681) and `AU_PI_M_E` (:2684). **The comparator README's "the fuel price also enters
  export prices" is wrong**, as FINDINGS says.
- **M7 H7** — `au_n_pac_L1` = **0.7980** (FINDINGS quotes 0.793: corrected), `au_n_dy` = 0.2314 (`AU_N_MKT` :2531).
- **M8 H8** `[stated]` — the export host `diff(log(AU_X_NR)) = … + au_ecm_pac_x*AU_X_NR_GAP(−1) + … (AU_YHAT_US*au_x_us/100 + AU_S_GAP*au_x_fx/100
  + …)/(1−au_w_x_res)` (:2741) has **no world-demand term**; `AU_WDR_L` is read only by the target `AU_X_NR_O` (:2744) and by `AU_WDR_DD`.
  World demand therefore reaches exports only through `AU_X_NR_GAP(−1)`: a zero impact-quarter effect by construction.
- **M11** — R0 10-year +1.410@16 on the real-held arm and +1.409@16 on the nominal-held arm: the anomaly is on **both** (the workflow's
  question). HY/MCE +0.400@0 on both.
- **M12** `[stated]` — `AU_PGDP = AU_YEN/AU_YER` (:3290); `AU_SD_N = AU_YEN − AU_GVAN − AU_TLS_N` (:3347). The measurement is IR2.E1's.
- **M16** `[stated]` — `AU_I_GAP = au_taylor_rho*AU_I_GAP(−1) + au_taylor_pi_r*AU_PI_GAP(−1) + au_taylor_u_r*AU_U_GAP(−1) + res` (:2243): both
  feedback terms are LAGGED one quarter, so the rule cannot react in the impact quarter to any non-rate shock.
- **C2** `[stated]` — `comparator_arms_probe.m`'s VARIANTS override only `au_taylor_{rho,pi_r,u_r}` and `au_s_{rho,uip,tot,pi,nfa}`; the tax
  stabiliser `AU_TAU_G_GAP` (:2852, `au_tauG_ygap`, `au_rho_stab_1/2`, `au_kappa_wG_stab`) and the transfers `AU_TR_H_FISC` (:2888),
  `AU_TR_H_REAL_GAP` (:2945, `au_alpha_tr_tauG`, `au_alpha_tr_u`, `au_alpha_tr_payg`) stay live under `rulefix_fxfix`.
- **C4** `[stated]` — `rows_of`: `real_wage = 100*AU_RW_L`, `real_exchange_rate = −(AU_S_GAP + AU_S_BAR)`, `trade_balance = 100*((X−M)/Y)` in volumes.
- **C7** `[stated]` — DISCLOSURES line 1's fiscal unemployment peak (R0 −0.49, MCE −0.31, HY −0.44) **reproduces the class table** (`eps_g`,
  `class_table_report.txt`: −0.4941 / −0.3115 / −0.4406), the rule ON and G sized at the GDP peak. The comparator's −0.41/−0.41/−0.30 is
  `fisc_1pct_rho09_ruleoff` (rule and FX held, AR(0.9)): a different conditioning. **Both are current; line 1 is not stale.**

## Corrections written into FINDINGS.md (dated, nothing deleted)

M4 (business-investment trough and the paper's total-investment object), M7 (`au_n_pac_L1` 0.798), M8 (paper series are GDP; exports
+0.82..+0.97), M10 (≈ 1.85× the Full-MCE line), M17 (gap +0.62 read at h=15), C1 (real-held peak +0.67..+0.69), C7 (line 1 current),
M11 (both arms). **No finding is struck**: every one reproduces in substance.
