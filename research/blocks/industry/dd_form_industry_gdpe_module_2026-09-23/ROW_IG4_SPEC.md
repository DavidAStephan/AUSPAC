# ROW IG4 — ownership of dwellings is pure capital: `au_kappa_qh = 1` (register §1.-548; the principal's goal P-5 / G7)
<!-- written 2026-09-23 BEFORE the build; model of record consumption_joint.mod 775c44c4f51f (L120A, commit d9973b97).
     CADENCE, the principal's instruction for this row: "don't re-run the whole battery, just the small one" -- Tier 0 + Tier 1 (the mini)
     only. The row is therefore BUILT, not LANDED: R73's rule stands (a row lands on a Tier 4 token), and the ledger says so. -->

**Written for:** the session that builds IG4 and the principal reading the result.

## The change
`AU_Q_DW = exp(κ·AU_KDW_L(−1) + (1 − κ)·AU_ELS_L + AU_YHAT_DW_GAP + AU_QADJ_DW)` with κ = `au_kappa_qh` **IMPOSED at 1**, where it was READ as
production's 0.95. Ownership of dwellings employs no labour (G7). PEER-A has capital elasticity exactly 1 (`gdwt = xrgdwt·cre`,
`cre = xrcre·kdw(−1)`), and production's own comment on 0.95 is "~1". The `(1 − κ)·AU_ELS_L` leg stays WRITTEN as a zero (the repo's
convention). The consumption rent/non-rent split is NOT part of this row (§1.-534: it is already in the demand accumulator). One source:
`supply.m` imposes the value, and `build_sector_layer.m` reads the supply block's COMPILED value for the dwellings history, not production's.

## Predictions — WHAT to measure (Tier 0 R0 + the mini, three regimes)
- **P1 History:** pilot ALL PASS; `AU_QADJ_DW` absorbs the removed labour leg on history, so every other history is byte-identical.
- **P2 The labour-supply test (the row's real test):** on the permanent productivity arm (`eps_eff_bar`), dwellings output moves ONLY through
  `AU_KDW_L(−1)`, so ΔQ_DW at Q1 = 0 exactly (it was 0.05 × Δ ELS); later it moves with the stock.
- **P3 LR1 / LR2 still scale dwellings** through the stock (the mini's population and productivity arms; LR walls ±0.05). ⚠ With κ = 1 the
  launch catch-down of dwellings becomes all capital, so re-read the no-shock dwellings share (IG1s: 8.52 → 8.08 %).
- **P4 Re-calibration** converges on YUP, NADD and MUP; the discrepancy wall holds; the guards stay at Z and Q only, apart from the
  coverage re-base below.

## Coverage (a departure written where it is made)
`dln_y_star_dw_rep | AU_DLN_YSTAR_DW_REP` PORT → PARTIAL (κ = 1 against production's 0.95). The COVERAGE ratchet re-based 160 → 159 by this
register entry.

## Kill clauses
Pilot FAIL; P2 fails (dwellings move at Q1 on a labour-supply shock); a mini FAIL or MOVING row on LR1/LR2; the discrepancy wall; a guard that
passed on L120A failing for a reason not named here.

## Not changed, disclosed (carried from §1.-533)
`AU_KDW_L` adds `au_g_y` on history, where its state is a deviation from 0.75, so its history understates dwelling-capital growth by
0.197 pp/q. `AU_QADJ_DW` absorbs it and it never reaches the projection. It is not re-based here: that would change a history, which is a
Tier 4 matter.
