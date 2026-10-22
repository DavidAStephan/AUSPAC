<!-- model-sha1: f3858af7c52cc2c51eb9fcf0e1861ce1f80828fd | repo-head: c7590d9 | flags:  | written: 2026-10-22 -->
# PREREG SP.M9 — the unemployment rate on data (R291 item 13; audit M9; RULING R308, register §1.-956)

Written 2026-10-22 before any run. On the landed record SPM5L1 (f3858af7c52c); batched with SP.M2 (and SP.M6 if its rework lands).

## What the history is now
`auspac/data/build_dbase.m:589-601`: AU_U_GAP = the reference's accounting identity 100·(1 − u*/100)·(1 − exp(employment gap − 0.5·participation gap)),
AU_U = AU_UBAR + AU_U_GAP — not the ABS rate (up to 0.87 pp apart, corr 0.981; launch 4.22 % against 4.45 %); the ABS rate kept as AU_U_OBS, read by nothing;
res_AU_U_GAP zero on history; supply.m control C1 asserts the history satisfies the identity and that the observed gap does NOT.

## The row (`apply_SP_M9.py`)
build_dbase.m: AU_U_GAP = AU_U_OBS − AU_UBAR (the same finite quarters), so AU_U = the ABS rate; supply.m: res_AU_U_GAP = the observed gap − the identity, set on
the dbase; C1's arms inverted (A: shipped = observed gap ~0; B: the identity's residual live). The identity, φ_lfp and every declaration unchanged. Downstream on
history: the wage curve, the policy rule and the belief VAR read the u-gap; their estimates and residuals can move — REPORTED.

## Bars (fixed now)
Clone + apply: pilot ALL PASS; C1 no declaration change; **P1** (`tools/sp_m9_p1.py`): AU_U = AU_U_OBS to 1e-12 over ≥ 120 q; the identity + res_AU_U_GAP and
AU_U = AU_UBAR_EFF + AU_U_GAP hold to 1e-10; REPORTED the residual, the launch values, the wage / policy / supply block estimates that move, YUP. Then the
ROW SCREEN. A KILL → the principal with an R272 rework. Control C0 (the checker on the record): ≤ 1.1e-14 — PASS (run 2026-10-22).

## Addendum A (2026-10-22, after the first clone pilot ABORTED on C-IB)
The pilot stopped at build_dbase ROW NL3-B1 C-IB: the CES base quarter (where |u − NAIRU| is smallest; γ = Y/K is pinned there) moved from 79 to 132 because the
selection read AU_U_GAP, now the observed gap. R308 ruled the unemployment HISTORY, not the potential-output normalisation; the apply now selects the base on
the identity's gap (m9_id, unchanged), so the base stays at 79 and C-IB holds. Stated for the principal; reversible (selecting on the observed gap would
re-normalise potential — a separate decision). Re-run on the same clone, same bars.

## Result (2026-10-22, the re-run with Addendum A; register §1.-958)
Pilot ALL PASS; C1 no change; P1 AU_U = the ABS rate 0.0, the identity + residual 1.1e-14. REPORTED: res_AU_U_GAP sd 0.348, max 0.87 pp; launch AU_U 4.45,
gap +0.26; Taylor rule rho 0.9525 → 0.9615, pi_r 0.0380 → 0.0416 (long-run inflation response ≈ 0.80 → 1.08). ROW SCREEN SPM9 PASS (2 near-zero sign
changes, 0 band, 44 moves). Every bar met.
