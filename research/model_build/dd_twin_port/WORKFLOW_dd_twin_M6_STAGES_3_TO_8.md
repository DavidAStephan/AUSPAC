# ⛔⛔ STANDING DRIVER — M6 STAGES 3–8: THE WHOLE REMAINING PORT, WITH EVERY WORK-LIST ENUMERATED BY `file:line`

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1(joint): sha1(dd_twin/model/consumption_joint.mod)=22dbd1892563 | repo-head: 80a10c95 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-27 -->

> ⛔⛔⛔ **STAGES 3, 4 AND 5 ARE DONE (§1.-192, §1.-193, §1.-194). FOR EVERYTHING THAT REMAINS THE
> LIVE DRIVER IS `research/model_build/dd_twin_port/WORKFLOW_dd_twin_M6_STAGES_6_TO_8.md`.** ⭑⭑⭑ **AND ITS STAGE ORDER IS
> DIFFERENT FROM THIS FILE'S, ON A MEASUREMENT**: a portability closure gives **STAGE 6 = 2 of 36
> rows portable** against **STAGE 7 = 38 of 70**, so the order is now `s_bar` → 7 → 8 → 6. This
> file's §3.5/§3.6 work-lists are carried forward there by `file:line` and remain the record;
> **its ordering is superseded.** ⛔ A new session should open the STAGES 6–8 file.

**Invoke in a NEW session:** *"read and implement research/model_build/dd_twin_port/WORKFLOW_dd_twin_M6_STAGES_6_TO_8.md"*
[superseded] *"read and implement research/model_build/dd_twin_port/WORKFLOW_dd_twin_M6_STAGES_3_TO_8.md"*

**Companion to `research/model_build/dd_twin_port/WORKFLOW_dd_twin_M6_LONG_RUN.md`, which it EXTENDS, not replaces.** That
document's §0 (why long runs stop), §2 (the stop list), §4 (the operational rules) and §6 (the traps)
are **live and binding here**; this one replaces its §3 stage sketches with the enumerated work.
⭑⭑⭑ **Its STAGES 1 and 2 are DONE** (§1.-189, §1.-190). **This is everything that is left.**

> ⚠ **THIS DOCUMENT IS LONG ON PURPOSE.** It exists so a session can run for hours without stopping
> to ask a question or to re-derive a work-list. **Every one of the 278 unadjudicated production
> equations is assigned to a stage below, by `file:line`.** If you find yourself grepping for what to
> do next, you have missed a table.

---

## §0 STATE — verify every line; every driver in this series has had one stale by the time it was read

| | value | how to re-verify |
|---|---|---|
| repo head | `80a10c95` | `git log --oneline -1` |
| twin joint model | `endo 197 (aux 62) \| exo 67 \| param 509` | `build_joint` count line |
| Check C | **COVERAGE 50/377 = 13.3 %**; SUBST 15, PARTIAL 21, **DDFORM 13**, **UNADJUDICATED 278**, PORTABLE NOW 15 | `check_coverage.py` |
| Check B | MEAN(LIVE) **98.4 % / REPRODUCED 98.3 % / sign 32-32** | `check_belief_fidelity.py` |
| Check F | frozen **2** (`AU_G_GAP`, `AU_PI_M`); SHAREs `ih` 0.91 · `pQ_nm` 0.75 · `c` 0.45 · `ib_nm` 0.48 · `n_nm` 0.20 | `check_frozen_states.py` |
| ratchets | `TOTALGAP` **101** (pin 99), `INSIDE` **10** (pin 12), DEFECT 29, UNPORTED 72 | `check_equivalence.py` |
| guards | `B/C/F/L/R/S/T/V` **PASS**; `X` 2 OPEN; `Y` 1 HIT; `U`/`W`/`Z` FAIL, all pre-existing | the sweep in §4 |

**Read before starting**, in this order: `WORKFLOW_dd_twin_FULL_FIDELITY_PORT.md` (the mandate) →
`WORKFLOW_dd_twin_M6_LONG_RUN.md` §0/§2/§4/§6 (the operating rules) → `research/open project
issues.md` §1.-190 … §1.-186 → this file.

---

## §1 ⚖ THE GATES — G1–G8 carry over; G9 is closed; **G10–G14 are new**. Answer once, or the default fires.

> ⛔ **A SESSION MUST NOT STOP TO ASK ANY OF THESE.** Take the default, write in the findings that it
> fired and what it bought, and continue.

**Carried from `M6_LONG_RUN.md` §1 unchanged: G2** (adjudication is legitimate coverage, but
present-but-native is `PARTIAL` never `PORT`), **G4** (retire the twin-native Okun, but only inside
STAGE 3), **G5** (always port, never re-estimate — M8), **G6** (a worse leg is disclosed, not
reverted), **G7** (⛔ **NEVER re-pin a ratchet, in either direction, in this whole programme**),
**G8** (full battery at stage boundaries only).

| # | question | ⭑ **DEFAULT** |
|---|---|---|
| **G1** ⚠ | the trend seam | **AMENDED and DEPRIORITISED.** STAGE 1 measured the trend **invisible to the scored IRFs** (a 3.39× regressor change → median 0.990× on the legs). It remains a real port defect. Repair = anchor **and** residual, never the anchor alone (it buys 14 %). **Do it inside whichever stage touches the object; never as its own step.** |
| **G3** ✅ | the non-mining VA deflator (`piQ`) | ⛔ **CLOSED NEGATIVE 2026-08-27 — THE SEARCH IS DONE AND WRITTEN DOWN (§3.2.1).** The construction does **not** close on what is in the repo. **`piQ` keeps its `DATA:` blocker and it is now EARNED**, which is what the standing workflow §7 demands before a `DATA:` row is legitimate. ⛔ **Substituting the aggregate GDP deflator is REFUSED** — swapping one substitution for a closer one is still a substitution. |
| **G9** ✅ | the missing relation class | **CLOSED — `DDFORM` is live** (§1.-190). Reported beside coverage, added to nothing, guarded by Check C's S2 with a firing negative control. |
| **G10** ⚖ | ⭑⭑⭑ **THE DEFINITION OF DONE.** `DDFORM` rows can **never** become `PORT` — the twin reproduces the quantity and will never carry a separate equation, because the `ll → dd` rewrite is the transformation the port is *licensed* to make. So the standing workflow's `COVERAGE = 100 %` is **unreachable as written**. | ⭑ Proposed **(a) done reads `PORT + DDFORM`**. ⛔ **THIS ONE IS FLAGGED FOR THE PRINCIPAL AND IS NOT TAKEN SILENTLY** — it changes what *done* means. Until ruled, `DDFORM` adds to nothing and **no stage's acceptance test may cite it**. |
| **G11** ⭑⭑⭑ NEW | **THE BELIEF-VAR BLOCK IS INVISIBLE TO CHECK C.** Production's insulated belief VAR — **12 equations, `au_pac.mod:2075–2109`** — is reproduced **verbatim and generated from the compiled model** in `belief_core_eqns.inc`. But **the core is never cherrypicked**, so those equations are not in the joint model, and Check C's S2 (*the named twin equation must exist*) can never pass on them. ⛔ **Mapping them to the same-named JOINT equations would be a category error**: `AU_YHAT_NM` in the joint model is the **LIVE** law (`:2278`), not `b_yhat_nm` (`:2075`). ⇒ **Check B and Check C measure disjoint halves of the port, and these 12 rows fall in the gap.** | ⭑ **(a) a `MINT` relation whose S2 resolves against `belief_core_eqns.inc` instead of the joint model.** It is a guard change, so it is **its own step** (§1.-78) — do it at the head of STAGE 8, not inside another stage. ⛔ Until then they stay `UNADJUDICATED`, and **no stage may map a `b_*` row to a joint-model equation.** ⚠ 2 of the 15 core states (`AU_G_GAP`, `AU_PI_M`) have **no** joint equation at all — they are Check F's frozen pair, and that is a different fact from this one. |
| **G12** ⭑⭑ NEW | **THE SECTOR ROWS NEED THE QUASI-INDUSTRIES, AND THE QUASI-INDUSTRIES ARE NOT A STAGE — THEY ARE A PREREQUISITE.** ~43 rows (§3.6) are mining/non-market/agriculture/dwellings VA and employment leaves. Production's own `:2497` comment says the Tier-C rewrite is **"NOT IRF-neutral"**, and §1.-186 ruled Tier C out of scope. | ⭑ **Sequence them LAST (STAGE 8) and expect a `BLOCKED` verdict on the Tier-C subset.** ⛔ **Do NOT open Tier C inside STAGES 3–7** — it rewrites the GDP and employment identities and would confound every acceptance test taken before it. |
| **G13** ⭑ NEW | **THE 53 `REPORTING-ONLY` ROWS.** The charter reset ruled they still port, just last (`make_coverage_inventory.py`: *"REPORTING-ONLY is a SORT ORDER, not an exemption"*). **41 of them are still unadjudicated.** | ⭑ **Adjudicate them but port them last.** A reporting-only equation whose reader closure reaches nothing dynamic is **zero-risk to land** and is the cheapest coverage in the programme — ⛔ but it is also the easiest place to inflate a number, so **each one still needs its twin equation named and Check C's S2 to pass.** |
| **G14** ⭑ NEW | **A STAGE THAT CANNOT FINISH.** Several stages below will hit an object that needs a stage after them. | ⭑ **Land the part that stands, mark the stage `PARTIAL` in the run ledger with the blocking object NAMED, and go to the next stage.** ⛔ **A stage is never left half-recorded**: the findings document is written even when the stage is partial. *An unfinished stage with a written record is progress; an unfinished stage with no record is the thing that makes the next session re-derive everything.* |

---

## §2 ⛔ THE STOP LIST — unchanged from `M6_LONG_RUN.md` §2, restated because it is the point

1. **A GATE WALL BREAKS** and is not repaired within the stage — `pilot_gate` loses a wall; WALL 1 > 1e-6;
   SANE magnitude (`|yhat_au| < 2 %`, `|s_gap| < 5 %`); nominal bounds (`pi_au < 0.15`, `pi_w < 0.50`);
   FX sign/phase; BK/PF fails; a ratchet pin. ⭑ **Comparator bands stop nothing.**
2. **A `DATA:` BLOCKER, after the search is written down.** ⛔ **Do not proxy.** Mark the stage
   `BLOCKED`, **go to the next stage** — a data blocker stops a *stage*, never the *run*.
3. **A RULING §1 DOES NOT COVER** — record a new gate row with a proposed default, take it, continue.
   Stop only if taking it would be irreversible or would touch `dynare/`.
4. **THE PRINCIPAL ASKS.**

**A worse score, a sign flip, a broken guard, a failed prediction, a withdrawn finding: CONTENT.**

---

## §3 THE STAGES

> **Per stage:** pre-register `DECISION_RULE_M6S<n>.md` **before any edit** (P3.a) with predictions,
> kill clauses and a control shown to FAIL → land → `FINDINGS_M6_STAGE<n>.md` → append
> `dd_twin/aux/m6_run_ledger.txt` → **leave the tree dirty; do not commit unless asked.**

### 3.0 ⭑ THE MAP — all 278 unadjudicated rows, assigned

| stage | content | rows | LIVE / REPORT |
|---|---|---:|---|
| **3** | labour, slack, wages | **25** | 23 / 2 |
| **4** | the price core (17) + CPI decomposition (10) + the deflator definitions (7) | **34** | 31 / 3 |
| **5** | FX / commodity (10) + foreign block (7) + term structure & credit (13, incl. `lev_nfc_gap`) | **31** | 30 / 1 |
| **6** | trade — exports 4, import chain 13, export prices 3, external accounts 6, nominal reporting 8, `pi_m`/`ln_d_iad_e` 2 | **36** | 24 / 12 |
| **7** | fiscal sector accounts (28) + household/financial (34, incl. `ln_C_star`, `ln_C`) | **64** | 56 / 8 |
| **8** | belief-VAR class (12) + quasi-industries (43) + `share_*_nom` (14) + `tilt_*` (10) + the 7 identity leftovers + `ln_IB_star`/`ln_IH_star` | **88** | 63 / 25 |
| | **TOTAL** | ⭑ **278** | 227 / 51 |

⭑ **The partition was computed, not eyeballed, and it closes exactly on 278** — ⚠ the first draft of
this table summed to **271** because the seven identity leftovers and two of the five stragglers were
named in the prose of §3.6 but never counted. **Corrected before this document was committed**, and
recorded here because a work-list that does not add up is a work-list with silent holes in it.

⚠ **The assignment is a WORK ORDER, not a claim about difficulty.** A row in STAGE 6 may turn out to
be blocked by STAGE 4. **G14 covers that: land what stands, name the blocker, move on.**

---

### 3.1 ⭑⭑⭑ STAGE 3 — LABOUR AND SLACK  *(25 rows; the largest UNPORTED block: `employment` 14 legs + `wages` 4)*

⭑⭑⭑ **AND IT IS NOT DATA-BLOCKED — VERIFIED, NOT ASSUMED.** `data/labour_macro_series.csv` carries
**participation rate, average monthly hours per worker, unemployment rate and labour force, 267
obs** `[stated]`, and `dd_twin/data/build_dbase.m:401-415` **already computes the trend/cycle
decomposition of both participation and hours** through `detrend_cyc` — and then keeps only the
trend. **The gaps are one line each from series the twin already builds.**

**THE SPINE — production's LIVE `u_gap` is an IDENTITY, and the twin does not have it.**
`au_pac.mod:2684`: `u_gap = -ln_n_level + phi_lfp * lfp_gap`. The twin instead runs a **native
reduced-form Okun** at `dd_twin/blocks/supply.mod:369` with **no production counterpart at all**.
⛔ **G4 is paid here or nowhere**, and it must land **with** the identity's inputs, never before them.
⚠⚠ **THE BELIEF CORE'S OWN OKUN IS CORRECT AND MUST NOT BE TOUCHED** — `belief_core_eqns.inc`'s
`AU_U_GAP` is production's `b_u_gap` (`:2106`), a *different* equation from the live one. **The live
and belief laws differing IS the Zimic split working**, exactly as the income-ratio pair now does
(§1.-188). Confusing them cost §1.-173 two reversals.

**THE WORK-LIST** (production `file:line` → what it needs):

| line | equation | note |
|---|---|---|
| `:2731` | `lfp_gap` | ⭑ **the identity's second input.** Constructible from `build_dbase.m:414`'s own decomposition |
| `:2736` | `h_gap` | `rho_h*lag + alpha_h_y*yhat_au(-1) - lambda_h*(h_gap(-1) - h_star_gap(-1)) + eps_h`. ⚠ reads `yhat_au` — **the AGGREGATE gap, `AU_Y_GAP`**, not the object M5 STEP E repointed |
| `:3447` `:3450` | `h_star_gap`, `lfp_star_gap` | the ECB-MC App E/F closure targets `h_gap`/`lfp_gap` error-correct to |
| `:2714` | `u_star_gap` | ⚠ **the ledger's C-4 row is about exactly this**: the twin's `AU_UBAR` is an exogenous LEVEL against production's AR(0.97) gap |
| `:2726` | `nairu_rep` | REPORTING-ONLY |
| `:2717` `:2720` `:2723` | `dln_emprate`, `dln_h_star`, `dln_lfp_star` | the trend growth rates |
| `:2711` | `dln_n_star_bar` | trend employment growth |
| `:2605` | `ln_N_star` | ⚠ **check `DDFORM` first** — it is a trend+cycle recomposition and is already adjudicated `DDFORM` against the twin's raw level. **Do not re-adjudicate it as a build.** |
| `:2468` | `ln_N_eff` | effective labour; the twin's `AU_ELS_L` stands in — **adjudicate the relation before building** |
| `:2667` `:2673` | `ln_lambdaN_LR`, `dln_lambdaN` | labour-augmenting technical progress |
| `:2676` `:2679` | `dln_prod`, `dln_ulc` | ⭑ **`dln_ulc` is read by the price block's PAC host** (`prices.mod`, `au_pq_ulc_sr`), so it couples STAGE 3 to STAGE 4 |
| `:2691` | `pv_u_gap` | the PV-anchor object |
| `:2743` `:2746` `:2749` | `dln_n_1/2/3` | lag copies; the twin's own two-lag idiom is the precedent |
| `:2449` `:2452` | `pi_w_m`, `pi_w_nmk` | sector wage inflation — ⛔ **G12: needs the quasi-industries. Expect `BLOCKED`.** |
| `:2838` | `s_COE` | the compensation share |
| `:3375` `:3380` | `wt_H_real_gap`, `tr_H_real_gap` | ⚠ the LIVE forms read `yhat_au`; the **BELIEF** forms (`aux_consumption.mod:225`) read the four-sector split. **Two laws, Zimic split, port both.** |
| `:2446` `:2501` `:2516` `:3146` | `ln_N_m`, `ln_N_nmk`, `ln_N_ag`, `ln_N_nonfarm` | ⛔ **G12 — sector employment leaves. STAGE 8.** |

**ACCEPTANCE.** `employment` + `wages` UNPORTED fall; `pilot_gate` ALL PASS; Check B unchanged
(this is the LIVE layer, not the companion) **unless** the Okun retirement changes what the core's
`AU_U_GAP` history is built from — ⚠ **if it does, that is trap 2 and the history must move with it.**

---

### 3.2 STAGE 4 — THE PRICE CORE, THE CPI DECOMPOSITION, AND THE DEFLATOR DEFINITIONS  *(34 rows)*

#### 3.2.1 ⛔⛔⛔ FIRST: `piQ`'s `DATA:` BLOCKER IS **EARNED**. THE SEARCH IS DONE. DO NOT REPEAT IT.

`piQ` (`:2345`) is the **only** core belief state `make_belief_core.py` does not emit. The standing
workflow §7 requires a written search before a `DATA:` row is legitimate. **Here it is `[stated]`:**

| artefact | what it actually is | verdict |
|---|---|---|
| `data/abs_rba/abs_5206_industry_gva.xlsx` | **5206.0 Table 6 — GVA by Industry, CHAIN VOLUME MEASURES**, `$m`, Series Type **Trend**, 250 + 100 columns | ⛔ **volumes only** |
| `data/abs_rba/abs_5206_ipd.xlsx` | **5206.0 Table 5 — Expenditure on GDP, Implicit price deflators** | ⛔ **EXPENDITURE-side, not industry GVA** |
| `data/market_sector_gva_splits.csv` | built by `build_market_sector_capital.m` **from 5206 Table 6** — so **chain volume** | ⛔ volumes |
| `data/au_domestic_deflators_q.csv` | `dfd_ipd`, `gne_ipd`, `gdp_ipd` — **aggregate** deflators | ⛔ aggregate, not non-mining-market |
| the other ABS 52xx workbooks | 5204 T13/T47/T48/T63/T64, 5206 T2/T8/T20/T22/T23, 5232 T4/T28/T34/T35/T36 | ⛔ **no current-price industry GVA anywhere** |

⇒ ⭑⭑⭑ **THE DEFLATOR CANNOT BE FORMED: the repo has the VOLUME side of industry GVA and no
CURRENT-PRICE side to divide it by.** The `DATA:` row stands and is now the **first blocker in this
project earned by a written search**.

⭑ **THE RESIDUAL SEARCH IS ONE NAMED TABLE, for a human with a browser:** ABS **5204.0 Table 45/46
(industry GVA, current prices)**, or an income-approach reconstruction from **5204 Table 48 (COE by
industry, current prices, IN THE REPO)** + **Table 47 (CFC by industry, IN THE REPO)** + gross
operating surplus by industry, **which is the only missing component**. ⚠ **Two of three income
components are already here.** Write this into the `DATA:` row so the next session does not re-search.

#### 3.2.2 THE WORK-LIST

**The price core (17):** `:2117` `p_Qg_level` · `:2217` `pcost_nm_rel` · `:2220` `pQ_level_nm_cyc` ·
`:2295` `pi_au` · `:2345` `piQ` **[DATA-blocked]** · `:2350` `piQ_dom` · `:2405` `p_Qm_level` ·
`:2455` `pi_Q_m` · `:2539` `pi_Q_dw` · `:2541` `p_Qdw_level` · `:2614` `ln_P_star` · `:2617` `ln_P` ·
`:3063` `pi_c` · `:3067` `pi_ib` · `:3071` `pi_ih` · `:3107` `pi_g` · `:3454` `piQ_phil_rep`.
⚠ **`pQ_level_nm_cyc` is half of §1.-169's trade object** and unblocks `UP-pQ`'s `theta_rer`.

**The deflator definitions (7):** `:2299`–`:2320` `def_p_C_level`, `def_p_M_level`,
`def_p_C_star_level`, `def_p_IB_level`, `def_p_IB_star_level`, `def_p_IH_level`, `def_p_IH_star_level`.
⭑ These are **definitional** and several may be `DDFORM` — **check the class before building.**

**The CPI decomposition (10):** `:3291`–`:3326` `p_food_star_level`, `p_food_level`, `pi_au_food`,
`p_energy_star_level`, `p_energy_level`, `pi_au_energy`, `pi_au_core`, `pi_au_trad`, `pi_au_nontrad`,
`pi_au_trim`. ⭑ `data/abs_6401_cpi_components.csv` is in the repo — **check it before declaring a
blocker**; the food/energy split is the likeliest thing it carries.

⛔ **THE STANDING SUBSTITUTION TO KEEP DISCLOSED:** the twin's `AU_PQ` is `au_cpi` (`build_dbase.m:57`),
already `SUBST` against both `pQ_level_nm` and `pQ_level`. **STAGE 4 does not fix that** — only the
deflator would, and G3 closed. **Say so in the findings rather than letting the row count imply it.**

---

### 3.3 STAGE 5 — FX, THE COMMODITY CHAIN, AND THE TERM STRUCTURE  *(30 rows)*

⭑⭑⭑ **`s_bar` (`:2381`) IS `blocker = NONE` AND ITS REFUSAL IS ALREADY SUPERSEDED.** §1.-169
measured its port and refused it **only because its counterpart channels were missing**; the standing
workflow §10 records that refusal as *superseded by construction*. ⚠ **It flips two unemployment legs
and moved `TOTALGAP` the wrong way when last measured** — under **G6** that is disclosed, not
reverted, and under **G7** nothing is re-pinned.

**FX / commodity (14):** `:2620` `pcm_f_level` · `:2627` `e_level` · `:2636` `de_level` · `:2648`
`pcm_aud_level` · `:2651` `p_oil_usd_level` · `:2654` `p_oil_aud_level` · `:2657` `p_fuel_usd_level` ·
`:2660` `p_fuel_aud_level` · `:2381` `s_bar` · `:3088` `cn_gap` **[likely `DATA:` — `data/fred_china_ip_yoy.csv` IS in the repo, check it]**.

**Foreign block (7):** `:2271` `pi_us` · `:2326` `pi_us_gap` · `:2329` `ibar` · `:2338` `pibar_us` ·
`:3336` `ibar_us` · `:3339` `i_us` · `:3342` `ustp_gap`.
⭑ **This is the `UP-financial-null` ledger row's content** — *"the whole shock is a NULL PORT until
the UIP foreign leg ports"*. ⚠ Three of these (`ibar`, `pibar_us`, `pi_us_gap`) are the belief core's
**"NOT EMITTED — WEIGHTLESS, not blocked"** trio; porting the LIVE laws does **not** oblige emitting
the belief copies, and conflating the two is G11's error one level down.

**Term structure / credit (9):** `:2261` `i_au` · `:2819` `tp` · `:2825` `pv_i` · `:2833` `i_10y_eh` ·
`:2845`–`:2857` `s_LB_firms`, `s_BBB`, `i_COE`, `i_LB_firms`, `i_BBB` · `:2860` `wacc` · `:2864`
`pv_i_uip`. ⚠ **`beta1_tp = 0` is a CLOSED item** (register §5) — port it zero-weighted with a live
assertion, the §1.-186(9) idiom, **do not re-litigate it**.
**Also here:** `:3192` `rw_gap` · `:3198` `i_lh` · `:2842` `lev_nfc_gap`.

---

### 3.4 STAGE 6 — TRADE  *(36 rows, 12 of them REPORTING-ONLY)*

**Exports (4):** `:2964` `x_gap` · `:2970` `dln_x_res` · `:2973` `dln_x_nonres` · `:2976` `dln_x_res_cap`.
**Import chain (13):** `:3000` `ln_m_ne_level` · `:3012` `m_ne_gap` · `:3016` `dln_m_ne` · `:3020`
`ln_m_e_level` · `:3024` `ln_d_iad_e` · `:3028` `ln_m_e_eq` · `:3032` `m_e_gap` · `:3036` `dln_m_e` ·
`:3039`–`:3060` `p_M_ne_star_level`, `pi_m_ne`, `p_M_e_star_level`, `p_M_e_level`, `pi_m_e`, `pi_m`,
`p_M_ne_level`.
**Export prices (3):** `:3075` `p_X_star_level` · `:3078` `p_X_level` · `:3081` `pi_x`.
**External accounts (6):** `:2934` `tb_gap` · `:2936` `inc_out_gap` · `:2938` `nfa_gdp` · `:2941`
`nfa_bar` · `:2945` `ca_gap` · `:2948` `gni_gap`.
**Nominal reporting (8):** `:2908`–`:2923` `ln_YEN`, `ln_XN`, `ln_MN`, `ln_CN`, `ln_IBN`, `ln_IHN`,
`ln_GN`, `tbn_gdp` — **G13: adjudicate, port last.**

⚠ **`pi_m` (`:3056`) IS ALREADY REFUSED AS A COVERAGE ROW** — Check C's S2 rejected the mapping
because the twin's `AU_PI_M` is production's **satellite** `var_pi_m`, not the realised
`w_m_ne*pi_m_ne + w_m_e*pi_m_e` aggregation, and it has no joint-model equation. ⭑ **Porting the
energy/non-energy split in this stage is what would make that row adjudicable** — that is the point
of doing the import price chain here.

⛔ **`kappa_nfa = 0` is a CLOSED item.** Zero-weighted with an assertion, never re-litigated.

---

### 3.5 STAGE 7 — THE FISCAL SECTOR ACCOUNTS AND THE HOUSEHOLD/FINANCIAL BLOCK  *(62 rows — the biggest)*

⭑ **THE SECTOR ACCOUNTS ARE A CLOSED SYSTEM AND SHOULD BE PORTED AS ONE.** `:3212`–`:3281` is
production's four-sector financial-balance block: `i_F/i_G/i_H/i_N` (`:3212`–`:3221`),
`yf_F/yf_G/yf_H/yf_N` (`:3224`–`:3233`, reporting), `tau_F/tau_N/tau_G` (`:3236`–`:3242`),
`b_F/b_G/b_H/b_N` (`:3245`–`:3254`), `w_F/w_G/w_H/w_N` (`:3257`–`:3278`), plus `w_G_res`,
`tr_H_fisc`, `tau_G_res`, `b_ROW`. ⚠ **`b_F`/`b_G`/`b_H`/`b_N`/`b_ROW` are NET-LENDING objects and
have nothing to do with the `b_*` BELIEF VAR** — §1.-174 recorded that confusion once; do not repeat it.
**Also fiscal:** `:2951` `rev_res_gap` · `:2953` `gov_debt_res` · `:3345` `tau_GST_gap` · `:3351`
`tau_stamp_gap` · `:3371` `tau_CIT_gap`.
⭑ **`tau_GST_gap` is `pQ_nm`'s only remaining MISSING belief state, worth 4.84 %** — landing it is
the one thing in this stage that moves Check B.
⛔ **`a_to_stamp = 1.50` is CLOSED** (register §5).

**Household / financial (34):** `:2753` `pv_yh` · `:2761` `pv_r_lh_gap` · `:2770` `dln_c_star_bar` ·
`:2774`–`:2786` the user-cost chain `uc_k`, `rp_k`, `cg_k`, `uc_k_gap`, `dln_uc_k` · `:2806`/`:2813`
`dln_ib_star_bar`, `dln_ih_star_bar` · `:2809`/`:2816` `dln_ib_1`, `dln_ih_1` (reporting) · `:3204`
`dln_ph` · `:3209` `ph_gap` · `:3354` `to_gap` · `:3357` `d2y_gap` · `:3362` `DSR_gap` · `:3368`
`dep_inc_gap` · `:3385` `prop_H_real_gap` · `:3388` `fwstock_gap` · `:3392` `wealth_gap` · `:3399`
`s_H_gap` · `:3406` `yh_inc_agg` · `:3408` `yh_dis_rep` · `:3411`–`:3417` `BLR_hat`, `MAPI_hat`,
`MAPU_hat` · `:3421` `dy_bar_gap` · `:3427`–`:3443` `uc_h_gap`, `tau_prop_gap`, `ph_eq`, `uc_trend`,
`i_dep` · `:3459` `cp_gap` · `:2587`/`:2590` `ln_C_star`, `ln_C`.

⭑⭑⭑ **THIS STAGE IS `UP-consumption-remainder` IN FULL** — the wealth / HtM / DSR / deposit /
property-income legs the ledger has carried since the start. ⭑ **And P69's data is CLEARED**:
`data/house_price_spliced_ext.csv`, **267 obs, 1959Q3–2026Q1, zero blanks**, so `dln_ph`/`ph_gap` are
**UNPORTED, not UNAVAILABLE**. ⚠ P69's own open question is the **dwelling DEFLATOR**
(`p_IH_level - p_C_level`), not the price index — **do not conflate them**.
⛔ **`uc_h_gap` was built and then multiplied by `a_ih_uc = 0`** (Check J's founding case). Port it
zero-weighted **with a live assertion that it is still zero**, the §1.-186(9) idiom.

---

### 3.6 STAGE 8 — QUASI-INDUSTRIES, NOMINAL SHARES, SATELLITES, THE BELIEF-VAR CLASS, AND THE SWEEP  *(79 rows + the guard work)*

**8a — G11 FIRST, as its own step.** Build the `MINT` relation (G11) and adjudicate the **12
belief-VAR rows** `:2075`–`:2109`. ⭑ **It is a guard change and it must not ride another stage.**
Give it a negative control that fires, exactly as `DDFORM` got.

**8b — the quasi-industries (43).** Mining/non-mining VA (`:2411`–`:2493`), non-market
(`:2497`–`:2501`), agriculture (`:2506`–`:2520`), dwellings (`:2525`–`:2546`), the GDP identity
(`:2552`), non-farm (`:3142`–`:3148`), `yhat_nmk_dem` (`:3183`–`:3189`), the E-sum block
(`:3124`–`:3136`), `ln_QN_cyc` (`:2371`), `cf_ibm_gap` (`:2387`), `dln_k` (`:2366`), `g_dem_gap`
(`:2645`), `dln_c` (`:2353`), `dln_wdr`/`ln_wdr` (`:2956`/`:2958`), `dln_pop_bar` (`:3333`).
⛔ **G12: expect the Tier-C subset to come back `BLOCKED`** — production's `:2497` comment says the
rewrite is **"NOT IRF-neutral"** and §1.-186 ruled it out of scope. **Land Tier A/B, mark Tier C.**
⚠ **`dln_wdr`/`ln_wdr` are already REFUSED as coverage rows** (Check C S2, §1.-190) — the twin's
world demand is *observed data with no law*. They stay unadjudicated unless the twin grows one.

**8c — the nominal shares (14) and the tilt satellites (10).** `:2555`–`:2583` `share_*_nom`;
`:3159`–`:3180` `tilt_cst/gds/svc` and the `yhat_*_rep` / `ln_q_*_rep` leaves. **G13: mostly
reporting-only, port last, still name the twin equation.**

**8d — THE DOCUMENTATION AND GUARD DEBT. ⛔⛔ CHECKS U, W AND I ARE ONE JOB and have been nobody's
since §1.-179.** All three are measured now, so there is nothing left to scope:

| check | the exact finding | fix |
|---|---|---|
| **I** | `documentation/rdp/sections/S02_overview.tex:360` claims **50 exogenous, 50 shocks, 300 parameters**; live is **67 / 67 / 509** (endo **197**, aux 62) | one sentence, but ⛔ **not alone** |
| **U** | `S11_properties.tex` has 3 stale exhibit numbers: T1 pass **73 → 69**, T2 pass **4 → 7**, T3 outside **82 → 80** | re-read from the generated reports, which are authoritative |
| **W** | the frozen parity record is stale on **3** reports — `pf_gates_twin` (frozen has a verdict, live has none), `tot_parking` (frozen ALL WALLS PASS vs live T7 WALL FAILURE), `rb3a_probe` | re-freeze and re-hash **after** the final battery, never before |

⭑ **Fixing one alone makes the section look current when it is not** — that is why they are one job.
**Also here:** Check X `S3:AU_DPOP_BAR` (*carries its PERCEIVED AR(1) into the joint model as if it
were the realized law and is NOT in the pin* — either give it the Zimic rename or pin it with a
reason, and ⭑ **the pin file already contains two worked examples**, `AU_PCOM_BAR` and `AU_YHAT_US`,
of how to adjudicate this exact question); Check X `S4:hpac_structural`; Check Y `fiscal.m:36`
(*raw `.data` from different sources combined positionally*, carried nine sessions — **adjudicate it,
do not dismiss it**); and **`eps_s/dwelling_investment_pct`**, the sign regression §1.-188 caused
(certified −1.1684 @Q4, twin +0.2607 @Q25, with a cert-signed lobe at −0.2334 @Q4, ratio 0.895).

**8e — the sweep.** Full battery **twice**; every guard on one tree; regenerate and commit
`coverage_inventory.csv`; re-freeze the parity record (Check W); **write the M7 equivalence driver.**

---

## §4 HOW TO RUN — the operating rules, each from a measured failure

```
zsh dd_twin/run_block_check.sh <block> <tag>   # block -> build_joint -> Check B   ~1 min
zsh dd_twin/run_step.sh <tag>                  # the full battery                  ~5 min
python3 dd_twin/aux/check_frozen_states.py --negative     # NOTE: --negative, not --neg
python3 dd_twin/aux/diff_legs.py <before.csv>             # LEG VERDICTS, never totals
```

**The guard sweep, in one line:**
```
for g in check_belief_fidelity check_frozen_states check_coverage check_provenance \
         check_claim_names check_twin_claims check_cherrypick check_ledger_freshness \
         check_twin_structure check_twin_alignment check_equivalence check_twin_irf \
         check_frozen_parity; do printf "%-24s " "$g"; \
  python3 dd_twin/aux/$g.py 2>&1 | grep -E "^(CHECK|\[)" | tail -1; done
```

1. ⛔⛔⛔ **NEVER LAUNCH A BATTERY DETACHED (`nohup … &`).** The launcher exits, the harness reports
   **exit code 0**, and the run is reaped after the pilot leg. **Poll for `dd_twin/<TAG>.done`** —
   the token, not the exit code, is the evidence.
2. ⛔⛔ **A DIFF AGAINST A STALE ARTEFACT ALWAYS PASSES.** With no `.done`, `diff_legs.py` compared
   the previous legs CSV **to itself** and reported *"IDENTICAL"*. **Check the after-image is newer
   than the snapshot before believing any diff.**
3. ⚠ **AN INSTRUMENT THAT DID NOT RUN READS EXACTLY LIKE ONE THAT RAN AND FOUND NOTHING.** Confirm a
   negative control by its own token line, not by the guard's overall verdict.
4. ⛔ **`run_block_check.sh` LOADS `dbase_updated.mat`, written by the PREVIOUS block.** A
   `build_dbase.m` change does **not** reach a single-block check — it needs the **full pilot**.
5. ⭑ **SNAPSHOT `dd_twin/parity/equivalence_legs.csv` BEFORE every battery.**
6. ⭑ **ONE MATLAB AT A TIME** — but **guards, greps, inventory work and adjudication are MATLAB-free
   and belong off the critical path.** Do STAGE-8d's documentation work while a battery runs.
7. ⭑ **Judge by report tokens, not exit codes.** The pilot log always carries **one** abort — the
   intentional preprocessor-bug probe (§1.-73).
8. ⚠ **A `tail -1` token summary can capture a partial read.** Check the file before calling a token
   difference a regression.
9. ⭑ **Run the tree TWICE at every stage boundary** and record both.
10. ⭑ **A stage with no model change needs no battery** — say so rather than running one for form.

---

## §5 THE RUN LEDGER
`dd_twin/aux/m6_run_ledger.txt`, one line per stage:
```
<stage> | <date> | LANDED/PARTIAL/BLOCKED/KILLED | COVERAGE | TOTALGAP | INSIDE | CheckB MEAN(LIVE) | residue
```
⭑ **RULINGS AND RESIDUE, never values.** ⛔ **Under G14 a `PARTIAL` stage still writes its findings
document** — an unfinished stage with a record is progress; one without is why the next session
re-derives everything.

---

## §6 ⭑⭑⭑ TRAPS — `M6_LONG_RUN.md` §6 is binding; these are the ones these stages will hit

1. ⛔⛔ **THE ZIMIC SPLIT IS EVERYWHERE IN STAGES 3–7, AND CONFUSING ITS HALVES HAS COST THIS PROJECT
   MORE THAN ANY OTHER ERROR.** Production carries **two laws** for the same name — a BELIEF one in
   `dynare/aux/aux_*.mod` that only the mint sees, and a LIVE one in `au_pac.mod` that the joint
   model runs. `u_gap`, `wt_H_real_gap`, `yh_ratio_hat`, `tau_PAYG_gap`, `pcom_gap`, `yhat_us`,
   `pibar_au` all have both. ⭑ **Before adjudicating or porting any of them, ask WHICH ONE**, and
   **read the joint model, not the block file** — §1.-190 got `pcom_gap` right only by doing that.
2. ⛔⛔ **THE EQUATION AND THE HISTORY MUST AGREE.** Broke WALL 1 twice. **Any repoint of a state
   repoints its constructed history too.**
3. ⛔ **A HISTORY STATISTIC DOES NOT BOUND AN IRF** (§1.-189) — and its sibling, **a magnitude bound
   does not bound a sign** (§1.-167). ⭑ **When you want to refuse something, measure the thing the
   battery actually scores.**
4. ⛔ **AN OBJECT THE TWIN *HAS* IS NOT AN EQUATION THE TWIN *REPRODUCES*** (§1.-190). Check C's S2
   is the only thing that separates them.
5. ⛔ **THE dd/PF CONTAINER FORBIDS ONE RESIDUAL IN TWO EQUATIONS** — the answer is a one-line
   carrier read at production's loadings (§1.-187).
6. ⛔ **READ THE VALUE, NOT THE COMMENT** (`chi_ivmcap = 1` against its own comment); **READ THE
   EQUATION, NOT THE SERIES NAME** (`iad_e` reads no volume).
7. ⚠ **A PIN WITH A WRITTEN EXPIRY MUST BE RE-ADJUDICATED.** Two have expired on schedule.
   **Grep `twin_claims_pin.txt` for expiries at the head of every stage.**
8. ⚠ **A NEGATIVE CONTROL THAT SILENTLY STOPS FIRING IS WORSE THAN NO CONTROL.** When a stage
   renames or retires a state, **grep the guards for it** — §1.-188 caught one naming the very state
   it was renaming.
9. ⚠ **CHECK R'S FIX IS TO REPHRASE, NOT TO PIN**, and it has caught these documents three sessions
   running. Twice the offender was an **equation tag written as if it were a model object**.
10. ⚠ **CHECK YOUR PRE-REGISTRATION AGAINST ITSELF** — §1.-188's §3 contradicted its own §2 until it
    was corrected before implementing.
11. ⭑ **A STRUCTURAL ZERO IS WRITTEN OUT AND ASSERTED, NOT DROPPED** — `beta1_tp`, `kappa_nfa`,
    `theta_cost`, `a_ih_uc`, `lambda_hyst`, `psi_dw`. ⛔ **But only when BOTH its objects exist**;
    otherwise omit it and say so, because Check R exists to catch the alternative.
12. ⚠ **A REPOINT IS NOT ALWAYS STRUCTURALLY NEUTRAL** — §1.-189's P1 missed because
    `diff(X(-1))` on a new object spawned an auxiliary. **Do not assert `endo` is unchanged.**

---

## §7 WHAT IS **NOT** IN THIS PROGRAMME
⛔ **No re-estimation** (G5; §1.-136 — that is M8). ⛔ **No ratchet re-pinned, in either direction**
(G7). ⛔ **Production (`dynare/`) is READ-ONLY, never run, never written.** ⛔ **No object substituted
for a missing one** — G3(c) is refused for exactly that reason. ⛔ **Tier C of the non-market block
stays out** (G12). ⛔ **The definition of done is not changed by a session** (G10). ⛔ **No commit,
push, branch or stash unless the principal asks.**

## §8 NON-NEGOTIABLES
Mark claims `[stated]` / `[inferred]` / `[assumed-absent]`. **Pre-register before editing** (P3.a),
with predictions, kill clauses and a control shown to FAIL. Comparator bands are WARNINGS; **gate
walls BLOCK**. **Record a kill as fully as a landing, and report what got WORSE as prominently as
what improved.** **When a measurement refutes something published — including in this document —
WITHDRAW IT IN THE RECORD.** ⭑ **And do not stop for anything not on §2.**
