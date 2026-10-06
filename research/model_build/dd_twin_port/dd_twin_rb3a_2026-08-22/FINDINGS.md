# FINDINGS — R-B3(a), the financial/FX MCE extension: **KILLED AT K6 (LEG C 1.510e-03 > 1e-3) — option (b) is the PERMANENT stance**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 7ea7f757 (WORKING TREE DIRTY) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

Register §1.-101. Rule pre-registered in `DECISION_RULE.md` (this folder) before any change and
not edited after. Pre-change battery archived in `before/`. Production untouched; R6 holds;
nothing committed by the delegate. The generator extension is KEPT IN CODE with its default OFF
(`build_joint_mce.m` `FIN_DEFAULT = false`), because the measurement is reproducible only while
the code exists — `probes/rb3a_probe.m` and `probes/rb3a_termcond_probe.m` re-run it on demand.

**Session verdict: the extension is feasible in the harness (compile, map, seed, PESTAR fixed
point, LEG B all green — the §1.-99 failure mode did NOT recur), the economics came out exactly
as pre-registered (the 10y anticipates dated shocks, declines in k, and its impact moves from
+0.5149 toward the certified +0.2753), and it dies on the one wall the rule named as the
load-bearing one: horizon insensitivity. The kill is attributed, by a report-only probe, to the
no-shock baseline's DRIFTING POLICY GAP meeting a constant terminal continuation — the unpaid
D1/D3 substrate, not the EH object and not the contemporaneous jumper in the FX loop. Per the
§1.-89 ruling this is the pre-committed exit and stage 3 closes on it.**

---

## §1 — What was built (one equation; `build_joint_mce.m` section 2b)

```
AU_I10Y_GAP = (1/40)*(AU_I_GAP + AU_I_GAP(+1) + … + AU_I_GAP(+39)) + res_AU_I10Y      (Form A)
```

replacing the perceived-law `au_i10y_i0*AU_I_GAP + au_i10y_i1*AU_I_GAP(-1)` in the MCE variant
only. H = 40 READ from `financial_block_report.txt`. `AU_S_GAP` and `AU_RKB_GAP` untouched — they
read the 10y contemporaneously and became forward-looking through it. Both objects are
percent/quarter; no bridge. Form B (the recursion) was never reached: it was the fallback for a
K1/K2 failure only, by the rule.

Harness additions, both kept: `pf_solve_twin` now sets the terminal column of every
`AUX_ENDO_LEAD_*` auxiliary from the led variable (the policy-rate gap held flat beyond T+1 — the
pre-registered terminal condition; a no-op on a model without lead auxiliaries), and
`pf_phase2_probe` prints `orig_maximum_endo_lead` + the lead-auxiliary count beside LEG A's
`maximum_lead == 1`, which is no longer sufficient on its own.

## §2 — The ladder (`probes/rb3a_probe_report.txt`)

| rung | result |
|---|---|
| **K0** generator inert when OFF | `consumption_joint_mce.mod` **byte-identical** to `before/model/`; ON differs in **exactly one line**; perceived weights absent from it |
| **K1** compile | `maximum_lead` = 1 (preprocessed), `orig_maximum_endo_lead` = **39**, **38** `AUX_ENDO_LEAD` auxiliaries, `maximum_lag` unchanged, 175 endogenous — **P-H1 confirmed to the count** |
| **K2** the map | ⚠ **letter FAILS**: dropped 42 (before 41), MCE-only 88 (predicted 87). See §3 — a Dynare renumbering, same 47 auxiliaries reconstructed |
| **K3** seed, ramped 2T = 400 | relres **6.978e-16** (wall 1e-10), 7 iterations on the final rung |
| **K4** PESTAR fixed point, EARLY | **17 iterations (before 17)**, modulus ~0.58 (before ~0.58), relres **9.692e-16** (before 6.621e-16) — **P-H2 confirmed**; the §1.-99 mechanism did not recur |
| **K5** LEG B + control | no-shock 7.114e-16 / shocked 7.578e-16, 6 / 6 iterations (before 7 / 4); cold maxit-3 control fires (Inf) — **P-H3 confirmed** |
| **K6** LEG C | ⛔ **1.510e-03 against the UNWIDENED 1e-3** (before 1.177e-04), worst at Q100, profile growing smoothly from Q10 — **P-H4 REFUTED** (it predicted a rise that stayed under the wall) |

**The object the probe was about, measured at K6's configuration** (+100bp dated at k,
announced Q1, T = 200):

| impact (Q1) | k=1 | k=4 | k=8 | k=12 | k=16 |
|---|---|---|---|---|---|
| `i_10y` pp ann | **+0.4020** | +0.3769 | +0.3482 | +0.3207 | +0.2915 |
| `s_gap` % | −0.0342 | −0.0320 | −0.0296 | −0.0273 | −0.0248 |
| before (perceived AR) | +0.5149 / −0.0438 | **0 / 0** | 0 / 0 | 0 / 0 | 0 / 0 |
| production R1 10y | 0.2755 | … | … | … | 0.1478 |

**P-E1 confirmed** (0.5149 → 0.4020 toward 0.2753), **P-E2 confirmed** (nonzero for every k > 1
and monotone declining), the §11.1 property holds (10y rises, impact and peak), `fx_ok` holds on
the k = 1 path. **The economics did exactly what the design said it would. That is not what the
ruling gated on.**

## §3 — K2's letter failed on a renumbering, and it is recorded rather than re-scored

The rule predicted the MCE-only set grows by exactly the 38 lead auxiliaries and the dropped set
is unchanged. Measured: **+39 / +1**. The extra pair is ONE object under two names:
`diff(log(AU_YER))` is `AUX_DIFF_461` in the backward model and `AUX_DIFF_544` in the extended
MCE model — Dynare numbers auxiliaries by expression index and 39 lead terms were inserted ahead
of it. `pf_map_twin` was built at §1.-81 for precisely this (it reconstructs auxiliaries from the
model's own definitions, never by name) and reconstructed the same **47** it did before. So the
content the criterion was written to protect (no variable entering a solve without an initial
condition) holds, and the COUNT criterion was the wrong instrument — the §1.-81 lesson, met
again while writing a rule about it. **Not restated to pass**: by the ladder's header this was
the first failure, and the probe's token says `KILL at K2`. K3–K6 were run past it **only to
report**, as the probe's own comment says, and it is K6 that carries the verdict a reader should
weigh: K2 is a harness-naming finding, K6 is a wall.

## §4 — ⛔ The K6 kill, attributed (`probes/rb3a_termcond_report.txt`, REPORT-ONLY)

One question: is the 13× rise in horizon dependence the **terminal continuation** (a harness
object) or the **economics**? Two conditions, everything else identical, PESTAR re-derived per
condition:

| terminal continuation of `i_gap` beyond T+1 | LEG C (consumption) | 10y-IRF read | no-shock 10y wedge at Q200, T-solve − 2T-solve |
|---|---|---|---|
| **flat** (pre-registered) | **1.510e-03** | 1.834e-04 | **+0.811 %/q** |
| AR at the rule's own ρ = 0.9616 | **4.090e-03** (worse) | 4.978e-04 | −0.153 %/q |

The number that explains both rows is the one in brackets in the report: **the policy-rate gap at
T+1 on the no-shock baseline is +2.0 %/q and still rising.** It is not a stationary object on the
trend-ON projection — the §1.-83 chain (Y_GAP drift → Okun → Phillips → Taylor) damped at §1.-84
but not closed, because the NAIRU is not structural (D1) and the price level keeps its unit root
(D3). A 10y that reads the model-consistent path therefore reads a path whose tail is *wherever
the baseline has drifted to by T*, and ANY constant continuation of it — flat, or decaying as the
agents' perceived law says — is wrong by a level wedge that the PE sums carry back into the
reported window at `((1−ec)β)^(T−q)`: at AU_G's modulus 0.9522 that is 0.8 % of itself 100
quarters earlier, and the 10y wedge is 0.81 %/q. The profile growing smoothly from Q10 in both
rows is the forward-sum-truncation signature §1.-81 identified; the sign flip of the wedge
between the two conditions shows it is the continuation, not the solver.

⚠ **So the kill is NOT the object production's own line warned about.** `au_pac.mod:2833`'s
"91 % of the determinacy-ray margin" is a stochastic/BK property; the stacked Newton has no ray to
consume and converged in 6 iterations with the jumper inside the FX loop (K5). The PESTAR
contraction — where §1.-99 died — did not move. The FX/term-structure extension is *feasible*;
what it cannot do is be horizon-insensitive on a baseline whose policy gap does not settle.

**What would close it, named and NOT taken** (the rule forbids tuning the harness past a fired
clause): (i) a terminal continuation read off the 2T path itself — which is LEG C testing against
its own answer and proves nothing; (ii) a longer T — 2T is already at the trend-ON solvable edge
(Q400, §1.-88); (iii) **pay D1/D3** so the policy gap settles and a constant continuation becomes
correct — which is the stage-5 memo's own sequencing note for this very probe (*"after D1 — its
exhibits read cleaner on a non-divergent substrate"*), now measured rather than anticipated.

## §5 — Predictions, scored

| | verdict |
|---|---|
| P-H1 lead structure | **CONFIRMED** to the count (39 / 38 / lead 1) |
| P-H2 PESTAR unchanged | **CONFIRMED** (17 iter, modulus 0.58) — the prediction the rule flagged as most likely to fail the §1.-99 way did not |
| P-H3 Newton with the FX-loop jumper | **CONFIRMED** (6 iterations, relres 7e-16) |
| P-H4 LEG C stays under 1e-3 | **REFUTED** — 1.510e-03. The reasoning ("the 40-quarter window at Q100 reads to Q139, inside T") was about the 10y's OWN truncation and ignored that the PE sums read the 10y all the way to T, where the terminal continuation of a drifting gap lands the wedge. A harness prediction that reasoned from the new object alone instead of from what READS it |
| P-E1 10y impact falls toward certified | **CONFIRMED** (+0.4020) |
| P-E2 anticipation, declining in k | **CONFIRMED** |
| P-E3 §6.2 term-structure miss falls | never measured — §6.2 is a K7 exhibit and the ladder killed at K6. Recorded as untested |
| K2 count prediction | **REFUTED** by renumbering (§3) |

## §6 — The exit, per the ruling

* **Option (b) is the recorded PERMANENT stance.** `pf_e2_e3.m` now prints it as a DESIGN
  STATEMENT, not an interim disclosure, on every dated-shock exhibit (beside the measured
  non-anticipation line), and `financial.mod`'s header records the probe and its number.
* **D2/D4 of the stage-5 memo** (`DEBTS_MEMO.md`): the "pay via R-B3" path was tried under its
  pre-registered kill criteria and killed on the D1/D3 substrate. D4 (the EH joint expectation)
  stays folded into D2 and both move to **DISCLOSE, conditional**: the extension is built, inert
  by default, and re-runs in one command if D1/D3 are ever paid. **The sequencing the memo asked
  for ("after D1") was the right call and was overridden by the roadmap's order; the measurement
  confirms it.**
* **Stage 3 of the roadmap CLOSES.** Six blocks read and adjudicated (§1.-95..§1.-100), the
  non-PAC channels probed and killed here.
* **K7/K8 under the OFF default** — the PF battery re-run after the harness edits, verifying by
  diff that the edits are inert on the shipped configuration: *(filled from the control run — see
  the §7 line below).*

## §7 — Control: the harness edits are inert on the shipped (OFF) configuration

`run_pf_battery` re-run with `FIN_DEFAULT = false` after every harness edit (`pf_solve_twin`'s
lead-auxiliary terminal block, `pf_phase2_probe`'s new report lines, `pf_e2_e3`'s design
statement). Diffed against `before/` with run stamps stripped: **`pf_phase0` identical** (a
wall-clock 1.7 → 1.5 s only); **`pf_phase2` identical in every number** — the only added lines
are the new prose (`extension OFF`, `orig_maximum_endo_lead = 1, carried by 0`); **`pf_monetary_irf`
byte-identical**; **`pf_e2_e3` identical except the seven-line design statement**; **`pf_gates_twin`
byte-identical**. Tokens: `PF PHASE-0: PASS`, `PF PHASE-2: PASS` (LEG C 1.177e-04), §6.2
`WALLS MISS — MEASURED, ATTRIBUTED` (unchanged), §6.3 `ALL WALLS PASS`, PF gates as before. So
the harness edits are inert on the shipped configuration, measured not asserted.

**K8 (the backward battery)** was not re-run: with the default OFF, no backward-side file moved
— `git status` shows the session touched only `model/build_joint_mce.m`, `model/pf_solve_twin.m`,
`probes/pf_phase2_probe.m`, `parity/pf_e2_e3.m`, the two new probes, `blocks/financial.mod`'s
header comment and prose files; `consumption_joint.mod` and every `.inc` are untouched, and
`pf_phase0` (re-run above) asserts the PF model equals the backward model byte-for-byte bar
line 1. The content-identity K8 was written to protect holds by construction; a future PASS that
flips the default must run it for real.
