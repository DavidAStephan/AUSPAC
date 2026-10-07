# DECISION RULE — PF half of §6.5: zero-path, jumper reversion, permanent-shock parking

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 20b4c6e6 (WORKING TREE DIRTY — §1.-85/§1.-86 uncommitted) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-21 -->

**Pre-registered BEFORE the run and not edited after.** Stage 1(c) of the roadmap:
the §1.-66 production PF gate constructions (`dynare/pf/pf_gates.m` R4/G4) ported to
the twin. T400-vs-T600 does NOT port — LEG C at T = 200/400 already IS that wall
(§1.-85); duplicating it here is explicitly out of scope per the brief. Executed by the
new `auspac/gates/pf_gates_auspac.m` (CWD = `auspac/model/`, judged by its token).
R6: these gates assert the PF MACHINERY, never the model against a PF path; nothing
here is conformance evidence for production. §1.-85 configuration; PESTAR derived once
at 2T = 400, held fixed; trend-OFF baseline; T = 200.

## W1 — zero-path / guess-independence (production R4's analogue on a model with NO steady state)

Production's R4 asserts the zero-shock PF solve returns the steady state. The twin has
no steady state (§1.-72), so the portable content is: the no-shock solve is
GUESS-INDEPENDENT and at the solver's floor. Two solves of the identical no-shock
configuration (termPE = PESTAR), differing ONLY in guess — COLD (the default
launch-level guess) vs WARM (chained: T = 100 solve grown to 200) — must agree:

* W1 wall: max over endogenous of max|X_cold − X_warm| / max(1, max|X_warm|) over
  Q1–100 ≤ 1e-8. (pf_blip CONTROL G measured 3.6e-13 pp on the same construction at
  rung level; 1e-8 is stated headroom, not tuning.)
* Both solves: relative residual < 1e-10.

## W2 — jumper reversion under the TRANSITORY monetary shock

The twin's jumpers are the 10 `PE_MCE_*` states. Shocked (+0.25 %/q `res_AU_I_GAP`
at Q1) vs no-shock at T = 200:

* W2 wall: for every PE state with peak |dev| ≥ 1e-8 (dust floor), the mean |dev| over
  Q186–190 ≤ 1e-2 × its own peak |dev| (production walls jumpers @Q395 of T = 400;
  Q186–190 of T = 200 is the same late-window construction, kept off the terminal
  columns). Consumption IRF reversion reported alongside.

## W3 — permanent-shock I(1) parking (+10% commodity price, tot_parking's own shock)

`res_AU_PCOM` + log(1.10) at Q1 (the pin convention, READ — same construction as
parity 2), shocked vs no-shock at T = 200:

* W3a permanent: |d(AU_PCOM_L)(Q190) − shock| ≤ 1e-9 (T1's own wall).
* W3b parks FLAT: |d(AU_PCOM_L)(Q190) − d(AU_PCOM_L)(Q100)| ≤ 1e-9 (production G4's
  pcom_bar park leg, 1e-8 there; the twin's RW is exact, so 1e-9).
* W3c parks NONZERO: |d(AU_PCOM_L)(Q190)| ≥ 0.5 × shock (production G4's third leg).
* W3d the mining long-run elasticity d(log AU_IB_M)(Q190)/shock vs the imposed
  theta_ibm: REPORTED, not walled — the mining EC is slow (parity 2 needed Q346 for
  5.4e-08 agreement; at Q190 the transition is incomplete by construction).
* W3e PE jumpers revert under the permanent shock too (trend-OFF the parked level
  implies ΔTARGET returns to baseline drift): wall mean |dev| Q186–190 ≤ 5e-2 × peak
  for every PE state whose host ec ≥ 0.05 (ec READ from the compiled params via the
  transform's own ec names); hosts with ec < 0.05 (the ~141-quarter-sum family, e.g.
  AU_G's 0.0284) are REPORTED with their ec, not walled — the §1.-84(6) horizon
  arithmetic, disclosed rather than re-litigated.

## Negative controls (pre-registered; every wall must be seen firing somewhere)

* NC1: the PERMANENT shock's AU_PCOM_L leg evaluated under W2's reversion criterion
  must FAIL it (a permanent level shift does not revert) — printed, must fire.
* NC2: the TRANSITORY monetary shock's AU_PCOM_L response evaluated under W3c's
  parks-nonzero criterion must FAIL it (no commodity impulse) — printed, must fire.
* NC3 (solver, instance #5 of the class): the permanent-shock solve COLD with
  maxit = 3 must fail the relative-residual wall.

## Correctness legs

Every counted solve: converged, relative residual < 1e-10; PESTAR fp converged.

## Verdict rule

* `PF GATES (twin, §6.5 PF half): ALL WALLS PASS` iff W1, W2, W3a–c, W3e pass, all
  three negative controls fire, and correctness legs hold.
* `... : WALLS MISS — MEASURED, ATTRIBUTED` if a wall misses with correctness intact.
* `... : VOID` on a correctness failure or a control that does not fire.
* Stop the session if `PF PHASE-2 PROBE: PASS` is not standing.
