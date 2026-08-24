# FINDINGS P55 — the NOMINAL BLOCK (pQ + wages): ⛔ KILLED AT K1, and the kill isolates **ONE COEFFICIENT**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1 (baseline, restored): fd1ba3158293ea70de260c09a5f3b1e51848f4df | repo-head: 2013b0c3 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-24 -->

Rule: `DECISION_RULE_P55.md` (pre-registered, **not edited after the run**). Probe: `PROBE_P55A.md`
(pre-registered, with two amendments each written **before** the runs it governs). Evidence:
`p55_killed/` (the chain's eleven reports, both PF reports, every ladder rung's `pf_phase2_L*.txt`,
all nine ladder logs, the live parameter files, and `ladder_rung.py`) and `p55_code.patch`.

**`dd_twin/` is RESTORED to HEAD `2013b0c3`** — `git hash-object dd_twin/model/consumption_joint.mod`
= `fd1ba315…` = the twin object's `stamp.mod_sha1`; Checks W/V/T/X/U/Y **PASS**, Check Z **FAIL at
its pinned 14**, byte-for-byte the state at session start. `p55_code.patch` **applies forward** onto
the restored tree (verified). Production untouched and not re-run. **Nothing committed.**

---

## §1 THE HEADLINE

The port was derived from the compiled model, landed exactly (`PORT LANDED : true` in both blocks),
and **kept every wall in the chain** — PILOT GATE `ALL PASS` (73 walls, WALL 6 and its negative
control included, BK determinate), PARITY 2 `ALL WALLS PASS` (the §1.-104 LEVEL wall T7 inside),
PARITY 3 `WALLS PASS`, CUTOVER `ALL WALLS PASS`, PF PHASE-0 `PASS`, DESIGN II MINT / STEP 5 /
PAC HOST PROBE all as expected. Then **K1 fired on one leg**:

```
PF PHASE-2  LIVE SEED: dynatol.f 7.972e-12, absolute residual Inf (ok = false, 1 iter),
            CORRECTNESS relres = Inf on eq#96{AU_PQ} @Q36  (wall 1e-10) : false
            Iter: 1, err. = 36.6624 -> max iterations reached -> Failed to solve
```

⛔ **The forward (m=1 MCE) seed solve does not converge at all** — categorically worse than P54,
where the seed *improved* and only the terminal fixed point crossed the wall by 1.4×.

⭑⭑⭑ **And the pre-registered ladder isolates it to ONE COEFFICIENT: `au_w_pac_L1` = production's
`lambda_w` = 0.4979.** Everything else in the port — including R1's named suspect — passes.

### Scored against the rule's own predictions

| | prediction | outcome |
|---|---|---|
| **P55-A** (`pQ` 4 → 0–2) | the four pQ legs' phase and magnitude both close | **UNSCORED** — the equivalence battery is downstream of the PF battery and was never reached. ⭑ But the *mechanism* was measured on PARITY 1: the monetary inflation peak moved **−0.042693 %/q @Q28 → −0.097796 %/q @Q18** against certified −0.0748 @Q5, i.e. magnitude **57.1 % → 130.7 %** of certified and the phase 23 quarters earlier. Both misses moved the predicted way at once. |
| **P55-B** (`wages` 5 → 5 ± 2) | unscored, same reason | recorded as unscored |
| **P55-C** (PF PHASE-2 PASS; no direction predicted for the number) | ⛔ **FAIL** — and the rule's own hedge was right not to predict a direction. See §2. |
| **P55-D** (WALL 6 verdict IDENTICAL) | ✅ **verdict correct, mechanism WRONG.** Every WALL 6 row still reads `true` and the negative control still fires. But the rule said the h's would be *unchanged* because the companion's perceived laws are estimated from data; in fact every pQ contribution rose ≈ 5–22× and the dd reference 5.18× (2.721e-05 → 1.410e-04). The reason is §3's finding: **h is a function of the host's own EC speed.** §1.-98's marginal `a_pQ_u` row moved 1.268e-03 → **2.093e-03**, i.e. further *above* the 1e-3 wall. |
| **P55-E** (tokens) | every named token retained except the tenth | ⛔ nine retained; **PF PHASE-2 FAILED**. `PRICES BLOCK: PORTED` and `WAGES BLOCK: PORTED` landed as predicted. |
| **P55-F** (dims 132→133 endo, 50→51 aux, 48 exo, 265→267 param) | ✅ **133 endo confirmed** (`pf_phase2_report.txt`: "141 endogenous (was 133)"). The MCE transform read the block unchanged — `AU_PQ`, 7 backward expectation terms replaced. |
| **P55-G** (real-wage root falls, stays inside) | ✅ `1 − (0.055 + 0.2577)` = **0.687300** (was 0.884689) |
| **P55-H** (PARITY 2 T7 stays inside) | ✅ T7 −0.00386 → **−0.00447**, inside; PARITY 2 `ALL WALLS PASS` |

Side results, measured and not predicted: PARITY 1's monetary consumption peak −0.985902 @Q18 →
**−0.995615 @Q13**, and **`reverts by Q60` flipped `false` → `true`** (|Q60| 3.01e-01 → 5.28e-02).
WALL P5q flipped `true` → `false` (business-investment peak Q11 → Q10 against certified Q11) —
inside PARITY 1's unchanged `TIER 2 PHASE MISS` token, reported not hidden.

---

## §2 ⭑⭑⭑ WHAT THE KILL MEASURES — the ladder, and it refutes R1's mechanism

`DECISION_RULE_P55.md` §3a pre-registered the ladder; `PROBE_P55A.md` ran it. Both gated legs of
`pf_phase2_probe` at every rung, each read from that rung's own preserved report:

| rung | increment | seed relres | terminal fixed point | verdict (wall 1e-10) |
|---|---|---|---|---|
| L0 | native speeds, both new legs 0 | 6.043e-14 | **4.242e-16** | PASS |
| L1 | + `au_ecm_pac_pq` 0.0593 → **0.2577** | ok, 5 iter | **4.779e-16** | PASS |
| L2 | + `au_pq_pac_L1` 0.1750 → **0.3037** | 1.124e-13 | **5.669e-16** | PASS |
| L3 | + `au_pq_ulc_sr` −0.0159 → **0.3488** and the `−AU_PIBAR/100` netting | 1.052e-13 | **6.484e-16** | PASS |
| L4 | + `au_pq_ygap_sr`, `au_pq_uck_sr` | 1.004e-13 | **4.425e-16** | PASS |
| **L5 = P55** | + the four WAGE speeds | **Inf** @Q36, 1 iter | not reached | ⛔ **FAIL — reproduces the kill exactly** |
| **W1** | L4 + `au_w_pac_L1` −0.00051 → **+0.4979**, nothing else | **Inf** @Q13, 1 iter | not reached | ⛔ **FAIL** |

⭑ **The ladder is demonstrably live** — five rungs, five different terminal fixed points, and the
L5 control reproduces the killed pass bit-for-bit (`dynatol.f 7.972e-12`, `Inf`, 1 iter, `eq#96`
@Q36). P54's "a bit-identical result is a broken probe" trap is checked, not assumed.

⛔ **R1's MECHANISM IS REFUTED BY L1.** `REORDER_RULE_R1.md` §3 named `au_ecm_pac_pq`
0.0491 → 0.2577 — the 5.2× faster correction on the D3 near-unit-root loop — as the thing to expect
trouble from, and warned that "the PF walls will be the binding ones again". The PF walls *were*
binding. But the EC speed is not what binds: it passes alone at 4.779e-16, five orders inside, and
so does the whole rest of the price port. **R1's re-order was still right for the reason it gave**
(the rule and the block it reads are one object); its prediction about *which* price coefficient
would bite was wrong, and that is worth recording because the same instinct will recur.

### §2a THE CEILING — measured, monotone, and it is the §1.-99 class

Two further pre-registered rungs bracket it. `au_w_pac_L1` alone, everything else at L4:

| `au_w_pac_L1` | seed | terminal fixed point | verdict |
|---|---|---|---|
| −0.00051 (native, L4) | ok | **4.425e-16** | PASS |
| **+0.10** (W1c) | ok, 5 iter, 1.501e-13 | **4.403e-16** | PASS |
| **+0.25** (W1b) | ok, 6 iter, 4.467e-16 | **1.649e-09** | ⛔ FAIL — 16× over |
| **+0.4979** (W1 = production's `lambda_w`) | **Inf**, 1 iter | never reached | ⛔ FAIL |

**The failure is graded and it degrades through the TERMINAL CONDITION first.** At 0.25 the seed
solves cleanly and only the terminal fixed point misses; by 0.4979 the seed itself gives way. The
ceiling on the twin's wage-inflation persistence lies in **(0.10, 0.25]** — production's 0.4979 is
roughly twice the far side of it.

⭑⭑⭑ **This makes P54 and P55 the SAME failure surface, and that is the pass's synthesis.** Both
kills come through the terminal-condition fixed point — a long-run object — and both are the twin's
nominal loop with no anchor in it:

| | what was ported | terminal fixed point | over the wall |
|---|---|---|---|
| sealed baseline | nothing | 2.633e-11 | — |
| P54 | the policy rule's sub-unit long-run inflation response | 1.384e-10 | 1.4× |
| P55 W1b | `lambda_w` at 0.25 | 1.649e-09 | 16× |
| P55 W1 / L5 | `lambda_w` at 0.4979 | seed diverges | ∞ |

## §3 ⛔ THE MECHANISM — a HALF-PORT, and the rule's own S-3 item #6 is what it falsifies

Production's wage equation (`au_pac.mod:2705`) does **not** contain `lambda_w` on its own. It
contains a **convex combination**, with `gamma_w` = 0:

```
pi_w = lambda_w*pi_w(-1) + (1 - lambda_w - gamma_w)*pibar_au + ...
     = 0.4979*pi_w(-1)   + 0.5021*pibar_au   + ...
```

The lag coefficient and the anchor term are **two halves of one object**: the equation mean-reverts
to `pibar_au` *precisely because* the weights sum to one. `DECISION_RULE_P55.md` §1.4 item 6 ruled
the anchor an **"ENCODING difference, NOT a missing leg"** — the dd form carries the anchor through
the target's drift and the minted growth-neutrality correction, so adding a host term would
double-count — and ported `lambda_w` without it.

**That ruling is what the measurement puts in question.** At the native `au_w_pac_L1` ≈ 0 there was
no `(1 − lambda_w)` complement to supply and the question could not arise; at 0.4979 there is half
an equation's worth of it, sitting on a nominal process the twin's own **D3 debt** says has a unit
root in levels. Porting the persistence without the anchor that tames it is the **§1.-77 half-port
class**, met on the wage side — and it is P54's lesson restated on a different pair. P54: *the
policy rule and the price block it reads are one object.* P55: **a persistence coefficient and the
anchor it is the complement of are one object.**

⚠ **Stated as [inferred], with the honest limit.** The ladder MEASURES that `au_w_pac_L1` = 0.4979
is the whole kill and that the ceiling is in (0.10, 0.25]. It does **not** measure the anchor story:
testing that needs an extra term in the wage host, which is a **new port with its own rule**, and
K1 says stop. It is written here as the hypothesis the successor rule should test first, not as a
result.

## §4 ⭑⭑ A DEFECT IN THE FIRST IMPLEMENTATION, FOUND AND FIXED BEFORE ANY VERDICT — the PAC MINT

The first chain pass was **discarded as an implementation error, not scored as a measurement**
(`p55_killed/p55_pilot_pass0_discarded.log`). It ported the host speeds *after* `pac.estimate.nls`
and did not re-mint.

⭑⭑⭑ **In Dynare's PAC the h-vector AND the growth-neutrality correction are functions of the
HOST's own error-correction and lag coefficients** — that is exactly why the host is fitted by NLS
and not OLS: `pac.estimate.nls` re-mints h at every parameter draw. So the h's left on disk after
it belong to the **native** fit. Overwriting the speeds without calling `pac.update.expectation`
again ships an expectation term derived from coefficients the equation no longer has.

**Nothing in the battery would have caught it.** Measured: the native re-fit alone moved the six pQ
h's and the GN by ≈ +21 %, and the wage GN by **4×** (0.2202 → **0.0547**). `blocks/consumption.m`
has always had the right order (port, then mint) — it simply has no NLS stage, so the ordering was
never visible. The fix is one line per block and is in `p55_code.patch`.

⭑ **The same fact made the probe's declared confound inert, and that is a lucky accident worth
recording.** `PROBE_P55A.md` §4 disclosed that the ladder does not re-mint, so no rung is a pure
baseline. But **PHASE-2 never reads an h-vector at all** — the MCE transform *replaces* the
backward expectation terms with `PE = (1-ec)*beta*PE(+1) + ec*(TARGET − TARGET(-1))`, which depends
on the EC speed and nothing else. The mint can only confound PHASE-0, the backward model. It duly
did: L0 read `PF PHASE-0 PROBE: FAIL`.

## §5 THE SMALLER FINDINGS

- ⚠ **L0's phase-0 failure was ONE TRAILING ZERO.** Phase-0 LEG 1 is a **textual** file-identity
  check between `consumption_joint.mod` and `consumption_joint_pf.mod`; my rung script wrote
  `au_w_prod_sr = 0.2193280550` (copied from a `%.10f` report field) where `build_joint_pf` writes
  `0.219328055`. Numerically identical, textually not. Corrected before L1; phase-0 PASS at every
  rung since. **A probe that hand-writes into a generated file inherits that file's formatting
  contract.**
- ⚠⚠ **A report read immediately after a run can be a COMPLETE-LOOKING PARTIAL copy.** Driver §3
  records the *stale-but-complete* case; this pass met the other one. L3's report read 62 lines with
  the token absent and looked like an abort — it was mid-write, and settled at 222 lines with
  `PF PHASE-2 PROBE: PASS`. Met again at L4 (66 lines). **Check that the line count has settled, not
  only that the file exists.**
- ⚠⚠ **`pgrep -f <script>` deadlocks when more than one wait-loop is alive**, because each loop's
  own shell carries the pattern in its command line. Two ladder rungs were lost to it before the
  predicate was changed to `pgrep -x MATLAB`. Recorded because this driver *instructs*
  `until ! pgrep -f <runner>` (§2 step 4) and that instruction is only safe with one loop at a time.
- ⚠ **`blocks/wages.m:48` reads `au_ecm_pac_pq` by PARSING `prices_block_report.txt`**
  (`pval_block`, first `name = [-+]number` match) — the `financial.m:41` trap, **second instance**,
  found by this rule. The P55 report keeps the PORTED value as the first `=`-form occurrence and
  prints the native comparator without an `=`. Check `pval_block` callers before re-laying out any
  block report.
- ⭑ **The `kappa_w` map is corroborated.** `au_w_slack` derived from production as
  `−kappa_w · pv_coef(b_u_gap) · 1e-4` = **−0.00183405663053253** lands at **0.826×** the free NLS
  estimate (−0.0022195593) — same sign, same order. `wages.mod`'s standing claim that *"289.8781 is
  not a number the twin may borrow"* was right about the raw number and wrong about the map.
- The `monetary_irf.m:460` stale `b2_c = −0.0137` bullet (live **0**, `au_pac.mod:3925`) and the
  Taylor "free estimates land on production's" bullet **were** corrected in-cycle, together with
  `blocks/consumption.m`'s self-erasing native archive. All three are in `p55_code.patch` and are
  **RE-QUEUED**, because the tree was restored — the third time for the first two.

## §6 WHAT THIS LEAVES FOR THE SUCCESSOR RULE (P56)

Row 1 has failed **once**, on its own object; K5's S-4 needs a second failure with a different
approach, so this is **not** S-4. The measurement points at one decision, and it is a real one:

1. ⭑ **Port `(1 − lambda_w)·AU_PIBAR/100` into the wage host together with `lambda_w`**, and test
   §3's hypothesis directly. If the anchor is what tames the persistence, the pair should pass where
   `lambda_w` alone does not. ⚠ This requires re-examining §1.4 item 6's double-counting argument
   against the *minted* GN correction, which is now known to move with the host's own coefficients —
   so "the GN already supplies it" is a claim that must be **measured**, not asserted.
2. **The pQ half is DONE and should not be re-litigated.** L4 measures the entire price port —
   speeds, both cost legs, both new host legs and the ULC netting — passing at 4.425e-16, five
   orders inside the wall, with every chain wall green and PARITY 1's inflation leg moving the
   predicted way on both phase and magnitude. Splitting row 1 so pQ lands first is a legitimate
   option for the principal; ⚠ it would ship a *partial* row, which the driver has not done before.
3. ⛔ **The passing configurations are REFUSED in advance**, exactly as R1 §3 refused P54's probe A2:
   `au_w_pac_L1` at 0.10 or 0.25 clears (or nearly clears) the wall and is **not shippable** — it is
   neither production's 0.4979 nor the twin's native −0.0005, but a third number nobody estimated,
   chosen to clear a solver tolerance. Nothing here licenses it.
4. **The re-mint fix is not optional and is not this row's** — it is a correctness fix to
   `blocks/prices.m` and `blocks/wages.m` that any future port of a PAC host needs. It is in
   `p55_code.patch`.

## §7 WHAT WAS NOT DONE, AND WHY

No wall was widened, lowered or re-read; no band moved; no sign licensed; no pin, ledger row or
verdict touched. Nothing was pinned, lowered or licensed off a killed run. The seal cycle was
**not** entered and the frozen record was **not** unsealed — the PF battery is upstream of it. The
equivalence battery was **not reached**, so P55-A and P55-B are unscored and K3's accounting
definition again stands unused. `equivalence_ledger.txt` is untouched: the driver's §5 open ask on
C-3 (`UP-policy`, `UP-policy-pibar`) is the principal's and is **still open**. Production was not
edited and not re-run. Nothing was committed.
