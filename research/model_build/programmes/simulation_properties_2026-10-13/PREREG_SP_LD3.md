<!-- model-sha1: 0b94a2132b132c7b086a3a21e0db281b89e0f399 | repo-head: c4e7f465 | written: 2026-10-25 -->
# PREREG SP.LD3 — Tier 0: do the other price laws on data sit far from their stars at the launch? (provisional, under the principal's delegation 10-25 night)

Written before any run. SP.LD2 found the non-fuel import-price law ≈ 56 % below its trendless star on the data history, error-correcting at the launch
(fixed by SP.LD2a's launch rebase). The same mechanism is possible for every price law whose history went onto data (SP.H2a/H2aR4/H2aR5: business
investment, dwellings, exports, fuel imports) and the CPI sub-laws (energy, food, the consumption deflator — the last carries a launch constant au_pc_lvl0).
**Method (`tools/sp_ld3_gaps.m`, the record's R0 baseline, no model change):** for each law, the EC gap G at the launch quarter (the law's own expression:
STAR − weight·P_STAR − P, the CPI law with its lvl0), the first-quarter push ecm·G (%/q), and the law's inflation in the last four history quarters beside
the first four projected quarters (a launch JUMP is the symptom). **Bar for a candidate row:** |ecm·G| ≥ 0.5 %/q AND a projected-vs-history inflation jump
≥ 1 %/q in Q1–Q2; such a law gets the SP.LD2a pattern (a launch add-factor −ecm·G) as row SP.LD3a, screened and landed provisionally. No outcome predicted.

## Result (evidence/sp_ld3/sp_ld3_gaps.txt; the record SPLD2AL1)
| law | ecm | G (launch) | push ecm·G %/q | inflation, last 4 history q | first 4 projected q | flag |
|---|---|---|---|---|---|---|
| business-investment deflator | 0.070 | +33.5 | +2.35 | +0.00 +0.39 −0.39 +0.77 | +3.43 +4.48 +4.66 +4.43 | CANDIDATE |
| dwelling deflator | 0.070 | −43.6 | −3.06 | +0.76 +1.32 +1.21 +1.47 | −2.34 −3.49 −3.55 −3.19 | CANDIDATE |
| export deflator | 0.035 | +20.2 | +0.70 | −0.51 +1.54 +0.30 +1.91 | +5.08 +4.02 +3.29 +2.82 | CANDIDATE |
| fuel import price | 0.100 | −48.7 | −4.87 | +3.35 +0.30 +9.21 +38.47 | +5.23 +0.30 −0.97 −1.50 | CANDIDATE (history spike) |
| non-fuel import price (SP.LD2a) | 0.026 | +46.4 | +1.18 (offset) | −0.69 +1.53 −1.20 +1.61 | +4.48 +4.04 +3.15 +2.39 | CANDIDATE (residual jump: not the EC) |
| CPI energy | 0.032 | −9.9 | −0.31 | | | — |
| CPI food | 0.070 | −18.6 | −1.29 | +0.72 +0.39 +1.02 +1.00 | −0.83 −1.42 −1.37 −1.04 | CANDIDATE |
| consumption deflator (lvl0) | 0.030 | 0.00 | 0 | | | — |
The SP.LD2 mechanism is general: the SP.H2a data histories sit far from their trendless ported stars at the launch. For business investment, dwellings
and food the EC push is the dominant driver of the jump; for exports and the non-fuel import price other drivers dominate (the star moves through the
commodity and markup terms; the add-factor holds only the launch gap).
## PROVISIONAL RULING R344 (under the principal's delegation, 2026-10-25 night: "implement recommendations as you go") — row SP.LD3a
Extend SP.LD2a's launch rebase to the five other flagged price laws (business investment, dwellings, exports, fuel imports, CPI food): each carries a
constant add-factor −ecm·G (G its launch-quarter EC gap), the RW1b/RW1c/LD2a rule — a price law whose history is data and whose star carries no trend
starts the projection at today's relative price. Baseline only (auspac_baseline.m; AUSPAC_REBASE_PLAWS=0 disables). Read: the launch volume path and the
eight laws' projected inflation against the control (same tools, same chain); YUP; the screen (W3e, LR rows vs lr_pin, the R0 panel's sign changes).
Lands provisionally on a pass; the phase close's battery covers it. No outcome predicted (the exports and non-fuel jumps are not EC-driven).

## SP.LD3a v1 (clone, 2026-10-25 23:04–23:37; evidence/sp_ld3a/clone_v1_with_fuel/) — screen PASS, but the fuel leg is WRONG; amended to v2 before landing
Projected inflation, control → row (first 4 quarters, %/q): business-investment deflator +3.43..+4.66 → **+1.11..+1.25** (history ≈ 0..+0.8); dwelling deflator
−2.34..−3.55 → **+0.44..+0.71** (history +0.8..+1.5); CPI food −0.83..−1.42 → **+0.29..+0.59** (history +0.4..+1.0); exports +5.08..+2.82 → +4.44..+2.22 (its jump
is not EC-driven); **fuel +5.23 / +0.30 / −0.97 / −1.50 → +10.16 / +5.24 / +3.48 / +2.45, and CPI energy (not re-based) +1.20 → +2.75 at Q1**: the launch
quarter carries a genuine fuel spike (+38.5 % in 2026Q2's history), the law's EC was reverting it, and re-basing at the spike locks it in. Volumes barely
move (GDP +0.33 / +0.09 % vs +0.34 / +0.13; YUP −0.0602 → −0.0632). Screen: W3e 2.92e-3 (better), the R0 panel 1 sign in a near-zero cell (term-premium
quarterly CPI ±0.0015), LR rows the pinned family. **Amendment (v2, under the delegation, before any landing):** fuel is EXCLUDED — a law is re-based at
the launch only where its EC gap is a trendless-star artefact, not where the launch quarter carries a real price spike the EC should revert; disclosed.

## SP.LD3a v2 (fuel excluded) — clone 2026-10-26 00:55–05:02 (evidence/sp_ld3a/clone/; v2's first attempt stopped at its sync pilot: 56 gitignored data
files were missing from the clone, restored from the live tree, and the chain now re-copies them after every sync) — ROW SCREEN SPLD3A PASS; live = clone
Projected inflation, control → row (Q1–Q4, %/q): business-investment deflator +3.43..+4.66 → **+1.09..+1.21**; dwelling deflator −2.34..−3.55 → **+0.44..+0.72**;
CPI food −0.83..−1.42 → **+0.29..+0.59**; exports +5.08..+2.82 → +4.43..+2.21; fuel and CPI energy unchanged (+5.27 / +1.23 at Q1). YUP −0.0602 → −0.0620; the
launch volumes move ≤ 0.05 pp (GDP +0.34/+0.13 → +0.34/+0.11 %; consumption +0.03/−0.69 → +0.01/−0.74 %). Screen: the R0 panel 0 sign / 0 band / 0 moves; W3e
2.89e-3; LR rows the pinned family (R0 AU_IB −0.0122 = its pin). Live: Check RC PASS, YUP_REF −0.0619757727951 = the clone's, joint blob unchanged. LANDED PROVISIONAL.
