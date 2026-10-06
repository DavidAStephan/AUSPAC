<!-- model-sha1: ebd983ad09be (the record, L159A) | written 2026-09-27, BEFORE the build | register §1.-648 onward -->
# Pre-registration: NL2-A2 (the exact mining capital stock) rebuilt under R102's calibration hold (ruling R112)

## Build
- **Script:** `apply_NL2A2.py`. On a scratch copy of today's tree it reproduces the saved patch `evidence_A2_reverted/NL2A2.patch` exactly (mining.mod, mining.m, build_dbase.m, wages.m).
- **Base:** the record is now L159A (A3, D2v, D1, D3 and C1b are all in since A2's first build), so the model is new and the full protocol runs.
- **Calibration:** the hold file stays in force (R102), so the chain does NOT recalibrate. R112 says A2 shows its **true supply effect**.

## Chain
1. Snapshot A2pre (on L159A).
2. Apply, then the pilot, judged by its log.
3. Check H.
4. Snapshot compare.
5. Mini: 15 walled arms + eps_tot_perm.
6. Gates-only W3E-R preview.
7. Battery L161A.

## Predictions
- **P1:** pilot ALL PASS; Check H PASS.
- **P2 (mini):** 0 new unpinned rows outside the R75 / R96-R99 families; every arm solves. The first A2 mini was 288/0/0.
- **P3 (no-shock, calibration held):** the §1.-622 "exact stock alone" reading, reproduced within ±35 % [I; later rows touch neither the mining stock nor its capacity map]:

  | quarter | mining output | GDP | u-gap |
  |---|---|---|---|
  | Q1 | −0.11 % | −0.01 % | +0.01 pp |
  | Q20 | −1.85 % | −0.18 % | +0.12 pp |
  | Q40 | −3.15 % | −0.23 % | +0.14 pp |
  | Q200 | −6.08 % | −0.22 % | +0.22 pp |

  - Mining investment is unchanged.
  - **The terminal u-gap stays open (about +0.22 pp): disclosed, not a kill (R112).**
- **P4 (W3E-R):** every host PASS under ρ̄ 0.99288.
  - The IB_M target reads only `AU_PCOM_L` and `AU_ELS_L` (joint:2240/2243), so K5 is unaffected and IB_M stays DUST.
  - Hosts reached through mining output and employment (N_MKT through the u-gap and wages, HH_COR through income): within ±1e-3 of L159A [I; not bounded, so it is measured at the gates-only step].
  - A HH_COR FAIL (margin 0.0009) is a kill.
- **P5 (battery):** D0 no new failure outside R75/R96/R99; D3 no sign lost; D2′ PASS; LR1/LR2 exact (an exact PIM scales 1:1 under the permanent supply shocks).

## Kill clauses (SPEC_NL2-A2 via ROWS.md NL2-A2)
- STOP: a pilot ABORT or Check H FAIL.
- REVERT: the mini (a new unpinned FAIL/MOVING outside R75/R96/R99, or an arm NOT SOLVED/ABSENT).
- REVERT at the battery: a new D0 outside R75/R96/R99, a lost D3 sign, a D2′ implausible cell, **any D5 wall (W3E-R FAIL/VOID)**, or LR1/LR2 not exact.
