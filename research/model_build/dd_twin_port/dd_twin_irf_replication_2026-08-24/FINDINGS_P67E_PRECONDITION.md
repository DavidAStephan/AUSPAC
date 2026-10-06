# FINDINGS — P67E's precondition, and why BOTH of its branches are refuted

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: 6bedf259de8e | repo-head: 976c1ede | flags: REGIME=0 | written: 2026-08-25 -->

**Driver `NEXT_SESSION_dd_twin_RATE_LEG.md` §3.2, STEP 2.** The driver's instruction was: *"Print
[the t-stat] FIRST, then choose between (a) trim the LR gain to production's 0.74936 and (b) pay it
STRUCTURALLY by porting the rest of the WACC. Pre-register which branch and why, with the t-stat in
hand."*

**The answer is NEITHER, and the reason is a measurement.** Nothing in the model changed.

## §1 THE PRECONDITION IS NOW MET — `financial.m` PRINTS THE STANDARD ERRORS

The precondition was real: `financial.m` estimated `au_rkb_i10y` by `dyn_ols` and reported the point
estimate with **no standard error**, so *"never impose a stylised fact against a SIGNIFICANT
estimate"* (CLAUDE.md, 2026-06-14) could not be applied to it by anybody. It now extracts them from
`oo_.ols.AU_RKB_GAP` — the same pattern `au_s_uip` already used twelve lines above, applied to the
coefficient that needed it — and prints them to stdout and to `financial_block_report.txt`:

```
au_rkb_i10y    = +0.7209358307   se 0.131341   t    +5.49   SIGNIFICANT at |t| >= 2
au_rkb_ar_L1   = +0.2328211852   se 0.085386   t    +2.73   SIGNIFICANT at |t| >= 2
LONG-RUN GAIN au_rkb_i10y/(1-au_rkb_ar_L1) = 0.939723
```

`PILOT GATE: ALL PASS`. Guards **V/T/X/L/R/S all PASS**.

## §2 ⛔ BRANCH (a) IS BLOCKED BY A HARD RULE — `t = +5.49`

Trimming the long-run gain from 0.939723 to production's 0.74936 is a **20 % cut to a coefficient
estimated at t = +5.49**. CLAUDE.md: *"Never impose a stylised fact against a significant estimate"*.
The driver's own escape hatch — *"legitimate … under the §1.-136 full-fidelity ruling (port
companions AND speeds, re-estimate LATER)"* — does not apply either, because §1.-136 licenses
porting **production's own object**, and §3 below shows 0.74936 is **not** production's counterpart
to this coefficient.

## §3 ⭑⭑⭑ THE 1.25× PREMISE IS AN OBJECT MISMATCH — THE §2(A) CLASS AGAIN

Production's user cost (`au_pac.mod:2774`) reads `wacc` at coefficient 1, and

```
wacc      = w_COE*i_COE + w_LB_firms*i_LB_firms + w_BBB*i_BBB          (au_pac.mod:2860)
i_COE     = omega_coe*i_au + (1-omega_coe)*i_10y + s_COE               (au_pac.mod:2851)
i_LB_firms= omega_lb *i_au + (1-omega_lb )*i_10y + s_LB_firms          (au_pac.mod:2854)
i_BBB     = omega_bbb*i_au + (1-omega_bbb)*i_10y + s_BBB               (au_pac.mod:2857)
```

so, DERIVED from `model_object.json` and never typed:

| | weight |
|---|---|
| `∂uc_k/∂i_10y` | **0.749360** |
| `∂uc_k/∂i_au` | **0.250640** |
| **total rate loading** | **1.000000** |

The twin's `AU_RKB_GAP` (`consumption_joint.mod:929`) is
`au_rkb_i10y*AU_I10Y_GAP + au_rkb_ar_L1*AU_RKB_GAP(-1) - au_rkb_fisher*(AU_PIBAR-au_pi_ss) + res`.
**It has no cash-rate leg at all.** Its single estimated 10y coefficient is the reduced form for
production's *two* rate legs.

⭑ **So the driver's "1.25× hot" compares the twin's TOTAL rate loading against production's
LONG-RATE COMPONENT ALONE.** The arithmetic is right and the object is wrong — which is precisely
the failure mode the driver's own §2(A) exists to prevent: *read the equation that defines what a
coefficient multiplies, on both sides*. Against production's **total** rate loading of 1.000000 the
twin's 0.939723 is **6 % SHORT**, not 25 % hot.

## §4 ⛔ AND BRANCH (b) IS REFUTED BY A MEASUREMENT ALREADY ON DISK

Branch (b) would add the missing legs. The cheapest correct form of it is production's own cash-rate
leg at 0.250640. **It would over-drive the user cost, because the twin's long rate is already too
responsive.** `parity/monetary_irf_report.txt` (tracked, WALL P13/COMPARATOR P14):

```
TWIN R0 term structure (AU_I10Y_GAP): peak +0.121351 %/q @Q1
                        against a certified      +0.0520  %/q @Q2      = 2.33x
```

The twin's long rate moves **2.33× production's** on the same 100bp tightening — and that report
already names the cause and it is not a coefficient: *"the EH mapping is IDENTICAL in both models …
the whole difference is PERCEIVED PERSISTENCE. Production's `pv_i` runs off the belief VAR at
`a1_i = 0.93`; the twin's runs off the realized TAYLOR RULE's own-lag persistence 0.9576.
Nothing structural is missing; a belief law is."*

**The two errors approximately cancel, and that is checkable without re-running production.** At Q1,
the twin's user-cost impact is `0.7209 × 0.121351 = 0.0875 %/q` — which the channel probe
independently confirms (`WALL R3 … Q1 +0.087487 %/q`). Production's, at Q1, is
`0.749360 × Δi_10y(Q1) + 0.250640 × 0.25`. Its certified `i_10y` *peaks* at +0.0520 @Q2, so
`Δi_10y(Q1) ∈ [0, 0.0520]` and therefore

```
production Δuc_k(Q1) ∈ [0.0627, 0.1017] %/q      twin = 0.0875 %/q  — INSIDE the interval
```

⭑ **The twin's impact user-cost response lies inside the range production's must lie in**, with no
estimate of production's Q1 value needed. `[stated]` — the bound is exact; only the position within
it is unknown. Adding a 0.250640 cash leg on top would take the twin to ≈0.150 %/q, **outside the
whole interval**. Trimming to 0.74936 would take it to ≈0.070, at the very bottom of it.

## §5 ⭑ WHAT CHANGED SINCE THE DRIVER WAS WRITTEN: THE CHANNEL SPLIT HAS INVERTED

`probes/rkb_channel_probe.m` re-run at the current bridge (its last run predates P67C):

| | old bridge (quoted in §1.-163) | **now** |
|---|---|---|
| user-cost share of the twin's `AU_IB_NM` policy-shock peak | 13.6 % | **53.50 %** |
| accelerator share | 87.0 % | **13.07 %** |

`WALL R1/R2/R3 all true`; negative control fires (`max|LEG1−LEG2| = 1.904`); mirror control fires
(`max|LEG1−LEG3| = 0.533`); parameter restoration asserted. **The rate channel is now the DOMINANT
channel into non-mining investment**, which is P67C's bridge fix showing up where it should.

⚠ **And it retires a number that is still being quoted.** §1.-163(3) reasons from *"`rkb_channel_probe`'s
measured 13.6 %/87.0 % split"*; §1.-163(5) already recorded that using it post-fix was P-C3's error.
It is now re-measured rather than re-reasoned. `parity/monetary_irf_report.txt`'s prose still says
*"about 14 %"* and is stale — flagged, not silently edited, because the generator writes it and the
next parity run will restate it.

## §6 ⛔ THE DECISION, AND THE SUCCESSOR IT NAMES

**P67E is NOT RUN, in either branch.** Neither operates on the object that is wrong:

- **(a)** trims a `t = +5.49` estimate to compensate for an error that is **upstream of it** — the
  textbook shape of tuning to a scoreboard, which §1.-164(4) already ruled against on this very
  coefficient's sibling.
- **(b)** adds rate loading on top of a long rate that is **already 2.33× too responsive**.

⭑ **THE MEASURED SUCCESSOR IS THE TERM STRUCTURE'S PERCEIVED PERSISTENCE, NOT THE WACC.** The
`eps_i` business-investment overshoot (1.2989× — cert −2.15677 @Q11, twin −2.80139 @Q10) sits
downstream of a long rate that is 2.33× hot, and `monetary_irf_report.txt` attributes that 2.33×
**entirely** to the belief/realized wedge. That is the same object §1.-162 STEP 2 called *"P67
BELIEF"* and the same §1.-79 wedge — **and its rule must still be re-derived from the compiled model
before it runs (§1.-160), because `DECISION_RULE_P67.md`'s §1 rests on §1.-149's falsified
attribution.**

⚠ **STATED LIMITS, so this is not read as more than it is.**
1. §4's cancellation is measured **at Q1 on the impact response only**. A user-cost path can have the
   right impact and the wrong shape, and nothing here tests the shape.
2. Production's own user-cost-vs-accelerator split is **`[assumed-absent]`** — production is
   READ-ONLY and never re-run, and the certified CSVs carry no `uc_k` or `i_10y` column. So the
   twin's 53.50 % is **not** compared with production's; it is compared with the twin's own past.
3. Nothing here says the twin's `eps_i` investment overshoot is fully explained. It says the two
   objects P67E proposed to move are the wrong ones, and names the object the evidence points to.
