<!-- model-sha1: 24eb6e0ba45d | written 2026-09-28 | register §1.-670 -->
# DH1 + DH1b — the rebase calibration on the record, and the launch u-gap hump

## DH1 (R131): LANDED PROVISIONAL, scored at DH7
Every number READ from `evidence/dh1/` (`levels_held.txt`, `levels_recal.txt`, `run_unconditional.log`, `fc1_forecast_mode_recal.txt`).

| scalar | held (8db7b8b8dc4f) | re-calibrated (c8b1c29030c9) | Δ | P1 bound |
|---|---|---|---|---|
| YUP | −0.007189 | −0.006706 | +0.000483 | 0.002 ✓ |
| NADD | −0.007696 | −0.007622 | +0.000075 | 0.002 ✓ |
| MUP | 0.011506 | 0.010502 | −0.001004 | 0.002 ✓ |
| YUP_REF | −0.007050 | −0.006540 | +0.000511 | — |
| NADD_REF | −0.007795 | −0.007706 | +0.000090 | — |
| MUP_REF | 0.011691 | 0.010620 | −0.001071 | — |

No-shock R0 path (T = 200):

| | held Q40 | recal Q40 | held Q200 | recal Q200 |
|---|---|---|---|---|
| Y-gap % | −0.139 | −0.129 | **−0.0150** (outside the 0.01 bar) | **−0.0038** |
| u-gap pp | +0.103 | +0.095 | +0.0065 | −0.0001 |
| 100·log YER | 677.478 | 677.493 | 764.789 | 764.807 |

- **P2 holds:** Check RC PASS, S2 FRESH on c8b1c29030c9; terminal Y-gap −0.0038 %, u-gap −0.0001 pp; REF pair converged (+0.0004 % / +0.0001 pp); MUP converged.
- **STOP-1 does not fire:** the Q200 level revision is +0.018 % against a held terminal shortfall of −0.015 %: same direction as the
  closure, magnitude within |gap| + 0.01.
- **STOP-2 does not fire.**
- **fc1 on the new calibration:** ALL WALLS PASS; the B1 conditional response (100 bp, 4 q) is unchanged to 1e-4.
- **Disclosed, standing (not caused here):** the MCE no-shock u-gap reads −0.41 pp at Q200 on the held record (`lr_neutrality_report.txt`
  LRBASE) and −0.42 on the new calibration; the same −0.42..−0.43 appears in every recalibration log since the P6 rows (E1ih, E1pol,
  L1). It is the forward regime's referenced employment baseline, a differenced-exhibit property (R9-P), and no scenario reads it.

## DH1b: the launch hump — measured; ruled (a) leave and disclose (R137)
`evidence/dh1/hump_decomp.txt` (R0, recalibrated baseline):

| | Q0 (launch) | Q1 | Q4 | Q6 | Q8 | Q12 | Q20 | Q40 |
|---|---|---|---|---|---|---|---|---|
| u-gap pp | −0.20 | −0.31 | +0.34 | **+0.66** | +0.58 | +0.47 | +0.13 | +0.10 |
| heads vs N\* (×100) | +0.45 | +0.54 | −0.19 | −0.64 | −0.66 | −0.63 | −0.28 | −0.16 |
| participation leg | +0.24 | +0.22 | +0.17 | +0.06 | −0.05 | −0.15 | −0.15 | −0.06 |
| Y-gap % | −0.99 | −0.57 | +0.06 | −0.09 | −0.23 | −0.03 | −0.20 | −0.13 |
| market host: target − log N_MKT (×100) | **−1.15** | −1.68 | −0.76 | −0.12 | −0.23 | −0.32 | −0.47 | −0.56 |

**Reading `[stated]`:** at launch, market employment is 1.15 log points ABOVE its target (a tight 2026Q1 labour market the target does
not explain). The market host closes that distance in about six quarters, heads fall 1.1 % relative to N\*, and the u-gap rises 0.66 pp
while the output gap stays within ±0.25 %. The non-market sectors and participation contribute little. The hump is the model's own
launch correction of the employment host, not a demand forecast.

**R137 (the agent, under the 2026-09-28 instruction): (a) leave and disclose.** Carrying an employment add-factor ((b)) or rebasing the
employment target at launch ((c)) would change what R74 ratified: the rebase carries NOTHING on the cyclical/nominal hosts so the labour
market closes on its own (`run_unconditional.sh` header). Re-opening a principal ruling is not licensed by a delegation
(memory `feedback_delegation_not_licence_to_reopen`). Recommendation to the principal, not applied: if a forecast user needs the
projection to start on-model for employment, (c) is the consistent choice (the BL1b `pqshift` pattern applied to AU_N_O).
