# ⭐⭐⭐ THE PRINCIPAL HAS RULED: **OPTION B.** RE-POINT THE PF PHASE-2 NEGATIVE CONTROL AT WHAT IT MEANS, THEN RIDE THE CASCADE IT UNBLOCKS — E2, THE CHECK W RE-FREEZE, AND THREE PF EXHIBITS THAT HAVE NOT RUN SINCE 2026-09-01 01:19. IMPLEMENT AS YOU RECOMMEND, WITHOUT PAUSING FOR REVIEW.

<!-- repo-head: ad29a08c + this driver's own docs commit (tree CLEAN, pushed)
     twin: endo 330 (aux 65) | exo 115 | param 683 | mod_sha1 ef004854ab30
     REGIME=0 | COVERAGE 133/377 = 35.3 % | written: 2026-09-01 -->

**Invoke in a NEW session:** *"read and implement research/NEW_SESSION_PROMPT.md"*

---

# §A THE AUTHORIZATION

**The standing one, 2026-09-01, verbatim:**

> *"write a promt.md file for a new session that goes as far as possible in making the twin
> version production ready. write into the instructions that it should implement as it
> recommends, without pausing for review, the workflow should be super long and detailed"*

**And the NEW one, which is what this driver exists for — the principal, presented with a
three-option decision aid (A adjudicate / B re-point the control / C do nothing), verbatim:**

> *"implement B"*

## A.1 ⭐⭐⭐ WHAT THAT SPECIFICALLY LICENSES, BECAUSE IT IS A FENCE BEING OPENED

The previous session **refused** to touch this control and named the fence explicitly:
*"changing how it reports while the principal is deciding what its report means would prejudge
that decision"* (§1.-244(6)), and later *"⛔ change no pass/fail logic and no verdict —
`allpass = false` stays"* (§1.-245(5)). **That fence is now open, and only for this:**

**LICENSED:** re-pointing the PF phase-2 **negative control** from the binary proxy it currently
uses (*does `pf_termpe` throw?*) to a **direct, continuous measurement of the thing it means**
(*is `AU_PQ`'s trend-off drift still parked between the two BGP rates?*).

⛔ **NOT LICENSED, and the distinction is the single most important design point in this file:**

> **`pf_termpe`'s OWN 0.45 CLASSIFIER IS NOT BEING CHANGED. DO NOT TOUCH IT.**

That classifier decides whether `PE*` can be safely pinned for a host — it is a **live safety
assert on the terminal condition**, it protects every forward number the twin reports, and it is
doing its job correctly. What is wrong is not the classifier; it is that a **separate negative
control** has been using the classifier's exception as a **proxy** for a question the classifier
was never asked. **Change the control. Leave the classifier alone.**

⭐ **This makes the change far narrower than "change a control's pass/fail logic" sounds.** Say so
in the register entry, because a future reader will otherwise think a safety wall was moved.

## A.2 THE STANDING FENCES, UNCHANGED

- **⛔ `dynare/` IS READ-ONLY.** A finding *about* production is a finding; an edit is out of scope.
- **Closed items stay closed** (register §5). `theta_dem` is LOCKED. `alpha_c_r=0` is load-bearing.
- **NEVER TUNE INTO A COMPARATOR BAND.** ⚠ **This is the live hazard in THIS stage** — see §D S1.3,
  where the band is *derived and pre-registered* precisely so it cannot be tuned.
- **NEVER impose a stylised fact against a significant estimate**, and **never the reverse**: a
  significant native estimate does not license overwriting a ported value (§1.-136).
- **A stage that trips a stopping condition is REVERTED, NOT SHIPPED — and the ladder CONTINUES.**
  ⛔ The one case that still ends the session: **the revert does not restore the green state.**

## A.3 THE FOUR HABITS THAT PAID OFF LAST SESSION — USE ALL FOUR

1. **⭐⭐⭐ REASON OVER ALL THE LEGS, NOT THE ONE THAT SUGGESTED THE HYPOTHESIS.** The `beta_ct`
   retry looked like a large clean win on `monetary_irf` alone (magnitude **7.8× closer**,
   reversion restored) and the full battery showed **+10 sign misses and two broken ratchets**.
   **Judging on the motivating exercise would have shipped a regression.**
2. **⭐⭐⭐ PREFER A PROBE SWITCH TO AN EDIT.** A switch has **nothing to revert**, so there is no
   window in which a bad configuration exists on disk.
3. **⭐⭐ RUN THE CONTROL BEFORE YOU BELIEVE THE RESULT.** Twice last session a control refuted the
   agent's own first reading, each time for minutes of cost.
4. **⭐⭐ CHECK THE DRIVER'S PREMISES BEFORE EXECUTING THEM — THAT IS THE WORK.** Three of the last
   driver's premises were false. **This file's premises are stated in §B with their measurements
   so you can falsify them in ten minutes. Do that first.**

---

# §B THE DECISION, AND EVERY NUMBER YOU NEED TO CHECK IT

**You do not need the previous session's context. Everything is here.**

## B.1 WHAT THE CONTROL IS FOR

On the **trend-OFF** no-shock path the twin runs an **unanchored disinflation spiral** — the
mining capacity chain's mechanical drag feeds slack while the adaptive `PIBAR` follows realized
inflation down. In consequence `AU_PQ`'s price-target drift sits **parked between** the twin's
real BGP rate (`gR = 0`, from `AU_ELS_L`) and its nominal one (`gN = gR + au_pi_ss/100 =
6.25e-03`). That pathology is **ruled and known** (§1.-225(3)); the trend-off terminal-PE
derivation was **retired** because of it, and the trend-ON one is the twin's live terminal
condition.

**The control is a NEGATIVE control on that retirement** (§1.-56: *a control that does not visibly
fail proves nothing*). Its own words, in `pf_phase2_probe.m`:

> *"The retired derivation is run and must STILL FAIL with the classification error… If it ever
> PASSES, the spiral healed silently — almost certainly a model change — and that must be
> attributed before P1-class results are trusted, so `allpass` goes false."*

## B.2 THE DEFECT: THE CONTROL MEASURES A PROXY, AND THE PROXY HAS COME APART FROM THE INTENT

Two different questions have been treated as one:

| | question | current answer |
|---|---|---|
| **Q1** — what the control TESTS | *does `pf_termpe` refuse to classify `AU_PQ`?* | **NO** (as of T16) |
| **Q2** — what the control MEANS | *is the disinflation spiral still present?* | **YES, unmistakably** |

`pf_termpe` classifies on `min(|gObs−gR|, |gObs−gN|) < 0.45·|gN−gR|`. Write
**`p = (gObs − gR)/(gN − gR)`**, the drift's normalised position from real to nominal. The
classifier **refuses** exactly when `p ∈ [0.45, 0.55]`.

| | `gObs` | **p** | classifier |
|---|---|---|---|
| pre-T16 | 2.8205e-03 | **0.45128** | refuses ⇒ control fires ✅ |
| post-T16 (today) | 2.7981e-03 | **0.44770** | accepts ⇒ control "fails" ⛔ |

**The drift moved 0.79 %. `p` crossed the edge by 0.0023 — 0.23 % of the gap.**

## B.3 ⭐⭐⭐ AND THE SAME RUN SETTLES Q2 BEYOND ARGUMENT

The other five PAC hosts, on the **same trend-off path**, in the **same units**:

| host | `p` |
|---|---|
| AU_N | 0.00085 |
| AU_IB_M | 0.00000 |
| AU_IH | 0.00634 |
| AU_IB_NM | 0.03091 |
| AU_HH_COR | 0.04135 |
| **AU_PQ** | **0.44771** |

**Every converged host sits within 4.2 % of a BGP rate. `AU_PQ` sits at 44.8 % — 10.8× the
largest of them, and dead centre between the two.** The spiral has not healed. The control is
raising a **false alarm against its own stated purpose**, and its printed narration
(*"The spiral healed silently (a model change?)"* — since corrected) was a causal claim its own
numbers refute.

## B.4 WHY **B** AND NOT **A**

Option A was *"adjudicate the flip and set `allpass` true"*. It was rejected, and the reason is
worth carrying:

- Under **A**, E2 clears because a live alarm is **waived**. That is close to silencing a guard,
  which §G forbids, and the binary proxy stays in place to flip again on noise.
- Under **B**, E2 clears because the control is **satisfied on its merits** — measured directly,
  the spiral **is** present, so a control that tests the spiral **passes**.

⭐ **B does not require anyone to dismiss anything.** That is the whole argument.

---

# §C VERIFY THE STATE BEFORE YOU TOUCH ANYTHING

| | value | re-verify with |
|---|---|---|
| head | **`ad29a08c`** plus this driver's own docs commit — expect HEAD one ahead of that hash and nothing else. Tree CLEAN, pushed. Substantive: `6ff000cd` (coherence probe into the battery) · `9b732ed8` (§1.-247 E7 + the pack) · `e44e6a8d` (§1.-246 the G24 kill) · `58bef9e3` (§1.-245) | `git status && git log --oneline -6` |
| twin | `endo 330 (aux 65) \| exo 115 \| param 683 \| mod_sha1 ef004854ab30`; **COVERAGE 133/377 = 35.3 %** | `check_coverage` |
| guards | **17.** 13 PASS + **A** GREEN + **H** PASS + **Q** PASS; **X** 1 OPEN (`beta_ct`); **Z** FAIL 33 (all pinned OPEN by design, all notes TRUE as of Check Q); **U** PASS; **W** FAIL (§D PHASE 2 clears it) | `zsh dd_twin/aux/run_guard_sweep.sh` |
| walls | **0.0004 / 0.0072 / 0.0066** vs 0.013 / 0.022 / 0.020 — PASS, re-run on this exact state. ⭐ The coherence probe is **now inside `run_step.sh`** (it was in no automated path at all) — ⚠ **your battery is the FIRST to exercise that**; check `<TAG>_coherence.log` | the probe |
| ⚠ PF | **1 abort**, `PF PHASE-2 PROBE: FAIL` — **the object of this session** | `dd_twin/probes/pf_phase2_report.txt` |
| G10 | **E1 ✅ · E2 ⛔ · E3 ✅ · E4 ⚠ substance · E5 ✅ · E6 ⚠ partial · E7 ✅ · E8 ✅ — six of eight** | `research/g10_2026-09-01/G10_EVIDENCE_PACK.md` |
| last entries | **§1.-245** (PHASE 0-3) · **§1.-246** (the G24 kill) · **§1.-247** (E7 + the pack) | `research/open project issues.md` |

**Read before planning:** `research/g10_2026-09-01/G10_EVIDENCE_PACK.md` §2 (E2, and what the
abort actually costs) — that is the whole background for PHASE 1. Everything else is optional.

⛔ **DO NOT DECLARE G10 MET.** §1.-234 made it PROVISIONAL and the word is the principal's, who
has been told it is six of eight. **Your job is to make it seven and keep the pack true.**

---

# §D THE LADDER

## PHASE 1 — ⭐⭐⭐ IMPLEMENT B

### S1.1 THE DESIGN, AND ITS ONE HARD BOUNDARY

**Change ONLY the negative control in `dd_twin/probes/pf_phase2_probe.m:360-369`.** It currently
reads (the S0.2 comment elided):

```matlab
ctrlFired = false; ctrlMsg = ''; dFPH = [];
try
    [~, dFPH] = pf_solve_fp(2*T, aH, pstarOptH, binfo, FP_TOL, FP_MAX);
catch MEH
    ctrlFired = contains(MEH.message, 'near NEITHER');   %  <-- THE PROXY
    ctrlMsg   = MEH.message;
end
```

⛔ **`dd_twin/model/pf_termpe.m`'s 0.45 classifier is NOT to be touched.** It is a live safety
assert protecting every forward number the twin reports, and it is behaving correctly. If you find
yourself editing `pf_termpe`'s `if ~(min(...) < 0.45*gap)` line or its `error(...)`, **stop — you
have misread the authorization** (§A.1).

**The one exception, and it is purely additive:** `pf_termpe`'s `tbl` already returns `dist` (the
distance normalised to the 0.45 wall) and `cls`. **Add `p` — the raw normalised position from
`gR` to `gN` — as a new field**, because reconstructing it from `dist` requires knowing which side
the host fell on (`p = dist*0.45` if `cls=='REAL'`, else `1 − dist*0.45`) and a caller doing that
arithmetic will eventually get it wrong. ⚠ `pf_termpe`'s own header warns that its `tbl`
initialiser **must carry every field the assignment sets**, or MATLAB refuses with *"Subscripted
assignment between dissimilar structures"* — that is exactly how `g_tail`/`mode` failed on their
first run. `pf_solve_fp` already returns the table as `d.termpe_tbl`.

### S1.2 WHAT THE CONTROL SHOULD ASSERT

**The spiral is PRESENT for a host iff its drift is near NEITHER BGP rate**, i.e.
**`p ∈ [PLO, PHI]`**. The control passes when `AU_PQ`'s spiral is **PRESENT**, and fails —
`allpass = false`, as now — when it is **ABSENT**, which is the genuine "healed silently" event
the control was built to catch.

⭐ **Keep the exception path too.** If `pf_termpe` *does* throw `near NEITHER`, that is also the
spiral present, and it must still count. The new test is a **superset** of the old one, not a
replacement — write it so that either route satisfies the control, and **report which route
fired**, because a change in the route is itself information.

### S1.3 ⚠⚠ THE BAND — DERIVED AND PRE-REGISTERED, BECAUSE THIS IS WHERE TUNING WOULD ENTER

**⛔ THIS IS THE ONE PLACE IN THIS SESSION WHERE YOU COULD TUNE TO A SCOREBOARD WITHOUT NOTICING.**
Picking a band after seeing that `p = 0.4477` passes it is exactly the failure CLAUDE.md names.
So the band is **fixed here, in advance, with its derivation**, and you are to use it:

> **`PLO = 0.15`, `PHI = 0.85`.**

**The derivation, from the measurement in §B.3 and nothing else:** on the trend-off path the five
hosts that *have* converged to a BGP rate sit at `p ≤ 0.04135`. **`0.15` is 3.6× the largest of
them** — comfortably above the observed "converged" scale, so a host would have to move a long way
toward a rate before this control called the spiral gone. It is **not** derived from `AU_PQ`.

**The headroom this buys, and it is the point of the whole exercise:**

| | margin to the nearest edge |
|---|---|
| old (classifier's 0.45 edge) | **0.0023** |
| new (`PLO = 0.15`) | **0.2977** |
| improvement | **130×** |

⚠ **DO NOT re-derive this band from the run you are testing.** A threshold derived each run from
the thing it tests can be defeated by a global drift and would never fire. Fix it, pin it, and
**print the margin every run** so the next marginal move is visible *before* it crosses — that is
what §1.-228 did for `pf_termpe`'s own instrumentation and it is why the current knife-edge was
catchable at all.

⭐ **If you conclude a different band is better, you may — but state its derivation, state it
BEFORE running, and record why you overturned this one.** What you may not do is choose it after
seeing which one passes.

### S1.4 THE CONTROL THAT MUST BE SHOWN TO FAIL

**Make the band test a PURE FUNCTION with its own self-test that runs every time**, in the shape
`check_pin_freshness.py --selftest` and CONTROL `8b-C5` use — a control that re-derives beats one
that asserts a typed value, and a control that cannot be seen to fail proves nothing.

Minimum four controls, all printed into the report:

| | control | must |
|---|---|---|
| **C-B1** | a synthetic `p = 0.02` (converged, the observed scale of the other five hosts) | classify **ABSENT** ⇒ the control would FAIL |
| **C-B2** | a synthetic `p = 0.45` | classify **PRESENT** ⇒ the control would PASS |
| **C-B3** | a synthetic `p = 0.98` (converged to the NOMINAL rate) | classify **ABSENT** — the band is two-sided and the upper edge is untested by today's data |
| **C-B4** | the live `AU_PQ` `p` re-derived from `d.termpe_tbl` agrees with `gObs`, `gR`, `gN` read from the same table to < 1e-12 | catch a units or side-of-the-gap error in the new field |

⭐ **C-B3 matters more than it looks.** Today's data only ever exercises the lower edge. An
untested upper edge is where a sign or a `1−p` slip would hide.

### S1.5 THE PREREG — WRITE IT BEFORE ANY EDIT

`research/<topic>_<date>/PREREG_B_SPIRAL_CONTROL.md`, with a `model-sha1` stamp. Predictions with
bands **in the units the instrument reports**, kill clauses, and the controls above. Suggested
predictions, to be scored honestly afterwards:

| # | prediction | band |
|---|---|---|
| P1 | `AU_PQ`'s live `p` is **0.4477 ± 0.002** | the number this driver is built on — **if it is not, §B is stale and STOP and re-read** |
| P2 | the other five hosts sit at `p ≤ 0.05` | §B.3 |
| P3 | the control reports **PRESENT** and `PF PHASE-2 PROBE: PASS` | the whole point |
| P4 | **⛔ KILL:** no other phase-2 leg's verdict moves — LEG B, LEG C, the walled ladder, the staged attribution rows | this is a REPORTING change to one control; if a *solve* moved, something else happened |
| P5 | `diff_legs` **136 legs IDENTICAL** | nothing in the backward regime is touched |
| P6 | dims **unchanged** at `endo 330 / aux 65 / exo 115 / param 683` | no variable, no parameter |

⚠ **P4 is the real kill clause.** A control's verdict changing is intended; anything else changing
is not.

### S1.6 BLOCK-CHECK, THEN THE BATTERY

⚠ **The phase-2 probe is not exercised by a block check** — it needs the PF battery. So:

1. `matlab -batch "run('dd_twin/probes/run_pf_battery.m')"` alone first (~15 min) to see the
   control's verdict and the four self-test controls **before** spending a full battery.
2. ⚠ **Expect `run_pf_battery` to run FURTHER than it has since T16.** If the control passes,
   `pf_monetary_irf`, `pf_e2_e3` and `pf_gates_twin` will execute for the first time since
   **2026-09-01 01:19** — see PHASE 2, and read it **before** you run, because their results are
   likely to surprise you and must not be misattributed to this change.
3. Then the full battery, `zsh dd_twin/run_step.sh <TAG>`.

## PHASE 2 — ⭐⭐ THE CASCADE, AND THE TRAP INSIDE IT

### S2.1 THREE EXHIBITS RUN AGAIN — AND THEIR STANDING TOKENS DESCRIBE A PRE-T16 MODEL

`pf_monetary_irf.m:30` asserts `PF PHASE-2 PROBE: PASS` as its own precondition and **refuses to
run otherwise**, taking `pf_e2_e3` and `pf_gates_twin` with it. Since T16 those three have not run
at all: across **T16A, U1A, G0A and CLEAN2** their `.done` tokens printed **unchanged**, from
files last written at **01:18-01:19**.

⛔⛔ **THE TRAP, AND IT IS THE MOST LIKELY WAY THIS SESSION GOES WRONG.** The standing token reads:

> `parity/pf_monetary_irf_report.txt   DIRECTION leg failed, which is a REGRESSION (8 of 8 legs also outside the band)`

**That claim is about a model that has since moved 115 of 136 legs** (T16's `pv_yh` landing).
When these three run, their numbers **will** have changed.

- ⛔ **DO NOT attribute their movement to PHASE 1.** PHASE 1 changes a control's verdict, nothing a
  solve reads. The movement is **T16's**, arriving late because the exhibits were blocked.
- ⭐ **Take a BEFORE snapshot of all three reports (`git show HEAD:<path>`) before running**, so the
  delta is measured rather than remembered.
- If `DIRECTION` still fails, that is a **standing** finding on a re-measured model — report it as
  newly *measured*, not newly *caused*. If it now passes, **say plainly that T16 fixed it and that
  nobody could see that for four batteries.**

### S2.2 THE CHECK W RE-FREEZE — NOW POSSIBLE, AND ONLY NOW

With phase-2 at PASS all **eleven** manifest files regenerate in **one** battery, so the freeze can
finally be taken from **ONE battery set** (traps 54/55).

```
python3 dd_twin/aux/freeze_parity_record.py '--register=§1.-248'
#   ⚠ SEALED: flip MANIFEST's `SEALED: yes` to `no`, freeze, then re-run --seal
```

⚠ **BEFORE freezing:** the manifest currently carries a long block explaining that the re-freeze is
**mechanically impossible**. **That block is the previous state and must be rewritten**, not left
standing — with the old text kept visible and the unblock recorded (§G: correct in place, keep the
wrong version visible).

⚠ **AND READ WHAT YOU ARE SEALING.** Eleven reports will have moved, three of them by four
batteries' worth of model change. **Read the drift before freezing it** — that is what
§1.-242's entry did and it is why its re-freeze is defensible.

### S2.3 UPDATE THE EVIDENCE PACK
`research/g10_2026-09-01/G10_EVIDENCE_PACK.md` is the deliverable and its §2 is now wrong.
**E2 becomes MET** (if it does), the one-line answer at §0 becomes *seven of eight*, and §10's
recommendation needs rewriting. ⛔ **Still do not declare G10.**

## PHASE 3 — THE DEFLATOR (E6, the largest coverage move on the board)

**RULED at §1.-245(7): no quarterly AU non-mining VA deflator exists** — `abs_5206_industry_gva.xlsx`
Index cell **B6** reads *"Table 6 … Chain volume measures"*. **The substitute is `dfd_ipd`**, ABS
5206 Table 5 `A2303726A`, already in `data/au_domestic_deflators_q.csv` (267 rows, 1959Q3-2025Q4),
already **GATE-1a PASS** at σ 0.5451 / t 12.88 / R² 0.61 against the GDP-IPD's failing 0.1175 /
DW 0.32 — **and production's own `gamma_ulc_nm`/`gamma_uck_nm` were identified against it**, so
this is the §1.-136 FULL FIDELITY direction.

⛔⛔ **IT IS A NEW OBSERVABLE, NOT A REPLACEMENT OF `AU_PQ`.** `AU_PQ` is the twin's CPI and is
*correct* where production uses a CPI. Build a series used where production uses **`pQ_level_nm`**.
The two-way framing of the original question invites this category error — do not make it.

`data/` change on a live channel ⇒ full battery + coherence probe + `diff_legs` against a
**BEFORE** snapshot + the guard sweep. ⚠ **Expect Check Q to fire** — correctly, because
`equivalence_pin.txt`'s notes describe today's legs. **Re-measure them; do not silence it.**
Unlock: the packet's **~+24 rows** (steps 2/5/8). Ceiling, stated honestly: **53.3 % at eight
objects, 59.4 % at twelve, and ~36 rows unlocked by no object at all.** The port does **not**
converge to 100 %.

## PHASE 4 — E4's COUNT (instrument work, touches no model)

Each re-baselines a published number, so each needs its own note; none needs a battery.
1. A read-only Check Z cross-reference in the shock battery — **9 legs**. ⛔ Do NOT copy text into
   `ATTR`: rule P40 K6 forbids it.
2. Collapse duplicate legs — `unemployment_gap_pp` duplicates `unemployment_rate_pp` unless the
   shock moves the NAIRU (`AU_U = AU_UBAR_EFF + AU_U_GAP`, `consumption_joint.mod:2399`), and
   `policy_rate_qtr_pp` is `policy_rate_ann_pp`/4 to 4.0000 ± 0.0003 on both sides in all six
   shocks. **6 legs.**
3. Gate `tot.unattr` on `sh.primary`, matching the report's own banner. **1 leg.**

## PHASE 5 — BACKLOG, IF THE BUDGET REACHES IT

- **`ln_Leff_cyc` (+8) NEEDS A RULING BEFORE CODE** — adjudicated **SUBST**; the twin already has
  `AU_ELS_L`, a *different* object, so building production's puts **two disagreeing labour
  aggregates in one model**. **Expect a guard to refuse it; that refusal is the deliverable.**
- **The `beta_ct`/G24 attribution is UNSEPARATED** — §1.-246 measured that the retry does not
  explode and still fails the battery, but STAGE 8a's contribution and the probe-design correction
  are confounded. **Re-run the ORIGINAL per-leg probe** (`AUSPAC_S7G_OFF`) on today's model to
  separate them. One run.
- **One block check in a fresh clone**, to exercise the path `CLEAN2` did not (§1.-247(3)).

---

# §E PROTOCOL

**One stage at a time. ONE MATLAB AT A TIME.** Batteries in the background, polling the `.done`
token — **ABORT lines first, then the `[mm-dd HH:MM]` STAMPS**, which caught a three-battery-old
stale token on their first run and will be load-bearing again this session (PHASE 2).

**Any edit to `blocks/`, `data/`, `simulation/` or `twin_baseline`** ⇒ full battery + coherence
probe + `diff_legs` against a **BEFORE** snapshot + the full guard sweep. **PHASE 1 is none of
those** — it is a probe-side reporting change — so a PF battery plus a full battery is enough.

**Preserve at every landed commit:** PILOT ALL PASS; the three walls; TOTALGAP/INSIDE **at or
better than** pin (99 / 12); the guard sweep with every failure adjudicated; Z's set not growing
unadjudicated; `X` justified.

**Every new document** opens with a `model-sha1` stamp (`python3 dynare/aux/model_facts.py --stamp`).

**Commit + push per LANDED stage**, on the green state, register entry in the same commit, never
force.

**At budget end:** rewrite this driver from the state you actually leave, update the evidence pack,
update MEMORY, commit, push. ⭐ **Leave the next session a driver whose §C is true.**

---

# §F COMMANDS + TRAPS

```
zsh dd_twin/aux/run_guard_sweep.sh              # 17 guards, list in CODE
matlab -batch "run('dd_twin/probes/run_pf_battery.m')"   # ⭐ PHASE 1's instrument (~15 min)
zsh dd_twin/run_step.sh <TAG>                   # full battery; runs the coherence probe AND the
#                                                 guard sweep INTO <TAG>.done (29 tokens)
python3 dd_twin/aux/diff_legs.py <before.csv>   # snapshot equivalence_legs.csv BEFORE any edit
python3 dd_twin/aux/check_pin_freshness.py --selftest    # Check Q's five controls
python3 dd_twin/aux/freeze_parity_record.py '--register=<entry>'
python3 dynare/aux/model_facts.py --stamp       # front matter for a new doc
```

**Traps** — `research/TRAPS_dd_twin.md`, **1-66**. The ones that will bite THIS session:

- ⭐⭐⭐ **62 — A BINARY GUARD NEAR ITS THRESHOLD REPORTS A CAUSE IT CANNOT SEE.** This session's
  entire object. `pf_termpe` printed *"the spiral healed"* on a **0.79 %** move across a boundary
  it sat **0.28 %** from.
- ⭐⭐⭐ **43 — REPORT MTIMES ARE THE ONLY PROOF A GATE RAN**, now printed beside every token.
  **PHASE 2 depends on reading them.**
- ⭐⭐ **63 — A SINGLE-BLOCK CHECK TRUNCATES A SHARED, GITIGNORED DATABASE.** `consumption.m:45`
  loads the **BASE** `dbase.mat` and `:1141` saves `dbase_updated.mat`, and consumption runs
  FIRST — so `run_block_check.sh consumption` **discards ten blocks' contributions**, `git status`
  stays clean, and the next parity exercise dies inside Dynare as `dseries::plus: wrong inputs`,
  naming nothing. **After ANY single-block check, run a full `run_pilot`.**
- ⭐ **56 — BUILD REGEXES BY CONCATENATION, never `sprintf`.** ⚠ Relevant if you write MATLAB
  through a Python heredoc: **it halves the backslashes**.
- ⭐ **35/41** a block compiles against its OWN `.mod`. **40** two unit classes, every bridge
  **visible** — ⚠ `p` is a *fraction of a gap*, `dist` is *normalised to the 0.45 wall*, and `gObs`
  is a *drift in log points per quarter*. **Three different normalisations in one control; label
  every one.** **54/55** freeze from ONE battery set. **58** a guard that refuses your port is the
  finding.

---

# §G NON-NEGOTIABLES

Mark every claim `[stated]` / `[inferred]` / `[assumed-absent]`, and **do not let an inference wear
a measurement's confidence.**

⭐ **A guard firing on your change is the guard WORKING.** Adjudicate it in the pin **with a
reason**; never silence it. ⚠ **And read it sceptically** — the probe you are fixing printed
*"the spiral healed silently"* while its own numbers said the opposite.

⭐ **Correct your own errors in place and keep the wrong version visible.** The most useful records
of 2026-09-01 are a refuted mechanism, a refuted diagnosis, and a backwards arm-mapping — each kept
with its refutation beside it.

⭐⭐ **RUN THE CONTROL BEFORE YOU BELIEVE THE RESULT**, and **reason over ALL the legs you measured,
not the one that suggested the hypothesis.**

**The one thing that would waste this session:** replacing a binary control with a *tuned* one.
The band is derived in §D S1.3 and pre-registered for exactly that reason. **If you find yourself
choosing a threshold after seeing which one passes, stop and write the finding instead.**
