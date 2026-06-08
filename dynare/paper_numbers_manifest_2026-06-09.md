# AUSPAC paper-refresh — AUTHORITATIVE NUMBERS MANIFEST (2026-06-09)

> Single source of truth for the §4.7 paper refresh. Every IRF/coefficient/dimension cited in the paper MUST
> match this file. Generated from the LIVE production model on `main` (`a279d01`), REGIME=0 VAR-dl, gate 10/10.
> Scripts (units-fixed): `extract_var_table72.m` (Table 7.2), `gen_var_irf_charts.m` (caption peaks + v3 PNGs).
> ⚠ The prior paper numbers are TWO generations stale (pre-cure) AND mis-scaled (the old blanket ×100 over-stated
> every inflation/rate row 100×). USE ONLY THE NUMBERS BELOW.

## 0. UNITS CONVENTION (critical — the source of the old 100× errors)
The model is **MIXED-SCALE**:
- **Rate / inflation / price** vars (`pi_au`, `piQ`, `pi_w`, `pi_c`, `pi_m`, `i_au`, `i_10y`, `i_gap`, `pcom_gap`,
  `dln_pcom`) are **PERCENT per quarter** — reported ×1. (Anchors: `i_ss=1.0491`, `pi_ss_au=0.625` %/q.)
- **Real quantity** vars (`ln_Q`, `yhat_au`, `s_gap`, `ln_N`, `dln_c`, `dln_ib`, `dln_ih`, `dln_n`, `ln_*_level`)
  are **FRACTIONS** (log-dev/diff) — reported ×100 to give percent.
Inflation IRF rows are %/q (NOT annualised); the paper's existing convention is quarterly.

## 1. MODEL DIMENSIONS (was 220 / 61 / 447 in the 2026-06-04 redraft — NOW:)
- **264 endogenous variables, 65 shocks, 488 parameters** (REGIME=0 VAR-dl production).

## 2. KEY COEFFICIENTS (the cure + s_gap re-spec)
| param | value | role |
|---|---|---|
| `rho_ynm` | 0.30 | path-B output-gap AR (replaced the free demand accumulator → killed the resonance) |
| `w_nm_g` | 0.886 | fiscal I-O: 88.6% of govt = own-production (non-market), routed OUT of the market gap |
| `w_x_res` | 0.513 | export split: resource share → mining capacity; (1−w_x_res) → world demand |
| `psi_qm` | 0 | mining utilisation does NOT respond to commodity price (supply-constrained; channel via capacity) |
| `beta_x` | 1.0 | world-demand (foreign-output) export elasticity (theory unit, imposed) |
| `alpha_s_uip` | 0.15 | s_gap UIP / interest-differential FX strength (restored from the 0.05 amputation) |
| `alpha_s_pi` | 0.05 | s_gap relative-inflation (PPP) loading |
| `beta_s_tot` | 0.0012 | s_gap commodity-currency (direct terms-of-trade) loading (re-balanced from 0.003 — was double-counting the monetary-reaction appreciation once UIP restored) |
| `rho_s` | 0.775 | s_gap persistence |
| `rho_pcomgap` | 0.60 | commodity-price-gap accumulator persistence |
| `rho_pcom` | 0.42 | dln_pcom AR |
| `lambda_hyst` | 0 | hysteresis OFF (LR-neutral, ECB-BASE/ECB-MC-aligned) |
| `sigma_nm` | 0.545 | non-mining CES elasticity |

### s_gap (exchange-rate) equation — NEW spec (replaces the old single-`alpha_s` form)
```
s_gap = rho_s·s_gap(-1) − alpha_s_uip·pv_i_uip + alpha_s_pi·(pi_au_gap − pi_us_gap) − beta_s_tot·pcom_gap + eps_s
```
with `alpha_s_uip=0.15`, `alpha_s_pi=0.05`, `beta_s_tot=0.0012`, `rho_s=0.775`. (Old paper text §4.10.3/§4.11
showed a single `alpha_s=0.15` on BOTH the UIP and inflation terms, and `beta_s_tot=0.0624` — BOTH now wrong.)

## 3. TABLE 7.2 — 100bp monetary tightening (eps_i), units-fixed
peak within Q1–40, and Q200 level (long-run-neutrality check). `%`=level/gap (×100); `%/q`=rate/inflation (×1).
```
var            unit   peak(Q1-40)  Q   Q200 level
ln_Q            %       -0.5788    40    -0.29559   (slow, -> 0 by ~Q1000; capital channel, NOT hysteresis)
yhat_au         %       -0.3559     5    +0.00115   (output gap; reverts)
pi_au          %/q      -0.0010     8    +0.0       (CPI inflation; flat-AU-Phillips, near-zero on transitory)
piQ            %/q      -0.0016     4    +0.0
pi_c           %/q      -0.0012     9    +0.0
dln_c           %       -0.5316     4    ~0
dln_ib          %       -0.7397     5    ~0
dln_ih          %       -7.1033     4    ~0         (housing inv very rate-sensitive)
dln_n           %       -0.0832     2    ~0
ln_N            %       -0.5883     5    -0.19909   (reverts slowly)
ln_ib_level     %       -4.4895    12    -0.19519
ln_ih_level     %      -27.9917     8    -0.46065
pi_w           %/q      -0.0016     9    +0.0
s_gap           %       -0.3845     2    +0.00003   (AUD appreciation on tightening; reverts)
i_10y          %/q      +0.0008     2    -0.0       (10y barely moves on a transitory short shock; exp. hypothesis)
i_au           %/q      +0.2500     1    +0.0       (the 100bp shock itself)
```
Headline monetary: **output gap −0.36%, real GDP trough −0.58% @Q40, AUD −0.38%, CPI ~flat; long-run neutral.**

## 4. CAPTION PEAKS — all 6 shocks (policy-relevant scales), units-fixed
Panel vars: ln_Q, yhat_au, pi_au, dln_c, dln_ib, dln_ih, s_gap, i_10y, piQ, pi_w, pi_c, dln_n.

**eps_i — 100bp monetary tightening:** ln_Q −0.58%@Q40, yhat_au −0.36%@Q5, pi_au −0.001%/q, s_gap −0.38%@Q2,
dln_ih −7.10%@Q4, i_10y +0.001%/q@Q2, piQ −0.002%/q, dln_n −0.083%@Q2.

**eps_q_us — 1pp foreign demand:** ln_Q +0.42%@Q24, yhat_au −0.23%@Q5, pi_au +0.010%/q, dln_ib +2.02%@Q3,
s_gap −4.41%@Q7, piQ +0.022%/q, pi_w +0.029%/q, dln_n +1.66%@Q2.

**eps_pcom — 10% commodity price:** ln_Q **+4.00%@Q21**, yhat_au **+0.68%@Q13**, pi_au **+0.81%/q@Q1**,
dln_c +2.68%@Q2, dln_ib +35.51%@Q2, dln_ih +13.01%@Q3, **s_gap −5.41%@Q5** (AUD appreciation), piQ +1.30%/q@Q1,
pi_w −0.13%/q@Q1, pi_c −0.15%/q@Q1, dln_n +0.83%@Q2. (Mildly expansionary, slow capacity-driven peak; AUD
appreciates; on-impact inflation +0.81%/q. This SUPERSEDES the stale −2.88% s_gap / −0.441% contractionary
pre-cure numbers.)

**eps_pQ_nm — 1pp cost-push:** ln_Q +0.09%@Q6, yhat_au −0.09%@Q13, pi_au +0.078%/q, piQ +0.69%/q, s_gap +1.05%@Q5,
dln_ih −2.68%@Q11.

**eps_g — 1pp govt spending (PERSISTENT expansion ≈ +6.65% govt level / +1.6% of GDP):** ln_Q +0.23%@Q1,
yhat_au **+0.23%@Q1**, pi_au −0.0001%/q, dln_c −0.069%@Q1 (crowding-out), s_gap −0.001%, dln_n +0.032%@Q2.
(SUPERSEDES the pre-cure "+72.9% govt blow-up" — that was the demand-accumulator resonance, now CURED.)

**eps_tp — 100bp term premium:** i_10y +0.25%/q@Q1 (one-for-one), ln_Q −0.004%@Q12, yhat_au −0.004%@Q12,
s_gap −0.043%@Q14, dln_ih −0.13%@Q11.

## 5. HEADLINE NARRATIVE FACTS (for the paper reframe)
- **The non-monetary "blow-up" was NOT an intrinsic trending-dl resonance** (the paper's old §7.5 "candid
  limitation"). It was **path-B (free demand accumulator → stationary AR gap, `rho_ynm=0.30`) + three sectoral
  disaggregation/mapping errors**, each hiding behind a coefficient the code had flagged insignificant/unused:
  (1) govt own-production counted as market demand (`w_nm_g`); (2) world-demand elasticity applied to
  supply-constrained mining exports (`w_x_res` split); (3) commodity price driving supply-constrained mining
  utilisation (`psi_qm=0`). The full non-monetary gate now PASSES 10/10. **Non-monetary IRFs are now PRODUCTION
  output, not diagnostics** → §7.5 must be reframed from "candid limitation" to a presented result.
- **Long-run neutrality:** verified — a temporary monetary shock leaves potential `ln_QN` reverting to ~0 by
  ~Q1000-2000 (the slow dip is the endogenous capital channel, ECB-BASE-consistent; NO permanent hysteresis,
  `lambda_hyst=0`). Aligns with ECB-BASE/ECB-MC.
- **Commodity-currency:** a 10% commodity boom appreciates the AUD by `s_gap −5.41%` (post-cure; supersedes the
  pre-cure −2.88%). It splits into a monetary-reaction (UIP) part ≈ −2.9% + a direct terms-of-trade part
  (`beta_s_tot`). The magnitude is on the high side vs external AU-DSGE comparators (~1.4%) — disclosed as a
  deliberate commodity-exporter feature, downstream of strong commodity→inflation→RBA pass-through.
- **Gate:** REGIME=0 VAR-dl 10/10 (backward, max|eig(T)|=1.0, max|SS|=0, monetary −0.36%); REGIME=1/2 hybrid O2
  also PASSES (n_exp=2=nsfwrd, max|eig|=1.0526; monetary s_gap −0.385 consistent across regimes).
