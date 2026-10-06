<!-- model-sha1: 3ccc44b8f67598b087c466f3abcf4408c64c9b5b | repo-head: 67313c58 | written: 2026-10-06 (IR2.B2, Tier 0; nothing built) -->
# ROW IR2.B2 (F1) — the historical unemployment launch dive

Evidence here: `launch_dive.csv` (6 origins × 6 launch variants, R0 no-shock baseline, every launch solved), `launch_distance.csv`,
`launch_log.txt` (each launch's printed rebase lines; last line `IR2.B2: DONE`); `launch_dive_run1.csv` (the first run; the second run
reproduces it exactly). Tool `tools/ir2_b2_launch.m`: the forecast evaluation's T0 tier (today's model and today's launch calibration,
launched at an earlier observed quarter of the record dbase with the inert `TWIN_LAUNCH`); `twin_baseline` writes nothing.

## 1. The finding `[E, stated]`
At the 25 T2 headline origins the forecast unemployment change averages −0.60 pp @1, −1.16 @2 (outturn ≈ 0); at the record launch
(2026Q2) the same machinery RISES (+0.26 @1 → +1.19 @8). R145 (§1.-690, outcome (a)) ruled the 2026 launch swing acceptable.

## 2. Equations
Market employment `Δlog AU_N_MKT = 0.503·(AU_N_TARGET(−1) − log AU_N_MKT(−1)) + 0.798·Δlog AU_N_MKT(−1) + …` (:2531), target
`AU_N_TARGET = AU_N_O + AU_N_HAT` (:2537) with `AU_N_O = res_AU_N_O + const + au_emp_scale·AU_NSTAR_MKT_L(−1)` (structural employment;
the launch add-factor NADD sits on `res_AU_N_O`) and `AU_N_HAT` the auxiliary gap/real-wage term (IR2.B1).

## 3. Measurement `[stated]`
| origin | launch u-gap | D_n = N_TARGET − log N_MKT at launch | ECM pull at h1 (%/q) | Δlog N_MKT h1 | Δu h1 / h2 / h4 (default) |
|---|---|---|---|---|---|
| 2010Q1 | −0.27 | −0.96 % | −0.48 | +0.39 | −0.00 / +0.32 / +0.85 |
| 2013Q2 | +0.45 | +1.01 % | +0.51 | +0.41 | −0.01 / −0.29 / −0.91 |
| 2015Q4 | +0.81 | **+2.34 %** | **+1.18** | +1.65 | −0.85 / −1.28 / −0.69 |
| 2017Q4 | +0.57 | +1.09 % | +0.55 | +1.87 | −0.99 / −1.59 / −1.03 |
| 2023Q2 | −1.27 | −1.82 % | −0.92 | +0.25 | +0.16 / +0.53 / +1.25 |
| 2026Q2 (record) | +0.03 | −0.42 % | −0.21 | −0.02 | +0.23 / +0.45 / +0.83 |

- **The sign of D_n predicts the direction of the early unemployment move at all six origins** (positive D_n: employment below its
  target, the host pulls it up at 0.503/q, unemployment dives; negative: it rises), including the record's rise.
- **Launch switches** (`launch_dive.csv`): target shifts off, NADD off, the output-gap removal off change Δu @2 by ≤ ~0.2; the real-wage
  shift off moves h ≥ 2 (e.g. 2015Q4 Δu @4 −0.69 → −0.31; 2026Q2 +0.83 → +1.91); no residual carry changes the long horizons but not the
  first-quarter move. None removes it: the dive is the host closing the data's launch distance, not a rebasing artefact.

## 4. Classification `[inferred from 3]`
The historical dive and the record's rise are ONE mechanism with the sign of D_n: at launch the data leave market employment away from
the model's employment target, and the host closes that distance at half per quarter with a 0.80 momentum term — fast compared with
the data, where the unemployment outturn moved ≈ 0. Across the evaluation's headline origins D_n was mostly positive (employment below
target), hence the systematic dive. This is NEW historical evidence on the object R145 ruled at the 2026 launch, presented as evidence,
not as a re-argument of R145. Not a code defect.

## 5. Candidate menu for IR3.B
| candidate | kind | touches | note |
|---|---|---|---|
| (a) disclose: "the first-year unemployment forecast moves in the direction that closes the launch distance between market employment and its target (0.5 per quarter); historically that distance was mostly positive, a systematic dive (F1)" | disclosure | none | DISCLOSURES line 6 / R145 |
| (b) launch convention: carry the employment target's launch add-factor so D_n = 0 at launch (the BL1b `tgtshift` pattern extended to `AU_N_TARGET`), so the host starts at its target and the unemployment path is driven by the forecast, not the launch gap | forecasting-mode convention | **R74 / R145 (forecasting mode)** | must be shown inert on IRFs (deviations) and re-scored on the T0 tier (reporting only; never a landing criterion) |
| (c) re-examine the employment ECM speed (0.503/q) against the data | estimate | the employment host's estimate (and R153's LB1) | coefficient policy: estimate speeds |

**Recommendation:** (a) now; (b) as a candidate forecasting-mode row for the principal (it changes the forecast of record, so it is the
principal's R74/R145 territory); (c) only with an identification argument.
