# G10 EVIDENCE PACK — IS THE dd-TWIN PRODUCTION READY?

> # ⚠⚠⚠ ADDENDUM 2026-09-01 (LATER THE SAME DAY) — STAGE PQ1 MOVED FOUR THINGS THIS PACK ASSERTS
>
> ⛔ **THE BODY BELOW IS NOT EDITED AND MUST NOT BE.** It is the evidence the G10 word was given
> on at §1.-254, and its measurements were TRUE WHEN TAKEN. Rewriting a dated evidence record to
> match a later state would destroy the thing it exists to be. This addendum exists so that no
> reader quotes a superseded line as current. Register entry: **§1.-256**; commit `b1c96974`.
>
> | the pack says | as of PQ1 |
> |---|---|
> | *"`pf_monetary_irf`'s **DIRECTION leg fails**"* (and §7's "T16 did **not** fix it") | ⭐⭐⭐ **CLOSED.** `TIER 1 STRUCTURAL WALLS PASS`. Prices `+0.0309 %/q @Q1 (sign FALSE)` → `−0.0104 %/q @Q9 (sign TRUE)`, the other seven legs unchanged to 3–4 dp. `pf_e2_e3` also went `WALLS MISS` → **ALL WALLS PASS** |
> | **Z** carries **33** OPEN by design | **28** — five DEFECTs closed; still all pinned OPEN by design |
> | `endo 330 (aux 65) \| exo 115 \| param 683 \| ef004854ab30`; **TOTALGAP/INSIDE 99/12** | `endo 333 (aux 67) \| exo 116 \| param 688 \| 37693375f9ac`; ⚠ **TOTALGAP/INSIDE 100/11**, deliberately below the old bar, case written into `equivalence_pin.txt` |
> | §9's *"the objects packet's **~+24 rows**"* for this split | ⛔ **REFUTED. Coverage is UNCHANGED at 133/377 = 35.3 %.** Coverage counts **PORT ONLY** and `pQ_level_nm → AU_PQ_NM` stays **SUBST** — `dfd_ipd` is an EXPENDITURE deflator, `pQ_level_nm` a VALUE-ADDED price, and §1.-245(7) rules that substitution PERMANENT. **The "+24 rows" figure should be retired wherever it appears.** |
>
> ⭐ **WHAT DOES NOT CHANGE, AND IT IS THE PACK'S CENTRAL CLAIM:** the coverage **CEILING** and the
> reason G10 was declarable — *"a ruled cap is a production-ready property; an unruled one is a
> hole"* — are untouched. PQ1 bought **fidelity, not coverage**, which is what §1.-254(2)
> authorized it for. ⚠ **AND IT ADDED ONE REGRESSION:** `eps_pibar_au/policy_rate_ann_pp`,
> tiers 23 → 123, attributable to the FROZEN `AU_PI_M` carrying 21.62 % of the CPI's core weight.
> ⚖ **AND ONE OPEN DECISION:** Check W now FAILS because PQ1 **improved** two tokens of the
> **SEALED** parity record; re-freezing is a register decision, not a command-line flag.


<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b7e55738 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-01, updated 2026-09-01 after §1.-249 -->
<!-- twin: endo 330 (aux 65) | exo 115 | param 683 | mod_sha1 ef004854ab30 | COVERAGE 133/377 = 35.3 % -->
<!-- batteries this session: G0A (PHASE 0, landed) · G24A (S1.2 probe, killed and reverted) · CLEAN2 (cold clone, E7) · B1A (§1.-249 OPTION B, landed, 0 aborts) -->

> # ⭐⭐⭐ G10 IS DECLARED MET — FOR ITS STATED SCOPE, WITH THE COVERAGE CAP NAMED (§1.-254)
>
> §1.-234 made G10 PROVISIONAL and reserved the word for the principal. **The word was given on
> 2026-09-01.** This pack is the evidence it was given on.
>
> ⛔⛔ **THE DECLARATION DOES NOT SAY THE PORT IS COMPLETE, AND MUST NEVER BE QUOTED AS IF IT DID.**
> **The port does not converge to 100 %.** Coverage is **133/377 = 35.3 %** against a ruled ceiling
> of **53.3 % at eight objects, 59.4 % at twelve, and ~36 rows unlocked by no object at all.**
> What is declared is that the twin is **fit for the uses it states, with its ceiling written down
> rather than pending** — the project's own doctrine that *"a ruled cap is a production-ready
> property; an unruled one is a hole"* (§1.-245(7)).
>
> ⚠ **STILL TRUE, AND DISCLOSED AT EVERY READ:** `pf_monetary_irf`'s **DIRECTION leg fails**;
> **X** carries 1 OPEN (`beta_ct`); **Z** carries 33 OPEN by design; and **R6 stands — a PF path
> certifies EXISTENCE only, never parity or uniqueness.**

What follows is the evidence: each of the eight criteria, its measurement, **MET / CAPPED**, and
for the capped one **exactly what its ceiling is**.

---

# §0 THE ONE-LINE ANSWER

> **SEVEN of eight MET; E6 is PARTIALLY MET — bounded and stated, not finished.**
>
> ⚠ **A CORRECTION TO THIS PACK'S OWN EARLIER DRAFT, KEPT VISIBLE.** An intermediate version of
> this line read *"SEVEN of eight MET, and the eighth (E4) is MET IN SUBSTANCE"* and then
> *"EIGHT of eight"*. **Both mis-counted**: they treated **E6** as met when the table below has
> always carried it as ⚠ **PARTIALLY MET**. Corrected here rather than quietly re-typed, because
> an over-count in the one line a reader takes away is the most misleading error this document
> could contain. **E6 is the open one, and it is open for a stated reason: the port does not
> converge to 100 %.**
> ⭐ **E2 CLEARED ON 2026-09-01 (§1.-249)** — and it cleared *on the merits*, not by waiver.

⭐⭐ **WHAT CHANGED SINCE THE FIRST DRAFT OF THIS PACK.** E2's single abort was the PF phase-2
negative control, which had been testing a **binary proxy** (*does `pf_termpe` throw?*) for a
question the classifier was never asked. Under the principal's ruling (**OPTION B**, §1.-248) it
was **re-pointed** at the thing it means — measured directly, `AU_PQ`'s trend-off drift is parked
at `p = 0.44770` between the two BGP rates, **+0.2977 inside a pre-registered band** — so a
control that tests the spiral now **passes**. **Nobody had to dismiss anything.** Battery `B1A`
carries **0 aborts**; the Check W re-freeze, previously *mechanically impossible*, was **taken**;
and the three blocked PF exhibits ran for the first time since 01:19.

⛔ **THE ONE THING THAT DID NOT CHANGE: `pf_termpe`'s own 0.45 classifier.** It is a live safety
assert on the terminal condition, it was behaving correctly, and it was not touched. **No safety
wall was moved.**

| # | criterion | verdict | one-line reason |
|---|---|---|---|
| **E1** | GUARDS CLEAN | ✅ **MET, and stronger** | 17 guards; **Check W repaired FAIL → PASS** (re-freeze taken) and **Check U repaired** after it fired on the unblocked exhibits; the 2 non-passing carry adjudicated verdicts *with reasons in their own pins* |
| **E2** | BATTERY CLEAN (0 aborts) | ✅ **MET** (§1.-249) | battery `B1A`: **0 aborts**. The control is satisfied **on its merits** — the spiral is measured PRESENT — and the 3 blocked exhibits ran |
| **E3** | WALLS PASS | ✅ **MET** | PILOT ALL PASS; triple 0.0004 / 0.0072 / 0.0066 against 0.013 / 0.022 / 0.020 |
| **E4** | EVERY LEG ATTRIBUTED | ✅ **MET** (§1.-250) | **3 UNATTRIBUTED**, down from 19, by **reclassification not excuse** — 6 measured duplicates + 1 non-primary arm + 9 already in the Check Z pin; **no `ATTR` entry added or widened** |
| **E5** | DEFECTS RULED | ✅ **MET, and stronger than at handover** | all 33 carry written verdicts — and as of today they are all **true**, which 9 were not |
| **E6** | COVERAGE STATED AND BOUNDED | ⚠ **MET AS CAPPED** (§1.-254) | the criterion is *stated and bounded*, and it is: **35.3 %**, ceiling **53.3 % / 59.4 %**, ~36 rows unlocked by nothing. ⛔ The cap is **ruled**, not outstanding |
| **E7** | REPRODUCIBLE | ✅ **MET** | a cold clone reproduces **28 of 28 tokens**, the guard sweep, and every artefact byte-for-byte bar its provenance stamp |
| **E8** | DOCUMENTED | ✅ **MET** | Checks I / P / G / U all PASS, and U was **repaired** this session |

---

# §1 E1 — GUARDS CLEAN ✅ **MET**

`zsh dd_twin/aux/run_guard_sweep.sh` — **17 guards** (16 at handover, +Check Q):

```
B PASS · F PASS · C PASS · V PASS · R PASS · T PASS · S PASS · L PASS · Y PASS · D PASS
U PASS · H PASS · Q PASS · A GREEN · W PASS
X  1 OPEN  (S4:beta_ct)
Z  FAIL    (33 findings, all pinned OPEN by design — the ratchet is at ZERO)
```
⭐ **UPDATED 2026-09-01 (§1.-249): W went FAIL → PASS** — the re-freeze that was *mechanically
impossible* was taken from one battery set (§2.5). **Only ONE guard is now non-passing besides Z's
by-design ratchet.** ⚠ **And Check U was FAIL in between**: unblocking the PF exhibits fired it on
a stale README claim it had been unable to see for four batteries. Repaired, with a control.
[superseded: the pre-§1.-249 block above the update read `U PASS ... W FAIL`.]

**The criterion reads: *"Every guard either PASSES or carries an adjudicated verdict with a reason
in its pin. No guard failing without a pin line; no guard outside automation."*** All three
conditions now hold:

| guard | verdict | where the reason lives |
|---|---|---|
| **X** | OPEN, `beta_ct` | `twin_structure_pin.txt` — and **rewritten today** with the measured retry (§1.-246): the refusal's *verdict* confirmed, its *mechanism* refuted |
| **Z** | 33 OPEN DEFECT rows | `equivalence_pin.txt` — every row carries a named cause, and **9 of them were corrected today** from descriptions that were no longer true |
| **W** | ⭐ **PASS** (§1.-249) | re-frozen from the `B1A` set; the manifest records the lift, quotes the superseded impossibility block, and warns that hand-added prose there does **not** survive the next freeze — the durable home is the `register:` line |

⭐ **The "no guard outside automation" clause is CLOSED this session.** `run_guard_sweep.sh` is now
called by `run_step.sh` after every battery and its full output is recorded **in the `.done`
token**. A battery can no longer be spent without the guard state being made undeniable. This was
the root cause behind §1.-244: Check H was in *no* automated path and had been failing for a day
on a real defect.

**What changed today:** +1 guard (**Check Q**, pin-note freshness, with five controls demonstrated
to discriminate); Check U **repaired** FAIL → PASS; the sweep wired into the battery.

---

# §2 E2 — BATTERY CLEAN ✅ **MET** (§1.-249), and it cleared ON THE MERITS

`dd_twin/B1A.done`: pilot 0 aborts · **PF 0 aborts** · rb3a 0 · shock 0 · phase-attribution 0 ·
export 0 · equivalence 0. **`PF PHASE-2 PROBE: PASS`.**

### §2.1 WHAT THE ABORT WAS, AND WHY IT WAS NOT A MODEL DEFECT

The PF phase-2 **negative control** asserts that the *retired* trend-off terminal-PE derivation
still fails — i.e. that the unanchored disinflation spiral is still present. It tested that by a
**proxy**: *does `pf_termpe` throw?* `pf_termpe` classifies on
`min(|gObs−gR|, |gObs−gN|) < 0.45·|gN−gR|`, and writing `p = (gObs−gR)/(gN−gR)` it refuses exactly
when `p ∈ [0.45, 0.55]`. `AU_PQ` went **`p = 0.45128` (refused) → `p = 0.44770` (accepted)**: the
drift moved **0.79 %** and `p` crossed the edge by **0.0023**. The proxy flipped; the pathology did
not move. On the same run the other five hosts sat at `|p| ≤ 0.04137`. **Trap 62.**

### §2.2 ⭐⭐⭐ HOW IT CLEARED — OPTION B, NOT A WAIVER

The principal ruled **OPTION B** (§1.-248): re-point the control from the binary proxy to a
**direct, continuous** test of what it means. Executed at §1.-249.

| | |
|---|---|
| **the test now** | the spiral is PRESENT for a host iff `p ∈ [PLO, PHI]`; the control passes when PRESENT |
| **the band** | `PLO = 0.15`, `PHI = 0.85` — **pre-registered before any edit**, derived from the five **converged** hosts (3.6× the largest, 0.041355), **not** from `AU_PQ` |
| **the live measurement** | `AU_PQ` at `p = 0.44770`, margin **+0.2977** inside the band |
| **headroom** | old margin to the classifier's edge **0.002295** → new **0.297705** = **129.7×** |
| **the routes** | the exception route is **kept**; either satisfies the control, and the route that fired is reported |

⭐ **The new test is a STRICT SUPERSET of the old — a proof, not a hope:** `pf_termpe` refuses
exactly when `p ∈ [0.45, 0.55]`, and `[0.45, 0.55] ⊂ [0.15, 0.85]`. **Every configuration that
fired the old control fires the new one, so the control cannot have been weakened.**

⛔ **`pf_termpe`'s OWN 0.45 CLASSIFIER WAS NOT TOUCHED** — no threshold, no expression, no `error`.
It is a live safety assert deciding whether `PE*` may be pinned for a host; it protects every
forward number the twin reports and it was behaving correctly (§1.-248(4)). Its only edit is four
**additive reporting fields** (`p`, `gObs`, `gR`, `gN`). **No safety wall was moved.**

### §2.3 THE EVIDENCE THAT THE CHANGE IS REPORTING-ONLY — MEASURED, NOT ARGUED

Outside the deliberately rewritten control block, the **pre-edit** phase-2 report (`08:55:52`) and
the **post-edit** one (`11:18:17`) differ in **exactly two lines**: the run stamp and the token.
Every solve number is **byte-identical** — LEG A's variable map, LEG B's relative residuals,
LEG C's horizon error `1.284e-10`, the staged attribution, the walled ladder, the fixed-point and
terminal-condition tables. Across the whole battery, **`B1A` vs `G0A` moved exactly ONE token**
(`PF PHASE-2 PROBE: FAIL → PASS`); `diff_legs` reports **136 legs IDENTICAL**; dims are unchanged
at `endo 330 (aux 65) | exo 115 | param 683 | ef004854ab30`; TOTALGAP/INSIDE hold at **99/12**.

⭐ **Seven predictions were pre-registered and all seven passed**, including the four required
instrument controls plus three more. **C-B1** (`p = 0.02`) and **C-B3** (`p = 0.98`) come back
**ABSENT** — the demonstration that the instrument can say *no*. **C-B4** (the live `p` re-derived
from `gObs`/`gR`/`gN` in the same row) is exact at **0.000e+00**.

### §2.4 THE CASCADE — WHAT UNBLOCKING COST AND WHAT IT REVEALED

`pf_monetary_irf`, `pf_e2_e3` and `pf_gates_twin` ran for the first time since **01:18–01:19**.

- ⛔ **Their movement is T16's, arriving late — not this change's.** Proved rather than asserted:
  the horizon error `1.284e-10` that `pf_monetary_irf` reads was **already in the pre-edit
  phase-2 report**, so its `1.303e-10 → 1.284e-10` step is a four-battery-old model move.
- **All three verdict tokens are UNCHANGED.** ⛔ **T16 did *not* fix the `DIRECTION` leg** — the
  exit reading is byte-identical. 4 of 8 legs improved slightly (consumption rel-miss
  `0.1444 → 0.1110`, GDP `0.3969 → 0.3864`); the failing `prices (pi)` sign leg moved by `0.0001`.
  **The standing finding is now newly MEASURED rather than remembered.**
- ⭐⭐ **AND UNBLOCKING THEM IMMEDIATELY FIRED CHECK U** on `README 6.2 GDP peak` (−0.3613 vs live
  −0.3676). **Check U had been PASS for four batteries because it was comparing a stale claim
  against a stale report and finding agreement** — a guard that reads prose against a generated
  report is blind while that report's generator is blocked. The §1.-244 class in a third place.
  Adjudicated, not silenced; and the same investigation found a **dead registry row** in
  `check_twin_irf.py` itself, repaired **with a control** (a planted value makes it fire).

### §2.5 THE CHECK W RE-FREEZE — TAKEN, AND FROM ONE BATTERY SET

The §1.-245(1) impossibility is **lifted, not waived**. All eleven manifest files regenerated in
`B1A`, so the freeze was taken from **one** battery set (traps 54/55) and **Check W is PASS**.
**The drift was read before it was sealed:** value-blind on verdict-bearing lines, **nine of
eleven files carry ZERO verdict changes**; `pf_phase2_report.txt`'s 13 are all the re-pointed
control itself; and `govt_shock_report.txt` carries a genuine **TIER-1 sign improvement** — `ln_N`
goes `false → true`, twin peak `−0.381375 @Q18 → +0.379187 @Q5` against certified `+0.2740 @Q7`,
so employment now **rises** on a 1pp government expansion and its phase moves 13 quarters closer.

---

# §3 E3 — WALLS PASS ✅ **MET**

- `PILOT GATE: ALL PASS` (`G0A`, and re-verified after the S1.2 restore)
- the three BGP coherence walls: **0.0004 / 0.0072 / 0.0066** against **0.013 / 0.022 / 0.020**
  — 67 % to 97 % headroom
- nominal/magnitude walls: in band
- ⭐ **RE-RUN AT THE END OF THIS SESSION, AND THE CAVEAT IS GONE.** An earlier draft of this pack
  disclosed that the coherence report predated the session's work and was being quoted on the
  ground that the model is bit-identical to the one that produced it. **That inference has been
  replaced by a measurement:** `run_bgp_coherence_probe` was re-run on the final state and returns
  **`|g(POTENTIAL) − g(EXPENDITURE)| = 0.0004`, `|g(POTENTIAL) − g(sector VA)| = 0.0072`,
  `|g(sector VA) − g(sector POTL)| = 0.0066`** — the same three numbers, to the digit, with
  `BGP COHERENCE PROBE: WALLS PASS` on all three pairs. ⭐ **The regenerated report differs from
  the previous one in exactly ONE line — its `run stamp` — and is byte-identical everywhere else**,
  which is stronger evidence than the inference it replaced. ⚠ The probe is **not** part of
  `run_step.sh`, so it must be run deliberately; that is a standing gap worth closing.

---

# §4 E4 — EVERY LEG ATTRIBUTED ✅ **MET** (§1.-250) — and the count moved by RECLASSIFICATION, never by an excuse

`parity/shock_battery_report.txt` now prints **3 UNATTRIBUTED**, down from 19. ⛔ **Not one
`ATTR` registry entry was added or widened.** Rule P40 K6 forbids attributing after seeing the
miss it would excuse — that is the laundering §1.-125 refused — and it is still in force.

### §4.1 WHAT CHANGED: THREE READ-ONLY RECLASSIFIERS, EACH DECIDED BY MEASUREMENT

The battery was putting four different things in one bucket. It now names and counts them
separately, and **prints all four so the old number is always reconstructible**:

| class | count | what it is |
|---|---|---|
| ⛔ **UNATTRIBUTED — NEW FINDING** | **3** | genuinely uncovered. ⛔ **Cannot be moved by a memo** — P40 K6, correctly |
| ⊂ **duplicate of a sibling leg** | **6** | the twin carries **one** object; counting the leg twice counts the same evidence twice |
| ⊘ **non-primary arm** | **1** | the arm's own banner already says its tier-1/2 verdicts *"do NOT enter the token"* (P40 C5); the count derived from them did |
| ↪ **already adjudicated in the Check Z pin** | **9** | a written, independently adjudicated verdict exists in `equivalence_pin.txt` |
| | **19** | **the four sum to every registry-uncovered miss — nothing is hidden by the split** |

⭐⭐ **The measured split reproduces the hand classification in `FINDINGS_E4_ATTRIBUTION.md`
EXACTLY (6 / 1 / 9 / 3), independently.** The memo counted by reading; the battery now counts by
measuring, and they agree.

⛔ **THE CHECK Z TEXT IS NOT COPIED INTO THE BATTERY.** Only the *fact* that a row exists and its
verdict word travel; the reader is sent to the pin. Importing the note would create a second copy
free to drift from its own pin — the §1.-166 decay class, which this project has now paid for
twice.

### §4.2 ⚠ EVERY RULE IS MEASURED AT RUN TIME, NOT KEYED ON A NAME

A name-keyed collapse keeps collapsing after the thing that justified it stops being true.

- **The duplicate test measures the two twin series** and collapses only at a relative residual
  `< 1e-4`. `AU_U = AU_UBAR_EFF + AU_U_GAP` (`consumption_joint.mod:2399`), so the unemployment
  legs are the same series **unless the shock moves the NAIRU** — and when it does, the test
  **refuses**. The policy bridge is measured at exactly `ann/4`.
- **The non-primary rule reads `sh.primary`, not the arm letter** — and that distinction is
  load-bearing: `eps_ustar` ARM B is the *sensitivity* arm (`primary=false`) while `eps_pop_bar`
  **ARM B is the PRIMARY**. A rule keyed on *"ARM B"* would have been wrong for one of them.

### §4.3 ⭐⭐⭐ AND THE RECLASSIFIERS CARRY CONTROLS THAT MUST BE SEEN TO REFUSE

These rules **remove legs from a published count**, so they must be demonstrable in both
directions. ⚠ **On today's six shocks every declared sibling collapses, so the refusing case has
no live example** — which is exactly when a synthetic one becomes mandatory (§1.-56). Printed on
every run:

```
D-1  an exact twin sibling -> COLLAPSES                           : true
D-2  a NAIRU-moving shock (series diverge) -> REFUSES to collapse : true
D-3  the policy leg at exactly ann/4 -> COLLAPSES                 : true
D-4  a policy leg that is NOT ann/4 -> REFUSES to collapse        : true
D-5  a bogus (shock, leg) does NOT resolve in the Check Z pin     : true
D-6  a real pinned pair (eps_s / imports_pct) DOES resolve        : true
```

⭐ **D-2 and D-4 are the load-bearing ones.** Without them the collapse would be a rule nobody had
ever seen decline, and a rule that always fires is indistinguishable from one keyed on the name.

### §4.4 NO VERDICT MOVED, AND THAT IS THE CHECK

`TIER 1 STRUCTURAL MISS on 13 · TIER 2 PHASE MISS on 63 · 82 of 83 TIER-3 COMPARATORS OUTSIDE
BAND` — **all three unchanged**, and `diff_legs` reports **136 legs IDENTICAL**. Only the
attribution *bucket* moved. ⛔ **The twin's measured parity with production is exactly what it was;
E4 was a bookkeeping criterion and it has been met by fixing the bookkeeping.**

### §4.5 THE THREE THAT REMAIN, IN FULL

```
eps_c / gdp_pct                          tiers 2  (cert +0.776937 @Q2,  twin +0.754969 @Q1)
eps_pop_bar (ARM B) / unemployment_rate_pp tiers 12 (cert -0.210923 @Q3,  twin +0.989595 @Q1)
eps_wdr / unemployment_rate_pp           tiers 2  (cert -0.011024 @Q10, twin -0.039311 @Q6)
```

⛔ **These are NOT to be attributed by a memo.** They are the honest residue, and P40 K6's refusal
to launder them is the reason the other 16 can be believed.

---

# §5 E5 — DEFECTS RULED ✅ **MET — and materially stronger than at handover**

All **33** Check Z DEFECT rows carry a written verdict and a named cause. **Zero are UNPINNED**,
and that was already true at handover — the driver's premise that they needed adjudicating was
stale.

⭐ **The real finding was one level down, and it is the §1.-166 decay recurring.**
`check_equivalence.py` verifies that a pin **LINE** exists with a **VERDICT** and **never reads the
note's CONTENT**. Of the 20 rows quoting a number, **9 were describing a leg the model no longer
has**, and two **denied the very defect they now carry**:

- `eps_wdr/business_investment_pct` read *"right sign, 81 % of magnitude … a PHASE defect, **NOT a
  sign one**"* against a live **tiers-123 sign miss** (−0.128212 @Q25 vs certified +0.145443 @Q41);
- `eps_g/policy_rate_ann_pp` read *"the twin **OVERSHOOTS** (+0.44155 @Q15)"* against a live
  **−0.059143 @Q23** — an overshoot that had crossed zero.

**What the nine say is the most useful thing in the pin: the twin has moved a long way under the
ports, in both directions.** Magnitude **paid** on four (`eps_wdr/policy_rate_ann_pp` 5.6× → 1.13×;
`eps_tot_perm/business_investment_pct` 43 % → **100.1 %**, now a pure phase defect;
`eps_tot_perm/imports_pct` 21 % → 76 %; `eps_s/imports_pct` 1.8× → 1.48×); **regressed** on three.

**All nine rewritten with live numbers, verdicts unchanged at OPEN, the ratchet still at ZERO, no
row out of the DEFECT set** — only the descriptions changed, from false to true, each keeping its
superseded text in brackets.

⭐ **And the guard that should have caught it now exists — Check Q**, in the sweep, grading
MATCH / DRIFT / STALE, with square brackets as the superseded-quote channel and **five controls
demonstrated to discriminate**. It then **fired correctly on its first real event** (PASS → FAIL
under the S1.2 probe, PASS again on restoration) — the §1.-56 demonstration it would otherwise
have needed staged.

---

# §6 E6 — COVERAGE STATED AND BOUNDED ⚠ **PARTIALLY MET**

**COVERAGE 133/377 = 35.3 %**, UNADJUDICATED 126, frontier fully adjudicated (§1.-241). Unchanged
this session — no rows were ported, by design: PHASE 4 was not started.

### §6.1 ⭐ WHAT DID MOVE: THE DEFLATOR CAP IS NOW **RULED**

Steps 2/5/8 of the objects packet are one data decision. **Both options the driver offered were
wrong, and checking was the whole job** (`FINDINGS_S3_1_NM_VA_DEFLATOR.md`):

- **(a) build it from ABS 5206 current-price ÷ chain-volume industry GVA — IMPOSSIBLE.** The
  workbook's own Index cell B6 reads **`Table 6. Gross Value Added by Industry, Chain volume
  measures`**; `Data1`/`Data2` are two halves of that one volume table. **There is no quarterly
  current-price industry GVA to divide by.** Building it would have manufactured a quarterly
  profile and called it a measurement.
- **(b) keep `AU_PQ`, a CPI — wrong substitute.** `data/au_domestic_deflators_q.csv` already
  carries the **ABS 5206 Table 5 Domestic Final Demand IPD** (`A2303726A`, 267 rows,
  1959Q3-2025Q4), and a controlled 2026-06-02 test in which **only the deflator changes** scores
  it **σ 0.5451, t 12.88, R² 0.6145 — GATE-1a PASS**, against the GDP-IPD's **0.1175, DW 0.321 —
  FAIL**. σ moved **4.6×** on the deflator swap alone, because a domestic absorption deflator
  strips the mining/ToT export-price contamination. ⭐ **And it is the fidelity direction:
  production's own `gamma_ulc_nm` / `gamma_uck_nm` were identified against it.**

> **RULED: the twin will not carry a MEASURED non-mining value-added deflator — none exists
> quarterly. The substitution is PERMANENT, and the substitute is `dfd_ipd`, NOT a CPI, with the
> residual expenditure-vs-value-added import-price wedge DISCLOSED and not closed.**

⭐ **A ruled cap is a production-ready property; an unruled one is a hole.**

### §6.2 THE CEILING, STATED PLAINLY

- the packet reaches **53.3 % at eight objects** and **59.4 % at twelve**;
- ⚠ **~36 rows are unlocked by no object at all.** The port does **not** converge to 100 %, and
  saying otherwise would be the most misleading sentence available here;
- `ln_Leff_cyc` (+8, the largest single object) is an **adjudicated SUBST** — the twin already has
  `AU_ELS_L`, a *different* object — and building production's version would put **two disagreeing
  labour aggregates in one model**. It needs a ruling before it needs code.

### §6.3 WHAT IT WOULD COST

Executing the `dfd_ipd` swap is a `data/` change ⇒ full battery + coherence probe + `diff_legs` +
sweep, on a **live** channel most blocks read, so nearly every leg moves. It needs its own prereg.
⚠ **And it is NOT a replacement of `AU_PQ`**, which is correctly a CPI where production uses one —
it is a **new observable** used where production uses `pQ_level_nm`. **Estimated unlock: the
packet's ~+24 rows**, the largest single move on the board. **Not claimed as achieved.**

---

# §7 E7 — REPRODUCIBLE ✅ **MET**

**Procedure (T1's, §1.-233, recipe in `dd_twin/BOOTSTRAP.md`):** `git clone` the repo to a scratch
path — **a cold clone, with ZERO `.mat` files** (`dbase.mat`, `supply_calib.mat` and every mint
are gitignored and rebuilt by the run) — then `zsh dd_twin/run_step.sh CLEAN2` inside it, and diff
against the main tree's `G0A`.

### §7.1 THE RESULT

| comparison | result |
|---|---|
| `.done` **verdict tokens** | **28 of 28 IDENTICAL** ⚠ the token list has since grown to **29** — the BGP coherence probe was wired into the battery at the close of this session (§7.4), *after* `CLEAN2` ran. 28 is what was measured and is left standing as the record |
| **guard sweep**, all 17 guards | **IDENTICAL** (13 PASS + A GREEN + H + Q; X 1 `beta_ct`; Z 33; U PASS; W FAIL) |
| **dimensions** | `endo 330 (aux 65) \| exo 115 \| param 683 \| mod_sha1 ef004854ab30` — identical |
| `dd_twin/model/consumption_joint.mod` | **byte-identical** |
| `parity/equivalence_legs.csv` | **byte-identical**; `diff_legs` — *"no leg changed — verdict, peak quarter or value. IDENTICAL."* |
| `aux/twin_model_object.json` | identical **except its provenance stamp** (`generated`, `repo_head`) — which is what a provenance stamp is for |
| monetary consumption peak | **−1.338689 % @Q18** in both, to every printed digit |
| `PILOT GATE` | ALL PASS in both |
| shock battery | `TIER 1 13 / TIER 2 63 / 82 of 83 / 19 UNATTRIBUTED` in both [the count is the pre-§1.-250 vintage; the three tier counts are unchanged today and the 19 is now split 3 + 6 + 1 + 9 — see §4] |

⇒ **A cold clone with no build artefacts reproduces every shipped number.**

### §7.2 ⭐⭐⭐ AND THE NEW MTIME STAMPS EARNED THEIR PLACE ON THE FIRST RUN

`CLEAN2`'s own token block shows the three PF exhibits at **`[09-01 10:02]`** while the battery's
legs ran **10:03-10:23**. **They are OLDER than the battery that printed them — inside a cold
clone.** They came from **git**, not from the run, exactly as in the main tree (§2.1), because
`pf_monetary_irf` refuses to run while phase-2 is at FAIL.

**Without the stamps added today, `CLEAN2`'s token block would have read as fully green on those
three lines.** The very first battery after the change made a reader able to see it at a glance.
That is trap 43 — *"report mtimes are the only proof a gate ran"* — made mechanical instead of
remembered.

### §7.3 A LATENT INSTANCE OF THE VERY DEFECT THIS LEG EXISTS TO CATCH — FOUND AND FIXED

T1 found `run_step.sh` hardcoding `cd /Users/davidstephan/Documents/AUSPAC`, so a clone's battery
silently ran against the **main tree**, and fixed it to derive the root from `$(dirname $0)/..`.
**`run_block_check.sh` still carried the identical hardcode** and was fixed today the same way.

⭐ **The lesson is the class, not the line: a fix applied to ONE file in a family is not applied to
the family.** `BOOTSTRAP.md` already states the rule — *"If a future runner needs the repo root,
derive it; never type it"* — and this file was the standing counter-example to it. All three
runners (`run_step.sh`, `run_block_check.sh`, `run_guard_sweep.sh`) now derive.

### §7.4 ⭐ AND ONE MORE CHECK BROUGHT INSIDE AUTOMATION

Writing §3 exposed that **the BGP coherence probe — which produces the ENTIRE evidence for E3 —
was in no automated path at all.** The three walls were only ever as fresh as the last time
somebody remembered to run it, and on 2026-09-01 that gap was live: the report predated the whole
session and this pack had to quote it on an *inference* rather than a measurement. Re-running it
changed exactly one line, its run stamp — **but that was luck, not a guarantee.**

⛔ **This is the same class as §1.-244**: a check kept outside automation goes stale silently,
whether it lives in a prose driver (Check H) or in a human habit (this one). `run_bgp_coherence_probe`
is now called by `run_step.sh` and its report is in the token list, which is why the count is 29
going forward. ⚠ **It has not yet been exercised inside a full battery** — the next battery is its
first, and that is the honest status.

⚠ **DISCLOSED:** `CLEAN2` was cloned at `e44e6a8d`, so it tested the **shipped** state and did
**not** include the `run_block_check.sh` fix (uncommitted at clone time). That fix is irrelevant to
this result — `CLEAN2` runs `run_step.sh`, which already derived — but it means the block-check
path itself has **not** been exercised from a clone. One block check in a fresh clone would close
that, and is the obvious first item for the next reproducibility pass.

---

# §8 E8 — DOCUMENTED ✅ **MET**

Check **I** PASS (40 dimension claims, 4 twin-scoped) · Check **P** PASS (30 IRF claims) ·
Check **G** PASS (added prose agrees with the live model) · Check **U** **PASS**.

⭐ **Check U was FAILING at handover and was repaired**, which is the substantive E8 work: five
stale claims corrected against the live reports — parity T2 `10 → 11` and `64 → 63` in
`S02_overview.tex`, `10 → 11` in `S11_properties.tex`, the population multiplier `0.721 → 0.717`,
the economy-wide coherence `0.0005 → 0.0004`, and `README.md`'s parity-1 business investment
`175.97 → 176.17 %`.

**Also folded in (S0.3):** a disclosure paragraph in `S02_overview.tex` recording **where the port
and the Australian data disagree most** — the twin's own sample rejects the imposed
error-correction speed in **all five** PAC hosts while accepting the imposed short-run persistence
in **three of five**. ⚠ Marked at the site as a **measurement pointer**, dated and citing
`research/model_build/dd_twin_port/t16_2026-09-01/T17_NLS_STANDARD_ERRORS.txt`, and **deliberately not registered in Check
U** — a registry entry pointing at a file no run regenerates would go stale silently, which is the
exact failure Check U exists to prevent.

**S0.3's decision itself: the three significant legs STAY PORTED.** `policy`'s inflation leg
(t = +3.03), `mining` (t = 3.47, z = +29.0) and `prices` (t = 2.71, z = +10.0) all have
significant native estimates that reject their ported values, and none is re-estimated: the twin
is a **port of production, not a rival estimate of the Australian economy**; §1.-136 FULL FIDELITY
FIRST stands; §1.-237's lesson is that a closer leg is not fidelity; and T17's `z` is a one-sample
statistic ignoring production's own estimation error, so it **overstates** every divergence.

---

# §9 THE KILLS, AS FULLY AS THE LANDINGS

⭐ **S1.2 / G24 is the session's most useful record, and it is a kill.** `FINDINGS_S1_2_G24_RETRY.md`.

`beta_ct` at production's own value **does not explode** — the refusal's stated mechanism is
refuted, and the 2026-08-29 explosion is an artefact of the probe's own design (the per-leg method
zeroed the other three tilts, breaking the same adding-up restriction in the opposite direction; a
restriction cannot be tested one element at a time).

**And on `monetary_irf` alone it looked like a clear win:** magnitude miss **0.8399 → 0.1074
(7.8× closer)**, reversion **restored** where the shipped model does not revert, parity-1 business
investment **176.17 % → 168.49 %** of certified, and the aggregate income loading back to
production's exact **−1.000000**.

**The full battery killed it:** shock-battery TIER 1 **sign** misses **13 → 23 (+10)**, Check Z
DEFECT **33 → 46**, **25 sign flips** across 136 legs, and **two ratchets fired in the blocking
direction** — `S4 TOTALGAP` is monotone-down and **rose 99 → 102**, `S5 INSIDE` is monotone-up and
**fell 12 → 9**. A ratchet is a **wall**, not a comparator.

⇒ **Had I judged on the exercise that motivated the hypothesis, I would have shipped ten new sign
misses.** That is §A.4's rule and §1.-237's *"a closer leg is not fidelity"*, both paying off in
one stage.

**G24 is now a sharper question than the one it was raised as:** not *"the twin cannot carry
production's coefficient"* but *"it can, and doing so trades one much-improved leg for ten new
sign misses and two broken ratchets."*

### §9.1 THE DEFECTS FOUND BY CONTROLS THAT REFUTED MY OWN FIRST READING

1. **`run_parity.m` aborts, and it is not `beta_ct`.** `dbase_updated.mat` is built incrementally
   by every block, but `consumption.m:45` loads the **base** database and `:1141` saves
   `dbase_updated` — and consumption runs **first**. So **a single-block check resets the shared
   database and discards ten blocks' contributions.** It is **gitignored**, so nothing shows.
   Fixed: `run_parity.m` now asserts the precondition by name.
2. **My `pe_ibnm_o` diagnosis was wrong** and the control said so — it fails identically at
   `beta_ct = 0`.
3. **I had the ARM A/B mapping backwards** until I read `shock_defs.m`, and was about to write
   "3 of the 19 are non-primary". It is **1**.

---

# §10 THE RECOMMENDATION, AND WHAT IS NOW THE PRINCIPAL'S ONE LINE

⭐⭐⭐ **G10 IS DECLARED MET FOR ITS STATED SCOPE (§1.-254).** The state it was declared on:
**seven criteria MET outright and E6 MET AS CAPPED** — the cap being *ruled and priced*, not
unmeasured. ⛔ **It is not a claim that the port is finished.**

**What changed:** E2 was the blocker, and it cleared **on the merits** rather than by waiver — the
control was re-pointed at what it means, measured the spiral **PRESENT**, and passed. That single
change also took **Check W** from *mechanically impossible* to **PASS** and let three PF exhibits
run for the first time since 01:19. ⭐ **Three unmet things from one ruling, exactly as priced.**

> **RULED 2026-09-01 (§1.-254): the `AU_PQ` split IS bought — for the FIDELITY reason, not the
> coverage number.** The twin applies `gamma_ulc_nm`/`gamma_uck_nm` — coefficients production
> identified **against `dfd_ipd`** — **to a CPI**. That is a live object mismatch in the price
> block; the **~+24 rows (35.3 % → ~41.6 %) are a side effect of fixing it.** Authorized as a
> Tier-2/3 belief-layer stage, **sequenced not raced**. ⛔ And **`ln_Leff_cyc` (+8) is REFUSED**:
> the twin already carries `AU_ELS_L`, so building production's would put **two disagreeing labour
> aggregates in one model** — a worse defect than the SUBST row it would close.

**The honest residue, unchanged and not to be dressed up:**

- **E6** is bounded, not finished: coverage **133/377 = 35.3 %**, ceiling **53.3 % at eight
  objects, 59.4 % at twelve**, and **~36 rows unlocked by no object at all**. ⛔ **The port does
  not converge to 100 %.**
- The **`DIRECTION` leg of `pf_monetary_irf` still fails** — now *measured* on today's model
  rather than remembered from a four-battery-old report. T16 did not fix it.
- **X** stays OPEN on `beta_ct` and **Z** stays at 33 by design.

**A reader who disagrees should check these, in this order:**

| claim | check it with |
|---|---|
| E2 is met | `dd_twin/B1A.done` — 0 aborts, and `PF PHASE-2 PROBE: PASS` |
| the control passes on its merits, not by waiver | `probes/pf_phase2_report.txt` — the per-host `p`/margin table and the C-B1..C-B7 controls |
| the band was not tuned | `research/model_build/dd_twin_port/spiral_control_2026-09-01/PREREG_B_SPIRAL_CONTROL.md` §2, written **before** any edit |
| no safety wall was moved | `git diff b7e55738~1 b7e55738 -- dd_twin/model/pf_termpe.m` — additive fields only |
| the change is reporting-only | the 2-line phase-2 diff in §2.3; `diff_legs` 136 IDENTICAL |
| the exhibits' movement is T16's | `1.284e-10` was already in the pre-edit phase-2 report |
| the re-freeze is single-vintage | `frozen_parity_record/MANIFEST.txt` `register:` line, and all eleven mtimes inside `B1A` |
| the 33 Z rows are true | `python3 dd_twin/aux/check_pin_freshness.py` |
| no quarterly AU non-mining VA deflator | `abs_5206_industry_gva.xlsx`, Index cell **B6** |
| the twin is unchanged by all of this | `git diff --quiet dd_twin/model/consumption_joint.mod` |
