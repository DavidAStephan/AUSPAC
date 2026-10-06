# ECB-MC App E/F Gap-Closure — Complete Execution Workflow (all tiers)

**Ordered, end-to-end workflow to close every remaining ECB-MC Appendix E/F gap in the live `main` model.** Derived from the 2026-06-20 gap audit (`ECBMC_APPENDIX_EF_vs_LIVE_MAIN_2026-06-20.md`). Sequenced by **recommendation (value × feasibility), tier-tagged**.

Date: 2026-06-20 · Composes with (does NOT duplicate): `NEXT_PROJECT_nominal_PQ_migration_2026-06-17.md` (nominal-P·Q programme), `ECB_BASE_ALIGNMENT_ROADMAP_2026-06-15.md` (Layers A–E), `LEVELS_MIGRATION_EXECUTION_PLAN_2026-06-18.md` (levels), `GOVERNMENT_STAGE3_DEBT_RULE_SCOPE_2026-06-15.md` (fiscal debt rule), `WEALTH_INCOME_CONSUMPTION_LAYERS_CD_SCOPING_2026-06-19.md` (Layers C/D).

---

## 0. Conventions (read once)

**Per-item template:** ECB-MC ref · Now (live state) · Build (concrete steps) · Coeff (impose/estimate/calibrate) · Data · Gate · Effect · Risk/Deps.

**Universal gate (every item):** `/Applications/MATLAB_R2026a.app/bin/matlab -batch "cd dynare; run('check_bk.m')"` must pass all **3 regimes** (REGIME=0 VAR / 1 full-MCE / 2 HYBRID) — both gates: `max|eig(T)|≤1` with the gap reverting, and the forward gate `n_exp==nfwd`. **Pattern:** land bit-identical *infrastructure* first (new var + de-drift companion, param=0), verify, then flip the param to its live value in a second atomic commit. This is the project's proven de-risking move (levels Phases 0–3, consumption Layers A–D).

**Coefficient policy (RETIRED "nothing calibrated" rule):** IMPOSE theory targets (cointegrating elasticities), ESTIMATE speeds/SR dynamics on AU data (MATLAB estimators, `run_port_regression` gate), calibrate only where unidentified (with an RBA/literature anchor + a `// FLAG` comment).

**The recurring WALL (governs all of Phase 6/7):** a stationary reverting GAP (SS=0) cannot host an I(1) revaluable NOMINAL STOCK. Any item that needs a true nominal level either (a) rides the native trending-I(1) hub already built (`ln_YEN/…`, BGP-constrained), or (b) is blocked at order 1 and is a forward-regime / order≥2 re-architecture decision. Do not "just wire in" a nominal stock against a gap — it permanently shifts under shocks and breaks reversion (this is why `kappa_nfa=0`, the HYBRID nominal-CA blows +1136%, etc.).

**Risk / value / effort legend:** risk LOW/MED/HIGH (BK-breakage probability); value HIGH/MED/LOW (ECB-BASE-alignment × AU-materiality); effort S/M/L (≈ ½-session / 1–2 sessions / multi-session programme).

---

## 1. Recommended execution sequence (the master order)

| # | Phase / item | Tier | Self-contained? | Depends on | Risk | Value | Effort |
|---|---|---|---|---|---|---|---|
| **W1** | **Housing block upgrade** (price level target + user costs) | **1**+2 | ✅ yes | — | MED | **HIGH** | M–L |
| **W2** | **Household deposit/savings rate** (standalone rate) | **1** | ✅ yes | — | LOW | **HIGH** | S |
| **W3** | **Labour-supply margins** (trend hours + participation wire-in) | 3 | ✅ yes | — | LOW | MED | S |
| **W4** | **GDP-deflator activity Phillips** (test → likely document) | 3 | ✅ yes | — | LOW | MED | S |
| **W5** | **Sovereign debt→spread→activity** (= Govt Stage 3.2) | 2 | mostly | financing block (exists) | MED | MED | M |
| **W6** | **Nominal-P·Q / SFC backbone** (income closure, nominal DIN/wage-bill, fin-wealth stock, inventory closure, the order-1 go-live) | 3 | ❌ programme | DECISION GATE | HIGH | MED | **L** |
| **W7** | **Gated channels unlocked by W6** (NFA→income loop, deposit net-interest, property-income flow) | 2/3 | ❌ | **W6** | HIGH | MED | M |
| **W8** | **TIER-4 polish** (HICP level-ECs, per-leg GST, DSR asset leg, estimate trade params, inventory speed) | 4 | ✅ each | partly W2/W6 | LOW | LOW | S each |

**Ordering rationale (value × feasibility, the project's own principle):** the two genuine self-contained NEW builds with the highest substantive payoff — **housing (W1)** and the **deposit rate (W2)** — go first; they need no backbone and close real AU transmission channels. The cheap Tier-3 "wire-in" quick wins (**W3, W4**) follow because they're near-zero-risk and partly clear the supply/price side. The heavier, architectural, or data-gated work (**W5 debt→spread**, **W6 the nominal/SFC backbone programme**) comes last and behind decision gates, because W6 hits the documented **order-1 ceiling** and W7 is hard-blocked on it. *Strict-tier note:* a purist tier order would move **W5 (Tier 2) ahead of W3–W4 (Tier 3)**; it sits later here only because it is optional/data-gated for AAA Australia (low AU value).

```
DEPENDENCY GRAPH
  W1 ─┐
  W2 ─┼─► (independent, do in parallel/any order)
  W3 ─┤
  W4 ─┘
  W5  ── needs the (already-built) report-only financing block; otherwise standalone
  W6  ── DECISION GATE (order-1 ceiling): route (a) order≥2 production solve, or (b) forward-regime trending-dd re-arch (ECB-BASE Layer D)
        │
        ├─► W7.1 NFA→household income loop      (was kappa_nfa=0)
        ├─► W7.2 deposit→net-interest-income    (completes W2)
        └─► W7.3 property-income FLOW (GOS/dividends)
  W8  ── opportunistic; W8.x deposit-asset-DSR leg needs W2; W8.x inventory-trend needs nothing
```

---

## 2. PHASE W1 — Housing block upgrade  ·  TIER 1 (+ bundled TIER 2/4)  ·  value HIGH

The single largest *substantive* structural gap, and self-contained. Bundle the three housing items into one coherent block upgrade (they share data + the house-price equation).

### W1.1 — House-price cointegration LEVEL target (`DE_OS_RPPD`)  ·  TIER 1 · risk MED · effort M

- **ECB-MC:** `DE_S_RPPD` PAC-EC to structural target `DE_OS_RPPD = β·log(DE_HH_DIR / DE_SKHR) + β·log(DE_HH_U_IHR)` (real disposable income per dwelling-stock + composite real user cost), ecb 443–448.
- **Now:** `dln_ph` is reduced-form growth (`rho_ph·dln_ph(-1) + alpha_ph_y·yhat_au(-1) + alpha_ph_r·real-rate − lambda_ph·ph_gap(-1) + alpha_ph_hd·hd_gap(-1)`); `ph_gap` is a RW that reverts to **0** (smoothed trend). **No household-income term and no stock ratio anywhere in the block.**
- **Build:**
  1. Add a structural house-price target var `ph_eq` (deviation form): `ph_eq = β_y·(yh_inc_gap − k_dw_gap) + β_uc·uc_h_gap`, where `yh_inc_gap` = real household disposable-income gap (reuse/extend `wt_H_real_gap + tr_H_real_gap + prop_H_real_gap` already in the model, or a dedicated `ydh_gap`), `k_dw_gap` = dwelling-stock gap (from `ln_K_dw`, already live), `uc_h_gap` = the composite housing user-cost gap from **W1.2**.
  2. Replace the trend-reversion in `dln_ph`: swap `− lambda_ph·ph_gap(-1)` for an **error-correction to the target** `− lambda_ph·(ph_gap(-1) − ph_eq(-1))`, so house prices now revert to a fundamentals-pinned LEVEL, not zero.
  3. Keep `hd_gap` (population − dwelling-stock pressure) as the SR forcing it already is.
- **Coeff:** IMPOSE `β_y`, `β_uc` to literature/RBA housing-model anchors (long-run income elasticity of real house prices ≈ 1–1.5, stock elasticity ≈ −1; user-cost semi-elasticity from RBA MARTIN/Saunders-Tulip). ESTIMATE the EC speed `lambda_ph` (currently 0.19) on AU data. The β's are unidentified on AU short samples → calibrate-with-anchor + `// FLAG`.
- **Data:** real household disposable income (ABS 5206 Table 20, gross disposable income; deflate by the consumption deflator already in-model); dwelling stock (ABS 5204 net capital stock — dwellings, or already-derived `ln_K_dw`); house-price index (already `ph`). Confirm exact ABS tables against the `data/` pipeline.
- **Gate:** bit-identical first (add `ph_eq` with `lambda_ph` unchanged on the OLD `ph_gap` target, β's = 0 → identical), then flip to the EC-to-`ph_eq` form. Watch `ph_gap` reversion under a population/income shock — it must still revert (now to `ph_eq`, which itself is a bounded gap composite → safe).
- **Effect:** income/population shocks now pin a new house-price LEVEL → revives the housing-wealth→consumption channel (just wired into `c_hat`, currently fed by a trend-reverting `ph_gap`), the collateral channel, and the CPI rent leg (`pi_Q_dw`). Expect a monetary-shock house-price trough to deepen/persist modestly.
- **Risk/Deps:** MED — it converts a guaranteed-reverting RW into an EC-to-composite; safe as long as `ph_eq` is a bounded gap (it is). Bundles with W1.2 (needs `uc_h_gap`). No backbone dependency.

### W1.2 — Composite real housing user cost incl. housing tax (`DE_HH_U_IHR`)  ·  TIER 2 · risk LOW · effort S

- **ECB-MC:** `DE_HH_U_IHR = 400·(0.034 + L_IHN/400 − EHIC/400 + S_TIH/4 − Q16_S_RPPD·0.4/100)` = mortgage rate − expected inflation + **housing tax `S_TIH`** − expected capital gain, ecb 453–454.
- **Now:** no composite; only a real-rate gap `alpha_ph_r·((i_gap − pi_au_gap)/100)` in `dln_ph`, and the cap-gain momentum `c_eg·dln_ph(-1)` relocated to residential *investment*. **No housing-tax term.**
- **Build:** add `uc_h_gap = (i_lh − pibar_au) − pi_au_gap + tau_prop_gap − c_eg_h·dln_ph(-1)` (mortgage rate `i_lh` already live; expected cap-gain reuses the `c_eg` object). Add a property-tax-rate gap `tau_prop_gap` (AR(1) + shock `eps_tau_prop`) as a new fiscal lever. Feed `uc_h_gap` into both `ph_eq` (W1.1) and, optionally, the residential-inv target (W1.3).
- **Coeff:** IMPOSE the user-cost identity weights (they're an accounting identity, not free); ESTIMATE nothing new except possibly `c_eg_h`; calibrate `tau_prop_gap` persistence.
- **Data:** mortgage rate (already `i_lh`, anchored on RBA F-tables); property/land tax + stamp-duty revenue (ABS 5506 Taxation Revenue, state property taxes; or ABS 5512 GFS) as a share of dwelling value — for the steady-state `S_TIH` level and the shock.
- **Gate:** standard; `tau_prop_gap` is a new exogenous AR(1) gap → trivially BK-safe (leaf).
- **Effect:** adds a genuine MP→housing user-cost lever and a property-tax/stamp-duty fiscal channel into house prices (a real RBA/Treasury transmission node). LOW IRF risk.
- **Risk/Deps:** LOW. Prerequisite input for W1.1; do them together.

### W1.3 — Residential-investment composite long-rate user cost (`DE_HH_U_IHR2`) + Tobin-Q into the target  ·  TIER 4 · risk LOW · effort S

- **ECB-MC:** `DE_HH_OIHR` cointegrates GDP + user-cost `DE_HH_U_IHR2` (long-rate − expected relative-price growth) + Tobin-Q, ecb 773–780.
- **Now:** `ih_hat` is a generic cyclical aux-VAR (`a_ih_y·output + a_ih_i·rate + a_ih_pi·inflation + a_ih_u·slack`); Tobin-Q (`b_ph_ih`) and cap-gain sit in the *diff* equation, not the cointegrating target.
- **Build:** move the user-cost (reuse `uc_h_gap` from W1.2, long-rate variant on `i_10y`) and a Tobin-Q level term into `ih_hat`'s cointegrating target; leave SR momentum in the diff eq.
- **Coeff:** ESTIMATE the target loadings (AU data identifies residential-inv-on-output/rate); impose nothing.
- **Gate/Effect/Risk:** standard, LOW. Cosmetic-to-modest; bundle with W1 since it reuses `uc_h_gap`. Skippable if W1.1/W1.2 already deliver the housing story.

---

## 3. PHASE W2 — Household deposit / savings rate  ·  TIER 1  ·  risk LOW · value HIGH · effort S

The one missing rate in the cascade; AU-material (large deposit/offset balances). Build the **rate** now; its income-channel value (W7.2) waits for the SFC backbone.

- **ECB-MC:** `DE_HH_L_DEP = STN·(1−w) + DE_YRB_10Y·w + DE_HH_SL_DEP`; spread `DE_HH_SL_DEP` AR(1) + exp-GDP-gap, ecb 345–354. Load-bearing via household net-interest-income `DE_HH_B_IRN` (mortgage-minus-deposit spread), ecb 697.
- **Now:** NONE (grep: no deposit/`i_dep`/savings-rate). Liability-side proxy `DSR_gap` uses the mortgage rate only.
- **Build:** mirror the existing retail-rate cascade (`i_lh`/`i_LB_firms`/`i_BBB`). Add `i_dep` (level/gap) = `omega_dep·i_au + (1−omega_dep)·i_10y + spread_dep`, with `spread_dep` an AR(1) (+ optional small cyclical leverage/`yhat` term, like `s_LB_firms`). Add `eps_dep` shock. Declare `i_dep` and wire NOTHING structural yet (report-only leaf) — it becomes load-bearing in W7.2.
- **Coeff:** ESTIMATE `omega_dep`, `spread_dep` persistence, and the steady-state deposit-minus-cash spread on RBA data (deposit-rate pass-through is well-identified). Imposed: none.
- **Data:** RBA retail deposit rates — at-call/online savings + term-deposit (RBA Table F4/F8); cash-rate already in-model. Pass-through β from a simple OLS of Δdeposit on Δcash.
- **Gate:** trivially BK-safe (a new AR(1) rate leaf reading existing rates). Bit-identical to live IRFs (nothing reads it yet).
- **Effect:** none yet (report-only); unlocks the net-saver income effect in W7.2.
- **Risk/Deps:** LOW. Standalone. Its payoff is realized only when W7.2 nets it into household income — but building the rate now is cheap and removes the cascade gap immediately.

---

## 4. PHASE W3 — Labour-supply margins wire-in  ·  TIER 3  ·  risk LOW · effort S

Both are *built but report-only/gated* — "wire-in", not "build-from-scratch."

### W3.1 — Trend-hours target + hours EC (`DE_C_LNH` → `DE_T_C_LNH`)
- **ECB-MC:** actual hours `DE_C_LNH` error-correct to a slow trend-hours level `DE_T_C_LNH`, ecb 497–524.
- **Now:** `h_gap` is an output-gap accelerator (`rho_h·h_gap(-1) + alpha_h_y·yhat_au(-1)`), no trend-hours target, report-only.
- **Build:** add exogenous trend-hours `h_star`/`dln_h_star` (mirror `u_star_gap`), respec `h_gap` as `− lambda_h·(h_level(-1) − h_star(-1)) + alpha_h_y·yhat_au(-1)`. Optionally wire `h_gap` into the labour-input/potential-employment identity so hours-vs-heads adjustment becomes live.
- **Coeff:** ESTIMATE `lambda_h`, `alpha_h_y` (ABS 6202 average hours); impose the trend.
- **Data:** ABS 6202 monthly hours worked / average hours.
- **Gate/Risk:** LOW (mirrors the proven `u_star_gap` pattern). Effect small unless wired into the live labour input.

### W3.2 — Participation into the live labour block (`DE_T_R_LFP` / `DE_R_LFP`)
- **ECB-MC:** trend participation feeds potential AND `DE_T_LNN`; actual participation error-corrects with a discouraged-worker u-gap term, ecb 506–523.
- **Now:** the discouraged-worker term exists (`alpha_lfp_u=−0.15`) but `lfp_gap` feeds only report-only `u_meas_rep`; the live identity `u_gap=−ln_n_level` sets `ln_LF_gap=0`; no trend-participation in potential.
- **Build:** (i) set `ln_LF_gap = lfp_gap` (or a fraction) so participation re-enters the live unemployment identity; (ii) optionally add trend participation into the potential-employment `dln_n_star_bar`.
- **Coeff:** the discouraged-worker speed is already estimated; ESTIMATE the participation-trend loading if added.
- **Gate/Risk:** LOW-MED — re-opening `ln_LF_gap` changes the live `u_gap`; verify the unemployment IRF still reverts under all 3 regimes. This is the highest-value of the two (it makes the unemployment gap respond to participation, an AU-relevant margin).

---

## 5. PHASE W4 — GDP-deflator activity Phillips  ·  TIER 3  ·  risk LOW · effort S

- **ECB-MC:** `DE_A_YED` behavioural Phillips: wage gap + **0.4286·output gap** + import price + anchor, ecb 920–931.
- **Now:** `piQ` is a pure Divisia aggregation IDENTITY; the (flat, AU-estimated) output-gap slope is routed entirely to the wage Phillips `pi_w` + the belief companion `b_pi_au_gap`.
- **Build (test-first):** add a *reporting* GDP-deflator Phillips `piQ_phil_rep` = wage-gap + `theta_yed·yhat_au` + import-price + anchor, estimate `theta_yed` on AU data, and COMPARE to the ECB 0.4286. Decision: if AU identifies a meaningful slope, route a portion onto `piQ` live; if it confirms flat (the existing AU finding), **document as a justified divergence (ECB-BASE Layer E)** and stop.
- **Coeff:** ESTIMATE `theta_yed` (this is the whole point — let AU data speak; do NOT impose the ECB 0.4286 against a flat estimate — that's the kappa_w lesson).
- **Data:** already in-model (GDP deflator `piQ`, output gap `yhat_au`, wage gap, import price).
- **Gate/Risk:** LOW (reporting var first). Likely outcome: confirms the AU flat-Phillips and converts an open "gap" into a *documented* divergence — which is itself a deliverable (it removes the item from the gap list with evidence).

---

## 6. PHASE W5 — Sovereign debt → spread → activity  ·  TIER 2  ·  risk MED · effort M  ·  = Government Stage 3.2

Optional / data-gated (AAA Australia). The SFC financing plumbing already exists (report-only `b_G`/`w_G`/`i_G`). This is **Govt Stage 3.2** in `GOVERNMENT_STAGE3_DEBT_RULE_SCOPE_2026-06-15.md` — execute per that doc's BK/risk + data sections; summarized here for sequencing.

- **ECB-MC:** country premium `DE_CP_10Y` on debt/GDP (`DE_DB2YEN_DM`) + deficit/GDP (`DE_DF2YEN`) + GDP variance → sovereign yield `DE_YRB_10Y = U2_OIS_10Y + DE_CP_10Y`, which anchors EVERY retail rate, ecb 297–359.
- **Now:** the cascade anchors on `i_10y` with only a cyclical term premium `tp`; zero debt/deficit terms; `i_G` carries no premium; `kappa_debt` routes debt→transfers not debt→spread.
- **Build:** add a sovereign-premium term `cp_gap = phi_db·(w_G(-1) − w_G_ss) + phi_df·deficit_gap` and feed it into `i_10y` (and/or a dedicated `i_GRB`), so `w_G` (already live in the report-only financing block) now moves borrowing costs → investment user cost / consumption.
- **Coeff:** calibrate `phi_db`, `phi_df` to a small AU/AAA anchor (AU sovereign spread is tiny → small loadings; literature: ~1–4 bp per pp debt/GDP). Unidentified on AU → calibrate + `// FLAG`.
- **Data:** AU general-government debt/GDP and deficit/GDP (ABS 5512 GFS / AOFM); 10y AGS yield (RBA F2).
- **Gate:** the danger is `w_G` permanently shifting under shocks (same WALL). Per Stage 3.2: keep the debt-stabilising transfer rule (`kappa_debt`) ON so `w_G` reverts, THEN add the small premium; verify all 3 regimes revert. MED risk.
- **Effect:** a live fiscal-sustainability / debt-premium channel. Small for AAA Australia — hence Tier 2 and placed after the cheap wins.
- **Risk/Deps:** MED. Needs the financing block reverting (it does, via `kappa_debt`). Mostly self-contained; does NOT need the full nominal backbone.

---

## 7. PHASE W6 — The nominal-P·Q / SFC backbone  ·  TIER 3  ·  risk HIGH · effort L  ·  DECISION GATE

This is a *programme*, not a single change, and it is governed by the documented **order-1 ceiling** (`NEXT_PROJECT_nominal_PQ_migration` Phase 2): the native nominal hub (`ln_YEN/…`) is built and BGP-consistent, but **endogenous shares cannot re-weight aggregation at order 1** — the Divisia reweighting term is identically zero at order 1. So "make the hub load-bearing" is NOT a wiring task; it is an architecture decision (W6.5). Items W6.1–W6.4 are the *accounting hooks* that can be built bit-identically now and become live only after W6.5.

> **DECISION GATE (ratify before starting W6):** choose the route to a load-bearing nominal hub —
> - **Route (a):** make the **order≥2 (pruned) solve the production path** so the existing Divisia reweighting term goes live. Cheapest code, but changes the solution concept for all IRFs and re-opens moment/gate calibration.
> - **Route (b):** the **forward-regime trending-dd re-architecture** (`trend_component_model`, ECB-BASE roadmap **Layer D**) — the most faithful, highest-effort, re-architects the saddle. 
> Until this gate is taken, W6.1–W6.4 ship as bit-identical infrastructure and W7 stays blocked.

### W6.1 — Income-side / operating-surplus closure (`DE_GOSMIN`)
- ECB `DE_GOSMIN = YEN − CEN − TIN` (income approach), ecb 96. Build a report-only nominal income identity off the live nominal hub (`ln_YEN`) and the (new) nominal wage bill (W6.2): `GOS_rep = ln_YEN − wage_bill − TIN`. Bit-identical (report-only leaf). The accounting hook the gated SFC loops need.

### W6.2 — Nominal disposable-income (`DE_HH_DIN`) + nominal wage bill (`DE_WAN`) + self-employment (`DE_LSN`)
- ECB `DE_WAN = C_WAN·LEN` (wage × employees), `DE_HH_DIN = DINL+DINT+DINP`, employees `DE_LEN = LNN − LSN`, ecb 273–278/896–905/501–505. Build `wage_bill = ln_N_eff (or ln_N) + comp_per_head_level`, a nominal `ln_DIN` off the three already-live income gaps (`wt_H`/`tr_H`/`prop_H`) × the hub deflators, and a self-employment split `ln_N_se` (ABS 6202 status-in-employment). All **report-only first** (deviation form already carries the behavioural content via `c_hat`/`s_H_gap`; this is accounting completeness + the hook for W7). Per the D5 comment, this adds no behavioural channel until W7.
- **Data:** ABS 5206 (compensation of employees, GOS, mixed income, gross disposable income); ABS 6202 (employees vs self-employed).

### W6.3 — Full financial-wealth REVALUATION stock (`DE_HH_FWN` / `DE_HWN`)
- ECB `DE_HH_FWN` = yield/price-revalued lag (`0.593 + 0.067·YRB + 0.162·CB + 0.178·COE`) + net lending; `DE_HWN` = dwelling-stock × house-price + IHN − CFK, ecb 962–965. This needs a true I(1) nominal stock → **WALL-blocked at order 1**; it rides the trending hub only after W6.5 route is taken. Until then, the live reverting `fwstock_gap`/`wealth_gap` (already economically signed correctly, `alpha_fw_i=−0.675`) is the documented stationary stand-in.
- **Data:** ABS 5232 financial accounts (household financial assets by instrument + revaluations).

### W6.4 — Inventory nominal-residual closure (`DE_IVN`) + trend stock/GDP ratio (`DE_T_Y_SIVR`)
- ECB closes nominal GDP with `DE_IVN` as the residual and error-corrects the stock to a slow trend ratio, ecb 110/462–464. AUSPAC's `iv_stock` (now live, ECB `DE_SIVR` form) reverts to a fixed **0** ratio with a **calibrated** `lambda_iv=0.20`. Two parts: (i) **cheap now (TIER-4, can pull forward)** — estimate `lambda_iv` on ABS-5206 inventory data and give the stock a slow trend ratio target; (ii) **backbone** — the nominal-residual closure rides the hub (post-W6.5).

### W6.5 — The endogenous-share GO-LIVE (the actual "load-bearing" flip)  ·  ECB-BASE Layer D
- Execute the route chosen at the DECISION GATE. This is the move that finally lets nominal shares re-weight the GDP deflator + aggregation and makes the whole hub + W6.1–W6.4 load-bearing. **HIGH risk, L effort.** Sequence per `NEXT_PROJECT_nominal_PQ_migration` Phase 3 + `ECB_BASE_ALIGNMENT_ROADMAP` Layer D.

---

## 8. PHASE W7 — Gated channels unlocked by W6  ·  TIER 2/3  ·  risk HIGH · effort M

Hard-blocked on W6 (they need the nominal/SFC backbone + a reverting stock). Do NOT attempt before W6.

### W7.1 — NFA → household income loop (`kappa_nfa`)  ·  = Full Layer D
- ECB `DE_HH_B_IRN` nets foreign-asset interest into disposable income, ecb 694–698. AUSPAC analog is wired but `kappa_nfa=0` (reversion-unsafe: `nfa_gdp` shifts +5.14%@100bp). Re-open ONLY once W6 provides a stationary NFA or the nominal stock rides the hub, per `WEALTH_INCOME_CONSUMPTION_LAYERS_CD_SCOPING` §2.3 (the D2 competitiveness stabiliser `alpha_s_nfa` is now live and is the prerequisite that was missing). Re-estimate the MPC; flip `kappa_nfa` only if it reverts under all 3 regimes.

### W7.2 — Deposit-rate net-interest-income completion (finishes W2)
- Net the mortgage-minus-deposit spread `(i_lh − i_dep)` into the nominal household-income identity (W6.2) → the net-saver income effect. Makes the W2 deposit rate load-bearing. Needs W6.2.

### W7.3 — Property-income FLOW (imputed rent `DE_HH_GOS`, dividend EC `DE_HH_C_DDR`)
- Replace the single reduced-form `prop_H_real_gap` with a structured imputed-rent flow off the dwellings VA block (`pi_Q_dw` already produces rent on the supply side) + a dividend EC. Needs W6.1/W6.2. LOW-MED value (AU-data-rejected the MPC — `beta_cp=0`), so lowest priority within W7.

---

## 9. PHASE W8 — TIER-4 polish (opportunistic; each self-contained)

| Item | ECB-MC | Build | Coeff | Data | Risk |
|---|---|---|---|---|---|
| **Inventory speed estimation** (pull-forward from W6.4i) | `DE_SIVR` EC speed | estimate `lambda_iv` (now calibrated 0.20) + slow trend ratio | ESTIMATE | ABS 5206 changes-in-inventories / 5204 level | LOW |
| **HICP sub-component level-ECs** | `DE_HEG/HIF/HEF` PAC-EC to price LEVELS | give `pi_au_energy/food/core` own level-EC + own indirect-tax pass-through (today static report-only mixes) | ESTIMATE | ABS 6401 by component | LOW |
| **Per-leg indirect-tax (GST) pass-through** | `DE_GO_R_TIN_*` per leg | thread `tau_GST_gap` through energy/food/core/YED separately (today one aggregate term in `pi_c`) | impose identity | — | LOW |
| **DSR asset/deposit leg** | `DE_HH_B_IRN` net | add the deposit-asset side to `DSR_gap` (today liability-only) | ESTIMATE | needs W2 `i_dep` | LOW |
| **Estimate calibrated trade params** | — | re-estimate / tighten `b3_x` (=0.10 imposed), `gamma_x` (=0.4), `alpha_s_nfa` (=0.002) as AU data allows | ESTIMATE where identified | ABS 5302/5368 trade | LOW |

---

## 10. Data appendix (series needed, by item)

| Item | Series |
|---|---|
| W1 housing | ABS 5206 household gross disposable income; ABS 5204 dwelling net capital stock (or live `ln_K_dw`); ABS 6416 house-price index (live `ph`); ABS 5506/5512 property & land tax revenue |
| W2 deposit rate | RBA Table F4/F8 retail deposit rates (at-call savings, term deposit); RBA cash rate (live) |
| W3 labour | ABS 6202 average hours worked; participation rate; status-in-employment (employees vs self-employed) |
| W4 GDP-deflator Phillips | in-model only |
| W5 debt→spread | ABS 5512 GFS / AOFM debt & deficit/GDP; RBA F2 10y AGS yield |
| W6 backbone | ABS 5206 (CoE, GOS, mixed income, disposable income); ABS 5232 financial accounts (household assets by instrument + revaluations); ABS 5206/5204 inventories |
| W7 NFA/property | ABS 5302/5352 BoP/IIP; ABS 5232 dividends/property income |

---

## 11. Scope boundary — what this workflow deliberately does NOT do (ECB-BASE Layer E: documented justified divergences)

Keep these as ECB-MC differences, do NOT force toward ECB-MC (they are correct AU adaptations):
- The **active RBA Taylor rule + endogenous AUD/UIP** (ECB has exogenous union rate + exogenous FX) — AUSPAC-richer inversions.
- The **FX/`s_gap` as primary transmission channel**, anchored to ECB-(RE)BASE WP2965, not ECB-MC App E.
- **Intra/extra-euro-area destination splits** — no AU analogue (single rest-of-world).
- The **4-sector F2 production hybrid** (mining/non-market/dwellings/agriculture) vs ECB's single Cobb-Douglas — deliberate.
- The **leverage-accelerator** corporate-spread driver (wp1044) vs ECB's expected-GDP-gap.
- A confirmed **flat AU producer-price Phillips** (the likely W4 outcome) — document, don't impose the ECB slope.

---

## 12. One-line status target after each phase

- **After W1:** housing block ECB-faithful (price level cointegration + user costs) — the biggest substantive gap closed.
- **After W2:** the rate cascade is complete (deposit rate exists).
- **After W3–W4:** labour margins live; GDP-deflator Phillips resolved (built or documented-flat).
- **After W5:** optional fiscal debt-premium channel live (small, AAA).
- **After W6 (gated):** nominal-P·Q hub + SFC accounting load-bearing — the architecture decision realized.
- **After W7:** the external/income SFC loops (NFA→income, net-saver income, property flow) live.
- **After W8:** granularity polish complete.

**Net:** W1+W2 alone close both TIER-1 items and one TIER-2 item with self-contained, near-term builds and deliver most of the remaining AU-materiality. Everything from W6 onward is the nominal-levels/SFC programme already scoped in the nominal-P·Q + ECB-BASE-Layer-D docs, correctly gated behind the order-1 ceiling decision.
