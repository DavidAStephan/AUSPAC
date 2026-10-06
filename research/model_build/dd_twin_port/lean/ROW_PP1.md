<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1: f0d889d0778b (UNCHANGED — no model edit, no battery) | repo-head: 5cf6cf35 | written: 2026-09-08 -->
# ROW PP1 — CHECK PP: PIN PROVENANCE, POST-COMMIT
Tag: (none — instrument only; no model change, no battery, no scored number touched)
Clauses: dd_twin/aux/STANDING_CLAUSES.md @ 2e6547d5fb1a
Files: dd_twin/aux/check_pin_provenance.py, dd_twin/aux/check_pin_provenance_control.py, dd_twin/aux/pin_provenance_pin.txt, dd_twin/aux/run_guard_sweep.sh, dd_twin/aux/belief_fidelity_pin.txt, dd_twin/aux/cherrypick_pin.txt, dd_twin/aux/claim_names_pin.txt, dd_twin/aux/coverage_map_pin.txt, dd_twin/aux/coverage_pin.txt, dd_twin/aux/equivalence_pin.txt, dd_twin/aux/frozen_states_pin.txt, dd_twin/aux/fx_phase_pin.txt, dd_twin/aux/fx_q1_pos_pin.txt, dd_twin/aux/identity_history_pin.txt, dd_twin/aux/kappa_live_pin.txt, dd_twin/aux/ledger_freshness_pin.txt, dd_twin/aux/minted_loadings_pin.txt, dd_twin/aux/param_shadow_pin.txt, dd_twin/aux/provenance_pin.txt, dd_twin/aux/twin_claims_pin.txt, dd_twin/aux/twin_irf_pin.txt, dd_twin/aux/twin_structure_pin.txt, dd_twin/aux/unit_bridges_pin.txt
Snapshot: research/model_build/dd_twin_port/lean/snap_PP1/
## Object — THE ONE ITEM §1.-375 FILED FOR THE PRINCIPAL, RULED AND BUILT
`check_stage` **S4 asks a PROCEDURAL question — *"did a RUN write this row?"* — and answered it from
IN-FILE EVIDENCE A HAND CAN ALSO WRITE.** That framing cannot be patched safe: **S4 took nine designs
and eight had an accepting path** (§1.-375). The cure and its position were named by the verifier and
filed rather than taken: the obligation belongs where the evidence is **not a string in the file being
guarded**, and the only such evidence is **the COMMIT** — which S4 cannot see, because **S4 runs before
the commit exists.** ⇒ a second guard, post-commit, at Check O's position. **The model is not touched:**
`mod_sha1 f0d889d0778b`, `dynare/` clean, no battery, no scored number.
**CHECK PP:** a **MEASURED** pin row may change only in a commit that **also carries a battery token**.
⛔ **WHAT IT DOES NOT DO, said before the result, because the last nine designs were each over-claimed
once:** it does **not** make a bad pin change impossible — someone running a battery anyway can still
hand-edit a row and commit both together. What it buys is narrower and real: **(1)** a pin change in a
commit with **no battery at all** — the ordinary shortcut — is caught; **(2)** it is **retroactive and
cheap**, so a change must survive **every future sweep**, not merely the day's gate; **(3)** it is
**post-commit**, so it cannot be satisfied by editing the working tree.
**THE CLASSES ARE DECLARED, NOT INFERRED.** Every pin file now carries `# PIN-CLASS:` —
**MEASURED** (a run writes it ⇒ token required) · **ADJUDICATED** (a verdict no run can write ⇒ exempt,
and the exemption is **printed**) · **MIXED** (governed row by row on a **mechanical** selector). ⛔ It
**FAILS CLOSED** on a file with no declaration. Reading a rule from header prose is the fail-open defect
that cost S4's design v4, and it is not repeated here.
## What the inventory found — RUN FIRST, which is §1.-375's own lesson
19 pin files: **5 MEASURED, 7 MIXED, 8 ADJUDICATED, 0 UNDECLARED**. Across all history, **88 commits
changed a pin file and 25 carried no token**; after class and live-row filtering, **4 findings**.
⭐ **THREE OF THE FOUR WERE A DEFECT IN MY OWN RULE, NOT IN THE REPO** — `fc2546a1`, `70cbc41a` and
`0f27270f` each **ADD** the pin file, a newly built guard's first pin, so the token that wrote it could
not have existed. **Fixed mechanically in the check** (git's own `A` status), **not adjudicated into the
ratchet**: a false positive caused by my own selector is a defect in the selector, and only a real
finding should cost a ratchet line. ⚠ **The first selector was worse and I replaced it rather than
ratchet it:** "contains a digit" fired on **13 verdict rows whose NOTE text carries numbers**; the right
selector is a **value position** — a pipe-delimited field that is *entirely* a number — still mechanical,
far more precise.
## Predictions
| # | prediction; ⇒ = what else would produce it |
|---|---|
| N1 | the class of every pin file is **declared and machine-read**, 0 UNDECLARED ⇒ any UNDECLARED file must FAIL CLOSED, not be inferred |
| N2 | the history sweep finds a **small, adjudicable** number of MEASURED-row changes with no token ⇒ hundreds would mean the invariant was never the repo's practice and PP is a ratchet over noise, not a guard |
| N3 | **PP is complementary to S4, not redundant** — it catches at least one thing S4 structurally cannot ⇒ if it catches nothing S4 doesn't, it is not worth its weight |
| N4 | controls: a MEASURED change without a token is **DETECTED**, the same change with one is **ACCEPTED**, and an undeclared file **FAILS CLOSED** — all three seen |
## VERDICT
| # | MET? + evidence |
|---|---|
| N1 | **MET** ⇒ `~ PP inventory: 20 pin file(s) -- 5 MEASURED, 7 MIXED, 8 ADJUDICATED, **0 UNDECLARED**`; control **P3** strips a `PIN-CLASS` line and the check **FAILS CLOSED** |
| N2 | **MET** ⇒ 88 pin-changing commits, 25 tokenless, **4** findings after class+live-row filtering, **3** of them my own selector's fault and fixed in code, leaving **ONE** ratchet line |
| N3 | **MET, and more sharply than predicted** — see settle 1 |
| N4 | **MET** ⇒ **9/9 controls**, including **P1 DETECTED**, **P2 ACCEPTED**, **P3 FAILS CLOSED**, and **P8** a negative control showing the asserts can pass |
**Clause line.** No clause is engaged: **no model change, no battery, no scored number, `dynare/` clean**
(clause 1 NOT MEASURED, and that is clause 1's own word for a row that runs no battery — used correctly
here, unlike the borrow §1.-375 records). Clause 4: **9/9 controls fired**, three of them FAIL-CLOSED cases seen to fail. ⚖ **LAND.**
**Settles:**
1. ⭐⭐⭐ **CHECK PP CONVERGES ON ROW 1.2b's FINDING FROM THE OPPOSITE DIRECTION.** ⚠ *Converges*, not *independently confirms* — it is **one fact seen twice**: S4 hit it as *"the condition is unsatisfiable"*, PP as *"the token cannot exist"*, and the missing writer is the same. That is **corroboration that the defect is STRUCTURAL**, not a second independent sighting, and the first draft of this line overstated it by a hair. Its one surviving finding is `87471916:equivalence_pin.txt`, §1.-166's hand re-adjudication of Check Z's pin, which moved the measured `UNPORTED | ib_nm | 7` with no token. **It is not a shortcut:** `equivalence_pin.txt` **has no writer at all** — all ten referencing scripts only read it (§1.-374) — so its measured rows **cannot** be run-written and this rule is **unsatisfiable** for them. That is **exactly** the defect row 1.2b filed against S4 and refused to widen S4 to hide. **Two guards built to different rules landing on the same structural gap.** ⚖ Ratcheted **STRUCTURAL/OPEN**, remedy unchanged: give the file a writer, or reclassify its ratchet numbers.
2. ⭐⭐ **THE INVENTORY WAS RUN FIRST, AND IT PAID IMMEDIATELY.** §1.-375's lesson was that three S4 holes were generalisations available from a file inventory nobody ran until round nine. Run first here, it produced the class map, the 88/25 history counts, and — via the first selector's 13 false positives — the evidence that "contains a digit" was the wrong selector **before** it was shipped rather than after. ⇒ **the inventory is not paperwork; it is the cheapest defect-finding instrument in this repo.**
3. ⚠ **AND PP INHERITS ONE HONEST LIMIT, STATED NOT CLAIMED AWAY.** It binds a pin change to a **battery token in the same commit** — which a person committing both together satisfies. It is **not** unforgeable, and no in-repo guard can be. What changes is the **cost and the durability**: the ordinary shortcut (no battery at all) is caught, and every past change stays auditable, so a shortcut must survive every future sweep rather than one gate on one day. ⛔ **The claim that a guard "cannot" be circumvented was falsified three times in §1.-375 and is not made again here.** ⚠ **AND ONE THING PP CANNOT SEE, BY DESIGN NOT OMISSION:** its own ratchet `pin_provenance_pin.txt` is classed **ADJUDICATED**, so **adjudicating away a PP finding is itself exempt from PP**. That follows the doctrine every ratchet here follows — a verdict is not run-writable and the protection is that the entry is **printed** — but it is the one place the guard cannot watch its own escape hatch, and it is recorded as deliberate rather than left to be found.
4. ⛔⭐⭐⭐ **AND I SHIPPED THE SILENT EXEMPTION I HAD NAMED AS THE WORST FAILURE MODE — IN A CHECK BUILT TO STOP CLASSES BEING READ FROM PROSE, I READ ONE FROM PROSE.** `frozen_states_pin.txt` was declared **ADJUDICATED** from its header line *"EXPECTED|state|reason — a verdict"*, which describes **one of its two row shapes**. Its own FORMAT block declares the other, and it carries **six `SHARE` rows that are COMPUTED and monotone-ratcheted** (`check_frozen_states.py:184`, `pct > pinv + SHARE_TOL`). `ADJUDICATED` skips the file **whole**, so raising a SHARE ceiling to make Check F pass would have needed **no battery token** and PP would have printed an **exemption** rather than a finding. ⇒ reclassed **MIXED** (the existing selector partitions it correctly, 6 measured / 1 verdict), and — the part that matters — **the declaration is now CHECKED AGAINST THE ROWS: an ADJUDICATED file carrying a value-position row FAILS CLOSED** (control **P9**, the one control here that reproduces a **real** defect rather than a synthetic). ⭐ **And the reclass costs nothing historically — with the weight of that claim visible:** re-derived from `git` rather than from PP reporting on itself, **exactly ONE commit has ever moved a SHARE row** (`d7b82d99`) and it **added `M4C.done`**. ⚠ **n = 1**, so this is not evidence about a *practice*; it is one observation, and the one other commit touching this file moved an `EXPECTED` verdict row, correctly filtered. Only the class was wrong. **Four lines would have caught this before the verifier did; they exist now.**
5. ⚠ **TWO TIGHTENINGS AND ONE LIMIT, from the same read.** The token test accepted **any** `.done` in the commit, so **re-committing an old token — no battery at all — licensed a measured pin change riding along**; it now requires the token to be **ADDED** by that commit. A **merge** commit prints no file list under `--name-status`, so a pin change landing via one would have been skipped **silently**; it is now **reported**. ⚠ **Stated limit:** the MIXED selector reads pipe-delimited fields, so a **pipe-less measured row in a MIXED file** would be missed — none exists today (both pipe-less files are ADJUDICATED name-sets with **0** value-position rows, now asserted), and the check **prints this limit every run**. **Next:** TIER 1 — `W1.1` ARM C, with a clean tree.
