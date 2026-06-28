# Master index — AU-PAC model-inventory provenance specs

> Completeness-critic pass over the 17 block specs in `documentation/_provenance/model_spec/`.
> All 17 specs verified present and read against the LIVE `dynare/au_pac.mod`
> (HEAD = 9b62a53, snapshot 2026-06-28). This index is the cross-block consistency check,
> the coverage-gap register, and the consolidated "what the new paper must cover / drop"
> list. Equation/param counts below are approximate (transcribed-equation and
> parameter-table-row counts from each spec, not a Dynare equation census — see spec 17 for
> the authoritative model dimensions: 389 endogenous / 90 shocks / 631 parameters).

## Block table

| # | File | Title | ~#eqs | ~#params | Top staleness item the paper must fix |
|---|------|-------|-------|----------|----------------------------------------|
| 01 | `01-expectations-pac.md` | Expectations, E-SAT belief VAR, PAC framework | ~12 (5 PV + belief VAR + PAC h-vectors) | ~45 | `lambda_i_belief=0.1` detune RETIRED → belief rate monotone AR(0.85) `a1_i` (Fix-C); `alpha_s_uip` 0.15→0.0185; `kappa_w` →24.5; Taylor on u-gap |
| 02 | `02-supply-potential.md` | Five-way potential, aggregation, F2 gap-as-residual | 6 closure identities | ~18 | All line cites wrong (~80-commit drift); CES eq still has `+ln_TFP` & `−kappa_unm·u*`; `lambda_hyst` under-documented |
| 03 | `03-ces-factor-demand.md` | Non-mining CES technology & factor demand | 11 | ~28 | TFP→`lambdaN` Harrod-neutral rename; `kappa_unm` GONE; `ib_hat` anchored to exogenous `ln_Leff_cyc` (k*→0); Tobin-Q `lambda_kacc` missing |
| 04 | `04-mining-commodity.md` | Mining sector & commodity price (trend+cycle) | ~12 | ~30 | Mining inv now FORWARD-PAC (was "no PAC"); whole `pcom_bar`/`pcom_level`/`pcom_gap` decomposition + `eps_tot_perm` missing; `s_bar` Dutch disease |
| 05 | `05-labour-supply.md` | Employment, NAIRU, participation, hours, population | 22 | ~37 | NAIRU via `dln_emprate=(1−u*)` not `kappa_w·u*` leg; trend-emp = labour SUPPLY not output-inverted; whole 4-margin effective-supply block new |
| 06 | `06-wages-phillips.md` | Wage Phillips curve | 1 + supporting | ~8 | `kappa_w`=24.5 (was 34.32); `+kappa_w·u*/100` leg REMOVED; "flat Phillips" was an artifact |
| 07 | `07-consumption.md` | Consumption: OCOR target, HtM, perm income, wealth | 10 | ~50 | `a_c_yh`=0.419 (was 0.10); net-equity `−kappa_debt·d2y` in wealth; ToT income LIVE (small) not dead |
| 08 | `08-housing.md` | Housing: dwellings, prices, inv, wealth, debt, stamp, turnover | 16 | ~55 | Entire credit/turnover/leverage block missing; net-equity wealth; stamp-duty + OTC; housing-inv SR coeffs re-estimated |
| 09 | `09-business-investment.md` | Business investment & capital accelerator | 10 | ~30 | Tobin-Q `lambda_kacc` absent; `ib_hat` re-anchored to exogenous labour; user cost via real-WACC gap + `piQ_dom` + CIT |
| 10 | `10-trade.md` | External trade: exports, imports, NFA | ~14 | ~32 | `s_bar` RER trend in targets; export target = `ln_wdr`+`ln_QN_m` (not `ŷ_US`); `beta_m_ne`=1.0, `b0_m_ne`=0.0625 |
| 11 | `11-deflators-prices.md` | Eight ECM deflators + permanent ERPT | ~20 | ~45 | `pi_c` re-spec (no `gamma_oil`/own-lag, +GST, +public split); `e_level` carries `s_bar`; `omega_pih`=0.96 (not 0.17) |
| 12 | `12-exchange-rate-fx.md` | Exchange rate & commodity currency | 6 | ~12 | `alpha_s_uip`=0.0185 (was 0.15); `s_bar` permanent trend new; `beta_s_perm` revert lesson (49× moment blow-up) |
| 13 | `13-monetary-policy.md` | Taylor rule, term structure, mortgage rate | 10 | ~25 | Taylor on UNEMPLOYMENT gap (`beta_u`=0.644); belief rate `a1_i`=0.85 (Fix-C); long rate partially repaired |
| 14 | `14-financial-accelerator.md` | Term premium, WACC, NFC accelerator, DSR | ~10 | ~30 | TP has new cyclical+US legs; WACC legs cash/long BLENDS; DSR endogenous-leverage term + deposit-income offset |
| 15 | `15-government-fiscal.md` | Government, fiscal rules, taxes | 10 | ~35 | `theta_g_nmk`=0.6292 & RETIRED from potential→demand; 4 tax instruments; resource satellite reads LEVEL; pi_g uses `pi_w_nmk` |
| 16 | `16-nominal-aggregates-agri-identities.md` | Nominal P·Q, GDP identities, agriculture | ~25 | ~30 | Farm potential trends with full labour supply; `yhat_dom` govt split + inventory; 15 `share_*_nom` overlay missing |
| 17 | `17-params-shocks-ss-neutrality.md` | Param/shock census, SS, neutrality, dimensions | SS (335 assigns) | 631 params / 90 shocks | Dimensions 389/90/631 (was 373/80/553); `kappa_w`=24.5; ~115 unused params; census missing ~10 shocks/~78 params |

**Specs written OK: 17 / 17.** All present, all transcribe live equations with file:line cites,
all carry a staleness section and a reusable-framing section.

---

## CROSS-BLOCK INCONSISTENCIES

### CRITICAL — `kappa_debt` value: spec 15 contradicts specs 07 & 08 (and is WRONG)

- **Spec 07** (`07-consumption.md:254-257`) and **Spec 08** (`08-housing.md:333,340-349`): the
  symbol `kappa_debt` is assigned twice — `=0.05` at `au_pac.mod:1505` (fiscal transfer-rule
  speed) and `=0.3` at `au_pac.mod:3753` (housing net-equity weight). Dynare takes the LAST
  assignment, so **BOTH uses run at 0.3**, including the fiscal `tau_G` transfer rule
  (`au_pac.mod:2969`). → **CORRECT** (verified: 3753 > 1505 in line order).
- **Spec 15** (`15-government-fiscal.md:269,277-279`): states `kappa_debt (transfer rule) = 0.05`
  in the parameter table, and the note claims "declared once (au_pac.mod:900) and assigned twice
  (au_pac.mod:810 and 1505 both = 0.05). … Both = 0.05." → **WRONG on three counts**: (1) lines
  810 and 900 are *declarations* (two `parameters` blocks), not assignments; the assignments are
  at 1505 and 3753; (2) it misses the `=0.3` assignment at 3753 entirely; (3) the live transfer
  rule actually error-corrects at **0.3, not 0.05**.
- **Resolution for the paper:** the live `kappa_debt = 0.3` for BOTH the housing net-equity
  weight AND the fiscal transfer rule. Spec 15's parameter row and note must be corrected to
  0.3. (The fiscal rule is report-only → no headline-IRF effect, but the documented value is
  wrong.) **RECOMMEND a code fix**: rename one of the two — e.g. `kappa_debt_wealth` vs
  `kappa_debt_fiscal` — so the collision cannot silently reassign the fiscal speed.

### MINOR — `theta_g_nmk` value triangulation (specs internally consistent; old paper stale)

- **Spec 15** correctly gives the LIVE `theta_g_nmk = w_nm_g·w_gc/w_qn_nmk = 0.581727·0.20/0.1849
  = 0.629234` and flags that the task header / old paper "0.7551" is a pre-rebuild vintage and
  that `0.5817` is actually `w_nm_g`, not `theta_g_nmk`. No other spec restates `theta_g_nmk`, so
  there is no live contradiction — but the MEMORY/old-paper "0.7551 / 0.5817" pair is the source
  of confusion the paper must retire. Verified live: `au_pac.mod:1405` computes 0.6292.

### MINOR — five GVA weights: CONSISTENT across all specs that quote them

- `w_qn_m`=0.1180, `w_qn_nm`=0.5830, `w_qn_nmk`=0.1849, `w_qn_dw`=0.0928, `w_qn_ag`=0.0213,
  Σ=0.99999…≈1.0. Quoted identically in specs **01** (belief GVA combination, with `w_qn_ag`
  folded so the belief uses 0.118/0.583/0.1849/0.0928), **02**, **05**, **16**. Verified against
  `au_pac.mod:1314-1317,1385`. The only nuance: spec 01's belief-VAR aggregate-gap combination
  uses the FOUR cyclical-sector weights (m/nm/nmk/dw) and folds agriculture into the realized
  identity — this is a deliberate design difference, not an inconsistency, but the paper should
  state it once so the "five weights sum to 1" and "belief uses four" facts don't look
  contradictory.

### MINOR — units-class label for `pv_u_gap` (cosmetic, not load-bearing)

- Spec 01 lists `pv_u_gap` as "percent (pp, SS=0)"; spec 06 lists it as "fraction x100"; spec 05
  calls `u_gap` "fraction (SS=0)". The numerical reading is the same (a fraction carried ×100 ≈ a
  pp), and spec 06's `kappa_w` rescale narrative depends on `pv_u_gap` being fraction-class — so
  the paper should standardise the label to "fraction-x100" and note the ×100≈pp equivalence
  once. Not a value conflict.

### CONSISTENT — repeated shared parameters agree everywhere

`kappa_w`=24.5, `alpha_s_uip`=0.0185, `beta_uip`=0.92, `rho_s`=0.775, `sigma_nm`=0.545,
`sigma_ces`=0.5366, `alpha_nm`=0.35, `theta_rer_com`=0.107, `lambda_pcom`=0.10, `lambda_hyst`=0,
`g_y`=0.75, `g_lambdaN`/`g_prod`=0.40, `g_pop`=0.35, `i_ss`=1.0491, `pi_ss_au`=0.625,
`tp_ss`=0.30, `kappa_qk_g`=0.1079, `omega_lh`=0.8829, `b0_ib`/`b1_ib`/`b2_ib`/`b3_ib`
=0.096/0.33/0.11/0.69, `kappa_pac_ib`=0.0763, `a_rKB_uc`=60, `delta_k`=0.0134, `beta_pac`=0.98 —
all cross-checked between every spec that cites them and match the live file. No contradictions.

---

## COVERAGE GAPS (live equations/blocks NO spec documents)

Checked against the model section headers and the `stoch_simul` requested-IRF list
(`au_pac.mod:3895`) plus the `varexo`/`shock_groups` census.

1. **Foreign / Rest-of-World block — NO HOME SPEC.** The US/world economy equations
   `yhat_us` (`:1984`), `pi_us_gap` (`:1987`), `pi_us` (`:1928`), `pibar_us` (`:1999`),
   `i_us` (`:3033`), `ibar_us` (`:3030`), and world demand `dln_wdr`/`ln_wdr` (`:2685,2687`)
   are referenced as exogenous *inputs* across specs 01/04/10/12/13 but their own laws and
   parameters (`lambda_q_us`, `lambda_pi_us`, `kappa_pi_us`, `lambda_pibar_us`, `lambda_ibar_us`,
   `alpha_i_us`, `beta_i_us`, `i_ss_us`, `g_world`) are documented in **zero** specs. The
   foreign block is a small but genuine behavioural sub-model (its own Taylor rule, IS, Phillips,
   anchors) — it needs a home (either a short standalone section or an appendix sub-block).

2. **Non-mining VA-price PAC equation `pQ_level_nm` (`au_pac.mod:1886`) — the 5th PAC block —
   has NO full transcription.** This is the GDP-deflator core (the `gamma_ulc_nm`/`gamma_uck_nm`
   cost-push PAC with the `theta_rer` real-RER EC leg and the `piQ_hat` belief target at `:1786`).
   Spec 11 explicitly defers it ("P-F … documented in the VA-price block, listed here for
   completeness") and spec 03 says the gammas "feed the non-mining VA-price … documented in the
   price block" — but there is NO "VA-price block" spec. Only spec 01 transcribes the PAC
   *expectation* term `pac_expectation_pac_pQ_nm`. The behavioural equation `pQ_level_nm`, its
   target `piQ_hat`, the keystone `pQ_level` aggregator (`:1780`) and the realized `piQ` (`:2006`)
   need a documented home. (One of the 5 named PAC behavioural blocks is effectively undocumented.)

3. **Bank-lending-rate / macroprudential reporting trio — undocumented.** `BLR_hat` (`:3114`,
   bank lending-rate gap), `MAPI_hat` (`:3117`, macroprudential-on-house-price), `MAPU_hat`
   (`:3120`, macroprudential-on-housing-investment) appear in the `stoch_simul` IRF list and the
   `'Financial'` shock group (`eps_BLR`, `eps_MAPI`, `eps_MAPU`), but no spec mentions them. They
   are report-only AR(1) leaves, but they are live declared variables with shocks → the census
   (spec 17) and the financial/housing block should at least list them.

4. **`dy_bar_gap` trend-GDP-growth gap (`:3124`) — equation undocumented.** It is the 10th
   `varobs` observable and carries `eps_dy_bar`; spec 17 mentions it only in the varobs list and
   the OPS measurement-error block. Its own RW law (`dy_bar_gap = dy_bar_gap(-1) + eps_dy_bar`)
   and role (degenerate-RW proxy, ex-`b_PAC_c`) are not documented anywhere.

5. **Report-only GDP-deflator activity Phillips `piQ_phil_rep` (`:3162`) — undocumented.** Its
   parameters `theta_yed`/`lambda_yed`/`gamma_yed_w` (the W4 ECB `DE_A_YED` benchmark) are listed
   in the spec-17 unused/param census tangentially but the equation itself has no home. Minor
   (routes nothing live) but it is a named, live, declared equation.

6. **Sectoral asset returns `i_F`/`i_G`/`i_H`/`i_N` (`:2936-2945`) and the sovereign premium
   `cp_gap` (`:3167`).** `cp_gap` is mentioned in specs 13/14 (as a `+cp_gap` addend in `i_10y`)
   and its equation appears at `:3167` driven by govt wealth/balance (`phi_db`, `phi_df`) — but no
   spec transcribes the `cp_gap` law or the four sectoral asset-return equations (the SFC
   net-financial-income inputs). Spec 13 explicitly says they "belong to the financial-accelerator
   / WACC and household-cash-flow blocks and are documented there" — but spec 14 does NOT
   transcribe them either. Partial gap: the addend is noted, the generating equations are not.

7. **`de_level` PPP-drift FX companion (`:2390`).** In the stoch_simul list; spec 11/12 mention it
   as "reporting-only, mirrors `e_level`" but neither transcribes its equation. Trivial.

(Items 3–7 are report-only / low-stakes; items 1–2 are the substantive gaps — a behavioural
foreign block and the GDP-deflator PAC block both lack a documented home.)

---

## WHAT THE NEW PAPER MUST COVER (and what to DROP as stale)

### MUST COVER (new since the 2026-06-19 alignment, absent or wrong in the old paper)

- **NAIRU / participation / hours in effective labour supply** (4-margin `ln_N_eff`/`ln_Leff_cyc`;
  `dln_emprate=(1−u*)`; retired `kappa_unm`). Population-coherence +1% pop → GDP 1:1. (specs 03, 05)
- **TFP → `lambdaN` Harrod-neutral rename + `ib_hat` anchored to exogenous labour** (k*→0, TFP→GDP
  exactly 1:1) + **Tobin-Q capital accelerator `lambda_kacc`**. (specs 03, 09)
- **Commodity trend+cycle decomposition** `pcom_bar`/`pcom_level`/`pcom_gap` (`lambda_pcom`=0.10) +
  **`eps_tot_perm` permanent ToT** + **mining investment now FORWARD-PAC** (Route B1). (spec 04)
- **`s_bar` permanent Dutch-disease RER trend** (`= −theta_rer_com·pcom_bar`, θ=0.107) into the
  I(1) trade targets and `e_level`; the `beta_s_perm`-into-`s_gap` revert lesson (49× moment
  blow-up). (specs 04, 10, 11, 12)
- **Fix-C term-structure repair**: belief rate monotone AR(0.85) `a1_i` (retire `lambda_i_belief`
  detune), normalised `pv_i_uip`, `kappa_w` 34.32→125→24.5, `alpha_s_uip` 0.15→0.0185. (specs 01,
  06, 12, 13)
- **Taylor rule on the UNEMPLOYMENT gap (B1 swap)** — live `beta_u`=0.644, belief `beta_u_belief`
  =0.769 — for BOTH the live and belief rules. (specs 01, 13)
- **Housing credit/transaction block**: endogenous leverage `d2y_gap`, turnover `to_gap`, DSR
  endogenous-leverage term + asset-side deposit-income offset `dep_inc_gap`; **stamp duty** lever +
  capitalisation `theta_stamp` + **OTC carve-out** `xriotc`; **net-equity wealth** `−kappa_debt·d2y`
  (and state the live `kappa_debt = 0.3`). (specs 07, 08, 14)
- **Consumption restructure**: `a_c_yh`=0.419 (D2), ToT income via `alpha_prop_com·pcom_level`
  (LIVE, tiny, not dead), `alpha_c_r`=0 / `alpha_c_w`=0 demotions, growth-neutral `kappa_c_gn`,
  reporting-trend DSR/deposit drags. (spec 07)
- **NFC leverage accelerator** (spreads on `lev_nfc_gap`, not output gap) + **cash/long blended
  WACC anchors** (`omega_j`) + user cost on **ex-mining `piQ_dom`** + CIT wedge. (specs 09, 14)
- **Demand-determined non-market** (`theta_g_nmk` moved to the DEMAND aggregate, =0.6292) + the
  four **tax-rate instruments** (GST/PAYG/CIT/stamp) and their wiring + resource satellite reading
  the **LEVEL** `pcom_level`. (spec 15)
- **Agriculture quasi-industry** (GAG=GAGU+GRAIN, weather-acyclical, non-farm pivot) now trending
  with full labour supply; **nominal P·Q overlay + 15 `share_*_nom` deviations + GDP-E/GDP-P
  reconciliation `sd_gap`/`ln_Q_div`**. (spec 16)
- **CPI re-spec**: `pi_c` drops `gamma_oil`/own-lag, adds GST pass-through + public/market split;
  `piQ_dom` ex-mining concept; rent→CPI. (spec 11)
- **Updated dimensions: 389 endogenous / 90 shocks / 631 parameters** (was 373/80/553). (spec 17)
- **NEW HOMES NEEDED (coverage gaps above):** a foreign/RoW block section; a VA-price (GDP-deflator)
  PAC block section; and a census line for `BLR_hat`/`MAPI_hat`/`MAPU_hat`/`dy_bar_gap`/`cp_gap`/
  sectoral asset returns.

### DROP AS STALE (old-paper claims now false)

- `kappa_w = 34.32` everywhere (Tables 4.4.1, E.2; §4.4.1; §4.12) → **24.5**.
- `lambda_i_belief = 0.1` "fast belief rate / detune", `pv_i_uip` "collapsed +8.0→+0.1" → **retired
  (Fix-C `a1_i`=0.85)**.
- Taylor rule "responds to the output gap, `beta_i`=0.084" → **unemployment gap, `beta_u`=0.644**.
- `kappa_unm·u*/100` NAIRU potential shifter AND the `+kappa_w·u*/100` wage-Phillips NAIRU leg →
  **both removed** (NAIRU in `ln_N_star`).
- Trend-employment `Δln N* = Δŷ − ΔTFP/(1−α) + Δpop` (output-inverted) → **labour SUPPLY form** (no
  `Δŷ`, no TFP).
- CES `+ ln_TFP` Hicks term and `dln_lambdaN/(1−α_k)` productivity conversion → **labour-augmenting
  `lambdaN`, `dln_prod = dln_lambdaN`** (the 1.82× over-statement gone).
- Consumption `a_c_yh = 0.10` ("unit breaks BK") and the "ToT income channel dead, `lambda_toti`=0"
  → **`a_c_yh`=0.419; ToT live (tiny) via `alpha_prop_com`**.
- Mining "carries no PAC" and the single dampened accumulator `pcom_gap = rho_pcomgap·lag + dln_pcom`
  → **forward-PAC mining inv + full trend/cycle decomposition**.
- Trade: exports cointegrate to `ŷ_US`; `β_m=1.50` "openness"; `b0_m_ne`=0.3090; targets with
  `s_gap` only → **`ln_wdr`+`ln_QN_m` target; `β_m_ne`=1.0; `b0_m_ne`=0.0625; `s_bar+s_gap`**.
- `alpha_s_uip = 0.15` and all FX/`s_gap` magnitudes built on it → **0.0185 + re-run IRFs**.
- `omega_pih = 0.17` (FR-BDF), `pi_c` `gamma_oil`/`alpha_pc` legs, "flattest-CPI-of-all-peers
  deliberate property" → **`omega_pih`=0.96; re-spec; flatness was a slope-PV artifact**.
- `theta_g_nmk = 0.7551` via the potential route; resource satellite on the commodity GAP →
  **0.6292 via the demand route; reads `pcom_level`**.
- Dimensions 373 / 80 / 553 / 418-with-aux / 45-aux → **389 / 90 / 631 / (343+46) / 46**.
- **ALL headline IRF magnitudes** (monetary gap trough, CPI p.a., FX troughs, `i_10y`, nominal-GDP
  real/price split, commodity +0.27%@Q21, govt +1.49%@Q40, business-inv −3.61%@Q15) — every one
  predates ≥1 of {kappa_w slope-on-PV, B1 Taylor swap, TFP-1:1 rebuild, capital accelerator,
  OTC/stamp, `s_bar`} → **must be regenerated, never transcribed**.
- **All old line citations** (~700-line drift in the deflator/FX block, ~80-commit drift in supply)
  → re-cite against the live file.

### KEEP (old-paper prose still accurate — see each spec's "Reusable framing" section)

PAC microfoundation derivation + the +1 restriction (spec 01); the F2 / production-of-rent / sector
motivation (specs 02, 08); the audit-#10 sigma story + flow-vs-stock capital de-mean (spec 03); the
peer AU models mining lever comparison (spec 04); the Okun-shortcut critique + employment-PAC fit (spec
05); the Fair Work / `gamma_w` indexation story (spec 06); the additive-gap-form + SFC saving-loop
rationale (spec 07); the house-price three-candidate-leg + DSR cash-flow arithmetic (spec 08);
Appendix G PAC-rejection table (spec 09); the `omega_m_imp` strip-and-reinject + Trend-vs-SA data
story (spec 10); the off-manifold FX-level + borderline-cointegration honesty (spec 11); the
commodity-currency identification ladder (spec 12); the variable-rate-mortgage cash-flow story (specs
13, 14); the calibrated-structural fiscal-rule + report-only financing rationale (spec 15); the
`ln_QN_recon ≡ ln_QN` machine-zero + nominal-overlay framing (spec 16); the two-class units doctrine
+ neutrality-by-construction lemma (spec 17).
