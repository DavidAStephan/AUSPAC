# DECISION RULE — PASS 38 (dd-twin driver STAGE 6: ⛔ THE CUTOVER)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-23 -->

**Pre-registered BEFORE any edit.** ⛔ **NOT EDITED AFTER THE RUN.** This is the project's
**terminal act** and it gets the most careful rule in the chain.

---

## §0 THE GATE — verified, item by item, before anything is sealed

Driver §3: *"6 must not start until 1–5 are each either DONE or carry a written DISCLOSED verdict."*

| stage | state | entry |
|---|---|---|
| 1 PHASE | **DONE** — 4 legs attributed, 0 demoted, phase stays RED | §1.-125 |
| 2 GUARD PARITY | **PARTIAL / DISCLOSED** — 12a/7b/9c + **4 (d) OPEN**, shortfall written | §1.-126 |
| 3 CONSUMER CHECKS | **DONE** — six verdicts, two re-scopings green | §1.-127 |
| 4 W3e | **DONE — DISCLOSED**, measured, wall untouched | §1.-128 |
| 5 DEBT LEDGER | **DONE** — 26 entries, nothing unclassified | §1.-129 |

**GATE MET.**

## §1 ⛔ WHAT THE CUTOVER IS, AND — MORE IMPORTANTLY — WHAT IT IS NOT

Driver §4 STAGE 6: *"Production is not deleted, disabled or edited. 'Handing over the role' is a
**recorded change of authority**, not a removal. The ll model must remain runnable as the reference
vintage — that is what the parity record is anchored to."*

**So this pass writes records and seals an artefact. It does not modify one line of `au_pac.mod`,
one production script, or one production gate.** ⚠ If any step appears to require editing
production, that is **S-2** and the pass halts.

## §2 THE FIVE ITEMS, IN ORDER, ONE CHANGE AT A TIME

1. **SEAL the frozen record.** Driver: *"refresh it against the final battery (reading what moved
   first)"*. ⭑ **VERIFIED BEFORE SEALING, NOT ASSUMED**: this session touched **no** battery report
   and **no** model source — the eleven reports are timestamped **09:22–09:56**, before the session
   began, and every one of the eleven tokens has been re-read verbatim at each stage. **Check W
   reports no drift.** So the reports on disk **are** the final battery and `--seal` is a seal, not
   a silent refresh. After this, drift is a **FAILURE**.
2. **Swap to the post-cutover gate list** (scoping §6 tail, quoted verbatim into the handover), and
   **retire Tier-3 Leg A and the frozen-literal drift class** with their written verdicts.
3. **Document the accepted losses** — the R1/R2 BK uniqueness certificate (§1.-68) and the absence
   of a blocking magnitude test (§1.-120) — **in the words the register already carries**.
4. **Archive the ll model as the certified reference vintage** — named, hashed, pointed at from the
   handover entry.
5. **The handover register entry** — one entry naming what the twin is authoritative for, every
   DISCLOSED debt, both accepted losses, and the frozen record's seal hash.

## §3 PREDICTIONS

* **P-1** `--seal` re-copies eleven files and flips `SEALED: no → yes`; the eleven SHA-256s are
  **unchanged** from the existing manifest, because nothing moved.
* **P-2** Check **W** stays **PASS** immediately after sealing (no drift), and its NOTE about being
  unsealed disappears.
* **P-3** ⭑ **Check W's own behaviour changes and I have not verified how.** The tool says sealed
  drift is a FAILURE; whether the *guard* reads the flag and changes its verdict text is
  **unmeasured**. Genuinely open. If it does not read the flag, the seal is **inert** and that is a
  finding, not a pass.
* **P-4** The archived ll vintage's hash equals the `model-sha1` this whole chain has stamped:
  `81152876c356c591092d579de017fe671ace2b20`.
* **P-5** No battery token moves; Checks T/U/V/X unchanged.

## §4 KILL CLAUSES

* **K1** ⛔ **If sealing would capture a report that this session changed, STOP.** The record is
  evidence for a *pre-cutover* battery; sealing a report altered by the sealing session would make
  the evidence circular. (Verified false in §2.1 — recorded so the check is on the record.)
* **K2** Any of the eleven battery tokens moves → **S-1**: revert, halt.
* **K3** Any step requires editing, deleting or disabling **production** → **S-2**: halt and report.
* **K4** Check T/U/V/W/X goes red → halt.
* **K5** ⭑ **THE SEAL DOES NOT MAKE ANYTHING GREENER.** If any token, wall or check becomes *more*
  favourable as a result of this pass, that is a regression by driver §7's own rule and must be
  reverted. A cutover **records** a state; it does not improve one.
* **K6** Nothing is committed, pushed, branched or stashed. **The human commits.** ⚠ The freeze
  tool's own docstring says to seal *"in the same commit as the handover register entry"* — **that
  commit is the principal's to make**, and this pass leaves the tree dirty as always.
* **K7** The handover entry may not state or imply **guard parity**. Stage 2 measured the twin's
  guard set **thinner by four sized items** and the entry must say so in those words.

## §5 MAY / MAY NOT

**MAY**: run `freeze_parity_record.py --seal`; write
`research/dd_twin_finish_2026-08-23/HANDOVER.md` and the archive record; update the three record
files and `dd_twin/README.md`.

**MAY NOT**: touch `dynare/` in any way; touch `dd_twin/model/`, `dd_twin/blocks/`,
`dd_twin/gates/`, `dd_twin/parity/` sources; pay any debt; re-run any battery item (the reports are
the sealed evidence); commit, push, branch or stash.
