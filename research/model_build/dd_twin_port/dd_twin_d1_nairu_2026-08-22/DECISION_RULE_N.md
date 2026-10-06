# DECISION RULE N — PASS 4: pin the pinned record, then re-flip. One line each.

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: e44b54e3 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

Register §1.-107. Successor to `DECISION_RULE_M.md`, whose clause 1 fired. Targets
`dd_twin/probes/pf_phase2_probe.m:128` (the pin) and `dd_twin/parity/twin_baseline.m` (the default).

## What rules L and M established

* **The live PF path takes the convention.** `pf_solve_ramp(2T = 400)` — the live probe's own call —
  solves at **relres 1.268e-11** under `res_carry = 'hosts'`/12 against the control's 5.737e-16,
  both inside the 1e-10 wall. This confirms on the shipping machinery what the §1.-106 abort's
  *position* already implied: `pf_phase2_probe.m:250` and `:258` passed before `:271` failed.
* **What §1.-106 actually killed is the PINNED HISTORICAL leg.** Cold, trend-OFF, where the seed
  does converge (5.646e-16 in 8 iterations), the carried residuals cost it that convergence (Inf).
* **`FINDINGS_F`'s attribution was wrong** — *"a PF seed needs a SOLVABLE trajectory, not a
  data-faithful one"* — and the split design it scoped is **dropped**.
* The leg at `:128` was pinned with `struct('trend', false)` against `trend`'s §1.-87 default flip,
  under a comment reading *"the §1.-87 default flip must not silently re-baseline a pinned record"*,
  and **was not re-pinned when `res_carry` gained a default at §1.-106**. ⚠ **Pinning is not a
  one-time act**: a leg pinned against one option's default flip must be re-pinned against every
  option that gains a default afterwards. That is the general finding, and it is the one worth
  keeping.

## The change — two lines

1. `pf_phase2_probe.m:128`: `twin_baseline(2*T, struct('trend', false))` →
   `twin_baseline(2*T, struct('trend', false, 'res_carry', 'none'))`, with the general lesson
   written at the site.
2. `twin_baseline.m`: default `res_carry` `'none'` → `'hosts'`, `res_window` 1 → 12.

Every other battery call site (`monetary_irf:128`, `govt_shock:67`, `cutover_package:48`,
`pf_exhibit_setup:56`, `pf_phase0_probe:87`) uses defaults and is a **live** leg — verified by grep,
so the pin is genuinely one line.

## Predictions

* **P-O1** `pf_phase2_report.txt` reads `PASS`, and its **LEG C and the staged-attribution rows are
  bit-identical** to the pre-flip record — the pin restores exactly the object it names.
* **P-O2** `WALL T7` reads `-0.00507 : true` and `PARITY 2: ALL WALLS PASS`.
* **P-O3** no parity-1 **sign** wall (P1, P4, P6, P8, P12, P13, P15 `fx_ok`, P17) turns `false`.
* **P-O4** `PILOT GATE: ALL PASS`, `CUTOVER PACKAGE: ALL WALLS PASS`, `PF E2/E3: ALL WALLS PASS`,
  `PF PHASE-0 PROBE: PASS`.
* **P-O5** `T_valid` ≥ `T_ec` = 346.

## The rule — rule K's kill clauses carried over UNCHANGED, plus two

**KILL and revert both lines if ANY of:**

1. a parity **sign** wall that reads `true` today reads `false`;
2. **PF phase 2 LEG C leaves 1e-3**;
3. **`T_valid` falls below `T_ec`**;
4. the pilot gate stops reading `ALL PASS`;
5. any battery item **fails to solve** where it solves today;
6. **[new]** the **pinned staged-attribution rows are not bit-identical** to the pre-flip record —
   reproducing that record is the whole reason the leg exists, so a pin that does not restore it
   has not worked;
7. **[new]** any battery token that reads `ALL PASS` / `ALL WALLS PASS` today stops doing so.

A kill is a legitimate exit and leaves the finding intact.

## Scope note — what is deliberately NOT changed

`probes/{trade_drift,eff_regime,ygap_carrier}_probe.m` also reproduce pinned records and also call
`twin_baseline` without pinning `res_carry`. They are **not battery items and are not re-run here**,
so their tracked reports are not at risk from this pass — but they carry the same latent defect.
They are **listed in the driver and the README trap ledger** as needing `res_carry = 'none'` pinned
**before they are next re-run**, rather than being edited blind in a pass that cannot re-run them to
check. Fixing code you cannot test in the same pass is how the §1.-2 silent-death class happened.

## Hard rules carried in

Production untouched. Before/after published. Judged by report tokens. `check_twin_claims.py` +
`check_provenance.py` after the prose.
