# WAPRO Phase 0 — VERDICT: **STOP. Do not proceed to Phase 1.**

> <!-- model-sha1: ff1c8d64c10e56147d0c5c3ae47927f6e81e47c9 | repo-head: eb2cf60 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-13 -->

**Status: Phase 0 RUN AND CLOSED NEGATIVE. The model and the estimators are untouched.**
No `.mod` parameter changed, no `data/pac_blocks/results_*` artefact overwritten, no gate run
(none was needed — nothing was changed).

- Harness: [P0_wapro_system_vs_single.m](P0_wapro_system_vs_single.m)
- Full output: [P0_RESULTS_system_vs_single.txt](P0_RESULTS_system_vs_single.txt)
- Scope this discharges: [SCOPE_wapro_joint_estimation.md](SCOPE_wapro_joint_estimation.md) §5 Phase 0

The SCOPE doc anticipated this outcome and named it correctly: *"'jointly estimated and still not
identified' is a stronger, more publishable disclosure than the current single-equation note, and
it discharges the question permanently."* That is what happened, and for two independent reasons —
one measured, one structural. The structural one is the more important, and it was not foreseen.

---

## 1. The structural reason — `kappa_pi` is not a parameter of the model `[stated]`

The whole case for WAPRO rested on one sentence in the SCOPE doc: *"the block in question is the
one place where the repo has already established, in writing, that its central slope parameter is
not identified single-equation."* That central slope parameter is `kappa_pi`.

`kappa_pi` does not exist in the compiled model.

```
$ python3 dynare/aux/model_facts.py kappa_pi
kappa_pi: not a parameter, variable or shock in the compiled model.
  did you mean: kappa_pi_belief, kappa_pi_us
```

Same for `lambda_pi` and `alpha_pc`. AUSPAC has **no structural CPI Phillips curve**. CPI is a
component aggregate ([au_pac.mod:2138](../../dynare/au_pac.mod#L2138)), and
[au_pac.mod:3117](../../dynare/au_pac.mod#L3117) sets

```
pi_au_core = pi_c + eps_pi;
```

so the CPI inherits the consumption deflator rather than carrying a slack slope of its own. The
only place a CPI Phillips slope exists in this model is the **frozen belief-companion row**
[au_pac.mod:1980](../../dynare/au_pac.mod#L1980), `b_pi_au_gap`, with `kappa_pi_belief = 5.1182`
(percent-native `0.0512 × 100`) and `alpha_pc_belief = −0.0002`.

Two consequences, both binding:

1. **A joint estimator cannot improve a parameter that has no structural equation to be jointly
   estimated with.** `estimate_cpi_phillips.m` estimates the *belief row's* shape. The COVID ladder
   in `results_cpi_phillips.txt` is a real and correctly-adjudicated finding about that row — but it
   is not a finding about a live structural slope, because there isn't one.
2. **The belief companion is a closed item.** "The insulated belief VAR" is on the
   do-not-re-litigate list, and by doctrine the companion takes **predetermined** regressors only.
   That is the lagged timing, which register §1.-33 already established is a *different object*
   from the ladder's contemporaneous design (`alpha_pc` 0.3826 t=4.40 contemporaneous vs 0.0425
   t=0.51 lagged).

This is exactly the failure mode `CLAUDE.md` warns about: the SCOPE doc reasoned from prose (an
estimator's results file, and its own §4 table) rather than from the compiled model. Its §4 row
*"GDP-deflator NKPC | `piQ` | exists, single-equation"* is true, and the `pi_w` row is true, but the
implied third member of the system — a CPI Phillips curve with an estimable slack slope — is not.

Also stale in the SCOPE doc: it quotes `kappa_w = 351.7` `[superseded]`. The compiled value is
**417.2426**, re-pinned 2026-08-11 ([au_pac.mod:1191](../../dynare/au_pac.mod#L1191),
register §1.-34).

## 2. The structural reason, part two — two of WAPRO's four equations don't exist here `[stated]`

ECB-MC's WAPRO jointly estimates a **reduced form** in {output gap, inflation, wages,
unemployment}: each of the four has its own stochastic law of motion. In AUSPAC two of the four are
accounting identities with no residual and no coefficients:

| WAPRO object | AUSPAC | |
|---|---|---|
| output gap | [au_pac.mod:2118](../../dynare/au_pac.mod#L2118) `yhat_au = ln_Q - ln_QN;` | identity |
| unemployment | [au_pac.mod:2527](../../dynare/au_pac.mod#L2527) `u_gap = -ln_n_level + phi_lfp * lfp_gap;` | identity |

Both are pinned by the demand and labour blocks of a 431-variable structural model. There is no
four-equation reduced-form subsystem here to estimate jointly. The largest system that exists is
**two** behavioural equations in which `yhat_au` and `u_gap` enter as *generated regressors* — and
per §1 one of those two is a belief row, not a structural equation.

## 3. The measured reason — there is no cross-equation information to pool `[stated]`

Phase 0 was still run on the two-equation system, on a single common sample built by date
(1993Q4–2024Q4, N=125), because the SCOPE doc asked a well-posed empirical question and it deserved
a measured answer rather than only an argument.

**The OLS leg reproduces both shipped estimators exactly** (all 12 coefficients agree to 4 dp at
N=126 — see the reproduction anchor in the results file). So what follows is an estimator effect,
not a rebuild artefact.

**Cross-equation residual correlation is essentially zero:**

| variant | ρ(e_CPI, e_wage) | Breusch–Pagan LM | χ²(1) 5% crit | verdict |
|---|---|---|---|---|
| A — shipped, no COVID dummies | −0.0116 | 0.017 | 3.84 | cannot reject diagonality |
| B — + 6 COVID dummies | −0.0093 | 0.011 | 3.84 | cannot reject diagonality |

SUR's entire efficiency gain comes from that correlation. With ρ ≈ 0 there is nothing to exploit,
and SUR is numerically OLS:

| | kappa_pi | se | t | | kappa_w | se | t |
|---|---|---|---|---|---|---|---|
| **A** OLS | −0.0522 | 0.0489 | −1.07 | | 0.3281 | 0.1589 | 2.06 |
| **A** SUR | −0.0521 | 0.0478 | −1.09 | | 0.3267 | 0.1551 | 2.11 |
| **B** OLS | 0.0874 | 0.0686 | 1.27 | | 0.3491 | 0.1934 | 1.80 |
| **B** SUR | 0.0867 | 0.0652 | 1.33 | | 0.3457 | 0.1839 | 1.88 |

SUR moves the point estimates by ≤1% and tightens the standard errors by 2.4% (A) and 4.9% (B).
**The decision gate asked for a material move and tightened standard errors. It got neither.**

### 3a. 3SLS was run too, because SUR cannot answer the identification question

This is worth recording because it is the part the SCOPE doc's Phase 0 design would have missed.
SUR buys efficiency from cross-equation error correlation; it does **not** repair endogeneity, and
it assumes every regressor is uncorrelated with the contemporaneous error of *every* equation. This
block violates that by construction — the wage equation's regressor `pi_c` **is** (up to `pibar`)
the CPI equation's dependent variable, contemporaneously. So OLS on the wage equation is
inconsistent, SUR is inconsistent in the same way, and 3SLS is the estimator that actually speaks
to identification. Instruments: exogenous {const, `dln_pcom`, `dln_pcom(-1)`, `pibar`} plus all
t−1/t−2 lags (15 columns; 21 with dummies). Structural equations keep the shipped contemporaneous
timing — lags appear **only** as instruments, so the two `alpha_pc` timings are never mixed.

Result: instrumenting **widens** the standard errors rather than narrowing them.

| | kappa_pi | se (× OLS) | t | | kappa_w | se (× OLS) | t |
|---|---|---|---|---|---|---|---|
| **A** 3SLS | −0.0619 | 0.0523 (×1.07) | −1.18 | | 0.5685 | 0.2157 (×1.36) | 2.64 |
| **B** 3SLS | 0.0703 | 0.0717 (×1.05) | 0.98 | | 0.1425 | 0.3084 (×1.59) | 0.46 |

The first stage is the reason: first-stage R² is 0.42–0.56 for `pi_c` and 0.27–0.33 for `dln_prod`.
There are no strong instruments in this dataset for the contemporaneous price and productivity
legs, which is a data fact and not something a prior can fix.

Note the honest bad news in variant B: under the COVID-controlled specification the wage slack
slope **loses significance entirely** under IV (t = 0.46). The `kappa_w` t = 2.06–2.64 that
survives in variant A is the uncontrolled specification — the same specification the CPI ladder
already established is a COVID artefact for `kappa_pi`. Nothing here supports a stronger slack
slope than the model already ships.

## 4. What this rules out, and what it leaves open

**Ruled out — do not re-chase:**

- **Porting WAPRO as a jointly-estimated system.** Two of its four equations are identities here,
  and its third (`kappa_pi`) has no structural counterpart. `[stated]`
- **SUR anywhere in the wage/price block.** ρ ≈ 0, LM ≈ 0.01–0.02 against a 3.84 critical value,
  measured on both specifications. There is no cross-equation correlation to exploit, so no
  variant of SUR — Bayesian or otherwise — gains anything from pooling these two equations.
  `[stated]`
- **Phase 1 (Bayesian system) as scoped.** Its premise was that Phase 0 would show identification
  is recoverable jointly. It is not. A Bayesian version of an unidentified system returns its
  prior, and by the coefficient policy that is a calibration that must be disclosed as one — i.e.
  it would buy a worse-documented version of what the model already does honestly.

**Left open (and *not* opened by this run):**

- Whether the **belief-companion row** `b_pi_au_gap` should carry `kappa_pi_belief = 5.1182`
  is a live question about a closed object, governed by the insulated-belief-VAR ruling and the
  predetermined-regressor doctrine. Phase 0 says nothing about it and should not be cited on it.
- **The shipped estimators do not share a sample.** `estimate_okun_nairu.m` reads `dataset.csv` /
  `extended_dataset.csv`; the CPI and wage estimators read `estimation_data.mat` + the L2 layer.
  Different vintages. Harmless for single-equation work, and Phase 0 rebuilt on the intersection
  rather than relying on it.

**Opened and closed in the same pass — see §4a.** The wage-estimator-vs-equation mismatch.

## 4a. W1 — the actionable residue, measured `[stated]`

Harness [W1_wage_estimator_vs_equation.m](W1_wage_estimator_vs_equation.m), output
[W1_RESULTS_wage_estimator.txt](W1_RESULTS_wage_estimator.txt).

`estimate_wage_phillips.m` transcribed the compiled `pi_w` in its header (against a stale
`au_pac.mod:1180` reference) and then fitted a design matrix missing three legs with non-zero
compiled coefficients: `lambda_rw = 0.03` (`rw_gap(-1)`), `lambda_rw_lvl = 0.055`
(`ln_rw_level(-1)`, a closed load-bearing ruling) and `kappa_spill = 0.3908`. Omitted regressors
correlated with included ones bias everything, so this is a testable claim about bias.

The `ln_rw_level` analogue is not invented here: `rw_gap = pi_w − piQ_dom − dln_prod` is labour-share
growth, so its level is the demeaned log labour share — **the same series `lambda_rw_lvl` was pinned
on** ([estimate_lshare_break.m:23](../../data/pac_blocks/estimate_lshare_break.m#L23)), rescaled
×100 from log points to the model's percent class. Three nested specs, one sample fixed by the
widest, N=126; S0 reproduces the shipped estimator exactly.

| | S0 shipped | S1 +flow leg | S2 +both legs | S2−S0 |
|---|---|---|---|---|
| `lambda_w` | −0.1143 | −0.1200 | −0.1069 | +0.007 |
| `gamma_w` | −0.3687 | −0.3701 | −0.3593 | +0.009 |
| `kappa_w` (per pp) | 0.3834 | 0.3867 | 0.3582 | −0.025 |
| R² | 0.1953 | 0.1954 | 0.2005 | |

**Verdict: the mismatch is real but immaterial, and neither omitted leg is identified.** Fitted
`lambda_rw` is −0.0126 — **wrong-signed** against the compiled +0.03 — at t = +0.17. Fitted
`lambda_rw_lvl` is +0.0292: right sign, about half the compiled 0.055 (which was itself set by a
PROMOTE_HALF rule), at t = −0.87. `kappa_spill·share_n_m ≈ 0.0078`, three orders below the other
legs, so that leg was omitted with its magnitude disclosed rather than chased.

**Action taken:** the legs are deliberately **not** added — two unidentified regressors would only
add noise to the three coefficients the estimator exists to report, and `lambda_rw_lvl` keeps its
own estimator. Instead the header now states its scope, cites this evidence, and has its stale line
reference corrected. Comment-only; re-run confirms the artefact's numbers are byte-identical.

## 5. Register disposition — LANDED

Closed negative as **§5.46** in `research/open project issues.md`, with the two-part reason and the
measured SUR/3SLS numbers so the closure is falsifiable rather than an argument. The W1 residue is
recorded inside §5.46 as resolved rather than as a new open item.

**Tree state:** `dynare/` untouched (`git diff --stat` empty, `model_facts --check` FRESH, Check E
and Check J PASS). Two edits outside `research/`: the comment-only estimator header, and §5.46.
Check G passes on every added line. **Not committed — the human commits.**
