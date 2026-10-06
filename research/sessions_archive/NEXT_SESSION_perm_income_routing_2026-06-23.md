> ✅ **EXECUTED 2026-06-23.** Outcome in `EXPECTATIONS_MCE_INVESTIGATION_2026-06-22.md §9`. SHIPPED (all gate-pass, uncommitted on `main`): **D1** (`pv_yh` ← disposable-income gap `yh_ratio_hat`, +`u_gap` income-loss signal) and **kappa_inc 0.05→1.0** (FR-BDF unit MPC) — both *causally inert* (the perm-income trend `ln_C_star` is structurally WALLED OFF from GDP: `yhat_dom` reads `dln_c=Δln_c_level`, the cyclical leg, not the trend — proven by bit-identical IRFs). **D2** = raised `a_c_yh` 0.10→0.419 (ECB/FR-BDF unit perm-income elasticity on the GDP-relevant cyclical `c_hat`); the legacy "unit breaks BK edim 5→7" is GONE; output −0.35→−0.39 (peer-mid), **prices unchanged**, all 3 gate-pass. **Dampening verdict: NEGATIVE** — even at the unit elasticity MCE stays 24% deeper than VAR (no look-through); the MCE>VAR wedge is FX/rate-driven, the income-ratio object is weakly cyclical, and the belief is a lagged smoother (not optimistic). The original framing (fix `pv_yh`) was partly misdirected: `pv_yh` itself is walled off; the GDP-relevant lever is `a_c_yh`.

# NEXT SESSION — consumption permanent-income look-through / routing

**Goal:** examine and (if defensible) fix AUSPAC's weak permanent-income channel in consumption — the "D1/D2" structural item left open after the 2026-06-23 slope-PV work. Decide whether to strengthen it toward the FR-BDF/ECB design, and quantify the IRF/dampening consequences.

> ⚠ Line numbers below are from 2026-06-23 and drift. Always re-`grep` the named blocks/params in the current `dynare/au_pac.mod` before editing. Production is branch `feat-d6-proper-belief` (model == `main` + the nominal gate + `kappa_w=125`); confirm with `grep -m1 '^kappa_w' dynare/au_pac.mod` (expect 125) and `grep -m1 'lambda_i_belief =' dynare/au_pac.mod` (expect 0.1).

## The problem (two coupled defects)

AUSPAC's forward permanent-income object `pv_yh` is mis-specified vs FR-BDF on two counts:

1. **Income concept (D1).** `pv_yh` discounts the **output gap** (`yhat_au`), not **real disposable income**. So it carries no medium-run income-loss signal (taxes, transfers, unemployment). FR-BDF's permanent income is built from the *disposable-income-to-output ratio × long-run output* (wp736 eqs 13–21, lines ~4317–4389).
2. **Routing / weight (D2).** `pv_yh` enters **only** the permanent/trend consumption `dln_c_star_bar → ln_C_star` at `kappa_inc=0.05`, and that trend leg is **Tier-1 inert** (decoupled from the output gap — verified: sweeping `kappa_inc` 0.05→0.50 moves `yhat_au` by ~0). The **cyclical** anchor `c_hat` instead loads an *output-driven* proxy (`a_c_y·(ln_QN_cyc−ln_QN_g)`, `a_c_yh·yh_ratio_hat`). So the permanent-income PV never reaches cyclical consumption — FR-BDF's look-through dampening mechanism has no live pathway.

This is *separate* from the slope-PV proxy mismatch fixed in `kappa_w` (research/model_build/expectations_pac/EXPECTATIONS_MCE_INVESTIGATION_2026-06-22.md §8.2/§8.3). It's a **routing + income-concept** issue, and additionally `kappa_inc` (the perm-income loading) is **calibrated, not slope-on-PV estimated** — so the slope-PV lesson applies here too if the channel is strengthened.

## What's already established (do NOT re-derive)

- **The D1+D2 prototype AMPLIFIES, it does not dampen.** During D6, `pv_yh` was redefined to discount the disposable-labour-income gap `wt_H_real_gap` and routed into cyclical `c_hat` via `a_c_pvyh`. Result: deeper IRF, *not* the FR-BDF ~50% dampening. Reason: FR-BDF dampening comes from MCE **stripping the optimism** of a backward belief that over-predicts post-shock recovery; AUSPAC's belief is a lagged smoother (NOT optimistic), so the forward income PV just prices the coming loss *early* → amplifies. (research §3, §6; memory `project_mce_irf_myopic_artifact`.)
- **Restoring an optimistic/persistent belief (D6, λ_i_belief→0.9576) over-amplifies the BACKWARD production regimes ~10×** and was reverted (research §8). So you cannot get FR-BDF dampening "for free" by re-pointing the income PV — it is entangled with the belief spec.
- **The slope-on-PV lesson (wp736:2611-2615):** any coefficient multiplying a PV must be estimated ON the PV, not on a contemporaneous proxy. Template: `data/pac_blocks/estimate_wage_phillips_pv.m` (this session).
- **`a_c_yh=0.419` (the ECB unit perm-income elasticity) WAS BK-feasible on the dl+D1+D2 model** (P3.4, memory `reference_ecb_rebase_wp2965`) — the legacy "edim 5→7 break" is gone. So the BK constraint that originally forced `a_c_yh=0.10` may have relaxed; re-test.

## Key code locations (re-grep to confirm)

- `pv_yh` definition + flow: `dynare/au_pac.mod` block `name='pv_yh'` (~2494-2499; VAR literal + forward jumper `(1-beta_c)*yhat_au+beta_c*pv_yh(+1)`). The VAR-branch flow selector is in `dynare/aux/build_pv_var.m` (`objs` table, `pv_yh` row ~line 39).
- `dln_c_star_bar` (trend growth, `kappa_inc*(pv_yh-pv_yh(-1))`): block `name='dln_c_star_bar'` (~2509-2511).
- `c_hat` (cyclical anchor, the output-driven proxy): block `name='c_hat'` (~1836-1854); loads `a_c_y`, `a_c_i`, `a_c_u`, `a_c_yh·yh_ratio_hat`, `a_c_w·wealth_gap`, `beta_cl·wt_H_real_gap`, etc.
- `diff(ln_c_level)` (cyclical consumption, where the PAC + RoT live): block `name='ln_c_level'` (~1831).
- Params: `kappa_inc=0.05` (~1115), `a_c_yh=0.10` (~3689), `beta_c=0.95`, `rho_c_aux`, `a_c_y`.
- Estimator: `data/pac_blocks/estimate_pac_consumption.m` — wp1044 Eq 35; note it uses `au_wt_H_real_gap` as the perm-income PV proxy and an `i_10y−4π` real-rate proxy, and builds an aux VAR (`build_block_var('c',...)`). This is where slope-on-PV would be done properly.
- Companion members available for a disposable-income flow (in the esat companion): `wt_H_real_gap` (labour, tax-netted), `yh_ratio_hat` (income ratio), `tau_PAYG_gap`; NOT in companion: `tr_H_real_gap`, `prop_H_real_gap`.

## FR-BDF / ECB reference (read before configuring)

- Consumption block: wp736 §4.5 eqs 13–21, text lines ~4317–4389. Target = permanent income (PV) + real-rate gap; short run = PAC + rule-of-thumb (output gap) + wealth (Δrate). Permanent income = expectation of disposable-income/output ratio × LR output ("expectation of an expectation", fn 44).
- PAC slope estimated ON the discounted-sum PV, not contemporaneous (wp736:2611-2615).
- ECB-(RE)BASE consumption (wp2965 eqs 13–21): weighted permanent incomes (transfer/property/labour) + wealth, weights sum to 1; **no direct real-rate Euler** (p20) — this is why `alpha_c_r` is demoted to 0 in AUSPAC.
- Growth-neutrality on the PAC sums (wp736 §3.2.2, `Σa_k+Σd_i=1`).

## Approaches to try (in order)

1. **Income concept (D1), defensible standalone.** Re-point `pv_yh`'s flow from `yhat_au` to a disposable-income gap built from companion members (`wt_H_real_gap` dominant; consider a tax/transfer composite). Forward jumper → `(1-beta_c)*disp_income_gap + beta_c*pv_yh(+1)`; regenerate the VAR literal (`build_pv_var.m` flow + `patch_pv.py`); `check_belief_sync`. This is correct regardless of the dampening question.
2. **Slope-on-PV for `kappa_inc`.** Estimate the perm-income loading on the *constructed* `pv_yh` (à la `estimate_wage_phillips_pv.m`), not calibrate it. Compare to 0.05.
3. **Routing (D2).** Add the perm-income PV to the **cyclical** `c_hat` (or `diff(ln_c_level)`), with the slope-on-PV value. EXPECT AMPLIFICATION (per the prototype) — so this is only worth shipping if the IRFs stay peer-consistent (CPI −0.09..−0.45, output −0.15..−0.6) and all 3 regimes gate-pass.
4. **The dampening question (research, may be negative).** Does MCE now show genuine permanent-income look-through dampening (MCE shallower than VAR on consumption/output)? Only if the belief is optimistic — which conflicts with the reverted D6. Likely conclusion: AU's lagged-smoother belief structurally blocks FR-BDF dampening; document it. The honest deliverable may be "income concept + slope-on-PV fixed; FR-BDF look-through dampening remains belief-blocked."

## Constraints / gotchas

- **Shared coefficients across regimes** (VAR companion PV vs MCE forward jumper). At λ=0.1 the companion ≈ forward (so one slope works); verify any new coefficient is regime-robust (gate REGIME 0/1/2 + check they agree).
- **The nominal-block gate** (`nom_ok`, `check_bk{,_var}.m`) now bounds peak CPI/wage — any amplification must stay under it.
- **Don't re-introduce the over-amplification:** keep `lambda_i_belief=0.1` (don't restore D6); the perm-income work is orthogonal to the belief persistence.
- **`pv_yh` self-reference:** `c_hat` is a companion member; routing a forward `pv_yh` into `c_hat` adds a forward leg to a belief state — re-check BK in MCE (REGIME=1).

## Verify each step

```
zsh dynare/gate_all_regimes.sh                       # all 3 PASS incl nom_ok
for R in 0 2 1; do REG=$R matlab -sd dynare -batch extract_price_irf; done   # CPI/wage/output peer-consistent
matlab -sd dynare -batch check_moments               # ratios in [0.3,3]
matlab -sd dynare/aux -batch check_belief_sync       # if any belief regen
```

## Success criteria

- `pv_yh` discounts a defensible disposable-income concept (D1); `kappa_inc`/the perm-income loading is slope-on-PV estimated, not calibrated.
- All 3 regimes gate-pass (incl. `nom_ok`); production CPI/output/wage stay in the peer bands; `check_moments` in band.
- A clear verdict on the dampening: either MCE now shows permanent-income look-through (quantify), or a documented finding that AU's belief structurally blocks it (and why).
