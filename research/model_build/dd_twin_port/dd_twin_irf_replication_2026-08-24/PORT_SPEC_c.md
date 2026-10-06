# PORT_SPEC_c — consumption, STAGE 1 spec for the SHARED-CORE + TARGET-LAW fan-out

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-26 -->

Executes STAGE 1 of `research/model_build/dd_twin_port/WORKFLOW_dd_twin_BELIEF_CORE_FANOUT.md` for block **`c`**.
Read-only session: no MATLAB, no edits outside this file, nothing committed.
Every claim below is tagged `[stated]` / `[inferred]` / `[assumed-absent]`.

---

## §0 THE ONE-PARAGRAPH ANSWER, BECAUSE IT INVERTS THE BRIEF

The brief says this block's job is "`var_c` plus `yh_ratio_hat` plus `tau_PAYG_gap` plus the
shared core". **Two of those four are already done and one of them cannot be done, and the
whole 61.8 % prize sits in a single misassigned coefficient.** `[stated]`

- **`var_c` cannot be ported as an equation the way `var_ih` / `var_ib` were.** Production's
  `rho_c_aux = 0` `[stated: model_facts.py rho_c_aux → 0, au_pac.mod:3984]`, so `c_hat` has no
  own-lag: it is a *static* linear combination of the other companion states, which is exactly
  the shape `AU_HH_TARGET` already has. Production's own frozen literal agrees —
  `h_pac_c_var_c_hat_lag_1 = 0.0000000000000000` `[stated: au_pac.mod:988]` — so `c_hat`
  carries **zero** of this block's belief weight and is below Check B's `H_FLOOR`. **Adding an
  `AU_HH_C_HAT` state would be decoration.** ⛔ The dwelling template does not transfer here,
  and this is the single most important structural finding in this spec.
- **`yh_ratio_hat` and `tau_PAYG_gap` are already carried** as `AU_YH_RATIO` and
  `AU_TAU_PAYG_GAP` `[stated: consumption.mod:83,86,262-277]`, with the Zimic split already
  made for `tau` `[stated: consumption.mod:276]`.
- **The defect is the target's WEIGHT on `AU_YH_RATIO`, and it is the belief/live confusion
  register §1.-173 names.** Production's *companion* `var_c` loads `yh_ratio_hat(-1)` at
  `a_c_yh = 1.0`; production's *live* `c_hat` collapses to `a_c_yh*pv_yh`. `consumption.m:201`
  sets the **mint** target's weight to `a_c_yh*wpv(iYH) = 0.0862` — the **live/PV** weight —
  so the object the mint sees is 11.6× under-loaded on the state that carries **61.8 %** of
  this block's belief weight `[stated: consumption.m:201; joint au_c_tw_yh = 0.08621655875]`.
- **The same class hits the y-leg**: `consumption.m:129` builds `direct_y` from
  `pprod('a_c_y')`, which is the **live** 1.0 `[stated: model_facts.py a_c_y → 1, au_pac.mod:3994]`.
  The **companion**'s `a_c_y` is **0.0** `[stated: aux_consumption.mod:97]`, and register §1.-55
  rules that zero *correct and load-bearing* `[stated: aux_consumption.mod:73-95]`.

**⇒ The port is: put production's `var_c` VERBATIM in the mint target (four legs, three of them
already right), split the live target's weights off into their own parameters, add the shared
core, and port the `q_m_gap` leg of `var_yh` that the core newly makes possible.**

---

## §1 THE TARGET LAW VERBATIM, WITH COMPILED VALUES

### 1.1 `var_c` — the block's target law (BELIEF form; this is what the mint must see)

`dynare/aux/aux_consumption.mod:230-231` `[stated]` — verbatim:

```
    [name = 'var_c']
    c_hat = rho_c_aux*c_hat(-1) + a_c_y*((1-phi_fo)*w_qn_m*q_m_gap(-1) + w_qn_nm*yhat_nm(-1) + w_qn_nmk*yhat_nmk_gap(-1) + w_qn_dw*yhat_dw_gap(-1)) + a_c_i*i_gap(-1) + a_c_pi*pi_au_gap(-1) + a_c_u*u_gap(-1) + a_c_yh*yh_ratio_hat(-1) + a_c_PAYG*tau_PAYG_gap(-1) + eps_var_c;
```

⚠ **The brief cites `aux_consumption.mod:277`. The equation is at `:230-231` in the working tree.**
`:277` is inside the `shocks;` block. Use `:230-231`. `[stated]`

| parameter | COMPILED value (`model_facts.py`) | companion value (`aux_consumption.mod`) | status in the port |
|---|---|---|---|
| `rho_c_aux` | **0** (`au_pac.mod:3984`) | 0.0 (`:97`) | ⛔ **DEAD — do not write the own-lag** |
| `a_c_y` | **1** (`au_pac.mod:3994`) | **0.0** (`:97`) | ⛔ **DEAD IN THE BELIEF FORM — do not write.** ⚠ compiled ≠ companion; see §5 risk R5 |
| `a_c_u` | **0** (`au_pac.mod:3987`) | 0.0 (`:98`) | ⛔ **DEAD — do not write** |
| `a_c_i` | **−1.1455847255369929** (`au_pac.mod:3985`, DISPLAY space ×100) | −0.011455847255369929 (`:97`) | live: `a_c_i/100`; **equals the companion's exactly** — port as `pprod('a_c_i')/100` |
| `a_c_pi` | **+1.1455847255369929** (`au_pac.mod:3986`) | +0.011455847255369929 (`:98`) | as above, `pprod('a_c_pi')/100` |
| `a_c_yh` | **1** (`au_pac.mod:3995`) | 1.0 (`:98`) | ✅ identical — **the mint weight is 1.0** |
| `a_c_PAYG` | **−0.23866348448687355** (`au_pac.mod:986`) | −0.23866348448687355 (`:102`) | ✅ identical |
| `phi_fo` | 0.70 (`au_pac.mod:1682`) | 0.70 | irrelevant once `a_c_y = 0` |  [superseded] — the SATELLITE's value, quoted DELIBERATELY because the satellite-vs-compiled divergence IS the finding (Check N's class). Production is READ-ONLY.
| `beta_pac` | 0.98 (`au_pac.mod:1812`) | 0.98 | discount, unchanged |
| `b0_c` / `b1_c` / `b2_c` / `b3_c` | 0.2006 / 0.0100 / **0** / 0.0265 | — | host speeds, already ported; `b2_c` CLOSED NEGATIVE |

**⇒ the BELIEF target, at production's own values, has exactly FOUR live legs:**

```
c_hat = (a_c_i/100)*i_gap(-1) + (a_c_pi/100)*pi_au_gap(-1) + a_c_yh*yh_ratio_hat(-1) + a_c_PAYG*tau_PAYG_gap(-1)
      = -0.011455847*i_gap(-1) + 0.011455847*pi_au_gap(-1) + 1.0*yh_ratio_hat(-1) - 0.238663484*tau_PAYG_gap(-1)
```

### 1.2 `var_yh` — the block-specific state carrying 61.8 % of the weight

`dynare/aux/aux_consumption.mod:227-228` `[stated]`:

```
    [name = 'var_yh']
    yh_ratio_hat = rho_yh_aux*yh_ratio_hat(-1) + a_yh_y*(w_qn_m*q_m_gap(-1) + w_qn_nm*yhat_nm(-1) + w_qn_nmk*yhat_nmk_gap(-1) + w_qn_dw*yhat_dw_gap(-1)) + a_yh_u*u_gap(-1) + eps_var_yh;
```

| parameter | COMPILED | source |
|---|---|---|
| `rho_yh_aux` | **0.7837** | `au_pac.mod:3973` |
| `a_yh_y` | **0.12** | `au_pac.mod:3981` |
| `a_yh_u` | **−0.07** | `au_pac.mod:3982` |
| `w_qn_m` | **0.1180** | `au_pac.mod:1524` |
| `w_qn_nm` | **0.5830** | `au_pac.mod:1525` — ⚠ *ex-agriculture* |
| `w_qn_ag` | **0.0213** | `au_pac.mod:1607` |
| `w_qn_nmk` | **0.1849** | `au_pac.mod:1526` — **M3 blocker** |
| `w_qn_dw` | **0.0928** | `au_pac.mod:1527` — **M3 blocker** |

⚠⚠ **`w_qn_nm` in the companion file is 0.6043 `[stated: aux_consumption.mod:135]`, not the
compiled 0.5830.** The difference is exactly `w_qn_ag = 0.0213` — the companion folds
agriculture into the non-mining leg (its combo sums to 1.0000; the compiled four sum to
0.9787). **Any implementer writing `pprod('w_qn_nm')` here silently drops agriculture.**
The correct expression is `pprod('w_qn_nm') + pprod('w_qn_ag')`, with an assert that it equals
0.6043 to 1e-12. `[stated + arithmetic]`

**Legs and their milestones:**

| leg | object | verdict |
|---|---|---|
| `rho_yh_aux*yh_ratio_hat(-1)` | `AU_YH_RATIO` | ✅ port (already present) |
| `a_yh_y*w_qn_m*q_m_gap(-1)` | `AU_QM_GAP` | ✅ **NEWLY PORTABLE — the shared core supplies it** |
| `a_yh_y*(w_qn_nm+w_qn_ag)*yhat_nm(-1)` | `AU_Y_GAP` | ✅ port, on the core's DISCLOSED `b_yhat_nm → AU_Y_GAP` substitution |
| `a_yh_y*w_qn_nmk*yhat_nmk_gap(-1)` | non-market public VA | ⛔ **M3** — do not substitute |
| `a_yh_y*w_qn_dw*yhat_dw_gap(-1)` | dwellings VA | ⛔ **M3** — do not substitute |
| `a_yh_u*u_gap(-1)` | `AU_U_GAP` | ✅ port with the `/100` bridge (§2) |

### 1.3 `var_tau_PAYG_gap` — the second block-specific state (20.4 %)

`dynare/aux/aux_consumption.mod:221-222` `[stated]`:

```
    [name = 'var_tau_PAYG_gap']
    tau_PAYG_gap = rho_tau_PAYG*tau_PAYG_gap(-1) + eps_tau_PAYG;
```

`rho_tau_PAYG = 0.92` `[stated: au_pac.mod:4080]`. **No forcing legs.** ✅ **ALREADY PORTED
CORRECTLY** at `consumption.mod:269-270`. Do not touch it. Check B scores it at ratio 0.92 →
`ok` today `[stated: Check B run, 2026-08-26]`.

### 1.4 Where production's belief weight actually is — the target list, measured

Computed from the 24 `h_pac_c_*` frozen literals `[stated: au_pac.mod:987-1007, 1135, 1141, 1147]`;
`Σ|h| = 0.182722456491218`:

| production state | h | share | twin status after this port |
|---|---|---|---|
| `yh_ratio_hat` | +0.1129662638 | **61.824 %** | `AU_YH_RATIO` ✅ (weight fix is the whole job) |
| `tau_PAYG_gap` | −0.0372160067 | **20.368 %** | `AU_TAU_PAYG_GAP` ✅ |
| `yhat_nm` | +0.0163439845 | 8.945 % | `AU_Y_GAP` ✅ (disclosed substitution) |
| `yhat_dw_gap` | +0.0046741685 | 2.558 % | ⛔ **M3** |
| `q_m_gap` | +0.0030586814 | 1.674 % | `AU_QM_GAP` ✅ **NEW (core)** |
| `yhat_nmk_gap` | +0.0029036090 | 1.589 % | ⛔ **M3** |
| `i_gap` | −0.0020213364 | 1.106 % | `AU_I_GAP` ✅ |
| `yhat_us` | +0.0010790512 | 0.591 % | `AU_YHAT_US` ✅ **NEW (core)** |
| `g_gap` | +0.0008057558 | 0.441 % | `AU_G_GAP` ✅ **NEW (core)** |
| `pi_au_gap` | +0.0006292627 | 0.344 % | `AU_PI_GAP` ✅ |
| `s_gap_lag` | −0.0004985793 | 0.273 % | ⛔ **M4 — see §7 P6, THE KILL** |
| `s_gap` | +0.0002766817 | 0.151 % | ⛔ **M4 — see §7 P6, THE KILL** |
| `u_gap` | +0.0001990224 | 0.109 % | `AU_U_GAP` ✅ |
| `pibar_au` | −0.0000347186 | 0.019 % | `AU_PIBAR` (core) — **below `H_FLOOR`** |
| `pi_m` | +0.0000116276 | 0.006 % | ⛔ M4 — below floor |
| `dln_pcom` | +0.0000034108 | 0.002 % | `AU_DPCOM` (core) — below floor |
| `piQ` | −0.0000002960 | 0.000 % | ⛔ DATA — below floor |
| `c_hat`, `i_gap_lag`, `ibar`, `pi_us_gap`, `pibar_us`, `wt_H_real_gap` | **exactly 0** | 0 % | ⛔ **DEAD — never write** |

**⇒ `wt_H_real_gap` must NOT be added** even though `aux_consumption.mod:224-225` carries it: its
`h` is exactly zero because it is a pure sink no companion equation reads `[stated:
aux_consumption.mod:105-113 + h_pac_c_var_wt_H_real_gap_lag_1 = 0]`. Writing it is decoration.

---

## §2 THE UNIT BRIDGE FOR EVERY TERM, DERIVED

Twin unit classes `[stated: CLAUDE.md Conventions; dd_twin/data/build_dbase.m]`:

| twin state | class | evidence |
|---|---|---|
| `AU_I_GAP` | **PERCENT** (%/q) | `build_dbase.m:279` `i_nom_q - AU_IBAR` |
| `AU_PI_GAP` | **PERCENT** | `build_dbase.m:280` `pi_au_q - AU_PIBAR` |
| `AU_U_GAP` | **PERCENT** (pp) | `build_dbase.m:419` `AU_U - AU_UBAR` |
| `AU_Y_GAP` | **FRACTION** | `build_dbase.m:489` `log(AU_YER) - AU_YSTAR_L` |
| `AU_YH_RATIO` | **FRACTION** | constructed by its own law from `AU_Y_GAP` |
| `AU_TAU_PAYG_GAP` | **FRACTION** | AR on a tax-rate gap; production's is a rate gap |
| `AU_QM_GAP` | **FRACTION** | `build_dbase.m:648-651`, built with an explicit `/100` on `AU_YHAT_US` |
| `AU_YHAT_US` | **PERCENT** | `build_dbase.m:312` "US output gap, percent"; `exports.mod:149,153,171` and `mining.mod:204` all carry `/100` |
| `AU_S_GAP` | **FRACTION** | `build_dbase.m:604` `-(ln_twi - mean(ln_twi))` |
| `AU_DPCOM` | **FRACTION** | `build_dbase.m:640` `[NaN; diff(AU_PCOM_L)]` |
| `AU_G_GAP` | **FRACTION** | `belief_core_dbase.m:31-40`, cumulated log-growth deviation |
| `AU_PIBAR` | **PERCENT** | `build_dbase.m:269-274` |

Production side `[stated]`: `i_gap`, `pi_au_gap`, `pibar_au`, `dln_pcom` are **PERCENT**;
`u_gap`, `yhat_nm`, `yhat_us`, `q_m_gap`, `s_gap`, `g_gap` are **FRACTION**.
The two decisive proofs, both from visible bridges production writes itself:
`au_pac.mod:2097` `-beta_u_belief*(100*b_u_gap)` ⇒ `b_u_gap` is fraction; and
`au_pac.mod:3085` `b_us_pcom*(100*yhat_us)` ⇒ **`yhat_us` is FRACTION and `dln_pcom` is
PERCENT.** `[stated]`

### 2.1 Bridges for THIS BLOCK's equations

| term (twin) | production term | derivation | bridge |
|---|---|---|---|
| `(a_c_i/100)*AU_I_GAP` in the target | `a_c_i*i_gap(-1)`, `a_c_i` display-space ×100 | `pprod('a_c_i')/100 = −0.011455847` = the companion's own literal exactly | **`/100`, VISIBLE, on the parameter** |
| `(a_c_pi/100)*AU_PI_GAP` | `a_c_pi*pi_au_gap(-1)` | as above | **`/100`, VISIBLE** |
| `a_c_yh*AU_YH_RATIO` | `a_c_yh*yh_ratio_hat(-1)` | both FRACTION, target is a log level | **NONE. Coefficient is exactly 1.0.** |
| `a_c_PAYG*AU_TAU_PAYG_GAP` | `a_c_PAYG*tau_PAYG_gap(-1)` | both FRACTION | **NONE** |
| `a_yh_y*w_qn_m*AU_QM_GAP(-1)` | `a_yh_y*w_qn_m*q_m_gap(-1)` | both FRACTION | **NONE** |
| `a_yh_y*(w_qn_nm+w_qn_ag)*AU_Y_GAP(-1)` | `a_yh_y*w_qn_nm*yhat_nm(-1)` | both FRACTION | **NONE** (the *weight* changes, not the units) |
| `a_yh_u*(AU_U_GAP(-1)/100)` | `a_yh_u*u_gap(-1)` | production's `u_gap` FRACTION, twin PERCENT | **`/100`, VISIBLE** — already correct at `consumption.mod:264` |
| `rho_tau_PAYG*AU_TAU_PAYG_GAP(-1)` | same | pure AR | **NONE** |
| `b3_c*AU_Y_GAP` (host) | `yhat_au*b3_c` | both FRACTION | **NONE** — unchanged |

⚠ **`rKB_hat` does not appear in this block.** The `×uc_k_ss`-never-`×100` hazard (register
§1.-163) is a `ib_nm` concern; block `c` has no user-cost state. `[stated]`

### 2.2 ⛔⛔ THREE MISSING BRIDGES IN THE SHARED CORE — found by doing this derivation

These are defects in `belief_core_eqns.inc`, a **GENERATED, SHARED** file. They affect **all
five blocks**, not just `c`. I cannot fix them (one-file limit, and the fix belongs in
`dd_twin/aux/make_belief_core.py`). **They must be fixed before Stage 2 or every block that
includes the core carries a 100× world-demand channel.**

1. `belief_core_eqns.inc:33` — `AU_Y_GAP = ... + bc_delta*AU_YHAT_US(-1) + ...`
   `AU_Y_GAP` is FRACTION, `AU_YHAT_US` is PERCENT, `bc_delta = delta = 0.0033` is
   production's per-FRACTION coefficient. **Missing `/100`. 100× too strong.** `[stated]`
2. `belief_core_eqns.inc:60-61` — `AU_QM_GAP = ... + bc_psi_qm_wd_belief*AU_YHAT_US(-1) + ...`
   Same class. **Missing `/100`.** ⭑ And this one is *self-refuting*: the twin's own dbase
   history for `AU_QM_GAP` is built as
   `AU_QM_GAP(t) = rho_qm*AU_QM_GAP(t-1) + psi_qm_wd*AU_YHAT_US(t-1)/100`
   `[stated: build_dbase.m:648-651]` — **the history and the core's law disagree by 100×.**
   `exports.mod:153` writes the same leg with the `/100` `[stated]`.
3. `belief_core_eqns.inc:47` — `AU_PI_GAP = ... + bc_gamma_oil_belief*AU_DPCOM(-1) + ...`
   `AU_PI_GAP` is PERCENT, `AU_DPCOM` is FRACTION, `gamma_oil_belief` is per-PERCENT.
   **Missing `×100`.** Immaterial for `c` (`h` share 0.002 %) but material for `ib_m`
   (`dln_pcom` 0.80 %) and `pQ_nm`.
   ⚠ The core's own header comment labels `AU_DPCOM` "percent" `[stated: belief_core_decl.inc:41]`
   — that label is wrong for the twin state; `build_dbase.m:640` is authoritative.

### 2.3 ⛔ TWO MISSING BRIDGES IN CHECK B ITSELF — and they form a COMPENSATING-ERROR TRAP

`check_belief_fidelity.py` declares `BRIDGE_CONST = {'u_gap': ('x100', 100.0)}` and
`BRIDGE_PARAM = {'rKB_hat': ...}` and nothing else `[stated: check_belief_fidelity.py]`. It
therefore compares:

- `yhat_us`: twin `AU_YHAT_US` PERCENT against production's FRACTION `h`, **with no bridge**.
  The correct entry is `'yhat_us': ('x100', 100.0)`, the same derivation as `u_gap`.
- `dln_pcom`: twin FRACTION against production's PERCENT `h`, **with no bridge**. Correct entry
  `('x0.01', 0.01)`.

⭑⭑⭑ **The trap:** defect §2.2(1)/(2) makes the twin's internal `yhat_us` transmission 100× too
STRONG; §2.3 makes the reported comparison 100× too SMALL. **They cancel in the number Check B
prints.** A reviewer reading `yhat_us  ratio 1.0  ok` would be reading a model that is 100×
wrong. Fixing either one alone makes the printed ratio look 100× worse. **Both must be fixed in
the same change, or neither reading means anything.** `[inferred, from the two derivations above]`

---

## §3 THE BELIEF-VS-LIVE SPLIT

### 3.1 The rule, restated in this block's terms

The **MINT** sees `dd_twin/blocks/consumption.mod`'s `[name='AU_HH_TARGET']` equation and the
companion laws named in `var_model(... eqtags=[...])`. The **JOINT** model runs whatever
`cherrypick(...)` exports. Production insulates the two at `au_pac.mod:2072` `[stated]`.
`consumption.mod`'s P48/P49 note is the origin of the doctrine and records the price of
getting it backwards: consumption "exploded to +3.35 % @Q60 and PARITY 1/2/3 walls failed"
`[stated: consumption.mod:290-298]`.

### 3.2 Object by object

**(a) `c_hat` / `AU_HH_TARGET` — BELIEF ≠ LIVE. Rename REQUIRED (already present, keep).**

Production BELIEF `[aux_consumption.mod:231]` vs LIVE `[au_pac.mod:2140]`:

| leg | BELIEF (`var_c`) | LIVE (`c_hat`) |
|---|---|---|
| own lag | `rho_c_aux = 0` | `rho_c_aux = 0` — same |
| income | `a_c_y = 0` × VA-weighted **GAP** combo | `a_c_y = 1` × `(ln_QN_cyc − ln_QN_g − phi_fo*w_qn_m*ln_QN_m_cyc)/norm_c_inc` — a de-drifted **POTENTIAL LEVEL** |
| rate / inflation | `a_c_i*i_gap(-1)`, `a_c_pi*pi_au_gap(-1)` | `(i_gap(-1)/100)*a_c_i`, `(pi_au_gap(-1)/100)*a_c_pi` — **numerically identical** |
| income ratio | `a_c_yh*yh_ratio_hat(-1)`, **`a_c_yh = 1.0`** | `a_c_yh*yh_ratio_hat(-1) + a_c_yh*a_c_pv*(pv_yh(-1) − yh_ratio_hat(-1))` = **`a_c_yh*pv_yh(-1)`** at `a_c_pv = 1` |
| PAYG | `a_c_PAYG*tau_PAYG_gap(-1)` | same |
| wealth / HtM | absent | `a_c_w`, `beta_cl`, `beta_ct`, `beta_cp` legs |

`a_c_pv = 1.0` `[stated: au_pac.mod:3997]`, `norm_c_inc = 0.80121340616172` `[stated: au_pac.mod:1687]`.

⇒ **The rename `[name='AU_HH_TARGET_LIVE', rename='AU_HH_TARGET_tmp->AU_HH_TARGET']`
(consumption.mod:299) STAYS.** What changes is that the two equations may no longer SHARE
their gap-leg parameters. Today they share `au_c_tw_i`, `au_c_tw_pi`, `au_c_tw_yh`,
`au_c_tw_u`, `au_c_tw_tau` and differ only in `y` `[stated: consumption.mod:286-302]`. After
this port they differ in `yh`, `i`, `pi`, `u` **and** `y`.

**EXACT EDIT — `consumption.mod`:**

```
  // BELIEF form — production's var_c (aux_consumption.mod:230-231) VERBATIM at production's
  // own COMPANION values. rho_c_aux = 0, a_c_y = 0, a_c_u = 0 -> those three legs are DEAD at  [superseded] — the SATELLITE's value, quoted DELIBERATELY because the satellite-vs-compiled divergence IS the finding (Check N's class). Production is READ-ONLY.
  // production's own values and are NOT WRITTEN (writing them is decoration; register 1.-55
  // rules the a_c_y zero load-bearing and forbids syncing it to the live 1.0).
  [name='AU_HH_TARGET']
  AU_HH_TARGET = AU_HH_OCOR_L + au_c_tw_i*AU_I_GAP + au_c_tw_pi*AU_PI_GAP
               + au_c_tw_yh*AU_YH_RATIO + au_c_tw_tau*AU_TAU_PAYG_GAP;

  // LIVE form — UNCHANGED IN VALUE from what this block ships today; only the parameter NAMES
  // change, so that the belief weights can move without moving the live ones. Production's live
  // c_hat collapses its income-ratio legs to a_c_yh*pv_yh (a_c_pv = 1), which the twin renders
  // as the companion's discounted forecast weights wpv(.) -- unchanged, deliberately, so this
  // step is a SINGLE-VARIABLE experiment on the belief side (R2: scored on Check B).
  [name='AU_HH_TARGET_LIVE', rename='AU_HH_TARGET_tmp->AU_HH_TARGET']
  AU_HH_TARGET_tmp = AU_HH_OCOR_L + au_c_tw_i_live*AU_I_GAP + au_c_tw_pi_live*AU_PI_GAP
               + au_c_tw_yh_live*AU_YH_RATIO + au_c_tw_y_live*AU_Y_GAP
               + au_c_tw_u_live*AU_U_GAP + au_c_tw_tau*AU_TAU_PAYG_GAP;
```

**EXACT EDIT — `consumption.m`** (replaces lines 198-207):

```matlab
% ---- MINT target weights: production's var_c (aux_consumption.mod:230-231) VERBATIM.
% ⛔ NO pv-anchor term. The pv chain is a LIVE-only object (au_pac.mod:2140/2753/2755); the
% COMPANION var_c has no pv_yh leg at all, and the mint sees the COMPANION. Putting the pv
% weight here is what put a_c_yh at 0.0862 instead of 1.0 and cost 61.8 % of this block's
% belief weight (register 1.-173's belief-vs-live class).
set_param_value('au_c_tw_i',   pprod('a_c_i')  / 100);   % display space x100 -> equation space
set_param_value('au_c_tw_pi',  pprod('a_c_pi') / 100);
set_param_value('au_c_tw_yh',  pprod('a_c_yh'));         % = 1.0 EXACTLY, the companion's own loading
set_param_value('au_c_tw_tau', pprod('a_c_PAYG'));
% ---- LIVE target weights: byte-identical to what this block shipped before this change.
set_param_value('au_c_tw_i_live',   direct_i   + a_c_yh*wpv(iI));
set_param_value('au_c_tw_pi_live',  direct_pi  + a_c_yh*wpv(iPI));
set_param_value('au_c_tw_yh_live',              a_c_yh*wpv(iYH));
set_param_value('au_c_tw_u_live',               a_c_yh*wpv(iU));
set_param_value('au_c_tw_y_live',               a_c_yh*wpv(iY));
% ⛔ direct_y is DELETED. consumption.m:129 built it from pprod('a_c_y') = 1.0, which is the
% LIVE value; the COMPANION's a_c_y is 0.0 and register 1.-55 rules that zero CORRECT (the two
% sides are different objects: a de-drifted POTENTIAL LEVEL vs a VA-weighted sum of output GAPS).
assert(pprod('rho_c_aux') == 0 && pprod('a_c_u') == 0, ...
    'var_c: an own-lag or slack leg came alive in the compiled model — re-read aux_consumption.mod:230 before porting');
```

⚠ `direct_i`, `direct_pi`, `a_c_yh`, `wpv` are all already computed at `consumption.m:123-131,194`
`[stated]`. `direct_y` (line 129) is deleted. The `wpv` block (lines 177-196) is **kept** — it
now serves the live target only, and its two asserts stay.

**(b) `yh_ratio_hat` — BELIEF ≡ LIVE. ⛔ NO RENAME. Proved from both files.**

BELIEF `[aux_consumption.mod:228]`:
`yh_ratio_hat = rho_yh_aux*yh_ratio_hat(-1) + a_yh_y*(w_qn_m*q_m_gap(-1) + w_qn_nm*yhat_nm(-1) + w_qn_nmk*yhat_nmk_gap(-1) + w_qn_dw*yhat_dw_gap(-1)) + a_yh_u*u_gap(-1) + eps_var_yh;`

LIVE `[au_pac.mod:2137]`:
`yh_ratio_hat = rho_yh_aux*yh_ratio_hat(-1) + yhat_au(-1)*a_yh_y + u_gap(-1)*a_yh_u + eps_var_yh;`

and `[aux_consumption.mod:200-201]` defines
`yhat_au = w_qn_m*q_m_gap + w_qn_nm*yhat_nm + w_qn_nmk*yhat_nmk_gap + w_qn_dw*yhat_dw_gap`.
**Substituting the definition makes the two equations character-for-character the same object,
at the same three parameter values.** `[stated, both files]`

⇒ **The rename is unnecessary and must NOT be added.** One equation serves both, and it is
cherrypicked as itself (§4).

**(c) `tau_PAYG_gap` — BELIEF ≠ LIVE. Rename REQUIRED (already present, keep unchanged).**

BELIEF `[aux_consumption.mod:222]`: `tau_PAYG_gap = rho_tau_PAYG*tau_PAYG_gap(-1) + eps_tau_PAYG;`
LIVE `[au_pac.mod:3348]`: `tau_PAYG_gap = rho_tau_PAYG*tau_PAYG_gap(-1) + alpha_tau*yhat_au(-1) + eps_tau_PAYG;`
`alpha_tau = 0.05` `[stated: au_pac.mod:1233]`.
✅ `consumption.mod:269-277` already encodes exactly this split. **Do not touch.**

**(d) The shared core — BELIEF forms only, none renamed, none cherrypicked (except §4).**
`belief_core_eqns.inc` is production's insulated belief VAR; the joint keeps each state's live
law from its owning block `[stated: belief_core_eqns.inc:24-28]`. Verified for this block:
`AU_QM_GAP`, `AU_S_GAP`, `AU_YHAT_US`, `AU_DPCOM`, `AU_PIBAR`, `AU_Y_GAP`, `AU_I_GAP`,
`AU_I_GAP_LAG`, `AU_PI_GAP`, `AU_U_GAP` each already have exactly one live defining equation in
`dd_twin/model/consumption_joint.mod` `[stated: joint lines 1019, 926, 839, 848, 824, 1076, 818,
821, 827, 1061]`. `AU_S_GAP_LAG` and `AU_G_GAP` have **none** — that is §4's business.

---

## §4 THE CHERRYPICK DECISION, STATE BY STATE

Rule `[stated: workflow §4 item 4]`: a state whose **companion law is its ONLY law MUST be
cherrypicked**, or `aggregate()` silently resolves it exogenous-from-dbase and the channel is
dead while every wall stays green. A state that also has a LIVE law elsewhere **must NOT** be.

| state | live law elsewhere? | cherrypick? | evidence |
|---|---|---|---|
| `AU_Y_GAP` | yes, supply | **NO** | joint:1076 |
| `AU_I_GAP` | yes, policy | **NO** | joint:818 |
| `AU_I_GAP_LAG` | yes (definitional) | **NO** | joint:821 |
| `AU_PI_GAP` | yes, prices | **NO** | joint:827 |
| `AU_U_GAP` | yes, employment | **NO** | joint:1061 |
| `AU_QM_GAP` | yes, exports/mining | **NO** | joint:1019 |
| `AU_S_GAP` | yes, financial | **NO** | joint:926 |
| `AU_YHAT_US` | yes, mining | **NO** | joint:839 |
| `AU_DPCOM` | yes, mining | **NO** | joint:848 |
| `AU_PIBAR` | yes, policy | **NO** | joint:824 |
| `AU_YH_RATIO` | **no** — companion law is its only law, and belief ≡ live (§3.2b) | **YES** (already) | joint:812 exists only because this block exports it |
| `AU_TAU_PAYG_GAP` | **no**, and belief ≠ live | **YES, as `AU_TAU_PAYG_LIVE`** (already) | consumption.m:298 |
| `AU_S_GAP_LAG` | **no** | ⛔ **EXCLUDED FROM THIS BLOCK ENTIRELY — see §7 P6** | no defining line in the joint |
| `AU_G_GAP` | **no** | ⚠ **YES, IF AND ONLY IF NO EARLIER STAGE-2 BLOCK EXPORTS IT** | no defining line in the joint |

### 4.1 The exact `cherrypick` edit

`consumption.m:297-298`, current:
```matlab
cherrypick('consumption', fullfile('..', 'simulation', 'estimation', 'consumption'), ...
    {'AU_CONSUMPTION_PAC', 'AU_HH_OCOR_TARGET', 'AU_HH_YPOT', 'AU_WB_L', 'AU_HH_TARGET_LIVE', 'AU_YH_RATIO', 'AU_TAU_PAYG_LIVE'}, false);
```
proposed:
```matlab
% AU_G_GAP joins the list: its companion law (belief_core_eqns.inc, production's b_g_gap at
% au_pac.mod:2078) is its ONLY law -- no twin block defines it (checked: no defining line in
% consumption_joint.mod, and fiscal.mod carries AU_G but no gap state). Omitting it lets
% aggregate() resolve it exogenous-from-dbase and the fiscal belief channel dies silently.
% ⚠ EXACTLY ONE block may export it. Stage 2 order is ib_m -> n_nm -> c -> ih -> pQ_nm, so if
% ib_m or n_nm already exports AU_G_GAP, DROP it here instead -- a duplicate equation in the
% joint is a hard aggregate() failure, not a silent one.
cherrypick('consumption', fullfile('..', 'simulation', 'estimation', 'consumption'), ...
    {'AU_CONSUMPTION_PAC', 'AU_HH_OCOR_TARGET', 'AU_HH_YPOT', 'AU_WB_L', 'AU_HH_TARGET_LIVE', ...
     'AU_YH_RATIO', 'AU_TAU_PAYG_LIVE', 'AU_G_GAP'}, false);
```

⭑ **The dwelling template omits `AU_G_GAP` from its cherrypick list**
`[stated: CORE_proof/dwelling.m.ported cherrypick line]`. Either the dwelling proof never
reached `aggregate()` with the core in, or it landed the exogenous-from-dbase trap the
workflow's own item 4 describes. **Flag to the orchestrator: this is a cross-block
coordination decision, not a block-c decision.**

### 4.2 The `var_model` member list

`consumption.mod:177`, current 8 members. Proposed — **core states MINUS the s_gap pair**:

```
var_model(model_name = esat_consumption, structural, eqtags = [
  'AU_HH_OCOR_L', 'AU_YH_RATIO', 'AU_TAU_PAYG_GAP',
  'AU_Y_GAP', 'AU_I_GAP', 'AU_I_GAP_LAG', 'AU_PI_GAP', 'AU_U_GAP',
  'AU_QM_GAP', 'AU_G_GAP', 'AU_YHAT_US', 'AU_DPCOM', 'AU_PIBAR']);
```

⛔ **`AU_S_GAP` and `AU_S_GAP_LAG` are deliberately NOT members.** The reason is derived, not
cautious — see §7 P6. Their equations still come in with `belief_core_decl.inc` /
`belief_core_eqns.inc`; they are simply not companion members for this block, and are not
cherrypicked, so the joint is untouched by them.

### 4.3 Declarations to REMOVE from `consumption.mod`

> ⚠ **[superseded] 2026-08-27 (M4 STEP A, driver §3.5).** This section reads as a plan for
> objects that are still present. **M3 STAGE C executed it**: `res_c_pigap`, `res_c_ygap` and
> `res_c_ugap` — and the five duplicate core laws, and the ten parameters — **no longer exist in
> `dd_twin/blocks/consumption.mod`** (`DECISION_RULE_M3C.md` C1/C2). The section is left in place
> as the record of what was removed and why; every "**Remove from**" below is **DONE**, not
> pending. ⭑ Their `claim_names_pin.txt` rows were written when they did not exist *yet* and now
> describe them as not existing *yet* again — the same words for the opposite fact. Those reasons
> are corrected in the pin (a REASON restatement, not a ratchet loosening: the same names in the
> same file remain adjudicated).

The core declares `AU_Y_GAP`, `AU_I_GAP`, `AU_I_GAP_LAG`, `AU_PI_GAP`, `AU_U_GAP`
`[stated: belief_core_decl.inc:26-32]`. `consumption.mod:80-85` declares four of them and
`consumption.mod:96-100` declares their residuals. **Remove from `consumption.mod`:**
`AU_I_GAP`, `AU_I_GAP_LAG`, `AU_PI_GAP`, `AU_Y_GAP`, `AU_U_GAP` (var); `res_AU_I_GAP`,
`res_c_pigap`, `res_c_ygap`, `res_c_ugap` (varexo); the parameters `lambda_q`, `sigma_q`,
`a1_i`, `a2_i`, `alpha_i_belief`, `beta_u_belief`, `lambda_pi_belief`, `kappa_pi_belief`,
`rho_u_gap`, `au_okun_map` (all superseded by `bc_*`); and the equations
`[name='AU_I_GAP']`, `[name='AU_I_GAP_LAG']`, `[name='AU_PI_GAP']`, `[name='AU_U_GAP']`,
`[name='AU_Y_GAP']` at `consumption.mod:231-257`. `@#include "belief_core_decl.inc"` goes after
the `var` block, `"belief_core_vals.inc"` before `var_model`, `"belief_core_eqns.inc"` inside
`model;` — the dwelling placement exactly `[stated: dwelling.mod.ported diff]`.

The core's laws are a **strict superset** of the block's for all four shared states: the core's
`AU_Y_GAP` adds `bc_delta*AU_YHAT_US(-1) + bc_phi_g_belief*AU_G_GAP(-1)`; its `AU_PI_GAP` adds
`bc_gamma_oil_belief*AU_DPCOM(-1)`; `AU_I_GAP`, `AU_I_GAP_LAG` and `AU_U_GAP` are identical
term-for-term. `[stated: compare consumption.mod:231-257 with belief_core_eqns.inc:31-73]`
⇒ no conflict, no behaviour lost. `consumption.m:50-58,67` must drop the corresponding `port.*`
fields; `consumption.m:184-192`'s `wpv` matrix must read `pval('bc_*')` instead.

### 4.4 The `var_yh` port — the one new equation term

`consumption.mod:262-264`, proposed:
```
  // production's var_yh (aux_consumption.mod:227-228) -- the q_m_gap leg is NEWLY portable
  // because the shared core supplies AU_QM_GAP. ⚠ w_qn_nm_ag = w_qn_nm + w_qn_ag: the COMPANION
  // file's w_qn_nm is 0.6043 (agriculture folded in), the COMPILED one is 0.5830, and the
  // difference is exactly w_qn_ag = 0.0213. The nmk (0.1849) and dw (0.0928) legs read states
  // the twin does not carry -- M3, NOT substituted onto AU_Y_GAP.
  [name='AU_YH_RATIO']
  AU_YH_RATIO = rho_yh_aux*AU_YH_RATIO(-1)
              + a_yh_y*(w_qn_m*AU_QM_GAP(-1) + w_qn_nm_ag*AU_Y_GAP(-1))
              + a_yh_u*(AU_U_GAP(-1)/100) + res_AU_YH_RATIO;
```
with, in `consumption.m`:
```matlab
port.w_qn_m    = pprod('w_qn_m');
port.w_qn_nm_ag = pprod('w_qn_nm') + pprod('w_qn_ag');
assert(abs(port.w_qn_nm_ag - 0.6043) < 1e-12, ...
    'var_yh: w_qn_nm + w_qn_ag no longer equals the companion aux_consumption.mod:135 value 0.6043');
```
and `w_qn_c_sum` deleted (it was 0.9787 — the compiled four-way sum, which itself dropped
agriculture; production's companion combo sums to exactly 1.0000). `[stated + arithmetic]`

---

## §5 DBASE HISTORY

Dynare's PAC estimator reads a data series for **every** `var_model` member
`[stated: belief_core_dbase.m:7-11]`; a member with no history dies on a bare
`dseries::subsref: Unknown public method`. ⛔ A zero/constant series is not acceptable: it mints
a loading of exactly zero.

| member | already on the dbase? | construction | assert |
|---|---|---|---|
| `AU_HH_OCOR_L` | yes (dyn_ols target) | unchanged | — |
| `AU_Y_GAP` | **yes** | `build_dbase.m:489` | — |
| `AU_I_GAP` | **yes** | `build_dbase.m:279` | — |
| `AU_PI_GAP` | **yes** | `build_dbase.m:280` | — |
| `AU_U_GAP` | **yes** | `build_dbase.m:419` | — |
| `AU_QM_GAP` | **yes** | `build_dbase.m:648-651` (its own law on `AU_YHAT_US`) | ⚠ add `std > 0`; and see §2.2(2) — the history carries a `/100` the core's law omits |
| `AU_YHAT_US` | **yes** | `build_dbase.m:312`, the manual panel | add `std > 0` |
| `AU_DPCOM` | **yes** | `build_dbase.m:640` | add `std > 0` |
| `AU_PIBAR` | **yes** | `build_dbase.m:269-274` | add `std > 0` |
| `AU_G_GAP` | **no** | `belief_core_dbase(dbase, pprod)` builds it: cumulated `dln(AU_G) − g_g/100`, demeaned to SS 0 | ✅ `belief_core_dbase.m:44-49` already asserts variation |
| `AU_I_GAP_LAG` | built in-block | `consumption.m:154-155`, pure lag | keep |
| `AU_TAU_PAYG_GAP` | built in-block | `consumption.m:147-151`, production's **LIVE** law (`rho_tau_PAYG` + `alpha_tau*ygap`) on the twin's `AU_Y_GAP` data, zero innovations | keep; already the right choice — the BELIEF AR from zero with zero shocks is **identically zero** and would mint a loading of exactly zero |
| `AU_YH_RATIO` | built in-block | `consumption.m:135-139` — ⛔ **MUST BE UPDATED to the new law** | see below |

### 5.1 The one construction that must change

`consumption.m:134-139` currently runs the OLD law. It must run the law the `.mod` now carries,
or the history and the equation disagree:

```matlab
ygap = dbase.AU_Y_GAP.data; ugap = dbase.AU_U_GAP.data; qmg = dbase.AU_QM_GAP.data;
yh   = nan(size(ygap));
okg  = find(isfinite(ygap) & isfinite(ugap) & isfinite(qmg));
yh(okg(1)) = 0;
for t = okg(1)+1:okg(end)
    yh(t) = port.rho_yh_aux*yh(t-1) ...
          + port.a_yh_y*(port.w_qn_m*qmg(t-1) + port.w_qn_nm_ag*ygap(t-1)) ...
          + port.a_yh_u*(ugap(t-1)/100);
end
dbase.AU_YH_RATIO     = dseries(yh, dbase.dates(1), 'AU_YH_RATIO');
dbase.res_AU_YH_RATIO = dseries(zeros(size(yh)), dbase.dates(1), 'res_AU_YH_RATIO');
d = dbase.AU_YH_RATIO.data; d = d(isfinite(d));
assert(~isempty(d) && std(d) > 0, 'AU_YH_RATIO has no variation — it would mint a loading of exactly zero');
```

### 5.2 The core call

Add, immediately after `pprod` is defined in `consumption.m` (the dwelling placement,
`dwelling.m.ported:30-38`):
```matlab
bc_ok = abs(pval('bc_a1_i') - pprod('a1_i')) < 1e-12 ...
     && abs(pval('bc_beta_u_belief') - pprod('beta_u_belief')) < 1e-12 ...
     && abs(pval('bc_lambda_q') - pprod('lambda_q')) < 1e-12 ...
     && abs(pval('bc_kappa_pi_belief') - pprod('kappa_pi_belief')) < 1e-12 ...
     && abs(pval('bc_okun_map') - pprod('okun_coeff')*(pprod('w_okun_m')+pprod('w_okun_nm')+pprod('w_okun_nmk'))*100) < 1e-12;
assert(bc_ok, 'belief core: a generated coefficient does not match the compiled production model — regenerate with make_belief_core.py');
dbase = belief_core_dbase(dbase, pprod);
```
⚠ `belief_core_dbase` must run **before** the `dynare('consumption', ...)` call at
`consumption.m:163`, and before `AU_YH_RATIO` is built (it needs `AU_QM_GAP`, which is already
on `dbase.mat`).

---

## §6 `pe_eval_names.m` CONSEQUENCES

The rule `[stated: workflow §4 item 6]`: **DEFINITIONAL series ONLY**. An AR state must NOT be
listed even though it must be observed. The file's own docstring adds the operative trigger:
"when a block gains or loses a `pac_target_info` component, extend THIS list"
`[stated: pe_eval_names.m:11-13]`.

Block `c` **loses two components** (`pe_c_ygap` on `AU_Y_GAP`, `pe_c_ugap` on `AU_U_GAP`),
because their weights are `a_c_y = 0` and `a_c_u = 0` in production's companion (§1.1) and a  [superseded] — the SATELLITE's value, quoted DELIBERATELY because the satellite-vs-compiled divergence IS the finding (Check N's class). Production is READ-ONLY.
zero-weighted component is a Check J wired-and-weightless channel. **Exact line edit:**

```
-names = {'AU_HH_TARGET', 'pe_ocor', 'pe_i_gap', 'pe_pi_gap', 'pe_yh', 'pe_c_ygap', 'pe_c_ugap', 'pe_c_tau', 'AU_I_GAP_LAG', ...
+names = {'AU_HH_TARGET', 'pe_ocor', 'pe_i_gap', 'pe_pi_gap', 'pe_yh', 'pe_c_tau', 'AU_I_GAP_LAG', ...
```

**Nothing else changes, and here is each name adjudicated against the rule:**

| name | listed? | why |
|---|---|---|
| `pe_c_ygap`, `pe_c_ugap` | **REMOVED** | their `pac_target_info` components are gone; leaving them makes `equation.evaluate` ask the joint model for series it no longer defines — the §1.-90 `dseries::extract` death `[stated: pe_eval_names.m:9-11]` |
| `pe_ocor`, `pe_i_gap`, `pe_pi_gap`, `pe_yh`, `pe_c_tau` | **kept** | still components; each is a definitional linear combination of `h_*` literals |
| `AU_HH_TARGET` | **kept** | the composite target — definitional by construction |
| `AU_I_GAP_LAG` | **kept** | `AU_I_GAP_LAG = AU_I_GAP(-1)` — a pure lag, definitional `[stated: joint:821]` |
| `AU_QM_GAP`, `AU_YHAT_US`, `AU_DPCOM`, `AU_PIBAR`, `AU_G_GAP` | ⛔ **NOT ADDED** | every one is an **AR/behavioural** state with its own residual. They must be *observed* (§5 supplies histories) but they must not be *evaluated* — that is exactly the rule's prohibition |
| `AU_YH_RATIO`, `AU_TAU_PAYG_GAP` | ⛔ **NOT ADDED** (already correctly absent) | behavioural states with residuals |
| `AU_S_GAP_LAG` | ⛔ **NOT ADDED** | it is definitional and *would* qualify — but §4.2 excludes it from this block entirely, so it does not reach the joint. If a later block admits it, that block adds it here |

⭑ Note the dwelling template makes exactly one edit of this shape —
`'pe_ih_igap', 'pe_ih_hd'` → `'pe_ih_hat'` `[stated: pe_eval_names.m.ported diff]` — and adds
**no** core state. That is the same rule applied to a block that *gained* a component where
`c` *loses* two.

---

## §7 NUMBERED FALSIFIABLE PREDICTIONS

**Acceptance (given):** Check B's `REPRODUCED` for `c` RISES from **21.8 %**, right-signed count
does not FALL from **6**, wrong-signed count does not RISE from **0**.

**Method for P1-P4** `[inferred]`: the twin's effective loading is
`eff(S) = Σ_j w_j·h_j(S)` and `h_j` is linear in the target weights, so with the companion `F`
held at today's value the arithmetic is exact; the shared core changes `F`, so the numbers are
point predictions with a stated band, not identities. Today's inputs are read from
`dd_twin/model/consumption_joint.mod:416-491` and `au_pac.mod:987-1007,1135-1147` `[stated]`.

---

**P1 — STATES PRESENT rises 92.7 % → 95.4 %.**
Core adds `q_m_gap` 1.674 % + `yhat_us` 0.591 % + `g_gap` 0.441 % + `pibar_au` 0.019 % +
`dln_pcom` 0.002 % = **2.727 pp** (the `s_gap` pair's 0.424 pp is deliberately excluded, §4.2).
Residual missing: `yhat_dw_gap` 2.558 % + `yhat_nmk_gap` 1.589 % — **both M3, and they are the
only above-floor states left**.
*Instrument:* Check B, `STATES PRESENT` on the `h_pac_c_*` block.
*KILL:* < 93.0 %.

**P2 — ⭑ HEADLINE. REPRODUCED rises 21.8 % → at least 83.3 %, target 92.2 %.**
Exact arithmetic with `F` frozen at today's value and the §3.2(a) weights:

| state | today eff / prod h / ratio | predicted eff / ratio | verdict |
|---|---|---|---|
| `yh_ratio_hat` | +0.007633 / +0.112966 / **0.07** | **+0.088532 / 0.784** | scale → **ok** ⇒ **+61.824 pp** |
| `tau_PAYG_gap` | −0.034239 / −0.037216 / 0.92 | −0.034239 / 0.920 | ok (unchanged) |
| `i_gap` | −0.003240 / −0.002021 / 1.60 | **−0.002093 / 1.035** | ok → ok, closer |
| `pi_au_gap` | +0.000501 / +0.000629 / 0.80 | **+0.000214 / 0.340** | ⚠ **ok → scale, −0.344 pp** (honest regression, disclosed) |
| `yhat_nm` | +0.063856 / +0.016344 / 3.91 | **+0.033623 / 2.057** | scale → scale; **and ≈1.3 once the `var_yh` `q_m` split lands ⇒ +8.945 pp** |
| `u_gap` | +0.032446 / +0.000199 / **163.0** | **+0.001570 / 7.89** | scale → scale, 20× closer |

Floor (`yh` + `tau` + `i` land): **83.30 %**. Target (adds `yhat_nm`): **92.24 %**.
Ceiling (adds `q_m_gap`): **93.92 %**.
*Instrument:* Check B, `** REPRODUCED **`; ratchet line `c reproduced 21.82% -> …`.
⛔ **KILL CLAUSE:** if `REPRODUCED` lands **below 60 %**, the derivation in §0/§3.2(a) is wrong.
**STOP. Do not tune `au_c_tw_yh` toward the band** — that is tuning to a scoreboard (the P67D
ruling). Re-derive from `aux_consumption.mod:231` and report the kill as fully as a landing.

**P3 — `AU_YH_RATIO`'s effective loading lands in [0.070, 0.100], ratio [0.62, 0.89].**
The mechanism is one number: `au_c_tw_yh` moves `0.08621655875 → 1.0` (×11.6), and
component-4's own minted loading is `h4(AU_YH_RATIO) = 0.08853166091` `[stated: joint:463]`.
*Instrument:* Check B's `AU_YH_RATIO` row.
*KILL:* ratio > 2.0 (over-shoot, the dwelling failure mode) or < 0.5.

**P4 — `AU_Y_GAP`'s ratio falls 3.91 → 1.2–1.5.**
Two effects: dropping `direct_y` (0.8961 of the 0.9264 target weight) takes it to 2.06; the
`var_yh` `q_m` split cuts the `AU_Y_GAP` leg weight `0.9787 → 0.6043` (×0.6175), which scales
component-4's dominant contribution to ≈0.0194 and gives ≈1.32.
*Instrument:* Check B's `AU_Y_GAP` row.
*KILL:* ratio > 4.0 (worse than today) or **any sign flip**.

**P5 — right-signed 6 → 9; wrong-signed stays 0.**
New scored states: `q_m_gap` (+), `yhat_us` (+), `g_gap` (+) — all three reach
`AU_HH_TARGET` through `AU_YH_RATIO`/`AU_Y_GAP` with production's own positive coefficients, so
sign agreement is structural, not lucky. `pibar_au` and `dln_pcom` stay below `H_FLOOR` and are
not scored.
*Instrument:* Check B `SIGN a/b` + the ratchet's `right-signed states FELL` /
`wrong-signed states ROSE` lines.
⛔ **KILL CLAUSE:** any rise in wrong-signed **reverts the step**, as the dwelling port was
reverted by its own acceptance test `[stated: CORE_proof/README.txt]`.

**P6 — ⛔⛔ THE PREDICTION THAT COULD KILL THE STEP, AND IT IS DERIVABLE BEFORE THE RUN.**
**If `AU_S_GAP` and `AU_S_GAP_LAG` are admitted as `var_model` members of this block, both
mint EXACTLY ZERO, Check B reports two new `INERT` states, the ratchet prints
`c: wrong-signed states ROSE 0 -> 2`, and the step FAILS acceptance.**
The derivation `[stated]`: in production's companion the FX pair reaches `c_hat` **only**
through `var_pi_m` — `pi_m = rho_pm*pi_m(-1) + … + b_pm_s_belief*(s_gap(-1) − s_gap_lag(-1))`
`[aux_consumption.mod:236]` — feeding `var_pi_au_gap` via `beta_pc_m`
`[aux_consumption.mod:213]`. **The shared core does not emit `pi_m`** (its header names M4
`[stated: belief_core_decl.inc:12]`), and it *cannot*: `rho_pm` and `b_pm_s_belief` **do not
exist in the compiled model object** `[stated: model_facts.py rho_pm → "did you mean: rho_pm_e,
rho_pm_ne"; b_pm_s_belief → not found]`, and `make_belief_core.py` errors rather than defaulting
`[stated: workflow §3]`. In `belief_core_eqns.inc`, `AU_S_GAP` appears in **exactly two**
equations — its own and `AU_S_GAP_LAG`'s — and nothing reads either. **Zero path, therefore
zero loading.** Production's `h` on both is above `H_FLOOR` (0.151 % and 0.273 %), so both
would be *scored*.
⚠ **Adjudicating them `EXPECTED` in `belief_fidelity_verdicts.txt` does NOT save the ratchet.**
Check B increments `scored` and not `agree` for an `INERT(exp)` state, and the ratchet tests
`disagree = scored − agree` against the pin — so `EXPECTED` suppresses the *finding* but not the
*ratchet failure* `[stated: check_belief_fidelity.py, the `INERT(exp)` branch and the
`disagree > pdis` branch]`. That is a genuine gap in the instrument (§8 R3).
*Mitigation, and it is the §4.2 design:* **exclude the pair from this block's `eqtags`.**
*Instrument:* Check B's `AU_S_GAP` / `AU_S_GAP_LAG` rows and the ratchet line.
*KILL:* if the pair is admitted and either mints non-zero, **my derivation is wrong** — record
it, because it would mean a path exists that I could not see in the core.

**P7 — `pe_c_ygap` / `pe_c_ugap` removal breaks nothing.**
`AU_Y_GAP` stays referenced by the host's `b3_c*AU_Y_GAP` leg `[stated: consumption.mod:331]`
and by the live target; `AU_U_GAP` stays a companion member and a live variable.
*Instrument:* the block compile + `check_provenance.py` (Check V) + `find_dead_names`-class
sweep.
*KILL:* the joint fails to aggregate, or `AU_U_GAP` is reported dead.

**P8 — TOTALGAP gets WORSE. Recorded, NOT gating (R2).**
The mint target's dominant weight rises ×11.6 while the twin's live host speeds were estimated
against the old, weightless vector — §1.-136's own thesis and the workflow's §5 pre-registration.
*Instrument:* `dd_twin/parity/equivalence_report.txt` DEFECT / TOTALGAP.
*Not a kill.* Report it as prominently as the gain.

**P9 — pilot WALL 6: `AU_YH_RATIO`'s channel moves from near-threshold to clearly loaded.**
WALL 6's metric is `|w·h|·std(state)`; `w·h` on this channel rises ×11.6.
*Instrument:* `dd_twin/gates/pilot_gate_report.txt`, WALL 6.
*KILL:* WALL 6 fails on a **newly** dead channel — that would mean the component removal killed
something the block still needs.

---

## §8 RISKS AND WHAT I COULD NOT SETTLE

**R1 — ⛔⛔ THE SHARED CORE HAS THREE MISSING UNIT BRIDGES (§2.2), AND I CANNOT FIX THEM.**
`belief_core_eqns.inc` is generated by `dd_twin/aux/make_belief_core.py`; the fix belongs
there, and it changes **all five blocks**, not just `c`. Concretely: `bc_delta*AU_YHAT_US(-1)`
and `bc_psi_qm_wd_belief*AU_YHAT_US(-1)` each need `/100`; `bc_gamma_oil_belief*AU_DPCOM(-1)`
needs `×100`. The strongest evidence is that the twin's **own dbase** builds `AU_QM_GAP` with
the `/100` the core's law omits `[build_dbase.m:651]`, so history and law disagree by 100× —
and `exports.mod:153` writes the identical leg correctly. **This is a Stage-2 blocker for every
block, and it should be escalated before any block builds.**

**R2 — CHECK B IS BLIND TO TWO OF THOSE UNITS, AND THE ERRORS CANCEL IN THE PRINTED NUMBER
(§2.3).** `BRIDGE_CONST` needs `'yhat_us': ('x100', 100.0)` and `'dln_pcom': ('x0.01', 0.01)`.
Fixing the core (R1) **without** fixing Check B will make `yhat_us`'s printed ratio look 100×
worse, and vice versa. They must move together.

**R3 — CHECK B'S RATCHET COUNTS AN `EXPECTED` INERT STATE AS WRONG-SIGNED.** An `INERT(exp)`
state increments `scored` but not `agree`, so `disagree` rises and the ratchet fails even
though the finding was adjudicated. Mining survives only because its inert state was already in
the pin when it was written. This is why P6's mitigation had to be *exclusion*, not
*adjudication*. Not fixable from this block.

**R4 — I COULD NOT VERIFY THE MINTED `h` VALUES.** No MATLAB in Stage 1. P2/P3/P4's numbers hold
`F` at today's value; the core changes `F` (it adds five states and two legs to `AU_Y_GAP`,
one to `AU_PI_GAP`). Direction and rough magnitude are safe; the third significant figure is
not. All such numbers are tagged `[inferred]` above.

**R5 — THE COMPANION'S PARAMETER VALUES HAVE NO CERTIFIED SOURCE, AND THE DWELLING IDIOM IS
UNSAFE HERE.** `set_param_value(x, pprod(x))` works for dwelling because `rho_ih_aux` /
`a_ih_y` hold the same value in `au_pac.mod` and in the companion. For consumption they do not:
`pprod('a_c_y') = 1.0` against the companion's `0.0`, and `pprod('a_c_i') = −1.1456` against the
companion's `−0.011456`. The `a_c_i` case is safe — the compiled value **÷100 equals** the
companion's exactly, and the `/100` is the live equation's own visible bridge. **The `a_c_y`
case has no compiled source at all.** `aux_consumption.mod` is not in `model_object.json`, and
CLAUDE.md forbids grepping a `.mod` for values, so the belief zero must be written as a literal
with the §1.-55 citation. *Partial protection:* if someone later syncs the companion's `a_c_y`
to 1.0, production's `h_pac_c` literals are regenerated and Check B's **production side** moves,
so the divergence surfaces as a magnitude change rather than silently. **That is protection, not
a guard.** ⚠ I recommend a follow-up (out of scope here): extend `make_belief_core.py`, or a
sibling, to emit the six `aux/*.mod` companions' target-law coefficients as a generated,
hash-checked `.inc` — today the belief-form values are transcribed by hand in five block files
with nothing checking them.

**R6 — THE DWELLING RECIPE DOES NOT TRANSFER IN TWO PLACES.**
(a) *No target-law equation.* `rho_c_aux = 0` makes `c_hat` static and its `h` exactly zero, so
there is no `AU_HH_C_HAT` analogue of `AU_IH_HAT` to add. This block's "target-law port" is a
**coefficient correction inside an equation that already exists**, which is why it is one line
and worth 61.8 %.
(b) *`AU_G_GAP` cherrypick.* The dwelling template does not export it, and no twin block defines
it, so on the dwelling recipe the fiscal belief channel would resolve exogenous-from-dbase —
the exact trap the workflow's item 4 names. §4.1 exports it from `c` **conditionally**, and the
condition is a cross-block one I cannot settle alone: **exactly one** Stage-2 block may export
it, and Stage 2 runs `ib_m → n_nm → c → …`, so `ib_m`'s and `n_nm`'s specs must be read before
`c` builds. **Escalate to the orchestrator.**

**R7 — `w_qn_c_sum = 0.9787` IS ALREADY WRONG BY THE AGRICULTURE SHARE.** Production's companion
combo sums to exactly 1.0000 (`0.1180 + 0.6043 + 0.1849 + 0.0928`); the twin's four compiled
weights sum to 0.9787 because `w_qn_ag = 0.0213` was carved out of `w_qn_nm`
`[stated: au_pac.mod:1607]`. §4.4 fixes it for `var_yh`. **Every other twin block that builds a
VA-weighted combo from `pprod('w_qn_nm')` has the same latent 2.1 % gap** — I did not audit them.

**R8 — I DID NOT SETTLE WHETHER THE LIVE TARGET'S `pv` RENDERING IS RIGHT.** Production's live
`pv_yh` in REGIME=0 is a frozen literal loading fifteen `b_*` states, with **0.153374953520** on
`yh_ratio_hat(-1)` `[stated: au_pac.mod:2753]`; the twin renders it as `a_c_yh*wpv(iYH) =
0.0862` from its own companion. Those differ by 1.78×. §3.2(a) deliberately **freezes the live
target byte-for-byte** so this step is a single-variable experiment on the belief side; whether
the live `pv` weight should instead be ported from the `:2753` literal is a **separate,
scorable question** and belongs in its own step.

**R9 — LINE-NUMBER DRIFT IN THE BRIEF.** The brief cites `aux_consumption.mod:277` for `var_c`;
the equation is at `:230-231` in the working tree, and `:277` is inside `shocks;`
`[stated]`. Anyone re-deriving from the brief's citation will read the wrong thing.
