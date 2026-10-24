<!-- model-sha1: efa3266c42e475f5fbc575cf08a472d47d4d5704 | written: 2026-10-24 -->
# PREREG SP.H2aR5 — the import deflator histories on data, screened alone (PROVISIONAL RULING R327, register §1.-988)

Written 2026-10-24 before any run, under the principal's delegation ("implement any recommendation as you go"). Audit H2's last parked item: the import
deflators (non-fuel = the 5206 imports IPD net of fuel at the model's weights; fuel = the 6457 SITC-3 import price index). On 10-19 and in SP.H2aR2 they
were only ever scored TOGETHER with the business-investment deflator; that item has now landed (SP.H2aR4, record efa3266c42e4).

## The build
`apply_SP_H2a.py --overlay-only --families M` on the record clone: the data overlay for the two import-price families, their laws' residuals on history
= data minus the law on data lags; NO trend terms. No declaration change expected.

## Bars (fixed now)
- Pilot ALL PASS judged from the pilot LOG; C1 no declaration change; the full parameter diff against the record REPORTED (the import target constant
  and speeds may move: record au_ecm_pac_m 0.0249 / au_m_pac_L1 0.145, R89 adoptions).
- **Row screen:** W3e true (witness v2 < 1e-2; the record's, measured at the SPH2AR4 screen, 5.21e-3). Every R0 LR FAIL row compared with lr_pin's.
- If it passes: the landing battery (one row) and, without a kill, the hand acts. If W3e fails: the switch diagnosis of SP.H2aR3 (parameters vs history),
  then a calibration or re-specification per R272 — each step recorded, taken at the recommended option under the delegation.
No outcome predicted.

## Clone result (2026-10-24 11:09; register §1.-989) — evidence/sp_h2ar5/clone — ROW SCREEN SPH2AR5: PASS (after the Check MF prose fix)
Clone synced to the record (blob efa3266c, `sp_clone_sync_h2ar4.sh`). Pilot ALL PASS from its log; C1 no change; Check H PASS; Check RC PASS. **Parameters that
move (all REPORTED):** imports EC au_ecm_pac_m 0.0249 → **0.128** (t 3.51; R89 adoption; anchor test against the ported 0.048: t +2.19, differs); L1
0.145 → 0.146 (t 2.20); the import target constant −0.33 → −0.63; the consumption-price launch constant au_pc_lvl0 −2.28 → **−11.03**; YUP −0.059 →
**−0.149** (a larger steady-state demand scalar). **W3e true: witness v2 5.62e-3** (control 0.074 fires). R0 LR mini: two rows FAIL, both pinned family
rows only MOVING inside tolerance (AU_IB −0.0099, AU_IH −0.0080); **AU_NFA_GDP, RER and AU_X now PASS in R0** (the faster import speed undoes SP.M8's
external slow mode). R0 panel against the LIVE class table (`class_table_diff.py --record`): imports on a 10 % appreciation −0.42 → **+0.58** (the
textbook sign; band −2.05..1.2), the inflation-target shock's real exchange rate +0.18 → −0.11, the population shock's CPI −0.13 → +0.13, the
consumption shock's real exchange rate −0.03 → +0.02, the two-lobed eps_c government-investment cell; world-demand exports 0.349 → 0.334 (just out of
the 0.34 band edge). S6 stopped at Check MF S5g (pf_termpe prose: the slowest host is no longer imports, 15.268 → 9.695 q, dwellings and government
consumption tied at 0.05); `apply_SP_H2aR5.py` carries the correction; Check MF PASS on the clone after it.
