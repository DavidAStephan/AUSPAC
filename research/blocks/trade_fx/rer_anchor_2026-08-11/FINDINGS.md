<!-- model-sha1: 7762b2c20b0d899edc52e6d79f2a777f10712b37 | repo-head: 3987abe | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-11 -->

# The permanent real exchange rate — measurement for the ruling owed by §1.-32

Prompted by an ECB-BASE/AUSPAC FX comparison. The comparison's headline gap was that ECB-BASE
imposes a **level** anchor on the exchange rate (WP2315 eq.38, `beta1 = 1`, `beta2 = -1`) while
AUSPAC has none on the FX side and delegates the whole job to a price-side error correction,
`theta_rer = 0.0067` (half-life **103 q ≈ 26 yr**). That is the same defect §1.-32 registered from
the trade side and left as **RULING OWED**.

Evidence file: `R1_rer_reversion.py` → `R1_rer_reversion_out.txt`.

## 0. The incumbent estimate does not support the incumbent parameter `[stated]`

`data/pac_blocks/estimate_va_price_rer_ecm.m` is where `theta_rer = 0.0067` comes from. Three
defects, all visible in its own printed output (`results_va_price_rer_ecm.txt`):

1. It computes **EG-ADF = −1.496** against its own stated threshold of −3.4 — cointegration
   **rejected** — and then the VERDICT branch (`:63-67`) tests only `theta_rer>0 && t>1.6` and
   never reads the ADF. The reported `t = 5.04` is a spurious-regression t.
2. Step 1 estimates the long-run pass-through at **a = 2.3444**; Step 2's EC term imposes a
   **unit** coefficient (`ec = pcm - lpQ`). The two steps contradict each other.
3. The foreign price is `−log TWI` alone, on the written assumption that "foreign competitors'
   price ~ const", over a **1970–2025** sample. That is a trend-on-trend artefact — the same
   pathology §1.-32 had to remove from the import equation with the `α₂ᵐᵗʳ` trend.

So `theta_rer` was never measured against a foreign price level at all.

## 1. What the data says `[stated]`

Object under test is the model's own `pcm_aud_level − pQ_level_nm`, built as
`z = lnP_US − lnTWI − lnP_AU` (z up = **real depreciation**). Sample **1993Q1–2026Q1, T=133**,
bounded by `us_pi`, the model's only foreign price observable (and its own estimation panel).
Sources: RBA F11 TWI spliced pre/post-2009, ABS 5206 GDP IPD (A2303730T), RBA I2 GRCPAIUSD.

**(a) No unit-root rejection anywhere.** ADF(4) on `z`: **−1.490** (constant), **−1.628**
(constant+trend); EG-ADF on the commodity-conditioned residual **−2.091** (full) / **−2.860**
(pre-COVID) against a 5% EG critical value of −3.34. On 133 observations this is the standard PPP
power problem, not evidence of a random walk — but it must be stated: **cointegration is not
established, and everything below is a point estimate under an imposed anchor.**

**(b) The point estimates revert at PPP-plausible speed.** `rho = 0.9695` → half-life **22.4 q**
unconditionally (Rogoff's consensus band is 12–20 q); conditional on commodity prices the residual
gives **7.4 q** (full) / **2.8 q** (pre-COVID).

**(c) The equilibrium RER is commodity-determined, and the model's architecture is right.**
`z = c + b·ln(pcom US$)` gives **b = −0.2590** (HAC se 0.0350, t −7.41) full sample and
**−0.3215** (se 0.0239, t −13.47) pre-COVID. Units are like-for-like with `theta_rer_com = 0.214`
(`s_bar` and `pcom_bar` are both percent class, so `theta_rer_com` is a pure elasticity). The
incumbent 0.214 is **1.3 se below** the full-sample estimate (not rejected) and **4.5 se below**
pre-COVID (rejected). ⚠ **Do not move `theta_rer_com` on this number** — it is the same class of
object as the commodity→RER comparators §5.33 withdrew as construction-sensitive over 0.05–0.30,
and the se's understate because cointegration is not established.

**(d) THE FINDING — the exchange rate does most of the correcting, not prices.** Decomposition of
`dz = dlnP_US + d(−lnTWI) − dlnP_AU` on a **common** regressor set (const, `ec_{t-1}`, 4 lags of
`dz`), so the split closes as an identity (residual **1.0e-17** / **1.5e-16**):

| ec definition | price side `λ_P` | FX side `λ_E` | foreign (placebo) `λ_F` | total `λ_z` | half-life |
|---|---|---|---|---|---|
| `z` − mean (unconditional PPP) | **+0.0025** (t 0.42) | **−0.0292** (t −1.20) | +0.0012 (t 0.39) | −0.0305 (t −1.34) | 22.4 q |
| `z` − commodity long run | **+0.0248** (t 2.29) | **−0.0709** (t −1.90) | +0.0192 (t 1.78) | −0.0765 (t −1.92) | 8.7 q |

Shares of the reversion: **FX 88.7% / prices 7.7% / foreign 3.6%** unconditionally;
**FX 61.7% / prices 21.6% / foreign 16.7%** commodity-conditioned.

Both `λ_P` are correctly signed (real depreciation → domestic prices rise). The commodity-
conditioned `λ_P = 0.0248` is significant and is **3.7× the incumbent `theta_rer = 0.0067`**,
which sits 1.68 se below it. To deliver the measured *total* reversion from the price side alone
would need `theta_rer ≈ 0.077`, **11× the incumbent**.

⚠ **Caveat on the commodity-conditioned row.** Its placebo leaks (`λ_F` t 1.78): the residual
carries global inflation, because commodity prices drive US inflation. So the 62/22/17 split is
not a clean structural attribution. The unconditional row has a clean placebo (t 0.39) and is the
one to lean on for the *direction* of the result — and it puts **89%** on FX.

## 2. What this means for the ruling

§1.-32 framed the choice as (a) raise the VA-price level anchor, or (b) rule `eps_e_perm` a
permanent *real* shock and give the supply block an import-side absorber. The measurement says
**(a) is right in direction and wrong in instrument**: the anchor exists in the data, but it lives
mostly on the **FX side**, which is exactly where ECB-BASE puts it and exactly where AUSPAC has
nothing. `theta_rer` is real but small, and even at its measured value it cannot carry the anchor
alone.

Note the family precedent on evidence: **ECB-BASE does not test the homogeneity either** — Table
D.11 reports `beta1 = 1` and `beta2 = -1` with **st. error 0.000**, i.e. imposed. That is
consistent with AUSPAC's own coefficient policy: impose theory targets, estimate speeds. The
honest form of this change is therefore *impose the anchor, estimate/calibrate the speed,
disclose*.

## 3. Two candidate implementations — NOT yet built or gated

**R-A (price side only, minimal).** Re-anchor `theta_rer` 0.0067 → **0.0248** (the measured,
significant, commodity-conditioned price-side speed; half-life 103 q → 27.6 q). One parameter, one
line, no new state, no architecture change. Honest, but it only buys ~1/5 of the measured
correction, so a permanent nominal FX shock still leaves most of a permanent real depreciation and
**§1.-32's trade patch probably still does not land**.

**R-B (FX-side level anchor, the ECB-BASE form).** Give `e_level` an error-correction toward
`lnP_AU − lnP_f − (commodity trend)`, i.e. the missing `beta1=1/beta2=-1` restriction, at the
measured `λ_E ≈ 0.029–0.071`. This is the change that actually closes the gap. It is also
**architecturally invasive**: it puts a level relation into the FX block, and the stationary
`s_gap` / "never route I(1) into a gap" design exists precisely to keep such relations out. It
would need BK re-verification in all three regimes, and it interacts with `rho_s`, the FEER leg
and the M7 branch asymmetry.

**Both should be measured against the pinned `eps_e_perm` probe** (`xmT_fxswitch_probe`), whose
current reading is the defect: `pcm_aud_level` +10.00 pp, `pQ_level_nm` +0.21 pp.

## 4. Status — R-B BUILT AND GATED (2026-08-11)

**R-B was selected and landed in the working tree.** Nothing committed. Register entry: **§1.-37**.

`lambda_ppp = 0.0709` behind `@#define PPPANCHOR = 1`; `e_level` and `de_level` each gain
`− lambda_ppp*(pcm_aud_level(-1) − pQ_level_nm_cyc(-1) − s_bar(-1))`. SS-neutral, entirely lagged,
on `e_level` rather than `s_gap` (a level relation must not enter a stationary gap). **R-A was NOT
also applied** — the measured total reversion is 0.0765 and 0.0709 + the incumbent 0.0067 = 0.0776;
raising `theta_rer` too would double-count one jointly-estimated object.

**Objective met** (`xmT_fxswitch_probe`, `eps_e_perm`×10, REGIME=0, before/after at today's model):

| | before | after |
|---|---|---|
| `pcm_aud_level` terminal | +10.1058 pp | ~0.0000 pp |
| relative import price terminal | +5.5403 pp | 0.0000 pp |
| its half-life | 29 q | **7 q** |
| `ln_x_level` terminal | +3.9143 % | ~0.0000 % |

**Gates.** 3/3 stability PASS (HYBRID needed a deliberate EIG re-pin, R2 → 1.090631304, determinacy
holding and the root moving *down*; R1 unmoved). §11.1 ordering preserved. GN identity 2.2e-16, zero
PAC coefficients touched. C21 6/8 (the 2 FAILs are the `alpha_c_r` counterfactuals, not the shipped
model). Pins regenerated; both independent re-derivations PASS; C18 pin inside the band. Checks
E/J/B PASS. **Check I and Check F failed and were fixed** (739→740; 18 paper IRF values re-read from
the pin file). Paper rebuilds clean. ⚠ **`check_tier3_sync.sh` NOT RUN — needs a clean tree.**

⚠ **Open judgment:** 0.0709 is the upper end of [0.029, 0.071] and puts the model at a 7 q half-life
against a measured 8.7–22.4 q. `0.0292` is the conservative twin and the first sweep if anything
binds.
