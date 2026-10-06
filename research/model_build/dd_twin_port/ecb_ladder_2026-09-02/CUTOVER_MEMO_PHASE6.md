<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1: 737d70bf9331 | written: 2026-09-07 | register §1.-356 -->
# CUTOVER MEMO — PHASE 6 (dd estimation), AND WHY THE PHASE PARKS

**For the principal.** Acceptance item 4 offers this phase two endings: *"Phase 6 estimation landed
under its cutover memo, **or the phase PARKED with the finding**."* This memo is the finding, and it
recommends the park. **Nothing in the model moved to write it** — no coefficient, no pin, no wall.

The evidence table is **GENERATED, not quoted**: `dd_twin/aux/phase6_estimation_table.py` →
`dd_twin/aux/phase6_estimation_report.txt`. It carries a **staleness wall** (S1): the ported column
that every `t` and `z` below is computed against must still equal the live compiled value, or the
table fails rather than misleads. It passes at `mod_sha1 737d70bf9331`, all ten rows.

## 1. What Phase 6 says it does, leg by leg — and where each one actually stands

### Leg (a) — "re-estimate speeds/short-run by `pac.estimate.nls`"
**The measurement is already done**, at §1.-237 (S9/R1, seven blocks probed on eight pilot runs) and
§1.-243 (T17, White–Domowitz HAC standard errors read out of `+pac/+estimate/nls.m`). What remains is
**not measurement — it is a decision.** Of the ten compiled `au_ecm_pac_*` speeds:

| | count | rows |
|---|---|---|
| KEEP-PORTED, **decided on a measured insignificance** | 3 | `binv` (t 1.07), `ih` (1.46), `n` (1.50) — the twin's own data cannot distinguish these from zero, so under the 2026-06-14 doctrine they **cannot bind** against production's value |
| KEEP-PORTED (ruled), with data behind it | 1 | `g`/fiscal — R² 0.0034, b0 t −0.31 on n = 123 |
| ⚖ **ESCALATED — informative AND in conflict** | 2 | **`mining`** native 0.013531, t **3.465**, ported 0.1269, **z +29.03**; **`prices`** native 0.054912, t **2.711**, ported 0.2577, **z +10.01** |
| **no native NLS estimate at all** | 5 | `consumption`, `g`, `m`, `w`, `x` — set from production (`pprod`) or, for `w`, from `lambda_rw_lvl`, a **CLOSED** calibration |

Plus two legs that are not `au_ecm_pac_*` speeds and so appear in no such row: **`policy`'s inflation
leg** (R1's own strongest pick, t **+3.03**, α 1.216 → 0.3001) and **`financial`'s ρ_s** (0.775 →
0.942, the FX leg 9.7 % → 20.9 % of certified — but **no standard error on record**, and its joint
partner `au_s_uip` is Class-C calibrated and unidentified, so the pair cannot be fitted together).

**⛔ Three things make leg (a) a ruling and not a row.**
1. **Every candidate is a ported coefficient**, so moving one overrides the standing **§1.-136 FULL
   FIDELITY FIRST** ruling. §1.-237(7) already recorded the position: *"every verdict is a
   recommendation with its evidence, and the pick is the principal's."* The driver agrees from the
   other side — *"do not take a ruling that changes a model coefficient without a measurement behind
   it"* — and here the measurement exists; what is missing is the authority.
2. **"Rule it in" is not a one-line change, and that is measured.** `mining`'s native EC speed is
   **9.4× slower**, and R1 measured the consequence: the parking horizon its EC needs goes **Q217 →
   Q866**, past the solver's `T_valid` of **520**, so **WALLS T2 and T3 go UNAVAILABLE** — the twin's
   own long-run terms-of-trade test can no longer be evaluated at all. The same shape appears on
   `employment` (peaks leave the window, Q8 → Q56; PARITY 3 **flips a sign** the ported speed gets
   right) and `business_inv` (magnitude "match" bought by cutting the demand accelerator 26×, the
   channel that carries ≈ 87 % of the response). **A closer leg is not fidelity** (§1.-237).
3. **One MCE host cannot be re-estimated at all today.** `dd_twin/blocks/consumption.m` **has no
   `pac.estimate.nls` call any more** — verified as a source-text rule with a control that
   discriminates a real call from the mention inside its own `fprintf` (5 real callers, 2
   mention-only files). So the literal instruction "re-estimate the speeds" cannot be carried out on
   `AU_HH_COR` without **restoring an estimator first**, which is a behaviour change, not a park.

### Leg (b) — "companion VAR on AU data"
The twin's belief companion is **not an estimated object**. `dd_twin/blocks/belief_core_eqns.inc` is
**GENERATED** by `dd_twin/aux/make_belief_core.py` and its own header says *"DO NOT EDIT BY HAND …
every value below is read from PRODUCTION — from the COMPILED MODEL"*: **15 of production's 19 shared
companion states**, each equation cited to `au_pac.mod:2074-2108`.

Two consequences, and they are of different kinds:
- Replacing it with AU estimates is **again a §1.-136 override**, and it is a **generator** change
  rather than a coefficient change — the file cannot be hand-edited by construction.
- ⛔ **A ruling blocks this leg on either reading of it, and a data absence BOUNDS what any ruling
  could buy.** *Re-estimating* the 15 carried states and *expanding* the companion toward
  production's 19 are different acts: the first is a **§1.-136** override, the second is closed by
  **§1.-191** (which calls expanding the insulated belief VAR "a closed ruling"). Either way the
  operative blocker is a **ruling**, and which act leg (b) meant is **R-CUT-3**. Separately, and
  independently of any ruling, `piQ` — one of the **four** of production's 19 states the companion
  does **not** carry — rests on the project's **first EARNED `DATA:` blocker** (§1.-191): the
  non-mining VA deflator is not constructible here, the repo holding the volume side of industry
  GVA and nothing to divide it by. ⇒ **no ruling can take the companion to production's full state
  set in this repo**; the residual search is one named ABS table for a human with a browser.

### Leg (c) — "re-mint"
Downstream of (a) and (b) by construction: `pac.update.expectation` re-mints `h` and the
growth-neutrality terms **from the speeds it is given**. Until a speed or a companion moves, there is
nothing to re-mint — the six mint files would be reproduced byte-identically, which §1.-237 already
demonstrated (the R1A pilot log was byte-identical to T4A's modulo timestamps).

## 2. The finding, in one line
**Phase 6's measurement work is complete and its execution work is entirely gated on rulings the
principal has not made** — plus one leg that is blocked by an earned data absence no ruling can lift.

## 3. What is asked of the principal — three decisions, each with its cost and its reversal

| # | decision | if YES | if NO | reversal |
|---|---|---|---|---|
| **R-CUT-1** | Does the twin **stop being a port** on any leg where AU data significantly rejects production's value? | opens `mining`, `prices`, `policy`'s π-leg. **Cost:** `mining` alone takes WALLS T2/T3 UNAVAILABLE (parking horizon Q866 > T_valid 520) — that is a measured loss of the long-run ToT test, not a risk | §1.-136 stands; the twin remains a faithful port and the three t-statistics are recorded as **disclosures in the RDP**, not as defects | a register entry restoring the ported value; nothing is minted until R-CUT-3 |
| **R-CUT-2** | If YES to any of R-CUT-1, **which legs**, one at a time or jointly? | `policy`'s π-leg is the cheapest (it is the only run in R1's set to **PASS a Tier-2 phase wall**, P5q Q11 = certified Q11) and costs magnitude everywhere (business inv 176 → 200 % of certified) | — | per-leg, from the kept R1 probe machinery (`dd_twin/r1_native.m`) |
| **R-CUT-3** | Is leg (b) **re-estimating** the companion's coefficients, or **re-specifying** it? | re-estimation needs a `make_belief_core.py` change and still cannot cover `piQ` | re-specification is **closed** (§1.-191) and needs that ruling reopened first | — |

## 4. What this memo does NOT claim
- It does **not** say the ported speeds are right. It says **the twin's data cannot reject** four of
  them, **can** reject two, and **has nothing to say** about five more.
- It does **not** say Phase 6 is impossible. It says the three legs are gated on **R-CUT-1..3** and,
  for leg (b)'s full state set, on data that is **not in this repo**.
- ⚠ Read `FINDINGS_T17_NLS_INFERENCE.md` §4 before acting on any `z`: it is a **one-sample** statistic
  and **overstates**; native and ported are **not estimates of the same object**; `'annealing'` is
  seeded but not global.

## 5. Recommendation
**PARK Phase 6 with this finding**, satisfying acceptance item 4 in its second form, and carry
**R-CUT-1/2/3** to the principal. The ladder's remaining open rows (`5.6g`, `5.6h`, `5.6i`, `4b-M1`,
`3.8C`, `M10`, and 5.3's owed ticket mappings) do not depend on any of them.

---

# OUTCOME — RULED 2026-09-07 by the principal (register §1.-357)

| ruling | RULED | what it means |
|---|---|---|
| **R-CUT-1** | ⚖ **NO** | The twin does **not** stop being a port. **§1.-136 FULL FIDELITY FIRST stands**; every speed remains production's. The two significant native rejections are **DISCLOSED in the RDP** — `S02_overview.tex`, *"What Australian data says about the ported adjustment speeds"* — with every number registered in **Check U** against the generated `phase6_estimation_report.txt`. |
| **R-CUT-2** | ⚖ **MOOT — not-arising, NOT decided** | It arises only under R-CUT-1 = YES. If R-CUT-1 is ever reversed, **R-CUT-2 must be answered fresh.** |
| **R-CUT-3** | ⚖ **NEITHER — the companion STAYS GENERATED** | `belief_core_*.inc` continues to be generated from production's compiled model. Re-estimating the carried 15 states is the §1.-136 override R-CUT-1 refuses; expanding toward production's 19 is closed by §1.-191 and, per §1.-b above, unreachable in this repo regardless. |

**The reason, stated as it was given, is not "the evidence is thin".** It is that the question is
**premature by a measured amount**: port coverage is **157 of 377 (41.6 %)**, and the unported
remainder includes the entire FX/rlong cluster Phase 3 was to carry. A speed fitted inside a
41.6 %-complete replication absorbs the replication's own substitutions — which §1.-237 measured from
the other side when **four of seven** hosts moved *closer* to the certificate at their native speeds.
`mining` is additionally unexecutable: its native speed puts the parking horizon past the solver's
own settling horizon and takes WALLS T2/T3 with it.

**What the ruling buys.** *"Australian data rejects production's mining and non-mining value-added
price adjustment speeds at t = 3.465 and 2.711"* is a finding **about the parent model**, it is
publishable, it costs no fidelity, and it survives whatever is ruled later.

**Reversal.** A register entry re-opening R-CUT-1. Nothing was minted and no pin moved; the R1 probe
machinery (`dd_twin/r1_native.m`) is kept, so the measurement is one battery away at any time.
⚖ **Phase 6 is therefore RULED, not merely parked** — leg (a) KEEP-PORTED throughout, leg (b)
companion generated, leg (c) moot by construction.


---
> **2026-09-15 pointer (row 12.3):** the three-regime cutover statement is `research/model_build/dd_twin_port/dd_twin_three_regime_2026-09-14/PRODUCTION_READY_DECLARATION_v2.md`, Amendment 2 (DECLARED under R58 on battery L91A, register §1.-436). Phase 6 remains RULED (R-CUT-1/2/3); this memo is unchanged.
