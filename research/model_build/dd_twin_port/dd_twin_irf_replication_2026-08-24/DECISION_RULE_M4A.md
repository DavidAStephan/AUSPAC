# DECISION RULE — M4 STEP A: THE `eps_s/consumption_pct` PROBE

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-joint-sha1: c590c18f26ec | repo-head: 5b3065d7 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-27 -->

Pre-registered under `WORKFLOW_dd_twin_FULL_FIDELITY_PORT.md` **P3.a**, **before any edit**.
Executes `research/model_build/dd_twin_port/WORKFLOW_dd_twin_M4_LABOUR_NOMINAL_FX.md` **§2.2b** — the open question M3
STAGE C handed over. Production READ-ONLY, never run. Copies `DECISION_RULE_M3C.md`'s shape.

⚠ **THIS STEP CHANGES NO MODEL SOURCE.** It patches literals in the *generated* joint model,
measures, and restores. Nothing it writes is intended to land.

---

## §0 THE MEASURED STARTING POINT, RE-VERIFIED RATHER THAN QUOTED  `[stated]`

Run on the dirty M3-STAGE-C tree at `5b3065d7`, this session:

| | value |
|---|---|
| Check B `MEAN(LIVE)` | **95.9 %** — `c` 99.20, `pQ_nm` 88.55, `ib_m` 100.00; sign 26/26 |
| Check B `MEAN(RESYNC)` | 99.6 % |
| GUARDS | `B/S/V/C/L/R/T` **PASS**; `Y` 1 hit (`fiscal.m:36`); `X` **FAIL(2)**; `Z` **FAIL(32)** |
| ⛔ **`U`** | **FAIL — and it is in NO driver's guard list** (§0.1) |
| ⛔ **`W`** | **FAIL — and it is in NO driver's guard list** (§0.1) |

### 0.1 ⛔⛔ TWO MORE GUARDS ARE FAILING AND UNREPORTED — THE §3.4b CLASS, TWICE OVER
The M4 driver's §3.4b says *"CHECK X HAS BEEN FAILING AND UNREPORTED FOR AT LEAST TWO SESSIONS
… add X to the guard list you report, whatever else you do."* Running **every** MATLAB-free guard
rather than the listed set finds **two more in exactly that position**:

* **Check U** (`check_twin_irf.py`) — FAIL. Stale IRF/dimension claims in `dd_twin/README.md`,
  `documentation/rdp/sections/S02_overview.tex`, `S11_properties.tex` and
  `research/paper_rdp/dd_twin_rdp_2026-08-23/FINDINGS_P40_P44.md`.
* **Check W** (`check_frozen_parity.py`) — FAIL. Four frozen parity reports drift from their
  sealed copies, incl. a **verdict-token** change on each.

**Both are PRE-EXISTING, and that is measured, not assumed** `[stated]`: re-run on a clean
`git archive HEAD` extract, both fail there too, with the same items. ⇒ this step does not
create them and does not fix them; it **reports** them. The guard set for the twin is
**B/S/V/C/L/R/T/U/W/X/Y/Z — twelve, not ten.**

---

## §1 ⭑⭑⭑ THE FINDING THAT MAKES THE PROBE CHEAP — IN THE **SIMULATED** MODEL, M3 STAGE C CHANGED TWO THINGS

`git diff HEAD -- dd_twin/model/consumption_joint.mod`, everything that is not a comment and not
an `h_pac_*` literal, is **six lines** `[stated]`:

```
-  w_qn_c_sum = 0.9786999999999999;                       (parameter retired)
-  AU_YH_RATIO = ... + AU_Y_GAP(-1)*a_yh_y*w_qn_c_sum ...
+  AU_YH_RATIO = ... + AU_Y_GAP(-1)*a_yh_y ...            (C6b, the agriculture repair)
```

⇒ **the whole of M3 STAGE C reaches the IRF through exactly two channels**: the **h-vector**
(the `h_pac_consumption_*` literals) and that **one live coefficient** (×1/0.9787 = +2.18 %).
`§7.5` already measured the leg inverted on **C1–C5 alone**, which is *before* C6b existed ⇒
the live coefficient is not the cause, and **the h-vector is the only channel left.**

⭑ **So the probe needs no re-mint and no block run: the h literals are editable in the generated
joint model.** That is what makes §2.2b's "cheap and decisive" true.

### 1.1 THE h-VECTOR DIFF, HEAD → M3 STAGE C  `[stated: arithmetic on the two joint models]`
Effective (component-weighted) h, from Check B's own `twin EFF` column:

| state | HEAD EFF | M3C EFF | Δ | **endogenous in the joint model?** |
|---|---:|---:|---:|---|
| `AU_Y_GAP` | +0.033623 | +0.020857 | **−0.012766** | **YES — moves** |
| `AU_U_GAP` | +0.001570 | +0.000272 | −0.001298 | YES |
| `AU_I_GAP` | −0.002093 | −0.001944 | +0.000149 | YES |
| `AU_PI_GAP` | +0.000214 | +0.000167 | −0.000047 | YES |
| `AU_QM_GAP` | — | +0.003902 | +0.003902 | YES |
| `AU_YHAT_US` | — | +0.001382 | +0.001382 | YES |
| `AU_DPCOM` | — | +0.000004 | +0.000004 | YES |
| ⛔ `AU_YHAT_DW_GAP` | — | +0.005974 | +0.005974 | ⛔ **NO — `varexo`, FROZEN** |
| ⛔ `AU_YHAT_NMK_GAP` | — | +0.003696 | +0.003696 | ⛔ **NO — `varexo`, FROZEN** |
| ⛔ `AU_G_GAP` | — | +0.001032 | +0.001032 | ⛔ **NO — `varexo`, FROZEN** |
| `AU_YH_RATIO`, `AU_TAU_PAYG_GAP`, `AU_I_GAP_LAG`, `AUX_DIFF_10`, constants | | | **0 — unchanged** | |

Endo/exo classified **from the joint model's own declaration and equation list**, not from a
name and not from the driver `[stated]`.

### 1.2 ⛔ A CORRECTION TO THE DRIVER AND TO `FINDINGS_M3_STAGE_C.md` §7.5
Both say *"**four** of the six states `c`'s expectation newly loads … are `varexo` in the joint
model"*, naming `AU_YHAT_NMK_GAP, AU_YHAT_DW_GAP, AU_G_GAP, **AU_S_GAP_LAG**`.
⛔ **`AU_S_GAP_LAG` is not one of the six.** `c`'s `var_model` carries **eleven** core states and
`DECISION_RULE_M3C.md` §2 deliberately excluded `AU_S_GAP`/`AU_S_GAP_LAG`/`AU_PIBAR`; the
h-vector confirms it — there is no `h_pac_consumption_*_var_AU_S_GAP_LAG_*` parameter at all.
The six newly loaded are `AU_QM_GAP, AU_YHAT_NMK_GAP, AU_YHAT_DW_GAP, AU_G_GAP, AU_YHAT_US,
AU_DPCOM`, and **three, not four, are frozen.** The seven-candidate total is unchanged; its
composition is not. `[stated]`

### 1.3 ⚠ AND THE DRIVER'S REASON FOR EXCLUDING THEM IS TOO STRONG, THOUGH ITS LIST IS RIGHT
*"they cannot contribute to an IRF difference at all — they are excluded by construction."*
That holds for a frozen state's **own** loading. It does **not** follow that adding it to the
companion is IRF-neutral: `AU_YHAT_NMK_GAP`'s core law reads `AU_Y_GAP(-1)`
(`belief_core_eqns.inc`), so its presence opens **new two-step paths from a state that does
move** and changes h **on `AU_Y_GAP`**. That effect is real and is already inside the candidate
list as "the changed loading on `AU_Y_GAP`" — so the list survives; the argument for it does not.
**Recorded rather than quietly amended.**

---

## §2 ⭑⭑⭑ THE HYPOTHESIS — STATED SO IT CAN BE REFUTED, AND **NOT CLAIMED**

`[inferred, NOT CLAIMED]` **The migration moved expectation weight off a state that moves and
onto states that do not.** `AU_Y_GAP` lost **0.012766** of effective loading; the three FROZEN
states gained **0.010702** — **84 % of what the moving state lost went to states that are
`varexo` in the joint model.** Net of every re-distribution the loading on *moving* states falls
by **0.008674**, i.e. the consumption expectation's live response to any shock is **attenuated**
— which is a mechanism by which an opposite-signed direct channel could come to dominate.

⛔⛔ **THIS IS EXACTLY THE SHAPE OF THE CLAIM `FINDINGS_M3_STAGE_C.md` §7.1a HAD TO WITHDRAW**, and
it is written here **before** the measurement precisely so that the measurement can kill it.
⚠ **It is NOT the withdrawn claim.** That one was about frozen states in the **live
`AU_YH_RATIO` equation**, which C6b removed. This one is about frozen states in the **h-vector**,
which C6b could not touch — a different object in a different file. *That difference is itself a
prediction* (**P4**), and if the measurement refutes it, it is withdrawn in the record.

---

## §3 THE PROBE, IN FULL

`dd_twin/probes/m4a_hprobe.m`. For each variant: patch the `h_pac_consumption_*` literals in a
**backed-up copy** of `dd_twin/model/consumption_joint.mod`, compile, run `twin_baseline` +
`shock_run_arm` for `eps_s` on the battery's **own** two-pass normalisation, and read
`consumption_pct`. Restore the file at the end.

⭑ **It calls `twin_baseline`, `shock_defs`, `shock_run_arm`, `shock_base_of` and `shock_legs`
DIRECTLY** — the battery's own machinery — so the number is the battery's number by construction
and not a second implementation that can drift (this repo's dominant failure mode).

**The uniform variant rule: restore state X's h to its `5b3065d7` value, leave every other h at
M3 STAGE C's.** For a state absent at HEAD that value is **0**, so "restore" and "zero" are the
same operation and there is one rule, not two.

| variant | h patched | role |
|---|---|---|
| **V0** | none | ⭑ **CONTROL 1** — must reproduce the battery |
| **VC** | the **three FROZEN** states restored (⇒ zeroed) | ⭑⭑⭑ **CONTROL 2** — must be **BIT-IDENTICAL** to V0 |
| **VH** | **all** states restored to HEAD | ⭑ **DECISIVE** — is the h-vector the whole cause? |
| **VR-`AU_Y_GAP`** | that state only | ⭑ also **CONTROL 3, the NEGATIVE control** |
| **VR-`AU_U_GAP` / `AU_I_GAP` / `AU_PI_GAP`** | that state only | bisection |
| **VR-`AU_QM_GAP` / `AU_YHAT_US` / `AU_DPCOM`** | that state only | bisection |

⛔ **VH IS NOT A REVERT AND MUST NOT BE READ AS ONE.** HEAD's h was minted against HEAD's
companion; VH puts HEAD's h on M3 STAGE C's tree. It isolates **the h channel**, which is the
whole question. No variant is a candidate to land.

---

## §4 ⭑⭑⭑ THE CONTROLS THAT MAKE THIS FALSIFIABLE — AND ONE OF THEM CAN VISIBLY FAIL

1. **CONTROL 1 — V0 reproduces the battery.** `eps_s/consumption_pct` must read
   **+0.615133 @Q32** (`FINDINGS_M3_STAGE_C.md` §7.1a). A probe that cannot reproduce the number
   it is decomposing measures nothing. **If it fails the step stops (KILL-1).**
2. ⭑⭑⭑ **CONTROL 2 — VC must be BIT-IDENTICAL to V0.** A state that is `varexo` takes the same
   path in the shocked and unshocked runs, so its h **cancels in the difference exactly**. This
   is the framework's own test: if zeroing 0.010702 of effective loading moves the leg by *any*
   amount, then §1.1's endo/exo classification is wrong and **every number below is void**
   (KILL-2).
3. ⭑ **CONTROL 3 — the NEGATIVE control, and it is the same instrument.** `VR-AU_Y_GAP` patches
   a state that **is** endogenous, with the **largest** Δ of any state. It **must** move the leg.
   ⇒ CONTROL 2 and CONTROL 3 are the same edit applied to a frozen and a moving state, so
   **CONTROL 2's "no change" cannot be a silently broken patcher** — the identical code path is
   shown to change the number one variant later. (§1.-56: a control that cannot visibly fail
   proves nothing. This one is shown to fire.)
4. **CONTROL 4 — the patcher is self-asserting.** Every variant reports the count of literals it
   changed and their names; a variant that patches **0** literals aborts.

---

## §5 NUMBERED PREDICTIONS — written before the run

| # | prediction | instrument |
|---|---|---|
| **P1** | **V0 = +0.615133 @Q32**, to printed precision | CONTROL 1 |
| **P2** ⭑⭑⭑ | **VC is BIT-IDENTICAL to V0** — all three frozen states' h cancels exactly | CONTROL 2 |
| **P3** ⭑⭑⭑ | **VH is RIGHT-SIGNED (negative)** — i.e. the h-vector is sufficient to explain the inversion. ⚠ It need not equal −0.659989: VH is not a revert (§3) | peak sign |
| **P4** ⭑ | **`VR-AU_Y_GAP` alone flips the leg negative.** It carries Δ = −0.012766, **1.5× the entire net change on moving states**, so if any single state does it, it is this one | peak sign |
| **P5** | the six other single-state variants **individually do NOT flip the sign** | peak sign |
| **P6** | the single-state Δs are **roughly additive** toward VH (within ~20 % of the total move) — the twin is nonlinear, so this is a WARNING-grade expectation, not a wall | peak values |

### ⛔ KILL CLAUSES — pre-registered, not editable after the result
1. **KILL-1 — CONTROL 1 fails** (V0 ≠ the battery's +0.615133 @Q32) ⇒ the probe is not measuring
   the battery's leg. **Stop; report; score nothing.**
2. **KILL-2 — CONTROL 2 fails** (VC ≠ V0) ⇒ §1.1's endo/exo classification is wrong and the
   whole decomposition is void. **Stop; report the classification error as the finding.**
3. **KILL-3 — CONTROL 3 fails** (`VR-AU_Y_GAP` = V0) ⇒ the patcher is not reaching the model.
   **Stop.**
4. **KILL-4 — P3 fails, i.e. VH is still wrong-signed** ⇒ the h-vector is **NOT** the cause, §2's
   hypothesis is **WITHDRAWN IN THE RECORD**, and §1's "two channels" scoping is wrong or the
   live coefficient matters after all. That is a **real outcome, reported as prominently as a
   confirmation**, and it re-opens §2.2b rather than closing it.

### ⚠ WHAT WOULD **NOT** BE A KILL
P6 failing — the twin is nonlinear and additivity is an expectation, not a wall. Any single
variant in P5 flipping the sign — that would be a **finding**, not a failure. VH landing far from
−0.659989 in **magnitude** — VH is not a revert and no prediction says it should.

## §6 WHAT THIS STEP DOES **NOT** DO
It does **not** fix the leg, land any change, re-pin any ratchet, or touch `TOTALGAP`/`INSIDE`.
It does not touch §2.1 (`dwelling`), §2.2 (Check B's `STATE` map) or §2.3 (`pi_m`). It restores
`consumption_joint.mod` byte-for-byte and asserts that it did.

## §7 NON-NEGOTIABLES
Production (`dynare/`) READ-ONLY, never run. **No re-estimation** (§1.-136; that is M8). **No
object substituted for a missing one.** Neither ratchet re-pinned. Comparator bands are WARNINGS;
gate walls BLOCK. Claims marked `[stated]` / `[inferred]` / `[assumed-absent]`. **Record a kill as
fully as a landing, and report what got WORSE as prominently as what improved. When a measurement
refutes something published here, WITHDRAW IT IN THE RECORD.** Never commit, push, branch or
stash unless the principal asks.
