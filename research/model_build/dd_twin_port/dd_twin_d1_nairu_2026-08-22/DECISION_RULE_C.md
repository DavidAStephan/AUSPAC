# DECISION RULE C — D1 step 4: WHAT CARRIES THE NO-SHOCK POLICY-GAP DRIFT (the §1.-101 substrate)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 7ea7f757 (WORKING TREE DIRTY) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

**PRE-REGISTERED before the run, not edited after.** D1 is RULED pay-first (R-S5a); its
§1.-92 target (the §1.-90 kill) was withdrawn at §1.-93. §1.-101 measured a new substrate:
on the trend-ON no-shock baseline `AU_I_GAP(T+1 = 201)` = **+2.0 %/q and rising**, and that
drift — not the EH object — killed R-B3(a). Before any pay DESIGN, one question decides what
paying D1 would buy: **which term of the rule carries the drift?**

```
AU_I_GAP = rho*AU_I_GAP(-1) + pi_r*AU_PI_GAP(-1) + u_r*AU_U_GAP(-1)      (policy.mod, estimated)
sustained i_gap ≈ ( pi_r*PI_GAP + u_r*U_GAP ) / (1 − rho),  rho = 0.9616, pi_r = 0.0411, u_r = −0.0229
```

So +2.0 %/q needs `pi_r*PI_GAP + u_r*U_GAP` ≈ +0.077: either a sustained inflation gap of
~+1.9 %/q (the nominal anchor de-anchoring — **D3**) or a sustained unemployment gap of
~−3.4 pp (slack against an exogenous filter NAIRU — **D1**), or a mix.

## The probe (`probes/policy_drift_probe.m`, report-only, backward model, no harness change)

Trend-ON default baseline (`twin_baseline(400)`), no shock, plus the trend-OFF control.
Over three 20-quarter windows (Q21-40, Q181-200, Q381-400) report the window means of
`AU_I_GAP`, `AU_PI_GAP`, `AU_U_GAP`, `AU_Y_GAP`, `AU_PIBAR`, realised inflation
`100·dlog(AU_PQ)`, and the two rule contributions `pi_r*PI_GAP/(1−rho)` and
`u_r*U_GAP/(1−rho)`; their sum must reproduce the window-mean `AU_I_GAP` (the adding-up
control, pre-stated tolerance 5 % of |i_gap| — the rule also has its own-lag transient).

**Verdicts, fixed now:** the carrier is the term whose contribution exceeds 2/3 of the
sustained gap in the Q181-200 window; a 1/3–2/3 split is MIXED. The trend-OFF control must
show |i_gap| < 0.25 %/q in every window (the §1.-82 stationary point) — if it does not, the
probe is VOID (the drift would not be a trend-ON object).

## Predictions (refutable)

* **P-C1**: the carrier is **U_GAP (D1)** — the §1.-83 chain (Y_GAP → Okun → wages → prices →
  Taylor) was damped at §1.-84 on the Y_GAP leg, but `tot_parking` T6's slack divergence
  shows the U_GAP leg still drifts against the filter NAIRU. Refuted if PI_GAP carries it.
* **P-C2**: realised inflation sits ABOVE `AU_PIBAR` throughout (PI_GAP > 0) but the gap is
  < 1 %/q — the de-anchoring at `omega` = 0.3 lets PIBAR follow. Refuted if PI_GAP > 1.
* **P-C3**: trend-OFF control: |i_gap| < 0.25 %/q in all windows.

## What follows, stated now

* Carrier = U_GAP ⇒ D1's pay design has its target and its success criterion for free:
  re-run `probes/run_rb3a_probe.m` after the re-anchoring and read LEG C. ⛔ The DESIGN of
  the re-anchoring (which object absorbs permanent labour-market shifts without reading the
  output gap — the circularity constraint) is the principal's; this probe does not build it.
* Carrier = PI_GAP ⇒ the substrate is D3 (ruled DISCLOSE, R-S5c) — a ⛔ re-scoping memo,
  because a disclosed debt would then be what blocks a ruled payment.
* MIXED ⇒ both memos, no build.
