# PRE-REGISTRATION — M6 STAGE 7 STEP G2: THE `ln_c_level` HOST CASH-FLOW LEGS

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin: endo 275 (aux 63) / exo 100 / param 632 | mod_sha1 400c7573e58a | repo-head: f1c94ba3 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-29 -->

**Written BEFORE any edit, and BEFORE STEP G's battery returned** — the finding is independent of
STEP G's result. Successor to STEP G. Production `dynare/` READ-ONLY.

---

## §1 ⛔⛔⛔ WHY THIS EXISTS — CHECK C's STATED LIMIT, REALISED

`coverage_map_pin.txt:21` adjudicates **`ln_c_level | AU_HH_COR | PORT`**, note *"PAC host; speeds
ported P56/P63"*. Check C's own docstring names the hole: *"`relation = PORT` is a human claim …
A wrong PORT line would pass."* Measured today, that line is **wrong**, and it is wrong by three
LIVE legs whose states the twin **now has**:

| production leg (`au_pac.mod:2134`) | coefficient | twin state | in twin host? |
|---|---|---|---|
| `alpha_DSR*((DSR_gap − DSR_gap(-1))/100)` | **−0.1006** | `AU_DSR_GAP` (STEP F) | ⛔ **no** |
| `alpha_dep*((dep_inc_gap − dep_inc_gap(-1))/100)` | **+0.05** | `AU_DEP_INC_GAP` (STEP F) | ⛔ **no** |
| `alpha_c_wb*(w_sav_T/w_sav_L)*diff(tr_H_real_gap(-1))` | 0.18 × **0.171875** | `AU_TR_H_REAL_GAP` (STEP F) | ⛔ **no** (*"transfers dropped, disclosed"*, `consumption.mod`) |

⭐ **`AU_DSR_GAP` and `AU_DEP_INC_GAP` are read by NOTHING in the joint model** — each appears only
in its own declaration and its own law (measured: 6 occurrences, all self). They are **live states
with real production coefficients, sitting inert**. That is **Check J's class one level up**, in a
place neither Check J nor the twin's Check F looks: not a belief-vector loading, a **live host leg**.

⛔ And the omission is **not ruled**: no verdict exists in `coverage_map_pin.txt`,
`twin_claims_pin.txt`, `consumption.{mod,m}` or the register. The register argues the *opposite*
(§ the `b2_c → 0` adjudication): *"The cash-flow channel remains explicit in `alpha_DSR`/`alpha_dep`
(MARTIN-sized)."* ⇒ the twin has **no** consumption cash-flow channel at all.

⚖ **G7 makes the alternative unacceptable.** Demoting `ln_c_level` to `PARTIAL` would drop COVERAGE
94 → 93 and break Check C's monotone ratchet, which G7 forbids re-pinning. **Landing the legs is
the constructive resolution**; the demotion is the fallback if they cannot be landed.

---

## §2 THE EDIT

`consumption.mod` — `varexo` += `AU_DSR_GAP AU_DEP_INC_GAP` (`AU_TR_H_REAL_GAP` already declared at
STEP G); `parameters` += `alpha_DSR alpha_dep au_wsav_tl` (all three verified collision-free against
the 632 compiled twin parameters **and** against STEP G's four — Check D); host gains

```
+ alpha_DSR*(AU_DSR_GAP     - AU_DSR_GAP(-1))/100
+ alpha_dep*(AU_DEP_INC_GAP - AU_DEP_INC_GAP(-1))/100
+ alpha_c_wb*au_wsav_tl*(AU_TR_H_REAL_GAP(-1) - AU_TR_H_REAL_GAP(-2))
```

⭑ **Written as EXPLICIT differences, never `diff()`** — production writes the first two that way
itself, and §1.-73's `pac_host_probe` records that a second `diff()` in a PAC host crashes the
preprocessor. The host already carries `diff(log(AU_HH_COR(-1)))` and `diff(AU_WB_L(-1))`.
⭑ `alpha_c_wb` is **shared**, not re-folded, so production's 0.18 stays visible one-to-one.
⭑ Units: production divides `DSR_gap`/`dep_inc_gap` by 100 ⇒ both are **PERCENT**; the twin's
[H15]/[H-dep] laws are built on `AU_I_LH`/`AU_I_DEP_GAP`, also percent ⇒ **the `/100` carries over
verbatim, no new bridge**.

## §3 PREDICTIONS

| # | prediction | kill |
|---|---|---|
| **Q1** | `TOTALGAP` moves again; the cash-flow legs are a **rate → consumption** channel, so the monetary legs are where to look. Direction not predicted. | — |
| **Q2** | Check B **unchanged** — the host is not the companion, and none of the three states is a belief member. | **KQ2**: any Check B movement ⇒ revert. |
| **Q3** | `ln_c_level`'s `PORT` line becomes **true**: after this the host's only remaining differences are structural zeros (`b2_c`, `alpha_c_r`, `b_HtM*`, `alpha_c_w`) plus the `AU_WB_L` aggregate-object substitution already disclosed in the pin. | — |
| **Q4** | ⭐ **`AU_DSR_GAP` and `AU_DEP_INC_GAP` stop being sinks** — measurable as a non-zero reader count in `consumption_joint.mod`. | **KQ4**: still zero readers ⇒ the wiring did not land. |

⛔ **KQ3 (stop-list 1):** any gate WALL break — `pilot_gate`, SANE magnitude, nominal bounds, FX
sign/phase, BK/PF. ⚠ `alpha_DSR < 0` on a **difference** of a persistent state is a genuine
stability question; if BK or PF fails this is the leg to suspect first.

## §4 CONTROLS — each must FAIL structurally

**D1 — SIGN AND SIZE.** Assert `alpha_DSR < 0 < alpha_dep` and both `|·| > 1e-6`, read from
`model_object.json`. The **signs are the economics** (mortgage debt-service is a drag, deposit
interest income an offset) and a sign flip is a structural failure, not a threshold breach.
**D2 — THE SINK CONTROL, and it must fail if inert.** After `build_joint`, `AU_DSR_GAP` and
`AU_DEP_INC_GAP` must each appear in **more than one** equation of `consumption_joint.mod`.
⭐ *Negative control, verified PRE-EDIT:* both are read by **nothing** today (6 occurrences, all
self-declaration and own law). A pass is therefore evidence the wiring landed.
**D3 — THE TRANSFERS WEIGHT.** Assert `au_wsav_tl == w_sav_T/w_sav_L` to 1e-15 from
`model_object.json` (0.154/0.896 = 0.171875), and that `alpha_c_wb` is **unchanged** at 0.18 — the
new leg must not silently re-scale the existing wage-bill leg.

## §5 RUN PLAN
Snapshot legs; `run_block_check.sh consumption S7G4`; full battery `S7G5`; `diff_legs.py` against
**S7G2's** after-image, so the diff isolates G2 from G (rule 2 — and the STEP G battery must have
completed and been recorded first). Report section **above** the final token (rule 16).

---

# ⛔⛔ AMENDMENT A (2026-08-29, BEFORE ANY EDIT AND BEFORE ANY RESULT)

Written under §9's standing rule — *amend a kill clause the moment you find it mis-specified,
before the result, in the document, saying why*. The driver
(`research/sessions_archive/NEXT_SESSION_PROMPT.md` §3.1) orders A1 explicitly; A2–A5 are things the §3.0
pre-flight measured that this document got wrong or did not know.

## A1 — ⭐ PER-LEG SWITCH FROM THE START (driver §3.1, §3.0 item 4; rule 20)

**Why:** this prereg was written *before* STEP G's battery returned. STEP G then measured that
**a faithful port of production's own coefficient can be explosive in the twin** — three of four
tilts passed every wall and `beta_ct` alone drove consumption to −27.64 % @Q60 — and that **only a
per-leg probe attributes it**. G2 wires **three** legs at once, so it has exactly STEP G's shape.

**Amendment:** the three legs go in behind `AUSPAC_S7G2_OFF`, mirroring `AUSPAC_S7G_OFF`
(`consumption.m:342`) line for line: `1`/`all` zeroes all three, otherwise a comma-separated list
of twin parameter names. **Probe order is `run_pilot` (~2 min), not the battery** — rule 20: *the
full battery is not the diagnostic tool*.

## A2 — ⛔ `au_wsav_tl` IS NOT INTRODUCED. THE TWIN ALREADY CARRIES BOTH PARAMETERS.

**Why:** §2 proposed a new folded parameter `au_wsav_tl = w_sav_T/w_sav_L`. Measured: the twin
already declares **`au_w_sav_t = 0.154`** and **`au_w_sav_l = 0.896`** — production's `w_sav_T` and
`w_sav_L` **bit-exact** — and already reads both at `consumption_joint.mod:2096` (`AU_S_H_GAP`) and
`:2099` (`AU_YH_INC_AGG`). Folding them into a third name would create a value that can silently
drift from the two the rest of the block uses: **Check K's doctrine, in one file.**

**Amendment:** write production's own expression, `alpha_c_wb*(au_w_sav_t/au_w_sav_l)*(…)`.
**Zero new parameters beyond `alpha_DSR` and `alpha_dep`.** ⇒ **D3 is restated** below.

## A3 — ⛔ §1's THIRD LEG IS QUOTED OUT OF ITS BRACKET. The coefficient survives; the disclosure does not.

**Why:** §1's table shows `alpha_c_wb*(w_sav_T/w_sav_L)*diff(tr_H_real_gap(-1))` as though it were a
standalone leg. It is not. `au_pac.mod:2134` reads

```
alpha_c_wb*( (pi_w(-1)-pi_c(-1))/100 + diff(ln_n_level(-1)) + (w_sav_T/w_sav_L)*diff(tr_H_real_gap(-1)) )
```

— **one coefficient on a three-element bracket**: real wage growth, employment growth, transfers.
The twin substitutes `diff(AU_WB_L(-1))` for the **first two**, and `AU_WB_L = log(AU_HH_DIR) −
AU_YSTAR_L`, with `AU_HH_DIR = AU_COE/AU_PQ` (`prices.mod:140`) — **compensation of employees, so
it contains no transfers and the new leg is not a double-count** (checked because trap 27 says a
plausible name is a different object until its equation is read).

**Amendment:** the *edit* is unchanged — distributing `alpha_c_wb` over the bracket gives exactly the
term §2 writes. What changes is the **disclosure**: `consumption.mod:600`'s *"the transfers term is
dropped, disclosed"* must become *"the third bracket element, now restored"*, and the substitution
that remains is the first two elements ← `diff(AU_WB_L(-1))`, which is a different and narrower claim.

## A4 — ⛔ THE SINK MEASUREMENT IS WRONG IN TWO WAYS. D2 IS NARROWED. (trap 31)

**Why:** §1 and D2 assert all three states are read by nothing, *"measured: 6 occurrences, all self"*.
Re-measured in `dd_twin/model/consumption_joint.mod` today:

| state | occurrences | readers | verdict |
|---|---|---|---|
| `AU_DSR_GAP` | **3** (decl, `name=` tag, own law `:2105`) | **0** | ⭐ sink — D2 applies |
| `AU_DEP_INC_GAP` | **3** (decl, `name=` tag, own law `:2066`) | **0** | ⭐ sink — D2 applies |
| `AU_TR_H_REAL_GAP` | **6** | ⛔ **4** — `AU_HH_TARGET` `:1634`, `AU_S_H_GAP` `:2096`, `AU_YH_INC_AGG` `:2099` | ⛔ **NOT a sink** |

The count was 6, not 6-all-self; and **`AU_TR_H_REAL_GAP` has not been a sink since STEP G**, which
added the `beta_ct` reader at `:1634`. **This is trap 31 verbatim** — *a sink is a property of a
graph and a port changes the graph* — and this document walked into it four hours after the trap was
written, for the same state and the same reason.

**Amendment:** **D2 covers `AU_DSR_GAP` and `AU_DEP_INC_GAP` only.** For those two the pre-edit
negative control is re-verified today at **0 readers**, so a pass is still evidence the wiring landed.
For `AU_TR_H_REAL_GAP` the D2-style test is void; **Q4 is narrowed to the two rate-gap states.**

## A5 — ⭐ NEW RISK, NEW PREDICTION, NEW KILL: THE COLD-dbase SEAM (G22's cycle, in a new position)

**Why:** measured, MATLAB-free, by scanning both databases —

| state | cold `dbase.mat` | warm `dbase_updated.mat` |
|---|---|---|
| `AU_DSR_GAP` / `AU_DEP_INC_GAP` / `AU_TR_H_REAL_GAP` | ⛔ **absent** | ✅ **present** |

`consumption.m` loads the **COLD** `dbase.mat` (rule 5's named exception). STEP G survived this
because its six states enter **`AU_HH_TARGET_LIVE` only**, which is neither `dyn_ols`-estimated nor
`equation.evaluate`'d — `consumption.mod:165` states that premise and calls itself falsifiable.
⛔ **G2 is in a materially different position: it puts three history-less `varexo` into the PAC
HOST**, which `pac.initialize` / `pac.update.expectation` do touch. That premise has never been tested.

⭐ The **joint** side is safe and was checked separately: all three are **endogenous** in the joint
model with fiscal's laws, and all three are in the warm dbase the pilot gate inverts, so
`calibrateresiduals` / WALL 1 gain no new requirement.

**New prediction Q5:** the consumption block compiles and mints on the cold dbase with the three
legs in the host.
**New kill KQ5:** `BLOCK ABORTED` naming any of the three states ⇒ the host cannot carry a
history-less `varexo` in this block, and G2 becomes **G22's option (C)** — a second consumption pass
after fiscal — which is a **build-order change and out of scope for this step**. Record it, revert,
and hand it on. ⛔ **Do not paper over it with a proxy history** (§8).

## RESTATED CONTROLS

**D1 — SIGN AND SIZE.** Unchanged: `alpha_DSR < 0 < alpha_dep`, both `|·| > 1e-6`, read from the
compiled production object. Structural, not a threshold.
**D2 — THE SINK CONTROL, NARROWED (A4).** After `build_joint`, **`AU_DSR_GAP` and
`AU_DEP_INC_GAP`** must each appear in **more than one** equation of `consumption_joint.mod`.
*Negative control re-verified pre-edit today: both at exactly 0 readers.*
**D3 — THE TRANSFERS WEIGHT, RESTATED (A2).** Assert `au_w_sav_t == w_sav_T` and
`au_w_sav_l == w_sav_L` against the compiled production object to 1e-15, and `alpha_c_wb`
**unchanged at 0.18** — the new leg must not silently re-scale the existing wage-bill leg. This is
strictly stronger than the folded-constant form it replaces: it pins the two values the *rest of
the block already uses*, so it fires on a drift that the folded form would have hidden.
**D4 — NEW, THE TWO-ENCODING CONTROL (rule 18).** `consumption.m` must assert that
`consumption.mod` contains **exactly one** occurrence of each of the two new difference legs, so a
`.mod` edit cannot survive without this file knowing about it. `fiscal.m`'s E1/E1b is the precedent.

## RESTATED RUN PLAN
Snapshot `parity/equivalence_legs.csv`; **fresh tags** (rule 4 — `S7G4`/`S7G5` in §5 are STEP G's
and already on disk). `run_block_check.sh consumption S7I1` → `run_pilot` probe → per-leg probes
**only if it breaks** → full battery `S7I2`. `diff_legs.py` against the **STEP G** after-image.
Report section **above** the final token (rule 16).

---

# ⛔⛔⛔ AMENDMENT B — **A2 IS WITHDRAWN.** (2026-08-29, still before any result)

A2 said *"`au_wsav_tl` is not introduced — the twin already carries both parameters"*, and directed
the leg to be written `alpha_c_wb*(au_w_sav_t/au_w_sav_l)*(…)`. **That edit was made and is now
reverted. A2 was wrong on its premise, and the alternative it implied is worse than the original.**

**1. The premise is false at BLOCK level.** `au_w_sav_t` / `au_w_sav_l` are declared in
**`fiscal.mod:184`**, not in `consumption.mod`. The twin "already carries" them in the *joint*
model, which is not where this equation compiles. A2 read a joint-model artefact
(`consumption_joint.mod:2096`) and drew a conclusion about a **block** file — the twin's own version
of *"never derive model state from a summary"*. The block compile would have failed on an
undeclared parameter.

**2. A2's stated risk does not exist here.** It argued a folded constant "could silently drift from
the two the rest of the block uses". Nothing in this block is **typed**: `consumption.m` sets every
ported parameter from the compiled production object. Drift is prevented by **reading**, not by
name-sharing — and this file already carries the exact precedent, `phi_fo_w_qn_m =
pprod('phi_fo')*pprod('w_qn_m')` (`consumption.m:95`), a folded product of two production
parameters declared locally and read, never typed.

**3. ⛔⛔ AND THE OBVIOUS FIX WOULD HAVE TRIPPED CHECK D.** The natural name for a local
declaration matching this block's style is `au_w_sav_tl` — and **`au_w_sav_t` is a SUBSTRING of
`au_w_sav_tl`**. That is Check D's founding defect (`a_c_w` ⊂ `alpha_c_wb`) reproduced exactly, in
the one block that still calls `dyn_ols`. Measured against all 636 compiled twin parameters in both
directions: `au_w_sav_tl` **shadowed**, `au_wsav_tl` **clean**.

⇒ **The original §2 is restored, with one strengthening:** `au_wsav_tl` is declared locally and
**READ** as `pprod('w_sav_T')/pprod('w_sav_L')`, never typed. ⭐ The prereg's own name was right,
and it was right for a reason the prereg did not give — the underscore-free spelling is what makes
it collision-free.

**D3 reverts to its original form** — `au_wsav_tl == w_sav_T/w_sav_L` to 1e-15 from the compiled
production object, `alpha_c_wb` unchanged at 0.18 — **plus** the two assertions A2 usefully
contributed: `pprod('w_sav_T') == 0.154` and `pprod('w_sav_L') == 0.896`, so the folded value is
pinned to the same numbers `fiscal.mod` holds and a divergence between the two files is caught here.

⭐ **A2 survives in exactly one respect:** it is what made the units and the double-count question
(A3) get read rather than assumed. **A3, A1, A4 and A5 stand unchanged.**

---

# ⛔⛔⛔ AMENDMENT C — **THE FIRST EDIT WAS REJECTED BY THE PREPROCESSOR.** (2026-08-29, run **S7I1**, before any IRF result)

⭐ **This is a real finding about the twin's PAC hosts, not a typo, and it changes what §2's edit
can be.** Recorded before the corrected run, per §9.

## WHAT HAPPENED

Run **S7I1** wired §2 **verbatim as written** — production's own expressions:

```
+ alpha_DSR*(AU_DSR_GAP     - AU_DSR_GAP(-1))/100
+ alpha_dep*(AU_DEP_INC_GAP - AU_DEP_INC_GAP(-1))/100
+ alpha_c_wb*au_wsav_tl*(AU_TR_H_REAL_GAP(-1) - AU_TR_H_REAL_GAP(-2))
```

The Dynare preprocessor rejected the block:

```
Unsupported expression in PAC equation
Preprocessing time: 0h00m01s.
BLOCK ABORTED
```

## ⛔⛔⛔ AND THE RUN REPORTED GREEN. RULE 19, LIVE, ON THE FIRST TRY.

The block-check summary for S7I1 read:

```
dd_twin/S7I1_block.log:1            <-- the ABORT counter, and the only true line
dd_twin/blocks/consumption_block_report.txt  CONSUMPTION BLOCK: PORTED + MINTED
CHECK B: PASS      MEAN(LIVE) 100.0% / 99.9% / sign 33-33 / missing 0
```

**Every token was green and every number was the previous run's**, because
`consumption_block_report.txt` was written by the *previous* successful run and never overwritten,
and `build_joint` then rebuilt from the *unchanged* cherrypicked `.inc` files. ⭐ This is trap 33
and rule 19 exactly — *"bit-identical to the previous run" is a staleness signal before it is a
finding* — and the **only** thing that separated a pass from a false landing was reading the
`grep -c "BLOCK ABORTED"` count on line 2 of the summary. **The report token is not evidence the
block ran.**

## ⭐ THE GRAMMAR, MEASURED

Dynare's PAC **additive-part** parser accepts each non-EC term ONLY as
**`<one parameter> * <one variable>`** (with an optional lead/lag, and `diff()` because it is
expanded to an auxiliary variable first). Rejected: parameter **products** (`p1*p2*A`), **division**
(`p*A/100`), and **parenthesised differences** (`p*(A − B)`). The preprocessor's own string table
confirms the pair of messages `unexpected parameter found in PAC equation` /
`Unsupported expression in PAC equation`.

⇒ **§5 rule 12 — *write a difference as TWO ADDITIVE REGRESSORS sharing one parameter* — is a
PAC-HOST GRAMMAR CONSTRAINT, not merely a `dyn_ols` convention as the rule is currently worded.**
That is worth correcting in the standing rules, and it is why STEP G's `AU_HH_TARGET_LIVE` already
writes its `beta_c*` legs in that shape.

## THE CORRECTED EDIT

Three folded parameters, **declared locally, READ in `consumption.m`, never typed** — the
`phi_fo_w_qn_m` idiom this block already uses:

```
au_c_dsr  = alpha_DSR/100                  = -0.001006
au_c_dep  = alpha_dep/100                  = +0.0005
au_c_trwb = alpha_c_wb*w_sav_T/w_sav_L     =  0.18 x 0.171875
```
```
+ au_c_dsr *AU_DSR_GAP           - au_c_dsr *AU_DSR_GAP(-1)
+ au_c_dep *AU_DEP_INC_GAP       - au_c_dep *AU_DEP_INC_GAP(-1)
+ au_c_trwb*AU_TR_H_REAL_GAP(-1) - au_c_trwb*AU_TR_H_REAL_GAP(-2)
```

⚠ **The `/100` did not disappear — it moved from the equation into a read fold**, which is the
seam CLAUDE.md warns about (*"implicit coefficient rescales are the seam that has caused repeated
100× errors"*). Three things keep it visible: the block report prints production's inputs beside
every folded value; **D1 gains an assertion that each fold equals production's value over exactly
100**; and the `.mod` comment states the rule and the run that forced it. ⭐ Note the two unit
classes now sit in **adjacent legs** — `au_c_dsr`/`au_c_dep` carry a `/100` because their states are
PERCENT, `au_c_trwb` carries none because `tr_H_real_gap` is FRACTION. **That asymmetry is
production's own and was read off both laws, not inferred** (trap 32 / G20's class).

## CONTROLS AND PREDICTIONS AFFECTED

- **D4 is restated** against the new leg strings, and its `diff()` clause is **corrected**: it
  asserted the host carries **2** `diff()` calls. ⛔ Measured: **3** — the LHS `diff(log(AU_HH_COR))`
  is itself one, and the standing note *"this host already carries two"* had never counted it.
  Three compile today, so **two is not a proven ceiling**; the note is corrected in `consumption.mod`.
  ⭐ The first form of this control also fired on a whole-file `diff(` count of 20, **18 of which
  were comments explaining why the legs are not written with `diff()`** — a control must be measured
  on code, not on its own documentation.
- **D1 gains the fold assertion** above. **D3** is restated against `au_c_trwb`, plus a check that
  it is not equal to `alpha_c_wb` (which would mean the `w_sav_T/w_sav_L` factor was lost).
- **KQ5 is NOT what fired.** The cold-`dbase` premise is still **untested**: the preprocessor failed
  before any data path ran. KQ5 stands as written.
- **Q1–Q4 unaffected** — the arithmetic of the three legs is identical.
