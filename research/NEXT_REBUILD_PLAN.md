# AUSPAC next rebuild plan — Path B (native MCE-PAC) + the trending-target `dl` architecture

**Date:** 2026-06-09 · **Status:** deferred (recorded for the next major phase).
**Context:** [THREE_REGIME_EXPECTATIONS_RESULT.md](THREE_REGIME_EXPECTATIONS_RESULT.md) §8 (the MCE-PAC), memory `reference_ecb_rebase_wp2965`, `project_levels_conversion`.

## Where we are (Part A done)
The model-consistent PAC (ECB-(RE)BASE Eq 27) is now built for **all five behavioral blocks** (consumption, housing, VA-price, business-inv, employment) via a **hand-rolled `m=1` forward recursion** guarded behind `REGIME==2`. Result: BK-determinate, gate-passing, and **MCE now dampens every block** (e.g. `yhat_au −0.37% → −0.27%`; `dln_ib −0.78% → −0.54%`). Production (REGIME 0/1) is byte-identical. This is the *breadth* play, in the current `ll` (stationary-gap) architecture.

## Path B — the deferred depth/fidelity upgrade
Replace the hand-rolled approximation with **Dynare's native `pac_expectation` operator + a `pac_target_info` block** (the proper Eq 27). Three gains, all on the *quality* of the dampening:
1. **Exactness.** The hand-roll is `m=1` (drops the `b1_c…b4_n` realized lags). Native builds the full Eq 27 from the actual estimated `a_k` (Dynare's `pac.mce.parameters`).
2. **Bigger, ECB-faithful dampening.** The current dampening is modest (~16–31% per block) partly *because* of the `m=1` approximation and the stationary-gap treatment of the target. The standalone prototype dampened ~50% with a proper **I(1) (`kind dd`) target** — the genuine "consumption looks through temporary shocks via a *trending permanent-income* target" mechanism.
3. **Removes the hacks** — no hand-computed α, no eig-band widening (`check_bk.m` band is at 3.0 for REGIME=2 to admit the legitimate `m=1` jumper roots).

### Why it is deferred (the hard prerequisite)
Native `pac_target_info` requires each PAC **target to be a clean I(1) component** (`kind dd`) — a linear combination of a genuine I(1) trending-level state + stationary gaps, each declared. AUSPAC's targets (`c_hat`, `ih_hat`, `ib_hat`, `n_hat`, `piQ_hat`) are currently AR processes that mix the I(1) potential-output trend (via `a_*_y·ln_QN`) with stationary gaps — **not cleanly decomposable**. The native operator *crashes the preprocessor* on them (confirmed: `optional<int>` assertion on `c_hat`). Restructuring the targets into clean I(1) form **is** the levels-conversion (`kind='dl'`) work the project has flagged (`project_levels_conversion`, Phase 4+).

### Path B phases (the next rebuild)
- **B0 — pick the lead block** (consumption) and restructure `c_hat` into `target = trend_component (kind dd) + gap (kind ll)`, each a clean linear combination of declared states (the prototype `proto_mce_i1.mod` is the template).
- **B1 — native `pac_model` (no aux) + `pac_target_info(pac_c){ component …; kind dd; }` + `pac.initialize`/`pac.mce.parameters`.** Replace the hand-rolled recursion; re-check BK; measure the (expected larger) dampening.
- **B2 — replicate for the other 4 targets**, one at a time (re-check BK; leads accumulate).
- **B3 — this is the ECB-MC trending-target `dl` model** — the project's stated ultimate goal (a model the ECB-BASE authors would recognise). Path B is therefore not just "better consumption MCE"; it advances the whole architecture toward `dl`.

### ★ B0/B1 FEASIBILITY PROVEN + EXACT RECIPE (consumption, 2026-06-09)
Prototype confirmed (`/tmp/mcepac/proto_chat2.mod`): native `pac_expectation` + `pac_target_info` **compiles and solves** (5 jumpers, BK-determinate) for AUSPAC's `c_hat` structure — *once* `c_hat` is restructured into a clean linear combination of declared components. Two requirements found:
1. **Decompose the target, no self-reference.** Dynare rejects an AR target (`c_hat = rho*c_hat(-1)+…`) — every variable in the target equation must be a declared `component`. So split into an I(1) component + a stationary gap.
2. **Need ≥1 host lag (`m≥2`).** With only `b0_c` (`m=1`) `pac.mce.parameters` errors in `a2alpha`; AUSPAC's host already has `b1_c*diff(ln_c_level(-1))`, so this is satisfied.

**Exact restructuring of `c_hat` (algebra verified — reproduces the original AR law identically):** because `a_c_y = 0.419 = 1−rho_c_aux`, `c_hat` has **unit** long-run elasticity to `ln_QN`, so
```
c_hat = ln_QN + cgap;                                  // target = I(1) ln_QN (kind dd) + stationary cgap (kind ll)
cgap  = rho_c_aux*cgap(-1) - (ln_QN - ln_QN(-1))       // = - dln_QN (de-drifts the trend out)
        + i_gap(-1)*a_c_i + pi_au_gap(-1)*a_c_pi + u_gap(-1)*a_c_u
        + yh_ratio_hat(-1)*a_c_yh + tau_PAYG_gap(-1)*a_c_PAYG + eps_var_c;
```
Substituting `cgap` back gives `c_hat = rho_c_aux*c_hat(-1) + a_c_y*ln_QN(-1) + gaps` — **identical** to today's `c_hat`, so making this restructuring GLOBAL leaves REGIME 0/1 (frozen) **bit-identical**, and REGIME==2 then uses the native operator. Native wiring (REGIME==2): `pac_model(discount=beta_pac, model_name=pac_c)` + `pac_target_info(pac_c){ target c_hat; component ln_QN kind dd; component cgap kind ll; }` + `pac.initialize`/`pac.mce.parameters`, host uses `pac_expectation(pac_c)` (replacing the Part A hand-roll).

**Remaining monolith steps for consumption (next):** (a) apply the exact `c_hat = ln_QN + cgap` restructuring globally; (b) wire the native machinery for REGIME==2; (c) **growth-neutrality** — `ln_QN` carries drift `g_y`, so the `kind dd` component likely needs the `pac_model(..., growth=…)` correction (the proto used a driftless RW; this is the one untested piece); (d) BK + measure (expected larger dampening than the `m=1` hand-roll). The other 4 targets each need the same decomposition (check each one's `a_*_y` vs `1−rho_*_aux`; if not unit, the `ln_QN` coefficient is `a_*_y/(1−rho_*_aux)`).

### ⚠ MONOLITH WALL HIT 2026-06-09 (native conversion attempted in full, then reverted)
Wired the complete native path in `au_pac.mod` (REGIME==2): restructured `c_hat = ln_QN + c_hat_gap` (**Stage 1 confirmed EXACT in the monolith** — REGIME=2 reproduced `−0.2653%` identically, so the restructuring algebra holds at scale), added `pac_model` / `pac_target_info(component ln_QN kind dd, component c_hat_gap kind ll)` / `pac.initialize` / `pac.mce.parameters`, host → `pac_expectation(pac_c)`. **The Dynare 7.0 preprocessor CRASHES** with `std::optional<int> … Assertion '_M_is_engaged()' failed` (after "Substitution of Diff operator: added 15 aux variables"). Tried `pac_target_info` (vs the auto-detect crash) and the component `growth (ln_QN − ln_QN(-1))` correction — **both still crash**. The identical structure compiles + solves in the **clean-RW prototype** (`/tmp/mcepac/proto_chat2.mod`), so this is a **monolith-specific Dynare preprocessor bug**, almost certainly the native PAC target-resolution colliding with `ln_QN`'s many `diff`/lead contexts across the big model (`ln_QN` is a complex potential-output accumulator, not a clean RW). Reverted; the hand-rolled `m=1` Part A remains the working MCE-PAC on `main`.

**Next-step options:**
1. ~~**Dedicated clean I(1) trend state.**~~ **TRIED 2026-06-09 → STILL CRASHES (identical `optional<int>` assertion).** Introduced `c_trend = c_trend(-1) + (ln_QN − ln_QN(-1))` as the `kind dd` component (instead of `ln_QN`); the monolith preprocessor crashes exactly the same. **This is decisive: the trigger is NOT the target/component structure** — the prototype with this exact structure compiles, and swapping the component from `ln_QN` to a clean `c_trend` made no difference. The bug is some OTHER monolith-specific feature (scale, a specific equation, or an interaction with the other PAC blocks / `var_model` / the 15 diff-aux substitution).
2. **Minimal-repro bisection + report the preprocessor bug** to Dynare — now the only path to native. Bisect the monolith (strip features until the native `pac_c` compiles) to isolate the trigger; the `optional<int>` assertion is an internal Dynare bug, not a `.mod` error. Substantial, and the fix is upstream.
3. **★ RECOMMENDED — stay on the hand-rolled `m=1`** (working, shipped on `main`; all 5 blocks dampen). Path B native is **blocked by an upstream Dynare bug**, not by AUSPAC. The hand-rolled `m=1` is the pragmatic, complete MCE-PAC; revisit native only if the Dynare bug is fixed or a minimal-repro isolates a `.mod`-side workaround.

### Relationship to the current state
- The hand-rolled `m=1` MCE-PAC (Part A) is a **shippable interim** — it dampens, it is BK-safe, and production is untouched. Path B *replaces* it (per block) once the target is a clean I(1).
- Path B's prerequisite (targets as clean I(1)) is a deliverable you want anyway for the `dl` goal — so the effort compounds.

### Open dependencies / risks
- Levels-conversion feasibility for each target (`project_levels_conversion` found several genuine-`dl` conversions break BK — must be re-checked under the native MCE-PAC).
- The native operator's interaction with the composite/dual-EC blocks (VA-price has a second `theta_rer` error-correction term) — `pac_target_info` composite targets are supported but were not yet exercised here.
- BK budget as native leads accumulate across 5 blocks (the hand-rolled `m=1` already uses 10 jumpers; native `m≥2` adds more).
