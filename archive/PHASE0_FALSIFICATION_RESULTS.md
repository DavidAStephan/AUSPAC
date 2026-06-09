# Phase-0 Falsification Pilot — RESULTS (2026-06-06)

Executed on branch `dl-phase0-falsification-pilot` against the live `dynare/au_pac.mod`
(Dynare 7.0-arm64 / MATLAB R2026a). This is the Phase-0 gate from
[`NEXT_PROJECT_dl_migration_workplan.md`](NEXT_PROJECT_dl_migration_workplan.md) §4: settle the
*motivation* (does insulating the belief VAR cure the pure-VAR blow-up?) **before** spending on the
`dl` migration. All numbers below are 100 bp monetary shock (`eps_i`), peak over a 200q horizon,
recomputed this session — not quoted from the prior investigation.

## The three runs

| REGIME=0 configuration | `yhat_au` peak | `s_gap` peak | `max\|eig(T)\|` | monetary channel |
|---|---|---|---|---|
| **Un-insulated baseline** (live state in `pv_*`) | **−12.31%** @Q9 | **−95.0%** @Q9 | 1.00000 | over-amplified (~194× hybrid) |
| **Faithful insulation** (shadow belief VAR; decouple state, keep channel) | **−12.43%** @Q9 | **−95.9%** @Q9 | 1.00000 | **unchanged — NO cure** |
| **Amputation** (zero `i_gap`/`pi_au_gap` loadings in all 5 `pv_*`) | **−1.25%** @Q8 | +0.08% @Q26 | 1.00000 | killed (matches the panel's −1.27%) |
| *(reference)* REGIME=1 hybrid baseline | −0.064% | (sane) | 1.08730, `edim=5` | model-consistent, stable |

REGIME=1 BK re-confirmed **after** the edits (`edim=5`, `max|eig|=1.08730`, SS=0): the shadow-VAR
block is guarded `@#if REGIME == 0` and is correctly **inert** in the live hybrid.

## What was built (the faithful insulation, kept on-branch as the experiment record)

A **shadow belief VAR** in `au_pac.mod` (guarded `@#if REGIME == 0`): 8 shadow states
`b_yhat_nm, b_q_m_gap, b_yhat_nmk_gap, b_yhat_dw_gap, b_i_gap, b_pi_au_gap, b_u_gap, b_yhat_us`
that replicate `aux_consumption.mod`'s `esat_consumption` belief VAR **exactly** (the same companion
Φ that generated the pasted `pv_*` h-vectors; the belief/aux values `lambda_pi=0.2588, kappa_pi=−0.0336,
alpha_pc=0.0006, gamma_oil=0.03` are used in `b_pi_au_gap` so the shadow stays on the h-generating Φ
and decoupled from live `piQ/pi_m`). The 5 `pv_*_var` objects were re-routed to read these `b_*(-1)`
instead of the live endogenous gaps (`piQ/pi_m/dln_pcom/ibar` reads, with negligible loadings, kept
live). This is the genuine FR-BDF E-SAT / ECB-MC design: form the expectation from a self-contained,
stable, policy/GE-decoupled companion.

## The finding (decision-changing)

**Faithful belief-VAR insulation does NOT cure the pure-VAR instability.** `yhat_au` stays −12.4%,
`s_gap` −95.9% — essentially identical to the un-insulated baseline (the small differences, e.g.
`pi_w` −4.30→−3.18, confirm the routing is *active*; the transient is simply unaffected by it).

This **refutes the Phase-2 panel's central proposed cure** (the FR-BDF/policy-feedback lens, "insulate
the belief VAR," high confidence). The panel's headline "insulated belief VAR → −1.27%" was produced by
**zeroing the `i_gap` Jacobian loadings (amputation)**, not by insulation — and the reconciliation run
above confirms amputation gives −1.25% while *faithful* insulation gives −12.4%. The two are different
operations with opposite verdicts; the panel conflated them.

### Corrected diagnosis

The blow-up is **not** a live-state feedback resonance. It is the **magnitude of the VAR-based
present-value coefficients** on the policy-rate gap:
- `pv_r_lh_gap ≈ 0.526·i_gap`, `pv_i_uip ≈ 8.025·i_gap` — these arise from the near-unit-root **belief**
  policy rate (`lambda_i=0.9576`) cumulated through the closed-form PV operator `(1−β)·(I−βΦ)⁻¹`
  (e.g. `1/(1−0.92·0.9576) ≈ 8.4` for UIP).
- Combined with the large structural semi-elasticities (`alpha_c_r=−0.95` on consumption, `alpha_s` on
  the exchange rate), a persistent rate gap drives consumption/FX ~194× harder than the hybrid.
- Insulating the *state* can't help because the belief rate ≈ the live rate: the GE feedback into the
  Taylor rule is tiny (`(1−lambda_i)·beta_i ≈ 0.0035/qtr`), so `b_i_gap ≈ i_gap`.
- The **hybrid/MCE regime tames it** because the model-consistent saddle path endogenously mean-reverts
  the rate fast, shrinking the *effective* forward PV — something a VAR belief with a near-unit-root rate
  cannot reproduce.

## Consequences for the workplan

1. **KILL the Phase-1 "insulated belief VAR" architecture track** as the instability cure. It does not
   work; the falsification pilot did its job — it killed a wrong cure cheaply, before production.
2. **The `dl` migration loses its instability-cure motivation entirely.** Neither `ll→dl` (Phase-2 panel,
   3 lenses) nor belief-VAR insulation (this pilot) fixes the pure-VAR blow-up. The remaining `dl`
   motivations stand on their own merits: factor-demand fidelity, right-signed speeds, growth-neutrality,
   the canonical imports unit-elasticity, ECB-MC alignment (and D1 investment already done).
3. **Strengthens the strategic recommendation: target STABLE HYBRID-`dl`, keep the 5 MCE jumpers.**
   Pure-VAR is not achievable for AUSPAC by any cheap closure change. A usable VAR regime would require
   re-specifying the financial-PV *beliefs* themselves (a much faster-reverting belief rate, or
   data-estimated reduced-form FX/real-rate responses with empirically small coefficients — FR-BDF's
   actual satellite approach), which is a large, uncertain undertaking, not a closure toggle.
4. **T0.2 (raise `alpha_i` > 1) is predicted not to help and was not run:** the cause is PV magnitude,
   not the policy anchor, and in a purely backward system the Taylor principle has near-zero traction
   (determinacy lens). A clean T0.2 would also need an h-regen (the h-vectors bake in `alpha_i=0.30`).
5. **For the paper:** the pure-VAR regime remains the documented *broken* diagnostic (per
   `PAPER_REVISION_PLAN.md`), now with a sharper mechanism: VAR-based expectations over-amplify monetary
   transmission ~194× because the belief treats the policy rate as near-permanent, inflating the forward
   real-rate/UIP present values. State-insulation does not rescue it.

## Repro

```
cd dynare
# baseline + insulated (current branch state): the shadow VAR is live under REGIME=0
matlab -sd $PWD -batch "run('gen_var_irfs.m')"     # -> yhat_au -12.43%, s_gap -95.9%
matlab -sd $PWD -batch "run('check_bk.m')"          # REGIME=1 default -> edim=5, max|eig|=1.08730
# amputation cross-check: zero the b_i_gap/b_pi_au_gap terms in the 5 pv_*_var lines -> yhat_au -1.25%
```
