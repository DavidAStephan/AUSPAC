# PREREG — **LADDER ROW 2.4a: PHASE F, PRODUCTION's EXPORT-DEFLATOR FAMILY (`p_X_star_level`, `p_X_level`, `pi_x`), THREE EQUATIONS IN `prices.mod` [X], INERT BY DESIGN. T14 (THE NON-CREDIT `uc_k` TERMS) IS ROW 2.4b, A LIVE CHANGE WITH ITS OWN PREREG.**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: a746fa05 (row 2.3b landed, §1.-295, tree CLEAN and PUSHED) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-03 -->
<!-- twin BEFORE (battery L23D): endo 362 (aux 66) | exo 121 | param 724 | mod_sha1 81155eb550a6 | coverage 149/377 -->
<!-- BEFORE snapshot: equivalence_legs_BEFORE_2_4A.csv + biphasic_legs_BEFORE_2_4A.csv (copied after L23D, before any edit) -->
<!-- PRE-STAGE FILES: snapshot_pre_2_4A/ (prices.m, prices.mod at the L23D state), copied immediately before apply_2_4a.py runs -->

## §0 WHAT AND WHY — the split, and the fact it rests on
SYNTHESIS §7.3 row 2.4 names PHASE F (the trade-price family) AND T14 (`AU_RKB_GAP` carries only the 10y; production's `uc_k`
also carries `100·delta_k`, `rp_k`, `cg_k`, `alpha_CIT·tau_CIT_gap`). These are different kinds of stage: PHASE F is three
equations whose only production readers are the nominal overlay's reporting identities (`share_x_nom` :2567, `ln_XN` :2910 —
neither in the twin), so it is INERT BY DESIGN like rows 2.3a and STEP 1; T14 puts new terms into the business-investment
user cost and moves legs. ⇒ **2.4a (this prereg) lands PHASE F; 2.4b lands T14 under its own prereg with the PF margin as clause 1.**

Read from the source (2026-09-03): production's three equations (`au_pac.mod:3075/3078/3081`) read `pQ_level_nm`,
`pQ_level_nm_cyc`, `p_oil_aud_level`, `piQ`, `pibar_au` and five coefficients (`w_px_va` 0.32, `rho_px` 0.0379, `alpha_px` 0.593,
`b_sr_px` 0.5565, `b_ECM_px` 0.0347, all via `model_facts`). **Every input exists in the twin**: `AU_P_QNM_L` and `AU_PQ_NM_CYC` (the
ruled DFD-IPD substitutes, prices.mod [A2]), `AU_P_OIL_AUD_L` (STAGE 2's [E0], `= AU_P_OIL_USD_L + AU_E_L`), `100·dlog(AU_PQ_NM)`
(the STEP 1 `piQ` substitution), `AU_PIBAR`. The star's shape is the FOOD star's exactly (`fdstar = pqnml + omega·(oilaud − pqcyc)`,
EF-C2b), so the history idiom is proven. The driver's PHASE F note ("should be cheap") is confirmed by the inventory's blocker
column: `p_X_star_level` UPSTREAM-SUBST (both substitutes ruled), `p_X_level`/`pi_x` UPSTREAM only.

## §1 WHAT IS BUILT — `apply_2_4a.py`, two files (dry run 2026-09-03: every anchor exactly once)
`prices.mod`: `var` AU_PI_X, AU_P_X_L, AU_P_X_STAR_L; `varexo` res_AU_PI_X (identically zero — the res_AU_PI_IH idiom); five
parameters (placeholders, READ in `.m`); the [X] block after [IH] with the substitutions NAMED in the source. `prices.m`: the
history after the oil-in-AUD level and its controls (above every estimation call), the [IH] recursion term for term with the
oil-change leg and its lag in the mask; controls C1–C7; the report section; the three names in the cherrypick list (RULE 15).

## §2 PREDICTIONS
| # | prediction | kill / action |
|---|---|---|
| **P1** | `endo 362 → 365 (aux 66) \| exo 121 → 122 \| param 724 → 729`; `mod_sha1` changes | a different triple ⇒ Check S first |
| **P2** | **0 of 145 legs move** (`diff_legs.py` vs BEFORE_2_4A) — read WITH P1 and Check S (§8.1/§8.9: "0 legs" is evidence only once the triple says the equations are IN) | > 0 legs ⇒ the family is READ by something; STOP and find the reader |
| **P3** | PILOT ALL PASS; BGP walls unchanged; PF: every `pf_termpe` line BYTE-IDENTICAL to L23D's (`AU_PQ_NM` own 1.5219e-2, `AU_IH` gap-drift 0.165) — an inert family cannot move the no-shock path | a moved line ⇒ not inert ⇒ STOP |
| **P4** | coverage 149 → **150** (`def_p_X_level` PORT; `pi_x` PARTIAL on the piQ substitution; `p_X_star_level` SUBST) — the row-by-row rule, not a summary | 149 or 151 ⇒ re-read the pin rows before believing either |
| **P5** | C3: the X ECM gap exactly 0 at launch and moving; C4 the ECM bites; C7 all three move; C2 laws to 1e-12 | any ⇒ STOP |
| **P6** | Check H PASS on the three (residual-free, generated); Check S PASS; Check T may fire on the [X] comments naming reporting identities (adjudicate); Check C's inventory regeneration adds three rows; Check U on the RDP triple (update) | — |

## §3 CONTROLS
C1 five coefficients to 1e-12, the VA weight interior, the anchor weight positive; C2 three laws over the whole evaluable range; C3
ECM gap 0 at launch and moving; C4 the ECM leg bites; C5 Check D substring sweep both directions; C6 RULE 15 (names in the `.mod`
and the cherrypick list); C7 all three move. Post-battery: C8 the three names compiled into `consumption_joint.mod` (grep), C9
`diff_legs.py` 0 of 145 with P1 holding.

## §4 KILL CLAUSES — WRITTEN BEFORE THE BATTERY
1. `PILOT GATE` not ALL PASS / any BGP wall / a PF wall set regresses or any PF exhibit ABORTS ⇒ **REVERT** (restore the two files
   from `snapshot_pre_2_4A/`, full restore battery). A K0 kill from R-B3(a) is the per-vintage archive, not a kill.
2. Check **Z** grows **unadjudicated** ⇒ **REVERT**.
3. ⛔ **Any leg SIGN-FLIPS AWAY from its certificate ⇒ REVERT** (none can under P2), with these pre-registered qualifications:
   - ⚖ **R8 (§1.-288):** a sign flip on a leg listed in the **R8 block** of `dd_twin/aux/equivalence_pin.txt` — a leg whose certified channel the twin does not carry, with "SIGN NOT LICENSED" in its own note and a twin response under 5 % of certified in every state measured — is scored **SIGN-NOT-LICENSED** and is **NOT a clause-3 kill** until the block that carries the channel lands; the leg stays an **OPEN DEFECT in Check Z** with a true note carrying the flip's numbers (the exemption is from clause 3 of a prereg, not from the ratchet), and adding a leg to that block takes a **register entry**, never a pin edit. Today the block holds one leg, `eps_pibar_au/real_exchange_rate_pct` (certified +0.9186 @Q16 through `alpha_s_uip·pv_i_uip`; twin ±0.01 in every state measured), carried as **Phase 3's acceptance test** beside row 1.3's five legs (§1.-280(3)), where its sign IS licensed and a wrong sign kills.
   - **(b)** a flip `biphasic_legs.csv` labels `T1:LOBE-ORDER` with `t1b_sign_ok = 1` is pinned OPEN as a lobe-order switch, not a kill; `T1:INVERTED` kills.
4. Any control fails ⇒ **STOP**.
5. Check **H** disagrees with any residual-free identity this touches ⇒ fix the construction.

Battery **`L24A`**; on green: `refresh_before.sh L24A`, coverage/pins/RDP, closing pass **`L24B`**. Ledger row 2.4 → IN-PROGRESS (2.4a
LANDED, 2.4b OPEN) with the register entry in the same commit.
