# Scoping: ToT → national income → business profits → dividends → household income → consumption (2026-06-23)

**Ask:** scope routing the terms-of-trade (commodity) income effect to consumption — not only the GNI accounting identity, but the **business-profits → dividends → household income** transmission. Distinct from the AU-rejected financial-**wealth** (stock) channel; this is the income **flow**.

---

## 1. The channel (economic decomposition)

A commodity/ToT boom (`pcom_gap`↑) raises mining export revenue, which accrues as **gross operating surplus (GOS / company profits)**, concentrated in mining. That windfall is allocated four ways:

| destination | AUSPAC object | status |
|---|---|---|
| **(a) foreign dividends** (mining ~70% foreign-owned → GNI<GDP wedge) | `inc_out_gap = phi_fo·w_qn_m·(pcom_gap+100·q_m_gap)`, `phi_fo=0.70` | LIVE but **report-only** |
| **(b) company tax + royalties** → government | `rev_res_gap = chi_cit_gdp·pcom + chi_roy_gdp·pcom(-1)` | LIVE → `gov_debt_res` (report-only) |
| **(c) retained earnings** → mining reinvestment | mining quasi-rent cash-flow → `cf_ibm_gap` → mining investment (`s_rent_m=0.50`) | **LIVE (feeds investment)** |
| **(d) domestic dividends** → household property income → consumption | — | **MISSING** |

Plus the **general (non-commodity) corporate-profit → dividend → property-income cycle**, partly proxied (see §2).

---

## 2. Current AUSPAC state (precise)

**Already live (the audit's "property income feeds nothing" is STALE):**
- Consumption loads a property-income leg: `… + b_HtM_pr·(prop_H_real_gap − yhat_au) + …` (`au_pac.mod:1728`, `b_HtM_pr=0.05`).
- `prop_H_real_gap = rho_prop·(-1) + alpha_prop_y·yhat_au(-1) + alpha_prop_ph·ph_gap(-1) + alpha_prop_i·(i_gap/100)` (`:2859`; `rho_prop=0.644`, `alpha_prop_y=0.377`). "Property income = dividends + imputed rent + net interest received", GDI share `w_sav_P=0.129`.
- So the **general** profit→dividend cyclicality IS partly captured — via the `alpha_prop_y·yhat_au` proxy (dividends rise in booms).

**The precise gap:**
1. `prop_H_real_gap` loads `yhat_au`, `ph_gap`, `i_gap` — **NOT `pcom_gap`**. Verified: `gni_gap` is the *only* equation where `pcom_gap` meets income, and it feeds nothing. So the **commodity/ToT profit windfall never reaches household dividend income or consumption** — only foreign dividends (a), tax (b), and mining capex (c) see it.
2. No explicit **aggregate GOS / corporate-profit / factor-income-split** variable exists (only the mining quasi-rent `s_rent_m`). The profit→dividend cycle is `yhat`-proxied inside `prop_H`, not structural.

---

## 3. The AU foreign-ownership mute (why this looks small — and why that's correct)

Magnitudes (per **10pp** commodity gap; `w_x=0.25`, `w_x_res=0.513`, `phi_fo=0.70`):
- Mining export windfall ≈ `w_x_res·w_x·pcom` = **1.28 pp-GDP**.
- **~0.90 pp leaks abroad** as foreign dividends (`phi_fo=0.70`) — the canonical "the mining boom barely lifted household income because the mines are foreign-owned" result, and the *income-recession* mechanism (2012-16 bust: GNI fell far more than GDP).
- Domestic residual ~0.38 pp → company tax (~15% of the windfall via `chi_cit+chi_roy`) + retained earnings (reinvested, channel c) + domestic dividends.
- Household domestic dividends ≈ **0.10–0.15 pp-GDP**, much of it to **superannuation** (illiquid, MPC≈0).
- × `b_HtM_pr=0.05` → consumption effect ≈ **0.006–0.008 pp per 10pp commodity** in normal times.

★ **So the household-income ToT channel is genuinely SMALL — by AU structure, not by omission.** Its value is (i) completeness/faithfulness, (ii) the **commodity-bust / income-recession scenario** where the persistent national-income hit matters, (iii) honesty about where the windfall goes (abroad + government + capex, not households).

---

## 4. Architecture: why `lambda_toti` was zeroed and why `prop_H` routing is safe

- `lambda_toti·tot_gap` (the **direct** ToT→consumption term, `:1728`, =0) was zeroed because `tot_gap` is **persistent** → a persistent gap drifts the consumption *level* → breaks gap-reversion / LR neutrality.
- `prop_H_real_gap` is a **stationary AR(1)** (`rho_prop=0.644`) → mean-reverts → **no level drift**. Routing the windfall through `prop_H` (not the direct `tot_gap`) is **BK-safe** and reuses the live consumption leg. This is the key reason the channel can be added now where `lambda_toti` couldn't.

---

## 5. Options

### Option A — ToT windfall → `prop_H_real_gap` (cheap; RECOMMENDED)
Add a commodity term to the existing stationary property-income gap:
```
prop_H_real_gap = … + alpha_prop_com · (1 − phi_fo) · (w_x_res·w_x·pcom_gap)   // domestic-retained mining dividend
```
- `(1−phi_fo)` nets the foreign leakage already in `inc_out_gap`; `alpha_prop_com` (≈ domestic payout × non-super share) estimated on ABS data (expect small, possibly weak t).
- Stays stationary, BK-safe; `prop_H` is **not a belief-VAR state** (documented seam) → **likely no belief/h_pac regen** → cheap.
- Effort: 1 parameter + estimation + a gate. ~half a day.

### Option B — explicit GOS / factor-income split → dividend chain (fuller; lower priority)
Build an aggregate **GOS** object (GDP − compensation of employees − net taxes on production) and a structural dividend chain:
```
GOS_gap → corporate tax → retained earnings (payout ratio ρ_div) → dividends
        → household property income (net of foreign-owned share) → consumption
```
- Makes the profit→dividend cycle **structural** (replaces the `alpha_prop_y·yhat` proxy with an actual profit share + payout ratio).
- Captures BOTH the commodity windfall AND the general corporate-profit cycle in one consistent block.
- Cost: a new factor-income identity + a dividend/payout equation + a foreign-ownership split on aggregate (not just mining) dividends; identification on ABS income-side data; BK re-verify. **Several days.**
- Payoff over Option A is **modest given the AU foreign-ownership mute** — the structural detail mostly refines a channel that is small either way. Pursue only if a profit-share / labour-share or a detailed income-side scenario is wanted.

---

## 6. Data (ABS, income side)
- **ABS 5206 Table 7** (income account): GOS (total + by sector), compensation of employees, gross mixed income → the factor-income split for Option B.
- **ABS 5206 household income account**: property income *receivable* by households (dividends, interest, rent) → the dependent variable for estimating `alpha_prop_com`/the dividend chain.
- **ABS 5302 (BoP) primary income**: foreign dividend *outflows* → validates `phi_fo=0.70` and the foreign-leakage split.
- **ABS 5204** (annual, industry GOS) → mining GOS share, retention/reinvestment ratio.

## 7. Reference treatment
- **MARTIN**: a ToT → real national income → consumption channel (real income, not just GDP, drives household spending) — the closest peer to Option A/B.
- **PEER-B**: Ando-Modigliani consumption error-corrects to permanent income that **includes property income**; richer income side than AUSPAC's reduced-form `prop_H`.
- AUSPAC's `prop_H` AR(1) is a lighter reduced form of what both AU peers carry structurally.

## 8. Recommendation
1. **Do Option A** — add the domestic-retained commodity windfall to `prop_H_real_gap`, estimate `alpha_prop_com` on ABS property income vs commodity prices. Cheap, BK-safe, faithful, and finally lets the *income-recession* scenario transmit to households. Expect a **small** IRF change (correctly muted by foreign ownership) — the point is presence + scenario fidelity, not magnitude.
2. **Scope but defer Option B** — the explicit GOS/factor-income block is the "right" structural form and matches MARTIN, but the AU foreign-ownership mute means the gain over Option A is modest; do it only if a profit-share / income-distribution analysis is on the agenda.
3. **Honest framing for the paper:** AUSPAC already captures the *national-income* ToT effect (`gni_gap`) and its *foreign leakage* (`inc_out_gap`); the addition routes the **small domestic dividend residual** to households. The dominant ToT transmission in AU remains the **real** mining-output/investment and **fiscal** (royalty/CIT) channels, which are already live — the household-dividend leg is the missing-but-minor completion.

**One-line:** the channel is real, currently broken only at the `pcom → prop_H_real_gap` link, cheaply and safely fixable via the stationary property-income gap (Option A); a full GOS→dividend block (Option B) is the structural version but yields little extra because AU's mining profits mostly go abroad, to government, or back into mines — not to households.

---

## 9. SHIPPED — Option A (2026-06-23)

**Estimation** (`data/estimate_prop_income_commodity.m`): regressed the HP-gap of real ABS-5206 household property income on the ABS-6457 commodity export-price gap (ores+coal), 1990–2019 (covers the full mining boom+bust).
- **Dividends-specific** (`A85125535L`): sum loading over lags 0–4 = **+0.009**, R²=0.08, F **insignificant**.
- **Total property income**: +0.005 to +0.021 depending on vintage, **fragile** (one weakly-significant spec).
- ⇒ **Weakly identified, small, sign-consistent with theory** — the AU foreign-ownership mute showing up directly: even across the boom+bust, household property income barely co-moves with commodity prices (the windfall goes abroad / to super / to government / to mining capex, not to household dividends). Per the doctrine (calibrate when weakly identified), `alpha_prop_com` calibrated to the dividend-specific estimate.

**Implemented** (`au_pac.mod`): `prop_H_real_gap += alpha_prop_com·(pcom_gap(-1)/100)`, `alpha_prop_com=0.01`.
- Estimated on the **household** series ⇒ foreign leakage already netted (no extra `(1−phi_fo)` factor — corrects the §5 Option-A formula).
- `prop_H` is stationary (AR(1)) and **not a belief-VAR state** ⇒ no level drift, **no belief/h_pac regen** (cheap, as scoped).

**Result:** a 10% commodity boom now lifts `prop_H_real_gap` ≈ **+0.33%** (was 0) → consumption via `b_HtM_pr` (`dln_c` ≈ +0.02), i.e. ~**+0.04pp of GDP** household income — within the §3 foreign-ownership-muted estimate. **Monetary IRF bit-identical** (commodity is exogenous to the monetary shock); all 3 regimes PASS. Small but present — exactly the faithful AU result, and the commodity-bust income-recession now transmits to households.

**Option B (explicit GOS/dividend block) NOT pursued** — the empirical mute confirms the structural build would refine a channel that is genuinely tiny; deferred unless a profit-share/income-distribution analysis is wanted.
