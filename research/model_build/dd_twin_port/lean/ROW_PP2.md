<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1: 3f741049191c (UNCHANGED — no model edit, no battery) | repo-head: 93aef530 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-12 -->
# ROW PP2 — NO *MEASURING RUN* WRITES THE CHECK Z PIN; THE ONE WRITER IS AN UNSTAMPED ONE-SHOT PATCHER, AND THE DEFECT IS WIDER THAN ONE FILE
Tag: PP2P (documentary + instrument investigation; no MATLAB, no battery, no `.done`, no guard edited, NO pin file touched)
Clauses: dd_twin/aux/STANDING_CLAUSES.md @ 2e6547d5fb1a
Files: research/open project issues.md, research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_PP2_evidence/pin_write_census.py, research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_PP2_evidence/pin_write_census_output.txt
Snapshot: research/model_build/dd_twin_port/lean/snap_PP2/
## Object
⛔ **NO `dd_twin/` FILE IS TOUCHED BY THIS ROW** — not a guard, not a pin (D1/D2, and D2's S4 disclosure). I recommended closing Check
PP's OPEN finding (`pin_provenance_pin.txt:25`) by "reclassifying the ratchet numbers" and the principal authorised it. **The
investigation killed it: the finding's stated basis is WRONG, its true basis NARROWER, the defect WIDER, and neither remedy is mine. OPEN.**
- ⛔ **THE STATED BASIS IS FALSE — the pin DOES have a writer.** `apply_0_7.py` binds it (`:16`), writes it (`:279`, `--apply`) and
  landed **9 `FRAGILE |` rows** in `f7e52ca8` (9 added, 0 removed), of which **6** still stand — 4 of the 10 live `FRAGILE` rows were
  later hand-changed/added. `:25`'s *"NO WRITER AT ALL (all ten referencing scripts only read it)"* and §1.-374 are stale on both halves: **13** referencing files, one writes it.
- ⭐ **THE TRUE BASIS, NARROWER AND SUFFICIENT:** no **measuring run** writes it — the one writer is a one-shot patcher with hand-transcribed literals and **no stamp** — so S4's stamp stays unavailable. The finding survives, on a different basis.
- ⭐⭐ **AND THE DEFECT IS WIDER THAN THIS FILE** (`ROW_PP2_evidence/pin_write_census.py`, re-runnable): **24 write pairs / 17 scripts**
  — **12 pairs / 9 one-shot `apply_*` patchers writing LIVE ratchet pins with NO stamp** (`apply_0_7`, `apply_2_1a` ×2, **`apply_2_3a` ×2**,
  `apply_2_6_pin`, `apply_2_6_build`, `apply_4a_b8_fx_phase`, `apply_4c_h3` ×2, `apply_r10p_wall`, `apply_3_1_3_2_joint`) and **12 pairs /
  8 others** (3 guards; the 3 exhibits' first-write/append branches; `repin_hy_row.m`+`repin_ruled_row.m` — the only verbs that stamp a re-pin of a LIVE row, reached only by idiom 5, and NOT `repin_hy_row_control.m`, whose writes are `tempname` fixtures). **Filed, not fixed.**
- **History is consistent:** **17** commits with a token, **5** without, **1** first-add (P7-exempt) = 23; the 17 are hand edits riding along with a token — **PP's own stated limit** — so co-occurrence is not evidence of a writer.
- **Route (a) "give it a writer" — NOT AVAILABLE TO ME, not impossible:** a routine writer is R3's *"slow leak"*; a **ruling-scoped
  armed** one is `repin_ruled_row.m`'s pattern — real work needing authorisation. ⚠ Corrected from a draft calling it impossible.
- **Route (b) "reclassify" — MECHANICALLY IMPOSSIBLE by design.** ADJUDICATED exempts the **whole file** and PP **fails closed** on one with a value-position row (**P9**, from the real `frozen_states_pin.txt` defect); this file has **25** of 67 live.
- **Route (c) a fourth class — REFUSED as a change I should not make:** an accepting path added to a guard whose predecessor
  (`check_stage` S4) *"took NINE designs and EIGHT had an accepting path"*, to suit my own row.
## Predictions
| # | prediction; ⇒ what else would produce it |
|---|---|
| D1 | no guard file is edited (`check_pin_provenance.py`, `check_equivalence.py`, `check_stage.py`) ⇒ a diff means I changed a guard to fit my case |
| D2 | **no pin file is touched at all** ⇒ any `dd_twin/` diff means the record went somewhere a guard governs |
| D3 | Check PP still PASSes, all **9** controls True ⇒ a change means this row reached behaviour, not just the record |
| D4 | the ratchet line is **UNTOUCHED** and stays **STRUCTURAL** ⇒ editing it, or marking it OK, would alter a live defect record to suit this row |
## Controls — each with what would make it fire
- **C1 — SEEN TO FAIL (my own instrument):** census v1 reported `writers~0` for **all 20** pins, including the two FX pins
  `repin_hy_row.m` demonstrably writes. A census missing two known writers establishes nothing.
- **C2 — SEEN TO FAIL, SAME DEFECT ONE LEVEL OUT, caught by the verifier:** v2 inspected three candidates **inside `dd_twin/`**; the real
  writer is in `research/`, invisible to that scope ⇒ the sweep is now repo-wide.
- **C3** `check_pin_provenance_control.py` — 9 cases including P9, route (b)'s refusal.
- **C4 — THE ROOT CAUSE FIXED, THEN EXERCISED:** v1–v3 were each wrong because each lived in prose with nothing re-runnable behind it. The
  census is a committed script printing its own scope limit — and a **fourth** error duly landed in v4 and was fixed IN it, not in prose.
## Kill clauses
None as kills: documentary, no model file, no battery, no guard, no pin. Clause 4 (any control fails ⇒ STOP) in full.
## VERDICT — documentary (`PP2P`)
| # | MET? + evidence |
|---|---|
| D1 | **MET** — no `dd_twin/` file is modified; the three guards are byte-identical to HEAD |
| D2 | **MET, after a corrected attempt — disclosed:** I first appended the measurement to `pin_provenance_pin.txt`'s STRUCTURAL line, assuming Check PP's ADJUDICATED exemption carried over. **It does not — `check_stage` S4 is a different guard with a different rule** (a changed live pin row needs a run-written stamp; no ADJUDICATED exemption for this file), and **S4 FAILED the row**, correctly. Reverted by file copy from `snap_PP2/` |
| D3 | **MET** — `CHECK PP: PASS`; controls **9/9 True** (P1–P9), unchanged from the pre-row baseline |
| D4 | **MET** — the ratchet line is byte-identical to HEAD and stays **STRUCTURAL**; the record lives in this row and §1.-399 |
**Controls.** C1 ✅ fired · C2 ✅ fired (same class, one level out) · C3 ✅ 9/9 · C4 ✅ the census is now an artefact.
⚠ **A THIRD AND THEN A FOURTH CENSUS ERROR, both caught by the verifier:** (3) filed figures "13 / 8 / ten / three" were wrong on every count
— `apply_2_3a.py` writes two live pins via a `chdir`+`save()` idiom my sweep did not spell. (4) the script ITSELF then missed the idiom that
writes the FX pins (a path bound at the call site, written through a parameter) and counted a `tempname` FIXTURE writer as live. Both fixed in the INSTRUMENT: **24 / 17 / 12 / 12**.
⚠ **THE OBJECT WAS RE-BASED after the verifier's STOP.** My first draft asserted *"no script writes `equivalence_pin.txt`"* and
endorsed §1.-374 and R38's ground (2) as standing unamended; `apply_0_7.py` falsifies both. **Nothing was committed under the
false claim**, and the amendment is appended as **R38a** — R38's ground (1) (do not pin looser than the model) is untouched and
sufficient alone, so its scope, falsifier and reversal are unchanged.
⭐⭐⭐ **WHAT THIS SETTLES.** The remedy Check PP and row 1.2b both named is unsatisfiable **as worded** — one route is a ratchet leak unless
ruling-scoped, the other refused by the guard's own P9 control — so the finding is not closeable by tidying. A real fix needs a
**ruling-scoped armed writer** or a **format change**, scoped by the census artefact (**12 patcher pairs**, not a prose list). The principal's;
until then R38-style per-landing adjudication is the only honest path (§1.-398). **OPEN, now measured on a corrected basis.**
