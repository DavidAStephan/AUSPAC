# ⭐⭐⭐ THE PRODUCTION-READINESS RUN. THE PRINCIPAL HAS COMMISSIONED **G10 ITSELF**: TAKE THE TWIN AS FAR TOWARD PRODUCTION-READY AS ONE SESSION CAN, **IMPLEMENTING YOUR OWN RECOMMENDATIONS AS YOU GO, WITHOUT PAUSING FOR REVIEW.** THIS DRIVER DEFINES WHAT "PRODUCTION READY" *MEANS* AS AN EIGHT-PART CHECKABLE EXIT TEST, THEN RUNS A SEVEN-PHASE LADDER AGAINST IT.

<!-- repo-head: 57f3f734 (tree CLEAN, pushed) | twin: endo 330 (aux 65) | exo 115 | param 683
     REGIME=0 | COVERAGE 133/377 = 35.3 % | written: 2026-09-01 -->

**Invoke in a NEW session:** *"read and implement research/NEW_SESSION_PROMPT.md"*

---

# §A THE STANDING AUTHORIZATION — READ IT, AND READ ITS LIMITS

**The principal, 2026-09-01, verbatim:**

> *"write a promt.md file for a new session that goes as far as possible in making the twin
> version production ready. write into the instructions that it should implement as it
> recommends, without pausing for review, the workflow should be super long and detailed"*

**And the instruction that opened this day, also verbatim:**

> *"implement your recommendations then keep working on the next stage"*

## A.1 WHAT THIS LICENSES

1. **Decide and execute your own recommendations.** Where this driver recommends a course with
   its reasons, take it. Where you find better evidence, follow the evidence and **record the
   divergence with its ground** — a recommendation is not an order, and the principal has asked
   for judgement, not obedience.
2. **The three decisions that were "the principal's" as of the last driver are now YOURS**
   (§D PHASE 0). They were held back for want of a delegation; the delegation is now given.
3. **Commit + push per LANDED stage**, on the green state, register entry in the same commit,
   never force. This has been the standing pattern since 2026-08-31 and it continues.
4. **Run for the whole budget.** "As far as possible" means: keep going until context runs out,
   then rewrite this driver, update MEMORY, commit and push.

## A.2 ⛔⛔ WHAT IT DOES **NOT** LICENSE — and these are hard

- **`dynare/` IS READ-ONLY.** Production is the comparator. A finding *about* production is a
  finding; an edit to production is out of scope, full stop.
- **Closed items stay closed** (register §5): `theta_cost=0`, `lambda_hyst=0`, `kappa_nfa=0`,
  `beta_s_tot`, `lambda_rw_lvl`, `b_fill_n=0`, `a_to_stamp`, the imposed +1 PV restriction, the
  insulated belief VAR, the hand-rolled m=1 MCE recursion. `alpha_c_r=0` is load-bearing.
  `theta_dem` is LOCKED.
- **NEVER TUNE INTO A COMPARATOR BAND** (ruled 2026-08-18). Bands are warnings: re-verify,
  disclose, record why. They are not targets. ⚠ **This rule gets MORE dangerous under a
  no-review mandate, not less** — there is no reviewer to catch a number that was moved because
  it looked better. If you find yourself changing a coefficient so a comparator improves, stop
  and write the finding instead.
- **NEVER IMPOSE A STYLISED FACT AGAINST A SIGNIFICANT ESTIMATE**, and never the reverse either:
  a significant native estimate does **not** license overwriting a ported value, because
  **§1.-136 FULL FIDELITY FIRST is a standing ruling and the twin is a PORT, not a rival
  estimator** (§D PHASE 0, S0.3).
- **The sealed parity record** moves only as a register decision, with `--register=`, frozen from
  **ONE** battery set (traps 54/55).
- **No re-pinning a ratchet to make it pass.** A ratchet that fires is either fixed or adjudicated
  **with a reason in the pin**. "Adjudicated" never means "raised until it stops firing".

## A.3 ⭐⭐⭐ HOW "NO PAUSING" CHANGES THE STOPPING RULE — THE MOST IMPORTANT PARAGRAPH IN THIS FILE

The previous ladder had: *"STOP the ladder (write STOP_REPORT.md, commit, end)"* on a wall FAIL,
an unattributable PF abort, a broken PILOT identity, or an unpredicted sign flip. **That rule
existed to stop a bad change being shipped without a human seeing it.** The principal has now
said not to pause — so the rule must achieve the same safety a different way.

**THE ADAPTED RULE. A stage that trips a stopping condition is REVERTED, NOT SHIPPED — and the
ladder CONTINUES to the next stage.**

```
   trip a stopping condition
        -> revert THAT STAGE's edits (restore the files; the tree returns to the last green commit)
        -> re-run the block check to confirm the revert is clean
        -> write the stage up as a KILL, with the measurement that killed it
        -> commit the KILL RECORD (docs only, no model change)
        -> go to the next stage
```

⛔ **THE ONE CASE THAT STILL ENDS THE SESSION**: if the revert does **not** restore the green
state. That means something is happening you do not understand, and every further stage would
compound it. Then, and only then: write `STOP_REPORT.md`, commit, end.

⭐ **A kill is a deliverable.** §1.-201, §1.-239 and §1.-243 are all kills, and all three are
better records than the landings would have been. Under a no-review mandate the kill record is
the *only* thing standing between a bad idea and the repository — write it as carefully as you
would write a success.

## A.4 ⚠ AND THE DISCIPLINE THAT REPLACES THE REVIEWER

With nobody checking, the controls **are** the review. Non-negotiable, every stage:

- **A prereg BEFORE any model edit**: mechanism `[stated]`, predictions **with bands in the units
  the instrument actually reports**, kill clauses, and a control that must be **shown to FAIL**.
- ⭐ **Reason over ALL the legs you measured, not the one that suggested the hypothesis.** T16's
  P4 kill fired because the prereg argued from the leg the old collapse over-weighted and ignored
  a 37 % under-weight on a **negative** coefficient sitting in the same table. Two of seven
  predictions missed for reasons already present in my own measurements.
- ⭐ **Prefer a control that RE-DERIVES over one that asserts a typed value.** `C-T16b`
  re-derived thirteen coefficients from the compiled model every build and **caught its own
  author** in the block check. `8b-C5` parses a parameter out of the `.mod` instead of trusting a
  name typed in the `.m`. That shape survives staleness; a typed constant does not.
- ⭐ **BLOCK-CHECK BEFORE YOU SPEND A BATTERY.** Five defects in two sessions, each caught at two
  minutes for a twentieth of a battery's cost. **This is the single highest-return habit here.**

---

# §B WHAT "PRODUCTION READY" MEANS — THE EIGHT-PART EXIT TEST

⭐ **"As far as possible" is unbounded unless *done* is defined, so this driver defines it.** G10
is currently **PROVISIONAL** (§1.-234) with no stated criterion; that is the gap this section
closes. Everything in §D is ordered against these eight, and **PHASE 7 writes the evidence pack
that reports each one honestly — including the ones that are not met.**

| # | criterion | how it is checked | status at handover |
|---|---|---|---|
| **E1** | **GUARDS CLEAN.** Every guard in `run_guard_sweep.sh` either PASSES or carries an adjudicated verdict *with a reason* in its pin. No guard failing without a pin line; no guard outside automation. | `zsh dd_twin/aux/run_guard_sweep.sh` | ⚠ **U and W FAILING**, X 1 OPEN (`beta_ct`), Z 33 OPEN |
| **E2** | **BATTERY CLEAN.** 0 aborts across pilot / PF / RB3A / shock / phase-attribution / export / equivalence. | `zsh dd_twin/run_step.sh <TAG>` → `.done` | ⚠ **PF aborts** (phase-2 negative control) |
| **E3** | **WALLS PASS.** PILOT GATE ALL PASS; the three BGP walls; the nominal/magnitude walls. | pilot gate + coherence probe | ✅ (walls 0.0004/0.0072/0.0066) |
| **E4** | **EVERY LEG ATTRIBUTED.** No leg in the shock battery is UNATTRIBUTED: each is INSIDE, NEAR, CERT-NEGLIGIBLE, or attributed to a **named** unported block. | `parity/shock_battery_report.txt` | ⚠ **19 UNATTRIBUTED** |
| **E5** | **DEFECTS RULED.** Every `Check Z` OPEN DEFECT row is fixed or carries a written verdict. The ratchet is at ZERO by design, so each of the 33 needs one. | `check_equivalence.py` | ⚠ **33 OPEN** |
| **E6** | **COVERAGE STATED AND BOUNDED.** A defensible coverage number, **every** remaining row behind a NAMED blocker, and the objects-packet build order executed as far as the data allows. | `check_coverage.py` + the packet | 133/377 = 35.3 %; frontier fully adjudicated |
| **E7** | **REPRODUCIBLE.** A clean-checkout battery reproduces the shipped numbers. | the T1 clean-clone procedure (§1.-233) | last done at T1; **stale** |
| **E8** | **DOCUMENTED.** The RDP's twin sections agree with the compiled model. | Checks I / P / G / U | ✅ as of `4684a923` |

⛔ **DO NOT DECLARE G10 MET.** Even if all eight land, the *word* is the principal's — §1.-234
made it PROVISIONAL and only they can promote it. **Your job is to produce the evidence pack that
makes their decision a one-liner**, and to say plainly which criteria are met, which are not, and
what each unmet one would cost. **An honest "six of eight, and here is the price of the other
two" is the deliverable.** A claim of eight-of-eight that does not survive a re-run is worse than
useless.

---

# §C VERIFY THE STATE BEFORE YOU TOUCH ANYTHING

| | value | re-verify with |
|---|---|---|
| head | **`57f3f734`**, tree CLEAN, pushed. Before it: `4684a923` (driver) · `f2738333` (§1.-243 T16 STOP) · `e260fca1` | `git status && git log --oneline -6` |
| twin | `endo 330 (aux 65) \| exo 115 \| param 683`; **COVERAGE 133/377 = 35.3 %**, UNADJUDICATED 126 | `check_coverage`, `twin_model_object.json` |
| guards | **13 PASS + A GREEN + H PASS** (16 total), X 1 (`beta_ct`), Z 33 by design, **U FAIL + W FAIL deliberately** (PHASE 0 clears them) | `zsh dd_twin/aux/run_guard_sweep.sh` |
| walls | triple **0.0004 / 0.0072 / 0.0066** vs 0.013 / 0.022 / 0.020 — PASS | the coherence probe |
| ⚠ PF | **1 abort**: `PF PHASE-2 PROBE: FAIL`, a negative control that flipped. **Fully attributed** — see S0.2 | `dd_twin/probes/pf_phase2_report.txt` |
| the last two entries | **§1.-243** (T16 `pv_yh` + T17 + T18 scoping — a **STOP** commit) · **§1.-244** (U1 Check H + U2 the `AU_I10Y_GAP` reduction + U3 the knife-edge audit) | `research/open project issues.md` |
| ⭐ one run owed | `research/u1_2026-09-01/u2_i10y_park_probe.m` is **written and unrun** — one MATLAB run decides whether the −0.103 park is structural or a calibrated residual. Cheap; do it early | the probe |

**Read before planning:** `research/t16_2026-09-01/STOP_REPORT.md` (the T16 ask, and the P4 kill),
`research/u1_2026-09-01/FINDINGS_U1_U3.md` (Check H, the knife-edge audit, the `AU_I10Y_GAP`
reduction), `research/t9_2026-08-31/FINDINGS_T14_THE_OBJECTS_PACKET.md` (the build order and its
prices, **with the 2026-09-01 correction to §2.4 in place**).

---

# §D THE LADDER — SEVEN PHASES

⭐ **Order matters and is not arbitrary.** PHASE 0 clears a red state that every later measurement
would otherwise be taken against. PHASES 1–3 are cheap and unblock things. PHASE 4 is the
expensive one. PHASES 5–7 are the close-out. **If the budget runs short, a fully-executed PHASE
0–3 with an honest PHASE 7 pack is worth far more than a half-built PHASE 4.**

## PHASE 0 — CLEAR THE DECK (the three decisions, now yours)

### S0.1 ⭐⭐⭐ T16 / `pv_yh`: **KEEP IT.** Then re-pin U and re-freeze W.

**The recommendation, with its reasons, so you can overturn it if the evidence says otherwise:**

- It replaces a **measurably wrong** 7-state collapse with production's own 15-leg literal,
  re-derived to **4.9e-13** and re-checked at every build by `C-T16b`. The collapse mis-weighted
  `b_yhat_nm` **+46.4 %**, `b_i_gap`/`b_pi_au_gap` **+41.1 %**, `b_u_gap` **−37.3 %**, and could
  not see eleven states carrying **13.8 %** of the PV weight mass.
- The **cost** — and it is why the ladder stopped — is a **3.0 % deeper** monetary consumption
  trough (−1.299 → −1.339 @Q18), which fired P4's kill. **The kill's stated diagnosis
  ("mis-signed bridge") is refuted** by four controls (signs re-derived to 4.9e-13; `C-T16e`
  shown to fail on a 12th-decimal change; 0 sign flips; `WALL P1` sign true; SS exactly 0).
- The mechanism is understood: restoring `b_u_gap`'s weight (**negative** coefficient, so a
  tightening pushes the income PV further down) and adding `b_yhat_dw_gap` (6.6 % of mass) makes
  monetary policy transmit **more** completely. **A fuller income PV *should* transmit more.**
- §1.-136 FULL FIDELITY FIRST favours production's own numbers over a twin-local approximation.

⇒ **KEEP.** Then, and only then: re-pin **Check U** and re-freeze **Check W** from **ONE** battery
set with `--register=§1.-245`, in the same commit (traps 54/55). ⚠ Re-freeze from a battery with
**0 PF aborts** — so this step comes **after** S0.2.

### S0.2 THE PF PHASE-2 NEGATIVE CONTROL — fix a FALSE MESSAGE, change no verdict

`dd_twin/probes/pf_phase2_probe.m:344` prints, when the control does not fire:
*"The spiral healed silently (a model change?)"*. **That is a causal claim its own numbers
refute.** `pf_termpe` classifies on `min(|gObs−gR|,|gObs−gN|) < 0.45·|gN−gR|` ⇒ boundary
**2.8125e-03**; `AU_PQ`'s trend-off drift went **2.8205e-03 (ratio 1.0028, refused)** →
**2.7981e-03 (ratio 0.9949, accepted)**. **The drift moved 0.79 % and the threshold sits inside
that move.** The spiral did not heal; a knife-edge was crossed.

**Do:** rewrite that message so it reports the **margin** and instructs the reader that a distance
near 1.000 means *too close to call*, not *fixed*. ⛔ **Change no pass/fail logic and no verdict**
— `allpass = false` stays. This is a correction to a false statement, which is required
regardless of what anyone decides about the control. Then adjudicate the control's own margin in
the appropriate pin, with the arithmetic above as the reason.

⭐ Optional and recommended: have `pf_termpe` print its normalised distance into the *report* (it
already computes it — it printed `distance 0.995`), so the margin travels with the verdict on all
**20** host classifications, not just this one.

### S0.3 S9's THREE LEGS: **KEEP PORTED.** Record the divergence as a DISCLOSURE.

T17 established that `policy`'s inflation leg (t = +3.03), `mining` (t = 3.47, ported **z = +29.0**)
and `prices` (t = 2.71, z = +10.0) all have significant native estimates that reject their ported
values. **Do not re-estimate them.** The reasons:

- **The twin is a PORT of production, not a rival estimate of the Australian economy.** Its whole
  claim is that it reproduces production's structure in a dd/PF form. A twin that fits AU data
  better than production is not a better twin — it is a different model.
- **§1.-136 FULL FIDELITY FIRST** is a standing ruling and nothing in T17 overturns it.
- §1.-237's own lesson: **a closer leg is not fidelity** (`business_inv` reached 91.3 % by cutting
  its accelerator 26×). `mining`'s native speed is a **9.4× slower** error correction.
- T17's `z` is a **one-sample** statistic that ignores production's own estimation error, so it
  **overstates** every divergence.

⇒ **KEEP PORTED, and write the significance table into the RDP as a disclosed property of the
port** — "these three speeds are where production's calibration and the AU data disagree most" is
a genuine, publishable finding and costs nothing.

### S0.4 THE PHASE-0 BATTERY

One full battery on the state after S0.1–S0.3. **Target: 0 aborts** (E2). If PF still aborts for
a *different* reason, attribute it, and apply §A.3.

## PHASE 1 — GUARDS TO A DEFENSIBLE STATE (E1)

### S1.1 ⭐⭐ CHECK Z's **33 OPEN DEFECT** ROWS — adjudicate every one
The ratchet is at ZERO by design, so each row must be **fixed or ruled with a written reason**.
Work `dd_twin/aux/equivalence_pin.txt`. ⚠ Many are already one-line-explicable (they name a
`port item UP-<block>`); the job is to give each a verdict, not to make them go away. **A row you
cannot defend stays OPEN and is reported as OPEN in PHASE 7** — that is a legitimate outcome.

### S1.2 ⭐⭐⭐ RETRY `beta_ct` / **G24** — its precondition is now half-met
STAGE 8a retired the 7-state pv collapse, which was **one** of the two substitutes
`twin_structure_pin.txt` names on the other side of `c_hat`. ⚠ **The other is untouched**: the
estimated dd-trend `AU_HH_OCOR_L` standing in for de-drifted potential `ln_QN_cyc`. So the retry
may well fail again — **and a measured, attributed refusal is a perfectly good result** (§1.-201
is the precedent). Use the `AUSPAC_S7G_OFF` per-leg switch. Prereg it; the previous failure mode
was consumption **−27.64 % @Q60 still growing** with `tot_parking`'s no-shock baseline failing to
solve, through a fiscal loop with a **15.4×** amplifier — so the kill clause writes itself.

### S1.3 CLOSE THE AUTOMATION GAP THAT LET CHECK H GO DARK
`run_guard_sweep.sh` now holds the list in code. **Wire it into `run_step.sh`** so every battery
runs the full sweep and records it in the `.done` token. Consider adding the twin guards to
`.githooks/pre-commit` (it exists via `core.hooksPath` and currently runs nine **production-side**
checks). ⭐ The lesson generalises: **any list of checks that lives only in prose will shrink.**

## PHASE 2 — EVERY LEG ATTRIBUTED (E4)

### S2.1 THE **19 UNATTRIBUTED** SHOCK-BATTERY LEGS
`parity/shock_battery_report.txt`. For each: identify whether it is (a) an unported block —
attribute and name it; (b) an object mismatch — say which objects; (c) a genuine defect — add it
to Check Z's set with a reason. ⭐ **This is the highest-value cheap work in the ladder**: it is
the difference between *"the twin differs and we know why"* and *"the twin differs"*, and E4 is
the criterion a reviewer will look at first.

## PHASE 3 — THE DATA DECISION (the single largest coverage unlock)

### S3.1 ⭐⭐⭐ DOES AN AU NON-MINING VA DEFLATOR EXIST?
Build-order steps **2, 5 and 8** are **ONE data decision, not three modelling ones**
(`FINDINGS_T14` §5). Today `AU_PQ` — a **CPI** — stands in for a non-mining value-added deflator,
and that substitution alone caps the port near 40 %.

**Do the search before ruling.** ABS 5206.0 carries current-price **and** chain-volume gross value
added by industry; an implicit deflator is their ratio. `data/manual_data_quarterly.csv` is the
only source reaching 2026Q1 (CLAUDE.md), and builders read raw files while estimators read through
`get_series`.

- **If it is available** ⇒ build it, and steps 2/5/8 unlock (**~+24 rows**, the largest single
  move on the board). This is a `data/` change: full battery.
- **If it is not** ⇒ **RULE the substitution explicitly** — *"the twin will not carry a non-mining
  VA deflator; `AU_PQ` (a CPI) stands in, and the port is capped near 40 % in consequence"* — and
  write that into the register and PHASE 7's pack. ⭐ **A ruled cap is a production-ready
  property; an unruled one is a hole.**

## PHASE 4 — THE OBJECTS PACKET, IN ORDER (E6)

Each stage: prereg → block check → battery → register entry → commit. `FINDINGS_T14` §4 has the
greedy order and the per-step ceilings; **re-derive the closure rather than quoting it** (§1.-241
showed the arithmetic is self-consistent across a landing, which makes it a free regression test).

- **S4.1 `ln_Leff_cyc`** (+8, the largest single object) — ⛔ **adjudicated SUBST: the twin already
  has `AU_ELS_L`, a different object.** Building production's version puts **two disagreeing
  labour aggregates in one model** — the identical shape that made `supply.m`'s CONTROL L2-C1
  refuse `dln_k_nm`. **RULE IT FIRST** (the delegation now covers this): either the twin carries
  one labour aggregate or it carries two, and one of those is not a real option. **Expect a guard
  to refuse the port; if it does, that refusal is the deliverable.**
- **S4.2 `pQ_level_nm`** (+7) — gated on PHASE 3.
- **S4.3 `e_level`** (+10, the FX/commodity price-level chain head). ⚠ **The packet's prose was
  wrong and is corrected in place**: `PPPANCHOR = 1` is live, so the PPP leg reads
  `pQ_level_nm_cyc` (**SUBST** — does not count for reachability) and `pcm_aud_level` (absent).
  The available route is a **PARTIAL** with the PPP leg dropped — buildable today, and PARTIAL
  counts for reachability — **but it removes production's ONLY level anchor on a random-walk
  accumulator**, leaving the twin's nominal FX level with no long-run tie to relative prices.
  Prereg that explicitly, predict the level's drift, and give it a control that can fail.
- **S4.4 `pQ_level`** (+11) · **S4.5 `pi_m`** (+9) · **S4.6 `pQ_level_nm_cyc`** (+6) — the packet
  reaches **53.3 % at eight objects** and **59.4 % at twelve**. ⚠ **~36 rows are unlocked by no
  object at all**; say so in PHASE 7 rather than implying the port converges to 100 %.

## PHASE 5 — REPRODUCIBILITY (E7)

### S5.1 THE CLEAN-CHECKOUT BATTERY
Re-run the T1 procedure (§1.-233): clone the repo to a scratch path, run the full battery there,
and diff the tokens against the main tree's. ⚠ **T1 found a real defect doing this** — a hardcoded
`cd` made the "clean" battery silently run against the main tree, which is exactly what the leg
exists to catch. `run_step.sh` now derives its root from `$(dirname $0)/..`; **verify that still
holds** before trusting the result.

## PHASE 6 — DOCUMENTATION (E8)

### S6.1 THE RDP's TWIN SECTIONS vs THE COMPILED MODEL
Checks **I / P / G / U** all pass at handover — keep them there. ⚠ **The dimension sentence in
`S02_overview.tex` has been corrected FIVE times in three sessions** (317/252 → … → 330/265) and
**every time by a guard, never by the warning written beside it.** If PHASE 4 lands anything, it
will fire again; that is the guard working. Also fold in S0.3's significance table.

## PHASE 7 — THE G10 EVIDENCE PACK (the deliverable)

### S7.1 WRITE `research/g10_<date>/G10_EVIDENCE_PACK.md`
One section per **E1–E8**: the criterion, the measurement, **MET / NOT MET**, and for every unmet
one **what it would cost to meet**. Plus: the coverage number with its ceiling and the ~36 rows no
object unlocks; the ruled caps (PHASE 3, S4.1); the open defects that stayed open and why; and the
kills, as fully as the landings.

⛔ **Recommend, do not declare.** End with the one line the principal needs to answer, and make
sure a reader who disagrees with you can see exactly which measurement to check.

---

# §E PROTOCOL

**One stage at a time. ONE MATLAB AT A TIME** — every leg contends for the same Dynare install and
the same `dd_twin/data/dbase_updated.mat`. Batteries in the background, polling the `.done` token,
**ABORT lines first, then MTIMES** (trap 43: report mtimes are the only proof a gate ran).

**Any edit to `blocks/`, `data/`, `simulation/` or `twin_baseline`** ⇒ full battery + coherence
probe + `diff_legs` against a snapshot taken **BEFORE** the edit + the full guard sweep.
Measurement-only stages get a findings memo and no battery.

**Preserve at every landed commit:** PILOT ALL PASS; **PF 0 aborts** (this is the one PHASE 0
buys); the three walls; TOTALGAP/INSIDE at pin; the guard sweep with every failure adjudicated;
Z's set not growing unadjudicated; `X` justified.

**Every new document** opens with a `model-sha1` stamp (`python3 dynare/aux/model_facts.py --stamp`).

**At budget end:** rewrite this driver from the state you actually leave, update MEMORY, commit,
push. ⭐ **Leave the next session a driver whose §C is true** — the single most useful thing a
handover can do, and the thing most often got wrong.

---

# §F COMMANDS + TRAPS

```
zsh dd_twin/aux/run_guard_sweep.sh              # ⭐ THE canonical sweep — 16 guards, list in CODE
zsh dd_twin/run_block_check.sh <block> <TAG>    # ~2 min. DO THIS FIRST, ALWAYS.
zsh dd_twin/run_step.sh <TAG>                   # full battery ~25 min; poll dd_twin/<TAG>.done
matlab -batch "run('dd_twin/probes/run_bgp_coherence_probe.m')"    # walls 0.013/0.022/0.020
python3 dd_twin/aux/diff_legs.py <before.csv>   # snapshot equivalence_legs.csv BEFORE any edit
python3 dd_twin/aux/freeze_parity_record.py '--register=<entry>'
#   ⚠ SEALED: flip MANIFEST's `SEALED: yes` to `no`, freeze, then re-run --seal
python3 dynare/aux/check_paper_dims.py          # Check I after ANY dims move — it WILL fire
python3 dynare/aux/model_facts.py --stamp       # front matter for a new doc
```

**Traps** — `research/TRAPS_dd_twin.md`, **1–62**. The ones that have actually cost time:

- ⭐ **62 — a binary guard near its threshold reports a CAUSE it cannot see.** `pf_termpe` printed
  *"the spiral healed"* on a **0.79 %** move across a boundary it sat **0.28 %** from. **2 of 38
  twin guard margins are inside 5 %** (`U3_KNIFE_EDGE_AUDIT.txt`); the other is Check F's `n_nm`
  at 4.76 %, which will fire on the next landing that adds any frozen-state weight there.
- ⭐ **61 — a REFUSED leg's LAW can still be load-bearing.** `pi_m` is refused as a *regressor* of
  `pv_yh`, but `var_pi_m` is the only route by which two **written** legs get their weights.
- ⭐ **60 — `wave` relaxes lag edges; `blocker` does not.** They answer different questions
  (`make_coverage_inventory.py:85-93`). Inferring a graph cycle from two `blocker` strings naming
  each other produced a confident false claim while the `scc` column was empty throughout.
- ⭐ **59 — `diff_legs` prints the AFTER verdict, not a transition.** To count transitions, join
  the before/after CSVs on `(shock, leg)`.
- ⭐ **NEW, 2026-09-01 — the `.m`/`.mod` replication rule (run-rule 8) fails ONE FILE AT A TIME.**
  BGP2 moved `AU_KM_L`'s re-trend rate in `mining.mod` and left `mining.m`'s history on the old
  one; the residual `(au_g_km − au_g_y)/100 = −0.0020026` sat visibly in every PF Newton
  diagnostic for a day. **When you change a constant in a `.mod`, grep the `.m` for it in the
  same edit** — and prefer a control that *parses the value out of the `.mod`* (`8b-C5`).
- **58** a guard that refuses your port **is the finding**. **56** build regexes by
  CONCATENATION, never `sprintf`. **42** a name grep is not a disproof — read both equations.
  **40** two unit classes, every bridge **visible**. **35/41** a block compiles against its OWN
  `.mod`. **11** write a zero OUT when both objects exist. **54/55** freeze from ONE battery set.
  **43** report mtimes are the only proof a gate ran.

---

# §G NON-NEGOTIABLES

Mark every claim `[stated]` / `[inferred]` / `[assumed-absent]`, and **do not let an inference
wear a measurement's confidence** — U1 upgraded a three-piece `[inferred]` to a `git log -S`
measurement and the measurement said something sharper.

⭐ **A guard firing on your change is the guard WORKING.** Read it, adjudicate it in the pin **with
a reason**, never silence it. ⚠ **And read it sceptically**: a probe printed *"the spiral healed
silently"* while its own numbers said the opposite.

⭐ **Correct your own errors in place and keep the wrong version visible.** The most useful records
of the last two sessions are a units error, a false cycle claim, a false blocker premise and a
fired kill clause — each kept with its refutation beside it. **Under a no-review mandate this is
not humility, it is the audit trail.**

⭐ **Adjudicate a zero in the pass that introduces it.** ⭐ **An adjudication that is a CONTROL
beats one that is a promise** — a control cannot go stale silently.

**The one thing that would waste this session:** shipping a coverage number, or a G10 claim, that
a re-run does not reproduce. **Everything above is in service of that not happening.**
