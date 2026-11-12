<!-- model-sha1: dc34e94152285e0c0940b5746aded6afda3c6421 | repo-head: 8552556 | flags:  | written: 2026-11-11 -->
# AUSPAC model dynamics: second review (2026-11-11)

This follows `REVIEW_AND_FIX_PLAN.md` in this folder (the first review, 2026-11-10) and scores it against the model as it now
stands: joint blob `dc34e9415228`, full landing battery B2L1, register §1.-1168. Scope is unchanged: model dynamics, not forecasting
and not optimal control. Responses are quoted as R0 / MCE / HY. The comparison record is REL1 (joint `752ad7b0a138`), the last
record with a complete class table before this work. Nothing is committed.

Evidence tags: `[stated]` read from a report or the code, `[inferred]` reasoned from them, `[not verified]` neither.

## 1. Verdict

The model is measurably better on the three things the first review ranked highest for an Australian model, and it has one new
long-run defect that I could bound but not attribute.

- **A commodity boom now raises household spending in every regime.** Permanent +10 %: consumption +0.34 / +0.45 / +0.33 %
  (was +0.08 / +0.31 / +0.07). It is still contractionary for a year (GDP −0.19 / −0.14 / −0.18 % at Q4) before rising to about
  +0.5 %.
- **The backward regime now agrees with the forward regimes on the sign of the exchange rate and the long rate** after demand
  and fiscal shocks. It still disagrees after a cost-push shock, where the forward regimes have changed sign instead (§3, N2).
- **A cost-push shock now raises unemployment** (+0.04 / +0.06 / +0.04 pp; was −0.26 / −0.30 / −0.25).
- **The model was put back on a full battery** for the first time since 7 November: all forward walls pass, the scoreboard reads
  `NO KILL`, and the guard sweep is 43 of 44.

What it cost, all disclosed (line 67 of `auspac/scenario/DISCLOSURES.txt`):

- Unemployment per +100 bp fell to +0.063 / +0.105 / +0.067 pp, below the comparator band 0.11–0.22 in all three regimes. It was
  already below in R0 and HY (+0.088, +0.090).
- The real wage ends 0.05–0.06 % low on the two supply arms in R0 and HY (tolerance 0.05): 14 long-run rows pinned open.
- After a temporary inflation-target shock the MCE output gap is +0.012 pp at Q200 and still rising (§3, N1).

Most of the structural plan is not done. Mining investment is still a flow target, the farm account is still open, 35 % of heads
still jump with labour supply, the hours target still reads the aggregate gap, and no rule coefficient is an Australian estimate.
§5 re-orders what remains.

## 2. What changed, by finding

Status against B2L1. "Fixed" means the measured symptom is gone; "partly" means the symptom moved the right way and the cause
stands.

### 2.1 Harness and numerics

| id | first-review finding | status | evidence |
|---|---|---|---|
| H1, H3 | compiled model had no IRFs; forward walls last run 7 November | **fixed** | B2L1: D1, D2′, D3, D4, D5 pass; PF gates, W3e, exhibits re-run `[stated]` |
| H2 | scoreboard accepted a truncated class table | **fixed** | token matched at a line start, self-test 27 of 27 `[stated]` |
| H4 | MCE no-shock path bent at the scoring horizon | **partly** | terminal now derived at 2T. MCE unemployment gap −0.125 pp at Q100, −0.158 at Q200 (was −0.11, −1.03); exchange-rate gap −0.07, −0.46 %. R0 and HY close (−0.0004, +0.00002 pp). The MCE baseline still does not settle `[stated, recal.out]` |
| H5 | light battery let a lost sign land | **partly** | `run_light.sh` now stops on a D3 kill; the 40 failing long-run rows each carry an owner in `lr_pin.txt` |
| H6 | pilot's PARITY 2 wall failure unread | open | mining investment unchanged (A3) |
| H7 | no system-level stability check | open | row 0.5 not built |
| H8 | terminal fixed-point exhaustion unread | open | row 0.3 not built |
| H9 | no arm shocks a realised commodity price | **partly** | the class arm `eps_tot_perm` is now a realised permanent rise. Still no farm-supply, mining-supply or export-deflator arm |
| H10, H11 | stale wedge measurements; hygiene | open | |

### 2.2 The Australian structure

| id | finding | status | evidence |
|---|---|---|---|
| A1 | commodity price levels inconsistent across the nominal layer | **fixed** | row 1.1: a one-quarter +10 % impulse leaves nominal mining VA −0.1 % at Q200 (was +21 %) `[stated, plan §8]` |
| A2 | commodity boom contractionary and consumption-neutral in R0 | **partly** | consumption +0.34 / +0.45 / +0.33 %; GDP still −0.19 / −0.14 / −0.18 % at Q4; unemployment +0.06 / +0.10 / +0.06 pp. CPI now falls first (−0.19 / −0.17 / −0.18 pp year-ended) because the appreciation (−2.2 / −2.5 / −2.5 %) arrives with the price rise. Long-run GDP +0.53 / +0.48 / +0.51 %, further above the band 0.33–0.35 |
| A3 | mining investment a flow target, all ported | open | row 1.5 not done |
| A4 | non-resource exports count the exchange rate twice | **partly** | short-run term off (`au_x_fx = 0`). Exports after a 10 % appreciation −2.11 / −2.06 / −2.07 % (was −3.19 / −3.03 / −3.09), now just short of the band −3.55..−2.25. No Australian estimate yet (row 1.7b) |
| A5 | farm account not closed | open | row 1.6 not done |
| A6 | external accounts detached from the nominal layer | open | |
| A7, A8, A9 | launch holds; CPI vs VA price conversion; import-price overshoot | open | |
| A10 | world demand +1 % lowers R0 GDP | open, slightly worse | R0 GDP −0.051 % at Q200 (was −0.036); business investment −0.10 % in all three |

### 2.3 Consistency between the regimes

| id | finding | status | evidence |
|---|---|---|---|
| E1 | R0 long rate and exchange rate blind to the rule's response | **fixed for demand shocks** | R0 real exchange rate after a government shock −0.25 (was +0.06) against −0.35 / −0.28; after a consumption shock −0.18 (was +0.06) against −0.16 / −0.15. R0 10-year after a government shock +0.06 (was +0.00) against +0.14 / +0.11 — the sign agrees, the size is still half |
| E2 | R0 and HY business investment respond to the rate through a law MCE lacks | **partly** | per +100 bp: −0.85 / −0.42 / −0.85 % (MCE was −0.29). The gap is 2× rather than 2.8×. MCE is now outside the band −3.3..−0.67 by less |
| E3 | long-run consumption depends on the regime | open | commodity arm +0.34 / +0.45 / +0.33 % |
| E4 | dwelling host still `kind ll` | open | not measured |
| E5–E8 | growth neutrality at host drifts; smaller items | open | |

### 2.4 Labour, wages and prices

| id | finding | status | evidence |
|---|---|---|---|
| L1 | hiring target reads a markup move as a real-wage move | **fixed by switching the leg off** | `au_n_rw = 0`. Cost-push unemployment +0.037 / +0.056 / +0.039 pp. This removes factor-price substitution from hiring altogether; the designed replacement (a relative factor-price leg) is not built |
| L2 | market hours read the aggregate gap | open | row 3.1 rejected at Tier D and blocked by the anchor at `build_joint_mce.m:395` |
| L3 | 35 % of heads jump with labour supply | open | row 3.3 |
| L4 | hours speed 0.5034 against a native 0.167 | open | the native speed was tried at Tier D and rejected (the slow-correction class of ruling R378) |
| L5–L9 | wage slope form; nominal anchor; smaller items | open | |

### 2.5 Demand, policy, fiscal

| id | finding | status | evidence |
|---|---|---|---|
| D1–D4 | consumption real rate, level gap term, house prices, income proxy | open | |
| D5 | government spending crowds consumption in | open | +0.35 / +0.28 / +0.34 % against a band −0.75..−0.24 |
| P1–P5 | rule not estimated; no closure of permanent demand; stacked stabilisers; credit plumbing; government speed | open | P4 partly: the user cost now reads a quarter of the cash rate |

## 3. New findings

**N1 (Major, bounded, not attributed). A temporary inflation-target shock leaves the MCE economy off its path.** At Q100 / Q160 /
Q200 the MCE output gap is +0.0086 / +0.0104 / +0.0119 pp against a tolerance of 0.01, and rising. At REL1 it was +0.0053 /
+0.0019 / +0.0018 `[stated, lr_neutrality_report.txt and the REL1 copy]`. What moves with it in the same report: the government
wealth gap (+0.009 → +0.053 % of GDP, rising), household consumption (+0.054 %), imports (+0.040 %), the real exchange rate
(−0.013 %). R0 and HY show the same government-wealth drift at half the size (+0.024, +0.019) and stay inside tolerance. So the
row is a fiscal position that does not return after a price-level shift, feeding household spending `[inferred]`.

A strip in the dev workspace (MCE only, this one arm, T = 200; `evidence/mce_strip/`) rules out five candidates. The MCE output
gap at Q200 `[stated]`:

| variant | Q100 | Q160 | Q200 | government wealth gap at Q200 |
|---|---|---|---|---|
| control (the landed model, after recalibration) | +0.0082 | +0.0098 | +0.0111 | +0.049 |
| trading-gain switch back to 0 | +0.0087 | +0.0104 | +0.0118 | +0.053 |
| real-wage leg restored (−0.138) | +0.0130 | +0.0102 | +0.0108 | +0.045 |
| export exchange-rate term restored (0.10) | +0.0092 | +0.0106 | +0.0119 | +0.054 |
| user-cost cash-rate weight back to 0 | +0.0087 | +0.0104 | +0.0119 | +0.053 |
| the probe's old terminal convention (row 0.4 undone) | +0.0082 | +0.0099 | +0.0113 | +0.050 |

So it is a property of the model, not of the changed instrument, and none of rows 1.4, 3.2a, 1.7a or 4.4 causes it. Row 2.1
changes R0 only and row 1.0 changes a different arm `[inferred]`. What is left between REL1 and B2L1 is programme XD (export
deflators by type) and row 1.1 (the mining deflator, oil and fuel prices follow the observed commodity level). Both landed on
light batteries, which do not run the MCE long-run probe, so neither was ever read on this row. They are structural and cannot be
stripped by a parameter; attributing between them needs the two pre-change joints rebuilt in a clone (about an hour).
The size is small (a hundredth of a percentage point) but it is the one long-run row that is rising rather than converging.

**N2 (Major, read from peak and first-extremum statistics only). After a cost-push shock the forward regimes now disagree with R0 on the exchange
rate and the long rate.** Real exchange rate −0.25 / +0.10 / +0.09 % (was +0.17 / −0.31 / −0.27); 10-year yield +0.06 / −0.04 /
−0.04 pp (was +0.00 / +0.09 / +0.08). The policy rate rises about 0.30 pp in all three. The class table reports the largest
absolute move. Its first-extremum lines show all three regimes depreciating at Q1 (+0.09 / +0.05 / +0.05 %); R0 then appreciates
to −0.25 % at Q9 while MCE and HY keep depreciating to Q22. The forward 10-year is −0.02 pp at Q6 in MCE and −0.04 at Q13–Q14 in
both, with the policy rate up 0.30 pp at Q5 `[stated, class_table_report.txt]`. So forward markets price the later rate cuts more
heavily than the near-term rises, and R0's present value does not `[inferred]`. The full paths have not been read. It appeared with the real-wage leg
switched off, which also turned MCE dwelling investment from −0.73 to +0.58 %.

**N3 (Minor). Monetary transmission to unemployment is weak in every regime**, and this batch weakened it (the real-wage leg had
been adding to it). +0.063 / +0.105 / +0.067 pp per 100 bp against GDP −0.29 / −0.25 / −0.31 %: an Okun ratio near 0.2 in R0 and
HY. This is L2–L4 seen from the policy side.

**N4 (Minor). The supply arms' real wage ends low in R0 and HY** (−0.053..−0.061 %). At Tier D, restoring either the real-wage leg
or the trading-gain switch alone brings the row inside tolerance, so the two rows push it over jointly `[stated, ATT_*.out]`. An
import-volume residue of +0.013 % on the temporary inflation-target arm survived all four variants and is not attributed.

## 4. What the evidence cannot say

- The full battery did not recalibrate; the recalibration was run afterwards (`evidence/recal.out`). The class table and long-run
  report on disk are from before it. The strip's control run, made after it, gives +0.0111 pp where the record gives +0.0119, so
  the difference is small but not zero.
- The paper (`documentation/rdp/`) prose has not been touched. Its generated tables are current.
- The ten phase-close scenario specs (band twins and optimal control) carry 50 of 67 disclosure lines and have not been re-run.
- None of the block-level estimates was re-run for this batch other than through the battery's pilot. Every change is a
  calibration or a wiring change, not a new estimate.
- The rulings-index generator printed `not found: [7, 16, 186, 187, 188, 262, 263]`. Not investigated.

## 5. What to do next, in order

1. **Attribute N1.** It is the one row that got worse and is still moving.
2. **Read the cost-push paths (N2)** in MCE and HY, quarter by quarter, before anything else is built on the real-wage switch.
3. **Replace the switched-off real-wage leg with a relative factor-price leg (L1 design)**, then rows 3.1 and 3.3 together in
   `apply_live_n_target.m` and the MCE builder. This is where unemployment's weak response to policy (N3) is decided.
4. **Mining investment as a stock adjustment (row 1.5)** and **the farm account (row 1.6)**. These are the two Australian-structure
   rows left, and both need block re-estimation.
5. **An Australian estimate for non-resource exports (row 1.7b)**, now that the double count is gone and the response sits just
   outside the band.
6. **The rule and fiscal closure (rows 5.1–5.3).** These touch closed ruling R321 and are yours to reopen.
7. Row 0.5 (a system-level root check), the phase-close specs, and the paper prose.

## 6. Decisions I took under your delegation that you may want to reverse

- **Insulated belief VAR (a closed item in CLAUDE.md), reopened in part by row 2.1.** R0's two financial present values now read
  the live policy-rate gap. The belief states themselves are untouched.
- **`au_c_tg = 1`**, reversing row CT's switch (R404), with `au_c_tgm = 0`.
- **`au_n_rw = 0`**, against an estimate of −0.138. This is "calibrate where the estimate identifies the wrong object" and it is
  disclosed, but it is a switch-off, not a design.
- **`au_rkb_wcash = 0.25`**, a calibration with no estimate behind it.
- **The frozen parity record was re-frozen** under §1.-1168 after reading its drift.
- **38 new long-run rows were pinned open** with owners rather than fixed.

## 7. Update, 2026-11-11 evening (register §1.-1169; full battery C1F1, joint c205e51295eb)

The four items of §5 were worked in order. This section updates the findings above; the text above is the record at joint dc34e9415228.

- **N1 (rising MCE output gap after an inflation-anchor shock): attributed and fixed.** It was programme XD: the typed export-deflator drivers converted foreign prices at the CPI level. Row XP converts at the market VA price. The row is +0.002 pp at Q200 and settling in MCE `[stated: auspac/probes/lr_neutrality_report.txt, C1F1]`.
- **N2 (cost-push peak signs differ between R0 and MCE/HY): a disclosure, not a defect.** One path shape with a middle lobe of different size `[stated: Tier D path dump]`.
- **L1/L2 (hiring target): row 3.1 landed** (market output gap in the hours target). The factor-price leg was tested and rejected.
- **L4 (hours speed): row 3.4 landed as a calibration at 0.30.** The earlier rejection of slower speeds was read without re-minting the expectation weights and is void for R0. Unemployment per +100 bp is +0.081 / +0.154 / +0.087 pp (R0 / MCE / HY); R0 and HY are still below the class band 0.11..0.22.
- **L3 (sector heads jump): row 3.3 landed** (four-quarter average).
- **A3 (mining investment is a flow target): row 1.5 landed**, with the flow speed held at 0.03. The native fit rejects that hold and no shipped leg is significant conditional on it `[stated: auspac/blocks/mining_block_report.txt]`. The commodity-boom investment response now has a hump (+2.32 % at Q28 in R0, then lower).
- **Farm account: row 1.6 landed** (farm VA price follows the farm export deflator at a calibrated 0.70). Its effect was not read in isolation `[assumed-absent: no farm arm in the class table]`.

Still open after this batch: the policy rate and CPI move against the class sign after a realised commodity rise; R0 and HY monetary unemployment is below the band; the MCE unemployment response per unit of GDP (about 0.65) is above R0's and HY's (about 0.3); row 1.7b; the rule and the fiscal closure (the principal's).
