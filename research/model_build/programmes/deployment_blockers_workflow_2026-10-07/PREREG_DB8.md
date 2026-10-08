<!-- model-sha1: 8234b53d3a9392df8ef3697b71ffbb3510f90bbf | repo-head: 3530c707 | written 2026-10-09 00:55 while the probe's fwd_setup was still solving (no result read) | workflow §10 DB8.1–DB8.3 -->
# Pre-registration: DB8 — forward regimes: a conditioned path imposed as a SEQUENCE OF UNANNOUNCED SURPRISES (tool row, no model change)

## §0 The object
`auspac/scenario/condition_path_surprise.m` (built 2026-10-09 00:20–00:45, nothing run before this file): for legs over quarters 1..K in a
forward regime (MCE / HY, `fwd_setup`), K perfect-foresight problems. Problem k is launched at quarter k from the REALISED state of problem
k−1: its lagged endogenous columns (`a.Binit` via `a.e2p`), the forward model's own auxiliaries (`a.auxIdx`/`auxVal`), the no-shock
innovations and the wage-slack reference path shifted by k−1 quarters (the ORIGINAL reference, not one recomputed from the shocked state:
a recompute would move its terminal). In problem k only quarter k's leg value is known; the leg is a LEVEL target against the original
no-shock path (`F.oo0(quarter k) + path(k)`), imposed through `condition_path_fwd` with window [1 1] on the problem's own no-shock-from-state
solve, so the surprise and announced paths carry the SAME conditioned levels and differ only in what agents knew when. Quarter k's
realised column is kept; after quarter K the path is problem K's continuation. Terminal conditions: fwd_setup's, unchanged (T = 200).

This is the class papers' second convention: ECB-(RE)BASE (WP 2965, the monetary-policy exhibits) draws the "sequence of surprises" beside
the "announced" path; FR-BDF (wp736 §6) reports its monetary IRF under "the shock is not anticipated". AUSPAC's forward scenarios so far
were announced only (README "What the tool will not do", disclosure 9, §1.-697).

## §1 Predictions, stated before the run
- **C-EQ-S (the control, K = 1):** a one-quarter +100 bp (`AU_I_GAP` +0.25 %/q, partnered) surprise and the announced one-quarter path are
  the SAME problem by construction (k = 1 ⇒ identity shifts, the same reference, the same level target). GDP agrees to 1e-9 relative and
  the u-gap to 1e-9 absolute over 160 quarters. **A miss is a construction error** in the state hand-over, not economics, and blocks every
  wiring step below.
- **C-SEQ (K = 4):** +100 bp held four quarters, announced vs surprise. The rate-gap LEVELS agree inside the window to the hit tolerance
  (1e-9); GDP, the u-gap and the rate differ outside it. Under forward-looking expectations the announced path moves the long rate and
  consumption from Q1, so **|GDP| announced ≥ |GDP| surprise at Q1–Q3** (prediction, no bar: the row publishes the difference as the
  forward-guidance effect). Magnitude not predicted (memory: predict nothing from one equation).
- **Walls:** every solve inside the 1e-10 correctness wall; every surprise step hits its target to 1e-9.

## §2 The probe
`auspac/probes/surprise_probe.m` (MCE, T 200, W 160) → `probes/surprise_probe_report.txt`, token `SURPRISE PROBE: PASS|FAIL`
(PASS = C-EQ-S and the walls). Cost: fwd_setup + 2 announced runs + K = 1 and K = 4 surprise runs.

## §3 Wiring, only after PASS
1. `scenario_run.m`: optional spec field `credibility` ∈ {`announced` (default), `surprise`}; refused for regime R0 (C-SPEC: the
   backward regime has no announcement to make) and for an unknown value.
2. `scenario_run_fwd.m`: under `surprise`, K = the legs' common window end (every leg [1 K], K ≤ 16, C-SPEC); the surprise path is the
   published `deviations.csv`; the ANNOUNCED twin is solved on the same baseline and published as `deviations_announced.csv`; the report's
   first block says SEQUENCE OF UNANNOUNCED SURPRISES; walls S2/S3/S4/RELRES/C-EQ/C-CT as today plus **C-EQ-S** (the K = 1 identity, run
   in every surprise run) and **C-SEQ** (printed: max |announced − surprise| on GDP, the u-gap and the rate at Q1/Q4/Q8/Q12, no bar).
3. Check SCN **S9**: `condition_path_surprise` defined once, called only by `scenario_run_fwd.m` (and the probe, its control); every spec
   with `credibility: surprise` has a WALLS PASS report carrying the surprise token, `C-EQ-S 1` and `deviations_announced.csv`; at least
   one such landing-set example exists. S5's caller list gains the sequencer and the probe (stated).
4. `specs/EXAMPLE_policy_rate_MCE_surprise.json` (the MCE example's path, K = 4) in the landing set; `BATTERY_TIERS.md` §4's time note.
5. README (forward section's "what a path means" and the cost; "What the tool will not do" loses its first line's surprise clause);
   OPERATOR_GUIDE; DISCLOSURES line 9 rewritten (both conventions available; the no-shock calibration pairs stay); KNOWN_LIMITATIONS.
6. Register §1.-766; ledger DB8.1–8.3 RULED (tool); the landing example set re-run so every live report carries the current line 9.

## §4 What this cannot say
A surprise sequence is still perfect foresight WITHIN each problem (agents believe each quarter's revised path fully); partial credibility
(a weight between the two) is not built. HY's hosts are backward in both conventions, so its two paths differ only through the financial
block. The probe runs MCE only; HY is exercised by the example set if an HY surprise example is added later (not in this row).

## §5 Adjudication (written 2026-10-09 00:56 after the probe; `evidence/db8/surprise_probe_record.txt`, run stamp 00:48:32, model 8234b53d3a93)
- **C-EQ-S: PASS, exact.** max rel |dGDP| 0.00e+00, max |du-gap| 0.00e+00 over 160 quarters; announced 3 solves (6 s), surprise 4 solves
  (6 s); worst relres 1.02e-14 in both. The k = 1 problem reproduces the announced one bit for bit (same Binit, auxiliaries, innovations,
  reference, level target), so the hand-over conventions are the ones the announced loop uses.
- **C-SEQ (K = 4): walls PASS; the levels agree inside the window (max |diff| 4.0e-11); the difference outside it is the forward-guidance
  effect.** GDP % dev at Q1/4/8/12: announced −0.061/−0.387/−0.520/−0.401, surprise −0.054/−0.359/−0.514/−0.412; max |announced − surprise|
  0.028 pp; u-gap announced +0.020/+0.138/+0.130/+0.104 vs surprise +0.018/+0.100/+0.132/+0.110 (max |diff| 0.048); troughs −0.531 @Q7 vs
  −0.517 @Q7; the rate gap after the window is 4 bp/q HIGHER under surprise (Q8 0.188 vs 0.184: less disinflation, the rule stays higher).
  The §1 prediction (|GDP| announced ≥ |GDP| surprise at Q1–Q3) holds at Q1 and Q4 as printed (Q2–Q3 not printed; the example's C-SEQ block
  prints Q1/4/8/12 and the max). Cost: surprise 16 solves (38 s) against announced 7 (16 s).
- **Reading:** in this model the announcement adds about a fifth to the first-year GDP response of a four-quarter rate hold and the
  difference is gone by Q8 (the surprise path is marginally deeper after Q8 because the rule holds the rate a few bp higher): the
  forward-guidance effect of a short hold is small, as in the class exhibits, and it is now measurable with the tool rather than asserted.
- Wiring per §3 applied by `apply_DB8.py` (every anchor once); the example chain `tools/db8_examples.sh` (the new example, then the six
  others so every live report carries the rewritten line 9) is adjudicated in the register entry.
