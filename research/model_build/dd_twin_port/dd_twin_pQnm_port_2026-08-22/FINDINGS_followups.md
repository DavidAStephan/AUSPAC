# FINDINGS — the §1.-97 follow-ups: **Check T built and it found four more of its own class; all four price weights derived; `a_pQ_u` settled by the wall and KEPT**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 7ea7f757 (WORKING TREE DIRTY) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

Register §1.-98. Principal instruction: *"ok, implement what you recommend then keep
implementing."* Three of §1.-97's named items, in the order it named them. Production
untouched; R6 holds; nothing committed by the delegate.

---

## §1 — CHECK T: the twin's Check E analogue, and it found four more live stale claims

`auspac/aux/check_auspac_claims.py` + `auspac/aux/auspac_claims_pin.txt`. §1.-97 recorded that
**three guards read the parity reports' NUMBERS every run and not one reads their PROSE**, and
named the guard as a session of its own. This is it.

**What it tests.** Every `dd_twin` source line matching an explicit phrase list, naming an `AU_*`
variable, is resolved against the compiled joint model's own equations:

* **CLASS D** — "there is no driver at all" (`driven by its own residual`, `no term structure`,
  `nothing reads`, `there is no`, …). Violated if the variable's equation has ANY driver.
* **CLASS X** — "is exogenous / held fixed". Violated only if the variable's **TRANSITIVE**
  driver closure reaches something non-exogenous.

⚠ **The two classes are not a refinement, they are the difference between a working guard and a
noisy one.** A first draft tested driver-set non-emptiness for everything and produced false
positives on `supply.mod`'s `AU_ELS_L is exogenous` and `AU_NSTAR_L is exogenous` — both
CORRECT claims about objects that DO have equations, over drivers that are themselves all
exogenous trends. Production's Check E is transitive for exactly this reason; the twin's had to
be too. A second draft attributed claims from a three-line window always, and mis-attributed
four claims to a neighbour's variable; attribution now prefers the claim line itself.

**Detection is deliberately over-inclusive** (Check M's doctrine): a false positive costs one
line in the pin, a false negative cost five sessions. 19 candidates, each hand-adjudicated once
as `TRUE` / `SUPERSEDED` / `SCOPED` / `OPEN`; the pin is keyed on a hash of the **normalised
claim text**, so reflowing a paragraph keeps the verdict and **rewording retires it** — rewritten
prose is a new claim and must be re-adjudicated.

**Two controls, both seen working.**
* The **negative control** writes the verbatim §1.-72 sentence to a temporary source and re-runs
  the live detector and resolver over it. It fires: `AU_RKB_GAP` has 1 driver (`AU_I10Y_GAP`) in
  the compiled joint model. **What fires is the real machinery, not a mock.**
* The **ratchet** was tested by appending a synthetic claim (`nothing reads AU_I10Y_GAP`) to a
  probe: `CHECK T: FAIL`, one unpinned candidate, and the tree restored. It fires on the NEXT
  case, which is the whole point of a ratchet.

### ⚠⚠⚠ Its first run found FOUR live stale claims beyond the one it was built for

| where | the claim | why it is false |
|---|---|---|
| `prices.mod` + `prices.m` | *"AU_HH_DIR … is NOT wired, deliberately: the twin has no wage block … until then AU_HH_DIR stays exogenous"* | **§1.-74 built the wage block AND made `AU_HH_DIR` the identity `AU_COE/AU_PQ`** (`simulation/identities/model.inc:14`, live). The paragraph argues at length against wiring a channel that has been live for six sessions, and its own premise went false in the same pass |
| `dwelling.mod` | *"business investment's channel still requires the 10y, which is still absent"* | false from §1.-74; §1.-97 measured that channel at 13.6 % of the monetary peak |
| `dwelling.mod` | *"the twin has no supply block, so the O-target is an accelerator on OBSERVED GDP"* | false from §1.-75/-76; the driver is `AU_ELS_L`, as the same file's own companion note says |
| `dwelling.m` | *"It is NOT a term structure"* (as a standing claim) | false from §1.-74 |

**The `AU_HH_DIR` one is the most instructive.** The paragraph set its own closing condition —
*"this closes when wages migrate"* — the condition was **MET**, and nobody came back to the
sentence. A conditional written into a comment is a promise nothing in the repo collects on.

All four corrected in place, false sentences **quoted and dated** rather than deleted, which is
why they now appear in the pin as `SUPERSEDED`. ⚠ **The guard then caught my own new prose**
("`AU_U_GAP` had no perceived law in this block") and it is pinned `SCOPED` — a claim about a
block's *perceived* law is a different object from its drivers in the joint model.

**Stated limits, in the script's own header.** It reads VARIABLE NAMES: the two §1.-97
corrections phrased in English — *"the O-target is built on observed GDP"*, *"a reduced-form
AR"* — are invisible to it. It tests driver-set NON-EMPTINESS, not magnitude (WALL 6 / Check J
are the magnitude side). It reads the GENERATED joint model, so it is only as current as the
last `build_joint`.

## §2 — All four price-target weights are DERIVED, and one had drifted

`prices.mod` typed three weights as decimal literals where `consumption.m` derives its from
`model_object.json`. All four are now derived; the `.mod` keeps placeholders only so the block
compiles standalone, and `prices.m` **asserts each within 1e-3 RELATIVE** before overwriting —
a typo guard, deliberately not an equality test, since an equality test would re-freeze the very
drift this removes.

| weight | placeholder | derived | rel delta |
|---|---|---|---|
| `a_pQ_w_w` | +0.004367000000 | +0.004367000000 | 1.99e-16 |
| `a_pQ_i_w` | −0.000210000000 | −0.000210000000 | 0 |
| **`a_pQ_y_w`** | **+0.000738000000** | **+0.000737564322** | **5.907e-04** |
| `a_pQ_pi_w` | +0.000070000000 | +0.000070000000 | 1.94e-16 |

Estimates moved in the 10th decimal (`au_ecm_pac_pq` 0.0490857257 → 0.0490857253). Full battery
green. ⚠ The report's `<- MOVED` marker was first written as "delta ≠ 0" and flagged the two
1e-16 rows — a false claim in a tracked artefact, the exact class this session is about. Fixed
to a 1e-12 relative threshold in the same pass, and recorded rather than quietly corrected.

⚠ **A control worth keeping**: the Check-T prose corrections were run through the pilot ON THEIR
OWN first, and every gate number and every price estimate came back **unchanged** — so the
comment edits are demonstrably inert and the weight change that follows is attributable.

## §3 — `a_pQ_u`: the wall said KEEP, and prediction P-U2 is refuted

Rule pre-registered in `DECISION_RULE_apQu.md` before any change, committing **both ways**.
`AU_U_GAP` declared as `esat_pq`'s sixth member and the target's fifth kind-ll component at
`a_pQ_u_w` = `a_pQ_u`·0.01/100 = **−2.1e-06**, read from `model_object.json`.

⚠⚠ **TWO bridges at one weight — the only such weight in the twin**: fraction→pp (×0.01) because
production's `u_gap` is fraction class and `AU_U_GAP` is pp, AND percent→log-level (/100) because
`piQ_hat` is percent class and the twin's target is a log level. The place this block could have
acquired a 10,000×.

**WALL 6: ratio 1.268e-03 against the unwidened 1e-3 ⇒ KEEP.** Full K-ladder green:
`PILOT GATE: ALL PASS`; `tot_parking ALL WALLS PASS` with `T_shk` = 346 and T2/T3 evaluated;
`cutover_package ALL WALLS PASS`; `PF PHASE-2: PASS` with **LEG C 1.177e-04** under the unwidened
1e-3; §6.3 `ALL WALLS PASS`. **WALL P8 — the §1.-75 load-bearing price sign — holds**, and the
inflation peak moved −0.032710 → −0.032712 %/q, the right direction. Downstream contamination
zero: no non-price block estimate moved.

* **P-U1 CONFIRMED**: `au_pq_ugap_ar_L1` = **0.9200**, between `au_pq_pigap_ar_L1`'s 0.2092 and
  `au_i_gap_ar_L1`'s 0.9775, as the rule bracketed it.
* **⚠ P-U2 REFUTED.** Its first half held — the bound bound (1.268e-03 < 1.998e-03) — but its
  stated honest prior was REVERT, and the component passes. Recorded, not re-scored.

### ⚠⚠⚠ Why the §1.-75 exclusion was *nearly* right and still failed the test it claimed to pass

The two thinnest components in the twin are thin for **opposite** reasons, and the contrast is
the session's most transferable result:

| component | weight | perceived ρ | minted h | WALL 6 ratio |
|---|---|---|---|---|
| `AU_PI_GAP` | 7.0e-05 | **0.2092** | 8.44e-04 | 1.281e-03 |
| `AU_U_GAP` | **−2.1e-06** | 0.9200 | 2.4323e-02 | 1.268e-03 |

`AU_PI_GAP` is thin because its **persistence** is small; `AU_U_GAP` because its **weight** is.
The §1.-75 raw-coefficient argument was the right intuition about the weight and **the wrong
instrument for the question**, because a contribution is weight × h × std and **h had never been
computed for this state** — it could not be, without declaring the component. That is why the
question could only be settled by making the change and letting the wall decide.

`probes/ugap_channel_probe.m` measures it on a +1pp-of-GDP government demand shock (the shock a
direct slack leg is about, shock size derived from the launch-point government share):
`UGAP CHANNEL PROBE: PASS`, all three walls hold, the component adds **+5.25e-05 pp** to the
price level at Q60 with production's sign (a demand expansion cuts slack, `a_pQ_u` < 0 raises the
desired price level). ⚠ It hit the documented `pval_block` trap on the way — the perceived law
is not cherrypicked and `pval` correctly asserted; recorded rather than silently worked around.

## §4 — Where `pQ_nm` now stands

**Every live loading in `piQ_hat`'s precondition table is now a declared component** —
`a_pQ_w`, `a_pQ_i`, `a_pQ_y`, `a_pQ_pi`, `a_pQ_u` — with `a_pQ_GST` the sole disclosed absence
(no constructible tax series). The block went from three components to six in one session, and
the WHERE-EACH-LOADING-ENDED-UP table in both the `.mod` and the report makes the precondition a
bijection rather than a checklist.

**NAMED, not taken**: the diagonal-companion STATE question (⛔ a design decision for the
principal, not a port); Check T's English-phrased-claim blind spot; whether Check T should join
the twin battery as a standing item.
