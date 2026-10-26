<!-- model-sha1: 0b94a2132b132c7b086a3a21e0db281b89e0f399 | repo-head: 3ea9cfb | flags:  | written: 2026-10-27 -->
# SCOPE: SP.D row N7, putting the remaining model-law histories on data (R349, register §1.-1038)

Audit row N7 (`AUDIT_SP_HISTORY_REAUDIT_2026-10-27.md`) lists AU_CG_K, AU_I_G_GAP, AU_TO_GAP, AU_S_H_GAP and the resource-revenue rule
(AU_REV_RES_GAP and its twins) as "LAW, data concepts exist". The rule that applies is R272: a history is the actual data, never a proxy, and
when the model fails on data we re-specify or calibrate rather than go back to the proxy.

This is a read-only scope. Nothing under `auspac/`, `archive/`, `data/` or the register was edited, and MATLAB was not run.
- Tier 0 tool: `tools/sp_d_n7_tier0.py` (Python only). It reads `auspac/data/dbase_updated.mat` and raw files already in `data/abs_rba/`,
  and takes its parameters from `auspac/aux/auspac_model_object.json` (FRESH, 0b94a213).
- Output: `evidence/sp_d_t0/sp_d_n7_tier0.txt` (token `SP.D N7 TIER 0: DONE`) and `evidence/sp_d_t0/sp_d_n7_series.csv`.
- Every law the tool rebuilds reproduces the dbase history exactly (max |diff| 0), so the Tier 0 runs on the same objects the block builds.

## Verdict in one paragraph
**Only one of the five items is a behavioural-law history that has a clean counterpart in the data: AU_TO_GAP.** ABS 6432.0 Table 2 transfer
counts are already in `data/abs_rba/`, and AU_TO_GAP is the row worth building. The rest close by disclosure:
- **AU_S_H_GAP** is a residual-free identity. Its four inputs are already data, so its history is the data seen through the model's
  definition. [stated]
- **AU_CG_K** is an *expectation*: a smoother of the realised capital gain, and that realised gain is data. R300 already keeps the
  capital-gains leg in the user-cost law's residual. [stated]
- **AU_REV_RES_GAP** maps ABS mining GOS and mining output value onto revenue. It is a definition with no quarterly ABS counterpart in the
  repo, and the total balance it feeds, AU_B_G, has been data since SP.M1b. [stated]
- **The twins** (AU_B_G_RES, AU_TAU_G_RES, AU_W_G_RES) are a counterfactual decomposition with no data concept, the same class as the
  constructs closed under M9/R308. AU_GOV_DEBT_RES is read by nothing (§1.-471). [stated]
- **AU_I_G_GAP** is a moving average of the market 10-year yield over the debt stock. Its launch level agrees with the ABS 5512 GFS gross
  effective rate to within 0.05 %/q. A full data history would need a download (see below), and the fiscal effect of the gap that remains is
  about 4e-4 of quarterly GDP. Close by disclosure, with the launch check recorded.
- **One finding outside the data question goes to the principal.** At launch, AU_TAU_G_RES puts **−0.030** into the transfers law in the
  first forecast quarter. The total leg is −0.041; res_AU_TR_H sits at +0.05 to +0.06 over the last four quarters.

## Per item

### 1. AU_CG_K: the expected real capital gain on capital goods
- **(a) Concept and liveness.** `consumption_joint.mod:2495`: `AU_CG_K = au_rho_cg*AU_CG_K(-1) + (1-au_rho_cg)*(AU_RP_K - AU_RP_K(-1))`.
  It has no residual and ρ = 0.975, the class value from R151/R152 (§1.-704/-705).
  - It enters AU_RKB_GAP (`:2420`) with coefficient −au_rkb_cgk = −0.108.
  - AU_RKB_GAP is read by the business-investment PAC expectation (`:2375`, `:2378`), AU_Q_GAP (`:2393` → the AU_IB_NM target),
    AU_IB_NM_HAT (`:2396`) and the price PAC (`:2588`). **Live.** [stated]
- **(b) Current history and rulings.** `auspac/blocks/financial.m:57-79` builds it with its own law on AU_RP_K, seeded at 0 at the launch
  of the price family (1993Q2). AU_RP_K is an identity of three data price levels (`:46-56`; joint `:2492`).
  - **R300 (§1.-945)**: "the relative-price, capital-gains and tax legs stay in the law's residual". That ruling settles how AU_CG_K enters
    the AU_RKB_GAP history. It does not rule on AU_CG_K's own history. [stated]
- **(c) Data concept.** There is no observed series for an *expected* capital gain. The realised gain ΔAU_RP_K is already data (IB, VA and
  P* deflators). The ABS 5232 revaluation accounts in the repo cover households and the nation, not non-financial corporations, and they
  measure a different object anyway (nominal holding gains on the stock). [stated: files read]
- **(d) Tier 0.**
  - Law reproduced exactly. History: mean −0.313, sd 0.163, launch −0.220 %/q.
  - Realised ΔRP_K: mean −0.380, sd 1.116 %/q. The corr of AU_CG_K with the 8-quarter mean of ΔRP_K is 0.415.
  - Seed weight at launch 0.035, so the zero seed does not matter.
  - **The launch value is the data's secular fall in the relative price of capital goods**, about −0.38 %/q. The model's steady state treats
    it as zero. It adds +0.024 %/q to the user cost at launch (sd of AU_RKB_GAP 0.375), with a half-life of 27 q.
- **(e) Row.** None. The history already *is* the model's expectation of the data.
- **(f) Close by disclosure.** Record the launch trend (+0.024 %/q on the user cost, decaying) as a known launch-path feature. If the
  principal wants it removed, that is a re-specification (a trend term for the relative price of capital goods), not a data row.

### 2. AU_I_G_GAP: effective interest rate on government liabilities (gap to i_ss + tp_ss)
- **(a) Concept and liveness.** `:2864`: `AU_I_G_GAP = (1-ρ)*AU_I10Y_GAP + ρ*AU_I_G_GAP(-1)`, with ρ = au_rho_i_asset = 0.983 (a mean lag of
  59 q). It is identical to AU_I_F_GAP, AU_I_H_GAP and AU_I_N_GAP. [stated]
  - It is the interest leg of AU_B_G (`:2885`), applied to (AU_W_G_GAP(-1)+au_w_G_ss), the **net** financial position.
  - AU_B_G is read by the tax rule AU_TAU_G_GAP (`:2879`), and that gap is read by AU_TR_H_REAL_GAP (`:2972`), which feeds consumption
    (`:2204`). AU_B_G is also read by AU_W_G_GAP (`:2897`) and the credit premium AU_CP_GAP (`:2930`, which has no reader). The gap also
    enters AU_B_G_RES (`:2906`) and AU_YF_G (`:2936`, reporting). **Live, two steps from consumption.**
  - Since SP.M1b, AU_B_G, AU_W_G_GAP and AU_TAU_G_GAP are data. On history this gap therefore reaches only res_AU_B_G; in a simulation it
    reaches the model through its **launch state**. [stated]
- **(b) Current history and rulings.** `auspac/blocks/fiscal.m:316,346`: seed 0 at 1993Q1, then the law on the data AU_I10Y_GAP
  (`build_dbase.m:966`, RBA F2 10y/4 less AU_IBAR + tp_ss). The register has no entry for AU_I_G_GAP (0 grep hits). R301 covers the
  spreads and leverage chain, not this. [stated]
- **(c) Data concept.** The data object is interest payable on government debt divided by the debt stock.
  - The stock is in the repo: ABS 5232 Table 28 general-government liabilities, back to 1988 (`data/abs_rba/abs_5232_gengov_fin_assets_liabilities.xlsx`).
  - **Quarterly interest payable is not**: `abs_5512_gfs_quarterly.xlsx` covers only Sep-2025 to Mar-2026. [stated]
  - The model applies the rate to the *net* position. The GFS net rate, (interest expense incl. super − interest income) / −net financial
    worth, is a different object, because governments hold equity that pays no interest.
- **(d) Tier 0.**
  - Law reproduced exactly. History: mean −0.080, sd 0.190, launch −0.399 %/q. The seed's weight at launch is 0.10.
  - **Launch check on ABS 5512.** Gross rate = other interest expenses / (debt securities + loans + advances + deposits), Cwlth T13 plus
    States T14:

    | | 2025Q3 | 2025Q4 | 2026Q1 |
    |---|---|---|---|
    | gross rate, %/q | 0.938 | 1.026 | 1.003 |
    | gap to 1.349 (i_ss + tp_ss) | −0.41 | −0.32 | −0.35 |
    | model AU_I_G_GAP | −0.41 | −0.41 | −0.40 |

    The **gross** rate agrees within 0.05 %/q on average. The **net** rate gap is +0.03 / +0.18 / +0.23, which shows the net concept does
    not map onto the data.
  - **Seed sensitivity.** Seeding from the RBA F2 historical 10-year yield (1969Q3–1992Q4, gap to the 1993Q1 anchor) moves the launch to
    −0.295 and the 2025–26 values to −0.30. The data (−0.36) lie between that and the current −0.41, so the seed change brings no gain.
  - **Size.** 1 pp/q on the rate moves AU_B_G by 0.0089 of quarterly GDP. A 0.05 discrepancy is 4e-4.
- **(e) Row (optional, after a download).** Build the history from interest payable ÷ lagged gross debt, overlaid like SP.M1b, with the law's
  residual added (`:2864` has none). C0: the launch-quarter gross rate reproduces the 5512 figure above. Bars: res_AU_B_G sd does not rise;
  the launch path, scored as SP.H2aR5 scored it, is unchanged within 0.05 % on consumption and GDP.
- **(f) Close by disclosure (recommended).** The law is the textbook moving average of the yield and matches the measured launch level. A data
  history needs the download listed below.

### 3. AU_TO_GAP: the housing turnover gap. **The row to build.**
- **(a) Concept and liveness.** `:2963`: `AU_TO_GAP = 0.75*TO(-1) + 0.5*ΔlnPH(-1) − a_to_stamp*τ_stamp(-1) − 0.5*i_gap(-1)/100 + res_AU_TO`.
  a_to_stamp = 1.50 is a **closed item and must not be re-estimated**. [stated]
  - It is read by AU_D2Y_GAP (`:2966`, coefficient 0.1).
  - AU_D2Y_GAP is read by AU_DSR_GAP (`:2987`) and AU_WEALTH_GAP (`:2993`). Those feed consumption through `:2204` (c_dsr −0.001) and the
    target `:2216` (c_w 0.119). **Live but weak.** [stated: parameters]
- **(b) Current history.** `fiscal.m:651` sets the law on data drivers with residual 0 (res_AU_TO ≡ 0, `:732-735`), seeded at 0 in 1995Q1.
  - The register has one hit, not a ruling. Production's comment is "housing turnover gap" (`archive/au_pac.mod:3354`).
  - AU_D2Y_GAP itself is data since SP.M1a (R293), so on history TO reaches only res_AU_D2Y (`fiscal.m:695`). It reaches the model only
    through its launch state. [stated]
- **(c) Data.** ABS 6432.0 Total Value of Dwellings, **Table 2**, "Number of Established House Transfers" (15 series, A83728543L …
  A83728599X) and "Number of Attached Dwelling Transfers" (15 series, A83728544R … A83728600W). The file is
  `data/abs_rba/abs_6432_643202_transfers.xlsx`.
  - ORIGINAL (not seasonally adjusted), quarterly. All regions from 2003Q3, the capital-city houses from 2002Q1, through 2026Q2.
  - Dwelling stock: Table 1, A83728645A, from 2011Q3. [stated]
  - **The last quarter is incomplete**: 2026Q2 is −24.9 % on a year earlier, against +3 % to +14 % for the three quarters before. Late
    registrations are the likely cause. [inferred]
- **(d) Tier 0.** The data gap is log total transfers, seasonally adjusted with one additive X-11 pass on logs (the `build_govt_accounts_q.py`
  algorithm), minus an HP(1600) trend of its own span (the R293 convention).

  | | data | law |
  |---|---|---|
  | sd | 0.107 (4.6× the law) | 0.023 |
  | corr with the law, all dwellings 2003Q3+ | 0.44 | |
  | corr with the law, capital-city houses | 0.34 | |
  | corr with the law, turnover rate (transfers/dwellings), 2011Q3+ | 0.55 | |

  - **Launch.** The law gives +0.004. The data give −0.224 *with* the incomplete 2026Q2 and **−0.046 with the data ending at 2026Q1**.
    The HP end-point also moves 2026Q1 from +0.003 to −0.046 depending on that last point.
  - With TO on data, res_AU_TO has sd 0.071 (mean −0.004); the law's predicted part has sd 0.087. res_AU_D2Y's sd goes from 0.0068 to
    0.0105, because the coefficients are unchanged.
  - Launch D2Y leg in the first forecast quarter: +0.0004 now, −0.0046 on the row variant (data ending 2026Q1, carried flat).
- **(e) The row, SP.D-N7a.**
  1. New builder `data/build_housing_turnover_q.py` → `data/housing_turnover_q.csv`. It reads the 30 Table 2 count series raw, applies the
     additive X-11 pass on logs and the HP(1600) gap, and asserts no gap in the quarters.
     **Fixed before the run:** the file's last quarter is dropped when its year-on-year change is below −15 %, and the series is carried
     flat to the launch (the N11 flat-tail convention, disclosed).
  2. In `auspac/blocks/fiscal.m`, an SP.M1a-style overlay after the f7 loop and **before** the M1a residual loop, because `m1a_rd` reads
     tog(t−1).
     - tog = data from 2003Q3, and the law before that (there are no ABS counts; disclosed).
     - res_AU_TO = data − law on data lags.
     - Coefficients unchanged.
     - No `.mod` change: res_AU_TO is already varexo, so mod_sha1 stays the same and the IRFs are identical by construction. Per R97 and
       the memory "identical model = no battery", the class-table legs do not move.
  - **C0 (block frame).** The pilot's printed res_AU_TO mean/sd, its launch TO and its res_AU_D2Y sd reproduce this Tier 0's ROW VARIANT
    (last quarter dropped, flat from 2026Q1) within 1e-4: res_AU_TO 2003Q4..2026Q2 mean −0.0030, sd 0.0675; TO launch −0.0457;
    res_AU_D2Y on the same window mean +0.0003, sd 0.0104; D2Y leg in Q1 −0.0046. Check H passes.
  - **Bars, fixed before the run.**
    - Check H, Check RC and every wall pass.
    - The class table (C-Q1) is unchanged.
    - **Launch path (the SP.H2aR5 lesson):** over Q1–Q12 of the R0 baseline from the launch, the max |Δ| against the record is below 0.05 %
      for consumption, dwelling investment and GDP, below 0.005 for D2Y, and there is no sign flip in YUP.
    - These are bars, not a prediction. Per the memory "predict nothing from one equation", there is no forecast of the outcome.
  - It is screened together with the batch (R349 Addendum).

### 4. AU_S_H_GAP: the household saving gap
- **(a) Concept and liveness.** `:2978`, a residual-free identity: w_l·WT + w_t·TR + w_p·PROP − c_share·(log C − C_O).
  - It is read only by AU_FWSTOCK_GAP (`:2990`, s_fw 0.0625). FWSTOCK goes to WEALTH (`:2993`) and then to the consumption target
    (`:2216`). **Live but weak.**
  - FWSTOCK is data since SP.M1a, so on history S_H reaches only res_AU_FW; in a simulation, only its launch state. [stated]
- **(b) Current history.** `fiscal.m:662` builds it from its inputs.
  - Labour income: AU_WB_L, the COE/HFCE flow, `consumption.m:234`.
  - Transfers: data, SP.M1c.
  - Property income: data, IG7c2.
  - Consumption: data.
  - The identity holds exactly from 1995Q3. The seed quarter 1995Q2 is 0 by construction; on data it would be +0.055. This is Check H's
    pinned HEAD class (`supply.m:1095`).
  - The register's 3 hits are no ruling on its history. [stated]
- **(c) Data.** ABS 5206 household net saving A2302837X over GDI A2302939L (SA), `abs_5206_household_income.xlsx`. [stated]
- **(d) Tier 0.** The saving ratio minus its launch value: corr in levels 0.78, corr in quarterly changes 0.71. Its HP gap: corr 0.33 / 0.71.
  At launch, S_H is −0.017, which puts −0.001 into FWSTOCK in the first forecast quarter.
- **(e/f) Close by disclosure.** The history is the model's definition evaluated on data, and it tracks the measured saving ratio's changes
  (corr 0.71). Replacing it with the measured ratio would break an identity. That would be a re-specification (a residual on `:2978`) with
  no evidence it is needed.

### 5. AU_REV_RES_GAP and the twins AU_B_G_RES, AU_TAU_G_RES, AU_W_G_RES, AU_GOV_DEBT_RES
- **(a) Concept and liveness.**
  - `:2921`: `REV = 100*χ_cit*(GOS_M/YEN − s_g0) + 100*χ_roy*(VN_M(-1)/YEN(-1) − s_v0)`. This is resource revenue above its value at normal
    commodity prices, in % of GDP (NL5-D3, §1.-632). It has no residual.
  - It enters AU_B_G (`:2885`) and AU_B_G_RES (`:2906`).
  - The twins `:2906/:2909/:2912` are the resource-only part of the fiscal rule. AU_TAU_G_RES is read by AU_TR_H_REAL_GAP (`:2972`),
    which feeds consumption, and by AU_TR_H_FISC (`:2915`, reporting: its readers AU_YH_INC_AGG/AU_YH_DIS_REP have no live reader).
  - AU_GOV_DEBT_RES (`:2924`) is read by nothing (§1.-471). **REV and TAU_G_RES are live.** [stated]
- **(b) Current history.** `fiscal.m:351-354` (rev, gdr) and `:390-396` (the twin closed form) run on data GOS_M, VN_M and YEN, and the
  history is reproduced exactly.
  - REV: mean +0.32, sd 0.60, launch +0.74 pp of GDP.
  - TAU_G_RES launch +0.0098. W_G_RES launch +0.023. GOV_DEBT_RES −43.2 (an unbounded accumulator, reporting only).
  - Rulings: §1.-632 (R107, NL5-D3 landed: χ' = production χ / s_vn0, unit price pass-through disclosed) and §1.-471. R301 does not cover
    these. [stated]
- **(c) Data.**
  - **None quarterly in the repo.** ABS 5506 (`abs_5506_taxation.xlsx`) is annual from 2015-16. Company income tax there has no industry
    split, and royalties are not taxation, so 5506 has none.
  - The 5512 quarterly file holds three quarters.
  - Actual resource revenue is already inside AU_B_G (data, SP.M1b): res_AU_B_G has mean −0.059, sd 0.017.
  - The twins are counterfactual ("the tax response to resource revenue alone"). They have no data concept. [stated / inferred]
- **(d) Tier 0, and a finding for the principal.** In the transfers law, the leg (1−ρ_tr)·α·(TAU_G_GAP − TAU_G_RES)/τ_G_ss is **−0.041 at
  launch, of which −0.030 is the twin**. It enters AU_TR_H_REAL_GAP in the first forecast quarter (launch value 0, data).
  res_AU_TR_H over the last four quarters is +0.043 / +0.069 / +0.049 / +0.061, i.e. the data run above the law by about this leg. The
  twin's launch state is a law value set beside a data tax gap. [stated: computed]
- **(e) Row.**
  - None as a data row.
  - An optional calibration row could re-measure χ_cit/χ_roy on annual data: state royalties and mining company tax (downloads below).
    That would be a calibration, not a history.
- **(f) Close by disclosure.** REV is a definitional mapping on data, and the twins are a construct. The launch twin leg (−0.030 on transfers
  in the first quarter) is put to the principal as a launch-state question, for example whether to re-centre the twins at launch. It is
  outside R272.

## Priority
| order | item | action |
|---|---|---|
| 1 | AU_TO_GAP | **build SP.D-N7a** (live; data in the repo; clean concept; history-only, mod unchanged) |
| 2 | AU_I_G_GAP | close by disclosure; launch matches 5512 within 0.05 %/q. Optional data row after a download |
| 3 | REV twins: the launch transfers leg | ruling question for the principal (not a data row) |
| 4 | AU_S_H_GAP | close: an identity on data inputs (corr 0.71 in changes with the 5206 saving ratio) |
| 5 | AU_CG_K | close: an expectation construct on data (R300); disclose the launch trend +0.024 %/q on the user cost |
| 6 | AU_REV_RES_GAP, AU_GOV_DEBT_RES | close: a definition on data / reporting-only (§1.-471) |

## Downloads needed (only for the optional rows; nothing is needed for SP.D-N7a)
The series IDs below are not in the repo, so none are quoted.
- **ABS 5206.0 Table 22**, General Government Income Account, current prices. It has general-government property income payable and
  receivable (interest) quarterly, the numerator for an AU_I_G_GAP data history. Whether it also splits out rent on natural resources is
  [unverified].
- **ABS 5512.0 GFS historical time series** (quarterly operating statements back to the 1990s/2000s), or the annual GFS detail. These are
  the alternative source for interest expense and for state **royalties** (other revenue). Today's `abs_5512_gfs_quarterly.xlsx` holds only
  three quarters.
- **Mining company tax**: the ATO Taxation Statistics company table by industry (annual). This is not ABS; whether it is allowed is the
  principal's call. Needed only if χ_cit is to be re-measured.
