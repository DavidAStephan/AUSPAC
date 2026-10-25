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

## Addendum A (2026-10-25 09:40, after the first clone attempt STOPPED at the pilot, before any result was read)
Attempt 1 (`evidence/sp_dy1a/clone/clone_chain.log`): sync to the record PASS (blob dd9b5b93); the CONTROL read in the row instrument: u peak +0.0465,
Okun 0.166, eps_g −0.312, lobe 0.883, **W-R211 true, W-S8 −0.406 / −0.203 / −0.141 true** (the walls are calibrated on the control: it passes both).
In-block estimate **au_l_hat_okun −0.8736 (t −6.87, R² 0.289, N 118)** = the Tier 0's to 4 digits (the block's frame bar met). The pilot ABORTED in
`model/apply_live_n_target.m`: the companion's hat law is NOT stripped with the VAR (AU_L_HAT is cherrypicked; its block law IS the joint law until
apply_live_n_target replaces the proxy term with the live forcing), and the proxy anchor `AU_YHAT_NM(-1)*au_l_hat_y` no longer exists. The prereg's C1
premise ("au_l_hat_okun lives in the stripped VAR equation only") was wrong. **Build change:** `apply_SP_DY1a.py` also edits apply_live_n_target.m to
accept the SP.DY1a spelling as the proxy (exactly one of the two must hit) and, when it does, to REMOVE au_l_hat_okun's declaration and assignment from
the joint text and assert nothing reads it — so the joint model's equations and declarations stay the record's, and C1 (no declaration change) holds
as written. Every other bar unchanged. The chain is re-run from the sync.

## Clone result (2026-10-25 10:08; evidence/sp_dy1a/clone/clone_chain.log) — ROW SCREEN SPDY1A: PASS; row walls PASS
Sync to the record PASS; in-block au_l_hat_okun −0.8736 (t −6.87); pilot ALL PASS; **C1 PASS** (no declaration change); parameter diff: the 15 non-zero
h_pac_l_component2_* only (e.g. AU_YHAT_NM 0.164 → −0.0078, AU_U_GAP −4.0e-5 → −1.31e-3, AU_I_GAP 6.2e-4 → 1.3e-4; own lag and population unchanged);
Check H PASS; Check RC PASS (YUP −0.14855 unchanged). **Row read (R0):** u@Q10 +0.063 / peak **+0.081** @Q12 / Q20 +0.023; Okun 0.290; eps_g u −0.361;
eps_s lobe 0.649; GDP −0.279, CPI −0.091 (unchanged) — the Tier 0 to 3 digits. **W-R211 true; W-S8 −0.331 / −0.184 / −0.209 true.** Screen: W3e true
(v2 5.59e-3; control 7.33e-2 fires); LR mini 186 PASS, 2 FAIL rows = R0 eps_pibar_au AU_IB, the pinned R96 family row (lr_pin −0.0099; screen
−0.0104, MOVING); PF gates ALL PASS; Check MF PASS. R0 panel: 35 cells move (unemployment on every shock: eps_c −0.16 → −0.26, eps_g −0.31 → −0.36,
eps_pQ_nm −0.16 → −0.20, eps_pibar_au +0.19 → +0.22, eps_s +0.15 → **+0.36** against FR-BDF's +0.353; the policy-rate responses follow), 1 sign:
eps_s consumption +0.067 → −0.108 — a SPLIT class cell (band −0.90..+0.30, both inside; toward FR-BDF −0.68 and ECB-MC). → the live chain.

## Live result (2026-10-25 10:20; evidence/sp_dy1a/live/live_chain.log) — LANDED PROVISIONAL under R284's batch rule (no landing battery yet)
Apply, pilot ALL PASS (from its log), live blob 0b94a2132b13 = the clone's, export FRESH, Check RC PASS (YUP −0.14855), the live row read = the clone's to
every digit (W-R211 true; W-S8 −0.331 / −0.184 / −0.209). The landing battery SPDY1AL1 was STOPPED before it started (the chain's PIDs only): per R284,
screened rows land PROVISIONAL and ONE landing battery + examples + hand acts runs per batch of ≤ 3 rows or per session. The batch's battery and the
hand acts (LR / three-regime / host-roots pins, TT, RDP-H, DD-DESC, DD-APP, DICT, KL, S10T, SB, §6.2, re-freeze, Check B re-base, DISCLOSURES 1, paper)
are OWED; until then the guard sweep reads the pins stale.

## Batch landing (2026-10-25 13:57; auspac/ledger/SPDY1AL1.done) — NO KILL; LANDED (register §1.-1016, Amendment 43)
D0 8 standing (none new), D1, D2′, D3, D5 PASS, D2 25/23/24 (+0). Class table: monetary unemployment +0.081 / +0.103 / +0.103 (R0/MCE/HY). HY moved as pre-registered (it keeps belief expectations); MCE barely (+0.10 → +0.103: its m=1 recursion replaces pe_l_hat). Check B re-based (expected).
