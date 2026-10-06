<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1: 3f741049191c | repo-head: adb82db6 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-12 -->
# ROW 7.2 — `check_three_regime.py`, the §1 scoreboard (instrument-only)
Tag: L49I (INSTRUMENT-ONLY — MATLAB-free, reads artefacts, runs nothing)
Clauses: dd_twin/aux/STANDING_CLAUSES.md @ 2e6547d5
Files: dd_twin/aux/check_three_regime.py, dd_twin/run_step.sh, research/model_build/dd_twin_port/lean/ROW_7.2.md, dd_twin/parity/class_bands.txt, dd_twin/aux/p_entries.py, dd_twin/aux/p_entries_report.txt
Snapshot: research/model_build/dd_twin_port/lean/snap_7.2/
<!-- ⚠ THE LAST THREE `Files:` ENTRIES ARE ROW 7.1's, NOT THIS ROW'S. The human commits (CLAUDE.md),
     so a multi-row session carries every earlier row's edits in the working tree and S1 sees them
     all. They are declared here to keep S1's scope claim TRUE rather than to claim authorship;
     7.1's own verdict is where they are adjudicated, and snap_7.1/ is their snapshot. -->

## Object
Driver §1: one machine-checked scoreboard per regime printing D1–D6, run at the end of every
battery and printed into the `.done` token. **The programme is finished when all six read PASS on
one battery.** Ratchets: D2's INSIDE count per regime (no-shrink, disclosure), D3 (kill), D5 (kill).

**WHICH LINES KILL, and the ground for each** — driver §2's clause table:
KILL = D1 (clause 1, solvability), D3 (clause 3′, the class-sign test that replaces production's
sign-flip kill), D5 (clause 1, the gate walls), D2's **2× edge only** (new clause 6), and D4's
**anticipation** clauses. DISCLOSE = D2's INSIDE percentage (portfolio exit test, §1.2), D4's
**ordering** clause, D6 entirely (R41's form).

⚖ **THE ORDERING CLAUSE IS WIRED AS A DISCLOSURE AND THAT IS A DEPARTURE FROM D4 AS WRITTEN.**
D4 says "MCE GDP trough shallower than R0 (dampening, WP2965 Figs 1–3)". Row 7.1 measured that
**the class is SPLIT on the fan's direction** — ECB-(RE)BASE dampens, both FR-BDF vintages amplify
(D §1.1's own ordering table, `#ORDER` block). Making one family's sign a wall is precisely what
driver §1.2 forbids. Taken under the standing autonomous-ladder delegation as **PROVISIONAL**, with
this paragraph as its ground and a one-line reversal path: delete the `#ORDER` handling and the
clause becomes a kill again. **Filed for the principal at the register entry.**

## Predictions
| # | prediction (band) | what else would produce this |
|---|---|---|
| P1 | ⭐⭐ **every kill can be SEEN to fire, and only on its own cause**: a 7-case self-test on synthetic band/table fixtures — clean (no kill) · stale (NOT MEASURED, not a failure) · AGREE sign flip (D3 kill) · **the identical flip on a SPLIT cell** (no kill) · a `#SIGN`-only flip (D3 kill) · a new beyond-2× cell (D2 kill) · **the same cell pinned** (no kill) | a guard never observed failing is not evidence. C4 and C7 are the controls that make C3 and C6 mean something: between C3 and C4 the only thing that differs is the SIGN COLUMN; between C6 and C7, the EDGE2X pin row |
| P2 | the live run reports **D2/D3 NOT MEASURED**, because `class_table_report.txt` (09-07) predates `class_bands.txt` v2 (09-12) — and reports it as STALE, **not as a failure** | a number computed against a different band file is evidence neither way. Printing a stale count as a result is how this repo's dominant failure mode enters an instrument |
| P3 | today's OPEN items ratchet rather than kill: PF wall **W3e** (row 11.2's object) and the two solve REFUSALs (`eps_c`/HY — row 7.4; `eps_pQ_nm`/MCE — §1.-347) print OPEN-KNOWN | a scoreboard that fails on day one on four known-open items is a scoreboard nobody reads |
| P4 | the ordering is read off the **class table**, one object and one convention across regimes; the three exhibits are printed **beside** it as a cross-check and R0's reads NOT PARSED **by design** (its exhibit has no `gdp_pct` leg — it walls against `yhat_au`, a GAP) | reading a gap into a level column to fill a cell is the object mismatch this programme has paid for repeatedly |
| P5 | wired into `run_step.sh` after the guard sweep, exit code **deliberately ignored** (`|| true`); no `.mod`, no pin ROW, `dynare/` clean | a scoreboard that gates the battery would make D2 a wall, which §1.2 forbids |

## VERDICT — 2026-09-12 (instrument-only; every number below is re-runnable)
| # | MET? | evidence |
|---|---|---|
| P1 | ⭐⭐ **MET, 7 of 7** | `python3 dd_twin/aux/check_three_regime.py --selftest` → `SELF-TEST: PASS (7 of 7)`: C1 clean · C2 stale · C3 AGREE flip KILLS D3 · C4 the identical flip on a SPLIT cell does **not** · C5 a `#SIGN`-only flip KILLS D3 · C6 a new beyond-2× cell KILLS D2 · C7 the same cell pinned is OPEN-KNOWN. ⚠ **Two defects in the fixture, both caught and both instructive.** *(a)* The first build **hand-typed** the synthetic verdicts, so a `-5.0` sat beside a typed `INSIDE` that the D2 leg never examined — C6's kill came from a **different cell** (`eps_i/imports_pct` HY at 4.0×) than the one C7 pinned, and C7 failed. Verdicts are now **computed from the band** inside the fixture. *(b)* C6/C7's pin carried no wall state, so both also killed on the live `D5`/W3e and C6's "a kill fired" was not evidence the D2 leg fired at all; `pin0` now carries the **live** open-wall and open-refusal sets, read from the gate reports, never typed. ⇒ **a fixture whose own output disagrees with itself is a second bug, not a test** |
| P2 | **MET** | live run: `⛔ STALE: the class table (09-07 15:52) is OLDER than class_bands.txt (09-12 17:50)`; D2 and D3 both print **NOT MEASURED**, and the report says in terms that this is not a failure verdict. 165 cells parse cleanly, so the parser is exercised even when the count is withheld |
| P3 | **MET** | `PF wall W3e  False` and the two REFUSALs print; with no pin file yet the run reports **BASELINE** and cannot kill. `D1: PASS`, `D5: BASELINE — 1 wall recorded OPEN`. Exit code **0** |
| P4 | **MET** | ordering read from the class table's `eps_i/gdp_pct` row (one convention, three regimes); exhibits printed beside it — **R0 NOT PARSED by design**, `monetary_irf_report.txt` has no `gdp_pct` leg and its `yhat_au` is a GAP. MCE −0.4172, HY −0.7134 from the exhibits' own GDP rows |
| P5 | **MET** | `run_step.sh` runs it after the guard sweep with `|| true`; `check_stage.py 7.2` **PASS** (S1 6 declared / 4 modified, S4 no pin row, S5 `dynare/` clean) |

**Clause line:** clauses 1–5 **NOT MEASURED** (instrument-only, no battery). ⚖ **LAND.**
**Pins:** `dd_twin/aux/three_regime_pin.txt` is **NOT written yet** — `--repin` is a hand action and
the first honest pin needs a **non-stale** class table, which row 7.4's battery produces. Until then
every ratchet reports BASELINE, which is the correct state and is printed as such.
**Departure recorded:** D4's ordering clause is wired as a **disclosure** on row 7.1's measurement
that the class is SPLIT on the fan's direction. PROVISIONAL under the autonomous-ladder delegation;
filed for the principal in the register entry with its one-line reversal path.
**Next:** 7.3 (the ruling: STANDING_CLAUSES v2).
