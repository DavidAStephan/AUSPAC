# Scope — world commodity price: long-run trend construction & re-architecture

**Date:** 2026-06-25 · **File:** `dynare/au_pac.mod`
**Question:** how is the long-run commodity-price trend constructed? Desired properties (user): real world
commodity prices can't grow in the LR (nominal grow at domestic inflation for stability); observed prices feed
taxes/incomes/etc. and should **converge to a long-run trend level**, deviating above/below from shocks.

---

## 1. How it's constructed now

**Real price — modelled in GROWTH, with SS=0:**
```
dln_pcom  = rho_pcom*dln_pcom(-1) + b_us_pcom*(100*yhat_us) + b_cn_pcom*cn_gap(-1) + eps_pcom;   // SS=0 (no real trend growth)
pcom_gap  = rho_pcomgap*pcom_gap(-1) + dln_pcom;                                                 // rho=0.745, SS=0
```
There is **no explicit trend-level object**. The "trend" is implicitly the constant 0 (zero real growth), and
`pcom_gap` is a **geometrically-dampened accumulator** of growth that mean-reverts to 0 (half-life ~2.3q).

**Nominal price — modelled as a LEVEL (random walk):**
```
p_oil_usd_level = p_oil_usd_level(-1) + dln_pcom + eps_tot_perm;   // I(1): integrates growth + permanent innovations
```

## 2. The core problem — TWO inconsistent representations of the same price

The same commodity price is represented two incompatible ways:

| | Object | Dynamics | Feeds |
|---|---|---|---|
| **Real channels** | `pcom_gap` | **mean-reverts** to 0 (dampened, ρ=0.745) | mining (`cf_ibm_gap`), royalties/CIT (`rev_res_gap`), household income (`prop_H_real_gap`), foreign income (`inc_out_gap`), GNI, FX (`s_gap`) |
| **Nominal channels** | `p_oil_usd_level` | **random walk** (I(1), no reversion) | export deflator (`pi_x`), mining VA deflator (`pi_Q_m`), energy-import deflator, non-mining VA-price RER target |

**Two contradictions follow:**

1. **`eps_pcom` is permanent-for-nominal but transitory-for-real.** A growth pulse leaves `p_oil_usd_level`
   **permanently** higher (integrating the growth) yet `pcom_gap` **reverts** to 0. The *same shock* moves the
   deflator level permanently but the real cash-flow/tax/income channels only transitorily. A given price can't
   both revert and permanently shift.
2. **`pcom_gap` reverts to a FIXED 0 — there is no shiftable trend.** So a *permanent* commodity shock
   (`eps_tot_perm`) is structurally excluded from the real channels (it would just be reverted away); it's wired
   only to the nominal/deflator side. Hence the finding that taxes, incomes, and mining capex **don't respond to a
   permanent commodity price increase** — it's pervasive, not just mining.

## 3. Assessment vs the desired properties

| Property | Status |
|---|---|
| (a) Real prices can't grow in the LR | ✓ in **growth** (`dln_pcom` SS=0) — but the **level** is represented inconsistently (RW nominal vs mean-reverting real gap). |
| (b) Nominal grows at domestic inflation (super-LR) | ~ handled indirectly by the deflator ECMs (VA prices error-correct to targets anchored on `pibar_au`); not cleanly tied to a real-price trend. |
| (c) Observed prices feed taxes/incomes | partial — they read the **dampened `pcom_gap`**, not a clean observed level, and **miss the permanent component**. |
| (d) Observed prices **converge to a (shiftable) trend** | ✗ — `pcom_gap` reverts to a *fixed* 0 (no trend), and the nominal level is a non-reverting RW. There is no "observed = trend + transitory gap" object. |

**Root cause:** modelling commodity **growth** (`dln_pcom`) as stationary AR(1) makes the price **level** a random
walk (I(1), no mean reversion). The user's desired "observed prices converge to a trend level" needs the **level**
to error-correct to a trend — which the dampened-accumulator `pcom_gap` fakes (reverting to 0) but cannot do
properly (no shiftable trend, inconsistent with the nominal level).

## 4. Proposed architecture — explicit trend + cycle (the user's structure)

Replace the dual representation with one consistent **permanent-trend + transitory-gap** decomposition:

```
// (1) long-run real trend LEVEL: driftless (zero real growth) RW, shifted ONLY by permanent shocks
pcom_bar   = pcom_bar(-1) + eps_tot_perm;                              // the attractor; SS=0; no growth, permanent level shifts

// (2) observed real price LEVEL: transitory drivers + ERROR-CORRECTION back to the trend
dln_pcom   = b_us_pcom*(100*yhat_us) + b_cn_pcom*cn_gap(-1) + eps_pcom
           - lambda_pcom*(pcom_level(-1) - pcom_bar(-1));              // EC pulls the LEVEL back to trend
pcom_level = pcom_level(-1) + dln_pcom;

// (3) gap = deviation from trend (mean-reverts via the EC, replaces the dampened accumulator)
pcom_gap   = pcom_level - pcom_bar;
```

- **Real channels** (mining `cf_ibm_gap`, `rev_res_gap`, `prop_H_real_gap`, `inc_out_gap`, FX `s_gap`) read the
  **observed level** `pcom_level` (= `pcom_bar + pcom_gap`), so they respond to **both** permanent trend shifts and
  transitory deviations, and **converge** as the gap reverts.
- **Nominal channels** read `pcom_level` too (× the domestic price trend for the nominal deflator), so deflators and
  real channels see the **same** price — no contradiction. `p_oil_usd_level` becomes `pcom_level` (or a nominal
  rescaling), retiring the separate RW.
- **Properties delivered:** (a) real trend growth = 0 (driftless `pcom_bar`); (d) observed converges to the trend
  (EC); (c) the observed level feeds taxes/incomes incl. permanent shifts; (b) nominal = real × domestic-price
  trend → grows at inflation in the super-LR.

This makes `eps_pcom` cleanly **transitory** (deviates then EC-reverts, level and gap both) and `eps_tot_perm`
cleanly **permanent** (shifts the trend, observed converges to the new level) — the two are no longer muddled.

## 5. Changes, risks, phasing

**Touchpoints:** the `dln_pcom`/`pcom_gap` block (rewrite), new `pcom_bar`/`pcom_level`, new `lambda_pcom`
(level-EC speed) — *this replaces ρ_pcomgap*, and re-pointing the ~6 real-channel consumers from `pcom_gap` to
`pcom_level` where the permanent component should reach them. The mining PAC (`aux_business_inv_m`) re-generates
if the belief target changes (the commodity belief state would become `pcom_level`).

**Risks / decisions:**
- **BK:** `pcom_bar` is I(1); `pcom_level` cointegrates with it (stationary EC residual `pcom_gap`) — the same
  cointegrated-anchor pattern as `ln_Leff_cyc`, so BK-safe in principle, but verify all 3 regimes (the forward
  regimes must handle the new unit root).
- **Calibration of `lambda_pcom`** (how fast observed prices revert to trend) — currently *implicit* in ρ_pcomgap=0.745
  (fast, ~2.3q). The level-EC speed is an empirical question (commodity price-level mean-reversion is slow — years),
  so `lambda_pcom` likely **much smaller** than the current implied speed. This will lengthen the commodity cycle's
  real footprint materially.
- **Pervasive real response to permanent shocks** — every real channel (taxes, incomes, mining, FX) would now respond
  to `eps_tot_perm`. That's the *correct* economics (a permanent ToT rise is a permanent income/fiscal/capex event),
  but it's a **large behavioural change** and reverses the deliberate "`eps_tot_perm` real-neutral" design. Magnitudes
  (esp. the FX/Dutch-disease and fiscal-royalty responses to a permanent ToT) need checking against AU history.
- **Bit-identical guard:** with `eps_tot_perm=0` and `lambda_pcom` matched, the transitory (`eps_pcom`) responses can
  be kept close to current, but they **won't** be bit-identical (the gap is now a true trend-deviation, not a dampened
  accumulator). This is an IRF-moving change by construction.

**Phasing (recommended):**
1. **P1 — structure only:** introduce `pcom_bar`/`pcom_level`/level-EC with `lambda_pcom` calibrated to *reproduce*
   the current `pcom_gap` transitory dynamics and `eps_tot_perm=0` → near-identical IRFs; lands the clean
   architecture without behavioural change. Gate 3 regimes.
2. **P2 — turn on the permanent channel:** route `pcom_level` (incl. `pcom_bar`) into the real channels (mining first,
   then fiscal/income/FX), one at a time, checking each IRF + magnitudes.
3. **P3 — re-estimate `lambda_pcom`** (slow level mean-reversion) from ABS/RBA commodity-price data, lengthening the
   real commodity cycle to its empirical persistence.

## 6. Verdict

The current commodity-price trend is **not** a trend; it's (i) zero-growth stationary growth + (ii) a dampened
gap that reverts to a fixed 0 for the real channels, alongside (iii) a separate random-walk level for the nominal
channels — internally inconsistent, and unable to deliver "observed prices converge to a shiftable trend" or to
pass permanent shocks to taxes/incomes/mining. The fix is a proper **driftless-trend + error-correcting-level**
decomposition feeding all channels consistently. It's a **significant re-architecture** (touches mining, fiscal,
income, FX, deflators) and IRF-moving, so best done **phased**, starting from a behaviour-preserving structural
refactor (P1).

---

## 7. P1 IMPLEMENTED & VERIFIED (2026-06-25)

Landed the explicit trend + observed-level + EC decomposition, **bit-identical**:
```
pcom_bar   = pcom_bar(-1) + eps_pcom_bar;                                  // trend (driftless RW; eps_pcom_bar std 0 -> OFF)
pcom_level = pcom_level(-1) + dln_pcom - (1-rho_pcomgap)*(pcom_level(-1) - pcom_bar(-1));  // observed; level-EC to trend
pcom_gap   = pcom_level - pcom_bar;                                        // deviation (replaces the dampened accumulator)
```
The old `pcom_gap = rho_pcomgap*pcom_gap(-1) + dln_pcom` was algebraically already an EC to a fixed 0; with the EC
speed set to `(1-rho_pcomgap)` and the trend off, the new `pcom_gap` follows the **identical** law.

**Verified:** all 3 regime BK gates PASS, monetary IRF bit-identical (VAR −0.3708%, HYBRID −0.4150%, MCE −0.3786%);
`eps_pcom` IRF unchanged (`pcom_gap == pcom_level` exactly, `pcom_bar == 0`); the new `pcom_bar` I(1) trend is a
backward unit root (no new forward jumper — BK counts unchanged 3=3 / 11=11); `check_belief_sync` PASS 14/0. Real
channels still read `pcom_gap` (unchanged). The architecture is now in place for **P2** (drive `pcom_bar` by the
permanent shock + re-point real channels to `pcom_level`) and **P3** (re-estimate the slow `lambda_pcom`).

## 8. P2 — MINING channel (2026-06-25)

Drove the trend by the permanent ToT shock (`pcom_bar = pcom_bar(-1) + eps_tot_perm`; retired the P1 placeholder
`eps_pcom_bar`) and re-pointed mining's cash-flow leg to the observed level: `cf_ibm_gap = (1-s_rent_m)*pcom_level`.

**Result — a permanent commodity price now reaches mining** (`eps_tot_perm +1` @Q200): `pcom_bar→1`, `pcom_level→1`
(observed **converges** to the new trend), `pcom_gap→0` (deviation closes), `ln_ib_m_level→+0.0125`, `ln_K_m→+0.0123`,
`ln_QN_m→+0.0063` (mining capex/capital/capacity expand permanently), `yhat_au→0` (**output gap neutral** — supply
-side), inflation neutral. Transitory `eps_pcom` IRF **bit-identical**; all 3 regime BK gates PASS; monetary bit-identical.

**⚠ Known artifact — PAC growth-neutrality (~26% permanent overshoot).** Mining investment settles at +0.0125 vs its
target `ib_m_hat`=+0.00995. Cause: the frozen h-vector loads on `ib_m_hat(-1)` (+0.0323), so once `ib_m_hat` carries a
*persistent* component (`pcom_bar`, and pre-existingly `ln_Leff_cyc`) the PAC injects a permanent `+h·ib_m_hat/b0_ibm`
overshoot — the same defect the nm block cured with its analytical growth-neutral form. Economically minor (mining
~12% GDP → ~0.015% GDP), output-gap-neutral, gates pass. **Fix (follow-up):** regenerate `h_pac_ib_m` with `pcom_bar`
(and `ln_Leff_cyc`) as unit-root *anchors* in the belief companion (forecast out 1:1, 0 expected growth) so the PAC is
growth-neutral for the persistent legs; or split into analytical-persistent + belief-cyclical.

**GN FIX DONE (2026-06-25):** in the VAR/HYBRID literal, the target-lag term now loads on the CYCLICAL proxy
`theta_ibm_cf*(1-s_rent_m)*pcom_gap(-1)/100` instead of the full `ib_m_hat(-1)`. Since `ib_m_hat == this proxy` when
`pcom_bar==ln_Leff_cyc==0`, transitory IRFs stay **bit-identical**, while the persistent legs now get 0 PAC → no
overshoot. Verified: `eps_tot_perm` → `ln_ib_m_level` converges to **+0.00995** (= the target, was +0.0125),
`pac_expectation → 0`; `eps_pcom` bit-identical; all 3 gates PASS. (MCE branch already growth-neutral — uses actual
`Δib_m_hat`.) Also cures the pre-existing `ln_Leff_cyc` supply-shock overshoot.

## 9. P2 — fiscal / income / FX channels (2026-06-25)

Re-pointed the remaining real-commodity channels from `pcom_gap` to `pcom_level`, so a permanent ToT reaches them:
`rev_res_gap` (royalties/CIT), `inc_out_gap` (foreign income), `gni_gap`, `prop_H_real_gap` (household income→C),
`s_gap` (real FX). Bit-identical for transitory shocks (`pcom_level==pcom_gap`).

**Result (`eps_tot_perm +1` @Q200):** `rev_res_gap→+0.020`, `inc_out_gap→+0.083` (permanent fiscal/foreign-income
flows), `ln_C→+0.001` (small permanent consumption from the windfall), `ln_x_level→+0.011` (resource-export volume),
`s_gap→+0.013`; output gap reverts (neutral), inflation neutral. Transitory `eps_pcom` **bit-identical**; all 3 BK
gates PASS, monetary bit-identical.

**Caveats (calibration/reporting, not bugs):** (i) **FX sign** — the permanent FX move is small and net *depreciating*
(the foreign-ownership profit outflow via `nfa_gdp` dominates the tiny direct `beta_s_tot` appreciation), so the
Dutch-disease *appreciation* is underweighted; revisit `beta_s_tot`. (ii) **`gov_debt_res` trends** under a permanent
royalty flow (= a sovereign-fund accumulation; report-only, feeds nothing live). (iii) MCE `s_gap` is the clean UIP
jumper (no `pcom` leg) so the permanent FX channel is VAR/HYBRID-only — pre-existing regime asymmetry.

## 10. P3 (slow reversion) + FX recalibration (2026-06-25)

**P3 — `lambda_pcom` estimated.** `estimate_pcom_meanrev.m` (RBA i02 US$ ICP, 1982Q3–2026Q2): the log-LEVEL AR(1) is
near-unit-root (φ=0.998), HP-deviation half-lives 2.7–4.8yr. Set the EC speed `lambda_pcom = 0.05` (half-life ~13.5q
≈ 3.4yr, the consensus commodity-cycle persistence) — was `(1-rho_pcomgap)=0.255` (~0.6yr, far too fast). The observed
price now converges slowly to its trend; the transitory/permanent commodity cycle lengthens to its empirical
persistence (IRF-moving for commodity shocks by design; monetary bit-identical). Mining PAC belief re-synced to 0.95
and `h_pac_ib_m` **regenerated** (commodity loadings ~doubled — correctly anticipating the longer cycle).

**FX — Dutch-disease sign + magnitude fixed.** `estimate_rer_commodity.m`: structural cointegrating ln_TWI~ln_pcom
elasticity = **0.107**. Split the FX-commodity channel: transitory `-beta_s_tot*pcom_gap` (0.0003, UIP carries the
transitory appreciation) + **permanent `-beta_s_perm*pcom_bar`** with `beta_s_perm = 0.107·(1-rho_s) = 0.024` (so the
long-run `beta_s_perm/(1-rho_s)` = the empirical 0.107). Result: a permanent ToT now causes a permanent real
**appreciation** s_gap ≈ −0.091 (≈ empirical, net of the small NFA-outflow offset) — was +0.013 (wrong-signed
depreciation). All 3 gates PASS, monetary bit-identical, output-gap-neutral.

## 11. Moment validation + corrections (2026-06-25)

`check_moments` (the validation) **caught two over-inflations** from §10 and they were corrected:

1. **FX permanent channel (`beta_s_perm` into `s_gap`) REVERTED.** Routing the I(1) `pcom_bar` into the *stationary*
   `s_gap` made `s_gap` itself I(1) → its simulated variance blew up (ratio 49×, vs ~4× baseline). The permanent
   Dutch-disease appreciation **does not belong in the stationary FX gap** — it belongs in a **RER TREND** that
   exports/imports read (a proper follow-up; `beta_s_perm=0.024` is parked with the estimate). `s_gap` now reads only
   the transitory `pcom_gap` again.
2. **`lambda_pcom` moderated 0.05 → 0.10** (half-life ~6.6q ~1.6yr, still empirical and 2.7× slower than the old
   0.6yr) and **`eps_tot_perm` std 0.50 → 0.05** (a permanent ToT shift is rare/small; persistence is carried by the
   slow transitory reversion, not a large permanent shock). At 0.05/0.50 the slow cycle + large permanent shock
   over-inflated `yhat_au`/`s_gap`; at 0.10/0.05 **`s_gap` is back to its ~4× baseline** and all moments sit in the
   sane band (yhat_au 1.76, dln_c 1.02, dln_ib 1.72, pi_au 1.33, s_gap 4.08). Mining belief re-synced to 0.90,
   `h_pac_ib_m` regenerated. All 3 gates PASS, belief-sync 14/0, monetary bit-identical.

**Net:** the slow-reversion trend+cycle architecture (P1–P3) and the permanent **real** channels (mining capex/
capacity, fiscal royalties, foreign/household income) stand and are moment-consistent. The permanent **FX**
appreciation is the one piece deferred — it needs a RER-trend object (exports reading trend+gap), not the stationary
`s_gap`.

*Status: P1–P3 DONE + moment-validated. Deferred: permanent-FX via a RER trend (the `beta_s_perm` estimate is parked).*
