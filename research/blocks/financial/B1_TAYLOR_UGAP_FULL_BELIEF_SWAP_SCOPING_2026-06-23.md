# B1 — Taylor rule on the unemployment gap: FULL belief-consistent swap — SCOPING

*2026-06-23. Scopes the **full** version of audit item B1 (route monetary policy off the U−NAIRU gap, MARTIN-canonical), in which the change is propagated into the **belief-VAR companion** so the frozen expectations agree with the live rule. This is the heavier of the two B1 paths; the lighter "live-rule-only" swap is summarised in §8 for contrast. No code changed — this is a plan. Grounded against `au_pac.mod` HEAD `f1b51e0` + the Fix-C term-structure work (`research/blocks/financial/TERM_STRUCTURE_BELIEF_REVERSAL_2026-06-23.md`).*

---

## 0. TL;DR

- **What it is:** replace the *output* activity term in the policy rule with the *unemployment* gap, in **both** the live rule and the belief-VAR companion that prices expectations, then regenerate the 5 PV literals + 5 h_pac vectors that are functions of the companion, and re-clear the Fix-C term-structure/FX tuning.
- **The change itself is ~6 one-line edits.** The cost and risk are entirely in the **regen cascade** and the **Fix-C re-tuning** it forces — exactly the entanglement you flagged.
- **`u_gap` is already a full companion-VAR member** (`var_u_gap`, its own `eps_u_gap`), Okun-driven off the same output aggregate. So no new state is added — the swap *re-points* an existing coupling. That makes it mechanically clean but **not** behaviourally free: the companion transition matrix `Phi` changes, so every PV/h_pac literal moves.
- **Materiality is modest, the risk is real.** The rule's activity leg is near-nil (`beta_i=0.0837`, inflation-dominated) and `u_gap` is an Okun (−0.13) transform of the same output aggregate the rule already uses — so to first order this is a **sign-flip + rescale**, not a new transmission channel. Set against that modest gain, the full swap perturbs the term structure (`pv_i`→i_10y), FX (`pv_i_uip`→s_gap) and wage Phillips (`pv_u_gap`, `kappa_w`) that Fix-C just spent a session stabilising. **Recommendation stands: the full swap is not obviously worth the Fix-C disturbance; if B1 is wanted, the live-only swap (§8) captures the U-centric property at a fraction of the risk.** This doc exists so that decision is made with the full cost visible.

---

## 1. Current state (what the swap touches)

**Live policy rule** — [`au_pac.mod:1857`](dynare/au_pac.mod#L1857):
```
i_gap = lambda_i*i_gap(-1) + (1-lambda_i)*(alpha_i_live*pi_au_gap(-1) + beta_i*yhat_au(-1)) + eps_i;
```
`lambda_i=0.9576`, `alpha_i_live=alpha_i=0.3001`, `beta_i=0.0837`. Activity term = **output gap** `yhat_au`.

**Belief-rate realization** (insulated companion state, drives the frozen PV/h_pac objects) — [`au_pac.mod:1689`](dynare/au_pac.mod#L1689):
```
b_i_gap = a1_i*b_i_gap(-1) + a2_i*b_i_gap_lag(-1) + alpha_i*b_pi_au_gap(-1)
          + beta_i_belief*(w_qn_m*b_q_m_gap(-1) + w_qn_nm*b_yhat_nm(-1) + ...) + eps_i;
```
Fix-C state: `a1_i=0.85` (monotone AR(1)), `a2_i=0`, `beta_i_belief=0.10`. Activity term = VA-weighted **output components**.

**Companion-VAR policy row** (the matrix `Phi` that *generates* the PV literals) — [`aux_consumption.mod:149`](dynare/aux/aux_consumption.mod#L149), `var_i_gap`:
```
i_gap = a1_i*i_gap(-1) + a2_i*i_gap_lag(-1) + alpha_i*pi_au_gap(-1)
        + beta_i_belief*(w_qn_m*q_m_gap(-1) + w_qn_nm*yhat_nm(-1) + ...) + eps_i;
```
This is the same equation, inside the `esat_consumption` `var_model`. It is replicated in **every aux generator** that declares the companion.

**`u_gap` is already a companion member** — [`aux_consumption.mod:160`](dynare/aux/aux_consumption.mod#L160), `var_u_gap`:
```
u_gap = rho_u_gap*u_gap(-1) + okun_coeff*(w_qn_m*q_m_gap(-1) + w_qn_nm*yhat_nm(-1) + ...) + eps_u_gap;
```
`rho_u_gap=0.946`, `okun_coeff=−0.13`. And its belief shadow `b_u_gap` ([`au_pac.mod:1700`](dynare/au_pac.mod#L1700)) already loads into `pv_u_gap` (coeff +0.259) and `pv_yh` (−0.297). So the state exists; we are re-wiring which state the policy row responds to.

**Live `u_gap` identity** — [`au_pac.mod:2279`](dynare/au_pac.mod#L2279):
```
u_gap = -ln_n_level + phi_lfp*lfp_gap;   // phi_lfp=0.50
```
The genuinely-new content the live swap injects into the rule is the **participation leg** `phi_lfp*lfp_gap` (discouraged-worker dynamics) — the `−ln_n_level` part is Okun-equivalent to the output gap already there.

---

## 2. The edit surface (small)

| # | File / line | Change |
|---|---|---|
| 1 | `au_pac.mod:1857` (live rule) | `beta_i*yhat_au(-1)` → `beta_u*u_gap(-1)` |
| 2 | `au_pac.mod:1689` (belief realization) | `beta_i_belief*(output components)` → `beta_u_belief*b_u_gap(-1)` |
| 3 | `aux/*.mod` `var_i_gap` (companion) | `beta_i_belief*(output components)` → `beta_u_belief*u_gap(-1)` — in **all** companion-carrying aux files (canonical: `aux_consumption.mod`; the 5 active generators `aux_consumption`, `aux_housing_inv`, `aux_employment_nm`, `aux_business_inv_nm`, `aux_pQ_nm`, plus the legacy `aux_business_inv`/`aux_employment`/`aux_pQ` must stay textually identical or `check_belief_sync` Tier-1 fails) |
| 4 | new params `beta_u`, `beta_u_belief` | declare + value (au_pac.mod + each aux header); retire `beta_i`/`beta_i_belief` from the rule (keep declared if referenced elsewhere) |
| 5 | `check_belief_sync.m` Tier-1 asserts | update the hard-coded policy-row text it diffs (it byte-checks the companion law) |

That is ~6 logical edits. **Everything below is the consequence.**

---

## 3. The regen cascade (the heavy part)

Re-pointing the companion policy row changes `Phi` (the `esat_consumption` reduced-form transition). Every frozen literal that is a function of `Phi` must be regenerated and re-spliced. The pipeline (all scripts exist under `dynare/aux/`):

**3a. PV literals** — `build_pv_var.m` → `pv_var_hvectors.txt` → `patch_pv.py` splices into `au_pac.mod`. Five objects regenerate, each `= weight·e_flow'·(I−β·Phi)⁻¹·Phi`:
- `pv_i` ([:2391](dynare/au_pac.mod#L2391)) → term structure `i_10y`
- `pv_i_uip` ([:2426](dynare/au_pac.mod#L2426)) → FX `s_gap`
- `pv_r_lh_gap` ([:2336](dynare/au_pac.mod#L2336)) → consumption real-rate
- `pv_u_gap` ([:2271](dynare/au_pac.mod#L2271)) → wage Phillips
- `pv_yh` ([:2328](dynare/au_pac.mod#L2328)) → permanent income

  All five currently load `b_i_gap` (e.g. `pv_i_uip` carries +0.298·`b_i_gap`); those coefficients **and the loadings on every other companion state** shift because `Phi`'s `i_gap` row changed.

**3b. h_pac vectors** — `regen_hpac.m` runs the 5 aux generators (native `pac.initialize/update/print`) → `pac_*-parameters.inc` → `patch_hpac.py` splices the `h_pac_*` blocks into `au_pac.mod` (e.g. the ~22-term `pac_expectation_pac_c` literal at [:1726](dynare/au_pac.mod#L1726)). These are finite-lead PAC projections onto the same `Phi`, so they move too.

**3c. Verify** — `check_belief_sync.m` (Tier 1 text asserts + Tier 2 numeric re-diff, `max|Δ|<1e-9`) must pass; then `gate_all_regimes.sh` (VAR/HYBRID/MCE: BK + IRF-magnitude + `nom_ok` + reversion).

**Caveat (documented in `build_pv_var.m`):** the `pv_i_uip` US-policy leg (`alpha_i_us=0.5`, `beta_i_us=0.5`) is hard-coded in the generator and must match `au_pac.mod`'s `i_us` block — unaffected here (US block untouched), but the generator's domestic flow selectors are keyed on `i_gap`; they stay valid (the rule still *is* `i_gap`, just with a different RHS), so no selector edits — only the regenerated numbers change.

---

## 4. Fix-C interaction — the risk you flagged, made precise

Fix-C (shipped 2026-06-23) tuned a small set of constants **to the current `Phi`** (output-based policy row). Re-pointing the row invalidates that tuning. Specifically at risk:

| Fix-C object | Current value | Why the swap disturbs it |
|---|---|---|
| `kappa_w` (wage slope on `pv_u_gap`) | `24.5` ([:1094](dynare/au_pac.mod#L1094)) | `pv_u_gap`'s literal regenerates (3a). Fix-C set `kappa_w` 125→24.5 to land the wage/CPI IRF in band *given the old* `pv_u_gap`. New PV ⇒ re-tune to hold CPI ≈ −0.30 p.a., wage ≈ −1.0. |
| `alpha_s_uip` (FX loading on `pv_i_uip`) | `0.0185` | `pv_i_uip` regenerates ⇒ the FX peak shifts; re-tune to keep `s_gap` ≈ −1.4 (VAR) / −1.86 (HYBRID). |
| `a1_i` / `pv_i_uip` normalization | `0.85` / normalized weight | Fix-C's whole point was repairing `i_10y` (0 → +0.034 VAR; 0.42× HYBRID). `pv_i` regenerates ⇒ re-confirm the term-structure repair survives; `a1_i` may need a nudge. |
| `gate` `nom_ok` band + IRF bounds | pass | Must re-clear all three regimes after regen. |

**The reassuring part:** the swap does **not** re-introduce the monotone-vs-reversal pathology Fix-C resolved. That pathology was about the *persistence* `a1_i` and the smoothing gate — **not** the activity regressor. The belief rate stays a monotone AR(1) at `a1_i=0.85`; we only change *what cyclical state* it responds to (`u_gap` instead of output). So the term-structure repair is preserved **in kind**; only the **magnitudes** of the PV loadings move, and those are exactly what the gate + the two tuning constants re-absorb. The risk is "re-tune 2–3 constants and re-clear the gate," not "re-open the Fix-C investigation."

**The genuinely subtle bit:** `u_gap` in the companion is *more persistent* than the output aggregate (`rho_u_gap=0.946` vs the output states' faster decay), so the discounted PV sums `(I−β·Phi)⁻¹` will weight the policy path differently — likely **lengthening** the rate path the expectations price. That pushes `pv_i`/`pv_i_uip` **up** (longer expected path ⇒ bigger EH/UIP PV), i.e. it could *help* the i_10y repair but *amplify* FX — hence `alpha_s_uip` almost certainly needs to come down further. This is a predictable, bounded re-tune, but it is the one number to watch.

---

## 5. Materiality reality check (is the full swap worth it?)

- **Activity leg is near-nil.** `beta_i=0.0837` on `yhat_au`, dominated by the inflation term; MODEL_HISTORY notes the activity response is ~nil in transmission. Switching the regressor changes IRFs only modestly *unless* `beta_u` is estimated/calibrated much larger than the Okun-implied magnitude.
- **`u_gap` ≈ −Okun·output.** With `okun_coeff=−0.13`, `u_gap` is a sign-flipped, scaled, slightly-more-persistent image of the same output aggregate. The Okun-implied equivalent loading is `beta_u ≈ beta_i/|okun_coeff| ≈ 0.0837/0.13 ≈ 0.64` (sign positive: higher U ⇒ lower `i_gap`, so the term enters with `−beta_u·u_gap` or `beta_u` defined negative). A like-for-like swap at that value is nearly observationally equivalent to today's rule.
- **The new content is the participation leg** (`phi_lfp·lfp_gap` in the live `u_gap`) + the U-centric *belief*. That is the defensible "AU-canonical (MARTIN)" property — but it is a presentational/structural alignment more than a transmission change.
- **Determinacy is untouched.** Nominal anchoring still rests on the exogenous `pibar_au` + sub-1 `alpha_i`; the swap doesn't alter that mechanism. No determinacy re-check beyond the routine gate.

**Net:** the full swap buys "the belief and the live rule both key off U, MARTIN-faithful," at the cost of a full regen + re-tuning the Fix-C term-structure/FX constants. Given the near-nil activity leg, the *IRF* payoff is small; the payoff is **faithfulness/consistency** (no live/belief seam). Whether that is worth re-touching Fix-C is the decision.

---

## 6. Open question to resolve before building: `beta_u` / `beta_u_belief` value

MARTIN **impose** the U-response (`−2` on `U−NAIRU` in eq 16) "given the difficulty of estimating reaction functions." AUSPAC's doctrine is **estimate speeds/responses, impose theory targets**. Options:
1. **Okun-equivalent calibration** (`beta_u ≈ 0.64`, sign per convention) — makes the swap a faithful reparametrization, minimal IRF change, lowest risk. Recommended for a first cut.
2. **Estimate `beta_u`** on AU data (RBA cash-rate reaction-function regression on the U-gap) — but the audit + MODEL_HISTORY both flag the activity leg as weakly identified; likely lands near the Okun-equivalent or insignificant.
3. **Impose MARTIN's `−2`** (scaled to AUSPAC's quarterly/percent units) — most "AU-canonical," but a large activity response is a real behavioural change that would need its own IRF/gate scrutiny (it is no longer near-nil) and re-tuning beyond Fix-C.

The belief `beta_u_belief` should match whatever the live `beta_u` is (that is the point of the full swap — consistency).

---

## 7. Execution plan (ordered, gated) — for when/if approved

1. **Branch** `feat-b1-taylor-ugap-full`.
2. **Decide `beta_u`** (§6; default = Okun-equivalent calibration).
3. **Edit the companion** `var_i_gap` in all companion-carrying aux files (canonical `aux_consumption.mod`); add `beta_u_belief`. Keep the 8 files textually identical.
4. **Regen PV:** `matlab -batch build_pv_var` → `python3 aux/patch_pv.py`.
5. **Regen h_pac:** `matlab -batch regen_hpac` → `python3 aux/patch_hpac.py`.
6. **Edit the live rule** (`au_pac.mod:1857`) + the belief realization (`:1689`) + `check_belief_sync.m` Tier-1 text.
7. **Sync check:** `matlab -batch check_belief_sync` (Tier 1+2, `max|Δ|<1e-9`).
8. **Gate:** `./gate_all_regimes.sh` (all 3 regimes BK + IRF + nom_ok).
9. **Re-tune Fix-C constants** to band: `alpha_s_uip` (FX peak), `kappa_w` (wage/CPI p.a.), confirm `i_10y` repair via `diag_termstruct.m`. Re-gate after each.
10. **IRF diff vs production** (`diag_termstruct.m` + the monetary/commodity/fiscal/foreign set) — confirm the only material change is the intended U-centric rule, everything else in band.
11. **Document** the new live/belief consistency (the seam is *closed*, unlike the live-only path) + the regenerated literals' provenance.

**Estimated effort:** the edits + regen are mechanical (~½ day); the **re-tuning loop (step 9) is the unbounded part** — 1–2 constants, but each requires a gate + IRF re-read. Budget for 2–3 tuning iterations.

---

## 8. Contrast: the live-only swap (the cheaper alternative you did NOT pick)

For the record, since the decision was "scope the full swap": the **live-only** path edits *only* step 6's live rule (`au_pac.mod:1857`), leaves the companion/PV/h_pac **frozen**, needs **no regen and no Fix-C re-tuning**, and just re-gates. Cost: a documented live/belief seam (the frozen expectations still price an output-based rule) — economically minor because `u_gap` is Okun-tied to output. It delivers the U-centric *live* rule without touching Fix-C. The full swap's sole advantage over it is **closing that seam** (belief and live agree). Given §5's near-nil activity leg, that seam is small — which is why the live-only path was the standing recommendation.

---

## 9. Bottom line

The full belief-consistent B1 swap is **well-defined and mechanically modest** (≈6 edits + an existing regen pipeline), but it **deliberately re-opens the Fix-C term-structure/FX tuning surface** — re-deriving all 5 PV literals + 5 h_pac vectors and re-clearing `kappa_w`/`alpha_s_uip`/`i_10y`. The economic payoff is consistency/faithfulness (no live-belief seam, MARTIN-canonical), not a material transmission change (the activity leg is near-nil and `u_gap` ≈ Okun(output)). **Proceed only if belief-level faithfulness is worth a 2–3-iteration Fix-C re-tune; otherwise the live-only swap (§8) is the better risk/reward.** The single number to watch during build is `alpha_s_uip` — the more-persistent `u_gap` will lengthen the priced rate path and amplify the FX PV.
