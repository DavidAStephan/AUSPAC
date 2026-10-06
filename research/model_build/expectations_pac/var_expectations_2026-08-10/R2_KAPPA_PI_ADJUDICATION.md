# Ruling 2 adjudicated: the "flat AU CPI Phillips curve" is a COVID artefact

<!-- model-sha1: ac9b7459dd2901b946d2c11e0e17c4bd8ca3b3db | repo-head: 017cf43f | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-10 -->

**Question.** The ESAT belief-Phillips row's free OLS gives `kappa_pi = +0.1397 (t = 2.07)`.
`estimate_cpi_phillips.m` gives `−0.015 (t = −0.27)` and is the basis of the repo's standing
"AU CPI Phillips is genuinely flat" finding. Register §1.-33 ruling 2 asked which is right before
spending a cascade.

**Answer. There is no measurement conflict. The two estimators use the same data — and the
difference is that one controls for COVID and the other does not.**

## The decisive table

Everything below is pulled **by date** onto one key (1990Q1–2024Q4), same specification
(lagged price legs, lagged output-gap slack), same sources.

| | `kappa_pi` | se | t | N |
|---|---|---|---|---|
| ESAT design, **6 COVID dummies** | **+0.1397** | 0.0676 | **2.07** | 127 |
| same, **no dummies** | **−0.0320** | 0.0514 | −0.62 | 127 |
| **pre-COVID only** (to 2019Q4), no dummies | **+0.0941** | 0.0798 | 1.18 | 107 |
| **2020Q1 onward only**, no dummies | **−0.1807** | 0.1051 | −1.72 | 20 |

**Twenty observations flip the sign of the Australian Phillips curve.** 2020–21 paired a collapsing
output gap with the inflation surge that followed, which is exactly the configuration that drags a
fitted slope negative. Control for it and the slope is positive and significant; the pre-COVID
subsample corroborates the sign independently, with no dummies involved.

The two data sources are not in conflict either — at correct dates the competing inflation gaps
correlate **1.0000** and the competing output gaps **0.9933**. Swapping either changes `kappa_pi`
by less than 0.011:

| | `kappa_pi` | t |
|---|---|---|
| LHS `dataset.csv`, slack `dataset.csv` | +0.1397 | 2.07 |
| LHS `dataset.csv`, slack `estimation_data` | +0.1440 | 2.10 |
| LHS `estimation_data`, slack `dataset.csv` | +0.1296 | 1.91 |
| LHS `estimation_data`, slack `estimation_data` | +0.1369 | 2.00 |

## Verdict on ruling 2

The ESAT row's `+0.1397` is the better-identified estimate. The shipped
`kappa_pi_belief = 5.1182` (= 0.0512 × 100) is a **1%-contraction prior**, i.e. a calibration,
sitting at roughly **37% of what the data say**. The defensible range is about **0.09–0.14**
(9.4–14.0 model units): the pre-COVID estimate at the bottom, the COVID-controlled full sample at
the top.

Doctrine — *"never impose a stylised fact against a significant estimate"* — points at adoption,
and unlike the original framing there is no countervailing measurement to reconcile.

## The whole belief-Phillips row, date-aligned (this is the package for the cascade)

Lagged price legs throughout — the belief row *must* use lagged legs, because a companion VAR's
regressors have to be predetermined.

| coef | shipped (belief) | +COVID | t | no COVID | t | pre-COVID | t | verdict |
|---|---|---|---|---|---|---|---|---|
| `lambda_pi` | 0.2531 | 0.2749 | 2.81 | 0.2149 | 2.10 | 0.1817 | 1.71 | **leave** — data agree with the shipped value |
| **`kappa_pi`** | **0.0512** | **0.1397** | **2.07** | −0.0320 | −0.62 | 0.0941 | 1.18 | **ADOPT** — the one significant miss; shipped is 37% of the estimate |
| `alpha_pc` | 0.0010 | 0.0425 | 0.51 | 0.0644 | 0.69 | 0.0073 | 0.08 | **leave** — see the timing note below |
| `beta_pc_m` | −0.0003 | 0.0310 | 1.41 | 0.0299 | 1.25 | 0.0073 | 0.31 | ruling 3 — theory-target case, not a significance case |
| `gamma_oil` | 0.0239 | −0.0052 | −0.41 | −0.0073 | −0.53 | 0.0014 | 0.11 | **consider zeroing** — data say 0, and live `gamma_oil` is already 0 |

**A timing trap worth recording, because it nearly produced a false headline.** The date-fixed
direct estimator returns `alpha_pc = 0.3826 (t = 4.40)` — strongly significant — against a shipped
belief value of 0.0010, which looks like a 380× miss. It is not. That estimator puts `piQ_gap`
in **contemporaneously**; the belief row must lag it. At the lagged timing the same coefficient is
`0.0425 (t = 0.51)`. VA-price inflation passes into CPI *within the quarter*, not across it, which
is economically sensible for two deflators measured on the same quarter's data. **`alpha_pc_belief
≈ 0` is the right answer to the question the companion is actually allowed to ask.**

`gamma_oil_belief = 0.0239` is the row's other oddity: the data say zero at every sample cut and
the live `gamma_oil` is already zero, so the belief value is the outlier. Zeroing it would also
let the inverted `check_belief_sync` Tier-1a leg — which currently *requires*
`gamma_oil_belief ≠ gamma_oil` — be retired.

## Two things this turned up that are bigger than the ruling

**1. A live alignment bug in `estimate_cpi_phillips.m`.** It aligns `estimation_data.mat`
(132 obs, **1993Q2–2026Q1**) against `l2_data_layer_v2.mat` (140 obs, **1990Q1–2024Q4**) by
*length*:

```matlab
trim = T_L - T_est;          % 140 - 132 = 8
piQ  = piQ_full(trim+1:end); % takes 1992Q1..2024Q4
```

The two artefacts end **five quarters apart**, so every L2-sourced price leg is misdated by five
quarters against the LHS and the slack. `estimation_data.mat` carries **no date vector at all**, so
nothing in the pipeline *can* align by date. The `assert(numel(piQ) == T_est)` immediately below
gives false comfort: it checks the length the trim just forced to match, so it cannot fail — the
same "guard that cannot fail" pattern as the NaN-printing gate. Date-aligning moves that
estimator's `kappa_pi` from −0.0177 to −0.0517 and will move its `alpha_pc`/`beta_pc_m`/`gamma_oil`
too. **This is the 2026-08-09 defect class, still live in a shipped estimator.**

**2. The standing "AU is FLAT" claim needs revisiting.** It is asserted in `CLAUDE.md` (the
`theta_yed` note: *"AU is FLAT (kappa_pi=-0.015, t=-0.27, results_cpi_phillips)"*), in the paper,
and as `EMPIRICAL_ISSUES Issue 3`. It rests entirely on the undummied, misaligned estimate. It is
cited elsewhere as corroboration for other rulings, so it should be re-examined rather than
quietly amended.

## Method note, recorded because it nearly produced a wrong answer

The first pass at this ran the ladder on the shipped **length-trimmed** design and appeared to
*refute* the COVID hypothesis (every variant flat, including one built to match the ESAT design).
A second pass then appeared to find that the two output-gap series were **uncorrelated (0.0107)** —
the signature of the 2026-08-09 scramble. Both were artefacts of mapping `estimation_data.mat`
onto the wrong dates: it ends 2026Q1, and it had been aligned to 2024Q4. Only after putting every
series on an explicit date key did the real answer appear, and it was the original hypothesis.

**The lesson is the one the repo already learned once and has now paid for twice: a series with no
date vector will be aligned by length, and length alignment fails silently.** Both wrong turns came
from that single missing date vector — first in the shipped estimator, then in the diagnostic
written to audit it.
