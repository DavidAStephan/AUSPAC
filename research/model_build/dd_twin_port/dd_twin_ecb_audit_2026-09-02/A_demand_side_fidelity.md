<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1 9e5ba48a39e6 | written 2026-09-02 -->

# A — Demand-side fidelity: `dynare/au_pac.mod` (production) vs `dd_twin/model/consumption_joint.mod` (twin)

**Scope.** Consumption, business investment (non-mining + mining), dwelling investment, employment,
exports, imports, government (consumption + GFCF), and the GDP identity. Both `.mod` files read
equation by equation; every parameter value looked up with `python3 dynare/aux/model_facts.py`
(production, `model_facts --check` = **FRESH**, `mod_sha1=8115287…`) or from
`dd_twin/aux/twin_model_object.json` (twin, `git hash-object consumption_joint.mod` =
`9e5ba48a39e6…`, **matches**, 713 params / 358 endo).

**Evidence grading.** `[stated]` = the exact lines / compiled values are cited and the claim is
arithmetic. `[inferred]` = the claim needs a run I did not make (no MATLAB in this task).

**Reading the tables.** "same object" asks whether the twin's regressor *is* production's variable,
not whether it is named after it. "bridge" is the visible `/100` or `*100` a percent↔fraction
coupling needs (CLAUDE.md, Conventions).

---

## 0. Cross-cutting things worth knowing before the block-by-block

### 0.1 Two of the six PAC blocks the twin runs use an expectation production RETIRED

Production's REGIME=0 (the production default) runs **three different expectation objects** across
the six PAC hosts:

| PAC block | production REGIME=0 expectation | twin's expectation |
|---|---|---|
| consumption | frozen h-vector `h_pac_c_*` (`au_pac.mod:2127`) | h-vector `pe_ocor`+4 components (`:1860-1872`) ✔ same class |
| mining inv | frozen h-vector `h_pac_ib_m_*` (`:2395`) | h-vector `pac_expectation_pac_mining` (`:1914`) ✔ same class |
| non-mining VA price | frozen h-vector `h_pac_pQ_nm_*` (`:2205`) | h-vector ✔ same class |
| **business inv (nm)** | **analytic `kappa_pac_ib` form** (`:2226`) | **h-vector** `pe_ibnm_o`+`pe_ibhat` (`:2007`,`:2010`) |
| **dwelling inv** | **analytic `kappa_pac_ih` form** (`:2181`) | **h-vector** `pe_ih_o`+`pe_ih_hat` (`:2103`,`:2106`) |
| **employment (nm)** | **analytic `kappa_pac_n` form** (`:2250`) | **h-vector** `pe_n_o`+`pe_n_hat` (`:2151`,`:2154`) |

`[stated]`. The coverage pin discloses this ("the comparator is DORMANT (kappa_pac_ih,
au_pac.mod:2181)", rows 75/86/92 of `dd_twin/aux/coverage_map_pin.txt`) — but only as a *reason not
to score coverage*. The **economic** consequence is not drawn anywhere, and production's own
comments say what it is:

* `au_pac.mod:2157-2172` — the frozen `h_pac_ih` literal was replaced *because it had the WRONG
  SIGN*: "On a 100bp tightening R1 gives `pac_expectation_pac_ih = -0.134` (it AMPLIFIES), while the
  old anchor gave `+0.142` — the WRONG SIGN." The twin runs the object that gave `+0.142`'s class.
* `au_pac.mod:2236-2246` — the frozen `h_pac_n_nm` literal "measured at **1.9x** the R1-exact
  expectation per unit of target and **7 quarters late**", producing an Okun trough ratio "2–4x
  outside the ECB/FR-BDF family". The twin runs an h-vector for `AU_N`.
* `kappa_pac_ib` likewise replaced `h_pac_ib_nm` (`au_pac.mod:4144`).

The twin's h-vectors were re-minted from the twin's own companion and Check B scores them at
97.85 % / 86.04 % / 99.99 % *against production's frozen h-vectors* — i.e. against records
production keeps **dormant**. So for half the demand side the twin's expectation fidelity is
measured against an object production does not run. This is, on the file's own evidence, the
single largest structural difference on the demand side. `[stated]` for the structure,
`[inferred]` for the IRF consequence.

Corroborating measurement already on disk: of the six new DEFECTs recorded at
`dd_twin/aux/equivalence_pin.txt:258-273`, **five are `dwelling_investment_pct`**.

### 0.2 The twin's target gap-legs are one quarter early — in three blocks, disclosed in one

Production writes every target regressor at `(-1)` and then reads the target at `(-1)` in the ECM
(net lag 2). The twin's "O-target" trend legs replicate that (`AU_HH_OCOR_L` reads
`log(AU_HH_YPOT(-1))`, `AU_IB_NM_O` reads `AU_ELS_L(-1)`, `AU_IH_O` reads `AU_ELS_L(-1)`,
`AU_N_O` reads `AU_NSTAR_L(-1)`) — all correct. But the **gap** legs bolted onto those targets are
contemporaneous:

| twin equation | contemporaneous legs | production's timing |
|---|---|---|
| `AU_HH_TARGET` `:1887` | `AU_TAU_PAYG_GAP`, `AU_PV_YH`, `AU_I_GAP`, `AU_PI_GAP` | all `(-1)` in `c_hat` `:2140` |
| `AU_IB_NM_TARGET` `:2019` | `AU_RKB_GAP` | `rKB_hat(-1)` in `ib_hat` `:2147` |
| `AU_IH_TARGET` `:2115` | `AU_UC_H_GAP`, `AU_HD_GAP`, `AU_PH_GAP` | all `(-1)` in `ih_hat` `:2192` |

`[stated]`. The pin discloses this **only for consumption** (row 45, "G23"). Business investment and
dwelling investment carry the same one-quarter advance undisclosed.

### 0.3 Unit-class audit of the demand side

I checked every cross-class coupling in scope. The bridges are, with two exceptions, correct and
visible:

| coupling | twin | production | verdict |
|---|---|---|---|
| `au_c_dsr` on `diff(AU_DSR_GAP)` | `-0.001006` | `alpha_DSR = -0.1006`, written `/100` | ✔ exact |
| `au_c_dep` | `+0.0005` | `alpha_dep = 0.05`, `/100` | ✔ |
| `au_c_trwb` | `0.0309375` | `alpha_c_wb*w_sav_T/w_sav_L = 0.18*0.154/0.896` | ✔ exact |
| `au_c_tw_i_live` on `AU_I_GAP` (%) | `-0.011455847` | `a_c_i = -1.1455847`, `/100` | ✔ exact |
| `sigma_nm_w` on `AU_RKB_GAP` | `-0.2169038` | `-sigma_nm/uc_k_ss = -0.5366/2.473908` | ✔ exact |
| `au_binv_ygap` | `1.1835334` | `b3_ib/w_qn_nm = 0.69/0.583` | ✔ exact |
| `au_n_ygap_sr` | `-0.03962264` | `b5_n/w_qn_nm = -0.0231/0.583` | ✔ exact |
| `chi_m_cyc_w` | `0.857633` | `chi_m_cyc/w_qn_nm = 0.5/0.583` | ✔ exact |
| `au_x_xdd` | `5.4417178` | `1/(mn_xres_c*w_x) = 1/(0.735062*0.25)` | ✔ exact |
| `gamma_x_w` | `0.003928` | `gamma_x/100 = 0.3928/100` | ✔ (object substituted, see §6) |
| `gamma_m_w` | `-0.008615` | `gamma_m_pne/100` | ✔ (object substituted) |
| `au_s_tot` on `(AU_PCOM_L-AU_PCOM_BAR)` | `3.00` | `beta_s_tot*100*100` | ✔, and `financial.m:519` shows the two bridges by name |
| **`au_s_pi` on `AU_PI_GAP`** | **`0.01`** | **`alpha_s_pi = 0.01`, copied raw** | ✘ **missing `S_BRIDGE`, see D1** |
| `au_ib_m_pcom_sr` on `diff(AU_PCOM_L)` | `0.0986` | `b3_ibm*(dln_pcom/100)` | ✔ (twin's `AU_PCOM_L` is a plain log) |
| `au_ibm_cf_load` | `1.9898` | `theta_ibm_cf`, `pcom_level/100` on production's side | ✔ disclosed, pin row 62 |
| `AU_PV_YH` `:1899` | `/100` on `AU_U_GAP`, `AU_S_GAP`, `AU_S_GAP_LAG`, `AU_YHAT_US`; `*100` on `AU_DPCOM` | production's `pv_yh` `:2753` literal on fraction-class `b_*` | ✔ all five bridges present and correct |

The `AU_PV_YH` bridges are what **prove** the twin's `AU_S_GAP` is PERCENT class (production's
`s_gap` is FRACTION — CLAUDE.md Conventions). That is the fact defect **D1** turns on.

---

## 1. Consumption — `ln_c_level` / `c_hat` ↔ `AU_HH_COR` / `AU_HH_TARGET`

### 1.1 Side by side

**Production host** `au_pac.mod:2134`
```
diff(ln_c_level) = b0_c*(c_hat(-1)-ln_c_level(-1)) + b1_c*diff(ln_c_level(-1)) + pac_expectation_pac_c
  + (i_gap(-1)/100)*b2_c + yhat_au*b3_c + alpha_c_r*pv_r_lh_gap
  + b_HtM*(wt_H_real_gap-yhat_au) + b_HtM_tr*(...) + b_HtM_pr*(...) + alpha_c_w*wealth_gap
  + kappa_c_gn*(dln_y_star(-1)-g_y)
  + alpha_DSR*((DSR_gap-DSR_gap(-1))/100) + alpha_dep*((dep_inc_gap-dep_inc_gap(-1))/100)
  + alpha_c_wb*((pi_w(-1)-pi_c(-1))/100 + diff(ln_n_level(-1)) + (w_sav_T/w_sav_L)*diff(tr_H_real_gap(-1))) + eps_c;
```
**Twin host** `consumption_joint.mod:1875`
```
diff(log(AU_HH_COR)) = au_ecm_pac_consumption*(AU_HH_TARGET(-1)-log(AU_HH_COR(-1)))
  + au_hh_cor_pac_L1*diff(log(AU_HH_COR(-1))) + b3_c*AU_Y_GAP + alpha_c_wb*diff(AU_WB_L(-1))
  + au_c_dsr*(AU_DSR_GAP - AU_DSR_GAP(-1)) + au_c_dep*(AU_DEP_INC_GAP - AU_DEP_INC_GAP(-1))
  + au_c_trwb*(AU_TR_H_REAL_GAP(-1) - AU_TR_H_REAL_GAP(-2))
  + pe_ocor + pac_consumption_component1_pac_growth_neutrality_correction*diff(AU_HH_OCOR_L(-1))
  + au_c_tw_i*pe_i_gap + au_c_tw_pi*pe_pi_gap + au_c_tw_yh*pe_yh + au_c_tw_tau*pe_c_tau + res_AU_HH_COR;
```

| leg | production | twin | verdict |
|---|---|---|---|
| ECM speed | `b0_c = 0.2006` | `au_ecm_pac_consumption = 0.2006` | ✔ bit-equal, same sign/orientation |
| own lag | `b1_c = 0.01` | `au_hh_cor_pac_L1 = 0.01` | ✔ |
| output gap | `b3_c*yhat_au` (contemp.) | `b3_c*AU_Y_GAP` (contemp.) | ✔ same param, same object (pin row 56) |
| GN | `kappa_c_gn*(dln_y_star(-1)-g_y)`, `kappa_c_gn = 0.0718817812118743` | `…growth_neutrality_correction*diff(AU_HH_OCOR_L(-1))`, **value `0.0718817812118743`** | ✔ same coefficient, **different forcing object** (Dynare-native GN on the target's own growth vs production's potential-growth deviation). DDFORM-legitimate; the twin's forcing is one further quarter back (`log YPOT(-2) − log YPOT(-3)` vs `dln_y_star(-1)`). `[stated]`, low severity |
| cash-flow | `alpha_DSR`, `alpha_dep` | ✔ both, bridged | ✔ (STEP G2) |
| wage-bill | `alpha_c_wb` on a **three-element** bracket | `alpha_c_wb*diff(AU_WB_L(-1))` + `au_c_trwb*diff(AU_TR_H_REAL_GAP(-1))` | elements 1+2 substituted by `AU_WB_L = log(AU_HH_DIR)-AU_YSTAR_L-au_wb_l_launch`; element 3 ported exactly. Disclosed, pin row 43 |
| `b2_c`, `alpha_c_r`, `b_HtM`, `b_HtM_tr`, `b_HtM_pr`, `alpha_c_w` | **all exactly 0** | absent | ✔ trap-11 legitimate |

### 1.2 The target

**Production** `au_pac.mod:2140` — `rho_c_aux = 0`, so `c_hat` is **not** an AR object:
```
c_hat = a_c_y*((ln_QN_cyc(-1)-ln_QN_g(-1)-phi_fo*w_qn_m*ln_QN_m_cyc(-1))/norm_c_inc)
      + a_c_i*(i_gap(-1)/100) + a_c_pi*(pi_au_gap(-1)/100) + a_c_u*u_gap(-1)
      + a_c_yh*yh_ratio_hat(-1) + a_c_yh*a_c_pv*(pv_yh(-1)-yh_ratio_hat(-1)) + a_c_PAYG*tau_PAYG_gap(-1)
      + a_c_w*(wealth_gap(-1)-yh_inc_agg(-1)) + beta_cl*(wt_H_real_gap(-1)-yh_inc_agg(-1))
      + beta_ct*(tr_H_real_gap(-1)-tr_H_fisc(-1)-yh_inc_agg(-1)) + beta_cp*(prop_H_real_gap(-1)-yh_inc_agg(-1)) + eps_var_c;
```
**Twin** `:1887` (+ `:1878`, `:1881`).

| leg | production | twin | verdict |
|---|---|---|---|
| no AR | `rho_c_aux = 0` | no AR in `AU_HH_TARGET` | ✔ **correct**, and this is why the twin needs no `1/(1-ρ)` rescale here (contrast §4) |
| permanent income | `pv_yh(-1)` at unit weight (identity: `a_c_yh = a_c_pv = 1`) | `AU_PV_YH` at unit weight, production's own 15-leg literal re-derived to 4.9e-13 | ✔ (pin row 47) |
| `a_c_u` | `0` | absent | ✔ structural zero |
| `a_c_i`, `a_c_pi`, `a_c_PAYG` | `-1.1456`, `+1.1456`, `-0.23866` | `/100`-bridged, exact | ✔ value; ✘ timing (§0.2) |
| **`beta_ct`** | **`0.273476`** | **`0`** | ✘ **the adding-up restriction is broken** — see D3 |
| income object | `(ln_QN_cyc − ln_QN_g − φ·w_qn_m·ln_QN_m_cyc)/norm_c_inc`, `norm_c_inc = 0.801213` | `log(AU_HH_YPOT(-1))` with `AU_HH_YPOT = exp(AU_YSTAR_L)*(1-φ_fo_w_qn_m*AU_QNM_CYC) - w_nm_g*AU_G` `:1881` | DDFORM; see D7 |

`beta_cl + beta_ct + beta_cp + a_c_w = 0.513484 + 0.273476 + 0.093708 + 0.119332 = 1.000000` in
production — an exact adding-up restriction making the block a pure **composition tilt** with unit
total propensity out of permanent income. It is also **exactly ECB-MC's shape**
(`research/comparators/ECBMC_APPENDIX_E_F_REFERENCE.md:97`: `log(DE_HH_OCOR) = log(DE_HH_TWR) + β_l*(log EDIRL −
log TWR) + β_t*(…) + β_p*(…)` — an anchor plus weighted deviations from it). With `beta_ct = 0` the
twin's four propensities sum to **0.726524**, so the twin's target is not a composition tilt at all:
27.3 % of permanent income has no propensity attached to it. `[stated]`. The pin (row 45) discloses
the refusal and its measured reason (a fiscal loop, PARITY-1 MISS, consumption −27.64 % @Q60) and
carries it OPEN as G24; what it does **not** say is that the restriction the block is built on no
longer holds.

### 1.3 Verdict

**Close to ECB-BASE/ECB-MC mechanics: yes.** The host is ECB-MC's consumption PAC term for term
(ECM + own lag + PAC expectation + growth-neutrality + an off-PAC income-growth leg + a
lending-rate difference leg), and the target is ECB-MC's wealth-anchored composition tilt.
**The one most important gap:** `beta_ct = 0` breaks the unit-sum propensity restriction that is the
whole point of that target shape (D3).

---

## 2. Business investment, non-mining — `ln_ib_level_nm` / `ib_hat` / `rKB_hat` ↔ `AU_IB_NM` / `AU_IB_NM_TARGET` / `AU_RKB_GAP`

### 2.1 Host — a clean port

| leg | production `:2231` | twin `:2013` | verdict |
|---|---|---|---|
| ECM | `b0_ib*(ib_hat(-1)-ln_ib_level_nm(-1))` = `0.096` | `au_ecm_pac_binv = 0.096` | ✔ |
| lags | `b1_ib = 0.33`, `b2_ib = 0.11` | `0.33`, `0.11` (via `AU_DLN_IB1(-1)` `:2022`) | ✔ |
| accelerator-demand | `b3_ib*diff(yhat_nm_dem(-1))/w_qn_nm` | `au_binv_ygap*diff(AU_YHAT_NM_DEM(-1))`, `1.1835334` | ✔ exact |
| Tobin-q | `lambda_kacc*((ln_N_eff+ln_lambdaN) − theta_kq*rKB_hat − ln_K_nm)(-1)` | `au_binv_kacc*AU_Q_GAP(-1)`, `0.05`; `AU_Q_GAP = AU_ELS_L − au_theta_kq*AU_RKB_GAP/au_uc_k_ss − log(AU_KB_NM) − au_q_gap_launch` `:2025` | ✔ `au_theta_kq = theta_kq = 0.8255385` bit-equal; **`log(AU_KB_NM)` is now the non-mining stock**, so pin row 76's "RECORDED, NOT ACTED ON" clause is **stale** — the repair landed at `business_inv.mod:368`/`:86-90` |

### 2.2 Target — the real difference, and it is not disclosed as an elasticity

**Production** `:2147`: `ib_hat = ρ*ib_hat(-1) + (1-ρ)*(ln_QN_nm_cyc(-1) − sigma_nm*rKB_hat(-1))`,
`ρ = rho_ib_aux = 0.694`. Because production writes `(1-ρ)` on the **whole bracket**, the long run is
`ln_QN_nm_cyc − sigma_nm*rKB_hat` with unit weight.

**Twin** `:2019`: `AU_IB_NM_TARGET = AU_IB_NM_O + sigma_nm_w*AU_RKB_GAP`, with
`AU_IB_NM_O = au_binv_tar_const + au_binv_scale*AU_ELS_L(-1)` `:2016`, `au_binv_scale = 1`.

So the twin scales the target correctly (unlike dwelling, §4) but **substitutes the income object**:

* production's `ln_QN_nm_cyc` `:2486` is de-drifted **non-mining potential**, which by `:2482` is
  **capital-inclusive** (`α_nm·k + (1-α_nm)·(ℓ+λ)` to first order, `alpha_nm = 0.35`).
* the twin's `AU_ELS_L` `:2553` is **effective labour supply**, exogenous.

The consequence is a long-run elasticity, and it is arithmetic. In production the capital-inclusive
target closes a fixed point: `k* = α·k* + (1-α)·ℓ − σ·r` ⇒ `k* = ℓ − σ/(1-α)·r`, i.e. the long-run
user-cost elasticity of non-mining capital is **`-sigma_nm/(1-alpha_nm) = -0.8255`** — exactly the
number `au_pac.mod:2231`'s XM-B1 note claims and exactly `theta_kq`. In the twin `AU_ELS_L` is
exogenous, so there is no fixed point and the target's own user-cost elasticity is only
`-sigma_nm = -0.5366`. The `au_binv_kacc*AU_Q_GAP` accelerator (which *does* carry `theta_kq` and
`log(AU_KB_NM)`) recovers part of it; blending at the two speeds gives roughly
`-(b0·σ + λ·θ_kq)/(b0+λ) = -(0.096·0.5366 + 0.05·0.8255)/0.146 ≈ -0.636`, about **77 %** of
production's `-0.8255`. `[stated]` for the mechanism and the two endpoint numbers; `[inferred]` for
the 0.636 blend (it needs a solve). Nothing in the pin, in `business_inv.mod`, or in the block report
states the target's income object as an elasticity question — pin row 74 says `ib_hat | AU_IB_NM_HAT
| PORT` and is talking about the *belief companion*, not the live target.

Corroborated on disk: `equivalence_pin.txt:150` — `eps_g | business_investment_pct | OPEN | cert
FALLS -0.7040 @Q14 (crowding out) vs twin +0.3349 @Q30, tiers 123 — the twin has no crowding-out:
the accelerator dominates its weak rate channel`.

Note also `AU_IB_NM_HAT` `:2028` (the belief target) puts **`AU_YHAT_NM`, a stationary output *gap*,**
where production's `ib_hat` has the de-drifted potential **level** `ln_QN_nm_cyc`. Under a permanent
supply expansion production's belief target rises one-for-one and the twin's reverts to zero.
`[stated]`; it reaches only the h-vector, so it is second-order to the live-target point above.

### 2.3 `rKB_hat` → `AU_RKB_GAP` — correctly pinned SUBST

Production `:2153`: `rho_rKB_aux*rKB_hat(-1) + a_rKB_uc*(uc_k_gap(-1)/100)`; long run
`33.87353/100/(1-0.162) = 0.40422 = 1/uc_k_ss` per pp of user cost.
Twin `:2049`: `au_rkb_i10y*AU_I10Y_GAP + au_rkb_ar_L1*AU_RKB_GAP(-1) − au_rkb_fisher*(AU_PIBAR−au_pi_ss)`;
long run `0.7209358/(1-0.2328212) = 0.9397` per pp of 10-year gap, then `/au_uc_k_ss` at the point of
use ⇒ `0.3798`. Numerically within 6 % of production's `0.4042` `[stated]`. The *object* is different
and the pin (row 76) says so at length and correctly: production's `uc_k_gap` carries corporate
spreads and the live NFC leverage accelerator; the twin's carries a 10-year gap and a Fisher term.
That is where the missing `eps_g` crowding-out most plausibly lives. `[inferred]`.

### 2.4 Verdict

**Close to ECB-BASE mechanics: partly.** The host is ECB-MC's `BUSINESS` PAC shape
(`ECBMC…:37`) and the user cost sits in the target as ECB-MC requires. **The one most important gap:**
the target's scale variable is exogenous effective labour supply, not output/capital demand
(ECB-MC: `DE_BU_OITR = DE_BU_Y_ITR × DE_YER × (g+δ)`; production: `ln_QN_nm_cyc`), which costs the
CES `1/(1-α)` amplification of the long-run user-cost elasticity.

---

## 3. Business investment, mining — `dln_ib_m` / `ib_m_hat` ↔ `AU_IB_M` / `AU_IB_M_O`

| leg | production `:2399`,`:2389`,`:2387` | twin `:1917`,`:1920`,`:1923` | verdict |
|---|---|---|---|
| ECM | `b0_ibm = 0.1269` on `(ib_m_hat(-1) − ln_ib_m_cyc(-1))` | `au_ecm_pac_mining = 0.1269` on `(AU_IB_M_O(-1) − log(AU_IB_M(-1)))` | ✔ (the de-drifted companion is a pure ll artefact; DDFORM, pin row 252) |
| own lag | `b1_ibm = 0.0742` | `0.0742` | ✔ |
| commodity SR | `b3_ibm*(dln_pcom/100) = 0.0986` | `au_ib_m_pcom_sr*diff(AU_PCOM_L) = 0.0986` | ✔ (fraction on fraction) |
| cash flow | `theta_ibm_cf*(cf_ibm_gap/100)`, `cf_ibm_gap = (1-s_rent_m)*pcom_level` | `au_ibm_cf_load*AU_CF_IBM_GAP`, `AU_CF_IBM_GAP = (1-au_s_rent_m)*AU_PCOM_L`, `1.9898`/`0.5` | ✔ bit-exact unfold |
| rate | `-sigma_ibm*(i_gap/100)`, **`sigma_ibm = 0`** | absent | ✔ |
| labour anchor | `+ln_Leff_cyc` at unit weight | `+au_ibm_leff*AU_ELS_L`, `au_ibm_leff = 1` | value ✔; **objects built differently** — production accumulates five growth rates (`:2491`), the twin composes three levels (`:2553`). Pin row 61 flags this as unmeasured; still unmeasured. `[inferred]` |
| expectation | 22-term h-vector `:2395` | 4-term h-vector `:1914`, minted from the twin's own AR | SUBST, pin row 63 ✔ |

The `-b0_ibm` slot: production feeds it the **commodity component only**
(`theta_ibm_cf*(1-s_rent_m)*pcom_level(-1)/100`), and its comment at `:2395` explains at length why
feeding it the full target would zero the long-run effect of every driver the companion misses,
above all `ln_Leff_cyc`. The twin's `:1914` reproduces exactly that construction
(`au_ibm_cf_load*(1-au_s_rent_m)*AU_PCOM_L(-1)`) without the `/100`, correctly. ✔ Good port.

**Verdict: close to ECB-BASE mechanics: yes** (it is not an ECB block at all — it is an
AUSPAC/PEER-A quasi-rent block — but it is internally faithful). **One most important gap:** the
`ln_Leff_cyc` ↔ `AU_ELS_L` numerical equivalence has never been measured, and it is 100 % of the
target under a population shock (production's own note, register 1.-45 follow-up (c)).

---

## 4. Dwelling investment — `ln_ih_level` / `ih_hat` ↔ `AU_IH` / `AU_IH_TARGET`

### 4.1 Host

| leg | production `:2186` | twin `:2109` | verdict |
|---|---|---|---|
| ECM | `b0_ih = 0.5397` | `au_ecm_pac_ih = 0.5397` | ✔ |
| lags | `b1_ih = 0.291`, `b2_ih = 0` | `au_ih_pac_L1 = 0.291` | ✔ |
| SR demand | `b3_ih*(yhat_au − yhat_au(-1)) = 0.2179` | `au_ih_ygap_sr*diff(AU_Y_GAP) = 0.2179` | ✔ |
| capital gains | `c_eg*dln_ph(-1) = 0.5481` | `au_ih_ceg*AU_DLN_PH(-1) = 0.5481` | ✔ |
| population | `kappa_ih_pop*dln_pop_bar`, `= 1`, and `dln_pop_bar` has **SS = 0** (`:3333`, `:3843`) | `au_ih_pop*diff(AU_POP_L)`, `= 1`, `AU_POP_L` is a **varexo log level** | ✘ different object: a model state with SS 0 vs an exogenous series carrying its own drift `[stated]` |
| `b_ph_ih` Tobin-q | `b_ph_ih = 0` | absent | ✔ trap 11 |
| extra twin leg | — | `au_ih_dy*diff(log(AU_YER))` | inert, `au_ih_dy = 0` ✔ |

### 4.2 Target — **the twin's uc / hd / ph legs are 3.32× too small** (D2)

**Production** `:2192`, `rho_ih_aux = 0.699`, `a_ih_y = 0.301`:
```
ih_hat = 0.699*ih_hat(-1) + a_ih_y*ln_Leff_cyc(-1) + a_ih_uc*uc_h_gap(-1) + a_ih_hd*hd_gap(-1)
       + a_ih_ph*ph_gap(-1) − a_ih_pnew*((p_IH_level(-1)-p_C_level(-1))/100)      [a_ih_i=a_ih_pi=a_ih_u=0]
```
**Twin** `:2115` — with **no AR at all**:
```
AU_IH_TARGET = AU_IH_O + au_ih_uc*AU_UC_H_GAP + a_ih_hd_w*AU_HD_GAP + au_ih_ph*AU_PH_GAP
AU_IH_O      = au_dwl_tar_const + au_dwl_scale*AU_ELS_L(-1)        [au_dwl_scale = 1]
```

| leg | production coefficient | production **long-run** (÷`1-ρ` = ÷0.301) | twin coefficient | ratio |
|---|---|---|---|---|
| income (`ELS`) | `a_ih_y = 0.301` | `1.0000` | `au_dwl_scale = 1` | **1.00 ✔** |
| user cost | `a_ih_uc = -0.4966` | `-1.6498` | `au_ih_uc = -0.4966` | **0.301 ✘** |
| scarcity | `a_ih_hd = 0.301` | `1.0000` | `a_ih_hd_w = 0.301` | **0.301 ✘** |
| house price | `a_ih_ph = 0.0433904` | `0.1441` | `au_ih_ph = 0.0433904` | **0.301 ✘** |

`[stated]`, and production's own comment states the arithmetic verbatim at `au_pac.mod:2163-2164`:
> `a_ih_y == (1-rho)` exactly, so the forcing term is `ln_Leff_cyc + [uc,hd,ph,pnew legs]/(1-rho_ih_aux)`.
> The old form kept only `ln_Leff_cyc` and dropped that bracket, **which is x1/(1-rho)=3.32 in size**.

The twin applied the `1/(1-ρ)` conversion to the income leg (`dwelling.mod:367` recognises
`rho_ih_aux + a_ih_y = 1` and sets `au_dwl_scale = 1`) and **did not apply it to the other three**
(`dwelling.mod:426`, `:237-238`, `:264`). The block's own annotation reasons carefully about the
`/100` bridge on each and never about the AR-to-level conversion. So the twin's dwelling investment
has production's long-run *income* elasticity and **30.1 %** of production's long-run user-cost,
scarcity and house-price elasticities. Employment (§5) and business investment (§2) got the
equivalent conversion right, so this is a one-block slip, not a convention.

Secondary: because the twin's target has no AR, the response is also **instantaneous** where
production's is smoothed at `ρ = 0.699`. `[stated]`.

Corroborating measurement: five of the six new DEFECTs at `equivalence_pin.txt:258-273` are
`dwelling_investment_pct`; `:151` `eps_g` cert `-0.2105` vs twin `+0.1102`; `:153` `eps_tot_perm`
cert `-0.4769 @Q8` vs twin `+0.0681 @Q200` — in each case production **reallocates away from
housing** on a shock that raises the user cost or the relative return elsewhere and the twin does
not. That is exactly the signature of a 3.3× under-weighted user-cost leg. `[inferred]` on the
causal attribution.

### 4.3 The user-cost / house-price satellites

| object | production | twin | verdict |
|---|---|---|---|
| `uc_h_gap` `:3427` | `(i_lh − ss)/100 − pi_au_gap/100 + tau_prop_gap − c_eg_h*dln_ph(-1)` | `AU_UC_H_GAP` `:2139`, identical, `au_lh_anchor = 1.6674` derived from production's own SS expression | ✔ two `/100` bridges present, third correctly absent |
| `ph_eq` `:3435` | 5 legs, **`beta_phy = beta_phuc = beta_rent_ph = 0`** ⇒ `= −4*uc_trend(-1) − 2*tau_stamp_gap(-1)` | `AU_PH_EQ` `:2130`, exactly those two legs | ✔ PARTIAL is right (trap 11 fails: `p_Qdw_level` absent) |
| `dln_ph` `:3204` | `rho_ph 0.5114`, `alpha_ph_r -0.8253` (`/100`), `lambda_ph 0.184`, `alpha_ph_hd 0.8547`, `alpha_ph_y = 0` | all five ported, `alpha_ph_y = 0` **written out** | ✔ |
| `uc_trend` `:3440` | `rho_uc_tr 0.95` | `0.95` | ✔ |
| `hd_gap` `:2533` | `rho_hd*hd_gap(-1) + (dln_pop_bar − dln_k_dw)` — **both DEVIATIONS, SS = 0** (the `.mod` says so at `:2530`) | `AU_HD_GAP` `:2568` = `au_rho_hd*lag + diff(AU_POP_L − log(AU_KH))` — **both RAW growth rates** | ✘ **base error, D4** |

**D4 in full.** Production's `hd_gap` is built from `dln_pop_bar` (AR(0.5579), SS = 0, `:3333`) and
`dln_k_dw` (`:2525`, a deviation because `dln_ih − g_ih` is 0 at SS), so `hd_gap` has SS = 0 by
construction and its own line says "mean-reverting dwellings-per-capita gap … SS=0". The twin's
`AU_HD_GAP` (`supply.mod:410`, history `dd_twin/data/build_dbase.m:666-673`) accumulates
`diff(AU_POP_L − log(AU_KH))` — the **raw** growth of population per dwelling. `AU_KH` `:2544` grows
at `au_g_ih/100 = 0.0075` on the BGP; population grows at whatever the exogenous `AU_POP_L` path
does (production's own trend constant is `g_pop = 0.35`). The forcing therefore has a non-zero mean
and `AU_HD_GAP`'s implied steady state is `(g_pop − g_ih)/100/(1 − rho_hd) ≈ −0.014`, not 0. This
object then enters (a) an **ECM target** at `0.301` and (b) `AU_DLN_PH` at `0.8547`. `[stated]` for
the construction difference; `[inferred]` for the magnitude and for how much of it `res_AU_HD_GAP`
absorbs under the battery's `res_carry 'hosts'/12`. Neither `supply.mod:395-410` nor the pin (row 87,
"`hd_gap | AU_HD_GAP | PORT | housing-demand gap`") mentions a base.

### 4.4 Verdict

**Close to ECB-BASE mechanics: partly.** The host and the user-cost identity are ECB-MC's
`RESIDENTIAL` block almost exactly (`ECBMC…:277-282`: PAC + lags + user cost + relative house price
in the target). **The one most important gap:** the target's user-cost / scarcity / house-price
legs are the AR-form coefficients used in a non-AR level target, so they are 3.32× under-weighted
(D2) — the single largest coefficient error found in this audit.

---

## 5. Employment — `ln_n_level_nm` / `n_hat` ↔ `AU_N` / `AU_N_TARGET`

| leg | production `:2258`,`:2199` | twin `:2157`,`:2163`,`:2175` | verdict |
|---|---|---|---|
| ECM | `b0_n = 0.5034` | `au_ecm_pac_n = 0.5034` | ✔ |
| lags | `b1_n 0.2391`, `b2_n -0.0048`, `b3_n 0.0201`, `b4_n 0` | `0.2391`, `-0.0048`, `0.0201` (via `AU_DLN_N2`) | ✔ |
| SR demand | `b5_n*(yhat_nm_dem/w_qn_nm) = -0.0231` | `au_n_ygap_sr*AU_YHAT_NM_DEM = -0.03962264` | ✔ exact bridge |
| target AR | `rho_n_aux = 0.743` | `au_n_hat_rho = 0.743` in `AU_N_HAT` | ✔ **AR retained, so the long-run scaling is right** |
| income | `a_n_y*(yhat_nm_dem(-1)/w_qn_nm) = 0.257` | `au_n_hat_y*AU_YHAT_NM(-1) = 0.257` | value ✔; **object substituted** (`AU_YHAT_NM` is the damped market-gap proxy `:2637`, not `yhat_nm_dem/w_qn_nm` `:3156`) |
| population | `a_n_pop*dln_pop_bar(-1) = 1` | `au_n_hat_pop*AU_DPOP_BAR(-1) = 1`, `au_n_dpop_rho = 0.5579 = rho_pop` | ✔ |
| **real wage** | **`a_n_rw*(ln_rw_level(-1)/100) = -0.0159`** | **absent** | ✘ dropped, non-zero. Pin row 91 names it ✔ |
| `a_n_i`, `a_n_pi`, `a_n_u` | all 0 | absent | ✔ |
| level anchor | (none — `n_hat` *is* the target, and `ln_n_level_nm` is de-drifted) | `AU_N_O = au_emp_tar_const + au_emp_scale*AU_NSTAR_L(-1)`, `= 1` | ✔ DDFORM, and structurally **ECB-MC's own** `log(DE_OLNN) = -0.015*G_C_CER + log(DE_T_LNN)` |
| extra twin leg | — | `au_n_dy*diff(log(AU_YER))`, `= 0` | inert ✔ |

Note pin row 91's note is now **stale**: it says the twin "reads the AGGREGATE output gap and
`AU_NSTAR_L` only". The twin's `AU_N_HAT` `:2175` reads `AU_YHAT_NM` and `AU_DPOP_BAR`. Only the
real-wage clause survives.

**Verdict: close to ECB-BASE mechanics: yes.** `AU_N_TARGET = trend employment + a cyclical dent` is
ECB-MC's `DE_OLNN` shape, and the twin arguably reads *more* ECB-MC-like than production's bare
`n_hat`. **The one most important gap:** the real-wage leg `a_n_rw` — which is precisely the leg
ECB-MC keeps (`-0.015*DE_G_C_CER`) — is the only dropped one, and it is the channel by which wage
pressure restrains labour demand.

---

## 6. Exports — `dln_x` / `ln_x_eq` / `x_gap` ↔ `AU_X` / `AU_X_O` / `AU_X_GAP`

| leg | production `:2967`,`:2961`,`:2964` | twin `:2325`,`:2328`,`:2331` | verdict |
|---|---|---|---|
| drift + ECM | `g_x = 0.75`, `b0_x = 0.3749` | `au_g_x/100`, `au_ecm_pac_x = 0.3749`, gap orientation `AU_X_O − log(AU_X)` | ✔ same sign |
| own lag | `b1_x = 0.0979` on the deviation | `au_x_pac_L1` on `(diff(log AU_X(-1)) − au_g_x/100)` | ✔ |
| world output | `b2_x*yhat_us = 0.022` (fraction) | `au_x_us*AU_YHAT_US/100` | ✔ bridge |
| FX | `b3_x*s_gap = 0.1` (fraction) | `au_x_fx*AU_S_GAP/100` | ✔ bridge |
| mining utilisation | `chi_xsup*w_x_res*eta_xm*diff(q_m_gap) = 0.515788` | `au_x_qm_sr*diff(AU_QM_GAP) = 0.515788` | ✔ |
| crowd-out | `-chi_xdd*xdd_absm/(mn_xres_c*w_x)` | `-AU_XDD*au_x_xdd`, `5.4417178` | ✔ exact |
| **farm capacity** | **`+ w_x_ag_val*dln_x_ag_use`, `w_x_ag_val = 0.040509`, live** | **absent** | ✘ **D5 — dropped leg, object present, not disclosed** |

**D5.** `dln_x_ag_use` `:2984` is live (`chi_xagcap = chi_xag = eta_xag = 1`, pin row 178 says so and
pins the row **PORT**), and the twin **has** the object: `AU_X_AG_USE` `:2597`, read by
`AU_Q_NM_DEM_L` `:2607`. Trap 11 therefore does not license dropping it — both objects exist and the
coefficient is non-zero. Pin row 145 discloses only "the IG/k_dw_use/x_res_use/x_ag sub-terms of
**`xdd_absm`**", which is a different equation. `[stated]`.

**The export target.** Production `:2961` is
`(1-w_x_res-w_x_ag)*beta_x*ln_wdr + w_x_res*ln_QN_m + w_x_ag*ln_Q_ag + gamma_x*((pcm_aud_level − pQ_level_nm_cyc)/100)`
— i.e. world demand + mining capacity + farm capacity + a **price-competitiveness LEVEL**.
The twin `:2328` is `au_x_wdr_eff*AU_WDR_L + au_w_x_res*(AU_QNM_CYC+AU_QM_TREND) + gamma_x_w*AU_S_GAP`
with `au_x_wdr_eff = 0.484212 = 1 − w_x_res` (the farm weight folded into world demand — disclosed,
pin row 146) and `au_w_x_res = 0.515788 = w_x_res`. Adding-up is preserved on both sides (`0.384212 +
0.515788 + 0.1 = 1`; `0.484212 + 0.515788 = 1`) ✔.

The substitution `gamma_x_w*AU_S_GAP` for `gamma_x*(pcm_aud_level − pQ_level_nm_cyc)/100` is
disclosed and **numerically consistent** (`0.003928 = gamma_x/100`, and the sign is right:
`AU_S_GAP > 0` is depreciation in the twin, so exports rise ✔). But `AU_S_GAP` is a **stationary
gap**: a permanent relative-price change has **no permanent export level effect** in the twin, where
in production it has one and in ECB-MC it has one (`log(DE_OXTR) = log(DE_WDR) + β*(log XTD − log
CXD) + trend`, `ECBMC…:299`). `[stated]`.

**Verdict: close to ECB-BASE mechanics: partly.** ECM to world demand at unit elasticity is
ECB-MC's `OXTR` exactly. **The one most important gap:** the relative-export-price level in the
target is replaced by a stationary FX gap, so the twin has no permanent competitiveness channel;
the missing farm-capacity leg (D5) is second.

---

## 7. Imports — `dln_m` / `iad` / `ln_m_ne_eq` ↔ `AU_M` / `AU_IAD_L` / `AU_M_O`

The twin folds production's 95/5 non-energy/energy split into one series (disclosed, pin row 148)
and ports the non-energy block's coefficients:

| leg | production `:3016`,`:3008`,`:2993` | twin `:2343`,`:2346`,`:2349` | verdict |
|---|---|---|---|
| ECM | `b0_m_ne = 0.048` | `au_ecm_pac_m = 0.048` | ✔ |
| own lag | `b1_m_ne = 0.0804` | `0.0804` | ✔ |
| absorption in the host | `+ iad` at unit weight | `+ diff(AU_IAD_L) − AU_G_IAD` at unit weight | ✔ |
| absorption in the target | `beta_m_ne*ln_d_iad_ne`, `= 1` | `au_m_abs*AU_IAD_L`, `= 1` | ✔ — and the twin's `AU_IAD_L` is a **weighted level of final demand**, which is ECB-MC's `DE_WER` shape (`ECBMC…:301`) more literally than production's deviation accumulator |
| cyclical | `chi_m_cyc*(yhat_nm_dem(-1)/w_qn_nm) = 0.5` | `chi_m_cyc_w*AU_YHAT_NM_DEM(-1) = 0.857633` | ✔ exact bridge |
| relative import price | `gamma_m_pne*((p_M_ne_level − pQ_level_nm)/100) = -0.8615` | `gamma_m_w*AU_S_GAP = -0.008615` | SUBST, disclosed pin row 149; sign ✔ |

**The absorption weights are an exact unfold and worth recording as a success.** Production's
`iad` `:2993` writes the investment leg as
`w_iad_ne_ib*((dln_ib − g_ib) − w_ib_m*dln_ib_m) + s_iad_ne_ibm*w_ib_m*dln_ib_m`; since
`s_iad_ne_ibm = w_iad_ne_ib = 0.1771722719290163` the two collapse to `w_iad_ne_ib*(dln_ib − g_ib)`,
and with `ln_ib_level = 0.79*nm + 0.21*m` that is `0.1399661*nm + 0.0372062*m` — which is exactly the
twin's `w_iad_ibnm = 0.1399660948` and `w_iad_ibm = 0.0372061771`. ✔ `[stated]`.

**The `q_iad_*` intensities: the pin's defence checks out, with a caveat it does not state.**
Pin row 179 says the within-leg intensities "are a DERIVED residual pinned so the value-weighted
average is exactly 1, so they carry ZERO aggregate elasticity". Verified `[stated]`:
* consumption leg: `q_iad_cnr + s_crent*(q_iad_crent − q_iad_cnr) = 1.251035 + 0.217552*(0.097127 −
  1.251035) = 0.99993`
* export leg: `q_iad_xoth + w_x_res*(q_iad_xres − q_iad_xoth) + w_x_ag_val*(q_iad_xag − q_iad_xoth)
  = 1.410591 − 0.402128 − 0.008468 = 0.99999`

so under a *balanced* expansion the twin's flat weights are exact. **The caveat:** the netting relies
on `dln_k_dw_use`, `dln_x_res_use` and `dln_x_ag_use` moving with their parents. Those are precisely
the **capacity-utilisation** variables, which diverge under a terms-of-trade or supply shock — so the
twin's import index is exact for demand shocks and biased for ToT/supply shocks, and the export leg
is the larger error (`q_iad_xoth = 1.4106`, i.e. exports are 41 % more import-intensive than the
average in production and equally intensive in the twin). `[inferred]` on the size.

**A false cause in the DEFECT pin.** `equivalence_pin.txt:92` reads
> `eps_g | imports_pct | OPEN | imports: cert FALLS (−0.53) on a G boom — production's import content
> excludes government consumption; the twin's absorption basis includes AU_G.`

Production's `iad` `:2993` carries `w_iad_ne_g*(dln_g − g_g)` with `w_iad_ne_g = 0.08331894256909451`
and the twin's `AU_IAD_L` carries `w_iad_g = 0.08331894256909451` — the **identical** weight. Neither
excludes government consumption. `[stated]`: the stated cause is false; the actual candidate is
production's crowding-out (its `eps_g` cuts business investment by −0.704 and dwellings by −0.211),
which the twin does not reproduce.

**Verdict: close to ECB-BASE mechanics: yes.** `AU_M_O = absorption level + relative price` is
ECB-MC's `log(DE_OMTR) = log(DE_WER) + β*(log MEED − log YED)` almost verbatim, and closer to it than
production's deviation-accumulator form. **The one most important gap:** the relative-import-price
level is replaced by the FX gap, so import prices have no permanent volume effect.

---

## 8. Government — `dln_g` / `dln_ig` / targets ↔ `AU_G` / `AU_IG`

| leg | production `:3098`,`:3102` | twin `:2352`,`:2361` | verdict |
|---|---|---|---|
| G drift + AR | `g_g = 0.75`, `rho_g = 0.85` | `au_g_g/100`, `au_g_pac_L1 = 0.85` | ✔ |
| G ECM speed | `b0_g = 0.05` | `au_ecm_pac_g = 0.05` | ✔ |
| G output-gap feedback | `phi_g = 0` | absent, asserted zero (`fiscal.mod:303`) | ✔ |
| **G target timing** | `b0_g*(ln_QN_gc_target(-1) − ln_G(-1))` | `au_ecm_pac_g*(AU_G_O(-1) − log(AU_G(-1)))` with `AU_G_O = … + au_g_share*AU_QN_GC_TARGET(-1)`, `au_g_share = 1` ⇒ **`AU_QN_GC_TARGET(-2)`** | ✘ **D6 — one extra quarter** |
| G target object | `ln_QN_gc_target` `:3096`, `chi_gnmk = 1` | `AU_QN_GC_TARGET` `:2379`, `au_chi_gnmk = 1` | ✔ (pin row 193) |
| IG drift + AR + ECM | `g_g`, `rho_ig = 0.85`, `b_ig = 0.05` | `au_g_g/100`, `au_rho_ig = 0.85`, `au_b_ig = 0.05` | ✔ |
| **IG target timing** | `b_ig*(ln_QN_g_target(-1) − ln_IG(-1))` | `au_b_ig*(AU_QN_G_TARGET(-1) + au_ig_tar_const − log(AU_IG(-1)))` | ✔ **correct** |
| public capital | `dln_k_g` `:2429`, `delta_k_g = 0.01229` | `AU_K_G_G` `:2364`, `au_delta_k_g = 0.01229` | ✔ |

**D6.** `AU_IG` reads its target at `(-1)` and `AU_G` reads its at `(-2)` — inside the same file
(`fiscal.mod:306` vs `fiscal.mod:318`, and `:342`). Production reads both at `(-1)`. `[stated]`; the
block's own annotation covers `phi_g`, the potential-vs-actual repair and the `chi_gnmk` repair, and
never mentions the composite lag. The pin scores the row `PORT` ("ported at P66 to 1e-12", row 154);
the speeds *are* 1e-12, the timing is not.

**D8 — the government-investment leg is live in the twin and NULL in the parity battery.**
`dd_twin/parity/shock_legs.m:56` reads
```
 'govt_investment_pct',            '<NULL>',            []
```
under the comment at `:7` "the twin's fiscal block carries `AU_G` only; no public investment".
That comment is stale: `AU_IG` is a behavioural ECM at `consumption_joint.mod:2361` with
production's `rho_ig`/`b_ig` bit-exact, and it is read by **eight** equations (`:2349`, `:2364`,
`:2376`, `:2406`, `:2607`, `:2634`, `:2685`, `:2688`). The consequence is 10 certified legs never
scored, several of them large — `+1.011710 @Q200` (`eps_pop_bar`), `+0.774787 @Q200`
(`eps_tot_perm`), `+0.642115 @Q14` (`eps_ustar`), `+0.505338 @Q31` (`eps_pibar_au`) —
`equivalence_report.txt:54,133,219,330,418,527,606,718,797`. The same stale sentence is quoted
inside the `UP-fiscal` attribution note in every shock block of the report. `[stated]`. This is the
`§1.-270` failure mode exactly: **a stale justification living in the instrument, where no prose
sweep reaches it.**

**Verdict: close to ECB-BASE mechanics: partly.** ECB-MC treats `DE_GO_COR` and `DE_GO_ITR` as
exogenous, so there is no ECB comparator for the behavioural rule; against production the port is
faithful in coefficients. **The one most important gap:** D8 — a live block with zero measurement.

---

## 9. GDP identity — `ln_Q` / `yhat_au` / `yhat_dom` ↔ `AU_YER` / `AU_Y_GAP` / `AU_YHAT_DOM`

**Two GDP concepts, and they do not contain the same components.** `[stated]`

| | production | twin |
|---|---|---|
| expenditure/VA level | `ln_Q` `:2552` = `w_qn_m*ln_Q_m + w_qn_nm*ln_QN_nm + yhat_nm_dem + w_qn_nmk*ln_Q_nmk + w_qn_dw*ln_Q_dw + iv_gap + w_qn_ag*ln_Q_ag` (bottom-up VA **plus inventories**) | `AU_YER` `:2715` = `AU_HH_COR + AU_IB_M + AU_IB_NM + AU_IH + AU_X − AU_M + AU_G + AU_REST_DEM` (levels sum) |
| contains public GFCF? | yes, via `w_gi*(dln_ig − g_g)` in `yhat_dom` `:3110`, which enters `ln_Q` through `yhat_nm_dem` | **no** — `AU_IG` is absent; `AU_REST_DEM` is a **varexo** (`:1739`) |
| contains inventories? | yes (`iv_gap`, and `iv_ag`/`iv_m` in `yhat_dom`) | **no** in `AU_YER`; only in `AU_YHAT_DOM` `:2634` |
| gap | `yhat_au = ln_Q − ln_QN` `:2275` | `AU_Y_GAP = log(AU_YER) − AU_YSTAR_L` `:2721` |

`AU_YHAT_DOM` `:2634` **is** a faithful term-for-term port of `yhat_dom` `:3110` (all ten legs,
weights `au_w_c 0.55`, `au_w_ib 0.13`, `au_w_ih 0.06`, `au_w_gc 0.2`, `au_w_gi 0.04`, `au_w_x 0.25`,
`au_w_m 0.23`, `au_w_nm_g 0.577098` — all bit-equal to production) ✔. And `AU_YHAT_NM` `:2637` ports
`yhat_nm` `:2278` exactly (`au_rho_ynm = 0.3`, `au_w_ib*au_w_ib_m = 0.13*0.21`) ✔.

So the twin has **two mutually inconsistent output measures**: `AU_YHAT_DOM`/`AU_YHAT_NM` include
public GFCF and inventories; `AU_YER`/`AU_Y_GAP` do not. `AU_Y_GAP` is the one read by consumption's
`b3_c` `:1875`, dwelling's `au_ih_ygap_sr` `:2109`, `AU_TAU_PAYG_GAP` `:1893`, `AU_DLN_PH` `:2133`
and `AU_IV_STOCK`. `[stated]` for the omission; `[inferred]` for how much it moves. The coverage
inventory records `ln_Q,2552,UNADJUDICATED` — production's GDP identity has no adjudicated twin
counterpart at all.

`AU_IB = AU_IB_M + AU_IB_NM` `:2334` vs production's fixed-share log composite
`w_ib_nm*ln_ib_level_nm + w_ib_m*ln_ib_m_cyc` `:2143` is genuinely **better** (pin row 78, DDFORM),
and is ECB-MC's own `DE_ITR = DE_GO_ITR + DE_BU_ITR + DE_HH_IHR` idiom. ✔

**Verdict: close to ECB-BASE mechanics: partly.** ECB-MC closes GDP with a Törnqvist over
**C, G, business-inv, residential-inv, govt-inv, exports, imports and inventories**
(`ECBMC…:65`); the twin's `AU_YER` is missing two of the eight. **The one most important gap:**
public GFCF and inventories are outside the expenditure identity that defines the output gap the
whole demand side reads.

---

## 10. Suspected mistakes in PRODUCTION found while comparing

| # | finding | grade |
|---|---|---|
| P1 | **`au_pac.mod:2489-2490` asserts something the code contradicts.** The comment on `ln_Leff_cyc` reads "Excludes the capital term (alpha*k*) that makes `ln_QN_nm_cyc` capital-inclusive. **`ib_hat` keys off THIS (exogenous) instead of potential**, so capital can't chase its own output contribution". `ib_hat` `:2147` keys off **`ln_QN_nm_cyc`**. Only `ih_hat` `:2192` and `ib_m_hat` `:2389` read `ln_Leff_cyc`. The `var` declaration at `:1961` repeats the false claim. ⓘ The *mechanism* is fine — the capital-inclusive fixed point is what delivers `-sigma_nm/(1-alpha_nm)` — so this is a documentation defect, not a maths one. But it is exactly the class Check E exists for and Check E does not test it (it only tests "feeds nothing live"). | `[stated]` |
| P2 | **`ln_c_level`'s header comment advertises four dead channels.** `:2131` reads "SR consumption PAC: **b_HtM hand-to-mouth**, kappa_c_gn growth-neutrality, **pv_r_lh_gap**, **alpha_c_w wealth**". Compiled: `b_HtM = 0`, `b_HtM_tr = 0`, `b_HtM_pr = 0`, `alpha_c_r = 0` (the `pv_r_lh_gap` loading), `alpha_c_w = 0`. Three of the four named channels are identically zero; `alpha_c_w`'s own assignment line `:4139` says "RETIRED". A reader of the header would model a hand-to-mouth consumer that is not there. | `[stated]` |
| P3 | **`[name='iad_ne']` tags an equation whose LHS is `iad`.** `au_pac.mod:2992-2993`. There is no variable `iad_ne` in the model (`var iad;` at `:113`). The energy twin at `:2995-2996` is correctly `[name='iad_e'] iad_e = …`. The tag is a false name for Appendix B / `check_appendix_b`, and it is not in `documentation/rdp/_inventory/appendix_b_backlog.txt`. | `[stated]` |
| P4 | **An untagged equation hides under a tag.** `au_pac.mod:2279`, `ln_q_nm_real = ln_QN_nm + yhat_nm_dem/w_qn_nm;` sits inside the `[name='yhat_nm']` block at `:2276`. Two equations, one tag. Also absent from the Appendix B backlog. | `[stated]` |
| P5 | **`ln_ih_level` still writes a term its own comment says was zeroed.** `:2186` carries `b_ph_ih*(ph_gap(-1) − (p_IH_level(-1)-p_C_level(-1))/100)` and the comment immediately below says "the RELATIVE-PRICE leg moved to the TARGET … and `b_ph_ih` zeroed". `b_ph_ih = 0` ✔, so the term is dead code that also makes the twin's PARTIAL look worse than it is. | `[stated]` |
| P6 | **The house-price target has no income term, where ECB-MC's is income-driven.** `ph_eq` `:3435` reduces to `−4*uc_trend(-1) − 2*tau_stamp_gap(-1)` because `beta_phy = beta_phuc = beta_rent_ph = 0`. ECB-MC's `log(DE_OS_RPPD) = c + β*(log DE_HH_DIR − log DE_SKHR) + β_u*log(DE_HH_U_IHR)` (`ECBMC…:166`) makes **income per unit of housing stock** the primary driver. AUSPAC's Australian house-price target therefore responds to the real rate and stamp duty and to nothing about household income. Disclosed inside the pin (row 379) as a fact about the values; **not** disclosed as a departure from the family. | `[stated]` for the zeros, `[inferred]` for the significance |
| P7 | **Percent-valued drift constants are added directly into fraction-class growth equations.** `dln_c = (ln_c_level − ln_c_level(-1)) + g_y` `:2353` with `g_y = 0.75`; same for `dln_ib`/`dln_ih`/`dln_n`/`dln_x`/`dln_m`/`dln_g`. This is safe only because **every** reader subtracts the drift again (`dln_c − g_c`, etc.), which I checked holds for `iad`, `iad_e`, `xdd_absm`, `yhat_dom`, `dln_k`, `dln_k_dw`, `dln_k_g`. It is nonetheless a standing 100× trap of exactly the kind CLAUDE.md names, and it has no guard. | `[stated]` |
| P8 | **`phi_g = 0`: government consumption has no automatic stabiliser.** `dln_g` `:3098` writes `phi_g*yhat_au` and `phi_g = 0`, so `G` responds only to its own potential-growth target at `b0_g = 0.05` (half-life ≈ 13.5 quarters). Fine as a modelling choice; it is undisclosed at the equation, and it is what makes production's `eps_g` crowding-out purely a rate/price effect. | `[stated]` |

---

## 11. Ranked list of the ten most consequential defects/gaps

| # | side | defect | grade | proposed one-line fix |
|---|---|---|---|---|
| **D1** | **twin** | **`au_s_pi` is 100× too small.** `financial.m:131` ports `alpha_s_pi = 0.01` **raw** into `AU_S_GAP` `:2043`, but the twin's `AU_S_GAP` is PERCENT where production's `s_gap` is FRACTION — the twin's own `financial.m:494` names the constant (`S_BRIDGE = 100; % LHS fraction -> percent`) and applies it to `au_s_tot` at `:519` and not here. The inflation-differential FX channel is therefore wired and weightless (Check J's class), and it feeds exports (`au_x_fx`, `gamma_x_w`) and imports (`gamma_m_w`). | `[stated]` | Set `au_s_pi = pprod('alpha_s_pi') * S_BRIDGE` (= 1.00) in `financial.m:131`; correct the "Both PERCENT, so NO bridge" claim at `financial.mod:334`, which reasons about the regressors and not the LHS. |
| **D2** | **twin** | **Dwelling target's user-cost / scarcity / house-price legs are 3.32× under-weighted.** `AU_IH_TARGET` `:2115` is a **non-AR level target** carrying production's **AR-form** coefficients `a_ih_uc/a_ih_hd/a_ih_ph`; the income leg got the `1/(1-rho_ih_aux)` conversion (`au_dwl_scale = 1`) and these three did not. `au_pac.mod:2164` states the factor verbatim ("x1/(1-rho)=3.32"). Five of the six new DEFECTs in `equivalence_pin.txt:258-273` are `dwelling_investment_pct`. | `[stated]` | In `dwelling.mod`, divide all three by `(1 - au_ih_hat_rho)`: `au_ih_uc = -1.6498`, `a_ih_hd_w = 1.0000`, `au_ih_ph = 0.1441`; add the assert `au_ih_uc*(1-rho) == a_ih_uc` that `au_dwl_scale` already has. |
| **D3** | **twin** | **`beta_ct = 0` breaks the consumption target's adding-up restriction.** Production's four propensities sum to exactly 1.0 (`0.513484+0.273476+0.093708+0.119332`); the twin's sum to `0.726524`, so 27.3 % of permanent income carries no propensity. This is also ECB-MC's own target restriction (`ECBMC…:97`). Disclosed as a measured refusal (fiscal loop, G24) but not as a broken restriction. | `[stated]` | Re-try `beta_ct` on the post-STEP-G structure (G24 is already OPEN for this); if it still fails, **re-normalise the other three to sum to 1** rather than shipping a 0.727 total, and say so. |
| **D4** | **twin** | **`AU_HD_GAP` enters an ECM target on the wrong base.** `supply.mod:410` / `:2568` accumulates `diff(AU_POP_L − log(AU_KH))` — **raw** growth rates — where production's `hd_gap` `:2533` accumulates two **deviations** and is `SS = 0` by construction (its own comment at `:2530` says so). Implied twin SS ≈ `(g_pop − g_ih)/100/(1−rho_hd) ≈ −0.014`, feeding `AU_IH_TARGET` at `0.301` and `AU_DLN_PH` at `0.8547`. The `§1.-259` lesson ("set membership is not commensurability") in a new costume, and here the consumer reads the level. | `[stated]` construction / `[inferred]` magnitude | De-drift both halves before differencing (subtract population trend growth and `au_g_ih/100`, or one combined constant — the twin has no `au_g_pop`, so it must be declared); assert `SS = 0` in `supply.m`. |
| **D5** | **twin** | **The parity battery scores `govt_investment_pct` as NULL in all ten shocks while `AU_IG` is live.** `shock_legs.m:56` + the stale comment at `:7` ("the twin's fiscal block carries `AU_G` only; no public investment"). `AU_IG` `:2361` is a ported ECM read by eight equations; the unscored certified legs reach `+1.0117 @Q200`. | `[stated]` | Point the leg at `AU_IG` in `shock_legs.m:56`, delete the stale comment there and in the `UP-fiscal` attribution note, and re-run the equivalence battery. |
| **D6** | **twin** | **Business investment's long-run user-cost elasticity is ≈77 % of production's.** `AU_IB_NM_TARGET` `:2019` uses exogenous `AU_ELS_L` where `ib_hat` `:2147` uses capital-inclusive `ln_QN_nm_cyc`, so the CES fixed point that turns `-sigma_nm = -0.5366` into `-sigma_nm/(1-alpha_nm) = -0.8255` never closes. Matches `equivalence_pin.txt:150` ("the twin has no crowding-out"). | `[stated]` mechanism / `[inferred]` blend | Either read `AU_YSTAR_L`-based non-mining potential in `AU_IB_NM_O`, or re-scale `sigma_nm_w` by `1/(1-alpha_nm)` and disclose it as the reduced-form equivalent. |
| **D7** | **twin** | **`AU_G` reads its ECM target one quarter too late.** `AU_G_O` `:2355` already lags `AU_QN_GC_TARGET(-1)` and the host `:2352` reads `AU_G_O(-1)` ⇒ net `(-2)`; production `:3098` reads `ln_QN_gc_target(-1)`. `AU_IG` `:2361` gets it right in the same file, which is the tell. | `[stated]` | Drop the `(-1)` inside `fiscal.mod:318` (`au_g_share*AU_QN_GC_TARGET`), leaving the host's `(-1)` to supply production's single lag. |
| **D8** | **twin** | **The GDP identity omits public GFCF and inventories.** `AU_YER` `:2715` sums seven components and puts `AU_IG` + inventories into the exogenous `AU_REST_DEM` `:1739`, while `AU_YHAT_DOM` `:2634` includes both — two inconsistent output measures, and `AU_Y_GAP` (the one consumption, dwellings, `tau_PAYG` and house prices read) is built from the narrower one. ECB-MC's closure Törnqvist has all eight (`ECBMC…:65`). Production's `ln_Q` `:2552` is `UNADJUDICATED` in the coverage inventory. | `[stated]` | Add `+ AU_IG + AU_IV_*` to `AU_YER`/`AU_ABS` (netting them out of `AU_REST_DEM`) and adjudicate `ln_Q ↔ AU_YER` in the coverage pin. |
| **D9** | **twin** | **Three PAC blocks run an expectation production retired.** `AU_IB_NM`, `AU_IH`, `AU_N` use frozen h-vectors where production's REGIME=0 runs the analytic `kappa_pac_ib/ih/n` forms — objects production replaced *because* the h-vectors were wrong-signed (`ih`, `au_pac.mod:2168-2171`) or 1.9× too large and 7 quarters late (`n_nm`, `:2236-2246`). Disclosed as a coverage reason (pin rows 75/86/92), never as an economic risk; Check B scores the twin against production's **dormant** records. | `[stated]` structure / `[inferred]` IRF cost | Add a `kappa`-form arm for these three (Dynare's `pac_model` growth-neutrality plus a hand-written `kappa*(forcing − target(-1))` term, exactly as production writes it) and score it against REGIME=0, not against the frozen literal. |
| **D10** | **twin** | **`dln_x`'s farm-capacity leg `w_x_ag_val*dln_x_ag_use` (0.040509, live) is dropped with the object present.** `AU_X` `:2325` vs `au_pac.mod:2967`; the twin **has** `AU_X_AG_USE` `:2597` (pin row 178 pins it `PORT`) and reads it in `AU_Q_NM_DEM_L` `:2607`, so trap 11 does not license the drop, and pin row 145 discloses only the `xdd_absm` sub-terms — a different equation. | `[stated]` | Add `+ au_x_ag_val*AU_X_AG_USE` to `exports.mod`'s host at `w_x_ag_val = 0.040509`; amend pin row 145. |

**Honourable mentions (would be 11–14).** (a) production **P1** — `au_pac.mod:2489`'s false claim
about `ib_hat`, which is what makes D6 hard to see; (b) production **P2** — `ln_c_level`'s header
advertising three identically-zero channels; (c) the twin's undisclosed one-quarter advance on
`AU_IB_NM_TARGET` and `AU_IH_TARGET` gap legs (§0.2 — the pin discloses it only for consumption);
(d) the false cause in `equivalence_pin.txt:92` (production's import content does **not** exclude
government consumption — `w_iad_ne_g = w_iad_g = 0.0833189…` on both sides).

---

## 12. Block verdict summary

| block | close to ECB-BASE/ECB-MC mechanics? | the one most important gap |
|---|---|---|
| Consumption | **yes** | `beta_ct = 0` breaks the unit-sum propensity restriction the target shape exists for (D3) |
| Business inv, non-mining | **partly** | the target's scale variable is exogenous labour supply, not output/capital demand ⇒ 77 % of the LR user-cost elasticity (D6) |
| Business inv, mining | **yes** (own-family block) | `ln_Leff_cyc ↔ AU_ELS_L` numerical equivalence never measured |
| Dwelling investment | **partly** | the target's uc/hd/ph legs are AR coefficients in a non-AR target ⇒ 3.32× under-weighted (D2) |
| Employment | **yes** | the real-wage leg `a_n_rw` — the leg ECB-MC keeps — is the only dropped one |
| Exports | **partly** | the competitiveness LEVEL is replaced by a stationary FX gap ⇒ no permanent price channel |
| Imports | **yes** | same FX-gap substitution on the relative import price |
| Government | **partly** | live `AU_IG` with zero measurement (D5); plus the extra target lag (D7) |
| GDP identity | **partly** | public GFCF and inventories are outside the identity that defines the output gap (D8) |
