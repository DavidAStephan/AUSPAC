<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1: 3f741049191c (UNCHANGED — no model edit) | repo-head: 2fbc2ebc | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-12 -->
# ROW DR3 — THE DELEGATED RULINGS AFTER §1.-396, AND THE RE-ORDER QUESTION MEASURED (row M13)
Tag: DR3P (documentary + a measurement from archived artefacts; no MATLAB, no battery, no `.done`, no `dd_twin/` file edited)
Clauses: dd_twin/aux/STANDING_CLAUSES.md @ 2e6547d5fb1a
Files: research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_M13_evidence/m13_overlap.py, research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_M13_evidence/m13_overlap_output.txt, research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_M13_evidence/scan_head_to_3_8C.txt, research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_M13_evidence/scan_head_to_3_7.txt, research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_M13_evidence/head_biphasic_legs.csv
Snapshot: research/model_build/dd_twin_port/lean/snap_DR3/
## Object
§1.-396 / the memo's §5 filed five items; the principal answered **"implement what you recommend and continue working"**. One of my
own five is FORECLOSED and is withdrawn rather than implemented.
- ⛔ **WITHDRAWN, NOT TAKEN — my §5 item 2 (the argmax rule) IS R14(iii).** I recommended re-posing the rule for a leg whose
  certified-quarter sign is already wrong both before and after (`t1b` 0 → 0) — exactly R14(iii)'s class, which the register names in
  those words at §1.-343 (*"the scorer never examines an argmax flip whose `t1b_sign_ok` stays 0→0 — the class §1.-321 reverted L34A
  on"*) and which is **REFUSED, CONFIRMED REFUSED at §1.-346** under the principal's delegation: *"it would exempt exactly the leg
  class that reverted L34A, and weakening a kill clause so a parked stage can pass is clause 4's forbidden move one level up."*
  A delegation to implement my recommendations is not a licence to re-open a closed one; reversal is the principal's, by a register entry. Withdrawn in place in the three documents that carried it (3.7's verdict, §1.-396, the memo).
- **R37 — TAKEN NARROWLY: R35(i) compares against the model's own measured ratio at the row's base, not the pinned value.**
  Ground: the PF pin is **0.000000** while HEAD measures **0.014279**, the HY pin 0.243354 against 0.244447 — both stale-LOW, since
  `repin_hy_row.m` R3 refuses an upward write even inside tolerance, so a pin cannot catch up with a model that drifted inside the wall.
  ⚠ **NOT claimed** (struck once; R0 is the counterexample): that a 0.000000 pin is unsatisfiable in general — R0 measures 0.000000 against its own pin and HOLDS today (`monetary_irf_report.txt:107`).
  ⛔ **R37 CHANGES NO OUTCOME FOR 3.7** — a remedy quietly excusing its own case would be worthless: 3.7's without-leg PF ratio
  **0.015014** still exceeds the base **0.014279**, so it fails (i) re-pointed too. The measurement gives the split: the leg owns
  **99.45 %** of the rise above base (0.132795 of 0.133530), **0.000735 (0.55 %)** unattributed.
  ⛔ **The tolerance on that unattributed remainder is NOT set here and is FILED:** any number chosen now would be chosen knowing
  it decides 3.7, which is tuning. It widens no wall, tolerance or ratchet, and R33 stands. ⚠ **So R37 unblocks nothing by itself:**
  null for R0 (pin = base), HY passes (i) either way, 3.7 still fails — its bite arrives only with the filed tolerance. Scope note (a
  DEMARCATION, not a strict falsifier): a regime whose pin is at or above its base, where the ruling makes no difference — R0 today.
- **The re-order route (my §5 item 3): NOT INDICATED, on M13's measurement below.** A joint 3.7+3.8C build would cost a 14-file rebuild
  of 3.8C from `STAGE_SPEC_3_8C_R22_BETA.md` — its built state was **never committed** (`snap_3.8C` holds the PRE state, and **10 of its
  28 files have since drifted from HEAD**: `supply.{mod,m}`, the three joint `.mod`, two `supply/*.inc`, two probes, `minted_loadings_pin.txt`), there is no `apply_3_8C.py`, plus re-fixing its four defective controls. M13 finds no evidence of mutual repair, so that cost is not warranted. Filed for the principal.
- **Still owed:** R36's limb two; the HY tightenings (an armed landing battery); R14(iii)'s reversal and R37's filed tolerance (the principal's).
## ROW M13 — DO 3.7 AND 3.8C MOVE THE SAME LEGS IN OPPOSITE DIRECTIONS?
Archived artefacts only (HEAD's `biphasic_legs.csv`, 3.8C's `L55A_evidence/`, 3.7's `dryrun_clause3/`); no MATLAB, no battery,
nothing applied. Kill sets are read from the **shipped** scorer on those same CSVs, never re-implemented (`scan_head_to_3_*.txt`).
| # | prediction; ⇒ what else would produce it |
|---|---|
| D1 | the two kill sets are DISJOINT ⇒ an overlap would mean the two rows fail on one shared leg and the order question is moot |
| D2 | 3.8C moves `eps_tot_perm/unemployment_{gap,rate}_pp` — 3.7's killed legs, `ATTRIBUTED(unported:employment)` at HEAD — **toward** certified ⇒ no move means the employment host does not touch what 3.7 dies on |
| D3 | 3.7 leaves 3.8C's killed legs right-signed or better |
## Controls — each with what would make it fire
- **C1** the three CSVs carry the same 135 legs and an identical `cert` column (else the comparison is across different objects).
- **C2** the kill sets come from `clause3_scan.py` itself; a hand-rolled classifier would miss the knife-edge floor, TOWARD moves, already-0 INVERTED legs, R14(ii), the R8 block and the argmax whitelist.
## Kill clauses
None as kills: no model file is edited, no battery is spent. Clause 4 (any control fails ⇒ STOP) in full.
## VERDICT — documentary + measurement (`DR3P`); evidence `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_M13_evidence/`
| # | MET? + evidence |
|---|---|
| D1 | **MET** — `OVERLAP OF THE TWO KILL SETS: EMPTY`. 3.8C kills 7 legs, 3.7 kills 2, none shared |
| D2 | ⛔ **REFUTED, and it is the row's finding:** 3.8C moves that leg's argmax by **0.4 %** (+0.03535 → +0.03522; at the certified quarter −0.00291 → −0.00267). The employment host does **not** touch the leg 3.7 dies on ⇒ **no evidence that landing employment first removes 3.7's kill** |
| D3 | **MET** — all **7 of 7** keep the certified sign under 3.7 (⚠ object, disclosed: for the two `eps_pop_bar/policy_rate_*` legs HEAD's `t1b` is 0, so the scorer's object there is the ARGMAX, which 3.7 leaves unchanged at −0.23229/−0.05807; their certified-quarter sign is wrong under 3.7 exactly as at HEAD), and 3.7 *improves* two of them: `eps_pop_bar/RER` +0.02615 → **+0.04673** and `eps_ustar/RER` +0.02676 → **+0.04561** (3.8C put both wrong-signed, −0.00662 / −0.00418) |
**Controls.** C1 ✅ 135 legs, identical `cert` on all three sides. C2 ✅ both kill sets printed by the shipped scorer.
⚠ **SCOPE, pre-stated and not exceeded:** two SEPARATE builds against one base, never a joint build — each row's move is
conditional on the other's absence, so a leg right-signed under each separately can still flip under both. Hence "not indicated", never "would fail".
⚠ **Recorded, NOT re-adjudicated (DR1's precedent — the clauses apply forward):** re-scored by today's scorer, 3.8C's archived
CSV is **KILL (7)**, not the KILL (5) its own row records. The two extra are `eps_pop_bar/policy_rate_{ann,qtr}_pp`, and both are
the **same R14(iii) class** that killed 3.7 — argmax AWAY, `t1b` 0 → 0, label INVERTED. 3.8C is already REVERTED and BLOCKED
(R24), so no verdict moves. ⭐ But it means the refused class is now load-bearing for **both** rows, which is the principal's to weigh.
**Clause line:** no model file edited, no battery; clause 4 clean. ⚖ **LAND** (documentary + measurement).
⭐⭐⭐ **WHAT THIS SETTLES.** The cheapest question about the FX chain's order is answered, negatively: the two rows fail **independently**,
on disjoint leg sets, neither repairing the other's kill. The FEER leg's obstacle is not the employment host's absence — it is the two clause
rules 3.7 trips: R14(iii), closed and the principal's alone, and R35(i), whose reference point R37 corrects without excusing 3.7.
