# Adversarial Review — D25-capital-share-design

**Reviewer role:** econometrics + repo-doctrine adversary
**Date:** 2026-07-23
**Verdict:** PASS (one should-fix expository issue)

## What was checked and reproduced

All spot-checks were run against the MAIN tree `dynare/au_pac.mod` (the report lives in a
worktree but describes the main-tree model; the two are consistent for every line cited).

### Trace accuracy — VERIFIED
- `grep alpha_k dynare/au_pac.mod` → line 377 (decl), 937/938 (dead gamma_ulc/gamma_uck aggregate
  comments), 1143 (calibration, dead), and 2352/2669/2671/2721 which are **all inside `//` comments**.
  Live equations `dln_prod = dln_lambdaN` (line 2672) and `dln_y_star_nm`/`ln_QN_nm` (2367/2452, use
  `alpha_nm` not `alpha_k`) confirm the report's central claim: **alpha_k is in NO live equation.** [stated]
- `sigma_ces=0.5178` (line 1454) appears live only in `dln_n_star_bar` premultiplied by `lambda_hyst=0`
  (line 2727) → dormant. Confirmed. The report also correctly treats lambda_hyst=0 as a CLOSED item.
- No hidden `0.45` capital-share literal in equation bodies. The only non-alpha_k `0.45` is `nfa_reval`
  (line 1326), correctly not flagged.
- Estimator refs confirmed line-by-line: `estimate_ces_2026.m` alpha_hat=0.45 (L510), sector nonmining
  alpha_hat=0.35 (L172), `levels_ss.m` KY_jorg/alpha_net wedge (L79-90). [stated]

### Arithmetic — REPRODUCES EXACTLY
- gamma_ulc/uck aggregate: (1-.45)*.5178=0.2848, .45*.5178=0.2330 ✓
- gamma_ulc_nm/uck_nm: (1-.35)*.5366=0.3488, .35*.5366=0.1878 ✓
- alpha_nm 0.35→0.30 deltas: +0.0268 / -0.0268 ✓ (report says +/-0.027)
- K/Y closures with w_ib=0.13, delta_k=0.0134, g_y=0.75%/q, ruc=2.4739%/q:
  KY_acc=6.22q ✓, KY_jorg=18.19q ✓, alpha_net_biz=0.154 ✓, wedge=192% ✓

### Doctrine compliance — CLEAN
- No `au_pac.mod` edit attributable to D25. The working-tree `au_pac.mod` diff is from a **separate**
  item (A6-fiscal-literal-naming: alpha_tauG_y, alpha_bG_y, rho_wealth_smooth — fiscal literals, NOT
  capital share). D25 correctly made zero main-tree change as briefed.
- No commit/stage/push. No coefficient promotion. Closed items untouched (lambda_hyst=0, sigma treated
  as alpha-independent — consistent with the labour-FOC identification).

## The one concrete issue (should-fix, not verdict-changing)

**Section 4.1 g_prod narrative conflates two different g_lambdaN values.**

The report writes the pre-fix cascade as `g_prod_old = 0.22/0.55 = 0.40`, then `g_prod_new = 0.22/0.65
= 0.338` (delta -0.062/q), then asserts "post-fix g_prod = g_lambdaN = 0.40 directly." This uses
g_lambdaN=**0.22** in the old formula but 0.40 in the post-fix statement without flagging that the model
**rescaled g_lambdaN 0.22→0.40** at the same time (au_pac.mod line 1148: "was the Hicks-residual 0.22;
rescaled so g_prod stays 0.40"). The actual mechanism holding the drift constant is this rescale, which
the report never states.

Consequence: the "KEY NUMBERS" bullet — *"g_prod cascade: was 0.062%/q for alpha 0.45→0.35, now ZERO"* —
is a counterfactual computed on the **stale** 0.22 value. The conclusion (alpha_k reconciliation has zero
drift cascade today) is CORRECT because alpha_k is out of the equation entirely, but the -0.062 figure
describes a pre-fix world with a different g_lambdaN and could mislead a reader into thinking today's
g_prod would move if the share were reconciled. Fix: state that g_lambdaN was rescaled 0.22→0.40 so that
the -0.062/q figure is a pre-fix counterfactual, and that today's drift is invariant to alpha_k because
alpha_k no longer enters g_prod at all (not merely because the numerator changed).

## Verdict rationale

This was a design-only deliverable told to make no main-tree change. It did that. Its full trace is
complete and accurate, every load-bearing number reproduces exactly, and doctrine is clean. The single
issue is expository (a muddled but conclusion-preserving g_prod counterfactual). PASS.
