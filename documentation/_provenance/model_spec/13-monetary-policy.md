# Monetary policy: Taylor rule, term structure, mortgage rate

> Provenance spec for the AU-PAC working-paper rewrite. Every number is transcribed from
> `dynare/au_pac.mod` or a `data/pac_blocks/results_*.txt` with a `file:line` citation.
> Live file verified at the commit reachable from `main` on 2026-06-28.

## Purpose and role in the model

This block is the model's monetary core. It takes the RBA cash rate as the single policy
instrument, sets it endogenously by a Taylor rule, and propagates it out along the yield curve
and the bank-rate complex:

1. **Taylor rule** (`i_gap`, `au_pac.mod:1952`) — the RBA sets the deviation of the cash rate
   from its anchor in response to the **unemployment gap** (B1 swap, commit `b540ca3`) and the
   inflation gap, with heavy interest-rate smoothing (`lambda_i = 0.9576`). It closes the
   stabilisation loop: demand shock → activity gap → rule → cash rate → demand. The realised
   cash rate is `i_au = i_gap + ibar` (`au_pac.mod:1918`).
2. **Term structure** (`pv_i`, `i_10y`, `tp`, `au_pac.mod:2583-2593`) — the 10-year yield is the
   present value of expected future short rates plus a (cyclical, US-spilled-over) term premium.
   Fix-C (`7bd99ab`) re-specified the *belief* rate that feeds the PV to a monotone AR(1) at
   `rho=0.85` and normalised the `pv_i_uip` weight, partially repairing a near-dead long rate.
3. **Bank-rate complex** — the long yield (and, for variable-rate products, the cash rate) anchor
   the household mortgage rate `i_lh` (`au_pac.mod:2922`), the deposit rate `i_dep`
   (`au_pac.mod:3147`), the WACC funding rates `i_COE/i_LB_firms/i_BBB` and the sectoral asset
   returns `i_F/i_G/i_H/i_N`. The mortgage rate is the head of the AU-specific household
   cash-flow channel (DSR, housing investment, house prices).

The block is regime-aware. Under the production **VAR** regime (`REGIME=0`) `pv_i` and `pv_i_uip`
are frozen-companion VAR present-value literals; under **HYBRID**/**MCE** they are genuine forward
jumpers (`au_pac.mod:2584-2590`, `2621-2625`). The Taylor rule itself is always backward.

## Variables (name | meaning | units class)

| Name | Meaning | Units class |
|------|---------|-------------|
| `i_gap` | Cash-rate gap = `i_au − ibar` (Taylor-rule object) | percent ×1 |
| `i_au` | Realised RBA cash rate (`= i_gap + ibar`) | percent ×1 |
| `ibar` | Cash-rate anchor (AR(1) → `i_ss`) | percent ×1 |
| `pi_au_gap` | CPI-inflation gap (`pi_au − pibar_au`) | percent ×1 |
| `u_gap` | Unemployment gap (U − NAIRU), the Taylor activity argument | percent ×1 |
| `pv_i` | PV of expected future short rates (long-rate input) | percent ×1 |
| `i_10y` | 10-year government yield | percent ×1 |
| `tp` | Term premium | percent ×1 |
| `cp_gap` | Sovereign / country risk premium (fiscal) | percent ×1 |
| `ustp_gap` | US 10-year term-premium gap (exogenous spillover) | percent ×1 |
| `pv_i_uip` | Forward PV of the AU−US rate differential (FX driver) | percent ×1 |
| `i_lh` | Household mortgage (bank lending) rate | percent ×1 |
| `i_dep` | Household deposit / savings rate | percent ×1 |
| `b_i_gap` | Belief (companion) cash-rate gap — monotone AR(1) | percent ×1 |
| `b_i_gap_lag` | Lag carrier for the belief rate (`a2_i=0` → inert) | percent ×1 |
| `b_u_gap` | Belief unemployment gap (Taylor activity arg in companion) | percent ×1 |

All rate variables are PERCENT-class (display ×1), per the units doctrine at `au_pac.mod:3790-3796`.

## Equations (live transcription → LaTeX → plain-English)

### 1. Taylor rule — `i_gap` (`au_pac.mod:1952`)

Live:
```
i_gap = lambda_i * i_gap(-1) + (1 - lambda_i) * (alpha_i_live * pi_au_gap(-1) - beta_u * u_gap(-1)) + eps_i;
```
$$i^{gap}_t = \lambda_i\, i^{gap}_{t-1} + (1-\lambda_i)\bigl(\alpha_i^{live}\, \tilde\pi^{au}_{t-1} - \beta_u\, u^{gap}_{t-1}\bigr) + \varepsilon^i_t$$

The RBA cash-rate gap follows an inertial rule: it smooths its own lag with weight
`lambda_i = 0.9576` and the remaining (1−λ) responds to the **lagged inflation gap** (loading
`alpha_i_live = alpha_i = 0.3001`) and **leans against the lagged unemployment gap** (loading
`beta_u = 0.644`). The activity argument is the **unemployment gap, not the output gap** (B1 swap,
`b540ca3`) — a higher U cuts the rate. `alpha_i_live = alpha_i` by default (`au_pac.mod:1097`);
the optional `STRONG_TAYLOR=1` flag raises it to 1.04 (`au_pac.mod:1094-1095`) for a
Taylor-principle robustness run only.

### 2. Realised cash rate — `i_au` (`au_pac.mod:1918`)

```
i_au = i_gap + ibar;
```
$$i^{au}_t = i^{gap}_t + \bar\iota_t$$

The level cash rate is the gap plus the slow-moving anchor. SS: `i_au = i_ss = 1.0491` %/q
(`au_pac.mod:3179, 1108`).

### 3. Cash-rate anchor — `ibar` (`au_pac.mod:1990`)

```
ibar = lambda_ibar * ibar(-1) + (1 - lambda_ibar) * i_ss + eps_ibar;
```
$$\bar\iota_t = \lambda_{\bar\iota}\,\bar\iota_{t-1} + (1-\lambda_{\bar\iota})\,i_{ss} + \varepsilon^{\bar\iota}_t$$

Exogenous AR(1) reversion of the neutral-rate anchor to `i_ss`, `lambda_ibar = 0.985`.
Nominal anchoring of the rule is carried here, not in `i_gap`.

### 4. Belief cash rate — `b_i_gap` (`au_pac.mod:1759`, VAR/HYBRID branch only)

```
b_i_gap = a1_i*b_i_gap(-1) + a2_i*b_i_gap_lag(-1) + alpha_i*b_pi_au_gap(-1) - beta_u_belief*b_u_gap(-1) + eps_i;
```
$$b^{i,gap}_t = a_{1,i}\, b^{i,gap}_{t-1} + a_{2,i}\, b^{i,gap}_{lag,t-1} + \alpha_i\, b^{\pi}_{t-1} - \beta_u^{belief}\, b^{u}_{t-1} + \varepsilon^i_t$$

The companion-VAR (belief) policy rate. **Fix-C (`7bd99ab`)** set it to a *monotone AR(1)* at
`a1_i = 0.85` with `a2_i = 0` (the AR(2) reversal leg is off — `au_pac.mod:1082`; reversal
"kills the long rate"). Like the live rule, it now responds to the **belief unemployment gap**
`b_u_gap` (B1 full-swap) with `beta_u_belief = 0.769`. This belief rate is the discounting state
inside the `pv_i`/`pv_i_uip` present values. **The dual `lambda_i` is load-bearing**: the live
rule persists at 0.9576 (half-life ~16 q) while the belief persistence is the *separate*
`a1_i = 0.85` — a deliberate departure from the FR-BDF/ECB-MC belief–live-consistency convention,
made to keep the `i_gap → pv_i_uip → s_gap → trade → ŷ → Taylor` resonance bounded. (Legacy
`lambda_i_belief = 0.1` at `au_pac.mod:1085` is superseded by `a1_i` and kept only for
compatibility.)

### 5. Term premium — `tp` (`au_pac.mod:2581`)

```
tp = rho_tp * tp(-1) + (1 - rho_tp) * tp_ss + beta1_tp * yhat_au(-1) + beta2_tp * ustp_gap + eps_tp;
```
$$tp_t = \rho_{tp}\, tp_{t-1} + (1-\rho_{tp})\, tp_{ss} + \beta_{1,tp}\,\hat y^{au}_{t-1} + \beta_{2,tp}\, ustp^{gap}_t + \varepsilon^{tp}_t$$

AR(1) term premium reverting to `tp_ss = 0.30` %/q, with a domestic-cyclical leg
(`beta1_tp = 1.0` on the lagged output gap) and a US spillover (`beta2_tp = 0.30` on `ustp_gap`);
both forcing legs are zero at SS so `tp_ss` is preserved. `rho_tp = 0.8807` is AU-OLS.

### 6. PV of short rates — `pv_i` (`au_pac.mod:2587/2589`)

VAR branch (`PVMODE_i==0`, production):
```
pv_i = +0.215864987873*b_yhat_nm(-1) + ... +1.000000000000*ibar(-1) + ... ;   // frozen-companion literal
```
Forward branch (`PVMODE_i==1`, HYBRID/MCE):
```
pv_i = (1 - kappa_10) * i_au + kappa_10 * pv_i(+1);
```
$$pv_{i,t} = (1-\kappa_{10})\, i^{au}_t + \kappa_{10}\, \mathrm{E}_t[pv_{i,t+1}], \qquad \kappa_{10}=0.97$$

The discounted average of current and expected future short rates (expectations-hypothesis core
of the 10y yield), effective duration ~10 years. In production it is the frozen belief-VAR
present-value literal (deviation form, SS-exact via the unit `ibar(-1)` pass-through); in the
forward regimes it is the genuine recursion. The literal's belief states (`b_yhat_nm`, `b_i_gap`,
`b_u_gap`, …) carry the Fix-C re-specification.

### 7. 10-year yield — `i_10y` (`au_pac.mod:2593`)

```
i_10y = pv_i + tp + cp_gap + eps_10y;
```
$$i^{10Y}_t = pv_{i,t} + tp_t + cp\_gap_t + \varepsilon^{10Y}_t$$

Long yield = PV of future short rates + term premium + sovereign/country risk premium. SS:
`i_10y = i_ss + tp_ss = 1.349` %/q (`au_pac.mod:3247`), `cp_gap_ss = 0`.

### 8. Forward UIP PV — `pv_i_uip` (`au_pac.mod:2622/2624`)

VAR branch (production), frozen literal; forward branch (HYBRID/MCE):
```
pv_i_uip = (1 - beta_uip) * ((i_au - ibar) - (i_us - ibar_us)) + beta_uip * pv_i_uip(+1);
```
$$pv^{uip}_t = (1-\beta_{uip})\bigl[(i^{au}_t-\bar\iota_t)-(i^{us}_t-\bar\iota^{us}_t)\bigr] + \beta_{uip}\,\mathrm{E}_t[pv^{uip}_{t+1}]$$

Forward present value of the **AU−US policy-rate differential** (`beta_uip = 0.92`), the UIP
driver of the exchange-rate gap `s_gap` (FX block). Fix-C normalised the weight: the `(1−β_uip)`
prefactor makes it a discounted *average* rate gap rather than the un-normalised cumulant that
previously blew the FX response up. SS `pv_i_uip = 0` (`au_pac.mod:3257`).

### 9. Mortgage / bank lending rate — `i_lh` (`au_pac.mod:2922`)

```
i_lh = rho_lh * i_lh(-1) + (1 - rho_lh) * (omega_lh * i_au + (1 - omega_lh) * i_10y + spread_lh) + eps_lh;
```
$$i^{LH}_t = \rho_{LH}\, i^{LH}_{t-1} + (1-\rho_{LH})\bigl(\omega_{LH}\, i^{au}_t + (1-\omega_{LH})\, i^{10Y}_t + spread_{LH}\bigr) + \varepsilon^{LH}_t$$

The household mortgage rate reprices, with smoothing `rho_lh = 0.7996`, toward a **blended
cash/long anchor**. The decisive parameter is `omega_lh = 0.8829`: the anchor is ~88% the cash
rate (variable-rate AU mortgages reprice off the cash rate, t=3.21) and only ~12% the 10-year
(t=0.50, insignificant) — the re-anchoring that restored the cash-flow channel. `spread_lh = 0.6851`
%/q (~2.7% annual). SS: `i_lh = i_ss + (1−omega_lh)*tp_ss + spread_lh` (`au_pac.mod:3295`). This
rate then drives the DSR, housing investment, and house prices.

### 10. Deposit / savings rate — `i_dep` (`au_pac.mod:3147`)

```
i_dep = rho_dep * i_dep(-1) + (1 - rho_dep) * (omega_dep * i_au + (1 - omega_dep) * i_10y + spread_dep) + eps_dep;
```
$$i^{dep}_t = \rho_{dep}\, i^{dep}_{t-1} + (1-\rho_{dep})\bigl(\omega_{dep}\, i^{au}_t + (1-\omega_{dep})\, i^{10Y}_t + spread_{dep}\bigr) + \varepsilon^{dep}_t$$

The savings-deposit rate, same blended-anchor form as the mortgage rate but with a *below-cash*
spread (`spread_dep = -0.15`). It feeds the asset-side deposit-interest-income offset
(`dep_inc_gap`) that nets the borrower DSR drain. `omega_dep = 0.70`, `rho_dep = 0.80`
(all calibrated — `au_pac.mod:1710-1712`).

*(Companion rate equations `pv_r_lh_gap` at `au_pac.mod:2547/2549`, the WACC funding rates
`i_COE/i_LB_firms/i_BBB` at `au_pac.mod:2609-2615`, and the sectoral returns `i_F/i_G/i_H/i_N`
at `au_pac.mod:2936-2945` route the long rate further; they belong to the financial-accelerator /
WACC and household-cash-flow blocks and are documented there.)*

## Parameters (name | value | role | status | source)

| Name | Value | Role | Status | Source |
|------|-------|------|--------|--------|
| `lambda_i` | 0.9576 | **Live** Taylor-rule rate persistence (smoothing) | ESTIMATED (AU OLS; historical MH 0.828) | `au_pac.mod:1080`; old paper §3.1 row |
| `alpha_i` | 0.3001 | Taylor inflation-gap response | ESTIMATED (≈MH 0.279) | `au_pac.mod:1093` |
| `alpha_i_live` | = `alpha_i` (0.3001; 1.04 if `STRONG_TAYLOR=1`) | Live-rule inflation loading | IMPOSED-as-alias / robustness flag | `au_pac.mod:1095-1097` |
| `beta_u` | 0.644 | Live Taylor **unemployment-gap** response | IMPOSED (impact-matched Okun-equiv = `beta_i/|okun_coeff|` = 0.0837/0.13) | `au_pac.mod:1100` |
| `beta_i` | 0.0837 | Old output-gap loading (retained declared, unused in live rule) | ESTIMATED (legacy; MH 0.135) | `au_pac.mod:1099` |
| `okun_coeff` | −0.13 | Okun coefficient used to convert `beta_i`→`beta_u` | CALIBRATED | `au_pac.mod:1139` |
| `a1_i` | 0.85 | **Belief** rate persistence (monotone AR(1), Fix-C) | CALIBRATED (peer-consistent; was 0.1 detune) | `au_pac.mod:1081` |
| `a2_i` | 0.0 | Belief AR(2) second-lag (reversal off) | CALIBRATED-off | `au_pac.mod:1082` |
| `beta_u_belief` | 0.769 | Belief Taylor unemployment-gap response | IMPOSED (= `beta_i_belief/|okun_coeff|` = 0.10/0.13) | `au_pac.mod:1084` |
| `beta_i_belief` | 0.10 | Old belief output loading (unused, retained) | CALIBRATED (legacy) | `au_pac.mod:1083` |
| `lambda_i_belief` | 0.1 | Legacy belief persistence (superseded by `a1_i`) | RETIRED (kept for compat) | `au_pac.mod:1085` |
| `lambda_ibar` | 0.985 | Cash-rate anchor AR(1) persistence | CALIBRATED | `au_pac.mod:1104` |
| `i_ss` | 1.0491 | Cash-rate steady state (%/q ≈ 4.2% annual) | CALIBRATED (sample mean) | `au_pac.mod:1108` |
| `kappa_10` | 0.97 | Long-rate PV discount (≈10-yr duration) | CALIBRATED | `au_pac.mod:1185` |
| `tp_ss` | 0.30 | Term-premium steady state (%/q) | CALIBRATED (implied 0.125; left at 0.30) | `au_pac.mod:1186`; `results_term_premium.txt:6` |
| `rho_tp` | 0.8807 | Term-premium AR(1) persistence | ESTIMATED (t=22.0, R²=0.79, N=127, 1993Q1–2024Q4) | `au_pac.mod:1187`; `results_term_premium.txt:5` |
| `beta1_tp` | 1.0 | TP loading on lagged output gap (domestic cyclical) | CALIBRATED (results file shipped 0.00 first; live=1.0) | `au_pac.mod:1188` |
| `beta2_tp` | 0.30 | US→AU term-premium pass-through | CALIBRATED (ADOPTED; no clean AU latent-TP series) | `au_pac.mod:1189`; `results_term_premium.txt:12` |
| `rho_ustp` | 0.90 | US 10Y TP-gap AR(1) | CALIBRATED (FRED ACMTP10 unreachable) | `au_pac.mod:1190`; `results_term_premium.txt:10` |
| `beta_uip` | 0.92 | Forward-UIP PV continuation weight | CALIBRATED | `au_pac.mod:1207` |
| `rho_lh` | 0.7996 | Mortgage-rate smoothing | ESTIMATED (t=20.65, R²=0.949, N=127) | `au_pac.mod:1475`; `results_mortgage_anchor.txt:6,12` |
| `omega_lh` | 0.8829 | Cash-rate share of mortgage anchor | ESTIMATED (= a2/(a2+a3); cash t=3.21, 10y t=0.50) | `au_pac.mod:1476`; `results_mortgage_anchor.txt:7-8,12` |
| `spread_lh` | 0.6851 | Mortgage spread over anchor (%/q) | ESTIMATED (sample-mean margin) | `au_pac.mod:1481`; `results_mortgage_anchor.txt:12` |
| `omega_dep` | 0.70 | Cash-rate share of deposit anchor | CALIBRATED | `au_pac.mod:1710` |
| `spread_dep` | −0.15 | Deposit-rate margin below anchor (%/q) | CALIBRATED | `au_pac.mod:1711` |
| `rho_dep` | 0.80 | Deposit-rate repricing smoothing | CALIBRATED | `au_pac.mod:1712` |

Note: `alpha_i` is NOT found in any `results_*.txt` (so its OLS t-stat is UNKNOWN from the files
available); the old paper records it as ≈ the MH posterior 0.279 (§3.1 reconciliation, paper:231).
`lambda_i = 0.9576` likewise has no `results_*.txt` in `data/pac_blocks/`; treated as the AU-OLS
write-back per the paper's reconciliation note. The `results_term_premium.txt:15` file states
`beta1_tp = 0.00` as the shipping-first value; the LIVE model carries `beta1_tp = 1.0`
(`au_pac.mod:1188`) — the D1 domestic-cyclical leg was subsequently turned on.

## Shocks (name | what it perturbs | std)

| Name | Perturbs | Std | Source |
|------|----------|-----|--------|
| `eps_i` | Taylor rule (cash-rate gap) — also enters belief `b_i_gap` | 0.1105 (percent) | `au_pac.mod:3803` |
| `eps_ibar` | Cash-rate anchor drift | 0.01 (percent) | `au_pac.mod:3807` |
| `eps_10y` | 10-year yield residual | 0.0656 (percent) | `au_pac.mod:3819` |
| `eps_tp` | Term premium | 0.05 (percent, calibrated) | `au_pac.mod:3820` |
| `eps_ustp` | US 10Y term-premium gap | 0.06 (percent, calibrated) | `au_pac.mod:3821` |
| `eps_lh` | Mortgage-rate residual | 0.0882 (percent) | `au_pac.mod:3853` |
| `eps_dep` | Deposit-spread innovation | 0.05 (percent, calibrated) | `au_pac.mod:3858` |

`eps_i` is the 100bp-tightening lever in the headline monetary IRF (shock group `'Monetary' =
eps_i, eps_ibar`, `au_pac.mod:3919`). The 10y is an observable (`varobs … i_10y`,
`au_pac.mod:3899`).

## Reference-model counterpart

- **FR-BDF (wp736, §4.8 / eqs 95-97, 105, 68):** AU-PAC's term structure (eqs 6-7 here), forward
  UIP (eq 8) and bank lending rate (eq 9) are direct ports of FR-BDF's financial block. FR-BDF's
  short rate is its own E-SAT core equation (wp736 eq. 93). **AU difference:** the *belief* rate is
  deliberately **detuned** from the live rule (`a1_i=0.85` vs `lambda_i=0.9576`), breaking the
  FR-BDF belief–live-consistency convention to bound the FX/rate resonance (ref confirmed in old
  paper §2.2 / line 144). FR-BDF reference for the exact eq numbers: TBD precise page confirm.
- **ECB-MC (wp3119) / ECB-(RE)BASE (wp2965):** same family; ECB-(RE)BASE runs *bounded* hybrid/MCE
  and motivated the Fix-C re-spec (normalised UIP cumulant, monotone belief rate). The
  blended-anchor lending rate mirrors ECB-MC's bank-rate pass-through.
- **MARTIN (RBA / Treasury AU models):** the **Taylor rule on the unemployment gap** is the
  MARTIN convention (B1 swap rationale, `au_pac.mod:1952` comment) — these AU models target
  the unemployment (Okun) gap, not the output gap, matching the RBA's dual-mandate framing.
- **PEER-A (Murphy):** uses a U−NAIRU wage-Phillips and adaptive expectations (≈ AUSPAC VAR regime);
  the variable-rate mortgage pass-through (`omega_lh≈0.88`) is the distinctively-AU cash-flow channel
  that PEER-A also emphasises for Australia.

## Staleness vs old paper (explicit list)

1. **Taylor rule is now on the UNEMPLOYMENT gap, not the output gap.** Old paper §3.1 (line 201)
   and §9.4 (line 2671) both write `i_gap = λ_i i_gap(-1) + (1−λ_i)(α_i π_gap + β_i ŷ) + ε_i` with
   an **output-gap** weight `β_i`. The LIVE rule (`au_pac.mod:1952`) uses `−beta_u * u_gap` with
   `beta_u = 0.644` (B1 swap `b540ca3`). The old §9.4 sentence "responding to AU inflation and the
   output gap … output weight β_i = 0.084" is WRONG for the production model. `beta_i = 0.0837` is
   now a *retained-but-unused* legacy parameter.

2. **The belief rate is a monotone AR(1) at `a1_i = 0.85` (Fix-C), not the `λ_i^belief = 0.1`
   detune.** Old paper §2.2 (line 144) and §3.1 reconciliation (line 231) describe the belief
   companion's rate row as "detuned to `lambda_i^belief = 0.1` (half-life 0.30q)" with the
   `pv_i_uip` coefficient "collapsed from +8.0 to +0.1". Fix-C (`7bd99ab`) RETIRED the 0.1 detune,
   set the belief rate to a peer-consistent `rho=0.85` AR(1) (`au_pac.mod:1081`), turned the AR(2)
   reversal leg off (`a2_i=0`), and **normalised** the `pv_i_uip` weight. The old "0.1 detune /
   collapsed to +0.1" narrative is stale; the term-structure repair (i_10y partially restored) is
   missing entirely from the old paper.

3. **The headline monetary-IRF magnitudes and the long-rate-is-dead claim are stale.** Old §4.10.1
   (line 1617) says the 100bp tightening moves `i_10y` by "only +0.0008 %/q @Q2" under a near-dead
   long rate — that was the pre-Fix-C symptom Fix-C was built to repair (belief AR(1) couldn't
   reverse → broken term structure, `i_10y≈0`). Old §9.4 (line 2671) quotes the gap trough at
   −0.2718% @Q8; subsequent commits (kappa_w slope-on-PV `c1a90fe`, B1 Taylor swap `b540ca3`, TFP
   1:1 rebuild) have moved both the term-structure response and the gap trough. All headline IRF
   numbers in §4.10.1 / §9.4 need a re-pin.

4. **Minor:** the term premium now carries a live domestic-cyclical leg `beta1_tp = 1.0` on the
   lagged output gap (`au_pac.mod:1188`), absent from old §4.10.1 (which presents only the AR(1)
   reversion plus the implied US spillover). And `tp_ss` was 0.98 "previously calibrated" per the
   old text — the live value is the AU-OLS-confirmed `rho_tp=0.8807` with `tp_ss=0.30` calibrated.

## Reusable framing (old-paper prose worth keeping)

- **§4.10.1 term-structure exposition** (lines 1601-1617): the PV-of-future-short-rates +
  term-premium derivation, the `κ_10=0.97 ⇒ ~10-yr duration` framing, and the SS arithmetic
  `i_10y_SS = i_ss + tp_ss = 1.349%/q (~5.4% annual)` are clean and still correct. Keep the
  expectations-hypothesis story; refresh the IRF magnitude and add the Fix-C belief-rate repair.
- **§4.10.5 / §9.1 variable-rate-mortgage story** (lines 1670-1676, 2608-2614): the
  "Australian mortgages are predominantly variable-rate and reprice off the cash rate
  (`omega_lh=0.8829`, cash t=3.21 vs 10y t=0.50)" narrative, the "old 10-year-only anchor left the
  cash-flow channel structurally dead (100bp → ~0.001 on `i_lh`)" contrast, and the "re-anchored →
  +0.15 @Q9" result are all current and the single best motivation for this block. Keep verbatim.
- **§9.4 endogenous-policy framing** (line 2671): the "demand shock → output gap → Taylor rule →
  rate → demand → endogenous stabilisation" loop and the long-run-neutrality statement are good
  framing — but swap "output gap" for "unemployment gap" throughout and re-pin the IRF numbers.
- **§2.2 dual-`lambda_i` disclosure** (lines 144, 231): the explicit statement that the live rule
  (0.9576) and the belief rate are distinct, and *why* (resonance-breaking), is the load-bearing
  caveat to keep — but rewrite the belief value from `0.1` to the Fix-C `a1_i = 0.85`.
