# Business + dwelling investment spec + coefficient sense-check vs FR-BDF (both vintages), ECB-BASE, MARTIN, peer AU models

<!-- model-sha1: 617e98871d44cb7c2a22127d5bd9e6c43cf28f4b | repo-head: cb0b889 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-18 -->

Question (principal, 2026-08-18): the consumption pass (`research/comparators/consumption_family_check_2026-08-18/FINDINGS_consumption_vs_family_specs.md`) established that AUSPAC's C/GDP monetary trough ratio of 1.69 is a **composition** residual: the family sits below 1 because its GDP falls are investment-led (ECB-BASE BI ≈ −3%, MARTIN dwellings ≈ −2%), and at those sizes AUSPAC's ratio would be ≈ 0.94 with C untouched. This document is the decisive other half: are AUSPAC's BI and IH blocks the same machines as the parents, and where exactly do the BI −1.31 vs ECB −3 and IH −0.46 vs MARTIN −2 gaps live?

Register context (authoritative rulings, §1.-50 RESOLVED 2026-08-14, quoted where used): `a_ih_uc` at the AU estimate −0.4966 with "the ~5× divergence remains open-disclosed at the assignment site" and the family value "~−8 … BLOCKED by the significant estimate (2026-06-14 lesson)"; `chi_i10y_pv` 4.00 → 1.00 (the PEER-B −0.55 "was PEER-B's ENTIRE reduced-form 10y equation — transplanted on top of AUSPAC's explicit EH term"); `b0_ib` "CLOSED NEGATIVE … The slow BI transmission is the AU data; do not re-chase"; dwellings ACQUITTED ("the 2022–24 conditional sim imputes −1.99 pp of dwelling drag — MORE than the entire observed decline (−1.28%) … MARTIN-scale would impute ≈−8 … Closed as accept-with-evidence"). None of these is re-litigated below; new reference-side equation facts bearing on them are flagged in §5(b) for adjudication.

Sources read this session (six independent extraction passes; page/line citations per pass):
- **AUSPAC live**: compiled model FRESH (mod_sha1 617e9887); `dynare/au_pac.mod` :2088–2157 (BI), :2112–2118 + :3311 (IH), :2684–2754 (rate chain); `probe_ratio(0)` re-run on `stdshock_regime0.mat`.
- **FR-BDF 2019**: wp736 §4.6.2–4.6.3 pp.61–68, Tables 4.6.9–4.6.18; shock §5.2.1 pp.105–106.
- **FR-BDF update**: WP #1044 (May 2026) §3.5.2–3.5.3 pp.45–56, Tables 3.5.6–3.5.16; shock §4.1 pp.94–96.
- **ECB-BASE**: wp2315 §3.1.1–3.1.2 pp.16–21, Tables D.3/D.4 p.96, Figs D.3–D.6 pp.110–113; **ECB-(RE)BASE** wp2965 Figs 2–4 pp.33–35.
- **MARTIN**: RDP 2019-07 Online Appendix eqs (26)–(40) pp.13–17; RDP §5.1; RBA Bulletin Apr 2025 pp.11–17.
- **PEER-B**: `references/peerb/7.investblock.prg` (code authoritative) + `15.finblock.prg`; **PEER-A**: Equation Listing EV (symbolic — all behavioural coefficient values NOT FOUND).

Anchors verified this session (100bp eps_i, R0): GDP −0.346 @Q8, BI −1.309 @Q10, IH −0.462 @Q7, C −0.583 @Q11, C/GDP 1.69.

---

## 1. Architecture: is each block the same machine as the parents?

### 1a. Business investment — YES, and more tightly FR-BDF-conformant than consumption is: the short-run block is numerically identical to WP1044

AUSPAC non-mining BI (`au_pac.mod:2157`, compiled values):

```
Δln ib_nm = b0_ib·(îb−ib)₋₁ + b1_ib·Δib₋₁ + b2_ib·Δib₋₂ + PAC_expectation
            + b3_ib·Δ(demand gap)₋₁ + λ_kacc·(capital stock gap w/ user-cost term) + ε
îb = ρ_ib·îb₋₁ + (1−ρ_ib)·(ln_QN_nm_cyc − σ_nm·rKB_hat)      [CES capital demand at the user cost]
b0_ib 0.096, b1_ib 0.33, b2_ib 0.11, b3_ib 0.69, σ_nm 0.5366, λ_kacc 0.05, ρ_ib 0.694
uc chain: i_10y(EH + tp − chi_i10y_pv·100·pv_u_gap) → WACC(0.5 COE/0.3 LB/0.2 BBB, leverage
spreads κ_lev 0.0115/0.0191) → uc_k → rKB_hat(ρ 0.162, a_rKB_uc 33.874)
```

FR-BDF, both vintages (wp736 eq. 63–65 pp.61–62; WP1044 eq. 44–46 pp.50–52) — the same skeleton term for term: CES first-order-condition target with elasticity σ to the WACC-based real user cost (no Tobin-Q, disclosed p.62), second-order PAC (β0 EC + two Δ lags), PV expectation stack split into gap components "to obtain a dampening of partial equilibrium impulse responses" (wp736 p.61), growth-neutrality on the trend, and an ad-hoc demand-gap accelerator β3. Corroborations that matter:

1. **AUSPAC's four BI short-run coefficients ARE WP1044 Table 3.5.13, digit for digit**: b0_ib 0.096 = β0 0.096; b1_ib 0.33 = β1 0.33; b2_ib 0.11 = β2 0.11; b3_ib 0.69 = β3 0.69 (WP1044 p.53). Given b3_ib is register-disclosed as CALIBRATED (§1.-4), the block is a deliberate transcription of the updated parent — and §1.-50(c)'s x7 re-estimate independently found the AU data wants b0 *slower* (0.002–0.024, t ≤ 0.6), so 0.096 is "generous if anything" (register, verbatim).
2. **The target is the same object**: σ_nm 0.5366 vs FR-BDF σ 0.53 estimated (2019) → 0.4951 calibrated-to-supply-CES (2026, p.50). AUSPAC's tying of σ_nm to the supply block is exactly the WP1044 move. ECB-BASE is the cross-family fork here: its Cobb-Douglas target has **implied UC elasticity −1 of K\*** (wp2315 eq. 11 p.18) — ~2× the FR-BDF/AUSPAC branch by design.
3. **The rate object is the 2019 parent verbatim**: WACC weights 0.5/0.3/0.2 = wp736 exactly (WP1044 re-weighted 0.51/0.35/0.14, p.54 — a minor vintage lag, not a spec gap); uc_k = (wacc − expected infl) + δ − capital gains + relative-price and CIT legs matches wp736 eq. 65 / wp2315 eq. 10. AUSPAC's NFC leverage spreads (κ_lev_LB 0.0115, κ_lev_BBB 0.0191 on `lev_nfc_gap`) are the WP1044/Dees et al. financial-accelerator class (κ1 = 0.005/0.004, Table 3.5.16 p.55) — AUSPAC already carries the parent's 2026 credit extension, at ~2× the parent's loadings.
4. **The expectation term**: AUSPAC's REGIME=0/2 branch is the growth-neutral kappa form `kappa_pac_ib·(target − îb)` (:2152), i.e. the structural analog of wp736's deterministic `(1−β1−β2)` trend weight — the 2019 parent's design. ECB-BASE's BI equation scales its whole EC+PV bracket by (1−θ^ib) = 0.5 (cash-flow-constrained share, wp2315 eq. 14 + fn.12) — the same cross-family cohort-aggregation fork the consumption pass identified; note ECB's *effective* EC speed (1−θ)·a0 = 0.5×0.169 = 0.0845 ≈ AUSPAC's 0.096 anyway.
5. **Mining carved out with no direct rate channel is family-standard**: AUSPAC's mining leg (weights 0.79/0.21, commodity-price driven, live frozen h-vector, kind='dl' per §1.-46) matches MARTIN eq. (34) (γ −0.05, relative resource prices, "no interest rate anywhere"), PEER-B's separate mining equation, and PEER-A's mining block insulated behind commodity prices/equity valuations and a 0.05/q-smoothed required return.

Genuine architecture deltas vs the parents, all disclosed: (i) AUSPAC adds a λ_kacc = 0.05 Tobin-q stock-gap leg FR-BDF explicitly lacks (small, AUSPAC-specific); (ii) the target carries ρ_ib_aux = 0.694 AR smoothing where wp736's target was unsmoothed — see §5(b) on WP1044's anchor critique; (iii) the 10y premium leg is discussed in §3. **Peer non-comparators**: MARTIN's BI is a different machine (GNE-ratio ECM, EC −0.07, 0.4 calibrated on the cost of capital, one Δ2gne term, R² 0.14, no short-run rate at all); PEER-B is a cash-flow-q partial-adjustment rate equation with static expectations (β1 0.09 imposed, lag 0.85-est/0.9-model — a code-internal discrepancy at `7.investblock.prg:146` vs `:326`); PEER-A has no aggregate BI equation at all (nine industry i/k equations, all coefficients NOT FOUND). None of the three can arbitrate the PAC spec; all three corroborate slow EC speeds (0.05–0.20) and rate-via-user-cost-only.

### 1b. Dwelling investment — the machine is FR-BDF/ECB-conformant in form; the AU-specific content is the cash-rate mortgage anchor and the acquitted loading

AUSPAC (`au_pac.mod:2112, :2118, :3311`):

```
Δln ih = b0_ih·(îh−ih)₋₁ + b1_ih·Δih₋₁ + PAC_expectation + b3_ih·Δŷ + c_eg·Δln ph₋₁
         + κ_ih_pop·Δln pop_bar + ε                       [b2_ih = 0, b_ph_ih = 0 retired]
îh = ρ_ih·îh₋₁ + (1−ρ_ih)·[income + scarcity] + a_ih_uc·uc_h_gap₋₁ + a_ih_ph·ph_gap₋₁
     − a_ih_pnew·(p_IH−p_C)₋₁/100 + …                     [a_ih_i = a_ih_pi = a_ih_u = 0, XM-H1]
uc_h_gap = (i_lh − ss)/100 − π_gap/100 + τ_prop_gap − c_eg_h·Δln ph₋₁   [ECB-BASE eq.18 analogue]
i_lh: ω_lh = 1 (cash-rate anchored, AU variable-rate institutional), ρ_lh 0.7917
b0_ih 0.5397, a_ih_uc −0.4966 (LR −1.65), c_eg 0.5481, b3_ih 0.2179, a_ih_ph LR 0.144,
a_ih_pnew LR 0.577, κ_ih_pop 1.0
```

Term-for-term against the parents:
- **Target structure = FR-BDF eq. 36 / wp736 eq. 66**: permanent income (unit elasticity), negative relative price of new housing, positive existing-house-price leg, and a user-cost term. AUSPAC's linear, centered, contemporaneous-class user cost is specifically the **WP1044 form** (which replaced the 2019 log-form, p.45) and the ECB-BASE empirical uc^H (eq. 18 p.20, cited in the `.mod` at :3913). The 4:1 a_ih_pnew:a_ih_ph ratio mirrors wp736's γ1/γ2 = −2.2/0.55.
- **Short run = the family PAC + accelerator + house-price-momentum trio**: b3_ih on Δŷ (FR-BDF β2, ECB θ1), c_eg on lagged Δph (FR-BDF β3, MARTIN α2, PEER-B's inactive 0.025 variant), plus AU-specific population/scarcity legs with an PEER-A pedigree (hd_gap ≈ qdemd, `EV:1549` a11dw; κ_ih_pop ≈ a5dw).
- **The rate object is the family's fastest**: every comparator routes housing through a slower rate — FR-BDF's bank lending rate ECMs to the **10y** (α4 0.66–0.67 own-lag), ECB-BASE uses the **NFC lending rate** (firm-side block), PEER-B the **real 10y** plus a small cash-slope leg, PEER-A a rigl/ri90 mix in the Q plus the mortgage rate in affordability terms. AUSPAC's ω_lh = 1 cash-anchored i_lh with ρ_lh 0.79 is the MARTIN choice (variable-rate mortgage market) and is institutionally right for AU — the IH gap cannot be blamed on pass-through.
- **What the family carries that AUSPAC does not**: (i) a **direct Δ-nominal-rate term in the investment equation itself** — MARTIN α1 −2.65 on (1/4)Δ4NMR/100 (eq. 26), PEER-B's hardcoded −0.000095625·Δ4(rcash−ri10) slope leg (`:242/:370`), PEER-A's a4dw mortgage-servicing affordability change (`EV:1540-1543`): three of four AU-relevant comparators. FR-BDF and ECB-BASE do **not** carry one — this is an AU-cohort term, not a parent term. (ii) a **rate term inside the house-price equation**: MARTIN eq. (27) β1 = −0.18 on RMR **unscaled** (⇒ LR ≈ −18% real house prices per 100bp — the origin of most of MARTIN's dwelling sensitivity), and WP1044 rebuilt its housing price from AR(2) to a structural ECM on user cost (α1^P −16.95) and mortgage-debt growth (p.49). AUSPAC's house-price uc reader `beta_phuc` is retired at 0 (closed). See §5(b).
- **Verified inert/hygiene**: `kappa_mort` multiplies λ_hyst = 0 (inert, closed); ⚠ the :3919–3924 comment still narrates a_ih_uc = −0.3132 vs live −0.4966 at :1972 (historical text per the register — but it sits at the equation, not in a dated doc; cheap to `[superseded]`-mark). ⚠ Reconciliation owed: the extraction found the `h_pac_ib_nm_*`/`h_pac_ih_*` literals **assigned but read by no live equation** in the production branch (growth-neutral kappa forms at :2152/:2107 instead), yet §1.-50 regenerated `h_pac_ih` as part of the resolution — either the literals feed the kappa/PV derivation off-equation or they are dead-name-class (`find_dead_names.py` family-shield territory, Check N S3). [stated by extraction; not adjudicated here].

## 2. Coefficient sense-check

| coefficient | AUSPAC | family bracket | verdict |
|---|---|---|---|
| **BI** EC speed b0_ib | 0.096 | FR-BDF 0.085 (2019) → **0.096 (WP1044)**; ECB effective (1−θ)a0 = 0.085 (raw 0.169); MARTIN −0.07; PEER-B 0.10–0.15 | **IN — identical to WP1044**; AU re-estimate wants slower (closed negative) |
| BI Δ lags b1/b2_ib | 0.33 / 0.11 | FR-BDF 0.29/0.20 → **0.33/0.11**; ECB a1 0.665; PEER-B lag 0.85–0.9 | **IN — identical to WP1044** |
| BI accelerator b3_ib | 0.69 on Δ(demand gap) | FR-BDF β3 0.58 → **0.69**; MARTIN 0.5 on Δ2gne (calibrated); ECB θ^ib 0.5 (calibrated, ×Δy₋₁) | **IN — identical to WP1044** (calibrated-disclosed §1.-4) |
| target UC elasticity σ_nm | 0.5366 | FR-BDF 0.53 → 0.4951; MARTIN 0.4 calibrated (financial legs); ECB **1 implied** | IN on the FR-BDF branch; ECB's −1 is a cross-family fork |
| target persistence ρ_ib_aux | 0.694 | no exact family object; nearest: WP1044 quasi-endogenous anchor AR(1) **0.53**; wp736 deterministic (fully rigid) | between the two vintages; see §5(a) provenance check |
| WACC weights | 0.5/0.3/0.2 | wp736 **exactly**; WP1044 0.51/0.35/0.14 | IN (2019 vintage) |
| leverage spreads κ_lev | 0.0115/0.0191 | WP1044 Dees-class 0.005/0.004 | IN — same class, ~2× parent [unverified whether same leverage units] |
| λ_kacc stock gap | 0.05 | no comparator (FR-BDF: no Q; PEER-A a4i values NOT FOUND) | no bracket — small, AUSPAC-specific |
| chi_i10y_pv | 1.00 (flight-to-quality damping) | PEER-B −0.55·u-gap inside its 10y eq (same damping direction); ECB: term premium + spreads **responding to expected output gap = amplifier** delivering ~2/3 of its BI trough (Fig D.5) | resolved §1.-50(b); direction split across the family — see §3 |
| **IH** EC speed b0_ih | **0.5397** | FR-BDF 0.056 → 0.12; ECB 0.096; MARTIN −0.09; PEER-B 0.10 | **OUT — 4.5–10× faster than every family member** (estimated, fix-fleet 2026-07-23; fast-EC-shallow-target inversion, §3) |
| IH user cost a_ih_uc (LR) | −1.65 per pp | disclosed family "~−8" (register); ECB β1 −0.16 (their uc units); FR-BDF 2019 log −0.071 → **2026 linear γ3 −11.6** [units inferred: ≈ −11.6% per 100bp sustained] | **OUT low ~5× — closed ruling** (estimate-blocked, episode-acquitted); WP1044 is new evidence, §5(b) |
| IH accelerator b3_ih | 0.2179 | MARTIN 0 (trend terms only); FR-BDF β2 0.34 → 0.50; ECB θ1 **1.05** | low side of family — IN only vs MARTIN; §5(a) candidate |
| house-price momentum c_eg | 0.5481 | MARTIN α2 0.88 (Δ3rph); FR-BDF β3 0.32 (2019) / 0.05 (2026, different regressor); PEER-B 0.025 (inactive) | IN — mid-family |
| existing-price target a_ih_ph (LR) | 0.144 | FR-BDF γ2 0.55 → 0.38; ECB β2 1.06 | OUT low — **closed** (acquittal names it "the one under-loaded lever left … it stays") |
| new-price target a_ih_pnew (LR) | 0.577 | FR-BDF γ1 2.2 → 1.43 (abs.) | OUT low ~2.5–3.8× — same-direction under-load, presumptively under the acquittal umbrella [not separately adjudicated] |
| Δ lag b1_ih | 0.291 | FR-BDF 0.62 → **0.18**; ECB 0.049/0.227; PEER-B 0.9 (i/k form) | IN |
| mortgage pass-through ω_lh / ρ_lh | 1.0 / 0.7917 | MARTIN: actual mortgage rate (cash-linked in AU); FR-BDF: 10y-anchored ECM, own-lag 0.66; ECB: NFC rate | IN — AU-institutional, fastest in family (correct direction) |
| population κ_ih_pop | 1.0 | MARTIN trend-pop coefficient 1 imposed; PEER-A a5dw NOT FOUND | IN |
| expectation weight | 1 (imposed +1 PV, closed) | FR-BDF weight-1 both vintages; ECB (1−θ) bracket on BI (θ = 0.5) | IN vs parent; ECB fork disclosed (same as consumption finding) |

peer AU models again cannot arbitrate magnitudes: PEER-B's constants are runtime EViews output (NOT FOUND in code or the PDF pages read; plus the est-vs-model 0.85/0.9 lag discrepancy), and the PEER-A listing is symbolic-only (every a*/c*/cs* value NOT FOUND, including a6dw and a2qinv).

## 3. Out-of-family OBJECTS (the b2_c-class findings)

1. **IH: a family-speed problem inverted — b0_ih 0.5397 chases a target 5–7× shallower than the family's.** Every comparator is slow-EC-deep-target: MARTIN EC 0.09 chasing a target fed by house prices at −18%/100bp; FR-BDF 0.12 chasing γ3 −11.6; ECB 0.096 chasing β1 −0.16 in its own uc units. AUSPAC is fast-EC (0.54) chasing LR −1.65. The delivered trough is target-depth × transmission, and both AUSPAC deviations (fast EC ↑, shallow target ↓) partially cancel — which is *why* the episode test could acquit the block while the IRF stays 4× under MARTIN. The out-of-family object is the **product's composition**, not either coefficient alone; both are AU estimates and the depth side is closed.
2. **IH: the missing AU-cohort Δ-rate leg.** MARTIN (α1 −2.65 on Δ4 nominal mortgage rate), PEER-B (Δ4 cash-10y slope leg), and PEER-A (a4dw affordability change on the mortgage rate) all carry a direct short-run rate-change term **in the dwelling equation**; AUSPAC carries none. This is a different object from the retired target-level legs a_ih_i/a_ih_pi/a_ih_u (XM-H1 retired *level* terms in îh, not a Δ term in the PAC equation) — but the principal should confirm that distinction before estimation. The parents (FR-BDF, ECB) do not carry it, so absence is parent-conformant, peer-divergent.
3. **IH: the rate channel into house prices is severed where MARTIN's is dominant.** MARTIN's dwelling sensitivity mostly originates in eq. (27)'s β1 = −0.18 (unscaled RMR ⇒ ≈ −18% real house prices per 100bp LR), delivered into investment by α2 0.88. AUSPAC's c_eg 0.5481 is family-sized but multiplies AUSPAC's own dln_ph, whose monetary response was not measured this pass [unverified] — and the house-price uc reader `beta_phuc` is retired at 0 (closed ruling). Same b2_c-class shape as consumption: a family-sized coefficient coupled to a differently-responsive regressor. (PEER-B is the counter-witness: its live ph→idw path is fully severed and its house prices carry zero live weight — the family is split, parents-with-rates vs PEER-B-without.)
4. **BI: the 10y premium leg damps where ECB-BASE's amplifies.** AUSPAC: i_10y = EH + tp − 1.00·100·pv_u_gap — the flight-to-quality leg *lowers* the long rate as expected slack rises (post-fix net +0.09pp ann). ECB-BASE: term premium and lending spreads respond to the expected output gap and leverage (wp2315 eqs. 51/53) such that holding them + the EH long rate fixed collapses the investment trough from ≈−2.1 to ≈−0.6/−0.7 (Fig D.5) — **~2/3 of the family's headline BI response is financial amplification AUSPAC deliberately does not carry in that form** (it carries the WP1044-class leverage spreads instead, plus PEER-B-direction damping at the resolved weight). FR-BDF's long rate (+0.11/+0.16pp) is close to AUSPAC's +0.09; the amplification loop is an ECB-specific architecture, not a parent standard. chi_i10y_pv's size is resolved (§1.-50(b)), §1.-48 regime-invariance closed, §1.-21 instrument still OWED (register, verbatim).
5. **BI: the fast-reverting user-cost state.** rKB_hat carries ρ_rKB = 0.162 — the tightening reaches the CES target (îb −0.48 @Q4 pre-fix) but fades so fast that with b0_ib 0.096 the EC leg cumulates *positive* from Q8 (measured, FINDINGS §1.-50; ruling: the slow EC is the AU data, closed). ECB's UC stays elevated because its financing rate is a slow long-rate composite with widening premia. The object difference is **rate-path persistence**, not the EC coefficient — the closed b0_ib ruling does not cover ρ_rKB/ρ_ib provenance (§5(a)).

## 4. The trough arithmetic

### BI: −1.31 vs ECB −3 — mostly not a BI-block gap at all

Ratio first: AUSPAC BI/GDP = 1.309/0.346 = **3.8**, vs FR-BDF 4.3 (2019) / **3.1 (WP1044)**, ECB-BASE ≈ 4–5 (wp2965 Fig 2 Backward: −3.3/−0.65), MARTIN ≈ 1.0 ("declines by about as much as GDP", RDP §5.1 — the low outlier, attributed to sticky hurdle rates). **AUSPAC's BI is inside the family envelope relative to its own GDP — dead-centre between the two FR-BDF vintages.** Decomposing the absolute −1.7 gap to ECB's −3.0/−3.3 [all approximate; ECB troughs are figure-reads]:

| difference | contribution to the gap | status |
|---|---|---|
| GDP scale (ECB −0.65 vs AUSPAC −0.346): at AUSPAC's own ratio 3.8, ECB-sized GDP ⇒ BI ≈ −2.5 | ≈ **−1.2 of −1.7** — the accelerator loop, i.e. the C-composition question itself, circularly | not a BI-block property |
| ECB financial amplification (premia/spreads ≈ 2/3 of ECB's own trough, Fig D.5) + EH long-rate persistence vs AUSPAC +0.09pp damped 10y | order −0.3 to −0.6 [rough] | ECB-specific architecture; parent (FR-BDF, long rate +0.11) delivers BI only ≈ −0.65 without it |
| ECB UC elasticity −1 (Cobb-Douglas) vs σ_nm 0.54 | îb rate-dip ~2× deeper at ECB, but transmitted at EC 0.096 the delivered difference is small, order −0.1/−0.2 [rough] | cross-family fork; FR-BDF-conformant as is |

The honest conclusion: **matching ECB's −3 is not available by fixing the BI block within the FR-BDF parent** — FR-BDF itself prints BI ≈ −0.65 [figure-read, both vintages]. The reachable family-conformance claim is already held: ratio 3.8 ∈ [3.1, ~5].

### IH: −0.46 vs MARTIN −2 — the anchor is soft, and the gap decomposes into one closed lever plus two open ones

⚠ Anchor caveat first: MARTIN's "dwellings ~−3%" is **Experiment A (100bp held 4 quarters)**; the 1-quarter-shock (Experiment B, AUSPAC-comparable) dwelling trough in % is **NOT FOUND in any printed source** — only Bulletin Graph 4 contribution bars, where "the housing price and dwelling investment effect … accounts for a little less than one-quarter of the GDP response" (p.15, stated), i.e. ≈ −0.10/−0.11pp of MARTIN's ~−0.45 GDP, *including* house-price effects on consumption. A −2% Experiment-B dwelling trough is consistent with that arithmetic [inferred] but is not a printed number. AUSPAC's IH contribution is −0.46 × 0.055 ≈ −0.03pp. Ratio check: AUSPAC IH/GDP = **1.34** vs FR-BDF 3.6 (WP1044), MARTIN ≈ 3.8 (Exp A) — unlike BI, **the IH ratio is genuinely 2.5–3× below family**; the investment side of the composition residual is dwellings, not business.

| difference | contribution toward MARTIN ≈ −2 | status |
|---|---|---|
| a_ih_uc LR −1.65 vs family ~−8 / WP1044 −11.6: target dip −0.59 @Q8 scales ~×4.8 ⇒ ≈ −2.8, half-offset by the regenerated PAC cushion (acquittal, measured) ⇒ trough ≈ −1.3 to −1.8 [rough linear scaling] | ≈ **−0.9 to −1.3 — gap-sized, the only lever that closes it alone** | **CLOSED** — estimate-blocked, episode-acquitted (family scale would impute ≈ −8pp on 2022–24 vs −1.28 observed) |
| house-price rate channel (MARTIN β1 −0.18 → α2 0.88; WP1044 uc ECM): AUSPAC's c_eg leg delivered −0.68 @Q8 pre-fix on AUSPAC's own ph response; a MARTIN-scale ph response would multiply this severalfold | order −0.5 to −1 [rough; AUSPAC's ph monetary response unmeasured this pass — [unverified]] | gated on the closed beta_phuc = 0 ruling → §5(b) |
| missing Δ4-mortgage-rate leg (MARTIN α1 −2.65 cumulative under a 4q hold; transient under 1q+rule reversal) | order −0.3 to −0.5, front-loaded, partly mean-reverting [rough] | AU-cohort term, parents lack it — estimable, §5(a) |
| b3_ih 0.218 vs FR-BDF 0.34–0.50 / ECB 1.05 | order −0.05 to −0.15 via the output cycle [rough] | estimable, §5(a) |
| PAC expectation cushion (+0.39 @Q8, +0.94 @Q12) — absent in MARTIN/peer AU models (no forward PV anywhere in those blocks) | ≈ +0.9 @Q12 relative to a MARTIN-architecture counterfactual | parent-shared architecture (FR-BDF weight-1 PV, imposed +1 closed); not a defect |

Sum check: the open items (rows 2–4) total ≈ −0.9 to −1.7 [rough] — jointly gap-sized only at their optimistic ends and with row 2 adjudication-gated; the single closed item (row 1) is gap-sized alone. This is the same doctrine collision the consumption pass ended on, now localised to dwellings.

## 5. Standing verdict

### (a) Actionable now — estimate-first, touching no closed ruling

1. **Estimate a short-run Δ4 mortgage-rate leg in the IH PAC equation** (the MARTIN-α1/PEER-B-slope/PEER-A-a4dw object; AUSPAC already carries i_lh). Distinct from the XM-H1-retired *target-level* a_ih_i — principal to confirm the distinction before running; pre-state the decision rule (x9 style). Expected contribution −0.3/−0.5, front-loaded.
2. **Measure AUSPAC's house-price monetary response** (ph_gap/dln_ph on 100bp) against MARTIN's −18%/100bp LR and the Bulletin's ~¼-of-GDP housing attribution. Pure measurement; determines whether the residual IH gap lives in the ph satellite before anything is proposed. [Currently unverified.]
3. **Provenance-check the auxiliary persistences** ρ_ib_aux 0.694, ρ_rKB_aux 0.162, ρ_ih_aux 0.699, and the b0_ih 0.5397 estimate against the §1.-51 lesson (rho_yh_aux was an object artifact of a mis-built regressor; the register's own follow-up flags an "object-artifact sweep of other aux persistences"). ρ_rKB in particular sets the user-cost-path persistence that §3.5 identifies as the real BI rate-transmission bottleneck — and is not covered by the closed b0_ib ruling.
4. **Re-estimate b3_ih** on current objects (0.218 is below the FR-BDF 0.34–0.50 / ECB 1.05 bracket; only MARTIN's 0 keeps it "in family").
5. **Hygiene**: mark the :3919–3924 a_ih_uc = −0.3132 narrative `[superseded]`; reconcile the assigned-but-unread `h_pac_ib_nm_*`/`h_pac_ih_*` literals with the §1.-50 h_pac_ih regen (dead-name-class vs off-equation consumer — Check N S3 / find_dead_names territory).
6. §1.-21 premium instrument — already OWED per the register; unchanged here.

### (b) New evidence bearing on closed rulings — adjudication-gated, not actioned

1. **WP1044 doubled the parent's housing rate sensitivity, on the record**: γ3 log −0.071 → linear −11.6 [units inferred], housing price AR(2) → structural ECM on user cost (α1^P −16.95) and mortgage-debt growth, and the stated result "more than twice as strong … primarily due to the stronger impact of the bank lending rate in the long-run equations (33) and (36)" (TP-shock HI −0.30 → **−2.05 @Q10, stated** — the one numerically-printed family investment response in either paper). This bears on **both** the a_ih_uc ~5× disclosure and beta_phuc = 0: the parent moved *away* from AUSPAC on exactly the two closed dwelling levers. It does not overturn the AU estimate or the 2022–24 acquittal — it sharpens the doctrine collision the register already names in §1.-52.
2. **WP1044's BI anchor self-criticism**: "an overly rigid anchor that suppressed the propagation of shocks … We now substitute this mechanism with quasi-endogenous anchor processes" (p.52, benchmarked against ECB-BASE/Mésange). AUSPAC's ρ_ib_aux-smoothed target + growth-neutral kappa branch is the 2019-vintage design the parent just abandoned as damping. Adjacent to (not inside) the closed +1-PV/cushion architecture — principal's call whether to track the parent's 2026 anchor.
3. **ECB Fig D.5 quantifies what "ECB-sized BI" costs**: ~2/3 of the −3 is pro-cyclical premium/spread amplification plus long-rate persistence. Adopting it is an architecture import (touching §1.-48 regime-invariance and the resolved chi_i10y_pv), not a coefficient change — and the actual parent (FR-BDF) prints BI ≈ −0.65 without it.
4. Standing §1.-52 statement unchanged: reaching C/GDP < 1 requires re-opening §1.-50's rulings — the quantified route this document adds is that **the IH side (ratio 1.34 vs family ~3.5) is the out-of-family half; the BI side (ratio 3.8) is already conformant**.

### (c) Confirmed conformant — do not re-chase

- **BI short-run block = WP1044 Table 3.5.13 digit-for-digit** (0.096/0.33/0.11/0.69); σ_nm 0.5366 ∈ [0.4951, 0.53]; WACC = wp736 exactly; leverage spreads WP1044-class; BI/GDP trough ratio 3.8 ∈ family [3.1, ~5]; mining-without-rates family-standard; ECB's (1−θ) bracket and UC-elasticity-−1 are cross-family forks, not defects (and ECB's effective EC speed ≈ AUSPAC's anyway).
- **IH form conformant**: WP1044/ECB-form linear centered user cost; FR-BDF target skeleton with the 4:1 price-leg ratio; c_eg mid-family; ω_lh = 1 the correct AU institution and the family's fastest pass-through; pop/scarcity legs PEER-A-pedigreed; b2_ih = b_ph_ih = 0 unremarkable.
- Closed and untouched throughout: a_ih_uc at the AU estimate (~5× disclosed), b0_ib closed negative, dwellings acquitted, chi_i10y_pv = 1.00, a_ih_ph stays, λ_hyst = 0, +1 PV imposed, §1.-48.
- Reference-side printing hazards recorded for future porters: MARTIN's RMR /100 convention flips between adjacent equations (26)/(27) — the direct analog of the consumption pass's factor-10 finding; MARTIN eq. (33)'s 0.4-and-1.0 relative-price algebra; MARTIN Experiment A vs B are different experiments, not a revision; PEER-B's est-vs-model lag 0.85/0.9 discrepancy; all PEER-B constants and every PEER-A coefficient NOT FOUND; all FR-BDF/ECB trough numbers except WP1044's TP-shock −0.86/−2.05 are figure-reads.
---

*Verification note (orchestrator, 2026-08-18): produced by the 7-agent `investment-family-check`
workflow (6 parallel extraction passes + synthesis). Independently re-verified before filing:
WP1044 Table 3.5.13 (printed p.53) re-read from the PDF — beta0 0.096 / beta1 0.33 / beta2 0.11 /
beta3 0.69 confirmed, as is the p.52 "overly rigid anchor" quotation; all twelve compiled AUSPAC
values in the section-2 table re-checked against `model_facts` (FRESH, mod-sha1 617e9887).
Reference-side page cites inside the extraction summaries are otherwise as reported by the
extraction agents.*
