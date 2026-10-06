# Scoping: a housing-turnover variable unifying OTC + mortgage debt (Option C)

**Date:** 2026-06-25. **Motivation:** OTC (stamp duty + fees on transfers) and new mortgage lending are
**both driven by housing TRANSACTIONS** — every property transfer pays OTC *and* originates a new mortgage.
Currently AUSPAC links them only *indirectly* (both move with house prices: stamp duty → ph_eq → leverage).
The principled unification is an explicit **housing-turnover** variable that drives both at the source. This
is the novel extension flagged earlier as "Option C" — **no reference model has a turnover variable** (checked
ECB-BASE, FR-BDF, ECB-MC, peer AU models, RBA) — so it would be a genuine AU-distinctive contribution.

---

## 1. The unifying object: housing turnover

Housing turnover `TO` = the volume of property transfers (transactions / dwelling stock; AU ≈ 4–6%/yr,
strongly procyclical). Both transaction-cost lines are proportional to it:
- **OTC** = `TO × transaction value × (stamp-duty + conveyancing + agent rate)`
- **New mortgage lending** = `TO × transaction value × LTV` (gross; net of repayments → debt-stock change)

So OTC and new mortgage flow share the *same* `TO × price` core — they are two charges on the same
transaction. Unifying them means driving both off one turnover object instead of two separate proxies
(OTC currently ∝ dwelling investment; debt currently ∝ house prices).

## 2. The AU economics — why this matters more here

AU housing turnover is (i) **procyclical with prices** (hot markets → FOMO → more turnover), (ii) **falls
with interest rates / worsening affordability**, and crucially (iii) **falls with stamp duty — the "lock-in"
effect.** High AU state stamp duties discourage moving (you pay 4–5% to transact), so they *suppress
turnover*, which suppresses OTC, new mortgage lending, **and labour mobility**. This stamp-duty → lock-in →
turnover nexus is the single biggest argument in the AU stamp-duty-vs-land-tax reform debate (Henry Review,
NSW/ACT reforms) and is **completely absent from every reference model**. A turnover variable is the only way
to capture it.

## 3. Reference gap & closest priors

No semi-structural model in the set has turnover. Closest theoretical priors: housing **search-and-matching**
(Diamond-Mortensen-Pissarides-for-housing: Ngai-Tenreyro, Head-Lloyd-Ellis-Sun) where turnover, time-on-market
and prices are jointly determined; and the AU empirical turnover literature (RBA on housing turnover and
mobility; Treasury stamp-duty-lock-in estimates ~ a 10% stamp-duty rise → ~3% fewer transactions). These give
the *functional form* (turnover ↑ with price momentum, ↓ with the transaction-cost/rate) but no plug-in
semi-structural calibration — it must be estimated on AU data.

## 4. Design for AUSPAC

**Core: a stationary turnover gap.**
`to_gap = rho_to·to_gap(-1) + a_to_ph·dln_ph(-1) + a_to_r·(real mortgage-rate gap) − a_to_stamp·tau_stamp_gap(-1) + eps_to`
— turnover rises with house-price momentum (`dln_ph`), falls with the real rate, and **falls with stamp duty
(lock-in)**. Mean-reverting → BK-safe.

**Unify the two transaction-cost lines off it:**
- **OTC**: re-point from `iotc = xriotc·idw` to `iotc ∝ to_gap + ph_gap` (turnover × value) — OTC now rises in
  hot markets and falls when stamp duty locks the market up.
- **New mortgage lending / leverage**: add `to_gap` as a driver of the leverage gap, `d2y_gap += a_d2y_to·to_gap`
  (more transactions → more new mortgages → faster debt accumulation), alongside the existing `kappa_d2y_ph·ph_gap`.

Then **stamp duty has a unified effect**: `tau_stamp_gap ↑ → to_gap ↓ → {OTC ↓, new mortgage debt ↓}` —
both transaction-cost lines fall together, sourced from the same turnover drop. That is the relationship the
user asked for, made structural.

## 5. Options

- **Option C1 — turnover OVERLAY (recommended).** Add `to_gap` as above and feed it into OTC and `d2y_gap`
  as *additional* drivers (keep the existing price/investment legs). Staged bit-identical (loadings=0), then
  flip. ~4 new params + one state. Captures the stamp-duty-lock-in nexus and unifies OTC+debt at the margin
  without re-architecting the existing blocks.
- **Option C2 — full re-architecture.** Make `to_gap` the PRIMARY driver of OTC and new lending (drop the
  `iotc=xriotc·idw` and price-only legs). More faithful to the "everything rides on turnover" logic, but a
  larger rebuild with more BK/identity exposure (the turnover→price→turnover loop) and more re-estimation.

## 6. Recommendation, risks, data

**Recommend C1.** It adds the unifying turnover variable and the AU-distinctive stamp-duty-lock-in channel at
low risk, ties OTC and mortgage debt together structurally, and is estimable. **Risks:** (a) novel — no
reference calibration, must estimate `a_to_ph`/`a_to_stamp` from AU data; (b) the turnover↔price↔turnover loop
needs BK care (keep `to_gap` mean-reverting); (c) the *labour-mobility* extension (turnover → mobility →
matching/productivity) is a further, bigger step — high AU policy value but well beyond the housing block.
**Data:** AU dwelling transfers (ABS 6416 / state land-titles offices), CoreLogic sales volumes, RBA housing
turnover series; stamp-duty-lock-in elasticities from Treasury/Productivity-Commission work.

## 7. The deeper payoff
A turnover variable makes AUSPAC able to analyse **stamp-duty reform** (replace stamp duty with land tax →
higher turnover → more OTC churn but lower lock-in → more new lending + mobility) — a first-order AU policy
question no reference model can address. It is the most AU-distinctive single addition available, and it is
the structural home for the OTC↔mortgage-debt relationship.

## IMPLEMENTED 2026-06-25 (Option C1, active)

Added `to_gap` (housing-turnover gap, `= rho_to(0.75)·lag + a_to_ph(0.5)·dln_ph − a_to_stamp(1.5)·tau_stamp_gap
− a_to_r(0.5)·i_gap + eps_to`) and the reporting OTC gap `iotc_gap = a_otc_to·to_gap + a_otc_ph·ph_gap`; the
leverage gap now also loads turnover (`d2y_gap += a_d2y_to(0.03)·to_gap`). au_pac.mod ~3024.

**Verified (probe_turnover.m): the unification works.** +1pp stamp duty → `to_gap` **−4.7%** (lock-in) →
**OTC (iotc_gap) −6.4% AND new debt (d2y_gap) −2.0%**, both sourced from the *same* turnover drop. A pure
turnover shock moves OTC 1:1 and debt together. So stamp duty now has a **unified** effect on both
transaction-cost lines via turnover — the structural OTC↔debt link.

All gates PASS (BK VAR/HYBRID/MCE, identities, belief-sync); monetary IRF bit-identical (dlnQ 8e-6 → the
turnover→leverage→consumption path is tiny on the baseline). The payoff is in **scenarios** (stamp-duty-vs-land-tax
reform), not baseline IRFs.

**C1 PARTIALLY ESTIMATED (a4a01eb):** the LEVERAGE dynamics were estimated from RBA E2 housing-debt-to-income
(`estimate_leverage_d2y.m`): rho_d2y=0.68 (Hamilton, t=10.1) — adopted; kappa_d2y_ph weak/detrend-fragile
(LR=0.28, insig under HP; the 1:1 link is in the TREND not the gap). The TURNOVER loadings (a_to_*) are NOT
estimable here — no AU housing-transactions series in the repo (need ABS transfers / CoreLogic + the Treasury
stamp-duty-lock-in elasticity); they stay calibrated conservative.

**C2 RE-ARCHITECTURE IMPLEMENTED (this commit):** made TURNOVER the SOLE price→leverage route — retired the
direct kappa_d2y_ph*ph_gap shortcut from d2y_gap, so prices reach leverage only through transactions
(`d2y_gap = rho_d2y*lag + a_d2y_to*to_gap`, a_d2y_to=0.10 ≈ turnover×LTV new-lending flow). More realistic
(leverage builds DURING the price rise via high turnover, then plateaus) and matches the weak direct-link
estimate. Verified: +1pp stamp duty → turnover −4.7% → OTC −6.4% AND debt −1.15%, all from one turnover drop.
All gates PASS, monetary bit-identical. (OTC iotc_gap keeps turnover+price = turnover x value; xriotc/idw OTC
template retired in favour of turnover.) NOT pursued: the labour-mobility extension (turnover → matching/productivity).

## Provenance
- Builds on: OTC carve-out (`tau_stamp_gap`, `xriotc`, au_pac.mod), the stamp-duty house-price channel
  (`theta_stamp`), and the endogenous leverage + net-equity blocks (`d2y_gap`, `kappa_debt`). References: the
  housing-wealth/debt cross-model doc (HOUSING_WEALTH_MORTGAGE_DEBT_2026-06-25.md) — no reference model has turnover.
