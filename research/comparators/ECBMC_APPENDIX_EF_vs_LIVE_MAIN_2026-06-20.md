# ECB-MC Appendix E/F ↔ LIVE `main` — current-state gap audit

**What ECB-MC (wp3119, App E equations + App F variable defs) has that the LIVE AUSPAC model (`dynare/au_pac.mod`, HEAD/main `4bf09c2`) still does NOT — after the wealth/consumption, inventory-stock, CES, and nominal-hub work landed.**

Date: 2026-06-20 · Method: 6 parallel per-domain auditors, each walking its App E blocks against the live model (equations located by `[...name='X']` tag, not the stale line numbers of the 2026-06-17 cross-check). Supersedes `ECBMC_AUSPAC_EQUATION_CROSSCHECK_2026-06-17.md` (which was a snapshot of branch `nominal-pq-p0`, ~20 model-commits behind HEAD).

**Classification:** CLOSED = live load-bearing AUSPAC counterpart (feeds the first-order IRF) · PARTIAL = only a reduced-form / report-only / small-calibrated analogue exists · GATED = machinery built but switched off (param=0) by design/data-gating · MISSING = no counterpart · NA = euro-area-union-specific by design (no AU analogue needed).

**Caveat respected throughout:** AUSPAC is in stationary deviation/gap form (SS=0). A pure deviation re-expression of an ECB trending-levels equation is CLOSED, *not* missing. Only genuine **capability** gaps are flagged below.

---

## 1. Bottom line — what is still missing (ranked)

The remaining gaps cluster on **two axes** plus a few one-offs. Almost everything still open is either (a) the **nominal-accounting / stock-flow-consistent backbone** — blocked by the single root cause that a stationary reverting gap cannot host an I(1) revaluable nominal stock, with the native-nominal migration in progress but not yet load-bearing — or (b) the **housing block**, which is genuinely under-built relative to ECB-MC.

### TIER 1 — genuinely MISSING, materially worth building

1. **House-price cointegration LEVEL target** (`DE_OS_RPPD` = real disposable-income / housing-stock + composite user cost, ecb 446–448). — **HIGH.** AUSPAC's `ph_gap` is still a random-walk that mean-reverts to **zero** (a smoothed trend) at root 0.81 via `−lambda_ph·ph_gap(-1)`; there is **no household-income term and no stock ratio anywhere in the house-price block** (`dln_ph`, `ph_gap`). An income or population shock therefore cannot pin a new house-price *level* — prices revert to trend regardless of fundamentals. This mutes the housing-wealth→consumption channel (which *was* just wired into `c_hat`), the collateral channel, and the large AU CPI rent leg. The single most substantive structural relationship absent from the model.

2. **Household deposit / retail-savings rate** (`DE_HH_L_DEP` / spread `DE_HH_SL_DEP`, ecb 345–354). — **HIGH (AU-material).** The one rate in the ECB cascade with no AUSPAC analogue at all (grep: no deposit / `i_dep` / savings-rate anywhere). In ECB-MC it is load-bearing — household net interest income `DE_HH_B_IRN` loads the mortgage-minus-deposit spread `(DE_HH_L_IHN − DE_HH_L_DEP)`. AU households hold very large deposit/offset balances, so the net-saver income effect of a rate rise is a real RBA transmission channel that is entirely unmodelled; AUSPAC's only liability-side object (`DSR_gap`) uses the mortgage rate alone. Also the prerequisite for ever building a nominal household-interest-income identity.

### TIER 2 — missing / gated; defensible deferrals but real channels

3. **Sovereign debt→spread→activity channel** (`DE_CP_10Y` on debt/GDP + deficit/GDP + GDP-variance → sovereign yield `DE_YRB_10Y`, ecb 297–359). — **MED** (HIGH as a capability, MED for AU). In ECB-MC `DE_YRB_10Y` anchors *every* retail rate; in AUSPAC the whole cascade anchors on `i_10y` whose only add-on is the cyclical term premium `tp` (output gap + US-TP) — confirmed **zero** debt/deficit terms in the rate chain. The `kappa_debt` rule routes debt→**transfers**, not debt→**spread**, and the entire `b_G`/`w_G`/`tau_G`/`i_G` financing block is a closed report-only loop (`i_G` carries no debt premium). Legitimately data-gated for AAA Australia, but it is a complete transmission channel that is off.

4. **Composite real housing user cost incl. housing tax + expected capital gain** (`DE_HH_U_IHR` = mortgage − π + housing-tax `S_TIH` − exp. cap-gain, ecb 454). — **MED.** No composite housing user-cost variable exists; AUSPAC carries only a real-rate gap (`alpha_ph_r`) plus a cap-gain momentum term relocated into residential *investment* (`c_eg·dln_ph(-1)`). The **housing-tax / stamp-duty term has no counterpart**. This narrows the MP→housing rate channel to a single real-rate gap.

5. **NFA → household property/interest-income SFC loop** (`DE_HH_B_IRN` from `DE_S_RW_NFAN`, ecb 694–698). — **MED, GATED.** The AUSPAC analog is wired but `kappa_nfa = 0` (D3 retired permanently 2026-06-19: `nfa_gdp` shifts +5.14%@100bp under a monetary shock → would break gap-reversion; also AU-data-rejected). With ~70% of mining dividends accruing offshore (`inc_out_gap`, `phi_fo=0.70`), the household-side foreign-income channel is approximated, not modelled.

### TIER 3 — PARTIAL / report-only / architectural (the nominal-P·Q & SFC backbone)

6. **Native nominal P·Q hub is not load-bearing; endogenous shares are report-only; the Divisia GDP-deflator reweighting is second-order.** — **MED (as a programme).** The full hub (`ln_YEN/XN/MN/CN/IBN/IHN/GN`, `tbn_gdp`, `share_*_nom`) now *exists* as native trending-I(1) aggregates — a real advance over the 2026-06-17 "report-only overlay" — but verified to feed **nothing structural** (only `tbn_gdp` reads the trade legs, and it feeds nothing). Real GDP `ln_Q` is still a **fixed-weight real-VA sum** at first order, and the current-nominal-share reweighting term in `piQ` is identically **zero at order 1** (live only at order ≥ 2). So endogenous nominal shares still do **not** re-weight the GDP deflator / aggregation at the production solution. This is the open core of the nominal-P·Q migration, and it is the common root of items 6a–6d:
   - 6a. **Income-side / operating-surplus closure** (`DE_GOSMIN = YEN − CEN − TIN`, ecb 96) — MISSING; no nominal income approach.
   - 6b. **Nominal disposable-income identity** (`DE_HH_DIN = DINL+DINT+DINP`, ecb 273–278) — exists only as the deviation/share tie `s_H_gap`; no nominal-level DIN. (Behaviourally inert today — `c_hat` already reads all three real income gaps.)
   - 6c. **Nominal wage bill** (`DE_WAN = C_WAN·LEN`, ecb 896) and nominal comp/head (`DE_C_CEN`) — MISSING; model carries `pi_w`/`dln_ulc` only. Explicitly assessed and deferred (code comment, D5).
   - 6d. **Inventory nominal-residual closure** (`DE_IVN`, ecb 110) — AUSPAC closes inventories as a *real additive* stock-flow (`iv_gap`), not the nominal GDP residual plug.

7. **Full financial-wealth REVALUATION + a true nominal wealth STOCK** (`DE_HH_FWN` yield/price-revalued, `DE_HWN` dwelling-stock×price, ecb 962–965). — **MED, architectural.** `fwstock_gap`/`wealth_gap` are now live reverting *gaps* (good: the rate-sensitivity sign/persistence is economically right, `alpha_fw_i=−0.675` t=−2.56), but they cannot carry the per-instrument revaluation (`0.593 + 0.067·YRB + 0.162·CB + 0.178·COE`) or any nominal level. Blocked by the same I(1)-stock-vs-stationary-gap wall as item 6.

8. **GDP-deflator activity Phillips** (`DE_A_YED` = wage gap + 0.4286·output gap + import price + anchor, ecb 920–931). — **MED.** ECB puts the activity-Phillips slope **on the GDP deflator**; AUSPAC makes `piQ` a pure Divisia identity and diverts the (flat, AU-estimated) output-gap slope entirely to the wage Phillips `pi_w` + a belief companion `b_pi_au_gap`. The central price-side transmission choice — documented, but it makes the producer-price Phillips structurally flat by construction.

9. **Labour-supply margins built but report-only / gated.** — **MED ("wire-in", not "build").**
   - 9a. **Trend-hours target** (`DE_C_LNH` error-correcting to trend hours `DE_T_C_LNH`, ecb 497–524) — MISSING; AUSPAC's `h_gap` is an output-gap labour-hoarding accelerator with no trend-hours level, report-only.
   - 9b. **Trend/cyclical participation into the live labour block** (`DE_T_R_LFP` into potential; `DE_R_LFP` discouraged-worker EC, ecb 506–523) — the discouraged-worker term exists (`alpha_lfp_u=−0.15`) but `lfp_gap` feeds only report-only `u_meas_rep`; the live identity `u_gap = −ln_n_level` sets `ln_LF_gap = 0`, and there is no trend-participation in potential.

### TIER 4 — LOW (granularity / accounting completeness; mostly assessed cosmetic)

- **HICP sub-components are report-only static mixes** (`pi_au_energy/food/core`), not PAC error-corrections to price LEVELS with own indirect-tax pass-through (ECB `DE_HEG/HIF/HEF`). The EC dynamics live upstream in `pi_c`/`pi_m_e`; no first-order IRF consequence.
- **Per-leg indirect-tax (GST) pass-through** — one aggregate `tau_GST_gap` in `pi_c`; ECB threads it through energy/food/core/YED separately.
- **Inventory stock-EC reverts to a fixed ratio (=0), not a slow trend** (`DE_T_Y_SIVR`); speed `lambda_iv=0.20` is a calibrated placeholder flagged in-code for ABS-5206 estimation. (The stock-flow behaviour itself is now correct — see §2.)
- **Property-income flow collapsed to one reduced-form gap** (`prop_H_real_gap`) — no imputed-rent `DE_HH_GOS` production flow, no dividend EC, no NFA-driven interest income; AU-data-rejected for the MPC (`beta_cp=0`).
- **Residential-inv composite long-rate user cost** (`DE_HH_U_IHR2`) — dispersed as gap forcings (`a_ih_i`, Tobin-Q in the diff eq) rather than a user-cost level in the cointegrating target.
- **DSR is liability-side only** — `DSR_gap` uses the mortgage rate; no asset/deposit leg, so a rate hike has no offsetting net-saver income (ties to item 2).
- **Self-employment split** (`DE_LSN`/`DE_LEN`) — MISSING; single employment concept (only matters once a nominal wage bill exists).
- **Calibrated trade params** — `b3_x=+0.10` (now correctly signed), `gamma_x=0.4`, `alpha_s_nfa=0.002` are unidentified on AU data and calibrated (correct under the project rule, but soft).

---

## 2. What is now CLOSED since the 2026-06-17 snapshot (credit where due)

These were "different"/"severed"/"missing" in the prior cross-check and are now load-bearing on HEAD — verified live:

| Item | Live now | Evidence |
|---|---|---|
| **Inventory stock-EC** (ECB `DE_SIVR`) | flow-AR(1) → genuine STOCK-EC; `iv_gap` is now the stock *difference* (correct ECB causal direction); eps_iv has no permanent GDP level (hump-and-reverse) | `iv_stock` = `(1−lambda_iv)·iv_stock(-1)+psi_iv·yhat_au(-1)+eps_iv`; feeds `ln_Q` |
| **Consumption LR target → ECB OCOR form** | `c_hat` now carries a wealth anchor + labour/transfer permanent-income legs | `a_c_w=0.05`, `beta_cl=0.03`, `beta_ct=0.02` (`beta_cp=0`, property leg AU-rejected) |
| **Financial wealth → consumption** | `wealth_gap` is now housing **+ financial** (= ECB TWR = FWN+HWN, domestic side) | `fwstock_gap` live via `kappa_fw=0.50`; old SR `alpha_c_w` retired to 0 (wealth now in the LR target, ECB placement) |
| **Property income → consumption** | reduced-form property/dividend/interest gap feeds consumption | `prop_H_real_gap` via `b_HtM_pr=0.05` (Layer A; `alpha_prop_ph=0.256` t=3.0) |
| **Saving → wealth loop** | household saving identity now accumulates financial wealth | `s_H_gap` (ECB `DE_HH_GSN`) → `fwstock_gap` via `omega_sav=0.10` |
| **CES production** | non-mining potential is now a GENUINE nonlinear CES (FR-BDF form) | `ln_QN_nm`, `sigma_nm=0.545`; order-1-equivalent to the old CD, curvature bites at order ≥ 2 |
| **Native nominal aggregates** | first-class trending-I(1) nominal GDP/C/IB/IH/G/X/M + trade balance exist | `ln_YEN = ln_Q + pQ_level/100`, etc. (report-only — see Tier-3 item 6) |
| **Export-vs-FX elasticity sign** | corrected wrong sign (fixed the RBA-DSGE risk-premium-GDP wrong-sign bug) | `b3_x` −0.361 → **+0.10** (wp1044) |
| **NFA → FX competitiveness stabiliser (D2)** | `nfa_gdp` is now load-bearing through the FX channel (worse NFA → weaker AUD → stronger exports → NFA recovers) | `−alpha_s_nfa·nfa_gdp(-1)` in `s_gap`, `alpha_s_nfa=0.002` — corrects the prior doc's "external block feeds nothing live" |

Also confirmed CLOSED (and in places richer than ECB-MC): the full deflator/EC family (consumption, business-inv, housing-inv, export, both import deflators, GDP deflator, CPI aggregate, inflation anchor); energy-import deflator is a full sticky ECM vs ECB's static identity; an explicit Baumol government deflator where ECB has none live; the business-investment **Jorgenson user-cost K/Y channel IS present and live** (`uc_k`→`uc_k_gap`→`rKB_hat`, `a_rKB_uc=60`); the active RBA Taylor rule + `ibar`/`pibar_au` anchors; behavioural `dln_g`/`dln_ig`; live GST/PAYG/CIT rate-gap channels; the full retail-rate cascade (mortgage/business-loan/corp-bond/cost-of-equity/WACC) with a leverage-accelerator driver.

---

## 3. Per-domain status (gaps only; everything not listed is CLOSED/load-bearing)

### 3.1 Aggregation & Prices
- PARTIAL: nominal P·Q hub + `share_*_nom` report-only; `piQ` Divisia reweighting 2nd-order (zero at order 1). · GDP-deflator activity Phillips routed to wages (`piQ` pure identity). · HICP sub-components report-only static mixes. · per-leg GST pass-through.
- MISSING: income-side closure `DE_GOSMIN`. · inventory nominal-residual `DE_IVN` (real additive instead).
- LOW: inventory stock-EC reverts to fixed ratio (no `DE_T_Y_SIVR` trend; `lambda_iv` calibrated).

### 3.2 Supply & Labour
- PARTIAL/GATED: trend participation into potential + live discouraged-worker channel (`lfp_gap` report-only; `ln_LF_gap=0`). · hours `h_gap` accelerator-only, no trend-hours target `DE_T_C_LNH`.
- MISSING: nominal wage bill `DE_WAN`/`DE_C_CEN`; self-employment `DE_LSN`/`DE_LEN` (both LOW, justified deferrals).
- (CES "dormant" note from the prior doc is RETIRED — now a genuine CES, order-1-equivalent.)

### 3.3 Consumption & Household Balance Sheet
- PARTIAL: financial-wealth/`wealth_gap`/`ph_gap` are reverting gaps, not revaluable nominal stocks (`DE_HH_FWN`/`DE_HWN`). · property-income collapsed to one reduced-form gap. · OCOR legs small/AU-calibrated + additive (not ECB homogeneity-normalised / ECB magnitude). · `DSR_gap` liability-side only vs net-interest-income `DE_HH_B_IRN`.
- GATED: external/NFA wealth leg `kappa_nfa=0`.
- MISSING (level): nominal disposable-income identity `DE_HH_DIN`.

### 3.4 Investment & Housing
- MISSING: house-price cointegration level target `DE_OS_RPPD` (no income/stock anchor; **HIGH**). · composite housing user cost incl. housing tax `DE_HH_U_IHR` (no `S_TIH` term).
- PARTIAL: residential-inv composite long-rate user cost `DE_HH_U_IHR2` (dispersed forcings; Tobin-Q in diff eq not target). · business-inv accelerator on output GAP vs ECB GROWTH.
- (Housing-wealth→consumption placement and the Jorgenson business-inv channel are now CLOSED — not gaps.)

### 3.5 Trade & External
- GATED: NFA→household income loop `kappa_nfa=0` (the one genuinely dead external behavioural leg).
- PARTIAL: actual nominal CA not stabilising under HYBRID → trade feedback still uses stationary `tb_gap`. · `ca_gap`/`inc_out_gap`/`gni_gap` report-only. · NFA revaluation collapsed to FX-only.
- (FX/UIP `s_gap` is auspac-only and the confirmed primary external transmission channel; intra/extra-area splits are NA.)

### 3.6 Policy, Rates & Fiscal
- MISSING: household deposit rate `DE_HH_L_DEP` (**HIGH, AU-material**). · sovereign debt→spread `DE_CP_10Y`→`DE_YRB_10Y` (MED).
- GATED: fiscal debt→spread loop (`i_G` carries no premium; `b_G`/`w_G`/`tau_G` financing block report-only).
- PARTIAL: DSR/net-interest-income liability-side only.
- (Active Taylor rule, neutral-rate/inflation anchors, behavioural govt + GST/PAYG/CIT channels are all AUSPAC-richer inversions — CLOSED.)

---

## 4. Euro-area-only / not applicable (correctly absent by design)

- Exogenous union policy rate `U2_STN` — AUSPAC *adds* an active RBA rule (inversion, not a gap).
- Intra/extra-euro-area destination splits — exports `DE_XX*`, imports `DE_MX*`/`DE_MN*`, `DE_WDREX/IN`. AU has a single rest-of-world.
- Exogenous FX `U2_EXR`/`DE_EENX` — AUSPAC *adds* a full endogenous AUD + UIP (the primary transmission channel).
- Aggregate investment deflator `DE_ITD` — unnecessary under real/gap aggregation.

---

## 5. Verdict

The model is now a **strong, load-bearing member of the FR-BDF / ECB-MC / ECB-BASE family**: the entire behavioural core (consumption PAC-EC with an ECB-OCOR-form wealth+permanent-income target, business investment with a live Jorgenson user cost, the full deflator/ECM family, wages, the retail-rate cascade, the RBA Taylor rule, FX/UIP, inventory stock-EC, genuine CES) is closed and several legs exceed ECB-MC. The 2026-06-17 cross-check's three top divergences (inventory flow-AR, severed wealth, CES dormant) are **closed**.

**What genuinely remains** is concentrated and coherent:

1. **The housing block** — no house-price level cointegration (income/stock) and no composite housing user cost / housing-tax term. This is the largest *substantive* gap and the most self-contained to build (TIER 1/2, HIGH/MED).
2. **A household deposit/savings rate** — the one missing rate in the cascade, and AU-material (TIER 1, HIGH).
3. **The nominal-accounting / SFC backbone** — the native nominal-P·Q hub is built but not yet load-bearing (endogenous shares don't re-weight aggregation at order 1), and on top of that sit the absent income-side closure, nominal disposable-income / wage-bill identities, full financial-wealth revaluation stock, the gated NFA→income loop, and the gated fiscal-debt→spread channel. These share one root cause — a stationary reverting gap cannot host an I(1) revaluable nominal stock — and one cure: completing the nominal-levels migration so the hub goes load-bearing (TIER 3, MED as a programme; several individually data-gated for AAA/low-debt Australia).
4. **Two "wire-in" labour margins** (trend hours, trend/cyclical participation) and the **GDP-deflator activity-Phillips routing** — built or adjacent, not load-bearing (TIER 3, MED).

None of the remaining items is a load-bearing-broken equation; they are either genuine new builds (housing target, deposit rate) or the next phase of the already-scoped nominal-P·Q / SFC migration.
