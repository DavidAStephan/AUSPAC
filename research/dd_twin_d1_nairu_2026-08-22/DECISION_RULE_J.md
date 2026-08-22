# DECISION RULE J — PASS 1 of the §1.-105 ruling: say what WALL T7 MEASURES. No wall is moved.

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b8ffc92c | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

Register §1.-106. Under the principal's 2026-08-22 delegation *"commit, push then keep
implementing"*, which delegates the ruling `DECISION_RULE_H.md` clause 1 reserved. Recommended
order was **option 3 (re-scope T7) then option 1 (adopt `'hosts'`, re-pin)**; this is option 3.
Target `dd_twin/parity/tot_parking.m`.

## ⚠ THE OBJECTION THIS RULE EXISTS TO ANSWER, stated first

WALL T7 was built at §1.-104 **to fail**, and §1.-105 found a convention under which the same
statistic **passes**. Re-scoping a wall so that it goes green is exactly what the hard rules
forbid, and *"I renamed the object until the number was in band"* is a real description of a real
failure mode. So this pass is deliberately the **weaker** of the two available moves:

**WALL T7 IS NOT TOUCHED.** Its statistic, its 0.01 threshold, its `res_carry = 'none'` baseline
and its FAILING verdict all stay exactly as §1.-104 wrote them. `tot_parking`'s token keeps
reading `WALL FAILURE — T7 LEVEL WALL`. Nothing goes green in this pass.

What is added is a **diagnostic that carries no flag**: the same statistic under
`res_carry = 'hosts'`, printed beside T7 with the launch-disequilibrium ledger, so the report stops
being mute about *why* T7 fails. Whether the shipped baseline should become `'hosts'` — which is
what would flip T7 — is **PASS 2**, and it is a re-pinning pass with its own pre-registration.

## What is added

* **T7-D (DIAGNOSTIC, no pass/fail flag).** Mean `AU_Y_GAP` over the same window under
  `res_carry = 'hosts'`, `res_decay = 1.0`, from a second no-shock solve at the same horizon.
* **The launch-disequilibrium ledger.** `max |host residual|` at the launch quarter and mining's
  own EC gap in ×-of-actual form, read from the model, never typed — the two numbers that make
  T7-D interpretable rather than just smaller.
* **One sentence of reading**, which is the point of the pass: T7 as written measures **how far the
  launch data sits from the model's own fixed point**, because zeroing the residuals discards the
  disequilibrium the data left each block in. That is a **fit** statistic, and it is not the same
  question as *is the projection stable*.

## Predictions — stated before the run

* **P-J1** WALL T7 is **unchanged**: `+0.06330`, `false`, and `tot_parking`'s token still reads
  `WALL FAILURE — T7 LEVEL WALL`. Any change here means the edit leaked into the wall and the pass
  is reverted.
* **P-J2** T7-D lands at `−0.00749 ± 5e-4` — the `baseline_residual_probe` H2 measurement,
  reproduced inside `tot_parking` from a different call site.
* **P-J3** every other wall in `tot_parking` (T1–T6, the §1.-91 ladder control, the `T_valid`
  legs) reads **exactly** what it read before this edit.

## The rule

1. **P-J1 ∧ P-J2 ∧ P-J3 hold** → PASS 1 lands. Proceed to PASS 2 (the `'hosts'` adoption and
   re-pin) as its own pre-registered pass.
2. **P-J2 fails** → the H2 measurement does not reproduce from `tot_parking`'s call site. That is a
   finding about the probe, not about the model; report it and do **not** proceed to PASS 2.
3. **P-J1 or P-J3 fails** → the edit leaked. Revert the file and report.

## Hard rules carried in

Production untouched. `twin_baseline`'s `opts.res_carry` default stays `'none'` — this pass passes
`'hosts'` explicitly at one call site and changes no default. One change at a time. Judged by the
report token.
