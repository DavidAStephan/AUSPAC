# Government fiscal block → ECB-MC alignment: scope & workplan (2026-06-15)

**Why:** the levels-vs-gaps audit (`AUDIT_LEVELS_VS_GAPS_2026-06-15.md`) scored the **Fiscal & Government block 35/100** — the lowest of the 10 blocks and the biggest single ECB-MC-alignment gap. This scopes the fix. Self-contained: a fresh session starting from this doc + the listed anchors can execute Stage 1 end to end.

**Coefficient policy** (`project_overview`): IMPOSE theory targets, ESTIMATE speeds, calibrate only where unidentified (disclose). **Gates:** `check_bk_var.m` (REGIME=0) + `check_bk.m` (REGIME=2) + `check_identities.m` + `check_moments.m`; toolchain in `reference_bk_verify_toolchain`. Commit-on-PASS on a branch off the current one.

---

## 1. Accurate current state (verified in code, 2026-06-15)

The audit's domain agent said government is "MISSING a level-EC." **That is not quite right — there IS one.** The real shortfalls are that it is *calibrated/reduced-form*, not *estimated/structural*, and that there is no explicit debt accounting.

`au_pac.mod:3279`:
```
dln_g = g_y + rho_g*(dln_g(-1) - g_y) + b0_g*(ln_QN(-1) - ln_G(-1)) + phi_g*yhat_au + eps_g
ln_G  = ln_G(-1) + (dln_g - g_g)                                                 (:2757)
```
- `rho_g = 0.85` (AR persistence) — **calibrated**.
- `b0_g = 0.05` (level-EC speed: `ln_G` error-corrects to potential `ln_QN`, unit elasticity ⇒ G is a constant share of GDP in the LR) — **calibrated**; the comment explicitly calls it "the FR-BDF wp1044 debt-stabilising transfer-rule speed" (sweep 0.02–0.20). **This is already a reduced-form debt stabilizer** — it prevents G from drifting relative to potential, which is what an implicit debt rule does.
- `phi_g = -0.1` (countercyclical: G rises when `yhat_au` < 0) — **calibrated**.
- G is routed to non-market potential (`theta_g_nmk` own-production) + market demand (`m_g*w_g` in `dln_Q_nm_dem`). Public capital exists (`dln_k_g`/`ln_K_g`, `kappa_qk_g=0.1079` → `dln_y_star_nmk`); public investment is **proxied** as a fixed slice of G, not a separate GFCF flow. (`i_G` is a govt asset *return* for property income, not investment.)
- Taxes `tau_GST_gap` / `tau_PAYG_gap` / `tau_CIT_gap` are **exogenous tax-RATE gaps** (feed CPI / consumption / investment), NOT tied to a budget constraint.
- **No government debt stock, no deficit/net-lending, no debt-stabilising tax/transfer rule.**

**NB the `GOVT_NONMARKET_WORKPLAN_2026-06-14.md` is largely DONE** (its Fix A: `w_nm_g` 0.886→0.582, constraint `w_nm_g*w_g=0.140 ≤ w_qn_nmk=0.185` now satisfied; its Fix B-full: public capital `ln_K_g`+`kappa_qk_g` live). This plan is a *different* axis (the `dln_g` EC + fiscal closure), not that one.

## 2. ECB-MC target (what "fully aligned" looks like)

ECB-MC (`.scratch_refs/ecb_mc_*.txt`) has a full fiscal block: govt consumption `DE_GO_COR` and investment `DE_GO_ITR` as distinct demand components (both error-correct in levels to targets); a complete tax/transfer account (`DE_GO_DTN`, `DE_GO_HH_DTN`, `DE_GO_BU_DTN`, social contributions, subsidies, `DE_GO_CEN` compensation, `DE_GO_IPN` interest); net lending `DE_GO_B9N`; and — the keystone — **government debt-to-GDP `DE_DB2YEN` (demeaned, plus its square `DE_DB2YEN_DM_SQ`) feeding a debt-stabilising fiscal rule** (taxes/transfers respond to the debt gap, with a nonlinear high-debt term). Stationarity of the debt path is *structural* (the rule), not assumed.

**Gap vs AUSPAC, ranked by ECB-MC-alignment value per unit risk/effort:**
| # | Gap | Risk | Data in repo? |
|---|---|---|---|
| 1 | `b0_g`/`phi_g`/`rho_g` calibrated, EC target implicit (no `g_hat`) | **LOW (BK-safe)** | ✅ govt cons. (5206), gap |
| 2 | Govt investment (GFCF) not a distinct component | MED | ✅ 5204 public GFCF |
| 3 | No explicit debt + debt-stabilising rule (the keystone) | **HIGH (BK)** | ❌ need ABS 5512 / RBA debt |
| 4 | Taxes exogenous, not tied to the budget constraint | HIGH | ✅ 5206 taxes/transfers |

---

## STAGE 1 — estimate the fiscal EC + formalize a `g_hat` target  ★ DO THIS FIRST (BK-safe, structural)

**Goal:** replace the 3 calibrated params with AU estimates and give the fiscal block a real error-correction TARGET (`g_hat`), structurally parallel to consumption (`c_hat`), investment (`ib_hat`), employment (`n_hat`). This is the 35→~58 block-score jump, BK-safe (the EC is a stationary attractor — no trending accumulator added). **Expected overall levels-alignment lift: ~+3-4pp** (Fiscal is ~10% of the model).

### 1.1 — Estimate on AU data (new `data/pac_blocks/estimate_govt_ec.m`, register in `run_port_regression`)
- **Data:** general-government final consumption, CVM SA, from `data/abs_rba/abs_5206_vol.xlsx` (the General-govt FCE column the existing `estimate_tot_fiscal_channels.m` already reads — reuse that column index); total GDP/potential (HP-filtered `ln(GDP)` or the model's potential proxy) for the cointegrating target; the output gap (HP-gap of GDP) for the `phi_g` term.
- **Engle–Granger 2-step:** (a) test `ln_G ~ ln_Y` cointegration and the **unit-elasticity** restriction (is govt consumption cointegrated 1:1 with output? — impose 1.0 per theory if the estimate is near 1, else report). (b) ECM: `Δln_G = α·(ln_Y(-1) − ln_G(-1)) + φ·ygap(-1) + ρ·Δln_G(-1) + ε` → recovers `b0_g=α` (expect 0.08–0.15), `phi_g=φ` (countercyclicality — AU fiscal policy is weakly countercyclical; if insignificant, calibrate small + disclose), `rho_g=ρ`.
- **Output:** `results_govt_ec.matport.txt` with `b0_g`, `phi_g`, `rho_g` + t-stats + the cointegration test.

### 1.2 — Formalize a `g_hat` target (the ECB-MC form-match)
Currently `dln_g` error-corrects *directly* to `ln_QN`. Give it an explicit target like every other component:
```
// new var g_hat (belief/ECM target, SS=0); new param rho_g_aux (target smoothing)
g_hat  = rho_g_aux*g_hat(-1) + (1-rho_g_aux)*(ln_QN - ln_QN_g);   // G targets a share of NET potential (excl own-production, mirroring c_hat's ln_QN-ln_QN_g netting)
dln_g  = g_y + rho_g*(dln_g(-1)-g_y) + b0_g*(g_hat(-1) - ln_G(-1)) + phi_g*yhat_au + eps_g;
```
- Declare `g_hat`; SS=0; add to `stoch_simul`. `rho_g_aux` calibrated (e.g. 0.5) or estimated.
- **Why `ln_QN - ln_QN_g`** (not bare `ln_QN`): mirrors the `c_hat` netting (tax-financed own-production isn't extra demand capacity) — keeps the fiscal target consistent with the consumption target. *(Decision point: bare `ln_QN` is simpler and is the current implicit target; the netted version is more internally consistent. Pick one, disclose.)*
- **BK safety:** `g_hat` is stationary (loads de-drifted `ln_QN`, SS=0) exactly like `c_hat`/`ib_hat` — adds one stationary state, no unit root. Should be BK-trivial. The belief companion stays AR (no h_pac regen — `g_hat` doesn't enter a PAC `pac_expectation`, it's a plain ECM target like the satellite beliefs).

### 1.3 — Gates (commit-on-PASS)
- `check_bk_var` + `check_bk`: PASS (BK-safe). **The fiscal multiplier + monetary headline shift** (estimated `b0_g`/`phi_g` differ from 0.05/−0.1; a faster EC and/or stronger countercyclicality changes the eps_g IRF and, via `phi_g`, slightly the monetary IRF — current −0.3435%/−0.2983%). **Record + user-ratify the new headline.**
- `check_identities`: G routing (`theta_g_nmk`, `m_g`) unchanged ⇒ identities intact (id1/2/3 < 1e-8); `eps_g` GDP-P≈GDP-E sane.
- `check_moments`: govt-consumption growth std vs data should hold/improve.

---

## STAGE 2 — government investment (GFCF) as a distinct component  (optional, MED risk)

ECB-MC has `DE_GO_ITR` separate from `DE_GO_COR`. AUSPAC lumps public GFCF into `w_g` (dynamics following GFCE) and proxies public capital off `dln_g`. Split it:
- Re-partition the expenditure weight `w_g=0.24` → `w_gc` (govt consumption) + `w_gi` (govt investment), from ABS 5204 public GFCF / `abs_5204_gfcf_by_industry.xlsx` (general-government + public-corporations GFCF ≈ 5–6% of GDP). **This touches the `C+Ib+Ih+G+X−M=1` expenditure closure** — same care as the agriculture VA carve (keep the sum exact).
- Add a `dln_ig` flow (govt investment) that (a) feeds the expenditure identity at `w_gi` and (b) drives `ln_K_g` (replacing the current `dln_k_g ~ dln_g` proxy with the real flow). Public capital → `dln_y_star_nmk` via the existing `kappa_qk_g` channel.
- **Risk:** re-partitioning the live expenditure weights + the `m_i`/closure interaction (the F2 demand residual reads `w_g*m_g`); must re-pin like the ag carve. MED. Gates as Stage 1 + the closure check.

---

## STAGE 3 — explicit debt + debt-stabilising rule (the ECB-MC keystone)  ★ LONG POLE, HIGH BK-RISK

This is the genuine ECB-MC fiscal closure and what would take the block to ~85. **But it is the same risk class as the trade/NFA refactor** (the audit's other long pole): government debt-to-GDP is a near-unit-root accumulator, and the model already had to set `kappa_nfa=0` because a bounded-I(1) ratio "permanently shifts under shocks → breaks gap-reversion."
- Add: primary balance (revenue − non-interest spending), interest bill (`i_G`/`i_10y` on the stock), debt accumulation `gg_debt = gg_debt(-1)·(1+i) − primary_balance` expressed as **de-drifted debt-to-GDP**.
- **Debt-stabilising rule** (the keystone): a tax or transfer instrument responds to the debt-to-GDP gap (ECB-MC `DE_DB2YEN` feedback; optionally the nonlinear `_SQ` high-debt term). **This feedback is what makes debt stationary** — too weak ⇒ debt drifts ⇒ BK fail / non-reversion; strong enough ⇒ reverts. The rule speed must be tuned for BK reversion (expect the same delicate dance as `rho_ynm`/`theta_dem`).
- **Data:** government debt-to-GDP + deficit — **NOT in repo**; download ABS 5512 (Government Finance Statistics) or RBA fiscal tables.
- **Marginal value caveat:** because `b0_g` already provides a *reduced-form* debt stabilizer (G can't drift from potential), Stage 3's gain is **explicit debt accounting + a richer fiscal-multiplier/sustainability channel**, NOT fixing a divergence bug. Worth it only if you want the genuine SFC fiscal block; otherwise Stages 1–2 capture most of the alignment at a fraction of the risk.

---

## Recommendation & sequencing
1. **Stage 1 now** — BK-safe, fully estimable on in-repo data, the clean 35→~58 structural win; the immediate "next piece of work." ~1 session.
2. **Stage 2 next** if public-GFCF detail is wanted — moderate, in-repo data, mirrors the ag carve.
3. **Stage 3 only as a deliberate multi-session project** with the debt data downloaded — high BK-risk, the genuine ECB-MC keystone, but reduced-form-stabilised already.

After Stages 1–2 the Fiscal block ≈ 58–65 and overall levels-alignment ≈ **65–70%** (from 62%); Stage 3 (if it lands) pushes Fiscal to ~85 but is gated on BK feasibility just like trade/NFA.

## Resume pointer
- **Code anchors:** `dln_g` :3279, `b0_g`/`phi_g`/`rho_g` :1334-1336, `ln_G` :2757, `g_g` :1057, `theta_g_nmk` :1619, `dln_y_star_nmk` :2496, `ln_QN_g` :2509, `dln_k_g`/`ln_K_g` :2500-2506, `c_hat` netting (the `ln_QN-ln_QN_g` pattern to mirror), `dln_Q_nm_dem` (m_g*w_g) :3350, the `C+Ib+Ih+G+X−M=1` weights :1337-1343.
- **Data:** `data/abs_rba/abs_5206_vol.xlsx` (govt FCE col — see `estimate_tot_fiscal_channels.m`), `abs_5206_taxes.xlsx`, `abs_5206_social_assistance.xlsx`, `abs_5204_gfcf_by_industry.xlsx` (public GFCF), `abs_5204_net_capital_stock.xlsx` (public capital); **Stage 3 needs ABS 5512 (download).**
- **Estimator:** new `data/pac_blocks/estimate_govt_ec.m`, register in `run_port_regression`.
- **Memories:** `project_levels_conversion`, `project_gap_architecture_and_f2` (the b0_g/theta_dem stationarity machinery), `project_ecbmc_deep_audit_2026_06_14`, `project_nmk_audit_intl_education` (the done GOVT_NONMARKET work), `project_overview` (coefficient policy). Audit: `AUDIT_LEVELS_VS_GAPS_2026-06-15.md`.
