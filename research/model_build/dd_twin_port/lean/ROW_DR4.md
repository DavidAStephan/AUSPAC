<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1: 3f741049191c (UNCHANGED — no model edit) | repo-head: 88eff592 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-12 -->
# ROW DR4 — THE PRINCIPAL'S FOUR ANSWERS RULED, AND WHAT THEY DO NOT UNBLOCK
Tag: DR4P (documentary; no MATLAB, no battery, no `.done`, no `dd_twin/` file edited, NO pin row touched)
Clauses: dd_twin/aux/STANDING_CLAUSES.md @ 2e6547d5fb1a
Files: research/model_build/dd_twin_port/ecb_ladder_2026-09-02/PROVISIONAL_RULINGS.md
Snapshot: research/model_build/dd_twin_port/lean/snap_DR4/
## Object
The decision brief of 2026-09-12 put four questions. The principal answered: **A = (ii)** (adjudicated clause-2 re-pin),
**B = refuse** (R14(iii) stays refused), **C = set to zero** (R37's tolerance), **D = wait on A**. Ruled below.
- **R38 — A(ii) TAKEN, SCOPED TO A LANDING COMMIT.** ONE adjudicated re-pin of `equivalence_pin.txt`'s two ratchet rows,
  `TOTALGAP | 103` → **105** and `INSIDE | 22` → **20** (lines 384 and 377), written **in the landing commit of a
  3.7-shaped row**, never before it. ⛔ **The pins are NOT edited today and that is deliberate, on two grounds:**
  (1) 3.7 is REVERTED, so HEAD measures 103/22 — pinning 105/20 now would set the ratchet LOOSER than the model and gift
  two gap legs to any later row, the stale-pin pathology R37 was written against, inverted; (2) these are MEASURED rows in
  a **MIXED** file that **has no writer** — all ten referencing scripts only read it — which is Check PP's standing OPEN
  finding (`pin_provenance_pin.txt:25`), so the edit belongs in a commit carrying that battery's token, not in a
  documentary row. **The adjudication text the landing must carry** (measured, `ROW_3_7_evidence/`): four RER legs move
  DEFECT → ATTRIBUTED(unported:financial) (`eps_c`, `eps_g`, `eps_pibar_au`, `eps_wdr`), retiring four OPEN-DEFECT findings while raising
  `unported:financial` 7 → 8 — **a pin row R38 does NOT license**, one of six the landing still owes; two `eps_s` legs cross the 7 % band
  (log-ratios 0.0466 → 0.0831, 0.0371 → 0.0736, band log(1.07) = 0.0677) as **overshoots, sign exact, `dq` = −1**; two `eps_tot_perm` legs
  move ATTRIBUTED → DEFECT. Falsifier: a 3.7-shaped row measuring TOTALGAP/INSIDE other than 105/20. Reversal: a register entry.
- **A(iii) FILED, not taken** (answer A's third option, not R14(iii)): a magnitude-aware ratchet. `tiers_missed` **fell 3587 → 3251** under 3.7 (−336) while the
  count ratchet rose, and 3.8C moved it the other way (4110) — so the two measures disagree in sign on both rows. Check
  PP's own remedy (*"give `equivalence_pin.txt` a writer, or reclassify its ratchet numbers"*) is the same work.
- **R14(iii) RE-AFFIRMED REFUSED (B), third time, now on the principal's direct answer.** Consequence, stated: row 3.7's
  clause-3 **KILL (2)** on `eps_tot_perm/unemployment_{gap,rate}_pp` stands, and so does the same class in 2 of 3.8C's 7.
- **R37a — C TAKEN: the tolerance is ZERO.** R35(i) is now fully specified: the without-leg ratio must be **≤ the base
  measurement**, with no allowance. Consequence, stated: 3.7 fails (i) by **0.000735** (0.015014 vs base 0.014279), so
  R35's licence route is CLOSED for it and its PF `fx_phase` breach stands.
- **D:** R36's falsifier limb two and the HY `fx_q1`/`fx_phase` tightenings stay owed to a landing battery. Nothing to implement.
## ⛔ WHAT THESE ANSWERS DO NOT UNBLOCK — the arithmetic, before any run is spent
| clause | 3.7 as built, under A(ii) + B + C |
|---|---|
| 1 | ⛔ **TRIPS.** PF `fx_phase` 0.147809 > 0.000000 + 0.02; R35(i) fails by 0.000735 under R37a ⇒ no licence |
| 2 | ⚠ **PARTLY adjudicated, NOT cleared.** Check Z 41 → **45**: 8 new, 4 retired (the `eps_c`/`eps_g`/`eps_pibar_au`/`eps_wdr` RER OPEN
DEFECTs), net +4. R38 licenses **2** (S4 TOTALGAP, S5 INSIDE); **six are not** — `unported:financial` 7 → 8 (pin :264), three UNPINNED
DEFECTs (`eps_s/govt_investment_pct`, `eps_tot_perm/unemployment_{gap,rate}_pp`), two S7 FRAGILE re-notes (`eps_s/policy_rate_{ann,qtr}_pp`,
live 0.938 vs pinned 0.952). Strike the licensed two and 43 > 41 ⇒ clause 2 still REVERTS until the six are pinned at the landing |
| 3 | ⛔ **TRIPS.** KILL (2), the R14(iii) class, refused again at B |
⚠ **CORRECTION to my own brief §3 TWICE:** it said a re-attempt "turns on clause 3 alone" — it turns on clause 1 too (C = zero closes
R35's route) **and on clause 2** (R38 covers 2 of 8 findings). **So 3.7 as built reverts on THREE clauses.** No attempt is authorised —
R32's is spent — so **Phase 3 stays re-parked** and nothing lands today.
## Predictions / Controls
| # | claim; ⇒ what would falsify it |
|---|---|
| D1 | no pin row changes in this commit ⇒ `check_stage` S4 would fail |
| D2 | no `dd_twin/` or `dynare/` file changes ⇒ `git diff HEAD` would show one |
| D3 | every number above is quoted from a committed artefact (`ROW_3_7_evidence/`, `equivalence_pin.txt`, `equivalence_battery.m:42`, and the 0.014279 base from `parity/pf_monetary_irf_report.txt:73`) ⇒ a mismatch is a STOP |
- **C1** `check_stage.py DR4` PASS (S1–S5) and `check_workflow_status.py` PASS.
## Kill clauses
None as kills: documentary, no model file, no battery, no pin. Clause 4 (any control fails ⇒ STOP) in full.
## VERDICT — documentary (`DR4P`)
| # | MET? |
|---|---|
| D1 | **MET** — S4 "no pin file modified"; `equivalence_pin.txt` untouched at 103/22 |
| D2 | **MET** — `git diff HEAD -- dd_twin/ dynare/` empty |
| D3 | **MET** — the eight class moves, the band 0.0677, the two log-ratios, 0.000735, 3587 → 3251 all trace to committed files |
**Clause line:** documentary; clause 4 clean. ⚖ **LAND.** ⭐ **WHAT THIS SETTLES:** the FEER leg's obstacles are now TWO RULED ones — a PF
phase pin whose licence the principal set to zero, and an argmax rule refused three times — **plus six unadjudicated Check Z pin rows
the landing itself must carry**. A 3.7-shaped row cannot land until the two rulings are revisited, and neither is mine to revisit.
