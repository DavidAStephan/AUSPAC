# ROW IG7a — household labour income from the income account, deflated by the CONSUMPTION DEFLATOR (the principal's ruling §1.-557(3))
<!-- written 2026-09-24 BEFORE any Tier-0 measurement. Model of record 4d65f8f39529 (RW1c landed on L127A, EMP1 reverted; HEAD 67bdf9af). -->

**Written for:** the session that builds it and the principal reading the result.

## The ruling
§1.-557(3): "household incomes are deflated by the CONSUMPTION DEFLATOR (`AU_EN_C/AU_HH_COR`, the twin's implicit HFCE deflator,
`exp((AU_P_C_L + AU_P_STAR_L + AU_PADJ_C)/100)`), NOT the CPI". IG7a is the labour-income leg; IG7b (mining cash flow) and IG7c (property
income) follow. Re-estimating the income legs (`beta_cl`, `beta_cp`, the saving weights) is a later row.

## What the model does today `[stated]`
Household labour income reaches consumption through two objects, and neither is the income account:
- **The target tilt:** `beta_cl*(AU_WT_H_REAL_GAP(-1) − AU_YH_INC_AGG(-1))`. `AU_WT_H_REAL_GAP` is a ported proxy, AR(0.766) on the lagged
  output gap (`fiscal.mod` [H9]). It also feeds `AU_YH_INC_AGG` and the saving gap `AU_S_H_GAP`, which feeds `AU_FWSTOCK_GAP`.
- **The host leg:** `alpha_c_wb*diff(AU_WB_L(-1))`, with `AU_WB_L = log(AU_HH_DIR) − AU_YSTAR_L − au_wb_l_launch` and
  `AU_HH_DIR = AU_COE/AU_PQ`, so it is **CPI**-deflated. Production's own leg is `alpha_c_wb*((pi_w − pi_c)/100 + diff(ln_n))`, and its
  `pi_c` is CONSUMPTION inflation, so the CPI was a twin substitution.

## Measured before design (dbase of record, 2026-09-24; scratch scripts, not scoreable)
- **The model's consumption deflator follows the ABS HFCE implicit deflator** (5206 T5 A2303940R, SA, already in
  `data/model_data_quarterly.csv`). Measured 1993Q2–2025Q4:
  - the level gap has sd 1.6 % and no drift (+0.7 % in 1993, −0.3 % in 2025Q4);
  - quarterly inflation correlates at 0.48 (sd 0.35 model vs 0.41 data, means 0.584 vs 0.592 %/q).
  - Its history is the model's own law run on data inputs; it is not data.
- **The pipeline-order constraint:** `consumption.m` (pilot step 3) reads `AU_HH_DIR` history for K6 and `au_wb_l_launch`. The
  deflator's history exists only after `prices.m` (step 7c) and `build_sector_layer` (step 6z, `AU_PADJ_C`).
- **K6** (the netted wage-bill growth must be mean-zero, wall 1e-3), re-measured under the new deflator:
  - against `AU_YSTAR_L`: +0.00089;
  - against `AU_NSTAR_L + AU_PROD_LAB`: +0.00046;
  - the CPI record reads +0.00018 / −0.00025.
- **Reader closure of `AU_PADJ_C` in the joint:** 15 identities, all in the nominal reporting layer (`AU_EN_C`, `AU_YEN`, `AU_PGDP`, the
  `AU_SHE_*`, `AU_TLS_N`, `AU_SD_N`, `AU_GDPI_N`, `AU_TBN_GDP`). No dynamic variable reads it.

## The change (three parts, one row)
- **IG7a-D — the consumption deflator's HISTORY is ABS data.**
  - `AU_PADJ_C` becomes time-varying on history: `100*log(IPD/100) − (AU_P_C_L + AU_P_STAR_L)`. It is carried backward from its first
    finite value and forward from its last, and held at its launch value on the projection (the IG5 `AU_NADJ_*` precedent).
  - So the model's consumption deflator equals the ABS HFCE deflator on history, and nominal consumption `AU_EN_C` becomes the ABS
    current-price series. Only the reporting layer moves.
  - It also resolves the order constraint: deflated labour income becomes pure data at step 1 (`AU_COE/(IPD/100)`), and the identity
    holds on it exactly.
- **IG7a-1 — household income deflated by the consumption deflator.**
  - The identity becomes `AU_HH_DIR = AU_COE/exp((AU_P_C_L + AU_P_STAR_L + AU_PADJ_C)/100) + res_AU_HH_DIR`; its history is
    `AU_COE/(IPD/100)` (`build_dbase`).
  - `AU_WB_L = log(AU_HH_DIR) − AU_NSTAR_L − AU_PROD_LAB − au_wb_l_launch`. The trend becomes trend employment plus trend productivity:
    P53's own stated definition ("trend productivity + trend employment"), for which `AU_YSTAR_L` was the stand-in. It is the wage
    block's trend (`AU_RW_L` reads `AU_PROD_LAB`), so real labour income is balanced against the trend its own wage target grows on.
  - K6 is re-read on this object; the wall is unchanged at 1e-3.
- **IG7a-2 — the labour-income gap is the flow, not the proxy.**
  - `AU_WT_H_REAL_GAP = AU_WB_L + au_alpha_wth_payg*AU_TAU_PAYG_GAP(-1) + res_AU_WT_H`: one object for the target tilt (level) and the
    host leg (growth).
  - The PAYG leg is kept: the proxy's labour income is after tax, and `AU_COE` is before.
  - `AU_WB_L` is re-centred at the launch quarter (P57), so the gap starts at zero with no extra constant (RW1c's launch-quarter doctrine
    for levels).
  - `au_rho_wth`, `au_alpha_wth_y` and `au_alpha_wth_u` retire. The coverage row `wt_h_real_gap` goes PORT → DDFORM, and the ratchet is
    re-based by this row's register entry.

## Tier 0 (R0, scratch switch `au_ig7_on` on one compiled copy, dbase patched for the flow variant and restored)
Pre-registered bars, written before any measurement:
- **P1 (law = history):** in the flow variant, `res_AU_HH_DIR` and `res_AU_WT_H` are zero on the history the baseline inverts
  (max |res| < 1e-10).
- **P2 (no-shock):** the calibration closes: YUP, NADD and MUP re-converge (terminal Y gap, u-gap and NM demand within 0.005). RW1c's
  landed no-shock inflation bar still holds: annualised headline inflation within 2.5 ± 0.5 % in every quarter Q4–Q8; the control
  reads 2.39–2.53.
- **P3 (stationarity):** the no-shock labour-income gap satisfies |WT_H(Q200)| < 0.5 % and |WT_H(Q200) − WT_H(Q100)| < 0.1 %.
- **P4 (neutrality of the flow):** on the LR1 (population +1 %), LR2 (efficiency +1 %) and LR4 (inflation target +1 pp) arms,
  |ΔWT_H at Q200| < 0.05 % against the no-shock path.
- **P5 (balanced trend):** the no-shock mean of `diff(AU_WB_L)` over Q21–Q200 is below 1e-4 in absolute value. The control's value
  (YSTAR-netted, CPI) is measured and reported beside it.
- **Reported, not barred:**
  - the monetary 100 bp consumption extremum and quarter (control −0.62 % @Q13, band handled by D2′ with disclosure);
  - the no-shock u-gap peak (control +0.85);
  - the business-investment dip;
  - history corr(flow, proxy).

## Kill clauses
Any of P1–P5 failing at Tier 0; pilot FAIL; a mini FAIL/MOVING row other than R82's pinned cells; a D0 new failure or D3 lost sign on the
landing battery; a guard failing for a reason not named here. A failed row is reverted from its snapshot and recorded.

## ⛔ IG7a as specified: KILLED at Tier 0 on P3 and P4 (R0, 2026-09-24; `evidence/ig7a_t0.txt`, scripts `make_ig7a_t0_scratch.py`, `ig7a_t0_diag.m`)
The dbase of record was backed up, patched and restored, and the md5 was re-verified.

| bar | control (record) | IG7a flow | verdict |
|---|---|---|---|
| P1 law = history | — | max \|AU_HH_DIR − COE/P_C\| = 5.7e-14 over 131 q | PASS |
| P2 calibration closes; inflation Q4–Q8 in 2.5 ± 0.5 | 2.53/2.43/2.39/2.43 | closes (11 passes); 2.53/2.43/2.40/2.44 | PASS |
| P3 no-shock \|WT_H(Q200)\| < 0.5 %, drift Q100→Q200 < 0.1 % | +0.005 % | **−2.87 %** (Q100 −2.85: a LEVEL, not a drift) | **FAIL** |
| P4 \|ΔWT_H(Q200)\| < 0.05 % on LR1/LR2/LR4 | 0.00/0.00/0.00 | LR1 −0.002, LR2 −0.002, **LR4 +5.11 %** | **FAIL** |
| P5 \|mean diff(AU_WB_L)\| Q21–Q200 < 1e-4 | +2.1e-05 | −6.0e-05 | PASS |

**Reported:**
- the monetary consumption extremum −0.630 % → −0.647 % @Q13;
- the no-shock u-gap peak 0.885 → 0.867;
- the IB dip +0.56 → −0.05 %;
- history corr(flow, proxy) 0.169, with the flow's sd 4.3× the proxy's.

**The LR4 failure is the IG7-T0 CPI finding again, now on the consumption deflator.** A permanent +1 pp target leaves the consumption
deflator ~5 % below wages at Q200. The absolute consumption price `AU_P_C_L + AU_P_STAR_L` grows at exactly `AU_PI_C` (the
`AU_PIBAR`/target terms cancel). `AU_PI_C`'s level-EC then compares mixed conventions:
- `(1−ω)·AU_P_QNM_L + ω·AU_P_M_L − AU_P_C_L`;
- `AU_P_QNM_L` is a RAW cumulation of `100·Δlog PQ_NM`;
- `AU_P_C_L` and `AU_P_M_L` are net of the anchor `AU_P_STAR_L` (its growth is `PIBAR − π_ss − DEV`, i.e. PIBAR's lag behind target).

Production's `pQ_level_nm` (:2211) and `p_C_level` (:2299) both trend at `pi_ss_au`: one convention `[stated]`. `[inferred]`, tested
at T0b: the consumption price ends off the VA deflator by the accumulated `AU_P_STAR_L`. That would explain P4 (LR4), and plausibly P3
(no-shock: PIBAR starts above target at launch).
- The same raw-vs-net mix appears in six star targets (IH, IB, X, M_NE, M_E, EN, FOOD) and in `AU_RP_K = AU_P_IB_L − AU_P_QNM_L`
  `[stated: joint lines 2439–2691]`.

## Tier 0b/0c — the diagnosis MEASURED (R0, dbase of record unpatched, scratch switches; `evidence/ig7a_t0b.txt`, `evidence/ig7a_t0c.txt`, `ig7a_t0b_diag.m`)
The IG7a flow is read off simulated series as `log COE − (AU_P_C_L + AU_P_STAR_L)/100 − AU_NSTAR_L − AU_PROD_LAB`. In case A it reproduces
T0's WT_H (LR4 +5.07 vs +5.11; no-shock −2.87 vs −2.87). The three cases:
- **A** = the record.
- **B** = only `AU_PI_C`'s bracket reads `AU_P_QNM_L − AU_P_STAR_L`, with `au_pc_lvl0` moved so the launch-quarter gap is unchanged.
- **C** = `AU_P_QNM_L` itself on the net-of-anchor convention: its projection law subtracts the `AU_P_STAR_L` increment, so all eight
  readers compare like with like. This is production's convention: `pQ_level_nm` trends at `pi_ss_au` (:2211).

| at Q200 | A (record) | B (PI_C bracket only) | C (AU_P_QNM_L convention) |
|---|---|---|---|
| LR4: ΔP_STAR_L | −5.08 | −4.12 | −3.64 |
| LR4: Δ(P_C − P_QNM) % | **−5.07** | −0.89 (= ω·ΔP_STAR_L, the import-star leg) | **−0.002** |
| LR4: Δ(CPI − P_QNM) % | −4.94 | −1.76 | −0.14 |
| LR4: ΔIG7a flow % (P4 bar 0.05) | +5.07 | +0.89 | **−0.002** |
| LR4: ΔGDP / Δcons % | −0.014 / −0.026 | +0.054 / +0.051 | +0.013 / +0.025 |
| LR4: ΔRER (S_GAP+S_BAR) | −0.005 | −0.005 | +0.026 |
| no-shock: IG7a flow change since launch % (P3 bar 0.5) | −2.87 | −1.65 | **−1.39** |
| no-shock: (P_C − P_QNM) change since launch % | +2.43 | +1.21 | +0.95 |
| no-shock inflation Q4/Q5/Q6/Q8 (2.5 ± 0.5) | 2.53/2.43/2.39/2.43 | 2.51/2.40/2.35/2.38 | 2.44/2.34/2.30/2.33 |
| monetary: consumption extremum | −0.630 @Q13 | −0.630 @Q13 | −0.630 @Q13 |

**What this establishes `[measured]`:**
- **(i) The LR4 price-level non-neutrality comes from one variable's convention.** `AU_P_QNM_L` is a raw cumulation while every other `*_L`
  level is net of the anchor. In case A, ΔP_STAR_L equals Δ(P_C − P_QNM) to 0.01. Case C removes it: the consumption deflator becomes
  exactly neutral, and the CPI's LR4 gap falls from −4.94 to −0.14 without touching the CPI law. That is the goal CPI1 (reverted,
  §1.-558) could not reach.
- **(ii) The no-shock P3 failure is only partly that seam.** After case C, −1.39 % remains. Of it, +0.95 % is the consumption price rising
  against the VA deflator: the `AU_PI_C` level-EC's own launch distance, the RW1c class. The other −0.44 % is the wage/employment
  components.
- **(iii) Unmeasured:** MCE and HY, and the build's history. In a build, `AU_P_QNM_L`'s HISTORY must carry the same convention, which
  moves every star target's history and fitted constant, `AU_RP_K`, and the price-block residuals.

**Verdict:** IG7a stays killed as specified; nothing is built. It needs two prior rows, both principal decisions because they change the
price block:
- **PC0:** `AU_P_QNM_L` on the net-of-anchor convention (history and projection).
- **PC1:** the consumption-price level anchor rebased at launch (RW1c's doctrine).

Then IG7a is re-measured on the same bars P1–P5.
