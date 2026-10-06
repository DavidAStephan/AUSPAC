# PROBE P55-A — which increment of the nominal port broke the PF PHASE-2 **SEED** solve?

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 2013b0c3 (tree dirty with P55) | written: 2026-08-24 -->

**PRE-REGISTERED BEFORE THE PROBE RUNS.** `DECISION_RULE_P55.md` §3 **K1 fired**, and §3a already
pre-registered the ladder this probe executes. K1 says *stop, diagnose, preserve*: the killed pass
is preserved in `p55_killed/` and the code in `p55_code.patch` (verified — it reverses cleanly
against the live tree, i.e. it is exactly this tree's delta from HEAD). **No wall is touched and
nothing is pinned, lowered or licensed off it.**

## §1 WHAT THE KILL ACTUALLY IS — and it is NOT P54's

```
LIVE SEED (tolmode 'relative', §1.-95): dynatol.f = 7.972e-12, absolute residual Inf
      (ok = false, 1 iter), CORRECTNESS relres = Inf on eq#96{AU_PQ} @Q36 (wall 1e-10) : false
Iter: 1,  err. = 36.6624   ->  Maximum number of iterations is reached  ->  Failed to solve
```

⛔ **The MCE seed solve does not converge at all.** This is categorically different from P54, where
the seed solve *improved* (1.968e-15 → 6.601e-16) and only the terminal-condition fixed point
crossed the wall by 1.4×. Here the ramped cold solve of the 400-quarter MCE path diverges, on the
**price host itself** (`eq#96 {AU_PQ}`), and the terminal fixed point is never reached.

Everything else held, and that is what makes the failure specific:

| leg | verdict |
|---|---|
| PILOT GATE (73 walls, incl. WALL 6 + its negative control, BK determinacy) | **ALL PASS** |
| PARITY 2 (T1–T7, the §1.-104 LEVEL wall included) | **ALL WALLS PASS** (T7 −0.00386 → −0.00447, inside) |
| PARITY 3 · CUTOVER · STEP 5 · DESIGN II MINT · PAC HOST PROBE | **PASS** |
| PF PHASE-0 (the **non-MCE** perfect-foresight joint) | **PASS** |
| MCE transform | clean — 10 hosts, `AU_PQ` 7 backward expectation terms replaced, 141 endo (was 133) |
| PF PHASE-2 | ⛔ **FAIL at the seed** |

So: the backward model is determinate, the PF model solves, and only the **forward (m=1) variant**
diverges. The transform itself is not confused by the two new host legs — it reports the same
structure it always did.

## §2 THE HYPOTHESES

- **H1 — a SPEED.** One of the seven ported coefficients makes the forward nominal recursion
  non-contractive at a 400-quarter horizon. The prior suspect is the pair that changed most:
  `au_ecm_pac_pq` 0.0593 → 0.2577 (×4.34 on the D3 loop) and `au_w_pac_L1` −0.0005 → **0.4979**,
  which puts genuine wage-inflation persistence into a loop that previously had none.
- **H2 — a NEW HOST LEG or the REGRESSOR CORRECTION.** `au_pq_ygap_sr*AU_Y_GAP` is
  **contemporaneous**, and `au_pq_uck_sr*diff(AU_RKB_GAP)` adds an auxiliary the MCE seed must
  initialise. `−au_pq_ulc_sr*AU_PIBAR/100` changes the host's constant.
- **H3 — the MINT.** ⭑ Found during implementation and already recorded (`prices.m`/`wages.m`
  carry the note): in Dynare's PAC the h-vector **and** the growth-neutrality correction are
  functions of the host's own EC and lag coefficients. The re-mint at ported speeds moved the wage
  GN **0.2202 → 0.0547** (a 4× cut) and every pQ h by ≈ +21 %. If the divergence is the mint rather
  than a speed, the ladder will show it as *L0 failing too*.

## §3 THE LADDER — §3a's, unchanged, run in its pre-registered order

| rung | configuration | isolates |
|---|---|---|
| L0 | all seven speeds NATIVE, both new legs set to **0** | H3 / structure |
| L1 | L0 + `au_ecm_pac_pq` = 0.2577 | the D3 EC speed |
| L2 | L1 + `au_pq_pac_L1` = 0.3037 | the own-inflation lag |
| L3 | L2 + `au_pq_ulc_sr` = 0.3488 | the cost pass-through (coefficient AND the netting term, which shares the parameter) |
| L4 | L3 + `au_pq_ygap_sr`, `au_pq_uck_sr` at their ported values | the two NEW host legs |
| L5 | L4 + the four wage speeds (= P55) | the wage side |

**Stopping rule, stated before the run:** the ladder runs upward and **stops at the first rung that
FAILS**; that rung's increment is the culprit and the rungs above it are not run, because their
verdict is already determined. If **L0 fails**, no speed is implicated and the finding is H3 or the
structure — a different and more important measurement.

⚠⚠⚠ **BOTH SOURCES ARE EDITED AT EVERY RUNG** — `dd_twin/model/consumption_joint.mod` *and*
`dd_twin/simulation/estimation/<block>/parameter-values.inc`. `pf_phase0_probe:64` →
`build_joint_pf` aggregates the estimation folder; `pf_phase2_probe:87` → `build_joint_mce()`
**transforms `consumption_joint.mod`** and never reads that folder (P54's silent no-op, driver §3).
**A result identical in the 4th significant figure to the killed pass is a broken probe, never a
finding.**

## §4 DISCLOSURES — written now, not discovered later

- ⚠⚠ **The h-vectors and the GN corrections are NOT re-minted by this probe.** They stay at the
  P55 values, minted at the PORTED speeds, at every rung including L0. So no rung is a pure
  historical baseline, and **L0 is not the sealed record's 2.633e-11** — it is "native speeds on
  the P55 mint". That is a genuine confound and it is the reason H3 is on the board rather than
  assumed away: re-minting requires a full chain re-run per rung (≈9 min each), which a diagnostic
  ladder cannot afford. The confound is *informative* rather than fatal, because it is the same at
  every rung, so a rung-to-rung DIFFERENCE still attributes cleanly to that rung's increment.
- ⚠ At L0–L2 the `−au_pq_ulc_sr*AU_PIBAR/100` netting term is present but multiplied by the tiny
  NATIVE `au_pq_ulc_sr` = −0.0159, so it contributes ≈ +1e-6 fraction/q. Numerically those rungs
  are the pre-P55 equation to within that.
- ⚠ The probe **desyncs the block reports from the live set**, so Check V would read a value
  mismatch while it runs. Stated here. `dd_twin/` is restored to HEAD at the end of the session
  regardless of the outcome, and the guards are re-run to prove the restore.
- Hand-editing the GENERATED `consumption_joint.mod` is a **probe-only** action; it desyncs the
  file from the twin object's stamp for the duration.
- The probe overwrites the PF reports; the killed pass's copies are already in `p55_killed/`.
- ⛔ **No rung of this ladder is a shippable configuration** (`DECISION_RULE_P55.md` §3a, and
  R1 §3's refusal generalised). A half-port that passes because the other half was left native is
  neither model's block. Nothing is pinned, lowered or licensed off any rung.
- Production is untouched and not re-run.

## §5 NATIVE VALUES USED BY THE LADDER — read from this pass's own block reports

```
au_ecm_pac_pq  +0.0593464473      au_ecm_pac_w  +0.0662229054
au_pq_pac_L1   +0.1750119062      au_w_pac_L1   -0.0005102947
au_pq_ulc_sr   -0.0158558726      au_w_prod_sr  +0.2193280550
au_pq_ygap_sr   0 (leg off)       au_w_slack    -0.0022195593
au_pq_uck_sr    0 (leg off)
```

⚠ The prices natives are **this cycle's** re-fit, conditional on the demeaned ULC regressor and on
the two new legs being present — they are NOT the §1.-73 numbers (0.0491 / 0.3099 / −0.0228), and
the ladder is not claiming they are.

---

## ⚠ AMENDMENT, WRITTEN BEFORE THE RUNS IT GOVERNS — L0–L4 ALL PASS, so the wage side is the culprit

The ladder was run in its pre-registered order. Every rung's two gated legs — the LIVE SEED and the
terminal-condition fixed point — are reported below, read from each rung's own preserved
`pf_phase2_L*.txt`:

| rung | seed relres | terminal fixed point relres | verdict (wall 1e-10) |
|---|---|---|---|
| L0 native + both new legs off | 6.043e-14 | **4.242e-16** | PASS |
| L1 + `au_ecm_pac_pq` 0.2577 | (ok, 5 iter) | **4.779e-16** | PASS |
| L2 + `au_pq_pac_L1` 0.3037 | 1.124e-13 | **5.669e-16** | PASS |
| L3 + `au_pq_ulc_sr` 0.3488 (+ the netting term) | 1.052e-13 | **6.484e-16** | PASS |
| L4 + `au_pq_ygap_sr`, `au_pq_uck_sr` | 1.004e-13 | **4.425e-16** | PASS |
| L5 = P55 (adds the four WAGE speeds) | — | — | to be run as the control |

⭑ **The ladder is demonstrably LIVE, and that is checked rather than assumed** (P54's trap in
reverse): the five rungs return five DIFFERENT terminal fixed points, so the edits are reaching the
MCE object. ⭑ **The whole pQ port passes on its own** — including R1's named suspect
`au_ecm_pac_pq` 0.0593 → 0.2577, the 4.34× on the D3 loop, which R1 predicted would be the binding
one. **R1's mechanism is refuted by L1.**

⭑ **A side measurement, recorded because it explains why the declared mint confound turned out to
be inert for this diagnosis.** The MCE transform *replaces* the backward expectation terms with
`PE = (1-ec)*beta*PE(+1) + ec*(TARGET - TARGET(-1))`, so **PHASE-2 never reads an h-vector at all**
— only the EC speed. The h/GN mint therefore cannot confound a phase-2 verdict. It does confound
PHASE-0, which is the backward model: L0 returned `PF PHASE-0 PROBE: FAIL` on LEG 1, and the cause
was even smaller than that — LEG 1 is a **textual** file-identity check and my rung script wrote
`au_w_prod_sr = 0.2193280550` where `build_joint_pf` writes `0.219328055`. One trailing zero.
Corrected before L1, and phase-0 has read PASS at every rung since. **Neither fact licenses
anything; both are recorded so the ladder is readable.**

### The two runs this amendment pre-registers

1. **L5, the REPRODUCTION CONTROL.** L5's nine values are bit-identical to what the chain left, so
   L5 must reproduce the kill. **If L5 PASSES, the ladder is void** and the killed pass's failure
   was something the rung script does not control — report that, and do not interpret the rungs.
2. **The WAGE BISECTION, run only if L5 fails.** Four sub-rungs, each = **L4 + exactly one** wage
   speed, run in descending order of how much the port moves the number:

   | rung | change from L4 | prior |
   |---|---|---|
   | W1 | `au_w_pac_L1` −0.00051 → **+0.4979** | the largest structural change in the whole port: wage-inflation persistence goes from *none* to a half. Named suspect. |
   | W2 | `au_ecm_pac_w` 0.06622 → **0.0550** | slows the wage EC, so the forward recursion `(1-ec)β` goes 0.9151 → 0.9261, i.e. MORE persistent |
   | W3 | `au_w_prod_sr` 0.21933 → **0.5021** | the short-run productivity leg |
   | W4 | `au_w_slack` −0.0022196 → **−0.0018341** | smallest; a 17 % cut |

   **Stopping rule:** run W1 first. If W1 FAILS, it is the culprit and W2–W4 are not run. If W1
   PASSES, continue W2 → W3 → W4 and stop at the first failure. If **all four pass singly**, the
   cause is an INTERACTION among them and the finding is stated as such — not attributed to any one.

⛔ **Unchanged from §4: no rung and no sub-rung is a shippable configuration**, and nothing is
pinned, lowered or licensed off any of them. R1 §3's refusal of the passing half-port generalises
to every row of both tables above.

---

## ⚠ SECOND AMENDMENT, WRITTEN BEFORE THE RUNS IT GOVERNS — the culprit is ONE coefficient

| run | configuration | seed relres | verdict |
|---|---|---|---|
| **L5 CONTROL** | = P55, nine values bit-identical to what the chain left | **Inf** on `eq#96{AU_PQ}` @Q36, 1 iter | ⛔ FAIL — **the kill reproduces exactly**, so the ladder is valid |
| **W1** | L4 + `au_w_pac_L1` −0.00051 → **+0.4979**, nothing else | **Inf** on `eq#96{AU_PQ}` @Q13, 1 iter | ⛔ **FAIL** |

⭑⭑⭑ **`au_w_pac_L1` = `lambda_w` = 0.4979 IS THE WHOLE KILL.** The entire pQ port — the 4.34× EC
speed R1 named as the suspect, the own-inflation lag, the cost pass-through with its anchor
netting, and both new host legs — passes on its own at L4 (4.425e-16, five orders inside the wall).
Adding production's wage-inflation persistence, and nothing else, diverges the forward solve.
Per the first amendment's stopping rule, **W2–W4 are NOT run.**

### The mechanism this second amendment tests — and it is a HALF-PORT hypothesis, not a numerics one

Production's wage equation (`au_pac.mod:2705`) does not contain `lambda_w` alone. It contains a
**convex combination**:

```
pi_w = lambda_w*pi_w(-1) + (1 - lambda_w - gamma_w)*pibar_au + ... ,   gamma_w = 0
     = 0.4979*pi_w(-1)   + 0.5021*pibar_au   + ...
```

The lag coefficient and the anchor term are **two halves of one object**: the equation mean-reverts
to `pibar_au` precisely because the weights sum to one. `DECISION_RULE_P55.md` §1.4 item 6 ruled the
anchor term *"an ENCODING difference, NOT a missing leg — the dd form carries the anchor through the
target's drift and the minted growth-neutrality correction; adding one would double-count"* and
ported `lambda_w` without it. **W1 is the measurement that puts that ruling in question**: at the
native `au_w_pac_L1` ≈ 0 there was no `(1 − lambda_w)` complement to supply, so the question never
arose; at 0.4979 there is half an equation's worth of it, on a nominal process the twin's own D3
debt says has a unit root in levels.

⚠ **This is a HYPOTHESIS about the mechanism. The probe below does NOT test it** — testing it needs
an extra term in the wage host, i.e. a new PORT with its own pre-registered rule, and K1 says stop.
What the probe below tests is the weaker, purely-parametric question that a rule can be written
against:

### W1b / W1c — IS THERE A CEILING, and where?

`au_w_pac_L1` is set to **0.25** (W1b), everything else exactly as W1. If W1b PASSES, the
forward solve loses contraction somewhere in (0.25, 0.4979) and the finding is a **ceiling**, the
§1.-99 class ("a kind-ll component's perceived persistence has a CEILING — 0.9775 ok, 0.9863 not;
predict the wall from rho, never from w"). If W1b FAILS, one further rung **W1c at 0.10** is run and
the ceiling is bracketed lower. **At most two runs; no third.**

⛔ **A ceiling is a MEASUREMENT, never a licence.** Nothing here permits shipping a reduced
`au_w_pac_L1`: a wage-inflation persistence chosen to clear a solver wall is neither production's
0.4979 nor the twin's native −0.0005, it is a third number nobody estimated — R1 §3's refusal,
verbatim. The ceiling exists to let the successor rule PREDICT, and to tell the principal how much
of the gap the missing anchor has to close.
