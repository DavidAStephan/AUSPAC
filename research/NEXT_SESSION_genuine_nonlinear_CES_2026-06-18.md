# Scoping — the GENUINE nonlinear CES (σ biting in the aggregator), non-mining-market potential

**Date:** 2026-06-18 · **Status:** SCOPED, not implemented · **Branch base:** `ecbmc-ces-production` (commits 4d27f2f / 3c57210 / db779d5 / 877816a)

This is the **one remaining item** from the levels conversion (see `project_levels_conversion` memory, final
line: *"genuinely-NONLINEAR CES (sigma biting in the aggregator) needs FR-BDF scoping + the nonlinear solve
(solve_backward_nl)"*). Everything else in the levels migration is done and bit-identical.

---

## 1. The item, precisely stated

AUSPAC's non-mining-market **potential** output is currently written ([au_pac.mod:2044](dynare/au_pac.mod#L2044)):

```
ln_QN_nm = alpha_nm*ln_K_nm + (1-alpha_nm)*ln_N_eff + ln_tfp + kappa_xq*ln_wdr_dd - kappa_unm*u_star_gap/100
```

This is the **share-weighted (Cobb-Douglas) form** = the first-order log-linearization of a CES around the cost-share
point. σ does **not** appear in it. The commit comment (:2025-2028) is honest about this: *"To FIRST order the CES
output aggregator log-linearizes to this share-weighted level … the CES substitution elasticity sigma_nm=0.545 lives
in the factor demands / VA-price frontier."*

**The remaining item = rewrite this aggregator as the genuinely nonlinear CES bracket-power form**, so that
σ_nm=0.545 curvature actually shapes the *level* of potential output's response to capital/labour-ratio deviations —
not just the factor demands. This is the difference between "a CES we wrote down" and "a CES that bites."

Scope is **only the non-mining-market sector** — and that is correct, see §6: FR-BDF applies CES *only to market
branches*; mining/dwellings/non-market are single-input or fixed-share forms, not K–L substitution.

---

## 2. What FR-BDF actually does (wp736 §4.3, the answer to "how do they do it")

FR-BDF is a **two-layer** model and the genuine nonlinear CES lives in **exactly one** of those layers.

**Layer 1 — nonlinear long-run / equilibrium ("target") block.** The CES is kept genuinely nonlinear here:
- **Production aggregator, Eq. (24), p.31:**
  `Q = γ[ α K^((σ-1)/σ) + (1-α)(E·H·N)^((σ-1)/σ) ]^(σ/(σ-1))`
  E = labour efficiency → labour-augmenting (Harrod-neutral) → preserves the BGP.
- **Potential output, Eq. (43), p.39:** the SAME CES evaluated at **actual K** (footnote 32: *"capital does not
  deviate much from its long run level"*) and **trend** efficiency / hours / (1−u)·labour-force. This is the genuinely
  nonlinear object. Output gap `Q̂ = Q/Q_N − 1`.
- σ also enters the **factor-demand targets** as a constant elasticity: investment `log I* = a₀ + log Q − σ·log(rₖ) +
  …` (Eq. 35/63, σ **estimated = 0.53** off this user-cost elasticity); employment `log N* = b₀ + log Q − log Ē −
  σ·log(W̃/P_Q Ē) + …` (Eq. 36/37); and the **VA-price factor-price frontier** Eq. (38/29) = the CES marginal-cost
  dual, which is where σ and α set the ULC/user-cost pass-through.

**Layer 2 — linear short-run PAC dynamics.** Employment/investment/VA-price adjust toward those nonlinear targets via
**log-linear** polynomial-adjustment-cost equations (Eqs. 44, 64). σ appears only as a fixed coefficient on
already-linearized gap terms.

**Solution method.** VAR-expectations baseline: estimated/simulated block-by-block, integrating the full nonlinear
system forward. MCE: solved as a **nonlinear perfect-foresight** system "because the model is non-linear" (p.117,
fn.87 explicitly cites *the log of the cost of capital* and the CES as the nonlinearities; counterfactuals are
deviations-from-baseline precisely for this reason).

**Calibration:** σ=0.53 estimated (investment user-cost elasticity); α=0.26, γ=0.34, μ=1.31 grid-calibrated to be
consistent with the estimated equation intercepts (they *reject* the Klump big-ratio normalization because France is
off-BGP in-sample). ECB-MC (our only code reference) uses Cobb-Douglas — so FR-BDF wp736 is the only template, exactly
as the task framed it.

---

## 3. The analytical crux — why this is a SECOND-ORDER, nonlinear-solve-only effect

This is the single most important fact for the decision. **To first order, the CES aggregator log-linearizes to the
share-weighted form regardless of σ.** Proof (intensive form, k = K/(E·H·N), normalized to k*=1 at the BGP):

```
ln q = ln γ + (σ/(σ-1))·ln[ α·k^((σ-1)/σ) + (1-α) ]
     = ln γ + α·z + ½·α(1-α)·((σ-1)/σ)·z² + O(z³),     where z ≡ ln k − ln k*
```

- 1st-order term = `α·z` → **independent of σ**. This is the current Cobb-Douglas form.
- 2nd-order term = `½·α(1-α)·((σ-1)/σ)·z²`. For σ<1 this is **negative**: σ<1 (capital–labour *complements*) means
  potential output rises *less* under capital deepening than CD predicts.

Consequences:
1. **Dynare order-1 (the production regime — all gates, all 3-regime monetary IRFs) cannot see σ-in-the-aggregator at
   all.** Any genuine-CES rewrite is **bit-identical** to every current order-1 gate. (Safety: zero regression risk.)
2. **The σ-curvature only manifests under a nonlinear solve.** This is exactly why the memory says it "needs the
   nonlinear solve." `solve_backward_nl.m` already exists for this — a period-by-period Newton solve of REGIME=0 with a
   built-in **10×/1× impulse test** (a true 2nd-order term scales ~100×). It currently detects **one** nonlinear
   Jacobian row (the Divisia piQ reweighting); the CES rewrite would add a **second** (ln_QN_nm).

**Magnitude** (σ_nm=0.545, α_nm=0.35 → (σ-1)/σ = −0.835, wedge coeff = ½·0.35·0.65·(−0.835) ≈ **−0.095**):

| K/L-ratio deviation z | CES−CD wedge on non-mining potential | ≈ GDP effect (×w_qn_nm=0.583) |
|---|---|---|
| 5%  | −0.024% | −0.014% |
| 10% | −0.095% | −0.055% |
| 20% | −0.38%  | −0.22%  |

So: genuinely minor for ordinary cyclical capital/labour deviations, but the **economically-correct curvature**, and
it grows quadratically — it matters for large or persistent capital-deepening scenarios (sustained investment boom,
structural capital-intensity counterfactuals) where the CD form over-credits capital deepening.

---

## 4. What AUSPAC already has vs what's missing (mapped to FR-BDF layers)

| FR-BDF object | FR-BDF eq | AUSPAC status |
|---|---|---|
| σ in **investment** user-cost FOC | (35)/(63) | ✅ `ib_hat = … − sigma_nm*rKB_hat` ([:1709](dynare/au_pac.mod#L1709)) |
| σ in **VA-price** factor-price frontier (dual) | (38)/(29) | ✅ `gamma_ulc_nm=(1-α)σ`, `gamma_uck_nm=α·σ` in `pQ_level_nm` ([:1756](dynare/au_pac.mod#L1756), params [:993](dynare/au_pac.mod#L993)) |
| Potential = CES at actual-K / trend-L | (43) | ⚠️ **share-weighted (CD) form** ([:2044](dynare/au_pac.mod#L2044)) — the gap |
| Actual K, trend effective labour | (43) | ✅ `ln_K_nm` is actual PIM capital ([:2031](dynare/au_pac.mod#L2031)); `ln_N_eff` trend ([:2033](dynare/au_pac.mod#L2033)) — the K/L ratio *does* deviate, so σ *would* bite |
| Nonlinear perfect-foresight solve | p.117 | ✅ `solve_backward_nl.m` exists (REGIME=0 Newton) |

**So Layer 2 (factor demands + FPF) already replicates FR-BDF exactly. The ONLY missing piece is the Layer-1 nonlinear
aggregator** — and the harness to surface it already exists. This is a remarkably small remaining gap.

---

## 5. Implementation recipe

Rewrite [au_pac.mod:2044](dynare/au_pac.mod#L2044) into the **normalized intensive-form CES** (keeps additive
Hicks-neutral `ln_tfp` and the AUSPAC-specific export-capacity / trend-NAIRU adjustments *outside* the bracket — they
are not K–L factor inputs):

```
ln_QN_nm = ln_N_eff + ln_tfp + kappa_xq*ln_wdr_dd - kappa_unm*u_star_gap/100
         + (sigma_nm/(sigma_nm-1))
           * log( alpha_nm*exp(((sigma_nm-1)/sigma_nm)*(ln_K_nm - ln_N_eff - lnk_star_nm)) + (1-alpha_nm) )
         + ces_const_nm;
```

- `lnk_star_nm` = the **BGP (stationarized-SS) value of (ln_K_nm − ln_N_eff)** — the normalization point where the
  capital share equals α_nm exactly. Both inputs are `LT_QNM`(g_y) trend-vars ([:1596](dynare/au_pac.mod#L1596)), so
  their difference is detrended-stationary → the bracket argument is a clean stationary deviation (the g_y trend
  cancels; no lag-offset gotcha since both are contemporaneous).
- `ces_const_nm` = one deterministic constant pinning the SS residual to 0 (= the −α·lnk_star level shift the intensive
  form introduces). **This is the same "+const ⇒ bit-identical in deviations" pattern used in commit 877816a.** Pin it
  with `diag_ss_resid` exactly as that commit did (it found residuals of 2.99 / 0.71 / 0.08 and zeroed them).
- Keep `dln_y_star_nm` (the growth eq, [:1970](dynare/au_pac.mod#L1970)) UNCHANGED — it feeds the `dln_y_star`
  aggregate and `ln_QN_nm_cyc`. To order-1 `ln_QN_nm − ln_QN_nm(-1) == dln_y_star_nm` still holds (the 2nd-order CES
  term is the new wedge). Decide at implementation whether `ln_QN_nm_cyc` ([:2048](dynare/au_pac.mod#L2048)) should
  read the nonlinear ln_QN_nm increment or stay tied to dln_y_star_nm — keeping it tied to dln_y_star_nm preserves the
  cyclical-gap machinery and confines the nonlinearity to the *level*, which matches FR-BDF (potential is nonlinear;
  the gap dynamics are linear).

**Verification harness (the payoff):** extend `solve_backward_nl.m` REPVARS to include `ln_QN_nm`, `yhat_au`,
`ln_q_nm_real`; the [linearity audit] should now report **2** differing Jacobian rows (piQ + ln_QN_nm), and the
`gap10/gap1 ≈ 100` column confirms the σ-curvature is a genuine 2nd-order term. This *is* the deliverable: a measured,
quadratically-scaling potential-output wedge that only the nonlinear solve sees.

---

## 6. Why the OTHER sectors are correctly left as-is

FR-BDF applies the CES **only to market branches**; non-market branches have no production function (HP trend). AUSPAC
mirrors this correctly — the other sector potentials (commit 877816a) are **not** K–L CES and should NOT get this
treatment:
- **Mining** ([:2049-area]): decreasing-returns in *reproducible capital* (`kappa_qk_m`) + time-to-build — a single
  variable factor, no K–L substitution elasticity.
- **Dwellings**: production-of-rent from dwelling capital (`kappa_qh`) — single input.
- **Non-market**: govt own-production + public capital + care residual — fixed shares, acyclical by design.
- **Agriculture**: weather-driven RW, no inputs.

So "the genuine CES" is a **non-mining-market-only** question, and the scope above is complete.

---

## 7. Obstacles / open questions to resolve at implementation

1. **Normalization & the α_nm vs α_k wedge.** α_nm=0.35 (CES capital share) vs α_k=0.45 (gross BGP share) are
   disclosed-inconsistent (~94% gross-vs-net wedge, `levels_ss.m` WARNs — [:1022](dynare/au_pac.mod#L1022)). The
   intensive-form normalization (k*=1 ⇒ share=α_nm) is internally clean and uses α_nm; the α_k wedge stays a *separate*
   disclosed seam (it lives in g_prod=g_tfp/(1−α_k) and the dln_prod reporting). The nonlinear rewrite does **not**
   force unifying them, but it is the natural moment to document why they differ (FR-BDF uses one α=0.26 throughout;
   AUSPAC's split is the gross-capital-services vs net-VA-share distinction).
2. **Multi-sector Harrod-neutrality (GAP-1).** The de-drift infra assumes weighted `dln_y_star ≈ g_y`, but the live
   multi-sector mix gives ≈0.0042 ≠ g_y=0.0075 under κ_qk_m=0.51/κ_qh=0.95. The CES rewrite is non-mining-only and
   doesn't touch this, but the genuinely-nonlinear level makes the BGP K/L-ratio normalization point depend on the
   trend being truly balanced — confirm `lnk_star_nm` is stable (it should be, since ln_K_nm and ln_N_eff are both
   pinned to g_y by construction; the wedge is in *other* sectors).
3. **σ_nm source.** σ_nm=0.545 is sector-estimated (ABS 5206 DFD deflator, t=12.9) and already load-bearing in the FPF
   + investment FOC. The aggregator rewrite uses the *same* σ_nm — no new estimation needed, and it ties the three
   places σ appears (FPF, investment FOC, aggregator) to one structural elasticity, which is *more* internally
   consistent than today (FR-BDF's whole point — one σ across production, investment, employment, price).
4. **It does nothing at order-1.** Be explicit with the user that this is invisible to every current gate/IRF and only
   shows up in a nonlinear run. That is simultaneously its safety (no regression) and its limitation (the production
   IRFs the project headlines are reported from are order-1, so they won't move). If the user wants the curvature to
   *feed back into reported IRFs*, that requires adopting the nonlinear solve (`solve_backward_nl.m`) as the
   IRF-reporting path for REGIME=0 — a larger, separable decision (it's the same fork as the nominal-P·Q go-live,
   `NEXT_PROJECT_nominal_PQ_migration_2026-06-17.md` Phase-2 option (b)).

---

## 8. Recommendation — REVISED 2026-06-18 (primary source: FR-BDF solves NONLINEARLY)

**Settled from the source.** FR-BDF p.117 (§6.1.2, PDF p.120): *"Counterfactual experiments … are computed in
deviation from a baseline **because FR-BDF is a non-linear model**. … the MCE version is **solved under perfect
foresight**."* The deviation-from-baseline construction is itself the proof — a log-linearized model gives *exact*
deviations, so you would never need to rebuild a baseline. **FR-BDF does NOT log-linearize**; it solves the genuine
nonlinear system: VAR-based baseline = nonlinear **backward** recursion (the production analog of AUSPAC REGIME=0);
MCE = nonlinear perfect-foresight. `solve_backward_nl.m` is the exact methodological match for the REGIME=0 case.

**★ The reframing this forces.** Footnote 87 names FR-BDF's *example* nonlinearity as *"the application of the log
operator to the cost of capital"* — **NOT the CES aggregator.** So even in FR-BDF the CES-aggregator curvature is a
*minor* nonlinearity (consistent with §3: 2nd-order, ~0.1% per 10% K·L deviation). The dominant nonlinearities are the
log-cost-of-capital and — in AUSPAC — the Divisia `piQ` reweighting that `solve_backward_nl.m` already isolates.
⇒ The CES-equation rewrite is the **SMALL half** of this item. Writing it while continuing to report from Dynare
order-1 is **cosmetic**: order-1 is observationally identical to Cobb-Douglas, i.e. to ECB-MC. (That is *why* CD is
"easier" — CD is exactly log-linear in the aggregator, so its solver choice is irrelevant; FR-BDF chose CES *because*
they solve nonlinearly. The CES choice and the nonlinear solve are a package; you cannot have a meaningful CES without
the nonlinear solve.)

**The REAL item = promote `solve_backward_nl.m` from diagnostic → the REGIME=0 IRF/moments reporting path.** Three
end-states, ascending fidelity:

- **(A) Status quo.** Share-weighted aggregator + order-1 reporting. σ lives only in factor demands/FPF. Observationally CD.
- **(B-lite) Nonlinear CES equation + order-1 reporting (cosmetic).** The .mod reads like FR-BDF Eq. (43), but every
  reported IRF/gate is still order-1 ⇒ still observationally CD. Honest in the equation, log-linear in behaviour. ~½ day.
- **(B-full) Nonlinear CES equation + `solve_backward_nl.m` as the REGIME=0 reporting path (faithful).** The one
  end-state that actually "solves like FR-BDF." ALL nonlinearities bite at once — log-cost-of-capital, Divisia `piQ`
  reweighting, AND the CES curvature; the CES rewrite then comes along for free and is finally meaningful.

**Recommended: B-full.** The equation rewrite is necessary but is the cheap part — do it inside the same effort.
B-full is the only end-state in which AUSPAC's production regime is methodologically FR-BDF/ECB-MC-class rather than a
log-linear shadow. The promotion (not the CES equation) is the load-bearing work; its scoping is §9.

**Files:** rewrite [au_pac.mod:2044](dynare/au_pac.mod#L2044); promote [solve_backward_nl.m](dynare/solve_backward_nl.m)
(full shock set + moments + a gate asserting nl≡order-1 to 1st order, diverging only by genuine 2nd-order terms); pin
`ces_const_nm` via `diag_ss_resid` (per commit 877816a). Gates: `check_bk.m` stays the order-1 BK/eig gate
(bit-identical); a NEW nonlinear-path gate reports/owns the 2nd-order wedges.

---

## 9. Promotion of `solve_backward_nl.m` to the REGIME=0 reporting path — investigation

*(2026-06-18; this is the load-bearing work per §8)*

### 9.1 Current reporting architecture — everything REGIME=0 reports is the linear T/R map

- Production sim: `stoch_simul(order=1, irf=200)` ([au_pac.mod:3590](dynare/au_pac.mod#L3590)) → `oo_.irfs` + `oo_.dr` (linear decision rule).
- REGIME=0 IRFs ([extract_regime_irfs.m](dynare/extract_regime_irfs.m)): builds `T=-J0\Jm1`, `R=-J0\Jexo` from the dynamic Jacobian at SS, iterates `Y(:,t)=T*Y(:,t-1)`. **Pure order-1.**
- Moments ([check_moments.m](dynare/check_moments.m)): same T/R, linear stochastic sim `Y=T*Y+R*S*randn`, 20k periods.
- Gates: [check_bk_var.m](dynare/check_bk_var.m) (REGIME=0) = `max|eig(T)|≤1` (purely backward, asserts `max|Jp1|<1e-10`) + a **linear** 100bp `eps_i` IRF sanity/reversion bound. [check_bk.m](dynare/check_bk.m) (HYBRID) = BK eig + `oo_.irfs`.
- ⇒ Every reported REGIME=0 number is the linear map. The genuine nonlinearities (the Divisia `piQ` reweighting; the would-be CES) are **structurally invisible**. This is the precise sense in which AUSPAC's production regime "log-linearizes" while FR-BDF does not.

### 9.2 What `solve_backward_nl.m` already proves (the de-risking)

It runs the EXACT nonlinear backward recursion — period-by-period Newton on the generated `dynamic_resid`, which Dynare has **already stationarized**, so the trend/`log_deflator` machinery is handled symbolically (no deterministic-solver trend incompatibility — a key reason this is tractable). Current `solve_backward_nl_report.txt`:
- For all 3 shocks (ToT / commodity / monetary), **nl peak ≈ lin peak to 4–5 sig figs**; the only gap is the Divisia `piQ` reweighting (linearity audit: **1** differing Jacobian row); `gap10/gap1 ≈ 100` ⇒ pure 2nd-order.
- ★ De-risk for the headline: monetary `yhat_au` to `eps_i` — lin −0.262%, nl −0.262%, gap **−5e-8**. **Promotion does NOT move the monetary headline.** The 2nd-order terms surface on large/persistent REAL shocks (ToT gap 1.3e-5 on yhat_au, commodity 5e-6), exactly where curvature should bite.

### 9.3 The gap to promotion (mostly engineering)

| Dimension | `solve_backward_nl` now | Production reporting needs |
|---|---|---|
| Shocks | 3 (ToT, pcom, i) | all nonzero-variance shocks (~69) — loop |
| Vars | 12 REPVARS | all (~200) — index `oo_.dr.ys`, trivial |
| Horizon | H=120 | irf=200 — trivial |
| Impulse | actual size (10/3/0.25) | KEEP actual size — see 9.4 |
| Moments | none | OPEN (D1): nonlinear stoch-sim (expensive) vs keep order-1 |
| Gate | embryonic linearity audit | promote to real "nl≡order-1 to 1st order" gate (9.6) |

### 9.4 The one genuine methodology change — actual-size impulses (IRF scale-(non)invariance)

Order-1 IRFs are **scale-invariant**: production runs a 1-std shock and rescales by `0.25/std`→100bp (`sc` in extract_regime_irfs). **Nonlinear IRFs are NOT scale-invariant** — a 1-std and a 100bp shock give different-*shaped* paths, not rescaled ones. So the nonlinear path must be driven with the **actual policy-size impulse** (100bp), which `solve_backward_nl` already does. This is the correct and FR-BDF-aligned convention (they report actual 100bp); the headline scaling moves from "1-std × sc" to "shock at 100bp directly," and the existing 10× runs become a genuine nonlinearity probe rather than a redundant rescaling.

### 9.5 Two scoping decisions

- **(D1) Moments — RECOMMEND keep order-1 initially.** The unconditional-moment 2nd-order correction is the same negligible size as the IRF gaps; a nonlinear stochastic sim is 20k Newton solves (minutes–slow). Revisit only if a specific moment is materially off.
- **(D2) Forward regimes (1=full-MCE, 2=HYBRID) — REGIME=0-ONLY promotion.** Backward recursion REQUIRES `maximum_lead=0`; it cannot solve the forward regimes. So REGIME=0 (the production/headline regime) gets the nonlinear backward reporting path now; the forward nonlinear solve = perfect-foresight stacked-time Newton (Dynare `perfect_foresight_solver`) = the **separate nominal-P·Q go-live fork** (`NEXT_PROJECT_nominal_PQ_migration_2026-06-17.md`). Forward regimes stay order-1/`oo_.irfs` (diagnostic) until then.

### 9.6 Gate logic stays correct

- The BK/eig gate (`check_bk_var` `max|eig(T)|≤1`) is a property of the linearization and remains the right determinacy/stability test — you still need a stable linear `T` for the Newton warm-start and for determinacy. **Keep it.**
- ADD a nonlinear-path gate (`check_nl.m`): assert (a) the backward Newton **converges** every period (residual < 1e-12), (b) nl ≡ order-1 to first order (gap small), (c) gap scales **quadratically** (gap10/gap1 ≈ 100). (a) is new; (b)/(c) `solve_backward_nl` already computes. A *first*-order discrepancy appearing would signal a coding error in the nonlinear equation — so this gate is the safety net for the CES rewrite.

### 9.7 Feasibility / runtime

Each backsolve = H period-Newtons × ≤10 iters × one sparse n×n factorization. **Measured (current tree, main, 2026-06-18): the full `solve_backward_nl` — Dynare compile + 3 shocks × 2 impulse-sizes × H=120 + linearity audit — runs in 20.1 s wall (55 s user / 284% CPU), EXIT 0, report regenerated clean.** Dynare parse/compile dominates; the backsolves are the cheap part (284% CPU = the Newton factorizations parallelize). Scaling to ~69 nonzero-variance shocks × H=200 ≈ a few minutes — an on-demand reporting script (like `check_moments`), NOT a per-edit gate. Moments (if ever nonlinear) is the only heavy piece.

### 9.8 Recommended promotion plan (phased, low-risk — build the nonlinear PATH before the CES)

1. **P-A — generalize** `solve_backward_nl.m` → `report_nl_irfs.m`: all nonzero-variance shocks × all vars × H=200, actual-policy-size impulses, per-shock IRF CSV mirroring `extract_regime_irfs`' schema; keep the 10× quadratic-probe + linearity-audit row-count built in. *(No model change; validates ≡ order-1.)*
2. **P-B — add** the nonlinear-path gate `check_nl.m` (9.6); wire into the suite alongside `check_bk_var`.
3. **P-C — THEN do the CES equation rewrite (§5).** Now meaningful: `report_nl_irfs` surfaces the CES wedge (a 2nd nonlinear Jacobian row) as a real reported number on real-side shocks; order-1 gates stay bit-identical.
4. **P-D (deferred)** — nonlinear moments; forward-regime perfect-foresight (the nominal-P·Q fork).

**Why this order:** build + validate the nonlinear REPORTING PATH first (P-A/P-B, no model change, provably ≡ order-1), THEN drop in the CES (P-C) so its effect is measured against an already-validated nonlinear baseline — isolating the CES contribution cleanly instead of conflating "new equation" with "new solver."

### 9.9 Execution log

**P-A DONE 2026-06-18** — [report_nl_irfs.m](dynare/report_nl_irfs.m) written + run (no model change). Result
(`report_nl_irfs_validation.txt`):
- **VALIDATION PASS — all 71 nonzero-variance shocks, 0 flagged CHECK.** Every non-negligible shock shows
  `gap10/gap1 ≈ 100.0` ⇒ the exact nonlinear backward solve reproduces the order-1 decision rule **to first order**,
  with all divergence genuinely 2nd-order. Newton converged everywhere (residuals 1e-13…1e-16).
- **Nonlinear dynamic-Jacobian rows = 1 `[piQ]`** — confirms the *only* nonlinearity in the model today is the Divisia
  `piQ` reweighting. (Target after P-C: 2 = `piQ` + `ln_QN_nm`.)
- Largest 2nd-order terms are commodity/external shocks (`eps_pcom` 3.8e-2 on `rw_gap`; `eps_q_us`, `eps_cn`) — the
  shares-reweighting signature. Monetary `eps_i` 2nd-order term is tiny (6.3e-6) ⇒ **headline unmoved**, as predicted.
- **Runtime 76 s** (compile + 71 shocks × 2 backsolves × H=160 + 3 CSVs × H=200; 517% CPU). Chartable lin-vs-nl CSVs
  written: `report_nl_irf_{eps_i,eps_pcom,eps_tot_perm}.csv`.

**P-B DONE 2026-06-18** — [check_nl.m](dynare/check_nl.m) gate written + run. Asserts: purely-backward
(`max|Jp1|<1e-10`), nonlinear-row count == `EXPECT_NLROWS` (=1 now; set `NL_ROWS=2` env after P-C), per-period Newton
convergence (<1e-10), and first-order agreement (every subset shock `OK(quad)`/`OK(negl)`, none `CHECK`) over a
representative 8-shock subset (headline 6 + the commodity/external pair that exercise the reweighting hardest).
**Result: PASS** — `backward=1 nlrows=1[piQ] newt=1(9.8e-13) firstorder=1`; all 8 subset shocks `OK(quad)`. The gate
is correctly calibrated at the pre-CES baseline (`EXPECT_NLROWS=1`); after P-C, run with `NL_ROWS=2`.

**P-C DONE 2026-06-18 — the genuine nonlinear CES.** [au_pac.mod:2048](dynare/au_pac.mod#L2048) rewritten from the
share-weighted (CD-shadow) form to the intensive CES `ln_QN_nm = ln_N_eff + (s/(s-1))*log( a*exp(((s-1)/s)*(ln_K_nm -
ln_N_eff)) + (1-a) ) + [additive ln_tfp / kappa_xq*ln_wdr_dd / -kappa_unm*u_star_gap/100]`. Normalized at z*=0 —
**verified ys K=N=Q=0 ⇒ the cleanest case: NO new parameters** (lnk_star=0, ces_const=0; the normalization point falls
exactly at SS where the local capital share is exactly `alpha_nm`). Validation (all in `dynare/*_report.txt`):
- **★ ORDER-1 BIT-IDENTICAL, both regimes:** `check_bk_var` PASS `yhat_au −0.2567%@Q8 / max|eig|=1.0 / resid 4.4e-16`;
  `check_bk` (HYBRID) PASS `−0.2927%`. (`g'(0)=alpha_nm` ⇒ the CES log-linearizes EXACTLY to the old share-weighted form.)
- **★ NONLINEAR PATH:** `report_nl_irfs` + `check_nl NL_ROWS=2` PASS — nonlinear Jacobian rows now **2 `[piQ, ln_QN_nm]`**;
  all 71 shocks `OK` (0 CHECK) ⇒ no first-order leak from the normalization.
- **★ CES WEDGE CONFIRMED + matches analytics:** `ln_QN_nm` wedge is **NEGATIVE** (σ<1 complements ⇒ potential rises LESS
  under capital deepening than CD). `eps_i` z=−1.07% ⇒ wedge −9.9e-6, vs analytic `0.095·z² = −1.1e-5` ✓. Tiny (~1e-5
  ≈ 0.001%) for these shocks (K/L moves only ~1%); grows quadratically; headline IRFs unmoved (confirmed).
- **Audit bug found+fixed:** the linearity audit perturbed `ln_K_nm`/`ln_N_eff` symmetrically (+0.5 both), leaving
  z=K−N unchanged ⇒ CES row undetected (reported 1); fixed to ASYMMETRIC deltas (K +0.6, N −0.4) in both scripts.

**STATUS: P-A / P-B / P-C ALL DONE.** The non-mining-market potential is now the genuine FR-BDF nonlinear CES
(wp736 Eq.43); σ_nm=0.545 bites in the aggregator, VISIBLE under the nonlinear backward solve, order-1 production gates
bit-identical. New/changed files (committed `f2d1614`): [au_pac.mod](dynare/au_pac.mod) (CES eq + comments),
[report_nl_irfs.m](dynare/report_nl_irfs.m), [check_nl.m](dynare/check_nl.m).

---

## 10. Forward-looking (perfect-foresight) nonlinear solve — P-D

The backward harness (P-A) only covers REGIME=0 (purely backward). The forward regimes have leads — HYBRID (REGIME=2):
3 financial jumpers (`pv_i`/`pv_i_uip`/`pv_r_lh_gap`); full-MCE (REGIME=1): all 10 forward (5 `pac_expectation_*(+1)`
recursions + `pv_yh`/`pv_u_gap` + the 3 financial). These need a **two-boundary stacked-time perfect-foresight Newton**
(y₀=SS, y_{H+1}=SS) — exactly FR-BDF's MCE method (wp736 p.117 "solved under perfect foresight").

### 10.1 Feasibility spike DONE 2026-06-18 ([solve_forward_nl_probe.m](dynare/solve_forward_nl_probe.m), HYBRID, eps_i)

- **Bespoke stacked-time PF Newton works** — converges in 3 iterations, ~2.5 s/solve, reuses the compiled
  `dynamic_resid`/`dynamic_g1` (lag/contemp/**lead** blocks), no `.mod` changes. `nsfwrd=3`, `max|lead Jac|=0.97`.
- **Validated against Dynare's BK solution:** the linear-PF path (1st Newton step from SS) matches `oo_.irfs` to all
  digits (e.g. `yhat_au` −0.00293=−0.00293, `s_gap` −0.02615=−0.02615). The solver is correct.
- **Methodology fix:** compare **nl-PF vs lin-PF at the SAME horizon** (lin-PF = the 1st Newton step), NOT vs
  `oo_.irfs`. The naive-vs-`oo_.irfs` comparison conflates the nonlinearity with the **finite-H truncation error**
  (linear, ∝shock → ratio ~10), which contaminated the slow financial jumpers (`s_gap` ratio 12.5, `i_10y` 32.4).
  With the clean comparison ALL ratios snap to ~100 (pure 2nd-order).
- **★ KEY FINDING — forward expectations AMPLIFY the nonlinearity ~2–4× vs backward.** eps_i 100bp, rel% (gap as %
  of response): `yhat_au` **0.89%** (backward ~0.22%), `ln_QN_nm` CES wedge **0.60%** (backward ~0.27%), `ln_Q` 0.22%,
  and `i_10y` **0.21%** (≈0 in backward — the long rate now carries the nonlinearity because it integrates the
  anticipated curved path). This is the substantive payoff: the perfect-foresight solve is where nonlinearity bites
  hardest, because model-consistent agents anticipate the curvature.

### 10.2 Full forward harness — F-A + F-B DONE 2026-06-18 (HYBRID + full-MCE)

- **F-A** [report_nl_irfs_fwd.m](dynare/report_nl_irfs_fwd.m): the spike generalized to all nonzero-variance shocks ×
  all vars, parameterized by `REGIME` env (2=HYBRID, 1=full-MCE). Clean nl-PF vs lin-PF + 10× quadratic validation +
  per-shock CSVs. **Quasi-Newton optimization**: the SS stacked Jacobian (block-tridiagonal Toeplitz of the lag/
  contemp/lead blocks) is built + factored ONCE (`decomposition`) and reused as a modified Newton — runtime ~19 s for
  all 71 shocks × 2 (the full Newton would be ~6 min). **RESULT: VALIDATION PASS both regimes** — HYBRID (nsfwrd=3) and
  full-MCE (nsfwrd=10), each 71 shocks, **0 CHECK**, 2 nonlinear rows `[piQ, ln_QN_nm]`.
- **F-B** [check_nl_fwd.m](dynare/check_nl_fwd.m): the forward-path gate. Asserts forward (`max|Jp1|>1e-10`),
  nonlinear-row count, PF-Newton convergence, **lin-PF ≡ Dynare BK** (`oo_.irfs`) for fast vars (harness correctness),
  and gap quadratic. **RESULT: PASS both regimes** — R2 (BK match 5e-5), R1 (BK match ~2%, finite-H truncation on
  full-MCE's slow jumpers; threshold 5%). The lin-PF≡BK check independently confirms the bespoke stacked solver is
  correct.
- **Verdict-logic fix** (carry-forward): the "negligible" test must use the **1-std** gap (`mg1<NOISE`), not the 10×
  gap. Under the modified Newton (tol 1e-10), tiny shocks' 1-std correction underflows to exactly 0 (Newton stops at
  the linear step) while 10× resolves ~1e-6 → ratio NaN → 4 spurious CHECKs. A genuine 1st-order leak shows
  `mg1≈mg10/10`, not `mg1=0`, so the 1-std-based test is both correct and robust.

⇒ The nonlinear solve is now the faithful FR-BDF reporting path for **all three regimes**: backward REGIME=0
(`report_nl_irfs.m`/`check_nl.m`) and forward HYBRID/full-MCE (`report_nl_irfs_fwd.m`/`check_nl_fwd.m`). The genuine CES
+ Divisia `piQ` reweighting are captured under each, and **forward expectations amplify the nonlinearity ~2–4×** (§10.1).

REMAINING (optional): nonlinear MOMENTS (still order-1, 2nd-order-negligible); the nominal-P·Q go-live fork (which
would make these solves the *production* reporting path rather than diagnostics).

---

## 11. Nominal-P·Q reporting + a hub units bug (2026-06-18)

Investigating "make nominal P·Q live for reporting" surfaced a **units bug in the in-model hub** and produced the
correct offline reporting path.

**The bug.** The hub `ln_YEN = ln_Q + pQ_level` ([au_pac.mod:2461](dynare/au_pac.mod#L2461)) adds a FRACTION-class
real-GDP log (`ln_Q`: raw IRF ×100 = −0.2565% = `yhat_au`) to a PERCENT-class deflator level (`pQ_level`: `piQ` true
≈ −0.01%/q) **directly** ⇒ the deflator contribution is inflated 100×. Exposing `ln_YEN` reported a wrong **−12.5%**
nominal-GDP response to 100bp; the correct value is **−0.38%** (`ln_Q×100 + pQ_level`). Same split-class issue in
`ln_XN`/`ln_MN`. The trend `LT_YEN = g_y + pi_ss_au` only cancels because the *trends* are percent-compatible; the
cyclical *deviations* are split-class — the project's known two-class units seam, baked into the hub.
- **No live-model impact**: `ln_YEN/XN/MN` are report-only leaves (nothing reads them). Reporting-list exposure was
  REVERTED — `au_pac.mod` bit-identical.
- **C1/C2 caveat**: the earlier nominal-CA "drift +1136%" used this hub ⇒ its magnitudes are likely ×100-contaminated
  (qualitative drift may hold; numbers don't). Re-check if C1/C2 is revisited.

**The fix = offline reporting** ([report_nominal.m](dynare/report_nominal.m)): nominal aggregation belongs in the
reporting layer, not a model equation that tangles with the trend machinery. It rebuilds the full-state IRF from the
backward `T/R` (so it can read any var regardless of the stoch_simul list) and combines `real_level×100 +
deflator_level×1` in consistent percent units. Output (correct + economically sensible):
- 100bp monetary: nominal GDP **−0.37%** (real −0.25% slow capital channel + deflator −0.12% permanent price level).
- commodity / perm-ToT: nominal GDP **+0.97% / +1.88%**, almost entirely via the **deflator** (terms-of-trade), real
  ~flat — correct for a commodity exporter. Also nominal exports/imports + per-shock CSVs with the real/price split.

**★ NATIVE FIRST-CLASS FIX DONE 2026-06-18 (user-requested).** The hub is now corrected in-model — nominal
GDP/exports/imports are native, first-class, correct model variables. The fix is a **class-bridge**: the deflators are
PERCENT-class (=100×log), so dividing by 100 converts them to LOG-class to match the real legs:
- `ln_YEN = ln_Q + pQ_level/100`, `ln_XN = ln_x_level + p_X_level/100`, `ln_MN = ln_m_level + p_M_level/100`
  ([au_pac.mod:2461](dynare/au_pac.mod#L2461)). Each is now a clean log-class object (×100 display = percent, like `ln_Q`).
- `LT_YEN` trend changed `g_y + pi_ss_au` → `g_y + pi_ss_au/100` so the detrended SS still cancels (ss residual 0).
- Added `ln_YEN/XN/MN` to the `stoch_simul` reporting list → emitted natively in `oo_.irfs`.

Verified: `check_bk_var` + `check_bk` **bit-identical** (the hub vars are report-only leaves; zero live impact);
native nominal-GDP IRF **−0.37%@Q89** under 100bp = real −0.25% + price −0.12%, **exactly matching the offline
`report_nominal.m`** (independent cross-check). Nominal exports +0.16%, imports −0.74%. ⇒ the model now produces
nominal aggregates natively and correctly; `report_nominal.m` remains as the real/price-decomposition report + a
cross-validation of the native vars.

NB: this is a SCOPED bridge — the nominal aggregates are now exactly as first-class as `ln_Q` (correct IRFs;
trend = `g_y` real + log-class inflation). The deeper model-wide two-class units rescale (so the real *trend* `g_y` is
itself log-class) remains the separate deferred seam, not needed here.

**★ FULL NOMINAL EXPENDITURE LAYER DONE 2026-06-18 (user-requested round-out).** Same `/100` class-bridge for the rest of
the expenditure decomposition (all real legs trend `g_y` under BGP → share `LT_YEN`):
- `ln_CN = ln_C + p_C_level/100` (consumption), `ln_IBN = ln_IB + p_IB_level/100` (business inv),
  `ln_IHN = ln_IH + p_IH_level/100` (housing inv), `ln_GN = ln_G + p_Qg_level/100` (government).
- `tbn_gdp = w_x*(ln_XN − ln_YEN) − w_m*(ln_MN − ln_YEN)` — nominal trade balance / GDP (stationary; ×100 = pp of GDP).
Verified bit-identical (`check_bk_var`/`check_bk` PASS, `ss=1`); textbook nominal monetary transmission (100bp): C −0.94%,
**business inv −3.36%** (most rate-sensitive), housing −0.80%, govt −0.98%, exports +0.16%, imports −0.74%,
**trade-balance/GDP +0.20pp** (import compression > export loss). The model now natively emits the full nominal
expenditure decomposition (GDP / C / IB / IH / G / X / M + trade balance), all correct, all report-only leaves (zero live impact).
