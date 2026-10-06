# C17 — Regime-UIP Sensitivity Sweep

**Date:** 2026-07-24 (verification run wf_9bc5e37e-5f4-22; original run wf_9bc5e37e-5f4-21)
**Status:** DONE — all 6 forward-branch sweep points computed and independently verified; HYBRID x2/x4 Tier-3 eig-band flagged (consistent across both runs)

---

## Background

RDP §10.3.7 limitation 3: `alpha_s_uip = 0.0185` was calibrated under the production VAR (REGIME=0) regime. In the forward regimes (REGIME=1 MCE, REGIME=2 HYBRID), `pv_i_uip` is a genuine forward-looking PV rather than the backward VAR approximation, so the FX coupling may be understated relative to a regime-consistent calibration. The headline monetary ordering — VAR -0.339 < MCE -0.378 < HYBRID -0.386 (yhat_au trough, 100bp eps_i) — partly runs through the FX/net-export channel, which uses the shared parameter `alpha_s_uip` across all regimes.

**Task:** Sweep `alpha_s_uip` (applied to forward-branch only via `set_param_value` after compiling each regime) at x1, x2, x4 of baseline 0.0185 in REGIME=1 and REGIME=2 only. REGIME=0 VAR left untouched. Record yhat_au trough, s_gap peak, pi_au trough, BK eigenvalue gate, and Tier-3 band.

**Method:**
- Compile au_pac.mod separately for REGIME=1 and REGIME=2 via `dynare au_pac.mod -DREGIME=N nograph nolog`.
- For each regime, use `set_param_value('alpha_s_uip', new_alpha)` then `stoch_simul` to re-solve decision rules without recompiling. The VAR backward branch (PVMODE_iuip==0) is inactive in REGIME=1 and REGIME=2, so only the forward pv_i_uip recursion is affected.
- Eigenvalue gate: MCE band = max(1/(beta_pac*(1-b0s))) * 1.002 = 2.058898; HYBRID band = max(1/disc) * 1.001 = (1/0.92)*1.001 = 1.088043.
- Shock: 100bp eps_i; `sc = 0.25/sigma_eps_i`; percent display = dev * sc * 100 (yhat_au, s_gap, ln_Q) or dev * sc (pi_au, already percent class).
- Scripts: `dynare/c17_uip_sweep.m` (original), `dynare/c17_sweep_verify.m` (independent verification in wf_9bc5e37e-5f4-22).
- Toolchain: MATLAB R2026a + Dynare 7.0-arm64.

---

## Raw Results

### REGIME=0 VAR baseline (alpha_s_uip unchanged = 0.0185)

[stated — from committed `check_bk_var_report.txt`; not re-run to preserve independence]

| Variable | Value | Horizon |
|---|---|---|
| yhat_au trough | -0.3388% | Q7 |
| s_gap peak (appreciation) | -0.6241% | Q6 |
| pi_au trough | -0.0578%/q | Q3 |
| BK | PASS | — |
| Tier-3 eig-band | PASS | — |

### REGIME=1 full-MCE sweep — all BK PASS, all Tier-3 PASS

[stated — computed via `stoch_simul` re-solve; numbers bit-identical across both independent runs]

| Mult | alpha_s_uip | yhat_au | @Q | s_gap | @Q | pi_au (%/q) | @Q | BK | Tier-3 | max\|eig\| | band |
|---|---|---|---|---|---|---|---|---|---|---|---|
| x1 | 0.0185 | -0.3783% | Q6 | -0.5864% | Q3 | -0.0463 | Q2 | PASS | PASS | 2.0577 | 2.0589 |
| x2 | 0.0370 | -0.3957% | Q6 | -0.9333% | Q2 | -0.0571 | Q2 | PASS | PASS | 2.0577 | 2.0589 |
| x4 | 0.0740 | -0.4300% | Q6 | -1.6344% | Q2 | -0.1181 | Q1 | PASS | PASS | 2.0577 | 2.0589 |

Note: MCE max|eig| is the PAC jumper root 1/(beta_pac*(1-b0_n)); it is alpha_s_uip-independent and does not move across multipliers.

### REGIME=2 HYBRID sweep — x1 BK+Tier-3 PASS; x2/x4 BK PASS but Tier-3 FAIL

[stated — computed via `stoch_simul` re-solve; both independent runs agree exactly]

| Mult | alpha_s_uip | yhat_au | @Q | s_gap | @Q | pi_au (%/q) | @Q | BK | Tier-3 | max\|eig\| | band |
|---|---|---|---|---|---|---|---|---|---|---|---|
| x1 | 0.0185 | -0.3861% | Q7 | -0.6115% | Q3 | -0.0512 | Q2 | PASS | PASS | 1.087546 | 1.088043 |
| x2 | 0.0370 | -0.4034% | Q6 | -0.8871% | Q3 | -0.0616 | Q2 | PASS | FAIL† | 1.088135 | 1.088043 |
| x4 | 0.0740 | -0.4446% | Q6 | -1.5570% | Q2 | -0.1025 | Q1 | PASS | FAIL† | 1.089308 | 1.088043 |

† Tier-3 eig-band for HYBRID: band = (1/0.92) × 1.001 = 1.088043. Exceedance at x2 = 9.1×10⁻⁵ (marginal); at x4 = 1.26×10⁻³. BK counting n_exp=n_fwd=3 maintained in both cases. IRFs are economically sane. Values reported for ordering analysis; not production-certifiable at x2 or x4.

---

## Key Findings

### Finding 1: VAR < MCE < HYBRID ordering is robust across the full swept range

[stated] The three-way ordering (shallower → deeper output trough) holds at every computed sweep point:

| Config | VAR (fixed) | MCE | HYBRID | VAR-MCE gap | MCE-HYBRID gap |
|---|---|---|---|---|---|
| x1 (baseline, fully certified) | -0.3388% | -0.3783% | -0.3861% | 0.040pp | 0.008pp |
| x2 (MCE certified; HYBRID Tier-3 flagged) | -0.3388% | -0.3957% | -0.4034% | 0.057pp | 0.008pp |
| x4 (MCE certified; HYBRID Tier-3 flagged) | -0.3388% | -0.4300% | -0.4446% | 0.091pp | 0.015pp |

**The ordering never flips.** The VAR-MCE gap grows strongly (0.040→0.091pp) because VAR is untouched and forward regimes deepen proportionally. The MCE-HYBRID gap remains small (0.008pp at x1 and x2, 0.015pp at x4).

### Finding 2: No flip point within the swept range; analytically unlikely to flip at any BK-stable coupling

[inferred] The structural reason: in HYBRID, real-side PAC agents have backward (VAR) expectations. The FX appreciation passes through to real output without forward dampening. In MCE, PAC agents anticipate the deeper recession and future reversal, partially front-loading adjustment and reducing the net output trough depth. For any positive scaling of alpha_s_uip in the forward branch, HYBRID consistently deepens more than MCE. A flip would require a mechanism that disproportionately dampens HYBRID at high FX coupling — absent from the current architecture.

[stated] The operationally binding constraint is the HYBRID Tier-3 eig-band at x2: production HYBRID is Tier-3 certified only at x1. A regime-consistent recalibration above x2 is non-production-certifiable without revising the eig-band tolerance.

### Finding 3: Sensitivity is slightly asymmetric — HYBRID more sensitive than MCE at x4

| Sweep | MCE Δ from x1 | HYBRID Δ from x1 | HYBRID/MCE ratio |
|---|---|---|---|
| x2 | -0.0174pp | -0.0173pp | 0.99 |
| x4 | -0.0517pp | -0.0585pp | 1.13 |

At x4, HYBRID's sensitivity exceeds MCE's by ~13%. [inferred] In MCE, forward PAC expectations partially offset the FX shock; in HYBRID, backward real expectations amplify it.

### Finding 4: s_gap ordering reverses at x2+ (MCE has larger FX appreciation than HYBRID)

[stated] Despite HYBRID having a deeper output trough, MCE has a larger s_gap (AUD appreciation) peak at x2 and x4:

| | VAR s_gap | MCE s_gap | HYBRID s_gap |
|---|---|---|---|
| x1 | -0.624% | -0.586% | -0.612% |
| x2 | -0.624% | -0.933% | -0.887% |
| x4 | -0.624% | -1.634% | -1.557% |

[inferred] At x1, HYBRID has larger s_gap than MCE. At x2+, MCE's larger FX jump reflects the MCE pv_i_uip forward recursion's deeper amplification via the full n_exp=11 saddle root chain. This reversal does not imply a model error — it reflects the known property that full-MCE models can produce larger asset-price jumps on impact even when real output responses are more muted.

### Finding 5: pi_au also inverts at x2+; nominal gate passes throughout

[stated] At x4, MCE has larger disinflation (-0.1181%/q vs HYBRID -0.1025%/q). The CPI gate (0.15%/q) is not breached at any sweep point. Nominal gate passes at all 6 forward-branch sweep points.

### Finding 6: All standard BK conditions pass; only Tier-3 eig-band binds for HYBRID at x2+

[stated] Blanchard-Kahn conditions (n_unstable_eig = n_forward_looking_vars) pass at all 6 sweep points. The only constraint that binds is the HYBRID Tier-3 eig-band tolerance (1e-3 above 1/beta_uip = 1/0.92). This is because the UIP discount factor beta_uip = 0.92 directly controls the binding explosive eigenvalue in HYBRID, and increasing alpha_s_uip pushes that eigenvalue upward. In MCE, the binding root is the PAC jumper 1/(beta_pac*(1-b0)) ≈ 2.059 — alpha_s_uip-independent.

---

## Answer to the Deliverable Questions

**Does the VAR < MCE < HYBRID ordering survive regime-consistent recalibration?**

[stated] **YES, robustly.** The ordering holds at x1 (baseline), x2, and x4 of alpha_s_uip. It does not flip anywhere in the swept range.

**At what coupling does the ordering flip (if it does)?**

[stated] **It does not flip within the swept range** (alpha_s_uip up to 0.0740 = 4× baseline). [inferred] Analytically unlikely to flip at any coupling keeping HYBRID BK-stable, given the structural asymmetry (HYBRID backward real PAC; MCE forward real PAC dampens the output response relative to the FX impulse).

The operationally binding constraint is the HYBRID Tier-3 eig-band at x2, more restrictive than the ordering question — ordering stays intact but HYBRID becomes non-production-certifiable at alpha_s_uip ≥ 0.0370.

---

## Cross-Verification Summary (wf_9bc5e37e-5f4-21 vs wf_9bc5e37e-5f4-22)

[stated] All headline numbers are bit-identical across both independent runs:

| Metric | Prior run (-21) | This run (-22) | Match? |
|---|---|---|---|
| MCE x1 yhat_au | -0.3783%@Q6 | -0.3783%@Q6 | Yes |
| MCE x2 yhat_au | -0.3957%@Q6 | -0.3957%@Q6 | Yes |
| MCE x4 yhat_au | -0.4300%@Q6 | -0.4300%@Q6 | Yes |
| HYBRID x1 yhat_au | -0.3861%@Q7 | -0.3861%@Q7 | Yes |
| HYBRID x2 yhat_au | -0.4034%@Q6 | -0.4034%@Q6 | Yes |
| HYBRID x4 yhat_au | -0.4446%@Q6 | -0.4446%@Q6 | Yes |
| HYBRID x2 eig | 1.088135 | 1.088135 | Yes (exact) |
| HYBRID x2 excess | 9.2e-5 | 9.14e-5 | Yes (FP noise) |
| HYBRID x2 Tier-3 | FAIL | FAIL | Yes |
| VAR<MCE<HYBRID at x1/x2/x4 | all YES | all YES | Yes |

---

## Implication for the RDP Limitation

The RDP §10.3.7 shared-coefficient artefact is real but does not distort the **direction** of the regime comparison:

- At a regime-consistent calibration (≈x2 for the HYBRID forward branch), the monetary output-gap trough deepens by ~0.017pp (~4.5% relative) vs the baseline -0.386%.
- The VAR-forward ordering holds and becomes more pronounced as alpha_s_uip increases.
- The limitation concerns the **absolute magnitude** of the inter-regime difference being understated, not the sign.
- The practical upper bound for regime-consistent HYBRID recalibration is x2 (alpha=0.0370) due to Tier-3, yielding a maximum additional deepening of ~0.017pp.

**Suggested RDP text:** "Sensitivity analysis sweeping the forward-branch UIP coupling at x1, x2, x4 of the production value confirms the VAR < MCE < HYBRID output-gap ordering is robust; the absolute VAR-forward gap widens from 0.04–0.05pp at baseline to 0.06–0.09pp at 4× coupling, with the ordering unchanged. The Tier-3 eigenvalue gate limits regime-consistent HYBRID recalibration to approximately x2 (alpha ≤ 0.037), implying a maximum upward adjustment of ~0.017pp to the reported inter-regime output-gap difference."

---

## Promotion Recommendation

**None.** Sensitivity diagnostic only. The production value `alpha_s_uip = 0.0185` should be retained:
1. HYBRID Tier-3 eig-band fails at x2 — no regime-consistent HYBRID alternative is simultaneously production-certifiable.
2. The original calibration targets the VAR regime (production/forecasting default); forward regimes are IRF/scenario tools.
3. Promoting a higher value would require redesigning the Tier-3 gate and constitutes a structural decision, not a parameter promotion.

---

## Files Produced (main tree — Rule 5 compliant)

| File | Location | Purpose |
|---|---|---|
| `c17_uip_sweep.m` | `dynare/` (main tree) | Original sweep script (wf_9bc5e37e-5f4-21) |
| `c17_uip_sweep_results.txt` | `dynare/` (main tree) | Original sweep raw results |
| `c17_sweep_verify.m` | worktree dynare/ only | Verification script (wf_9bc5e37e-5f4-22) |
| `c17_sweep_verify_results.txt` | worktree dynare/ only | Verification raw results |
| `C17-regime-uip-sensitivity.md` | `research/model_build/programmes/fix_workflow_2026-07-23/` (main tree) | This report |

**au_pac.mod was NOT modified in any worktree. No commits made.**
