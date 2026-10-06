<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 4875e556 | base twin: L86R + R58/R58b/11.12 instruments | written: 2026-09-14 -->
# ROW 11.22 — `beta_ct` lands at production's value (the consumption target's transfers tilt). Tag `L88A`
One token in `dd_twin/blocks/consumption.m` (`g7_refused = {}`); snapshot `research/model_build/dd_twin_port/lean/snap_11.22/` (== HEAD). Ground: R58's plausibility exit
leaves ONE implausible response — `eps_i/consumption_pct` −1.2558 (R0) / −1.4592 (HY), 4.19× / 4.86× the class far edge (−0.3); MCE −0.4842 is
plausible; production −0.7276 @Q10. §1.-246 measured the beta_ct retry cutting the monetary consumption overshoot 7.8× and restoring the aggregate
income loading to −1; its refusal grounds (production-certificate sign misses; count ratchets) are retired (clause 3′/R59; row 7.3).
| # | prediction | a miss means |
|---|---|---|
| B1 | PILOT ALL PASS; C1 adding-up: beta_cl+beta_ct+beta_cp+a_c_w = 1 exactly; aggregate income loading −1 | a port defect |
| B2 | ⭐ R0 and HY `eps_i` consumption magnitude falls to ≤ 0.9 % (within 3× the far edge) — D2′ implausible count 2 → 0 | unchanged ⇒ beta_ct is not the overshoot's channel |
| B3 | D1, D3 (with R59), D4 anticipation, D5 walls hold; no new implausible cell | kill ⇒ REVERT |
| B4 | guards owe: Check X S4 (beta_ct leaves the substantive zero set), Check U prose re-pins | other guard failures are new |

## ⛔ ADJUDICATION — `L88A` VOID, `L89A` REVERTED (register §1.-433). Evidence `ROW_11_22_L89A/`.
- **`L88A` VOID:** the first edit (`g7_refused = {}`) was stopped by the block's own control C1b (`assert beta_ct == 0`); the block aborted and the
  joint model kept `beta_ct = 0` while PILOT passed on stale outputs. Caught from the compiled `.mod`, battery stopped. Re-applied by making the
  existing retry flag the default, which routes through control C1c (production's value, adding-up sum exactly 1) — verified live at the pilot.
- **`L89A`:** B1 MET (C1c sum 1.0000000000000000; compiled `beta_ct = 0.273475702191506`; PILOT ALL PASS). ⛔ B2/B3 MISSED:
  PF phase 2 FAIL — `pf_termpe` REFUSED `AU_HH_COR` (trend half `AU_HH_OCOR_L` drift not sustained, spread 0.480 vs 0.30) and `AU_IB_M`;
  consumption STOPS REVERTING — R0 `eps_i` consumption extremum −1.9210 @Q200, HY +1.4070 @Q158; R0 D2 16 → 8, HY 15 → 8; 11 NEW beyond-2× cells.
- **Cause, as §1.-253 pre-stated:** with the transfers tilt live, the twin's consumption target carries a TRENDING potential-income level
  (`AU_HH_OCOR_L`, household potential income) where production's `c_hat` base is DE-DRIFTED (`ln_QN_cyc`). ⇒ `beta_ct` is not the lever until
  that object is stationary. **REVERTED** (consumption.m == HEAD). ⇒ new ledger row **11.23** (de-drift the consumption target's potential leg).
