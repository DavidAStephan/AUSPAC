## Appendix C: Growth- and Money-Neutrality Proofs

The model is a pure gap/deviation system (`max|steady_state| = 0`) and is long-run money-neutral by construction (`lambda_hyst = 0`). This appendix collects the algebraic restrictions that deliver neutrality and the simulated confirmation that every nominal *level* — including the exchange-rate-bearing price levels introduced by the FR-BDF pricing port — reverts to its pre-shock value at the H=200 horizon under a monetary shock.

### C.1 PAC equations

At the balanced growth path, the sum of the AR lag coefficients plus the expectations weight ($\omega$, the h-vector sum) plus the error-correction coefficient equals 1. After the P3.6 industry split the three aggregate factor-demand PAC blocks (`pac_pQ`, `pac_n`, `pac_ib`) were retired into a non-mining clone plus a thin mining leg; the surviving PAC blocks (`pac_c`, `pac_ih`) and the non-mining clones key off the non-mining gap $\hat{y}_{nm}$, and the belief-VARs that generate the h-vectors now carry the pair $(\hat{y}_{nm},\, q^{m}_{\text{gap}})$ rather than the single aggregate gap.

| Equation | $b_0$ (EC) | Sum AR | $\omega$ (h-vector) | GN residual | Sum |
|----------|-----------|--------|---------------------|-------------|-----|
| VA price (non-mining) | 0.060 | 0.500 | 0.452 | −0.012 | 1.00 |
| Consumption | 0.060 | 0.149 | 0.678 | 0.113 | 1.00 |
| Business inv (non-mining) | 0.030 | 0.281 | 0.501 | 0.188 | 1.00 |
| Household inv | 0.049 | 0.290 | 0.569 | 0.092 | 1.00 |
| Employment (non-mining) | 0.040 | 0.470 | 0.446 | 0.044 | 1.00 |

The thin mining-investment block (`dln_ib_m`) is a backward error-correction equation, not a PAC block, and so does not enter the growth-neutrality accounting; its capacity ratchet $\Delta\ln \bar{y}^m = \kappa^m_{qk}\,(\Delta\ln k^m_{t-4} + \Delta\text{tfp})$ inherits trend growth one-for-one through $\Delta\ln k^m$ and is neutral by inspection.

### C.2 Demand deflators (FR-BDF two-step error-correction form)

The deflator block is no longer a set of stand-alone IAD identities; under the FR-BDF pricing port each of the eight border/domestic deflators is a two-step Engle–Granger ECM whose long-run target is a weight on FX-bearing price *levels* carried as random-walk accumulators off the gap manifold. The neutrality property is now two-fold: (i) the contemporaneous inflation-type coefficients in each equation still sum to 1 so that a permanent inflation shift passes through one-for-one; and (ii) the error-correction term vanishes identically along any path on which the target level and the realised price level grow at the common trend, so the ECM adds nothing at the balanced growth path. The relevant LR target weights are:

| Deflator (block) | Target level weights | SR pass-through | ECM speed | $\Sigma$ inflation coef |
|------------------|----------------------|-----------------|-----------|--------------------------|
| Consumption (P-A) | $0.77\,p^{Q}_{nm} + 0.23\,p^{M}_{ne}$ | — | $b_{ECM}^{pc}=0.089$ | 1.00 |
| Import, non-energy (P-D) | $0.44\,p^{Q}_{nm} + 0.56\,\text{pcm}_{aud}$ | $b_{sr}^{pm}=0.55$ | $-0.026$ | 1.00 |
| Energy import (P-B) | $0.80\,p^{oil}_{aud} + 0.20\,p^{Q}_{nm}$ | $b_{sr}^{pm,e}=0.80$ | $0.10$ | 1.00 |
| Export (P-E) | $0.32\,p^{Q}_{nm} + 0.68\,p^{oil}_{aud}$ | $b_{sr}^{px}=0.56$ | $-0.035$ | 1.00 |
| VA price ↔ RER (P-F) | $+\theta_{rer}\,(\text{pcm}_{aud,t-1} - p^{Q}_{nm,t-1})$ | — | $\theta_{rer}=0.0067$ | 1.00 |
| Government (P-G) | $0.54\,(\pi^{w}-\Delta\ln\text{prod}) + 0.46\,\bar{\pi}_{au}$ | — | (mechanical) | 1.00 |

Cointegrating EG-ADF statistics for the four new ECMs are borderline ($-1.5$ to $-2.8$ against the $-3.4$ threshold): the $\approx 55$-year foreign-price trend prevents AU data from separating the long-run weights, so the LR cointegrating weights are FR-BDF-anchored while the ECM *speeds* and *short-run* pass-throughs are AU-estimated and (except the export speed, $t=-1.53$) significant.

### C.3 Wage Phillips curve

The constrained wage equation
$$\pi^w_t = \lambda_w\,\pi^w_{t-1} + \gamma_w\,\pi^c_t - \kappa_w\,\widetilde{u}_t + (1-\lambda_w-\gamma_w)\,\bar{\pi}_{au} + (1-\lambda_w)\,\Delta\ln\text{prod} + \varepsilon^w_t$$
imposes $\lambda_w + \gamma_w + (1-\lambda_w-\gamma_w) = 0.0872 + 0.8628 + 0.0500 = 1.00$ on the inflation-type coefficients. The unconstrained AU OLS gives $\lambda_w + \gamma_w = 1.69$ (over-indexed wages), which fails Blanchard–Kahn; the inequality restriction $\lambda_w + \gamma_w \le 0.95$ with non-negativity binds at $0.95$. On the balanced growth path with productivity growth $g$: $\pi^w_{SS} = \pi_{SS} + g$, the $(1-\lambda_w)$ loading on $\Delta\ln\text{prod}$ delivering the wage-share-stable productivity term. With $\gamma_w = 0.8628$ the long-run wage anchor runs predominantly through contemporaneous consumer-price inflation; the explicit anchor weight $(1-\lambda_w-\gamma_w)=0.05$ is small but non-negative, so steady-state wage inflation is pinned at trend CPI inflation plus productivity growth.

### C.4 Money-neutrality of the FX-bearing levels (the key refinement)

The FR-BDF port adds three permanent nominal accumulators off the gap manifold — the foreign-price level `pcm_f_level`, the nominal-exchange-rate level `e_level`, and the world-oil level `p_oil_usd_level` — together with the composite import-price levels they feed (`pcm_aud_level`, `p_oil_aud_level`) and the five deflator-level accumulators (`p_M_ne_level`, `p_M_e_level`, `p_X_level`, `p_C_level`, `pQ_level_nm`). Because the exchange-rate level is built as
$$\text{e\_level}_t = \text{e\_level}_{t-1} + \varepsilon^{e,\text{perm}}_t + (s^{\text{gap}}_t - s^{\text{gap}}_{t-1}),$$
it carries a permanent component *only* through `eps_e_perm` (and the sibling accumulators `pcm_f_level`, `p_oil_usd_level` carry theirs through `eps_pcm_f`, `dln_pcom`), each of which is orthogonal to the monetary shock `eps_i`. Under a monetary shock the only contribution to `e_level` is the cumulated stationary RER gap $\sum_t \Delta s^{\text{gap}}_t = s^{\text{gap}}_{\infty} - s^{\text{gap}}_0$; since $s^{\text{gap}}$ is a mean-reverting AR process ($\rho_s = 0.775$) it returns to zero, so the cumulated deltas net to zero and the FX level is left exactly at its pre-shock value. Consequently every FX-bearing price level reverts and Q200 monetary neutrality is preserved.

Simulated confirmation (`validate_wave1.m` → `validate_wave1_report.txt`), 100bp `eps_i` tightening, H=200:

| Variable | Q40-window trough | qtr | Q200 level (neutrality) |
|----------|-------------------|-----|-------------------------|
| `ln_Q` | −0.11484% | Q10 | +0.00118 ≈ 0 |
| `yhat_au` | −0.07905% | Q10 | +0.00001 |
| `ln_N` | −0.16243% | Q12 | +0.00001 |
| `ln_IB` | −0.46025% | Q14 | +0.00009 |
| `ln_IH` | −0.20124% | Q10 | −0.00005 |
| `pi_au` | −0.02422% | Q8 | −0.00000 |
| `pi_w` | −0.03710% | Q8 | −0.00000 |
| `i_10y` | +0.10439% | Q1 | +0.00002 |
| `s_gap` | −0.98965% | Q8 | −0.00037 |

All real and nominal levels return to $\approx 0$ at Q200; the residual $s^{\text{gap}}@Q200 = -0.00037$ is the numerical tail of the AR decay and confirms the cumulated-delta argument above.

The complementary experiment — a *permanent* depreciation via `eps_e_perm` (`permanent_fx_irf.m` → `permanent_fx_irf_report.txt`, normaliser `e_level @Q200 = 1.00001`) — isolates the pass-through that survives. It is permanent and real-neutral:

| Price level | @Q40 | @Q200 | Pass-through @Q200 |
|-------------|------|-------|--------------------|
| Import (non-energy) `p_M_ne_level` | +0.6107 | +0.5713 | 0.571 |
| Energy import `p_M_e_level` | +0.8049 | +0.8051 | 0.805 |
| Export `p_X_level` | +0.6627 | +0.6880 | 0.688 |
| VA price (non-mining) `pQ_level_nm` | +0.0275 | +0.0253 | 0.025 |
| Consumer `p_C_level` | +0.1647 | +0.1509 | 0.151 |

with `ln_Q @Q200 = +0.00001`, `s_gap @Q200 = +0.00001`, `yhat_au @Q200 = +0.00000`: the real economy is untouched and only nominal levels move permanently. The asymmetry — border ERPT fast and near-complete (import 0.57, energy 0.81, export 0.69) but consumer ERPT genuinely low (0.15, via the $\omega_{pc}=0.23$ import weight in $\pi^c$) — is the documented AU consumer-price fact, now carried correctly rather than washing out to zero as in the pre-port gap deflators.

---

## Appendix D: h-Vector Decomposition

### D.1 Summary

The h-vectors are the PAC expectation loadings extracted from the belief-VAR companion matrix. After the P3.6 split the LIVE belief-VARs carry the pair $(\hat{y}_{nm},\,q^{m}_{\text{gap}})$, and the h-vectors below were regenerated and written back to the surviving PAC blocks and the non-mining clones on that enriched state.

| PAC equation | h-param indices | h-vector sum | GN coeff | Amplification |
|--------------|-----------------|--------------|----------|----------------|
| VA price (non-mining) | [173, 174, 175, 176] | 0.452 | 0.048 | 1.0× |
| Consumption | [153, 154, 155, 156] | 0.678 | 0.173 | 1.84× |
| Business inv (non-mining) | [158, 159, 160, 161] | 0.501 | 0.218 | 1.43× |
| Household inv | [163, 164, 165, 166] | 0.569 | 0.141 | 1.90× |
| Employment (non-mining) | [168, 169, 170, 171] | 0.446 | 0.084 | 1.49× |

Detailed per-state h-vector element weights require extraction from `M_.params` at the h-param indices. The enriched var_model produces h-vectors in which only the target-variable element is materially non-zero in the current Dynare 7.0 implementation (the companion matrix concentrates weight on the target state). The VA↔RER channel (P-F) is deliberately wired as a backward ECM term $+\theta_{rer}\,(\text{pcm}_{aud,t-1}-p^{Q}_{nm,t-1})$ that bypasses the belief-VAR entirely, so it triggers no h-regeneration and does not appear in the table above. Element-level decomposition across the multi-state companion is deferred to future work.

---

## Appendix E: Complete Parameter List

See the comprehensive parameter tables throughout Section 4. A machine-readable list of all **447 parameters** with their values is available alongside the model code at https://github.com/DavidAStephan/AUSPAC. The count grew from the single-sector model's 262 with the industry split (mining supply, non-mining CES re-slice, sector composites) and the FR-BDF pricing port (FX-bearing level infrastructure, eight two-step ECMs). A number of single-sector legacy parameters remain declared but unused after the split — the aggregate `gamma_ulc`/`gamma_uck`, `w_k_m`, and the retired `eps_pQ`/`eps_n`/`eps_ib` paths surface in Dynare's "not used" warning list and are retained only so that the 447-count is reproducible from the declaration block (`au_pac.mod:228–675`).

The four trade long-run elasticities introduced in the Section 4.8 ECM rewrite are summarised here for convenience:

| Parameter | Value | Prior (for re-estimation) | Role |
|-----------|-------|----------------------------|------|
| `beta_m` | 1.50 | Normal(1.50, 0.30) | LR income elasticity of imports (FR-BDF Eq 76) |
| `gamma_m` | −0.40 | Normal(−0.40, 0.20) | LR RER elasticity of imports |
| `beta_x` | 1.20 | Normal(1.20, 0.30) | LR foreign-income elasticity of exports (FR-BDF Eq 71) |
| `gamma_x` | +0.40 | Normal(+0.40, 0.20) | LR RER elasticity of exports |

(The trade-quantity short-run dynamics were re-estimated on seasonally-adjusted rather than ABS-Trend volumes; the SA fix collapses the spurious export/import AR coefficients from $\approx 0.74$/$0.87$ on Henderson-smoothed Trend data to `b1_x=0.092` and `b1_m_ne=0.185`, removing the 11-quarter IRF oscillation. See Appendix Section 7 / the estimation tables.)

---

## Appendix F: Identification analysis

Driver: [`identification_analysis.m`](identification_analysis.m). The project's estimation methodology is single-equation OLS / constrained-OLS on each block (the full-system MCMC layer was retired under Phase L2); the HPD intervals reported below were retained from the earlier MCMC layer and are presented as a posterior-width identification *proxy*, not as the production estimates. Two approaches are reported.

### F.1 Dynare `identification` command — not run

Dynare 7.0's `identification` command requires analytic derivation of the model, which is **incompatible with `diffuse_filter`** — the filter setting used to handle the model's unit-root level accumulators (`ln_Q`, `ln_K`, `ln_C`, and now the FX-bearing `e_level`, `pcm_f_level`, `p_oil_usd_level`, etc.). Running the command produces:

> `ERROR: analytic derivation is incompatible with diffuse filter`

For Iskrev (2010) and Komunjer–Ng (2011) tests we would need either (a) a stationarised version of the model (replacing the level accumulators with their deviations from steady state), or (b) a future Dynare release that supports analytic derivation under diffuse filtering. Neither is in scope; we report the posterior-based identification proxy below instead.

### F.2 Posterior-width-based weak-identification flagging

For each of the 28 parameters carried in the earlier posterior layer, we report the 90% HPD interval (20,000 draws × 2 chains). Absolute HPD width is the headline measure of how much the data constrains the parameter; the normalised width (HPD width / |posterior mean|) is informative only when the posterior is well away from zero.

### Table F.1: Posterior HPD widths

Sorted by absolute width, descending. Parameters at "near-zero" identification are flagged where the posterior mean is essentially zero.

| Parameter   | HPD low | HPD high | width | normalised width |
|-------------|---------|----------|-------|------------------|
| b2_c        | −0.6029 | −0.0504  | 0.553 | 1.67 |
| b3_ih       | 0.0623  | 0.3971   | 0.335 | 1.48 |
| b1_n        | 0.1527  | 0.4848   | 0.332 | 1.03 |
| b1_pQ       | 0.1202  | 0.4512   | 0.331 | 1.14 |
| lambda_w    | 0.1342  | 0.4471   | 0.313 | 1.08 |
| b3_ib       | 0.1629  | 0.4642   | 0.301 | 0.97 |
| b3_c        | −0.0680 | 0.0965   | 0.164 | 8.27 *(mean near zero)* |
| b2_pQ       | −0.0796 | 0.0825   | 0.162 | *huge* *(mean ≈ zero)* |
| b1_ih       | 0.0301  | 0.1888   | 0.159 | 1.38 |
| kappa_w     | 0.0102  | 0.1694   | 0.159 | 1.65 |
| b5_n        | −0.0707 | 0.0885   | 0.159 | 22.06 *(mean near zero)* |
| b1_ib       | 0.0186  | 0.1381   | 0.120 | 1.49 |
| gamma_w     | 0.0796  | 0.1960   | 0.116 | 0.84 *(tightly identified in the posterior layer)* |
| b0_n        | 0.0108  | 0.0976   | 0.087 | 1.52 |
| b0_c        | 0.0231  | 0.0909   | 0.068 | 1.13 |
| b1_c        | 0.0046  | 0.0629   | 0.058 | 1.65 |
| b0_pQ       | 0.0057  | 0.0517   | 0.046 | 1.50 |
| b0_ih       | 0.0065  | 0.0498   | 0.043 | 1.50 |
| b0_ib       | 0.0050  | 0.0317   | 0.027 | 1.42 |

**Findings**:

1. **`gamma_w` is tightly identified in the posterior layer** (90% HPD [0.080, 0.196], width 0.12, normalised width 0.84). The data sharply distinguish a moderate contemporaneous CPI passthrough from larger values. The *production* constrained-OLS value is higher ($\gamma_w = 0.8628$, with $\lambda_w + \gamma_w$ pinned at the BK-stabilising bound of 0.95; see Appendix C.3): the posterior layer and the constrained OLS answer different questions, the former locating the unconstrained mode and the latter imposing the over-indexation cap, but both agree that the wage-anchor weight on contemporaneous CPI is the dominant long-run channel.

2. **Three "near-zero" parameters** show large *normalised* widths (`b5_n`, `b2_pQ`, `b3_c`) but small *absolute* widths (≤ 0.16). The data sharply identify them at zero — the AU output gap has no direct cyclical accelerator on either employment growth or VA-price inflation (the "AU flat Phillips" finding, where the output-gap, VA, and import channels in the single-equation CPI Phillips are all insignificant), and the output-gap channel into consumption is essentially absorbed by the rate channel `b2_c`. This is sharp identification at zero, not weak identification.

3. **`b2_c` (consumption interest-rate channel)** is the structural parameter with the widest absolute HPD: [−0.61, −0.05]. The data identify the sign (negative — rate hikes depress consumption) and significance, but the magnitude is uncertain over nearly an order of magnitude. External RBA OIS-surprise data (Bishop–Tulip 2017; Beechey–Wright 2009) would sharpen this.

4. **The five PAC EC speeds** (`b0_pQ`, `b0_c`, `b0_ib`, `b0_ih`, `b0_n`) are tightly identified with normalised HPDs around 1.0–1.5. Posteriors are all in the 0.02–0.07 quarterly range, broadly consistent with the production OLS EC speeds (the VA-price and consumption ECM speeds re-estimated higher on the SA-fixed data layer; see the estimation tables).

5. **Shock standard deviations**: `eps_ih` and `eps_n` have the widest HPDs proportionally ([0.55, 2.23] and [0.12, 0.79]). The wide HPD for `eps_n` is a by-product of `b5_n` being identified at zero — most of the employment-equation residual variance is absorbed by `eps_n` rather than apportioned across structural channels.

<!-- ![Posterior densities for 28 parameters](identification_prior_posterior.png) — MCMC artifact, dropped under Phase L2 OLS methodology -->

*Figure F.1: Posterior densities (blue) from the earlier MCMC layer, with posterior mean (red dashed) and posterior mode (green solid). Most posteriors are unimodal and roughly symmetric; `eps_ih` and `eps_n` are the only parameters showing notable asymmetry consistent with weak identification.*

### F.3 What a future Dynare run would add

Given a stationarised version of the model without `diffuse_filter`, the following diagnostics would be available:

- **Iskrev (2010) rank test** at the estimated point (yes/no on local identification);
- **Komunjer–Ng (2011) test** for structural identification of the linear DSGE under partial-information assumptions;
- **Identification strength** (moment-condition based) for each parameter;
- **Pairwise collinearity matrix** — which parameter pairs are near-perfectly correlated under the model's mapping from parameters to moments, flagging redundancies the HPD-width approach cannot detect (a non-trivial concern after the FX-bearing-level additions, where the LR cointegrating weights of the new ECMs are FR-BDF-anchored precisely because AU data cannot separate them — see Appendix C.2).

These remain pending future work; the HPD-width proxy here is sufficient to flag which parameter magnitudes are well determined and which would benefit from additional data.

---

## Appendix G: Business Investment Exploration (the wp1044 PAC rejection on AU data)

This appendix tabulates the 11 specification variants of wp1044 Eq 46 tested in Phase L2 P1c, summarises the diagnostic for each, and lists the corresponding `data/pac_blocks/` artefact. The full prose narrative is in [`PAC_BI_AU_EXPLORATION.md`](../PAC_BI_AU_EXPLORATION.md) (10 sections); this appendix is a deliberately compact, self-contained summary. The rejection is stable across the industry split: the PAC structure is rejected both on the aggregate non-dwelling GFCF series *and*, separately, on the ex-mining (non-mining) business-investment series introduced by the split (see Section G.6).

### G.1 The structural restriction in question

wp1044 §3.5.3 Eq 46 specifies the business-investment PAC equation. The FOC of the agent's quadratic-cost minimisation gives four PV terms with structural coefficients:

- $\mathrm{PV}(\Delta\hat{q})_{t|t-1}$ at coef **+1** (market VA gap growth)
- $\mathrm{PV}(\Delta\bar{q})_{t|t-1}$ at coef **+1** (market VA trend growth)
- $\mathrm{PV}(\Delta\log\hat{r}_{KB})_{t|t-1}$ at coef **−σ** (user cost gap growth)
- $\mathrm{PV}(\Delta\log\bar{r}_{KB,t-1})_{t|t-1}$ at coef **−σ** (user cost trend growth)

where $\sigma = \sigma_{CES}$. These coefficients are structural identities of the wp1044 model, not free parameters. wp1044 reports them as exactly +1 and −σ in the fitted equation (Table 3.5.13), with $R^2 = 0.83$ on French data.

### G.2 Variant table

All variants estimated on the same AU 122-obs sample (1993Q2–2023Q3), `dln_ib` = 100·Δlog(au_gfcf_nondwelling) as LHS, $\sigma_{CES} = 0.5366$ (AU labour-FOC). wp1044 BI ingredients: ECM on $\log(I^*_B/I_B)$, depth-2 lags, the 4 PV terms above, derived growth-neutrality $(1-\beta_1-\beta_2-\omega)(\Delta\bar{q}_{t-1} + \Delta\log\bar{r}_{KB,t-1})$, $\beta_3$ on synthetic df gap (= c + h_inv + exports), $\omega=0.35$ calibrated, 3 COVID dummies (d_20Q1, d_20Q2, d_20Q3).

### Table G.1: Eleven specification variants of wp1044 Eq 46 on AU data

| Variant | Spec | $R^2$ (raw) | Verdict |
|---------|------|-------------|---------|
| baseline (`estimate_pac_business_inv.m`) | strict wp1044 PAC | 0.09 | Coefficients hit clamps; barely any structural signal |
| v1 (`estimate_pac_business_inv_au.m`) | strict PAC + 10 AU dummies (GST, GFC, mining-boom phases, COVID) | 0.11 | Dummies don't penetrate the over-fit PAC structure |
| v2 (`estimate_pac_business_inv_au_v2.m`) | pre-residualise dummies, then PAC on residuals | −23.7 | Two-stage approach inconsistent; PV depends on un-cleaned VAR |
| v3-A (`estimate_pac_business_inv_au_v3.m`, Variant A) | **PV regressors with FREE coefficients + dummies** | **0.53** | Best fit; **PV(Δq̂) coef = −5.03 → PAC structurally rejected** |
| v3-B | strict PAC + dummies, single shot | −2.20 | Single-shot doesn't fix the wedge |
| v3-C | strict PAC + dummies, iterative, looser clamps | −67.0 | Diverges; $\beta_1$, $\beta_2$ hit clamps |
| v4 (`estimate_pac_business_inv_au_v4.m`) | combined PV at coef = +1 (sum) + dummies | −33.0 | Weaker structural restriction still fails |
| v5 (`estimate_pac_business_inv_au_v5.m`) | strict PAC + dummies + ToT + 3-segment piecewise trends | −10.7 | $R^2_{adj} = 0.73$ but raw $R^2 = -10.7$; wedge persists |
| v6 (`estimate_pac_business_inv_au_v6_tot.m`) | **Option 2: replace q (market VA) with $q_{AU}$ (ToT-augmented target)**, strict PAC + dummies | −39.1 | Even with commodity-augmented target, strict PAC fails |
| wp736 (`estimate_pac_business_inv_wp736.m`) | wp736 Eq 64 (2019 simpler 2-PV form) + dummies | −0.75 | The pre-COVID original spec also fails on AU |
| simplified (`estimate_pac_business_inv_simple.m`) | drops PV machinery: just lags + ECM + Δdf gap + dummies | 0.33 | $\beta_1=0.23 \approx$ wp1044's 0.33; $\beta_3=0.82 \approx$ wp1044's 0.69. **No PAC structure** but a useful reduced-form benchmark |

### G.3 The killer diagnostic from variant v3-A

When the four PV regressors are estimated as free OLS regressors on AU data (v3-A, the highest-$R^2$ variant), the structural restrictions are flatly rejected:

| PV term | wp1044 imposed | v3-A AU free-OLS | Diagnostic |
|---------|----------------|------------------|------------|
| PV(Δq̂) | **+1.00** | **−5.03** | **WRONG SIGN, 5× wrong magnitude** |
| PV(Δq̄) | +1.00 | +2.77 | Right sign, 2.8× wrong magnitude |
| PV(Δlog r̂_KB) | −σ = −0.54 | −1.25 | Right sign, 2.3× wrong magnitude |
| PV(Δlog r̄_KB) | −σ = −0.54 | +0.001 | Wrong sign, magnitude near zero |

The PV(Δq̂) lead-coefficient mismatch (−5.03 vs +1.00) is the structural killer: AU business-investment agents respond to forward-looking market-VA-growth expectations in the *opposite* direction from wp1044's FOC prediction, and with 5× the magnitude. No subset of the FOC restrictions is satisfied by the data.

### G.4 The variant v6 (Option 2) diagnostic

The most plausible alternative to "AU agents are different" is that AU business-investment agents respond to a *different target* than wp1044's market VA — specifically, the commodity-augmented terms-of-trade target $q_{AU}$. Variant v6 tested this by replacing $q$ with $q_{AU} = q + 0.18 \cdot \log(ToT)$ in the LR target and re-running the PV decomposition with free coefficients:

| PV term | Option-2 v6 AU free-OLS | wp1044 imposed |
|---------|--------------------------|----------------|
| PV(Δq_AU_hat) | **−0.11** | (would be +1 if Option 2 held) |
| PV(Δq_AU_bar) | +0.30 | (would be +1) |
| PV(Δlog r̂_KB) | −0.27 | −σ = −0.54 |
| PV(Δlog r̄_KB) | +0.025 | −σ = −0.54 |

The PV(Δq_AU_hat) ≈ 0 result tells us: **changing the target variable does not rescue PAC**. AU business investment does not respond to forward-looking expectations of EITHER market VA OR terms-of-trade with the structural FOC coefficient. Option 2 is empirically rejected and is not pursued further.

### G.5 The Option 1 hybrid calibration adopted

Path-forward decision: import the BI deep parameters from wp1044 Table 3.5.13. These remain the LIVE production values (`au_pac.mod`):

```matlab
b0_ib    = 0.096;   // wp1044 Table 3.5.13 (overrides Phase V writeback 0.0181)
b1_ib    = 0.33;    // wp1044 Table 3.5.13 (overrides 0.0809)
b2_ib    = 0.11;    // wp1044 Table 3.5.13 (overrides 0; depth-2 PAC)
b3_ib    = 0.69;    // wp1044 Table 3.5.13 (overrides 0.3120; coef on Δdf gap)
omega_ib = 0.35;    // already at wp1044 value
// sigma_ces already at 0.5366 (AU labour-FOC, matches wp1044's 0.50)
```

The wp1044 PAC structural form (coef = +1 on PV, coef = −σ on user-cost PV) is preserved verbatim in the simulation; only the deep parameters are imported. AU-specific BI dynamics enter via:

- the AU-driven E-SAT VAR state propagating into BI's PAC expectation (now carrying the $(\hat{y}_{nm},\,q^m_{\text{gap}})$ pair after the split);
- the AU-estimated other PAC blocks feeding BI through the GDP identity / demand block;
- AU-sized shocks (`stderr eps_ib` AU-estimated);
- AU-specific commodity / mining-cycle shocks flowing through trade and the deflator block.

This is the standard small-open-economy approach when local data identifies poorly: the deep parameters are borrowed from a larger / better-identified economy and the country-specific dynamics enter through the rest of the model. See [`PAC_BI_AU_EXPLORATION.md`](../PAC_BI_AU_EXPLORATION.md) for the complete saga.

### G.6 The split confirms — not rescues — the rejection

The industry split provided the natural test of the "mining-sector dominance" hypothesis (Hypothesis B): split AU business investment into mining and non-mining components and re-test wp1044 Eq 46 on the cleaner non-mining (ex-mining) series. The result is that the **non-mining series also rejects the PAC structure**, so the rejection is not an artifact of the mining capex cycle contaminating the aggregate. Accordingly, the non-mining business-investment block in the production model retains the wp1044 calibration rather than an AU-estimated PAC, and the mining leg is handled by a separate thin, rate-insensitive error-correction equation (`dln_ib_m`, ECM speed $b_{0,ibm}=0.141$, rate sensitivity $\sigma_{ibm}=0$ — mining capex is rate-insensitive on AU data; capacity ratchet $\kappa^m_{qk}=0.51$ delivering decreasing returns the PEER-A way). A future extension could (i) lengthen the AU sample by splicing pre-1993 ANA data; (ii) extend the equation with a Bernanke–Gertler–Gilchrist financial-accelerator shock (the leverage-based accelerator now in the financial block is a partial step); (iii) test wp1044 on a longer FR sample to verify the mechanical sample-length effect.
