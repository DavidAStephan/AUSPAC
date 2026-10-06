# ROW IGDW — the dwelling supply-gap shock is delivered as rent consumption (option (b) of DWELLING_SUPPLY_SHOCK_REVIEW.md; register §1.-551+)
<!-- written 2026-09-23 BEFORE the build, under the principal's instruction "implement as you recommend" (WORKFLOW_OVERNIGHT_IG4_IG5.md).
     Built on the model of record AFTER IG4 lands. Cadence: Tier 0 + the mini ("just the small one"); a full battery only if a landing needs it. -->

**Written for:** the session that builds it and the principal reading the result.

## The change
Ownership-of-dwellings output is rent consumption in the national accounts. The dwelling gap's SHOCK component therefore enters GDP(E) as
rent, at the bridge's OD content per $ of rent:
- `AU_DWS` (supply block, beside the gap law): `AU_DWS = au_rho_dw·AU_DWS(−1) + (AU_YHAT_DW_GAP − au_rho_dw·AU_YHAT_DW_GAP(−1) −
  au_beta_dw_c·AU_YHAT_NM_DEM(−1)) + res_AU_DWS`. It is the gap law's own AR on its residual, recovered from the law's terms, because
  `calibrateresiduals` allows one residual per equation. **History is 0** (built in `supply.m`), so `res_AU_DWS` carries the history. On every
  projection the residuals are 0, so `AU_DWS` is **0 on every no-shock path in every regime by construction**, and it moves only when
  `res_AU_YHAT_DW_GAP` is shocked.
- `AU_C_RDEV = AU_Q_DW·(1 − exp(−AU_DWS))/au_od_rent` (identities): the rent consumption of the extra OD output.
  `au_od_rent = dw_c/s_crent_val` = 0.8115 is READ from the bridge in `build_sector_layer.m` (IG0's generated-parameter pattern). An assert
  requires `dw_cnr = 0`.
- `AU_YER = … + AU_C_RDEV` (identities). History is untouched: `AU_C_RDEV` = 0 on history, so `res_AU_YER` stays 0 (WALL 2).

**Not in the change, disclosed:** TLS and imports do not see the rent term. A rent $ is 0.04 imports plus taxes in the bridge, and that
lands in the market residual: 0.23 per $ of OD against the bridge's 0.18. The gap's demand-leg component (`au_beta_dw_c`·market gap,
0.053) stays undelivered.

## Predictions — WHAT to measure (Tier 0 R0 + the mini)
- **P1** Pilot ALL PASS; every existing history is byte-identical.
- **P2** The no-shock path is identical to IG4's in all three regimes: `AU_C_RDEV` = 0 exactly, and the calibration does not move.
- **P3** Sector probe leak line on the dwelling arm: GDP per $ of OD rises from 0.00 and market GVA turns from −1.00 to positive at Q1. The
  Tier-0 scratch measured +1.26 / +0.25.
- **P4** Mini: LR walls unchanged (the arms do not reach `res_AU_YHAT_DW_GAP`).

## Kill clauses
Pilot FAIL; P2 fails (any no-shock change above 1e-10 relative); a mini FAIL/MOVING row; the discrepancy wall; a guard that passed before
failing for a reason not named here.

## Built as (2026-09-23, `apply_IGDW.py`; model ca5a885e4b80 before IG5 was stacked on it)
Exactly as specified. The one fix on the way: `tot_parking.m`'s T5b guard (every GDP(E) component accounted for) named the new
`AU_C_RDEV`; it joins `REF_USES` (0 on that arm by construction), and Check T carries a SCOPED verdict on the comment beside it.
⚠ My first pilot run of this row STOPPED at that guard in step 9 (parity exercises), after the pilot gate had passed. I read only the
gate token, through a truncated grep, and did not see it until IG5's pilot. The mini and the calibration were unaffected (neither runs
step 9).
- **P1 held:** pilot ALL PASS.
- **P2 held:** YUP / NADD / MUP identical to the last printed digit on the new hash; `AU_C_RDEV` is exactly 0 on the no-shock path.
- **P3 held:** the dwelling arm at Q1 moves GDP by +1.2574 and other sectors by +0.2540 per $ of OD output (it was 0.0000 / −1.0000),
  identical to the Tier-0 scratch; the discrepancy wall passes (4.7e-16).
- **P4 held:** mini 288 PASS / 0 FAIL / 0 MOVING in all three regimes.
- **Guards:** Z, Q, and W (by design until a landing).
- **Landing:** no battery arm reaches `res_AU_YHAT_DW_GAP`, so its Tier-4 token is IG5's battery, L122A (see §1.-552).
