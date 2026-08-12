# Dynare §4.27 native machinery — deferred adoption roadmap

**Date:** 2026-07-03. **Source:** Dynare 7 manual §4.27 (Semi-structural models), reviewed against
AUSPAC after the deep-review fix set. Verdict there: no defect requires revision; the manual's math
matches AUSPAC's hand-rolled machinery everywhere checked (PV construction = `var_expectation_model`'s
α(I−βC)⁻¹ with a shifted information set; the two-step estimation is the manual-sanctioned procedure —
§4.27.4 states joint Bayesian estimation of PAC equations "is currently not feasible"). Item 1 of that
review (switch PAC estimation from iterative OLS to `pac.estimate.nls` — the manual calls NLS "much
preferable" and iterative OLS "mainly for comparison purposes") is being actioned now. The two items
below are **deliberately deferred**; this note is the reference for when they come up.

## Item 2 — `pac_target_info` composite targets replace the hand-rolled growth-neutrality patches

The manual's `pac_target_info(NAME)` block declares a PAC target as a weighted sum of components, each
tagged `kind ll` (stationary, enters in level) or `kind dd`/`dl` (nonstationary) with an optional
per-component `growth` term (which may be an EXPRESSION, e.g. `growth diff(x(-1))`). Dynare then
computes the h-vector with the correct convergence treatment per component, and
`pac_target_nonstationary(NAME)` selects the nonstationary part inside the error-correction term.

This is the native, declarative version of the problem class AUSPAC has now patched by hand FOUR times:
- `kappa_pac_ib` / `kappa_pac_ih` analytic growth-neutral gains (au_pac.mod ~:1900, ~:1842);
- the mining PAC cyclical-proxy target-lag loading (~:2087);
- the 2026-07-03 consumption fix: h_pac_c's `c_hat(-1)` loading netted by `(ln_QN_cyc(-1)-ln_QN_g(-1))`
  (deep-review M3 — removed the +22% permanent consumption overshoot).

Under a composite-target declaration, each PAC target would be `target c_hat;` with the persistent
potential-output anchor as a `kind dd` component (its own growth) and the cyclical legs as `kind ll`
components — no bespoke algebra, and the `kind` treatment guarantees the EC term closes under
permanent shifts.

**Why deferred:** property-identical to the current hand-rolled treatment (verified for consumption at
M3), so switching buys elegance, not dynamics, at the cost of a full h-vector regen + 3-regime
re-verification. Constraints to respect when adopting: (i) composite targets require the auxiliary
model be a `var_model`, NOT a `trend_component_model` (AUSPAC's esat_consumption is a var_model ✓);
(ii) all target components must be members of the auxiliary model — the c_hat wealth/income legs are
currently NOT companion states (the documented belief seam), so either the companion grows or the
non-member legs stay outside the declared target (partial adoption). Also soften the stale in-code
comment (~:1795) that native trend-component PAC is "architecturally blocked" — Dynare 7's composite
targets cover the case it describes.

## Item 3 — native MCE `pac_expectation` makes REGIME=1 exact for m>1 hosts

Omitting `auxiliary_model_name` in `pac_model` gives model-consistent expectations via the recursive
rewriting of the infinite sum (Brayton et al. 2000, eq. 10), with the d_i weights computed as the
correct nonlinear functions of ALL the host's a_i lag coefficients. AUSPAC's REGIME=1 uses a
hand-rolled m=1 recursion (`pac_expectation_pac_* = -(b0-1)*beta_pac*E_t[.(+1)] + b0*Δtarget`),
algebraically exact for a one-lag adjustment-cost problem but an approximation for the estimated hosts
carrying up to four lagged-Δ terms (b1_c…, b1_n…b4_n, …). The deep review (expectations stream,
finding 5) documents this as the "m=1 approximation" plus a one-quarter E_t vs E_{t−1} information
seam vs the frozen-h regimes.

**Why deferred:** full-MCE is a presentation/robustness regime, not production; the old "native-PAC
crash" no longer reproduces (memory: stale), so this is testable, but the hand-rolled form is kept for
architectural reasons (regime-gating symmetry with the frozen literals). If adopted: declare per-block
`pac_model(model_name=…, discount=beta_pac)` with no auxiliary model, swap the REGIME=1 branches to
`pac_expectation(...)`, re-verify BK (n_exp will change: the recursion currently contributes 6 jumper
roots at 1/((1−b0)β); native MCE introduces the exact d_i recursion), and re-run the MCE gate + IRFs.
Expect small quantitative changes to REGIME=1 IRFs (the m>1 lag corrections), none to REGIME=0/2.

## Also noted (no action)

- `solve_algo` 12/14 exploit the VARIABLE=EXPRESSION equation form for fast backward simulation —
  potentially useful to speed `report_nl_irfs.m`'s per-period Newton, cosmetic.
- `trend_component_model` is the native tool for the (terminal, shelved) trending-target dl
  re-architecture ([[project_belief_regen_ecbmc_dl]]) — if that ever reopens, start there.
- `var_expectation_model(time_shift=…)` would make the E_{t−1} information-set convention of the
  frozen PV literals explicit if the literals are ever replaced by live operators.
