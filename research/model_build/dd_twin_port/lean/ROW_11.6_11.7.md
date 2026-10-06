<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 0b349ca8 | twin mod_sha1: 8f25e86b9284 (the clean base) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-13 -->
<!-- ⚠ NO MODEL MOVED IN EITHER ROW: both edit dd_twin/probes/class_table_probe.m only, and the twin's
     mod_sha1 is the clean base's on both sides. Written 2026-09-13 12:43, ~5 min after `zsh dd_twin/run_step.sh L70R`
     was launched at 12:38:27. NO L70R artefact has been read at the time these predictions were written —
     only log mtimes were listed. Stated rather than concealed. -->
# ROWS 11.6 + 11.7 — two instrument defects in `class_table_probe.m`, found by row 8.1 attempt 3
Tag: L70R (the clean base) · Clauses: `dd_twin/aux/STANDING_CLAUSES.md` @ `888e3fbdd1` (v3)
Files: `dd_twin/probes/class_table_probe.m` (both rows), apply scripts
`research/model_build/dd_twin_port/ecb_ladder_2026-09-02/apply_11_6.py`, `apply_11_7.py`. **No `.mod`, no coefficient, no pin,
no tolerance.** Model files verified **bit-identical to HEAD** before either was applied.

## ⚠ SEQUENCING, AND IT IS THE POINT
Row 8.1 was **REVERTED FIRST**, on clause 3′, and verified bit-identical to HEAD on all ten tracked
files, **before either script was applied**. §1.-374's rule — *widening a guard to make a stage pass
is §4's forbidden move even when the guard is wrong* — is why. 11.7 removes one of the two clauses
that were blocking 8.1; doing it after the revert means it cannot have rescued it, and the register
records the order.
⛔ **The same reasoning is why clause 3′'s negligibility question was NOT taken** (row 11.8, filed):
P5 is a control **contradicting its own stated invariant**, which is objectively checkable; a NEGL
rule inside a kill clause is a judgement about what counts as economically negligible, and it would
have landed my own row.

## 11.6 — the probe must BUILD the hybrid model it scores
`class_table_probe.m:342` compiled `consumption_joint_hyb.mod` and never regenerated it. Its only
writer is `hyb_monetary_irf.m`, **last** inside `run_pf_battery.m` — a different MATLAB process, an
earlier leg of `run_step.sh`. Row 8.1 met the **loud** form. ⛔ The **silent** form is worse: a
**coefficient-only** change leaves every name list identical, so nothing throws and the HY column
**scores the previous model** — a wrong number rather than a stop, in the instrument D2/D3 are read
off. Fixed by removing the coupling, not detecting it: same builder, same arguments as the exhibit's,
provenance printed.

## 11.7 — P5's fifth conjunct is a parity-to-HEAD test inside an entry==exit control
P5 states *"THIS PROBE MOVES NOTHING -- entry == exit"*. Four conjuncts test that; the fifth,
`isempty(strtrim(legExit))`, demanded `equivalence_legs.csv`/`biphasic_legs.csv` be **clean vs HEAD**,
and those are rewritten by the shock and equivalence batteries **earlier in the same battery**. So P5
failed **by construction** on any live `.mod` row — clause 4 on every remaining row of the programme.
Measured on the archived **L51A** table as well as L70A: `mod_sha1 entry = exit` beside `untouched: 0`.
⭐ **Row 7.4's defect one conjunct over**, and row 7.4's own remedy is applied: the invariant is
asserted, the tree state printed and labelled, and conjunct 4 — the real invariant, computed since
row 5.2 and **never printed** — is now printed.

## Predictions for `L70R`
| # | prediction | a miss means |
|---|---|---|
| Q1 | the battery completes; `class_table_probe` does **not** abort; `P1/P2/P4/P5` all **PASS** and the token reads `CLASS TABLE PROBE …: PASS` | 11.6's builder call broke the probe |
| Q2 | ⭐ **11.6 is a NO-OP on the numbers**: with the PF battery having just run, the rebuilt hybrid is byte-identical to the inherited one, so **every HY cell equals L55R's** and the class table's HY column is unchanged from the committed (clean-base) report | a moved HY number means the probe had been scoring a *different* model than the exhibit — which would make the defect worse than filed, not better |
| Q3 | the scoreboard reads **D1 PASS · D2 12/13/15 (the pinned clean-base counts) · D3 PASS · D5 PASS**, i.e. the base is restored and 8.1's deltas are gone | a residue of 8.1 survived the revert |
| Q4 | ⚠ **11.7's fix is NOT exercised here and this is stated in advance.** On a clean tree the retired conjunct is true anyway, so `P5` would pass with or without the edit. Its evidence is the static control plus the two archived tables; **the next live `.mod` row is what tests it** | — |
| Q5 | Check O's two S2 findings (11.6/11.7 cite a battery token that did not yet exist) clear once `L70R.done` is written | — |

## VERDICT — battery `L70R`, 2026-09-13
| # | MET? | evidence |
|---|---|---|
| Q1 | **MET** | `CLASS TABLE PROBE …: PASS -- P1=PASS P2=PASS P4=PASS P5=PASS`; no `ABORTED` in any L70R log; `HY MODEL BUILT HERE (row 11.6; NOT inherited): mode=hybrid pac=0 fin.on=1 fin.H=40` |
| Q2 | ⭐ **MET, and this is 11.6's whole claim** | the class table is **byte-identical to the committed clean-base report on every cell** (the only diff lines are the run stamp and 11.6/11.7's own new provenance lines). The rebuilt hybrid equals the inherited one **when the chain is intact** — so the fix removes a dependency without moving a number |
| Q3 | **MET** | D2 **12/13/15 (+0/+0/+0)** against the pinned clean-base counts; **D1 PASS · D3 PASS · D4 PASS · D5 PASS**; `THREE-REGIME SCOREBOARD: NO KILL`. Guard sweep identical to `L55R` except Check O, which **improved** to PASS (its three findings were fixed by the 09:49 commit, not by this row) |
| Q4 | **MET as stated — the fix is UNEXERCISED** | P5 prints `[tree state, PRINTED not walled] those csvs clean vs HEAD: 1`, so the retired conjunct was true anyway and P5 would have passed with or without the edit. **Pre-registered**; the next live `.mod` row tests it |
| Q5 | **MET** | Check O PASS |

⚖ **BOTH LAND.** Clause line (v3): 1 clean · 2 no movement (the base is byte-identical) · 3′ PASS ·
4 clean (every control printed and passing) · 5 Check H PASS · 6 clean.

⭐ **AN UNPLANNED CONTROL ON §1.-414's OWN FINDING.** On this clean base the HY exhibit's Q200
classification reads **TERMINAL-ARTEFACT** again, where under row 8.1 it read **PHASE-PROPERTY**.
The instrument edits in these two rows are common to both runs, so **the classification moved with
the PORT and not with the instruments** — which is what §1.-414 claims and had not independently
shown.
