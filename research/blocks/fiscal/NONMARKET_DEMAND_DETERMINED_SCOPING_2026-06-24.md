# Non-market rebuild — demand-determined HUC, PEER-A style (SCOPING)

*2026-06-24. Decision taken (AskUserQuestion): **full demand-determined** non-market output, PEER-A template; **scope first** (this doc) before touching `au_pac.mod`.*
*Source for the target design: `research/PEERA_MODEL_SCOPING_2026-06-24.md` §10, §13.1. Current-state line refs are to `dynare/au_pac.mod`.*

---

## 1. The decision and the one change it implies

PEER-A models the non-market sector (HUC = public admin + education + health) as **one demand-determined industry**: output `ghuc` tracks the I-O-weighted **demand** aggregate `eghuc = chuc (private health/edu consumption) + cong (govt consumption) + igg/ige (govt investment) + exports (intl education)`, error-correcting to an I-O supply norm; the public/private (funder-vs-provider) mix lives **entirely in the demand weights**, not in a production split; pricing is **public-sector cost-plus on ULC**; there is **no explicit productivity term** on the output (productivity shows up only because demand tracks the richer economy → Baumol on the price side).

AUSPAC already matches PEER-A on **two of three** axes:
- **Pricing** — `pi_g` is cost-plus on the public wage `pi_w_nmk` with `prod_pub≈0` (Baumol). [au_pac.mod:2755](dynare/au_pac.mod#L2755). ✓ keep.
- **No TFP on output** — `dln_y_star_nmk` carries no `dln_tfp`. [2055](dynare/au_pac.mod#L2055). ✓ keep.

The **one divergence** is the output driver:

| | AUSPAC now | PEER-A target |
|---|---|---|
| Non-market **output** | *Cost/potential-anchored*: potential = govt-cost share `theta_g_nmk·(dln_g−g_g)` + public capital + aggregate-trend residual; output = potential + a tiny cyclical gap | *Demand-determined*: output = I-O demand aggregate (private health/edu C + govt C + govt I + intl-edu X), ECM to a supply norm |

So the rebuild = **move the govt-cost-share driver out of *potential* and re-express the whole sector as a demand aggregate that error-corrects to a supply norm** — exactly the architecture the **non-mining market** sector already uses.

## 2. The template already exists in-model (this de-risks the whole job)

The non-mining **market** block is *already* a demand-determined ECM, and it is live, gated, and BGP-safe. We mirror it for non-market.

- **Demand aggregate** ([dln_Q_nm_dem, 2809](dynare/au_pac.mod#L2809)):
  `dln_Q_nm_dem = w_c*m_c*(dln_c−g_c) + w_ib*m_ib*(...) + w_ih*m_ih*(dln_ih−g_ih) + w_gc*m_g*(dln_g−g_g) + w_gi*m_ib*(dln_ig−g_g) + w_x*m_x*(dln_x−g_x) − theta_dem*yhat_nm_resid(−1) + w_qn_nm*g_qnm;`
  — each expenditure leg × its **market VA content** `m_i`, minus an EC term `−theta_dem·gap(−1)` pulling demand back to potential, plus the BGP offset.
- **Realized gap = demand level − potential** ([yhat_nm_resid, 2817](dynare/au_pac.mod#L2817)):
  `yhat_nm_resid = ln_Q_nm_dem − w_qn_nm*ln_QN_nm − kappa_mqc*qn_m_abs + w_qn_nm*eps_q;`
- It feeds headline `ln_Q` **as a level** ([2199](dynare/au_pac.mod#L2199)): `ln_Q = w_qn_m·ln_Q_m + w_qn_nm·ln_QN_nm + yhat_nm_resid + w_qn_nmk·ln_Q_nmk + w_qn_dw·ln_Q_dw + iv_gap + w_qn_ag·ln_Q_ag;`
- **Load-bearing closure**: `Σ_i w_i·m_i ≈ w_qn_nm` keeps GDP-P = GDP-E reconciled ([1258-1260](dynare/au_pac.mod#L1258), [1193](dynare/au_pac.mod#L1193)). The non-market analogue must satisfy `Σ_i w_i·(nmk VA content)_i ≈ w_qn_nmk`.

## 3. Current non-market block (what we replace / keep), verbatim

- **Potential growth** [2055](dynare/au_pac.mod#L2055): `dln_y_star_nmk = g_y + theta_g_nmk*(dln_g−g_g) + kappa_qk_g*dln_k_g(−1) + (1−theta_g_nmk−kappa_qk_g)*(dln_y_star(−1)−g_y) + nmk_trend + eps_y_nmk;`  → **REPLACE** the cost driver `theta_g_nmk·(dln_g−g_g)`; this leg becomes a *demand* leg.
- **Potential level** [2137](dynare/au_pac.mod#L2137): `ln_QN_nmk = theta_g_nmk*ln_G + kappa_qk_g*ln_K_g(−1) + ln_nmk_resid + (1−theta_g_nmk−kappa_qk_g)*(ln_pot_trend + ln_QN_cyc(−1)) + kappa_qk_g*g_y;` → **REBUILD** as a pure supply norm `ln_QN_nmk_sup` (no `theta_g_nmk·ln_G`).
- **Realized output** [2141](dynare/au_pac.mod#L2141): `ln_Q_nmk = ln_QN_nmk + yhat_nmk_gap;` → keep the *form*, but `yhat_nmk_gap` becomes demand-minus-supply, not a thin AR(1).
- **Cyclical gap** [1885](dynare/au_pac.mod#L1885): `yhat_nmk_gap = rho_nmk*yhat_nmk_gap(−1) + beta_nmk_xed*yhat_us + beta_nmk_c*yhat_nm_resid(−1) + eps_nmk;` → **REPLACE** by the demand-aggregate ECM. The two existing legs (`beta_nmk_xed` intl-edu, `beta_nmk_c` private health/edu) are absorbed as *named demand legs* of the new aggregate (intl-edu export leg; private-consumption leg).
- **Employment** [2150](dynare/au_pac.mod#L2150): Leontief on `dln_Q_nmk`. → **KEEP** unchanged (PEER-A's HUC employment is a reduced form too; it now responds to demand-driven output automatically).
- **Pricing** `pi_g` [2755](dynare/au_pac.mod#L2755). → **KEEP** unchanged.
- **GDP-P own-production accounting** `ln_QN_g` [2066](dynare/au_pac.mod#L2066) (subtracts tax-financed provision from private income inside `c_hat`). → **RE-EXAMINE**: this currently keys off `theta_g_nmk·(dln_g−g_g)`; the income-netting must follow the govt-funded *demand* leg in the new design (Open Q2).

## 4. Target architecture

### 4.1 Supply norm (pure, no govt cost driver)
`ln_QN_nmk_sup` = administered-sector capacity: public + private health/edu provision capacity. Build it like `ln_QN_nm` but **without CES wage-substitution** (administered type — PEER-A's PBS/HUC reduced form):

```
dln_y_star_nmk = g_y + kappa_qk_g*dln_k_g(-1)
               + (1 - kappa_qk_g)*(dln_pop_bar + dln_emprate + dln_lfp_star + dln_h_star)
               + nmk_trend + eps_y_nmk;
```
- Drops `theta_g_nmk*(dln_g−g_g)` (now a demand leg) and the aggregate-potential drag residual (no longer needed — demand, not the trend residual, now carries the cyclical scaling).
- Keeps public capital `kappa_qk_g` and the care-economy `nmk_trend` leaf.
- **No `dln_tfp`** on the labour-supply leg (Baumol; same choice as today). Note this means a uniform TFP gain raises non-market *demand* (via the richer economy lifting C, G, X) but not non-market *supply-per-worker* — i.e. employment scales with demand, exactly PEER-A's behaviour. **Cross-check the TFP-neutrality gate** (Open Q3).
- `ln_QN_nmk_sup = ∫ dln_y_star_nmk` (bit-identical pairing, mirror [2128](dynare/au_pac.mod#L2128)).

### 4.2 Demand aggregate (the core new object)
Mirror `dln_Q_nm_dem`, with **non-market VA-content** weights `n_i`:

```
dln_Q_nmk_dem = w_c *n_c *(dln_c -g_c)                          // private health/edu consumption (chuc)
              + w_gc*n_gc*(dln_g -g_g)                          // govt consumption own-production (cong)  [= old theta_g_nmk leg]
              + w_gi*n_gi*(dln_ig-g_g)                          // govt investment provided by HUC (igg/ige)
              + w_x *n_x *(dln_x -g_x)                          // intl-education exports                  [replaces beta_nmk_xed*yhat_us]
              - theta_dem_nmk*yhat_nmk_gap(-1)                  // EC to supply norm
              + w_qn_nmk*g_y;                                   // BGP offset
```
- `n_gc = w_nm_g` (=0.581727) — the existing, audited govt→non-market routing share. This is the **dominant** leg and the literal home of the old `theta_g_nmk·(dln_g−g_g)` driver — it just moves from *potential* to *demand*.
- `n_c`, `n_gi`(=`n_ib`), `n_x` = non-market VA contents of consumption / govt investment / exports. **DERIVED (P0 done, 2026-06-24)** via the same `pubserv_va_per_dollar()` that produced the audited `w_nm_g` ([data/build_io_bridge.py](data/build_io_bridge.py), emitted to `data/io_bridge_coefficients.csv`):

  | content | value | leg |
  |---|---|---|
  | `n_c` | **0.081823** | private health/edu consumption (chuc) |
  | `n_g` (=`n_gc`=`w_nm_g`) | **0.581727** | govt consumption own-production (cong) |
  | `n_ib`=`n_ih`=`n_gi` | **0.013219** | investment (GFCF) |
  | `n_x` | **0.029501** | intl-education exports (total-X basis; `n_xnr`=0.054856 non-resource basis) |

  Today these slices are implicit (private health/edu via `beta_nmk_c`; intl-edu via `beta_nmk_xed`); the rebuild makes them explicit I-O contents.
- **Closure constraint** (VERIFIED P0): `Σ_i w_i·n_i = 0.1945` vs the public-services VA share **0.188458** (diff +0.6%) and vs the `.mod` chain-volume `w_qn_nmk=0.1849` (diff +0.96%) — the same small over-statement the market closure shows (direct-allocation Leontief; market closure diff was comparable). Within tolerance. This is the non-market twin of the market `Σ w_i·m_i ≈ w_qn_nm` closure and is **load-bearing** for GDP-P=GDP-E.

### 4.3 Realized gap and output
```
yhat_nmk_gap = (ln_Q_nmk_dem - w_qn_nmk*ln_QN_nmk_sup) ... in level/EC form mirroring yhat_nm_resid;
ln_Q_nmk     = ln_QN_nmk_sup + yhat_nmk_gap / w_qn_nmk;   // or feed the level directly, matching how yhat_nm_resid enters ln_Q
```
Decide whether non-market enters headline `ln_Q` as `w_qn_nmk·ln_Q_nmk` (current) or as a `yhat_nmk_resid` level term (market pattern). **Recommend the market pattern** for symmetry, but it changes the [2199](dynare/au_pac.mod#L2199) composition line — must re-verify the closure check `share_VA_sum_nom` [2218](dynare/au_pac.mod#L2218).

### 4.4 Employment & pricing — unchanged
- `ln_N_nmk` [2150](dynare/au_pac.mod#L2150): keep. It now responds to demand-driven `dln_Q_nmk` — the desired behaviour (employment follows demand, PEER-A).
- `pi_g` [2755](dynare/au_pac.mod#L2755): keep (public ULC cost-plus, Baumol).

## 5. Parameter & I-O derivation work
1. **Derive `n_c`, `n_gi`, `n_x`** (non-market VA contents) from the I-O B-matrix in `data/build_io_bridge.py`; add to `data/io_bridge_coefficients.csv` with the same basis string as `m_*`. Re-pin the closure target.
2. **Reuse** `n_gc = w_nm_g = 0.581727` (already audited; the 2026-06-14 over-attribution fix from 0.886).
3. **New EC speed** `theta_dem_nmk` — start at the market `theta_dem` value; re-estimate or calibrate (the demand→potential reversion for a slow administered sector is plausibly slower).
4. **Retire** `theta_g_nmk` from *potential* (it survives only as the `n_gc` demand leg), `beta_nmk_xed`, `beta_nmk_c`, `rho_nmk` (subsumed by the EC dynamics). Keep them as commented provenance.

## 6. Invariance / BGP / steady-state preservation (the non-negotiables)
- **BGP**: aggregate `dln_y_star` [2306](dynare/au_pac.mod#L2306) is VA-weighted and pinned to `g_y` via `g_qnm` [1345](dynare/au_pac.mod#L1345). Since non-market potential keeps `g_y` mean growth (only the *cost driver* moves to demand, which is SS=0 in deviations), `g_qnm` and aggregate potential are **unchanged** → BGP preserved. Verify `dln_y_star` SS = g_y still holds.
- **Bit-identical ex-shock**: every new demand leg is in `(dln_x − g_x)` deviation form (SS=0); `ln_QN_recon` [2193](dynare/au_pac.mod#L2193) must still equal `ln_QN`. Target: bit-identical IRFs for **monetary** (the cleanest invariance check — govt/X exogenous-ish) up to the intended non-market re-routing.
- **Income netting** `ln_QN_g` / `c_hat`: the tax-financed-provision subtraction must track the *govt-funded demand* leg (`w_gc·n_gc·(dln_g−g_g)` + the govt-investment leg), not the old potential driver. Get this wrong → permanent income/consumption level drift.

## 7. Gate & verification strategy
- **3-regime BK gates** (memory `reference_bk_verify_toolchain`):
  `matlab -batch "check_bk"` (HYBRID/REGIME=2), `check_bk_var` (VAR/REGIME=0), `DYN_FLAGS="-DREGIME=1"` (full-MCE). All three must pass.
- **Belief companion + PV regen**: `yhat_nmk_gap` appears in the belief VAR ([b_yhat_nmk_gap, 1692](dynare/au_pac.mod#L1692)), in `b_pi_au_gap`/`b_u_gap` ([1707](dynare/au_pac.mod#L1707), [1710](dynare/au_pac.mod#L1710)), in **every** `h_pac_*` PAC vector (lines 948/971/996/1016/1035, 1736, 1818, 1851), and in **five PV literals** (`pv_u_gap` 2352, `pv_yh` 2440, `pv_r_lh_gap` 2448, `pv_i` 2503, `pv_i_uip` 2538). If the gap's *law of motion* changes, the belief companion `b_yhat_nmk_gap` [1692](dynare/au_pac.mod#L1692) and the PAC/PV objects that load it **must be regenerated** — this is the single biggest mechanical risk. (If we keep `b_yhat_nmk_gap` acyclical AR(1) as the belief proxy and only change the *realized* law of motion, regen may be avoidable — decide in Open Q4.)
- **check_moments / check_identities / ss_ok** must pass; `share_VA_sum_nom` closure [2218](dynare/au_pac.mod#L2218) ~0.
- **Targeted IRFs**: govt-consumption shock (the leg that moves home), should now move non-market *output and employment* through demand; commodity/world shock through the intl-edu export leg.

## 8. Risks / open questions for the user
- **Q1 — derive vs calibrate `n_c`, `n_gi`, `n_x`?** Recommend derive from the I-O B-matrix (consistent with `m_i`), calibrate only the EC speed `theta_dem_nmk`.
- **Q2 — income netting (`ln_QN_g`/`c_hat`)**: re-point to the govt-funded demand legs. Must-do; flagging because it touches consumption.
- **Q3 — TFP neutrality**: confirm the project still wants non-market output ~1:1 to a uniform TFP gain. Under pure demand-determination it gets there *via demand* (richer C/G/X), not via a potential drag. Need to verify the existing TFP-neutrality gate still passes (memory: "non-market→~1:1 to a uniform productivity gain" was a deliberate property).
- **Q4 — belief proxy**: keep `b_yhat_nmk_gap` acyclical (cheap, avoids full PV regen) or make the belief companion demand-driven too (faithful, but triggers the full PAC/PV regen cascade)?
- **Q5 — headline composition**: enter `ln_Q` via `w_qn_nmk·ln_Q_nmk` (current) or a `yhat_nmk_resid` level (market symmetry)?

## 9. Phased implementation plan
- **P0 — I-O derivation** ✅ **DONE 2026-06-24** (no `.mod` change): added `n_c`/`n_ib`/`n_ih`/`n_g`/`n_x`/`n_xnr`/`pubserv_share` to `build_io_bridge.py` → `io_bridge_coefficients.csv`. Closure `Σ w_i·n_i = 0.1945 ≈ pubserv share 0.1885` (diff +0.6%) verified; script exits 0, 0 hard failures (2 pre-existing spec-membership flags unchanged). Decisions locked: Q1=derive, Q2=re-point income netting, Q3=keep TFP-neutrality (re-check gate), Q4=demand-driven belief (full PAC/PV regen), Q5=market-symmetry `yhat_nmk_resid` level.
- **P1+P2 — supply norm + demand aggregate** ✅ **DONE & GATED 2026-06-24** (commit on `feat-nonmarket-demand-determined`). Implemented together (the cost driver can't leave potential without the demand leg arriving — no coherent intermediate). Supply norm `dln_y_star_nmk`/`ln_QN_nmk` (§4.1); new `dln_Q_nmk_dem`/`ln_Q_nmk_dem`/`yhat_nmk_resid` (§4.2-4.3); `ln_Q_nmk = supply norm + yhat_nmk_resid/w_qn_nmk`; `yhat_nmk_gap` kept as belief proxy; income-netting `ln_QN_g` += govt-investment leg; `LT_QNMKc` trend var; `check_identities` (3) updated. **Gates: 3-regime BK PASS (VAR/HYBRID/MCE), SS 4.4e-16, identities PASS (recon==QN 2.7e-11), moments healthy.** Behavioral (probe_nmk.m): eps_g → nmk output +0.42%/emp +0.11% (PEER-A HUC); eps_tfp_LR → ln_Q_nmk/ln_Q=0.988 (Q3 neutrality kept); eps_i → nmk now demand-responsive.
- **P3 — belief/PV regen** (Q4 = demand-driven belief) ✅ **DONE & GATED 2026-06-24** (commit on branch). The realized belief-proxy `yhat_nmk_gap` was already demand-driven; Q4 synced the **companion** to it: `b_yhat_nmk_gap` (au_pac.mod) + `var_yhat_nmk_gap` (all 5 aux companions) now load on `beta_nmk_xed·yhat_us(-1) + beta_nmk_c·yhat_nm(-1)` (=0.08/0.12), replacing acyclical `rho_nmk·lag`. Regenerated **5 h_pac vectors** (`regen_hpac.m`+`patch_hpac.py`) and **5 PV literals** (`build_pv_var.m`+`patch_pv.py`) from the new companion (max|eig Φ|=0.985 stable). `check_belief_sync` PASS (14/0). Restored `dataset.csv` (gitignored). **Gates: 3-regime BK PASS, SS ok, identities PASS (recon==QN 2.7e-11), moments unchanged.** Behavior preserved (production VAR uses h_pac; tiny changes): govt +0.42%/+0.11%, TFP 0.988, monetary −0.164.
- **P4 — verify & document**: ✅ behavioral IRFs done (probe_nmk.m). Remaining: update working-paper §, finalize memory.

**Branch**: `feat-nonmarket-demand-determined`. Each phase committed + gated separately (project convention: bit-identical-ex-shock proven per step).

---
*Bottom line: the rebuild is "lift the govt-cost driver out of non-market potential and re-express the sector as a demand aggregate error-correcting to a supply norm" — a direct clone of the already-live, already-gated non-mining-market `dln_Q_nm_dem`/`yhat_nm_resid` machinery, with non-market I-O VA contents. Pricing and the no-TFP choice already match PEER-A and stay put. The main mechanical risk is the belief/PAC/PV regen if we make the belief companion demand-driven (Q4).*
