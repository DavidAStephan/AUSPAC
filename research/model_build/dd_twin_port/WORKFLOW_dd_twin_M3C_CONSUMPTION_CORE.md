# ⛔⛔ WORKFLOW — M3 STAGE C: CONSUMPTION ONTO THE SHARED CORE, THE LAST LIVE BLOCK BELOW 90 %

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: e7700e966cde | repo-head: 25eb9653 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-27 -->

**Invoke:** *"read and implement research/model_build/dd_twin_port/WORKFLOW_dd_twin_M3C_CONSUMPTION_CORE.md"*

⭑⭑⭑ **THE STANDING PROGRAMME IS `research/model_build/dd_twin_port/WORKFLOW_dd_twin_FULL_FIDELITY_PORT.md`. READ IT
FIRST.** This continues its M3. Then read `research/model_build/dd_twin_port/dd_twin_irf_replication_2026-08-24/`:
`FINDINGS_M3_STAGE_B.md` (what STAGE B did and why), `DECISION_RULE_M3B.md` (the pre-registration
this step should imitate), and `PORT_SPEC_c.md`.

---

## §0 STATE — verify every line before trusting it

- Repo head **`25eb9653`** (pushed). Twin **`e7700e966cde`**. Production **`81152876…`**,
  READ-ONLY, never re-run. ⚠ The twin hash moved **twice** on 2026-08-26/27; older docs cite
  `f2f994491e73` and `a88a837bf64d`.
- **Check B MEAN(LIVE) = 90.6 %**: `c` **83.30**, `pQ_nm` **88.55**, `ib_m` **100.00**.
  MEAN(RESYNC) **99.6 %**: `ib_nm` 98.83, `ih` 99.96, `n_nm` 99.99. Sign **21/21** on LIVE.
- Guards **V/T/L/R/S/C/B PASS**; **Y 1 hit PRE-EXISTING** (`fiscal.m:36`, untouched since before
  §1.-176); **Z FAIL(31)**; `CONTROLS: ALL FIRE`; `PILOT GATE: ALL PASS`; battery clean, zero
  aborts (`dd_twin/M3B2.done`), and it **reproduced bit-identically** across two full runs.
- **COVERAGE 27/377 = 7.2 %** (Check C). **TOTALGAP 103, DEFECT 29, INSIDE 8.**

## §1 ⚖ THE TWO DECISIONS STILL OUTSTANDING — they are the principal's, and they are stale by two sessions

1. **TOTALGAP 99 → 103 and INSIDE 12 → 8**, left FAILING on purpose at §1.-176 with all twelve leg
   movements written into `dd_twin/aux/equivalence_pin.txt`. §1.-167(1) says a **tightening** that
   shows as a worse score should be re-pinned; a genuine **regression** should not. The four INSIDE
   departures still need adjudicating individually — `eps_pop_bar/gdp_pct` and
   `eps_pop_bar/imports_pct` especially, since `a_n_pop = 1` was absent from the twin entirely
   before STAGE A.
   ⭑ **NEW EVIDENCE FOR THAT DECISION:** STAGE B moved TOTALGAP **not at all** (103 → 103) and
   **DEFECT FELL 31 → 29**, its only two movements being **improvements on the very block C7
   fixed**. So the M3A degradation looks **recoverable, not structural** — which bears directly on
   (b) below.
2. **Whether re-estimation opens per-phase instead of waiting for M8** (§1.-173's standing
   question). ⭑ It is now sharper than when it was first asked, for the reason just given.

⛔ **Do not re-pin either ratchet as a side effect of this step.** Raising a monotone ratchet is a
loosening, not a measurement.

---

## §2 THE WORK — and it is NOT the shape the other four blocks had

`consumption.mod` is the **only** PAC block that still carries its own hand-rolled companion:
`var_model(model_name = esat_consumption, structural, eqtags = ['AU_HH_OCOR_L', 'AU_I_GAP',
'AU_I_GAP_LAG', 'AU_PI_GAP', 'AU_YH_RATIO', 'AU_Y_GAP', 'AU_U_GAP', 'AU_TAU_PAYG_GAP'])`
(`:184`), with its **own duplicate laws** for the five core states at `:241`, `:245`, `:253`,
`:259`, `:266`. That is why STAGE B's C6 never reached it.

### 2.1 ⛔⛔ READ THIS BEFORE PLANNING: **DO NOT PORT `var_c` AS AN `ll` COMPONENT**
The other four blocks were fixed by replacing loose components with **one** `ll` component
carrying the ported target law (`AU_IH_HAT`, `AU_N_HAT`, `AU_PQ_HAT`, `AU_IB_NM_HAT`).
**`c` IS DIFFERENT, and the reason is measured, not stylistic** `[stated]`:

> **production's own `h_pac_c_var_c_hat_lag_1` is EXACTLY 0.00000000** — verified against the
> resynced comparator (`dd_twin/aux/prod_h_resync.json`), which reproduces production's frozen
> vectors to 8.3e-17.

⇒ **an `AU_C_HAT` state would be decoration.** `c`'s loose-component structure is already right.
`FINDINGS_BELIEF_CORE_FANOUT.md` §5.4 said so; this is the independent confirmation.

### 2.2 WHERE `c`'s WEIGHT ACTUALLY IS  `[stated]`
| state | share of \|h\| | twin ratio today |
|---|---:|---|
| `yh_ratio_hat` | **61.82 %** | 0.78 `ok` |
| `tau_PAYG_gap` | **20.37 %** | 0.92 `ok` |
| `yhat_nm` | 8.94 % | **2.06 `scale`** ⇐ the prize |
| `yhat_dw_gap` / `q_m_gap` / `yhat_nmk_gap` | 2.56 / 1.67 / 1.59 % | **MISSING** ⇐ the prize |
| `i_gap` | 1.11 % | 1.04 `ok` |
| `yhat_us` / `g_gap` / `pi_au_gap` | 0.59 / 0.44 / 0.34 % | MISSING / MISSING / **0.34 `scale`** |
| `u_gap` | 0.11 % | **7.89 `scale`** |

**PRESENT 92.7 % vs REPRODUCED 83.3 %** ⇒ **9.4 pp is `scale`-excluded**, almost all of it
`AU_Y_GAP` at 2.06×. **MISSING is a further 7.3 %.**

### 2.3 THE STEP
**S1** — replace consumption's five duplicate core laws with the **three includes**
(`belief_core_decl.inc` after `parameters`, `belief_core_vals.inc` before `var_model`,
`belief_core_eqns.inc` inside `model;`), keep `AU_YH_RATIO` and `AU_TAU_PAYG_GAP` as the block's
own states, and extend `eqtags` to the full core list the generator prints.
**S2** — `dbase = belief_core_dbase(dbase, pprod);` and the `bc_ok` assert (the dwelling pattern).
**S3** — **keep the loose components** (`pe_ocor`, `pe_i_gap`, `pe_pi_gap`, `pe_yh`, `pe_c_tau`).
⛔ **No new component, no `AU_C_HAT`** — §2.1.
**S4** — `pe_eval_names.m` and `pilot_gate.m`'s `llblocks`: **consumption's rows should not need to
change**, because its components do not. **Verify rather than assume**, and read the true
numbering from the compiled `h_pac_consumption_component*_var_*` names.

### 2.4 THE PREDICTION TO PRE-REGISTER
`AU_Y_GAP`'s 2.06× is the same defect STAGE B fixed elsewhere: the core's **un-collapsed**
`AU_PI_GAP`/`AU_U_GAP` give `yhat_nm` its `w_qn_nm + w_qn_ag = 0.6043` share instead of the full
aggregate weight. So **P: `c` 83.30 → ≥ 92 %, and `MEAN(LIVE)` 90.6 → ≥ 93 %.**
⚠ **`c` is a LIVE comparator**, so KILL-2 applies in full: a REPRODUCED fall or a wrong-signed
rise reverts the step, and **the below-`H_FLOOR` adjudication ruled at §1.-176 may NOT be widened
to save it** — its only verdict line was deleted when STAGE B retired it, and it licenses nothing.

### 2.5 ⚠ ONE DETAIL THAT ONLY `var_c` HAS
`var_c` weights the mining leg by **`(1 - phi_fo)`, `phi_fo = 0.7`** (`aux_consumption.mod`,
`au_pac.mod:1682`) — a foreign-ownership adjustment no other target law carries. It matters **only
if** a `c_hat` state is built, which §2.1 says it must not be. **Recorded so it is not "discovered"
later as a defect.**

---

## §3 SMALLER ITEMS, EACH INDEPENDENT
1. **`prices`' eqtags still omit `AU_S_GAP`, `AU_S_GAP_LAG`, `AU_PIBAR`**, so `pQ_nm` reports
   `s_gap_lag` **3.46 %** and `s_gap` **2.84 %** MISSING. They are not states STAGE B's C3 touched,
   which is why they were deliberately left. **~6 pp of `pQ_nm` for a one-line change** — but
   measure it, because `AU_S_GAP` mints exactly zero in the three blocks that carry it today.
2. **`c`'s `AU_U_GAP` at 7.89×** is the largest surviving ratio anywhere. It is only 0.11 % of the
   block, so it cannot move REPRODUCED much — but it is a *sign-correct 8× miss* and nobody has
   explained it.
3. **Check Y's `fiscal.m:36` hit** has been carried, unadjudicated, for three sessions.

## §4 WHAT IS **NOT** IN THIS STEP
⛔ **The `AU_Y_GAP → yhat_nm` SUBSTITUTION REMAINS.** STAGE B fixed the *distribution*; retiring
the substitution needs a genuine **non-mining market VA series** and is a `DATA:` question nobody
has scoped. **Do not claim it.**
⛔ **M4** (labour + nominal + FX: the VA deflator, `pi_m`, `a_n_rw`) is the next milestone after
this, per the standing programme §6 item 4.

---

## §5 HOW TO RUN IT
```
zsh dd_twin/run_block_check.sh <block> <tag>    # block -> build_joint -> Check B, <1 min
zsh dd_twin/run_step.sh <tag>                   # the full battery, ~15 min
python3 dd_twin/aux/regen_prod_h.py --validate  # the comparator's own control, MATLAB-free
```
⭑ **`build_joint` is IN the block loop deliberately** — Check B reads the JOINT model, so a block
run alone scores the PREVIOUS wiring and reports "no change" for a port that landed.
⭑ **A shared-file change means EVERY core block must be re-run before Check B is read.** After
STAGE B's core edit the four core blocks were re-run; reading Check B in between gave a **hybrid**.

## §6 THE TRAPS THESE TWO SESSIONS PAID FOR — read before touching anything
1. ⛔⛔ **PRESERVED SOURCES (`.ported`, `.amendment3`) PREDATE LATER WORK AND WILL REVERT IT.**
   `pe_eval_names.m` and `pilot_gate.m` are **shared by all six blocks**. They are **RECIPES, NOT
   DROP-INS** — every change to a shared file must be a targeted diff.
2. ⛔ **`pilot_gate.m`'s `llblocks` array is terminated by its LAST ROW (`}} };`).** Replacing that
   row with a `; ...` continuation silently swallows the next statement into the array.
3. ⛔ **A VERIFICATION STEP THAT FAILS FOR ITS OWN REASONS.** A cherrypick assert read
   `…/employment.inc`; `cherrypick` writes a **directory** of `.inc` fragments. It aborted the
   block **after** the port landed and the report token was written, and skipped `dbase.save`.
4. ⛔ **`kind` MUST BE READ, NOT ASSUMED** (`ib_m` is `dl`, forced), **the AR list is only the terms
   on `diff(<host>(-k))`**, and **a line-anchored parameter scan loses co-located assignments**.
5. ⛔ **`pprod()` IS THE WRONG OBJECT FOR A BELIEF COEFFICIENT.** Use `dd_twin/psat.m`, which reads
   the satellite. `pprod('a_ih_i')` returns the live 0 and silently re-creates the defect the `ih`
   port exists to fix.
6. ⭑⭑⭑ **CLASSIFY FROM THE EQUATION THE INSTRUMENT READS, NOT FROM THE NAME OR THE LIVE LAW.**
   Two states were marked `BLOCKED('M3')` on their **live** laws' dependencies while their
   **belief** laws read nothing unavailable. Same error as §1.-173(3), one law removed.
7. ⭑⭑⭑ **A CONTROL RUN INSIDE THE REFERENCE MODEL CAN ONLY FALSIFY HYPOTHESES THAT MODEL CAN
   EXPRESS.** A test perturbing four-sector weights inside *production's* companion "refuted" a
   cause that was really a law/weight **pairing** production never has. **That refutation was
   withdrawn.** Before trusting a negative result, ask whether the reference could have shown it.
8. ⚠ **The raw `.mod` byte hash and the model-OBJECT stamp are DIFFERENT ARTEFACTS.** Comparing
   them cost a precautionary 15-minute battery re-run (which then reproduced bit-identically).

## §7 NON-NEGOTIABLES
Production (`dynare/`) is **READ-ONLY and never re-run**. **Do NOT re-estimate during the port**
(§1.-136; that is M8). **Do NOT substitute an object for a missing one** — a missing object is a
`DATA:` blocker and the block stops. **Pre-register before editing** (P3.a), with a control that
runs BEFORE anything is scored — STAGE B's NC-M3B is the model to copy. Comparator bands are
WARNINGS; gate walls BLOCK. Mark claims `[stated]` / `[inferred]` / `[assumed-absent]`.
**Record a kill as fully as a landing, and report what got WORSE as prominently as what improved.**
**When a measurement refutes something you published, WITHDRAW IT IN THE RECORD.**
**Never commit, push, branch or stash unless the user asks.**
