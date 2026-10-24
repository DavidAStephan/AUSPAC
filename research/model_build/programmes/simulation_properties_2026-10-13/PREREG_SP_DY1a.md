<!-- model-sha1: dd9b5b935bc1ad8afe50a12f6d9d61b78edf1680 | repo-head: 1ac4606e | written: 2026-10-25 -->
# PREREG SP.DY1a — the employment hat companion forced by an estimated Okun map (RULING R335, register §1.-1004)

Written 2026-10-25 before any build or run. The Tier 0 is PREREG_SP_DY1.md parts 1–5 (register §1.-1001..-1003).

## The row
The belief companion that mints the hours host's hat expectation (`pe_l_hat`, `kind dl`) carries the frozen reference's var_n law
`AU_L_HAT = 0.743·AU_L_HAT(−1) + 0.257·AU_YHAT_NM(−1) + AU_DPOP_BAR(−1)`, while the live hat law (N1.13/N1.14b) is forced by AU_Y_GAP(−1) plus the
real-wage leg. On history AU_YHAT_NM explains 5 % of AU_Y_GAP (R² 0.053); a belief-VAR equation can read only its members and AU_Y_GAP is not one.
**Build (`apply_SP_DY1a.py`, blocks only):** `blocks/employment.mod` declares `au_l_hat_okun` and the companion's law reads
`au_l_hat_y*au_l_hat_okun*(AU_U_GAP(-1)/100)` in place of `au_l_hat_y*AU_YHAT_NM(-1)` (AU_U_GAP is a member; `/100` is the visible pp → fraction
bridge); `blocks/employment.m` ESTIMATES au_l_hat_okun by OLS of AU_Y_GAP on AU_U_GAP/100 with a constant, 1995Q1 to the dbase end, ex 2020Q1–2021Q4
(the block's own pandemic exclusion), asserts b < 0 and t < −3, sets it before the hat history and the mint, and builds the hat HISTORY with the same
forcing (§6 trap 2: the equation and its history must agree). ρ 0.743 and a_y 0.257 stay ported; the host's speeds stay held (HOLD_N, R89/R195); the
live hat law and the joint model's equations are untouched — only the minted h_pac_l_component2_* literals move. Coefficient policy: an ESTIMATED
projection (the companion's forecast of the live forcing from a member), disclosed as a departure from the reference's var_n.

## Bars (fixed now)
- **Block:** the in-block estimate is printed; Tier 0 measured −0.874 (t −6.87) on the post-pilot dbase. A miss > 10 % or t > −3 = STOP and re-read
  the frame before anything else (memory: a Tier 0 in another frame).
- Pilot ALL PASS judged from the pilot LOG; **C1:** no declaration change in the joint model (au_l_hat_okun lives in the stripped VAR equation only,
  like the bc_* parameters); anything else = STOP. The parameter diff against the record REPORTED: expected to move = the 19 h_pac_l_component2_* only.
- **Row screen (R284):** W3e true (witness v2 < 1e-2); every R0 LR FAIL row compared with lr_pin's.
- **Row walls, R0, `tools/sp_dy1a_read.m` on the built tree** (control = the record's measurement in the same instrument):
  - **W-R211** (R211's failure mode): eps_i u at its peak, at Q10 and at Q20 all > 0. A sign flip = KILL.
  - **W-S8** (R210's carried statistic, DB1.2's definition): S8 = Σ_{Q1..8} pe-part / Σ_{Q1..8} EC-part of the hat component, on eps_i, eps_g, eps_s;
    S8 > 0 (the expectation pushing with the EC: the double count) on any arm = KILL.
  - Reported, no bar: u peak, Okun, eps_g u, eps_s lobe ratio, GDP trough, CPI y/y trough; the fidelity paths.
- **Landing battery** (one row): D0–D5 as standing; the class table's unemployment cells in all three regimes REPORTED (HY keeps belief expectations,
  so it moves; MCE replaces pe_l_hat by its m=1 recursion, so its cell should not).
- **Guards expected to move (hand acts, not kills):** Check B (belief fidelity to the reference: the employment loadings depart from var_n by design;
  its pin re-based citing this row, the L1/LB1 precedent); Check MJ if a minted zero changes; Check V / block-report provenance as printed.
No outcome predicted beyond the Tier 0 measurement (offline, R0: u peak +0.081, Okun 0.290, eps_g u −0.361, lobe 0.649).
