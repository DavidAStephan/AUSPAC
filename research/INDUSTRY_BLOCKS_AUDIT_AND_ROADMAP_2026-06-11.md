# Industry blocks — audit & improvement roadmap · 2026-06-11

**Scope:** the AUSPAC-specific sectors with no FR-BDF/ECB-BASE counterpart — **mining**, **non-market public services (O+P+Q)**, **dwellings**, and the **inventories** satellite. These carry the Australian-specific economics (the non-mining market block is the FR-BDF-style core and is out of scope here).
**Method:** three parallel deep reads — (1) every mining equation + estimation provenance; (2) every non-market/dwellings/inventories equation + provenance; (3) reference extraction from the three full-scale Australian models: **PEER-A** (equation+database listings), **PEER-B** (Treasury), **DSGE-AUS** (Rees–Smith–Hall / Gibbs–Hambur–Nodari "Reno"). All fix proposals are tagged for BK feasibility (production model = backward stationary-gap PAC, no leads) and for the units doctrine (quantity deviations fraction-scale; nominal %/q; every new `pcom_gap` coupling must be estimated in matched form on the model's own AR(0.60) accumulator and class-checked).

---

## 0. Verdict in one paragraph

The current treatments are *defensibly* simple — several "simplistic" choices turn out to be exactly what the full-scale models do (supply-driven price-taking mining = PEER-B's classical sector; rate-insensitive mining capex = DSGE-AUS sets Φ_z=20 deliberately; the dead household ToT-income channel = PEER-B's consumption-on-non-property-income; Leontief non-market employment = PEER-A's HUC; *no* reference model carries a public wage Phillips or a depletion stock). What is genuinely missing clusters into four things Australia-specific models cannot do without: **(i) the resource-fiscal channel** (royalties + the estimated-but-unwired CIT windfall — the largest macro transmission of commodity prices post-2012), **(ii) the foreign-ownership income leg** (GNI≠GDP; dividend outflows are the dominant counterpart of every ToT boom), **(iii) the household cash-flow channel** (variable-rate mortgages; DSR currently an exogenous AR — the most AU-specific monetary transmission channel, structurally absent), and **(iv) the housing price–rent–vacancy–population system** (rents invisible to CPI; migration inert on housing demand; no expected capital gains). A fifth, slower-burn item is **commodity-block realism** (time-to-build 4q vs the real 8–24q; calibrated ToT persistence that all downstream estimates condition on; single index; exogenous world demand).

---

## 1. Current-state structural maps (condensed; line refs = dynare/au_pac.mod)

### 1.1 Mining (w_qn_m=0.118)
| Piece | Equation | Parameters (provenance) |
|---|---|---|
| Commodity price | `dln_pcom = ρ·lag + 0.10·ŷ_us + ε` (:2598); `pcom_gap = 0.60·lag + dln_pcom` (:1935) | ρ_pcom=0.42 OLS; **ρ_pcomgap=0.60 CALIBRATED** (Architecture-B); σ_pcom=3%/q |
| Investment ECM | `ib_m_hat = 0.8583·pcom_gap` (σ_ibm=0); `dln_ib_m = 0.1291·EC + 0.0898·lag + 0.0891·dln_pcom` (:1941-45) | M9 re-estimate under ρ=0.60; rate channel tested dead (L1) |
| Capital/capacity | PIM δ=0.0154; `dln_y_star_m = g_y + 0.51·(dln_k_m(−4)+dln_tfp)` (:1963) | κ_qk_m=0.51 estimated; **h_m=4 calibrated, never estimated** |
| Utilisation | `q_m_gap = 0.6274·lag + ε` (:1826), ψ_qm=0 | only stochastic driver of SR mining output; σ on disclosed wrong basis (:1171) |
| Employment | NEMIN leaf: n_q_m=0.2414, a3_nem=0.1762 (:2013) | share_n_m=0.02; **no mining wage** |
| Deflator | `pi_Q_m = dln_pcom + Δe` exactly (:2020) | α=1, ρ=0 calibrated — instant spot pass-through |
| Linkages | additive narrowing into yhat_nm/iad; exports `ln_x_eq` carries 0.513·ln_QN_m; tb_gap +0.128·pcom_gap; β_s_tot=0.0012 FX; **fiscal: tau_CIT_gap exogenous — the estimated commodity→CIT link (χ=+0.24, t=3.8) is NOT wired; no royalties; NFA has no income leg** | |

### 1.2 Non-market (w_qn_nmk=0.1849)
`dln_y_star_nmk = g_y + 1.15·(dln_g−g_g) + ε` (H2 own-production routing, :1993); `yhat_nmk_gap = 0.2134·lag + ε` (acyclical by estimate, :1828); Leontief employment leaf n_q_nmk=0.2538 (**cyclical-only — the OLS constant ate the trend**); share_n_nmk=0.25 (**stale: Labour Account latest ≈0.31**). **No non-market deflator** — the nmk+dw 28.1% slice of `pQ_level` is hardwired to zero inflation deviation (:1571, :1223); **no public wage**; no NDIS/care-economy trend lever beyond aggregate G.

### 1.3 Dwellings (w_qn_dw=0.0928)
Production-of-Rent ratchet κ_qh=0.95, h_dw=1, δ_h=0.00718 (:2046-51); `yhat_dw_gap = 0.945·lag + ε` (ψ_dw=0 fallback); rent deflator `pi_Q_dw = 0.758·lag + ε` — **a dead-end satellite feeding nothing** (rents ~6.5% of CPI are invisible); house-price ECM live via b_ph_ih=0.1152 (α_ph_r=−0.7537 on the **policy** real rate — i_lh appears nowhere in the live housing block); `i_lh` anchored to **i_10y** with ρ=0.91 (AU mortgages reprice off the *cash* rate within ~1q); `DSR_gap` an **exogenous AR** (the cash rate does not move debt service); housing-wealth→C tested and rejected; `dln_pop_bar` exogenous, feeds construction (κ_ih_pop=1) but **not** prices/rents/the gap. No expected-capital-gains term anywhere (ECB-MC carries 0.4; PEER-A carries adaptive Δ4 capital gains). [superseded]

### 1.4 Inventories
**Already LIVE** in `yhat_dom` (B1-PROMOTE 2026-06-05, :2606): `iv_gap = 0.3278·lag + 0.0228·ŷ(−1) + ε`. Residuals: the stale REPORT-ONLY comment block at :2633-2642 contradicts the live state (hygiene); ψ_iv insignificant (consider final-sales/import-intensity regressor); no commodity-stock interaction.

---

## 2. Ranked gap analysis (cross-referenced to the full-scale models)

| # | Gap | Why it matters for AU policy | Reference evidence |
|---|---|---|---|
| **G1** | No resource-fiscal channel (royalties, CIT windfall unwired) | A ToT boom has *zero* fiscal consequence; cannot answer "what does iron ore do to the budget" — the standing Treasury question | PEER-A: one line, `−rtres·xmin·pxmin` in the PSBR (l.6163); χ_CIT=+0.24 (t=3.8) already estimated in-repo |
| **G2** | No foreign-ownership/GNI wedge, no primary-income leg in NFA | CA improves far less than the trade balance in every boom (~70-80% foreign equity); "who gets the boom" unanswerable | PEER-A D17/D22: outflows = foreign-equity stock × lagged after-tax return; PEER-B: property income capitalised, never consumed |
| **G3** | Household cash-flow/DSR channel structurally dead (α_c_r=0 + exogenous DSR + i_lh on i_10y) | THE most AU-specific monetary channel (variable-rate debt ≈1.1–1.9× income); RBA ranks it among the largest | PEER-B housing inv carries a direct `Δ4(i_cash − i_10y)` spread term; FR-BDF has the DSR/mortgage-credit system |
| **G4** | Rents/dwelling prices invisible to CPI; population inert on housing demand; no capital-gains expectations | 2022-25 rent surge was a first-order RBA story; record NOM → vacancy <1% → price/rent surge has NO model counterpart | PEER-A C1b–C4: vacancy gap → rent ECM → price = capitalised net yield + adaptive capital gains + affordability + migration — all backward |
| **G5** | Commodity block: h_m=4 too short; ρ_pcomgap calibrated; single index; world demand = 0.10·ŷ_us | Mis-times the whole supply-side commodity IRF (2003-08 boom → 2013-16 volumes); China inexpressible; ToT persistence is a free choice | PEER-A: 6–7q capacity-to-export lag + endogenous world price w/ world-IP terms; DSGE-AUS: ½-½ delayed pass-through (contracts/hedging), price loads on world-demand shock |
| **G6** | NDIS/care economy unrepresentable; stale share_n_nmk; no nmk deflator/public wage | The dominant 2020s AU employment story (25%→31% share); Baumol cost pressure invisible | PEER-A PGHUC: deflator = ULC cost-plus ECM; public wages as scalers on market wage (no Phillips anywhere — validating restraint) |
| **G7** | Policy rule reacts to commodity-driven headline | RBA looks through ToT noise; the model tightens mechanically (the early dip in every commodity IRF) | (project-flagged open lever) |
| **G8** | Two-speed labour: no mining wage/spillover | Canonical 2005-12 question; aggregate stakes modest (2% share) | PEER-A wages indexed economy-wide with relative scalers — supports satellite-only |
| **G9** | pi_Q_m instant spot pass-through; mining SR output an orphan AR | Mis-times ToT→CPI→policy; supply disruptions (cyclones) have no price effect despite AU ≈50% of seaborne iron ore | DSGE-AUS Eq 15 (½-½); PEER-A PGMIN ECM with lags |
| **G10** | No depletion/fixed-factor stock | 10yr+ scenarios only | **No reference model has one either** — calibration switch suffices |

**Confirmed-by-references, keep as-is:** supply-driven price-taker mining (PEER-B classical split); σ_ibm=0 (DSGE Φ_z=20); λ_toti=0 (peer AU models household income excludes profits); κ_qk_m=0.51 (between DSGE K-elasticity 0.3 and PEER-A effminc-only); Leontief nmk employment; nmk acyclicality (ρ_nmk=0.21, β=0 — output-at-cost); additive narrowing.
**Tested-and-rejected, do not re-propose as-is:** L1 rate-sensitive mining capex; L2 RER export-volume elasticity; L3 free-estimated fixed factor; λ_toti; fiscal recycling into G (t=−1.1); ψ_qm>0 on *price* (the +4% GDP spurious channel).

---

## 3. The roadmap — four tiers by BK/regen cost

> Discipline rules: (a) every new `pcom_gap`/`dln_pcom` coupling estimated in matched form on the AR(0.60) accumulator (the M9 lesson) and units-class-checked; (b) belief-touching changes (anything altering the laws of `q_m_gap`, `dln_pcom`, `piQ`, `pi_w`, `yhat_*` states) are **bundled into ONE h_pac+pv regen batch** (the pipeline is push-button: `aux/regen_hpac.m` + `patch_hpac.py` + `build_pv_var.m`); (c) reporting satellites first, live promotion second (the b_ph_ih precedent); (d) gates after every step (`check_bk_var` + NONMON + `check_bk` ×2 + `check_moments`).

### Tier 0 — zero BK/regen risk ✅ **DONE 2026-06-11 (`0d9b13d`)** — all eight items implemented & gate-verified
> Results: 10% commodity boom → revenue +0.20pp-of-GDP peak / debt −0.86 cumulative; foreign income
> outflows +0.84pp peak (NFA honest); i_lh now 88% cash-anchored (100bp → +0.15 @Q9, was ~0.001);
> mining wage premium SIGNIFICANT (t=2.85) and visible; pi_g carries the nmk deflator slice;
> share_n_nmk 0.31; dep_m switch; inventories comment fixed. Royalty leg + phi_fo remain CALIBRATED
> pending ABS 5512/5302 downloads (TODOs in-code). One gate fix en route: check_bk n_exp tolerance
> aligned to Dynare's qz_criterium (a new unit-root accumulator showed 1.5e-8 QZ fuzz).
| Item | Fix | Data / estimation |
|---|---|---|
| **T0.1 Resource-fiscal satellite** (G1) | `rev_res_gap = χ_CIT·pcom_gap + χ_roy·pcom_gap(−1)`; `gov_bal_gap`; `gov_debt_gdp` accumulator (nfa idiom). **Do NOT route through tau_CIT_gap** (it is a rate instrument feeding uc_k — booms would turn contractionary) | χ_CIT=+0.24 in-repo (`estimate_tot_fiscal_channels.m`); royalties: ABS 5512/5506 GFS (download); pp-of-GDP percent class — seam-safe |
| **T0.2 Primary-income leg + GNI** (G2) | `inc_out_gap = φ_fo·(mining profit gap)`, φ_fo≈0.7 (IIP equity share); `nfa_gdp += −inc_out_gap`; `gni_gap = GDP + ToT gain − inc_out` reporting | ABS 5302 income debits (download); OLS on matched accumulator; closes the windfall accounting: households 0 (λ_toti), government χ (T0.1), foreigners φ_fo |
| **T0.3 i_lh re-anchor** (G3 step 1) | `i_lh = ρ·lag + (1−ρ)·(ω·i_au + (1−ω)·i_10y + spread)`; expect ω≈0.7–0.9 | RBA F5 + cash rate (in-repo); OLS |
| **T0.4 Mining wage satellite** (G8) | `pi_w_m` follower with the NEMIN pressure term `(dln_ib_m − dln_k_m)` | `abs_6345_wpi_by_industry_mining_*.csv` in-repo |
| **T0.5 share_n_nmk 0.25→0.31** (G6) | update carve-out weights (0.67/0.31/0.02) | Labour Account in-repo; NOT IRF-neutral (u_gap composition) → gate |
| **T0.6 nmk deflator, minimal** (G6) | wire the existing `pi_g` into `pQ_level` at the nmk weight (additive — never renormalise) | 1-line + SS entry; check vs 5206 O+P+Q IPD |
| **T0.7 hygiene** | fix stale inventories comment (:2633-42); re-estimate σ(ε_q_m) on the accumulator basis (open :1171 caveat); psi_iv re-test on final sales | in-repo; rerun existing estimators |
| **T0.8 depletion switch** (G10) | optional scenario wedge `− dep_m` in mining capacity, default 0 | none |

### Tier 1 — live changes, no belief regen (host-side terms & lag structure) ✅ **DONE 2026-06-11 (branch `industry-tier1`, 9 items + 1 seam fix, all gated)**
> Results: T1.1 capacity lag = estimated 4-16q gamma decay, mean 7.8q (commodity lobe +0.63%@Q15, was +0.80%@Q13);
> T1.2 DSR endogenized (rho 0.29/t=3.8, d2y_ss=5.91 => D/Y 1.48 = RBA E2; alpha_DSR /100 seam closed); T1.4 rents->CPI
> (phi_w t=3.3 + w_cpi_rent=0.065; pi_au moment 1.33->1.24); T1.3 hd_gap (NEW ABS 3101 ERP; rho_hd=0.714; PRICE leg
> +0.85 t=2.2 ADOPTED, rents/utilisation legs REJECTED wrong-signed); T1.6 Tobin-Q price-to-cost (jointly w/ T1.5:
> b_ph_ih=0.0778); T1.5 c_eg=+0.55 t=2.5 ADOPTED + i_lh switch REJECTED + **dln_ph rate-forcing /100 SEAM FIX
> (USER-RATIFY: monetary IRF -0.1847 -> -0.1217%)**; T1.7 NDIS leaf (differential +0.94%/yr, NDIS-era +2.04);
> T1.8 s_rent_m=0.50 quasi-rent reparameterization (bit-identical); T1.9 public wage follower (h=0, rho=0.196,
> NEW ABS 6345 sector WPI). Port harness 26/26 PASS. Residual cross-class item: a_ih_i (h_pac-locked) -> Tier 2.
| Item | Fix | Risk notes |
|---|---|---|
| **T1.1 Distributed time-to-build** (G5) | `κ·Σ_{j=4..16} w_j·dln_k_m(−j)`, Σw=1, Almon/geometric hump peaking ~8–12q (PEER-A uses 6–7q to capacity, +ramp) | BK-trivial (lags of a predetermined state); estimation leans on one boom episode — disclose CIs; constrain κ=0.51 (timing-only) |
| **T1.2 Endogenous DSR** (G3 step 2) | `DSR_gap = ρ·lag + (1−ρ)·d2y_ss·(i_lh − ss) + ε`, d2y_ss≈1.4–1.9 (RBA E2); then re-estimate α_DSR on Δ(DSR)→dln_c natively (**units trap: the current −0.10 is percent-on-percent; cross-class ×100 hazard documented**) | Backward chain; ECB-sanctioned shape (cash-flow, not Euler — the D1 demotion logic does not apply); watch combined consumption rate response vs gate bound |
| **T1.3 hd_gap population pressure** (G4) | `hd_gap = ρ_hd·lag + (dln_pop_bar − dln_k_dw)` (mean-reverting dwellings-per-capita ≈ inverse vacancy); legs in order: rents (`pi_Q_dw += φ_rd·hd_gap(−1)`) → dwelling gap (`ψ_hd` — the correct replacement for the zeroed ψ_dw) → house prices (`α_ph_hd`) | Negative-feedback loop (pop→K_dw closes it) but couples two ~0.95 states near the 1.087 resonance: estimate ρ_hd<1, run diag_eig_mode, smallest loop first |
| **T1.4 Rents → CPI** (G4) | structuralize `pi_Q_dw` (+wage and hd_gap terms) and add a `w_cpi_rent≈0.065` leg to `pi_au` (convex weights; deviation-space + pibar) | pi_au feeds the policy rule → gate; belief Phillips was estimated on actual CPI (incl. rents) so this *narrows* a belief/realized inconsistency |
| **T1.5 Expected capital gains, host-only** (G4) | `+ c_eg·dln_ph(−1)` in the housing-investment host (ECB-MC weight 0.4 as prior; PEER-A uses adaptive Δ4 gains) + switch housing rate i_gap→i_lh | **The documented BK-fragile spot** (:976-991, the old ph→ih→yhat loop) — estimated coefficient only, verify edim + Q200 reversion |
| **T1.6 Tobin-Q on price-to-cost** (G4/B7) | swap `ph_gap` → `(ph_gap − p_IH_gap)` in b_ph_ih (construction-cost margin; the report-only p_IH ECM becomes live) | regressor swap; re-run `estimate_housing_investment_structural.m` — 2021-24 cost surge is the suppressed identification |
| **T1.7 NDIS trend leg** (G6) | `nmk_trend = 0.95·lag + ε_nt` added to nmk potential AND routed into ln_N_nmk at ~unit Leontief loading (the trend elasticity the cyclical OLS couldn't see) | exogenous AR leaf; calibrate to Labour Account O+P+Q trend differential (~+1.2%/yr) + NDIS reports |
| **T1.8 PEER-B fixed-factor accounting** (G10-lite) | subtract a steady-state resource-rent share from the cash flow in the mining investment target (decreasing returns + sensible measured return, no re-architecture) | calibration (rent share from 5204 GOS split); complements κ_qk_m |
| **T1.9 Public wage follower satellite** (G6) | `pi_w_nmk = ρ·lag + (1−ρ)·pi_w(−h) + ε` (caps-then-catch-up); feeds the T0.6 deflator eventually; additive satellite — never recompose aggregate pi_w (double-count) | ABS 6345 public/private WPI |

### Tier 2 — ONE bundled belief/h_pac/pv regen batch (the expensive toll, paid once) ✅ **DONE 2026-06-11 (branch `industry-tier2`, a7cfb18) — one regen, all gates PASS**
> Results: T2.1 rho_pcomgap ESTIMATED 0.745 [0.695,0.785] + joint M9 re-run (commodity loading now t=2.06);
> T2.2 psi_qm_wd=+0.199 (t=2.2) ADOPTED in realized+belief q_m laws / phi_q REJECTED (wrong-signed);
> T2.3 pass-through on NEW ABS 6457 bulk EPI: a0=1.22 (t=21), lag ~0 (½-½ prior NOT supported), rho=0.22;
> T2.4 China IS the world-demand leg (b_cn=+1.00 t=3.2, new cn_gap leaf; b_us insig verbatim; rho_pcom 0.384;
> belief stays coarse AR = the sanctioned relabel); T2.5 kappa_spill=+0.39 (t=0.6) verbatim ~0 as predicted;
> T2.6 w_pq_dw=0.0928 wired (weights sum ~1); +T2.7 carried a_ih_i seam closed (display ±0.3132, /100 explicit,
> h_pac_ih rate loading -0.048->-0.0044). Honest shock stds (eps_pcom 6.49 was 3.0). Monetary IRF -0.0810%
> (T2.7 x25 correction — ratification-relevant); 10% commodity boom -1.04%@Q3 / +0.88%@Q16. MOMENTS at honest
> input variance now QUANTIFY the not-rescaled propagation seams (yhat 2.7, dln_ib 14x) — the deep-audit
> coupling-rescale user call is the binding model-quality item. Port harness 31/31 PASS.
| Item | Fix |
|---|---|
| **T2.1 Estimate ρ_pcomgap** (G5) | fit the accumulator persistence to the RBA ICP gap; **then re-run the M9 mining ECM jointly** (one command) — ToT persistence becomes data, not a free choice |
| **T2.2 q_m_gap world-demand channel** (G9) | `+ ψ_qm_wd·ŷ_us(−1)` — a *quantity* rationing channel (NOT the rejected price channel; fraction×fraction seam-safe); plus the AU-supply→world-price feedback `dln_pcom −= φ_q·ε_q_m` (Pilbara outages move the index; event-study identification) |
| **T2.3 pi_Q_m lag structure** (G9) | estimate ρ_pQm + 2-lag AUD-ICP distribution (DSGE ½-½ as prior; contract/benchmark lags) against the mining IPD |
| **T2.4 World-demand upgrade** (G5) | China/trading-partner proxy in dln_pcom (both realized AND belief laws) — or first, the regen-free relabel: fold China into re-estimated ρ_pcom/σ and treat ε_pcom as the China shock |
| **T2.5 Wage spillover test** (G8) | `+ κ_spill·share_n_m·(dln_ib_m−dln_k_m)` in pi_w; expect ≈0 at 2% share — write back verbatim either way (that IS the two-speed answer) |
| **T2.6 Un-zero the dw/nmk slice of pQ_level** (G4/G6) | additive `+ w_pq_dw·p_Qdw_level` (+ nmk via pi_g) with matching SS — completes T0.6/T1.4 |

### Tier 3 — regime/scenario options (no live change)
| Item | Fix |
|---|---|
| **T3.1 Policy look-through** (G7) | a paired regime (like O2): rule reads `pi_au_xres = pi_au − w_pass·(dln_pcom+Δe)`; belief sync required → implement as a -D config, not a live parameter |
| **T3.2 Commodity sub-indices** (G5) | reporting-only bulk/LNG legs for scenario construction + the T0.1 revenue split (royalties bulk-heavy); **never** split the live index (belief states + seam surface) |

### Sequencing
**Phase A (1 sitting each, zero regen):** T0.1 → T0.2 → T0.3 → T0.5 → T0.6 → T0.7 (+T0.4/T0.8 anytime). This alone makes commodity scenarios fiscally and externally honest.
**Phase B (live, gated one at a time):** T1.1 (the biggest IRF-shape fix) → T1.2 → T1.4 → T1.3 (legs in order) → T1.6 → T1.5 (fragile, last of the housing set) → T1.7/T1.8/T1.9.
**Phase C (one regen batch):** T2.1+T2.2+T2.3+T2.4(+T2.5, T2.6) together; regenerate h_pac+pv once; full gate suite + moments.
**Phase D:** T3 regimes as scenario demand arises.

**Data downloads needed (everything else is in-repo):** ABS 5512/5506 (royalties), 5302 income debits, 5352 IIP equity share, 6401 CPI-rents, 3101 population/NOM, 8731 approvals, NDIS quarterly reports, China IP/trading-partner demand.

---

## 4. What we deliberately will NOT do
Full WAPRO-style labour reallocation (needs a market-clearing layer the architecture lacks — same verdict as the rejected WAPRO port); a live multi-commodity price block (belief-state explosion); health/edu/pubadm three-way split (no distinct transmission); Commonwealth/state fiscal split (no financing side to receive it); negative-gearing/investor demand (nonlinear, tax-code-specific); an exploration/depletion stock (no reference model has one; T0.8 switch suffices); forward-looking TWI equilibrium (PEER-A's +40-lead — the backward β_s_tot is the analogue).
