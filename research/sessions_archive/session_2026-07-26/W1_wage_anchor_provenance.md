# W1 — The 0.3432 wage-slack anchor: provenance archaeology, re-estimation, and consequence analysis

**Date:** 2026-07-26 · **HEAD at start:** `8e07247` (clean) · **Status:** INVESTIGATION — findings and a
recommendation. **No parameter was changed. `au_pac.mod` was not modified.**

**Register item addressed:** §1 "0.3432 wage-slack anchor provenance" (spawned by the 2026-07-25 Q3
doctrine ruling, §5.11, which explicitly did *not* close it).
**Open note addressed:** `documentation/_provenance/model_spec/06-wages-phillips.md` L195.

---

## 0. Verdict in one page

| Question | Answer |
|---|---|
| Where did 0.3432 come from? | **Constrained OLS (quadprog QP), commit `3829d8b`, 2026-05-30**, re-run of `estimate_wage_phillips_constrained.m` after the NSA→SA labour-series fix. It superseded `0.3592` from `6cd4fb9` (2026-05-28). **[stated]** |
| Was it hand-typed with no run behind it? | **No.** A run demonstrably stood behind it — `3829d8b`'s message states the re-estimation and its effect ("constrained wage Phillips kappa_w 0.359->0.343"). **But the results artefact was never retained**, because `.gitignore:19` is `*.txt` and these two wage results files were never force-added. It is an *unretained-artefact* estimate, not an invented literal. **[stated]** |
| Is its in-repo provenance label correct? | **No — it is false.** `au_pac.mod:1164`, `kappa_w_lambda_cache.txt` and `irf_uncertainty_bands.m:169` all attribute 0.3432 to the **ESAT-BVAR**. The ESAT-BVAR (`estimate_esat_bvar.m`) first appeared 2026-07-03 (`19e27e1`), **34 days later**, and contains **no wage equation at all**. **[stated]** |
| Is its estimation basis still valid? | **No.** 0.3432 was estimated with `pi_w = diff(log(ulc))*100` — **synthetic ULC**. At `061fcb7` (2026-06-30) the project itself retired that LHS as **"SPURIOUS: gamma 1.5, it literally contains CPI"** and switched to AENA per employee. The anchor is a pre-AENA number on a retired regressand. **[stated]** |
| Does any current estimator reproduce it? | **No.** Current-vintage span is **0.0595–0.2591**, and **none is significant at 5%**. **[stated]** |
| So is the number wrong? | **Not demonstrably.** 0.3432 lies **inside every current 95% confidence interval** — but so does 0, and so does 0.0657. The data cannot distinguish them. **[stated]** |
| Should the anchor be repinned? | **No — DOCUMENT.** Repinning to the doctrinally-matched value (0.0657 → `kappa_w` 67) collapses the nominal block (`pi_w` −80%, `pi_au` −60%) and drives year-ended CPI to **−0.055 pp, outside the RBA comparator band −0.10…−0.25 pp**, on the strength of an estimate indistinguishable from zero. That is replacing an irreproducible number with a differently-defective one. |
| What must change anyway? | The **false ESAT-BVAR attribution** in three load-bearing files, and the **classification** of 0.3432 from "estimated" to "calibrated, disclosed". |

---

## 1. ARCHAEOLOGY — the provenance chain

### 1.1 The full lineage of the literal

Reconstructed by replaying `^kappa_w` out of every revision of `dynare/au_pac.mod` **[stated]**:

| Commit | Date | Value | In-file comment / basis |
|---|---|---|---|
| `c0b889a` | 2026-04-10 | `0.10` | "output gap -> wages (positive sign: Okun implicit)" |
| `80513bb` | 2026-04-11 | `0.238` | "output gap -> wages (posterior mean)" |
| `2f533bb` | 2026-05-10 | `0.0549` | "unemployment-gap PV (refresh posterior mean)" — MCMC era |
| `0ef5c05` | 2026-05-12 | `0.0966` | MCMC refresh |
| `f5efb06` | 2026-05-16 | `0.0544` | MCMC refresh |
| **`6cd4fb9`** | **2026-05-28** | **`0.3592`** | **"constrained OLS (Phillips slope; not at constraint)"** — introduces `estimate_wage_phillips_constrained.m` |
| **`3829d8b`** | **2026-05-30** | **`0.3432`** | **"constrained OLS Phillips slope (§6.14 SA u-rate; was 0.3592 — negligible shift)"** ← **BIRTH OF THE ANCHOR** |
| `fc3bddd` | 2026-06-14 | `34.32` | `= 0.3432 × 100` — fraction-class units fix |
| `c1a90fe` | 2026-06-23 | `125` | slope-on-PV rescale |
| `7bd99ab` | ~2026-06-24 | `24.5` | Fix-C belief-regime rescale |
| `061fcb7` | 2026-06-30 | `17.0` | **openly calibrated** — "calibrated 2026-06-30 to land CPI ~-0.18 p.a." |
| `1daab98` | 2026-07-03 | `264.4` | `= 34.32 / 0.1298` (lambda re-normalisation) |
| `c1a3d8c` | 2026-07-04 | **`351.7`** | `= 34.32 / 0.0976` (F2 employment-weighted belief-Okun) — **live value** |

The numerator **0.3432 has never been re-estimated since 2026-05-30**. Every subsequent move
(`×100`, `/lambda`, and the re-normalisations) changed only the *denominator* or the *units bridge*.
**[stated]**

### 1.2 The birth commit `3829d8b` — what it did and did not do

`3829d8b` (2026-05-30, "fix: use seasonally-adjusted ABS series for trade and labour") fixed a
`cols(3)` heuristic in `data/prepare_supply_data.m` that had been reading
employment/unemployment/labour-force as **Original (NSA)** instead of Seasonally Adjusted. Its
message records the consequence:

> "Impact negligible (constrained wage Phillips kappa_w 0.359->0.343)."

**A run stood behind the number.** But of the 16 files in that commit, **only `dynare/au_pac.mod`
contained `0.3432`** — no results artefact accompanied it. **[stated]**

### 1.3 Root cause of the irreproducibility: `.gitignore:19`

```
# --- Script output logs and scratch ---
*.log
*.txt
```

`*.txt` ignores every estimator results file. The repo works around this by **force-adding**
selected artefacts (`!dynare/aux/pv_literal_hashes.txt`, `!dynare/aux/kappa_w_lambda_cache.txt`,
`!dynare/paper_artifacts/*.txt`). 81 of 125 `results_*.txt` files under `data/pac_blocks/` are
force-tracked. **The two production wage results files are not:** **[stated]**

| File | Tracked? |
|---|---|
| `results_wage_phillips.txt` | **UNTRACKED** |
| `results_wage_phillips_constrained.txt` | **UNTRACKED** ← the estimator that produced 0.3432 |
| `results_wage_phillips_constrained_precovid.txt` | TRACKED (robustness column only) |

So the anchor's own artefact was ignored by construction, while a *robustness* column was retained.
**This is the mechanism of the provenance gap, and it is a repo-hygiene defect, not a wage-specific
one.**

### 1.4 The attribution is false — 0.3432 is not ESAT-BVAR

Three load-bearing locations state that 0.3432 came from the ESAT-BVAR:

- `dynare/au_pac.mod:1164` — "ESAT-BVAR RE-LAND (2026-07-03 FINAL): estimated contemporaneous-gap
  slope is 0.3432 %/q per pp"
- `dynare/au_pac.mod:1162` — "kappa_w chain UNTOUCHED (slope 0.3432 is ESAT-BVAR, bug-independent)"
- `dynare/aux/kappa_w_lambda_cache.txt` — "34.32 = 0.3432 (ESAT-BVAR OLS wage-slack slope, %/q per pp) x 100"
- `dynare/irf_uncertainty_bands.m:169` — "0.3432: ESAT-BVAR contemporaneous slope"

All four are **wrong** **[stated]**:

1. `estimate_esat_bvar.m` was **created 2026-07-03** (`19e27e1`) — 34 days *after* 0.3432 entered.
2. `grep -in "wage|kappa_w|pi_w" data/pac_blocks/estimate_esat_bvar.m` returns **nothing**. The
   companion estimates `rho_u`, `kappa_okun`, `alpha_i`, `beta_u_belief`, `lambda_q_us`,
   `phi_g_belief`, `rho_g_belief`, `sigma_q`, `kappa_pi`, `lambda_pi` — **there is no wage equation
   in it**.
3. The commit that supposedly did the "ESAT-BVAR re-land" (`1daab98`) says in its own message:
   *"kappa_w re-landed 34.32 -> 264.4 = slope-on-PV under the final companion"* — i.e. it changed
   **only the denominator**. The 34.32 numerator was carried forward untouched.

**The ESAT-BVAR supplied the *denominator* (`lambda_companion`, via `diag_pv_u_scale.m`) and never
the numerator.** The label appears to have been attached when the 2026-07-03 re-land rewrote the
comment block wholesale.

A fourth, *different* attribution also exists in-repo: `estimate_wage_phillips_pv.m`'s header
credits 0.343 to `estimate_wage_phillips.m` (contemporaneous `u_hat`). So the repo carries **three
mutually inconsistent** accounts of where the anchor came from — ESAT-BVAR, unrestricted
`estimate_wage_phillips.m`, and (correctly) `estimate_wage_phillips_constrained.m`.

### 1.5 The estimation basis was retired a month later

At `3829d8b`, `data/download_extended_data.m:202` defined the regressand as **[stated]**:

```matlab
pi_w = [NaN; diff(log(ulc))] * 100;   % quarterly %
```

— **synthetic unit labour costs**. On 2026-06-30, `061fcb7` switched `pi_w` to AENA per employee
(COE / employment) and published the LHS audit that condemned the old measure:

> ```
> synthetic ULC : R2 0.78  (SPURIOUS: gamma 1.5, it literally contains CPI)
> ...
> AENA per emp  : R2 0.18  persist 0.06  slack t-1.6   (chosen)
> ```

**0.3432 is therefore a slope estimated on a regressand the project has itself declared spurious
and retired.** The live equation's other two coefficients (`lambda_w = 0.4979`, `gamma_w = 0.0`)
were re-estimated on AENA; the slack slope was not.

### 1.6 The internal inconsistency this creates

`results_wage_phillips_constrained.txt` (24-Jul-2026 run, the vintage committed at HEAD) reads:

```
Constrained (gamma+lambda<=0.95, all >= 0):
  lambda=0.4979 gamma=0.0000 kappa=0.0657
```

`au_pac.mod` takes **`lambda_w = 0.4979` and `gamma_w = 0.0` from this exact run** — and
**discards its `kappa = 0.0657`**, substituting the 2026-05-30 synthetic-ULC number instead.
**[stated]** The live wage Phillips curve is thus a **hybrid of two estimators on two different
regressands**, which is not disclosed anywhere in `au_pac.mod`.

---

## 2. RE-ESTIMATION AT THE CURRENT VINTAGE

All four live wage estimators were re-run on 2026-07-26 against the current chain
(`estimation_data.mat` refreshed 2026-07-25 / 2026Q1 vintage; `supply_data.mat` 2026-07-24).

### 2.1 Results

| # | Estimator / specification | LHS | Slack regressor | Form | Slope | se | t | N | `kappa_w`=100X/λ |
|---|---|---|---|---|---|---|---|---|---|
| 1 | `estimate_wage_phillips.m` | AENA | `u_hat` (contemp) | unrestricted, w/ intercept | **0.2591** | 0.1627 | −1.59 | 126 | 264.38 |
| 2 | `estimate_wage_phillips_constrained.m` (uncon.) | AENA | `u_hat` (contemp) | **structural form imposed** | **0.1472** | 0.2363 | 0.62 | 126 | 150.20 |
| 3 | `estimate_wage_phillips_constrained.m` (**QP**) | AENA | `u_hat` (contemp) | structural + `γ,λ,κ≥0`, `γ+λ≤0.95` | **0.0654** | — | — | 126 | **66.73** |
| 4 | `..._precovid.m` (uncon. = con.) | AENA | `u_hat` (contemp) | structural, ≤2019Q4 | **0.0595** | 0.2869 | 0.21 | 106 | 60.71 |
| 5 | `estimate_wage_phillips_pv.m` | AENA | `pv_u_gap` AR(1) | unrestricted | 2.4250 | 1.5226 | −1.59 | 126 | n/a (PV space) |
| 6 | `estimate_wage_phillips_pv.m` | AENA | `pv_u_gap` AR(2) | unrestricted | 2.9544 | 3.1236 | −0.95 | 126 | n/a |
| 7 | `estimate_wage_phillips_pv.m` | AENA | `pv_u_gap` VAR{u,ygap} | unrestricted | 4.5040 | 1.9317 | −2.33 | 126 | n/a |

Rows 3 and 4 are QP point estimates; classical SEs do not apply where constraints bind (in row 3
the binding constraint is `gamma ≥ 0`, not `kappa ≥ 0`).

**Not one single-equation contemporaneous specification is significant at 5%.** Row 7 (`t = −2.33`)
is significant but is a PV-space slope, not commensurate with the anchor (see §3).

### 2.2 Two register figures are stale and should be corrected

The register §1 states the span is "0.0657–0.3220". Both endpoints need updating **[stated]**:

- **0.3220** came from `results_wage_phillips.txt` dated **10-Jul-2026**. `4caf8da` (2026-07-24)
  applied the `dln_prod` log-of-logs fix to **all four** wage estimators but **did not regenerate
  that output**. So 0.3220 is a **pre-bug-fix** number. The post-fix, current-vintage value is
  **0.2591** (and its significance drops from `t = −2.09` to `t = −1.59`).
- **0.0657** is the 24-Jul value; at the refreshed 2026Q1 vintage it is **0.0654**.

**Corrected current span: 0.0595 – 0.2591.**

A third staleness: the *tracked* artefact `results_wage_phillips_constrained_precovid.txt` was
committed at **03-Jul-2026** with `kappa = 0.1127` — also pre-`dln_prod`-fix. Re-running it today
gives `0.0595`. The only checked-in wage-slack artefact in the repo was itself decoupled from its
own estimator. (This file is now modified in the working tree — see §6.)

### 2.3 Why the spread exists — it is mostly *specification*, not noise

The 0.0595–0.2591 span decomposes into four identifiable, legitimate causes. **A spread across
genuinely different specifications is not the same defect as an irreproducible number**, and most
of this spread is the former.

**(a) Structural-form restriction: 0.2591 → 0.1472 (−43%).** Row 1 is a free 6-regressor OLS; rows
2–4 impose the live equation's restrictions (`pibar` coefficient `= 1−λ−γ`, `dln_prod` coefficient
`= 1−λ`). Row 1's free estimates **violate those restrictions badly**: it returns
`lambda_w = −0.104`, `gamma_w = −0.333` (both wrong-signed), `pibar` coefficient 2.20 against an
implied 1.44, and `dln_prod` 0.34 against an implied 1.10. **Row 1 is therefore not a structural
`kappa_w` at all** — its slack coefficient is contaminated by the misspecified nominal block. This
matters: 0.2591 is the row closest to the anchor, and it is the least structurally valid.

**(b) The `gamma ≥ 0` constraint: 0.1472 → 0.0654 (−56%).** In the unconstrained structural fit
`gamma_w = −0.1624` (wrong-signed CPI indexation, `t = −0.89`). The QP forces it to zero, and the
slack slope absorbs the reallocation. Because the **live model sets `gamma_w = 0`**, the
*constrained* value is the one commensurate with the live equation.

**(c) Sample: 0.0654 (full) vs 0.0595 (≤2019Q4).** Small — COVID is not driving the result.

**(d) PV vs contemporaneous space: ×~9.4.** Rows 5–7 regress on `pv_u_gap` directly, and
`mean|pv/u| ≈ 0.107–0.111`, so `0.2591 / 0.107 ≈ 2.42` — row 5 exactly. **This is the same
normalisation the `kappa_w = 34.32/λ` construction performs**, just estimated in-sample rather than
taken from the companion.

**(e) Unit class.** All rows are `%/q per percentage-point` (`pi_w` is percent-class `%/q`; `u_hat`
is a pp u-rate gap). The `×100` bridge to fraction-class `pv_u_gap` is applied outside the
estimator. **No unit-class error was found anywhere in this chain** — the 2026-06-14 `×100` fix is
correct and is not implicated.

**(f) LHS change — the one cause that is *not* legitimate spread.** 0.3432 was estimated on
synthetic ULC; rows 1–7 are on AENA. This is not "a different specification of the same thing", it
is a **different dependent variable**, and the old one was retired as spurious. This is the part of
the gap that is a genuine defect.

### 2.4 The statistical bottom line

| Specification | Estimate | 95% CI | Contains 0.3432? | Contains 0? |
|---|---|---|---|---|
| Row 1 (unrestricted) | 0.2591 | [−0.0598, +0.5780] | **yes** | **yes** |
| Row 2 (structural, uncon.) | 0.1472 | [−0.3159, +0.6103] | **yes** | **yes** |
| Row 4 (precovid) | 0.0595 | [−0.5028, +0.6218] | **yes** | **yes** |

**Every current 95% interval contains both 0.3432 and zero.** On AENA data, the Australian
wage-slack slope is **not identified**. The 0.0595–0.2591 spread is well inside one standard error
throughout — it is not evidence that 0.3432 is wrong, and it is not evidence that any replacement
is right.

---

## 3. WHICH OBJECT IS THE DOCTRINALLY CORRECT ANCHOR?

Under the 2026-07-25 companion-space doctrine, the construction is
`kappa_w = 100 · X / λ_companion`, where **λ supplies the PV normalisation from the belief
companion** and **X must be the slope on the *contemporaneous* u-rate gap, in `%/q` per pp, in the
live equation's own functional form**.

Two consequences follow immediately:

1. **The PV-space rows (5–7) are NOT the anchor.** Estimating the slope directly on a sample
   `pv_u_gap` would pin the normalisation to a *realised, sample-constructed* PV — precisely the
   "realised moments are diagnostics, never pinning targets" that §5.11 rules out. The doctrine
   requires λ to come from the companion (`diag_pv_u_scale.m`, exact Lyapunov, 0.09800361), and X
   to be a contemporaneous slope. Rows 5–7 are cross-checks only.

2. **Among the contemporaneous rows, the anchor must be the one whose functional form matches the
   live equation.** The live curve is
   `pi_w = λ_w·pi_w(−1) + γ_w·pi_c − κ_w·pv_u_gap + (1−λ_w−γ_w)·pibar + (1−λ_w)·dln_prod + …`
   with `λ_w = 0.4979` and **`γ_w = 0`**. Row 1 imposes none of those restrictions and returns
   wrong-signed λ and γ; row 2 imposes the form but leaves γ free and wrong-signed; **row 3 imposes
   the structural form *and* `γ = 0`, exactly as the live model does.**

> **The doctrinally correct anchor is row 3: the constrained QP slope from
> `estimate_wage_phillips_constrained.m` — the same run that already supplies the live `lambda_w`
> and `gamma_w`.**
>
> **It yields X = 0.0654 (current vintage) / 0.0657 (committed 24-Jul vintage) → `kappa_w ≈ 66.7 / 67.0`.**

This is the internally consistent choice, and it is roughly **one-fifth** of the live value.

**But it is also an estimate that cannot be distinguished from zero** (§2.4), and adopting it has
the consequences quantified next. The doctrine identifies *which space* the anchor lives in; it does
not certify that the data identify a value in that space. Here they do not.

---

## 4. CONSEQUENCE ANALYSIS

### 4.1 Implied `kappa_w` for every candidate (`λ_companion = 0.09800361`)

| X (%/q per pp) | Source | `kappa_w = 100X/λ` |
|---|---|---|
| 0.3432 | **status quo anchor** (2026-05-30, synthetic ULC) | 350.19 *(literal in model: **351.7**, +0.431% frozen legacy MC offset)* |
| 0.3387 | `06-wages-phillips.md` older vintage | 345.60 |
| 0.3220 | `results_wage_phillips.txt` 10-Jul — **pre-`dln_prod`-fix** | 328.56 |
| 0.2591 | row 1, unrestricted, current vintage | 264.38 |
| 0.1793 | `irf_uncertainty_bands.m` C18 fan raw OLS | 182.95 |
| 0.1472 | row 2, structural-form unconstrained, current | 150.20 |
| **0.0657** | **row 3, constrained QP, 24-Jul committed** | **67.04** |
| 0.0654 | row 3, constrained QP, current vintage | 66.73 |
| 0.0595 | row 4, precovid | 60.71 |

*(Note the C18 uncertainty fan hardcodes `kappa_w_prod = 351.7` and a `rel_se = 0.2003/0.1793 =
1.1171` drawn from an OLS pair that matches **no** current estimator output — a fifth inconsistent
value, and a hardcoded pin baseline of the kind CLAUDE.md forbids.)*

### 4.2 Counterfactual solves

Method follows `research/model_build/programmes/fix_workflow_2026-07-23/D25-capital-share-design.md` §2.3 and
`dynare/q1_kappa_w_band.m`: compile once per regime, override `M_.params(kappa_w)`, rebuild the
T-matrix analytically (REGIME=0) or re-solve the decision rule via `resol()` (REGIME=1/2). Scripts:
`dynare/w1_kappa_sweep_r0.m`, `dynare/w1_kappa_sweep_fwd.m` (both scratch, untracked).

**Baseline validation — every headline pin reproduced exactly against `dynare/CURRENT_IRF_PINS.txt`:**

| Pin | Harness | Pin file | Match |
|---|---|---|---|
| R0 `yhat_au` | −0.3694 | −0.369 | ✓ |
| R0 `ln_Q` | −0.4074 | −0.407 | ✓ |
| R0 `s_gap` | −0.6741 | −0.674 | ✓ |
| R0 `pi_au` | −0.0640 | −0.0640 | ✓ |
| R0 `pi_w` | −0.1275 | −0.1275 | ✓ |
| R0 `u_gap` | +0.1127 | +0.1127 | ✓ |
| R0 year-ended CPI Q4 | −0.1428 | −0.143 | ✓ |
| HYBRID max\|eig\| | 1.087599 | 1.087599 | ✓ |
| HYBRID `ln_Q` | −0.5579 | −0.5579 | ✓ |
| full-MCE max\|eig\| | 2.216785 | 2.216785 | ✓ |
| full-MCE `ln_Q` | −0.4934 | −0.4934 | ✓ |

#### REGIME=0 (production), 100bp `eps_i`, H=200

| Candidate | max\|eig\| | `yhat_au` | `ln_Q` | `s_gap` | `d2y_gap` | `u_gap` | `pi_au` | `pi_w` | `piQ` | `pi_c` | **CPI ye Q4** |
|---|---|---|---|---|---|---|---|---|---|---|---|
| **351.7 (baseline)** | 1.000000 | −0.3694 | −0.4074 | −0.6741 | −0.1820 | 0.1127 | −0.0640 | −0.1275 | −0.0875 | −0.0815 | **−0.1428** |
| 350.19 (X=0.3432 exact λ) | 1.000000 | −0.3694 | −0.4075 | −0.6724 | −0.1820 | 0.1127 | −0.0638 | −0.1270 | −0.0872 | −0.0813 | −0.1424 |
| 264.38 (X=0.2591) | 1.000000 | −0.3683 | −0.4085 | −0.5765 | −0.1792 | 0.1127 | −0.0521 | −0.0960 | −0.0712 | −0.0664 | −0.1160 |
| 150.20 (X=0.1472) | 1.000000 | −0.3669 | −0.4099 | −0.4543 | −0.1756 | 0.1131 | −0.0365 | −0.0549 | −0.0499 | −0.0466 | **−0.0809** |
| **67.04 (X=0.0657)** | 1.000000 | −0.3659 | −0.4109 | −0.3762 | −0.1729 | 0.1134 | −0.0255 | −0.0249 | −0.0359 | −0.0327 | **−0.0553** |
| 60.71 (X=0.0595) | 1.000000 | −0.3658 | −0.4110 | −0.3703 | −0.1727 | 0.1134 | −0.0248 | −0.0226 | −0.0349 | −0.0318 | −0.0534 |

**Deltas at the doctrinal candidate (351.7 → 67.04):**

| Block | Change |
|---|---|
| Real (`yhat_au`, `ln_Q`, `u_gap`) | **+0.9%, −0.9%, +0.6%** — essentially invisible |
| `d2y_gap` | −5.0% |
| `s_gap` | **−44%** (−0.674 → −0.376) |
| `pi_au` | **−60%** (−0.0640 → −0.0255) |
| `pi_w` | **−80%** (−0.1275 → −0.0249) |
| Year-ended CPI | **−0.143 → −0.055 pp** |

#### HYBRID (REGIME=2) — band ≤ 1.088043

| Candidate | max\|eig\| | nexp | nfwd | in band | `yhat_au` | `ln_Q` | `s_gap` | `u_gap` | `pi_au` | `pi_w` |
|---|---|---|---|---|---|---|---|---|---|---|
| 351.7 | **1.087599** | 3 | 3 | ✓ | −0.4149 | −0.5579 | −0.6093 | 0.1249 | −0.0519 | −0.1282 |
| 264.38 | **1.087599** | 3 | 3 | ✓ | −0.4186 | −0.5516 | −0.5831 | 0.1254 | −0.0454 | −0.0967 |
| 150.20 | **1.087599** | 3 | 3 | ✓ | −0.4234 | −0.5454 | −0.5488 | 0.1261 | −0.0381 | −0.0556 |
| 67.04 | **1.087599** | 3 | 3 | ✓ | −0.4269 | −0.5426 | −0.5238 | 0.1265 | −0.0328 | −0.0256 |

**HYBRID `max|eig|` is bit-invariant to `kappa_w`.** The binding root is the UIP discount root
`1/beta_uip`, which `kappa_w` does not touch. The tight band is not at risk from any candidate.

#### full-MCE (REGIME=1) — band ≤ 2.221267

| Candidate | max\|eig\| | nexp | nfwd | in band | `yhat_au` | `ln_Q` | `s_gap` | `u_gap` | `pi_au` | `pi_w` |
|---|---|---|---|---|---|---|---|---|---|---|
| 351.7 | 2.216785 | 11 | 11 | ✓ | −0.4104 | −0.4934 | −0.5940 | 0.0578 | −0.0491 | −0.0534 |
| 264.38 | 2.216790 | 11 | 11 | ✓ | −0.4099 | −0.4930 | −0.5803 | 0.0584 | −0.0450 | −0.0422 |
| 150.20 | 2.216797 | 11 | 11 | ✓ | −0.4091 | −0.4923 | −0.5604 | 0.0591 | −0.0392 | −0.0260 |
| 67.04 | **2.216802** | 11 | 11 | ✓ | −0.4084 | −0.4918 | −0.5439 | 0.0598 | −0.0344 | −0.0125 |

Movement is `1.7e-5` — five orders of magnitude inside the band. BK count holds `11 = 11` throughout.

**Regime ordering** (`VAR < MCE < HYBRID`, deeper = more negative) is **preserved at every
candidate** — at 67.04: `ln_Q` −0.4109 < −0.4918 < −0.5426; `yhat_au` −0.3659 < −0.4084 < −0.4269.

### 4.3 The binding constraint is not stability — it is policy validation

**No candidate destabilises the model.** All three gates pass everywhere, with the tight HYBRID band
literally untouched. The wage slope is IRF-consequential but it is **not** a stability risk.

The binding constraint is the **RBA monetary-transmission comparator**. `repin_irf.m:173` prints the
band **−0.10 … −0.25 pp** for first-year year-ended CPI. Fitting the sweep gives
`CPI_ye(X) ≈ −(0.0347 + 0.3138·X)` pp **[inferred — linear fit over 5 sweep points, R²≈1]**:

| Requirement | Implied X | Implied `kappa_w` |
|---|---|---|
| Stay inside the RBA band (`≤ −0.10 pp`) | **X ≥ 0.208** | **`kappa_w` ≥ 212** |
| Current anchor | X = 0.3432 | 351.7 → −0.143 pp ✓ mid-band |
| Doctrinal candidate | X = 0.0657 | 67.04 → **−0.055 pp ✗ outside** |

> **Every candidate derived from a current AENA estimator — 0.0595, 0.0654, 0.0657, 0.1472, and
> even the unrestricted 0.2591 (−0.116 pp, only just inside) — either fails or barely scrapes the
> RBA comparator band. Only the retained 0.3432 sits comfortably mid-band.**

Standing of that band **[stated]**: it occurs **once** in the repo, as a print string in
`repin_irf.m`. It is a **comparator annotation, not an enforced gate** — no assertion fires on it.
It is, however, the model's headline policy-validation claim and is carried in the RDP.

### 4.4 Honest reading of what the consequence analysis shows

The real block is nearly invariant to `kappa_w` — the wage-slack channel is **almost entirely a
nominal-block and FX-block phenomenon** in this model. So the choice of anchor does not change
AUSPAC's output story at all; it changes its **inflation-transmission** story by a factor of ~2.6
and its **wage-transmission** story by a factor of ~5. That is exactly the pin set the RDP leans on
for policy relevance.

---

## 5. RECOMMENDATION AND DECISION RULE

### 5.1 Recommendation: **DOCUMENT, do not repin — but correct the false attribution**

The task's own test is the right one: *"an irreproducible number replaced by a
differently-irreproducible number is not progress."* Applying it:

**Against repinning to 0.0657:**
1. It is **statistically indistinguishable from zero** (`t = 0.62` unconstrained; the QP value has
   no valid classical SE). Replacing a number that cannot be reproduced with a number that cannot
   be distinguished from zero is a lateral move.
2. 0.3432 **lies inside its 95% CI**. There is no statistical basis for asserting the current data
   reject the anchor.
3. It **breaks the model's headline policy validation** (year-ended CPI −0.055 pp vs the RBA band
   −0.10…−0.25 pp), which is a substantive regression in fitness for policy use — the exact purpose
   the model exists for.
4. It is **vintage-fragile**: the same estimator moved 0.0657 → 0.0654 on one quarterly refresh, and
   its own tracked precovid sibling moved 0.1127 → 0.0595 on a bug fix. Pinning a headline
   transmission constant to an insignificant coefficient imports that instability into every IRF.

**Against leaving things as they are:**
1. The **ESAT-BVAR attribution is factually false** in `au_pac.mod` (×2), `kappa_w_lambda_cache.txt`
   and `irf_uncertainty_bands.m`. This is not a nuance — it names an estimator that postdates the
   number by a month and has no wage equation. It must be corrected regardless of the value.
2. 0.3432 is currently **presented as an estimate**. Its estimation basis (synthetic ULC) is
   retired-as-spurious, and no current estimator reproduces it. Under the project's coefficient
   policy — *"impose theory targets, estimate speeds and short-run dynamics, calibrate only where
   unidentified — and disclose when you calibrate"* — the slack slope **is** unidentified on current
   data, so **calibration is the correct classification, and it must be disclosed.**
3. The live wage curve silently **mixes two estimators on two regressands** (λ_w, γ_w from the
   24-Jul AENA constrained run; κ_w numerator from the 30-May synthetic-ULC run). Undisclosed.

**The synthesis:** retain the value 0.3432 / `kappa_w = 351.7`, and **reclassify it from ESTIMATED
to CALIBRATED-DISCLOSED**, with the calibration target stated as what it actually is — the RBA
monetary-transmission comparator (X ≥ 0.208 to stay in band), which is a legitimate
theory/consistency target under project policy. This is the same reclassification already applied to
`sigma_q` on 2026-07-25 (IMPOSED, not CALIBRATED, pinned by a transmission-consistency inversion),
and it is precedented.

This is **not** a cosmetic outcome: it converts a false empirical claim into a true, disclosed
calibration claim, and it removes the anchor from the class of numbers that a future vintage refresh
might silently invalidate.

### 5.2 Explicit decision rule for the adjudicator

> **REPIN the anchor from 0.3432 to X only if ALL FOUR hold:**
>
> **(R1) Reproducible.** X is emitted by a **checked-in, force-tracked** results artefact produced
> by a committed estimator at the current vintage — not a commit message, not a doc table.
>
> **(R2) Commensurate.** X is a **contemporaneous** `%/q`-per-pp slack slope estimated on the
> **live LHS (AENA per employee)** in the **live functional form** (structural restrictions imposed,
> `gamma_w = 0`) — i.e. the row-3 space. PV-space slopes (rows 5–7) never qualify: the PV
> normalisation must come from `lambda_companion` per §5.11.
>
> **(R3) Identified.** X is **significant at 5% with the correct (negative-on-u) sign**, and its 95%
> CI **excludes zero**. *No current specification satisfies this.*
>
> **(R4) Validation-preserving.** The implied `kappa_w = 100X/λ` keeps first-year year-ended CPI
> inside the RBA comparator band −0.10…−0.25 pp — i.e. **X ≥ 0.208** — with all three stability
> gates passing and regime ordering preserved.
>
> **If any of R1–R4 fails → DOCUMENT and retain 0.3432.**
>
> **Status today: R1 ✗ (partially — row 3's artefact is untracked), R2 ✓, R3 ✗ (decisively),
> R4 ✗ (decisively). → DOCUMENT.**

The rule is deliberately biased toward documentation: R3 and R4 together mean the anchor moves only
when the data actually speak *and* the move does not degrade the model's policy validity. Note that
R3 and R4 are currently in **tension** — the only candidates near the RBA-band threshold (X ≈ 0.21+)
come from the *least* structurally valid specification (row 1). That tension is itself the honest
finding: **AUSPAC's wage-slack slope is pinned by policy-transmission validation, not by Australian
wage data, because Australian wage data on the national-accounts wage rate do not identify it.**
Say so in the RDP.

### 5.3 Actions if the adjudicator accepts DOCUMENT (none are landed here)

**Must-do (corrective — these are true/false errors, not preferences):**

1. `dynare/au_pac.mod:1162` and `:1164` — replace "ESAT-BVAR" with the true provenance: *constrained
   OLS (`estimate_wage_phillips_constrained.m`), commit `3829d8b`, 2026-05-30, on the then-current
   synthetic-ULC `pi_w`; the ESAT-BVAR supplied only `lambda_companion`, never the numerator.*
2. `dynare/aux/kappa_w_lambda_cache.txt` — same correction to the INVARIANT GUARDED header.
3. `dynare/irf_uncertainty_bands.m:164–171` — same correction; additionally **stop hardcoding
   `kappa_w_prod = 351.7`** (read it from `M_.params`, per CLAUDE.md's no-hardcoded-pins rule), and
   re-source or justify `rel_se = 1.1171`, which matches no current estimator.
4. `documentation/_provenance/model_spec/06-wages-phillips.md` L195 — close the open reconciliation
   note with this document's answer. Also correct the stale "live value is 24.5" claim in that file
   (live value is **351.7**).
5. **Reclassify** the anchor in `au_pac.mod` from estimated to **CALIBRATED-DISCLOSED**, stating the
   calibration target (RBA year-ended-CPI band, X ≥ 0.208) and the disclosure that `lambda_w`/
   `gamma_w` come from a *different* estimator run than the `kappa_w` numerator.

**Should-do (root cause — prevents recurrence):**

6. **Force-track the two production wage results files** in `.gitignore`, alongside the existing
   `!dynare/aux/kappa_w_lambda_cache.txt` exception:
   ```
   !data/pac_blocks/results_wage_phillips.txt
   !data/pac_blocks/results_wage_phillips_constrained.txt
   ```
   This is the actual root cause (§1.3), and it is a one-line fix.
7. **Regenerate the stale tracked precovid artefact** (03-Jul, pre-`dln_prod`-fix) — already done in
   the working tree, see §6.
8. Correct the register §1 span to **0.0595–0.2591** and note that 0.3220 was pre-bug-fix.

**Note on gate coupling:** were a repin ever adopted, the target `34.32` is **hardcoded in
`dynare/aux/check_tier3_sync.sh:258`** (`d2 = (eff-34.32)/34.32`) as well as in
`kappa_w_lambda_cache.txt`. A repin is therefore a **three-file** co-change plus a full IRF re-pin —
worth knowing before anyone attempts it.

---

## 6. Tree state — what this investigation changed

**Nothing was committed. `dynare/au_pac.mod` was not modified. No parameter was changed.**

**Tracked file modified (1):**
- `data/pac_blocks/results_wage_phillips_constrained_precovid.txt` — regenerated by re-running its
  own committed estimator. The committed content was **stale** (03-Jul-2026, pre-`dln_prod`-fix,
  `kappa = 0.1127`); the new content is the current-vintage, post-fix result (`kappa = 0.0595`).
  **This is a correction, and I recommend keeping it** — but it is a real diff and the human should
  adjudicate. Revert with
  `git checkout -- data/pac_blocks/results_wage_phillips_constrained_precovid.txt`.

**Untracked scratch scripts created (2):**
- `dynare/w1_kappa_sweep_r0.m` — REGIME=0 candidate sweep (T-matrix)
- `dynare/w1_kappa_sweep_fwd.m` — HYBRID / full-MCE counterfactual via `resol()`

**Regenerated but gitignored** (`.gitignore:19` `*.txt`, `:25` `*.mat`) — no tracked diff:
- `data/pac_blocks/results_wage_phillips.{mat,txt}` (was 10-Jul, pre-`dln_prod`-fix)
- `data/pac_blocks/results_wage_phillips_constrained.{mat,txt}` (was 24-Jul)
- `dynare/w1_kappa_sweep_*_log.txt`, Dynare build output under `dynare/+au_pac/` etc.

**Pre-existing untracked files, not mine:** `dynare/c1_comfx_*.m` (4 files).

**Gate battery was not re-run** — no parameter or data change was landed, and all counterfactual
solves were in-memory `M_.params` overrides that do not touch `au_pac.mod`. The baseline arm of every
sweep reproduced the committed gate values exactly (HYBRID `1.087599`, full-MCE `2.216785`, R0
`1.000000`), which is itself a passive confirmation that HEAD is self-consistent.
