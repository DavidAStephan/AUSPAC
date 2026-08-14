# §1.-49 follow-up (i) RUN: the double-count is NOT confirmed — the overshoot driver is an i_gap OBJECT MISMATCH, and the remedy-(a) candidate is measured

<!-- model-sha1: 076ded8dd68958d6f9aa4fa064289baef047c6e4 | repo-head: df7bb12 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-14 -->

Evidence in this folder: `x2_consumption_joint.m` → `results_x2_consumption_joint.txt` (the
joint estimation), `tightening_backtest_2224.m` → `tightening_backtest_2224.txt` (the 2022–24
conditional simulation + leg decomposition), `x3_b2c_model_igap.m` →
`results_x3_b2c_model_igap.txt` (the remedy-(a) candidate value). Nothing was written back to
`au_pac.mod`; the tree is dirty with evidence files only.

## 1. The test that was asked for: joint estimation (x2)

`pac_expectation_pac_c` was built in data space from the COMPILED `h_pac_c_*` loadings
(read from `model_object.json`, stamp above — never hardcoded), applied to data counterparts
of the lagged states in model units, ×100 → pp/q. Coverage: 18 of the 18 nonzero-loading
states minus two omissions — `yhat_nmk_gap` (h=0.0039) and `yhat_dw_gap` (h=0.0062), both
procyclical with positive loadings, so their omission ATTENUATES the composite and biases the
test AGAINST confirming the double-count (conservative). The 6 zero loadings (incl. the
`c_hat` netted term and `wt_H_real_gap`) are asserted zero at run time.

Composite diagnostics: std 0.275 pp/q; variance is carried by `yh_ratio_hat` (0.195) and
`tau_PAYG_gap` (0.182); the `i_gap` component is small (0.032); **corr(composite,
i_gap(−1)) = −0.187**. Historically the expectation term is an income/fiscal object, only
weakly rate-correlated — which is the power caveat on any in-sample test of a rate-dimension
double-count.

Results (x1 incumbent = P5 S11 form, OLS + HAC(4); baseline S0 replicates x1's −0.9073
t −2.34 exactly):

| spec | b2_c | t(HAC) | theta_E | t(HAC) |
|---|---|---|---|---|
| S0r incumbent, restricted sample | −0.978 | −2.44 | — | — |
| S1 + composite, theta free | −0.943 | −2.35 | +0.119 | 0.31 |
| S2 offset (theta ≡ 1) | −0.682 | −1.70 | — | — |
| S1 2020–21 dropped | −0.757 | −2.87 | −0.221 | −1.36 |
| S3 IV (composite by its own lag) | −0.761 | −1.38 | +1.032 | 0.69 |
| S1 pre-2008 | −0.240 | −0.69 | −0.443 | −2.05 (wrong sign) |
| S1 pre-2015 | −0.689 | −1.90 | −0.328 | −1.99 (wrong sign) |

**On the stated decision object: b2_c does NOT collapse.** It survives ≈ −0.7 to −0.95 in
every full-sample spec. The double-count hypothesis is **NOT CONFIRMED** by the direct test.
Two subsidiary facts: (a) the free expectation weight is ≈ 0 everywhere and wrong-signed
pre-2008/pre-2015 — the data never asks for the expectation term stacked on top (theta = 1 is
rejected at ~5% in S1: (0.119−1)/0.382 = −2.31); (b) S2 shows that CONDITIONAL on the weight-1
stack, the data wants b2_c ≈ −0.68 — almost exactly the live −0.71, i.e. the live combination
is internally coherent with this panel.

## 2. The decisive system-level fact: the 2022–24 conditional simulation

Controlled-shock replay to 2022Q1, then eps_i-inversion onto the ACTUAL cash path vs cash
HELD at 2022Q1 (rho_af decay identical in both; delta isolates the rate path; population is
exogenous so the delta IS per-capita):

- Model-imputed consumption effect of the ~425bp tightening: **−6.35 pp by 2024Q4**
  (−1.49 pp per 100bp), still widening at horizon end. GDP delta −2.68 pp, u_gap +1.79 pp.
- MARTIN comparator: ~−0.35 pp/100bp ⇒ ≈ −1.5 pp for the episode.
- Actual consumption ran only **−2.37 pp below trend cumulated** over the same window
  (estimation-panel dln_c), with the real-income squeeze ALSO contractionary in reality.

The model attributes to the rate path alone ~2.7× the entire observed below-trend shortfall
and ~4.2× MARTIN — the IRF-scale overshoot reproduces out of sample, so **accept-and-document
(remedy iii) is no longer tenable** on the RBA-comparability criterion.

Leg decomposition of the −6.35 (cum pp @2024Q4): **direct b2_c −5.77**, expectation −2.00,
EC pull +3.03, DSR −0.53, rest −1.07. The episode overshoot is the DIRECT leg, not the
expectation stack — the opposite attribution to the one §1.-49 opened with (on the 100bp IRF
the two legs looked comparable @Q12; under a sustained gap the direct flow dominates).

## 3. The mechanism, measured: b2_c multiplies a different object than it was estimated on

- Estimation regressor (x1/f6 and the dataset.csv twin): two-sided HP(1600) gap of the
  quarterly cash rate — std 0.19, AR1 0.884. Over 2022–24 it **peaked at +0.32 %/q** (the
  two-sided trend absorbs most of the tightening); episode integral ≈ 2.05 pp·q. The
  estimated leg evaluated on ITS OWN regressor prices the episode at b2_c×Σ/100 =
  **−1.5 pp (live −0.71) to −1.9 pp (x1 −0.9073)** — right at MARTIN.
- Model state (`au_pac.mod` i_gap, the Taylor-rule deviation with `lambda_i` persistence):
  replayed std 0.495, AR1 0.981, corr with the HP object only **0.464**. In the conditional
  experiment its delta averages ~+0.8 %/q sustained (integral 8.13 pp·q ⇒ −5.77 pp via b2_c).

Same coefficient, ~4× the operand integral ⇒ the 4× overshoot. This is the estimation-space
vs model-space seam again (cf. the M7/beta_uip object-mismatch rulings), not double-counting.

## 4. Remedy-(a) candidate, measured (x3)

Re-estimating the SAME incumbent spec with the regressor swapped to the model's replayed
`i_gap(−1)` (the filtered state the leg actually multiplies in production):

| spec | b2_c on MODEL i_gap | t(HAC) |
|---|---|---|
| M1 full | **−0.340** | −1.14 |
| M1 2020–21 dropped | **−0.279** | −1.57 |
| M2 + replay pac_exp, theta free | −0.375 | −1.38 (theta −0.22, t −0.81) |
| M2 offset (theta ≡ 1) | −0.181 | −0.53 |

Episode arithmetic at the candidate: direct leg −5.77 × (0.34/0.71) ≈ −2.8, total ≈ −3.4 pp —
still above MARTIN but inside the observed envelope; at the theta≡1-consistent −0.18, total
≈ −2.5 pp. Caveat for adjudication: on the smoother model-space regressor b2_c is **not
significant** (the identifying variance is lower); the coefficient-policy question — does the
significant −0.9073 on the WRONG object outrank an insignificant −0.34 on the RIGHT object —
is the principal's call, but the unit-seam precedent (visible-bridge doctrine, M7, beta_uip)
says the object must match first.

## 5. Verdict for the register

- Follow-up (i) RUN. Double-count **NOT CONFIRMED**; expectation stack has no independent
  data support (theta ≈ 0 in both data-space and replay-space versions) but is second-order
  in the episode (−2.0 of −6.35, partly offset by EC +3.0).
- Root cause RE-ATTRIBUTED: **i_gap object/persistence mismatch** between the estimation
  regressor (two-sided HP gap) and the model state (rule deviation vs slow neutral).
- Remedy (ii) (FR-BDF fold-into-PV) is NOT data-motivated. Remedy (iii)
  accept-and-document fails the 2022–24 out-of-sample test.
- **New remedy (a) proposed for adjudication: retranscribe b2_c from the model-consistent
  regression** (−0.34 full / −0.28 ex-COVID; or −0.18 if the weight-1 expectation stack is
  retained as-is). Any change to `au_pac.mod` triggers the full §3 battery (incl. the
  pop_ok/tot_ok legs) — not actioned here.
- Side note: the D26 OOS harness cannot arbitrate — it does not evaluate consumption
  (variables: yhat_au, pi_au, u_meas_rep, dln_Q only).
