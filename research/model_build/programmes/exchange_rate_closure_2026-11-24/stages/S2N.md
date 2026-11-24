<!-- model-sha1: d6723eef6c6a9686033baa162f24b3ec1385ffdc | repo-head: 33b76c4 | flags:  | written: 2026-11-24 -->

# S2N — the natural-rate diagnosis (added 2026-11-24 evening, on the principal's question "why are you changing the neutral rate?")

The principal approved: run a natural-rate diagnosis before redesigning A. The question: after a permanent demand shock, why does a
standing unemployment gap sit beside a standing inflation gap instead of building pressure? No new run was needed: S2.1's CTL block
(`evidence/S2_panel.txt`) prints both gaps and the rate at Q400, and the equations are read from `auspac/model/consumption_joint.mod`.

## 1. The model has a long-run unemployment-inflation trade-off [stated, measured]

CTL, Q400 (flat from Q200), differences from the no-shock path:

| arm | u gap (pp) | inflation gap vs target (%/q) | ratio | policy-rate gap (%/q) |
|---|---|---|---|---|
| TOT | -0.0671 | +0.0157 | -0.234 | +0.0389 |
| GOV | -0.0790 | +0.0184 | -0.233 | +0.0457 |
| HH | -0.0500 | +0.0117 | -0.234 | +0.0290 |
| WDR | +0.0042 | -0.0010 | -0.238 | -0.0024 |

The same slope on four unrelated shocks: a straight long-run Phillips curve. Each pp of unemployment below its gap-zero level holds
inflation 0.23 %/q (about 0.94 pp a year) above target for ever.

## 2. Its source is the wage law's anchor [stated equation; the slope derivation inferred]

`consumption_joint.mod:3068`. The nominal terms of wage growth: `0.14*Δlog W(-1) + 0.72*(target path) + 0.14*Δlog PQ(-1)`; the weights
sum to 1, but only 0.28 sits on actual inflation. The 0.72 reads the TARGET (row WT, R400/R401, §1.-1111: the principal's "test the wage
reading the target"; disclosed cost (a): no de-anchoring channel). Slack enters as `-917.03*AU_PV_U/100` with `AU_PV_U = 0.02*AU_U_GAP(-1)/100`
(`:3077`): 0.183 %/q of wage growth per pp. In the long run, with wage growth = inflation + productivity, `0.72*(π - π*) = -0.183*u`, so
`π - π* = -0.255*u` from the wage law alone. The measured -0.234 is that, with the price block passing through about 92 % [inferred].
Before row WT the anchor read AU_PIBAR, itself mean-reverting to the target (`:2528`, λ 0.93, ω 0.3), so the trade-off is older than WT
[inferred; §1.-516 then measured a standing unemployment gap with inflation AT target, so the earlier form split it differently].

## 3. The rule cannot deliver a permanent real-rate change [stated arithmetic]

`consumption_joint.mod:2522`: `AU_I_GAP = 0.92*AU_I_GAP(-1) + 0.0815*AU_PI_GAP_TAR(-1) - 0.0273*AU_U_GAP(-1)`. Long run:
`i = 1.019*π - 0.341*u`. Check on TOT at Q400: 0.08 × 0.0389 = 0.00311 = 0.0815 × 0.0157 + 0.0273 × 0.0671 to every printed digit.
- The long-run real rate the rule delivers is `i - π = 0.019*π - 0.341*u`. **With a vertical Phillips curve (u = 0) a permanent change Δr
  in the real rate the economy needs would require a standing inflation gap of Δr / 0.019, about 50 times Δr.** S2.0's 0.6 %/q would mean
  30 %/q of inflation. A vertical Phillips curve is not available with this rule (the coefficient on inflation sits at 1.02, R387's wall
  at one, disclosed cost (b) of row WT).
- Today the trade-off of §1 is what lets the rule hold a small permanent real-rate change, paid for with a standing unemployment gap.

## 4. What follows for the assignment [inferred; the reason for the redesign]

The policy rule cannot be the long-run instrument for internal balance, whatever its neutral rate does: a solved neutral rate (B3) is a
per-shock calibration in another equation and moves the cost of capital (S2 Tier D); integrals (B1, B2) are slow and fight the stock
(S2.1). In a small open economy the textbook long run assigns the other way round:
- **the real exchange rate clears the goods market at potential: INTERNAL balance** (what rows GA and AB do today, by calibrated legs);
- **the domestic real rate is the world rate plus a risk premium on net foreign liabilities: EXTERNAL balance.** The premium raises the
  cost of capital and lowers absorption until NFA stops moving; Murphy's model carries this form [inferred from the design's peer read].

So the S1 form A1 (a premium in the exchange-rate gap law) had the assignment backwards: it pushed the exchange rate toward external
balance, against internal, which is the S0 conflict, and it repaid the debt through a decades-long real-rate swing. **A′ puts the
premium where the peers do, in the neutral rate of the policy rule, and nets it out of the UIP term so the premium itself does not
appreciate the currency.** The base for A′ is the record ABL1, legs ON, because under this assignment the legs are doing the right job;
what is missing is the premium. B0 + A′ is run beside it as the read without the legs.

## 5. B2e: the MCE failure is the model's [stated]

The re-run with the reference held past the R0 horizon (`td_2B2E_R`) fails the same way: the ramp seed of the no-shock MCE path does
not converge. **B2e KILLED** (scorecard S10, MCE convergence). C3 and C5 in S3 are void.

## 6. S3.0 [stated]

B0 + A1b: x_TOT +0.2964, x_GOV +0.3742 %/q; NFA after +4.2 / +4.7. Recorded; not used, because S3 is redesigned (above).

## 7. Addendum, the principal's question: "how can a permanent trade-off exist in an inflation-targeting central bank?" [inferred]

It cannot, and the inconsistency is in the RULE, not the wage law.
- Anchoring 72 % of wage expectations on the target is rational only if the bank delivers the target in the long run. In this model, by
  §1's slope, inflation at target implies a zero unemployment gap, so a bank that hits its target also closes internal balance. The
  trade-off is never realised under a credible inflation targeter.
- The rule does not deliver the target: it has a fixed neutral rate and no integral, so a shock that changes the equilibrium real rate
  leaves a steady-state inflation gap (the misspecified-r* result, magnified by the long-run coefficient 1.019). The standing unemployment
  gap is that error seen through the wage law.
- Making the wage law vertical instead would be wrong under a credible target, and with this rule it would explode (§3, x50).
- **The inflation-targeting fix is a rule that returns inflation to target in the long run: an integral on the inflation gap.** That is
  B1, tested alone in S2.1: it closed every demand arm, WDR and HH included, with no per-shock calibration. It failed only on settling,
  with NFA still moving at Q400 (+15 to +18 % of quarterly GDP), which is the missing external anchor, not the rule.

**Correction to §4.** §4 called A1 "backwards". That holds for a perfect-capital-mobility economy (Murphy, AUS-M: strong long-rate UIP
pins r to the world rate plus a premium). This model's gap law carries a weak UIP term (0.0185, `:2675`), so the domestic real rate and
the real exchange rate are separate long-run prices here. With an inflation-targeting rule pinning the first, the external anchor belongs
in the second: A1, as S1 and S2.0 tested it. The next test is therefore **B1 + A1c**, the inflation-targeting closure, on ABL1 (legs on)
and B0.
