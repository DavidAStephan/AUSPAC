# FINDINGS P62 — STEP 6 under R3 (non-mining business investment: speeds, accelerator, Tobin-q leg): ✅ LANDED

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1 (P62): 04af6316cb01… | repo-head: d1e7a1f3 | written: 2026-08-24, before P63 launched -->

Rule `DECISION_RULE_P62.md`; evidence `p62_step/` (twin object 141/82/53/48/280; `p62_code.patch` cumulative).

| | outcome |
|---|---|
| P62-A | ✅ every chain wall; `BUSINESS INV BLOCK: PORTED`, `PORT LANDED : true` (`b0_ib` 0.096 — native 0.0569, 1.69×; `b1_ib` 0.33; `b2_ib` 0.11 on the declared lag state; `b3_ib/w_qn_nm` 1.1835 on the gap change; `lambda_kacc` 0.05 on `AU_Q_GAP(-1)`, re-centred at launch: `au_q_gap_launch` +0.482) |
| P62-B | ✅ PF PHASE-2 3.703e-14 |
| P62-C | `DEFECT 19` (count unchanged, no DEFECT moved); business-investment legs moved toward certified magnitudes (`eps_s`/IB −1.24 → −2.24 @Q9, cert −2.12 @Q6; `eps_c`/IB +0.82 → +1.16 @Q3, cert +0.61 @Q3); `ib_nm` 7 → 8 (a NEAR flag), `fiscal` 10 → 9 |
| P62-D | ✅ dims 141 endo (+2 declared states), 280 params (+4) |

The `eps_g/business_investment` DEFECT (production crowds out; the twin's IB rises) did not move:
with `AU_RKB_GAP` a real 10y gap rather than production's WACC `rKB_hat`, the user-cost channel
stays weak (D2) — the financial row's object, and the belief row's (production's `rKB_hat` is a
belief-companion PV of the user-cost gap).
