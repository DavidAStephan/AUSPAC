<!-- model-sha1: c755990683c60ce9f61570d7bad3700de7cd744e | repo-head: 781d29a2 | flags:  | written: 2026-11-03 -->
# Row NW: household net worth from ABS data, ECB-BASE form (clone only, nothing landed)

The principal, 2026-11-03: "do the net worth built from ABS data like ECB-Base". Register §1.-1123. Every number below comes from a run in this folder's `evidence/` [stated] unless it is tagged otherwise.

## What ECB-BASE does (WP 2315, read from the paper text)
- Target, eq 5: `c* = η0 + η_T·eyh_T + η_P·eyh_P + η_D·hw_D + η_L·eyh_L`, with the η summing to 1. η_D (financial and housing wealth) is 0.078, s.e. 0.067.
- Wealth, eqs 59–61: HHW = GHW + NFW. Gross housing wealth accumulates dwelling investment and revalues with house prices (land and other non-modelled parts ignored). Net financial wealth is financial assets less liabilities, built up from saving and revaluations.

## What row NW builds
- **History.** ABS 5232 Table 35 (residential land and dwellings, financial assets, liabilities) and ABS 5206 gross disposable income: `nw = log((GHW + FA − L)/(4·GDI))`, less an HP(1600) trend (R293, the SP.M1a convention). This replaces RBA E2's `wealth_gap`. Builder: `tools/build_household_nw_q.py`.
- **Law.** `AU_WEALTH_GAP = s_g·(AU_PH_GAP(−1) − AU_YH_DIS_REP(−1)) + s_f·AU_FWSTOCK_GAP(−1) − s_l·AU_D2Y_GAP(−1) + res`, with ABS shares of household wealth (last four quarters) s_g 0.6887, s_f 0.5129, s_l 0.2016, summing to 1. There is no smoother and no flow leg. Housing enters as a ratio to income, because the financial and debt gaps already are ratios. The ratio form is ECB-BASE's homogeneity: c* = y + η(nw − y).
- **Weight.** au_c_w 0.100, the Tier 0 estimate in the model's own form. Not identified (t 0.74), so it is calibrated at the estimate.
- **Code.** `tools/apply_NW.py` changes four files in the clone: fiscal.mod (the law and one new parameter, au_kappa_nwy, default 0), fiscal.m (weights, ABS history, both copies of the law in the history code), consumption.m (the weight; beta_cp keeps the G7 sum), and the data builder.

## Tier 0 (`evidence/nw_data.txt`, `evidence/nw_est.txt`)
| check | result |
|---|---|
| Share identity on ABS data, fixed shares | residual sd 0.0016 against gap sd 0.037, correlation 0.9995 |
| ABS net-worth gap vs RBA E2 wealth gap | correlation 0.95 |
| Weight, host frame, no deterministic terms | 0.100, t 0.74 |
| Weight with a 2008Q4 step / step and trend | 0.196, t 1.55 / 0.203, t 1.51 |
| Same frame on the record's E2 gap | 0.228, t 1.68 (no det); 0.345, t 2.61 (step and trend) |
| Neither 0.078 nor 0.119 rejected | t −0.14 to +0.93 |
| Law on the model's component histories vs ABS gap | correlation 0.50; the housing leg (house-price gap less income) correlates 0.54 with ABS housing wealth over income |

## Results (clone chain `evidence/clone/`, `evidence/nw_arms.txt`)
| | record | row CW | row NW |
|---|---|---|---|
| 100 bp consumption, R0 / MCE / HY (band −0.30..−0.12) | −0.302 / −0.392 / −0.322 | −0.283 / −0.349 / −0.295 | −0.294 / −0.366 / −0.308 |
| R0 trough, half-recovery | Q25, Q63 | Q16, Q45 | Q19, Q50 |
| R0 consumption at Q40 | −0.254 | −0.167 | −0.196 |
| R0 GDP half-recovery | Q31 | Q24 | Q25 |
| eps_tot_perm consumption, R0 / MCE / HY (D2' edge 0.72) | +0.136 / +0.729 / +0.122 | +0.085 / +0.692 / +0.078 | +0.077 / +0.641 / +0.068 |
| Fiscal consumption half-recovery | Q23 | Q20 | Q24 |
| D2 inside, R0 / MCE / HY (pins 19 / 21 / 19) | | 20 / 21 / 20 | 20 / 20 / 19 |
| W3e rho1 / rho2 (bar 0.99288) | 0.99876 / 0.99313 | 0.99706 / 0.99084 | 0.99811 / 0.99192 |
| W3e envelopes Q100 / Q150 / Q200 | 6.21 / 5.84 / 4.14e-06 | 8.27 / 7.13 / 4.50e-06 | 6.71 / 6.10 / 4.07e-06 |

The screen: pilot PASS, Check RC PASS, R0 LR mini 188 PASS 0 FAIL, Check MF PASS, S6 STOP on W3e only (report stamped 14:04). The scoreboard reads NO KILL: D1, D2', D3 and D5 PASS. D5 passes only because W3e is pinned open (R404). Cost push and productivity barely move.

**Where the tail now comes from.** At Q40 after 100 bp the wealth gap is −0.46. Weighted by their shares, the legs are financial stock −0.34, house prices −0.17, income +0.06 and debt +0.001. The financial stock still falls −0.66 at Q40, down from −1.07 at Q17. Its law is the reference's calibration (decumulation 0.05, rate valuation −0.675, §1.-1009: not estimated), so the remaining wealth tail sits in that law, not in the weights.

**The housing stock leg left out.** ECB-BASE's GHW accumulates investment. Read off the dumps as a_w·s_g·Δlog AU_KH, it adds at most −0.007 to the consumption target after 100 bp, +0.001 after fiscal and 0.000 after cost push. That is negligible against peaks of ±0.3. On the permanent productivity arm the raw stock reading grows to +0.057 by Q160, but the right object there is the stock relative to income, which this reading does not net out. Left out and disclosed. With the leg included, the stock would decay at δ_h and add a slow mode.

## No-shock path (`evidence/nw_noshock.txt`) — a defect of this build, owed before any landing
- **Income drift.** On the no-shock path AU_YH_DIS_REP rises from −3.3 % at launch to +1.6 % and does not return. Row CT's reference X_AU_YHREF tracks exactly that. The wealth law reads the raw series, so its income term sits about −1.1 points low for good (−0.0111 at Q80, −0.0109 at Q150). **Fix:** read the income net of its reference, AU_YH_RATIO(−1), in the joint patch `apply_income_ratio_gap.m`, and adjust res_AU_WEALTH on history by κ·(DIS_REP(−1) − RATIO(−1)). The IRFs are deviations from this path and do not change. Not built.
- **Launch jump.** The last history residual (+0.016) goes to zero at launch, and the composite there is −0.043 (house-price leg −0.059). So the wealth gap jumps from −0.004 to −0.043 in one quarter. The record's smoother spread this out. No-shock consumption against the record: +0.04 % Q4, +0.21 % Q8, +0.10 % Q20, −0.13 % Q40. Imports: +0.39 % Q8, +0.24 % Q80. Row CW moved consumption by −0.19 / +0.30 / +0.10 at the same quarters.

## Limits
- The weight is not identified (t 0.74). 0.100 is the point estimate in the model's own form. 0.078 (ECB-BASE) and 0.119 (record) fit the data as well.
- The financial-wealth and debt histories stay on RBA E2 (ABS-derived, row SP.M1a). Only the net-worth series moved to ABS directly. The shares come from ABS.
- House prices are deflated by the VA price and income by the consumer price. The housing ratio ignores that relative price. [inferred: small outside terms-of-trade shocks]
- D0 NOT MEASURED beyond the R0 mini. The other PF reports in the scoreboard are the live record's, copied into the clone and not re-run, so D1, D4 and part of D5 are not fresh.
- W3e still fails. The plant (9.23e-03) does not fire, so the token is VOID, as on the record.

## Reading
Row NW is ECB-BASE's object on ABS data: housing plus financial assets less debt, at measured shares, as a ratio to income, with an estimated (if weak) weight. Its properties land between the record and row CW. It keeps financial wealth, which row CW dropped, and the remaining tail is that leg's calibrated law. It is the row to land in place of row CW, once the income-reference fix above is built (a landing battery covers it, because the IRFs do not change). The next lever on the tail is estimating the financial-stock law on its ABS history (candidate SP.DY2b, §1.-1009).

## Addendum, 2026-11-03 (§1.-1124): the five changes after reading ECB-MC's code (the principal: "do 1 through 5 ... very lean")
**Item 1, financial wealth revalued on yield CHANGES (ECB-MC's `FWN = FWN(−1)·Σ s_j·Y_j(−1)/Y_j + B9N`): NOT BUILT, fails its pre-set bar** (`tools/fw_chg_est.m`, `evidence/fw_chg_est.txt`; SP.DY2b's frame, C0 6.9e-18). On 1995Q3–2026Q2 (N 124) the change in the cost-of-equity gap gives −0.11 (t −0.05) at the law's lag and +1.08 (t 0.49) in the same quarter; the 10-year change +0.03 (t 0.02). The level forms are no better identified: short rate −0.47 (t −1.22), cost of equity −0.51 (t −1.38). Australian data identify neither form; the record's −0.675 level leg is a calibration and the change form could enter only as one. That is a form change after the result, left to the principal.

**Item 2, R233 re-opened (ruling R405, the principal's "do 1 through 5" on the question put in the reply): the wealth leg is household wealth relative to income, ECB-MC's homogeneous form.** ECB-MC's code: `log OCOR = log TWR + c + Σβ_k(log y_k − log TWR) + γ_T·t`, so η_D = 1 − Σβ (DE 0.080 = 1 − 0.537 − 0.286 − 0.098, no s.e.). R233's own test, carried: the PAC host preferred the relative form by 4.0 BIC (§1.-839), DOLS the level form with weakly cointegrated residuals; the wealth history has been net worth over income since SP.M1a.

**Item 4, an affordability term in the house-price equilibrium (ECB-MC: `log OS_RPPD = c + β(log real income − log housing stock) + β_u log user cost`): NOT BUILT, fails its pre-set bar** (`tools/ph_afford_est.m`, `evidence/ph_afford_est.txt`; C0 sd(AU_DLN_PH) 0.02026 = the block report). X = income relative to potential less the housing stock relative to potential, linearly de-trended. Ported coefficients held: β +0.39 (t 1.51), the right sign, below the bar; whole law free: −0.02 (t −0.49), the wrong sign. ⚠ Side finding, disclosed, not acted on: the free law puts the house-price error correction at 0.047 (t −2.6) against the ported 0.184 — four times slower on Australian data.

**Item 5, housing wealth over NOMINAL income: BUILT** (`tools/apply_NW_ref.py`, in row CT's joint patch `apply_income_ratio_gap.m`). AU_PH_GAP is real against the VA price and income real against the consumer price, so the housing leg nets the consumer-to-VA relative price, rp(−2) − X_AU_PCREF(−1), the expression and reference the target's real-wealth leg uses; zero on history (max 0.00e+00).

**Item 3, the income-reference fix: BUILT** in the same patch: the housing leg reads AU_YH_DIS_REP(−1) − X_AU_YHREF(−1). Both terms sit behind au_cty_on, the gate auspac_baseline switches off to fill the references, so the all-off path stays the all-on no-shock path; res_AU_WEALTH is re-computed from the joint law on history (idempotent: build_joint_pf.m runs the patch on the same dbase; sd 0.05676 on both builds).

**Second clone screen (`evidence/clone2/`, joint 0cc9c7a598a0):** pilot, Check RC, Check MF PASS; R0 LR mini 188/0; S6 STOP on W3e only, rho1 0.99791 rho2 0.99183 (envelopes 6.85 / 6.17 / 4.09e-06), plant 8.71e-03 does not fire. R0 IRFs as the first NW screen (`evidence/nw2_arms.txt`): 100 bp consumption −0.292 @Q19, half Q51; cost push consumption Q8 −0.039 (−0.049 before item 5). No-shock path (`evidence/nw2_noshock.txt`), row minus record: consumption −0.08 % Q4, +0.06 % Q8, −0.19 % Q40, −0.05 % Q150 (before the fix +0.21 % Q8); the wealth gap's long-run offset −1.0 point (before −2.0), the new leg weights on house-price and financial legs that do not return to zero on the record's no-shock path.

## Addendum 2, 2026-11-03 (§1.-1125): row FWV, financial wealth revalued on yield CHANGES, calibrated (clone only, not landed)
The principal: "try the financial wealth calibration". `tools/apply_FWV.py`, `tools/fwv_chain.sh`, `evidence/fwv/`, clone joint 668810a0e826 on the NWL1 record.
- **Form (ECB-MC, DE_HH_FWN code line 3815):** `FW += au_fw_ve·Δ(AU_I_COE_GAP) + au_fw_vb·Δ(AU_I10Y_GAP)`, the short-rate level leg −0.675 set to 0. **Calibrated, every input sourced:** ABS 5232 T35 shares 0.1950, super 0.5165; APRA super allocation (March 2025, via ASFA) listed equities 0.54, fixed income 0.18 → market-valued equity 0.474, bonds 0.094; ECB-MC's Δlog P = −ΔY/Y with the 10-year level at au_i_ss 1.0491 %/q and the cost of equity at au_i_ss + the RBA's long-run equity premium ~4 % p.a. (1.0 %/q) → au_fw_ve −0.23128, au_fw_vb −0.08938.
- **Screen:** pilot, Check RC, Check MF PASS; R0 LR mini 188/0; S6 STOP on W3e only. **W3e roots WORSE:** rho1 0.99978, rho2 0.99394 (record 0.99791 / 0.99183; both now above 0.99288) while the envelopes are SMALLER in every window (5.30 / 5.24 / 3.87e-06 against 6.85 / 6.17 / 4.09e-06): what remains past Q100 is a smaller, flatter component. Plant 9.64e-03 does not fire.
- **Scoreboard:** NO KILL; D1, D2', D3, D5 PASS; D4 disclosed; D2 20/21/19 (pins 20/21/19 at NWL1); D0 not measured beyond the R0 mini.
- **R0, 100 bp (NWL1 record → FWV):** consumption −0.292 @Q19 → −0.292 @Q13; half-recovery Q51 → Q38; Q40 −0.197 → −0.133; GDP half Q25 → Q21. Financial wealth −1.07 @Q17 (still −0.66 at Q40) → −2.23 @Q2, back to zero by Q16. Fiscal, cost-push and productivity arms identical (they hold the policy rate, so yields do not move).
- **Three regimes, 100 bp consumption:** −0.292 / −0.365 / −0.306 → −0.292 / −0.345 / −0.317 (R0 inside, MCE out by 0.045, HY by 0.017). eps_tot_perm consumption MCE +0.658 → +0.681 (inside R383's 0.72).
- **Sensitivity, super not revalued (ECB-MC's literal treatment, weights 0.195 / 0.001):** consumption −0.265 @Q15, half Q43, Q40 −0.143.
- **No-shock path:** the baseline's yield path now revalues financial wealth: consumption against the record −0.05 % Q4, −0.08 % Q8, −0.15 % Q20, −0.13 % Q40, 0.00 % Q80.
- **Limits:** a calibration, not an estimate (neither form is identified, §1.-1124); the equity premium is a long-run figure, not a model state; super's allocation is one quarter's; D0 beyond the R0 mini and the other PF reports are not re-run.

## Addendum 3, 2026-11-03 (§1.-1126): row FWV LANDED on FWVL1 by ruling R406 (record 668810a0e826, Amendment 62)
The principal: "land FWV with W3e open under R404". `tools/fwv_land.sh`, `evidence/fwv_land/`, `auspac/ledger/FWVL1.done`. The live joint equals the screened clone's (0 diff lines, comments stripped); model_facts FRESH; Check RC PASS.
- **Every D-row as run:** NO KILL. **D0 OPEN**: LR1, LR2, LR4 PASS in every regime; LR3 PASS in R0 and HY, and fails one row in MCE, eps_g/AU_G, dev@T −0.0107 against tol 0.0100 (1.07×; NWL1 −0.00997, just inside). The scoreboard classes it as an R96-family row (a tipped slow-mode sibling, owner Phase N2, §1.-591): disclosed, pinned OPEN by the repin, not a kill. 53 R75 rows converging, disclosed. D1 PASS. D2 20/21/19 (pins 20/21/19). D2' PASS (MCE eps_tot_perm consumption +0.681). D3 PASS, 5 standing. D4 ordering disclosed, anticipation PASS. D5 PASS with W3e OPEN-KNOWN: rho1 0.99978, rho2 0.99394 against 0.99288, plant 9.64e-03 does not fire, so the token is VOID. Parity 2 WALL FAILURE standing, as at NWL1.
- **Effects (R0 / MCE / HY), 100 bp consumption:** −0.292 / −0.345 / −0.317 at Q13 / Q11 / Q14 (NWL1 −0.292 / −0.365 / −0.306 at Q19 / Q14 / Q20). R0 half-recovery Q51 → Q38. GDP −0.276 / −0.268 / −0.295.
- **Hand acts:**
  - Check V: au_fw_ve and au_fw_vb pinned DERIVED. Check X: au_alpha_fw_i zero EXPECTED. PV-TAB: both loadings classed CALIBRATED; UNCLASSIFIED 45 → 44.
  - Check U: README §6.2 −0.3799 / −0.2679, parity-1 39.26 %. Check DN: disclosures 11, 12 and 50 re-quoted.
  - Check W: drift captured in `evidence/fwv_land/check_W_drift_before_refreeze.txt`, then refrozen. three_regime_pin and lr_pin repinned (1 open, 993 rows).
  - Regenerated: KL, DICT, DD-DESC, DD-APP, TT, S10T, RDP-H, SB.
  - Paper parameter count 784 → 786 in main.tex, S01, S02 and H_record (Check I).
  - SEC and IOA PASS.
  - Final sweep (`evidence/fwv_land/final_guard_sweep.txt`, after the register entry and SB's regeneration): 42 PASS / 1 non-PASS of 43, the one being SCN (examples not re-run, R404).
