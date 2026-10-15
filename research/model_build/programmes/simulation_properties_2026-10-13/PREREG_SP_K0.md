<!-- model-sha1: 88479fdc3db3e0a72fc9573d69543fcb6b8dcc37 | repo-head: ca3f4d7 | flags:  | written: 2026-10-15 -->
# PREREG SP.K0 + SP.K1 Tier 0 — the non-mining business-investment host on Australian data (no model change)

Written 2026-10-15 before the run, under the plan the principal approved ("yes" to K0 → K1 → K2, then K3–K5 as scoping; register §1.-852).
Record 88479fdc3db3 (SPJL1). Tool `tools/sp_k_pacnls.m`, output `evidence/sp_k/sp_k_pacnls.txt`, token `SP_K PACNLS: DONE`. It runs in a
SCRATCH copy of `auspac/` (the block driver rewrites tracked artefacts), one MATLAB, after the SP.J examples run has finished.

**The record's host** (consumption_joint.mod, `AU_IB_NM`): Δln IB = EC·(TARGET(−1) − ln IB(−1)) + L1·Δln IB(−1) + L2·Δln IB(−2) + pe_ibnm_o
+ GN·ΔO(−1) + pe_ibhat + a_y·ΔYHAT_NM_DEM(−1) + a_k·Q_GAP(−1). Its coefficients EC 0.096, L1 0.33, L2 0.11 are FR-BDF 2026's (WP 1044
Table 3.5.13) one for one, a_y 1.1835 = FR-BDF 2026's β3 0.69 / w_qn_nm 0.583, and a_k 0.05 is the archived reference's capital-gap pull
(in neither FR-BDF nor ECB-BASE). The block's native fit (not PAC-consistent: h is not re-minted with the speeds) gives EC 0.051 (s.e. 0.030),
L1 −0.19 (t −6.3 against 0.33), a_y −0.01 (t −2.7 against 1.18). The SP.D lesson: a speed fit that does not re-mint h is a pointer, not a verdict.

## K0 — PAC-consistent concentrated NLS
- For each (EC, L1) on a grid (EC 0.01..0.25 by 0.01 and the record 0.096; L1 −0.30..0.50 by 0.05 and the record 0.33) the block re-mints
  the expectation (`pac.update.expectation('pac_binv')` after `business_inv.m` has run in the scratch copy); the joint's pe_ibnm_o, pe_ibhat
  and growth-neutrality histories are rebuilt from those h (`equation.evaluate` on the data-launched init).
- **C-L2 (control, decides the form):** re-mint at the record (EC, L1) with L2 = 0 and L2 = 0.20. If h does not move (L2 enters through the
  auxiliary AU_DLN_IB1 and Dynare's PAC may not see it as an own lag), L2 is a LINEAR leg and is concentrated by OLS; this is reported as a
  finding (the live h is then minted as if L2 were absent). If h moves, L2 is added to the grid (0, 0.11, 0.20).
- Given (EC, L1) the legs L2 (if linear), a_y on ΔYHAT_NM_DEM(−1) and a_k on Q_GAP(−1) are OLS. **Primary sample: ex-2020Q1–2021Q4, one
  dummy per quarter** (FR-BDF 2026 carries three COVID dummies; SP.D's convention); the full sample is reported beside it.
- **Controls:** C-H the block's h at the record (EC, L1) equal the joint's to 1e-9; C-R at the record point with the record's coefficients
  the fitted residual equals the history of `res_AU_IB_NM` to 1e-8 (if that history is present in the init; otherwise reported absent);
  C-V the re-mint moves h and the expectation sum moves with it.
- **Reading rules (fixed now).** EC: the 95 % LR interval (L1 concentrated out). The record's 0.096 is REJECTED iff it lies outside that
  interval. If rejected and the interval excludes zero, the profile optimum is the candidate; if rejected and the interval reaches the grid's
  lower edge, the speed is unidentified and a calibration inside the interval goes to the principal (the SP.D4 precedent). L1: the same, on
  its LR set. Each linear leg is tested against zero AND against its anchor (the anchor-test rule): adopted iff |t vs 0| ≥ 1.96 (R89); if
  insignificant against zero but the anchor is rejected (|t vs anchor| ≥ 1.96), the leg goes to the principal (zero, or keep the anchor and
  disclose); if neither, the anchor stays. Nothing changes the model at Tier 0; any candidate goes to the principal with an R0 knock-out
  (parameter switch) before a clone.

## K1 — the cash-flow / accelerator leg (same grid, same h)
At the K0 optimum and at the record point, the record's a_y·ΔYHAT_NM_DEM(−1) is replaced, one at a time, by:
- (b) FR-BDF 2026: Δdf_t − Δdf̄_t, df = ln(C + I_H + G + I_G + X) (volumes summed in $bn: an approximation to FR-BDF's chain-linked aggregate,
  disclosed), df̄ its HP trend (λ 1600); contemporaneous as FR-BDF, by OLS and by 2SLS (instruments its lags 1 and 2; first-stage F printed);
- (b′) the same, lagged one quarter;
- (c) ECB-BASE: Δib − P = θ·(Δy_{t−1} − P) + legs, y = ln real GDP (AU_YER), Δy de-meaned ex-2020/21; θ estimated (ECB-BASE imposes 0.5);
- (d) Δ AU_Y_GAP(−1) (the aggregate gap, lagged change).
**Reading rule:** the record's form is kept unless an alternative has |t vs 0| ≥ 1.96 AND a BIC better than the record's by more than 2 at
the same speeds; the best such alternative goes to the principal with an R0 knock-out. If the record's own a_y is insignificant (K0) and no
alternative is significant, the leg goes to the principal (zero vs keep FR-BDF's value and disclose) together with K0's verdicts.

No outcome is predicted (lesson 09-19: a GE model's response is not read off one equation). K2 (the target's scale: trend labour supply vs
actual non-mining value added) changes the target's history and gets its own prereg after K0/K1 are read.

## Addendum A (2026-10-15, after the K0/K1 run, BEFORE K0b) — the grid touched its edges
The K0 run (`evidence/sp_k/sp_k_pacnls.txt`, token present) put the EC interval at the grid's lower edge (0.010) and the L1 set at its lower
edge (−0.30). K0b re-runs the same tool with the grid extended (EC from 0.002; L1 from −0.70), output `evidence/sp_k/sp_k_pacnls_b.txt`.
The reading rules above are UNCHANGED; only the grid moves. Its H grid (`sp_k_pacnls_H.mat`) is the one K2 uses.

## Addendum B (2026-10-15, after K0b/K2, BEFORE the knock-out) — the R0 knock-out the reading rules owe the principal
K0b: EC interval 0.002..0.080 (reaches the grid's lower edge: the speed is UNIDENTIFIED; the record's 0.096 rejected); L1 set −0.35..−0.05
(interior; the record's 0.33 rejected; optimum −0.20); L2 anchor kept; a_y and a_k insignificant and their anchors rejected; K1 no alternative
significant ex-2020/21. K2 (`PREREG_SP_K2.md`): no variant beats the record's BIC; φ −0.93 (s.e. 2.05) — not a candidate under its rule.
Tool `tools/sp_k_knockout.m` (R0, the live record, post-compile switches; h and the growth-neutrality term set FROM the K0b grid wherever EC
or L1 moves), output `evidence/sp_k/sp_k_knockout.txt`, token `SP_K KNOCKOUT: DONE`. Variants: control; EC 0.08; EC 0.04; EC 0.04 + L1 −0.20;
L1 0; a_y 0; a_k 0; a_y and a_k 0; the data set (EC 0.04, L1 −0.20, a_y 0, a_k 0); EC 0.08 + L1 0 + a_y 0 + a_k 0; EC 0.08 + L1 0.
Measured: the business-investment (AU_IB, the class leg) peak and quarter on eps_i, eps_g, eps_c, eps_s (Q1..40) and eps_tot_perm, eps_wdr
(Q1..200); GDP on eps_i and eps_g; whether R0 solves. A DIAGNOSTIC for the principal: no bar, no adoption by this run (R0 only; MCE/HY and the
walls belong to a clone).
