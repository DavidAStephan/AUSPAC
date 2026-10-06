# Why consumption falls 4-5x the reference models on the monetary shock — decomposition and verdict

<!-- model-sha1: 076ded8dd68958d6f9aa4fa064289baef047c6e4 | repo-head: df7bb123 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-14 -->

## The question

Under the standard 100bp eps_i (one quarter, endogenous rule after — the same design as ECB-BASE
Fig D.3 and the RBA Bulletin's MARTIN/DINGO exercise), AUSPAC REGIME=0 consumption falls
**−1.47% @Q12** against GDP −0.55%. Comparators on the same experiment design:

| model | GDP trough | consumption trough |
|---|---|---|
| AUSPAC R0 | −0.55% @Q7 | **−1.47% @Q12** (PAC component `ln_c_level` −1.25; rest is rent/OTC) |
| MARTIN (RBA Bulletin 04/2025, Graph 4) | ≈ −0.45% @Q3-4 | contribution −0.15/−0.2pp ⇒ **C ≈ −0.3 to −0.4%** |
| ECB-BASE (Fig D.3) | −0.53% @Q7 | −0.27% @Q4 |
| FR-BDF (wp736 §5.2.1) | −0.15% @Q12 | milder still |

AUSPAC's C is ~4x MARTIN and ~5x ECB-BASE; its GDP is at the AU/family upper edge but fine.

## The decomposition (flow-exact, identity residual 1.2e-17; `mon_regime0.mat`)

Cumulated contributions to `ln_c_level` (%, ×100):

| leg | Q4 | Q12 | Q40 |
|---|---|---|---|
| **direct rate leg `b2_c·i_gap(-1)/100` (b2_c=−0.71)** | **−0.51** | **−1.47** | −1.14 |
| belief expectation (`pac_expectation_pac_c`) | −0.13 | −0.66 | −2.92 |
| wage-bill leg (`alpha_c_wb`=0.18) | −0.03 | −0.20 | −0.06 |
| activity `b3_c` | −0.02 | −0.12 | −0.23 |
| **DSR mortgage cash-flow (`alpha_DSR`=−0.1006)** | **−0.08** | **−0.08** | +0.03 |
| deposit-income offset | +0.01 | +0.01 | −0.01 |
| EC pull toward the target (`b0_c`) | +0.03 | +1.28 | +3.99 |
| TOTAL `ln_c_level` | −0.73 | −1.25 | −0.34 |

The consumption **target** `c_hat` moves only −0.30 @Q12 (income-ratio −0.46 and rate leg −0.13,
offset by permanent-income PV +0.28 and transfers +0.27). The story is entirely the SHORT-RUN
legs: **the estimated direct rate semi-elasticity is the whole headline**, with the belief
expectation channel stacked on top; the EC then spends thirty quarters dragging C back to a mild
target.

## Three findings

**1. The institutional story is NOT the driver — and that part matches the RBA.** The
mortgage-DSR cash-flow leg contributes −0.08, tiny — consistent with the RBA Bulletin's own
finding ("the cash flow channel plays a relatively small role"; MARTIN's cash-flow C contribution
≈ −0.15%; La Cava–Hughson–Kaplan 2016: 100bp for a year ⇒ household expenditure −0.1/−0.2%).
AUSPAC does not overstate the cash-flow channel.

**2. The driver is `b2_c = −0.71`, and it is an ESTIMATE, not a calibration.** x1 battery
(2026-08-09, `research/blocks/households/consumption_followup_2026-08-09/results_x1_consumption_sr.txt`): −0.63 to
−0.97 across specs, HAC t between −1.9 and −2.8 (incumbent −0.9073, t −2.34); the live −0.71 is
mid-range. Under the coefficient policy ("never impose a stylised fact against a significant
estimate") the value stands.

**3. The likely mechanism of the OVERSHOOT is double-counting, and it is testable.** `b2_c` is a
single-equation reduced-form slope estimated on realized data — data in which every GE channel,
including expectations, was operating. The model then wires a belief-expectation channel
(`pac_expectation_pac_c`, −0.66 by Q12) ON TOP of the estimated direct leg. The references avoid
exactly this: FR-BDF's short-run consumption equation carries the rate ONLY inside the
expectation PV (`α1·[PV(i_H)−PV(ī)−PV(π̄)]`); ECB-BASE carries only a consumer-lending spread
plus the target. AUSPAC carries both a data-fitted total AND a model expectation term pricing the
same rate path again. Note also the mirror-image composition gap: MARTIN's dwelling-investment
response "stands out" (contribution implies dwelling inv ≈ −2%) while AUSPAC's dwelling
investment falls only −0.42% — AUSPAC routes through C what MARTIN routes through housing.

## Verdict and candidate follow-ups (NOT actioned — register 1.-49)

The response is *estimate-backed leg by leg* but *system-level high* because the pieces were
estimated separately. Candidates, in order of theoretical cleanliness:
(i) re-estimate `b2_c` jointly with (or controlling for) the belief-expectation regressor — the
`pac_expectation` series is constructible in data space from the fitted E-SAT states, so the
double-count hypothesis is directly testable in the x1 framework;
(ii) FR-BDF-style re-spec: fold the direct leg into the expectation PV (a structural change,
adjudication needed);
(iii) accept and document as the AU consumption-led transmission feature (the current state).
Until (i) is run, the honest label for the −1.47 is: estimated, internally consistent,
4x the RBA's own model on the same experiment, mechanism plausibly double-counted.
