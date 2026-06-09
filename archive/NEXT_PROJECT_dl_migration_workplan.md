# NEXT PROJECT — Migrating AUSPAC toward the ECB-MC / FR-BDF `kind='dl'` style

**Created 2026-06-06.** Deliverable: a detailed, multi-session engineering workplan for moving AUSPAC from its
`kind='ll'` (stationary all-gaps) PAC architecture toward the ECB-MC (ECB wp3119) / FR-BDF (wp736) `kind='dl'`
levels+growth style — calibrate long-run targets/structural parameters from production functions and theory, estimate
only the dynamic-adjustment speeds (accepting small-but-correctly-signed speeds, aided by trend breaks/dummies), and
adopt ECB-MC's VAR/hybrid/MCE toggle + solver mechanics. Background: [`ECBMC_vs_AUSPAC_mechanics.md`](ECBMC_vs_AUSPAC_mechanics.md).

> **Provenance.** Built by an 11-agent adversarial workflow (`wf_88792494-029`): 6 parallel deep extractions of the
> current architecture / instability / Dynare `dl` mechanics / theory-target mapping / estimation reality / ECB-MC
> end-state → a 4-lens adversarial verification of the central hypothesis (eigenvalue, FR-BDF policy-feedback,
> AU-cointegration, determinacy) → one synthesis. Two lenses **recomputed the model eigenvalues in-session** under
> MATLAB R2026a / Dynare 7.0-arm64. Every *structural* anchor below (`alpha_i=0.30`, `alpha_c_r=-0.95`,
> `beta_m_ne=1.50`, the `+8.025*i_gap(-1)` UIP loading, the exactly-5 forward leads, `build_pv_var.m` reading the live
> companion) was **re-verified against the live files in the finalizing pass**. The eigenvalue figures (`max|eig(T)|=1.0`,
> the −12%/−95% transients, the channel-cut collapses to ~−1.3%) are from the workflow's in-session recomputation;
> re-run `gen_var_irfs.m` / `check_bk.m` to reproduce before quoting in the paper.
>
> **Headline finding (decision-changing — read §2).** The user's motivating hypothesis — that going `dl` would fix the
> pure-VAR blow-up from commit 4590f96 — is, on careful examination, **refuted** (3 of 4 lenses "refutes/high"; the 4th
> "partially-supports" only on the orthogonal fidelity axis). The pure-VAR transition has **no explosive eigenvalue**
> (`max|eig(T)|=1.000000`); the −12% is bounded *resonance* in the consumption-real-rate and UIP/FX feedback loops, and
> the nominal anchor lives in the 5 forward jumpers (the Taylor rule is sub-principle, `alpha_i=0.30`). The cure is an
> **insulated belief VAR + a backward-world nominal anchor**, which is *orthogonal* to `ll→dl`. `dl` remains worth doing —
> for factor-demand fidelity, right-signed speeds, growth-neutrality, and ECB-MC alignment — but not as the instability
> cure. The honest end-state is a **stable hybrid-`dl`**, exactly what ECB-MC actually runs.

---

# WORKPLAN — Migrating AUSPAC from `kind='ll'` (all-gaps) to `kind='dl'` (ECB-MC/FR-BDF levels+growth)

**Status:** engineering plan for execution over many sessions. Repo root `/Users/davidstephan/Documents/AUSPAC`. Model monolith `dynare/au_pac.mod` (3155 lines, 250 endo / 64 exo / 472 params). Toolchain: Dynare 7.0-arm64 + MATLAB R2026a (the BK gate `dynare/check_bk.m:11` hard-codes `/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab`; Phase-2 BACKWARD-STABILITY re-ran the whole model under 7.0-arm64 this session, so U3's "only 6.5 installed" worry is **resolved** — both are installed and the 7.0 path resolves. Still: pin the version explicitly before any h-vector regen, per the Decision Register).

---

## 1. PROBLEM STATEMENT

AUSPAC keeps 5 model-consistent forward "present-value jumpers" (`pv_yh`, `pv_u_gap`, `pv_i`, `pv_i_uip`, `pv_r_lh_gap`; `au_pac.mod:2034/2066/2075/2134/2173`). Under **HYBRID** (REGIME=1, the live baseline) these supply exactly 5 explosive eigenvalues matched by 5 jumpers ⇒ Blanchard-Kahn satisfied, `max|eig|=1.08730`, stable. Commit **4590f96** (2026-06-06) established that the **pure-VAR** closure is broken: flipping any single jumper to a backward VAR expectation (`h_pv*state(-1)`) breaks BK or yields a ~100× oscillating IRF; full pure-VAR swings `yhat_au` to −12%. This is counter-intuitive because FR-BDF / ECB-BASE use VAR-based as their *stable* baseline. The user's hypothesis: adopting the `dl` architecture (calibrated cointegrating targets + growth-neutrality + ECB-MC's VAR/hybrid/MCE toggle + backward solver) would fix this instability.

---

## 2. REVISED VERDICT — what the 2026-06-01 decision said, what's new, and the honest answer

### 2.1 The 2026-06-01 "keep gaps" verdict (`archive/PAC_GAP_VS_GROWTH_DESIGN.md:117-126`, verified verbatim)

> "**keep gap-form for the five existing blocks** (correct, `kind='ll'`, no benefit to migrating); … **housing levels+`growth=` is DEFERRED to a synthetic-data pilot only** … a live migration would trade a working gap ECM for fragile level cointegration … the AU **data** is the binding constraint, not Dynare."

Its binding reason (`:102-108`): AU levels do not cointegrate — labour-FOC level **DW=0.32**, flat Phillips, business-inv FOC **R²=0.09**, mining-boom breaks. Its crucial *assumption* (`:113-114`): "For cyclical IRFs / monetary transmission the two are essentially equivalent."

### 2.2 The NEW evidence that justifies revisiting it

Commit 4590f96 falsifies the "essentially equivalent" assumption **for the VAR regime**: the `ll` + 5-MCE-jumper closure is *systemically unstable* under VAR-based expectations. The gap form is not neutral for the solution mechanics after all. That is the legitimate trigger to reopen the question.

### 2.3 THE HONEST ANSWER FROM THE PHASE-2 PANEL (lead with this — do not oversell)

**All four adversarial lenses REFUTE the literal claim that `ll→dl` fixes the pure-VAR instability** (three "refutes/high confidence"; the fourth, the AU-data lens, "partially-supports" but only for the *fidelity* case, explicitly calling the instability question "largely orthogonal"). The convergent findings, each verified in-session against source this round:

1. **There is no explosive eigenvalue to remove.** The pure-VAR backward transition `T = −(J0\Jm1)` has `max|eig(T)| = 1.000000` with **zero roots > 1** (33 modes pinned at the unit circle by the I(1) accumulators: `nfa_gdp`, `ln_C/ln_C_star`, `ln_IB/ln_IB_star`, `ln_K`, `ln_Q/ln_QN`, `c_gap/ib_gap/ih_gap/n_gap`, etc.). The famous −12% is a **bounded resonant transient** (`yhat_au −12.31%@Q9 → +0.0034%@Q200`; `s_gap −95.0%@Q9`), not divergence. `ll→dl` cannot remove an explosive root that does not exist.

2. **The resonance lives in two feedback loops `dl` does not touch.** BACKWARD-STABILITY isolated them by zeroing Jacobian entries: (a) the **consumption real-rate loop** — `i_gap` (Taylor) → `pv_r_lh_gap` (VAR loads `+0.526*i_gap(-1)`) → `alpha_c_r=−0.95 * pv_r_lh_gap` → `dln_c` → `yhat_au` → Taylor → `i_gap`; zeroing the `pv_r_lh_gap` policy loadings collapses `yhat_au` from −12.31% to **−1.77%**; (b) the **UIP/FX loop** — `pv_i_uip`'s `+8.025*i_gap(-1)` (verified at `au_pac.mod:2170`, the single largest loading anywhere) → `s_gap` (`au_pac.mod:2177`); damping it drives `s_gap −95%→~0`. Both loops' coefficients (`alpha_c_r`, `alpha_s`, Taylor inertia, the pv VAR loadings on `i_gap`) are **untouched by a target respecification**.

3. **The root cause is the expectations architecture + nominal anchor, not the target representation.** Verified in `build_pv_var.m:54`: AUSPAC computes `pv = wt * (e_flow' / (I − beta*Phi)) * Phi`, pasting loadings on the **live endogenous state** (`i_gap(-1)` etc.). This is the FR-BDF *formula* applied to the *live in-model state* — exactly the policy feedback FR-BDF *breaks*. The FR-BDF/policy-feedback lens confirmed at source (wp736 App. A.1, p.138): FR-BDF's VAR stability is proven *under the explicit assumption the rate does not react to domestic variables* and the E-SAT companion is *exogenous to the simulation*. AUSPAC's companion **contains** a domestic-reacting Taylor rule (`aux_consumption.mod` `var_i_gap`) and is read live. Compounding it (determinacy lens, verified at source): the only 5 forward leads in the entire model are the 5 jumpers; every inflation object is backward; the Taylor rule (`au_pac.mod:1711`) reacts to **lagged** inflation with long-run gain `alpha_i=0.30 < 1` (sub-Taylor-principle). **Determinacy currently lives in the forward jumpers.** Remove them → remove the anchor.

4. **The verified cure is orthogonal to `ll→dl`:** zeroing the `i_gap/pi` feedback into all 5 pv objects ("insulated belief VAR") collapses `yhat_au` to **−1.27%** (spectral radius still 1.0). This is an expectations-architecture change, not a target representation change.

**Where the panel agrees `dl` IS worth doing (just not as the instability cure):** calibrated cointegrating targets are *firmer attractors* that **reduce the resonant transient amplitude** (BACKWARD-STABILITY verified: raising consumption EC speed `b0_c` 0.23→0.9 cuts `yhat_au` −12%→−4%) — but this is amplitude damping, bounded (b0_c=5.0 *creates* a `|eig|=3.62` explosive root), and never moves the spectral radius. Plus: factor-demand fidelity, right-signed speeds, the growth-neutrality correctness fix, ECB-MC alignment.

### 2.4 The reframe the workplan adopts

> **The pure-VAR instability is an expectations-architecture + nominal-anchor defect. The cure is (1) insulate the belief VAR from policy/GE feedback, and (2) supply a backward-world nominal anchor. The honest end-state is a STABLE HYBRID-`dl`: `dl` PAC blocks (for fidelity, right-signed speeds, growth-neutrality) that RETAIN the MCE financial/income jumpers — exactly what ECB-MC actually runs (PAC blocks on frozen-h VAR belief; income/rate objects via `var_expectation_model` from an insulated companion; NOT a full backward flip). A "pure VAR-based baseline" is not achievable for AUSPAC by `dl` migration alone, and the workplan does not promise it.**

---

## 3. STRATEGIC RECOMMENDATION

Three candidate end-states:

| End-state | What it is | Verdict |
|---|---|---|
| **Full pure-VAR `dl`** | All 5 PV objects backward; `dl` targets; native backward solver | **REJECT.** Panel-unanimous: removes the nominal anchor; the resonance loops survive; `dl` does not insulate the belief VAR. Would inherit the −12% (or worse without the amplitude damping). |
| **Stable hybrid-`dl`** | `dl` calibrated cointegrating targets on the PAC hosts; **retain** the 5 MCE jumpers as the determinacy core; **separately** fix the VAR regime by insulating the belief VAR + a backward-world anchor, exposed only as a diagnostic | **RECOMMEND.** This is what ECB-MC runs. Captures every genuine `dl` benefit, keeps the live BK-stable closure, and treats the instability with its actual cure rather than conflating it with `dl`. |
| **Block-by-block incremental `dl`** | Convert one block at a time, BK-gate each | **RECOMMEND as the EXECUTION DISCIPLINE inside the hybrid-`dl` target.** Not a competing end-state — it is *how* you reach stable hybrid-`dl` under the project's iron rule (each phase independently BK-verifiable; additive-not-renormalised lesson). |

**Recommendation: target STABLE HYBRID-`dl`, executed block-by-block, with the expectations-architecture fix (insulated belief VAR + anchor) run as a SEPARATE, parallel track that is the *actual* answer to the instability.** The two tracks are decoupled precisely because the panel proved they are orthogonal. Sequence the architecture track *first* as a pilot (Phase 0–1) so the load-bearing motivation is settled before the costly `dl` data work begins — if the architecture fix alone stabilises the VAR regime (predicted), the `dl` migration proceeds purely on its fidelity merits, de-risked.

---

## 4. PHASED PLAN

Iron rule throughout: **each phase independently BK-verifiable** via `dynare/check_bk.m` (target `n_exp=5`, `max|eig|≈1.08730`, `solved: YES`) then `dynare/diag_eig_mode.m`. Additive-not-renormalised narrowing. Offline h-vector regen → re-paste pipeline. Every model change Dynare-verified before merge.

---

### PHASE 0 — FALSIFICATION PILOT (settle the motivation before spending on `dl`)

**Objective.** Empirically confirm the panel's refutation *and* the proposed cure, on the live model, before any `dl` work. This is the single most important phase: it tells you whether the whole migration's *stated* motivation holds.

**Three runnable tests (from BACKWARD-STABILITY / determinacy / FR-BDF lenses), all on the current `ll` model:**

| Test | Mechanism | Files | Prediction (panel) | Decision if confirmed |
|---|---|---|---|---|
| **T0.1 — Insulated belief VAR** | Rebuild `build_pv_var.m` so `Phi` comes from a **separate, exogenous-to-the-simulation** companion (estimated reduced-form VAR on data, or a frozen external companion), whose states are *frozen exogenous processes*, not live `i_gap/yhat_nm/...`. Re-run REGIME=0. | `dynare/aux/build_pv_var.m:11,54`; `dynare/gen_var_irfs.m` | −95% `s_gap` / −12% `yhat_au` collapse to sub-1% (verified proxy: −1.27%). | The cure is the belief-VAR insulation; `dl` proceeds on fidelity grounds only. |
| **T0.2 — Backward-world anchor** | In the *current* pure-VAR model, raise `alpha_i` above 1.0, current/forward-dated inflation. Re-run. | `au_pac.mod:1711`, `alpha_i` at `:990` | Resonance damps materially (determinacy is the deep co-cause). NB BACKWARD-STABILITY found `alpha_i` scaling alone barely moved `yhat_au` in a *purely backward* system (no expectations to anchor) — so this test is informative mainly once T0.1's leads/insulation are in place. | Anchor repair is a *necessary co-fix*, sequenced after insulation. |
| **T0.3 — `dl`-alone does NOT fix it** | Convert ONE block (housing, the documented `dl` candidate) to `kind='dl'` with calibrated cointegrating target + `growth=`, **keep the live-state VAR expectation**, re-run REGIME=0. | `dynare/aux/aux_housing_inv.mod`; `au_pac.mod:1582` | Still resonates (FX/policy loop untouched). | Confirms `dl` is not the cure; protects against over-claiming in the paper. |

**Dynare machinery added:** none to the monolith yet — T0.1/T0.2 edit `build_pv_var.m` + a parameter; T0.3 is a throwaway one-block `dl` branch.

**Verification gate.** Each test re-run via `dynare/aux/build_pv_var.m` then `dynare/gen_var_irfs.m` (records `max|eig(T)|` and the `yhat_au` IRF). T0.3 also `check_bk.m` under REGIME=1 (must stay `n_exp=5`).

**Rollback / contingency.** All three are non-destructive (separate branch, throwaway edits). **KILL CRITERION for the architecture track:** if T0.1 does *not* collapse the transient (hypothesis (i) falsified), STOP and re-diagnose — the resonance is somewhere the panel did not localise, and the migration's motivation is unproven.

**Why first:** if T0.1 confirms (predicted), the *instability is solved here, cheaply, with zero `dl` work* — and the remaining `dl` migration is justified purely by fidelity/right-signed-speeds/growth-neutrality, which is a far lower-risk proposition than "fix the blow-up."

---

### PHASE 1 — EXPECTATIONS-ARCHITECTURE TRACK (the actual instability cure)

**Objective.** Productionise the T0.1/T0.2 fixes: an insulated belief VAR for the VAR-regime PV objects + a backward-world nominal anchor, so the VAR/hybrid/MCE toggle is genuinely usable (matching ECB-MC's three-way option, `ecb-mc.pdf` p.14).

**Files / equations.**
- `dynare/aux/build_pv_var.m`: replace `Phi = A0 \ AR1` from the *live* `esat_consumption` companion (`:11,19`) with an **external belief VAR** whose states are exogenous-to-the-simulation. Implement as ECB-MC does: a `var_expectation_model` operator (lags {0,1}) for the income/GDP-growth/term-structure objects from a *separate* companion (`.scratch_refs/ecb_mc_equations.txt:112,128,305` are the `DE_G_VYER_VE` / `…_E10Y_VE` templates).
- `au_pac.mod:1711`: add a current/forward-dated inflation response (or import determinacy from strong calibrated real-rate/UIP cointegration) so the price level is pinned once jumpers are removed.
- Keep REGIME/PVMODE machinery (`au_pac.mod:3-33`) — it is already the correct three-way toggle skeleton; only the *content* of the VAR branch changes.

**Dynare machinery added:** `var_expectation_model` (native, for the income/rate objects) — the first native PAC-family directive introduced. Optionally a native `simul_backward_model` path for REGIME=0 (cosmetic; `gen_var_irfs.m` already solves the identical linear system — a solver swap changes no eigenvalues, per all four lenses).

**Estimation work.** Estimate the external belief VAR on AU data (the FR-BDF E-SAT / ECB-BASE two-country-satellite analogue). The companion must be **stationary** (the PV operator `(I−βΦ)⁻¹Φ` requires `max|eig(Φ)|<1`, checked at `build_pv_var.m:20-21`).

**Verification gate.** REGIME=0 via `gen_var_irfs.m`: `yhat_au` IRF must be plausible (sub-1% for a 100bp shock) and `s_gap` sane. REGIME=1 via `check_bk.m`: still `n_exp=5`, `max|eig|≈1.08730`. REGIME=2 (MCE) stub wired.

**Rollback / contingency.** Architecture track is on its own branch; the monolith's live REGIME=1 baseline is untouched until the VAR/MCE regimes verify. If the anchor repair perturbs REGIME=1 BK, gate `alpha_i` behind a macro so the live baseline keeps the estimated sub-principle rule.

---

### PHASE 2 — `dl` PILOT ON ONE BLOCK (housing investment) — SYNTHETIC FIRST, THEN LIVE

**Objective.** Exercise the full `ll→dl` mechanics on the *one* block the prior verdict itself named as the genuine departure (`PAC_GAP_VS_GROWTH_DESIGN.md:84-98`: housing volume genuinely trends; gap form mutes builders' forward-anticipation), and the one Phase-1 reports rank as the prime selective candidate (weakest accepted fit `b0_ih=0.5996, R²=0.50`; genuinely missing user-cost/Tobin-Q channel `b_ph_ih=0`; new dwelling stock `kappa_qh=0.95` to build the target from).

**Step 2A — Synthetic-data pilot (per the project's own deferral, `:124`).** Build the `dl` housing block on synthetic data first: `trend_component_model` + `pac_model(...)` with `growth=`. **CRITICAL toolchain fact (U3, verified at `pac-tools/hVectors.m:54-72` and `+pac/+update/parameters.m:143-167`):** Dynare auto-infers `trend_component_model → kind='dd'`, **NOT `'dl'`**. Literal `'dl'` requires an explicit `pac_model(..., kind=dl)`. The ECB-MC-faithful route (ECB-MC targets like `DE_BU_OITR_T` are I(1) trends) is **`dd`**. Decide deliberately (Decision Register D-3). Either route activates the `lrcp` growth-neutrality coefficient (NaN under `ll`, finite under `dd`/`dl`, `hVectors.m:67-71`).

**Step 2B — Build the trending-level target.** Replace the mean-zero AR(1) `ih_hat` (`au_pac.mod:1585`) with the ECB-MC residential target structure (`.scratch_refs/ecb_mc_equations.txt:773-780`): `log(IH*) = trend + β_y·log(Y) + β_uc·log(user-cost) + β_q·log(rental-yield/Tobin-Q)`, user cost from mortgage rate + depreciation − expected real house-price appreciation, dwelling stock from the dwelling quasi-industry (`K_dw`).

**Step 2C — Estimation (the "calibrate target, estimate speed" rule + trend-break strategy).**
- Calibrate β_y, user-cost composition from theory; **estimate only the EC speed** (already strong: `b0_ih=0.5996, t=6.95`).
- **Trend-break machinery exists and is reusable verbatim:** `data/pac_blocks/estimate_exports_trendbreaks.m:30-58` grid-searches piecewise-linear slope breaks (`fitpw`, K∈{0..3}, min-segment 8q); `estimate_trade_ecm_refit.m:52` has the "pure ECM on RAW level + deterministic trend" (spec S3) — a literal `dl` cointegration-with-deterministic-trend template.
- AU breaks to add: mining-boom slope ramp (2009 iron-ore, 2015 LNG), GFC pulse, COVID pulse (`d_20Q2`, already present and load-bearing), post-2012 housing-supply regime. **Design rule (U5, from the EG-ADF pattern):** every AU level EG-ADF *fails to reject the unit root* (t = −1.5 to −3.2), so the strategy is **impose the theory long-run (calibrate β), add breaks to clean the residual, estimate the speed** — NOT estimate the cointegrating vector. Precedent: import-price P-D imposed β₀=0.44 then kept the right-signed speed (`results_import_price_ecm.txt`). User accepts small-but-correctly-signed speeds.

**Step 2D — Offline h-vector regen + re-paste.** Edit `dynare/aux/aux_housing_inv.mod`: add the trend variable + `growth=` to its `pac_model()`, run `pac.print`, paste the regenerated `h_pac_ih_*` literals **and the now-finite growth-neutrality coefficient** into the monolith (frozen-literal workflow). The h-vector depends only on the belief-VAR companion Φ + discount, not the ECM speeds — but the `dd`/`dl` formula differs from `ll` (`hVectors.m:58/60` premultiply by `inv(I−G)`; `dl` adds `(H'−I)`), so **every h literal changes** and must be re-pasted.

**Dynare machinery added (Step 2A, offline aux only):** `trend_component_model`, `growth=`, `lrcp` growth-neutrality. The monolith stays offline-paste (Option A, U3 §3.2) — preserves the 5 jumpers and analytic SS. **Do NOT adopt native directives in the live `au_pac.mod` for this** (Option B is blocked: `simul_backward_model.m:41-42` hard-errors on `maximum_lead>0`, and AUSPAC's 5 jumpers carry genuine leads — native backward forces the unstable pure-VAR).

**Verification gate.** `check_bk.m` (REGIME=1: `n_exp=5`, `max|eig|≈1.08730`, recon ~1e-13); `diag_eig_mode.m`; reversion check (in `dl`, level → trend rather than gap → 0). The growth-accumulator consistency: the offline aux trend law MUST match the monolith's trend accumulator (`ln_IH_star`, `au_pac.mod:1927`) or the frozen growth-neutrality coefficient is inconsistent (hand-track this, the known provenance fragility, `ECBMC_vs_AUSPAC_mechanics.md:184`).

**Rollback / contingency.** Branch `dl-pilot-housing`. **Block-level KILL CRITERION:** if the `dl` housing block produces `DW`-style no-error-correction drift (a worse object than the current cleanly-reverting gap ECM — the AU-data lens's "asymmetric residual risk"), revert to `ll` for housing and record that this block stays gap-form.

---

### PHASE 3 — `dl` ON THE TWO DATA-FORCED TRADE BLOCKS (imports, exports)

**Objective.** Convert the two blocks the identification screen says *must* calibrate the target (the LEVEL elasticity is un-identifiable on AU data and is currently *wrong*). These are the cleanest `dl` wins and include the canonical case the user named.

**Imports (the canonical "unit elasticity on domestic demand").** Current LR target `ln_m_ne_eq = beta_m_ne·ln_d_iad_ne + gamma_m_ne·s_gap` (`au_pac.mod:2266`) with **`beta_m_ne=1.50`** (`au_pac.mod:1362`) — wrong (AU OLS = 0.073, income elasticity dead). ECB-MC `log(DE_OMTR) = log(DE_WER) + …` imposes **unit elasticity** (`.scratch_refs/ecb_mc_equations.txt:822-824`). **Migration: impose `beta_m_ne = 1.0`** (theory, from the absorption identity — AUSPAC's `iad`/`ln_d_iad_ne` machinery at `au_pac.mod:2248` is already the `DE_WER` analogue), estimate the relative-price γ + speed (`b0_m_ne=0.309, t=−4.6` is estimable). Energy leg `beta_m_e=1.00` (`au_pac.mod:1367`) is already at unit — half done. Add the mining-boom slope-break dummy / mining-capex-import decontamination (the 2.59× double-count) to clean the residual.

**Exports.** Same pattern: impose world-demand elasticity ≈1 (`ecb_mc_equations.txt:832-834`); estimate RER γ + speed (`b0_x=0.363, t=−4.4`). Run `estimate_exports_trendbreaks.m` at K=2 (2009/2015 breaks), adopt the S3 raw-level+trend spec, ensure SA volumes (the documented trade ABS Trend-vs-SA data bug).

**Dynare machinery / verification / rollback:** same offline-aux + paste pipeline and BK gate as Phase 2. These blocks feed `yhat_dom` (`au_pac.mod:2375`) so the BK + recon gate is load-bearing. Rollback to the wp1044-reverted LR elasticities.

---

### PHASE 4 — `dl` ON THE REMAINING BEHAVIORAL HOSTS (consumption, employment) + RECONCILE INVESTMENT

**Objective.** Convert the three remaining live PAC hosts to `dl` structural trending targets, and reconcile the two inconsistent user-cost objects in investment.

| Sub-task | Current | `dl` target | Note |
|---|---|---|---|
| **Consumption** `ln_c_level` (`au_pac.mod:1549`) | AR(1) `c_hat` (`:1555`) | Ando-Modigliani wealth+PIH (`ecb_mc_equations.txt:237-241`) | PIH content already half-built via `pv_yh`; speed `b0_c=0.231, t=2.98` fine. LOW urgency (block already estimates well, R²=0.82). |
| **Employment** `ln_n_level_nm` (`au_pac.mod:1637`) | AR(1) `n_hat` (`:1597`) | trend-labour FOC (`ecb_mc_equations.txt:510-515`) | MPL=w/p already double-pinned via wage Phillips; labour-FOC level DW=0.32 (no cointegration) — must impose, not estimate. Speed `b0_n=0.480, t=12.84` (strongest). LOW. |
| **Investment reconciliation** | TWO user-cost objects: live D1 `rKB_hat` (`:1575`) + dead `uc_k`/`sigma_ces`/`ib_gap` chain (`:2091-2105`, gated by `lambda_hyst=0`) | merge into one structural trending `ln_IB*` | **Must do** or the model carries two inconsistent capital-FOC representations (U4 §3.5). Business-inv PAC already rejects AU estimation (β₃ t=−0.57) → speeds stay wp1044 (ECB-MC's own fallback). |

**Class-A blocks needing NO work:** non-mining business inv (D1 CES target done), non-market VA price (CES factor-price dual already `dl`-shaped, `gamma_ulc_nm=(1−α)σ`, `au_pac.mod:1613`).

**Class-D (deflator ECMs) — already `dl`-style, lowest effort, do opportunistically:** `pi_c`, `pi_ib`, `pi_ih`, `pi_m_ne`, `pi_x` are already two-step "calibrate target weights, estimate speed" ECMs (`au_pac.mod:1737/1744/1751/2305/2350`); 3 of 6 (`pi_m_ne`, `pi_ih`-C3, `pi_x`) are AU-estimated and identify. These are the proof-of-concept that `dl` cointegration *can* work on AU price series.

**Verification / rollback:** per-block BK gate; each block independently revertible to `ll`. The `lambda_hyst` un-gating (`au_pac.mod:1334`) is the load-bearing change here (it currently gates off every transitory level/gap term from the trends) — re-enter hysteresis/forward-trend-anticipation *inside* the PAC via `growth=` rather than the external accumulator. Gate it behind a macro so it's revertible.

---

### PHASE 5 — STEADY STATE + CONSOLIDATION

**Objective.** Replace the analytic zero-gap SS with a genuine levels balanced-growth SS, and decide whether to retire the offline-paste monolith.

- **SS rewrite:** `au_pac.mod:2564-2862` (`steady_state_model`, all gaps=0, all `ln_*_star=0`) → a balanced-growth levels SS with trend levels growing at the three calibrated drivers `(1+tfp)^.25, (1+pop)^.25, (1+infl)^.25` (ECB-MC `ecb_mc_equations.txt:689,511,732`). **This is the AU-data-cointegration binding constraint the prior verdict flagged.** BACKWARD-STABILITY caveat: the I(1) accumulators (`nfa`, capital, price levels) pin the spectral radius at 1.0 by construction in *any* levels model, so this rewrite does not by itself change stability.
- **CD potential block (optional, ECB-MC `DE_T_YER`, `ecb_mc_equations.txt:680-685`):** promote `alpha_nm`/`sigma_ces` into a single trending potential level; capital accumulation in levels (`SKFR`/`SKHR`).
- **Decision: offline-paste vs native directives (D-2).** Default: KEEP offline-paste (Option A) — preserves jumpers + (now levels) SS, lowest footprint. Native directives only if auto-regen is wanted AND the architecture track (Phase 1) has made a native backward solver viable.

**Verification:** full-model `check_bk.m` + `diag_eig_mode.m` across REGIME 0/1/2; monetary IRF regression (the live baseline trough must be preserved within tolerance).

---

## 5. PER-BLOCK MIGRATION TABLE

| Block (host, line) | Current `ll` target | `dl` theory target (ECB-MC line) | Calibrated vs estimated | Trend-breaks needed | Identification risk | Priority |
|---|---|---|---|---|---|---|
| **Imports non-energy** `dln_m_ne` (`:2274`) | `β·iad + γ·s_gap`, β=1.50 wrong (`:1362`) | unit-elasticity on absorption `DE_WER` (`:822`) | **β=1 imposed**; γ + speed est | mining-boom slope; capex decontam (2.59×) | LEVEL unidentifiable (β AU=0.073) → **must calibrate** | **HIGH** (canonical case; cleanest win) |
| **Exports** `dln_x` (`:2220`) | `β·yhat_us + γ·s_gap` (`:2204`) | world-demand + RER `DE_OXTR` (`:832`) | β≈1 imposed; γ + speed est | 2009/2015 capacity ramps; SA-not-Trend | LEVEL unidentifiable (β AU≈0) → calibrate | **HIGH** |
| **Housing inv** `ln_ih_level` (`:1582`) | AR(1) `ih_hat` (`:1585`) | user-cost+Tobin-Q `DE_HH_OIHR` (`:773`) | output elast + UC comp calibrated; speed est (`b0_ih=0.60`) | GFC, COVID, post-2012 supply regime | speed OK; **price channel dead** (`b_ph_ih=0`) → breaks recover sign | **HIGH** (pilot; genuine departure) |
| **Business inv non-mining** `ln_ib_level_nm` (`:1631`) | **D1 CES user-cost FOC** `ib_hat` (`:1572`) | `DE_BU_OITR` CD K/Y over user cost (`:73`) | σ_nm/δ/CIT calibrated; speeds wp1044 (PAC rejects) | mining-boom (separate mining capex) | PAC REJECTS (β₃ t=−0.57) → **DONE** | DONE (reconcile dead `uc_k`) |
| **Consumption** `ln_c_level` (`:1549`) | AR(1) `c_hat` (`:1555`) | wealth+PIH `DE_HH_OCOR` (`:237`) | wealth weights + trend calibrated; speed est (`b0_c=0.23`) | GFC, COVID (present) | block estimates well (R²=0.82); PIH via `pv_yh` | **LOW** (hardening) |
| **Non-mining employment** `ln_n_level_nm` (`:1637`) | AR(1) `n_hat` (`:1597`) | trend-labour FOC `DE_OLNN` (`:510`) | LFP/NAIRU/WAP calibrated; speed est (`b0_n=0.48`) | WPI splice ~1997 | LEVEL DW=0.32 (no coint); MPL double-pinned | **LOW** (impose) |
| **Non-market VA price** `pQ_level_nm` (`:1613`) | AR(1) `piQ_hat` + **CES dual** (`:1613`) | unit-cost markup `DE_BU_OITD` (`:638`) | α, σ_nm calibrated; speed est (`b0_pQ=0.26`) | inflation-target 1993 | already theory (`γ_ulc=(1−α)σ`) | **NONE** (already `dl`-shaped) |
| **Deflators** `pi_c/pi_ib/pi_ih/pi_m_ne/pi_x` (`:2336/2340/2344/2308/2356`) | two-step level-ECM (`:1737`+) | markup-over-cost (`:636-643`) | weights calibrated; speed est | per-block | 3/6 AU-estimated & identify | **LOW** (already `dl`-style; opportunistic) |
| **PV jumpers** (`:2034/2066/2075/2134/2173`) | MCE forward leads | `var_expectation_model` from **insulated** companion (`:112,305`) | — | — | **THE instability locus** | **Phase 1 (architecture track)** |

---

## 6. DECISION REGISTER (human must decide)

| ID | Decision | Default recommendation | Gated on |
|---|---|---|---|
| **D-1** | End-state: pure-VAR `dl` vs **stable hybrid-`dl`** vs incremental | **Stable hybrid-`dl`** (ECB-MC's actual design; panel-unanimous against pure-VAR) | §3 |
| **D-2** | Abandon offline-paste monolith for native directives? | **NO** (keep Option A; native blocked by `simul_backward_model.m:41-42` + the 5 jumpers) | Phase 5 |
| **D-3** | `dd` (trend_component, auto) vs literal `dl` (explicit `kind=dl`) | **`dd`** (ECB-MC targets are I(1); auto-inferred; the docs' "`dl`" shorthand is imprecise per `hVectors.m`) | Phase 2A |
| **D-4** | Which blocks stay gap-form permanently | VA price (already theory); any block failing the Phase-2/3/4 reversion gate | per-phase |
| **D-5** | Backward-world anchor: forward Taylor (`alpha_i>1`) vs determinacy from calibrated real-rate/UIP cointegration | TBD by T0.2 result; gate behind a macro to protect live REGIME=1 | Phase 1 |
| **D-6** | Insulated belief VAR: estimate fresh AU reduced-form VAR vs frozen external companion vs ECB-BASE two-country satellite | estimate AU reduced-form VAR (FR-BDF E-SAT analogue), stationary companion | Phase 0/1 |
| **D-7** | Estimation philosophy: keep "AU-OLS-verbatim else wp1044" vs adopt ECB-MC panel-FGLS-prior→Bayesian (U6 F3) for thin AU samples | Adopt cross-source prior → Bayesian for the calibrated-target blocks | Phase 2+ |
| **D-8** | Paper claim: do NOT state "`dl` fixes the VAR blow-up"; state "insulated belief VAR + anchor fixes it; `dl` adopted for fidelity" | Adopt the honest framing (§2.4) | all |

---

## 7. PILOT-FIRST DISCIPLINE

Two pilots gate the live monolith, per the project's existing risk discipline:
1. **Phase 0 architecture pilot** (non-destructive, on `build_pv_var.m` + a param) — settles the *motivation* before any `dl` spend. If T0.1 confirms, the instability is solved cheaply and the `dl` migration de-risks to a pure fidelity exercise.
2. **Phase 2A synthetic-data `dl` pilot** (housing, on synthetic data via `trend_component_model`) — exactly the deferral the prior verdict mandated (`PAC_GAP_VS_GROWTH_DESIGN.md:124`). Exercises the full offline `dd`/`dl` h-vector regen + growth-neutrality pipeline before touching live AU data.

Only after both pilots pass does Phase 2B touch the live monolith, and then strictly block-by-block with a BK gate per block.

---

## 8. RISKS + MITIGATIONS

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| `dl` migration does NOT fix the VAR blow-up (panel-predicted) | **High** | Motivation collapses if conflated | Phase 0 settles it first; instability cured by the *separate* architecture track; honest paper framing (D-8) |
| AU levels won't cointegrate (DW=0.32, EG-ADF fails everywhere) | **High** | `dl` target is calibrated, not data-identified | Impose theory β + trend-breaks to clean residual + estimate only speed (the verified pattern); accept calibrated targets where data fails |
| A drifting `dl` level model (no error-correction) is *worse* than the clean reverting gap | Medium | Degrades the working baseline | Per-block reversion gate; block-level KILL CRITERION (revert to `ll`) |
| Over-fast calibrated speed creates an explosive root (b0_c=5 → `|eig|=3.62`) | Medium | New BK failure | Keep speeds in the realistic range; BK-gate every speed change |
| Offline trend-law ↔ monolith accumulator inconsistency corrupts the frozen growth-neutrality coefficient | Medium | Silent wrong h-vector | Hand-track provenance (known fragility); verify trend laws match before paste |
| Native-directive temptation forces flipping jumpers → pure-VAR (unstable) | Low | Reintroduces blow-up | D-2 default NO; `simul_backward_model.m:41-42` guard documented |
| Toolchain version drift (h-vectors won't reproduce) | Low | Non-reproducible literals | Pin Dynare 7.0-arm64 before any regen (check_bk.m path is correct; aux scripts already 7.0) |
| Renormalised (÷share) narrowing breaks BK | Low | No stabiliser fixes it | Additive-not-renormalised rule (project lesson); verify with `diag_eig_mode.m` |

---

## 9. KILL CRITERIA (when to abandon and keep hybrid-`ll`)

- **Architecture track (Phase 0/1):** if T0.1 (insulated belief VAR) does NOT collapse the −12%/−95% transient, the resonance is not where the panel localised it → STOP, re-diagnose; do not proceed to `dl` claiming an instability cure.
- **Migration track (Phase 2+):** if ≥3 of the 5 hosts fail the reversion gate (produce drifting, non-error-correcting levels worse than the current clean gaps), abandon the full migration; keep the converted data-forced trade blocks (Phase 3, which are strict improvements) and revert the behavioral hosts to `ll`. The fallback is **hybrid-`ll` + insulated-belief-VAR** — which already delivers the real win (a usable VAR regime) without the `dl` data battle.
- **Whole project:** if Phase 1 stabilises the VAR regime AND the AU data refuses cointegration on every behavioral block (Phase 2/4 all fail), the rational end-state is **hybrid-`ll` with an insulated belief VAR + repaired anchor** — i.e. take the architecture fix, keep the gaps, and record that `dl` is not feasible on AU data exactly as the 2026-06-01 verdict warned, now with the instability solved by its actual cure.

---

**Files this workplan touches (all absolute):** `/Users/davidstephan/Documents/AUSPAC/dynare/au_pac.mod` (hosts `:1549/1582/1613/1631/1637`; targets `:1555/1572/1585/1597/1530`; jumpers `:2034/2066/2075/2134/2173`; Taylor `:1711`; trends `:1915-1936/2045/2083/2102/2118`; `lambda_hyst` `:1334`; SS `:2564-2862`; REGIME/PVMODE `:3-33`); `/Users/davidstephan/Documents/AUSPAC/dynare/aux/build_pv_var.m` (`:11,54` — architecture-track locus); `/Users/davidstephan/Documents/AUSPAC/dynare/aux/aux_housing_inv.mod` (Phase-2 pilot); `/Users/davidstephan/Documents/AUSPAC/dynare/gen_var_irfs.m`, `check_bk.m`, `diag_eig_mode.m` (verification); `/Users/davidstephan/Documents/AUSPAC/data/pac_blocks/estimate_exports_trendbreaks.m:30-58`, `estimate_trade_ecm_refit.m:52` (trend-break machinery); `/Users/davidstephan/Documents/AUSPAC/.scratch_refs/ecb_mc_equations.txt` (`:73/237/510/773/822/832` targets; `:62/234/445/495/730/771` growth-neutrality; `:112/305` var_expectation_model); `/Users/davidstephan/Documents/AUSPAC/references/wp736.pdf` p.138 (FR-BDF VAR-stability proof), `ecb-mc.pdf` pp.13-15; `/Users/davidstephan/Documents/AUSPAC/archive/PAC_GAP_VS_GROWTH_DESIGN.md:117-126` (verdict being revisited).
---

## EXECUTION LOG (2026-06-06)

- **Phase 0 (falsification pilot) — DONE.** Faithful insulated belief VAR built + tested → does NOT cure
  the pure-VAR blow-up (insulation ≠ amputation; cause is the VAR present-value coefficient magnitude).
  Instability-cure motivation for `dl` is **killed**; `dl` proceeds on fidelity grounds only. Merged to
  main (`faa4bb9`). Details: `PHASE0_FALSIFICATION_RESULTS.md`.
- **Phase 3 imports — DONE.** Imposed theory unit demand elasticity `beta_m_ne 1.5→1.0`; re-estimated
  dynamics by 2-step EG on the unit-elasticity cointegration (`b0=0.062` t=−2.24 right-signed, `b1=0.232`;
  `gamma=−0.40` kept calibrated). BK `edim=5`/`max|eig|=1.08701`; monetary `yhat_au −0.064%→−0.039%`.
  Merged to main (`46c6d6f`). Provenance: `data/pac_blocks/estimate_trade_imports_dl.m`.
- **Phase 3 exports — PARTIAL + ⚠ WORKPLAN CORRECTION.** The per-block table assumed exports mirrored
  imports, but **AUSPAC exports are GAP-FORM**: the target keys off the foreign output *gap* `yhat_us`
  (a stationary AR(1)), so there is **no trending world-demand LEVEL to cointegrate to**. Confirmed no
  trading-partner GDP level exists in the repo data (`trade_price_data.mat`/`estimation_data.mat` carry
  only `yhat_us` and `x_vol`). So a FULL ECB-MC `dl` exports block (`DE_OXTR` ↔ trading-partner GDP) is
  **BLOCKED on a trading-partner GDP level series (data task)**. Mitigant already present: resource
  exports track the trending mining-capacity supply via `dln_x_res = eta_xm·dln_Q_m`. Applied the
  defensible **partial** step: imposed the theory unit foreign-demand elasticity `beta_x 1.2→1.0` (kept
  `gamma_x=0.4` calibrated — AU OLS +10.4 wrong-signed; speed `b0_x=0.363` already SA-identified). BK
  `edim=5`/`max|eig|=1.08701`; foreign-demand `dln_x +0.45%→+0.38%` (−16%, the unit-elasticity effect),
  `yhat_au +0.072%→+0.067%`.
- **Phase 3 exports FULL dl — investigated with US GDP (FRED GDPC1).** Built the genuine level cointegration
  (AU export volume ↔ US real GDP, unit elasticity imposed, 2-step EG + capacity trend; `estimate_trade_
  exports_dl.m`). **Unit elasticity CONFIRMED** (EC term `z(-1)` t=−2.02, right-signed) — `beta_x=1.0` is now
  data-confirmed, not merely imposed. **Finding:** the genuine LR cointegration speed `b0_x=0.051` (residual
  AR 0.93) is **too slow for the cyclical model** — it couples the export gap to a pre-existing near-unit-root
  mode (`stable|eig|=0.993`) and flips the monetary IRF wrong-signed (`yhat_au +0.24%@Q21`). So the model keeps
  the SA-identified cyclical reversion speed `b0_x=0.363` (calibrate the dynamics where the LR speed breaks the
  model). Net model change vs the partial step: **none** (params identical; comment/evidence only). Lesson for
  the migration: where the genuine cointegration is slow (residual AR≈0.9), the LR speed is unusable in the
  cyclical model and the dynamics must be calibrated — the theory *target* is the durable `dl` win, the *speed*
  often isn't. (Resource exports separately track trending mining capacity via `dln_x_res`.)
- **Phase 4 housing — DONE (D1-style structural target; full trending dl deferred).** Housing is a PAC block
  whose belief companion must be stationary, so the genuine *trending* desired-dwelling-stock target needs
  native `trend_component_model` + `growth=` and stays **deferred to a synthetic-data pilot** (PAC_GAP_VS_GROWTH
  §5). Did the feasible D1-style step: replaced the reduced-form AR(1) `ih_hat` with the FR-BDF flexible
  accelerator `ih_hat = ρ·ih_hat(-1) + (1−ρ)·(1.0·income − σ_h·(i_gap−pi_au_gap))`, σ_h=0.26 (AU-identified
  user-cost/income ratio), unit income elasticity (theory), real-rate user cost (`a_ih_i=−a_ih_pi`), dropped
  unemployment. AU structural estimation is wrong-signed (income `a_y=−0.81`, user-cost `a_uc=+0.21`) →
  theory-calibrated. **h_pac_ih REGENERATED** via the proven D1 offline pipeline (17 literals re-pasted).
  Tobin-Q kept in the host (adding to the target needs a belief-companion expansion — follow-up). BK
  `edim=5`/`max|eig|=1.08701`; monetary `yhat_au −0.039%` (unchanged, housing ~6% of GDP), `dln_ih −0.075%`
  (baseline −0.098%; structural target active), all right-signed. Gain is **fidelity** (theory-consistent
  target), not magnitude — and it lays the groundwork for the eventual trending-target pilot.

### Net so far (merged to main): imports (full dl, clean win) · exports (target confirmed via US GDP; LR speed too slow → stable speed kept) · housing (D1-style structural target). Cross-block lesson: the theory **target** is the durable, often data-confirmable `dl` win; the cointegration **speed** is frequently too slow on AU data (residual AR≈0.9) and must be calibrated. Deferred/remaining: housing trending-target pilot (native machinery), deflator ECMs (already dl-style), consumption/employment (low priority, already estimate well / impose).

---

## EXECUTION LOG — remaining-blocks plan (`NEXT_PROJECT_dl_remaining_blocks.md`), 2026-06-06

- **Tier-1 §2.1 deflators — VERIFIED already `dl`; no model change.** Audited all six deflator ECMs
  (`pi_m_ne`/`pi_m_e`/`pi_c`/`pi_ib`/`pi_ih`/`pi_x`) + the mining VA deflator `pi_Q_m`. Every `*_star_level`
  target is a theory/cost-share-weighted cointegration (not a reduced-form fit): `beta0_pm=0.44` (AU EG 0.43),
  `omega_pc=0.23` (FR-BDF eq79; AU 0.20✓), `omega_pib=0.72` (wp1044), `omega_pih=0.9626` (AU t=107),
  `beta0_pm_e=0.80` (oil cost share), `w_px_va=0.32` (AU 0.25/0.77); `pi_Q_m`=`dln_pcom` (price-taker identity).
  Every EC speed is right-signed under the AUSPAC `+(target−level)` convention (all `b_ECM_p*>0`); 3+ are
  AU-estimated & identify (`b_ECM_pm_ne` t=−2.3, `b_ECM_pc` t=9.6, plus `pih`/`px` borderline-but-right-signed),
  the rest theory/wp1044-calibrated. Conclusion exactly as the plan predicted: **deflators already `dl`;
  verified, no edit.** BK untouched.

- **Tier-1 §2.2 investment user-cost reconciliation — DONE (re-point; reporting-only, core IRFs bit-identical).**
  Two capital-FOC user-cost objects coexisted: the live D1 `rKB_hat`+`sigma_nm=0.545` (feeds the PAC target
  `ib_hat = yhat_nm − sigma_nm·rKB_hat`, `au_pac.mod:1646`), and a legacy `uc_k`/`sigma_ces=0.5366` chain driving
  the reported investment trend `dln_ib_star_bar` (`:2176`). **Re-pointed** the reported trend's user-cost growth
  term `−sigma_ces·Δuc_k → −sigma_nm·Δ(rKB_hat)` so the reported `ln_IB` trend uses the SAME objects as the live
  target (single source of truth). `uc_k`/`dln_uc_k` RETAINED unchanged (they still feed the live non-market VA
  price `pQ_level_nm`, `:1687`). Verified **reporting-only**: the chain `dln_ib_star_bar → {ln_IB_star→ln_IB,
  dln_ib_star→ib_gap}` feeds no behavioral equation (`ln_IB` only in the `stoch_simul` output; `ib_gap` only
  self-accumulates). Full 200q monetary-IRF diff: **only `ln_IB` moved** (max|Δ|=7.4e−2, intended); every core
  var bit-identical (`yhat_au −0.0386%` unchanged; largest non-`ln_IB` diff = `nfa_gdp` 4.6e−12, machine noise).
  Bonus fidelity fix: the old trend teleported on impact (−0.074%, because `uc_k` carries `wacc` which jumps with
  the policy rate); the re-pointed trend has impact −0.0004% = `dln_ib`'s impact, and reverts via the mean-zero
  `rKB_hat` gap (no spurious permanent investment-level shift). BK `edim=5`/`max|eig|=1.08701`/SS=0 (the crude
  `n_exp` count jittered 5→6 as a unit-circle reporting-accumulator mode crossed the 1+1e-9 threshold; `edim` and
  `max|eig|` — the authoritative signals — unchanged). Branch `dl-phase4-investment-reconcile`. Merged to main.

- **Tier-1 §2.4 employment — DONE (structural trend-labour-FOC target; h_pac_n_nm regen; impose unit elasticity).**
  Replaced the reduced-form AR(1) `n_hat` target (loaded on `yhat_nm, i_gap, pi_au_gap, u_gap, dln_pop_bar`) with
  the FR-BDF `DE_OLNN` trend-labour FOC: desired employment tracks **output (unit long-run elasticity) + the
  demographic trend** only. Level labour-FOC DW=0.32 (no cointegration) → **imposed**, not estimated:
  `a_n_y = (1−rho_n_aux)·1.0 = 0.257` (unit output elasticity; was 0.094 reduced-form), `a_n_pop=1.0` kept (unit
  demographic). The three reduced-form cyclical proxies dropped from the target (`a_n_i=a_n_pi=a_n_u=0`): they are
  not structural labour-FOC drivers, and `a_n_u·u_gap` was tautological since `u_gap=−ln_n_level` (`au_pac.mod:2102`).
  Labour hoarding (sub-unit short-run response) is carried by the slow EC speed `b0_n=0.4798` (t=12.8, KEPT) and the
  short-run `b5_n·yhat` term, NOT the target elasticity. **h_pac_n_nm REGENERATED** from `aux_employment_nm.mod`
  (18 literals re-pasted); regen consistency confirmed: `dln_pop_bar` loading + `n_hat` self-loading bit-identical
  (`a_n_pop`/`rho_n_aux` unchanged), `u_gap` loading → exactly 0 (no path into `n_hat`), `yhat_nm` scaled ~2.7×.
  BK `edim=5`/`max|eig|=1.08701→1.08704`/SS=0 (tiny eig rise = the stronger output→employment→`u_gap` link).
  Monetary `yhat_au −0.0386%→−0.0397%` (right-signed, small); employment feeds back broadly (`u_gap=−ln_n`) but
  every flow change <0.01pp — the predicted **fidelity, not magnitude** outcome. Imposing unit elasticity did NOT
  destabilise (the `u_gap` resonance concern was manageable; no fallback to the identified 0.366 needed). Branch
  `dl-phase4-employment`. Merged to main.

- **Tier-1 §2.3 consumption — DONE (ECB-BASE structural form; unit elasticity broke BK → calibrated fallback).**
  USER DECISION: "follow the approach of ECB-Base but maintain the ability to fall back if it explodes." Converted
  the reduced-form AR(1) `c_hat` to the ECB-MC `DE_HH_OCOR` / Ando-Modigliani PIH form: desired consumption tracks
  **permanent income** (`yh_ratio_hat`, the human-resources analogue) minus the **real user cost** (`i_gap−pi_au_gap`,
  made symmetric `a_c_i=−a_c_pi=−0.043`), keeping the tax/transfer disposable-income channel (`a_c_PAYG`, the
  `DE_HH_DIRT` analogue), and **dropping** the reduced-form current-income (`a_c_y`) and unemployment (`a_c_u`)
  proxies from the target. The ECB-Base **UNIT** permanent-income elasticity `(1−rho_c_aux)·1.0=0.419` **BROKE
  Blanchard-Kahn** (`edim 5→7`, decision rule unsolved) — `yh_ratio_hat` is a strongly-amplifying object (output
  gain ~1.71), so a unit loading creates an explosive ~1.7 consumption-output multiplier on the 55%-of-GDP block.
  **Fell back** (per the user mandate + the export-block lesson): kept the structural FORM but **calibrated** the
  income elasticity to the AU-identified `a_c_yh=0.10`. Result STABLE: BK `edim=5`/`max|eig|=1.08708`/SS=0; strong
  speed `b0_c=0.2307` (t=2.98) kept; `h_pac_c` regenerated (`c_hat`/`tau_PAYG`/`yh_ratio_hat` loadings bit-identical
  since those params unchanged). Monetary `yhat_au −0.0397%→−0.0370%` (shallower: dropping the current-income/u_gap
  proxies lowers the consumption multiplier; right-signed, all flow changes <0.01pp). The structural PIH transmission
  was already realised in the host (the `pv_r_lh_gap` real-rate jumper, t=−3.57); this hardens the **target** to the
  ECB-Base form. Branch `dl-phase4-consumption`. **Lesson:** the AU cyclical model cannot carry a unit
  consumption-permanent-income elasticity — the structural target is the durable win, the elasticity is calibrated.

- **Tier-2 §3.1 housing-trending — SYNTHETIC PILOT PASSED (Step 2A done); live wiring (2B–2D) scoped & decision-gated.**
  USER DECISION: proceed with the synthetic-first pilot. Built a minimal VECM (`dynare/scratch_pilot/pilot.mod`):
  `kstar` an I(1) random-walk-with-drift TREND (the desired-stock PAC target), `kbel` a belief EC cointegrated with
  it, host `k` error-corrects to `kstar`. Dynare 7.0 `trend_component_model` + `pac_model(growth=)` **works** and
  generated the growth-neutrality coefficient `pac_k_pac_growth_neutrality_correction = 0.018344` (finite ⇒
  `kind='dd'` auto-inferred, NOT the `ll` NaN) + the h-vector `h_pac_k_var_kstar_lag_1 = 0.7817`. The host expansion
  is `…EC + AR + Σh·states + growth_neutrality_correction*g_pop` — the forward-anticipation drift the stationary gap
  lacks. Syntax gotchas learned & documented (`PILOT_FINDINGS.md`): `pac_expectation(NAME)`; the host must NOT be in
  the `trend_component_model` eqtags; `targets`=I(1) random-walk trends, non-targets must be diff-form EC with each
  lagged level a separate additive term; the host needs ≥1 AR lag (`a2alpha` needs ≥2 PAC params).
  **LIVE-WIRING BARRIER (the genuine 1–2 session task):** the machinery is proven, but mapping it onto AUSPAC's
  deviation-form (all-stationary-gaps, analytic `SS=0`) architecture requires I(1) trend infrastructure (a
  population/permanent-income LEVEL trend — AUSPAC has only `dln_pop_bar`, a stationary growth GAP) that breaks the
  `SS=0` invariant and adds a unit root the BK gate must accommodate; it couples to the DEFERRED §4.1 levels-SS.
  Route A (offline-paste): add the `growth_neutrality_correction*dln_pop_bar` forward-anticipation term to the live
  host (capability within deviation form) then map the trend-state h-loadings — the de-risked continuation the pilot
  enables. **Decision-gated** for the user before committing to the architectural change.

- **Tier-2 §3.1 Route A — DONE (housing forward dwelling-stock anticipation, deviation-form-feasible).** USER DECISION:
  "attempt Route A." First built the offline housing `dd` trend_component_model (`aux/aux_housing_trend.mod`, LIVE
  housing AR structure b0_ih/b1_ih/b2_ih + discount) to extract the growth-neutrality coefficient → it came out
  **NEGATIVE** (`pac_iht_growth_neutrality=-0.0054`): the fast housing EC speed (b0_ih=0.4956) means the EC term does
  the catch-up, so the standalone residual correction flips sign and **cannot be grafted onto the `ll` PAC** (the `dd`
  growth-neutrality is a within-`dd` correction that works WITH the `dd` h-vector loading +0.71 on the trend LEVEL,
  which deviation form lacks). So the literal machinery-graft Route A is infeasible without the full `dd` conversion.
  **Delivered the §3.1 CAPABILITY instead via a theory-grounded FR-BDF demographic accelerator**: the desired dwelling
  stock trends with population (dwellings-per-capita ~ constant, `kappa_qh=0.95~1` validates VA ∝ dwelling capital),
  so housing-investment growth tracks desired-stock growth at UNIT pass-through ⇒ added `+ kappa_ih_pop*dln_pop_bar`
  (`kappa_ih_pop=1.0`) to the live host. Because `dln_pop_bar` is EXOGENOUS (`eps_pop_bar` only), this is **provably
  monetary-IRF-NEUTRAL** (full 200q diff: **0 of 91 `eps_i` IRFs moved**, all <1e-12) and BK-safe (edim=5,
  max|eig|=1.08708, SS=0 — all unchanged). Verified the NEW capability on a demographic shock (1 s.d. `eps_pop_bar`):
  `dln_ih +0.0499 @Q1` (~unit forward response, was 0 before — housing never responded to demographics), `ln_IH +0.092`,
  `ln_Q +0.36` (output grows with population) — the forward dwelling-stock anticipation the stationary gap target muted.
  Branch `dl-tier2-housing-trend-routeA`. **The full native trending target (`dd` h-vector + growth-neutrality) still
  needs the trend-level state ⇒ the deferred levels-SS (§4.1); Route A delivers the economic capability now.**

- **Phase 5 §4.1 levels-SS — ASSESSED & CLOSED as counterproductive (NOT a "deferred TODO" — a deliberate non-goal).**
  Inspected the `steady_state_model` (305 lines) + the ~30 I(1) accumulators. The model is a DELIBERATELY detrended
  gap form: every real growth rate is 0 at SS (`dln_y_star=dln_tfp=dln_k=dln_n=0`; only nominal trends run at
  inflation). A balanced-growth levels SS would set those nonzero, but then `ln_QN = ln_QN(-1) + dln_y_star` has NO
  FIXED POINT — incompatible with `stoch_simul` unless the ENTIRE model is rewritten into ratio/detrended form with
  Dynare's balanced-growth machinery. That is a full gap→levels rewrite that is **IRF-neutral** (the gap form already
  IS the correctly-detrended balanced-growth representation — the cyclical IRFs, the deliverable, are identical),
  high-risk, and exactly why the project chose gap-form and deferred this repeatedly. **Verdict: not worth doing**;
  genuine levels output (if ever needed) is a re-trending REPORTING layer, not a model rewrite. This closes the §4.1
  question with evidence (was "decision-gated/optional").

- **Phase 5 CONSOLIDATION — dl end-state VALIDATED & SIGNED OFF (the migration's definition-of-done).** Ran the full
  validation suite on consolidated `main`:
  1. **BK** SATISFIED, `edim=5`, `max|eig|=1.08708`, `SS=0`.
  2. **Q200 long-run neutrality** (`validate_wave1.m`): every real variable reverts to ≈0 by Q200 (`ln_Q −0.00003`,
     `yhat_au −0.00001`, `ln_N −0.00001`, `ln_IH −0.00009`, `pi_au −0.00000`) — the consumption/employment/housing
     target restructures introduced **NO permanent shift / hysteresis bug**.
  3. **Belief-VAR self-consistency** (`verify_pac_chi_pv.m`): all 5 PAC PV operators convergent (`chi·max|eig(Φ)|<1`:
     consumption 0.0094, employment 0.3406, housing 0.3085), operator mathematically exact (op-vs-geomsum ~1e-15),
     production h-vectors from `pac.print` (bit-identical). The dl target restructures kept every companion stationary.
  4. **All-shock IRF suite** regenerated (`regen_all_artifacts.m` / `extract_irf_numbers.m`) — sensible, no oscillation.

  **dl-MIGRATION COMPLETE.** End-state = STABLE HYBRID-`dl` (every behavioral target theory/structural; AU stability
  respected via calibrated elasticities where unit destabilises; monetary transmission preserved & slightly damped by
  the firmer attractors; housing has forward dwelling-stock anticipation). The genuine remaining frontier (full native
  trending PAC) is gated on a levels-SS that is itself a deliberate non-goal — so the migration is done.
