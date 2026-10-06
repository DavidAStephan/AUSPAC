# DECISION RULE — §6.3: E2 double shock + E3 forward guidance (the §1.-67 PF exhibits)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 20b4c6e6 (WORKING TREE DIRTY — §1.-85/§1.-86 uncommitted) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-21 -->

**Pre-registered BEFORE the run and not edited after.** Stage 1(b) of the roadmap;
production's own E2/E3 exhibits are `dynare/pf/pf_e2_double_shock_run.m` /
`pf_e3_forward_guidance_run.m` (§1.-67), whose constructions this ports. Executed by the
new `dd_twin/parity/pf_e2_e3.m` (CWD = `dd_twin/model/`, judged by its report token).
R6 and the §1.-85 horizon disclosure travel with every forward number. Both twin
regimes run: twin-R0 (backward) and twin-PF (the m=1 MCE variant), the §1.-85
configuration, PESTAR derived once at 2T = 400 and held fixed, trend-OFF baseline.

## E2 — the FR-BDF "double shock" (stylised section-6.4 twin)

* **SR leg**: +0.25 %/q on `res_AU_I_GAP` at Q1 (the pin convention, READ).
* **TR leg — OBJECT DIFFERENCE, disclosed up front**: production's TR shifts the
  PERCEIVED terminal-rate anchor `ibar` (held +100bp Q1–16, then decay at
  `lambda_ibar` = 0.985). The twin HAS NO ibar object (§1.-79's anchors are data-side;
  register §5.47 ruled the Fisher wiring out). The analogue: the POLICY RATE PATH
  itself is forced to +0.25 %/q for Q1–16 and to 0.25·0.985^(t−16) after (lambda READ
  from `dynare/aux/model_object.json`, never typed), via a residual path computed by
  fixed point (≤ 8 iterations, held-path tolerance 1e-6 %/q, the iteration trace
  printed). Forcing the path makes the rule's reaction legs inert along it — disclosed;
  production's realized `i_au` under its TR leg is ~1.0006 of the anchor (pf_e2_report),
  so the forced path reproduces production's realized rate to ~1e-3 while replacing its
  mechanism. TR-share numbers are therefore COMPARATORS, never walls.
* **E2 leg**: both together.
* Report per twin regime (R0, PF): peaks over Q1–40 for {GDP, CPI inflation, policy
  rate, 10y (×4 bridge visible), s_gap, consumption, business investment, u_gap} and
  TR share = 1 − |SR peak|/|E2 peak| (production's own decomposition proxy).
* Comparators (WARNINGS only): FR-BDF "TR leg ≈ half of peak GDP/inflation responses";
  production's per-regime TR shares (R0 GDP 0.57, R1 0.53, R2 0.44 — read from
  `pf_e2_report.txt` at run time, not typed).
* **Walls (pre-registered, correctness-shaped)**: in BOTH regimes — (W-E2a) GDP falls
  and CPI inflation falls in all three legs; (W-E2b) |E2 GDP peak| ≥ |SR GDP peak|
  (adding a persistent tightening cannot shrink the GDP response).
* **The regime-ranking flip is REPORTED, not walled**: production's signature is the
  10y under TR peaking @Q19 in R0 but @Q1 in R1/R2 (forward regimes front-load).
  Measured here as the front-loading share i10y(Q1)/peak|i10y| per regime. No wall,
  because the twin-R0 10y is a truncated perceived-AR sum — an object production's R0
  does not have — so the flip's R0 side is not form-comparable.

## E3 — forward guidance k-sweep (twin-PF; one backward control leg)

* +0.25 %/q `res_AU_I_GAP` dated quarter k ∈ {1, 4, 8, 12, 16}, announced at Q1
  (inherent in perfect foresight). Peaks over Q1–60 and impact (Q1) responses for
  {GDP, CPI inflation, consumption, business investment, 10y, s_gap}.
* **No-FG-puzzle wall (W-E3a)**: ratio_k = peak|GDP(k)|/peak|GDP(k=1)| and the same for
  CPI inflation; wall max_k ratio ≤ 1.5. (Production measured 1.060 / 1.021; the FG
  puzzle is the ratio GROWING in k. Monotone growth in k is reported as REFUTING the
  family claim even under the 1.5 wall.)
* **The anticipation control pair (W-E3b/c — the visible-failing construction)**: for
  the k = 8 dated shock, (b) twin-R0 backward simulation must show EXACTLY zero
  response over Q1–7 (a backward model cannot see a future residual; wall
  max|dev| ≤ 1e-12), while (c) twin-PF must show a NONZERO anticipation response
  (|consumption IRF| > 1e-6 % somewhere in Q1–7). The same construction fires on one
  side and not the other — that pair is the exhibit's negative control.
* Report whether the impact 10y response declines with k (production: 0.2755 → 0.1478).

## Correctness legs (both exhibits)

Every PF solve converged with relative residual < 1e-10; PESTAR fp converged; one
maxit-3 negative control on a PF solve (instance #4 of the class). If any fails, or the
E3 control pair does not split, token VOID.

## Verdict rule

* `PF E2/E3 (§6.3): ALL WALLS PASS` iff W-E2a, W-E2b, W-E3a, W-E3b, W-E3c all pass and
  correctness legs hold. Comparator misses (TR share outside FR-BDF's ~half, ranking
  differences vs production) are DISCLOSED, never walls.
* `... : WALLS MISS — MEASURED, ATTRIBUTED` if a wall misses but correctness holds.
* `... : VOID` on any correctness failure.
* Stop the session if `PF PHASE-2 PROBE: PASS` is not standing.
