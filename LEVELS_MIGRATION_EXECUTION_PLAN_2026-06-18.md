# AUSPAC Levels-Migration Execution Plan — Deflator/FX Block (2026-06-18)

**Branch target:** new branch off `nominal-pq-p0`.
**Single coupled file:** `/Users/davidstephan/Documents/AUSPAC/dynare/au_pac.mod` (3501 lines; `model;` opens at :1588).
**Gates (run after EVERY atomic step, both regimes):**
```
/Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "check_bk_var"   # REGIME=0 (production VAR)
/Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "check_bk"       # REGIME=2 (HYBRID)
```
Pass signature to hold the line on: REGIME=0 monetary `yhat_au` ≈ −0.349%@Q10, `max|eig|=1.0`, static resid ~2e-16, identities ~5e-14; REGIME=2 ≈ −0.303%. The monetary IRF must be **byte-identical** to the pre-step run for every phase below (see §4 risk note for why).

---

## 1. STATE SUMMARY — what is already trending-levels vs what remains gap-form

### Already TRENDING-LEVELS (Layer-B core pass DONE, commit c8fb892) — 23 endogenous vars on the LT_* block (:1561–1588)
The whole **supply / sector-VA-potential / GDP-identity / exports / imports-report / government** axis is genuine ECB-BASE trending I(1):

| LT_* | growth factor | attached vars |
|---|---|---|
| LT_M | g_m | `ln_m_level` (pilot) |
| LT_W | g_world | `ln_wdr` |
| LT_X | g_x (1.06) | `ln_x_eq`, `ln_x_level` |
| LT_QM | g_qm (1.06) | `ln_QN_m`, `ln_Q_m` |
| LT_QNM | g_qnm (0.687) | `ln_QN_nm`, `ln_q_nm_real` |
| LT_QNMc | w_qn_nm·g_qnm | `ln_Q_nm_dem` |
| LT_Y | g_y (0.75) | `ln_QN_nmk/dw/ag/recon/QN`, `ln_Q_nmk/dw/ag/Q`, `g_hat`, `ln_Q_E/div/nonfarm` |
| LT_G | g_g (0.857) | `ln_G`, `ln_IG`, `ln_QN_g_target` |

The multi-sector VA-sum trends at different rates (g_qm/g_qnm/g_y); the `yhat_nm_resid` override + de-drifted cyclical companions (`ln_QN_cyc`/`ln_QN_nm_cyc`/`ln_QN_m_cyc`) + `model(balanced_growth_test_tol=1e6)` + `ss_ok` (static resid 2.2e-16) is the verified closure. **DO NOT re-litigate (Wall W1).**

### REMAINING gap-form (de-drifted SS=0) — the conversion targets of THIS plan
**The DEFLATOR / FX-PRICE block.** Confirmed by exhaustive grep: **ZERO of the 24 price-level vars are LT-attached.** They split into two SS-trend classes whose blending into shared composites/ECMs is the entire difficulty:

- **DOMESTIC-anchored** (de-drift by the time-varying `pibar_au`, implicit drift `pi_ss_au=0.625`): `pQ_level_nm` (:1695), `p_Qg_level` (:1622), `p_C_level` (:1770), `p_M_level` (:1773), `p_IB_level` (:1781), `p_IH_level` (:1788), `p_M_ne_level` (:2478), `p_M_e_level` (:2467), `p_X_level` (:2500).
- **DRIFTLESS commodity/FX** (raw accumulators, real-relative-price RWs, SS drift 0 since `dln_pcom=0`/`pi_Q_m=0`/`pi_Q_dw=0`): `p_Qm_level` (:1878), `p_Qdw_level` (:1998), `p_oil_usd_level` (:2120), `p_oil_aud_level` (:2123), `pcm_f_level` (:2094), `pcm_aud_level` (:2117), `e_level` (:2099).
- **Composites that blend the two** (the order-dependency root): `pQ_level` (:1620), the star-targets `p_C_star_level` (:1775), `p_M_ne_star_level` (:2455), `p_M_e_star_level` (:2463), `p_X_star_level` (:2496), `p_IB_star_level` (:1783), `p_IH_star_level` (:1790).
- **Inflation rates** that ride the levels and revert to `pibar_au`: `pi_au` (:1763), `pi_c` (:2480), `piQ` (:1814), `piQ_dom` (:1827) — inherit whatever their levels do; mostly no edit.

### State-audit found a SECOND, EASIER remaining tranche (NOT in this plan's scope but flagged)
The **demand-side quantity LEVELS** (`ln_C` :2058, `ln_IB` :2064, `ln_IH` :2070, `ln_N` :2076, `ln_K` :2079) are **ALSO still de-drifted (SS=0)** — built `*_star (SS=0) + *_level (PAC dev)` with trend restored offline via `dln_c/ib/ih/n` reporting. The Layer-B core pass did NOT touch them. They are bit-identically convertible (same Fix-C→LT pattern, additive trend, no price-composite coupling) and are LOWER-risk/more-self-contained than the price composites. They are a natural second tranche but are **out of scope here** (this plan is the deflator/FX block, the user's stated priority). Listed in the TAIL (§3) as a clean follow-on.

### THE GOVERNING DESIGN DECISION (resolves the whole block; ratify before Phase B1)
The two domestic-deflator framings disagree, and the evidence favours ONE:

> **CARRY ALL NOMINAL DEFLATORS AT THE SINGLE NOMINAL TREND `pi_ss_au` (incl. the commodity-blended composites), and trend the commodity legs as DRIFTLESS REAL-relative prices (`log_growth_factor = 0`).** Then every ECM target trends at `pi_ss_au`, every EC gap is SS=0, the whole block is **bit-identical**, and the model keeps a SINGLE nominal anchor (the correct monetary-model property).

This matches (i) ECB-MC's own design — commodity/competitor/FX inputs enter **net of the GDP-deflator/anchor trend** (`.scratch_refs/ecb_mc_equations.txt` :387, :806–807), and (ii) AUSPAC's own A2 finding (`report_all_levels.m`:27–31) that relative prices are stationary-around-trend long-run, and (iii) `dln_pcom=0` (zero REAL commodity-price growth at SS). **REJECT the "per-deflator blend-rate trends" framing**: letting `p_X_level` trend at 0.625 while its target `p_X_star_level` trends at the 0.20 blend gives a divergent EC gap (≈ −0.425/b_ECM_px), forcing either a permanent real-export-deflator appreciation (which `dln_pcom=0` contradicts) or an unbounded EC. Genuine relative-price trends are economically wrong for AU and not bit-identical — do NOT pursue without explicit user ratification.

The phases below implement the single-anchor design. New params to add near :1018: `pi_ss_au_g = pi_ss_au;` and (only if `de_level` is ever converted) `pi_ss_us_g = pi_ss_us;`.

---

## 2. THE PHASE LIST (ordered safest / most-self-contained FIRST)

### PHASE A — cheap completeness items (do first; near-zero risk)

#### A3. Extend the A2/A3 deflator fit-check (reporting only)
- **(a) Title:** wire `report_all_levels.m`:27–31 ABS-IPD enumeration as the single source of truth for any later in-model `g_p*`, and extend the fit-check to cover all 24 price levels.
- **(b) Edit:** `report_all_levels.m` only (no `au_pac.mod` change). Confirm the enumerated rates (p_C 0.625, p_M 0.234, p_IB 0.183, p_IH 0.841, p_Qg 0.707, p_M_ne_star 0.275, p_M_e_star 0.125, p_X_star 0.20, pQ_level ~0.49) are present; add any missing price-level rows so every level in §1 has a reported trend.
- **(c) Gate:** none needed (report-only, not in `model;`). Optionally run `report_all_levels.m` to confirm it executes.
- **(d) BK risk:** none.
- **(e) Rollback:** revert the single report file.
- **(f) Coupling/order:** touches no composite; pure documentation. Do first so the in-model `g_p*` values (used only if Option-A relative trends are ever ratified) are sourced consistently. NOTE: under the governing single-anchor design these ABS rates are REPORTING numbers, not in-model trends — so A3 stays report-only.

#### A4. Reconcile `report_levels.m` vs `report_all_levels.m`
- **(a) Title:** de-duplicate / clarify the two offline level-reconstruction scripts.
- **(b) Edit:** read both; if `report_all_levels.m` supersedes `report_levels.m` for the deflator block, mark `report_levels.m` as the quantity-side reconstructor and cross-reference; do NOT delete (the quantity de-drifts `dln_c/ib/ih/n` still rely on the offline `+g_*`). Add a header comment in each naming its domain.
- **(c) Gate:** none (report-only).
- **(d) BK risk:** none.
- **(e) Rollback:** revert the two report files.
- **(f) Coupling/order:** none. Do early so the offline trend-reconstruction is unambiguous before the in-model trends change.

> If A3/A4 turn out non-trivial on inspection, time-box them — they are completeness, not blockers. The substantive work is Phase B.

---

### PHASE B — deflator/FX conversion, decomposed in dependency order (self-contained → composite-coupled last)

All phases below ADD `log_trend_var`/`var(log_deflator=…)` declarations alongside the block at :1561–1588. The accumulator LAWS stay UNCHANGED (Dynare adds the LT growth back symbolically; the existing `−pibar_au` de-drift IS the explicit-trend offset). `steady_state_model` entries stay `=0` (the detrended SS). Two reused core-pass mechanisms: **explicit-trend EC offset** (add a deterministic intercept to a `pi_*` equation when an EC differences two different-trend legs) and **cyclical companion** (a de-drifted `*_cyc` var the belief/closure reads, leaving the trending level for the composite).

#### B1. Driftless commodity/FX leaves — `LT_RW` (zero-drift, real-relative RWs) — **DO ABSOLUTE FIRST**
- **(a) Title:** declare the 7 driftless commodity/FX levels as genuine zero-drift trend-vars.
- **(b) Edit:** after :1588 add
  ```
  log_trend_var(log_growth_factor = 0) LT_RW;
  var(log_deflator = LT_RW) pcm_f_level e_level pcm_aud_level p_oil_usd_level p_oil_aud_level p_Qm_level p_Qdw_level;
  ```
  Level laws at :2094, :2099, :2117, :2120, :2123, :1878, :1998 stay UNCHANGED. A zero-drift trend-var detrends by 0.
- **(c) Gate:** both. **Bit-identical under eps_i:** YES (these don't move under a monetary shock; a 0-drift detrend is a no-op).
- **(d) BK risk:** LOW (none, mechanically a no-op declaration).
- **(e) Rollback:** delete the two added lines.
- **(f) Coupling/order:** these are the LEAVES every composite reads (`pcm_aud_level`→`pQ_level_nm` RER leg; `p_oil_aud_level`/`pcm_aud_level`→ trade star-targets; `p_Qm_level`/`p_Qdw_level`→`pQ_level`). Declaring them first makes the downstream composite trends well-defined. CAVEAT: `e_level` is nominal-FX but zero-drift here (the nominal differential lives in report-only `de_level`); keep it that way — moving the differential into `e_level` is a separate IRF-moving decision (TAIL).

#### B2. Trivially-balanced domestic deflators — `LT_P` (single anchor `pi_ss_au`)
- **(a) Title:** declare the domestic deflators whose ECM targets are ALL-domestic (gap SS=0 trivially).
- **(b) Edit:** add `pi_ss_au_g = pi_ss_au;` to the params (near :1018), then after B1's block add
  ```
  log_trend_var(log_growth_factor = pi_ss_au_g) LT_P;
  var(log_deflator = LT_P) p_C_level p_M_level p_IB_level p_IH_level p_M_ne_level p_M_e_level p_X_level p_Qg_level;
  ```
  Level laws (:1622, :1770, :1773, :1781, :1788, :2467, :2478, :2500) stay unchanged. `p_C`/`p_IB`/`p_IH` ECM to all-domestic targets (`p_C_star` = pQ_level_nm + p_M_ne_level; `p_IB_star`/`p_IH_star` = pQ_level_nm + p_M_level), both legs at `pi_ss_au` ⇒ EC gap SS=0. `p_Qg_level` has no star-EC.
- **(c) Gate:** both. **Bit-identical under eps_i:** YES.
- **(d) BK risk:** LOW (leaf accumulators; all-domestic ECMs balance at `pi_ss_au`).
- **(e) Rollback:** delete the LT_P block + the param.
- **(f) Coupling/order:** `p_M_level`/`p_M_ne_level` feed the import/inv star-targets; `p_Qg_level` feeds `pQ_level`. All at the single anchor so the EC gaps stay 0. Must precede `pQ_level` (B5) and the commodity-blended star-targets (B6). The ONE caveat — the housing Tobin-Q `(p_IH_level − p_C_level)` at `ln_ih_level`:1672 — stays bit-identical BECAUSE both are on `LT_P` at the same 0.625, so their difference has zero trend. (This is the single most important reason NOT to use per-deflator blend rates here.)

#### B3. `pQ_level_nm` keystone + `theta_rer` cyclical companion
- **(a) Title:** declare the non-mining VA-price hub at `pi_ss_au`; re-point its real-RER commodity closure to a de-drifted companion.
- **(b) Edit:** add `pQ_level_nm` to the `LT_P` var-list (or a dedicated `LT_PQNM`=`pi_ss_au_g`). Add a new endogenous `pQ_level_nm_cyc` (de-drifted: `pQ_level_nm_cyc = pQ_level_nm_cyc(-1) + (diff_of pQ_level_nm − pi_ss_au)`, SS=0). At :1695 change the closure term
  `+ theta_rer*(pcm_aud_level(-1) - pQ_level_nm(-1))`  →  `+ theta_rer*(pcm_aud_level(-1) - pQ_level_nm_cyc(-1))`
  so the real-RER gap differences two driftless objects (`pcm_aud_level`@0 and `pQ_level_nm_cyc`@0) instead of a 0-trend commodity level against a 0.625-trend nominal level. The trend subtraction is an additive constant ⇒ bit-identical.
- **(c) Gate:** both — **especially check_bk (REGIME=2)**. **Bit-identical under eps_i:** YES at REGIME=0; REGIME=2 must be explicitly verified (this is the only deflator that is a forward PAC host, belief `pac_expectation_pac_pQ_nm` :1691). The cyclical companion is the device that avoids `h_pac_pQ_nm` regen.
- **(d) BK risk:** MEDIUM (REGIME=2 belief host; `pcm_aud_level` cointegration historically pushes `n_exp`). Confirm `n_exp == nfwd` (forward gate) and no `h_pac` regen.
- **(e) Rollback:** revert the closure term to read `pQ_level_nm(-1)`, remove `pQ_level_nm_cyc`, remove `pQ_level_nm` from the LT var-list.
- **(f) Coupling/order:** `pQ_level_nm` is the KEYSTONE — it is the domestic leg of EVERY star-target and of `pQ_level`. Convert it AFTER B2 (its consumers' all-domestic legs already trend at `pi_ss_au`) and BEFORE B5/B6 (which read it). The `theta_rer` term is the single genuinely-coupled hard piece (a nominal price error-correcting to a driftless commodity price) — the companion makes it a real gap.

#### B4. (folded into B3) — no separate phase
The state audit's two domestic assessments both isolate the `theta_rer` term as THE substantive respec; it is handled inside B3. No standalone phase.

#### B5. `pQ_level` composite — derived-blend / override + ss_ok
- **(a) Title:** declare the GDP-VA-price composite, accepting the mixed-trend BGP false-positive.
- **(b) Edit:** `pQ_level` (:1620) is a contemporaneous weighted sum of `pQ_level_nm`@`pi_ss_au` + `p_Qm_level`@0 + `p_Qg_level`@`pi_ss_au` + `p_Qdw_level`@0. Declare it on `LT_P` (the dominant nominal trend) — the mining/dwelling slices contribute 0 real-relative drift (the honest statement that commodity/dwelling VA prices fall vs the GDP deflator at the BGP). Rely on `model(balanced_growth_test_tol=1e6)` (already set, :1588) + `ss_ok` for the cross-trend-var cancellation, exactly as the F2 VA-sum / `yhat_nm_resid` are handled. Add to the LT_P var-list: `pQ_level`. (Equation at :1620 unchanged.)
- **(c) Gate:** both. Verify `ss_ok` static residual stays ~2e-16. **Bit-identical under eps_i:** YES (additive override). `piQ` (:1821) and `piQ_dom` (:1830) are inflation RATES (differences of `pQ_level`), SS-stationary regardless — NO edit (the Divisia reweighting term is 2nd-order = zero at order 1).
- **(d) BK risk:** LOW-MEDIUM (the derived-blend BGP false-positive is the already-surmounted core-pass wall, not a new mode).
- **(e) Rollback:** remove `pQ_level` from the LT_P var-list.
- **(f) Coupling/order:** `pQ_level` AGGREGATES all component LTs (`pQ_level_nm`, `p_Qm_level`, `p_Qg_level`, `p_Qdw_level`) ⇒ all of B1+B2+B3 must be declared first. This is the price analog of the VA-sum override.

#### B6. The 3 commodity-blended ECM targets — `p_M_ne_star_level`, `p_M_e_star_level`, `p_X_star_level`
- **(a) Title:** declare the trade/import star-targets as identities of already-declared trend-vars; rely on override + ss_ok for the cross-trend EC cancellation.
- **(b) Edit:** these blend a domestic leg (`pQ_level_nm`@`pi_ss_au`) with a driftless commodity leg (`pcm_aud_level`/`p_oil_aud_level`@0): `p_M_ne_star` (:2455) → 0.275 blend; `p_M_e_star` (:2463) → 0.125; `p_X_star` (:2496) → 0.20. Their EC gaps `(p_star − p_level)` are GENUINELY stationary (a depreciation/commodity shock moves both, mean-reverts) but symbolically trend-mismatched. Declare each as an identity of declared trend-vars (no own trend-var) and let `balanced_growth_test_tol=1e6` + `ss_ok` carry the cancellation. The deflators `pi_m_ne` (:2459), `pi_m_e` (:2470), `pi_x` (:2503) need NO edit — the SR forcing terms (`b_sr_*·(pcm/oil_aud − ·(-1))`) are differences of driftless levels (SS=0 already, = AUSPAC's analog of ECB's relative-to-`DE_YED` SR terms).
- **(c) Gate:** both. Verify `ss_ok` static residual stays ~2e-16. **Bit-identical under eps_i:** YES.
- **(d) BK risk:** LOW-MEDIUM (override class). The error-prone part is confirming the EC gap is carried by the override, not leaking onto a real channel — watch `ss_ok`.
- **(e) Rollback:** remove the star-targets from the LT declarations.
- **(f) Coupling/order:** read `pQ_level_nm` (B3) and the commodity leaves (B1) ⇒ LAST. These are the 3 genuinely trend-mismatched ECMs; everything else balanced trivially.

> Note: `p_C_star_level` / `p_IB_star_level` / `p_IH_star_level` are NOT in B6 — both their legs are domestic (`pQ_level_nm`, `p_M*_level`, `p_C_level`), so they balanced trivially under B2/B3 and need no override.

---

### RECOMMENDED ATOMIC ORDER (each individually BK-gateable)

| # | Phase | what | trend | mechanism | BK risk | bit-id eps_i |
|---|---|---|---|---|---|---|
| 1 | A3 | deflator fit-check extension (report only) | — | report file | none | n/a |
| 2 | A4 | reconcile the two level-report scripts | — | report file | none | n/a |
| 3 | B1 | 7 driftless commodity/FX leaves → `LT_RW` | 0 | zero-drift LT | LOW | YES |
| 4 | B2 | 8 trivially-balanced domestic deflators → `LT_P` | pi_ss_au | single-anchor LT | LOW | YES |
| 5 | B3 | `pQ_level_nm` keystone + `theta_rer` `_cyc` companion | pi_ss_au | LT + cyclical companion | MED (R2 belief) | YES (verify R2) |
| 6 | B5 | `pQ_level` composite | pi_ss_au (blend override) | override + ss_ok | LOW-MED | YES |
| 7 | B6 | 3 commodity-blended star-targets | identity (mixed) | override + ss_ok | LOW-MED | YES |

---

## 3. TAIL — DO NOT EXECUTE NOW WITHOUT RATIFICATION

### 3a. Demand-side quantity LEVELS tranche (easy, but out of THIS plan's scope)
`ln_C` (:2058), `ln_IB` (:2064), `ln_IH` (:2070), `ln_N` (:2076), `ln_K` (:2079) are still de-drifted (SS=0); the Layer-B core pass skipped them. They are bit-identically convertible (same Fix-C→LT pattern, additive trend, NO price-composite coupling) and LOWER-risk than the price block. A clean follow-on tranche after Phase B. Not started here because the deflator/FX block is the stated priority.

### 3b. Layer C1/C2 — bounded live current account (IRF-MOVING, RATIFY FIRST, HIGH risk)
The W9 `theta_nfa=0.05` stock-EC (:2357) does NOT make this free. The current `tb_gap` (:2351) is built from STATIONARY cointegrating residuals (SS=0 ⇒ `nfa_gdp` deterministic increment 0 ⇒ bounded I(1)). C1 wants `tb_gap` rebuilt from RAW trending levels (`w_x·ln_x_level − w_m·ln_m_level`), which acquires a deterministic increment `w_x·g_x − w_m·g_m = 0.25·1.06 − 0.23·1.351 = −0.046 pp/q` ⇒ pushes `nfa_gdp` to **I(2)** (the EC damps a level, not a flow drift). Genuine C1/C2 (ECB `DE_NFAN`/`DE_Y_DNFAN` normalized-by-`YEN(-1)` form) needs a LIVE nominal-GDP denominator (the nominal-P·Q go-live is a prerequisite) + path-B `nfa_gdp` rework. HIGH risk (I(2) boundary, REGIME=2 near-unit-root surface), IRF-moving, payoff is architectural fidelity not AU economics (C3 dead). **Do ONLY gated behind, and as part of, the nominal-P·Q go-live — never standalone.** C3 (NFA→consumption, `kappa_nfa>0`): SKIP — AU-data-rejected (financial-wealth MPC wrong-signed/insignificant; super-dominated).

### 3c. Broad §4 attempt-list (scope/risk)
- **Nominal-P·Q go-live (§4 #11) — highest value, the user's motivating gap.** Already SCOPED & quantified: order-1 reweighting is intrinsically second-order ⇒ production bit-identical; the live effect is small/nominal (`piQ` +0.035pp on a 10% ToT). The genuine go-live is the nonlinear-deterministic path (`solve_backward_nl.m`, already executed/verified airtight, read-only ⇒ zero-BK-risk activation) NOT a first-order equation flip. Building the live nominal-GDP hub (for inventory nominal-closure + C1/C2 denominator) is the larger lift (MEDIUM risk). This is the keystone most other ECB-MC gaps route through.
- **Inventory STOCK system (§4 #3) — MEDIUM value, MED-LOW risk.** Add `ln_SIV` I(1) state + level-EC to a trend stock/GDP ratio; `iv_gap` becomes its flow difference. The nominal-residual-closure half waits for the nominal-P·Q hub. ~½–1 session, one new mode, 3-regime gate.

### 3d. KEEP-AND-DOCUMENT (deliberate AU divergences + walls — do NOT force toward ECB-MC)
- **W1 (wall):** retiring `yhat_nm_resid` / "F2-refactor" is NOT achievable — intrinsic to a multi-sector VA-sum trending at different rates; the override + `ss_ok` IS the correct way to run it.
- **W2 (wall):** forward-regime (REGIME=1/2) TRENDING dd breaks BK (needs `trend_component_model`) — DEFER (Layer D). The cyclical companions are the bridge.
- **House-price cointegration LEVEL target (§4 #6):** AU income/stock cointegration unidentified; population-driven `hd_gap` (+0.85, t=2.2) is the identified substitute. Forcing it re-opens the `ph_gap` near-unit-root / wrong-signed growth-neutrality BK risk. `ph_gap` (:2629) stays a stationary RW (no `p_H_level`).
- **Consumption LR wealth / 3-way permanent-income target (§4 #7):** double-walled — financial-wealth MPC data-rejected AND a wealth-LEVEL in the LR target breaks gap-reversion. Housing-wealth-in-SR (`alpha_c_w·wealth_gap`, :1638) is the empirically-justified AU form.
- **Active RBA Taylor rule, endogenous AUD/UIP (`s_gap` :2333, `pv_i_uip` :2326), no sovereign premium, reduced-form `c_hat` (:1645), severed financial-wealth→C (`kappa_nfa=0`), behavioural fiscal + gated debt rule, inventory flow-AR (`iv_gap` :2551 stock-divergent):** all Layer-E deliberate divergences. The FX block is ALREADY in ECB-BASE stationary-gap form (`s_gap`/`pv_i_uip` are stationary gaps, ECB-(RE)BASE WP2965 Eq10) — no conversion, no UIP-balance problem; `e_level` is the zero-drift B1 declaration; `de_level` (:2105) stays the report-only PPP-drift home of the nominal-FX differential.

---

## 4. HONEST RISK NOTE
The deflator/FX conversion is **core-pass-class effort and strictly order-dependent**: the composites (`pQ_level`, the star-targets) read the component deflators, and `pQ_level_nm` is the keystone domestic leg of all of them, so the leaves (B1) and trivially-balanced domestics (B2) MUST land before the keystone (B3), the composite (B5), and the trend-mismatched star-targets (B6). The governing single-anchor design makes the bulk bit-identical, but **two phases will probe the blend-mismatch wall**: B3's `theta_rer` term (a nominal price error-correcting to a driftless commodity price — needs the `pQ_level_nm_cyc` companion to stay a REAL gap), and B5/B6 (the mixed-trend composites that trip Dynare's symbolic BGP test and must lean on `balanced_growth_test_tol=1e6` + `ss_ok` exactly as the surmounted F2 VA-sum / `yhat_nm_resid` wall did). Expect at least one of these to need a respec (a missing explicit-trend EC offset, or a cyclical companion) on first gate; the diagnostic is simple — the FIRST deviation from byte-identical monetary IRF, or an `ss_ok` static residual that leaves the ~2e-16 band, signals the missing offset/companion. Bit-identicality under `eps_i` holds for ALL phases because commodity prices, the FX accumulator, and `pibar_au` do not move under a monetary shock (orthogonal to `eps_i`), so every added LT trend is deterministic/additive; the risk concentrates in REGIME=2 at B3 (the only forward PAC host) — gate it under both regimes and confirm `n_exp == nfwd` with no `h_pac` regen.

---

## 5. EXECUTION RESULTS (2026-06-18, branch `ecbmc-levels-migration`) — and the CORRECTED recipe

**Baseline (this branch):** REGIME=0 `yhat_au` −0.2617%@Q8, `max|eig|=1.000000`, static resid 2.220e-16; HYBRID −0.2987%, `max|eig|=1.086957`, n_exp=3==nfwd. (The plan's −0.349% was an older state.)

### ✅ B1 — driftless commodity/FX leaves → `LT_RW` (zero-drift): DONE, BIT-IDENTICAL, committed `d24e618`
The 7 real-relative-price RWs (`pcm_f_level, e_level, pcm_aud_level, p_oil_usd_level, p_oil_aud_level, p_Qm_level, p_Qdw_level`) are now genuine zero-drift trend-vars. Both gates **byte-identical** (REGIME=0 −0.2617%@Q8 / max|eig|=1.000000 / resid 2.22e-16; HYBRID −0.2987% / 1.086957 / n_exp=3==nfwd). A 0-growth `log_deflator` detrend is a true no-op, and these leaves enter composites only as driftless levels, so no eig perturbation.

### ❌ B2 / B2a — single-anchor nominal-deflator conversion: FAILS the gate. The plan's atomic decomposition was WRONG here.
Two independent failures, both diagnosed precisely:

1. **EC trend-mismatch → `ss_ok` fails (static residual).** Adding `LT_P`(pi_ss_au) to the de-drifted deflator levels first gave resid = **0.625 = pi_ss_au** (the level laws `X = X(-1)+(pi-pibar_au)` have SS increment 0, inconsistent with a pi_ss_au trend). Adding the `+pi_ss_au` law offset fixed the LEVEL laws (resid → 0.0625) but the residual MOVED to the inflation-rate **EC equations** (`pi_c −0.0555, pi_ib −0.0438, pi_ih −0.0050, pi_m_e −0.0625, pi_m_ne −0.0159, pi_x −0.0217`). Cause: each EC `b_ECM·(p_*_star_level(-1) − p_*_level(-1))` now differences a pi_ss_au-trending **level** against a **target that trends slower** — either `pQ_level_nm` (not yet converted) or a **DRIFTLESS commodity leg** (`pcm_aud_level`/`p_oil_aud_level`, which by design trend at 0). Dynare's static lag-offset makes the gap `= b_ECM·pi_ss_au ≠ 0`. The plan's "override + ss_ok" does NOT fix this — ss_ok is exactly what breaks.

2. **`pQ_level` composite coupling → `eig` fails.** Even converting ONLY the genuinely-standalone govt deflator `p_Qg_level` (no star-EC, no belief, no commodity blend) fixed `ss` (resid 2.22e-16) and kept the IRF byte-identical, but pushed **max|eig| → 1.000016 > 1+1e-6**. Cause: `p_Qg_level` feeds the GDP-deflator composite `pQ_level` (:1634), which aggregates ALL VA-price deflators and is NOT itself converted — a deflator trending at pi_ss_au inside a stationary composite is a trend imbalance that perturbs the unit-root mode. (B1's zero-drift leaves don't do this.)

**⇒ DEFINITIVE: the nominal-deflator block is FULLY COUPLED and cannot be converted deflator-by-deflator.** Every nominal deflator feeds `pQ_level`, and the EC web ties them through `pQ_level_nm` (a belief-PAC host) and the driftless commodity legs. The conversion must land as ONE integrated change. This CONFIRMS the roadmap's "deflator/FX = delicate, core-pass-class follow-up" verdict and CORRECTS this plan's atomic single-anchor decomposition.

### THE CORRECTED INTEGRATED RECIPE (one atomic change, for a focused follow-up session)
Do ALL of the following together, then gate both regimes (expect bit-identical: commodity prices, FX, pibar_au are orthogonal to eps_i):
1. **`pQ_level_nm` keystone (the hard part — belief host).** Declare on `LT_P`; add a de-drifted companion `pQ_level_nm_cyc = pQ_level_nm_cyc(-1) + (diff(pQ_level_nm) − pi_ss_au)`; route ITS self-EC `b0_pQ·(piQ_hat(-1) − pQ_level_nm(-1))` and the `theta_rer·(pcm_aud_level(-1) − pQ_level_nm(-1))` term to read `pQ_level_nm_cyc`; add `+pi_ss_au` to the `diff(pQ_level_nm)` RHS so it trends. **VERIFY whether `pac_expectation_pac_pQ_nm` / the `h_pac` companion reads `pQ_level_nm`** — if so, re-point to `pQ_level_nm_cyc` to avoid an `h_pac` regen (the deferred prerequisite). This is the genuine risk (REGIME=2 forward PAC host).
2. **8 deflator levels** (`p_C/M/IB/IH/M_ne/M_e/X/Qg_level`) → `LT_P`, each law `+ pi_ss_au` offset (detrended dynamics unchanged).
3. **6 star-targets** → `LT_P`. `p_C/IB/IH_star` blend only pi_ss_au-trending legs (no respec). The 3 commodity ones (`p_M_ne/M_e/X_star`) must have their DRIFTLESS leg respec'd as a REAL spread vs the domestic trend (e.g. `p_X_star = pQ_level_nm + (1−w_px_va)·(p_oil_aud_level − pQ_level_nm_cyc)` ≡ original in detrended terms) so the target trends at pi_ss_au and the EC gap is stationary.
4. **`pQ_level` composite** → `LT_P` (override + `balanced_growth_test_tol` + ss_ok for the mixed-trend VA-sum, exactly like the F2 wall). Trend-balancing `pQ_level` is also what removes the B2a eig perturbation.
5. `piQ`/`piQ_dom` (inflation rates = diffs of `pQ_level`) need NO edit.

**Net:** B1 banked (driftless leaves trending, bit-identical). The nominal-deflator conversion is one integrated, belief-host-touching change — a dedicated session, gated as above. It is REPRESENTATIONAL (the production dynamics are already correct/bit-identical); the value is literal ECB-BASE "authors-recognise-it" levels for the price block.

---

## 6. ✅ INTEGRATED CONVERSION DONE — deflator/FX block is now trending levels (commit `0109e8d`, bit-identical both regimes)

The "core-pass-class wall" was surmounted in one integrated change (the §5 recipe, executed). The whole nominal-deflator/FX block now reads as genuine ECB-BASE trending I(1) levels at the single anchor `pi_ss_au`:
- **8 deflator level laws** `+ pi_ss_au` offset; **16 vars on LT_P** (`p_C/M/IB/IH/M_ne/M_e/X/Qg_level`, `pQ_level_nm`, `pQ_level`, the 6 star-targets); **commodity/FX leaves stay LT_RW** (driftless, B1).
- **Keystone `pQ_level_nm`**: rewritten as an EXPLICIT accumulator (a `diff()` aux on a trending var defaults its SS to 0, not `pi_ss_au` — that was the last residual); its self-EC, momentum, and `theta_rer` routed through a de-drifted companion `pQ_level_nm_cyc` (= production `pQ_level_nm` detrended).
- **NO belief regen** — `pac_expectation_pac_pQ_nm` reads `piQ_hat` + gaps, never `pQ_level_nm`; HYBRID `n_exp=3==nfwd` held (the deferred `h_pac` prerequisite turned out NOT to bind, because the belief never referenced the keystone level).
- **`pQ_level` composite + 3 commodity star-targets** respec'd: driftless legs LIFTED to `pi_ss_au` via the `(pQ_level_nm - pQ_level_nm_cyc)` trend (=0 detrended) so every EC gap is stationary and `pQ_level` genuinely trends `pi_ss_au` (this is also what removed the B2a eig perturbation).
- **`piQ`/`piQ_dom`** subtract the constant `pi_ss_au` from the now-trending level-diffs (the Divisia reweighting stays a 2nd-order deviation×deviation product, inert at order 1).

**Gates (byte-identical):** REGIME=0 `yhat_au` −0.2617%@Q8 / max|eig|=1.000000 / resid 2.22e-16; HYBRID −0.2987% / max|eig|=1.086957 / `n_exp=3==nfwd` / resid 2.22e-16. Representational only (production dynamics unchanged). **The price block is no longer in gap form.** Remaining gap-form tranche (TAIL §3a): the demand-side QUANTITY levels (`ln_C/IB/IH/N/K`) — a clean, lower-risk follow-on (no price-composite coupling).

---

## 7. FINAL STATUS — all tranches resolved (2026-06-18, branch `ecbmc-levels-migration`)

**The levels representation is COMPLETE: the entire LIVE model is now genuine ECB-BASE trending I(1) levels** (the deflator/FX block + the expenditure-quantity block both converted, bit-identical, on top of the prior Layer-B supply/VA/GDP core). Tranche-by-tranche:

| Tranche | What | Status |
|---|---|---|
| **B (deflator/FX)** | nominal deflators + keystone + composites + star-targets → LT_P; commodity/FX leaves → LT_RW | ✅ DONE bit-identical (`0109e8d`, `d24e618`) |
| **§3a C/IB/IH/K** | expenditure quantities + aggregate capital → LT_Y/LT_IB/LT_IH | ✅ DONE bit-identical (`<this batch>`) |
| **§3a ln_N** | employment level | ◐ LEFT de-drifted — entangled with the ag/non-farm carve (`ln_N_nonfarm→yhat_nonfarm→live potential`); needs ln_N_ag + the non-farm chain co-trended. Employment-as-deviation is defensible; small residual. |
| **A3/A4** | report-only deflator fit-check extension + reconcile the two offline level scripts | ○ OPTIONAL completeness (report files only; no model/IRF/levels-form effect). Deferred — not a blocker. |
| **§3c inventory STOCK** | replace flow-AR(1) `iv_gap` with an I(1) stock-EC; flow = stock diff | ⛔ RATIFY-FIRST (IRF-MOVING). Only the real stock-EC half is doable now — the nominal-residual-closure half needs the nominal-P·Q hub. Not a levels-representation item (a new structural state). Scoped, not executed. |
| **§3b C1/C2 live CA/NFA** | rebuild `tb_gap` from raw trending levels; bounded live `nfa_gdp` | ⛔ GATED by a HARD I(2) WALL: raw trending `w_x·ln_x_level − w_m·ln_m_level` has deterministic increment `w_x·g_x − w_m·g_m = 0.25·1.06 − 0.23·1.351 ≈ −0.046 pp/q`, so `nfa_gdp` becomes I(2) (the W9 `theta_nfa` EC damps a level, not a flow drift). Needs a LIVE nominal-GDP denominator (nominal-P·Q hub) + path-B `nfa_gdp` rework. C3 (NFA→consumption) is AU-data-rejected. Forcing it BREAKS BK — do only as part of the nominal-P·Q go-live. |
| **§3d keep-and-document** | active RBA Taylor rule, endogenous AUD/UIP, no sovereign premium, reduced-form consumption, severed financial-wealth→C, behavioural+gated fiscal, walls W1 (yhat_nm_resid override intrinsic) / W2 (forward-regime trending breaks BK) | ✅ DOCUMENTED divergences — deliberate AU adaptations / data-rejected; NOT converted (the cross-check established forcing them reduces fidelity). |

**Net:** every BIT-IDENTICAL levels conversion is done — the price block and the expenditure-quantity block now read as trending I(1) levels, byte-identical on both gates. What remains is (a) one entangled employment reconstruction (`ln_N`, small), (b) report-only housekeeping (A3/A4, optional), and (c) the genuinely IRF-MOVING structural-fidelity tranches (inventory stock, live CA/NFA) which the plan correctly gates behind ratification + the nominal-P·Q hub + (for C1/C2) the hard I(2) wall. The nominal-P·Q go-live activation path itself is already built and verified (`solve_backward_nl.m`, `c1ccfcd`).

---

## 8. RATIFIED IRF-MOVING SESSION (2026-06-18, branch `ecbmc-sfc-irf-moving`) — structural tranches

After merging the bit-identical levels work to `main`, executed the ratified IRF-moving structural tranches.

### ★ BGP constraint (user-directed) — bit-identical, the key enabler (`2058fda`)
Constrained ALL real-aggregate LONG-RUN drifts to the supply BGP `g_y`: `g_x/g_m/g_world/g_qm/g_ib/g_ih/g_g` (g_qnm auto via its VA-weighted offset). The off-BGP ABS rates (exports 1.06, imports 1.351, mining 1.06, ...) were the 1990-2025 China-boom finite-sample rates; as the SS trend they made the trade balance & NIIP/GDP TREND (the deterministic I(2) wall). The boom is now a TRANSITIONAL deviation, not the BGP. Each `g_*` is de-drifted (cancels its LT trend) ⇒ **BIT-IDENTICAL gap dynamics**; the win is a stationary external sector. Trade-balance drift `w_x·g_x − w_m·g_m`: −0.046 → +0.015 (absorbed into a bounded NIIP).

### C1/C2 — nominal-P·Q hub live; deterministic I(2) cured; actual-CA frontier mapped (`0c18ec3`)
- **Nominal-P·Q HUB built & live**: `ln_YEN = ln_Q + pQ_level`, `ln_XN = ln_x_level + p_X_level`, `ln_MN = ln_m_level + p_M_level` (ECB `DE_YEN/DE_XTN/DE_MTN`) — genuine trending I(1) nominal GDP/exports/imports (`LT_YEN` at `g_y+pi_ss_au`). The model previously lacked live nominal aggregates.
- **C1/C2 result**: the BGP constraint CURED the deterministic I(2) external trend. But a fully-ACTUAL nominal current account STILL drifts under the HYBRID forward-jumper regime — tested: nominal-price-level `tb_gap` blew `nfa_gdp` to +1136%, real-volume-share +499% (tail drift ~10 ≫ 0.05) — because the nominal price levels carry permanent monetary shifts (price-level non-neutrality) AND the real shares carry permanent FX / export-capacity→potential components under the forward jumpers. So `tb_gap` RETAINS the bounded EC-residual construction (BK-safe both regimes; `nfa_gdp` +6.57% converges). **Residual frontier**: actual nominal CA under the HYBRID forward jumpers — deeper than the deterministic I(2) trend, would need the forward-regime trend_component_model (Layer D).

### §3c inventory stock-EC (ECB DE_SIVR) — IRF-MOVING, gated (`<inv commit>`)
Replaced the flow-AR(1) `iv_gap` with a stock-EC: `iv_stock` builds procyclically + reverts (speed `lambda_iv`); the GDP flow `iv_gap = Δiv_stock` (hump-and-reverse). `eps_iv` now has NO permanent GDP level effect (cumulative flow = 0). Monetary trough slightly shallower (REGIME=0 −0.2617→−0.2567%; HYBRID −0.2987→−0.2927%) as the inventory drawdown offsets the contraction. Both gates PASS. `lambda_iv=0.20` is a CALIBRATED PLACEHOLDER — FLAG: estimate on ABS 5206 inventory stock/GDP.

### IRF-MOVING SESSION — FINAL STATUS
| Item | Status |
|---|---|
| BGP constraint (balanced external sector) | ✅ DONE bit-identical (`2058fda`) — cures the deterministic I(2) wall |
| Nominal-P·Q hub (ln_YEN/XN/MN) | ✅ LIVE trending nominal aggregates (`0c18ec3`) |
| C1/C2 live current account | ◐ deterministic I(2) CURED; `nfa_gdp` bounded; actual-nominal-CA-under-HYBRID = forward-jumper frontier (Layer D) |
| §3c inventory stock-EC | ✅ DONE IRF-moving, gated (`<inv>`); `lambda_iv` placeholder to estimate |
| C3 (NFA→consumption) | ⛔ AU-data-rejected (kept report-only, kappa_nfa=0) |
