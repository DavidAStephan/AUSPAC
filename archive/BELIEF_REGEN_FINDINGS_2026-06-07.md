# Belief-regen / ECB-MC `dl` feasibility — FINDINGS (2026-06-07, ultracode session)

**Bottom line: a genuine ECB-MC-style `dl` (trending-target) conversion of AUSPAC is NOT achievable under the
current model architecture + the "nothing-calibrated" rule. Every genuine trending-target conversion tested breaks
Blanchard-Kahn. The honest terminal state is the hybrid stationary-gap (`ll`) model AUSPAC already is.**

This session pursued the user's stated ultimate goal — "an ECB-MC style model (trending targets, kind `dl`)" — via
the belief-regen master phase, after Phase 5 (Trade). It was run as ultracode design→adversarial-verify workflows +
empirical Dynare mints/gates. All model edits were reverted; `au_pac.mod` is bit-identical to its pre-session state
(BK gate PASS: edim=5, max|eig|=1.08708, max|SS|=0). Nothing shipped because nothing was BK-feasible.

---

## The three independent BK showstoppers (the recurring pattern)

A genuine `dl`/`dd` conversion requires a host to error-correct STRONGLY to a TRENDING I(1) target. In AUSPAC this
breaks Blanchard-Kahn every time, by three distinct mechanisms:

1. **Trade — exports (Phase 5).** Making `ln_x_level` a stochastic I(1) (retarget to a trending `ln_wdr` world-demand
   level) makes `tb_gap` (au_pac.mod:2374, raw `w_x*ln_x_level`) I(1) and `nfa_gdp` (:2376, a free accumulator) I(2)
   → **n_exp=6** (empirically verified; `check_d1` in `dynare/scratch_bk_test/`). The author's own comment (:2360-2372)
   documents this exact failure for nominal prices. A partial `tb_gap` fix fails because `ln_m_level` is ALSO already
   I(1) (imports already cointegrate with the free I(1) `ln_d_iad_ne`). Only a bit-identical deterministic-drift
   scaffold (Design-3, `g_x=g_y`) is BK-safe — NOT IRF-moving. See [Phase-5 memory / LEVELS_CONVERSION_RESUME.md].

2. **Belief-regen scoping (5 PAC hosts).** Of the 5 `pac_expectation` hosts, only VA-price was even a candidate:
   - **consumption** — no AU-identified permanent-income I(1) cointegration; the unit elasticity genuine dd needs
     provably breaks BK (edim 5→7; `a_c_yh` was already calibrated 0.419→0.10 to keep BK). SHOWSTOPPER-DEFER.
   - **housing** — minted GN WRONG-SIGNED at the live speed (−0.0054); right sign only at a fabricated speed. `ll`.
   - **business-inv** — PAC REJECTED on AU data (R²=0.18, no valid χ root); no AU-estimated trend to EC to. `ll`.
   - **employment** — `u_gap=−ln_n_level` feeds the forward MCE wage-Phillips jumper `pv_u_gap` (β_w=0.98); a stochastic
     I(1) `u_gap` makes the jumper diverge → guaranteed BK fail without a STRUCTURAL ADD (a new I(1) labour-force level
     `ln_lfn`). `ll` / defer to a joint Phase-8.

3. **VA-price — the one candidate — also BK-infeasible (executed + verified this session).**
   - **Structural finding (Dynare):** `trend_component_model` requires EVERY companion state to be I(1). AUSPAC's
     beliefs are rich VARs of ~18 STATIONARY gap states, so the rich companion CANNOT be regenerated as a `dd` object —
     only the cointegrated `{trend + belief}` subset can. The rich cyclical forward channels are intrinsically `ll`.
     The dd mint (`dynare/aux/aux_pQ_nm_dd.mod`) reproduces the reference GN bit-identically
     (`+0.0115367188447272`) and the trend-target loading `h_pq_star = 0.6845632811552730`.
   - **BK finding:** wiring the genuine dd forward-anticipation (a strong EC to the VA price's only AU-estimated I(1)
     target, `pcm_aud_level = pcm_f_level + e_level`) breaks BK. Clean confirmation: bumping the existing estimated
     cointegration `theta_rer` from its live 0.0067 to 0.30 alone gives **n_exp=6, max|eig|=1.08785** (gate FAIL). The
     genuine dd forward weight (0.6846) is ~100× the speed the model tolerates. (The naive "graft on top" wiring also
     fails, via a rank-deficient Jacobian from the double-attractor stationary `piQ_hat` + trending `pcm_aud`.)

---

## Root cause

AUSPAC's forward-looking MCE jumpers (`pv_yh`, `pv_i_uip`, `pv_u_gap`) + unit-root Fix-C accumulators (`yhat_nm`,
`nfa_gdp`, the price/quantity levels) form a tightly-balanced saddle (edim=5, max|eig|=1.08708 — a bounded resonance
sitting right at the stability edge, the documented dl-migration finding). Introducing a STRONG trending-target
cointegration — the essence of `dl` — pushes a root above the threshold → BK fails. The model is fundamentally a
stationary-gap (`ll`) system; it absorbs only WEAK trend couplings (e.g. `theta_rer=0.0067`).

The "nothing calibrated; all FR-BDF equations estimated" rule independently blocks the alternative (fabricating /
calibrating a trending target or a just-passes-BK cointegration speed).

---

## Paths to a genuine ECB-MC `dl` model (all are MAJOR; none incremental)

- **(A) Relax nothing-calibrated** — calibrate trend-cointegration speeds to just-pass BK. Not a genuine dl (a tuned
  half-measure), and against the standing project rule.
- **(B) Re-architect the forward-looking blocks** — replace the MCE jumpers with VAR-expectation terms and/or rework
  the `nfa_gdp` external-position block so the saddle can absorb strong trending targets. This is the real route to a
  genuine `dl` model, but it is a model REBUILD, not an incremental conversion. (Cf. the dl-migration memory: the pure-VAR
  variant has a bounded 1.087 resonance, not an explosion — re-architecting around it is the open structural question.)
- **(C) Accept the hybrid** — keep `ll`. This is the blessed terminal state per LEVELS_CONVERSION_RESUME.md and the
  honest recommendation given the constraints.

**Recommendation:** treat the hybrid `ll` model as the terminal state of the incremental conversion. A genuine ECB-MC
`dl` model requires path (B) — a scoped, separate re-architecture project (the MCE-jumper / nfa_gdp rework), which
should be a deliberate user decision, not an incremental phase.

---

## Artefacts / evidence (this session)

- `dynare/aux/aux_pQ_nm_dd.mod` — the VA-price dd mint (trend_component_model; GN +0.0115367, h_pq_star 0.6846). KEEP.
- `dynare/scratch_bk_test/` — the Phase-5 trending-export BK variants (`au_pac_d1`=n_exp6, `_nonfa`=n_exp5 proves
  nfa_gdp is the culprit, `_tbfix` still n_exp6) + check_*.m. Evidence for the trade nfa_gdp showstopper.
- Workflows: `wf_191cd4c4-55b` (Phase 5 trade), `wf_2bac7a33-9c4` (belief-regen scoping). 23 agents total.
- `au_pac.mod` UNCHANGED (verified bit-identical, gate PASS). No model edit shipped.
