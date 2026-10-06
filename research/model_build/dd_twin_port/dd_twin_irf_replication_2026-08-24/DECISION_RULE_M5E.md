# DECISION RULE — M5 STEP E: SPEND `yhat_nm`. THE h-SLOT REPOINT, AND A SECOND REPOINT REFUSED ON A MEASUREMENT

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1(joint): 4a8a604941e1 | repo-head: f4b6ca86 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-27 -->

Pre-registered under `WORKFLOW_dd_twin_FULL_FIDELITY_PORT.md` **P3.a**, **before any edit**.
Executes `research/model_build/dd_twin_port/WORKFLOW_dd_twin_M5E_YHAT_NM_REPOINT.md`. Follows M5 STEP D (§1.-187,
`bb57192d`). Production READ-ONLY, never run, never written.

> ⚠ `twin-mod-sha1` above is `sha1(dd_twin/model/consumption_joint.mod)` truncated to 12 —
> **the recipe is stated because prior drivers' values are not reproducible from any script in
> the repo** and I could not reproduce `48dfb77d8976`. Recorded rather than guessed.

---

## §0 STATE — VERIFIED, and three of the driver's §0 lines corrected

| driver §0 says | verified |
|---|---|
| repo head `c005a98e`, tree CLEAN | ⚠ head is **`f4b6ca86`** (the driver's own commit). Tree CLEAN ✅ |
| `endo 196 (aux 61) \| exo 67 \| param 509` | to be re-confirmed by `build_joint` on the first run |
| Check C COVERAGE 47/377 = 12.5 % | to be re-confirmed |
| Check F frozen 2 (`AU_G_GAP`, `AU_PI_M`) | ✅ `frozen_states_pin.txt` |
| Check B 98.4 / 98.3, sign 32/32 | to be re-confirmed |
| `TOTALGAP` 102, `INSIDE` 9 — left failing, **do not re-pin** | ✅ honoured, §5 |

⛔ **AND ONE SUBSTANTIVE DRIVER CLAIM IS ALREADY REFUTED BEFORE ANY EDIT.** Driver §2.3:
*"⚠ Also note production takes it at `(-1)`; the twin reads it contemporaneously."* **FALSE.**
`imports.mod:176` reads `chi_m_cyc_w*AU_Y_GAP(-1)`, and the block's own comment at `:172-174`
states the timing deliberately (*"production's TIMING: the index contemporaneous, the output gap
at (-1)"*) `[stated]`. **The twin's timing is already production's.** Recorded here, not silently
skipped.

---

## §1 ⭑⭑⭑ THE ENUMERATION — every `AU_Y_GAP` code site, adjudicated one at a time

Driver §2.2: *"Enumerate every `AU_Y_GAP` reader and adjudicate it one at a time against what
production's counterpart equation actually reads. That enumeration IS most of the step."*
**Done. 25 code sites (comments excluded), every one carrying a production citation.**

### 1.1 ⭑⭑⭑ THE DIAGNOSTIC THAT MADE THE ADJUDICATION MECHANICAL, AND IT WAS ALREADY IN THE TREE

Production reads **three different objects** where the twin writes one name, and **the twin's own
coefficient folds already say which is which**:

| twin coefficient | its construction `[stated]` | ⇒ production's object |
|---|---|---|
| `au_ih_ygap_sr = b3_ih` | `dwelling.m:30`, **no fold** | `yhat_au` (`:2186`) |
| `b3_c = pprod('b3_c')` | `consumption.m:91`, **no fold** | `yhat_au` (`:2134`) |
| `au_n_ygap_sr = b5_n/w_qn_nm` | `employment.m:41` | **`yhat_nm_dem`** (`:2257`) |
| `au_binv_ygap = b3_ib/w_qn_nm` | `business_inv.m:144` | **`yhat_nm_dem`** (`:2231`) |
| `au_pq_ygap_sr = b2_pQ/w_qn_nm/100` | `prices.m:56` | **`yhat_nm_dem`** (`:2211`) |
| `chi_m_cyc_w = chi_m_cyc/w_qn_nm` | `imports.mod:143` | **`yhat_nm_dem`** (`:3008`) |

⭑ **A `/w_qn_nm` fold is present on exactly those four legs and absent on exactly the other two.**
Earlier sessions folded the coefficient correctly and left the object substituted — so the fold is
a *reliable signature* of a mis-pointed leg, not a coincidence. **The driver found one of these
four (`imports`); there are four.**

### 1.2 THE TABLE — 25 sites

**GROUP A — THE BELIEF CORE.** `AU_Y_GAP` here **is** production's `b_yhat_nm` / `var_yhat_nm`
(`belief_core_decl.inc:20-21` says so). Every satellite carries `var_yhat_nm` as an **eqtags
member** while `yhat_au` is an **untagged identity and not a member** (`aux_consumption.mod:143`
vs `:180`) `[stated]` — so the h-slot is `yhat_nm` and the rename is exact, not interpretive.

| site | production | verdict |
|---|---|---|
| `belief_core_decl.inc:25` `var AU_Y_GAP` | `b_yhat_nm` `:2075` | **RENAME → `AU_YHAT_NM`** |
| `belief_core_decl.inc:43`, the core residual for that state | production's `eps_q` | **follows automatically** — the generator derives the residual's name from the state's (`make_belief_core.py`, the varexo loop), so it is not a separate edit |
| `belief_core_eqns.inc:32-34` own law | `:2075` | **RENAME (lhs + rhs)** |
| `belief_core_eqns.inc:67` in `AU_PI_GAP` | `w_qn_nm*yhat_nm(-1)`, `aux_consumption.mod:190` | **RENAME** |
| `belief_core_eqns.inc:79` in `AU_U_GAP` | `w_okun_nm*yhat_nm`, `:195` | **RENAME** |
| `belief_core_eqns.inc:95` in `AU_YHAT_NMK_GAP` | `beta_nmk_c*yhat_nm(-1)`, `:175` | **RENAME** |

All six are **GENERATED**; the edit is to `aux/make_belief_core.py`, never to the `.inc`.

**GROUP B — THE BLOCK BELIEF TARGET LAWS (what the mint sees).**

| site | production satellite | verdict |
|---|---|---|
| `business_inv.mod:237` `AU_IB_NM_HAT` | `aux_business_inv_nm.mod:192` `var_ib`: `(1-rho)*(yhat_nm(-1) - sigma_nm*rKB_hat(-1))` | **REPOINT** |
| `dwelling.mod:290` `AU_IH_HAT` | `aux_housing_inv.mod:171` `var_ih`: `a_ih_y*(… + w_qn_nm*yhat_nm(-1) + …)` | **REPOINT** |
| `consumption.mod:363` `AU_YH_RATIO` | `aux_consumption.mod:228` `var_yh`: `a_yh_y*(… + w_qn_nm*yhat_nm(-1) + …)` | **REPOINT** |
| `employment.mod:229` `AU_N_HAT` | `aux_employment_nm.mod:200` `var_n`: `a_n_y*yhat_nm(-1)` | **REPOINT** |
| `prices.mod:466` `AU_PQ_HAT` | `aux_pQ_nm.mod:212` `var_pQ`: `a_pQ_y*yhat_nm(-1)` | **REPOINT** |

**GROUP C — THE `var_model` eqtags LISTS.** `business_inv.mod:168`, `dwelling.mod:185`,
`consumption.mod:251`, `employment.mod:173`, `prices.mod:357` — `'AU_Y_GAP'` → `'AU_YHAT_NM'`.
**REPOINT (5).**

**GROUP D — THE CONSTRUCTED HISTORIES.** ⛔ §6 trap 2 — *the equation and the history must agree*,
and it has broken the last two steps.

| site | what it builds | verdict |
|---|---|---|
| `business_inv.m:88` `force_ibh` | `AU_IB_NM_HAT`'s history | **REPOINT** |
| `dwelling.m:86` `f_ihh` | `AU_IH_HAT`'s history | **REPOINT** |
| `employment.m:95` `fy` | `AU_N_HAT`'s history | **REPOINT** |
| `prices.m:121` `Yp` | `AU_PQ_HAT`'s history | **REPOINT** |
| `belief_core_dbase.m:63` `fy` | `AU_YHAT_NMK_GAP` fallback — **dead since STEP B+C ships the history from `build_dbase.m`** | **REPOINT anyway**; a dead branch that reads as a fix is this repo's dominant failure mode |
| `consumption.m:173` `ygap` | `AU_YH_RATIO`'s history, which by its own comment follows the **LIVE** law `:2137` | ✅ **STAYS** |

**GROUP E — LIVE EQUATIONS READING `yhat_au`. ✅ ALL STAY.** ⛔ *A global rename would be a
category error* (driver §2.2), and this is the half that proves it.

| site | production | |
|---|---|---|
| `consumption.mod:402`, the LIVE household-income-ratio law | `:2137` `yhat_au(-1)*a_yh_y` | ✅ |
| `consumption.mod:416`, the LIVE payroll-tax-gap law | `:3348` `alpha_tau*yhat_au(-1)` | ✅ |
| `consumption.mod:493` host `b3_c` | `:2134` `yhat_au*b3_c` | ✅ |
| `dwelling.mod:325` host `au_ih_ygap_sr` | `:2186` `b3_ih*(yhat_au - yhat_au(-1))` | ✅ |
| `supply.mod:550` `AU_IV_STOCK` | `:3113` `psi_iv*yhat_au(-1)` | ✅ (STEP D's D1, already correct) |
| `supply.mod:369` `AU_U_GAP` Okun | ⚠ **no production counterpart**: production's LIVE `u_gap` `:2684` is `-ln_n_level + phi_lfp*lfp_gap`, an identity. The twin's reduced-form Okun on the AGGREGATE gap is a twin-native object, **UNPORTED, not mis-pointed** | ✅ stays; **recorded as a separate to-do** |
| `supply.mod:116`, `imports.mod:47` `varexo AU_Y_GAP` | declarations | ✅ / see F |

**GROUP F — THE `yhat_nm_dem` LEGS. ⛔ REFUSED ON A MEASUREMENT — §2.**

| site | production | verdict |
|---|---|---|
| `business_inv.mod:335` `diff(AU_Y_GAP(-1))` | `:2231` `((yhat_nm_dem(-1)-yhat_nm_dem(-2))/w_qn_nm)*b3_ib` | ⛔ **REFUSED** |
| `employment.mod:276` `AU_Y_GAP` | `:2257` `(yhat_nm_dem/w_qn_nm)*b5_n` | ⛔ **REFUSED** |
| `prices.mod:508` `AU_Y_GAP` | `:2211` `(yhat_nm_dem/w_qn_nm)*b2_pQ` | ⛔ **REFUSED** |
| `imports.mod:176` `AU_Y_GAP(-1)` | `:3008` `chi_m_cyc*(yhat_nm_dem(-1)/w_qn_nm)` | ⛔ **REFUSED** |

**GROUP G — THE LIVE TARGET's pv LEG, and it is the one genuine judgement call.**
`consumption.mod:463` `au_c_tw_y_live*AU_Y_GAP`, with `au_c_tw_y_live = a_c_yh*wpv(iY)`
(`consumption.m:310`). ⭑ **The `iY` state in that pv chain is unambiguously `b_yhat_nm`**: its row
is `A1(iY,[iY iI iPI]) = [lambda_q, -sigma_q, sigma_q]` (`consumption.m:269`), which is
`b_yhat_nm`'s law and no other state's. **Leaving it on `AU_Y_GAP` after the split would multiply
a pv weight by a series different from the state whose law generated that weight** — incoherent.
⇒ **REPOINT**, disclosed as a live-model change, not presented as free.
⚠ **NOT touched:** `A1(iYH,iY)` still carries the retired collapsed `w_qn_c_sum = 0.9787`
(`consumption.m:268`), a **disclosed, pre-existing** approximation (`consumption.m:78`). Repointing
the *state* is this step; re-weighting the pv chain is not, and conflating them would hide one
inside the other.

---

## §2 ⛔⛔⛔ THE SECOND REPOINT IS **REFUSED**, AND THE REFUSAL IS MEASURED, NOT PREFERRED

The driver's §2.3 offers the `yhat_nm_dem` repoint as *"small and isolated"*. **I measured the
object before wiring it and it is not fit to be spent.** All numbers from
`dd_twin/data/dbase_updated.mat`, 131 finite quarters `[stated]`:

| series | sd | **linear trend** | **over the sample** | sd(detrended) | corr with `AU_Y_GAP` |
|---|---:|---:|---:|---:|---:|
| `AU_Y_GAP` | 0.010077 | −0.0004 %/q | **−0.05 pp** | 0.010076 | 1.000 |
| `AU_YHAT_NM` | 0.011944 | −0.0051 %/q | **−0.67 pp** | 0.011785 | +0.340 |
| ⛔ `AU_YHAT_NM_DEM` | 0.034146 | **−0.0828 %/q** | ⛔ **−10.85 pp** | 0.013311 | **+0.095** |
| ⛔ `AU_YHAT_NM_DEM/w_qn_nm` | 0.058570 | — | — | — | +0.095 |

⭑⭑⭑ **THE 5.81× LEVEL RATIO IS ALMOST ENTIRELY A TREND.** Detrended, `AU_YHAT_NM_DEM` is only
**1.32×** `AU_Y_GAP`. **A gap that walks 10.85 pp across the sample is not a gap**, and three of
the four Group-F legs read it as a **LEVEL**.

**AND THE MECHANISM IS IDENTIFIED, not inferred:**
- Production makes the cancellation **exact by construction**: `dln_Q_nm_dem`'s steady state is
  `w_qn_nm*g_qnm` (`au_pac.mod:3728`) and `ln_QN_nm` trends at `g_qnm` (`:2486`), so
  `yhat_nm_dem = ln_Q_nm_dem − w_qn_nm*ln_QN_nm − …` (`:3156`) is **stationary by design** `[stated]`.
- The twin puts **one side on a ported constant and the other on its own data**:
  `AU_Q_NM_DEM_L` carries the imposed `+au_w_qn_nm*au_g_qnm/100` (`supply.mod:485`,
  `au_g_qnm = 0.75`) ⇒ **+0.4373 %/q**, but realises **+0.366 %/q** because the twin's
  `au_g_c/au_g_ib/au_g_ih/au_g_g/au_g_x/au_g_m` are all ported at 0.75 while the twin's data do
  not grow at 0.75; meanwhile `AU_QN_NM_L` (M5 STEP A's CES split) trends **+0.770 %/q**, so
  `au_w_qn_nm*AU_QN_NM_L` trends **+0.449 %/q**.
- **0.366 − 0.449 = −0.083 %/q**, which is `AU_YHAT_NM_DEM`'s measured trend **to three decimals.**
  `[stated]` The residual is fully explained.

⭑ **THIS IS M5 STEP A's `AU_WDR_DD` CLASS EXACTLY** — *a PORTED parameter is the WRONG OBJECT for
the twin's data* — and STEP A resolved it with a **DECLARED NORMALISATION**. Here the same class
sits under the whole expenditure decomposition, and a normalisation constant **cannot fix a trend.**

**WHAT REFUSING COSTS, STATED:** wiring it anyway would inject a permanent drift into four live
equations — the import ECM target, `pQ_level_nm`, `ln_n_level_nm`, and (through `diff`, which
converts the trend to a **constant**) a **−0.098 %/q** bias in non-mining business-investment
growth. **That is a certain regression bought with no fidelity gain**, because the object being
delivered is not production's object.

⛔ **THIS IS A TO-DO, NOT A LEDGER ROW.** §0 of the standing workflow: *a ledger row may record
only an IMPOSSIBILITY.* Nothing here is impossible — the trend is constructible away. It is
recorded in `FINDINGS_M5_STEP_E.md` and belongs to whoever re-opens `AU_YHAT_NM_DEM`'s `PARTIAL`
row (driver §3 item 6).

⚠ **AND IT IS A GUARD GAP, SIBLING TO THE ONE THE DRIVER ALREADY NAMES.** §3.7: *"No guard reads a
HISTORY'S SCALE."* **No guard reads a history's TREND either.** Check F asks whether a state
*can* move, Check J whether a coefficient is weightless, Check B whether coefficients match —
**none asks whether a series called a gap behaves like one.** Scoped, not built, in §7.

---

## §3 THE CHANGE, IN FULL — and every consequence I can name in advance

⭑ **THE MINT IS A PURE RELABEL.** The companion's coefficients, laws and topology are unchanged;
only the state's *name* moves. So the minted `h_pac_*` vectors must come back **numerically
identical**, and what changes is **which live series the joint model multiplies them by**. That is
the whole content of the step and it is what makes P4 a sharp test rather than a formality.

| # | change | files |
|---|---|---|
| **E1** | core state `AU_Y_GAP` → `AU_YHAT_NM` (6 sites, Group A) | `aux/make_belief_core.py` → regenerate the 3 `.inc` |
| **E2** | 5 belief target laws (Group B) | `business_inv/dwelling/consumption/employment/prices.mod` |
| **E3** | 5 `var_model` eqtags (Group C) | same five `.mod` |
| **E4** | 5 constructed histories (Group D) | `business_inv/dwelling/employment/prices.m`, `belief_core_dbase.m` |
| **E5** | the live pv-y leg (Group G) | `consumption.mod:463` |
| **E6** | `varexo AU_Y_GAP` added to `consumption.mod` and `dwelling.mod` — they still read it live (Group E) and it no longer arrives from the core decl. ⭑ The idiom is `imports.mod:47`'s, already working; `diff()` on a `varexo` is likewise established (`dwelling.mod:326` `diff(AU_POP_L)`, `fiscal.mod:154` `diff(AU_YSTAR_L)`) `[stated]`. `business_inv/employment/prices` need **no** `AU_Y_GAP` at all once E2/E3 land — Group F is refused, so their host legs keep reading it ⇒ **they need it too** | 5 `.mod` |
| **E7** | Check B's `STATE` map `'AU_Y_GAP': 'yhat_nm'` → `'AU_YHAT_NM': 'yhat_nm'` | `aux/check_belief_fidelity.py` |
| **E8** | ⛔ Check F's **negative control** at `check_frozen_states.py:89` names `AU_Y_GAP`, which stops being a core state ⇒ **the control would silently stop firing.** Repoint to `AU_YHAT_NM` and **prove it still fails** | `aux/check_frozen_states.py` |
| **E9** | `twin_claims_pin.txt:183` — the `AU_YHAT_NM` verdict whose **written expiry is this step** (§6 trap 8) → **re-adjudicate, do not carry** | `aux/twin_claims_pin.txt` |
| **E10** | `equivalence_ledger.txt:70` `UP-yhat_nm` — **DELETE**, the workflow M3 exit condition, not restate | `aux/equivalence_ledger.txt` |
| **E11** | coverage rows / Check C pin lines for the repointed equations | `aux/coverage_map_pin.txt` |
| **E12** | add `corr(AU_YHAT_NM_DEM, AU_Y_GAP)` and a **trend** line to `build_dbase.m`'s report — the §2 measurement made permanent | `data/build_dbase.m` |

⛔ **E6 CORRECTION, made before implementing rather than after:** the first draft of this table
said three blocks would stop needing `AU_Y_GAP`. **They do not** — Group F is refused, so
`business_inv.mod:335`, `employment.mod:276` and `prices.mod:508` still read it. All five
core-including blocks therefore need the `varexo` declaration. *A refusal in §2 changes §3, and
the two must be written together or one silently contradicts the other.*

---

## §4 NUMBERED PREDICTIONS

| # | prediction | instrument |
|---|---|---|
| **P1** | The joint model's `endo`/`exo` counts are **UNCHANGED** (196/67). E1–E5 rename and repoint; they create and destroy nothing. ⚠ `res_bc_y_gap → res_bc_yhat_nm` is a rename, not a new shock | `build_joint` count line |
| **P2** ⭑⭑⭑ | **EVERY MINTED `h_pac_*` COEFFICIENT IS UNCHANGED to 1e-12.** The companion is relabelled, not re-specified. ⚠ The h **constants** may move: four target histories change (E4), and the target constants are `dyn_ols`-estimated off them | block reports, `pilot_gate` WALL 5/5b |
| **P3** ⭑⭑ | **Check B `MEAN(LIVE)`, `REPRODUCED` and sign are UNCHANGED** (98.4 / 98.3 / 32-32) — Check B compares *coefficients*, and by P2 they do not move. ⛔ **If Check B IMPROVES, that is a red flag, not a win**: it would mean the map edit (E7) changed a score rather than a name, which is the failure this project catches | Check B |
| **P4** ⭑⭑⭑ | **EVERY IRF LEG MAY MOVE, AND MOST WILL.** `corr(AU_YHAT_NM, AU_Y_GAP) = +0.34` with sd ratio 1.19: a genuinely different series in slots worth 26.3 % (`pQ_nm`), 25.0 % (`ih`), 14.9 % (`n_nm`), 10.7 % (`ib_nm`), 8.9 % (`c`) of `\|h\|`. Predicted **> 100 of 136 legs change**, and **sign flips are possible and are NOT a kill** | `diff_legs.py` |
| **P5** | Check F: frozen set stays **2**; every SHARE **unchanged** — `AU_YHAT_NM` is endogenous in the joint model (`consumption_joint.mod:1626`) exactly as `AU_Y_GAP` was, so no |h| moves from live to frozen | Check F |
| **P6** | ⛔ **Check F's negative control still FAILS** after E8. A control that stops firing is worse than no control | `check_frozen_states.py --neg` |
| **P7** | Check C COVERAGE rises by **at most 1** and plausibly **0**. This step ports no new equation; it corrects the argument of equations already counted. ⚠ **I am NOT predicting a coverage gain, and if one appears I must say which row moved and why** | Check C |
| **P8** | `pilot_gate` **ALL PASS**; guards end at `B/S/V/C/L/R/T/F` PASS, `X` 2 OPEN, `U/W/Y/Z` pre-existing FAIL | full sweep |
| **P9** | ⛔ **Neither `TOTALGAP` nor `INSIDE` is re-pinned, whatever they do** — including if they get worse, which §1 of the driver says they may | Check Z |
| **P10** | ⚠ **Guards `V`, `C`, `R`, `T` break** (driver §6 trap 6 — *every step of this shape breaks all four*). Budgeted, and fixing them is part of the step, not a surprise | full sweep |

### ⛔ KILL CLAUSES
1. **KILL-1 — P2 fails.** Any `h_pac_*` coefficient moves by more than 1e-12 ⇒ the rename changed
   the companion's *algebra*, not just its labels ⇒ **revert and diagnose.**
2. **KILL-2 — WALL 5/5b loses bit-fidelity** against production's frozen literals ⇒ revert.
3. **KILL-3 — WALL 1 (identity inversion on history) exceeds 1e-6** ⇒ §6 trap 2, *the equation and
   the history disagree* ⇒ **fix the history, never weaken the wall.**
4. **KILL-4 — a SANE magnitude wall breaks** (`|yhat_au| < 2 %`, `|s_gap| < 5 %`) or a nominal
   bound (`pi_au < 0.15`, `pi_w < 0.50`), or BK/PF fails to solve ⇒ revert. **These BLOCK; the
   comparator bands do not.**
5. **KILL-5 — Check B's MEAN(LIVE) moves by more than 0.1 pp.** In EITHER direction. An
   improvement here means the guard edit bought a score (P3).
6. **KILL-6 — Check F's frozen set grows, or any SHARE falls** (a downward ratchet, driver §4).
7. **KILL-7 — the negative control in E8 passes** ⇒ the control is dead ⇒ fix before proceeding.

### ⚠ WHAT WOULD **NOT** BE A KILL
`TOTALGAP`/`INSIDE` worsening (P9). Sign flips (P4) — they are **disclosed and adjudicated**, not
reverted; §1.-167(1) already ruled that a tightening correctly shows as a worse score. Legs moving
outside the solver floor — **this step is not IRF-neutral and pre-registering neutrality would be
the error the driver §1 warns against.**

---

## §5 WHAT THIS STEP DOES **NOT** DO
⛔ No re-estimation (§1.-136; M8). ⛔ No ratchet re-pinned — `TOTALGAP`, `INSIDE`, `EIG_PIN`,
`zero_loaded_pin`, `target_convention_pin` all left as found. ⛔ Production never run, never
written. ⛔ Tier C of the non-market block stays out. ⛔ **Group F is refused, not silently
skipped** (§2). ⛔ The `w_qn_c_sum = 0.9787` pv-chain weight is **not** re-weighted (§1.2 Group G).
⛔ Checks U/W/I (driver §3.1) remain nobody's, and saying so is not the same as doing them.
⛔ `supply.mod:369`'s twin-native Okun is **not** ported (Group E) — production's live `u_gap` is a
different equation entirely and porting it is its own step.

## §6 NON-NEGOTIABLES
Production **READ-ONLY, never run, never written.** **No re-estimation.** **No object substituted
for a missing one** — and §2 is that rule *holding*: the refusal exists so a trending object is not
substituted for production's stationary one. Comparator bands are WARNINGS; gate walls BLOCK.
Claims marked `[stated]` / `[inferred]` / `[assumed-absent]`. **Record a kill as fully as a
landing; report what got WORSE as prominently as what improved — this step may score worse and
still be right. When a measurement refutes something published, WITHDRAW IT IN THE RECORD.**
**Never commit, push, branch or stash unless the principal asks.**

## §7 SCOPED, NOT BUILT — named so it is somebody's
1. **The trend guard.** A `check_gap_stationarity` over every state the twin calls a gap: assert
   `|trend × sample|` below a pinned bound, ratcheted with a hand-adjudicated verdict per state.
   `AU_YHAT_NM_DEM`'s −10.85 pp is its first finding and `AU_Y_GAP`'s −0.05 pp its negative
   control. **Not built here** — this step is already a repoint of 25 sites and §1.-78 says never
   two at once.
2. **`AU_YHAT_NM_DEM`'s trend itself** (§2) — the owner of `yhat_nm_dem`'s `PARTIAL` row.
3. **`supply.mod:369`'s Okun** — twin-native, no production counterpart ported.
