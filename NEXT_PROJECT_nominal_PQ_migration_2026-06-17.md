# NEXT PROJECT — Migrate AUSPAC off FIXED SHARES → FR-BDF/ECB-MC NOMINAL P×Q architecture

**One-liner:** stop aggregating GDP as a fixed-weight sum of real volumes and instead build **nominal aggregates as
deflator × volume** (`nominal = P·Q`), so expenditure/trade/VA **nominal shares are endogenous ratios** and a *permanent*
relative-price / terms-of-trade shift permanently re-weights the composition — the FR-BDF / ECB-MC accounting.

**Status:** SCOPING (consolidated). The definitive synthesis of the existing in-repo plans
(`ECBMC_REARCH_SKETCH`, `ECB_BASE_ALIGNMENT_ROADMAP`, `NEXT_STEP_dd_gateway`, `DEDRIFT_LEVELS_REPRESENTATION_SCOPE`,
`AUDIT_LEVELS_VS_GAPS`, `ECBMC_REBUILD_PLAN`) into one P×Q-nominal roadmap. Verified against `references/wp736.pdf`
(FR-BDF), `references/ecb-mc.pdf`/`ecb-base.pdf`, and a full code map of `dynare/au_pac.mod`.
**Effort:** LARGE & multi-session, PHASED with decision gates. Not a single change.

**PROGRESS:** ✅ **P0a DONE** (2026-06-17, branch `nominal-pq-p0`, `e83f861`) — nominal P·Q reporting overlay for VA + trade
share deviations; bit-identical; commodity boom raises the mining VA nominal share +2.6pp (endogenous reweighting now
visible). ✅ **dd-gateway DONE → PASS** (§7): non-uniform trends are BK-feasible for REGIME=0, the W9 `theta_nfa` stock-EC
cured the old external-I(2) showstopper, so **Phase 3 is feasible for REGIME=0** (path-B not needed; binding constraint is
now `rho_ynm`/SFC/regen). ✅ **P0b DONE** (`9cb2cbf`) — expenditure-side shares (commodity→exports+2.2pp/consumption−1.8pp;
govt→govt+0.5pp); bit-identical. ✅ **Phase 1 DONE** (`7c03f42`) — orthogonal permanent-ToT shock. ✅ **Phase 2 DONE** (`58c0205`) — Divisia GDP deflator +
**the core finding**: endogenous-share reweighting is intrinsically **second-order**, so it's bit-identical at the
production order=1 and the model isn't order-2-ready ⇒ live shares require a NONLINEAR DETERMINISTIC solve (the
FR-BDF/ECB-MC route — NOT "order≥2 perturbation", corrected 2026-06-17). ✅ **Phase-2(b) EXECUTED & VERIFIED**
(`dynare/solve_backward_nl.m`, 2026-06-17): a backward Newton recursion on the generated `dynamic_resid` (= ECB-MC's
"Dynare routines for backward models" / FR-BDF perfect foresight) ACTIVATES the committed Divisia `piQ` — endogenous nominal
shares are now LIVE in the dynamics. Proven airtight: SS exact fixed point (2e-16), purely backward (lead-Jac=0), the gap is
**provably the reweighting alone** (linearity audit — the model's ONLY nonlinear equation is `piQ`, differing in exactly the 4
sector-deflator columns) and **genuinely 2nd-order** (gap∝impulse²: ×10 impulse → ×100 gap). Magnitude is small & nominal:
`piQ` +0.035pp on a 10% permanent ToT (~3.5% of the fixed-weight peak), present on deflators/CPI/beliefs, negligible on real
output (`yhat_au` ~1e-5) — the FR-BDF/ECB-MC current-weighted-deflator effect, confirming the order-1 production ceiling
loses very little. PRODUCTION BIT-IDENTICAL (a new read-only driver; no equation change to `au_pac.mod`). ✅ **Phase 3 SUBSTANTIVELY DONE** — the realized gap is **already a residual** (`yhat_au = ln_Q − ln_QN`,
the F2 flip); the only remnant is the **belief proxy** `yhat_nm` (under-persists ~2× vs realized), whose fix is a
multi-session `h_pac` belief-regen of a documented seam (live-SFC is data-rejected). **No further risky re-arch is needed
or warranted.** **NET:** the migration is at its honest first-order ceiling — Layer 1 (faithful nominal overlay + permanent-
ToT) is complete and the realized model is already ECB-MC gap-as-residual; making shares *live in the dynamics* is the
order≥2/nonlinear decision (Phase-2 fork). Remaining low-pri: P0c (per-leg export deflators), belief-regen refinement.

---

## 0. The decision in one paragraph
"More correct FR-BDF/ECB-MC" splits into **two layers**: **Layer 1 — nominal P·Q aggregation** (build the nominal side;
shares become endogenous *nominal* ratios; LIGHTER, largely bit-identical, can land incrementally) and **Layer 2 —
gap-as-residual re-architecture** (replace AUSPAC's behavioural damped gap `yhat_nm` with `gap = GDP − potential` as a
*residual*, components error-correcting in *levels*; HEAVIER, structural, BK-risky, gated). **Do NOT add CES/CET demand
substitution** — verified that FR-BDF and ECB-MC both use fixed-IO/Cobb-Douglas demand, so their endogenous shares are a
*nominal/accounting* effect, not real reallocation; adding CES would *exceed* fidelity. **Recommendation:** execute Layer 1
fully (Phases 0–2) — it delivers the user's actual ask (shares move with relative prices; permanent ToT re-weights
composition) at modest risk; treat Layer 2 (Phase 3) as a separate, gated, high-value structural project.

---

## 1. What "endogenous shares" means here (precise, scope-bounding)
- **Verified (substitution boundary):** neither FR-BDF nor ECB-MC reallocates *real* quantity shares via price-elastic
  CES/CET. FR-BDF CES is **supply-side only** (wp736 p.10/p.31, σ=0.53 on K/L); demand is fixed-IO (consumption =
  permanent-income PAC, investment = SS I/Y ratio, imports = import-content-weighted sum). ECB-MC production is
  Cobb-Douglas; demand components error-correct to permanent-income / user-cost / world-demand targets — **no CES nest**.
- **Therefore** "endogenous shares" = `share_i(t) = P_i(t)·Q_i(t) / Σ_j P_j(t)·Q_j(t)` moving when *deflators* move. A
  permanent ToT shift moves the **nominal** shares (and, in the medium run, real volumes via the existing demand
  elasticities/targets) — but **real long-run shares stay pinned** by the structural targets, exactly as in the references.
- **Do NOT** build CES/CET demand aggregators. The gain is the nominal side + permanent-price infrastructure + (Layer 2)
  the gap inversion.

---

## 2. Target architecture (ECB-MC primary — AUSPAC is its replication; FR-BDF corroborating)
- **Component P·Q identities** (ECB-MC, e.g. `DE_HH_CON = DE_HH_COR × DE_HH_COD` = real volume × consumption deflator;
  likewise investment `DE_BU_ITN`, housing, exports `DE_XTN`, imports `DE_MTN`).
- **Nominal GDP** = `Σ (P_i·Q_i)` − imports + inventories (inventory as residual closure).
- **Nominal shares** `= nominal_i / nominal_GDP` — *not* parameters; shift whenever any deflator moves.
- **Real GDP** = fixed-weight **Divisia** of error-correcting real components (real shares pinned to targets — this is the
  part AUSPAC already does via the F2 bottom-up build).
- **Output gap** = `100·(ln Y_real − ln Y_potential)` as a **residual identity** (NOT a behavioural AR) — stationarity
  inherited from mean-reverting error-corrected components.
- **Deflators** = cointegrated ECMs to long-run targets = weighted averages of domestic VA price + import/commodity prices
  + FX (FR-BDF's 8-deflator system, wp736 §4.7 pp.75–83). A *permanent* import/commodity-price shift moves the deflator
  target → moves the nominal share durably (wp736 §2.6; FR-BDF-update pp.8–11).

---

## 3. Current AUSPAC state (what's already done vs the gaps)
**Already done (this migration builds on it — do NOT redo):**
- Bottom-up GDP (F2 flip): `ln_Q`/`ln_QN_recon` = 5-way VA sum (~:1990); expenditure side `yhat_dom`/`ln_Q_E` (~:2478/:2495). ✓
- Level-EC PAC demand components (C/IH/IB/M/N), exogenous potential, backward-VAR — the ECB-MC primitives. ✓
- Deflator system **~85% ready**: 11 deflators (`pi_c, pi_ib, pi_ih, pi_g, pi_x, pi_m_ne, pi_m_e, pi_Q_m, pi_Q_dw, pi_w,
  pi_w_nmk`) + level accumulators (`p_C_level, p_M_ne_level, p_M_e_level, p_X_level, pQ_level, pcm_aud_level, e_level`). ✓
- ll→dd **trend/de-drift machinery** (Phases 0–3, bit-identical): `log_trend_var`/`log_deflator` LT_* (~:1546–1570),
  per-component `g_*`/`g_*_comp` de-drift, `dd-GATEWAY` intercepts. ✓
- **`eps_e_perm`** (permanent nominal-FX innovation on `e_level`, ~:3417) — the ONE existing *permanent-price-level*
  template to generalise. ✓
- 3-leg export split (mining/rural/other) just landed (`export-3way-split`) — these legs are prime candidates for nominal
  P·Q treatment.

**The gaps (what blocks P·Q endogenous shares):**
1. **No nominal P·Q aggregates / no nominal GDP.** Deflators exist but are never multiplied by volumes to form nominal
   values or shares (they only feed CPI/relative-price gaps).
2. **Deflators are stationary-around-anchor** (revert to `pibar_au`/trend after a shock) → can't express a *permanent*
   relative-price shift. Only `eps_e_perm` (FX) carries a permanent component today.
3. **Gap-as-primitive, not gap-as-residual.** `yhat_nm = rho_ynm·yhat_nm(-1) + (yhat_dom − …)` with **`rho_ynm=0.30`** is a
   *behavioural damped accumulator*; it is **load-bearing for stability** (raising it to 1.0 → `max|eig|=1.0146`, commodity
   IRF → −275%). ECB-MC's gap is a stationary residual; matching it needs the Layer-2 inversion, not a parameter tweak.
4. **No live SFC closure.** A true nominal-GDP identity needs the external block live; currently NFA is report-only
   (`kappa_nfa=0`) because `nfa_gdp` drifts I(1) under shocks. Only the housing-wealth→C leg is wired live.
5. **Belief-VAR (`h_pac_*`) estimated on FIXED-weight gaps** → endogenising weights invalidates the companion literals →
   regeneration needed for any weight that enters a PAC target.

---

## 4. The migration — phased (with bit-identity / IRF-moving / structural tags)

### Phase 0 — Nominal P·Q **reporting overlay** — ✅ **DONE** (P0a VA+trade `e83f861`, P0b expenditure `9cb2cbf`), branch `nominal-pq-p0`
**Built** 8 leaf reporting vars = endogenous nominal **share DEVIATIONS** (pp) for the 5 VA sectors
(`share_Qm_nom/Qnm/Qnmk/Qdw/Qag`) + exports/imports (`share_x_nom/share_m_nom`) + a VA-sum closure check
(`share_VA_sum_nom`). Form (NOT the naive `exp` ratio originally sketched — a linear model can't carry that): each
share-dev `= 100·w_i·(vol_i − ln_Q) + w_i·(price_i − pQ_level)` using existing detrended volume levels (`ln_Q_m`,
`ln_QN_nm`, `ln_Q_nmk`, `ln_Q_dw`, `ln_Q_ag`, `ln_x_level`, `ln_m_level`) and price levels (`p_Qm_level`, `pQ_level_nm`,
`p_Qg_level`, `p_Qdw_level`, `p_X_level`, `p_M_ne/e_level`, `pQ_level`). Feeds nothing live → **all live IRFs bit-identical**.
**★ UNITS LESSON (the two-class trap, must carry into every later phase):** volume levels are FRACTION-class (log → ×100
to pp); price levels are PERCENT-class (accumulate percent inflation → already pp, ×1). A first cut that ×100'd both gave
an absurd +127pp share — the correct combine is `100·w·(vol diff) + w·(price diff)`.
**Result (REGIME=0, +10% commodity):** mining VA nominal share **+1.27pp@Q1 → +2.62pp@Q40 (RISES** — the deflator lifts
on impact, then mining capacity builds); non-mining −1.8pp, non-market −0.4pp, dwellings −0.25pp, ag −0.07pp; exports
**+1.9pp**, imports −0.5pp; VA-sum ≈ +0.05pp (≈0, the documented `yhat_nm_resid+iv_gap` + `w_pq`-vs-`w_qn` wedge).
3-regime BK PASS, bit-identical (VAR −0.2617%, HYBRID −0.2987%/1.086957, MCE 2.548486).
**★ Linearised-share interpretation (carry forward):** in a first-order model the aggregator weights ARE the SS shares, so
these report the **first-order share MOVEMENT**; large *permanent* reweighting needs the nonlinear-levels build (later phases).

**P0b — ✅ DONE** (commit `9cb2cbf`): expenditure-side nominal share-devs `share_c/ib/ih/g/ig_nom` + closure check
`share_E_sum_nom`. **Found** `p_IB_level`/`p_IH_level` ALREADY exist (def `:1781`/`:1788`, used in the deflator ECM
targets) — reused them (a first cut re-declared them → 342-vs-340 eq/var imbalance; fixed); govt uses `p_Qg_level`. Result
(REGIME=0): commodity +10% → exports +2.19pp, consumption −1.78pp, govt −0.61pp; govt shock → govt-consumption +0.46pp.
`share_E_sum_nom` ≈ −0.5pp under commodity = the GDP-E−GDP-P `sd_gap` discrepancy (≈0 under govt). 3-regime BK PASS,
bit-identical.
**P0c (REMAINING):** (i) per-leg export deflators `p_x_min/ag/oth` (mining ≈ `pi_Q_m`/commodity, other ≈ `pi_x`, rural ≈
rural-price proxy) — needs the `export-3way-split` branch merged; (ii) a dedicated `p_Qag_level` (P0a/b use `pQ_level_nm`
as the ag proxy). Both bit-identical reporting; low priority — the core endogenous-share demonstration (VA + trade +
expenditure) is complete.

### Phase 1 — Permanent relative-price infrastructure — ✅ **DONE** (commit `7c03f42`)
**★ KEY FINDING (reframed the phase):** the permanent price-*level* infrastructure was **largely ALREADY present** —
`p_oil_usd_level = p_oil_usd_level(-1) + dln_pcom` is I(1) (a transitory `eps_pcom` growth shock *permanently re-levels* it)
and feeds the export deflator target `p_X_star_level = w_px_va·pQ_level_nm + (1−w_px_va)·p_oil_aud_level`. That's why P0a's
commodity nominal-share IRFs did **not** revert. The plan's "deflators revert" premise was about inflation *rates*, not the
price *levels*. **So Phase 1's genuine addition is the ORTHOGONAL permanent shock** that separates a permanent ToT
*re-leveling* from the transitory cycle (`eps_pcom` drives both today).
**Built (minimal — 1 new shock, NO new state):** `eps_tot_perm` feeds the two PRICE channels — `p_oil_usd_level` (`+eps_tot_perm`
→ export & energy-import deflator targets) and `pi_Q_m` (in the contemp commodity pass-through → mining VA deflator) — but
**NOT `pcom_gap`** (the real mining-capacity cycle), so it is real-neutral by construction. `stderr 0.50` (percent class,
calibration placeholder); added to the `Commodity/mining` shock group.
**Result (REGIME=0, ~10% permanent ToT):** `pcom_gap` = 0 (real cycle untouched); `yhat_au` reverts to ~0 (real-neutral);
`pi_au` a transient +0.005 blip then RE-ANCHORS to 0 (no permanent inflation); export price level **+5.5→+6.8% permanent**;
nominal shares shift **PERMANENTLY** — mining VA **+1.63pp**, exports **+1.24pp**, non-mining **−1.07pp** (flat tail).
**Gates:** 3-regime BK PASS, **bit-identical** for all existing shocks (`eps_tot_perm` orthogonal); `check_moments`
observables undistorted (yhat_au 1.94, pi_au 1.08, s_gap 4.31). SS-neutral. This is the FR-BDF/ECB-MC permanent-relative-
price mechanism: a durable ToT improvement permanently re-weights the nominal composition toward resources/exports while
leaving real output and trend inflation unchanged.

### Phase 2 — Layer-1 GO-LIVE (Divisia GDP deflator) — ✅ **DONE** (commit `58c0205`) + ★ **DECISIVE ORDER-1 CEILING FINDING**
Wired the GDP-deflator inflation `piQ` (which feeds the component deflators, CPI and the belief VAR) as a
**current-nominal-share-weighted Divisia** index: `piQ += (1/100)·Σ share_Qi_nom(-1)·Δp_Qi_level` — the FR-BDF/ECB-MC
current-weighted deflator (lagged share-weights, per the contemporaneous-loop guard).
**★ THE CORE FINDING of the whole migration:** the reweighting correction is a **product of two SS-zero deviations**
(share-dev × sector inflation) → its first derivative at the SS is identically 0 → **exactly 0 at order=1, live only at
order≥2**. So *in a first-order model endogenous nominal shares cannot move the dynamics — the reweighting is intrinsically
second-order.* (This is precisely why FR-BDF is solved nonlinearly in levels.) Empirically: all 3 gates **bit-identical** at
order=1 (VAR −0.2617%, HYBRID −0.2987%/1.086957, MCE 2.548486); a programmatic **order=2 solve does NOT run** on this
model as-is (Dynare `hessian_eq_zero` — the large trend-machinery model isn't set up for 2nd-order perturbation).
**⇒ FORK for live endogenous shares (a SOLVER decision, not a further equation):** (a) keep `stoch_simul(order=1)` → shares
are a faithful **reporting overlay** (P0a/b/P1, done) + the Divisia deflator is the committed **activation hook** (inert at
order=1); (b) ★ **solve via a NONLINEAR DETERMINISTIC solver** — Dynare's backward-recursive solve / `perfect_foresight_solver`
/ extended-path — which evaluates the EXACT equations each period so `nominal = P·Q` holds exactly and the shares move
endogenously. **This is the route the reference models actually use** (verified 2026-06-17 from source): FR-BDF is "a
non-linear model" solved under perfect foresight (wp736 p.117); ECB-MC simulates with **"Dynare solution routines for
backward-looking models"** (WP3119 p.14); ECB-(RE)BASE uses "backward models … or perfect-foresight solvers or extended-path"
(its "nonlinear structure … does not permit closed-form solutions"). NONE is a first-order stochastic perturbation.
**CORRECTION:** my earlier framing said "order≥2 perturbation" — that was wrong (and is why an `order=2` stoch_simul errored
and was a dead end). The correct, achievable, reference-aligned route is the nonlinear DETERMINISTIC solve, and **AUSPAC's
production `REGIME=0` is a purely backward model — exactly the setup ECB-MC solves with the Dynare backward routines** — so a
perfect-foresight / backward `simul` driver (no equation change) is the natural way to activate the committed Divisia `piQ`
and the P×Q identities. The committed Divisia `piQ` is bit-identical under order=1 and activates under (b).

**★★ OPTION (b) NOW EXECUTED & VERIFIED — `dynare/solve_backward_nl.m` (2026-06-17).** Rather than fight Dynare's
`perfect_foresight_solver`/`trend_var` incompatibility (the §5 "deep technical risk"), the driver does the exact nonlinear
deterministic backward solve directly: a per-period **Newton recursion on the GENERATED `dynamic_resid`/`dynamic_g1`** (which
Dynare has already STATIONARIZED symbolically, so `log_trend_var`/`log_deflator` are handled — the trend risk evaporates).
REGIME=0 is purely backward, so at each `t` it solves `dynamic_resid([y₋₁; yₜ; ys], xₜ) = 0` for `yₜ` — evaluating the EXACT
nonlinear equations, including the Divisia `piQ` product `(1/100)·Σ share(-1)·Δp` that is identically 0 at order=1. This **is**
ECB-MC's "Dynare routines for backward-looking models" / FR-BDF perfect foresight.
**Verification chain (airtight):** (1) `max|resid@SS| = 2.2e-16` — SS is an exact fixed point; (2) `max|lead-block Jac| = 0` —
purely backward, recursion valid; (3) **linearity audit** — perturbing the lag-shares+deflators changes EXACTLY ONE Jacobian
row (the `piQ` equation), differing in EXACTLY the 4 sector-deflator columns (`p_Qm_level`/`p_Qdw_level`/`pQ_level_nm`/
`p_Qg_level`, lag+contemp) ⇒ the model's ONLY nonlinearity is the `piQ` reweighting, so the order=1 linear path EQUALS the
reweighting-knocked-out model, making `gap = nl−lin` provably the reweighting effect ALONE; (4) **quadratic scaling** —
`gap10/gap1 = 99.8–100.0` for every variable ⇒ genuinely 2nd-order (gap ∝ impulse²), not numerical noise.
**Result (gap = the live endogenous-share reweighting), three shocks:**
| shock (impulse) | `piQ` lin / gap | `pi_au` gap | `yhat_au` gap | `share_Qnm` gap |
|---|---|---|---|---|
| `eps_tot_perm` (10% perm ToT) | 1.432 / **+0.0347** | +1.4e-4 | −1.3e-5 | −1.2e-3 |
| `eps_pcom` (commodity cycle) | 0.430 / +8.1e-3 | +5.4e-5 | +5.1e-6 | −4.5e-4 |
| `eps_i` (100bp monetary) | −0.021 / −3.3e-5 | −5.1e-7 | −5.5e-8 | +4.9e-6 |
The live reweighting concentrates in the **GDP deflator** (`piQ`, +0.035pp on the headline 10% permanent ToT — the
current-weighted index runs hotter because mining's elevated nominal share gets more weight on its own positive inflation),
flows into the component deflators/CPI/beliefs, and is **negligible on real output** — exactly the FR-BDF/ECB-MC
nominal/accounting character (their endogenous shares are NOT real CES reallocation). **PRODUCTION BIT-IDENTICAL** — a new
read-only diagnostic; `au_pac.mod` is untouched, so `stoch_simul(order=1)` REGIME=0 is unchanged.
**⇒ The Phase-2 fork is resolved: option (b) is reachable, implemented, reference-aligned, and quantifies the order-1
ceiling — the reweighting is real but second-order-small, so production loses very little by carrying shares as the
P0a/b/P1 reporting overlay. `solve_backward_nl.m` is the activation path whenever the live-in-dynamics shares are wanted
(e.g. nonlinear scenario analysis of a large permanent ToT swing).**

### Phase 3 — Layer-2 STRUCTURAL: gap-as-residual — ✅ **SUBSTANTIVELY ALREADY DONE** (investigated 2026-06-17)
**★ FINDING: the realized gap-as-residual is ALREADY in the model.** `yhat_au = ln_Q − ln_QN` (line 1736 — the F2-flip
residual identity) and the realized non-mining gap is `yhat_nm_resid` (line 2595, also a residual). So the ECB-MC
"gap-as-residual" inversion for the **live dynamics** was achieved by the earlier F2 flip — there is NO damped-accumulator
in the realized economy to replace, and **no risky re-architecture is needed**. The `rho_ynm=0.30` accumulator `yhat_nm`
is explicitly a **BELIEF-ONLY proxy** (comment line 1744) that the backward-VAR `h_pac` PAC expectations read.
**The one remaining piece = the belief seam, now QUANTIFIED:** the belief proxy `yhat_nm` UNDER-PERSISTS vs the realized
gap by ~2× — under a 100bp monetary shock, `yhat_nm` troughs −0.11%@Q4 while the realized `yhat_nm_resid`(=`yhat_au`)
troughs −0.24%@Q8 (deeper, later). Closing it = re-point the `h_pac` expectations from `yhat_nm` to `yhat_nm_resid` +
**regenerate the `h_pac` belief-VAR literals** (`build_pv_var`) — a **multi-session regen pipeline** (the flagged
prerequisite), material but a refinement of a *documented semi-structural seam*, NOT a structural necessity.
**Other prerequisites resolved:** dd-gateway ✅ PASSED (external accumulator no longer binding — `theta_nfa` cured the I(2)).
Live SFC closure (`kappa_nfa>0`, NFA→consumption) is **DATA-REJECTED** (the C3 channel; the I(2) BK-blocker is cured but the
behavioural channel itself is rejected) → not a Phase-3 lever.
**⇒ Phase 3 verdict:** the substantive structural content is in place; the residual work is the belief-regen refinement
(quantified ~2× seam, multi-session, do when the regen pipeline is run) — there is no further risky real-side re-arch to do.

---

## 5. Load-bearing constraints (a change that ignores these WILL break the model)
- **Closure `Σ wᵢ·mᵢ ≈ w_qn_nm`** (~:1233 comment-trap; currently 0.5948 vs 0.5830, +0.012 immaterial). If the I-O VA-content
  `mᵢ` become endogenous, this must be re-pinned simultaneously or `yhat_nm_resid` acquires a permanent (non-stationary)
  drift → GDP-P≠GDP-E. Build an auto-re-pin (rescale `mᵢ` to realised nominal non-mining-market VA share).
- **`rho_ynm=0.30` stability wall.** It is the cure for the demand-accumulator blow-up; it cannot simply be removed — only
  the Phase-3 levels-residual re-architecture makes the gap stationary *without* it.
- **Potential-output identity `ln_QN_recon = ln_QN`** (~:1990/2003) + the `g_qnm` offset (~:1338) assume FIXED VA weights;
  a time-varying `w_qn_*(t)` breaks `dln_y_star ≡ g_y` unless the offset + Dynare `log_trend_var` detrending are made
  consistent (Dynare's detrending filter assumes deterministic fixed trends — a deep technical risk).
- **Belief-VAR regen:** any endogenised weight that enters a PAC target invalidates the frozen `h_pac_*` literals.
- **Fixed-weight algebraic identities** that silently break under endogenisation: govt VA dual-entry (`w_qn_nmk·θ_g_nmk =
  w_nm_g·w_g`, ~:1355), the mining-capex carve (`w_ib_m=0.21`, monetary-bit-identity), employment shares (`share_n_*`),
  non-farm/farm carves. Add comment-traps at each (the agents listed the exact lines).
- **Policy-rule timing:** keep `w_qn_*(-1)` lagged in the Taylor/Phillips inputs to avoid within-quarter feedback loops.

---

## 6. Scope boundary — what NOT to do
- **No CES/CET demand substitution** (exceeds FR-BDF/ECB-MC fidelity; they're fixed-IO/Cobb-Douglas).
- **No ad-hoc one-at-a-time share endogenisation** — the coupling points (closure, potential identity, employment carves,
  capex strip, govt dual-entry) are co-dependent; tuning one breaks others.
- **Don't raise `rho_ynm`** to "restore ECB-MC" — it's catastrophic without the full levels-residual re-arch.
- **Don't chase a single-aggregate ECB-MC GDP** — AUSPAC is correctly a 4-sector F2-hybrid (market Divisia + 3 supply-driven
  gaps: mining/dwellings/non-market) because ~⅓ of AU GDP is genuinely supply-driven, not demand-allocated. The fixed
  *supply*-sector shares are an honest AU feature, not a bug; the P·Q reform applies cleanest to the **market** ~67%.

---

## 7. Sequencing, effort, and the decision gate
| Phase | What | Risk | Effort | Gate |
|---|---|---|---|---|
| **0a** | ✅ **DONE** (`e83f861`) Nominal P·Q overlay — VA + trade share-devs | bit-identical | done | PASS: VA-sum≈0; commodity raises mining share +2.6pp; live IRFs bit-identical |
| **0b** | ✅ **DONE** (`9cb2cbf`) Expenditure shares `share_c/ib/ih/g/ig` (reused existing `p_IB/IH_level`) | bit-identical | done | PASS: commodity→exports+2.2pp/consumption−1.8pp; govt→govt+0.5pp; sum≈sd_gap; bit-identical |
| **0c** | Per-leg export deflators (`p_x_min/ag/oth`, needs export-split merge) + `p_Qag_level` | bit-identical | ~½ session | reporting; low priority |
| **1** | ✅ **DONE** (`7c03f42`) Permanent ToT shock `eps_tot_perm` (orthogonal) | bit-identical for existing shocks | done | PASS: perm shock → mining +1.63pp/exports +1.24pp PERMANENT, real gap & infl neutral; 3-regime BK bit-identical |
| **2** | ✅ **DONE** (`58c0205`) Divisia GDP deflator + order-1 ceiling finding; ✅ **(b) EXECUTED** (`solve_backward_nl.m`) nonlinear backward solve | bit-identical@order1 (driver read-only) | done | PASS bit-identical; option-(b) nonlinear backward solve ACTIVATES live shares — verified airtight (linearity audit: only nonlinear eq = `piQ`; gap∝impulse²); effect small & nominal (`piQ` +0.035pp/10% ToT, real output ~1e-5) |
| **3** | ✅ **SUBSTANTIVELY DONE** — realized gap already a residual (F2 flip); remaining = belief-regen refinement (~2× seam, quantified) + (SFC data-rejected) | — | belief regen = multi-session | realized gap-as-residual confirmed; no risky re-arch needed |

**FIRST ACTION:** ✅ **dd-gateway test DONE (2026-06-17) → PASS** (`NEXT_STEP_dd_gateway_2026-06-15.md`). Finding: the
production model ALREADY carries the full non-uniform trend structure the test proposed (`g_x=g_world=1.06`, `g_m=1.351`,
`g_qm=1.06` vs `g_y=0.75`) and is BK-feasible under REGIME=0: `max|eig(T)|=1.000000` (zero explosive modes); the external
accumulators `nfa_gdp`/`tb_gap`/`ca_gap` all REVERT (the **W9 `theta_nfa=0.05` stock-EC cured the old I(2) showstopper** —
this is what changed since the test was written); all gap-targets revert (NONMON PASS). The only non-reversion
(`ln_x_level`/`ln_m_level` under `eps_wdr`) is the CORRECT bounded permanent-level response to a permanent world-demand
shock (cointegrated I(1), flat tail), not I(2) explosion; `yhat_au` still closes.
**⇒ Fork resolves to "REOPEN-DL":** genuine non-uniform `dd` trending is reachable for production REGIME=0. **Path-B
(`nfa_gdp` re-architecture) is NOT required.** So **Phase 3 (the gap-as-residual flip) is ON THE TABLE for REGIME=0** — its
binding constraints are now the `rho_ynm` gap re-architecture + belief regen + live SFC, NOT the external accumulator.
CAVEAT: the non-uniform trends are carried via Dynare `log_trend_var` DETRENDING (bit-identical) → the trend does not yet
FEED BACK into composition; making it feed back (live nominal reweighting) is precisely Phases 1–3 of this plan, where the
real `rho_ynm`/regen BK question for the structural flip lives.

**Phases 0–2 are worth doing regardless** and deliver the user's stated goal (endogenous nominal shares + permanent-ToT
re-weighting) in the accounting sense the reference models actually use.

---

## 8. Consolidation map (this doc subsumes / sequences the prior plans)
- `AUDIT_LEVELS_VS_GAPS` / `ECBMC_vs_AUSPAC_gap_architecture` → §1, §3, §5 (the 62/38 levels-gaps diagnosis; `rho_ynm` wall).
- `ECBMC_REARCH_SKETCH` / `ECBMC_REBUILD_PLAN` → §2, §4 Phase 3 (the 5-phase flip; most primitives DONE; gap-residual = Phase 3 here).
- `ECB_BASE_ALIGNMENT_ROADMAP` (Layers A–E) → §4: Layer A/B = our Phase 0/1 (levels/trending deflators); Layer C = SFC
  prerequisite for Phase 3; Layer D (forward dd) deferred; Layer E (document divergences) ongoing.
- `DEDRIFT_LEVELS_REPRESENTATION_SCOPE` / `NEXT_STEP_dd_gateway` → §3 (de-drift infra done), §7 (the dd-gateway decision gate).
- Memory: `[[project_levels_conversion]]`, `[[project_levels_vs_gaps_audit]]`, `[[project_ecbmc_deep_audit_2026_06_14]]`,
  `[[project_gap_architecture_and_f2]]`. The export 3-leg split (`export-3way-split`) is the first block ready for Phase-0b nominal legs.
