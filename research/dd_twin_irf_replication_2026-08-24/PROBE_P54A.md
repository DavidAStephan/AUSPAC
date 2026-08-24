# PROBE P54-A — which of the three ported speeds broke PF PHASE-2?

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 0f27270f (tree dirty with P54) | written: 2026-08-24 -->

**PRE-REGISTERED BEFORE THE RUN.** Rule `DECISION_RULE_P54.md` §3 K1 fired: PF PHASE-2's
terminal-condition fixed point returned `CORRECTNESS relres = 1.384e-10` against the 1e-10 wall
(`p54_killed/pf_phase2_report.txt`), where the sealed baseline reads **2.633e-11** — a 5.3×
degradation across a wall that had 3.8× of headroom. K1 says stop, diagnose, preserve. This is
the diagnosis step. **No wall is touched and nothing is pinned off it.**

## What is already known from the killed run (measured, not inferred)

- The **LIVE SEED** leg of the same probe did not degrade — it *improved*: relres 1.968e-15
  (baseline, `AU_HH_DIR` @Q396) → **6.601e-16** (`AU_YER` @Q74). So the loss is specific to the
  **terminal-condition fixed point**, not to the PF solve in general.
- PF PHASE-0 PASS. PILOT GATE ALL PASS (so the stochastic model is still BK-determinate).
  PARITY 2 ALL WALLS PASS, PARITY 3 WALLS PASS, CUTOVER ALL WALLS PASS.
- The port moved three numbers: `rho` 0.961580 → 0.957600, long-run `alpha` 1.070 → **0.3001**
  (×0.280), long-run `beta_u` 0.5954 → 0.644 (×1.082).

## The two hypotheses

- **H1 — the INFLATION leg.** `alpha_i_live` = 0.3001 is a **sub-unit** long-run inflation
  response, so the long-run *real* rate response to inflation is 0.3001 − 1 < 0. Production is
  fine with it (REGIME=0 is backward-looking and its price block error-corrects at
  `au_ecm_pac_pq`-equivalent speed 0.2577); the twin's price block is **UNPORTED and 5× slower**
  (0.0491), so the twin's nominal loop is damped by a weaker mechanism. A terminal-condition
  fixed point is exactly a long-run object, which is where a weakly-damped nominal root shows up
  first. This is the ledger's own D3 / C-7 "nominal near-unit-root".
- **H2 — the SMOOTHING/SLACK legs.** `rho` and `beta_u` changed the rate path's persistence and
  the term structure (`au_i10y_i0` 0.5149 → 0.4854, a real knock-on), and *that* is what the
  fixed point lost conditioning on.

## The probe — ONE run, and it discriminates

Restore **`au_taylor_pi_r` alone** to its native value (+0.04111171180216968) in the LIVE set
(`dd_twin/simulation/estimation/policy/parameter-values.inc`), leaving `au_taylor_rho` and
`au_taylor_u_r` PORTED and every other block exactly as P54 left it — including
`simulation/estimation/financial/` at its P54 weights, so **rho's term-structure channel is held
constant across the comparison**. Then run the PF battery only.

- **If the terminal fixed point returns inside 1e-10 → H1**, and the finding is about the ORDER:
  the rule cannot carry production's inflation response while the price block it reads is native.
  The driver permits re-deriving the order from a measurement (§1); pQ + wages would move ahead
  of policy, and this would be that measurement.
- **If it still fails → H2**, and the finding is about `rho`/`beta_u`, which would need its own
  probe and would NOT reorder anything.
- **If it fails at a materially different number in either direction**, report the number; do not
  interpolate a story between the two hypotheses.

## Disclosures

- ⚠ The probe deliberately **desyncs the block report from the live set**, so Check V would read a
  value mismatch WHILE IT RUNS. That is stated here, not discovered later; the live set is
  restored from `p54_killed/policy_parameter-values.inc` immediately after the run, and Check V is
  re-run to prove the restore.
- The probe writes PF reports over the killed pass's live copies. The killed pass's copies are
  already preserved in `p54_killed/`.
- No wall, band, licence, pin or ledger row is touched by this probe, and nothing is pinned,
  lowered or licensed off it. Production is untouched and not re-run.

---

## ⚠ AMENDMENT, WRITTEN BEFORE THE SECOND RUN — the first run of this probe was VOID

The first run returned **bit-identical numbers to the killed pass in every digit**
(`relres 1.384e-10`, `absolute 1.275e-09`, `dynatol.f 7.244e-11`, 6 iter, `AU_YER @Q74`). A
parameter change that moves nothing at all in the 4th significant figure is a signal that the
change never arrived, not a finding about the parameter. It had not:

- `pf_phase0_probe:64` calls `build_joint_pf`, which aggregates
  `simulation/estimation/*/parameter-values.inc` — that build DID take the probe value
  (`consumption_joint_pf.mod:441 = 0.04111171180216968`).
- **`pf_phase2_probe:87` calls `build_joint_mce()`, which TRANSFORMS
  `dd_twin/model/consumption_joint.mod`** — the stochastic joint the CHAIN wrote — and never
  reads the estimation folder. So `consumption_joint_mce.mod:448` still carried the PORTED
  `0.01272424`, and the terminal-condition fixed point — an MCE object — was re-measured on the
  unmodified port.

⭑ **This is a trap worth recording in its own right: editing the cherrypicked
`parameter-values.inc` is a SILENT NO-OP for every phase-2 / MCE object.** A probe built that way
returns the number it was trying to test. It is also the reassuring half of the diagnosis — it
confirms the killed run's 1.384e-10 IS the ported rule and not a build artefact.

**Second run, corrected:** `au_taylor_pi_r` is set to the native value in **both**
`dd_twin/model/consumption_joint.mod` and `simulation/estimation/policy/parameter-values.inc`, so
the PF and the MCE variants agree. Nothing else changes. The discrimination rule (H1 vs H2) above
is unchanged and is not re-written after the fact. ⚠ Hand-editing a GENERATED `.mod` is a probe-only
action: it desyncs `consumption_joint.mod` from the twin object's stamp for the duration, and
`dd_twin/` is restored to HEAD at the end of the session regardless of the outcome.
