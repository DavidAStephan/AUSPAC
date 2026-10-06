# Step 1 — native-PAC `std::optional` crash bisection: RESULT (2026-06-20)

Continuation of the `step1-plan-lnqn-pac-crash` ultracode workflow (planning phase) → execution of the
bottom-up bisection ladder in `.scratch_step1/`. **Verdict: the crash does NOT reproduce; it is STALE.**

## What was being investigated
`au_pac.mod:1776` carries the claim *"native pac_expectation crashes on I(1) c_hat"*, which is why the
forward (REGIME=1/2) consumption block uses a **hand-rolled m=1 MCE-PAC recursion** instead of a native
`pac_expectation(pac_c)`. Step 1's goal: reproduce + locate that Dynare 7.0 preprocessor `std::optional<int>`
SIGABRT, produce a minimal upstream reproducer, and run a 6.5-vs-7.0 A/B regression.

## Method
Standalone preprocessor binaries, exit code captured directly (the MATLAB `dynare` wrapper swallows SIGABRT):
- 7.0: `/Users/davidstephan/Applications/Dynare/7.0-arm64/preprocessor/dynare-preprocessor <file>.mod [-DREGIME=N]`
- 6.5: `/opt/homebrew/Cellar/dynare/6.5_3/lib/dynare/preprocessor/dynare-preprocessor`
- (note: file arg comes FIRST; `-D` defines AFTER the file.)

## Bisection-ladder results (`.scratch_step1/`)

| rung | construct tested | 7.0 | 6.5 |
|------|------------------|-----|-----|
| RUNG 0b `rung0b_2comp` | `pac_target_info` decomposition: target = dd trend + ll gap (the literal "monolith crash form") | **exit 0** | exit 0 |
| RUNG 1 `rung1_multiterm` | multi-term **contemporaneous** VA-weighted accumulator (the `dln_y_star` form, C-RANK-1 trigger) | **exit 1 (clean named error)** | exit 1 (identical) |
| RUNG 3 `rung3_logdeflator` | trend attached via `log_trend_var`/`var(log_deflator=...)` (C-RANK-3, plan's strongest suspect) | **exit 0** | exit 0 |
| RUNG 5 `rung5_auxscale` | aux-table scale: 13 extra `diff()` states + deep (≥2) lags (C-RANK-5 overflow hypothesis) | **exit 0** | exit 0 |
| crossref `rung_crossref` | entangled "cgap" form: dd component differenced INSIDE the ll component (monolith cgap analog) | **exit 0** | exit 0 |
| monolith baseline `mono_baseline` (= current working-tree `au_pac.mod`, BGP-collapsed) `-DREGIME=2` | full production model | **exit 0** | — |

**No `std::optional<int>` SIGABRT (exit 134) occurred anywhere, on either binary.**

## The one genuine failure (RUNG 1) is NOT the crash
RUNG 1 fails with a **clean, deterministic, named** preprocessor error, *identical* on 6.5 and 7.0:

> `ERROR: in Equation eq_pqtrend. A trend component model may not have leaded or contemporaneous endogenous variables on the RHS.`

This is the real wall for native PAC on `ln_QN`: the monolith's potential law is
`ln_QN = ln_QN(-1) + dln_y_star` where `dln_y_star` (au_pac.mod:2341) is a **contemporaneous** VA-weighted
sum of the five sector potentials. A `trend_component_model` target equation forbids contemporaneous
endogenous RHS terms, so `ln_QN` cannot be a native trend-component target **as specified** — and the
preprocessor says so cleanly, it does not crash.

## Conclusions
1. **The `std::optional` crash is stale / not reproducible** on the current 7.0 build (May-2026 binary) in any
   faithful isolated form, nor in the full current monolith baseline. The comment at `au_pac.mod:1776`
   misattributes the cause.
2. **Not a 7.0 regression** (deliverable 4 / A/B): 6.5 and 7.0 behave *identically* on every rung — same
   exits, same error text. There is no 6.1-fix regression to report upstream.
3. **The actual blockers to native PAC on `ln_QN` are architectural, not a bug** (deliverable 5, workaround =
   NO via this route):
   - (a) RUNG-1 constraint: `dln_y_star` is contemporaneous → illegal as a trend-component target.
   - (b) Blocker B (independent): the ~18 stationary belief states cannot be members of an all-I(1)
     `trend_component_model` companion, so the companion can't be built faithfully anyway.
4. **No minimal crashing reproducer exists to file upstream** (deliverable 1 = none) — because the crash
   does not occur. This is the negative finding that closes Step 1.
5. Consistent with the workflow plan's **NO-GO** on native PAC targeting the composite `ln_QN` level
   (ECB-MC has zero precedent; per-block OCOR/OITR/OLNN single-trend cointegrations are the faithful targets).
   The hand-rolled m=1 MCE-PAC remains production — correctly, but for **architectural** reasons (a,b above),
   **not** because of a live preprocessor crash.

## Tier 2 outcome — native-PAC GN-upgrade SHIPPED (consumption)

After the crash was debunked, pursued native PAC "all the way" (user-directed). Findings + change:

- **Feasibility proven** (`dynare/aux/aux_consumption_dd.mod`, new): a dd `trend_component_model` PAC on a
  trending consumption target compiles + mints a **finite** growth-neutrality correction
  `pac_c_pac_growth_neutrality_correction = 0.0607862979381021` + a forward h-vector. No crash. **Blocker B
  is not terminal** — the dd companion is just the cointegrated 2-state `{c_star, c_bel}` subset (the 18
  stationary gap states stay in the realized host law, the documented seam), exactly the `aux_pQ_nm_dd` idiom.
- **Key constraint** the mint exposes: the native dd forecast is **gap-blind** (`0.929·c_star(-1)`, zero gap
  loadings) vs production's 18-state ll forecast that carries monetary transmission. So a *full* native
  replacement would degrade the −0.30%/−0.44% monetary result. Chosen path (user): **GN-upgrade, keep the
  rich forecast** — the most ECB-MC-faithful option (ECB-MC also pulls the trend out via growth-neutrality
  and keeps gaps in the forecast).
- **Change shipped** (`au_pac.mod`, REGIME-independent): retired the consumption growth-neutrality proxy
  `b_PAC_c*dy_bar_gap(-1)` (estimated 0.8263 loading on an **exogenous degenerate-RW** observable) and
  replaced it with `kappa_c_gn*(dln_y_star(-1)-g_y)` — the **minted** coefficient `kappa_c_gn=0.0608` on the
  **structural** potential-output growth deviation. Units: percent host × percent trend-growth ⇒ dimensionless
  coefficient applies directly, **no /100** (verified empirically; matches old-term scale, no 100× error).
- **Verification**: all three regimes BK-PASS (VAR −0.2789%@Q9, full-MCE −0.4053%, hybrid −0.4368%); SS resid
  4e-16. Monetary IRF **identical** with/without the change (−0.4368% both — the term is orthogonal to demand
  shocks, by construction). The new term is **live** on supply/potential shocks (`dln_c` responds to eps_q_m
  −7e-4, eps_ustar −1e-4, eps_pop_bar +9e-5) where the old `dy_bar_gap` proxy was dead — i.e. consumption now
  forward-anticipates *endogenous* permanent-income/potential growth, the intended ECB-MC content. Effect is
  correctly second-order (GN corrections are small). `b_PAC_c` param kept but unused (`dy_bar_gap` left as an
  inert observable to avoid touching the estimation varobs set).

## Path 3 scoping — full native (gap-blind) forecast replacement (2026-06-21)

User asked to scope the rejected Path 3 (replace production's 18-state ll forecast with the native 2-state dd
forecast) and measure the monetary impact. Done by bracketing experiments on the committed model (REGIME=2,
gap loadings zeroed in `pac_expectation_pac_c`; reverted after).

**How it would work.** The native dd PAC forecasts `pac_expectation(pac_c) = 0.929*c_star(-1)` — the target
TREND only, zero gap loadings (`aux_consumption_dd` mint). The EC term `b0_c*(c_hat-ln_c_level)` stays, so
only the forward term changes. BUT for it to be coherent the PAC target must be the clean I(1) trend `c_star`,
whereas the monolith's target `c_hat` entangles the trend with the stationary gaps (`c_hat ≈ c_star + cgap`).
A faithful Path 3 therefore requires relocating/dropping the gap content `c_hat` carries — a re-architecture of
the consumption target, not a drop-in forecast swap.

**Monetary impact (bracketing, REGIME=2 hybrid; production = −0.4368%):**
- V1 — drop all gap loadings, keep the small target self-loading (0.0589): **−0.4192%** (~4% shallower). BK-PASS.
  The forward channel mutes; modest.
- V2 — drop gaps, load the native magnitude 0.929 on `c_hat`: **−0.6556%** + sign-flip tail (end +0.027%). BK-PASS
  but NON-MONOTONE. This is an ARTIFACT: `c_hat` carries the gaps, so 0.929*`c_hat` RE-INJECTS (and amplifies)
  gap content — the opposite of gap-blind.
- True native (`0.929*c_star`, the clean trend): `c_star` is monetary-INERT (a monetary shock moves the gap,
  not the permanent-income trend), so the native forward term barely responds to policy ⇒ consumption's forward
  monetary channel is REMOVED ⇒ response sits at/below V1 (muted, ~−0.42% or shallower), NOT the −0.66% artifact.

**Conclusion.** Path 3 (a) requires re-architecting the consumption target (c_hat→c_star), and (b) at best mutes
consumption's forward monetary transmission (modestly shallower) and at worst destabilizes the tail if
mis-specified. The well-behaved monotone −0.44% comes precisely from the 18-state forecast spreading weight
across the gaps. Net: confirms the original NO on full replacement; the shipped GN-upgrade already delivers the
ECB-MC permanent-income forward content without touching the forecast. A definitive native number would require
the full consumption-block re-architecture (deferred — payoff is alignment elegance, capped by blocker B).

## Follow-ups
- Correct the stale rationale comment at `au_pac.mod:1776` (done in same session): the hand-roll is used
  because native trend-component PAC on `ln_QN` is architecturally blocked (contemporaneous `dln_y_star` +
  stationary-belief-companion incompatibility), not because of a `std::optional` crash.
- `.scratch_step1/` is throwaway; keep out of git (it already is — untracked).
- The uncommitted working-tree edits (BGP trend-var collapse `LT_QM/LT_QNM/LT_G → LT_Y`; `di_gap`/`b_di_c`
  orphan removal) are unrelated to this investigation but were verified preprocessor-clean here.
