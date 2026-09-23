# ROW IG1s — the history/projection SEAM in the two smoothed capital-growth states (register §1.-533). The principal: "fix seam first".
<!-- written 2026-09-23 BEFORE the build; model aef246367e2c (L117B). Diagnosis: ROW_IG1_DIAGNOSIS.md, correction section; register §1.-532. -->

## The defect `[stated]`
Two states smooth investment growth as a DEVIATION from the de-drift rate `AU_G_QNM` (0.75 %/q on history, production's; 0.5526 on the
projection, R69 — "it needs both eras", supply.mod's own comment):
`X = (1 − δ − G/100)·X(−1) + (δ + G/100)·(dlog I − G/100)` for `AU_K_DW_G` (dwellings, `I` = `AU_IH`) and `AU_K_G_G` (public, `I` = `AU_IG`).
At the first projection quarter the LAGGED state is still a deviation from 0.75 while the new input is a deviation from 0.5526, so the
smoothed GROWTH (state + rate) drops by (1 − δ − g)·0.197 pp/q in one quarter and the gap is then accumulated into the capital level.
Measured launch states (2026Q1): `AU_K_DW_G` −0.261 %/q (smoothed IH growth 0.489), `AU_K_G_G` +0.224 %/q (smoothed IG growth 0.974).

## The fix (one term per equation; law = history)
Re-express the lagged state on the current rate: `X(−1)` → `X(−1) + AU_G_QNM(−1)/100 − AU_G_QNM/100`. The term is identically zero whenever
the rate is constant — every history quarter (0.75 throughout) and every projection quarter after the first — so HISTORY IS UNCHANGED BY
CONSTRUCTION (Check H, pilot WALL 1) and only the seam quarter moves: the smoothed growth is continuous across the launch.
Edits: `blocks/supply.mod` (`AU_K_DW_G`), `blocks/fiscal.mod` (`AU_K_G_G`). `data/build_dbase.m` needs none (it builds both at 0.75, constant).

## Not changed, disclosed
`AU_KDW_L = lag + AU_K_DW_G + au_g_y/100` adds the PROJECTION rate even on history, where the state is a deviation from 0.75, so its HISTORY
understates dwelling-capital growth by 0.197 pp/q and `AU_QADJ_DW` absorbs it as a trend on history. It does not reach the projection
(the add-factor is held) and fixing it would re-base a history; `AU_K_G_L` already uses `AU_G_QNM` and is era-consistent. Left, recorded.

## Predictions — WHAT to measure (not outcomes; feedback memory)
- P1 History byte-identical: pilot gate ALL PASS, WALL 1 unchanged, Check H PASS.
- P2 Seam: `AU_K_DW_G` at projection Q1 moves by ≈ +(1 − δ_h − g)·0.197 pp and `AU_K_G_G` by the same — read off the drift diagnostic.
- P3 NOT behaviour-free: `AU_K_DW_USE` (= `AU_K_DW_G` + …) enters the demand accumulator `AU_Q_NM_DEM_L`, and public capital enters
  non-market capacity, so the no-shock path, the rebase calibration and possibly IRFs move. Measure the sector shares, the SD drift
  (IG0's report) and the calibration; the SD drift may shrink, vanish or change sign — dwellings and non-market capacity both RISE.
- P4 LR walls: the seam is a no-shock-path object; IRFs are deviations between two paths that share it, so arm deviations should move
  only through non-linearity. The battery adjudicates.

## Kill clauses
Pilot gate FAIL or any history change (P1); either goal broken (the unconditional solve closes gaps — the recalibrated terminal gaps must stay
at the disclosed scale; a permanent productivity shock scales the economy); any NEW D0 failure; a lost class sign not covered by R77.
