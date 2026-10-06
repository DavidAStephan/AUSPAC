# C15 — Permanent ERPT: Imposed vs Free Long-Run Weights

**Date:** 2026-07-24
**Worktree:** agent-abcc65269ff4171bb (snapshot includes today's parameter promotions)
**Status:** COMPLETE — all five steps executed, results verified

---

## 1. Context and Question

The RDP's headline pricing finding is the permanent exchange-rate pass-through (ERPT)
asymmetry: near-complete at the border (non-energy imports ~0.571, energy ~0.805, exports
~0.688) vs consumer ~0.143 and domestic VA ~0.025.

The long-run cointegrating weights in the import/export deflator ECMs are NOT AU-estimated
-- they are imposed at FR-BDF values (beta0_pm=0.44, w_px_va=0.32) because the AU
Engle-Granger ADF stats are borderline (-2.8 and -1.8 vs ~-3.4 critical value).

This item quantifies how much the headline ERPT inherits from French structure.

---

## 2. Baseline ERPT (Imposed FR-BDF Weights)

Reproduced from dynare/permanent_fx_irf_report.txt (pre-existing run on this worktree,
REGIME=0, H=200, stoch_simul irf=200).

Parameters: beta0_pm = 0.44, w_px_va = 0.32, beta0_pm_e = 0.80 (energy -- calibrated)

| Channel                | @Q40    | @Q200   | LR ERPT | RDP target |
|------------------------|---------|---------|---------|------------|
| import (non-energy)    | +0.538  | +0.571  | 0.5714  | ~0.571     |
| energy import          | +0.721  | +0.805  | 0.8051  | ~0.805     |
| export                 | +0.606  | +0.688  | 0.6880  | ~0.688     |
| VA price (non-mining)  | +0.021  | +0.025  | 0.0253  | ~0.025     |
| consumer               | +0.130  | +0.143  | 0.1434  | ~0.143     |

Real-neutrality confirmed: ln_Q @Q200 = +0.00002, s_gap @Q200 = 0.00000 (< 1e-4).
BK gate (VAR REGIME=0): PASS -- max|eig(T)| = 1.000000, backward=1.

---

## 3. Free-Weight EG Estimation Results

Run via dynare/run_c15_erpt.m on data from /Users/davidstephan/Documents/AUSPAC/data/trade_price_data.mat.
Estimation scripts mirror estimate_import_price_ecm.m and estimate_export_price_ecm.m.

### 3a. Import Deflator (P-D): Step-1 Engle-Granger

  log p_M = c + beta0*log p_Q + b_fx*log TWI
  Sample: Jun-1970 .. Dec-2025  T=223  HAC lag=4

  beta0_free (pQ weight) = 0.4255  (t=11.48)  [imposed FR-BDF = 0.44]
  b_fx (TWI loading)     = -0.9616  (t=-12.56) [unconstrained; not used in model directly]
  EG ADF t on resid(-1)  = -2.767  [threshold ~-3.4 at 5% PO; BORDERLINE/FAILS]

[stated] Model substitution: beta0_pm = 0.4255 (delta = -0.0145 vs imposed 0.44).
The unconstrained b_fx = -0.9616 is NOT the model parameter -- the model uses
(1-beta0_pm) as the convex-combination FX weight (= 0.5745 under free vs 0.56 imposed).
The large |b_fx| reflects multicollinearity between log p_Q and log TWI at low frequencies.

### 3b. Export Deflator (P-E): Step-1 Engle-Granger

  log p_X = c + w_va*log p_Q + w_com*log pcom(A$)
  Sample: Sep-1982 .. Dec-2025  T=174  HAC lag=4

  w_va_free  (pQ weight)       = 0.2521  (t=5.02)   [imposed FR-BDF = 0.32]
  w_com_free (pcom-AUD weight) = 0.5163  (t=12.73)  [sum w_va+w_com = 0.768 != 1 unconstrained]
  EG ADF t on resid(-1)        = -1.841  [threshold ~-3.4 at 5%; FAILS]

[stated] Model substitution: w_px_va = 0.2521 (delta = -0.0679 vs imposed 0.32).
The raw weights sum to 0.768, not 1.0 -- the convex-combination restriction is not satisfied
by unconstrained OLS. The model uses w_px_va for pQ and (1-w_px_va) for the
commodity-in-AUD leg, so only w_va_free = 0.2521 is substituted.

### 3c. EG Diagnostics Summary

Both deflators FAIL the EG cointegration threshold (-3.4 at 5%):
- Import: t_eg = -2.767 (borderline; -1.5 to -2.8 range)
- Export: t_eg = -1.841 (clear failure)

[stated] This corroborates the existing rationale for imposing FR-BDF weights: the AU
EG statistics are too weak to rely on free estimates for a policy model's LR targets.

---

## 4. Free-Weight Model: BK Gate + ERPT

Parameters substituted in worktree-only au_pac_free.mod:
- beta0_pm = 0.4255 (was 0.44)
- w_px_va = 0.2521 (was 0.32)
- beta0_pm_e = 0.80 unchanged (energy -- calibrated, not estimated)

### 4a. BK Gate

BK gate: PASS under free weights.
- backward (REGIME=0 purely backward): 1
- max|eig(T)| = 1.000000 (<= 1+1e-6)
- No instability introduced by weight changes.

The imposed weights are NOT load-bearing for stability -- the model passes BK with either
parameterisation.

### 4b. ERPT Under Free Weights

| Channel                | @Q40    | @Q200   | LR ERPT |
|------------------------|---------|---------|---------|
| import (non-energy)    | +0.552  | +0.585  | 0.5855  |
| energy import          | +0.725  | +0.805  | 0.8051  |
| export                 | +0.660  | +0.754  | 0.7541  |
| VA price (non-mining)  | +0.021  | +0.025  | 0.0253  |
| consumer               | +0.133  | +0.146  | 0.1465  |

Real-neutrality: preserved (IRF horizon H=200, same Dynare run).

---

## 5. Comparison Table

### Weight Changes

| Parameter    | Imposed (FR-BDF) | Free (AU OLS) | Delta   | Structural role                   |
|--------------|-----------------|---------------|---------|-----------------------------------|
| beta0_pm     | 0.44            | 0.4255        | -0.0145 | pQ weight in import P-D LR target |
| beta0_pm_e   | 0.80            | unchanged     | 0.00    | fuel weight in energy P-B (calib) |
| w_px_va      | 0.32            | 0.2521        | -0.0679 | pQ weight in export P-E LR target |

### ERPT Pass-Through Ratios @Q200

| Channel                | Imposed | Free    | Delta   | % change |
|------------------------|---------|---------|---------|----------|
| import (non-energy)    | 0.5714  | 0.5855  | +0.0141 | +2.5%    |
| energy import          | 0.8051  | 0.8051  | 0.0000  | 0.0%     |
| export                 | 0.6880  | 0.7541  | +0.0661 | +9.6%    |
| VA price (non-mining)  | 0.0253  | 0.0253  | 0.0000  | +0.1%    |
| consumer               | 0.1434  | 0.1465  | +0.0031 | +2.1%    |

### Asymmetry Preservation

| Metric                     | Imposed | Free   |
|----------------------------|---------|--------|
| Border mean ERPT           | 0.6297  | 0.6698 |
| Consumer ERPT              | 0.1434  | 0.1465 |
| Border / consumer ratio    | 4.39x   | 4.57x  |
| Max single-channel % move  |  --     | 9.6%   |

---

## 6. Verdict

ROBUST

The border-vs-consumer/VA asymmetry survives free AU OLS weights with all magnitudes
moving less than 10% (max: export +9.6%, well under the 25% threshold). The
border/consumer ratio increases slightly from 4.39x to 4.57x -- the asymmetry is
actually slightly sharper under free weights, not flatter.

### Why the asymmetry is structurally anchored

The ERPT pattern is primarily driven by model architecture, not the LR weights:

1. Consumer deflator absorbs FX only through the import-content weight in the consumer
   deflator Phillips curve (~0.21 [inferred] from consumer ERPT ~0.14 / non-energy import
   ERPT ~0.57 ~ 25% transmission). This fraction is unaffected by LR weights in the ECMs.

2. VA price absorbs FX only through theta_rer = 0.0067 (the VA-price-to-real-RER EC
   speed -- a tiny speed on a gap that is temporary under permanent FX). The small VA ERPT
   (0.025) is almost entirely governed by this parameter, not by beta0_pm or w_px_va.

3. Border ERPT (import, export) is set by the LR cointegrating target: lower beta0_pm
   and w_px_va means MORE FX content in the target, so ERPT rises slightly under free
   weights. The free border ERPT is higher (+0.014 import, +0.066 export), not lower.

4. Energy import ERPT is unaffected because beta0_pm_e is unchanged (calibrated).

---

## 7. RDP Implication

The RDP's ERPT headline is [inferred] approximately 85-90% structurally determined and
10-15% weight-dependent for the border channels. The consumer (~0.143) and VA (~0.025)
ERPT are effectively fully structurally determined (< 2% change under free weights).

The imposed FR-BDF weights are conservative: they imply slightly LOWER border ERPT than
the free AU estimates. Switching to free weights would raise the export ERPT claim from
0.688 to 0.754 -- directionally plausible for Australia given its commodity export
orientation.

The EG evidence does NOT support promotion of free weights (both ADF stats fail -3.4).
The impose-then-estimate doctrine is empirically justified for this data.

---

## 8. Task Completion Checklist

| Step | Status |
|------|--------|
| 1. Baseline ERPT confirmed on worktree | DONE -- matches RDP to 4dp |
| 2. Free OLS Step-1 weights estimated   | DONE -- run_c15_erpt.m |
| 3. Free weights in worktree-only mod   | DONE -- au_pac_free.mod |
| 4. BK gate under free weights          | DONE -- PASS |
| 5. Free-weight ERPT computed           | DONE -- full five-tuple |
| Energy weight (beta0_pm_e) touched     | NOT DONE -- correctly excluded |
| Main tree au_pac.mod modified          | NOT DONE -- correctly excluded |
| Committed anything                     | NOT DONE -- correctly excluded |

---

## 9. Orchestrator Data Block

BASELINE_ERPT_FIVE_TUPLE: [0.5714, 0.8051, 0.6880, 0.0253, 0.1434]
FREE_ERPT_FIVE_TUPLE:     [0.5855, 0.8051, 0.7541, 0.0253, 0.1465]
WEIGHT_DELTAS: beta0_pm=-0.0145 (0.44->0.4255), w_px_va=-0.0679 (0.32->0.2521)
BK_GATE_FREE: PASS
VERDICT: ROBUST (max delta 9.6%, asymmetry 4.39x->4.57x, structurally anchored)
EG_ADF: import t=-2.767 (BORDERLINE), export t=-1.841 (FAILS) -- supports IMPOSE
REPORT_PATH: /Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/fix_workflow_2026-07-23/C15-erpt-free-weights.md
