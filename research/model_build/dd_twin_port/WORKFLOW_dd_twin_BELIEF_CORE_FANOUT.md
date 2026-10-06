# ⛔⛔ WORKFLOW — M2 by SHARED CORE + PARALLEL TARGET-LAW PORTS

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: 6bedf259de8e | repo-head: 70cbc41a | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-26 -->

**Executes M2 of `research/model_build/dd_twin_port/WORKFLOW_dd_twin_FULL_FIDELITY_PORT.md`. Does not supersede it.**
Answers the principal's question of 2026-08-26: *"is fixing mining the right next step? … do we
need a more parallel approach?"* — **no, and yes**, and §1 is the measurement that decides both.

---

## §1 THE MEASUREMENTS THIS WORKFLOW IS BUILT ON — all `[stated]`, all from this session

**(a) Block-by-block porting was measured failing TWICE** (register §1.-173(6)). The binv belief
vector was made substantially more like production's — `ib_hat` absent → **0.97×**, `u_gap`
1.92 → **1.16×**, `i_gap` 1.58 → **1.06×**, the accelerator's sign repaired — and **DEFECT went
25 → 29, TOTALGAP 99 → 102**. Across **three** distinct belief vectors, **not one** new DEFECT was
a leg of the block being ported.

**(b) The twin's companions were DIAGONAL**, so states added to them minted **exactly zero**
(§1.-173(4)) — §1.-97 explained mechanically. **A companion state carries weight only if it
PREDICTS the target's components.**

**(c) ⭑⭑⭑ THE SPLIT THAT SHAPES THIS WORKFLOW, and it corrects my own first framing.**
Production's six companions share 19 states, so **by COUNT the shared core is 88 %** of the belief
layer's state-slots. **BY WEIGHT IT IS 30 %**, and it swings wildly by block:

| block | shared-core weight | block-specific weight | where the weight is |
|---|---|---|---|
| `ib_m` | **0.8 %** | **99.2 %** | `ib_m_hat` 97.6 % |
| `c` | 17.8 % | **82.2 %** | `yh_ratio_hat` 61.8 %, `tau_PAYG_gap` 20.4 % |
| `n_nm` | 15.3 % | **84.7 %** | `dln_pop_bar` 54.7 %, `n_hat` 30.0 % |
| `ih` | 50.7 % | 49.3 % | `ih_hat` 49.3 % |
| `pQ_nm` | 66.2 % | 33.8 % | `piQ_hat` 11.1 % |
| `ib_nm` | **75.8 %** | 24.2 % | `ib_hat` 18.4 % |
| **all six** | **30.1 %** | **69.9 %** | |

⇒ **The core buys CONSISTENCY, not weight. Seventy per cent of the belief layer lives in each
block's OWN TARGET LAW** — `var_c`, `var_ib`, `var_ih`, `var_n`, `var_piQ`, `var_ib_m`. **That is
what fans out, and it is why "fix mining" was the wrong question**: mining is not a small job
because its core share is small, it is a **99.2 % target-law job**.

**(d) The target-law port is ALREADY PROVEN.** M2 Amendment 3 ported `var_ib` as an **EQUATION**
(not as loose components) and `ib_hat` went from **absent to 0.97× production**, `u_gap`
1.92 → 1.16×, `i_gap` 1.58 → 1.06×, and the accelerator's sign turned. **The pattern works; it is
the sequencing and the scoring that failed.**

**(e) Five core states are WEIGHTLESS, not blocked** — `ibar`, `pibar_us`, `pi_us_gap`, `piQ`,
`i_gap_lag` carry `|h| < 0.1 %` in **every** block. They are excluded by decision, on record.

---

## §2 THE THREE RULINGS THIS WORKFLOW ASSUMES  *(principal, 2026-08-26: "implement what you recommend")*

**R1 — PORT BY SEPARABLE SUBSYSTEM, NOT BY BLOCK.** The belief layer is genuinely separable:
production insulates it by construction (`au_pac.mod:2072`), its companions are standalone files
reading nothing live. The live model's **303-equation simultaneous core is NOT separable**
(§1.-171(6): a macro model is not a DAG), so piecemeal work there produces hybrids and must not be
IRF-scored.

**R2 — THE PORT IS SCORED ON CHECK B + CHECK C, NOT ON TOTALGAP.** §1(a) is the evidence: TOTALGAP
moved the wrong way while fidelity improved. **TOTALGAP is kept as a RECORDED regression number and
reported every step, but it does not gate.** ⛔ This is not a weakening — Check B is a *stricter*,
per-coefficient test against production's frozen literals, and it registered gains TOTALGAP inverted.

**R3 — "FAIL UNTIL DONE" GUARDS GET CHECK J's ADJUDICATION.** Every known defect carries an
`EXPECTED`/`OPEN` verdict naming the milestone that pays it, so **open work reads as EXPECTED and
only a NEW defect turns the guard red**. Nothing is suppressed: every EXPECTED row prints each run
with its reason. ✅ **Already implemented for Check B** (`belief_fidelity_verdicts.txt`), with both
controls demonstrated firing.

---

## §3 WHAT IS ALREADY BUILT AND VERIFIED — the fan-out rests on this, so it was proven by hand first

⭑ **A parallel fan-out over an UNPROVEN artefact is reckless**, so the shared core was built and
integrated once, by hand, before any of §4:

- **`dd_twin/aux/make_belief_core.py`** — GENERATES the core from `model_object.json` (the compiled
  production model). **Errors rather than emitting a default** for a missing parameter, because a
  silent default is how a wired-but-weightless channel is born.
- **`belief_core_decl.inc` / `_vals.inc` / `_eqns.inc`** — **12 states**, 33 parameters, every
  equation citing its `au_pac.mod` line, every excluded state naming the milestone that owns it.
- **`dd_twin/blocks/belief_core_dbase.m`** — builds a history for core states the dbase lacks, and
  **ASSERTS the result varies**, because a constant series mints a loading of exactly zero.
- ✅ **PROVEN on `dwelling.mod`**: compiles, estimates, mints, and the previously-diagonal companion
  now produces **six non-zero cross-state loadings** (`AU_Y_GAP` 0.332, `AU_I_GAP` 0.488,
  `AU_PI_GAP` 0.019, `AU_U_GAP` −0.028, `AU_G_GAP` 0.011, `AU_YHAT_US` 0.001).
- **`dd_twin/aux/check_belief_fidelity.py` (CHECK B)** — the acceptance test, ratcheted, 3 negative
  + 2 ratchet + 2 adjudication controls all demonstrated firing.

---

## §4 THE FAN-OUT — 5 blocks × 2 stages, and what may and may not run concurrently

⛔⛔ **THE HARD SERIALISATION, and it is not negotiable: ONE MATLAB AT A TIME.** Every block
compile, mint, pilot and battery contends for the same Dynare/MATLAB install and the same
`dd_twin/data/dbase_updated.mat`. **Two blocks building at once corrupt each other's dbase.**
⭑ **So the parallelism is in the READING and the WRITING, not in the RUNNING.**

**STAGE 1 — PARALLEL (read-only, no MATLAB, fully concurrent).** One agent per block, five at once.
Each produces a `PORT_SPEC_<block>.md` and **nothing else**:
| block | its target law | production `file:line` | weight it carries |
|---|---|---|---|
| `ib_m` | `var_ib_m` | `aux_business_inv_m.mod` | **99.2 %** |
| `c` | `var_c` | `aux_consumption.mod:277` | 82.2 % |
| `n_nm` | `var_n` | `aux_employment_nm.mod` | 84.7 % |
| `pQ_nm` | `var_piQ_hat` | `aux_pQ_nm.mod` | 33.8 % |
| `ih` | `var_ih` | `aux_housing_inv.mod` | 49.3 % |

Each spec must carry, and a spec missing any of these is rejected rather than used:
1. the target law **verbatim**, with `file:line`, and its parameters' **compiled** values;
2. the **unit bridge for every term, DERIVED** — ⚠ `rKB_hat` is `×uc_k_ss`, **never** `×100`
   (§1.-163), and getting that wrong is a 40× error;
3. the **belief-vs-live split**: which form the mint sees, which the joint model runs, and the
   **Zimic rename** that separates them (P49 measured consumption exploding to +3.35 % @Q60 when
   the belief target leaked into the live one);
4. the **cherrypick decision** for every new state — ⛔ *a state whose companion law is its only law
   MUST be cherrypicked or `aggregate()` silently resolves it exogenous-from-dbase and the channel
   is dead while every wall stays green*;
5. whether the state needs a **dbase history** (PAC's NLS reads a series for every `var_model`
   member) and how it is constructed;
6. `pe_eval_names.m` consequences — ⛔ **definitional series ONLY; an AR state must NOT be listed**
   even though it must be observed;
7. numbered predictions **including one that could kill the step**, and its kill clause.

**STAGE 2 — SERIAL (the builds).** Ordered **by weight, descending**: `ib_m` (99.2 %) → `n_nm`
(84.7 %) → `c` (82.2 %) → `ih` (49.3 %) → `pQ_nm` (33.8 %). Per block: wire → block compile+mint
→ **Check B** → record. **The pilot runs ONCE at the end of the stage, not per block** — the whole
point of R1 is to stop scoring hybrids.

**STAGE 3 — the single acceptance run.** Full battery once, all six blocks on the core. Check B is
the gate; TOTALGAP is **recorded and reported**, not gating (R2).

## §5 ACCEPTANCE
**Per block (Stage 2):** Check B's `REPRODUCED` for that block **rises**, sign agreement does not
fall, the ratchet accepts, guards V/T/X/L/R/S/C/B consistent on one tree.
**For M2 (Stage 3):** every block's target state present and within 2× of production; **mean
REPRODUCED ≥ 60 %** (from **7.2 %**); `ib_m/ib_m_hat`'s `EXPECTED` verdict **retired, not
restated**; TOTALGAP reported whatever it does.
⚠ **PREDICTED HERE SO IT CANNOT BE SPUN LATER: TOTALGAP WILL PROBABLY GET WORSE.** §1(a) measured
it twice, and §1.-173(6) gives the reason — **the twin's live speeds were ESTIMATED against a
weightless companion, so correcting the companion breaks a compensation that was doing real work.**
That is **§1.-136's own thesis**, and it means the score only recovers at re-estimation.

## §6 ⚖ THE ONE THING THIS WORKFLOW CANNOT SETTLE
§5's prediction says the port's own ruling — *port everything, re-estimate only at M8* — **makes the
score degrade monotonically until M8 by construction**. That is not an execution failure; it is a
consequence of the sequencing. ⭑ **Whether re-estimation opens per-phase instead of only at M8 is
the principal's, and it is the highest-value open question on the board.**

## §7 NON-NEGOTIABLES
Production (`dynare/`) is **READ-ONLY and never re-run**. **Do not re-estimate during the port.**
**Do not substitute an object for a missing one** — a missing object is a `DATA:` blocker and the
block stops. **One MATLAB at a time.** Mark claims `[stated]`/`[inferred]`/`[assumed-absent]`.
**Record a kill as fully as a landing; report what got WORSE as prominently as what improved.**
**Never commit, push, branch or stash unless the user asks.**
