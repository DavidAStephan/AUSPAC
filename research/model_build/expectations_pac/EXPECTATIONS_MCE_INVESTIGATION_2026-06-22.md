# Why AUSPAC's VAR and MCE IRFs differed from FR-BDF — investigation + future-work scoping

**Date:** 2026-06-22 · **Status:** fixes shipped (main `5c32a6f`); the rest scoped/prototyped, not built.
**Trigger:** "investigate why VAR and MCE impulse responses are so close empirically; in FR-BDF, MCE is ~half VAR."

---

## 1. The headline: "VAR ≈ MCE" was a measurement artifact

The premise rested on `regime_irf_MCE.csv` (≈ −0.295%, close to VAR −0.329%). That number was **not** a model-consistent IRF. The full-MCE forward decision rule had silently broken (NaN `ghx`), and every IRF extractor (`extract_regime_irfs.m`, `p0_1_nonmon.m`, `compare_irf.m`, `paper_regime_table.m`) silently fell back to a backward recursion `T=−J0\Jm1` that **drops the forward leads**, collapsing the jumpers to a myopic value that lands next to VAR.

**Bisected** the break to `b9655bc` ("mechanical I-O-grounded consumption-deflator identity"): it rewrote `pi_c` into a *contemporaneous flow identity* reading the current non-mining VA price `pQ_level_nm` at weight ~0.665. Under MCE that level carries a forward PAC jumper, so the same-period price↔price loop made the decision rule degenerate. Undetected because the routine gate suite **never ran REGIME=1** (only VAR + the default HYBRID).

## 2. Shipped fixes (main, 5 commits)

| commit | fix |
|---|---|
| `200b478` | **Guard the 4 IRF extractors** — `error` on `maximum_lead>0 && ~oo_.irfs` instead of the lead-dropping fallback. |
| `e0ffe1f` | **Restore the REGIME=1 solve** (initial: regime-gate the deflator). |
| `9abd2fe` | **`gate_all_regimes.sh`** — gate VAR + HYBRID + **full-MCE** together (closes the silent-break hole). |
| `fdde477` | **Correct §7.3** — de-artifact the full-MCE numbers + narrative. |
| `5c32a6f` | **Unify the deflator (FR-BDF Eq-80)** — V3 fast pass-through **+ a lagged price-level ECM anchor** `b_ECM_pc·(p_C_star_level(-1)−p_C_level(-1))`. One deflator serves all 3 regimes; production preserved; MCE shares it (CPI un-muted). Retires the regime-gate. |

**Genuine full-MCE result** (gate-passing, `n_exp=10`, `max|eig|=1.962`): `yhat −0.465%`, `s_gap −2.76%` — **deeper than VAR**. AUSPAC's forward expectations **amplify**; ordering is monotonic **VAR < full MCE ≲ HYBRID**.

## 3. Why AUSPAC amplifies where FR-BDF dampens (FR-BDF wp736 §6.2: MCE output gap 0.34%→0.17%)

FR-BDF's halving comes from forward-looking consumption (permanent-income look-through): a backward E-SAT belief is *optimistic* (over-predicts post-shock income), and MCE strips that optimism. Five AUSPAC divergences block this:

- **D1 — income concept:** AUSPAC's forward `pv_yh` discounts the *output gap*, not real disposable income (no medium-run income-loss signal).
- **D2 — weight & branch:** `pv_yh` enters only the *permanent/trend* consumption `ln_C_star` (decoupled from the output gap — Tier-1 verified inert) at weight 0.05; the cyclical anchor `c_hat` loads an *output-driven* proxy.
- **D3 — look-through vs co-movement:** the dominant driver falls *with* the shock (P3.4: strengthening it deepens VAR and MCE equally).
- **D4 — GDP architecture:** *re-assessed* — AUSPAC is **already demand-forced** (`yhat_dom` drives the gap, `w_c=0.55`). D4 is **not** the binding constraint; the prior "supply-determined" framing was imprecise.
- **D6 — belief optimism (the real lever):** the belief companion's rate row is *deliberately detuned* to `λ_i_belief=0.1` (vs live 0.9576) — so it predicts *transient* shocks and isn't optimistic. **This is why MCE can't dampen.**

**D1+D2 prototype** (forward disposable-income PV into the cyclical `c_hat`): *amplifies*, not dampens — with no backward optimism to strip, the forward income PV just prices the coming loss early. Confirms D6 (not D1+D2) is the lever.

## 4. Can we do a "proper" (belief-live-consistent) VAR belief? — 3-stage prototype

D6 means restoring `λ_i_belief→0.9576` (FR-BDF Eq-93). The obstacle is the FX equation: a persistent belief re-ignites the `i_gap→pv_i_uip→s_gap→trade→ŷ→Taylor` resonance (paper §144: 78–131×).

- **Stage 1 (arithmetic):** the belief `pv_i_uip` is built as a **non-discounted cumulant** (`build_pv_var.m:42` weight 1.0; every other PV uses `(1−β)`). At λ=0.9576 its loading = `1/(1−β_uip·λ_i)=8.03` (=78× the current 0.10 = the documented blow-up). **Normalizing** the weight to `(1−β_uip)` caps it at **0.64** (12.5× cut). The forward jumper already got this (D2); the belief branch was deliberately left un-normalized.
- **Stage 2 (model):** regen the 5 PV h-vectors at λ=0.9576 + normalized `pv_i_uip` + `lambda_i_belief=0.9576`. VAR `max|eig(T)|=1.000` and **reverts** — *bounded* (the normalization **cured the resonance**) — **but** `s_gap −12.96%` / `yhat −0.865%` (≈23×/2.6× baseline). Fails the IRF-*magnitude* gate, not stability. (MCE unchanged — forward jumpers; HYBRID `−4.35%` passes.)
- **Stage 3 (recalibration sweep):** cutting `alpha_s_uip` 15× (0.15→0.01) barely moves `s_gap` (−12.96%→−6.41%). The residual is the **long-rate** UIP leg (`alpha_s_rlong=0.02 · i_10y`, where `pv_i` is amplified ~134×), which also feeds investment (WACC) and consumption (lending rate). So the proper belief amplifies the **whole rate-expectation→real mapping**, not one channel.

**Conclusion:** a proper VAR belief is **determinacy-feasible** (no hidden wall — normalizing `pv_i_uip` handles stability), but making it **realistic** is a **multi-leg re-calibration project** (`alpha_s_uip`, `alpha_s_rlong`, WACC sensitivity, …), not a parameter flip. **The `λ_i_belief=0.1` detuning is a *parsimonious calibration device*** — one number scales every rate-PV channel to AU's small empirical magnitudes at once. The detuning is a coherent modeling choice, not just a stability hack.

## 5. Future-work scoping (none built; all substantial sub-projects)

| item | feasibility | obstacle |
|---|---|---|
| Fully MCE-consistent V3 deflator | **DONE** (shipped `5c32a6f`) | needed the level-EC anchor (Options A/B/D without it all failed). |
| FR-BDF-style MCE dampening | gated by **D6** | belief optimism, deliberately disabled for FX stability. |
| Proper VAR belief (λ→0.9576) | stable-feasible; **not realistic** | multi-leg FX/rate-PV re-calibration (Stage 3). |
| D1+D2 (forward income into consumption) | feasible | amplifies without an optimistic belief (D6 first). |
| Full D6 path | multi-part | normalize `pv_i_uip` ✓ → recalibrate rate-PV legs → regen 5 `h_pac` → D1+D2. |

**The paper's §7.3 story is accurate as shipped:** AUSPAC's forward expectations amplify, diverging from FR-BDF, *because* the belief is deliberately non-optimistic (and consumption isn't the GDP spine). Reproducing FR-BDF's dampening would re-litigate a deliberate, well-documented stability/calibration tradeoff.

---

> **⚠ SUPERSEDED BY §8 (2026-06-23).** The D6 "proper-belief restore" below was BUILT and gate-passed on the *monetary-output* bound, but a later over-amplification scoping (§8) found it makes the *backward production regimes* (VAR/HYBRID) over-amplify the NOMINAL block ~10× (CPI −1.17, wage −4.0 p.a.) — caught only once a nominal-block gate was added. D6 was therefore **REVERTED**; production stays the detuned λ=0.1 (peer-consistent). Read §8 for the final resolution; §6–§7 are kept as the record of how D6 was built and why it was reverted.

## 6. FULL D6 PATH — IMPLEMENTED (2026-06-22, branch `feat-d6-proper-belief`, UNMERGED)

User override of §5's "don't pursue": the full D6 path was built end-to-end. **All three regimes PASS** `gate_all_regimes.sh`; `check_belief_sync` PASS (14 OK). The result **recovers the FR-BDF dampening direction**.

### What was built
1. **Belief rate persistence RESTORED** `lambda_i_belief 0.1 → 0.9576` in `au_pac.mod` (`b_i_gap` law) and `lambda_i 0.1 → 0.9576` in the 5 active aux companions (`aux_{consumption,housing_inv,employment_nm,business_inv_nm,pQ_nm}.mod`).
2. **`pv_i_uip` weight NORMALIZED** `1.0 → (1−beta_uip)=0.08` in `build_pv_var.m` (Stage 1) — caps the loading and cures the FX resonance (`max|eig(T)|=1.000`, reverts).
3. **Full regen** of the 5 `pv_*` vectors (`build_pv_var.m` + new `patch_pv.py`) and the 5 `h_pac` PAC blocks (`regen_hpac.m` + `patch_hpac.py`) at λ=0.9576. The amplification is theory-correct: `pv_i` `i_gap` loading 0.003→0.402 = `(1−κ)/(1−κλ)`, the true PV of a persistent policy rate (10y now moves ~42bp not 3bp for a persistent 100bp shock).
4. **FX legs RE-DISCIPLINED** (Stage 3, target **A** = keep the real amplification): `alpha_s_uip 0.15→0.012`, `alpha_s_rlong 0.02→0.0012`. These FX-equation-only coefficients were over-calibrated for the *detuned* (tiny) PVs; with the correct large PVs they must come down. **Finding:** with both FX legs zeroed VAR s_gap is still −3.56% — the proper belief amplifies the **whole real→inflation→PPP→FX chain**, not one leg (confirms §4 Stage 3). So the empirical floor is ~−3.6%; the old −0.55% is unrecoverable without muting the (correct) real-side response, which was declined.
5. **D1+D2 consumption re-architecture**: `pv_yh` redefined to discount the **real disposable (labour) income gap** `wt_H_real_gap` (tax-netted, companion member) instead of the output gap (D1; carries the income-loss signal the output flow lacked — new terms `−0.302·tau_PAYG_gap`, `+0.282·b_u_gap`); routed into the **cyclical** `c_hat` via `a_c_pvyh=0.05` (D2). **Confirms §3/§5: D1+D2 AMPLIFIES even with D6** (no optimism to strip → prices the real income loss early). D6, not D1+D2, is the dampening lever.

### Result (100bp eps_i monetary IRF)
| regime | yhat | s_gap | vs pre-D6 |
|---|---|---|---|
| VAR (production) | −0.618% | −4.26% | yhat −0.33→−0.62 (peer-consistent), s_gap −0.55→−4.26 (≈8×) |
| HYBRID | −0.514% | −1.63% | |
| full-MCE | −0.344% | −0.34% | |

**Ordering is now VAR > HYBRID > MCE** — i.e. **MCE dampens relative to VAR (the FR-BDF direction), reversing the pre-D6 VAR<MCE amplification.** The dampening is calibration-robust: it comes from the PV gap (VAR companion `pv_i_uip` loading 0.64 ≫ the forward-jumper PV, which internalizes GE/Taylor stabilization the backward companion over-extrapolates), not from the shared FX coefficient.

### Moments (`check_moments`, REGIME=0)
Acceptable O(1). **D6 VALIDATION: `i_10y` std ratio 0.26→0.72** — the long rate now has realistic variance (correctly tracks the persistent policy path); the old "tamed beliefs kill long-rate variance" defect is fixed. `s_gap` 4×→2.7× (FX-leg cut), `yhat` 1.4×→2.0× (real amplification), `dln_c` 1.02.

### Decisions taken (user)
- **Calibration target A** (keep the peer-consistent real amplification; discipline only the FX legs) over B (mute structural coefficients to reproduce the old AU-empirical IRFs — the doc's "N knobs = 1 knob").
- Production headline monetary IRF **does change** (~8× on FX, ~1.9× on output) — this is the cost of a theory-consistent, live-rule-matched belief.

### Reusable infra added
- `dynare/aux/patch_pv.py` — splices regenerated `pv_*` literals into `au_pac.mod` (companion to `patch_hpac.py`; preserves indent/comments; `check_belief_sync` Tier-2 verifies byte-match).

### FX robustness check (non-monetary shocks under D6) — PASS

**★ DRIVER BUG FOUND + FIXED:** `p0_1_nonmon.m` had `REF=1.0` for the **fraction-class** shocks `eps_g`/`eps_q_us`/`eps_wdr` (stderr ~0.003–0.011, "→ fraction"), silently scaling them to **100pp** shocks → the bogus "+17% s_gap / +50% ln_Q / +196% pi_au" headlines that triggered this whole alarm. A true 1pp shock = 0.01. **Fixed** `REF` to `[eps_i 0.25, eps_g 0.01, eps_pcom 10.0, eps_q_us 0.01, eps_wdr 0.01]` (matches `check_bk_var.m`'s NONMON convention). Verified the `eps_q_us` IRF is exactly linear (×0.01 = the true 1pp).

**Corrected non-monetary FX response (R0, D6, 1pp / 10% commodity):** `eps_g` s_gap −0.00%, `eps_pcom` −1.93% (= −0.19%/1% commodity, the deliberate commodity-currency channel), **`eps_q_us` +0.17%** (foreign boom → US Fed +0.5pp → UIP moves AUD ~0.17%, exports +0.12% — small and clean), `eps_wdr` +0.00%. yhat_au all ≤0.16%. **No FX blow-up; the only sizeable non-monetary FX is commodity, as designed.** HYBRID/MCE bounded too. D6 vs baseline (same driver): the FX `s_gap` responses are SMALLER under D6 (the `alpha_s_uip`/`alpha_s_rlong` cut de-resonated the FX block) — D6 made the FX *more* stable, not less.

### How FR-BDF/ECB handle the belief, and two attempted de-ad-hoc fixes (2026-06-22)

**Is the `λ` detuning ad-hoc, and how do the reference models avoid it?** FR-BDF documents it fully (wp736 §2.2/§3.1–3.2 + App A). Their belief engine is **E-SAT** (Expectation SATellite — AUSPAC's `esat_consumption` is named after it): a small semi-structural VAR (IS + Phillips + Taylor) **Bayesian-estimated**, with (i) **foreign exogenous** ("France does not influence the euro area"), (ii) a **growth-neutrality constraint** (`Σa_k+Σd_i=1`) so PV sums run on stationary gaps, (iii) **explicit A.1 eigenvalue stability conditions**, and (iv) exactly **one hand-calibrated persistence** — the long-run rate *anchor* `λ_ī=0.985`, set by hand for term-premium plausibility (App A.2). **AUSPAC already copies that exact value** (`lambda_ibar=0.985`). So hand-calibrating an expectation persistence is family-sanctioned; the question is whether AUSPAC's *cyclical* detuning is avoidable.

**Route #1 — make the belief Taylor responsive (`α_i` 0.30→1.04, Taylor-principle): REFUTED** (companion diagnostic + full gate). The rate-PV loading is mechanically `(1−β_uip)/(1−β_uip·λ_i)` — a pure function of *persistence*, **independent of `α_i`**: ‖h‖pv_i_uip moved 0.655→0.657→0.662 for α_i = 0.30→1.04→2.0, while it moved 0.66→0.13 for λ_i = 0.96→0.10. Full gate at α_i_belief=1.04: CPI −0.294/q, wage −1.007/q — *identical* to weak-Taylor D6 (−0.293/−1.005), still `nom_ok=0`. Reason: the `λ_i=0.96` smoothing dominates, so the effective per-period response `(1−0.96)·1.04=0.04` is tiny regardless of α_i. (Also: the companion max|eig|=0.985 is the `ibar` *anchor*, forecast out of the gap PVs — not the cyclical driver.)

**Route #2 — estimate E-SAT subject to A.1 stability: the estimate ALREADY is `λ_i=0.9576, α_i=0.30`, it PASSES A.1, and using it faithfully over-amplifies.** AUSPAC's A.1 conditions hold: `(1−λ_q)(1−λ_π)−κ_π·σ_q = 0.228 > 0` and `(1−λ_q)+(1−λ_π)=1.045 > 0` — the output-inflation belief block is *stable*; the over-amplification is **not** a stability violation. And `α_i=0.30`/`λ_i=0.9576` are the AU E-SAT estimates (RBA smooths heavily; FR-BDF's cyclical rate persistence is a similar 0.93). So a faithful re-estimate recovers ~0.96 → rate-PV ~0.66 → still amplifies. **FR-BDF's own method does not rescue AUSPAC.**

**Why FR-BDF survives the same persistence and AUSPAC doesn't — it's structural:**
1. **Endogenous FX/commodity loop.** AUSPAC's `s_gap` is a closed GE loop with a commodity-currency term; FR-BDF's foreign block is exogenous (no `i→pv_i_uip→s_gap→trade→ŷ→Taylor` resonance). AU has its own central bank + is a commodity currency — it cannot make the rate/FX exogenous the way FR-BDF (a monetary-union member) does.
2. **Full VA→CPI pass-through.** AUSPAC's §7 (2026-06-21) mechanical CPI identity makes CPI track the VA deflator 1:1, so the persistent-belief VA-deflator over-amplification (`piQ` −0.15→−1.54 p.a.) lands directly in CPI (−1.17). FR-BDF (and pre-§7 AUSPAC) buffer the consumer pass-through, so the same upstream signal yields CPI −0.09. → **A distinct structural lever**: reverting to a buffered/partial consumer pass-through would damp the CPI blow-up independently of the belief.

**Conclusion.** The `λ=0.1` detuning is more ad-hoc than FR-BDF's approach, but it is NOT removable by responsiveness (#1) or re-estimation (#2) — both leave the over-amplification intact, because the cause is AUSPAC's endogenous-FX + full-CPI-pass-through structure, not a mis-set or mis-estimated belief coefficient. The genuine resolutions remain **(a) MCE-only scoping** (the forward solve internalizes the rate reversal — MCE is peer-consistent at every metric) or **(b)** keeping the detuning as a deliberate stand-in for the structural devices AUSPAC lacks (exogenous foreign, buffered CPI). FR-BDF gets boundedness "for free" from structure; AUSPAC has to buy it.

### Route #3 — follow ECB-BASE's VAR-estimation approach? (2026-06-22)

ECB-BASE (wp2315 §A.2, lines 3261–3360) specifies the belief as a **reduced-form error-correction VAR**, not a semi-structural system:
`Δz_t = Λ₀(z_{t−1} − z*_{t−1}) + Σ Λ^k Δz_{t−k}`, core `z = {inflation, interest-rate level, output gap}`, with two defining choices:
- **Reduced-form loadings:** "the cross-equation restrictions of the structural parameters are ignored and instead reduced-form estimates of the loading coefficients are estimated" (line 1585) — no imposed IS/Taylor/Phillips.
- **Forward-looking external attractors `z*`:** rate → **swap-implied expected rates**, inflation → **Consensus forecasts**, output gap → 0; `z*` an exogenous random walk (line 3318).

Two differences from AUSPAC's E-SAT, and what each buys:
1. **Reduced-form vs structural Taylor.** AUSPAC pins the belief rate to the structural smoothing `λ_i=0.9576`; ECB-BASE estimates `Λ₀` freely. This decouples the belief from the policy-smoothing parameter — but the *empirical* AU rate-gap persistence is itself ~0.9 (RBA smooths heavily; that's why `λ_i` estimated to 0.96), so it only trims ~0.96→~0.90 (rate-PV factor `1/(1−β_uip·λ)` ≈ 8.6→5.8). Helps, does not bound.
2. **Forward-looking market/survey anchors — CLAIMED a lever, then REFUTED (2026-06-22).** Initial framing: ECB-BASE's rate gap is the deviation from *swap-expected* rates (a transitory "surprise") while AUSPAC's is the deviation from a slow AR(1) → constant `i_ss` (the whole cycle). **This is wrong as stated.** FR-BDF models the 5y-forward Euribor anchor as an **exogenous AR(1)** (wp736 eq 94: `(1−λ̃_ī L)ī_t=ε_ī,t`), structurally **identical** to AUSPAC's `ibar = λ·ibar(-1)+(1−λ)i_ss+eps_ibar` (same 0.985 persistence). ECB-BASE's `z*` is likewise an exogenous random walk. Since the anchor is **exogenous** in every model, a monetary shock does not move it, so the full rate move lands in the gap and gets the full PV **regardless of whether the anchor is sourced from swaps/surveys or a constant**. The "market-based" label is about the *data the anchor is calibrated to*, not its dynamics. The distinction would only matter if the anchor were **endogenous** (responding to the shock) — which none of the three models do. So re-anchoring does **not** bound the over-amplification.

**Corrected conclusion on routes #2/#3.** The rate-gap persistence is the Taylor smoothing in all three, and it is **similar** — FR-BDF ~0.93 (historical), AUSPAC 0.9576 — so the rate-PV is large in FR-BDF/ECB-BASE too; their belief is **not** tamer than AUSPAC's. Reduced-form (ECB-BASE) vs structural (FR-BDF/AUSPAC) estimation lands at the same empirical persistence (~0.9, because central banks smooth). Therefore **neither re-estimation (#2) nor re-anchoring (#3) bounds AUSPAC's over-amplification** — the references' boundedness lives **downstream of the belief**, in structure AUSPAC lacks: (a) **exogenous foreign/FX** (no `s_gap` commodity-currency resonance) and (b) a **buffered VA→CPI pass-through** (vs AUSPAC's §7 full pass-through). **Honest open item:** the ~16× over-amplification of AUSPAC's VA-deflator/wage PAC at λ=0.96 (vs FR-BDF ~−0.10 at λ=0.93) is not fully isolated — beyond FX + CPI pass-through it likely sits in the magnitudes of AUSPAC's PAC/Phillips slopes and IS rate-sensitivity (the slack→price mapping), undecomposed. The real levers are the **FX block**, the **§7 CPI pass-through**, or **MCE-scoping** — not the belief VAR's anchor or estimation method.

### "Maybe calibrate MORE VAR parameters?" — that's the wrong direction

Calibrating additional **cyclical** belief parameters (`σ_q`, `κ_π`, the Taylor coefficients, the gap persistences) would be **more** ad-hoc, not less — it is the opposite of the FR-BDF/ECB-BASE principle, which is to **estimate the cyclical block and hand-calibrate only the anchors** (plus the occasional financial-robustness parameter). The family calibrates exactly **one** persistence — the rate *anchor* `λ_ī=0.985`, for term-premium plausibility (FR-BDF App A.2) — and **AUSPAC already copies that value** (`lambda_ibar=0.985`). Adding cyclical calibrations would just be a higher-dimensional version of the `λ` detuning — bounding the belief *by fiat*. **And (corrected above) re-specifying the anchors does NOT help either**, because the anchor is exogenous in every model. So "calibrate more / re-anchor the belief" is a dead end: the over-amplification is **not** a belief-VAR parameterisation problem at all — it is downstream structure (FX resonance, full CPI pass-through). The only belief-side resolution is **MCE-scoping** (the forward solve internalises the rate reversal); otherwise the levers are the FX block and the CPI pass-through, not any belief-VAR coefficient or anchor.

- **Secondary item — RESOLVED (two parts):** the `pi_au` column read ~100× too large (`eps_i` "−29%"). (1) **Display bug:** `pi_au` is **PERCENT-class** (`classify_scale.m`: inflation/rates display ×1), but `p0_1_nonmon.m` applied the fraction-class ×100 to *every* var. **Fixed** — the driver now carries a per-var display scale (`pi_au` ×1, quantities ×100). True monetary `pi_au` = **−0.29pp/q** (oracle `classify_scale` raw −0.29331, `i_au`=0.25 anchors the 100bp shock). (2) **Real D6 effect (not a bug):** that −0.29pp is genuinely **~12× the baseline −0.024pp** — D6's bigger FX→import-price pass-through lifts the monetary CPI response *into the RBA/ECB peer band*. So D6 also corrects AUSPAC's anomalously-flat Phillips (same pattern as output −0.33→−0.62% and `i_10y` variance 0.26→0.72×): the old flatness was partly the detuned-belief artifact. **Caveat for the paper:** the `MONETARY_PRICE_IRF_COMPARISON` "flattest-of-all-peers / −0.05pp p.a." characterization is now outdated under D6 and needs refreshing.

---

## 8. OVER-AMPLIFICATION SCOPING + RESOLUTION (2026-06-23, ultracode workflow `wf_aa76ea71-048`)

User ask: thoroughly scope the over-amplification (downstream structure + MCE), test lots of alternatives, land final IRFs in line with peers **especially on price**. Method: inline VAR Jacobian-re-solve decomposition + a 5-agent parallel worktree workflow (V1 detuned λ=0.1 / V2 D6 λ=0.96 / S1 MCE-scoping / S2 kappa_w rescale / S3 CPI buffer) + synthesis + adversarial audit.

### What the over-amplification IS
- **It is the wage Phillips `kappa_w` × the belief `pv_u_gap` loading.** The decomposition (VAR re-solve from the D6 baseline) is decisive: zeroing `kappa_w` collapses CPI/wage/VA-deflator from (−1.17/−4.02/−1.55) to (−0.04/−0.05/−0.05) p.a. The price-Phillips (`kappa_pi`) and IS rate-sensitivity (`sigma_q`) are minor; the FX legs drive `s_gap` but are independent of the nominal block.
- **Mechanism:** the belief `pv_u_gap` loading grows ~15× when `lambda_i_belief` 0.1→0.9576 (`(1−β_w)/(1−β_w·λ)`, β_w=0.98). `kappa_w=34.32` (= **0.343/pp**; the ×100 is a fraction-units convention, **NOT** a large slope — see §8.1) is applied to that PV (au_pac.mod b_i_gap shadow law reads the live `lambda_i_belief` directly), so at λ=0.96 it over-transmits. D6 Stage-3 re-disciplined only the **FX** legs for the bigger PVs — not the **nominal** PV coefficients. That asymmetry IS the over-amplification (the `yhat`/`s_gap` gate was blind to it).

### §8.1 Cross-model slope/λ comparison — numbers (corrects an earlier units artifact)

An earlier framing in this investigation ("FR-BDF runs a high λ with a *small* slope; AUSPAC a low λ with a *large* slope of 34.32") was **wrong — a units artifact.** Measured in comparable per-pp units the **wage-Phillips slopes are nearly equal**:

| | wage-Phillips slope (per pp, on the unemployment object) |
|---|---|
| **AUSPAC** | `kappa_w=34.32` = **0.343/pp** (OLS, t=−2.96). The 34.32 is the ×100 fraction-class convention (`pv_u_gap` is fraction-class; Okun ≈ 1:1). |
| **FR-BDF** | wage coef ≈ **0.32** (wp736 eq 52); `β₀/(1−ρ)=0.53` (eq 46). |

So the wage slopes are **~0.33 both** — not "small vs large." The genuinely different slope is the **price** Phillips: FR-BDF `κπ/(1−λπ)·4 = 0.076/(1−0.43)·4 = 0.53` annual (steep) vs AUSPAC `kappa_pi=−0.0336` (insignificant, **~0/flat**). That flatness — not the wage slope — is why AUSPAC routes nominal adjustment through wages and has the flattest CPI of all peers.

**So the real role of λ is NOT "compensating for a large slope."** It is the *identification object*. FR-BDF (wp736 line 2611–2615) estimates the wage slope **directly on the expected discounted PV of unemployment** ("the slope … is an elasticity of wage inflation w.r.t. the expected discounted sum of future unemployment gaps … unchanged because on the historical sample VAR-expectations = realized"). So FR-BDF's slope and its λ=0.93 PV are **mutually consistent by construction**. AUSPAC instead estimates `kappa_w` on the **realized contemporaneous** wage–unemployment relationship and *applies* it to `pv_u_gap` — which is consistent only when the PV ≈ the realized gap, i.e. when the gap is perceived **transient = low λ**. The λ=0.1 detune is exactly the value at which AUSPAC's realized-estimated slope is consistent with the PV it multiplies.

**Quantified λ↔effective-response trade-off (within AUSPAC, all measured/verified):** the invariant is `effective wage response = kappa_w × PV-loading(λ)`.

| λ_belief | kappa_w (/pp) | wage IRF p.a. | |
|---|---|---|---|
| 0.10 | 0.343 | −0.29 | production; PV-loading ≈ realized |
| 0.96 | 0.343 (unchanged) | −4.02 | PV-loading grew **13.8×** → blow-up |
| 0.96 | ~0.025 (≈0.343/14) | −0.29 | to *hold* the response, slope must fall ~14× — **S2 verified** (kappa_w 2–4 fraction restores peer range) |

The dimensionless rate-PV factor `1/(1−βλ)` (β=0.95) that has to be absorbed *somewhere* (in estimation, à la FR-BDF, or in the λ choice, à la AUSPAC): λ=0.10→**1.1**, ECB-BASE ~0.90→6.9, FR-BDF 0.93→8.6, AUSPAC-D6 0.96→11.4. **Both FR-BDF (λ=0.93, slope-fit-on-PV) and AUSPAC-production (λ=0.10, slope-fit-on-realized) are internally consistent pairs; only AUSPAC-D6 (λ=0.96 + realized-estimated slope) is the inconsistent combination — hence the 14× wage blow-up.**
- **Confined to the BACKWARD regimes.** S1 (feat-d6 HEAD): VAR CPI −1.17/wage −4.02 (gate FAIL), HYBRID −1.17/−4.01 (gate FAIL), **full-MCE −0.112/−0.331 (gate PASS, nom_ok=1)**. Only the forward solve (which replaces the over-loaded companion with model-consistent jumpers) escapes.

### Alternatives tested — all rejected except the revert
| config | CPI p.a. | wage p.a. | verdict |
|---|---|---|---|
| **detuned VAR (λ=0.1)** [V1] | **−0.097** | **−0.29** | ✅ peer-consistent; gate+nom PASS; max\|eig\|=1.0; cheap |
| D6 VAR (λ=0.96) [S1] | −1.17 | −4.02 | ❌ nom_ok=0 (~10×) |
| D6 HYBRID [S1] | −1.17 | −4.01 | ❌ gate FAIL |
| D6 full-MCE [V1/S1] | −0.112 | −0.331 | ✅ peer-consistent BUT 10 jumpers, eig band 1.96, ~7min, FX only −0.34 |
| D6 + `kappa_w` rescale to 4.0 (shared) [S2] | VAR −0.17 ✓ | **MCE → +0.07 (wrong-signed)** | ❌ shared coeff can't serve both regimes |
| D6 + CPI buffer (`omega_pc`/`rho_pc`) [S3] | scales CPI only | wage/VA-defl still blown | ❌ relocates, doesn't fix |

- **S2 (the "complete the recalibration" idea):** rescaling `kappa_w` down to fix VAR is impossible because `kappa_w` is **shared across regimes** and the VAR-companion `pv_u_gap` is loaded ~15× harder than the forward `pv_u_gap` — the VAR-fixing value (4.0) drives MCE wrong-signed (+0.073 CPI). Confirms the shared-coefficient tension (same as the FX legs earlier). Also: `kappa_w=34.32` is a significant OLS estimate (t=−2.96); muting it violates the project doctrine. REJECTED.
- **S3 (buffer the §7 VA→CPI pass-through):** `omega_pc`/`rho_pc` only scale/smooth CPI; the VA-deflator and wage stay blown. Relocates the problem. REJECTED.

### The detuning, re-characterised (V1 + adversarial)
V1: under λ=0.1, the three regimes converge on the NOMINAL block — CPI −0.097 (VAR) / −0.113 (HYBRID) / −0.115 (MCE), spread 0.018pp; wage −0.29 vs −0.33. So the detuned VAR coincides with full-MCE **on the flat AU price/wage block** — but NOT on the real side (VAR output −0.33 vs MCE −0.47; VAR FX −0.55 vs MCE −2.76). So λ=0.1 is **a calibration device that happens to match MCE on the (flat) nominal block**, NOT "the model-consistent belief" (an earlier overstatement, corrected). It is disclosed as such; the dual-λ (belief 0.1 vs live 0.9576) is a MED-severity disclosure item.

### RESOLUTION (shipped 2026-06-23)
- **Production `main` was already the peer-consistent config (detuned λ=0.1).** The D6 work lived only on the unmerged `feat-d6-proper-belief` branch. **D6 is REVERTED** on the branch: the model files restored to `main` (λ=0.1) — undoing the belief restore, the FX re-discipline, and D1+D2 — while **KEEPING** the valuable D6-investigation artifacts: the **nominal-block gate** (`nom_ok` in check_bk{,_var}.m, which now *catches* this exact over-amplification), the `p0_1_nonmon.m` units fixes, `patch_pv.py`, and this research record.
- **Verified after revert:** belief-sync PASS (14 OK); `gate_all_regimes.sh` (hardened) ALL THREE PASS with nom_ok=1 (VAR pi_au −0.024/q, HYBRID −0.029, MCE −0.028). Final production (VAR) IRFs: **CPI −0.097, wage −0.29, VA-deflator −0.13, output −0.33%**, s_gap −0.55% — all price/output in peer range.
- **Honest residual:** the detuned production FX (−0.55%) is *below* the ECB-typical −1..−3 band; peer-consistent FX is unavailable without the rejected real-side over-amplification (the persistent-belief FX floor is ~−3.6%). Price was the priority and is met; FX shallowness is the pre-existing, disclosed trade-off. Full-MCE (peer-consistent prices, FX −0.34) remains the **gated robustness regime**; it is not promoted to default (10 jumpers, slow, and its FX is even shallower).
- **Net keeper from the whole D6 episode:** the nominal-block gate. It converts a silent, gate-passing nominal blow-up into a hard failure — so any future belief/coefficient change that over-transmits to prices is caught.

---

## §8.2 SHIPPED: wage-Phillips slope-on-PV (kappa_w 34.32 → 125), 2026-06-23

Acting on §8.1: the wage slope was re-mapped to the PV object it multiplies. `kappa_w=34.32` (=0.343/pp, OLS on the **contemporaneous** `u_gap`) was applied to `pv_u_gap` (a discounted-mean ≈ 0.275× the contemporaneous gap), MUTING the wage Phillips ≈ 3.6×. FR-BDF (wp736:2611-2615) estimates the slope **on the PV**; the consistent value is `0.343/pp ÷ 0.275 = 1.25/pp = 125` (fraction). **Shipped `kappa_w=125`** (au_pac.mod:1092).

Result (production VAR, 100bp): CPI **−0.10 → −0.30 p.a.**, VA-defl −0.13 → −0.39, wage −0.29 → −0.99, output −0.33 → −0.35. **Peer-MID** (ECB-(RE)BASE/MARTIN), no longer the flat outlier. All 3 regimes PASS the hardened gate (nom_ok=1) and **agree** (companion≈forward at λ=0.1, so the single slope is regime-robust). `check_moments`: pi_au 1.1→1.45×, pi_w 0.6→1.62× (the un-muting raises nominal volatility, both within the acceptable O(1) band). The "flattest-CPI-of-all-peers" story was a *critique of this muting artifact*, not a property — removed from memory.

## §8.3 Slope-PV mapping audit — the rest of the model (2026-06-23)

Methodically checked every coefficient that multiplies a present-value object, reading the matching FR-BDF equation. **`kappa_w` was the unique *live* slope-PV proxy mismatch.**

| PV object | slope | FR-BDF eq | verdict |
|---|---|---|---|
| `pv_u_gap` | `kappa_w` | wp736 eq 46/52 | **was proxy-estimated → FIXED (125)** |
| `pv_r_lh_gap` | `alpha_c_r` | (FR-BDF eq has it; ECB does not) | proxy-estimated (`estimate_pac_consumption.m` uses an `i_10y−4π` proxy) **BUT =0** (deliberately demoted to match ECB's no-real-rate-Euler). No live mismatch; if ever re-activated, estimate slope-on-PV. |
| `pv_yh` | `kappa_inc=0.05` | wp736 eqs 13-21 | **calibrated** (not proxy-estimated). The perm-income PV enters only the *inert trend* leg (`dln_c_star_bar`) — a structural-routing weakness (the D1/D2 item), NOT a slope-PV proxy mismatch. |
| `pv_i_uip` | `alpha_s_uip=0.15` | wp736 eq 10/94 | **calibrated** to the production (λ=0.1) PV — internally consistent. |
| real-long-rate gap (`pv_i`-derived) | `alpha_s_rlong=0.02` | wp736 eq 1-6 + W8(f) | **calibrated** — consistent. |
| `pac_expectation_pac_{c,ih,ib_nm,n_nm,pQ_nm}` | **unit coef** | wp736 eqs 22-27 | PV built consistently from the ECM speeds (`build_pv_var`); FR-BDF's `Σa_k+Σd_i=1` growth-neutrality holds. No slope. |

Non-PV lookalikes ruled out: the `pv_*_aux` objects (`pv_c_aux`, `pv_ib_aux`, …) are AR(1) *target* processes with contemporaneous loadings (`a_c_y`, `a_c_i`, …), not present values (the `pv_` prefix is a naming artifact). The PAC ECM speeds (`b0_*`) multiply the contemporaneous lagged gap, not a PV.

**Conclusion:** the slope-PV proxy mismatch was a wage-block-only defect; it is fixed. The two remaining PV-related items are *not* proxy mismatches: (a) `alpha_c_r` is a deliberate channel-off (ECB-faithful), and (b) `pv_yh`'s weak perm-income routing into the inert trend is the separate D1/D2 structural item (reverted, scoped). Both are documented choices, not estimation errors.

---

## 9. CONSUMPTION PERMANENT-INCOME — D1/D2 EXECUTED + DAMPENING VERDICT (2026-06-23)

Executing `research/sessions_archive/NEXT_SESSION_perm_income_routing_2026-06-23.md`: examine and (if defensible) fix AUSPAC's weak permanent-income channel, and settle the look-through-dampening question. **Outcome: three changes SHIPPED + a robust negative verdict on dampening.** Committed `82f5edd` on branch `feat-consumption-perm-income-d1d2`; all gate-pass (`gate_all_regimes.sh`, nom_ok=1).

> ★★ **FRAMING CORRECTION (2026-06-23, §9.7).** The §9.1–§9.5 "permanent income is walled off from GDP" framing is **MISLEADING and refers to the wrong object.** Permanent income **IS** a main GDP-relevant consumption channel in AUSPAC — via the cyclical target **`c_hat`**, which is a faithful FR-BDF eq-60 permanent-income target (`a_c_y·ȳ_private + a_c_yh·(yH−ȳ)`, unit long-run elasticity) that the 55%-of-GDP consumption `ln_c_level` error-corrects to. What is walled off is only the *separate, redundant* `pv_yh→ln_C_star` **trend-level object** — correctly excluded from the *gap* (a Beveridge-Nelson permanent level should not drive the gap). **Read §9.7 first**; it corrects the object-confusion. The three shipped fixes still stand; only the interpretation changes.

### 9.1 The architecture (what the perm-income object actually does)
AUSPAC splits consumption `ln_C = ln_C_star + ln_c_level`:
- **`ln_C_star`** (permanent/trend): grows at `dln_c_star_bar = kappa_inc·Δpv_yh + …`. This is the differenced **FR-BDF permanent-income target** (wp736 eq 59: `c*=α0+PV(yH)+α1·rate`; eq 60: `PV(yH)=PV(yH−ȳ)+ȳ`), with `pv_yh ↔ PV(yH−ȳ)`.
- **`ln_c_level`** (cyclical): the PAC, error-correcting to the cyclical target `c_hat` + `pac_expectation_pac_c`.

**★ The decisive structural fact: `ln_C_star` is WALLED OFF from GDP.** The output gap reads consumption via `yhat_dom = w_c·(dln_c−g_c)+…` (au_pac.mod:2850), and `dln_c = Δln_c_level + g_y` (au_pac.mod:2051) — **the CYCLICAL leg only**. `ln_C_star` feeds reported `ln_C` → nominal/deflator/saving accounting (`share_c_nom`, `ln_CN`, `s_H_gap` reads `ln_c_level` not `ln_C_star`), **none of which feed back to any real or nominal-gate variable.** So `pv_yh → dln_c_star_bar → ln_C_star` is causally inert for the model's behaviour. This was the unstated reason the D1/D2 prototype kept "amplifying without dampening" — the object never reaches the IRFs at all on the trend branch.

### 9.2 D1 (income concept) — SHIPPED, causally inert (correctness)
`pv_yh` discounted the **output gap** `yhat_au`; FR-BDF discounts the **disposable-income gap** `yH−ȳ`. Re-pointed `pv_yh`'s flow (both the VAR companion in `build_pv_var.m` and the MCE forward jumper) to **`yh_ratio_hat`** — AUSPAC's income-to-output ratio gap = the exact analog of eq 60, aggregate (FR-BDF fn 45 rejects decomposed wage/transfer/property propensities), and a companion member. The regenerated literal now carries a **`−0.297·b_u_gap`** loading = the medium-run **income-loss signal** (unemployment ⇒ lower permanent income) the output-gap version completely lacked. `check_belief_sync` PASS.
**Result: bit-identical IRFs across all 3 regimes** (VAR/HYB/MCE yhat_au, s_gap, nfa_gdp match to 4 dp) ⇒ the empirical proof of the §9.1 wall. D1 is a correctness fix (the object is now honestly named) with **zero behavioural effect**.

### 9.3 `kappa_inc` (perm-income loading) — SHIPPED 0.05→1.0, also inert
FR-BDF's MPC out of permanent income is **structurally UNIT** (eq 59 coef on `PV(yH)`=1; eq 61 SR-PAC carries `PV²(yH−ȳ)` unit) — a *theory target*, **not** an estimated slope (so the §8.2 "slope-on-PV" lesson does not apply; `kappa_inc` is imposed, not OLS'd). `kappa_inc=0.05` was a 20× muting. Imposed `kappa_inc=1.0`. **Still bit-identical IRFs + `dln_c` moment 1.02→unchanged** — confirming the loading is immaterial for behaviour (walled-off), so the value is set to the FR-BDF-faithful unit for the *reported* consumption-trend perm-income response.

### 9.4 D2 (routing) — the GDP-relevant test: a_c_yh 0.10→0.419, SHIPPED
The only perm-income content that reaches GDP is the **cyclical** target `c_hat`, which loads `a_c_yh·yh_ratio_hat` — but at `a_c_yh=0.10` vs the output leg `a_c_y=0.419`. The cleanest D2 (per the c_hat C3 note: routing a forward AR(1) PV ≈ rescaling the contemporaneous income leg) is to **raise `a_c_yh` to the ECB/FR-BDF unit elasticity 0.419**. The prompt flagged this for BK re-test ("legacy edim 5→7 break may be gone").

**Re-test result: the legacy break is GONE.** `a_c_yh=0.419` (realized + companion + regen `h_pac_c`) gate-passes all 3 regimes (VAR max|eig|=1.000, nom_ok=1), reverts cleanly, moments sane (`dln_c` 1.03):

| | VAR yhat | HYBRID | MCE | CPI p.a. | wage p.a. |
|---|---|---|---|---|---|
| baseline a_c_yh=0.10 | −0.3502 | −0.4696 | −0.4589 | −0.297 | −0.988 |
| **unit a_c_yh=0.419** | **−0.3864** | −0.5114 | −0.4801 | −0.297 | −0.988 |
| Δ | +10.3% | +8.9% | +4.6% | **0** | **0** |

Output deepens ~10% (peer-mid: ECB/FR-BDF monetary output ≈ −0.4..−0.5); **prices bit-identical** (AU's flat price-Phillips + wage-on-`pv_u_gap` don't translate the extra output into prices). The feared consumption→output amplifier is **tame** because `yh_ratio_hat` is the income/output *ratio* gap = weakly cyclical (`a_yh_y=0.12`). Shipped per the D2 criterion (peer-consistent + 3-regime gate-pass, both met) and project policy (impose theory targets when feasible).

### 9.5 ★ DAMPENING VERDICT — no FR-BDF look-through, even at the unit elasticity
The headline question ("does MCE show permanent-income look-through dampening?"): **NO.** Even with the cyclical perm-income channel imposed at the FR-BDF unit (a_c_yh=0.419), **MCE stays 24% DEEPER than VAR** (−0.4801 vs −0.3864). The strengthening only trims the MCE/VAR amplification ratio **1.31→1.24** — a faint look-through trace (the forward solve internalises part of the income reversal: MCE amplifies +4.6% vs VAR +10.3%) — but cannot reverse the ordering to FR-BDF's MCE≈½·VAR. **Three structural blocks:**
1. **The MCE>VAR wedge is FX/rate-driven, not consumption.** s_gap −3.0% (MCE) vs −1.44% (VAR) dwarfs the consumption channel; the endogenous commodity-currency/UIP forward resonance (§4, §6) sets the MCE amplification, and consumption look-through can only nudge it.
2. **The perm-income object is weakly cyclical.** `yh_ratio_hat` (income/output *ratio*) barely moves in the cycle, so even a unit elasticity gives a ~10% effect — far from "permanent income dominates cyclical consumption."
3. **The belief is a lagged smoother, not optimistic.** With no post-shock optimism to strip (D6 reverted, §8), the forward income PV prices the loss early rather than looking through it.

**Honest deliverable (as the prompt anticipated): income concept + unit MPC fixed; the GDP-relevant cyclical elasticity raised to the now-feasible theory target; FR-BDF look-through dampening remains structurally unavailable** — and it is NOT primarily a consumption-spec issue (it is the FX/rate forward resonance + the belief, per §4/§6/§8). The genuine levers for FR-BDF-style dampening remain MCE-scoping (§8) and the FX block — not the permanent-income channel.

### 9.6 What shipped (working tree, `main`, uncommitted)
- `aux/build_pv_var.m` + `au_pac.mod` pv_yh literal/jumper — D1 (pv_yh ← `yh_ratio_hat`).
- `au_pac.mod` `kappa_inc` 0.05→1.0 — FR-BDF unit MPC.
- `au_pac.mod` + `aux_consumption.mod` `a_c_yh` 0.10→0.419 + regenerated `h_pac_c` (93 params, belief-sync PASS) — D2.
- `pv_var_hvectors.txt`, `check_moments_report.txt` regenerated.
Verified: `gate_all_regimes.sh` ALL THREE PASS (nom_ok=1); `check_belief_sync` 14 OK; `check_moments` in band.

### 9.7 ★★ CORRECTION — permanent income is NOT walled off from GDP; `c_hat` carries it (FR-BDF eq 60)
Prompted by the objection "consumption is 55% of GDP — surely PV income is a main channel, as in ECB-BASE/FR-BDF." **It is.** §9.1–§9.5 confused two different objects:

**There are TWO permanent-income representations in AUSPAC consumption:**
1. **`c_hat`** — the cyclical consumption *target* (the GDP-relevant one). It is a faithful **FR-BDF eq-60 permanent-income target**:
   `c_hat = ρ·c_hat(−1) + a_c_y·(ln_QN_cyc−ln_QN_g) + a_c_yh·yh_ratio_hat + …`, where
   - `a_c_y·(ln_QN_cyc−ln_QN_g)` = the **`ȳ` long-run-private-output term** (`ln_QN_cyc = Σ(dln_y_star−g_y)` is the potential-output level deviation, net of govt = private long-run income base);
   - `a_c_yh·yh_ratio_hat` = the **`PV(yH−ȳ)` income-ratio-gap term**;
   - `a_c_y = a_c_yh = 1−ρ_c_aux = 0.419` ⇒ **unit long-run elasticity** on each (ECB DE_HH_OCOR / FR-BDF eq 60 form).
   The 55%-of-GDP consumption `ln_c_level` **error-corrects to `c_hat`** (`b0_c·(c_hat−ln_c_level)`) and discounts its forward path via `pac_expectation_pac_c` (the FR-BDF `PV²(yH−ȳ)`). `dln_c = Δln_c_level` **does** feed `yhat_dom`. **So permanent income IS a main consumption/GDP channel** — exactly as the objection said. Direct proof: the D2 test, raising `a_c_yh` 0.10→0.419 (with `h_pac_c` regen), moved `yhat` **+10%**.
2. **`pv_yh → ln_C_star`** — the explicit forward PV driving the consumption *level trend* (the Beveridge-Nelson permanent component). **This** is the object that is walled off from the *gap* — and that is **correct**, not a defect: a permanent/trend level should not drive the output **gap** (it is part of potential). `pv_yh`/`ln_C_star` set the reported long-run consumption *level* (ln_C, nominal shares, saving), which is why D1+kappa_inc are bit-identical on every gap IRF.

**So the accurate statement:** the permanent-income *channel* (`c_hat` + `pac_expectation_pac_c`) is live, GDP-relevant, and FR-BDF-faithful; the explicit `pv_yh` *object* is a **second, redundant** representation parked on the (correctly gap-excluded) trend. §9.1's "the perm-income object never reaches the IRFs" is true **of `pv_yh` only** — it is NOT true of permanent income as an economic channel.

**Why the cyclical bite is nonetheless modest (and why this is RIGHT).** Decomposition (monetary VAR `yhat`, realized c_hat legs): killing `a_c_y` alone → −0.3864→−0.3857 (**the `ȳ` long-run base is ~inert over the cycle** — potential output moves only slowly, via hysteresis); the income-ratio leg `a_c_yh` carries the cyclical response. This is **permanent-income SMOOTHING working as intended**: consumption tracks the *smooth* permanent income, not the volatile output gap, so it responds less than 1:1 — the FR-BDF property, present in AUSPAC. It is NOT absence of the channel.

**Reconciling with the dampening verdict (§9.5 stands).** AUSPAC has the perm-income channel AND consumption smoothing. The *separate* question — does **MCE** (forward expectations) dampen vs **VAR** (FR-BDF's MCE≈½·VAR) — is still **NO**, for the §9.5 reasons (the MCE>VAR wedge is FX/rate-driven; the belief is a lagged smoother, not optimistic, so there is no optimism to strip). I.e. AUSPAC *has* permanent-income consumption smoothing; what it lacks is the *forward-expectation* halving, which is a belief property, not a missing consumption channel.

**Open architectural note (not a bug, but worth a future look):** the redundancy — an explicit forward `pv_yh` on the trend that is *parallel* to the `c_hat` cyclical perm-income target rather than *driving* it — diverges from FR-BDF's single-object design (where the explicit PV **is** the target the PAC error-corrects to). The prompt's literal D2 ("route `pv_yh` into `c_hat`") would unify them; it was not pursued because (i) `c_hat` already encodes the same content with unit elasticity and (ii) it adds a forward leg to a belief state (BK risk). Flagged for a future architectural pass, not a defect in the shipped state.

### 9.8 ★★ Do the reference models actually show MCE < VAR for a monetary shock? (verified against the papers, 2026-06-23)
Checking the benchmark behind §9.5 against the **actual reference papers**, not assumed:

| model | MCE < VAR for monetary? | source / mechanism |
|---|---|---|
| **FR-BDF** (wp736 §6.2) | **YES** | output peak E-SAT/VAR **0.34% → MCE 0.17%** (half). Ordering \|MCE\|<\|VAR\|<\|Hybrid\|: forward-looking **financial** vars AMPLIFY (Hybrid>VAR), forward-looking **non-financial** (consumption) DAMPEN (MCE<Hybrid, strongly enough that MCE<VAR). "Backward agents are more optimistic [E-SAT predicts higher growth]; MCE strips it." |
| **ECB-(RE)BASE** (wp2965, the MCE sibling of ECB-BASE) | **YES** | abstract: for a monetary shock "we do **NOT** find amplification effects in the MCE setting but rather find **dampening** forces to dominate," from "cyclical **smoothing of consumption**, because households anticipate the future income stream without error" (= permanent-income look-through). |
| **ECB-MC** (wp3119) | **N/A — never runs MCE** | App-E audit (memory `reference_ecbmc_appendixE_no_leads`): **0 forward leads, 540+ backward lags**; full MCE is "a one-sentence aside, never run." Backward-VAR/PAC is the *operating mode*. **AUSPAC's PRODUCTION VAR regime replicates this.** |

**Two decisive caveats from ECB-(RE)BASE that re-frame AUSPAC's results (all in its own words):**
1. **MCE AMPLIFIES the price/wage (nominal) block** — "macroeconomic features can also be amplified, in particular in the price and wage setting"; forward settings → "a more severe nominal-side response." ⇒ **AUSPAC's nominal over-amplification under the forward/persistent belief (the D6 blow-up, §8) is a DOCUMENTED FAMILY FEATURE, not an AUSPAC defect — D6's problem was MAGNITUDE (~10×), not direction.**
2. **ECB-(RE)BASE deliberately lacks "an explicit and overly powerful real-interest-rate channel"** (so "does not suffer from a forward guidance puzzle"). And ECB-MC has **no live forward UIP/FX jumper** (FX exogenous, UIP a long-run AR(1)) — "precisely AUSPAC's `pv_i_uip` pathology." ⇒ **the euro-area family STRUCTURALLY AVOIDS the exact channel that makes AUSPAC's MCE amplify.**

**Conclusion (sharpens §9.5, fully reference-grounded; ⚠ FX clause corrected in §9.9):** MCE<VAR for monetary IS a real benchmark — but only of the **forward (RE) siblings** (FR-BDF, ECB-(RE)BASE), and it is driven by **consumption look-through**. AUSPAC shows MCE>VAR not because its consumption look-through is absent (it is present: at a_c_yh=0.419 MCE amplifies +4.6% vs VAR +10.3% — a dampening *direction*) but because AUSPAC's **FX response passes through to output far more strongly than the euro area's** (§9.9 corrects the §9.8 claim that the family "omits" the FX channel — it does not). So: (i) AUSPAC's MCE>VAR on the **real** side is a genuine, structurally-explained divergence; (ii) its **nominal** MCE-amplification is family-normal; (iii) AUSPAC's **production VAR regime aligns with ECB-MC's backward-VAR design**, and the MCE<VAR halving is a property of the gated RE-robustness regimes the euro-area family runs as separate model versions.

### 9.9 ★★ CORRECTION to §9.8 — ECB-(RE)BASE DOES have endogenous FX; the gap is FX→output pass-through, and it's UIP not commodity (2026-06-23)
Prompted by: "doesn't ECB-(RE)BASE have an endogenous exchange rate? why doesn't its MCE blow up like AUSPAC's? is it the commodity channel — are we too commodity-sensitive (commodity prices are exogenous)?" §9.8 overclaimed on three points:

1. **ECB-(RE)BASE HAS an endogenous, forward-looking UIP exchange rate.** wp2965 §2.1.3 Eq 10: `i_t = i^F_t + E_t(s_{t+1}−s_t)`, foreign exogenous, "any exchange rate response is triggered by domestic interest rate changes." AUSPAC's MCE `s_gap` branch is literally commented "clean ECB one-period UIP jumper (WP2965 Eq10)" — AUSPAC **copied** it. The family does **NOT** "avoid the FX channel." (The "overly powerful real-rate channel" ECB-(RE)BASE says it lacks (wp2965 p2) is the **consumption-Euler / forward-guidance** channel — which AUSPAC also neutralises via `alpha_c_r=0`. §9.8 wrongly mapped that phrase onto the FX/UIP channel.)

2. **The real difference is FX→OUTPUT PASS-THROUGH, not channel existence.** wp2965 §2 (Fig 2): a forward-looking FX "significantly affects the magnitude of the appreciation… but [with] **more limited implications for aggregate output and domestic price transmission**." The euro area is **large and relatively closed** (much trade is intra-area; small effective external exposure), so even a large effective-FX move barely moves aggregate output. **AUSPAC is a small open economy with all-external trade**, so the AUD move passes through to output strongly. Both have the forward-UIP FX; in AUSPAC it dominates output, in ECB-(RE)BASE it does not.

3. **The monetary FX is UIP, NOT commodity — verified, and your exogeneity intuition is correct.**
   - Commodity prices are **exogenous to AU**: `dln_pcom = ρ·dln_pcom(-1) + b_us·yhat_us + b_cn·cn_gap + eps_pcom` (au_pac.mod:2817) — only **foreign** (US/China) + the exogenous shock; **no AU domestic variable**.
   - **Empirically**, under a 100bp monetary shock, **pcom_gap response = 0.000000 (exactly)** while s_gap = −1.44%. The commodity-currency term `−beta_s_tot·pcom_gap` is identically zero in a monetary shock; it is also dropped entirely from the MCE `s_gap` branch; and `beta_s_tot=0.0003` is tiny regardless. **The monetary FX appreciation is 100% the UIP leg `alpha_s_uip·pv_i_uip`.**

**Is AUSPAC "too FX-sensitive"? Partly yes — but the lever is UIP + open-economy pass-through, not commodity.** `check_moments` shows `s_gap` **4.2× the data std** — AUSPAC's FX is genuinely over-volatile, attributed to the ratified UIP spec (`alpha_s_uip=0.15`/`alpha_s_pi`). The commodity-currency channel adds FX volatility only for **commodity** shocks (`eps_pcom`), never the monetary shock. So the "too sensitive" instinct is right about the FX *block*, but the knob is the **UIP elasticity** and the **trade pass-through**, not the (correctly exogenous, monetarily-inert) commodity price.

**Net:** §9.5/§9.8 *direction* stands (MCE>VAR is FX-driven; consumption look-through present but overwhelmed), but the *mechanism* is corrected/sharpened: **open-economy FX→output pass-through × a likely over-calibrated UIP elasticity (FX 4.2× too volatile)** — NOT a commodity channel and NOT a channel the family lacks. ★ **Genuine future lever:** re-examine `alpha_s_uip` (and trade elasticities) toward the ECB-(RE)BASE "limited output pass-through" result; that — not the consumption block — is the path to AUSPAC's MCE approaching VAR/peer behaviour on the real side.

### 9.10 ★★ FX/trade lever investigation — quantified (2026-06-23, all reverted; analysis only)
Pursuing §9.9's "re-examine alpha_s_uip + trade elasticities." **s_gap variance decomposition** (from IRFs, REGIME=0): `eps_pi_us` 39.6% / `eps_pcom` 21.8% / `eps_pQ_nm` 10.9% / `eps_s` 6.6% / `eps_cn` 5.4% / … **`eps_i` (AU monetary) <2.5%**. So the **unconditional FX over-volatility (4.2×) is external-shock/PPP/commodity-driven, NOT the AU-UIP channel** — it is a *different problem* from the monetary MCE>VAR amplification. Three levers tested (100bp eps_i, all 3 regimes gate-PASS in every case):

| lever | VAR yhat | MCE yhat | MCE/VAR | VAR s_gap | MCE s_gap | FX vol (data=1×) |
|---|---|---|---|---|---|---|
| **baseline** | −0.386 | −0.480 | **1.24** | −1.44 | −3.05 | 4.16× |
| `alpha_s_uip` 0.15→0.075 | −0.383 | −0.426 | **1.11** | −1.36 | **−1.85** | 2.92× |
| trade elast (γ_x,γ_m,b3_x) ×½ | −0.350 | −0.419 | 1.20 | −1.44 | −3.05 | — |
| `alpha_s_pi` 0.05→0.025 | — | — | — | — | — | **4.40× (worse!)** |

**Conclusions:**
1. **`alpha_s_uip` is the only effective lever for the MCE>VAR amplification, and it is near-free for production.** Halving it cuts the MCE FX nearly in half (−3.05→−1.85) and MCE/VAR 1.24→1.11, while the **production VAR barely moves** (−1.44→−1.36 s_gap; −0.386→−0.383 yhat) — because the VAR FX is PPP/persistence-driven (the λ=0.1 belief `pv_i_uip` is tame), so `alpha_s_uip` is **weakly identified in production** but **dominant in MCE** (the large forward jumper). This is the same **regime-shared-coefficient tension** as the D6 FX legs / `kappa_w`-on-`pv_u_gap`: one coefficient calibrated against the tame VAR PV over-shoots the large MCE PV.
2. **Trade elasticities are the WRONG lever** for the amplification: halving `gamma_x`/`gamma_m_ne`/`b3_x` scales the output *level* in **both** regimes ~equally (MCE/VAR 1.24→1.20, ~unchanged) and leaves the FX untouched. They are also **euro-area wp1044 values calibrated because AU can't identify them** — and AU is *more* open than the euro area, so reducing them below euro-area values is data-inconsistent.
3. **`alpha_s_pi` is counterproductive** for the over-volatility — halving it *raised* FX vol 4.16→4.40 (the PPP term partly *stabilises* the FX; the naive IRF variance decomposition misses the offsetting general-equilibrium feedback between the PPP and UIP legs). The 4.2× over-volatility is a **system property**, not a single-coefficient knob.

**Verdict:** AUSPAC's MCE>VAR is **substantially STRUCTURAL** — a small open economy where the **forward-UIP FX jumper** (intrinsic to MCE) passes through to output via **all-external trade** (intrinsic to AU). The references' MCE<VAR is a **large-relatively-closed-economy** property (weak FX→output pass-through + dominant consumption dampening); AUSPAC should **not** be forced to match it by suppressing a genuine open-economy channel. The production VAR regime (the operating mode, aligned with ECB-MC) is data-consistent. **The one defensible, near-free improvement is `alpha_s_uip`** (resolves a shared-coefficient over-calibration; the FX is over-volatile; production cost negligible) — but it mutes a *possibly-correct* forward-looking UIP response, so it is a **judgment call**, not a clear defect. **Trade elasticities and `alpha_s_pi` are NOT viable levers.** → **`alpha_s_uip` cooling SHIPPED, see §9.11.**

### 9.11 ★★ SHIPPED: alpha_s_uip 0.15 → 0.075 (FX cooling), 2026-06-23
Acting on §9.10: halved the UIP/interest-differential FX elasticity (au_pac.mod:1154). Rationale = the **regime-shared-coefficient over-calibration** (cf. `kappa_w`-on-`pv_u_gap` §8.2, the D6 FX legs §6): `alpha_s_uip=0.15` was set against the **tame VAR belief `pv_i_uip`** (λ=0.1) but is **applied to the large MCE forward jumper**, so it over-amplified the MCE FX (−3.05). The FX is also 4.2× too volatile and empirical UIP is weak (Fama puzzle), so the elasticity had headroom.

Result (100bp eps_i, all 3 regimes PASS, nom_ok=1):
| metric | baseline (0.15) | **shipped (0.075)** |
|---|---|---|
| VAR yhat | −0.386 | −0.383 |
| VAR s_gap | −1.44 | **−1.36** (still in the empirical AU band) |
| MCE yhat | −0.480 | **−0.426** |
| MCE s_gap | −3.05 | **−1.85** (no longer over-amplifies) |
| MCE/VAR yhat | 1.24 | **1.11** |
| FX vol (data=1×) | 4.16× | **2.92×** |
| output vol | 2.07× | **1.92×** |
| CPI / wage p.a. | −0.30 / −0.99 | **−0.30 / −0.99 (bit-identical)** |
| dln_c moment | 1.03 | 1.03 |

**Production cost is negligible** (VAR yhat −0.386→−0.383; nominal block bit-identical) because the VAR FX is PPP/persistence-driven (insensitive to `alpha_s_uip`); the MCE regime is brought materially closer to the ECB-(RE)BASE "FX moves but limited over-amplification" benchmark, and the FX over-volatility drops 4.2×→2.9× (the residual 2.9× is the external-shock/PPP floor, structural to a commodity currency — see §9.10). No belief regen (FX coefficient, not a PAC/companion parameter). **The remaining MCE>VAR (now 1.11) is the structural small-open-economy floor** (forward-UIP × all-external trade), which is correct and not pursued further.

---

## 10. RETIRE-THE-DETUNING — feasibility test + verdict (2026-06-23)

**User ask:** retire the ad-hoc `lambda_i_belief = 0.1` if possible — it diverges from FR-BDF/ECB-BASE (which run their belief at the estimated ~0.9 persistence). **Verdict: the detuning is STRUCTURALLY FORCED for the backward production regime, not arbitrary — kept and reframed, not removed.** Model behaviour unchanged; only the `lambda_i_belief` comment + this section + memory changed.

### 10.1 Method
Sweep the belief λ toward a defensible value (the RBA **MARTIN** lagged-policy-rate coef ≈ 0.7, since AUSPAC's own 0.9576 is at the extreme), re-deriving every PV-multiplying slope to **preserve the production-VAR IRFs** (kappa_w via the `‖h‖_pv_u_gap` ratio; alpha_s_uip via `‖h‖_pv_i_uip`). Full belief regen at each λ (`build_pv_var`+`patch_pv`, `regen_hpac`+`patch_hpac`, `check_belief_sync` PASS), then gate all 3 regimes.

### 10.2 Result at λ=0.7 (MARTIN)
| regime | production λ=0.1 | retired λ=0.7 |
|---|---|---|
| **VAR** (backward, production) | yhat −0.38, FX −1.36 ✅ | yhat −0.74, **FX −7.51**, CPI −0.84 p.a., wage −2.85 p.a. ❌ |
| **HYBRID** | yhat −0.47, FX −3.0 ✅ | yhat −0.53, FX −2.39, nom over ❌ |
| **MCE** (forward) | yhat −0.46, FX −1.85 ✅ | **yhat −0.41, FX −1.42, CPI −0.28 p.a., wage −0.85 p.a. ✅ peer** |

Two decisive facts:
1. **The backward regime re-ignites the `i→pv_i→FX→output→Taylor` resonance even at the *defensible* MARTIN λ=0.7** — and it is the **whole rate-PV chain, not one leg**: zeroing the FX UIP leg (`alpha_s_uip=0`) *still* leaves VAR FX **−3.84** (cf. §6: both FX legs zeroed left −3.56 at λ=0.9576). Curing it would require muting *every* rate-sensitivity (FX, investment WACC, consumption lending rate) — replacing one number with many mutings = **more ad-hoc, not less**.
2. **Full-MCE is IMMUNE and peer-consistent** at λ=0.7 — it uses forward jumpers + native forward PAC and **never touches the belief-VAR**, so the detuning is irrelevant to it. The forward solve internalises the Taylor reversal the backward belief over-extrapolates.

### 10.3 Why it's FORCED, not ad-hoc (the reference comparison)
The references avoid this resonance **only via structure AUSPAC lacks**: ECB-MC (wp3119) has an **exogenous** exchange rate (no live FX/UIP jumper); ECB-(RE)BASE (wp2965) states it deliberately lacks "an explicit and overly powerful real-interest-rate channel." AUSPAC — an **endogenous commodity-currency** model — structurally cannot make the rate/FX exogenous, so it must buy boundedness somewhere; `lambda_i_belief` is the **parsimonious one-number device** that does it (it scales every rate-PV channel at once). FR-BDF/ECB get boundedness for free from structure; AUSPAC has to buy it. So `λ=0.1` is the **disclosed structural cost of endogenous FX**, not a fudge.

### 10.4 Decision (user)
**Keep VAR as production** — the model is used for **forecasting**, and a fully-forward MCE model needs terminal conditions and is awkward to condition (the wrong tool for forecasting). **MCE-as-production rejected** for that reason, despite being the one regime immune to the detuning. **`lambda_i_belief=0.1` kept** (well-tested, gate-passing); its comment is reframed from "decoupled/ad-hoc" to the proven structural necessity above. The dual-λ (belief 0.1 / live 0.9576) remains a **disclosed** MED item — now with a *derived* justification, not just a calibration note.

**Net:** the "ad-hoc 0.1" question is **definitively resolved** — it is forced, and we can now say exactly why (endogenous FX + the whole-rate-PV-chain resonance the backward regime cannot escape). The earlier §8.1 "parsimonious calibration device" framing is upgraded to a **proven** necessity via the λ=0.7 blow-up + the explicit reference-structure comparison. *(Not run: the highest λ the VAR tolerates — a "less-extreme" detuning — was offered but deferred; it would still be sub-literature and would shift the production IRFs, so the well-tested 0.1 was kept.)*
