# PORT SPEC — `ib_nm` (non-mining business investment)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: 6bedf259de8e | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-26 -->

**Executes STAGE 1 of `research/model_build/dd_twin_port/WORKFLOW_dd_twin_BELIEF_CORE_FANOUT.md` for the block its §4
table OMITS.** The table lists five blocks; §5's acceptance demands *"all six blocks on the
core"* and *"every block's target state present and within 2x of production"*. `ib_nm` is the
sixth. It is not in the fan-out table because its target-law port was already written and
measured as **M2 Amendment 3** — this spec re-expresses that work **on the shared core** and
records what changes.

Twin files: `dd_twin/blocks/business_inv.mod`, `dd_twin/blocks/business_inv.m`.
Twin PAC host: `AU_IB_NM` (`dd_twin/model/consumption_joint.mod:908`).
Production companion: `dynare/aux/aux_business_inv_nm.mod` (READ-ONLY).

## §0 WHERE THIS BLOCK'S WEIGHT ACTUALLY IS  `[stated]`

Production's `h_pac_ib_nm_var_*` literals, |h| shares (computed from `dynare/au_pac.mod`):

| state | share | supplied by |
|---|---|---|
| `u_gap` | **57.33 %** | SHARED CORE |
| `ib_hat` | **18.44 %** | this block's target law (`var_ib`) |
| `yhat_nm` | 10.71 % | SHARED CORE (as `AU_Y_GAP`, a disclosed substitution) |
| `i_gap` | 5.92 % | SHARED CORE |
| `rKB_hat` | 5.29 % | this block's own companion state — **already present** |
| `tau_CIT_gap` | 0.49 % | ⛔ `DATA:` no CIT series in the twin |
| `g_gap` `yhat_us` `q_m_gap` `pi_au_gap` `s_gap_lag` `s_gap` `pibar_au` `dln_pcom` | 1.11 % total | SHARED CORE |
| `yhat_nmk_gap` `yhat_dw_gap` | 0.54 % | **M3** |
| `piQ` | 0.00 % | `DATA:` (twin `AU_PQ` is `au_cpi`, `dd_twin/data/build_dbase.m:57`) |
| `pi_m` | 0.00 % | **M4** |
| `i_gap_lag` `ibar` `pi_us_gap` `pibar_us` | 0.00 % | weightless, excluded on record (`belief_core_decl.inc`) |

⇒ **75.8 % of this block is the shared core and 18.4 % is one equation.** That is why `ib_nm` is
the block where the core does the most work, and it is the reason M2a/M2c failed: they built a
private five-state VAR inside `business_inv.mod` instead of the shared one.

Check B today `[stated]`, `dd_twin/CTRL0_checkB.log`:
`STATES PRESENT 5.3 % · REPRODUCED 5.3 % · SIGN 1/1 · 12 states MISSING worth 94.6 %`.
The one state it carries — `AU_RKB_GAP` vs `rKB_hat` — lands at **0.89x**, i.e. already `ok`.

## §1 THE TARGET LAW, VERBATIM, WITH COMPILED VALUES

`dynare/aux/aux_business_inv_nm.mod:192` `[stated]`:
```
ib_hat = rho_ib_aux*ib_hat(-1) + (1-rho_ib_aux)*(yhat_nm(-1) - sigma_nm*rKB_hat(-1)) + eps_var_ib;
```
and its one cross-linked driver, `:195` `[stated]`:
```
rKB_hat = rho_rKB_aux*rKB_hat(-1) + a_rKB_i*i_gap(-1) + a_rKB_CIT*tau_CIT_gap(-1) + eps_var_rKB;
```

Compiled values (`python3 dynare/aux/model_facts.py <name>`) `[stated]`:

| parameter | value | source |
|---|---|---|
| `rho_ib_aux` | **0.694** | `au_pac.mod:4000` |
| `sigma_nm` | **0.5366** | `au_pac.mod:1115` |
| `uc_k_ss` | **2.473908** | `au_pac.mod:1778` (derived) |
| `rho_rKB_aux` | 0.162 | `au_pac.mod:4003` |

⚠ **COMPANION-ONLY parameters — `model_facts.py` cannot see them, and that is a fact about the
guard, not about the model.** They are read from the READ-ONLY companion with that provenance
stated `[stated]`:
`a_rKB_i = 0.242` (`aux_business_inv_nm.mod:77`), `a_rKB_CIT = 0.02` (`:82`).

⚠ **A SATELLITE-VS-LIVE DISCREPANCY, RECORDED, NOT ACTED ON.** `aux_business_inv_nm.mod:93`
carries `sigma_nm = 0.545` `[superseded]` — quoted DELIBERATELY, because the discrepancy IS
the finding — while the compiled model carries **0.5366** `[stated]`. This is exactly
Check N S1's class (production's own guard, `dynare/aux/check_satellite_fidelity.py`). It is a
**1.6 % difference**, far inside Check B's 2x band, so it changes no verdict — but the twin
should keep using the **compiled** value (`pprod('sigma_nm')`), as `business_inv.m:34` already
does, because the compiled model is this project's authority on model state. **Recorded here so
that a future ratio miss is not misattributed.** ⚠ It is production's defect to adjudicate, not
ours: `dynare/` is READ-ONLY.

**DEAD AT PRODUCTION'S OWN VALUES — do not write them.** None in `var_ib`: all three of
`rho_ib_aux`, `sigma_nm`, and the implied `(1-rho_ib_aux)` are live. ⇒ nothing is dropped for
being zero. (Contrast `ih`, where `a_ih_i = a_ih_pi = a_ih_u = 0`.)

**BLOCKED LEGS, each naming its owner:**
- `a_rKB_CIT*tau_CIT_gap(-1)` — ⛔ **`DATA:` no corporate-income-tax gap series exists in the
  twin's dbase.** Worth 0.49 % of the block's |h|. It is a `DATA:` blocker, NOT a substitution:
  §7 of the workflow forbids substituting an object for a missing one. The block does not stop,
  because the blocked leg is a *driver of a state the block already carries*, not the state
  itself — `rKB_hat` is present and already scores `ok`. **Disclose it in the block report.**

`rho_ib_aux + (1-rho_ib_aux) = 1` is a partial adjustment with **unit long-run weight** on the
forcing — the same shape as `var_ih` (`0.699 + 0.301 = 1`) and the same CES unit elasticity the
twin's `au_binv_scale` already imposes. **Assert it in `business_inv.m`**, as
`dwelling.m.ported:47` asserts the `ih` analogue: if production changes shape, the block must
stop rather than silently port a different object.

## §2 THE UNIT BRIDGE FOR EVERY TERM — DERIVED

Two unit classes: **percent** (`i_gap`, `pi_*`, `AU_U_GAP`, `AU_I_GAP`, `AU_RKB_GAP`) and
**fraction** (log-deviation, `0.01 = 1pp`: `u_gap`, `yhat_nm`, `AU_Y_GAP`, `s_gap`). Every
cross-class coupling must carry a **visible** `/100` or `*100`.

| term | production | twin | bridge | derivation |
|---|---|---|---|---|
| `rho_ib_aux*ib_hat(-1)` | fraction | fraction | **none** | `ib_hat` is a log-level target; `AU_IB_NM_HAT` is built in the same units as `AU_IB_NM_O + ...`, which is a log level. Same class both sides. |
| `yhat_nm(-1)` | fraction | `AU_Y_GAP` fraction | **none** | Both log-deviations. ⚠ **object substitution, not a unit issue** — see §2.1. |
| `-sigma_nm*rKB_hat(-1)` | dimensionless × proportional gap | `sigma_nm_w*AU_RKB_GAP` | **`÷uc_k_ss`** | ⭑ **THE P67C BRIDGE, register §1.-163.** Production's `rKB_hat` (`au_pac.mod:2153`) is `rho*rKB_hat(-1) + a_rKB_uc*(uc_k_gap(-1)/100)` with `a_rKB_uc = 100*(1-rho_rKB_aux)/uc_k_ss` **derived** at `:4004` — **the 100 cancels**, and the long-run object is `uc_k_gap/uc_k_ss`, a PROPORTIONAL user-cost gap. `AU_RKB_GAP` is PERCENT-PER-QUARTER (`build_dbase.m:29,145`), the analogue of `uc_k_gap`. So `AU_RKB_GAP = uc_k_ss*rKB_hat` and the mapped coefficient is `sigma_nm_w = -sigma_nm/uc_k_ss = -0.216943`. ⛔ **It is `÷uc_k_ss`, NEVER `÷100`** — the `/100` form understates the loading by `100/2.4739 = 40.4x`. |
| `a_rKB_i*i_gap(-1)` | percent → proportional | `au_rkb_i_belief*AU_I_GAP(-1)` | **`×uc_k_ss`** | The SAME bridge in reverse. `AU_RKB_GAP = uc_k_ss*rKB_hat`, so a coefficient landing ON `AU_RKB_GAP` must be scaled UP by `uc_k_ss`: `au_rkb_i_belief = a_rKB_i*uc_k_ss = 0.242 × 2.473908 = 0.598686`. Both `i_gap` and `AU_I_GAP` are PERCENT, so there is no `/100` here. |

⭑ **A derived coefficient can HIDE a bridge** (§1.-163's lesson): `a_rKB_uc`'s literal 100
cancels the visible `/100`, which is why the bridge must be derived from the *steady state*, not
read off the equation. **A CES elasticity divides by the variable's OWN steady state, never 100.**
Check R cannot catch this class.

**Every shared-core bridge is already derived and generated** in `belief_core_vals.inc` /
`_eqns.inc` — in particular `bc_okun_map = okun_coeff*(w_okun_m+w_okun_nm+w_okun_nmk)*100 =
-11.43`, the visible fraction→percent bridge for the contemporaneous Okun law. **This block must
not rebuild any of them**; that is the whole point of the core, and M2a/M2c's hand-rolled copies
are what this spec deletes.

### §2.1 THE ONE SUBSTITUTION, DISCLOSED, NOT CLAIMED AS A PORT
Production's `yhat_nm` is the **non-mining market** output gap. The twin's `AU_Y_GAP` is the
**aggregate** gap. This is an OBJECT difference, not a unit difference; no bridge repairs it.
It is already disclosed in `belief_core_decl.inc` for the core, it costs 10.71 % of this block's
weight in accuracy (not in presence), and **M3 replaces it**. ⚠ Because `AU_Y_GAP` also stands in
where production splits weight four ways (`w_qn_m/nm/nmk/dw`), it is the leading suspect for a
magnitude **overshoot** — that is exactly what killed the `ih` port (`CORE_proof/README.txt`).
**PREDICTED HERE (§7 P4) so it cannot be spun later.**

## §3 THE BELIEF-VS-LIVE SPLIT, AND THE ZIMIC RENAME

Production insulates the belief VAR by construction (`au_pac.mod:2072`). The two forms **differ
by design** for this block, and the difference is not cosmetic `[stated]`:

- **BELIEF** (`aux_business_inv_nm.mod:192`): `ib_hat` loads the output **GAP** (`yhat_nm`).
- **LIVE** (`au_pac.mod:2147`): `ib_hat` loads **POTENTIAL** (`ln_QN_nm_cyc`).

The companion is a gap-space VAR with no potential-output state. So:

- **THE MINT SEES:** `AU_IB_NM_TARGET = AU_IB_NM_O + AU_IB_NM_HAT`.
- **THE JOINT MODEL RUNS:** `AU_IB_NM_TARGET = AU_IB_NM_O + sigma_nm_w*AU_RKB_GAP` — **unchanged
  from what this block ships today**, via the Zimic rename:
```
[name='AU_IB_NM_TARGET_LIVE', rename='AU_IB_NM_TARGET_tmp->AU_IB_NM_TARGET']
AU_IB_NM_TARGET_tmp = AU_IB_NM_O + sigma_nm_w*AU_RKB_GAP;
```
with `AU_IB_NM_TARGET_tmp` declared in `var`. **The rename IS necessary here** — it is not
caution. `AU_IB_NM_O` already supplies the live scale from `AU_ELS_L`, and the host already
carries production's short-run accelerator as `au_binv_ygap*diff(AU_Y_GAP(-1)) = b3_ib`
(`consumption_joint.mod:908`), so putting the gap in the live target too would **double-count**
it. P48 measured that exact failure on consumption: *"exploded to +3.35 % @Q60 and PARITY 1/2/3
walls failed"* (`dd_twin/blocks/consumption.mod:283`) `[stated]`.

⛔ **NO SHARED-CORE EQUATION MAY BE CHERRYPICKED.** `belief_core_eqns.inc`'s header states it:
the joint model keeps its LIVE laws (from `policy.mod`, `supply.mod`, `prices.mod`,
`financial.mod`, `fiscal.mod`, `mining.mod`) and the mint sees the core. Confusing the two cost
register §1.-173 two reversals.

## §4 CHERRYPICK DECISION, PER STATE

The rule: **a state whose COMPANION law is its ONLY law MUST be cherrypicked**, or `aggregate()`
silently resolves it exogenous-from-dbase and the channel is dead while every wall stays green.
A state that ALSO has a live law elsewhere must **NOT** be cherrypicked.

| state | companion law is its only law? | cherrypick? | why |
|---|---|---|---|
| `AU_IB_NM_HAT` | **YES** — nothing else in the twin defines it | ⭑ **YES** | the `AU_YH_RATIO` case. Omitted ⇒ exogenous-from-dbase ⇒ dead channel, all walls green. |
| `AU_RKB_GAP` | no — already cherrypicked today | unchanged | it is this block's own live state and already in the list |
| `AU_Y_GAP` | no — live law in `supply.mod` | **NO** | |
| `AU_I_GAP`, `AU_I_GAP_LAG`, `AU_PI_GAP`, `AU_U_GAP`, `AU_PIBAR` | no — live laws in `policy.mod` / `supply.mod` / `prices.mod` | **NO** | |
| `AU_S_GAP`, `AU_S_GAP_LAG` | no — live law in `financial.mod` | **NO** | |
| `AU_G_GAP` | no — live law in `fiscal.mod` | **NO** | |
| `AU_QM_GAP`, `AU_DPCOM`, `AU_YHAT_US` | no — live laws in `mining.mod` / trade | **NO** | |

**Exact edit** (`business_inv.m`, replacing the current line):
```matlab
cherrypick('business_inv', fullfile('..','simulation','estimation','business_inv'), ...
    {'AU_BINV_PAC', 'AU_BINV_TARGET', 'AU_IB_NM_TARGET_LIVE', 'AU_DLN_IB1', 'AU_Q_GAP', 'AU_IB_NM_HAT'}, false);
```
⚠ Verify with **Check S** (`python3 dd_twin/aux/check_cherrypick.py`) — its stated limit is that
it proves an equation SURVIVED, not that it is correct.

## §5 DBASE HISTORY

Dynare's PAC NLS reads a data series for **every** `var_model` member
(`pac.estimate.init -> dynamic_set_auxiliary_series`); a member with no history kills the block
with a bare `dseries::subsref: Unknown public method` and no clue which variable `[stated]`.

- **Shared-core states:** handled ONCE by `dd_twin/blocks/belief_core_dbase.m` — call
  `dbase = belief_core_dbase(dbase, pprod);` after `pprod` is defined. It builds `AU_S_GAP_LAG`
  and `AU_G_GAP` and **asserts they vary**. Do not rebuild them here.
- **`AU_IB_NM_HAT`:** needs one, and it must run **its own law on observed forcing** — the
  `AU_Q_GAP` idiom, so the `.m` and the `.mod` cannot drift apart:
```matlab
rho_ibh   = pprod('rho_ib_aux');
snw       = -pprod('sigma_nm') / pprod('uc_k_ss');          % == sigma_nm_w, rebuilt from source
force_ibh = dbase.AU_Y_GAP.data + snw * dbase.AU_RKB_GAP.data;
ibh = nan(size(force_ibh));
i0  = find(isfinite(force_ibh), 1);
ibh(1:i0) = force_ibh(i0);                                   % stationary start: no launch transient
for t = i0+1:numel(force_ibh)
    if isfinite(force_ibh(t-1)), ibh(t) = rho_ibh*ibh(t-1) + (1-rho_ibh)*force_ibh(t-1);
    else,                        ibh(t) = ibh(t-1); end
end
dbase.AU_IB_NM_HAT = dseries(ibh, dbase.dates(1), 'AU_IB_NM_HAT');
assert(std(dbase.AU_IB_NM_HAT.data(isfinite(dbase.AU_IB_NM_HAT.data))) > 0, ...
    'AU_IB_NM_HAT has no variation — it would mint a loading of exactly zero');
```
⛔ **A zero or constant series is NOT an acceptable history.** It mints a loading of exactly
zero — Check J's class, and precisely the defect Check B found in mining. ⚠ M2 Amendment 3's
version asserted only `isfinite`; **this spec strengthens it to a variation assert**, matching
`belief_core_dbase.m` and `dwelling.m.ported:57`.

## §6 `pe_eval_names.m` CONSEQUENCES

⛔ **DEFINITIONAL SERIES ONLY.** `equation.evaluate` refuses an equation whose RHS contains its
own LHS (*"RHS cannot contain LHS variable"*), so an **autoregressive state must NOT be listed**
even though it is endogenous and must be observed — it gets its history on the database instead
(§5). ⚠ This is not theory: `AU_IB_NM_HAT` **was** added to this list at M2 Amendment 3, **aborted
the pilot**, and was removed (`M2c_killed/pe_eval_names.m.amendment3` header) `[stated]`.

Exact edit — **one substitution, nothing else**:
```
-         'pac_expectation_pac_mining', 'pe_ibnm_o', 'pe_rkb', ...
+         'pac_expectation_pac_mining', 'pe_ibnm_o', 'pe_ibhat', ...
```
`pe_rkb` **goes** because the `AU_RKB_GAP` component is replaced by the single `AU_IB_NM_HAT`
component (§7 note). `pe_ibhat` **arrives** because it is the new component's `auxname`, and a
`pe_*` auxname IS definitional. ⛔ `AU_IB_NM_HAT` itself does **not** go in the list.
⚠ **This file is shared by all six blocks.** Stage 2 edits it five more times; each block's edit
must touch only its own names.

## §7 THE WIRING, AND WHAT IT REPLACES

Relative to `M2c_killed/business_inv.{mod,m}.amendment3`, **the hand-rolled five-state belief VAR
is deleted and replaced by the shared core.** That is the whole difference, and it is the reason
this spec exists rather than a straight restore:

| amendment 3 hand-rolled | this spec |
|---|---|
| `AU_Y_GAP AU_I_GAP AU_I_GAP_LAG AU_PI_GAP AU_U_GAP` declared in `var` | `@#include "belief_core_decl.inc"` — **12** states |
| `lambda_q sigma_q a1_i a2_i alpha_i_belief beta_u_belief lambda_pi_belief kappa_pi_belief rho_u_gap au_okun_map` declared + 10 `set_param_value` calls | `@#include "belief_core_vals.inc"`, **33 generated literals**, + the 5-line `bc_ok` assert from `dwelling.m.ported:32-40` |
| five hand-written `[name='AU_Y_GAP']`… equations | `@#include "belief_core_eqns.inc"` |
| `res_b_ygap res_b_igap res_b_pigap res_b_ugap` | the core's `res_bc_*` varexo set |
| `var_model(... 'AU_Y_GAP','AU_I_GAP','AU_I_GAP_LAG','AU_PI_GAP','AU_U_GAP','AU_IB_NM_HAT')` | `var_model(model_name = esat_binv, structural, eqtags = ['AU_IB_NM_O','AU_RKB_GAP','AU_IB_NM_HAT','AU_Y_GAP','AU_I_GAP','AU_I_GAP_LAG','AU_PI_GAP','AU_U_GAP','AU_QM_GAP','AU_S_GAP','AU_S_GAP_LAG','AU_G_GAP','AU_YHAT_US','AU_DPCOM','AU_PIBAR'])` |

**KEPT UNCHANGED from amendment 3** (all three were measured and all three are ported, not
estimated): AMENDMENT 1's `au_rkb_i_belief*AU_I_GAP(-1)` leg on `AU_RKB_GAP` — the cross-state
link that makes the companion non-diagonal, without which every added state mints exactly zero
(§1.-97, §1.-173(4)); AMENDMENT 3's `AU_IB_NM_HAT` equation and the single `ll` component
replacing `pe_rkb`; and the Zimic-renamed live target.

⚠ **`au_binv_tw_y` is DELETED, not kept.** Amendment 3 already recorded it as superseded ("kept
declared, weight now inside `var_ib`"). A declared-but-unread parameter is exactly what
`find_dead_names.py` and Check N S3 exist to catch. **Do not carry it forward.**

⚠ **`au_rkb_ar_L1` remains ESTIMATED at ≈0.2946 where production believes `rho_rKB_aux = 0.162`
(1.8x).** Amendment 3 disclosed this as OWED. It is *not* paid by this spec, and it is **not**
licensed either — it is an open item for M8's re-estimation phase, and the block report must keep
saying so. ⚠ Porting it now would be a fourth change inside one step; if the implementer wants it,
it must be a **separately measured** amendment with its own Check B reading.

## §8 NUMBERED FALSIFIABLE PREDICTIONS, WITH KILL CLAUSES

Baseline `[stated]`: `ib_nm` STATES PRESENT **5.3 %**, REPRODUCED **5.3 %**, sign **1/1**,
12 states missing worth 94.6 %. Instrument for every prediction below:
`zsh dd_twin/run_block_check.sh business_inv <tag>` → `python3 dd_twin/aux/check_belief_fidelity.py`.

**P1 — STATES PRESENT rises to 98.4 ± 1.0 %.** Arithmetic: core supplies `u_gap` 57.33 +
`yhat_nm` 10.71 + `i_gap` 5.92 + `g_gap` 0.48 + `yhat_us` 0.23 + `q_m_gap` 0.20 + `pi_au_gap`
0.16 + `s_gap_lag` 0.11 + `s_gap` 0.07 + `pibar_au` 0.01 = **75.22 %**; `var_ib` supplies
`ib_hat` **18.44 %**; `rKB_hat` **5.29 %** is already there. Sum **98.95 %**, less any state
whose mapped loading comes out below Check B's `H_FLOOR`. Remaining absent: `tau_CIT_gap` 0.49 %
(`DATA:`), `yhat_nmk_gap`+`yhat_dw_gap` 0.54 % (M3), `pi_m` 0.00 % (M4), `piQ` 0.00 % (`DATA:`).
**KILL if STATES PRESENT < 60 %** — that would mean the core did not reach the h-vector at all,
i.e. the `var_model` extension did not take, and the step is a repeat of M2a's inert pass.

**P2 — REPRODUCED rises from 5.3 %.** This is the acceptance criterion and the ratchet
(`belief_fidelity_pin.txt`). **KILL CLAUSE: if REPRODUCED FALLS below 5.29 %, the step is dead**
— exactly as the `ih` port was killed by its own test at 1.13 % → 0.00 %, and for the same
reason: presence without magnitude is not reproduction. ⛔ **This is the prediction that can kill
the step, and the `ih` precedent says it is a live risk, not a formality.**

**P3 — the sign ratchet holds: right-signed does not fall below 1, wrong-signed does not rise
above 0.** ⚠ `ih` failed exactly here (`AU_U_GAP` flipped 0 → 1 wrong-signed) with the SAME core
in. **KILL if wrong-signed rises**, unless the flip is traced to production's own law and
adjudicated — and adjudication is a `belief_fidelity_verdicts.txt` row naming the milestone that
pays it, never a licence.

**P4 — `ib_hat`'s ratio lands in `[0.5, 2.0]`, most likely HIGH (1.0–2.5x).** Reasoning: the
`ih` port overshot at 2.58x with `AU_Y_GAP` standing in for a four-way-split `yhat_nm`, and
`var_ib`'s forcing is `yhat_nm - sigma_nm*rKB_hat` with **unit** long-run weight — no `w_qn_*`
split at all, so this block should overshoot **less** than `ih` did. **If `ib_hat` lands above
2.0x, P4 is falsified and the `w_qn_*` hypothesis in `CORE_proof/README.txt` is WRONG** (it
cannot explain an overshoot in an equation that has no `w_qn_*` weights). ⭑ **That refutation
would be worth more than the port**, because it would redirect M3's justification.

**P5 — `AU_RKB_GAP`'s 0.89x does not degrade.** It is the one loading already scoring `ok`.
Amendment 1 adds `au_rkb_i_belief*AU_I_GAP(-1)` to its law, which changes its minted h.
**KILL if `rKB_hat` leaves `[0.5, 2.0]`** — that would be a port making a correct loading wrong,
the §1.-169(5) class (*a leg that improves because another leg went wrong is not an improvement*),
inverted.

**P6 — TOTALGAP gets WORSE.** Recorded, not gating (workflow R2). §1(a) measured this twice and
§5 predicts it: the twin's live speeds were estimated against a weightless companion, so
correcting the companion breaks a compensation that was doing real work. **Report it as
prominently as any gain.** ⛔ It is NOT a kill clause and must not be used as one.

**Guards after the step, on one tree:** V, T, X, L, R, S, C, B, and Z with `--controls`
(all five must fire).

## §9 RISKS AND WHAT I COULD NOT SETTLE

1. `[inferred]` **`AU_PIBAR` in the companion may be redundant for this block.** `pibar_au`
   carries 0.01 % of `ib_nm`'s |h| — below Check B's `H_FLOOR` in practice. It is included
   because the core is shared and is not tailored per block; that is a deliberate consistency
   choice (workflow §1(c): *"the core buys CONSISTENCY, not weight"*), not an oversight. It
   costs a `var_model` member and an estimation column.
2. `[stated]` **`tau_CIT_gap` is a genuine `DATA:` blocker** at 0.49 %. It bounds this block's
   REPRODUCED ceiling below 100 % and nothing in M2–M7 pays it; only a new series would.
3. `[inferred]` **Whether the core's 12 states all mint non-zero here is NOT guaranteed by the
   `dwelling` proof.** Dwelling minted six non-zero cross-state loadings, not twelve. A core
   state that fails to predict `AU_IB_NM_HAT`'s components can still mint zero — Check J's class
   again — and Check B will report it as `INERT`. **That is a finding, not a failure**, but it
   must be read and recorded rather than averaged away.
4. `[stated]` **`sigma_nm` differs between satellite (0.545) and compiled model (0.5366)** — §1.
   Recorded; not acted on; production is READ-ONLY.
5. `[assumed-absent]` I found **no twin object for `yhat_nmk_gap` / `yhat_dw_gap`**; both are M3
   content and both are already named as such in `belief_core_decl.inc`.
6. ⚖ **NOT SETTLED, and it is the workflow's own §6:** the `ih` precedent says a port can raise
   PRESENT from 1 % to 82 % and still be killed by REPRODUCED. If `ib_nm` lands the same way, the
   honest options are (a) refuse and record, or (b) adjudicate the magnitude miss as
   EXPECTED-until-M3 — and (b) is **not currently available**, because
   `belief_fidelity_verdicts.txt` excuses only `INERT` (exactly-zero) loadings, not `scale`
   misses. Extending it to `scale` **changes what the tier scores on**, which is the principal's
   call and not ours. ⛔ **Do not weaken Check B to land this block.**
