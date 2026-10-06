<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1: f0d889d0778b (UNCHANGED — no model edit) | repo-head: dca38d76 | written: 2026-09-11 -->
# ROW T2.1 — REPLAY THE REVERTS, AND THE KILL RULE'S MECHANISATION AGAINST ITS OWN RULINGS
Tag: T21P (probe-only: no `.done`; instrument row, no model edit; `L62A` stays the battery of record)
Clauses: dd_twin/aux/STANDING_CLAUSES.md @ 2e6547d5fb1a
Files: dd_twin/aux/clause3_scan.py, dd_twin/aux/clause3_knife_edge_control.py, dd_twin/aux/revert_replay.py, dd_twin/aux/revert_replay_report.txt
Snapshot: research/model_build/dd_twin_port/lean/snap_T2.1/
## Object
Row T0's replay of the **unmodified** `clause3_scan.main()` on the historical CSVs found three places where
the scorer and the **register's own rulings** disagree. Each fix implements a ruling that already exists;
**none adds an exemption** (the workflow authorises none beyond §C1's two).
**(A) KE2 IS UNREACHABLE FOR THE CASE IT WAS BUILT FOR.** `clause3_scan.py:130` (`'INVERTED' in lab ⇒
KILL`) precedes `:135` (`_both_negligible`). Row 3.1's leg is labelled INVERTED, so §1.-378's ruling —
*"a 1→0 flip where |twin@certQ| is below the floor BEFORE AND AFTER is not a kill"* — never fires on it.
`clause3_knife_edge_control.py` drove the **helper**, not the **path**. Fix: the both-sides test moves
ahead of the label branches, **unchanged in content**.
**(B) THE L34A CLASS IS INVISIBLE.** §1.-321 killed L34A on an **argmax** flip AWAY with `t1b` **0→0**
(INVERTED, ratio 0.6645), and §1.-343 **refused** R14(iii) because it "would exempt the leg class that
reverted L34A". The scanner skips every leg whose `t1b_sign_ok` did not move (`:119`). Fix: an argmax
branch on the `reported` column (`diff_legs.py`'s object) with a **whitelist**: R8 member · post
`LOBE-ORDER` with `t1b`=1 (3(b)) · post `INVERTED` with `t1b` before = 0 **and** ratio ≥ 0.95 (§1.-299
sentence 2) · `T1b-NEGL` (KE1). **Anything else AWAY ⇒ KILL**; an unknown label fails closed.
**(C) R14(ii) IS KILLED BY THE CATCH-ALL.** Adopted §1.-343: *"a bare `t1b_sign_ok` 1→0 with label
(none) and a TOWARD argmax is NOT a kill."* ⛔ **NOT IMPLEMENTED AS AN EXEMPTION** — §J forbids any beyond
§C1's two. The scan **prints the match and still kills**; the conflict is filed for the principal.
⚠ **NOT TOUCHED:** L35B's reading that a `t1b` 1→0 without an argmax flip "has nothing to qualify" —
superseded in practice by §1.-306/§1.-367/§1.-378, which kill it. The stricter reading stays.
## Predictions
| # | prediction (band); ⇒ what else would produce it |
|---|---|
| P1 | (A) the **path** now classes row 3.1's flip **KNIFE-EDGE, NOT A KILL** at **both** attempts (L31C −0.000651→+0.005045; L54A −0.000752→+0.005044); HEAD's scorer: KILL at both ⇒ still KILL = the reorder did not reach the path |
| P2 | (B) L34A: argmax **KILL on `eps_g/exports_pct`**; `eps_tot_perm/unemployment_{gap,rate}` (0.9964) exempt; new kill set = {`eps_g/exports_pct`} ∪ {`eps_c/RER`, `eps_g/RER`} **both flagged R14(ii)**. HEAD's: {`eps_c/RER`, `eps_g/RER`} — **right verdict, wrong legs** |
| P3 | L35B: the same **5**; its four argmax extras all exempt (0.9967, 0.9584, LOBE-ORDER 1→1, LOBE-ORDER 0→1) |
| P4 | L55A (3.8C): **5 → 7**, adding `eps_pop_bar/policy_rate_{ann,qtr}_pp` (0→0, INVERTED, single-lobe); its `eps_ustar/exports_pct` (argmax never flipped) carries **no** R14(ii) flag |
| P5 | L26A (2.5): **0**. HEAD's CSV and the two commits since the scanner existed (`fd538b94`, `e343eb9c`): **0** |
| P6 | ⭐ **ROW LEVEL: 0 of 7 REVERTED rows exonerated (0 of 8 with 3.8C). Revert rate 7/7 → 7/7.** 3.1 keeps clause 1 (`fx_ok`, R0 at L31B, R0+PF at L54A) and clause 2 (+3/−3); 1.3/3.2/3.3 keep L35B's three material kills; 1.4 keeps −0.237→+0.226 (no CSV, recorded) and clause 5; 2.5 keeps clause 2 (INSIDE 16→15); 4b-M6 keeps clause 1 |
## Controls — each with what would make it fire
**C1 PATH, NOT HELPER:** the knife-edge control gains cases that drive the **classifier** with labelled
rows; ⛔ **NEGATIVE, MUST BE SEEN TO FAIL:** the same cases run against **HEAD's** scorer (from git) must
return KILL on row 3.1's case. **C2 WHITELIST BOUNDARY:** synthetic 0→0 INVERTED at ratio 0.949 ⇒ KILL,
0.95 ⇒ not; an unknown label ⇒ KILL; `T1b-NEGL` ⇒ not. **C3 NO SILENT DRIFT:** on every historical
pair the new `t1b`-branch verdicts equal HEAD's **except exactly** P1's two re-classes.
## Kill clauses
None as kills: no model file is edited. Clause 4 (any control fails ⇒ STOP) in full.
## VERDICT — probe-only (`T21P`); every number is `revert_replay_report.txt`'s or the control's own line
| # | MET? + evidence |
|---|---|
| P1 | **MET** — the PATH now classes row 3.1's flip **KNIFE-EDGE, NOT A KILL** at both attempts (L31C, L54A); HEAD's scorer (blob `ea84bdc6`) **KILLS** at both — and the control's **N1** shows that scorer failing on the real L54A rows, so the path cases can see the defect they guard |
| P2 | **MET** — L34A: NEW {`eps_c/RER`, `eps_g/RER`, **`eps_g/exports_pct`**}; OLD {`eps_c/RER`, `eps_g/RER`}. ⭐ **Right verdict, wrong legs: the leg §1.-321 killed on was invisible to the scorer**, and both legs it did kill print the R14(ii) flag — a ruled non-kill |
| P3 | **MET** — L35B 5 = 5; its four argmax extras all exempt by the whitelist |
| P4 | **MET** — L55A (3.8C) **5 → 7**, adding `eps_pop_bar/policy_rate_{ann,qtr}_pp` (0→0, INVERTED, single-lobe) — **two kills its adjudication never scored**; `eps_ustar/exports_pct` carries **no** R14(ii) flag (its argmax never flipped; my first reading that it was R14(ii)'s case was withdrawn before this prereg) |
| P5 | **MET** — L26A 0; HEAD, `fd538b94`, `e343eb9c`: 0 kills, 0 argmax flips — **no landed row since the scorer existed carries a missed kill** |
| P6 | ⚠ **PARTIAL — SIX VERIFIER STOPS (a seventh caught a stale sentence in this cell; repaired, no conclusion moved).** MET: **1.3/3.2/3.3** keep L35B's three material kills, plus two `t1b`-only kills L35B's reading had exempted. MET: KE1+KE2 exonerate **no** row. REFUTED: "7/7 → 7/7" (6 revert, 2 undetermined), "3.1 keeps clause 1" (R17-licensed), "1.4 keeps clause 5" (*fix the construction*), "2.5 keeps clause 2" (adjudicated). ONE test on EVERY attempt — each clause in its own text of the day; clause 2's Check-Z half over all three finding kinds, a leg adjudicated iff its row's record names it (stated: *"never pinned"* trips every revert by construction); every clause 4 entered — gives **6 STILL REVERT · 0 EXONERATED · 2 UNDETERMINED**. **2.5:** §1.-299 cleared clause 3 and clause 2 is adjudicated, but its **C2 failed as written** (the mint diff was to be EMPTY; P2: "differ ONLY in their run stamps") — a reading no ruling took. **1.4:** no csv, a pre-label flip, and L14-C1 without a stated result (L14-C2, Check B, PASS). ⭐ **3.1's only counted trip is clause 2** — three legs left INSIDE, unnamed; `fx_ok` is R17-licensed, clause 3 knife-edge, RB3A unmeasured (the probe rewrites the line 3.1 retires). L31C reverts on clause 4 (a C5 that could not fail) |
**Controls.** C1 path **25/25** incl. N1 · C2 whitelist A1–A8 (0.949 kills, 0.95 does not, an unknown label kills) ·
C3 **no silent drift** — the only t1b-branch change is P1's two re-classes. **Clause line:** no model file edited;
clause 4 clean. ⚖ **LAND.**
**⭐ GATE 2, SAID PLAINLY: THE AMENDED RULE CLEARS NOTHING FROM THE HISTORICAL SET. T2.2 DOES NOT RUN; Tier 3 proceeds on
the old economics.** ⛔ A draft recast 2.5's re-attempt as a "measurement" — a battery on a PASS, its C2 rewritten to the
very reading it is undetermined on; the verifier named it a re-attempt on hope, and 2.5's own finding says its rescale is
not T15's fix. **Filed for the principal:** 3.1's clause 2 (a re-attempt spends Phase 3's #2); 2.5's C2 reading; R14(ii); L35B.
