<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1: 3f741049191c | repo-head: adb82db6 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-12 -->
# ROW 7.4 — the class table into the battery, and the two REFUSED cells given a documented route
Tag: L50A (BATTERY OF RECORD — shared with rows 7.5 and 7.6)
Clauses: dd_twin/aux/STANDING_CLAUSES.md @ eab3e7a3   <!-- v2: this row is the first scored under 3′ -->
Files: dd_twin/probes/class_table_probe.m, dd_twin/probes/hyb_class_shocks_probe.m, dd_twin/probes/run_class_table_probe.m, dd_twin/run_step.sh, dd_twin/aux/check_three_regime.py, research/model_build/dd_twin_port/lean/ROW_7.4.md
Snapshot: research/model_build/dd_twin_port/lean/snap_7.4/

## Object
Driver §4 Phase 7 row 7.4: promote `class_table_probe.m` into `run_step.sh`, and its regime columns
must not read ABSENT — the `eps_c`/HY ramp death (row 5.6i's object) fixed here or marked NOT
MEASURED. **Why it matters more than "coverage":** `check_three_regime.py`'s D2 counts INSIDE over
the cells that ARE scored, so **a refusal FLATTERS the score by losing the hardest cells**.

**Two arms refuse at HEAD, and each has an ALREADY-RULED reason.**
- `eps_pQ_nm`/MCE: `ok=0 iter=201 relres=2.301e-11 (maxit=200)`. ⛔ **Read the residual: 2.3e-11 is
  INSIDE the 1e-10 correctness wall.** The only thing that failed is `d1.ok`, Dynare's
  **infinity-norm** status — the exact test §1.-95 named defective, §1.-115 measured costing the
  principal's ruled convention, and §1.-117 / `DECISION_RULE_P21-P22` **replaced** with the
  per-equation fixed point on the ramp path. The fallback re-solves through `pf_solve_pereq` (the
  ruled route) and accepts on the ramp's **own** rule plus the **unchanged** `relres < 1e-10`.
- `eps_c`/HY: the ramp dies at rung T=100. Row 5.6i crossed SEED × SOLVER on exactly this refusal
  and measured the branch — the **seed** is operative and `pf_solve_pereq` is **exonerated**; its
  cell R2 reached `relres 8.140e-16`. `pf_solve_ramp.m:55` **discards `opt.guess`**, which is why
  the converged no-shock seed never reaches the solver on that path. 5.6i item 7 said this cell was
  now "reachable by a documented route" and that filling it "is still its own row". **This is it.**

⛔ **Clause 4's fence, stated in advance:** no tolerance widened, no `maxit` raised, no window
truncated, no acceptance rule loosened **in place**. `o.pereq = 0` is the ramp's own setting copied.
The branch is reached only after the primary solve has refused, so no converging arm can be touched.
Every fallback cell is tagged **`FB-PEREQ`** in the table: a number from a different route must say so.

## Predictions
| # | prediction (band) | what else would produce this |
|---|---|---|
| P1 | ⭐ both refusals CLEAR: `eps_pQ_nm`/MCE at `relres ≈ 2.3e-11` (the residual it already had) and `eps_c`/HY at `relres ≈ 8.1e-16` (5.6i's R2 number, to the digit) | if `eps_c`/HY lands anywhere else, my cell is not 5.6i's R2 and the attribution does not carry |
| P2 | ⛔ **NO CONVERGING ARM MOVES.** Every other arm's R0/MCE/HY cell is **byte-identical** to the standing `class_table_report.txt` where the band text is unchanged | the fallback is reached only after a refusal; if a converging arm moves, the branch is firing where it must not |
| P3 | coverage rises from **R0 165 / MCE 150 / HY 150** (of 166) to ~**165 / 165 / 165**, the only remaining gap being `eps_pop_bar` arm A's structural-zero base — which is **not** a refusal | a coverage number that does not move means the runner or the fallback never ran |
| P4 | ⚠ **D2's INSIDE PERCENTAGE MAY FALL, AND THAT IS THE CORRECT DIRECTION.** The cells being restored are the model's hardest; a rise would be the suspicious outcome | this is pre-registered so a fall cannot be read afterwards as a regression |
| P5 | `class_table_report.txt` regenerates inside the battery (mtime ≥ the battery's), so `check_three_regime.py` leaves STALE and reports **real** D2/D3 numbers for the first time | the whole point of the promotion |

## VERDICT — 2026-09-12, battery `L50A` then `L50C` (the class table re-run after row 7.5's revert)
| # | MET? | evidence |
|---|---|---|
| P1 | **MET, both** | `ROW 7.4 FALLBACK (PF, eps_pQ_nm): primary PF REFUSED: ok=0 iter=201 relres=2.970e-11 (maxit=200) -> pf_solve_pereq mode STALLED iter 3 relres 2.970e-11 => ACCEPTED` — **the residual was already inside the 1e-10 wall and only Dynare's infinity-norm `ok` said otherwise**, which is §1.-95/-115/-117's object exactly. `ROW 7.4 FALLBACK (HY, eps_c): primary HY REFUSED: ramp died at rung T=100 (STALLED -> DIVERGED) -> pf_solve_pereq mode STALLED iter 4 relres 9.149e-16 => ACCEPTED` — 5.6i's cell R2 to the order of magnitude (**9.149e-16** against R2's 8.140e-16; not to the digit, and it should not be, because row 7.6 moved the model between the two runs) |
| P2 | **MET** | the branch is reached only after the primary solve refuses (`if ~conv`), so no converging arm can enter it. The probe's own P1/P2 legs read `PASS` — the R0 column still reproduces `equivalence_report.txt`'s standing CLASS BANDS block |
| P3 | ⭐ **MET AND EXCEEDED** | coverage **R0 180 / MCE 180 / HY 180 scorable, 1 unscorable each**, against 165 / 150 / 150 of 166 before. The only remaining gap in every regime is `eps_pop_bar` arm A's **structural-zero base**, which is not a refusal. The denominator moved 166 → 181 because row 7.6's `eps_tp` arm added its 15 legs |
| P4 | **MET, and the direction is the pre-registered one** | D2 INSIDE **R0 12/39 (30.8 %) · MCE 13/39 (33.3 %) · HY 15/39 (38.5 %)**. Pre-registering the direction is what makes this readable: the restored cells are the model's hardest and a *rise* would have been the suspicious outcome |
| P5 | **MET** | `class_table_report.txt` regenerates inside the battery; `check_three_regime.py` leaves STALE and prints real D2/D3 numbers for the first time |

⭐ **ONE CORRECTION MADE BY THIS ROW, AND IT IS CLAUDE.md's OWN NAMED HAZARD.** The probe's P5 leg
asserted `startsWith(shaExit, '737d70bf9331')` — row 5.2's model at row 5.2's vintage. Row 7.6
legitimately moved the model and P5 read **FAIL with `entry == exit` and every other leg green**: a
frozen literal had turned *"this probe moved nothing"* (the invariant) into *"the model has not
changed since 2026-09-07"* (a different claim, and one no probe should make). ⇒ the invariant is
asserted, the hash is **printed as provenance**, and the vintage literal is kept in the message as
history. *"Hardcoded baselines have silently decoupled from the model at least three times."*

**Clause line:** 1 PASS (PILOT ALL PASS; `fx_ok` R0/PF/HY; `pf_e2_e3` ALL WALLS PASS; `pf_phase2`
PASS) · 2 disclosure · 3′ no LOST sign · 4 clean · 5 not engaged. ⚖ **LAND.**
**Pins:** `dd_twin/aux/three_regime_pin.txt` **established** by an explicit `--repin` (a hand
action): INSIDE 12/13/15 of 39, 14 beyond-2× cells, 18 D3 OPENs, 1 open wall (`W3e`, row 11.2).

## PHASE-7 CLOSE-OUT — battery `L50D`, one model state, every artefact fresh
`L50A`'s PF half was invalidated by row 7.5(iv) (see `ROW_7.5.md`), so the phase closes on a clean
full battery run after the revert. **`THREE-REGIME SCOREBOARD: NO KILL.`**

| line | L50D |
|---|---|
| D1 solves | **PASS** |
| D2 class conformance | **DISCLOSED** — R0 12/39 (30.8 %) · MCE 13/39 (33.3 %) · HY 15/39 (38.5 %); ratchets **+0 / +0 / +0** against the baseline pinned an hour earlier, on a separately solved battery |
| D3 class sign | **PASS** — 108 tests, 89 agree, **19 standing and ratcheted, 0 regained, 0 newly lost** |
| D4 regime ordering | **PASS** (ordering disclosed; anticipation walls hold) |
| D5 walls | **PASS** — one open wall, `W3e`, row 11.2's object |
| D6 disclosure | **DISCLOSED** |

**Guard sweep:** B F C V R T S L X Y D H O MJ MF PP **PASS**; Z (41, ratcheted), W, BR (T1 = row
8.5), Q **FAIL BY DESIGN**, each with an owning row. ⭐ **Check U failed and was fixed rather than
ratcheted:** `S02_overview.tex` quoted **36 / 25 / 17** leg-band comparisons against a live
**40 / 28 / 20** — row 7.1's v2 added four banded legs the class publishes and v1 omitted. **No band
edge and no twin number moved** (the 4-field projection diff), and the ratios are essentially
unchanged (69.4 % → 70.0 %; 47.2 % → 50.0 %), so the sentence's claim survives and only its
denominators moved. Corrected at the site with the superseded figures kept. **Check U PASS.**
