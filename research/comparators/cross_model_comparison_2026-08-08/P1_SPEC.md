<!-- model-sha1: 8e5eca8ce1626a1f44a3c8b5c117a473b3d5499f | repo-head: e675dac | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-08 -->

# P1 SPEC — household income re-plumbing package

Authorized run (see RUN_STATE.md). Design deltas vs the plan, discovered at spec time:

**Discovery 1 — `wt_H_real_gap` is a belief-companion state.** The frozen `h_pac_c`
literal (`au_pac.mod:2136`) carries `h_pac_c_var_wt_H_real_gap_lag_1`, so changing
`wt_H_real_gap`'s law of motion forces a full belief/h_pac regen. The DSR/deposit
legs (`:2143`, "MOVED here… not promoted to belief states -> documented seam, no
h_pac_c regen") establish the sanctioned no-regen pattern: **additive legs on the
consumption equation itself**. Leg (a) therefore enters `diff(ln_c_level)` directly,
NOT `wt_H_real_gap`. `tr_H_real_gap` is NOT in the companion literal — leg (b) can
change its forcing freely (documented seam).

**Discovery 2 — SS-neutrality is free.** SS block: `pi_c = pi_ss_au` (`:3533`),
`dln_prod = 0` (`:3435`), and with `gamma_w=0` the wage PC gives `pi_w_ss = pi_ss_au`;
`ln_n_level` is the cyclical composite (SS 0). So `(pi_w − pi_c)/100 + Δln_n_level`
is SS-zero — no SS-subtraction term, GN-safe.

**Discovery 3 — sign of the transfer leg.** `yf_H = … + tau_G` (`:3221`): `tau_G` is
transfer income TO households; the debt rule (`:3233`) cuts it under overhang. So the
leg in `tr_H_real_gap` is **positive**: `+ alpha_tr_tauG·(tau_G(−1) − tau_G_ss)/tau_G_ss`.
Dividing by `tau_G_ss` makes it a log-income elasticity (theory value 1.0, imposed,
disclosed) and self-adapting when P2 swaps in the AU steady-state vector.

## Edits

**(a) Real wage-bill growth leg — SR consumption (FR-BDF-update pattern, WP1044:
Δlog real (wages+transfers) replacing the output-gap RoT proxy).**
In `diff(ln_c_level)` (`:2143`) add:
`+ alpha_c_wb*((pi_w(-1)-pi_c(-1))/100 + diff(ln_n_level(-1)))`
- `/100` = visible percent→fraction bridge; `diff(ln_n_level)` already fraction.
- Lagged like every income read (and keeps the companion seam clean).
- `alpha_c_wb = 0.10` **calibrated-disclosed** (conservative: below `b_HtM=0.32`
  because the level-gap HtM legs stay in place and overlap through `yhat_au`; the
  marginal information here is the real-wage squeeze and employment composition that
  currently reach consumption nowhere). Owed to P5 for re-estimation. `.mod:3916`
  sign-flip warning respected by the small loading + sign guard below.

**(b) Transfer-rule bite.** In `tr_H_real_gap` (`:3338`) add:
`+ alpha_tr_tauG*(tau_G(-1)-tau_G_ss)/tau_G_ss`
- `alpha_tr_tauG = 1.0` theory-imposed unit elasticity (transfer income moves
  1-for-1 in log terms with the transfer-share instrument), disclosed.
- Comment must note the partial overlap with `alpha_tr_u` (both carry cyclical
  transfers; `alpha_tauG_y=0.05` is small) — P5 re-estimates `alpha_tr_u` net of it.
- Makes fiscal consolidation contractionary for the first time (fiscal F2).

**(c) Adding-up/homogeneity across LR propensities** — per P0.6 derivation
(`phase0/adding_up_derivation.md`); imposed at calibration, one residual coefficient
re-derived. Applied mechanically once the derivation lands.

**(d) Reporting-only disposable-income bridge.** New report-only endo:
`yh_dis_rep = w_sav_L*wt_H_real_gap + w_sav_T*tr_H_real_gap + w_sav_P*prop_H_real_gap - w_sav_tau*tau_PAYG_gap`
(reusing the s_H_gap share weights `:3356`; PAYG weight per the P0.6/P0.3 notes),
plus a diagnostic comparing its cyclical elasticity to `alpha_bG_y=0.30` (fiscal F5).
Comment must carry the reporting-only claim in Check-E-verifiable form.

## ADDENDUM (implementation outcome, 2026-08-08) — two gate-driven design corrections

**C1 — leg (c) as derived was WRONG for this architecture; recomposition form adopted instead.**
The residual re-derivation `a_c_y = a_c_yh = 1−Σβ−a_c_w = 0.7613` was implemented, h_pac
regenerated, and REJECTED by `check_bk_var`: under permanent trend shocks the category gaps all
revert to zero, so only the I(1)-capable production base carries the permanent income level —
**`a_c_y = 1` is load-bearing for trend absorption**. At 0.7613 a permanent output shift leaves a
permanent 0.24·B consumption shortfall (observed: `eps_wdr` yhat_au end −0.014% vs baseline
+0.001%; `eps_tot_perm` similar). The derivation's "balanced +1% in all resources" experiment
misread stationary AR gaps as permanent resources — ECB-BASE's Ση=1 legs are PV/permanent
objects, AUSPAC's are transient deviations. **Adopted form**: `a_c_y = a_c_yh = 1.0` kept; the
three tilts read `beta_cj·(x_j(−1) − yh_inc_agg(−1))` (new endo `yh_inc_agg` = normalized
w_sav-share-weighted income aggregate) — the transient budget is homogeneous (balanced income
moves add zero tilt), pure recompositions still tilt, and the SR `b_HtM·(x−yhat_au)` legs are the
in-model precedent. Wealth (`a_c_w`) sits outside the transient budget: disclosed divergence.
The h_pac_c netting factor is now written as `a_c_y·(base)` so it tracks any future change.

**C2 — leg (b) needed an exact resource-netting satellite.** The bare tau_G leg recycles
commodity windfalls to households (permanent `rev_res_gap` → permanent `w_G` deviation → `tau_G`
→ `tr_H`), violating the closed non-recycling ruling and failing reversion (`eps_tot_perm` end
+0.167%). A one-shot `−κ·w_G_res` netting OVER-nets (tau_G's `rho_stab_1` smoothing lags the
stock; end −0.317% permanent). **Adopted form**: deviation-form twin pair `w_G_res`/`tau_G_res`
replicating the `(w_G, tau_G)` subsystem under resource forcing alone (`b_G_res = −tau_G_res +
rev_res_gap/100`); by linear superposition `tau_G − tau_G_ss − tau_G_res` is exactly the
non-resource part — zero permanent component under permanent commodity shocks. Gate: `eps_tot_perm`
end +0.003 (cleaner than the +HEAD baseline −0.010), `eps_wdr` end +0.001 (baseline-identical).

`check_bk_var` (REGIME=0) **PASS** at the adopted package; monetary IRF yhat_au −0.4363% @Q8
(baseline −0.450 @Q9 — small drift, right sign), nominal block clean.

## Verification sequence

1. `change-reviewer` on the diff vs this spec.
2. Independent unit-class verification of every bridge (the 100× seam).
3. Sign guard: monetary-IRF direction check (cheap single IRF) BEFORE the battery;
   if consumption's response to `eps_i` flips sign, halve `alpha_c_wb` and repeat;
   two failures = pause condition.
4. Full §3 battery (three BK gates incl. full-MCE — MCE is the shallowest regime and
   this deepens income feedback), GN, C21, repin + derived-pin cross-checks, C18,
   appendix A/B/I, Check E/G. `check_tier3_sync` DEFERRED (dirty tree) — human runs
   it post-commit.
