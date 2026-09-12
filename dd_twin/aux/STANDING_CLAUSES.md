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

   - ⚖ **R8 (§1.-288):** a sign flip on a leg listed in the **R8 block** of `dd_twin/aux/equivalence_pin.txt` — a leg whose certified channel the twin does not carry, with "SIGN NOT LICENSED" in its own note and a twin response under 5 % of certified in every state measured — is scored **SIGN-NOT-LICENSED** and is **NOT a clause-3 kill** until the block that carries the channel lands; the leg stays an **OPEN DEFECT in Check Z** with a true note carrying the flip's numbers (the exemption is from clause 3 of a prereg, not from the ratchet), and adding a leg to that block takes a **register entry**, never a pin edit. Today the block holds one leg, `eps_pibar_au/real_exchange_rate_pct` (certified +0.9186 @Q16 through `alpha_s_uip·pv_i_uip`; twin ±0.01 in every state measured), carried as **Phase 3's acceptance test** beside row 1.3's five legs (§1.-280(3)), where its sign IS licensed and a wrong sign kills.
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
   principal ruling 1).** The twin has **no `stoch_simul` and no `check;` in any `.mod`** and is
   solved only by `perfect_foresight_solver` (`pf_solve_twin.m:254`), so **no twin artefact has
   ever evaluated a Blanchard–Kahn rank condition** — every row that reported clause 1 fully
   measured included a wall that was not, and row 1.2b pre-registered a prediction on it. It is
   REPLACED, not merely deleted, by the determinacy evidence the twin does produce, so the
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
`research/WORKFLOW_dd_twin_THREE_REGIME_PRODUCTION_2026-09-12.md` §1.2 and §2 are the authority.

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
`dd_twin/parity/class_bands.txt` v2's **SIGN column** (`AGREE+` / `AGREE-` / `SPLIT` / `NA`), read
by `dd_twin/aux/clause3_scan.py` and by `dd_twin/aux/check_three_regime.py`'s D3. Precisely:

1. **KILL** where the class says `AGREE+` or `AGREE-` and the stage **LOSES** that sign — i.e. the
   pre-stage value carried it and the post-stage value does not. A sign the twin **never** had is a
   standing OPEN disclosure, ratcheted, not a kill the next unrelated stage inherits.
2. **WARNING, never a kill,** where the class is `SPLIT` or publishes no sign: production's own
   sign movement is still **printed** — it is evidence about what changed — and it stops nothing.
3. **NEGLIGIBLE both sides is not a flip.** The v1 `_both_negligible` floor is kept verbatim: a sign
   that moved between two rounding errors is not a sign.

⚖ **A KILL RESTING ON A SINGLE-SOURCE `AGREE` MUST SAY SO.** `class_bands.txt` marks those `n=1`;
the scanner prints the marker beside the verdict. One model is a consensus of one.

### Retired WITH clause 3, and the reason is that they were exemptions FROM it

- **The R8 block.** It existed to exempt "a leg whose certified channel the twin does not carry"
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
⇒ **After R49 a wrong FX sign still stops a row dead. What no longer stops a row is the twin
failing to reproduce ITS OWN PREVIOUS NUMBER.**

**THE GROUND — two independent rows, two different pins, both measured (§1.-407, §1.-408).**
- **8.1**: `fx_phase_pin` is pinned at **exactly 0.000000**, the twin's own value when it had no
  FEER leg at all. A four-run horizon sweep classified the breach it blocks as a
  **`PHASE-PROPERTY`** — hump Q175, ratio 0.147809, **identical at T = 200/300/400** — i.e. a real
  stationary Dornbusch overshoot-and-reversal, the phase every comparator model has and the twin
  does not. **Production's own ratio is 0.929477.**
- **8.5**: `fx_q1_pos_pin` rejected a **4.5 % change at a tolerance of 2.000e-09** while *every*
  economic leg of `fx_ok` passed. **Production's own `s_gap(Q1)` is +3.735e-05 against the twin's
  −3.939e-02**, so the rejected change moved the twin **toward** production.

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
the entire PF half. From R51: `dd_twin/aux/spiral_state_pin.txt` records the STATE and its deciding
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
