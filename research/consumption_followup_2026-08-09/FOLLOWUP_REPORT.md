<!-- model-sha1: 0e4cbb709dc3eb9a5237de1b6b3e41dc43b4d8ba | repo-head: 7c72e94 | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-09 -->

# Consumption follow-up — the eleven open items worked to a verdict

Follow-up to `XM_CONSUMPTION_SPEC.md` (the C1–C4 re-wiring). That pass listed what it had
deliberately NOT done; this one runs all of it. **Four adoptions, four negatives/clearances,
two data-side validations, one costing.**

Artefacts: `results_x1_consumption_sr.txt` (SR estimation battery, 15 specs × 4 windows),
`results_x2_saving_and_propH.txt` (saving identity + prop_H stock),
`dynare/diagnostics/xm_consumption_probe_report.txt` (beta_cp and a_c_pv probes).

---

## ADOPTED (4)

### XM-C5 — the level-gap hand-to-mouth legs are RETIRED (`b_HtM`, `b_HtM_tr`, `b_HtM_pr` → 0)

The one place AUSPAC's consumption function did something **no reference model does**.
`b_HtM*(wt_H_real_gap − yhat_au)` is a LEVEL gap inside a GROWTH equation, so steady state
gives `c = c_hat + (b_HtM/b0_c)·X` — a **1.60× long-run level effect sitting outside the
target the error correction is supposed to define**. FR-BDF-update eq.35, ECB-BASE eq.B.41,
ECB-MC eq.7 and PEER-B hhblock:90 all use growth forms with no long-run level content.

Made sharper by XM-C2: FR-BDF *replaced* its proxy with the growth term, AUSPAC had *added*
one alongside, so it carried both forms at 0.32 + 0.18 against a family θ of 0.10–0.36.

**The AU evidence is unambiguous** (`results_x1_consumption_sr.txt`, X1.A vs X1.B, predetermined
inference-grade form):

| window | b_HtM (t_HAC) | R̄² with | R̄² without | alpha_c_wb without (t_HAC) |
|---|---|---|---|---|
| full 1993Q2–2026Q1 | +0.019 (0.26) | 0.7650 | **0.7668** | 0.1914 (2.24) |
| to 2024Q4 | +0.026 (0.34) | 0.7656 | **0.7675** | 0.1953 (2.24) |
| pre-COVID | −0.034 (−0.72) | 0.2268 | **0.2319** | 0.1424 (2.09) |
| 2020–21 dropped | −0.018 (−0.41) | 0.3293 | **0.3344** | 0.1383 (2.11) |

Adjusted R² **rises in every window** without it — it costs a degree of freedom and buys
nothing. Insignificant in all 15 P5 specs too (|t| ≤ 1.01, wrong-signed in 11).

`alpha_c_wb` **not** re-written back: the retired-spec estimate 0.1914 is 0.09 standard errors
from the incumbent 0.18, which sits inside every window. Chasing it would be noise.

**Where the channel went:** level response to income composition now lives in the TARGET at
the family's own propensities (C4), growth response in the SHORT-RUN equation (C2). Level in
`c*`, growth in `Δc` — the family's architecture, replacing AUSPAC's both-in-both.
Bonus: `alpha_c_wb = 0.18` now reads directly as an implied rule-of-thumb share, **inside the
ECB-MC country range 0.013–0.237**.

⚠ Recorded: the "`b_HtM = 0.32` ≈ ECB-BASE's estimated θ" comparison in earlier reviews is a
**category error** — ECB-BASE's θ multiplies a growth term, `b_HtM` multiplied a level gap.

### XM-P4 — stock-flow wealth accumulation (the design rejected on 2026-08-08 now passes)

Implemented exactly as `P4_SPEC.md` preserved it:
- `fwstock_gap = (1−theta_fw)·fwstock_gap(−1) + s_fw·s_H_gap(−1) + …` (ECB-MC eq.52 NFW).
  `theta_fw = 0.05`, `s_fw = 0.0625` structural flow-to-stock (1/16, the wealth-to-quarterly-GDP
  ratio). The stock's persistence is now an **implication of accumulation**, not the free
  `rho_fw = 0.802`.
- `wealth_gap` gains `+kappa_ihq·ln_ih_level(−1)`, `kappa_ihq = 0.10` (ECB-MC eq.51 GHW).
  Before this a dwelling-investment boom raised household wealth by **nothing**.

`rho_fw` and `omega_sav` **deleted, not zeroed** — unlike `alpha_c_w`/`alpha_c_r`, which still
multiply live terms, these multiplied nothing after the rewrite. `find_dead_names.py` confirms 0
dead params.

### 3b — `alpha_tr_tauG` restored 0.05 → **0.40**

The gate-constrained placeholder is gone and **the ruling it was waiting for was not needed**:
the tension was an artefact of where the nominal headroom had been spent. At 0.40 (the
France-equivalent loop gain, `(1−rho_tr)·0.40/tau_G_ss = 3.08` vs FR-BDF's 3.125): full-MCE CPI
−0.1376 %/q, all three regimes PASS, and `eps_tot_perm` reversion holds at −0.025% end — the
`w_G_res`/`tau_G_res` netting twins still keep commodity windfalls out of the transfer channel.

### Dead-parameter cleanup

`rho_fw`, `omega_sav` deleted; glossary rows dropped; dims **433/93/731**.

---

## TESTED NEGATIVE / CLEARED (4) — recorded so they are not re-chased

### 4a — `b1_c`: NOT adopted, and the reason is now on the record

Genuinely window-dependent, and the pattern is the one the register already ruled not
adopt-grade for the policy-rule Δu leg — **significant only when COVID is DELETED**:

| window | b1_c (t_HAC) |
|---|---|
| full | −0.0952 (−1.48) ← the clamp's stated justification, still TRUE |
| to 2024Q4 | −0.0896 (−1.41) |
| pre-COVID | +0.0757 (0.58) — right sign, not significant |
| 2020–21 dropped | **+0.1297 (2.40)** — significant, ≈ FR-BDF's +0.17 |

Probed at 0.13: costs a further **6.7% deepening** of the monetary IRF (−0.5536 → −0.5907) on
top of C5 — a material behavioural change bought with a window choice. It is also a **Tier-3
event**, not a scalar edit: `b1_c` is mirrored in `aux_consumption.mod` (h_pac_c) *and*
`aux_consumption_dd.mod` (the kappa_c_gn mint). Adoptable if a future vintage restores
significance with COVID retained.

### 4b — PEER-B's Δu leg in short-run consumption: NEGATIVE

`c(9)·d(rnu)` (PEER-B hhblock:90), tested on the **clean** `supply_data.mat` urate vintage:
−0.061 (t −0.13) full, −0.414 (−1.59) pre-COVID, −0.399 (−1.57) ex-COVID, +0.104 (0.19) lagged
and wrong-signed. Right sign in two windows, **never significant**. Closes negative.

### 2a — `beta_cp` permanent-ToT exposure: CLEARED

The concern was that C4's first non-zero `beta_cp` routes `pcom_level` (an observed LEVEL) into
the long-run target. Measured: `eps_tot_perm` reversion ratio **0.0685 → 0.0642** and `eps_pcom`
0.0002 → 0.0001 — it *improves*. The tilt form nets `prop_H` against `yh_inc_agg`, which itself
contains `w_sav_P·prop_H`, so the route is partly self-cancelling. No action.

### 2d — `alpha_c_wb` estimator provenance: CLEAN

P5's ⚠⚠ finding was that `l2_data_layer_v2.mat`'s `u_hat` is two quarters out of step,
contaminating **`data/pac_blocks` wage estimators**. `f6_data.m` builds `pi_w` directly from ABS
`A2302915V`/employment via `get_series` and touches neither object. The 0.1834 estimate is not
exposed. (Only `f6_pac_machinery.m` loads `l2_data_layer.mat` — a different file, and not the
alpha_c_wb regression.)

---

## VALIDATED (2)

### 2b — `w_sav_L/T/P` against the measured ABS saving ratio: **PASS**

C1 and C2 made these weights load-bearing in two new places (`yh_inc_agg`, which four `c_hat`
legs net against; and the C2 transfer scaling). They had never been confronted with the thing
the identity claims to reproduce.

- Weights re-derive to **±0.0003** (w_sav_L 0.8957 vs 0.896; w_sav_T 0.1541 vs 0.154;
  w_sav_P 0.1321 vs 0.132; c_share_sav 0.8258 vs 0.826). C2's scaling ratio 0.1720 vs live 0.1719.
- **corr(model `s_H_gap`, measured ABS saving-ratio gap) = +0.79**, regression slope +0.74,
  sd ratio 1.068 over 267 quarters. Comovement check only — std-matching is retired as an
  accept/reject criterion (register ruling).
- AR(1) of the measured gap **0.54** → stationary, so the `fwstock` feed is reversion-safe,
  which is exactly the precondition XM-P4 needs.

### 2c — `a_c_pv` sensitivity grid: the dial does what it was designed to do

| a_c_pv | VAR | HYBRID | full-MCE | MCE as % of VAR |
|---|---|---|---|---|
| 0.0 | −0.5474 | −0.5228 | −0.4499 | 82.2% |
| 0.5 | −0.5505 | −0.5346 | −0.4720 | 85.7% |
| **1.0 (live)** | −0.5536 | −0.5452 | −0.4944 | **89.3%** |

Monotone, and it moves the **forward** regimes far more than the VAR — which is the whole claim
of C3. Now quotable in §11.1 rather than asserted.

---

## NOT IMPLEMENTED, costed (2)

### 4c — ECB-MC's household-GOS dwelling-stock leg for `prop_H`

**Directionally confirmed**: `k_dw_gap(−1)` enters the AU property-income gap right-signed and
significant (+69.6, t 2.02 with `ph_gap` in, n=58; +8.72, t 3.03 alone, n=206), and nearly
triples R̄² (0.056 → 0.164).

**Not adoptable as measured.** The coefficient ranges 8.7–69.6 across the two samples because
the regressor is a hand-rolled PIM cumulation of dwellings GFCF with an arbitrary seed, and a
stock gap has tiny variance against a large income gap. The model also has no suitable
stationary object: `ln_K_dw` is I(1) reporting-only, `hd_gap` is dwellings *per capita* (a
shortage gap, opposite sign).

**Recipe if pursued**: build the dwelling stock from ABS 5204 net capital stock (the source
`build_dwelling_data.m` already reads) rather than a PIM proxy; construct a stationary
stock-to-trend gap as a new model state; re-estimate; then gate. A scoped item, not a drive-by.

### 5 — the convex `(1−θ)/θ` weighting

Family is **3–1, not 4–0**: ECB-BASE, ECB-MC and PEER-B scale the whole optimising block by
`(1−θ)`; **FR-BDF-update eq.35 — the parent — is additive**, which is AUSPAC's form.

Costed: at θ = `alpha_c_wb` = 0.18, the rewrite requires dividing `b0_c`, `b1_c` and
`kappa_c_gn` by 0.82 (+22% each). That would ship **`b0_c` = 0.2446 against the AU-confirmed
0.2006** (P5 estimated 0.2071, H₀ never rejected) — imposing a rescaled value against a
confirmed estimate. It is also a full Tier-3 event (`kappa_c_gn` and the PAC h-vectors are
minted from `b0_c`/`b1_c`). **Leave unless the block is rebuilt.**

---

## Battery

`check_bk_var` PASS · `check_bk` HYBRID PASS · `check_bk` full-MCE PASS · GN identity PASS
(1.11e-16) · C21 reproduces the documented fragility set exactly (only `alpha_c_r` ×2 FAIL, as
intended; `beta_cl = 0.80` hump now +0.016% R0 / +0.000% R2) · `repin_irf` + `derive_nominal_pins`
(4/4) + `derive_supply_pins` PASS · C18 pin at p57.0, inside the band · Checks E/F/G/I,
Appendix B, Appendix C/D PASS · `find_dead_names` 0 dead · paper rebuilds.

**EIG_PIN re-pinned once, both roots**: R2 1.090770220 → 1.090895348, **R1 2.216565 →
2.216539019 — the first R1 re-pin since the theta closure**, because XM-C5 changes the PAC
block's own feedback, which is where the R1 jumper lives.

**Behavioural summary.** The monetary IRF deepened 15% (VAR −0.4809 → −0.5536): `b_HtM` was
acting as a *stabiliser*, offsetting the contraction through `−yhat_au`. The trough stays well
inside the C18 68% band (p57.0). The full-MCE CPI response went the *other* way — −0.1422 →
−0.1376 %/q, **8.3% of bound headroom**, up from 0.6% before the whole XM programme — because
the retired loop was amplifying the nominal side specifically.

`check_tier3_sync.sh` DEFERRED (needs a clean tree) — run after the commit.
