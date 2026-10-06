<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1: 737d70bf9331 | repo-head: caad2f2c | written: 2026-09-07 -->
# ROW 20 (ledger 5.3c) — IS ANY CHECK Z OR CHECK BR RATCHET ROW CLOSABLE TODAY?
Tag: (none — documentary; no MATLAB, no battery, no model file)
Clauses: dd_twin/aux/STANDING_CLAUSES.md @ 10cca76e
Files: dd_twin/aux/sweep_ratchets.py, dd_twin/aux/sweep_ratchets_report.txt, research/model_build/dd_twin_port/lean/ROW_5.3c.md
Snapshot: research/model_build/dd_twin_port/lean/snap_5.3c/

## Object
§3 Tier A: *"Check Z's 41 and Check BR's 1 — sweep for rows now closable by later landings. Each closure
needs its evidence; a ratchet row is retired by a **measurement**, never by tidying."*
⭐⭐ **NEITHER GUARD ASKS THIS QUESTION.** Check Z asks "is the ratchet breached", Check BR "is a bridge
missing"; neither asks "is a standing row now *dischargeable*" — and doing that by eye is how §1.-166
happened, the pin *"two thirds inaccurate in both directions"* while nothing failed. The sweep scores
each row against the **pin's own three closure routes** (STALE / MAPPING-FIX / RULED) plus states
explaining why a row cannot close alone (DERIVED bridge, BLOCK-PENDING). ⛔ **A CITATION IS NOT AN
EXEMPTION** — the pin's own comment on the R8 row: *"THE EXEMPTION IS FROM CLAUSE 3 OF A PREREG, NOT
FROM THIS RATCHET"*.

## Predictions
| # | prediction (band) | what else would produce this |
|---|---|---|
| P1 | **0 of 41** Check Z rows closable today, and **0 of 1** Check BR rows | ⭐ the prediction I actually held going in, so a non-zero answer is a **lead**, not a result — §1.-352's own P1 lesson |
| P2 | ⭐ **MUST FIRE (C1)** — the STALE detector reports a planted absent leg as STALE; ⭐ **(C2)** every DERIVED `policy_rate_qtr_pp` row's parent is pinned and **OPEN** | if C1 cannot fire, "0 closable" is unfalsifiable (§1.-359's failure mode); and a derived row outliving its parent is exactly the tidy-up debt this sweep exists to find |
| P3 | ⭐⭐ **BIJECTION (S1)** — live DEFECT legs and pinned DEFECT rows agree **both ways**, 0 unpinned and 0 stale, against Check Z's own count of **41** | the §1.-166 decay, if present, shows here; and Check Z's count is an **independent reference** for mine |
| P5 | ⚠ **MEASURED, no band**: how many standing rows name a candidate block that **no live leg is attributed to** | "wait for the block to land" is a story; whether any live attribution supports it is a number |
| P6 | no model file, no pin, no MATLAB; `mod_sha1 737d70bf9331`; `dynare/` clean | documentary row |

## VERDICT — 2026-09-07 (numbers from `dd_twin/aux/sweep_ratchets_report.txt`, exit 0)
| # | MET? | evidence |
|---|---|---|
| P1 | **MET** | **0 of 41** and **0 of 1**. Routes: BLOCK-PENDING **31**, NOATTR **5**, DERIVED **4**, DERIVED-ASSERTED **1**; **no** STALE, **no** RULED, **no** MAPPING-FIX |
| P2 | ⭐ **MET** | C1: planted absent leg → `STALE`. C2: 4 DERIVED rows, every parent pinned and OPEN |
| P3 | ⭐⭐ **MET, AFTER MY OWN INSTRUMENT WAS WRONG FOUR TIMES** | live 41 / pinned 41 / unpinned 0 / stale 0, agreeing with Check Z's independent 41 |
| P5 | ⚠ **MEASURED** | **5 of 41** — 4 name `policy`, 1 names `mining`. (A 6th was my parse, not the pin: see settle 2(d)) |
| P6 | **MET** | no `.mod`, no pin, no MATLAB; `mod_sha1 737d70bf9331`; `dynare/` clean |

**Clause line:** clauses 1–5 **NOT MEASURED** (documentary). ⚖ **LAND.** Pins: none. ⛔ **THE VERIFIER STOPPED THIS ROW ONCE AND WAS RIGHT** (settle 2, defect (d)); P1's *"0 closable"* never moved. **Settles:**
1. ✅ **THE SWEEP IS RUN AND ITS ANSWER IS ZERO** — no Check Z or Check BR row is closable today, now a **re-runnable measurement**, so the next landing can re-ask it in one command.
2. ⛔⭐⭐⭐ **MY OWN INSTRUMENT WAS WRONG FOUR TIMES, AND EVERY ONE WAS A REFERENCE, NOT A RULE** — a
   verdict-string equality, a `+` in a block name, a case class, and ⛔ **a leading-label parse returning `(none named)` for a note naming `fiscal` mid-sentence in the pin's own designation form, which I
   wrote up as a MEASURED ABSENCE while `fiscal` carries 8 live legs.** All four are logged in the report's `S0` block with how each was caught: the first by **P1's prediction** (predicted 0, got 2
   — **a missed count is a lead**), two by P5's implausible tally, **the fourth by the verifier.** ⭐ **The instrument's silence typed as the world's.**
3. ⭐⭐ **THE EFFECTIVE STANDING DEBT IS 37, NOT 41 — AND NOT 36.** **Four** rows say in terms that they
   *inherit* their `_ann_pp` parent (C2: every parent pinned and OPEN). A fifth, `eps_s/policy_rate_qtr_pp`,
   says "as `policy_rate_ann_pp`" but **carries its own measured value and its own block label** — a
   quarterly leg *can* defect where its annual parent does not. Filed **DERIVED-ASSERTED**.
4. ⚠ **5 STANDING ROWS HAVE NO LIVE ATTRIBUTION BEHIND "THE PORT WILL PAY IT".** `policy` (4) and `mining`
   (1) are ledger blocks with status **PORT** carrying **zero** live `ATTRIBUTED(unported:*)` legs. ⛔ Not
   closable, and **not** evidence the ports are done — for 5 of 41 the discharge path is asserted by a pin
   note and by nothing in the live scoring.
5. ⚖ **R8 DOES NOT RETIRE ITS LEG.** `RULED` is credited on the **pin's verdict field alone**, never on a
   citation — any `⚖ R<n> (§…)` routes to BLOCK-PENDING unconditionally, and all 41 verdicts read `OPEN`,
   so the route is unreachable **by the ratchet's own datum**. **A ruling cited on a row is not a ruling
   about that row's ratchet.**
6. ⚠ **CHECK BR's ONE ROW IS OWNED ONLY BY *REVERTED* LADDER ROWS.** `alpha_s_pi`'s note names **1.3, 3.1
   and 3.2**, all **REVERTED**: the debt is queued by the **driver** (§3 Tier C) and by nothing in the
   ledger. (My first owner regex saw only `row 1.3`, blind to the plural — settle 2's class again.)
   **Reversal:** re-open 5.3c.

**Next:** Tier A closes with C-H8's structural negative; then Tier B (`5.6g`, `4b-M1`, `4b-M2`).
