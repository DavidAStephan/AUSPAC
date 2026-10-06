# N2.2 scoping: the LR3 slow mode vs the capital-gap feedback λ_kacc (MEASUREMENT ONLY; nothing landed)

`n22_scope.sh`, 2026-09-25 night. For each λ_kacc (production's calibrated 0.05; tried 0.10, 0.20, 0.40), `business_inv.m` was edited
temporarily and the chain pilot → calibration → mini ran on arms eps_pibar_au, eps_pop_bar_B and eps_i (T = 200, all three regimes). The
tree was restored after each point; the record (16dac6acf252) is untouched.

| λ_kacc | failing rows on the 3 arms (record 19) | healed | new |
|---|---|---|---|
| 0.05 (record) | 19 | — | — |
| 0.10 | 13 | 7 | 0 (R0 AU_IB flips but is pinned OPEN on the record) |
| 0.20 | 9 | 11 | 0 (same) |
| 0.40 | **4** | **15** | **0** |

At 0.40 the four rows left are **eps_i NFA/GDP (MCE +0.169, HY +0.136)**, the external mode, and **eps_pibar_au AU_G (MCE −0.021,
HY −0.028)**. LR1 (eps_pop_bar_B) passes at every point.

**Reading.** The capital family of the D0 exit (business capital → potential → G/IG/YSTAR/YER) is governed by the capital-gap feedback.
The response is monotone, and a large enough speed clears it without a new failure on these arms. **λ_kacc is CALIBRATED in production**
(`au_pac.mod:1254`; rationale "AU data weakly identifies the speed", right-signed but insignificant), so re-calibrating it is permitted by
the coefficient policy. **But the value must come from a source** (PEER-A's a4 Tobin-Q speed, a class model, or an AU estimate with a
prior), not from the wall. 0.40 is 8× production's and implies a capital half-life of about a year. Choosing it because it passes would be
tuning to the test. What remains after it is the external (NFA) mode, a separate lever (au_theta_nfa 0.025, production's; half-life
~27 q against FR-BDF's ~50, N2.2m).

**The row this licenses (for the principal):** N2.2n — re-calibrate λ_kacc to a SOURCED value, pre-registered on the eps_pibar_au family,
with the full battery. D2/D3 business-investment cells will move on every arm, so R97's per-phase battery is not enough for this one.
