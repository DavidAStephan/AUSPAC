# AUSPAC `kind=ll` → genuine LEVELS + BALANCED-GROWTH (`kind=dd`) — EXECUTABLE CONVERSION WORKPLAN

**Author:** final synthesizer, 2026-06-07.
**Repo:** `/Users/davidstephan/Documents/AUSPAC`. **Live monolith (NOT edited by the prototyping phase):** `dynare/au_pac.mod` (250 endo / 64 exo / 472 params; `edim=5`, `max|eig|=1.08708`, `max|SS|=0`).
**Status of this plan:** every novel mechanic is backed by a prototype that *actually ran and passed Blanchard-Kahn in live Dynare 7.0-arm64* (`dynare/scratch_levels/`). The eight per-block design specs were adversarially reviewed; **all eight returned `needs-rework`** for the *same root cause* — they each verified a self-contained synthetic prototype but did NOT solve the **cross-block balanced-growth coupling** that the live monolith forces. This workplan is therefore organized so that the coupling is solved FIRST (Phases 0–2) and no block is converted in isolation.

> **READ THIS FIRST — the single most important lesson.** The feasibility of the *machinery* is PROVEN (§0). The feasibility of *converting AUSPAC* hinges on one thing the per-block prototypes all dodged: **`yhat_dom` (au_pac.mod:258) is a demand-weighted sum of every expenditure component's growth, and it feeds the unit-root accumulators `yhat_nm` (:1793) and `yhat_E` (:2506) and the policy/belief VARs.** If you give `dln_c` a drift `g_y` while `dln_ib`/`dln_ih`/`dln_x`/`dln_g` stay at 0, you inject a constant `w_c·g_y` into a unit-root accumulator and the steady state ceases to be a fixed point — `steady` fails. **Corollary: real-quantity drifts must be turned on for the WHOLE expenditure system in ONE atomic phase (Phase 3), or every consumer of a `dln_*` must read the de-drifted `(dln_* − g_*)`.** This is non-negotiable and reverses the naive "one block per commit" ordering for the real-quantity drifts specifically.

---

## (0) FEASIBILITY VERDICT — from the actual prototypes

**VERDICT: FEASIBLE, as a *deviation-anchored balanced-growth* (Fix-C) levels model. A native growing fixed point is NOT used (and is not needed).** Confirmed by running the prototypes:

| Prototype (`dynare/scratch_levels/`) | What it proves | Dynare verdict (from `.log`) |
|---|---|---|
| `bg_full.mod` | The spine: I(1) trend levels + balanced-growth growth-rate vars + a forward MCE jumper coexist and solve. | "**1 eigenvalue larger than 1 for 1 forward-looking variable. The order and rank conditions are verified.**" `max|SS over level accumulators|=0`. |
| `synth_levels.mod` | Two native `dd`-PAC blocks (`pac_k`, `pac_c`) via `trend_component_model`+`pac_model(growth=)` + TWO jumpers + trends, all in one file. | "**2 eigenvalues larger than 1 for 2 forward-looking variables. Order and rank verified.**" Minted finite GN `pac_k=0.0183436532507739`, `pac_c=0.0334503548805613`. |
| `partial_real.mod` | Production CD core + housing + consumption + ONE shared `pv_yh` jumper, Fix-C throughout. | "**1 eigenvalue larger than 1 for 1 forward-looking variable. Order and rank verified.**" `maxeig=1.018750`, level-accumulator residuals `0.000e+00`, monetary impact `+1.10` (finite). |
| `lev_monetary_fiscal.mod` | The 5-jumper keystone: Taylor rule + all 5 jumpers + trending nominal levels + FX PPP drift + a `dd`-PAC host inside `pv_yh`'s stream. | "**5 eigenvalues larger than 1 for 5 forward-looking variables. Order and rank verified.**" `maxeig=1.086957`. |
| `lev_mf_indet.mod` | Same with `alpha_i=0.5` (violating the Taylor principle). | "**5 eigenvalues for 5 forward-looking variables. Order and rank verified.**" |

**The exact SS construct that works (Fix-C, the ECB-MC `DE_H_Q_YER` idiom):**
```dynare
// growth-rate companion: NONZERO SS = the genuine balanced-growth drift
dln_X = g_X + (stationary cyclical) ;          // SS:  dln_X = g_X  (this is what makes it dd, not ll-redux)
// I(1) level: cumulate ONLY the stationary part -> static residual EXACTLY 0, eigenvalue modulus exactly 1
ln_X  = ln_X(-1) + (dln_X - g_X) ;             // SS:  residual = (dln_X - g_X) = 0  -> free unit-root state
```
The reported balanced-growth level is reconstructed OFFLINE as `ln_X_reported(t) = ln_X(t) + g_X·t`. **Never put the drift in the level law** (`ln_X = ln_X(-1)+g_X` → static residual `−g_X` → singular Jacobian; proven FAIL in `bg_test.mod`/`bg_growthrate.mod`).

**Three facts the prototypes settled that change the architecture:**

- **F1 — the `max|SS|=0` gate is WRONG for a `dd` model and `check_bk.m` does not even assert it.** `check_bk.m:31` only *prints* `maxss` ("expect ~0"); the real gate is `solved` (line 18). A genuine `dd` model legitimately has nonzero SS on its growth-rate companions (`bg_full`: `dln_Y=dln_K=g_y`; `lev_monetary_fiscal`: `w_G=−1.6`, `i_au=i_ss`). **R1: harden the gate to assert the dynamic RESIDUAL is ~0 (not `max|SS|`), `solved`, `edim==5`, `#explosive==5`, `max|eig|≲1.08708`** (§6, §8).
- **F2 — the monetary block carries ZERO BK-determinacy risk.** `lev_mf_indet.mod` proves `alpha_i=0.5` still gives `edim=5`/order+rank verified. **AUSPAC determinacy is jumper-discount-driven (each `pv_*` `β<1` supplies one saddle path), NOT Taylor-principle-driven.** Inflation is pinned by the flat-Phillips block + the AR(1)→const `pibar_au` anchor. So the policy rule needs no structural change. (The synthesizer's earlier "indeterminacy risk" framing is RETRACTED on this evidence — but keep `w_G` a bounded AR, `rho_wG=0.98<1`, so the *fiscal* side adds no unit root.)
- **F3 — `dd`-PAC hosts have a NONZERO SS increment, and any equation referencing a host's `dln_*` must subtract THAT host's own GN-determined SS, not the block drift.** From `synth_levels` + `partial_real`: a `dd`-PAC host `diff(X)` settles at `host_ss = GN_coef·growth/(1−Σ AR lags)`, e.g. consumption `dln_c_ss = GN·g_y/(1−b1_c) ≈ 1.3e-4`, **NOT `g_y`**. Using `g_y` leaves a `~2e-4` static residual that fails `steady`. This is the precise arithmetic error that sank the business-inv and imports per-block specs (they claimed `dln_X_ss = GN·g/(1−b1) = g`, which is false). **The host's increment SS and every downstream de-drift constant must use the GN-determined value.**

**Honest scope statement (the blessed terminal state).** AU levels cointegrate NOWHERE by EG-ADF (labour FOC DW=0.32, business-inv R²=0.09, flat Phillips, mining breaks). The conversion therefore **IMPOSES** each cointegrating target (the dl-migration already made every target theory/structural) and ENGINEERS the trend by construction (MARTIN devices). A block that distorts the monetary IRF or trips `edim` after the full device set is **demoted to its stationary-gap (`ll`) form** — and a **hybrid `dd`/`ll` model is a legitimate, ECB-MC-faithful terminal state** (ECB-MC itself leaves RER/NFA stationary). Expect Business-inv, Production, Labour to be the at-risk blocks (likely `ll` retentions). Do NOT book a stationary-gap fallback, or a residual-absorbing `EFF*` stochastic trend, as a `dd` success.

---

## (1) TARGET ARCHITECTURE

### 1.1 SS construct — Fix-C globally; native-live only as a gated exception
Deviation-anchored balanced growth (§0). Every behavioral target is already theory/structural (dl-migration done); this conversion changes the **representation** (gaps → trending levels), not the target economics. **The offline-mint→paste two-layer SS contract is the GLOBAL DEFAULT:**

- **Layer 2 (offline mint, per block, throwaway `dynare/scratch_levels/mint_<block>.mod`):** run native `trend_component_model(...) + pac_model(..., growth=g_X)` with a **driftless RW target** (Fix-B). Dynare mints the finite `<block>_pac_growth_neutrality_correction` and the `h_pac_<block>_var_*` vector. **Use `trend_component_model`, NEVER `var_model`** (with an I(1) target `var_model` returns `growth_neutrality_correction=NaN` and silently degenerates to `ll` — the `bg_test8/9.mod` trap).
- **Layer 1 (live):** paste the minted *literals* as frozen parameters; write the live accumulator Fix-C; add `+ <block>_pac_growth_neutrality_correction*g_X` to the host. `steady(nocheck)` is NEVER called live.

Native-live (a drifting `trend_component_model` target inside the monolith) is rejected by default: a drifting target has no fixed point (`bg_test3.mod` singular Jacobian). Escape hatch only if a block must genuinely forward-anticipate a *live* trend (none in Phases 1–6); then accept `max|SS|≈7e-4` and relax the gate, documenting the source.

### 1.2 The trend-variable system (small, deterministic-led basis)
Master Harrod-neutral rate: **`g_y = g_tfp/(1−alpha_k) + g_pop`**. AU calibration (live `alpha_k=0.45` :1014): `g_tfp≈0.0022`, `g_pop≈0.0035` ⇒ `g_y≈0.0075`/q ≈ 3%/yr; `g_prod=g_tfp/(1−alpha_k)≈0.004`; nominal `pi_ss_au=0.00625`/q (live :1010). **These params do NOT exist live (verified: 0 grep hits for `g_y`/`g_pop`) — they are introduced in Phase 0.**

Trend cardinality is deliberately MINIMAL (fewer roots clustered at the `1±1e-9` boundary = lower numerical fragility, §6). Prefer a deterministic `TTREND` + great-ratio loadings over new *stochastic* unit roots. `TTREND` is written `TTREND = TTREND(-1) + 1;` as an ordinary unit-root equation (centered via `initval`), **NOT** `diff(TTREND)=1` (fails normalization — `bg_growthrate.mod`); it enters cointegrating TARGETS only, never a host inflation rate, never a jumper.

Tiers: **Tier 1** = REUSE existing accumulators (add drift to the increment, flip the companion-bar SS pin 0→g): `ln_QN` :1882, `ln_C_star`/`ln_IB_star`/`ln_IH_star` :2010/:2016/:2022, `ln_N_star` :2028, `p_*_level` :1825/:1828/:1836/:1843/:2423, `e_level` :2056, `ln_K`/`ln_K_m`/`ln_K_dw` :2034/:1913/:1991. **Tier 2** = PROMOTE growth-gaps to levels: `ln_POP`, `ln_T_PRO`/`ln_T_LNN`, `ln_tfp_LR` re-drifted (:2074). **Tier 3** = GENUINELY NEW, per-block only: `ln_wdr` (world demand), `ln_HH_TWR` (wealth), `ln_OC_star` (total resources), `R_LFP`/`nairu` (stationary ratios), the AUX device trends. Ratios (`nfa_gdp`, `w_*`, `tau_*`) stay STATIONARY — they add NO unit root (the RER/NFA precedent).

### 1.3 The `dd`-PAC host pattern (per convertible block — a STRUCTURAL rewrite, R2)
The six live PAC hosts (`ln_c_level` :1630, `ln_ih_level` :1677, `ln_ib_level`/`_nm` :1726, `dln_n`/`_nm` :1731) carry frozen `h_pac_*` literals but **error-correct to STATIONARY AR(1) auxes** (verified: `ln_c_level`:1630 → `c_hat`; the `_star` accumulators :2010 are dangling, used only by `ln_C=ln_C_star+ln_c_level` :2013). Converting a block is three coordinated edits:

```dynare
diff(ln_X) = (g_X - GN_X*g_X)                          // Fix-C SS-neutral baseline (so baseline+GN sum to g_X)
           + b0_X*( ln_X_star(-1) - ln_X(-1) )         // EC to TRENDING target: SEPARATE additive lagged levels
           + b1_X*( diff(ln_X(-1)) - host_ss )          // AR lag in DEVIATION from the host SS increment (F3!)
           + h_pac_X_var_xstar_lag_1*( ln_X_star(-1) - ln_X(-1) )   // h-vec RE-CENTERED on the coint GAP (see GOTCHA-1)
           + h_pac_X_var_xbel_lag_1*xbel(-1)
           + GN_X*g_X                                   // the dd growth-neutrality forward-anticipation term
           + <existing stationary cyclical terms> + eps_X ;
ln_X = ln_X(-1) + (diff(ln_X) - host_ss) ;             // Fix-C accumulator; host_ss = GN_X*g_X/(1-b1_X) (F3)
```
where `host_ss = GN_X*g_X/(1−Σ AR lags)` is the host's GN-determined SS increment (F3). The EC speed `b0_X` stays at its **stable live cyclical value** (the dl-migration lesson: the slow genuine LR speed couples to a near-unit-root and flips the monetary IRF; park it in the AUX device, §4).

> **GOTCHA-1 (BK-load-bearing, from `lev_deflators`):** the `h`-loading on a trending target MUST enter as the cointegrating vector `(ln_X_star(-1) − ln_X(-1))`, NEVER the raw `ln_X_star(-1)`. Pasting the minted literal as raw `h·ln_X_star(-1)` created a **1.367 explosive root** (the price-level loop blew up). Re-pairing each trending-target loading with the host level (the `bg_test7.mod` legality rule) cured it. This re-centering is SS-neutral (both sides share the drift) but it modifies the minted PAC expectation; document it per block.

> **GOTCHA-2 (collinearity, from `lev_monetary_fiscal`):** do not define an inflation rate `piX` by an *independent* equation if `pX_level = pX_level(-1)+(piX−pibar)` is also present — they are algebraically identical → singular dynamic Jacobian (`info=30`). In the live model each `piX` is the OUTPUT of its pricing PAC host, so `pX_level` is purely its accumulator and there is no clash; preserve that. Diagnose any `info=30` with `model_diagnostics` (it names the redundant pair) before blaming the unit circle.

### 1.4 MARTIN trends/dummies policy (per-block escape hatch, NOT the default)
Convert only where AU data cointegrates; impose-and-engineer where it does not. Devices: **A** deterministic `TTREND`; **B** stochastic/RW efficiency AUX (`EFF*`, parks the slow LR speed); **C** step/level-shift dummy; **D** impulse pulse; **E** kinked/segmented trend; **F** exogenous-ratio (great-ratio) link. **All step/pulse dummies are exogenous, SS at their long-run value (steps) or 0 (pulses), and enter only TARGETS — never a host inflation rate, never a jumper → zero BK cost** (verified: in `lev_*` the stationary AR trends add 0 explosive roots). The load-bearing device is **B** (parks the slow LR cointegration in a co-trending AUX so the stable cyclical host speed survives) — but a residual-absorbing `EFF*` RW is observationally near-equivalent to a stationary gap, so it does NOT count as a `dd` success.

### 1.5 BK preservation for the 5 jumpers (verified invariant)
`pv_yh` (:2161), `pv_r_lh_gap`, `pv_u_gap`, `pv_i` (:2161/:2279), `pv_i_uip` (:2279); each `x=(1−β)z+β·x(+1)` → exactly one explosive root ≈1/β. **No jumper carries a trend in its own `(+1)` recursion** (live-verified: `pv_yh` discounts stationary `yhat_au`; `pv_i_uip` discounts stationary `(i_au−ibar)`; `s_gap` :2283 couples to `pv_i_uip`, not the `e_level` trend; only `pv_i` discounts the trending nominal `i_au`, and `lev_monetary_fiscal` proves that adds NO spurious root). Drifts route through host GN terms and stationary gaps. The new modulus-1 trend roots are **uncounted** by the `|eig|>1+1e-9` test. **`edim=5` is structurally invariant** — proven by `lev_monetary_fiscal` (5 explosive for 5 jumpers).

---

## (2) PHASED EXECUTION PLAN

**Per-phase loop (every phase):** synthetic prototype in `dynare/scratch_levels/` → run headless (§5) → **hardened gate** (`solved`, `edim`, `#explosive`, `max|eig|`, dynamic residual) → **monetary IRF check** (`yhat_au` trough within 2× of the −0.039% baseline, no sign flip) → **graftability gate** (GN right-signed for the host EC speed) → offline-paste into a `git` feature branch off `main` → re-run `check_bk.m` → merge. **One block per commit, except Phase 3** (the real-quantity drifts are atomic).

| Phase | Block(s) | Why here | Gate specifics | Prototype evidence |
|---|---|---|---|---|
| **0** | Harden `check_bk.m` (R1); add `g_y`/`g_pop`/`g_tfp`/`g_prod` params + offline `g·t` reporting layer; build the **keystone prototype** (trend-driven `dd`-PAC host inside a jumper's discounted stream). NO live model change. | De-risk the unproven seam; establish the gate. | keystone PASSES `edim`/`max|eig|`; IRFs bit-identical (no live change yet) | `synth_levels.mod`, `partial_real.mod` (both PASS) |
| **1** | Financial / UIP + the 5 jumpers under trending nominal levels | LOWEST risk; touches jumpers, NO structural trend change; F2 says zero determinacy risk | `edim=5`, `#explosive=5`, `max|eig|≈1.08708`; keep `w_G` bounded AR | `lev_monetary_fiscal.mod` (5/5 PASS) |
| **2** | Fiscal | No new real unit root (device-F govt-ride `ln_G`; ratio taxes; `e_level` PPP drift) | dynamic residual ~0; `w_G` SS = `w_G_ss` (nonzero, OK) | `lev_monetary_fiscal.mod` |
| **3** | **★ ATOMIC: turn on the real-quantity drift for the WHOLE expenditure system + production CD core simultaneously** (`dln_c`, `dln_ib`, `dln_ih`, `dln_x`, `dln_m`, `dln_g`, `dln_y_star*`, and `yhat_dom`/`yhat_nm`/`yhat_E` de-drifted) | **This is the cross-block coupling the per-block specs all failed.** Either every `dln_*` drifts together OR every consumer of a `dln_*` reads `(dln_*−g_*)`. Cannot be done one block at a time. | `steady` finds a fixed point (dynamic residual <1e-8); `edim=5`; the CD gap-as-residual `yhat_au=ln_Q−ln_QN` stays stationary | `partial_real.mod` (production+housing+consumption coexist, residuals 0, but with the F3 de-drift fix `(dln_c−host_ss)` not `(dln_c−g_y)`) |
| **4** | Prices / deflators (import/export FIRST — RW partners exist; then `pi_ib`/`pi_c`/`pi_ih`) | Deflator eqs are ALREADY levels-ECMs (:2436/:2444/:2448) — only re-point targets to the now-drifting `pQ_level`/`p_M_level` | pass-through ≈0.96 preserved; GOTCHA-1 re-centering mandatory | `lev_deflators.mod` (PASS, GN=+0.0918 right-signed) |
| **5** | Trade (exports, imports) | Genuine cointegration (exports↔`ln_wdr` unit elasticity; imports↔absorption + penetration trend). AUX device parks the slow LR speed. | export/import IRF +sign; AUX `rho_xaux=0.93` keeps the slow mode bounded | `lev_exports.mod`, `lev_imports.mod` (both PASS); but their `dln_x`/`dln_m` drifts are LIVE only after Phase 3 |
| **6** | Consumption (full `ln_HH_TWR` wealth leg) + External (NFA ratio host) | Largest structural host re-point (R2 dangling `ln_C_star`); NFA is the lowest-risk `dd` (stationary ratio host, no new unit root) | host re-point compiles; NFA re-centered to zero-SS deviation form | `lev_consumption.mod`, `lev_external.mod` (PASS in isolation; wealth leg is the hard cointegration item — fall back to income-only if it fails) |
| **7** | Business investment | WORST R²=0.09; **honest baseline = stationary-gap fallback** | commodity IRF intact OR keep `ll` | `lev_business_inv.mod` (PASS in isolation; mint GN=+0.0307 right-signed) |
| **8** | Production / potential + Labour | The engine; all sectors cointegrate against `ln_QN`/`ln_N_star`; CD gap-as-residual activated; DW=0.32 / MFP flat → likely `ll` retention | `edim=5` under CD identity; hysteresis Q200 sign; **honest baseline = `ll` fallback** | `lev_production.mod`, `lev_labour.mod` (PASS in isolation; but multi-sector decreasing-returns aggregation is NOT Harrod-neutral — see §3 risk) |

**Post-conversion (separate, gated):** re-test `lambda_hyst` re-activation (kept 0 baseline, :1359) with a Q200 long-horizon IRF sign check.

---

## (3) PER-BLOCK CONVERSION TABLE

`GN` = minted `<block>_pac_growth_neutrality_correction` (from the offline mint, verified right-signed unless noted). `host_ss = GN·g/(1−b1)` (F3). All level laws are Fix-C; all targets enter the host as the cointegrating gap `(target(-1)−host(-1))` (GOTCHA-1).

| Block | Live gap form (line) | Levels `dd` form | `dd` target (cointegrating) | Trends/dummies | SS contribution | Risk / honest expectation |
|---|---|---|---|---|---|---|
| **Financial/UIP + 5 jumpers** | `i_gap`/`pv_*` stationary (:1806/:2161/:2279) | UNCHANGED jumpers; `i_au=i_gap+ibar`, `e_level`+PPP drift | none (rates Fisher-pinned) | A `e_level` PPP drift `(pi_ss_au−pi_ss_us)`; C/E RER↔ToT on `s_gap` | growth-rate vars: `de_level=pi_ss_au−pi_ss_us`; levels 0 | **LOW.** F2: no determinacy risk. `lev_monetary_fiscal` 5/5. |
| **Fiscal** | tax/debt ratios (:2578/:2635) | `ln_G` device-F rides `g_y`; `w_G` bounded AR | none | F govt→`ln_QN`; A PAYG `TTREND`; C GST/GFC/COVID steps | `dln_g=g_y`, `w_G=w_G_ss` (nonzero OK), taxes 0 | **LOW.** No new real unit root. |
| **Consumption** | `ln_c_level`→`c_hat` (R2 dangling `ln_C_star`) (:1630/:2013) | re-point host to trending `ln_OC_star`; +GN+h-vec | Ando-Modigliani `ln_OC_star=ln_HH_TWR+income shares+TTREND` (ECB :234) | A `de_beta_cons_trend·TTREND`; B labour-share; C mining/COVID/GFC steps | `dln_c=host_ss≈1.3e-4` (NOT g_y!); `ln_*=0` | **MED.** GN=+0.0918 right-signed. Wealth leg may not cointegrate → fall back to income-only. R2 structural rewrite. |
| **Housing** | `ln_ih_level`→`ih_hat` (:1677); GN wrong-signed live (:1454) | re-point to trending `ln_kdwstar`; +GN+h-vec at **theory speed `b0_iht=0.12`** | desired dwelling stock `ln_kdwstar` rides `g_pop` | A `g_rpph`; B `ln_POP`/`dln_pop_bar`; C mining; D GFC/COVID | `dln_ih=host_ss`; `dln_k_dw`, `ln_*=0` | **MED.** GN flips wrong-signed at the live fast speed 0.5996 (R3) — convert at 0.12 or keep calibrated accelerator. Dwelling-per-capita grows 3.6%/yr vs g_pop 1.4%/yr (data) → target drift may need `g_y` not `g_pop`. |
| **Exports** | `ln_x_eq=β·yhat_us+γ·s_gap` (:2310) | re-point to trending `ln_xstar=β·ln_wdr+ln_xcap+γ·s_gap`, `β=1` | trading-partner GDP level `ln_wdr` (FRED GDPC1) | A capacity `ln_xcap`; **B AUX `rho_xaux=0.93` parks slow LR**; E mining ramp; D GFC/COVID | `dln_x=g_x=g_world` (live only after Phase 3) | **MED.** Genuine coint (t=−2.02). GN=+0.0230 right-signed. γ stays calibrated. |
| **Imports** | `ln_m_ne_eq=β·ln_d_iad+γ·s_gap` (:2372) | EC to trending `ln_om_ne_star` (absorption+penetration), `β=1` | absorption + penetration `δ_pen≈0.0104` | A `δ_pen` (t=45.3); D GFC/COVID; B energy AUX | `dln_m=host_ss` (live only after Phase 3); `g_m=g_y+δ_pen` | **LOW-MED.** Only Trade block with right-signed sig EC (t=−2.24). GN=+0.1362 right-signed. |
| **Deflators / VA-price / wage / ULC** | `pi_*` ECMs to `p_*_star_level` (:2436/:2444/:2448); `pi_w` (:2133) | deflator eqs UNCHANGED (already levels-ECMs); re-point targets to drifting `pQ_level`/`p_M_level`; VA-price host gets GN | `pq_star=s_ulc·ln_ULC+(1−s_ulc)·p_M` (cost-share, ECB :637) | A `TTREND`; C GST 2000Q3 / GFC / COVID | `pi_w=pi_ss_au+g_prod`, `piQ=pi_ss_au`, `dln_prod=g_prod`; levels 0 | **MED.** GN=+0.0918 right-signed. GOTCHA-1 mandatory (1.367 root otherwise). `g_prod` couples into production (Phase 8). Live host is the 19-regressor `pQ_level_nm` (:1708) — re-mint against the REAL belief VAR. |
| **Business investment** | `ln_ib_level_nm`→`ib_hat` (:1726) | re-point to trending `ln_IB_STAR` (CES user-cost FOC) | CES inverted-MPK `yhat_nm−σ·rKB_hat` | B `eff_k_au` + desired-I/Y AUX; C/E mining step+ramp+2012 cliff; C/D GFC/COVID | `dln_ib=host_ss`; `ln_K`/`ln_K_m`=0 | **HIGH. Honest baseline = `ll` fallback.** R²=0.09; PAC rejects (β₃ t=−0.57). `eff_k_au` is a residual sponge → not a `dd` success. |
| **Production / potential** | `dln_y_star=Σw·dln_y_star_*` (:2071); `ln_Q=ln_QN+yhat_au` (:2007) | CD `ln_QN=α·ln_K+(1−α)·(ln_T_PRO+ln_T_LNN)`; gap re-expression FREE | productivity/capital/labour trends | A `g_tfp` drift in `ln_tfp_LR`; B `EFF*`; C 2004 MFP step; F sector→aggregate | `dln_*_star=g_y`, `dln_tfp=g_tfp`, `dln_prod=g_prod`; levels 0 | **HIGH.** ★ Multi-sector legs are NOT Harrod-neutral at g_y: mining `κ_qk_m=0.51`→0.51·g_y, dwelling `κ_qh=0.95`→0.95·g_y, nmk=eps (SS 0). **The aggregate `dln_y_star` does NOT equal g_y under live coefficients (verified: ≈0.0042≠0.0075).** Must either re-pin sector drifts so the weighted sum hits g_y, or retain `ll`. |
| **Labour** | `dln_n`→ FOC (:1731); `u_gap=−ln_n_level` (:2123) | re-point to trending `ln_olnn_star`; `u_gap=−(ln_n−ln_lfn)` (accounting identity) | labour-FOC `ln_t_lnn=ln_wap+r_lfp−nairu` (ECB :510) | A `TTREND` real-wage↔prod; B trend-NAIRU/LFP; B `ln_wap`; C/D GST/mining/JobKeeper | `dln_n=host_ss` (NOT g_pop!); `pi_w=pi_ss_au+g_prod`; levels 0 | **HIGH. Honest baseline = `ll` fallback.** DW=0.32. The employment-leg drift `dln_n_ss=GN·g_pop/(1−b1)≪g_pop` → the coint gap `ln_olnn_star−ln_n` diverges unless `dln_n_star_bar` is re-pinned and the `−dln_tfp/(1−α_k)` labour-augmentation offset is retained. |
| **External / NFA** | `nfa_gdp` accumulator (:2307) | promote to a `dd`-PAC RATIO host EC-ing to stationary `nfa_star`; nominal stock report-only | sustainable ratio `nfa_star_ss≈−0.55` | A level; C mining/GFC steps; D COVID pulse | ratio host SS-neutral; **re-center to zero-SS deviation `nfa_dev=nfa_gdp−nfa_star_ss`** to keep the global gate | **LOW** (no new unit root) **but** no NFA/CA data series in repo → fully calibrated (conflicts "nothing calibrated"). Mint target is I(1) RW but live target is stationary AR → mint/live mismatch; consider keeping `nfa_gdp` a plain accumulator. |

---

## (4) TREND/DUMMY CATALOGUE — device per block, break dates

| Block | A determ | B stochastic AUX | C step | D pulse | E kink | F ratio | Break dates |
|---|---|---|---|---|---|---|---|
| Financial/UIP | `e_level` PPP drift | — | GFC spread, ZLB | ZLB 2020 | RER↔ToT | — | GFC 2008; ZLB 2020 |
| Fiscal | PAYG `TTREND` | — | GST, CIT, GFC/COVID debt | COVID | — | govt→`ln_QN` | GST 2000Q3; mining; GFC; COVID |
| Consumption | `de_beta_cons_trend·TTREND` | labour-share `s_dirl` | mining, COVID, GFC | COVID | — | — | mining 2003; GFC 2008; COVID 2020 |
| Housing | `g_rpph≈0.005` | `ln_POP`/`dln_pop_bar` | mining | GFC, COVID HomeBuilder | mining ramp | — | mining 2003–12; GFC 2008; COVID 2020 |
| Exports | capacity `δ_x` | **`rho_xaux=0.93` (parks slow LR)** | — | GFC, COVID | mining ramp | resource→mining VA | mining 2003–12; GFC; COVID |
| Imports | `δ_pen=0.0104` (t=45.3) | energy AUX | — | GFC, COVID | mining ramp | — | mining; GFC 2008; COVID 2020 |
| Deflators | `TTREND` (`de_o*d_ttrend`) | — | GST | GFC, COVID | — | cost-share `pq_star` | GST 2000Q3; GFC; COVID |
| Business inv | desired-I/Y `TTREND` | **`eff_k_au`** + I/Y AUX | mining step, GFC | COVID | mining ramp + 2012 cliff | — | mining 2003–12 + 2012 cliff; GFC; COVID |
| Production | `g_tfp` drift in `ln_tfp_LR` | `EFF*` cap-augmenting | 2004 MFP step | COVID | mining | sectors→aggregate (`w_qn_*`) | mining; 2004; COVID |
| Labour | `TTREND` real-wage↔prod | trend-NAIRU + trend-LFP + `eff_n_au` | GST, mining | COVID/JobKeeper | mining LFP ramp | — | GST 2000; mining; GFC; COVID/JobKeeper 2020 |
| External/NFA | `nfa_star_ss=−0.55` | — | mining, GFC | COVID | RER↔ToT (`beta_s_tot`) | — | mining 2003–12; GFC 2008; COVID 2020 |

`TTREND = TTREND(-1) + 1;` (centered via `initval`). All dummies `varexo`, SS = LR value (steps) / 0 (pulses), enter TARGETS only.

---

## (5) TOOLCHAIN + PILOT RECIPE

**Headless Dynare 7.0-arm64 + MATLAB R2026a (`matlab` not on PATH):**
```sh
/Applications/MATLAB_R2026a.app/bin/matlab -sd /Users/davidstephan/Documents/AUSPAC/dynare/scratch_levels \
  -batch "addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare lev_<block>.mod nograph; \
          ev=oo_.dr.eigval; fprintf('SOLVED=%d EDIM=%d NEXP=%d MAXEIG=%.6f\n', \
          ~isempty(oo_.dr.ghx)&&all(isfinite(oo_.dr.ghx(:))), oo_.dr.edim, sum(abs(ev)>1+1e-9), max(abs(ev)));"
```
**Live BK gate:** `/Applications/MATLAB_R2026a.app/bin/matlab -batch "cd dynare; run('check_bk.m')"`.
**Gotchas:** `noprint` is NOT a valid dynare arg (use `nograph`); the `addpath` MUST come before `dynare <x>.mod` or you get "Unrecognized function dynare". A `dd`-PAC model with unit-root accumulators may reject a standalone `steady` ("infinity of steady states" — the static Jacobian is rank-deficient at a zero candidate); the PROVEN path (`bg_ddpac2`/`synth_levels`) is to seed `initval` with the analytic `host_ss` values and go straight to `check; stoch_simul`, reading the BK gate from `oo_.dr` post-run.

**PILOT recipe (`scratch_pilot/PILOT_FINDINGS.md`, all gotchas honored):**
1. `pac_expectation(NAME)` — NOT `pac_expectation(model_name=NAME)`.
2. The PAC **host** must NOT be in the `trend_component_model` eqtags (else `SubModelNode::VarMaxLag not implemented`); eqtags = belief/target eqs only.
3. `targets` = I(1) random walks (`Z=Z(-1)+drift+η`); non-target eqtags = `diff()`-LHS error-correction eqs.
4. EC eqs write each lagged level as a SEPARATE additive term (`diff(b)=−a·b(-1)+a·Z(-1)`), NOT factored `a·(Z(-1)−b(-1))`.
5. The host carries ≥1 AR lag (`+b1·diff(X(-1))`) or `a2alpha` crashes.
6. Use `trend_component_model`, NEVER `var_model` (→ GN=NaN, silent `ll`).

**R1 hardened `check_bk.m` (replace the bogus `max|SS|` print with a residual gate):**
```matlab
solved   = isfield(oo_,'dr') && isfield(oo_.dr,'ghx') && ~isempty(oo_.dr.ghx) && all(isfinite(oo_.dr.ghx(:)));
edim_ok  = isfield(oo_.dr,'edim') && oo_.dr.edim == 5;
nexp_ok  = sum(abs(oo_.dr.eigval) > 1+1e-9) == 5;
eig_ok   = max(abs(oo_.dr.eigval)) <= 1.08708*(1+1e-4);
% RESIDUAL gate (the real Fix-C test): static residual at the computed SS, NOT max|SS|.
% NOTE: evaluate_static_model signature in 7.0 is (ys, exo_ss, params, M_, options_) — 5 args.
resid    = evaluate_static_model(oo_.steady_state, [oo_.exo_steady_state; oo_.exo_det_steady_state], M_.params, M_, options_);
resid_ok = max(abs(resid)) < 1e-8;
assert(solved && edim_ok && nexp_ok && eig_ok && resid_ok, 'BK/SS gate FAILED');
```

---

## (6) RISKS + KILL CRITERIA

**Per-commit (revert the block before merge):**
- `solved==false` OR `edim≠5` OR `#explosive≠5` OR `max|eig|` materially above 1.08708 → revert; isolate the offending accumulator; re-anchor Fix-C.
- Dynamic residual `> 1e-8` at the computed SS → revert (NOT `max|SS|`: growth-rate companions legitimately carry drift, F1).
- Monetary `yhat_au` IRF flips sign at ANY horizon OR `|magnitude|` moves > 2× the −0.039% baseline, and the AUX-trend device cannot restore it → **demote the block to stationary-gap** (loads on NO trend, adds NO unit root — the RER/NFA precedent).

**Per-block (graceful degradation, a first-class design principle):**
- GN coef wrong-signed for the host EC speed (R3) → keep the dl-calibrated forward-anticipation, or stationary-gap.
- Engineered target's host EC speed not stable+correct-signed after the AUX split → stationary-gap.
- A block needs a contemporaneous shared-trend term on its TARGET RHS → rewrite as lagged levels (`bg_test7`) or native-live Fix-B for that one block (relaxed gate).

**Numerical-fragility guard (§1.5):** with ~30 roots clustered at exactly 1, the QZ ordering at the `1±1e-9` boundary is fragile — one root nudged to `1.0000001` by a cointegrated rewrite is mis-counted as explosive and trips `edim`. Keep stochastic-trend cardinality minimal; after each phase log not just the count but the MARGIN of the nearest-to-boundary root. Distinguish a genuine boundary problem from GOTCHA-2 collinearity (`info=30`) via `model_diagnostics`.

**If a block refuses to cointegrate even with the full A–F device set:** keep it `ll`. **A hybrid `dd`/`ll` model is the blessed terminal state.** Honest a-priori expectation: Financial, Fiscal, Deflators-import/export, Imports, Exports, Consumption, Housing are likely-convertible; **Business-inv (R²=0.09), Production (multi-sector non-Harrod-neutral + MFP flat), Labour (DW=0.32), and External/NFA (genuine mint aborts `steady`; no AU CA/NFA data → fully calibrated, violating the "nothing calibrated" directive) are at-risk and the baseline expectation is a stationary-gap (`ll`) retention.** A co-trending `EFF*` RW that absorbs the level residual is observationally near-equivalent to a gap — do NOT book it as a `dd` success.

**Angle-level / global kill (blessed terminal state):** if >3 of the ~11 blocks fail their cointegration/IRF gate even with the full device set, OR after Phases 1–6 the cumulative monetary IRF has drifted >2× from −0.039% or `edim≠5`, **STOP and ship the partial conversion** (low/med-risk blocks `dd`, thin-data blocks retained `ll`).

**The two genuine open hazards (from the adversarial reviews, carry into execution):**
1. **Cross-block `yhat_dom` coupling (Phase 3, the showstopper the per-block specs all dodged).** Verified live: `yhat_dom` (:258) sums `w_*·dln_*` and feeds the unit-root accumulators `yhat_nm`/`yhat_E`. Mitigation: Phase 3 is atomic; OR re-write `yhat_dom` to consume `(dln_*−g_*)`. Prototype `partial_real` shows the system CAN coexist once the F3 de-drift is applied consistently — but it omits `yhat_dom`, so Phase 3 must re-verify with `yhat_dom` present.
2. **The CD gap-as-residual hazard (Phase 8).** `yhat_au=ln_Q−ln_QN` is stationary ONLY if the engineered tfp/capital/pop trends EXACTLY cointegrate; if not, the gap inherits a near-unit root and the 1.08708 resonance moves/multiplies (`edim>5`). The multi-sector aggregator is NOT Harrod-neutral under live coefficients (mining 0.51, dwelling 0.95). If Phase 8 fails, the engine stays the live `ll` `ln_Q=ln_QN+yhat_au` form — a legitimate hybrid.

---

## (7) REFERENCE PROTOTYPES (all in `/Users/davidstephan/Documents/AUSPAC/dynare/scratch_levels/`)

**Spine (the feasibility proof):**
- `bg_full.mod` / `.log` — Fix-C multi-accumulator + jumper, BK PASS (1/1), level residuals 0. THE SS construct.
- `synth_levels.mod` / `.log` — 2 native `dd`-PAC blocks + 2 jumpers + trends, BK PASS (2/2); minted GN finite.
- `partial_real.mod` / `.log` + `gate_partial_real.m` — production CD + housing + consumption + `pv_yh`, BK PASS (1/1), `maxeig=1.018750`, monetary impact +1.10.

**Per-block prototypes (each PASS in isolation; offline mint `mint_<block>.mod` + live-shaped `lev_<block>.mod`):**
- `lev_monetary_fiscal.mod` (5/5 PASS, `maxeig=1.086957`) + `lev_mf_indet.mod` (5/5 PASS at `alpha_i=0.5` — proves F2) + `mint_monetary_fiscal.mod` (GN=0.1952).
- `lev_production.mod` (1/1 PASS) — but the live multi-sector aggregator is NOT the textbook CD it implements (§3 risk).
- `lev_consumption.mod` (PASS) + `mint_consumption.mod` (GN=0.0918) — R2 host re-point.
- `lev_housing.mod` (PASS) + `mint_housing.mod` (GN=+0.0797 at theory speed) + `mint_housing_fastspeed.mod` (GN wrong-signed at the live fast speed — R3).
- `lev_exports.mod` (PASS, edim=2) + `mint_exports.mod` (GN=+0.0230).
- `lev_imports.mod` (PASS) + `mint_imports.mod` (GN=+0.1362).
- `lev_deflators.mod` (PASS, GOTCHA-1) + `mint_deflators.mod` (GN=+0.0918).
- `lev_business_inv.mod` (PASS in isolation) + `mint_business_inv.mod` (GN=+0.0307).
- `lev_labour.mod` (PASS in isolation) + `mint_labour.mod` (GN=+0.1141).
- `lev_external.mod` — ⚠ **the edim=1 "PASS" was a HAND-MODIFIED equation, NOT the genuine mint**: with the actual minted PAC expression (`mint_external.mod`, GN=+0.1501) the static residual is **0.412 and `steady` ABORTS** (`lev_external_genuine.log`). External is therefore an **`ll`-retention candidate** (keep `nfa_gdp` a plain stationary-ratio accumulator), not a `dd` success — see §8 GAP-2.

**FAIL guardrails (do NOT reintroduce these patterns):**
- `bg_test.mod`/`bg_test3.mod`/`bg_growthrate.mod` — drift in the level law → `−g` residual / singular Jacobian.
- `bg_test7.mod` — contemporaneous trend on a `trend_component_model` target RHS → rejected (the legality rule).
- `bg_test8.mod`/`bg_test9.mod` — `var_model` with an I(1) target → GN=NaN, silent `ll`.
- `bg_test5.mod` — Fix-A native-live escape (`steady(nocheck)`, residual −0.004) — gated exception only.

**Other references:** pilot recipe `dynare/scratch_pilot/PILOT_FINDINGS.md`; ll-vs-dd authority `ECBMC_vs_AUSPAC_mechanics.md`; ECB-MC templates `.scratch_refs/ecb_mc_equations.txt` (business :62, consumption :234, house-price :445, labour :510, production CD :680-690, gap-as-residual :103); PEER-A devices `.scratch_refs/peera_equations.txt`. Live monolith landmarks: `yhat_dom` :258, `ln_c_level`→`c_hat` :1630, dangling `ln_C_star` :2010/:2013, housing GN wrong-signed :1454, jumpers :2161/:2279/:2283, `lambda_hyst=0` :1359, `pi_ss_au` :1010, `alpha_k` :1014, SS pins :2670–2974. Gate to harden: `dynare/check_bk.m` (line 31 only prints `maxss`).

---

## (8) ADVERSARIAL REVIEW — readiness + the must-fix gaps before execution

**Readiness verdict: NEEDS-REVISION (NOT blocked).** The spine machinery is genuinely proven (Fix-C balanced-growth + native `dd`-PAC + the 5-jumper keystone all solve in live Dynare 7.0), and the plan correctly leads with the `yhat_dom` coupling and the hybrid `dd`/`ll` fallback. But four items must be folded into the gates / per-block table before a first commit (none need new prototypes — all are plan revisions):

- **GAP-1 (Harrod-neutrality is a Phase-3/8 PRECONDITION, not a downstream risk).** The Production gate "the aggregate `dln_y_star` equals `g_y`" is *unsatisfiable under the live coefficients* (mining `κ_qk_m=0.51`, dwelling `κ_qh=0.95` ⇒ weighted `dln_y_star≈0.0042 ≠ 0.0075`). **Fix:** Phase 3/8 must FIRST either re-pin the sector drifts so the `w_qn_*`-weighted sum hits `g_y`, or accept the multi-sector engine stays `ll` (`ln_Q=ln_QN+yhat_au`). Make the `ll`-engine fallback the explicit default, not a contingency — the rest of the expenditure system can still go `dd` against an `ll` production core.
- **GAP-2 (External overclaim — FIXED in §3/§6/§7).** `lev_external.mod`'s edim=1 "PASS" was a hand-modified equation; the genuine mint aborts `steady` (residual 0.412). External/NFA is an `ll`-retention candidate.
- **GAP-3 (decouple the live monetary-IRF gate from the prototype impact).** The §2 gate "`yhat_au` trough within 2× of −0.039%, no sign flip" must NOT be checked against the prototypes: `partial_real`'s `+1.10` impact is a synthetic-calibration, synthetic-shock number that only proves BK-solvability — it is NOT comparable in sign/scale to the live −0.039%. The IRF gate applies **only after a live conversion**, against the live `au_pac.mod` baseline. State this explicitly so the +1.10 is never read as a sign-flip failure.
- **GAP-4–9 (fold live-coupling reconciliations into the per-block table + kill criteria).** Each convertible block must, at commit, reconcile against the LIVE host (not the synthetic prototype): (4) consumption — avoid double-counting GN if `b_PAC_c·dy_bar_gap` (the existing hand-rolled growth-neutrality analogue) is retained; (5) housing/deflator — do not delete the existing live channels (`b_ph_ih` Tobin-Q, the cost-share weights) when re-pointing; (6) `piQ` is a composite in the live model — re-mint against the real 19-regressor `pQ_level_nm` belief VAR, not a toy; (7) check the `rlh_gap`/`gamma_c` symbol names exist live before pasting; (8) the reconstructed cointegration gap `target−host` must be verified **mean-reverting in simulation** (not merely residual=0 at SS) — add to the per-commit kill criteria; (9) the "nothing calibrated" directive makes fully-calibrated-target blocks with NO AU data series (External/NFA; the housing dwelling-per-capita target) `ll`-retention candidates **independent of whether they BK-solve**.

**What the review CONFIRMED as sound (no fix):** F2 determinacy retraction (`alpha_i=0.5`→`edim=5`, monetary block carries no Taylor-principle BK risk); the R1 `check_bk.m` residual-gate hardening + the 5-arg `evaluate_static_model` signature; the F3 GN-determined `host_ss` arithmetic; GOTCHA-1 (the 1.367 explosive root from a raw `h·target(-1)` loading); and the first-class hybrid-terminal-state / graceful-degradation design.

**Net:** the conversion is **feasible and de-risked to a clear execution path**; the honest terminal state is a **hybrid `dd`/`ll`** with Financial/Fiscal/Deflators/Imports/Exports/Consumption/Housing the `dd` candidates and Production/Labour/Business-inv/External the likely `ll` retentions.
