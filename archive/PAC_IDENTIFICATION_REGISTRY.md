# AUSPAC PAC-block identification registry

**Date:** 2026-06-05. **Purpose:** for each behavioural PAC block, record whether AU data ESTIMATES it
(valid χ root + fit) and whether its TARGET is a structural theory-FOC or a reduced-form proxy — so we
know concretely how many blocks are candidates for the "D1 treatment" (calibrate the FR-BDF/ECB theory
target, estimate only the dynamics). Answers the methodological question: *is the no-calibration rule
failing systematically, or narrowly?* **Evidence:** the committed `data/pac_blocks/results_*.txt`
estimator outputs (re-run 2026-06-05 — `estimate_pac_consumption.m` reproduces its committed result to
the digit, only the timestamp differing, so the committed set is current) + the live `dynare/au_pac.mod`
target/speed definitions. No `.mod` changes — this is a diagnostic.

> **Two independent dimensions** (the key distinction D1 surfaced): **(A) PAC data-acceptance** — does the
> forward-looking adjustment-cost *dynamics* estimate on AU data (a valid χ geometric-sum root, χ·max|eig|<1,
> sensible fit)? **(B) Target type** — is the level the block error-corrects TO a structural theory FOC
> (CES factor-price frontier, user-cost MPK, MPL, permanent income) or a reduced-form auxiliary-VAR proxy?
> The D1 treatment is *forced* only when (A) fails; it is *optional structural hardening* when (A) passes but
> (B) is reduced-form.

## Registry

| PAC block | χ / R² / N | (A) PAC-accept? | Dynamics (live speed) | (B) Target | Target provenance | D1-treatment status |
|---|---|---|---|---|---|---|
| **VA-price** (`pQ_nm`) | 0.174 / 0.41 / 108 | ✅ **accept** | AU-est `b0_pQ=0.258` (wp1044 0.05) | **CES factor-price frontier** `γ_ULC·Δulc + γ_UCK·Δuc_k` | theory (`σ_nm·(1−α)`, `σ_nm·α`) | ✅ **already theory — no action** |
| **Consumption** (`c`) | 0.010 / 0.82 / 103 | ✅ **accept** | AU-est `b0_c=0.231` (wp1044 0.29) | reduced-form VAR (`c_hat`) | AU-est belief | optional → permanent-income target — **LOW** |
| **Employment** (`n_nm`) | 0.368 / 0.86 / 124 | ✅ **accept** | AU-est `b0_n=0.480` (wp1044 0.07) | reduced-form VAR (`n_hat`) | AU-est belief | optional → inverted-CES MPL — **LOW** (MPL already pinned via the wage Phillips) |
| **Housing inv** (`ih`) | 0.329 / 0.50 / 70 | ✅ **accept** | AU-est `b0_ih=0.600` (wp1044 0.12) | reduced-form VAR (`ih_hat`) | AU-est belief | optional → user-cost/Tobin-Q target (= ECB-plan C2) — **MEDIUM** |
| **Business inv** (`ib_nm`) | 0.185 / **no valid χ root** / 121 | ❌ **REJECT** | wp1044 `b0_ib=0.096` | **CES user-cost FOC** `yhat_nm − σ_nm·rKB_hat` | theory (**D1**, 2026-06-05) | ✅ **DONE (D1)** |

χ = the PAC geometric-sum (chi) root from the iterative-OLS estimator (`results_*.txt`); a *valid* χ with
χ·max|eig|<1 means the forward PV operator converges. R² = short-run fit. `b0_*` = the live error-correction
speed (the `au_pac.mod` override block, not the early defaults). Business-inv: the aggregate has *no valid χ
root* (b0/b1/b2 hit explosive bounds, R²~0.09) and the ex-mining `_nm` series rejects too (β₃ t=−0.57, R²=0.185)
→ wp1044 Option-1 calibration of the dynamics is retained (`results_business_inv_nm.txt`).

## Headline answer

1. **4 of the 5 behavioural PAC blocks ESTIMATE on AU data** (valid χ root, R² 0.41–0.86). The no-calibration
   rule is **largely vindicated** — it is *not* failing systematically.
2. **Exactly ONE block — business investment — genuinely FAILS estimation** (no valid χ root) and is the one
   that needed the D1 calibrate-theory-target treatment. **That is DONE** (re-pointed to the CES user-cost FOC,
   dynamics kept wp1044). So the *forced* calibrate-target count is **1/5, already handled.**
3. **Target-type (dimension B) is where most of the FR-BDF gap remains, but it is OPTIONAL, not forced.** Two
   blocks already carry theory targets (VA-price CES frontier; business-inv CES FOC). Three (consumption,
   employment, housing) error-correct to reduced-form auxiliary-VAR proxies *even though their dynamics
   estimate fine* — so re-pointing them to theory FOCs is structural hardening for robustness, not a fix for an
   identification failure. It also costs an `h_pac` belief-VAR regen + BK re-check each.

## Candidate ranking for optional target-hardening (the D1 pattern, where (A) passes)

| Rank | Block | To theory target | Why / value | Cost |
|---|---|---|---|---|
| 1 | **Housing inv** (`ih`) | user-cost / Tobin-Q (mortgage rate, house-price gap, dwelling stock) | weakest-fitting accepted block (R²=0.50); = ECB-plan **C2**; the dwelling quasi-industry now supplies the stock | `h_pac_ih` regen + BK |
| 2 | **Consumption** (`c`) | permanent-income / Ando-Modigliani wealth | the FR-BDF consumption target is PIH; `c_hat` is a reduced-form proxy. But the block fits well (R²=0.82) and PIH is largely captured by the live `pv_yh` MCE jumper → marginal | `h_pac_c` regen + BK |
| 3 | **Employment** (`n_nm`) | inverted-CES MPL (`= ln_Q − σ·(real product wage)`) | symmetry with PEER-A `NE`. But the block fits best (R²=0.86) and the MPL=w/p condition is *already* pinned by the wage Phillips → audit verdict "not recommended" | `h_pac_n_nm` regen + BK |

**Recommendation:** the calibrate-target programme is **narrow and nearly complete** — the one forced case
(business inv) is done. Of the optional hardenings, **only housing-inv (rank 1) is worth a serious look**
(weakest fit + a genuinely missing user-cost channel + the new dwelling stock to build the target from);
consumption and employment are low-value (they fit well and their theory conditions are already represented
elsewhere). So the answer to "how many blocks are candidates for the D1 treatment" is: **1 forced (done) + 1
worthwhile optional (housing) + 2 marginal.** The no-calibration approach holds for the majority; the
FR-BDF/ECB calibrate-target move is the right tool *selectively*, not a wholesale switch.

## Beyond the PAC blocks (context)

- **Deflator ECMs** (`pi_c`/`pi_ib`/`pi_ih`): mostly AU-estimated — `b_ECM_pc=0.0888` (two-step EG), and C3
  (2026-06-05) AU-estimated the housing-inv deflator (`omega_pih` 0.17→0.96, `b_ECM_pih`). `b_ECM_pib` remains
  wp1044 (no clean AU p*_IB regressor).
- **Wage Phillips** (`pi_w`): a *constrained* estimate — the AU OLS slope `gamma_w`=1.59>1 breaks BK, so it is
  quadprog-capped (`kappa_w`). This is "bounded estimation", a third category between estimate and calibrate.
- **Mining block** is NOT a PAC block — it is a reduced-form supply block (commodity-ECM investment,
  output-elasticity employment, price-taker deflator). Its CES is AU-*unidentifiable* (labour elasticity
  wrong-signed), so it sits in the "structurally can't be a CES-FOC on AU data" category — see the
  factor-demand audit; not a D1 candidate.

*Re-run the per-block χ tests with `data/pac_blocks/estimate_pac_{consumption,employment,housing_inv,va_price,business_inv,business_inv_nm}.m` (each writes its `results_*.txt`).*
