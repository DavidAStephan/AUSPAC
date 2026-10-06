# PREREG — **LADDER ROW 2.2 (T7, STAGE 3b), THIRD LANDING: ON TOP OF ROW 2.1 AND ROW 2.3a, UNDER THE OWN-RATE TERMINAL CLASSIFIER (ROW 4b-M5, §1.-293). THE TWIN's CPI BECOMES PRODUCTION's HEADLINE `pi_au`. ONE COMMAND: `apply_2_2R.py`, ANCHORS RE-VERIFIED BY DRY RUN ON THE POST-2.3a FILES.**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: (row 4b-M5 landed, §1.-293, battery M5B) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-03 -->
<!-- twin BEFORE (battery M5B/M5C = L23B's model): endo 362 (aux 66) | exo 121 | param 723 | mod_sha1 e24c88a3244f | coverage 149/377 -->
<!-- BEFORE snapshot: equivalence_legs_BEFORE_2_2RR.csv + biphasic_legs_BEFORE_2_2RR.csv (copied after M5C, before the edit) -->
<!-- PRE-STAGE FILES: snapshot_pre_2_2RR/ (prices.m, prices.mod, shock_legs.m at the M5C state), copied immediately before apply_2_2R.py runs -->

## §0 WHAT AND WHY — the same stage, its blocker removed
§1.-290 built this stage on top of row 2.1 and REVERTED ON CLAUSE 1: the stage's own legs were INSIDE the certificate
(`eps_tot_perm/cpi_inflation_qtr_pp` +0.1979 @Q1 vs +0.1965; `eps_s/cpi_inflation_qtr_pp` −0.5860 vs −0.5816; TOTALGAP
109, INSIDE 16) but the PF half ABORTED at `pf_termpe/pf_bgp_drift`: the price host's terminal drift 1.518e-2 sat near
NEITHER typed rate. Row 4b-M5 (§1.-292/-293) then measured that the drift is the joint model's on the shipped baseline
(0 % of it is the terminal pin) and that a typed rate is not the model's own sustained moment; `pf_termpe` now pins each
host to its own trend half's drift and refuses only when the gap half drifts or the trend half's drift is not sustained.
**This landing is the in-vivo negative control 4b-M5 pre-registered (B-C3): the L22B drift must classify `-> OWN`, or 4b-M5
is falsified and both stages revert.**

## §1 WHAT IS BUILT — `apply_2_2R.py`, three files, unchanged from §1.-290
`prices.mod` `[name='AU_CPI']` → `diff(log(AU_PQ)) = AU_PI_AU/100 + res_AU_PQ_C`, old RHS kept `[superseded]`; `prices.m` AG-C9
INVERTS (3b-C1), PQ1 refits `rhs_c = AU_PI_AU/100` (3b-C2), the stale P4 comparator restated; `shock_legs.m` shadow comment
restated. The script asserts every anchor occurs exactly once before writing; a DRY RUN on the post-2.3a files (save
disabled) found all four exactly once (2026-09-03 13:30). No new names; no cherrypick exposure (3b-C3 greps the compiled joint line).

## §2 PREDICTIONS — the §1.-290 OUTCOME numbers are the bands
| # | prediction | kill / action |
|---|---|---|
| **3bRR-P1** | `endo 362 (aux 66) \| exo 121 \| param 723` UNCHANGED; `mod_sha1` changes (was 729b657e733d on the 358-endo state; a new hash here) | a different triple ⇒ Check S first |
| **3bRR-P2** | 3b-C3: the compiled joint `AU_CPI` reads `AU_PI_AU/100` | fails ⇒ STOP |
| **3bRR-P3** | ~133 of 145 legs move; every CPI leg among them; `0 legs` is a FAILURE | — |
| **3bRR-P4** | PILOT ALL PASS; BGP walls 0.013/0.022/0.020; **the PF half runs to completion: phase-0/2 PASS, `pf_termpe: AU_PQ_NM` `-> OWN` at gObs ≈ 1.52e-2 [AU_PQ_O], gap-drift < 0.10 of the wall, spread < 0.10; `pf_monetary_irf`, `pf_e2_e3`, `pf_gates_twin` write fresh tokens; R-B3(a) runs to K6 (a K0 kill is the per-vintage archive, refreshed after landing)** | any PF ABORT ⇒ **clause 1, REVERT** — and 4b-M5 is FALSIFIED (its B-C3), both revert |
| **3bRR-P5** ⭐ | `eps_tot_perm/cpi_inflation_qtr_pp` ≈ **+0.198 @Q1** (cert +0.1965 @Q1), band [+0.15, +0.25] @Q1, INSIDE; `_yy` ≈ +0.256 @Q3 (cert +0.2346 @Q2), NEAR | NEGATIVE at impact ⇒ the components do not reach the aggregate; investigate first |
| **3bRR-P6** | `eps_s/cpi_inflation_qtr_pp` ≈ **−0.586 @Q1** (cert −0.5816 @Q1), band [−0.65, −0.52], INSIDE; `_yy` ≈ −0.770 @Q2 (cert −0.9043 @Q3) | — |
| **3bRR-P7** | TOTALGAP **≈ 109** (112 → 109 ± 2), INSIDE **≈ 16** (13 → 16 ± 1); both re-pinned | INSIDE falls or TOTALGAP rises ⇒ clause 2 unless attributed |
| **3bRR-P8** | the R8 leg `eps_pibar_au/real_exchange_rate_pct` stays inverted (~−0.012), SCORED under R8, its pin note updated | — |
| **3bRR-P9** | `eps_tot_perm/dwelling_investment_pct` −0.068 → **≈ +0.25 at Q4** (cert −0.4769 at Q8), `T1:LOBE-ORDER`, `t1b_sign_ok 1`, lobe ratio ≈ 0.33 — the twin still ≈ −0.08 at the certified peak quarter. **Not a kill under clause 3(b) as written**; DISCLOSED in the pin with a true note: row 1.4's dwelling-target FORM question arriving through the headline CPI's effect on `AU_UC_H_GAP`, and the leg row 2.3b must be judged with | `T1:INVERTED` ⇒ kills |
| **3bRR-P10** | `eps_s/policy_rate_{ann,qtr}`: the recurring 0.98-ratio lobe-order switch may recur (`T1:LOBE-ORDER`, `t1b_sign_ok 1`) — pinned OPEN, not a kill | `T1:INVERTED` ⇒ kills |
| **3bRR-P11** | the `eps_tot_perm/cpi_inflation_{qtr,yy}` OBJECT-MISMATCH rows (pinned OPEN at row 2.1) are RE-ADJUDICATED on the headline; coverage unchanged at 149 (`pi_c` stays PARTIAL) | Z grows unadjudicated ⇒ clause 2 |

## §3 CONTROLS
3b-C1 (AG-C9′ in-block, can fail either way), 3b-C2 (PQ1-F to 1e-12), 3b-C3 (compiled line grep), 3b-C4 (`diff_legs.py` vs
BEFORE_2_2RR with `biphasic_legs.csv`), 3b-C5 (AG-C3/AG-C4 still PASS), 3bR-C6 (anchors exactly once, asserted by the script),
**3bRR-C7** the `pf_termpe: AU_PQ_NM` line in `2_2RR`'s `_pf.log` reads `-> OWN` with gObs within 2e-3 of L22B's 1.518e-2
(the same drift the typed classifier refused — 4b-M5's in-vivo negative control, B-C3), and the typed control line B-C2 in the
phase-2 report reports that classifier REFUSING on this path (its own verdict, reported not used).

## §4 KILL CLAUSES — WRITTEN BEFORE THE BATTERY
1. `PILOT GATE` not ALL PASS / any BGP wall / **a PF wall set regresses or any PF exhibit or R-B3(a) ABORTS (a K0 kill on the per-vintage archive excepted)** ⇒ **REVERT** (full restore battery from `snapshot_pre_2_2RR/`). A PF ABORT is a clause-1 revert, not a diagnosis to argue past (driver §1.1).
2. Check **Z** grows **unadjudicated**, or TOTALGAP/INSIDE worsens **and** is unattributable ⇒ **REVERT**.
3. ⛔ **Any leg SIGN-FLIPS AWAY from its certificate ⇒ REVERT**, with these pre-registered qualifications:
   - ⚖ **R8 (§1.-288):** a sign flip on a leg listed in the **R8 block** of `dd_twin/aux/equivalence_pin.txt` — a leg whose certified channel the twin does not carry, with "SIGN NOT LICENSED" in its own note and a twin response under 5 % of certified in every state measured — is scored **SIGN-NOT-LICENSED** and is **NOT a clause-3 kill** until the block that carries the channel lands; the leg stays an **OPEN DEFECT in Check Z** with a true note carrying the flip's numbers (the exemption is from clause 3 of a prereg, not from the ratchet), and adding a leg to that block takes a **register entry**, never a pin edit. Today the block holds one leg, `eps_pibar_au/real_exchange_rate_pct` (certified +0.9186 @Q16 through `alpha_s_uip·pv_i_uip`; twin ±0.01 in every state measured), carried as **Phase 3's acceptance test** beside row 1.3's five legs (§1.-280(3)), where its sign IS licensed and a wrong sign kills.
   - **(b)** a flip `biphasic_legs.csv` labels `T1:LOBE-ORDER` with `t1b_sign_ok = 1` is pinned OPEN as a lobe-order switch, not a kill; `T1:INVERTED` kills. **No core-object qualification**: the CPI legs are judged on the certified HEADLINE directly, which is the point of the stage.
4. Any control fails ⇒ **STOP**.
5. Check **H** disagrees with any residual-free identity this touches (it touches none) ⇒ fix the construction.

Battery **`L22D`**; on green: `refresh_before.sh L22D`, pins (Z rows re-adjudicated on the headline; the dwelling disclosure written
without `@Q` in the note), RDP/Check U numbers, closing pass **`L22E`**. Ledger row 2.2 → LANDED at `L22D` with the register entry in
the same commit.
