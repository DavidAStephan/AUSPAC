<!-- model-sha1: 54b06077eb05cb1d56583287b05b1028df2164e0 | repo-head: 22025129 | flags:  | written: 2026-10-21 -->
# PREREG SP.M4 — the cash rate's history equals the data (R291 queue item 4; audit M4; SCOPING_SP_M4_cash_rate.md)

Written 2026-10-21 before any run.

## The defect (measured on the record's dbase)
`build_dbase.m:341-352` builds AU_I_GAP = i_nom − AU_IBAR_bd with AU_IBAR_bd the anchor law (λ 0.985 toward i_ss 1.0491) iterated from the mean of the first
eight cash-rate quarters (1.302 %/q at 1993Q1); it does NOT save AU_IBAR_bd. `financial.m:316` then sets AU_IBAR's history to the CONSTANT au_iss_dom, and
`financial.m:756` builds the level AU_I_AU = AU_I_GAP + AU_IBAR (the identity, joint .mod :2441) — so the level misses the data by up to **0.253 %/q (≈ 1 pp p.a.)**
at 1993Q1, fading as the anchor decays (the audit's M4 figure, confirmed). AU_I_LH (the mortgage rate, audit M3) is generated from that level by its law.

## The row (`apply_SP_M4.py`)
build_dbase saves its anchor path as AU_IBAR (it IS the anchor law's own path, zero residual: production i_ss = au_iss_dom = 1.0491, λ 0.985 = au_lam_ibar_dom);
financial.m keeps it (asserting the law holds with a zero residual) instead of overwriting it with the constant. AU_I_GAP — the policy rule's object, the
belief VAR's state, the minted companions' input — is UNCHANGED; AU_I_AU becomes the data exactly; AU_I_LH's law history now reads the data cash rate. The
term-structure PV (AU_PV_I) reads (AU_IBAR(-1) − au_iss_dom) with a literal loading: that term, zero on history until now, carries the anchor's decay (0.25
%/q in 1993 → ~0.03 at launch) — reported. AU_IBAR's launch value moves 1.0491 → the path's launch value (≈ 1.08), so the baseline anchor decays from there.

## Bars (fixed now)
Clone + apply: pilot ALL PASS; C1 no declaration change; P1: max |AU_I_AU − cash rate/4| ≤ 1e-10 on the panel (the data from manual_data_quarterly.csv), the
anchor law's residual on AU_IBAR ≤ 1e-12, AU_I_GAP unchanged to 1e-12 against the record; REPORTED AU_IBAR at launch, AU_PV_I's change (max, at 1993Q1 and at
launch), AU_I_LH's change; then the ROW SCREEN (R284). A KILL → the principal.

## Addendum A (2026-10-21, after the first clone pilot) — a build defect; bars unchanged
The first clone pilot ABORTED in build_dbase.m:1396 ("the number of declared names does not match the number of variables"): build_dbase builds the dbase
from an explicit matrix of series matched to the name list by position, and the apply added AU_IBAR to the names only. The apply now adds the matrix column
beside AU_PITAR_EFF too; the clone is reset to its SP.H5F-a commit and the chain re-runs.

