# DECISION RULE — M2a, the belief layer (driver `NEXT_SESSION_dd_twin_M2_BELIEF.md` §3.3 / STEP 2)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: 6bedf259de8e10aab131498e7b8f3a2168f56c52 | repo-head: 70cbc41a | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-25 -->

**Pre-registered BEFORE any model change. Amendments between passes only, recorded here.**
Rests on `CONSTRUCTIBILITY_INVENTORY_M2.md` (STEP 1). **Principal ruled 2026-08-25: execute M2a.**

---

## §1 THE OBJECT, `file:line` ON BOTH SIDES

**Production (`dynare/au_pac.mod`, READ-ONLY):**
- `pac_expectation_pac_c` `:2131` — `h_pac_c_constant + h_pac_c_var_<state>_lag_k * <state>(-k)`, **24
  frozen literal terms over 23 LIVE states**. Production carries **no** `var_model`/`pac_model` at
  all (grep returns nothing): its h-vector is minted **offline** in
  `dynare/aux/aux_consumption.mod` `:160-181` (a standalone 23-equation gap-space VAR) and pasted in.
- ⭑ **So production's construction is: weights minted from the BELIEF system, applied to the
  REALIZED system.** The two differ deliberately — that is what "INSULATED BELIEF VAR" `:2072` means.

**Twin (`dd_twin/blocks/consumption.mod`, `dd_twin/model/consumption_joint.mod`):**
- `consumption.mod:177` — `var_model(... eqtags = ['AU_HH_OCOR_L','AU_I_GAP','AU_I_GAP_LAG',
  'AU_PI_GAP','AU_YH_RATIO','AU_Y_GAP','AU_U_GAP','AU_TAU_PAYG_GAP'])` — **8 states**, and every one
  of those eqtags names a **LIVE** twin equation.
- `consumption_joint.mod:776/779/785/788` — the expectation is **already expanded to literal form**,
  `pe_* = h_const + h_var_<STATE>_lag_1*STATE(-1) + …`. ⭑ **The twin's APPLIED form already matches
  production's.** What differs is where the `h` come from.

⭑⭑⭑ **THE DEFECT, IN ONE SENTENCE:** production mints `h` from the **belief** system; the twin mints
`h` from its **own realized** system, because its `var_model` points at its live equations.
Measured (compiled values, `model_facts.py`): `au_taylor_rho = 0.9576` = production's **live**
`lambda_i`, where production's belief row uses `a1_i = 0.93`; `au_taylor_pi_r`/`au_taylor_u_r` are
live reduced forms where the belief row uses `alpha_i_belief = 0.0294` / `beta_u_belief = 0.0480`.

## §2 THE `/100`-CANCELLATION CHECK — run both ways, recorded (§2(A) of the driver)

The h-vector is **dimensionless in the state's own units**: it multiplies `state(-1)` and returns an
expectation in the host's units. So a unit-class error would show as a **100× or 1/100 h-value**,
not as a hidden bridge.
- **Way 1 (does a bridge cancel?):** production's belief rate law `:2096` writes `- beta_u_belief*(100*b_u_gap)`
  with `beta_u_belief = 0.0480` **native percent units** — a **visible** `*100` bridge, fraction-class
  `u_gap` into percent-class `i_gap`. The companion file `aux_consumption.mod:53` writes the same leg
  **pre-multiplied by 100** under the same name, i.e. it folds the bridge into the number instead of
  showing it. ⚠ **Same economics, two namespaces — and Check G fired on exactly this line while
  drafting, which is the guard working.** **Neither form hides a bridge from its own reader.**
- **Way 2 (is there an invisible one?):** the twin's `au_taylor_u_r = -0.0273056` is
  `-(1-lambda_i)*beta_u` with `beta_u = 0.644` — the **live** rule's own bridge, `policy.mod:116`
  labels it "REDUCED FORM, NEGATIVE". **No cancellation either way.**
⭑ **Recorded conclusion: the twin/production gap on this row is a WRONG-OBJECT gap (belief-rule vs
live-rule), NOT a unit-class gap.** ⚠ This is the §1.-163 class in reverse — there a *derived*
coefficient **hid** a bridge; here no bridge is hidden and the arithmetic must not invent one.

## §3 COEFFICIENT ARITHMETIC — measured off production's frozen literals, BEFORE the rule (P70's lesson)

⭑⭑⭑ **THE SINGLE MOST DECISIVE MEASUREMENT IN THIS RULE, and it re-orders the passes.** For each
block, the share of `sum |h|` in production's frozen vector that the twin's shipped companion
already carries:

| block | twin carries | missing | the three biggest missing states |
|---|---|---|---|
| `pac_c` consumption | ⭑ **92.7 %** | 7.3 % | `yhat_dw_gap` 2.56 %, `q_m_gap` 1.67 %, `yhat_nmk_gap` 1.59 % — **all three M3** |
| `pac_pQ_nm` | 61.7 % | 38.3 % | `piQ_hat` 11.10 %, `yhat_nmk_gap` 5.16 %, `tau_GST_gap` 4.83 % |
| `pac_n_nm` | 14.9 % | **85.1 %** | **`dln_pop_bar` 54.73 %**, `n_hat` 30.01 %, `g_gap` 0.20 % |
| `pac_ib_nm` | 5.3 % | **94.7 %** | **`u_gap` 57.33 %**, `ib_hat` 18.44 %, `yhat_nm` 10.71 % |
| `pac_ih` | 1.1 % | **98.9 %** | **`ih_hat` 49.30 %**, `yhat_nm` 24.95 %, `u_gap` 6.65 % |
| `pac_ib_m` | **0.0 %** | **100 %** | **`ib_m_hat` 97.61 %**, `pcom_bar` 0.97 %, `dln_pcom` 0.80 % |

⛔⛔ **THIS INVERTS THE OBVIOUS PASS ORDER.** Consumption — the richest companion, the one WALL 5
covers, and the natural first pass — is **already 92.7 % carried**, and **every one of its three
biggest gaps is M3-blocked**. Everything M2a could add to it today is worth **≈ 1.5 %** of the
vector's weight. ⭑ **On consumption, M2a is a P70-class scope-out: do the arithmetic before the
rule, and the arithmetic says don't.**

⭑⭑⭑ **AND THE BIGGEST MISSING WEIGHTS ARE THE BLOCKS' OWN PAC TARGETS, WHICH THE TWIN ALREADY
CARRIES** — `ib_m_hat` 97.6 %, `ih_hat` 49.3 %, `n_hat` 30.0 %, `ib_hat` 18.4 %, `piQ_hat` 11.1 %.
Production makes its target a **companion member** (`c_hat` is both target and `var_c`); the twin's
shipped companions do not. **That single omission is the largest recoverable weight in M2, and it
needs no new object at all.**

**Reach of the adopted pass 1 (`pac_ib_nm`),** against `business_inv.mod:126`'s current 2-state
companion `['AU_IB_NM_O','AU_RKB_GAP']`:

| state | production share | twin object | status |
|---|---|---|---|
| `u_gap` | **57.33 %** | `AU_U_GAP` | **present** |
| `ib_hat` | 18.44 % | `AU_IB_NM_TARGET` | ⛔ **NOT ADDABLE** — see below |
| `i_gap` | **5.92 %** | `AU_I_GAP` | **present** |
| `rKB_hat` | 5.29 % | `AU_RKB_GAP` | already carried |
| `yhat_nm` | 10.71 % | — | ⛔ **M3** |
| remainder (6 states) | ~2.3 % | mixed | later |

⛔ **CORRECTION, made before execution: `ib_hat` is NOT addable and the 81.7 % I first wrote is
withdrawn.** `ib_hat` is production's **target's own AR state** (`aux_business_inv_nm.mod:192`:
`ib_hat = rho_ib_aux*ib_hat(-1) + (1-rho_ib_aux)*(yhat_nm(-1) - sigma_nm*rKB_hat(-1))`). The twin's
Design II **defines** its target as the sum of its components (`AU_IB_NM_TARGET = AU_IB_NM_O +
sigma_nm_w*AU_RKB_GAP`), so adding it as a member would be circular. ⭑ **The twin's decomposition
has no analogue of production's `rho_ib_aux` smoothing layer — a real structural difference, and
NOT one a companion extension can repair.** Named here, owed later.

⇒ **Pass 1 recovers `u_gap` 57.33 % + `i_gap` 5.92 % ≈ 63.3 %** of production's `h_pac_ib_nm_*`
weight — against **5.3 %** today — **adding no new twin object**.
⭑ **The mechanism, and it is the one distinction that makes this tractable: COMPANION MEMBERS ARE
NOT TARGET COMPONENTS.** `var_model` supplies the *forecasting system*; `pac_target_info` decomposes
the *target*. Pass 1 extends **only** the `var_model` — the target, its components and the host are
untouched — so the minted `h` for `pe_ibnm_o`/`pe_rkb` gains terms in the new states without any
re-specification.
⚠ **`AU_Y_GAP` comes in as a REQUIRED DRIVER** of the mapped `u_gap` and `pi_au_gap` belief laws,
carrying the **aggregate-for-non-mining substitution `consumption.mod:256` already discloses**. It
is **not** claimed as a port of `yhat_nm` (10.71 %), and COVERAGE does not count it.

⚠ **STATED LIMIT, and it is the same one Check J carries: `|h|` share is NOT a variance
contribution.** A state with a small `h` and a large, persistent variance can matter more than this
table suggests. It is used here because it is **the metric production's own block comments use**
(`consumption.mod:243/256` quote 0.6 % / 0.4 % / < 0.01 % in exactly these units), so the
comparison is like-for-like — not because it is sufficient.

⭑ **COVERAGE still does not move.** No `pac_expectation_*` row can reach `PORT` while any state is
missing, so all six stay `SUBST → PARTIAL`. **M2a buys fidelity, not headline coverage**, and a
COVERAGE rise here would falsify this section.

## §3.1 ⛔⛔ A FLAG I RAISED AND MY OWN PRE-REGISTERED TEST KILLED — recorded in full

**Raised first:** comparing the twin's shipped `h` against production's frozen literals **on raw,
component-summed values** showed **six sign inversions** across four blocks — `pac_c`/`yhat_nm`,
`pac_c`/`i_gap`, `pac_c`/`tau_PAYG_gap`, `pac_ib_nm`/`rKB_hat`, `pac_pQ_nm`/`i_gap`,
`pac_ih`/`i_gap`, with `i_gap` flipped in three blocks. I wrote it into this rule as a flag, with
**P7** pre-registered to test whether it survived the composite-target weighting.

⛔ **P7 FIRED. ALL SIX ARE WITHDRAWN.** The twin's expectation reaches the host **weighted**:
`consumption_joint.mod:908` is `… + pe_ibnm_o + sigma_nm_w*pe_rkb + …` with
**`sigma_nm_w = −0.2169`**, and `:797` is `… + au_c_tw_i*pe_i_gap + au_c_tw_yh*pe_yh + …`. Summing
raw component `h` ignores those weights. **Effective loadings, weights applied:**

| state | production `h` | twin EFFECTIVE | ratio | sign |
|---|---|---|---|---|
| `rKB_hat` (`pac_ib_nm`) | −0.006781 | **−0.002429** | 0.36 | ✅ **agrees** |
| `tau_PAYG_gap` | −0.037216 | **−0.034239** | **0.92** | ✅ agrees |
| `pi_au_gap` | +0.000629 | **+0.000501** | 0.80 | ✅ agrees |
| `i_gap` | −0.002021 | **−0.003240** | 1.60 | ✅ agrees |
| `yhat_nm` | +0.016344 | **+0.063856** | 3.91 | ✅ sign, ⚠ 3.9× |
| ⛔ **`yh_ratio_hat`** | **+0.112966** | **+0.007633** | **0.068** | ✅ sign, ⛔ **14.7× TOO SMALL** |

⭑ **THE FLIPS WERE A BOOKKEEPING ARTEFACT OF MY OWN CONSTRUCTION, NOT A DEFECT IN THE TWIN.**
⚠⚠⚠ **The lesson, and it is the session's third of this shape: I compared two objects that are not
the same object** — raw component `h` against production's applied literal. §2(B) again.

⭑⭑⭑ **BUT THE MEASUREMENT LEAVES A REAL FINDING, and it is sharper than the flag was.**
**`yh_ratio_hat` carries 61.8 % of production's `h_pac_c_*` weight — the single dominant channel —
and the twin's effective loading is 6.8 % of production's.** Signs are right; **the dominant
magnitude is wrong by ~15×**, while `yhat_nm` is ~4× too large. **That is what truncating a 23-state
companion to 8 states does, and it is what M2a exists to repair.**

⚠ Unit classes are handled and stated: production's `u_gap` is *fraction*, the twin's `AU_U_GAP` is
*percent*, so that row carries a visible `×100` bridge and its ratio is unstable because
production's own `h` there is ≈ 0.0002. It is excluded from the conclusions above.

## §4 THE ARCHITECTURE — ALREADY CORRECT, AND MY FIRST TWO READINGS OF IT ARE WITHDRAWN

⭑⭑⭑ **THE TWIN ALREADY MINTS FROM BELIEF AND APPLIES TO REALIZED — production's construction,
implemented.** `[stated]`: `dd_twin/blocks/consumption.mod:232` writes the companion's rate law as
production's `b_i_gap` (`au_pac.mod:2097`), state-mapped, under *"PORTED perceived laws: production's
belief VAR"*; `dd_twin/blocks/consumption.m:48-67` sets **every** companion coefficient from the
compiled production model via `pprod('a1_i')`, `pprod('alpha_i_belief')`, `pprod('beta_u_belief')`,
`pprod('lambda_q')`, `pprod('sigma_q')`, `pprod('okun_coeff')` …; and `consumption.mod:270` states
the mechanism — the live law is *"written on a dummy and renamed at cherrypick (the Zimic idiom), so
the JOINT model runs the live law while the companion mint sees the belief AR above."*

⛔ **TWO OF MY OWN READINGS ARE STRUCK, in the order I made them:**
1. *"The twin has collapsed production's insulation; the policy row carries the LIVE rule."* **WRONG
   — I compared the twin's JOINT law against production's COMPANION law.** They are supposed to
   differ. Withdrawn.
2. *"Option C — mint offline and write h values in."* **UNNECESSARY**, because 1 was wrong. Withdrawn.

| option | verdict |
|---|---|
| **A** extend the companion to production's 23 states, restoring the legs the block DISCLOSES as dropped | ✅ **ADOPTED** — and it is the driver's §3.1 reading, which I wrongly rejected mid-session |
| **B** insulated belief copies as separate variables | ⛔ unnecessary — the block already IS the insulated companion |
| **C** offline mint + hand-written h values | ⛔ withdrawn with reading 1 |

⭑ **So M2a's content is exactly what the block's own comments name as missing:**
`consumption.mod:243` — the `b_pi_au_gap` price-pass-through legs (`alpha_pc_belief`,
`beta_pc_m_belief`, `gamma_oil_belief`) *"read `piQ`/`pi_m`/`pcom` states this companion does not
carry — DROPPED, disclosed"* (**< 0.01 %** of weight); `:256` — `delta*b_yhat_us` and
`phi_g_belief*b_g_gap` *"DROPPED, disclosed"* (**0.6 % / 0.4 %**); `:239` — the four-sector
VA-weighted gap mapped onto the aggregate, *"industry distribution lost (disclosed)"*.

⚠⚠⚠ **THE PROCESS LESSON, recorded because it cost this step two reversals:** the driver's §2(B)
*"a twin object is not production's object"* cuts **both ways**. There are **four** artefacts —
twin block, twin joint, production live, production companion — and two of the four pairings are
*supposed* to differ. **Comparing the wrong pair always yields a finding.** Name the pair before
reading a difference as a defect.

## §5 COLLATERAL SCAN — what else this touches, and in which direction

| touched | direction | detector |
|---|---|---|
| **every IRF, at once** | unknown; driver §3.5 predicts legs get **worse** as well as better | `shock_battery` / Check Z |
| `TOTALGAP` 99, DEFECT 25 | **may RISE**; §1.-167(1) ruled a tightening correctly shows as a worse score | Check Z ratchet (at ZERO) |
| growth neutrality | must be preserved — `d2.gn1` is companion-**independent** (mint WALL D) | block report GN leg |
| the five `pv_*` objects | **UNTOUCHED** — they read `b_*`, which M2a does not go near | Check S |
| `AU_I_GAP`/`AU_U_GAP` live laws | ⛔ **MUST NOT MOVE.** Option C changes only h **values**, never a live law | Check V + `1e-12` block assertion |
| Check V `MINTED` count | should **fall** as h's become PORTED-from-production | Check V |

## §6 NUMBERED FALSIFIABLE PREDICTIONS

**P1 ⛔ THE KILL PREDICTION.** Extending `pac_ib_nm`'s companion is **weight-bearing, not
decorative**: the **effective** loading on `AU_RKB_GAP` moves by **> 10 %** of its current
−0.002429, and the three added states arrive with **non-zero** effective loadings. ⛔ **The block itself predicts this is a CLOSE CALL** — it states
the dropped shares as **< 0.01 %**, **0.6 %** and **0.4 %**. **If every h moves by less than 1 %,
M2a is the P68 failure mode — fully green and inert — and it stops at K2 rather than being
reported as a landing.**
**P2** The **policy row does NOT move**: it is already minted from `a1_i = 0.93` / `alpha_i_belief`
/ `beta_u_belief`. ⭑ **This is the control on reading 1's withdrawal — if the policy h-values DO
move, my correction was itself wrong and the step stops.**
**P3** No live law moves: `au_taylor_rho`, `au_taylor_pi_r`, `au_taylor_u_r`, `au_u_rho`, `au_okun`
are **bit-identical** before and after.
**P4** WALL 5/5b stay green at `< 1e-12` (they read production's companion, which M2a does not touch);
`PILOT GATE: ALL PASS`.
**P5** COVERAGE stays **26** (§3's arithmetic). The six `pac_expectation_*` rows move `SUBST →
PARTIAL` in `coverage_map_pin.txt`. ⛔ **A COVERAGE rise would falsify §3 and must be investigated,
not celebrated.**
**P6** `TOTALGAP` is **reported whatever it does**, rise or fall, before any interpretation.

## §7 FALSIFICATION CLAUSE
**If P1 fails, M2a as designed is refused and the record says so** — Option C is withdrawn, and the
architecture question (mint-from-belief vs apply-to-live under Dynare's PAC machinery) returns to the
principal with the measurement attached. ⭑ **A refusal here is a result, not a failure** (§1.-169 is
the worked case: a port measured, paid three tier-1 signs, and was still refused).

## §8 KILL CLAUSES
- **K1** the twin fails to compile, or the PF battery loses convergence ⇒ revert, record.
- **K2** P1 fails (no shipped h moves > 1 %) ⇒ **stop and record it as inert**, do not ship a green
  no-op (§2(A): a green token set is not evidence).
- **K4** any live law moves (P3 fails) ⇒ revert — that is corrupting the model to fit the belief layer.
- **K6** any guard in V/T/X/L/R/S/C flips to FAIL, or a Check Z control stops firing ⇒ revert.

## §9 SCOPE OF PASS 1 — ⭑ **BUSINESS INVESTMENT, not consumption**
**`dd_twin/blocks/business_inv.mod` only.** §3's arithmetic chooses it: **81.7 % of production's
vector recoverable from objects the twin already carries, zero new equations**, against
consumption's ≈ 1.5 %. ⛔ **Consumption is explicitly SCOPED OUT of M2a** and returns after M3.
Add `AU_U_GAP`, `AU_IB_NM_TARGET` and `AU_I_GAP` to the `esat_binv` companion at
`business_inv.mod:126` as **belief laws** (production's `b_*` forms, coefficients via `pprod`,
the `consumption.mod:232-270` pattern including the Zimic dummy-rename so the JOINT model keeps its
LIVE laws). The other four blocks follow only if pass 1 lands. **One MATLAB at a time**;
`zsh dd_twin/run_step.sh M2a`; judge by the tokens in `dd_twin/M2a.done`, never the exit code.
**Leave the tree dirty. Nothing committed.**


---

## §10 AMENDMENT 1 — recorded BETWEEN passes, after pass 1 was KILLED at K2

**PASS 1 RESULT: ⛔ KILLED. P1 FAILED — the extension was completely INERT.**
Every added state minted **exactly 0**: `h_pac_binv_component{1,2}_var_{AU_Y_GAP, AU_I_GAP,
AU_I_GAP_LAG, AU_PI_GAP, AU_U_GAP}_lag_1 = 0`, while `AU_RKB_GAP` kept
`0.01119816089135964` — **byte-identical to before the change**. The block compiled, the port
asserted to `1e-12`, the report token read `BUSINESS INV BLOCK: PORTED`, and it bought **nothing**.
⭑ **This is the P68 failure mode exactly** (§2(A): *a green token set is not evidence*), and K2 is
the clause that catches it.

⭑⭑⭑ **THE DIAGNOSIS, AND IT IS THE REAL M2 DEFECT — deeper than "the companion is truncated".**
A companion state can only carry weight if it **predicts the target's own components**. The twin's
two component laws read **nothing but themselves**:
```
business_inv.mod:191   diff(AU_IB_NM_O) = drift + ar*diff(AU_IB_NM_O(-1)) + res
business_inv.mod:195   AU_RKB_GAP       = au_rkb_ar_L1*AU_RKB_GAP(-1) + res
```
against production's companion, `aux_business_inv_nm.mod:192/195`:
```
var_ib    ib_hat   = rho_ib_aux*ib_hat(-1) + (1-rho_ib_aux)*(yhat_nm(-1) - sigma_nm*rKB_hat(-1))
var_rKB   rKB_hat  = rho_rKB_aux*rKB_hat(-1) + a_rKB_i*i_gap(-1) + a_rKB_CIT*tau_CIT_gap(-1)
```
⇒ **THE TWIN'S BELIEF LAWS ARE DIAGONAL. Adding predictors to a diagonal companion is provably
weightless — every cross-state `h` is exactly zero, which is precisely what §1.-97 MEASURED.**
⭑ **So M2's content is not "add states to the eqtags"; it is "restore the CROSS-STATE LINKS in the
companion's own laws."** The states were never the binding constraint — the links are.

**AMENDMENT: port production's `a_rKB_i*i_gap(-1)` leg into the twin's `AU_RKB_GAP` belief law.**
- Value **`a_rKB_i = 0.242`**, `aux_business_inv_nm.mod:77`. ⚠ **Provenance note: this parameter is
  NOT in the compiled production model** (`model_facts.py` finds no `a_rKB_i`) — it is
  companion-only, so the read-only companion file is its authoritative home, and it is tagged
  accordingly rather than claimed as a `pprod` port.
- **Unit bridge, derived not assumed.** `sigma_nm_w = -sigma_nm/uc_k_ss` in
  `AU_IB_NM_TARGET = AU_IB_NM_O + sigma_nm_w*AU_RKB_GAP` reproduces production's
  `-sigma_nm*rKB_hat` **iff `AU_RKB_GAP = uc_k_ss * rKB_hat`**. Both `i_gap` and `AU_I_GAP` are
  *percent*, so the mapped coefficient is **`a_rKB_i * uc_k_ss`** = 0.242 × 2.4739 ≈ **0.5987**.
  ⭑ This is the P67C bridge (§1.-163) applied in the opposite direction, and it is `*uc_k_ss`,
  **never** `*100`.
- ⭑ **One leg should turn on the whole block:** `i_gap` reads `pi_au_gap` and `u_gap`, which read
  `AU_Y_GAP`. **P1 is re-tested against exactly the same threshold.**

⚠ **OWED, NOT PAID HERE, and named so it is not lost:** the twin ESTIMATES `au_rkb_ar_L1` by `sur`
(**0.90**) where production's belief persistence is **`rho_rKB_aux = 0.162`** (`au_pac.mod:4003`) —
a **5.6×** divergence in the same equation, and §1.-136 says port, do not estimate. **It is left
alone deliberately so that pass 2 tests ONE thing.** Likewise `var_ib`'s `yhat_nm`/`rKB_hat` links,
which the twin's Design II has no target-AR layer to carry (§3).

---

## §11 PASS 2 RESULT — MEASURED, AND IT FAILS THE WORKFLOW'S OWN PER-BLOCK ACCEPTANCE TEST

**Run:** `zsh dd_twin/run_step.sh M2a`. No abort; `PILOT GATE: ALL PASS`; PF phase-0/phase-2 pass.
Twin `6bedf259de8e` → **`780c30923722`**; params 300 → 310.

### 11.1 ✅ WHAT THE PORT BOUGHT — the predictions that passed
- **P1 ✅ PASSES.** The one restored cross-state link turned on the **whole** 5-state block, exactly
  as Amendment 1 predicted. `AU_RKB_GAP`'s effective loading moved **−0.002429 → −0.000983
  (+59.5 %)**, far past the 10 % threshold, and four states arrived non-zero:
  `AU_Y_GAP` **0.16125**, `AU_I_GAP` **0.05229**, `AU_U_GAP` **−0.006136**, `AU_PI_GAP` **0.002957**
  (all were **exactly 0**).
- **P3 ✅ PASSES — the insulation held.** Every live law bit-identical: `au_taylor_rho 0.9576`,
  `au_taylor_pi_r 0.01272424`, `au_taylor_u_r −0.0273056`, `au_u_rho 0.8331907666657435`,
  `au_okun 13.08313533112524`. **K4 does not fire.**
- **P4 ✅** `PILOT GATE: ALL PASS`; WALL 5/5b green. **P5 ✅** COVERAGE unchanged at 26, as §3
  predicted. Guards **V/T/X/L/R/S/C all PASS**; `CONTROLS: ALL FIRE`.
- Belief coefficients ported at **1e-12** (`a1_i 0.9300`, `beta_u_belief 0.0480`, `lambda_q 0.6769`,
  `rho_u_gap 0.8261`, `kappa_pi_belief 5.1182`, `au_okun_map −11.4300`, `au_rkb_i_belief 0.5987`).

### 11.2 ⛔ WHAT IT COST — reported as prominently as the above (§12)
| | before | after |
|---|---|---|
| **DEFECT** | 25 | **28** |
| UNPORTED | 74 | 72 |
| **TOTALGAP** | 99 | **100** (pin 99) |

**4 NEW DEFECTs, 1 retired:**
`eps_wdr/gdp_pct` ⛔ **a headline GDP leg** · `eps_wdr/imports_pct` ·
`eps_tot_perm/govt_consumption_pct` · `eps_s/cpi_inflation_qtr_pp`.
Retired: `eps_s/dwelling_investment_pct`.

⛔⭑⭑⭑ **AND THE DECISIVE FACT: NOT ONE OF THE FOUR IS A BUSINESS-INVESTMENT LEG.** The block's own
four legs (`eps_c`, `eps_s`, `eps_wdr`, `eps_tot_perm` × `business_investment_pct`) were **already
OPEN in the pin before this change and are still OPEN**. ⇒ **The port did not move the legs the
block owns, and it damaged legs elsewhere** — the *"every re-mint changes every IRF at once"* effect
the workflow §9 predicted, landing on GDP.

**⇒ WORKFLOW §3.f IS NOT MET:** *"the legs the block owns move inside the solver floor."* They did
not move at all. **Pass 2 is a MEASURED REFUSAL, not a landing** — the §1.-169 shape exactly: real
fidelity paid, and still refused because the measurement says so. ⛔ **Nothing was tuned to recover
the number, and nothing will be.**

### 11.3 ⭑ P7 — WHY, AND IT POINTS AT THE NEXT PIECE
Effective loadings after pass 2 vs production's frozen `h_pac_ib_nm_*` (bridges applied):

| state | prod share | production | twin EFFECTIVE | ratio | |
|---|---|---|---|---|---|
| `u_gap` | **57.33 %** | +0.073545 | **+0.133088** | 1.81 | ✅ absent → present, right sign |
| `i_gap` | 5.92 % | −0.007600 | **−0.011342** | 1.49 | ✅ absent → present, right sign |
| `rKB_hat` | 5.29 % | −0.006781 | −0.000983 | 0.15 | ⚠ right sign, **magnitude WORSE** (was 0.36) |
| `yhat_nm` | 10.71 % | +0.013740 | **−0.034975** | **−2.55** | ⛔ **WRONG SIGN** |

⭑⭑⭑ **THE WRONG SIGN IS EXPLAINED, AND IT IS §3's `var_ib` GAP.** Production reaches the output gap
**twice**: directly through `var_ib`'s `+(1-rho_ib_aux)*yhat_nm(-1)` accelerator, and indirectly
through the policy/user-cost channel. **The twin's Design II target has no `var_ib` layer**, so
`AU_Y_GAP` reaches the h-vector **only** through `AU_RKB_GAP ← AU_I_GAP ← AU_PI_GAP/AU_U_GAP` — a
purely **contractionary** route. A higher gap therefore *lowers* expected desired capital.
⇒ **Restoring cross-state links WITHOUT the target's own AR layer buys a wrong-signed accelerator.**
**That is the finding, and it is what a correct M2 has to solve before any of the six blocks lands.**

### 11.4 RECOMMENDATION
**Revert the model edit; keep the finding.** The two artefacts that matter — the diagonal-companion
diagnosis (§10) and the `var_ib` explanation (§11.3) — are **independent of whether the code
ships**, and they are what unblocks a correct M2. ⚖ **Landing a +1 TOTALGAP against a ZERO ratchet
is the principal's call, not mine** (§0: I may not re-baseline the parity record).
**Tree left dirty and uncommitted, as ruled.**

### 11.5 ✅ REVERT EXECUTED — principal assented 2026-08-25
`business_inv.mod`, `business_inv.m` and the generated `consumption_joint.mod` restored; the battery
**re-run on the reverted tree** so no report is left stale against a model that no longer exists
(this repo's dominant failure mode). **Verified back at baseline:**
twin **`6bedf259de8e`**, params 310 → **300**, `PILOT GATE: ALL PASS`, no aborts,
**DEFECT 25 + UNPORTED 74 = TOTALGAP 99 against a pin of 99**, guards **V/T/X/L/R/S/C PASS**,
`CONTROLS: ALL FIRE`, production clean. Evidence preserved under **`dd_twin/M2a_killed/`**
(logs, the `.done` token set, and the killed sources as `*.bak`). **Nothing committed.**

---

## §12 AMENDMENT 2 — the `var_ib` layer, via a pattern this repo has already proven

§11.3 traced the wrong-signed accelerator to the twin's target having **no direct gap leg**, so
`AU_Y_GAP` reached the h-vector only through the contractionary policy/user-cost route. §3 called
that *"not addable"*. ⛔ **That was too quick, and is withdrawn: it IS addable, and the twin already
does exactly this in another block.**

**The evidence, `[stated]`:**
```
production COMPANION  aux_business_inv_nm.mod:192
    ib_hat = rho_ib_aux*ib_hat(-1) + (1-rho_ib_aux)*(yhat_nm(-1) - sigma_nm*rKB_hat(-1))   <- GAP
production LIVE       au_pac.mod:2147
    ib_hat = rho_ib_aux*ib_hat(-1) + (1-rho_ib_aux)*(ln_QN_nm_cyc(-1) - sigma_nm*rKB_hat(-1))  <- POTENTIAL
```
⭑ **Production's belief target loads the GAP; its live target loads POTENTIAL.** The companion is a
gap-space VAR with no potential-output state — the same reason `aux_consumption.mod:73-95` gives at
length for holding its **companion** income loading at zero while the **compiled** model's `a_c_y`
is 1.0 (*"do NOT sync it to the live 1.0 … the two sides are DIFFERENT OBJECTS"*). ⚠ Two
namespaces again; Check G fired on the first phrasing. **The twin's binv target carries only the live form, so the mint never sees the gap
leg at all.**

⭑⭑⭑ **AND CONSUMPTION ALREADY SOLVES THIS EXACT PROBLEM.** `consumption.mod:285` ships a BELIEF
target `AU_HH_TARGET` that loads `au_c_tw_y*AU_Y_GAP`, and `:299` a LIVE target
`AU_HH_TARGET_LIVE` cherrypicked over it by the **Zimic rename**, so *"the mint never sees it"* —
because P48 measured what happens otherwise: consumption *"exploded to +3.35 % @Q60 and PARITY 1/2/3
walls failed"*. **Amendment 2 applies that established pattern to business investment.**

**THE CHANGE:** add `AU_Y_GAP` as a third `pac_target_info` component (`kind ll`) with weight
**`au_binv_tw_y = 1.0`** — production's companion long-run weight on `yhat_nm` is exactly 1
(`ib_hat → yhat_nm - sigma_nm*rKB_hat`), and it is the **same CES unit elasticity the block already
imposes as `au_binv_scale = 1.0`**. The live target is split off by Zimic rename and does **not**
carry it: the twin's `AU_IB_NM_O` already supplies the live scale from `AU_ELS_L`, and the host
already carries production's short-run accelerator as `au_binv_ygap*diff(AU_Y_GAP(-1))`
(`b3_ib`) — **loading the gap in the live target too would double-count it, which is the P49
failure.**

**PREDICTIONS**
**P8 ⛔ THE KILL.** `AU_Y_GAP`'s **effective** loading turns **POSITIVE** (production `yhat_nm`
**+0.013740**; pass 2 gave **−0.034975**). ⛔ **If it is still negative, the direct component does
not repair the routing, Amendment 2 is refused, and M2 on this block stops.**
**P9** The LIVE model is untouched: the joint `AU_IB_NM_TARGET` equation contains **no `AU_Y_GAP`
term**, and `au_binv_ygap`/`au_ecm_pac_binv`/`sigma_nm_w` are **bit-identical** to baseline. ⛔ A
failure here is the P49 double-count and reverts immediately (**K4**).
**P10** `TOTALGAP` and `DEFECT` reported **whatever they do**, before any interpretation, and
**nothing is tuned to recover either** (§3.5).
**P11** ⭑ The four business-investment legs — which pass 2 left completely unmoved — **move**.
⚠ Moving is not improving; the direction is reported either way.

### §12.1 ⛔ AMENDMENT 2 RESULT — P8 FAILED, and the decomposition names the real cause

**P8 ⛔ FAILS.** `AU_Y_GAP`'s effective loading is **−0.013421** — still the wrong sign against
production's **+0.013740**. It improved a great deal (**−0.034975 → −0.013421**, from −2.55× to
−0.98× of production's magnitude) but **the pre-registered clause was the SIGN, and the sign did not
turn.** Amendment 2 is **refused on its own terms**. ⭑ P11 held — the other legs moved
(`u_gap` +0.133088 → **+0.140881**, ratio 1.92; `i_gap` −0.011342 → **−0.012038**, 1.58) — but
moving is not passing.

⭑⭑⭑ **THE DECOMPOSITION, AND IT IS THE USEFUL PART.** The new component's OWN loading is
**`h_pac_binv_component3_var_AU_Y_GAP_lag_1 = +0.021554` — POSITIVE, as designed.** The direct
accelerator now exists and points the right way. It is simply **outvoted**:

| route | contribution to `AU_Y_GAP`'s effective loading |
|---|---|
| **direct** (Amendment 2's new component) | **+0.021554** |
| **indirect** (`AU_RKB_GAP ← AU_I_GAP ← AU_PI_GAP/AU_U_GAP`, via `sigma_nm_w`) | **−0.034975** |
| **net** | **−0.013421** (production **+0.013740**) |

⇒ **The problem was never a missing direct channel. It is that the twin's INDIRECT channel is far
too strong relative to it** — and the prime suspect is the layer this block has carried as a named
debt all along: **`rho_ib_aux` is `NOT PORTED, S-3`.** Production's target **partially adjusts**,
```
aux_business_inv_nm.mod:192   ib_hat = rho_ib_aux*ib_hat(-1) + (1-rho_ib_aux)*(yhat_nm(-1) - sigma_nm*rKB_hat(-1))
```
so **both** forcing legs reach the target damped by `(1-rho_ib_aux)` and spread over time. The twin's
target has **no smoothing at all**: `AU_IB_NM_TARGET = AU_IB_NM_O + sigma_nm_w*AU_RKB_GAP + AU_Y_GAP`
passes both legs through **contemporaneously and in full**, so the fast user-cost route arrives
undamped while the accelerator does not. ⭑ **Amendment 2 added the right term in the wrong
structure.**

## §13 AMENDMENT 3 — port `var_ib` AS AN EQUATION, not as two loose components

**THE CHANGE.** Replace the two `ll` components with **one**, carrying production's `var_ib`
verbatim under the twin's derived bridge:
```
AU_IB_NM_HAT = rho_ib_aux_w*AU_IB_NM_HAT(-1)
             + (1-rho_ib_aux_w)*(AU_Y_GAP(-1) + sigma_nm_w*AU_RKB_GAP(-1)) + res_b_ibhat
belief target:  AU_IB_NM_TARGET = AU_IB_NM_O + AU_IB_NM_HAT      (components: AU_IB_NM_O dd, AU_IB_NM_HAT ll)
```
`sigma_nm_w*AU_RKB_GAP` **is** production's `-sigma_nm*rKB_hat` under the P67C bridge, so the
bracket is production's forcing term exactly. ⭑ **This also PAYS the `rho_ib_aux` S-3 debt** —
`rho_ib_aux = 0.694`, ported, not estimated (§1.-136).

⛔ **THE LIVE TARGET IS DELIBERATELY LEFT EXACTLY AS IT IS TODAY** (`AU_IB_NM_O +
sigma_nm_w*AU_RKB_GAP`, via the Zimic rename). M2's charter is the **belief layer**; re-shaping the
live target is a different change with its own P49 risk, and isolating it here is what keeps P9
meaningful.

**PREDICTIONS**
**P12 ⛔ THE KILL.** `AU_Y_GAP`'s effective loading turns **POSITIVE**. ⛔ **If it is still negative
with production's own `var_ib` equation in place, then the routing is not the explanation, §12.1's
diagnosis is WITHDRAWN, and M2 on this block stops for a ruling.**
**P13** `rho_ib_aux_w` = **0.694** ported to `1e-12`; the block report's `NOT PORTED, S-3` line
drops `rho_ib_aux`.
**P14** P9 still holds — the joint `AU_IB_NM_TARGET` carries **no `AU_Y_GAP`**, and the live
coefficients stay bit-identical.
**P15** `TOTALGAP`/`DEFECT` reported whatever they do; nothing tuned to recover either.

### §13.1 ⭑⭑⭑ AMENDMENT 3 RESULT — the h-vector is nearly PRODUCTION'S, and the IRFs got WORSE

Twin `6bedf259de8e` → **`46264f399da0`**; 152→**153** endo, 300→**313** params.
`PILOT GATE: ALL PASS`, no aborts. Guards **V/T/X/L/R/S/C all PASS**, `CONTROLS: ALL FIRE`.

**✅ P12 PASSES — THE KILL PREDICTION IS MET.** `AU_Y_GAP`'s effective loading turned **POSITIVE**:
**−0.013421 → +0.005470** (production **+0.013740**). **P13 ✅** `rho_ib_aux_w = 0.6940` ported to
`1e-12`; the block's `NOT PORTED, S-3` line no longer carries `rho_ib_aux`. **P14 ✅** the
cherrypicked live target is `AU_IB_NM_TARGET = AU_IB_NM_O + AU_RKB_GAP*sigma_nm_w` — **no
`AU_Y_GAP`, no `AU_IB_NM_HAT`**; the Zimic rename held and the live model is untouched.

⭑⭑⭑ **AND EVERY SINGLE LOADING MOVED TOWARD PRODUCTION — this is the cleanest fidelity payment the
belief layer has had:**

| state | prod share | production | pass 2 | Amdt 2 | **Amdt 3** | ratio |
|---|---|---|---|---|---|---|
| `ib_hat` | 18.44 % | +0.023658 | absent | absent | **+0.022878** | **0.97** |
| `u_gap` | **57.33 %** | +0.073545 | +0.133088 | +0.140881 | **+0.085313** | **1.16** |
| `i_gap` | 5.92 % | −0.007600 | −0.011342 | −0.012038 | **−0.008030** | **1.06** |
| `pi_au_gap` | — | −0.000203 | −0.000641 | −0.000492 | **−0.000280** | 1.38 |
| `rKB_hat` | 5.29 % | −0.006781 | −0.000983 | −0.000983 | **−0.003048** | 0.45 |
| `yhat_nm` | 10.71 % | +0.013740 | −0.034975 | −0.013421 | **+0.005470** | 0.40, **sign fixed** |

⛔ **AND THE SCORE GOT WORSE AGAIN, MORE THAN BEFORE.**
**DEFECT 25 → 29. UNPORTED 74 → 73. TOTALGAP 99 → 102** (pin 99; Amendment 1 gave 100).
**4 NEW DEFECTs, none retired:** `eps_wdr/gdp_pct` ⛔, `eps_pibar_au/gdp_pct` ⛔ (**two headline GDP
legs**), `eps_wdr/imports_pct`, `eps_tot_perm/govt_consumption_pct`.

⛔⭑⭑⭑ **AND FOR THE SECOND TIME, NOT ONE NEW DEFECT IS A BUSINESS-INVESTMENT LEG.** The block's own
four legs were OPEN before and are OPEN after, across **both** amendments and **three** distinct
belief vectors. ⇒ **WORKFLOW §3.f IS NOT MET, more decisively than at pass 2.**

⭑⭑⭑ **THE FINDING, AND IT IS THE MOST IMPORTANT THING THIS STEP PRODUCED:**
> **The business-investment belief vector was made substantially MORE like production's — `ib_hat`
> to 0.97×, `u_gap` to 1.16×, `i_gap` to 1.06×, the accelerator's sign repaired — and the twin's
> IRFs moved FURTHER from production's.**

Two readings, and they are distinguishable by experiment rather than argument:
1. **The twin's live model was partly COMPENSATING for the truncated companion.** Its estimated
   live speeds were fitted with a weightless belief vector in place, so making the vector correct
   breaks a compensation that was doing real work. **This is §1.-136's whole thesis** — *"it will be
   hard to know if what we changed was correct"* — and it predicts the score only recovers once the
   live speeds are re-estimated, which is **phase two** and must not be touched now.
2. **The binv belief vector is not the binding constraint on these legs**, and the damage travels
   through general equilibrium (`eps_wdr`/`eps_pibar_au` GDP) rather than through investment.
⭑ **Both readings say the same thing about M2's sequencing: a per-block belief port cannot be
scored by the per-block IRF test while the rest of the belief layer is still truncated.**

### §13.2 VERDICT AND RECOMMENDATION
**MEASURED REFUSAL, second time.** Fidelity paid and measured; §3.f not met; TOTALGAP +3 against a
ratchet at ZERO. ⛔ **Nothing was tuned to recover the number and nothing will be.**
**Recommendation: revert, and carry the finding forward** — specifically that **M2 should be scored
on the h-vector against production's frozen literals (a direct, per-coefficient test that Amendment
3 passes handsomely) and NOT on TOTALGAP**, until the whole belief layer is ported. That is a change
to what a tier scores on, so ⚖ **it is the principal's** (§0).
