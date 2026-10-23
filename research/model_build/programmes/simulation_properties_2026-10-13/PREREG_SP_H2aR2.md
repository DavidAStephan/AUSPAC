<!-- model-sha1: 98161965063a4ef5451c9ec98aa4ad6a2fceed04 | repo-head: da2b7e99 | written: 2026-10-23 -->
# PREREG SP.H2aR2 — the business-investment and import deflator histories on data, re-tested (RULING R323, register §1.-979)

Written 2026-10-23 before any run. R282/R283 (§1.-919, 10-19) parked audit H2's IB and M items: SP.H2a-R (both families on data, relative prices
net of deterministic trends) failed W3e under witness v1 (0.088, consumption host; and the dwelling host's ρ test, ρ2 = 1.000), and R282's IB-only
variant failed it (0.048). The same day R286/R287 replaced the witness with v2 (the move as a fraction of each host's PEAK envelope, bar 1e-2,
truncation control at T* − 60). Neither variant was ever scored under v2, and the history has moved since (SP.H5, SP.M5, SP.M8, SP.LA1, SP.L4).

## The build
`apply_SP_H2aR2.py` = `apply_SP_H2aR.py` re-based (one anchor moved: the financial.mod varexo list grew AU_PCOM_AUD_BAR/EQ at SP.H5); with it
`apply_SP_H2a.py --overlay-only --families IB,M` (the data overlays). Variant **A** both families; variant **B** `--ib-only` (R282's). On the clone at
the record (98161965063a), `tools/sp_h2ar2_clone.sh`: A first; B only if A fails the screen's W3e.

## Bars (fixed now; the control measured on the record's pf_gates report)
- Pilot ALL PASS (a PILOT: ABORTED is a STOP); C1: varexo added exactly {AU_RPK_TR} (B) or {AU_RPK_TR, AU_RPM_NE_TR, AU_RPM_E_TR} (A), nothing removed.
- **The row screen (R284)**, whose S6 runs pf_gates: **W3e true** — witness v2 < 1e-2 (record 4.86e-3, consumption host; truncation control 0.175
  fires) and every host's ρ test as coded. A W3e false is a KILL of that variant.
- REPORTED (no bar): the user-cost estimates (au_rkb_i10y, au_rkb_ar_L1; record 0.068 / 0.891), the import target constant and speeds (record
  0.0249 / 0.145), YUP (record −0.05908), the trend slopes removed, the R0 critical-response panel and the R0 LR mini rows against lr_pin's R0 rows
  (the lesson of §1.-969: every printed FAIL row compared before the screen is passed).
- A variant that passes the screen is brought to the principal with its numbers before any live chain (it lands only with a landing battery).
No outcome is predicted.
