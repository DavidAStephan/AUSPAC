# The VAR expectations layer, re-read against FR-BDF, ECB-BASE, ECB-(RE)BASE and ECB-MC

<!-- model-sha1: d701c894777d631d48c0e16848f505c12e1a1f2d | repo-head: 567617b | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-10 -->

Scope: the REGIME=0 backward belief VAR — the insulated `b_*` block in `au_pac.mod:2362-2400`,
the six `dynare/aux/aux_*.mod` companion generators, the frozen `h_pac_*` PAC vectors, the five
`pv_*` present-value literals, `dynare/aux/build_pv_var.m`, `regen_hpac.m`, `check_belief_sync.m`,
and the estimator that mints the whole thing, `data/pac_blocks/estimate_esat_bvar.m`.

Reference reading, first-hand: wp736 §3.1.1 (E-SAT specification and the A/B matrices);
ECB-BASE wp2315 App. A.2 (Base VAR, long-term attractors, final VAR) and App. B.4/D.1;
ECB-(RE)BASE wp2965 §§ on VAR-based vs MCE switching; ECB-MC wp3119 §2.1 (PAC auxiliary VARs)
and §3.5.1 (what the expectations channel does in a monetary shock).

---

## 1. Verdict first

**The architecture is in-family and, in two respects, stricter than the family.** No structural
change is proposed. **The findings are entirely about which of the companion's parameters were
ever measured** — and the answer is that **9 of 17 are calibrations that the artefact was
presenting as posteriors.**

Two things were done this pass:

1. **The owed re-fit is discharged.** The register's largest open estimation item
   (§1.-30, "14 estimators still un-refitted" after the L2 scramble repair) named
   `estimate_esat_bvar` explicitly, and warned that "the ESAT-BVAR belief companion is in
   scope". It has been re-fitted on the repaired layer. **No parameter change is indicated** —
   every one of the 17 moves less than one posterior sd.
2. **The reason it barely moved is itself the finding**, and it is now disclosed rather than
   silent.

---

## 2. Architecture vs the family: what AUSPAC gets right

| feature | FR-BDF (E-SAT) | ECB-BASE | ECB-MC | AUSPAC |
|---|---|---|---|---|
| shared core across blocks | 8-eq core + per-block augmentation | 3-var Base VAR, **block-exogenised** into every equation | policy rate + 2 deflators + 2 gaps, **block-exogenous** | **19-var core, identical across all six generators** |
| one VAR per target | yes | yes | yes | yes (`esat_consumption`, `esat_housing_inv`, `esat_employment`, `esat_business_inv`, `esat_pQ`, `esat_business_inv_m`) |
| real-rate gap in the IS row | `−σ_q(i−π_Q−ī+π̄)` | ECM to attractors | — | `−sigma_q*(b_i_gap−b_pi_au_gap)` — **algebraically identical**, since both legs are already gaps to their endpoints |
| shifting endpoints (Kozicki–Tinsley) | ī, π̄, π̄_ea as separate states | attractors as random walks | — | `ibar`, `pibar_au`, `pibar_us` in the companion; forecast **out** of the gap PV and passed 1:1 (`build_pv_var.m:32-34`) |
| desync guard | — | — | — | `check_belief_sync.m` (3 tiers) + `check_tier3_sync.sh` |

Three points worth recording as strengths, because each was checked and could have failed:

- **The IS real-rate term is exactly FR-BDF's.** wp736 writes `−σ_q(i_{t−1} − π_{Q,t−1} − ī_{t−1} + π̄_{t−1})`; AUSPAC writes `−sigma_q*(b_i_gap(-1) − b_pi_au_gap(-1))`. Because `b_i_gap = i − ī` and `b_pi_au_gap = π − π̄` by construction, these are the same expression. No divergence.
- **The six generators share a bit-identical 19-variable core.** ECB-BASE block-exogenises its Base VAR specifically to "achieve the same dynamics and forecasts … in all equations, strengthening the system properties of the expectation formation" (App. A.2). AUSPAC achieves that more strongly — one companion, not a re-estimated core per block.
- **The agriculture fold is guarded.** The host's belief Phillips loads `(w_qn_nm + w_qn_ag)` on `b_yhat_nm` while the companion loads its pre-carve `w_qn_nm`; `check_belief_sync.m` Tier 1a2 checks `0.583 + 0.0213 == 0.6043` and the 4-way mass `= 1`. This is exactly the class of silent desync that would otherwise be invisible, and it is already caught.

**The one architectural divergence: size.** ECB-BASE's Base VAR is 3 variables and the paper is
explicit that "VARs should be parsimonious"; ECB-MC's is 5; FR-BDF's core is 8. AUSPAC's is 19.
This is not proposed for change here — it is noted because it is the plausible mechanism behind
the register's §5.22 finding that belief states run **12–65× their live counterparts**
(`b_i_gap` s.d. 8.11 %/q, `b_u_gap` 13.06 pp). That finding is diagnostic-only by the register's
own ruling and is **not** reopened here.

---

## 3. The re-fit on repaired data — owed item DISCHARGED

`estimate_esat_bvar.m` reads two series from `l2_data_layer.mat`: `piQ` (the Phillips row's
`alpha_pc` regressor) and `u_hat` (the Okun row's LHS **and** own lag, and the policy row's
contemporaneous regressor). Both were defective in the vintage the shipped companion was minted
on — `piQ` time-scrambled (corr 0.02 vs ABS), `u_hat` two quarters out of step.

Re-fitted on the repaired layer, identical sample (1993Q2–2024Q4, N=127), identical seed:

| param | shipped (2026-07-03) | re-fit (2026-08-10) | move, in post sd |
|---|---|---|---|
| `lambda_q` | 0.6769 | 0.6790 | 0.06 |
| `sigma_q` | 0.0552 | 0.0555 | 0.06 |
| `delta` | 0.0033 | 0.0037 | 0.09 |
| `phi_g_belief` | 0.0284 | 0.0294 | 0.16 |
| `rho_qm` | 0.6301 | 0.6306 | 0.01 |
| `psi_qm_wd` | 0.0467 | 0.0466 | 0.01 |
| `lambda_pi` | 0.2531 | 0.2551 | 0.05 |
| `kappa_pi` | 0.0512 | 0.0516 | 0.04 |
| `alpha_pc` | +0.0010 | **−0.0032** | 0.42 (sign flip) |
| `beta_pc_m` | −0.0003 | **+0.0008** | 0.13 (sign flip) |
| `gamma_oil` | 0.0239 | 0.0235 | 0.11 |
| `rho_u` | 0.9123 | 0.9088 | 0.19 |
| `kappa_okun` | −0.1143 | −0.1207 | 0.67 |
| `alpha_i` | 0.0441 | 0.0433 | 0.10 |
| `beta_u_belief` | 0.0990 | 0.0921 | 0.78 |
| `lambda_q_us` | 0.8954 | 0.8910 | 0.21 |
| `rho_g_belief` | 0.8823 | 0.8824 | 0.01 |

The pattern is coherent: the three `u_hat`-touched coefficients move most (`beta_u_belief` 0.78 sd,
`kappa_okun` 0.67 sd, `rho_u` 0.19 sd) and the two zero-information price legs flip sign around
zero. But **every move is inside one posterior sd, so no transcription is indicated.** The shipped
companion is not materially contaminated. The register item is closed on this evidence.

Artefact: `data/pac_blocks/results_esat_bvar.matport.txt` (regenerated 2026-08-10).

---

## 4. ★★★ The real finding: 9 of 17 "posteriors" are the prior

The re-fit barely moved **because the data were barely being consulted.** The production run
shrinks with `lambda = 0.2`, so the operative prior sd is one-fifth the listed one. For most rows
that is **tighter than the coefficient's own OLS standard error** — at which point the reported
"post mean / post sd" is the prior, dressed as a measurement.

Measured contraction (share of posterior precision contributed by the data) and the flat-prior
estimate on the same design matrix:

| param | eff prior sd | shipped | free OLS | OLS t | **contract** | reading |
|---|---|---|---|---|---|---|
| `delta` | 0.020 | 0.0037 | 0.0031 | 0.86 | **82%** | estimated |
| `psi_qm_wd` | 0.020 | 0.0466 | 0.0066 | 0.69 | **57%** | estimated |
| `phi_g_belief` | 0.010 | 0.0294 | 0.0043 | 0.77 | **51%** | estimated |
| `lambda_q_us` | 0.030 | 0.8910 | 0.9587 | 35.84 | **33%** | estimated |
| `alpha_i` | 0.010 | 0.0433 | 0.0264 | 1.89 | 19% | estimated |
| `lambda_q` | 0.040 | 0.6790 | 0.7042 | 10.44 | 14% | marginal |
| `rho_qm` | 0.040 | 0.6306 | 0.6520 | 9.35 | 13% | marginal |
| `beta_u_belief` | 0.010 | 0.0921 | 0.1013 | 5.27 | 11% | marginal |
| `sigma_q` | 0.005 | 0.0555 | 0.0013 | 0.12 | **9%** | CALIBRATION (already disclosed IMPOSED) |
| `rho_u` | 0.020 | 0.9088 | **0.8003** | **17.76** | **9%** | CALIBRATION |
| `beta_pc_m` | 0.010 | 0.0008 | 0.0310 | 1.41 | **9%** | CALIBRATION |
| `lambda_pi` | 0.040 | 0.2551 | 0.2749 | 2.81 | **7%** | CALIBRATION |
| `kappa_okun` | 0.010 | −0.1207 | **−0.0839** | **−3.22** | **7%** | CALIBRATION |
| `gamma_oil` | 0.004 | 0.0235 | −0.0052 | −0.41 | **5%** | CALIBRATION |
| `rho_g_belief` | 0.020 | 0.8824 | **0.5969** | **8.19** | **4%** | CALIBRATION |
| `kappa_pi` | 0.010 | 0.0516 | **0.1397** | **2.07** | **1%** | CALIBRATION (pure prior) |
| `alpha_pc` | 0.010 | −0.0032 | 0.0425 | 0.51 | **1%** | CALIBRATION (pure prior) |

Bayesian shrinkage is family-standard — ECB-MC estimates its PAC blocks with priors, and the
Minnesota form here is the right one. **The defect is not the method, it is the disclosure.**
`kappa_pi` shipped as "post 0.0512, post sd 0.0099" invites a reader to compute t = 5.2 for a
coefficient the data moved by 1%.

This is squarely the project's own doctrine — *"calibrate only where unidentified — and disclose
when you calibrate"* — and the same failure mode as the `beta_u` provenance correction of
2026-08-09 (`au_pac.mod:1182`, "this is an OKUN-EQUIVALENCE CALIBRATION, NOT an OLS estimate").

**Where prior and data disagree most is persistence — and persistence is exactly what a present
value integrates:**

| belief state | half-life, shipped | half-life, free OLS |
|---|---|---|
| `b_g_gap` | 5.5 q | **1.3 q** |
| `b_u_gap` | 7.2 q | **3.1 q** |
| `b_yhat_us` | 6.0 q | **16.5 q** |
| `b_yhat_nm` | 1.8 q | 2.0 q |
| `b_q_m_gap` | 1.5 q | 1.6 q |
| `b_pi_au_gap` | 0.5 q | 0.5 q |

The two states whose persistence carries the most prior are the two the present values load
hardest. `b_u_gap` is **55.4% of `pv_i`'s variance** (register §5.22); `b_g_gap` carries the
second-largest PV loadings in the model (`pv_i_uip` +0.753, `pv_r_lh_gap` +0.638, `pv_i` +0.568).

---

## 5. ★★ The F5 FX belief state is live-wired and multiplied by ~zero

`b_s_gap` / `b_s_gap_lag` (`au_pac.mod:2370-2374`) share `eps_s` with the live FX shock, so an FX
shock does update beliefs. But **in the host belief VAR they are terminal leaves** — no other
`b_*` equation reads them (the host's `b_pi_au_gap` reads the *live* `pi_m(-1)`, not a belief
import-price state). Their only readers are the frozen literals, and there the loadings are:

| object | `b_s_gap` loading | `b_yhat_nm` loading | ratio |
|---|---|---|---|
| `pv_i_uip` | −2.12e-04 | +3.5395 | **1 : 16,700** |
| `pv_r_lh_gap` | +1.38e-04 | +2.3681 | 1 : 17,200 |
| `pv_yh` | −1.63e-06 | +0.1052 | 1 : 64,600 |
| `h_pac_c` (live `s_gap`) | −4.25e-06 | +2.02e-02 | 1 : 4,760 |

The cause is a single gate. In the companion, `s_gap`'s only outlet is `pi_m`
(`b_pm_s_belief = 54.9`, correctly impact-matched to the live at-the-dock ERPT), and `pi_m`'s only
outlet is `beta_pc_m = −0.0003` — a **pure-prior zero with prior mean exactly 0.0000**, and
wrong-signed. The free OLS on the same design is **+0.0310 (t = 1.41)**: 100× larger and correctly
signed.

So AUSPAC's agents form expectations in which **the exchange rate has no route into expected
inflation.** This is the "built and multiplied by zero" pattern the dwelling-investment pass
flagged (`uc_h_gap`, 2026-08-09) and it is again invisible to every existing guard — nothing in
the battery inspects whether a live-wired channel carries non-trivial weight.

For an economy where ERPT is a first-order channel of the live model, this is a real divergence.
It is **not** fixed here: `beta_pc_m` at t = 1.41 is not significant, and changing it triggers the
full regen cascade. Recorded as the block's principal open item.

---

## 6. Belief policy rule: the long run matches, the speed does not

Worth recording because it could easily have been wrong and is not:

| | belief rule | live Taylor rule |
|---|---|---|
| inflation response, LR | `alpha_i_belief/(1−a1_i)` = **0.289** | `alpha_i_live` = **0.3001** |
| unemployment response, LR | `beta_u_belief/(1−a1_i)` = **0.614** %/q per pp | `beta_u` = **0.644** |
| persistence | `a1_i` = 0.85 (**imposed**, Fix-C) | `lambda_i` = 0.9576 |
| half-life | **4.3 q** | **16.0 q** |

The long-run reaction function agents believe in is, to two figures, the one the model actually
runs. **The divergence is entirely speed** — and speed is what `pv_i` (κ₁₀ = 0.97) integrates, so
the belief long rate under-reacts to policy by construction. `a1_i = 0.85` is a closed Fix-C
ruling (AR(2) kills the long end) and is **not** reopened; it is noted because the term-structure
consequence follows from it mechanically and had not been written down next to the live values.

Also noted: the live model has **no Okun law at all** (`u_gap = −ln_n_level + phi_lfp*lfp_gap`,
`au_pac.mod:2958` — structural). `rho_u_gap` / `okun_coeff` are therefore belief-only objects with
no live counterpart, and their implied long-run elasticity of **−1.32 pp-u per pp-gap** — roughly
3× the conventional 0.3–0.5 — has never been checked against anything.

---

## 7. Smaller observations (recorded, not acted on)

- **The anchors are forecast inconsistently, deliberately.** `build_pv_var.m` zeroes the `ibar`/`pibar` loadings and passes `ibar` through 1:1, i.e. treats the endpoints as random walks (ECB-BASE App. A.2: attractors follow `z* = z*(−1) + ε`). The companion's own laws mean-revert (`lambda_ibar = 0.985`, `lambda_pibar = 0.93`). The imposition is the family-correct choice and makes `pv_i → i_ss` exact; the inconsistency with the companion's own law is worth a comment, not a change.
- **`piQ`, `pi_m`, `dln_pcom` are AR(1) reduced forms in the companion** (`rho_piQ = 0.85` calibrated, `rho_pm = 0.2230`, `rho_pcom = 0.3839`) but read **live** in the host. Currently immaterial because the coefficients that read them (`alpha_pc`, `beta_pc_m`, `gamma_oil`) are all ≈ 0 — but this becomes material the moment §5's `beta_pc_m` question is settled.
- **`check_belief_sync.m` Tier 1a requires `gamma_oil_belief ≠ gamma_oil`** as a "sanity that the suffix matters" test. Since live `gamma_oil = 0`, the free OLS is −0.0052 (t = −0.41), and the shipped value is a 5%-contraction prior, **a guard is currently pinning a coefficient that both the data and the live model put at zero.** If `gamma_oil_belief` is ever set to 0, that guard leg must be retired with it. Flagged in the `.mod`.
- **Sample ends 2024Q4**, capped by `l2_data_layer.mat` (140 obs to 2024Q4) even though the estimation panel now reaches 2026Q1. Extending the L2 layer is a separate, larger job.
- **The estimator's retention-filter companion uses GVA weights for the Okun row** (`wq = [0.583 0.118 0.185 0.093]`) where the model uses employment-relevance weights `w_okun_*`. Affects which draws are retained, not the coefficients. Cosmetic.
- `b_HtM = 0.32` is declared in `aux_consumption.mod` and referenced by nothing there (the aux PAC host has no `b_HtM` leg); `b_HtM` was retired live on 2026-08-09. Dead declaration.

---

## 8. What was changed this pass

**No parameter value moved. No equation changed. The monetary IRF is unmoved**
(`check_bk_var`: `yhat_au` −0.5192 % @Q7, identical to the pre-pass pin).

1. `data/pac_blocks/estimate_esat_bvar.m`
   - **L2 time-integrity guard.** The estimator now refuses to run on a scrambled or displaced
     layer: each L2 series is cross-correlated against an independently dated reference from
     `dataset.csv` over shifts −4…+4, and the run `error()`s if the shift-0 correlation falls
     below a floor or the peak wanders past ±1 quarter. Calibrated against the actual defect:
     repaired `piQ` scores 0.428 at shift 0, a randomly permuted counterfactual scores 0.023 and
     peaks at −1; a 2-quarter-displaced `u_hat` peaks at ±2. This is the guard whose absence let
     the July companion be minted on destroyed data.
   - **Prior-vs-data disclosure.** The artefact now prints the *operative* prior sd (`λ × prior sd`),
     the free-prior OLS estimate and its t, and the posterior contraction, plus an explicit
     `PRIOR-DOMINATED (contract ≤ 10%)` roll-call naming the nine calibrations.
   - **Derived diagnostics.** Belief long-run policy coefficients printed against the live Taylor
     rule; belief half-lives printed against their flat-prior counterparts; the long-run Okun
     elasticity printed with the note that no live counterpart exists.
2. `dynare/au_pac.mod` — **comment-only** provenance corrections on the parameters that were
   tagged `(ESAT-BVAR 2026-07-03)` and are in fact calibrations: the five `b_pi_au_gap` Phillips
   literals (`:1168-1195`), `rho_g_belief` (`:1143`), `okun_coeff` (`:1257`), `rho_u_gap`
   (`:1340`). Each now carries its contraction, its free-OLS counterpart, and — where the
   divergence is material — the PV loadings that make it so. Same pattern as the `beta_u`
   correction at `:1182`.

**Gate evidence.** `check_bk_var` PASS (backward/ss/eig/irf/nom/revert/nonmon all 1);
`export_model_object` regenerated (`d701c894777d`, endo 438 / exo 93 / param 738);
Check E PASS (3 claims); Check I PASS (39 dimension claims); Appendix C/D 9/9 PASS;
Appendix B B1–B6 PASS; `find_dead_names` 0/0/0. Comment-only `.mod` edits, so no regen, no
re-pin and no Tier-3 cycle were required.

---

## 8b. ADDENDUM — ruling 1 was authorised and fired

**Adopted:** `rho_u_gap` 0.9123 → **0.8261**, `rho_g_belief` 0.8823 → **0.7399**. Rulings 2 and
3 below were **not** fired and remain owed.

**How, not just what.** Rather than transcribing the flat-prior OLS values, the fix was made at
source, as a rule the estimator now enforces: **a persistence prior may not be tighter than the
coefficient's own OLS standard error.** The prior *means* are unchanged (they are the incumbent
production values, so the prior remains genuine shrinkage toward the status quo); only the
widths moved, `rho_u` 0.10 → 0.25 and `rho_g_belief` 0.10 → 0.40 at λ = 0.2, which puts the
operative prior sd at or just above each coefficient's own se. Data contraction rises **9% → 33%**
and **4% → 33%**. The system SUR then places them at 0.8261 and 0.7399 — between the old prior
and the raw OLS, which is what honest shrinkage should do. Nothing else was re-transcribed: every
other coefficient moved less than one posterior sd and stays at its shipped value.

**★★★ THE HEADLINE IS A SIGN FIX, NOT A MAGNITUDE.** The shipped production-VAR pin had a 100bp
tightening **depreciating** the AUD (`s_gap` peak **+0.745% @Q20**) while both forward regimes
appreciated (−0.336 @Q4 MCE-side, −0.642 @Q4). The repo's own convention is annotated in the pin
file — `s_gap<0 = appreciation`, with a `[SIGN OK]` assertion that exists for the *commodity*
shock but not the monetary one, which is why this survived. It is now **−0.523% @Q7**: the three
regimes finally agree in sign.

Mechanism, traced rather than assumed. `pv_i_uip` loads `b_u_gap` at **−15.65** — the largest
term in the vector — so a tightening, which raises the belief unemployment gap, eventually drove
the *expected policy path* negative. Firing eps_i = 1 through the host belief block:

| | `pv_i_uip` @Q1 | @Q7 | @Q16 | cumulative 16q |
|---|---|---|---|---|
| old (ρ_u 0.9123) | +0.2157 | **−0.0155** | −0.0672 | **+0.027** |
| new (ρ_u 0.8261) | +0.2413 | +0.0243 | −0.0276 | **+0.644** |

The old belief block had agents expecting a rate rise to be followed by *easing within six
quarters*, because they believed unemployment would stay elevated for 7.2 quarters and the belief
Taylor rule would then cut hard. The cumulative expected-rate PV was ≈ 0, so the sign of `s_gap`
was decided by the tail. At the new persistence the `b_u_gap` leg decays fast enough that the
direct rate leg dominates, and the PV is 24× larger. *(This trace is the belief block in partial
equilibrium — it establishes the ordering and the mechanism, not the full GE sign, which comes
from the gate.)*

**Other measured effects.**

| | before | after |
|---|---|---|
| monetary `yhat_au` trough, VAR | −0.5192 % @Q7 | **−0.5380 % @Q7** |
| monetary `yhat_au` trough, HYBRID | −0.5267 % | −0.5281 % |
| monetary `yhat_au` trough, full-MCE | −0.5031 % | −0.5031 % (unchanged — `b_*` is not built under REGIME=1) |
| monetary `pi_au` peak, VAR | −0.0548 %/q | −0.0431 %/q |
| monetary `i_10y` peak | −0.081 @Q5 | −0.046 @Q5 |
| belief LR Okun elasticity | −1.32 pp-u/pp-gap | **−0.71** |
| `b_u_gap` half-life | 7.2 q | 3.6 q |
| `b_g_gap` half-life | 5.5 q | 2.3 q |
| companion max&#124;eig(Φ)&#124; | — | 0.9850 |

Regime ordering **preserved** (MCE −0.5031 < Hybrid −0.5281 < VAR −0.5380; §11.1 ruling intact),
spread 0.036 → 0.035 pp. The informational VAR/HYBRID sub-rank flipped (`MCE < VAR < HYBRID` →
`MCE < HYBRID < VAR`); that rank is explicitly not ruled.

**Full cascade executed.** All six aux generators synced → `regen_hpac` (6 Dynare mints) →
`patch_hpac('--write')` → `build_pv_var` → `patch_pv('--write')` (all five `pv_*` literals
CHANGED) → `check_belief_sync` **PASS 26/26**.

**Battery, everything green.** `check_bk_var` PASS; `check_bk` HYBRID PASS after the drift
tripwire fired **as designed** (`bk_ok=1` throughout — determinacy never in question, only the
jumper root moved) and was **adjudicated and re-pinned, not widened**: `EIG_PIN.R2`
1.090934522 → 1.090951449 (+1.55e-05 relative, +0.0014% of level), with the cause recorded at the
pin. `DYN_FLAGS="-DREGIME=1" check_bk` PASS, drift −1.74e-10 (correctly unmoved). GN identity
PASS at 2.22e-16. C21 fragility: only the two documented `alpha_c_r` rows fail, as always. C18
fan: pin **inside** the 16–84 band at p55.5. Appendix C/D 9/9 after `make_appendix_tables.py`;
Appendix B B1–B6; Checks E, F (18 → 0 mismatches), I (39); `find_dead_names` 0/0/0. Paper
rebuilds clean.

**Paper updated** (all of it consequential, none cosmetic): §3 expectations gains a new
*"Which companion coefficients are measured, and which are shrinkage"* paragraph with the
contraction roll-call and the sign-fix result; `tab_belief_var_A` re-issued; §11's monetary-peaks
table re-issued (7 rows); the GN table re-issued (ω and GN columns, all five blocks); the regime
ordering, GN range, supply multipliers and 18 pin-derived prose claims updated. The nominal-GDP
decomposition's standing **[unverified]** footnote is **discharged** — re-measured at
−0.813 % @Q7 = −0.559 real − 0.254 deflator, identity residual 5.55e-16, superseding the
2026-07-28 figures whose real leg reconciled with no committed pin.

---

## 9. Owed — the two rulings NOT fired

Both are companion-parameter changes and either triggers the same full cascade just executed for
ruling 1. Ruling 1 is **CLOSED — adopted** (§8b).

2. **`kappa_pi_belief` (5.1182 model units, contract 1%, OLS +0.1397 t = 2.07 → 13.97 model
   units).** The data want a belief Phillips ~2.7× steeper. Against: it contradicts the repo's own
   direct CPI-Phillips estimate (`kappa_pi = −0.015`, t = −0.27 — the standing flat-AU-Phillips
   finding), so the two measurements need reconciling before either is adopted. **Recommend
   adjudicating, not adopting.** Note this one would move the belief Phillips slope, hence the
   belief policy path, hence `pv_i` — i.e. the same transmission the ruling-1 sign fix ran
   through, so it should be tested against the now-corrected FX sign rather than the old one.
3. **`beta_pc_m_belief` (−0.0003, contract 9%, OLS +0.0310 t = 1.41) — the FX gate of §5.** At
   t = 1.41 the estimate does not clear the significance bar, so doctrine does not compel
   adoption; but the shipped value is a *wrong-signed prior at exactly zero*, and it is the single
   coefficient that decides whether the FX belief state does anything at all. **Recommend a scoped
   test**, not a transcription.

**New, owed from this pass:** a **zero-loaded-live-channel guard**. Three cases are now on the
record — `uc_h_gap` (2026-08-09), `beta1_tp` (2026-08-10), and `b_s_gap` here — where a channel
was wired live, passed every gate, and carried a loading of effectively zero. Nothing in the
battery inspects relative magnitude. A guard that flags any live-wired state whose largest
loading in any reader is more than ~3 orders of magnitude below that equation's dominant term
would have caught all three.

**Also owed:** a **sign assertion on the monetary FX response**, mirroring the `[SIGN OK]`
assertion the pin file already carries for the commodity shock. Its absence is the only reason a
wrong-signed production-regime UIP response survived in the published pin file.
