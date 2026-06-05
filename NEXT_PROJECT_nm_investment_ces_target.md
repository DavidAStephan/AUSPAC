# NEXT_PROJECT — Re-point non-mining investment ECM to a CES user-cost target (factor-demand audit #1)

*Drafted 2026-06-05. This is the dedicated pick-up spec for **item #1** of
[`INDUSTRY_FACTOR_DEMAND_AUDIT_2026-06-05.md`](INDUSTRY_FACTOR_DEMAND_AUDIT_2026-06-05.md) §7 (roadmap) / §3.2
(deep dive). Items #2 and #3 of that audit are DONE (merge `4d1cedc`, comment-only/IRF-identical). #1 was
deliberately **paused** because — unlike #2/#3 — it changes a live equation and needs a belief-VAR regen + BK re-check.
House style follows `next_session.md` / `NEXT_PROJECT_*.md` (Why / Current state / Recipe / Gates / Effort / Risks).*

---

## 0. TL;DR

The non-mining-market (`_nm`) branch is the gold-standard one: its **VA price is fully CES-derived** (the
`gamma_ulc_nm`/`gamma_uck_nm` factor-price frontier, `au_pac.mod:1471`). But its **investment quantity demand is not**:
the PAC ECM `ln_ib_level_nm` error-corrects toward `ib_hat`, a **reduced-form auxiliary-VAR gap-clone with no
marginal-product / user-cost content**. Meanwhile the model *already contains* a genuine CES user-cost (inverted-MPK)
investment object — `dln_ib_star_bar = lambda_hyst*kappa_ib_y*yhat_au − sigma_ces*dln_uc_k` (`au_pac.mod:1932`) — but it
is **gated off (`lambda_hyst=0`) and wired only to reporting** (`ln_IB_star`→`ln_IB`, `ib_gap`). **#1 = connect a real
CES-FOC to the live factor demand** by re-pointing `ln_ib_level_nm`'s ECM target from `ib_hat` to an inverted-CES
user-cost target. It uses **only already-estimated parameters** (σ_nm=0.545, the `uc_k` block) — no new calibration —
and is the single highest-value "derive factor demand from the production function" win in the model.

**Why paused / why it is NOT a quick win:** the ECM target feeds the PAC **belief VAR**, so changing it requires
**regenerating the frozen `h_pac_ib_nm` h-vectors** + a Blanchard-Kahn re-check (the same machinery as the P3.6 / P4 /
dwelling-D1c belief regens). It can also legitimately change the monetary IRF (it adds a genuine user-cost/rate channel
to non-mining investment — that's the point), so it must be gated, not bundled with provenance fixes.

---

## 1. Why do this

- **Closes the one fixable derivation gap on the 60%-of-GVA branch.** Audit verdict: pricing is CES-derived (✓),
  investment/employment run on reduced-form VAR targets (✗). Employment re-pointing was judged low-value (block already
  R²=0.86); **investment is the real shortfall and the CES target already exists** — it just isn't wired in.
- **No calibration.** The target is built from σ_nm (already sector-estimated, `au_pac.mod:935-936/1464`) and the
  existing `uc_k` user-cost block — both already in the model. This respects the no-calibration rule.
- **It is the *target* that becomes CES-derived, not the speeds.** The ECM *adjustment speeds* (`b0_ib` etc.) stay
  wp1044-imported and that is correct/unavoidable: the non-mining inv PAC **rejects** AU estimation (R²=0.1848, β3
  t=−0.57, explosive b0/b1/b2; `results_business_inv_nm.txt`; `au_pac.mod:1476-1489`). FR-BDF likewise does not impose
  the capital FOC on *actual* capital (adjustment costs). So #1 is precisely: keep the PAC adjustment, swap the
  reduced-form desired-investment level for the inverted-CES desired-investment level.

---

## 2. Current state — exact anchors (verify by grep; line numbers drift)

| Object | Equation (verbatim-ish) | `au_pac.mod` |
|---|---|---|
| **Live `_nm` investment ECM** | `diff(ln_ib_level_nm) = b0_ib*(ib_hat(-1)-ln_ib_level_nm(-1)) + b1_ib*diff(ln_ib_level_nm(-1)) + b2_ib*diff(ln_ib_level_nm(-2)) + pac_expectation_pac_ib_nm + yhat_nm*b3_ib + eps_ib_nm` | :1489 |
| **Reduced-form target (to be replaced)** | `ib_hat = rho_ib_aux*ib_hat(-1) + yhat_nm(-1)*a_ib_y + pi_au_gap(-1)*a_ib_pi + u_gap(-1)*a_ib_u + tau_CIT_gap(-1)*a_ib_CIT + eps_var_ib` | :1434 |
| **CES FOC object (exists, disconnected)** | `dln_ib_star_bar = lambda_hyst*kappa_ib_y*yhat_au − sigma_ces*dln_uc_k` (the `−σ·Δuc_k` IS the CES MPK=user-cost FOC); `lambda_hyst=0`; feeds `dln_ib_star`(:1919)→`ln_IB_star`(:1765)→`ln_IB`(:1768) + `ib_gap`(:1935) — **reporting leaves only** | :1932 |
| **User-cost block** | `uc_k = wacc + delta_k − (pi_ib − piQ) + alpha_CIT*tau_CIT_gap`; `dln_uc_k = uc_k − uc_k(-1)` | :1923 / :1926 |
| **Estimated CES primitives** | `sigma_nm=0.545` (sector-estimated, domestic-FD deflator); `alpha_nm=0.35`; aggregate `sigma_ces=0.5366` (:1111) | :935-936 / :1160 |
| **PAC belief (must be regenerated)** | `pac_expectation_pac_ib_nm = h_pac_ib_nm_constant + ... + h_pac_ib_nm_var_ib_hat_lag_1*ib_hat(-1) + h_pac_ib_nm_var_rKB_hat_lag_1*rKB_hat(-1)`; the h-vectors come from `dynare/aux/aux_business_inv_nm.mod` | :1474 / aux |

> **Note** the live ECM *speeds* are the override block at `au_pac.mod:2854-2857` (`b0_ib=0.096`, `b1_ib=0.33`,
> `b2_ib=0.11`, `b3_ib=0.69`), NOT the stale :2658-2660/:783-786 values. Leave them unchanged.

---

## 3. Recipe

1. **Build the inverted-CES desired-investment target.** FR-BDF Eq 63 form (desired capital/investment = output −
   σ·user-cost):
   ```
   ib_hat_CES = yhat_nm − sigma_nm * uc_k_dev ;
   ```
   where `uc_k_dev` is a **stationary** log-user-cost deviation (SS=0). Decide whether `uc_k` (`:1923`) is already a
   deviation object at SS or needs centring (check the `steady_state` block; build `uc_k_dev = uc_k − uc_k_ss` if not).
   Keep it a cointegrating **level** target (so the ECM reverts → Q200 neutrality, the `lambda_hyst` lesson:
   never let a transitory gap permanently shift the level). Use `yhat_nm` (not `yhat_au`) — consistent with audit #5.
2. **Re-point the ECM** (`:1489`): replace `ib_hat(-1)` with `ib_hat_CES(-1)` in the error-correction term. Keep the
   PAC expectation, the `yhat_nm*b3_ib` short-run driver, and all speeds unchanged.
3. **Regenerate `h_pac_ib_nm`.** The belief VAR that produced the frozen h-vectors loads the *old* `ib_hat`; the
   realized target now differs, so the belief must be re-derived. Edit the belief in `dynare/aux/aux_business_inv_nm.mod`
   to the new target and regen the `h_pac_ib_nm_*` family (same procedure as P3.6 / P4 / the dwelling D1c regen —
   see [`NEXT_PROJECT_belief_regen_phase.md`](NEXT_PROJECT_belief_regen_phase.md) for the regen machinery and the
   4-state combination-alias pattern). This is the bulk of the work.
4. **Optionally retire the now-redundant reporting object** `dln_ib_star_bar`/`ln_IB_star`/`ib_gap` if the CES content
   has moved into the live target — or keep them as a reporting cross-check. (Low priority; decide at the end.)

---

## 4. Gates (must all pass — this is gated work)

- **BK:** `check_bk.m` / `diag_eig_mode.m` → `n_exp == 5`, `max|eig| ≈ 1.08726` (the live D0 baseline). The re-pointed
  target carries `uc_k` (which embeds `wacc` → a rate channel); **it must stay rate-insensitive enough not to add a 6th
  explosive root.** If an eigenvalue crosses unity, damp the user-cost loading or revert.
- **Q200 neutrality:** a temporary shock must leave `ln_Q`, `ln_IB`, `ln_N` levels ≈0 at Q200 (the frozen-h_pac /
  hysteresis discipline). `ib_gap`/`ln_ib_level_nm` must revert.
- **PAC self-consistency:** `pac.print` op-vs-geomsum ~1e-15 and χ·max|eig|<1 for the regenerated `business_inv_nm`
  block (`verify_pac_chi_pv.m`).
- **Recon:** `ln_QN_recon == ln_QN` ~1e-13 (unchanged — this is a demand-side change).
- **Monetary IRF — expected to MOVE (feature, not bug):** adding a genuine CES user-cost channel to non-mining
  investment should *deepen* the 100bp `eps_i` response of `ln_IB`/`ln_Q` somewhat. Record the new peak; confirm it is
  economically sensible (not explosive) and Q200-neutral. The baseline to compare against: `ln_Q` −0.11484% @Q10,
  `ln_IB` −0.46025 @Q14 (D0 baseline, `NEXT_PROJECT_dwellings_and_industry_detail.md`).

---

## 5. Effort & risk

- **Effort: MEDIUM (~1 focused session)** — target construction is small; the belief-VAR regen + BK/Q200/IRF
  verification is the real work.
- **Risks:** (1) BK — a user-cost target may add a rate-driven root (mitigate: keep the loading at σ_nm, damp if
  needed). (2) Belief-regen tax — same silent-`h_pac`/Q200-corruption hazard that bit dwelling D1b; the Q200 gate is the
  catch. (3) The change is **not** IRF-neutral (unlike #2/#3) — review the new monetary IRF before merging.
- **Do NOT** also AU-estimate the ECM speeds (PAC rejects — genuine limit) or re-point the *employment* target (low
  value, R²=0.86) in the same commit. Keep #1 surgical.

---

## 6. Status

- **Audit items #2 (n_q_m provenance) + #3 (mining-ECM provenance): DONE** — merge `4d1cedc` (comment-only,
  compiled-model-identical). Producing scripts: `data/pac_blocks/estimate_mining_employment.py`,
  `estimate_mining_investment_ecm.py`.
- **#1 (this doc): NOT STARTED — paused at user request.** Resume from §3.
- Cross-session memory: `project_factor_demand_audit` (in `~/.claude/.../memory/`).
