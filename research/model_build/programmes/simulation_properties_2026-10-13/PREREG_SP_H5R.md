<!-- model-sha1: ec19c2c2957a17f4ccebf542e815b72360b2194f | repo-head: f66e021 | flags:  | written: 2026-10-20 -->
# PREREG SP.H5R — H5 reworked: the accumulating A$ income objects at the EQUILIBRIUM real exchange rate (R288)

Written 2026-10-20 before any run. Antecedent: SP.H5 (PREREG_SP_H5.md; §1.-920), landed on the live tree but KILLED by SPH5L1 (D0: eps_pibar_au AU_NFA_GDP +0.33…+0.37
at T = 200 in R0/MCE/HY, tol 0.05, still moving; D2′: MCE eps_tot_perm consumption +0.87, 3.6× the far edge). The live tree keeps H5 applied (R288: "keep it
for diagnosis"); nothing is committed.

## Diagnosis (from the equations; `consumption_joint.mod`)
AU_NFA_GDP integrates AU_INC_OUT_GAP; under H5 outward income reads AU_PCOM_AUD_L = AU_PCOM_L + AU_S_GAP/100 + AU_XUSD_W, so any shock that leaves a slow tail
in the real exchange-rate GAP (the R96 family's RER rows) is accumulated into a permanent NFA deviation. On the record outward income read AU_PCOM_L, which a
transitory inflation-anchor shock does not move.

## The rework (`apply_SP_H5R.py`, on top of the H5-applied tree)
A third A$ object, the A$ commodity price at the EQUILIBRIUM real exchange rate: **AU_PCOM_AUD_EQ = AU_PCOM_L + AU_S_BAR/100 + AU_XUSD_W** (identity; equal to
AU_PCOM_AUD_BAR on history, where BAR = level). Outward income, GNI and the fiscal resource-revenue launch constants read it; the A$ norm becomes its mean
(the NFA anchor's object). Mining cash flow and its short-run leg keep the GAP conversion (a current-price cash flow, not accumulated). The real US$ history,
the wedge and every other H5 element stay.
**Algebra (what to measure):** S_BAR moves only with the commodity TREND and the FEER, so a transitory nominal shock no longer reaches the NFA through
the commodity term; a permanent commodity gain still reaches it at the equilibrium real rate.

## Bars (fixed now)
Clone of the live tree (H5 applied) + `apply_SP_H5R.py`: pilot ALL PASS; C1 adds exactly AU_PCOM_AUD_EQ (var); P1 the new identity holds on history (1e-10) and
equals AU_PCOM_AUD_BAR there; then **the ROW SCREEN** (`run_screen.sh`, R284) with **eps_pibar_au in the R0 LR arms** — the R0 AU_NFA_GDP row must not fail
(the kill was +0.37 in R0); W3e (v2) passes. Then the landing battery SPH5RL1 (it scores MCE/HY and D2′). A KILL → the principal.

## Addendum A (2026-10-20, after the first clone pilot) — a build defect
The first clone pilot ABORTED in financial.mod's preprocessing: after the rework financial.mod no longer reads AU_PCOM_AUD_L (outward income and GNI read
AU_PCOM_AUD_EQ), and a declared-but-unread exogenous is a hard Dynare error. The apply now drops it from financial.mod's varexo list (mining.mod still
declares and reads it). No bar or plan changes; re-run from scratch.
