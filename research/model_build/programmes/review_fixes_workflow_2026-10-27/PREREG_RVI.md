<!-- model-sha1: 3915c7383beb1e2604c4bb96f53b089383c14286 | written 2026-10-29 before any batch-I run -->
# PREREG RVI — R375: the hours target reads the output gap at t; its real-wage leg keeps the record's partial adjustment

The principal, 2026-10-29, after RVHL1's kill (§1.-1069): "Gap at t, wage smoothed" (ruling R375). One specification in all regimes.
Live law: `AU_L_HAT = ρ·AU_L_HAT(−1) + au_nlive·au_n_mkt_w·(AU_Y_GAP − ρ·AU_Y_GAP(−1) + au_n_rw·AU_RW_L(−1)) + pop + res`, so
`AU_L_HAT − AU_Y_GAP` is the record's smoother on the real wage alone; long-run loadings 1 and −σ unchanged; `au_n_rw` stays.
MCE: `(AU_Y_GAP − ρ·AU_Y_GAP(−1) − X_AU_YGAPREF) + au_n_rw·(AU_RW_L(−1) − X_AU_RWREF)`, the marker `au_l_ref_t = 2` filling the
quasi-differenced output-gap reference. Apply `apply_RVI.py`.

**Quick test first (the principal: no long run to see it works), `tools/rvi_quick.sh`, in a clone, no live change:** pilot +
recalibration, the full class table in three regimes with `check_three_regime.py`'s D2/D3, the R0 employment Tier 0 and the MCE solve.
**Pass, to be offered for a landing battery:** (1) PURPOSE: R0 +100 bp unemployment at Q4 ≥ 25 % of its peak (record 4 %); (2) D3: no
newly lost class sign; (3) eps_s unemployment keeps its sign (+) in every regime (RVHL1 turned it −0.69..−0.94 pp); (4) MCE solves
(relres < 1e-10). Not predicted: magnitudes.
