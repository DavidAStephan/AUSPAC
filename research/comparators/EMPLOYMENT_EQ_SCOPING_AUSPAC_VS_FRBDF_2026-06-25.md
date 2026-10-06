# Employment Equation — Scope to the FR-BDF-**update** (WP #1044, 2026)

**Date:** 2026-06-25
**Sources:** wp736.pdf / FR-BDF.pdf = **original** FR-BDF (Lemoine et al., WP #736, 2019). FR-BDF-update.pdf =
**Re-estimated FR-BDF** (Dubois et al., WP #1044, May 2026) §3.4.3. AUSPAC = `dynare/au_pac.mod`.
**Question:** Scope bringing AUSPAC's employment block to the **2026 update's** design.

> **Headline:** AUSPAC currently replicates the **2019 original** employment-trend choice (trend = exogenous
> labour supply). The **2026 update deliberately abandoned that** for a **quasi-endogenous, FOC-anchored,
> filtered-output trend**, because the exogenous-trend version "rendered employers virtually neutral to the
> current economic conjuncture … overly strong dampening." The single change to track the update is on the
> **trend**, and it maps cleanly onto objects AUSPAC already has.

---

## 1. The FR-BDF-update employment block (eqs 29–32)

**Long-run target (eq 29)** — CES labour FOC, *unchanged from 2019*:
$$n^*_{S,t} = b_0 + q_t - \bar e_t - h_t - \sigma\,(\tilde w_t - p_{Q,t} - \bar e_t - h_t)$$
+1 on output, **−σ on the efficient real product wage**; σ estimated jointly with investment (≈0.53); only `b0` (=0.31) estimated.

**Short-run (eq 30)** — 4th-order PAC, *unchanged bar COVID dummies*: EC to `n*` at β₀=0.07, momentum β₁=0.44/β₂=0.12/β₃=0.12, **Okun** β₄·Δq̂ (0.13), growth-neutrality ω=0.34.

**Gap auxiliary (eq 31)** — **streamlined** vs 2019: dropped the rate and inflation gaps (insignificant), now just output gap + own lag (coeffs ~doubled):
$$\hat n^*_{S,t} = \beta_0\,\hat y_{t-1} + \beta_3\,\hat n^*_{S,t-1} + \varepsilon$$

**Trend-PV (eq 32):** $PV(\Delta\bar n^*_S)_{t|t-1} = \omega\,\Delta\bar n^*_{S,t-1}$ — calibrated unit-root (unchanged).

**THE CHANGE (§3.4.3, "One major change"):** the **trend of the target** `n̄*`.
- **2019 original:** in simulation, `n̄*` anchored to **exogenous demographics** = active population × structural-U (NAIRU) × salaried share. → employers neutral to the cycle; over-dampened.
- **2026 update:** `n̄*` anchored to the **FOC target (eq 29) using HP-filtered output** `q̄` in place of actual `q` (filtering preserves "absence of oscillations"). The trend now responds to persistent output and the real wage.

---

## 2. Map to AUSPAC — what already matches

| FR-BDF-update | AUSPAC | Status |
|---|---|---|
| σ (CES elast) | `sigma_nm = 0.545` ([au_pac.mod:1044](../dynare/au_pac.mod#L1044)) | ✅ ≈ identical, already used by investment |
| Capital FOC (the twin of eq 29) | `ib_hat = ln_Leff_cyc − sigma_nm·rKB_hat` ([1791](../dynare/au_pac.mod#L1791)) | ✅ **investment already FOC-anchored** |
| Filtered output `q̄` in `n̄*` | **potential output `ln_QN` / `ln_QN_nm`** ([1999](../dynare/au_pac.mod#L1999),[2154](../dynare/au_pac.mod#L2154)) | ✅ AUSPAC's potential IS the filtered output |
| Output gap `ŷ` in `n̂*` | `yhat_nm` | ✅ |
| SR 4th-order PAC + Okun | `pac_expectation_pac_n_nm` + `b0_n..b5_n` ECM ([1873–1881](../dynare/au_pac.mod#L1873)); SR Okun `b5_n·yhat_nm` | ✅ same machinery |
| Gap auxiliary eq 31 (output gap + lag) | `n_hat` belief: `rho_n_aux·n_hat(-1) + a_n_y·yhat_nm(-1) + …`, with **`a_n_i=a_n_pi=a_n_u=0`**, `a_n_y=0.257`, `rho=0.743` ([3563–3567](../dynare/au_pac.mod#L3563)) | ✅ **already streamlined to output-gap form** |
| Trend `n̄*` = filtered-FOC (real wage in trend) | `dln_n_star_bar = dln_pop_bar + dln_emprate + dln_lfp_star − **lambda_hyst·sigma_ces·rw_gap**` ([2408](../dynare/au_pac.mod#L2408)) | ⚠️ **the −σ·(real wage) term is present but GATED (`lambda_hyst=0`)** |

**So the gap auxiliary is essentially already the update's eq 31.** The *only* substantive divergence is the trend:
AUSPAC's `n̄*` (= `ln_N_star`) is the **2019 exogenous-supply** anchor (pop × participation × (1−NAIRU)), and the
real-wage substitution that the update folds into the trend is **switched off** in AUSPAC.

---

## 3. The change to make — the update's filtered-FOC trend anchor

The update's trend is `Δn̄* = Δq̄ − Δē − Δh̄ − σ·Δ(real wage trend)` with **filtered** output `q̄`. In AUSPAC's
potential/gap algebra, `Δq̄ − Δē − Δh̄` ≈ the existing supply-side labour growth (`dln_pop_bar + dln_emprate +
dln_lfp_star`, since potential `ln_QN` is built from effective labour supply). So the update reduces, in AUSPAC
terms, to:

```
dln_n_star_bar = dln_pop_bar + dln_emprate + dln_lfp_star  −  σ · Δ(PERSISTENT real product wage)
                 └──────────── current supply trend ──────────┘    └── the gated term, un-gated & FILTERED ──┘
```

i.e. **un-gate the existing `−σ·rw` term, but feed it a filtered/persistent real-wage object, not the raw
transitory `rw_gap`.** `rw_gap = pi_w − piQ − dln_prod` ([2849](../dynare/au_pac.mod#L2849)) is a *flow* wedge; the
update's `q̄`/`w̄` are *filtered* (low-frequency). The filtering is exactly what stops transitory wage blips from
moving the trend — the property AUSPAC currently buys by zeroing the whole term.

### Recommended implementation (single path — the update collapses the old "Option A vs B")
1. **New persistent real-wage object** `rw_trend` (SS=0): a low-pass / AR-smoothed cumulant of `rw_gap`
   (the persistent component of the efficient real product wage). One new state + SS=0 init.
2. **Re-point the trend:** replace `− lambda_hyst·sigma_ces·rw_gap` with `− kappa_n_rw·rw_trend` in
   `dln_n_star_bar` ([2408](../dynare/au_pac.mod#L2408)), `kappa_n_rw` defaulting to `sigma_nm` (reuse the CES σ;
   no new estimation). This makes the employment **trend** quasi-endogenous (responds to the persistent real
   wage) per the update.
3. **Gap auxiliary:** already update-shaped (`a_n_i=a_n_pi=a_n_u=0`, output-gap-driven). Optionally re-fit
   `a_n_y`/`rho_n_aux` on AU data (don't import the French β's). No structural change.
4. **SR equation:** already the 4th-order PAC + Okun; leave AU estimates as-is.

### Touchpoints
- `dln_n_star_bar` ([2408](../dynare/au_pac.mod#L2408)) + new `rw_trend` accumulator + SS=0 init.
- **Belief regen:** if `rw_trend` enters the trend that `n_hat`/the companion sees, re-run
  `aux_employment_nm.mod` → `regen_hpac.m` → `h_pac_n_nm_*`, then `check_belief_sync`. (If `rw_trend` only
  touches the *trend* `ln_N_star` and not the belief states, the companion is unchanged — confirm.)
- **3-regime BK gates** (`check_bk_var`, `check_bk` REGIME=2/1).
- **SS-neutrality:** `rw_trend ≡ 0` off-wage shocks → bit-identical for monetary/TFP/population shocks.

---

## 4. The one hard question — LR-neutrality

This re-activates a **trend** channel that `lambda_hyst = 0` deliberately gates (mandate 62e5262 "DO NOT
restore"; [[project_potential_output_hysteresis]]). The reconciliation, and the thing to verify, is:

- In FR-BDF the wage Phillips is **vertical in the LR** → u → NAIRU → LR employment = labour force × (1−NAIRU),
  **regardless of the FOC trend**. The filtered-FOC anchor only shapes the **medium-run** path; the real wage is
  the equilibrating price. So it is *responsiveness, not permanent hysteresis* — **iff** the wage-Phillips/NAIRU
  closure clears employment back to the supply path.
- AUSPAC must therefore demonstrate that with `rw_trend` live, a transitory shock leaves **no** permanent
  employment shift (the `hyst_check` / `hyst_check_fwd` gates: `ln_QN`/`ln_N_star` revert at long horizon), and a
  permanent real-wage shock settles consistently with `u → u*`. The **filtering** (rw_trend reverts) is the
  primary safeguard; the wage Phillips is the secondary one.
- If that reconciliation proves fragile, the **fallback** is to route `−σ·rw_trend` into the **cyclical** target
  `n_hat` instead of the trend (the old "Option A"): strictly mean-reverting, mandate-safe, captures the real-wage
  response in the medium run but not as a trend anchor. Less literally the update, but zero hysteresis risk.

---

## 5. Verdict & effort

- **AUSPAC is one change away from the update**, and that change is on the **trend**: swap the 2019 exogenous-supply
  anchor's gated `−σ·rw_gap` for the update's filtered-FOC term `−σ·rw_trend`. The gap auxiliary and SR PAC already
  match the update; `sigma_nm`≈σ and the investment FOC are already in place.
- **Effort:** small-to-medium. One new `rw_trend` state, one edited line, optional belief regen, and — the real
  work — the **LR-neutrality verification** (hyst gates) that the project's mandate demands. No new estimation
  (reuse `sigma_nm`).
- **Risk:** concentrated entirely in the trend-vs-LR-neutrality reconciliation (§4). The filtered design is exactly
  the update's own device for taming it; the cyclical fallback de-risks completely at the cost of literal fidelity.
- **Why it's worth it:** it closes the 2026-06-05 factor-demand audit item (employment not CES-derived), extends the
  FOC treatment AUSPAC already uses for capital to labour, and — per the update's own rationale — removes the
  over-dampening / "neutral to the conjuncture" defect of the 2019 exogenous-supply employment trend that AUSPAC
  currently inherits.

---

## 6. Experiment result (2026-06-25) — option (a) tried, **does not work**

Implemented the filtered-FOC trend (`rw_trend = rho_rwt·rw_trend(-1) + rw_gap`, `kappa_n_rw=σ=0.545`,
`rho_rwt=0.9`) and tested two placements:

**(i) Into the trend `dln_n_star_bar` (literal option a):** VAR gate **PASSES**, monetary IRF **bit-identical**,
LR-neutral. But a wage-shock IRF shows it is **economically inert**: `rw_trend +0.75→0`, `ln_N_star −0.41→0`
(correct −σ sign, reverts), yet `ln_N_eff = 0.000`, `ln_QN ≈ 0`, `yhat_au ≈ 0`, `u_gap ≈ 0`. Confirmed: `ln_N_star`
feeds only the dead `dln_prod_nf`, so the channel never reaches output/unemployment/prices.

**(ii) Into the live CES labour input `ln_N_eff` (feeds potential `ln_QN_nm`):** VAR gate **FAILS** — the monetary
IRF turns **perverse**: `yhat_au` peak **+4.60%** @Q27 (a tightening now *raises* output) vs the correct −0.37%,
breaching the sanity band (`irf=0`). Bounded (max|eig|=1.0) but economically wrong-signed, via the loop
potential→output-gap→Okun-employment→wages→`rw_trend`→potential. Reverted.

### Root cause — architectural, not a tuning failure
AUSPAC has **no production function on the actual/cyclical side**: output is demand-determined and employment
**follows** output (Okun `b5_n·yhat_nm`), it does not *produce* output. FR-BDF's "real wage → labour demand →
output" therefore has **no correct home** in AUSPAC:
- the **trend** `ln_N_star` is decoupled reporting → inert;
- **potential** `ln_N_eff` is supply-side (and FR-BDF itself pins potential by supply×(1−NAIRU)) → injecting the
  real wage there corrupts potential and reverses monetary transmission.

### What remains (not the literal update)
- **Cyclical route (`n_hat` → `ln_n_level` → `u_gap`):** the only *live* home that doesn't touch potential. Real
  wage up → labour demand down → measured `u` up → disinflation (correct sign), live on the **nominal/policy** side
  but not output. Costs: `n_hat` is a belief state (full `aux_employment_nm`→`regen_hpac`→`check_belief_sync`), and
  it changes `u_gap` semantics (currently pure `−ln_n_level`). Medium risk; the genuinely-promising next experiment.
- **Deeper re-architecture:** give AUSPAC an actual-side production function (employment a genuine output input).
  Major, and against the demand-determined-output design.
- **Status quo:** keep the supply-pinned employment + Okun — which *is* the 2019 FR-BDF design. The 2026 update's
  channel cannot be cheaply grafted on.

**Verdict: option (a) is not viable** — inert in the trend, destabilising in potential. Pursue the cyclical route
only if a real-wage→unemployment→inflation channel (not →output) is the goal; otherwise AUSPAC stays on the
faithful-to-2019 supply-pinned employment block.
