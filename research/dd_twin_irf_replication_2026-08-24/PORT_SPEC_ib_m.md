# PORT SPEC — `ib_m` (mining investment) — STAGE 1 of `WORKFLOW_dd_twin_BELIEF_CORE_FANOUT.md`

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | generated 2026-08-20T11:44:45 | build REGIME=0 BEVERIDGE=None COMFX=0 OPS=0 | 430 endo / 92 exo / 735 param | model_facts.py --check = FRESH | written 2026-08-26 -->

**Read-only spec. No MATLAB was run, `dynare/` was not touched, and no file other than this one was written.**
Block: `ib_m`. Production target law: `var_ib_m`. Twin host: `AU_IB_M`. Weight carried by its own
target law: **99.2 %** (workflow §4 table) — confirmed below from production's own literals.

---

## §0 THE ONE-PARAGRAPH ANSWER

Production's `ib_m` h-vector has **exactly four non-zero literals** and they all live in a
**four-state closed sub-VAR**: `ib_m_hat`, `pcom_gap`, `pcom_bar`, `dln_pcom`. `[stated]`
au_pac.mod:1074-1093 — all fifteen other slots, and the three `g_gap`/`s_gap`/`s_gap_lag` slots
at :1139/:1145/:1151, are `0.0000000000000000`. The twin already carries three of the four states
with the right laws; what it does **not** carry is production's **belief law for the target
itself**, and that single missing equation is 97.6 % of the block. The port is therefore
**one equation plus one new state**, not a companion rebuild.

⛔ **This CORRECTS the adjudication on record.** `belief_fidelity_verdicts.txt` says
`ib_m/ib_m_hat` is *"PAID BY: the shared-core belief port (BELIEF_CORE)"*. **It is not.**
Production's `h_pac_ib_m_*` is **exactly zero on all twelve shared-core states except
`dln_pcom`**, so the shared core is worth **0.80 pp** of this block's `REPRODUCED` and the other
**99.2 pp** is `var_ib_m` + `var_pcom_gap` + `var_pcom_bar`. The core is still recommended
(§3.4) — but for consistency and for one specific belief-vs-live law, **not because it pays this
defect**. The verdict row must be rewritten when the port lands, not merely retired.

---

## §1 THE TARGET LAW VERBATIM, WITH COMPILED VALUES

### 1.1 The law (the MINT sees this one)

`[stated]` `dynare/aux/aux_business_inv_m.mod:185-189`:

```
    [name = 'var_ib_m']
    // F1b: the faithful map of the live target's commodity component, ib_m_hat = theta*(1-s_rent)*pcom_level/100,
    // with pcom_level == pcom_gap + pcom_bar. The old AR(rho_ibm_aux) smoothing toward +A*pcom_gap is GONE: it was
    // the wrong-signed object (register 1.-43).
    ib_m_hat = (theta_ibm_cf*(1-s_rent_m)/100)*(pcom_gap(-1) + pcom_bar(-1)) + eps_var_ibm;
```

It is a **static map with no own-lag term**. That absence is the whole mechanism (§7.1).

Its two drivers have their own companion laws, which are part of the port:

```
    [name = 'var_pcom_gap']                                     // aux_business_inv_m.mod:173-176
    pcom_gap = rho_pcomgap*pcom_gap(-1) + dln_pcom(-1) - eps_tot_perm;

    [name = 'var_pcom_bar']                                     // aux_business_inv_m.mod:178-183
    pcom_bar = pcom_bar(-1) + eps_tot_perm;

    [name = 'var_dln_pcom']                                     // aux_business_inv_m.mod:170-171
    dln_pcom = rho_pcom*dln_pcom(-1) + eps_pcom;
```

### 1.2 Every parameter, at its COMPILED value

All from `python3 dynare/aux/model_facts.py <name>`, model-sha1 `8115287…`, `--check = FRESH`. `[stated]`

| parameter | compiled value | assigned at | role in this port |
|---|---|---|---|
| `theta_ibm_cf` | **1.9898** | au_pac.mod:1544 | target loading on the quasi-rent cash-flow gap |
| `s_rent_m` | **0.5** | au_pac.mod:1543 | resource-rent share to the fixed factor |
| `b0_ibm` | **0.1269** | au_pac.mod:1546 | mining ECM speed; **= the target's own h slot under `dl`** |
| `b1_ibm` | **0.0742** | au_pac.mod:1547 | host growth persistence (already ported, mining.m:60) |
| `b3_ibm` | **0.0986** | au_pac.mod:1548 | host SR commodity-growth leg (already ported, mining.m:61) |
| `lambda_pcom` | **0.1** | au_pac.mod:1541 | live EC speed of `pcom_level` to `pcom_bar` |
| `rho_pcom` | **0.3839** | au_pac.mod:1204 | `dln_pcom` AR — belief **and** live |
| `beta_pac` | **0.98** | au_pac.mod:1812 | PAC discount |
| `sigma_ibm` | **0** | au_pac.mod:1545 | **DEAD** — see §1.3 |
| `rho_ibm_aux` | **0.694** | au_pac.mod:1073 | **DEAD** — see §1.3 |
| `rho_pcomgap` | **0.745** | au_pac.mod:1534 | ⛔ **DEAD AND DIVERGENT — DO NOT PORT THIS VALUE.** See §1.4 |
| `b_us_pcom` | **0.2895** | au_pac.mod:1205 | live-only `dln_pcom` leg; must **not** reach the mint |
| `lambda_q_us` | **0.8057** | au_pac.mod:1180 | **live** US-gap AR |
| `lambda_q_us_belief` | **0.8954** | au_pac.mod:1181 | **belief** US-gap AR (`= bc_lambda_q_us_belief`) |

Derived, and already correct in the twin:

```
A  = theta_ibm_cf*(1-s_rent_m)/100 = 1.9898*0.5/100 = 0.00994900   (per PERCENT of pcom)
theta_ibm (twin, mining.mod:123)   = 0.99490000                    (per FRACTION of AU_PCOM_L)
    = 100 * A   EXACTLY.  No change to theta_ibm is required by this port.
```

### 1.3 Legs that are DEAD at production's own values — **do not write them**

- **`sigma_ibm = 0`** `[stated]` au_pac.mod:1545. Production's **live** target
  (au_pac.mod:2389) carries `- sigma_ibm*(i_gap/100)`; at 0 the rate leg is dead. It is
  **absent from the belief law entirely** (aux:189), so it cannot be written on either side.
  `mining.m:28` already asserts `sigma_ibm == 0` and must keep asserting it.
- **`rho_ibm_aux = 0.694`** `[stated]` au_pac.mod:1073 and aux_business_inv_m.mod:75-79, whose
  comment says it is *"DEAD as of F1b … ALSO dead in au_pac.mod"*. The current target law has
  **no smoothing term**. ⛔ Writing `rho_ibm_aux*AU_IB_M_O(-1)` would restore the
  wrong-signed object of register §1.-43 and would also destroy the −b0 slot (§7.1). **Never write it.**
- **`psi_qm = 0`** (`bc_psi_qm`, belief_core_vals.inc) — the `dln_pcom → q_m_gap` leg. Dead; it
  is already written as a zero-valued named parameter in the core, which is acceptable (it is
  the core's, not this port's, decoration).

### 1.4 ⛔⛔ THE TRAP: `rho_pcomgap` — 0.745 vs 0.90

`model_facts.py rho_pcomgap` returns **0.745**, and au_pac.mod:1534-1539 says in terms:

> *"DEAD IN THIS FILE and DIVERGENT: no live equation reads it … The name is ALSO declared in
> dynare/aux/aux_business_inv_m.mod at 0.90 = 1-lambda_pcom, where it IS load-bearing — it sets
> the companion's pcom_gap persistence. Do not read 0.745 as the model's commodity-gap
> persistence."* `[stated]`

This is the documented Check N S1 class (CLAUDE.md: *"the `rho_pcomgap` 0.745-vs-0.90 class"*).
**The h literals this port must reproduce were minted at 0.90.** Independent support `[inferred]`:
inverting my partial closed form for `h_pcom_gap` (§7.4) against the literal returns
ρ ≈ 0.9063 — near 0.90, nowhere near 0.745.

⇒ **The twin parameter must be SET, never typed and never read from `rho_pcomgap`:**

```matlab
set_param_value('au_rho_pcomgap', 1 - pprod('lambda_pcom'));            % = 0.90
assert(abs(pval('au_rho_pcomgap') - 0.90) < 1e-12, ...
   'var_pcom_gap: rho_pcomgap must be 1-lambda_pcom = 0.90. pprod(''rho_pcomgap'') = 0.745 is the DEAD divergent copy (au_pac.mod:1534) — never read it.');
```

### 1.5 Legs reading objects the twin does not carry — **NONE**

⭑ Unusually for this programme, `var_ib_m` has **no missing-object blocker**. Its only drivers
are `pcom_gap` and `pcom_bar`, and the twin carries `AU_PCOM_L` and `AU_PCOM_BAR` with
production's own laws already (mining.mod:201-206). The one new state, `AU_PCOM_GAP`, is
**constructible from series the twin already has** (§5). There is **no `DATA:` blocker in the
target law**. The nearest thing is a *history-convention* blocker, and it is §5.2 / §8.1, not a
missing series.

Objects deliberately outside the belief law, each already disclosed in the twin:
`ln_Leff_cyc` → twin `AU_ELS_L`, present, and **correctly absent from the belief form**
(aux:189 has no Leff leg) while present in the live form (§3.2). `b_cn_pcom` (China gap) →
**DATA**, no series; it is a **live-only** leg of `dln_pcom` (au_pac.mod:3085) and is absent from
production's **belief** law too (aux:171), so it is *not* a fidelity gap for the mint.

### 1.6 The four literals this port must reproduce

`[stated]` au_pac.mod:1090-1093. `Σ|h| = 0.1300133533535494`.

| production state | literal | share of Σ\|h\| |
|---|---|---|
| `ib_m_hat` | **−0.1269000000000000** | **97.605 %** |
| `pcom_bar` | +0.0012625281000000 | 0.971 % |
| `dln_pcom` | +0.0010388440078283 | 0.799 % |
| `pcom_gap` | +0.0008119812457211 | 0.625 % |
| every other slot (18 of them) | 0.0000000000000000 | 0 % |

`h_pac_ib_m_constant = 0.0000000000000000` `[stated]` au_pac.mod:1074.

---

## §2 THE UNIT BRIDGE FOR EVERY TERM, DERIVED

Two classes. Establish the twin's side first, from the twin's own code — not by assumption.

**B0 — `AU_PCOM_L` is FRACTION (a log level), production's `pcom_level` is PERCENT.**
`[stated]` `data/build_dbase.m:147`: `AU_PCOM_L = log(pcom);` — a log, **not** `100*log`.
Cross-check from the coefficient: production's target contribution is
`theta_ibm_cf*(1-s_rent_m)/100 * pcom_level = 0.009949 * pcom_level_pct`; the twin writes
`theta_ibm*AU_PCOM_L = 0.9949 * AU_PCOM_L`. These are equal iff `AU_PCOM_L = pcom_level_pct/100`,
i.e. iff the twin's is FRACTION. ✓ `mining.mod:117-122` states the same reasoning.

**B1 — `AU_PCOM_BAR` is FRACTION.** `[stated]` `build_dbase.m:639`: `AU_PCOM_BAR = AU_PCOM_L;`
same units by construction.

**B2 — `AU_DPCOM` is FRACTION.** `[stated]` `build_dbase.m:640`:
`AU_DPCOM = [NaN; diff(AU_PCOM_L)]` — the first difference of a log. Production's `dln_pcom` is
PERCENT (it appears as `b3_ibm*(dln_pcom/100)`, au_pac.mod:2399). Independent cross-check on the
twin's own live law, mining.mod:204: `au_b_us_pcom*AU_YHAT_US/100` reproduces production's
`b_us_pcom*(100*yhat_us)` (au_pac.mod:3085) **only if** `AU_YHAT_US` is PERCENT and `AU_DPCOM` is
FRACTION. ✓ consistent.

**B3 — `AU_PCOM_GAP` (new) inherits FRACTION**, because it is defined as
`AU_PCOM_L − AU_PCOM_BAR`, a difference of two fraction-class objects. No bridge inside its own
law: `au_rho_pcomgap*AU_PCOM_GAP(-1)` is unit-free, `+ AU_DPCOM(-1)` is FRACTION + FRACTION ✓,
`- res_AU_PCOM_BAR` is the same shock that moves `AU_PCOM_BAR`, also FRACTION ✓.
**No `/100` or `*100` anywhere in this equation, and that is derived, not assumed.**

**B4 — `AU_IB_M_O` is FRACTION** (`log(AU_IB_M)`, mining.m:9). Production's `ib_m_hat` is also a
log level (it is differenced against `ln_ib_m_cyc`). **Same class ⇒ bridge = 1.**

**B5 — the target law itself.** Belief law
`AU_IB_M_O = theta_ibm*(AU_PCOM_GAP(-1) + AU_PCOM_BAR(-1))`:
LHS FRACTION; RHS `0.9949 × FRACTION` = FRACTION ✓. Production: `0.009949 × PERCENT` = FRACTION ✓.
**Same equation, and the 100 is already carried inside `theta_ibm` — which is why `theta_ibm`
must NOT be touched.** ⚠ This is the §1.-163 lesson in its general form: *a derived coefficient
can hide a bridge*. Here it hides it **correctly and visibly** (mining.mod:117-122 spells it
out). Do not add a second `/100`; that would be the 100× error.

**B6 — `rKB_hat` does NOT appear in this block.** Production's mining companion explicitly drops
it (`aux_business_inv_m.mod:6`: *"ib_hat/rKB_hat/CIT (nm-specific) dropped"*), and
`h_pac_ib_m_var_*` has no `rKB_hat` slot. So the `×uc_k_ss`-never-`×100` hazard of §1.-163 is
**out of scope for `ib_m`** — recorded so nobody transplants it here by analogy.

**B7 — CHECK B's comparison bridges.** Check B computes `ec = h_eff * bridge` and compares to
production's literal. Production's `pac_exp` and the twin's are both FRACTION per quarter (both
hosts are `diff(log(·))`). With state units differing by 100:

```
h_prod * s_pct  ==  h_twin * s_frac  ==  h_twin * s_pct/100   ⇒   h_twin = 100 * h_prod
⇒ comparable_twin_h = h_twin * 0.01
```

| Check B `BRIDGE_CONST` entry | value | derivation |
|---|---|---|
| `'pcom_gap': ('x0.01', 0.01)` | 0.01 | B3 above |
| `'pcom_bar': ('x0.01', 0.01)` | 0.01 | B1 above |
| `'dln_pcom': ('x0.01', 0.01)` | 0.01 | B2 above |
| `ib_m_hat` — **no entry** | 1 | B4: same unit class |

All bridges are **positive**, so Check B's stated limit 3 holds: a wrong bridge could move a
magnitude but cannot create or remove a sign disagreement.

### 2.1 ⛔ A UNIT DEFECT I FOUND IN THE SHARED CORE — not mine to fix, but it is mine to report

`belief_core_decl.inc` annotates `AU_DPCOM // dln_pcom percent`. **That is wrong for the twin.**
B2 proves the twin's `AU_DPCOM` is FRACTION. The core then writes, in `AU_PI_GAP`:

```
AU_PI_GAP = ... + bc_gamma_oil_belief*AU_DPCOM(-1) + res_bc_pi_gap;   // bc_gamma_oil_belief = 0.0048
```

`gamma_oil = 0.0048` multiplies production's **PERCENT** `dln_pcom` to give a **PERCENT**  [superseded] — the SATELLITE's value, quoted DELIBERATELY because the satellite-vs-compiled divergence IS the finding (Check N's class). Production is READ-ONLY.
`pi_au_gap`. Fed the twin's FRACTION `AU_DPCOM`, **that leg is 100× too small** — the exact
cross-class coupling CLAUDE.md forbids without a visible bridge, and the same defect
`bc_okun_map` was created to avoid one line earlier.

- **Impact on `ib_m`: NIL.** `AU_PI_GAP` is not in `ib_m_hat`'s driver chain and production's
  `h_pac_ib_m_var_pi_au_gap_lag_1 = 0`. The port is not blocked.
- **Impact on `c` / `n_nm` / `pQ_nm` / `ih`: real**, wherever the core's `AU_PI_GAP` carries weight.
- **Fix (owner: whoever lands `make_belief_core.py`):** emit `bc_gamma_oil_map = gamma_oil*100`
  with the same DERIVED comment `bc_okun_map` carries, and correct the `percent` annotation on
  `AU_DPCOM` to `fraction`. **Do not** fix it inside the `ib_m` step — it changes five other
  blocks' vectors and would contaminate this step's measurement.

---

## §3 THE BELIEF-VS-LIVE SPLIT

Production insulates the belief VAR at `au_pac.mod:2072` `[stated, via workflow §1/§3]`. Four
objects in this port have a belief form and a live form, and they must be kept apart.

### 3.1 `AU_IB_M_O` — the target. **SPLIT. The rename already exists; keep it.**

| | equation | who runs it |
|---|---|---|
| **BELIEF** (new) | `AU_IB_M_O = theta_ibm*(AU_PCOM_GAP(-1) + AU_PCOM_BAR(-1)) + res_AU_IB_M_O;` | the **MINT** |
| **LIVE** (unchanged) | `AU_IB_M_tmp = au_mining_tar_const + theta_ibm*AU_PCOM_L + au_ibm_leff*AU_ELS_L + res_AU_IB_M_O;` | the **JOINT MODEL** |

They differ by production's own design: the belief form is **lagged**, **has no constant**, and
**has no `ln_Leff_cyc` leg** (aux:189 vs au_pac.mod:2389). ⇒ **the rename is NECESSARY**, and it
is already in place, `mining.mod:267`:

```
  [name='AU_MINING_TARGET', rename='AU_IB_M_tmp->AU_IB_M_O']
```

⭑ **No cherrypick change is needed for the target.** `mining.m:153` already cherrypicks
`'AU_MINING_TARGET'`. What changes is only the equation tagged `[name='AU_IB_M_O']`
(mining.mod:162-163), which is **never cherrypicked** and is the mint's view.
⚠ P49's failure mode (consumption exploding to +3.35 % @Q60 when a belief target leaked into the
live one, consumption.mod:283) is guarded here by an existing, working rename — **do not
"simplify" it away** on the grounds that both now read commodity prices.

### 3.2 `AU_PCOM_GAP` — the new state. **SPLIT. A NEW rename is required.**

| | equation | who runs it |
|---|---|---|
| **BELIEF** | `AU_PCOM_GAP = au_rho_pcomgap*AU_PCOM_GAP(-1) + AU_DPCOM(-1) - res_AU_PCOM_BAR;` | the **MINT** |
| **LIVE** | `AU_PCOM_GAP_tmp = AU_PCOM_L - AU_PCOM_BAR;` | the **JOINT MODEL** |

Production does exactly this: belief `aux:176` is an AR accumulator; live `au_pac.mod:2378` is the
identity `pcom_gap = pcom_level - pcom_bar`. `[stated]` The aux file names the seam itself
(aux:174-175: *"Lagged dln_pcom → clean VAR(1) (one-period timing seam vs the contemporaneous
structural pcom_gap; immaterial for the multi-period PAC forecast)"*).

Exact syntax, following `dwelling.mod.ported`:

```
  [name='AU_PCOM_GAP_LIVE', rename='AU_PCOM_GAP_tmp->AU_PCOM_GAP']
  AU_PCOM_GAP_tmp = AU_PCOM_L - AU_PCOM_BAR;
```

`- res_AU_PCOM_BAR` maps production's `- eps_tot_perm`: `mining.mod:192-193` states
*"The permanent ToT shock is res_AU_PCOM_BAR from P63 on"*. `[stated]` No new `varexo`.

### 3.3 `AU_PCOM_BAR` — **IDENTICAL on both sides. NO rename. Proved, not assumed.**

- belief, `aux_business_inv_m.mod:183`: `pcom_bar = pcom_bar(-1) + eps_tot_perm;`
- live, `au_pac.mod:2374`: `pcom_bar = pcom_bar(-1) + eps_tot_perm;`
- twin, `mining.mod:201-202`: `AU_PCOM_BAR = AU_PCOM_BAR(-1) + res_AU_PCOM_BAR;`

Same equation, no parameters, so nothing can diverge. **Adding a rename here would be caution
without a difference — do not add one.** It is already cherrypicked (mining.m:153) and stays so.

### 3.4 `AU_DPCOM` — **SPLIT, and this is the ONE thing the shared core buys `ib_m`.**

| | equation | source |
|---|---|---|
| **BELIEF** | `dln_pcom = rho_pcom*dln_pcom(-1) + eps_pcom;` | aux:171 == core's `AU_DPCOM` eqn |
| **LIVE (production)** | `dln_pcom = rho_pcom*dln_pcom(-1) + b_us_pcom*(100*yhat_us) + b_cn_pcom*cn_gap(-1) + eps_pcom;` | au_pac.mod:3085 |
| **LIVE (twin)** | `AU_DPCOM = au_rho_pcom*AU_DPCOM(-1) + au_b_us_pcom*AU_YHAT_US/100 + res_AU_PCOM;` | mining.mod:203-204 |

⛔ **If the mint sees the twin's LIVE law, `AU_YHAT_US` predicts `AU_DPCOM` → `AU_PCOM_GAP` →
`AU_IB_M_O`, and the twin mints a NON-ZERO `h` on `AU_YHAT_US` where production's is EXACTLY
ZERO** (au_pac.mod:1083). Check B would not catch it (`AU_YHAT_US` is unmapped, so it prints as
`EXTRA` and is not scored) — a silent infidelity. **The mint must see the pure AR.**

Two ways to get it; **take (a)**:

**(a) RECOMMENDED — include the shared core** (`@#include "belief_core_decl.inc"` /
`_vals.inc` / `_eqns.inc`, exactly as `dwelling.mod.ported`), delete mining's own `AU_DPCOM`
declaration and its `[name='AU_DPCOM']` equation, and re-add the twin's **live** law under a
rename:

```
  [name='AU_DPCOM_LIVE', rename='AU_DPCOM_tmp->AU_DPCOM']
  AU_DPCOM_tmp = au_rho_pcom*AU_DPCOM_tmp(-1) + au_b_us_pcom*AU_YHAT_US/100 + res_AU_PCOM;
```
and change `mining.m:153`'s cherrypick entry `'AU_DPCOM'` → `'AU_DPCOM_LIVE'`.
⚠ **IMPLEMENTER CHECK, and it is the one piece of the recipe I could not verify from the
sources:** `dwelling.mod.ported`'s only rename target (`AU_IH_TARGET_tmp`) has **no self-lag**.
`AU_DPCOM_tmp(-1)` does. **Confirm from the cherrypick/rename implementation that the rename
rewrites lagged occurrences too** before wiring this; if it does not, the fallback is (b).

**(b) FALLBACK — no core in this block**: keep mining's `AU_DPCOM` as the LIVE law and add a
local belief twin `AU_DPCOM_B = au_rho_pcom*AU_DPCOM_B(-1) + res_AU_PCOM_B`, making
`AU_DPCOM_B` the companion member. Costs one extra state and one extra dbase history; buys the
same fidelity with none of the rename risk. **Only take (b) if the rename check fails** — (a) is
what the programme's R1 rules.

### 3.5 `AU_YHAT_US` — **SPLIT, but IMMATERIAL to `ib_m`. Handle it; do not let it grow.**

belief `lambda_q_us_belief = 0.8954` vs live `lambda_q_us = 0.8057` `[stated]`
au_pac.mod:1180-1181, and `mining.m:29` sets the twin's `au_lambda_q_us` to the **live** value.
So including the core creates a **second** collision: the core declares `AU_YHAT_US` with the
0.8954 belief law, mining.mod:198-199 declares it with the 0.8057 live law, and **mining is the
joint model's only supplier of `AU_YHAT_US`** (`mining.m:153`).

⇒ Same treatment as §3.4(a): drop mining's declaration + equation, keep the core's belief law
for the mint, and re-add the live law under
`[name='AU_YHAT_US_LIVE', rename='AU_YHAT_US_tmp->AU_YHAT_US']`, cherrypicking
`'AU_YHAT_US_LIVE'` in place of `'AU_YHAT_US'`. Same self-lag caveat as §3.4.

⭑ **Why it cannot change this block's score:** `AU_YHAT_US` reaches `AU_IB_M_O` only through
`AU_DPCOM`, and under the belief law `AU_DPCOM` reads nothing but itself. So `h` on
`AU_YHAT_US` is **exactly 0 either way**, matching production. It is a *consistency* obligation
(and the first place a later block will trip over it), not a fidelity one.

### 3.6 ⚠ The core's blanket rule needs one written exception

`belief_core_eqns.inc` says *"NONE of these equations may be cherrypicked."* That holds when
another block supplies the live law. **`AU_YHAT_US` and `AU_DPCOM` have no other supplier in the
twin** — I checked the joint model: their only defining equations are mining's
(`consumption_joint.mod:838-848`). `[stated]` Under §3.4/§3.5 the cherrypicked equations are the
**`_LIVE` renames**, not the core's, so the letter of the rule is kept — but the core header
should say so explicitly, or the next block will read the blanket rule and delete a live law.

---

## §4 THE CHERRYPICK DECISION, STATE BY STATE

⭑ **The decision rule, stated precisely, because §4's shorthand mis-fires here.** The joint
model's `pac_expectation_pac_mining` is part of the cherrypicked host `AU_MINING_PAC`, and it
**reads every companion state carrying a non-zero `h`** (`consumption_joint.mod:829-833`).
So the test is: *does a cherrypicked equation reference the state?* — and for every state with a
live `h` the answer is **yes**. This is why `dwelling.m.ported` cherrypicks `AU_IH_HAT` even
though the live dwelling target never mentions it.

| state | new? | companion law is its only law? | cherrypick? | which equation | why |
|---|---|---|---|---|---|
| `AU_IB_M_O` | no | no — live target exists | **YES (unchanged)** | `'AU_MINING_TARGET'` | already in `mining.m:153`; the Zimic rename supplies the live law |
| `AU_PCOM_GAP` | **YES** | **no — a live identity exists (§3.2)** | **YES** | `'AU_PCOM_GAP_LIVE'` | `pac_expectation_pac_mining` reads `AU_PCOM_GAP(-1)`; omit it and `aggregate()` resolves it **exogenous-from-dbase** and the 0.62 % channel dies with every wall green |
| `AU_PCOM_BAR` | no | no | **YES (unchanged)** | `'AU_PCOM_BAR'` | already cherrypicked; belief == live (§3.3) |
| `AU_DPCOM` | no | no | **YES, RETARGETED** | `'AU_DPCOM'` → **`'AU_DPCOM_LIVE'`** | the joint model must keep the US-gap leg |
| `AU_YHAT_US` | no | no | **YES, RETARGETED** | `'AU_YHAT_US'` → **`'AU_YHAT_US_LIVE'`** | mining is its only supplier; joint model must keep 0.8057 |
| the other 11 core states | yes (to this block) | **no** — every one has a live law elsewhere in the twin, or never reaches the joint model | **NO** | — | `AU_I_GAP`/`AU_I_GAP_LAG`/`AU_PI_GAP`/`AU_PIBAR`/`AU_S_GAP`/`AU_QM_GAP`/`AU_U_GAP`/`AU_Y_GAP` have live laws already in `consumption_joint.mod` (:817/:820/:826/:823/:925/:1018/:1060/:1076); `AU_G_GAP` and `AU_S_GAP_LAG` are **absent from the joint model entirely** `[stated]` and, carrying `h = 0` for `ib_m`, are never referenced by a cherrypicked equation, so they simply never arrive — which is correct |

**Exact edit to `mining.m:152-153`** — three tokens change, one is added:

```matlab
cherrypick('mining', fullfile('..', 'simulation', 'estimation', 'mining'), ...
    {'AU_MINING_PAC', 'AU_MINING_TARGET', 'AU_PCOM_GAP_LIVE', 'AU_YHAT_US_LIVE', ...
     'AU_PCOM_L', 'AU_PCOM_BAR', 'AU_DPCOM_LIVE', 'AU_DLN_KM', 'AU_DLN_KM_L1', ... }, false);
```
(the `AU_DLN_KM_*` / `AU_QNM_CYC` tail is unchanged).

---

## §5 DBASE HISTORY

Dynare's PAC NLS reads a series for **every** `var_model` member
(`pac.estimate.init` → `dynamic_set_auxiliary_series`); a member with no history dies with a bare
`dseries::subsref: Unknown public method` `[stated]` `belief_core_dbase.m:8-13`.

| member | history exists today? | action |
|---|---|---|
| `AU_IB_M_O` | yes (`mining.m:9`, `dbase.AU_IB_M_tmp = log(dbase.AU_IB_M)`) | none |
| `AU_PCOM_L`, `AU_PCOM_BAR`, `AU_DPCOM`, `AU_YHAT_US` | yes — `build_dbase.m:607-614` names list | none |
| `AU_Y_GAP`, `AU_I_GAP`, `AU_PI_GAP`, `AU_U_GAP`, `AU_QM_GAP`, `AU_S_GAP`, `AU_PIBAR` | yes — same list | none |
| `AU_S_GAP_LAG`, `AU_G_GAP` | no | **built by `belief_core_dbase(dbase, pprod)`** — one call, already written and asserted |
| `AU_I_GAP_LAG` | `[inferred]` present — it is in `pe_eval_names.m:16` and `dwelling.mod.ported` ran with it as a companion member | verify; if absent, add a one-line lag copy to `belief_core_dbase.m` alongside `AU_S_GAP_LAG` |
| **`AU_PCOM_GAP`** | **NO — and the obvious construction is FATAL** | §5.2 |

### 5.1 The call `mining.m` must gain (copy of `dwelling.m.ported:32-38`)

```matlab
bc_ok = abs(pval('bc_a1_i') - pprod('a1_i')) < 1e-12 ...
     && abs(pval('bc_lambda_q') - pprod('lambda_q')) < 1e-12 ...
     && abs(pval('bc_rho_pcom') - pprod('rho_pcom')) < 1e-12 ...
     && abs(pval('bc_lambda_q_us_belief') - pprod('lambda_q_us_belief')) < 1e-12 ...
     && abs(pval('bc_okun_map') - pprod('okun_coeff')*(pprod('w_okun_m')+pprod('w_okun_nm')+pprod('w_okun_nmk'))*100) < 1e-12;
assert(bc_ok, 'belief core: a generated coefficient does not match the compiled production model — regenerate with make_belief_core.py');
dbase = belief_core_dbase(dbase, pprod);
```
⭑ I deliberately swapped two of dwelling's sampled asserts for `bc_rho_pcom` and
`bc_lambda_q_us_belief` — **the two core coefficients this block actually depends on**. A sample
assert that does not sample your own dependency is decoration.

### 5.2 ⛔⛔ `AU_PCOM_GAP` — the zero-series trap, and why it is not the one it looks like

`[stated]` `data/build_dbase.m:639`:
```matlab
AU_PCOM_BAR = AU_PCOM_L;      % history convention: bar = level (gap zero)
```
⇒ **`AU_PCOM_L − AU_PCOM_BAR ≡ 0` over the entire panel.** Constructing the history as the live
identity gives a **constant-zero series** — the very thing §4.5 forbids and the very defect
(`h = 0` exactly) this port exists to remove.

**The construction — run the state's OWN LAW on observed forcing, then demean, then assert
variation.** This is the `AU_IH_HAT` / `AU_G_GAP` idiom `[stated]` `dwelling.m.ported:44-56`,
`belief_core_dbase.m:31-48`:

```matlab
% AU_PCOM_GAP: production's BELIEF law (aux_business_inv_m.mod:176) run on observed AU_DPCOM.
% ⛔ NOT AU_PCOM_L - AU_PCOM_BAR: build_dbase.m:639 sets bar = level, so that is IDENTICALLY
% ZERO and would mint a loading of exactly zero — the defect this port exists to remove.
rho_pg = 1 - pprod('lambda_pcom');                     % 0.90; NEVER pprod('rho_pcomgap') = 0.745   % [superseded]: satellite value, quoted deliberately
d      = dbase.AU_DPCOM.data;
g      = nan(size(d));
i0     = find(isfinite(d), 1);
g(i0)  = 0;
for t = i0+1:numel(d)
    if isfinite(d(t-1)), g(t) = rho_pg*g(t-1) + d(t-1);
    else,                g(t) = g(t-1); end
end
g = g - mean(g(isfinite(g)));                          % SS = 0, as production's pcom_gap is
dbase.AU_PCOM_GAP = dseries(g, dbase.dates(1), 'AU_PCOM_GAP');
assert(std(dbase.AU_PCOM_GAP.data(isfinite(dbase.AU_PCOM_GAP.data))) > 0, ...
    'AU_PCOM_GAP has no variation — it would mint a loading of exactly zero');
```

**⚠ Does the zero series actually bite for `ib_m`? Partly — and I want the honest version on
record.** The h-vector is computed from the companion's **coefficients**, not from data, and
**every companion coefficient in this port is PORTED, none estimated** — so a zero history would
**not** by itself zero the mint. What it *would* do is (i) risk the bare-`subsref` death if the
series is absent, and (ii) evaluate `pac_expectation` as if the transitory commodity channel
never moved during `pac.estimate.nls`, biasing the **native-fit comparator** and any future
re-estimation. That is enough to require the construction, and it is **not** enough to claim the
port fails without it. `[inferred]`

### 5.3 The consistency problem the construction creates, and its resolution

The constructed history **varies**; the joint model's live identity says the gap is **zero on
history**. Same name, two values. Resolution: **`pe_eval_names.m` (§6)** makes
`equation.evaluate` **rebuild** `AU_PCOM_GAP` from `AU_PCOM_L − AU_PCOM_BAR` at inversion time,
overwriting the mint-time construction. Mint sees the varying series; inversion sees the
identity; both are correct for what they do. ⚠ If the implementer prefers, the alternative is to
build the series into a scratch dbase that `mining.m` does **not** save — but `mining.m:155`
saves `dbase_updated` unconditionally, so the `pe_eval_names` route is the smaller change.

---

## §6 `pe_eval_names.m` CONSEQUENCES

The rule: **definitional series ONLY; an AR state must NOT be listed** even though it must be
observed. The list is order-sensitive (`pe_eval_names.m:13-15`: *"an evaluate order is
load-bearing (targets after their components)"*).

**Exactly one name arrives. Nothing leaves.**

```diff
 names = {'AU_HH_TARGET', 'pe_ocor', 'pe_i_gap', 'pe_pi_gap', 'pe_yh', 'pe_c_ygap', 'pe_c_ugap', 'pe_c_tau', 'AU_I_GAP_LAG', ...
-         'pac_expectation_pac_mining', 'pe_ibnm_o', 'pe_rkb', ...
+         'AU_PCOM_GAP', 'pac_expectation_pac_mining', 'pe_ibnm_o', 'pe_rkb', ...
```

**Justification against the rule, per name:**

- **`AU_PCOM_GAP` — ADDED, and it QUALIFIES.** In the **joint model** its equation is
  `AU_PCOM_GAP = AU_PCOM_L - AU_PCOM_BAR` — a pure identity: no lag, no AR coefficient, no
  residual. It is definitional in exactly the sense `AU_IH_TARGET` and `AU_HH_TARGET` are.
  It is an **AR state only in the BELIEF companion, which the joint model never runs** — so the
  prohibition does not reach it. **Placed immediately BEFORE `pac_expectation_pac_mining`**,
  which reads `AU_PCOM_GAP(-1)`: the order rule is the whole reason the position matters.
- **`pac_expectation_pac_mining` — STAYS** (already at `:17`). Its equation is definitional (a
  linear form in `h_*` and lagged states) and it gains three terms; the name does not change.
- **`AU_PCOM_BAR`, `AU_DPCOM`, `AU_YHAT_US` — MUST NOT BE ADDED.** All three are **AR states**
  in the joint model (`AU_PCOM_BAR` a random walk, the other two AR(1) with residuals). They are
  observed directly from `build_dbase.m` and their residuals are what inversion *solves for*.
  Listing them would ask `equation.evaluate` to rebuild a state from its own law — the exact
  thing the rule forbids.
- **`AU_IB_M_O` — MUST NOT BE ADDED.** Already supplied by `mining.m:9` and by the cherrypicked
  live target. Adding it now would make the live target's constant estimation circular.
- **`AU_PCOM_GAP_tmp` / the `_LIVE` tags — MUST NOT BE ADDED.** They are equation names and
  pre-rename dummies; they do not exist in the aggregated model.

---

## §7 THE `.mod` EDIT, AND NUMBERED FALSIFIABLE PREDICTIONS

### 7.1 THE MECHANISM, stated so the predictions are falsifiable

Under `kind = 'dl'` the target's own slot in the h-vector **is exactly `−b0`** — `[stated]`
au_pac.mod:2395's own comment: *"under kind='dl' this loading is EXACTLY -b0_ibm … the -b0 slot
exists to cancel the +b0*ib_m_hat(-1) in the EC term"* — and production's literal is
`−0.1269000000000000 = −b0_ibm` to sixteen digits ✓.

The twin mints **0** instead `[stated]` `consumption_joint.mod:530`. **Why:** its companion law is
`AU_IB_M_O = drift + AU_IB_M_O(-1)` (mining.mod:163) — own-lag coefficient **1**. The target
predicts itself one-for-one, the forward sum contributes exactly `+b0` on that same slot, and the
two cancel; the drift is swept into `h_pac_mining_constant = 0.01444547733752082` and the trend
into `pac_mining_pac_growth_neutrality_correction = 0.1010934985159645`. `[stated]`
`consumption_joint.mod:529,531`. Cross-check `[inferred]`: for a RW+drift target the constant
should be `b0·μ/(1−(1−b0)β) = 0.87903·μ`; `0.01444548/0.87903 = 0.016434`, a plausible estimated
`au_ib_m_o_drift`. The mechanism reproduces the observed constant, which is the strongest
evidence available without running anything.

⇒ **Production's `var_ib_m` has NO own-lag term. Port it, and the cancellation disappears.**
That is the entire 97.6 %.

### 7.2 The `mining.mod` edit, in full

```
  // ⭑ production's var_ib_m (aux_business_inv_m.mod:189), VERBATIM in the twin's namespace:
  //     ib_m_hat = (theta_ibm_cf*(1-s_rent_m)/100)*(pcom_gap(-1) + pcom_bar(-1)) + eps_var_ibm
  // theta_ibm = 100*(theta_ibm_cf*(1-s_rent_m)/100) carries the percent->fraction bridge and is
  // UNCHANGED. ⛔ NO rho_ibm_aux term: it is 0.694 in the compiled model and DEAD there too
  // (au_pac.mod:1073, aux:75-79); writing it would restore register 1.-43's wrong-signed object
  // AND destroy the -b0 slot this port exists to create.
  [name='AU_IB_M_O']
  AU_IB_M_O = theta_ibm*(AU_PCOM_GAP(-1) + AU_PCOM_BAR(-1)) + res_AU_IB_M_O;

  // production's var_pcom_gap (aux:176). rho_pcomgap = 1 - lambda_pcom = 0.90; the compiled
  // rho_pcomgap = 0.745 is DEAD AND DIVERGENT (au_pac.mod:1534) — Check N S1's own example.
  // - res_AU_PCOM_BAR maps production's - eps_tot_perm (mining.mod:192): a permanent trend
  // innovation OPENS a negative gap, so the level is unchanged on impact and rises as it decays.
  [name='AU_PCOM_GAP']
  AU_PCOM_GAP = au_rho_pcomgap*AU_PCOM_GAP(-1) + AU_DPCOM(-1) - res_AU_PCOM_BAR;

  [name='AU_PCOM_GAP_LIVE', rename='AU_PCOM_GAP_tmp->AU_PCOM_GAP']
  AU_PCOM_GAP_tmp = AU_PCOM_L - AU_PCOM_BAR;        // au_pac.mod:2378, the LIVE identity
```
plus: declare `AU_PCOM_GAP`, `AU_PCOM_GAP_tmp`; declare parameter `au_rho_pcomgap`; **delete**
`au_ib_m_o_drift` (declaration, value, and the `dyn_ols` at `mining.m:49` and the report loop at
`mining.m:106`); add `@#include` of the three core `.inc` files; **delete** mining's own
`AU_DPCOM`/`AU_YHAT_US` declarations and equations in favour of the core + `_LIVE` renames (§3.4/§3.5).

**`var_model` — two changes, both load-bearing:**
```
var_model(model_name = esat_mining, structural, eqtags = ['AU_IB_M_O', 'AU_PCOM_GAP', 'AU_PCOM_BAR',
    'AU_DPCOM', 'AU_Y_GAP', 'AU_I_GAP', 'AU_I_GAP_LAG', 'AU_PI_GAP', 'AU_U_GAP', 'AU_QM_GAP',
    'AU_S_GAP', 'AU_S_GAP_LAG', 'AU_G_GAP', 'AU_YHAT_US', 'AU_PIBAR']);
```
`structural` is **required** once the core is in: the core's `AU_U_GAP` reads `AU_Y_GAP`
contemporaneously and `AU_I_GAP` reads `AU_U_GAP` contemporaneously
(`belief_core_eqns.inc`). Mining's four own members are all purely lagged, so `structural` costs
them nothing.

**`kind = dl` STAYS DECLARED.** `AU_IB_M_O` is still a LEVEL member of the companion, so it is
still `dl`, and §1.-46 stands: **`dl` can never be inferred**. Do not delete the declaration on
the grounds that the law changed.

### 7.3 ⚖ THE `design2_spec.m` CLASSIFICATION — I was asked to adjudicate it. **It HOLDS. Do not change it.**

`design2_spec.m:44-49` classifies `business_inv_m` as `'simple'` on the ground that
`sigma_ibm = 0` so the target *"carries NO stationary gap content"* and a `kind-ll` component
would be a wired-and-weightless channel. `[stated]`

**`sigma_ibm` is still exactly 0** (`model_facts.py sigma_ibm`, compiled, au_pac.mod:1545), and
**this port adds no `kind-ll` component**: mining has no `pac_target_info` block at all, and it
gains none. What changes is the **perceived law of the single `dl` target inside the companion**,
which is orthogonal to the `simple`/`design2` axis. ⇒ **`'simple'`, `kind dl` DECLARED,
unchanged, and `mining.m:28`'s `sigma_ibm == 0` assert must stay.**

⚠ **This is where the dwelling recipe does NOT transfer.** Dwelling's target was a **composite**
and its port swapped **two `ll` components for one**, which forced edits to `pac_target_info`,
to `pe_eval_names` (`pe_ih_igap`/`pe_ih_hd` → `pe_ih_hat`) and to `pilot_gate.m`'s WALL 6 table.
Mining's target is **simple** — there are no components, no `pe_*` auxiliaries, and
**`pilot_gate.m`'s `llblocks` table has no mining row** `[stated]` `pilot_gate.m:282-300`. ⇒
**No `pilot_gate.m` edit. No component edits. WALL 6 will read nothing for mining.** Anyone
transplanting dwelling's diff wholesale will edit three files that must not be edited.

### 7.4 NUMBERED PREDICTIONS

Instruments: **CB** = `python3 dd_twin/aux/check_belief_fidelity.py`; **MR** = the block's own
`dd_twin/blocks/mining_block_report.txt` (its `minted PAC expectation parameters:` loop,
`mining.m:129-134`); **PG** = `dd_twin/gates/pilot_gate.m`.

The bridge is `×0.01` (§2, B7), so each twin literal is **100× production's**.

**P1 (the headline; MR then CB).** `h_pac_mining_var_AU_IB_M_O_lag_1` moves from
`0` to **−0.1269000000**, i.e. `−au_ecm_pac_mining` exactly (the twin's ported `b0`
*is* production's `b0_ibm`, `mining.m:59`). Check B ratio **1.0000**, verdict `ok`.
⛔ **KILL CLAUSE — this is the one that can kill the step.** If after the wire
`|h_pac_mining_var_AU_IB_M_O_lag_1| < 0.05` (i.e. the ratio is under 0.4), the diagnosis on
record — *"the twin's mining companion is DIAGONAL … the mint returns zero"*
(`belief_fidelity_verdicts.txt`) — is **WRONG**, 97.6 % of the block has no second route, and
there is nothing further to try inside `ib_m`. **Revert the block, record the kill as fully as a
landing, and re-open the verdict as `OPEN` with the measured number**, exactly as dwelling was
reverted by its own test.

**P2 (MR).** `h_pac_mining_var_AU_PCOM_BAR_lag_1 = +0.1262528100`, because
`b0_ibm × A = 0.1269 × 0.00994900 = 0.0012625281` **reproduces production's literal to all ten
published digits** `[inferred, verified against au_pac.mod:1092]`, and the twin's is 100× that.
Tolerance: within 1e-6 absolute. This is the permanent-trend slot; if it lands, the twin can tell
a permanent ToT shock from a transitory one for the first time.

**P3 (MR).** `h_pac_mining_var_AU_PCOM_GAP_lag_1 = +0.0811981246` and
`h_pac_mining_var_AU_DPCOM_lag_1 = +0.1038844008`, each 100× production's literal, because the
twin's four-state sub-VAR is then **coefficient-identical** to production's.
⚠ **Weaker than P1/P2 and I say so:** my closed form for the gap slot lands **2.4 % low**
(0.00079269 vs 0.00081198) and **I could not close the gap** — see §8.4. Prediction band
therefore **±5 %**, which is far inside Check B's `RATIO_OK = (0.5, 2.0)`.

**P4 (MR).** `h_pac_mining_constant → 0` (from `0.01444547733752082`), matching production's
`h_pac_ib_m_constant = 0.0000000000000000` exactly, because the ported belief law has **no
drift**. Tolerance 1e-9. If it does **not** go to zero, `au_ib_m_o_drift` was not actually
removed.

**P5 (CB, the acceptance test).** Block `ib_m`:
`STATES PRESENT 97.6 % → 100.0 %`; **`REPRODUCED 0.0 % → 100.0 %`** (97.6 if only P1 lands and
P2/P3 miss the 2× band); `SIGN 0/1 → 4/4`; `missing 3 → 0`.
Ratchet legs: `REPRODUCED` rises ✓, right-signed **0 → 4** ✓, wrong-signed **0 → 0** ✓.
`MEAN REPRODUCED` across the six blocks rises **7.2 % → ~23.9 %** from this block alone.
⛔ **Sub-kill:** if **any** of the four comes out sign-disagreeing, wrong-signed rises 0 → ≥1,
Check B's ratchet FAILS, and the block is reverted — no adjudication, the same rule that
reverted dwelling.

**P6 (MR).** `pac_mining_pac_growth_neutrality_correction` **falls substantially** from
`0.1010934985159645`, because the trend content moves out of the GN term and into the h-vector.
⚠ **Pre-registered as a probe, not a pass/fail:** production's live host (au_pac.mod:2399) has
**no** GN correction term at all, so if the h-vector lands (P1–P3) **and** the GN coefficient
does **not** fall, the commodity trend is being counted twice and the `growth = diff(AU_IB_M_O(-1))`
argument on `pac_model` must be dropped **before** the block is landed. That is a second step,
run and measured separately — not bundled.

**P7 (CB, negative control on my own reasoning).** All eleven shared-core states other than
`AU_DPCOM` mint `h` **exactly 0** for mining, reproducing production's eleven exact zeros — because
`AU_IB_M_O`'s driver chain `{AU_DPCOM → AU_PCOM_GAP → AU_IB_M_O, AU_PCOM_BAR}` is **closed**.
⛔ If any of them mints non-zero, a belief law is leaking a live leg (the §3.4 failure) and the
`_LIVE` renames did not take. **This is the control that proves the core was integrated
correctly rather than merely compiled.**

**P8 (PG + the recorded regression number).** The pilot gate passes; `TOTALGAP` and `DEFECT` are
**recorded and reported, not gating** (R2). ⚠ **Predicted here so it cannot be spun later:
TOTALGAP will probably get WORSE**, per workflow §5 — the twin's live mining speeds were
estimated against a weightless companion, and `au_ecm_pac_mining` is now doing work it was not
fitted to do. A worse TOTALGAP is **not** grounds to revert; a failed Check B ratchet is.

**P9 (Check V).** `python3 dd_twin/aux/check_provenance.py` stays PASS. `au_rho_pcomgap` reaches
the live parameter set and must be printed in `mining_block_report.txt` under a **`derived:`**
header as `au_rho_pcomgap = +0.9000000000  <- 1 - lambda_pcom (au_pac.mod:1541); NOT rho_pcomgap = 0.745, which is DEAD AND DIVERGENT (au_pac.mod:1534)`.
`h_pac_mining_*` and the GN scalar are MINTED by name and need no tag. If the derived tag is
omitted, Check V Section 4 fails it as a silent port — correctly.

**P10 (Check T).** `python3 dd_twin/aux/check_twin_claims.py` will read **three absence claims in
`mining.mod` that this port makes FALSE**, and they must be rewritten in the same commit:
- `:133-134` *"the O-target in LEVELS … and NOTHING ELSE"* — false: fifteen members.
- `:147-152` *"agents here forecast the target as a random walk with drift, so the dl h vector is
  ~zero and the whole trend content sits in the growth-neutrality term … It closes when the
  commodity trend/gap split migrates."* — **this port IS that migration.**
- `mining.m:124-125` report text *"No supply block exists in the twin, so the mining EC pins the
  commodity trend alone."* — already stale since §1.-77; fix it while you are here.

---

## §8 RISKS AND WHAT I COULD NOT SETTLE

**8.1 The history convention is the real fragility, and it is pre-existing.**
`build_dbase.m:639` sets `AU_PCOM_BAR = AU_PCOM_L`, so the twin has **no measured
permanent/transitory decomposition of the commodity price** — the gap is zero over the whole
panel by construction. §5.2 works around it for the mint and §5.3 for the inversion, and both are
sound, but the underlying object is still absent. **`DATA:` — the twin has no commodity-price
TREND series distinct from the level.** It is *not* a blocker for this port (production
identifies `pcom_bar` in-model, through `eps_tot_perm`, not from a series), but it means the
twin's transitory channel is **switched on only by simulation, never by history**. Rebuilding
`AU_PCOM_BAR` as a genuine trend would move every block's launch condition — §1.-103/§1.-105
territory — and must **not** be attempted inside this step.

**8.2 The self-lag inside a Zimic rename — the one mechanic I could not verify.**
`AU_DPCOM_tmp(-1)` and `AU_YHAT_US_tmp(-1)` appear on the right of their own renamed equations.
`dwelling.mod.ported`'s only rename target has no self-reference, so **the proven recipe does not
cover this case.** I did not read the `cherrypick`/rename implementation. `[assumed-absent]` —
verify before wiring; fallback in §3.4(b).

**8.3 The shared core buys this block 0.80 pp, and the verdict file says otherwise.**
Recorded in §0. The core is still recommended, for §3.4's belief-form `AU_DPCOM` and for
programme consistency — but if the core's integration into mining proves costly (§3.4/§3.5
collisions, §2.1 defect), **the target-law port stands entirely on its own** and can be landed
without the core by taking §3.4(b). An implementer who hits trouble should take that exit rather
than fight the core, and say so.

**8.4 A closed form I could not close.** `h_pcom_bar = b0·A` reproduces production's literal
exactly (P2), and `h_ib_m_hat = −b0` is stated by production itself. My same derivation gives
`h_pcom_gap = b0·A·(1−γ)/(1−γρ_g) = 0.00079269` against the literal `0.00081198` — **2.4 % low**,
γ = (1−b0)β = 0.855638, ρ_g = 0.90. Inverting for ρ_g returns 0.9063. I do not know whether the
residual is a timing convention in Dynare's `hVectors.m` A.74 or an error of mine, and **I have
not read `hVectors.m`.** Consequence: P3 is a ±5 % prediction, not an exact one. It does not
affect P1, P2 or the acceptance test.

**8.5 A pre-existing host defect the port makes visible (do NOT bundle it).**
`mining.mod:254` uses `au_ib_m_pcom_sr*diff(AU_PCOM_L)` where production uses
`b3_ibm*(dln_pcom/100)` (au_pac.mod:2399). In the twin
`diff(AU_PCOM_L) = AU_DPCOM − au_lambda_pcom*(AU_PCOM_L(-1)−AU_PCOM_BAR(-1)) ≠ AU_DPCOM`.
They coincide only where the gap is zero — which is all of history (§8.1), which is why nobody
saw it. It is **already live in simulation today**, independent of this port. The one-line fix is
`au_ib_m_pcom_sr*AU_DPCOM`. ⛔ **Do not fold it into the target-law port** — it changes the host
and would contaminate P1–P5. Record it, run it as its own step.

**8.6 `dyn_ols` at `mining.m:36` needs an implementer read.**
`dyn_ols(dbase, {'AU_MINING_TARGET', 'AU_IB_M_O'}, {'AU_MINING_TARGET'}, {}, {{'au_mining_tar_const'}}, rangeOLS)`
names `'AU_IB_M_O'` in its second argument, and that tag's equation is exactly what this port
replaces. I could not determine from the call site whether that argument names the *renamed live*
equation or the *belief* one. `[assumed-absent]` If it is the belief equation, the call must be
re-pointed or the live constant will be estimated against the wrong law.

**8.7 `AU_I_GAP_LAG`'s dbase history is `[inferred]`, not `[stated]`.** See §5. Low risk —
dwelling ran with it as a member from the same post-consumption position — but it is the class of
thing that dies with a bare `dseries::subsref` and costs a debugging cycle.

**8.8 What I did NOT do.** No MATLAB, no Dynare, no compile, nothing in `dynare/` touched, no
commit/branch/stash, no re-estimation proposed anywhere, and no object substituted for a missing
one. Every parameter value above came from `model_facts.py` against a **FRESH** model object; no
value was grepped out of a `.mod`.
