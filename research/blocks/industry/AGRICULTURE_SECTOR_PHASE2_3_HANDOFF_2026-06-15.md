# Agriculture sector — Phase 2 + 3 handoff (run in a fresh session)

**Self-contained.** A fresh session starting from this doc + the listed files can finish the agriculture-sector
addition end to end. Phases 0+1 are DONE and committed; this doc is the remaining Phase 2 (live carve-out) and
Phase 3 (non-farm measures). Scoping rationale: `AGRICULTURE_SECTOR_SCOPING_2026-06-15.md`.

## GOAL (recap)
Add a separate AGRICULTURE (farm) sector so AUSPAC can report **non-farm** GVA / output-gap / productivity (the
RBA's preferred cyclical + monetary signals). Farm is ~2.1% of GVA but **7.4× more volatile** (weather-driven,
acyclical) and is currently buried in the non-mining-market sector, contaminating `yhat_nm_resid`.

**PEER-A approach (followed):** `GAG = GAGU + GRAIN` — output = underlying supply (GAGU) + rainfall (GRAIN, the
weather volatility). AUSPAC mirror: `ln_Q_ag = ln_QN_ag (GAGU) + yhat_ag_gap (GRAIN, acyclical weather AR)`.

## STATE (DONE — branch `feat-agriculture-sector`, commit `7e1a732`)
- **Phase 0** `data/pac_blocks/estimate_farm_gap.m` (registered in `run_port_regression.m`): `w_qn_ag=0.0213`
  (chain-vol VA share), `rho_ag=0.6766` (t=11, the GRAIN persistence), `sigma_ag=0.05854` (weather-innovation std),
  farm 7.4× total-GVA volatility.
- **Phase 1** REPORT-ONLY ag sector in `au_pac.mod` (mirrors the non-market block), **bit-identical** (feeds nothing
  in `ln_QN`/`ln_Q`/`yhat_au`; ag NOT yet carved from `w_qn_nm`). Vars: `dln_y_star_ag`, `ln_QN_ag`, `yhat_ag_gap`,
  `ln_Q_ag`, `dln_Q_ag`, `ln_N_ag`. Shocks `eps_ag` (0.05854), `eps_y_ag` (0.002). Params `w_qn_ag`, `rho_ag`,
  `n_q_ag=0.25`. Equations are right after `ln_N_nmk` (grep `name='dln_y_star_ag'`). Gates: check_bk_var −0.3501%,
  check_bk −0.2998%, both PASS bit-identical; `eps_ag`→farm VA +5.85% reverting, `eps_i`→farm VA flat (acyclical).

## TOOLCHAIN
`reference_bk_verify_toolchain`: `/Applications/MATLAB_R2026a.app/bin/matlab -batch "cd dynare; run('check_bk_var.m')"`.
Gates: `dynare/check_bk_var.m` (REGIME=0) + `dynare/check_bk.m` (REGIME=2) + `dynare/check_identities.m` +
`dynare/check_moments.m`. Estimator regression: `data/pac_blocks` → `run_port_regression({'farm_gap'})`.
Coefficient policy: IMPOSE theory targets, ESTIMATE speeds, calibrate-with-disclosure where unidentified.

---

## PHASE 2 — wire the ag sector LIVE (carve from the market). IRF-MOVING; gate + user-ratify.

**Effect:** moves agriculture out of the demand-driven market sector into its own weather-driven supply sector. This
(a) adds the farm weather gap to `yhat_au` (the model currently misses it), and (b) **cleans `yhat_nm_resid`** of farm
content. Monetary should stay ~bit-identical (farm acyclical + the market base shrinks ~2%); ratify the new headline.

### 2.1 — I-O: carve agriculture out of the MARKET VA contents `m_i` (`data/build_io_bridge.py`)
Agriculture IOIG codes (ABS 5209, the block before mining 601): **`AGRICULTURE_CODES = [101,102,103,201,301,401,501]`**.
- Add `agri_idx = [codes.index(c) for c in AGRICULTURE_CODES]` next to `nonmarket_idx`/`pubserv_idx`.
- Change `market_idx = [i for i in non_mining_idx if i not in nonmkt_incl_dw_idx and i not in agri_idx]` (currently it
  excludes non-market+dwellings; ALSO exclude agriculture). This re-derives `m_c/m_ib/m_ih/m_g/m_x` EXCLUDING farm.
- Emit a new `w_qn_ag` (nominal ag VA share) and the ag VA content of each stream if wanted (the food content of C).
- The closure print `Sum m_i*w_i` now targets `w_qn_nm_new = w_qn_nm − w_qn_ag` (market-ex-ag). Re-run; the new `m_i`
  go to `io_bridge_coefficients.csv`. Note the new m_i values for §2.2.

### 2.2 — `au_pac.mod` weight re-partition + wiring
1. **Weight:** `w_qn_nm = 0.6043 → 0.5830` (`= 0.6043 − w_qn_ag`, chain-volume). Keep the 5-way sum = 1
   (m 0.1180 + nm 0.5830 + nmk 0.1849 + dw 0.0928 + **ag 0.0213** = 1.0000). Grep `w_qn_nm  = 0.6043`.
2. **`m_i` values:** update `m_c/m_ib/m_ih/m_g/m_x` (~:1309-1314) to the new ag-excluded values from §2.1; re-pin the
   `Sum w_i*m_i == w_qn_nm` closure (the ★ comment-trap at ~:1305 — now `== 0.5830`). This removes farm content from
   `dln_Q_nm_dem` → `yhat_nm_resid`.
3. **Aggregate potential** `dln_y_star` (grep `dln_y_star =  w_qn_m`): add `+ w_qn_ag * dln_y_star_ag` and change the
   nm weight to `w_qn_nm` (now 0.5830). Since `dln_y_star_ag` SS = g_y, the aggregate potential trend is preserved.
4. **`ln_QN_recon`** (grep `ln_QN_recon =`): add `+ w_qn_ag * ln_QN_ag` (keeps `ln_QN_recon == ln_QN`; check_identities id1).
5. **Bottom-up `ln_Q`** (grep `ln_Q = w_qn_m * ln_Q_m`, the Phase-5' primitive): add `+ w_qn_ag * ln_Q_ag`. Now the
   farm VA (potential + weather gap) is explicit; `yhat_au = ln_Q − ln_QN` (:~2148) inherits `w_qn_ag*yhat_ag_gap`.
6. **Employment** (if wiring non-farm productivity in Phase 3): add ag employment to `ln_n_level`/`ln_N` the same way
   `share_n_nmk` carves non-market employment in — define `share_n_ag` (ag employment share ~3%) and an additive leaf;
   OR defer to Phase 3 and keep `ln_N_ag` report-only. (See `project_nonmarket_emp_accelerator` for the carve pattern.)

### 2.3 — Phase 2 gates
- `check_identities`: id1 (`ln_QN_recon==ln_QN`) and id2/id3 exact (≤1e-8) with the **5-way** partition; weight
  closures `sum(w_qn)=1` and `sum(w_i*m_i)=w_qn_nm` hold; GDP-P=GDP-E sane.
- `check_bk_var` + `check_bk`: PASS, max|eig|=1.0 / n_exp=3=nfwd. **Monetary headline** shifts slightly (market base
  −2%); record and **user-ratify** (expect ~−0.35%).
- `check_moments`: the market residual `yhat_au`/`yhat_nm` moment should **improve** (farm weather noise removed). The
  new `eps_ag` raises the *farm* VA volatility to match data, but `yhat_nonfarm` (Phase 3) is the clean measure.
- Commit-on-PASS.

**RISK:** the §2.2 weight/`m_i` re-pin is load-bearing (the F2 closure). Get it exact or `yhat_nm_resid` gets a tiny
deterministic SS. Established pattern (F2 / the non-market + dwellings carves). `dln_y_star_ag` SS=g_y is essential so
the aggregate potential trend is preserved (else `yhat_au` drifts).

---

## PHASE 3 — non-farm reporting measures (report-only, bit-identical)
Add after the GDP-E block (grep `yhat_E =` / `sd_gap =`), all REPORT-ONLY (feed nothing live):
```
ln_Q_nonfarm = ln_Q - w_qn_ag * ln_Q_ag;            // non-farm GVA level
yhat_nonfarm = yhat_au - w_qn_ag * yhat_ag_gap;     // NON-FARM output gap = clean cyclical signal
ln_N_nonfarm = ln_N - share_n_ag * ln_N_ag;         // non-farm employment (share_n_ag ~ 0.03; ABS 6291 farm emp)
dln_prod_nf  = (ln_Q_nonfarm - ln_Q_nonfarm(-1)) - (ln_N_nonfarm - ln_N_nonfarm(-1));   // non-farm labour-productivity growth
```
- Declare the 4 vars; SS all = 0. Add to the `stoch_simul(...)` output list.
- **Verify:** `yhat_nonfarm ≈ yhat_au` under `eps_i` (farm acyclical → the ag term is 0) but **strips the `eps_ag`
  weather spike** (the +5.85% farm IRF disappears from `yhat_nonfarm`). `dln_prod_nf` removes the farm-volatility
  distortion from measured productivity. Bit-identical live (report-only). Commit.

---

## REFINEMENTS (post-v1, optional)
- **BOM rainfall** → replace `eps_ag` with the PEER-A GRAIN distributed lag (`{1−1/exp[Σa·qrainc(-j)]}`); source
  region-weighted rainfall (BOM/ABS). Re-estimate the lag weights.
- **Ag deflator** `pi_Q_ag` (rural/soft-commodity world price pass-through, mirror `pi_Q_m`); ag investment/Q + the
  PEER-B land fixed-factor + ag rent (mirror mining `s_rent_m`).
- **Forestry/fishing vs cropping** split; the ABS "GDP excluding farm" series as a cross-check on `ln_Q_nonfarm`.

## RESUME POINTER
- **Branch:** `feat-agriculture-sector` (commit `7e1a732`). Build on it.
- **Code anchors (grep, line numbers drift):** `w_qn_nm  = 0.6043` (the carve); `name='dln_y_star_ag'` (the Phase-1
  ag block); `m_c  = 0.558399` (the `m_i` to re-derive); the `★ COMMENT-TRAP` closure (~:1305); `dln_y_star =  w_qn_m`
  (aggregate potential); `ln_QN_recon =`; `ln_Q = w_qn_m * ln_Q_m` (the bottom-up primitive); `yhat_au = ln_Q - ln_QN`.
- **Data:** `data/build_io_bridge.py` (the `market_idx` carve + AGRICULTURE_CODES `[101,102,103,201,301,401,501]`);
  `data/io_bridge_coefficients.csv`; `data/market_sector_gva_splits.csv`; ABS 5206 ("Agriculture, forestry and
  fishing (A)"); `data/pac_blocks/estimate_farm_gap.m` (done).
- **Memories:** `project_industry_split` (the additive-narrowing carve pattern + BK pitfalls),
  `project_gap_architecture_and_f2` (the bottom-up `ln_Q` sum + the peer AU models comparison + non-farm rationale),
  `project_nonmarket_emp_accelerator` (the `share_n_*` employment carve).
- **Order:** Phase 2.1 (I-O m_i carve) → 2.2 (re-partition + wire live) → 2.3 (gate + ratify) → Phase 3 (non-farm
  measures) → commit. The risky step is 2.2; everything else is established pattern.
