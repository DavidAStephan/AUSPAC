# PRE-REGISTRATION — M6 **STAGE 8b, TRANCHE 1**: wave 0's portable accumulators

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin BEFORE: `endo 291 (aux 64) | orig_endo 227 | exo 105 | param 649`, `mod_sha1 447844a2bb2d` | repo-head: 662c0e94 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-29 -->

**Preceded by STEP L3 (the last two closure rows) and STEP L4a (four pin adjudications), both of
which are PIN-ONLY and carry NO model change — so by run-rule 10 they need no battery and get none.**

---

## §1 THE SCOPING THAT CAME FIRST — 8b is not one job, and the waves say so

Computed over the reference graph, restricted to the 8b line ranges (`:2411`–`:2493`, `:2497`–`:2501`,
`:2506`–`:2520`, `:2525`–`:2546`, `:2552`, `:3124`–`:3136`, `:3142`–`:3148`, `:3183`–`:3189`,
`:2446`–`:2452`): **44 unadjudicated rows.**

⭐ **THE FOUR EXTERNAL BLOCKERS WERE THREE OF THE DRIVER'S OWN FOUR TRAPS**, and clearing them was an
**adjudication job, not a porting job**:

| blocker | gated | verdict taken (STEP L4a, pin-only) |
|---|---|---|
| `dln_lambdaN` | **7 of 44** | **SUBST** — and its parent `ln_lambdaN`'s `PORT` claim was **downgraded** (§2) |
| `dln_pop_bar` | **7 of 44** | **PORT** — a genuine coverage row that had never been pinned (§2) |
| `dln_wdr` | 1 | **left UNADJUDICATED**, per §1.-190's standing refusal — not re-opened |
| `e_level` | 1 | spine-blocked; reads `pQ_level_nm_cyc`, adjudicated SUBST at STEP L3 |

After L4a: **30 of the 44 are reachable in 6 waves; 14 remain blocked**, and **11 of those 14 hang off
one simultaneous cycle** — `yhat_nmk_dem` ↔ `ln_Q_nmk_dem` ↔ `dln_Q_nmk_dem`, the knowledge-services
demand block. ⭐ That cycle, not a missing row, is the keystone of the rest of 8b.

⛔⛔ **AND WAVE 0 IS NOT UNIFORMLY PORTABLE, WHICH IS THE SCOPING'S REAL RESULT.** Of its 13 rows,
**five** are accumulators or identities over objects the twin already carries; the other **eight**
need sector VA objects the twin does not have — the pin's own `dln_y_star` note says it: *"the twin
has a two-way mining/non-mining split and NO non-market, agriculture or dwellings-VA objects."*
⇒ **8b is largely a MODEL-BUILDING job, not a porting job**, and this tranche takes only the part
that is genuinely a port.

---

## §2 THE FIVE ROWS

| production | `:line` | twin | note |
|---|---|---|---|
| `ln_K_m` | `:2410` | `AU_KM_L = AU_KM_L(-1) + AU_DLN_KM + au_g_y/100` | mining capital LEVEL; `dln_k_m` is already `PORT` as `AU_DLN_KM` |
| `ln_K_dw` | `:2528` | `AU_KDW_L = AU_KDW_L(-1) + AU_K_DW_G + au_g_y/100` | dwelling-services capital LEVEL; `dln_k_dw` is already `PORT` as `AU_K_DW_G` |
| `dln_y_star_dw_rep` | `:2535` | `AU_DLN_YSTAR_DW_REP = au_kappa_qh*AU_K_DW_G(-1)` | one line; **new parameter `au_kappa_qh = 0.95`**, READ |
| `yhat_nonfarm` | `:3143` | `AU_YHAT_NONFARM = AU_Y_GAP - au_w_qn_ag*AU_YHAT_AG_GAP` | `au_w_qn_ag = 0.0213` **already live** at production's value |
| `ln_Q_div` | `:3129` | `AU_Q_DIV_L` — the expenditure accumulator | see below |

⭐ **`ln_Q_div` IS `AU_YHAT_DOM`'S EXPRESSION WITH ONE DELIBERATE DIFFERENCE, AND THE DIFFERENCE IS
PRODUCTION'S OWN.** Both sum the same seven expenditure growths plus the three inventory deltas, but
`yhat_dom` carries government consumption at `(1 − w_nm_g)*w_gc` — the market-input slice only —
while `ln_Q_div` carries the **full** `w_gc`. ⛔ **So it is written out in full rather than as
`AU_YHAT_DOM + drift`**, which is the shortcut a reader would reach for and which would silently
drop production's government asymmetry. The `yhat_dom` pin note already records that asymmetry as
"production's economics".

⚠ **UNIT CLASS: FRACTION throughout**, with every `/100` bridge visible, matching `AU_YHAT_DOM` and
`AU_K_DW_G` in the same file.

⛔ **ALL FIVE ARE PORTED UNWIRED.** Their production readers are `ln_QN_m`, `ln_QN_dw`, `dln_y_star_dw`,
`yhat_div` and `ln_Q_nonfarm` — every one of them still UNADJUDICATED and in a later 8b wave. The
equations land; the wiring waits for the wave that needs it.

⛔ **`ln_pot_trend` IS STILL DEFERRED, AND ITS STATED REASON HAS NOT EXPIRED.** The driver defers it on
a **unit class** that cannot be settled until its readers exist — `ln_QN_m`, `ln_QN_nmk`, `ln_QN_dw`,
all still unadjudicated and none in this tranche. Nothing here reads it. Deferred again, deliberately.

---

## §3 PREDICTIONS AND KILL CLAUSE

| # | prediction |
|---|---|
| **P1** | **ZERO of 136 legs change verdict, sign or peak quarter** — all five are unwired states with no live consumer. |
| **P2** | `endo 291 → 296`, `orig_endo 227 → 232`, `exo 105` unchanged, `param 649 → 650` (`au_kappa_qh` only). ⚠ `aux` NOT predicted. |
| **P3** | Check B unchanged: 100.0 / 99.9, sign 33/33, missing 0. |
| **P4** | COVERAGE **107 → 112**; UNADJUDICATED **164 → 159**. |
| **P5** | TOTALGAP 99, INSIDE 12, DEFECT 33, UNPORTED 66 — all at pin. |

⛔ **KILL CLAUSE.** Any leg moving verdict/sign/peak refutes "unwired". Stop and attribute before
anything else lands.

---

## §4 CONTROLS — measured pre-edit, structural where possible

| control | assertion |
|---|---|
| **C1** | `au_kappa_qh` equals production's `kappa_qh` to 1e-12, READ from `model_object.json`; and `au_w_qn_ag` still equals `w_qn_ag` (it is pre-existing and this row now depends on it). |
| **C2** | **All five are UNWIRED, asserted structurally** — every code line mentioning each name is one of the shapes an unwired port has (declaration, `[name=]` tag, own LHS, or the continuation lines of its own equation). The L1/L2 form, not a count (trap 40). |
| **C3** | ⭐ **`AU_Q_DIV_L` DID NOT SILENTLY BECOME `AU_YHAT_DOM`**: its government term must be `au_w_gc*` and **not** `(1 - au_w_nm_g)*au_w_gc*`, asserted on code lines. This is the specific shortcut the equation invites, and it would drop production's asymmetry without changing any count. |
| **C4** | Histories: `AU_KM_L`, `AU_KDW_L`, `AU_Q_DIV_L` are accumulators — built by cumulating their own increments from a zero start, and asserted **finite and non-constant**. `AU_YHAT_NONFARM` and `AU_DLN_YSTAR_DW_REP` are maps of existing series and are asserted to have **non-zero variance** (`> 0` form — live objects with data behind them, trap 29's boundary). |
| **C5** | Every history is read **below** where its inputs are written (run-rule 29, written after L1's cold-pilot death), and the cold `run_pilot` probe is run **before** the battery (run-rule 20). |
