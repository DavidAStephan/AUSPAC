# What Appears MISSING from AUSPAC — Notes vs the AU Domestic Peers (MARTIN, RBA-DSGE)

*Produced 2026-06-23 by a targeted 5-agent gap audit (per `research/comparators/AU_DOMESTIC_MODELS_GAP_AUDIT_INSTRUCTIONS.md`, §8 lighter run). Five dimension agents each gap-found against MARTIN/RBA-DSGE and adversarially self-verified every candidate against the CURRENT `dynare/au_pac.mod` (HEAD `f1b51e0`) + `research/MODEL_HISTORY_AND_FINDINGS.md`, defaulting to already-present/rejected unless the absence was confirmed in the file. The four highest-materiality genuine-gap claims (live budget `w_G`, the Taylor-rule activity term, the fixed TFP trend, the fixed-ratio DSR) were spot-checked line-by-line against the model file.*

This is the AU counterpart to `research/comparators/REFERENCE_MODELS_GAP_AUDIT_2026-06-15.md` (European refs only). The AU peers — PEER-B (Treasury 2021), MARTIN (RBA, Ballantyne et al. 2020), RBA-DSGE (Rees-Smith-Hall RDP 2015-07) — are the most structurally analogous models in existence (small open commodity economy, floating AUD, inflation-targeting RBA), and had never been audited. As scoped, the yield is **focused, not broad**: AUSPAC already matches the European refs and exceeds them on industries, so the *new* AU-peer findings concentrate in fiscal, the unemployment-centric policy rule, and a stochastic supply trend — most else is already present, gated, or correctly AU-rejected.

---

## 1. Executive summary

- **The single biggest AU-peer gap is PEER-B's live government budget — and it is correctly GATED, not overlooked.** AUSPAC has the *entire* PEER-B accounting structure built (`b_G` net debt, `w_G` net worth, `yf_G`/`yf_H` factor incomes, the `tau_GST`/`tau_PAYG`/`tau_CIT` tax rows, a `kappa_debt=0.05` debt-stabilising rule, even a gated sovereign-premium leg `cp_gap`) — but the whole block is report-only: `w_G` is a mechanical 0.98 AR (`au_pac.mod:2777`), not a true accumulator, and the comment confirms it "feeds nothing live". The blocker is real: a live net-debt stock is I(1), which the all-gaps model can't host without breaking the BK saddle. This is PEER-B's defining feature and AUSPAC's defining gate — **`materiality=HIGH`, but a documented "Stage 3.3" architecture decision, not a bug.** [superseded]
- **AUSPAC's live Taylor rule uses the OUTPUT gap where the entire AU canon (MARTIN) uses the UNEMPLOYMENT gap.** `i_gap` loads `beta_i*yhat_au` (`au_pac.mod:1853`, β=0.0837); MARTIN eq 16 routes policy off `−2·(U−NAIRU)` plus a `Δ²(U−U*)` speed-limit term, in a `Δi` partial-adjustment form. AUSPAC now *has* a NAIRU (`u_star_gap`), so the swap is mechanically feasible — but the activity leg is already near-nil (β·`yhat_au` ~100× smaller scale than the inflation term), so a faithful adoption is a *re-estimate*, not a like-for-like channel swap. The `Δi`-smoothing form itself is already present (`lambda_i=0.9576`, heavier than PEER-B's 0.7). **`materiality=MED`, the cleanest "AU-canonical alignment" item.**
- **The one genuinely new, cheap, BK-safe win: a stochastic/drifting productivity (TFP) trend.** AUSPAC's productivity trend is a *fixed scalar* (`g_tfp=0.22`, `au_pac.mod:1074`); MARTIN both run a stochastic, time-varying-drift, Kalman-filtered labour-productivity trend. A productivity-slowdown narrative is currently impossible to run. Promoting `g_tfp` to an exogenous AR(1)/random-walk trend (mirroring the existing `u_star_gap`/`h_star_gap` trend objects) is additive and BK-safe. **`materiality=MED` for forecasting/scenario use; the highest-value *new* item.**
- **The remaining genuine gaps are all balance-sheet STOCK or relative-price items that are BK-gated or AU-unidentifiable** — a time-varying household debt stock (MARTIN; DSR currently uses a *fixed* debt/income ratio `d2y_ss`), a household LVR/collateral credit-constraint channel (MARTIN; the wealth channel already proxies most of it), an internal traded/non-traded relative-price reallocation margin (RBA-DSGE; but AU rejects *every* relative-price elasticity — all `gamma_*` calibrated, `lambda_toti=0`), and an explicit net-wealth/income cointegrating ratio + closed saving loop (PEER-B A-M; blocked by the gap-vs-levels architecture). None is a simple oversight.
- **Most "missing fiscal/wealth/sovereign" items are NOT gaps — same verdicts as the European audit, and the AU peers don't force a different call.** Financial-wealth→consumption (super-dominated, wrong-signed), the sovereign-risk premium (`cp_gap` spec built but gated; AU AAA/floating), behavioural Okun, hysteresis, and direct ToT→consumption were all tested-and-rejected on AU data or deliberately gated. Imposing them would be unfaithful to AU data.
- **AUSPAC EXCEEDS all three AU peers on the same axes it exceeds the Europeans, plus several AU-native ones:** industry/sector disaggregation + I-O VA bridge + GDP=ΣVA, the mining fixed-factor triad (rent share / decreasing returns / depletion — richer than PEER-B's calibration), the *two-sided* cash-flow channel (borrower DSR + saver deposit-income), the 3-way income-source MPC split, the foreign-ownership GNI wedge, and three switchable expectation regimes.
- **One-line takeaway:** *Against the AU peers the real go-forward items are (i) PEER-B's live budget — already fully built, gated behind the I(1)-debt/BK wall; (ii) routing the Taylor rule off the U-gap (a NAIRU now exists) as the AU-canonical form; and (iii) one cheap new win — a stochastic TFP trend for supply-slowdown scenarios. Everything else is already present, correctly AU-rejected, or gated behind the same stock-flow/levels re-architecture the European audit identified.*

---

## 2. Genuine gaps, ranked

Ranked by materiality × breadth (number of the three AU peers carrying the feature).

### Theme A — Fiscal / government budget (PEER-B's core; HIGH but GATED)

**A1. No live government budget constraint / debt-feedback** *(materiality: HIGH; refs: PEER-B — its defining feature; breadth 1 of 3, but the single most material)*
- **What it is:** PEER-B closes `G + (r−g)B = T^K + T^C + T^N` with an enforced intertemporal constraint. AUSPAC has every accounting piece — `b_G` (net debt), `w_G` (net worth), `yf_G`/`yf_H`, the three tax-rate rows, and a `kappa_debt=0.05` debt-stabilising transfer rule (`tau_G`, `au_pac.mod:2759`) — but the block is report-only: `w_G = 0.98*w_G(-1) + 0.02*w_G_ss + b_G` (`au_pac.mod:2777`) is a mechanical mean-reverting AR, not a true `B_t = B_{t-1}(1+r) + deficit` accumulator, and the comment states it "feeds nothing live". No live multiplier feedback; no Ricardian-non-equivalence *via the budget* (the after-tax-income channel itself IS live — see §3). [superseded]
- **Why it's gated, not an oversight:** a live net-debt stock is I(1); the all-gaps/de-drifted model can't host it without breaking the BK saddle (the documented "Stage 3.3"). The same wall the European audit flagged for the live NFA closure.
- **Recommendation: CONSIDER as the headline go-live target, but only with the I(1)-stock re-architecture.** Relax the `w_G` 0.98-AR to a true accumulator stabilised by `kappa_debt`; re-point the swing instrument to the PAYG rate (`tau_PAYG`, PEER-B's choice and the channel that already reaches consumption); add PEER-B's `Δ(debt-gap)` rule term (see §3 partials). Prerequisite is BK-feasibility under a bounded debt stock. **Highest materiality, but the most architecture-heavy.**

### Theme B — Monetary policy rule (the AU-canonical form; MED)

**B1. Policy rule keyed on the OUTPUT gap, not the UNEMPLOYMENT gap** *(materiality: MED; refs: MARTIN + PEER-B; breadth 2 of 3)*
- **What it is:** the live rule `i_gap = lambda_i*i_gap(-1) + (1−lambda_i)*(alpha_i_live*pi_au_gap(-1) + beta_i*yhat_au(-1))` (`au_pac.mod:1853`) uses the *output* gap `yhat_au` (β=0.0837). MARTIN eq 16 replaces the output gap with the U−NAIRU gap: `i* = r* + π + (π−π*) − 2(U−U*)`. AUSPAC's `u_gap`/`u_star_gap` exist (and already drive wages, consumption, prices, housing) but never enter the rule — the U-centric spine is complete *except* at the policy node.
- **Why it matters / the caveat:** the U-gap rule is the Australian canon and completes the unemployment-centric transmission spine. But the existing activity leg is already near-nil (β·`yhat_au` is ~100× smaller-scale than the inflation term), so a literal channel swap inherits the same near-nil response — a faithful adoption requires *re-estimating/rescaling* the U-gap coefficient, not just substituting the regressor.
- **Recommendation: CONSIDER** swapping `beta_i*yhat_au` → `beta_u*u_gap`, re-estimated jointly. Completes the AU-canonical rule; ties into the Fix-C belief-rate work. Note: the `Δi`-smoothing form is **already present** (`lambda_i=0.9576`, even heavier than PEER-B's 0.7) — SKIP that.

**B2. No `Δ²(U−U*)` speed-limit / momentum term in the rule** *(materiality: LOW–MED; refs: MARTIN eq 16; breadth 2 of 3)*
- MARTIN's `Δi = 0.3(i*−i_{t-1}) − Δ²(U−U*)` adds a response to the *change in the change* of the U gap (a forward-leaning speed-limit). AUSPAC's rule has no `Δ` term and no U second-difference.
- **Recommendation: CONSIDER only if B1 is adopted** (the term presupposes U is already in the rule); otherwise SKIP — it has no anchor variable and its first-order (smoothing) effect is already captured by `lambda_i`.

### Theme C — Supply trends (one cheap new win)

**C1. Productivity (TFP) trend is a fixed scalar, not a stochastic drifting trend** *(materiality: MED for forecasting/scenarios, LOW for monetary IRFs; refs: PEER-B + MARTIN; breadth 2 of 3; NEW — not in the §7 priors)*
- **What it is:** AUSPAC pins productivity to BGP constants — `g_tfp=0.22`, `g_prod=g_tfp/(1−alpha_k)=0.40` (`au_pac.mod:1074-1076`) — feeding potential output deterministically. PEER-B (eqs A2.9/A2.10) and MARTIN run labour-augmenting productivity as a *stochastic trend with time-varying drift*, state-space/Kalman-identified. AUSPAC therefore cannot run a productivity-slowdown narrative (a first-order recent-AU and OECD policy concern).
- **Recommendation: CONSIDER — the highest-value, cheapest, BK-safe new item.** Promote `g_tfp`/`dln_tfp` to an exogenous stochastic trend (`eps_tfp_trend`) mirroring the existing `u_star_gap`/`h_star_gap` AR(1) trend objects: additive, level-safe, enables supply-side scenarios MARTIN support and AUSPAC can't.

### Theme D — Household balance-sheet stocks (genuine, but BK-gated)

**D1. No time-varying household debt STOCK with amortization** *(materiality: MED; refs: MARTIN; breadth 1 of 3)*
- The cash-flow channel `DSR_gap` (`au_pac.mod:2837`) scales the mortgage-rate gap by a *constant* implied debt-to-income ratio `d2y_ss=5.91` (= 4× annual D/Y 1.48) — so the debt-servicing drag moves only with the *rate*, never with a changing debt *level*. MARTIN treats debt-servicing strength as a function of an evolving debt stock. No `ln_D_h`/debt-stock/new-lending/amortization state exists.
- **Recommendation: CONSIDER a gated RBA-E2 debt-stock + new-lending-flow accumulator** feeding a time-varying D/Y into `DSR_gap`, **only if BK-feasible** — an I(1) debt stock risks the same all-gaps saddle break as A1. SKIP a naive level-stock turn-on. The first-order rate effect is already carried.

**D2. No household LVR / collateral credit-constraint channel** *(materiality: LOW–MED; refs: MARTIN; breadth 1 of 3)*
- No `LVR`/collateral/borrowing-constraint term anywhere; the only financial accelerator is the *business*-credit `lev_nfc_gap`→corporate-spread leg. MARTIN/the RBA transmission note describe a collateral channel where lower house prices reduce credit access and amplify the consumption response.
- **Recommendation: CONSIDER only a reduced-form household-leverage gap** that amplifies consumption when `ph_gap<0` (collateral squeeze), gated like the NFC accelerator; SKIP a full occasionally-binding constraint (incompatible with the linear all-gaps PAC architecture). The RBA's own note treats this as largely subsumed by the wealth channel, which **is** present (`wealth_gap`→`c_hat`).

### Theme E — Production margins & wealth target (genuine, but AU-unidentifiable / levels-gated)

**E1. No internal traded / non-traded relative-price reallocation margin** *(materiality: MED for Dutch-disease scenarios, ~nil for monetary IRFs; refs: RBA-DSGE; breadth 1 of 3)*
- RBA-DSGE centres on `ŷ_j = −ζ·p̂_j + dfd` (ζ=0.8 CES): sector relative prices reallocate domestic demand across non-traded/non-resource-traded/imports. AUSPAC captures the *external* traded margin (RER elasticities `gamma_x`/`gamma_m_ne`/`gamma_m_e` on `s_gap`) and has sector VA deflators, but has no *internal* relative-price elasticity reallocating domestic demand between sectors — the industry split is by VA production, not a relative-price-substitutable expenditure bundle.
- **Recommendation: CONSIDER (tempered)** a small relative-price term on non-mining-market demand keyed to `(piQ_dom − pi_Q_m)` — **but** note the strong precedent that AU cannot identify *any* relative-price elasticity (every `gamma_*` is calibrated; `lambda_toti=0`); it will likely land calibrated-small or data-rejected.

**E2. No explicit net-wealth/income ratio target + closed saving→wealth loop** *(materiality: LOW–MED; refs: PEER-B A-M; breadth 1 of 3)*
- PEER-B's `log C* = β1 + log Y^NP + β3·(VW^H/Y^NP) + β4·(VW^NH/Y^NP) + β5·R` error-corrects to *non-property income × wealth-to-income ratios*, with an implied stationary net-wealth/income ratio ϖ and a closed accumulation identity. AUSPAC's `c_hat` (`au_pac.mod:1734-1740`) has all the *marginal* pieces additively — income-ratio `yh_ratio_hat` (unit-elastic, a_c_yh=0.419), housing wealth `wealth_gap` (a_c_w), income-source MPCs, the rate (a_c_i) — and `wealth_gap` is built explicitly as TWR = housing + financial + external. What's genuinely absent: a single *cointegrating wealth/income RATIO* attractor and a *closed* saving→wealth→consumption identity (`s_H_gap`/`fwstock_gap` are explicitly report-only leaves). [superseded]
- **Recommendation: SKIP for production / CONSIDER only under the levels migration.** A true ϖ ratio needs a wealth-accumulation identity in levels — BK-infeasible in the current gap architecture (the same ceiling the levels-conversion work documents). The additive composite is the deliberate, faithful AU replication of PEER-B's marginal channels; only the long-run stock-flow consistency is missing.

---

## 3. Partial / could-strengthen (present in reduced form)

These are `partial-present` — the mechanism exists, often economically equivalent. The realistic "consider" candidates beyond §2.

**Fiscal**
- **Debt-rule refinement (PEER-B eq 15).** AUSPAC's `kappa_debt` rule (`au_pac.mod:2759`) carries only the *level* debt-gap term; PEER-B's `Δτ = −0.007(B−B*) − 0.12·Δ(B−B*)` adds a *difference* term (which PEER-B reports materially improves rule performance) and swings the **PAYG income-tax rate**, not transfers. **Consider** adding the `Δ(debt-gap)` term and re-pointing the swing instrument to `tau_PAYG` — but only meaningful once A1 is live.
- **Tax disaggregation as rate×base revenue identities.** AUSPAC has the three dominant AU taxes (GST/PAYG/CIT) as exogenous AR(1) *rate* gaps + a resource-CIT/royalty satellite; PEER-B has five categories each as effective-rate × base. **Skip (mostly)** — the two extra minor categories and rate×base identities only matter once the budget is live.
- **Public capital → productive capacity.** `ln_K_g` PIM exists (`au_pac.mod:1990`) but is a report-only leaf (non-market VA measured at cost). **Skip** unless public-capital productivity becomes a research question.

**Households / consumption** (all confirmed already-present or exceeds; listed so the reader sees they were checked)
- **Ricardian non-equivalence (the PEER-B headline)** is **already-present**: a PAYG tax change moves consumption via `a_c_PAYG·tau_PAYG_gap` in `c_hat` and `−alpha_PAYG·Δ(tau_PAYG_gap)` in `dln_c_star_bar`, plus the high-MPC transfer leg `b_HtM_tr` — a debt-financed tax cut stimulates C with no future-tax internalisation. **Skip.**
- **Real cash-rate in equilibrium consumption (PEER-B β5·R)** is already in `c_hat` via `a_c_i·i_gap` (target placement matches PEER-B); the SR Euler real-rate `alpha_c_r` was deliberately demoted (D1, =0). **Skip.**
- **Income split & Tobin-Q-for-consumption (housing wealth)** — AUSPAC *exceeds* PEER-B (3-way income-source MPC split; housing-wealth→`wealth_gap`→`c_hat` is the PEER-B VW^H route). **Skip.**

**Labour / supply trends**
- **Demographic "Three-Ps" decomposition (PEER-B).** AUSPAC's `dln_pop_bar` is a single exogenous AR(1) (`au_pac.mod:2817`) with no working-age/migration/cohort split. PEER-B keeps cohorts off-model (OLGA) too, so this is near-parity. **Skip** — cohort demographics are an OLGA-class satellite, out of scope for a quarterly PAC core.
- **Sector-specific wages + labour-mobility friction (RBA-DSGE §2.1).** AUSPAC has a single aggregate wage Phillips; the only cross-sector wage term `kappa_spill·share_n_m` is empirically insignificant (≈0). **Skip** — AU data already rejects the mining-wage-spillover channel.
- **Industry-specific fixed factors (PEER-B: ag land, housing land).** AUSPAC's *mining* fixed-factor triad (rent share / decreasing returns / depletion) is rich (arguably exceeds PEER-B); ag/housing-land fixed factors are thin/implicit. **Skip** (ag is a thin statistical branch; housing-land trend is implicitly in `dln_pop_bar`→`hd_gap`).

**Monetary**
- **Optimal-control / squared-loss policy option (PEER-B p.38).** A scenario/forecasting facility (minimise squared inflation gap + squared U gap + squared Δi), not a transmission feature; its first-order smoothing effect is already in `lambda_i`. **Skip** — out of scope for a transmission/IRF model (relevant only if a policy-design facility is ever wanted).

---

## 4. Considered & deliberately NOT done (so nothing looks overlooked)

These were **tested-and-rejected on AU data** or **deliberately gated** — presenting them as gaps would be unfaithful. The AU peers carry several of these, but the AU data does not support imposing them:

- **Live debt dynamics / financing block** (PEER-B's core): report-only by design; the live I(1) net-debt stock breaks the all-gaps BK saddle. The rule scaffold (`kappa_debt`, `cp_gap`) is built; "Stage 3.3" is the documented gated next step (= §2 A1).
- **Sovereign / country-risk premium** (`cp_gap = −phi_db(w_G−w_G_ss) − phi_df·b_G`, `au_pac.mod:2926`): the spec **is** built but gated; the AU estimate is wrong-signed (global cycle dominates) and AU is AAA/low-debt/floating-AUD. Both ECB-BASE and FR-BDF also omit it.
- **Financial-wealth → consumption** (`alpha_c_fw`): rejected, t=−0.2 *wrong sign* — AU household financial wealth is superannuation-dominated (illiquid, MPC≈0). The housing leg is the identified AU wealth channel and is live. (PEER-B's net-wealth/income *ratio target* is a different object — see §2 E2, levels-gated.)
- **Behavioural Okun** (a structural U=f(Y) equation): rejected — AU LR multiplier −2.4 implausible → kept as identity + belief-VAR coefficient (mirrors FR-BDF E-SAT). MARTIN's U-centricity is otherwise replicated everywhere except the policy node (§2 B1).
- **Hysteresis / scarring** (`lambda_hyst>0`): rejected — AU estimate wrong-signed, breaks LR-neutrality.
- **Strong Taylor principle** (`alpha_i>1`): MARTIN *impose* a >1 inflation response "given the difficulty of estimating reaction functions"; AUSPAC *estimates* `alpha_i=0.30` and STRONG_TAYLOR (1.04) was rejected (mutes the monetary IRF ~25×). Deliberate estimate-vs-impose philosophy difference; nominal determinacy is carried by the `pibar_au` anchor. *(Documented tension, not a gap — noted for the user: if policy-carried determinacy is ever wanted, the AU canon imposes rather than estimates.)*
- **Direct ToT → consumption** (`lambda_toti=0`): rejected (drifts the level); the income route via `prop_H` is the live form.
- **Internal relative-price elasticities** (RBA-DSGE Dutch-disease margin): AU cannot identify *any* relative-price elasticity — every `gamma_*` is calibrated. Imposing the RBA-DSGE CES reallocation would be a calibration, not an estimate (§2 E1).
- **Foreign Taylor rule / linked country block** (RBA-DSGE): intrinsic to a 2-country setup; AUSPAC's exogenous AR(1) foreign block (single world-demand aggregate + China-in-commodity-price) is a deliberate single-country replication.
- **Stochastic-trend wealth/saving identity** (PEER-B A-M ϖ): BK-infeasible in the gap formulation; addressable only under the user-gated levels migration.

*Correction surfaced during the audit:* RBA-DSGE uses **Rotemberg** quadratic price-adjustment, not Calvo (a prior-note assumption); AUSPAC's estimated PAC/ECM Phillips curves are a different but equally micro-disciplined rigidity.

---

## 5. Where AUSPAC EXCEEDS the AU peers

AUSPAC is "ECB-MC-like + AU industries", and several layers are richer than any of the three AU peers:

- **Industry/sectoral disaggregation** — mining / non-mining-market / non-market / agriculture / dwellings quasi-industry, I-O VA bridge, GDP = exact sum of sector VAs, sector-specific gaps. None of MARTIN/RBA-DSGE carries this depth (RBA-DSGE's traded/non-traded split is coarser; PEER-B's per-industry CES is weaker).
- **Mining fixed-factor triad** — rent share `s_rent_m=0.50`, decreasing returns to reproducible mining capital `kappa_qk_m=0.51`, explicit depletion `dep_m`, capital-augmenting mining TFP, distributed time-to-build, resource-fiscal CIT/royalty satellite. Richer than PEER-B's fixed-factor calibration; absent from MARTIN.
- **Two-sided cash-flow channel** — borrower debt-service drag (`DSR_gap`) *and* the saver deposit-income offset (`dep_inc_gap`, `dep2y_ss=3.19`), exactly MARTIN's two-sided framing but built as an explicit symmetric pair, both AU-estimated.
- **3-way income-source MPC split** (labour `b_HtM` / transfer `b_HtM_tr` / property `b_HtM_pr`) — PEER-B folds property income into wealth; AUSPAC disaggregates more finely.
- **Foreign-ownership GNI wedge** (`inc_out_gap`, `phi_fo=0.70`) — the large-foreign-mining-ownership channel, isolated; no AU peer carries it explicitly.
- **Three switchable expectation regimes** (VAR / HYBRID / MCE via one `-DREGIME` switch), all bounded/determinate — a cleaner regime infrastructure than RBA-DSGE's single fixed forward-MCE or MARTIN's fixed reduced-form expectations.

---

## 6. Suggested next steps (prioritised shortlist)

1. **(Cheap, new, do first) Promote the TFP trend to a stochastic drifting trend (§2 C1).** Make `g_tfp`/`dln_tfp` an exogenous AR(1)/RW trend mirroring `u_star_gap`/`h_star_gap`. Additive, BK-safe, unlocks productivity-slowdown scenarios MARTIN support. Highest value-per-effort.
2. **Route the Taylor rule off the U-gap (§2 B1).** Swap `beta_i*yhat_au` → `beta_u*u_gap` (a NAIRU now exists) and re-estimate the coefficient — the AU-canonical MARTIN form; completes the unemployment-centric spine. Optionally add the `Δ²(U−U*)` speed-limit term (B2). The `Δi`-smoothing form is already present.
3. **(Gated, ratify first) Live government budget (§2 A1)** — the single biggest structural AU-peer item, fully built but report-only. Relax `w_G` to a true accumulator + PEER-B's `Δ(debt-gap)` rule on the PAYG rate. Requires the I(1)-debt/BK re-architecture; pursue only with concrete demand for live fiscal multipliers (shares the wall with the gated NFA closure).
4. **(Gated, scenario-driven) Household debt stock + LVR channel (§2 D1/D2)** — a time-varying D/Y feeding `DSR_gap` (replacing fixed `d2y_ss`) + a reduced-form collateral amplifier; both balance-sheet-stock items, BK-feasibility-checked, for a household-debt/financial-stability scenario.
5. **(Low priority / likely calibrated) Internal traded/non-traded relative-price margin (§2 E1)** — only if a Dutch-disease scenario is wanted, and expect it to land calibrated-small (AU rejects every relative-price elasticity).

*Items deliberately omitted from this shortlist (financial-wealth→C, sovereign premium, behavioural Okun, hysteresis, direct ToT→C, strong-Taylor, the PEER-B ϖ wealth/income identity, foreign Taylor rule) are AU-data-rejected or correctly gated — see §4. The expected yield was focused, and it was: against the AU peers the new actionable surface is one cheap supply-trend win, one policy-rule alignment, and the long-gated live-fiscal block.*
