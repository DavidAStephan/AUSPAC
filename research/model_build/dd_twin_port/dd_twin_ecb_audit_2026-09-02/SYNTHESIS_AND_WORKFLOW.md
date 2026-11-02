# dd-twin vs ECB-BASE mechanics — SYNTHESIS, DEFECT REGISTER AND THE WORKFLOW TO CLASS-CONFORMANT IRFs

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-02 -->
<!-- twin: endo 358 (aux 68) | exo 121 | param 713 | mod_sha1 9e5ba48a39e6 | COVERAGE 146/377 = 38.7 % | register §1.-274 -->

**Question asked.** Is `auspac/` close to replicating the mechanics of an ECB-BASE-type model for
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
~5e-17 on all six companions. `[stated]` — `auspac/gates/pilot_gate_report.txt` WALL 1/2/5/5b.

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
| **T17** | **Instruments that score the wrong object.** `shock_legs.m:56` scores `govt_investment_pct` NULL in all ten shocks while `AU_IG` is a live ported ECM read by eight equations; `gdp_deflator_inflation_qtr_pp` NULL on a falsified ground (§1.-270); no y/y CPI leg exists, so the RBA band cannot be read off the twin. | `auspac/parity/shock_legs.m:7,19,56` | `[stated]` | Phase 0 of the workflow. |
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
| **P15** | **`auspac_shock_matrix.txt` and `CURRENT_IRF_PINS.txt` disagree on `ln_IB` and nothing else** (e.g. `eps_g` +0.541 vs −0.418). Pins are authoritative; re-run `ecb_shock_matrix.m`. | `research/comparators/standard_shocks_2026-08-19/` | NEW (`D` §5.1) | one comparator column is `[unverified]` until then. |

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
   `zsh auspac/run_step.sh <TAG>` (~12 min); judge by `<TAG>.done` token mtimes; guard sweep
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
| 0.3 | Re-run `research/comparators/standard_shocks_2026-08-19/ecb_shock_matrix.m` to resolve the `ln_IB` conflict with the pins (P15); add a **sustained-G variant** of `eps_g` so ECB-(RE)BASE Fig 12 becomes comparable while the transitory one stays for FR-BDF. | production-side instrument, read-only for the model. |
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
- H3 LANDED §1.-333 (`L38C`): the hybrid exhibit is walled (eight signs, `fx_ok`, `FX_Q1_POS_PIN | HY`
  written); its terminal-sweep instrument for `FX_PHASE_PIN | HY` returned UNDECIDED and is filed for
  the principal as **R19**. **Row 4c-H4** (instrument-only, superseding this plan's terminal rule) is
  named: TERMINAL-1 needs an amplitude-decay arm, PHASE-2 a non-negligible-hump precondition, and
  C-H8's negative arm needs executing — gates R19's option (b), not this phase's H3 acceptance.
- H4 MEASURED §1.-337 (`H4A`, probe-only): the amendment is measured and the rule's failure is
  explained — the reported hump is a **max over two unrelated objects**, a last-column excursion
  that is NON-MONOTONE in `T` and a stationary interior feature at Q135 (`+0.000789 %`, ratio
  `0.007421`), so the classification hinged on their crossing. The amended rule returns
  `TERMINAL-ARTEFACT` invariantly over `tol/2 … 2·tol` with the floor READ from the pin. C-H8's
  regeneration path is exercised only positively; its structural negative **remains open**.
- **Row 4c-H6** (added 2026-09-07, filed by 4c-H5's own adjudication, §1.-341). R19(b′)'s second
  conjunct is a **partial delivery**: `split_hump` cuts at the **T−2 boundary**, which agrees with
  `TERMINAL-1′` but is not the boundary between the two OBJECTS, so the "interior feature" column
  reports the terminal excursion's shoulder at three of four runs (91–97 % of the adjacent last
  column) and isolates §1.-337's stationary Q135 object only at T = 400. The row's own prereg named
  this test and it fired. **4c-H6**: rename the column to `interior-window max (1..T−3)`, print a
  further named row at the **fixed quarter Q135** at every `T`, and narrow the pin header's claim to
  what is delivered. ⚠ It must **not** cut the window by the terminal object's decay — choosing that
  constant is exactly what clause 4 forbids in a row whose subject is a threshold. Instrument-only.
- **Row 4c-H5 supersedes this plan's terminal rule** (added 2026-09-07). R19 was **ADOPTED at
  option (b′)** by the principal (§1.-338), so the amended rule and the two-component reporting
  are **implemented in the live parity leg** and the `HY` row of `fx_phase_pin.txt` is written
  under the amended classification — closing the gap where the hybrid exhibit shipped with one
  wall fewer than R0 and PF. A LIVE instrument stage, tag `L41A`; no `.mod` change; the pin's
  OBJECT is unchanged (the `HY` row still carries the full-path ratio at the exhibit's own `T`,
  the same object as R0/PF), and what the amendment changes is which classification that object
  is written under. C-H8's structural negative is **NOT** in this row's scope and stays open.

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
7. Whether this document becomes an annex to `research/sessions_archive/workflow_sep2.md` (the single driver) —
   it has not been made a driver, per §1.-244.

## §9 EVIDENCE DISCIPLINE

Every number above is either from a tracked artefact named beside it, from `model_facts.py` at
`mod_sha1 81152876…` (FRESH at write time), or from a reference PDF with the read method stated
in `D` §0.1. Four twin defects (T1–T4) were re-verified against the source in this session;
the remainder carry the grade of the audit that found them. Nothing here is conformance
evidence for production (R6); nothing here re-litigates a §5 ruling.

---

## ADDENDUM A1 (2026-09-03) — THE AUDIT RE-READ AGAINST ITS TERRITORY AFTER SIX LANDED STAGES

<!-- written: 2026-09-03 (evening, after battery L24B) at head 1f17a298, tree CLEAN and PUSHED; the commit carrying this addendum is the next head.
     twin at write time: endo 365 (aux 66) | exo 122 | param 729 | mod_sha1 db059db95f06 | COVERAGE 150/377 = 39.8 % | register §1.-296 (this review: §1.-297)
     production (model_facts.py --stamp): model-sha1 81152876c356c591092d579de017fe671ace2b20 | flags: REGIME=0 COMFX=0 OPS=0 — UNCHANGED since the body was written -->

**What this is.** The body of this document (§1–§9) is a dated finding written at twin `mod_sha1 9e5ba48a39e6`
(endo 358, coverage 146) and is NEVER rewritten. Between that vintage and today, ladder rows 0.1–0.6, 1.1, 1.2a,
1.5, 1.6, 1.7, 2.1, 2.2, 2.3 (a+b), 2.4a and 4b-M5 LANDED, rows 1.3, 1.4 were built and REVERTED with findings,
ruling R8 was RULED and R9 was FILED (register §1.-275 … §1.-296). This addendum re-reads §1, §3, §7 and §8 against
the artefacts as they stand at `L24B` and says, item by item, what a landed row changed, what is UNCHANGED, and how
far each phase's acceptance line is from being met. **It supersedes nothing in the body by deletion; where a
sentence of the body is now false it is named here and the body keeps it.** The living checklist remains
`WORKFLOW_STATUS.md`; this addendum names five new ledger rows (A1.5) so that Check O's S1 resolves them.

**Evidence, all read at `L24B` (2026-09-03 15:45–16:00 stamps), never from memory:** `auspac/L24B.done`,
`auspac/parity/equivalence_report.txt` (SUMMARY and CLASS BANDS blocks), `auspac/parity/shock_battery_report.txt`
(SUMMARY), `auspac/parity/monetary_irf_report.txt`, `auspac/parity/pf_monetary_irf_report.txt`,
`auspac/parity/pf_e2_e3_report.txt`, `auspac/probes/pf_phase2_report.txt`, `auspac/L24B_pf.log`,
`python3 auspac/aux/check_coverage.py`, `auspac/aux/equivalence_pin.txt`, `auspac/parity/biphasic_legs.csv`,
and the register entries cited per row. Grades: `[stated]` = read from one of those; `[inferred]` marked.

### A1.1 §1 THE VERDICT, RE-READ

| object | at the body (2026-09-02, `9e5ba48a39e6`) | today (`L24B`, `db059db95f06`) | source |
|---|---|---|---|
| coverage (PORT only) | **146**/377 = 38.7 % | **150**/377 = 39.8 % (+`pi_m` 2.1; +`def_p_IH_level`, `def_p_C_level` 2.3a; +`p_X_level` 2.4a — the row-by-row rule, never a summary) | `check_coverage.py` S4 |
| the rest of the 377 | 65 PARTIAL / 35 SUBST / 104 UNADJUDICATED / 15 DDFORM / 12 MINT | 67 PARTIAL / 37 SUBST / **96** UNADJUDICATED / 15 DDFORM / 11 MINT + 1 MINT-PARTIAL | same |
| parity legs | 135 scored: INSIDE **11**, NEAR 23, ATTRIBUTED 72, DEFECT 28, NULL 18 | 145 rows (row 0.1 grew the map: `govt_investment_pct` scored, y/y CPI added), 144 evaluated: INSIDE **17**, NEAR 23, ATTRIBUTED-UNPORTED **64** [ib_nm 7, employment 14, housing 4, pQ 2, wages 6, exports 5, imports 4, fiscal 9, financial 4, supply 7, consumption-remainder 2], DEFECT **44** (every one pinned OPEN with a verdict; Check Z 44), NULL 9, CERT-NEGLIGIBLE 10, OBJECT-MISMATCH 1 | `equivalence_report.txt` SUMMARY |
| ratchets | TOTALGAP 100 / INSIDE 11 | TOTALGAP **108** / INSIDE **17** (re-based 100 → 113 at row 0.1, then 112 at 2.1, 109 at 2.2, 108 at 2.3b; unchanged at 2.4a) | `equivalence_pin.txt` |
| shock battery (6 shocks + null port) | "21 apparent sign flips, 13 of them phase" on the 83-leg decidable set | decidable set 92 (row 0.1): TIER 1 sign PASS **79** / MISS 13; TIER 2 phase PASS **12** / MISS 69 of 81; TIER 3 90 of 92 outside the 1e-2 reference band (comparator); 5 UNATTRIBUTED | `shock_battery_report.txt` SUMMARY |
| class bands (row 0.2, warnings only) | not yet printed | 36 leg-bands: TWIN outside **21**, PRODUCTION outside **17** (first read 20/17 at row 0.2; 21 since row 2.2's lobe-order argmax on `eps_s/policy_rate`) | `equivalence_report.txt` CLASS BANDS |
| PF terminal condition | typed two-rate classifier; `AU_N` PE* 46 % high (T18) | mode **OWN** (row 4b-M5): every host pinned to its own trend half's drift; `AU_PQ_NM` own 1.5219e-2 → OWN (gap-drift 0.000 of the wall, spread 0.021/0.30); `AU_IH` → OWN at **0.165 of the wall** (the dwelling target's new regressor drifts on the PF no-shock path, §1.-295(5)) | `L24B_pf.log`, `pf_phase2_report.txt` |

**Paragraph by paragraph.**

1. **Architecture — UNCHANGED, one addition.** Everything §1.1 says still holds `[stated]` (`pilot_gate_report.txt`
   ALL PASS, WALL 5/5b, `step5_belief_layer_report.txt` ALL PASS at `L24B`). The one structural addition since:
   the PF harness's terminal condition is now derived per host from the drift of the object its own growth-
   neutrality term names (`pf_own_rate.m`, §1.-293), which is the dd-form's own boundary condition rather than a
   typed BGP rate the path need not sustain. ⚠ One `pf_termpe` line in every `<TAG>_pf.log` still reads
   `-> REFUSED (spread 5.816/0.30)` for `AU_PQ_NM`: that is the pinned trend-OFF T = 80 attribution record the band
   instrument reads (mode `'tail'`, §1.-293(4)), printed verbatim as a diagnostic (`pf_phase2_report.txt` "ROUTE:
   BOTH"); it pins nothing and the token is `PF PHASE-2 PROBE: PASS`.
2. **Economics — CHANGED IN CONTENT, the verdict word ("partly") unchanged.** The nominal side is materially closer
   than the body describes: the twin's CPI is production's HEADLINE `pi_au` (row 2.2, §1.-294 — both certified
   impact legs INSIDE: `eps_tot_perm/cpi` +0.1979 @Q1 vs +0.1965, `eps_s/cpi` −0.586 @Q1 vs −0.582); the import
   composite is live and the frozen belief-core set is EMPTY (row 2.1, §1.-289); the price host reads production's
   ULC object (1.6) and `theta_rer` (2.1); the trade-price family is complete on the twin's side (`AU_P_M_*` at STEP
   1, `AU_P_X_*` at 2.4a, §1.-296(4)). The dwelling target now carries every one of production's live legs
   (`a_ih_ph`, `c_eg` from M6; `a_ih_pnew` at 2.3b, §1.-295) — the leg SET is complete and the target's FORM (T2) is
   what remains. The GDP identity carries `AU_IG` (1.2a). **UNCHANGED:** the financial/FX block is still "the one
   that is not close" — on the monetary shock the RER is −0.1266 @Q7 against −1.320 @Q8 (ln-ratio −2.344) and the
   10-year +0.4854 pp ann against +0.2062 (ln-ratio +0.856), both `[stated]` (`equivalence_report.txt` EPS_I,
   `monetary_irf_report.txt` P13/P14); and §1.2's RBA-share sentence (the exchange-rate channel ≈ 60 % of
   transmission, `D` §1.1) stands as the reason that block is the largest gain still on the table.
3. **The parity object — CHANGED:** the table above. Of the six new INSIDE legs, four are the CPI chain's and the
   dwelling block's (2.2, 2.3b), two are row 0.1's newly scored public-investment legs. The 44 DEFECTs include the
   twelve row-0.1 legs pinned OPEN at birth, the R8 leg (`eps_pibar_au/real_exchange_rate_pct`, SIGN-NOT-LICENSED),
   and two knife-edge lobe-order pairs (`eps_s/policy_rate_{ann,qtr}`, lobe ratio 0.985, three crossings — A1.5 row
   0.7). The body's "thirteen of 21 flips are phase" is now instrumented: `biphasic_legs.csv` labels every biphasic
   leg `T1:LOBE-ORDER` / `T1:INVERTED`, and clause 3(b) of every prereg is tied to that label (§1.-286(2)).
4. **IRFs against the class — CHANGED, and one sentence of the body is now FALSE.** On the monetary shock twin R0 is
   today INSIDE the class band on dwellings (−0.852 in −2.5..−0.64), imports (−1.50 in −1.52..−0.25), unemployment
   (+0.169 in 0.11..0.22) and the y/y CPI (−0.129 in −0.157..−0.054; also inside the RBA band −0.25..−0.10 — for
   the wrong reason, 47 % of certified and eight quarters late), and OUTSIDE on GDP (**−0.806 @Q14 against a floor
   of −0.68** — the body's "inside on GDP magnitude (deep edge)" no longer holds: rows 2.1–2.3b deepened the trough
   from −0.777), consumption (−1.34 vs −0.30, 4.5×), business investment (−3.81 vs −3.3), exports (−0.069 vs a
   floor of −0.16), the 10-year (+0.485 vs a top of +0.275, 1.77×) and the exchange rate (−0.127 vs a floor of
   −0.40, 3.2× below). Twin PF is inside on GDP (−0.375) and business investment (−2.128). Production R0 is inside
   on eight of the twelve `eps_i` bands in the block (the body said nine of twelve on `D`'s set; the block's set
   differs by the two unemployment rows and the RBA row — not a change in production). **UNCHANGED:** the twin's
   own worst misses are all `financial`; most of the rest is inherited (`eps_g` CPI sign, `eps_tot_perm` GDP and
   RER, `eps_wdr` imports/investment are OUTSIDE on both sides).
5. **Expectations — structure UNCHANGED, one paid item, one new referral.** Still no hybrid; the MCE regime is still
   real-side only: E3's dated-shock impacts on the 10-year and `s_gap` are exactly 0 for k > 1 (`pf_e2_e3_report.txt`,
   the R-B3 design statement), and the 10-year's impact/peak is 1.000 in BOTH regimes because the object is a
   perceived-AR average in both (T10). The regime fan on GDP is −0.806 (R0) → −0.375 (PF), ratio **0.465** (body:
   0.47; ECB-(RE)BASE 0.56) — still ~2× over-damped by omission. PAID: T18 (row 4b-M5). NEW: the twin's nominal side
   under perfect foresight on the shipped baseline is **R9** (§1.-292) — the no-shock PF path sustains CPI inflation
   1.08 %/q against `pi_ss` 0.625, and the drift is the joint model's (instrument share 0 %), not the harness's.
6. **The four verified mistakes — one PAID, one half, two OPEN as findings.** T3 PAID (1.1); T4 half PAID (1.2a,
   the inventory half designed); T1 built, unit-correct, REVERTED on five away-flips and re-sequenced to Phase 3
   (§1.-280 — the ×100 bridge cannot land without the UIP present value it sits beside in production); T2 built,
   REVERTED, re-filed as a FORM question (§1.-281 — the 1/(1−ρ) factor on a STATIC target double-counts the host's
   persistence). Check BR (the unit-bridge guard the body's "third guard blind spot" asked for) exists and FAILS BY
   DESIGN on T1 (§1.-276(2)).
7. **Production — UNCHANGED, sharpened at two points.** P15 CLOSED (the 08-19 matrix was a pre-promotion vintage,
   §1.-277(1)). P6 sharpened: on a SUSTAINED +1 % of GDP arm production's inflation is POSITIVE (+0.023 pp y/y) but
   ~7× the class's floor too small (§1.-277(2)), so the sign half of `D`'s finding was transitory-vs-sustained and
   the size half stands. P12 TICKETED with Check E §2's positive-liveness evidence (§1.-276(2)). P1 gains twin-side
   evidence through R9: the `omega_pibar` loop carries 19 % of the PF excess over `pi_ss`, and 17 % survives a
   residual-free path (§1.-292(6)–(7)). Nothing in §4 is re-litigated; `dynare/` untouched.

### A1.2 §3 THE DEFECT REGISTER T1–T20 — DATED STATUS

| # | status (2026-09-03) | evidence |
|---|---|---|
| T1 | **OPEN** — built, unit-correct, REVERTED; re-sequenced to Phase 3 rows 3.1/3.2 | §1.-280 (`L13A`): `fx_ok` held, `eps_i`/RER −0.127 → −0.191 toward, but five legs flipped AWAY (RER on `eps_pibar_au`/`pop_bar`/`ustar`; `eps_s`/policy ×2): at full strength the leg dominates the RER with no `pv_i_uip` counterweight. Check BR FAIL by design on `au_s_pi` (`L24B`). |
| T2 | **PARTLY PAID / RE-FILED** — the ÷(1−ρ) FORM is wrong for a static target; the leg SET is now complete; the FORM question stands | §1.-281 (`L14A`) REVERTED: overshoots on 5 of 9 dwelling legs, Check H fired. Visible today on `eps_tot_perm/dwelling_investment_pct` +0.236 @Q4 vs −0.477 @Q8 (`T1:LOBE-ORDER`, pin OPEN, §1.-294(3)/§1.-295(4)). |
| T3 | **PAID** | §1.-278 (`L11A`) |
| T4 | **PARTLY PAID** — `AU_IG` in the identity (1.2a, WALL 2 1.1e-13); inventories DESIGNED not built | §1.-279 (`L12C`); 1.2b design in `PREREG_1_2A_GDP_IDENTITY_IG.md` §0 |
| T5 | **PAID** (under R8) | §1.-289 (`L21D`): composite live, frozen set EMPTY, coverage 147 |
| T6 | **PAID** — the CPI phase moved the right way and a gap remains | §1.-283 (`L16B`): `eps_i`/CPI q/q Q15 → Q13 (cert Q5); today Q13 |
| T7 | **PAID** | §1.-294 (`L22D`, third build) |
| T8 | **BLOCKED on R3** | row 1.8; §1.-246 (joint retry recorded, still a kill); the renormalisation is a calibration → R3 |
| T9 | **PAID** | §1.-282 (`L15A`) |
| T10 | **OPEN** (rows 3.1/3.2) — with new evidence naming its acceptance | today 10y +0.4854 vs +0.2062 pp ann; RER −0.1266 vs −1.320; the R8 leg (±0.01 vs +0.92, §1.-288) and row 1.3's five legs are Phase 3's acceptance test |
| T11 | **OPEN** (4a-B1/B2) — untouched; Check B still scores against the dormant vectors | `L24B` CHECK B PASS `[stated]` |
| T12 | **OPEN with new evidence** (4b-M4) | §1.-292: GN stripped under MCE while the price target drifts 1.35 → 1.52 %/q on the shipped baseline; drift is the model's (instrument 0 %), PF transform 54 %, residuals-as-a-set 83 %, `omega_pibar` loop 19 %, model-own 17 % → R9. The body's per-host wedge numbers (−1.63 %, −1.14 %, …) are that vintage's `[unverified today]`. |
| T13 | **OPEN** (4b-M2/M3/M6) — unchanged | `pf_e2_e3_report.txt` `L24B`: 10y/`s_gap` impacts exactly 0 for k > 1; impact/peak 1.000 both regimes |
| T14 | **OPEN, SCOPED** (row 2.4b) | §1.-296(1): `rp_k = AU_P_IB_L − AU_P_QNM_L` and `alpha_CIT·AU_TAU_CIT_GAP` constructible; `cg_k` not carried; `100·delta_k` drops in gap form; LIVE on business investment; both PF margin lines are clause 1 |
| T15 | **OPEN** (row 2.5) — the comparator to disclose beside 2.4b | today `eps_i/business_investment_pct` −3.81 vs −2.157 (the twin OVER-responds on this shock, so the "77 % LR elasticity" is not the binding miss there; read it on `eps_tot_perm` and `eps_i` both) |
| T16 | **PAID** — live and measurably weightless | §1.-284 (`L17A`) |
| T17 | **PAID** — `govt_investment_pct` scored, y/y CPI added; `gdp_deflator` stays NULL with a shadow read → R2 | §1.-275 (`L01B`) |
| T18 | **PAID — and its PREMISE REFUTED** | §1.-293 (`M5C`) landed the second branch of T18's own fix line ("derive g per host from its own target law"); §1.-292 measured that the price host's drift is NOT a third typed BGP rate but the joint model's on the shipped baseline (moving the terminal pin moves it by 1e-17). `AU_N` PE* 3.736e-3 (own), the 46 % mis-pin gone. |
| T19 | **OPEN — no row owned it** → row 2.7 (A1.5) | unmeasured, as the body says |
| T20 | **PARTLY PAID** — DISCLOSED in `coverage_map_pin.txt` (`ib_hat`/`ih_hat` rows); the lag itself → row 1.9 (A1.5) | §1.-284(3) |
| "third guard blind spot" | **PAID** — Check BR | §1.-276(2) |

### A1.3 §8 RECONCILED WITH THE LEDGER'S §8

| id | status | evidence pointer |
|---|---|---|
| R1 R-B3(a) | OPEN | §1.-276(3): the 08-22 KILL was on a stale archive; on a per-vintage archive the extension PASSES K0–K6 (`refresh_before.sh` after every landing; `L24B` RB3A PASS through K6). K7/K8 are R1's to authorise; `FIN_DEFAULT` untouched. |
| R2 `gdp_deflator` NULL / core-vs-headline scoring | OPEN | §1.-275(1c): the ruled substitute `100·Δlog(AU_PQ_NM)` is PRINTED beside the NULL row at every battery, REPORTED-NOT-SCORED; the core-vs-headline half is now moot in substance (the twin's CPI IS headline, 2.2) and the `AU_PI_C` shadow beside the CPI legs is reported never scored. |
| R3 `beta_ct` | OPEN | §1.-246; row 1.8 BLOCKED |
| R4 `alpha_ph_y = 0` | OPEN | no new evidence |
| R5 P1 Taylor principle | OPEN | new twin-side evidence at §1.-292(6)–(7) (the anchor loop's 19 %; 17 % model-own); R9 is its PF face |
| R6 Check W seal | OPEN | `L24B`: `[frozen-parity] Check W FAIL` by design |
| R7 does §7 supersede the driver's §3 ladder? | OPEN — **referred up, not ruled here** | In practice every stage since Phase 0 has run off §7 through the ledger: 21 register entries (§1.-275 … §1.-296), 15 rows LANDED/RULED, 2 REVERTED, every prereg citing §7 and `WORKFLOW_STATUS.md`; the driver's §3 head (3.2a) landed AS ledger row 2.2. The driver's §2A already points here. That is the fact; whether it makes §7 the driver's ladder is the principal's. |
| R8 kill-clause scope for an unlicensed-sign leg | **RULED (a)** 2026-09-03 | §1.-288; the sentence in driver §6 and in every prereg's clause 3 since; the R8 block in `equivalence_pin.txt` holds one leg |
| R9 the twin's nominal side under PF on the shipped baseline | **OPEN** (filed 2026-09-03) | §1.-292: no-shock PF path CPI 1.08 %/q, VA-deflator 1.35 (1.52 after row 2.2), anchor 0.76, inflation gap +0.32 pp, policy gap +0.66 pp, unemployment gap −0.89 pp for 400 quarters (backward on the same baseline 0.67 / 0.96 / 0.64 / +0.03 / +0.46 / −0.72); instrument 0 %, PF transform 54 %, carried residuals as a set 83 % (nominal pair 7.7 %), `omega_pibar` loop 19 %, model-own 17 %. Next measurement named, not done: leave-one-out over the `'hosts'` carry set → row 4b-M9 (A1.5). The question: is a PF baseline that sustains inflation above `pi_ss` acceptable for exhibits that DIFFERENCE two paths, or must 4b-M4 / 4d / a `res_carry` decision land first? |

### A1.4 §7's ACCEPTANCE LINES AGAINST TODAY — HOW FAR EACH PHASE IS FROM MET

- **Phase 0 — MET** (6 of 6 rows, §1.-275..-277). The instruments this addendum reads are its product.
- **Phase 1 — CLOSED OUT, not fully met**: 1.1, 1.2a, 1.5, 1.6, 1.7 LANDED; 1.3 and 1.4 REVERTED with findings
  that re-route them (T1 → Phase 3, T2 → a FORM question); 1.2b designed; 1.8 on R3. The `WALL 1` / Check H
  controls held on every landed row.
- **Phase 2 — 4 of 6 rows LANDED** (2.1, 2.2, 2.3, 2.4a); 2.4b, 2.5, 2.6 OPEN. §7.3's own note on row 2.2 ("takes
  the twin out of the RSH/DINGO band toward production") is now measured: `eps_tot_perm/cpi_inflation_yy_pp`
  +0.256 OUTSIDE the class band 0.01..0.1 beside production's +0.235, also OUTSIDE — an inherited miss, recorded.
- **Phase 3 (§7.4) — NOT STARTED; distance, per row:** 3.1 acceptance "`eps_i`/10y within the 36 % band of
  +0.206": today +0.4854 pp ann, ln-ratio **+0.856 = 2.8× the band**. 3.2 acceptance "`eps_i`/RER sign, phase, within
  36 % of −1.32; `fx_ok` in every regime": sign ok, phase −1, ln-ratio **−2.344 = 7.6× the band**; `fx_ok` HOLDS in
  R0 and PF (`monetary_irf_report.txt`, `pf_monetary_irf_report.txt`). 3.3 acceptance "`eps_tot_perm`/RER stays
  INSIDE": **currently MET** (−2.130 @Q65 vs −2.133, INSIDE) — a state to preserve, not to win. 3.4 "the `financial`
  UNPORTED ratchet should fall from 5": today 4 UNPORTED + 4 DEFECT rows owned by `financial` (`eps_c`/`eps_g`/
  `eps_wdr`/`eps_pibar_au` RER), i.e. 8 legs; the R8 leg and row 1.3's five are the pre-registered acceptance set.
- **Phase 4a (§7.5) — NOT STARTED; the acceptance line scored on today's monetary IRF:** eight legs sign-exact —
  **MET** (TIER 1 PASS); phase within 8 quarters — 7 of 8 (consumption +9 misses; GDP +5, CPI +8 at the edge);
  magnitude within the 36 % band of production R0 — **2 of 8** (GDP ln 0.237 ✓, dwellings −0.060 ✓; consumption
  +0.614, business investment +0.569, unemployment gap −0.678, CPI y/y −0.747, 10y +0.856, FX −2.344 ✗). The two the
  phase must close (FX, 10y) are the two worst, and they are Phase 3's objects — 4a cannot meet its line before 3.
- **Phase 4b — walls MET, comparators NOT:** PF phase-0/2 PASS, jumpers revert, E2/E3 walls PASS (`L24B`). "The 10y
  front-loads (impact/peak → 1)": 1.000 — met vacuously (the object is the same perceived-AR average in R0, T10).
  "E3 shows anticipation in the 10y and FX": **NOT MET** — exactly 0 for k > 1, the R-B3 design statement; it moves
  only if R1 re-opens the extension. Class comparator "GDP dampening PF/R0 in [0.56, 1.0]": **0.465, OUTSIDE**
  (over-damped by omission, as the body said). "Inflation falls under MCE": q/q −0.0120 (PF) vs −0.0330 (R0) — falls,
  ECB-shaped, disclosed. New since the body: the PF baseline itself (R9) — every IRF differences it away; a level
  exhibit would not.
- **Phase 4c (hybrid) — does not exist; unchanged.** Phase 4d — production's decision (R5), unchanged.
- **Phase 5 (§7.6) — BLOCKED on 4c-H3.** Its table exists as an INSTRUMENT for R0 only: the CLASS BANDS block, twin
  outside 21 of 36 vs production 17, no cause column yet (the "every OUTSIDE carries a one-line cause" line is unmet).
- **Phase 6 (§7.7) — not begun; its acceptance object (class bands + the twin's own walls) exists only as the row-0.2
  instrument.** Nothing here moves it; it waits on the cutover decision, which is the principal's.

**The sentence that keeps the ladder pointed at the goal:** six landed stages moved the nominal and dwelling
objects onto production's and lifted INSIDE 11 → 17; the class distance the twin OWNS (FX 3.2× below the floor, the
10y 1.77× above the top, and everything downstream of the RER on every shock) has not moved since the body was
written, because no landed row was in Phase 3. Phase 2's remaining rows (2.4b, 2.5, 2.6) each close a named defect
and none of them touches that distance; Phase 3 is where the twin's own class miss lives.

### A1.5 LEDGER ROWS ADDED BY THIS REVIEW (named here so Check O S1 resolves them; the §7 tables above are not edited)

| new row | phase | what it owns | why no row owned it |
|---|---|---|---|
| **row 0.7** | 0 (instrument) | the knife-edge argmax on `eps_s/policy_rate_{ann,qtr}` (lobe ratio 0.985; crossed at rows 1.6, 2.1, 2.2 — §1.-294(3)): report the lobe ratio and the FRAGILE label BESIDE the verdict and pin the pair FRAGILE so a fourth crossing does not re-pin TOTALGAP/INSIDE as if it were a sign result; scoring rule P51 unchanged (a change to the rule is a ruling, not a row) | §7.0(3) says read the path; nothing owned the ratchet's response to a crossing |
| **row 1.9** | 1 | T20's lag itself: `AU_IB_NM_TARGET` / `AU_IH_TARGET` gap legs contemporaneous where production lags them (−1); one stage, attribution kept separate from T16 | row 1.7 disclosed it and filed the lag "as a separate candidate" with no id (§1.-284(3)) |
| **row 2.7** | 2 (probe) | T19: the `AU_PROD_TR` housing→productivity→wage→price loop — zeroed-weight counterfactual on `au_w_prod_sr` / `au_pq_ulc` under `eps_ih`, size recorded, then decide | T19 had no row in §7.2/§7.3 |
| **row 4b-M8** | 4b (probe) | the PF drift of the dwelling target's new regressor `(AU_P_IH_L − AU_P_C_L)` (`AU_IH` gap-drift 0.165 of the wall at 2.3b, §1.-295(5)): attribute it to the rates `pi_ih` and `pi_c` sustain on the no-shock PF path (R9's class) and state whether the term needs its own anchor before the margin is reached; read at every CPI-chain stage | §1.-295(5) named it "the margin the next CPI-chain stage must read"; no row owned the measurement |
| **row 4b-M9** | 4b (probe) | R9's next measurement: leave-one-out over the `res_carry = 'hosts'` set (each constant printed in `pf_price_host_rate_probe_report.txt` A3), no model change | §1.-292(4) named it "the next measurement, not this one" |

Nothing in the ledger is deleted; row 2.4 stays IN-PROGRESS until 2.4b lands (§1.-296). Register entry for this
review: **§1.-297**.

### A1.6 (added 2026-09-03 evening, after ladder row 2.4b LANDED at L25C, §1.-298)
Row 2.4b minted `AU_RP_K` (production's `rp_k`, :2777), which makes the one `uc_k` term the twin still lacks constructible: `cg_k = rho_cg·cg_k(−1) + (1 − rho_cg)·Δrp_k` (:2780), entering `uc_k` at `−(1 − delta_k)`. It is filed as **row 2.4c** (Phase 2, OPEN) so that 2.4b's attribution stays on the two terms T14 named; T14 itself is PAID at 2.4b (the constructible terms) with `cg_k` and the credit chain (CLOSED, R-B3) the disclosed remainder. The financial block now runs at PILOT 7c-ii (after prices) on two hoisted data-only histories, the row 2.3b method; its two aborted builds (L25A on the levels' bases, L25B on the regressors' end date) are recorded in the prereg's addenda A1/A2 and are the §8.2/§8.3 base-and-range class, caught by the stage's own controls before any model ran.

### A1.7 (added 2026-09-03 night, after ladder row 2.5 REVERTED at L26A/L26R, §1.-299)
T15's status is OPEN with new evidence: the disclosed rescale (option b, the live target's loading at the CES fixed-point value `−theta_kq/uc_k_ss`) lands cleanly but is NOT the fix — the monetary and anchor business-investment legs already over-respond with the weaker loading (`eps_i`/IB −3.84 vs −2.16 certified) and worsen with the stronger (−4.50), and it costs the `eps_c`/IB certificate-band leg on a lobe-order switch. The object is the deepening DYNAMICS (production's target moving with `alpha_nm·k_t`), which needs the I/K stock-flow closure the register returns to the principal (§1.-77(4); the R2 attempts of 2026-08-31). Option (a), the capital-inclusive driver, stays a measured half-port. The stage also exposed that clause 3(b)'s `T1:INVERTED` test is not robust on a razor-edge biphasic path (the `eps_tot_perm` unemployment pair, ratio 0.996, `t1b_sign_ok 0` before and after): from the next prereg the label kills only on a CHANGE in `t1b_sign_ok` (row 0.7's class otherwise). §7.3 row 2.5 is therefore read as: OPEN pending the closure ruling, not a rescale.

### A1.8 (added 2026-09-03 night, ladder row 2.6, §1.-300) — the UNADJUDICATED rows, and the class the inventory lacked
Row 2.6's count on the day was 94 (not 104 as §7.3 says, nor 96 as A1.1 says: rows 2.4a/2.4b took ten). Adjudicated row by row against the pin's own DIRECT-vs-INDIRECT rule: 23 SUBST, 2 PARTIAL, 1 DDFORM, 5 PORT (an inert tranche, battery `L27A`: `ln_XN`, `ln_CN`, `ln_IHN`, `pi_au_trad`, `pi_au_nontrad`), 62 with **no twin equation at all**, and `cg_k` left for row 2.4c. **The 62 needed a relation the inventory did not have.** `UNADJUDICATED` is documented as "nobody looked", and the only alternative was a verdict in a comment block no tool reads — three of which had already decayed (the T9 tranche-2 note calls `sup_rec_E` a build-order deferral while `fiscal.mod` [D5] records it BUILT and REVERTED on a PF-probe scale wall; it calls `ln_IHN` blocked on a deflator that has existed since row 2.3a). `FINDINGS_M6_STAGE1.md` §4.2 named that shape and it was fixed once for DDFORM (gate G9). **`ABSENT`** is the same fix for this class: empty twin column, the note's first word its GROUND (`RULED` 2: the R-B3 anchor; `DESIGN` 20: one employment host, one GDP, no de-drifted slot for the nominal shares; `DEFERRED` 40: constructible, reason and recipe named), asserted by Check C with a sum control over the seven buckets (`= 377`) and a fifth negative control. It counts toward nothing and the two ratchets are untouched. §7.3 row 2.6 is therefore read as: the adjudication is the deliverable, the "cheap PORTs" it names (`ln_K_nm`, `dln_k_nm`, `dln_y_star_nm`) are SUBST — **the FORM difference between production's BGP-loaded capital growth and the twin's exact stock IS the T15 object** (A1.7, §1.-77(4)) — and the honest cheap PORTs were the reporting-only nominal overlay rows whose deflators rows 2.3a/2.4a built. **Filed, not built, with its recipe in the pin: the star-trend quartet** (`dln_c_star_bar`, `ln_C_star`, `dln_ih_star_bar`, `ln_IH_star`) — every input exists and none is a ruled substitute, but the home must run after prices and financial; a tranche of its own if a session wants four inert coverage points. No ledger row is added; row 2.6's scope now includes the `ABSENT` class and this addendum names it before the edit (Check O S1's doctrine, applied to a class rather than a row).

### A1.9 (added 2026-09-03 late night, ladder row 1.9, §1.-301) — T20 PAID
The lag itself: both live targets now read their gap legs at (−1), production's `ib_hat`/`ih_hat` timing (`AU_RKB_GAP(-1)`; `AU_UC_H_GAP(-1)`, `AU_HD_GAP(-1)`, `AU_PH_GAP(-1)` beside row 2.3b's `a_ih_pnew` leg already at (−1)). A1.2's T20 line moves from PARTLY PAID to **PAID**; T2 (the FORM) is untouched and stays as row 1.4 left it. Measured: 133 of 145 legs, `eps_i`/IB's peak now at the certified quarter, one INSIDE gained and two lost on magnitude (attributed), TOTALGAP 109 → 110, both Check H ZIMIC wedges lower. The `eps_tot_perm` unemployment pair crossed its 0.993-ratio razor edge for the fourth time and was handled as row 0.7's class under the §1.-299-refined 3(b), which is the first time that refinement was exercised: it did what it was written to do.

### A1.10 (added 2026-09-04, ladder row 2.4c, §1.-302) — cg_k PAID, T14's remainder is the credit chain
Row 2.4c ports the last non-credit `uc_k` term A1.6 filed: `AU_CG_K = au_rho_cg·AU_CG_K(-1) + (1-au_rho_cg)·(AU_RP_K - AU_RP_K(-1))`, residual-free, entering `AU_RKB_GAP` at the LR gain `-(1-delta_k) = -0.9866` via the derived `au_rkb_cgk = (1-ar)·(1-delta_k) = 0.6700` (P67D doctrine, `ar` re-estimated jointly to 0.3209 on the OLS fixed point). **T14's line 538 status moves from "OPEN, SCOPED" to PAID in full**: every non-credit term of production's `uc_k` (`100·delta_k`, `rp_k`, `cg_k`, `alpha_CIT·tau_CIT_gap`) is now carried at production's long-run gains, and the ONLY disclosed remainder is the credit-spread chain (`wacc`/`i_LB_firms`/`i_BBB`), which is a CLOSED ruling (R-B3) and was never proposed for porting. 133 of 145 legs moved; three entered INSIDE on the same host (`eps_pibar_au/gdp_pct`, `eps_pibar_au/imports_pct`, `eps_s/gdp_pct`, all via `AU_IB_NM`'s damped/deepened overshoot), none left. **The P4a lesson generalises beyond this row**: `cg_k` is a smoothed FIRST DIFFERENCE with zero long-run gain, and predicting its effect with a level-term sign argument was exactly backwards — fed into a gap with its own re-estimated AR, a difference term's derivative feedback steepens BOTH turning points rather than damping one, so a biphasic leg's WRONG lobe can grow faster than its RIGHT one even as the right lobe converges on the certificate (`eps_s/IB`'s sign-correct lobe rose from 46 % to 98.4 % of cert while its late lobe grew 2.5×). The next stage that ports a smoothed-difference term should predict PHASE, not envelope. INSIDE 15 → 18, TOTALGAP 110 → 107, coverage 157/0 — UNADJUDICATED CLOSED (the ladder's row-count criterion, first opened at row 2.6).

### A1.11 (added 2026-09-04, ladder row 4b-M8, §1.-303) — the dwelling regressor's PF drift is R9's
Row 4b-M8: the `AU_IH` gap-drift at 0.173 of the wall is 99.07 % one term — `−au_ih_pnew·(AU_P_IH_L(-1)−AU_P_C_L(-1))/100`, drifting at exactly `−au_ih_pnew·(AU_PI_IH − AU_PI_C)/100 = −4.82e-4`/q — and that differential (+0.2776 %/q, sustained) is the `AU_PQ_NM` own-rate excess R9 owns arriving through the dwelling deflator's ECM anchor (`AU_P_IH_STAR_L` 96.26 % on `AU_P_QNM_L`; `AU_P_C_L` unanchored since §1.-268), so the term is measured, disclosed, and left to R9 with a 5.783× margin. Seven controls PASS, `mod_sha1` unchanged — no model change was made. Disclosed and not corrected: the classifier is drift-based and blind to the `pnew` leg's accumulating LEVEL offset (−0.0198 → −0.1631 log points by Q372), which the 5.783× margin does not bound.

### A1.12 (added 2026-09-04, ladder row 4b-M9, §1.-304) — the PF no-shock inflation excess is one constant, the carried wage residual
Row 4b-M9 (probe `pf_hosts_loo_probe.m`, leave-one-out over the eleven `res_carry = 'hosts'` constants, 7/7 controls, `mod_sha1` unchanged): the PF no-shock inflation excess is not a diffuse property of "carried residuals as a set" — it is one constant, `res_AU_W` (+1.8339e-3 lp/q, the smallest-but-one), worth 70.6 % of it, partly masked until now by `res_AU_PQ_NM`'s −64.4 % offset inside the ULC/price chain (§1.-292's "nominal pair 7.7 %" was the NET of those two); `NONE-11` removes 87.1 %; the decomposition is additive to 0.55 pp, so R9's `res_carry` question is now a linear budget rather than a search (`hosts_real` 6 %, `res_AU_W` alone 71 %, `none` 87 %). The dwelling target's drift (A1.11 / 4b-M8) is confirmed inherited from it: `AU_IH`'s gap-drift is monotone in the row's CPI across all 14 rows. Two predictions MISSED and are the stage's findings (P4: the largest single is nominal, not real-side; P5: the system is linear, not non-additive). Nothing is ruled: R9 stays OPEN, the `'hosts'` default stands.

### A1.13 (added 2026-09-04, ladder row 2.7 PARKED IN-PROGRESS, §1.-305) — T19's instrument is built and verified; the size is unmeasured; the stop found a reproducibility floor
Row 2.7's probe (`t19_prod_loop_probe.m`) cuts ONLY the housing content of `AU_PROD_TR`'s capital argument on a run-time clone (the cut exact to 1e-11, the right channel and only it, verified at run 3) — but three runs stopped on the probe's own controls and the last stop was not the probe's: two compiles of the byte-identical `consumption_joint.mod`, same baseline and options, simulate paths that diverge from ~4e-10 at Q1 to 0.4603 (100·log) on `AU_E_L` at Q200 (1e-4 relative within four quarters). The parity instrument therefore has a compile-to-compile reproducibility floor, largest on the FX/commodity LEVELS (D3's anchorless nominal level is the named candidate mechanism [inferred]); phase-unbound legs read at Q200 sit inside it, early-quarter legs at ~1e-4. Whether that becomes a caveat, a `diff_legs` tolerance or a wall on phase-unbound legs is a scoring-rule change and is REFERRED (row 0.7's class), not attached to R9 and not a new row. T19's A1.2 status line stays OPEN: the loop's size will be read within one compile (A2 §2's redesign, next session), on the certified arms B/C above the battery's `NEGL` floor, at a horizon `QSTAR` derived from the measured noise curve — a short-horizon share or nothing.

**A1.13 RETRACTION (same day, evening):** the 'compile-to-compile reproducibility floor' was a tolerance-reset artefact — a bare `dynare()` resets `options_` to 1e-5/1e-5/50 and the clone simulations ran there against the shipped model's 1e-9/1e-12/200; with the canonical triple re-asserted on both sides two compiles are BIT-IDENTICAL (I-A 0.000e+00), the null edit is float (3.9e-13) and a 2× tolerance jitter moves `AU_E_L` by 2.0e-5 at Q200. The parity instrument is reproducible; the referral is withdrawn; the lesson is procedural (re-assert the solver triple after every compile in a probe). See §1.-305's retraction.

### A1.14 (added 2026-09-04, ladder row 3.1 REVERTED, §1.-306) — the 10y on the certificate, and the FX wall with it
Row 3.1 ported production's 14-term `AU_PV_I` literal bit-equal and re-pointed `AU_I10Y_GAP` to it: the 10y lands ON the certificate (+0.2058 pp @Q2 vs production's +0.2080, INSIDE both class bands) and IB's monetary leg moves from 1.666× to 0.916× of certified — the model side is clean on every wall (`L31B`/`L31C`, TOTALGAP 105 / INSIDE 20, PF every host OWN, Check H clean) — but every `AU_PV_I` regressor sits at (−1), so `AU_I10Y_GAP(Q1) = 0` exactly, and `− au_s_uip*AU_I10Y_GAP` is the twin's ONLY impact FX channel: `fx_ok` goes FALSE in R0 (clause 1) and `eps_g/real_exchange_rate_pct` takes its FIRST NEW `t1b_sign_ok` 1 → 0 inversion since the §1.-299 refinement (clause 3(b)) as the RER hump re-shapes around the lost Q1 term. REVERTED, restore `L31R` bit-identical to BEFORE_3_1. **The consequence is structural, not a coefficient fix: rows 3.1 and 3.2 must land as ONE JOINT stage** (the row 2.1 precedent, §1.-285/-289; the mirror image of row 1.3's §1.-280(3)), and production's own `pv_i_uip` has only a foreign contemporaneous term, so its own `s_gap(Q1)` on a domestic shock is [inferred] ≈ 0 — row 3.2 will restore the Q2-onward hump, not an impact appreciation, so **RULING R10 is filed**: whether `fx_ok`'s Q1 leg (`monetary_irf.m:345`) is satisfied by an analytic zero or needs a tolerance is a wall question for the principal, not a modelling choice. The **P5 lesson**, stated for the driver going forward: a prediction about a WALL must be derived from the same arithmetic as the predictions about the legs, never asserted beside them as an assumption — composing `financial.mod:437`'s impact channel with the new law's all-lagged form would have shown the kill before the battery ran, and the spec would then have pre-registered 3.1+3.2 jointly from the start.

### A1.15 (added 2026-09-04, ladder row 2.7 LANDED by disclosure, §1.-307) — T19 measured: three tenths of one percent
Row 2.7's within-clone redesign (A2 §2), run 6, PASSES every control (including a re-specified C10) with every measurement row identical to run 5: cutting only the housing content of `AU_PROD_TR`'s capital argument moves the twin's floor-passing scored legs by at most 0.3042 % of their peaks under the permanent `eps_pop_bar` arm and 0.2701 % under `eps_i`, with zero verdict-moves and zero argmax moves — the mechanism is long-run neutral (`au_w_prod_tr = 1`, `au_pq_ulc = 1`) and what survives is only the transition wedge between `au_ecm_pac_pq 0.2577` and `au_ecm_pac_w 0.055`. The WIDE (whole-capital) upper bound is 30–50× larger and, by the spec's own rule 4, decides nothing. T19's line moves OPEN → MEASURED (≤ 0.31 %); the object substitution stays closed under §1.-200(5) and no equation moves.


### A1.16 (added 2026-09-04, ladder row 0.7 LANDED CONFINED, §1.-308) — the knife-edge label; R11
Row 0.7's print-only instrument (`KNIFE = 0.95`, the §1.-299-refined clause 3(b) number) lands CONFINED: the label prints beside the verdict and pins 9 FRAGILE pairs INFORMATIONALLY (2 ACTIVE — `eps_g/unemployment_{rate,gap}_pp`, ratio 0.977521 — 7 DORMANT crossing history), and the confinement is TESTED, not asserted (`check_equivalence.py:281`'s C9 requires BOTH the crossing note and `S4: TOTALGAP ROSE 1 -> 2` to fire together on a synthetic pair; the coder's first pass failed C8/C9 until a second synthetic leg fixed it). Every P1–P8 prediction HIT: triple/sha1/CSVs/token line byte-identical, TOTALGAP 107 / INSIDE 18 untouched, report gains exactly +24 lines, Check Z FAIL(43) unchanged. Clause 3 is VACUOUS by byte-identity — the R8 block is IN FORCE and does not empty. **The stronger form the row's own name invites — waiving the re-pin obligation for a FRAGILE-pinned crossing — is a scoring-rule change the row's own prereg (§1.-297's A1.5) forbids it from making, and is REFERRED as new ruling R11**: may a FRAGILE-pinned lobe-order crossing be exempted from re-pinning TOTALGAP/INSIDE? Today it may not — granting it either changes rule P51 or breaks the ratchet's reproducibility from the CSV. Nothing shipped changes what a crossing means; only what gets printed beside it.

### A1.17 (added 2026-09-04, ladder rows 4a-B1/B4/B5 LANDED, §1.-309) — T11 measured; Check MJ; WALL 5b split; row 4a-B4b named here
Three MATLAB-free instruments land with no model change. **B1 measures T11's live-vs-literal object**: production's `ih` PAC gain is PROMOTED +37.4804 % live vs the frozen satellite literal (`b0_ih` 0.5397 vs 0.2974; `ib_nm`/`n_nm` identical, 0.0 % wedge), and the twin's minted `h(X_hat)` already carries the LIVE discount in the shipped dwelling block (`au_ecm_pac_ih = 0.5397`) — so **row 4a-B2 (S11) would be a no-op against the shipped model**, and what it would actually move is only the mint comparator unit (`housing_inv_design2`, satellite b0), i.e. WALL 5b's own comparator. **B4 builds Check MJ** (Check J's zero-loaded pattern one level down, over the twin's eleven minted `h_pac_*` vectors, wired into `run_guard_sweep.sh`): first run FAILs four states, all four adjudicated **EXPECTED** — `AU_I_GAP_LAG` (dead-by-construction second lag, mirrors production's own `a2_i = 0`), `AU_TAU_PAYG_GAP` and `AU_YH_RATIO` (loaded only in consumption `component4`/`component5`, outside MJ's `component[12]` scope — a scope gap, not an estimation gap), `AU_HD_GAP` (a diagonal-companion AR(1) member, `dwelling.mod:331-336`, distinct from production's TARGET-law `a_ih_hd`). `AU_G_GAP` is correctly not reported (UNCLASSED, a production scope question). The C1–C4 threshold errors in the spec are corrected BY DERIVATION and recorded as an addendum, never a silent reword: C3's `|dh| > 1e-4` fails for `n_nm` on a 98.2 % cancellation in `dh/dβ`, corrected to `> 1e-5` for all three hosts; C1/C2's rounded spec values (0.239276, 0.0761) reproduce the exact hand-computed 0.2392642192/0.0758939284; C4's "144 loop legs vs 145 csv rows" is BY DESIGN (`equivalence_battery.m:267` appends a NULL PORT row without incrementing the loop counter). **B5 splits WALL 5b**: bit-level reproduction is true 6 of 6, but production's LIVE REGIME=0 expectation term is reproduced in only 3 of 6 (`c`/`pQ_nm`/`ib_m` LIVE; `ib_nm`/`ih`/`n_nm` DORMANT) — E6-a (the split file) is built; rewriting the SEALED `pilot_gate_report.txt` claim itself (E6-b) is gated on new ruling **R12** (a sealed frozen-parity record drift-or-refreze question, §1.-68). **Follow-on instrument row `4a-B4b`** is filed here (Check O S1: a new row id named in the SYNTHESIS from §7 on) to widen Check MJ's scope to `_component[0-9]+` (catching the two consumption states MJ's narrower scope currently misses) and to fix `dwelling.mod:315-316`'s "AU_HD_GAP … they predict" prose, which is false for `AU_HD_GAP` (0.0 in both components measured) — a prose-only correction, no model change proposed by either half.

### A1.18 (added 2026-09-04, ladder row 4b-M4 RULED-by-default, §1.-310) — T12 measured; the §7 GN-stripped sentence superseded; row 4a-B7 named here
The twin's PF/backward level wedge is NOT mainly the stripped growth-neutrality term. Per host κ = TARGET − log X reads +0.176 / +0.205 / −1.630 / −0.283 / −0.178 / −1.522 % (the price host −1.522 %, not the audit's −1.14 %, on a target drift now 1.5734e-2/q); it splits exactly into a β<1 term and an AR-lag term whose magnitude exceeds κ itself on five of six hosts. That AR-lag term is the m=1 MCE recursion's omission of the host's own lags — a CLOSED item. Restoring GN at its backward coefficient moves the aggregate wedge 3.993 → at least 4.287 %, i.e. the wrong way; and the six GN terms are not separable — removed together, five of six hosts move by 0.68× to 25× the sum of their single-equation closed forms, the gap largest where the host's own effect is smallest. **T12 status: OPEN → MEASURED/RULED (§1.-310).** §7's T12 row (`build_joint_mce.m:132-139` sentence, "nothing measures it") and the driver's §7 "decide (a)/(b)/(c)" instruction are `[superseded]` by this addendum — the default (keep GN native + publish the wedge, option (c)) is the one this ladder measured and ruled, not built; §7 itself is not edited. **New instrument ledger row `4a-B7`** is filed and named here (Check O S1): `consumption_joint_mce.mod` is a generated file with two producers — the PF battery/`pf_exhibit_setup` builds it with R-B3(a) OFF (the PF-of-record fin-OFF form) while `rb3a_probe` builds it OFF then ON and leaves Form A (the 40-q forward EH average) on disk, which is the committed HEAD copy; the probe's working model in every run is the PF-of-record form, not the committed leftover — status OPEN, no battery.

### A1.19 (added 2026-09-04 night, five PROVISIONAL RULINGS adopted §1.-312..-316 under the principal's no-pause instruction; row 1.8 lands as DISCLOSURE)
Five §8 rulings referred to the principal are adopted PROVISIONAL by the ladder itself, under `NEXT_SESSION_PROMPT_AUTONOMOUS_PHASES_3_6.md` §B: an analyst memo per ruling (`research/model_build/dd_twin_port/ecb_ladder_2026-09-02/RULING_MEMOS_R3_R7_R9_R11_R12.md`), a fresh-context verifier read (c), and adoption. **R3-P (§1.-312):** `beta_ct` stays a MEASURED OMISSION (Check X `S4:beta_ct` re-adjudicated EXPECTED); renormalisation DECLINED — same aggregate move §1.-246 already measured as a kill; row 1.8 unblocks as DISCLOSURE only. **R7-P (§1.-313):** MOOT as a supersession question, discharged by one annex line in `workflow_sep2.md` §1; this SYNTHESIS §7 stays the ladder's acceptance and row-id namespace. **R9-P (§1.-314):** PF exhibits publish as DIFFERENCES against a disclosed baseline and gate no build; level/level-decomposition exhibits stay BLOCKED — a named row-5.2 acceptance line, not a caveat (verifier STOP → REWRITE-1 struck a self-contradicting disjunct). **R11-P (§1.-315):** NO WAIVER — a FRAGILE-pinned crossing still re-pins TOTALGAP/INSIDE with its reason; row 0.7 CONFINED is final. **R12-P (§1.-316):** the sealed WALL 5b line is LEFT; `wall5b_claim_split.txt` is the record; E6-b is named in R6-P's re-freeze scope (verifier STOP → REWRITE-1 corrected the manifest-prose citation to §1.-249; R6-P (row 23) entered as R12-P's dependant, its scope to name the pf_phase0/pf_phase2 S2 drift and the rb3a S3 token, not only E6-b). **NO NEW ROW ID is created by this addendum** (Check O S1 unaffected) — the ladder's next stage is row 1.8's DISCLOSURE edits, closing on the L33A battery.

### A1.20 (2026-09-05, `L33A`, §1.-317): rows 4a-B4b and 4a-B7 LANDED, row 1.8 closed by DISCLOSURE
A1.20 (2026-09-05, `L33A`, §1.-317): rows **4a-B4b** and **4a-B7** LANDED and row **1.8** closed by DISCLOSURE on one instrument battery — Check MJ now reads all five consumption components (findings 4 → 2, pin 99 → 123), `consumption_joint_mce.mod` has one producer and a derived-form guard (Check MF) rather than a stamp that would have broken rb3a's K0, and Check X's `S4:beta_ct` is adjudicated; **no new row id is filed by this stage.**

### A1.21 (2026-09-05, M1 measured §1.-318; R10-P adopted §1.-319) — the Q1 price puzzle measured; fx_ok's Q1 leg relaxed; row 4a-B8 named here
M1 measured the twin's Q1 CPI response net of the exchange rate at `a = +4.17e-03 %/q` (`g = +0.0584`) and production's own `s_gap(Q1)` on `eps_i` at `+3.735e-05 %` — the twin carries a small Q1 price puzzle that predates Phase 3, and production's positive Q1 dust falsifies the twin's strict `fx_ok` Q1 leg against the reference model (ruling R10). R10-P (§1.-319) relaxes the twin's `fx_ok` wall's Q1 leg ONLY, to production's own window form (`min`/`mean`/trough ≤ `FX_WIN`), keeps Q2–Q12 per-quarter strictness as a wall, and leaves `twin_s_peak < 0` (production's own 886c6c37 predicate, the one that actually caught the historical §1.-33 depreciation) load-bearing and untouched — the JOINT 3.1+3.2 build unblocks. **Row `4a-B8`** (port production's `fx_phase_ok` |hump|/|trough| ratchet, which the twin carries none of, to `monetary_irf.m`/`pf_monetary_irf.m`) is NAMED here (Check O S1) — filed, not ruled.

### A1.22 (2026-09-05, M2 measured; R13-P adopted §1.-320) — the R8 leg's certified channel is alpha_s_rlong, not alpha_s_uip·pv_i_uip; the block stays in force at the JOINT stage and empties at row 3.3
M2 measured production's own `s_gap(Q16)` decomposition on `eps_pibar_au` to the certificate digit (`+9.185722e-03`, identity residual `8.7e-18`): `alpha_s_rlong` carries `76.7 %`+`24.0 %` of it via the lagged accumulation, while `alpha_s_uip·pv_i_uip` carries `-0.1 %`, wrong-signed. §1.-288's and `equivalence_pin.txt:464`'s naming of `alpha_s_uip·pv_i_uip` as the R8 leg's carrier is therefore `[superseded]`. **R13** (adopted R13-P, §1.-320): the R8 block stays IN FORCE through the JOINT 3.1+3.2 stage (its acceptance test is already row 1.3's five sign-licensed legs, not this one) and EMPTIES at row **3.3**, where `alpha_s_rlong` + `s_bar` land — row 3.3's acceptance test becomes sign AND magnitude, with the band pre-stated in its own prereg before the battery. Option (c) (require the joint stage's Q16 value to move TOWARD the certificate) is REJECTED as a post-hoc, tune-toward, physics-backwards clause. Row `4a-B8` was NAMED at A1.21 (Check O S1); **`R13` is NAMED here** (Check O S1).

### A1.23 (2026-09-05, `L34A` → `L34R`, §1.-321): the joint Phase-3 stage was built clean and REVERTED on clause 3 as written
A1.23 (2026-09-05, `L34A` → `L34R`, §1.-321): the joint Phase-3 stage was built clean and **REVERTED on clause 3 as written**. **T10 and T1 are MEASURED-PAYABLE, NOT PAID** — the twin's term structure reproduced production's 10y to 0.2 % of certified (+0.2058 vs +0.2062) and `au_s_pi`'s ×100 class bridge measured 1.00, but no model change survives, so both stay OPEN and Check BR's `au_s_pi` row stays OPEN by design. The kill is `eps_g/exports_pct` — an argmax AWAY flip on a sign-licensed row-1.3 leg at lobe ratio 0.6645, outside the §1.-299 refinement's FRAGILE path, which the adjudication wrongly exempted. The R8 block **stays at one member** on §1.-320 with its admission-rationale lapse recorded; row 3.3's acceptance test becomes sign **and** magnitude. New ids named here: ruling candidate **R14** (three halves, the principal's) and measurement row **M3** (the `eps_g` exports/RER decomposition, twin and production), plus row **4a-B8** (the twin's missing `fx_phase` ratchet, filed at spec time). Recommended next: **ONE stage 3.1 + 3.2 + 3.3 + Part D**, conditional on M3.

### A1.24 (2026-09-05, M3 MEASURED, §1.-322):
M3 decomposed the certified `eps_g/exports_pct` leg term by term on both sides. Production's Q19 level −0.057784 % is owned by the FX pair — `b3_x*s_gap` 54.8 % and the `gamma_x` competitiveness level 30.4 % — with the `xdd` crowd-out block third and same-signed at −14.9 %; the twin's +0.004232 % is owned by `xdd_g` at 108.5 % with both FX routes at −8.3 %. The two are not different equations: C7 puts every shared coefficient equal to 1e-9 and PART (e) puts both long-run FX gains at 0.6595 % of exports per +1 % sustained `AU_S_GAP`. The twin's defect is the RER path — `AU_S_GAP` +0.0094 % (depreciation) against a certificate of −0.1276 %, because on this shock production's FX flow is 60 % `rlong` (a leg the twin does not have, row 3.3), 26 % `uip` (present only as a wrong-signed 10-y substitute, rows 3.1/3.2) and 16 % `pi` (present). Both `s_bar` objects are exactly zero on `eps_g`, so the competitiveness anchor is not the explanation here. Closing the leg needs a sustained RER of about −0.094 % over Q10–Q19, which the certified path itself over-delivers, so the ordering question is phase, not capacity. **Row 3.5 — the `ln_x_eq` competitiveness-level closure (`AU_X_O` to read the `AU_PCM_AUD_L − AU_PQ_NM_CYC` level in place of `gamma_x_w*AU_S_GAP`)** — is named here and deferred: PART (c) measures its present contribution as away from the certificate, and it re-points only once the RER path is right.

### A1.25 (2026-09-05, `L35B` → `L35R`, §1.-324): the joint stage 3.1+3.2+3.3+1.3 was built clean, measured, and REVERTED on clause 3; Phase 3 PARKED
A1.25 (2026-09-05, `L35B` → `L35R`, §1.-324): the joint stage 3.1+3.2+3.3+1.3 was built clean, measured, and **REVERTED on clause 3 as written**, and **Phase 3 is PARKED** on the three-consecutive-revert rule. The stage **paid its own acceptance test**: the R8 leg reached **+1.2695 @Q16 against a certified +0.9186**, sign correct, `t1b_sign_ok` 0→1, carried by `alpha_s_rlong` in production's own share (twin 21.8 % vs production 24.0 %) — **R13-P's channel attribution is confirmed by its own pre-registered falsifier not firing**. It was killed by three legs it never named: `eps_pop_bar`/RER and `eps_ustar`/RER (two of row 1.3's five sign-licensed legs) and `eps_ustar/exports_pct`, each an argmax AWAY flip with an **INVERTED** label and `t1b_sign_ok` **changing 1→0** — the §1.-299 refinement's own kill trigger — at lobe ratios below the FRAGILE threshold. L34A's kill leg `eps_g/exports_pct` did **not** kill this time, at a measured lobe ratio of 0.9967, and its object is now named as an upstream pinned defect (the twin's `eps_g` policy-rate sign). New ids named here: row 3.6 (the eps_g policy-rate sign object), measurement row M4 (the eps_ustar/eps_pop_bar AU_S_GAP decomposition), and ruling candidates R16 (R8 membership after a carrier-removing revert) and R17 (the FX_Q1_POS_PIN's first re-pin on a lagged-10y battery, inside R10-P's scope) — both the principal's.

### A1.26 (2026-09-05, §1.-325): rows 4d and 4a-B2 closed by docs — ticket P1 filed; 4a-B2 recorded no-op. No new row id.

### A1.27 (2026-09-05, L36A, §1.-326):
"Row 4a-B8 landed as an instrument only — **no new row id is filed by this stage** (Check O S1); the twin's two FX parity legs now carry production's phase ratchet at a twin-measured pin of zero, and the three residual exposures (Q61–200 on the R0 leg, perturbed draws, the lagged-10y re-measure) are disclosed, not closed."

### A1.28 (2026-09-06, §1.-327): row 4a-B3's pre-stage probe P4B3 MEASURED the twin's wage-curve omission as LIVE, not immaterial: 13 of pv_u_gap's 14 loadings are absent and the missing set is 80.7× the carried slack term at eps_i's Q3 argmax and 8.31× it at cpi_inflation_qtr_pp's certified Q5. Two corrections to §0 as filed, both measured: the omission's carrier is b_i_gap / b_pi_au_gap on two of five shocks (not b_yhat_nm), and it OFFSETS rather than reinforces on eps_ustar. Whether kappa_w's 34.32/λ calibration should be re-derived once the full literal is live is R15 (principal's) and is not taken here.

### A1.29 (2026-09-06, M4A, §1.-328):
Row M4 measured the object §1.-324 left unmeasured. The twin's L35B appreciation on both permanent supply shocks is the ported rlong leg, not an FX-block mis-specification: the leg's long-run gain onto the certified column is 8.889 on both sides, and its sign differs only because the bracket's CPI input does — the twin's `(AU_PI_C − au_pi_ss)` runs −0.075 at Q8 where production's `pi_c` is +0.00085. Removing the leg restores the certified sign at both certified quarters without any NFA term, which settles the competing hypothesis: production's NFA leg is the majority of *production's* certified depreciation (77 %/82 %) but is an order of magnitude too small to have caused the twin's flip. The second owner is row 1.3's ×100 on `au_s_pi`, fed by the same CPI weakness, which is why the joint 3.1+3.2+3.3+1.3 composition could not attribute its own kill. The consequence for Phase 3 is that the FX side has nothing left to re-specify and the prices side has not been measured. Rows M5, 3.3b and 3.7 are filed in the ledger as RECOMMENDED (M5 OPEN; 3.3b, 3.7 BLOCKED on the principal); no ruling is taken.

### A1.30 (2026-09-06, L36P, §1.-329):
Measured 2026-09-06 (row 4c-H1, L36P): the twin's Form-A 10y is **not** front-loaded to production's R2 pin — it lands at +0.4437 pp ann, **1.7005×** the pin's +0.2609, inside the pre-registered [+0.44,+0.50]. The derivation stated before the run holds: `au_i10y_i0 = 0.4854 ≈ (1/40)Σρ^h` at ρ=0.9576, so Form A can only move the impact through the Taylor reaction legs the perceived law excludes; the observed −8.6 % against fin-OFF's +0.4854 is larger than rb3a's −1.2 % on the MCE variant and is attributable to the now-backward real side, not to the 10y weights [inferred]. §7 4c:338-343's expectation for 4c-H3's exhibit changes accordingly: the hybrid's distance from R2 is a level/front-load difference, not a sign or existence failure.

### A1.31 (2026-09-06, M7A, §1.-330):
T12's line at `:133` is answered. Its claim that Dynare's native MCE **keeps** growth neutrality is confirmed by measurement (`cc = −0.0068778881`, `+pac/+mce/parameters.m:129-137`), and the native α transform is confirmed as `[ec−ar−1, ar]` with `A(1) = ec` exactly. Its implied **size** is corrected: on `AU_IH`, GN is **0.54 %** of the native-vs-hand wedge, the α transform **11.5 %**, and the **component decomposition 88 %** — the twin runs one recursion on the composite target in differences where native writes one `Z` per component, taking the stationary one in LEVELS at `A(1)A(β)`. The certificate half is exact: at `ar = 0` the native `dd` form on the composite is **bit-identical** to the shipped m=1 recursion (0.000e+00). Two caveats carried forward: the 88 % share needs `AU_IH_TARGET ≡ AU_IH_O + AU_IH_HAT` asserted, and the in-vivo wedge remains a LOWER BOUND (leg B refused; the live target carries no component decomposition). **P15** — production's REGIME=1 carries the same AR-in-α omission at `au_pac.mod:2125,2157,2205,2224,2235,2393` with no native machinery — is filed as a TICKET on the certified half.

### A1.32 (2026-09-06, L37C, §1.-331):
Row 4a-B3 LANDED on L37C: the twin's wage curve carries production's full pv_u_gap literal as AU_PV_U, with the retired one-loading substitute bit-preserved inside it. 132 legs moved, TOTALGAP 107→103, INSIDE 18→22 with zero leavers; the single argmax sign flip (eps_wdr/dwelling_investment_pct) is toward the certificate and clears a T1:LOBE-ORDER label. Two findings beyond the ladder: the PF no-shock price-host drift falls from 1.57e-2 to 6.65e-3 /q — the R9-P PF inflation excess is largely the wage curve's missing terms — and the twin's year-ended CPI response to +100bp deepens to −0.5143, outside the RBA comparator band, disclosed and not tuned. R15 remains the principal's.

### A1.33 (2026-09-06, M5A, §1.-332):
M5 measured why the twin's CPI falls where production's rises, and the answer moved the object off prices. Three findings survive the clause-4 scoping. (i) The fall is a cost-path event: value added owns 73–88 % of it at Q6 and the PAC target owns 148–164 % of the VA fall, while the short-run ULC leg pushes the other way — because the twin's unemployment gap has overshot to −0.31 pp by the trough quarter and its wage curve is doing exactly what a correctly-ported wage curve should do with a wrong input. (ii) Production's absent CPI-level ECM is not the fix and not neutral: installed on a counterfactual scratch it deepens the Q8 hole by 20 %, peaks at Q10 and deletes the twin's recovery, because the leg pulls toward a cost-based star that is below the CPI level in the twin and above it in production. A faithful leg on a defective upstream imports the defect with a gain. (iii) The stage's own instrument is the third finding: a comparator printed for nine runs without a PASS flag printed the wrong object, and only the reconstruction caught it. No new row id is required by the adjudication; two are recommended — 3.8 (labour-side, AU_U_GAP on permanent shocks; renumbered from a colliding "5.1" proposal, verifier-(b) addendum correction (2)) and M6 (re-pointed: split AU_PQ_TARGET's deviation into dv(AU_PQ_O) vs 0.01*dv(AU_PQ_HAT) first, then decompose AU_PQ_HAT — addendum correction (1)). Struck from the body: the claim that AU_PQ_O's deviation is identically zero — AU_PQ_O is the compiled joint model's nominal-ULC LEVEL term (`consumption_joint.mod:2264`, unit elasticity on log AU_W(-1) − AU_PROD_TR(-1)), not an inert AR; the split between it and the belief-gap term is UNMEASURED, not zero, though both candidate carriers remain labour-side so Outcome A stands on firmer ground.

### A1.34 (2026-09-06, L38C, §1.-333):
*2026-09-06 — the hybrid exhibit's late FX hump is not a phase property, and the pre-registered rule could not say so.* The four-run sweep at fixed shock and baseline shows the hump amplitude falling 0.0278 → 0.0015 → 0.0008 % as T goes 200 → 300 → 400, and the T=400 global max landing at an interior Q135 only because the boundary bump has shrunk below an ambient ripple worth 0.7 % of the trough. The clean experiment is the terminal-FORM change at fixed T=200: the ratio collapses 8.8× while the trough moves 1.2e-12 — the economics is invariant to the terminal condition, the hump is not. The rule returned UNDECIDED because TERMINAL-1 was written for a hump that *tracks* the last column at fixed amplitude and PHASE-2's stability test is degenerate when both ratios are ≈ 0. The correct response is to fix the instrument, not the pin: the fx_phase HY row stays unwritten, `fx_phase_ok(HY)` is forced true and disclosed, and the exhibit ships with one wall fewer than R0/PF until the principal rules. Separately, the exhibit did **not** reproduce L36P's numbers — L37C's `AU_PV_U`, live in the wage PAC, moved the price peak 4.1× — so what certifies that the new parity leg measures the probe's object is the *construction* (same build, `PE_MCE_* = 0`, H = 40 read, invariants 1/39/38/1), not the numbers.

### A1.35 (2026-09-06, 4b-M6, §1.-334):
The twin's MCE model ran production's backward VAR-belief PV of slack inside a forward-looking model; row 4b-M6 built production's REGIME=1 analogue for it, PF-only and default OFF, and the build was clean — C-BI, C-EQ and C-LIT all PASS, the two `/100` bridges visible and asserted. It never reached a second control. The first no-shock PF fixed-point solve refused at `pf_termpe.m:210`: the nominal host `AU_PQ_NM` tracked its target fine (gap-drift 0.035) but its ULC-level drift rose 7.6× and stopped being constant, four-window spread 0.851 against a 0.30 wall. The row's finding is not that the port is wrong but that it is **slow**: an anchor at ρ = 0.995 gives the priced deviation a 139-quarter half-life, and 400 quarters is 2.9 of them, so the object the PF solve needs — a settled asymptotic drift — does not exist inside the horizon. This is the `ANCHOR_DEFAULT` finding's second instance, on the same host, from a different equation. One sensitivity arm removed the anchor's initial condition as a candidate cause by making the failure worse and spreading it to two more hosts. Two further arms, run after the adjudication asked for them, put the mechanism beyond doubt: report-only ARM Y showed the terminal column innocent (`AU_PVU_MCE`(T−1) = +4.5e-05 against a priced deviation of +9.9e-03) and the culprit to be the twin baseline's PARKED unemployment gap — `AU_U_GAP` sits near −1 pp for the whole 400 quarters under the ruled `res_decay` = 1, the forward PV prices it at a gain of 0.8–1.6 where the backward VAR prices it at 0.0633, and `au_w_kappa`/100 = 2.9 turns that into +1.5 %/q of extra wage growth for a century of quarters. ARM W then showed the obvious escape closed: with the residual carry decaying at 0.9 the ON model's PF ramp does not converge at all. The measurement cost two probes and no battery.

### A1.36 (2026-09-06, M6A, §1.-335):
M5 could name the twin's CPI trough as TARGET-sourced but not say which term of the target carried it; the verifier struck the "AU_PQ_O is inert" claim as FALSE and left the split unquotable. M6 measured it on the shipped twin, one arm, no edit: at Q6 the raw level share of AU_PQ_O in AU_PQ_TARGET is 92.50 % on eps_ustar and 92.83 % on eps_pop_bar, 71.5 % as early as Q4 and 107–109 % by Q8 — OUTCOME U. The finding is stronger than the letter: the 7–8 % that AU_PQ_HAT does carry is itself 94–99 % AU_PIW_GAP over Q4–Q6, and AU_PQ_O's own movement is 157 % wage input against −57 % productivity with an exactly-zero residual, so BOTH parts of the target are the wage. The unemployment gap, which row 3.8 was scoped on, contributes 0.09 % through its own AU_PQ_HAT leg and 57.8–59.8 % through AU_PV_U inside the wage host — the same variable, a different route, through a 1/10 000 double bridge. The corrected AU_PV_U regex (M5's failed on a bridge outside the parentheses, and its companion silently dropped a /100, printing a coefficient 100× the effective loading) recovered all thirteen terms to an identity of 8.540e-10 against a derived floor of 2.045e-09, and the FX term of the wage curve came back at 0.0007 % — FX does not reach the CPI through wages. Two predictions missed and are disclosed: AU_PIW_GAP's ≥70 % share breaks at Q7/Q11/Q12 where dv(AU_PQ_HAT) is crossing zero at 1/1000 of its Q4 amplitude, and AU_U_GAP+AU_YHAT_NM reach 74–77 % rather than 80 % because AU_I_GAP carries a fifth of AU_PV_U. The row rules nothing: whether AU_PQ_O should exist at all is a design question and needs a ruling.

### A1.37 (2026-09-06, 3.8A, §1.-336):
Row 3.8 was scoped on a symptom: the twin's unemployment gap opens at +1.03 pp where the certificate opens at +0.08, and reverses to −0.31 by Q6 where the certificate is still positive. Two probes, one per side, measured the cause without touching a model file. Production nets the labour-supply trend against its own industry-share-weighted potential terms; the netting constant is 0.090006, so nine-tenths of a permanent supply shift never reaches production's measured gap. The twin has no netting at all and passes the trend whole. That single missing term is 11.110× and accounts for 95.05 % of the Q1 gap on the population shock; a ramp arrival profile explains 57.69 % of the same gap by a different route, and the two overlap rather than add. By Q6 the sign reversal is employment, not participation, so the object row 3.8 was scoped on is the right one. Two further findings came free. The population belief leg `AU_DPOP_BAR` is exactly zero at every quarter on both shocks, and a seam self-test that fires its residual shows the leg moving by exactly its compiled coefficient — the channel is unfed rather than broken, which is precisely what R20 must rule on. And the row's own signed arithmetic, once re-done from the two arms' printed paths, says a repair toward the certificate would RAISE the twin's wages by +0.17 pp at Q1 and lower them by −0.10 pp at Q6 — the CPI defect M5 and M6 chased does not get smaller when the labour block gets righter. The probe's own P8 line printed zeros because it read the twin's value as the certificate and dropped a loading; the arithmetic is in the adjudication, the instrument is filed for repair.

### A1.38 (2026-09-06, H4A, §1.-337):
Row 4c-H3 pre-registered a three-way rule to classify the hybrid exhibit's late FX hump and the rule returned UNDECIDED, leaving the HY pin row deferred and the hybrid one wall short of R0 and PF. Row 4c-H4 re-ran the sweep with two extra horizons and found the reason: there is not one object in that path but two. An excursion sits at the last column, and a stationary interior feature sits at Q135 with an amplitude of +0.000789 % that does not move with the horizon at all, reproducing at T = 250, 400 and 600 and agreeing to seven significant figures at the two horizons printed to that precision. The reported hump is whichever happens to be larger, and which one wins alternates: the last column takes it at T = 200 and again at T = 300, the interior feature at T = 250, 400 and 600. The last-column excursion is not decaying with the horizon, it is oscillating — which is precisely why the rule's TERMINAL-1 condition, which asks only where the hump is, could read it as evidence against the terminal reading. The amendment gives TERMINAL-1 an amplitude arm and PHASE-2 a hump floor, both using the pin's own ported tolerance of 0.02 rather than any number this row chose, and it classifies the same six runs as a terminal artefact — invariantly across a four-fold range of the floor, and while still returning all three verdicts on synthetic inputs. The interior feature is real; it is merely smaller than the object the pin can resolve. The row also exercised C-H8's byte-comparator in both directions, though not — as a first draft claimed and an independent read corrected — the regeneration path C-H8 actually guards, whose structural negative remains unexecuted. Its own instrument failed first: run 1 scored four exact-to-the-digit reproductions as failures because its comparison wall was typed finer than the source report's six-decimal print — the same defect that aborted two batteries at row 4a-B3, in a different file.

The row was STOPPED by its independent read on three narrative defects and is filed with them corrected: the "jumps and stays" crossing story, refuted by the row's own T=300 run; a seven-significant-figure claim that only two of three horizons supported; and an over-claim that C-H8 had gained a negative arm. The same read also found the row's discrimination control too weak — its three synthetics classified identically under both rules, proving the amended rule could still say three things but never that either new clause changed an answer — and named the missing case. It was added, the probe re-run, and the control is now stronger than when the row was first filed. No measured number moved.

### A1.39 (2026-09-07, 3.8B, §1.-340):
The principal adopted R20 at option (b) — port production's industry-share-weighted trend-netting into the twin's unemployment-gap basing — and specifying it falsified its own premise. Production's three netting terms are one half of a cancelling pair, and row 3.8A's own report had printed both halves side by side: the agriculture leaf's own-value-added term cancels its netting term exactly at every quarter, mining and non-market cancel to three digits, and production's whole employment-composite response to a permanent population trend settles at −4.5e-04 rather than at nine per cent of the trend. What removes a trend from production's unemployment gap is the leaves' own output response; the netting is only what stops that response being double-counted. Ported alone the netting therefore moves the twin's leg away from its certificate, by +0.090 pp on a +0.957 pp gap. Worse for the repair as scoped, there is no constant to port at all: production's retention is biphasic and shock-specific, +7.35 / −27.63 / +4.52 per cent on the population shock against +7.28 / +32.42 / −23.01 on the participation shock at quarters 1, 4 and 200 — agreeing only at Q1 and opposite-signed at Q4. And no parameter could have moved the twin's first quarter in any case, because its employment host reads a lagged target and its Q1 target forcing is identically zero. The defect row 3.8 measured is real and slightly larger than it was filed as — production retains about seven per cent at Q1, not nine, so the twin's excess is nearer fourteen-fold than eleven — but the mechanism was mis-attributed and the repair that attribution implied would have made the leg worse. The two repairs that exist are a disclosed calibrated trend leg, refusable because the two certified shocks demand different loadings, and production's own architecture, which is faithful and large. Both are filed as R22. The row cost no code, no battery and no MATLAB: the analyst was offered the refusal in its brief and took it.

### A1.40 (2026-09-07, L41A, §1.-341):
Row 4c-H3 left the hybrid exhibit one wall short of R0 and PF because its terminal rule could not decide what the late FX hump was; row 4c-H4 found why — the hump is a max over two unrelated objects — and the principal adopted the amendment plus separate reporting as R19(b′). This row implements it. The rule now reads its floor from the pin file rather than carrying a second copy of the number, asserts that read against the pin's own R0 row, classifies the four-run sweep as a terminal artefact with every inequality printed, and writes the HY row of fx_phase_pin.txt from the run's own measurement, so the hybrid finally gates on the same phase ratchet as the other two regimes. The honest part of the result is the half that is not finished. The instruction was to report the terminal excursion and the interior feature as two objects; what the code reports is two windows, cut at T−2 to agree with the rule, and the terminal excursion is wider than three quarters. So at three of the four horizons the column labelled "interior feature" is the terminal excursion's own shoulder — 91 to 97 per cent of the number three columns to its left — and the stationary Q135 object the whole amendment was written about appears exactly once, at T = 400, where the terminal object happens to have shrunk below it. The row's own prereg names this: it said that if the interior feature were absent at T = 200 the split would be mis-cut, and it is absent. Nothing in the classification depends on the split, which is reporting-only, and nothing in the verdict changes; what changes is that a header sentence claiming a classification can never again turn on which object is larger is not yet true on disk. The fix is one column and one renaming, and it must not be a cut chosen from the excursion's decay, because in a row whose subject is a threshold, choosing a number is the offence.

### A1.41 (2026-09-07, L42A, §1.-342):
Row 4c-H5 landed the amended terminal rule and then said, on its own pre-registered test, that half of what the ruling asked for was not delivered: the report split the hump at a window boundary rather than between its two objects, so the column labelled "interior feature" was mostly the terminal excursion's own shoulder and the stationary object appeared at one horizon in four. This row fixed it with three edits and no model change. The middle column now says what it is, a window maximum. A new column reports the second object at one fixed quarter on every horizon, and the quarter is derived from the longest run's interior maximum rather than typed, because in a row whose subject is a threshold, choosing a number is the offence. The fix paid for itself immediately: the stationary object reads +0.000811, +0.000789, +0.000789 and +0.000792 per cent across the four runs, so it is present at every horizon and stable to about three per cent — and the claim that it is stationary, which until now had to be inferred by reading four rows against each other, is a single line of one table. The classification did not move, the pin held at its second run, which is the first real test a freshly written ratchet can be given, and nothing else in the exhibit changed.


### A1.42 (2026-09-07, ROW 1 rulings sweep, §1.-343) — the session's one paragraph:
Eleven rulings were blocking every remaining row, so they were taken in one row with no battery and
no model change; the dispositions and their reversal paths live in `research/model_build/dd_twin_port/lean/ROW_rulings.md`
and are not restated here or in the register. **R14(iii) was REFUSED** — the one departure from the
session prompt's recommendations — because it would have exempted precisely the leg class that reverted
L34A, and weakening a kill clause so a parked stage can pass is clause 4's forbidden move one level up.
The row's most valuable output was a withdrawal: its first disposition of **R18** granted the two RER
legs a "conditional carry" while also holding them sign-licensed, and the verifier read showed those
contradict — with the R8 block empty and §1.-299 not reaching legs whose `t1b_sign_ok` was 1, an AWAY
flip is a plain clause-3 revert and no sentence exempts it, so the carry was an exemption class being
invented. **R18(a) is therefore refused** (the only mechanism is an R8-block entry, whose "under 5 % of
certified in every state" rationale is unmeasured for these legs) and **R18(b) stands** with its
`equivalence_ledger.txt:64` note correction OWED rather than done. **Phase 3 accordingly stays PARKED**,
and `3.3b` becomes a MEASUREMENT row — the ladder runs on `5.1`, `4b-M1` and `3.8C` meanwhile. **New row id: `3.8C`** — R22(β), production's employment
architecture (`log(AU_N) = AU_NSTAR_L + AU_N_LEVEL` as a definition with the PAC host moved onto
`AU_N_LEVEL`), the only repair that makes the industry-share netting emerge rather than be typed;
R22(a) is the interim standing until it lands. Two corrections to the state of record, both of which
would otherwise read as regressions next session: **Check W's FAIL is expected by design** until row
5.4's versioned re-freeze (11 of 11 sealed files drifted since §1.-262, both S3 tokens changed), and
**row `5.1` was already open and unblocked at §1.-333** — it is not gated by Phase 3. `5.1` then landed in half (§1.-345): its cost-push
comparator is built, but the term-premium shock is **measured structurally inert** (`res_AU_TP` moves
one endogenous, itself — no equation reads `AU_TP_GAP`), so §7.6(1)'s "both are constructible" is false
for it, and the missing `+ tp` term sits in the very equation row 3.1 rebuilds. **Two more new row ids:
`5.5`** (the term-premium port, blocked on 3.1) **and `5.6`** (extend the monetary-only PF/HY exhibits
to the shock set — what "× three regimes" actually costs); row 5.2 is re-pointed onto 5.6. Finally, on the principal's instruction to implement the recommendations left with them, **R14(iii) and R18 are CONFIRMED REFUSED and R18 CLOSES** (§1.-346): R18(b)'s owed correction is executed in place — `equivalence_ledger.txt:64`'s trailing `SIGN NOT LICENSED.` is withdrawn as false, quoted not deleted. One more new row id, **`M10`** — the R18 *mechanism* question (upstream prices, or the FX port?), which no ordering can decide and which needs a measurement at row 3.3. Row **`5.6`** then landed in part (§1.-347): the PF exhibit is generalised off `eps_i` and reproduces the walled one to 4.5e-05, but its **`level`/`decay` arms are NOT deliverable** — `eps_ustar` arms A and B come out byte-identical, so they answer a Q1 blip rather than the certified shock — and the HY half was not attempted. **Two more row ids: `5.6b`** (the HY exhibit) **and `5.6c`** (shape-aware PF injection, two edits); row 5.2 now waits on those, not on 5.6. **`5.6c` then landed** (§1.-348): `pf_solve_twin`'s injection is shape-aware, the level/decay collapse is repaired (C2 now 1.135e+00 where it was exactly 0), and the repair is provably inert across ~50 call sites. The permanent arms converge — **but that is all it says**: `PE_{T+1}` is pinned to PESTAR, an expectation and never a level, so whether the no-shock terminal distorts a permanent arm inside the window is a separate open question, **row `5.6d`**. ⚠ And 2 of 11 legs on a permanent arm peak at Q200, the window boundary — row 5.2 may not quote a boundary as an extremum. **`5.6b` completes the set** (§1.-349): the HYBRID exhibit now runs the class shocks too, so §7.6(1)'s three regimes exist and **5.2 waits only on `5.6d`**. §1.-348's `a.shape` survives the ramp path (measured, not assumed). ⚠ `eps_c` refuses on the HY ramp path, but PF solved it by a different path entirely, so the contrast cannot attribute — **row `5.6e`** isolates regime from solver path. **`5.6d` closes the sequence** (§1.-350): the T-vs-2T window contamination is **confined to the tail** (inner window Q1–160 max 1.326e-05), so **row 5.2 may quote inner-window numbers** — but its causal half is NOT answered, because the discriminating control's own premise proved false (`eps_i` is not settled by T). ⭐⭐ And `pf_termpe.m:21-27`'s prose — the sentence that motivated both §1.-348 and 5.6d — is **false against the compiled model**: half-lives `[0.871, 5.722] q`, not '4 to 14', over-stating a terminal error's reach 17.5×. **Row `5.6f`.** **`5.2` then LANDED** (§1.-351): §7.6(2)'s D-style table exists — 16 certified legs (from `shock_legs.m`) × 12 arms × 3 regimes, bands as warnings, R0 validated 35/35 against the standing block. ⛔ Its cause column was wrong twice: citing a twin-vs-CERTIFICATE column for a twin-vs-REFERENCE-MODELS question, then replacing that with an INHERITED test that **had no side check** — 7 cells were production outside the *other* side or sign and are now **OPPOSED**, twin-own of the worst kind. Final split **33 / 7 / 24**, and **row 5.3 consumes it**. **`5.3` then LANDED** (§1.-352): the 64 cells are 28 objects, and only **3 of 12 inherited ones map EXACT to a numbered production ticket** — 7 are CANDIDATE, 2 have no P-entry at all, so §7.6(3)'s "file a production ticket" presumes a ticket that for 9 of 12 does not exist. One object (`eps_s/unemployment_rate_pp`) is INHERITED in one regime and OPPOSED in another, so **the inherited/own split is not regime-invariant**. **`5.4` is now actionable**, its only precondition being R6's versioned Check W re-freeze, already ruled for execution there. **`5.4` LANDED and PHASE 5 IS COMPLETE** (§1.-353, battery `L49A`): every §7.6(4) wall passed and **Check W goes FAIL → PASS**, its first since §1.-262 — R6's versioned re-freeze executed, 11 files, no drift. Acceptance item 5 is met. ⭐ The freeze tool had **no verb** for the re-freeze R6 ruled (`--seal` does not copy fresh reports; the promised `--refresh` is never parsed), so a `--refreeze` requiring the register citation was added rather than hand-editing the seal.  **`5.6f` then LANDED** (§1.-354), and its own premise was half wrong: `pf_termpe.m`'s half-life prose was **not false when written** — at `cdcb0908` (2026-08-21) the twin carried **ten** PE hosts on **estimated** speeds, band `[4.26, 14.15] q`, 14.1 % at 40 quarters, so "4 to 14 / 13 %" was correct; it went stale at `764c55ae` (2026-08-24, §1.-157), which re-pinned the ec speeds to production's **and** cut the hosts ten→six in one commit. Marked **`[SUPERSEDED]`, not FALSE**. ⭐ The replacement is **checked, not typed** — **Check MF gains S5**, nine numbers re-derived from the generated `.mod`'s own `PE_MCE_` lines at the prose's own precision — because **Phase 6 re-estimates these same ec speeds**. Two rows are filed from it: **`5.6g`** (how far inside the window a terminal error of §1.-81's size is visible under the re-pinned speeds — the eigenvalue is only one route, the level equations are the other) and **`5.6h`** (Check MF's S4: advisory or blocking? its comment claimed "additive only" while its code sets `fail = True`; 5.6f corrected the sentence and changed no behaviour).  **`5.6e` then LANDED** (§1.-355): §1.-349's `eps_c` refusal is **neither the regime nor the solver path — it is the two together**. The 2×2 plus a horizon arm gives **A PF/direct CONV · D PF/ramp CONV · C HY/direct CONV · B HY/ramp REFUSED**, and a **direct solve at T=100, the rung the ramp died at, converges in BOTH regimes**; all three pre-registered hypotheses are refuted as stated, which is the result. Both in-run controls reproduce the published cells to the digit. ⛔ The probe's own "the path is EXONERATED" was struck — and my first replacement made the **mirror** error on the other conjunct ("a harness property, not a model property"): **a conjunction is not a property of either conjunct**. The remaining candidate, `HY ∧ cold-grown start`, is filed as **`5.6i`**.  **And PHASE 6 IS PARKED WITH ITS FINDING** (§1.-356), meeting **§4 acceptance item 4 in its second form**: its MEASUREMENT work is complete (§1.-237's R1 table + §1.-243's T17 standard errors) and its EXECUTION work is **entirely gated on rulings** — every re-estimation candidate is a **ported** value, so moving one overrides the standing **§1.-136 FULL FIDELITY FIRST**. Three speeds KEEP-PORTED on a measured insignificance, one on data, **two escalated** (`mining` t 3.47 / z +29.03, `prices` t 2.71 / z +10.01), **five with no native estimate at all**. ⛔ Ruling one in is not a one-line change: `mining`'s native speed takes the parking horizon **Q217 → Q866**, past `T_valid` 520, and **WALLS T2/T3 go UNAVAILABLE**. ⛔ One MCE host (`consumption`) has **no `pac.estimate.nls` call any more**, and leg (b)'s companion is **generated from production** with `piQ` unemittable on the project's first **earned** DATA blocker (§1.-191) — so that leg cannot be estimated on the full state set under any ruling. The memo is `CUTOVER_MEMO_PHASE6.md` and it carries **R-CUT-1/2/3** to the principal; Check O gained a **PARKED** status (and S6) rather than a false one being written. **THE PRINCIPAL THEN RULED R-CUT-1/2/3** (§1.-357) and Phase 6 goes **PARKED → RULED**: **R-CUT-1 NO** — the twin does not stop being a port, §1.-136 stands, and the two significant native rejections are **DISCLOSED in the RDP** rather than adopted; **R-CUT-2 MOOT** (not-arising, *not* decided); **R-CUT-3** the companion **stays generated**. The reason is measured, not cautious: port coverage is **157 of 377 (41.6 %)**, and a speed fitted inside a 41.6 %-complete replication absorbs the replication's own substitutions — §1.-237 measured that from the other side when four of seven hosts moved *closer* to the certificate natively. ⭐ **The payload is built, not promised:** `S02_overview.tex` gains *"What Australian data says about the ported adjustment speeds"* and **every number in it is registered in Check U** against the generated `phase6_estimation_report.txt`, with a firing negative control — and the registry caught its own author first, reporting `claim not found` on a regex written with the document's own double space. **`M10` then MEASURED** (§1.-358) as a **parked-phase measurement** — Phase 3's park binds BUILDS and nothing was un-parked. Production's rlong term is a **real** long-rate differential, so it splits by production's own algebra into a **RATES** half and a **PRICES** half; every constituent has a live twin counterpart, so the input is CONSTRUCTED and no build is needed. **The result splits by shock:** `eps_pop_bar` gives **PRICES at every window** (14–2 at W = 80/160/200) ⇒ R18's upstream-prices mechanism is favoured there; ⛔ `eps_ustar` is **NOT window-invariant** (11–0 PRICES at W = 40, 13–25 RATES at W ≥ 80) ⇒ **the design attributes nothing** on that shock, and the row reports the non-result. ⛔⭐⭐⭐ **Three successive conclusions, the first two artefacts of a typed constant in my own instrument** — the certificate's quarter `qc` (which is not a flip quarter at all), then a habitual `W = 40` — each struck by a verifier read. **Every constant in a measurement instrument is a claim**, and the probe now prints both tests so the next row inherits them. Also recorded: two Dynare compiles in one MATLAB session with `noclearall` **contaminate the second model**. **`5.6i` then LANDED** (§1.-359): `eps_c`'s HY refusal is **the ramp's own SEED, not its solver** — and the candidate §1.-355 filed was **one confound short**, since `pf_solve_ramp.m:53-80` differs from the converging cell in *both* seed and solver. Crossing them: R2 (the ramp's own solver, a converged seed) reaches `relres 8.140e-16`; R3 (the direct solver, the ramp's seed) refuses ⇒ **SEED**, impulse-invariant at 0.5×/1×/2×. ⛔ And a construction control **failed on every cell while the run printed PASS** — it compared a full `endo_simul` against the mapped backward subset, returned early so its real test never ran, and its verdict was discarded at both call sites. **A control whose failure cannot change the verdict is not a control**; it now asserts, and gained the contrast's own premise (`SEEDS DIFFER`). ⚠ "SEED" is itself a bundle — shocked-grown vs no-shock-truncated is a third factor, named and left unmeasured. **`5.6h` RULED** (§1.-360): Check MF's S4 is **BLOCKING** — a guard that detects a wrong hybrid form on disk and then lets its verdict pass would document itself wrongly, and the hazard is live because two producers can overwrite that generated file. **Demonstrated, not asserted** (exit 1 when S4 fails, 0 otherwise), with no behaviour changed. **`5.3b` then LANDED** (§1.-361), closing the mappings 5.3 left owed: a **DIRECTION TEST** — a P-entry earns an object only if the mechanism *it names* pushes *this leg* in the direction *measured* — turns 3 filed tickets into **6, against 6 `NO TICKET EXISTS` with the search written down**, so **half the inherited objects have no P-entry that can own them**; six new P-entries are owed and the mixed-class object's PF cell routes to `3.8C`. ⛔ The verifier stopped it twice and was right four times without the 6/6 verdict moving: I twice replaced a correct *rejection* with an **attribution I had not measured**, and control C4 **could not fail** because it re-ran the predicate that defines `UNMAPPED`. ⭐ **A `.mod` says where a variable ENTERS, never where an over-response LIVES.** **`5.3c` then LANDED** (§1.-362), answering §3 Tier A's sweep: **no Check Z row and no Check BR row is closable today — 0 of 41 and 0 of 1** — now a re-runnable measurement rather than a reading, with the S1 bijection exact against Check Z's own 41. The effective standing debt is **37, not 41**, **5 of 41** rows name a candidate block carrying zero live attributions, and Check BR's one row is owned only by **REVERTED** ladder rows. ⛔ Four instrument defects, every one a **reference** and none a rule — one of them reported the parser's silence as a **measured absence of attribution**. **`4c-H7` then LANDED** (§1.-363), closing Tier A: C-H8's structural negative is **executed**, and the sentence that promised it is **false** — the anchor it named sits behind `if opts.anchor` with `ANCHOR_DEFAULT = false` while C-H8(i) passes no args, so perturbing it changes nothing (dated first: it was never true). The real negative is the `end;`-append anchor, which breaks C-H8(i) **silently** at 107186 bytes against 108115. ⛔ And the perturbation found a guard that **could not fail for its stated reason** — the declaration assert was satisfied by the splice, so a build shipped 95 bytes short with `PE_MCE_*` used but never declared; both states are now measured arms. **`5.6g` then LANDED** (§1.-364): a terminal PE error reaches **2.5–2.9× further** than the recursion's own eigenvalue predicts on the two fastest hosts, against `AU_IB_M`'s **1.00** — the level-equation feedback `pf_termpe.m` said its arithmetic could not see, measured unit-free and identical at two horizons. ⛔ Four object errors were caught first, three by the verifier: a size check that read the **assigned** terminal column (ratio 1 by construction), a reach comparison at a **fixed absolute** tolerance across objects three orders apart (40–90 quarters that become **1–2** when scale-free), an `aa`-dependence the **integer** rule builds into the statistic, and `AU_U`/`AU_U_GAP` counted as two data. ⚠ The realised drag is **0.48–0.86**, outside §1.-81's `[0.89, 1.18]` — recorded with **no cause named**, since speeds, host count and horizon all differ. **`4b-M1` then LANDED** (§1.-365) and **`4b-M2` RULED** (§1.-366), closing Tier B: R-B3(a) **does not leak** — K8 clean on two arms, its only coherent difference being `cutover_package` **quoting** the forward verdict — but it **does not pass**, because the model-consistent 10y weakens the impact FX appreciation **13.2 %** and breaches `FX_Q1_POS_PIN`, a **wall** by CLAUDE.md's own test. **`FIN_DEFAULT` stays `false`**, refused at **one number** rather than refuted. ⛔ K8's first "pass" was a file compared with **a copy of itself** — `run_pf_battery` writes none of its five reports — and two further runner defects followed, each the same question: **which script produces the evidence?** **Tier C then opened with `3.1`, which BUILT, MEASURED and REVERTED** (§1.-367, restore battery `L54R`): its clause-3(b) kill reproduces §1.-306 to **five decimals** twelve rows later, so the `eps_g/RER` leg is **deterministic** and a re-land needs 3.6's policy-rate sign object. ⛔ The headline I first wrote — *3.1 alone does not cause §1.-324's kill* — was **struck at the verifier read**: 3.1 solo **suppresses** the RER channel those killers ride on to **3.7 %** of certified against **9.7 % at HEAD**, so their non-flip is what a **necessary conjunct** would also produce; the licensed claim is only **not sufficient**. ⭐ Licensed instead: the 10y re-points exactly (+0.2058) while the FX gain collapses, so **re-pointing the 10y is not by itself the FX transmission**. ⛔ And **3.1 and R-B3(a) are mutually exclusive as written** — `build_joint_mce` anchors on the very equation 3.1 retires. **`3.1b` then CLOSED, PREMISE FALSE** (§1.-368): asking what `FX_Q1_POS_PIN` is a number *of* was worth the question, but the comparison is **not available** — production's `s_gap` is FRACTION and the twin's `AU_S_GAP` PERCENT, and the script subtracted them **raw** (the ratio is ≈ 12×, not the 1106× published, and the economics **inverts**: the port *annihilates* production's Q1 rather than reproducing it), while the report **four lines below the number quoted** discloses a second mismatch — nominal TWI against real RER, whose magnitude leg *"is not strictly comparable and is reported rather than leaned on"*. **The draft scoring rule is withdrawn before it was ever applied** and §5(2)/R17 stands as written. ⭐ Third framing over-claim of the same family in one session: **a magnitude comparison wearing a measurement's clothes.** **`3.8C` then BUILT, MEASURED and REVERTED** (§1.-369, restore battery `L55R`; `L55A` ABORTED and unminted): R22(β)'s port of production's employment architecture — `log(AU_N) = AU_NSTAR_L + AU_N_LEVEL` as a definition, the host on the stationary `AU_N_LEVEL` with a SIMPLE `kind=ll` target — **is sound and the ledger refuses it**: it mints ONE h vector equal to HEAD's `component2` to **1.355e-20** over its 17 shared states with zero growth-neutrality parameters surviving (production has none either), collapses the 11.110× Q1 hump to a **1e-16 arithmetic identity**, and flips three of the four labour legs `t1b_sign_ok` **0 → 1** — while flipping **five other legs 1 → 0**, none of the five pre-registered, three of them the exact §1.-324 killers ⇒ **the employment block reaches those three legs on its own**, and **repairing the employment basing did not un-block the FX chain — it flipped the same three legs the FX port did**, which complicates the EMPLOYMENT-FIRST re-ordering rather than supporting it; the acceptance list now closes with a **finding** — Check O reads **0 OPEN, 7 BLOCKED**. ⛔ A first draft went further in four documents — *"§1.-368 measured 3.1 alone does not flip them ⇒ two disjoint routes"* — and **the verifier stopped it**: §1.-368 is documentary, the 3.1-solo arm is §1.-367, and **§1.-367's own verifier read had already struck that reading** because 3.1 solo suppresses the channel those legs ride on; **row 3.1's suppressed-channel trap, repeated one row later**. ⛔ **Four** of the row's own controls were defective, all mine — the fourth being a `C5 Q6` reproduction whose reference is frozen at the HEAD model and so **cannot pass in a build arm**, which I read in the run of record and did not write down until the second verifier read: a WALL 6 negative control that was a **literal** reading nothing from the model; a `pf_termpe` stationary wall **typed as an absolute 1e-6** in a function whose every other host is judged by the pinned scale-free `0.45*au_pi_ss/100`, which refused at **0.0007 of that wall** and aborted two battery legs; and a `p38` control asserting `twin_q == 1`, i.e. **assuming the very defect the probe existed to measure**. ⛔ And that probe's default output path **overwrote the cited 3.8A evidence file** — the citation would still have resolved, to different numbers. **`3.6` was then RE-CHECKED ON EVIDENCE** (§1.-370, documentary, from 3.8C's own committed arm): the driver's §3 re-ordering **fails at its last step while its grounds are RE-CONFIRMED** — R22(β) moves **every leg in 3.6's named chain by ≤ 0.393 %** and leaves `eps_g/policy_rate_ann_pp` wrong-signed at −0.06967 against a certified +0.249476, because `eps_g` never moves `AU_NSTAR_L` (⚠ that mechanism is 3.8C's control **C1**, whose partition rests on 3.8A's read since **C4 was NOT MEASURED** — the 0.393 % stands without it, the explanation does not); so 3.6's object is not R22(β)'s **basing**, while ground (3)'s description of the miss and ground (2)'s attribution (`ATTRIBUTED(unported:employment)`, still 32 % of certified) both stand. ⛔ **Two framing over-claims in this row were struck at its verifier read** — *"the grounds are falsified"* (an ordering that did not help is not a refutation of its motivating evidence) and *"the miss is in the GAP DYNAMICS"* (the CSV's own `why` field names an inherited fiscal/Okun miss, the belief companion P67, the Okun/participation object C-6 and the unported supply-block law P68): **inert basing excludes basing and nothing else.** **TIER E THEN CLOSED THE SESSION** (§1.-371): with Check O at **0 OPEN, 7 BLOCKED** the queue was reached by **exhaustion, not completion**, so §5(3)'s **one** authorised versioned re-freeze was spent — walls re-read from `L55R` first (PILOT ALL PASS, BGP 0.013/0.022/0.020, `pf_phase0`/`pf_phase2` PASS, all six PF hosts `-> OWN` at convergence, `rb3a` PASS through K6, `fx_ok` in all three regimes, INSIDE 22 at a pin of 22), seal second — and **Check W goes FAIL → PASS** on the single benign `before/`-vintage line §2 earmarked it for. **Guard state at the close: A GREEN · B C D F H L MF MJ O Q R S T U V W X Y PASS · Z FAIL(41) · BR FAIL(1)**, both failures adjudicated with a measurement behind them.

---

## ADDENDUM A2 (2026-09-08) — THE OWED P-ENTRIES, AND THE ROWS `WORKFLOW_UNBLOCK` OPENS

<!-- written: 2026-09-08 at head 4a95be9e, twin mod_sha1 737d70bf9331, battery of record L55R, dynare/ clean.
     production (model_facts.py --stamp): model-sha1 81152876c356c591092d579de017fe671ace2b20 | flags: REGIME=0 COMFX=0 OPS=0 -- UNCHANGED since the body was written.
     Driver: research/model_build/dd_twin_port/ecb_ladder_2026-09-02/WORKFLOW_UNBLOCK_2026-09-08.md. As with A1, this addendum
     SUPERSEDES NOTHING IN THE BODY BY DELETION; §4's P-table is a dated finding and keeps its 15 rows. -->

**A2.0 — WHY §4's TABLE IS NOT EDITED.** `§4` is part of the dated body. The four entries below are
**additions**, numbered on from `P15`, and every one is produced by an artefact rather than by prose:
`auspac/aux/p_entries.py` writes `p_entries_report.txt`, which carries each entry's band, production's
own path, the direction test's verdict, the anti-arm, and every parameter value read from
`dynare/aux/model_object.json`. **Read the report, not this table, for the evidence.** New ledger rows
named here so Check O's S1 resolves them: **`5.3d`** (the owed P-entries + the homeless PF cell),
**`0.8`** (the `pf_gn_wedge_probe` G1 repair), and **`1.2b`** is the existing `1.2` row's second half.

| # | item | where | status | why it matters for a class-conformant IRF |
|---|---|---|---|---|
| **P16** | **Consumption is the deepest leg of production's monetary transmission, and every DIRECT rate channel in its short-run equation is exactly zero.** −0.7276 @Q10 against a class band of −0.30…−0.12, while GDP is INSIDE its own band — a C/GDP trough ratio of **1.144** vs FR-BDF 1.03/0.81 and RSH 0.48. `b2_c = 0` and `alpha_c_r = 0`, and the wealth/hand-to-mouth quartet (`alpha_c_w`, `b_HtM`, `b_HtM_tr`, `b_HtM_pr`) is zero too, so the whole channel is the permanent-income target's `a_c_i = −1.1456` plus the cash-flow pair `alpha_DSR = −0.1006` (at `omega_lh = 1`, all mortgages variable-rate) and `alpha_dep = +0.05`. | `:2131,:2138` | NEW (§1.-372) | ⛔ **DISCLOSE, do not "fix"** — `alpha_c_r = 0` is a CLAUDE.md closed item and load-bearing; `b2_c` closed negative at §1.-49. Which of the two live objects carries the excess is **not measured**. |
| **P17** | **Exports over-respond to an APPRECIATION on an elasticity that was imposed because the Australian estimate was wrong-signed.** −3.8333 @Q4 against −3.55…−2.25. The RER reaches aggregate exports through `b3_x = 0.10`, IMPOSED TO THEORY on the `.mod`'s own reason *"AU OLS wrong-signed/insig"*, and through `gamma_x = 0.3928`'s competitiveness term via `b0_x = 0.3749`; the same equation carries untested absorption (`chi_xdd`) and mining-utilisation (`chi_xsup`) terms. | `:1320,:2961,:2966` | NEW (§1.-372) | ⭐ **Read with P11, not against it**: P11 is exports too *small* to **world demand** and is direction-REJECTED on this object (§1.-361). Independent parameters; production is out of family on both, in opposite directions. |
| **P18** | **The whole permanent terms-of-trade appreciation is ONE UNRATIFIED PARAMETER.** −2.1330 against RSH's −1.5…−1.0, and still −1.8899 at the peers' own 5-year horizon. The certified leg is `100*s_gap + s_bar`, and `s_bar = −theta_rer_com*pcom_bar` is the **only** permanent commodity→FX channel (`s_gap` reads the transitory `pcom_gap` at the closed `beta_s_tot = 0.0003`): `−0.214 × 10 = −2.1400`, a **0.327 %** residual **at the argmax**. ⚠ At the peers' own 5-year horizon that residual is **13.24 %** — the transitory `s_gap` has not died and offsets 39 % of the identity's band excess — so **the one-parameter attribution is long-run only**; the ticket stands because the leg is outside the same edge at both horizons. `theta_rer_com`'s own line reads *"PERMANENT Dutch-disease real appreciation. **CANDIDATE** 2026-08-08"*. | `:1297,:2380` | NEW (§1.-372) | the one entry that is an **attribution**, and only because a long-run identity makes it one. Australia's Dutch-disease elasticity is set by a value the register never ratified. |
| **P19** | **A world-demand boom that lands on RESOURCE exports imports less, and no output gap opens to make up the difference.** +0.2517 against ECB-BASE's +0.43…+0.565 while GDP is INSIDE — imports/GDP 1.20 vs ECB-BASE 2.42. Imports are an I-O-weighted absorption index entering `dln_m_ne` at a **unit** coefficient, so composition decides the response: resource exports carry `q_iad_xres/q_iad_xoth = 0.447` of the import content per dollar at `w_x_res = 0.516`, and P7's `kappa_xq` mechanism leaves `chi_m_cyc` silent. | `:3008,:3015,:1663,:1753` | NEW (§1.-372) | the AU-specific half of P7: the world-demand miss is not only the export elasticity but **what kind of export** the boom buys. Which of the two carries the shortfall is **not measured**. |

**A2.1 — AND TWO OF THE SIX "OWED" ENTRIES ARE NOT WRITTEN, ONE OF THEM ON A MEASUREMENT THAT
DISQUALIFIES ITS OWN COMPARATOR.** §1.-361 read the "measured direction" at production's **argmax**
while the class bands are quoted **at a horizon**. Row 5.3d's H1/H2 test (H = Q20, parsed from
`class_bands.txt`'s own *"still rising at 5 y"*) shows `eps_tot_perm/gdp_pct` is **+0.7534 @Q200 but
−0.1136 @Q20 — opposite in sign to the peers' +0.33…+0.35**. Its `TOO-LARGE` is an artefact of reading a
**permanent** shock at Q200 against a **temporary** shock's peak, exactly as that band's own source
string had disclosed in advance; the object is `OBJECT-MISMATCH/UNAVAILABLE` (the P40 C4 category), **not
a production defect**. ⚠ **A direction test inherits the horizon of the number it is handed.**
`eps_s/unemployment_rate_pp` gets no ticket for a different reason: against FR-BDF on both legs the miss
factors as **1.329× (GDP, scored INSIDE its own band) × 1.215× (u/GDP) = 1.614×**, so 59 % of the log
excess is the GDP leg, and the u band is that one model's single point; the one named labour candidate,
the participation leg, **damps** the measured rate (`alpha_lfp_u = −0.15`) and is direction-REJECTED.

**A2.2 — `0.8` (§1.-373).** The stationary-host assumption §1.-369 named in `pf_gn_wedge_probe`'s G1
loop and left unrepaired sits at **four** sites, not one — a `HOSTS6` identity assert that names the
six hosts **by literal string** (R22(β) renames one, so it fires *before* G1), G1's own assert, a
by-name TEETH host, and `contains(termStrs, cc)`, where MATLAB's `contains(x,'')` is TRUE for every
`x`. ⚠ **All four ABORT** — the `contains` site is caught one line later by an `isscalar` assert, and
a first draft that called it a *silent wrong number* was struck by the verifier along with the control
meant to establish it, which demonstrated its premise and **asserted** its conclusion about a file it
never executed; what survives is that `:363` aborts with the **wrong diagnosis** (*"not uniquely
located"* = ambiguous, where the truth is absent). The parse now lives in one function the
probe and its new control both call, a stationary host is recorded and counted with its GN share zero
**by absence**, and the arm is **demonstrated** on an in-memory doctored copy of the `.mod` rather
than asserted. ⛔ The control caught **my own** discovery mode first: without `build_joint_mce`'s
expectation-term filter it returned eight "hosts", admitting production's growth-form ECMs `AU_M` and
`AU_G` as *stationary PAC hosts* — **"no GN term" does not identify a stationary PAC host; an
expectation term identifies a PAC host.** ⚠ And the row measured what *in no automated path* actually
costs: not an abort but **staleness** — the committed report was three model changes old, and re-running
it moves the price host's PF drift 2.37× and §1.-310's headline 7.4 % → 8.2 % while leaving every
conclusion of §1.-310 and §1.-314 intact (GN still absent under PF — every GN parameter is declared and assigned and read by **no equation**, and `C4 max|dY| = 0.000e+00`; the price host still
unsettled, ×30.8 → ×38.7). `pf_termpe`'s own stationary handling and `build_joint_mce.m:144` — the same
premise **on the battery's main path** — are named and left to `3.8C`'s owed set.

**A2.3 — `1.2b` (§1.-374, `L56B`) — PARKED, then LANDED at §1.-375 on `L60A`.** The ledger's last IN-PROGRESS row closes only once the principal's two rulings were implemented, and the design
`PREREG_1_2A_GDP_IDENTITY_IG.md` §0 filed **over-scoped by two of its three terms**: production's GDP
identity carries `iv_gap` and **only** `iv_gap`, because `iv_ag` and `iv_m` are netted transforms of the
farm and mining gaps that `ln_Q_ag` and `ln_Q_m` **already carry** — all three would double-count. So
the "WALL 2 decision" the prereg left open was not a decision. `AU_IV_L = AU_IV_GAP·exp(AU_YSTAR_L)` (a
visible fraction→$bn bridge, on **potential**, so the identity stays non-simultaneous) enters `AU_YER`
and `AU_ABS` and is netted out of the data remainder, making WALL 2 exact by construction at
**2.274e-13**. It is a real **inventory accelerator** — gain ≈ 0.20 at a one-quarter lag, the loop
production has — and the twin is determinate with it (PILOT, PF PHASE-0/2, E2/E3, BGP all pass), with
**no clause tripped**: `no leg changed t1b_sign_ok` on 133 of 145 legs moved, every ratchet at its pin,
and the shock battery improving on all four counters that moved — though **two aggregates those counters cannot
see moved the other way**, `twin class outside` 24 → 25 and the `pop` long-run multiplier 0.798 → 0.7968 against
certified +0.963. ⛔ **One leg improved into the band and
another fell out of it with both ratchets unmoved** — `eps_g/gdp_pct` → INSIDE, `eps_s/gdp_pct` → out —
UNPORTED holding at 62 only because fiscal 8→7 and imports 3→4 cancel: *TOTALGAP unchanged is not
evidence that nothing regressed.* ⛔⭐ And the closing pass found **a guard that forbids the maintenance
every prior landing performed**: Check Q's rows live in `equivalence_pin.txt`, `check_stage`'s S4 demands
a changed row be written **by a run**, and **no script writes that file** — S4 was built 2026-09-07 and
this is the first landing since that moves a scored number. The re-pins were **reverted** and the scope
defect **filed**, because widening a guard to make a stage pass is forbidden even when the guard is
wrong. Check Q therefore stays FAIL(6), and **Check W is left failing with no authorised remedy** —
§5(3)'s re-freeze was spent at §1.-371 and a second one is explicitly not authorised. ⛔⭐⭐⭐ **And the row's
FIRST battery `L56A` ABORTED on the row's own change — its verdict is WITHDRAWN and every number above is
re-read off `L56B`.** The pilot threw at `tot_parking` T5b, the withdrawn reading blamed a runner's leg list
(*"`run_step.sh` does not call `run_parity`"*, false — `PILOT: ABORTED` sat two lines below the staleness
warning it was quoting), and `tot_parking.m:568`'s own comment recorded that **row 1.2a hit this exact wall**.
That precedent then fired a **second** time at Check T, adjudicated SCOPED on 1.2a's own pin row; Check O
caught the dangling `L56A` citation mechanically. ⭐⭐⭐ **The re-read also found a pre-registered object that
does not exist:** P2 predicted *"BK determinacy holds"*, but the twin has **no `stoch_simul` and no `check;`**
anywhere and is solved only by `perfect_foresight_solver` — so no artefact in the battery could have measured
a Blanchard–Kahn condition, and P2 is graded on the PF Newton convergence instead — **and
`STANDING_CLAUSES.md:35` lists that same non-existent wall in clause 1**, filed as a ruling question rather than
edited with a stage on the tree. ⛔⭐⭐⭐ **The HY exhibit VOIDs.** The HY numbers moved because **the model**
moved (this row's accelerator); the decision not to re-pin only determined whether that movement was **recorded**
— an earlier draft wrote it as *"caused by a pin decision, not the model"*, inverting cause and bookkeeping — C-H2 demands each pinned field *equal* the printed measurement to 1e-12, so
`C-H9` goes false and the token flips from *"TIER 1 STRUCTURAL WALLS PASS; 8 of 8 TIER-3 COMPARATORS OUTSIDE
BAND"* to **VOID**. ⛔ **That is a CLAUSE-4 event, not a clause-1 one** — `fx_ok(HY)` prints true and `FX_PHASE_PIN` prints HOLDS, so
nothing in clause 1 fires; what failed are the exhibit's own controls (`C-H2` ×2, `C-H9`, all true at HEAD), and
*"nothing is adjudicated from this run"* is clause 4's *"reports an empty section"*. **Clause 4 is TRIPPED and UNDISCHARGED**, its written
consequence is **STOP** where clauses 1, 2 and 3 say **REVERT**, and the row therefore **PARKS** — §5(4)'s
provisional power is scoped to BLOCKED rows and a landing is not a ruling, so "LAND — PROVISIONAL" was an invented
fifth word. ⛔ **The HY exhibit is PERMANENTLY VOID**: `hyb_monetary_irf.m` appends an HY pin row only when none
exists, so **no run can pay the re-pin its own assert demands** and the exhibit goes dark on every future battery.
Two ruling questions went to the principal, who ruled both (§1.-375): `BK determinacy` is **struck from
clause 1 and replaced** by PF solvability, and the instrument change is **authorised** — `repin_hy_row.m`
gives the run the REPLACE path the pin headers, `check_stage` S4 and the file's own assert all implied but
none could perform. ⭐⭐⭐ **Fixing that exposed a second cause §1.-374 had not found:** `C-H9` carried an
**unprinted** model-vintage literal, so the exhibit showed four `true` legs beside a `false` aggregate with
the reason in no line of the report — demoted to a printed stamp, with controls showing the surviving
conjuncts still fail on every real defect. On `L60A` the HY exhibit adjudicates again, **no leg moved at
all**, 1.2b's clause-4 trip is **discharged**, its verdict amended **PARK → LAND**, and Tier 1 is unblocked. A run-written re-pin is
owed on **both** `fx_q1_pos_pin` and `fx_phase_pin`. **A third aggregate did not move — it
ceased to exist** — and nothing in the battery of record could show it: the `.done` token grabber takes
`tail -1`, which for this report is a classification line byte-identical across three batteries, while the
verdict that flipped sits one line above and is never sampled.

**A2.5 — `PP1` (§1.-376), the item §1.-375 filed rather than took.** `check_stage` S4 asks a
**procedural** question — *did a run write this row?* — from **in-file evidence a hand can also
write**, which is why it took nine designs and eight had an accepting path. The principal ruled the
obligation moves to where the evidence is not a string in the guarded file: **the commit**. S4 cannot
see one (it runs first), so **CHECK PP** is a second, **post-commit** guard — a MEASURED pin row may
change only in a commit that also carries a battery token. Classes are **declared** in each pin file
and read mechanically, never inferred from prose, and an undeclared file **fails closed**. ⛔ It is
**not** unforgeable and does not claim to be: what it buys is that the ordinary shortcut — a pin change
with no battery at all — is caught, and that every past change stays **retroactively auditable**, so a
shortcut must survive every future sweep rather than one gate on one day. ⭐⭐⭐ **Its one surviving
finding independently rediscovers row 1.2b's:** `equivalence_pin.txt` has no writer, so its measured
rows cannot be run-written and the rule is unsatisfiable for them — two guards built for different
questions arriving at the same gap from opposite ends. ⭐⭐ And the **inventory was run first**, which is
§1.-375's own lesson: it showed three of four findings were a defect in the rule rather than the repo,
and killed a bad row selector before it shipped.

## ADDENDUM A3 (2026-09-11) — THE INSULATED BELIEF STATES (rows B1, B1b, B2) AND ROW 3.2b

Row BS1 (§1.-389) found the realised-for-belief substitution standing in the twin's two landed PV literals; `SCOPE_BELIEF_STATES_2026-09-11.md` §3 scoped three rows and a re-build of 3.2 on them.

**B1 (`L64A`, §1.-390):** production's twelve insulated belief laws enter the joint model as `AU_BS_*`, read by nothing, and the battery's scored legs come back byte-identical to HEAD — the null is exact, not merely inside a floor.

**B1b (`L65A`, §1.-391):** every battery impulse that fires `eps_i` or `eps_s` now fires its belief partner too, as production's shared shock does; the scored legs stay byte-identical because nothing reads the belief states yet.

**B2 (dry runs, §1.-392, REVERTED):** re-pointing both landed literals kills on four legs and clause 2; two split dry runs put three of the four kills and clause 2 on the wage literal alone (on `eps_g` the realised-slack channel it loses was holding up a CPI sign the twin's missing FX appreciation should carry `[inferred]`), the fourth needs both, and the consumption literal alone passes clause 3 (row **B2a**).

**B2a (`L67A`, §1.-393):** the consumption literal alone now reads the insulated belief states, and no leg changes sign; the wage literal keeps its realised states until the FX chain exists.

**3.7 (dry runs, §1.-396, REVERTED — R32's one attempt):** production's NFA block and its FEER leg port cleanly (pilot ALL PASS) and carry exactly the payload M4 forecast — half the certified depreciation on `eps_ustar`, five eighths on `eps_pop_bar`, both right-signed, with `eps_wdr/RER` and `eps_g/exports_pct` repaired outright. It still reverts on three independent clauses: an argmax flip on one already-inverted labour object, both clause-2 ratchets, and a PF `fx_phase` pin set at exactly zero on a model that had no FEER leg. The twin's missing permanent-supply FX transmission is now measured and its carrier identified; landing it needs the clauses re-posed, not the port re-written.

**3.2b (dry run, §1.-394, REVERTED — Phase 3's revert #3):** row 3.2 rebuilt on the belief states removes all three of 3.2's kills and keeps the payload (`eps_i/RER` 36 % of certified). It then kills on the two permanent-supply RER legs, because the retired 10-year shortcut was the only term giving them their certified sign, and the NFA leg production uses there (row 3.7) is not in the twin. Phase 3 re-parks and the completion workflow exits.

## ADDENDUM A4 (2026-09-12) — §7 SUPERSEDED FOR SEQUENCING BY THE THREE-REGIME PRODUCTION WORKFLOW

`research/model_build/dd_twin_port/WORKFLOW_dd_twin_THREE_REGIME_PRODUCTION_2026-09-12.md` is the driver from this date. It changes
the acceptance criterion (class conformance in place of production parity; its §2) and continues this
ledger with Phases 7–12. Named here so Check O S1 resolves the new row ids; the §7 tables above are not
edited: **7.1 7.2 7.3 7.4 7.5 7.6 · 8.0 8.1 8.2 8.3 8.4 8.5 · 9.1 9.2 9.3 · 10.0 10.0c 10.1 10.2 10.2m 10.3 10.4 · 11.1 11.2 11.3
11.4 11.5 11.6 11.7 11.8 11.9 11.10 11.11 11.12 11.13 11.14 11.15 11.16 11.17 11.18 11.19 11.20 11.21 11.22 11.23 11.24 11.25 11.26 11.27 · 12.1 12.2 12.3 12.4 12.5 12.6 12.7.**
⭐ **11.6–11.9 ARE NOT IN THE DRIVER'S OWN LIST EITHER AND ARE NAMED HERE BECAUSE ROW 8.1's THIRD
ATTEMPT FOUND THEM** (2026-09-13, register §1.-414). They are the same *kind* of object as 11.4/11.5 —
**an instrument or a clause reporting confidently on something it cannot see** — which is why they take
Phase-11 ids: **11.6** the class table inheriting rather than building the hybrid model it scores (whose
silent form scores the previous model with no error anywhere); **11.7** P5's fifth conjunct testing
parity-to-HEAD inside a control whose stated invariant is entry == exit, which failed **by construction**
on every live `.mod` row; **11.8** whether clause 3′ gets a NEGLIGIBILITY rule as R50 gave it a lobe rule
(filed, **not** self-granted — it would land the row that raised it); **11.9** whether Phase 8's NFA-first
ordering survives the acceptance reset, given that **none** of row 8.1's three named class-exit cells
carries a band or a sign in `class_bands.txt` v2.
⭐ **11.10 and 11.11 were found by ROW 8.4 (2026-09-13, §1.-415) and are the SAME kind of object again:**
**11.10** C-H1's negative control asserted a property of the path it was written against (the FX hump lying
beyond `W = 1:60`), so a port that moves the hump INTO the window failed a control whose own real test
passed — **the third instance in one day**, after 7.4's frozen model hash and 11.7's parity-to-HEAD conjunct;
**11.11** R49 demoted the two FX pins to disclosure ratchets but did not reach `C-H2`, the control reading the
same pin files, which still demands pin == measurement — filed, costing nothing today because `ch2` sets no
void flag.
⭐ **11.12 and 11.13 are named here by ROW 8.3 (2026-09-13, §1.-417).** **11.12** is row 8.2's own filing
(§1.-416: its class exit is a band with no table cell, the mirror of 11.9) — ⚠ **ROW_8.2.md said it was filed,
and it was never written to the ledger**; added now with that row's text, not re-derived. **11.13** is the
measurement row 8.3's revert owes: the rlong leg alone makes the HY no-shock baseline unsolvable (R20
exonerated by probe), and on history its bracket is essentially CPI inflation, so the FX→CPI loop gain and the
twin's FX→`AU_PI_C` pass-through must be measured before any re-land — measured, not tuned into a band.
⭐ **11.4 IS NOT IN THE DRIVER'S OWN LIST AND IS NAMED HERE BECAUSE ROW 7.5 FOUND IT** (2026-09-12,
register §1.-406): `pf_phase2_probe.m`'s spiral negative control passes on an EXCEPTION route that
cannot see what the control tests, and its own band evidence says the spiral is ABSENT. Driver §4's
Phase 11 opens rows "from the class table's CAUSE column"; this one is opened from a control's own
routes and from a ratchet's own pinned value (11.5), which are the same kind of object — a cluster the programme must adjudicate before the
evidence resting on it can be trusted — so it takes a Phase-11 id rather than a new phase. Phases 3 and 4's REVERTED/PARKED rows stay as recorded; their re-lands are the
Phase 8–11 rows above, each citing the surviving `apply_<row>.py`.

## ADDENDUM A5 (2026-09-16) — THE dd-FORM PRODUCTION PROGRAMME (register §1.-452)

`research/model_build/programmes/dd_form_production_2026-09-16/DRIVER.md` is the driver from this date; the charter is
`research/model_build/programmes/dd_form_production_2026-09-16/prompt.md`. It retires production parity as a test, adds the exact
long-run tier D0, and continues this ledger with Phases N0, N1, N2, N3, F, E, D. Named here so Check O S1
resolves the new row ids; nothing above is edited: **FB.1 FB.2 FB.3 FB.4 FB.5 FB.6 · N0.0 N0.1 N0.2 N0.3 N0.4 · N1.0 N1.0b N1.1 N1.2 N1.2b N1.3 N1.4 N1.5 N1.5b N1.6 · N2.1 N2.2 N2.3 N2.4 · N3.1 N3.2 · F.1 F.2 F.3 F.4 F.5 · E.1 E.2 · D.1 D.2.**

⭐ **FB.2 / FB.3 / FB.4 added 2026-09-18 (register §1.-463)** — the harness-cost family. FB.2 is REVERTED and kept as the measurement that refuted it; FB.3 (warm starts — the only remaining lever on battery wall clock) and FB.4 (the `iterations = N` under-report) are its two consequences. They are FB-series, not N-series: a harness row cannot move an IRF number, and the equality run against the record battery is the test of that claim (FB.1's precedent, §1.-457).

## ADDENDUM A6 (2026-09-19) — THE WORKFLOW TO THE DECLARATION (register §1.-468, ruling R70)

`research/model_build/programmes/dd_form_production_2026-09-16/WORKFLOW_TO_DECLARATION_2026-09-19.md` supersedes `DRIVER.md` for phases, sequence and exits (phases W0 · N2 · N1r · N3 · F · E · D) under the
principal's horizon ruling R70 (T = 200; converged by Q200 or failed). Named here so Check O S1 resolves the new row
ids; nothing above is edited: **W0.1 W0.2 · N2.1b N2.2a N2.2b N2.3 · N1.7 N1.8 N1.9 · N3.1 N3.2 · F.1 F.2 F.3 F.4 F.5 F.6 F.7 F.8 · E.1 E.2 E.3 · D.1 D.2.**

## ADDENDUM A7 (2026-09-19) — THE MINI BATTERY (register §1.-470, principal direction R71)

The iteration instrument becomes `auspac/run_mini.sh`: **one LR arm per wall** (`eps_pop_bar_B` LR1 · `eps_eff_bar` LR2 · `eps_s` LR3 · `eps_pibar_perm` LR4), all three
regimes, R70's T = 200, ~10 min against `run_step_fast.sh`'s ~64. **Every row is checked on the mini battery; the full battery runs only before a LANDING or a re-pin.**
⛔ It is a DIAGNOSTIC and may never become D0 — the principal ruled against making the reduced set scoreable, so `LR_ARMS` keeps downgrading the probe's token,
`check_lr_neutrality.py` keeps reading NOT MEASURED, and `run_mini.sh` writes no `.done`. ⚠ A mini run does not measure the other 10 arms (most of LR2, seven of eight LR3)
or D1–D5 at all; a claim about those is `[unverified]` until the full battery runs. W0.2 is split by this addendum: **W0.2a** (the hardware question) is RULED
— three regimes at T = 200 in 3 m 08 s on a swapping machine, so the ≥ 16 GB stop does not fire — and **W0.2b** (the first T = 200 `lr_pin.txt`) stays OPEN but no longer
blocks the ladder. Named here so Check O S1 resolves the new row ids; nothing above is edited: **W0.2a W0.2b W0.3.**

## ADDENDUM A8 (2026-09-19) — N2.2a's OWED FIFTH CANDIDATE, SPLIT OUT AS ITS OWN ROW (register §1.-476)

N2.2a (§1.-474) ruled all four of its channel switches out for the real wage and stopped there, because naming a
fifth candidate without a measurement is that row's own kill clause. The measurement that closes the gap is split
out as **N2.2a2** rather than folded back into a RULED row: it is measure-only (no model change, no battery, no
probe run — read from `L106A`'s report plus the four regime `.mod` files), and it unblocks N2.2b by naming
`AU_PV_ANCHOR_U`'s ρ = 0.995 — the single regime-varying **unlocked** object behind a byte-identical `AU_W`
equation and a ×52.7 **locked** gearing (`au_ecm_pac_w` = a CLAUDE.md closed item, `au_w_kappa` = a Tier-3 Leg D
pinned normalisation). ⚖ The candidate is **principal-visible and twice returned** (ROW 10.2r candidate (c);
§1.-334 R21; §1.-339), and §1.-339 forbids choosing its value from a wall-clearing bracket, so **N2.2a2 proposes no
value** and returns the decision. Named here so Check O S1 resolves the new row id; nothing above is edited:
**N2.2a2.**

## ADDENDUM A9 (2026-09-19) — N2.2c, THE REFERENCE TEST N2.2b's REVERT LEFT OWING (register §1.-478)

§1.-477 reverted N2.2b and left exactly one structural candidate in the wage block: re-specify the reference
`X_AU_UREF`. **N2.2c** is the measure-only row that tests it, and it also closes §1.-476's `[unverified]`
quantitative link. It is split out rather than folded into the reverted row because it is a *measurement*, spends
no battery, and its ruling (the constant-shift form is ruled out on two independent measured grounds; a **shape**
re-specification remains open) must be citable on its own. Named here so Check O S1 resolves the new row id;
nothing above is edited: **N2.2c.**

## ADDENDUM A10 (2026-09-19) — N2.2d, THE PRODUCTION CROSS-CHECK THAT MOVED THE FAILURE OUT OF PHASE N2 (register §1.-479)

The principal asked whether production had been cross-checked for clues. It had not been, for *structure* — and
checking it showed production carries **no reference machinery at all**, so `X_AU_UREF` is a twin-only workaround
and every candidate N2.2a2/N2.2b/N2.2c ruled out belonged to a device production does not have. **N2.2d** is the
measure-only row that reads the MCE **no-shock** path in levels (the LR report prints deviations only, which is how
this went unexamined through four rows) and finds the baseline **is not flat where R70 reads it**. Its ruling moves
the MCE real-wage rows **out of Phase N2** and withdraws the disclosure decision. Named here so Check O S1 resolves
the new row id; nothing above is edited: **N2.2d.**

## ADDENDUM A11 (2026-09-19) — N2.2e, THE REFERENCE-HORIZON SWITCH (register §1.-481)

§1.-480 confirmed the reference's terminal is pinned at the scoring quarter. **N2.2e** tests the fix direction with
a **switch** (`DD_TWIN_UREF_MULT`, default 1 = unchanged, byte-identity verified): solve `pf_uref_twin` at `m·T`
and return its first `T` quarters. It confirms the mechanism a third time by intervention — the slack reduction
grows monotonically with proximity to the old terminal — but `m = 2` leaves a residual that its own P1 rejects, so
it **rules and does not land**. Named here so Check O S1 resolves the new row id; nothing above is edited: **N2.2e.**

## ADDENDUM A12 (2026-09-19) — N2.2f, OPTION 2 RULED OUT AND ROW 10.2r VINDICATED (register §1.-482)

The principal chose §1.-481's option (2), "delete the reference and port production's form". **N2.2f** tests it for
free — `X_AU_UREF` is a varexo, so zeroing it *is* production's form — and it is **ruled out**: the no-shock
baseline changes character, the u-gap swinging 3.7 pp. It reproduces §1.-334's nominal spiral and so vindicates ROW
10.2r's device and its ground. The lesson recorded is that **the equations are portable but the condition they rely
on (production's `u_gap` has SS = 0) is not**, which re-routes option 2 to the §1.-428 / N1.6 parked-demand-gap row.
Named here so Check O S1 resolves the new row id; nothing above is edited: **N2.2f.**

## ADDENDUM A13 (2026-09-19) — N2.2g, ECB-MC's WAGE-SLACK FORM (register §1.-483)

After §1.-482 ruled out deleting the reference, the principal directed: *"try the ECB MC approach because the
current porting of production doesn't seem to be working for the DD form."* **N2.2g** ports **ECB-MC's slack
object only** — `AU_PV_U` reads a current lagged u-gap instead of a present value — behind a default-off switch.
It is the **first change in the sequence to restore §1.-479's flatness criterion**: the no-shock `AU_RW_L`
Q160→Q200 movement falls 106×. The anchor and reference become inert rather than being compensated for. Named here
so Check O S1 resolves the new row id; nothing above is edited: **N2.2g.**

## ADDENDUM A14 (2026-09-19) — N2.2i, THE COMBINATION TEST THAT REFUTED MY OWN EXPLANATION (register §1.-485)

§1.-484's three-reference measurement showed all three references share a terminal mismatch, and I inferred that
the supply-arm failures shared its root. **N2.2i** tests that directly by combining `m=2` with the ECB-MC wage form
— and **zero verdicts flip**. The references are contaminated and `m=2` cleans them, but that is not what breaks
the supply arms. The two defects are independent, and the remaining blocker is the **MCE labour/potential block**.
Named here so Check O S1 resolves the new row id; nothing above is edited: **N2.2i.**

## ADDENDUM A15 (2026-09-19) — N2.2j, THE MCE SUPPLY-ARM LABOUR SPLIT, ATTRIBUTED (register §1.-486)

A14 left the blocker as "the MCE labour/potential block" without naming an object inside it. **N2.2j** names it:
the **MCE-only live employment target** (`consumption_joint_mce.mod:2225`). Switching `au_nlive` 1 → 0 takes the
Q200 employment shortfall **−0.0624 % → +0.0077 %** (8.1×, sign flips) and **both supply arms replicate**
(`eps_pop_bar_B` 8.10×, `eps_eff_bar` 8.01×); `AU_N_HAT` goes from parking at −0.0712 to **exactly 0**, and
`AU_N_TARGET` from +0.9288 to **exactly +1.0000**. It is **not the loop** — the U↔LFP pair is a 1.5× *damper*
whose only input is `AU_N_LEVEL`, and its "near-equal and opposite" signature is an identity, not a clue — **not
the wage block** (§1.-476) and **not the reference** (§1.-485).

⛔ **It is an attribution, not a fix, and N2.2g stays blocked:** the same switch makes GDP worse (`AU_YER` miss
−0.0649 → −0.1871) and leaves 7 of 9 walled objects missing. ⇒ **the parent row N2.2 remains OPEN**, and its
remaining object is now specific: make `AU_N_HAT` return to zero on a permanent supply shock **without the output
cost** — its `au_n_hat_pop*AU_DPOP_BAR(-1)` leg and the `/au_w_qn_nm` demand gearing (measured 1.10× the backward
form, **not** a unit seam) are the next reads.

Named here so Check O S1 resolves the new row id; nothing above is edited: **N2.2j.**

## ADDENDUM A16 (2026-09-20) — N1.10 / N1.10c / N1.6b: THE SUPPLY-SCALING ROWS AND THE UNCONDITIONAL BASELINE (register §1.-487)

The principal set two properties to be true first: the unconditional solve closes gaps, and a permanent 1 % productivity shock
raises every volume 1 % with inflation at target and u = NAIRU. **N1.10** delivers the second in R0 and HY (both supply arms 9 → 0
and 7 → 0 wall failures) by making export capacity scale with domestic effective labour at an unchanged real exchange rate (R66's
PPP closure) and by reading the income base's mining slice relative to economy-wide supply. It shows **N1.7, N1.8 and N1.9 were
consequences of one parked output gap**, not three defects: all three heal with no edit of their own, so those rows are re-scoped to
"verify on the next full battery" rather than built. **N1.10c** is the follow-on adding-up fix (the labour leg missing from
`AU_X_RES_USE`), which feeds MCE's remaining high-gain chain. **N1.6b** is the opt-in launch-rebased baseline that measures why the
unconditional solve does not close — target constants are thirty-year sample means of ratios that trended — and returns that
question to the principal as a baseline-design decision.
Named here so Check O S1 resolves the new row ids; nothing above is edited: **N1.10**, **N1.10c**, **N1.6b**.

## ADDENDUM A17 (2026-09-20) — N1.6c: THE UNCONDITIONAL SOLVE CLOSES IN ALL THREE REGIMES (register §1.-490)

A16 returned the unconditional solve to the principal with a prototype that closed R0 only. The principal's answer was to keep
going. **N1.6c** takes the step A16's register entry recommended: the demand-gap accumulator `AU_YHAT_NM_DEM` — read as a *gap* by
six equations, but normalised to a full-sample mean of zero on a series that **trends**, so it launched at −3.8 % — is normalised on
the **launch window** at the data stage (`build_dbase`), where every regime inherits one consistent history. With that, the
launch-rebased baseline and **one** pair of calibrated scalars close the no-shock path in R0, HY **and** MCE, and the productivity
arm scored on that same closed baseline passes 25/25, 25/25 and 24/25. The forward terminal seed needed N1.2b's rule (a rung judged on
the correctness wall) — the refusal that stopped A16's prototype was a stall-rule mislabel at relres 2.0e-14, **not** the "jump
outside the ramp's basin" A16's entry asserted without testing; that explanation is withdrawn.
Named here so Check O S1 resolves the new row id; nothing above is edited: **N1.6c.**

## ADDENDUM A18 (2026-09-20) — N3.1 RE-SPECIFIED: THE INFLATION TARGET AS AN EXOGENOUS POLICY VARIABLE (register §1.-491)

The workflow's N3.1 was ECB-BASE's Fisher intercept on `AU_IBAR`, with N3.2 asking what LR4 should require given that the arm could only
deliver +0.816 of +1 pp. Measured in R0, the Fisher intercept **alone is not enough** and LR4's twenty failures are **one defect**: the
cyclical price level inside the price ECM is de-trended by a *constant* inflation rate, so actual inflation cannot follow a new target
(and de-trending it by the anchor instead removes the nominal anchor altogether). N3.1 is therefore re-specified: a target deviation
`AU_PITAR_DEV`, identically zero on every baseline, referenced by the price-level paths, the anchor's attractor, the policy-rate
identity and every reader of a nominal rate level. N3.2 is resolved by the same step — the LR4 arm shocks the target and delivers
+1.00 pp exactly. LR4 goes R0 20 → 5, HY 20 → 9, MCE 23 → 9 with every other arm unchanged.
Named here so Check O S1 resolves the row ids; nothing above is edited: **N3.1**, **N3.2**.

## ADDENDUM A19 (2026-09-21) — N1.12 / N1.6d / N1.6e / N1.6f: THE TWO PROPERTIES INTEGRATED (register §1.-492)

A16–A18 treated the closed no-shock baseline and the permanent-productivity arm as separate rows scored on separate baselines. The
transition of the productivity arm — never inspected until `lr_probe` gained `LR_DUMP=1` — showed they cannot be: in R0 and HY
unemployment *fell* after a productivity gain because only the estimated negative short-run demand leg operated; production offsets it
through a demand leg in the employment **target**. **N1.12** ports that demand leg alone (row 12.7's real-wage leg, which killed it,
stays out). A labour market that reads demand cannot sit on a baseline that parks the demand gap for ever, so **N1.6d** makes the
closed (`'rebase'`) baseline the default, with its two scalars READ from a hash-stamped calibration file guarded by a new **Check RC**.
**N1.6e** extrapolates `AU_POP_L` on the projection (it was flat, parking the housing-demand, house-price and wealth gaps). **N1.6f**
(a stock-flow-consistent rebase) was measured and rejected as a default; a third attempt at **N1.1** was reverted because the
non-market demand accumulator is not yet launch-normalised.
Named here so Check O S1 resolves the row ids; nothing above is edited: **N1.12**, **N1.6d**, **N1.6e**, **N1.6f**.

## ADDENDUM A20 (2026-09-21) — N1.13: THE EMPLOYMENT TARGET READS THE LEVEL OUTPUT GAP (register §1.-493)

A19's demand leg read the raw accumulator `AU_YHAT_NM_DEM`, a fixed-weight growth integrator with no error correction. That one read
explains both defects A19 left open: the accumulator drifts on the no-shock path (so the u-gap closes slowly and, in MCE, with the wrong
sign), and after a permanent shock in HY it parks opposite-signed to the level output gap, leaving investment parked at 0.93. **N1.13**
replaces the read with `AU_Y_GAP(-1)` — ECB-MC's idea that labour demand is read off actual output against potential — behind a build
switch (`DD_TWIN_NLEG`, default `ygap`). Mini evidence: supply-arm failures R0 0 / HY 0 / MCE 1 (a capital row at 0.9498 against 0.95),
no-shock u-gap +0.05 / +0.04 / −0.02 pp at Q200. **N1.6g** (referencing the R0/HY leg to its own no-shock path) was designed as the
alternative and never run. The full battery L111A was killed unscored after three hours; no battery token exists for A19 or A20.
Named here so Check O S1 resolves the row ids; nothing above is edited: **N1.13**, **N1.6g**.

## ADDENDUM A21 (2026-09-21) — N3.3: THE CONSUMER-PRICE LEVEL ANCHOR (register §1.-494)

A18 left five R0 failures on the inflation-target arm and traced them to the consumption deflator ending 2.67 % above the other price
levels. **N3.3** restores production's CPI-level error correction in `AU_PI_C` (dropped on 2026-09-02 under the production-parity
charter), with the star level built from the import object the equation itself reads and the gap normalised at launch; history carries
the leg in the equation's residual so no series or estimate moves. Mini evidence: LR4 failures R0 4 → 1, HY 4 → 2, MCE 5 → 7 (a
different, all-converging set), and the no-shock inflation gap closes exactly. The remaining R0 row is the transition caused by the
nominal rate moving with the target at once; a perceived-target variant (**N3.4**, not built) was measured on a scratch copy.
Named here so Check O S1 resolves the row ids; nothing above is edited: **N3.3**, **N3.4**.

## ADDENDUM A22 (2026-09-21) — THE ECB-MC-FORM RULINGS R73–R75 AND THE ROWS THEY CREATE (register §1.-495)

The principal asked for a workflow to production-readiness and for help with the open decisions, with the instruction that the model
should sit close to ECB-MC's approach apart from the multi-industry structure. Each decision was checked against wp3119 and put to them
as a table; they adopted it. **R73** replaces the 25–35-battery cadence with five tiers and reserves the full battery for phase exits.
**R74** ratifies the closed baseline, N1.13's unit elasticity, N3.3, N3.1/N3.2 and R72, and records the export supply legs as a disclosed
AUSPAC-specific departure from ECB-MC eq. (19). **R75** amends R70: a row monotonically converging with the right sign at Q200 is
accepted and disclosed. New rows: the instrument row for R75, the Tier-2 runner, the real-wage term in the employment target, and the
stage-A measurement of the temporary-shock arms on the new baseline.
Named here so Check O S1 resolves the ids; nothing above is edited: **W0.5**, **W0.4**, **N1.14**, **N2.4**.

## ADDENDUM A23 (2026-09-21) — R76, N2.2g ADOPTED, N3.4 BUILT (registers §1.-496, §1.-498, §1.-499)

Three steps of A22's order are done. N2.2g is the MCE default: its mini held the supply arms, and the one new symptom — a −0.225 pp
no-shock unemployment gap at Q200 — was shown by a same-quarter two-horizon test to be a terminal artefact ten quarters wide. Stage A's
Tier 2 measured 133 failing rows against 191 pinned, twelve of the seventeen R75 does not accept being the NFA ratio; the principal
widened LR3's floor for the two stock-to-GDP ratios to 0.05 % of GDP (**R76**), leaving 119 failing, 111 converging and 8 standing.
N3.4 is built: nominal rate levels follow a perceived target, and the inflation-target arm has no standing row in any regime.
Named here so Check O S1 resolves the id; nothing above is edited: **R76**.

## ADDENDUM A24 (2026-09-21) — N1.14b AND N1.6h: THE CES REAL-WAGE ELASTICITY AND A SECOND CALIBRATION PAIR (register §1.-501)

A22 created N1.14 (ECB-MC's real-wage term in the employment target). Measured in R0, ECB-MC's unit coefficient does not damp; the
principal chose the model's own CES substitution elasticity. **N1.14b** makes that the default in all three regimes as a derived parameter
expression. It exposed a regime inconsistency in the unconditional solve: the real-wage gap rests at about +2 % on the baseline, R0 and HY
read it raw while MCE reads it against a legs-off reference, so **N1.6h** has the calibration write a second, legs-off pair that the MCE
setup selects. The FX arm then passes outright in every regime; the inflation-target arm converges more slowly.
Named here so Check O S1 resolves the row ids; nothing above is edited: **N1.14b**, **N1.6h**.

## ADDENDUM A25 (2026-09-21) — N1.14b WITHDRAWN AS THE DEFAULT; N1.15 OPENED (register §1.-502)

The class table A24 was waiting on passed D3 but showed unemployment falling after a monetary tightening in R0 and rising after
government spending in R0 and HY. Two R0 runs attribute it to the real-wage leg acting on a real product wage that falls 1.0–1.5 % on a
100 bp shock. The leg is theory-consistent; the wage's cyclicality is the defect. The default returns to N1.13's form (byte-identical
rebuild), the CES form stays behind its switch, and **N1.15** owns the real wage's response.
Named here so Check O S1 resolves the row id; nothing above is edited: **N1.15**.

## ADDENDUM A26 (2026-09-21) — THE FIRST CLASS TABLE ON THE DEFAULT MODEL, AND ROW N1.16 (registers §1.-503, §1.-504)

R75 is in the instrument (W0.5). The class table run on the default model passes D1, D4 and D5 and shows right-signed unemployment
responses, but loses four class signs on the price-markup shock in R0 and HY. Measured, the response's second lobe comes from the price
block's level error correction and exists without the employment target's output-gap leg; the leg enlarges it by enough to change which
lobe is largest. The leg is kept for what it fixed, and **N1.16** owns the price-markup response.
Named here so Check O S1 resolves the row id; nothing above is edited: **N1.16**.

## ADDENDUM A27 (2026-09-21) — THE MULTI-INDUSTRY LAYER, STAGES M0–M4 (registers §1.-508 … §1.-512)

The principal asked for the multi-industry layer to be ported properly, with four decisions: production's five sectors; sector prices
from the model's own deflator laws; the behavioural sector-employment stage now rather than after re-estimation; and the implicit GDP
deflator (nominal ÷ real) as the nominal layer's deflator of record. A check of the record showed why production never carried exact
nominal identities: under a first-order solve they are linearised away, not rejected by Blanchard–Kahn. The dd-form model is solved
nonlinearly, so the layer is built on exact level identities: five real sector output levels that add up to GDP with an explicit wedge,
exact nominal value-added and expenditure with current-weighted shares, sector employment as a split of the aggregate, and production's
four-sector employment gap inside the unemployment gap behind a visible switch. Workflow `research/blocks/industry/multi_industry_layer_2026-09-21/`.
The workflow calls its stages M0–M5; the ledger ids are **MI0**–**MI5** because M3, M4 and M5 already name the 2026-08 dd-twin milestones.
Named here so Check O S1 resolves the row ids; nothing above is edited: **MI0**, **MI1**, **MI2**, **MI3**, **MI4**, **MI5**.

## ADDENDUM A28 (2026-09-22) — THE CLOSE-OUT DAY: N1.16 RULED, N1.15 BUILT, PHASE F CLOSED, AND ROW N4.1 (registers §1.-513 … §1.-516)

The principal delegated the open decisions and a day of batteries. The price-markup signs (N1.16) were attributed to the capital-gains leg
of the investment user cost — two lobes of equal integral by construction, the first unchanged from the pin — and D3's sign-only rows now read
the lead-lobe clause R59 already applied to banded rows (R77). The real-wage cyclicality (N1.15) was attributed to the R0/HY wage-slack
literal, which loads the policy rate directly; ECB-MC's form, carried by MCE since N2.2g, now sits in the base model, and the principal's
CES real-wage leg is the default again (R79). Phase F closed by adjudication, with three external reporting identities built (R78).
One new row is opened: **N4.1**, the long-run closure for permanent demand-composition shocks — found while diagnosing D2′'s one
implausible cell, inherited from production, tested by no D0 wall, and a design decision about the external closure rather than a defect
in one equation. Workflow `research/model_build/programmes/dd_form_closeout_2026-09-22/`.
Named here so Check O S1 resolves the row id; nothing above is edited: **N4.1**.

## ADDENDUM A29 (2026-09-22, evening) — THE FEER (register §1.-518)

The principal chose option (a) of §1.-516. The equilibrium real exchange rate now reads world demand relative to trend, smoothed at production's
own world-demand speed, with a coefficient derived from the twin's trade elasticities by Marshall–Lerner at internal balance; the leg is zero on
history and on the no-shock path by construction. A permanent world-demand rise now leaves an output gap of +0.012 % rather than +0.095 in the
backward and hybrid regimes, D2′ passes for the first time, and three class signs return. One is lost in MCE's labour block, which does not follow
output on this arm and did not before the FEER; that is its own row, pinned open under a provisional ruling. A disclosed departure from the class,
which carries no equilibrium exchange rate. Named here so Check O S1 resolves the row ids; nothing above is edited: **N4.2**, **N4.3**.

## ADDENDUM A30 (2026-09-22, night) — ROW N4.3, THE GUARD THAT COULD NOT SEE ITS OWN CASE, AND THE INDUSTRY AUDIT (registers §1.-519 … §1.-521)

Row N4.3 turned out not to be an MCE labour-block pathology but a stale string in the MCE builder: since N1.13 the MCE column had run
N1.12's employment target while every other regime ran N1.13's, and on the arm that exposed it the two objects have opposite signs. Fixing
the object made the three regimes agree and regained three class signs, which spends R80's exemption. Correcting the comment that the fix
exposed showed that Check T read neither .inc files nor the reader graph; both holes are closed and the new class immediately found two more
stale claims. The principal's industry question is answered in `research/blocks/industry/dd_form_industry_audit_2026-09-22/`: the sectors and weights are
production's, and three gaps remain — the energy absorption index is exogenous here, the GDP aggregation direction is reversed (which severs
three sector-to-GDP edges), and mining capacity omits its labour-supply leg.
Named here so Check O S1 resolves the row ids; nothing above is edited: **MI6**, **MI7**, **MI8**.

## ADDENDUM A31 (2026-09-23) — THE INDUSTRY / GDP(E) MODULE: GOALS QA'd, WORKFLOW IG0–IG7 (register §1.-525)

The principal stated eight goals for the industry and GDP(E) module. The QA finds the design coherent once market non-mining GVA is read as
the demand residual, finds two goals that contradict production as ported (ownership of dwellings carries a labour leg; the price FOC would
re-open row 11.14), finds the exact IO mapping already in the repo and unrouted, and finds the largest gap to be a GDP(I) account neither model
has. Eight rows are scoped in dependency order; the first is an instrument (the three-account wall) that fails today.
Named here so Check O S1 resolves the row ids; nothing above is edited: **IG0**, **IG1**, **IG2**, **IG3**, **IG4**, **IG5**, **IG6**, **IG7**.

## ADDENDUM A32 (2026-09-23) — ROW W1 WITHDRAWN AND ROW IG0's DISCREPANCY ACCOUNT (register §1.-529, §1.-530)

W1 (a residual scale floor in the PF correctness probe) was built and withdrawn on its own measurement: every small-scale equation already
converges relatively on today's harness, so the floor could only weaken the wall. IG0 builds the discrepancy account the principal's invariant
is scored on, and corrects the tax coefficients it names: the bridge's tax_* rows are basic-price (intermediate taxes only); purchasers'-price
tlsp_* rows are added, derived from ABS 5209 Tables 4 and 5 and closing GDP - GVA exactly.
Named here so Check O S1 resolves the row ids; nothing above is edited: **W1**.

## ADDENDUM A33 (2026-09-23) — ROW IG1s: THE CAPITAL-STATE SEAM (register §1.-533)

The two smoothed capital-growth states carried a history state measured against 0.75 %/q into a projection that de-drifts at 0.5526, dropping
their smoothed growth at the launch; the lagged state is now re-expressed on the current rate, which leaves history unchanged.
Named here so Check O S1 resolves the row ids; nothing above is edited: **IG1s**.

## ADDENDUM A34 (2026-09-24) — ROW IGDW: THE DWELLING SUPPLY-GAP SHOCK AS RENT; ROW IG5-0 WITHDRAWN (register §1.-552, §1.-553)

Ownership-of-dwellings output is rent consumption in the national accounts, so the dwelling gap's SHOCK component now reaches GDP(E) as
rent (option (b) of the dwelling-supply-shock review). IG5-0 (an employment rebase for the no-shock launch rise) was withdrawn before a
build: its Tier 0 showed the rise is the live real-wage leg reading a +6 % launch real-wage gap plus a demand-side launch dip, which a
rebase would not touch.
Named here so Check O S1 resolves the row ids; nothing above is edited: **IGDW**, **IG5-0**.

## ADDENDUM A35 (2026-09-24) — ROWS CPI1 AND RW1: THE PRINCIPAL's RULINGS (1) AND (2) OF §1.-557, BOTH BUILT AND REVERTED (register §1.-558, §1.-559)

CPI1 makes headline CPI neutral to a permanent inflation-target shift; RW1 makes the launch baseline consistent with the wage-price
block's level anchors. Both were built, measured against pre-registered bars, and reverted; each carries its diagnosis.
Named here so Check O S1 resolves the row ids; nothing above is edited: **CPI1**, **RW1**.

## ADDENDUM A36 (2026-09-24) — ROW EMP1: THE EMPLOYMENT LAUNCH GAP (register §1.-562)

After RW1c, the no-shock u-gap hump was traced to the real wage's launch state; re-basing it moved the hump rather than removing it, so
the row was reverted and the hump attributed to the model's wage-price dynamics from the launch data.
Named here so Check O S1 resolves the row id; nothing above is edited: **EMP1**.

## ADDENDUM A37 (2026-09-24) — ROWS IG7a, PC0 AND PC1: HOUSEHOLD INCOME AT CONSUMPTION PRICES, AND THE PRICE BLOCK ON ACTUAL LEVELS (register §1.-563 … §1.-567)

IG7a (household labour income from the income account, deflated by the consumption deflator — the principal's ruling §1.-557(3)) was
killed at Tier 0. The failure was a price-block convention seam, not the income flow: `AU_P_QNM_L` is an actual level, while the other
price levels are net of the anchor. PC0 makes the price block's eleven mixed comparisons use actual levels.
- It was reverted twice and then landed on L128C under the principal's rulings R83 and R85.
  - R83 pins 17 `LR3/eps_pibar_au` slow-mode rows OPEN.
  - R85 reads wall E2a's inflation sign over the impact phase.
- PC1 (a consumption-price launch rebase) was measured and found to have no object. The no-shock rise is import prices catching up, which
  the principal ruled economics (R84).

Named here so Check O S1 resolves the row ids; nothing above is edited: **IG7a**, **PC0**, **PC1**.

## ADDENDUM A38 (2026-09-25) — ROWS IG7c AND BL1b: PROPERTY INCOME FROM GOS, AND THE DEMAND HOSTS' LAUNCH STATE (register §1.-569, §1.-570)

IG7c (household property income as the distributed share of operating surplus) was killed at Tier 0 by a no-shock GDP launch jump. The jump
was traced to each demand host reading its UNSHIFTED target at Q1. BL1b gives every rebased target a launch state that carries its
add-factor, as the price target already did, and recomputes the auxiliaries.
Named here so Check O S1 resolves the row ids; nothing above is edited: **IG7c**, **BL1b**.

## ADDENDUM A39 (2026-09-25) — ROW IG7b: MINING CASH FLOW FROM MINING GOS (register §1.-571)

The mining investment target's cash flow as the mining profit rate. It passed its own Tier 0 but failed the mini under a permanent
inflation-target shift in HY: mining nominal VA is valued on the target trend, not the actual price level (PC0's class).
Named here so Check O S1 resolves the row id; nothing above is edited: **IG7b**.

## ADDENDUM A40 (2026-09-25) — ROWS PM0 AND IG7e (register §1.-573)

PM0 makes the mining value-added deflator nominally homogeneous (the prerequisite IG7b's first landing revealed). IG7e estimates the
consumption income tilts on the new flows: nothing is significant on an ABS-based flow yet.
Named here so Check O S1 resolves the row ids; nothing above is edited: **PM0**, **IG7e**.

## ADDENDUM A41 (2026-09-25) — ROW IG7b2: UNIT PROFIT, KILLED ON L134A; IG7b RECOMMENDED CLOSED NEGATIVE (register §1.-574)
IG7b's cash flow as mining GOS per unit of output at investment-goods prices (no capital denominator), built with PM0. Tier 0 and the mini pass; L134A kills on D0 (2 new slow rows), PF W2 (the MCE mining expectation, 1.6e-2 vs 1e-2) and W3e, and one D2′ implausible cell. Removing the capital feedback did not remove W2, so the slow mode is the monetary channel into mining investment itself, which production's commodity-only proxy does not have. Recommendation to the principal: keep the proxy (close IG7b negative); the alternative is an R83-style pin of W2's mining state. PM0 continues with IG7c2.

## ADDENDUM A42 (2026-09-25) — ROWS IG7c2 + PM0 LANDED ON L135A (register §1.-575)
Household property income is the ABS flow (5206 A2302916W) on history and distributable value added times a profit-share elasticity on the projection — a strictly positive base, which is what IG7c's log-of-GOS lacked on the HY 400-quarter reference path (L132A). The ported AR proxy and its five parameters retire. PM0 makes the mining VA deflator nominally homogeneous. L135A: no kill; the HY reference solves; one pinned D0 cell healed, one D3 sign regained. The no-shock property gap's level (+6.5 % at Q200, the market profit share's slow path) is disclosed under R86. Model of record 12468d041339.

## ADDENDUM A43 (2026-09-25) — R87: IG7b CLOSED NEGATIVE; THE IG7 PHASE CLOSED (register §1.-577)
The principal took the recommendation. The mining cash flow stays production's commodity-only proxy: three GOS-based specifications each opened a monetary channel into mining investment whose MCE expectation fails the correctness wall W2, and a wall is not pinned to admit a feature. The coverage row's PORT is final. The IG7 phase ends with labour income (IG7a) and property income (IG7c2) on ABS flows, the mining VA deflator nominally homogeneous (PM0), and the consumption income tilts at their imposed family values (IG7e: nothing significant). No model change; the mini was run on the model of record.

## ADDENDUM A44 (2026-09-25) — THE WORKFLOW TO PRODUCTION (register §1.-578; rulings R88–R95, §1.-579)
`research/model_build/programmes/dd_form_production_workflow_2026-09-25/WORKFLOW_TO_PRODUCTION_2026-09-25.md` supersedes `WORKFLOW_TO_DECLARATION_2026-09-19.md` for sequencing from L135A: the exact tier and the feature port are landed; what remains is the class ballpark (13 wrong-signed cells, three IRF clusters), the LR3 slow mode, aggregation, estimation and declaration. Named here so Check O S1 resolves the new ids: **P0.1 P0.2 P0.3 P0.4 P0.5 P0.6 · F1 F2 F3 F4 · X1 X2 X3 X4 X5 · L1 L3 · N2.2k N2.2l N2.2m · MI7b TD1 R86p · E1.0 · FC1 FC2 RDP1.** Rows N0.3, N1.6e, E.1, E.2, E.3, D.1, D.2, 11.19, 11.21, 3.6, 5.5, N2.2, MI7, N1.14, IG1, CPI1 and 8.1 are executed through them.


## ADDENDUM A45 (2026-09-25) — PHASE P0 COMPLETE ON L136A (register §1.-580..-586)
P0.1 (= N0.3) retired the production-parity object (sealed last run: `auspac/parity/retired_parity_L135A/`); P0.2 closed IG1, CPI1,
8.1 and N1.14 by measurement; P0.3 (= N1.6e) landed by citation on L135A (the code had run since L109A); P0.4 (= E.2) landed class
bands v3 (13 R93 sign rows; a new twin-own finding: eps_eff_bar CPI y/y is biphasic, +0.11..+0.13 @Q6 against the class's
disinflation); P0.5 built R88 (D2 = 16/21/15 of 40, D2c deleted); P0.6's decomposition re-aimed Phase P1: the eps_g "wrong signs"
are the late lobe of a 28.7-q cycle from the G host's own complex roots (production's rho_g 0.85 momentum, data-rejected), the FX
channel is flat. L136A: NO KILL, every guard PASS. Next: row F1 (`au_g_pac_L1` 0.85 -> 0), pre-registered in `rows/ROW_F1.md`.

## ADDENDUM A46 (2026-09-25) — ROWS F1 AND L1 REVERTED ON THE SLOW MODES; X4 CLOSED; X4b OPENED (register §1.-587..-589)
F1 (the G host's momentum) and L1 (the employment host under R89) each improved their target cells and each was killed by the
forward regimes' standing slow modes (N2.2m's NFA/FX mode; N2.2's capital/investment family, R83-pinned only cell by cell);
both reverted, options recorded for the principal. X4 (= 5.5) closed by measurement: the term-premium port landed at row 7.6
(L50A). New row **X4b** (Phase P2): the term-premium transmission — the twin's eps_tp CPI y/y is wrong-signed in every regime and
its real legs are 5-13x the class. Sequencing taken provisionally: Phase P4 (N2.2k first) before P1-P3 are re-tried.

## ADDENDUM A47 (2026-09-25) — R96 TAKEN; F1 AND L1 LANDED (register §1.-591..-593)
The principal took the family pin (R96): LR3 siblings of the N2.2k slow-mode family are disclosed and pinned, not killed, within
3x tol. F1 landed on L139A (eps_g imports sign regained in R0/HY) and L1 on L140A (R89 estimates). L1 did not fix the Okun
over-response (eps_g unemployment worse on impact); new row **L1b** decomposes the employment -> u-gap mapping. Model of record
5c9fa636ec65.

## ADDENDUM A48 (2026-09-28) — THE DEPLOYMENT-HARDENING PROGRAMME (register §1.-669; rulings R131–R136)
`research/model_build/programmes/dd_form_deployment_hardening_2026-09-28/WORKFLOW_DEPLOYMENT_HARDENING.md` is the plan for the five items of the 2026-09-28
readiness assessment on the record L163A (model 24eb6e0ba45d). Its ledger rows, in order: **DH0.1** (folder, ledger, opening entry),
**DH0.2** (the deployment baseline read), **DH0.3** (rulings R131–R136, `DECISIONS_DH_2026-09-28.md`), **DH1** (the rebase calibration
re-solved on the record, R102 lifted), **DH1b** (the launch u-gap hump measured and ruled), **DH2a** (belief conventions measured, the
C-EQ control), **DH2b** (the convention documented and guarded), **DH3.0** (labour inventory), **DH3.1** (Tier 0 hours-margin override),
**DH3.2** (θ_h estimated on ABS hours), **DH3.3** (the labour-hoarding row: spec, prereg, apply, gates, mini), **DH4.1** (the eps_g CPI
decomposition), **DH4.2** (the Taylor u-weight re-estimate), **DH4.3** (the price demand leg, only if still wrong-signed), **DH4.4** (the
fiscal-CPI ruling), **DH5.1** (the ToT consumption decomposition), **DH5.2** (the trading-gain income row), **DH5.6** (CPI commodity
pass-through measured), **DH6.1** (the `auspac/scenario` wrapper and Check SCN), **DH6.2** (the diagnostic fans), **DH7.1** (the scoring
battery), **DH7.2** (hand acts and RDP §11), **DH7.3** (Amendment 2 to the declaration). Battery scale per the principal: minis per row,
one fast battery at DH7.

## ADDENDUM A49 (2026-09-28) — DEPLOYMENT HARDENING FINISHED (register §1.-669..-678)
Battery L164A (DH1 + DH3 + DH4 + DH5, model 748c3d2e2144): NO KILL; D3 11 signs regained (13 standing); D2 18/23/17. The dd-form model is
declared deployment-ready for R0 scenarios (Amendment 2 to PRODUCTION_READY_DECLARATION_v3.md) with the `auspac/scenario` tool and Check
SCN. Open for the principal: θ_h's deciding specification, F-DH5a (mining slice), F-DH5b (oil-into-food), R137 (c), the fiscal Okun impact.

## ADDENDUM A50 (2026-09-28) — THE FIVE DEPLOYMENT DECISIONS (register §1.-679; rulings R138–R142, the principal)
`research/model_build/programmes/dd_form_deployment_decisions_2026-09-28/WORKFLOW_DEPLOYMENT_DECISIONS.md` implements the principal's rulings on the five items
Amendment 2 routed up. Ledger rows, in order: **DP0** (setup), **DP1** (R138: θ_h = 0.323, S3 decides), **DP2** (R139: the mining
deduction re-weighted to potential's mining elasticity), **DP3** (R140: au_food_omega = 0), **DP5** (R142: the employment host's
short-run leg on market GVA growth, re-estimated), **DP4** (R141: the employment target's launch distance carried with a measured
decay, mode 'D' in twin_baseline), **DP7** (battery L165A, hand acts, Amendment 3).


## ADDENDUM A51 (2026-09-28) — THE FOUR RETURNED ITEMS (register §1.-687; rulings R143–R146, the principal)
The principal ruled "implement what you recommend" on DP1, DP2, DP4 and DP5 (Amendment 3's returned list). Ledger rows, in order:
**DP1b** (R143: θ_h = 0.323 re-lands; the two HY LR4 capital rows join the slow-mode family), **DP2b** (R144: the mining re-weight re-lands
with NL4-E2d's allowance), **DP4b** (R145: the launch-carry design chosen by a pre-fixed purpose rule, or (a) disclosed), **DP7b** (battery
L166A, hand acts, Amendment 4). R146 ratifies DP5 and needs no row.


## ADDENDUM A52 (2026-09-29) — R147 (register §1.-693)
The principal delegated the one open call of §1.-692; R147 reads C-Q1 after the recalibration for income-level concept rows. Ledger row:
**DP2c** (R139 re-run under R147; if it lands, battery L167A and Amendment 5 follow in the same row).


## ADDENDUM A53 (2026-09-29) — THE SCENARIO-FACING MODEL WEAKNESSES (register §1.-701; rulings R148–R151, the principal)
`research/model_build/programmes/model_weaknesses_workflow_2026-09-29/WORKFLOW_MODEL_WEAKNESSES.md` (decisions in `DECISIONS_MW_2026-09-29.md`). Ledger rows,
in order: **MW0.1** (setup), **MW0.2** (baseline read), **MW0.3** (rulings R148–R151), **MW1.1** (comparator summariser: trough, peak,
lead lobe), **MW1.2** (nominal-rate-held comparator variants and re-run), **MW1.3** (overlays and README rewrite), **MW1.4** (register
correction of §1.-699's cost-push line), **MW1.5** (DISCLOSURES additions and example reports), **MW1.6** (farm / dwelling / non-market
GDP delivery re-measured, text only), **MW2.1** (user-cost Tier 0), **MW2.2** (consumption attribution), **MW2.3** (labour decomposition
and IV audit), **MW3.1** (UC1 decision under R151), **MW3.2** (LB1 / CS1 rulings), **MW4.1** (UC1 build and mini), **MW4.2** (UC1 phase
battery), **MW5.1** / **MW5.2** (LB1), **MW6.1** / **MW6.2** (CS1), **MW7.1** (record battery and comparator re-run), **MW7.2** (hand acts,
DISCLOSURES, sweep), **MW7.3** (declaration amendment and register close-out).

## ADDENDUM A54 (2026-10-05) — THE IRF AND FORECAST ISSUES (register §1.-718; rulings R160–R163, the principal)
`research/model_build/programmes/irf_issues_workflow_2026-10-01/WORKFLOW_IRF_ISSUES.md` (inventory `FINDINGS.md`; decisions `DECISIONS_IR_2026-10-05.md`).
Ledger rows, in order: **IR0.1** (setup), **IR0.2** (baseline read), **IR0.3** (tools), **IR0.4** (re-verification of every R/I finding),
**IR0.5** (triage), **IR0.6** (rulings R160–R163); **IR1.1** (C1 nominal-pin release), **IR1.2** (C2 fiscal-rule hold), **IR1.3** (C3
shock re-sizing), **IR1.4** (C4 variable definitions), **IR1.5** (C5 display), **IR1.6** (C6 README), **IR1.7** (comparator re-run and
re-score); Tier-0 diagnosis **IR2.A1** (M1), **IR2.A2** (M2), **IR2.A3** (M3), **IR2.A4** (M16), **IR2.A5** (M11), **IR2.B1** (M7),
**IR2.B2** (F1), **IR2.C1** (M6), **IR2.C2** (M10), **IR2.C3** (M15), **IR2.D1** (M5), **IR2.D2** (M4), **IR2.D3** (M8), **IR2.D4** (M9,
M14), **IR2.E1** (M12), **IR2.E2** (M13), **IR2.E3** (F4), **IR2.E4** (F3), **IR2.E5** (F8, F9), **IR2.F1** (F2), **IR2.F2** (F5),
**IR2.F3** (F6), **IR2.F4** (F7); rulings **IR3.A**, **IR3.B**, **IR3.C**, **IR3.D**, **IR3.E**, **IR3.F**; data and tool rows **IR4.1**
(F4), **IR4.2** (F2), **IR4.3** (F5), **IR4.4** (F3), **IR4.5** (F6/F7); close-out **IR10.1** (record battery and hand acts), **IR10.2**
(comparator re-run and final classification), **IR10.3** (forecast T0 re-check), **IR10.4** (DISCLOSURES, register, memory). Fix rows
IR5.n–IR9.n are named when IR3 rules them, and this list is then superseded by a later addendum.

## ADDENDUM A55 (2026-10-06) — IR2.D5 ADDED (register §1.-719; rulings R164–R165, the principal)
Supersedes A54's row list by ONE addition: **IR2.D5** (M19 — under a long nominal hold the real-gap state and the price-deflated real
exchange rate diverge; which one exports should read; measure only, R165). Every other A54 row id stands. R164 retires the comparator's
100-quarter `_neer` arms from the run (no ledger row).

## ADDENDUM A56 (2026-10-06) — IR3.A RULED; IR5.1 AND IR5.2 ADDED (register §1.-720; rulings R166–R169, the principal)
Cluster A (nominal block) ends in disclosures for M1, M2, M3 and M16 (R166–R168, written at IR10.4) and one instrument fix. Supersedes
A54/A55's list by two additions: **IR5.1** (C8: the comparator's rule-off rate-hold arms feed the belief partner the open-loop path through
its own law; re-run the affected arms) and **IR5.2** (check the scenario tool's belief-partner exposure). No cluster-A model row is opened.

## ADDENDUM A57 (2026-10-06) — IR3.B RULED; IR6.1 ADDED (register §1.-722; rulings R170–R171, the principal)
Cluster B ends in two disclosures (M7, F1; written at IR10.4) and one scoping row: **IR6.1** (F1 — a forecasting-mode launch convention
carrying the employment target's launch add-factor so the host starts at its target; scope, IRF-inertness, T0 re-score, back to the
principal before landing; after IR4 under R162). Supersedes A54–A56's list by that one addition.

## ADDENDUM A58 (2026-10-06) — IR3.D RULED; IR8.1 ADDED (register §1.-724; rulings R174–R176, the principal)
Cluster D ends in disclosures for M4, M8, M19 and M5/M9, and one scoping row: **IR8.1** (M5/M9 — real rates on underlying inflation and an
import real-income channel; R163's bar fixed in advance; back to the principal before any build). Supersedes A54–A57's list by that one
addition.


## ADDENDUM A59 (2026-10-06) — IR6.1 AND IR8.1 RULED; IR6.2 AND IR8.2 ADDED (register §1.-728; rulings R184–R185, the principal)
The two scoping rows returned and were ruled. Two LIVE rows are added, one at a time on the record:
- **IR6.2** (R184): the employment target's launch add-factor (ρ 0.9) becomes the forecasting mode's default. Pre-registered in
  `research/model_build/programmes/irf_issues_workflow_2026-10-01/PREREG_IR6_2.md`. It touches R74/R145; any landing returns to the principal with R145's
  purpose test measured.
- **IR8.2** (R185): the consumption target's and house-price growth's real rates read core inflation, plus an import-price real-income
  channel with a calibrated share keeping D2′. It is built after IR6.2 closes.

Supersedes A54–A58's list by these two additions.

## ADDENDUM A60 (2026-10-07) — THE IR PROGRAMME CLOSED (register §1.-727..-731)
- IR4 landed three tool rows and a gate-instrument row (R180–R183).
- IR6.2 landed (R184/R186).
- IR8.2 was reverted (R185/R187/R188), with the redesign parked as register §4 item 4.12.
- IR10 closed the programme: every FINDINGS item is FIXED, DISCLOSED or GONE, and none is open.

No row is added; the Phase IR list of A54–A59 is complete.

## ADDENDUM A61 (2026-10-07) — THE DEPLOYMENT-BLOCKERS PROGRAMME OPENED (register §1.-736; plan research/model_build/programmes/deployment_blockers_workflow_2026-10-07/WORKFLOW_DEPLOYMENT_BLOCKERS.md)
The RBA deployment-readiness review (research/audits_reviews/rba_deployment_readiness_review_2026-10-07/REVIEW.md) names six blockers B1–B6; the
workflow answers them in phases DB0–DB9. Its exit is the review's readiness matrix (REVIEW.md §0) re-scored at DB9.5. No model change is made
unless a diagnosis row is followed by a ruling that opens a LIVE row (DB1.4, DB3.4, DB5.3, DB5.x). A60 was taken by the IR close, so this is A61.

Ledger rows (Phase DB), all added OPEN at DB0.1:
- DB0: **DB0.1** (folder, ledger block, A60, register opening); **DB0.2** (baseline read on the record); **DB0.3** (rulings R-DB1..R-DB6); **DB0.4** (lean battery: pf_phase2 landing tier + warm start (equality run)); **DB0.5** (lean battery: example tiers + Check SCN S3 classes (one MATLAB regeneration pass)); **DB0.6** (lean battery: class-table paths shared with the LR probe; hyb A/D landing tier (equality run)).
- DB1: **DB1.1** (decomposition instrument and its four controls); **DB1.2** (Tier-0 measurement on the six hosts); **DB1.3** (decision under R-DB2); **DB1.4** (LIVE remedy row (only if ruled)).
- DB2: **DB2.1** (provenance table + Check PV-TAB); **DB2.2** (native-vs-anchor tests in block reports); **DB2.3** (host roots + Check ROOTS); **DB2.4** (EC profile likelihoods); **DB2.5** (principal's items from DB2.4 (if any)); **DB2.6** (m=1 wedge at current lags); **DB2.7** (calibrated-leg sensitivity table); **DB2.8** (disclosure lines 29–32, line 3 rewritten).
- DB3: **DB3.1** (class price-target conventions read; README superseded marks); **DB3.2** (scratch ULC-markup comparison); **DB3.3** (ruling R-DB7); **DB3.4** (LIVE ULC-markup row (only if ruled (b))); **DB3.5** (rule disclosure line 33, scenario-tool refusal + SCN S7, r* ruling question).
- DB4: **DB4.1** (post-COVID recursion diagnosis and ruling; T2 completion); **DB4.2** (launch-dive trace at six launches); **DB4.3** (four episode replications); **DB4.4** (Australian evidence table; RBA band row scoreable); **DB4.5** (RBA published-forecast comparison (R158)); **DB4.6** (shock-scale ladder + validity range (line 34) + tool warning); **DB4.7** (T = 300 re-solve of the published forward examples); **DB4.8** (stability statement).
- DB5: **DB5.1** (eps_s unemployment sign diagnosis); **DB5.2** (commodity→AUD impact re-measure + mechanism menu); **DB5.3** (LIVE import-price income channel, gap form); **DB5.4** (world-demand investment sign diagnosis); **DB5.5** (rulings R-DB8/R-DB9; DB5.x LIVE rows as ruled).
- DB6: **DB6.1** (dd model description generator + Check DD-DESC); **DB6.2** (paper re-target + Check PATHS + rename fixes + deck); **DB6.3** (KNOWN_LIMITATIONS.md); **DB6.4** (README split + Check README-NAMES); **DB6.5** (OPERATOR_GUIDE.md); **DB6.6** (rulings index + OPEN_ITEMS.md + register header); **DB6.7** (SCN S8 report-disclosure count; examples re-run).
- DB7: **DB7.1** (config file + path purge + Check PATHS-LIVE); **DB7.2** (aggregated guard sweep); **DB7.3** (vintage smoke test); **DB7.4** (second-machine clone-and-run); **DB7.5** (scripted data builders + data dictionary); **DB7.6** (repo hygiene).
- DB8: **DB8.1** (surprise-sequence design and build); **DB8.2** (walls C-EQ-S, C-SEQ, SCN S9); **DB8.3** (example, README, disclosure 9).
- DB9: **DB9.1** (record battery and hand acts); **DB9.2** (comparator and class-table re-run); **DB9.3** (DISCLOSURES final); **DB9.4** (Amendment 8 + REVIEW addendum); **DB9.5** (readiness matrix re-score); **DB9.6** (register, ledger, memory).
- DB5 (added 2026-10-08 under R198, §1.-753): **DB5.6** (LIVE: the employment hat's real-wage leg moved to the employment target as a contemporaneous level term, the class's form).
- DB1 (added 2026-10-09, register §1.-761): **DB1.T3** (the DB1 phase close, T3: the record-tier battery DB1C1, the ten PHASE example reports, the full comparator re-run; `auspac/BATTERY_TIERS.md` §3 owes one at the end of a phase in which a model row landed).

## ADDENDUM A62 (2026-10-11) — THE REMAINING-ITEMS PROGRAMME RI OPENED (register §1.-787; plan research/model_build/programmes/remaining_items_2026-10-11/WORKFLOW.md)

Finishes every open row left after DB0–DB9 (§1.-780) and the 2026-10-10 rows. Record at opening: 56c8b9d48061 (DW1L1, §1.-784). Rows:
- RI: **RI.A1** (N1.6 re-measured on the record); **RI.A2** (N1.0b re-measured on the record); **RI.A3** (W0.3, the mini instrument); **RI.A4** (ledger rows for the 10-10 rows); **RI.B** (the real exchange rate's slow late-horizon reversion: R0 decomposition, then a pre-registered candidate); **RI.C** (CN1 re-attempt, only if RI.B lands); **RI.D** (the monetary unemployment under-response: R0 knock-out decomposition, then a candidate carrying DB1.4's S as a side test); **RI.E** (the terms-of-trade GDP outside the class: F-DH5a's rulings read); **RI.F** (the appreciation's opposed unemployment lobe: re-measure, a candidate different from DB5.6's); **RI.G** (forecast skill and post-COVID re-estimation: SCOPE.md, a pre-registered recursive re-estimation, the T2 re-run on the pre-registered scorer); **RI.H** (the phase close on the final record); **RI.I** (DB7.4/DB4.5 asked once; kept PARKED by the principal 2026-10-11).
- Rows added 2026-10-12 under ruling R208 (§1.-799, PREREG_RI_J.md): **RI.J** (the real exchange rate's NFA loading at the reference comparator's point estimate, calibrated) and **RI.K** (CN1 v5 on RI.J, only if RI.J holds; killed in the clone, R209 kept CN1 PARKED, §1.-800); then **RI.L** (the phase re-close on RIJL1, because RI.J landed after RI.H's close on ddd53e54144d, §1.-801).
- Rows carried from 2026-10-10 that had no ledger row (added by RI.A4): **PC1-CRED** (partial-credibility forward guidance, §1.-783); **DW1** (dwelling real rates on expected inflation, §1.-784); **CN1** (AUD commodity income, §1.-785/-786).

## ADDENDUM A63 (2026-10-13) — PROGRAMME SP (SIMULATION PROPERTIES) OPENED (register §1.-803; plan research/model_build/programmes/simulation_properties_2026-10-13/WORKFLOW.md)

The principal ranks simulation properties first and forecasting performance last. Rows: **SP.A** (the monetary unemployment under-response; R210 re-test of the employment host, closed by measurement under R211) and **SP.B** (the commodity history on the US$ index with full re-estimation, R204's filed item (a); CN1's A$ conversion excluded, R207/R209). Added 2026-10-13: **SP.C** (R212: firms choose total hours, a cyclical hours-per-worker equation, heads the residual); SP.B held by R213 and to be combined with CN1 after SP.C (§1.-804). Added 2026-10-14: **SP.D** (a thorough test of the consumption equation, §1.-814). Added 2026-10-14: **SP.D1** (government spending out of households' permanent income, R217, §1.-816/-817) and **SP.D2** (the consumption host's speeds by a PAC-consistent NLS, R218, Tier 0). Added 2026-10-14: **SP.D4** (consumption EC calibrated at 0.12, R223, §1.-823). Added 2026-10-14: **SP.E** (consumption toward FR-BDF: aggregate income, wealth kept, R225–R227, §1.-826..-829). Added 2026-10-15: **SP.F** (personal income tax through after-tax income, R228–R231, §1.-830..-837). Added 2026-10-15: **SP.G–SP.J** (the remaining consumption gaps, `WORKFLOW_SP_G_J_consumption_gaps.md`, §1.-838; SP.G landed §1.-841; SP.H ruled no change §1.-845; SP.I ruled no change §1.-847; SP.J landed §1.-851 -- the plan is closed). Added 2026-10-15: **SP.K** (§1.-852) opens the business-investment comparison with FR-BDF and ECB-BASE: the host's speeds and accelerator are FR-BDF 2026's estimates, ported; K0/K1 test them on Australian data by a PAC-consistent fit. **SP.K4** landed (§1.-862): FR-BDF 2026's final-demand accelerator, the capital-gap pull off. **SP.K6** (actual output in the target) reverted (§1.-867: breaks W3e); **SP.K6b** landed (§1.-870): EC calibrated 0.07. **SP.K5** ruled (§1.-872): the mining speeds are identified but EC 0.02 breaks W3e; ported kept. **SP.K4b** landed (§1.-875): the composite PAC target, the ECB-BASE structure; K3 scoped (cost of capital). Added 2026-10-16: **SP.L** compares the dwelling host with FR-BDF 2026 and ECB-BASE; **SP.L1** landed (§1.-879): the speeds take their Australian PAC-consistent estimates (EC 0.05, L1 0.20), the accelerator stays 0.218 calibrated (its OLS estimate is mostly simultaneity). **SP.K3** ruled by measurement (§1.-881): no Australian corporate spread helps the business-investment host. **SP.L2** landed (§1.-884): the dwelling host error-corrects to the composite O + HAT its expectation forecasts (the ECB-BASE structure); the four housing legs left the target. Added 2026-10-18: **SP.P** (core price) and **SP.P3/SP.P6** landed (§1.-908): the core price and the exchange rate now run on actual data (market GVA deflator; real TWI), the inflation-differential FX leg calibrated 0.2 (R272: history is actual data); SP.P4 (estimated price speeds) killed and reverted.

## ADDENDUM A64 (2026-10-30) — PROGRAMME BC (PRIMA LESSONS) (register §1.-1087; plan research/model_build/programmes/prima_lessons_workflow_2026-10-30/WORKFLOW_PRIMA_LESSONS.md)

Lessons from the Bank of Canada's Prima (SAP 2026-47), rulings R386–R391. Rows: **BC0** (Prima's exhibits as a no-band comparator family, §1.-1089); **BC1.1** (the rule in the (1−ρ)φ form, the Taylor principle a wall, §1.-1091); **BC1.2** (the rule's inflation measure, §1.-1090); **BC1.3** (ELB inside the rule — not built, R389); **BC2** (rents on persons per dwelling, stopped at its gate under R390, §1.-1090); **BC2.R** (the rent law's construction-price loading, filed for the principal, §1.-1090); **BC3** (the phase close, §1.-1092). Added 2026-10-31 under R393: **BC2.U** (house price = rent / user cost in the joint model, §1.-1097). **BC2.U** (house price = rent / user cost, R393) was built and tested on BCUL1, D0 KILL, and not landed (R396, §1.-1100).

## ADDENDUM A65 (2026-11-01) — PROGRAMME IOC (CLOSING EXPENDITURE AND VALUE ADDED IN SIMULATION) (register §1.-1101; plan research/model_build/programmes/io_closure_workflow_2026-11-01/WORKFLOW_IO_CLOSURE.md)

The principal's R397. Rows: **IOC0** (the bridge on the model's own rows), **IOC1** (the exact market account, Check IOA, no model change), **IOC2** (nominal closure).

**A65 update (2026-11-01, §1.-1102):** row IOC2 LANDED on IOCL1, record 734af4b5aa6b, Amendment 56; a T3 close is owed.

## ADDENDUM A66 (2026-11-01) — ROW PT1 (THE DEFLATOR LAWS READ THE TARGET PATH) (register §1.-1103..-1106)

The principal's R398, from the Tier 0 on why GDP(E) and value added parted on the trend-inflation arm. Rows: **PT0** (Tier 0 across the six legs), **PT0G** (the government leg's history), **PT1** (the laws read the target). Row PT1 LANDED on PTL1, record c4a538696e9d, Amendment 57; a T3 close is owed.

## ADDENDUM A67 (2026-11-02) — ROW WT (THE WAGE ANCHOR, THE WAGE GAP AND THE RULE READ THE TARGET PATH) (register §1.-1107..-1111)

The principal's R401, from the Tier 0 on why R0 unemployment does not track GDP and the test of the wage reading the target (R399, R400). Row **WT** LANDED on WTL1, record 1ba018de13bb, Amendment 58, and the one T3 close over IOC2, PT1 and WT is discharged.

## ADDENDUM A68 (2026-11-02) — ROW DV (NOMINAL DWELLING VALUE ADDED ON THE TARGET PATH) (register §1.-1112..-1114)

The principal's R403, from the §1.-1112 finding that AU_VN_DW's AU_P_STAR_L read carried the market margin. Row **DV** LANDED on DVL1, record 43d1771b820a, Amendment 59; a T3 close is owed.
