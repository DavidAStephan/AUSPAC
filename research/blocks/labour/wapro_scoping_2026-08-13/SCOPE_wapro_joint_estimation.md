# SCOPE — WAPRO-style joint estimation of the wage–price–gap block

> <!-- model-sha1: ff1c8d64c10e56147d0c5c3ae47927f6e81e47c9 | repo-head: eb2cf60 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-13 -->

> ## ⛔ SUPERSEDED 2026-08-13 — Phase 0 RUN, project CLOSED NEGATIVE
>
> **Read [P0_VERDICT.md](P0_VERDICT.md) instead. Do not act on the plan below.**
> Phase 0 was executed and the decision gate failed on two independent grounds:
> (1) **`kappa_pi` is not a parameter of the compiled model** — AUSPAC has no structural CPI
> Phillips curve, so §2's motivating case is about a coefficient that only exists in the frozen
> belief-companion row; (2) cross-equation residual correlation is **≈ 0** (Breusch–Pagan LM
> 0.01–0.02 vs a 3.84 critical value), so SUR has nothing to pool. Two of the four WAPRO
> equations are accounting identities here. This document is kept as the record of what was
> proposed and why, not as a live plan.
>
> Also corrected: §6 below quotes `kappa_w = 351.7` `[superseded]`. The compiled value is
> **417.2426**, re-pinned 2026-08-11 (`au_pac.mod:1191`, register §1.-34).

**Status: SCOPED, NOT STARTED. Nothing in the model or the estimators has been changed.**
This document is written for a session with no memory of the one that produced it. Read it
end-to-end before touching anything, then read `research/open project issues.md` for rulings.

---

## 1. The problem, in one paragraph

AUSPAC estimates its wage equation, its CPI Phillips curve, its NAIRU/Okun relation and its
deflator ECMs as **separate single-equation OLS regressions**, one script per equation
(`data/pac_blocks/estimate_wage_phillips.m`, `estimate_cpi_phillips.m`, `estimate_okun_nairu.m`,
`estimate_cpi_ecm_and_pic_lag.m`, …). ECB-MC estimates the same four objects — output gap,
inflation, wages, unemployment — **jointly, as one reduced-form system, with Bayesian
techniques** (`[stated]`, wp3119 §2.1 and Appendix A.2.3). The block is called WAPRO
(Wage-Price-Output gap) and is inherited from ECB-BASE, derived in Angelini et al. (2019).

This matters for AUSPAC specifically because the block in question is the one place where the
repo has already established, in writing, that **its central slope parameter is not identified
single-equation**.

## 2. Why this block and not another — the evidence that already exists

`data/pac_blocks/results_cpi_phillips.txt` contains a COVID ladder on `kappa_pi`, the slack
slope of the CPI Phillips curve `[stated]`:

| specification | `kappa_pi` | se | t | N |
|---|---|---|---|---|
| full sample, 6 COVID dummies (2020Q1–2021Q2) | +0.0878 | 0.0684 | 1.28 | 126 |
| full sample, no dummies (the old standing claim) | −0.0517 | 0.0488 | −1.06 | 126 |
| pre-COVID only (to 2019Q4), no dummies | +0.0758 | 0.0804 | 0.94 | 106 |
| 2020Q1 onward only, no dummies | **−0.2065** | 0.0952 | **−2.17** | **20** |

The file's own verdict: the "AU CPI Phillips is genuinely flat" finding is **superseded**; the
only significant row in the ladder is a 20-observation COVID subsample whose sign flips.
**Flatness was never established — non-identification was.** The same file records that on the
ESAT belief-row design (lagged price legs) the controlled slope is +0.1397, t = 2.07 — a
different object, not a supersession, but agreeing on the point at issue.

That is the textbook case for a system estimator: a structural slope that single-equation OLS
cannot pin down, in a block where the other equations carry information about it.

⚠ **Do not re-run the ladder expecting a different answer.** It is settled and its scope note is
explicit. The open question is whether a *joint* estimator recovers identification, not whether
the single-equation one does.

## 3. What ECB-MC actually does — the specification to port

All `[stated]` from wp3119 Appendix A.2.3, pp. 44–47.

**Price inflation (GDP deflator), eq. 36** — reduced-form NKPC after Galí et al. (2012) with a
variant of Cogley & Sbordone (2008); marginal cost approximated by a **combination of the output
gap and the wage gap**:

```
π_t = 1/(1+β_π δ_π) [ (1 − δ_π + δ_π β_π − β_π) π̄_t
                      + β_π E_t π_{t+1} + δ_π π_{t-1}
                      + β_ŷπ ŵ_t + (α/(1−α)) ŷ_t ] + e^π_t
```

**Time-varying inflation attractor, eq. 37:**
```
π̄_t = (1−β_π̄) π_ss^EA + β_π̄ π̄_{t-1} + δ_π̄ (π_{t-1} − π̄_{t-1}) + e^{π̄}_t
```

**Wage inflation, eq. 47** — wage-inflation *gap* as a reduced-form NKPC, relating it to future
wage inflation, past/present/future domestic price inflation, present and future euro-area price
inflation, the **deviation of the labour share from its trend**, the deviation of trend output
growth from steady state, and the **unemployment gap**:
```
π^w_t + π^C_t = 1/(1+β_w δ_w) [ (1−β^w_π)(1−δ^w_π)(π̄_t + Δȳ_t)
                 + β^w_π E_t(π^w_{t+1} + π^C_{t+1}) + γ^w_π (π^w_{t-1} + π^C_{t-1})
                 − β^w_û û_t + ξ_w ŵ_t ] + e^{π^w}_t
```

**HICP sub-components, eqs. 38–46** — long-run `p* = (1−ω) p_y + ω p_m`, where **ω is the import
content in final use of that sector, from Input/Output tables**; short-run ECMs with **dynamic
homogeneity imposed**.

**Estimation:** Bayesian, as a system. For the other (non-WAPRO) blocks ECB-MC uses two-stage
ECM + Bayesian, or single-equation Bayesian.

## 4. What AUSPAC already has, and what it does not

| WAPRO element | AUSPAC counterpart | Status |
|---|---|---|
| GDP-deflator NKPC | `piQ` (`au_pac.mod` `[name='piQ']`, L2183) | exists, single-equation |
| Inflation attractor π̄ | `pibar_au`, semi-endogenous (`omega_pibar` de-anchoring, reverts to `pi_ss`) | exists, and is *already* eq. 37's shape |
| Wage NKPC | `pi_w` (L2536) — AENA basis, `lambda_w`, `gamma_w`, `kappa_w` on `pv_u_gap` | exists, single-equation |
| Unemployment gap | `u_gap` (L2524), accounting identity to cyclical employment | exists |
| Output gap | `yhat_au` (L2116) | exists |
| HICP components w/ I-O import content | `pi_au_food` / `pi_au_energy` / core, and the `mu_iad_*` I-O import-content machinery (Package A) | **already aligned or ahead** |
| Dynamic homogeneity imposed on deflator ECMs | imposed on {own lag, cost legs, `pibar_au`} | **already there** |
| Labour-share-from-trend term in the wage equation | `lambda_rw_lvl` on `ln_rw_level(-1)` | partial analogue |
| **Joint/system estimation** | — | **ABSENT. This is the gap.** |
| **Bayesian layer** | — | **ABSENT** (`estimate_esat_bvar.m` is a BVAR for the belief companion only) |

**The honest headline: AUSPAC has essentially all of WAPRO's equations already. What it lacks is
the estimator.** This is not a re-specification project. It is an estimation project.

## 5. Proposed scope

### Phase 0 — decide whether this is worth doing (do this first, it may stop here)
- Build the system's reduced form on AU data *outside* the model: `{yhat_au, piQ (or pi_au),
  pi_w, u_gap}` with the existing observable mapping.
- Estimate it two ways on the same sample: (a) equation-by-equation OLS, reproducing the current
  shipped coefficients; (b) as a system (SUR first — cheap, no priors, and it answers the
  cross-equation-correlation question on its own).
- **Decision gate:** if SUR moves `kappa_pi` / `kappa_w` materially and tightens their standard
  errors, continue. If it does not, **stop and write that up** — "jointly estimated and still not
  identified" is a stronger, more publishable disclosure than the current single-equation note,
  and it discharges the question permanently.

### Phase 1 — Bayesian system (only if Phase 0 passes)
- Priors: AUSPAC has no panel to pool across, so ECB-MC's "pooled FGLS mean as prior" route is
  unavailable. Substitutes, in order of defensibility: (i) the family's published values
  (ECB-MC/ECB-BASE/FR-BDF) as prior means with honest dispersion; (ii) AU peer models
  (MARTIN, peer AU models) where they estimate the same object; (iii) weakly-informative priors
  centred on theory sign restrictions only.
- **Every prior must be recorded with its source.** This is the `@prov` discipline applied to
  priors, and it is the main thing that would make the result auditable rather than tuned.
- Tooling: Dynare's `estimation()` is the obvious host, but note the model is `stoch_simul`-based
  and this block would be estimated *as a sub-system*, not as the full 431-variable model. A
  standalone MATLAB sampler over the 4-equation reduced form is probably simpler and is certainly
  easier to gate.

### Phase 2 — landing
- Coefficients enter `au_pac.mod` through the normal route: named parameters, `@prov` tags
  pointing at the new artefact, status classified (estimated vs imposed vs calibrated).
- Full standing battery. Expect IRFs to **move** — this is a genuine parameter change, not a
  refactor, so `repin_irf` + `derive_nominal_pins` + `derive_supply_pins` will need re-running
  and the paper's pinned numbers will change.

## 6. Constraints and rulings that bind this work

- **Never impose a stylised fact against a significant estimate** (lesson, 2026-06-14). If the
  system returns a significant slope, it ships even if it is inconvenient.
- **Coefficient policy:** impose theory targets, estimate speeds and short-run dynamics,
  calibrate only where unidentified — and disclose when you calibrate. A Bayesian posterior
  dominated by its prior **is** a calibration and must be disclosed as one.
- **No std/variance matching** as an accept/reject criterion (closed ruling) — do not grade the
  system by how well simulated moments match data moments.
- `kappa_w` = ~~351.7~~ **417.2426** (`[superseded]` 2026-08-11; λ ≈ 0.0823) exists to offset the PV normalisation. Any wage-equation
  re-estimation must respect that scaling or it will look like a 3,500× error. See Tier-3 Leg D
  (`check_tier3_sync.sh`), which pins `kappa_w × λ`.
- `alpha_pc` timing trap: the direct estimator returns 0.3826 (t = 4.40) with `piQ_gap`
  **contemporaneous**; a companion VAR needs predetermined regressors and at the lagged timing
  the same coefficient is 0.0425 (t = 0.51). **Different objects.** Recorded at register 1.-33.
  Do not let a system estimator silently mix the two timings.

## 7. Acceptance criteria

1. Phase 0 produces a written comparison of single-equation vs SUR on an identical sample, with
   the decision recorded either way.
2. If it proceeds: every prior has a cited source; every posterior is reported with its prior so
   the reader can see how much the data moved it.
3. All three stability gates pass; Tier-3 11/11; appendix and Check I consistent.
4. IRF pins re-derived, and the *size and direction* of any transmission change stated
   explicitly rather than left for a reader to diff.

## 8. What this is NOT

- Not a re-specification of the wage or price equations. The equations stay.
- Not an adoption of ECB-MC's HICP architecture — AUSPAC's I-O import-content machinery already
  does that job and is arguably further along.
- Not a reopening of the flat-Phillips question. That is settled: non-identification, not
  flatness.

## 9. Sources

- `references/ecb-mc.pdf` — §2.1 (pp. 13–14, estimation and solution); Appendix A.2.3
  (pp. 44–47, WAPRO equations 36–47). `pdftotext` works on this file.
- Angelini et al. (2019) — the ECB-BASE derivation of WAPRO, cited by wp3119 as the source.
- `data/pac_blocks/results_cpi_phillips.txt` — the identification ladder.
- `research/comparators/ecbmc_code_comparison_2026-08-13/ECBMC_vs_AUSPAC_CODING_APPROACHES.md` — why this was
  singled out as the one substantive thing worth taking from ECB-MC.
