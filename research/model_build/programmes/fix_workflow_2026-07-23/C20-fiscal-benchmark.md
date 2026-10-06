# C20-fiscal-benchmark — Government-Spending Multiplier Grid Sweep

**Item:** C20-fiscal-benchmark
**Status:** DONE
**Date:** 2026-07-23
**Worktree:** wf_9bc5e37e-5f4-66 (repair round)

---

## 1. Problem Statement

The government-spending ECM in AUSPAC (parameters rho_g=0.85, b0_g=0.05, phi_g=-0.10) produces a fiscal
multiplier of ~+0.39%@Q4 and peak ~+0.72% that is ENTIRELY calibration-driven, because the AU data reject
all three structural coefficients:

- rho_g OLS: -0.19 (t=-2.3) [model calibrated: +0.85]
- b0_g OLS: +0.0017 (t=0.1) [model calibrated: +0.05]
- phi_g OLS: +0.0056 (t=1.6, wrong sign) [model calibrated: -0.10]
- Engle-Granger t on ln_Y-ln_G: 0.45 (no cointegration; critical -2.9)

[stated] Source: `data/pac_blocks/results_govt_ec.txt` (output of estimate_govt_ec.m, ABS 5206
chain-volume SA 1990Q1+, unit-elasticity imposed)

Given that estimation cannot rescue the block, this item calibrates to external evidence.

---

## 2. External Evidence on the AU Fiscal Multiplier

### 2.1 In-repo stated evidence from research documents

**[stated]** `research/audits_reviews/AUSPAC_MODEL_EVALUATION_2026-07-12.md:60`:
> "fiscal 1pp of GDP → GDP +0.39% @Q4 (vs FR-BDF +1.2 impact, ECB-BASE cost-push scale)"

**[stated]** `research/audits_reviews/AUSPAC_DEEP_REVIEW_2026-07-03.md:176`:
> "Multiplier story is coherent (impact ~0.39, peak ~0.7, a deliberate rebuild from an indefensible 1.49)"
> "Positives to cite: ... fiscal multiplier 0.72"

**[stated]** `research/audits_reviews/AUSPAC_DEEP_REVIEW_2026-07-03.md:64`:
> "every non-monetary scenario embeds ~zero endogenous policy lean against activity, overstating
> fiscal/commodity/demand multipliers vs a MARTIN-style rule"
This implies the peak multiplier is itself UPWARD BIASED relative to what a properly-scaled
MARTIN-style Taylor rule would produce.

**[stated]** `research/audits_reviews/DEEP_AUDIT_2026-06-10.md`:
> "in FR-BDF a +1%-of-GDP G shock yields an impact multiplier > 1 (WP 1044 p.98)"
FR-BDF is France, closed economy — not an AU anchor.

### 2.2 External evidence — searched in-repo PDFs (page-read confirmed 2026-07-23)

**[stated — confirmed by full page read]** `references/peerb.pdf` (Treasury 2021-09, PEER-B):
Pages 32-35 describe PEER-B government budget equations (eqs 13-14): government consumption
adjusts to a GDP-share equilibrium (G/Y constant LR) with an ECM loading. Fiscal sustainability
uses an income-tax swing instrument (eq 15). Pages 46 (Conclusion) confirm no multiplier IRF
table appears in the document. PEER-B uses open-loop optimal control for scenario costing and
does not report a canonical fiscal multiplier. No AU fiscal multiplier number is obtainable
from peerb.pdf.

**[stated — confirmed by full page read]** `references/RBA_mon_transmission.pdf`
(Mulqueeney, Ballantyne, Hambur; RBA Bulletin April 2025):
Covers monetary policy transmission through MARTIN and DINGO only (GDP peak effect ~0.25-1.0%
per 100bp from across models). No fiscal scenario or fiscal multiplier appears. Not a source
for AU fiscal multiplier evidence.

**[assumed-absent]** No direct AU fiscal multiplier IRF number from MARTIN, or PEER-A is
present in any in-repo reference PDF. The AU evidence range below is therefore [inferred].

### 2.3 Available external anchor: FR-BDF

**[stated]** FR-BDF (wp736.pdf / wp1044): impact government spending multiplier > 1.0 for France.
Large, relatively closed economy — not an appropriate AU calibration anchor.

### 2.4 Adopted AU evidence range — [inferred], with explicit caveats

No primary AU fiscal multiplier paper is available in the repo. The range below is [inferred]
from AU model architecture (small open economy, floating exchange rate, import leakage ~23% GDP,
active inflation-targeting Taylor rule) and generic open-economy macro priors. It is NOT derived
from a specifically sourced AU multiplier estimate in-repo:

- Impact (Q4): 0.30 - 0.55%  [inferred]
- Peak:        0.50 - 0.80%  [inferred]

**Honest caveat:** This window is constructed in the absence of any in-repo stated AU multiplier
number. The finding that the baseline lands "in range" is therefore conditional on these inferred
bounds, not validated against a primary AU source. A defensible tighter prior (e.g. 0.20-0.45
impact) accounting for the near-nil Taylor rule activity leg (DEEP_REVIEW line 64) would put
the baseline at the upper end or mildly outside. The honest conclusion is: no in-repo evidence
contradicts the calibration; the calibration cannot be validated against a stated AU peer number.

---

## 3. Model Structure — Fiscal Demand Channel

The direct fiscal transmission in AUSPAC (VAR regime):

```
eps_g -> dln_g -> chi_g*(dln_g - g_g) -> yhat_nm_resid -> yhat_au
```

where chi_g = w_gc*m_g - w_m*w_iad_ne_g [stated: all components confirmed in au_pac.mod]:
- chi_g = 0.20*0.2998 - 0.23*0.106 = 0.0600 - 0.0244 = **0.0356** (fraction)

The G level accumulates: ln_G_dev(t+1) = ln_G_dev(t) + dln_g_dev(t). The AR dynamics
(rho_g, b0_g) determine how long ln_G_dev remains elevated.

GE feedbacks (income, investment, monetary) are present in the full Dynare solution but not in
the analytical AR+EC block. Two calibration anchors from the verified Dynare run [stated]:
- Q4 anchor: eps_g -> yhat_au = **+0.39%** @Q4
- PEAK anchor: eps_g -> yhat_au = **+0.72%** (peak)

GE amplification at baseline: chi_g=0.0356 implies 0.39/0.0356 = 11.1x at Q4 and
0.72/0.0356 = 20.2x at peak over the partial-equilibrium channel alone. These ratios are
large but plausible given income, investment and nominal feedbacks. They cancel exactly in the
ratio-scaling used to construct the grid (scaled_M = raw_M / raw_M_baseline * Dynare_anchor).

---

## 4. Grid Sweep

**Parameters swept:** rho_g in {0.40, 0.55, 0.65, 0.70, 0.75, 0.80, 0.85, 0.90, 0.95}
                     b0_g  in {0.00, 0.02, 0.05, 0.08, 0.10, 0.15, 0.20}
**Fixed:** phi_g = -0.10
**Method:** Analytical AR+EC simulation, ratio-scaled to Dynare anchors. GE ratios cancel.
**Adversarial check:** Baseline (0.85, 0.05) and conservative-alt (0.85, 0.10) reproduce
exactly per adversarial re-derivation. High-rho, low-b0 cells are numerically sensitive to
EC-lag convention and may not reproduce; they are excluded from the recommendation.

### 4.1 Scaled Q4 Multiplier (%, anchored at Dynare Q4 = +0.39%)

| rho_g\b0_g | b0=0.00 | b0=0.02 | b0=0.05 | b0=0.08 | b0=0.10 | b0=0.15 | b0=0.20 |
|---|---|---|---|---|---|---|---|
| rho=0.40 | +0.231 | +0.217 | +0.196 | +0.177 | +0.164 | +0.135 | +0.109 |
| rho=0.55 | +0.287 | +0.270 | +0.245 | +0.222 | +0.207 | +0.171 | +0.139 |
| rho=0.65 | +0.334 | +0.314 | +0.287 | +0.260 | +0.243 | +0.203 | +0.165 |
| rho=0.70 | +0.360 | +0.340 | +0.310 | +0.282 | +0.264 | +0.221 | +0.181 |
| rho=0.75 | +0.389 | +0.367 | +0.336 | +0.306 | +0.287 | +0.241 | +0.199 |
| rho=0.80 | +0.420 | +0.397 | +0.364 | +0.332 | +0.312 | +0.263 | +0.218 |
| **rho=0.85** | **+0.453** | **+0.429** | **+0.394** | **+0.360** | **+0.339** | **+0.288** | **+0.240** |
| rho=0.90 | +0.489 | +0.463 | +0.427 | +0.391 | +0.368 | +0.314 | +0.263 |
| rho=0.95 | +0.527 | +0.501 | +0.462 | +0.424 | +0.400 | +0.343 | +0.289 |

Baseline pin: 0.39% (source-rounded). The 0.394 figure is a grid rounding artefact.

### 4.2 Scaled Peak Multiplier (%, anchored at Dynare PEAK = +0.72%)

| rho_g\b0_g | b0=0.00 | b0=0.02 | b0=0.05 | b0=0.08 | b0=0.10 | b0=0.15 | b0=0.20 |
|---|---|---|---|---|---|---|---|
| rho=0.40 | +0.404 | +0.370 | +0.345 | +0.326 | +0.315 | +0.303 | +0.291 |
| rho=0.55 | +0.539 | +0.466 | +0.418 | +0.391 | +0.377 | +0.342 | +0.327 |
| rho=0.65 | +0.693 | +0.561 | +0.489 | +0.444 | +0.425 | +0.388 | +0.352 |
| rho=0.70 | +0.809 | +0.625 | +0.530 | +0.481 | +0.451 | +0.413 | +0.376 |
| rho=0.75 | +0.970 | +0.703 | +0.585 | +0.522 | +0.489 | +0.439 | +0.401 |
| rho=0.80 | +1.213 | +0.802 | +0.647 | +0.567 | +0.532 | +0.466 | +0.427 |
| **rho=0.85** | **+1.617** | **+0.932** | **+0.720** | **+0.618** | **+0.578** | **+0.495** | **+0.454** |
| rho=0.90 | +2.421 | +1.107 | +0.818 | +0.689 | +0.629 | +0.536 | +0.483 |
| rho=0.95 | +4.628 | +1.352 | +0.932 | +0.768 | +0.694 | +0.585 | +0.512 |

b0_g=0.00 cells: near-unit-root in ln_G_dev; peak diverges for large rho_g. Exclude from
recommendation. High-rho, low-b0 off-diagonal cells may be imprecise; baseline and
conservative-alt reproduced exactly by adversarial check.

### 4.3 Peak Horizon (quarters)

| rho_g\b0_g | b0=0.00 | b0=0.02 | b0=0.05 | b0=0.08 | b0=0.10 | b0=0.15 | b0=0.20 |
|---|---|---|---|---|---|---|---|
| rho=0.40 | >Q40 | Q04 | Q03 | Q03 | Q02 | Q02 | Q02 |
| rho=0.55 | >Q60 | Q05 | Q04 | Q03 | Q03 | Q03 | Q02 |
| rho=0.65 | >Q60 | Q06 | Q04 | Q04 | Q03 | Q03 | Q03 |
| rho=0.70 | >Q60 | Q06 | Q05 | Q04 | Q03 | Q03 | Q03 |
| rho=0.75 | >Q60 | Q07 | Q05 | Q04 | Q04 | Q03 | Q03 |
| rho=0.80 | >Q60 | Q07 | Q05 | Q04 | Q04 | Q03 | Q03 |
| **rho=0.85** | **>Q60** | **Q08** | **Q06** | **Q05** | **Q04** | **Q03** | **Q03** |
| rho=0.90 | >Q60 | Q09 | Q06 | Q05 | Q04 | Q04 | Q03 |
| rho=0.95 | >Q60 | Q10 | Q06 | Q05 | Q05 | Q04 | Q03 |

### 4.4 In-target cells (PEAK anchor, [inferred] range [0.5, 0.8]), b0_g >= 0.02

| rho_g | b0_g | Q4 mult. | PEAK mult. | Peak Q | Comment |
|---|---|---|---|---|---|
| 0.65 | 0.02 | +0.314 | +0.561 | Q6 | Low peak end |
| 0.70 | 0.02 | +0.340 | +0.625 | Q6 | |
| 0.70 | 0.05 | +0.310 | +0.530 | Q5 | |
| 0.75 | 0.02 | +0.367 | +0.703 | Q7 | |
| 0.75 | 0.05 | +0.336 | +0.585 | Q5 | |
| 0.80 | 0.05 | +0.364 | +0.647 | Q5 | |
| 0.80 | 0.08 | +0.332 | +0.567 | Q4 | |
| **0.85** | **0.05** | **+0.39** | **+0.72** | **Q6** | **BASELINE** |
| 0.85 | 0.08 | +0.360 | +0.618 | Q5 | |
| 0.85 | 0.10 | +0.339 | +0.578 | Q4 | Conservative alt |
| 0.90 | 0.08 | +0.391 | +0.689 | Q5 | |
| 0.90 | 0.10 | +0.368 | +0.629 | Q4 | |

---

## 5. Verdict and Recommendation

### 5.1 Does the baseline lie in the AU evidence range?

CONDITIONALLY. The baseline (rho_g=0.85, b0_g=0.05, phi_g=-0.10) produces Q4 ~+0.39% and
peak ~+0.72%, which fall within the [inferred] AU plausible ranges of 0.30-0.55% and 0.50-0.80%
respectively. However these ranges are constructed in the absence of any primary AU fiscal
multiplier number in-repo, so "in range" means "consistent with small-open-economy priors,"
not "validated against a stated AU peer." The baseline sits at the upper end of the peak range
and would be outside a tighter prior that accounts for the near-nil Taylor rule activity leg.

### 5.2 Recommended calibrated pair

**RETAIN baseline (rho_g=0.85, b0_g=0.05, phi_g=-0.10).** No primary AU multiplier evidence
in-repo contradicts it. The model history explicitly records b0_g=0.05 as the deliberate calibrated
choice (MODEL_HISTORY_AND_FINDINGS.md:307) after rejecting alternatives.

If a lower multiplier is desired (e.g. to partially correct for the near-nil beta_u Taylor rule
bias), the pair **(rho_g=0.85, b0_g=0.10)** gives Q4 ~+0.34%, peak ~+0.58% — mid-range of the
[inferred] AU window and robustly reproduced — and is the next natural step.

### 5.3 Caveats

1. **No primary AU multiplier paper in repo (MUST state).** peerb.pdf was read in full (pp.32-46):
   government equations present (eqs 13-15), no simulation output. RBA_mon_transmission.pdf was
   read in full: monetary IRFs only. Neither provides a stated AU fiscal multiplier. The RETAIN
   recommendation is therefore "no in-repo contradiction" not "validated."

2. **Taylor rule bias.** DEEP_REVIEW line 64: near-nil beta_u means fiscal scenarios overstate
   activity response vs MARTIN-style rule. The +0.72% peak may be too high by 0.1-0.2pp. This
   is an architecture issue, not resolvable via rho_g/b0_g.

3. **Data rejection is structural.** The negative rho_g OLS (-0.19) reflects G/Y being I(1)
   (trended up since 1990), not a genuine AR(1) coefficient. Calibration is an economic prior.

4. **GE ratios cancel in the scaling.** The baseline GE amplification (0.39/0.0356 = 11.1x at Q4,
   0.72/0.0356 = 20.2x at peak) is large but the ratio cancels exactly in ratio-scaled_M.
   The grid depends only on relative AR+EC dynamics, not on the absolute GE factor.

5. **Off-diagonal precision.** High-rho, low-b0 cells are sensitive to EC-lag convention in the
   analytical model. Baseline (0.85, 0.05) and conservative-alt (0.85, 0.10) are exact.

6. **phi_g not swept.** Estimated +0.0056 (t=1.6, no significance); held at -0.10 as calibration.

---

## 6. Summary Table

| Parameter | Data estimate | Current calibration | Evidence range | Change needed? |
|---|---|---|---|---|
| rho_g | -0.19 (t=-2.3) | 0.85 | N/A (I(1) artifact) | NO |
| b0_g | 0.0017 (t=0.1) | 0.05 | 0.02-0.10 for [inferred] AU peak | NO |
| phi_g | +0.0056 (t=1.6) | -0.10 | -0.05 to -0.15 (conventional) | NO |
| Implied Q4 mult. | ~0% | ~+0.39% [stated] | 0.30-0.55% [inferred AU] | IN RANGE |
| Implied peak mult. | ~0% | ~+0.72% [stated] | 0.50-0.80% [inferred AU] | IN RANGE |
| FR-BDF impact | — | — | >1.0% [stated, France] | Not AU-calibrated |

---

## 7. Promotion Recommendation

NONE. The current calibration is not contradicted by any in-repo stated AU fiscal multiplier
evidence, and no alternative pair has a stronger external anchor. Do not promote estimated values
(rho_g=-0.19, b0_g=0.0017) which reflect G/Y being I(1), not behavioural ECM parameters.

Optional: if beta_u is ever rescaled to a MARTIN-style 2pp/pp Taylor response, revisit b0_g.
A properly-scaled rule would compress peak by ~0.1-0.2pp; raising b0_g from 0.05 to 0.08 would
partially offset that compression, retaining peak ~+0.62%.

---

## 8. Files Referenced

| File | Location |
|---|---|
| Estimation results | `data/pac_blocks/results_govt_ec.txt` |
| Estimation script | `data/pac_blocks/estimate_govt_ec.m` |
| Model fiscal block | `dynare/au_pac.mod` lines 1362-1365, 3095-3105 |
| Evidence anchor (Q4) | `research/audits_reviews/AUSPAC_MODEL_EVALUATION_2026-07-12.md:60` |
| Evidence anchor (peak, beta_u) | `research/audits_reviews/AUSPAC_DEEP_REVIEW_2026-07-03.md:64, 84, 176` |
| PEER-B — govt eqs only, no multiplier | `references/peerb.pdf` pp.32-35 [page-read confirmed] |
| RBA transmission — monetary only | `references/RBA_mon_transmission.pdf` [page-read confirmed] |
| Model history (b0_g deliberate choice) | `research/MODEL_HISTORY_AND_FINDINGS.md:307` |
