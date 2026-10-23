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
