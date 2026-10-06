# PREREG — **LADDER ROW 2.2 (T7, STAGE 3b) RE-LANDED UNDER RULING R8, ON TOP OF ROW 2.1: THE TWIN's CPI BECOMES PRODUCTION's HEADLINE `pi_au`. ONE LINE, LIFTED FROM `apply_2_2.py` / `archive_row22_3b_L22A/`.**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: (row 2.1 landed, §1.-289) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-03 -->
<!-- twin BEFORE (battery L21D/L21E): endo 358 (aux 66) | exo 120 | param 718 | mod_sha1 0827f5120a5a | coverage 147/377 -->
<!-- BEFORE snapshot: equivalence_legs_BEFORE_2_2R.csv + biphasic_legs_BEFORE_2_2R.csv (copied after L21E, before any edit) -->
<!-- PRE-STAGE FILES: snapshot_pre_2_2R/ (prices.m, prices.mod, shock_legs.m at the row 2.1 landed state) -->

## §0 WHAT AND WHY
§1.-287's stage, unchanged in substance: `diff(log(AU_PQ)) = AU_PI_AU/100 + res_AU_PQ_C` (driver §3.2a; SYNTHESIS §7.3 row 2.2).
It was built cleanly on the ROW 1.7 state (battery `L22A`: `eps_tot_perm/cpi_inflation_qtr_pp` +0.0100 @Q12 → +0.2317 @Q1 against
+0.1965 @Q1; `eps_s/cpi` −0.0577 @Q10 → −0.2997 @Q1 against −0.5816 @Q1) and reverted on the R8 leg. **R8 (§1.-288) now scores that flip.**
⚠ **This landing is NOT byte-for-byte the L22A archive**, because row 2.1 landed first (§1.-289): the CPI's 21.62 % import leg now
reads the LIVE composite, so every CPI-leg number is a NEW measurement, and the archived comment "through the FROZEN AU_PI_M until
T5 lands with Phase 3" is restated `[superseded]` in the edit script (`apply_2_2R.py`). The three anchors were re-verified against
`snapshot_pre_2_2R/` (each found exactly once) before the script ran.

## §1 WHAT IS BUILT — `apply_2_2R.py`, three files
`prices.mod` `[name='AU_CPI']` → the one line, old RHS kept `[superseded]`; `prices.m` AG-C9 INVERTS (3b-C1), PQ1 refits `rhs_c =
AU_PI_AU/100` (3b-C2), the stale P4 comparator restated; `shock_legs.m` shadow comment restated (the shadow is now the CORE beside a
HEADLINE leg). No new names, no cherrypick exposure (3b-C3 greps the compiled joint line).

## §2 PREDICTIONS
| # | prediction | kill / action |
|---|---|---|
| **3bR-P1** | `endo 358 (aux 66) \| exo 120 \| param 718` UNCHANGED (the `AU_PQ(-2)` auxiliary survives through `AU_PIBAR`); `mod_sha1` changes | a different triple ⇒ Check S first |
| **3bR-P2** | 3b-C3: the compiled joint `AU_CPI` reads `AU_PI_AU/100` | fails ⇒ STOP |
| **3bR-P3** | MANY legs move, every CPI leg among them; `0 legs` is a FAILURE | — |
| **3bR-P4** | PILOT ALL PASS; BGP walls; PF walls | any ⇒ REVERT |
| **3bR-P5** | ⭐⭐ `eps_tot_perm/cpi_inflation_qtr_pp` POSITIVE AT IMPACT, band [+0.02, +0.40] @Q1–Q2 (L22A gave +0.2317 @Q1 on the row 1.7 state; the live composite adds a non-energy import leg that on this shock is small — the expectation is the same order) | NEGATIVE at impact ⇒ the components do not reach the aggregate; investigate first |
| **3bR-P6** | `eps_s/cpi_inflation_{qtr,yy}` move TOWARD −0.58 @Q1 / −0.90 @Q3 and stay negative at impact (L22A: −0.2997 @Q1; row 2.1 alone already gave −0.4119 @Q1 through the composite — the two channels ADD) | — |
| **3bR-P7** | the R8 leg stays inverted (~−0.01) — SCORED under R8, its pin note updated | — |
| **3bR-P8** | the `eps_tot_perm/cpi_inflation_{qtr,yy}` OBJECT-MISMATCH rows (pinned OPEN at row 2.1) are RE-ADJUDICATED on the headline: they leave DEFECT or their notes say what remains; coverage unchanged at 147 (`pi_c` stays PARTIAL) | Z grows unadjudicated ⇒ clause 2 |

## §3 CONTROLS
3b-C1 (AG-C9′ in-block, can fail either way), 3b-C2 (PQ1-F to 1e-12), 3b-C3 (compiled line grep), 3b-C4 (`diff_legs.py` vs BEFORE_2_2R with `biphasic_legs.csv`), 3b-C5 (AG-C3/AG-C4 still PASS), **3bR-C6** the three anchors found exactly once each BEFORE the script runs (asserted by the script: `rep()` counts).

## §4 KILL CLAUSES — WRITTEN BEFORE THE BATTERY
1. `PILOT GATE` not ALL PASS / any BGP wall / a PF wall set regresses ⇒ **REVERT** (full restore battery from `snapshot_pre_2_2R/`).
2. Check **Z** grows **unadjudicated**, or TOTALGAP/INSIDE worsens **and** is unattributable ⇒ **REVERT**.
3. ⛔ **Any leg SIGN-FLIPS AWAY from its certificate ⇒ REVERT**, with these pre-registered qualifications:
   - ⚖ **R8 (§1.-288):** a sign flip on a leg listed in the **R8 block** of `dd_twin/aux/equivalence_pin.txt` — a leg whose certified channel the twin does not carry, with "SIGN NOT LICENSED" in its own note and a twin response under 5 % of certified in every state measured — is scored **SIGN-NOT-LICENSED** and is **NOT a clause-3 kill** until the block that carries the channel lands; the leg stays an **OPEN DEFECT in Check Z** with a true note carrying the flip's numbers (the exemption is from clause 3 of a prereg, not from the ratchet), and adding a leg to that block takes a **register entry**, never a pin edit. Today the block holds one leg, `eps_pibar_au/real_exchange_rate_pct` (certified +0.9186 @Q16 through `alpha_s_uip·pv_i_uip`; twin ±0.01 in every state measured), carried as **Phase 3's acceptance test** beside row 1.3's five legs (§1.-280(3)), where its sign IS licensed and a wrong sign kills.
   - **(b)** a flip `biphasic_legs.csv` labels `T1:LOBE-ORDER` with `t1b_sign_ok = 1` is pinned OPEN as a lobe-order switch, not a kill; `T1:INVERTED` kills. **No core-object qualification from this stage on**: the CPI legs are judged on the certified HEADLINE directly, which is the point of the stage.
4. Any control fails ⇒ **STOP**.
5. Check **H** disagrees with any residual-free identity this touches ⇒ fix the construction (it touches none).

Battery **`L22B`**; on green: `refresh_before.sh L22B`, pins, RDP, closing pass **`L22C`**. Ledger row 2.2 → LANDED at `L22B` with the register entry in the same commit.

---

# OUTCOME — **BUILT, MEASURED, REVERTED ON CLAUSE 1.** Battery `L22B` (chain/equivalence 0 aborts; PF BATTERY and RB3A PROBE ABORTED), restore `L22C`. Register §1.-290.

- 3bR-P1 EXACT (`mod_sha1 729b657e733d`); 3bR-P2 PASS (compiled joint line reads `AU_PI_AU/100`); 3bR-P3 133 of 145 moved; PILOT ALL PASS; BGP coherence walls PASS.
- ⭐ 3bR-P5 CONFIRMED and INSIDE: `eps_tot_perm/cpi_inflation_qtr_pp` +0.1979 @Q1 vs +0.1965 @Q1. 3bR-P6 CONFIRMED and INSIDE: `eps_s/cpi_inflation_qtr_pp` −0.5860 @Q1 vs −0.5816 @Q1. TOTALGAP 109, INSIDE 16.
- ⛔ **3bR-P4 FAILED on the PF wall set: `pf_termpe/pf_bgp_drift` refuses to classify `AU_PQ_NM`'s terminal drift (1.518e-2/q; real 5.560e-3, nominal 1.181e-2, wall 0.45·gap).** Every PF exhibit and the R-B3(a) probe abort. Clause 1 ⇒ REVERTED. Parent margins: row 2.1 alone 0.604 of the wall (p 1.27), L22A alone 0.889 (p 1.40).
- Clause 3, read for the record: no sign-licensed `T1:INVERTED` flip. Two `T1:LOBE-ORDER` flips (`eps_s/policy_rate_*`, the recurring 0.98-ratio path) and one large one (`eps_tot_perm/dwelling_investment_pct` +0.2521 @Q4, lobe ratio 0.334, twin still −0.084 at the certified peak quarter) — the latter is row 1.4's dwelling-target FORM question, disclosed.
- Row 2.2 is BLOCKED on row 4b-M5 (T18). The build is archived (`archive_row22R_3b_L22B/`, `equivalence_legs_AFTER_2_2R_L22B.csv`, `biphasic_legs_AFTER_2_2R_L22B.csv`) and `apply_2_2R.py` re-lands it in one command once the instrument carries the price host's own rate.
