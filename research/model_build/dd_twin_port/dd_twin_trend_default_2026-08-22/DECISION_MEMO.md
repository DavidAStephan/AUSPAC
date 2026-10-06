# DECISION MEMO — ⛔ Checkpoint A, ruling 1: the `opts.trend` default flip

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 20b4c6e6 (WORKING TREE DIRTY — §1.-85/-86 uncommitted) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

**Stage 2 of `research/sessions_archive/NEXT_SESSION_dd_twin_roadmap.md`. This memo presents evidence,
options, costs and a recommendation, and takes NO ruling — the decision is the
principal's. If ruled ON, execution is its own session (full battery re-run, every
wall re-read, before/after published — the §1.-82(17) prohibition pattern), not this
one.**

## The question

`twin_baseline(T, opts)` extrapolates the genuine trend drivers only when
`opts.trend = true`; the default is FALSE, so **every gate, parity exercise and PF
probe ever run reads a projection with no population, efficiency or world-demand
growth in it**. §1.-81 built the option and deliberately did not flip it; §1.-84
removed the recorded blocker. Should the default flip to TRUE?

## Evidence on file (all `[stated]` from the cited artefacts)

* **The recorded blocker is GONE.** §1.-83 measured the trend-ON pathology: a nominal
  spiral rooted in Y_GAP drift (+0.118 %/q; S_GAP −19.8 %/q; inflation accelerating).
  After §1.-84's step (ii) (`wdr_window='bgp'`, `rest_growth='bgp'`),
  `ygap_carrier_probe` STAGE C measures the shipped trend-ON config: **d(AU_Y_GAP)
  +0.00019 %/q, gY +0.52506 vs gY* +0.52488, worst trade differential 0.00153,
  inflation acceleration +0.00006** — and it **solves to Q400** in-probe (the §1.-82
  "trend-ON only reaches Q240" fact predates step (ii)).
* **Trend-OFF is also, separately, healthy since §1.-82**: the twin converges to a
  stationary point (differentials ≤ 0.00117 %/q), baseline solves to Q520,
  `tot_parking` ALL WALLS PASS, and the whole §1.-85/§1.-86 PF record (LEG C PASS,
  PESTAR ≈ 0, the three stage-1 exhibits) is certified trend-OFF.
* **What is NOT measured under the shipped trend-ON config**: coarse/fine `T_valid`
  (the tot_parking verdict numbers Q520/Q59 are trend-OFF; the eff-regime probe's
  Q58/Q64 fine reads predate the §1.-84 wdr/rest changes), the PF horizon
  characterisation (PESTAR, LEG C — §1.-84 dissolved the terminal-condition problem
  *trend-OFF*; with a genuine common trend a constant PE* = ec·g/(1−(1−ec)β) should
  now be correct-by-construction, but it is a prediction, not a measurement), and
  every parity IRF's sensitivity to the baseline switch.

## Options and costs

**A — flip ON, as its own dedicated session, before stage 3 starts (RECOMMENDED).**
One deliberate pass: default flipped, full twin battery re-run (pilot gate, parities
1/2/3, cutover package, PF phase-0/2 + the three §1.-86 exhibits), `T_valid`
re-derived coarse+fine, PESTAR re-derived at the new baseline, every wall re-read,
before/after published. Cost: one full session of runs; the §1.-85/-86 PF record
becomes a dated trend-OFF vintage (it stands as evidence — nothing is invalidated,
but the LIVE reference numbers move once). Risk: the unmeasured items above could
surprise; the session is designed to measure exactly them. Benefit: stages 3–5 (the
belief-layer port, twin-space estimation, debts) land ONCE on the final baseline — a
forecasting cutover on a no-growth default projection is economically wrong, and
flipping later re-baselines stage-3+ records a second time.

**B — defer the flip to stage 6 (cutover).** Keep OFF through stages 3–5. Cost: the
entire stage-3 parity record and stage-4 estimates' validation exercises are measured
on a baseline that is then re-baselined at cutover — the double-churn §1.-82(17)
exists to forbid; the flip lands at the moment of maximum consequence with the least
room to absorb a surprise. Benefit: nothing moves now.

**C — never flip: two-regime doctrine.** OFF stays the default for IRF/parity
(a stationary reference, the closest analogue of production's gap space); ON is the
declared mode for long-horizon/forecast exercises; documented at cutover. Cost: a
certified model whose default projection has no trend growth, forever policed by
convention ("which mode does this exercise read?") — the staleness class this project
treats as its dominant failure mode. Benefit: cheapest; IRF exercises difference two
sims and are approximately baseline-invariant anyway.

## Recommendation

**A.** The blocker was measured gone at §1.-84 and the coherent trended projection is
what step (ii) was built to deliver; the remaining unknowns are exactly what the flip
session's before/after is designed to measure, and doing it before stage 3 means every
subsequent record lands once. If ruled A, the flip is executed as its own session per
the roadmap — not here.

**STOP — no ruling taken by this session.**

---

## ⛔ PRINCIPAL RULING (2026-08-22, recorded at register §1.-87)

**Option A — the default FLIPS ON, executed as its OWN dedicated session before
stage 3**: full twin battery re-run, `T_valid` re-derived (under ruling 2's new
criterion, so it is derived once), PESTAR re-derived, every wall re-read, one
deliberate pass, before/after published. Not executed in the stage-2 session.
