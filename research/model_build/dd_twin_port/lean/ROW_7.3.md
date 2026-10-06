<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1: 3f741049191c | repo-head: adb82db6 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-12 -->
# ROW 7.3 — THE RULING: `STANDING_CLAUSES.md` v2, clause 3′, and what is retired with clause 3
Tag: L49I (INSTRUMENT + RULING — no `.mod` change, no battery owed)
Clauses: dd_twin/aux/STANDING_CLAUSES.md @ 2e6547d5
<!-- ⚠ THE CITATION IS THE **v1** SHA DELIBERATELY: this row is the one that appends v2, so it is
     written under v1 and cannot cite its own output. check_stage S2 was taught at this row to
     accept a cited sha that is a PAST VERSION of the file in git history, printing it as such --
     otherwise an append-only file's own append would retroactively falsify every prereg written
     before it, which is S2 punishing the discipline it exists to enforce. -->
Files: dd_twin/aux/STANDING_CLAUSES.md, dd_twin/aux/clause3_scan.py, dd_twin/aux/check_stage.py, dd_twin/parity/class_bands.txt, dd_twin/aux/check_three_regime.py, dd_twin/run_step.sh, dd_twin/aux/p_entries.py, dd_twin/aux/p_entries_report.txt, research/model_build/dd_twin_port/lean/ROW_7.3.md
Snapshot: research/model_build/dd_twin_port/lean/snap_7.3/

## Object
Driver §2. The acceptance criterion becomes **class conformance**; **clause 2 → disclosure ratchet**,
**clause 3 → 3′ (class-sign)**, **new clause 6 (D2's 2× edge)**; clauses 1, 4, 5 unchanged. The R8
block and the FRAGILE/lobe machinery are retired **with** clause 3, because every one of them is a
*qualification of the production-certificate sign test being replaced*. Phase 3 un-parked; the
three-revert park rule retired (a phase parks on a principal ruling only).

⛔ **APPEND, NEVER EDIT.** `STANDING_CLAUSES.md`'s own header says editing clause 3's text takes a
register entry and never a quiet fix. v2 is **appended**; v1 stays byte-identical as history, and
the v2 block says line by line what it supersedes.
⛔ **THE OLD MACHINERY IS DEMOTED, NOT DELETED** (CLAUDE.md: a superseded tool that still runs is a
hazard; one that checks itself against the authoritative artefact is not). `clause3_scan.py` keeps
computing and printing the v1 verdict as the **production-parity disclosure** — it is the evidence
trail for six reverts (§1.-321, -369, -378, -385, -394, -396) and deleting it would make those
verdicts unreadable — and the file's **kill** now comes from clause 3′.

## Predictions
| # | prediction (band) | what else would produce this |
|---|---|---|
| P1 | `clause3_scan.py` gains a class column reading **the same `class_bands.txt` `check_three_regime.py`'s D3 reads**, so the stage gate and the scoreboard cannot disagree about what the class says; it prints a `CLAUSE 3'` verdict and returns on that, with the v1 kills printed as a disclosure | two instruments with private copies of the class consensus is the second-copy failure mode this repo is named for |
| P2 | ⭐⭐ the standing class-sign OPENs it reports are **independently corroborated**: every one should be a wrong-sign finding `D_cross_model_irf_comparison.md` §2 already records, written weeks earlier and never consulted by this code | if the scan invented violations, or missed ones D names, the reader is wrong. A clean 6-for-6 against an independent document is the strongest cheap validation available |
| P3 | a **standing** violation is an OPEN disclosure, not a kill: only a sign the stage **LOSES** kills | otherwise the first row after this one dies on somebody else's leg, and the clause set that reverted six sound ports is reproduced in a new coat |
| P4 | `check_stage.py` S2 accepts a cited sha that is a **past version** of the clauses file in git history, and still rejects an invented one | an append-only file's own append must not retroactively falsify the preregs written before it |
| P5 | no `.mod`, no coefficient, no pin ROW, `dynare/` clean; the 7.2 self-test still passes 7/7 and `p_entries.py` still PASSes after the band edits | a ruling row that moves a model number is not a ruling row |

## VERDICT — 2026-09-12 (scored under the **v1** clause set, which is the set this row replaces)
| # | MET? | evidence |
|---|---|---|
| P1 | **MET** | `clause3_scan.py`'s `class_signs()` reads `dd_twin/parity/class_bands.txt` — the same file, the same SIGN column and the same `#SIGN` block as `check_three_regime.py`'s D3. The token line is now `CLAUSE 3': PASS -- no kill` and the return value is clause 3′'s; the v1 kill list prints as *"WOULD HAVE BEEN a v1 clause-3 kill … now a DISCLOSURE"* (empty today) |
| P2 | ⭐⭐ **MET, 6 of 6** | the standing OPENs are `eps_g/cpi_inflation_yy_pp`, `eps_g/policy_rate_ann_pp`, `eps_s/policy_rate_ann_pp`, `eps_tot_perm/dwelling_investment_pct`, `eps_tot_perm/policy_rate_ann_pp`, `eps_wdr/business_investment_pct`. **Every one is a WRONG SIGN that D §2 records independently** — §2.2 "−0.039 %/q → WRONG SIGN" and "−0.056 → WRONG SIGN vs ECB"; §2.3's `eps_s` policy rate is the class table's own OPPOSED cell; §2.4 "+0.068 → WRONG SIGN" and "−0.048 → WRONG SIGN"; §2.5 "−0.134 → WRONG SIGN". Nothing invented, nothing D names omitted |
| P3 | **MET** | all six print `o OPEN … standing, NOT this stage's`; `CLAUSE 3': PASS`. A LOST sign would print `⛔ KILL … THE STAGE LOST THE SIGN` |
| P4 | **MET** | S2 on rows 7.1 / 7.2 / 7.3 (cited `2e6547d5`) and on the older row 5.2 (`10cca76e`) all print `a PAST version … ACCEPTED`; a sha that is no blob of the file still fails |
| P5 | **MET** | `check_stage.py 7.3` **PASS** (9 declared / 7 modified, S4 no pin row, S5 `dynare/` clean); 7.2 self-test **7/7**; `p_entries.py` **PASS** |

⭐⭐⭐ **THE ROW'S OWN NEW INSTRUMENT KILLED ONE OF ROW 7.1's DELIVERABLES, AND THAT IS THE HEADLINE.**
The first `clause3_scan` run under 3′ reported **seven** standing OPENs, and the extra one was
`eps_g/business_investment_pct`: twin **−0.7218** against an `AGREE+` band of `0.58..1.32`. It is not
a sign error. **−0.7218 is the twin's LATE lobe** (`equivalence_report.txt`: hump +0.61691 @Q28 vs
tail −0.72180 @Q15) while 7.1's BIPHASIC RULE had placed the band on the **EARLY** lobe, the larger
*class* magnitude — and D §2.2 scores the twin **INSIDE BOTH PHASES**. ⇒ **the band's lobe and the
twin's argmax lobe need not be the same lobe**, so on a biphasic leg the SIGN column must be `SPLIT`:
the class publishes *both* signs there and there is no single sign for 3′ to test. An `AGREE` would
kill **a lobe mismatch wearing a sign error's clothes**. Corrected in `class_bands.txt` before
landing (`eps_g/consumption_pct` and `eps_g/business_investment_pct` → `SPLIT`, the rule restated in
the BIPHASIC RULE header, and `eps_g/imports_pct` given the forward-looking caveat because the class
publishes one lobe there but production has a reversal peak "which no class model has").
⚠ **A magnitude rule and a sign rule are different rules and cannot share a lobe convention.** Row
7.1 had stated the magnitude half correctly and silently inherited it for the sign half.

**Clause line:** clauses 1–5 **NOT MEASURED** (no battery). ⚖ **LAND.** Pins: none.
**Rulings taken** (register §1.-405, each reversible by a register entry):
**R43** clause 2 → disclosure ratchet. **R44** clause 3 → 3′, the class-sign test, with the R8 block
and the FRAGILE/lobe machinery demoted to disclosure in place. **R45** new clause 6, D2's 2× edge.
**R46** the three-revert park rule retired; a phase parks on a principal ruling only. **R47** Phase 3
**UN-PARKED**, its re-lands being Phase-8 rows. **R48** (PROVISIONAL, 7.2's) D4's ordering clause is
a disclosure, on the measured ground that the class is SPLIT on the fan's direction.
**Next:** 7.4 (promote `class_table_probe` into `run_step.sh`), 7.5 (PF harness), 7.6 (`+ tp`).
