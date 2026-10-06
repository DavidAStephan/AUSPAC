# What Appears MISSING from AUSPAC — Notes vs FR-BDF, FR-BDF-update, ECB-BASE, ECB-MC, ECB-(RE)BASE

*Produced 2026-06-15 by a 32-agent orchestrated audit (inventory → 12-dimension gap-find → adversarial verify against `au_pac.mod` + `MODEL_HISTORY` → synthesis). 92 candidate features verified: 19 genuine gaps, 52 partial/reduced-form, 18 already-rejected-or-gated, 3 already-present. The three highest-value claims (WACC→investment severance, no-NAIRU, fixed inflation anchor) were independently spot-checked against the model file.*

AUSPAC has reached an ECB-MC-like core (bottom-up/identity output gap, PAC dynamics, backward-VAR expectations with hybrid/MCE regimes) and adds genuine industry disaggregation. This note separates **genuine gaps** from **already-present** and **considered-and-rejected** material, faithful to the adversarially-verified verdicts.

---

## 1. Executive summary

- **The single largest concrete bug-fix-grade gap is in business investment, not anything labelled "missing".** The live business-investment user cost (`rKB_hat`) loads only the policy-rate gap + CIT; the full WACC machinery (cost of equity, bond/lending spreads, and an already-endogenous NFC financial accelerator `lev_nfc_gap`) is built and wired — but reaches only the VA-price equation, never investment. All five reference models route financing cost into investment. **This is the highest-value alignment item (`materiality=high`) and the plumbing already exists.**
- **The labour-market block has three genuine, related holes:** no NAIRU/structural-unemployment trend (`u_gap` is just `−ln_n_level`), no labour-force participation, and no hours-per-worker margin. These are real (not rejected, not gated) and Australia-relevant (RBA tracks a time-varying NAIRU ~4.5%; COVID participation/hours swings were first-order). The NAIRU build is the cleanest labour-market win.
- **The prices block has one high-materiality gap: no endogenous inflation-anchoring rule.** `pibar_au` is a pure AR(1) to a *fixed* constant with no feedback from realized inflation, and the Taylor coefficient is sub-1 (`alpha_i=0.30`) — so persistent inflation surprises (2022–23 AU CPI) can never de-anchor expectations. A small lagged-realized-inflation blend is low-risk and would make the nominal core behave plausibly.
- **The term-structure / financial block has two clean, cheap, ECB-canonical gaps:** the term premium `tp` is a pure AR(1) with no cyclical (expected-output-gap) loading and no US/foreign term-premium spillover. For a small open economy whose 10Y co-moves with US Treasuries, the foreign-TP spillover is the most empirically defensible addition.
- **Most "missing wealth/SFC/fiscal" items are NOT genuine gaps — they are correctly data-rejected or deliberately gated.** Financial-wealth→consumption, NFA→consumption closure, sovereign risk premium, and live debt feedback were all *tested and rejected on AU data* (super-dominated illiquid financial wealth; AAA/low-debt/floating-AUD sovereign) or are BK-unsafe. Imposing the euro-area structure here would be *unfaithful to AU data*, not an improvement.
- **AUSPAC exceeds the reference family on industry/sectoral disaggregation** (mining/non-mining-market/non-market/agriculture/dwellings, commodity-content trade splits, mining time-to-build, resource-fiscal satellite) — these are AU strengths, not gaps.
- **Operational tooling is genuinely thin:** no conditional-forecasting/model-inversion interface and no shock-decomposition (both share a missing `varobs`/data layer). Useful if AUSPAC is ever to produce conditioned/BMPE-style forecasts; lower priority than economic structure.
- **One-line takeaway:** *Given AUSPAC is "ECB-MC-like + industries", the real remaining gaps are concentrated in (i) wiring the already-built WACC into investment, (ii) a labour-supply block (NAIRU/participation/hours), and (iii) an endogenous inflation anchor + cyclical/foreign term premium — almost everything else is either already present in reduced form, correctly rejected on AU data, or deliberately gated behind a stock-flow/BK re-architecture.*

---

## 2. Genuine gaps, ranked

Ranked by materiality × breadth (number of reference models that carry the feature). Only `genuinely_missing=true` items appear here.

### Theme A — Business investment financing cost (HIGHEST VALUE)

> Note: the headline investment item below is verdict `partial-present`, not strictly `genuinely_missing` — but it carries the only `materiality=high` rating in the investment block and the verdict explicitly recommends `consider` as the "highest-value investment alignment item". It is ranked first because of materiality and because all five reference families have it.

**A1. Live business user cost ignores the WACC/financing cost** *(materiality: HIGH; refs: FR-BDF, FR-BDF-update, ECB-BASE, ECB-MC, ECB-(RE)BASE)*
- **What it is:** `rKB_hat` (`au_pac.mod:1569`) loads only `i_gap` (a_rKB_i=0.242) + `tau_CIT_gap`. The live chain `rKB_hat → ib_hat → ln_ib_level_nm` therefore transmits monetary policy to investment via the *policy rate only*. The complete WACC machinery exists — `wacc` (:2143) = cost-of-equity + bond + BBB legs, each `i_10y + spread`, with the spreads `s_LB_firms`/`s_BBB` already carrying the live NFC financial accelerator (`lev_nfc_gap`, output→leverage→spread, t≈3) — but `wacc` feeds only `uc_k` (:2077), which feeds the VA-price equation `pQ_level_nm` and the *report-only* `dln_ib_star_bar`. It never reaches `rKB_hat`/`ib_hat`.
- **Why it matters for AU:** monetary tightening + credit-spread widening should cut business investment, as in all five references. Currently it cannot — the spread/accelerator plumbing is severed from investment.
- **Recommendation: CONSIDER (top priority).** Re-point `rKB_hat`/`ib_hat`'s user cost from `i_gap` to the live real `wacc` gap. Requires `h_pac_ib_nm` regen + BK re-verify. Bundle with A2/A3 below as one coordinated rewire.

**A2. Relative investment-goods price + Fisher VA-inflation severed from live investment** *(materiality: MED; refs: FR-BDF, ECB-BASE, ECB-MC)*
- `uc_k` (:2077) already contains both the Fisher expected-inflation deduction (`pibar_au`) and the relative-price term `−(pi_ib − piQ)`, but `uc_k` feeds only the VA-price + report-only trend. The live target `rKB_hat` is a pure nominal-policy-rate AR(1) (DEEP_AUDIT M4).
- **Recommendation: CONSIDER, bundled with A1** — a single coordinated rewire carries `−(pi_ib−piQ)` and the Fisher PV(piQ) into the live target alongside the WACC.

**A3. Business accelerator uses output gap, not cash-flow/final-demand `Δdf`** *(materiality: MED; refs: FR-BDF, FR-BDF-update, ECB-BASE, ECB-(RE)BASE)*
- The accelerator term `yhat_nm*b3_ib` (b3_ib=0.69, imported from wp1044) loads on the non-mining *output gap*, not the FR-BDF-update chain-linked final-demand-net-of-investment (`Δdf`). No `df_gap` regressor exists; no liquidity-constrained share.
- **Why it matters (modestly):** the AU business-inv PAC was *data-rejected* (R²<0 across all strict-PAC configs) so `b3_ib` stays calibrated either way; a `Δdf` regressor would mainly cut the endogeneity FR-BDF-update flags + give the share a cash-flow reading.
- **Recommendation: CONSIDER (cheap, modest gain).** Build a `df` regressor (C+IH+G+X, ABS 5206), load `b3_ib` on `Δdf`.

### Theme B — Labour-market supply block (HIGH-VALUE, genuine)

**B1. No NAIRU / structural unemployment** *(materiality: HIGH; refs: all five)*
- **What it is:** the only unemployment object is the identity `u_gap = −ln_n_level` (:2015); there is *no* u-level, no trend/equilibrium rate it reverts to, and potential output `dln_y_star_nm` carries no trend-NAIRU term (ECB-MC's `log(1−DE_T_R_LUN/100)`). No `nairu`/`u_star`/`u_bar` object anywhere.
- **Why it matters for AU:** the RBA's time-varying NAIRU (~4.5%) is a live policy object; a trend-NAIRU lets the wage-Phillips slack term load a genuine u-gap (actual minus u*) rather than `−ln_n_level`, and lets potential carry trend unemployment.
- **Recommendation: CONSIDER — the cleanest ECB-BASE/ECB-MC alignment win and the highest-value labour gap.** A trend-NAIRU/NAWRU state (Okun + AR(1) trend).

**B2. No labour-force participation block** *(materiality: MED; refs: FR-BDF, FR-BDF-update, ECB-BASE, ECB-MC)*
- The labour force is proxied entirely by exogenous population trend `dln_pop_bar` (`ln_LF_gap=0`); no participation rate, no discouraged-worker feedback, no ECM to trend participation. Documented design choice, not tested-and-rejected.
- **Why it matters:** AU participation is materially cyclical (COVID/post-COVID swings).
- **Recommendation: CONSIDER — pairs naturally with the NAIRU build (B1).** A `DE_R_LFP`-style ECM with discouraged-worker feedback.

**B3. No hours-per-worker (intensive margin)** *(materiality: MED; refs: FR-BDF, FR-BDF-update, ECB-BASE, ECB-MC)*
- Labour input is heads only (`ln_N_*`/`dln_n`); no hours-per-worker ECM, no hours accelerator.
- **Why it matters:** real AU cyclical channel (COVID: hours collapsed while heads held via JobKeeper). Data-heavy (ABS 6202 hours).
- **Recommendation: CONSIDER, after B1/B2 — second-order to the NAIRU/participation builds.**

### Theme C — Prices / inflation anchor (one HIGH)

**C1. No endogenous inflation-expectation anchoring rule** *(materiality: HIGH; refs: all five)*
- **What it is:** `pibar_au` (:1711) is a pure AR(1) (`lambda_pibar=0.93`) toward a *fixed* constant `pi_ss_au=0.625`, with no term in realized `pi_au`/`piQ`. With `alpha_i=0.30<1` (Taylor-principle-violating), the anchor cannot become endogenous via policy either. No de-anchoring/credibility variable.
- **Why it matters for AU (most material prices gap):** with sub-1 Taylor AND a fixed anchor, the model has *no* realized-inflation feedback into expectations — persistent inflation surprises (2022–23) can never partially de-anchor. The ECB-MC/BASE partial-adjustment rule (ρ≈0.25, ω≈0.4: π^e chases lagged realized + target) is a small low-risk addition.
- **Recommendation: CONSIDER (carefully).** Add a small lagged-realized-inflation blend weight; *test determinacy/IRFs* because it interacts with the sub-1 Taylor coefficient. NB the existing `eps_pibar_au` drift shock already proxies some anchor movement, and AU expectations stayed well-anchored — so the data payoff is real but bounded.

### Theme D — Term structure / financial spreads (cheap, ECB-canonical)

**D1. Term premium has no cyclical (expected-output-gap) loading** *(materiality: MED; refs: ECB-BASE, ECB-MC, FR-BDF, FR-BDF-update)*
- `tp` (:2107) is a pure univariate AR(1); `i_10y = pv_i + tp + eps_10y`. A monetary/output shock moves the long rate *only* via the EH PV, not via `tp`. All four refs load `tp` on the (expected) output gap; ECB keeps this counter-cyclical factor even in full-MCE.
- **Recommendation: CONSIDER.** Add `tp += beta_tp*E[yhat]` — but wire it on the **lagged/VAR-expected** gap (the existing belief companion), *not* a fresh forward jumper: ECB keeps `tp` VAR precisely because a forward-gap TP is resonant. BK-safe that way. Medium because AU mortgage transmission runs mostly off the cash rate (`omega_lh=0.88`), so this affects the firm/WACC long-rate leg.

**D2. No US/foreign term-premium spillover into the domestic long rate** *(materiality: MED; refs: ECB-BASE, ECB-MC)*
- `tp`/`i_10y` have no foreign-long-rate argument. The only foreign-rate objects (`ibar_us`, `i_us`) feed the UIP differential (`pv_i_uip` → `s_gap`), not the domestic term premium.
- **Why it matters:** for a small open economy whose 10Y co-moves strongly with US Treasuries, this is the most empirically defensible term-structure addition.
- **Recommendation: CONSIDER.** `tp += beta2_tp*(i_us_10y − domestic-implied)`; needs a US 10Y/term-premium exogenous series.

**D3. WACC uses i_10y; no separate 5-year corporate rate** *(materiality: LOW; refs: FR-BDF-update, ECB-MC)*
- Every WACC leg anchors to the single 10Y EH PV; no duration-matched intermediate yield.
- **Recommendation: SKIP** — second-order vs the short-vs-long composite fix; the 10Y-vs-5Y duration bias is small.

### Theme E — Trade / commodity (genuine but mostly low-materiality for AU)

**E1. No synthetic energy (oil + natural gas) index** *(materiality: LOW; refs: FR-BDF-update)*
- Energy is oil-only (`p_oil_usd_level = lag + dln_pcom`); no natural-gas/LNG price, no calorific combination.
- **Recommendation: SKIP** — a euro-area post-2022-gas device; AU retail energy is regulated electricity + petrol, `delta_energy_pm` came out t=0.51 insig.

**E2. No nonlinear (absolute-change) oil pass-through into the consumption deflator** *(materiality: LOW; refs: FR-BDF, FR-BDF-update)*
- All energy/oil pass-through is log-linear growth-rate; FR-BDF eq 80 uses the *absolute* change. NB the linear oil term is itself already zeroed (`gamma_oil=0`, AU OLS wrong-signed).
- **Recommendation: SKIP** — unlikely to identify on AU quarterly data; would risk re-introducing the wrong-signed term.

**E3. No import content of exports in the export deflator** *(materiality: LOW; refs: FR-BDF, FR-BDF-update)*
- The export deflator target embeds no import-price content (VA-price + commodity-in-AUD only).
- **Recommendation: SKIP** — for a commodity price-taker, world-commodity-in-AUD *is* the correct foreign-cost driver; the import-content channel matters for manufacturing exporters (France), not AU.

### Theme F — Operational tooling (genuine, shared dependency)

**F1. No conditional/scenario forecasting + model-inversion** *(materiality: MED; refs: all five)*
- The model-inversion include is a dead hook (`model-inversion-setup.inc` does not exist); no `varobs`/`estimation()`/`forecast()`/`conditional_forecast`. Production driver is `stoch_simul` only.
- **Recommendation: CONSIDER** — the main operational-forecasting capability AUSPAC lacks; needed for BMPE-style conditioned forecasts. Lower priority than economic structure; requires re-adding a `varobs`/data layer.

**F2. No shock-decomposition / historical decomposition** *(materiality: MED; refs: all five)*
- No `shock_decomposition`/`shock_groups`/`historical_decomposition`; requires smoothed shocks from a data-conditioned run (impossible without F1).
- **Recommendation: CONSIDER, bundled with F1** — comes essentially for free once the inversion data layer exists; valuable for narrating AU drivers (commodity vs domestic vs policy). Do not pursue standalone.

### Theme G — Multi-region / multi-country (intrinsic to EA tools)

**G1. No intra/extra-region trade partition** *(materiality: LOW; refs: ECB-MC, ECB-BASE, ECB-(RE)BASE)* and **G2. No multi-country block architecture** *(materiality: LOW; refs: ECB-MC)*
- AUSPAC splits trade by *commodity content* (resource/non-resource, energy/non-energy) and uses a single world-demand aggregate + China-in-the-commodity-price; the foreign block is standalone exogenous AR(1) laws.
- **Recommendation: SKIP both** — geographic intra/extra split is a currency-union construct with no AU analogue; the commodity-content split is the economically correct AU disaggregation. A linked country-block suite is intrinsic to ECB-MC being a multi-country tool; AUSPAC is a single-country replication by design.

---

## 3. Partial / could-strengthen (present in reduced form)

These are `partial-present` — AUSPAC has the mechanism, often economically equivalent. Listed because they are the realistic "consider" candidates beyond Section 2.

**Households / consumption**
- **Income-source MPC split (labour/transfer/property).** Consumption carries a *combined* wage+transfer real-income gap (`wt_H_real_gap`, b_HtM=0.32) and a separate PAYG-tax drag; property income (`yf_H`) exists but is report-only and feeds nothing. *No* 3-way split with distinct MPCs. **Consider a 2-leg (labour/transfer) split** — data-feasible (ABS 5206 T20), lets a transfer shock move consumption more than a wage shock (transfers have the highest MPC). The property-income leg is the AU-rejected financial-wealth channel — skip.
- **Consumption EC anchored to income, not total wealth.** Error-corrects to a permanent-income level (`c_hat`), with housing wealth entering only additively. ECB-MC's total-wealth-stock EC is gated behind the same data/BK walls. Low priority vs documenting the income-anchored form.
- **Rule-of-thumb consumer as ad-hoc term, not a true (1−θ) two-agent aggregator.** `b_HtM=0.32` ≈ ECB θ=0.361 numerically, but does not down-weight the optimising block. Rebuilding as a true two-agent aggregator is a large re-architecture for little AU gain — **skip**.
- **DSR cash-flow / precautionary discount / consumer-credit spread** — all already present in AU-relevant form (`DSR_gap` on the variable-rate mortgage; `beta_c=0.95` high discount; DSR is the AU consumer-credit analogue). **Skip.**

**Investment**
- **Housing user cost** is a flexible-accelerator with a real-rate term, not a structured UC^H (mortgage rate + δ_H + expected house-price growth + housing tax). A direct user-cost term was *tested and rejected* (double-counts the Tobin-Q/house-price channel). **Mostly skip.**
- **CES inverted-MPK target & time-to-build** are present-different (already-present): the business target *is* a user-cost-responsive CES desired-capital level (only delta: constant vs HP-filtered share); PAC adjustment speed substitutes for one-period delivery lag (mining already has explicit distributed TTB). **Skip both.**

**Labour / wages**
- **No wage-level (wage-gap) EC in the Phillips curve.** `pi_w` is pure growth-rate; a real-wage-gap object `rw_gap` *exists* but is inert (`lambda_hyst=0`). **Consider** — loading the existing `rw_gap` pins the real wage to productivity in levels; data-light, reuses an existing object.
- **No labour-hoarding trend/gap split** — the 4th-order employment PAC already delivers persistence. **Skip.**
- **Okun present only as identity + belief-VAR coefficient** — deliberate (behavioural form gave implausible −2.4 multiplier; mirrors FR-BDF E-SAT). **Skip.**

**Prices**
- **Food sub-index is a static weighted average** (no own-lag, no wage term) but feeds the headline `pi_au` → Taylor rule. **Consider** a cheap own-lag + wage term (food = 17% of CPI). The commodity/domestic-VA channels are already present.
- **Core = consumption deflator by identity**, but `pi_c` itself is a genuine ECM-Phillips (own-lag + domestic marginal cost + import content + GST + error-correction). The substantive ECB-MC content already exists. **Skip the relabel.**
- **Govt-consumption deflator** uses economy-wide wage/productivity, not public-sector `pi_w_nmk` (which exists). **Consider (small)** swapping to `pi_w_nmk` + Baumol near-zero productivity; fix the stale `rho_pg=0` history comment.
- **Markup is implicit (constant CES dual-cost)** — economically equivalent; a report-only markup indicator could be added trivially for diagnostics. **Skip (mostly).**

**Monetary / financial**
- **Corporate rates anchor to i_10y only**, but the *mortgage* rate is already an explicit short+long composite (`i_lh`, omega_lh=0.88 cash share). **Consider** giving `i_COE`/`i_LB_firms`/`i_BBB` a short-rate weight mirroring `i_lh` — cheap (template exists), meaningfully alters WACC/investment transmission.
- **r\*/`ibar` AR(1) to a fixed constant** at `lambda_ibar=0.985` (exactly the FR-BDF ZLB-consistent persistence); only a separate terminal-rate revision shock is missing — matters only with forward-guidance machinery. **Skip for now.**
- **Taylor rule omits Δπ and output-growth terms** — a spec difference; `alpha_i=0.30` already AU-estimated, STRONG_TAYLOR rejected. **Skip; document.**
- **Equity / cost-of-equity** exists as an AR(1) spread (`s_COE` → WACC), not a dividend-discount equity *price*. Worth building only as a *bundle* with the financial-wealth/leverage upgrades (which are AU-rejected) — otherwise the AR proxy is adequate. **Skip standalone.**
- **NFC leverage** is a sign-correct, AU-estimated accelerator (`lev_nfc_gap` → spreads, t≈3) but reduced-form AR on the output gap, not a balance-sheet D/E. The missing piece (valuation denominator) needs a DDM equity stock — build only as a bundle. **Consider only if pursuing the DDM.**
- **DSR from a debt stock with amortization** — the most AU-relevant of the balance-sheet items (high, rate-sensitive AU mortgage debt) but needs RBA E2 debt-stock + new-lending flow and risks an I(1) stock in the gap model. **Consider only for a household-debt/financial-stability scenario.**
- **UIP** is live but uses the nominal *short*-rate differential and a single TWI-proxied AUD. **Consider** a real (ex-ante) long-rate differential leg — more ECB-BASE-faithful, low-effort to test; multi-currency basket is overkill for AU.

**Fiscal**
- **Revenue-side automatic stabilizers absent** (tax-rate gaps are pure AR(1)); a *spending*-side stabilizer exists (`tau_G` countercyclical, `phi_g`), but `tau_G` is report-only. **Consider** a small `alpha_tau*yhat` loading on the tax-rate processes — the cleanest ECB-faithful fiscal upgrade — but it only becomes a *budget* stabilizer once the financing block is live.
- **Tax instruments lack macro-base revenue links; cyclical transfers/benefits; live transfer/property income; live debt dynamics; govt-investment deflator; public user-cost FOC; debt-interest maturity** — all `partial-present` but **gated behind the report-only financing block going live** (Stage 3.3: true accumulator + multiplier feedback). The rule scaffold (`kappa_debt`) is already built. **Consider as a bundle, after the financing-block-go-live prerequisites.** The govt-investment *volume* split already exists; only the separate price deflator and FOC refinements are second-order — **skip those.**

**External / SFC**
- **Live NFA/current-account closure** — the full machinery exists (`tb_gap`/`nfa_gdp`/`gni_gap`) but is report-only (`kappa_nfa=0`); `nfa_gdp` permanently shifts under shocks (would break gap-reversion). **C1/C2 (a clean *bounded* live current account that feeds nothing) are the defensible part — consider, ratify first; skip C3 (NFA→consumption), AU-data-rejected.** This is the single biggest *structural* external item, but correctly gated, not overlooked. Needs ABS 5352 IIP + I(2)-boundary re-architecture.
- **Trending flow-based trade balance/NFA** (volumes already trend; the *balance* is a stationary gap) — the C1/C2 levels target. **Consider; ratify (IRF-moving).**
- **GNI / foreign-mining-ownership leg** (`inc_out_gap`/`gni_gap` built correctly, report-only) — genuine AU-relevant channel (large foreign mining ownership); **consider only as part of a ratified C1/C2 project.**

---

## 4. Considered & deliberately NOT done (so the reader knows these were not overlooked)

These were **tested-and-rejected on AU data** or **deliberately gated** — presenting them as gaps would be unfaithful:

- **Financial-wealth → consumption** (`alpha_c_fw`): rejected, t=−0.2 *wrong sign* — AU household financial wealth is superannuation-dominated (illiquid, MPC≈0). The housing leg is the identified AU wealth channel and is already live (`alpha_c_w=0.03`).
- **NFA → consumption / live external SFC closure** (`kappa_nfa>0`): gated off — `nfa_gdp` permanently shifts +5.14%@100bp, would break gap-reversion / LR money-neutrality. Spec exists (C1/C2/C3); C3 is AU-rejected.
- **Sovereign / country-risk premium** (`kappa_sov`, debt→yield): tested, `kappa_sov=−0.008` (t=−0.87, *wrong sign* — global cycle dominates); AU is AAA/low-debt/floating-AUD. Spec exists in Stage 3.2, gated off. Both ECB-BASE and FR-BDF also omit it.
- **Live debt dynamics / financing block**: the whole `tau_*`/`b_*`/`w_*` block is report-only by design (bit-identical); Stage 3.3 (true accumulator) is the documented gated next step.
- **Hysteresis / scarring** (`lambda_hyst>0`): rejected — AU estimate was *wrong-signed* (temporary tightening permanently *raised* output at Q200) and broke LR-neutrality. ECB-BASE itself runs exogenous potential.
- **Behavioural government level-EC**: data-rejected (G/Y trended +4.5pp, not mean-reverting) → coefficients calibrated.
- **Okun as a behavioural equation**: rejected (LR multiplier −2.4 implausible) → identity + belief-VAR (mirrors FR-BDF E-SAT).
- **Multi-commodity (iron ore/coal/LNG) live split**: deliberately gated to report-only — splitting the live `dln_pcom` would expand the belief-VAR state and identity-seam surface (roadmap T3.2 forbids it).
- **Energy-import-specific price elasticity**: AU cannot identify even the *generic* relative-price elasticity (`gamma_m_ne` wrong-signed → calibrated).
- **RER / NFA as long-run closure**: structurally inapplicable — AU floats and inflation-targets, so the policy rate (not the RER) is the LR closure. Correct divergence from monetary-union references.
- **Native Dynare `pac_model`/`var_expectation_model`/`trend_component_model`**: hand-rolled instead because the native operator crashes on AUSPAC's I(1) gap targets; the *economic content* (Eq-27 finite-lead recursion + VAR companions) is replicated. Tooling difference, not missing economics.
- **Anticipated/news shocks & forward guidance** and **ELB/ZLB shadow rate**: gated — the first is the terminal deliverable of the bounded-MCE re-architecture (Layer D); the second needs `occbin`/nonlinear solve (order=1 linear model can't host an OBC). AU ELB episode was brief.
- **Self-employed/employees split; minimum/negotiated-wage institution; non-price-competitiveness export term**: genuinely absent but third-order or France/EA-specific (SMIC; emerging-market variety loss). Document as known simplifications.
- **SS=0 de-drifted vs trending-SS**: the ~20pp "gaps" residual is *notational* (dd-gateway proved dynamically bit-identical); a live trending-SS flip is BK-fragile. Hybrid-ll is the documented terminal state; full ECB-MC trending-dl needs re-architecture. User-gated at Phase 4.

---

## 5. Where AUSPAC EXCEEDS the reference family

AUSPAC is "ECB-MC-like + industries", and the industry layer is a genuine strength none of the single-bloc reference models carry:

- **Industry/sectoral disaggregation:** mining / non-mining-market / non-market / agriculture / dwellings quasi-industry, with an I-O VA bridge, GDP = exact sum of sector VAs, and sector-specific gaps (`eps_q_m`, `eps_nmk`, `eps_pcom`). The F2 4-sector hybrid (market VA-Divisia residual + supply-sector gaps) is a deliberate architecture that captures supply-driven gaps a pure expenditure-Divisia flip cannot.
- **Commodity-content trade splits** (resource/non-resource exports, energy/non-energy imports) — the economically correct disaggregation for a commodity exporter, vs the EA's geographic intra/extra split.
- **Mining-specific structure:** distributed time-to-build (mean lag 7.8q), capital-augmenting TFP (`effminc`), quasi-rent cash-flow channel, resource-fiscal CIT-windfall satellite — richer than the reference business-investment blocks.
- **AU-estimated NFC financial accelerator** (`lev_nfc_gap` → spreads, t≈3 from RBA D2/F3) and **endogenized DSR cash-flow channel** on the variable-rate mortgage (the dominant AU household-credit margin) — both AU-data-driven, AU-specific implementations of channels the references carry generically.
- **International-education export channel** wired into non-market VA (supply + demand mirror) — an AU-specific cyclical slice the EA models do not isolate.
- **Three explicit expectation regimes** via one `-DREGIME` switch (VAR / full-MCE / hybrid), all bounded/determinate — a cleaner regime infrastructure than running a single fixed expectation mode.

---

## 6. Suggested next steps (prioritized shortlist)

1. **Wire the WACC into business investment (A1+A2+A3 as one rewire).** Re-point `rKB_hat`/`ib_hat` from `i_gap` to the live real `wacc` gap, carrying the already-coded `−(pi_ib−piQ)` and Fisher PV(piQ) terms; optionally load the accelerator on a `Δdf` regressor. Highest value, plumbing already built; needs `h_pac_ib_nm` regen + BK re-verify.
2. **Build a trend-NAIRU/NAWRU state (B1)**, then add participation (B2). Lets the wage-Phillips slack load a genuine u-gap and potential carry trend unemployment. Cleanest labour-market alignment; RBA-relevant. Reuse the inert `rw_gap` for a wage-level EC while there.
3. **Add an endogenous inflation-anchoring term (C1)** — a small lagged-realized-inflation blend in `pibar_au`. Low-risk *but* test determinacy/IRFs given `alpha_i<1`.
4. **Term-premium upgrades (D1+D2):** load `tp` on the *lagged/VAR-expected* output gap (BK-safe) and add a US/foreign-TP spillover. Cheap, ECB-canonical, AU-defensible.
5. **Give corporate financing rates a short-rate weight** (mirror the `i_lh` composite) — cheap, sharpens the WACC/investment transmission of cash-rate moves; pairs with step 1.
6. **(Lower priority, bundled) Operational layer:** re-add a `varobs`/data interface to unlock conditional forecasting (F1) *and* shock-decomposition (F2) together.
7. **(Gated, ratify first) C1/C2 bounded live current account** — the biggest structural external item; defer C3 (AU-rejected) and the trade+NFA I(2) atomic refactor until there is concrete demand for SFC external feedback.

*Items deliberately omitted from this shortlist (financial-wealth→C, sovereign premium, live NFA→C, hysteresis, multi-commodity live split, forward-guidance/ELB) are AU-data-rejected or correctly gated — see Section 4.*
