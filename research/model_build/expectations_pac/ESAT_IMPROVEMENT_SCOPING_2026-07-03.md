# E-SAT improvement scoping — functional form + Bayesian system estimation

**Date:** 2026-07-03. **Status:** SCOPING (no implementation). **Trigger:** deep-review findings on the
belief companion (wrong-signed frozen Phillips slope; stability-capped policy feedback; the sigma_q
cross-class caveat; vintage inconsistencies) + the user's direction to consider FR-BDF-style Bayesian
estimation. **Prior art to respect:** MCMC was deliberately deleted in the 2026-05-30 OLS pivot; the
ratified Phase-B philosophy is *"Bayesian shrinkage on observable target proxies, NOT full MCMC/Kalman"*
— the proposal below is designed to fit that (closed-form conjugate posterior, no simulation).

---

## 1. What the E-SAT is today, and what is wrong with it

Nine-state backward companion (paper §3.1, eqs 3.2–3.7; live `b_*` block au_pac.mod:~1748–1782),
single-equation OLS + calibration, frozen as literals into the five PV objects and six h_pac vectors.

| Coefficient | Value | Problem class |
|---|---|---|
| $\kappa^{bel}_{\pi}$ (belief Phillips slope) | **−0.0336** | **WRONG-SIGNED**, insignificant, frozen vintage: belief inflation *falls* in booms. Propagates into every PV object. The worst single item. |
| $\sigma_q$ (belief IS rate slope) | 0.0648 | Percent-on-percent estimate on the fraction-class gap manifold → belief economy ~10× more rate-sensitive than the live one. Disclosed ("that IS the published transmission") but the flagged "eventual clean-up" is exactly this project. |
| $\beta^{bel}_u$ (belief policy, u-leg) | 2.73 | Not estimated — **stability-capped**: the LR-matched value (9.66) and the naive ×100 (76.9) make the companion explosive (max\|eig\| 1.07/1.36; boundary ∈ (2.73, 5)). A symptom of functional form (see §2), not of the data. |
| $\gamma^{bel}_{oil}$ | 0.03 | Vintage inconsistency: live $\gamma_{oil}=0$ (zeroed as insig+wrong-signed) but the belief twin keeps 0.03. One rule should apply. |
| $\alpha^{bel}_{pc}$, $\beta^{bel}_{pc,m}$ | 0.0006, −0.0042 | Near-zero / wrong-signed pass-through legs; the companion's nominal content effectively comes only from the lagged live reads. |
| $\lambda^{bel}_{\pi}$ | 0.2588 | Very low belief-inflation persistence: agents' inflation forecasts mean-revert in ~1.5 quarters, which under-prices persistent inflation episodes in every PV. |
| $\kappa_{okun}$, $a_{1,i}$, $\rho_{nmk}$ legs | −0.13, 0.85, 0.08/0.12 | Calibrated; fine individually, but nothing disciplines them jointly. |

Cross-cutting problems: (i) coefficients minted at different vintages (the sync guard covers the
literals, not the economics); (ii) no joint estimation — each row fitted alone, so cross-equation
dynamics (gap→u→policy→gap) are never confronted with data as a *system*, which is exactly where the
explosive-feedback cap binds; (iii) three units regimes coexist inside one VAR (percent rates/inflation,
fraction gaps, percent-on-percent slopes).

## 2. Functional form: keep, fix, extend

**KEEP (audited, load-bearing):**
- **Insulation** (one-way live→belief reads only). The 63-agent belief audit ratified it; a consistent
  belief re-ignites the FX resonance. Not renegotiated here.
- **Fix-C monotone AR(1) belief rate** ($a_{1,i}<1$, no reversal slot). Any re-estimation must preserve
  a monotone impulse response of $b^i$ — this is a *constraint on admissible estimates*, not a prior.
- The nine-state scope + GVA combination-alias, and the E$_{t-1}$ information convention.

**FIX (functional form defects):**
1. **Units unification (prerequisite).** Re-express the companion natively in ONE class (recommend
   percent throughout: gaps ×100). This is a pure reparameterisation of the linear system — bit-identical
   dynamics if every coefficient and shock std is rescaled consistently — but it makes estimated
   coefficients directly interpretable, kills the sigma_q caveat, and means future estimates can be
   transcribed without ×100 folklore. Downstream: PV literals and h_pac regenerate; $\kappa_w$ and
   every PV-consumer loading rescale by the inverse (mechanical, scripted).
2. **Contemporaneous policy row ($A_0$ structure).** The explosive-feedback cap on $\beta^{bel}_u$ is
   an artifact of pure one-quarter-lag feedback: rate reacts to yesterday's slack, slack to yesterday's
   rate — a textbook oscillator at high gain. Making the belief policy row *contemporaneous* in the
   Okun state (structural VAR with a triangular $A_0$: gaps → u → policy within-quarter) removes the
   phase lag and admits MARTIN-class feedback without instability. Dynare's `var_model(structural)`
   supports exactly this; `get_companion_matrix` handles the $A_0^{-1}$ reduction, so `build_pv_var`
   and `regen_hpac` work unchanged.
3. **Belief-Phillips re-specification.** Replace the frozen reduced form with the same shape as the
   live nominal block's data-preferred structure: persistence + slack (sign-restricted ≥0) + the two
   lagged live reads. If AU data cannot deliver a positive slack slope even under shrinkage (see §3),
   set it to zero — a zero slope with honest provenance beats a wrong-signed fossil.
4. **Vintage rule.** One policy for insignificant/wrong-signed coefficients across live AND belief
   twins (the review flagged the γ_oil asymmetry): shrink to the prior (which encodes sign), and
   document. No hand zeroing on one side only.

**EXTEND (optional, decision point):**
5. **A fiscal state.** Table 3.1b's disclosed blindness: fiscal shocks never update beliefs. Adding one
   state ($b^g$: the govt-demand gap, AR(1) + entering the IS row) closes the biggest scenario gap
   (bond-market repricing under fiscal shocks) at the cost of +1 state and a full regen. Recommend YES
   but as a separate phase — it changes scenario properties, not just estimation quality.
6. NOT recommended now: wage state, FX state, commodity-price state (the lagged live reads already
   carry these; each extra state grows every PV literal and the h_pac surface).

## 3. Estimation: Bayesian system estimation, conjugate and simulation-free

**What FR-BDF/ECB-MC do:** estimate the expectation satellite as a *system* — a Bayesian VAR with a
Normal–inverse-Wishart (NIW) prior (Minnesota-style shrinkage), then freeze the posterior for the PV
machinery. AUSPAC currently does single-equation OLS + calibration (the paper discloses this). We do
NOT currently use Bayesian techniques anywhere in the belief block (the historical MH posteriors for
the policy rule were deleted in the OLS pivot).

**Recommendation: NIW-BVAR at the closed-form posterior mean.** The conjugate NIW posterior for a VAR
has an *analytical* mean — no MCMC, no simulation, deterministic and reproducible in one pass. This is
Bayesian shrinkage in exactly the ratified Phase-B sense, upgraded from per-equation to system:

- **Likelihood:** the nine-state system on OBSERVED counterparts (see data plan), 1993–2024, with the
  L2 COVID dummies as exogenous regressors.
- **Prior center:** Minnesota-style — each row shrinks toward its current production law (own-lag at
  the current ρ, cross-lags at 0, policy row centered on the LIVE rule's loadings). Centering the
  policy row on the live rule turns the belief–live consistency question into a *prior*, letting the
  data pull the belief rate away only where it insists — this replaces today's ad-hoc impact-matching.
- **Sign discipline via asymmetric prior tightness,** not truncation: the Phillips slack slope gets a
  prior centered at a small positive value (e.g. +0.05 percent-class) with tightness chosen so a
  wrong-signed likelihood pulls it to ~0, not negative. (Full truncated posteriors would need
  simulation; asymmetric shrinkage keeps the closed form. If a hard sign constraint is judged
  essential, the fallback is posterior-mode under constraint = one bounded least-squares per row —
  still simulation-free.)
- **Stationarity/monotonicity acceptance test,** not estimation constraint: after computing the
  posterior mean, assert max\|eig(Φ)\| < 0.99 and a monotone $b^i$ impulse (Fix-C). If violated,
  tighten the prior (single scalar λ) and repeat — a transparent, documented loop, the Bayesian
  analogue of today's stability sweep, with ONE dial instead of per-coefficient surgery.
- **Hyperparameters:** overall tightness λ ∈ {0.1, 0.2, 0.5} on a small grid, selected on the
  companion's own pseudo-OOS forecast RMSE (the forecast_backtest_mh.m machinery adapts directly —
  the belief VAR's whole job is forecasting, so forecast skill is the natural criterion, and it gives
  the paper a defensible "why this prior" answer).

**Why not alternatives:** full MH/Gibbs MCMC — re-imports the workflow the repo deliberately deleted,
and adds nothing at posterior-mean use; per-equation ridge (status quo upgrade) — misses the
cross-equation feedback that causes the stability cap; joint estimation with the structural model —
the Dynare manual itself notes PAC equations can't be estimated jointly, and the two-step is the
sanctioned FR-BDF procedure.

## 4. Data plan (feasibility verified)

Observable counterparts exist or are one builder away: aggregate/US gaps, i_gap, pi_gap, u_hat and
COVID dummies in `data/l2_data_layer.mat`; sector VA series in `dynare/supply_data_sector.mat` (23
fields) from which the four sector gaps are constructed with the model's own trend conventions
(`prepare_supply_data_sector`); the lagged live-read regressors (piQ, pi_m, dln_pcom) already feed the
existing estimators. Builder deliverable: `data/prepare_esat_system_data.m` assembling the nine states
+ reads + dummies into one dated matrix, harness-tracked like the other builders.

## 5. Validation & migration (the regen cascade, scripted end-to-end)

1. Units unification (§2.1) as its own commit: rescale-only, assert bit-identical gates + IRFs.
2. Estimate (§3); write `results_esat_bvar.matport.txt` (posterior mean, prior spec, λ, eig, OOS table)
   → producer-of-record, added to `check_calibration_sync` + `check_belief_sync` Tier 1.
3. Sync the six aux generators → `regen_hpac` → `patch_hpac --write` → `build_pv_var` → `patch_pv
   --write` → `check_belief_sync` (the proven pipeline).
4. **κ_w re-landing check** (mandatory): pv_u_gap's scale WILL change; re-derive κ_w from the
   estimation-anchored slope under the new companion scale (same arithmetic as the 34.32 restoration —
   documented rescale, not IRF-chasing).
5. Gates ×3 + `check_identities` + the IRF comparison battery (monetary/fiscal/commodity vs current
   pins; expect: deeper fiscal response via the repriced policy path if §2.5 lands, mildly different
   nominal IRFs via the sane Phillips row).
6. Companion pseudo-OOS forecast table → new panel in paper §17.6; §3.1 tables re-pinned.

**Risks:** (i) the i_10y term structure is the most fragile consumer — Fix-C monotonicity is an
explicit acceptance test; (ii) κ_w scale-dependence — handled by step 4, but the paper's wage tables
re-pin again; (iii) if the estimated policy row wants belief-live consistency stronger than the
resonance tolerates, the insulation audit's lesson binds: cap via the prior and disclose (we will NOT
re-run the D6 "proper-belief" experiment — it over-amplified backward regimes ~10× and was reverted).

## 6. Phasing & effort

| Phase | Content | Effort | Gate |
|---|---|---|---|
| E1 | Units unification (rescale-only) | 0.5–1 day | bit-identical IRFs |
| E2 | System data builder + NIW-BVAR estimator + λ grid | 1–2 days | eig/monotone/OOS tests |
| E3 | Regen cascade + κ_w re-land + full battery | 0.5–1 day | gates ×3, IRF diffs reviewed |
| E4 (optional) | Fiscal belief state | 1 day | fiscal-scenario IRF review |
| E5 | Paper: §3.1 re-pin + §3.5 methodology update ("system-Bayesian satellite, FR-BDF-style") | 0.5 day | assemble+PDF |

**Decision points for the user:** (a) go/no-go on the whole wave (it re-opens the belief vintage —
everything downstream re-pins); (b) percent vs fraction as the native class in E1; (c) include the
fiscal state (E4) now or later; (d) hard sign constraint vs asymmetric shrinkage for the Phillips
slope. Recommended defaults: go; percent; E4 yes (it converts the M5 disclosure into a fixed gap);
asymmetric shrinkage.
