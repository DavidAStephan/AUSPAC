<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1: 3f741049191c (UNCHANGED — no model edit, no battery) | repo-head: 47a93949 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-12 -->
# ROW DR5 — THE DELEGATED RULINGS, AND TWO OF MY OWN RECOMMENDATIONS WERE ALREADY ANSWERED BEFORE I IMPLEMENTED THEM
Tag: DR5P (documentary; no MATLAB, no battery, no `.done`, no guard edited, NO pin touched, no `dd_twin/` or `dynare/` file)
Clauses: dd_twin/aux/STANDING_CLAUSES.md @ 2e6547d5fb1a
Files: research/open project issues.md, research/model_build/dd_twin_port/ecb_ladder_2026-09-02/PROVISIONAL_RULINGS.md
Snapshot: research/model_build/dd_twin_port/lean/snap_DR5/
## Object
The principal answered §1.-400 / §1.-401 with *"implement what you recommend, this is too complex for me to judge."*
⛔⭐⭐⭐ **THE ROW'S MAIN PRODUCT IS THAT TWO OF THE THINGS I RECOMMENDED WERE ALREADY ANSWERED** — found by grepping the
**class** before implementing, which is §1.-397's lesson holding one row later. A delegation to implement my
recommendations is not a licence to re-open a closed one, and it is not a licence to re-build a landed one either.
- ⛔ **(1) T0.2 IS LANDED, AND §1.-401 SAYS IT DOES NOT EXIST.** I was about to rule "T0.2's port-order map is the live
  work". It was built and landed at **§1.-379** (commit `3a2d0d0a`): `dd_twin/aux/port_order_map.py` +
  `port_order_map_report.txt`, tracked and clean, whose own controls read **C1 PARTIAL 71/71 · SUBST 60/60 ·
  ABSENT/DEFERRED 39/39 PASS**, **C2 33/33**, **C3 0 orphan blocks**, over 170 work-set rows in 121 SCCs. So the
  ABSENT sub-split I called "workflow prose only" in §1.-401 **is** artefact-checked, against `coverage_map_pin.txt`.
  §1.-401's *"T0.2's port-order map must be built first — it does not exist"* is **FALSE** and is corrected at §1.-402.
- ⛔ **(2) A(iii) IS ALREADY FENCED, SO REFUSING IT IS THE STATUS QUO, NOT A NEW RULING.** `R14(i)` — *"certified-quarter
  magnitude is a PRINTED DIAGNOSTIC, not a new kill"* — and **`R29`** (principal-delegated, §1.-385) — *"No magnitude kill
  (R14(i) stands); `magnitude_scope.py`'s median is quoted beside TOTALGAP/INSIDE in each landing verdict"*, whose stated
  **reversal path is "a register entry wiring the no-grow ratchet"**. A(iii) *is* wiring a magnitude ratchet into clause 2.
  ⇒ adopting it was never mine; **R39 records the fence and supplies the measurement R29 never had** (§1.-400).
- ⭐ **AND THE CARVE-OUT IS RECORDED, NOT INVENTED.** `ROW_T6.md` files the no-grow median-|ln ratio| ratchet (**0.3229**)
  as *"Proposed for the principal, not wired … (R14(i) intact)"*, and R29's reversal path names exactly that wiring. R39
  therefore refuses **A(iii)'s object only** — the summed `tiers_missed` statistic — and leaves T6's proposal untouched.
- ⭐ **(3) THE TIER 5 ROUTE IS ALREADY WRITTEN DOWN.** `CLOSEOUT_COMPLETION_2026-09-11.md` §6: *"the port's live remainder
  is Tier 5 on blocks the FX/employment chain does not feed — read the order off `port_order_map_report.txt`, and run
  every candidate through the dry run first."* R40 **adopts that** rather than inventing §1.-401's (a)/(b) binary.
⛔ **NOT TAKEN, and none of it is mine:** R14(iii) (refused ×3), R37a's tolerance, re-attempting 3.7 or building 3.2c, a
routine writer for `equivalence_pin.txt`, a fourth PIN-CLASS, T5.3's 20 ABSENT/DESIGN rows, wiring T6's median ratchet.
## Predictions
| # | prediction; ⇒ what else would produce it |
|---|---|
| D1 | **no `dd_twin/` and no `dynare/` file is edited** (`git diff HEAD --stat` on both EMPTY) ⇒ a diff means a rulings row reached behaviour |
| D2 | `PROVISIONAL_RULINGS.md` is **APPEND-ONLY**: numstat **deletions = 0**, exactly **2** rows added (R39, R40), and **R38/R38a byte-identical** to HEAD ⇒ any deletion is an append-only breach |
| D3 | **R39 reverses nothing.** No existing ruling row is struck; R14(i), R29 and R-CUT-1 stay byte-identical, and R39 cites them as its ground ⇒ a struck row means I reversed the principal's ruling to land my own |
| D4 | §1.-401's false sentence carries a **SUPERSEDED marker naming §1.-402**, and §1.-402 states the corrected fact (T0.2 landed at §1.-379, C1 71/71·60/60·39/39) ⇒ a silent edit of §1.-401 would hide that I filed a false claim |
| D5 | the two appended rows carry **4 pipes** each (the live 3-field convention, R30–R37a) ⇒ 7 header columns or a stray `\|` breaks the table |
| D6 | `check_stage.py DR5` **PASS**, S4 "no pin file modified" ⇒ otherwise the record went somewhere a guard governs |
## Controls — each with what would make it fire
- **C1 — SEEN TO FAIL, ON MY OWN PLAN:** I drafted R40 as *"T0.2 is the live work"* **before** running the inventory, and the landed artefact refuted it. A ruling proposed on an unchecked premise is precisely §1.-397's class. Recorded because it fired, not because it was avoided.
- **C2 — THE CLASS GREP, WHICH IS WHY C1 WAS CAUGHT:** A(iii)/"magnitude ratchet" was grepped against the register **and** `PROVISIONAL_RULINGS.md` before R39 was written; it returned **R14(i), R29, R-CUT-1**. Skipped, I would have presented an existing fence as a new ruling of my own.
- **C3 — TABLE INTEGRITY:** D5. An appended row with the wrong delimiter count is visible as a broken markdown table.
- **C4 — NEGATIVE, MUST NOT FIRE:** R39 must **not** be worded so as to fence T6's median ratchet. If a reader can take R39 as deciding T6's proposal, it is too wide and must be narrowed to `tiers_missed`.
## Kill clauses
None as kills: documentary, no model file, no battery, no guard, no pin. Clause 4 (any control fails ⇒ STOP) in full.
## VERDICT — documentary (`DR5P`); every figure below is a command's own printed line
| # | MET? + evidence |
|---|---|
| D1 | **MET** — `git diff HEAD --stat -- dd_twin/ dynare/` **EMPTY**. A rulings row reached no behaviour |
| D2 | **MET** — numstat **2 added / 0 deleted**: append-only. **R36, R37, R37a, R38, R38a all byte-identical** to HEAD (1 occurrence each, `diff` IDENTICAL), and exactly two rows were added |
| D3 | **MET** — **R14(i), R14(ii), R14(iii) and R29 are byte-identical**, and the diff introduces **0** strikethrough rows. R39 **cites** R14(i) and R29 as its ground and reverses neither; R-CUT-1 (§1.-357) is not touched |
| D4 | **MET** — §1.-401's false clause now carries **"[THIS LAST CLAUSE IS FALSE AND IS SUPERSEDED AT §1.-402…]"** (1 occurrence) and its NOT-AUTHORISED item carries **"[MOOT — T0.2 was already landed at §1.-379…]"** (1 occurrence); §1.-402 states the corrected fact with T0.2's own C1/C2/C3 figures. **Nothing was silently edited** |
| D5 | **MET** — R39 and R40 each print **pipes=4 / fields=5**, matching the live 3-field convention (R30–R37a), and the table reads R37a → R39 → R40 → blank → the "PHASE 3 STAYS PARKED" prose, unbroken. No bare `\|` was smuggled into either row's prose |
| D6 | **MET** — `check_stage.py DR5` **PASS**: S2 clauses `2e6547d5fb1a`, S3 snapshot **2 files == HEAD**, **S4 no pin file modified**, S5 `dynare/` clean |
**Controls.** ⚠ **C1 IS RETROSPECTIVE AND IS NOT A MECHANICAL CONTROL — corrected after the verifier's note, because calling it one flatters it.** What it reports is my own drafting history, which no command can falsify. Its **verifiable core, which is checkable**: §1.-401's false sentence *is* in HEAD (`47a93949`) and the landed artefact (§1.-379, `3a2d0d0a`) refutes it — that much is evidence; "I nearly shipped it" is testimony. **C2 ✅** the class grep returned **R14(i), R29, R-CUT-1**, which is why R39 is framed as recording a fence rather than inventing a ruling — verifiable by re-running the grep. **C3 ✅ MECHANICAL** — D5's pipe/field counts. **C4 ✅ MECHANICAL, NEGATIVE, DID NOT FIRE** — R39's scope paragraph names `tiers_missed` as its object and leaves T6's median ratchet as `ROW_T6.md` has it. ⇒ **the mechanically falsifiable controls here are C3 and C4**; C1 and C2 are a documented check and a piece of testimony respectively, and are labelled as such.
⭐⭐⭐ **WHAT THIS ROW ACTUALLY SETTLES.** Of the items I surfaced for the principal, **two were already answered and I nearly re-did both**: T0.2 was landed (so §1.-401 filed a false claim, corrected here one turn later), and A(iii) was already fenced by R14(i)+R29 (so refusing it is the **status quo**, and A3's contribution is the measurement R29 never had). The third, Tier 5, already had a written route in `CLOSEOUT` §6, which R40 adopts instead of my own binary. ⚠ **The general lesson, twice in three rows:** the class grep must precede the recommendation, not the implementation — at §1.-397 it caught a *closed* item, here it caught a *landed* one and an *already-fenced* one.
⚖ **LAND.** Two rulings appended (R39, R40), one register entry filed (§1.-402), one of my own entries corrected in place with a superseded marker. No ruling reversed, no pin, guard, ledger row, `dd_twin/` or `dynare/` file touched. **Nothing is built under R40 yet** — it names the route and the gate (`clause3_dryrun.sh` first), and deriving which blocks qualify is the next row's work.
