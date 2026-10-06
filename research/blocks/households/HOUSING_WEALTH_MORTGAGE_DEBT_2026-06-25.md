# Housing wealth & mortgage debt: cross-model comparison + endogenous-debt-stock scoping

**Date:** 2026-06-25. **Context:** in Australia housing is ~60% of household wealth and mortgage debt
~120% of disposable income, so the housing-wealth, debt-accumulation, and cash-flow channels matter
far more than in the EA reference models. **Part 1** compares how the reference models handle housing
wealth and mortgage debt (and answers: do ECB-BASE/FR-BDF have a mortgage-turnover variable?). **Part 2**
scopes the highest-value upgrade for AUSPAC — an endogenous mortgage-debt stock (#1).

---

# PART 1 — Cross-model comparison

## Direct answer: NO reference model has a mortgage-turnover variable
ECB-BASE, ECB-MC, **both** FR-BDF versions, PEER-A, and the RBA models **all lack** a housing-turnover/
transactions variable, a refinancing channel, and any mortgage-equity-withdrawal (MEW) term. Rising house
prices revalue wealth but generate **no borrowing flow that can be spent**. The MEW channel — historically
large in AU — has **no precedent** in this model class.

## Housing wealth

| Model | Housing-wealth stock | MPC | In consumption |
|---|---|---|---|
| ECB-BASE / ECB-MC | PIM + revaluation `GHW=IH+(1−δ)·GHW(-1)·(RPPI/RPPI(-1))` (BASE eq.60 / MC eq.51) | η_D ≈ 0.04–0.18 (lowest of 4 propensities) | **pooled** with financial wealth |
| FR-BDF wp736 (2019) | none in consumption ("insignificant on French data", fn.45 p.57) | **0** | pure permanent income |
| FR-BDF update (Bove 2020) | adds `K^H` + house-price ECM, **still not in consumption** | 0 | pure permanent income |
| PEER-A | PIM `kdw` revalued at `pkdwe·2.3` in VMZ wealth | (param files) | **SEPARATED** housing vs financial (`c1con`/`c2con`) + affordability `c6con` |
| RBA MARTIN | aggregate house+equity → net worth | not quoted (~¼ of GDP resp.) | aggregate |

## Mortgage / household debt accumulation

| Model | Debt stock | Drives new lending | Collateral/LTV |
|---|---|---|---|
| ECB-BASE / ECB-MC | **No** — debt only netted in Net Financial Wealth (assets−liabilities) | n/a | **No** |
| FR-BDF wp736 | **None at all** | n/a | No |
| **FR-BDF update (Bove 2020)** | **YES** — `D^H=D^H(-1)+M^H−R^H` (new mortgages − repayments), the ONLY true accumulating stock | ECM: **house prices, residential investment, real lending rate, DSR** (α₀=−2.68, α₁=−0.21, α₂=−137); amortization rate; `DSR=(δ+i)·D(-1)/Y` | No (DSR ≠ collateral) |
| PEER-A | **No household mortgage stock** (its debt stocks are external FX); has mortgage RATE `rimort` + affordability `xrrwh`/`qaffordm` | n/a (rate+affordability drive prices/invest./C) | affordability, no formal LTV |
| RBA | No household stock (aggregate cash-flow only) | n/a | No |

## The three housing→consumption channels
- **Wealth** (price→wealth→C): ECB ✓ (pooled, small), FR-BDF ✗, PEER-A ✓ (separated), MARTIN ✓ (aggregate).
- **Collateral/LTV** (price→borrowing capacity→C): **NONE** of the models have it.
- **Cash-flow / debt-service** (rate→mortgage payments→disposable income→C): ECB ✓ (via property income),
  FR-BDF wp736 indirect, FR-BDF-update partial (DSR→prices, not C), PEER-A ✓ (affordability), MARTIN ✓ (small).

**Two split crowns:** FR-BDF-update is richest on the **debt** side (only true debt stock) but wires it into
house prices, not consumption. PEER-A is richest on the **wealth+affordability** side (only one separating
housing from financial wealth in C) but has no debt stock. No single model has the full kit; none has collateral/MEW.

## Where AUSPAC sits
- ✅ **Wealth effect** — `ph_gap → wealth_gap → C` (`alpha_c_w`); like ECB, *pooled* (kappa_ph/kappa_fw), uses the
  house-PRICE gap (not a PIM stock).
- ✅ **Cash-flow / debt-service — best-in-class for AU.** `DSR_gap → C` *directly* (`alpha_DSR`), whereas ECB
  routes it via property income and FR-BDF-update routes its DSR into *prices*. AU-appropriate variable-rate
  mortgage (`i_lh`, `omega_lh=0.88` cash-rate share) + `dep_inc_gap` saver offset.
- ❌ **No mortgage debt STOCK** — DSR uses a **fixed** debt-to-income `d2y_ss=5.9` (4× annual income), so debt
  doesn't accumulate in housing booms.
- ❌ **No collateral/LTV, no turnover/MEW** — like everyone.

**Verdict:** AUSPAC's cash-flow channel is the best in the set; its gaps are the debt-stock (#1, precedented by
FR-BDF-update) and separated housing wealth (#2, PEER-A). Collateral/MEW (#3) would be a novel extension.

---

# PART 2 — Scoping: endogenous mortgage-debt stock (#1)

## The current AUSPAC DSR (what we're upgrading)
`DSR_gap = rho_DSR·DSR_gap(-1) + (1−rho_DSR)·d2y_ss·(i_lh − r_lh_ss) + eps_DSR` (au_pac.mod:3023), feeding
consumption via `alpha_DSR·Δ(DSR_gap)/100` (line 2508). **`d2y_ss=5.9` is FIXED** (the debt-to-income ratio),
so a rate rise of Δr lifts DSR by ~5.9·Δr regardless of the debt level. The **leverage build-up is missing**:
in reality AU household debt-to-income rose from ~1.5 (1990s) to ~2.0 (now), and a housing boom *raises*
leverage, so the SAME rate rise bites harder after a boom. The fixed `d2y_ss` cannot capture this.

## The FR-BDF-update template (the precedent)
`D^H_t = D^H_{t-1} + M^H_t − R^H_t` (debt stock = lag + new mortgages − repayments), with new-mortgage demand
an ECM in house prices, residential investment, the real lending rate, and the DSR; repayments via an
amortization rate; and `DSR = (δ_amort + i)·D^H_{t-1}/Y`. This is the only reference with a true accumulating
household debt stock.

## The AU-relevant payoff
Endogenizing the debt stock makes the cash-flow channel **state-dependent**: house-price boom → more lending →
higher debt-to-income → when rates later rise, the DSR drag on consumption is **larger**. This "debt builds in
booms, amplifies the bust" dynamic is central to AU's housing-debt vulnerability and is exactly what the fixed
`d2y_ss` omits. It also makes a *house-price* shock (or the new stamp-duty channel) propagate to debt and
hence to future rate-sensitivity — a genuinely richer transmission.

## Design options

- **Option A — stationary debt-to-income GAP (RECOMMENDED, BK-safe, minimal).** Add `d2y_gap` (deviation of
  the debt-to-income ratio from its SS, **mean-reverting** ρ<1) that responds to house prices and income:
  `d2y_gap = rho_d2y·d2y_gap(-1) + kappa_d2y_ph·ph_gap(-1) + kappa_d2y_y·yhat_au(-1) + eps_d2y`. Then DSR uses
  the **endogenous** ratio: replace `d2y_ss` with `(d2y_ss + d2y_gap)` in the DSR law. A housing boom (ph_gap>0)
  raises d2y_gap → higher effective leverage → bigger DSR response to a subsequent rate rise. **Mean-reverting →
  BK-safe** (no unit-root accumulator). Captures the AU dynamic with ~2 new params and one state. Bit-identical
  at kappa_d2y_*=0.
- **Option B — explicit debt STOCK (FR-BDF-update faithful).** Add `ln_debt` (or a debt-to-income LEVEL) that
  truly accumulates: `D = D(-1) + new lending − repayments`, new-lending ECM (prices/income/rate/DSR),
  amortization. More faithful and gives a real liability stock for scenarios, BUT introduces a **near-unit-root
  accumulator** (BK care — same family as the NFA/capital accumulators that have needed reversion-guarding in
  AUSPAC), plus the new-lending ECM + amortization plumbing. Higher risk/effort.

## Recommendation
**Option A.** It delivers the economically important AU dynamic (leverage builds in booms → state-dependent
cash-flow drag) at low risk (stationary, BK-safe, small footprint), and reuses the existing DSR→consumption
wiring. Option B is the fuller upgrade if a true liability stock is later wanted for balance-sheet scenarios —
scope it separately given the unit-root-accumulator risk.

## Data + estimation
AU data already in repo: `data/au_household_dsr_q.csv` (DSR), `data/abs_rba/rba_e2_data.csv` (household
debt-to-income / debt-to-assets ratios), `data/abs_rba/abs_5232_household_fin_assets_liabilities.xlsx`
(household balance sheet). Existing estimators: `estimate_dsr_endogenous.m`, `estimate_credit_dsr.m`,
`estimate_deposit_to_income.m` — the credit/DSR infrastructure exists. `kappa_d2y_ph` (leverage response to
house prices) can be **estimated** by regressing the debt-to-income ratio on lagged house prices + income
(per the coeff policy: estimate the speed; calibrate only if unidentified).

## Gating
`d2y_gap` feeds DSR → consumption → GDP-E, so: 3-regime BK (the new state must keep nexp==nfwd; mean-reverting
ρ<1 should be safe), SS (d2y_gap=0 at SS), identities, moments, belief-sync. Bit-identical at kappa_d2y_*=0 →
stage on, then flip the loadings.

## IMPLEMENTED 2026-06-25 (Option A, active, bit-identical)

Added `d2y_gap` (debt-to-income/leverage gap, `= rho_d2y·d2y_gap(-1) + kappa_d2y_ph·ph_gap(-1) + eps_d2y`,
rho_d2y=0.97) + the DSR leverage-LEVEL term `+ kappa_dsr_d2y·d2y_gap` (au_pac.mod:3023). Loadings CALIBRATED
(`kappa_d2y_ph=0.03` ≈1:1 LR leverage↔prices; `kappa_dsr_d2y=0.05`). All gates PASS (BK VAR/HYBRID/MCE,
identities, belief-sync). **Monetary IRF BIT-IDENTICAL** (dgap<1e-5 → no CSV regen).

**Findings (probe_d2y.m):**
- ✅ The endogenous-leverage **structure works**: a house-price boom builds the debt-to-income gap (e.g. +0.56
  for a 5% boom), and a **+1pp stamp-duty shock lowers house prices → lowers leverage** (d2y_gap −0.16) — the
  **OTC↔debt link** is now live in the model (both move with house prices).
- ⚠️ The **consumption effect is small**: the leverage feeds C only through `alpha_DSR=−0.10` (insignificant on
  AU data) on the *change* in DSR → lnC barely moves. So the channel is structurally present but quantitatively
  minor — faithful to the weak AU debt-service→consumption link.
- ⚠️ **First-order only**: the leverage-LEVEL effect is order-1; the leverage×rate INTERACTION ("debt amplifies
  the bust") is order-2 → invisible at the production order=1 solve.

**#1 NET HOUSING EQUITY — IMPLEMENTED 2026-06-25.** `wealth_gap` now subtracts the mortgage-debt liability:
`… + kappa_ph·ph_gap − kappa_debt·d2y_gap + kappa_fw·fwstock_gap …` (au_pac.mod:3068), `kappa_debt=0.3`
(debt ~30% of housing value). So housing wealth is NET equity, not gross value. **Verified (probe_netequity.m):**
a +5% debt-financed boom raises NET wealth only +0.71 vs gross +0.80 (muting grows toward ~30% as leverage
builds) — economically sound: a debt-financed boom raises net wealth *less*. It works through the **real wealth
MPC `a_c_w`** (not the negligible `alpha_DSR`), so this is where the endogenous debt actually reaches consumption.
The consumption/GDP magnitude is still **modest** (a_c_w=0.05 is small on AU data) — monetary IRF ~bit-identical
(dlnQ 3.6e-5). All gates PASS (BK VAR/HYBRID/MCE, identities, belief-sync). This answers "shouldn't debt reduce
housing wealth?" — it now does. The bigger payoff is for SCENARIOS (debt-fuelled booms, deleveraging) than the
baseline IRFs.

## Provenance
- References: ecb-base.pdf (eq.5/56/60-65, Table D.1), ecb-mc.pdf (eq.6/50-55, Table 1), wp736.pdf (eq.59,
  fn.45), FR-BDF-update.pdf (Bove et al. 2020 debt block, eqs.58-62), PEER-A Equation Listing (C1/C1b/C4D/C5),
  RBA_mon_transmission.pdf (pp.11-14), rba-dsge.pdf.
- AUSPAC: au_pac.mod:3023 (DSR_gap), 2508 (alpha_DSR→C), 3057 (wealth_gap), 2891 (i_lh). Data + estimators above.
