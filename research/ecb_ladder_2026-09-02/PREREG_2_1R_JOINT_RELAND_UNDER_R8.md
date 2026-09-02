# PREREG — **LADDER ROW 2.1, RE-LANDED UNDER RULING R8: THE ARCHIVED JOINT BUILD (T5 `AU_PI_M` COMPOSITE IN `imports.mod` + THE `theta_rer` FOLD), LIFTED BYTE-FOR-BYTE FROM `archive_row21_joint_L21B/`. NOTHING IS RE-DERIVED.**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: a5154ca4 (clean; R8 ruled at §1.-288) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-03 -->
<!-- twin BEFORE (battery L22R, 0 aborts): endo 357 (aux 67) | exo 121 | param 715 | mod_sha1 e3072754ea41 | coverage 146/377 -->
<!-- BEFORE snapshot: equivalence_legs_BEFORE_2_1R.csv + biphasic_legs_BEFORE_2_1R.csv (copied 2026-09-03 before any edit; value-identical to equivalence_legs_BEFORE_2_1.csv, diff_legs 0 moved) -->
<!-- PRE-STAGE FILES: snapshot_pre_2_1R/ (the four block sources and four pins at HEAD a5154ca4) -->

## §0 WHAT AND WHY
This is §1.-285's build, unchanged. It was built cleanly on 2026-09-03 (battery `L21B`: every wall and control passed,
frozen belief-core set EMPTY, coverage 147, TOTALGAP 113 → 112, INSIDE 12 → 13, the standing `eps_pibar_au/policy_rate`
sign miss CLOSED) and reverted on clause 3 by ONE leg, `eps_pibar_au/real_exchange_rate_pct`, +0.0086 @Q42 → −0.0105 @Q23
against +0.9186 @Q16. **Ruling R8 (§1.-288) now scores that flip SIGN-NOT-LICENSED** — the leg's certified channel
(`alpha_s_uip·pv_i_uip`) is Phase 3's and the twin's ±0.01 is a residual — so the archived build lands as measured.
The lift is `PREREG_2_1_PI_M_THETA_RER_JOINT.md` §1 (every edit) and `archive_row21_joint_L21B/` (every file).

## §1 WHAT IS BUILT — COPIED, NOT RE-TYPED
The eight archived files are copied over the live ones: `blocks/imports.m`, `blocks/imports.mod`, `blocks/prices.m`,
`blocks/prices.mod`, `aux/coverage_map_pin.txt`, `aux/frozen_states_pin.txt`, `aux/twin_claims_pin.txt`,
`aux/unit_bridges_pin.txt`. The diff of each against the pre-stage snapshot was READ IN FULL before the copy and contains
only the stage's own edits (the composite in imports.mod/.m with C2-C1/C2/C5/C6/C9; the §1.-266(11) reorder in prices.m
with C2-C8 and the moved pib/pibl recursion; the [RER] fold with CR-1..CR-4; the pins' pi_m PORT row, AU_PI_M retired
from Check F, two SUPERSEDED claim rows, three Check BR rows). One further edit that is NOT in the archive: the
`consumption.mod` comment §1.-285(6) says Check T fires on ("AU_PI_M is a varexo") is restated `[superseded]` so the
guard reads a true sentence rather than a pin.

## §2 PREDICTIONS
| # | prediction | kill / action |
|---|---|---|
| **R-P1** | `endo 358 (aux 66) \| exo 120 \| param 718`, **`mod_sha1 0827f5120a5a`** — the archive's exact triple AND hash (a byte-identical lift reproduces the hash) | a different hash ⇒ the copy is not the archive; STOP and diff |
| **R-P2** | ⭐⭐ **REPRODUCIBILITY CONTROL:** `diff_legs.py equivalence_legs_AFTER_2_1_JOINT_L21B.csv <new>` reports **0 legs moved** (same sources, same data, deterministic) | any leg moved ⇒ the build is not L21B's; STOP |
| **R-P3** | vs BEFORE_2_1R: **133 of 145 legs move**; the eight sign flips of §1.-285(3) recur exactly: seven TOWARD (`eps_pibar_au/policy_rate_{ann,qtr}`, `eps_s/policy_rate_{ann,qtr}`, `eps_tot_perm/dwelling_investment_pct`, `eps_tot_perm/cpi_inflation_{qtr,yy}` on the CORE reading) and ONE AWAY — the R8 leg, `T1:INVERTED` | a NINTH flip, or a different away-flip ⇒ clause 3 |
| **R-P4** | `PILOT ALL PASS` (WALL 1 ~6.5e-08); BGP walls 0.013/0.022/0.020; PF phase-0/2 PASS, `pf_e2_e3` ALL WALLS PASS | any wall ⇒ REVERT (clause 1) |
| **R-P5** | coverage **147**; Check F PASS with the frozen set EMPTY; Check S PASS; Check C PASS | — |
| **R-P6** | TOTALGAP **112**, INSIDE **13**; Z 43 → **44** (the R8 leg enters DEFECT; its pin row is already written; `eps_tot_perm/cpi_inflation_qtr_pp` enters DEFECT on the headline object and gets a row; `eps_tot_perm/dwelling_investment_pct` leaves DEFECT and its row is retired) | Z grows UNADJUDICATED ⇒ clause 2 |
| **R-P7** | Check Q: the stale notes of §1.-285 (11 hard-stale at L21B) are re-adjudicated with true numbers in the same commit; Check T fires on `consumption.mod:626` unless restated (it is restated); Check U on the RDP triple (updated); `RB3A KILL at K0` = the per-vintage archive, refreshed by `refresh_before.sh` before the closing pass | each adjudicated in its pin with a reason |

## §3 CONTROLS
- **C2-C1, C2-C2, C2-C5, C2-C6, C2-C8, C2-C9, A-C2′, CR-1..CR-4** — all in the archived sources (PREREG_2_1 §3), each traced there.
- **R-C1** the hash equality of R-P1 (two independently produced strings).
- **R-C2** the reproducibility diff of R-P2 (an instrument that can be seen to fail: one changed coefficient moves ~130 legs).
- **R-C3** `diff -r` of the eight copied files against the archive = empty, taken AFTER the battery (nothing in the battery rewrites a source).

## §4 KILL CLAUSES — PREREG_2_1 §4 with clause 3 as R8 requires, WRITTEN BEFORE THE BATTERY
1. `PILOT GATE` not ALL PASS / any BGP wall / a PF wall set regresses ⇒ **REVERT** (full restore battery from `snapshot_pre_2_1R/`, never a checkout).
2. Check **Z** grows **unadjudicated**, or TOTALGAP/INSIDE worsens **and** is unattributable ⇒ **REVERT**.
3. ⛔ **Any leg SIGN-FLIPS AWAY from its certificate ⇒ REVERT**, with these pre-registered qualifications:
   - ⚖ **R8 (§1.-288):** a sign flip on a leg listed in the **R8 block** of `dd_twin/aux/equivalence_pin.txt` — a leg whose certified channel the twin does not carry, with "SIGN NOT LICENSED" in its own note and a twin response under 5 % of certified in every state measured — is scored **SIGN-NOT-LICENSED** and is **NOT a clause-3 kill** until the block that carries the channel lands; the leg stays an **OPEN DEFECT in Check Z** with a true note carrying the flip's numbers (the exemption is from clause 3 of a prereg, not from the ratchet), and adding a leg to that block takes a **register entry**, never a pin edit. Today the block holds one leg, `eps_pibar_au/real_exchange_rate_pct` (certified +0.9186 @Q16 through `alpha_s_uip·pv_i_uip`; twin ±0.01 in every state measured), carried as **Phase 3's acceptance test** beside row 1.3's five legs (§1.-280(3)), where its sign IS licensed and a wrong sign kills.
   - **(a)** the `eps_tot_perm` ToT→CPI legs are judged on the CORE object (the `AU_PI_C` shadow against production's `pi_c` −0.0610 @Q1, y/y −0.2026), as PREREG_2_1 §4(3a) pre-registered and SYNTHESIS §7.3 row 2.1 instructs, until row 2.2 lands. `eps_tot_perm` ONLY.
   - **(b)** a flip `biphasic_legs.csv` labels `T1:LOBE-ORDER` with `t1b_sign_ok = 1` is pinned OPEN as a lobe-order switch, not a kill; `T1:INVERTED` kills (§1.-286's lesson).
   Everything else is clause 3 verbatim, not adjudicable past.
4. Any control fails ⇒ **STOP**.
5. Check **H** disagrees with `AU_PI_M`'s or `AU_RER_PQ_GAP`'s joint equation ⇒ fix the construction.

Battery **`L21D`**; on green: `refresh_before.sh L21D`, pins adjudicated, RDP triple updated, closing pass **`L21E`**. Ledger row 2.1 → LANDED at `L21E` with the register entry in the same commit.

---

# OUTCOME — **LANDED.** Battery `L21D` (0 aborts), closing pass `L21E`. Register §1.-289.

- **R-P1 EXACT:** `endo 358 (aux 66) | exo 120 | param 718 | mod_sha1 0827f5120a5a`.
- **R-P2 (reproducibility): 0 of 145 legs moved against `equivalence_legs_AFTER_2_1_JOINT_L21B.csv` — IDENTICAL.** R-C3: every copied file byte-identical to the archive before and after the battery.
- **R-P3:** 133 of 145 legs moved vs BEFORE_2_1R; the same eight flips, seven TOWARD, one AWAY = the R8 leg (`T1:INVERTED`, lobe +0.0042 present) — SCORED under R8, not a kill. No other away-flip.
- **R-P4/P5/P6:** PILOT ALL PASS (WALL 1 6.488e-08); BGP 0.013/0.022/0.020; PF PASS; coverage 147; F PASS, frozen set EMPTY; S PASS; TOTALGAP 112 / INSIDE 13 (re-pinned); Z 43 → 44 with the new `eps_tot_perm/cpi_inflation_qtr_pp` OBJECT-MISMATCH row and the `eps_tot_perm/dwelling` row retired.
- **R-P7:** Check T fired on FOUR candidates (the restated `consumption.mod` note itself, as a `[superseded]` quotation; the C2-C6 assert message; the prices.m report quotation; a prices.mod comment) — adjudicated in `twin_claims_pin.txt`; Check Q 12 hard-stale → 0 after rewriting with live numbers; Check U 16 stale → PASS after the RDP/README updates; `RB3A K0` refreshed by `refresh_before.sh L21D`.
- Check C printed FAIL (1) inside the battery's sweep and PASS on re-run: its one-time inventory regeneration (the `pi_m` row), the documented behaviour (§1.-272(6)).
