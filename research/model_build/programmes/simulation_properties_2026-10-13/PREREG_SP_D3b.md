<!-- model-sha1: 263a7d0044f17c32fd4c58295d1724e6188977aa | written: 2026-10-14 -->
# PREREG SP.D3b — deterministic terms in the consumption equation (R220; Tier 0, no model change)

Written 2026-10-14 BEFORE the run. The principal (R220, answering the EC ruling question of §1.-819): "investigate whether we need to include
some covid dummies, linear trends, step changes (for 2008q4) in the consumption equation". Record 263a7d0044f1 (SPDL1). Tool
`tools/sp_d_detrm.m`, output `evidence/sp_d/sp_d_detrm.txt`, token `SP_D DETRM: DONE`.

## Method

The SP.D2 PAC-consistent concentrated NLS (the h-vector re-minted at each (EC, L1) grid point, reused from `evidence/sp_d/sp_d_pacnls_H.mat`;
the joint's pe_* history rebuilt by `equation.evaluate`), with deterministic regressors added to the linear part. For a given (EC, L1) all
of them are linear, so each spec is an OLS inside the grid; the profile gives the optimum, the EC 95 % LR interval and the record's LR.

| spec | deterministic terms |
|---|---|
| D0 | none (full sample) |
| D1 | COVID: one dummy per quarter 2020Q1–2021Q4 (the SP.C / LB1 device) |
| D2 | D1 + a constant in the host (a drift in consumption growth not in the target) |
| D3 | D1 + a TARGET step at 2008Q4: regressor EC·1[t−1 ≥ 2008Q4] (the target level shifts by δ; coefficient / EC = δ) |
| D4 | D1 + a TARGET linear trend: regressor EC·(t−1) (the consumption/permanent-income ratio drifts by τ per quarter) |
| D5 | D1 + target step 2008Q4 + target trend |
| D6 | D1 + a host-growth step at 2008Q4 (1[t ≥ 2008Q4] in the growth equation) |
| D7 | D1 + COVID re-opening: one dummy per quarter 2022Q1–2022Q4 (the transfer leg's wrong sign may be the unwind) |

Because EC is gridded, the target-step and target-trend regressors are EC·D and EC·t at each grid point, so δ and τ are read directly.
Their own expectations are NOT minted (a known one-off shift and a deterministic drift); disclosed.

Reported per spec: the optimum (EC, L1), the EC 95 % LR interval, the record point's LR, every short-run leg and deterministic coefficient
with t (vs 0 and vs anchor), θ_E at the optimum, SSR, BIC (k = the free linear terms + 2), the residual AR(1). Long run alongside: the
SP.D H5 DOLS of ln C − AU_HH_OCOR_L (rate gaps), with a 2008Q4 step and with a linear trend, full and ex-2020/21.

## Reading rules

A deterministic term is SUPPORTED if |t| ≥ 1.96 AND the spec's BIC is lower than D1's (the COVID dummies are the baseline device). The
question for the principal is whether any supported term (i) moves the EC interval, (ii) identifies the short-run legs (R214's set), or
(iii) removes the transfer leg's wrong sign. Nothing is adopted here: a supported term goes to the principal as a ruling question.
