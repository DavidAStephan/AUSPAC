# pyest: two Python estimates (nothing in the paper, model or auspac/ was edited)

## (1) Standard error of rho_yh_aux (carried 0.9636)
Series: `AU_YH_RATIO = AU_YH_DIS_REP - X_AU_YHREF` (log real after-tax household income less its reference path; identical to
the `AU_YH_RATIO` column of `auspac/probes/contrib_history.csv` on history, since au_cty_on = 1 and HYDEEP = 0 there; consumption_joint.mod:2531).
Sample 1997Q2-2026Q2 (117 quarters). Carried value provenance (auspac/aux/provenance_pin.txt, ROW CT R404): "AR(1) of actual real after-tax income
relative to potential, ex 2020-21, 0.9636, t 39". The estimator artefact is not on disk (`auspac_income_rho_lookup.m` hard-codes it), so this is a re-estimate, not a reproduction.
OLS on y_t = (c +) rho y_{t-1}; NW = Bartlett, lag floor(4(n/100)^(2/9)), small-sample n/(n-k). Script `rho_yh_ar.py`, output `rho_yh_output.txt`.

| sample | const | n | rho | OLS s.e. | t | NW s.e. | (rho-0.9636)/OLS s.e. | 95% OLS CI | 95% NW CI |
|---|---|---|---|---|---|---|---|---|---|
| ex 2020-21 (drop t and t-1) | no | 107 | 0.9616 | 0.0239 | 40.2 | 0.0383 | -0.08 | 0.915-1.009 | 0.887-1.037 |
| ex 2020-21 (drop t and t-1) | yes | 107 | 0.9566 | 0.0245 | 39.0 | 0.0363 | -0.29 | 0.909-1.005 | 0.885-1.028 |
| ex 2020-21 (drop t only) | no | 108 | 0.9526 | 0.0241 | 39.5 | 0.0396 | -0.46 | 0.905-1.000 | 0.875-1.030 |
| ex 2020-21 (drop t only) | yes | 108 | 0.9466 | 0.0246 | 38.5 | 0.0386 | -0.69 | 0.898-0.995 | 0.871-1.022 |
| pre-2020 | yes | 90 | 0.9680 | 0.0233 | 41.6 | 0.0402 | +0.19 | 0.922-1.014 | 0.889-1.047 |
| full | yes | 116 | 0.9594 | 0.0255 | 37.7 | 0.0353 | -0.17 | 0.910-1.009 | 0.890-1.029 |

Headline (ex 2020-21, no constant, the specification closest to the quoted t 39): rho 0.9616, OLS s.e. 0.024, NW s.e. 0.038; the carried 0.9636 is 0.08 OLS s.e. away
and lies well inside both 95 per cent intervals. In every row it lies inside. The reproduced t (38-42) matches the quoted 39, so the quoted t is the OLS t of a
statistic against zero; it says nothing about distance from a unit root: the upper 95 per cent bound exceeds 1 in most rows (rho is not distinguishable from 1 with so
few independent observations, NW t against 1 about -1.0). Limits: the 2020-21 treatment of the original is unknown (rows bracket it); the sample is the current 2026Q2 vintage, not that of R404.

## (2) NAIRU end-point revision
Builder: `auspac/data/build_dbase.m:500` `UBARl = hp_trend(Ul, 1e5)`, Ul = `unemployment_rate_sa` of `data/labour_macro_series.csv`
(194 quarters 1978Q1-2026Q2), two-sided HP, `(I + lambda D'D) \ y`. AU_UBAR (the NAIRU; AU_U_GAP = AU_U - AU_UBAR, percent). My sparse-solve HP reproduces
AU_UBAR in contrib_history.csv on all 117 overlapping quarters, max |diff| 6.4e-11. Scripts `nairu_revision.py`, `nairu_extra.py`; outputs `nairu_revision.csv`, `*_output.txt`.

End-point revision = NAIRU at the sample end from the full sample minus the NAIRU at that same quarter from the truncated sample (percentage points):

| sample ends | NAIRU, truncated | NAIRU, full sample | revision | u gap, truncated | u gap, full |
|---|---|---|---|---|---|
| 2025Q2 (4q before) | 4.2912 | 4.3164 | +0.025 | -0.120 | -0.145 |
| 2024Q2 (8q before) | 4.5077 | 4.4467 | -0.061 | -0.456 | -0.395 |
| 2023Q2 (12q before) | 4.8527 | 4.5769 | -0.276 | -1.239 | -0.963 |

Latest quarter 2026Q2: u 4.4475, NAIRU 4.1863, gap +0.2612 (full sample, itself an end point, so it is not yet revised). Its own future revision cannot be observed;
two indications: (a) holding u flat at 4.4475 for 4, 8, 12 further quarters raises the 2026Q2 NAIRU by +0.084, +0.158, +0.218 (to 4.2705, 4.3446, 4.4045) and cuts the gap to +0.177, +0.103, +0.043;
(b) over all sample ends 1990Q1 onward, the end-point revision after k later quarters has sd 0.30 (k=4), 0.52 (k=8), 0.67 (k=12) pp, mean |rev| 0.26, 0.45, 0.58, max 0.63, 1.11, 1.34 (n 143, 139, 135), mean about -0.02 to -0.07.
So the 2023Q2 end point was revised 0.28 pp, smaller than the typical 12-quarter revision, and the latest-quarter NAIRU (4.19) and gap (+0.26) should be read as uncertain by several tenths of a point (in (b)'s terms +/-0.3 at 4 quarters).
Limit: the model is a mechanical HP; no real-time unemployment vintages are used (ABS revisions to u itself are not included).
