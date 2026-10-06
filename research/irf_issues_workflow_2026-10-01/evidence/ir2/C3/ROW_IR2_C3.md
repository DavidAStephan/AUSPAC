<!-- model-sha1: 3ccc44b8f67598b087c466f3abcf4408c64c9b5b | repo-head: 67313c58 | written: 2026-10-06 (IR2.C3: M15; Tier 0; nothing built) -->
# ROW IR2.C3 (M15) — a consumption shock lowers potential output

Evidence: `terms_R0_AU_YSTAR_L.txt`, `dev_R0.txt` (dump `evidence/probe/c23`, `cons_1pctgdp_fxfix`, R0; identity residual 9.8e-15).

## Finding (IR1 instrument) `[stated]`
Potential −0.016 @40 (R0), −0.026 (HY), −0.012 (MCE); the paper's +0.03..+0.04.

## Decomposition `[stated]`
`AU_YSTAR_L` is a CES of effective labour `AU_ELS_L` and capital (:3011). `AU_ELS_L` does not move (0.000 at every h), so potential moves
only through capital: business capital up first (+2.6 @4, the accelerator), then DOWN (−5.0 @20, −4.6 @40, −1.4 @99) as the shock raises
the policy rate (+0.047 %/q @8) and the user cost; dwellings capital likewise. Potential +0.012 @4 → −0.021 @20 → −0.016 @40 → −0.004 @99.

## Classification `[inferred]`
Transitory capital crowding-out through the rate; not labour supply, not hysteresis (`lambda_hyst = 0` is a closed item; `AU_ELS_L` is
exogenous trend). A property; the sign against the paper is a small magnitude (−0.02 vs +0.03).

## Menu for IR3.C: (a) disclose (recommended); no build.
