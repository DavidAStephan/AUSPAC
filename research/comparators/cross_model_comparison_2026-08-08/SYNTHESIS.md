<!-- model-sha1: 8e5eca8ce1626a1f44a3c8b5c117a473b3d5499f | repo-head: e675dac | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-08 -->

# Cross-model comparative read — SYNTHESIS

**What this is.** A full-model comparative deep-read of AUSPAC (compiled state, mod_sha1 `8e5eca8c`) against the four reference models — FR-BDF (wp736 **and** the 2026 update WP1044), ECB-BASE/ECB-MC/ECB-(RE)BASE (WP2315/3119/2965 incl. the ECB-MC operational code appendix), PEER-B (code-verified EViews blocks), PEER-A (equation listing) — run 2026-08-08, immediately after the theta=0 closure. Eight parallel block reads: `households.md`, `investment_capital.md`, `labour_wages.md`, `prices_inflation.md`, `trade_external.md`, `fiscal_public.md`, `monetary_financial.md`, `supply_longrun.md`, plus two reference extractions (`ecb_labour_extraction.md`, `ecb_fiscal_extraction.md`). Every closed register item was embedded in the agents' instructions; nothing below re-opens a §5 verdict or a parked §4 item — interactions are flagged as interactions.

**Nothing has been changed in the model.** This document ranks candidate work for the principal's ruling.

---

## 1. The headline: one structural theme dominates

**The income side of the household sector is severed from the rest of the model.** Five of the eight reads independently hit the same wall from different directions:

- `pi_w` and `ln_n_level` feed prices and the u-gap but **never household labour income** — `wt_H_real_gap` is an AR(1) on the output gap alone (labour F1).
- The permanent-income PV (`pv_yh`) exists with full machinery but feeds only reporting objects; the live LR consumption anchor is a distributed-lag auxiliary (households F2).
- The debt-stabilising transfer rule `tau_G` cuts transfers **no household feels** — `tr_H_real_gap` never reads it, so fiscal consolidation is costless (fiscal F2).
- The five income channels consumption does read (wage/transfer/property/deposit/DSR gaps) have no adding-up constraint, no disposable-income aggregate, and no link to the tax instruments (households F3, fiscal F5).
- Household saving accumulates into wealth at a 0.1 loading on an AR leaf; a dwelling-investment boom adds nothing to housing wealth — the wealth channel is pure revaluation (households F1).

Every reference model routes wages × employment → disposable income → consumption as an identity or near-identity, and the decisive precedent is new: **FR-BDF's own 2026 update found its output-gap proxy for household income inadequate and replaced it with an explicit Δlog(wages+transfers) term** — the exact repair AUSPAC needs, made by the parent model itself. This is the same class of finding as last session's theta result: a place where AUSPAC's gap-space shortcut deletes a transmission channel the whole family keeps.

**Recommended framing**: a single **"household income re-plumbing" package** (rather than five separate tickets):
1. Wage-bill leg into `wt_H_real_gap` (from `pi_w − pi_c` and `Δln_n_level`, visible /100 bridges) — labour F1, FR-BDF-update pattern.
2. `−alpha·(tau_G − tau_G_ss)` leg into `tr_H_real_gap` — fiscal F2 (cheapest live fiscal channel; tr_H is already outside the belief VAR).
3. An adding-up/homogeneity constraint across the LR income-category propensities (ECB-BASE Ση=1 discipline; **impose**, don't estimate — FR-BDF got "nonsensical estimates" free-estimating) — households F3.
4. Optionally, a reporting-only disposable-income bridge to check household-side vs government-side automatic-stabiliser consistency — fiscal F5.
Risks concentrate in one place: the consumption anchor was carefully re-tuned (A2/Stage R), and `.mod:3916` warns large income loadings sign-flip the monetary IRF — so this is one package, one battery run, one repin, not four drive-bys.

---

## 2. Ranked shortlist (cross-block)

**Tier 1 — structural, high promise:**
| # | Item | Source | Effort | Note |
|---|---|---|---|---|
| 1 | Household income re-plumbing package (above) | labour F1 + fiscal F2 + households F3/F5 | M | FR-BDF-update precedent; one battery pass |
| 2 | Fiscal satellite made arithmetic-capable: debt identity `w_G = w_G(−1) + b_G` (+ growth correction), service on the **actual** stock, instrument-revenue legs in `b_G`, AU steady-state vector from ABS 5512 (currently France's, numerically verbatim) | fiscal F1/F3/F4 | M | Repo already scoped the prerequisite (GOVERNMENT_STAGE3 doc); cp_gap seam is live so battery mandatory |
| 3 | World demand measured: export-weighted partner import volume observable mapped to `ln_wdr`/`eps_wdr` (+ fold the market-share trend in → "demand addressed to Australia"); consider a `cn_gap` leg in `dln_x` | trade F1/F2 | M | China currently enters export demand nowhere; weakest world-demand measurement of the five models |
| 4 | Mortgage pass-through provenance: locate/re-run the `rho_lh` estimation artefact (outstanding vs new-loan series) — AUSPAC has the slowest mortgage pass-through of the five models in the country where every AU reference makes it instant | monetary F1 | S | If the estimate is genuine SVR smoothing, it stands (doctrine); jointly evaluate with counter-cyclical mortgage spread (monetary F2) |
| 5 | Stock-flow wealth: linearised accumulation form for `fwstock_gap` (saving flow + revaluation) and an `ih` leg in housing wealth | households F1 | M–L | ECB-MC GHW/NFW template; stays in gap space |

**Tier 2 — fold into the owed estimation pass** (chi_m_cyc re-est + expected-gap instrument, per §1.-21 riders — these are all estimation-side, no architecture):
- NAIRU re-derived PEER-B-style (wage-equation-consistent Kalman state, replacing the external filter input to `nairu_bar.mat`) — labour F4, supply F4 (add the model-implied potential-growth observable, WAPRO pattern).
- `Δu_gap` speed-limit regressor in the wage PC (PEER-B + PEER-A both carry one; keep only if significant) — labour F3/prices F1.
- `alpha_lfp_u` participation estimation re-try (employment-growth regressor form) — labour F5.
- `gamma_w` constrained re-try FR-BDF-style (impose the NKWPC indexation structure, estimate within it); honest outcome may be a disclosed zero — prices F2.
- FR-BDF-update coefficient re-tests on AU data: consumption EC speed and SR rate coefficient (b2_c=−0.71 equals FR-BDF's *old* value) — households F6.
- Mining hurdle-rate re-test (`hurdle_m` slow smoother on the real 10y — the original insignificance was on the instantaneous policy-rate gap, a spec that never nested the comparators' claim) — investment F3.
- Policy-rule `Δu` speed-limit leg (every AU-lineage rule has one) — monetary F4.
- Sigma_nm identification provenance check (FR-BDF found the investment/user-cost moment QE-unstable and moved σ to the employment equation) — investment F4b.

**Tier 3 — cheap mechanical/diagnostic (no ruling needed beyond a nod):**
- **FR-BDF intercept-consistency audit** (supply F1): one-shot script comparing theoretical CES-FOC intercepts from (alpha_nm, sigma_nm, μ) to the live `ib_hat`/`n_hat`/`piQ_hat` intercepts — FR-BDF treats this cross-restriction as "critical for long-run convergence"; AUSPAC has fought level wedges downstream without ever running the upstream check. Read-only, potentially publishable either way.
- CIT user-cost loading re-derived structurally (alpha_CIT from uc_k_ss/(1−τ) instead of the free 0.02; establish tau_CIT_gap's unit class first) — investment F1.
- Capital-gains smoothing state in `uc_k` (one backward AR; the whole family filters what AUSPAC passes through raw at gain 60) — investment F2.
- WACC weights re-derived from AU financial accounts (current 0.5/0.3/0.2 is France's corporate liability structure verbatim) — monetary F3.
- `pcm_f` competitor-price leaf disciplined (measured series or drift tied to `pibar_us`+commodities) — trade F4.
- Interest leg in the external income account (report-only `i×NFA` term; mind the parked `nfa_reval` unit-class trap) — trade F3.
- Saving-ratio identity diagnostic vs ABS — households F7.
- `q_nc_rep` profitability satellite (evidence-first for both AU models' Q-level terms) — investment F5.

**Tier 4 — RDP/paper items (text only):**
- Cite wp736 §4.9 as published family precedent for the companion-space pinning doctrine — supply F2.
- Document `eps_gprod` as an AUSPAC innovation (no counterpart in any reference); one comment line on `eps_dy_bar` ("estimation observable only") — supply F5.
- One-line note that leverage-dependent corporate spreads are now family-standard (FR-BDF update adopted them) — investment F4a.
- FR-BDF multiplier comparator footnote with the monetary-union caveat (closes the §1.-11 owed item) — fiscal F6.
- RE-BASE validation note for keeping the belief-VAR-priced counter-cyclical premium under MCE — monetary F5.
- Forecast-horizon caveat on frozen industry shares — supply F7.

**Parked / noted only:** services-export split (trade F5, L effort — PEER-B's ride-along is the honest cheap alternative); administered-price CPI satellite (prices F5, reporting-only version is cheap); minimum/award-wage leg (labour F6, speculative — significance-gated); hours-per-worker buffer margin (labour F2 — medium-high promise but touches the u_gap accounting; sequence after the income package); PAYG labour-cost wedge (fiscal F7); productivity-trend break dating (supply F3 — data-side question first; staleness cascade if touched); PEER-A inventory import-absorption term (investment F6); MARTIN-Gets-a-Bank-Account as the credit-supply template if ever wanted (monetary F6).

---

## 3. Where AUSPAC is ahead of the family (defend, don't dilute)

The read was not one-directional. Confirmed AUSPAC leads, worth claiming in the RDP:
- **DSR/cash-flow channel**: no reference model has the borrower/saver netted debt-service structure (DSR_gap + dep_inc_gap + endogenous leverage); RBA evidence brackets its sign and size — monetary F6.
- **Semi-endogenous inflation anchor** (`omega_pibar` de-anchoring): richer than FR-BDF/peer AU models; only ECB-BASE's Kalman attractor is comparable — prices.
- **Counter-cyclical long-rate premium synthesis** (`chi_i10y_pv` on the *expected* gap path): richer than FR-BDF, aligned with ECB-BASE/RE-BASE — monetary F5.
- **Productive public capital in potential** (`kappa_qk_g`): ECB-BASE/FR-BDF have no such channel — fiscal.
- **Divisia second-order share term in the GDP deflator**: no counterpart documented in any reference — prices.
- **Demand-determined non-market sector with care-economy trend**: ahead of FR-BDF (HP trend) and ECB-BASE (no split at all) — supply.
- **Exact-BGP aggregate potential + GN gate**: mechanically enforced where the references only assume it — supply.
- **Supply-shock taxonomy**: strict superset of both European references' published menus — supply F5.
- **Potential-reads-actual-capital**: unanimously vindicated (all four references do it) — the closed item is confirmed family-universal.
- **Public-wage follower `pi_w_nmk`**: ECB-BASE explicitly forgoes the split; FR-BDF leaves it undocumented.
- Family-methodology footnote from the ECB-MC code appendix: the **operational** ECB-MC employment target is trend-employment −0.015·(real-wage gap), not the published FOC form — AUSPAC's reduced-form `n_hat` is closer to family *practice* than the papers admit (ecb_labour_extraction.md §2.3).

## 4. Method notes and caveats

- Reference-model claims are page-/line-cited in the block files; AUSPAC claims are `au_pac.mod:line`-cited from the compiled state. Each block file carries its own "could not verify" list — the recurring holes: no coefficient values exist for PEER-A (names-only listing) or PEER-B (estimates live outside the vendored `.prg`), the ECB hours/participation coefficients are unpublished anywhere, and RE-BASE App. C declares the published ECB wage block superseded by an undocumented v2.
- Two ECB internal inconsistencies were caught and are recorded (ξ_w 0.50 vs 0.103; δ vs γ on the wage-PC lag) — do not quote ECB wage-PC parameters without the flag.
- The theta/wedge program, chi_xdd, kappa_nfa=0, alpha_c_r=0, lambda_hyst=0, b_fill_n=0, the pinning doctrine, and all §5 verdicts were treated as settled throughout; where a finding touches one (e.g. trade F3 ↔ M7/`alpha_s_nfa`, supply F3 ↔ W2 floor), the interaction is flagged in the block file.
