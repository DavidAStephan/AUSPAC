# C22: Growth-Neutrality Residual Diagnostic — Adversarial Review

**Item ID:** C22-gn-residual-diagnostic  
**Reviewer:** Adversarial (econometrics + repo-doctrine)  
**Date:** 2026-07-23  
**Verdict:** FAIL

---

## Verdict Summary

The script `check_gn_residuals.m` has one substantial error that invalidates its employment GN number, one structural flaw in how it presents the identity "verification", and several minor h-vector omissions. Doctrine compliance is clean. The script must not be used as-is for the employment block.

---

## Issue 1 (BLOCKER): Employment h-vector is wrong — omega off by 0.73

The script hard-codes `omega_n_approx = 0.446` from paper Table 16.2, acknowledging it is "from paper Table 16.2 (known value for reference)" because "h-vectors sparse in mod." This is incorrect: the employment h-vector is fully defined in `au_pac.mod` and can be read directly.

**Actual h-vector for employment** (from `au_pac.mod` lines 1044–1092, including the Beveridge-curve population term added in commit `dabaedd`):

| Parameter | Value |
|-----------|-------|
| `h_pac_n_nm_constant` | 0.0000000064 |
| `h_pac_n_nm_var_dln_pcom_lag_1` | 0.0000009485 |
| **`h_pac_n_nm_var_dln_pop_bar_lag_1`** | **0.6944219147** |
| `h_pac_n_nm_var_i_gap_lag_1` | -0.0002987936 |
| `h_pac_n_nm_var_n_hat_lag_1` | 0.3224578974 |
| `h_pac_n_nm_var_u_gap_lag_1` | -0.0014946633 |
| `h_pac_n_nm_var_yhat_nm_lag_1` | 0.1604849877 |
| (+ 14 small terms) | ~0.0027 |
| **Total omega_n** | **1.1781** |

The script uses 0.446; the actual sum is 1.178. The `dln_pop_bar_lag_1` term (0.694) was added with the Beveridge-curve wiring and the `n_hat_lag_1` term (0.322) is the dominant belief-path component. The paper approximation (0.446) predates both.

**Impact on GN:**
- Script reports: GN_n = 1 − 0.5034 − 0.2313 − 0.446 = **−0.180**
- Correct value: GN_n = 1 − 0.5034 − 0.2313 − 1.178 = **−0.913**
- Error: 0.73 units — roughly 5× larger in magnitude

The `pac_expectation_pac_n_nm` equation in the model (line 2112) explicitly uses `h_pac_n_nm_var_dln_pop_bar_lag_1*dln_pop_bar(-1)` and `h_pac_n_nm_var_n_hat_lag_1*n_hat(-1)`. These are [stated] in the model file, not [inferred].

---

## Issue 2 (STRUCTURAL): The identity "verification" is tautological

The script defines GN as a remainder:
```matlab
gn_n_paper = 1 - b0_n - ar_n - omega_n_approx;
```
Then "verifies":
```matlab
fprintf('  Employment: %.16f\n', b0_n + ar_n + omega_n_approx + gn_n_paper);
```

This yields `1.0` identically for any choice of `omega_n_approx`, including the wrong one (0.446). The "machine precision ±1e-16" claim in the report is therefore not evidence of correctness — it is a tautology. A wrong omega produces a wrong GN, and the verification step cannot distinguish them.

A genuine verification would compare the script's GN back to either: (a) the GN stored in the model's parameter block if it exists, or (b) an independently computed kappa gain as the standard of comparison. The kappa path does provide this for c/ih/ib (good), but not for n or pQ.

---

## Issue 3 (MINOR): Three additional h-vector terms missing from all blocks

After the initial h-vector parameter block (lines 928–999), three additional terms were added for each PAC block at lines 1076–1094 (fiscal gap `g_gap_lag_1`, exchange rate `s_gap_lag_1`, `s_gap_lag_lag_1`). These are [stated] in the model. The script omits them for all five blocks.

Quantitative impact (all [stated] from au_pac.mod):

| Block | Missing sum | GN error |
|-------|-------------|----------|
| Consumption | g=+0.000956, s=−0.0000033, s_lag=+0.0000059 → +0.000959 | −0.000959 |
| Housing inv | g=+0.002766, s=−0.0000052, s_lag=+0.0000074 → +0.002768 | −0.002768 |
| Business inv | g=−0.000840, s=+0.0000024, s_lag=−0.0000041 → −0.000842 | +0.000842 |
| VA price | g=+0.001754, s=−0.000131, s_lag=+0.000160 → +0.001783 | −0.001783 |

These are small (all < 0.003) but collectively make the script's h-vector sums stale relative to the current model. The omission is undocumented.

---

## Issue 4 (MINOR): b4_ib ambiguity (no impact on GN)

The script sets `b4_ib = 0`. `au_pac.mod` declares `b4_ib = -0.03` (line 1252). However, inspecting the `diff(ln_ib_level_nm)` equation (line 2106), `b4_ib` does not appear — it is declared but unused in the ib_nm block. The script's AR sum of 1.13 is therefore numerically correct for the equation, but the comment `b4_ib = 0` is factually wrong and could mislead a reader.

---

## Issue 5 (MINOR): Table reference discrepancy

The brief asks to verify against "paper Table 47." The report cites "Table 16.2" throughout. The GN range values (−0.012 to +0.188) match the brief, so this is likely a table numbering inconsistency between draft and published versions, not a substantive error.

---

## Doctrine Compliance

| Check | Result |
|-------|--------|
| No commits | [stated] PASS — no git operations |
| No au_pac.mod edits | [stated] PASS — script is read-only |
| No coefficient promotion | PASS |
| Closed items untouched | PASS |
| Report in correct location | PASS — `/research/model_build/programmes/fix_workflow_2026-07-23/C22-gn-residual-diagnostic.md` |

---

## What Passes

- Kappa path for c/ih/ib: formulas, rho values, and numerical results are correct and match au_pac.mod inline comments.
- b0, b1, b2, b3 values for all blocks are correctly transcribed from au_pac.mod.
- Threshold documentation (0.15) is appropriate and motivated.
- Paper Table 16.2 correctly flagged as historical snapshot.
- REGIME-specific kappa vs. h-vector logic is correctly explained.

---

## Required Fix

**The employment h-vector must be fully read from au_pac.mod lines 1044–1092 rather than using the paper approximation.** Specifically, the script must include:
- `h_pac_n_nm_constant = 6.37e-8` (negligible)
- `h_pac_n_nm_var_dln_pop_bar_lag_1 = 0.6944219147` (dominant term)
- `h_pac_n_nm_var_n_hat_lag_1 = 0.3224578974` (currently omitted from script)
- All other terms from lines 1044–1062, 1078, 1085, 1091

Corrected GN_n (h-vector path) = **−0.913**, not −0.180. This changes the summary table, the max|GN| claim, and any downstream interpretation of employment block misspecification.

The g_gap and s_gap additions for the other four blocks should also be included, though their impact is small.

---
