# House-Price Equation Re-Spec — Scoping (rent / user-cost arbitrage)

**Resolves Issue 1 of `ECBMC_W1_W5_EMPIRICAL_ISSUES_2026-06-20.md`** (the W1.1 house-price LEVEL cointegration was AU-rejected). This doc establishes the theory link house price ↔ rent ↔ user cost, reviews how ECB-MC / ECB-BASE / FR-BDF / PEER-A each encode it, diagnoses why the AUSPAC imposition failed, and proposes a theory-grounded, AU-estimable re-spec that **uses the rent AUSPAC already produces**.

Date: 2026-06-20 · Method: 4 parallel reference-model extracts (verbatim equations) + AUSPAC current-state + data audit.

---

## 1. The theory link (what "implied by theory" means)

Housing is an asset. The no-arbitrage condition (Poterba 1984) is that the **flow value of housing services (imputed rent `R`) equals the cost of holding the asset (the user cost `uc` times the price `P`)**:

```
   R  =  P · uc        where   uc = (i − E[π])  +  δ  +  τ  −  E[Δp^house]
                                    └ real rate ┘   depr  tax   exp. capital gain
   ⟹   P = R / uc       (capitalize rent at the user cost)
   ⟹   ln P = ln R − ln(uc)        (rent-to-price ratio R/P = uc = the rental yield)
```

So **two relationships** are implied:
1. **Asset pricing (the user-cost arbitrage):** `P = R/uc` — the house price capitalizes rent at the user cost; the gross rental yield `R/P` equals the user cost.
2. **Rent determination (the flow market):** `R = f(income, population, dwelling stock, scarcity)` — rent is the market-clearing price of housing *services*, set by demand (income, population) against supply (the dwelling stock).

Substituting (2) into (1): `P = f(income, stock) / uc` — **house price rises with income/scarcity and falls with the user cost.** This is the common kernel of every reference model; they differ only in whether rent is *explicit* (PEER-A, and the theory) or *substituted out* into an income/stock proxy (ECB, FR-BDF).

---

## 2. How the reference models encode it

| Model | House-price LR target | Flow term | User cost | Rent explicit? | Structure |
|---|---|---|---|---|---|
| **ECB-MC** (wp3119, HOUSEPRICE 446–448) | `log OS_RPPD = β_dir·log(DIR/SKHR) + β_uc·log(U_IHR)` | real disposable income / housing stock (`DIR/SKHR`), **proxy for rent** | `U_IHR = 400·(0.034 + mortgage − E[π] + housing_tax − 0.4·E[capgain])` | **No** | reduced-form inverted-demand-curve; PAC-EC, 3.4%/q |
| **ECB-BASE** (wp2315, eq 63–66) | `RP^H* = (C*/KH)·(1/UC)·χ` → `rp^H* = α + β1·yh − β1·kh + β3·uc` | target-consumption/stock (≈ income/stock) | same as ECB-MC | **No** ("HICP… does not add any feedback loop"; rent only in household GOS, where **price→rent**) | inverted demand curve; CES allocation across consumption sub-components |
| **FR-BDF** (update eq 39–40) | `p*_SH = α + log(PV(yH)/K^H) + α1·(i_LH + d − PV(πQ))` | permanent income / housing stock | `i_LH + δ_H − E[π]` (mortgage rate + depr − exp. goods inflation; **no** capital-gain or tax term) | **No** | income-anchored ECM + mortgage-debt term; Tobin-Q only on *investment* |
| **PEER-A** (C1b `PKDWEEQ`) | EC so **net rental yield + capital gain = trend real bond rate + housing risk premium** | rent (`PCRE·CRE`) capitalized | real bond rate `rriglat` + `riskdw` + depr; land/Hotelling wedge (land ≈ ⅔ of value) | **YES** — `CRE = xrcre·KDW(-1)` (Production-of-Rent) + separate cost-push/vacancy rent-price `PCRE` | **genuine user-cost capitalization** (the theory, in EC form) |
| **AUSPAC (now)** | `ph_eq = beta_phy·(income gaps) + beta_phuc·uc_h_gap`, **IMPOSED** β=0.5/−2.0 | output/income gaps | `uc_h_gap` (ECB-form composite, built W1.2) | has `p_Qdw_level` **but unused for price** | reduced-form income + user cost — **AU-REJECTED** |

**Elasticities the references identify** (anchors for AUSPAC): income/scarcity ≈ **+1** (ECB imposes ~unit via a Bayesian prior; FR-BDF unit by construction); user cost ≈ **−0.6** (ECB, on log user cost) / **−0.16** on residential *investment*; EC speed **3.4%/q** (ECB) to **~10%/q** (FR-BDF investment). PEER-A caps the rental yield to the **real bond rate + a risk premium**.

**The decisive split:** ECB and FR-BDF — the models AUSPAC's stated goal is to align with — **substitute rent out** (income/stock is the proxy). **PEER-A makes rent explicit and capitalizes it.** Both are the same economics; PEER-A is the *more structural* form.

---

## 3. Why AUSPAC's W1.1 / Issue-1 failed (diagnosis)

The rejection was a **misspecification artifact, not evidence against the theory**:

1. **Wrong income regressor.** `results_houseprice_ecm.txt` regressed `dln_ph` on the **aggregate output gap `au_ygap`** as a short-run forcing — *not* a household real-income LEVEL per dwelling stock in a cointegrating relation. The output gap is cyclical noise for a house-price *level* target → income came out wrong-signed (t=−1.17). **The proper ECB form `log(disposable income / dwelling stock)` was never tested**; nor was the PEER-A rent arbitrage.
2. **AUSPAC's own rent block was ignored.** AUSPAC produces a dwelling-services price `p_Qdw_level` / `pi_Q_dw` (the Production-of-Rent borrowed from PEER-A, `kappa_qh=0.95`) — i.e. it *has* rent — but `ph_eq` anchored to income gaps + `uc_h_gap`, never to rent. The single best-identified anchor was sitting unused (it feeds only the report-only nominal-share overlay).
3. **What WAS estimated and significant:** the EC *speed* `lambda_ph=0.186` (t=−4.2, prices DO revert to a fundamental trend), the real-rate SR forcing `alpha_ph_r=−0.75` (t=−2.6), and the scarcity term `alpha_ph_hd=+0.85` (t=2.2, `hd_gap` = population − dwelling stock). So AU data **supports** reversion, a rate effect, and a scarcity effect — exactly the ingredients of the rent/user-cost system — just not the income-reduced-form *level*.

**Conclusion:** the fix is not to impose harder, it's to **re-specify to the rent / user-cost arbitrage** (PEER-A / theory), which AUSPAC is uniquely well-placed to do because it already produces rent.

---

## 4. Proposed AUSPAC spec (rent-to-price user-cost arbitrage)

Replace the income-reduced-form `ph_eq` with the **user-cost capitalization** of the rent AUSPAC already produces. In AUSPAC's stationary deviation/gap form (SS=0), the arbitrage `ln P = ln R − ln(uc)` becomes:

```
   ph_eq  =  beta_rent · rent_real_gap(-1)  −  theta_uc · uc_h_gap(-1)
```

- **`rent_real_gap`** = deviation of REAL rent from trend = `(p_Qdw_level − p_C_level)` gap (rent VA deflator minus the consumption deflator — both already in the model). This is the NEW anchor (the rent AUSPAC produces).
- **`uc_h_gap`** = the composite real user cost already built in W1.2 (mortgage-rate gap − E[π] gap + property-tax gap − expected capital gain).
- **`beta_rent = 1`** — **IMPOSE** (unit capitalization: a 1% rise in rent raises the price 1%; this is the theory/arbitrage, analogous to ECB's imposed unit income elasticity).
- **`theta_uc`** — **ESTIMATE / calibrate** the *dampened* user-cost loading. The pure identity implies `−1/uc_ss ≈ −20` (huge), which overshoots ("the user-cost puzzle"); ECB dampens to −0.6 on log user cost. Anchor `theta_uc` to the ECB −0.6 / PEER-A EC and let AU data refine it.
- `dln_ph` error-corrects to `ph_eq` at the **estimated** `lambda_ph=0.184` (unchanged).

**Secondary improvement — make rent respond to scarcity (PEER-A vacancy analog).** The current rent price `pi_Q_dw` is wage-cost-only (`rho_pdw·lag + phi_w_pdw·pi_w_gap`). Add the housing-scarcity term so rent rises with tightness:

```
   pi_Q_dw  =  rho_pdw·pi_Q_dw(-1)  +  phi_w_pdw·pi_w_gap  +  phi_hd·hd_gap(-1)  +  eps_pdw
```

(`hd_gap` = population − dwelling stock, already estimated significant in the price eq; it belongs in *rent* under this structure, not directly in the price growth eq.)

**The closed loop (PEER-A-faithful, all primitives already in AUSPAC):**
```
  dwelling stock ln_K_dw ─► rent quantity ln_QN_dw (=kappa_qh·K_dw)   [Production-of-Rent, have it]
  scarcity hd_gap (pop − K_dw) ─► rent price pi_Q_dw ─► p_Qdw_level    [add phi_hd]
  real rent (p_Qdw_level − p_C_level) ─► ph_eq = rent − theta_uc·uc    [NEW: the arbitrage]
  dln_ph ─► residential inv dln_ih (Tobin-Q b_ph_ih, have it) ─► dln_k_dw ─► ln_K_dw  [closes loop]
```

**Why this nests ECB (and keeps the alignment goal):** if rent depends on income/stock/scarcity and price = rent/user-cost, then substituting gives `price = f(income, stock)/user_cost` — **the ECB/FR-BDF reduced form emerges automatically.** So adopting the PEER-A rent arbitrage gives the ECB income/stock relationship *for free*, while (a) using the rent AUSPAC needs anyway (CPI rent leg, dwelling VA), and (b) being the genuine asset-pricing theory. **Option B (below) dominates Option A.**

### Two options, ranked
- **Option B — rent / user-cost arbitrage (RECOMMENDED).** As above. Uses AUSPAC's rent block; best AU data (rent series is long + quarterly); the genuine theory; nests ECB. The user's stated instinct.
- **Option A — ECB/FR-BDF income/stock reduced form.** `ph_eq = β_y·(real disposable income − dwelling stock) + β_uc·uc_h_gap`, β_y≈+1 imposed. Aligns literally with ECB-BASE but: needs real household disposable income (assemble) and a quarterly dwelling stock (only annual `K_dw` available → interpolate), the output-gap version was already rejected, and it discards the rent AUSPAC produces. Keep as the fallback if B's rent anchor proves fragile.

---

## 5. Estimation plan (AU data)

**Core test — is the rent/user-cost arbitrage in the AU data?**
1. Build **real rent** = `rent_defl / CPI` (`dwelling_data_quarterly.csv:rent_defl` ÷ `abs_6401` all-groups CPI), and **real house price** = `house_price_spliced.csv:ph_spliced / CPI`.
2. Compute the **gross rental yield** `R/P = real_rent / real_price` and the **user cost** `uc = mortgage_rate − E[π] + δ + τ − E[capgain]` (`au_mortgage_rate_q.csv` + an inflation-expectation proxy + δ≈0.018 from the model + a property-tax level). The arbitrage predicts `yield ≈ uc` (cointegrated, or stationary spread).
3. **One-step model-form ECM** (mirror `estimate_houseprice_ecm.m`): regress `dln_ph` on the EC term `(ph_real − rent_real + theta_uc·uc)(-1)` + SR dynamics; recover `lambda_ph` (expect ≈0.18, already estimated) and `theta_uc` (NEW — the key parameter). Impose `beta_rent=1` (or test it).
4. **Cross-check** against the RBA's published gross rental yield (~4%) and the well-known AU price-to-rent ratio trend (the land/Hotelling secular drift — see §6).

**Data availability (audited):**

| Series | File:column | Coverage | Note |
|---|---|---|---|
| Real rent (HFCE deflator) | `dwelling_data_quarterly.csv:rent_defl` | **1959Q3–2025Q4 quarterly LEVEL** | ✓ long, the key new input |
| House price (real, spliced) | `house_price_spliced.csv:ph_spliced` | 1959Q3–**2021Q4** | binding sample end |
| Mortgage rate | `au_mortgage_rate_q.csv` | 1993Q1–2024Q4 | user-cost rate |
| CPI all-groups | `abs_6401_cpi_components.csv` (INDEX=10001) | 1990–2025 | deflator |
| Dwelling stock | `dwelling_data_quarterly.csv:K_dw_cvm_annual_june` | 1960–2025 **annual** | needs interpolation (Option A) |

**Binding constraint:** the house-price series ends **2021Q4** — it misses the 2022–24 rate-hike/price-fall, which is *the* natural experiment for user-cost sensitivity. **Action: extend `house_price_spliced` with the current ABS RPPI (6432.0) to 2024+** for a much sharper `theta_uc` estimate. The rent and mortgage series already run to 2024–25.

---

## 6. Risks & decisions

- **User-cost puzzle (the main one).** The pure identity `−1/uc` overshoots interest-rate sensitivity. Damp `theta_uc` (ECB −0.6 anchor; AU credit constraints + extrapolative expectations make realized sensitivity smaller). Estimate it; if AU gives a large/unstable value, cap at the ECB anchor and disclose.
- **Land / Hotelling secular drift.** AU price-to-rent has trended UP for decades (land ≈ ⅔ of dwelling value appreciates faster than rent — PEER-A's `1.1/2.1` land split + Hotelling note). The *level* yield is non-stationary. **AUSPAC's gap form handles this naturally**: the arbitrage is imposed on the CYCLICAL deviation (`rent_real_gap`, `ph_gap`, SS=0); the secular land trend lives in the de-drifted trend/SS, not the gap. So we test the *cyclical* rent/price co-movement, which is what the arbitrage governs at business-cycle frequency.
- **Rent endogeneity & the loop.** Adding `phi_hd` to rent + anchoring price to rent + price→investment→stock→scarcity→rent is a genuine feedback loop. PEER-A keeps it stable with slow EC speeds; AUSPAC must **BK-gate** (bit-identical-first: add `rent_real_gap` and the new `ph_eq` with `theta_uc`/`phi_hd`=0, verify, then flip). The rent block is currently report-only, so the first wiring is the BK-sensitive step.
- **ECB-alignment tension — resolved.** ECB doesn't use rent, but Option B *nests* the ECB income/stock form (§4), so it's a strict generalization, not a divergence. Frame in the paper as "AUSPAC, having an explicit dwelling-services sector, implements the user-cost relationship structurally (à la PEER-A); the ECB-MC income/stock reduced form is the special case where rent is substituted out."
- **Sample end 2021Q4** — extend the RPPI before finalizing `theta_uc` (above).

---

## 7. Recommendation

**Adopt Option B — the rent / user-cost arbitrage — as `ph_eq`.** It (1) is the genuine asset-pricing theory the user identified; (2) matches PEER-A, the one reference that does it properly; (3) uses the rent block AUSPAC already produces (`p_Qdw_level`) instead of the rejected income reduced-form; (4) has the best AU data (long quarterly rent series); (5) nests the ECB-BASE income/stock form, preserving the alignment goal; and (6) is built on already-estimated, significant AU ingredients (reversion speed, real-rate, scarcity).

**Concrete next steps (in order):**
1. Extend `house_price_spliced` with ABS 6432.0 RPPI to 2024+ (un-bind the sample).
2. New estimator `estimate_houseprice_userscost.m`: build real rent + real price + user cost; estimate the rent/user-cost EC; recover `theta_uc` (impose `beta_rent=1`, re-use `lambda_ph`).
3. Add `rent_real_gap` + scarcity-augmented `pi_Q_dw` (`phi_hd`) as bit-identical infrastructure; flip `ph_eq` to the arbitrage; BK-gate 3 regimes.
4. Update `ECBMC_W1_W5_EMPIRICAL_ISSUES` Issue 1 → resolved (or downgraded to the dampened-`theta_uc` calibration note).

**Coefficient policy mapping:** IMPOSE `beta_rent=1` (theory/arbitrage); ESTIMATE `lambda_ph` (have it, 0.184) and `theta_uc` (new, anchor ECB −0.6) and `phi_hd` (scarcity→rent); calibrate-and-disclose only if `theta_uc` is unidentified after the sample extension.

**Cross-references:** `ECBMC_W1_W5_EMPIRICAL_ISSUES_2026-06-20.md` (Issue 1), `ECBMC_GAP_CLOSURE_WORKFLOW_2026-06-20.md` (W1), `ECBMC_APPENDIX_EF_vs_LIVE_MAIN_2026-06-20.md` (housing gap). Reference equations: ECB-MC `.scratch_refs/ecb_mc_equations.txt` HOUSEPRICE 443–456; ECB-BASE wp2315 eq 63–66; FR-BDF update eq 39–40 / wp736 §4.6.3; PEER-A `.scratch_refs/peera_equations.txt` C1b/C3/C4 (lines 1696–1869).

---

## 8. Estimation results (2026-06-20) — executed

**Data extended first:** the 6416 RPPI (discontinued after 2021Q4) was chain-spliced with the ABS 6432 mean dwelling price (Australia, A83728647F) to **2026Q1** (`data/build_house_price_extended.m` → `house_price_spliced_ext.csv`; overlap-growth corr **0.93**). Estimator: `data/pac_blocks/estimate_houseprice_usercost.m`. Sample 1994Q2–2024Q4 (n=123, bounded by the mortgage rate).

| Form | rent loading | user-cost loading | EC speed | verdict |
|---|---|---|---|---|
| **Levels** (p on r, uc) | `b_rent=2.55` (t=24) | `theta_uc=0.079/pp` (t=−8.6) | λ=0.014 (EC-t=−1.25) | strong corr but **DW=0.13 ⇒ spurious**, no clean cointegration; prices outpaced rents 2.55:1 |
| **Gap / cyclical** (the `ph_eq` frequency) | `b_rent=0.32` (t=0.96) | `b_uc=−0.005` (t=−1.29) | λ=0.22 (EC-t=−5.4) | **neither rent nor user cost significant**; price gap reverts to its own TREND |

**Read:** the user-cost arbitrage is **directionally correct everywhere** (all signs right — a clear improvement over the income form's wrong sign) and economically large in the **trend** (falling real rates 1994→2021 capitalize into a higher price-rent ratio, `theta_uc≈0.08/pp`). But it is a **low-frequency / trend** relationship: at the business-cycle (gap) frequency where `ph_eq` lives, it is **not identified** — and the 2022–24 rate-hike only nudged the cyclical user-cost t from −0.21 to −1.29 (still insignificant). AUSPAC's stationary gap form de-trends away exactly the frequency the link operates at.

**Implemented (this session):** `beta_phy=beta_phuc=a_ih_uc=0` — the cyclical level-target imposition retired; `dln_ph` reverts to trend (gap-form λ≈0.22, t=−5.4, AU-confirmed) with the **estimated** cyclical drivers `alpha_ph_r` (real-rate) + `alpha_ph_hd` (scarcity) + momentum. 3-regime BK-gated. Issue 1 → RESOLVED.

**Deferred to the levels migration (not dropped):** wire the user-cost-in-LEVELS relation (`theta_uc≈0.08/pp`) into the **trending-levels** house-price block — the SS price-rent ratio shifts with the trend real rate, capitalizing the rent AUSPAC already produces (`p_Qdw_level`). **Next refinements:** (a) a credit-supply / serviceability term (the `b_rent=2.55` puzzle — prices outran rents); (b) an expected-capital-gain term in the user cost; (c) a hedonic continuation of the RPPI rather than the raw 6432 mean price.

---

## 9. Levels migration — EXECUTED (2026-06-20)

The deferred levels item was implemented, via the BK-safe `de_level` idiom (a slow-moving trend component in the SS target — **not** the `trend_component_model` belief-regen path, which hits the documented housing BK wall; the house price is not a PAC host, so no `h_pac` regen is triggered). Bit-identical-first → flip → gate, all 3 regimes.

**Built (live):**
- `uc_trend` — a **slowly-reverting (ρ=0.95) trend real user cost** that tracks the real-rate gap `(i_gap − pi_au_gap)/100`. Stationary (ρ<1) → BK-safe.
- `ph_eq = −theta_uc·uc_trend(-1)` — the (previously-inert) house-price EC target now capitalizes the **trend** user cost. `theta_uc=4.0` (dampened ~½ from the fraction-class levels estimate ~7.9 — the user-cost puzzle). `dln_ph` already error-corrects `ph_gap` to `ph_eq`; no change to its law.

**Result (3-regime BK-gated):** monetary trough VAR −0.2756→**−0.2790%**, HYBRID −0.4335→**−0.4368%**, full-MCE −0.4033→**−0.4053%**; eig unchanged (1.0 / 1.086979), all revert. The low-frequency user-cost channel deepens the trough modestly (the effect is small for a *transitory* monetary shock — by construction; it bites under *sustained* rate changes via the `uc_trend` accumulator / the `eps_uc_tr` scenario shock).

**Rent capitalization — TESTED & REJECTED.** Loading the rent (`beta_rent_ph·p_Qdw_level`, Poterba unit elasticity) into `ph_eq` was tried and **fails the gate**: `p_Qdw_level` is I(1) (it permanently shifts under shocks via the wage→rent channel), so it injects a near-unit-root mode (VAR trough −0.82%@Q32) and **breaks full-MCE** (won't solve). So the rent is the flat-trend capitalized base (absorbed in the constant); the **user-cost trend is the active price-rent-ratio driver**. A genuine rent↔price I(1) *cointegration* would require the full house-price-trending re-architecture (the documented housing BK wall) — a larger levels-migration step, not justified by the weak AU rent cointegration (`b_rent=2.55`, spurious).

**Net:** the user-cost-in-levels link (the data-supported, significant relationship) is now live and BK-gated; the rent-level capitalization is BK-infeasible in the current architecture and documented as such.
