<!-- model-sha1: 8e5eca8ce1626a1f44a3c8b5c117a473b3d5499f | repo-head: e675dac | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-08 -->
<!-- Cross-model comparative read (FR-BDF / ECB-BASE / ECB-MC / peer AU models), investment & capital block agent report. Verbatim agent output; synthesis in SYNTHESIS.md. -->

## Investment & capital — comparative findings

Model stamp: mod_sha1 8e5eca8c, head e675dac, REGIME=0 (all AUSPAC values below read via `model_facts.py` from the compiled object, 423/93/720).

### AUSPAC block map (brief, cited)

- **Non-mining business investment**: PAC `diff(ln_ib_level_nm)` (`au_pac.mod:2221`) — EC speed b0_ib=0.096, growth-neutral PAC gain kappa_pac_ib (`:4029`), demand accelerator b3_ib=0.69 (calibrated-disclosed), Tobin-Q capital-ratio leg lambda_kacc=0.05 on (ln_N_eff+ln_lambdaN−ln_K_nm). Target `ib_hat` (`:2156`) = AR(ρ=0.694) toward CES capital demand `ln_QN_nm_cyc − sigma_nm·rKB_hat`, sigma_nm=0.5366.
- **User cost**: `uc_k = (wacc − pibar_au) + 100·delta_k − (pi_ib − piQ_dom) + alpha_CIT·tau_CIT_gap` (`:2792`); wacc = COE/bank/BBB blend (`:2854`) with a leverage financial accelerator in the spreads (kappa_lev_LB/BBB·lev_nfc_gap, `:2839,2842`); enters investment via `rKB_hat` with loading a_rKB_uc=60 on uc_k_gap/100 (`:2162`). alpha_CIT=0.02 (`:3964`).
- **Mining**: `dln_ib_m` ECM (`:2385`) to `ib_m_hat = theta_ibm_cf·(1−s_rent_m)·pcom_level/100 − sigma_ibm·i_gap/100 + ln_Leff_cyc` (`:2372`), theta_ibm_cf=1.9898, **sigma_ibm=0** ("dropped (rate-insensitive)", `:1460`); time-to-build capacity ratchet on ln_K_m lags 4–16 (`:2446-2451`).
- **Housing**: PAC `diff(ln_ih_level)` (`:2176`) with Tobin price-to-cost `b_ph_ih=0.0778·(ph_gap−(p_IH−p_C)/100)`, capital-gains momentum c_eg=0.5481, kappa_ih_pop=1. Target `ih_hat` (`:2182`) on ln_Leff_cyc + rate/inflation/u gaps; user-cost LEVEL legs retired (a_ih_uc=0 `:2046`, beta_phuc=0 `:2043`). Ownership user cost `uc_h_gap` (`:3375`) feeds `ph_eq` only.
- **Capital**: log-linear PIM for business/mining/gov/dwellings (`:2349,2395,2415,2517`), δ = 0.0134 / 0.0154 / 0.01229 / 0.00718 (constants).
- **Inventories**: stock-gap EC `iv_stock = (1−0.2553)·iv_stock(−1) + 0.1978·yhat_au(−1) + eps_iv`, `iv_gap = Δiv_stock` (`:3096-3098`), plus PEER-A-derived farm (`iv_ag`) and mining (`iv_m`) positions (`:3100-3103`).
- **Capacity utilisation**: no survey variable; mining utilisation is q_m_gap, export capacity is ln_wdr_cap (`:2461`); non-mining utilisation implicit in yhat.

### Findings (ranked)

**F1. The corporate-tax wedge in `uc_k` is a free-floating gap term; both models that tax it structurally pin the loading — and one adds a depreciation-allowance offset** [Promise: high] [Effort: M]
- *AUSPAC now*: `+ alpha_CIT·tau_CIT_gap` with alpha_CIT=0.02 calibrated, tau_CIT_gap an AR(1) with automatic-stabiliser cyclicality (`:2792, :3328-3329`). The SS user cost carries **no** tax level; the loading is untied to any structure [stated].
- *ECB-MC*: business user cost is **grossed up by 1/(1−τ)**: `DE_BU_U_ITR = 400·Y_ITD(−1)·(δ + r − (1−δ)·capgains)/(1−DE_BU_S_DTN)`, S_DTN = business investment tax rate (ecb-mc code appendix, BUSINESS block) [stated].
- *PEER-B*: after-tax cash-flow q — `(1−rtt_ggbu)·(nominal VA − wages − production taxes)/(P_I·K(−1)) + rtt_ggbu·δ_ann/400` — CIT multiplies operating cash flow **and** the tax value of depreciation allowances is added back (`references/peerb/7.investblock.prg:39-43, 309-313`) [stated].
- *PEER-A*: taxes inside the CES marginal products (rtg, rtpr), an inflation non-neutrality term `a2qinv·fie` in the cost-of-capital denominator (A1e/A3b), and `(1−rtcre)` on the dwelling rent yield (C4A) [stated].
- *FR-BDF*: **explicitly none** — wp736 p.62 fn.48 "left for further research"; still absent in the 2026 update [stated].
- *Gap & why*: AUSPAC has the right lever but an arbitrary gain. Linearising the ECB-MC form gives alpha_CIT ≈ uc_k_ss/(1−τ_ss) per unit of τ-gap — a derivable number, not a guess — and the PEER-B allowance term says an instant-expensing/investment-allowance scenario should *partially offset* the δ-component, which the current single additive term cannot represent. This matters exactly where a Treasury-adjacent AU model gets used (CIT-rate and accelerated-depreciation scenarios).
- *Adoption*: keep the gap form (BK-safe, zero new states); re-derive alpha_CIT structurally from uc_k_ss and τ_ss≈0.30, optionally with a Hall–Jorgenson (1−τz)/(1−τ) two-term split; disclose as calibration per the coefficient policy. *Risks*: must first pin down tau_CIT_gap's unit class (fraction vs pp — the classic 100× seam); changing a live uc_k loading triggers the full §3 battery + repin.

**F2. The expected-capital-gains leg of `uc_k` is unsmoothed one-quarter realized inflation; every family model filters it** [Promise: med-high] [Effort: S]
- *AUSPAC now*: `−(pi_ib − piQ_dom)` contemporaneous (`:2792`), amplified into the target by a_rKB_uc=60 on uc_k_gap/100 (`:2162`) [stated].
- *ECB-MC*: capital gains enter as `(1−δ)·HGPDR` where HGPDR = 0.975·HGPDR(−1) + 2.5·Δlog(relative price) — a slow filtered expectation [stated]. *ECB-BASE*: eq. (10) has −(1−δ)·ΔRP, and the housing twin (18) uses a **moving average** of past relative price growth for EΔrp (WP2315 pp.17-20) [stated]. *FR-BDF*: deflates by PV(πQ) — an E-SAT expected present value, not current inflation — and multiplies by the relative price **level** P_IB/P_Q (wp736 eq. 65 p.62) [stated].
- *Gap & why*: a one-quarter pi_ib blip (import-price passthrough hits pi_ib via beta_pib_m, `:3045`) moves AUSPAC's user cost one-for-one on impact, where the whole family sees a heavily damped expectation. With the ×60 gain this is a plausible source of high-frequency noise in the ib response; also the (1−δ) weight and relative-price level factor are absent (minor).
- *Adoption*: one new backward state `eg_ib = ρ·eg_ib(−1) + (1−ρ)·(pi_ib − piQ_dom)` and read `−(1−delta_k)·eg_ib` in uc_k. Backward-only → BK-safe; SS unchanged (eg_ib_ss=0). *Risks*: retimes the monetary and import-price IRFs → full battery + repin; ρ is a calibration to disclose (ECB-MC uses 0.975).

**F3. Mining investment has no discounting/hurdle-rate object at all — both Australian comparators solve the same "rates don't move mining capex" fact with a slow hurdle rather than deletion** [Promise: med] [Effort: M]
- *AUSPAC now*: sigma_ibm=0 (dropped as insignificant, `:1460`); ib_m_hat reads only the quasi-rent cash-flow level and ln_Leff_cyc (`:2372`) [stated].
- *PEER-A*: required return RRMINT = 0.95·RRMINT(−1) + 0.05·[(real long rate + risk + δ)·P_I/P_gva] — a deliberately sluggish hurdle — plus a resources **equity-price** q (QRES, driven by world commodity prices) feeding IMIN (A2b–A2e) [stated]. *PEER-B*: mining cc includes the real 10-year rate (`7.investblock.prg:193,344`) with I/K responding at 0.09 to the cash-flow-minus-cc gap [stated].
- *Gap & why*: the insignificance AUSPAC estimated was on the **instantaneous policy-rate gap**; the comparators' claim is that mining discounts at a long real rate through a multi-year smoother — a specification the original regression never nested. Consequence today: permanently higher world real rates would leave AUSPAC mining capex untouched, which is hard to defend for LNG-scale projects.
- *Adoption*: re-estimation candidate (not a re-litigation — the closed items list does not cover sigma_ibm, and the estimate being *insignificant* means the "never impose against a significant estimate" rule does not bind): test `hurdle_m = 0.95·hurdle_m(−1) + 0.05·(i_10y real gap)` in ib_m_hat. *Risks*: the Route B1 belief h-vector was minted on the current target — a target respec needs the documented-seam treatment or regen; park unless the re-estimate is significant.

**F4. FR-BDF's 2026 update independently converged on AUSPAC's spread-side financial accelerator — and made two admissions AUSPAC can use** [Promise: med, mostly validation] [Effort: S]
- (a) The update's biggest investment change is leverage-dependent BLR/BBB spreads (`s_j = κ0 + κ1·D/E`, update p.55 eq. 50) — AUSPAC already has exactly this (kappa_lev_LB/BBB·lev_nfc_gap, `:2839,2842`). Worth a one-line RDP note: this is now family-standard, not an AUSPAC idiosyncrasy [stated].
- (b) FR-BDF found the investment–user-cost correlation **structurally unstable over the QE era** and moved σ's identification to the employment equation (update pp.16-18, σ=0.4951). AUSPAC's sigma_nm=0.5366 lands on the same value range, but the cheap insurance is to confirm (or document) that its identification does not lean solely on the investment/user-cost moment — if it does, the FR-BDF instability finding applies to AU's low-rate decade too [inferred].
- (c) The update replaced *exogenous-trend anchors* for firm targets with quasi-endogenous ones because they "suppressed the propagation of shocks" (p.52). AUSPAC's ib anchor is already quasi-endogenous (closed, A2); the **ih** income anchor is the exogenous ln_Leff_cyc (`:2170-2171,2182`) — adopted for the documented self-chasing-overshoot reason, so this is an interaction note only: if housing IRFs ever look over-damped, the FR-BDF-update mechanism is the first suspect. Not a proposal to re-open A2.

**F5. No profitability/Q *level* anywhere in non-mining investment — family-consistent, but both AU models carry one** [Promise: low-med] [Effort: S (diagnostic) / L (live)]
- *AUSPAC now*: target is pure CES-at-user-cost; the only cash-flow logic is the growth accelerator b3_ib (which is exactly how ECB-BASE motivates its θ·Δy term, WP2315 p.18) and mining's quasi-rent target [stated]. *FR-BDF*: explicitly no profit/Q term (wp736 p.61-62) [stated]. *PEER-B*: the entire equation is cash-flow q (ar_cf vs cc, `prg:146,326`); *PEER-A*: (q−1) level terms from CES marginal products in every industry equation (A1f, A3c) [stated].
- *Gap & why*: an AU-specific empirical regularity (both local models kept profitability levels through their histories) that the FR-BDF lineage deliberately omits. Given the no-std-matching ruling and lambda_kacc closure, the case for live wiring is weak; the case for *measurement* is decent.
- *Adoption*: report-only satellite `q_nc_rep = (cash-flow rate proxy)/uc_k` to see whether its level would have Granger-added to dln_ib residuals — evidence first, wiring only if it earns it. *Risks*: none at diagnostic stage; live wiring would need an income-side cash-flow object AUSPAC doesn't currently construct.

**F6. Inventories: the ECB-MC transfer is present and matched; the only genuinely novel reference feature left is PEER-A's import-absorption term** [Promise: low] [Effort: S]
- *AUSPAC now*: iv_stock stock-gap EC + Δ-flow (`:3096-3098`) is functionally the ECB-MC SIVR spec (stock ECM to a trend stock/GDP ratio, growth pass-through) in de-drifted gap form — the identified transfer win **is implemented**; not missing [stated]. FR-BDF and ECB-BASE model inventories not at all (FR-BDF: zero mentions; ECB-BASE: constant-residual item, WP2315 p.52 fn.42) [stated].
- *PEER-A*: five sectoral stock-to-**sales** ECMs with sales-growth accelerators, and in retail/wholesale a `(mgs−msrv)/egoods` import-surge absorption term in the target (A14C/A14D) [stated]; the farm/mining positions were already transferred (Stages M/O).
- *Gap & why*: the import-absorption term is the one channel with no AUSPAC analogue — import surges buffering into stocks before demand — potentially relevant to the m-leg timing of the (closed) wedge machinery. Register constraint: the inventory-door rulings forbid using inventories to close identity wedges; this would be a *behavioural* term in iv_stock, which is a different act — but the payoff is small and the sd_gap decomposition scored inventories as a zero accounting leg. Note-and-park.

### Deliberate divergences that are fine (brief)

- **Log-level PAC vs I/K-rate equations** (peer AU models): AUSPAC is FR-BDF/ECB-family by design.
- **Potential reads actual capital** — closed; FR-BDF states the same choice verbatim (wp736 p.40 fn.32).
- **No survey capacity-utilisation variable**: FR-BDF and ECB-BASE have none either (FR-BDF's update TUC regressor is insignificant *and undefined in the paper*); AUSPAC's q_m_gap + ln_wdr_cap cover the margins that matter for AU.
- **Retired housing user-cost LEVEL legs** (a_ih_uc=0, beta_phuc=0): mirrors FR-BDF's own weak estimates (γ3=−0.071; the update's house-price α1 insignificant at s.e. 11.46) — the non-identification is not an AUSPAC defect.
- **Constant depreciation rates** vs FR-BDF/PEER-B time-varying δ: incompatible with the stationarised BGP monolith at reasonable cost; the secular δ drift (rising IP/software share) is a data-vintage question, not a model one.
- **Trend-inflation Fisher anchor** (pibar_au) in uc_k: functionally FR-BDF's PV(πQ) smooth anchor; only the relative-price leg diverges (F2).

### Could not verify

- ecb-re-base (WP2965) investment-block re-estimates in detail — only confirmed business investment appears in its re-estimation table; coefficients not extracted.
- Whether AUSPAC's `dln_ph` short-run carries any credit-flow term analogous to the FR-BDF update's Δmortgage-debt regressor (that equation was not read this pass) — [unverified].
- tau_CIT_gap's unit class (fraction vs pp) — must be established before any F1 re-derivation; alpha_CIT=0.02's implied semantics depend on it.
- PEER-B prose (peerb.pdf) — code used as the authority throughout, per the code-verified pedigree.
- ECB-BASE "capital services": WP2315 explicitly sets the stock-vs-services distinction aside; the capital-services concept in this family belongs to FR-BDF, which AUSPAC's ln_K_nm CES input matches in spirit.
