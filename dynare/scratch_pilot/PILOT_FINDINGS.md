# §3.1 Housing-trending synthetic pilot — FINDINGS (2026-06-06)

Status: **SYNTHETIC PILOT PASSED.** The native Dynare 7.0 `trend_component_model` + `pac_model(growth=)`
machinery works and generates the growth-neutrality coefficient + h-vector for a TRENDING PAC target.
This de-risks the live housing-trending wiring (Step 2B–2D), which is scoped below.

## What the pilot proved (`pilot.mod`)

A minimal VECM: `kstar` is an I(1) random-walk-with-drift TREND (the desired-stock PAC target); `kbel`
is a belief error-correction variable cointegrated with it; the PAC host `k` error-corrects to `kstar`.

Generated (verbatim from `pilot/model/pac-expectations/`):
- **Growth-neutrality coefficient** (the `lrcp` term, finite ⇒ `kind='dd'` auto-inferred, NOT the `ll` NaN):
  `pac_k_pac_growth_neutrality_correction = 0.0183436532507739`
- **h-vector** (forward expectation of the trending target):
  `h_pac_k_var_kstar_lag_1 = 0.7816563467` (others 0).
- **Host expansion form**: `diff(k) = b0_k*(kstar(-1)-k(-1)) + b1_k*diff(k(-1))`
  `+ [h_pac_k_var_kstar_lag_1*kstar(-1) + h_pac_k_var_kbel_lag_1*kbel(-1) + ...lag_2...]`
  `+ pac_k_pac_growth_neutrality_correction*g_pop + eps_k;`

## The exact syntax requirements learned (the gotchas, in order they bit)

1. `pac_expectation(NAME)` — NOT `pac_expectation(model_name=NAME)`.
2. The PAC **host** (the eq carrying `pac_expectation`) must **NOT** be listed in the
   `trend_component_model` eqtags (else `SubModelNode::VarMaxLag not implemented`). The eqtags are the
   BELIEF/forecasting equations only (trend targets + belief EC); the host is separate (pac.print target).
3. `trend_component_model(model_name=…, eqtags=[…], targets=[…])`: `targets` = the I(1) trend equations
   (pure random walks `Z = Z(-1) + drift + η`); the non-target eqtags must be **error-correction** eqs with
   `diff()` on the LHS (a stationary AR in levels triggers "does not have the diff operator applied…").
4. EC equations: write each lagged level as a SEPARATE additive term
   (`diff(kbel) = -a_bel*kbel(-1) + a_bel*kstar(-1)`), NOT factored `a_bel*(kstar(-1)-kbel(-1))`
   (else "LHS variable should not appear with a multiplicative constant in error correction term").
5. The PAC **host** must carry ≥1 AR lag term (`+ b1_k*diff(k(-1))`) or `a2alpha` crashes
   ("Index exceeds the number of array elements") — it needs ≥2 PAC params.

## Toolchain confirmations (vs the workplan claims)

- `kind='dd'` is auto-inferred for `trend_component_model` (finite growth-neutrality coef confirms it;
  `ll` would give NaN). ✓
- Dynare writes `model/pac-expectations/<name>-{parameters,expression,growth-neutrality-correction}.inc`
  — the exact frozen literals + expansion to paste into the live monolith (offline-paste idiom). ✓

## LIVE-WIRING ASSESSMENT (Step 2B–2D) — the architectural barrier

The genuine remaining task is NOT the machinery (proven here) but mapping it onto AUSPAC's **deviation-form**
architecture. AUSPAC is an all-stationary-gaps model with an analytic zero SS (`max|SS|=0` is part of the BK
gate). The offline `trend_component_model` h-vector loads on **I(1) trend states** (`kstar(-1)`, the
desired-stock LEVEL) and the growth term is `growth_neutrality_correction * g` where `g` is the trend growth
RATE. To wire this live, the model must carry:
- an I(1) desired-dwelling-stock trend (population/permanent-income-LEVEL driven) — AUSPAC currently has only
  `dln_pop_bar` (a stationary growth GAP), not a population LEVEL trend; and
- the belief-EC / trend states the h-vector loads on, present as live variables.

Introducing I(1) trend infrastructure into the deviation-form model is what breaks the `SS=0` purity and adds
a unit root that the BK gate must accommodate — the "high-risk, 1–2 session" task the workplan flags. Two routes:

- **Route A (offline-paste, AUSPAC idiom, D-2 default):** build the trend_component_model OFFLINE for housing,
  regen `h_pac_ih_*` + `growth_neutrality_correction`, and paste the frozen literals + the
  `growth_neutrality_correction * dln_pop_bar` forward-anticipation term into the live host. The growth RATE
  driver (`dln_pop_bar`) is already a live stationary variable, so the **forward-anticipation drift** can be
  added without I(1) levels; the h-vector loadings on the trend LEVEL state are the part that needs a careful
  deviation-form mapping (the residual research item).
- **Route B (native trend in live model):** add the I(1) desired-stock trend as a live variable + balanced-growth
  SS. This is the §4.1 levels-SS work (DEFERRED by user) — couples the two deferred items.

**Recommendation:** Route A, incrementally — first add ONLY the growth-neutrality forward-anticipation term
(`growth_neutrality_correction * dln_pop_bar`) to the housing host (captures the economic capability —
builders forward-respond to population/desired-stock trend growth — within deviation form), BK-gate, then
iterate the full h-vector mapping. This is the de-risked continuation the pilot enables.

Files: `pilot.mod` (the working synthetic VECM); generated artifacts under `pilot/model/pac-expectations/`.
