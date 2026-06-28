# Financial block: term premium, WACC, NFC accelerator, DSR

> Provenance spec for the AU-PAC working-paper rewrite. Live source: `dynare/au_pac.mod`
> (verified 2026-06-28). Every number is cited to `au_pac.mod:line` or a
> `data/pac_blocks/results_*.txt`. Old-paper cross-reference: §4.10.1–4.10.3, §4.10.7.

## Purpose and role in the model

This block is the price-of-finance chain that converts the RBA policy rate `i_au`
into the cost of capital faced by firms and households, and the credit-cycle
amplification around it. It contains four sub-blocks:

1. **Term structure / term premium** — builds the 10-year yield `i_10y` as the
   present value of expected short rates `pv_i` plus an AR(1) term premium `tp`
   (now with a small domestic-cyclical and a US-spillover leg) plus a sovereign
   premium `cp_gap`. `i_10y` is the long-duration anchor for *every* other rate
   in the model (corporate, mortgage, deposit, sectoral asset returns).

2. **WACC decomposition** — three funding sources (equity `i_COE`, bank loans
   `i_LB_firms`, BBB bonds `i_BBB`), each a blend of cash `i_au` + long `i_10y` +
   a spread `s_j`, value-weighted into `wacc`. `wacc` deflated to a real Jorgenson
   user cost `uc_k` → `uc_k_gap` → (via `rKB_hat`) the live business-investment
   FOC. This is the principal monetary→business-investment transmission price.

3. **NFC financial accelerator (re-specified as a LEVERAGE accelerator)** — the
   corporate spreads `s_LB_firms`/`s_BBB` no longer load on the (acyclical, wrong-
   signed) AU output-gap; they load on a business-credit **leverage gap**
   `lev_nfc_gap` that itself rises with the output gap. Expansion → leverage up →
   spreads widen → WACC up → investment damps (FR-BDF/wp1044 §3.5.3 mechanism).

4. **Household debt-service ratio (DSR), endogenised** — `DSR_gap` is driven by
   the mortgage-rate deviation with an RBA-E2 cash-flow long-run slope `d2y_ss`,
   plus an endogenous-leverage level effect `kappa_dsr_d2y·d2y_gap`. It feeds the
   consumption growth target with a weak/insignificant loading `alpha_DSR`; an
   asset-side deposit-income gap `dep_inc_gap` partially nets it (`alpha_dep`).

## Variables (name | meaning | units class)

| Name | Meaning | Units class |
|------|---------|-------------|
| `tp` | term premium (10Y − expected short rate) | percent ×1 (%/q) |
| `pv_i` | VAR/forward present value of the policy-rate path (long-rate core) | percent ×1 |
| `i_10y` | 10-year government yield | percent ×1 |
| `ustp_gap` | US 10Y term-premium gap (exogenous, SS=0) | percent ×1 |
| `cp_gap` | sovereign/country premium (set elsewhere; SS=0) | percent ×1 |
| `s_COE` | cost-of-equity spread | percent ×1 |
| `s_LB_firms` | A-rated bank-lending corporate spread | percent ×1 |
| `s_BBB` | BBB corporate-bond spread | percent ×1 |
| `i_COE`,`i_LB_firms`,`i_BBB` | blended equity / bank-loan / BBB rates | percent ×1 |
| `wacc` | weighted average cost of capital | percent ×1 |
| `uc_k` | real Jorgenson user cost of (non-mining) capital | percent ×1 (%/q) |
| `uc_k_gap` | `uc_k − uc_k_ss`, stationary user-cost gap | percent ×1 |
| `lev_nfc_gap` | business-credit leverage gap (RBA D2, HP-detrended) | pp (×1) |
| `DSR_gap` | household debt-service-ratio gap | pp (×1) |
| `d2y_gap` | household debt-to-income (leverage) gap | pp (×1) |
| `dep_inc_gap` | household deposit interest-income gap (asset-side) | pp (×1) |

## Equations (live transcription → LaTeX → plain-English)

### Term premium AR(1) — `au_pac.mod:2581`
Live:
```
tp = rho_tp * tp(-1) + (1 - rho_tp) * tp_ss + beta1_tp * yhat_au(-1) + beta2_tp * ustp_gap + eps_tp;
```
$$tp_t = \rho_{tp}\,tp_{t-1} + (1-\rho_{tp})\,tp_{SS} + \beta_1^{tp}\,\hat y^{au}_{t-1} + \beta_2^{tp}\,ustp^{gap}_t + \varepsilon^{tp}_t$$

Term premium mean-reverts to `tp_ss`; LIVE-FILE ADDITIONS vs the old paper: a
domestic cyclical leg on the lagged output gap (`beta1_tp=1.0`) and a US term-
premium spillover (`beta2_tp·ustp_gap`). Both legs are zero at SS so `tp_ss` is
preserved.

### US term-premium gap — `au_pac.mod:3036`
```
ustp_gap = rho_ustp * ustp_gap(-1) + eps_ustp;
```
$$ustp^{gap}_t = \rho_{ustp}\,ustp^{gap}_{t-1} + \varepsilon^{ustp}_t$$
Exogenous stationary AR(1), SS=0; feeds `tp` only.

### Present value of short rates + long yield — `au_pac.mod:2589, 2593`
```
pv_i = (1 - kappa_10) * i_au + kappa_10 * pv_i(+1);   // forward branch (PVMODE_i!=0)
i_10y = pv_i + tp + cp_gap + eps_10y;
```
(In the production VAR regime `pv_i` is the frozen belief-companion literal at
`au_pac.mod:2587`.)
$$pv_{i,t} = (1-\kappa_{10})\,i^{au}_t + \kappa_{10}\,\mathrm{E}_t[pv_{i,t+1}],\qquad i^{10Y}_t = pv_{i,t} + tp_t + cp^{gap}_t + \varepsilon^{10Y}_t$$
10Y yield = expectations-hypothesis PV of short rates + term premium + sovereign
premium. `cp_gap` is a LIVE addition vs the old §4.10.1 transcription (paper omits it).

### Leverage gap (NFC accelerator state) — `au_pac.mod:2600`
```
lev_nfc_gap = rho_lev * lev_nfc_gap(-1) + alpha_lev_y * yhat_au(-1) + eps_lev;
```
$$lev^{nfc}_{gap,t} = \rho_{lev}\,lev^{nfc}_{gap,t-1} + \alpha_{lev,y}\,\hat y^{au}_{t-1} + \varepsilon^{lev}_t$$
Business-credit leverage rises with the lagged output gap — the cyclical leg that
closes the accelerator loop.

### Corporate spreads load on leverage — `au_pac.mod:2603, 2606`
```
s_LB_firms = (1 - rho_LB_firms) * s_LB_firms_ss + rho_LB_firms * s_LB_firms(-1) + kappa_lev_LB * lev_nfc_gap(-1) + eps_LB_firms;
s_BBB      = (1 - rho_BBB)      * s_BBB_ss      + rho_BBB      * s_BBB(-1)      + kappa_lev_BBB * lev_nfc_gap(-1) + eps_BBB;
```
$$s^{LB}_t = (1-\rho_{LB})s^{LB}_{SS} + \rho_{LB}s^{LB}_{t-1} + \kappa^{LB}_{lev}\,lev^{nfc}_{gap,t-1} + \varepsilon^{LB}_t$$
$$s^{BBB}_t = (1-\rho_{BBB})s^{BBB}_{SS} + \rho_{BBB}s^{BBB}_{t-1} + \kappa^{BBB}_{lev}\,lev^{nfc}_{gap,t-1} + \varepsilon^{BBB}_t$$
Persistent spreads that widen with leverage (`kappa_lev>0`, right-signed). The
old output-gap loadings `kappa_spread_LB/BBB` are DEPRECATED (inert, no equation).
Equity spread `s_COE` is a pure AR(1) (`au_pac.mod:2596`).

### Blended rates + WACC — `au_pac.mod:2609, 2612, 2615, 2618`
```
i_COE      = omega_coe*i_au + (1-omega_coe)*i_10y + s_COE;
i_LB_firms = omega_lb *i_au + (1-omega_lb )*i_10y + s_LB_firms;
i_BBB      = omega_bbb*i_au + (1-omega_bbb)*i_10y + s_BBB;
wacc       = w_COE * i_COE + w_LB_firms * i_LB_firms + w_BBB * i_BBB;
```
$$i^{j}_t = \omega_j\,i^{au}_t + (1-\omega_j)\,i^{10Y}_t + s^{j}_t,\qquad WACC_t = \sum_j w_j\,i^{j}_t$$
Each funding cost is a cash/long blend (the `omega_j` is the cash-rate share, AU
LIVE: each leg blends cash AND long, not pure long as the old §4.10.2 wrote) plus
its spread; WACC is the value-weighted average.

### Real user cost + gap — `au_pac.mod:2558, 2561`
```
uc_k = (wacc - pibar_au) + 100 * delta_k - (pi_ib - piQ_dom) + alpha_CIT * tau_CIT_gap;
uc_k_gap = uc_k - uc_k_ss;
```
$$uc_{k,t} = (WACC_t - \bar\pi^{au}_t) + 100\,\delta_k - (\pi^{IB}_t - \pi^{Q,dom}_t) + \alpha_{CIT}\,\tau^{CIT}_{gap,t},\quad uc^{gap}_{k,t}=uc_{k,t}-uc_{k,SS}$$
Jorgenson real user cost: Fisher-deflate WACC, add depreciation, add a relative-
price (investment-vs-output-deflator) term, add the corporate-tax wedge. LIVE:
deflated by the **ex-mining** VA price `piQ_dom` (not aggregate `piQ`) so a ToT
windfall does not spike it. Feeds business investment via `rKB_hat` (`au_pac.mod:1831`).

### Household DSR (endogenous) — `au_pac.mod:3071`
```
DSR_gap = rho_DSR * DSR_gap(-1) + (1 - rho_DSR) * d2y_ss * (i_lh - (i_ss + (1 - omega_lh) * tp_ss + spread_lh)) + kappa_dsr_d2y * d2y_gap + eps_DSR;
```
$$DSR^{gap}_t = \rho_{DSR}DSR^{gap}_{t-1} + (1-\rho_{DSR})\,d2y_{ss}\,(i^{LH}_t - i^{LH}_{SS}) + \kappa_{dsr,d2y}\,d2y^{gap}_t + \varepsilon^{DSR}_t$$
Debt service rises with the mortgage-rate deviation (LR slope `d2y_ss` = 4× annual
debt/income), plus a LIVE endogenous-leverage level effect (`kappa_dsr_d2y·d2y_gap`,
absent in the old paper). Feeds `dln_c_star_bar` via `alpha_DSR·Δ(DSR_gap)/100`.

### Deposit interest-income gap (asset-side offset) — `au_pac.mod:3077`
```
dep_inc_gap = rho_dep_inc * dep_inc_gap(-1) + (1 - rho_dep_inc) * dep2y_ss * (i_dep - (i_ss + (1 - omega_dep) * tp_ss + spread_dep)) + eps_dep_inc;
```
$$dep^{inc}_{gap,t} = \rho_{dep}dep^{inc}_{gap,t-1} + (1-\rho_{dep})\,dep2y_{ss}\,(i^{dep}_t - i^{dep}_{SS}) + \varepsilon^{dep}_t$$
Symmetric asset-side cash-flow leg: higher deposit rates raise savers' interest
income, which nets the borrower DSR drain in consumption (`alpha_dep·Δ/100`). A
LIVE addition entirely absent from the old paper. (`d2y_gap` itself is documented
in the housing-wealth/leverage block; `au_pac.mod:3066`.)

### Consumption cash-flow legs (where DSR/dep enter) — `au_pac.mod:2554`
The DSR and deposit gaps enter the consumption growth target additively in Δ form:
```
... + alpha_DSR * ((DSR_gap - DSR_gap(-1)) / 100) + alpha_dep * ((dep_inc_gap - dep_inc_gap(-1)) / 100);
```
The `/100` is the pp→fraction class seam (consumption target is fraction-class).

## Parameters (name | value | role | status | source)

| Name | Value | Role | Status | Source |
|------|-------|------|--------|--------|
| `rho_tp` | 0.8807 | term-premium AR(1) persistence | ESTIMATED (t=22.0, R²=0.79, N=127, 1993Q1–2024Q4) | `au_pac.mod:1187`; `results_term_premium.txt` |
| `tp_ss` | 0.30 | term-premium SS (%/q, ~1.2% ann.) | CALIBRATED (latent; sample-mean spread 0.125 recorded, not imposed) | `au_pac.mod:1186`; `results_term_premium.txt` |
| `beta1_tp` | 1.0 | domestic cyclical TP loading on `yhat_au(-1)` | CALIBRATED (D1 prior; result file shipped 0.00, live file = 1.0) | `au_pac.mod:1188` |
| `beta2_tp` | 0.30 | US→AU term-premium pass-through | CALIBRATED/ADOPTED (no clean AU latent-TP series) | `au_pac.mod:1189`; `results_term_premium.txt` |
| `rho_ustp` | 0.90 | US 10Y TP-gap AR(1) | CALIBRATED (FRED ACMTP10 unreachable; ACM 10Y TP ~0.85–0.95) | `au_pac.mod:1190`; `results_term_premium.txt` |
| `kappa_10` | 0.97 | long-rate PV duration (~10yr) | CALIBRATED | `au_pac.mod:1185` |
| `w_COE` / `w_LB_firms` / `w_BBB` | 0.50 / 0.30 / 0.20 | WACC funding weights (Σ=1) | CALIBRATED (FR-BDF eq-100 weights; AU finance-mix data sparse pre-2000) | `au_pac.mod:1193–1195` |
| `omega_coe` | 0.15 | cash-rate share of equity anchor | CALIBRATED (equity duration-long) | `au_pac.mod:1477` |
| `omega_lb` | 0.5188 | cash-rate share of bank-loan anchor | ESTIMATED (RBA F5 FILRLBWAV; a2/(a2+a3), R²=0.982, N=106) | `au_pac.mod:1478`; `results_corp_rate_anchor.txt` |
| `omega_bbb` | 0.10 | cash-rate share of BBB anchor | CALIBRATED (long-duration bonds) | `au_pac.mod:1479` |
| `rho_LB_firms` | 0.7997 | A-rated spread persistence | ESTIMATED (t=11.4, R²=0.63, N=79, RBA F3 2005Q1–2024Q4) | `au_pac.mod:1197`; `results_nfc_accelerator.txt` |
| `rho_BBB` | 0.7611 | BBB spread persistence | ESTIMATED (t=10.2, R²=0.58, N=79) | `au_pac.mod:1198`; `results_nfc_accelerator.txt` |
| `rho_COE` | 0.92 | equity spread persistence | CALIBRATED (no traded AU ERP series) | `au_pac.mod:1196` |
| `s_COE_ss` / `s_LB_firms_ss` / `s_BBB_ss` | 0.8 / 0.25 / 0.05 | spread SS levels (%/q) | CALIBRATED | `au_pac.mod:1199–1201` |
| `rho_lev` | 0.9340 | leverage-gap persistence | ESTIMATED (t=31.1, R²=0.91, N=105, RBA D2) | `au_pac.mod:1281`; `results_nfc_leverage.txt` |
| `alpha_lev_y` | 0.4971 | leverage-gap response to output gap | ESTIMATED (t=2.1) | `au_pac.mod:1282`; `results_nfc_leverage.txt` |
| `kappa_lev_LB` | 0.0115 | A-rated spread response to leverage gap | ESTIMATED (t=3.2, R²=0.70, N=57) | `au_pac.mod:1279`; `results_nfc_leverage.txt` |
| `kappa_lev_BBB` | 0.0191 | BBB spread response to leverage gap | ESTIMATED (t=3.0, R²=0.63, N=57) | `au_pac.mod:1280`; `results_nfc_leverage.txt` |
| `kappa_spread_LB` / `kappa_spread_BBB` | −0.05 / −0.03 | OLD output-gap accelerator | DEPRECATED-inert (wrong-signed +0.07 on AU; not in any equation) | `au_pac.mod:1276–1277`; `results_nfc_accelerator.txt` |
| `delta_k` | 0.0134 | capital depreciation (fraction/q) | CALIBRATED | `au_pac.mod:1166` |
| `rho_DSR` | 0.2897 | DSR-gap persistence (given rate regressor) | ESTIMATED (t=3.8, R²=0.84, N=128) | `au_pac.mod:3718`; `results_dsr_endogenous.txt` |
| `d2y_ss` | 5.9098 | LR DSR slope on `i_lh` (pp per %/q = 4× annual debt/income 1.48) | ESTIMATED (γ=4.20, t=8.5) | `au_pac.mod:3719`; `results_dsr_endogenous.txt` |
| `kappa_dsr_d2y` | 0.05 | DSR response to leverage gap (debt-level→service) | CALIBRATED (~SS debt-service rate; unidentified) | `au_pac.mod:3723` |
| `alpha_DSR` | −0.1006 | Δ(DSR_gap)→dln_c (percent per pp) | ESTIMATED-insig (t=−0.38/−0.4, right-signed; weak credit channel; /100 seam) | `au_pac.mod:3720`; `results_dsr_endogenous.txt`/`results_credit_dsr.txt` |
| `dep2y_ss` | 3.1939 | LR deposit-income slope on `i_dep` (4× deposit/income 0.80) | ESTIMATED (ABS 5232/5206, last-10yr mean) | `au_pac.mod:3731`; `results_deposit_to_income.txt` |
| `rho_dep_inc` | 0.2897 | deposit-income gap persistence (= `rho_DSR` mirror) | CALIBRATED (mirror) | `au_pac.mod:3732` |
| `alpha_dep` | 0.05 | Δ(dep_inc_gap)→dln_c (percent per pp) | CALIBRATED (>0, savers' MPC < borrowers'; /100 seam) | `au_pac.mod:3733` |
| `spread_lh` | 0.6851 | mortgage margin over blended anchor (%/q) | ESTIMATED | `au_pac.mod:1481` |
| `omega_lh` | 0.8829 | cash-rate share of mortgage anchor | ESTIMATED | `au_pac.mod:1476` |
| `alpha_CIT` | (set elsewhere) | corp-tax wedge in `uc_k` | — | `au_pac.mod` |
| `uc_k_ss` | computed | real-WACC user-cost SS | derived (blended SS expression) | `au_pac.mod:1480` |

SS support constants: `i_ss=1.0491`, `pi_ss_au=0.625` (`au_pac.mod:1108–1109`).
Term-structure SS: `tp=tp_ss` (`:3245`), `i_10y=i_ss+tp_ss` (`:3247`).

## Shocks (name | what it perturbs | std)

| Name | Perturbs | std | Source |
|------|----------|-----|--------|
| `eps_tp` | term premium | 0.05 (percent, calibrated) | `au_pac.mod:3820` |
| `eps_ustp` | US 10Y term-premium gap | 0.06 (percent, calibrated) | `au_pac.mod:3821` |
| `eps_10y` | 10Y yield (term-structure residual) | 0.0656 (OLS resid) | `au_pac.mod:3819` |
| `eps_COE` | equity spread | 0.1 | `au_pac.mod:3822` |
| `eps_LB_firms` | A-rated spread | 0.1 | `au_pac.mod:3823` |
| `eps_BBB` | BBB spread | 0.1 | `au_pac.mod:3824` |
| `eps_lev` | NFC leverage gap | 1.403 (pp; AR resid) | `au_pac.mod:3825` |
| `eps_DSR` | household DSR gap | 0.4688 (pp; endogenous law) | `au_pac.mod:3871` |
| `eps_dep_inc` | deposit-income gap | 0.25 (pp; calibrated) | `au_pac.mod:3859` |

All grouped under the `'Financial'` shock family (`au_pac.mod:3925`); `eps_d2y`
(0.5) and `eps_to` (0.5) belong to the leverage/turnover block (housing-debt spec).

## Reference-model counterpart

- **FR-BDF (wp736 eqs 95–100)**: the term-structure / WACC architecture is a direct
  AU port. FR-BDF prices each WACC leg off the long yield only; AU-PAC makes each leg
  a cash/long blend via `omega_j` (variable-rate AU funding). FR-BDF's NFC
  accelerator (Dees et al.; FR-BDF eq-50 mechanism) loads spreads on the cycle —
  AU re-specifies onto the **leverage gap** because AU spreads are acyclical/wrong-
  signed on the output gap. Ref confirmed via old paper §4.10.3 narrative (wp736 PDF
  page-level cite TBD).
- **wp1044 (FR-BDF update) §3.5.3 / §3.7.3**: source of the leverage-accelerator and
  household-credit/DSR (Bové et al.-style) blocks. AU implements both on AU data.
- **ECB-MC / ECB-BASE / peer AU models**: counterparts TBD (not opened for this block).
  The endogenous-DSR cash-flow shape is ECB-sanctioned (cash-flow, not Euler) per
  the old-paper note at §4.10.7.

How AU differs in one line: blended cash+long funding anchors, a leverage (not
output-gap) NFC accelerator, an endogenous variable-rate-mortgage DSR with a
matching asset-side deposit-income offset, and a term premium with added domestic-
cyclical + US-spillover legs.

## Staleness vs old paper (§4.10.1–4.10.3, §4.10.7)

1. **Term premium has TWO new legs the old §4.10.1 equation omits.** Old paper
   writes `tp = rho_tp·tp(-1) + (1-rho_tp)·tp_ss + eps_tp`. LIVE adds
   `+ beta1_tp·yhat_au(-1) + beta2_tp·ustp_gap` (`beta1_tp=1.0`, `beta2_tp=0.30`,
   `rho_ustp=0.90`) and the exogenous `ustp_gap` state. The `i_10y` equation also
   adds a sovereign premium `+ cp_gap` not shown in the old §4.10.1 transcription.
   The result file shipped `beta1_tp=0.00`; the LIVE file has `beta1_tp=1.0` —
   the D1 leg was activated.

2. **WACC leg anchors are cash/long BLENDS, not pure long.** Old §4.10.2 writes
   `i_j = i_10y + s_j`. LIVE: `i_j = omega_j·i_au + (1-omega_j)·i_10y + s_j` with
   `omega_coe=0.15`, `omega_lb=0.5188` (estimated, `results_corp_rate_anchor.txt`),
   `omega_bbb=0.10`. The old paper's `uc_k` formula also omits the LIVE `piQ_dom`
   (ex-mining) deflation and shows `−(pi_ib−piQ)` against the aggregate deflator.

3. **The DSR block has grown an endogenous-leverage level term AND a brand-new
   asset-side deposit-income offset.** Old §4.10.7 writes
   `DSR_gap = rho_DSR·lag + (1-rho_DSR)·d2y_ss·(i_lh−i_lh_ss) + eps_DSR`. LIVE adds
   `+ kappa_dsr_d2y·d2y_gap` (=0.05, the endogenous-leverage level effect). And the
   entirely new `dep_inc_gap` block (`alpha_dep=0.05`, `dep2y_ss=3.1939`,
   `rho_dep_inc=0.2897`) nets the borrower DSR drain in consumption — absent from
   the old paper, which presents the DSR as a one-sided borrower channel.

Minor: old paper's headline IRF figures (e.g. `i_10y +0.0008%/q`, `DSR_gap +3.6pp`)
predate the Taylor-rule-on-unemployment swap, the kappa_w slope-on-PV change, and
the capital/TFP rebuilds — re-run before quoting.

## Reusable framing (old-paper prose worth keeping)

- §4.10.1 term-structure exposition (PV of short rates + premium; `kappa_10` as
  ~10yr duration; SS `i_10y = i_ss + tp_ss`) — clean, keep, just append the two new
  `tp` legs and `cp_gap`.
- §4.10.2 Table 4.10.1 (WACC composition: weights, spread SS, persistences, annual
  rates) — keep the table; add the `omega_j` cash-share column.
- §4.10.3 the **"AU corporate spreads are acyclical on the output gap (wrong-signed
  +0.07, t≈1.7/0.9), so the accelerator is re-keyed onto the leverage gap"** story —
  this is the load-bearing economic justification and should survive verbatim.
- §4.10.7 the **"old rho_DSR=0.86 was the mortgage rate's persistence, absorbed once
  the rate regressor enters"** insight, the d2y_ss↔1.48 debt/income cross-check
  against RBA E2, and the "alpha_DSR is the weak leg (t=−0.4), DSR mechanics honest
  and scenario-usable" framing — all keep.
- §6 / Table-of-imported-params line on WACC weights being FR-BDF-imported (AU
  finance-mix data sparse pre-2000) — keep as the calibration disclosure.
