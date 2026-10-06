# DECISION RULE — PASS 31 (dd-twin STAGE 1, second attempt: PHASE)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-23 -->

**Pre-registered BEFORE any edit or any run of the replacement.** ⛔ **NOT EDITED AFTER THE RUN.**
Successor to `DECISION_RULE_P30.md`, **which is not edited** (driver §0 non-negotiable 5). Driver
§0 **S-4** allows a second attempt with a different approach; a third without a ruling is thrashing.

---

## §0 ⛔ WHAT KILLED PASS 30, MEASURED — AND THE CORRECTION IS RECORDED HERE, NOT THERE

P30's **K1 fired on all four legs** and P30 stands as written. What it was measuring, and what it
actually caught, are different things, and the difference is the finding.

**K1 said**: the A0 reproduction — the enumerated forcing, run through the host's own recursion —
must reproduce the simulated path to a **relative** error under **1e-10**. Measured: **3.8e-08 /
1.1e-07 / 2.7e-09 / 8.2e-08**. Four VOIDs.

**Two diagnostics were run before anything was redesigned** (§1.-107: a diagnostic must reproduce
the failure before it may explain it).

`floor_diag.txt` evaluated the consumption host on the **raw** simulated path and found a residual
of **6.4529e-03** — with `max == median` to five figures, i.e. **constant**. ⚠⚠ That was **my own
omission, and of exactly the §1.-107 class one level down**: `res_AU_HH_COR` is **live** on the
projection since §1.-118 made `res_carry='hosts'`/12 the `twin_baseline` default, and I dropped it
from the levels diagnostic on an argument — "it cancels in the difference" — that is **true of the
difference and was applied to the level**. `floor_diag2.txt` reads it back: **−6.452921e-03,
constant to 1e-14**, the magnitude matching the unexplained residual exactly. (⚠ that file's own
`Match : false` line is a **sign** slip in my comparison, not a failed identification — it tests
`|max(rr) − +6.4529e-03|` against a value that is negative.)

`floor_diag2.txt` then measured **the object the recursion actually propagates** — the
**shock-differenced pointwise** host residual, in log units:

| leg | pointwise floor | P30's propagated error | ratio | A0 peak quarter exact |
|---|---|---|---|---|
| consumption | 9.2838e-11 | 2.3542e-10 | 2.5 | **true** |
| business inv | 2.0007e-11 | 2.1390e-10 | 10.7 | **true** |
| dwelling | 4.7606e-12 | 7.9296e-12 | 1.7 | **true** |
| prices | 5.7518e-11 | 1.0030e-09 | 17.4 | **true** |

and the **drop-one-term** control on consumption:

| term dropped | max abs residual | x full |
|---|---|---|
| (none) | 9.2838e-11 | 1 |
| `pe_ocor` | 2.5760e-06 | 27,747 |
| `GN*diff(AU_HH_OCOR_L(-1))` | 3.3411e-05 | 359,880 |
| `a_c_i*pe_i_gap` | 3.0315e-04 | 3,265,382 |
| `a_c_pi*pe_pi_gap` | 9.7535e-07 | 10,506 |
| `a_c_pv_yh*pe_yh` | 1.7769e-05 | 191,399 |
| `a_c_pv_ygap*pe_c_ygap` | 2.7758e-06 | 29,900 |
| `a_c_pv_ugap*pe_c_ugap` | 8.0689e-06 | 86,914 |
| the EC term itself | 3.7042e-04 | 3,989,930 |
| the AR term itself | 6.6366e-05 | 714,859 |

**THE ENUMERATION WAS EXACT.** Every enumerated term is load-bearing by four to six orders, the
propagated error is 1.7x–17.4x the simulation's **own** per-quarter floor, and **the peak quarter —
the only object Stage 1 rules on — reproduced exactly on all four legs.**

⚠⚠⚠ **K1's 1e-10 WAS A WALL SET BELOW THE ACHIEVABLE FLOOR, AND IT IS THE EIGHTH INSTANCE IN THIS
CHAIN.** §1.-116's D-FLOOR "could not be satisfied by the floor it named" was the seventh; §1.-81
recorded the remedy — *derive the wall, do not type it*. The specific mechanism here is new and
worth naming: **K1 was expressed as a RELATIVE error while the floor it had to clear is ABSOLUTE**
(the simulation's per-equation residual, which does not shrink because a response is small). So
the wall's stringency varied inversely with each leg's response size — **§1.-95's "a record pinned
by an ABSOLUTE tolerance cannot survive a units change", running backwards.**

⭐ **AND THE KILL WAS NOT WASTED.** Without it I would have published four counterfactuals on an
enumeration nothing had tested. The drop-one table is the evidence the enumeration is right, and it
exists **only because K1 forced it**.

## §1 THE REPLACEMENT CONTROL — a COMPARISON and a DERIVED FLOOR, with no typed tolerance

A leg's recursion is **VALIDATED** iff all three hold. Two are ratios between measured quantities
and one is a comparison to the simulation's own floor. **None is a typed absolute tolerance**, which
is the defect §0 just recorded.

* **C-a DROP-ONE.** Removing **any** enumerated term makes that leg's pointwise residual **>= 100x**
  the full enumeration's. Measured margin on consumption: the tightest term is **10,506x**, two
  orders of headroom.
* **C-b PROPAGATION.** The recursion's propagated error is **<= 1000x** the leg's own measured
  pointwise floor. Measured margin: worst is **17.4x**, ~1.8 orders of headroom.
* **C-c PHASE FIDELITY.** A0's peak quarter equals the **shipped** peak quarter exactly. This is
  the object being ruled on, so it is walled exactly and not by a band.

A leg failing any of the three is **VOID** and no ruling is taken from it. If all four are void,
**Stage 1 is reported failing** and the driver moves on (driver §0 non-negotiable 1).

## §2 THE CLASSIFIER — refined, with the reason recorded, and it cannot launder anything

P30 §5(A) asked "does production's `(ec, ar)` land the peak within 2 quarters of certified". On
P30's own numbers that mis-sorts **dwelling**: A0 **Q11**, A1 (production's `ec`) **Q4**, certified
**Q7**. Production's speed **overshoots**, so certified is **BRACKETED** — there exists an EC speed
strictly inside the twin-to-production range that puts the peak exactly at Q7 — yet a bare
`|Q_A3 − Q_cert| <= 2` test calls that "not speed-explained". The economically meaningful question
is **reachability**, not proximity to one endpoint.

⭑ **REFINING (A) vs (C) CANNOT MAKE ANYTHING GREENER, AND THAT IS WHY IT IS SAFE.** Under P30 §5,
**both** (A) and (C) leave the leg **BLOCKING and RED** — (A) routes it to S-3, which is a recorded
opportunity, explicitly *not* a demotion. **Only (B) demotes, and (B)'s criteria are unchanged and
tightened below.** So this refinement moves attributions, never verdicts.

Per leg, with `Q_cert` certified and `Q(ec, ar)` the peak quarter under the held-fixed forcing:

* **(A) SPEED-EXPLAINED -> S-3** if `Q_cert` lies in the closed range spanned by `Q(ec, ar)` as
  `(ec, ar)` sweeps the twin's values to production's — i.e. **some speed inside that range hits
  the certified quarter**. The sweep is reported as a table, so the claim is readable, and the
  **exact** `ec` that lands `Q_cert` is printed when one exists. **The leg STAYS BLOCKING AND RED.**
* **(B) FORCING-BOUNDED -> DEMOTE to a TIER-3 comparator** (§1.-120 machinery) only if **all three**:
  * **(B1)** `Q_force >= Q_cert` — the composite target itself peaks no earlier than the certified
    peak, so **no host speed whatever** could reach it; **and**
  * **(B2)** the target's lateness is **dominated by a NAMED component whose reduced-or-absent
    status is already MEASURED** in the register — the same measured-permanent cause as magnitude;
    **and**
  * ⭑ **(B3) THE LATENESS IS NOT ENDOGENOUS TO THE HOST SPEEDS THEMSELVES.** ⚠⚠ This clause is
    new and it is the one that matters. The twin's composite targets read the twin's **own** gaps
    (`AU_Y_GAP`, `AU_U_GAP`, `AU_HH_OCOR_L` via income), and those gaps are late **because the
    hosts feeding them are slow**. If the dominant late contributor is such a gap, then "the
    forcing is late" is **the same estimated-speed fact restated one equation upstream**, not
    absent belief content — and demoting on it would launder a speed result as a permanent
    structural absence. Such a leg goes to **(C)**.
* **(C) NEITHER -> stays BLOCKING and RED**, in those words.

## §3 PREDICTIONS — scored verbatim

* **P-1** The rebuilt control **VALIDATES all four legs** (C-a, C-b, C-c). ⚠ Stated as a
  prediction but it is near-certain from `floor_diag2` — the margins are already measured. It
  carries little weight and I am saying so rather than claiming a hit later.
* **P-2** **BUSINESS INVESTMENT classifies (A)**: certified Q11 is bracketed (A0 Q15 -> A3 Q10).
* **P-3** **DWELLING classifies (A)**: certified Q7 is bracketed (A0 Q11 -> A1 Q4). This is the
  case that motivated §2 and it is stated before the sweep is run.
* **P-4** **CONSUMPTION fails (B3) and classifies (C)**: the single largest contributor to
  `AU_HH_TARGET`'s movement at its own peak is an **endogenous twin gap** — `AU_HH_OCOR_L` (income,
  which is `AU_COE/AU_PQ` since §1.-74), `AU_Y_GAP` or `AU_U_GAP` — carrying **>= 50 %** of it.
* **P-5** **PRICES fails (B3) and classifies (C)**: the largest contributor to `AU_PQ_TARGET` at
  its peak is `AU_PQ_O` (the trend-ULC O-target, §1.-75/-76), **>= 50 %**.
* **P-6** **ZERO LEGS DEMOTE.** No token changes and no shipped file is edited. Stated plainly so
  that a demotion, if one happens, is a **refuted prediction** and is visible as one.
* **P-7** The certified quarter is **NOT** reachable for prices at any `ec` in the swept range
  (certified Q5 against a forcing that peaks Q27).

## §4 KILL CLAUSES

* **K1'** A leg fails C-a, C-b or C-c -> that leg is VOID, no ruling taken. All four void ->
  Stage 1 reported failing.
* **K2** Any of the eleven battery tokens moves -> **S-1**: revert, halt, report.
* **K3** Check T, U, V or W goes red -> revert, halt, report.
* **K4** Three or more legs' A3 land **exactly** on certified -> STOP AND AUDIT before ruling.
* **K5** Anything is written outside `dd_twin/probes/` and `research/dd_twin_finish_2026-08-23/`,
  except the single authorised edit in §5 -> revert.
* **K6** CLAUSE 10 (§1.-117): any solve's `relres` worse than pre-change by more than one order.
* ⭑ **K7 — NEW, AND IT IS P30's LESSON MADE INTO A RULE.** No criterion in this pass may be a
  **typed absolute tolerance on a quantity whose achievable floor has not been measured**, and none
  may be expressed as a **relative** error against a response magnitude when that floor is
  **absolute**. Every criterion in §1 is a ratio between two measured quantities or a comparison to
  a measured floor. ⚠ If a criterion is found violating K7 after the run, **it is recorded in the
  successor, not edited here.**

## §5 WHAT THIS PASS MAY AND MAY NOT CHANGE

**MAY**: rewrite `dd_twin/probes/phase_probe.m` and its report; write under
`research/dd_twin_finish_2026-08-23/`; and — **only if §2 (B) fires for a leg**, i.e. only if
**P-6 is refuted** — edit `dd_twin/parity/monetary_irf.m` to move that leg's phase verdict from
TIER 2 to TIER 3 and re-run parity 1, with the token **naming the demoted count**.

**MAY NOT**: widen, re-scope or delete any wall; demote by any route other than §2 (B); touch
production; touch `dd_twin/model/`, `dd_twin/gates/`, `twin_baseline.m`, any tolerance, default or
ratchet pin; commit, push, branch or stash.
