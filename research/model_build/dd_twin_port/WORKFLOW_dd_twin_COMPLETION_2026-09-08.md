<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1: f0d889d0778b | repo-head: c037f14c | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-08 -->
# THE COMPLETION WORKFLOW — finishing the production port to dd-form

**Read this file and start at §G.** Everything a session needs is here. It supersedes
`research/model_build/dd_twin_port/ecb_ladder_2026-09-02/WORKFLOW_UNBLOCK_2026-09-08.md` **as the plan**, but that file's
**Tier 1 (`W1.1` ARM C) is still owed and is imported here as Tier 1** — it is not re-derived, and its
patch is still on disk unapplied.

⚖ **The principal's standing instruction holds: finish it yourself, do not pause for review.** Every
ruling carries a reversal path; none re-opens a CLAUDE.md closed item.

---

## §A THE RULE

**THE MACHINE WRITES THE EVIDENCE, YOU WRITE ONLY THE VERDICT.** Never `cat` a report into the
conversation — `grep` the lines you need. A number in prose and in no artefact is not a measurement.
**Quote the battery you are sealing, never a digest.**

**Row cycle, seven steps, at most two subagent calls per row:** PREREG (`research/model_build/dd_twin_port/lean/ROW_<id>.md`,
≤ 60 lines, predictions **with bands** and at least one control **that can be seen to fail**) → BUILD →
`python3 dd_twin/aux/check_stage.py <id>` **must PASS** → RUN → VERDICT → **one `ladder-verifier` call
on `opus`**, pre-tasked to hunt the next framing over-claim → FILE + COMMIT.

⛔ **The verifier stopped a row NINE times on 2026-09-08 and was right every time.** A second call is
justified whenever a STOP changes a conclusion. On rows KE1/KE2/PP1 it took **ten reads**. Budget for it.

---

## §B STATE, VERIFIED 2026-09-08 — with the command that re-derives each number

⛔ **Do not trust these numbers in a later session. Re-run the command.** Staleness is this project's
dominant failure mode.

| fact | value | re-derive with |
|---|---|---|
| twin `mod_sha1` | `f0d889d0778b` | `grep "endo " dd_twin/<TAG>_export.log` |
| dimensions | endo 374 (aux 66) · exo 122 · param 738 | same |
| coverage | **157 / 377 PORT** | `grep -vE '^\s*(#\|$)' dd_twin/aux/coverage_pin.txt` |
| scored legs | 145 (135 in `biphasic_legs.csv`) | `wc -l dd_twin/parity/equivalence_legs.csv` |
| TOTAL GAP | **103** (DEFECT 41 + UNPORTED 62) at pin | `python3 dd_twin/aux/check_equivalence.py` |
| INSIDE | 22 at pin | same |
| Tier 1 sign | **79 / 92** | `grep "TIER 1 STRUCTURAL" dd_twin/parity/shock_battery_report.txt` |
| Tier 2 phase | **14 / 81** | same |
| Tier 3 magnitude | **89 of 92 outside band** — and **NO blocking test exists** | same |
| ledger | 64 LANDED · 24 RULED · 7 REVERTED · **7 BLOCKED** · 0 OPEN · 0 PARKED | `python3 dd_twin/aux/check_workflow_status.py` |
| battery of record | `L62A` | `dd_twin/L62A.done` |
| guards | A GREEN · B C D F H L MF MJ O PP R S T U X Y PASS · **Z FAIL(41) · BR FAIL(1) · Q FAIL(6) · W FAIL** | `zsh dd_twin/aux/run_guard_sweep.sh` |

**The four red guards are all standing and adjudicated** — Z and BR are OPEN-by-ruling, Q is the
`equivalence_pin.txt`-has-no-writer defect (§1.-374, corroborated independently by Check PP at
§1.-376), and W's re-freeze is **owed and needs a new authorisation**. None blocks a stage.

**The 7 BLOCKED rows — `3.4 3.5 3.6 3.7 3.8C 4b-M3 5.5` — all wait on the Phase-3 FX chain**
(`3.1 3.2 3.3`, all REVERTED). They are **two roots, not seven problems**, and neither root is a
modelling defect (`WORKFLOW_UNBLOCK` §0 has the table; it is still correct).

---

## §C ⛔ THE RULES CHANGED ON 2026-09-08. READ THIS BEFORE ANY STAGE.

**A session working from an older driver will mis-adjudicate.** Four changes, all committed:

### C1 — clause 3 gained TWO exemptions (§1.-377 KE1, §1.-378 KE2)

Clause 3's text in `STANDING_CLAUSES.md` is **unchanged**; what changed is the field it reads and how
`clause3_scan.py` classifies a transition.

1. **`T1b-NEGL` — the leg left the sign-scored set.** `equivalence_battery.m` now applies its own
   `NEGL` floor to `t1b_sign_ok`: a leg whose **CERTIFIED** peak is below the floor is not sign-scored
   at all, because production says nothing happens. **Ten legs** (certified peaks 3.7e-04 … 6.6e-03).
   ⛔ **CERT side only, deliberately** — the certified path cannot be changed by any twin edit, so
   there is **no loophole**.
2. **Both-sides knife-edge.** A `1 → 0` flip where `|twin_at_cert_peak|` is below the floor **BEFORE
   AND AFTER** is **not a kill** — the sign flipped between two rounding errors. ⭐ **The loophole
   ("drive a leg to zero to escape") is closed structurally: the BEFORE value is HEAD's and no stage
   can change it.** ⚠ A **two-step** evasion survives (collapse in one stage, flip in the next) and is
   not free — step 1 moves the TOTALGAP/INSIDE ratchets.

⭐ **Why this matters for the port:** row 3.1 was reverted on `eps_g/real_exchange_rate_pct` moving
**−0.000752 → +0.00504** against a certified **−0.1276** — a whole stage lost on a value **0.6 % of its
target**. Under the amended rule that is **not a kill**. ⛔ **But three of the other reverts still kill
and must** (§1.-324's `+0.0269 → −0.5079` against cert `+0.0329`; row 1.4's `−0.237 → +0.226`), which
is exactly what `dd_twin/aux/clause3_knife_edge_control.py` demonstrates — **run it before trusting
this paragraph.**

### C2 — the seven gating sign WALLS have the same floor, and print when disarmed
`monetary_irf` P1/P4/P6/P8, `pf_monetary_irf:253`, `hyb_monetary_irf:434`, `govt_shock` WALL G1 now go
through `dd_twin/parity/sign_wall.m`. **One leg is disarmed today** — `govt_shock`'s `pi_au`, certified
**−0.0039** — and it **gates nothing** (only `gdp_sgn` feeds WALL G1). ⛔ **A disarm is never silent:**
it prints `⚠ SIGN NOT SCORED`. If you see that line on a leg that *does* gate, that is a finding.

### C3 — `NEGL` is no longer a typed constant
`dd_twin/parity/negl_floor.m` is the **single source**. `equivalence_battery`, `shock_battery` and all
seven wall sites read it; `clause3_scan.py` **parses that file**. ⛔ **Do not type `1e-2` anywhere.**
⚠ One copy survives at `t19_prod_loop_probe.m:103` — a historical probe, named not churned.
⚠ **`dd_twin/aux` is NOT on the MATLAB path.** A helper placed there is silently unreachable; that is
why these live in `parity/`.

### C4 — two guards changed shape
- **`check_stage` S4 is on its NINTH design** (§1.-375). It now enumerates **change kinds**
  (MODIFIED / ADDED / **REMOVED** / REORDERED) and **fields** (tag / value+direction / tol+no-loosening /
  production comparator unchanged), whitelists the `| dir` token, fails closed on an unknown one, and
  **prints its own coverage per pin file**. A pin row is proven by the file's own run-written
  `# RE-PIN … -> <value> | dir NO-GROW` stamp, written by `repin_hy_row.m` (armed via `DD_TWIN_REPIN`).
- **`CHECK PP` is new** (§1.-376) — post-commit: a MEASURED pin row may change only in a commit that
  **also ADDS a battery token**. Every pin file carries `# PIN-CLASS:`; an undeclared one **fails
  closed**. It runs last in the guard sweep. ⚠ Its own sweep prints `CHECK O: FAIL(1)` **inside** a
  battery, because `run_step.sh` runs the sweep *before* minting the `.done`. Re-run after; it passes.

---

## §D THE "220 REMAINING EQUATIONS" IS NOT A WORK QUEUE

⛔ **Do not plan from `377 − 157 = 220`.** Measured from `dd_twin/aux/coverage_map_pin.txt`:

| relation | n | what it actually means |
|---|---|---|
| **DDFORM** | 16 | production's equation is **folded into** a twin equation by the ll→dd rewrite. **That is the dd form.** Not missing. |
| **MINT** | 11 + 1 | the insulated belief VAR, in the BELIEF namespace. Not missing. |
| **ABSENT / DESIGN** | 20 | the twin **deliberately** has no equation — 14 are *nominal share* identities that are reporting-only in deviation, plus `ln_QN_recon` (production's own *"reporting-only closure check"*) and the Leontief employment leaves the twin substitutes |
| **ABSENT / RULED** | 2 | closed by ruling |
| **ABSENT / DEFERRED** | 39 | genuinely empty — and mostly **blocked on a dependency, not on difficulty**. `ln_Q_ag = ln_QN_ag + yhat_ag_gap` is an identity its own note calls *"constructible"*; it waits because its **input** is SUBST |
| **SUBST** | 60 | a counterpart **exists**, but is a different object |
| **PARTIAL** | 71 | the equation **exists**, missing named terms |

⇒ **28 are structurally done. 22 are deliberately excluded. 131 already have an equation in the twin.
The truly-empty set is 39, and it is mostly identities in dependency order.**

**The same inflation is in the scored gap.** TOTALGAP is 103, but `unemployment_rate_pp` /
`unemployment_gap_pp`, `policy_rate_ann_pp` / `policy_rate_qtr_pp` and `cpi_inflation_qtr_pp` /
`cpi_inflation_yy_pp` are **paired views of one object**: 16 of the 103 are a second view of something
already counted. **87 distinct (shock, object) failures.** And the "16 employment legs" are **8 shocks ×
the same object twice** — one block, one Okun relation, not sixteen problems.

⭐ **Re-derive this before planning:** `awk -F'|' '/^[^#]/{gsub(/^ +| +$/,"",$3); if($3!="")print $3}' dd_twin/aux/coverage_map_pin.txt | sort | uniq -c | sort -rn`

---

## §E THE ACTUAL BOTTLENECK IS SEQUENCING, NOT VOLUME

**Writing the equation is cheap. Writing it without flipping a scored leg is not.** The register says so
in its own words, repeatedly: *"THE PORT IS SOUND"*, *"THE PORT IS SOUND; THE LEG CANNOT BE LANDED
ALONE"*, *"A FAITHFUL PORT OF PRODUCTION'S OWN COEFFICIENT BROKE THREE TIER-1 WALLS"*, *"THREE FAITHFUL
PRICE-BLOCK PORTS EACH MADE THE SAME LEG WORSE"*.

**All 7 reverted rows were correct ports.** A faithful port of *one* equation flips legs while the *rest
of its block* is still missing: you get worse before you get better, and clause 3 forbids getting worse.

⚠ **And the obvious remedy is already ruled against.** §1.-324 reverted a **joint** 3.1+3.2+3.3+1.3
stage and parked Phase 3; the three-revert rule is re-armed with **#1 spent**. So "land the whole block
at once" is not freely available — **two more consecutive Phase-3 build reverts re-park it.**

⇒ **The open question this workflow exists to answer: do §C1's clause-3 changes materially reduce the
revert rate?** One of the seven reverts (row 3.1) would not have been a kill under the amended rule.
**That is a testable prediction and Tier 2 tests it.**

---

## §F THE INSTRUMENT THAT CHANGES THE ECONOMICS — build it first

**A full battery is ~17 minutes** (L62A: pilot 2 · **PF 10** · rb3a 1 · shock 1 · phase 2 · equiv 1.3).
**But clause 3's input comes only from the equivalence battery, which is standalone and recompiles the
model itself** (`run_equivalence_battery.m` — *"Recompiles consumption_joint (fast)"*).

⇒ **THE CLAUSE-3 DRY RUN, ~1.5 minutes:**
```
matlab -batch "run('dd_twin/parity/run_equivalence_battery.m')" && python3 dd_twin/aux/clause3_scan.py
```
**A 10× cheaper answer to "will this port kill a stage?" before committing to a full battery.**

⛔ **CAVEAT, AND IT IS LOAD-BEARING:** the dry run **overwrites `equivalence_legs.csv` and
`biphasic_legs.csv`** — the very artefacts `clause3_scan` and `diff_legs` compare against HEAD. So a dry
run **dirties the scored CSVs** and must be either (a) followed by the real battery, or (b) reverted by
file copy. **It is a probe, never evidence.** Never seal a row on a dry run; `check_stage` S1's battery
relief needs a real `.done` token, which a dry run does not mint.

**Tier 0 builds this as a scripted, self-disclosing probe** so the caveat cannot be forgotten.

---

## §G THE TIERS

### TIER 0 — the instruments that make the rest cheap (no model change)
- **T0.1 THE CLAUSE-3 DRY RUN** (§F) as `dd_twin/probes/clause3_dryrun.sh`: run equiv-only, scan, print
  the verdict, and **restore the two CSVs by file copy on exit unless `--keep`**. Controls: it must be
  seen to (i) detect a kill a full battery also detects, and (ii) leave the tree clean.
- **T0.2 THE PORT-ORDER MAP.** For each of the 71 PARTIAL and 60 SUBST rows, record **which scored legs
  read it** (from `equivalence_legs.csv`'s attribution) and **which other coverage rows depend on it**.
  ⭐ This is the artefact §E says is missing: it turns "which equation next" from a guess into a
  topological question. Cheap — both inputs already exist.
- **T0.3 RE-RUN `clause3_knife_edge_control.py`** and record the revert-rate prediction of §E as a
  pre-registered number, so Tier 2 can be scored against it rather than against a memory.

### TIER 1 — the FX chain's two roots (imported unchanged from `WORKFLOW_UNBLOCK` §1)
**MEASUREMENTS ONLY: no model change, no stage on the tree.**
- **W1.1 ARM C** — give the twin production's own `eps_ustar`. `apply_W1_1_armC.py` is **written and
  dry-runs clean**, deliberately unapplied. Pre-register **both** outcomes; the *more likely* is (ii),
  ROOT A **refuted**. Controls that can fail: ARM C must move `AU_UBAR_EFF` and `AU_NSTAR_L`; ARM C and
  ARM B must **differ**; ARM C at `rho → 1` must reproduce ARM A.
- **W1.2** the FX-Q1 object, **twin-internal only** (§1.-368's cross-model question is CLOSED PREMISE
  FALSE and stays closed). **W1.3** the `eps_ustar` policy-rule decomposition.
- ⛔ **GATE 1:** W1.1 needs a verdict with its controls fired **and no stage on the tree**.

### TIER 2 — DOES THE AMENDED CLAUSE 3 CHANGE THE ANSWER? (the new question)
⭐ **This is the tier that did not exist before 2026-09-08 and is the reason to re-plan.**
- **T2.1 REPLAY THE SEVEN REVERTS** under the amended rule, from each row's own recorded numbers, using
  the real `_both_negligible`. Predict in advance which flip and which do not. **Row 3.1 must flip to
  NOT-A-KILL; §1.-324's three and row 1.4 must still KILL.**
- **T2.2 RE-ATTEMPT ONE REVERTED ROW, THE CHEAPEST FIRST** — `3.1` is the only one T2.1 can exonerate.
  Use T0.1's dry run before committing to a battery. ⛔ **Phase 3's three-revert rule is re-armed with
  #1 spent: this spends #2 if it reverts.** Budget accordingly; do **not** re-attempt `3.2`/`3.3` in
  the same session.
- ⛔ **GATE 2:** if T2.1 exonerates nothing, the amended rule is inert for the historical set and
  **Tier 3 proceeds on the old economics** — say so plainly rather than re-attempting on hope.

### TIER 3 — THE FX CHAIN (only if Gate 1 or Gate 2 opens a route)
`3.2` (⭐ **already built and verified** — `apply_3_2.py`, 14 anchors, unrun) → `3.3` → `1.3` → `3.1`
re-land. **One row at a time, never a joint stage** (§1.-324's lesson, paid once). Clearing this
unblocks **all seven BLOCKED rows**, which is the single highest-leverage action in the whole port.

### TIER 4 — THE DEPENDENTS, in the order their blockers clear
`3.6` (re-spec first: §1.-370 measured its object is **not** the employment basing) → **`3.8C` re-land**
(the port is sound; it needs 5 legs not to flip, and W1.1 may remove 3 of them) → `5.5` → `3.7` → `3.5`
→ `3.4`. **`4b-M3` is not a row** — its whole note is *"on 3.2"*; close it carrying 3.2's verdict.

### TIER 5 — THE CHEAP REMAINDER (§D's real queue)
Only after Tiers 3–4, because these are the equations whose *inputs* are currently SUBST.
- **T5.1 the 39 ABSENT/DEFERRED**, in T0.2's topological order. Mostly identities. Expect several to
  become trivial once the FX/employment chain lands.
- **T5.2 the 71 PARTIAL**, highest-leverage first from T0.2 — a PARTIAL row whose missing term is read
  by a scored leg in the UNPORTED set is worth more than one read by nothing.
- **T5.3 the 20 ABSENT/DESIGN — DO NOT BUILD.** Re-confirm the design ruling still holds and record it;
  building the 14 nominal share identities would add reporting equations the twin deliberately omits.

### TIER 6 — MAGNITUDE: THE WORKSTREAM THAT DOES NOT EXIST
⛔ **89 of 92 tier-3 comparators sit outside the band and `phase_attribution_report.txt` says in its own
words the twin ships with "NO BLOCKING TEST THAT ITS RESPONSES ARE THE RIGHT SIZE" (§1.-120).**
**A model cannot be called production-ready while nothing tests whether its responses are the right
size.** This is estimation, not porting, and it needs its own scoping row before any target date is
credible. **Do not fold it into Tier 5.**

---

## §H TRAPS — these are paid, do not re-pay them

1. ⛔⭐⭐⭐ **A CONTROL THAT TESTS THE EASY CASE IS NOT A CONTROL.** S4's negative control tried a
   *wrong* value; the realistic hand edit is a **copied** one, and it walked straight through.
2. ⛔⭐⭐⭐ **RUN THE INVENTORY BEFORE FIXING.** Three S4 holes in a row were generalisations available
   from a file inventory nobody ran until round nine (`added`→`removed`, value→tolerance,
   piped→pipe-less). It costs seconds.
3. ⛔⭐⭐⭐ **ENUMERATE WHAT YOU ACCEPT, NOT WHAT YOU REJECT.** Every rejection-list design leaked; the
   whitelist did not. Unknown ≡ absent ≡ rejected.
4. ⛔⭐⭐⭐ **A RULE READ FROM EDITABLE PROSE IS NOT A RULE.** S4 v4 gated its direction check on the
   phrase *"may not GROW"* in a file it does not constrain; rewording it disarmed the rule silently.
   Have the **run** write the fact.
5. ⛔⭐⭐⭐ **WHEN A CLAIM IS FALSIFIED, WITHDRAW IT — DO NOT RE-HEDGE.** *"S4 cannot move a pin in the
   forbidden direction"* was asserted three times and falsified three times. Striking the sentence was
   worth more than any of the nine designs.
6. ⛔⭐⭐ **A TYPED CONSTANT IN AN INSTRUMENT IS A TIME BOMB.** C-H9's unprinted model-vintage literal
   made an exhibit VOID with all four printed legs true; `pf_termpe`'s typed `1e-6` **aborted two
   battery legs**. Re-derive from a scale the file already pins, or make one source and read it.
7. ⛔⭐⭐ **AN UNPRINTED CONJUNCT MAKES ITS OWN FAILURE UNDIAGNOSABLE.** If a gate is an `&&` of five
   things, print five things.
8. ⛔⭐⭐ **RE-DERIVE A PREDICTION FROM THE ARTEFACT, NOT FROM YOUR SENTENCE ABOUT THE ARTEFACT.** KE2
   predicted zero wall disarms; the sweep that produced the prediction had **already named the leg that
   disarmed**.
9. ⛔⭐⭐ **READ THE WHOLE `.done` TOKEN BLOCK, INCLUDING BELOW THE STALENESS WARNING.** `PILOT: ABORTED`
   sat two lines under the warning that was being quoted, and a clause-1 abort was written up as a
   benign disclosure about a runner.
10. ⚠ **Never `git checkout`/`restore`/`stash`; revert from `snap_<id>/` by file copy.** Never commit an
    aborted or reverted battery token. Two Dynare compiles in one MATLAB session contaminate the second —
    **one regime or horizon per process.**
11. ⚠ **`run_step.sh`'s token grabber takes `tail -1`**, which for `hyb_monetary_irf_report.txt` is the
    `Q200-CLASSIFICATION` line — so **the token block cannot show that exhibit going VOID or un-VOID.**
    Read the report, not the token, for that leg.

---

## §I OWED, AND NOT TO BE REDISCOVERED

- **Check W's re-freeze** — §5(3)'s versioned one was **SPENT at §1.-371**; a further one needs a **new
  authorisation from the principal**. Check W stays FAIL until then.
- **`equivalence_pin.txt` has no writer** — found twice, from opposite directions (§1.-374 via S4,
  §1.-376 via Check PP). Remedy: give it a writer, or reclassify its ratchet numbers. **This is why
  Check Q is FAIL(6) and cannot be repaired by hand.**
- **`monetary_irf.m` / `pf_monetary_irf.m` first-write paths emit no `# RE-PIN` stamp**, so an R0/PF
  first write would be rejected by S4. Unreachable today, fails safe.
- **A pin whose ratchet is not no-grow must not be handed to `repin_hy_row.m`** until R3 is made
  file-aware. Both live files are no-grow.
- **`run_step.sh`'s `tail -1` grabber** (trap 11) — the fix is to end that report with its verdict.
- ⚖ **PRINCIPAL'S OPEN QUESTION:** should pin acceptance be bound to the commit carrying the battery
  token at a **post-commit** check? `CHECK PP` is that check and it is built — the remaining question is
  whether S4's pre-commit half should be **retired** in its favour rather than both being maintained.

---

## §J BUDGETS AND WALLS

`ROW_<id>.md` ≤ **60 lines** · register entry ≤ 8 lines of substance · SYNTHESIS **one sentence per row**
· session report only at a tier close or the exit · `ladder-verifier` on **`opus`**.

⛔ **NOT AUTHORISED BY THIS DOCUMENT:** weakening clause 3 or any kill clause beyond §C1's two
*measured* exemptions (R14(iii), refused §1.-343) · re-opening §1.-368's cross-model FX-Q1 comparison ·
editing `dynare/` (a production defect is a **ticket**) · widening any wall, tolerance or ratchet to make
a stage pass · a second Check-W re-freeze · re-opening a CLAUDE.md closed item · taking an instrument or
scoring decision **while a stage is on the tree**.
