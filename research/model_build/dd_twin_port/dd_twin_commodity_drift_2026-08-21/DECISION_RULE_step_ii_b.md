# DECISION RULE — step (ii) part b: the NOMINAL CHAIN behind the S_GAP drift, and the WDR window

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: a1f9f31c (WORKING TREE DIRTY) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-21 -->

Written BEFORE the extended `trade_drift_probe` stages run; not edited after. Part a
(`DECISION_RULE_step_ii.md`) measured: C fires — `AU_S_GAP` drifts **−19.8 %/q** on the
trend-ON baseline and carries the largest pathological share (+0.171) of the import
target's excess drift; the output gap carries +0.101 (my PM "≥ half" prediction was
**REFUTED** and is recorded); the index share is benign GDP-tracking (and part a's B
signature was a RULE DEFECT — written on the total instead of the excess-over-GDP, so it
fires on a healthy index; recorded, not re-scored). Exports are their own economics (PX
held, WDR share 1.08).

## Part b measures two things, predictions first

**STAGE 2 — the chain.** A drifting `AU_S_GAP` cannot be primitive: its law is
`S_GAP = au_s_rho·S_GAP(-1) − au_s_uip·I10Y_GAP` with `au_s_rho` = 0.942 **< 1**, so a
sustained linear drift `c` requires the RATE GAP itself to drift:
`d(I10Y_GAP) = (1−au_s_rho)·|c|/au_s_uip ≈ 0.058×0.198/0.340 ≈ +0.0338 %/q — every
quarter, forever.` Predictions, written before measuring:

* P1 — quarterly inflation `100·dlog(AU_PQ)` is ACCELERATING on the trend-ON baseline
  (its own drift > 0), and `AU_PI_GAP` and `AU_I_GAP` drift upward: the S_GAP drift is
  the UIP discounting of an ever-rising rate gap, not an FX-block defect.
* P2 — the acceleration's real-side root is the drifting output gap: `AU_U_GAP` drifts
  negative (Okun off the +0.118 %/q Y_GAP drift), the wage Phillips leg turns that into
  accelerating wage growth, prices follow. So **A (potential/actual coherence) is the
  ROOT even though C fired bigger by direct contribution** — the causal order is
  Y_GAP → U_GAP → wages → prices → Taylor → I10Y → S_GAP.
* P3 — arithmetic check: measured `d(AU_I10Y_GAP)` lands within a factor ~1.5 of the
  +0.0338 %/q the S_GAP law implies (the equation makes it an identity on average; the
  informative part is the SIGN and ORDER).

**STAGE 3 — the WDR window, sensitivity only, NO shipped change.** `AU_WDR_L` is
extrapolated at its full-sample drift 1.09 %/q over a history whose halves are 1.40 /
0.74 — the same average-across-regimes defect class ITEM 2 fixed for `AU_EFF_L`, but
WDR has NO declared break structure, so a terminal-segment derivation does not exist
and any window is a soft calibration. The probe re-simulates the trend-ON baseline
with WDR at its SECOND-HALF drift (derived in-probe from the same history) and reports
the same objects. Prediction: the X and M target drifts fall by ≈ their WDR loadings ×
(g_full − g_half), the Y_GAP drift narrows, and the S_GAP drift shrinks toward zero
DIRECTIONALLY; no magnitudes are registered. ⚠ **The window choice is flagged for the
principal with this measurement attached — it is NOT ruled here**: unlike EFF's step
function, there is no derivable terminal regime, so this is a calibration that the
delegation ("implement what you recommend") does not obviously cover, and the twin's
"drifts derived from own history, never typed" doctrine gives no unique answer.

## The rule

* STAGE 2 confirms the chain if P1 holds (inflation acceleration > 0) AND the I10Y
  drift has the implied sign/order (P3). If inflation is NOT accelerating, the chain
  story is refuted and the S_GAP drift needs a different explanation — stop and
  attribute before any further move.
* STAGE 3 is reported either way; it walls nothing and changes nothing shipped.
* VOID if the baseline stops solving or part a's controls fail on the re-run.
