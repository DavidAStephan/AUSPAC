<!-- model-sha1: 8234b53d3a9392df8ef3697b71ffbb3510f90bbf | repo-head: 9a6d56f | flags:  | written: 2026-10-08 | written 2026-10-08 BEFORE apply_DB2_2.py ran anywhere | R-DB3 (a), §1.-740 -->
# Pre-registration: DB2.2 — native-versus-anchor tests printed per block (a reporting row; no value moves)

## §0 The object
Every behavioural coefficient the model carries as PORTED or CALIBRATED but that a block CAN estimate gets, in that block's report, an
`ANCHOR TEST` line: the native estimate, its standard error, its t-statistic AGAINST the carried value ((native − anchor)/s.e.), the sample
and the reading (memory `feedback_test_against_the_anchor`: a t against zero says nothing about whether the data reject the anchor). Where
the block has no estimator for a carried coefficient it prints `NOT ESTIMABLE HERE` and why. Helpers `auspac/anchor_test.m` and
`auspac/anchor_not_estimable.m`; the lines carry no `=`, so Check V reads none of them as a value line. **No value changes**; the adoption
rules (R89: |t| ≥ 1.96 against zero, conditional fits) are untouched — this row only adds the second statistic beside them.

## Build
`apply_DB2_2.py [--root] [--dry]` (anchors asserted once; sentinel `ROW DB2.2`): the five NLS blocks (business_inv, dwelling, employment,
mining, prices) capture `oo_.pac.<model>.student` right after the native fit and print three tests each; fiscal computes the classical s.e.
of its native OLS; imports, policy and wages print tests from the OLS t's they already compute; consumption and exports print
NOT ESTIMABLE HERE. The P49 chain rule: verified by `run_pilot.m` in a scratch clone (`tools/db2_2_clone.sh`), never by a single driver.

## Controls (clause 4) and STOPs
1. **STOP P1:** the clone pilot not ALL PASS or `PILOT: ABORTED`.
2. **STOP V (no value moved):** every line of every block report that carries `=` is byte-identical between the record and the clone
   (timestamps excluded); the joint `consumption_joint.mod` blob is IDENTICAL to the record's (8234b53d3a93). A different blob is a STOP:
   a reporting row may not touch the model.
3. **Control C-A (the helper's arithmetic):** on one block (employment) the printed s.e. equals |native / t| of the same native fit to
   print precision, and a native equal to its anchor prints t 0.00 (checked on the held `au_n_pac_L1` where the native differs: the sign of
   t vs anchor must match the sign of native − anchor).
4. After the live apply: Check V, Check D, Check PV-TAB (the provenance table regenerates; its classes do not change) PASS; the guard sweep
   VERDICT PASS; `battery_key.py` reports the eleven block `.m` files changed (the key moves; no battery is owed by R97 since the joint
   is identical — cite this prereg).

## REPORTED
The table of every ANCHOR TEST line across the eleven blocks (`evidence/db2/anchor_tests.md`): which carried values the AU data cannot
distinguish from the native fit and which they reject. Nothing is adopted from it; DB2.4/DB2.5 read it.
