# Programme CO: close out the dynamics review

<!-- model-sha1: a10fb0a316cfc105667be443bd15b695ed10731d | repo-head: 8552556 | flags:  | written: 2026-11-13 -->

Status: DESIGN, nothing run. Starts from the light record NTL2 (register §1.-1173). The source list is
`research/audits_reviews/dynamics_review_2026-11-10/REVIEW_AND_FIX_PLAN.md` section 8 and disclosure line 72.

## 1. What is left

| id | item | kind | source |
|---|---|---|---|
| CO0 | The forward walls, W3e, the full long-run probe and the sensitivity leg have not seen the five NTL2 changes | verification | §1.-1173, "NOT RUN" |
| CO1 | Two R0 long-run rows after the appreciation shock (dwelling investment, exports) still moving; the two R430 business-investment rows | verification | §1.-1173, long-run rows |
| CO2 | Row E7: the consumption expectation's income weight, premise changed by row 2.3 | model, small | plan row 2.5 |
| CO3 | Regime gaps left open by RCL2: the unemployment gap (R0 Okun ratio 0.33, MCE 0.60) and the term-premium gap | model, small | §1.-1172 |
| CO4 | House-price law: the real-rate loading is calibrated at a value the fit rejects | estimation | §1.-1173, row 4.3 |
| CO5 | Mining value-added price: long-run elasticity to the A$ commodity price above the receipts share, so market profits fall on a commodity rise | estimation | §1.-1173, "found and not fixed" |
| CO6 | Trend-growth ramp: the unemployment gap drifts at 50 years | model, small | §1.-1173, row 2.6 |
| CO7 | Farm stocks are exogenous: a harvest lowers market output in its quarter | model, medium | §1.-1173; programme FS |
| CO8 | Row 1.3 proper: the external accounts on the nominal layer | model, large | plan row 1.3 |
| CO9 | Phase close: the ten `PHASE_*` scenario reports, the full comparator, the 18 examples | paperwork | Check SCN S8 |
| CO10 | The paper's prose (§4, §8, S11 comparator rows) describes earlier records | paperwork | R404 |

Parked, with reasons, not in this programme:
- **Row 1.8, launch holds.** Levels and the forecast only; one hold is a ruling (IG3). No effect on the dynamics.
- **W3e's bar.** Read at CO0, reported, not moved (R404, R407).
- **Comparator bands** (business investment and R0/HY unemployment below, MCE consumption just past). Warnings: disclosed, not tuned.

## 2. Order and why

```
Stage A  CO0 + CO1     full battery on NTL2 UNCHANGED            ~1 h
Stage B  CO2..CO6      Tier 0 / Tier D design, one row at a time  ~2-3 h
Stage C  batch 1       light battery, rows that survived B        ~1.5 h
Stage D  CO7           Tier 0, Tier D, light battery              ~2-3 h
Stage E  CO8           own spec, clone screen, light battery      ~1 day
Stage F  CO9           ONE full battery + phase close             ~3 h
Stage G  CO10          paper prose                                ~2 h, parallel with F
```

- **A comes first, with no model change.** NTL2 stacked five changes that only the light battery has seen. If more rows go on
  top and a forward wall then fails, the failure cannot be attributed. Stage A's result is the control for everything after.
- **B before D and E** because its rows are small, independent and each can die at Tier 0 without cost.
- **D and E land separately.** Each changes what an accumulation reads; NTL1 showed that such a row needs every stock on
  every arm read before it is trusted.
- **One full battery at the end (F), not one per stage.** Light batteries land the stages (R418).

## 3. Stage A: full battery on NTL2

- Run: `zsh auspac/run_step_fast.sh <unused tag>`, then the guard sweep. No edits before it.
- Read: every D-row, the forward walls, W3e against its control bar, every long-run FAIL row diffed against `lr_pin.txt`.
- Outcomes:
  - All walls pass: CO1's rows are pinned open under a provisional ruling if they are converging, or carried to stage B as a
    row if they are not.
  - A wall fails: stop the programme there. Strip the five NTL2 gates one at a time in R0 then MCE (each has its own switch)
    to attribute it, fix or switch that row off, re-land light, and repeat stage A.

## 4. Stage B: the small rows

Each row follows the same four steps. A row that fails step 1 or 2 is closed by measurement and recorded; it is not forced.

1. **Tier 0** (offline, no model run): the estimate or the algebra, tested against the value it would replace.
2. **Tier D** `DEV_SET` or `DEV_PATCH` with `DEV_MCE=1` (about 4 minutes): the pre-registered cell moves the predicted way,
   no other sign flips, the record panel shows zero edited lines.
3. **Every arm's stocks** read on the extra-arms probe (net foreign assets, capital, wealth), not only the class table.
4. Written into `auspac/model/apply_review_rows.m` or the block, in gap form with a gate.

| row | Tier 0 question | adopt if | otherwise |
|---|---|---|---|
| CO2 | Re-derive the consistent income weight on the row 2.3 form | the derived weight differs from the shipped one and R0 moves toward MCE on the demand arms | close: no inconsistency left |
| CO3 | Which equation carries the R0-MCE difference in unemployment and in the term premium (strip in MCE, as §1.-1168) | one term explains most of the gap and has a model-consistent R0 counterpart | disclose the attribution |
| CO4 | Does a different real-rate measure (expected-inflation deflated, mortgage rate, user-cost form) identify the loading | the loading is significant and right-signed | keep the calibration, disclosure stands |
| CO5 | Test the restriction that the long-run elasticity equals the receipts share | the data do not reject the restriction (impose the theory target) | keep the estimate, disclosure stands |
| CO6 | Which level term is not growth-neutral on the ramp | a missing growth-neutrality term is found | disclose the drift's size |

Coefficient policy applies throughout: impose theory targets, estimate speeds, never impose against a significant estimate.

## 5. Stage D: farm stocks

- Tier 0: find the ABS farm inventories series; read programme FS's records (R412 to R414) for what was ruled and why the
  farm block was not built. If no series exists the stock law is calibrated and disclosed.
- Design: a stock-adjustment identity so that the unshipped harvest goes to farm stocks, not residual market output; exports
  draw the stock down.
- Tier D bar: the harvest arm's market output is unchanged in the harvest quarter; GDP rises by the harvest's share; Check IOA
  and the sector discrepancy wall still close.

## 6. Stage E: the external accounts

The only large row. It gets its own spec before any code:

- **Spec** (analyst): nominal exports and imports by type, the trade balance, the income balance (owners' income from row NF,
  interest on the stock), valuation, and the stock identity; which existing gap objects are replaced and which stay as reads.
- **Verifier read** of the spec and diff before any battery.
- **Build** in a clone; clone screen (`run_screen.sh`) because it re-estimates nothing but touches the pilot's history walls.
- **Bars:** the external identity closes to machine precision on the no-shock path and every arm; net foreign assets
  stationary on every permanent arm (the NF property); no class-table sign change that cannot be explained by the row.
- **Kill:** if the screen's history replication fails and cannot be restored in gap form, the row stops and row TB stays as
  the model's external account.

## 7. Stage F and G: close

- F: one full battery on the final model, recalibration before it, guard sweep to 44 of 44, the `PHASE_*` specs and the 18
  examples regenerated, the full comparator re-run, the frozen parity record re-frozen, the At a Glance page republished with
  IRFs from the full comparator.
- G: paper prose for the sections named in CO10, written from the generated description and the class table, gated by
  Check PD (Checks TT, U, RDP-H) and Checks G, I, P.

## 8. Who does what

One MATLAB chain at a time (8 GB machine), so the parallelism is in the reading and writing, not the runs.

| work | done by |
|---|---|
| Launching batteries, reading reports, adjudicating, register entries | the main session |
| Tier 0 estimates and algebra for CO2 to CO7; the CO8 spec | analyst agent (strong model), while a battery runs |
| Apply scripts, probes, regenerated documents | coder agent (cheaper model), in a worktree or clone |
| Independent read of each spec and diff before its battery, and of each adjudication after | verifier agent, fresh context |
| Paper prose (stage G) | writer agent, then the checks |

## 9. Rules that hold throughout

- Nothing is committed; the principal commits.
- Each landing: an unused tag, `caffeinate -dims`, judged by its report token, register entry and disclosure line the same day.
- Rulings touched are reopened under R435: double-check, implement, record. Walls still block.
- A row that changes an accumulation is not landed until every arm's stock has been read.
- No forecasting work.

## 10. Decisions for the principal

1. Whether to commit NTL2 before stage A (recommended: it gives the programme a clean base to diff against).
2. Whether stage E (the external accounts) is wanted now. Stages A to D and F stand without it.
