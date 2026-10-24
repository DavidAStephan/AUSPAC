<!-- model-sha1: dd9b5b935bc1ad8afe50a12f6d9d61b78edf1680 | repo-head: a039611a | written: 2026-10-25 -->
# PREREG SP.DY2 — Tier 0: where the long-rate (term-premium) transmission goes (RULING R333, register §1.-1000)

Written 2026-10-25 before any run. DIAGNOSTIC: no model change. The class: FR-BDF 2026 Fig 4.2.1 GDP −0.19 @Q6 (consumption −0.22 @Q3); ECB-MC Fig 10
−0.39..−0.54. The record (comparator CSV, arm tp_100bp_rho091_ruleoff, rule and exchange-rate law off): **R0 = HY** GDP −0.029 @Q25, business investment
−0.263 @Q21, consumption ≈ 0 (min −0.018 @Q40); **MCE** GDP −0.100 @Q20, business investment −0.733 @Q17, consumption −0.075 @Q26.
**Read from the compiled model before any run** (consumption_joint.mod): AU_I10Y_GAP = AU_PV_I + AU_TP_GAP; its readers are the business user cost
AU_RKB_GAP (au_rkb_i10y 0.0677, AR 0.891; calibrated at SP.H2aR4), the deposit rate AU_I_DEP_GAP (weight 1 − au_omega_dep = 0.3) → household deposit
income → consumption, the four sector asset-rate gaps AU_I_{F,G,H,N}_GAP (ρ 0.983) → debt service (the government's reaches the fiscal rule via
AU_TAU_G_GAP), and AU_I_COE_GAP (read by no equation). The household lending rate AU_I_LH reads the cash rate only; AU_YF_* are read by nothing.

## Method (`tools/sp_dy2_tp.m`, R0 — the fast regime first)
The comparator's arm exactly: variant rulefix_fxfix (au_taylor_rho/_pi_r/_u_r = 0, au_s_rho/_uip/_tot/_pi/_nfa = 0), res_AU_TP open-loop on
0.25·0.91^(t−1) through the inverse AR filter (p − ρ_tp·p(−1)), T = 200, deviations from the no-shock path under the same variant.
(1) GDP split exactly into expenditure contributions 100·ΔX/Y0 (the AU_YER identity's eleven terms; residual printed) at Q6 and at the GDP trough.
(2) Switches, each alone then all: user cost off (au_rkb_i10y = 0); deposit channel off (au_omega_dep = 1); sector asset-rate gaps frozen
(au_rho_i_asset = 1); fiscal feedback off (the comparator's FISC set). (3) Paths Q1..Q24: the 10-year gap, AU_RKB_GAP, business investment, GDP.
## Bars
C0: the control reproduces the CSV's R0 GDP trough (−0.029 @Q25) and business-investment trough (−0.263 @Q21) to 2e-3. C1: the contributions sum
to the GDP deviation to 1e-6 relative. C2: "all off" leaves |GDP| < 5 % of the control's trough (no unlisted channel). No outcome predicted.
