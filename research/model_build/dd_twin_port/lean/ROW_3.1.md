<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1: 737d70bf9331 | repo-head: 5fd926ae | written: 2026-09-07 -->
# ROW 25 (ledger 3.1) — AU_PV_I RE-LANDED **SOLO**, TO SEPARATE ITS KILL FROM 3.3's
Tag: L54R (the RESTORE battery, of record; **L54A** was the measurement and it REVERTED — its `.done` token is deliberately **not** minted, §6.11)
Clauses: dd_twin/aux/STANDING_CLAUSES.md @ 10cca76e
Files: dd_twin/blocks/financial.mod, dd_twin/blocks/financial.m, dd_twin/parity/monetary_irf.m, dd_twin/probes/rkb_channel_probe.m, dd_twin/probes/fragility_probe.m, research/model_build/dd_twin_port/lean/ROW_3.1.md
Snapshot: research/model_build/dd_twin_port/lean/snap_3.1/

## Object
Phase 3 is un-parked for BUILDS (§5(1), three-revert rule **re-armed**). Build is
`apply_3_1.py --apply --fix-a1`, unchanged and anchor-for-anchor valid today (dry run: 5 + 10 + 1 +
3 + 1 anchors, each found exactly once). **Re-land conditions, recorded:** (a) M4 measured ✅
(§1.-328); (b) 3.6's object **owned** — the ledger and §1.-324 name it (*the Taylor input
`unemployment_gap_pp ← employment` makes the twin's policy rate FALL on `eps_g`*) and it is carried
as a pinned OPEN DEFECT, `eps_g/policy_rate_ann_pp`; ⭐ **I take "owned" as NAMED-AND-PINNED, not
resolved**; (c) R17 answered ✅ (§5(2)).
⭐⭐⭐ **THE ROW EXISTS TO ATTRIBUTE, NOT TO SUCCEED.** 3.1 solo was killed at §1.-306 on
`eps_g/real_exchange_rate_pct`; the **joint** 3.1+3.2+3.3+1.3 stage was killed at §1.-324 on three
**permanent-shock** legs — and a joint stage **cannot say which member did it**. Solo re-run
separates them. ⚠ **All four killer legs sit at `t1b_sign_ok = 1` today**, so all four *can* fire.

## Predictions
| # | prediction (band) | what else would produce this |
|---|---|---|
| P1 | ⛔ **I PREDICT THIS ROW REVERTS.** `eps_g/real_exchange_rate_pct` flips `t1b_sign_ok` **1 → 0** again — today `twin_at_cert_peak = −0.000752` against cert **−0.127553**, sign-correct at **0.6 %** of certified, i.e. one small push from crossing | a leg surviving on 0.6 % of the certified magnitude is not a leg that has been fixed; if it does **not** flip, the twelve rows landed since 2026-09-04 changed something and that is the informative surprise |
| P2 | ⭐⭐⭐ **THE ATTRIBUTION, AND THE POINT OF THE ROW** — the three §1.-324 killers (`eps_pop_bar/RER`, `eps_ustar/RER`, `eps_ustar/exports_pct`) do **NOT** flip under 3.1 alone | M10 (§1.-358) attributes `eps_pop_bar`'s RER flip to the **PRICES half of the rlong term** — 3.3's object, which 3.1 does not touch. If they flip anyway, **3.1 alone is the cause** and M10's split does not carry to this question |
| P3 | ⭐ the 10y lands at **+0.2058 pp @Q2** against certified **+0.2062** (±0.01), and `eps_i/RER` at **78.5 %** of certified (±10 pp) — both re-measured at §1.-324 | these are the stage's *payload*; if they moved, the twelve intervening rows changed the object and the comparison to §1.-324 is void |
| P4 | ⚠ **`FX_Q1_POS_PIN` BREACHES** — this lands a **lagged** 10y and the pin was set on the contemporaneous one. Under **§5(2)/R17** that is an **ADJUDICATED RE-PIN**, written with its reason, **only if the row otherwise lands**; on a REVERT nothing is re-pinned | ⛔ §5(5): no wall is widened to make a stage pass. R17's arithmetic — a ratchet pinned on a contemporaneous-10y Q1 cannot be met by a lagged-10y stage — is the licence, and it is *conditional on landing* |
| P5 | clause 1 (PF/gate walls), clause 2 (Check Z count printed at both ends), clause 4 (controls), clause 5 — all **MEASURED**, not asserted | a battery row reports every clause |

## VERDICT — 2026-09-07 (L54A; evidence archived at `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/L54A_evidence/`)
| # | MET? | evidence |
|---|---|---|
| P1 | ⛔ **MET — THE ROW REVERTS, ON §1.-306's NUMBER TO FIVE DECIMALS** | `eps_g/real_exchange_rate_pct` `t1b_sign_ok` **1 → 0**, label `INVERTED`, `twin_at_cert_peak` −0.000752 → **+0.00504448** against cert −0.127553; §1.-306 measured **+0.00504458**, twelve landed rows earlier |
| P2 | ⭐⭐⭐ **MET — AND THIS IS THE ROW'S PAYLOAD** | none of the three §1.-324 killers flips: `eps_pop_bar/RER` **1 → 1** (0.026011 → 0.016031), `eps_ustar/RER` **1 → 1** (0.026623 → 0.017437), `eps_ustar/exports_pct` **1 → 1** (0.035158 → 0.034695) |
| P3 | ⭐ **HALF MET, HALF BADLY MISSED — the informative miss** | 10y **+0.2058**, INSIDE both bands, `AU_PV_I` +0.206162 at lag 1 — exactly as predicted. But `eps_i/RER` is **−0.048703 @Q7 = 3.7 %** of cert −1.320225, where the joint stage gave **78.5 %** |
| P4 | ⚠ **BREACHED IN BOTH REGIMES; NOTHING RE-PINNED** | R0 `irf_s(1) = +2.361594e-08`, PF `fx(1) = −2.613352e-04`, both against a pinned ≈ −4.12e-02 ⇒ `fx_ok = false` twice. P4's condition — *only if the row otherwise lands* — is **not met** |
| P5 | **MEASURED** | clause 1: PILOT ALL PASS, BGP 0.013/0.022/0.020 WALLS PASS, PF PHASE-2 PASS, **`fx_ok` FALSE (R0 and PF)**. clause 2: **TOTALGAP 103 → 106**, **INSIDE 22 → 19**. clause 4: `rb3a_probe` **ABORTED** (settle 4) |

**Clause line:** clause 1 **TRIPPED** (`fx_ok` false, R0 and PF) · clause 2 **TRIPPED** (TOTALGAP +3, INSIDE −3) · clause 3 **TRIPPED** (3(b), `eps_g/RER`) · clause 4 see settle 4 · clause 5 not engaged.
⚖ **REVERT.** Restored from `snap_3.1/` by **file copy** (§6.10); the five source files are byte-identical
to HEAD and the tree was re-battered as **L54R**, which puts every wall back: PILOT **ALL PASS**, BGP
0.013/0.022/0.020 **WALLS PASS**, `FX_Q1_POS_PIN` **HOLDS** (R0) and RE-PIN-candidate-shrunk (PF),
**TOTALGAP 103/103**, **INSIDE 22/22**, Check Z **41**, clause 3 **PASS vs HEAD**, and `rb3a_probe`
**PASS through K6** again — settle 4's mutual exclusivity, confirmed from the other side.
Pins: **none moved.** **Settles:**
1. ⛔⭐⭐⭐ **THE NON-FLIP IS NOT EVIDENCE AGAINST 3.1, BECAUSE 3.1 MUTED THE CHANNEL THOSE LEGS RIDE
   ON.** All three §1.-324 killers stay sign-correct here — but they are **RER/RER/exports** legs, and `eps_i/RER` under 3.1 solo is **3.7 %** of certified against **9.7 % at HEAD** (−0.048704 vs
   −0.128104) and 78.5 % joint. **3.1 alone suppresses that channel ~2.6× BELOW baseline**, so "they did not flip in the arm where the channel carrying them was muted" is exactly what a *necessary
   conjunct* would also produce. ⛔ **The licensed claim is only: 3.1 alone is NOT SUFFICIENT.** Whether 3.1 is a **required conjunct** is **untested** and needs the 3.3-solo (or 3.3+1.3) arm.
   ⚠ And M10 does **not** cover two of the three: §1.-358 attributes the PRICES half on `eps_pop_bar` and **attributes nothing on `eps_ustar`**, which owns two of the killers. **A conjunction is not a
   property of either conjunct** (§6.3, §1.-355) — and my first draft of this settle asserted the exclusion anyway, from the same single arm settle 2 hedges. **The verifier caught it.**
2. ⭐⭐⭐ **AND 3.1's PAYLOAD IS NOT DELIVERED BY 3.1.** The 10y re-points **exactly** as advertised
   (+0.2058, INSIDE both bands, `AU_PV_I` +0.206162 at lag 1) — and `eps_i/RER` collapses to **3.7 %** of certified where the joint stage reported **78.5 %**. ⛔ **One thing varied against a THREE-thing
   stage does not identify which member supplies the other ≈ 75 pp**, and naming `alpha_s_rlong` would be the same unlicensed step. Licensed: **re-pointing the 10y is not by itself the FX transmission**,
   so the joint stage's gain is **owed elsewhere in that stage** — 3.2/3.3/1.3, in that order.
3. ⛔ **THE KILL IS DETERMINISTIC AND UNTOUCHED BY TWELVE ROWS** — today **+0.00504448** against §1.-306's **+0.00504458**, the same to **five** decimals (my first draft said six). Nothing landed since 2026-09-04 moves this leg, so "re-run it later and see" is **answered NO** — a re-land needs the `eps_g` policy-rate sign object (3.6's), which the ledger
   already names and which this row's re-land condition (b) records as *owned, not resolved*.
4. ⛔⭐⭐ **`rb3a_probe` ABORTED, AND IT IS A STRUCTURAL FINDING RATHER THAN A DEFECT.**
   `build_joint_mce:192` anchors R-B3(a)'s rewrite on the **perceived-law** `AU_I10Y_GAP = au_i10y_i0*AU_I_GAP + au_i10y_i1*AU_I_GAP(-1) + res_AU_I10Y` — the equation **3.1 retires**. So
   **3.1 and R-B3(a) are mutually exclusive as written**: both target the same line. ⭐ It also means 4b-M2's ruling (`FIN_DEFAULT` stays `false`) is what keeps the battery runnable while a 3.1-style
   stage is on the tree — an unforeseen consequence of that ruling, recorded here.
5. ⚠ **R17 IS NOT SPENT.** §5(2) licenses an adjudicated re-pin because *a ratchet pinned on the contemporaneous-10y Q1 cannot be met by a lagged-10y stage* — which is exactly what happened
   (a PV over lagged states has no Q1 response, so the Q1 FX channel is absent, not shrunk). But the row reverts on three other clauses, so **no pin moved and the licence is unused**.
6. ⭐ **REVERT #1 OF THE RE-ARMED THREE** (§5(1)); Phase 3 stays un-parked. **Reversal:** none needed — nothing landed. **Next:** `3.2`, then `3.3`.
