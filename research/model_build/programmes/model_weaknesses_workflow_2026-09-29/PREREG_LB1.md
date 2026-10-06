<!-- model-sha1: c3891d07eabd690d660edfac3b3af5c51859b924 (L168A) | written 2026-09-30 BEFORE apply_LB1.py ran on the tree | R153 | STANDING_CLAUSES @ 0955470c980d -->
# Pre-registration: LB1 (row MW5.1) — the employment host's legs on the ex-2020Q1–2021Q4 sample

## §0 The object
- The market employment host (`blocks/employment.mod`) reads `au_n_dy*diff(log(AU_Q_NM))` and `au_n_pac_L1*diff(log(AU_N_MKT(-1)))`.
- Both are estimated by the block's conditional NLS (EC speed at b0_n, ROW L1) on the full sample: 0.4822 (t 4.56) / 0.5561 (t 5.33).
- R153 (register §1.-708) adopts them from the ex-2020Q1–2021Q4 sample by R89. The Tier-0 on the block's own estimator gave
  **0.2316 (t 2.06) / 0.7932 (t 3.22)**. It excludes those quarters EXACTLY with one free dummy per quarter, on an estimation-only copy
  of the model generated from `employment.mod` (`employment_xcovid_nls.m`), so no dummy reaches the joint.
- The block re-mints its PAC expectation (h) from the new lag, the DP5 precedent.

## Build
`apply_LB1.py`: 2 anchors in `employment.m` (call the helper after the full-sample fit and adopt its legs; the report prints both
fits) plus the new tracked helper `blocks/employment_xcovid_nls.m` (staged in this folder). Sentinel `ROW LB1`, E0, Check T scan.
**Scratch test done before this prereg** (`evidence/mw56_scratch/`):
- the patched block reproduces 0.231558 / 0.793213, completes and cherry-picks;
- no dummy name appears in any cherry-picked file (0 files);
- the changed `.inc` lines are exactly the 22 names below.

## Per-row gates (`dh_row_chain.sh LB1`, EV_ROOT = this folder's evidence/; a failed NAMED STOP reverts)
- **P1** pilot; **P2** Check H.
- **P3 C-PV** with `CPV_ALLOW="--allow $(cat evidence/mw56_scratch/LB1_CPV_ALLOW.txt)"`: au_n_dy, au_n_pac_L1, the 19 h_pac_n literals
  and the GN correction the scratch run moved. Every other literal and `.inc` line stays strict.
- **P5** C-Q1 (|ΔYER@Q1| ≤ 0.005 %); **P4** recalibration + Check RC; **P6** mini (0 new kill-class rows, all solved); **P7** pf_phase2
  + gates-only.
- **STOP P-PUR (R153's build test re-read on the BUILT row, h re-minted):** the R0 eps_g unemployment peak (the `tools/mw3_lb1_effect.m`
  statistic: G +1 % of launch GDP at its peak, min of u over Q1–Q8) must be ≤ 0.491 pp in magnitude, i.e. moved ≥ 0.05 from the
  record's 0.541. Otherwise the row does not do what R153 built it for.

## Predictions (not STOPs; Tier-0 `evidence/mw3/lb1_effect.txt`, without the re-mint)
- R0 eps_g u: Q1 −0.311 ± 0.03, Q2 −0.385 ± 0.04; peak about −0.46 @Q8 (the larger lag deepens the Q8 lobe; disclosed in advance).
- eps_i u peak: not predicted (the lag also moves it); scored.
- LR1/LR2/LR4 untouched by construction (a short-run leg and a lag). LR3 not predicted.

## Every reachable shock
The employment host reaches every arm through market employment → u-gap → rule / wages / income. All mini and class-table arms are in scope.

## Kill clauses / hand acts / risks
- Kill clauses: STANDING_CLAUSES D0–D5 at the combined phase battery (LB1 + CS1; the DP precedent L165A scored two rows in one battery).
- Hand acts: as UC1's (§1.-706).
- Risks: annealing is stochastic (the block seeds the RNG; the helper's NLS runs after the full-sample one, so the comparator is
  unchanged). t 2.06 is close to 1.96, so a vintage update could flip it to 0 by the block's own rule (disclosed).

---

## AMENDMENT 1 (2026-09-30, after verifier read (a) returned STOP; written BEFORE the apply ran on the tree and before any gate)
Clauses: dd_twin/aux/STANDING_CLAUSES.md @ 0955470c980d.
1. **The build test's statistic is corrected to R153's own:** the class-table cell eps_g/unemployment_rate_pp is an argmax of |u| over the
   class window, not the minimum over Q1–Q8. `tools/mw3_lb1_effect.m` now prints the CLASS STATISTIC (argmax |u| over Q1–Q160).
   Re-measured (`evidence/mw3/lb1_effect_classwindow.txt`): record −0.541 @Q2; ex-2020–21 dy + L1 −0.461 @Q8 (the Q12+ lobe is
   −0.026). The class-window argmax equals the Q1–Q8 value, so the BUILD decision under R153 stands (0.08 ≥ 0.05).
   **STOP P-PUR is re-posed on that statistic:** STOP if |argmax_{Q1–Q160} u| on the BUILT row > 0.491.
2. **Named risk (verifier finding 2):** the prediction −0.461 sits 0.03 inside the 0.491 bar, and the h re-mint is not in the Tier 0.
   A P-PUR STOP is a live possibility and would revert the row.
3. **CS1 is not built (R155).** LB1 runs alone; its phase battery scores LB1 only.
