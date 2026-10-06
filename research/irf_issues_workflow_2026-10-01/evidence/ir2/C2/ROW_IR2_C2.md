<!-- model-sha1: 3ccc44b8f67598b087c466f3abcf4408c64c9b5b | repo-head: 67313c58 | written: 2026-10-06 (IR2.C2: M10; Tier 0; nothing built) -->
# ROW IR2.C2 (M10) — anticipated rate shock: business investment falls before the rate rises (MCE)

Evidence: `terms_MCE_AU_IB_NM.txt`, `terms_MCE_AU_IB_NM_TARGET.txt`, `terms_MCE_AU_RKB_GAP.txt`, `dev_rates.txt` (dump
`evidence/probe/c23`, `mon_100bp_ant20`, MCE; identity residuals ≤ 1.5e-15).

## Finding (IR1 instrument) `[stated]`
MCE business investment −2.12 @15 (−2.19 nominal-held), before the Q20 move; the paper's own Full-MCE line −1.18 @18 (≈ 1.8×; IR0.4).

## Decomposition `[stated]`
- On the announcement the forward 10-year rises at once (`AU_I10Y_GAP` +0.066 %/q @0 → +0.097 @19; the short rate is unchanged until
  h19): it averages the expected path including the Q20 move.
- The user cost `AU_RKB_GAP` reads it (`au_rkb_i10y` 0.70 × 10-year carries the whole build, with AR 0.32), so the investment target
  `σ·AU_RKB_GAP(−1)` falls −1.40 @4 → −1.86 @20.
- Investment falls through the PAC expectation of that falling target (`PE_MCE_AU_IB_NM` −0.12 @0), the ECM, and a persistent capital-
  accelerator term `au_binv_kacc·AU_Q_GAP(−1)` (−0.105 every quarter h4–20).
- No double counting: the host reads the rate only through its target and that target's PAC expectation (unlike MW2.2's consumption case).

## Classification `[inferred]`
A legitimate property of the MCE user cost reading the announced long rate; the size against the paper's Full-MCE line (≈ 1.8×) is a
magnitude (a warning, disclosed). Not a defect.

## Menu for IR3.C: (a) disclose the pre-move investment fall and its carrier (recommended); no build.
