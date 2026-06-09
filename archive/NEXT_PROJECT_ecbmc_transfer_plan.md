<!-- Generated 2026-06-05 by an 18-agent adversarially-verified workflow (wf_d821df52-fcd) over ECB-MC = ECB Working Paper 3119 (references/ecb-mc.pdf; App E equations -> .scratch_refs/ecb_mc_equations.txt, App F variables -> .scratch_refs/ecb_mc_variables.txt). ECB-MC shares AUSPAC's PAC Dynare machinery (its authors built those routines). Companion to project_dynare_pac_upgrades scoping. -->

# Using ECB-MC (ECB wp3119) in AUSPAC — a transfer plan

## 1. TL;DR

ECB-MC (ECB Working Paper 3119) is the canonical reference implementation of the exact PAC (Polynomial Adjustment Cost) machinery AUSPAC runs: its authors (Adjemian, Bokan, Darracq Pariès, Müller, Zimic) wrote the Dynare `var_model`/`pac_model` routines `dynare/au_pac.mod` depends on. So this is not a loose analogy — it is the same method, by the people who built it, with a full set of equations now in hand (`.scratch_refs/ecb_mc_equations.txt`). The core finding: AUSPAC's PAC eq (1) form is **identical** to ECB-MC's (ECM gap + AR lags + a forward belief-VAR expectation term; `ecb-mc.pdf:13` vs `au_pac.mod:1427`), but AUSPAC writes the ECM gap as a *stationary level-gap* (`kind='ll'`, `c_hat(-1)−ln_c_level(-1)`) where ECB-MC uses a *trending-level* target — a single design difference that correctly explains why several ECB-MC features (the growth-neutrality term, the backward solver, levels+growth) do **not** transfer.

**The single most valuable thing to take** is the **calibrate-the-target / estimate-the-dynamics split** (`ecb-mc.pdf:14`, with the NLS/iterative-LS estimation detail on `ecb-mc.pdf:15`), applied narrowly to the one PAC block AUSPAC's no-calibration rule cannot identify: the non-mining business-investment PAC (R²=0.185, no valid χ root, already silently falling back to wp1044 calibration at `au_pac.mod:1483-1496`; wp1044 = the RBA MARTIN reference paper, the Australian calibration source — *not* FR-BDF wp736). The authors' authority supports re-pointing that block's target onto the user-cost capital-output object AUSPAC already has (`uc_k`, `au_pac.mod:1930`) and estimating only the adjustment speeds.

**Headline verdict by category:** **(A) implementation/tooling** — one safe win already shipped (`solve_pac_chi.m` retired); the `var_expectation_model` cross-check is a worthwhile pilot. **(B) missing blocks** — exactly one clean adopt (**INVENTORIES**, backward ECM, BK-safe, ABS 5206 data); NFA and housing-wealth are buildable-as-reporting pilots; property-income and full WAPRO are reject. **(C) block improvements** — a **house-price error-correction term** is the highest-value real gap (pilot); residential user-cost-in-target and a residential-deflator ECM are smaller pilots. **(D) estimation philosophy** — the calibrate-target carve-out is the principled win; panel-FGLS, the universal growth-neutrality term, and WAPRO's hard-coded coefficients are all reject (single-country, `kind='ll'`, no-calibration). Every recommendation below is scored against the five AUSPAC constraints and reconciled with the prior `project_dynare_pac_upgrades` scoping (which was scoped against Srecko Zimic's *SemiStructDynareBasics* repo, **not** ECB-MC directly, and predates having the real equations — yet whose REJECT-most verdicts all **hold** against the actual equations).

---

## 2. How ECB-MC implements PAC vs how AUSPAC does

This is the heart. The two models share the method; they differ in five deliberate places.

### 2.1 The PAC error-correction equation (eq 1) — IDENTICAL form

ECB-MC (`ecb-mc.pdf:13`, eq 1):
```
Δx_t = a0·(x*_{t-1} − x_{t+1}) + Σ a_i·Δx_{t-1} + E_{t-1} Σ d_j·Δx*_{t+1}
```
`a0` = error-correction speed on the gap; `a_i` = backward AR weights; the last term = expected weighted future-target *changes*, formed under one-period-stale info `E_{t-1}`.

AUSPAC (`au_pac.mod:1427`, consumption):
```
diff(ln_c_level) = b0_c·(c_hat(-1)−ln_c_level(-1)) + b1_c·diff(ln_c_level(-1))
                   + pac_expectation_pac_c + [hand-added AU channels] + eps_c
```
Same `a0`·gap (`b0_c`=0.2307) + AR (`b1_c`) + packaged forward expectation (`pac_expectation_pac_c`). The other four live blocks are the same idiom: housing `au_pac.mod:1451`, non-market VA deflator `:1478`, non-mining investment `:1496`, non-mining employment `:1502` (depth-4).

**Caveat on the ECM envelope — the `gamma*(...)` wrapper is NOT a shared form.** A precise reading of the equations shows the error-correction *speed* multiplies the gap directly in AUSPAC, and only *some* ECB-MC blocks add an outer `gamma*(...)` envelope:
- ECB-MC **BUSINESS** wraps the PAC core in `gamma_business*(...)` plus a `(1−gamma_business)*de_business_aux*DE_BUSINESS_AUX` rule-of-thumb leg (`ecb_mc_equations.txt:59`), and **CONSUMPTION** likewise with `de_gamma_cons*(...)` + `(1−gamma)*aux` (`ecb_mc_equations.txt:232-233`).
- ECB-MC **LABOUR** has **no** outer gamma — the EC coefficient multiplies the gap directly: `diff(log(DE_LNN)) = de_ecm_pac_labor*(log(DE_OLNN(-1))−log(DE_LNN(-1))) + … + DE_LABOUR_PAC_PE + pac_labor_pac_growth_neutrality_correction*DE_Q_TAU(-1) + res_DE_LNN` (`ecb_mc_equations.txt:491`).
- **AUSPAC uses no `gamma*(...)` envelope at all** — `au_pac.mod:1496` (`b0_ib*(ib_hat(-1)−ln_ib_level_nm(-1)) + …`) and `:1427` (consumption) have the EC speed multiply the gap directly, with no `(1−gamma)*aux` split.

So "the SAME machinery" is accurate at the level of *(per-eq aux VAR → frozen-h `PAC_PE` term → ECM toward a theory target)*, but the `gamma*(...)` envelope is an ECB-MC BUSINESS/CONSUMPTION feature, not a universal one and not present in AUSPAC. (This is exactly the `(1−γ)·AUX` blend catalogued as **C5** below, and rejected — AUSPAC already carries its hand-to-mouth leg additively as `b_HtM`.)

**The one structural difference:** ECB-MC writes the gap as `(x*_{t-1} − x_{t+1})` — target-lag minus a **lead** of the variable, against a *trending level* target. AUSPAC writes it as `(c_hat(-1) − ln_c_level(-1))` — a **stationary level-gap** (`kind='ll'`). This single choice cascades into §2.5 (growth-neutrality) and §2.6 (backward solver). A second, AUSPAC-specific difference: ECB-MC keeps a **lean host** (PAC + the `(1−γ)·AUX` rule-of-thumb leg where present); AUSPAC bolts **many additive channels** into the same host (`au_pac.mod:1427`: `b2_c·i_gap`, `b_di_c·di_gap`, `alpha_c_r·pv_r_lh_gap`, `b_HtM·(wt_H_real_gap−yhat_au)`, `b_PAC_c·dy_bar_gap(-1)`, `lambda_toti·tot_gap`).

### 2.2 The auxiliary "core" belief VAR — AUSPAC is WIDER but SHALLOWER

ECB-MC's core set (`ecb-mc.pdf:14`, fn5): **{policy rate (EA `U2_STN`), GDP deflators (EA `U2_A_YED` + country `DE_A_YED`), output gaps (EA `U2_G_YER` + country `DE_G_YER`)}** + the block's own target variable. As *instantiated* in the equations (`ecb_mc_equations.txt:35-58`), each block's VAR is slightly richer than the four prose roles: it also loads **expectation companions** (`U2_EHIC`/`DE_EHIC` inflation expectations, `U2_ESTN` interest-rate expectations, `U2_G_EYER`/`DE_G_EYER` expected GDP gap) and the block's potential-output growth term (`DE_T_Q_YER_100`) — about **12 codes per block**. Block-exogenous: country is *affected by* EA, no feedback to EA.

AUSPAC's belief state (`au_pac.mod:418-480`, `aux_*.mod` `var_model`): a **single large all-gaps shared state** of **26 distinct variables**, with each PAC block selecting a subset (e.g. `h_pac_c` loads 19, `h_pac_ib` loads 15). The 26 include a four-way output-gap split (`yhat_nm`, `q_m_gap`, `yhat_nmk_gap`, `yhat_dw_gap`), a US/foreign sub-block (`yhat_us`, `pi_us_gap`, `pibar_us` = the EA-aggregate→exogenous-foreign map), commodity/import prices (`dln_pcom`, `pi_m`, `piQ`), fiscal tax gaps (`tau_PAYG_gap`, `tau_CIT_gap`, `wt_H_real_gap`, `yh_ratio_hat`), the user-cost state `rKB_hat`, population growth `dln_pop_bar`, `u_gap`, plus the own targets (`c_hat`, `ib_hat`, `ih_hat`, `n_hat`).

**Differences:** (a) AUSPAC splits every rate/inflation/gap into **trend + gap** (`ibar`+`i_gap`, `pibar_au`+`pi_au_gap`) where ECB-MC keeps one level each — the all-gaps design. (b) AUSPAC adds AU-specific channels (sector gaps, commodity, fiscal) that ECB-MC pushes into the calibrated target. (c) **AUSPAC has no clean expected-output-gap or perceived-inflation-expectation belief state** (the ECB-MC `G_EYER`/`EHIC` core members) — it substitutes `pv_*` present-value constructs and the `pibar_au` anchor. So the contrast is **parsimonious-shared-core (≈12 codes/block) vs broad-all-gaps-shared-state (26)**: AUSPAC is *richer on the sector/commodity/fiscal axis, poorer on the expectations axis.* This is deliberate and documented (`project_dynare_pac_upgrades`, `project_industry_split`).

### 2.3 The h-vector belief — IDENTICAL idiom, lag-1 vs lag-2

ECB-MC: `DE_CONS_PAC_PE = Σ h1_pac_consumption_eq0_var_<X>_lag_1·X(-1) + ..._lag_2·X(-2)` — a **VAR(2)** companion, lag-1 + lag-2 terms (`ecb_mc_equations.txt:208-231`).

AUSPAC: `pac_expectation_pac_ib_nm = h_pac_ib_nm_constant + Σ h_pac_ib_nm_var_<X>_lag_1·X(-1)` — **lag-1 only** (every aux law is AR(1); grep `_lag_2` in `au_pac.mod` returns zero). Same construction, one lag shallower. Two cosmetic naming differences: ECB-MC names the h-params `h1_pac_<block>_eq0_var_<X>_lag_k` (note the `1`/`eq0` infixes) and carries an explicit `_constant`-free h; AUSPAC uses `h_pac_<block>_var_<X>_lag_k` plus a `h_pac_<block>_constant` (params declared `au_pac.mod:437-452`, set `:788-803`). Keeping it lag-1 keeps the companion small (relevant to BK; §2.7).

### 2.4 Calibrate-vs-estimate — the sharpest divergence

ECB-MC rule (`ecb-mc.pdf:14`, verbatim): *"The general rule is that the parameters of the target variables are mostly calibrated based on theory and micro evidence, while the coefficients of the dynamic adjustment are data driven and are estimated."* Same page: a **panel-pooled FGLS** prior mean → **Bayesian** robustification (for consumption, private + residential investment, house prices). The estimation method itself is on `ecb-mc.pdf:15`: *"the estimated VAR is an input into the estimation of the PAC equations, whereby the expectation terms depend non-linearly on the coefficients of the underlying VAR model. That implies the need of using either iterative LS (as in FRB-US) or non-linear least square (our preferred option)."*

AUSPAC (no-calibration rule, constraint 2; `project_overview.md`, user goal 2026-05-09 "estimating all equations that are in the FR-BDF model, nothing calibrated"): **estimates everything**, OLS written back verbatim. The target (`c_hat`, `ib_hat`) is itself a reduced-form AR(1) belief, AU-estimated. Consequence: where AU can identify the target, this works (consumption PAC accepts, R²=0.82). Where it cannot — the non-mining investment target — the PAC **rejects** (`data/pac_blocks/results_business_inv_nm.txt:9` β₃ t=−0.57; `:13` χ=0.5921, R²=0.1848, N=121; `:16` "non-mining REJECTS too → wp1044 Option-1 calibration is the correct fallback") and **falls back to wp1044 calibration of the dynamics anyway** (`au_pac.mod:1483-1496`). The causal link is directionally sound: ECB-MC sidesteps the wall by *never data-estimating the target*; AUSPAC's no-calibration rule forces the estimation that then fails and reverts to calibration of the *worse* object (the dynamics) precisely where ECB-MC would calibrate the *better* one (the target). This is the inversion the carve-out in §4.1 fixes.

### 2.5 VAR-expectation vs model-consistent expectation — AUSPAC runs a fixed hybrid

ECB-MC supports a **three-way** option, not a binary (`ecb-mc.pdf:14`, verbatim): future lead values can be (i) **VAR-expectation** (frozen-h belief, "a limited form of rational expectations" — the `h1_pac_*_PAC_PE` form), (ii) **model-consistent** (rational, the standard forward-looking simulation), or (iii) **a combination of the two**. The model-consistent rewrite is implemented by the `var_expectation_model_*` operator over the same core-VAR set (`ecb_mc_equations.txt:112` onward — note pypdf inserts a stray space, "var_expectation_m odel", so a naive literal grep can miss it; the operator IS present from line 112). In practice the PAC *blocks* stay on the frozen-h belief; the `var_expectation_model` operator is used in the reduced-form **WAGE/consumption-wage** equations (`DE_G_C_CER`). The authors do **not** make PAC blocks fully rational.

AUSPAC: **zero** `var_expectation_model` usage (grep-confirmed; the two stray "model-consistent" string hits at `au_pac.mod:1134`/`:1202` are unrelated spec comments, not operators; 22 `pac_expectation_*` uses). PAC blocks use the frozen-h belief only; rational expectations are confined to **5 hand-written present-value recursions** — `pv_u_gap`, `pv_yh` (`:1910`), `pv_r_lh_gap`, `pv_i`, `pv_i_uip` — the BK jumpers (n_exp=5). A fixed hybrid (VAR-belief on PAC gaps + MCE on the 5 financial/income recursions), not a switchable toggle.

### 2.6 The backward solver — INAPPLICABLE to AUSPAC

ECB-MC (`ecb-mc.pdf:16`): with pure VAR-expectations the whole system is backward, solved by a fast LHS-assignment recursion (`simul_backward_model`). AUSPAC's hybrid keeps **5 genuine MCE leads**, so it must use `stoch_simul(order=1, irf=200)` (`au_pac.mod:2935`) — verified against the live Dynare 7.0 source, `…/7.0-arm64/matlab/backward/simul_backward_model.m:41` hard-errors (`if M_.maximum_lead … error('Model … is not backward or static.')`) on any `maximum_lead>0`. This is the **single largest implementation divergence**, and it is structural, not fixable.

### 2.7 The growth-neutrality correction — correctly ABSENT in AUSPAC

ECB-MC attaches `pac_<block>_pac_growth_neutrality_correction·<trend-growth>(-1)` to **all 6** of its genuine PAC blocks (those built on `_PAC_PE` + ECM-forward-target): business (`ecb_mc_equations.txt:62`, `·DE_BU_OITR_T(-1)`), consumption (`:234`, `·DE_H_Q_YER400(-1)`), houseprice (`:445`, `·DE_OS_RPPD_T`), labour (`:495`, `·DE_Q_TAU(-1)` population growth), property (`:730`, `·DE_H_Q_YER400(-1)`), residential (`:771`, `·DE_H_Q_YER400(-1)`). It neutralises the deterministic trend-growth of the lead-target along a balanced-growth path — and it exists **because** ECB-MC targets are trending levels. (ECB-MC's **TRADE** block uses a plain ECM with no `_PAC_PE` and no growth-neutrality term, and the consumption-wage `DE_G_C_CER` block uses the model-consistent `var_expectation_model` form — so neither is a PAC block and both correctly lack the term; "every PAC block carries it" holds for the 6.)

AUSPAC has **no** Dynare-generated growth-neutrality term (grep = 0) across its **5** PAC blocks (`c`, `ib_nm`, `ih`, `n_nm`, `pQ_nm`). Its blocks are `kind='ll'` (stationary gaps), so `hVectors.m` returns `lrcp=NaN` and the term **does not exist** for them. The one hand-rolled analogue is `b_PAC_c·dy_bar_gap(-1)` on consumption only (`au_pac.mod:1427`; documented `:1421-1424` as the "wp1044 Eq 35 growth-neutrality term"; `dy_bar_gap` is the HP-trend GDP-growth object, structurally the same trend-growth quantity ECB-MC's `DE_H_Q_YER400` multiplies). The other 4 AUSPAC PAC equations carry no trend-growth term. The memory warns: **never pass `kind='dd'` to AU blocks** (silently corrupts h-vectors). Adopting the genuine term = a full `ll→dl` levels respecification, already rejected.

---

## 3. Transfer catalogue (exhaustive)

Feasibility columns: **C1** single-country, **C2** no-calibration, **C3** AU identification, **C4** Blanchard-Kahn (n_exp=5, max|eig|≈1.08726), **C5** prior `project_dynare_pac_upgrades` scoping. ✓ = passes, ⚠ = tension/caveat, ✗ = fails/blocks.

### (A) Implementation / tooling

| # | Name | ECB-MC source | AUSPAC gap | C1 | C2 | C3 | C4 | C5 | Rec | Pri | Effort |
|---|------|---------------|------------|----|----|----|----|----|-----|-----|--------|
| A1 | Re-express one PV jumper (`pv_yh`) via Dynare `var_expectation_model` (authors' canonical PV idiom) | `ecb_mc_equations.txt:112` | 5 hand-rolled `pv_*` recursions; zero operator use (`:1910`) | ✓ | ✓ | ✓ | ⚠ re-run `diag_eig_mode.m` | NEW | **pilot** | high | 0.5–1 d |
| A2 | Retire `solve_pac_chi.m` → `solve_pac_chi_exact.m` | n/a (internal) | — | ✓ | ✓ | ✓ | ✓ | adopt-now item | **already-have** | low | 0 (done) |
| A3 | Run `pac.estimate.nls` as χ/h cross-check on channel-stripped canonical core | `ecb-mc.pdf:15` (NLS "preferred") | offline-frozen h + separate OLS speeds | ✓ | ✓ | ⚠ may not converge on short AU | ✓ (scratch) | deferred cross-check | **pilot** | medium | 1 d |

### (B) Missing blocks

| # | Name | ECB-MC source | AUSPAC gap | C1 | C2 | C3 | C4 | C5 | Rec | Pri | Effort |
|---|------|---------------|------------|----|----|----|----|----|-----|-----|--------|
| B1 | **INVENTORIES / stockbuilding ECM** (`DE_SIVR`) + flow into `yhat_dom` | `ecb_mc_equations.txt:457-465` | genuinely absent; `yhat_dom` omits stockbuilding (`:2180`) | ✓ | ✓ both coeffs dynamic | ⚠ noisy ABS 5206 | ✓ pure backward, **no h regen** | not examined; compatible | **adopt** | high | 0.5–2 d |
| B2 | Trade-balance + NFA-to-GDP accumulator (`DE_NFAN`/financial block) as REPORTING | `ecb_mc_equations.txt:526-620` | no CA/NFA stock; `ln_x/m_level` never differenced | ✓ stock | ✓ Phase-1 OLS | ⚠ premium elasticity hard | ✓ Phase-1; ⚠ Phase-2 feedback | new; foreign-exog OK | **adapt** | medium | 1–2 d (Phase-1) |
| B3 | Housing-wealth STOCK (`DE_HWN`) + wealth→consumption channel | `ecb_mc_equations.txt:962`, `:237-241` | no wealth stock; `c_hat` has no wealth term | ✓ | ⚠ MPC must be estimated | ⚠ fragile AU MPC | ✓ if host-only term; ⚠ if belief state | dwellings memory is host | **pilot** | medium | 2–3 d |
| B4 | Property-income PAC (`DE_HH_C_DDR`) + share gap | `ecb_mc_equations.txt:691-741` | absent; `lambda_toti=0` (channel dead in AU) | ✓ | ✗ needs calibrated target | ✗ no AU series; channel dead | ✗ new jumper + h regen | REJECT-consistent | **reject** | low | n/a |
| B5 | Full WAPRO joint Bayesian wage-price-output system | `ecb_mc_equations.txt:910-938` | function split across `pi_w`/`pi_au`/`rw_gap`/E-SAT | ✓ | ✗ hard-coded coeffs | ✗ flat Phillips | ⚠ `gamma_w>1` BK-fails | REJECT/DEFER | **already-have** | low | n/a |

### (C) Block improvements

| # | Name | ECB-MC source | AUSPAC gap | C1 | C2 | C3 | C4 | C5 | Rec | Pri | Effort |
|---|------|---------------|------------|----|----|----|----|----|-----|-----|--------|
| C1 | **House-price error-correction to inverted-demand target** (`DE_S_RPPD` PAC) | `ecb_mc_equations.txt:443-448` | only reduced-form `dln_ph` AR(1) (`:2205`), no ECM | ✓ | ⚠ AU-estimate target loadings | ✓ dwelling stock built (kappa_qh≈0.95) | ✓ if backward ECM; ⚠ if PAC | largest structural gap | **pilot** | high | medium |
| C2 | Housing user cost into LIVE residential target (`DE_HH_U_IHR2`) | `ecb_mc_equations.txt:773-780` | user cost reporting-only (`dln_ih_star_bar :1955`) | ✓ | ✓ gap-form coeff | ✓ AU dwelling rate-sensitive | ⚠ `ih_hat` belief change → h regen | lighter than levels+growth | **pilot** | medium | medium |
| C3 | Separate residential-deflator ECM (`DE_HH_IHD`) | `ecb_mc_equations.txt:631-635` | only `pi_c`/`pi_ib` ECMs; no `pi_ih` | ✓ | ✓ (symmetric to `pi_ib`) | ✓ ABS 5206 deflator | ✓ backward, no jumper | not examined | **pilot** | low | low |
| C4 | Deeper diff-lag on residential (L1–L3) | `ecb_mc_equations.txt:767-770` | residential L1+L2 only (`:1451`); employment already L4 | ✓ | ✓ | ✓ cheap autocorr | ✓ host lag, no h regen | trivial | **pilot** | low | low |
| C5 | `(1−γ)·AUX` accelerator/hand-to-mouth bridge blend | `ecb_mc_equations.txt:59`, `:233` | additive `b_HtM` (insig t=0.35), no convex weight | ✓ | ⚠ γ estimated | ⚠ θ unidentified | ⚠ host change → h regen | not examined | **reject** | low | medium |
| C6 | Per-component HICP subcomponent ECMs + indirect-tax | `ecb_mc_equations.txt:377-417` | food/energy are reduced-form blends (`:2276/:2279`) | ✓ | ⚠ | ✗ flat Phillips, reporting-only | ✓ | not examined | **reject** | low | medium |

### (D) Estimation philosophy / expectations

| # | Name | ECB-MC source | AUSPAC gap | C1 | C2 | C3 | C4 | C5 | Rec | Pri | Effort |
|---|------|---------------|------------|----|----|----|----|----|-----|-----|--------|
| D1 | **Calibrate-target carve-out for the REJECTED non-mining investment PAC** | `ecb-mc.pdf:14-15`; `ecb_mc_equations.txt:73-78` | `ib_hat` reduced-form AR; PAC rejects R²=0.185, already wp1044-calibrated (`:1483`); `uc_k` exists (`:1930`) but reporting-only | ✓ | ⚠ **authority-backed exception** (already de-facto calibrated) | ✓ this is the *resolution* of AU ID failure | ⚠ `uc_k`/`rKB_hat` backward; re-run `hVectors.m`+BK | NEW signal | **adapt** | high | 2–4 d |
| D2 | Targeted VAR(2) belief companion on consumption only | `ecb_mc_equations.txt:208-231` | belief is AR(1) throughout | ✓ | ✓ | ⚠ overfit on short sample | ⚠ bigger companion, BK risk | re-open item | **pilot** | low | medium |
| D3 | `var_expectation_model` MCE cross-check of one frozen-h PAC block | `ecb_mc_equations.txt:112`; `ecb-mc.pdf:14` | no MCE operator; open Q2 | ✓ | ✓ | ✓ | ✗ adds jumpers → diagnostic .mod only | open Q | **pilot** | medium | medium |
| D4 | Add expected-output-gap / perceived-inflation (`G_EYER`/`EHIC`) belief states | `ecb-mc.pdf:14`; `ecb_mc_equations.txt:35-58` | no expected-gap belief member | ✓ | ✓ AR(1) estimable | ⚠ near-collinear with `pibar_au`; no AU expectations series | ⚠ belief change → h regen all blocks | re-open item | **reject** (unless AU expectations observable added) | low | medium |
| D5 | Universal growth-neutrality term on all 5 blocks | `ecb_mc_equations.txt:62,234,495` | only `b_PAC_c·dy_bar_gap` on consumption | ✓ | ⚠ | ✗ | ✗ needs `ll→dl` respec (corrupts h) | adjudicated REJECT | **reject** | low | n/a |
| D6 | Panel-pooled FGLS cross-country prior | `ecb-mc.pdf:14` | single-country OLS; wp1044-FR/MARTIN used informally | ✗ no panel | ⚠ | ⚠ | ✓ neutral | settled (MCMC deleted) | **reject** (note: ECB-MC-DE can join wp1044 as a 2nd benchmark) | low | n/a |
| D7 | Calibrated permanent-income/wealth consumption target (η-weights) | `ecb-mc.pdf:14`; `ecb_mc_equations.txt:237-241` | `c_hat` reduced-form; PAC already accepts (R²=0.82) | ✓ | ✗ gratuitous breach (block not broken) | ✗ wealth-MPC unidentified | ✗ new wealth stock + leads | REJECT-consistent | **reject** | low | n/a |
| D8 | Slim the ~26-state belief VAR to ECB-MC's compact ~12-var core | `ecb-mc.pdf:14` | wide all-gaps VAR (`:418-480`) | ✓ keep foreign map | ✗ forces calibrated target | ✗ discards AU-specific channels | large h regen | judged DELIBERATE | **reject** | low | high (negative value) |
| D9 | Backward solver (`simul_backward_model`) | `ecb-mc.pdf:16` | `stoch_simul(order=1)`; 5 MCE leads | n/a | n/a | n/a | ✗ hard-errors on leads | adjudicated REJECT | **reject** | low | n/a |

---

## 4. Deep dives on the top items

### 4.1 [D1] Calibrate-the-target carve-out for the rejected non-mining investment PAC — *the principled win*

**Why it matters.** This is the one place ECB-MC's authority directly resolves a recurring AUSPAC failure. The non-mining business-investment PAC rejects on AU data (R²=0.185, β₃ t=−0.57, no valid χ root; `data/pac_blocks/results_business_inv_nm.txt:9,13,16`), and AUSPAC **already** falls back to wp1044 calibration of the *dynamics* (`au_pac.mod:1483-1496`). So AUSPAC is already calibrating — just the worse object (a black-box foreign ECM) instead of the better one (a theory target). ECB-MC calibrates the **target** (`DE_BU_OITR` = capital-output ratio × GDP × (growth+δ), from Cobb-Douglas + user cost, `ecb_mc_equations.txt:73-78`) and estimates only the speeds. (wp1044 = the RBA MARTIN reference, not FR-BDF wp736; this carve-out swaps a black-box import for a theory target.)

**Recipe.**
1. AUSPAC already has the calibrated user-cost machinery: `uc_k = wacc + delta_k − (pi_ib − piQ) + alpha_CIT·tau_CIT_gap` (`au_pac.mod:1930`) and `rKB_hat` (`:1444`), but they only feed the reporting-only `dln_ib_star_bar` (`:1939`), decoupled from the live ECM target `ib_hat`.
2. Define a user-cost target `ib_hat_uc = kappa_ib_y·yhat_nm − sigma_ces·(uc_k − uc_k_ss)` using the AU-estimated CES elasticity `sigma_ces` and a calibrated capital share.
3. Re-point the PAC ECM (`au_pac.mod:1496`) to error-correct toward `ib_hat_uc`, and **estimate only** `b0_ib/b1_ib/b2_ib` (the speeds) via `estimate_pac_business_inv_nm.m`.
4. Regen `h_pac_ib_nm` (it already loads `rKB_hat`, `au_pac.mod:1481`, so the belief side is compatible).

**Gates.** *No-cal (C2):* this is **stricter** than the status quo — a principled theory target replaces a black-box wp1044 import; frame explicitly as "calibrate the target ONLY for the one block AU cannot identify," not a blanket retreat. `feedback_ols_over_calibration` already concedes calibration when estimation fails. **Requires a user decision** to bless the carve-out. *AU-id (C3):* this *is* the resolution — the unidentified object (the target) is removed. *BK (C4):* `uc_k`/`rKB_hat` are backward states already in the model, no new jumper; same companion → re-run `hVectors.m` + `diag_eig_mode.m`, confirm n_exp=5 / max|eig|≈1.08726, and re-check the commodity & monetary IRFs. *Prior scoping (C5):* genuinely NEW — the scoping examined Zimic's repo techniques, not target specification.

### 4.2 [B1] INVENTORIES / stockbuilding ECM — *the cleanest mechanical import*

**Why it matters.** It is the only one of the ECB-MC structural blocks that is BK-trivially safe, AU-estimable, single-country-clean, and closes a *genuinely missing* GDP component. AUSPAC's expenditure identity `yhat_dom = w_c·dln_c + w_ib·dln_ib + w_ih·dln_ih + w_g·dln_g + w_x·dln_x − w_m·dln_m` (`au_pac.mod:2180`) **omits stockbuilding entirely** — it is not even a residual (the wedge lands in `sd_gap`, `:2193`).

**Recipe** (mirror `ecb_mc_equations.txt:457-465`):
1. `diff(log(SIVR)) = de_ecm_sivr·(log(T_Y_SIVR(-1)) − log(Y_SIVR(-1))) + de_sivr_L1·Δln SIVR(-1) + (1−de_sivr_L1)·Δln Y(-1)` — inventory/output ratio `Y_SIVR=SIVR/Y` error-corrects to an AR-smoothed trend ratio `T_Y_SIVR`.
2. Flow `iv_contrib = SIVR − SIVR(-1)`.
3. Add `+ w_iv·iv_contrib` to the **reporting** path `yhat_dom` (`:2180`) — **not** the live four-sector production gap (`:1537`, deliberately the gap driver post-industry-split).
4. Estimate `de_ecm_sivr`, `de_sivr_L1` by OLS on **ABS 5206** changes-in-inventories (chain volume), write back verbatim.

**Gates.** *C1/C2:* ✓ (purely domestic; both coeffs are dynamic-adjustment, exactly what ECB-MC itself estimates — no calibrated target needed). *C3:* ⚠ ABS changes-in-inventories is the noisiest national-accounts component — expect low R² and possibly an insignificant accelerator; under the OLS-write-back rule that is fine. *C4:* ✓✓ pure backward ECM, **zero forward jumpers, no belief-VAR change, no h_pac regen** — n_exp stays 5. *C5:* orthogonal to all prior PAC-machinery verdicts. **Mitigation:** start report-only (feeds `yhat_E`/`sd_gap`, bit-identical IRFs), promote into `yhat_dom` only after the wedge is sanity-checked.

### 4.3 [C1] House-price error-correction block — *the highest-value real gap*

**Why it matters.** ECB-MC models real house price as a forward PAC error-correcting to an **inverted housing-demand target** (real disposable income relative to the housing stock, plus user cost; `ecb_mc_equations.txt:443-448`). AUSPAC has only a minimal reduced-form AR(1)-in-growth `dln_ph = rho_ph·dln_ph(-1) + alpha_ph_y·yhat_au + alpha_ph_r·i_gap(-1) + eps_ph` (`au_pac.mod:2205`) with a passive accumulator `ph_gap = 0.98·ph_gap(-1) + dln_ph` (`:2208`). No error-correction, no income-to-stock target, no user-cost feedback. The dwellings quasi-industry now provides the missing housing stock (`project_dwellings`, kappa_qh≈0.95).

**Recipe (backward-only first pass, BK-safe):**
1. Build `ph_star = beta_y·(real_disposable_income − housing_stock) + beta_uc·user_cost`, reusing the dwelling stock (`ln_K_dw`, `:1746`) and `i_lh`/`i_10y` for the user cost.
2. Add **one** ECM term to `dln_ph`: `+ b0_ph·(ph_star(-1) − ph_level(-1))` (introduce a recursive `ln_ph_level = ln_ph_level(-1) + dln_ph` leaf).
3. Keep it **backward** (no h-vector, no jumper) so BK is untouched. OLS the speed.
4. Only if well-identified, consider promoting to a true PAC block (then h_pac regen + BK re-check).

**Gates.** *C2:* AU-estimate the loadings (ECB-MC calibrates them; on a long AU house-price/income/stock cointegration this is more identifiable than the investment case). *C3:* the dwelling stock makes the income-to-stock target buildable; the user-cost appreciation term is the fragile piece. *C4:* backward ECM adds no jumper, n_exp stays 5 — the safe path. **Improves** the only channel `ph_gap` currently feeds (housing-inv Tobin-Q `b_ph_ih·ph_gap(-1)`, `:1451`).

### 4.4 [A1 / D3] Expectations duality — `var_expectation_model` cross-check

**Why it matters.** ECB-MC's PV objects are built by the *authors'* canonical `var_expectation_model_*` operator as discounted infinite sums (`ecb_mc_equations.txt:112` onward) — exactly what AUSPAC hand-rolls as `pv_*` +1 recursions. This is a maintainability/correctness cross-check that the authors' operator reproduces AUSPAC's bespoke jumpers, and (D3) a way to measure how far the frozen-h belief departs from full rationality — resolving the open methodological Q in `project_dynare_pac_upgrades`. (ECB-MC's `var_expectation_model` lives in the reduced-form WAGE/consumption-wage `DE_G_C_CER` equations, **not** in the PAC blocks; the authors deliberately keep PAC on the frozen-h belief.)

**Recipe.**
- *A1 (PV idiom):* on a scratch branch, replace **one** recursion (`pv_yh`, `au_pac.mod:1910`) with a `var_expectation_model` object, `discount=beta_c`, against the E-SAT aux VAR; verify the simulated path is machine-identical. Do **not** migrate all 5 unless byte-clean. *(Note: when searching the extracted equations for the operator, account for the pypdf line-break artifact "var_expectation_m odel".)*
- *D3 (MCE cross-check):* on a **separate diagnostic .mod**, rewrite consumption's `pac_expectation_pac_c` model-consistently (the `var_expectation_model`/WAGE idiom) so the same target is formed rationally; run side-by-side with the frozen-h version.

**Gates.** *C4 is the catch:* A1's PV stays forward so n_exp stays 5, but Dynare 7.0 may reorder the companion / shift max|eig| — re-run `diag_eig_mode.m` before trusting. D3 *adds* jumpers → n_exp rises above 5, so it must stay a throwaway diagnostic .mod, never production. Note the authors do **not** MCE-ify PAC blocks, so the *only* faithful production use of the operator is the wage Phillips (`pi_w`, `:1885`), which folds into A1.

### 4.5 [B3] Housing-wealth → consumption channel — *the user-flagged dwelling tie-in*

**Why it matters.** ECB-MC routes a house-price boom into consumption via two interlocking blocks: WEALTH (`DE_HWN = HWN(-1)·RPPD/RPPD(-1) + IHN − CFKN`, revaluation by house-price growth, `ecb_mc_equations.txt:962`) and the consumption target which anchors on real total wealth (`:237-241`). AUSPAC's `c_hat` (`au_pac.mod:1433`) has **no wealth term**, and there is no house-price *level* or housing-wealth *stock*. The dwellings quasi-industry already supplies the quantity leg (`ln_K_dw`, `:1744-1747`).

**Recipe.**
1. House-price **level** (trivial): `ln_ph_level = ln_ph_level(-1) + dln_ph` (recursive leaf off `:2205`).
2. Housing-wealth **stock**: `hwn = hwn(-1)·house-price-growth + nominal_dln_ih − depreciation`, reusing `ln_K_dw` as the quantity leg.
3. **Lean** version: add a small reduced-form wealth-gap term to the `ln_c_level` **host** (like `b_HtM`/`alpha_c_r` are) — *not* to `c_hat` (the belief state), to avoid an h_pac regen.

**Gates.** *C2:* the revaluation identity is fine, but the wealth→consumption MPC is exactly the structural elasticity ECB-MC *calibrates* — AUSPAC must estimate it. *C3:* a wealth-MPC on AU data (ABS 5232 household balance sheets + CoreLogic/ABS 6416 dwelling prices) is estimable in principle but fragile and endogenous to the boom — risk of an insignificant or wrong-signed coefficient. *C4:* the stock/revaluation are backward leaves (safe); adding the wealth term **to the host only** keeps n_exp=5; adding it to `c_hat` forces an h_pac regen + BK re-check. **Lower value-for-effort than B1**; pilot as a host-only term under the dwellings roadmap.

---

## 5. What to REJECT, and why (honest reconciliation)

- **D9 Backward solver (`simul_backward_model`)** — structurally impossible: AUSPAC has 5 genuine MCE leads; live Dynare 7.0 `simul_backward_model.m:41` hard-errors on `maximum_lead>0`. The *actual* ECB-MC equations confirm the prior verdict. This is the largest divergence and not fixable without ripping out the `pv_*` jumpers AUSPAC deliberately keeps rational.
- **D5 Universal growth-neutrality term** — exists in ECB-MC only because its targets trend; it is present on all 6 of its PAC blocks (`ecb_mc_equations.txt:62,234,445,495,730,771`). AUSPAC's `kind='ll'` stationary gaps make `lrcp=NaN`; the term genuinely does not exist. Adopting it = an `ll→dl` levels respecification that `project_dynare_pac_upgrades` rejected and that **silently corrupts h-vectors** if forced. The hand-rolled `b_PAC_c·dy_bar_gap` on consumption is the correct AU analogue and already exists.
- **D7 / D8 Calibrated permanent-income consumption target & belief-VAR slimming** — the consumption PAC **already accepts** (R²=0.82), so there is no identification failure to justify breaching no-calibration here (unlike investment). Slimming the wide ~26-state VAR to ECB-MC's ~12-code core would force AUSPAC's mining/commodity/fiscal channels into a calibrated target and discard the very features AUSPAC is documented to be *ahead* of ECB-MC on (`project_industry_split`).
- **B4 Property-income PAC / B5 full WAPRO** — property-income is empirically **dead in AU** (`lambda_toti=0`, t insig, `au_pac.mod:1427`); WAPRO **hard-codes** its coefficients (e.g. `ecb_mc_equations.txt:910-938`) in flat violation of no-calibration, and AU's flat Phillips (`project_au_flat_phillips`: output-gap/labour-share/import channels insignificant, MP→pi_au≈−0.09%) makes the rich joint system unidentifiable. AUSPAC's wage slope already had to be *constrained* (`gamma_w` OLS=1.59>1 → BK-fail → quadprog cap, `au_pac.mod:963`). **Note the partial-analogue correction:** WAPRO is a *subset* of E-SAT, not an equivalence — WAPRO carries only the deflator-inflation / inflation-expectations / inflation-target / output-gap-as-regressor content (`ecb_mc_equations.txt:911-938`) with the EA policy rate `U2_STN` **exogenous** (`:1021`), whereas AUSPAC's E-SAT *additionally* bundles a monetary-policy Taylor rule and US IS/Phillips gap equations. So WAPRO ⊂ E-SAT; E-SAT's policy-rule and foreign-gap content maps in ECB-MC to the exogenous EA short rate plus the separate financial/NFA block. AUSPAC already *has* the WAPRO function split across `pi_w`/`pi_au`/`rw_gap`/E-SAT.
- **D6 Panel-pooled FGLS prior** — requires multiple countries AUSPAC structurally lacks. The only salvageable fragment (informal wp1044 benchmark) is already practice; **ECB-MC-DE coefficients can now join wp1044 as a second sanity benchmark** for AU OLS, nothing more.
- **D4 expected-gap/`EHIC` belief states, D8 core-VAR slimming, C5 (1−γ) blend, C6 per-component HICP** — each either near-collinear with existing AU states (`pibar_au` already does the drifting-anchor job), reporting-only (HICP feeds no dynamics), or a re-parameterisation of channels AUSPAC already carries (`b_HtM` is the (1−γ) hand-to-mouth leg — the very `(1−gamma)*aux` envelope ECB-MC BUSINESS/CONSUMPTION use). Marginal value, real h_pac-regen/BK cost. Reject unless an independent AU expectations observable (MI survey, bond breakevens) is brought in.

**Reconciliation with `project_dynare_pac_upgrades`:** that scoping was done against Srecko Zimic's *SemiStructDynareBasics* repo (a no-leads codebase), **not** ECB-MC, and predates having the real equations — yet every prior REJECT/DEFER verdict **holds** against the actual reference (the AU-specific reasons — `kind='ll'` stationarity, 5 forward leads — are untouched by the new evidence). ADOPT-NOW (`solve_pac_chi.m`) is shipped. The actual equations surface three genuinely new candidates the earlier scoping could not see: the **calibrate-target carve-out** (D1, authority-backed), the **`var_expectation_model` PV/MCE cross-check** (A1/D3), and a **targeted VAR(2) consumption test** (D2).

---

## 6. Prioritized roadmap

### Tier 0 — already done
- **[A2]** `solve_pac_chi.m` retired (`data/pac_helpers/` holds only `solve_pac_chi_exact.m`). Verdict discharged.

### Tier 1 — DO NOW, low-risk (no estimation, no new data, BK-safe)
1. **[A1]** Re-express `pv_yh` via `var_expectation_model` on a scratch branch; verify machine-identical path; re-run `diag_eig_mode.m`. *(0.5–1 d. Tooling cross-check of the authors' canonical PV idiom; do NOT migrate all 5 unless byte-clean. Mind the pypdf "var_expectation_m odel" artifact when grepping the reference.)*
2. **[B1] (report-only first)** Add the SIVR ECM and the inventory flow to the **reporting** `yhat_dom` only — bit-identical IRFs, no h_pac regen, n_exp untouched. *(Needs ABS 5206 in Tier 3, but the model wiring + report-only scaffolding is BK-trivial now.)*

### Tier 2 — NEEDS ESTIMATION (OLS write-back; some require h_pac regen + BK re-check)
3. **[D1] ★ flagship — calibrate-target carve-out for the non-mining investment PAC.** Re-point `ib_hat` onto the existing `uc_k` user-cost target, estimate only the 3 ECM speeds, regen `h_pac_ib_nm`, re-run `hVectors.m`/`diag_eig_mode.m` + commodity/monetary IRF check. **Gated on a user decision** to sanction a narrow no-calibration carve-out (it is *more* disciplined than the current wp1044/MARTIN fallback). *(2–4 d.)*
4. **[A3]** Run `pac.estimate.nls` on a channel-stripped canonical consumption core as a χ/h diagnostic vs the offline pipeline. *(1 d, no production risk.)*
5. **[C2]** Add a gap-form housing user cost to `ih_hat`; regen `h_pac_ih`; BK re-check. *(Medium.)*
6. **[C3]/[C4]** Clone the `pi_ib` deflator-ECM structure for residential (`pi_ih`); test a 3rd diff-lag on residential. *(Low; backward, no h regen.)*
7. **[D2]** Single-block VAR(2) test on consumption only; regen `h_pac_c`; BK re-check; compare Laplace/IRF. **Reject unless the gain is decisive** (cf. the Round 1.3 Cogley-Sbordone precedent). *(Medium, high-risk.)*

### Tier 3 — NEEDS NEW DATA
8. **[B1] (promote)** Pull ABS 5206 changes-in-inventories, OLS `de_ecm_sivr`/`de_sivr_L1`, promote the flow into `yhat_dom`.
9. **[C1] ★ highest-value real gap — house-price ECM.** Build `ph_star` from the dwelling stock + income + `i_lh`; add a **backward** ECM term to `dln_ph`; OLS the speed. Promote to a PAC only if well-identified (then h regen + BK). *(Needs CoreLogic/ABS 6416 + ABS 5232.)*
10. **[B2] (Phase-1 reporting)** Difference existing `ln_x/m_level` into a trade balance, add an ECB-MC-style valuation term off `s_gap`, accumulate `nfa_gdp`; OLS revaluation loadings on ABS 5302/5352. **Leave the premium→`i_au` feedback OFF** (Phase-2 is a separate BK-risky pilot — memory flags fiscal feedback was BK-infeasible; note also that ECB-MC's country-premium spillover is a currency-union sovereign-spread object with no single-country AU analogue).
11. **[B3] (host-only pilot)** House-price level + housing-wealth stock (reuse `ln_K_dw`) + a host-only wealth term in `ln_c_level`; estimate the wealth-MPC. *(Fragile; lower value-for-effort than B1/C1.)*

### Tier 4 — REJECT (do not pursue; documented above)
- **[D9]** backward solver (5 leads, hard error) · **[D5]** universal growth-neutrality (`kind='ll'`) · **[D7]** calibrated PI consumption target (block not broken) · **[D8]** belief-VAR slimming (discards AU advantages) · **[B4]** property-income PAC (channel dead, `lambda_toti=0`) · **[B5]** full WAPRO (hard-coded calibration + flat Phillips; WAPRO ⊂ E-SAT) · **[D6]** panel FGLS (single country; ECB-MC-DE retained only as a 2nd benchmark) · **[C5]** (1−γ) blend (already have `b_HtM`) · **[C6]** per-component HICP (reporting-only) · **[D4]** expected-gap/`EHIC` states (collinear with `pibar_au`; reject unless an AU expectations observable is added).

---

## 7. Verification notes

All six headline claims went through an adversarial verification pass. Five returned **confirmed**, one **partial**; every correction is folded into the plan above.

- **Claim 1 — same PAC machinery (per-eq aux VAR → frozen-h `PAC_PE` → ECM-to-target).** *Confirmed.* **Correction applied (§2.1):** the claim's generic ECM template implied a universal `gamma*(...)` wrapper — that is wrong. The `gamma*(...)` + `(1−gamma)*aux` envelope is an ECB-MC **BUSINESS/CONSUMPTION** feature (`ecb_mc_equations.txt:59,232-233`); ECB-MC **LABOUR** (`:491`) and **all of AUSPAC** (`au_pac.mod:1427,1496`) put the EC speed directly on the gap with no envelope. Minor: ECB-MC h-params are `h1_pac_<block>_eq0_var_<X>_lag_k`; AUSPAC uses `h_pac_<block>_var_<X>_lag_k` + a `_constant`. The growth-neutrality term is a genuine ECB-MC component AUSPAC lacks.
- **Claim 2 — calibrate-target / estimate-dynamics split, and the investment-PAC rejection.** *Confirmed.* **Corrections applied:** the load-bearing "calibrate the target, estimate the dynamics" sentence is on **printed page 14** (cites changed from `:14-15` to `:14`, with the NLS/iterative-LS detail on `:15`); page 13 carries only eq (1) and the three-component decomposition. **wp1044 = the RBA MARTIN model reference (the Australian calibration source), NOT FR-BDF wp736** — flagged at every wp1044 mention. The "this is exactly why" causal link is directionally sound.
- **Claim 3 — VAR-expectation vs model-consistent duality.** *Confirmed.* **Corrections applied (§2.5):** the source offers a **three-way** option (VAR / model-consistent / a combination), not a binary; and the `var_expectation_model_*` token is broken by a pypdf line-break artifact ("var_expectation_m odel"), so a naive literal grep can miss it — the operator is present from `ecb_mc_equations.txt:112`. Both notes now appear in §2.5, §4.4, and the roadmap.
- **Claim 4 — distinct INVENTORIES / WEALTH / PROPERTY-income / NFA / WAPRO blocks; WAPRO ≈ E-SAT.** *Partial.* **Corrections applied:** (i) **citation fix** — the PROPERTY block header is at **line 691**, not "~730" (line 730 is inside the body); the other anchors (INVENTORIES 457, NFA 526, WAPRO 910, WEALTH 939) are exact. (ii) **WAPRO is a *subset* of E-SAT, not an equivalence** — WAPRO has no policy reaction function (EA `U2_STN` exogenous) and no foreign-gap block; E-SAT additionally bundles a Taylor rule and US IS/Phillips gaps. The §5 reject for B5 and the catalogue now state "WAPRO ⊂ E-SAT."
- **Claim 5 — every ECB-MC PAC block carries `pac_<block>_pac_growth_neutrality_correction`; AUSPAC has only the `b_PAC_c·dy_bar_gap` analogue.** *Confirmed.* **Corrections applied (§2.7):** "every PAC block" = the **6** genuine `_PAC_PE`/ECM-forward-target blocks (business, consumption, houseprice, labour, property, residential); ECB-MC's TRADE (plain ECM) and consumption-wage `DE_G_C_CER` (model-consistent) are not PAC blocks and correctly lack the term. The consumption analogue is at `au_pac.mod:1427` (not ~1420). AUSPAC has 5 PAC blocks, exactly 1 (consumption) carries the analogue.
- **Claim 6 — ECB-MC's tight core VAR vs AUSPAC's larger all-gaps state.** *Confirmed.* **Corrections applied (§2.2):** the ECB-MC core as *instantiated* is richer than the four prose roles (~12 codes/block: it adds `EHIC`/`ESTN`/`G_EYER` expectation companions + potential-output growth `DE_T_Q_YER_100`); AUSPAC is **not** a per-block 4-role core but **one shared all-gaps state of 26 variables** with per-block subsets (`h_pac_c` loads 19, `h_pac_ib` 15). Framing is now "parsimonious-shared-core (~12) vs broad-all-gaps-shared-state (26)."

Additional cross-cutting note carried from the verifier on Claim 7 (multi-country features): the country trade matrix, country risk-premium spillover, and EA-vs-country two-layer VAR are **N/A** to single-country AUSPAC (foreign side is one exogenous US/world block; AUSPAC's only foreign machinery is a UIP wedge `beta_uip`/`pv_i_uip` and a permanent foreign-price/FX accumulator — not a two-layer or sovereign-spread object). This is reflected in B2's "leave the premium feedback OFF" and the §5 NFA/premium treatment.

No surviving citation in this plan is one the verifiers flagged as wrong: the `ecb-mc.pdf:14` (not :13/:15) split cite, the PROPERTY `:691` (not ~730) anchor, the `au_pac.mod:1427` (not ~1420) consumption line, and the wp1044-is-MARTIN clarification are all applied.
---

## 8. Implementation log (2026-06-05)

Four ranked items were taken from the roadmap. All Dynare 7.0-verified (drivers `dynare/verify_{b1,d1,c1}.m`).

- **D1 — calibrate-target carve-out (the flagship) — DONE** (merge `c8bae62`). Re-pointed the non-mining
  investment PAC target to the structural CES user-cost FOC `ib_hat = rho_ib_aux*ib_hat(-1) +
  (1-rho_ib_aux)*(yhat_nm(-1) - sigma_nm*rKB_hat(-1))` on both the realized (`au_pac.mod`) and belief
  (`aux_business_inv_nm.mod`) sides; regenerated `h_pac_ib_nm` via the validated aux `pac.print` pipeline.
  BK n_exp=5 / max|eig|=1.08731 unchanged, **Q200 neutral (0.00043%)**, monetary investment channel
  **deepened ln_IB -0.50→-0.64 (+27%)**. Resolves factor-demand audit #1. Speeds stay wp1044 (PAC still rejects).
- **B1 — inventories / stockbuilding ECM — DONE** (merge `321e811`). New `iv_gap` AR(1) (rho_iv=0.3278,
  ABS 5206 SA), wired report-only into `yhat_E`/`sd_gap`. Under `eps_iv` every live var = 1.4e-15 → provably
  report-only; live IRFs bit-identical. Promotion into live `yhat_dom` remains the gated next step.
- **C1 — house-price error-correction — DONE** (merge `930487a`). House-price block now error-corrects to its
  fundamental trend with cyclical income + **real-rate** forcing (`lambda_ph=0.1865` t=-4.2, `alpha_ph_r=-0.7537`
  t=-2.6; ABS 6416 RPPI, N=113). **Fixes the 0.98 near-unit-root** (ph_gap now reverts, eigenvalue modulus 0.73,
  Q200=0.000). Reporting-only (ph_gap feeds only MAPI_hat) → live IRFs bit-identical. Engle-Granger long-run
  income loading was insignificant/wrong-signed on the short sample → mean-reversion-to-trend spec; all coeffs verbatim.
- **A1 — `var_expectation_model` PV cross-check — TESTED → DO NOT ADOPT.** On rigorous scoping this is a reject,
  for a structural reason: `pv_yh = (1-beta_c)*yhat_au + beta_c*pv_yh(+1)` (au_pac.mod:1940) is a **model-consistent**
  (full-information) forward jumper feeding *live* consumption (`dln_c_star_bar`) and housing (`dln_ih_star_bar`)
  trends, whereas Dynare's `var_expectation_model` is the **VAR-belief (limited-information)** operator (the same
  machinery PAC beliefs use). They are different objects *by construction* — byte-identical only if a small VAR
  exactly reproduced the full model's reduced form for `yhat_au` (impossible), so the plan's "migrate only if
  byte-clean" gate cannot be met. Adoption would also require **adding a `var_model` block to `au_pac.mod`** (which
  has none — beliefs are frozen h-vectors) purely to make `pv_yh` *less* faithful. **This is a positive validation:**
  AUSPAC's deliberate hybrid — 5 model-consistent PV jumpers (`pv_yh`/`pv_u_gap`/`pv_r_lh_gap`/`pv_i`/`pv_i_uip`) +
  VAR-belief frozen-h PAC factor demands — **matches the ECB-MC authors' own design** (they do not MCE-ify PAC blocks
  and keep PV objects model-consistent). Keep the MCE jumpers. The only genuinely informative variant is **D3**
  (measure how far the frozen-h belief departs from full rationality) on a throwaway diagnostic `.mod` — optional, a
  measurement not a production change.

### 8b. Continuation (2026-06-05): C3, B1-promote, B3

- **C3 — housing-inv deflator ECM, AU-estimated — DONE** (merge `fcc326b`). The `pi_ih` ECM already existed
  with AU-estimated short-run coeffs; the wp1044-calibrated `omega_pih`/`b_ECM_pih` are now AU-estimated
  (two-step Engle-Granger, ABS 5206 IPD, T=184). **`omega_pih` 0.17→0.96** — the dwelling-investment deflator
  tracks the GDP deflator ~1:1 (a_vapq=1.21 t=125), i.e. dwellings are domestically produced, so wp1044's 0.17
  (83% import content) was implausible. `b_ECM_pih` 0.07→0.0080 (t=1.38 weak, verbatim). Reporting-only → live
  IRFs bit-identical; BK n_exp=5 unchanged.
- **B1-promote — inventories now LIVE — DONE** (merge `f5346d4`). Moved `+ (iv_gap - iv_gap(-1))` from the
  report-only `yhat_E` into the live `yhat_dom`. BK n_exp=5 / max|eig|=1.08731 **unchanged** (the procyclical
  accelerator loop adds no explosive root), Q200 neutral. Monetary IRF slightly deeper (ln_Q −0.0919→−0.0937,
  the weak accelerator); **a stockbuilding shock `eps_iv` now raises GDP +0.382% at impact** (correct sign,
  reverts). Inventories are part of live GDP.
- **B3 — housing-wealth → consumption — TESTED → DO NOT WIRE (b_hw=0).** Estimated the wealth-MPC
  (`data/pac_blocks/estimate_housing_wealth_consumption.py`, real consumption growth on Δph_gap(-1) controlling
  for income, ABS 5206 SA, N=112): **`b_hw = −0.0313 (t=−0.74)` — statistically zero AND wrong-signed** (income
  loads strongly, b_y=1.49 t=18.5). After controlling for income, AU consumption has no identifiable housing-wealth
  channel — consistent with the RBA literature and FR-BDF's omission of housing wealth. Adding a wrong-signed
  "wealth" term would be economically perverse and would make `ph_gap` live for a noise coefficient, so per the
  plan's "ship OFF by default" the channel is **not wired** (b_hw=0). Same outcome as several prior AU-rejected
  channels (`lambda_toti=0`, `b_xres=0`). The C1 house-price block is now structurally sound regardless; if a
  housing-wealth channel is ever wanted, the hook is `+ b_hw*(ph_gap(-1)-ph_gap(-2))` in `ln_c_level` (host-only,
  no h_pac regen) — but AU data does not currently support it.

**Session tally:** D1 (live, +27% investment channel), B1 + B1-promote (inventories live), C1 (house-price EC,
fixes 0.98 root), C3 (deflator provenance + omega_pih fix) — all merged & verified. A1 and B3 tested → reject
(both validate AUSPAC/FR-BDF design choices: MCE jumpers, no housing wealth). Every change kept BK n_exp=5.

### 8c. B2 Phase-1 — external position (trade balance + NFA), DONE

- **B2 Phase-1 — trade-balance + NFA-to-GDP reporting block — DONE.** AUSPAC had no external-position
  stock. Added `tb_gap` (trade-balance gap = real net-export volume gaps `w_x*ln_x_level - w_m*ln_m_level`
  + a terms-of-trade revenue term `w_x_res*w_x*pcom_gap`) and `nfa_gdp = nfa_gdp(-1) + tb_gap +
  nfa_reval*(s_gap - s_gap(-1))` (CA flows 1:1 into NFA + FX revaluation). **BK subtlety found & fixed:**
  the *nominal* trade balance (using the permanent I(1) price levels `p_X_level`/`p_M_level`) made `nfa_gdp`
  I(2) → a 6th explosive root (n_exp=6); rebuilding `tb_gap` from STATIONARY objects (volume gaps that
  error-correct + the stationary commodity gap) restored **n_exp=5** and a bounded `nfa_gdp`. Dynare 7.0
  verified: BK n_exp=5 / max|eig|=1.08731 unchanged, monetary IRF bit-identical (reporting-only); a +10%
  commodity boom improves the trade balance +1.85% and lifts NFA/GDP +25.8pp (converged), a monetary
  tightening improves the trade balance +0.06% (imports cool). `nfa_reval=0.45` = RBA-measured net foreign
  currency exposure (structural/accounting input, like the GDP shares; the repo lacks ABS 5352 IIP for a
  proper OLS of the revaluation loading — flagged TODO). **Phase-2 (NFA → country risk premium → i_au) NOT
  wired** — a currency-union sovereign-spread channel with no single-country floating-AUD analogue (BK-risky).
