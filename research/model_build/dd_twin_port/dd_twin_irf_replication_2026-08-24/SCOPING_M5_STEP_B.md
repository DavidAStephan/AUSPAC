# SCOPING — M5 STEP B: `ln_Q_nm_dem` TERM BY TERM, AND WHY B AND C ARE **ONE** STEP

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: f291f1c96d92 | repo-head: ceddde15 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-27 -->

Scopes `FINDINGS_M5_SCOPING.md` §5 item 2, following M5 STEP A. Required by the standing
programme's **P3.b stop rule** — *"If an object cannot be written, that is a blocker and the block
**stops**"* — which cannot be applied until the objects are enumerated and **weighed**.
Production READ-ONLY, never run, never written. **Nothing was edited by this document.**

---

## §0 THE HEADLINE — THREE RESULTS, AND ONE RE-ORDERS THE PROGRAMME

⚠ **THIS DOCUMENT ARGUES WITH ITSELF, DELIBERATELY.** §3 and §4 were written from a first pass
that called the import term a 23 % adjudication and government investment a hard `DATA:` blocker.
**§3.1–3.2 and §4.1 refuted both, within the hour, using the searches the document itself
demanded.** The superseded claims are left standing above their refutations rather than quietly
edited out — the register's own convention, and the only way the reader can see which way the
evidence actually moved.

1. ⭑⭑⭑ **STEP B AND STEP C ARE NOT SEPARABLE.** `dln_Q_nm_dem` reads `dln_k_dw_use`, and
   `dln_k_dw_use = dln_k_dw + chi_csup*(yhat_dw_gap − yhat_dw_gap(-1))` at **`chi_csup = 1`**
   (`au_pac.mod:2527`) — so `ln_Q_nm_dem` reads **`yhat_dw_gap`**, which is one of the two frozen
   states STEP C exists to un-freeze, which itself reads `yhat_nm_dem`, which reads
   `ln_Q_nm_dem`. **A closed loop.** `FINDINGS_M5_SCOPING.md` §5 ordered them B *then* C; the
   measurement says they are **one simultaneous block** and must be pre-registered together.
   ⭑ *This is the standing programme's own §6 warning arriving concretely: a macro model is not a
   DAG.*
2. ⭑⭑⭑ **ONE TERM OF `dln_Q_nm_dem` CANCELS TO EXACTLY ZERO.** `phi_mcapex_dom` and `m_ib` are
   the **same number to every printed digit — 0.625309159306, byte-equal in the compiled object**
   `[stated]`, so the C4 mining-capex domestic-content **add-back exactly annihilates the
   subtraction it offsets** and `dln_ib_m` drops out of the equation entirely. **Check J's class,
   in the equation this step must port.**
3. ⭑⭑⭑ **NOT ONE TERM IS BLOCKED BY A MISSING SERIES.** The raw absent share is 35.7 %, and §2
   and §4.1 dissolve almost all of it: `yhat_ag_gap` is a **pure acyclical AR(1)** needing no
   data, `b_xres = 0` collapses the resource-export leg onto two states the twin already carries,
   `dln_k_dw` builds from `AU_IH` alone, and **government investment — which this document first
   called a hard `DATA:` blocker — is `abs_5206_vol.csv` column 114, sitting in the repo, SA,
   quarterly, to 2026Q1 (§4.1).** What remains is **one adjudication** (the 23 % import fold, §3)
   and **one loop** (§0.1) — neither of them a missing series.
   ⛔ *That makes THREE absence claims in two sessions dissolved by a search. §4.1.*
   ⭑⭑⭑ **AND §3 COLLAPSED TOO: the 23 % import term is EXACTLY portable onto the twin's aggregate
   `AU_M` via production's own identity `:2988`, leaving 1.1 %.** After §2, §3 and §4.1, what is
   left of the original 35.7 % "absent" share is **~1.1 % genuinely missing** and **~5 % circular**.

---

## §1 THE EQUATION, WEIGHED TERM BY TERM

`au_pac.mod:3150`, with every weight read from the **compiled** model `[stated]`. `theta_dem = 0`
already removes the `−theta_dem*yhat_nm_dem(-1)` self-reference (`FINDINGS_M5_SCOPING.md` §2).

| term | multiplies | weight | verdict |
|---|---|---:|---|
| `w_c*m_cnr` | `dln_c − g_c` | **+0.320976** | ✅ **PORTABLE** — `AU_HH_COR` |
| `w_ib*m_ib` | `dln_ib − g_ib` | **+0.081290** | ✅ **PORTABLE** — `AU_IB` |
| `w_x*m_xoth` | `dln_x − g_x` | **+0.161404** | ✅ **PORTABLE** — `AU_X` |
| `w_gc*m_g` | `dln_g − g_g` | **+0.062177** | ✅ **PORTABLE** — `AU_G` |
| `w_ih*m_ih` | `dln_ih − g_ih` | **+0.046018** | ✅ **PORTABLE** — `AU_IH` |
| net mining capex | `dln_ib_m` | ⭑ **+0.000000** | ⭑ **CANCELS EXACTLY** — §0.2 |
| `w_x*w_x_res*(m_xres−m_xoth)` | `dln_x_res_use` | −0.060539 | ✅ **PORTABLE** — §2.2 |
| `w_c*s_crent*(m_crent−m_cnr)` | `dln_k_dw_use` | −0.052622 | ⚠ **HALF PORTABLE, HALF CIRCULAR** — §2.1 |
| `w_x*w_x_ag_val*(m_xag−m_xoth)` | `dln_x_ag_use` | −0.003170 | ✅ **PORTABLE** — §2.3 |
| `−phi_msub*w_m*w_m_ne` | `dln_m_ne − iad` | ⚠ **−0.218500** | ⚠ **INHERITED FOLD** — §3 |
| `−phi_msub*w_m*w_m_e` | `dln_m_e − iad_e` | ⚠ −0.011500 | ⚠ **INHERITED FOLD** — §3 |
| `w_qn_nm*g_qnm` | (constant) | — | ✅ parameters only |

**Gross |weight|: 1.0457. Objects the twin holds today: 0.6719 (64.3 %). Absent as written:
0.3738 (35.7 %).** §2 is what turns most of that second number into work rather than a wall.

---

## §2 ⭑⭑ THREE "ABSENT" OBJECTS THAT ARE NOT ABSENT — EACH CHECKED, NOT ASSUMED

### 2.1 `dln_k_dw_use` (−0.0526) — the non-circular half is one line
```
:2525  dln_k_dw     = (1-delta_h-g_y/100)*dln_k_dw(-1) + (delta_h+g_y/100)*(dln_ih - g_ih);
:2527  dln_k_dw_use = dln_k_dw + chi_csup*(yhat_dw_gap - yhat_dw_gap(-1));       chi_csup = 1
```
`dln_k_dw` needs **`dln_ih` alone** — the twin has `AU_IH`, and `delta_h = 0.00718` is already
live as `au_delta_h`. **Portable today.** ⛔ The `chi_csup` half reads `yhat_dw_gap` and **is §0.1's
loop.**

### 2.2 `dln_x_res_use` (−0.0605) — `b_xres = 0` collapses it onto two states the twin has
```
:2976  dln_x_res_cap = eta_xm*(ln_QN_m - ln_QN_m(-1) - g_qm) + b_xres*s_gap;     b_xres = 0, eta_xm = 1
:2979  dln_x_res_use = dln_x_res_cap + chi_xsup*eta_xm*(q_m_gap - q_m_gap(-1))
                       - chi_xdd*xdd_absm/(mn_xres_c*w_x*w_x_res);               chi_xsup = chi_xdd = 1
```
⭑ With `b_xres = 0` and `eta_xm = chi_xsup = chi_xdd = 1` this is, in twin objects:
`diff(AU_QNM_CYC) + diff(AU_QM_GAP) − AU_XDD/(mn_xres_c*w_x*w_x_res)` — and
`ln_QN_m − ln_QN_m(-1) − g_qm` **is** `diff(ln_QN_m_cyc)` (`:2464`), which is what `AU_QNM_CYC`
carries. **All three states exist.** ⚠ **One caveat, stated:** `AU_XDD` is itself a `PARTIAL` port
of `xdd_absm` — `exports.mod:155-157` discloses the IG / `k_dw_use` / `x_res` / `x_ag` sub-terms as
absent — so this leg inherits that, and it is **the same fold §3 adjudicates.**

### 2.3 `dln_x_ag_use` (−0.0032) — the agriculture gap is a pure AR(1) and needs no data
```
:2510  yhat_ag_gap  = rho_ag*yhat_ag_gap(-1) + eps_ag;     rho_ag = 0.6766
:2984  dln_x_ag_use = chi_xagcap*dln_x_ag_cap + chi_xag*eta_xag*(yhat_ag_gap - yhat_ag_gap(-1));
```
⭑⭑ Production's own comment: *"GRAIN/weather gap (rainfall-driven, **ACYCLICAL**)"*. It is a
**pure AR(1) driven by its own shock** — no cross-state loading, no data series. The twin already
builds three states this way (`belief_core_dbase.m`'s "its OWN PORTED LAW run on observed
forcing"). ⚠ `dln_x_ag_cap` is **not** yet checked and is the remaining piece of this leg.

---

## §3 THE IMPORT TERM — CLAIMED 23 % AND AN ADJUDICATION; **MEASURED 1.1 %**

`phi_msub = 1`, `beta_m_ne = beta_m_e = 1`, `w_m_ne = 0.95`, `w_m_e = 0.05` `[stated]`, so the
term is `−w_m*(0.95*(dln_m_ne − iad) + 0.05*(dln_m_e − iad_e))`.

**The twin has no `m_e`/`m_ne` split — and that is already a landed, disclosed convention, not a
new gap.** `imports.mod:157` ports production's `:3016` under the header *"production's import ECM
(:3016), fraction/q, **energy sub-block folded**"*, and `AU_IAD_L` is the twin's port of
production's `ln_d_iad_ne` (`build_dbase.m:610`).

### 3.1 ⭑⭑⭑ THE TERM COLLAPSES ONTO AGGREGATE IMPORTS **EXACTLY**, BY PRODUCTION'S OWN IDENTITY

`au_pac.mod:2988` is an **exact accounting identity** `[stated]`:
```
dln_m = w_m_ne*dln_m_ne + w_m_e*dln_m_e + g_m;   // "Composite import growth (GDP identity)"
```
With `beta_m_ne = beta_m_e = 1`, substitute it into the import term:
```
 -phi_msub*w_m*( w_m_ne*(dln_m_ne - iad) + w_m_e*(dln_m_e - iad_e) )
= -phi_msub*w_m*( (w_m_ne*dln_m_ne + w_m_e*dln_m_e) - (w_m_ne*iad + w_m_e*iad_e) )
= -phi_msub*w_m*( (dln_m - g_m)                      - (w_m_ne*iad + w_m_e*iad_e) )
```
⭑⭑⭑ **NO APPROXIMATION — an identity substitution.** The twin has `dln_m` (`diff(log(AU_M))`) and
`g_m`. **The 0.2185 non-energy leg is EXACTLY portable**, and what is actually missing shrinks to
the **`iad_e` half of one composite**, weighted `w_m*w_m_e = 0.0115` — and even that is only the
*difference* between `iad_e` and the `iad` the twin already carries, not the whole leg.

⇒ **§3's adjudication collapses from 23 % to 1.1 %.**

### 3.2 ⭑⭑ AND PRODUCTION NEVER OBSERVED `m_ne` SEPARATELY EITHER

`data/pac_blocks/estimate_trade_imports.m:7-9`, production's own estimator, verbatim:

> *"Since 95 % of imports are non-energy (`w_m_ne=0.95`), **we estimate the aggregate imports OLS
> and use the result for the non-energy block**. Energy block keeps wp1044 calibration
> (`b0_m_e=0.11, b1_m_e=0.38, beta_m_e=1.0, gamma_m_e=-0.19`)."* **[superseded]**

⚠ **THE QUOTE ABOVE CARRIES A STALE PARAMETER NAME, AND CHECK R CAUGHT IT.** `gamma_m_ne` and
`gamma_m_e` **do not exist in the compiled model** `[stated: model_facts.py]`; the live names are
**`gamma_m_pne` = −0.8615** and **`gamma_m_pe` = −0.19**. The quoted `−0.19` matches `gamma_m_pe`
exactly, so this is a **rename that production's own estimator prose never followed** — the
project's documented staleness failure mode, inside `data/pac_blocks/`. Quoted verbatim here
because it is a quotation, flagged because it is stale, and pinned in `claim_names_pin.txt` on
exactly that ground.

⇒ **`b0_m_ne`/`b1_m_ne`/`beta_m_ne`/the relative-price coefficient are fitted on AGGREGATE
imports**, and the energy
block is **calibrated from wp1044, never estimated** `[stated]`. So the twin's *"energy sub-block
folded"* (`imports.mod:157`) is **not a degradation of something production measured** — it is the
same aggregation production made in its own estimation, arriving one equation later.
⭑ **This is `FINDINGS_M5_SCOPING.md` §1's lesson again: an object that looks disaggregated in the
`.mod` can be aggregate in the estimator that produced it. Read the estimator, not the equation.**

⛔⛔ **AND I MADE THE SAME MISTAKE TWICE IN THIS SECTION — THE SECOND TIME CHECK G CAUGHT IT.**
This paragraph first read *"a LIVE DEFECT IN PRODUCTION"*, on the strength of the same estimator
file's note that `b1_m_e` *"is compiled at +0.38 in au_pac.mod:1846 … but wp1044 Table 3.8.7 gives
beta1 = −0.38. A damping term compiled as amplifying changes the energy block's cumulative
response by ~2.2x."* **THAT CLAIM IS WITHDRAWN. It is false against the compiled model**
`[stated: model_facts.py]`:

```
b1_m_e  parameter #232   value -0.38 (compiled)   assigned dynare/au_pac.mod:1748
```

**`b1_m_e = −0.38`, matching wp1044. Production already fixed it** — and the note's own citation
has rotted too: `au_pac.mod:1846` is now `eps_iv`, not a parameter assignment. ⇒ **the defect is
not in production; it is in `data/pac_blocks/estimate_trade_imports.m`'s comment**, which records
a bug that has since been repaired without the comment being updated.

⭑⭑⭑ **THE LESSON IS SHARPER THAN THE FINDING.** Two paragraphs above I flagged this very file for
carrying **stale parameter NAMES** — and then quoted a **stale VALUE** out of it without applying
the same scepticism. **CLAUDE.md's taxonomy says model state is never established by prose, and
`data/pac_blocks/` is prose.** Check G blocked the commit on exactly this line; the quotation is
kept verbatim and marked `[superseded]`, because the *quotation* is accurate and it is the *claim
built on it* that was wrong.

### 3.3 ⚖ WHAT IS LEFT TO ADJUDICATE
Only the **1.1 %** `iad_e` residue, and the honest options are now cheap either way: build an
energy import-content index, or carry `iad` for both and record 1.1 % against the equation.
⛔ **The energy-import VOLUME series does not exist in the repo** — swept: `abs_5206_vol.csv`
carries only `Imports of goods and services` (total), and no `data/*.csv` has a fuel/petroleum
import volume column `[stated]`. `data/import_content_au.csv` has `mu_energy`/`mu_nonenergy`, which
are **content coefficients, not volumes**. ⭑ **That is a written search, and it is the one place in
this equation where a `DATA:` row might genuinely be earned** — at 1.1 %.

---

## §4 GOVERNMENT INVESTMENT (+0.0275, 2.7 %) — CLAIMED A HARD BLOCKER, **REFUTED BY §4.1**

```
:3102  dln_ig = g_g + rho_ig*(dln_ig(-1) - g_g) + b_ig*(ln_QN_g_target(-1) - ln_IG(-1)) + eps_ig;
```
The twin carries **no** government-investment series `[stated: no `*IG*` name in the twin object]`,
and this is **already documented, independently, by the block that would own it** —
`fiscal_block_report.txt`: *"⚠ **PUBLIC INVESTMENT IS NOT SEPARATELY IDENTIFIED** — the remainder
is far too small to contain it, so it already sits inside one of the investment series. Disclosed
rather than double-counted, which is why this block ships CONSUMPTION only."*

### 4.1 ⭑⭑⭑ THE SEARCH WAS DONE, AND THE BLOCKER DISSOLVED — FOR THE THIRD TIME IN TWO SESSIONS

**This section first read "a genuine `DATA:`-class blocker". It was wrong, and the search this
document itself demanded is what refuted it — within the hour.** `[stated]`

| | |
|---|---|
| **series** | `data/abs_rba/abs_5206_vol.csv`, **column 114** |
| **descriptor** | `General government ;  Gross fixed capital formation ;` |
| **type / unit / freq** | **Seasonally Adjusted** · **$ Millions** (chain volume) · **Quarter** |
| **coverage** | **276 obs, reaching 2026Q1** — the twin's panel ends 2026Q1 |
| **verdict** | ✅ **AVAILABLE.** Not a `DATA:` blocker. |

⭑⭑ **AND THE WEIGHT ITSELF IDENTIFIES WHICH AGGREGATE PRODUCTION MEANS** — a checkable
disambiguation rather than a guess. At 2026Q1, against SA GDP of $695,945m:

| candidate | col | share of GDP | vs production's `w_gi = 0.04` |
|---|---:|---:|---|
| **General government** GFCF | **114** | **0.0396** | ⭑ **matches** |
| `Public` GFCF (incl. public corporations) | 115 | 0.0558 | 40 % too big |

⇒ **col 114, General government.** ⚠ Both candidates are `Seasonally Adjusted`; the file also
carries `Trend` and `Original` blocks of the same descriptor (cols 33 and 197), and selecting the
wrong one is **this repo's documented Trend-vs-SA bug class** — which is why
`build_division_gva_splits.m` asserts on descriptor **+** series type **+** unit, and why any
builder for this series must do the same.

⛔⛔ **HOW I NEARLY GOT THIS WRONG, RECORDED.** `fiscal_block_report.txt` says *"PUBLIC INVESTMENT
IS NOT SEPARATELY IDENTIFIED"*, and I read it as a statement about **data availability**. It is
not — it is a statement about the twin's **demand decomposition**, that the `AU_REST_DEM`
remainder is too small to contain public investment, so it must already sit inside an existing
investment series. **A disclosure about one thing carried as an absence about another** — the
exact shape of `SCOPING_M4_DATA_SEARCH.md` §2.1's `q_market_exag` error, and of
`frozen_states_pin.txt`'s house-price error, **both from the previous session.**
⭑ *Three absence claims in two sessions, all three dissolved by a search, all three about a series
sitting in a file the repo already held. `ls data/` before writing `DATA:` is not a slogan.*

⚠ **What remains real here is a MODELLING question, not a data one:** the twin's existing
investment aggregates may already contain public GFCF (that is what the fiscal block's remainder
arithmetic implies), so adding `dln_ig` as a separate term risks **double-counting**. **That is
the thing to check before building** — and it is a different, cheaper problem than a missing
series.

---

## §4.2 ⭑⭑⭑ PRODUCTION ROUTES PUBLIC GFCF **THREE WAYS, ON TWO AXES** — raised by the principal

*"Isn't public GFCF part of non-market industry GVA, at least in a mapping sense?"* — the question
is right, and production's answer is a **split**, not a yes or no. Every value compiled `[stated]`:

| # | axis | route | coefficient |
|---|---|---|---:|
| **1** | **DEMAND** — whose output is bought | `dln_ig` → `dln_Q_nm_dem` (`:3150`) | `w_gi*m_gi` = 0.04 × **0.6866** = **0.0275** |
| **2** | **DEMAND** — non-market slice of the same dollar | `dln_ig` → `ln_QN_g` (`:2435`) | `w_gi*n_gi` = 0.04 × **0.0192** |
| **3** | ⭑ **SUPPLY** — the capital it creates | `dln_ig` → `dln_k_g` (`:2429`) → `ln_K_g` (`:2431`) → **`ln_QN_nmk`** (`:2493`) | `kappa_qk_g` = **0.1079** |

⇒ **AS AN EXPENDITURE FLOW, PUBLIC GFCF IS MOSTLY *MARKET* VA, NOT NON-MARKET.** `m_gi = 0.6866`
is the *"market VA content of GENERAL-GOVERNMENT GFCF"* (`:1502`, DERIVED from the I-O bridge), and
the non-market content of the same dollar is **`n_gi = 0.0192`** — *"its own I-O column"* (`:1645`).
Building a school is overwhelmingly a **purchase from the construction industry**.
⇒ ⭑ **AS A CAPITAL STOCK, THE PRINCIPAL'S MAPPING IS EXACTLY RIGHT AND PRODUCTION CARRIES IT**:
`ln_QN_nmk = kappa_qk_g*ln_K_g(-1) + …` — **public capital is the driver of non-market POTENTIAL
output.** The link is real; it runs through the stock, not the flow.

⭑⭑ **THE CONTRAST WITH GOVERNMENT *CONSUMPTION* IS THE PROOF THAT THIS IS DELIBERATE**, and it
runs the other way: `m_g = 0.3109` market content against `w_nm_g = 0.5771` non-market
(`:1501`/`:1640`). **Government consumption is mostly its own wages ⇒ mostly non-market GVA.
Government investment is mostly buying things ⇒ mostly market GVA.** Production has the asymmetry
and it is the right economics.

### 4.3 ⛔ WHAT THIS CHANGES FOR THE TWIN — TWO CONSEQUENCES, ONE OF THEM NEW

1. **`FINDINGS_M5_GOVT_INVESTMENT.md` §3 STANDS, and is now better grounded.** Route 1 is a
   *demand-content* term on a different axis from the GVA partition, so adding it double-counts
   nothing in `AU_IB_*`. ⚠ **But it is ONE OF THREE**: routes 2 and 3 land in the **non-market
   block the twin does not have** — and `AU_YHAT_NMK_GAP` is one of the four frozen states. **So
   public investment's supply-side effect is part of the SAME M5 quasi-industry work**, not a
   separate item. The twin carries **no public-capital stock and no non-market potential object of
   any name** — the only non-market name in its object is the frozen `AU_YHAT_NMK_GAP` itself
   `[stated: twin object]`.
2. ⭑⭑⭑ **NEW, AND IT IS A FIDELITY GAP IN THE TWIN'S FISCAL BLOCK.** `chi_gnmk = 1`, so
   `ln_QN_gc_target` (`:3096`) cumulates **`dln_y_star_nmk` — NON-MARKET potential — at FULL
   weight**, and the `(1-chi_gnmk)*dln_y_star` leg is **multiplied by zero**. The twin's
   fiscal target equation reads **`AU_YSTAR_L`, the AGGREGATE potential** (`fiscal.mod:108`), and P66's
   comment says only *"potential output"* — **the non-market specificity was lost, undisclosed.**
   ⚠ **Bounded, not fatal:** `dln_y_star_nmk` (`:2427`) is `kappa_qk_g` public-capital growth plus
   `(1-kappa_qk_g)` aggregate potential, so at `kappa_qk_g = 0.1079` the twin's stand-in is
   **~89 % right** — but the missing 11 % **is exactly the `ln_K_g` channel**, i.e. the feedback
   from public investment to government spending. **Recorded here; not fixed, and not this step.**

## §5 ⚖ WHAT THIS MEANS FOR THE NEXT STEP

| | share of gross |weight| |
|---|---:|
| ✅ portable today (incl. §2's three) | **~69 %** |
| ⭑ cancels exactly | 0 % |
| ⚠ circular with STEP C (`chi_csup` half) | ~5 % |
| ✅ import term — **collapses onto `AU_M` exactly** by `:2988` (§3.1) | 22 % |
| ⚠ `iad_e` residue — the only thing left to adjudicate (§3.3) | **1.1 %** |
| ✅ **govt investment — search DONE, series FOUND** (§4.1) | 2.7 % |

**Recommended order, revised by measurement:**
1. ✅ **DONE IN §4.1 — the series exists** (`abs_5206_vol.csv` col 114, SA, quarterly, to 2026Q1).
   What is left is a **double-counting check**, not a search: verify whether public GFCF already
   sits inside `AU_IB_NM`/`AU_IB_M` before adding a separate `dln_ig` term.
2. ⭑ **Put §3.3's `iad_e` question to the principal — it is now 1.1 %, not 23 %.** §3.1's
   identity substitution and §3.2's estimator reading did the rest.
3. **Then pre-register B and C as ONE step** (§0.1) — and note §4.2/§4.3: the non-market block
   that routes 2 and 3 need is the SAME `AU_YHAT_NMK_GAP` work, so `ln_K_g` belongs in that rule
   rather than in a separate fiscal step., with `dln_k_dw`, `dln_x_res_use`,
   `dln_x_ag_use` and the two live laws in a single rule — because the loop means no smaller unit
   closes.

⛔ **NOTHING WAS BUILT FROM THIS DOCUMENT, DELIBERATELY.** Half-porting an equation whose largest
single term is under adjudication would be the pre-reset habit this workflow exists to end, and
the P3.b stop rule says so in one sentence.

## §6 WHAT THIS DOCUMENT DOES **NOT** CLAIM
1. ⛔ **It does not claim the `dln_ig` term can simply be added.** §4.1 found the series; whether
   the twin's existing investment aggregates already contain it is **unchecked**, and adding it
   blind would double-count.
2. ⛔ **It does not adjudicate the 1.1 % `iad_e` residue** (§3.3), and it does **not** claim the
   `iad`/`iad_e` composite is interchangeable — only that the leg it sits in collapses exactly.
3. ⛔ **It does not claim `dln_x_ag_cap` is constructible** — that leg of §2.3 is unchecked.
4. ⛔ **It does not claim `AU_XDD` equals `xdd_absm`**: `AU_XDD` is a disclosed `PARTIAL`, and
   §2.2 inherits that.
5. ⛔ It changes no model file, re-pins no ratchet, and moves no IRF.

## §7 NON-NEGOTIABLES OBSERVED
Production **READ-ONLY, never run, never written** — every weight here is from
`dynare/aux/model_object.json` or a cited `au_pac.mod` line. **No object substituted for a missing
one:** §3 and §4 are that rule applied, and stopping is the point. Claims marked `[stated]`.
Nothing committed.
