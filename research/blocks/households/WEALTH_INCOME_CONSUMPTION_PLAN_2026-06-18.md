# Wealth/income → consumption: data + modelling plan (Layers A–D) — 2026-06-18

**Goal.** Close the one genuine "AUSPAC is thinner than ECB-MC" divergence (per the 2026-06-17 ECB-MC equation
cross-check, §4): the **live SFC nominal-income/wealth backbone into consumption**. ECB-MC's consumption target is
real total wealth + weighted permanent (labour/transfer/property) incomes, with a full income → savings →
wealth-accumulation loop. AUSPAC has a substantial *partial* implementation; this plan scopes the remaining delta as
four layers of increasing ambition and risk.

Relates to `project_wealth_consumption_scoping` (housing leg, live), `project_ecbmc_deep_audit_2026_06_14`,
`ECBMC_AUSPAC_EQUATION_CROSSCHECK_2026-06-17.md` §4–5, `ECBMC_APPENDIX_E_F_REFERENCE.md` (household block, lines ~77–101,
252–268, 342–354).

---

## 1. Current state — what AUSPAC already has live

The consumption SR equation ([au_pac.mod:1696](dynare/au_pac.mod#L1696)) and target `c_hat`
([:1703](dynare/au_pac.mod#L1703)) already carry most of the income side and the housing half of wealth:

| Channel | AUSPAC object | Wiring | ECB-MC analogue |
|---|---|---|---|
| Labour income | `wt_H_real_gap` ([:2900](dynare/au_pac.mod#L2900)) | hand-to-mouth `b_HtM=0.32` | `DE_HH_DIRL` |
| Transfer income | `tr_H_real_gap` ([:2906](dynare/au_pac.mod#L2906)) | hand-to-mouth `b_HtM_tr=0.05` | `DE_HH_DIRT` |
| Housing wealth | `wealth_gap` (smoothed `ph_gap`) ([:2913](dynare/au_pac.mod#L2913)) | `alpha_c_w=0.03` (RBA-anchored) | `DE_HWN → DE_HH_TWR` |
| Permanent-income proxy | `yh_ratio_hat` ([:1699](dynare/au_pac.mod#L1699)) | `a_c_yh=0.10` in `c_hat` | (income/GDP trend) |
| Debt service | `DSR_gap` ([:2893](dynare/au_pac.mod#L2893)) | liability/cash-flow side | `DE_HH_B_IRN` (partial) |

So **2 of 3 income sources (labour, transfer) + the housing half of wealth are already wired** — as hand-to-mouth SR
gaps, *not* in the LR cointegrating target.

## 2. The delta vs ECB-MC's full household block

ECB-MC target (`ECBMC_APPENDIX_E_F_REFERENCE.md:92`):
`log(OCOR) = log(TWR) + Σ β·(log(permanent income_i) − log(TWR)) + trend`, with `TWR = (FWN + HWN)/COD` and a full
income build-up (`DINL/DINT/DINP`), GOS (imputed rent), net interest income (loads NFA + rates), savings, and wealth
accumulation. The four missing pieces:

1. **Property income** — dividends + imputed rent + net interest received (`DE_HH_DINP`). AUSPAC has labour + transfer, not property.
2. **Financial wealth** — `DE_HH_FWN` (equities, super, deposits). AUSPAC wealth is housing-only (`kappa_nfa=0`).
3. **Wealth-anchored permanent-income LR *target*** — ECB's `OCOR`; AUSPAC's `c_hat` is reduced-form (wealth/income enter SR, not the LR target).
4. **SFC accumulation loop** — income → savings → wealth *stock* → revaluation. AUSPAC has no wealth stock (`wealth_gap` is a smoothed price gap).

---

## 3. The layered plan

> **★ STATUS 2026-06-18: LAYER A DONE (A0 + A1 + A1-est on ABS 5206).** Property-income gap built, wired, DATA-PINNED;
> both gates PASS. Estimator `data/pac_blocks/estimate_property_consumption.m` (ABS 5206 `A2302916W` Total property
> income receivable, n=116, 1993–2021): gap process `rho_prop=0.644`(t=7.2) / `alpha_prop_ph=0.256`(t=3.0, SIG) /
> `alpha_prop_y=0.377`(t=1.1); the reduced-form rate loading `1.68`(t=2.3) is CYCLE-CONFOUNDED (booms have high rates AND
> high property income) so `alpha_prop_i` kept conservative `0.50`. ★ The direct consumption MPC is **INSIGNIFICANT**
> (`b_HtM_pr=−0.004`, t=−0.26) ⇒ WEAK channel ⇒ calibrated small+positive `b_HtM_pr=0.05` (cf. housing `alpha_c_w=0.03`,
> also insig-estimate-calibrated; both « labour `b_HtM=0.32`). RESULT: monetary trough `−0.2567 → −0.2606%` (~1.5%
> DEEPER — property income falls *more* than output under tightening, being housing/equity-linked, a small
> amplification); `eps_prop +1pp → ln_C +0.065% → yhat_au +0.020%` (expansionary). ⇒ income decomposition now COMPLETE
> (labour + transfer + property); the property channel is a minor, data-anchored refinement. NOT yet committed.

### Layer A — Property income gap  ·  *risk LOW–MED · the natural next step*
Completes the income decomposition to 3-of-3 sources, mirroring the labour/transfer/housing legs already validated.
- **Data:** ABS **5206.0** Household Income Account — property income receivable (interest, dividends, rent) + gross
  operating surplus (imputed dwelling rent). Quarterly.
- **Modelling:** new `prop_H_real_gap` (AR(1) on house prices/rent + equity prices + rates), mirroring `wt_H_real_gap`;
  wire to consumption SR via a hand-to-mouth `b_HtM_pr`. Pattern: wire INERT (`b_HtM_pr=0` → bit-identical), then ON at
  a calibrated MPC (RBA/level-OLS, as for `alpha_c_w`).
- **Why safe:** partly cyclical (rent, dividends) + rate-driven (interest), reverts as a gap; the dividend/equity slice's
  random-walk content is smoothed; the SR (not LR-target) wiring keeps it reversion-safe (the housing-leg precedent).
- **Output:** AUSPAC consumption = full income decomposition (labour + transfer + property) + housing wealth.

> **★ STATUS 2026-06-19: LAYER B DONE (B0 + B1 + B-est on ABS 5232).** Financial-wealth gap built, wired, DATA-PINNED;
> both gates PASS, **REVERSION-SAFE**. Estimator `data/pac_blocks/estimate_fin_wealth_layerB.m` (ABS 5232 `A83722657A`
> Financial assets, FW/GDP 265%, n=114): fw_gap process `rho_fw=0.802`(t=13.7) / `alpha_fw_i=−0.675`(t=−2.6, SIG —
> financial wealth FALLS with rates = the equity wealth channel) / `alpha_fw_y`≈0 (est −0.08 insig → +0.10 prior). The
> MPC `alpha_c_fw` is INSIGNIFICANT (−0.031, t=−0.42, joint w/ housing) ⇒ `kappa_fw=0.50` conservative (effective
> fin-wealth MPC = `alpha_c_w·kappa_fw` = 0.015 < housing 0.03). New endogenous `fw_gap` = AR(1) on yhat_au + i_gap
> (reversion-safe, `rho_fw<1`), added to the composite `wealth_gap` (housing `kappa_ph` + financial `kappa_fw` + NFA OFF)
> = ECB `TWR = FWN + HWN`. RESULT: monetary trough `−0.2606 → −0.2625%` (~0.7% deeper); `eps_fw +1pp → wealth_gap +0.14%
> → ln_C +0.014% → yhat_au +0.0033%` (expansionary, reverts). ★ REVERSION PRESERVED (`revert=1`) — financial wealth is
> mean-reverting *as a gap*, so it AVOIDS the `kappa_nfa` wall. ⇒ **domestic wealth side COMPLETE (housing + financial).**

### Layer B — Financial wealth → consumption  ·  *risk MED–HIGH · completes the wealth side*
- **Data:** ABS **5232.0** Finance and Wealth (household financial assets/liabilities, net financial wealth) + RBA
  **B20** (Household Balance Sheet). Quarterly.
- **Modelling:** extend `wealth_gap` ([:2913](dynare/au_pac.mod#L2913)) with `kappa_fw·fw_gap`, where `fw_gap` =
  financial-wealth gap (equity/super-driven).
- **Obstacle:** financial wealth is equity-dominated → near-random-walk → **permanently shifts under shocks** (same wall
  as `kappa_nfa=0`). Loading it on consumption risks breaking gap-reversion.
- **Mitigation:** bounded share-of-GDP form (the `DE_S_RW_NFAN` de-risking finding) or cyclical component only.

### Layer C — Wealth-anchored permanent-income LR target  ·  *risk HIGH · the ECB `OCOR` form*
- **Data:** the wealth stock (Layer B) + permanent-income series. Forward PV of income gaps uses AUSPAC's existing
  PAC/E-SAT expectation machinery.
- **Modelling:** replace/augment reduced-form `c_hat` with `c_hat = real_total_wealth + Σ β·(permanent income_i − wealth)`.
- **Obstacle (core):** consumption then cointegrates with a wealth *level*; wealth levels permanently shift under shocks
  → consumption level permanently shifts → **breaks `yhat_au` gap-reversion / LR money-neutrality**. This is the wall the
  gap architecture hits, and why ECB-MC needs its trade-competitiveness stabiliser.

### Layer D — Full SFC accumulation loop  ·  *risk HIGHEST · the "live primitive" endgame*
- **Data:** ABS **5204/5206/5232** + **5302** (BoP / NFA / IIP) + RBA balance sheet — the full household sector accounts.
- **Modelling:** nominal disposable-income build-up (`DINL/DINT/DINP`), GOS (imputed rent), net interest income
  (`B_IRN`, loads NFA + mortgage−deposit spread + policy rate), gross savings, wealth accumulation (`FWN/HWN`),
  revaluation.
- **Obstacle:** includes the LR-unsafe NFA/external leg; needs the nominal-P·Q **live primitive** (this session made the
  aggregates native but still report-only — see `NEXT_SESSION_genuine_nonlinear_CES_2026-06-18.md` §11) *and* a
  stabilising feedback.

---

## 4. The recurring obstacle (every layer past A)

**Wealth stocks (financial, NFA) permanently shift under shocks** — equity random-walk, NFA drift, price-level
non-neutrality — so loading them on a consumption *level* permanently shifts consumption and breaks the output-gap
reversion + LR money-neutrality the gap architecture relies on. This is exactly why **housing wealth was safe** (`ph_gap`
*reverts*) while financial/NFA wealth are gated (`kappa_nfa=0`). ECB-MC avoids the wall via full stock-flow consistency +
a trade-competitiveness stabiliser that AUSPAC's report-only external block lacks. Two routes through:
- **(i) Bound the wealth stocks** as shares of GDP (the de-risking finding already in hand — a bounded share-of-GDP
  sidesteps the I(2) wall and reverts). Lighter; unblocks B/C.
- **(ii) Build the stabilising feedback** — live nominal-P·Q primitive + external competitiveness loop. Heavy; the D path.

---

## 5. Data requirements summary

| Series | ABS/RBA | Frequency | Needed for | Notes |
|---|---|---|---|---|
| Household income by source (compensation, gross mixed income, property income, social benefits) + saving | ABS **5206.0** Household Income Account | Q | A, C, D | The key income download; gives labour/transfer/**property** split |
| Household financial assets/liabilities, net financial wealth | ABS **5232.0** Finance and Wealth | Q | B, D | Equities, super, deposits, mortgages |
| Household balance sheet (assets, liabilities, net worth, dwellings) | RBA **B20** / E1–E2 | Q | B, D | Cross-check + dwelling stock |
| Dwelling stock × price (housing wealth stock) | ABS 5232 / RBA B20 | Q | C, D | Stock vs the current `ph_gap` proxy |
| NFA / international investment position | ABS **5302.0** BoP/IIP | Q | D | The LR-unsafe external leg |
| Household wealth distribution (cross-check) | ABS **6432.0** | irregular | D | Survey-based, less frequent |
| Lending/deposit/mortgage rates (net interest income, spreads) | RBA F-tables | Q | D | `B_IRN` inputs |

(Download recipes follow the `load_abs_csv_col` / `data/pac_blocks/` pattern; ⚠ ABS D/MM/YYYY date parsing is day-first
— see `project_estimation_port_matlab`.)

---

## 6. Recommendation / sequencing

1. **Do Layer A next.** Completes the income decomposition (3-of-3 sources), mirrors the validated labour/transfer/
   housing legs, one ABS 5206 download, gap-safe (bit-identical INERT → calibrated MPC). Low risk, high faithfulness gain.
2. **Layer B** when financial-wealth data lands — but use the **bounded share-of-GDP** form from the start (route i),
   not a raw stock, to stay reversion-safe.
3. **Layers C–D are structurally gated** on resolving the gap-reversion wall — pursue only with the bounded-share form
   (C) or as part of the nominal-P·Q go-live (D). Both are large, data-heavy, and should be separate dedicated projects.

**Faithfulness ladder:** A → "full income decomposition + housing wealth" (cheap, safe). B → "+ financial wealth"
(bounded). C → "ECB-MC `OCOR` target" (gated). D → "full SFC household sector" (the live-primitive endgame).

The housing leg (`project_wealth_consumption_scoping`) is the template: new gap → wire INERT (bit-identical) → calibrate
the MPC to an RBA/level-OLS anchor → verify both gates (`check_bk_var` reverts, `check_bk` HYBRID) + the IRF signature.
