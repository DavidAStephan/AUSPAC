# ROW CPI1 — headline CPI carries the inflation anchor's catch-up, so its level is neutral to a permanent target shift (register §1.-557/§1.-558)
<!-- written 2026-09-24 BEFORE the build, on the principal's ruling (2): "Agree with all those". Model of record 4f334aca37d0 (IG6, ac11b974). -->

**Written for:** the session that builds it and the principal reading the result.

## Why (measured, §1.-556 and the Tier 0 of 2026-09-24)
Under a permanent +1 pp inflation target, at Q200 the VA deflator, wages, every import price and the CPI's own level target move
+49.3–50.0 %, but headline CPI (`AU_PQ`) moves only +44.4 %. The twin's price LEVELS follow production's convention
(`level = level(−1) + (π − π̄) + π_ss`, so they trend at the target and carry the catch-up `target − π̄` while the perceived anchor
`AU_PIBAR` adjusts, λ = 0.93). The CPI's error correction compares these convention levels, so `AU_PI_C` never has to catch up. Headline CPI
cumulates `AU_PI_C` RAW, through core = `AU_PI_C`, and so loses the catch-up for ever.

**Who it reaches:**
- the policy gap and the anchor (`AU_PI_GAP`, `AU_PIBAR` read 100·Δlog `AU_PQ`);
- `AU_HH_DIR = COE/AU_PQ` → `AU_WB_L` → consumption through `alpha_c_wb·ΔAU_WB_L`. That reader is re-deflated by the consumption deflator
  at IG7a under ruling (3).

## The change
- **`prices.mod`:** `AU_PI_AU_CORE = AU_PI_C + (AU_PITAR_DEV + au_piss_au − AU_PIBAR) + res_AU_PI_AU_CORE`. Headline core inflation is
  the growth of the level-anchored consumer price `AU_P_C_L`, so headline CPI moves with it.
- **`prices.m`:** the history follows the new law (law = history; `AU_PITAR_DEV` = 0 on history); control AG-C2 asserts the new identity.
- **`lr_probe.m`:** a REPORT row `cpi_rel_va` = 100·Δlog(`AU_PQ`/`AU_PQ_NM`) on the LR4 arm (no wall; outside the ROWS ratchet).

## Predictions — WHAT to measure
- **P1:** pilot ALL PASS.
- **P2:** LR4, R0: the CPI moves with the VA deflator to within ±0.05 % at Q200. This is the row's real test; the record reads −4.94 %.
- **P3:** the no-shock path changes, because the anchor sits at 0.688 %/q at launch against π_ss 0.625, so the correction is active in the
  transition. Measured, and re-calibrated.
- **P4:** the mini's LR4 arm holds its walls; its inflation rows are unchanged in the long run.

## Kill clauses
Pilot FAIL; P2 fails; a mini FAIL/MOVING row other than R82's pinned row; a D0 new failure or D3 lost sign on the landing battery; a guard
failing for a reason not named here.

## ⛔ CPI1 as specified: KILLED on its own P2 (2026-09-24), measured before any battery
- **Core-only catch-up:** LR4 CPI against the VA deflator at Q200 was −1.09 %; food, energy and rent read the anchor too.
- **Catch-up on headline as a whole** (moved there before measuring P2 again): **+0.102 %** against ±0.05 %. Every component convention
  level settles at +49.336 %, the VA deflator's value.
- **The residual is RENTS.** Rent CPI inflation is `AU_PIBAR + AU_PI_Q_DW`, and `AU_PI_Q_DW` (driven by the wage-inflation gap) has NO
  level anchor. The transitional wage catch-up therefore leaves the rent level about +1.6 % higher, and 0.065 × 1.6 ≈ 0.10 %.
- **Not widened.** Re-specified as CPI1b below, pre-registered before the next measurement.

## ROW CPI1b — the headline catch-up PLUS a rent level anchor (pre-registered 2026-09-24, before measuring)
- **Keep:** the headline-level catch-up (`diff(log AU_PQ) = (AU_PI_AU + AU_PITAR_DEV + π_ss − AU_PIBAR)/100 + res`).
- **`dwelling.mod`:** `AU_PI_Q_DW = ρ·lag + φ·AU_PIW_GAP − au_b_ecm_pdw·(AU_P_QDW_LEVEL(−1) − au_pqdw_lvl0) + res`.
  - `au_b_ecm_pdw` = production's `b_ECM_pc` (READ with pprod, the same source `prices.m` uses for the consumer price's own level EC speed).
  - `au_pqdw_lvl0` = the rent level at launch, so the leg is 0 at launch.
  - N3.3's form: history unchanged, with the residual carrying `+κ·(level(t−1) − lvl0)` on history.
  - `AU_P_QDW_LEVEL` is also the ownership-of-dwellings deflator (`AU_VN_DW`), so rents and OD's price are anchored together.
- **P2 re-registered at the SAME bound:** LR4, R0, 100·Δlog(CPI/VA deflator) at Q200 within ±0.05 %.
- **P3:** the no-shock path changes only through the catch-up (the rent leg is 0 on the no-shock path at launch); calibration re-closes.
- **Kill:** as above.

## ⛔ CPI1b: P2 PASSED, then KILLED on L126A (D0) — REVERTED, re-routed (register §1.-558)
- **P1 held; P2 held:** LR4 R0 CPI against the VA deflator was +0.044 % at Q200 (the record −4.94 %); MCE −0.018 %, HY +0.041 %.
- **P3 held:** the no-shock path moved only slightly.
- **L126A:** D1, D2′, D3 (HY `eps_pQ_nm/gdp_pct` REGAINED), D4 and D5 PASS; two standing rows HEALED, R82's MCE LR4 RER among them.
- ⛔ **D0: FOUR NEW failures**, all on the inflation-anchor arms:
  - `LR3/eps_pibar_au/HY/AU_NFA_GDP`: −0.0772 against ±0.05, a LEVEL miss;
  - HY `AU_X`, MOVING (0.0192 against 0.01);
  - MCE `AU_IB`, MOVING (0.0146 against 0.01);
  - `LR4/eps_pibar_perm/HY/RER`, MOVING (0.0507 against 0.05).
- **`[inferred]` cause:** the perceived anchor `AU_PIBAR` and the policy gap read headline CPI INFLATION, so a catch-up term
  (target − `AU_PIBAR`) inside headline inflation feeds back into the anchor's own dynamics, which is the slow mode these rows sit in.
  No component attribution was run.
- **Reverted:** the model edits are archived in `evidence/cpi1b_reverted_L126A/`; the `cpi_rel_va` REPORT row in `lr_probe.m` is KEPT.
- **Re-routed:** IG7a re-deflates `AU_HH_DIR` by the consumption deflator (ruling 3), which removes the CPI LEVEL's only behavioural
  reader. The headline level wedge is then a REPORTING property, fixable without touching the anchor loop. The anchor's inflation input
  is left as it is.
