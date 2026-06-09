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

### Relationship to the current state
- The hand-rolled `m=1` MCE-PAC (Part A) is a **shippable interim** — it dampens, it is BK-safe, and production is untouched. Path B *replaces* it (per block) once the target is a clean I(1).
- Path B's prerequisite (targets as clean I(1)) is a deliverable you want anyway for the `dl` goal — so the effort compounds.

### Open dependencies / risks
- Levels-conversion feasibility for each target (`project_levels_conversion` found several genuine-`dl` conversions break BK — must be re-checked under the native MCE-PAC).
- The native operator's interaction with the composite/dual-EC blocks (VA-price has a second `theta_rer` error-correction term) — `pac_target_info` composite targets are supported but were not yet exercised here.
- BK budget as native leads accumulate across 5 blocks (the hand-rolled `m=1` already uses 10 jumpers; native `m≥2` adds more).
