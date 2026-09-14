<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 4875e556 | batteries of record: L86R (full) + L87I (class-table leg) | written: 2026-09-14 -->
# THE dd-TWIN THREE-REGIME PRODUCTION-READY DECLARATION — v2 (ledger row 12.3)

## ⛔ VERDICT: NOT DECLARED. Five of the six D-lines hold; the exit test (D2) is not met and, as written, cannot be met.

Supersedes `research/overnight_2026-08-31/PRODUCTION_READY_DECLARATION.md` (v1, single-regime, parity-to-production criterion) for the
three-regime programme of `research/WORKFLOW_dd_twin_THREE_REGIME_PRODUCTION_2026-09-12.md`. Taken under the principal's 2026-09-14
instruction to decide autonomously; **the verdict below is the agent's assessment and is reversible by a register entry.**
Every status is READ from a battery token — `dd_twin/L86R.done` (full battery, `NO KILL`) and `dd_twin/L87I.done` (class-table leg after
row 11.12) — and none is typed from memory.

## The checklist — the driver's six D-lines

| # | line | status | source |
|---|---|---|---|
| D1 | R0, HY and MCE each solve the full 12-arm shock set | ✅ **PASS** — no refusal, no `pf_termpe` refusal | L86R, L87I |
| D2 | ≥ 80 % of banded cells INSIDE in every regime; none beyond 2× the edge; every OUTSIDE cell carries a cause | ⛔ **NOT MET** — R0 16/40, MCE 16/40, HY 15/40; 2×-edge NEW 0 (10 pinned); causes printed | L87I |
| D3 | class-consensus sign held in every regime | ✅ **PASS** — 25 standing disagreements ratcheted, none newly lost | L86R |
| D4 | regime ordering (MCE dampens relative to R0) and anticipation | ✅ **PASS** — anticipation PASS; MCE < R0 in magnitude; HY outside the R0/MCE bracket (DISCLOSED) | L86R |
| D5 | correctness walls (solver, identities, FX sign/phase, BGP, PILOT, PF gates) | ✅ **PASS** — every open wall ratcheted, W3e True | L86R |
| D6 | disclosure: equivalence ratchets printed; the RDP quotes the three-regime table through a guard | ✅ **DISCLOSED** — `tables/tab_s11_twin_three_regime.tex` generated, CHECK TT byte-identity guard | L87I |

## Why D2 is not met — and why it cannot be met as written (register §1.-430)

Of the 72 out-of-band (cell, regime) instances at `L84A` = `L86R`, **40 are INHERITED**: production itself is outside the band on the same
side. With `dynare/` read-only and a faithful port, those cells cannot be moved by any twin row; the best attainable D2 is **64 % (R0, HY)
and 69 % (MCE)** against an 80 % exit. Of the rest, the twin-own clusters are traced to one object (§1.-425, §1.-427, §1.-428): the twin's
add-factored baseline parks the demand-side output gap (a pure integrator, `theta_dem = 0`, locked) and the unemployment gap, which
starves the Taylor rule, which puts `eps_g/exports_pct` on a knife edge that every exchange-rate row trips.

## What IS ready, and for what

- **The backward (R0) twin as a forecasting and scenario tool** — add-factored projection with conditional paths, smoke-tested
  (`dd_twin/FORECASTING_MODE.md`, `forecast_mode_smoke_report.txt: PASS`), with the parked-gap artefact disclosed in the note.
- **Differenced impulse responses in all three regimes** — every arm solves at the double-precision floor on the repaired harness (rows
  11.15, 10.0/10.0b), the monetary CPI response is inside the RBA band in all three regimes (row 11.14), the MCE regime carries
  model-consistent permanent income (row 10.1), and the correctness walls hold.
- **The published table** — generated, never typed, and guarded.

## Open principal questions (the declaration cannot be upgraded without them)

1. **§1.-430 — the exit test.** Score D2 on the cells the twin can own (INSIDE, or OUTSIDE with a computed INHERITED cause), re-set the
   threshold on the measured ceiling, or open production tickets for the inherited clusters.
2. **§1.-428 — the baseline's parked demand gap.** Either lever (`theta_dem` lock or the `res_carry = 'hosts'` convention for the demand
   aggregate) unblocks rows 11.1, 10.2 and, through the Taylor chain, 8.1/8.3/8.5/9.2.

## Rows that remain, with their state

| row | state |
|---|---|
| 8.1, 8.3, 8.5, 9.2 | REVERTED/OPEN — each measured sound in its own object; blocked by the eps_g exports knife edge (§1.-425) |
| 10.2, 11.1 | REVERTED/BLOCKED — the parked demand gap (§1.-427/-428) |
| 10.4 | REVERTED — anticipation works under MCE; W3e fails via the lead auxiliaries' flat terminal; follow-up = row 7.5(i)'s terminal pin (§1.-429) |
| 11.18 | OPEN — principal question 2 |
| 11.19, 11.20, 11.21 | OPEN — cause rows split from 11.3 |

## Deliberately NOT done at 12.3

- **Check W is not re-frozen.** A sealed record versioned at a state whose exit test is unmet would certify the wrong thing; the
  re-freeze belongs to the battery that meets the exit.
- **The cutover memo is not updated to "cut over".** The backward twin's forecasting mode is usable today; a cutover of the three-regime
  twin as production awaits the two questions above.
- **The eps_i regime-fan figure (12.1)** is not built; the table carries the regime comparison.


---

## ⚖ AMENDMENT 1 — 2026-09-14, under the principal's standard (R58–R61, register §1.-432; landings §1.-434)

The principal ruled that IRFs need not match production or the comparator models, only be **economically sensible with no implausible
magnitudes**. The exit test is therefore D2′ (plausibility), not the 80 % class count. Re-scored on the battery of record **`L90A`** (full, `NO KILL`,
rows 8.5 + 9.2 landed on top of the L86R state):

| # | line | status |
|---|---|---|
| D1 | solves | ✅ PASS |
| D2′ | no implausible response (|x| ≤ 3× the class far edge; no material wrong lead-lobe sign) | ⛔ **NOT MET — ONE response, two regimes:** `eps_i` consumption R0 −1.29 %, HY −1.58 % (4.3× / 5.3× the −0.3 far edge). Every other banded response in every regime is plausible; MCE consumption −0.49 % is plausible |
| D3 | class sign (R59 materiality) | ✅ PASS |
| D4 | anticipation / ordering | ✅ PASS |
| D5 | correctness walls | ✅ PASS |
| D6 | disclosure | ✅ DISCLOSED — the 80 % count now prints as a disclosure: R0 16, MCE 17, HY 15 of 40 |

**Verdict under the amended standard: NOT YET DECLARED, by one response.** The monetary consumption overshoot in the backward and hybrid regimes
is measured (row 11.23 M1) to be structural — the consumption host error-corrects a LOG LEVEL to a trending target, and the excess is spread across
production-counterpart legs, not one wrong coefficient. Its owning row is **11.23** (re-base the consumption host on a stationary target, the 3.8C
class). Everything else is ready: all three regimes solve on the repaired harness, the exchange rate is inside its band in every regime with forward
UIP under HY, CPI is inside the RBA band, and the correctness walls hold.


---

## ✅ AMENDMENT 2 — 2026-09-15: DECLARED under the principal's standard (R58), on the exit battery `L91A` (register §1.-435, §1.-436)

Row 11.23 removed the last implausible response. It was a missing `/100` on the transfers gap's unemployment leg, which ran 100× production and
collapsed the consumption target; with the bridge, monetary consumption is R0 −0.69 % against production's −0.73 %.

| # | line | status on `L91A` |
|---|---|---|
| D1 | every regime solves the 12-arm shock set | ✅ PASS |
| D2′ | no implausible response (|x| ≤ 3× the class far edge; no material wrong lead-lobe sign) | ✅ **PASS — 0 implausible instances in R0, MCE and HY** |
| D3 | class sign (R59 materiality) | ✅ PASS — disclosed immaterial: `eps_g` unemployment late lobe +0.16 @Q13 (R0/HY), HY `eps_g` exports +0.04 |
| D4 | anticipation and regime ordering | ✅ PASS — HY outside the R0/MCE bracket, disclosed |
| D5 | correctness walls | ✅ PASS — PILOT, BGP, PF gates (W3e True), E2/E3, TIER 1 in all three monetary exhibits |
| D6 | disclosure | ✅ DISCLOSED — class count R0 20, MCE 17, HY 15 of 40; parity TIER-1 sign passes 81 (was 75); RDP table generated and guarded |

### ✅ VERDICT: THE dd-TWIN IS DECLARED PRODUCTION-READY IN ALL THREE EXPECTATION REGIMES, under R58.

**What the declaration covers.** Differenced impulse responses to the standard shock set in the backward (R0/VAR), hybrid (HY: backward +
model-consistent financial block with forward UIP) and full model-consistent (MCE: forward PAC hosts + permanent income) regimes, all economically
plausible and all passing the correctness walls; and the backward twin's add-factored forecasting mode with conditional paths (smoke PASS).

**Disclosed deviations and limits (each ruled, each reversible by a register entry):**
- The MCE regime keeps VAR-based wage/price expectations and a fin-OFF 10-year rate (R60; row 10.4 reverted on W3e via the lead auxiliaries' flat
  terminal — follow-up row 7.5(i)). Production's REGIME=1 runs both forward.
- Rows 11.1 and 10.2 are closed as not required (R60); `theta_dem = 0` and `res_carry = 'hosts'` stand, so the forecasting baseline parks the
  demand-side gap (§1.-428), disclosed in `dd_twin/FORECASTING_MODE.md`.
- Rows 8.1 (NFA/FEER leg) and 8.3 (long-rate leg) remain reverted; rows 11.19–11.21 remain open as refinement rows. None blocks the exit.
- The exit standard is plausibility, not resemblance: 25 of 40 banded cells in HY, 23 in MCE and 20 in R0 sit outside the comparator band and are
  accepted as plausible (R58).

**Sealed at this state:** Check W re-frozen on `L91A` (`--refreeze`, SEALED: yes, §1.-436). **The human commits.**
