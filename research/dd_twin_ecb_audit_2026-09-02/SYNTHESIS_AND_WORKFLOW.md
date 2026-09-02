# dd-twin vs ECB-BASE mechanics — SYNTHESIS, DEFECT REGISTER AND THE WORKFLOW TO CLASS-CONFORMANT IRFs

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-02 -->
<!-- twin: endo 358 (aux 68) | exo 121 | param 713 | mod_sha1 9e5ba48a39e6 | COVERAGE 146/377 = 38.7 % | register §1.-274 -->

**Question asked.** Is `dd_twin/` close to replicating the mechanics of an ECB-BASE-type model for
Australia? Where it differs from production `dynare/au_pac.mod`, why? What in the twin is a
mistake, what in production is a mistake, and what is the workflow that gets the dd-form model
producing economically sensible IRFs under VAR, hybrid and MCE expectations, broadly in line with
ECB-BASE / FR-BDF and the Australian models?

**Evidence base.** Five audits written this session in this folder, each citing `file:line` and
grading every claim `[stated]`/`[inferred]`:

| file | scope |
|---|---|
| `A_demand_side_fidelity.md` | consumption, business/mining/dwelling investment, employment, trade, government, GDP identity |
| `B_nominal_financial_supply_fidelity.md` | prices, wages, policy/anchor, term structure/FX/user cost, supply |
| `C_expectations_regimes.md` | the twin's VAR / MCE / (absent) hybrid machinery vs production's three regimes and ECB-(RE)BASE |
| `D_cross_model_irf_comparison.md` | 8 shocks × 12 legs across twin R0/PF, production R0/R1/R2, ECB-BASE, ECB-(RE)BASE, ECB-MC, FR-BDF 2019/2026, MARTIN, DINGO, RSH |
| `E_production_errors_vs_ecb.md` | production's own errors and questionable mechanics vs the class, checked against the compiled model |

The four defects this document leans on hardest were **re-verified first-hand against the source
before being ranked** (§3, marked ✔). Nothing was run in MATLAB; nothing was committed; `dynare/`
is untouched. Comparator bands are used as **warnings, never blockers** (CLAUDE.md ruling
2026-08-18) throughout.

---

## §1 THE VERDICT IN ONE PAGE

**1. Architecture: yes, the twin is an ECB-MC-form model.** It runs on Dynare 7.0's native
`var_model` + `pac_model` + `pac_target_info` stack, in trending levels with AWM-style names,
per-block estimation units cherrypicked and `aggregate()`d into a joint model, exactly the Zimic
workflow. Six PAC hosts carry composite targets (a `kind dd` trend plus `kind ll` gap components),
the host error-corrects to the composite target variable (the §1.-74 correction), and Dynare's own
growth-neutrality correction is used. The discount is production's `beta_pac = 0.98` on every host,
read never typed. The pilot gate replicates history to 1e-9, the identity residual is at solver
floor, and the minted h-vectors reproduce production's frozen `h_pac_*` literals bijectively to
~5e-17 on all six companions. `[stated]` — `dd_twin/gates/pilot_gate_report.txt` WALL 1/2/5/5b.

**2. Economics: partly.** Coverage of production's 377 equations is **146 PORT / 65 PARTIAL /
35 SUBST / 104 UNADJUDICATED / 15 DDFORM / 12 MINT**. The demand side is close (consumption,
employment, imports, mining investment "yes"; business investment, dwellings, exports, government
"partly"); the nominal side is "partly"; the **financial/FX block is the one that is not close**,
and it is also the one the Australian evidence says matters most (the RBA's decomposition puts the
exchange-rate channel at roughly 60 % of monetary transmission). `[stated]` for the counts (Check C);
`[read]` for the RBA share (`D` §1.1).

**3. IRFs against production (the parity object).** Of 135 scored legs: **11 INSIDE the 7 %
certificate band, 23 NEAR, 72 attributed to a named unported block, 28 DEFECT, 18 NULL**.
Thirteen of the twin's 21 apparent sign flips are **phase, not sign** — the correctly-signed lobe
exists and is not the peak (`D` §0.4). `[stated]` — `equivalence_report.txt` SUMMARY.

**4. IRFs against the class.** On the monetary shock, twin R0 is **inside** the class band on
GDP magnitude (deep edge), dwellings, imports and unemployment, and **outside** on consumption
(4.4×), exports (2.4× below the floor), the 10-year (1.77× the top), and the exchange rate
(3.1× below the floor). Twin PF is inside on GDP and business investment. Production R0 is inside
on nine of twelve monetary legs. **The twin's own worst misses are all in `financial`; most of
what it would still miss at perfect parity is inherited from production** (`D` §4).

**5. Expectations.** The **VAR regime is legitimate for the mint, not yet for the term** —
three of six hosts (`ib_nm`, `ih`, `n_nm`) reconcile against belief vectors production has
*retired* in favour of analytic `kappa_pac_*` forms, one of which production replaced because it
was wrong-signed. The **MCE regime is real-side only**: the transform rewrites the PAC hosts but
leaves the 10-year, FX and wage curve bit-identical to the backward regime, and it strips the
growth-neutrality correction while running on a trending target. **There is no hybrid.** The
twin's regime fan is ECB-shaped (forward dampens) but by omission and ~2× too wide (`C` §4, §7).

**6. The twin has a small number of outright mistakes**, four of them verified here (§3): a
missing `×100` bridge that runs the FX inflation-differential leg at 1/100 strength; the dwelling
target's three cyclical legs 3.32× under-weighted; the government-consumption ECM reading its
target two quarters back instead of one; and a GDP identity that omits public investment and
inventories while the output gap includes them.

**7. Production has fewer errors than the 2026-08-18 comparison implied** — most of that list was
repaired at §1.-59/-60/-61 — but ten items remain that a port must **not copy verbatim** (§4),
led by a policy rule whose long-run response to inflation is 0.21 (the Taylor principle fails, and
only perfect foresight exposes it), a long rate with no domestic cyclical channel, and a
10y→WACC→user-cost chain 5.6× ECB's resting on three weights with no provenance.

---

## §2 WHERE THE TWIN DIFFERS FROM PRODUCTION, AND WHY

### 2.1 Differences that are DELIBERATE and still justified

| difference | why | still holds? |
|---|---|---|
| Trending levels (`AU_HH_COR`) instead of stationary gaps (`c_hat`) | the dd form is the point of the exercise; ECB-MC's O-targets are trending | yes |
| Composite `pac_target_info` targets (trend `dd` + gaps `ll`) | the only native grammar that preserves production's gap-transmission content in the forward expectation (`C` §1.2; DESIGN_II_RATIFICATION) | yes |
| h-vectors minted from production's belief companions, not estimated on data | fidelity-first ruling §1.-136; gives the backward regime an acceptance test (WALL 5/5b) | yes, until the cutover decision (`C` §6.1) |
| Supply side structural (CES potential on the twin's own capital), NAIRU exogenous AR(0.97) | two structural NAIRU constructions failed measurably (README §supply) | yes |
| VA deflator substituted (`pQ_level_nm → AU_PQ_NM` SUBST, ruled PERMANENT §1.-245(7)) | no measured non-mining VA deflator in the panel | yes (ruling) |
| No corporate credit chain (`wacc`, `i_LB_firms`, `i_BBB`) | closed ruling R-B3 §1.-89 / §1.-195(9) | yes as a ruling, **but see §5.2: the instrument that killed R-B3(a) now passes every substantive rung** |
| `theta_dem = 0` LOCKED, `beta_ct = 0`, `alpha_c_r = 0`, `theta_cost = 0` etc. | register §5 closed items | yes — do not re-litigate |
| `ln_Leff_cyc` refused, `AU_ELS_L` composed from three levels | §1.-254(3) | yes as a ruling; numerical equivalence never measured (D3 ceiling doc §4) |
| Wages, exports, imports, government are plain ECMs, not PAC hosts | production has no PAC expectation on them either (`C` §1.6) | yes |
| PF (deterministic) instead of a stochastic BK solve for MCE | §1.-68 ruling; the twin has no steady state to linearise around | yes |

### 2.2 Differences that are DELIBERATE but whose stated reason has gone stale

- `b_ECM_pc` dropped on two grounds; the constructibility ground is false since `AU_P_M_NE_L`
  exists (`B` F-9). The operative ground (built, measured, reverted §1.-268) stands.
- `frozen_states_pin.txt` says the twin "has no import-price block" — false since §1.-264.
- `shock_legs.m:19` says `piQ`/`p_Qm_level`/`pi_Q_m` are unadjudicated — false since §1.-271.
- `coverage_map_pin.txt:57` justifies the `AU_PIW_GAP` SUBST by a sample-mean demeaning the live law
  no longer uses. (`B` F-10.)
- `equivalence_pin.txt:92` blames `eps_g/imports` on production excluding government consumption
  from import content; both sides carry `w_iad_g = 0.0833` (`A` §11 honourable mention d).

### 2.3 Differences that are MISTAKES — see §3.

---

## §3 MISTAKES IN THE TWIN — ranked, with what was verified here

✔ = re-verified against the source in this session, not taken from an audit's word.

| # | defect | evidence | grade | fix |
|---|---|---|---|---|
| **T1 ✔** | **The FX inflation-differential leg runs at 1/100 of production's strength.** `financial.m:131` ports `alpha_s_pi = 0.01` raw; production's `s_gap` is FRACTION, the twin's `AU_S_GAP` is PERCENT; the same file applies `S_BRIDGE = 100` to `au_s_tot` at `:519` and not here. Audited twice (§1.-194(4), §1.-261(1)) and passed on "bit-equal" — the right test for a persistence, wrong for a scale coefficient whose LHS changed class. No guard (K, N S1, J) can see this class. | `financial.m:131,494,519`; `financial.mod:75-79,334`; `au_pac.mod:2878`; `model_facts alpha_s_pi = 0.01` | `[stated]` | `'au_s_pi', pprod('alpha_s_pi') * S_BRIDGE` ⇒ 1.00. One line. Expect `eps_i`/`s_gap` and every export/import leg to move. |
| **T2 ✔** | **Dwelling target's user-cost / scarcity / house-price legs 3.32× under-weighted.** `AU_IH_TARGET` (`:2115`) is a static level target carrying production's AR-form loadings `a_ih_uc/a_ih_hd/a_ih_ph` raw; production's `ih_hat` is AR(`rho_ih_aux = 0.699`) so the long-run loading is `a/(1−0.699) = 3.32a`, and production's own `pac_expectation_pac_ih` (`:2181`) writes that division explicitly. The income leg got the conversion; these three did not. Five of the six newest DEFECTs are `dwelling_investment_pct`. | `consumption_joint.mod:2115`; `au_pac.mod:2181,2192`; `dwelling.m:118-119`; `model_facts rho_ih_aux = 0.699` | `[stated]` | divide the three by `(1 − au_ih_hat_rho)` in `dwelling.mod`/`dwelling.m`; re-run. |
| **T3 ✔** | **`AU_G` reads its target two quarters back.** `AU_G_O = … AU_QN_GC_TARGET(-1)` and the host reads `AU_G_O(-1)`; production's `dln_g` (`:3098`) reads `ln_QN_gc_target(-1)`. `AU_IG` in the same file gets it right. | `consumption_joint.mod:2352,2355`; `au_pac.mod:3098` | `[stated]` | drop the inner `(-1)` in `fiscal.mod`. |
| **T4 ✔** | **GDP identity omits public GFCF and inventories; the output gap includes them.** `AU_YER` (`:2715`) = C+IB+IH+X−M+G+`AU_REST_DEM` (exogenous), while `AU_YHAT_DOM` (`:2634`) carries `AU_IG` and the three inventory terms. Two inconsistent output measures; `AU_Y_GAP` (read by consumption, dwellings, `tau_PAYG`, house prices) is built from the narrower one. | `consumption_joint.mod:2634,2715,2718` | `[stated]` | add `AU_IG` and the inventory objects to `AU_YER`/`AU_ABS`, netting them from `AU_REST_DEM`; re-run WALL 2. |
| **T5** | **`AU_PI_M` is still a `varexo`** while `AU_PI_M_NE`/`AU_PI_M_E` are live exact ports and the weights exist. Freezes 21.6 % of core CPI, `AU_P_M_L`, `AU_PI_IB`'s import leg and ten belief components. Built and reverted twice (§1.-265 ordering — solved; §1.-266 sign flips — a modelling result binding it to `theta_rer`). | `consumption_joint.mod:1736`; driver §3.5 | `[stated]` | land the one-line identity in `imports.mod` with the proven reordering, **jointly with `theta_rer`**, as one pre-registered stage (driver §3.3/§3.4). |
| **T6** | **Price host's ULC leg carries production's 0.3488 on the wrong regressor**: `diff(log(AU_COE/AU_YER))` nets *realised* productivity where production's `dln_ulc` nets *trend* (`dln_prod = dln_lambdaN`). The block fixed exactly this perversity in the target and left it in the host; `AU_PIW_GAP` already is production's object. | `consumption_joint.mod:2187,2196`; `au_pac.mod:2676,2679`; `prices.mod:92-93,113-121` | `[stated]` | replace the two `AU_COE/AU_YER` terms with `au_pq_ulc_sr*AU_PIW_GAP/100`. |
| **T7** | **Taylor rule and anchor read the twin's core-shaped CPI where production reads headline `pi_au`** (which is food+energy at impact on a ToT shock). The aggregate is built (STAGE 3a) and inert; the repoint is one line. Also fixes a second mismatch (AR term on lagged headline vs lagged core). | driver §3.2a; `consumption_joint.mod:1908,1911,2241` | `[stated]` | STAGE 3b, pre-registered as an OBJECT repair, sequenced **after T5** (else 3b routes core weight through a frozen `AU_PI_M`). |
| **T8** | **`beta_ct = 0` breaks the consumption target's adding-up restriction**: production's four propensities sum to 1.000000, the twin's to 0.7265 (ECB-MC's own target shape). Disclosed as a measured refusal (G24), never as a broken restriction. | `A` §1, §11 D3; `au_pac.mod` `beta_cl+beta_ct+beta_cp+a_c_w` | `[stated]` | re-try `beta_ct` on the post-STEP-G structure (trap 64: the earlier refusal tested one leg with the other three zeroed); if it still explodes, **re-normalise the other three to sum to 1** and disclose. |
| **T9** | **`AU_HD_GAP` accumulates raw growth rates, not deviations**, so its steady state is ≈ −0.014 not 0, and it feeds an ECM target (`AU_IH_TARGET` at 0.30) and `AU_DLN_PH` at 0.85. The §1.-259 "set membership is not commensurability" class. | `consumption_joint.mod:2568`; `au_pac.mod:2530-2533` | `[stated]` construction / `[inferred]` size | accumulate `(diff(AU_POP_L) − g_pop/100) − (diff(log(AU_KH)) − g_ih/100)`. |
| **T10** | **The 10-year expectation operator is the wrong object in both regimes**: a flat 40-quarter average of a perceived policy AR at ρ = 0.9576 with the rule's reaction legs excluded, where production's `pv_i` is a geometric PV (κ = 0.97) over the full belief-VAR transition. Result: 10y 2.35× production, 1.77× the class top; and the twin's UIP object does not exist (`au_s_uip` is an own estimate on `AU_I10Y_GAP`). | `blocks/financial.m:38`; `dynare/aux/build_pv_var.m:45`; `monetary_irf_report.txt` P13/P14 | `[stated]` | build `AU_PV_I` from the twin's shared belief core with production's Φ, and `AU_PV_I_UIP` on `(AU_I_GAP − AU_I_US_GAP)`; re-point `AU_I10Y_GAP` and the UIP leg (workflow Phase 3). |
| **T11** | **Three PAC hosts run an expectation production retired.** `AU_IB_NM`, `AU_IH`, `AU_N` use minted h-vectors; production R0 runs analytic `kappa_pac_ib/ih/n` forms adopted *because* the h-vectors were wrong-signed (`ih`, `:2166-2172`) or 1.9× too large and 7 quarters late (`n_nm`, `:2236-2246`). Check B scores the twin against the dormant vectors, so these three hosts have no live acceptance test. | `au_pac.mod:2166-2172,2226,2236-2250`; `belief_fidelity_pin.txt:10-19` | `[stated]` structure / `[inferred]` IRF cost | build the live comparator (recompute production's expectation from `kappa_pac_*` at live `b0_*`) and add a `kappa`-form arm for the three hosts (workflow Phase 4a). |
| **T12** | **The MCE transform deletes the growth-neutrality correction while the recursion runs on a trending target** — a combination neither production (gap space), Dynare's native MCE (`+pac/+mce/parameters.m` keeps GN) nor ECB-MC has. Measured per-host permanent target-minus-level wedges under PF: −1.63 % business investment, −1.14 % price level, −0.28 % dwellings, +0.18 % consumption. Nothing measures it. | `build_joint_mce.m:132-139`; `pf_phase2_report.txt` terminal table | `[stated]` | decide (a) keep GN under MCE, (b) run the recursion on the detrended target, or (c) measure and publish the wedge (workflow Phase 4b, M4). |
| **T13** | **Under "MCE" the term structure, FX and wage slack term are bit-identical to the backward regime** (`opts.fin` OFF; no `pv_u_gap` analogue). Relative to ECB-(RE)BASE full MCE, whose defining channel is the forward yield curve, the twin's forward regime is real-side only. | `pf_e2_e3_report.txt` E3 impact table; `build_joint_mce.m` header | `[stated]` | Phase 4b. |
| **T14** | **`AU_RKB_GAP` carries only the 10y**; production's `uc_k` also carries `100*delta_k`, `rp_k`, `cg_k`, `alpha_CIT*tau_CIT_gap`; three ingredients exist in the twin and no pin row adjudicates them. (The credit-spread chain is separately a closed ruling — not proposed.) | `consumption_joint.mod:2049`; `au_pac.mod:2774` | `[stated]` | adjudicate and port the three constructible terms as their own rows. |
| **T15** | **Business investment's LR user-cost elasticity ≈ 77 % of production's**: `AU_IB_NM_O` scales on exogenous `AU_ELS_L`, so the CES fixed point that turns `−sigma_nm` into `−sigma_nm/(1−alpha_nm)` never closes. | `consumption_joint.mod:2016-2019`; `au_pac.mod:2147` | `[stated]` mechanism / `[inferred]` blend | either read a potential-output-based scale in `AU_IB_NM_O` or rescale `sigma_nm_w` by `1/(1−alpha_nm)` and disclose. |
| **T16** | **`dln_x`'s live farm-capacity leg (0.0405) dropped although `AU_X_AG_USE` exists.** | `consumption_joint.mod:2325,2597`; `au_pac.mod:2967` | `[stated]` | add it. |
| **T17** | **Instruments that score the wrong object.** `shock_legs.m:56` scores `govt_investment_pct` NULL in all ten shocks while `AU_IG` is a live ported ECM read by eight equations; `gdp_deflator_inflation_qtr_pp` NULL on a falsified ground (§1.-270); no y/y CPI leg exists, so the RBA band cannot be read off the twin. | `dd_twin/parity/shock_legs.m:7,19,56` | `[stated]` | Phase 0 of the workflow. |
| **T18** | **`pf_termpe`'s two-rate classifier pins employment's terminal PE 46 % too high** (g 5.56e-3 vs its own 3.81e-3). | `model/pf_termpe.m`; `pf_phase2_report.txt` | `[stated]` | admit potential-employment drift as a third BGP rate, or derive g per host from its own target law. |
| **T19** | **`AU_PROD_TR` reads aggregate (business + housing) capital, opening a housing→productivity→wage→price loop production has not got.** The object substitution is closed (§1.-200(5)); the loop is unmeasured. | `consumption_joint.mod:2547,2559,2316,2196` | `[stated]` wiring / `[inferred]` size | zeroed-weight counterfactual on `au_w_prod_sr` and `au_pq_ulc` under `eps_ih`; record the size; then decide. |
| **T20** | Gap legs on `AU_IB_NM_TARGET` and `AU_IH_TARGET` are contemporaneous where production lags them; disclosed only for consumption. `[stated]` | `A` §0.2 | | lag them, or disclose in the pin. |

**Third guard blind spot, new.** T1 is invisible to Check K / Check N S1 (same value both sides
is exactly what a missing LHS bridge produces) and to Check J (uniform 1/100 looks like a small
coefficient). Recommendation: a twin guard that, for every ported scale coefficient, records the
unit class of the LHS on both sides and asserts the bridge product — the doctrine CLAUDE.md
already states, mechanised.

---

## §4 MISTAKES AND QUESTIONABLE MECHANICS IN PRODUCTION — what a port must NOT copy verbatim

Most of the 2026-08-18 candidate list is **repaired** at the current vintage (`E` §0): backward
10y now +0.206 pp (inside the AU band), C/GDP 1.14 (FR-BDF-shaped), Okun 0.66, forward FX now
exceeds backward, MCE nominal doubling gone, the `chi_i10y_*` miscitation corrected, `phi_g`
retired, the wage-bill leg and the `tau_G → transfers` leg landed, Ση = 1 imposed, the fiscal
debt identity real, the fiscal SS vector ABS-sourced. What remains (`E` §5, `D` §3.2):

| # | item | where | status | why it matters for a class-conformant IRF |
|---|---|---|---|---|
| **P1** | **The Taylor principle fails twice**: `omega_pibar = 0.30` de-anchoring + `alpha_i = 0.3001` + a Fisher-less `ibar` ⇒ long-run policy response to inflation **0.21**. Invisible in a backward stochastic solve; **fatal under perfect foresight** — the twin already had to zero `omega_pibar` in its forward variant. Also the cause of the cost-push policy response being 14–28× weaker than ECB's. | `:1172,1186,2291,2329,2335` | STANDS | **decide it in production; do not diverge permanently in the twin.** MARTIN *impose* an inflation response ≥ 1; AUSPAC estimates 0.30 (`STRONG_TAYLOR = 1` at 1.04 exists and is off). Coefficient policy: estimate, then impose only if the estimate cannot be defended. |
| **P2** | **The long rate has no domestic cyclical channel**: `beta1_tp = chi_i10y_u = chi_i10y_pv = 0`, so `i_10y ≡ i_10y_eh`. Each zero ruled individually; the joint state never adjudicated. ECB-BASE gives the term premium a domestic output-gap leg "almost the same" size as the US one; production has only the US one. | `:1266,1329,1331,2819,2835` | STANDS | removes ECB-BASE's whole term-premium mechanism. `pv_u_gap` is a live 14-state equation whose comment asserts a consumer that is multiplied by zero (`:2686-2690`). |
| **P3** | **10y → WACC → `uc_k` is 5.6× ECB while the policy-rate chain is 1.00× ECB**; investment per +1 pp of 10y is −3.37 vs FR-BDF −0.47/−0.86, ECB −0.60. 80 % of it rests on `w_COE/w_LB_firms/w_BBB = 0.5/0.3/0.2`, which have no provenance anywhere. | `:1269-1271,1775-1777` | STANDS | the term-premium shock is 3.9–7.2× the class on investment. |
| **P4** | **`gamma_w = 0`** — no CPI-indexation term in the wage Phillips curve; the wage–price loop runs only through the anchor, i.e. through P1. Every family member has one. | `:2705` | STANDS | second blade of the PF drift. |
| **P5** | **Dwelling investment is 2.7–3.1× too small vs FR-BDF and 2.2× vs MARTIN/DINGO** (IH/GDP 1.42 vs 3.85–4.41). `ph_eq` is entirely inert (`beta_phy = beta_phuc = beta_rent_ph = 0`); `alpha_ph_y = 0` was imposed for a **BK** reason a PF port does not have. | `:3435,3204,2023` | NEW (`D` P-3) | Australia is the housing-transmission economy in this class; this is now the largest composition outlier. The twin should **re-test** `alpha_ph_y`, not inherit the zero. |
| **P6** | **A 1 %-of-GDP fiscal expansion is inflation-neutral** (CPI −0.007 %/q) where FR-BDF on the same transitory normalisation gets +0.19…+0.45 pp y/y and every ECB setting +0.15…+0.19. | fiscal block | NEW (`D` P-10) | never compared before; the twin inherits and worsens it. |
| **P7** | **A permanent world-demand boom opens no output gap** (`kappa_xq = 0.24` routes it into market potential ~1:1); deflator +0.0005 %/q vs ECB-BASE's permanent +0.035. No family member puts world demand inside a CES potential. | `:2354,2411` | STANDS | inherited by the twin. |
| **P8** | **The `_star` accumulator contract violation** (`dln_ib_star_bar` carries `−sigma_nm·Δ rKB_hat`): `ln_IB` reports the user-cost channel twice. Free to fix in a new build, pin-moving in production. | §1.-63 | scoped, not fixed | fix it in the port. |
| **P9** | **`b_ECM_pc = 0.03` with an undocumented sign-flip cliff at ~0.035** (in the rationale doc, not the `.mod`); the twin scores by peak-and-quarter, the statistic the cliff flips. | `:3063,3953` | STANDS | a port "correcting" toward FR-BDF's 0.05 silently inverts a reported sign. |
| **P10** | **`alpha_tr_tauG = 0.40`, not the theory value 1.0** — at AU's `tau_G_ss` the unit value gives `max|eig| = 1.0088`. | `:3380` | STANDS (ruled) | a port that "restores theory" breaks determinacy. |
| **P11** | **More than half of exports respond to nothing cyclical** (`w_x_res = 0.516` capacity-tied, `b_xres = 0`, `psi_qm = 0`); export elasticity to world demand 2.4× below ECB-BASE. Defensible for Australia; never stated in one place. | `:2960,2282` | STANDS | disclose, do not "fix". |
| **P12** | **Comments that assert liveness the code does not have**: `:3380` (`tr_H_real_gap` feeds `ph_eq` via `beta_phy = 0`), `:2951` (`rev_res_gap` "feeds ONLY gov_debt_res" — it feeds `b_G`, `w_G_res`, `tau_G_res`), `:2348` (`piQ_dom` "consumed by food/trimmed-mean/pi_c" — only `rw_gap` and `pi_au_trim` read it), `:2895` (forward COMFX comment false since the symmetric restore), `:2489` (`ib_hat` "keys off" `ln_Leff_cyc` — it keys off `ln_QN_nm_cyc`), `:2131` (consumption header advertises five channels that are all exactly 0), `:2992` (`[name='iad_ne']` tags an equation whose LHS is `iad`). Check E's grammar covers only "feeds nothing"-type claims. | as listed | STANDS | a porter reading the `.mod` as truth wires a dead path or deletes a live one. Widen Check E to positive-liveness and "consumed by" claims. |
| **P13** | **`tau_GST_gap`'s unit class is open and its two readers disagree** — one of `w_c = 0.55` / `alpha_GST = 0.05` hides a 100 (§1.-195(10)); the twin inherits both. | `pi_c`, `b_G` | STANDS | T1's class, unresolved on both sides. |
| **P14** | **The FX shock's CPI impact is 2.9× the class deep edge** (−2.33 pp ann. at impact vs FR-BDF −0.39, RSH −0.4, DINGO −0.8). | `pi_c`/`pi_m_ne` | NEW (`D` P-14) | never compared before. |
| **P15** | **`auspac_shock_matrix.txt` and `CURRENT_IRF_PINS.txt` disagree on `ln_IB` and nothing else** (e.g. `eps_g` +0.541 vs −0.418). Pins are authoritative; re-run `ecb_shock_matrix.m`. | `research/standard_shocks_2026-08-19/` | NEW (`D` §5.1) | one comparator column is `[unverified]` until then. |

**Copy these deliberately — they are right and non-obvious** (`E` §5 honourable mentions):
`kappa_pac_n` over the frozen `h_pac_n_nm`; `alpha_c_r = 0` (ECB-(RE)BASE's device against the
forward-guidance puzzle); `phi_g = 0` with `alpha_tauG_y = 0.05`; Ση = 1; `omega_lh = 1`
(variable-rate mortgages, data-supported); the ABS fiscal SS vector; the symmetric FX spec; every
FX/ToT sign convention (all eight verified).

---

## §5 THE THREE EXPECTATION REGIMES — what exists, what is missing

| | production | twin today | ECB analogue | gap |
|---|---|---|---|---|
| **VAR / backward** | REGIME=0: frozen `h_pac_*` on 3 hosts, analytic `kappa_pac_*` on 3, `pv_*` belief PVs on `i_10y`, `s_gap`, wages, consumption | Design II composite targets on 6 hosts, h reconciled to production's literals; `i_10y` a perceived-AR average; no `pv_u_gap` in wages | ECB-BASE (VAR expectations from a small companion) | 3 hosts reconcile against dormant vectors (T11); 10y/UIP objects wrong (T10); wage slack PV missing |
| **HYBRID** | REGIME=2: `pv_i`, `pv_i_uip` forward (`pv_r_lh` forward but read at `alpha_c_r = 0`) | **does not exist** | ECB-(RE)BASE "backward with financial and UIP MCE" — the paper's own reference case | needs a forward 10y (R-B3(a), currently killed on a stale archive leg) and a UIP object |
| **MCE** | REGIME=1: m=1 recursion on 5 PACs + all PVs forward | PF transform: m=1 recursion on 6 PACs; 10y/FX/wages backward; GN stripped; `omega_pibar` switch OFF | ECB-(RE)BASE full MCE | T12, T13, T18; ordering ECB-shaped but ~2× over-damped by omission |

**Regime fan (GDP trough, monetary shock).** Twin −0.777 → −0.363 (PF), ratio 0.47. Production
−0.636 → −0.701 (R2, deeper) → −0.599 (R1). ECB-(RE)BASE −0.68 → −0.56 → −0.38 (ratio 0.56).
FR-BDF *amplifies* on the financial step (2019 +90 %, 2026 +61 %). The two references disagree
on the sign of the financial step; production's HYBRID-deepest anomaly is real against ECB and
conformant against FR-BDF. The twin cannot test this at all until it has a hybrid.

**R-B3(a) is one instrument repair from re-opening.** The model-consistent 10y probe now passes
K1–K6 (LEG C 6.9e-08 against a 1e-3 wall, previously 1.5e-03) and fails only K0, a byte-identity
check against a 2026-08-22 archive that ~40 landed stages have invalidated. Its report already
strikes §1.-101's attribution. Whether to re-open it is a **ruling** (the register records the kill
as permanent); this document recommends re-adjudication because every downstream regime step
depends on it (`C` §7.1).

---

## §6 THE TWIN AGAINST THE CLASS — summary of `D`

Class = FR-BDF 2019/2026, ECB-BASE, ECB-(RE)BASE, MARTIN, DINGO, RSH; ECB-MC as a bracket only
(its IRFs freeze the policy rule). peer AU models publish **no IRFs**. No reference publishes an
inflation-target shock; no Australian model publishes an employment/unemployment IRF. MARTIN's
verified monetary responses are GDP −0.45 % and trimmed-mean CPI −0.105 pp y/y (RBA Bulletin
April 2025); the Bulletin's own stylised range is ¼–1 % GDP and ⅛–½ pp inflation.

| shock | twin R0 inside the class on | twin R0 outside / wrong on | production R0 outside on |
|---|---|---|---|
| +100 bp policy | GDP (deep edge), dwellings, imports, unemployment | consumption 4.4×; exports 2.4× below; 10y 1.77× above; FX 3.1× below; C/GDP 1.71 vs ≤1.04; X/GDP 0.09 vs 1.14–1.29; CPI q/q ten quarters late | consumption 2.4×; y/y CPI −0.273 (9 % past the RBA band); deflator 27 % beyond ECB; unemployment 19 % above FR-BDF |
| G +1 % GDP (transitory; FR-BDF is the like-for-like) | multiplier 0.89; investment and imports both lobes | exports 16× small; **CPI wrong sign**; **policy rate eases** | exports 4.8× small; **CPI ≈ 0 and wrong sign** (P6) |
| 10 % appreciation | GDP, business investment, imports (RSH side), policy rate | consumption 1.8× beyond the deep edge (RSH has it *rising*); CPI 1.7× small; dwellings 2.8× small | CPI impact 2.9× the deep edge (P14); dwellings 79 % off FR-BDF; policy 29 % |
| +10 % commodity (permanent; AU peers temporary) | consumption, business investment | **dwellings wrong sign**; **policy rate eases**; no CPI impact spike | GDP 2.2× RSH/DINGO (weak comparison); CPI impact 8× the band for one quarter |
| +1 % world demand (permanent; ECB-BASE only) | GDP | imports 6× small; **business investment falls**; deflator transient | exports 2.4× small (deliberate); deflator 18× small and not permanent (P7) |
| cost-push, term premium | not constructible in the twin yet | | term premium 2.9–10× the class on GDP, 3.9–7.2× on investment (P3); cost-push dwellings wrong sign vs FR-BDF |

**Which twin misses are the twin's own** (a perfect-parity twin would fix): the FX magnitude and
everything downstream of it (exports, RER on every shock), the 10y over-response, the central
bank easing on three expansionary shocks, world-demand investment falling, ToT dwellings rising,
appreciation-consumption 5.5× production, the CPI's ten-quarter lag, the consumption-heavy mix.
**Which are inherited** (a perfect twin would still carry): dwellings 2–3× too small, C/GDP
FR-BDF-shaped and 2× ECB, fiscal inflation-neutrality, world-demand neutrality, `alpha_i = 0.30`,
the 10y→`uc_k` chain, the narrow fan. **Ordering for the port: `financial` first**, then `pQ`,
then `policy`+`employment`, then `wages`, `housing`, `ib_nm` (`D` §3.1).

---

## §7 THE WORKFLOW

### 7.0 Principles (all already the repo's; restated because the workflow depends on them)

1. **One stage, one battery, one pre-registration** (`research/<topic>_<date>/PREREG_*.md` with a
   `model-sha1` stamp, predictions with bands in the instrument's units, controls that can be seen
   to fail, kill clauses). Snapshot `equivalence_legs.csv` before; `diff_legs.py` after.
   `zsh dd_twin/run_step.sh <TAG>` (~12 min); judge by `<TAG>.done` token mtimes; guard sweep
   adjudicated in pins, never silenced. **The human commits per landed stage.**
2. **Parity first, class second.** A stage is accepted on the 136-leg parity battery (sign, phase,
   7 % certificate / 36 % diagnostic bands) and Check Z's ratchet. Class bands are printed beside
   the numbers and **disclosed**, never tuned into. Where parity and class disagree (e.g. the ToT
   CPI impact spike), parity wins and the divergence is recorded — the class question is then
   production's (§4), not the twin's.
3. **Kill clause 3 is absolute**: any leg flipping sign *away* from certificate ⇒ revert, even on
   a net-positive count. But **read the path before calling a flip** (13 of 21 are phase);
   `biphasic_legs.csv` is part of every adjudication.
4. **Closed items stay closed** (register §5, CLAUDE.md hard rules, `B` §G). Nothing below
   re-opens them; three items (R-B3(a), `alpha_ph_y`, `beta_ct`) are explicitly *referred* for a
   ruling with the evidence stated.
5. **Every production divergence in §4 is a production decision first.** The twin does not fix
   production's economics unilaterally; it either ports the current value and discloses the class
   miss, or carries a switch (`opts.*`, `@#define`) whose default is production's value.

### 7.1 Phase 0 — instruments and disclosures (no model change, no battery; ~1 day)

| step | what | why |
|---|---|---|
| 0.1 | `shock_legs.m`: score `govt_investment_pct` on `AU_IG`; score `gdp_deflator_inflation_qtr_pp` on the ruled substitute `100*diff(log(AU_PQ_NM))` **or** record the principal's ruling that it stays NULL with the *true* ground; add a **y/y CPI leg** so the RBA band and MARTIN can be read off the twin. | T17; §1.-270(7). Un-NULLing adds legs and moves every ratchet — pre-register the pin moves. |
| 0.2 | Add a **class-band comparator block** to `equivalence_report.txt` and `monetary_irf_report.txt`: the `D` §2 bands, printed beside each leg, flagged INSIDE/OUTSIDE/NA, **no pass/fail flag computed** (CLAUDE.md test for comparator vs wall). | makes the class visible at every battery without making it a gate. |
| 0.3 | Re-run `research/standard_shocks_2026-08-19/ecb_shock_matrix.m` to resolve the `ln_IB` conflict with the pins (P15); add a **sustained-G variant** of `eps_g` so ECB-(RE)BASE Fig 12 becomes comparable while the transitory one stays for FR-BDF. | production-side instrument, read-only for the model. |
| 0.4 | Correct the stale disclosures listed in §2.2 and `B` F-10; extend Check E's grammar to positive-liveness and "consumed by" claims (P12); add the LHS-unit-class bridge guard (§3 note). | staleness is the project's dominant failure mode. |
| 0.5 | Repair R-B3(a)'s K0 leg (regenerate the `before/model/` archive or make K0 compare the generated diff) and re-run the probe read-only; **file the result for a ruling** — do not flip `FIN_DEFAULT`. | everything in Phase 4 depends on the answer. |
| 0.6 | Write the twin's own **class-comparison note** from `D` into `documentation/rdp/` twin sections (Check U keeps it live). | the RDP currently benchmarks production only. |

### 7.2 Phase 1 — the mechanical defects, one stage each (each ~1 battery; ~2 days)

Order chosen so that each stage's expected movement is attributable. Every stage: prereg;
predicted legs to move (named); kill clauses 1–5 of `PREREG_CPI_AGGREGATE.md` verbatim.

| stage | change | predicted movement | kill / control |
|---|---|---|---|
| 1.1 | **T3** `AU_G` target lag | `eps_g` legs only, small; `WALL 1` unchanged | any non-`eps_g` leg moving ⇒ investigate |
| 1.2 | **T4** GDP identity (+`AU_IG`, inventories) | `WALL 2` re-derived; `AU_Y_GAP` history changes ⇒ every block re-estimated residual; most legs move slightly | identity residual must stay at solver floor; Check H |
| 1.3 | **T1** `au_s_pi × S_BRIDGE` | `eps_i`/RER toward −1.32; every export/import leg; `fx_ok` must hold; `eps_pibar_au`/RER (113× miss) should close substantially | control: the leg's contribution to `AU_S_GAP` must be O(0.1–0.3 %) on the certified shock, as production's is |
| 1.4 | **T2** dwelling target ÷(1−ρ) | `dwelling_investment_pct` on every shock; five DEFECT rows expected to leave DEFECT; `eps_i`/IH toward −0.905 and IH/GDP toward 1.4 | the `eps_tot_perm`/dwellings sign must turn negative (A6) — if it does not, the missing `a_ih_ph`/`a_ih_pnew`/`c_eg` legs are the next stage |
| 1.5 | **T9** `AU_HD_GAP` on deviations | dwellings and house-price legs; SS of `AU_HD_GAP` → 0 (control) | |
| 1.6 | **T6** ULC regressor → `AU_PIW_GAP` | `pQ`-attributed legs (6); the CPI phase lag (A10) is the target statistic | |
| 1.7 | **T16** farm-capacity export leg; **T20** target gap-leg timing (or disclose) | exports, small | |
| 1.8 | **T8** `beta_ct` re-try on the full restriction (trap 64), else renormalise | consumption on `eps_g`, `eps_wdr`; Check X's OPEN closes either way | G24's explosion must be reproduced *or refuted* on the joint restriction before renormalising |

### 7.3 Phase 2 — the priced object repairs already in the driver (~1 week)

| stage | what | notes |
|---|---|---|
| 2.1 | **T5 + `theta_rer` jointly**: land `AU_PI_M = w_ne·AU_PI_M_NE + w_e·AU_PI_M_E` in `imports.mod` with the §1.-266(11) reordering, and the `theta_rer` fold from `PREREG_PHASE_C0_THETA_RER.md` §5–8, as ONE stage. | Twice reverted on sign flips of `eps_tot_perm/cpi`. That leg is now understood to be an object mismatch (core vs headline), so the kill clause should be evaluated on **`AU_PI_C`** (core vs production's `pi_c`), not on the headline leg, until 2.2 lands. Pre-register that re-pointing explicitly. |
| 2.2 | **T7 STAGE 3b**: `diff(log(AU_PQ)) = AU_PI_AU/100 + res_AU_PQ_C`. | Object repair; magnitude not promised; expect the `eps_tot_perm/cpi` verdict re-adjudicated. Note this takes the twin *out* of the RSH/DINGO band toward production (`D` §4.2 item 8) — record it. |
| 2.3 | **PHASE E `pi_ih`** full port (`AU_PI_IH`, `AU_P_IH_L`, `AU_P_IH_STAR_L`) and the dwelling price legs `a_ih_ph`, `a_ih_pnew`, `c_eg` with `AU_P_IH_L − AU_P_C_L`. | closes the housing block's remaining attribution; A6 and P5 both point here. |
| 2.4 | **PHASE F** trade prices (`p_X_star_level`, `p_X_level`, `pi_x`) and **T14** the non-credit `uc_k` terms. | |
| 2.5 | **T15** business-investment scale object (or disclosed rescale). | |
| 2.6 | Re-adjudicate the 104 UNADJUDICATED rows against the bracket [38.7 %, 91.2 %]; land the cheap PORTs (`ln_K_nm`, `dln_k_nm`, `dln_y_star_nm`…). | judge by defects closed, not by the count. |

### 7.4 Phase 3 — the financial/FX block (the largest class miss; ~1 week)

Production is inside the class on the monetary FX and 10y legs; the twin is 3.1× below the floor
and 1.77× above the top respectively. This phase is the port's biggest single gain and it is
independent of the regime work.

| stage | what | acceptance (parity) | class comparator (warning) |
|---|---|---|---|
| 3.1 | **`AU_PV_I`**: a geometric PV (κ₁₀ = 0.97) over the twin's shared belief core with production's Φ (`build_pv_var.m` ports directly), replacing the flat perceived-AR average in `AU_I10Y_GAP`. | `eps_i`/10y within the 36 % diagnostic band of +0.206 pp; `pf_e2_e3` front-loading ratio reported | AU event-study +0.20…+0.40; class +0.11…+0.28 |
| 3.2 | **`AU_PV_I_UIP`** on `(AU_I_GAP − AU_I_US_GAP)` at β = 0.92; re-point `AU_S_GAP`'s UIP leg to it at `alpha_s_uip = 0.0185`; retire `au_s_uip`. | `eps_i`/RER sign, phase and within 36 % of −1.32; `fx_ok` in every regime | class 0.40…2.4 % appreciation |
| 3.3 | `alpha_s_rlong` leg (needs `i_10y_eh` — available once 3.1 lands) and `s_bar = −theta_rer_com·pcom_bar`. | `eps_tot_perm`/RER stays INSIDE (it is today, −2.13 vs −2.13) | |
| 3.4 | Re-run the whole battery; expect exports, imports, `eps_pibar_au`/RER, and the three "central bank eases" legs (A7) to move; attribute each. | Check Z should fall; the `financial` UNPORTED ratchet should fall from 5 | |

### 7.5 Phase 4 — the three expectation regimes (~2 weeks; needs the 0.5 ruling)

**4a. VAR / backward (ECB-BASE analogue)** — `C` §6.1:
- B1 live comparator for `ib_nm`/`ih`/`n_nm` from `kappa_pac_*` at live `b0_*` (MATLAB-free from
  `model_object.json`); B2 re-mint `ih` at live `b0_ih = 0.5397`; add a `kappa`-form arm for the
  three hosts and measure both arms on the monetary and ToT shocks (T11).
- B3 restore the `pv_u_gap` loadings to the wage curve (at minimum `b_yhat_nm`) or state the
  omission as a measured cost.
- B4 a Check-J analogue over the *minted* h-vectors; B5 split WALL 5b's headline into "reproduces
  the literal" vs "reproduces production's live term".
- Acceptance: monetary IRF eight legs sign-exact, phase within 8 quarters, magnitude within the
  36 % band of production R0 on GDP, C, IB, IH, u, CPI, 10y, FX; **the FX and 10y legs are the
  ones this phase must close** (they are the two the twin misses against the class on its own).

**4b. MCE (ECB-(RE)BASE full-MCE analogue)** — `C` §6.2:
- M1 R-B3(a) re-adjudication (0.5); M2 `FIN_DEFAULT = true` if ruled; M3 the UIP object (3.2);
  M4 **decide the GN-on-a-trending-target question** (keep GN as native MCE does / detrend /
  measure-and-publish the wedge) — the one open *design* question; M5 `pf_termpe` third rate
  (T18); M6 a `pv_u_gap_mce` analogue so the wage slack term goes forward under PF; M7 cross-check
  one block against Dynare's native `pac_model(... model_consistent_expectations ...)` as a
  correctness certificate, not a migration.
- Acceptance: PF phase-0/2 PASS; jumpers revert; E2/E3 walls; the 10y front-loads (impact/peak → 1)
  and the E3 dated-shock table shows anticipation in the 10y and FX (today exactly 0 for k > 1).
- Class comparator: GDP trough dampening ratio PF/R0 in [0.56 (ECB), 1.0]; inflation response
  falls under MCE (ECB) — **disclose** if it rises (FR-BDF and production both have the nominal
  side *not* falling; the class is split).

**4c. HYBRID (ECB-(RE)BASE "backward + financial and UIP MCE")** — `C` §6.3:
- H1 third generator mode: `opts.fin = true`, PAC rewrite skipped (~20 lines); H2 needs M1–M3;
  nothing for `pv_r_lh` (inert in production at `alpha_c_r = 0` — record, do not build); H3 wall
  it as `pf_monetary_irf` walls PF, with the R2 pin column as comparator.
- Its scientific value: it lets the twin **test** production's HYBRID-deepest anomaly (D1) rather
  than avoid it. Report the financial-step sign against both ECB (−18 %) and FR-BDF (+61…+90 %).

**4d. The `omega_pibar` question.** The twin's forward variant zeroes it. This is P1 and it is
production's decision: either production re-specifies the anchor/rule so the Taylor principle
holds (estimate `alpha_i` under the anchor; consider the MARTIN practice of imposing ≥1 only
if the estimate is indefensible), or the twin carries the switch permanently with the divergence
in the RDP. Do not leave it as an undocumented PF-only override.

### 7.6 Phase 5 — class-conformance pass and disclosure (~1 week)

1. Run the eight standard shocks under all three twin regimes (build the cost-push and
   term-premium shocks — both are constructible once `AU_PQ_NM`'s residual and `AU_TP_GAP` are
   the instruments; production's normalisations in `CURRENT_IRF_PINS.txt`).
2. Produce the twin's `D`-style table with class bands; every OUTSIDE carries a one-line cause
   citing the equation. Never tune.
3. Split every miss into **inherited** (production's, §4) and **own**. For each inherited item
   file a production ticket in the register (P1–P7, P14 are the material ones); for each own item
   a twin stage.
4. Re-run `check_bk_var`/`check_bk` analogues — the twin's walls are the pilot gate, the BGP
   walls (0.013/0.022/0.020), PF phase 0/2, and the 17-guard sweep — and re-freeze Check W only
   on the principal's ruling.

### 7.7 Phase 6 — estimation in dd form (the ECB-MC route; after the cutover decision)

Only after Phases 1–5, because it removes the backward regime's only acceptance test
(`C` §6.1): re-estimate speeds and short-run dynamics by `pac.estimate.nls` on the Australian
panel with the theory targets imposed (coefficient policy); estimate the shared belief core as a
companion VAR on Australian data and re-mint the h-vectors and the `pv_*` objects from its Φ;
keep every imposed elasticity and disclose every calibration. Acceptance moves from parity to
the class bands plus the twin's own gate walls. This is where the twin can become *better* than
production rather than equal to it.

### 7.8 What NOT to do

- Do not build the joint "STEP 2+3 counterweight" — refuted in all three forms (§1.-268).
- Do not add more level machinery to the CPI before 2.1/2.2 land.
- Do not unseal Check W; do not re-open `theta_dem`, `alpha_c_r`, the `s_bar` base, the `pQ_level`
  SUBST, or `ln_Leff_cyc`.
- Do not tune any coefficient into a class band; do not impose a stylised fact against a
  significant estimate (and do not keep an insignificant one against theory).
- Do not quote a comparator from prose: FR-BDF numbers are `[vec]` from the PDFs (`D` §5.3),
  MARTIN's from the 2025 Bulletin, and the 2026-08-18 ECB reads are corrected in `D` §5.4.

### 7.9 Estimated effort and dependency graph

```
Phase 0 (instruments)  ──►  Phase 1 (mechanical, 8 stages)  ──►  Phase 2 (object repairs)
                                                  │                        │
                                                  ▼                        ▼
                               Phase 3 (financial/FX)  ◄──────────  0.5 R-B3(a) ruling
                                                  │
                                                  ▼
                               Phase 4a VAR ──► 4b MCE ──► 4c HYBRID ──► 4d omega_pibar (production)
                                                  │
                                                  ▼
                               Phase 5 class pass + disclosure  ──►  Phase 6 dd estimation (post-cutover)
```
Roughly: 0 = 1 day; 1 = 2 days; 2 = 1 week; 3 = 1 week; 4 = 2 weeks; 5 = 1 week; 6 = open.
Three batteries per stage is the measured norm (two find your own mistakes).

---

## §8 OPEN RULINGS THIS DOCUMENT REFERS UP

1. R-B3(a) re-adjudication (0.5) — the model-consistent 10y, killed at K0 on a stale archive.
2. Whether `gdp_deflator_inflation_qtr_pp` and the `pi_c`-vs-`pi_au` scoring stay as they are
   (§1.-270(7), §1.-272).
3. `beta_ct`: re-try on the joint restriction, else renormalise (T8).
4. `alpha_ph_y = 0` (imposed for BK) — re-test in the twin (P5).
5. P1 — the Taylor principle in production.
6. Check W's seal (unchanged; failing by design).
7. Whether this document becomes an annex to `research/workflow_sep2.md` (the single driver) —
   it has not been made a driver, per §1.-244.

## §9 EVIDENCE DISCIPLINE

Every number above is either from a tracked artefact named beside it, from `model_facts.py` at
`mod_sha1 81152876…` (FRESH at write time), or from a reference PDF with the read method stated
in `D` §0.1. Four twin defects (T1–T4) were re-verified against the source in this session;
the remainder carry the grade of the audit that found them. Nothing here is conformance
evidence for production (R6); nothing here re-litigates a §5 ruling.
