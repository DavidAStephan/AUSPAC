<!-- model-sha1: 98161965063a4ef5451c9ec98aa4ad6a2fceed04 | repo-head: b3c8ea39 | written: 2026-10-24 -->
# PREREG SP.H2aR4 — the business-investment deflator history on ABS data, user cost calibrated (RULING R326, register §1.-985)

Written 2026-10-24 before any run. Audit H2's business-investment item (parked R282/R283, reopened R323, diagnosed SP.H2aR3 §1.-982/-984).

## The row (`apply_SP_H2aR4.py`)
The IB deflator history = the ABS 5206 T5 IPD (the SP.H2a overlay, family IB only; imports stay on their law), with NO trend term; the user cost's two
estimated coefficients CALIBRATED at the record's values (au_rkb_i10y 0.0677, au_rkb_ar_L1 0.8907; the four derived legs follow), the actual-data
estimate still run and printed (SP.H2aR3 S4-o: −0.023, wrong-signed). No declaration change.

## Bars (fixed now; controls measured)
- Pilot ALL PASS judged from the pilot LOG (PILOT: ABORTED = STOP; the lesson of §1.-984); C1 no declaration change.
- **P1:** the compiled au_rkb_* equal the record's to 1e-12; the parameter diff against the record is REPORTED in full (any other moved parameter
  named); the dbase's business-investment deflator inflation equals the IPD's 100·Δlog on the evaluable range (the overlay's own assert).
- **Row screen (R284):** W3e true (witness v2 < 1e-2; S4-r measured 5.21e-3 with the same coefficients but a recalibration from the estimate —
  the record 4.86e-3, its control 0.175 fires). REPORTED: YUP (record −0.0591), the R0 critical-response panel, and EVERY R0 LR-mini FAIL row
  compared with lr_pin.txt's R0 rows before the screen is passed (a new row or one beyond its pin is brought to the principal before batching).
- Then the landing battery (one row; R284), its D-rows read in full; a KILL → the principal.
No outcome is predicted.

## Clone result (2026-10-24 07:36; register §1.-986) — evidence/sp_h2ar4/clone/clone_chain.log — ROW SCREEN SPH2AR4: PASS
Pilot ALL PASS (from its log); C1 no declaration change; P1: every parameter equals the record's (the only `.mod` difference is au_rkb_i10y's last
digit, 0.0676986514847918 typed against 0.06769865148479186 held, 6e-18 — inside the 1e-12 bar; kept so the live blob equals the screened one) — the
row acts ONLY through the data history and the launch state; the actual-data OLS printed −0.0229 / +0.9283 (disclosed). Check H PASS; Check RC PASS (YUP
−0.05893). **W3e true: witness v2 5.21e-3** (bar 1e-2; truncation control 0.172 fires). R0 LR mini: four FAIL rows, all pinned OPEN (AU_IB −0.0251 vs
pinned −0.0255, AU_NFA_GDP +0.703 vs +0.746, AU_X −0.0183 vs −0.0195, RER −0.0373 vs −0.0396) — none new. R0 panel: three "sign" flags, read against the
LIVE class table: eps_tp CPI q/q −0.0015 and dwellings +0.0046 equal the live record (−0.0015 / +0.0044 — the panel's "record" column is the clone's
OLDER committed class-table report, a stale baseline, noted); eps_c government investment −0.0154 is a two-lobed no-band cell (live +0.0150 @Q58 beside
−0.0168 @Q36), as at the SP.M8 screen. Notable moves: eps_tp business investment −0.437 → −0.220 (R0), eps_pibar_au imports −0.714 → −0.453.
