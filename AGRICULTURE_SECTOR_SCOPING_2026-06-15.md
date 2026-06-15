# Scoping: a separate AGRICULTURE (farm) sector for AUSPAC — toward non-farm output/productivity

**Motivation (RBA use case).** The RBA routinely works in **non-farm** terms — non-farm GDP, non-farm output gap,
non-farm productivity — because farm output is **weather-driven and acyclical**, adding noise to the cyclical and
monetary-transmission signal. AUSPAC currently **buries agriculture inside the non-mining-MARKET sector**
(`yhat_nm_resid`, weight `w_qn_nm=0.6043`), so (i) farm weather volatility contaminates the demand residual that is
the model's cyclical core, and (ii) there is **no way to report a non-farm measure**. This plan carves agriculture
out as a 5th sector — supply/weather-driven (like mining/non-market/dwellings) — and adds the non-farm reporting layer.

**Data (confirmed 2026-06-15, ABS 5206 CVM SA):** agriculture+forestry+fishing = **2.13% of GVA** (10yr avg; latest
2.32%; range 1.63–4.06%). Its QoQ growth is **7.8× as volatile as total GVA** — the acyclical weather signal to remove.
Weather driver (rainfall) is **NOT in the repo** → see Phase 0.

**Reference alignment.** Both Australian peer models carry a separate farm sector, supply/weather-driven:
- **PEER-B** (Treasury): agriculture = CES(K, N, **F = agricultural land**), supply/fixed-factor-constrained, near
  price-taker on exports. AUSPAC's supply-driven choice matches; the land fixed factor is a reduced-form option (cf.
  the mining `kappa_qk_m`/`s_rent_m` treatment).
- **PEER-A**: agriculture (GAG) output is **RAINFALL-driven** — `A1a: Rainfall→GRAIN`, `A1b: Underlying Ag Output` —
  i.e. a weather shock on a supply trend, NOT a demand-determined industry. This is the template for AUSPAC's gap.

So AUSPAC's farm sector should be the 5th **supply sector**: acyclical, weather-shock-driven, the same architecture as
non-market/dwellings (gap = AR + an exogenous driver; potential = trend; output measured off potential + gap).

---

## DESIGN — the 5th sector (mirrors the existing supply sectors)

### Weights (re-partition, carve from the market sector)
- New `w_qn_ag = 0.021` (chain-volume ag VA share), carved out of `w_qn_nm`: `w_qn_nm 0.6043 → 0.583`. The 4-way
  partition (m/nm/nmk/dw) becomes **5-way** (ag/m/nm/nmk/dw), still summing to 1. Update `data/market_sector_gva_splits.csv`,
  `io_bridge_coefficients.csv`, and the `.mod` `w_qn_*`.

### Production / gap (supply + weather, acyclical)
```
yhat_ag_gap = rho_ag * yhat_ag_gap(-1) + (weather driver) + eps_ag;   // weather/harvest gap, ACYCLICAL (no monetary/demand)
ln_QN_ag    = ln_QN_ag(-1) + (dln_y_star_ag - g_y);                   // ag potential: trend (g_y + ag_trend); land/capital = refinement
ln_Q_ag     = ln_QN_ag + yhat_ag_gap;                                 // realized farm VA (level)
ln_N_ag     = ln_N_ag(-1) + n_q_ag*dln_Q_ag + ...;                    // Leontief employment leaf (mirror ln_N_nmk)
```
- `rho_ag` + `sigma(eps_ag)` calibrated to the **observed farm-VA gap volatility** (HP-gap of log ag GVA; 7.8× total) —
  the PEER-A GRAIN/rainfall mechanism in reduced form. **No demand leg** (farm volume is weather-set, not cycle-set; test
  a consumption→farm leg à la `beta_dw_c` but expect rejection — food demand is inelastic + farm volume is supply-determined).
- Deflator `pi_Q_ag` (rural/soft-commodity price pass-through — wheat/beef/wool, world-price-taker like mining `pi_Q_m`):
  a refinement; v1 can track the GDP deflator.

### Market demand carve-out (clean `yhat_nm_resid`) — the F2 pattern
- Re-derive the market VA-content weights `m_c/m_ib/m_ih/m_g/m_x` with the **agriculture product rows carved out**
  (`build_io_bridge.py` `market_idx` excludes ag codes 0101–0501, exactly as it already excludes non-market + dwellings).
  This **removes the farm content of consumption (food) from the market residual**, so `yhat_nm_resid` is non-farm-clean.
- Closure: `Σ w_i·m_i = w_qn_nm_new` (the load-bearing identity, comment-trap :1305) must be re-pinned to the new 0.583.
- The carved farm content of demand is **dropped from the cyclical gaps** (farm is supply-driven), matching the
  dwellings/non-market treatment. The aggregate identity stays exact (the ag VA re-enters via `w_qn_ag·ln_Q_ag`).

---

## ★ NON-FARM MEASURES (the RBA deliverable) — report-only, bit-identical-safe
```
ln_Q_nonfarm   = ln_Q - w_qn_ag * ln_Q_ag;                  // non-farm GVA level
yhat_nonfarm   = yhat_au - w_qn_ag * yhat_ag_gap;           // NON-FARM output gap = the clean cyclical signal
ln_N_nonfarm   = ln_N - <ag employment>;                    // non-farm employment
dln_prod_nf    = (ln_Q_nonfarm - ln_Q_nonfarm(-1)) - (ln_N_nonfarm - ...);  // non-farm labour productivity growth
```
Because farm is acyclical, `yhat_nonfarm ≈ yhat_au` under monetary/demand shocks (the ag gap doesn't respond) but
**strips the weather spikes** under harvest/drought shocks — the measure the RBA wants. Productivity on a non-farm
basis removes the farm volatility that distorts measured aggregate productivity.

---

## PHASES (gated, bit-identical-first; mirrors the F2 / industry-split rollouts)

- **Phase 0 — data (no model change).** Pin `w_qn_ag` (chain-volume, `market_sector_gva_splits.csv`); compute the I-O
  ag VA content of final demand (re-run `build_io_bridge.py` with an ag carve-out → new `m_i` + an `ag_*` row);
  **source a weather driver** — BOM rainfall (ABS/BOM) OR calibrate `eps_ag`/`rho_ag` to the farm-VA gap volatility
  (the pragmatic v1; rainfall = refinement). Estimator `estimate_farm_gap.m` (HP-gap of ag GVA → rho_ag, sigma_ag).
- **Phase 1 — add the sector (report-only first).** New vars `yhat_ag_gap`/`ln_QN_ag`/`ln_Q_ag`/`ln_N_ag`, params
  `w_qn_ag`/`rho_ag`/`n_q_ag`, the gap+potential+VA+employment leaves, SS=0. Add to `ln_QN_recon` and the bottom-up
  `ln_Q` sum at `w_qn_ag`. **Gate: bit-identical** if `w_qn_ag` is carved from `w_qn_nm` with the market potential
  re-pinned (the ag VA was already in the aggregate via the market sector; this just re-labels it). check_bk_var/check_bk.
- **Phase 2 — market carve-out (cleans the cyclical core).** Re-derive `m_i` excluding ag; re-pin the `Σw_i·m_i=w_qn_nm`
  closure; route the ag demand content out of `yhat_nm_resid`. **Gate: monetary ~bit-identical** (ag content of demand
  is tiny + acyclical); `check_identities` exact; **moments improve** (farm noise leaves the market residual).
- **Phase 3 — non-farm reporting layer.** Add `ln_Q_nonfarm`/`yhat_nonfarm`/`dln_prod_nf` (report-only). Verify
  `yhat_nonfarm` strips the eps_ag weather IRF while staying ≈`yhat_au` under eps_i. Bit-identical live.

**Gates throughout:** `check_bk_var` (REGIME=0) + `check_bk` (REGIME=2) PASS; `check_identities` (VA identity exact,
GDP-P=GDP-E), `check_moments` (ratios O(1), market residual cleaner), monetary headline (expect ~−0.35% unchanged —
farm is acyclical). Commit-on-PASS (branch off main).

---

## RISKS / NOTES
1. **Weather driver is the one genuinely new element.** v1 = a calibrated `eps_ag`/`rho_ag` matched to farm-VA gap
   volatility (no external data); v2 = BOM rainfall (PEER-A GRAIN form). The plan is feasible without rainfall data.
2. **Weight re-partition is the load-bearing edit** (the F2 closure `Σw_i·m_i=w_qn_nm`). Get it exact or `yhat_nm_resid`
   acquires a tiny deterministic SS. Established pattern (F2), low risk.
3. **Monetary IRF should be ~bit-identical** (farm acyclical, ~2% weight). If it moves, it's the demand carve-out cleaning
   the market residual — economically correct (non-farm transmission), user-ratify.
4. **Small share (2.1%)** → aggregate impact is small, but the *separability* (non-farm reporting) is the whole point,
   and removing the 7.8×-volatility farm noise from the cyclical core is a real signal improvement.
5. **Refinements (post-v1):** ag deflator (`pi_Q_ag`, rural commodity prices); PEER-B-style land fixed factor + ag rent;
   a forestry/fishing vs cropping split; the ABS "GDP excluding farm" cross-check.

**RESUME POINTER.** Code pattern: copy the non-market sector leaves (`ln_Q_nmk`/`dln_Q_nmk`/`ln_N_nmk` at :2489-2498,
`yhat_nmk_gap` at :2188, `dln_y_star_nmk` at :2384) and the F2 market carve (`build_io_bridge.py` `market_idx`,
`m_i`, the `:1305` closure comment-trap). Data: `abs_5206_industry_gva.xlsx` (ag = "Agriculture, forestry and fishing
(A)"), `market_sector_gva_splits.csv`. Memories: `project_industry_split`, `project_gap_architecture_and_f2`
(the bottom-up `ln_Q` sum + the peer AU models comparison). Recommended entry: Phase 0 (data + the volatility-calibrated
weather gap) → Phase 1 (bit-identical sector add) → Phase 2 (carve-out) → Phase 3 (non-farm measures).
