# PORT SPEC — `n_nm` (employment): production's `var_n` target law into the twin

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 70cbc41a (WORKING TREE DIRTY) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-26 -->

STAGE 1 of `research/model_build/dd_twin_port/WORKFLOW_dd_twin_BELIEF_CORE_FANOUT.md` §4. Read-only session: no MATLAB was
run, no file outside this one was written, `dynare/` was never touched. Every claim is marked
`[stated]` (read in a file, cited `file:line`), `[inferred]`, or `[assumed-absent]`.

**Block weight (workflow §1(c)): 84.7 % of `h_pac_n_nm`'s weight is block-specific —
`dln_pop_bar` 54.7 %, `n_hat` 30.0 %.** Baseline to beat, from
`dd_twin/aux/belief_fidelity_pin.txt:9` `[stated]`: **`n_nm | 14.9215089206 | 1 | 1`**
(REPRODUCED 14.92 %, right-signed 1, wrong-signed 0).

---

## §0 THE ONE THING THAT DECIDES THIS BLOCK — the §1.-99 kill is already structurally closed

This exact port — `a_n_pop = 1` on a population-growth state — **was executed on 2026-08-22 and
KILLED at K7** (`research/model_build/dd_twin_port/dd_twin_nnm_port_2026-08-22/FINDINGS.md`, register §1.-99) `[stated]`.
The chain was measured, not inferred:

> the port halved the employment host's EC speed (`au_ecm_pac_n` **0.0717 → 0.0305**), so the
> PESTAR fixed-point contraction modulus `(1−ec)·β` went **0.9097 → 0.9501**, and the terminal
> condition stopped solving to its correctness wall (`relres` 1.262e-07 against a 1e-10 wall).
> `FINDINGS.md` §3 `[stated]`

**Two things have changed since, and both of them cut the kill's causal chain:**

1. **⭑⭑⭑ `au_ecm_pac_n` IS NO LONGER ESTIMATED.** `dd_twin/blocks/employment.m:56-60` (rule P60,
   landed after the kill) sets `au_ecm_pac_n = pprod('b0_n') = 0.5034` **after** `pac.estimate.nls`
   and re-mints `[stated]`. So the contraction modulus is **fixed at `(1−0.5034)·0.98 = 0.4867`**
   whatever NLS does with the new companion. The 0.9501 that killed the port **cannot be reached**,
   because the number that produced it is now an imposed constant. `[inferred]` — the arithmetic is
   `[stated]`; that PF then passes is a prediction, P6 below.
2. **⭑⭑⭑ THE KILLED ATTEMPT'S 0.9863 WAS AN ARTEFACT OF ESTIMATING THE WRONG OBJECT.** It declared
   `AU_DPOP = diff(AU_POP_L)` — **actual, NOT-demeaned** population growth — and then **estimated**
   its perceived AR (`killed_attempt/employment.m:38-41`, `killed_attempt/supply.mod:178-180`)
   `[stated]`. A near-constant positive series regressed on its own lag returns ρ→1; it returned
   **0.9863**. Production's object is **demeaned** and its compiled persistence is
   **`rho_pop = 0.5579`** (`dynare/au_pac.mod:4073`, *"AR(1) of demeaned dln(WAP/ERP)"*)
   `[stated]`, comfortably below the measured kind-`ll` ceiling bracket **0.9775 works / 0.9863
   does not** (§1.-99) `[stated]`.

**⚠ This is NOT option C of `FINDINGS.md` §6** ("damp `au_n_dpop_ar_L1` to fit the slot — NOT
recommended and close to prohibited"). Option C proposed overriding a *significant estimate* with a
convenient number. This spec **estimates nothing**: it ports production's compiled `rho_pop`, which
is what ruling §1.-136 mandates for every coefficient in this programme. The prohibition was against
tuning; porting is the opposite instruction.

---

## §1 THE TARGET LAW VERBATIM, WITH COMPILED VALUES

### 1.1 `var_n` — the BELIEF form, which the mint must see

`dynare/aux/aux_employment_nm.mod:199-200` `[stated]`:

```
    [name = 'var_n']
    n_hat = rho_n_aux*n_hat(-1) + a_n_y*yhat_nm(-1) + a_n_i*i_gap(-1) + a_n_pi*pi_au_gap(-1)
          + a_n_u*u_gap(-1) + a_n_pop*dln_pop_bar(-1) + eps_var_n;
```

Compiled values (`python3 dynare/aux/model_facts.py <name>`, model-sha1 above) `[stated]`:

| parameter | compiled value | assigned | status |
|---|---|---|---|
| `rho_n_aux` | **0.743** | `au_pac.mod:3966` | PORT |
| `a_n_y` | **0.257** | `au_pac.mod:3967` (`// (1-rho_n_aux)*1.0 — unit output elasticity`) | PORT |
| `a_n_pop` | **1** | `au_pac.mod:1028` | PORT |
| `a_n_i` | **0** | `au_pac.mod:3968` | ⛔ **DEAD — DO NOT WRITE** |
| `a_n_pi` | **0** | `au_pac.mod:3969` | ⛔ **DEAD — DO NOT WRITE** |
| `a_n_u` | **0** | `au_pac.mod:3970` (`// tautological w/ u_gap=-ln_n`) | ⛔ **DEAD — DO NOT WRITE** |

`rho_n_aux + a_n_y = 0.743 + 0.257 = 1` **exactly** — a partial adjustment with unit long-run
weight on the gap, the same shape `dwelling.m.ported:44-45` asserts for `var_ih` `[stated]`. **The
implementer must carry the identical assertion** (see §8, edit E4).

⛔ **The three dead legs must not be written.** Writing a term multiplied by a compiled zero is
decoration, it is what `dwelling.mod.ported:225-226` explicitly refuses, and `employment.m:28`
already asserts they are zero `[stated]`.

### 1.2 `var_dln_pop_bar` — production defines it in TWO places, and they are IDENTICAL

| where | text | line |
|---|---|---|
| COMPANION | `dln_pop_bar = rho_pop*dln_pop_bar(-1) + eps_pop_bar;` | `aux_employment_nm.mod:196-197` |
| LIVE | `dln_pop_bar = rho_pop * dln_pop_bar(-1) + eps_pop_bar;` | `au_pac.mod:3332-3333` |

Both `[stated]`. Same parameter, same shock, same shape. **`rho_pop = 0.5579`**
(`au_pac.mod:4073`) `[stated]`. `dln_pop_bar` is **exogenous-driven in production's live model too**
— it is not an identity on measured population anywhere in `au_pac.mod` `[stated]`; every other live
reference (`:2186`, `:2419`, `:2491`, `:2533`, `:2711`, …) *consumes* it. `au_pac.mod:1793` records
*"`dln_pop_bar` is exogenous, so this is monetary-IRF-neutral"* `[stated]`.

The companion file's own header (`aux_employment_nm.mod:76-91`) records the 2026-08-18 sync of
`rho_pop` 0.95 → 0.5579 and that it moved **exactly one** minted coefficient:
`h_pac_n_nm_var_dln_pop_bar_lag_1  0.694422 → 0.588090` `[stated]`. That is a direct confirmation
that **this loading is a function of `rho_pop` and nothing else in the data** — which is why porting
`rho_pop` (rather than estimating it) is what buys the coefficient.

### 1.3 PRODUCTION'S FROZEN LITERALS — the target this port is scored against

`dynare/au_pac.mod:1094-1112, 1137, 1143, 1149` `[stated]`. Σ|h| = **1.0746212762254006**.

| production state | `h` | share of Σ\|h\| | Check B verdict after the port |
|---|---|---|---|
| `dln_pop_bar` | **+0.5880899920** | **54.7253 %** | ⭑ the port's headline |
| `n_hat` | **+0.3224578974** | **30.0067 %** | ⭑ the target state itself |
| `yhat_nm` | +0.1603497096 | 14.9215 % | already present (ratio 1.08) |
| `g_gap` | +0.0020988860 | 0.1953 % | present-but-UNMAPPED (see §7) |
| `u_gap` | −0.0006541496 | 0.0609 % | ⚠ **the kill risk** (§7, P4) |
| `pi_au_gap` | +0.0003172881 | 0.0295 % | core supplies |
| `i_gap` | −0.0002835219 | 0.0264 % | core supplies |
| `yhat_us` | +0.0002163141 | 0.0201 % | present-but-UNMAPPED |
| `yhat_nmk_gap`,`s_gap_lag`,`s_gap`,`yhat_dw_gap`,`q_m_gap`,`pi_m`,`pibar_au`,`dln_pcom`,`piQ` | \|h\| < 1e-4 | 0.0143 % total | below Check B's `H_FLOOR` |
| `i_gap_lag`, `ibar`, `pi_us_gap`, `pibar_us` | exactly 0 | 0 | not scored |

**Only 8 states clear `H_FLOOR = 1e-4`** (`check_belief_fidelity.py:81`) `[stated]`.

### 1.4 LEGS THAT READ OBJECTS THE TWIN DOES NOT CARRY — and who owns each

`var_n` has **none**. Every live leg of the *belief* form reads an object the twin has or is about
to have:

| leg | object | twin status | owner |
|---|---|---|---|
| `a_n_y*yhat_nm(-1)` | non-mining market gap | ⚠ **SUBSTITUTED** by `AU_Y_GAP` (aggregate) — the shared core's own declared substitution, `belief_core_decl.inc:19-21` `[stated]` | **M3** replaces it |
| `a_n_pop*dln_pop_bar(-1)` | trend population growth | history from `diff(AU_POP_L)`, demeaned (§5) | inherited disclosure, `build_dbase.m:403-405` |
| `a_n_i / a_n_pi / a_n_u` | — | DEAD at 0 | nobody |

The **live-only** leg `a_n_rw = -0.0159` on `ln_rw_level/100` (`au_pac.mod:2199`, `:1231`) is **M4**
(labour/nominal: the twin's real wage is entangled with employment itself — `AU_W`'s host reads
`diff(log(AU_YER/AU_N))`, `employment.mod:39-40` `[stated]`). It is **not part of this port**, and
§3 explains why that fact removes the need for a Zimic rename *today* and creates one at M4.

Core states this block's companion gains that are NOT emitted, each already owning a milestone in
`belief_core_decl.inc:11-18` `[stated]`: `piQ` (DATA), `pi_m` (M4), `yhat_nmk_gap` / `yhat_dw_gap`
(M3), `ibar` / `pibar_us` / `pi_us_gap` (weightless by decision). Their combined `h_pac_n_nm` weight
is **0.0065 %** — immaterial for this block specifically.

---

## §2 THE UNIT BRIDGE FOR EVERY TERM, DERIVED

The twin runs two unit classes (CLAUDE.md, Conventions): **PERCENT** (`AU_I_GAP`, `AU_PI_GAP`,
`AU_U_GAP`, `AU_PIBAR`) and **FRACTION** (log-deviation, `0.01 = 1pp`: `AU_Y_GAP`, `AU_S_GAP`,
`AU_QM_GAP`). Every cross-class coupling needs a **visible** `/100` or `*100`.

### Term 1 — `rho_n_aux * AU_N_HAT(-1)` = `0.743 * AU_N_HAT(-1)`
`n_hat` is a log employment gap ⇒ FRACTION. `AU_N_HAT` is its twin copy ⇒ FRACTION. An own-lag
coefficient is dimensionless and cannot need a bridge in any case. **BRIDGE: NONE. Coefficient
`au_n_hat_rho = rho_n_aux = 0.743` verbatim.**

### Term 2 — `au_n_hat_y * AU_Y_GAP(-1)`. ⚠ THE COEFFICIENT CHANGES; DERIVE IT, DON'T COPY IT
Production's **belief** form loads `a_n_y * yhat_nm(-1)` — the raw non-mining gap, FRACTION
(`aux_employment_nm.mod:200`) `[stated]`. The twin's `AU_Y_GAP = log(AU_YER) − AU_YSTAR_L`,
FRACTION (`dd_twin/data/build_dbase.m:489`, *"FRACTION class (0.01 = 1pp)"*) `[stated]`. Both
FRACTION ⇒ **BRIDGE: NONE.**

**But the COEFFICIENT is `0.257`, not the `0.4408` the block carries today**, and this is the one
non-obvious arithmetic decision in the spec:

- `employment.mod:115-121` sets `a_n_y_w = a_n_y / w_qn_nm = 0.257/0.583 = 0.4408`, justified from
  the **LIVE** form `au_pac.mod:2199`, which writes `(yhat_nm_dem(-1)/w_qn_nm)*a_n_y` `[stated]`.
  That `1/w_qn_nm` converts **`yhat_nm_dem` (a VA-weighted *contribution*) into `yhat_nm` (the
  gap)**. It is a bridge *between two production objects*, not a bridge into the twin.
- The **mint sees the belief form**, which already writes `a_n_y * yhat_nm` with the conversion
  done. The twin's substitution is `b_yhat_nm → AU_Y_GAP` **one-for-one**, declared in
  `belief_core_decl.inc:19-21` and applied that way in every core equation
  (`belief_core_eqns.inc`: `bc_kappa_pi_belief*AU_Y_GAP(-1)`, `bc_okun_map*AU_Y_GAP`) `[stated]`.
- Applying **both** — dividing by `w_qn_nm` *and* substituting `AU_Y_GAP` for `yhat_nm` — is a
  double bridge worth **1/0.583 = 1.715×**.

⭑ **Measured consequence (§7's arithmetic, run here):** at `0.257` the minted `AU_Y_GAP` loading
lands at ratio **1.02**; at `0.4408` it lands at **1.75** — inside Check B's `(0.5, 2.0)` band but
against its edge — and it drags `g_gap`/`i_gap`/`yhat_us` from "ok" to **"scale"**.
**⇒ `au_n_hat_y = a_n_y = 0.257`, read from `model_object.json`, NOT `a_n_y/w_qn_nm`.**

⚠ **DISCLOSE, do not hide:** this is a *change of convention*, not a correction of an error. The
0.4408 was right for a twin object standing in for `yhat_nm_dem`; `AU_Y_GAP` under the shared core
stands in for `yhat_nm`. The block report must say so with both numbers.

### Term 3 — `au_n_hat_pop * AU_DPOP_BAR(-1)`. ⚠⚠ DERIVED THREE TIMES, AS INSTRUCTED

**Derivation A — from the target's own arithmetic.** `n_hat` is FRACTION. `a_n_pop = 1`. If
`dln_pop_bar` were PERCENT, a +1 pp/q swing in population growth would move the employment target by
**1.0 in FRACTION = +100 %**. Absurd ⇒ `dln_pop_bar` is **FRACTION** (a log growth rate). `[inferred]`

**Derivation B — from production's own declaration.** `au_pac.mod:4215`:
`var eps_pop_bar; stderr 0.0005;    // population trend growth -> fraction` `[stated]`. 0.0005 = 0.05
pp/q, a sane innovation for a fraction-class quarterly growth rate; as a percent it would be
0.0005 pp/q, which is not a shock. ⇒ **FRACTION.** Independent of A.

**Derivation C — from a leg the twin has ALREADY SHIPPED AND GATED.** Production's dwelling host
loads `+kappa_ih_pop*dln_pop_bar` into `diff(ln_ih_level)` (`au_pac.mod:2186`) `[stated]`. The twin
writes `+ au_ih_pop*diff(AU_POP_L)` with `au_ih_pop = kappa_ih_pop = 1.0` and **no bridge**
(`dd_twin/blocks/dwelling.mod:122, 220`; `dwelling.m:86`) `[stated]`, and that block passes the
pilot gate today. ⇒ `diff(AU_POP_L)` is **already established in this repo as the same unit class as
`dln_pop_bar`**, at coefficient 1, with no bridge.

**Three derivations agree. BRIDGE: NONE. `au_n_hat_pop = a_n_pop = 1` exactly.**

⛔ **THE 100× TRAP, NAMED SO IT CANNOT HAPPEN:** do **not** add a `*100` to this term, and do **not**
add `'dln_pop_bar'` to `check_belief_fidelity.py`'s `BRIDGE_CONST`. A `×100` here would push the
Check B ratio from ≈1.0 to ≈100 → verdict `scale` → **REPRODUCED loses 54.7 percentage points**
while every wall stays green. This is the `rKB_hat` class of error (§1.-163, a 40× miss) with a
larger multiplier.

### Term 4 — the DEAD legs (written for the record; they are NOT to be coded)
Had `a_n_i` / `a_n_pi` been alive they **would** need `/100`: `AU_I_GAP` and `AU_PI_GAP` are PERCENT
and `n_hat` is FRACTION. ⚠ **A READ-ONLY FINDING ABOUT PRODUCTION, recorded not acted on:**
production's *live* `n_hat` writes `i_gap(-1)*a_n_i` with **no `/100`** (`au_pac.mod:2199`), while
its *sibling* live `ih_hat` writes `(i_gap(-1)/100)*a_ih_i` (`au_pac.mod:2192`) `[stated]`. The two
live targets disagree on the bridge, and the disagreement is invisible only because `a_n_i = 0`.
**The twin must not copy `:2199`'s shape.** Not this port's business; recorded in §9.

### Term 5 — the shared core
No new bridge. The core already carries them, each derived in its generated comment:
`bc_okun_map = -11.43 = okun_coeff*(w_okun_m+w_okun_nm+w_okun_nmk)*100` is the **visible** ×100 for
`AU_U_GAP` PERCENT against `AU_Y_GAP` FRACTION, and `bc_beta_u_belief = 0.048` is production's
`beta_u_belief/100` absorbed into `AU_U_GAP`'s percent units (`belief_core_vals.inc:63-65`,
`belief_core_eqns.inc:24-27`) `[stated]`.

### Term 6 — Check B's own bridge table for this block
Only `BRIDGE_CONST['u_gap'] = ('x100', 100.0)` applies (`check_belief_fidelity.py:78`) `[stated]`.
**No other state in `h_pac_n_nm` needs one.** `rKB_hat` does not appear in this block.

---

## §3 THE BELIEF-VS-LIVE SPLIT — and the finding is that **NO NEW ZIMIC RENAME IS NEEDED**

Production insulates the belief VAR (`au_pac.mod:2072`). The mint must see the belief form, the joint
model must run the live form, and confusing the two cost two reversals (§1.-173) and, at P49, a
consumption path exploding to **+3.35 % @Q60** (`consumption.mod:290-298`) `[stated]`. So the split
is checked object by object, from **both** files, and the conclusion is proved rather than assumed.

### 3.1 `AU_DPOP_BAR` — belief and live are IDENTICAL. **No rename.**
| form | text | cite |
|---|---|---|
| belief | `dln_pop_bar = rho_pop*dln_pop_bar(-1) + eps_pop_bar;` | `aux_employment_nm.mod:196-197` |
| live | `dln_pop_bar = rho_pop * dln_pop_bar(-1) + eps_pop_bar;` | `au_pac.mod:3332-3333` |

Both `[stated]`; same `rho_pop`, same driver, character-for-character the same law modulo
whitespace. **Adding a rename here would be caution against a fact, which the brief forbids.**

⭑ **This also settles the killed attempt's design question.** `killed_attempt/supply.mod:178-180`
made the realized law an **identity on measured population**
(`AU_DPOP = diff(AU_POP_L) + res_AU_DPOP`) `[stated]` — a *third* object, present in neither
production form, which is why it needed a new WALL 13 and why belief and live then diverged. **This
port does not do that.** `AU_DPOP_BAR` carries production's exogenous AR(1) in **both** roles, so
there is one law, one object, and no identity wall to invent. (Consequence: WALL 13 is **not**
part of this port. Do not re-add it.)

### 3.2 `AU_N_HAT` — the two forms differ by ONE leg, and that leg is not ported. **No rename today.**
| form | text | cite |
|---|---|---|
| belief | `n_hat = rho_n_aux*n_hat(-1) + a_n_y*yhat_nm(-1) + … + a_n_pop*dln_pop_bar(-1) + eps_var_n` | `aux_employment_nm.mod:200` |
| live | `n_hat = rho_n_aux*n_hat(-1) + (yhat_nm_dem(-1)/w_qn_nm)*a_n_y + … + dln_pop_bar(-1)*a_n_pop + (ln_rw_level(-1)/100)*a_n_rw + eps_var_n` | `au_pac.mod:2199` |

Both `[stated]`. Two differences, and only one is real:
- `yhat_nm` vs `yhat_nm_dem/w_qn_nm` — **the same object written two ways**; the twin substitutes
  `AU_Y_GAP` for it once (§2, Term 2). Not a split. `[inferred]`
- `+ (ln_rw_level(-1)/100)*a_n_rw`, `a_n_rw = -0.0159` — **live only**. The twin does **not** port
  it (standing disclosure, `employment.mod:37-40`, `employment.m:153-158`) `[stated]`.

⇒ With `a_n_rw` unported, the twin's belief `AU_N_HAT` and the twin's live `AU_N_HAT` are the **same
equation**. **NO RENAME.** ⚠ **AND A TRIPWIRE, which the implementer must write into the `.mod`
beside the equation:** the moment `a_n_rw` is ported (M4, when the twin's real wage stops being
entangled with employment), belief and live diverge and this equation **must** gain the
`[name='AU_N_HAT_LIVE', rename='AU_N_HAT_tmp->AU_N_HAT']` pair. Recording it now is cheaper than
rediscovering it as a +3.35 % explosion.

### 3.3 `AU_N_TARGET` — belief == live. **No rename** (this is where `dwelling` does NOT transfer).
`dwelling.mod.ported:245-252` needed `AU_IH_TARGET_LIVE` because production's live `ih_hat` carries
`a_ih_uc`/`a_ih_hd` legs its companion lacks `[stated]`. Employment has no analogue: the twin's
target is `AU_N_TARGET = AU_N_O + au_n_hat_w*AU_N_HAT` in both roles. **Keep `AU_N_TARGET` in the
cherrypick list as it stands** (`employment.m:176`), do **not** mint an `AU_N_TARGET_LIVE`.

### 3.4 The rename that ALREADY exists and is untouched
`[name='AU_EMP_TARGET', rename='AU_N_tmp->AU_N_O']` (`employment.mod:230-231`) `[stated]` splits the
**O-target**: the perceived law is the AR(1) at `:162-163`, the realized law is the
`au_emp_scale*AU_NSTAR_L(-1)` regression, and the cherrypick list carries `AU_EMP_TARGET` (live), not
`AU_N_O` (belief). ⛔ **Leave this exactly as it is.** It is the same idiom for a different object.

---

## §4 THE CHERRYPICK DECISION, STATE BY STATE

The rule (workflow §4.4): *a state whose companion law is its ONLY law MUST be cherrypicked, or
`aggregate()` silently resolves it exogenous-from-dbase and the channel is dead while every wall
stays green.* A state that also has a LIVE law elsewhere must NOT be cherrypicked.

| state | does a LIVE law exist elsewhere in the twin? | decision |
|---|---|---|
| **`AU_N_HAT`** | **No** — new state, nothing else defines it | ⛔ **CHERRYPICK** |
| **`AU_DPOP_BAR`** | **No** — `AU_POP_L` is a `varexo` level (`supply.mod:91`, `dwelling.mod:75`) `[stated]`; nothing produces a de-meaned trend-growth state | ⛔ **CHERRYPICK** |
| `AU_Y_GAP` | **Yes** — `supply.mod:90` declares it endogenous with the structural gap identity `[stated]` | **DO NOT cherrypick** |
| `AU_I_GAP`,`AU_I_GAP_LAG`,`AU_PI_GAP`,`AU_U_GAP`,`AU_QM_GAP`,`AU_S_GAP`,`AU_S_GAP_LAG`,`AU_G_GAP`,`AU_YHAT_US`,`AU_DPCOM`,`AU_PIBAR` | **Yes** — all shared-core states, live laws in the policy/supply/FX blocks; `belief_core_eqns.inc:6-9` states **"NONE of these equations may be cherrypicked"** `[stated]` | **DO NOT cherrypick** |
| `AU_N_O` | belief AR(1) here, live `AU_EMP_TARGET` | unchanged: cherrypick `AU_EMP_TARGET`, not `AU_N_O` |

**Exact edit — `dd_twin/blocks/employment.m:175-176`:**

```matlab
cherrypick('employment', fullfile('..', 'simulation', 'estimation', 'employment'), ...
    {'AU_EMP_PAC', 'AU_EMP_TARGET', 'AU_N_TARGET', 'AU_DLN_N1', 'AU_DLN_N2', ...
     'AU_N_HAT', 'AU_DPOP_BAR'}, false);   % AU_N_HAT and AU_DPOP_BAR because each companion law is its ONLY law (the AU_YH_RATIO / AU_IH_HAT case); AU_N_TARGET stays the belief form because belief == live here (spec §3.3) — unlike dwelling, there is NO _LIVE twin to add
```

⚠ **A named hazard from §1.-99 that applies to this edit:** `FINDINGS.md` §2 records that omitting a
law from a cherrypick list *"does not fail loudly"* — it surfaced only as a missing residual in an
identity wall `[stated]`. There is no such wall here (§3.1), so **the only guard on this list is
Check B itself**: if `AU_DPOP_BAR` is left out, `aggregate()` resolves it exogenous-from-dbase, the
minted `h` is still 0.588 (the mint reads parameters, not the joint model) and **Check B will read
GREEN while the joint model's channel is dead**. ⇒ **the implementer must add the post-aggregate
assertion in §8 edit E7.** This is the one place in this spec where a green Check B would not be
proof.

---

## §5 DBASE HISTORY

Dynare's PAC NLS reads a series for **every** `var_model` member; a member with no history kills the
block with a bare `dseries::subsref: Unknown public method` (`belief_core_dbase.m:5-9`) `[stated]`.
The shared core's own members are handled by `belief_core_dbase(dbase, pprod)` — call it, as
`dwelling.m.ported:40` does. This block adds **two** members of its own.

### 5.1 `AU_DPOP_BAR` — needs a history. Construction:

```matlab
% AU_DPOP_BAR — production's dln_pop_bar (au_pac.mod:3333 == aux_employment_nm.mod:197).
% ⚠ DEMEANED, because production's rho_pop is "AR(1) of DEMEANED dln(WAP/ERP)" (au_pac.mod:4073)
% and its state has SS = 0 (au_pac.mod:3843 sets dln_pop_bar = 0 in steady state). A
% NON-demeaned series is what the §1.-99 attempt regressed, and it returned rho = 0.9863.
dp   = [NaN; diff(dbase.AU_POP_L.data)];        % AU_POP_L is ALREADY a log level (build_dbase.m:415)
dp   = dp - mean(dp(isfinite(dp)));             % SS = 0, as production's is
dbase.AU_DPOP_BAR = dseries(dp, dbase.dates(1), 'AU_DPOP_BAR');
```

⛔ **NOTE WHAT IS AND IS NOT AT STAKE HERE, because it is the difference between this port and the
killed one.** The companion's coefficients are **literals** (`au_n_hat_rho`, `au_n_hat_pop`,
`rho_pop`, all `set_param_value`d from `model_object.json`), and `pac.update.expectation` mints `h`
from the **companion matrix, not from data**. So this series does **not** determine the law and does
**not** determine `h`. It is needed for `pac.estimate.nls`'s auxiliary-series pass and for the joint
model's `calibrateresiduals`/inversion. **The §1.-99 failure mode — the history's own persistence
*becoming* the law — is structurally impossible here.** `[inferred]` from
`dwelling.mod.ported`/`dwelling.m.ported`, where every core coefficient is a literal and only
`au_ih_o_drift`/`au_hd_gap_ar_L1` are estimated `[stated]`.

⚠ **THE DEGENERACY WARNING THE BRIEF ASKED FOR, AND IT IS REAL BUT NOT FATAL.** A population trend
is nearly constant by nature; **de-meaning removes the level but not the risk**. My expectation is
`std(AU_DPOP_BAR) ∈ [2e-4, 1.5e-3]` (i.e. 0.02–0.15 pp/q) `[inferred]` — non-degenerate, because
`AU_POP_L` is built from the labour survey (`100*LF/LFPR`, `build_dbase.m:412-415`) `[stated]` over
a sample containing both the COVID border closure and the 2022-24 migration surge, which
`au_pac.mod:2533` and register §1.-53 both identify as a live AU shock class `[stated]`.
**Mandatory assert, and it is a KILL not a warning:**

```matlab
assert(std(dbase.AU_DPOP_BAR.data(isfinite(dbase.AU_DPOP_BAR.data))) > 1e-5, ...
   'AU_DPOP_BAR is near-degenerate — it would mint a weightless channel (Check J class)');
```

⚠ **Disclosure, INHERITED not new:** production's object is a **trend** growth; `diff(AU_POP_L)` is
**actual** growth. The twin already carries and discloses exactly this substitution for the dwelling
host (`dwelling.mod:213`: *"production's is dln_pop_bar; the twin's AU_POP_L growth is actual —
disclosed"*) and in the bridge itself (`build_dbase.m:403-405`: *"Production's is pop_bar, a TREND
population; this is measured population, which the labour survey already delivers smooth, and ONLY
ITS GROWTH enters"*) `[stated]`. **This is not a `DATA:` blocker** — the series exists and the
substitution is on record; it must be restated in the block report, not silently reused.

### 5.2 `AU_N_HAT` — needs a history. Run its OWN LAW on observed forcing (the `AU_IH_HAT` idiom):

```matlab
% AU_N_HAT — production's var_n. A CONSTRUCTED companion state, so PAC's NLS needs a history:
% run its own ported law on observed forcing. A zero series would mint a loading of exactly zero.
rho_nh = pprod('rho_n_aux'); a_nhy = pprod('a_n_y'); a_nhp = pprod('a_n_pop');
fy = dbase.AU_Y_GAP.data;  fp = dbase.AU_DPOP_BAR.data;
nh = nan(size(fy));
i0 = find(isfinite(fy) & isfinite(fp), 1);
nh(1:i0) = 0;
for t = i0+1:numel(fy)
    if isfinite(fy(t-1)) && isfinite(fp(t-1))
        nh(t) = rho_nh*nh(t-1) + a_nhy*fy(t-1) + a_nhp*fp(t-1);
    else
        nh(t) = nh(t-1);
    end
end
dbase.AU_N_HAT = dseries(nh, dbase.dates(1), 'AU_N_HAT');
assert(std(dbase.AU_N_HAT.data(isfinite(dbase.AU_N_HAT.data))) > 0, 'AU_N_HAT has no variation');
```

⚠ Two departures from `dwelling.m.ported:52-64`, both deliberate: the seed is **0** rather than the
first forcing value (`AU_N_HAT` is a zero-mean gap driven by two zero-mean forcings, so seeding at a
forcing level injects a spurious initial condition), and the finiteness test covers **both**
forcings. `[inferred]`

### 5.3 Ordering
`AU_DPOP_BAR` **before** `AU_N_HAT` (the second reads the first), and both **before**
`pac.initialize`. `belief_core_dbase` may be called at any point before them.

---

## §6 `pe_eval_names.m` CONSEQUENCES

The rule: **definitional series ONLY** — the `pe_*` component auxiliaries, the composite TARGET
variables, and lag/expectation helpers; **an AR state must NOT be listed** even though it must be
observed (`pe_eval_names.m:1-15`) `[stated]`. The list is order-sensitive (targets after their
components) `[stated]`.

**Exact edit — `dd_twin/pe_eval_names.m:21`:**

```
-         'pe_n_o', 'pe_n_ygap', 'AU_N_TARGET', 'pe_pq_ygap', ...
+         'pe_n_o', 'pe_n_hat', 'AU_N_TARGET', 'pe_pq_ygap', ...
```

| name | in/out | justification against the rule |
|---|---|---|
| `pe_n_ygap` | **OUT** | its component (`AU_Y_GAP`, `employment.mod:153-156`) is deleted — `AU_Y_GAP` stops decomposing the target and becomes a pure companion member. A stale name here is exactly the `dseries::extract: Variable pe_pi_gap is not a member of o!` failure that killed §1.-90 `[stated]` |
| `pe_n_hat` | **IN** | the new `auxname` of the single `kind ll` component — a **definitional** `pe_*` auxiliary, the same slot `pe_ih_hat` took in `pe_eval_names.m.ported:19` `[stated]` |
| `pe_n_o` | stays | unchanged `dd` component |
| `AU_N_TARGET` | stays | composite target variable; must come **after** its components — it already does |
| ⛔ `AU_N_HAT` | **NOT LISTED** | an **AR state**, not a definitional series. It gets a dbase history (§5.2), which is a different mechanism. Precedent: `AU_IH_HAT` is in `dwelling.m.ported`'s cherrypick list and **absent** from `pe_eval_names.m.ported` `[stated]` |
| ⛔ `AU_DPOP_BAR` | **NOT LISTED** | same rule — a pure AR(1) state |

---

## §7 NUMBERED, FALSIFIABLE PREDICTIONS

**⭑ These are computed, not guessed.** I rebuilt production's 21-state companion from
`aux_employment_nm.mod` and evaluated the PAC mint as `h ≈ κ·c'(I−λA)⁻¹A`. Fitting the two scalars
against production's own literals gives **λ = 0.4640, κ = 0.2850** and reproduces production's three
dominant loadings at **0.998× / 1.002× / 1.020×** — an instrument validated on the states carrying
**99.65 %** of this block's weight. I then re-ran it on the *twin's* post-port companion (shared
core + `AU_N_HAT` + `AU_DPOP_BAR`, `au_n_hat_y = 0.257`). `[inferred]`, with its limit stated in P4.

| # | prediction | instrument | measured now |
|---|---|---|---|
| **P1** | `n_nm` **STATES PRESENT 14.9 % → 99.8 %** (99.77 exactly) **provided** Check B's `STATE` map gains `'AU_DPOP_BAR': 'dln_pop_bar'`. **Without that line: 45.0 %.** Both clear the bar; the map line is worth 54.7 pp | Check B, `--- h_pac_n_nm_* ---` | 14.9 % |
| **P2** | **REPRODUCED 14.92 % → 99.6 %–99.9 %** (point estimate **99.7 %**). Hard floor if every small state fails: **≥ 99.65 %** with the map line, **≥ 44.93 %** without it | Check B `** REPRODUCED **` | 14.9215089206 % |
| **P3** | minted effective loadings: `AU_DPOP_BAR` **0.587** (band 0.50–0.68, ratio 0.998), `AU_N_HAT` **0.323** (band 0.28–0.37, ratio 1.002), `AU_Y_GAP` **0.164** (band 0.14–0.19, ratio 1.022) | Check B per-state table | `AU_Y_GAP` 0.173473 only |
| **P4 ⛔ THE KILL** | **wrong-signed count stays 0.** ⚠ **`AU_U_GAP` is the exposure**: production's `h(u_gap)` is **−0.00065** while my instrument returns **+0.0017 for production itself** — i.e. **my toy gets production's own `u_gap` sign wrong**, so I predict its post-port sign **not at all** and say so | Check B `SIGN a/b` + the ratchet at `check_belief_fidelity.py:297-302` | sign 1/1, wrong-signed 0 |
| **P5** | WALL 6's employment row becomes `component2 (AU_N_HAT @ au_n_hat_w)` and its contribution ratio **rises above the current 1.409e+01**, band **[5, 60]**, and stays the block's only `ll` row | `dd_twin/gates/pilot_gate_report.txt:96` | 1.810e-03 vs dd 1.285e-04, ratio 1.409e+01 |
| **P6** | **the §1.-99 K7 kill does NOT recur**: `au_ecm_pac_n` reports **exactly 0.5034** in the block report (it is imposed post-NLS, `employment.m:56-60`), the PESTAR modulus is **0.4867**, and PF Phase 2 passes | `employment_block_report.txt` "PORT LANDED" line; `dd_twin/probes/pf_phase2_report.txt` LEG C | 0.5034 / 0.4867 (pre-port) |
| **P7** | **TOTALGAP gets WORSE.** Pre-registered per workflow §5, and it does **not** gate (R2) | `dd_twin/parity/*_report.txt` | recorded, not gating |
| **P8** | `std(AU_DPOP_BAR)` lands in **[2e-4, 1.5e-3]**; the §5.1 assert does not fire | the `assert` itself | untested |

### ⛔ KILL CLAUSES — pre-registered, and not to be edited after seeing the result

1. **KILL-1 (the ratchet).** If Check B's `n_nm` **wrong-signed count rises 0 → ≥1**, the step is
   **REVERTED**, exactly as the `dwelling` proof was reverted by its own test
   (`CORE_proof/README.txt`: *"wrong-signed states ROSE 0 → 1 (AU_U_GAP flipped)"*) `[stated]`.
   ⛔ **AND THERE IS NO ADJUDICATION ESCAPE, WHICH THE IMPLEMENTER MUST KNOW BEFORE STARTING:**
   `belief_fidelity_verdicts.txt` is consulted **only** on the `INERT` branch
   (`check_belief_fidelity.py:198-207`) `[stated]`. A `SIGN` disagreement always increments
   `disagree` and always fails the ratchet. **An `EXPECTED` row cannot rescue a sign flip.**
2. **KILL-2 (the mandate).** If `REPRODUCED` **falls below 14.9215089206 %**, revert. (Predicted
   impossible, but it is the pin's own condition.)
3. **KILL-3 (the population object).** If `std(AU_DPOP_BAR) ≤ 1e-5`, **stop before minting** —
   a near-constant history means the state is wired-but-weightless, and shipping it would create in
   the twin's belief layer exactly the defect Check B found in mining.
4. **KILL-4 (the §1.-99 mechanism, re-armed as a measurement not a guess).** If the block report's
   `au_ecm_pac_n` is **anything other than `pprod('b0_n')` to 1e-12**, the P60 port did not land, the
   PESTAR modulus is unknown, and the step **stops at K3** — do not proceed to the pilot.
   ⚠ This replaces §1.-99's `au_n_dpop_ar_L1 ≥ 0.99` clause, which `FINDINGS.md` §5 records as
   *"right about the risk and wrong about the number … a guess dressed as a threshold"* `[stated]`.
   The new clause reads the quantity that actually killed the port, and it reads it directly.

---

## §8 THE EDIT LIST (so the implementer does not re-derive)

| # | file | edit |
|---|---|---|
| **E1** | `blocks/employment.mod` | `var`: drop `AU_Y_GAP`; add `AU_N_HAT`, `AU_DPOP_BAR`. `@#include "belief_core_decl.inc"` after the `var` block |
| **E2** | `blocks/employment.mod` | `varexo`: drop `res_AU_Y_GAP`; add `res_b_nhat`, `res_b_dpopbar` |
| **E3** | `blocks/employment.mod` | `parameters`: drop `au_ygap_ar_L1`, `a_n_y_w`; add `au_n_hat_rho`, `au_n_hat_y`, `au_n_hat_pop`, `au_n_hat_w`, `au_n_dpop_rho`. Placeholders `0.743 / 0.257 / 1.0 / 1.0 / 0.5579`. `@#include "belief_core_vals.inc"` |
| **E4** | `blocks/employment.mod` | delete the `AU_Y_GAP` AR(1) equation (`:167-168`); `@#include "belief_core_eqns.inc"` in its place. Add `[name='AU_N_HAT'] AU_N_HAT = au_n_hat_rho*AU_N_HAT(-1) + au_n_hat_y*AU_Y_GAP(-1) + au_n_hat_pop*AU_DPOP_BAR(-1) + res_b_nhat;` and `[name='AU_DPOP_BAR'] AU_DPOP_BAR = au_n_dpop_rho*AU_DPOP_BAR(-1) + res_b_dpopbar;` |
| **E5** | `blocks/employment.mod` | `pac_target_info`: replace `component AU_Y_GAP / auxname pe_n_ygap / kind ll` with `component AU_N_HAT / auxname pe_n_hat / kind ll`. Target becomes `AU_N_TARGET = AU_N_O + au_n_hat_w*AU_N_HAT;`. **No `_LIVE` twin** (§3.3) |
| **E6** | `blocks/employment.mod` | `var_model(model_name = esat_n, structural, eqtags = ['AU_N_O','AU_N_HAT','AU_DPOP_BAR','AU_Y_GAP','AU_I_GAP','AU_I_GAP_LAG','AU_PI_GAP','AU_U_GAP','AU_QM_GAP','AU_S_GAP','AU_S_GAP_LAG','AU_G_GAP','AU_YHAT_US','AU_DPCOM','AU_PIBAR']);` — `structural` is required, the core has contemporaneous terms `[stated]` (`belief_core_eqns.inc:26,44`) |
| **E7** | `blocks/employment.m` | `dbase = belief_core_dbase(dbase, pprod);`; the §5.1/§5.2 constructions + asserts; the `rho_n_aux + a_n_y == 1` assert; `set_param_value` for the five new parameters **from `model_object.json`, never typed**; the core-coefficient spot-check (`dwelling.m.ported:32-38` pattern); drop `au_ygap_ar_L1` and `a_n_y_w` from the report loops; **cherrypick list per §4**; ⭑ **plus the §4 assertion that `AU_N_HAT` and `AU_DPOP_BAR` actually arrive in the aggregated joint model with their laws** |
| **E8** | `pe_eval_names.m:21` | `'pe_n_ygap'` → `'pe_n_hat'` (§6) |
| **E9** | `gates/pilot_gate.m:299` | `'employment', 'h_pac_n', 'AU_N_O', {{'component2','AU_Y_GAP','a_n_y_w'}}` → `{{'component2','AU_N_HAT','au_n_hat_w'}}` — otherwise WALL 6 reads a parameter that no longer exists |
| **E10** | `aux/check_belief_fidelity.py:56-70` | add `'AU_DPOP_BAR': 'dln_pop_bar',` to `STATE`. ⛔ **Do NOT add anything to `BRIDGE_CONST`/`BRIDGE_PARAM`** (§2, Term 3). **This edit is the implementer's, not mine** |
| **E11** | `blocks/employment.mod` header | rewrite the §1.-99 paragraph (`:25-35`): the leg is **PORTED**, and the §0 reasoning replaces *"KILLED at K7"*. Mark the old text `[superseded]`, do not delete it |

---

## §9 RISKS AND WHAT I COULD NOT SETTLE

1. **⛔ THE `AU_U_GAP` SIGN, AND IT IS THE HONEST BLOCKER.** My mint instrument reproduces
   production's three dominant loadings at 0.998×/1.002×/1.020× but **returns the WRONG SIGN for
   production's own `u_gap`** (+0.0017 against a literal of −0.00065). The cause is almost certainly
   my handling of the two contemporaneous legs (`i_gap ← −beta_u_belief*u_gap`, `u_gap ← okun*Σ`),
   which make the companion a structural VAR `[inferred]`. **⇒ I cannot predict the post-port
   `AU_U_GAP` sign, and I refuse to guess it.** It is 0.061 % of the block's weight and **100 % of
   the ratchet risk** (KILL-1), because Check B counts signs, not weights, and offers no
   adjudication path for a sign flip. This is the same state that reverted the `dwelling` proof.
2. **The `0.257` vs `0.4408` decision is a JUDGEMENT, and I have flagged it rather than buried it.**
   The arithmetic in §2 Term 2 is `[stated]`; that the shared core's substitution convention should
   govern rather than the live form's `1/w_qn_nm` is `[inferred]`. It is falsifiable in one run: at
   `0.4408` the `AU_Y_GAP` ratio should read ≈1.75 and three small states should read `scale`. **If
   the implementer disagrees, run 0.257 first and record the other as a control** — do not average.
3. **⚠ TWO POPULATION OBJECTS WILL COEXIST IN THE TWIN, AND THE PARITY SHOCK ARM DOES NOT KNOW.**
   After the port the twin carries the exogenous level path `AU_POP_L` **and** the new state
   `AU_DPOP_BAR`. `dd_twin/parity/shock_defs.m:40-41` defines `eps_pop_bar` as a **level arm on
   `AU_POP_L`** `[stated]`, which will **not** move `AU_DPOP_BAR`. ⇒ **the belief channel this port
   exists to build will read as dead under the very shock it is about** unless that arm is extended
   — §1.-96's rule, *"measure a channel on the shock it is about"*. `hd_channel_probe.m:94-104`
   already warns about the two-copies-of-population class `[stated]`. **I did not settle how to
   extend the arm**: it is a parity-record change and belongs to Stage 3 with the principal, not to
   this port. **Recorded as an open blocker, not waved through.**
4. **`w_qn_nm` is STALE in the companion file.** `aux_employment_nm.mod:103` carries
   `w_qn_nm = 0.6043`; the compiled model carries **0.583** (`au_pac.mod:1525`) — both `[stated]`.  [superseded] — the SATELLITE's value, quoted DELIBERATELY because the satellite-vs-compiled divergence IS the finding (Check N's class). Production is READ-ONLY.
   This is Check N S1's class (satellite-vs-live parameter drift) in a file Check N covers. It
   changes production's frozen `h` by ~2 % on `yhat_nm` and nothing on the two big states, so it does
   **not** affect this port. **It is a live defect in production's own satellite and I am reporting
   it, not fixing it** (`dynare/` is read-only).
5. **A latent unit-bridge inconsistency in production's LIVE targets**, recorded read-only:
   `au_pac.mod:2199` writes `i_gap(-1)*a_n_i` with no `/100` while `au_pac.mod:2192` writes
   `(i_gap(-1)/100)*a_ih_i` — both `[stated]`. Invisible today because `a_n_i = 0`. If `a_n_i` is
   ever revived, `n_hat` gets a 100× rate leg. **The twin must not copy `:2199`'s shape.**
6. **Where the `dwelling` recipe does NOT transfer, itemised:** (a) **no `_LIVE` target** — dwelling
   needed `AU_IH_TARGET_LIVE`, employment provably does not (§3.3); (b) **two new states, not one**
   — dwelling added `AU_IH_HAT` alone, and `AU_DPOP_BAR` has no dwelling analogue; (c) **the removed
   component is the block's ONLY `ll` component** — dwelling dropped two of three, employment drops
   its only one, so a mistake in E5/E9 leaves the block with **no** `ll` component and WALL 6 with
   nothing to weigh; (d) **`sur` → `dyn_ols`** — this block estimates one companion equation, not
   two (`employment.m:45`), so the dwelling diff's `sur` surgery has no counterpart; (e) **this block
   has a prior kill on record**, which no other block in the fan-out does.
7. **Not settled: whether `AU_DPOP_BAR`'s history should be smoothed.** I specify demeaned *actual*
   growth on the standing `build_dbase.m:403-405` / `dwelling.mod:213` disclosure `[stated]`. Since
   the AR is **ported**, the history cannot corrupt the law (§5.1) — but it does enter NLS
   conditioning and the joint-model inversion, and I have no measurement of how much. `[assumed-absent]`
8. **`au_n_ygap_sr` (= `b5_n/w_qn_nm`, the HOST's contemporaneous gap leg, `employment.mod:125`) is
   out of scope** and left untouched. It is a host coefficient, not a belief-vector one, and Check B
   does not read it. ⚠ Its `1/w_qn_nm` is the *same* arithmetic §2 Term 2 revises for the target; I
   deliberately did **not** touch it, because the host multiplies the twin's `AU_Y_GAP` in the live
   model where the substitution question is different. **Flagged as a consistency question for a
   later pass, not answered here.**
