# FINDINGS P58 — STEP 2 under R3 (price host + wages as PRODUCTION'S PHILLIPS CURVE): ✅ LANDED — `lambda_w` = 0.4979 LIVE and PF PHASE-2 at 3.535e-14

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1 (P58): c0c83c962a92… | repo-head: d1e7a1f3 | written: 2026-08-24, before P59 launched -->

Rule `DECISION_RULE_P58.md` (not edited after the run). Evidence `p58_step/` (every report, legs CSV,
twin object 136/82/52/48/271, logs, `p58_code.patch` = cumulative tree diff). ⚠ The first launch
ABORTED at the preprocessor: `AU_N AU_YER not used in model block` — the new Phillips curve indexes
to the TREND (`diff(AU_PROD_TR)`, production's `dln_lambdaN`) and reads no measured productivity;
the two unread declarations were removed and the step relaunched (log preserved).

## §1 THE HEADLINE

The wage block is **no longer a PAC host**. It is production's Phillips curve term for term —
`lambda_w` 0.4979, `(1−lambda_w)` on `AU_PIBAR/100` and on `diff(AU_PROD_TR)`, `kappa_w`'s slack map,
`lambda_rw` 0.03 on `diff(AU_RW_L(-1))`, `lambda_rw_lvl` 0.055 on `AU_RW_L(-1)` — with
`AU_RW_L` = production's `ln_rw_level` as a declared log level (`PORT LANDED : true`, six values to
1e-12; the P53-class cold-init kick sized at 5.1e-04). And the price host is P56's, landed on top of
P57's income object.

| wall | outcome |
|---|---|
| PILOT GATE / PARITY 2 / PARITY 3 / CUTOVER / PAC HOST / MINT / STEP 5 | all PASS |
| PF PHASE-0 | PASS |
| **PF PHASE-2** | **PASS — seed 1.129e-15, terminal fixed point 3.535e-14** (wall 1e-10; sealed 2.633e-11). ⭑ §1.-143 measured `lambda_w` = 0.4979 *inside the dd-PAC host* diverging the seed with a ceiling in (0.10, 0.25]. In production's own backward form the same coefficient sits three orders inside the wall. **The kill was the twin's forward `PE` + GN on top of a 0.4979 lag — an architecture production does not have — not the coefficient.** |
| PF PARITY / E2-E3 / GATES / RB3A | as sealed |

PARITY 1: inflation peak **−0.0763 %/q @Q19 = 102 % of certified** (−0.0748 @Q5; sealed 57 %, P56
96 %); consumption −0.6326 @Q11 (cert −0.728 @Q10 — P3 reads Q11 vs Q10, one quarter off P57's
exact pass; the Phillips curve's slack leg shifts it); `reverts by Q60` true.

## §2 CHECK Z DIAGNOSTIC (R3: recorded, not a kill)

`INSIDE 4; NEAR 13; UNPORTED 91 [mining 1, ib_nm 9, employment 15, housing 5, pQ 4, wages 3,
exports 11, imports 9, fiscal 10, policy 13, financial 8, consumption-remainder 3]; NULL 18; DEFECT 16`

P57 → P58: **`eps_pibar_au/cpi` — P56's DEFECT — is now NEAR(chain), +0.134 @Q7 vs certified +0.127
@Q9** (P58-D scored: the netting has its complement; a +1pp target step now RAISES twin inflation to
within 5 % of production on magnitude and two quarters on phase). `eps_pop_bar/gdp` → INSIDE. ONE new
DEFECT: `eps_pibar_au/consumption_pct` (+0.19 @Q28 → −0.086 @Q4) — the twin's policy-rate response
on the anchor shock, i.e. **policy (P59)**; every other DEFECT is P57's set, all attributed to
unlanded blocks. Two CERT-NEGLIGIBLE inflation legs (`eps_c`, `eps_g`) ESCALATED: a demand boom
lowers twin inflation on impact (−0.24, −0.18 @Q1) — the ported `b2_pQ` = −0.076 gap leg, which
production's own comment calls wrong-signed; production's version is negligible because its
`yhat_nm_dem` is a belief-companion object. Recorded; belief architecture is the last row.

## §3 WHAT IT MEANS

The whole nominal core — income object, price host, wages, anchor — is now production's, on the
twin's dd/PF architecture, with every chain and PF wall green. The three earlier kills (P54, P55, P56)
are all accounted for by the order and by one architectural mismatch (a PAC encoding of a non-PAC
equation), not by any coefficient.
