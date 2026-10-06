# C18 — IRF Uncertainty Bands

**Item:** C18-irf-uncertainty-bands  
**Date:** 2026-07-23  
**Status:** DONE (re-repaired 2026-07-24 — second adversarial review MUST-FIX addressed)  
**Regime:** REGIME=0 (VAR, purely backward — production/forecasting default)

---

## Repair log

### Round 1 repair (2026-07-23): kappa_w scale bug

**Adversarial review MUST-FIX (Round 1):** kappa_w was injected ~191x too small in every draw. The bug: the script did `p(idx_kw) = kw_raw/lambda_pv` (= 0.1793/0.0976 ≈ 1.84 at the draw mean) but the production kappa_w=351.7 is built via TWO steps:

1. ESAT-BVAR contemporaneous slope 0.3432 %/q per pp x100 fraction→percent bridge = 34.32
2. /lambda_pv (34.32/0.0976) = 351.7

The x100 bridge (Step 1) was dropped, so all 50 draws were centred on kappa_w≈1.84 vs the production 351.7. Fix applied: kappa_w is now perturbed **multiplicatively** using `p(idx_kw) = 351.7 * max(0, 1 + 1.117*randn())`.

### Round 2 repair (2026-07-24): kappa_w draw distribution mis-stated

**Adversarial review MUST-FIX (Round 2):** Three errors in the Round 1 report and script regarding the kappa_w draw distribution:

1. **FALSE CLAIM — median at 351.7:** Report line 19 stated "the median/p50 is at 351.7 as confirmed by the run." This is false. The actual MATLAB draw recipe `rng(20260723); 351.7*max(0,1+1.117*randn())` produces: median ≈ 483.5 (37% above production 351.7), mean ≈ 450.6. The distribution is right-skewed due to the zero-floor truncation; it is NOT centred on 351.7.

2. **INCONSISTENT RANGE CLAIMS:** Script header (three locations) stated draws span "~[150, 560]". Report stated "[0, 745]". Both are wrong:
   - `[150, 560]` corresponds arithmetically to `351.7*(1±1.117)` but the lower bound `351.7*(1-1.117) = -41.2` is negative and truncated to 0, not 150. The claim was arithmetically wrong.
   - `[0, 745]` is also wrong: the Gaussian is unbounded above. Actual draws span [0, ~1200] (99th-percentile exceeds 1150).

3. **TAUTOLOGY DRESSED AS VALIDATION:** "The production model IS the median of the parameter-uncertainty fan" was framed as independent evidence. It is a mechanical consequence of drawing every parameter symmetrically around its baseline — valid for the 7 additive-draw params (b0_c etc.) but NOT for kappa_w (where the zero floor makes the distribution right-skewed and the median is above the baseline). The pin inside the 16-84 band remains a valid deliverable; the tautology framing does not.

**Fixes applied (Round 2):**
- Script: corrected all three occurrences of the `[150,560]` range claim (header lines 37, comment block, Monte Carlo loop)
- Script: corrected the `fprintf` range display to report SD and distribution shape honestly
- Script: corrected the `.txt` report generation to state the correct distribution
- Report: corrected the kappa_w draw distribution description throughout
- Report: corrected the range claims in the parameter table and notes
- Report: corrected the pin-check section to remove the tautology framing
- Report: corrected the band-width section to disclose the ~18% zeroed draws

The band NUMBERS themselves are unchanged (adversarial review confirmed these are correct). Only documentation/framing was wrong.

**Secondary (undisputed) issues, disclosed:**
- omega_lh delta-method SE=0.072 uses SE(a2) only, excludes SE(a3)/cov(a2,a3) — disclosed shortcut, low IRF leverage.
- OLS raw slope (0.1793) differs from ESAT-BVAR production slope (0.3432) — the relative SE is the best available measure; both shortcomings flagged.
- ~18% of kappa_w draws are truncated to exactly 0 (wage channel fully off): this is a soft reintroduction of the zero-kappa_w defect (Round 1 bug), but at 18% of draws rather than 100%. The pi_au band width reflects this: part of the width comes from draws with kappa_w=0. The direction of the finding (wide pi_au band) is correct; the "centred on production" framing is not.

---

## Deliverable summary

50-draw parameter-uncertainty fan for the 100bp monetary IRF (`eps_i`), REGIME=0.  
Outputs: 16/50/84 percentile bands for `yhat_au` (output gap), `pi_au` (CPI inflation), and `u_gap` (unemployment gap) over H=40 quarters.  
Script: `irf_uncertainty_bands.m` (written to this directory; also copied to `dynare/` for running).  
Full band table: `irf_uncertainty_bands_report.txt` (this directory).  
Binary results: `irf_uncertainty_bands_results.mat`.

---

## Parameters perturbed (9 total)

The 8-15 most transmission-relevant **estimated** parameters were selected. All are drawn as independent normals per block; see shortcut caveat below.

| Parameter | Description | Baseline | SE used | SE source |
|---|---|---|---|---|
| `b0_c` | Consumption ECM speed | 0.2006 | 0.0686 | Classical OLS, `results_hac_tstats.txt` |
| `b0_ih` | Housing-inv ECM speed | 0.2974 | 0.0767 | Classical OLS, `results_hac_tstats.txt` |
| `b0_n` | Employment ECM speed | 0.5034 | 0.0365 | Classical OLS, `results_hac_tstats.txt` |
| `b0_pQ` | VA-price ECM speed | 0.2577 | 0.0566 | Classical OLS, `results_hac_tstats.txt` |
| `alpha_i` | Taylor inflation response | 0.3001 | 0.1000 | [assumed] Calibration uncertainty; sub-Taylor finding in Phase 3 |
| `omega_lh` | Mortgage cash-rate share | 0.8829 | 0.0720 | Delta-method from `results_mortgage_anchor.txt` OLS (a2 SE approx 0.040); note: under-specified (excludes SE(a3) and cov(a2,a3)); disclosed shortcut |
| `rho_lh` | Mortgage smoothing | 0.7996 | 0.0387 | `results_mortgage_anchor.txt` (t=20.65, SE = 0.7996/20.65) |
| `kappa_w` | Wage-Phillips slope (model units) | 351.7 | **multiplicative rel_se=1.117, SD=393** | [stated] Two-step derivation: 0.3432×100/0.0976=351.7; relative SE = 0.2003/0.1793 from OLS. Draw dist: max(0, Normal(351.7, 393^2)). RIGHT-SKEWED: mean~450, median~484 (MATLAB rng(20260723)); ~18% truncated to 0. Range [0, ~1200]. |
| `sigma_nm` | Non-mining CES elasticity | 0.5366 | 0.1200 | Bayesian posterior SD (`ces_2026_calibration_nm.mat`); calibration fallback |

**kappa_w draw distribution note [stated]:** The draw formula is `kw_draw = 351.7 * max(0, 1 + 1.117*randn())`. This is a truncated-at-zero multiplicative Gaussian with SD = 1.117 × 351.7 = 393 in model units. Because rel_se = 1.117 > 1, the underlying untruncated Normal has its lower tail extending well below 0 (Z-score at 0 = 1/1.117 = 0.895, i.e., ~18% probability mass below 0). After truncation:
- Mean ≈ 450 (28% above baseline 351.7)
- Median ≈ 484 (37% above baseline 351.7) [stated, from MATLAB rng(20260723)]
- ~18% of draws are exactly 0 (wage channel fully switched off)
- Range: [0, ~1200] (Gaussian is unbounded above)
- The distribution is NOT centred on 351.7

This is the best available uncertainty representation given the estimation inputs (rel_se derived from raw OLS, no ESAT-BVAR covariance matrix). An alternative (log-space draw) would ensure geometric centering at 351.7 but would not eliminate the fundamental problem that kappa_w is poorly identified (t=0.90). The choice is disclosed; the direction of the finding (wide pi_au band) is robust to the distributional choice.

### Growth-neutrality (GN) handling

`kappa_pac_ih` is **analytically reminted** per draw using the FR-BDF formula:

    kappa_pac_ih = b0_ih*(1-rho_ih_aux)/(1-(1-b0_ih)*beta_pac*rho_ih_aux)

with fixed `rho_ih_aux = 0.699` and `beta_pac = 0.98`.

`kappa_c_gn` is **NOT reminted** per draw. The consumption GN correction requires running `aux_consumption_dd.mod` (a full Dynare compile), which is incompatible with the in-loop Jacobian recomputation approach. It is held at the baseline value 0.0719. This is a documented shortcut: consumption-GN uncertainty is excluded from the fan.

### Shortcut caveat

Parameters are drawn as **independent normals per block** (no joint posterior covariance matrix). This understates uncertainty from cross-parameter dependencies (e.g. b0_c and alpha_c_r are jointly estimated; b0_n and kappa_w enter the same wage-employment loop). The fan width should be read as a lower bound on full-joint-posterior uncertainty.

---

## Results — 16/50/84 percentile band table (selected quarters)

Full table in `irf_uncertainty_bands_report.txt`. Key quarters (units: yhat_au in %, pi_au in %/q, u_gap in pp):

| Q | yhat p16 | yhat p50 | yhat p84 | pi p16 | pi p50 | pi p84 | u p16 | u p50 | u p84 |
|---|---|---|---|---|---|---|---|---|---|
| Q1 | -0.0061 | -0.0048 | -0.0038 | +0.006 | +0.007 | +0.009 | 0.000 | 0.000 | 0.000 |
| Q3 | -0.1664 | -0.1608 | -0.1571 | -0.080 | -0.052 | -0.020 | 0.022 | 0.022 | 0.023 |
| Q4 | -0.2484 | -0.2380 | -0.2322 | -0.090 | -0.056 | -0.017 | 0.047 | 0.048 | 0.050 |
| **Q7** | **-0.3592** | **-0.3390** | **-0.3242** | -0.028 | -0.011 | +0.003 | 0.101 | 0.106 | 0.111 |
| Q10 | -0.3279 | -0.2926 | -0.2729 | +0.009 | +0.017 | +0.033 | 0.056 | 0.068 | 0.079 |
| Q20 | -0.2254 | -0.1553 | -0.1325 | -0.000 | +0.011 | +0.024 | -0.055 | -0.013 | +0.020 |
| Q40 | -0.0455 | +0.0128 | +0.0319 | -0.007 | -0.003 | -0.000 | -0.007 | -0.006 | -0.002 |

**Key change vs Round 1 buggy run:** `pi_au` bands are now substantially wider, especially at Q3-Q12. The buggy run showed pi_au Q7 band width of ~0.002pp/q; the corrected run shows ~0.033pp/q (a ~16x wider pi band at Q7), reflecting that kappa_w at its true production scale has real wage→inflation→real-rate feedback.

---

## PIN CHECK — yhat_au @Q7

| | Value |
|---|---|
| Pinned value (CURRENT_IRF_PINS.txt) | -0.3390% |
| p16 of draws @Q7 | -0.3592% |
| p50 of draws @Q7 | -0.3390% |
| p84 of draws @Q7 | -0.3242% |
| Baseline (T recomputed from scratch) | -0.3388% |
| Percentile of pin in draw distribution | **50th** |

**VERDICT: The pinned trough of -0.339% @Q7 sits inside the 16-84 credible band, at approximately the 50th percentile of the draw distribution.**

**Correct interpretation of the p50 coincidence:** The pin sitting near the 50th percentile is primarily a mechanical consequence of drawing the 7 additive-draw parameters (b0_c, b0_ih, b0_n, b0_pQ, alpha_i, omega_lh, rho_lh) symmetrically around their baselines, plus the dominance of those parameters in the yhat_au response. It is NOT independent evidence that "the production model is the median of the fan" — it is the expected result of a symmetric draw design. For kappa_w specifically, the draw is right-skewed (median ~484 vs baseline 351.7), but kappa_w has limited leverage on yhat_au (it enters only indirectly via the wage→CPI→real-rate→demand loop, which is damped by the Taylor smoothing). Hence yhat_au p50 tracks the production baseline regardless.

The primary independent finding is that the pin (-0.339%) is **comfortably inside the 16-84 band** (-0.359% to -0.324%), meaning the output gap trough is robust to OLS-level parameter uncertainty.

---

## Band width summary (68% credible range = p84 - p16)

| Variable | Peak/trough Q | p50 | 68% band width | Relative width |
|---|---|---|---|---|
| yhat_au | Q7 (trough) | -0.3390% | 0.035 pp | ~10% |
| pi_au | Q4 (peak magnitude) | -0.056%/q | 0.073 pp/q | ~130% |
| u_gap | Q7 (peak) | +0.106 pp | 0.011 pp | ~10% |

The output gap and unemployment bands are narrow (~10% relative width). The **CPI (pi_au) band is wide** (~130% relative width at the peak). The following explains the asymmetry.

### Why yhat_au bands are narrow but pi_au bands are wide

1. **yhat_au (output gap):** Primarily driven through the ECM speed parameters (b0_c, b0_n, b0_ih, b0_pQ), all well-estimated (t>2). kappa_w affects yhat_au only indirectly via wage→CPI→real-rate→demand, which is damped by Taylor smoothing (lambda_i=0.9576). Width ≈10%.

2. **pi_au (CPI):** kappa_w (t=0.90 insig, rel_se=1.117) enters pi_au directly via the wage Phillips curve. The draw distribution of kappa_w is wide and right-skewed: mean~450, median~484, with ~18% of draws exactly 0 (wage channel off). The 68% pi_au band is driven by the full spread of kappa_w draws — from zero (wage off, pi barely moves) to ~1200 (wage fully amplified). **~18% of the pi_au band's left-tail mass comes from draws with kappa_w=0**, which is a soft reintroduction of the Round 1 defect. The direction of the finding (wide pi_au band) is correct and robust; the quantitative width (130%) should be read as an upper bound due to the zero-truncation.

3. **u_gap:** Employment ECM speed (b0_n, t=13.80) is tightly estimated; kappa_w affects u_gap only indirectly. Width ≈10%.

### What this means for the robustness claim

- **yhat_au and u_gap IRFs are robust** to OLS-level parameter uncertainty in the backward regime (~10% relative width).
- **pi_au IRF is NOT robust** to kappa_w uncertainty: the 68% band spans ~130% of the point estimate at the CPI peak. This is a real finding — the wage-Phillips slope is poorly identified (t=0.90). The quantitative band width is an upper bound (18% zero-truncation adds width), but the qualitative conclusion (CPI response is uncertain, yhat_au response is not) stands.
- **Policy conclusion:** Point pins for the output gap and unemployment IRFs are credible. Point pins for the CPI inflation IRF should be accompanied by uncertainty bands. Improving wage-Phillips identification is the priority for improving CPI response credibility.

---

## Key structural choices and caveats

1. **SE choice for b0_c**: Classical OLS SE 0.0686 used. The bootstrap block SE (0.0138) is a lower bound (chi-clamp binding). If the bootstrap SE were used, the consumption band contribution would narrow ~5x.

2. **kappa_w relative SE (1.117)**: derived from OLS raw slope SE/coef = 0.2003/0.1793, applied multiplicatively in model units. The production model kappa_w=351.7 is built from the ESAT-BVAR slope (0.3432), not the OLS raw slope (0.1793). These two slopes are from different estimation vintages/specs; the relative SE captures the proportional estimation uncertainty. [inferred]

3. **kappa_w draw shape**: The multiplicative draw with zero floor produces a right-skewed distribution (median ~484, mean ~450, ~18% zeroed). An alternative draw in log-space (`kw = 351.7*exp(0.90*randn())`, where 0.90 = sqrt(log(1+1.117^2))) would give geometric mean = 351.7 and no zero truncation, but would not eliminate the fundamental identification problem. The choice is documented. [inferred]

4. **alpha_i not OLS-estimated**: No single-equation Taylor rule estimation with SEs was found in the results files. The value 0.3001 was calibrated in the Phase 3 rebuild. The assigned SE of 0.10 is [assumed].

5. **Independent draws**: The orthogonality assumption across blocks is the main uncertainty about the uncertainty. The actual sensitivity should be read block by block.

6. **kappa_c_gn excluded**: Consumption growth-neutrality correction not reminted per draw. This is a fixed shortcut.

7. **N=50 draws, 0 bad**: 50 draws completed in 1.3 seconds (0 stability failures). The Jacobian recomputation per draw is fast because REGIME=0 is purely backward.

8. **omega_lh SE shortcut**: delta-method SE=0.072 is derived from SE(a2)~0.040 only; the proper formula for omega_lh=a2/(a2+a3) requires SE(a3) and cov(a2,a3). The 0.072 is plausible but under-specified. Low IRF leverage at this horizon. [inferred]

---

## Promotion recommendation

None. This is a diagnostic item only. No parameter values are changed. Key findings:

- The 100bp monetary IRF output gap pin (-0.339% @Q7) sits **inside the 16-84 credible band**, at approximately the 50th percentile (mechanically expected given symmetric draws of the dominant ECM-speed parameters).
- **yhat_au and u_gap bands are tight** (~10% relative width at the peak/trough), consistent with well-identified ECM speeds in the backward regime.
- **pi_au bands are wide** (~130% relative at Q4): the CPI inflation response has genuine uncertainty driven by kappa_w (wage-Phillips slope, t=0.90 insig, rel_se=1.117). The quantitative band width is an upper bound (18% zero-truncation effect); the qualitative finding is robust.

**Action recommendation**: Report bands alongside point IRFs in any external policy communication or validation document. The output gap and unemployment IRF pins are credible; the CPI inflation IRF pin should be accompanied by uncertainty bands. Consider fixing the wage-Phillips identification as a priority for improving the CPI response credibility.

---

## Run instructions

Script must be in the `dynare/` working directory (copy it there first):

    cp research/model_build/programmes/fix_workflow_2026-07-23/irf_uncertainty_bands.m dynare/
    /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "irf_uncertainty_bands"

This triggers a fresh Dynare compile (REGIME=0), then runs the 50-draw Monte Carlo. Total time ~15 seconds (12s compile + 1.3s draws). Results are written to `dynare/`, then copy back to `research/model_build/programmes/fix_workflow_2026-07-23/`.
