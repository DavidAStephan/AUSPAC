<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 4875e556 | batteries of record: L86R (full) + L87I (class-table leg) | written: 2026-09-14 -->
# THE dd-TWIN THREE-REGIME PRODUCTION-READY DECLARATION — v2 (ledger row 12.3)

## ⛔ VERDICT: NOT DECLARED. Five of the six D-lines hold; the exit test (D2) is not met and, as written, cannot be met.

Supersedes `research/model_build/dd_twin_port/overnight_2026-08-31/PRODUCTION_READY_DECLARATION.md` (v1, single-regime, parity-to-production criterion) for the
three-regime programme of `research/model_build/dd_twin_port/WORKFLOW_dd_twin_THREE_REGIME_PRODUCTION_2026-09-12.md`. Taken under the principal's 2026-09-14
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


---

## ⚖ AMENDMENT 3 — 2026-09-15: the full-MCE programme (rows 7.5(i), 10.4, 10.2) on battery `L92R` (register §1.-437, §1.-438)

**Brief:** make the MCE column carry every expectation object production's REGIME=1 runs forward, or disclose, with a measured cause, which
cannot be carried and why.

### What the MCE column carries, object by object (read from the compiled `consumption_joint_mce.mod`)

| production REGIME=1 forward object | twin MCE of record (`L92R`) | if not carried: measured cause |
|---|---|---|
| six PAC hosts (m=1, `PE_MCE_*`) | ✅ forward | — |
| permanent income `pv_yh` | ✅ forward (row 10.1) | — |
| 10-year rate `pv_i` (Form A, 40q EH) | ⛔ perceived law (fin-OFF) | Carried at `L92A`, every wall passes (W1 1.2e-13, W3e True, E2/E3, the 10-y impact declines with k). **D2′ fails on one cell**: MCE `eps_tot_perm/gdp_pct` +1.10, 3.15× the far edge. Measured (FIN on vs off): the twin's policy rate parks **lower** after a permanent terms-of-trade gain in both builds, and Form A correctly prices that path into investment and consumption. Owner: **row 11.20**. |
| forward UIP `pv_i_uip` | ⛔ rides on FIN | same as the 10-year rate (row 9.2's rewrite runs in every FIN-ON build) |
| wage slack `pv_u_gap_mce` | ⛔ VAR literal | The parked-gap spiral is **solved** by R62 (slack referenced to the no-shock path; 2T CPI 0.73 %/q, all PF walls pass on scratch). But a tightening then **raises** the nominal wage level (+0.25 %), because the twin's monetary unemployment response (+0.05 pp, then an undershoot of ~30 quarters; production R1 +0.29 pp) makes the forward PV net negative. Owner: **rows 11.1/11.18** (labour response). |
| `pv_r_lh_gap`, term premium, foreign block | not needed (`alpha_c_r = 0`) / exogenous (device C) | — |

### The D-lines on `L92R` (row 7.5(i) landed alone; 10.4 and 10.2 reverted)

| # | line | status |
|---|---|---|
| D1 | every regime solves the 12-arm set | ✅ PASS |
| D2′ | plausibility | ✅ **PASS — 0 implausible** (at `L92A`, with FIN in MCE: 1) |
| D3 | class sign | ✅ PASS — 26 standing disagreements, all ratcheted (the same set as `L91A`; Amendment 2's "25" was a transcription slip) |
| D4 | anticipation / ordering | ✅ PASS on the E2/E3 walls (consumption anticipation E3c). ⚠ **The live 10-y anticipation flag reads `false` in the MCE of record** (perceived-law 10-y; `true` at `L92A`). The scoreboard had been printing a typed 2026-08-22 number as "measured"; now fixed to read the live flag (§1.-438) |
| D5 | correctness walls | ✅ PASS — PILOT, BGP, W2/W3a–c, **W3e True**, E2/E3, TIER 1 in all three exhibits |
| D6 | disclosure | ✅ class count R0 20, MCE 17, HY 15 of 40; RDP table regenerated (TT PASS) and its S11 paragraph updated to R58 and to the MCE column's content |

### ✅ VERDICT: THE DECLARATION STANDS (R58), AND THE FULL-MCE BRIEF IS MET IN PART, WITH MEASURED CAUSES FOR THE REST
- **Landed: row 7.5(i).** The lead-auxiliary terminal is a solved fixed point, so any FIN-ON build — HY today, the MCE whenever FIN returns — no
  longer depends on the guess.
  - HY's Q200 terminal artefact is now an interior phase property.
  - rb3a's FIN-ON horizon leg (LEG C) passes for the first time (3.4e-04 against 1e-03).
- **Not landed, and why:** the forward 10-year rate / forward UIP (row 11.20) and forward wage slack (rows 11.1/11.18).
  - In both cases the harness and the port are now sound, and the forward object faithfully exposes a twin response that is wrong upstream.
  - Carrying them before those rows land would trade a disclosed deviation for an implausible response.
- ⚠ **The brief's MCE exit clause "E2/E3 anticipation (both the 10-y and FX impacts decline with k)" is met only with FIN on (`L92A`), not in
  the MCE of record.**
- **Not done:** the optional MCE uniqueness/determinacy check (item 5 of the brief), because items 2–3 did not land.

**Sealed at this state:** Check W re-frozen on `L92R` (`--refreeze`, §1.-438). **The human commits.**


---

## ✅ AMENDMENT 4 — 2026-09-15: the MCE column runs the 10-year rate and UIP forward, on battery `L94A` (register §1.-439, §1.-440)

Supersedes Amendment 3's table for the rows it changes. Rows 3.5 (+3.5m), 11.24 and 10.4 landed on top of 7.5(i).

| production REGIME=1 forward object | twin MCE of record (`L94A`) | if not carried: measured cause |
|---|---|---|
| six PAC hosts (m=1) | ✅ forward | — |
| permanent income `pv_yh` | ✅ forward | — |
| **10-year rate `pv_i` (Form A, 40q EH)** | ✅ **forward** (row 10.4) | — |
| **forward UIP `pv_i_uip`** | ✅ **forward** (rides on FIN) | — |
| wage slack `pv_u_gap_mce` | ⛔ VAR literal | The spiral is solved (R62), but carrying the object needs production's live employment target: the twin's MCE Okun ratio is 0.11 against production's 0.48. That target restores the unemployment scale (+0.291 vs production +0.288) but makes a transitory shock diverge through a live-target × Taylor-unemployment loop (W2 fails). Owner: **row 11.25**. |
| term premium, foreign block, `pv_r_lh_gap` | exogenous / VAR (device C) / not needed | — |

| # | line | status on `L94A` |
|---|---|---|
| D1 | solves | ✅ PASS |
| D2′ | plausibility | ✅ PASS — 0 implausible |
| D3 | class sign | ✅ PASS — 26 standing, all ratcheted |
| D4 | anticipation / ordering | ✅ PASS — **live 10-y anticipation `true` in the MCE of record**; HY outside the R0/MCE bracket, disclosed |
| D5 | correctness walls | ✅ PASS — PILOT, BGP, W1 1.8e-13, W2, W3a–c, W3e True, E2/E3, TIER 1 in all three exhibits |
| D6 | disclosure | ✅ class count R0 21, MCE 16, HY 18 of 40; RDP table regenerated and guarded |

### ✅ VERDICT: DECLARED (R58), WITH THE MCE COLUMN FORWARD ON EVERY PRODUCTION REGIME=1 OBJECT EXCEPT WAGE SLACK
The brief's MCE exit clauses hold in the model of record:
- W3e True and W1 1.8e-13;
- E2/E3 ALL WALLS PASS, with the 10-year impact declining in the announcement horizon;
- D1–D5 PASS in all three regimes.

The one production forward object not carried is wage slack, with its blocker measured to a named loop.

**Sealed at this state:** Check W re-frozen on `L94A`. **The human commits.**


---

## ✅⭐⭐⭐ AMENDMENT 5 — 2026-09-16: THE MCE COLUMN NOW RUNS **EVERY** PRODUCTION `REGIME=1` OBJECT FORWARD, WAGE SLACK INCLUDED — battery `L96B` (register §1.-445, §1.-446, §1.-447)

Supersedes Amendment 4's table in full. Rows 11.26 and 11.27 landed on `L95C` (§1.-445); rows 10.2 / 10.0c / 10.2m landed on `L96B` (§1.-447), on top of 7.5(i) + 3.5 + 11.24 + 10.4.

**This amendment retires the brief's one outstanding goal.** The brief set a single test — *the MCE build runs forward every expectation object production's `REGIME=1` runs forward*. As of `L96B` there is no such object the twin holds on the VAR.

| production REGIME=1 forward object | twin MCE of record (`L96B`) | how it is carried |
|---|---|---|
| six PAC hosts (m=1) | ✅ forward | unchanged |
| permanent income `pv_yh` | ✅ forward | row 10.1 (`L84A`) |
| 10-year rate `pv_i` (Form A, 40q EH) | ✅ forward | row 10.4 (`L94A`) |
| forward UIP `pv_i_uip` | ✅ forward | rides on FIN (`L94A`) |
| **wage slack `pv_u_gap_mce`** | ✅ **forward** (rows 10.2 + 10.2m + 10.0c, `L96B`) | `AU_PV_U = (1-β_w)·(au_pvu_live·(AU_U_GAP − X_AU_UREF)/100 − AU_PV_ANCHOR_U) + β_w·AU_PV_U(+1)`, β_w = 0.98, verified in the compiled `consumption_joint_mce.mod`. Slack is **referenced to the drive-OFF no-shock path** (`pf_uref_twin.m`), so the parked baseline gap contributes zero and R62's nominal spiral cannot start; the **live employment target** `AU_N_HAT` rides with it at production's market-employment share 0.644 (READ); the terminal is 10.0c's secant. |
| term premium, foreign block, `pv_r_lh_gap` | exogenous / VAR (device C) / not needed | unchanged |

| # | line | status on `L96B` |
|---|---|---|
| D1 | solves | ✅ PASS — no new regime refusal |
| D2′ | plausibility | ✅ PASS — **0 implausible** (cell, regime) instances |
| D3 | class sign | ✅ PASS — **22 standing, 6 REGAINED** (MCE `eps_g`/exports, `eps_g`/policy, `eps_g`/u-gap, `eps_g`/u-rate, `eps_s`/policy, `eps_s`/u-rate); two legs re-enter R59-IMMATERIAL |
| D4 | anticipation / ordering | ✅ PASS — live computed 10-y anticipation `true`; HY outside the R0/MCE bracket, disclosed |
| D5 | correctness walls | ✅ PASS — PILOT, BGP (0.013 / 0.022 / 0.020 %/q), **W1 1.748e-13**, W2, W3a–c, **W3e True**, E2/E3 ALL WALLS PASS, TIER 1 in all three exhibits |
| D6 | disclosure | ✅ class count R0 21, **MCE 19** (was 16), HY 18 of 40; RDP table regenerated and guarded (Check TT PASS) |

**The change is regime-local, and that is measured, not asserted.** Class-table diff `L96B` vs `L95C`: **R0 changed 0 cells, HY changed 0 cells, MCE changed 40.** The cell the row exists for — MCE `eps_i` unemployment — reads **+0.1860, INSIDE** its 0.11..0.22 band; the MCE Okun collapse recorded in Amendment 4 (ratio 0.11 against production's 0.48) is gone.

**Two constraints the brief imposed, both honoured:** the `theta_dem` lock is untouched and R0's `res_carry` is untouched — **no assignment to either changed** in the diff. (The name `au_theta_dem` does appear twice, both benign and checked: it rides along in the long `parameters ... ;` declaration line that row 11.27 edited to insert `au_ces_kl0_nm`, and the gate report re-prints the `theta_dem leg (LOCKED at 0)` row's `-0.000e+00` as `0.000e+00`.) The parked baseline gap was neutralised by *referencing* the slack, not by moving a coefficient, a lock or a wall.

### ✅ VERDICT: DECLARED (R58), WITH THE MCE COLUMN FORWARD ON **EVERY** PRODUCTION `REGIME=1` OBJECT

⚠ **What this verdict does NOT say.** "Forward on every object" is a **wiring** claim, verified in the compiled `.mod` and in the walls — it is not a claim that the MCE column is *right*. Two disclosures stand, unchanged in kind by this amendment:
- **D2's class-count target is still not met in any regime.** ⚖ Amended the same day by **ruling R64 (§1.-448)**: the exit test is now the **conditional count D2c**, over the cells the twin can OWN — **R0 21/28 = 75.0 %, MCE 19/30 = 63.3 %, HY 18/29 = 62.1 %** — because 33 of the 52 OUTSIDE instances are `INHERITED`, cells production is outside too, on the same side of the same band, movable only by breaking the port. The raw count (R0 52.5 %, MCE 47.5 %, HY 45.0 %) is kept, printed, ratcheted and disclosed. ⛔ **D2c is NOT met either**, so this is a reachable open target replacing an unreachable one, not an exit the twin had not earned. It remains the largest open question about the twin, and R64 gives it a bounded worklist for the first time (29 twin-own instances; dominant cluster `eps_g`, 12 of them, ledger rows 3.6 and 12.7).
- **D4's HY reading still sits outside the R0/MCE bracket.**

**Sealed at this state:** Check W re-frozen on `L96B` (11 reports, `--refreeze`, §1.-447). Checks Z (54) and Q (30 hard-stale) are unchanged from `L95C` — the standing by-design pair. **The human commits.**
