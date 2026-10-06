# DECISION RULE (R-B3(a) REOPEN) — was the §1.-101 kill a BASELINE ARTEFACT?

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 26cb1bc4 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

Register §1.-108. Probe: `dd_twin/probes/rb3a_probe.m`, re-run under the carried-residual baseline.
**Report-only; `res_carry` stays `'none'` by default and the probe's parameterisation is
default-inert.**

## Why this is the right thing to run now

§1.-101 killed **R-B3(a)** — the model-consistent expectations-hypothesis 10-year rate, a genuine
dd/ECB-form feature and the last stage-3 item. The extension was measured **FEASIBLE** in every
respect that mattered: K0–K5 green, PESTAR unchanged, LEG B 7e-16, and the E3 ladder showing the
twin **anticipating dated shocks** (10y impact 0.4020 → 0.2915 over k = 1…16, against a
perceived-AR 10y that was *exactly zero for k > 1*). It died on **one rung**, K6 **LEG C** at
**1.510e-03** against an unwidened 1e-3 wall.

**And the kill was attributed to the drifting policy gap** — *"a drifting policy gap (+2.0 %/q at
T+1, D1/D3) meeting ANY constant terminal continuation"*. §1.-105 then measured that the drifting
policy gap **is the residual convention**: the no-shock projection's `I_GAP` runs at **+3.834 %/q**
because zeroing every residual makes each block sprint to its fitted target, and under
`res_carry = 'hosts'`/12 it reads **−0.068 %/q** with `Y_GAP` −0.005 and `PI_GAP` −0.018.

So the substrate §1.-101 blamed is exactly the thing §1.-105 found and §1.-107 measured a fix for.
⚠ **§1.-103 pre-registered this test and fixed the criterion in advance**: *"T7 passes on the
shipped baseline AND `run_rb3a_probe` re-run reads LEG C < 1e-3 — if paying D1 does not lift it, the
attribution was wrong and that is a finding."* T7 passing under the convention is measured
(−0.00507). **This pass runs the other half of a criterion set before either number was known.**

## The change — default-inert

`rb3a_probe.m`'s single `twin_baseline(2*T)` call takes an optional pre-set `RB3A_BASE` struct,
defaulting to `struct()` so a bare re-run is **bit-identical**. The probe prints which baseline it
ran under.

## The legs

* **CTRL** — default baseline (`res_carry = 'none'`). ⚠ Run even though `rb3a_probe_report.txt`
  already records 1.510e-03: *a gate report is not proof the gate ran* (§1.-2), the tree has moved
  since §1.-101 (the pin, `opt.tolrel`, three `twin_baseline` options — all default-inert, and this
  leg is what proves it), and the control is what makes the comparison a measurement.
* **CONV** — `res_carry = 'hosts'`, `res_window = 12`.

## Predictions — stated before the run

* **P-Q1** CTRL reproduces K6 LEG C at **1.510e-03 ± 5 %**, and the report token still reads
  `KILL at K2`. Otherwise **VOID** — and a CTRL that does *not* reproduce is itself a finding about
  the intervening changes.
* **P-Q2** CONV reads **LEG C < 1e-3**.
* **P-Q3** CONV keeps K0–K5 green — the extension is still feasible, not merely differently broken.
* **P-Q4** CONV keeps the E3 anticipation property: the k = 1…16 10y impact ladder stays **positive
  and declining in k** (the thing option (b) cannot do at all).

## The rule

1. **P-Q2 ∧ P-Q3 ∧ P-Q4** → **the §1.-101 kill was a BASELINE ARTEFACT and R-B3(a) REOPENS.** The
   §1.-103 success criterion is then met **in full**, on numbers fixed before either was known. ⚠ It
   does **not** follow that R-B3(a) ships: it can only ship if the convention does, and the
   convention is blocked on §1.-107's terminal-condition fixed point. Both go to the principal as
   **one coupled ruling**, because that is what they now are.
2. **P-Q2 fails** → the §1.-101 kill **stands on its own**, and the D1/D3 attribution written into
   it was **wrong**: removing the drifting gap did not lift LEG C. Option (b) stays permanent, and
   the corrected attribution is recorded at the kill's own site.
3. **P-Q3 or P-Q4 fails** → the extension is not feasible under the convention; report, and clause 1
   is unavailable regardless of LEG C.
4. **P-Q1 fails** → VOID.

## What this pass will NOT do

Not flip any default. Not ship R-B3(a). Not re-run K7/K8 (`run_pf_battery`, `run_gate_only`,
`run_parity`) — those are the rungs *after* K6 and they are only reached if the principal rules the
coupled question, since they would re-baseline tracked artefacts under a convention that is itself
unshipped.

## Hard rules carried in

Production untouched. `res_carry` default `'none'`. R6 — a PF path certifies EXISTENCE only.
Judged by the report token.
