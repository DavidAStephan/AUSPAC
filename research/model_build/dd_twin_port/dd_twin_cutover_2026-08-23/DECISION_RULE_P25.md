# DECISION RULE P25 — executing the principal's wall ruling (option C) and the `res_decay` ruling

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 2a1429b3 + P24 working tree | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-23, BEFORE any edit or run -->

**Pre-registered. Not edited after the run.** Executes the principal's ruling of 2026-08-23
("implement what you recommend") on `DECISION_MEMO_walls.md`. Successor to P24 (§1.-119).

---

## §0 ⚠⚠⚠ A CORRECTION TO THE MEMO THE RULING WAS TAKEN ON — recorded FIRST, before anything

`DECISION_MEMO_walls.md` §2.1 stated: *"PHASE is exact on both investment legs in parity 1
(business inv and dwelling peak in the certified quarter), and it was not tuned for."*

**THAT IS FALSE, AND I PUT IT THERE.** The live report reads **`WALL P5q` twin Q15 vs certified
Q11 : false** and **`WALL P7q` twin Q11 vs certified Q7 : false**. I took it from
`monetary_irf.m`'s own summary paragraph — *"PHASE exactly on both investment legs"* — without
checking it against the wall verdicts three screens above it, **in the same pass whose whole
finding was that a report's summary paragraph contradicts its own walls.** `git show` at the
commit that introduced the sentence (`6d4a5587`) has `P5q` already `false` (Q13 vs Q11):
**it was never true for business investment.**

**⚠ WHAT THIS CHANGES, stated so the principal can re-rule if they wish:**
* It does **not** invert the recommendation. The core of option C — *misses on magnitude,
  hits on structure; the absent content is permanent* — rests on **SIGN passing 15 of 15**,
  which is verified and unaffected.
* It **does** shrink the structural wall set: option C described it as *sign + fx_ok + phase*,
  and phase is met **nowhere**. So this rule does **NOT** silently extend the demotion to phase
  (see §2 tier 2). Phase stays **BLOCKING and RED**, and is put back to the principal.

---

## §1 THE PREDICATE — which objects this ruling ranges over (§1.-115's device)

**IN SCOPE — exactly two files**, the two parity walls the memo named:
`dd_twin/parity/monetary_irf.m` (**W-R0**, 1e-2) and `dd_twin/parity/pf_monetary_irf.m`
(**W-PF**, 5e-2).

**OUT OF SCOPE, and each for a stated reason** — nothing here is touched:
* `gates/pf_gates_twin.m` — its `WALL W3e` miss is a **jumper-reversion** wall on the twin's own
  PF solution. It is a CORRECTNESS assertion, not a twin-vs-production comparison, and the memo
  ruled on parity walls. It stays blocking and stays red.
* `parity/govt_shock.m` — its crowding-out legs already carry no flag.
* `parity/tot_parking.m`, `parity/cutover_package.m`, `gates/pilot_gate.m` — structural
  throughout; nothing to demote.
* Every gate wall, ratchet pin, SANE/nominal bound, identity residual and BK leg. Untouched.

---

## §2 THE CHANGE — C1, and it is the ONLY behaviour change in this pass

Each parity leg is sorted into **three explicitly-labelled tiers**, printed as such:

* **TIER 1 — STRUCTURAL (BLOCKS).** Sign of every peak, `fx_ok`, the long-rate-rises leg, the
  unemployment-rises leg, the employment-falls leg. Contributes to `allpass`. **Currently all
  pass.**
* **TIER 2 — PHASE (BLOCKS).** Peak-quarter exactness (`P3`, `P5q`, `P7q`, `P10`). Contributes
  to `allpass`. **Currently all fail**, and it is left failing — see §0.
* **TIER 3 — MAGNITUDE (COMPARATOR, NO FLAG).** Relative peak miss against the **retained**
  1e-2 / 5e-2 reference band, printed for every leg with its miss and its multiple of the band.
  **Contributes nothing to `allpass`.** This is the ruled demotion.

**The token must carry the demotion, never hide it.** A bare `ALL WALLS PASS` is forbidden by
this rule. The token states the tier-1 verdict, the tier-2 verdict, and the count of tier-3
comparators outside band.

**C2 — `res_decay` = 1.0 RULED EXPLICITLY** in `twin_baseline.m`. Documentation only; the value
does not move. The per-block-EC-speed variant is recorded as a **named, unmeasured** alternative.

**C3 — the phase summary is DERIVED** at the generator, not typed (the §0 defect).

**C4 — CHECK U SECTION 3: INTRA-REPORT CONSISTENCY.** A report's prose vs its **own** wall
verdicts. This is the class that has now bitten **three times** — *"THERE IS STILL NO TERM
STRUCTURE"* vs `P13/P14` (§1.-97), *"prices miss sign"* vs `P8` (§1.-119), and *"PHASE exactly on
both investment legs"* vs `P5q/P7q` (here, in the pass that was looking for exactly this).
Neither Check T nor Check U S1/S2 can see it.

---

## §3 KILL CLAUSES

* **K1 TIER-1 REGRESSION.** Any tier-1 (structural) leg that passes in `P24-post/` fails after
  ⇒ KILL. The demotion must not move a structural verdict.
* **K2 NUMBER.** Any computed magnitude, peak, peak-quarter or residual differs from its
  `P24-post/` counterpart ⇒ KILL. Re-tiering must not move a measurement.
* **K3 NO HIDDEN GREEN.** If either token reads a bare pass without naming the demoted tier-3
  count, the change does not ship.
* **K4 CLAUSE 10** (accuracy regression, imported by name from §1.-117): any solve's `relres`
  worse than its pre-change value by more than one order ⇒ KILL.
* **K5 VISIBLE-FAILING CONTROL.** Check U's new section 3 must be **seen to FAIL** on a planted
  prose-vs-wall contradiction before it is believed. And the tier-1/tier-2 flags must each be
  seen to fire — tier 2 fires on the live tree (it is red), and tier 1 must be shown firing under
  a planted sign flip.
* **K6 SCOPE.** Any file outside §1's in-scope list changes behaviour ⇒ KILL.

---

## §4 PREDICTIONS

* **P-A** Tier 1 passes on both exercises; tier 2 fails 4 of 4 on parity 1; tier 3 reports
  **7 of 7** (W-R0) and **8 of 8** (W-PF) outside band. No measurement moves.
* **P-B** `PF GATES` keeps `WALLS MISS` — the ruling does not reach W3e. If it goes green,
  the scope leaked and K6 fires.
* **P-C** Check U section 3, run over the corrected tree, finds **zero** live contradictions;
  run over the *pre-P24* reports it would find the *"prices miss sign"* one. I will run it
  against `research/model_build/dd_twin_port/dd_twin_cutover_2026-08-23/pre/` as a **retrospective control** — a guard
  that fires on a defect it did not help find is stronger evidence than one that fires on a
  planted one.
* **P-D** ⭑ **WITHHELD**: I do not predict whether section 3 finds anything *new* on the live
  tree. Two of its three known instances were found by hand in the last two passes and the third
  was found by hand today; whether hand-searching has already exhausted the class is exactly what
  the run answers, and a prediction from the searcher is not evidence.

## §5 EXIT

Tier-1 green, tier-2 red and disclosed, tier-3 demoted and counted in the token, zero measurement
movement, Check U green with section 3's controls seen firing, `res_decay` ruled at the site,
register + memory + roadmap updated, and **§0's correction put to the principal**.
