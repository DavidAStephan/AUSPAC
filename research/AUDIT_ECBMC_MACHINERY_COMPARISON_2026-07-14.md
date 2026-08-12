# AUSPAC vs ECB-MC / ECB-BASE Reference Flow — Full Machinery Audit (2026-07-14)

**Scope:** `dynare/au_pac.mod` (4,279 lines, 71 declared `_gap` vars) compared against ECB-MC WP3119
(Appendices A/B/E/F as labeled in `references/ecb-mc.pdf`), FR-BDF WP736, the Zimic 2024 ECB
presentation, Dynare forum thread 24754 (+21379), and gitlab.com/srecko/SemiStructDynareBasics.
**Method:** 7-agent orchestrated audit — mechanical inventory (haiku), machinery + reference
extraction (sonnet ×3), math verification (opus), adversarial verification (fable). Every load-bearing
claim below was independently re-verified; two headline math findings were **overturned** on
adversarial review and are reported as such.

---

## 1. The gaps-vs-levels concern — VERDICT: substantially resolved; not what it looks like

The concern audited: *"detrending variables manually then using their gap term in the model."*

**Fact (haiku inventory, exhaustive over ~92 gap-suffixed objects):** exactly **one** variable is
manually detrended in the data pipeline and fed to the model as an observable — `dy_bar_gap`
(HP λ=1600, demeaned; `data/compute_trend_objects.m:75-81` → `prepare_estimation_data.m:110-129`).
Everything else is:

| Class | Count | Mechanism |
|---|---|---|
| Policy-rule gaps (i, π, u, u*) | 6 | identities/AR(1); ECB-MC does the same |
| Output gaps `yhat_*` | 7 | live identity vs **model-endogenous** CES potential (`yhat_au = ln_Q − ln_QN`, both solved) |
| PAC targets `_hat` | 7 | trend *targets* (ECM anchors), not detrended deviations |
| Level-on-level identities (trade, CA, prices) | ~26 | gap = difference of two endogenous levels |
| AR(1) exogenous gaps | ~22 | no trend removed — trend never existed in the object |
| Belief/PV states | 14 | auxiliary expectation states |
| **Manually pre-detrended** | **1** | `dy_bar_gap` only |

`pcom_gap` is the exemplar of the *right* pattern: its I(1) trend (`pcom_bar`) lives **inside** the
model as a RW state, the gap is an in-model identity — exactly the commodity-trend re-architecture
lesson ("never route I(1) into a stationary gap").

**Against the ECB-MC standard (WP3119, page-cited):** ECB-MC is levels-with-trending-targets in its
behavioural core, with gaps confined to the Taylor rule, WAPRO Phillips block, risk premium, VAR
regressors, and one accelerator add-on. But note three things that soften the contrast:
1. **ECB-MC's own expectations VAR contains output gaps** (EA + domestic) as core regressors (App. B.1).
2. **ECB-MC itself HP-filters**: potential output uses HP-smoothed trend participation/hours/NAIRU
   (eq. 33), and HP-filtered `y*` enters the trade short-run (eq. 17). AUSPAC's estimation-side HP
   trend objects (`compute_trend_objects.m`) have direct ECB counterparts.
3. ECB-BASE adds deterministic time trends to empirical targets, "modelled to fade out when simulating."

**Prior adjudication still holds (re-verified against current code):** the de-drift (SS=0) is the
standard Dynare stationarization, not manual pre-filtering; the June-2026 Layer A/B work put the
~25-variable live core in ECB-BASE trending-I(1) form (DE_XTR style) bit-identically, with
per-component trend rates (g_x, g_m, g_g, g_ib, g_ih) rolled out. The remaining honest representation
seam is the live external-SFC flow (`kappa_nfa`) and forward-regime trending-dd — both documented,
both optional for AU.

**Residual genuine delta:** the belief companion (see §3) is estimated on stationary gap states and
carries only 3 near-unit-root anchors (`ibar`, `pibar_au`, `pibar_us`) — it has no in-VAR
`Δz = Λ0(z−z*) + …` VECM structure. This is the one place "all gaps" is structurally true. It is
patched, adequately (§4).

## 2. What is genuinely NON-STANDARD vs the native-Dynare/ECB flow (mechanical deltas)

All verified with file:line by the machinery agent; none currently failing:

1. **No native `pac_model`/`trend_component_model` in the main .mod.** The companion VARs are declared
   in six offline aux files (`dynare/aux/aux_*.mod`) using native `var_model`/`pac_model`; Dynare's
   `pac.print` output is spliced into `au_pac.mod` as **frozen numeric h-literals** by
   `patch_hpac.m --write`. ECB flow recomputes h live via `pac.update.expectation`.
   → *Staleness risk is real but guarded*: `check_belief_sync.m` Tiers 1–2 automated (26 OK, 0 FAIL
   currently), Tier 3 (full regen + empty git diff) is **manual**. `kappa_c_gn` was once +18.2% stale
   (2026-07-11, since remedied — mechanism unchanged).
2. **Insulated one-way belief states.** The `b_*` shadow companion evolves independently of live GE
   (breaks the i_gap→pv→s_gap resonance); ECB's VAR reads model variables. Deliberate anti-resonance
   design, but a documented divergence: beliefs never learn within-simulation.
3. **MCE (REGIME=1) collapses every PAC forward term to depth-1** regardless of estimated SR depth
   (employment m≈3, ib/ih m=2). The native `pac_expectation` keyword is architecturally blocked by
   contemporaneous terms in the target laws. The dropped SR lags are small (|b2_n|,|b3_n| ≈ 0.02) —
   LOW, but should be stated as an approximation in the paper.
4. **Growth neutrality via three block-specific mechanisms** (additive `kappa_c_gn` literal; live
   analytic `kappa_pac_ib/ih`; mining cyclical-proxy netting) instead of the `growth=` option.
   Functionally correct where checked; heterogeneous and refresh-dependent for consumption.
5. **Estimation:** NIW-SUR Gibbs for the belief VAR with posterior means **manually transcribed**
   into the aux .mod files (transcription risk, no automated diff); PAC blocks by **iterative OLS**.
6. **`stoch_simul(order=1)` instead of `simul_backward_model`** — forced: `simul_backward_model`
   hard-errors on leads and AUSPAC carries 5 forward jumpers (FR-BDF hybrid, beyond strict ECB App-E
   backward form). Known and deliberate.

## 3. Math verification results (opus, then adversarially re-verified by fable)

| Claim | Outcome |
|---|---|
| `build_pv_var.m` h-literal algebra `wt·e'(I−βΦ)^{-1}Φ` | **CONFIRMED correct** — equals `e'Φ(I−βΦ)^{-1}` (commuting) and the truncated sum to 3e-16; `wt=(1−β)` normalization matches the REGIME=1/2 recursions exactly at SS (anchor pass-through `+1.000000·ibar(-1)` verified). |
| "REGIME=1 recursion not PV-normalized (weights sum <1) — internal inconsistency" | **OVERTURNED.** The recursion at `au_pac.mod:1918` is **verbatim FR-BDF wp736 eq. (19)** at m=1; the theory-derived weight sum is a₀/(1−(1−a₀)β) (FR-BDF's own eq. 140 sums to ≈0.72). "Sum=1" is wp736's *asset-pricing PV* convention (eq. 23, the pv_* group), a category error for PAC terms. Both regimes carry identical d-weights and differ only in the expectation operator — the family's stated MCE procedure. **No finding.** |
| "Permanent shocks belief-blind in REGIME=0/2: eps_ustar, eps_e_perm" | **REGRADED to LOW, note-only.** `eps_e_perm` is nominal-only *by design* (never touches `s_bar`/`s_gap`; neutrality is an explicit invariant, :2998–3006) — leg unfounded. `eps_ustar` (ρ=0.97, stationary) reaches PAC **level targets** through effective labour supply → CES potential → `c_hat` netting (validated −1pp NAIRU → +1.05% GDP); only the *anticipation* of NAIRU-driven target growth is missing from REGIME=0/2 expectation terms, in a diagnostic-only shock. |
| Permanent-shock patches (population, productivity/potential, commodity ToT) | **CONFIRMED first-order equivalent** to an ECB VECM companion carrying the attractor (netting → 0 at new SS with unit LR elasticity ≡ z−z* vanishing at the new attractor). |
| Employment χ | **RESOLVED.** Live χ=0.3968 (.mat) / 0.3679 (verification table), valid smallest-stable roots; production `h_pac_n` from `pac.print` unaffected. Only stale artifact: the **prose footer** of `dynare/results_chi_pv_verification.txt:26-31` still claims χ=0.21/0.40 and prescribes an already-completed re-run. Delete/regenerate. |
| Iterative OLS "inferior to NLS" (Dynare maintainer, forum 21379) | **Downgraded to footnote.** Iterative OLS with per-iteration h-refresh **is** the documented FRB/US + FR-BDF wp736 §4.1 algorithm; AUSPAC implements it faithfully with damping, clamps, and bootstrap SEs. Maintainer's caution concerns toolbox robustness, not methodological validity. |

## 4. Action items (all small)

1. **Delete/regenerate the stale prose footer** in `dynare/results_chi_pv_verification.txt:26-31`
   (falsely reports χ=0.21 bug as open). Cosmetic; prevents future audit false-positives (it fooled
   one agent in this audit).
2. **Document the m=1 MCE collapse** as a stated approximation in the paper's §3 (currently only a
   .mod comment): forward terms under REGIME=1 drop the (small) estimated SR lags for the m≥2 blocks.
3. **Automate Tier-3 belief-sync** (regen_hpac + patch_hpac + empty-diff check) as a CI/pre-commit
   gate — the one genuine process risk in the frozen-h architecture. Same for `kappa_c_gn` regen.
4. **Note-only:** REGIME=0/2 expectations don't anticipate NAIRU-driven target growth (`eps_ustar`
   diagnostic scenarios); the belief companion carries no in-VAR z*-EC structure — adequate via
   anchors + netting for all live permanent shocks, but worth one paragraph in the paper's App. B
   analogue.
5. **Memory corrections:** `rho_ustar = 0.97` (not 1 as one memory claims); the χ=0.21 story is
   fixed-with-stale-footer (memory was right).

## 5. Bottom line

- **The pervasive-gaps worry is not borne out for the simulation model**: one pre-detrended
  observable; potential/trends endogenous; the commodity I(1) trend in-model; live core already in
  trending-I(1) ECB-BASE form since June. Estimation-side HP usage parallels ECB-MC's own.
- **What is genuinely different is the expectations machinery packaging**: frozen offline h-literals
  + insulated one-way beliefs + hand-rolled m=1 MCE recursions + three GN mechanisms, versus the
  native live `pac_model` flow. On adversarial review, **none of it is mathematically wrong** — the
  recursions are verbatim FR-BDF, the PV algebra is machine-verified, the permanent-shock patches are
  first-order equivalent to the VECM-companion treatment. The costs are *process* costs (manual
  refresh cycles, transcription steps) — mitigated by the check battery, all currently passing
  (17 OK / 26 OK, 0 FAIL).
- The deltas that remain vs ECB-MC (belief VAR without in-VAR attractor structure; monolith vs
  cherrypick/aggregate; stoch_simul vs backward inversion) are documented, deliberate responses to
  AU-specific constraints (5 forward jumpers; anti-resonance insulation; level-cointegration wall)
  — consistent with the 2026-06-01 scoping verdict, now independently re-confirmed on current code.
