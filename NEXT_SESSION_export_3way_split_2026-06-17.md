# NEXT SESSION — Split exports into 3 BoP legs: RURAL / MINING / OTHER

**One-liner:** replace the single aggregate export equation (`dln_x`, one blended RER elasticity) with three
**live** BoP-sourced legs — **rural/agricultural**, **mining/non-rural-commodities**, **other (manufactures+services)** —
each with its own demand driver and its own RER elasticity, so the FX→trade channel is structurally correct
(mining RER-inert, rural/other RER-elastic) instead of the current one-size blend.

**Status:** SCOPED, not implemented. Supersedes the interim `b3_x=+0.10` patch (branch `fix-export-rer-elasticity`,
commit `57f8d56`) — that fix becomes the `γ_oth`/`γ_ag` elasticities here, with `γ_min≈0`.
**Repo:** branch off `main` (tip `2210ba8`). Independent of the theta_tot forward-FX work (`forward-tot-fx`).
**Effort:** MEDIUM (new vars/eqs + a CSV split + a bottom-up aggregator + 3-regime gate + recalibration). Phased & de-riskable.

---

## 1. Why
The RBA-DSGE comparison ([[project_rba_dsge_irf_comparison]]) showed AUSPAC's FX→trade channel is wrong because the
single aggregate export RER elasticity (`b3_x`, `gamma_x`) is blended across legs that should behave very differently:
- **Mining/resource exports are RER-INELASTIC** — iron ore/coal/LNG are USD-priced, demand-determined, capacity-led
  (AUSPAC already encodes this: `b_xres=0`, `psi_qm=0`, supply tracks `ln_QN_m`).
- **Rural and "other" (manufactures + services: education, tourism) ARE RER-elastic** — they compete on price.
Blending them forced a single elasticity that is either wrong-signed (the old `b3_x=−0.361`) or, even when fixed to
`+0.10`, is a compromise that under-weights the price-competitive bloc and (counterfactually) makes mining FX-sensitive.
A 3-leg split lets the RER elasticity load **only on the legs that have one**, and additionally **wires agriculture
into exports** (today `ln_Q_ag` is completely isolated from `dln_x`).

---

## 2. Current architecture (verified, with line refs in `dynare/au_pac.mod`)
- **LIVE total export ECM** [:2325]: `dln_x = g_x + b0_x*x_gap(-1) + b1_x*(dln_x(-1)-g_x) + b2_x*yhat_us + b3_x*s_gap + eps_x`.
- **EC target** [:2317]: `ln_x_eq = (1-w_x_res)*beta_x*ln_wdr + w_x_res*ln_QN_m + gamma_x*s_gap` ; `x_gap = ln_x_eq − ln_x_level` [:2320].
- **Reporting-only decomposition** (NOT live) [:2329,:2332]: `dln_x_res = eta_xm*(dln_Q_m−g_qm) + b_xres*s_gap` ;
  `dln_x_nonres = (dln_x − w_x_res*dln_x_res)/(1−w_x_res)`. `eta_xm=1.0` reporting-only; `b_xres=0`.
- **Live consumers of the AGGREGATE `dln_x` / `x_gap`** (these must keep seeing the same aggregate):
  GDP demand `yhat_dom` [:2478] `+w_x*(dln_x−g_x)`; expenditure `ln_Q_E` [:2495]; VA bridge `dln_Q_nm_dem` [:2533]
  `+w_x*m_x*(dln_x−g_x)`; import IAD [:2343,:2347] `+w_iad_*_x*(dln_x−g_x)`; trade balance `tb_gap` [:2288]
  `−w_x*x_gap + … + w_x_res*w_x*pcom_gap`.
- **Params**: `w_x=0.25` (export GDP weight) [:1212]; `w_x_res=0.513` (resource share of exports, gross value, from
  `io_bridge_coefficients.csv`) [:1275]; `m_x=0.343808` (market-ex-ag VA content of total exports) [:1223];
  `m_xnr=0.533312` (VA content of NON-resource exports); `beta_x=1.0`, `gamma_x=0.4`, `b0_x=0.363`, `b1_x=0.092`,
  `b2_x=0.022`, `b3_x` (interim +0.10 / main −0.361); `g_x=g_qm=g_world=1.06`. `eps_x` stderr 0.01, group 'Foreign/FX' [:3319,:3412].
- **Mining hooks** [:1740,:1842,:1850-1857,:1902-1926]: capacity `ln_QN_m` (capital-led, time-to-build 4–16q), util
  `q_m_gap` (`rho_qm=0.635`, `psi_qm=0`, `psi_qm_wd=0.199`), commodity via investment cash-flow (`cf_ibm_gap`,
  `pcom_gap` `rho=0.745`). `w_qn_m=0.118`. RER- & rate-inelastic (`b_xres=0`, `sigma_ibm=0`).
- **Agriculture hooks** [:1947-1958,:1990,:2521]: `ln_Q_ag = ln_QN_ag + yhat_ag_gap`; potential `ln_QN_ag` trends g_y
  (+`eps_y_ag` 0.002); weather gap `yhat_ag_gap` AR(1) `rho_ag=0.677` (`eps_ag` 0.0585, ACYCLICAL). Feeds aggregate GDP
  via `w_qn_ag*ln_Q_ag` [:1990]; `w_qn_ag=0.0213`, `share_n_ag=0.026`. **No export link today.** Monetary bit-identity:
  `yhat_nonfarm = yhat_au − w_qn_ag*yhat_ag_gap` [:2521] strips weather from the employment trend — must stay intact.

---

## 3. Target architecture — bottom-up 3-leg aggregation (ADDITIVE, not renormalised)
Rebuild the aggregate as a weighted SUM of three LIVE legs (the additive form is the BK-safe one; see
[[project_additive_vs_renorm_narrowing]] — never divide by share):

```
dln_x = w_x_min*dln_x_min + w_x_ag*dln_x_ag + w_x_oth*dln_x_oth          // aggregate = sum of legs (weights sum to 1)
```
Each leg is its own ECM to a leg-specific target:
```
ln_x_min_eq = ln_QN_m                       + gamma_x_min*s_gap          // MINING: capacity-led, RER-INERT (gamma_x_min≈0)
ln_x_ag_eq  = beta_x_ag*ln_wdr + ln_QN_ag   + gamma_x_ag*s_gap           // RURAL: farm-capacity + world demand + RER
ln_x_oth_eq = beta_x_oth*ln_wdr             + gamma_x_oth*s_gap          // OTHER (mfg+services): demand-led + RER (the big elasticity)
x_i_gap = ln_x_i_eq − ln_x_i_level ;  dln_x_i = g_x_i + b0_x*x_i_gap(-1) + b1_x*(dln_x_i(-1)−g_x_i) + b2_x_i*yhat_us + gamma_x_i*s_gap + eps_x_i
```
- **Mining leg ≈ today's resource treatment promoted live** (tracks `ln_QN_m`, `gamma_x_min≈0`). This keeps the
  commodity/capacity IRF behaviour intact.
- **Rural leg is NEW**: tracks farm POTENTIAL `ln_QN_ag` (smooth) + world demand + RER. **Recommendation: track
  `ln_QN_ag` (potential), NOT `yhat_ag_gap` (weather)** in the first cut — keeps agriculture acyclical-by-design and the
  `yhat_nonfarm` bit-identity clean; the weather→rural-export link is a Phase-3 refinement (and would need the
  GDP-P=GDP-E `sd_gap` reconciliation re-checked so a drought isn't double-counted on supply + demand sides).
- **Other leg carries the price-competitive RER elasticity** (`gamma_x_oth` large) — this is where the RBA-matching
  FX sensitivity lives (manufactures, education, tourism).

### Shares (from ABS 5302.0 Table 6 + io_bridge)
`w_x_min + w_x_ag + w_x_oth = 1`. Starting calibration (recent sample): **`w_x_min≈0.51`** (keep current `w_x_res`,
the non-rural commodities), **`w_x_ag≈0.05`** (rural goods), **`w_x_oth≈0.44`** (manufactures + services).
Carve rural OUT of the current non-resource 0.487, leaving "other" = 0.487 − w_x_ag.

### RER elasticities (the structural payoff)
`gamma_x_min≈0` ; `gamma_x_ag≈0.2–0.3` ; `gamma_x_oth≈0.5–0.8`. Calibrate so the **aggregate** effective elasticity
`w_x_ag*gamma_x_ag + w_x_oth*gamma_x_oth` reproduces ≈ the interim `b3_x=+0.10`-on-total result (risk-premium exports
≈ −2%, GDP ≈ −0.2%, matching RBA), but now correctly distributed (mining contributes ~0).

---

## 4. Data (ABS 5302.0 Balance of Payments, Table 6 "Goods Credits"; + services credits)
- **Rural goods**: `A3533809J` (orig) / `A3535191C` (SA) = meat + cereals + wool + other rural.
- **Non-rural COMMODITIES (mining)**: metal ores & minerals `A3534882W` + coal/coke `A3534883X` + other mineral fuels
  (LNG) `A3534884A` (+ metals excl gold `A3533787F`).
- **Other goods**: machinery `A3533847W` + transport `A3533749T` + other manufactures `A3533729J` + other non-rural `A3533770K`.
- **Services credits**: NOT in Table 6 — separate ABS 5302 services credits (education, tourism, transport, business);
  fold into the "other" leg. (~35–40% of total exports → "other" is services-dominated.)
- **USE SEASONALLY ADJUSTED, NOT TREND** (the §6.13 bug: ABS Trend's mechanical AR(1)≈0.74 caused spurious 11q
  oscillations and a wrong-signed monetary IRF). Volumes via ABS 5206 CVM.
- Re-derive `w_x_min/w_x_ag/w_x_oth` and the per-leg VA contents in `io_bridge_coefficients.csv` (new rows).
  Estimate per-leg world-demand/RER coefficients where identifiable; **IMPOSE theory RER signs** (AU can't identify them —
  same reason `b3_x` was imposed). Re-estimation scripts: mirror `estimate_trade_exports_dl.m`.

---

## 5. Integration & the load-bearing constraints
1. **GDP identity / expenditure / IAD**: unchanged — they keep consuming the AGGREGATE `dln_x` (now = Σ legs). ✓
2. **VA bridge `dln_Q_nm_dem`** [:2533]: currently `+w_x*m_x*(dln_x−g_x)` with blended `m_x=0.343808`. Phase-1: keep the
   aggregate `m_x` (bit-identical). Phase-3 refinement: use leg-specific VA contents (`m_x_min` low, `m_x_oth` high≈`m_xnr`,
   `m_x_ag` to the AG sector) — **but** this touches the closure `Σ wᵢ·mᵢ = w_qn_nm=0.5830` (currently 0.5948, wedge +0.012
   immaterial) [:1214-1224 COMMENT-TRAP]; re-pin `w_qn_nm` if the bridge is re-cut, else `yhat_nm_resid` acquires a
   spurious permanent-trend response.
3. **Trade balance `tb_gap`** [:2288] (reporting-only): switch `−w_x*x_gap` to `−w_x*(Σ wᵢ·x_i_gap)`; low priority.
4. **Agriculture double-count guard**: farm VA already in GDP (supply, `w_qn_ag*ln_Q_ag`); rural exports are the DEMAND
   side of the same goods (reconciled via the F2 flip / `sd_gap`/`yhat_E`). With the rural leg tracking POTENTIAL (not
   weather), no new weather feedback enters demand → bit-identity safe. If Phase-3 wires weather→rural-export, re-verify
   `sd_gap` and the monetary IRF.
5. **Shock**: keep one `eps_x` on the aggregate, OR split `eps_x_min/ag/oth` (cleaner for shock-decomposition; add to
   shock groups — and consider moving `eps_ag`/`eps_x_ag` to a new 'Rural' group, currently lumped in 'Commodity/mining' [:3411]).

---

## 6. Phasing (each phase BK-gated, mostly bit-identical until the elasticities flip)
- **Phase 0 — shares + reporting legs (bit-identical):** add `w_x_min/w_x_ag/w_x_oth` (sum=1), build the three
  `ln_x_i_eq`/`x_i_gap`/`dln_x_i` as REPORTING decompositions calibrated to reproduce the current aggregate; verify
  identity + shares. No IRF change.
- **Phase 1 — promote to live (bit-identical):** replace the single `dln_x` ECM with `dln_x = Σ wᵢ·dln_x_i`, with leg
  elasticities INITIALLY set so the weighted sum equals the current aggregate ECM. Gate: 3-regime BK + monetary IRF
  byte-identical.
- **Phase 2 — differentiate elasticities (FIRST IRF-moving phase):** set `gamma_x_min=0`, `gamma_x_ag`/`gamma_x_oth` to
  theory/calibrated values; calibrate to the RBA risk-premium/monetary benchmarks (re-run the comparison probe). Gate.
- **Phase 3 — refinements (optional):** leg-specific VA bridge (`m_x_i`, re-pin `w_qn_nm`); weather→rural-export link;
  per-leg shocks + 'Rural' shock group; trade-balance per-leg.

---

## 7. Verification gates
1. **3-regime BK PASS** (VAR/HYBRID/MCE; `n_exp==nfwd`, HYBRID max|eig| ≤ 1.088167). New legs are ECMs (no PAC/belief
   regen). Watch for new near-unit-root modes from the extra `ln_x_i_level` accumulators (3 I(1) levels instead of 1).
2. **SS-neutral**: each leg SS=0 deviation, shares sum to 1 → aggregate `g_x` trend preserved; SS residual ~1e-13.
3. **Phase 0/1 bit-identical** monetary IRF; **Phase 2** moves it (expected — re-run RBA comparison: mining leg keeps the
   commodity IRF; risk-premium GDP stays correctly-signed; monetary export response correctly distributed).
4. **Closure** `Σ wᵢ·mᵢ ≈ w_qn_nm` preserved (if VA bridge touched).
5. **Agriculture**: `yhat_nonfarm`/employment-trend bit-identity intact; commodity IRF (`ln_Q_m`) unchanged by the mining-leg promotion.
6. `check_moments` ratios O(1).

---

## 8. Risks
- **3 export-level accumulators** (`ln_x_min/ag/oth_level`) add I(1) modes vs the current 1 → more BK surface; mitigate by
  keeping them additive (not renormalised) and gating each phase.
- **VA-bridge closure** (Phase 3) is load-bearing — re-pin `w_qn_nm` or skip leg-specific `m_x`.
- **Rural-export sign/identification**: AU can't identify the ag RER elasticity → impose theory; weather→export link risks
  double-counting unless `sd_gap` reconciled (defer to Phase 3).
- **Share drift**: `w_x_min=0.51` is a recent-sample (post-China) calibration; 1990s resource share ~30%. Use sample-average
  or document the vintage.
- **Services lumped into "other"**: education/tourism have their own (RER + foreign-income) drivers; the `beta_nmk_xed=0.08`
  education-export channel already exists on the SUPPLY side ([[project_nmk_audit_intl_education]]) — avoid double-wiring
  education demand here.

---

## 9. Relationship to prior work
- **Subsumes** the `b3_x=+0.10` interim fix (`fix-export-rer-elasticity`); do NOT merge that separately if doing this.
- Independent of `forward-tot-fx` (theta_tot commodity-FX); both off `main`, different FX-block legs, composable.
- Background: [[project_rba_dsge_irf_comparison]] (the motivating comparison), [[project_agriculture_sector]] (the ag
  quasi-industry), [[project_industry_split]] / [[project_additive_vs_renorm_narrowing]] (the additive-narrowing doctrine).
