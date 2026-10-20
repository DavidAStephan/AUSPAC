<!-- model-sha1: 54b06077eb05cb1d56583287b05b1028df2164e0 | repo-head: fc36b8ae | flags:  | written: 2026-10-21 -->
# PREREG SP.H2b3 — the mining VA price elasticity re-estimated on the regressor as the model uses it (RULING R292; corrects SP.H2b2 / R290)

Written 2026-10-21 before any run. Record 54b06077eb05 (SPH3L1).

## The defect (register §1.-930)
On history `build_dbase.m:996-997` sets AU_PCOM_BAR = AU_PCOM_L and AU_DPCOM = Δ AU_PCOM_L (the TOTAL change); in simulation AU_DPCOM is the CYCLICAL growth
(joint .mod :2300) and the convergence to the trend a separate EC term (:2294). The mining VA law's commodity regressor 100·AU_DPCOM + ΔAU_E_L +
100·ΔAU_PCOM_BAR therefore counts each commodity change TWICE on history and ONCE in simulation (history check: max|DPCOM − ΔL| = max|ΔBAR − ΔL| = 0).
SP.H2b2 estimated on the history regressor: data FY slope 0.528 vs the ported law's 1.401 — both on the double-counted regressor — and R290 adopted
s 0.376 (a0 1.22 → 0.46). On the regressor as simulation uses it (100·ΔAU_PCOM_L + ΔAU_E_L): the data FY slope is **1.274 (se 0.118)** and the ported law
implies 1.367 (t −0.8, not distinguishable); s = 0.9323 → a0 1.1369, a1 −0.0247, rho 0.2226 kept, long-run leverage 1.43 (session Tier 0 on the record's
dbase, 2026-10-21).

## Ruling R292 (principal, 2026-10-21: "Corrected estimate")
Keep R290's method (the annual estimate, re-made every pilot; R89 — significant vs 0, t ≈ 10.8) with the regressor counted ONCE.

## The row (`apply_SP_H2b3.py`)
In `prices.m`'s SP.H2b2 block the estimator's contemporaneous regressor becomes 100·Δ AU_PCOM_L + Δ AU_E_L (no ΔAU_PCOM_BAR term; the lag regressor is
already single); the tag and printout say so. Nothing else changes (the H2b overlay's residual still absorbs the history double count of the law's own
regressor — history only; SP.H5-rest replaces the oil/fuel accumulators' double-counted histories).

## Bars (fixed now)
Clone + apply: pilot ALL PASS; C1 no declaration change; P1: s within 1e-3 of 0.9323 (the Tier 0 reproduced in the block frame) and the fit FY slope =
the data's to 1e-6 (both printed at 10 decimals); the ROW SCREEN (R284). Then the live tree, batched with SP.H5-rest for one landing battery.
**Expected direction, stated not predicted:** the commodity responses move back toward the SPH5RL1 record (MCE consumption 0.85 there); D2′ (R58) may
reopen — if so it is disclosed as an open item (the R289 precedent), not a kill. Any other KILL → the principal.
