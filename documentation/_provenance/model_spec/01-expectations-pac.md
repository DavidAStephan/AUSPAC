# Expectations, E-SAT belief VAR and PAC framework

> Provenance spec for the ground-up paper rewrite. Every value is transcribed from
> `dynare/au_pac.mod` or a `data/pac_blocks/results_*.txt` with a file:line cite.
> Verified against the LIVE file on 2026-06-28 (HEAD = 9b62a53).

## Purpose and role in the model

This block is the model's **expectation engine**. Behavioural decisions (consumption,
the two investment blocks, employment, the VA-price, the wage Phillips curve, the
exchange rate and the long-rate term structure) all depend on **forward-looking
present values** of macro gaps. The block supplies those expectations through two
devices:

1. **Five present-value (PV) objects** — `pv_yh` (permanent-income PV → consumption
   target), `pv_u_gap` (unemployment PV → wage Phillips), `pv_i` (short-rate PV → 10y
   yield), `pv_i_uip` (forward-UIP PV → exchange rate), `pv_r_lh_gap` (real
   lending-rate PV → consumption/housing). Each is a recursive constraint in the
   structural identity layer.

2. **Five PAC h-vectors** (`h_pac_c`, `h_pac_ih`, `h_pac_pQ_nm`, `h_pac_ib_nm`,
   `h_pac_n_nm` — plus the mining `h_pac_ib_m`) — frozen closed-form expansions of
   `pac_expectation()` as linear combinations of lagged states, feeding the
   error-correction hosts.

Both devices read from an **insulated belief VAR** (shadow states `b_*`) under the
production regime, so the agents' forecasts are GE-decoupled. A single compile-time
switch `-DREGIME=N` (`au_pac.mod:9-42`) toggles each PV object between its **backward
VAR branch** (`PVMODE_*==0`) and a **forward-looking model-consistent jumper**
(`PVMODE_*==1`). The production model is **REGIME=0 (pure VAR)**.

## Variables (name | meaning | units class)

PV objects and core expectation states:

| Variable | Meaning | Units class |
|----------|---------|-------------|
| `pv_yh` | Forward PV of the disposable-income (yh) ratio gap → `dln_c_star_bar` | fraction-x100 (gap, SS=0) |
| `pv_u_gap` | Forward PV of the unemployment gap → wage Phillips slack | percent (pp, SS=0) |
| `pv_i` | Forward PV of the short rate → 10y yield `i_10y` | percent (level, SS=`i_ss`) |
| `pv_i_uip` | Forward PV of the AU−US policy-rate DIFFERENTIAL → `s_gap` | percent (gap, SS=0) |
| `pv_r_lh_gap` | Forward PV of the real lending-rate gap → consumption/housing | percent (gap, SS=0) |
| `pv_c_aux`,`pv_ib_aux`,`pv_rKB_aux`,`pv_ih_aux` | Auxiliary AR(1) PV-helper states (consumption/inv/user-cost) | fraction-x100 |
| `pac_expectation_pac_c` etc. | PAC forward-sum term in each ECM host | fraction (Δ-of-target scale) |
| `u_gap` | Live unemployment gap = −`ln_n_level` + `phi_lfp·lfp_gap` | percent (pp) |
| `yh_ratio_hat`, `c_hat`, `piQ_hat` | Realized (live) target-projection aux states | fraction-x100 |

Insulated belief VAR shadow states (`au_pac.mod:1623-1626`, exist when any PV uses VAR):

| Variable | Meaning | Units class |
|----------|---------|-------------|
| `b_yhat_nm` | Belief non-mining-market output gap | fraction-x100 |
| `b_q_m_gap` | Belief mining utilisation gap | fraction-x100 |
| `b_yhat_nmk_gap` | Belief non-market (public) gap | fraction-x100 |
| `b_yhat_dw_gap` | Belief dwellings gap | fraction-x100 |
| `b_i_gap`, `b_i_gap_lag` | Belief policy-rate gap (+ its lag, AR(2) slot, inert) | percent (pp) |
| `b_pi_au_gap` | Belief AU inflation gap | percent (pp) |
| `b_u_gap` | Belief unemployment gap | percent (pp) |
| `b_yhat_us` | Belief US output gap | fraction-x100 |

## Equations (live transcription → LaTeX → plain-English)

### Regime / PVMODE switch (`au_pac.mod:9-42`)

```
@#ifndef REGIME
@#define REGIME = 0
@#endif
@#if REGIME == 0      // VAR: all PVMODE_* = 0 (purely backward)
@#elseif REGIME == 1  // MCE: all PVMODE_* = 1 (forward jumpers)
@#else                // 2 = HYBRID: PVMODE_i=iuip=rlh=1 (financial forward), yh=ugap=0
@#endif
```

Compile-time macro selecting, per PV object, the VAR branch (mode 0) vs the
forward-jumper branch (mode 1). Production = REGIME 0. HYBRID makes only the three
financial PVs forward; full-MCE makes all five forward.

---

### `pv_yh` — permanent-income PV (`au_pac.mod:2537-2542`)

**VAR branch (`PVMODE_yh==0`, production):**
```
pv_yh = +0.107360666230*b_yhat_nm(-1) +0.017164617876*b_q_m_gap(-1)
        +0.013378041124*b_yhat_nmk_gap(-1) +0.052353497183*b_yhat_dw_gap(-1)
        -0.034333104484*b_i_gap(-1) -0.004215495544*b_pi_au_gap(-1)
        -0.048972053054*b_u_gap(-1) +0.104623675454*b_yhat_us(-1)
        -0.000012482247*(piQ(-1)-pi_ss_au) +0.000021340896*(pi_m(-1)-pi_ss_au)
        -0.000189111551*dln_pcom(-1) +0.399141630901*yh_ratio_hat(-1);
```
**Forward branch (`PVMODE_yh==1`):**
```
pv_yh = (1 - beta_c) * yh_ratio_hat + beta_c * pv_yh(+1);
```

$$pv^{yh}_t = \mathbf{h}^{yh\prime}\,b_{t-1} + 0.3991\,\widehat{yh}_{t-1}
\quad\text{(VAR)};\qquad
pv^{yh}_t = (1-\beta_c)\,\widehat{yh}_t + \beta_c\,pv^{yh}_{t+1}\quad\text{(forward)}$$

Forward discounted average of the disposable-income ratio gap. In production it is a
frozen literal projection on the insulated belief states; in forward regimes a
geometric jumper at $\beta_c=0.95$. Feeds the consumption-target growth
`dln_c_star_bar` (and housing `dln_ih_star_bar`) as $\kappa_{inc}\,\Delta pv^{yh}$.

---

### `pv_u_gap` — unemployment PV (`au_pac.mod:2458-2463`)

**VAR branch (production):**
```
pv_u_gap = -0.035587744665*b_yhat_nm(-1) -0.005599342332*b_q_m_gap(-1)
           -0.004188027051*b_yhat_nmk_gap(-1) -0.022494694967*b_yhat_dw_gap(-1)
           +0.013532719385*b_i_gap(-1) +0.002304443830*b_pi_au_gap(-1)
           +0.119603291517*b_u_gap(-1) -0.039709873019*b_yhat_us(-1)
           +0.000008113850*(piQ(-1)-pi_ss_au) -0.000012137654*(pi_m(-1)-pi_ss_au)
           +0.000108613399*dln_pcom(-1);
```
**Forward branch:**
```
pv_u_gap = (1 - beta_w) * u_gap + beta_w * pv_u_gap(+1);
```

$$pv^{u}_t = \mathbf{h}^{u\prime}\,b_{t-1}\ \text{(VAR)};\qquad
pv^{u}_t = (1-\beta_w)\,u^{gap}_t + \beta_w\,pv^{u}_{t+1}\ \text{(forward)}$$

Forward discounted average of the unemployment gap ($\beta_w=0.98$). Enters the wage
Phillips curve `pi_w` as the slack term $-\kappa_w\,pv^{u}$. The live `u_gap` itself
is $-\,$`ln_n_level` $+\phi_{lfp}\,$`lfp_gap` (`au_pac.mod:2456`).

---

### `pv_i` — short-rate PV / term structure (`au_pac.mod:2583-2593`)

**VAR branch (production):**
```
pv_i = ... [8 b_* loadings] ... +1.000000000000*ibar(-1) + [piQ/pi_m/dln_pcom legs];
```
**Forward branch:**
```
pv_i = (1 - kappa_10) * i_au + kappa_10 * pv_i(+1);
```
**Used by:** `i_10y = pv_i + tp + cp_gap + eps_10y;` (`au_pac.mod:2593`).

$$pv^{i}_t = (1-\kappa_{10})\,i^{au}_t + \kappa_{10}\,pv^{i}_{t+1};\qquad
i^{10y}_t = pv^{i}_t + tp_t + cp^{gap}_t + \varepsilon^{10y}_t$$

Forward average short rate ($\kappa_{10}=0.97$ ⇒ ~10y duration), plus term premium
`tp` and sovereign premium `cp_gap`. The VAR branch carries a **1:1 `ibar(-1)`
pass-through** so the level is SS-exact (`pv_i → i_ss`).

---

### `pv_i_uip` — forward-UIP PV (`au_pac.mod:2620-2625`)

**VAR branch (production):**
```
pv_i_uip = -0.080000000000*(i_us-ibar_us) + [8 b_* loadings]
           -0.060167279357*pi_us_gap(-1) + [piQ/pi_m/dln_pcom legs];
```
**Forward branch:**
```
pv_i_uip = (1 - beta_uip) * ((i_au - ibar) - (i_us - ibar_us)) + beta_uip * pv_i_uip(+1);
```
**Used by:** `s_gap` (`au_pac.mod:2627-2632`).

$$pv^{iuip}_t = (1-\beta_{uip})\big[(i^{au}_t-\bar i_t)-(i^{us}_t-\bar i^{us}_t)\big]
 + \beta_{uip}\,pv^{iuip}_{t+1}$$

Forward discounted average of the AU−US policy-rate **differential** ($\beta_{uip}=0.92$).
Drives the exchange-rate gap via $-\alpha_{s,uip}\,pv^{iuip}$. The VAR-branch literal
also carries a small contemporaneous $-0.08(i^{us}-\bar i^{us})$ and a `pi_us_gap`
leg — the only PV object with explicit foreign-rate content.

---

### `pv_r_lh_gap` — real lending-rate PV (`au_pac.mod:2544-2549`)

**VAR branch (production):** 8 `b_*` loadings + piQ/pi_m/dln_pcom legs.
**Forward branch:**
```
pv_r_lh_gap = (1 - beta_c) * (i_lh - pi_c
              - (i_ss + (1 - omega_lh)*tp_ss + spread_lh - pi_ss_au))
              + beta_c * pv_r_lh_gap(+1);
```

$$pv^{rlh}_t = (1-\beta_c)\,\big(r^{lh}_t - \bar r^{lh}\big) + \beta_c\,pv^{rlh}_{t+1},\quad
r^{lh}_t = i^{lh}_t - \pi^{c}_t$$

Forward PV of the real mortgage-rate gap (ex-ante real lending rate minus its SS).
Enters consumption (`ln_c_level`, loaded by `alpha_c_r`, currently 0) and the
permanent-income/housing channels. Discount = $\beta_c=0.95$.

---

### Auxiliary PV-helper states (`au_pac.mod:2441-2451`)

```
pv_c_aux  = rho_c_aux*pv_c_aux(-1) + a_c_y*yhat_au(-1) + a_c_i*i_gap(-1)
            + a_c_pi*pi_au_gap(-1) + a_c_u*u_gap(-1);
pv_ib_aux = rho_ib_aux*pv_ib_aux(-1) + a_ib_y*yhat_au(-1) + a_ib_pi*pi_au_gap(-1)
            + a_ib_u*u_gap(-1);
pv_ih_aux = rho_ih_aux*pv_ih_aux(-1) + a_ih_y*yhat_au(-1) + a_ih_i*i_gap(-1)
            + a_ih_pi*pi_au_gap(-1) + a_ih_u*u_gap(-1);
```
AR(1) forecasting helpers used to compute the PAC growth-neutral gains
$\kappa_{pac}$ (e.g. `kappa_pac_ib`/`kappa_pac_ih`, `au_pac.mod:3781-3782`).

---

### Insulated belief VAR (`au_pac.mod:1744-1773`, compiled when any PV is VAR)

```
b_yhat_nm = lambda_q*b_yhat_nm(-1) - sigma_q*(b_i_gap(-1) - b_pi_au_gap(-1))
            + delta*b_yhat_us(-1) + eps_q;
b_q_m_gap = rho_qm*b_q_m_gap(-1) + psi_qm*dln_pcom(-1) + psi_qm_wd*b_yhat_us(-1) + eps_q_m;
b_yhat_nmk_gap = rho_nmk*b_yhat_nmk_gap(-1) + beta_nmk_xed*b_yhat_us(-1) + beta_nmk_c*b_yhat_nm(-1);
b_yhat_dw_gap = rho_dw*b_yhat_dw_gap(-1) + eps_q_dw;
b_i_gap = a1_i*b_i_gap(-1) + a2_i*b_i_gap_lag(-1) + alpha_i*b_pi_au_gap(-1)
          - beta_u_belief*b_u_gap(-1) + eps_i;          // Fix-C monotone AR(0.85), Taylor on U-gap
b_i_gap_lag = b_i_gap(-1);
b_pi_au_gap = lambda_pi_belief*b_pi_au_gap(-1)
            + kappa_pi_belief*(w_qn_m*b_q_m_gap(-1) + w_qn_nm*b_yhat_nm(-1)
                               + w_qn_nmk*b_yhat_nmk_gap(-1) + w_qn_dw*b_yhat_dw_gap(-1))
            + alpha_pc_belief*(piQ(-1)-pibar_au(-1)) + beta_pc_m_belief*(pi_m(-1)-pibar_au(-1))
            + gamma_oil_belief*dln_pcom(-1) + eps_pi;     // FROZEN belief-Phillips vintage
b_u_gap = rho_u_gap*b_u_gap(-1) + okun_coeff*(w_qn_m*b_q_m_gap(-1) + ... );  // Okun on combination
b_yhat_us = lambda_q_us*b_yhat_us(-1) + eps_q_us;
```

Self-contained companion that the VAR-branch PVs read **instead of the live gaps**.
This one-way coupling (live GE never feeds `b_*`) breaks the
`i_gap → pv → s_gap → trade → yhat → Taylor → i_gap` resonance that blows up the
un-insulated pure-VAR. The belief policy-rate row is a **monotone AR(1) at
$\rho=0.85$** (Fix-C; was the $\lambda_i^{belief}=0.1$ detune) and responds to the
**unemployment gap** (B1 swap). The belief Phillips uses a FROZEN vintage of
coefficients (`*_belief`), matching the h-vector minting vintage, distinct from the
live CPI block.

---

### PAC h-vector expansion — consumption example (`au_pac.mod:1788-1797`)

**VAR branch (production):**
```
pac_expectation_pac_c = h_pac_c_constant + h_pac_c_var_yhat_nm_lag_1*yhat_nm(-1)
   + h_pac_c_var_q_m_gap_lag_1*q_m_gap(-1) + ... (23 lagged-state loadings) ...
   + h_pac_c_var_c_hat_lag_1*c_hat(-1);
```
**MCE branch (`REGIME==1`):**
```
pac_expectation_pac_c = -(b0_c - 1)*beta_pac*pac_expectation_pac_c(+1)
                        + b0_c*(c_hat - c_hat(-1));
```

$$\text{pac}^{c}_t = h^{c}_0 + \sum_k h^{c}_k\,X_{k,t-1}\ \text{(VAR)};\qquad
\text{pac}^{c}_t = (1-b_{0c})\beta_{pac}\,\text{pac}^{c}_{t+1} + b_{0c}\Delta\hat c_t\ \text{(MCE m=1)}$$

The PAC forward-sum term feeding the consumption ECM host
`diff(ln_c_level)` (`au_pac.mod:1799-1803`). In VAR mode it is a frozen literal
projection in 23 lagged states; in MCE mode a **hand-rolled m=1 forward recursion**
(NOT a native `pac_expectation()` — the contemporaneous `dln_y_star` trend target is
architecturally blocked for native trend-component PAC; see the native-PAC stale
note). The same pattern repeats for `pac_ih`, `pac_pQ_nm`, `pac_ib_nm`, `pac_n_nm`,
`pac_ib_m`. Two clones (`pac_ib_nm`, `pac_ih`) use the FR-BDF growth-neutral
$\kappa_{pac}(X-\text{target})$ form on the VAR side instead of a frozen literal
(`au_pac.mod:1840`, `:1900`).

The PAC microfoundation (cost-min over target deviations + $m$ differences) gives
$\chi$, the smallest stable root of the depth-$m$ characteristic polynomial; the
forward sum $\sum d_i\,\Delta y^*_{t+i}$ with $d_i = \tfrac{c_y}{c_y+c_\Delta}\chi^i$
normalises so the **PV-of-$\Delta$target coefficient = +1** (Lemoine et al. 2019 /
wp1044 §3.2). Under VAR expectations the sum collapses to $h_0 Z_{t-1}$.

## Parameters (name | value | role | status | source)

PV-object discount / persistence:

| Name | Value | Role | Status | Source |
|------|-------|------|--------|--------|
| `beta_c` | 0.95 | Discount in `pv_yh`, `pv_r_lh_gap` (consumption family) | CALIBRATED (subjective discount, unidentified) | au_pac.mod:1161 |
| `beta_w` | 0.98 | Discount in `pv_u_gap` (wage-Phillips PV) | CALIBRATED | au_pac.mod:1158 |
| `kappa_10` | 0.97 | Discount in `pv_i` (≈10y duration) | CALIBRATED (term-structure horizon) | au_pac.mod:1185 |
| `beta_uip` | 0.92 | Discount in `pv_i_uip` (forward UIP) | CALIBRATED | au_pac.mod:1207 |
| `beta_pac` | 0.98 | PAC subjective discount in all MCE forward-PAC recursions | CALIBRATED (= PAC β) | au_pac.mod:1511 |
| `kappa_w` | 24.5 | Wage-Phillips slack slope on `pv_u_gap` | ESTIMATED on slope-on-PV, then re-disciplined under Fix-C | au_pac.mod:1138; estimate_wage_phillips_pv.m |
| `kappa_inc` | 1.0 | Unit MPC out of permanent income (Δ`pv_yh`) | IMPOSED-theory-target (FR-BDF unit elast) | au_pac.mod:1160 |
| `alpha_c_r` | 0 | Direct real-rate Euler channel (on `pv_r_lh_gap` in `ln_c`) | RETIRED (ECB consumption has no direct real-rate term) | au_pac.mod:1162 |
| `tp_ss` | 0.3 | Term-premium SS (used in real-lending-rate SS) | CALIBRATED | au_pac.mod:1186 |
| `omega_lh` | 0.8829 | Cash-rate share of the mortgage anchor | ESTIMATED | au_pac.mod:1476 |
| `spread_lh` | 0.6851 | Mortgage margin over the blended anchor (%/q) | ESTIMATED | au_pac.mod:1481 |

Belief VAR — policy/Taylor rows (dual `lambda_i`):

| Name | Value | Role | Status | Source |
|------|-------|------|--------|--------|
| `lambda_i` | 0.9576 | **Live** policy-rule rate persistence | ESTIMATED (RBA rule) | au_pac.mod:1080 |
| `a1_i` | 0.85 | **Belief** rate persistence (Fix-C monotone AR(1)) | CALIBRATED (peer-consistent, ρ<1) | au_pac.mod:1081 |
| `a2_i` | 0.0 | Belief AR(2) 2nd-lag (inert; reversal kills long rate) | CALIBRATED-off | au_pac.mod:1082 |
| `lambda_i_belief` | 0.1 | UNUSED (superseded by `a1_i`; kept for compat) | RETIRED | au_pac.mod:1085 |
| `alpha_i` | 0.3001 | Belief Taylor inflation response | ESTIMATED (≈MH 0.279) | au_pac.mod:1093 |
| `beta_u_belief` | 0.769 | Belief Taylor U-gap response (Okun-equiv of `beta_i_belief`) | CALIBRATED (impact-matched) | au_pac.mod:1084 |
| `beta_i_belief` | 0.10 | Legacy belief Taylor output response (now unused) | RETIRED | au_pac.mod:1083 |
| `beta_u` | 0.644 | **Live** Taylor U-gap response | CALIBRATED (Okun-equiv of `beta_i`) | au_pac.mod:1100 |

Belief VAR — IS / Phillips / Okun / sector rows:

| Name | Value | Role | Status | Source |
|------|-------|------|--------|--------|
| `lambda_q` | 0.6959 | Belief non-mining-gap persistence | ESTIMATED (OLS; MH 0.448) | au_pac.mod:1076 |
| `sigma_q` | 0.0648 | Real-rate IS slope (×100 cross-class) | ESTIMATED | au_pac.mod:1077 |
| `delta` | 0.1989 | AU−US demand spillover | ESTIMATED | au_pac.mod:1075 |
| `lambda_q_us` | 0.8057 | Belief US-gap persistence | ESTIMATED | au_pac.mod:1101 |
| `rho_qm` | 0.6352 | Mining utilisation-gap AR | ESTIMATED | au_pac.mod:1319 |
| `psi_qm` | 0.0 | Mining gap response to commodity PRICE | CALIBRATED-off (supply-constrained) | au_pac.mod:1321 |
| `psi_qm_wd` | 0.1987 | Mining world-demand rationing leg | ESTIMATED | au_pac.mod:1320 |
| `rho_nmk` | 0.2134 | Non-market gap AR (demand-driven, Q4 2026) | ESTIMATED | au_pac.mod:1383 |
| `rho_dw` | 0.945 | Dwellings gap AR (slow) | ESTIMATED | au_pac.mod:1380 |
| `beta_nmk_xed` | 0.08 | Non-market intl-education (US-gap) leg | CALIBRATED | au_pac.mod:1393 |
| `beta_nmk_c` | 0.12 | Non-market market-demand (non-mining) leg | CALIBRATED | au_pac.mod:1396 |
| `lambda_pi_belief` | 0.2588 | Belief CPI persistence (frozen vintage) | FROZEN (≈MH 0.263) | au_pac.mod:1088 |
| `kappa_pi_belief` | −0.0336 | Belief Phillips slope (frozen; wrong-signed kept) | FROZEN | au_pac.mod:1089 |
| `alpha_pc_belief` | 0.0006 | Belief contemp VA→CPI | FROZEN | au_pac.mod:1090 |
| `beta_pc_m_belief` | −0.0042 | Belief import→CPI pass-through | FROZEN | au_pac.mod:1091 |
| `gamma_oil_belief` | 0.03 | Belief direct-petrol term (≠ live `gamma_oil`=0) | FROZEN | au_pac.mod:1092 |
| `rho_u_gap` | 0.946 | Belief unemployment-gap AR | ESTIMATED | au_pac.mod:1157 |
| `okun_coeff` | −0.13 | Belief Okun's-law gap→u | ESTIMATED | au_pac.mod:1139 |
| `w_qn_m / nm / nmk / dw` | 0.118 / 0.583 / 0.1849 / 0.0928 | GVA weights for the aggregate-gap combination | CALIBRATED (I-O shares) | au_pac.mod:1314-1317 |

FX legs on `s_gap` (driven by `pv_i_uip`):

| Name | Value | Role | Status | Source |
|------|-------|------|--------|--------|
| `rho_s` | 0.775 | FX-gap persistence (VAR branch only) | ESTIMATED | au_pac.mod:1203 |
| `alpha_s_uip` | 0.0185 | UIP/rate-differential FX strength | CALIBRATED (Fix-C re-scaled from 0.075) | au_pac.mod:1205 |
| `alpha_s_pi` | 0.05 | Relative-inflation (PPP) loading | CALIBRATED | au_pac.mod:1206 |
| `beta_s_tot` | 0.0003 | Transitory commodity→FX | CALIBRATED (moment-conditioned) | au_pac.mod:1210 |
| `alpha_s_rlong` | 0.02 | Real long-rate UIP leg | CALIBRATED | au_pac.mod:1156 |
| `alpha_s_nfa` | 0.002 | NFA→competitiveness stabiliser | CALIBRATED | au_pac.mod:1220 |

PAC h-vector loadings: see `au_pac.mod:938-1071` (`h_pac_c`, `h_pac_ih`,
`h_pac_pQ_nm`, `h_pac_ib_nm`, `h_pac_ib_m`, `h_pac_n_nm` constants + per-state
loadings). These are **machine-generated** by the belief-VAR regen pipeline (frozen
policy-function literals); not hand-set, not separately estimated. Example:
`h_pac_c_var_c_hat_lag_1 = 0.0392553` (au_pac.mod:943).

## Shocks (name | what it perturbs | std)

The belief VAR rows carry their own innovations, which are the **same** shock names
as the live rows (the belief states are driven by the model's structural shocks,
keeping belief consistency):

| Shock | Perturbs | Std |
|-------|----------|-----|
| `eps_q` | Belief non-mining IS (`b_yhat_nm`) | shared with live — see shocks block |
| `eps_q_m` | Belief mining utilisation (`b_q_m_gap`) | — |
| `eps_q_dw` | Belief dwellings gap (`b_yhat_dw_gap`) | — |
| `eps_i` | Belief policy rate (`b_i_gap`) | — |
| `eps_pi` | Belief Phillips (`b_pi_au_gap`) | — |
| `eps_q_us` | Belief US gap (`b_yhat_us`) | — |

The PV objects themselves carry no own shock except `pv_i`'s host `i_10y` which has
`eps_10y` (term-structure premium shock) and `s_gap` which has `eps_s` (FX). Exact
std values live in the `shocks;` block (not in this expectation sub-block; cite TBD
when documenting the shock block). The belief shocks have no separate std calibration
of their own here — they are the structural-shock pass-through into the companion.

## Reference-model counterpart

- **FR-BDF (wp736 / wp1044).** AUSPAC's PAC framework is a direct port of FR-BDF's
  cost-min-with-m-differences PAC (wp736 §3; the +1 coefficient restriction is
  wp1044 §3.2, Lemoine et al. 2019). FR-BDF's E-SAT satellite (wp736 eqs 1–8, the
  IS/Phillips/Taylor/US/anchor core) is the template for AUSPAC's belief VAR.
  **KEY AU DIFFERENCE:** FR-BDF/ECB-MC enforce **belief–live consistency** — the
  satellite's policy-rate row reproduces the model's own rule (wp736 eq 93 *is* the
  E-SAT short-rate equation). AUSPAC deliberately **departs**: the belief rate is a
  monotone AR(0.85) (`a1_i`) detuned from the live RBA rule (`lambda_i`=0.9576), and
  the belief VAR is **one-way coupled / insulated** (`b_*` shadow states) — live GE
  never feeds the companion. This breaks the FX/rate PV resonance that a consistent
  belief would re-ignite. (ref confirmed: wp736 read prior; specific eq numbers TBD
  re-verify.)
- **ECB-MC (wp3119) App E/F.** Canonical PAC reference; App E runs **zero leads**
  (backward-VAR PAC, full MCE never run) — AUSPAC's REGIME=0 replicates exactly that
  authors' choice. ECB-MC itself **omits** the house-price state from its
  residential-investment belief, so AUSPAC's belief seam (forward forecast blind to
  the I(1) level content the host error-corrects toward) is within the reference
  family. AUSPAC's belief companion is single-equation OLS / calibrated, **not** the
  ECB-MC / FR-BDF system-Bayesian (Normal-inverse-Wishart SUR) estimate.
- **ECB-(RE)BASE (wp2965).** Same team runs **bounded dampening** full/hybrid MCE;
  AUSPAC's HYBRID/full-MCE regimes match that design (financial-forward, real-side
  VAR). The 2026 `s_gap` re-spec (normalised UIP loading) made AUSPAC's full-MCE
  bounded, removing the old "−99% s_gap" catastrophe framing.
- **PEER-A.** Adaptive (backward) expectations throughout ≈ AUSPAC VAR regime; no
  forward-PV satellite. PEER-A's mining = single demand-determined HUC; AUSPAC carries
  separate mining/non-mining/non-market/dwellings belief gaps.

## Staleness vs old paper

The old paper's §2.2, §3.1–3.4 (lines 130–369) are **substantially stale** since the
2026-06-19 alignment. Top issues:

1. **`lambda_i_belief = 0.1` detune is RETIRED — the whole "fast belief rate"
   narrative is wrong.** Old paper §2.2 (lines 143–144), §3.4, Table 2.2 row
   "Exchange rate", and the §3.1 reconciliation note all describe the production
   belief rate as $\lambda_i^{belief}=0.1$ (half-life 0.30q) with the
   $pv_{i,uip}$ coefficient collapsing $+8.0\to+0.1$. **LIVE:** the belief rate is a
   **monotone AR(1) at $\rho=0.85$ (`a1_i`, Fix-C, commit 7bd99ab)**; `lambda_i_belief`
   is explicitly UNUSED (au_pac.mod:1085). The "deliberate departure / detuning to
   break resonance" framing survives in spirit but the *number and mechanism* changed
   (peer-consistent AR, not an aggressive detune). `alpha_s_uip` is now **0.0185**
   (Fix-C, normalised), not the **0.15** in Table 2.2 line 155.

2. **Taylor rules now respond to the UNEMPLOYMENT gap, not the output gap (B1 swap).**
   Old paper §3.1 eq 3 and Table 3.3 row 5/7 show the belief and live Taylor rules on
   $\hat y$ (`beta_i`). **LIVE:** both the live rule (`beta_u`=0.644) and the belief
   rule (`beta_u_belief`=0.769) respond to `u_gap`/`b_u_gap`
   (au_pac.mod:1100, 1084, 1758). `beta_i`/`beta_i_belief` are retired-but-declared.

3. **`kappa_w` value is stale everywhere (and MEMORY is also stale).** Old paper
   Table 2.2 line 159 says `kappa_w=34.32`. **LIVE = 24.5** (au_pac.mod:1138, set in
   Fix-C 7bd99ab after the interim slope-on-PV 125). Note MEMORY.md still records
   "125" — also wrong vs the live 24.5. Relatedly `kappa_inc` old=0.050 (Table 2.2
   line 160, Table 3.4 line 317 `a_c_yh=0.10`) but **LIVE `kappa_inc`=1.0** (unit MPC,
   au_pac.mod:1160) and **`a_c_yh`=0.419** (au_pac.mod:3653). `alpha_c_w`/`a_c_w` and
   the OCOR legs also moved (`a_c_w`=0.05 stands, but the SR `alpha_c_w` is NOT retired
   in the live file — it is still in `ln_c_level`).

Additional stale points worth flagging in the rewrite: (a) the old §3.1 E-SAT
"11 core equations / structural VAR" description predates the insulated `b_*` shadow
VAR — the production belief is now the GE-decoupled companion of au_pac.mod:1623-1773,
not the live `var_model`; (b) `psi_qm` is now 0 (old Table 3.3 already notes this) but
`rho_qm`=0.6352 (old §3.2 line 259 matches); (c) the old "four-regime taxonomy
retired → three regimes" framing (§2.2) is CORRECT and current — keep it.

## Reusable framing (old-paper prose worth keeping)

- §3.3 PAC microfoundations (lines 332–348): the cost-min derivation, the
  closed-form $d_i=\tfrac{c_y}{c_y+c_\Delta}\chi^i$, the **+1 coefficient restriction**
  as the testable PAC restriction, and the "4 of 5 blocks pass, business investment
  rejects" verdict — all still accurate and well-written. KEEP largely verbatim.
- §2.2 three-regime table (Table 2.1) and the REGIME / PVMODE switch description
  (§3.4 lines 364–369) — accurate and current. KEEP (update only the belief-rate
  number).
- The "belief companion omits the I(1) level content the host error-corrects toward"
  seam discussion (§2.2 line 144 tail) — still the correct characterisation of the
  documented seam; KEEP.
- The multi-sector belief-state framing (§3.2 lines 249–263): the 4 cyclical sector
  gaps + agriculture-into-realized-identity, the aggregate-gap combination alias, and
  the "belief layer is a bounded change" conclusion — accurate; KEEP (verify the GVA
  weights against au_pac.mod:1314-1317: 0.118/0.583/0.1849/0.0928, which match).
- Table 3.2 SS values (i_ss 1.049, pi_ss_au 0.625, pi_ss_us 0.5) — confirmed live
  (au_pac.mod:1108-1110). KEEP.
