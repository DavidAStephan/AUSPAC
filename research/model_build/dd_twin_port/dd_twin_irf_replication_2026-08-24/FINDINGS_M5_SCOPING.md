# FINDINGS — M5 §2.1: THE PREREQUISITE TEST FAILS, AND THE MILESTONE RE-SCOPES

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: 7b42b4589b87 | repo-head: ceddde15 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-27 -->

Executes `research/model_build/dd_twin_port/WORKFLOW_dd_twin_M5_QUASI_INDUSTRIES.md` **§2.1**, whose first act is a named
test with a named consequence: *"⛔ **First act: TEST whether `q_market_exag` reconciles with
production's `Q_nm`.** … **If they do not reconcile, that is the finding and M5 re-scopes.**"*

**The test fails, and it fails on its premise rather than on its numbers.** Production has no
`Q_nm` to reconcile against. Nothing was edited; production was read, never run, never written.
**Tree clean at `ceddde15`.**

---

## §0 THE HEADLINE — FOUR RESULTS, AND THE MILESTONE IS SMALLER THAN IT LOOKED

1. ⭑⭑⭑ **`q_market_exag` IS NOT `yhat_nm`'s ACTUAL, BECAUSE PRODUCTION HAS NO ACTUAL.**
   `ln_Q_nm_dem` is an **expenditure identity** (`au_pac.mod:3150/:3152`), not an observed VA
   series, and production's `varobs` list (`:4289`) carries **no** value-added series at all.
   `SCOPING_M4_DATA_SEARCH.md` §2.1's headline — *"It is `yhat_nm`'s actual"* — is **WITHDRAWN**.
2. ⭑⭑⭑ **THREE OF THE OBJECTS THIS MILESTONE WAS SCOPED AROUND ARE MULTIPLIED BY ZERO.**
   `psi_dw = 0`, `kappa_mqc = 0`, `theta_dem = 0` `[stated: compiled model]`. ⇒ **`ph_gap` is not
   needed for `yhat_dw_gap`**, the mining-absorption term vanishes from `yhat_nm_dem`, and the
   demand-EC self-loop vanishes from `dln_Q_nm_dem`. The driver's §2.2 `ph_gap` normalisation
   choice and §3.6's **HD-2 provenance debt are both MOOT for M5.**
3. ⭑⭑ **THE TWO QUASI-INDUSTRIES REDUCE TO EXACTLY ONE BLOCKING OBJECT: `yhat_nm_dem`** — 11
   upstream objects deep, not 13, and none of them a missing series.
4. ⭑⭑⭑ **`AU_G_GAP`'s UNIT QUESTION IS NOW SETTLED, AND THE ANSWER UPHOLDS THE REFUSAL.**
   Production's `b_g_gap` is **FRACTION** and its `g_dem_gap` is **PERCENT**, and production
   mints h off the former and applies it to the latter. **The twin cannot write a faithful live
   law because the two production objects it must match simultaneously are 100× apart.**

⚠ **§0 of the driver was stale on one line and it is corrected here:** repo head is **`ceddde15`**
(the driver's own commit), not `d7b82d99`. Everything else in §0 verified — Check F **PASS**,
`ih` 11.52 / `pQ_nm` 10.58 / `c` 4.59, twin object **FRESH** (`git hash-object` = `7b42b4589b87`).

---

## §1 ⭑⭑⭑ THE TEST §2.1 DEMANDED, AND WHY IT HAS NO NUMERATOR

`SCOPING_M4_DATA_SEARCH.md` §4.2 was careful: it declined to claim the levels reconcile and said
testing it *"is the first act of any port that uses it"*. **The test cannot be run as posed**, and
the reason is the finding.

### 1.1 Production never observes a non-mining VA actual `[stated]`

```
au_pac.mod:4289   varobs yhat_au pi_au i_au yhat_us pi_us pi_w dln_c dln_ib i_10y dy_bar_gap;
```
**No VA series, aggregate or sectoral.** The non-mining-market output object is *constructed*:

```
:3150  dln_Q_nm_dem = w_c*(m_cnr*(dln_c-g_c) + …) + w_ib*m_ib*(…) + w_ih*m_ih*(…) + w_gc*m_g*(…)
                    + w_gi*m_gi*(…) + w_x*(…) - phi_msub*w_m*(…) - theta_dem*yhat_nm_dem(-1)
                    + w_qn_nm*g_qnm;
:3152  ln_Q_nm_dem  = ln_Q_nm_dem(-1) + dln_Q_nm_dem;   // "de-drifted market-DEMAND GDP level"
:3156  yhat_nm_dem  = ln_Q_nm_dem - w_qn_nm*ln_QN_nm - kappa_mqc*qn_m_abs + w_qn_nm*eps_q;
```
⇒ a **weighted sum of expenditure-component growth rates through marginal market-content
coefficients**, error-correcting to a sector potential. Production's own comment at `:3156` calls
it *"market **DEMAND-side** output gap (the behavioural gap)"*.

The neighbouring object `yhat_nm` (`:2278`) is likewise built, not observed — production labels it
*"damped market output-gap proxy (**belief-seam reader only**)"*, driven by `yhat_dom` (`:3110`),
another expenditure sum.

### 1.2 What `division_gva_splits.csv` actually is `[stated]`

Its consumers in this repo are `dynare/forecast/forecast_backtest_divisions.m` and
`dynare/diagnostics/pretest_division_speeds.m` — **the division REPORTING satellite**
(`yhat_cst_rep` / `yhat_gds_rep` / `yhat_svc_rep`, `au_pac.mod:3159-3163`, tagged *report-only*
at `:170-173`). `au_pac.mod` itself reads the file **nowhere**.

⇒ ⭑ **The file is an input to the reporting tilts, whose own adding-up trap `yhat_sat_sum_rep`
(`:173`) is identically zero. It is not, and was never, the actual behind `yhat_nm_dem`.**

### 1.3 ⚖ Verdict on `SCOPING_M4_DATA_SEARCH.md`

| its claim | verdict here |
|---|---|
| `q_market_exag`'s exclusion list matches production's non-mining-market partition | ✅ **STANDS** `[stated: build_division_gva_splits.m header vs :2546]` |
| *"**It is `yhat_nm`'s actual**"* | ⛔ **WITHDRAWN** — production has no actual for it |
| *"the POTENTIAL is the real blocker"* | ⚠ **HALF RIGHT** — the potential blocks, and so does the demand aggregate (§3) |
| *"NOT ONE of the four frozen states is blocked by a missing series"* | ✅ **STANDS, and is now stronger** — §2 removes two more of the objects entirely |

⭑ **The document's own §4.2 is what makes this a clean result rather than an embarrassment: it
pre-registered the untested claim as untested, and the test then killed it.** That is the §0
doctrine working twice in two days.

---

## §2 ⭑⭑⭑ THREE ZEROS, AND WHAT THEY DELETE FROM THE MILESTONE

All three read from the **compiled** model, with production's own assignment comments `[stated]`:

| parameter | value | site | production's own comment |
|---|---:|---|---|
| **`psi_dw`** | **0** | `:1603` | *"0: decouples the realized dwelling gap from `ph_gap`"* |
| **`kappa_mqc`** | **0** | `:1364` | *"RETIRED (the x100 mining-capacity inflation it cancelled is now fixed at source)"* |
| **`theta_dem`** | **0** | `:1367` | *"market demand-to-potential EC speed. CANDIDATE 2026-08-08 (principal-instructed): 0.05 -> 0"* |

**What each deletes:**

```
:2288  yhat_dw_gap = rho_dw*yhat_dw_gap(-1) + psi_dw*ph_gap(-1) + beta_dw_c*yhat_nm_dem(-1) + eps_q_dw;
                                              └──────── ×0 ────────┘
:3156  yhat_nm_dem = ln_Q_nm_dem - w_qn_nm*ln_QN_nm - kappa_mqc*qn_m_abs + w_qn_nm*eps_q;
                                                      └────── ×0 ──────┘
:3150  dln_Q_nm_dem = … - theta_dem*yhat_nm_dem(-1) + w_qn_nm*g_qnm;
                          └────── ×0 ──────┘
```

1. ⭑⭑⭑ **`ph_gap` IS NOT A PREREQUISITE OF THIS MILESTONE.** The driver's §2.2 normalisation
   choice (*"a **choice the twin must make and disclose**"*) and §3.6's **HD-2** debt (*"~40 % of
   the twin's panel would rest on it"*) **do not arise**. ⚠ **Stated precisely: `ph_gap` is dead
   in `yhat_dw_gap` ONLY.** It stays live for housing investment through `a_ih_ph = 0.0434`
   (`:2181`); `b_ph_ih` is separately 0. So HD-2 is a real debt owed by a **later** milestone,
   not by this one.
2. **`qn_m_abs` is entirely dead**: its only reader is `:3156`, at `kappa_mqc = 0`. It drops out
   of `yhat_nm_dem` and takes its own upstream (`ln_QN_m_cyc`) with it.
3. ⭑ **`theta_dem = 0` breaks a SIMULTANEITY.** `dln_Q_nm_dem`'s only self-reference is through
   `theta_dem*yhat_nm_dem(-1)`; at zero, `ln_Q_nm_dem` becomes a **pure forward accumulation of
   expenditure growth**, which is materially easier to port than the fixed point it looks like.

### 2.1 ⛔⛔ AND THE COVERAGE INVENTORY CANNOT SEE ANY OF THIS — CHECK J's CLASS, IN CHECK C

`dd_twin/aux/coverage_inventory.csv` is generated by parsing equation **text**, so its `blocker`
column lists upstream objects whose **compiled coefficient is exactly zero** `[stated]`:

```
yhat_dw_gap   blocker=UPSTREAM:eps_q_dw, ph_gap, yhat_nm_dem      ← ph_gap is ×0
yhat_nm_dem   blocker=UPSTREAM:eps_q, ln_QN_nm, ln_Q_nm_dem, qn_m_abs   ← qn_m_abs is ×0
```

⭑⭑⭑ **Two of the six upstream objects M5 was scoped around are zero-loaded, and the instrument
that produced the work-list reports them as blockers.** This is **production's Check J one level
up again** — Check F asks *"can the state move?"*, and this asks *"does the blocker carry any
weight?"*. **It is recorded, NOT fixed:** the inventory is generated and Check C-ratcheted, and
changing what `blocker` means is a guard change that needs its own pre-registration and negative
control. ⚠ **Anyone reading a `blocker=UPSTREAM:` list must check the coefficients.**

---

## §3 THE RE-SCOPE — WHAT `yhat_nm_dem` ACTUALLY COSTS, MEASURED

After removing the zero-loaded terms, the blocking chain for **both** quasi-industries is:

```
yhat_nmk_gap (:2285)  ← yhat_nm_dem                       [+ eps_nmk]
yhat_dw_gap  (:2288)  ← yhat_nm_dem                       [+ eps_q_dw ;  ph_gap DROPS, psi_dw=0]
  └ yhat_nm_dem (:3156) ← ln_QN_nm , ln_Q_nm_dem          [+ eps_q ;  qn_m_abs DROPS, kappa_mqc=0]
      ├ ln_QN_nm   (:2482) ← ln_K_nm, ln_N_eff, ln_lambdaN, ln_wdr_dd, ln_wdr_cap        (5)
      └ ln_Q_nm_dem(:3152) ← dln_Q_nm_dem (:3150)
                             ← dln_c, dln_ig, dln_k_dw_use, dln_m_e, dln_m_ne, dln_x_ag_use  (6)
```
⇒ **11 upstream objects, 2 equations, 1 shared blocker.** `dln_Q_nm_dem` additionally needs **34
distinct parameters** and `ln_QN_nm` **4** `[stated: parsed from the two RHS]`.

### 3.1 ⭑ THE TWIN IS FURTHER ALONG THAN THE SCOPING SAID — THE SUPPLY SIDE IS PARTLY BUILT

`SCOPING_M4_DATA_SEARCH.md` §2.2 called the twin's potential *"an **aggregate** potential"* and a
sectoral one *"not in the repo"*. **The twin's `AU_YSTAR_L` is production's `ln_QN_nm` CES,
algebraically verbatim** — `dd_twin/blocks/supply.mod:189`, whose own comment says so:

> *"This is `au_pac.mod:2480`'s algebraic form verbatim … written on the RATIO (log K − le)."*

Three differences, all **inputs**, not form `[stated]`: aggregate `AU_K` for `ln_K_nm`; `AU_ELS_L`
for `(ln_N_eff + ln_lambdaN)`; and the `kappa_xq*(…ln_wdr…)` capacity term is absent.

⇒ ⭑⭑ **The sectoral potential is a SECTORAL SPLIT OF CAPITAL AND EFFECTIVE LABOUR plus one
absorption term — not a new production function.** That is a materially smaller job than
"build a supply block", and it is the honest statement of §2.1's *"real blocker"*.

⚠ **NOT claimed:** that the split is cheap, or that `au_ces_sigma`/`au_ces_alpha` equal
production's `sigma_nm`/`alpha_nm`. **Neither was measured here.**

### 3.2 ⭑ AND THE DEMAND SIDE HAS A SKELETON ALREADY

The joint model carries a full expenditure GDP and a live gap identity `[stated]`:
```
consumption_joint.mod:1359  AU_YER  = AU_HH_COR + AU_IB_M + AU_IB_NM + AU_IH + AU_X - AU_M + AU_G + AU_REST_DEM + res_AU_YER;
consumption_joint.mod:1365  AU_Y_GAP = log(AU_YER) - AU_YSTAR_L + res_AU_Y_GAP;
```
⇒ `AU_Y_GAP` is the **aggregate** analogue of `yhat_nm_dem` — same construction, no market-content
weighting, no sector split. **That is exactly the disclosed `UP-yhat_nm` substitution**, and
`ln_Q_nm_dem` is what replaces it: the same components through `m_cnr / m_ib / m_ih / m_g / m_gi /
m_xoth / phi_msub …`.

⛔ **THIS IS NOT A LICENCE TO WRITE THE LIVE LAWS WITH `AU_Y_GAP`.** §7 of the standing programme
is explicit — a missing object is a blocker and the block stops; it does not get a proxy. The two
quasi-industry ports **STOP**, and this document is the written search §7 requires.

### 3.3 ⚠ A UNIT TRAP FOR WHOEVER BUILDS IT — MEASURED, AND IT IS NOT AN ERROR

`yhat_nm_dem` is a **CONTRIBUTION**, not a sector gap: every consumer divides it by `w_qn_nm`
(`:2121`, `:2199`, `:2279`, `:3008`) and `ln_Q` adds it **undivided** (`:2552`). `b_yhat_nm` is a
**sector gap**: `:2103` multiplies it by `(w_qn_nm + w_qn_ag)` and `:2106` by `w_okun_nm`.

⇒ **Production applies the same `beta_nmk_c = 0.12` and `beta_nmk_xed = 0.08` to `b_yhat_nm`
(sector gap, `:2090`) and to `yhat_nm_dem` (contribution ≈ `w_qn_nm` × sector gap = **0.583×**,
`:2285`).** The live channel is therefore ~0.583× the belief one **by construction**.
⚠ **NOT called a defect** — the belief VAR is an estimated ESAT-BVAR whose coefficients absorb
their regressors' scale. **It is recorded so the port reproduces it rather than "correcting" it.**
⭑ It is also the driver's own §6.5 trap live: `yhat_us` enters `:2285` **contemporaneously** and
`:2090` **lagged**. **Both confirmed by reading both.**

---

## §4 ⭑⭑⭑ `AU_G_GAP` — THE UNIT QUESTION IS SETTLED, AND THE REFUSAL IS UPHELD

The driver called this *"a good warm-up … a written scoping answer, not a guess made mid-step"*
(§2.3). It is answered. **The answer is that the port must still stop, for a better reason.**

### 4.1 The two objects, and their units, measured

| object | unit | how it is established |
|---|---|---|
| `g_dem_gap` (`:2645`) | ⭑ **PERCENT** | cumulates `(dln_g − g_g)`; `g_g = g_y = 0.75` (`:1194`, `:1201`) and `:1981` declares `log_trend_var(log_growth_factor = g_y) LT_Y`, so every `LT_Y`-deflated `ln_*` is a **100×log** level. `pi_ss_au = 0.625` sits in the same class. `[stated]` |
| `b_g_gap` (`:2078`) | ⭑ **FRACTION** | **measured, §4.2** |

⭑ **The twin's own code already adjudicated the first half, and independently**:
`dd_twin/blocks/fiscal.mod:94` — *"`g_g` 0.75 -> `au_g_g`, the explicit drift (**%/q, /100 in the
fraction host**)"* — and `:97` writes the visible bridge `diff(log(AU_G)) = au_g_g/100 + …`.

### 4.2 ⭑ HOW `b_g_gap`'s SCALE WAS MEASURED — an h-ratio test, not an assertion

`b_g_gap` reaches the PAC target only through `b_yhat_nm` (`phi_g_belief`); `b_yhat_us` reaches it
the same way (`delta`) plus two side paths. Comparing the two discounted chains against
production's own frozen literals `[stated: compiled values]`:

| | |
|---|---|
| predicted `h(g_gap)/h(yhat_us)` ≈ `[φ_g/(1−ρ_g)] / [δ/(1−λ_us)]` = `[0.0284/0.2601]/[0.0033/0.1046]` | **3.46** |
| measured `0.00080576 / 0.00107905` | **0.747** |
| **discrepancy** | **×4.6** |

⇒ **`b_g_gap` and `b_yhat_us` are on the SAME scale.** `b_yhat_us` is **FRACTION** `[stated:
au_pac.mod:3085 writes the visible 100*yhat_us; check_belief_fidelity.py's own derivation]`
⇒ **`b_g_gap` is FRACTION.**

⚠⚠ **STATED LIMIT: this is a ~5×-accurate instrument used to separate 1× from 100×.** The
approximation drops the discount factor and `b_yhat_us`'s two extra paths (`psi_qm_wd_belief` into
`b_q_m_gap`, `beta_nmk_xed` into `b_yhat_nmk_gap`), **both of which push the ratio the way the
residual ×4.6 points**. It is a legitimate reading at 20× the instrument's slop and **would not
be** at 3×.

### 4.3 ⛔⛔ THE CONSEQUENCE — THE SEAM IS IN PRODUCTION, AND THE TWIN CANNOT CHOOSE AROUND IT

```
:2078   b_g_gap = rho_g_belief*b_g_gap(-1) + eps_g;            ← FRACTION.  h is MINTED off this
:2127   … + h_pac_c_var_g_gap_lag_1 * g_dem_gap(-1);           ← PERCENT.   h is APPLIED to this
```
⇒ **Production mints the `g_gap` loading off a FRACTION belief state and applies it to a PERCENT
live state.** Whatever the twin writes, it can match one or the other, **not both**:

* match `g_dem_gap` (percent) ⇒ the twin's `AU_G_GAP` stops matching production's `b_g_gap`, which
  is what `belief_core_eqns.inc`'s `AU_Y_GAP` law and Check B's (correctly bridge-free) `g_gap`
  comparison both read;
* match `b_g_gap` (fraction — what `belief_core_dbase.m:39-46` already builds, and what
  `belief_core_decl.inc:35` labels) ⇒ the live law is **not** production's `:2645`.

⭑⭑⭑ **THAT IS A SHARPER RESULT THAN "units unsettled", and it INVERTS the reason.**
`FINDINGS_M4_STEP_C.md` §4.2 refused because *writing the law means CHOOSING a bridge*. **The
finding is that no choice is faithful, because the incommensurability is between two PRODUCTION
objects, not between production and the twin.** Production is READ-ONLY: this is **reported, not
repaired**, and it is not this project's to rule on.

⇒ ⛔ **`AU_G_GAP` STAYS FROZEN. Check F's verdict text is updated to carry the measured reason;
its SHARE lines are untouched.**

### 4.4 ⚠ WHAT I CHECKED AND DID **NOT** FIND — recorded because I expected to find it

I pursued the hypothesis that **Check B is missing a `g_gap` bridge**, the documented
`yhat_us`/`s_gap` compensating-pair class (`check_belief_fidelity.py:186-207`), and derived the
entry it would need (`('x0.01', 0.01)` — twin FRACTION vs production PERCENT, the `pcom_bar`
direction, not the `s_gap` one). ⭑ **§4.2's measurement refuted it: production's `b_g_gap` is
fraction, the twin's `AU_G_GAP` is fraction, and Check B's absence of a bridge is CORRECT.**
⭑ The `~1.28` ratios that first looked like a signal are a **block-wide common factor** — `c`
shows 1.27–1.29 on `AU_DPCOM`, `AU_QM_GAP`, `AU_S_GAP`, `AU_YHAT_DW_GAP`, `AU_YHAT_US` and
`AU_Y_GAP` alike. **A per-state reading of a block-wide number would have manufactured a 100×
"defect" and a compensating pair to fix it — the exact error the pair doctrine exists to prevent.**

---

## §5 WHAT THIS MILESTONE SHOULD DO NEXT — ordered, with the measured reason

1. ⭑⭑⭑ **THE SECTORAL SPLIT OF `AU_K` AND `AU_ELS_L`** (§3.1). The CES is already production's;
   what is missing is `ln_K_nm` / `ln_N_eff` / `ln_lambdaN` and the `kappa_xq` capacity term.
   This is the standing programme's §6 item 1, correctly identified by the driver — **but it is a
   split, not a build.**
2. **`ln_Q_nm_dem`** (§3.2) — the twin's expenditure components already sum to `AU_YER`; the port
   re-weights them by production's marginal market-content coefficients. `theta_dem = 0` removes
   the self-reference. ⚠ Six components are absent (`dln_ig`, `dln_k_dw_use`, `dln_m_e`,
   `dln_m_ne`, `dln_x_ag_use`, and `dln_c` as a growth object).
3. **Then, and only then, `:2285` / `:2288` verbatim** — two lines, with `psi_dw*ph_gap(-1)`
   present-and-zero, `yhat_us` **contemporaneous**, and §3.3's contribution-vs-sector-gap unit
   read from the equation rather than assumed.
4. ⛔ **`AU_G_GAP` — CLOSED for the port** (§4). Reopening it needs a ruling about production, not
   a twin edit.
5. ⛔ **`AU_PI_M`** — unchanged; §1.-180's provenance ruling stands.

---

## §6 WHAT THIS DOCUMENT DOES **NOT** CLAIM
1. ⛔ **It does not claim the quasi-industries are now cheap.** Eleven upstream objects, two
   equations and 38 parameters remain; **no effort estimate is offered, because none was measured.**
2. ⛔ **It does not claim `AU_YSTAR_L` reproduces `ln_QN_nm`.** The algebraic **form** is verbatim
   `[stated]`; the **inputs differ**.
   ⭑ **AMENDED 2026-08-27, SAME DAY, BY MEASUREMENT (M5 STEP A):** the coefficient half of this
   caveat is now **resolved and withdrawn** — `au_ces_sigma` and `au_ces_alpha` are assigned from
   `C.sigma_nm` / `C.alpha_nm` (`supply.m:33-34`, via `supply_calib.mat`) and equal production's
   **0.5366 / 0.35 exactly** `[stated]`. So the twin's CES and production's `ln_QN_nm` are the
   **same function**, and §3.1's "the inputs differ" is the whole of the gap. The **input** half
   of the caveat stands: `AU_QN_NM_L` is built on the twin's own capital and labour, and no
   production run exists to compare paths against.
3. ⛔ **It does not claim production is defective.** §4.3 reports an incommensurability between two
   production objects. Production is read-only and the ruling is not this project's.
4. ⛔ **It does not re-open P69's dwelling-deflator refusal**, and it does not retire **HD-2** —
   §2 shows only that HD-2 is not owed by *this* milestone.
5. ⛔ **It changes no model file, re-pins no ratchet, and moves no IRF.**

## §7 NON-NEGOTIABLES OBSERVED
Production (`dynare/`) **READ-ONLY, never run, never written** — every production value here is
from `model_facts.py` (the compiled object) or a cited `au_pac.mod` line. **No re-estimation.**
**No object substituted for a missing one** — §3.2 is that rule applied to `AU_Y_GAP`, and
refusing it is the point. Neither `TOTALGAP` nor `INSIDE` re-pinned; Check F's SHARE lines
untouched. Claims marked `[stated]` / `[inferred]`. **A hypothesis I pursued and my own
measurement refuted is recorded in full (§4.4), not deleted.** Nothing committed; tree left for
the principal.
