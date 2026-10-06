# ⛔⛔ RUN-TO-COMPLETION DRIVER — M2, THE BELIEF LAYER: 137 of the twin's 300 parameters, and the machine already proves it can be done

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: 6bedf259de8e (VERIFY with `git hash-object dd_twin/model/consumption_joint.mod` BEFORE anything) | repo-head: see §1 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-25 -->

**Invoke:** *"read and implement research/sessions_archive/NEXT_SESSION_dd_twin_M2_BELIEF.md"*

⭑⭑⭑ **THE STANDING PROGRAMME IS `research/model_build/dd_twin_port/WORKFLOW_dd_twin_FULL_FIDELITY_PORT.md`. READ IT FIRST —
this driver executes its §5 (Phase 2 / milestone M2) and nothing else.** The workflow carries the
mandate, the acceptance criterion, the remaining phases M3–M8, the risk register and the
non-negotiables. **This document does not restate them; it does not supersede them.**
Then read **`research/open project issues.md` §1.-166 … §1.-172**, and the three memos this milestone
rests on: `FINDINGS_SOLVER_FLOOR.md`, and (for what NOT to redo) `FINDINGS_TRADE_PRICE.md` +
`SCOPING_P72_TRADE_PRICE.md`.

---

## §0 THE MANDATE AND THE STANDING AUTHORITY

**Principal's ruling (§1.-170):** *"just make it so that we are trying to port the entire production
model in full"*, restoring §1.-136: *"a properly working model in the new dd form/PF solver that
recreated production model first, then we re-estimated as we go."*

**The criterion this milestone is judged by:** *an attribution that excuses a leg on grounds that no
longer hold does not make the twin match — it hides a live IRF gap. Make the measurement STRICTER
and the gap VISIBLE.*

⭑ **STANDING AUTHORITY — DO NOT STALL.** You MAY, unasked: (a) make a measurement stricter,
(b) apply already-ruled doctrine, (c) restate a wall onto the object the model imposes **at the same
tolerance**, (d) scope a step down **with the omission named**, and (e) **restate a ledger row that a
landed port PAID** (§1.-170's doctrine makes this routine, not exceptional).
⛔ **You MAY NOT, without the principal:** widen a wall, move a band, **change what a tier SCORES
on**, grant a licence, re-baseline the parity record, **re-estimate anything** (§1.-136 — that is
phase two), or **commit/push**.

## §1 STATE — verify every line of this before trusting it

- Twin **`6bedf259de8e`**, unchanged since P67D. Production **`81152876…`**, READ-ONLY, never re-run.
- Repo head **`70cbc41a`** (M1). ⚠ **THE TREE IS DIRTY AND UNCOMMITTED**: the P1.5 solver-floor
  deliverables (`dd_twin/probes/solver_floor_probe.m` + runner + report, `dd_twin/solver_floor.log`,
  `FINDINGS_SOLVER_FLOOR.md`), the workflow update and register §1.-172. **Confirm with the principal
  whether to commit before starting.**
- `TOTALGAP` **99** = DEFECT **25** + ATTRIBUTED-UNPORTED **74**. INSIDE 12. **ATTRIBUTED-LEDGER 0 —
  there are ZERO RATIFIED rows and DONE has no residue escape hatch.**
- **COVERAGE 26/377 = 6.9 %** (`relation=PORT`), + SUBST 15, PARTIAL 12, **UNADJUDICATED 324**.
- Guards **V/T/X/L/R/S/C all PASS**; Check Z **FAIL (25)** *by design*; `CONTROLS: ALL FIRE`.
- ⚠ Check W fails **pre-existing** on `tot_parking`'s T7 (§1.-103/-157) and `rb3a`'s banner (§1.-108).

## §2 ⭑⭑⭑ THE LESSONS THAT COST THIS LADDER MOST — read before touching anything

**(A) A GREEN TOKEN SET IS NOT EVIDENCE.** P68 pass 3 was fully green and completely inert.
**(B) A TWIN OBJECT IS NOT PRODUCTION'S OBJECT — and it can be production's object MINUS ONE TERM**
(§1.-169: `s_bar` was three equations and a `@#define` past where the driver stopped reading).
**(C) SOURCE OF THE RESPONSE IS NOT SOURCE OF THE DISCREPANCY** (§1.-168).
**(D) A LEG THAT IMPROVES BECAUSE ANOTHER LEG WENT WRONG IS NOT AN IMPROVEMENT** (§1.-169(5)).
**(E) A CONTROL THAT ENCODES A HYPOTHESIS IS NOT A CONTROL** (§1.-169(9)) — and **a control that
cannot be seen failing proves nothing** (§1.-56). Fire every one.
**(F) ⭑⭑⭑ NEW AT M0/M1/P1.5, three in one day, all mine: A LICENCE EDIT THAT WIDENS LOOKS IDENTICAL
TO ONE THAT NARROWS UNTIL A NUMBER MOVES** (§1.-170(7)); **A PARSER THAT DROPS ROWS QUIETLY IS WORSE
THAN ONE THAT FAILS** (§1.-171(2)/(5) — 18 twin equations and the entire belief layer, both silently);
**A DESIGN CAN ASK FOR SOMETHING THE PROJECT'S OWN RULES FORBID** (§1.-172(1)).
⭑ **The common thread: RE-RUN AND READ THE NUMBERS, INCLUDING THE ONES YOU EXPECTED.**

## §3 THE WORK — M2, and it is the best-conditioned milestone on the board

### 3.0 WHY THIS IS THE NEXT MILESTONE AND NOT A LATER ONE
**137 of the twin's 300 parameters are `MINTED`** — its own **diagonal AR(1)** belief companions,
where production runs an **estimated 23–24-state gap-space VAR** (`au_pac.mod:2072` onward). §1.-97
measured that **every cross-state h in the twin is exactly zero**. That is 46 % of the twin's
parameters being a structurally different object, and it is why all six `pac_expectation_*` rows in
`coverage_inventory.csv` are `SUBST`.
⭑ **It goes EARLY because every re-mint changes every IRF at once** — doing it after the block ports
would invalidate every acceptance test taken before it.

### 3.1 ⭑⭑⭑ THE PRECONDITION IS ALREADY PAID, AND THIS IS THE WHOLE REASON M2 IS TRACTABLE
`dd_twin/gates/pilot_gate_report.txt`, `[stated]`:

```
WALL 5   ll component vs the frozen h_pac_c_* literals in dynare/au_pac.mod:
         matched 24 of 24 frozen literals (bijection required) : true
         worst |diff| = 4.716e-17   (wall 1e-12, a BIT-LEVEL claim)
WALL 5b  business_inv_nm 23/23 6.939e-17 · housing_inv 21/21 4.667e-17
         employment_nm 22/22 4.705e-17 · pQ_nm 23/23 4.163e-17 · business_inv_m 23/23 4.597e-17
```

**Fed production's own companions, the twin's dd minting machinery returns production's frozen
h-vectors BIT FOR BIT, on all six blocks.** ⭑ **So M2 is a WIRING change, not a research problem:
the machine already produces the right numbers and is being fed the wrong inputs.**
⚠ **VERIFY THIS BEFORE BUILDING ON IT** — re-run the pilot gate. A gate report is not proof the gate
ran (§1.-2), and the reports carry no model hash.

### 3.2 STEP 1 — **THE CONSTRUCTIBILITY INVENTORY. DO THIS FIRST; IT MAY RE-ORDER THE MILESTONE.**
Production's belief VAR is 17 `b_*` state copies over **gap-space objects the twin does not
construct**: `yh_ratio_hat`, `u_gap`, `i_gap`, `yhat_nmk_gap`, `yhat_dw_gap`, `q_m_gap`, `s_gap`,
`b_yhat_us`, `b_g_gap`. **Inventory constructibility before writing any rule** — the
`CONSTRUCTIBILITY_INVENTORY.md` pattern (rule P47) is the template.
⛔⭑⭑⭑ **AND HERE IS THE COUPLING THAT MAY RE-ORDER M2 AND M3:** `yhat_nmk_gap` and `yhat_dw_gap` are
**non-market-services and dwellings VA gaps** — *the very industry objects `PD-1` was withdrawn over*
(§1.-170), and M3's content. **If the belief VAR cannot be ported without them, M3 comes first.**
**Answer that by READING, and record the answer either way.**
⚠ `coverage_inventory.csv`'s `reads` column already lists what each `b_*` equation needs — start
there rather than re-deriving it.

### 3.3 STEP 2 — **THE RULE THE INVENTORY EARNS.** Pre-register `DECISION_RULE_M2.md` per §5.
Port production's belief VAR (the `b_*` block) and **re-mint every companion from it** through the
existing Design II machinery. ⛔ **Port the ESTIMATED coefficients at production's compiled values —
do NOT re-estimate** (§1.-136; and porting an estimated belief layer is the same act as imposing a
target loading, not "tuning toward production" — the §1.-135 ruling).
**Acceptance, and it is already bit-level and already built:** `pilot_gate` **WALL 5/5b must pass on
the twin's OWN SHIPPED companions, with no hand-feeding, at `worst |diff| < 1e-12`.**

### 3.4 STEP 3 — **RETIRE WHAT THE PORT REPLACES.** The diagonal AR(1) companions and the `_design2`
scaffolding they required. Then **delete `UP-belief`, do not restate it** — and update
`coverage_map_pin.txt`: the six `pac_expectation_*` rows move `SUBST → PORT`, which is the first real
movement of the **COVERAGE ratchet** (26 → 32).

### 3.5 ⚠ WHAT M2 WILL DO TO THE SCORE, PREDICTED HERE SO IT CANNOT BE SPUN AFTERWARDS
**Every IRF moves at once.** Legs will get worse as well as better; `TOTALGAP` may rise. ⭑ **That is
not a failure — §1.-167(1) ruled that a tightening shows as a worse score, and §1.-169 is the worked
case of a port that pays three sign inversions and is still refused.** **Report what got worse as
prominently as what improved, and do not tune anything to recover a number.**

## §4 STANDING TRAPS
- **`pgrep -x MATLAB`** never matches — it is `MATLAB_maca64`. **One MATLAB at a time.**
- Background launches must be `nohup … &`; **confirm the log EXISTS before waiting on it.**
- **A new state must be CHERRYPICKED** or `aggregate()` resolves it exogenous-from-dbase and the
  channel is DEAD while every wall stays green. **Check S catches this — run it.**
- ⭑ **A residual injection is an EXACT re-solve ONLY if the injected path is a function of an
  EXOGENOUS** (§1.-169). `AU_PCOM_BAR`/`AU_DPCOM` qualify; `AU_PQ` does not. **Scan before relying.**
- ⭑ **`shock_base_of.m`'s `lr_AU_WDR_L` case NETS `gamma_x_w*dSG` out of `AU_X_O`** — any new term in
  `AU_X_O` contaminates the `eps_wdr` normalisation base unless netted there too.
- **`T7` reads −0.01630 against `|.| < 0.01` since P66** — ruled NOT a K1 (§1.-157). Expect it.
- **`rb3a_probe` has not solved since P67C** — NOT a K1 (§1.-163(7)).
- **Blocks run with CWD = their own directory; probes with CWD = `dd_twin/model/`**, called BY NAME.
- ⚠ **A per-block UNPORTED rise is EXPECTED when DEFECTs are paid** (§1.-167(1)).

## §5 PROTOCOL
Cumulative steps on an unsealed, uncommitted tree. Pre-register in
`research/model_build/dd_twin_port/dd_twin_irf_replication_2026-08-24/DECISION_RULE_M2.md`: the object derived from the
**compiled model** with `file:line` on both sides; the **§2(A) `/100`-cancellation check, run either
way and recorded**; the **coefficient arithmetic** (how much can this object possibly close?); the
**collateral scan** (what else does it touch, and in which direction?); numbered falsifiable
predictions **including one that could kill the step**; a falsification clause; kill clauses
**K1/K2/K4/K6**. Amendments **between passes, never after — and recorded in the artefact**.
**Run:** `zsh dd_twin/run_step.sh <tag>` (~15 min). **Judge by the tokens in `dd_twin/<tag>.done`,
never the exit code.** ⚠ **If the pilot aborts, every later token is STALE.** A probe alone needs only
its own `run_*.m` and its report token. Preserve evidence under `<tag>_step/` or `<tag>_killed/`.

## §6 GUARDS — all eight, on ONE tree, after every step
```
python3 dd_twin/aux/check_provenance.py        # V
python3 dd_twin/aux/check_twin_claims.py       # T
python3 dd_twin/aux/check_twin_structure.py    # X
python3 dd_twin/aux/check_ledger_freshness.py  # L
python3 dd_twin/aux/check_claim_names.py       # R
python3 dd_twin/aux/check_cherrypick.py        # S
python3 dd_twin/aux/check_coverage.py          # C  ⭑ NEW at M1 — the COVERAGE ratchet
python3 dd_twin/aux/check_equivalence.py       # Z  EXPECTED to FAIL on the open DEFECTs
python3 dd_twin/aux/check_equivalence.py --controls    # five controls; ALL must fire
python3 dynare/aux/check_prose_staleness.py --files <your new .md>   # G, on the lines you ADD
```
Limits, stated: **R** checks EXISTENCE not correctness. **C** verifies a mapping was ADJUDICATED, not
that it is RIGHT — **a wrong `PORT` line passes**, and only the block report's `1e-12` coefficient
assertion and the per-block IRF test catch that. **S** proves an equation SURVIVED, not that it is
correct. **L** matches PARAMETER NAMES — a ground stated in PROSE is invisible to it (§1.-170(5)).
**Z**'s DEFECT ratchet is at ZERO by design, so it FAILS while work is open: **read the count, not
the word.**

## §7 THE ACCEPTANCE TEST — use the PER-LEG floor, never one number
§1.-172 measured it: median **0.00768**, 90th pct **0.03463**, max **0.05800**, band `ln(1.07)` =
**0.06766**, 0 of 54 legs over. ⛔ **BUT the floor is 3–6× larger on PERMANENT shocks —
`eps_pibar_au` **0.0580 (86 % of the band)**, `eps_tot_perm` **0.0495 (73 %)** — and those two carry
**8 of the 25 DEFECTs**. On them an exact port must land within ≈**1.7 %**, not 7 %.
⭑ **Apply the floor PER LEG.** A single median licenses a leg whose own floor is 0.058; a single max
excuses 52 legs that deserve 0.008. Both hide a gap. ⚠ The floor is a **LOWER BOUND**: it excludes
the linearisation-point difference and PF-vs-backward, and four shocks are unmeasured.

## §8 AFTER M2 — the rest of the programme, so nothing is lost
Milestones and their tests live in the workflow §11; the phases in §5–§8. In brief:
**M3** supply + the three quasi-industries (`PD-1`'s content; constructs `yhat_nm`; deletes
`UP-yhat_nm`) · **M4** labour + nominal + FX (**brings the VA deflator, which unblocks `UP-pQ`'s
`theta_rer` AND §1.-169's `pQ_level_nm_cyc` half of the trade object**) · **M5** trade + financial +
fiscal + household (coverage ≥ 90 % of LIVE equations; **§1.-169's `s_bar` lands here with its
counterpart channels, and its P72 refusal is superseded by construction**) · **M6** full coverage,
every equation ported or `DATA:`-blocked with a **written search** · **M7** equivalence: every live
leg inside its own solver floor, parity record re-frozen · **M8** §1.-136's second phase,
re-estimation, opens.
⚠ **324 mappings in `coverage_inventory.csv` are UNADJUDICATED.** Adjudicating them **rides the block
ports** — each port's rule adds its own `coverage_map_pin.txt` lines — it is not a separate phase.
⚖ **Still the principal's:** §1.-84's common trend; the dwelling-investment and VA deflators (DATA);
whether tier 1 becomes T1b; the RER leg map; the foreign block.

## §9 NON-NEGOTIABLES
Production (`dynare/`) is **READ-ONLY and never re-run**. **Do NOT re-estimate during the port.**
**Do NOT substitute an object for a missing one** — that is what produced the model this programme is
repairing; a missing object is a `DATA:` blocker and the block **stops**. Comparator bands are
WARNINGS; gate walls BLOCK. Mark claims `[stated]` / `[inferred]` / `[assumed-absent]`.
**Record a kill as fully as a landing. Report what did NOT move, and what got WORSE, as prominently
as what did.** ⭑⭑⭑ **When a measurement refutes something you published, WITHDRAW IT IN THE RECORD** —
it has happened six times in five days, and twice this session to documents written the same day.
**Never commit, push, branch or stash unless the user asks.**
