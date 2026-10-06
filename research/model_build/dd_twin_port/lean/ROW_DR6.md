<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1: 3f741049191c (UNCHANGED — no .mod, no coefficient, no wall; a GENERATOR edit only, the ROW_T6 class) | repo-head: e6381e03 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-12 -->
# ROW DR6 — THE PRINCIPAL'S TWO JUDGEMENTS: WIRE T6's MEDIAN RATCHET AS A *DISCLOSURE* RATCHET (R41), AND REFUSE THE 3.2 FX-Q1 RE-PIN (R42)
Tag: DR6P (documentary + one generator, the `ROW_T6` class; no MATLAB, no battery, no `.done`, no `.mod`, no coefficient, `dynare/` untouched)
Clauses: dd_twin/aux/STANDING_CLAUSES.md @ 2e6547d5fb1a
Files: dd_twin/aux/magnitude_scope.py, dd_twin/aux/magnitude_scope_report.txt, dd_twin/aux/magnitude_pin.txt, research/open project issues.md, research/model_build/dd_twin_port/ecb_ladder_2026-09-02/PROVISIONAL_RULINGS.md
Snapshot: research/model_build/dd_twin_port/lean/snap_DR6/
## Object
The principal asked for the two judgements §1.-402 left with them. Both are taken here, and **each turned on evidence that
contradicted the case as filed** — so neither is the answer I expected to give when I named them.
- ⚖ **R41 — WIRE IT, BUT AS A DISCLOSURE RATCHET, NOT A REVERT CLAUSE.** R29's stated reversal path is *"a register entry
  wiring the no-grow ratchet"*, so a register entry is the sanctioned mechanism, and §1.-357's own lesson — *"a ruling with
  no payload is a sentence"* — means it must ship wired. **Measured basis:** it changes **NO** historical verdict — under
  3.2 the median went **0.3229 → 0.3901** (§1.-386) and under 3.7 paired `Σ|lr|` rose (§1.-400); both rows reverted anyway.
  So it is not a wall retro-fitted to catch past rows. ⛔ **WHY NOT BLOCKING:** magnitude is **two-signed** (twin larger on
  55 legs, smaller on 48) and **22 of 125 legs are sign-wrong**, so a sign repair can legitimately worsen the median; a
  revert clause would create pressure to buy size, which **R-CUT-1 (§1.-357) forbids**. `R14(i)` stays intact: the ratchet
  pins and PRINTS, and a rise obliges an **adjudication in the landing verdict**, never a kill.
- ⛔ **R42 — NO LICENCE BEYOND R25/R25a/R30, AND BOTH GROUNDS I FIRST FILED WERE WRONG (verifier STOP, recorded not patched).**
  ⛔ **STRUCK as false:** *"the pin never bound — `fx_ok` TRUE, `fx_phase` HELD"*. The pin **DID** bind, and here is the
  measurement I first elided — `ROW_3_2_evidence/dryrun_pilot.log:6400`: `FX_Q1_POS_PIN: BREACHED -- irf_s(1) =
  +4.170741e-05 > pinned -4.124619e-02 + tol 2.000e-09 (fx_ok = false)`. Two different `fx_ok`s: R10-P's **window** predicate
  is true (Q1 dust licensed), the **pin conjunct** is false; I quoted §1.-386's *"predicate TRUE"* and dropped its
  *"(BREACHED unarmed)"*. ⛔ **WITHDRAWN as already occupied:** §1.-382's R17-trigger reasoning — **R25** was granted *on*
  §1.-382's ground (*"ONE adjudicated `FX_Q1_POS_PIN` re-pin for row 3.2 … R0 and PF rows only"*), with **R25a** its token
  and **R30** the HY regime, all three **unstruck and UNSPENT**; my first form named none and would have reversed them.
  ⭐ **WHAT SURVIVES, MEASURED:** 3.2's binding obstacle is **clause 3** — `eps_g/exports_pct` argmax AWAY; `eps_g/RER` t1b
  1→0 INVERTED, −0.00072 → **+0.0537** vs cert −0.1276, the leg that killed 3.1 twice; `eps_pibar_au/exports_pct` t1b 1→0 —
  with clause 2 103→105 / 22→20 both leavers unnamed and one kill in **R14(iii)'s class, refused three times**. **None
  touches `fx_q1_pos_pin`**, so R25's one-shot leaves every kill standing ⇒ **3.2 needs a re-specification, not a licence.**
⛔ **NOT TAKEN:** R14(iii), R37a's tolerance, un-parking Phase 3, re-attempting 3.2/3.2c/3.7, a routine writer for
`equivalence_pin.txt`, a fourth PIN-CLASS (this uses **MEASURED**, an existing class), T5.3's 20 rows.
## Predictions
| # | prediction; ⇒ what else would produce it |
|---|---|
| D1 | the median pin is **FIRST-WRITTEN** by the generator at **0.3229** — `ROW_T6`'s landed value — carrying `# PIN-CLASS: MEASURED` and a `PIN-CLASS-WHY`; Check PP **PASS** at **21** pin files and its control **9/9** ⇒ a missing PIN-CLASS line fails PP **closed**, and a flagged first-add would contradict P7 |
| D2 | ⚠ **NOT A WALL — the decisive one:** both arms of C2 exit **0** ⇒ a non-zero exit means I turned magnitude into a kill and breached `R14(i)` |
| D3 | wiring changes **no measurement**: the report still prints **103** sign-correct legs and **MEDIAN 0.323** ⇒ a moved number means the edit touched the statistic rather than adding a ratchet beside it |
| D4 | `check_stage.py DR6` **PASS** with **S4 "no pin file modified"** (the new pin is untracked at check time — P7's first-add class) and **S5 `dynare/` clean** |
| D5 | no ruling is reversed: `R14(i)`, `R14(ii)`, `R14(iii)`, `R29`, `R36`–`R38a`, `R39`, `R40` byte-identical; `PROVISIONAL_RULINGS.md` numstat **2 added / 0 deleted**; **0** struck rows ⇒ a struck row means I reversed a ruling to land my own |
| D6 | R42 cites §1.-382's refusal **verbatim** and §1.-386's `fx_ok` TRUE / `fx_phase` HOLDS ⇒ if the pin HAD bound, `fx_ok` would read FALSE at that dry run |
## Controls — each with what would make it fire
- **C1 — FIRST WRITE, mechanically checked:** the pin must be created by the generator with a PIN-CLASS line, and Check PP must PASS at 21 files with its control 9/9. A hand-written pin, or a missing class, is visible.
- **C2 — NEGATIVE, MUST BE SEEN TO FAIL:** the generator is driven against a **temp pin holding a LOWER median (0.3000)** — it must print **ROSE / ADJUDICATION REQUIRED**; and against **0.3229** — it must print **HOLDS**. If the low pin printed HOLDS the ratchet detects nothing and is decorative.
- **C3 — THE R14(i) CONTROL:** exit status **0** in *both* C2 arms. This is the control that proves the ratchet is a disclosure and not a kill; it fires the moment someone makes it block.
- **C4 — NO MEASUREMENT MOVED:** D3. The report's leg count and median must equal `ROW_T6`'s landed numbers.
## Kill clauses
⚠ **This row edits `dd_twin/` (a generator) and runs NO battery, so clauses 1 and 2 are reported NOT MEASURED, never "not
tripped"** — the STANDING_CLAUSES requirement. No `.mod`, no coefficient, no wall and no existing pin row is touched, so
no kill clause is reachable by construction. Clause 4 (any control fails ⇒ STOP) applies in full, including to C2/C3.
## VERDICT — documentary + generator (`DR6P`); every figure is a command's own printed line
| # | MET? + evidence |
|---|---|
| D1 | ⚠ **MET ON MECHANISM, MISSED ON THE VALUE — same cause as D3.** Pin FIRST-WRITTEN by the generator with `# PIN-CLASS: MEASURED` + a WHY line; **Check PP PASS at 21 pin files** (6 MEASURED), control **9/9**. But the value is **0.3269**, not the **0.3229** pre-registered: T6's 0.3229/0.323 is a **stale vintage**, so pinning it would have set the ratchet **TIGHTER than the model** — R37's stale-pin pathology inverted. The pin is right; the prediction was wrong |
| D2 | ⭐ **MET — THE DECISIVE ONE.** Exit **0** in **all four** C2/C3 arms, including the fixture reporting FAILS CLOSED. A disclosure ratchet, not a wall; `R14(i)` intact |
| D3 | ⚠ **MISSED, AND IT IS THE ROW'S SECOND FINDING.** Report prints **MEDIAN 0.327 · Q1 0.084** against HEAD's committed **0.323 · Q1 0.087**, membership identical (145 / 125 / 103 / 22 sign-wrong). ⭐ **The edit did not move the statistic:** re-derived **straight from `equivalence_legs.csv`, independent of both generators**, it is **0.3269 · Q1 0.0838 · Q3 0.6374** — exactly what the wired generator prints. The committed report was **STALE against the committed CSV** since `d90b909d` (§1.-393 ROW B2a: leg values moved, membership did not) ⇒ R29's standing "quote the median at each landing" was being met from a stale artefact, and wiring the pin exposed it |
| D4 | **MET** — `check_stage DR6` **PASS**: S1 **5 declared / 2 modified**, S3 **4 files == HEAD**, **S4 "no pin file modified"** (new pin untracked at check time, P7's first-add class), S5 **`dynare/` clean**; `dd_twin/` modified in exactly the three declared paths |
| D5 | **MET** — numstat **2 added / 0 deleted**; the added lines are **exactly** R41 and R42; **0** struck rows; R14(i)/(ii)/(iii), R29, R36, R37, R37a, R38, R38a, R39, R40 each **IDENTICAL** to HEAD at one occurrence; R41/R42 carry **4 pipes / 5 fields**, table unbroken (R40 → R41 → R42 → blank → prose) |
| D6 | ⛔ **REFUTED, AND IT IS THIS ROW'S MAIN PRODUCT — both defects were the VERIFIER's finding, not mine.** D6 asserted *"had the pin bound, `fx_ok` would read FALSE; it does not"*. **It does** (`dryrun_pilot.log:6400`, quoted in the Object). A **second, worse** defect from the same STOP: R25/R25a/R30 already grant this re-pin, unstruck and UNSPENT, and my R42 named none — it would have silently reversed three principal-delegated grants, **§1.-397's class a third time**, missed because I grepped "magnitude ratchet" and "A(iii)" but never the FX-Q1 object. Both corrected in place with the errors stated; the conclusion survives on clause 3 alone |
**Controls.** **C1 ✅** generator-written pin with a PIN-CLASS line; PP PASS at 21, control 9/9. **C2 ✅ SEEN TO FAIL as required** — ROSE at 0.3000, HOLDS at 0.3269, IMPROVED at 0.4000, FAILS CLOSED on two live MEDIAN rows. **C3 ✅** exit **0** ×4, the `R14(i)` property. ⚠ **C4 FIRED, and is ATTRIBUTED** — the measurement moved, but to the stale committed report rather than the wiring, proven by D3's generator-independent re-derivation. Under clause 4 a fired control is a STOP unless its cause is established; it is, and the cause pre-dates this row.
⚖ **LAND, R42 ON A CORRECTED BASIS.** **R42 re-scoped after the STOP:** no licence **beyond R25/R25a/R30**, which already grant this object for row 3.2 and remain unstruck and UNSPENT; §1.-382's R17-trigger ground is **withdrawn as already occupied** (R25 was granted *on* it), and the "pin never bound" ground is **struck as false** — the pin DID bind (`fx_ok = false` on its own conjunct). What survives is measured: 3.2's binding obstacle is **clause 3's three kills**, so **it needs a re-specification, not a licence**. **R41 wired but deliberately not blocking** — magnitude is two-signed with 22 of 125 legs sign-wrong, and a revert clause would create pressure to buy size that R-CUT-1 forbids. ⚠ **Owed, named, not done:** no harness invokes the generator, so R41's obligation stays the manual one R29 carries. No ruling reversed, no existing pin row touched, no `.mod`, no coefficient, `dynare/` clean; clauses **1 and 2 NOT MEASURED** (no battery).
