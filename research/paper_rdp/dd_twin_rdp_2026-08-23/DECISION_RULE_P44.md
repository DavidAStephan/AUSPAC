# DECISION RULE P44 — three defects found by READING P43's own output, and Stage 1's close

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: e74c964f62c3 | repo-head: 2a1429b3 (WORKING TREE DIRTY) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-23 -->

**PRE-REGISTERED BEFORE ANY EDIT OR RUN.** Successor to `DECISION_RULE_P43`, which is **not
edited**. Fifth consecutive rule carrying its predecessor's corrections.

---

## §0 P43 SCORED

| # | verdict |
|---|---|
| **P43-A** ⭑ | ✅ **HOLDS, and it was the falsifier.** The baseline path's OWN `AU_PI_GAP` identity residual is **9.4268e-08** — solver-sized, not machine precision. **K3 does not fire**; the §0 account is now MEASURED, not inferred, which is what §1.-107 requires of a diagnostic. |
| **P43-B** | ✅ **HOLDS.** No assert fired; the run completed 25 of 25. |
| **P43-C** | ⚠ **HOLDS VACUOUSLY, AND SAYING SO IS THE HONEST SCORE.** Worst node residual **2.4 %** of its own derived floor. But the reason is not the predicted one: `AU_PI_GAP` — the node the prediction was *about*, at ~43 % of its floor — **is never visited as a hop**, because `AU_U_GAP` dominates the Taylor rule at 86.1 % and the chain turns the other way. The prediction was scored by a run that could not have refuted it. |
| **P43-D** ⭑ | ✅ **ANSWERED.** The open one: **5** of the 20 localised chains terminate at `AU_HH_COR` — not "most". **The battery's phase result does NOT collapse to one already-ruled fact restated 25 ways**, which was the outcome I flagged as possible and less flattering. Four distinct terminals: `AU_HH_COR` 5, `AU_X` 3, `AU_PIBAR` 2, `AU_YSTAR_L` 2. |
| **P43-E** | ✅ **HOLDS.** `AU_U_GAP` carries **86.1 %** of the Taylor rule's non-AR response against `AU_PI_GAP`'s 13.9 % — above the 0.60 band. |

## §1 ⛔ THREE DEFECTS, ALL IN MY OWN INSTRUMENT, ALL FOUND BY READING ITS OUTPUT

1. ⭑⭑⭑ **THE TERMINAL TABLE LABELS TWO NODES `[§1.-125 RULED]` THAT §1.-125 NEVER RULED.**
   `terminal_verdict` defaults `ruled = true` and I set `ruled = false` only on the unruled PAC
   hosts — so **`AU_PIBAR` (2 chains) and `AU_YSTAR_L` (2 chains) print under a `[§1.-125 RULED]`
   banner.** §1.-125 ruled **four PAC-host phase legs and nothing else**. What those two carry is a
   **named object difference** and a **disclosed debt (D1)** respectively — neither is a phase
   ruling. ⛔ **This is a false provenance claim inside an instrument, which is the exact class
   §1.-119 exists because of** (the §6.2 attribution paragraph that was two rulings out of date),
   and it is mine. **FIXED**: a three-way label, `[§1.-125 PHASE RULING]` /
   `[DISCLOSED DEBT — NOT a phase ruling]` / `[NO PHASE RULING — a real gap]`.
2. ⚠ **THE NODE-TABLE LINE NUMBERS ARE INCONSISTENT AND ONE IS STILL WRONG.** P42 cited `:666` for
   `AU_I_GAP` (that is `AU_PIBAR`; the equation is at `:660`). P43's patch corrected some comments
   to the **tag** line and left others on the **equation** line, and the `AU_I_GAP` *report string*
   still prints `:666` — so **the fix landed in the comment and not in the output the reader sees.**
   **FIXED**: all five cited as the **EQUATION** line, verified against the file —
   `AU_YER :855`, `AU_Y_GAP :861`, `AU_U_GAP :846`, `AU_I_GAP :660`, `AU_PI_GAP :669`.
3. ⚠ **THE SUMMARY STILL CALLS THE SELF-ASSERT "rule P42-A" AND SAYS "to machine precision"**,
   which P43 replaced with a solver-derived floor. A report describing a wall the code no longer
   applies is the staleness class this repo names its dominant failure mode. **FIXED.**

⭑ **THE COMMON SHAPE OF ALL THREE: THE CODE WAS CORRECTED AND THE PROSE DESCRIBING IT WAS NOT.**
That is §1.-119's finding restated, and it happened three times in one instrument written by
someone who had just read §1.-119. **Recording it is the point** — this is why Check U section 3
exists, and why an instrument's report must be read as carefully as its numbers.

## §2 WHAT THIS PASS DOES

Fix the three, re-run, and close Stage 1. **No verdict, share, chain or classification changes** —
these are labels, citations and one report string. **K2 below is that claim's wall.**

## §3 THE PREDICTIONS

| # | prediction | band |
|---|---|---|
| **P44-A** | The three fixes move **no** number: same 12/2/3/3/5/0 tally, same terminals, same shares. | 0 numeric diffs |
| **P44-B** | `AU_PIBAR` and `AU_YSTAR_L` print under a **non-ruling** banner, and the count of chains landing on an actual §1.-125 phase ruling falls from **9 to 5**. | 5 |
| **P44-C** ⭑ | **OPEN.** Whether **any** other twin report carries the same false-provenance shape — a `§1.-125`/`RULED` claim attached to something §1.-125 did not rule. I have not swept for it and do not know. If one exists it is a **Check U section-3 gap**, not a one-off. |

## §4 THE KILL CLAUSES

* **K1** — any battery token moves, or Check W drifts. **S-1: revert, record, stop.**
* **K2** — **P44-A fails**: a fix meant to be presentational moves a number. Then it was not
  presentational, and the change **reverts** until the numeric effect is understood.
* **K3** — a node assert fires ⇒ **STOP AND DIAGNOSE** (P43 K2, carried; names no cause).
* **K4** — any edit to `twin_baseline.m`, a block, or a shipped `.mod`. **Stop.**
* **K5** — the same stage fails twice with different approaches. **S-4.**

## §5 DONE

1. Three defects fixed; `P44-A` verified by diffing the report.
2. `P44-C` swept and answered, whatever it says.
3. Stage 1 closed: 25 of 25 legs carry a MEASURED classification.
4. Tokens and guards unchanged. Nothing committed. Production untouched.
