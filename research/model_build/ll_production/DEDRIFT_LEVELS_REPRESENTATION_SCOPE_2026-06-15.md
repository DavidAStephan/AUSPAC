# De-drift / levels-representation: scope (2026-06-15)

The levels-vs-gaps audit (`AUDIT_LEVELS_VS_GAPS_2026-06-15.md`) put ~20pp of AUSPAC's "38% gaps" on **de-drifting**
(variables have SS=0, not SS=g_y) and called flipping it a "notational, bit-identical, ~20pp representation win." This
scope **corrects that framing** against the authoritative levels-conversion state (`archive/LEVELS_CONVERSION_RESUME.md`,
2026-06-07; `archive/NEXT_PROJECT_dl_remaining_blocks.md`; `archive/BELIEF_REGEN_FINDINGS_2026-06-07.md`; memory
`project_levels_conversion`, `project_belief_regen_ecbmc_dl`) and lays out what is actually achievable.

## ★ THE CORRECTION (why the audit's "cheap flip" doesn't exist)

De-drifting (SS=0) is **NOT a gap-model defect that can be flipped** — it is the **standard Dynare stationarization**
every PAC/DSGE model (ECB-MC included) needs for the Blanchard-Kahn / perturbation solution. AUSPAC uses the Fix-C
construct: the growth companion carries the drift (`dln_X = g_X + cyclical`, SS≠0) while the I(1) level cumulates ONLY
the stationary part (`ln_X = ln_X(-1) + (dln_X − g_X)`, SS=0, eigenvalue modulus 1). **You cannot make the in-`.mod`
level carry the drift in steady state** — `ln_X = ln_X(-1) + dln_X` (drift in the level law) gives a −g_X static
residual → singular Jacobian → solver FAIL (proven in `bg_test.mod`; lesson P2). So the audit's "un-subtract the g_*
params to get SS=g_y" would **break the model**, not be bit-identical. The trend is instead restored **offline**:
`report_levels.m` reconstructs `ln_X_reported(t) = ln_X(t) + g_X·(t−t0)` — zero effect on the compiled model/BK.

**Implication for the audit %:** the ~20pp "de-drift" penalty is largely a **reporting/presentation** matter, not a
dynamics gap. ECB-MC also solves stationarized; its genuine difference is that its PAC **targets trend**
(`trend_component_model`) whereas AUSPAC's are **stationary** (`var_model`). So the real remaining gap is the
target/belief representation (the audit's ~10pp + the structural holes), and AUSPAC's true levels-alignment is
arguably **higher than 62%** once the offline level reporting is systematized.

---

## The three layers (what "de-drift" actually decomposes into)

### LAYER 1 — Offline levels REPORTING  ★ RECOMMENDED (bit-identical, achievable, the real cheap win)
Make AUSPAC **present as a levels model** by systematically reconstructing the trending levels from the de-drifted
accumulators — zero change to the solved dynamics/BK.
- `report_levels.m` already does the per-series reconstruction (`ln_X + g_X·t`). It's a utility, NOT yet wired to
  output the full set.
- **Scope:** a driver `report_all_levels.m` that, after `stoch_simul`/an IRF, reconstructs + outputs every key
  trending level with its own drift: quantities `ln_C` (g_c), `ln_IB` (g_ib), `ln_IH` (g_ih), `ln_Q`/`ln_QN` (g_y),
  `ln_N` (g_pop), `ln_G`/`ln_IG` (g_g), `ln_x_level`/`ln_m_level` (g_x/g_m), sector `ln_Q_*` (g_y); deflators
  `p_*_level`/`pQ_level*` (pibar_au), `e_level` (PPP drift); `ln_K_*` (g_y). Ship a per-variable g_X table (the
  drifts already exist: g_y=0.75, g_pop=0.35, pi_ss_au=0.625, etc., PERCENT/q).
- **Output:** the model's IRFs/sim reportable in genuine balanced-growth levels (the ECB-MC-presentable form), and a
  levels-vs-data fit check (the reconstructed `ln_X` vs ABS levels). Bit-identical, ~½ session, no BK risk.
- This is the honest version of the audit's "~20pp": the levels ARE there (Fix-C accumulators + the drifts); they
  just need systematic reconstruction. It does NOT change the model's class — it makes the levels visible.

### LAYER 2 — Genuine in-model dd (trending TARGETS)  — BK-CONSTRAINED, mostly ll-retentions
Making a block genuinely `dd` (its PAC target trends, so the level forward-responds to a trend-growth shift) requires
converting the belief from `var_model` (stationary) to `trend_component_model` (trending) — the "belief regen". The
authoritative per-block verdicts (`NEXT_PROJECT_dl_remaining_blocks.md` tiers; RESUME §4 + §0):
- **Tier-1 verify/tidy (low-risk, likely bit-identical — genuine small wins):** (a) deflator ECMs `pi_c/pi_ib/pi_ih/
  pi_m_*/pi_x` are ALREADY dd (Fix-C accumulators of `(pi−pibar)`, levels-ECMs to cointegrating gaps) → just
  verify/document; (b) investment user-cost reconciliation (dead-chain cleanup, IRF bit-identical if reporting-only).
  These need NO belief regen and are safe — worth doing.
- **Tier-1 belief-regen (medium risk):** consumption (`pac_expectation_pac_c`, ~55% of GDP; h_pac_c regen; unit-
  elasticity PIH target pushed edim 5→7 last time) and employment (`pac_expectation_pac_n`; forward-jumper `pv_u_gap`
  BK-fail; needs a structural `ln_lfn`). Both came back **ll-retentions / BK-fail**.
- **Tier-2 housing (`trend_component_model` native machinery):** the desired-dwelling-stock trending target; wrong-
  signed growth-neutrality on AU data → deferred.
- **VA-price** (`pac_expectation_pac_pQ_nm`): executed + verified **BK-infeasible** — the rich ~18-state stationary
  belief can't be a dd object (trend_component_model needs an all-I(1) companion), and the strong `pcm_aud_level`
  cointegration pushes `n_exp=6`.
- **Trade** (`dln_x`/`dln_m`, direct ECMs, no belief regen — the most plausible): genuine-dd exports → `nfa_gdp`/
  `tb_gap` go **I(2) → n_exp=6, BK-fail**. Only a bit-identical deterministic `g_x` scaffold is safe.
- **Net:** the genuine in-model dd is **belief-regen-gated or BK-breaking for every host**; the hybrid-`ll` is the
  documented terminal state. Only the Tier-1 verify/tidy items are safe incremental wins.

### LAYER 3 — Re-architecture (path B)  — the genuine ECB-MC `dl` unlock, big + user-gated
The root cause of the Layer-2 wall: MCE jumpers + unit-root accumulators form a tight saddle (the 1.08708 resonance
at the edge); strong trending cointegration pushes a root past threshold; and Dynare's `trend_component_model` needs
an all-I(1) companion the rich stationary beliefs can't be. To make genuine `dd` BK-feasible you must **(i) replace
the MCE jumpers with VAR-expectations** (the model already has REGIME=0 backward-VAR — production default; this is the
ECB-MC App-E canonical stance, so the machinery exists) and **(ii) rework `nfa_gdp`/`tb_gap`** so the external block
isn't I(2). That is a separate rebuild, not an incremental phase.

---

## Recommendation & sequencing
1. **Layer 1 now** — systematize the offline levels reporting (`report_all_levels.m` + the g_X table + a levels-vs-ABS
   fit check). Bit-identical, ~½ session, delivers the genuine "AUSPAC presents as a levels model" win and is the
   honest realization of the audit's ~20pp. **This is the achievable de-drift deliverable.**
2. **Layer 2 Tier-1 verify/tidy** — document the already-dd deflator ECMs + the investment user-cost cleanup (small,
   safe). Skip the belief-regen hosts (consumption/employment/housing/VA-price) — they're ll-retentions/BK-fail.
3. **Layer 3** — only if you want genuine ECB-MC `dl`: scope the path-B re-architecture (VAR-expectation beliefs +
   `nfa_gdp` rework) as a dedicated project. Big; the documented ceiling.

**Bottom line:** the "de-drift" is not a cheap notational flip — it's (1) an offline reporting layer that IS cheaply
achievable and makes AUSPAC present as levels, plus (2)/(3) the genuine trending-target conversion that the
2026-06-07 work already proved is BK-infeasible without a re-architecture. The audit's 62% likely **understates**
AUSPAC's levels-alignment because it penalized the standard stationarization as if it were a gap-model defect.

## Resume pointer
- **Authoritative state:** `archive/LEVELS_CONVERSION_RESUME.md` (§0 terminal verdict, §2 Fix-C, §4 per-block, §5
  lessons), `archive/NEXT_PROJECT_dl_remaining_blocks.md` (tiered plan), `archive/BELIEF_REGEN_FINDINGS_2026-06-07.md`,
  `archive/NEXT_PROJECT_levels_conversion_workplan.md` (master, 8 sections).
- **Code:** `dynare/report_levels.m` (the reconstruction utility — Layer 1 builds on it); the g_* drift params
  (au_pac.mod :389 decl, :1059 values, PERCENT/q); the Fix-C accumulators (`ln_*_star`, `ln_*_level`, `p_*_level`).
- **Gate:** `dynare/check_bk.m` (Layer 2/3 only; Layer 1 is offline → no gate needed, just verify report).
- **Memories:** `project_levels_conversion`, `project_belief_regen_ecbmc_dl`, `project_levels_vs_gaps_audit`,
  `reference_ecb_rebase_wp2965` (the ECB-(RE)BASE family DOES run bounded MCE — the path-B fix direction).
