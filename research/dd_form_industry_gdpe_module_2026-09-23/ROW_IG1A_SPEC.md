> ⛔ **SUPERSEDED 2026-09-23 (register §1.-534): ruling (A) withdrawn — the PEER-A rent split is already in the market-demand accumulator in growth form, and PEER-A keeps behaviour on TOTAL consumption. Not to be built.**

# ROW IG1(A) — the PEER-A rent device: consumption = non-rent PAC host + rent tied to dwelling capital (register §1.-531)
<!-- written 2026-09-23 after the principal chose option (A) of ROW_IG1_DIAGNOSIS.md. NOT BUILT. Model of record aef246367e2c (L117B). -->

**Written for:** the session that builds IG1. Read `ROW_IG1_DIAGNOSIS.md` first (the measurement this row answers).

## The ruling
The principal chose (A): pull IG4's option d2 forward. Ownership-of-dwellings output and the rent it supplies to consumption get ONE driver,
the dwelling capital stock, as in PEER-A (`gdwt = xrgdwt·cre`, `cre = xrcre·kdw(−1)`, Equation Listing :3113, :1576). The dwellings share of
the discrepancy drift (−1.38 pp of the −0.59 pp net sector loss) then closes by construction. IG2 stays blocked until this lands.

## Why it is a phase, not a row (measured 2026-09-23)
- **No rent series in the repo.** `data/manual_data_quarterly.csv` carries only total `au_consumption_cvm`; `data/dwelling_data_quarterly.csv`
  has OD output, investment, the annual stock and a rent DEFLATOR, not a rent VOLUME. Needed: ABS 5206.0 household final consumption by
  purpose, "Rent and other dwelling services", chain volume, seasonally adjusted (ABS for all AU series — CLAUDE.md). Data-layer row first.
- **`AU_HH_COR` is a full PAC host** (composite target, `pe_ocor`, four belief-PV legs, frozen h-vector, MCE form, growth-neutrality
  correction) with ten readers: `AU_YER`, `AU_ABS`, `AU_EN_C`, `AU_YEN`, `AU_TLS`, `AU_IAD_L`, `AU_IAD_E_L`, `AU_CN_L`, `AU_DLN_C`, `AU_S_H_GAP`.
  Re-targeting it to non-rent consumption re-estimates the consumption block on non-rent history.

## Build plan (each step its own Tier 0 → landing)
1. **Data (IG1a-D).** Add the rent volume series to the manual panel and `get_series`; `build_dbase.m` builds `AU_C_RENT` history.
2. **The rent identity.** `AU_C_RENT = AU_XR_CRENT·exp(AU_KDW_L(−1))`, `AU_XR_CRENT` exogenous (history = data / stock, held at launch —
   the `AU_XR_TLS` pattern, which reproduced ABS taxes at 1.002). OD VA `AU_Q_DW` and `AU_C_RENT` now share `AU_KDW_L(−1)`.
3. **The host.** Keep the NAME `AU_HH_COR` for the PAC host (renaming a host breaks the `_hat` bijection, the frozen h-vector and Tier-3 Leg A)
   but re-base it to NON-RENT consumption; add `AU_C_TOT = AU_HH_COR + AU_C_RENT` and move every reader that means TOTAL consumption to it
   (`AU_YER`, `AU_ABS`, `AU_EN_C`, `AU_YEN`, `AU_TLS`, and the IAD legs at their own IO import contents — `q_iad_crent`/`q_iad_cnr` already exist).
   Readers that mean the household's behavioural choice (`AU_S_H_GAP`, `AU_CN_L`?) are adjudicated one by one and the choice written in the spec.
4. **Supersede** `AU_DLN_C`'s dwelling-services leg `au_chi_csup·s_crent·Δ(dw gap)`: rent is now a level identity, not a growth leg.
5. **Re-estimate** the consumption block on non-rent history; disclose any coefficient that moves; the composite target's income terms stay.
6. **Departure, named where made:** production and ECB-MC carry one consumption equation on total C; the coverage pin row for consumption
   goes PORT → PARTIAL/DDFORM with this reason. PEER-A is the comparator.

## Predictions (what to measure; written before the build)
- P1 Sector probe (D): the no-shock discrepancy drift falls by the dwellings contribution; the residual drift is mining's (IG3's) — read
  both off the report, per sector.
- P2 Leak report, dwellings arm: dSD/dQ at Q1 moves from −1.21 toward 0 (rent now delivers OD output to GDP one-for-one in volume).
- P3 Monetary and income shocks: the consumption response falls in magnitude by roughly rent's share of consumption (~22 %), because rent no
  longer responds to rates or income in the short run. A MEASUREMENT, adjudicated against the class band; a result outside the band is a
  comparator warning, not a kill (CLAUDE.md, 2026-08-18).
- P4 LR1 (population +1 %) still scales consumption +1 % at Q200: rent through the capital stock, non-rent through the host.

## Kill clauses
Pilot gate FAIL; either goal broken (the unconditional solve closes gaps; a permanent productivity shock scales the economy); any NEW D0
failure; a lost class sign not covered by R77; the no-shock u-gap materially worse than the disclosed N2.2g artefact.
