# FINDINGS P59 — STEP 3 under R3 (policy speeds, P54's port re-applied): ✅ LANDED — R1's prediction scored, PF PHASE-2 at 7.723e-14

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1 (P59): 003245ab7887… | repo-head: d1e7a1f3 | written: 2026-08-24, before P60 launched -->

Rule `DECISION_RULE_P59.md`; evidence `p59_step/` (reports, legs CSV, twin object 136/82/52/48/271,
logs, `p59_code.patch` cumulative). Object: `p54_code.patch`'s SOURCE hunks (`policy.m`, `policy.mod`,
`financial.m`, `run_pilot.m`; the `monetary_irf.m` Taylor bullet hand-merged; its MANIFEST hunk NOT
applied) — `au_taylor_rho` = `lambda_i`, `au_taylor_pi_r` = `(1−lambda_i)·alpha_i_live`,
`au_taylor_u_r` = `−(1−lambda_i)·beta_u`, `PORT LANDED : true`.

## §1 SCORED

| | outcome |
|---|---|
| P59-A chain walls | ✅ all PASS; `POLICY BLOCK: PORTED` |
| **P59-B PF PHASE-2** | ✅ **PASS, terminal fixed point 7.723e-14** (P54 on a native price block: 1.384e-10, FAIL). **R1's pre-registered prediction — "once the price block carries production's speeds, re-applying the policy port lands inside 1e-10" — is TRUE by three orders.** The policy rule and the price block it reads are one object (§1.-142), confirmed by landing the pair. |
| P59-C Check Z | `DEFECT 19` (P58 16 → 19): retired `eps_pibar_au/dwelling` (pinned); **appeared four, all `eps_pibar_au`**: gdp (+0.060 @Q21 cert → −0.058 @Q5 twin), business_investment, unemployment_rate/gap. With production's rule live, a +1pp anchor step now moves the twin's policy rate first and activity falls, where production's activity rises. The certified policy-rate path on this shock crosses zero three times (pin note); in production the rise in activity is the belief companions ANTICIPATING the target (`b_pibar_au` in every `pv_*`/`h_pac_*`), which the twin's diagonal companions cannot carry — the ledger's `UP-policy-pibar` (C-3) and `UP-belief` rows, the LAST unlanded row. Attributed there; recorded, not licensed. `ib_nm` 9 → 7, `employment` 15 → 13, `housing` 5 → 6. |  ⛔⛔ **[superseded 2026-08-24, PROBE_P67A / §1.-158] THE SENTENCE ABOVE NAMES A STATE THAT DOES NOT EXIST.** `git grep -c b_pibar_au dynare/au_pac.mod` = **0** — production's belief VAR (`:1917–1921`) carries no anchor state, and `pibar_au` reaches the belief block ONLY through `alpha_pc_belief` = −0.0002 inside `b_pi_au_gap`, which is negligible. This attribution was wrong, it was inherited by RE-ORDER RULE R4's ordering argument, and it was falsified by reading the compiled model. **The real mechanism is the FISHER TERM in production's Jorgenson user cost** (`au_pac.mod:2774`, `uc_k = (wacc − pibar_au) + …`), ported at P67B — which fixed the sign and hit the certified peak quarter EXACTLY. Left in place, corrected here, because a deleted error loses the record of how it propagated.
| P59-D dims | ✅ unchanged (136/52/48/271) |
| PARITY 1 | consumption **−0.6136 @Q10 vs −0.728 @Q10 — WALL P3 true again** (P58 read Q11); inflation −0.0729 @Q19 (97 %) |

Token: `INSIDE 3; NEAR 14; UNPORTED 89 [mining 1, ib_nm 7, employment 13, housing 6, pQ 4, wages 3,
exports 12, imports 9, fiscal 10, policy 13, financial 8, consumption-remainder 3]; NULL 18; DEFECT 19`.

## §2 THE NOMINAL CORE IS PRODUCTION'S

After P57–P59 the income object, the price host, the wage Phillips curve, the anchor law and the
Taylor rule are all production's coefficients on the twin's dd/PF architecture, with every chain
and PF wall green at every step. The remaining Check Z content is real-side: employment (P60),
housing, ib_nm, trade, mining, financial, fiscal — and the belief architecture, which the
`eps_pibar_au` legs now point at directly.
