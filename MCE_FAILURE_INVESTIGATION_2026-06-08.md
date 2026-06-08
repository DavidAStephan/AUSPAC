<!-- Generated 2026-06-08 by an ultracode multi-agent workflow (29 agents, wf_7eafdbdc-5e5):
     6 evidence readers over ecb-mc.pdf App E/F/B/C/D + au_pac.mod, 5 diagnostic dimensions
     each adversarially verified by 3 lenses (ecb-mc fidelity / auspac fidelity / skeptic),
     completeness-critic + final revision. Every load-bearing claim re-verified vs the raw
     PDF and dynare/au_pac.mod this session. -->

# Why Model-Consistent Expectations (MCE) Do Not Work in AUSPAC — with reference to ECB-MC (wp3119) Appendix E/F

---

## 1. Bottom line

The single most important reframe is this: **full MCE is not the operating mode of the PAC/ECB-MC model family at all.** The shipped, production ECB-MC model — the actual coded German block in Appendix E (`references/ecb-mc.pdf` pp.69–81) — contains **zero forward leads, zero `E_t`/`lead(` operators, and over 540 backward lags**; every "expectation" is a frozen-coefficient projection of a separately-estimated VAR onto contemporaneous and lagged data, simulated by *"Dynare solution routines for backward-looking models"* (PDF p16). Full MCE appears in ECB-MC only as a one-sentence *"can also be… in a model-consistent manner"* aside (PDF p15), never run, with genuine forward-RE IRFs deferred to a *"forthcoming companion paper"* (PDF p29, fn.12). AUSPAC's verdict — VAR = production, full-MCE = diagnostic — therefore **replicates ECB-MC's own engineering choice rather than falling short of it.**

**Scope of "production," stated up front (this is the real headline).** The trending-`dl` rebuild buys two things — ECB-BASE faithfulness and a **sane monetary IRF** (100bp shock: yhat_au −1.40%, s_gap −0.39%) — and it buys them *at the cost of all non-monetary IRFs*. The shipped VAR-`dl` production model is **gate-validated on the 100bp monetary shock only**; its fiscal, commodity and foreign-demand responses blow up catastrophically and **regime-agnostically** (VAR ≈ O2 ≈ full-MCE), so they are diagnostics, not production output (§4(b2), §6). A careful reader should therefore not read the "MCE-fails" thesis as implying a globally-validated production model: the MCE-vs-VAR question is the *expectations-architecture* axis, and on that axis AUSPAC is faithful; the *shock-coverage* axis is a separate, openly-disclosed limitation (paper §7.5).

Mechanically, when AUSPAC *does* run full MCE on its trending-`dl` core, it breaks down for two distinct reasons: (i) for the **monetary** shock, forward present-value jumpers geometrically sum a near-unit-root *live* policy rate, and (ii) for **non-monetary** shocks, the trending-`dl` near-unit-root accumulators integrate persistent demand **regime-agnostically** (VAR, O2 and full-MCE blow up identically; e.g. a shock-normalized 1% GDP government shock drives ln_Q **+116.9%** / yhat_au **+72.9%** @Q13 under *every* regime). AUSPAC is the *more transparent* member of the family: it ran the experiment ECB-MC only theorized about, and proved why backward-VAR is the right default for expectations even though the trending-`dl` accumulator problem leaves non-monetary shocks unresolved.

---

## 2. What ECB-MC actually does (Appendix E/F + B/C)

### 2.1 The PAC equation has exactly one forward term — over *target changes*, conditioned on *t−1*

The behavioural PAC equation (Eq.(1), PDF p14 / printed p13) is, as the paper prints it:

> Δx_t = a0(x*_{t−1} − x_{t+1}) + Σ a_i Δx_{t−1} + E_{t−1} Σ_{j=0}^∞ d_j Δx*_{t+1}
> *"The term E_{t−1} Σ d_j Δx*_{t+1} represents the expectations of weighted changes in future targets with d_j being weights on the forward-looking terms."*

Two structural facts (the printed indices `t−1`/`t+1` in the sums are the paper's own typesetting errors for `t−i`/`t+j`): the only forward object is the expectation **over future changes in the TARGET x\*** (not the variable x itself), and it is conditioned on the **t−1** information set. This is the kernel both expectation modes operationalize.

### 2.2 The duality is asymmetric — VAR is primary, MCE is the "Moreover" aside

The VAR branch is described first and operationally (PDF p15): *"future values of the lead variables are replaced by forecasts from a VAR model and the model is then simulated… This design may be interpreted as a limited form of rational expectations."* MCE follows only as a secondary rewrite (PDF p15): *"Moreover, PAC expectations can be conformably rewritten so that the model can also be simulated using standard techniques for simulating models with forward-looking terms in a model-consistent manner (rational expectations) or as a combination of the two."*

The **decisive disambiguator is the simulation engine** (PDF **p16**, printed footer p15): *"Model simulation is carried out using specific Dynare solution routines for backward-looking models."* A backward solver cannot solve forward jumpers — this single sentence proves the shipped engine is the VAR branch. (For the record: this sentence is on PDF **p16**, not p15; PDF p15 contains the "can also be simulated… model-consistent" sentence. Both re-verified directly against the PDF.)

### 2.3 Appendix E contains NO forward leads — the shipped model is 100% backward

Re-counted directly off the PDF (pp.69–81) in this session:

| Token | Count |
|---|---|
| forward leads `(+digit)` | **0** (exact) |
| `lead(` | **0** (exact) |
| `E_t` / `EXPECT` | **0** (exact) |
| backward lags `(-digit)` | **over 540** (~545–560; regex/page-boundary sensitive) |
| `var_expectation_model_*` | **296** (exact) |
| `h1_pac_*` | **168** (exact) |
| `growth_neutrality_correction` | **7** (exact) |

(The backward-lag count is sensitive to whitespace/page-boundary handling — direct extractions yield 545–560 depending on method; "over 540" is the safe statement. The four exact-zero/exact-count rows are method-invariant. The qualitative claim — hundreds of lags versus zero leads — is rock-solid.)

Every shipped "expectation" loads only contemporaneous and lagged data, via two backward constructions:

- **`*_PAC_PE` objects** — frozen `h1_pac_*` weights on `(-1)`/`(-2)` lags of the auxiliary-VAR core variables. The actual coded tokens are exactly `DE_CONS_PAC_PE`, `DE_RESIDENTIAL_PAC_PE`, `DE_HOUSEPRICE_PAC_PE`, `DE_LABOUR_PAC_PE`, `DE_PROPERTY_PAC_PE` (App F). (Business investment is *not* coded under a `*_PAC_PE` name — there is no `DE_BUSINESS_PAC_PE` token in Appendix E.) Example, verified verbatim: `DE_CONS_PAC_PE` feeds `diff(log(DE_HH_COR)) = de_gamma_cons*(de_ecm_pac_cons*ECM(-1) + …diff(…(-1)) + DE_CONS_PAC_PE + pac_consumption_pac_growth_neutrality_correction*DE_H_Q_YER400(-1)) + …` (App E, PDF p72–73).
- **`*_VE` objects** — `var_expectation_model_*` frozen weights on period-0 and period-(−1) regressors. Long-horizon ones are discounted by a **closed-form** factor: `U2_STN_E10Y = 1/(1+maturity_val)*U2_STN_E10Y_VE` (App E, verified verbatim) — a geometric sum evaluated **once**, never a recursive model lead. Consumption: `DE_G_VYER = (1-de_beta_discount_cons)*DE_G_VYER_VE`.

### 2.4 The growth-neutrality correction strips the deterministic trend out of the PAC sum — the structural device behind "trend outside the expectation"

Each of the 7 `growth_neutrality_correction` terms multiplies a **lagged trend-target `_T` random-walk object** (e.g. `DE_BU_OITR_T(-1)`, `DE_H_Q_YER400(-1)`, `DE_Q_TAU(-1)`). The trending target therefore enters the PAC **only backward**, neutralizing the equation's own deterministic trend so the forward sum never operates on a trending level. **This is the Appendix-E mechanism that lets ECB-MC keep a TRENDING target while the forward present-value sum operates only on the bounded GAP** — i.e. it is the structural realization of the §5 framing "ECB-MC puts the trend OUTSIDE the expectation." It is the direct ECB-MC analogue of what AUSPAC's de-drift infrastructure (levels-conversion Phase 3) attempts to retrofit, and its presence in the shipped equations is what makes ECB-MC's `(I−βΦ)⁻¹` operator bounded by construction.

### 2.5 Estimation: VAR estimated separately and frozen; PAC by non-linear least squares

The VAR is estimated **separately** (Bayesian SUR, 1996Q1–2018Q4, priors from ECB-BASE; App B.3) then *"the estimated VAR is an input into the estimation of the PAC equations, whereby the expectation terms depend non-linearly on the coefficients of the underlying VAR model"* (PDF p15). The App C estimation note (appearing across the Consumption / Imports / Exports tables, **PDF pp.59/61/62/63**) states the SEs are reported *"according to the linear OLS at the last iteration taking the expectation term as given."*

> *Precision caveat:* the App C "as given" phrase governs **standard-error reporting**, not the point-estimation method — PAC point estimates are obtained by **non-linear least squares** because the expectation is non-linear in the VAR coefficients (PDF p16). The architecturally load-bearing claim is the one that survives this: the VAR companion is **estimated separately and frozen** into fixed coefficients for the backward simulation engine — never co-solved with the live structural Jacobian. (The four-page enumeration of the App C note is verifier-sourced; the phrase is directly confirmed on PDF p60, and is more pervasive than a single page.)

### 2.6 The unit root lives OUTSIDE the gap VAR — the three taming devices

The Base VAR (Eq.(66), App B, **PDF p57** / printed p56) is in gap form:

> Δz_t = Λ0(z_{t−1} − z*_{t−1}) + Σ Λk Δz_{t−k} + ε_t … *"The Base VAR does not contain any constant terms."*

It is kept bounded by three devices, all verbatim on PDF p57:
1. **Imposed-stable companion**: *"Assuming the VAR is stable… VAR-based forecasts will converge to the long-term expectations."*
2. **External random-walk anchors carry the unit root**: *"the long-term targets follow a random walk process, z*_t = z*_{t−1} + η_t, while the long-term target for the output gap is fixed at zero,"* with inflation/rate anchors *"sourced from Consensus Forecasts and interest rate swaps."*
3. **No constants** — the deterministic trend is stripped out (the growth-neutrality correction is the in-equation residual of this).

### 2.7 No live forward UIP/FX jumper anywhere

UIP is imposed only as a **long-run AR(1) property** on demeaned foreign asset/liability rates: `IRFA = cFA + β_ifa·RUS10Y`, with `cFA_t = 0.99·cFA_{t-1}` (App A, NFA subsection, **PDF p55** / printed p54, eqs.64–65, fn.22), *"implying the interest rate parity in the long run."* The nominal exchange rate is **exogenous** in the single-country forecasting version — confirmed directly by the App E *"List of Exogenous Variables"* (PDF p81), which lists `U2_EXR` and `U2_STN` as exogenous. ECB-MC thus contains **no model-consistent UIP jumper to explode** — which is precisely AUSPAC's `pv_i_uip` pathology.

### 2.8 All published IRFs are partialized, VAR-expectation BMEs

The monetary transmission is attributed explicitly to *"a small-scale Vector Autoregression (VAR) system… A rise in the short-term rate negatively impacts the expected output gap, which subsequently reduces the present value of expected household income"* (PDF p30). All five shock responses (Figs 9–13) are Basic Model Elasticities with policy partialized: *"policy variables—namely the monetary policy rule, exchange rate dynamics, and fiscal policy rule—are held constant"* (PDF p28). Standard RE/endogenous-policy IRFs are deferred (PDF p29, fn.12): *"Only in that extended setting IRFs can be meaningfully interpreted, while in a forecasting mode… they would not make much sense."*

**Crystal-clear summary of §2: Appendix E contains no forward leads. ECB-MC, as shipped, never runs MCE.**

---

## 3. What AUSPAC's full MCE does differently

AUSPAC forms expectations through **5 present-value objects**, each carrying a **dual** definition selected by a per-object preprocessor switch `PVMODE_{yh,ugap,i,iuip,rlh}` (`dynare/au_pac.mod` REGIME header L4–44).

### 3.1 The VAR branch — AUSPAC's faithful mirror of ECB-MC App E

`@#if PVMODE_x==0`: each PV is a **frozen-h, backward** read of the lagged shadow belief-VAR state `b_*(-1)`. The literals are generated offline by `dynare/aux/build_pv_var.m:54`:

```
h = wt * (e_flow' / (eye(k) - beta*Phi)) * Phi;
```

This is the **literal implementation of ECB-MC's (I−βΦ)⁻¹ geometric sum** on the `esat_consumption` belief companion — the explicit closed form of ECB-MC's "d_j weights depend non-linearly on the VAR coefficients." Example (`au_pac.mod:2365`, the UIP object in the VAR branch):

```
pv_i_uip = +0.117830865158*b_yhat_nm(-1) + … +0.102395809629*b_i_gap(-1) + …;  // FULL P0: belief rate 0.1
```

### 3.2 The MCE/jumper branch — genuine in-model `(+1)` leads

`@#else`: each PV becomes a forward Blanchard-Kahn jumper, the recursion `pv = (1−disc)·driver + disc·pv(+1)` — the closed form of `pv = (1−disc)·Σ_j disc^j E_t driver_{t+j}`:

| object | line | jumper | disc |
|---|---|---|---|
| `pv_u_gap` | 2217 | `(1-beta_w)*u_gap + beta_w*pv_u_gap(+1)` | `beta_w=0.98` |
| `pv_yh` | 2249 | `(1-beta_c)*yhat_au + beta_c*pv_yh(+1)` | `beta_c=0.95` |
| `pv_r_lh_gap` | 2258 | `(1-beta_c)*(…real rate gap…) + beta_c*pv_r_lh_gap(+1)` | `beta_c=0.95` |
| `pv_i` | 2328 | `(1-kappa_10)*i_au + kappa_10*pv_i(+1)` | `kappa_10=0.97` |
| `pv_i_uip` | **2367** | `(i_au - ibar) + beta_uip*pv_i_uip(+1)` | `beta_uip=0.92` |

**`pv_i_uip` is the worst case**: it has **no `(1−disc)` prefactor** (driver weight = 1.0, `build_pv_var.m:42`), so it is the *un-discounted* level-UIP cumulant `Σ_j beta_uip^j E_t(i_au−ibar)_{t+j}`.

### 3.3 The dual definition makes the contrast precise

The VAR branch and the jumper branch are **the same object** — `pv = (1−disc)·(I−disc·Φ)⁻¹·driver`. They differ only in **which dynamics Φ the geometric sum runs over**:
- **VAR branch**: the *frozen, tamed belief companion* — its rate row `b_i_gap` uses `lambda_i_belief=0.1` (`au_pac.mod:1647`), decoupled from the live rule.
- **Jumper branch**: the *live structural Jacobian*, in which the policy rate is near-unit-root (`lambda_i=0.9576`, the live Taylor rule).

What ECB-MC does outside the structural model (frozen projection of a separately-tamed companion), AUSPAC's full MCE attempts inside it (genuine `(+1)` leads over live dynamics), **on top of free unit-root accumulators** (`nfa_gdp`, price/quantity levels).

---

## 4. The failure mechanisms

> **A necessary scope statement up front:** the PV/UIP-jumper mechanism in §4(a) is the differentiating mechanism for the **monetary** shock under full MCE. For **non-monetary** shocks the trending-`dl` core blows up **regime-agnostically** — see §4(b2). These are distinct, and the report keeps them separate.

### (a) The present-value / UIP geometric-sum explosion (monetary shock)

**Chain of causation.** Solving `pv = (1−disc)·driver + disc·E_t[pv(+1)]` forward gives `pv = (1−disc)·Σ disc^j E_t driver_{t+j}`. If the driver follows `x_t = Φ x_t`, the sum collapses to `(I−disc·Φ)⁻¹`. The dominant driver is the policy-rate gap `i_gap = lambda_i·i_gap(-1) + … + eps_i` with `lambda_i=0.9576` (`au_pac.mod:1859, 1023`). For the un-prefactored UIP cumulant the scalar gain is `1/(1−disc·lambda)`:

- **UIP**: `1/(1−0.92·0.9576) = 8.403` (verified by arithmetic).
- `pv_r_lh_gap`: `(1−0.95)/(1−0.95·0.9576) = 0.554` (≈ observed 0.526).
- `pv_i` (long rate): `(1−0.97)/(1−0.97·0.9576) = 0.422`/period, feeding `i_10y = pv_i + tp` 1:1.

This loading then hits large structural semi-elasticities: `s_gap = rho_s*s_gap(-1) − alpha_s*pv_i_uip + …` (`alpha_s=0.15`, `au_pac.mod:2371`); consumption via `alpha_c_r=-0.95` on `pv_r_lh_gap` (`au_pac.mod:1697`). The result: full MCE on the trending-`dl` core → **yhat_au −4.1%, s_gap −99%, nfa diverging**, while remaining **BK-determinate** (`n_exp=5`, `max|eig|=1.087`). The catastrophe is a **resolvent pole** (`1/(1−disc·lambda)` near-singular), not an eigenvalue > 1 — which is exactly why the model solves yet the IRF is catastrophic.

**Two critical clarifications.**

1. **The +8.025 / +0.102 number belongs to the VAR (backward, frozen-h) branch, NOT the forward jumper.** Verified directly: `au_pac.mod:2365` (the VAR-belief branch, guarded `@#if PVMODE_iuip==0`) carries the literal `+0.102395809629*b_i_gap(-1)` — the **tamed** value after the `lambda_i_belief=0.1` re-spec. The pre-respec value was `+8.025` (`1/(1−0.92·0.9576)≈8.40`, an `(I−βΦ)⁻¹` artefact of the near-unit-root *belief* rate). The forward jumper at `au_pac.mod:2367` carries **no such static literal** — its effective response is solved endogenously by the saddle path. The correct statement: the **same `(I−disc·Φ)⁻¹` arithmetic governs both branches**; the `+8.025` was *observed in the VAR branch* (where the belief rate was still 0.9576). The scalar `8.40` and the empirical full-matrix `8.025` agree to ~5% because cross-couplings in the full companion shave the pure-`lambda_i` path — they are **not an exact identity**, despite the project docs' shorthand `+8.025 = 1/(1−0.92·0.9576)`.

2. **The amplification factor is regime-specific.** The often-quoted **~194×** is `12.31% / 0.064%` — the **pure-VAR (REGIME=0) yhat** over the legacy all-`ll` hybrid. The **full-MCE/legacy-hybrid** ratio is `4.10/0.064 ≈ 64×`. Reserve 194× for the pure-VAR case it actually measures.

**The cure is asymmetric, and that asymmetry is the point.** Re-specifying `lambda_i_belief=0.1` collapses the VAR-branch loading `8.025 → 0.102` (`1/(1−0.92·0.1)=1.10`), bringing `s_gap` to −0.39%. This lever lives **entirely in the backward/frozen branch** (`au_pac.mod:1622`: *"pv_* literals bake the tamed lambda_i_belief=0.1, so a demoted jumper inherits the tamed belief"*). The forward jumper **cannot** use it: it sums the *live* `i_au` by construction. The shipped resolution is therefore to **demote** the rate/UIP/long-rate objects to the tamed VAR branch (O2), not to "rely on" a forward jumper.

**The locus is the THREE rate/UIP/long-rate objects jointly — not UIP alone.** This is the verified O1-vs-O2 contrast (the legitimate MCE-side falsification):
- **O1** (`-DPVMODE_iuip=0`, demote UIP only): `s_gap` fixed (−99% → −0.36%) but `yhat` **worsens** to **−6.5%** — the long-rate jumper `pv_i` (`i_10y +10.5%`) takes over the output-side catastrophe.
- **O2** (`-DPVMODE_iuip=0 -DPVMODE_i=0 -DPVMODE_rlh=0`): demotes all three rate/FX PV objects, keeps MCE on `pv_yh` and `pv_u_gap` → **sane: yhat −1.41%, s_gap −0.39%, nfa reverting.**

**ECB-MC contrast.** ECB-MC evaluates the *same* `(I−βΦ)⁻¹` operator against a separately-estimated, stable, block-exogenous companion with the unit root quarantined in external random-walk anchors (App B) — and structurally contains **no live forward UIP jumper at all** (§2.7). AUSPAC's `pv_i_uip` is precisely the object the ECB authors never put in their structural model.

### (b) Trending-`dl` targets × forward MCE jumpers break Blanchard-Kahn

This is a **distinct, determinacy-breaking** failure mode (`n_exp ≠ nfwrd`), separate from the BK-determinate-but-catastrophic −4.1% IRF in (a). Three showstoppers were verified when pushing genuine-`dl` conversions under the forward regime (`BELIEF_REGEN_FINDINGS_2026-06-07.md`):

1. **Trade `nfa_gdp` goes I(2).** `nfa_gdp = nfa_gdp(-1) + tb_gap + nfa_reval*(s_gap−s_gap(-1))` (`au_pac.mod:2395`) is a **free accumulator**. Today `tb_gap` is built from stationary cointegrating residuals (`au_pac.mod:2393`), so `nfa_gdp` is clean I(1). Retargeting `ln_x_level` to trending world demand `ln_wdr` makes the export volume I(1) → `tb_gap` I(1) → `nfa_gdp` **I(2)** → `n_exp` 5→6 (empirically isolated: prior `check_nonfa` runs restore `n_exp=5`; documentary, not re-executed this session). `ln_m_level` is *also* already I(1), so a partial fix needs an atomic exports+imports+nfa refactor.

2. **Consumption strong-cointegration edge (edim 5→7).** The genuine-`dl` unit permanent-income elasticity breaks the forward saddle. The calibrated object is **`a_c_yh = 0.10`** (`au_pac.mod:1703`), which loads the permanent-income ratio **into the structural target `c_hat`** (`au_pac.mod:1703`), the regime-invariant ECM anchor — **not** into the forward jumper `pv_yh` (`au_pac.mod:2249`, which contains no consumption elasticity). The strong forward error-correction *to that target* is what forces edim 5→7; the genuine-`dd` target is **0.419** (`a_c_y=0.419` at `au_pac.mod:3246`, which feeds the *backward* belief recursion `pv_c_aux`, `au_pac.mod:2183`). The asymmetry stands: the same data-identified value is BK-safe backward and BK-breaking forward. (Caveat: `a_c_y` and `a_c_yh` are different coefficients on different regressors — `ln_QN` level vs `yh_ratio_hat` — and both comments cite the same 0.419→edim-5→7 episode, so this is not a controlled within-coefficient experiment; the surviving claim is the backward-safe/forward-breaking asymmetry, not a single-knob isolation.)

3. **VA-price strong cointegration → n_exp=6.** Bumping `theta_rer` from the AU-estimated `0.0067` to the `dd`-implied `0.30` alone gives `n_exp=6`, `max|eig|=1.08785` (gate FAIL); the genuine-`dd` forward weight `h_pq_star=0.6846` is ~100× the speed the saddle tolerates.

**The saddle at the edge.** With the 5 MCE jumpers on, the system is BK-determinate (`n_exp=nfwrd=5`) but sits at `max|eig|=1.08708` — a bounded resonance pinned at the stability boundary by the unit-root accumulators. In the pure-**backward** regime the transition `T` has `max|eig(T)|=1.000000` exactly (33 modes on the unit circle), so there is **no explosive root to remove** — the model is fundamentally a stationary-gap (`ll`) system that absorbs only *weak* trend couplings; any strong trending-target cointegration nudges a root over `1/β` and the determinacy count breaks.

### (b2) Non-monetary shocks blow up regime-agnostically — a DIFFERENT mechanism

Verified 2026-06-08 (`compare_irf.m`, `project_var_dl_nonmonetary_blowup.md`). The regime-**identity** is established with 1-std (un-normalized) `compare_irf` values: a government-spending shock gives **yhat_au VAR +21.86, O2 +21.90, full-MCE +21.90 — identical across all three regimes** (these +21.86/+21.90 numbers are 1-std responses, reported only to demonstrate VAR ≈ O2 ≈ MCE, not as the scale of a 1% shock). The VAR regime has no forward jumpers and a tamed belief rate, yet blows up the same, so the PV/UIP-jumper mechanism of §4(a) **cannot** be the cause here.

The **true scale** of the catastrophe is conveyed by the shock-normalized responses:
- **1% GDP government shock**: ln_Q **+116.9%** / yhat_au **+72.9%** @Q13.
- **10% commodity shock**: ln_Q **+20.8%** / s_gap **−285%**.
- **Foreign-demand shock**: s_gap **−15.8%**.

The cause is the **near-unit-root non-mining gap accumulator** (`max|eig(T)|=1.0`) integrating persistent demand, irrespective of regime. The trending-`dl` rebuild tuned only the `eps_i` response into the sane band (via `lambda_i_belief=0.1`); it traded sane non-monetary IRFs for a sane monetary IRF plus ECB-BASE faithfulness. This is the central limitation disclosed in paper §7.5.

### (c) The architectural root cause — and why PHASE0 insulation did NOT cure it

The deepest contrast is architectural: ECB-MC computes the geometric present-value sum **once, offline, against a separately-tamed companion**, freezes it, and simulates **backward**; AUSPAC's full MCE puts the **identical sum inside the model as genuine `(+1)` leads** over the live near-unit-root rate sitting on free accumulators.

**The PHASE0 falsification — correctly scoped.** AUSPAC built the ECB-MC design faithfully (a shadow belief VAR of 8 states, rate row tamed to `lambda_i_belief=0.1`, reading only other belief states). The result (`PHASE0_FALSIFICATION_RESULTS.md:14–16`): **faithful insulation gives yhat_au −12.43% vs un-insulated −12.31% — unchanged, NO cure.** Insulating the *state* cannot help because the belief rate ≈ the live rate (GE feedback into the Taylor rule is `(1−lambda_i)·beta_i ≈ 0.0035/qtr`, so `b_i_gap ≈ i_gap`).

> **Scope of PHASE0.** PHASE0 is a **REGIME=0 pure-VAR (backward, no forward jumper)** experiment (`gen_var_irfs.m` runs `-DREGIME=0`; both runs have `max|eig(T)|=1.00000`). It proves a property of the **VAR/backward** architecture — that insulating the belief state does not cure the *pure-VAR* blow-up. It does **not** directly bear on the forward jumper. In fact PHASE0 itself states (L57–59) that *"the hybrid/MCE regime tames it because the model-consistent saddle path endogenously mean-reverts the rate fast"* — i.e. on the **legacy `ll` core the forward jumpers are the STABLE regime and the backward VAR is catastrophic**, the *opposite* of a naive "leads are intrinsically the catastrophe" reading. The defensible architectural claim is therefore narrower and stronger: **on the trending-`dl` core**, the in-model lead over unit-root accumulators has no taming lever, whereas ECB-MC's external bounded VAR does. The legitimate MCE-side evidence is the **O2-vs-full-MCE** contrast (−1.41% vs −4.1%), not PHASE0.

> **Architectural vs parametric.** The dominant *resolved* catastrophe (the pure-VAR `s_gap −95.94%`) was cured **parametrically** (`lambda_i_belief` 0.9576→0.1) *within* the VAR architecture — not by switching architectures. So the honest framing is: the architectural distinction explains why MCE on trending-`dl` has *no analogous lever*, but the failure AUSPAC actually shipped a fix for was parametric. Both are true and both are stated.

### (d) Identification + nothing-calibrated — and the ECB-MC symmetry that makes it bite

A genuine MCE-on-trending-target model needs **identified trending targets** for the rich forward saddle to error-correct to. AU data does not supply them for the blocks that matter (verified against `data/pac_blocks/results_*.txt`):
- **Consumption**: PAC geometric-sum root pins to its lower bound `chi=0.0100` (forward PV operator degenerate); no permanent-income cointegration.
- **Business investment**: robust rejection (aggregate `R²=0.0905`; ex-mining `_nm R²=0.1848`, β₃ `t=−0.57`; "no valid chi root").
- **Housing**: structural Tobin-Q target `a_ph=+0.1152 (t=1.03)`, insignificant; minted growth-neutrality **wrong-signed** at the live speed.
- **VA-price**: only AU-estimated I(1) target fails Engle-Granger cointegration (`ADF t=−1.496` vs threshold ≈ −3.4); `theta_rer=0.0067` is a tiny SR-ECM speed, not a cointegration.

**The ECB-MC counterpart is what makes this contrast bite — and it is a *symmetric* contrast, not a one-sided AU deficiency.** ECB-MC's App C consumption target (DE column, Table 1, **PDF p59**) loads significant permanent-income components — `η_T=0.286 (SE 0.001)`, `η_P≈0.098`, `η_L=0.537` — with `η_D` (wealth), `θ` (liquidity share = 0.100), `β_x` starred (= calibrated). Critically, the paper's *own* general rule (PDF p14) is that target parameters are *"mostly calibrated based on theory and micro evidence, while the coefficients of the dynamic adjustment are data driven and are estimated"* — i.e. ECB-MC's targets are a **MIX (mostly-calibrated, with some estimated loadings)**, the *same* "impose theory targets, estimate dynamics" philosophy AUSPAC follows. The investment/house-price targets in App C are likewise calibrated FOCs, exactly AUSPAC's D1 fallback. So the decisive point is: **ECB-MC possesses the identified/calibrated trending targets MCE would feed on — and STILL ships VAR-expectations, holding those targets as external random walks** (§2.6) to keep `(I−βΦ)⁻¹` bounded. The contrast is therefore not "ECB-MC estimates what AU cannot," but "ECB-MC has the materials for MCE and declines to use them; AUSPAC lacks the materials for three of five blocks *and* is forbidden the workaround."

The project rule ("impose theory targets, estimate/calibrate dynamics; do not fabricate targets") forbids the two escape hatches — inventing a target, or tuning the cointegration speed to just-pass BK — and §4(b) showed path (b) breaks BK anyway (`theta_rer 0.30 → n_exp=6`).

**Verdict on this dimension (medium confidence): identification + policy is a REAL but SECONDARY contributor.** The dominant cause is mechanical. The two reinforce but are entangled, and the entanglement must be stated carefully:

> The "cleanest single fact" originally claimed — that `a_c_yh=0.10` "feeds the forward jumper pv_yh" — is **mis-wired** and is not repeated. Verified: `a_c_yh` appears in exactly one equation, the structural target `c_hat` (`au_pac.mod:1703`), used in **both** regimes; `pv_yh` contains no consumption elasticity. Moreover `a_c_y=0.419` and `a_c_yh=0.10` are different coefficients on different regressors, and both comments cite the *same* 0.419→edim-5→7 episode — so this is **not** a controlled within-coefficient backward-vs-forward experiment. The surviving, defensible claim: AU data fails to supply identified trending targets for three of five blocks, the binding wall is the forward saddle, and the precise mechanical/identification split (~65–75% / ~25–35%) is a judgement call, not a measured quantity.

---

## 5. The synthesis: the unifying reason

**MCE fails because AUSPAC tries to do, IN the structural model, what ECB-MC deliberately does OUTSIDE it.** ECB-MC forms the discounted present-value sum `(1−β)·(I−βΦ)⁻¹` over a **separate, externally-anchored, block-exogenous, stable** gap VAR — the unit root quarantined in random-walk attractors, the deterministic trend stripped by the **growth-neutrality correction** that loads the trending target only at lag (§2.4), the result frozen and pasted onto lagged data and simulated by a backward solver (App E: zero leads). The operator is **bounded by construction**.

AUSPAC's full MCE takes the *same* sum, via genuine `(+1)` leads, over the **live** structural model, where (i) for the monetary shock the policy rate is near-unit-root (`lambda_i=0.9576`) so `(I−disc·Φ)⁻¹` sits near its pole and the UIP loading inflates toward 8.4, and (ii) for non-monetary shocks the trending-`dl` free accumulators integrate persistent demand regardless of regime. In one sentence: **ECB-MC puts the trend OUTSIDE the expectation (via growth-neutrality) and the expectation on a bounded GAP; AUSPAC's full MCE puts the trend INSIDE the expectation, the expectation on a LEVEL, and (for money) sums the live rule.** The forward infinite-sum of near-unit-root gaps plus trending targets is **exactly** what the ECB-MC architecture is engineered to avoid — which is why the canonical authors ship backward-VAR and AUSPAC's faithful full-MCE rebuild blows up.

This is a property of the PAC/ECB-MC model family, not a shortfall of AUSPAC. AUSPAC's contribution is to have **run the experiment ECB-MC only theorized**, measured the catastrophe, and located its two distinct sources.

---

## 6. What this means / honest verdict

- **VAR (REGIME=0) = production — but MONETARY-VALIDATED ONLY.** Fully backward, faithful mirror of ECB-MC's shipped App E. Gate: `check_bk_var.m` (`max|eig(T)|≤1` + IRF-magnitude bound). The **monetary** IRF is sane (yhat −1.40%, s_gap −0.39%) and gate-validated. Its **non-monetary** IRFs (govt/commodity/foreign-demand) blow up just as catastrophically as O2 and full-MCE (§4(b2): 1% GDP govt → ln_Q +116.9%) and are therefore **diagnostics pending accumulator re-taming, not production output** (paper §7.5). "Production" here means: production-grade for the 100bp monetary shock; the trending-`dl` near-unit-root gap accumulator leaves all non-monetary IRFs unresolved.
- **O2 (selective MCE) = the legitimate MCE option.** `REGIME=1` with `-DPVMODE_iuip=0 -DPVMODE_i=0 -DPVMODE_rlh=0`: demote exactly the three rate/UIP/long-rate objects to the tamed VAR belief; keep genuine MCE only on the fast-mean-reverting `pv_yh` (income) and `pv_u_gap` (unemployment). For the **monetary** shock O2 is sane (yhat −1.41%, s_gap −0.39%) and **not redundant** with VAR: real transmission is identical O2 ≈ VAR, but the nominal side (inflation, FX) differs materially via the surviving `pv_u_gap` in the wage Phillips curve — so O2 is a meaningful MCE option for **monetary/wage inflation analysis**, exactly ECB-MC's selective-target practice. **Honest qualification:** the O2-vs-VAR nominal **sign-flips on fiscal/demand shocks** are observed in the *same* non-monetary regime that §4(b2)/§6 flag as non-production-grade (all three regimes blow up there). Those sign-flips are therefore a *diagnostic* curiosity, not a usable inflation IRF, until the non-monetary accumulator is re-tamed. The clean, usable O2 result is confined to the monetary/wage channel.
- **Full MCE = diagnostic only.** BK-determinate (`n_exp=5`, `max|eig|=1.087`) but IRF-catastrophic on the trending-`dl` core (monetary: yhat −4.1%, s_gap −99%; non-monetary: regime-agnostic blow-up). Institutionalized in `check_bk.m` via a **load-bearing IRF-magnitude bound** (`|yhat|<2%`, `|s_gap|<5%`, mean-reverting): O2 passes (monetary), full MCE correctly fails. The bound is necessary because `max|eig|≤1+BGP` alone would *pass* the broken model (unit-circle accumulators sit at 1.0).

**The real bottom line.** The MCE-vs-VAR question resolves cleanly and *faithfully*: backward-VAR is the right expectations architecture, AUSPAC replicates ECB-MC's choice, and full MCE is a documented diagnostic. But the honest headline of the rebuild is the **shock-coverage** trade-off, which is orthogonal to that: the trending-`dl` rebuild buys ECB-BASE faithfulness and a sane *monetary* IRF at the cost of *all non-monetary IRFs*, which blow up regime-agnostically on the unit-root gap accumulator. "Production" therefore means monetary-only; the non-monetary IRFs are an open, disclosed limitation.

**Path B caveat.** Genuine `dl` with full MCE — and a globally sane (all-shock) production model — is **not** achievable under the current architecture without a re-architecture: replace the MCE jumpers with frozen gap-VAR expectation terms (i.e. *be* ECB-MC) and exile the NFA/non-mining-gap unit roots to external random-walk targets rather than free in-model accumulators. That is a model rebuild, not a parameter change. Until then, the terminal feasible state is **VAR production (monetary-validated) + O2 selective MCE (monetary/wage)**, with full MCE retained as the candid, documented diagnostic.

---

### Confidence ledger
- **§2 (ECB-MC ships VAR, not MCE), §3, §6:** HIGH — every load-bearing token, equation form, and page re-verified against `references/ecb-mc.pdf`, `dynare/au_pac.mod`, `build_pv_var.m` this session. The exact-count Appendix-E tokens (0 leads, 0 `lead(`, 0 `E_t`, 296 `var_expectation_model`, 168 `h1_pac`, 7 `growth_neutrality_correction`) are method-invariant; the backward-lag count is "over 540" (~545–560, method-sensitive).
- **§4(a) PV/UIP explosion (monetary):** HIGH for the mechanism and the O1/O2 numbers; the `+8.025↔1/(1−0.92·0.9576)` relation is **approximate (~5%)**, not an identity, and the loading lives in the **VAR-belief branch**, not the forward jumper.
- **§4(b)/(b2) BK showstoppers and regime-agnostic non-monetary blow-up:** HIGH for the distinction; the shock-normalized magnitudes (1% govt → ln_Q +116.9% / yhat_au +72.9%; 10% commodity → ln_Q +20.8% / s_gap −285%; foreign-demand s_gap −15.8%) and the regime-identity (1-std eps_g VAR +21.86 ≈ O2/MCE +21.90) are verified via `compare_irf.m`/`project_var_dl_nonmonetary_blowup.md`; the `nfa_gdp` I(2) isolation rests on prior `check_nonfa` runs (documentary, not re-executed here).
- **§4(c) architecture / PHASE0:** HIGH for the architectural contrast and the corrected scoping (PHASE0 = REGIME=0 backward, MCE *tames* on the legacy `ll` core); the "in-model leads are the root cause" claim holds only for the **trending-`dl`** core, not universally; the dominant resolved catastrophe was cured **parametrically** within the VAR architecture.
- **§4(d) identification split + ECB-MC symmetry:** MEDIUM — every estimator number verified; the App C consumption loadings (η_T=0.286/η_P≈0.098/η_L=0.537, DE column, p59) and the paper's "mostly calibrated" target rule (p14) are verified, establishing the symmetric (mix, mostly-calibrated) contrast; the 65–75/25–35 split is a judgement call; the refuted "a_c_yh feeds pv_yh" entanglement wiring is not repeated.

Load-bearing source locators: `references/ecb-mc.pdf` p14 (Eq.1, target-rule "mostly calibrated"), p15 (duality, two-stage estimation), **p16** (backward solver, NLS), p28–30/fn.12 (BMEs/deferral), p55/p57 (App A NFA / App B taming), p59 (App C consumption target loadings), pp.69–81 + p81 (App E equations / exogenous list); `dynare/au_pac.mod` L6–22 (regime header), :1622 (tamed-belief comment), :1647/:1023–1024 (belief vs live rate), :1697/:2371 (semi-elasticities), :2365/:2367 (UIP VAR-branch literal vs forward jumper), :1703/:2183/:3246/:3250 (consumption elasticities), :2393–2395 (tb_gap/nfa_gdp); `dynare/aux/build_pv_var.m:42,54`; `dynare/check_bk.m`, `check_bk_var.m`; `gen_var_irfs.m`, `compare_irf.m`; `PHASE0_FALSIFICATION_RESULTS.md:14–16,50–59`; `BELIEF_REGEN_FINDINGS_2026-06-07.md`; `ECBBASE_REBUILD_ROADMAP.md`; memory `project_var_dl_nonmonetary_blowup.md` (paper §7.5).
