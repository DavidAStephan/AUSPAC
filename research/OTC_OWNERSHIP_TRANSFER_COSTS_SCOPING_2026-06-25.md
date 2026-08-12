# Scoping: carve out ownership transfer costs (OTC) and model separately

**Date:** 2026-06-25. **Question:** should AUSPAC carve OTC (stamp duty + conveyancing + agent
commissions on property transfers; ABS GFCF "Ownership transfer costs") out of the (currently
omitted) investment aggregate and model it separately — especially for housing-wealth analysis?

**Verdict:** Carving it out is worth doing and is **larger than expected** (~1.8% GDP, ~⅓ of dwelling
investment). The reference-grounded design is **two pieces**: (A) an PEER-A-style accounting carve-out
`OTC = ratio · dwelling investment` with stamp duty in its deflator; and (B) — for the housing-wealth
angle the user wants — a stamp-duty/transaction-cost **wedge in the user cost of housing *ownership***
(ECB-BASE/ECB-MC style) that capitalizes into house prices → housing wealth → consumption. A genuine
*turnover × price* transactions block or a *wealth-liquidity* wedge would be **novel** (no reference
precedent) — higher risk, research-contribution territory.

---

## 1. AU data — OTC is sizable, not negligible

ABS 5206 SA series **A2304099V** (Ownership transfer costs, real). OTC ≈ **$11.8bn/q (~$47bn/yr, ~1.8%
of GDP)**; **OTC / dwelling investment = 0.32 latest, 0.46 historical mean** (`inspect_otc.m`). The
ratio has **drifted down** over the sample — OTC is NOT a fixed share of dwelling construction, because
it tracks *transactions/turnover of the existing stock*, which moves on a different cycle than new
construction. (High AU state stamp duties + ~2% agent commissions make AU OTC unusually large vs peers.)

## 2. Reference practice — only PEER-A carves it out

| Model | OTC treatment | Form | Wealth/turnover link |
|---|---|---|---|
| **FR-BDF** | folded/omitted (single `I_H`) | user-cost ECM; new vs existing house-price legs (γ1=−2.2, γ2=0.55) | none; no turnover; omits housing wealth from consumption |
| **ECB-BASE / (RE)BASE** | folded/omitted (single `IH`) | firm-side user-cost; rel-price = RPPI/inv-deflator | **tax wedge τ in user cost of housing OWNERSHIP** (eq ~1974), distinct from capital user cost; no OTC line |
| **ECB-MC** | folded/omitted | same; two user costs (capital vs ownership) | housing wealth = pure PIM + revaluation, no OTC term |
| **PEER-B** | folded/omitted | housing inv = business-inv-style user-cost ECM | none |
| **RBA-DSGE / mon-transmission** | omitted / "Other" residual | — | none |
| **PEER-A** ✅ | **modeled separately** | `iotc = xriotc · idw` (fixed ratio × dwelling inv); **stamp duty `rtiotc` in the OTC DEFLATOR** | OTC rides on `idw` (Tobin-Q driven); no direct wealth/turnover link |

**Key findings:**
- **No reference model has a housing *turnover/transactions* variable.** The intuitive "OTC ∝ turnover ×
  house price" form is NOT standard practice. Even PEER-A pins real OTC to *new dwelling investment* by a
  fixed ratio and routes all stamp-duty action into the OTC *deflator* (indirect-tax rate `rtiotc`).
- **No model treats OTC as a transaction-cost wedge on the *liquidity/realizability* of housing wealth.**
  That construct (discount housing wealth for the cost of realizing it; amortize transfer costs over the
  holding period) appears nowhere. The closest analog is the ECB family's **recurring property-tax wedge
  `τ` in the user cost of housing ownership** — a flow-tax-on-holding, not a transaction-on-turnover.

## 3. The housing-wealth connection (the user's interest)

The reference-grounded path from OTC/stamp duty to housing wealth is **capitalization**: a transaction
tax on property is capitalized into a *lower house price* (buyers bid less because they bear the cost).
The ECB device implements this as a wedge in the **user cost of housing ownership** (which prices the
existing stock), kept distinct from the user cost of housing *capital* (which drives residential
investment). Higher stamp duty → higher ownership user cost → lower house price → lower housing wealth →
lower consumption (the standard wealth effect). **This is the defensible, precedented housing-wealth
channel.** The *liquidity/turnover* wedge (stamp duty reduces turnover → reduces the MPC out of housing
wealth) is real economics but has **no reference-model precedent** — it would be a novel contribution.

AUSPAC already has the hooks: `uc_h_gap` (housing user cost in `ih_hat`), `uc_trend`→`ph_eq` (house-price
user cost / SS price-rent ratio, theta_uc), and `wealth_gap`→consumption (the housing wealth effect). So
Option B below plugs into existing machinery.

## 4. Design options for AUSPAC

- **Option A — PEER-A accounting carve-out (minimal, reference-standard, LOW risk).** Add `ln_iotc`
  with `iotc = xriotc · idw` (calibrate xriotc≈0.32–0.46 from A2304099V/A2304098T) + an OTC deflator
  carrying a stamp-duty rate. Gives OTC its own GDP-E line, lets a **stamp-duty policy shock** flow
  through, and inherits interest-sensitivity automatically via `idw`. Caveat: the fixed ratio misses the
  transaction cycle (the data shows the ratio drifts), but it's exactly what PEER-A does.
- **Option B — housing-wealth channel (ECB-style, MEDIUM, addresses the user's goal).** Add a
  stamp-duty/transaction-cost wedge to the **house-price user cost** (`uc_trend`/`ph_eq`), so higher OTC
  capitalizes into lower house prices → `wealth_gap` → consumption. Reference-grounded (ECB user-cost-of-
  ownership). This is the piece that makes OTC "matter for housing wealth."
- **Option C — novel turnover × price + wealth-liquidity wedge (HIGH risk, research contribution).**
  Model a housing-turnover variable (driven by rates / price momentum), `OTC = turnover × price ×
  stamp-duty rate`, and a liquidity discount on housing wealth. No reference precedent → must originate
  the functional form + calibration. Only if a novel contribution is the goal.

## 5. Recommendation

**A + B.** Option A cleans up the GFCF accounting and gives a stamp-duty policy lever at low risk
(PEER-A template); Option B delivers the housing-wealth channel the user is after, grounded in the ECB
user-cost-of-ownership precedent. Skip C unless explicitly pursuing a novel transactions/liquidity
contribution. Net effect on headline IRFs is small (OTC ~1.8% GDP), but it adds a **stamp-duty policy
dimension** and a cleaner, reference-consistent housing-wealth transmission.

**Gating note:** OTC enters GDP-E (a new expenditure line) → the GDP identity recon and the 5-way/expenditure
weights must be updated (currently OTC is implicitly omitted, so adding it changes the share normalization);
3-regime BK + identities + moments + belief-sync as usual. Option B touches `ph_eq`/`uc_trend` → re-check
the house-price reversion and the wealth→consumption gate.

## 6. IMPLEMENTED 2026-06-25 (A + B)

**Option A — carve-out + stamp-duty lever (bit-identical).** Added `tau_stamp_gap` (stationary rate gap,
`= rho_tau_stamp·tau_stamp_gap(-1) + eps_stamp`, rho=0.95; mirrors the proven `tau_GST_gap` pattern, SS=0,
pure policy lever with no automatic-stabiliser term) + `eps_stamp` shock + `xriotc=0.32` (OTC = xriotc·dwelling
investment, PEER-A template, documented not instantiated as a trending var → no trend-machinery risk).
Reporting-only → **bit-identical** (monetary yhat_au trough −0.37083, exactly as committed).

**Option B — housing-wealth channel (ECB user-cost-of-ownership route).** Added `theta_stamp=2.0` and the
term `− theta_stamp·tau_stamp_gap(-1)` to the house-price target `ph_eq`. A stamp-duty increase capitalises
into a lower house-price target → `ph_gap` ↓ → `wealth_gap` ↓ → consumption ↓. Because `tau_stamp_gap` moves
ONLY on `eps_stamp`, B is also **bit-identical for monetary/all other shocks** — only a stamp-duty shock
activates it.

**Verified (probe_stamp.m, +1pp stamp duty):** house prices **−1.7% @Q8** (textbook capitalisation range),
housing wealth **−1.0% @Q20**, consumption **−0.42%**, GDP gap **−0.07%** — all correct signs, sensible
magnitudes. **All gates PASS:** BK VAR/HYBRID/MCE, identities (recon 7.8e-12), belief-sync. No IRF-CSV regen
needed (bit-identical for eps_i). `theta_stamp=2.0` CALIBRATED (capitalisation estimate; data weakly identifies).

**Not done (deferred):** the full nominal-OTC GDP-E line + OTC deflator (trend-var machinery; OTC's VA is
already in GDP-P via services, so adding it to GDP-E needs care to avoid double-count). Option C (turnover
× price + wealth-liquidity wedge) not pursued (no reference precedent).

## Provenance
- AU data: ABS 5206 `data/abs_rba/abs_5206_vol.xlsx` SA cols 92 (A2304099V OTC) / 91 (A2304098T Dwellings);
  `data/pac_blocks/inspect_otc.m`. References: wp736 §4.6.3; ecb-base eq~1974 (user-cost-of-ownership τ);
  ecb-mc eq 50-51/60; PEER-A Equation Listing `iotceq` (iotc=xriotc·idw), `piotcfeq` (deflator + rtiotc).
