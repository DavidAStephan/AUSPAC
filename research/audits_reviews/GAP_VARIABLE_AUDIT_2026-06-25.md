# Gap-Variable Audit — `dynare/au_pac.mod`

**Date:** 2026-06-25
**Question:** AUSPAC deliberately replicates the *levels*-style modelling of FR-BDF / ECB-BASE.
Which `*_gap` variables remain, why are they there, and are they needed? Gap form should be
reserved for the blessed Taylor-rule objects (output gap, unemployment, inflation gap) or a
specifically-motivated modelling need; otherwise levels are preferred.

**Method:** 5 parallel readers swept the model block (lines ~1727–3151) by cluster, extracting
each gap's declaration, defining equation, consumers, levels-counterpart, and a verdict.

---

## TL;DR

The model is *not* littered with avoidable gaps. Almost every `*_gap` falls into one of four
defensible buckets. Only a short list is genuinely droppable, and **none** of those is a
behavioural gap competing with a level — they are dead reporting accumulators, an alias, or stale
references.

| Bucket | Count | Disposition |
|---|---|---|
| **BLESSED** (Taylor / canonical) | 4 | Keep — `yhat_au`, `u_gap`, `pi_au_gap`, `s_gap` |
| **MOTIVATED** (specific modelling need) | ~35 | Keep — see rationale per item |
| **MECHANICAL** (PAC / belief-VAR companion) | ~3 + the `h_pac_*` family | Keep — architectural, must match the companion gap basis |
| **DEAD / MISNAMED** (candidates to delete or rename) | 9 | Cleanup opportunities, no behaviour change |

**Bottom line for the levels objective:** the levels philosophy is already substantially honoured.
The remaining gaps are either (a) the blessed Taylor objects, (b) *rates/ratios/spreads* (tax rates,
user costs, leverage, risk premia) that have no meaningful "level," (c) *ECM cointegrating residuals*
that are the very mechanism by which the trending levels converge, or (d) PAC belief-VAR companions.
There is no large levels-conversion left on the table — only some dead-code hygiene.

---

## 1. BLESSED — the Taylor-rule / canonical cycle objects (keep as-is)

| Var | Def | Why it's a gap |
|---|---|---|
| `yhat_au` | `ln_Q − ln_QN` (`:1916`) | The output gap. Owner-blessed; consumed everywhere (Taylor, fiscal, hours, PV objects). |
| `u_gap` | `−ln_n_level + phi_lfp·lfp_gap` (`:2406`) | The unemployment gap the production Taylor rule responds to (B1 swap, `:1938`). NAIRU now lives in `ln_N_star`, so this is already `u − u*`. |
| `pi_au_gap` | `pi_au − pibar_au` (`:1907`) | The inflation gap for the Taylor rule. Definitional deviation of inflation from anchor. |
| `s_gap` | UIP/PPP deviation (`:2604`) | The real exchange rate is *conventionally* a stationary deviation from PPP; the permanent/SS part is correctly carried by the nominal level `e_level` (`:2342`). Not levels-avoidance — this is the canonical RER treatment. |

`i_gap` (the policy rate = Taylor output, `:1936`, `i_au = i_gap + ibar`) is the rule's own output —
blessed/motivated: rates are modelled as deviations from the neutral anchor `ibar`, standard FR-BDF/ECB.

---

## 2. MOTIVATED — specific modelling need (keep, with the stated reason)

### Rates / ratios / spreads — no meaningful "level" exists
These are intrinsically deviation-from-neutral objects; a level form would be meaningless.

- `uc_k_gap` (`:2528`, `uc_k − uc_k_ss`) — real-WACC user-cost deviation → business investment. Only the deviation should move investment.
- `uc_h_gap` (`:3112`) — composite housing user cost (ECB-MC App E/F): real mortgage rate − exp. inflation + property tax − capital gain. A rate differential by construction.
- `cp_gap` (`:3149`) — **sovereign/country risk premium** (loads on govt debt/deficit) → 10y yield. A spread. *(Name collides with the consumption namespace — it is country-premium, not consumption.)*
- `ustp_gap` (`:3013`) — US term-premium deviation → AU term premium + UIP. A rate concept.
- `DSR_gap` (`:3053`) — household debt-service-ratio deviation → consumption cash-flow. Best-in-class DSR channel.
- `dep_inc_gap` (`:3059`) — asset-side deposit-income deviation; nets `DSR_gap` (makes `i_dep` load-bearing).
- `lev_nfc_gap` (`:2577`) — corporate leverage deviation → credit spreads (financial accelerator).
- `d2y_gap` (`:3048`) — household debt-to-income (leverage) deviation; built from turnover (C2 re-arch). A ratio; estimated.
- `rw_gap` (`:2894`, `pi_w − piQ − dln_prod`) — wage-norm (real-wage-vs-productivity) wedge → wage-Phillips error correction.
- **Tax-rate levers** — all exogenous AR(1) deviations of a tax RATE from SS (the natural instrument form):
  `tau_CIT_gap` (`:3062`→user cost), `tau_GST_gap` (`:3016`→CPI pass-through), `tau_PAYG_gap` (`:3019`→disposable income→C), `tau_prop_gap` (`:3116`→housing user cost), `tau_stamp_gap` (`:3026`→turnover lock-in + house-price capitalisation).

### ECM cointegrating residuals — the convergence mechanism for trending levels
These are *how* the levels error-correct; they are `level_eq − level_actual`, not competing gaps.

- `x_gap` (`:2671`, `ln_x_eq − ln_x_level`) → export EC.
- `m_ne_gap` (`:2713`), `m_e_gap` (`:2733`) → import EC.

### Sectoral output / utilisation cycles (the output-gap construction at the industry frontier)
- `q_m_gap` (`:1927`) — mining output gap (`ln_Q_m − ln_QN_m`); commodity-driven, distinct from domestic slack.
- `pcom_gap` (`:2030`) — transitory commodity-price cycle; the *permanent* level channel is separately `eps_tot_perm` (`:3875`). Drives the AU commodity-currency mechanism.
- `cf_ibm_gap` (`:2039`) — mining quasi-rent cash-flow (∝ `pcom_gap`) → mining investment accelerator.
- `cn_gap` (`:2797`) — exogenous China-IP forcing → commodity prices.
- `iv_gap` (`:2831`, `Δiv_stock`) — stockbuilding flow genuinely entering the GDP identity. Standard inventories treatment.

### Housing block
- `ph_gap` (`:2910`) — the central real-house-price state (RW accumulator); mean-reverts to the *levels* target `ph_eq`. Effectively the house-price index itself.
- `to_gap` (`:3033`) — housing turnover (transactions/stock); unifies OTC + new debt (Option C1, stamp-duty lock-in). A flow ratio.
- `hd_gap` (`:2241`) — dwellings-per-capita scarcity/vacancy pressure → house prices (PEER-A Production-of-Rent).
- `h_gap` (`:2477`) — cyclical hours-per-worker; error-corrects to trend `h_star_gap` (labour hoarding).

### Income / wealth channels into consumption
- `wealth_gap` (`:3087`) — composite NET-equity wealth (housing + financial − debt). Deliberately a reverting gap: a level would re-introduce trends and break gap-reversion ("wealth is a LEVEL effect" handled via the MPC `a_c_w`).
- `fwstock_gap` (`:3083`) — financial-wealth stock (revaluation + saving inflow); reversion-safe (root `rho_fw<1`).
- `wt_H_real_gap` (`:3066`), `tr_H_real_gap` (`:3071`), `prop_H_real_gap` (`:3076`) — the three real permanent-income legs (wage+transfer / transfers / property) into consumption. `prop_H_real_gap` also carries the ToT→household-income channel (Option A). *(`wt_H_real_gap` doubles as a belief-VAR companion — see §3.)*
- `s_H_gap` (`:3093`) — household saving = income − consumption accounting tie → `fwstock_gap`. A flow residual.

### Report-only national-accounting / fiscal diagnostics (legitimate, but route nothing live; external block gated at `kappa_nfa=0`)
- `tb_gap` (`:2639`) — bounded EC-residual net exports. **Documented BK-safety reason:** a genuine nominal trade balance is non-stationary under the HYBRID/MCE forward jumpers and would break `nfa_gdp` boundedness.
- `ca_gap` (`:2649`), `gni_gap` (`:2654`), `inc_out_gap` (`:2645`), `rev_res_gap` (`:2657`), `sd_gap` (`:2849`, GDP-E vs GDP-P statistical discrepancy). All stationary reporting aggregates.

### Foreign / wage anchor
- `pi_us_gap` (`:1972`), `pi_w_gap` (`:1910`) — anchor-deviations mirroring `pi_au_gap` for the foreign bloc and the wage-price block; both have real levels counterparts (`pi_us`/`pibar_us`, `pi_w`).

### Exogenous trend supply shifters (named `_gap` to mirror `u_star_gap`)
- `u_star_gap` (`:2440`) — **BLESSED/MOTIVATED**: NAIRU rate-deviation; the documented NAIRU→effective-labour-supply routing object (2026-06-24 fix). `rho_ustar=1` for permanent scenarios.
- `lfp_gap` (`:2472`) — cyclical discouraged-worker participation deviation (driven by `u_gap(-1)`); distinct from the trend shifter.
- `lfp_star_gap` (`:3140`), `h_star_gap` (`:3133`) — exogenous TREND shifters (participation, hours). MOTIVATED but mildly **MISNAMED**: they are `_star` trend objects, not cyclical deviations; the "gap" suffix only mirrors `u_star_gap`.

---

## 3. MECHANICAL — PAC / belief-VAR companions (architectural; keep)

These have no meaningful level form; they exist because the PAC expectation operator forecasts off a
self-contained belief-VAR companion (breaks the live-gap resonance that blows up the pure-VAR).

- `pv_u_gap` (`:2411`) — discounted sum of `u_gap` for the wage Phillips slope (slope-on-PV).
- `pv_r_lh_gap` (`:2506`) — discounted real lending-rate gap for the consumption Euler term.
- `yhat_dw_gap` (`:1934`) — dwelling-services utilisation; reporting offset on `ln_QN_dw` AND a belief-VAR companion (must match the companion gap basis).
- `wt_H_real_gap` — also a belief companion (`:1782`) in addition to its income-channel role.
- The whole **`h_pac_*_var_*_gap` coefficient family** (`:622–715`, values `:951–1055`) — frozen companion-VAR loadings on the gap states (`i_gap, pi_au_gap, pi_us_gap, q_m_gap, u_gap, yhat_nmk_gap, yhat_dw_gap, tau_*_gap, wt_H_real_gap`). These are *parameters*, not variables; several are exactly zero by structure (`:945`). They must stay in sync with the `b_*` companion block via the regen toolchain.

---

## 4. DEAD / MISNAMED — cleanup candidates (✅ DELETED 2026-06-25)

> **Status:** the six dead gaps below — plus their now-orphaned dependencies — were deleted from
> `au_pac.mod` on 2026-06-25. Removed: 10 endogenous vars (`c_gap`, `ib_gap`, `ih_gap`, `n_gap`,
> `tot_gap`, `iotc_gap` + the smoothed `dln_c_star`/`dln_ib_star`/`dln_ih_star`/`dln_n_star` that
> only fed them) and their 10 identities; the `+lambda_toti*tot_gap` consumption term; 7 orphaned
> params (`lambda_toti`, `rho_{c,ib,ih,n}_star`, `a_otc_to`, `a_otc_ph`); plus doc/probe references.
> The `dln_*_star_bar` trend drivers were KEPT (they feed the live `ln_*_star` levels).
> **All 3 regimes (VAR/HYBRID/MCE) pass BK with bit-identical IRFs** (monetary peak yhat_au
> −0.3708% VAR / −0.4150% HYBRID / −0.3786% MCE — unchanged). `dy_bar_gap`, `pi_m_gap` comment,
> and `income_gap_i` notation cleaned/kept per notes below.

These are the only items not pulling weight. None is a behavioural gap competing with a level; they
are dead reporting accumulators, an alias, or stale references. Safe to delete/rename when convenient.

| Var | Line | What it actually is | Action |
|---|---|---|---|
| `ib_gap` | `:2538` | De-drift accumulator (`ib_gap(-1)+dln_ib_star−(dln_ib−g_ib)`). Comment: "Reporting-only (feed no dynamics)"; **not even in `stoch_simul`**. | Delete (or keep purely as a derived report). Live work is in `ln_IB`. |
| `ih_gap` | `:2551` | Same dead de-drift accumulator for housing investment. | Delete. Live work in `ln_IH`. |
| `c_gap` | `:2519` | Same — self-described "reporting-only" de-drift cumulant. | Delete. Live work in `ln_c_level`. |
| `n_gap` | `:2485` | Same de-drift accumulator for employment; feeds nothing, not reported. | Delete. Live work in `ln_N`/`ln_n_level`. |
| `iotc_gap` | `:3038` | Report-only static twin of the level `iotc = xriotc·ln_IH`; feeds nothing. | Delete or keep as a pure report. |
| `tot_gap` | `:2032` | Exact alias `tot_gap = pcom_gap`, wired only to `lambda_toti = 0` (ToT income channel dead in AU). | Delete; use `pcom_gap` directly. |
| `dy_bar_gap` | `:3106` | Degenerate RW, **retired** from `ln_c_level` (replaced by `kappa_c_gn`); kept only as a Bayesian `varobs`. | Keep only if the estimation variant needs it; otherwise drop. |
| `pi_m_gap` | `:3602` | **Does not exist** — stale reference in a dropped-parameter comment. | Clean the comment. |
| `income_gap_i` | `:1796`, `:3751` | **Not a variable** — comment shorthand for the three income legs. | None (notation only). |

**Naming-only caveats (behaviour correct, name misleading):** `h_star_gap`, `lfp_star_gap` are
*trend* objects wearing the `_gap` suffix; `cp_gap` is a country risk premium sitting in the
consumption-letter namespace. Rename only if you want the suffix to strictly mean "cyclical
deviation from a level."

---

## 5. Recommendation

1. **No structural levels-conversion is warranted.** Every remaining behavioural gap is blessed, a
   rate/ratio/spread, an ECM residual, a sectoral cycle, or a PAC companion. The 62%-levels /
   38%-gaps split the project already tracks is near its architectural floor.
2. **Optional hygiene (zero IRF impact):** delete the four dead de-drift accumulators
   (`ib_gap`, `ih_gap`, `c_gap`, `n_gap`), the `tot_gap` alias, and `iotc_gap`; clean the
   `pi_m_gap` comment; decide whether `dy_bar_gap` is still needed for the estimation variant.
   These would shrink the gap-name surface area without touching any equation's dynamics.
3. **Optional renames** for the `_star` trend shifters and `cp_gap` if you want `_gap` to be a
   reserved suffix meaning "cyclical deviation."
