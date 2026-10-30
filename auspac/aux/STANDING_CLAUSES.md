# STANDING CLAUSES — pasted ONCE, cited thereafter

<!-- Created 2026-09-07 for the LEAN ladder (NEXT_SESSION_PROMPT_LEAN_PRODUCTION.md §1).
     WHY IT EXISTS: clause 3's two sentences were pasted verbatim into every prereg, which is
     ~1.5 KB per row of text that must be diffed by hand each time to prove it is unaltered. Here
     they are pasted ONCE from PREREG_1_9_T20_TARGET_LAG.md:40-41 and every prereg cites this file
     by sha. check_stage.py asserts the citation's sha matches, which is a STRONGER guarantee than
     a hand diff and costs one line instead of thirty.
     ⛔ APPEND-ONLY. Editing clause 3's text takes a register entry, never a quiet fix. -->

## Clause 3 — the sign-flip kill, with its two pre-registered qualifications

⛔ **Any leg SIGN-FLIPS AWAY from its certificate ⇒ REVERT (on a net-positive count too), with
these qualifications — both sentences VERBATIM from `PREREG_1_9_T20_TARGET_LAG.md:40-41`:**

   - ⚖ **R8 (§1.-288):** a sign flip on a leg listed in the **R8 block** of `auspac/aux/equivalence_pin.txt` — a leg whose certified channel AUSPAC does not carry, with "SIGN NOT LICENSED" in its own note and an AUSPAC response under 5 % of certified in every state measured — is scored **SIGN-NOT-LICENSED** and is **NOT a clause-3 kill** until the block that carries the channel lands; the leg stays an **OPEN DEFECT in Check Z** with a true note carrying the flip's numbers (the exemption is from clause 3 of a prereg, not from the ratchet), and adding a leg to that block takes a **register entry**, never a pin edit. Today the block holds one leg, `eps_pibar_au/real_exchange_rate_pct` (certified +0.9186 @Q16 through `alpha_s_uip·pv_i_uip`; AUSPAC ±0.01 in every state measured), carried as **Phase 3's acceptance test** beside row 1.3's five legs (§1.-280(3)), where its sign IS licensed and a wrong sign kills.
   - **(b)** a flip `biphasic_legs.csv` labels `T1:LOBE-ORDER` with `t1b_sign_ok = 1` is pinned OPEN as a lobe-order switch, not a kill. ⚖ **Refined at §1.-299 (2026-09-03, carried FORWARD from row 2.5's revert, not applied backward): a `T1:INVERTED` label is a clause-3(b) kill only when `t1b_sign_ok` CHANGES 1 → 0 on the stage (a NEW inversion); an `INVERTED` label whose `t1b_sign_ok` was already 0 before the stage, on a FRAGILE path (lobe ratio ≥ 0.95), is the row 0.7 knife-edge class — pinned OPEN with both lobes' numbers, not a kill.**

## R8 block status — read this beside clause 3, every time

⛔ **THE R8 BLOCK IS EMPTY (0 members), emptied by register entry §1.-323 and standing empty per
§1.-324.** A battery revert does NOT undo a register entry (§1.-324 §5); only a register entry can
refill it. ⇒ **the R8 sentence above exempts nothing** until a row proposes such an entry.

## The §1.-299 refinement, carried forward

⚖ A `T1:INVERTED` label is a clause-3(b) kill **only when `t1b_sign_ok` CHANGES 1 → 0** on the
stage (a NEW inversion). An `INVERTED` label whose `t1b_sign_ok` was already 0 before the stage, on
a FRAGILE path (lobe ratio ≥ 0.95), is the row 0.7 knife-edge class — pinned OPEN with both lobes'
numbers, not a kill. A flip **TOWARD** the certificate (`t1b_sign_ok` 0 → 1) is an IMPROVEMENT: it
obliges the pin row to be re-noted with the word TOWARD, never a kill.

## The other four standing clauses, in one line each

1. **PF / gate walls** — PILOT, BGP, `fx_ok` (R0/PF/HY), the three `fx_phase` ratchets, **PF
   solvability** (`pf_phase0` / `pf_phase2` convergence and their correctness residuals),
   identity residuals, any `pf_termpe` own-rate REFUSAL on any host ⇒ **REVERT**.
   A row that runs no battery reports these **NOT MEASURED**, never "not tripped".
   ⛔ **`BK determinacy` STOOD HERE UNTIL 2026-09-08 AND WAS DEAD TEXT (row 1.2b, §1.-374,
   principal ruling 1).** AUSPAC has **no `stoch_simul` and no `check;` in any `.mod`** and is
   solved only by `perfect_foresight_solver` (`pf_solve_auspac.m:254`), so **no AUSPAC artefact has
   ever evaluated a Blanchard–Kahn rank condition** — every row that reported clause 1 fully
   measured included a wall that was not, and row 1.2b pre-registered a prediction on it. It is
   REPLACED, not merely deleted, by the determinacy evidence AUSPAC does produce, so the
   clause keeps a live solvability wall rather than losing one.
2. **Check Z growing unadjudicated ⇒ REVERT.** PRINT the count at both ends as evidence; do not
   assert it.
4. **Any control fails ⇒ STOP.** Widening a floor or tolerance inside the measurement is the
   forbidden move; a derived floor is re-derived, never raised. Covers the row's OWN code: a probe
   that mis-reads an arm, silently skips a shock, or reports an empty section is a clause-4 stop.
5. **Check H / residual-free identities.** If a stage breaks an identity it does not own, fix the
   construction, never the pin.

---

# ⭐⭐⭐ v2 — THE ACCEPTANCE RESET (2026-09-12, ledger row 7.3, register §1.-405)

⛔ **APPENDED, NOT EDITED.** This file's own header says editing clause 3's text takes a register
entry and never a quiet fix. Everything above is left **byte-identical as history**; what follows
SUPERSEDES it where the two speak to the same thing, and says so line by line. A reader who cites
"clause 3" without qualification after this date is citing **3′**.

**THE GROUND, in one paragraph.** Since Phase 1 every landing was scored against production's 145
certified legs with a sign-flip kill (clause 3) and two count ratchets against production (clause
2). Under those clauses **three ports that measured sound were reverted** — 3.7 (§1.-396: the NFA
leg carries 50–63 % of the certified depreciation, right-signed), 3.8C (§1.-369: "a sound port that
the ledger refuses"), 3.2b (§1.-394) — plus 3.1, 3.2 and 2.5, and Phase 3 was parked three times.
Production is itself a model with **disclosed defects on exactly the legs that keep flipping** (its
10-y operator, its FX chain, its employment basing — SYNTHESIS §4, C §5 P1–P4). **A port that fixes
an upstream defect MUST flip some leg away from production, and the clause set could not tell that
from a regression.** The principal's goal (2026-09-12) is **class conformance**, not leg-by-leg
replication of production; those are different objectives and the second is unattainable by a model
whose upstream blocks legitimately differ. Driver
`research/model_build/dd_twin_port/WORKFLOW_dd_twin_THREE_REGIME_PRODUCTION_2026-09-12.md` §1.2 and §2 are the authority.

| clause | v1 | v2, from this entry | why |
|---|---|---|---|
| **1** solver / gate walls | REVERT on any PILOT, BGP, `fx_ok`, `fx_phase`, PF solvability, identity or `pf_termpe` refusal | **UNCHANGED** | these test correctness, not resemblance |
| **2** Check Z / TOTALGAP / INSIDE count ratchets vs production | REVERT if the count grows | **DISCLOSURE RATCHET** (R41's form: pinned, printed, adjudicated in the landing verdict, **never a kill**) | the counts are parity-to-production; the goal is not parity-to-production |
| **3** sign flip away from production's certificate | REVERT (with R8 and the §1.-299 refinement) | **→ 3′, below** | this is the clause that reverted every sound port |
| **4** any control fails ⇒ STOP | — | **UNCHANGED** | |
| **5** Check H / residual-free identities | — | **UNCHANGED** | |
| **6** — | did not exist | **NEW: D2's 2× edge.** A cell moving from inside its class band to **beyond 2× the nearer edge** is a KILL; a cell moving OUTSIDE but within 2× is a **disclosure with a CAUSE** | the one economics wall: banded, portfolio-level, and not tunable per leg |

## Clause 3′ — THE SIGN TEST IS AGAINST THE **CLASS CONSENSUS**, not production's certificate

⛔ **A leg SIGN-FLIPS AWAY from the CLASS CONSENSUS ⇒ REVERT.** The consensus is
`auspac/parity/class_bands.txt` v2's **SIGN column** (`AGREE+` / `AGREE-` / `SPLIT` / `NA`), read
by `auspac/aux/clause3_scan.py` and by `auspac/aux/check_three_regime.py`'s D3. Precisely:

1. **KILL** where the class says `AGREE+` or `AGREE-` and the stage **LOSES** that sign — i.e. the
   pre-stage value carried it and the post-stage value does not. A sign AUSPAC **never** had is a
   standing OPEN disclosure, ratcheted, not a kill the next unrelated stage inherits.
2. **WARNING, never a kill,** where the class is `SPLIT` or publishes no sign: production's own
   sign movement is still **printed** — it is evidence about what changed — and it stops nothing.
3. **NEGLIGIBLE both sides is not a flip.** The v1 `_both_negligible` floor is kept verbatim: a sign
   that moved between two rounding errors is not a sign.

⚖ **A KILL RESTING ON A SINGLE-SOURCE `AGREE` MUST SAY SO.** `class_bands.txt` marks those `n=1`;
the scanner prints the marker beside the verdict. One model is a consensus of one.

### Retired WITH clause 3, and the reason is that they were exemptions FROM it

- **The R8 block.** It existed to exempt "a leg whose certified channel AUSPAC does not carry"
  from a **production-parity** kill. Under 3′ that leg is simply not a class-sign case. The block has
  been empty since §1.-323 and stays empty; the machinery is now **inert rather than load-bearing**,
  and `clause3_scan.py` keeps reading it so that a row cannot claim the exemption by assertion.
- **The FRAGILE / lobe-order machinery** (`biphasic_legs.csv`'s `T1:LOBE-ORDER` / `T1:INVERTED`,
  `t1b_sign_ok`, the ratio ≥ 0.95 knife edge, the §1.-299 refinement, R14(ii), rows KE1/KE2).
  Every one of them is a **qualification of the production-certificate sign test**. They are kept
  **computed and printed as the production-parity disclosure** (clause 2's class) and are **no longer
  kills**. ⛔ They are NOT deleted: they are the evidence trail for six reverts, and deleting them
  would make those verdicts unreadable.
- **The three-revert park rule.** A phase now parks **on a principal ruling only** (driver §7.5).
- **The DR / PP / KE row class** (rulings about rulings, pin-provenance census rows): a ruling is one
  register paragraph with its ground and its reversal path; it gets no ledger row and no battery.

### What 3′ does NOT do
It does not license a magnitude regression, it does not touch clause 1's walls, and it does not make
a class band a target. **No coefficient is ever moved to put a leg inside a band** (driver §7.1;
CLAUDE.md's 2026-08-18 ruling stands per leg). D2's INSIDE percentage is a **portfolio exit test**
and a disclosure ratchet — the programme's definition of done, never a stage's pass mark.

---

# ⭐⭐⭐ v3 — R49 / R50 (2026-09-13, register §1.-409, the principal's ruling on row 11.5)

⛔ **APPENDED, NOT EDITED**, as v2 was. v1 and v2 stand above as history.

## R49 — clause 1's two FX SELF-ratchets become DISCLOSURE ratchets

| ratchet | before | from R49 |
|---|---|---|
| `FX_Q1_POS_PIN` (the Q1 FX **level**) | a breach sets `fx_ok` / `fx_q1_hy_ok` false ⇒ TIER 1 fails ⇒ REVERT | **DISCLOSURE**: pinned, computed and printed exactly as before, adjudicated in the landing verdict, **never a kill** |
| `FX_PHASE_PIN` (the \|hump\|/\|trough\| **ratio**) | ditto | **DISCLOSURE**, same form |

⛔⛔ **WHAT DOES NOT CHANGE, AND IT IS THE WHOLE DESIGN.** `fx_ok`'s **SIGN and WINDOW** legs stay
blocking, bit for bit, in all three exhibits: the AUD must **appreciate** on a tightening over
Q1–Q12, the trough must sit inside the window, positives are confined to Q1. **That leg is
production's own gate leg and it is the founding case of CLAUDE.md's "a wrong SIGN passes every
magnitude gate"** — the production-VAR pin once carried a tightening *depreciating* the AUD across
several re-pin cycles, magnitude sane and only the sign wrong.
⇒ **After R49 a wrong FX sign still stops a row dead. What no longer stops a row is AUSPAC
failing to reproduce ITS OWN PREVIOUS NUMBER.**

**THE GROUND — two independent rows, two different pins, both measured (§1.-407, §1.-408).**
- **8.1**: `fx_phase_pin` is pinned at **exactly 0.000000**, AUSPAC's own value when it had no
  FEER leg at all. A four-run horizon sweep classified the breach it blocks as a
  **`PHASE-PROPERTY`** — hump Q175, ratio 0.147809, **identical at T = 200/300/400** — i.e. a real
  stationary Dornbusch overshoot-and-reversal, the phase every comparator model has and AUSPAC
  does not. **Production's own ratio is 0.929477.**
- **8.5**: `fx_q1_pos_pin` rejected a **4.5 % change at a tolerance of 2.000e-09** while *every*
  economic leg of `fx_ok` passed. **Production's own `s_gap(Q1)` is +3.735e-05 against AUSPAC's
  −3.939e-02**, so the rejected change moved AUSPAC **toward** production.

⚖ **THE PRINCIPLE, STATED SO IT CAN BE APPLIED AGAIN.** A ratchet against **production**, or against
a **class band**, tests resemblance to something external and is worth having. A ratchet against
**yesterday's self** tests only that nothing changed — and *"nothing changed"* is not a property a
**model under repair** should be required to have. Between them these two forbade essentially any
change to the FX block, which was the entire content of Phase 8.
⚠ **NOT a widened tolerance** (both tolerances untouched), **not a re-pin** (no pinned value moves),
**not an exemption for a row** (the class changes for every row equally).

## R50 — clause 3′ gains a LOBE rule

A class-sign loss is scored **`LOBE-CROSSING` — pinned OPEN, adjudication owed, NOT a kill** — when
**all three** hold:
1. the **before-value is known** (a `D3_VAL` row exists). ⛔ *No before, no exemption*: R50 cannot
   exempt what it cannot compare.
2. `min(|before|,|after|) / max(|before|,|after|) >= KNIFE`, **read from
   `equivalence_battery.m`** — the same constant the old clause 3(b) lobe machinery used, so
   nothing here is a new number.
3. the **argmax quarter moved**. A sign flip at a *fixed* quarter is a real flip and stays a kill.

**THE GROUND, measured by two independent rows on one cell.** Clause 3′ tests the sign of the
**argmax of |·|**, and on a biphasic path that extremum can cross lobes while the path barely
moves. The old clause 3 carried explicit lobe machinery for exactly this (§1.-165, §1.-299,
FRAGILE/KNIFE); **3′ inherited the sign test without it**, and row 7.1's verdict had already
recorded the same hazard one category over, for *bands*. `HY eps_s/policy_rate_ann_pp` reads
**−0.2042 @Q9** at base, **+0.2077 @Q29** under row 8.1 and **+0.2091 @Q29** under row 8.5 — the
extremum moves **twenty quarters** while its magnitude changes by **≤ 2.4 %**, and R0's stays at
Q12 on the positive lobe throughout. **Both of Phase 8's clause-3′ kills are that one cell.**
⚠ **STATED LIMIT:** R50 reads the extremum's **value and quarter**, not the two lobes' ratio —
`biphasic_legs.csv` decomposes lobes for **R0 only**, so a PF/HY lobe ratio is still unmeasured and
this is evidence of a crossing rather than a decomposition of it.
⛔ **It is an exemption from the KILL, not from the RATCHET:** the cell still enters `D3_OPEN`,
still prints every run with both quarters, and still owes an adjudication.

**Controls, in `check_three_regime.py --selftest` (11/11), one per clause:** C9 (within KNIFE and
the quarter moved ⇒ not a kill), C10 (same magnitudes, **same quarter** ⇒ still a kill), C11
(quarter moved, magnitudes **outside** KNIFE ⇒ still a kill), and C3 itself, which carries no
`D3_VAL` row and so is kept a kill by clause 1.

## R51 — the spiral control's EXCEPTION route is narrowed, and its verdict is RATCHETED

⛔ **THE PROOF THAT LICENSED THE WIDE TEST IS FALSE.** `pf_phase2_probe.m` §0 argued the band test
is *"a STRICT SUPERSET of the old, WHICH IS A PROOF: pf_termpe refuses exactly when
min(|p|,|p−1|) >= 0.45"*. That held when the 0.45 classifier was `pf_termpe`'s only refusal route.
**Row 4b-M5 gave it a GAP WALL and a SPREAD WALL, and neither refuses on `p`** — so
`contains(msg,'pf_termpe REFUSED')` matched refusals carrying no information about the spiral.
Measured on the committed artefact (`git show HEAD:…/pf_phase2_report.txt:133-136`): the only
refusal is a **SPREAD WALL** on `AU_HH_COR` and `AU_IB_M`, **no `near NEITHER` anywhere**, while
route 2's own table said **ABSENT for every host** at p-values byte-identical before and after.
⇒ **route 1 fires only on `near NEITHER`**, the one message that is a statement about `p`. The wide
test is still computed and **printed as a counterfactual** at every run, so the narrowing is visible
rather than archaeological.

⚖ **AND THE VERDICT IS RATCHETED, NOT ASSERTED.** The control exists to catch a **silent** healing —
its own words. Once the healing is **pinned, printed and attributed** it is not silent, and the
control has done its job. As written it could only ever say *"stop everything"*, which is why it sat
on a wrong route for weeks instead of being confronted: the wide `ctrlFired` was load-bearing for
the entire PF half. From R51: `auspac/aux/spiral_state_pin.txt` records the STATE and its deciding
statistic (the most-parked host, its `p`, its margin). **A CHANGE of state is a STOP; a state
matching the pin is an OPEN DISCLOSURE carrying its attribution.**
**The attribution is measured, not assumed:** `AU_PQ_TARGET`'s four-window drift spread is **0.11**
on this path against the **1.51** the `ANCHOR_DEFAULT` decision was taken on, with the other five
hosts at 0.00–0.13. A spiral with a 1.51 spread parks `p` near 0.45; one at 0.11 does not.
⛔ **IT DOES NOT RE-OPEN THE 2026-08-31 TREND-ON PESTAR RULING**, whose ground was the spiral. That
consequence is **FILED (ledger row 11.4)**, not absorbed.

**Controls, both directions, both run:** the **comparator** control runs every battery and asserts
match ⇒ disclosure *and* mismatch ⇒ stop (a constant comparator fails it). The **wiring** control was
run by hand once: with the pin deliberately flipped to `PRESENT`, the probe printed
`⛔ R51: STATE CHANGED, PRESENT -> ABSENT` and the token read **`PF PHASE-2 PROBE: FAIL`**; restored,
it reads `PASS` with `STATE ABSENT MATCHES the pin`.

# ⭐⭐⭐ v4 — R52–R56 (2026-09-14, register §1.-423; taken under the principal's standing instruction of 2026-09-14,
# "make decisions for me, don't wait for review" — each reversible by a register entry)

## R54 — clause 3′ gains a NEGLIGIBILITY rule (row 11.8)
A class-sign loss is scored **`NEGLIGIBLE` — pinned OPEN, NOT a kill** — when the before-value is known (a `D3_VAL` row) and
**|before| < NEGL and |after| < NEGL**, NEGL **read from `auspac/parity/negl_floor.m`** (the floor `clause3_scan.py` has applied
since row KE2; nothing typed). Ground: the sign flipped between two numbers the programme already treats as "nothing happens"
(row 8.1: `eps_pQ_nm/real_exchange_rate_pct` +0.0035 → −0.0074, +0.0038 → −0.0054). Fail closed if the floor is unreadable.
Controls C11d (both below ⇒ not a kill) and C11e (after above ⇒ kill) in `check_three_regime.py --selftest` (16/16).
It is an exemption from the KILL, not the RATCHET.

## R52 — row 11.5 CLOSED: (a) answered by R49 (both FX self-pins are disclosure ratchets); (b) answered by R50 (lobe rule).
## R53 — row 11.11: R49's demotion EXTENDS to C-H2 (it reads the same pin files); C-H2 prints as a disclosure and voids nothing (it already voided nothing).
## R55 — row 11.9: row 8.1 is no longer Phase 8's first row. Under class conformance its exit is WALLS-ONLY (D1/D5 PASS, no new
   D3/clause-6 kill); its payload (permanent-supply RER legs) has no class band and is DISCLOSED against production. Re-tried after 8.5/8.3.
## R56 — row 9.1 CLOSED BY CONSTRUCTION: every HY exhibit already builds `mode='hybrid', fin=true` (`build_joint_mce.m` asserts hybrid ⇒ fin
   since 4c-H1); `FIN_DEFAULT` governs only the MCE-of-record, decided at row 10.4.

# ⭐⭐⭐ v5 — R58–R60 (2026-09-14, register §1.-432), taken by the agent ON THE PRINCIPAL's EXPLICIT INSTRUCTION of 2026-09-14:
# "you rule on them please. i dont necessarily need IRFs to match other models or production, as long as they are economically sensible
#  and not crazy magnitudes they are fine". These answer the two principal questions of §1.-428 and §1.-430.

## R58 — THE EXIT TEST IS ECONOMIC PLAUSIBILITY (D2′), NOT RESEMBLANCE
A banded (shock, leg) cell is IMPLAUSIBLE in a regime if **(a)** |x| > **3×** the band's FAR edge, or **(b)** its LEAD-LOBE sign (the path's value
at the first quarter |x| reaches 25 % of its own peak) is opposite to an AGREE class consensus **and** |lead| ≥ **1.0×** the band's NEARER non-zero
edge. **Exit = D1, D2′, D3, D4 (anticipation), D5 all PASS.** The 80 % class count, the 2×-nearer-edge list and the HY bracket PRINT as
disclosures and no longer block. Clause 6 is narrowed: a new beyond-2× cell kills only if it is also implausible under (a).
⚠ **Disclosed revision:** R58's first scoring used the extremum's sign and a 25 % materiality; it listed 17 instances, several of them late
lobes on biphasic paths (eps_g imports: +0.38 early, −0.39 late) and 0.04 pp policy-rate wiggles. The sign test was moved to the lead lobe and
materiality to 1.0× after seeing that list, on the principal's stated standard; the 3× magnitude rule was not moved.

## R59 — clause 3′ materiality
A NEWLY lost class sign is IMMATERIAL (pinned OPEN, disclosed, not a kill) when the lead lobe keeps the class sign or the wrong-signed value is
below 1.0× the nearer edge. R54 and R50 are checked first and unchanged; sign-only rows (no edge) keep the kill.

## R60 — §1.-428 (the parked demand gap): NEITHER LOCK IS TOUCHED
`theta_dem = 0` and `res_carry = 'hosts'` stand. Rows **11.1** (production's live employment target) and **10.2** (forward wage-slack PV under
MCE) are CLOSED as not required: parity with production is no longer the objective, and AUSPAC's own employment target and VAR wage
expectations give bounded responses. The MCE regime of record is disclosed as forward on the PAC hosts and permanent income, with wage/price
expectations VAR-based and the term premium/foreign block exogenous — a stated deviation from production's REGIME=1.

## R61 — §1.-430 (the unattainable 80 % exit): ANSWERED BY R58
The inherited-miss ceiling is moot under R58: a cell outside the comparator band is acceptable if it is plausible.

# v6 — 2026-09-16, THE dd-FORM PRODUCTION CHARTER (register §1.-452; prompt research/model_build/programmes/dd_form_production_2026-09-16/prompt.md)

## D0 — LONG-RUN NEUTRALITY IS THE EXACT TIER, AND IT IS A WALL
The scoreboard gains **D0** above D1 (`check_lr_neutrality.py`, called by `check_three_regime.py`; instrument `run_lr_probe.m`,
report `auspac/probes/lr_neutrality_report.txt`, pin `auspac/aux/lr_pin.txt`). D0 PASS = every LR1–LR4 wall row passes at T = 400
in every regime and every arm solves in every regime. **A NEW failure is a KILL**; a failure standing in `lr_pin.txt` is OPEN with its
owning phase; a shrinking row set is a KILL. Tolerances (PRINCIPAL RULING R67, §1.-453 — supersedes §1.-452 item 1's ±0.02/±0.01): ±0.05 on
quantity and real-wage responses, ±0.05 pp on gaps and annualised rates (§1.-453's stated extension), LR3 `max(1e-3 × own peak, 1e-4 in log/fraction units)`. Price LEVELS under LR3 are reported,
not walled (§1.-452 convention i).

## R58 / clause 3′ — UNCHANGED
D2′ plausibility and D3 class sign (with R50, R54, R59) remain the BALLPARK tier's walls; D4 anticipation stays a wall in HY/MCE.

## RETIRED FROM THE EXIT LINE
- the **80 % inside-band count** and **D2c (R64)**: printed and pinned, never an exit test;
- **production parity** in every form (the shock battery's TIER 1/2/3, the equivalence battery, Check Z's DEFECT object): runnable for
  the one N0 battery `L98A`, then removed from `run_step.sh` by register entry.
- The exit token now reads `EXIT CONDITION MET (charter §13) -- D0-D5 PASS`.

## R60 — PARTLY SUPERSEDED
R60's first sentence ("`theta_dem = 0` and `res_carry = 'hosts'` stand") is superseded for **`theta_dem`** by §1.-452 item 3: the lock is
reopened for Phase N1 because LR1 requires the demand gap to close. `res_carry = 'hosts'` is untouched (it is a baseline-construction
choice and every D-line differences two solves).

# v7 — 2026-09-18, ROW N1.3's MEASUREMENT AND THE RE-ORDER (register §1.-462)

## ⛔ CORRECTION TO v6's "R60 — PARTLY SUPERSEDED": §1.-452 ITEM 3 WAS WITHDRAWN ON 2026-09-17
v6's last block says the `theta_dem = 0` lock is "reopened for Phase N1" under §1.-452 item 3. **§1.-458 withdrew that item** —
§1.-220 is a PRINCIPAL instruction on this exact term ("its not necessary unless the model is written badly"); the remedy for a
drifting demand gap is the **adding-up** (N1.0's alignment, landed `L102A`), never `theta_dem > 0`. This file is append-only, so
v6's block stands as written and is corrected here: **R60's first sentence holds in full again — `theta_dem = 0` and
`res_carry = 'hosts'` stand.** Nothing in Phase N1 or N2 may propose `theta_dem > 0` without a new principal ruling.

## R68 — PHASE N2 RUNS BEFORE ANY THIRD N1.1 ATTEMPT (provisional, reversible by a register entry)
Ground: N1.1's eight new D0 failures are, measured (§1.-462), **six floor-marginal rows of a pre-existing slow forward-regime mode**
(83–98.5 % of the LR3 wall already spent on the model of record, tipped by ×1.2–×2.3) **plus two `cum_B_G` rows at ×42 and ×242**.
All eight are LR3, and `auspac/aux/check_lr_neutrality.py:39` already records `OWNER['LR3'] = 'Phase N2'`. N1.1 is being stopped by
rows it does not own.

⛔ **R68 changes only what runs next.** It does **not** widen D0, relax LR3's `max(1e-3 × own peak, 1e-4)` floor, pin any of the
eight as EXPECTED, or license landing N1.1 with them open. **N1.1 stays BLOCKED.**

⭐ **Acceptance test for N2's slow-mode row, set by the measurement, not by the floor:** the Q200/Q400 ratio must FALL on the `eps_s`
arm (record 0.86–0.87 on `AU_K`/`AU_KB_NM`, half-life ≈ 1000 quarters). A `dev@T` under the floor at a 1000-quarter half-life is an
accident of the horizon, not neutrality, and is not a pass for this row.

# v8 — 2026-09-19, R69 (register §1.-464)

## R69 — THE PRODUCTIVITY SLOWDOWN IS THE AUSPAC's BGP; `au_g_*` FOLLOW THE TREND EXTRAPOLATION
PRINCIPAL RULING, asked in session with the measurements. The typed growth constants `au_g_c/g/ib/ih/m/x/y` take the **recent-window
trend drift** (≈0.556 %/q), the rate the forward trend extrapolation and potential `AU_QN_NM_L` (0.55635) already use — not the
full-sample 0.74573 that matches production's `g_y`. ⭐ The baseline's linear drift was the **inconsistency** between the constant and
the extrapolation, not an error in either: `AU_K_DW_G` parks at `growth(AU_IH) − au_g_ih/100` and that constant is then added to an
accumulating level every quarter.

⚠ **DERIVE, NEVER TYPE.** `au_g_*` must be computed by the same routine that extends the trends. Typing a number re-creates this
defect at the next window revision.
⛔ R69 rules the model's BGP convention only. It is not a forecast of Australian productivity, and it does not by itself authorise
any re-estimation its blast radius may imply.

# v9 — 2026-09-19, R70 THE HORIZON, and the workflow to the declaration (register §1.-468)

## R70 — T = 200 IN EVERY REGIME; CONVERGED BY Q200 OR FAILED
PRINCIPAL RULING ("on the horizon, let's make it T=200, if it hasn't converged by then it never will"). **D0 is scored at
T = 200** in R0, HY and MCE (half-horizon Q100). v6's "at T = 400" and charter §11.9 are superseded. `LR_T ≠ 200` is
DIAGNOSIS ONLY and carries the `DIAGNOSTIC — NOT SCOREABLE` token. The MCE terminal at T = 200 is part of the model's answer:
**no T = 200 verdict is re-litigated with a longer-horizon number**, and **no row may propose a longer horizon as its remedy** —
a slow mode is a defect owned by N2.2 (acceptance: SETTLED at Q200 and Q100/Q200 ratio ≤ 0.5 on the `eps_s` MCE capital rows;
v7's "the Q200/Q400 ratio must FALL" is restated at the new horizon).

## THE SETTLED CLAUSE (provisional implementing convention, §1.-468; reversible by a register entry)
A wall row PASSES only if `|dev@T − required| ≤ tol` **and** `|x(T) − x(T−40)| ≤ tol`. A row inside the band but still
travelling through it is FAIL (verdict word `MOVING`). HDEP stays a printed disclosure. The probe prints `dev@T-40` as a
12th `LRROW` field; `check_lr_neutrality.py` recomputes SETTLED from the printed numbers and REFUSES to score an 11-field
report as D0 (row W0.1). `lr_pin.txt` is re-pinned at T = 200 by hand (row W0.2) citing §1.-468; the T = 400 count is history
and the change between the two instruments is NOT a kill.

## THE WORKFLOW TO THE DECLARATION
`research/model_build/programmes/dd_form_production_2026-09-16/WORKFLOW_TO_DECLARATION_2026-09-19.md` supersedes `DRIVER.md` for phases, sequence
and exits (phases W0 · N2 · N1r · N3 · F · E · D). R68's order stands (N2 before N1.1's third attempt). FB.6's ⛔ stands:
no battery launches on a swapping machine and no solver-performance row opens before W0.2's unswapped denominator exists;
if the T = 200 forward setup cannot complete unswapped, the programme reports hardware and attempts nothing else on the
exact tier. R58, clause 3′, R60 (`theta_dem = 0`, `res_carry = 'hosts'`), R67 (±0.05) and R69 are unchanged.

# v10 — 2026-09-19, R71 THE MINI BATTERY (register §1.-470)

## R71 — THE ITERATION INSTRUMENT IS ONE ARM PER WALL, THREE REGIMES, T = 200
PRINCIPAL DIRECTION, 2026-09-19 ("scale back the battery in this workflow to a single forecast under all regimes to
check for convergence and only 1 shock (prod perm 1 % increase)"), then scoped in session to **one arm per wall**.
`auspac/run_mini.sh` is the instrument: default arms `eps_pop_bar_B` (LR1) · `eps_eff_bar` (LR2, the principal's named
shock) · `eps_s` (LR3) · `eps_pibar_perm` (LR4), all three regimes, R70's T = 200. **Every row is checked with the mini
battery on every iteration; `run_step_fast.sh` runs only before a LANDING or when a re-pin is due.**

⛔ **THE MINI BATTERY IS A DIAGNOSTIC AND CANNOT BECOME D0.** Ruled by the principal in the same session, against the
alternative of making the reduced set scoreable. `LR_ARMS` downgrades the probe's own token, so
`check_lr_neutrality.py` reads NOT MEASURED and exits 2, `lr_pin.txt` is untouched and no ratchet moves. `run_mini.sh`
**writes no `.done` token** — a token is what a LANDING cites (Check O S2) — and runs the scoreboard at the end
expressly to show it reads NOT MEASURED. D0, the pin, and Phase D's declaration still require a full-arm battery.

⚠ **WHAT A MINI RUN DOES NOT MEASURE, and may never be reported as passing:** the 10 arms outside the default set —
most of LR2 and **seven of eight LR3 arms**; and **D1 solves, D2′ plausibility, D3 class sign, D4 anticipation and D5
harness walls**, every one of the other eight MATLAB legs. A row's prereg states which of these its claim needs and
schedules the full battery accordingly.

⚠ **`eps_s` is the LR3 representative on a stated ground, not by convenience:** §1.-462 measured the slow
forward-regime mode worst there (Q400/Q200 0.86–0.87, half-life ~1000 q), so it is the hardest test of R70's settled
clause, and N2.1 pre-registers it first. ⛔ **N2.3's own subject is NOT in the default set** — `cum_B_G` blew up ×42 on
`eps_c` (MCE) and ×242 on `eps_pibar_au` (HY) — so that row **must** add its arm via `MINI_ARMS` and say so in its
prereg.

⚠ **`class_table_report.txt` is an INPUT, not just a leg.** `lr_probe.m:84-89` parses the LR3 arms' normalised impulses
while building the arm table, *before* the `LR_ARMS` filter. Dropping the class-table leg from the iteration loop is
fine; deleting its report breaks every mini run, including ones that select no LR3 arm.

## THE HARDWARE STOP IS NOT TRIGGERED (measured, 2026-09-19)
W0.2's stop clause — "the LR leg cannot set up MCE/HY at T = 200 unswapped ⇒ the programme stops with a hardware
recommendation (≥ 16 GB)" — **does not fire**. All three regimes set up and solved at T = 200 in **3 m 08 s** on a
machine that was **swapping** (2.36 GB swap used, 64 MB free pages), with no-shock reference residuals of 1.125e-15
(MCE) and 2.129e-15 (HY). §1.-467's 160-minute failure was a **cold `pf_setup_cache`**; the cache is warm. FB.6's rule
still governs the FULL battery; it does not govern a mini run.

# v11 — 2026-09-21, R73–R75: the ECB-MC-form ratifications, the tiered cadence, and the CONVERGING clause (register §1.-495)

PRINCIPAL DIRECTION, 2026-09-21 ("i want something close to the ECB-MC approach (except obviously that AUSPAC has multi-industries)";
then, on the decision table put to them, "ok, implement that in order you recommend").

## R73 — THE CADENCE IS TIERED; THE FULL BATTERY RUNS AT PHASE EXITS ONLY
Tier 0 the R0 diagnostic (22 s, every idea) · Tier 1 a mini with the arms the row needs (~6 min, every build) · Tier 2 the LR probe
alone, all arms, three regimes (the scoreable D0 count, end of each stage) · Tier 3 the class table alone (when short-run dynamics are
touched) · Tier 4 `run_step_fast.sh` (overnight, PHASE EXITS ONLY — about four to declaration). This replaces the workflow's
"25–35 landing batteries". A row is BUILT on Tier 0/1 evidence and stays `OPEN` in the ledger until a Tier 4 token lands it.
WHY: the closed baseline makes the forward exhibits ~4× slower (L111A: PF phase 2.5 h), and a battery launched on a state about to
be replaced held the only MATLAB slot for three hours (§1.-493).

## R74 — RATIFIED (each was PROVISIONAL; each is ECB-MC's form unless marked)
(a) the closed (`'rebase'`) baseline is the default — an add-factored projection, simulations as deviations from it;
(b) N1.13: the employment target reads the level output gap with long-run elasticity **1.0** — ECB-MC's target is the labour-demand
    condition `n* = mc + log(1−α) + y − w`, unit elasticity on output (wp3119 A.2.2), NOT 1/(1−α);
(c) N3.3: the CPI-level error correction — ECB-MC eq. (38), `p* = (1−ω)p_y + ω p_m`. §1.-268's revert was a parity verdict and stands as measured;
(d) N3.1/N3.2: the inflation target is an exogenous state and the LR4 arm shocks it — ECB-MC eq. (37) and its "Inflation Target" VAR state;
(e) ⚠ **A DISCLOSED DEPARTURE:** the export target keeps its domestic-supply legs (N1.10/N1.10c). ECB-MC eq. (19) has none — supply reaches
    exports through relative prices — but resource exports are supply-determined and priced in world markets. It belongs with the
    multi-industry structure and must be disclosed as AUSPAC-specific wherever the export block is described;
(f) R72 (a row a correct fix newly EXPOSES is re-pinned, not a kill) is ratified as a process rule.
TO BUILD under the same direction: **N3.4** (rate-level readers follow a PERCEIVED target — ECB-MC's long-term attractors are perceived
states), **N1.14** (ECB-MC's real-wage term in the R0/HY employment target, gap form; row 12.7's kill is its prereg), and **N2.2g**
(the current-gap wage slack) IF its mini holds the supply arms.

## R75 — THE CONVERGING CLAUSE: AN AMENDMENT OF R70, BY THE PRINCIPAL WHO MADE IT
R70 read "converged by Q200 or FAILED". AMENDED: a wall row that is **monotonically converging with the right sign** at Q200 is
`CONVERGING` — **accepted and disclosed**, not a FAIL. The wall stands in full for a row that is **parked, diverging or wrong-signed**.
WHY: ECB-MC reports four-year shocks as deviations from steady state and states no long-horizon convergence standard
(`[assumed-absent]`: none found in wp3119); Q200 exactness is stricter than the family's own practice, and a PARKED row is the real defect.
OPERATIONAL DEFINITION (provisional implementing convention, reversible by a register entry): with `d(t) = dev@t − required`,
CONVERGING iff `|d(200)| < |d(160)| < |d(100)|` AND `sign d(200) = sign d(100)` AND `|d(200)| ≤ 0.5·|d(100)|` — the distance at least
halves over the second hundred quarters, which is R70's own N2.2 acceptance ratio. Everything else outside the band is FAIL as before.
UNCHANGED: T = 200 is the only scoreable horizon; no row may propose a longer horizon as its remedy; the MOVING verdict still fails a
row that is INSIDE the band but travelling through it. ⚠ NOT YET IN THE INSTRUMENT: `check_lr_neutrality.py` and `lr_probe.m` still
score R70 as written until row **W0.5** lands; until then a CONVERGING count is a hand adjudication and must be labelled as one.

# v12 — 2026-09-21, R76 THE LR3 BAND FOR STOCK RATIOS (register §1.-498)

## R76 — STOCK RATIOS ARE SCORED AGAINST 0.05 % OF GDP, NOT THE FLOW FLOOR
PRINCIPAL RULING ("ok, change the band"), on the question put in §1.-497. LR3's tolerance is `max(0.1 % of the row's own peak, floor)`.
The floor stays **0.01** for every flow, level and gap row (R67's LR3 rule, unchanged) and becomes **0.05** — R67's own number for
levels — for the two STOCK-TO-GDP RATIOS LR3 walls: `AU_NFA_GDP` and `AU_W_G_GAP` (both printed in % of GDP). WHY: a stock integrates
every quarter's flow, so a 0.01 %-of-GDP band asks more of the stock than of the flows that build it; and ECB-MC states no NFA
stabiliser at all (`[assumed-absent]`). The SETTLED clause uses the same tolerance as the band, as it always has. `kappa_nfa = 0`
stays closed; `au_theta_nfa` is not touched by this ruling. Implemented in `lr_probe.m` (`ABSF_STOCK`, `STOCK_RATIOS`); the printed
tolerance field carries it, so `check_lr_neutrality.py` needs no change. A change of instrument is not a kill (workflow §0.6).

# v13 — 2026-09-21, ⛔ CORRECTION TO v11's R73: ITS STATED COST WAS WRONG (register §1.-505)
v11 gave as R73's reason that "the closed baseline makes the forward exhibits ~4× slower (L111A: PF phase 2.5 h)". **MEASURED FALSE.** The
machine's idle-sleep timer is one minute; L111A logged 35 sleep events and its solver time was 24 minutes (L110A: 9). Every runner script
now holds a `caffeinate` assertion. **R73's tiers stand** — on the reason that a battery must not be spent on a state about to be replaced —
**but Tier 4 is not known to be an overnight job**; it must be re-timed awake. v11's text is left as written and is corrected here.

# v14 — 2026-09-22, R77–R78: PROVISIONAL rulings taken under the principal's delegation of 2026-09-22 (register §1.-513, §1.-514)
⚖ **STATUS: PROVISIONAL.** The principal's instruction — "implement the decisions you recommend … design a workflow and implement it (without
waiting for review)" — delegates the adjudication; it does not make these the principal's own words. Each is reversible by a register entry, and
each is listed in `research/model_build/programmes/dd_form_closeout_2026-09-22/WORKFLOW_CLOSEOUT_2026-09-22.md` §4 for the principal to overturn.

## R77 — R59's LEAD-LOBE CLAUSE REACHES SIGN-ONLY ROWS (row N1.16)
R59 reads: a newly lost class sign is IMMATERIAL "when the lead lobe keeps the class sign or the wrong-signed value is below 1.0× the nearer
edge … sign-only rows (no edge) keep the kill". The second limb needs an edge; **the first does not**, and R59 withheld both from sign-only rows.
AMENDED: on a sign-only row a newly lost sign whose **R58b lead lobe keeps the class sign** is scored `R77 LEAD LOBE AGREES` — pinned OPEN,
printed every run, adjudication owed, NOT a kill. A sign-only row whose lead lobe is wrong-signed keeps the kill. R54 and R50 are checked first.
**THE GROUND, MEASURED (R0, 1 pp one-quarter markup shock, four 22-second runs, `r0_supply_diag_n116_*`):** GDP falls −0.127 % at Q6 — against
the pinned −0.135 @Q6, the first lobe is *unchanged* — and then rises +0.142 % at Q16. The second lobe is business investment (−1.03 % @Q6,
+1.33 % @Q14) and it is the **capital-gains leg of the user cost**: the markup shock lifts the VA deflator 1 % against capital-goods prices, the
expected relative capital loss raises the user cost, and as the deflator returns the same term runs in reverse — two lobes of equal integral *by
construction*. None of `au_b_ecm_pc`, `au_nlive`, `au_nsec` set to zero removes it (+0.147 / +0.125 / +0.148). The argmax therefore chooses between
two lobes 10 % apart, and the class consensus (output falls, the rate rises) describes the first. The R58b lead lobe is ≥ 25 % of the path's own
peak by definition, so the clause cannot be met by a rounding-scale value. Controls C19/C20 (`check_three_regime.py --selftest`, 24/24).
⚠ STATED LIMIT: it reads the lead lobe's sign, not the lobes' integrals; a path whose wrong-signed second lobe is many times the first would
also pass, and is caught only by D2′ where a band exists.

## R78 — PHASE F: EVERY ABSENT FEATURE CARRIES A FINAL GROUND (workflow row F.1)
`DEFERRED` ("constructible, not built") is not a final ground (WORKFLOW_TO_DECLARATION §2.3). Check C's vocabulary gains **DATA-BLOCKED** and
**OUT-OF-CHARTER**; `DEFERRED` stays legal but is ratcheted in `coverage_pin.txt` at **0**. The 28 rows that read DEFERRED on 2026-09-22 were
adjudicated (`research/model_build/programmes/dd_form_closeout_2026-09-22/apply_F_grounds.py`): 3 BUILT (`ca_gap`, `gni_gap`, `tbn_gdp` — constructible only since N2.1
and M2), 4 DATA-BLOCKED (energy import volumes), 6 DESIGN (ll-form trend levels, world demand as a law, the GDP(E) supply reconciliation, the
non-farm level), 3 OUT-OF-CHARTER on `alpha_c_r = 0`, 12 OUT-OF-CHARTER as reporting rows with no consumer. ⚠ The last group is the ruling a
principal is most likely to overturn: "no consumer" is a fact about today's RDP tables and forecast products, and each note keeps its recipe.

# v15 — 2026-09-22, R79: ONE WAGE-SLACK FORM IN ALL THREE REGIMES, AND THE CES REAL-WAGE LEG RE-ADOPTED (register §1.-514) — PROVISIONAL, as v14

## R79 — ROW N1.15: ECB-MC's WAGE-SLACK FORM IS THE BASE MODEL's; `AUSPAC_NLEG` DEFAULTS TO `ygap_rw`
R74 adopted ECB-MC's wage-slack form — a current lagged unemployment gap at the impact-preserving coefficient `au_w_kappa*(1-beta_w)/100` — for
MCE alone, because N2.2g was an MCE row. R0 and HY kept production's belief-VAR present-value literal, which loads the policy rate directly.
MEASURED (§1.-514): that literal is what made the real product wage fall 1.4 % on a 100 bp tightening, the defect (N1.15) on which the
principal's CES real-wage leg (ruling of 2026-09-21, "i like the model CES consistent number") was withdrawn. EXTENDED: the form is applied to
the BASE model (`apply_wage_slack.m`), so all three regimes carry one wage equation; `AUSPAC_WAGE_SLACK=pv` rebuilds the literal as a control.
With it the principal's leg keeps unemployment's sign, so `AUSPAC_NLEG` defaults to `ygap_rw` — the ruling's precondition is now met.
WHAT IS NOT TOUCHED: the insulated belief VAR (it still drives every PAC expectation), `kappa_w`, `lambda_rw_lvl`, the price target (row 11.14).
⚠ THE COST THE PRINCIPAL SHOULD WEIGH: the year-ended CPI response to 100 bp falls to about −0.055 pp — inside the class band at its weak
edge, below the RBA comparator (−0.10…−0.25). Reverting is one environment variable and a rebuild.

# v16 — 2026-09-22, R80: THE FEER LANDS WITH ONE MCE CLASS SIGN PINNED OPEN (register §1.-518) — PROVISIONAL, as v14/v15

## R80 — ROW N4.2 (the FEER) is LANDED; `MCE eps_wdr/unemployment_rate_pp` is pinned OPEN as ROW N4.3, not scored as the stage's kill
The principal chose option (a) of §1.-516 and ruled earlier that blocked rows proceed under provisional rulings. Battery L114A: D2′ PASS for the
first time, D0 no new failure, three class signs regained, ONE lost — MCE's unemployment after a permanent world-demand rise (+0.04 pp at Q160).
GROUND: the disconnect is MCE's labour block's and predates the row (§1.-516: MCE's u-gap closed while its output gap stood at +0.15 on the same
arm); the FEER exposes it as a sign. ⛔ STATED PLAINLY: under clause 3′ as written this is a D3 KILL; R80 substitutes a pinned OPEN row for the
kill on this one cell only. Reverting the FEER is the three `apply_N4_2*.py` files' edits undone (six files, listed in the spec) and a rebuild.
N4.3 owns the MCE labour response to permanent demand shocks; no other stage may cite R80.

# v17 — 2026-09-23, R77–R79 RATIFIED, R80 RETIRED AS SPENT (register §1.-523)
The principal's instruction of 2026-09-23 ("implement your recommendation for ruling r77-r80") converts the recommendation of the close-out
workflow (§4) into rulings. **R77, R78 and R79 are no longer PROVISIONAL: they are the principal's rulings**, on the record below. **R80 is
RETIRED, not ratified**, because the ground it exempted no longer exists.

## R77 — RATIFIED. R59's lead-lobe clause reaches sign-only rows.
The controls (C19/C20, `check_three_regime.py --selftest`) stand; the stated limit stands (it reads a sign, not an integral; D2′ is the
magnitude wall where a band exists).

## R78 — RATIFIED. Every absent feature carries a final ground; `DEFERRED` is ratcheted at 0.
Including the twelve OUT-OF-CHARTER reporting rows with no dd-form consumer — the group flagged as the one most open to overturning. Ratified
as they stand; each note keeps its recipe, so re-opening one is a one-row edit of `coverage_map_pin.txt` and a Check C run.

## R79 — RATIFIED, WITH ITS COST ON THE RECORD. ECB-MC's wage-slack form is the base model's; the CES real-wage leg is the default.
The year-ended CPI response to a 100 bp tightening is about −0.055 pp: inside the class band at its weak edge, **below the RBA comparator
(−0.10…−0.25)**. Comparators warn and do not block (CLAUDE.md, 2026-08-18); the principal accepts the number with this line beside it. The
control `AUSPAC_WAGE_SLACK=pv AUSPAC_NLEG=ygap` still rebuilds the prior form.

## R80 — RETIRED (SPENT). No cell is exempted by it.
R80 pinned `MCE eps_wdr/unemployment_rate_pp` OPEN so that N4.2 (the FEER) could land past a D3 kill. Row N4.3 (§1.-519) found the lost
sign was a stale string in the MCE builder, not a labour-block pathology; fixing the object REGAINED the sign on L115B, and the cell is no
longer in `three_regime_pin.txt`'s `D3_OPEN`. N4.2 therefore stands on D3 PASS. ⛔ R80 may not be cited for any other cell; a future D3 kill
is a kill.

# v18 — 2026-09-23, R81: ONE LR3 ROW PINNED OPEN AT IG2's LANDING (register §1.-541) — THE PRINCIPAL's RULING

## R81 — `LR3/eps_pibar_au/MCE/AU_NFA_GDP` is pinned OPEN, owner Phase N2; it is not scored as ROW IG2's D0 kill
PRINCIPAL RULING, 2026-09-23, on the question put to them with the numbers: "Pin OPEN, owner N2". Battery L119B (ROW IG2, market GVA the exact
demand residual): the MCE row reads **−0.0516** % of GDP at Q200 against R76's ±0.05 stock-ratio band, **3 % over**. It read **−0.0406** on L116B,
81 % of the band already spent. R0 (+0.0225) and HY (−0.0308) pass. The arm, the temporary `eps_pibar_au` shock, already carries eight open LR3
rows owned by Phase N2, the slow forward-regime mode (§1.-462, R68). GROUND: a floor-marginal tip of a pre-existing slow mode, not a new mode.
⛔ STATED PLAINLY: under ROW IG2's own spec this is a D0 KILL, and R72 does NOT cover it (no other regime fails the row). R81 substitutes a pinned
OPEN row for the kill on this ONE cell only; it may not be cited for any other cell, and a future D0 kill is a kill. The row stays in `lr_pin.txt`
with both numbers until Phase N2 owns it. Reverting ROW IG2 is the pre-build snapshot restored and a rebuild.

# v19 — 2026-09-24, R82: TWO MCE MOVING ROWS PINNED OPEN AT IG5's LANDING (register §1.-554) — THE PRINCIPAL'S RULING

## R82 — `LR4/eps_pibar_perm/MCE/RER` and `LR3/eps_pibar_au/MCE/AU_Y_GAP` are pinned OPEN, owner Phase N2; they are not scored as ROW IG5's D0 kill
PRINCIPAL RULING, 2026-09-24: "make the decisions you recommend", on the recommendation of §1.-553 — pin both rows OPEN with owner Phase N2 in
R81's form, and re-land IG5 (the market employment host). **The measurement (L122A, re-measured on L124A at the same model hash):**
- **RER row:** Q160 +0.0604 → Q200 +0.0086, a 40-quarter change of 0.0519 against the 0.05 settle tolerance. At L121A it was 0.039: 78 % of
  the band already spent by a pre-existing mode.
- **Output-gap row:** −0.0120 → +0.0003, a change of 0.0123 against 0.01.
- **Both are MOVING, not outside the band.** Both sit in the slow forward-regime MCE mode that Phase N2 owns (§1.-462, R68), and both
  swing into Q200 as the terminal pulls the path in.
- **The GROUND:** floor-marginal tips of a pre-existing slow mode by a row that otherwise passes D1–D5 and regains a class sign. It is not a
  new mode.
- ⛔ **STATED PLAINLY:** under v6 each is a D0 KILL, and R81 does not cover them (R81 is one cell only). R82 substitutes pinned OPEN rows for
  the kill on these TWO cells only; it may not be cited for any other cell, and a future D0 kill is a kill.
- The LR4 row's owner is set to Phase N2 by hand (the instrument's default for LR4 is Phase N3); the ground is the mode, not the wall.
- **Reverting IG5** is `git revert` of its landing commit, then the pilot and the calibration.

# v20 — 2026-09-24, R83 + R85: PC0′'s LANDING — THE `LR3/eps_pibar_au` SLOW-MODE ROWS PINNED OPEN, AND WALL E2a READS INFLATION OVER THE IMPACT PHASE (register §1.-565, §1.-566, §1.-567) — THE PRINCIPAL'S RULING

## R83 — the 17 `LR3/eps_pibar_au` rows L128A/L128B found NEW are pinned OPEN, owner Phase N2; they are not scored as ROW PC0′'s D0 kill
PRINCIPAL RULINGS, 2026-09-24: "ok implement what your recommend" (on §1.-565) and "implement as you recommend" (on §1.-566). Pin the rows OPEN with owner Phase N2 in
R81/R82's form, and re-land PC0′ (the price block compares ACTUAL levels, `X_L + AU_P_STAR_L`, in its 11 mixed readers).

**The cells** (all on the one arm `LR3/eps_pibar_au`, a temporary anchor shock):

| regime | objects |
|---|---|
| R0 | AU_G, AU_HH_COR, AU_Q_NMK_L |
| MCE | AU_G, AU_HH_COR, AU_IG, AU_Q_NMK_L, AU_YER |
| HY | AU_G, AU_HH_COR, AU_IG, AU_K, AU_KB_NM, AU_Q_NMK_L, AU_YER, AU_YSTAR_L, K_over_YSTAR |

**The measurement** (L128A, re-measured on L128B and on the landing battery L128C, at the same model hash):
- **The same cells were displaced in the RECORD, larger and opposite-signed, and were accepted there as R75 CONVERGING.** HY at Q200,
  record → PC0′:

  | object | record | PC0′ |
  |---|---|---|
  | K | +0.152 | −0.066 |
  | KB_NM | +0.289 | −0.128 |
  | HH_COR | +0.070 | −0.030 |
  | YER | +0.051 | −0.019 |

- **Under PC0′ the Phase-N2 slow mode peaks late**, near Q160 (HH_COR HY +0.003 / −0.049 / −0.030 at Q100/Q160/Q200). R75's
  monotone-halving test therefore fails, although every magnitude is smaller.
- **The price side behaves as designed on this arm:** `AU_P_STAR_L` shifts +3.62 permanently, the actual VA deflator does not move, and
  every actual relative price is within 0.01 by Q200.

**The GROUND:** a pre-existing slow mode re-phased by a row that heals 6 pinned-OPEN cells, including both of R82's (LR3 HY RER; LR3 MCE
NFA_GDP, X, Y_GAP, RER; LR4 MCE RER). It also makes LR4 exact on the price and real sides, and removes an unbounded LR4 drift in
`AU_I10Y_GAP` (+438 at Q200 in the record).

- ⛔ **STATED PLAINLY:** under v6 each is a D0 KILL, and neither R81 nor R82 covers them. R83 substitutes pinned OPEN rows for the kill on
  these cells only; it may not be cited for any other cell, and a future D0 kill is a kill.
- **Reverting PC0′** is `git revert` of its landing commit, then the pilot and the calibration.

## R85 — wall E2a (`pf_e2_e3.m`) reads CPI inflation's sign over the IMPACT phase Q1–12; GDP stays on Q1–40
PRINCIPAL RULING, 2026-09-24: "implement as you recommend", on the recommendation of §1.-566.
- **Why:** the wall tests the DIRECTION of the response to a tightening. Under PC0′ the one failing cell (AUSPAC-R0, E2) turns from
  −0.0176 @Q4 to +0.0176 @Q23 over Q1–40. The late positive overshoot is the price-level catch-up that makes relative prices neutral, not
  the response's direction. The single-shock response (−0.0155 @Q4) and every other cell were unchanged.
- **What changes:** only the window over which the INFLATION sign is read. GDP's sign, the E2b magnitude wall and E3a–c are untouched.
  The Q1–40 extremum is still printed on every run (the "R85 disclosure" line), so a sign change there stays visible.
- ⛔ **This is a re-read of a correctness wall after a result, taken by the principal, not by the session.** It may not be cited to
  re-window any other wall.

# v21 — 2026-09-25, R88 + R93 + R94: THE WORKFLOW-TO-PRODUCTION RULINGS THAT CHANGE SCORING (register §1.-579) — PROVISIONAL, taken under the principal's delegation "make the rulings for me"

## R88 — D2 is scored on ALL banded cells; R64's INHERITED exclusion (D2c) is RETIRED
- The charter (§1.-452) retired production as the benchmark. A cell production also misses on the same side is therefore AUSPAC's
  to fix, and it stays in D2's denominator. `check_three_regime.py` prints ONE inside count per regime (all banded cells), the
  production column beside each cell as a COMPARATOR, and the INHERITED / AUSPAC-OWN cause labels as disclosure only.
- The ratchet re-bases on L135A: **16 / 21 / 15 of 40** (R0 / MCE / HY). A fall is disclosed and adjudicated in the landing verdict, as
  now; it is not a kill. The eight two-edge pins stand.
- ⛔ This does NOT make the 80 % count an exit test again (the charter retired it, v6). Exit is charter §13: D0, D2′, D3, D4, D5.
- Build: row P0.5 (a guard change, no model change; the scoreboard's own control — the R64 branch must be REMOVED, not bypassed).

## R93 — the class-band set: v2's five shocks are the exit set; v3 adds rows as DISCLOSURE-first
- New band rows (the LR arms' transitions, eps_c, eps_tp, the eps_i 10-y leg) enter `class_bands.txt` v3 with `[vec]/[read]/[stated]`
  provenance, NA where the class publishes nothing. **A new row is DISCLOSURE for its first landing battery** — pinned at the control's
  value, so a bar the control already fails or already passes is seen before it can kill — and only then may clause 3′ read its SIGN.
- Build: row P0.4.

## R94 — D4's HY-bracket clause stays a DISCLOSURE
- The class is split on the regime ordering (FR-BDF 2019/2026 amplify toward HY; ECB-(RE)BASE damps). Making the bracket a wall would
  choose a family; the charter chooses none. The anticipation clauses (E3a/E3c) remain walls.

(R89 R-CUT lifted for the dd-form model · R90 MI7b · R91 θ_dem reopened in P5 · R92 N1.14 closed by measurement · R95 the forecast
residual carry are recorded in register §1.-579; none changes a scoring rule, so none is carried here.)


# v22 — 2026-09-25, R96: THE SLOW-MODE FAMILY PIN (register §1.-591) — THE PRINCIPAL'S RULING ("implement your recommendations", on option (A) of `research/model_build/programmes/dd_form_production_workflow_2026-09-25/STATUS_AND_RULING_NEEDED_2026-09-25.md`)

## R96 — LR3 rows of the measured slow-mode family are pinned as a FAMILY, not cell by cell
- Ground: row N2.2k (§1.-590) measured the standing LR3 failures as ONE slow forward-regime object — the business capital stock's
  return through potential, and the NFA/FX flows it feeds. R83 pinned it cell by cell, so rows that move the forward regimes
  (F1 §1.-587, L1 §1.-588) were killed by unpinned SIBLINGS whose own values were at or near their tolerance.
- THE FAMILY: wall LR3; arms `eps_pibar_au`, `eps_ustar_B`, `eps_i`, `eps_g`; objects AU_G, AU_IG, AU_YER, AU_K, AU_KB_NM,
  AU_Q_NMK_L, AU_YSTAR_L, K_over_YSTAR, AU_HH_COR, AU_NFA_GDP, AU_X, RER; every regime. Owner Phase N2.
- A NEW failure on a family row is DISCLOSED with its Q100 / Q160 / Q200 numbers and pinned OPEN by the next hand `--repin`;
  it is NOT a D0 kill — **provided |dev@T − required| ≤ 3 × tol** (the agent's implementing safeguard, flagged: the pin absorbs a
  tipped marginal row, never a blow-up). Beyond 3 × tol, and on every row outside the family, a new failure KILLS as before.
- Implemented in `check_lr_neutrality.py` (`R96_ARMS`, `R96_OBJS`, `R96_CAP`); self-tests S18/S19/S20; control: the archived
  L137A (F1) and L138A (L1) reports score their 7 and 1 killing rows as R96 disclosures and nothing else changes.
- ⛔ Not changed: LR1, LR2, LR4; the LR3 tolerance; R70's horizon; R75's CONVERGING test; D1–D5.


# v24 — 2026-09-28, R143: TWO LR4 ROWS JOIN THE SLOW-MODE FAMILY (register §1.-687) — THE PRINCIPAL'S RULING ("for DP1, 2, 4 and 5, implement what you recommend", on the recommendation of §1.-680)
(v23 is R99, the no-worse-than-record cap, register §1.-614; it is implemented in `check_lr_neutrality.py` and cited there.)

## R143 — LR4/eps_pibar_perm/HY/{AU_K, AU_KB_NM} are family rows
- Ground: row DP1 (§1.-680) measured both at θ_h 0.323 as the same slow business-capital mode as R96's family: smaller at T than the
  record (+0.0595 / +0.1235 vs +0.0784 / +0.1573) but non-monotone, and settled at T = 400 (+0.0038 / +0.0073).
- EXACTLY these two rows (wall LR4, arm eps_pibar_perm, regime HY) inherit R96's treatment and caps (3 × tol; R99's no-worse-than-record
  via LR_REF): a new failure within the cap is DISCLOSED and pinned OPEN (owner Phase N3, R143), not a D0 kill.
- Implemented in `check_lr_neutrality.py` (`R143_ROWS`, `R143_OWNER`); self-tests S23 (the ruled row → OPEN), S24 (same object, another
  regime → KILL), S25 (another HY object → KILL); control: DP1's archived mini scores its two killing rows as family disclosures and
  nothing else changes; the L165A record's D0 is unchanged.
- ⛔ Not changed: every other LR4 row, LR1, LR2, LR3's family, the tolerances, R70's horizon, R75's CONVERGING test, D1–D5.


# v25 — 2026-10-30, R385: THE MCE TOTAL-CAPITAL ROW OF THE SAME ARM JOINS THE R143 FAMILY (register §1.-1086) — THE PRINCIPAL'S RULING ("Add to R143 family, re-battery", decided with the T = 300 test attached)
(R203, register §1.-775, added LR4/eps_pibar_perm/MCE/AU_KB_NM to `R143_ROWS` on 2026-10-09 without a version entry here; it is cited in `check_lr_neutrality.py`.)

## R385 — LR4/eps_pibar_perm/MCE/AU_K is a family row
- Ground: battery RVXL2 (§1.-1085; R375+R379+R380+R381+R384) killed on this one row at T = 200, +0.0503 vs tol 0.05 — the aggregate of R203's
  AU_KB_NM (+0.0924, pinned OPEN), enlarged by R384's re-derived pi_r (record +0.0336). At T = 300 it PASSES (+0.0113; AU_KB_NM +0.0205;
  the T = 200 control reproduced +0.050310), `evidence/rvx2/lr300/`. R143 took HY's AU_K and AU_KB_NM together; this is MCE's AU_K.
- It inherits the family's caps (3 × tol; R99 no-worse-than-record via LR_REF 0.033553, the record's dev@T).
- Implemented in `check_lr_neutrality.py` (`R143_ROWS`, `R143_OWNER`); self-tests S24 (control moved to R0 AU_K → KILL) and S24c (the ruled row,
  RVXL2's numbers → OPEN); 27/27 PASS. Re-scored on RVXL2's report: D0 OPEN, no new failure.
- ⛔ Not changed: every other LR4 row (R0 rows of the arm, other objects, other arms), LR1, LR2, LR3's family, the tolerances, R70's horizon,
  R75's CONVERGING test, D1–D5.
