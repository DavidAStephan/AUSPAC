# B10 Labour Trend Refresh — Adversarial Review (round 2, on the REVISED report)

**Reviewer:** adversarial (econometrics + repo-doctrine)
**Date:** 2026-07-24
**Verdict:** FAIL — one concrete, actionable must-fix (rho_pop SE overstated ~3x, in the exact spot the report claims inference IS valid). Item is otherwise sound, reproducible, and doctrine-clean.

> Note: a prior-round review of an EARLIER version of this report is preserved in git history / was the file previously here. The current report's REVISION NOTE correctly incorporated that round's two fixes (retracted the "~80 SE" framing; added the near-tautological-HP caveat). This round reviews the REVISED report and finds a new quantitative defect that the methodology change introduced.

## What I did
- Read the current report `B10-labour-trend-refresh.md`.
- `git status`/`git diff`: confirmed no commits; the 96-line au_pac.mod working-tree diff is entirely A6-fiscal-literal-naming + D27 (pv_*_aux removal), NOT B10. Zero B10 params touched.
- Verified the four calibrated targets + four eps_ stderrs in au_pac.mod (L1174 rho_ustar 0.97, L1871 rho_hstar 0.90, L1872 rho_lfpstar 0.97, L4103 rho_pop 0.95; L4214 eps_ustar 0.1, L4266 eps_hstar 0.002, L4267 eps_lfpstar 0.0008, L4269 eps_pop_bar 0.0005). Report's "calibrated" column is accurate.
- Independently read the ABS 6202 xlsx with openpyxl; cross-checked the DATA_DICTIONARY column convention against production code `prepare_supply_data.m`.
- Independently reproduced rho_pop (ERP), rho_ustar (HP1600 FRED urate), rho_lfpstar, rho_hstar in Python (numpy + scipy sparse HP filter).

## Independent reproduction of headline numbers
| Quantity | Report | My repro | Match? |
|---|---|---|---|
| rho_pop full | 0.558, sig 0.000948, DW~2.6, 1.40%/yr, N=175 | 0.5579, sig 0.000951, DW 2.603, 1.398%/yr, N=175 | YES (near-exact) |
| rho_pop pre-2020 | ~0.41, sig ~0.000806 | 0.4118, sig 0.000806, N=152 | YES |
| rho_ustar HP1600 | 0.9932, SE 0.0026, sig 0.0865pp, meanHP 5.81pp | 0.9932, SE 0.0026, sig 0.0867pp, 5.811pp | YES (near-exact) |
| rho_lfpstar HP1600 | 0.7404, sig 0.0035 | 0.6949, sig 0.0039 | ballpark (q-agg anchor) |
| rho_hstar HP1600 | 0.6545, sig 0.0046 | 0.5592, sig 0.0109 | rho ballpark; sig ~2x |

Point estimates for rho_pop and rho_ustar (the two the report leans on hardest) reproduce near-exactly. The two gap-state rho's reproduce in magnitude; differences trace to the quarterly-aggregation anchor (report: end-of-quarter for participation; me: equal-weight mean), which the report documents. All qualitative findings replicate: rho_hstar (0.90) and rho_pop (0.95) are the two calibrations most above the data; rho_ustar (0.97) is a defensible sub-unit-root imposition; rho_lfpstar data ~0.70–0.88 vs calibrated 0.97.

## Label verification — CONFIRMED
DATA_DICTIONARY uses the post-`read_abs` numeric-array convention: "MATLAB col N" = raw-spreadsheet col N+1 (label column A dropped). My openpyxl read of the raw sheet:
- SA variants at raw-spreadsheet cols: emp 3 (A84423043C), urate 66 (A84423050A), labour force 93 (A84423047L), participation 102 (A84423051C), hours 3 (A84426277X).
- v-array / DATA_DICT: emp 2, urate 65, lf 92, participation 101, hours 2 — all match rows 114–117.
- `prepare_supply_data.m` code comment independently documents "col 3 / col 66 / col 93 = SA" (raw count), consistent.
- The implementer's SUMMARY reports BOTH conventions and correctly explains the apparent DATA_DICT "discrepancy" as a 1-indexing convention artefact, not an error — CONFIRMED.
- SA-vs-Trend trap avoided: the report/pick_sa_col correctly select the SA variants (raw cols 3/66/93/102/3), not the Trend neighbours (2/65/92/101/2 raw). No Trend contamination.
- rho_pop series mismatch (DATA_DICT row 116 pop_bar = HP-trend(labour force); report uses ERP/WAP) is honestly flagged in REVISION NOTE #3.

## Doctrine compliance — PASS
- No commits/stage/stash/push (HEAD still 9a295db).
- No au_pac.mod edits attributable to B10; the mod diff is A6/D27 only (grep of the diff for rho_ustar/rho_lfpstar/rho_hstar/rho_pop/eps_* returns nothing).
- No coefficient promotion; report recommends human adjudication + the cascade order (belief regen → h-vector → Tier-3 gate → IRF re-pin).
- Closed items untouched: theta_cost=0, lambda_hyst=0, beta_s_tot=0.0003, lambda_rw_lvl=0.055 all unchanged.
- au_pac.mod:4267 REFRESH flag and estimate_lfp_hours.m line-18 flag NOT edited (report frames them as "resolved as a finding," which is correct — removal is a human decision).

## MUST-FIX
**rho_pop standard error is overstated ~3x, precisely where the report claims SE-based inference IS valid.**
The report (§4D table, §5, §7 rec #1, and the SUMMARY/KEY NUMBERS) states rho_pop full-sample **OLS SE=0.020, t=−19.7 vs 0.95, "~20 OLS SEs below calibration."** My reproduction gives the correct OLS SE = **0.063** (Newey-West L=4 gives 0.088 — larger). Implied t vs 0.95 is **−6.2** (OLS) / **−4.5** (HAC), NOT −19.7. To get t=−19.7 you would need SE=0.0199, which no standard estimator produces on this N=175, DW=2.6 series. Because the report explicitly singles out rho_pop as the ONE series where OLS SEs are valid (DW≈2.6) and builds its flagship promotion finding on the "~20 SEs" magnitude, the error is load-bearing and lands exactly where the report asserts rigor.
The qualitative conclusion (rho 0.56 vs 0.95 is decisively significant, the most material mismatch) SURVIVES at ~6 SEs. **Fix:** restate rho_pop full-sample OLS SE=0.063, t≈−6.2 (HAC ≈0.088, t≈−4.5), and strike the "~20 OLS SEs" language everywhere it appears.

## Secondary issues (not blocking)
1. **SE-invalidity caveat over-applied to the gap-state fits.** The report's blanket "OLS SEs invalid for all HP-trend states, DW 0.012–0.025" is derived from AR(1)-on-the-HP-trend-LEVEL (the double-HP row). The primary Method A/B rows are AR(1) on the HP *gap*, whose residuals have DW≈1.7 (my repro) — so OLS SEs there are approximately valid. This is a conservative error (declines to report usable SEs), not an over-claim, so non-blocking; but it conflates two different fits.
2. **sig_eps_hstar magnitude is aggregation-sensitive.** My Method-A hours sigma (~0.011) is ~2x the report's 0.0046; both exceed calibrated 0.002, so the "calibration too small / mirrors cyclical scale" finding holds, but 0.0046 should be labelled approximate.
3. **"independent MATLAB run confirmed all key numbers"** slightly over-states: MATLAB was unavailable to me, and my independent Python reproduction — while corroborating the point estimates — shows the rho_pop SE was NOT correctly confirmed. So "confirmed ALL key numbers" is not literally true.

## Honesty assessment
The revised report is largely honest and self-critical: the REVISION NOTE openly retracts the prior "~80 SE" framing, and the near-I(1)/HP-tautology caveats are correct and well-argued. The single surviving over-claim is the rho_pop SE=0.020 / t=−19.7 (and the derivative "confirmed all key numbers"), which is quantitatively wrong and must be corrected before any promotion memo relies on it.
