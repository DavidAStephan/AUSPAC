# ⛔⛔ STANDING DRIVER — M6, WHAT REMAINS: `s_bar`, STAGE 7, STAGE 8, STAGE 6. **IN THAT ORDER, AND THE ORDER IS THE FINDING.**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1(joint): sha1(dd_twin/model/consumption_joint.mod)=dc3aa6ea3349 | repo-head: f68a5969 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-28 -->

**Invoke in a NEW session:** *"read and implement research/model_build/dd_twin_port/WORKFLOW_dd_twin_M6_STAGES_6_TO_8.md"*

**Successor to `research/model_build/dd_twin_port/WORKFLOW_dd_twin_M6_STAGES_3_TO_8.md`, whose STAGES 3, 4 and 5 are DONE**
(§1.-192, §1.-193, §1.-194). ⭑ **That file is NOT superseded as a record** — its §3.5/§3.6 work-lists
are carried forward here by `file:line` — but **its stage ORDER is, and this document's §1 G15 says
why.** `WORKFLOW_dd_twin_M6_LONG_RUN.md` §0/§2/§4/§6 remain **live and binding**; the standing
programme is still `WORKFLOW_dd_twin_FULL_FIDELITY_PORT.md`.

> ⚠ **THIS DOCUMENT IS LONG ON PURPOSE.** All **260** remaining unadjudicated production equations
> are assigned below and **the partition closes exactly**. If you are grepping for what to do next,
> you have missed a table.

---

## §0 STATE — verify every line. Every driver in this series has had one stale by the time it was read.

| | value | how to re-verify |
|---|---|---|
| repo head | `f68a5969` | `git log --oneline -1` |
| twin joint model | `endo 209 (aux 62) \| exo 76 \| param 529` | `build_joint` count line |
| Check C | **COVERAGE 64/377 = 17.0 %**; SUBST 19, PARTIAL 21, DDFORM 13, **UNADJUDICATED 260** (LIVE 210 / REPORTING-ONLY 50), PORTABLE NOW 16 | `check_coverage.py` |
| Check B | MEAN(LIVE) **98.4 % / REPRODUCED 98.3 % / sign 32-32** | `check_belief_fidelity.py` |
| Check F | frozen **2** (`AU_G_GAP`, `AU_PI_M`) | `check_frozen_states.py` |
| ratchets | `TOTALGAP` **100** (pin 99), `INSIDE` **11** (pin 12), DEFECT 36, UNPORTED 64 | `check_equivalence.py` |
| guards | `B/C/D/F/L/R/S/T/V/Y` **PASS**; `X` 2 OPEN; `Z`/`U`/`W` FAIL, all pre-existing | the sweep in §4 |

**Read before starting**, in this order: `WORKFLOW_dd_twin_FULL_FIDELITY_PORT.md` (the mandate) →
`WORKFLOW_dd_twin_M6_LONG_RUN.md` §0/§2/§4/§6 → `research/open project issues.md` §1.-194 … §1.-191
→ this file. ⛔ **Grep `twin_claims_pin.txt` for expiries at the head of every stage** (trap 7).

---

## §1 ⚖ THE GATES. Answer once, or the default fires. **A SESSION MUST NOT STOP TO ASK ANY OF THESE.**

**Carried unchanged from `M6_STAGES_3_TO_8.md` §1: G2** (adjudication is legitimate coverage;
present-but-native is `PARTIAL`, never `PORT`), **G5** (always port, never re-estimate — that is M8),
**G6** (a worse leg is disclosed, not reverted), **G7** (⛔ **NEVER re-pin a ratchet, in either
direction, in this whole programme**), **G8** (full battery at stage boundaries), **G12** (Tier C of
the non-market block stays out), **G13** (reporting-only rows port last but still adjudicate),
**G14** (a stage that cannot finish lands what stands, **names the blocking object**, and writes its
findings anyway). **G1, G3, G4, G9 and G11 are CLOSED** — G4 was paid at §1.-192, G9 at §1.-190,
G3 closed negative at §1.-191, G1 amended and deprioritised at §1.-189. **G11 is now STAGE 8a.**

| # | question | ⭑ **DEFAULT** |
|---|---|---|
| **G10** ⚖ | ⭑⭑⭑ **THE DEFINITION OF DONE.** `DDFORM` rows can never become `PORT`, so `COVERAGE = 100 %` is unreachable as written. | ⭑ Proposed **(a) done reads `PORT + DDFORM`**. ⛔ **STILL THE PRINCIPAL'S, STILL NOT TAKEN SILENTLY.** Until ruled, `DDFORM` adds to nothing and no stage's acceptance test may cite it. |
| **G15** ⭑⭑⭑ **NEW — AND IT IS THIS DOCUMENT'S REASON FOR EXISTING** | **THE DRIVER'S STAGE ORDER IS WRONG AND WAS MEASURED WRONG TWICE.** A portability closure (one-hop against twin availability, then iterated to a fixpoint — §2) gives: **STAGE 6 = 2 of 36 portable. STAGE 7 = 38 of 70.** STAGE 4 already came back **1 of 34** (§1.-193). ⇒ running 6 before 7 spends a stage to land two equations. | ⭑ **THE ORDER IS `s_bar` → STAGE 7 → STAGE 8 → STAGE 6.** ⛔ **STAGE 6 IS LAST AND IS EXPECTED TO COME BACK MOSTLY `BLOCKED`** — 35 of its 36 rows read the substituted VA-deflator spine or an AUD commodity level that does. **Do not re-derive this; §2 carries the computation and §3.4 carries the row list.** |
| **G16** ⚖ ⭑⭑ **NEW** | **`piQ`'s `DATA:` BLOCKER NOW DEMONSTRABLY GATES ~85 EQUATIONS**, not one: 26 of STAGE 4, 6 of STAGE 5 (**including `e_level`, the nominal FX LEVEL, which error-corrects to `pQ_level_nm_cyc` at `lambda_ppp = 0.0937` under `PPPANCHOR = 1`**), and 35 of STAGE 6. §1.-193 measured the first two; §2 below adds the third. | ⭑ **IT CHANGES NO RULING** — G3 stays closed negative, and substituting `gdp_ipd` stays **refused**. ⛔ **It changes what the residual search is WORTH**, and that is escalated, not acted on: **ABS 5204 Table 45/46 (industry GVA, current prices), or gross operating surplus by industry to complete the income approach — COE (T48) and CFC (T47) are ALREADY IN THE REPO.** A human with a browser closes ~85 equations. **Do not proxy** (§2.2). |
| **G17** ⭑ **NEW** | **`s_bar` was HELD at §1.-194 rather than dropped.** §1.-169 measured it takes `eps_tot_perm`/RER from lr **−3.086 to −0.0019, INSIDE**, and that it **moves `TOTALGAP` the wrong way and flips two unemployment legs**. It was held so it would not confound STAGE 5's control C1. | ⭑ **LAND IT FIRST, AS ITS OWN STEP, SCORED ON ITS OWN PASS.** Under **G6** a worse `TOTALGAP` is disclosed, not reverted; under **G7** nothing is re-pinned. ⛔ Its refusal at §1.-169 is **already superseded by construction** (standing workflow §10) — do not re-litigate it, measure it. |
| **G18** ⭑ **NEW** | **A NEW PARAMETER NAME MUST NOT CONTAIN AN EXISTING ONE.** Dynare's `dyn_ols` resolves parameters by **substring** (`parse_ols_style_equation.m:322`, `strfind`), so `au_pi_ss_us` silently shadows `au_pi_ss` — and the crash is the *lucky* case (§6 trap 13). | ⭑ **RENAME, NEVER PIN.** `check_param_shadowing.py` (**Check D**) is a ratchet over 21 pre-existing pairs; a new pair is a **rename obligation**, not an adjudication. |

---

## §2 ⭑⭑⭑ THE MEASUREMENT THAT SETS THE ORDER — reproduce it, do not re-derive it

**Method** (the one this project has accepted; §1.-193 §2): for each row take its unadjudicated
upstream set, drop shocks, drop objects the twin already carries under another name, and drop rows
inside the same stage — **then iterate to a fixpoint**, because a row blocked only by another blocked
row in its own stage is just as blocked.

⛔⛔ **DO NOT USE A TRANSITIVE CLOSURE.** It was tried at §1.-193 and **discarded**: with **303
equations in one simultaneous block** (§1.-171, *a macro model is not a DAG*) it returns
"almost everything" and means nothing. **A number that looks decisive and is not is worse than no
number.**

| stage | rows | portable after fixpoint | binding blocker |
|---|---:|---:|---|
| **STAGE 7** fiscal + household | 70 | ⭐ **38** | the rest need `uc_k`/`i_10y` levels or the spine |
| **STAGE 8** quasi-industries + belief-VAR + shares | 84 | see §3.3 | G12 Tier C; G11's guard change |
| **STAGE 6** trade | 36 | ⛔ **2** (`ln_d_iad_e`, `nfa_bar`) | ⛔ the **spine** — the import/export PRICE chain reads `piQ`/`pQ_level_nm` directly, and the AUD commodity levels it also needs are `e_level`-blocked |
| STAGE 4 left | 31 | 0 (measured §1.-193) | the spine |
| STAGE 5 left | 22 | `s_bar` + 4 re-sequenced | the spine, and the **closed** R-B3 ruling |
| STAGE 3 left | 17 | 0 | G12 quasi-industries |
| | ⭑ **260** | | **the partition closes exactly** |

---

## §3 THE WORK

### 3.0 ⭐ STEP `s_bar` — ONE EQUATION, ITS OWN PASS (G17)

`au_pac.mod:2381`: `s_bar = -theta_rer_com * pcom_bar`, `theta_rer_com = 0.214` `[stated]`.
The twin carries `AU_PCOM_BAR`. **A one-line port, no new data, no new parameter beyond the
constant.** Readers: `e_level`, `de_level` — both spine-blocked, so `s_bar` **lands inert in the
model** and is scored on the **certified RER legs** instead.

⚠⚠ **PRE-REGISTER BOTH OUTCOMES.** §1.-169 measured: `eps_tot_perm`/RER long-run **−3.086 → −0.0019
(INSIDE)**, *and* **`TOTALGAP` 99 → 101** with **two unemployment legs flipping**. ⭑ Those were
measured against a **different twin** — three stages have landed since, and §1.-192 changed the
unemployment gap's whole law. **Neither number binds today. Measure both.**
⛔ **KILL:** only a gate wall (§4). A worse `TOTALGAP` is **G6**, not a kill.

### 3.1 ⭐ STAGE 7 — THE FISCAL SECTOR ACCOUNTS AND THE HOUSEHOLD BLOCK *(70 rows, 38 portable)*

⭑⭑⭑ **THE SECTOR ACCOUNTS ARE A CLOSED SYSTEM AND PORT AS ONE.** `au_pac.mod:3212`–`:3281`:
`i_F/i_G/i_H/i_N` (`:3212`–`:3221`) · `yf_F/yf_G/yf_H/yf_N` (`:3224`–`:3233`, reporting) ·
`tau_F/tau_N/tau_G` (`:3236`–`:3242`) · `b_F/b_G/b_H/b_N` (`:3245`–`:3254`) ·
`w_F/w_G/w_H/w_N` (`:3257`–`:3278`) · `w_G_res` · `tr_H_fisc` · `tau_G_res` · `b_ROW`.
⚠ **`b_F`/`b_G`/`b_H`/`b_N`/`b_ROW` ARE NET-LENDING OBJECTS AND HAVE NOTHING TO DO WITH THE `b_*`
BELIEF VAR** — §1.-174 recorded that confusion once; do not repeat it.

**Also fiscal:** `:2951` `rev_res_gap` · `:2953` `gov_debt_res` · `:3345` `tau_GST_gap` ·
`:3351` `tau_stamp_gap` · `:3371` `tau_CIT_gap` · `:3459` `cp_gap`.
⭐ **`tau_GST_gap` is `pQ_nm`'s ONLY remaining MISSING belief state, worth 4.84 %** — it is the one
row in this stage that moves **Check B**. ⛔ `a_to_stamp = 1.50` is **CLOSED** (register §5).
⭑ **`cp_gap` is the sovereign premium and it is the AU half of `alpha_s_rlong`'s missing leg**
(§1.-194) — landing it does **not** unblock that leg (`i_10y_eh` is the closed ruling), but it is
named here so the next reader does not re-hope.

**Household / financial (34):** `:2753` `pv_yh` · `:2761` `pv_r_lh_gap` · `:2770` `dln_c_star_bar` ·
`:2774`–`:2786` the user-cost chain `uc_k`, `rp_k`, `cg_k`, `uc_k_gap`, `dln_uc_k` ·
`:2806`/`:2813` `dln_ib_star_bar`, `dln_ih_star_bar` · `:2809`/`:2816` `dln_ib_1`, `dln_ih_1` ·
`:3204` `dln_ph` · `:3209` `ph_gap` · `:3354` `to_gap` · `:3357` `d2y_gap` · `:3362` `DSR_gap` ·
`:3368` `dep_inc_gap` · `:3385` `prop_H_real_gap` · `:3388` `fwstock_gap` · `:3392` `wealth_gap` ·
`:3399` `s_H_gap` · `:3406` `yh_inc_agg` · `:3408` `yh_dis_rep` · `:3411`–`:3417` `BLR_hat`,
`MAPI_hat`, `MAPU_hat` · `:3421` `dy_bar_gap` · `:3427`–`:3443` `uc_h_gap`, `tau_prop_gap`,
`ph_eq`, `uc_trend`, `i_dep` · `:2587`/`:2590` `ln_C_star`, `ln_C`.

⭐ **`uc_k` IS THE KEYSTONE OF THIS STAGE.** It is the **only external reader of STAGE 5's whole
credit chain** (`i_au`, `lev_nfc_gap`, `s_COE`, `s_LB_firms`, `s_BBB`, `i_COE`, `i_LB_firms`,
`i_BBB`, `wacc`), which is why that chain was left inert at §1.-194. ⚠ **But `i_COE`/`i_LB_firms`/
`i_BBB` read `i_10y`, a LEVEL where the twin has only `AU_I10Y_GAP`, a gap — so landing `uc_k` is
necessary and NOT sufficient.** Adjudicate that mismatch explicitly before building.

⭑ **P69's data is CLEARED**: `data/house_price_spliced_ext.csv`, **267 obs, 1959Q3–2026Q1, zero
blanks**, so `dln_ph`/`ph_gap` are **UNPORTED, not UNAVAILABLE**. ⚠ P69's own open question is the
dwelling **DEFLATOR** (`p_IH_level - p_C_level`), not the price index — **do not conflate them**.
⛔ **`uc_h_gap` was built and then multiplied by `a_ih_uc = 0`** (Check J's founding case): port it
zero-weighted **with a live assertion that it is still zero**.

**RE-SEQUENCED INTO THIS STAGE, each with its reason on file:**
`pi_Q_dw` (`:2539`) + `p_Qdw_level` (`:2541`) from STAGE 4 — their nearest live reader is `ph_eq`;
`s_COE` (`:2838`) from STAGE 3 — its only reader is `i_COE`; `i_lh` (`:3198`) from STAGE 5 — every
reader is here; `wt_H_real_gap` (`:3375`) + `tr_H_real_gap` (`:3380`) from STAGE 3 — `tr_H_real_gap`
reads `tau_G`/`tau_G_res`, which land here. ⚠ **The LIVE forms read `yhat_au`; the BELIEF forms
(`aux_consumption.mod:225`) read the four-sector split. Two laws, Zimic split, port both.**

**ACCEPTANCE.** ⭐ `tau_GST_gap` moves Check B and nothing else in this stage should. `pilot_gate`
ALL PASS. **Expect `TOTALGAP` to move** — this is the biggest live block left.

### 3.2 STAGE 8 — THE BELIEF-VAR CLASS, THE QUASI-INDUSTRIES, THE SHARES, AND THE SWEEP *(84 rows + guard work)*

**8a — G11 FIRST, AS ITS OWN STEP.** The insulated belief VAR is **12 equations,
`au_pac.mod:2075`–`:2109`**, reproduced verbatim in `belief_core_eqns.inc` — but **the core is never
cherrypicked**, so Check C's S2 can never pass on them. ⛔ **Mapping them to the same-named JOINT
equations is a CATEGORY ERROR**: joint `AU_YHAT_NM` is the **LIVE** law (`:2278`), not `b_yhat_nm`
(`:2075`). ⇒ build a **`MINT` relation whose S2 resolves against `belief_core_eqns.inc`**. It is a
**guard change, so it rides nothing** (§1.-78), and it needs **a negative control that fires**, as
`DDFORM` got. ⚠ `AU_G_GAP` and `AU_PI_M` have **no joint equation at all** — Check F's frozen pair,
a **different** fact.

**8b — the quasi-industries.** Mining/non-mining VA (`:2411`–`:2493`), non-market (`:2497`–`:2501`),
agriculture (`:2506`–`:2520`), dwellings (`:2525`–`:2546`), the GDP identity (`:2552`), non-farm
(`:3142`–`:3148`), `yhat_nmk_dem` (`:3183`–`:3189`), the E-sum block (`:3124`–`:3136`), `ln_QN_cyc`
(`:2371`), `cf_ibm_gap` (`:2387`), `dln_k` (`:2366`), `g_dem_gap` (`:2645`), `dln_c` (`:2353`),
`dln_pop_bar` (`:3333`), plus STAGE 3's leftovers `pi_w_m`/`pi_w_nmk` (`:2449`/`:2452`) and
`ln_N_m`/`ln_N_nmk`/`ln_N_ag`/`ln_N_nonfarm` (`:2446`/`:2501`/`:2516`/`:3146`).

⭐⭐⭐ **`ln_N_nmk` IS THE BEST-EVIDENCED ROW IN THE WHOLE REMAINING PROGRAMME, AND §1.-192 MEASURED
WHY.** Production's `ln_n_level` (`:2196`) is a four-sector composite whose non-market leg carries
`share_n_nmk = 0.31` — **the sector government spending drives**. The twin's aggregate employment
host has no non-market leg, and that is the measured reason **a spending increase RAISES
unemployment in the twin** (`eps_g/unemployment_*`, certified −0.385, twin +0.142). ⛔ **G12 still
holds — expect Tier C `BLOCKED`** (production's own `:2497` comment: *"NOT IRF-neutral"*; §1.-186
ruled it out of scope) — **but land Tier A/B and score it on those two legs.**

⚠ **`dln_wdr`/`ln_wdr` are already REFUSED as coverage rows** (Check C S2, §1.-190): the twin's world
demand is observed data with no law. They stay unadjudicated unless the twin grows one.

**8c — the nominal shares and the tilt satellites.** `:2555`–`:2583` `share_*_nom` (14) ·
`:3159`–`:3180` `tilt_cst/gds/svc` and the `yhat_*_rep` / `ln_q_*_rep` leaves (10).
**G13: mostly reporting-only, port last, still name the twin equation and still pass S2.**

**8d — ⛔⛔ THE DOCUMENTATION AND GUARD DEBT. CHECKS U, W AND I ARE ONE JOB.** All three are
measured, so nothing is left to scope:

| check | the exact finding | fix |
|---|---|---|
| **I** | `documentation/rdp/sections/S02_overview.tex:360` claims **50 exogenous, 50 shocks, 300 parameters**; live is **76 / 76 / 529** (endo **209**, aux 62) | one sentence, ⛔ **not alone** |
| **U** | `S11_properties.tex` carries 3 stale exhibit numbers: T1 pass **73 → 69**, T2 pass **4 → 7**, T3 outside **82 → 80** | re-read from the generated reports |
| **W** | the frozen parity record is stale on **3** reports — `pf_gates_twin`, `tot_parking`, `rb3a_probe` | re-freeze and re-hash **after** the final battery, never before |

⭑ **Fixing one alone makes the section look current when it is not** — that is why they are one job.
**Also here:** Check X `S3:AU_DPOP_BAR` (⭑ the pin file already carries **two worked examples**,
`AU_PCOM_BAR` and `AU_YHAT_US`, of how to adjudicate this exact question) and `S4:hpac_structural`;
Check F's two advisories (`AU_YHAT_NMK_GAP`, `AU_YHAT_DW_GAP` are *"NO LONGER FROZEN — prune the pin
line"*); and **`eps_s/dwelling_investment_pct`**, the sign regression §1.-188 caused.
✅ **Check Y's `fiscal.m:36` item is CLOSED** — §1.-192 adjudicated it a guard-regex false positive
and fixed the regex. **Do not re-open it.**

**8e — the sweep.** Full battery **twice**; every guard on one tree; regenerate and commit
`coverage_inventory.csv`; re-freeze the parity record; **write the M7 equivalence driver.**

### 3.3 ⛔ STAGE 6 — TRADE. **LAST, AND EXPECTED TO COME BACK MOSTLY `BLOCKED`** *(36 rows, 2 portable)*

**Exports (4):** `:2964` `x_gap` · `:2970` `dln_x_res` · `:2973` `dln_x_nonres` · `:2976`
`dln_x_res_cap`. **Import chain (13):** `:3000` `ln_m_ne_level` · `:3012` `m_ne_gap` · `:3016`
`dln_m_ne` · `:3020` `ln_m_e_level` · `:3024` `ln_d_iad_e` · `:3028` `ln_m_e_eq` · `:3032` `m_e_gap`
· `:3036` `dln_m_e` · `:3039`–`:3060` `p_M_ne_star_level`, `pi_m_ne`, `p_M_e_star_level`,
`p_M_e_level`, `pi_m_e`, `pi_m`, `p_M_ne_level`. **Export prices (3):** `:3075` `p_X_star_level` ·
`:3078` `p_X_level` · `:3081` `pi_x`. **External accounts (6):** `:2934` `tb_gap` · `:2936`
`inc_out_gap` · `:2938` `nfa_gdp` · `:2941` `nfa_bar` · `:2945` `ca_gap` · `:2948` `gni_gap`.
**Nominal reporting (8):** `:2908`–`:2923` `ln_YEN`, `ln_XN`, `ln_MN`, `ln_CN`, `ln_IBN`, `ln_IHN`,
`ln_GN`, `tbn_gdp` — **G13**.

⭑ **PORTABLE TODAY: `ln_d_iad_e` and `nfa_bar`. THAT IS ALL.** Everything else reads `piQ` /
`pQ_level_nm` / `pQ_level_nm_cyc` directly, or an AUD commodity level (`pcm_aud_level`,
`p_oil_aud_level`, `p_fuel_aud_level`) that is `e_level`-blocked and therefore spine-blocked.

⚠ **`pi_m` (`:3056`) IS ALREADY REFUSED AS A COVERAGE ROW** (Check C S2): the twin's `AU_PI_M` is
production's **satellite** `var_pi_m`, not the realised `w_m_ne*pi_m_ne + w_m_e*pi_m_e` aggregation,
and it has **no joint equation** — it is one of Check F's two frozen states. ⭑ Porting the
energy/non-energy split is what would make that row adjudicable, **and that split is spine-blocked.**
⛔ **`kappa_nfa = 0` is a CLOSED item** — zero-weighted with an assertion, never re-litigated.

⇒ ⭐ **RUN STAGE 6 ONLY AFTER 7 AND 8, AND EXPECT `BLOCKED`. If G16's data search has landed by
then, run it FIRST instead — it is the stage that search unlocks.**

---

## §4 HOW TO RUN — each rule from a measured failure

```
zsh dd_twin/run_block_check.sh <block> <tag>   # block -> build_joint -> Check B   ~1 min
zsh dd_twin/run_step.sh <tag>                  # the full battery                  ~5 min
python3 dd_twin/aux/check_frozen_states.py --negative     # NOTE: --negative, not --neg
python3 dd_twin/aux/diff_legs.py <before.csv>             # LEG VERDICTS, never totals
```

**The guard sweep, in one line** (⭑ **Check D is new — `check_param_shadowing`**):
```
for g in check_belief_fidelity check_frozen_states check_coverage check_provenance \
         check_claim_names check_twin_claims check_cherrypick check_ledger_freshness \
         check_twin_structure check_twin_alignment check_param_shadowing check_equivalence \
         check_twin_irf check_frozen_parity; do printf "%-26s " "$g"; \
  python3 dd_twin/aux/$g.py 2>&1 | grep -E "^(CHECK|\[)" | tail -1; done
```

1. ⛔⛔⛔ **NEVER LAUNCH A BATTERY DETACHED (`nohup … &`).** Poll for `dd_twin/<TAG>.done` — **the
   token, not the exit code.**
2. ⛔⛔ **A DIFF AGAINST A STALE ARTEFACT ALWAYS PASSES**, and it did again at §1.-194: an aborted
   run wrote no legs file and `diff_legs.py` cheerfully reported **IDENTICAL**. **Check the
   after-image's mtime is newer than the snapshot before believing any diff.**
3. ⚠ **AN INSTRUMENT THAT DID NOT RUN READS EXACTLY LIKE ONE THAT RAN AND FOUND NOTHING.** Confirm a
   control by **its own token line**.
4. ⛔ **`run_block_check.sh` LOADS `dbase_updated.mat` FROM THE PREVIOUS BLOCK.** A `build_dbase.m`
   change needs the **full pilot**.
5. ⭑ **SNAPSHOT `dd_twin/parity/equivalence_legs.csv` BEFORE EVERY BATTERY.**
6. ⭑ **ONE MATLAB AT A TIME** — but guards, greps, inventory work and adjudication are MATLAB-free
   and belong **off** the critical path. Do STAGE-8d's documentation work while a battery runs.
7. ⭑ **Judge by report tokens, not exit codes.** The pilot log always carries **one** intentional
   abort — the preprocessor-bug probe (§1.-73).
8. ⚠ **A `tail -1` token summary can capture a partial read.**
9. ⭑ **Run the tree TWICE at every stage boundary** and record both.
10. ⭑ **A stage with no model change needs no battery** — say so rather than running one for form.
11. ⭑⭑ **NEW (§1.-194) — `dyn_ols` PARSES THE `.mod` EQUATION, SO A NEW REGRESSOR IS A NEW `dyn_ols`
    DEPENDENCY, even when the estimate is only a comparator.** Build a new state's HISTORY **above**
    every `dyn_ols` call that touches its equation, or the pilot aborts with *"Variable X is not
    available in the database"*.
12. ⭑⭑ **NEW — WRITE A DIFFERENCE AS TWO ADDITIVE REGRESSORS SHARING ONE PARAMETER**, never
    `p*(A - B)`. `prices.mod:508` records the mirror case. Algebraically identical; only the parser
    can tell them apart.

---

## §5 THE RUN LEDGER
`dd_twin/aux/m6_run_ledger.txt`, one line per step:
```
<stage> | <date> | LANDED/PARTIAL/BLOCKED/KILLED | COVERAGE | TOTALGAP | INSIDE | CheckB MEAN(LIVE) | residue
```
⭑ **RULINGS AND RESIDUE, never values.** ⛔ **A `PARTIAL` or `BLOCKED` stage still writes its
findings document** (G14).

---

## §6 ⭑⭑⭑ TRAPS — `M6_LONG_RUN.md` §6 is binding. 1–12 carry over. **13–16 are new and were paid for in STAGES 3–5.**

1. ⛔⛔ **THE ZIMIC SPLIT IS EVERYWHERE.** Production carries **two laws** for the same name — a
   BELIEF one only the mint sees, and a LIVE one the joint model runs. **Ask WHICH ONE, and read the
   JOINT model, not the block file.**
2. ⛔⛔ **THE EQUATION AND THE HISTORY MUST AGREE.** Broke WALL 1 twice. **Any repoint of a state
   repoints its constructed history too.**
3. ⛔ **A HISTORY STATISTIC DOES NOT BOUND AN IRF** (§1.-189); **a magnitude bound does not bound a
   sign** (§1.-167).
4. ⛔ **AN OBJECT THE TWIN *HAS* IS NOT AN EQUATION THE TWIN *REPRODUCES*.** Check C's S2 is the only
   thing that separates them, and it refused rows from §1.-189, §1.-192 **and** §1.-193.
5. ⛔ **THE dd/PF CONTAINER FORBIDS ONE RESIDUAL IN TWO EQUATIONS.**
6. ⛔ **READ THE VALUE, NOT THE COMMENT; READ THE EQUATION, NOT THE SERIES NAME.**
7. ⚠ **A PIN WITH A WRITTEN EXPIRY MUST BE RE-ADJUDICATED.** Grep `twin_claims_pin.txt` each stage.
8. ⚠ **A NEGATIVE CONTROL THAT SILENTLY STOPS FIRING IS WORSE THAN NO CONTROL.**
9. ⚠ **CHECK R'S FIX IS TO REPHRASE, NOT TO PIN.**
10. ⚠ **CHECK YOUR PRE-REGISTRATION AGAINST ITSELF** — and §1.-194's **half-refuted its own expected
    payoff before the edit**, which is the point of writing it down first.
11. ⭑ **A STRUCTURAL ZERO IS WRITTEN OUT AND ASSERTED, NOT DROPPED** — ⛔ but only when BOTH its
    objects exist.
12. ⚠ **A REPOINT IS NOT ALWAYS STRUCTURALLY NEUTRAL.** Do not assert `endo` is unchanged.
13. ⛔⛔⛔ **NEW — `dyn_ols` RESOLVES PARAMETERS BY *SUBSTRING*** (`parse_ols_style_equation.m:322`,
    `strfind`). A new name containing an existing one hands **every OLS equation reading the SHORTER
    name a vector where it expects a scalar**, and the error names **neither parameter**. ⭑⭑ **THE
    CRASH IS THE LUCKY CASE**: it fires only if a `dyn_ols` equation reads the shadowed name.
    §1.-192 shipped `au_rho_hstar` over `au_rho_h` and it stayed **silent** because that stage had
    retired the block's last `dyn_ols` call. **Check D catches the pair; G18 says RENAME.**
14. ⛔⛔ **NEW — A SENTENCE BESIDE A NUMBER GOES FALSE WHEN THE NUMBER MOVES, AND IT HAPPENED IN
    THREE CONSECUTIVE STAGES.** `govt_shock.m` printed *"unemployment falls, the rate rises"* one
    line under **+0.43 pp** and **−0.045 %/q**; `pf_e2_e3` claimed a correctness wall its own table
    contradicted; `financial.mod` called the foreign block *"ABSENT AND DISCLOSED"* after it landed.
    ⭑ **THE FIX IS TO DERIVE THE SENTENCE FROM THE NUMBER** where that is possible (`sgnword` in
    `govt_shock.m` is the pattern); **where it is not, GREP FOR IT BEFORE THE BATTERY DOES.**
15. ⛔ **NEW — THE SPINE IS NOT A LEAF.** `piQ`'s `DATA:` blocker reaches the **nominal FX LEVEL**
    through `e_level`'s PPP anchor, and from there the whole commodity/energy/import-price chain.
    **Before calling anything in STAGES 4/6 portable, check whether it reads the spine.**
16. ⚠ **NEW — PORT A ROW IN THE STAGE WHERE ITS TWIN-SIDE READER EXISTS.** Porting earlier
    manufactures a Check-J state and buys a coverage point with no economics behind it. This rule
    re-sequenced `s_COE`, `i_lh`, `pi_Q_dw`, `p_Qdw_level` and four commodity levels across three
    stages — **and it is why STAGE 5's seven foreign equations landed WITH the `alpha_s_pi` leg and
    not before it.**

---

## §7 WHAT IS **NOT** IN THIS PROGRAMME
⛔ **No re-estimation** (G5; that is M8). ⛔ **No ratchet re-pinned, in either direction** (G7).
⛔ **Production (`dynare/`) is READ-ONLY, never run, never written.** ⛔ **No object substituted for
a missing one** — G3(c) is refused for exactly that reason. ⛔ **Tier C of the non-market block stays
out** (G12). ⛔ **The definition of done is not changed by a session** (G10). ⛔ **CLOSED ITEMS ARE
NOT RE-LITIGATED**: `theta_cost=0`, `lambda_hyst=0`, `kappa_nfa=0`, `beta_s_tot=0.0003`,
`lambda_rw_lvl=0.055`, `b_fill_n=0`, `a_to_stamp=1.50`, the imposed +1 PV restriction, the insulated
belief VAR, the hand-rolled m=1 MCE recursion, ⭑ **and R-B3 / `i_10y_eh`** (§1.-89, killed at K6
§1.-101 — option (b) is the **permanent** stance). ⛔ **No commit, push, branch or stash unless the
principal asks.**

## §8 NON-NEGOTIABLES
Mark claims `[stated]` / `[inferred]` / `[assumed-absent]`. **Pre-register before editing** (P3.a),
with predictions, kill clauses and **a control shown to FAIL**. Comparator bands are WARNINGS;
**gate walls BLOCK**. **Record a kill as fully as a landing, and report what got WORSE as prominently
as what improved.** **When a measurement refutes something published — including in this document —
WITHDRAW IT IN THE RECORD.** ⭑ **And do not stop for anything not on the stop list.**
