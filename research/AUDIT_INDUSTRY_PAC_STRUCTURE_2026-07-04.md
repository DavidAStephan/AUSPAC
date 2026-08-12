# Industry-Structure × PAC Audit — 2026-07-04

Five-stream parallel audit of the multi-industry architecture (mining / non-mining-market /
non-market-public / dwellings / agriculture) and its interaction with the PAC machinery.
Streams: (1) accounting/aggregation identities, (2) PAC-per-industry inventory + expectational
consistency, (3) cross-industry shock propagation (numerical, against the fresh Jul-4
`au_pac_results.mat`), (4) resource-exporter SOE structure, (5) adversarial PAC-theory attack
vs wp736. Read-only; no model files modified.

---

## Headline verdict

**The industry split did NOT break the PAC machinery — the accounting and the h-vector
architecture are the genuine strengths.** The belief companion was properly industry-decomposed
(4 sector-gap states, each industry PAC's h-vector loads its OWN gap dominantly: n_nm 0.1604 on
yhat_nm vs 0.00004 on q_m_gap), not aggregate-proxied. GDP = Σ industry VA is machine-exact
(≤6e-16 per-shock additivity across all seven shock IRFs), all Σ=1 closures recompute exactly,
the agriculture/dwellings/OTC carves are genuinely additive with zero double-counts, and mining
is numerically inert to domestic demand (~1e-18, enforced three independent ways, matching
RBA-DSGE).

**Where the seams are:** the PAC *contract* (PV term forecasts the same target the ECM
error-corrects to) is violated in exactly one live block (employment, F1); the wage-expectations
chain aggregates heterogeneous sector employment intensities with a uniform VA-weighted Okun
(F2); the permanent-commodity component is invisible to every PAC expectation (F3); and three
Australia-specific channels are weaker than the country warrants — transitory commodity→FX
(F4), resource-rent→fiscal (F5), and agriculture's world-price/export links (F8).

---

## Prioritized findings

### TIER 1 — PAC-contract and expectations defects (the multi-industry-specific risks)

**F1 — HIGH — Employment PAC: PV minted on a cyclical target, live target is acyclical.**
The h-vector `h_pac_n_nm_*` was generated from a companion where
`n_hat = 0.743·lag + a_n_y·yhat_nm(-1)` with a_n_y = 0.257 (aux/aux_employment_nm.mod:82,191),
but the live target (au_pac.mod:1903, writeback :3674-3677) has **no output term** —
a_n_y appears only in the dead `pv_n_aux`. Under REGIME 0/2 essentially all cyclical employment
response comes from an h-vector forecasting target growth the live target never delivers, while
b0_n = 0.5034 error-corrects back to the acyclical target. Under REGIME=1 the MCE recursion
forecasts the *live* (acyclical) target, so MCE employment cyclicality collapses — a hidden
cross-regime asymmetry that propagates through u_gap into the Taylor rule (beta_u = 64.4) and
the wage Phillips curve. Fix: restore `a_n_y·yhat_nm(-1)` to the live n_hat (what the 2026-06-25
employment scoping believed was live), or re-mint h_pac_n_nm with a_n_y = 0; then re-verify
Okun/monetary IRFs.

**F2 — MEDIUM-HIGH — Belief-Okun aggregates sector gaps at VA weights; live employment
intensities are wildly heterogeneous.** `b_u_gap` (au_pac.mod:1795) applies a uniform
okun_coeff to the four sector gaps at w_qn weights. Belief vs live employment slopes: mining
0.0135 vs 0.0048 (2.8×), dwellings 0.0106 vs **zero** (dwellings has no employment leg in
ln_n_level :1888), agriculture zero vs live 0.026·leg. Concrete symptom: `pv_u_gap` carries a
−0.017641 loading on `b_yhat_dw_gap(-1)` (:2495) — nearly as large as the non-mining loading —
so a dwellings VA shock moves wage expectations (amplified by kappa_w = 264.4) through an
employment channel that does not exist in the live model; farm shocks move live u_gap and the
Taylor rule but wages never see them. This is the "aggregate of heterogeneous units is not a
PAC" failure relocated into the expectations satellite. Fix: employment-weighted sector slopes
(Σ share_n_j·n_q_j·gap_j, dwellings = 0) in b_u_gap; regen pv_u_gap/h-vectors; revisit the
kappa_w = 264.4 rescale (it rests on a pv_u_gap/u ratio simulated under the mis-weighted law).

**F3 — MEDIUM-HIGH — PV(Δȳ*) zeroed for the permanent commodity component.** wp736 eq. (10)-(11)
requires the nonstationary target component to enter via PV(Δȳ*). AUSPAC zeroes the PAC
expectation on the persistent legs (mining h-vector comment at au_pac.mod:2115: "the PERSISTENT
legs (pcom_bar, ln_Leff_cyc) get 0 PAC → no permanent overshoot"), and no companion carries a
pcom_bar state. Every PAC host therefore adjusts backward-only to exactly the headline shock
class (permanent ToT). Partially disclosed in the paper (§2.4 seam). Fix options: ECB device-A
external-trend PV construction for the mining target (known BK-hard), a slow `b_pcom_bar` AR
state in the companion, or a formal re-derivation carving the persistent leg out of the cost
function (wp736 fn. 18 route) so the zeroing becomes a theorem rather than a patch.

**F4 — MEDIUM — Belief-weight desync after the agriculture carve (found independently by 4 of
5 streams).** All six aux generators + build_pv_var.m mint at pre-carve w_qn_nm = 0.6043
(aux_consumption.mod:107 etc.); the live insulated companion uses the production 0.5830
(au_pac.mod:1336) in b_pi_au_gap :1792 and b_u_gap :1795 — belief weight mass = **0.9787 ≠ 1**,
contradicting the ":1790 matches the h-generating companion" comment. `check_belief_sync`
cannot catch this class (weights are not in its pairs; report currently PASS). Quantitatively
~2-3%, but it is precisely the silent-desync class the guard exists for. Cheapest fix: use
(w_qn_nm + w_qn_ag) = 0.6043 in the two b_* combinations (ag has no belief state; folding its
weight into nm is the coherent 4-way closure — two-token change), and add w_qn_* to the
check_belief_sync pairs.

**F5 — MEDIUM — No FX/RER state in the belief companion.** The live commodity transmission to
non-mining tradables runs through s_gap and the theta_rer RER competition term in the pQ_nm ECM
(:1919), but the companion has no FX object, so non-mining price/investment/employment
expectations cannot anticipate the Dutch-disease squeeze — the cross-sector relative-price
channel the industry split was built for. Candidate: add an s_gap-proxy or pcm_aud state at the
next companion regen (interacts with F3's b_pcom_bar candidate and the ESAT NIW-BVAR rebuild).

### TIER 2 — Australia-as-resource-exporter gaps (channel-level)

**F6 — HIGH — Transitory commodity→FX link is ~1/80 of the model's own estimated ToT-RER
elasticity.** beta_s_tot = 0.0003 (:1231) vs the estimated cointegrating theta_rer_com = 0.107;
the retired AR(1)-consistent value would be ~0.024. Since eps_pcom (std 6.49) carries
essentially all commodity variance and eps_tot_perm is rare/small, the AUD is not a commodity
currency inside the model's cycle: transitory booms hit import prices/CPI without the
appreciation buffer, and the short-run Dutch-disease squeeze is absent. The claimed
UIP/monetary-reaction carry (comment :1231) is implausible (Taylor on U-gap, pv_i_uip pcom
loading 0.0013). Fix: raise beta_s_tot toward 0.024 (stationary-into-stationary, does NOT
reproduce the I(1) blow-up that killed beta_s_perm); target simulated corr(s_gap, pcom_gap)
against the ~0.8 empirical correlation with check_moments as guard. NOTE: check_moments already
shows s_gap std 3.98× data, so tune the pair jointly.

**F7 — HIGH — Resource-rent fiscal loop is reporting-only.** `rev_res_gap`/`gov_debt_res`
(:2714-2718) feed nothing live; tau_CIT_gap responds only to yhat_au; the transfer rule reads
yhat_au and w_G only. A commodity boom generates zero live revenue→transfers/tax-cut/spending
second round — historically first-order for Australia (mining-boom-I tax cuts, royalty-funded
state spending), and the one named cross-propagation channel that is absent. chi_cit_gdp = 0.011
/ chi_roy_gdp = 0.009 are calibrated with no cited estimation source. Fix: route rev_res_gap
into the debt-stabilising transfer rule (and/or a partial spend-out), document chi_* against
Treasury/PBO commodity revenue sensitivities.

**F8 — MEDIUM — Agriculture is a fully exogenous island.** yhat_ag_gap is a weather AR(1)
(:2296-2298); no world food/grain price, no FX, no export link: `ln_x_eq` (:2728) carries only
ln_wdr + mining capacity, m_x excludes ag exports, and there is no farm deflator (ag nominal
share rides pQ_level_nm). Ag ≈ 10% of exports: a drought lowers GDP but leaves export volumes
and the trade balance untouched (absorbed by sd_gap); a world grain-price boom does nothing.
Also invisible to ALL expectation objects (no companion state, no b_yhat_ag). The scoping doc
(AGRICULTURE_SECTOR_SCOPING_2026-06-15.md:16,43,100) explicitly deferred the rural world-price
leg (`pi_Q_ag`) — intended, never built. Minimal fix: a w_x_ag slice in ln_x_eq tracking
ln_Q_ag (drought→exports), plus the scoped rural-price pass-through (beware double-count with
pcom's ICP rural content).

**F9 — MEDIUM — GNI-blindness in the consumption perm-income target.** `c_hat` reads
(ln_QN_cyc − ln_QN_g) at unit elasticity (:1847): mining capacity raises perceived household
permanent income 1:1 at w_qn_m = 0.118, although ~70% of mining profits accrue abroad
(phi_fo = 0.70, netted only in the NFA/CA block :2704 and the tiny alpha_prop_com dividend
leg). The price/dividend route nets the leakage; the quantity/perm-income route does not —
internally inconsistent, and it inflates the +0.66% permanent-ToT boom. Fix: net
phi_fo·w_qn_m·(mining capacity slice) from the c_hat base, mirroring the ln_QN_g netting,
with the h_pac_c netting term updated symmetrically.

**F10 — MEDIUM — Single demand-driven SR export equation despite 51% resource share.** The only
live export-volume equation (:2736) applies b2_x world-demand and b3_x = 0.10 RER response to
the resource half too; mining production pulls exports only through the slow LR EC
(b0_x = 0.3749). A mining supply shock moves mining VA immediately but exports with the ECM lag;
a transitory depreciation lifts "resource" exports it shouldn't. Also an internal comment
contradiction (:2726 "RER on both" vs :2728 "resources NOT hit by s_bar" — the un-scaled gamma_x
does hit the total target). Fix: scale the RER term by (1−w_x_res) in ln_x_eq, or split the SR
equation into a capacity-tracking resource leg + demand-ECM non-resource leg; at minimum
reconcile the comments.

**F11 — LOW — Real-wage EC deflated by the mining-inclusive GDP deflator.** rw_gap = pi_w − piQ
− dln_prod (:2954) → a commodity boom mechanically depresses rw_gap and pushes economy-wide
wages toward a mining export price neither households consume nor non-mining firms receive
(and it double-dips against the deliberate kappa_spill mining-wage channel). Capped by
lambda_rw = 0.03 but wrong-by-construction for AU. Fix: re-point rw_gap to piQ_dom.

### TIER 3 — Housekeeping / guards / disclosure

- **T1** `check_identities.m` still prints only the MARKET demand closure; the nmk closure line
  (Σw_i·n_i = 0.1718 vs 0.1849) was never added despite the deep-review Tier-3 item. One fprintf.
- **T2** `patch_hpac.m` splices only 5 blocks — `h_pac_ib_m` is hand-maintained outside the
  regen guard (currently structurally correct; will bite at the next commodity-persistence
  retune). Also the "all 5" log line is wrong (6 mods run).
- **T3** ~40 dead frozen h params (`h_pac_ih_*`, `h_pac_ib_nm_*`) still declared/assigned/
  re-patched but used in no regime (analytical kappa forms are live). Banner or delete.
- **T4** Belief/live regressor mismatch in the mining state: b_q_m_gap loads psi_qm·dln_pcom(-1)
  (:1774) vs live psi_qm·pcom_gap (:1975) — inert only because psi_qm = 0. Guard comment at :1342.
- **T5** eps_wdr IRF: largest-magnitude point is a NEGATIVE gap at Q1 (kappa_xq puts dln_wdr
  into potential contemporaneously while exports adjust through the slow EC — supply before
  demand); plus mining's world-demand leg reads yhat_us only, so eps_wdr never reaches mining.
- **T6** `audit_monetary_report.txt` is stale (Jun 13, pre deep-review; trough −0.081% vs
  current −0.352%). Regenerate before quoting. Stray empty file `dynare/XXZxtM0R` — delete.
  Dead `qn_m_abs`/kappa_mqc = 0 machinery.
- **T7** Provenance comments: b2_pQ/b5_n writebacks say "yhat_au" but live regressors are
  yhat_nm (:3624/:3640 vs :1919/:1948); b3_ib comment describes a repurposed coefficient.
- **T8** Time-to-build weights decline monotonically from lag 4 (mode at 1 year) — front-loaded
  vs LNG-era 4-7yr FID-to-production evidence; partially offset by the slow ib ECM (commodity
  IRF peak Q21 is defensible). No provenance documented for the weight shape.
- **T9** Stability is curated, not intrinsic: belief insulation + AR(1) 0.85 policy row,
  theta_dem = 0.05 tuned as "cointegration fix", REGIME=1 max|eig| 2.055 inside a 3.0 tolerance
  band, balanced_growth_test_tol = 1e6, monetary-only IRF gate on the VAR regime. Nothing fails
  today; the ask is disclosure (top-10 eigen table per regime, commodity+fiscal lines in
  check_bk_var) and tightening the band.
- **T10** Frozen shares / equal sector trends (g_qm = g_y imposed; g_qnm resolves to g_y
  exactly): the historically-false mining share drift (6%→14%, 2003-13) is assumed away —
  the known order-1 ceiling. State it as an explicit model-class limitation in §4.1, or move
  permanent-ToT scenarios to the scoped nominal-P×Q architecture.
- **T11** pi_c never reads the dwellings VA price (housing ≈18% of the actual AU CPI basket)
  although p_Qdw_level exists. Optional wire-in.
- **T12** ToT income legs proxy ToT by pcom alone (tb_gap :2698, gni_gap :2713) instead of the
  model's own p_X/p_M deflators; import-price side un-netted. Small; document or unify.
- **T13** Vintage checks: w_x_res = 0.513 (total resources nearer 55-60%); phi_fo = 0.70 vs
  80-90% often quoted for iron ore/LNG.

---

## Verified clean (explicit)

1. Five-way partition Σ = 1.0000 exact; g_qnm offset resolves to g_y only because Σw = 1 (holds).
2. GDP = ΣVA gap AND level: machine-exact per-shock additivity ≤5.9e-16 across eps_i, eps_pcom,
   eps_g, eps_wdr, eps_q_us, eps_q, eps_ag; ln_QN_recon − ln_QN ≤ 1e-15. Nothing leaks outside
   the identity (dwellings + ag both enter ln_Q).
3. Agriculture carve genuinely additive everywhere (0.6043 → 0.5830 = −w_qn_ag exactly; io_bridge
   m_i re-derived ex-ag; employment via share_n_ag; price slice folded into w_pq_nm). No
   renormalisation anywhere. Dwellings and OTC single-counted; w_nm_g·w_g ≤ w_qn_nmk holds.
4. Both demand-closure wedges (market +0.0118, nmk −0.0131) are SS-safe: all legs de-drifted
   (SS = 0 identically), decay via theta_dem = 0.05, LR-neutral to Q200 machine-confirmed.
5. The belief companion is industry-decomposed, not aggregate-proxied: 4 sector-gap states;
   each industry PAC h-vector loads its own gap dominantly; mining h-vector structurally
   decoupled from all domestic states (exact zeros incl. the E4 g_gap slot — correct).
6. Growth-neutrality per industry holds (by equal-trend construction + per-block netting: c-PAC
   target-lag netted, ib_m persistent legs zeroed, ih/ib_nm analytical kappa → 0 in LR, pQ_nm on
   de-drifted objects, n_nm population trend in dln_pop_bar loadings).
7. Mining PAC + time-to-build: strictly one-way (ib→k→capacity; capacity never feeds the
   target/EC) — cannot destabilise the error-correction; w_ttb Σ = 1 exactly.
8. Aggregate factor-demand block retirement complete: only six pac_expectation objects; all
   composites have unit weight sums; no dead competing aggregate PAC.
9. Mining inert to domestic demand (task-4 check): max responses ~1e-18 for eps_i/eps_g/eps_q/
   eps_ag; enforced by no-domestic-regressor q_m_gap, sigma_ibm = 0, and all-zero domestic
   h_pac_ib_m loadings. Matches RBA-DSGE.
10. Price-taker structure clean: no Australian variable enters any commodity-price equation;
    pcom driven by exogenous US/China ARs; pcom_bar RW on eps_tot_perm only.
11. Foreign-ownership leakage internally consistent on the price side (phi_fo·w_qn_m outflow →
    CA/NFA; alpha_prop_com estimated on household series so leakage pre-netted) — the quantity
    side is F9.
12. Permanent Dutch disease live and correctly signed (s_bar = −0.107·pcom_bar into I(1) trade
    targets only; permanent-FX real-neutral at Q200; the 100× units bug fixed 2026-07-03).
13. check_belief_sync PASS is genuine for what it covers (5 belief params, US legs, byte-exact
    pv reproduction); blind spot is weights (F4), not execution.
14. Deflator discipline mostly correct: household real rate on CPI, firm user cost on piQ_dom
    ("so a ToT windfall doesn't spike it"), CPI rides piQ_dom with the exact (1−w_pq_m)
    renormalisation, GNI wedge routed to the foreign owner.

## Novelty claim

"First PAC model with an industry split" survives adversarial check **with hedges**: the PAC
family (FRB/US → FR-BDF → ECB-BASE/MC → LENS) contains no multi-industry production split —
FRB/US disaggregates the *expenditure* side only; LENS handles commodities via prices/ToT.
Multi-sector AU comparators (MARTIN, RBA DSGE) are not PAC. Required wording: "first PAC
semi-structural model with a multi-industry **production/VA** split," crediting wp736's own
market/non-market bifurcation as the in-family seed, and scoping to published central-bank-family
models (no live literature sweep performed; cutoff Jan 2026).

## IMPLEMENTATION RECORD (same day, 2026-07-04 PM)

Fixes implemented sequentially, each gate-verified (check_bk_var / check_bk / REGIME=1 / check_belief_sync
where relevant). All PASS at close; moments vs the true pre-session HEAD baseline are neutral-to-improving
(yhat 2.10x -> 2.02x, s_gap 3.64x -> 3.65x, i_au 8.76x -> 8.75x — the hot i_au is the PRE-EXISTING
2026-07-03 beta_u=64.4 vintage, not this session).

- **F4 DONE** — b_pi_au_gap/b_u_gap market leg -> (w_qn_nm + w_qn_ag) = companion vintage 0.6043; weight mass
  restored to 1. check_belief_sync extended (Tier-1a2): weight-vintage sync + fold + mass + law-form checks.
- **F1 DONE** — cyclical output leg `yhat_nm(-1)*a_n_y` RESTORED to live n_hat (git archaeology: the
  population-coherence fix 3a904a6 removed a LEVEL term and took the stationary gap leg with it; the gap leg
  has no trend-leak). PAC contract restored in all regimes; MCE employment cyclicality recovered
  (REGIME=1 eps_i trough -0.375%, now in family with VAR/hybrid).
- **F2 DONE** — b_u_gap re-weighted to EMPLOYMENT relevance: w_okun_nm=0.885216, w_okun_nmk=0.108147,
  w_okun_m=0.006637 (share_n x LR elasticity, normalized; dwellings 0, ag excluded/documented). Same law in
  all six aux generators; full regen (regen_hpac + patch_hpac 123/123 + build_pv_var + pv splice). Phantom
  dwellings loading in the employment h-vector collapsed (+0.0000254 -> -0.0000193 ~ 0). kappa_w re-derived
  via diag_pv_u_scale: lambda 0.1298 -> 0.0976 -> kappa_w = 34.32/0.0976 = 351.7 (slope-on-u unchanged).
- **F6 REFUTED, NO CHANGE** — re-sweep (extended grid) shows the TOTAL commodity->FX response at
  beta_s_tot=0.0003 is 10% pcom -> s_gap -4.66% peak, i.e. the ratified ~-5% commodity-currency band,
  carried by the endogenous UIP/monetary-reaction channel. 0.0010 overshoots (-7.2%); the AR(1)-consistent
  0.024 gives -112% (double-counts the live channel). The audit read the direct coefficient alone. Comment
  at beta_s_tot hardened with this evidence; "sweep the TOTAL, not the leg".
- **F7 DONE** — rev_res_gap routed into live b_G (+rev_res_gap/100, percent->fraction bridge). Live loop:
  boom -> b_G -> w_G -> cp_gap (sovereign premium, feeds i_10y) + debt-rule tau_G. Counterparty b_ROW
  (correct for foreign-owned mining). Discretionary spend-out documented as deferred (needs an
  unestimated behavioral parameter).
  **NEW FINDING F7b — FIXED (second pass, same day):** the (i_X - ss)*w_X_ss debt-service legs in ALL four
  sectoral balances (b_F/b_G/b_H/b_N) were PERCENT-class inside the fraction-class b_* equations (~100x
  overweight; live via cp_gap since W5). Fixed with the /100 bridge on all four legs, AND phi_db/phi_df
  re-derived: the W5-imposed ECB numbers are LR semi-elasticities (2bp/1bp per pp of debt/deficit), so the
  flow coefficients into the rho_cp=0.85 AR are de-amplified by (1-rho_cp): phi_db = 2.0x0.15 = 0.30,
  phi_df = 0.15 (the old 0.02/0.01 rode two compounding errors: 100x-hot rate legs and no de-amplification).
  Verified by probe: 10% commodity boom -> w_G +0.8pp, cp_gap -1.0bp (boom now COMPRESSES the premium);
  monetary recession -> cp_gap +4.7bp peak, reverting. Gates PASS; monetary trough -0.3395% (unchanged).
- **F9 DONE** — c_hat income base nets the foreign-owned mining capacity slice
  (-phi_fo*w_qn_m*ln_QN_m_cyc(-1), mirroring the ln_QN_g netting); h_pac_c persistent-anchor netting updated
  symmetrically; aux_consumption var_c mining leg nets (1-phi_fo); full regen clean (c_hat is a companion
  leaf -> pv literals unmoved, confirmed by sync guard).
- **F11 DONE** — rw_gap deflator piQ -> piQ_dom (ex-mining product wage; same doctrine as uc_k/CPI).
- **Tier-3 DONE:** T1 nmk-closure line added to check_identities (prints 0.171764 vs 0.184900); T2
  pac_ib_m added to patch_hpac (mining h-vector now guard-covered) + regen log line fixed; T3 DEAD banners
  on h_pac_ih_*/h_pac_ib_nm_*; T4 psi_qm belief/live regressor guard comment; T6 stray dynare/XXZxtM0R
  deleted; T7 b2_pQ/b5_n/b3_ib provenance comments corrected.
- **F10 RESOLVED as comment reconciliation (second pass):** gamma_x = 0.4 is the TOTAL-basis calibrated RER
  elasticity (AU-unidentifiable); resource volumes stay RER-inelastic by doctrine (b_xres = 0), so the
  implied non-resource elasticity is gamma_x/(1-w_x_res) ~ 0.82 (literature band). ln_x_eq convention now
  stated in-file; the :2776/:2777 contradiction is gone. No equation change.
- **F8 FORMALLY DEFERRED with in-file note at ln_x_eq:** the w_x_ag*ln_Q_ag slice changes the LR target's
  trend arithmetic (beta_x*g_world vs g_y legs) and needs a beta_x/g_x re-pin pass (C1-class trending risk).
  Until then drought hits GDP via VA but not export volumes (absorbed by sd_gap; disclosed).
- **audit_monetary_report.txt REGENERATED** (second pass) — now consistent with the post-fix model
  (yhat trough -0.3395%).
- **NOT DONE (deferred as recommended):** F3/F5 companion enrichment (pcom_bar + FX states -> ESAT
  NIW-BVAR rebuild); F8 above; T5 eps_wdr timing; T8-T13 disclosure items (paper prose — fold into the
  pending repin_run.sh re-pin, which must also pick up kappa_w=351.7, the w_okun_* Okun law, the restored
  n_hat output leg, and the F7/F7b fiscal block).

## Recommended action order

1. **F1** employment target-law divergence (restore a_n_y or re-mint h_pac_n_nm) — cheapest
   HIGH, touches Taylor/wages.
2. **F4** belief-weight desync (two-token 0.6043 fix + guard extension) — trivial, restores a
   stated invariant, prerequisite hygiene for any regen.
3. **F2** employment-weighted belief-Okun (with the F4 regen; revisit kappa_w rescale after).
4. **F6** beta_s_tot sweep toward 0.024 with corr(s_gap, pcom_gap) target — biggest single
   improvement to Australia-realism per line changed.
5. **F7** route rev_res_gap into the live transfer rule.
6. **F9** net foreign-owned mining slice from c_hat (before re-quoting the perm-ToT +0.66%).
7. **F3/F5** companion enrichment (b_pcom_bar + FX state) — fold into the scoped ESAT NIW-BVAR
   rebuild rather than a standalone regen.
8. **F8/F10** agriculture export/price legs + export-equation split — scenario-relevance driven.
9. Tier-3 sweep (T1-T13) opportunistically.
