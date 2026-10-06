# ⛔ STAGE 5 — the pay-vs-disclose adjudication memo (dd-twin named debts)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 4a473631 (WORKING TREE DIRTY — §1.-89..91 uncommitted) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

Register §1.-91. The roadmap's stage-5 deliverable, pulled forward per §1.-90's
recommendation A (the principal's "keep implementing" delegation): the consumption
state-port kill made the NAIRU debt's sequencing urgent, and the roadmap always
allowed this memo to be drafted early ("5's adjudication memo can be drafted any
time"). **One memo, six debts, each with: what it costs at cutover if merely
disclosed, what paying it involves, and a recommendation. Present and STOP — no
ruling is taken by a delegate; rulings are recorded after the STOP line (the §1.-87
pattern).** Every number cited to its artefact; no MATLAB was needed beyond the
already-run §1.-91 harness verification.

## D1 — the non-structural NAIRU (§1.-76) — **the one that now BLOCKS stage 3**

* **What it is**: `AU_UBAR` is production's own HP(1e5) proxy — a FILTER, exogenous
  to every shock. Both structural constructions failed by measurement
  (`data/supply_construction_report.txt`, §1.-76): a wage-Phillips ML NAIRU piles up
  (signal/noise 1e-6, constant 6.28pp); an Okun-identified NAIRU is CIRCULAR (u* → u,
  no cycle) — and the circularity generalises to any supply side whose potential
  needs employment at the NAIRU. Production escapes by not identifying it
  (`u_star_gap` exogenous AR(0.97), `au_pac.mod:2713`).
* **Live symptoms, measured**: T6's slack divergence under a permanent ToT shock
  (−0.132pp @Q346 and widening, §1.-82 — under the wall, not absent);
  `eps_ustar` GDP sign FLIP vs production (twin contractionary on all seven legs —
  no supply→demand channel, §1.-76(8), sized 5.324e-03); and NEW at §1.-90: **the
  state-port kill** — the PV-anchored consumption channel amplifies the diverging
  slack path until the backward Newton dies @Q312 < T_ec 346.
* **Cost if disclosed at cutover**: the belief-layer state port stays blocked (or
  ships with permanent-shock wall coverage reduced to UNAVAILABLE); every
  permanent-supply exhibit carries a wrong-signed or divergent leg; the RDP must
  disclose a NAIRU that never responds to permanent real shocks.
* **Paying it involves**: NOT a structural identification (twice refuted) — a
  RE-ANCHORING mechanism: let `AU_UBAR`/trend employment absorb permanent
  labour-market shifts (production's own `eps_ustar` device made live to the twin's
  permanent shocks, or a slow error-correction of the NAIRU toward a long-run
  anchor that does NOT read the output gap — the circularity constraint binds the
  design). **The designed first measurement** (cheap, decisive for §1.-90's
  `[inferred]` link): re-run the killed configuration's shocked path with
  `u_star_gap` re-anchored; if it solves ≥ T_ec, the substrate attribution is
  `[stated]` and the pay design has its target.
* **Recommendation: PAY, and pay FIRST** — it now gates stage 3, it is the twin's
  largest wrong-sign surface, and the §1.-90 kill gives the pay session a
  pre-registered success criterion for free.

## D2 — the weak rate channels (§1.-79, strengthened §1.-86)

* **What it is**: business investment's monetary magnitude ~6% of certified; the
  twin-PF 10y OVERSHOOTS on impact (+0.51 vs +0.28 pp ann) and does NOT anticipate
  dated shocks (impacts exactly 0 for k>1 vs production's 0.2755→0.1478) — the
  financial/FX expectation channels run the perceived AR law under PF (§1.-86).
* **Cost if disclosed**: forward-regime exhibits permanently non-anticipating in the
  term structure; the §6.2 business-investment leg stays the worst magnitude miss.
* **Paying it involves**: exactly R-B3(a), ALREADY RULED staged-and-gated — the MCE
  transform extension to the financial/FX PV objects, its own phase-0-style probe at
  the §4 financial/FX rollout step; plus a term-structure channel into the
  business-investment target (a stage-3 rollout item, not a new decision).
* **Recommendation: PAY VIA THE ALREADY-RULED PATH** — no new ruling needed; the
  probe's kill criteria protect the downside. Sequencing: after D1 (its exhibits
  read cleaner on a non-divergent substrate).

## D3 — the nominal-level unit root (§1.-74, disclosed)

* **What it is**: the twin anchors INFLATION (`AU_PIBAR`, §1.-79) but the price
  LEVEL keeps its unit root — §1.-84 fixed real-side coherence only.
* **Cost if disclosed**: long nominal simulations drift in level; level-targeting
  exhibits unavailable. Production's own nominal side is inflation-anchored, not
  level-anchored — the twin is family-conformant here.
* **Paying it involves**: a price-level error-correction leg nothing in the family
  carries — economics by convenience.
* **Recommendation: DISCLOSE.** Not a defect against the comparator family; the RDP
  states it once.

## D4 — the EH joint-expectation debt (§1.-79/§1.-86)

* **What it is**: the 10y is a truncated 40-quarter EH sum over the PERCEIVED
  policy-AR path (79.1% span coverage, §1.-79's restated control) — beliefs about
  the rate path are not jointly consistent with the other belief states.
* **Cost if disclosed**: the belief/realized wedge in the term structure persists;
  E3-class exhibits carry the §1.-86 disclosure forever.
* **Paying it involves**: the same surface as D2's R-B3 probe — a joint expectation
  is what the MCE-transform extension delivers under PF; the backward-regime wedge
  is production's own insulated design read one way.
* **Recommendation: FOLD INTO D2** — not a separate payment; adjudicate once at the
  R-B3 probe.

## D5 — `AU_COE` scale hygiene (§1.-81)

* **What it is**: `AU_COE` at 1.516e7 ($m) in a Newton vector spanning 1e5..1e-4;
  the "$bn not $m" doctrine was applied to the capital stocks and not this flow.
  The relative-residual machinery makes it non-blocking — but §1.-90's E2 backward
  leg needed the derived 8-ULP wall precisely because the typed 1e-9 is 0.54 ULP of
  this scale, and the next absolute tolerance anyone writes will hit it again.
* **Cost if disclosed**: a standing hazard class (three measured instances).
* **Paying it involves**: a /1000 rescale at the bridge with the visible-bridge
  doctrine, one estimation re-run, battery re-read — mechanical, low-risk.
* **Recommendation: PAY, CHEAPLY, at the next full re-estimation session** (ride
  along with D1's pay session rather than its own pass).

## D6 — `au_pac.mod:2489` vs `:2147` (PRODUCTION-side comment contradiction, §1.-77)

* **What it is**: the `:2489` comment claims `ib_hat` keys off exogenous
  `ln_Leff_cyc` (deepening loop broken); the equation at `:2147` keys off
  capital-inclusive `ln_QN_nm_cyc` — implied user-cost elasticity 0.8255 vs
  `sigma_nm` 0.5366 (a 53.8% amplification; BGP unaffected). The twin ports the
  EQUATION, per doctrine.
* **Cost if disclosed**: the prose keeps contradicting the compiled model — the
  repo's dominant failure mode, in the monolith itself.
* **Paying it involves**: a COMMENT fix in `au_pac.mod` (no equation moves, no
  regime recompiles; Check E fires on staged `au_pac.mod` and the claim closure is
  reporting-only either way). It touches production, so it waits for explicit
  principal direction per the hard rule.
* **Recommendation: PAY (one comment), bundled with the next principal-directed
  production touch** — not worth its own session.

## ⛔ STOP — rulings requested (recorded below once the principal answers)

* **R-S5a**: D1 NAIRU — pay first, with the §1.-90 re-anchoring probe as the pay
  session's pre-registered criterion? (Recommended: YES. This simultaneously rules
  §1.-90's option A and unblocks stage 3.)
* **R-S5b**: D2+D4 — pay via the already-ruled R-B3 staged probe, after D1?
  (Recommended: YES.)
* **R-S5c**: D3 — disclose? (Recommended: YES.)
* **R-S5d**: D5 — pay, riding D1's session? (Recommended: YES.)
* **R-S5e**: D6 — pay as a one-comment production fix at the next directed
  production touch? (Recommended: YES.)

## RULING (recorded after the STOP; principal-directed 2026-08-22 — "implement what you recommend then continue with the workflow")

* **R-S5a: PAY FIRST — RATIFIED.** D1's pay session opens immediately; its first
  measurement is the pre-registered re-anchoring probe on the §1.-90 killed
  configuration (`research/model_build/dd_twin_port/dd_twin_d1_nairu_2026-08-22/`). This simultaneously rules
  §1.-90's option A.
* **R-S5b: RATIFIED** — D2+D4 paid via the already-ruled R-B3 staged probe, after D1.
* **R-S5c: RATIFIED** — D3 disclosed (family-conformant).
* **R-S5d: RATIFIED** — D5 rides D1's re-estimation pass, as its own staged step.
* **R-S5e: RATIFIED** — D6 as one production comment at the next directed production
  touch (deferred per the untouched-production rule; not this twin session).
