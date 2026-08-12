# Slow capital convergence → PEER-A Tobin's-Q accelerator (adopted)

**Date:** 2026-06-25. **Issue:** after a temporary 100bp monetary shock, the non-mining capital
stock (and hence potential output) reverts to its long-run level very slowly — ~7-year half-life,
machine-zero only ~Q1000 (≈250 yr). **Resolution:** adopt an PEER-A Tobin's-Q-style capital-stock
accelerator (`lambda_kacc=0.05`), which actively rebuilds a capital deficit while preserving
TFP→GDP 1:1, SS-neutrality, and the headline monetary gap.

---

## 1. Diagnosis — flow-target investment, no capital-stock feedback

AUSPAC business investment error-corrects to a desired investment **flow** `ib_hat`
(= `ln_Leff_cyc − sigma_nm·rKB_hat`), with **no `(K*−K)` capital-stock term** (au_pac.mod:1785, 1865).
The capital-stock feedback was deliberately removed ("k*=0", au_pac.mod:1782-1784) to kill the
capital→output→target self-reinforcement that caused TFP over-accumulation (k* had drifted to +0.32).
Consequence: a capital deficit is not actively rebuilt — it reverts only via depreciation
(δ+g≈0.021/q → 8.3yr half-life) plus a weak output-gap accelerator. Empirical half-life 7.0yr
(probe_capconv.m); investment troughs −1.6% but overshoots only +0.18% afterward.

**Depth is fine:** AUSPAC business investment troughs −1.6%/100bp vs ECB-(RE)BASE −3.1% — about half.
The −0.42% capital dip → ~−0.15% potential is modest (FR-BDF's "capital doesn't deviate much"). So the
issue is reversion SPEED, not depth.

## 2. Cross-model comparison — how the references model investment

| Model | Investment form | Desired object | Key coefs | Capital convergence |
|---|---|---|---|---|
| AUSPAC (pre) | ECM to investment FLOW + output accel | FLOW | EC b0=0.096, accel b3=0.69, σ=0.545 | ~7yr half-life |
| **FR-BDF** (wp736 eq.63-64) | 2nd-order PAC, EC to FLOW + accel | **FLOW** (K* derived eq.31, substituted out) | EC β0=0.085, accel β3=0.58, σ=0.53 | **~40yr to BGP (documented p.19)** |
| **ECB-BASE** (eq.11-14) | Jorgenson K*→flow target, PAC EC to flow + GDP accel | **FLOW** (K*=S^K·Y/UC, EC on flow) | EC a0=0.169, accel θ=0.5, α=0.372 | slow (same skeleton) |
| **PEER-A** (IMAN A3c, QMAN A3b) | flow-EC **+ Tobin's-Q gap a4·(q−1) + capacity gap** | **CAPITAL STOCK** (q = MRP/user-cost) | Q-gap loading a4 (numeric unpublished) | **fast — active rebuild** |

**Key finding:** AUSPAC's slow convergence is NOT a defect — it is the **FR-BDF / ECB-BASE flow-target
property**, which they share and FR-BDF explicitly documents (~40yr BGP convergence, blamed on "inertial
capital"). AUSPAC's coefficients sit in the reference range (EC 0.096 ∈ [0.085, 0.169]; accel 0.69 ~
[0.5, 0.58]). The "250yr" is machine-zero; the *bulk* reversion (95% by ~31yr, 99% by ~48yr) matches
FR-BDF's ~40yr. **Only PEER-A converges faster — via Tobin's Q (the `a4·(q−1)` capital-gap channel).**

## 3. Estimation — does AU data support a capital-stock accelerator?

`estimate_capital_accelerator{,_v2}.m` (model-consistent regressor: with TFP-consistent desired capital
the gap reduces to `(1/(1−α))·(log Y − log K)`, the output-capital ratio). Result: the capital-gap
coefficient is **consistently right-signed (positive)** and **robust to detrending** (HP/gentle-HP/
Hamilton/linear), but **insignificant** in the investment equation (t ≤ 1.1). The direct stock-adjustment
test (does capital itself error-correct toward desired?) is positive and **significant-ish** (gentle-HP
t=2.47, Hamilton t=1.78) but **slow** (EC≈0.004/q). ⇒ AU capital adjusts toward desired but slowly; the
accelerator's *sign* is data-backed, its *speed* is weakly identified.

## 4. Adoption — PEER-A Tobin's-Q accelerator, calibrated small

New term in the non-mining investment ECM (au_pac.mod:1865):
`+ lambda_kacc*((ln_N_eff + ln_tfp) − ln_K_nm)(-1)` — the capital-stock gap (desired − actual), where
desired = the CES k*=1 level (effective labour + labour-augmenting TFP). This IS the PEER-A `a4·(q−1)`
channel (capital scarce → invest more). Keyed off the **exogenous** desired capital ⇒
- **SS-neutral** (gap = 0 at the k*=1 SS),
- **no TFP loop** (desired excludes actual K → no self-reinforcement; threads the needle the 2026-06-23
  k*=0 fix couldn't),
- **TFP→GDP stays exactly 1.0000**.

**`lambda_kacc = 0.05` CALIBRATED** (per the "calibrate only if unidentified" policy — the speed is
weakly identified): small, sign-consistent with the data, → ~5yr capital half-life (was ~7yr). Not the
implausibly-large point estimates (~1-3, which imply near-instant reversion).

## 5. Results (lambda_kacc=0.05)

- **Capital half-life 7.2 → ~5.2yr**; the Q200 potential tail shrinks ~2× (probe_kacc.m sweep).
- **TFP→GDP = 1.0000** (preserved); **headline monetary gap ~unchanged** (−0.371 → ~−0.370).
- **All gates PASS**: BK VAR/HYBRID/MCE, identities (recon 2.7e-11), **belief-sync 14/0** (accelerator
  is realized-only, doesn't touch the h_pac/belief VAR), moments healthy.
- IRF CSVs regenerated. Gaps ~unchanged (VAR −0.371, MCE −0.383→−0.382, HYBRID −0.416→−0.415);
  level troughs marginally shallower (VAR lnQ −0.395→−0.394, MCE −0.449→−0.446, HYBRID −0.543@Q17→
  −0.530@Q16); piQ unchanged. The accelerator's effect is in the TAIL (faster reversion), not the
  trough — the early-quarter trough forms before the accelerator bites; it speeds the later decay.

## 5b. Dwellings — tried, NOT adopted (durable housing → low leverage)

Extended the same Tobin's-Q accelerator to housing investment (`+lambda_kacc_h*(ln_Leff_cyc − ln_K_dw)`,
keyed off the exogenous housing-demand trend). It works — dwelling 1:1 under pop/TFP **preserved exactly
(1.0000)** — but barely speeds convergence: dwelling-capital half-life 13.0 → 12.2yr (λ=0.05) → 10.5yr
(λ=0.20). **Reason:** dwelling depreciation δ_h=0.00718/q (~2.9%/yr) is half the business rate δ_k (~5.4%/yr)
— houses are durable, so the I/K ratio is low and housing investment has little leverage on the large,
slow-turning housing stock. The slow housing-capital adjustment is therefore **economically realistic**,
not a defect, and the aggregate effect is negligible (agg ln_QN Q200 tail −0.0100 → −0.0086). **Reverted**
(au_pac.mod bit-identical). Lesson: the capital-stock accelerator pays off where δ is high enough to give
investment leverage (non-mining business) but not for durable capital (dwellings) — there slow is correct.

## 6. Provenance
- Probes: `dynare/probe_capconv.m` (convergence characterization), `dynare/probe_depth.m` (transmission),
  `dynare/probe_kacc.m` (λ sweep). Estimators: `data/pac_blocks/estimate_capital_accelerator{,_v2}.m`.
- References: wp736.pdf (FR-BDF eq.31-35 p.33-34, eq.63-64 + Table 4.6.9 p.61-62, convergence p.19);
  ecb-base.pdf (eq.8-14 p.16-18, Table D.3); PEER-A Equation Listing (IMAN A3c, QMAN A3b) + Overview p.6.
