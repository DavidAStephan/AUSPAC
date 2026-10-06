# DECISION RULE — M3 STAGE C: CONSUMPTION ONTO THE SHARED BELIEF CORE

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-joint-sha1: c0e0cd694358 | repo-head: 5b3065d7 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-27 -->

Pre-registered under `WORKFLOW_dd_twin_FULL_FIDELITY_PORT.md` **P3.a**, **before any edit**.
Executes `research/model_build/dd_twin_port/WORKFLOW_dd_twin_M3C_CONSUMPTION_CORE.md` §2. Production READ-ONLY, never run.
Copies `DECISION_RULE_M3B.md`'s shape: findings first, the change in full, a control that runs
BEFORE anything is scored, numbered predictions, kill clauses that are not editable after the
result.

---

## §0 THE MEASURED STARTING POINT, RE-VERIFIED RATHER THAN QUOTED  `[stated]`

Run on a clean tree at `5b3065d7`, this session:

| block | STATES PRESENT | REPRODUCED | sign | missing | comparator |
|---|---:|---:|---:|---:|---|
| `c` | 92.7 % | **83.30 %** | 6/6 | 7 | LIVE |
| `pQ_nm` | 88.6 % | 88.55 % | 11/11 | 5 | LIVE |
| `ib_m` | 100.0 % | 100.00 % | 4/4 | 0 | LIVE |
| **MEAN(LIVE)** | 93.8 % | **90.6 %** | 21/21 | 12 | — |
| MEAN(RESYNC) | 99.8 % | 99.6 % | 29/29 | 3 | ib_nm / ih / n_nm |

`CHECK B: PASS`. `CHECK S: PASS`. `CHECK V: PASS`. `CHECK Z: FAIL (31)` — 28 OPEN/UNPINNED
DEFECT rows plus **S4 TOTALGAP 99 → 103** and **S5 INSIDE 12 → 8**, both left failing on
purpose at §1.-176 for the principal. ⛔ **This step re-pins neither.**

`c`'s rows, and this is the whole work-list:

```
    AU_I_GAP          i_gap        -0.002093   -0.002021    1.04  ok
    AU_I_GAP_LAG      i_gap_lag     0.000000    0.000000     n/a  below-floor
    AU_PI_GAP         pi_au_gap     0.000214    0.000629    0.34  scale
    AU_TAU_PAYG_GAP   tau_PAYG_gap -0.034239   -0.037216    0.92  ok
    AU_U_GAP          u_gap         0.001570    0.000199    7.89  scale
    AU_YH_RATIO       yh_ratio_hat  0.088532    0.112966    0.78  ok
    AU_Y_GAP          yhat_nm       0.033623    0.016344    2.06  scale
    MISSING 7 (7.3 % of |h|): yhat_dw_gap 2.56, q_m_gap 1.67, yhat_nmk_gap 1.59,
                              yhat_us 0.59, g_gap 0.44, s_gap_lag 0.27, s_gap 0.15
```

Shares of `Σ|h| = 0.18271`, computed from the compiled literals: `yh_ratio_hat` **61.83 %**,
`tau_PAYG_gap` **20.37 %**, `yhat_nm` **8.94 %**, `i_gap` 1.11 %, `pi_au_gap` 0.344 %,
`u_gap` 0.109 %. **REPRODUCED = 61.83 + 20.37 + 1.11 = 83.31 %** — the three `ok` rows, and
nothing else. `[stated: arithmetic on au_pac.mod's h_pac_c_var_* literals]`

---

## §1 ⭑⭑⭑ THE FINDING THAT RESCOPES THIS STAGE — `var_yh` IS THE C7 CLASS, AND IT CARRIES 61.8 %

The driver's §2.1 is right that **no `AU_C_HAT` state may be built** — `rho_c_aux = 0` and
`h_pac_c_var_c_hat_lag_1 = 0.00000000` exactly `[stated: au_pac.mod:988]`. But it stops one
equation short of the prize.

**Production's `var_yh` — the law of the state carrying 61.8 % of this block's belief weight —
carries the SAME four-sector VA-weighted combination that STAGE B's amendment C7 fixed for
`ih`** `[stated: dynare/aux/aux_consumption.mod:227-228]`:

```
yh_ratio_hat = rho_yh_aux*yh_ratio_hat(-1)
             + a_yh_y*( w_qn_m*q_m_gap(-1) + w_qn_nm*yhat_nm(-1)
                      + w_qn_nmk*yhat_nmk_gap(-1) + w_qn_dw*yhat_dw_gap(-1) )
             + a_yh_u*u_gap(-1) + eps_var_yh;
```

The twin collapses all four onto `AU_Y_GAP` at `w_qn_c_sum` `[stated: consumption.mod:275,
consumption.m:71]`:

```
port.w_qn_c_sum = w_qn_m + w_qn_nm + w_qn_nmk + w_qn_dw          % = 0.9787
AU_YH_RATIO = rho_yh_aux*AU_YH_RATIO(-1) + a_yh_y*w_qn_c_sum*AU_Y_GAP(-1)
            + a_yh_u*(AU_U_GAP(-1)/100) + res_AU_YH_RATIO;
```

**Three defects in one line, all `[stated]`:**
1. the four-sector distribution is collapsed — the C7 class, one law removed;
2. **agriculture is dropped.** The satellite writes `w_qn_nm = 0.6043`
   `[aux_consumption.mod:135]`, which is the compiled `w_qn_nm + w_qn_ag = 0.5830 + 0.0213`
   **exactly**; `w_qn_c_sum` uses the compiled `w_qn_nm` alone and sums to **0.9787, not 1**;
3. therefore `AU_Y_GAP` is loaded at `0.12 × 0.9787 = 0.117444` where production loads
   `0.12 × 0.6043 = 0.072516` — an over-load of **1.6195×**, which is most of the measured
   **2.06×**. `[stated + arithmetic]`

⇒ **the residual 2.06 / 1.6195 = 1.27× is the core's own un-collapse**, the part STAGE B's C3
already fixed for the four blocks that include the core. **Both halves are needed, and they are
two different equations in two different files.** This is exactly the C1–C6 / C7 split STAGE B
measured separately, so this rule measures them separately too.

## §2 ⛔ THE SECOND FINDING — THREE CORE STATES ARE INERT BY CONSTRUCTION, AND THE MILESTONE IS **M4**

`AU_S_GAP`, `AU_S_GAP_LAG` and `AU_PIBAR` mint **EXACTLY 0.000000** in all three blocks that
carry them today `[stated: Check B, ib_nm / ih / n_nm rows, this session]`. The reason is now
established rather than assumed: **their ONLY route to any target in production runs through
`var_pi_m`** `[stated: aux_consumption.mod:216]`

```
pi_m = rho_pm*pi_m(-1) + (1-rho_pm)*pi_ss_au + b_pm_s_belief*(s_gap(-1) - s_gap_lag(-1)) + eps_pi_m
```

and `pi_m` reaches `pi_au_gap` through `beta_pc_m*(pi_m(-1) - pibar_au(-1))`
`[aux_consumption.mod:192]`. **The shared core does not emit `pi_m` — it is named `M4` in
`belief_core_decl.inc:11`.** So in the twin those three states have no reader, and a companion
state with no reader mints exactly zero (§1.-97 / §1.-173(4)).

⇒ **`c`'s `var_model` will carry ELEVEN core states, not fourteen.** ⚠ **THIS DEPARTS FROM THE
DRIVER'S §2.3 S1** (*"extend `eqtags` to the full core list the generator prints"*) and the
departure is recorded here, before the run, with its ground: `blocks/prices.mod:341-345` already
made exactly this call for exactly these states, and the driver's own §3.1 tells this session to
**measure** the `AU_S_GAP` question rather than assume it. The choice is **score-neutral** —
Check B has no `STATE` entry for any of the three, so with them in they report `EXTRA` and
`s_gap`/`s_gap_lag` stay `MISSING`, and with them out the rows simply do not appear. What it
buys is that the twin does not ship three more wired-and-weightless channels, which is STAGE B's
own **KILL-4**.

### 2.1 ⛔ AND A THIRD FINDING, WHICH THIS STEP DOES **NOT** FIX — CHECK B'S `STATE` MAP HAS THE `AU_QM_GAP` DEFECT IN THREE MORE PLACES
`check_belief_fidelity.py`'s `STATE` map has **no entry** for `AU_S_GAP`, `AU_S_GAP_LAG` or
`AU_PIBAR`, so each is counted **twice, in opposite directions** — `EXTRA` on the twin side and
`s_gap` / `s_gap_lag` / `pibar_au` `MISSING` on production's. **That is precisely the instrument
defect STAGE B corrected for `AU_QM_GAP`** (`DECISION_RULE_M3B.md` C4), still live for three
states. `[stated]`

⛔ **IT IS DELIBERATELY NOT FIXED HERE, and the cost of fixing it is measured so the refusal is
not a dodge.** Adding the three entries turns those rows from `EXTRA` (excluded) into `INERT`
(scored, sign-disagreeing) wherever production's `|h| ≥ H_FLOOR`: `ih` `s_gap` +3.35e-4 and
`s_gap_lag` −4.81e-4, `ib_nm` `s_gap_lag` +1.46e-4 `[stated: au_pac.mod]`. Each would push
`disagree` up and fail the Check B ratchet on a DORMANT-RESYNC block, and each would need an
`EXPECTED` verdicts row naming M4. **That is a second change with its own measurement, and
bundling it would make this step's number unattributable** — the §5 mistake STAGE B named.
It is recorded as the next instrument item, not carried.

---

## §3 THE CHANGE, IN FULL

**C1** — `blocks/consumption.mod`: **delete the five duplicate core laws** (`AU_I_GAP` :241,
`AU_I_GAP_LAG` :245, `AU_PI_GAP` :253, `AU_U_GAP` :259, `AU_Y_GAP` :266) and their five `var`
declarations, and include the shared core in the three places the template uses:
`belief_core_decl.inc` after the block's own `var` block, `belief_core_vals.inc` before
`var_model`, `belief_core_eqns.inc` inside `model;`.

**C2** — retire the parameters and residuals those laws owned, because a declared-but-unread
name is what Check N S3 exists to catch: parameters `lambda_q`, `sigma_q`, `a1_i`, `a2_i`,
`alpha_i_belief`, `beta_u_belief`, `lambda_pi_belief`, `kappa_pi_belief`, `rho_u_gap`,
`au_okun_map`; `varexo` `res_AU_I_GAP`, `res_c_pigap`, `res_c_ygap`, `res_c_ugap`.

**C3** — `eqtags` becomes the block's own three states plus **eleven** core states (§2):
`AU_HH_OCOR_L`, `AU_YH_RATIO`, `AU_TAU_PAYG_GAP`, `AU_Y_GAP`, `AU_I_GAP`, `AU_I_GAP_LAG`,
`AU_PI_GAP`, `AU_U_GAP`, `AU_QM_GAP`, `AU_YHAT_NMK_GAP`, `AU_YHAT_DW_GAP`, `AU_G_GAP`,
`AU_YHAT_US`, `AU_DPCOM`. `structural` is retained — the core's `A0` is triangular.

**C4** — `blocks/consumption.m`: the `bc_ok` assert and `dbase = belief_core_dbase(dbase, pprod);`
(the dwelling pattern), and the ten retired parameters move out of the `port` struct into a
local `bel` struct **whose only remaining use is the pv chain**.
⛔ **THE pv CHAIN'S SEVEN-STATE `F` IS NOT TOUCHED AND ITS NUMBERS DO NOT MOVE.** It sets the
**LIVE** target weights `au_c_tw_*_live`; re-deriving it on the fourteen-state core would change
the joint model's live target as a side effect and the experiment would stop being
single-variable on the belief side — the discipline `consumption.mod:322-328` already records
for M2. Every `bel.*` is instead **asserted equal to the compiled core literal `bc_*`** to
1e-12, so the two can never drift silently.

**C5** — **keep all five loose components** (`pe_ocor`, `pe_i_gap`, `pe_pi_gap`, `pe_yh`,
`pe_c_tau`). ⛔ **No new component, no `AU_C_HAT`** (driver §2.1). ⇒ `pe_eval_names.m` and
`pilot_gate.m`'s `llblocks` consumption row **must not change**, and that is **VERIFIED against
the compiled `h_pac_consumption_component*_var_*` names after the run**, not assumed.

### 3.1 ⭑ C6 — THE AMENDMENT, PRE-REGISTERED HERE AND MEASURED SEPARATELY
Un-collapse `var_yh` in `consumption.mod`, on production's own four-sector split, and match the
`AU_YH_RATIO` NLS history in `consumption.m` to it:

```
AU_YH_RATIO = rho_yh_aux*AU_YH_RATIO(-1)
            + a_yh_y*( bc_w_qn_m*AU_QM_GAP(-1) + (bc_w_qn_nm + bc_w_qn_ag)*AU_Y_GAP(-1)
                     + bc_w_qn_nmk*AU_YHAT_NMK_GAP(-1) + bc_w_qn_dw*AU_YHAT_DW_GAP(-1) )
            + a_yh_u*(AU_U_GAP(-1)/100) + res_AU_YH_RATIO;
```

⛔ **THE `/100` ON `AU_U_GAP` STAYS AND THE FOUR GAP LEGS CARRY NO BRIDGE**: all four gaps are
FRACTION and the weights are dimensionless, while `AU_U_GAP` is PERCENT against production's
FRACTION `u_gap`. A bridge on a gap leg, or a missing one on the `u` leg, is an error.
⛔ **`w_qn_c_sum` IS RETIRED, NOT RE-VALUED.** The five weights sum to **exactly 1**, so this
REDISTRIBUTES `a_yh_y` rather than re-scaling it — the same distinction that separates C7 from
the variant `PORT_SPEC_ih.md` §B.1 refused.
⚠ **C6 IS RUN AND SCORED ONLY AFTER C1–C5 HAS ITS OWN Check B READING**, exactly as C7 was.

---

## §4 ⭑⭑⭑ THE CONTROL THAT MAKES THIS FALSIFIABLE — RUN BEFORE ANYTHING IS SCORED

The three `w_okun_*` sum to exactly 1 and the five `w_qn_*` sum to exactly 1, so **the core's
un-collapsed laws are ALGEBRAICALLY IDENTICAL to `consumption.mod`'s collapsed duplicates when
the sector gaps are equal and the legs the block dropped are zero.** That makes the migration
checkable with no MATLAB and no simulation:

> **NC-M3C.** With `AU_QM_GAP = AU_YHAT_NMK_GAP = AU_YHAT_DW_GAP = AU_Y_GAP` and
> `AU_YHAT_US = AU_G_GAP = AU_DPCOM = 0`, evaluating `belief_core_eqns.inc`'s five migrated
> laws and `consumption.mod`'s five duplicates on the compiled literals must agree to
> **< 1e-12**, for each of the five, on random draws of the state vector.
> **AND** every core term that survives that nulling must be one `consumption.mod` explicitly
> discloses as DROPPED (`delta*yhat_us`, `phi_g_belief*g_gap`, `gamma_oil`, the four-sector
> distribution). A core term that is on neither list is an unaccounted change.

If NC-M3C fails, a weight or a bridge is wrong and **the step stops before anything is scored**
(KILL-1). It is implemented as `dd_twin/aux/nc_m3c_control.py`, MATLAB-free, and it must be
shown to **FAIL** on a deliberately corrupted weight before its pass is believed (§1.-56: a
control that cannot visibly fail proves nothing).

---

## §5 NUMBERED PREDICTIONS

| # | prediction | instrument |
|---|---|---|
| **P1** | `c`'s `MISSING` list loses **all** of `q_m_gap`, `yhat_nmk_gap`, `yhat_dw_gap`, `yhat_us`, `g_gap`; `s_gap`/`s_gap_lag` REMAIN missing (§2) ⇒ MISSING 7 → **2**, STATES PRESENT 92.7 → **≥ 99.5 %** | Check B `MISSING` |
| **P2** | `AU_Y_GAP`'s ratio falls from **2.06** toward **1.62** on C1–C5 — the core's un-collapse alone — and **crosses the 2.0 band edge**, so `yhat_nm`'s 8.94 % enters REPRODUCED | Check B ratios |
| **P3** ⭑ | **on C1–C5 alone: `c` 83.30 → ≥ 92 %** (83.31 + 8.94 = 92.25) and **`MEAN(LIVE)` 90.6 → ≥ 93 %** | Check B |
| **P4** | **C1–C5 alone will NOT reach 99 %.** `q_m_gap`, `yhat_nmk_gap` and `yhat_dw_gap` reach the target only through the core's `pi`/`u` routes, not through `var_yh`, so they arrive PRESENT but UNDER-LOADED and score `scale`, not `ok`. ⭑ **This is the pre-registered reason C6 exists**, and it is the `ih` C7 pattern predicted in advance rather than after | Check B verdicts on the three new states |
| **P5** | **after C6: `c` ≥ 97 %** and `AU_Y_GAP`'s ratio in **[0.8, 1.25]** | Check B |
| **P6** | `AU_YH_RATIO` (0.78), `AU_TAU_PAYG_GAP` (0.92) and `AU_I_GAP` (1.04) all stay `ok` at every stage | Check B |
| **P7** | `pQ_nm`, `ib_m`, `ib_nm`, `ih`, `n_nm` are **BIT-UNCHANGED**: no shared file's *content* changes, only `consumption`'s membership of it | Check B ratchet lines |
| **P8** | **TOTALGAP / INSIDE move**, and the legs that move are consumption's. Non-gating (workflow R2, §1.-176(9)) | Check Z |

### ⛔ KILL CLAUSES — pre-registered, not editable after the result
1. **KILL-1 — NC-M3C fails**, or its negative control does not visibly fail ⇒ the migration is
   not weight-preserving; **revert before scoring anything.**
2. **KILL-2 — the ratchet.** Any block's **REPRODUCED falls**, or **wrong-signed states rise**,
   on a **LIVE** comparator, unadjudicated ⇒ revert. ⛔ **The below-`H_FLOOR` adjudication ruled
   at §1.-176 may NOT be widened to save this step** — its only verdict line was deleted when
   STAGE B retired it and it licenses nothing.
3. **KILL-3 — `MEAN(LIVE)` falls below 90.6 %** ⇒ revert. P3 says it must rise.
4. **KILL-4 — a state added to `c`'s companion mints exactly zero** ⇒ wired-but-weightless, the
   M2a failure; it is not to be shipped inert. (This is why §2 removes three of the fourteen
   *before* the run rather than discovering them after.)
5. **KILL-5 — C6 makes anything worse.** If C6 lowers `c`'s REPRODUCED or turns any `ok` row
   `scale`/`SIGN`, C6 is reverted and C1–C5 is kept — measured separately, exactly as the
   `ib_nm` A2 precedent and STAGE B's C7 require.

### ⚠ WHAT WOULD **NOT** BE A KILL
`TOTALGAP` / `INSIDE` moving (P8) — pre-registered, non-gating. `s_gap` / `s_gap_lag` staying
MISSING — that is §2's named M4 verdict, not a defect this step creates. The
`AU_Y_GAP → yhat_nm` **substitution remaining** — this stage fixes the *distribution*, exactly
as STAGE B did; retiring the substitution needs a genuine non-mining market VA series and is
**not claimed**. `AU_U_GAP`'s 7.89× not resolving: it is 0.109 % of the block and cannot move
REPRODUCED, and no mechanism for it has been established — if it survives it is reported as
still unexplained (driver §3.2).

## §6 NON-NEGOTIABLES
Production (`dynare/`) READ-ONLY, never run. **No re-estimation** (§1.-136; that is M8). **No
object substituted for a missing one** — a missing object is a `DATA:`/milestone blocker and the
block stops. Neither the TOTALGAP nor the INSIDE ratchet is re-pinned as a side effect of this
step (driver §1). Comparator bands are WARNINGS; gate walls BLOCK. Claims marked `[stated]` /
`[inferred]` / `[assumed-absent]`. **Record a kill as fully as a landing, and report what got
WORSE as prominently as what improved.** **When a measurement refutes something published here,
WITHDRAW IT IN THE RECORD.** Never commit, push, branch or stash unless the principal asks.
