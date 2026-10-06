# FINDINGS P29 — stage 6's preparatory work, and the line that stops it

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 2a1429b3 + working tree | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-23 -->

Driver §4 items 1 and 3, **preparation only**. Register §1.-123.

---

## §1 ⛔ WHERE I STOPPED, AND WHY — stated first

Driver §4 has five items. **Two are preparation and three ARE the cutover:**

| item | what | done? |
|---|---|---|
| 1 | freeze the parity record as evidence | ✅ **done** |
| 2 | swap to the post-cutover gate list; retire Tier-3 Leg A | ⛔ **cutover** |
| 3 | re-point the consumer-side python checks | ✅ **enabled and costed**, ⛔ **not swapped** |
| 4 | the RDP migration/cutover rewrite | ⛔ **cutover, and premature** |
| 5 | hand production's role over | ⛔ **cutover — the project's terminal act** |

The driver's own §8 is unambiguous: *"Production untouched and authoritative **until cutover** —
which is what this stage ends."* Handing production's role over is not a delegable step; it is
the thing every checkpoint in this chain has been building toward, and it belongs to the
principal.

⚠ **Item 4 is also premature on its own terms.** Writing RDP prose describing a migration that
has not happened would manufacture exactly the stale claims §1.-119 spent a whole pass undoing —
a paper section asserting the twin is production, months before it is.

---

## §2 ITEM 1 — THE PARITY RECORD IS NOW EVIDENCE, NOT A COPY

§1.-68 accepted the loss of the **R1/R2 BK uniqueness certificate** on the stated understanding
that the parity record carries the evidence in its place, anchored to the last certified ll
vintage. **That trade is only real if the record cannot move.**

`dd_twin/parity/frozen_parity_record/` — eleven reports, a SHA-256 each, the twin `.mod`'s own
hash, and **the verdict token each report carried at the moment of freezing**.

**⚠⚠ THE `SEALED` FLAG IS THE DESIGN.** It does not change what is compared; it changes what a
difference **means**:

* `SEALED: no` (now) — pre-cutover. Drift is a **NOTE**: the battery still legitimately re-runs.
* `SEALED: yes` (at cutover) — drift is a **FAILURE**: the record is evidence, and the scoping
  doc forbids re-running it.

`freeze_parity_record.py` **refuses to re-take a sealed record**: *"if a post-cutover re-run is
genuinely needed, that is a register decision, not a command-line flag."*

**Check W** verifies it in three sections — integrity (hashes), currency (frozen vs live on
**non-stamp** content), and tokens (**reported separately from numeric drift**, because a token
flip and a number moving are different events and a reader should not have to re-open eleven
files to tell them apart).

### ⭑ Its own control found a bug in it

Control 2 deleted a frozen report. S1 detected the absence correctly — and **S2 then threw
`FileNotFoundError` before any verdict could print**, because the first draft guarded only the
*live* side of the comparison.

**⚠⚠⚠ A GUARD THAT THROWS ON THE VERY DEFECT IT DETECTS REPORTS NOTHING AT ALL.** Guard *both*
sides of every comparison. Fixed; all three sections are now seen failing (hand-edit, deletion,
live drift + token change).

---

## §3 ITEM 3 — THE RE-POINT IS NOW A TABLE INSTEAD OF A GUESS

The scoping doc has said *"re-point the consumer-side python checks at the twin's model object"*
since §1.-69, and nobody could say what it cost — **because the twin had no model object.** The
line was blocked on an artefact, not a decision.

`export_twin_model_object.m` → `twin_model_object.json`: **129 endo (49 aux) / 47 exo / 240
param**, against production's 430/52/92/735. ⭑ The **240 cross-checks exactly** against Check V's
independently counted 240 live parameters.

Written to **production's own schema, deliberately** — divergence would turn a one-line re-point
into a rewrite. It **does not compile or solve**: it truncates `+consumption_joint/driver.m` at
the first `save([M_.dname...)`, which for the twin is the first line touching the build
directory (production cuts at `stoch_simul`; the twin has no such call).

**Two stale-build tripwires, and the second has no production analogue.** The `.mod` must not be
newer than the compile it is stamped onto — production was bitten by exactly this live on
2026-08-04, emitting a pre-edit count under a post-edit hash. And because the twin's `.mod` is
**GENERATED** by `build_joint.m`, it must also not be **older than any block file**: a
regeneration that never happened would leave the object describing a superseded model **while
hashing perfectly clean**.

### The costed table

| check | verdict | why |
|---|---|---|
| `check_appendix_tables.py` | **READY** | path edit |
| `check_appendix_b.py` | **READY** | path edit (also reads the compiled equation JSON) |
| `check_paper_dims.py` | **READY** | path edit |
| `check_zero_loaded.py` | **READY** | path edit |
| `check_target_convention.py` | **N/A** | reads `au_pac.mod` **directly** — a larger change |
| `check_satellite_fidelity.py` | **N/A** | **collapses** at cutover by scoping §6 |

**⚠⚠ AND SCHEMA-READY IS NOT SEMANTICALLY READY** — listed per check in the tool's own output,
because conflating the two is how a "one-line re-point" becomes a silent content change.
Appendix C/D would describe **240 parameters instead of 735** (an editorial decision, not a path
edit); `check_paper_dims` goes **RED** until the RDP is rewritten; Check J's zero-loaded sweep
needs **re-scoping**, not re-pointing, because the twin mints its expectation vectors at build
time rather than transplanting frozen literals.

---

## §4 ⚠⚠⚠ THE SWEEP'S FIRST DRAFT ASKED THE EASY QUESTION AND GOT A WRONG ANSWER

It decided "does this check read a model object?" by asking **"does the file contain the string
`model_object.json`?"** — and returned **READY for `check_target_convention.py`, whose own line
89 says it *"reads au_pac.mod only (no model_object.json)"***. The match was a **comment**.

That is **CLAUDE.md's documented `find_dead_names` failure, reproduced in a new place**: *"is
this name mentioned in any of 391 sources?"* is a different question from *"does an equation read
it?"* — and the first is the one you ask **by accident**, because it is the one that is easy to
write.

**A READINESS VERDICT FROM EVIDENCE THAT WAS NEVER GATHERED IS WORSE THAN NO VERDICT.** Detection
now runs on the **AST**, with docstrings explicitly excluded (comments never enter the AST), and
the hand-maintained table is **cross-checked against it** — seen failing on a planted stale
entry, exit 1.

⚠ Note the shape: this is the **third** time this session that a check I wrote reached a verdict
on the wrong evidence — the LEG C read anchored on narrative text (§1.-119), the reproduction
control pinned to an overridden tolerance (§1.-121), and now a mention counted as a read. All
three were caught by controls rather than by care.

---

## §5 WHAT REMAINS, AND WHO OWNS IT

**With the principal:**
1. **PHASE** — §1.-120's memo §7 item 4: leave it blocking and red, demote it, or chase it.
2. **The solver-extension staging** — §1.-122 supplies the three facts: no number moves, one gate
   flag does, the control gap is closable.
3. ⛔ **THE CUTOVER ITSELF** — §4 items 2, 4, 5.

**Not started, by the driver's own gating:** §3(6) `hosts_real` (*"measure only if the principal
asks"*).

**Still unpaid, and untouched by any of this:** **D1's economics debt** — the gap-identified,
circular NAIRU (§1.-76). §1.-105 dissolved the *"+6 % boom"* as evidence for it; the debt is open.
