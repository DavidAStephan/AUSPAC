# FINDINGS — PASSES 30 / 31 / 32 · dd-twin driver STAGE 1: PHASE

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-23 -->

**Rules** `DECISION_RULE_P30.md`, `DECISION_RULE_P31.md`, `DECISION_RULE_P32.md` — each
pre-registered before its run, **none edited after** (driver §0 non-negotiable 5).
**Artefacts** `dd_twin/probes/phase_probe.m` + `run_phase_probe.m` + `phase_probe_report.txt`;
`floor_diag.{m,txt}`, `floor_diag2.{m,txt}`, `phase_probe_P30_VOID.{m,txt}`.
**Nothing shipped, nothing committed, production untouched, all eleven battery tokens unchanged,
Checks T/U/V/W all PASS.**

---

## 1. THE RESULT

`PHASE PROBE: MEASURED — 2 SPEED-EXPLAINED (S-3), 0 FORCING-BOUNDED, 2 STAY RED, 0 VOID`

| leg | twin | cert | miss | A3 (prod ec+ar) | certified reachable? | verdict |
|---|---|---|---|---|---|---|
| consumption | Q30 | Q10 | +20 | Q28 | **no** (sweep spans Q30→Q28) | **(C) STAYS BLOCKING AND RED** |
| business inv | Q15 | Q11 | +4 | Q10 | **yes**, at `ec` 0.0848 (70 % of the way) | **(A) SPEED-EXPLAINED → S-3** |
| dwelling | Q11 | Q7 | +4 | Q4 | **yes**, at `ec` 0.1827 (22 % of the way) | **(A) SPEED-EXPLAINED → S-3** |
| prices | Q37 | Q5 | +32 | Q29 | **no** (sweep spans Q37→Q29) | **(C) STAYS BLOCKING AND RED** |

**ZERO DEMOTIONS. No token changed and no shipped file was edited.** Stage 1's exit condition —
*every phase leg carries a measured attribution, and the token states the split* — **is met**.

⭐ **THE DRIVER'S WARNING WAS RIGHT AND IT IS NOW MEASURED.** §4 said *"the two investment legs
miss by ~4 quarters; consumption misses by 20 and prices by 32. Those are not the same phenomenon
and must not be ruled together."* They are not: **the two 4-quarter legs are reachable by a host
speed and the two long legs are not reachable at any speed in range.** The split falls exactly on
the line the driver drew before anything was run.

⚠ **AND THE EC-SPEED RATIO DOES NOT ORDER THE MISSES**, which is why the counterfactual was needed
rather than the anatomy alone: dwelling has the **largest** ratio (6.83) and one of the **smallest**
misses (4 quarters); consumption has the **smallest** ratio (1.55) and a **20**-quarter miss.

## 2. WHAT THE TWO (C) LEGS ACTUALLY ARE — and why they did **not** demote

Both fail **(B3)**, the clause written for exactly this. Their composite targets peak **late**
(consumption Q28, prices Q27), which satisfies (B1) — but the lateness is dominated by a component
whose reference closure **reaches a twin PAC host**:

* **consumption**: `AU_HH_OCOR_L`, the income O-target, at **86.1 %** of the target's movement at
  its own peak. Income is `AU_COE/AU_PQ` since §1.-74 — the wage and price hosts.
* **prices**: `AU_PQ_O`, the trend-ULC O-target, at **99.9 %**. It reads `AU_W`, the wage host.

**So "the forcing is late" is the same estimated-speed fact restated one equation upstream, not
measured-permanent absent belief content.** Demoting on it would have laundered a speed result as a
structural absence — the precise move (B3) exists to refuse. ⚠ Note this cuts *against* the
convenient answer: a demotion would have turned two red walls green.

## 3. ⭑⭑⭑ THE FINDING THE PROBE WAS NOT LOOKING FOR: `AU_PIW_GAP` IS AUTONOMOUS

```
AU_PIW_GAP = au_piw_ar_L1*AU_PIW_GAP(-1) + res_AU_PIW_GAP      (consumption_joint.mod:768)
```

The wage-inflation gap enters the **price target** at `a_pQ_w_w` — a weight **ported from
production's dominant price loading `a_pQ_w = 0.4367`** — and it is an **AR(1) in its own residual
with no driver whatever**. It contributes **exactly zero** to every shock the twin can produce.
Swept mechanically over **all seven composite targets**: it is the **only** autonomous component in
the twin.

⚠⚠⚠ **THIS IS A LIVE INSTANCE OF THE BLIND SPOT `CLAUDE.md` NAMES FOR CHECK J, IN ITS OWN WORDS** —
*"catches 'the coefficient is orders of magnitude too small' and **not** 'the coefficient is fine but
the state never moves'."* Check J could not see it, Check T does not ask, and **no twin guard asks
either.**

⭑ **AND THE CONVENTION HAS A FIFTH MEMBER THAT WAS NEVER COMPLETED.** Six perceived companion
states receive a **realized law** from another block at cherrypick — `AU_I_GAP` (Taylor rule),
`AU_Y_GAP` (supply identity), `AU_HD_GAP` (dwelling stock), `AU_PI_GAP`
(`100*diff(log(AU_PQ))−AU_PIBAR`), `AU_U_GAP` (Okun), `AU_RKB_GAP` (10-year). **`AU_PIW_GAP` alone
did not**, so its *perceived* AR(1) silently does double duty as the realized law. The exactly
analogous realized law is **constructible from objects already in the model** — the twin has a wage
host `AU_W`, precisely as it has a price host behind `AU_PI_GAP`.

⚠ **K8 FIRED PARTIALLY AND THE OVERLAP IS STATED RATHER THAN GLOSSED.** §1.-73 and
`README:868` **already disclose** that `AU_PIW_GAP`'s *minted h* is the twin's weakest (perceived
persistence ~0.0117, "nearly white"), and `pilot_gate` WALL 6 walls it at ratio 4.311e-03. **That is
a different and weaker claim**: it says the *expectation weight* is small. This says the *state has
no driver*, so the *target term* is exactly zero on every shock — not weak, **dead**. The disclosed
framing ("production's dominant price loading arrives as the twin's weakest component") understates
it.

⚠ **SCOPE, so it is not overclaimed**: this is **not** "the twin has no wage→price channel". Two
other paths are live and measured — `AU_PQ_O` reads `AU_W` directly (§1.-75/-76) and the host
carries `au_pq_ulc_sr*diff(log(AU_COE/AU_YER))` at **157,670x** on the drop-one. What is dead is the
**component**, specifically.

**NOT FIXED THIS PASS, deliberately** (rule P32 §6): wiring a dead channel is a model change and
belongs in the debt ledger with a ruling of its own, not in a diagnostic pass.

## 4. ⚠⚠⚠ THREE PASSES, AND THE FIRST TWO DIED ON MY OWN CONTROLS

This is the part worth carrying forward. **Neither dead rule was edited.**

**PASS 30 — K1 named a floor it could not reach (8th instance in this chain).** K1 demanded a
**relative** reproduction error under **1e-10**; the achievable floor is the **absolute** per-quarter
residual the backward solver leaves in the host equation, measured at **4.8e-12 … 9.3e-11**. A
relative criterion over an absolute floor makes the wall's stringency vary inversely with each
leg's response size. §1.-116's D-FLOOR was the seventh instance; §1.-81 recorded the remedy —
**derive the wall, do not type it**. ⭐ **The kill was not wasted**: without it I would have
published four counterfactuals on an enumeration nothing had tested, and the drop-one evidence
exists *only because K1 forced it*.

**⚠⚠ AND THE FIRST DIAGNOSTIC OF THAT KILL WAS WRONG IN THE SAME FAMILY.** `floor_diag.m` evaluated
the host in **levels** and found an unexplained **constant** 6.4529e-03. That is `res_AU_HH_COR`,
live since §1.-118 made `res_carry='hosts'`/12 the default, which I dropped from the diagnostic on
the argument *"it cancels in the difference"* — **true of the difference, applied to the level**.
Read back at **−6.452921e-03**, constant to 1e-14. (`floor_diag2.txt`'s own `Match : false` line is
a **sign** slip in my comparison, not a failed identification.)

**PASS 31 — C-a's 100x cut violated K7, which I had written one file earlier.** K7 forbids *"a
typed absolute tolerance on a quantity whose achievable floor has not been measured"*. C-a voided
three legs on terms that are inert **by ruling** (§1.-77 moved the demand channel out of the
O-target and into the host) and failed a plainly load-bearing term at **24.9x**. **Second instance
in two passes of a rule of mine naming a number it had not earned — and the first was the subject
of the previous rule.**

**PASS 31 also hand-typed a classification, and two entries were wrong.** The `[ENDOG]` flags were
a typed array; `AU_PI_GAP` (reads `AU_PQ`) and `AU_YH_RATIO` (reads `AU_U_GAP`/`AU_Y_GAP`) were
both typed exogenous. The verdict did not change — but **a hand-typed classification inside a probe
is the restate-instead-of-derive defect this project names as its dominant failure mode, and it
survived a pre-registered rule.** PASS 32 **derives** it, as a transitive reference closure over the
joint model's own equations — the Check E idiom, applied in the other direction.

⭑ **THE TRANSFERABLE DEVICE**: `C-a'` replaced a threshold with a **disjunction of two exact
statements** — a term is either **exactly** zero (machine zero, named as a finding) or it moves the
residual (ratio printed, no cut). **"Exactly zero" is a stronger claim than any threshold**, so the
control got *stricter* while the void count went 4 → 3 → 0.

⭑ **AND `C-d` IS THE ONE THAT SHOULD HAVE BEEN THERE FROM THE START.** It perturbs the forcing by
the leg's **own measured floor** at worst-case sign and re-reads every arm's peak quarter — a
robustness test on **the verdict itself** rather than on an intermediate. It needs no threshold, and
it was the only genuinely open prediction in P32. **0 of 8 arm-perturbations moved a peak quarter on
any leg.**

## 5. PREDICTIONS SCORED

**P30**: K1 fired on all four → P-1..P-7 unscored, correctly.
**P31**: P-1 **REFUTED** (control validated one leg, not four); P-4 **HELD** (86.1 % `AU_HH_OCOR_L`);
P-5 **HELD on the number** (99.9 % `AU_PQ_O`), leg void so unclassified; P-6 **HELD**; P-7 **HELD**;
P-2/P-3 unscored (legs void).
**P32**: P-1 … P-7 **ALL HELD**. ⚠ P-1..P-4 were **cheap and the rule said so before the run** —
P31 had already printed the arms and nothing in the model changed. The two that carried weight:
**P-6** (C-d, genuinely unmeasured — held, 0/8 on every leg) and **P-7** (the derived closure
reclassifies `AU_PI_GAP` and `AU_YH_RATIO` and changes no verdict — held, and it went further,
also reclassifying `AU_I_GAP`, `AU_RKB_GAP` and `AU_HD_GAP`).

## 6. DEVIATIONS AND LIMITS, RECORDED NOT GLOSSED

* ⚠ **K5, letter of.** P30/P31/P32 K5 confined writes to `dd_twin/probes/` and
  `research/dd_twin_finish_2026-08-23/`. Five console logs went to `dd_twin/*.log`
  (`p30_phase`, `p30_floor`, `p30_floor2`, `p31_phase`, `p32_phase`) — the established convention
  of every prior pass in this chain, and gitignored, so no tracked artefact was touched. **A
  violation of the letter of my own clause on a file class the clause did not contemplate.**
  Recorded here, **not** patched into the rules.
* **The probe is PARTIAL EQUILIBRIUM.** Target and forcing are held at their shipped paths, so a
  faster host's feedback into GDP, prices and the rest is suppressed. Every arm is a **bound** on
  what the host's own speed can do, not a re-simulation. ⭑ This cuts *toward* caution on (B3): the
  suppressed feedback is exactly what makes a target late, so (B3) is conservative about calling a
  leg endogenous.
* **`AU_I_GAP` derives as `[ENDOG]`** because the Taylor rule reads `AU_PI_GAP`, which reads
  `AU_PQ`. The closure is correct, but on a **monetary** shock the policy rate is the impulse itself
  (peak Q1) and its feedback legs are second-order. **No verdict turns on it** — the one leg it
  dominates (dwelling) classifies (A) on reachability, where (B3) is never reached. Printed in the
  report beside the class.
* **This proposes no re-estimation.** The (A) legs are **S-3** — new economics, recorded as sized
  opportunities and **not chased inside this driver**. Production's speeds are estimated on
  different objects (§1.-71: 0.1313 vs 0.2006, "same order, different thing") and *never impose a
  stylised fact against a significant estimate*.
* **Nothing here is evidence for or against the dd form (R6), and nothing here is conformance
  evidence for production.**

## 7. WHAT STAGE 1 HANDS FORWARD

* **DONE(3) PARITY MEASURED AND ATTRIBUTED is now MET for phase as well as magnitude** — every leg
  carries a measured attribution. ⚠ **Phase remains BLOCKING and RED on all four legs**, which is
  the correct outcome and not a failure: (A) and (C) both stay red by construction, and (B) —
  the only demoting route — fired nowhere.
* **Two sized S-3 opportunities**, for the register, not for this driver: business investment
  (`au_ecm_pac_binv` 0.0586 → ~0.0848 would land the certified quarter) and dwelling
  (`au_ecm_pac_ih` 0.0790 → ~0.1827 likewise). **Both are re-estimation questions on twin data and
  neither is licensed here.**
* **A new debt for STAGE 5**: `AU_PIW_GAP` autonomous, with its shipping words to be written there.
* **A new guard gap for STAGE 2**: nothing in the twin's guard set asks whether a composite-target
  component is autonomous. **The detector is already built** — `phase_probe.m` SECTION 3b — and
  wants promoting to a standalone check.
