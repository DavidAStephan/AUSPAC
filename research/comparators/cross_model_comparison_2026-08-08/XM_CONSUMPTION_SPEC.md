<!-- model-sha1: 47e786af9f0d7982ae69af46e1acec1897dce339 | repo-head: 0ad4def | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-09 -->

# XM CONSUMPTION SPEC — the consumption block re-read against FR-BDF / ECB-BASE / ECB-MC / ECB-RE-BASE / PEER-B, and the four changes adopted

Follow-up to P1 of the cross-model implementation run (`P1_SPEC.md`, `RUN_STATE.md`).
P1 re-plumbed household *income*; this pass re-reads the *consumption function itself*
against the family and repairs the four places where AUSPAC's wiring differs from every
reference for reasons that no longer hold.

The primary source for this pass is the **ECB-MC operational code appendix**
(`references/ecb-mc.pdf`, pp. 69–71), which prints the deployed equations rather than
the paper's stylised versions. Everything marked `[stated]` below is read from a
reference; everything marked `[measured]` is from a run in this repo.

---

## 1. What the family actually does

### 1.1 ECB-MC, the deployed target (`ecb-mc.pdf` p.70) `[stated]`

```
log(DE_HH_OCOR) = log(DE_HH_TWR)
                  + de_c_cons_tar
                  + de_beta_cons_l*(log(DE_HH_EDIRL) - log(DE_HH_TWR))
                  + de_beta_cons_t*(log(DE_HH_DIRT)  - log(DE_HH_TWR))
                  + de_beta_cons_p*(log(DE_HH_EDIRP) - log(DE_HH_TWR))
                  + de_beta_cons_trend*DE_TTREND
```

`DE_HH_TWR` is **total real household wealth** (`= TWN/COD`, p.62 name table). The target
is anchored on *wealth* at unit coefficient and every income component enters as a **tilt
against that anchor**. Expanding, `c* = Σ_j η_j·log(x_j) + (1−Σ_j η_j)·log(W)`, so
**η_D = 1 − Σ_j η_j is an identity, not an estimate** — which is exactly the paper's
"by construction, η_T + η_P + η_D + η_L = 1" (eq. 6; ECB-BASE eq. 5 and App. B.1 eq. B.37).
Table 1 confirms it numerically: DE `η_L/η_T/η_P` = 0.537/0.286/0.098 with `η_D` printed
`0.080*` and starred as "follow by construction". ECB-BASE Table D.1 is the same shape at
0.545/0.271/0.107/0.078 (sum 1.001).

### 1.2 ECB-MC, how the expected incomes are built (`ecb-mc.pdf` p.70) `[stated]`

```
log(DE_HH_EDIRL) = log(DE_H_HH_S_DIRL) + log(DE_H_HH_Y_DIR) + log(DE_T_YER)
                   + DE_G_VYER/100 + DE_G_HH_Y_VDIR/100 + DE_G_HH_S_VDIRL/100
DE_G_VYER       = (1 - de_beta_discount_cons) * DE_G_VYER_VE          % PV of the OUTPUT gap
DE_G_HH_Y_VDIR  = (1 - de_beta_discount_cons) * DE_G_HH_Y_VDIR_VE     % PV of the INCOME/OUTPUT ratio gap
DE_G_HH_S_VDIRL = (1 - de_beta_discount_cons) * DE_G_HH_S_VDIRL_VE    % PV of the LABOUR SHARE gap
DE_H_HH_Y_DIR   = DE_H_HH_Y_DIR(-1) + 0.05*(DE_HH_DIR/DE_YER - DE_H_HH_Y_DIR(-1))
```

Expected permanent labour income is a **three-layer multiplicative decomposition** — trend
output × trend income-share × trend category-share — where **each layer contributes its own
present value**, taken over the belief VAR and normalised by `(1−β)`. FR-BDF states the same
thing more compactly: `c*_t = α0 + PV(y_H)_{t|t−1} + α1(r_LH − (ī−π̄))` with
`PV(y_H) = PV(y_H − ȳ) + ȳ` (wp736 eq. 59; update eq. 33–34).

### 1.3 The rule-of-thumb term `[stated]`

| model | regressor | form |
|---|---|---|
| ECB-MC code | `DE_DLYHLT = log((DIRL+DIRT)/(DIRL(-1)+DIRT(-1)))` | Δlog(labour **+ transfer**) |
| ECB-MC / ECB-BASE eq. 7 / B.41 | `θ·Δ(yh^L + yh^T)` | Δlog(labour **+ transfer**) |
| FR-BDF update eq. 35 | `β2·Δ[log((W_H + TG_H)/P_C^VAT) − ỹ]` | Δlog(wages **+ transfers**), detrended; β2 = 0.32 (se 0.10) |
| PEER-B `9.hhblock.prg:90` | `c(8)*d(log(ynpi_pcon_r))` | Δlog(total real income) |

**No reference uses wages alone.** ECB-BASE/ECB-MC/PEER-B additionally weight the whole
optimising block by `(1−θ)` and the RoT term by `θ`; FR-BDF-update adds it additively.

### 1.4 PEER-B, independently `[stated]` (`9.hhblock.prg:90`)

```
d(log(cons)) = c(1)*( log(cons(-1)) - c(2) - c(3)*dum_con(-1)
                      - 1*log(ynpi_pcon_r(-1))                        % unit elasticity, IMPOSED
                      - c(4)*(vhanf_pcon_r(-2)/ynpi_pcon_r(-1))       % wealth as a RATIO TO INCOME
                      - c(4)*(vht_nh_pcon_r(-2)/ynpi_pcon_r(-1))
                      + c(5)*(real rate) )
             + c(8)*d(log(ynpi_pcon_r)) + (1-c(8))*gtm_trend_g + c(9)*d(rnu)
```

Two independent corroborations of §1.1: the income elasticity is imposed at exactly one, and
**wealth enters as a wealth-to-income ratio**, i.e. netted against income, not as a free level.

---

## 2. The four divergences repaired

### C1 — wealth was outside the adding-up

*Was*: `+ a_c_w*wealth_gap(-1)` — additive, so a balanced rise in income **and** wealth moved
the target by `1 + a_c_w = 1.119`. P1 F3 had already netted the three income legs and recorded
wealth's exclusion as a "disclosed divergence".

*Now*: `+ a_c_w*(wealth_gap(-1) - yh_inc_agg(-1))`.

AUSPAC anchors the ECB-MC identity on **income** rather than on wealth, because AUSPAC's
wealth object is a stationary gap where ECB-MC's `TWR` is I(1); rearranging §1.1 around the
income anchor gives `c* = logY + Σ_j η_j(log x_j − logY) + η_D(log W − logY)`, which is the
same equation. The income anchor is what keeps `a_c_y = 1` free to absorb the trend — the
constraint that killed P1's residualisation to 0.7613.

### C2 — the rule-of-thumb leg carried wages but not transfers

*Was*: `alpha_c_wb*((pi_w(-1)-pi_c(-1))/100 + diff(ln_n_level(-1)))`.

*Now*: `alpha_c_wb*((pi_w(-1)-pi_c(-1))/100 + diff(ln_n_level(-1)) + (w_sav_T/w_sav_L)*diff(tr_H_real_gap(-1)))`.

Per §1.3 the family's RoT income is always wages **plus** transfers. The share-ratio scaling
carries the *per-dollar* propensity `alpha_c_wb` across unchanged, so the estimated wage
loading (0.1834, `t_NW = 2.27`, P5) is not re-imposed against — doctrine. This also restores
a fiscal-transfer→consumption route in **Δ form**, i.e. one with no long-run level effect,
which is the route P2's `tr_H_fisc` Ricardian netting deliberately left open.

### C3 — the target had no present value in it, and `pv_yh` was report-only

*Was*: `+ yh_ratio_hat(-1)*a_c_yh` — the *realised* lagged income-ratio gap. `pv_yh` existed
with full VAR and MCE machinery in both regimes and was spent entirely on the reporting-only
trend `dln_c_star_bar`.

*Now*: `+ yh_ratio_hat(-1)*a_c_yh + a_c_yh*a_c_pv*(pv_yh(-1) - yh_ratio_hat(-1))`, with
`a_c_pv = 1.0` imposed.

At `a_c_pv = 1` the income-ratio layer of the target is **permanent income**, which is what
FR-BDF eq. 59/33–34 specifies and what ECB-MC's `DE_G_HH_Y_VDIR` layer is (§1.2). The dial is
exact and long-run neutral: `pv_yh = (1−β_c)·yh_ratio_hat + β_c·pv_yh(+1)` is normalised so a
permanent shift reproduces itself one-for-one, so `a_c_pv` moves only the dynamics of
anticipation; `a_c_pv = 0` recovers the pre-C3 form of that layer exactly (it does not undo C1/C2/C4).

This is the change that addresses the register's ⚠ "MCE now SHALLOWEST" flag at its cause:
in the family, the MCE-vs-VAR difference in consumption runs *through these PV terms*, and
AUSPAC had none of them live.

### C4 — the income propensities were an order of magnitude below the family's, for a reason that had expired

*Was*: `beta_cl = 0.0716`, `beta_ct = 0.0477`, `beta_cp = 0`, against the family's
0.537/0.286/0.098. The `.mod` justification was "large loadings sign-flip the monetary IRF",
inherited from A2 stage 2.

*Now*: `beta_cl = 0.5135`, `beta_ct = 0.2735`, `beta_cp = 0.0937` — the ECB-MC/ECB-BASE
relative ordering rescaled by the single factor `(1 − a_c_w)/(0.537+0.286+0.098) = 0.9562` so
that **η_L + η_T + η_P + η_D = 1 exactly** with AUSPAC's own `a_c_w = 0.1193` held fixed.

The fragility that set the old values was a property of the **additive** form. `[measured]`
C21 at the netted form, 2026-08-09 run: `beta_cl = 0.80` — the value the 2026-06-19 scoping
rejected and which tripped the hump gate at the theta-closure vintage (+0.298%) — returns
hump **+0.032% R0 / +0.038% R2** against the 0.25% threshold and **PASSES both regimes**.
A larger coefficient in the netted form prices *recompositions*, not the income level.

Imposed rather than estimated, deliberately: FR-BDF wp736 p.54 fn.45 records that free
estimation of differentiated propensities returned "nonsensical estimates"; ECB-BASE's own
`η_P` (0.107, se 0.083) and `η_D` (0.078, se 0.067) are individually insignificant and kept
because adding-up requires them. AUSPAC's `beta_cp = 0` rested on an *insignificant* AU
estimate, not a significant zero — which is what makes it admissible to impose there.

---

## 3. Gate evidence `[measured]`

| gate | result |
|---|---|
| `check_bk_var` (REGIME=0) | **PASS** — `yhat_au` −0.4809% @Q8 (was −0.4929 @Q9), sign preserved; all 6 non-monetary shocks revert |
| `check_bk` HYBRID (REGIME=2) | **PASS** — root re-pinned twice (see below) |
| `check_bk` full-MCE (REGIME=1) | **PASS** — CPI −0.1422 %/q against the 0.15 bound |
| `check_gn_residuals` | identity PASS, max dev 1.11e-16; consumption GN unchanged (depends only on `b0_c`, `b1_c`, `Σh_pac`) |
| C21 fragility register | reproduces the documented set exactly — only `alpha_c_r` ×2 FAIL, as intended |
| `repin_irf` + `derive_nominal_pins` + `derive_supply_pins` | PASS 4/4 and PASS |
| `irf_uncertainty_bands` (C18) | pin at p54.5, INSIDE the 16–84 band |
| Checks E / F / G / I, Appendix B, Appendix C/D | all PASS |
| `check_tier3_sync.sh` | **DEFERRED** — needs a clean tree; the human runs it after committing |

**The MCE nominal headroom went the right way.** The full-MCE CPI peak was −0.1491 %/q against
the 0.15 bound at the P7 baseline — 0.6% of headroom left, and the wall that gate-blocked P4
stock-flow wealth and parked `alpha_tr_tauG` at 0.05. It is now **−0.1422**, i.e. **5.2%**.
C1 removes a free 0.119 wealth loading on balanced income moves and C3 replaces a unit
contemporaneous loading with a discounted PV; both damp rather than amplify.

**Regime ordering.** Unchanged in sign, materially narrowed in size: full-MCE was 73% of the
VAR trough, now **85%** (−0.4101 vs −0.4809). The `repin_irf` ORDERING-CHANGED banner was
already firing at the prior vintage and is not a consequence of this pass.

**EIG_PIN.R2 re-pinned twice, both downward** (away from the 1.2311 boundary), with the
documented procedure and notes in `check_bk.m`: 1.091634447 → 1.090930852 (C1–C3) →
1.090770220 (C4). `R1` measured 2.216575 both times, inside tolerance, not re-pinned.

---

## 4. Read and NOT adopted — recorded so they are not re-chased blind

- **The convex `(1−θ)/θ` weighting.** ECB-BASE eq. B.41, ECB-MC eq. 7 and PEER-B all scale the
  *entire* optimising block by `(1−θ)` and the RoT term by `θ`; AUSPAC adds them. **FR-BDF-update
  eq. 35 is additive too**, so the parent licenses AUSPAC's form. Rewriting to the convex form
  would rescale `b0_c`, `b1_c`, the PAC term and `kappa_c_gn` simultaneously and invalidate the
  AU estimates of `b0_c`/`b2_c` that P5 confirmed. Not attempted; documented divergence.
- **The `b_HtM` legs are LEVEL gaps in a growth equation.** `b_HtM*(wt_H_real_gap − yhat_au)` in
  `diff(ln_c_level)` implies a steady-state level effect of `b_HtM/b0_c = 1.60 ×` the gap, well
  outside what a hand-to-mouth channel means in any reference (all of which use Δlog). It is
  bounded in practice because the income gaps are stationary AR(1)s. Flagged, not changed —
  `b_HtM = 0.32` is a long-standing wp1044 anchor and re-specifying it is a separate ticket
  with its own estimation requirement.
- **ECB-MC's household GOS leg** (eq. 54: `GOS/YN = α + β1·KH·IHD/YN + β2·HPI/Pc`) would give
  `prop_H_real_gap` a **dwelling-stock** leg — imputed rents grow with the stock, not only with
  prices. AUSPAC's `prop_H` reads `ph_gap` and rates only. Not adopted because the only available
  stationary dwelling object, `hd_gap`, is dwellings **per capita** and its sign against property
  income is ambiguous without estimation. Estimation-pass item.
- **Stock-flow wealth accumulation** (ECB-MC eq. 51–52) is P4: implemented, gate-rejected,
  reverted byte-clean, design preserved in `P4_SPEC.md`. **The headroom that blocked it has
  reopened** (0.6% → 5.2%) — P4 is now worth re-testing, and that is the single highest-value
  follow-up from this pass.
- **`alpha_tr_tauG`** is still parked at the 0.05 gate-constrained placeholder against a
  mix-share value of 0.40. Same reopened headroom applies; still needs the principal's ruling.
- **ECB-MC's target reads `DE_HH_DIRT` (actual) where the labour and property legs read
  `EDIRL`/`EDIRP` (expected).** Noted as supporting the direction of AUSPAC's `tr_H_fisc`
  Ricardian netting, but not relied on — it may be a listing artefact.
- **PEER-B's `c(9)*d(rnu)`** — a Δunemployment term in the short-run consumption equation, carried
  by an AU model. AUSPAC has `a_c_u = 0` in the target and nothing in the short run. Untested;
  estimation-pass item. (P5 tested Δu in the wage PC and the policy rule — both negative — but
  not in consumption.)
