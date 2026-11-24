# Programme CO: running log

<!-- model-sha1: a10fb0a316cfc105667be443bd15b695ed10731d | repo-head: ebdbbf1 | flags:  | written: 2026-11-13 -->

Design: `DESIGN.md`. Specs: `specs/`. Tools: `tools/`. Evidence: `evidence/`. The register entry is written at each landing.

## Stage A: full battery COAF1 on the unchanged NTL2 joint (2026-11-13, 06:50 to 10:03)

Forced past the identity gate (`BATTERY_FORCE=1`): the gate matched the LIGHT record NTL2, which does not run the forward walls.
Record: `auspac/ledger/COAF1.done` (copy `evidence/COAF1.done.txt`). [stated, from the done-token]

- ⚠ **CORRECTION (2026-11-13, 21:55): the next bullet is WRONG about wall W1.** W1 (guess-independence of the no-shock forward
  solve, `auspac/gates/pf_gates_auspac.m`) FAILED in this battery: A-vs-B deviation 8.286e-08 against the wall 1e-8
  (`auspac/ledger/logs/COAF1_pf.log`; GA1F1 and every earlier full battery read 2e-13 to 4e-13). The scoreboard's D5 row does
  not parse W1, and this stage was adjudicated from D5. So the break entered with the two light-battery batches RCL2 and
  NTL2, not with programme CO. See stage F below. [stated, from the logs]
- **Forward walls: PASS** (as D5 reads them: W2, W3a to W3c; NOT W1, see the correction above). D1 solves PASS (phase 0, phase 2, terminal fixed point, relres 3.3e-14). D5 PASS: pilot gate, W2, W3a,
  W3b, W3c, E2/E3, the three monetary exhibits' tier 1, BGP coherence. W3e is open as before (ratcheted, R404/R407; bar not moved).
- **D2', D3, D4: PASS.** D3 17 standing disagreements, 0 regained. INSIDE 19 / 18 / 19 of 40. The class table is identical to
  NTL2's cell for cell (only the run stamp differs).
- **D0 long-run neutrality: FAIL, 8 new rows**, all LR3 (temporary shocks), all slow convergence. 13 rows healed.

| row | Q100 | Q160 | Q200 | tol | Q400 (R0 diagnostic) |
|---|---|---|---|---|---|
| eps_c / R0 / net foreign assets | +0.057 | +0.074 | +0.024 | 0.05 | +0.001 |
| eps_g / R0 / dwelling investment | -0.017 | +0.013 | +0.002 | 0.01 | +0.00002 |
| eps_g / MCE / dwelling investment | -0.044 | +0.017 | +0.013 | 0.01 | not run |
| eps_s / HY / dwelling investment | +0.014 | +0.016 | +0.002 | 0.01 | R0 sibling +0.00001 |
| eps_s / HY / net foreign assets | -1.353 | +0.014 | +0.067 | 0.05 | R0 sibling -0.0004 |
| eps_s / R0 / exports | +0.058 | +0.013 | -0.0005 | 0.01 | +0.000005 |
| eps_ustar_B / R0 / net foreign assets | +0.562 | -0.193 | -0.262 | 0.05 | -0.015 |
| eps_ustar_B / HY / net foreign assets | +0.470 | -0.204 | -0.276 | 0.05 | R0 sibling -0.015 |

  The 400-quarter R0 diagnostic (`evidence/lr_T400_R0_diagnostic.txt`; a diagnostic, not D0) passes every one of these rows:
  each returns to zero. They are the slower house-price correction (row 4.3) and the net-foreign-asset account on the nominal
  trade balance (row TB), which cycles slowly. [stated for R0; inferred for HY from its R0 sibling; the MCE row is decaying
  between Q160 and Q200 and was not run to 400]
- **Adjudication (provisional, R435 basis).** No forward wall failed, so the programme proceeds. The eight rows are of the
  R75 kind (converging, accepted and disclosed). They are NOT re-pinned now: rows CO4 (house-price rate loading) and CO8-E1
  (owners' income) move the same two mechanisms. They are read again and pinned or fixed at stage F on the final model.
- Guard sweep 38 of 44. The six non-PASS are the usual acts after a full battery (Check U re-quote, Check W re-freeze, three
  regenerations, and the standing Check SCN S8). Deferred to stage F, on the final model.
- The battery took 3 h 13 min against a planned hour: the perfect-foresight leg alone ran 07:03 to 08:39 and the long-run
  probe 09:12 to 09:57.

## Stage B: Tier 0 results (offline, 2026-11-13)

- **CO4, house-price real-rate loading** (`evidence/co4_house_price_candidates.txt`; control reproduces the shipped fit to
  10 digits). Candidates A (survey-deflated cash rate), B (real housing-lending rate), C (real 10-year), D (user cost in the
  target): all REJECT (wrong sign or |t| below the bar on the primary sample; none stable across samples). Fallback E ADOPT:
  the loading is rescaled by the estimated speed over the reference speed, as row 4.3 did for the housing-demand loading,
  giving about -0.136; the shipped fit does not reject it (t +0.57) and rejects the value it replaces (t +3.40). CALIBRATED
  (the reference's long-run effect kept); disclosed.
- **CO5, mining value-added price** (`evidence/co5_mining_price_restriction.txt`; control reproduces the shipped slope). The
  accounting value of the long-run elasticity is 1.288 (the export price pass-through times commodity-priced mining sales over
  mining value added, ABS 5209 2021-22); t against it +1.29, so IMPOSE. The profit-neutral value 1.06 is rejected (t +5.04)
  and is not a target. At 1.288 a 10 % commodity rise still lowers non-mining gross operating surplus about 0.9 % (1.2 % as
  shipped), of which about 0.3 % is the input-output table's own cost pass-through.
- **CO7 inputs** (`tools/co7_t0.py`, `evidence/co7_t0.txt`): the input-output share is 0.515450 from the LIVE account (the spec's
  0.5452 came from a stale 4 November report); the run-down speed is 0.480509, CALIBRATED: the procedures give 0.48, 0.62 and
  0.81, and the analyst re-fixed the adoption rule after seeing the 0.81 result (dated note in `specs/CO7_SPEC.md`).

## Stage B: Tier D (2026-11-13; each against the cached record panel, R0 T=200 and MCE T=100; reports, not walls)

| row | per +100 bp, R0 / MCE | other reads | verdict |
|---|---|---|---|
| CO4 fallback E | dwellings -0.47 / -0.34 % (record -1.47 / -1.43); GDP -0.18 / -0.20 | 7 sign, 73 move of 403 | ADOPT |
| CO5 | no cell moves | bulk arm: non-mining profits long run -0.22 % (record -0.95) | ADOPT |
| CO2 (iii) | no monetary cell moves | R0 consumption toward MCE on 3 of 4 arms (permanent commodity +0.45 -> +0.50, MCE +0.49); away on the appreciation arm's late lobe | ADOPT |
| CO3 term premium, persistence only | business investment -0.67 / -0.57 (record -0.39 / -0.57) | term-premium arm GDP R0 -0.101, MCE -0.100; two long-run rows heal | ADOPT |
| CO3 with a term-premium leg | as above | term-premium arm GDP R0 -0.130 against MCE -0.100 | DROP the leg |
| CO3 unemployment gap | not run | no R0 counterpart has a Tier 0 basis (t 1.62) | CLOSE, disclose |
| CO6 | no cell moves | ramp: unemployment gap +0.155 pp at Q200 (record +0.213); bar 0.07 | CLOSE (kill clause K2 fired; analyst's ruling) |

- Combined (COB1) and the landing code on a pilot-built workspace (COW1, `evidence/panel_diff_COW1_stageB.txt`,
  `evidence/extra_arms_COW1_stageB.txt`): per +100 bp R0 / MCE GDP -0.210 / -0.204, consumption -0.211 / -0.236, business
  investment -0.63 / -0.54, dwellings -0.48 / -0.34, unemployment +0.069 / +0.130 pp. 5 sign changes of 403: four are dwelling
  investment after the consumption and government shocks (the early accelerator lobe now the larger, both regimes), one a 0.01 %
  government-investment cell. History replication holds.
- Verifier (independent, before any battery): all four rows PASS; five fixes made (the build check on the companion's
  user-cost persistence errors instead of warning; a corrected comment and a two-pilot note in the quarterly procedure; an
  in-code acceptance test for CO4; the input-output share routed through `data/build_io_division_rows.m`; report wording).
- Costs to disclose: dwellings per +100 bp fall below the comparator band's edge -0.64 (by 0.16 in R0, 0.30 in MCE); R0 and
  MCE now peak on different lobes of business investment after a government shock (R0 -0.74 % at Q17, MCE +0.69 % at Q3; the
  class cell is two-lobed).

## Stages D and E on a pilot-built workspace (COW3 = stage B + CO7 + CO8.E1; 2026-11-13)

- **CO7 farm stocks: bars met.** Harvest arm: market output Q1 -0.354 -> +0.058 % (band -0.10..+0.20); GDP Q1 +0.042 ->
  +0.263 % (band 0.20..0.30); the stock +1.48 at Q1 and back to zero by Q80; the run-down lowers market output 0.11 % at Q4;
  the discrepancy stays at zero; no class cell moves by more than rounding.
- **CO8.E1 owners' income: bars met.** Net foreign assets at Q120: permanent commodity arm -0.03 (bar -3..+1), bulk wedge
  +6.68 (bar +2..+8), consumption shock +0.18 (bar -0.3..+0.4); the exchange rate still appreciates after +100 bp.
  NOT pre-registered and disclosed: mining trend +5 % takes net foreign assets to -11.7 % of GDP at Q200 (-5.9 without the
  row), the world farm price +10 % to +8.6 (+7.2), and the trend-growth ramp to +22.7 and rising (+11.7 and rising).
- 22 class cells differ from COW1 by more than 2 %, none large; two lobe switches (R0 unemployment after the permanent
  commodity rise; MCE 10-year yield after the efficiency shock, which now agrees with the class sign).
- **Deviation from DESIGN section 2:** stages C, D and E are not landed on separate light batteries. The workspace reads above
  give the attribution; the three go to ONE full battery (COF1) after a pilot, export and recalibration. Saves two light
  batteries and one full.

## Stage F: full battery COF1 on the final model (2026-11-13, 18:41 to 21:12; joint b41b6597d155)

Pre-steps: pilot PASS, export, recalibration (on 1717d19b53da; the battery's pilot rebuilt the joint with a corrected
provenance label, comment-only, so Check RC fails on the hash until the recalibration is re-run). Record:
`auspac/ledger/COF1.done` (copy `evidence/COF1.done.txt`; gate report `evidence/pf_gates_COF1.txt`; long-run report
`evidence/lr_neutrality_COF1.txt`). [stated, from the done-token and the reports]

- **Scoreboard: KILL(S): D0.** D1, D2', D3 (15 standing, 2 regained), D4 PASS. D5 prints PASS and is not the whole truth:
- **Wall W1 FAILS: A-vs-B 6.979e-07 against 1e-8** (8.286e-08 at stage A, 3.2e-13 at GA1F1). W2, W3a, W3b, W3c pass; W3e open
  as before. D5 does not read W1 (`auspac/aux/check_three_regime.py` parses W2 and W3a to W3e only): a guard gap, to close.
- **D0: 15 new rows.** Eight are net foreign assets after temporary shocks in R0 and HY (consumption, non-mining price,
  exchange rate, NAIRU; worst -0.268 against 0.05); the rest are 1.1 to 1.5 times tolerance on corporate credit, the
  non-mining capital stock and the real wage. 24 pinned rows healed (the R430 business-investment rows among them).
- Class table as on the workspace test: per +100 bp R0 / MCE / HY GDP -0.210 / -0.203 / -0.223, consumption -0.211 / -0.234 /
  -0.220, business investment -0.63 / -0.54 / -0.67, unemployment +0.070 / +0.129 / +0.077 pp.
- Guard sweep 29 of 45. New beyond the acts owed after any full battery: Check B (the non-mining investment companion's
  reproduced weight fell 16.48 % to 11.19 %; row CO3 changed that companion's user-cost persistence; not yet adjudicated).
- **W1 attribution, first diagnostic** (scratch `w1_diag.m`, 21:13 to 21:50): the control reproduces 6.979e-07. Programme CO's
  three switches off (owners' income, farm stocks, the income-expectation term), singly and together: W1 stays at 7.0e-7 to
  7.4e-7. So none of them is the cause. The A-B difference sits at the terminal end (4.5e-4 at Q200 on the neutral-rate
  lead chain of the 10-year yield, 5e-5 at Q150, 7e-7 at Q100, 1e-8 at Q50). Second diagnostic (the RCL2 and NTL2 switches)
  running.
- **Deviation owned:** DESIGN section 6 called for a clone screen before the owners'-income row; the screen runs the gate
  report alone and would have shown W1 hours earlier (and at stage A the report was not read line by line).

## Stage F: wall W1 attributed and fixed (2026-11-13 21:50 to 2026-11-14 07:22)

- **Second diagnostic** (scratch `w1_diag.m`, the RCL2 and NTL2 switches off in turn at run time): the expected-inflation switch
  `au_cei_on` off (review row 4.1) restores W1 to 4.1e-13. The others do not: nominal trade balance 7.3e-7, capital deepening
  1.3e-6, bulk wedge and income expectation 7.0e-7. [stated, from the diagnostic's output]
- **Cause (analyst's read of the solver, confirmed by the run above and the fix below).** Row 4.1 put `AU_PI_GAP(+1)` in the
  forward consumption target. `auspac/model/pf_solve_auspac.m` set terminal values by name and prefix (the PAC expectations,
  the `AU_PV_*` present values, the lead chains of the 10-year yield); a plain one-quarter lead of another variable had no
  rule, so its value beyond T stayed whatever the starting guess held. Two guess provenances gave two boundary problems.
  It is a defect in the solver's terminal treatment, not in the model, and the same class as ROW 7.5(i).
- **Fix, ROW CO-W1** (`tools/apply_w1_terminal.py`, diff `tools/APPLY_DIFF_w1_terminal.txt`): the solver derives from the
  compiled lead incidence every variable that carries a lead and has no terminal rule, and holds it at its solved last-quarter
  value inside the existing terminal fixed point. The set is printed by the gate (today: `AU_PI_GAP` alone). Also: the gate
  prints `WALL W1`, the scoreboard's D5 row reads it, and the setup cache key now hashes the solver's own code.
- **Result** (gate report alone, cache cleared; `evidence/pf_gates_COF1_solver_fixed.txt`): **W1 3.393e-13, PASS**, with row 4.1
  on. W2, W3a, W3b, W3c pass; W3e open on the same host as before; the W3E-R host numbers agree with the pre-fix report to four
  digits, so the fix moves the forward results by far less than the disclosed horizon error. The fixed point took 26 passes
  on the chain-B solve (cap 41).
- The machine ran its battery flat and slept 22:54 to 06:55; the gate run resumed and finished at 07:22.
- **Next:** recalibration on the final joint, a 400-quarter R0 diagnostic for the D0 rows, then the light battery COL1 on the
  patched solver (its class table is diffed against COF1's to measure the fix). A second full battery is NOT run: the gate
  report shows the fix does not move the forward numbers at the precision the record prints.

## Stage F: light battery COL1, the long-run rows adjudicated (2026-11-14, 07:23 to 10:00)

- **Recalibration** on the final joint: Check RC PASS. **COL1** (light, 08:04 to 09:36, `auspac/ledger/COL1.done`): pilot PASS,
  converges in R0, MCE and HY; D1, D2', D3 PASS; INSIDE 17 / 18 / 19 of 40; 0 sign and 0 move cells of 624 against COF1. Number
  by number the largest forward-regime change on rows whose R0 value is unchanged is 0.0008: the solver fix does not move the
  published responses. The largest R0 change is 0.006, on the permanent commodity arm, and it is not the solver:
- **COF1 ran on a stale calibration.** Its recalibration was made before the battery's own pilot corrected one comment in the
  joint, so every leg printed the calibration as STALE and held the nominal discrepancy share at its launch value instead of
  reading the path file (`auspac/ledger/logs/COF1_lr.log`). Long-run rows move by up to 0.004 and permanent-arm class cells by up
  to 0.006 between that frame and a fresh calibration. [stated, from the logs and from the Tier D control below]
- **400-quarter R0 diagnostic** (`evidence/lr_T400_R0_diagnostic_COF1.txt`, seven arms): 0 of 282 rows fail. Net foreign assets
  at Q400: consumption +0.003, cost push +0.001, appreciation -0.001, NAIRU arm -0.014 (tolerance 0.05). The global-productivity
  real-wage row is +0.042 against 0.05 and falling slowly.
- **Attribution** (Tier D, R0, programme CO's gates off; scratch runs). The NAIRU-arm row was there at stage A (-0.262). Income
  expectation off: cost push -0.023 (passes), NAIRU real wage passes. Owners' income off: consumption +0.046, productivity real
  wage passes. All three off: consumption, cost push and appreciation inside tolerance (two still moving). Farm stocks off:
  nothing moves, and the run reproduces COF1's numbers to 2e-5, because a Tier D variant (a different joint hash) also holds the
  launch discrepancy share. So a variant is compared with a null variant, not with the control.
- **Adjudication.** The 15 rows are a slow, damped net-foreign-asset cycle that rows CO2 and CO8.E1 enlarge; pinned OPEN under
  the provisional ruling R436 (`auspac/aux/lr_pin.txt`), disclosed (line 73), no tolerance moved.
- **Guards.** Check B re-pinned (the companion's user-cost loading is 2.5 times the reference's; signs 11 of 12). Checks T, U,
  PV-TAB, DICT, DD-DESC, DD-APP, TT, S10T, I, DN, KL, RH, RIDX pass after the usual acts. A pass over the disclosure file marked
  17 lines that described removed mechanisms.
- **Change of plan: the close runs its own full battery.** The decision above ("a second full battery is NOT run") is reversed
  for two reasons: the phase close needs a close-tier token on the live tree, which COF1 (pre-fix code) cannot give by citation;
  and COF1's stale calibration means its long-run rows are not the record's. Chain `tools/co_t3_close.sh`: battery COC1
  (`BATTERY_TIER=close`), the 18 scenario reports, the sector and account probes, the trimmed comparator, the guard sweep.

## Stage G: the forward 400-quarter diagnostic stopped; close chain launched (2026-11-14, 11:07 to 11:10)

- The 400-quarter MCE and HY long-run diagnostic (four arms) was stopped on the principal's instruction after 71 minutes: R0 had solved
  (62 s) and the forward setup had finished, but the MCE no-shock path at 800 quarters had not been solved (about one Newton step a
  second; the 200-quarter leg takes about 9 minutes for 16 arms). No forward row is measured beyond Q200; the HY rows in register
  §1.-1174 and disclosure 73 stay `[inferred]` from their R0 siblings. No evidence file was written for it.
- The T=200 COF1 long-run report was restored by hand (byte-identical to `evidence/lr_neutrality_COF1.txt`). Scoreboard on it:
  NO KILL, D0 OPEN (29 standing, no new failure), D1 to D5 PASS, INSIDE fell 1 in R0.
- Checks DN, KL, RIDX and G (disclosure file) PASS after the placeholder sentence was completed.
- `tools/co_t3_close.sh` launched 11:09:27 (battery COC1, close tier, key 042dc227a7f7; log `evidence/t3_close/close.log`). The sector,
  input-output and current-account probes run inside it (leg 2), not before it.

## Close battery COC1 stopped on the principal's instruction (2026-11-14, 13:16)

- "That is way too long ... Stop now and interrogate the results." The chain `tools/co_t3_close.sh` was stopped at 13:16, after COC1's
  class-table leg wrote its report and before its long-run leg. NO `COC1.done` exists: COC1 is not a battery of record and the
  landing stays on the light record COL1. Legs that ran on the live tree with a fresh calibration (Check RC PASS): pilot (gate ALL PASS),
  forward battery (W1 3.450e-13 true, W2 true, W3a/b/c true, W3e false = the standing R407 miss, NC1 to NC3 fire; monetary exhibits
  tier 1 PASS in MCE and HY), model-object export, growth-path coherence (walls PASS), class table (token PASS).
- NOT run: the long-run probe on the fresh calibration (the pinned rows are from COF1's stale-calibration report), the battery's guard
  leg, the 18 scenario reports, the sector / input-output / current-account probes, the comparator, the guard sweep, the T3 seal.
  The T3 phase close is deferred to a settled model.
- The T=200 COF1 long-run report was restored again (the stopped leg had rewritten its header). Evidence saved:
  `evidence/class_table_COC1.txt`, `evidence/pf_gates_COC1.txt`. Scoreboard on these: NO KILL, D0 OPEN, INSIDE 17 / 18 / 19 of 40.
  The COC1 class table equals COF1's to 0.0058 (commodity-trend GDP, the calibration frame) and to 0.0005 elsewhere.

## Interrogation of the class table (2026-11-14 afternoon; principal: "work on the remaining items ... don't run hours-long batteries")

Instrument: `DEV_MCE=1 DEV_CERTS=eps_pQ_nm,eps_tot_perm,eps_wdr DEV_PATHS=...` `zsh auspac/run_dev.sh DIAGP` (R0 T=200, MCE T=100, the record
joint b41b6597d155, no edit). Paths: `evidence/paths_R0_MCE_costpush_tot_wdr_COL1.txt`. NOT SCOREABLE (dev tier).

- **Commodity prices +10 % permanent, unemployment sign (R0 +0.039, was -0.040 on NTL2).** Two lobes of nearly equal size, not a change of
  behaviour: R0 unemployment -0.008 pp at Q2, +0.039 at Q8, then -0.030 to -0.035 from Q20 to Q80; MCE +0.068 at Q6, then -0.05 to -0.06.
  The scored cell is the larger lobe. With `au_own_on` off (Tier D COATTR_own, 09:44) the late lobe is the larger (-0.038); row CO8.E1
  trims it by paying more of the surplus abroad. GDP dips first (R0 -0.09 % at Q6: exports -0.30 %, imports +1.0 %, on a 2.5 %
  appreciation) and passes zero at Q12-Q13. No change made.
- **Cost-push, forward regimes against R0 (business investment -0.17 / +0.20 / +0.19).** Same shape in R0 and MCE: the price level
  returns to its target, so CPI y/y goes +1.11 at Q4 then -0.37 at Q12, and the policy rate +0.30 at Q4 then -0.07 to -0.11 from Q16
  to Q32. Business investment falls first and rises later in both (R0 -0.17 at Q8, +0.12 at Q40; MCE -0.06 at Q4, +0.20 at Q24). MCE
  sees the low-rate years coming (10-year yield -0.04 from Q12), so its early lobe is smaller and its late lobe larger; the scored
  cell is the larger lobe. No change made.
- **World demand +1 % permanent (GDP -0.03 / +0.03 / -0.03).** Exports +0.10 % on impact, +0.15 at Q20, +0.05 at Q80; the real rate
  appreciates gradually to 0.6 %; imports +0.31 %; GDP +0.02 for a year, then -0.03 to -0.04 (business investment -0.10). This is
  the export closure of R428/R429 (exports settle on home supply; the equilibrium real rate clears world demand) on an export basket
  that is mostly resources. The comparator band (exports +0.34..0.95) is from models whose exports are demand-determined. No change made;
  R429 stays provisional.

## Row TX1 and the afternoon's bookkeeping (2026-11-14, 13:40 to 14:30)

- Opus review of the tax gap in the consumption target: counted FOUR times, long-run loading -1.44 against about -0.70. Spec and
  evidence: `specs/ROW_TX1.md`. Tier D (patch `tools/dev_patch_tx1.py` + three parameters): R0 0 sign / 0 band / 2 move of 208; R0 + MCE
  on eps_i, eps_g, eps_c 0 sign / 0 move of 93. Supported; NOT applied to the live tree; queued for one light battery.
- A Sonnet agent is writing the landing-form apply script (`tools/apply_TX1.py --root <tree>`) and testing it in the dev workspace
  (pilot, joint diff, R0 panel against the dev-tier result). The live tree is not touched.
- Check W: drift saved, record re-frozen under §1.-1174 (reports from COC1's finished legs). PASS.
- Disclosure 73 (iii) corrected in place (four times, not twice); KNOWN_LIMITATIONS regenerated; Checks DN, KL, RIDX, G PASS.
- Register §1.-1174: bullet "After the landing" added (COC1 stopped, three readings explained, TX1, the dead re-base, what was stopped).
- Stopped by me and not evidence: the R0 comparator run for the At a Glance page (heading past 40 minutes).
- 14:45: `tools/apply_TX1.py` tested in the dev workspace: pilot gate ALL PASS, R0 panel = the dev-tier result (2 move of 208), R0 + MCE
  panel = the dev-tier variant to six digits. `tools/apply_dead_rebase.py` written and scratch-tested. Neither applied to the live tree.
- 14:46: `tools/co_landing_tail.sh` launched on the CURRENT record (eight EXAMPLE scenario reports, sector / IO / CA probes, guard sweep).
- Guard sweep at 14:09 (`evidence/guard_sweep_after_COC1_stop.txt`): 38 PASS / 7 non-PASS. Fixed since: TT and DD-DESC regenerated, Check U
  re-quoted (GDP -0.2034 on COC1's forward leg). Open until the tail finishes: SCN, IOA, CA, SEC.

## Row TX1 landed on the light record TXL1 (2026-11-14, 14:45 to about 18:00)

The principal: "Land tx1".

- 14:44: the landing tail on the old record stopped (two example reports done on the pre-TX1 model, overwritten later). `apply_TX1.py`
  and `apply_dead_rebase.py` applied to the live tree; the seven TX1 files byte-identical to the dev-workspace copies; checkcode on
  `auspac_baseline.m` 0 suspicious lines.
- 14:45 to 16:19, light battery TXL1 (94 min): pilot PASS, joint 8f1ba9ae0026; calibration fresh; both no-shock references converge
  (3.3e-14, 2.2e-14); D1, D2', D3 PASS; INSIDE 17 / 18 / 19 of 40; against COC1's class table 0 sign, 1 move of 624 cells (MCE
  consumption after a 10 % appreciation -0.1215 -> -0.1360). `LIGHT VERDICT: CONVERGES in R0, MCE and HY`.
- 16:20 to 17:25, landing tail: eight EXAMPLE reports WALLS PASS (each forward one took 10 to 15 minutes, 62 minutes in all, twice my
  estimate); Check CA PASS; guard sweep 30 PASS / 15 non-PASS.
- The 15, each read: U, W, TT, S10T, DD-DESC, KL, RH, DN were the usual re-quotes and regenerations after a landing. B, C, X, MJ were
  the removed belief component and the two imposed zeros (verdicts written with the reason). SEC S6 was row CO7's predicted sign change
  of the farm leak, first measured now (+0.1436 against a prediction of about +0.10): re-pinned. IOA S6 is a real small miss: the typed
  farm export content 0.515450 against the account's 0.515560 on this model; NOT fixed (re-typing it changes the joint), allowed until
  2026-11-28 and owed to the next rebuild. SCN S8 is the ten PHASE reports, deferred with the phase close; allowed until 2026-11-28.
- ⚠ Check DD-APP printed PASS in that sweep on the OLD model (832 parameters): it compares the appendices with the description file,
  which was stale. After regenerating the description it failed and the appendices were regenerated (447 / 447 / 813).
- A direct tax shock, run because disclosure 39 quoted one (`evidence/tx1_tax_shock/`): R0 consumption -0.087 % at Q3 per 1 pp for one
  quarter; the MCE run is in the same folder.
- Order mistake, owned: the disclosures should have been edited BEFORE the tail, because the example reports embed them. Edited after,
  in place (no line added, so Check SCN S8 holds); the three R0 examples re-run on the new text, the five forward ones carry the old
  wording of lines 11, 39, 49 and 73 until the next landing (S8b notes it).
- Not run, by the tier and the principal's instruction: the forward walls (W1 on this joint is NOT MEASURED), the long-run probe, the
  phase close, the At a Glance refresh.
- Register §1.-1175, ruling R437 (the principal), CURRENT STATE header rewritten. Nothing committed.
- 17:40: the MCE tax shock finished (consumption -0.068 % at Q3, then above the no-shock path Q8 to Q20); numbers added to disclosure 39 and the register. Three R0 examples re-run. 17:42 guard sweep: 43 PASS / 0 non-PASS / 2 allowed (SCN S8, IOA S6), `evidence/guard_sweep_after_TXL1.txt`.

## After TXL1: follow-up batch AF (2026-11-14 evening)

The principal: "Implement the decisions you recommend then continue working on any aspects of the model you think need more work."

- Decisions taken as recommended: (1) the farm export content is computed in the build (row AF1.a), wall unchanged; (2) wall W1 is read on
  the landed joint by a standalone probe (`tools/w1_only.m`: the W1 block of the gate script, no report written), not by the 90-minute
  forward battery leg (COC1's took 11:16 to 12:46). R436 and R429 stay PROVISIONAL: the instruction did not name them.
- Found while reading the tax-shock report: the scenario tool's row `govt_debt_gap_pp` is the government WEALTH gap as a fraction of
  quarterly GDP, so its sign and unit are both mislabelled (reporting only). Row AF1.c.
- Read and left: after a one-quarter +100 bp shock GDP is still -0.10 % at Q40 and -0.04 % at Q80 in R0 and MCE with unemployment back by
  Q24: the capital stock, which returns at depreciation plus growth (no capital-gap pull: R242, the data rejected it). A permanent +1 %
  world demand raises exports only 0.15 %: resource and farm exports do not respond and the equilibrium real rate appreciates 0.59 %
  (R429). The sector probe's non-market leak arm is degenerate (non-market output is demand-determined; the arm shocks a belief state).
- Running: `w1_only` on joint 8f1ba9ae0026; a Sonnet agent writing `tools/apply_AF1.py` (no MATLAB); an Opus agent auditing the fiscal
  instruments' flow of funds (read-only) for defects of row TX1's class.
- 21:07: the Mac had slept from about 17:50 (maintenance sleep on mains; the standalone W1 run and both agents resumed on wake).
- 21:19: `w1_only` on joint 8f1ba9ae0026: both provenances converge (2.6e-14, 3.5e-14), worst A-vs-B deviation 4.140e-13 against 1e-8,
  `W1 ONLY: true` (684 s; `evidence/W1_only_TXL1.txt`). The other forward walls and the long-run probe remain not run on this joint.
- Row AF1 (`tools/apply_AF1.py`, Sonnet agent; 14 anchors): (a) `au_ags_cx` computed in the build on the launch quarter of the history,
  the probe dumps the launch row, Check IOA S6 reads it (wall 1e-6 unchanged); (b) two provenance tags in `fiscal.m`'s report;
  (c) the scenario report's government row becomes `govt_net_debt_pp_gdp` (pp of annual GDP, a rise is more debt). Tested in the dev
  workspace 21:25 to 21:34: `PILOT GATE: ALL PASS`; `au_ags_cx = 0.512049` (0.515450 typed: a 0.7 % change of one coefficient, so a
  small model change); Check IOA PASS with relative gap 0.0; Check SEC PASS (farm leak +0.1443 against the pin +0.1436). NOT applied
  to the live tree.
- Fiscal flow-of-funds audit (Opus agent, read-only; its table is in the session, the claims below re-read against the compiled model):
  (1) the stabiliser `AU_TAU_G_GAP` enters the budget one for one but reaches household income through the transfers law at
  `au_alpha_tr_tauG` 0.4 over `au_tau_G_ss` 0.065 on a transfer share of 0.130: 0.80 of log disposable income per unit, about 0.52 of a
  GDP dollar per budget dollar. The 0.4 is the archived model's calibration (`research/AU_PAC_MODEL_RATIONALE.md`, "alpha_tr_tauG":
  France's loop gain; "40% of a fiscal consolidation falls on household transfers, the rest on instruments households do not directly
  consume out of" -- instruments the model does not have). (2) the GST and company-tax rate gaps load the output gap at the income-tax
  law's ported 0.05 (long run 0.5 and 0.83 per unit of gap); the budget books 0.275 + 0.167 of GDP per unit of output gap that no
  private account pays. (3) the GST gap (a FRACTION) enters the consumer-price law (per cent a quarter) with no bridge: 100 times too
  small; `prices.mod:996` already records it as inherited and unresolved. Smaller, disclosed only: government interest is received by
  nobody (small: the government's rate is a slow average of the 10-year gap); company tax does not lower household property income.
- Tier 0 (`tools/fc_export_history.m`, `tools/fc_t0.py`, `evidence/fc_t0.txt`; history to 2026Q1, Newey-West 4): GST gap on the lagged
  output gap -0.016 (t -1.2), against the model's 0.05 t -4.9: REJECTED. Company-tax gap +0.004 (t 0.04); 0.05 not rejected (t -0.4):
  UNIDENTIFIED. Income-tax gap +0.010 (t 0.1). Transfers law in the model's form: pass-through 0.08 (t 0.6), unidentified; static
  fit 0.33 (t 5.5); corr(transfers gap, stabiliser/0.065) 0.875. So the data do not set the pass-through; the budget identity does.
- Tier D (R0, not scoreable). FC1 alone (`au_alpha_tr_tauG` 0.7447 = 0.065 x 0.70 / (0.130 x 0.47): the same disposable-income-to-GDP
  ratio as the income-tax leg; `evidence/FC1a_tierD_R0.txt`): 5 sign, 2 band (both IN), 21 move of 208. Consumption after government
  spending +0.296 -> -0.472 (inside the band -0.75..-0.24); after a 10 % appreciation +0.146 -> -0.136 (MCE's sign); after the
  permanent commodity rise +0.553 -> +0.939 (R383's plausibility test is 0.72 on the MCE cell: to be read in MCE). FC2 alone (both
  cyclical loadings 0; `evidence/FC2a_tierD_R0.txt`): 1 sign, 0 band, 9 move, all small. Combined with the GST bridge, R0 + MCE with
  paths: running.
- 21:54, combined Tier D (FC1 0.7447 + FC2 + FC3, R0 T=200 and MCE T=100, shocks eps_g, eps_i, eps_c, eps_s, eps_tot_perm;
  `evidence/FCall_tierD_R0_MCE.txt`, paths `evidence/paths_R0_MCE_FCall_record_then_variant.txt`): MCE solves; 9 sign, 21 move, 17
  peak-quarter of 155 cells. Government spending (+1 % of GDP, decaying about 0.95 a quarter): consumption R0 +0.30 % at Q4, -0.23 % at
  Q60 -> +0.28 % at Q4, -0.10 % at Q20, -0.49 % at Q40 to Q60 (peak -0.534 at Q49); MCE +0.22 % at Q4, -0.17 % at Q40 -> +0.08 % at Q4,
  -0.34 % at Q20, -0.22 % at Q40. The GDP impact multiplier is unchanged (1.2). Policy rate: MCE consumption -0.246 -> -0.277 %.
  Permanent commodity rise: consumption +0.66 % R0, +0.58 % MCE (R383's 0.72 holds; the +0.94 of FC1 alone was the unpaid cyclical
  revenue being rebated). The unemployment sign after that shock flips again: two lobes of similar size.
- 22:03, R0 long-run mini, arms eps_g, eps_c, eps_s, eps_i, null control then the variant: 86 PASS / 6 FAIL -> 85 PASS / 7 FAIL
  (net foreign assets after the consumption shock in both; after government spending net foreign assets -0.002 -> -0.097 % of GDP at
  Q200, CONVERGING).
- THE INTERACTION WITH ROW GA (register 1.-1171). `au_ga_theta` 3.7 was calibrated so that GDP returns to its no-shock path 25 years
  after a sustained +1 % of GDP of government consumption, on a model where households paid about half of the stabiliser: that
  half-financed spending is what left the output gap open and prompted row GA. The control arm was scratch and not kept; recreated as
  `tools/comparator_arms_probe_x.m` (a copy of the comparator probe with the arm `fisc_1pct_sustained_endo`), R0, COMPARM_SET overrides
  (`evidence/FC_sustained_G_control_R0.txt`). Year 25 (h99): the record GDP +0.009 %, consumption -0.70 %, exports -1.42 %; FC at
  3.7 GDP -0.311 %, consumption -1.68 %; FC at 2.47 -0.162; 1.5 -0.043; 1.2 -0.006; 1.0 +0.019; 0 +0.144 (still falling: +0.196 at
  h80). ROW GA2: `au_ga_theta` 1.2 under row GA's own rule (`tools/apply_GA2.py`). Composition at 1.2: consumption -1.68 %, exports
  -0.44 %, imports 0.0 %, real appreciation 0.89 %.
- `tools/apply_FC.py` (Sonnet agent, 23 edits in six files, no MATLAB): FC1 derived in `fiscal.m` (set early, before the transfers
  history reads it; re-checked later against the model's own income shares), FC2 the two imposed zeros with their history residuals,
  FC3 the bridge in `prices.mod` and its history twins and the imposed offset of the consumer-price estimation (so the consumer-price
  coefficients re-estimate). 22:15: AF1 + FC + GA2 applied to a fresh dev workspace; the pilot is running.
- 22:21: workspace pilot on the landing form (AF1 + FC + GA2): `PILOT GATE: ALL PASS`. The rebuilt joint against the live one: eleven
  parameters and one equation line. Intended: `au_alpha_tr_tauG` 0.4 -> 0.743037, `au_tau_gst_y` and `au_cit_ygap` 0.05 -> 0,
  `au_ga_theta` 3.7 -> 1.2, `au_ags_cx` 0.51545 -> 0.512049, the bridge on `AU_PI_C`. Re-estimated with the corrected GST offset:
  `au_pc_rho` 0.1540 -> 0.1475, `au_b_ecm_pc` 0.0558 -> 0.0579, `au_pc_alpha` 0.2986 -> 0.2954, `au_pc_sm`, `au_pc_food`, `au_pc_en`
  in the third or fourth digit. No minted loading and no other estimate moved.
- 22:29: R0 + MCE panel on the landing form (`evidence/FC_landing_form_panel_diff.txt`, `FC_landing_form_R0_MCE_panel.csv`, paths
  `paths_R0_MCE_FC_landing_form.txt`): 8 sign, 28 move, 17 peak-quarter of 155 cells; as the dev tier, plus row GA2 on the
  government-spending shock: exports -0.50 -> -0.16 / -0.18 % (now short of the band's edge -0.28), imports +1.31 / +1.23 -> +1.01 /
  +0.83 % (into the band), the real rate -2.1 -> -0.8 %, year-ended CPI +0.38 / +0.36 -> +0.45 / +0.41 pp, the policy rate +0.32 /
  +0.27 -> +0.37 / +0.28 pp, consumption -0.52 % at Q54 (R0) and -0.34 % at Q21 (MCE).
- 22:30: the three scripts applied to the LIVE tree (ten source files byte-identical to the tested workspace copies). Before the
  battery: disclosure line 74 written (so the eight example reports carry it), Check X rows for the two imposed zeros, four
  provenance verdicts, the Check IOA row removed from the sweep's allow list.
- 22:31: `tools/fc_landing_chain.sh` started: light battery FCL1, the landing tail, `w1_only`, the sustained-spending control on the
  landed model. About three hours.

## Batch FC landed on the light record FCL1 (2026-11-15)

- Chain finished 00:48 (`evidence/FCL1.out`, `t3_close/landing_tail_FCL1.log`). FCL1: pilot PASS, joint 634281e35e8f, Check RC PASS,
  MCE / HY no-shock relres 9.9e-15 / 1.8e-14, D1, D2', D3 PASS, `LIGHT VERDICT: CONVERGES` (77 min). INSIDE 16 / 18 / 19 of 40.
  CLASS DIFF3 against TXL1: 11 sign, 46 move of 624. Tail: eight example reports carry 74 disclosure lines; Check SEC, IOA
  (`au_ags_cx` gap 0), CA PASS. `W1_only_FCL1.txt`: 3.398e-13, true. `gsus_FCL1/`: year-25 GDP +0.018 % at the loading 1.2
  (-0.006 in the workspace before the consumer-price coefficients re-estimated), consumption -1.63 %, exports -0.45 %.
- Read of the table (band verdicts that changed, R0 / MCE / HY). Into the band: consumption after government spending (three
  regimes), imports after government spending (three), imports per +100 bp (three, by 0.001 to 0.007). Out of the band: exports
  after government spending (three; -0.16 to -0.18 % against an edge of -0.28), R0 CPI after government spending (by 0.009),
  R0 and HY unemployment after government spending (by 0.003 and 0.001), the MCE policy rate after government spending (+0.294
  against 0.28), MCE CPI per +100 bp (-0.161 against -0.157).
- Sign cells other than the intended ones are lobe switches of 0.07 to 0.13 (HY real rate after a consumption shock, HY consumption
  after an appreciation, MCE unemployment after a permanent commodity rise) and three government-demand cells of 0.01 to 0.02 %.
  HY was not read before the battery; nothing in it is out of line with R0.
- Bookkeeping, 06:53 to 07:05: disclosure lines 3, 11, 12 re-quoted (Check DN PASS), 70 and 73 (vi) noted as superseded, 74's READS
  re-quoted from the class table; KL, DICT, TT, S10T, DD-DESC then DD-APP regenerated; Check I PASS (813 parameters, unchanged);
  Check U quote 30.41 %; Check W drift saved (`evidence/check_W_drift_before_refreeze_FCL1.txt`) and the record re-frozen under
  §1.-1176; register entry §1.-1176 and the CURRENT STATE header (Check RH PASS); rulings index 429, R438; `specs/ROW_FC.md`;
  the three R0 example reports re-run on the final disclosure text. Guard sweep 44 PASS / 0 non-PASS / 1 allowed
  (`evidence/guard_sweep_after_FCL1.txt`; the allowed row is Check SCN S8 on the ten PHASE reports, until 2026-11-28).
- Check G on the added lines (temporary index, the real index untouched): five tested-variant values in the programme's CO specs
  marked; clean.
- Not done: the other forward walls, the long-run probe, the phase close, the At a Glance page, paper prose. Nothing committed.

## Audit 2: counting and closure defects across the whole model (2026-11-15)

- The principal, 2026-11-15: "Push and commit. Then continue investigating potential model issues that you have found, be thorough,
  we have already had the issue of triple counting taxes, maybe there are other issues like that in the model". Committed 6a1e1c4d3
  and pushed (with ebdbbf1ca). `research/comparators/comparator_overlays_2026-09-29/neer_pins.mat` left out of the commit: it was
  rewritten by a stopped comparator run on 2026-11-14 and is not a record of anything.
- Seven read-only Opus reviewers on one shared brief (`specs/AUDIT2_BRIEF.md`): households; prices and wages; the external sector;
  investment, housing and finance; supply, labour and the GDP identities; the income accounts and a whole-model unit-bridge sweep;
  the belief expectations of every PAC host. Each finding is to be verified against the compiled model before any use.
- A mechanical instrument beside them: `tools/jac_dump.m` writes the dynamic Jacobian of the R0 joint on the no-shock path (quarter
  40; max residual 6.3e-8, so the ordering is right) and `tools/path_audit.py` forms long-run coefficients per equation, expands
  each behavioural equation's right-hand side through the 374 definitions and lists every driver that arrives by two or more routes
  (`evidence/audit2/`). 608 (equation, driver) pairs with two same-sign routes of comparable size: a candidate list for reading, used
  to check the reviewers' channel counts, not a verdict (many pairs are the nominal-GDP aggregator or a lag ladder).
- Reviewers' reports condensed in `evidence/audit2/FINDINGS.md` (about 45 findings; each area also lists the chains that add up).
  Verified against the compiled model and read in the dev tier (R0, `evidence/audit2/tierD_*.txt`; `tools/audit2_tierD_batch1.sh`,
  `audit2_tierD_batch2.sh`, `audit2_tierD_combined.sh`, `dev_patch_audit2.py`, `dev_patch_a1.py`, `irf_vars.m`):
  G1 dwelling hat `kind ll` (dwellings per +100 bp -0.480 -> -0.352, MCE -0.338); G2 mining growth-neutrality on the whole target
  (business investment after a 10 % appreciation -1.239 -> -0.710, MCE -0.693); F1 the budget's ported 0.30 beside the exact share
  leg; B4 the CPI rent leg on the anchor; B1 the price law's exchange-rate loading against the imposed speed (0.0067 -> 0.0013:
  CPI after a 10 % appreciation -0.814 -> -0.699, into the band); G3, A5, F6, F2 (no class cell moves; F2 read on a GST shock).
  A1 (the consumption target's mixed normalisers) verified, NOT a one-line fix: the consistent form gives consumption +1.02 %
  after a permanent 10 % commodity rise (bar 0.72); decomposition in `irf_totperm_record.txt`. Reads only, no change proposed: D1
  (the house-price law's two real-rate routes), A6 (nothing moves), E2, E4, C1.
- The candidate batch together, R0 and MCE: solves; 3 sign, 45 move of 403; long-run mini 110 PASS, 5 FAIL (the standing slow
  net-foreign-asset rows, all inside tolerance and still moving). Sustained-spending control with F1: GDP -0.011 % at year 25 at
  `au_ga_theta` 1.2, so no re-calibration. A Sonnet agent is writing `tools/apply_AU2.py` (source-level form; scratch-tree test only).
  The first form of the G2 patch broke `build_joint_mce.m`'s reader of the growth-neutrality term (row 4b-M5); the form kept is
  `diff(AU_ELS_L(-1))` with `au_ibm_leff = 1` asserted.
- `tools/apply_AU2.py` (Sonnet agent; nine rows at source; scratch-tree test; diff `evidence/audit2/APPLY_DIFF_AU2.txt`), then
  `tools/au2_ws_test.sh`: fresh dev workspace, apply, workspace pilot `PILOT GATE: ALL PASS`, joint diff 106 lines (two hosts
  re-estimate: mining `au_ib_m_pcom_sr` 0.214 -> 0.315, the price host's own lag 0.5822 -> 0.5847), R0 + MCE panel 1 sign, 43 move
  of 403, Check SEC and Check IOA PASS in the workspace. Business investment after a 10 % appreciation R0 -0.90, MCE -0.89.
  Spec `specs/ROW_AU2.md`. The live tree is untouched; a landing (one light battery and its tail, about three hours) waits for
  the principal.

## Batch AU2 landing (2026-11-15, the principal: "Land")

- 12:05: before the battery: disclosure line 75 written (workspace numbers, to be re-quoted) and supersession notes on lines 48,
  65 and 74 (line 74's budget arithmetic left out the spending-share leg); Check X S4 rows and provenance verdicts for the two
  imposed zeros. `tools/apply_AU2.py --root` on the LIVE tree (`evidence/audit2/live_apply_AU2.txt`): the eleven source files are
  byte-identical to the tested workspace copies.
- 12:09: `tools/au_landing_chain.sh` started: light battery AUL1, the landing tail, `w1_only`, the sustained-spending control on
  the landed model. About three hours. Mains power, lid open.
- 13:21: `LIGHT VERDICT: CONVERGES in R0, MCE and HY | joint 9bb1eb6492e2 | 71 min`. Pilot PASS, Check RC PASS, relres 8.3e-15 /
  2.2e-14, D1, D2', D3 (16 standing, 1 regained) PASS, INSIDE 16 / 20 / 18 of 40 (16 / 18 / 19). CLASS DIFF3 against FCL1: 4 sign,
  51 move of 624. The R0 and MCE cells equal the workspace landing-form panel.
- 14:05: tail done (`evidence/t3_close/landing_tail_AUL1.log`): eight example reports carry 75 lines; Check SEC, IOA, CA PASS;
  guard sweep 32 PASS / 12 non-PASS / 1 allowed (`sweep_AUL1_tail.txt`), all twelve bookkeeping (B, U, W, BR, DN, RH, KL, DD-DESC,
  MJ, TT, S10T, RDP-H). 14:11: `evidence/W1_only_AUL1.txt` 2.598e-13, true. 14:13: `evidence/gsus_AUL1/`: year-25 GDP -0.044 % at
  the loading 1.2 (+0.018 on FCL1; -0.011 in the dev-tier read before the landing, which ran on the parameter variant and not on
  the re-estimated landing form: a miss of the test's design).
- Band verdicts that changed (R0 / MCE / HY). Into the band: CPI after a 10 % appreciation (R0 and MCE; -0.69 / -0.71 / -0.67 pp),
  MCE CPI per +100 bp (-0.144), the MCE policy rate after government spending (+0.279, by 0.001). Out of the band: imports per
  +100 bp in all three (-0.226 / -0.227 / -0.230 % against an edge of -0.25).
- Sign cells: R0 consumption after the appreciation (the later rise, +0.14 at Q54, was the larger lobe; now the early fall, -0.16 at Q6,
  is, and the later rise is +0.12 at Q60); HY real exchange rate and government investment after a consumption shock, HY 10-year yield after an efficiency shock
  (lobe switches of 0.02 to 0.13).
- After an inflation-anchor shock dwelling investment is -0.07 / -0.28 / -0.06 % (-0.16 / -0.27 / -0.15): R0 and HY further from
  MCE on that arm. Not attributed.
- 14:15 to 14:21: the control on the landed model at 1.0, 0.9, 0.8: -0.017, -0.004, +0.009. 14:22 to 14:35: Tier D (R0 + MCE)
  at 0.9 (`evidence/audit2/tierD_GA3a.txt`): 0 sign, 5 move of 403, all after government spending (exports R0 -0.175 -> -0.129,
  MCE -0.198 -> -0.157; real exchange rate -0.82 -> -0.66, -0.76 -> -0.62). NOT landed: one light battery a batch; put to the
  principal.
- Bookkeeping: Check B (verdict `pQ_nm/tau_GST_gap`; pin rows `ih` 10 of 11, `pQ_nm` 14 of 15), Check MJ (verdict, `--repin`),
  Check BR (`au_pq_rer` RULED), Check DN (lines 3, 11, 12), notes on lines 71, 73, 74, line 75's reads from the class table and
  the loading's control; KL, DICT, DD-DESC then DD-APP, TT, S10T, RDP-H regenerated; Check I counts in four paper lines
  (542 endogenous, 95 auxiliaries); Check U quote 30.36 %; Check W drift saved and the record re-frozen under §1.-1177; the
  CURRENT STATE header; the allow row's wording.
- Probes outside every battery: `mce_wedge_probe.m` (dwelling `dl`; the growth variable read from the joint and asserted) and
  `pf_price_host_rate_probe.m` (control A-C1 expects `AU_ELS_L` for mining) updated; `mce_native_xcheck_probe.m` left, it stops
  at its own assertion.
- 14:36 to 14:57: `mce_wedge_probe` re-run on the landed joint (its tracked report was the model of 2026-10-09's; copy in
  `evidence/audit2/mce_wedge_report_before_AU2_model_77c2f1ad9268.txt`): gates ALL PASS; largest IRF wedge 9.1e-05 a quarter
  (consumption, ratio 0.28); dwelling 7.8e-06 (0.09), mining 6.2e-06 (0.06); 2.3e-03 in dwelling investment on the October
  model. The regime table's note regenerated; disclosure line 9 re-quoted. `pf_price_host_rate_probe.m`'s edit NOT run.
- 14:58 to 15:01: register §1.-1177 (R439) inserted; rulings index 430; the three R0 example reports re-run on the final
  disclosure text (twice: line 9 was re-quoted after the first pass). Guard sweep 44 PASS / 0 non-PASS / 1 allowed
  (`evidence/guard_sweep_after_AUL1.txt`). Check G on the added lines (temporary index): one reviewer-proposed value in
  `FINDINGS.md` marked; clean.
- Not done: the other forward walls, the long-run probe, the phase close, the At a Glance page, paper prose. Open for the
  principal: `au_ga_theta` 1.2 against about 0.9 on this model; row A1. Nothing committed since 6a1e1c4d3.

## Batch A1: the consumption target in the reference models' form; the loading re-calibrated (2026-11-15 afternoon)

- The principal, on the two decisions put after AUL1: "implement what you recommend on those decisions. on target variables, when
  in doubt, refer to ECB/FRBDF models for their targets. do either of them iclude potnetial output?"
- The references read (`references/wp736.pdf` eq. 59-60 and section 4.3.3; `FR-BDF-update.pdf` eq. 33-34; `ecb-base.pdf` eq. 5 and
  B.42-B.46; `ecb-mc.pdf` Appendix E, `DE_HH_EDIR`): all three carry potential or long-run output in the consumption target, as the
  denominator of the income ratio AND as the add-back, so the long-run target is actual income. Spec `specs/ROW_A1.md`.
- 15:17 to 15:38, dev tier on AUL1 (`evidence/a1/tierD_A1V1.txt`, `tierD_A1F4.txt`). The ratio on potential with the mining
  correction off (the audit's variant A1b, now on the model after row F1): consumption after a permanent commodity rise R0 +0.545 ->
  +0.815 %, MCE +0.513 -> +0.658 % (it was +1.02 in R0 before F1). With F4 as well (residents' mining income net of tax): +0.768 /
  +0.616. F4 left out: at source it needs the fiscal block's derived tax shares inside the sector-layer build.
- The landing form: `AU_HYDEEP = log(AU_HH_YPOT) - AU_ELS_L - X_AU_HYREF`, subtracted from the income ratio, gap form on row KD's
  pattern (`tools/apply_A1.py`). Household potential keeps its mining correction (it now divides the ratio too).
- 15:39 to 15:53, `tools/a1_ws_test.sh grid` (`evidence/a1/`): workspace pilot ALL PASS; the joint differs from the live one by the
  row's own nine lines, no coefficient re-estimates. The no-shock path against the live tree's is NOT a clean comparison (the
  workspace joint has another hash, so the launch calibration reads STALE and the discrepancy share path is held; the reference
  paths themselves differ): compared instead in ONE tree with the gate on and off (`noshock_ws.txt`, `noshock_ws_gate_off.txt`,
  `tools/noshock_dump.m`): Q1 and Q2 identical, consumption at most 0.0013 % apart (years 20 to 30), GDP 0.0004 %.
  Row GA's control on the workspace form: year-25 GDP -0.034 % at 1.2, -0.005 at 1.0, +0.010 at 0.9, +0.024 at 0.8. The rule's
  value WITH row A1 in is 1.0, not the 0.9 read on AUL1.
- 15:54 to 16:12, `tools/a1_ws_test.sh final 1.0`: pilot ALL PASS; joint diff 11 lines; control -0.005; panel against the record,
  R0 and MCE (`A1_landing_form_panel_diff.txt`): 6 sign, 47 move, 46 peak-quarter of 403. Consumption after a permanent commodity
  rise R0 +0.712 % at Q106, MCE +0.664 % at Q49 (0.72 is the plausibility bar); after a permanent efficiency rise R0 +1.03 % at
  Q55 (it was +0.90 at Q160 and still rising), GDP +1.03; per +100 bp MCE imports -0.196 % (-0.227). Check SEC and Check IOA PASS.
  R0 long-run mini, four arms: 91 PASS, 1 FAIL (the appreciation arm's net foreign assets, still moving; a standing row).
- 16:14, the commodity arm decomposed on the final form (`irf_totperm_A1_final.txt`, R0, Q80, log points x 100): target +0.51 =
  income present value +0.47 + add-back and trading-gain term +0.06. The ratio +0.49 = measured income +0.29 (transfers +0.19,
  property +0.10, labour 0) + 0.20 (household potential fell: the mining correction). The trading-gain term (the public share) is
  +0.26 inside the add-back. Consumption +0.68 sits above its target +0.51 because the host's output-gap leg acts on a permanent
  output gap of +0.33 pp (disclosure line 7's class): 0.08 x 0.33 / 0.12 = 0.22.
- 16:14: disclosure line 76 written (workspace numbers, to be re-quoted), two notes on line 75. `apply_A1.py --root` on the LIVE
  tree with `--ga 1.0` (`evidence/a1/live_apply_A1.txt`): both source files byte-identical to the tested workspace copies.
- 16:15: `tools/a1_landing_chain.sh` started: light battery YTL1, the landing tail, `w1_only`, the control on the landed model.
- 16:15 to 17:22, battery YTL1 (`auspac/ledger/logs/YTL1.light.txt`): `LIGHT VERDICT: CONVERGES` in R0, MCE and HY, 67 min, joint
  0894983795b0 (byte-identical to the workspace joint). Pilot PASS; Check RC PASS (YUP -0.0423124, NADD -0.000429867; AUL1's
  -0.0423084, -0.000429950); relres 7.1e-15 / 2.1e-14; D1 PASS; D2' PASS, 0 implausible; D3 PASS (18 standing, 0 regained);
  INSIDE 16 / 20 / 18 of 40; 7 sign, 46 move of 624 against AUL1.
- 17:22 to 18:15, tail: eight EXAMPLE reports carry 76 lines; Check SEC, IOA, CA PASS; W1 alone 3.698e-13
  (`evidence/W1_only_YTL1.txt`); the control on the landed model GDP -0.008 % at year 25 (`evidence/gsus_YTL1/`; -0.005 in the
  workspace, whose launch calibration was stale).
- Class table R0 / MCE / HY (AUL1): commodity-rise consumption +0.704 / +0.656 / +0.676 at Q103 / Q46 / Q102 (+0.545 / +0.512 /
  +0.518), bar 0.72; efficiency consumption +1.026 / +0.947 / +1.015 (+0.904 / +0.919 / +0.913), GDP +1.025 / +1.009 / +1.022;
  per +100 bp consumption -0.212 / -0.229 / -0.224; MCE imports -0.197; G-arm real exchange rate -0.71 / -0.67 / -0.74 (-0.82 /
  -0.76 / -0.83), exports -0.14 / -0.17 / -0.15; MCE policy rate after G +0.2845, 0.005 past the band's edge (was 0.001 inside);
  MCE policy rate after the commodity rise +0.146, into its band. Sign cells: MCE GDP after world demand (+0.028 @Q3 -> -0.028
  @Q78), MCE 10-year yield on three supply arms, exports after a term-premium shock (MCE, HY), R0 government investment after a
  market-price shock: lobe switches of 0.01 to 0.04.
- 18:16 to 18:47, bookkeeping: Check DN (lines 11, 12 re-quoted; line 76's effects from the class table; notes on 70, 74, 75);
  KL, DICT, TT, S10T, RDP-H, DD-DESC then DD-APP regenerated; Check I counts (543 endogenous, 448 declared, 214 exogenous, 814
  parameters); Check U quote 30.32 %; Check W drift saved, record re-frozen under §1.-1178; register §1.-1178 (R440) and the
  CURRENT STATE header; rulings index 431; allow row wording; the three R0 EXAMPLE reports re-run on the final text. Guard sweep
  44 PASS / 0 non-PASS / 1 allowed (`evidence/guard_sweep_after_YTL1.txt`). Check G on the added lines (temporary index): clean.
- Not done: the other forward walls, the long-run probe, the phase close, the At a Glance page, paper prose. Recorded and unfixed:
  F4, F3, C2. Nothing committed since 6a1e1c4d3.

## After YTL1: reads, no landing (2026-11-15 evening)

- The principal: "keep working on improving the model along the lines you have been or any other issues you have found"; then
  "while you wait you could read the EMMA or AUSM model details for ways to handle the flow of incomes in a macro-econometric model".
- 18:57 to 19:07, Tier D null control on YTL1 (`NULLYTL1`): 0 sign, 0 move, 0 peak-quarter of 403; R0 long-run mini 91 PASS / 1 FAIL.
  The record panel cache is rebuilt on joint 0894983795b0.
- 19:08 to 19:50, the FULL long-run probe on the landed joint, run in the dev workspace (the live tracked report and `lr_pin.txt`
  are COF1's and untouched; copy `evidence/lr_YTL1/lr_neutrality_report_YTL1_devws.txt`): 1100 PASS, 19 FAIL (29 on COF1), 0 absent,
  18 arms x 3 regimes. Rows not passing 99 (119): 43 healed, 23 new. Healed: net foreign assets after the rate, consumption,
  appreciation and market-price shocks, and most rows after government spending. New and worth knowing: non-mining capital after
  the permanent supply shocks is further from +1 in MCE (+0.92 to +0.94 at year 50 against +0.95 to +0.96; slower, still rising);
  the real wage after the temporary trend-unemployment shock is still +0.025 at year 50 in R0 and HY (tolerance 0.01; it passed on
  COF1); four small rows after the inflation-anchor shock at 0.010 to 0.015. No new long-run drift.
- 18:54, a closure of the permanent output gap through the equilibrium exchange rate, tested and dropped (`evidence/ib/`).
- EMMA and AUS-M read for the flow of incomes: `evidence/income_flows/EMMA_AUSM_INCOME_FLOWS.md` (the table; what it says about
  F3, C2, F4, D4; a first income account on the commodity arm).
- 19:54 to 20:10, dev tier: the transfer-route row (R0 +1.013 %, MCE +0.878 % consumption after the permanent commodity rise: over
  the 0.72 bar, NOT landed, the principal's decision) and the owners'-income row (no class cell moves; net foreign assets on the
  commodity arm settle at +1.3 % of GDP instead of about -1.3 %; kept unapplied). `tools/dev_patch_tg.py`; `tools/irf_vars.m`
  takes a quarter grid (`IV_Q`).
- Nothing applied to the live tree, nothing committed since 6a1e1c4d3.


## Batch TR: built, applied, and the first full battery TGF1 (2026-11-15 night to 2026-11-16)

- The principal, 2026-11-15 about 20:30: "commit and push. then continue working, i am off to sleep. run whatever tests/probes you
  need. we need to continue working towards a completed, ready to use model, dont pause for review. ill check in in the morning when
  i wake up". Committed and pushed as 050e77c72. Later work of the night is NOT committed.
- 20:40 to 21:30, the landing form of rows TR and C2 (`specs/ROW_TR.md`, `tools/apply_TR.py`, `tools/tr_ws_test.sh`): gap form
  for the target's add-on and for the transfer law's new term; the owners' history and reference path from the same equation.
  Workspace test `TRC2` (`evidence/tr/TRC2_*`): pilot ALL PASS, 0 of 136 legs moved; joint diff 18 lines, no coefficient
  re-estimates; no-shock path with the gates on and off 4e-06 (consumption) and 1e-06 (GDP) apart; row GA's control GDP -0.007 % at
  year 25, so the loading stays at 1.0; panel against the record 0 sign, 16 move, 15 peak-quarter of 403; Check SEC and IOA PASS.
- 21:33, applied to the live tree (`evidence/tr/live_apply_TR.txt`); the two edited files are byte-identical to the workspace's.
- 21:34: the laptop was found on battery power (83 %); mains came back before 00:06 (80 %, AC attached).
- 21:35 to 00:06, full landing battery `TGF1` (`auspac/ledger/TGF1.done`, `evidence/TGF1.out`), joint 651b1b388764 (byte-identical
  to the workspace joint). Pilot ALL PASS. D1 PASS. D5 PASS: W1, W2, W3a to W3c true (read line by line in
  `auspac/gates/pf_gates_auspac_report.txt`); W3e open as before, on the price host only (rho 0.998 against the bar 0.99288; its
  witness 2.8e-03 against the bar 3e-03, 1.6e-03 on the last full battery). D3 PASS (18 standing, 0 regained). D4 PASS.
  **D2' NOT MET**, as expected: consumption after the permanent 10 % commodity rise +0.956 / +0.837 / +0.910 % (R0 / MCE / HY)
  against the bar 0.72. **D0 FAIL, 6 new rows** (below). INSIDE 16 / 20 / 18 of 40, the counts of YTL1. Against YTL1's table: 0
  sign changes; 25 cells move by 0.02 or more, all on the commodity-rise and appreciation arms.
- **TGF1 ran on a STALE launch calibration** (my error, the one of COF1, stage F above): `run_step_fast.sh` does not recalibrate,
  the battery's pilot built the new joint, and every later leg printed `rebase_calibration.txt STALE` and held the nominal
  discrepancy share at its launch value. At COF1 that frame moved permanent-arm class cells by up to 0.006 and long-run rows by up
  to 0.004. So TGF1 is NOT the record: the battery is re-run on a fresh calibration (`tools/tr_full_chain.sh`, tag TGF2).
- **The six new D0 rows, and where they come from.** Five are on YTL1 already (the full long-run probe run on YTL1 in the dev
  workspace, `evidence/lr_YTL1/`), so they entered between COF1 and YTL1 (rows TX1, FC, AU2 and A1, all landed on light batteries,
  which do not run the long-run probe); batch TR moves each by 0.006 or less. The sixth crossed its tolerance by 0.0002.

| row (tolerance) | COF1 | YTL1 (workspace) | TGF1 | R0 at Q400 (diagnostic) |
|---|---|---|---|---|
| population B / R0 / non-mining capital, required +1 (0.05) | +0.960 | +0.951 | +0.950 FAIL | +0.957 PASS |
| participation / MCE / non-mining capital, required +1 (0.05) | +0.950 | +0.922 FAIL | +0.917 FAIL | MCE itself +0.919 at Q400: SETTLED, a level shortfall (R0 sibling +0.956 PASS) |
| trend unemployment A / R0 / non-mining capital, required +1.038 (0.05) | +0.999 | +0.988 FAIL | +0.986 FAIL | +0.994 PASS |
| trend unemployment B / HY / real wage level (0.01) | -0.006 | +0.016 FAIL | +0.016 FAIL | HY itself PASS at Q400 (R0 sibling +0.0005) |
| trend unemployment B / HY / real wage (0.01) | +0.002 | +0.026 FAIL | +0.026 FAIL | HY itself PASS at Q400 (R0 sibling +0.001) |
| trend unemployment B / R0 / real wage (0.01) | -0.001 | +0.025 FAIL | +0.025 FAIL | +0.001 PASS |

  The 400-quarter R0 diagnostic (`evidence/lr_TGF1/lr_T400_R0_diagnostic_TGF1.txt`, four arms, dev workspace, a diagnostic and not
  D0; it too ran on the workspace's stale calibration): every row of the four arms passes. So the rows are slow convergence, not a
  level trace: capital settles at +0.957, inside the tolerance (the home-only composition of R430), and the real wage after the
  temporary shock returns. [stated for R0; the MCE and HY rows are read from their R0 siblings unless the forward diagnostic below
  solves]
- Check H failed on H3: `AU_TGAIN` was the first residual-free identity to read a parameter assigned as arithmetic on other
  parameters (`au_tg_res`), which the guard's parser read as unknown. The parser now resolves such assignments; the identity is
  evaluated on history and holds (291 evaluated; `auspac/aux/check_identity_histories.py`). The owners' identity with depreciation
  netted out also holds on its history.
- Check RP (a disclosure ratchet): the non-market price relative to the market price after the commodity rise is -0.35 / -0.27 /
  -0.33 % at year 50 (-0.24 / -0.20 / -0.22 on YTL1): a larger permanent demand gain. To be re-pinned on the record battery.
- **The forward 400-quarter diagnostic (00:11 to 03:35; `evidence/lr_TGF1/lr_T400_MCE_HY_diagnostic_TGF1.txt`).** Two arms
  (participation, temporary trend unemployment) in MCE and HY, dev workspace, stale calibration: a diagnostic, not D0. The real-wage
  rows after the temporary trend-unemployment shock pass at Q400 in MCE and HY (+0.0005..+0.0013), as in R0. Non-mining capital
  after the participation shock in MCE is +0.919 at Q400 (+0.917 at Q200): SETTLED, so that row is a level shortfall and not slow
  convergence (HY +0.954 and R0 +0.956 pass). This corrects the sentence above the table for the MCE row. COST: 3.4 hours of the
  one MATLAB slot (12,627 perfect-foresight solves). Read Q400 in R0 only in future.

## Batch TR landed on the full battery TGF2 (2026-11-16, 03:39 to about 07:30)

- **TGF2 (`tools/tr_full_chain.sh TGF2 auspac/ledger/logs/TGF1_pilot.log`; `evidence/TGF2.out`, `auspac/ledger/TGF2.done`).**
  Recalibration 03:39 to 04:08: Check RC PASS (YUP -0.0423125, NADD -0.000429846). Battery 04:08 to 05:54, TGF1's pilot log reused
  on the same joint blob (R417). STALE lines in the battery's logs: 0. Pilot ALL PASS; D1 PASS (relres 9.1e-15); D5 PASS, the walls
  report read line by line (W1 true 4.4e-13, W2 true, W3a to W3c true, W3e false on `AU_PQ_NM` only, 0.99633 / 0.99796 against
  0.99288, witness 2.66e-03 against 3e-3); D3 PASS (18 standing); D4 PASS; INSIDE 16 / 20 / 18 of 40. **D2' NOT MET**: consumption
  after the permanent commodity rise +0.9502 / +0.8347 / +0.9051 % (R0 / MCE / HY), 3.96 / 3.48 / 3.77 times the far edge 0.24.
  D0: the same six new rows as TGF1 (the table above; values within 0.001). Against YTL1's class table: 0 sign, 25 move cells, all
  after the commodity rise and the appreciation.
- **The income account on the landed model (`tools/income_account_dump.sh TGF2`, R0,
  `evidence/income_flows/totperm_income_account_TGF2.txt`).** Consumption after the commodity rise +0.01 / +0.17 / +0.47 / +0.89 /
  +0.82 % at Q8 / Q20 / Q40 / Q80 / Q200 (YTL1 +0.12 / +0.30 / +0.48 / +0.68 / +0.63). The path is slower early and larger late:
  the add-on moved with A$ commodity prices in the quarter, the budget pays out as its debt falls. At Q20, the horizon of the
  comparator's +0.24, the model is at +0.17; the D2' test compares the comparator's five-year value with the model's largest move
  over 50 years (Q91). The real transfer gap at Q80 +0.049 (+0.015); the owners' income 0.63 % of GDP (0.71); net foreign assets at
  Q200 -0.04 % of GDP (-1.45).
- **Hand acts.** `check_lr_neutrality.py --repin` (18 open of 1,119; 29 before; 18 healed), then the six owners by hand in
  `auspac/aux/lr_pin.txt`: the three capital rows to R430, the three real-wage rows to R436's family (`evidence/lr_TGF2/`).
  `check_relative_prices.py --repin`. The scoreboard after: NO KILL, D0 OPEN, D2' NOT MET, D2 INSIDE -2 in R0 against its pin
  (`evidence/TGF2_scoreboard_after_repin.txt`). The three-regime pin was NOT re-pinned (the model is provisional).
- **Ruling R441 (agent-recommended, PROVISIONAL)**, register §1.-1179; disclosure line 77 (and notes on lines 4, 11, 12, 76).
  The 0.72 bar is not moved and not ruled on.
- **Bookkeeping.** KL, TT, S10T, DD-DESC, DD-APP regenerated; Check I counts in four paper lines (545 / 449 / 216 / 816); Check U's
  three quotes (the forward exhibit's business investment -0.5995, GDP -0.2043; parity-1 30.21 %); Check W drift saved and the
  record re-frozen under §1.-1179; rulings index (R441, hand row); the allow row (77 lines). The landing tail was started at 05:59,
  stopped at 06:04 to correct three statements in line 77 (the Check RP object was mis-named; two rounded numbers) and restarted
  at 06:07 on the final text.
- **Landing tail (`evidence/t3_close/landing_tail_TGF2.log`, 06:04 to 06:57).** Eight EXAMPLE reports: each carries all 77
  disclosure lines. Check SEC PASS, Check IOA PASS. **Check CA FAILED** (S2 deviation residual 7.7e-02 on the commodity arm): the
  guard recomputed the owners' income on the surplus gross of depreciation, the form before row C2. Not a model defect: the guard
  and `auspac/probes/ca_account_probe.m` now carry the depreciation term (three price columns and the lagged mining stock in the
  dump; negative control S6c, the owners' leg without depreciation, reproduces 7.726e-02). Sector probes re-run (07:01,
  `evidence/t3_close/sector_probe_TGF2_rerun.log`): Check CA PASS, the external account closes to 3.3e-14 on six arms; SEC and IOA
  PASS. My omission: Check CA was not among the workspace tests before the battery (`specs/ROW_TR.md` lists SEC and IOA only).
- **Final guard sweep (`evidence/guard_sweep_after_TGF2.txt`, 07:02): 44 PASS / 0 non-PASS / 1 allowed** (Check SCN S8 on the ten
  PHASE reports, 50 disclosure lines against 77, until 2026-11-28). Check G on the uncommitted tree through a temporary index:
  added prose agrees with the live model.
- **Dev-tier null control and paths on the new record (07:03 to 07:22).** `DEV_MCE=1 run_dev.sh NULLTGF2`: 0 sign, 0 move, 0
  peak-quarter of 403 cells (`evidence/tr/tierD_null_TGF2.txt`). Paths with `DEV_PATHS` on the commodity rise and the appreciation
  (`evidence/tr/TGF2_paths_totperm_eps_s_R0_MCE.txt`): consumption after the commodity rise at Q8 / Q20 / Q40 / Q80 is +0.01 /
  +0.17 / +0.47 / +0.89 % in R0 and +0.45 / +0.73 / +0.83 / +0.82 % in MCE. So at the comparator's five-year horizon R0 is under
  the comparator's +0.24 and MCE is three times it (+0.56 on YTL1): households that anticipate the budget's payout spend it early.
  Line 77 and the register carry both numbers; the tail was re-run in full on that text (07:23 on).
- **Final tail on the final text (07:21 to 08:14, `evidence/t3_close/landing_tail_TGF2.log`; the first full tail is kept as
  `landing_tail_TGF2_first.log`).** Eight EXAMPLE reports carry all 77 lines; Checks SEC, IOA and CA PASS; guard sweep 44 PASS /
  0 non-PASS / 1 allowed (`evidence/guard_sweep_after_TGF2.txt`). Batch TR's landing is complete. Nothing committed.
- **At a Glance page, version 37 (09:00).** `run_glance_r0.sh` on the live model (0 failed rows), `glance_irfs.py`, then
  `make_model_glance.py`; republished to the same link on joint 651b1b388764 (449 equations, 816 parameters). The page had not been
  refreshed since NTL2.

## Ruling R442: batch TR is kept (2026-11-16 midday)

- Committed and pushed as fa05e167e at the principal's instruction ("Push and commit then tell me what is left").
- The principal on the plausibility bar: "The plausbility bar is fine, i agree with you". Recorded as R442 (register §1.-1180): the
  batch stays, the excess over 0.72 on the commodity arm's consumption is accepted, the bar's number is unchanged and D2' keeps
  printing NOT MET on that cell. Not ruled: the six long-run row owners, R438, R436, R429.
- Disclosure lines 77 and 4 edited; KL and the rulings index regenerated; the three R0 EXAMPLE reports re-run
  (`evidence/t3_close/ex_*_R442.log`); guard sweep 44 PASS / 1 allowed (`evidence/guard_sweep_after_R442.txt`). Uncommitted.

## Batch FI: company tax paid by owners (row CT), interest to a private account (row GI): built and tested, NOT landed (2026-11-16 afternoon)

- The principal: "Go" (on "the two fiscal income-flow rows ... tested in the dev tier before any battery"). Spec `specs/ROW_FI.md`.
- **Sizes on the record (`evidence/fi/base_cit.txt`, `base_mon.txt`, R0).** A company-tax rise of 1 pp of the gap improves the
  budget by 0.18 % of GDP and RAISES consumption (+0.07 % at year 5, +0.09 % at year 10): nobody pays the tax and the stabiliser
  hands it to households. The government's interest rate moves +0.005 %/q at most after +100 bp, so the interest flow on a rate
  shock is about 4e-05 of GDP.
- **The reference models** (an agent read of the four papers; equations and pages in the spec): none routes government interest
  who-to-whom; FR-BDF pays each sector a rate on its own financial wealth. Company tax: FR-BDF lowers dividends gradually;
  ECB-BASE and ECB-MC key dividends to the surplus before tax; EMMA and AUS-M pay owners after tax.
- **Tier D, the sizing form** (`tools/dev_patch_fi.py`, `evidence/fi/tierD_FI1.txt`): 0 sign, 2 move of 403; the control -0.005.
- **The landing form in the workspace** (`tools/apply_FI.py`, `tools/fi_ws_test.sh FI2`, 14:00 to 14:18): pilot ALL PASS; 14 joint
  lines; no-shock consumption 1.9e-05 apart with the switches on and off; panel 0 sign, 2 move; control -0.005; SEC and IOA PASS; CA
  closes on seven arms (direct call); the company-tax arm's consumption +0.02 / +0.04 % at years 5 / 10.
- **Guards updated before any battery:** `auspac/aux/check_ca_account.py` and `auspac/probes/ca_account_probe.m` carry row CT's
  owners' term, a company-tax arm and the control S6d, conditional on the row being compiled (PASS on the live model, 6 arms).
- A wrong run, deleted: a held `res_AU_G` in `irf_vars` is not a sustained-spending arm (the residual accumulates); the control arm
  is `comparator_arms_probe_x`'s.
- **Forward walls alone on the workspace form with both rows (14:19 to 14:46, `evidence/fi/FI2_pf_gates_workspace.txt`): VOID.**
  W3e's witness on the consumption host 3.11e-03 against the bar 3e-3 (2.66e-03 on the record). The horizon move is unchanged; its
  divisor, the peak of the consumption target's response to the commodity rise, is 16 % smaller. Attributed to row GI by
  construction (row CT is zero on that arm), not by a GI-only run.
- **Row CT alone (`fi_ws_test.sh FI3 --rows CT`, 14:47 to 15:04):** pilot ALL PASS; 7 joint lines; no-shock path IDENTICAL with the
  switch on and off; panel 0 sign, 0 move of 403; control -0.007; SEC, IOA PASS; CA closes on seven arms (direct call), S6d fires.
  The script's own no-shock comparison failed for this form (it sets both switches off and row GI's does not exist); the off pass
  was re-run by hand with the one switch.
- **Recommendation put to the principal:** land row CT alone on one light battery; close row GI by measurement.


## Row CT landed on the light record CITL1; row GI closed by measurement (2026-11-16, 15:10 to 18:35)

- The principal: "land" (on "Land row CT alone on one light battery. Close row GI by measurement"). Ruling R443, register §1.-1181.
- `tools/apply_FI.py --root <live tree> --rows CT`: the two source files byte-identical to the tested workspace (FI3) copies.
- 16:03 to 17:10, light battery CITL1 (`auspac/ledger/logs/CITL1.light.txt`, `evidence/CITL1.out`): `LIGHT VERDICT: CONVERGES` in R0,
  MCE and HY, 66 min, joint ea271379eb58. Pilot PASS; Check RC PASS (YUP -0.0423125, NADD -0.000429846); relres 6.6e-15 / 2.2e-14;
  D1 PASS; D2' NOT MET, 3 instances (R442's cell); D3 PASS (18 standing); INSIDE 16 / 20 / 18 of 40; class table against TGF2
  0 sign, 0 move, 0 lost, 0 gained of 624 (a line diff of the report: stamps, solver residuals and the hash only). STALE lines: 12
  in the pilot log (before the recalibration leg, as at YTL1 and AUL1), 0 in the others.
- Why nothing moves: the tax gap's law has its own residual only (the cyclical coefficient is zero in the compiled model).
- 17:11, the company-tax arm on the landed model, R0, switch on and off (`evidence/fi/CITL1_cit_arm_on.txt`, `_off.txt`):
  consumption +0.02 / +0.04 % at years 5 / 10 (+0.07 / +0.09 off); foreign owners -0.035 % of GDP at Q1, residents 0.165;
  property income -1.46 % at Q1; business investment -0.17 % at year 5 (-0.16); net foreign assets +0.40 % of GDP at year 5 (-0.05).
- 17:12 to 17:24, the forward walls alone on the landed model, BEFORE the disclosure line (`evidence/pf_gates_CITL1.txt`; TGF2's
  `evidence/pf_gates_TGF2.txt`): token WALLS MISS — MEASURED, ATTRIBUTED, as on TGF2. W1 3.236e-13; W2, W3a to W3c true; W3e false
  on the price host only (open by ruling), witness 2.66e-03 against 3e-3, INVARIANT. Run because the wall that went VOID with both
  rows had not been read with row CT alone.
- 17:25, disclosure line 78 and the note on line 74 written; register §1.-1181 and the CURRENT STATE header; KL; rulings index
  (R443); Check DN PASS.
- 17:25 to 18:29, `tools/co_landing_tail.sh` (`evidence/t3_close/landing_tail_CITL1.log`): eight EXAMPLE reports carry 78 lines;
  Check SEC PASS; Check IOA PASS (7 arms); Check CA PASS on 7 arms (2.8e-14 / 2.3e-14; S6d 3.5e-02). The tail's own sweep: 42 PASS,
  2 non-PASS (Check W, the refreeze owed; DD-DESC, regenerated before the provenance class of the new switch was written).
- 18:30, bookkeeping: DD-DESC then DD-APP, TT, S10T; Check I counts (545 / 449 / 217 / 817) in four paper lines; Check U PASS, no
  quote moved; Check W drift saved (`evidence/check_W_drift_before_refreeze_CITL1.txt`, solver-floor lines) and re-frozen under
  §1.-1181; allow row wording (78 lines). Guard sweep 44 PASS / 0 non-PASS / 1 allowed (`evidence/guard_sweep_after_CITL1.txt`).
  Check G on the added lines (temporary index): clean.
- Not run: the long-run probe; MCE and HY on the company-tax arm; the phase close. Nothing committed since fa05e167e.

## Batch OI: the open items after CITL1, and the dwelling re-open (2026-11-16 18:55 to 2026-11-17 morning)

- The principal: "commit and push, then tackle the open items" (commit 609bb05db, pushed); then an RBA multi-industry DSGE chart of a
  +100 bp shock; "imputed rents to households is in the household incoem account spreadsheet from national accounts"; at night "push
  through any remaining open rows, then re-open the dwellings investment volume equation reponse. then do any remiaing open rows in
  the push to make this a production ready model". Spec `specs/ROW_OI.md`; evidence `evidence/oi/`, `evidence/ih/`.
- 18:58 to 19:16, dev tier: the null control on CITL1 (0 of 403); `au_trx_on` off (`tierD_trx0.txt`): R0 consumption's first fall
  after a 10 % appreciation -0.081 -> -0.157 %, MCE unchanged: the MCE-to-backward gap is row TR.
- 19:17 to 19:25, row RY's sizing form (`tierD_RY1.txt`): 0 / 0 / 0 of 403; commodity consumption +0.950 -> +0.935 (R0).
- 19:27, the chart against AUSPAC's R0 arm (`rba_msm_compare.md`; the first guess at the model, Rees-Smith-Hall, was wrong and is
  corrected in the file).
- 19:28, a first workspace run of row RY stopped on my apply script's own guard (it looked for "ROW CT " and the row is written
  "ROW CT."); re-run 19:29 to 19:53 (`RY2_*`): pilot ALL PASS, panel 0 / 0 / 0, no-shock levels to 1e-6.
- 19:53 to 20:11, row DW in the workspace (`DW1_*`): pilot ALL PASS; panel 0 sign, 5 move, 16 peak-quarter; consumption at year 20
  after the efficiency rise +0.95 beside GDP +1.01 (flagged); R0 long-run mini, five arms, 92 pass / 0 fail.
- 20:16 to 20:30, the dwelling data test (`tools/ih_target_t0.m`, five parts) and the decomposition of the rate arm; an agent read of
  the reference models' housing-investment equations (`evidence/ih/reference_models_housing_investment.md`).
- 20:19 to 20:58, dev tier for row IHR (`tierD_IHR*.txt`). A wrong run, recorded: `DEV_SWEEP` applies its values before the patch,
  so two variants that set the patch's new parameter printed an assertion and "0 move" (vacuous); re-run with the values set inside
  the patch. The pair alone -0.39 / -0.48 %; with a house-price level leg -0.46 / -0.56; with a speed of 0.10 as well -0.70 / -0.74
  (neither supported by the data, not built); the house-price loading at -0.52 / -0.8253: -0.95 / -1.07 and -1.39 / -1.55.
- 20:59 to 21:42, the three rows in the workspace with the forward walls (`OI1_*`): W2 FALSE, 1.018e-02. 21:42 to 22:22, RY + IHR
  (`OI2_*`): W2 FALSE, 1.047e-02: the dwelling row. 22:23 to 23:09, RY + DW (`OI3_*`): every wall as on the record, W2 8.16e-03.
- 23:09 to 01:45, rows RY and DW on the live tree, the full battery OIF1 on a fresh calibration (`evidence/OIF1_chain.out`,
  `evidence/oi/OIF1_reports/`): D1, D3, D4, D5 PASS, D2' NOT MET (R442's cell), **D0 KILL, four new long-run rows**; consumption after
  the efficiency rise +0.94 at Q100, Q160 and Q200 (the record, TGF2's long-run report: +0.99 / +0.96 / +0.96 in R0). Row DW REVERTED (the two files restored to the commit, row RY re-applied).
- 01:46 to 02:53, light battery RYL1 on row RY alone: CONVERGES, joint aea17681d2af; against the committed CITL1 table 0 sign,
  0 move of 624. 02:54 to 03:06, the forward walls alone: W1 2.7e-13, W2 8.94e-03 true, witness 2.63e-03.
- The tracked reports the killed battery wrote and nothing re-wrote (the long-run report, the forward exhibits, sensitivity, coherence,
  `consumption_joint_pf.mod`, the provenance table) restored to the commit.
- 03:07 to 03:52, rows IHR and IHK (stock term 1.5, first form) in the workspace (`OI4_*`): W2 TRUE, 8.77e-03; dwellings per +100 bp
  -0.50 / -0.44 % then +0.11 / +0.08 at year 15 while the stock is rebuilt. Check SEC S3 FAILED: dwellings +0.39 after a permanent
  global efficiency rise (wall 0.85..1.15): the first form measured the stock against a fixed path. Corrected: the stock over the
  efficiency-labour trend.
- 03:56 to 04:03, the null control on RYL1 (`tierD_null_RYL1.txt`): 0 of 403. 04:03 to 04:48, rows IHR and IHK, the corrected form
  (`OI5_*`): pilot ALL PASS, Check SEC PASS, every forward wall as on the record (W2 8.774e-03; the monetary arm's numbers equal the
  first form's, as they should: the efficiency trend does not move on it). Not landed: for the principal.
- 04:50, disclosure line 79 final (written before the example reports), a note on line 77; register §1.-1182 and the CURRENT STATE
  header; KL; the rulings index (R444, hand row, agent-provisional); DD-DESC, DD-APP, TT, S10T; Check I counts (545 / 449 / 218 /
  818); Check U PASS; the allow row's wording (79 lines). The landing tail started 04:51.
- 04:49 to 05:45, the landing tail (`evidence/t3_close/landing_tail_RYL1.log`): eight EXAMPLE reports carry 79 lines; Check SEC, IOA
  and CA PASS (CA on seven arms, 1.4e-14 / 3.7e-14). Its sweep: Check T (two candidates from row RY's history-fill comment,
  adjudicated SCOPED in the pin), Check W (refreeze owed) and DD-DESC (regenerated after the provenance class was written).
- 05:46: Check W drift saved and the record re-frozen under §1.-1182; final guard sweep 44 PASS / 0 non-PASS / 1 allowed
  (`evidence/guard_sweep_after_RYL1.txt`); Check G on the added lines (temporary index): clean. The At a Glance page republished
  (version 39, model aea17681d2af; its R0 lines are TGF2's).
- 05:48, a three-regime long-run mini on rows IHR and IHK in the workspace (five arms; `evidence/oi/OI5_lr_mini.log`): result in the
  register entry's addendum below if it finished before the morning report.
- Not done: the long-run probe on RYL1; a battery on rows IHR and IHK; the phase close. Nothing committed since 609bb05db.
- 05:48 to 06:17, the long-run mini on rows IHR and IHK (`evidence/oi/OI5_lr_mini.log`, `OI5_lr_mini_report.txt`; five arms, three
  regimes, workspace calibration): 347 pass, 4 fail. Three of the four are standing rows of the record (R0 and MCE non-mining capital
  after the population rise, +0.945 and +0.913 against +0.950 and +0.916 on TGF2; HY net foreign assets after +100 bp still moving).
  One is new by 0.001: R0 non-mining capital after the hours rise +0.949 (+0.956 on TGF2; the R430 family). Consumption after the
  efficiency rise at Q200 +0.966 / +0.963 / +0.966 (+0.960 / +0.955 / +0.962 on TGF2); dwelling investment back at +0.99 to +1.00.
- 06:20, A CORRECTION OF MY OWN TEXT. Reading TGF2's long-run report for that comparison showed the record's consumption after the
  efficiency rise is +0.96 at Q200, not the class-table peak +1.02 I had set beside row DW's +0.94. Disclosure line 79, the register
  entry and header, the spec and the memory notes said "0.94 beside GDP 1.01 for 50 years" with an inferred dissaving mechanism; all
  corrected to the like-for-like numbers (0.02 to 0.05 lower on the whole path; the leg's own arithmetic). The D0 kill and the revert
  do not depend on it. The three R0 EXAMPLE reports re-run on the corrected line; the five forward ones re-run after.

## Rows IHR and IHK landed on the light record IHKL1; the two tests of R445 (2026-11-17, 07:15 on)

- The principal, on the morning report's three decisions: "decision: 1) land, 2) test moving after landing the dwelling plus stock
  feedback; 3) retest". Ruling R445, register §1.-1183.
- `apply_IHR.py` and `apply_IHK.py` on the live tree: the three edited files byte-identical to the tested workspace copies.
- 07:20 to 08:27, light battery IHKL1: CONVERGES in R0, MCE and HY, 67 min, joint 76ed80cb5fc7 (= the workspace joint of test OI5).
  Pilot PASS; Check RC PASS (YUP -0.0423942, NADD -0.000433365); D1 PASS; D2' NOT MET (R442's cell); D3 PASS, 17 standing, 1
  regained (MCE dwellings after a cost-push shock); INSIDE 16 / 20 / 18 of 40; against RYL1 5 sign, 31 move of 624 (28 dwelling
  investment). Dwellings per +100 bp -0.496 / -0.440 / -0.492 %.
- 08:28 to 08:39, forward walls alone (`evidence/pf_gates_IHKL1.txt`): W1 3.3e-13; W2 true, 8.773e-03; W3e open on the price host,
  witness 2.60e-03.
- 08:40, disclosure line 80 and the note on line 79; register §1.-1183 and the CURRENT STATE header; KL.
- 08:40 to 09:31, the landing tail (`evidence/t3_close/landing_tail_IHKL1.log`): eight EXAMPLE reports carry 80 lines; Check SEC,
  IOA, CA PASS.
- 09:32: rulings index (R445), DD-DESC, DD-APP, TT, S10T; Check I counts (545 / 449 / 219 / 820); Check U quote (parity-1 business
  investment 30.38 %); Check W drift saved and re-frozen under §1.-1183; allow row (80 lines). Guard sweep 44 PASS / 0 non-PASS /
  1 allowed (`evidence/guard_sweep_after_IHKL1.txt`).
- 09:33, the tests of R445 items 2 and 3 started (`tools/r445_null.sh`, `tools/phr_ws_test.sh`, `tools/oi_ws_test.sh`).
- 09:33 to 10:07, the null reads on IHKL1 (`evidence/ih/NULL_*`): null control 0 of 403; long-run mini 347 pass, 4 fail.
- 10:07 to 11:08, the house-price loading at -0.52 (`PHR52_*`): dwellings -1.04 / -1.01 %; W2 6.35e-03; the dwelling host's W3e roots
  pass; witness 2.76e-03; long-run mini 203 pass, 1 fail (the landed model's marginal row).
- 11:09 to 12:18, row DW on the landed model (`evidence/oi/DW2_*`): every wall holds; consumption after the efficiency rise within
  0.004 of the landed model; long-run mini 346 pass, 5 fail. (I started this run detached with `&`, which the harness does not
  track; a waiter job reported it.)
- 12:18 to 12:53, the loading at -0.8253 (`PHR83_*`; panel and walls): dwellings -1.48 / -1.47 %; W3e FAILS on the dwelling host
  (0.99661); witness 2.81e-03.
- Neither test is landed; both are in register §1.-1183 for the principal.
- 13:00, the principal: "ok for 1. take -0.47; for 2. land" (R446). 13:01 to 13:51, rows PHR (-0.47) and DW in the workspace, the
  landing form (`evidence/oi/PD1_*`): pilot ALL PASS (the block's test passes at t +1.95); dwellings -0.97 / -0.93 %; W1, W2 true;
  **W3e FAILS on the CONSUMPTION host, rho2 0.99420 against 0.99288**.
- 13:55, A CORRECTION OF MY REPORT. Re-reading the earlier reports host by host: the -0.52 test (`PHR52`) had ALSO failed the
  consumption host (0.99848) and -0.8253 both the dwelling and the consumption hosts. `phr_ws_test.sh` printed the dwelling host's
  line only and I told the principal that -0.52 "passes every wall"; R446's first item was given on that. Register §1.-1183, the
  spec's table and memory corrected; both test scripts now print every host. Row PHR is NOT landed; row DW alone passed every host
  in `DW2` and lands alone on a full battery.
- 13:53, rows... the first full battery for row DW (`DWF1`) started on the first form; about 13:20 the principal asked for an audit of
  the other blocks while it ran; five read-only reviewers launched (`evidence/audit3/`).
- 14:27, the fiscal reviewer's finding 5: row DW's first form scaled the pre-tax income aggregate and left the stabiliser's transfers
  and the tax leg outside. Checked against the equations: right. Battery DWF1 STOPPED in its recalibration leg (no MATLAB left
  running; no `.done`); row DW taken out of the live tree; the landed model rebuilt by the pilot (joint 76ed80cb5fc7 reproduced;
  Check RC then reads FAIL because the stopped recalibration left the calibration file for another joint: the next chain recalibrates).
- `tools/apply_DW.py` rewritten: the leg enters `AU_YH_DIS_REP` as a whole (reference `X_AU_YHDREF`), so wages, transfers with the
  stabiliser's part, property income and the tax leg are scaled alike; `AU_YH_INC_AGG` is untouched (only disposable income reads it).
- 14:17 to 15:00, the corrected row in the workspace (`evidence/oi/DW3_*`): pilot ALL PASS; panel 0 sign, 8 move, 14 peak-quarter of
  403; Check SEC, IOA PASS; W1, W2 true; W3e by host: every host passes but the price host (consumption 0.957 / 0.983); witness
  2.63e-03. Commodity-rise consumption in R0 +0.83 at Q80, +0.90 at Q120 (+0.87, +0.93 landed): the corrected form LOWERS it.
- Row GA's control on the corrected form: GDP +0.073 % at year 25 at the loading 1.0 (-0.005 landed). Grid (`DW3_gsus_grid/`):
  +0.035 at 1.25, -0.004 at 1.5, -0.043 at 1.75. The rule's value with row DW in is 1.5. NOT changed in this landing (the audit's
  finding on the stabiliser's debt term bears on the same control); disclosed and put to the principal.
- 15:05, the corrected row applied to the live tree (files identical to the workspace's) and the full battery DWF2 started
  (`tools/oi_landing_chain.sh`).
- All five audit reports in by 14:50; synthesis `evidence/audit3/SYNTHESIS.md`; reported to the principal.

## Row DW landed PROVISIONAL on the full battery DWF2 (2026-11-17, 15:05 to evening)

- 15:05 to 17:30, `tools/oi_landing_chain.sh DWF2` (`evidence/DWF2_chain.out`, `evidence/dw/DWF2_reports/`, `auspac/ledger/DWF2.done`).
  Live pilot PASS, joint 124cabfbb2df identical to the workspace's; Check RC PASS (YUP -0.0424003, NADD -0.000433362); STALE lines 0.
  D1 PASS (relres 8.0e-15); D3 PASS (17 standing, 1 regained); D4 PASS; D5 PASS; INSIDE 16 / 20 / 18 of 40; D2' NOT MET
  (commodity-rise consumption +0.8984 / +0.7997 / +0.8581 %; +0.9305 / +0.8191 / +0.8869 on RYL1's table).
- The walls report read host by host: W1 3.9e-13; W2 true, the price expectation 8.43e-03, consumption's 1.78e-03; W3a to W3c
  true; W3e false on `AU_PQ_NM` only (0.99612 / 0.99790 against 0.99288); `AU_HH_COR` 0.95853 / 0.98596, `AU_IH` 0.96103 / 0.98913,
  `AU_IB_M`, `AU_IB_NM`, `AU_L_MKT` pass; witness 2.54e-03 against 3e-3.
- **D0 KILL: four new long-run rows.** `eps_part_bar/R0/AU_KB_NM` +0.9474, `eps_part_bar/HY/AU_KB_NM` +0.9472 (against +1, tolerance
  0.05), `eps_ustar_A/HY/AU_KB_NM` +0.9800 (against +1.0383), `eps_eff_wdr/R0/AU_RW_L` +0.0542 (against 0). TGF2, the last full
  probe: +0.9520, +0.9543, +0.9873 (converging), +0.0362. Five of TGF2's open rows healed; `eps_g/HY/AU_NFA_GDP` +0.0551 printed as
  an R96-family row. The rows the first form broke on OIF1 (HY business investment, MCE non-mining capital) pass.
- 17:31 to 17:35, ATTRIBUTION in the dev tier (the dev tier with the switch `au_dwi_on` set to zero, four long-run arms, R0, the same calibration;
  `evidence/dw/tierD_DWOFF.txt`, `evidence/dw/DWOFF_lr_R0_report.txt`). With row DW OFF (the IHKL1 model): participation row +0.9451
  (fails), hours row +0.9490 (fails; +0.9528 and passing with the row on), trend-unemployment row +0.9795, real-wage row +0.0436
  (passes). So the three capital rows are rows IHR and IHK's, landed light on IHKL1 without those arms, and row DW moves them 0.002
  to 0.004 toward passing; the real-wage row is row DW's (+0.011). HY not separated (no parameter override in the long-run probe).
  R0 panel with the switch off against on: 0 sign, 3 move of 208 (consumption after government spending -0.573 off, -0.489 on).
- **Decision: land PROVISIONAL, pin the four rows open (R447, agent-recommended).** Reverting row DW would leave three of the four
  failing and add the hours row; the principal ruled the landing (R446 item 2); each row is within 0.008 of its tolerance edge. The
  TGF2 precedent (R441). Hand acts: `check_lr_neutrality.py --repin` (18 open of 1,119), the four owners written in
  `auspac/aux/lr_pin.txt` (pin before: `evidence/dw/DWF2_reports/lr_pin_before_repin.txt`); scoreboard after: NO KILL, D0 OPEN, D2
  INSIDE -2 in R0 against its pin (`evidence/dw/DWF2_scoreboard_after_repin.txt`). No tolerance moved. The three-regime pin not
  re-pinned (the model is provisional).
- R446 item 1, the house-price loading at -0.47: NOT landed (W3e on the consumption host, 0.99420; test PD1 above).
- 17:36 to 17:52, disclosure line 81 and notes on lines 79 and 80 (written before the example reports); register §1.-1184 and the
  CURRENT STATE header; rulings index (R446 principal, R447 agent-provisional, hand rows; pin 438); KL, the data dictionary (the
  household income workbook has a new reader), DD-DESC, DD-APP, TT, S10T regenerated; Check I counts in five paper lines (546 / 450
  / 221 / 822); Check U's three quotes (the forward exhibit's business investment -0.6004, GDP -0.2117; parity-1 30.40 %); Check T
  PASS; the allow row's wording (81 lines). Check W drift saved (`evidence/check_W_drift_before_refreeze_DWF2.txt`).
- 17:52, the landing tail started (`tools/co_landing_tail.sh`; `evidence/t3_close/landing_tail_DWF2.log`).
- 17:55, the principal: "implement decision for 1 through 4 as you recommend. then commit and push. then start implementing the
  entire list of 13 things in your audit items, dont stop till you have fixed them all. dont pause for review unless it seems
  critically necessary" (R448, register §1.-1184). The tail was stopped after two reports so that line 81 carries the ruling
  (R447 confirmed; the loading search and row GA's re-calibration ordered after the audit's consumption and stabiliser changes), and
  restarted at 17:59.
- 17:59 to 18:53, the landing tail on the final text (`evidence/t3_close/landing_tail_DWF2.log`): eight EXAMPLE reports carry all 81
  lines; Check SEC, IOA, CA PASS (the market account 9.1e-13, the external account 2.8e-14 / 3.5e-14 on seven arms).
- 18:53, the parity record re-frozen under §1.-1184; final guard sweep 44 PASS / 0 non-PASS / 1 allowed
  (`evidence/guard_sweep_after_DWF2.txt`). Check G on everything a commit would add (temporary index): clean after five
  counterfactual settings were reworded.
- 18:54 to 19:06, the dev-tier null control on the new record (`evidence/dw/tierD_null_DWF2.txt`): 0 sign, 0 move of 403.
- Programme A3 opened (`specs/PROGRAMME_A3.md`; briefs for four design agents in `specs/a3/`; the fiscal findings' dev-tier sweep
  started 19:08).

## 2026-11-18, programme A3 (the spec `specs/PROGRAMME_A3.md` carries every result; this is the time line)

- 2026-11-17 19:08 to 2026-11-18 02:36: data tests, three dev-tier rounds by group (fiscal, investment, consumption and labour,
  prices, trade) and the combined workspace test. The forward walls fail with the investment rows (findings 1 to 3); the batch
  without them holds every wall (`evidence/a3/cal/NOINV_*`, `BASE_NOGKIGE_*`).
- 04:51 to 04:58: row GA's control at four loadings (`evidence/a3/cal/ga_*`); the rule's value 1.66, landed 1.7.
- 05:01 to 07:18: the landing chain A3F1 (`tools/a3/a3_landing_chain.sh`; live pilot PASS, joint a541e05e58ab, recalibration,
  Check RC PASS, forward-wall pre-check holds). The battery printed D1 FAIL, growth coherence VOID and D0 NOT MEASURED: the default
  solver's quarter-2 stall in four probes that bypass the production wrapper. Row SB (R449, agent-provisional).
- 07:27 to 08:59: battery A3F2, aborted one probe later on the same stall (nine more raw calls). Row SB extended to every raw
  backward call on the battery's path.
- 09:00 to 11:32: battery A3F3, complete. One kill: D0 on one new long-run row.
- 11:35 to 11:50: the R0 read to 100 years and six R0 strips of the new row (`evidence/a3/landing/A3F3_q400_R0_*`,
  `A3F3_strip_*`): settled at +1.046, moved by the estimated export elasticity.
- 11:52 to 12:54: the consumer-price attribution sweep, ten one-change variants (`A3F3_cpi_sweep.log`). Its first start stopped at
  once: the dev tier's two-regime panel called the raw simulator too; two calls pointed at the wrapper (part of row SB).
- 12:55 to 13:20: the same cell's paths in four variants (`A3F3_cpi_paths.txt`): two lobes in every variant; the batch makes the
  first-year fall smaller, the later rise pre-dates it. The landing stands (R450).
- 13:20: `check_lr_neutrality.py --repin` (13 open of 1,119; the pin before in `A3F3_lr_pin_before.txt`), four owners written;
  scoreboard NO KILL, D0 OPEN (`A3F3_scoreboard_after_pin.txt`). R451.
- 13:21 to 13:53: the house-price loading at -0.20, forward walls alone in the workspace (`tools/a3/a3_phr_live.sh`,
  `evidence/a3/cal/PHR_live_0.20_*`): every host but the price host passes, witness 2.99e-03 against 3e-3. Not landed.
- 13:53 to 13:55: disclosure line 82, register §1.-1185 and the CURRENT STATE header, rulings index R449 to R451 (Check RIDX PASS,
  pin 442), KNOWN_LIMITATIONS regenerated, Check W drift saved (`evidence/check_W_drift_before_refreeze_A3F3.txt`), the allow row's
  wording (82 lines). Checks RH, KL, DN PASS.
- 13:55: the landing tail started (`tools/co_landing_tail.sh`; `evidence/t3_close/landing_tail_A3F3.log`).
- 13:55 to 15:01, the landing tail (`evidence/t3_close/landing_tail_A3F3.log`): eight EXAMPLE reports carry all 82 lines; Check SEC,
  IOA, CA PASS (the market account 9.1e-13, the external account 2.8e-14 / 3.0e-14 on seven arms); Check SCN's ten findings are the
  ten PHASE reports the allow row covers.
- 15:02, the parity record re-frozen under §1.-1185 (Check W PASS); final guard sweep 44 PASS / 0 non-PASS / 1 allowed
  (`evidence/guard_sweep_after_A3F3.txt`). Check G on everything a commit would add (temporary index): clean after fifteen
  design-time test settings in the design agents' specs (`specs/a3/CL.md`, `PR.md`, `TRADE.md`) were marked superseded.
- 15:05, the dev-tier null control on the new record started (`evidence/a3/landing/tierD_null_A3F3.txt`).
- 15:02 to 15:17, the dev-tier null control on the new record (`evidence/a3/landing/tierD_null_A3F3.txt`): 0 sign, 0 move of 403;
  the R0 long-run mini shows the record's one pinned row on its four arms and no other.
- 15:18, the At a Glance page's R0 lines started (`research/comparators/comparator_overlays_2026-09-29/run_glance_r0.sh`).
- 15:18, the R0 lines stopped at once on the quarter-2 solver stall (`comparator_arms_probe.m` line 101 called the raw simulator).
  Its four calls pointed at the production wrapper (row SB, recorded in §1.-1185); 15:20 to 16:04 the batch completed, 0 failed rows.
- 16:05, At a Glance regenerated on a541e05e58ab (17 figures, R0 lines from this run) and republished, version 40.
- About 16:15, the principal on the four items of the close-out report: "1) change the witness wall to be less strict; 2) ok, implement
  what you recommedn, 3) implement you recommendartion, 4) push and commit." RULING R452 (register §1.-1186).
- 16:30: the witness rule written in the spec before any run; `tools/a3/apply_R452.py` applied to `auspac/gates/pf_gates_auspac.m`.
- 16:40 to 17:43: the forward walls alone on the live record: ABORTED on a syntax error of mine in the report line (an unescaped
  apostrophe); the report on disk stayed A3F3's (stamp 10:15). Fixed, the apply script corrected and shown to reproduce the live gate
  from the saved original, `checkcode` clean.
- 17:44 to 17:58: the re-run (`evidence/a3/landing/R452_pf_gates_live.txt`): against A3F3's report only the stamp and the two bar
  texts differ; witness 2.88e-03 against the bar 4.53e-03, INVARIANT; plants 9.06e-03 / 1.26e-03 FIRE.
- 17:59 to 18:00: row SB extended to the two operator smoke tests (three calls); forecast-mode smoke PASS, vintage smoke PASS, the
  wrapper's fallback running in both (so both would have stopped on the raw call).
- 18:05: register §1.-1186, the CURRENT STATE header, rulings index R452 (pin 443), notes on disclosure lines 49 and 82,
  KNOWN_LIMITATIONS regenerated, the long-run pin's owner text (R451 confirmed), Check W drift saved
  (`evidence/check_W_drift_before_refreeze_R452.txt`) and the parity record re-frozen under §1.-1186.
- 18:10: programme A3 and R452 committed and pushed, 4245f5063 (the one commit R452 authorised).
- 18:03 to 19:00 (the script's clock): workspace test INV80, the landed model with rows IKN, IQ (0.80) and IY: pilot PASS, every
  forward wall holds under R452 (`evidence/a3/ws_INV80.log`).
- 19:03 to 19:56: row GA's control on it (zero at 1.82), the R0 read to 100 years (the home-only capital rows settle near 0.93), the
  walls at the stock term 0.75. By the rule fixed before these runs the stock term is 0.75.
- 19:57 to 20:49: the full candidate, 0.75 with the absorption loading 1.8 and the house-price loading -0.47
  (`tools/a3/a3_cand.sh`, `evidence/a3/cand47.log`): every wall holds; panel 14 sign, 128 move of 403.
- 20:50: the batch applied to the live tree (`apply_INV.py` with IKN, IQ at 0.75, IY; `apply_PHR.py`; `apply_GA5.py`); the five
  edited files syntax-checked. Two committed evidence folders (`evidence/a3/cal/ga_1.5`, `ga_2.0`) that the 19:03 control run had
  overwritten were restored from the commit; the new reads are in `evidence/a3/cal/inv80/`.
- 20:51: the landing chain A3F4 started (`tools/a3/a3_landing_chain.sh`; `evidence/a3/landing/A3F4_chain.log`).
- 20:51 to 00:26 (2026-11-19): chain A3F4 complete (`evidence/a3/landing/A3F4_chain.log`). Pilot PASS, joint 78f8eede4933; Check RC
  PASS; forward-wall pre-check holds (W1, W2 true; five W3e hosts pass, the opened price host 0.99907; witness 3.36e-03 against
  6.32e-03); battery 0 STALE lines. Scoreboard: D0 KILL on 35 new long-run rows; D1, D3, D4, D5 PASS; D2' NOT MET.
- 00:27 to 00:31: evidence copies (`A3F4_lr_report.txt`, `A3F4_class_table.txt`, `A3F4_pf_gates.txt`, `A3F4_scoreboard_before_pin.txt`);
  the R0 read to 100 years on all eighteen arms (`A3F4_q400_R0_*`; the battery's long-run report put back, byte-identical): five
  home-only capital rows fail at Q400 (settled, 0.927 to 0.964), every other R0 row passes.
- 00:31 to 00:58: a null control and six R0 strips through the dev tier (`tools/a3/a3_strips.sh`, `A3F4_strip_*`): the null is exact;
  the investment rows off return A3F3's long-run rows. Meanwhile: the forward-wall report read line by line; the class table against
  A3F3 in all three regimes (`tools/a3/ct3_diff.py`: 17 sign, 12 verdict, 204 move of 624); Checks D and T adjudicated for the new
  parameters (two shadowing pairs, one comment).
- 01:00 to 01:40: ruling R453 (agent-provisional): the batch stays landed, the 35 rows pinned open. `check_lr_neutrality.py --repin`
  (58 open of 1,119; the pin before in `A3F4_lr_pin_before.txt`), owners written by `tools/a3/a3f4_pin_owners.py`; scoreboard NO KILL,
  D0 OPEN (`A3F4_scoreboard_after_pin.txt`). Disclosure line 83; lines 3, 11, 12 re-quoted (Check DN PASS); register §1.-1187 and the
  CURRENT STATE header (Check RH PASS); rulings index R453 (Check RIDX PASS, pin 444); KL, DD-DESC, DD-APP, TT, S10T regenerated;
  Check I counts in four paper lines (450 equations unchanged; 228 exogenous, 833 parameters); the build history's two live pin quotes
  (Check U PASS); the allow row's wording (83 lines).
- 01:42: the landing tail started (`tools/co_landing_tail.sh`).
- 02:46: the landing tail ended (`evidence/t3_close/landing_tail_A3F4.log`; start 01:37:54 on 78f8eede4933). The eight EXAMPLE reports each
  carry all 83 disclosure lines; Check SEC PASS (adding-up 3.8e-13 $bn), Check IOA PASS (market account 1.0e-12 $bn on 7 arms), Check CA PASS
  (NFA identity 1.4e-14 levels, 3.5e-14 deviations); Check SCN's ten findings are the ten PHASE reports the allow row covers. The tail's own
  sweep: 43 PASS, Check W the one non-PASS (the re-freeze owed).
- 02:47: Check W drift saved (`evidence/check_W_drift_before_refreeze_A3F4.txt`: ten reports differ; one token changed, the forward monetary
  parity report's comparator count, 7 of 8 legs outside the reference band where the frozen record had 8 of 8, structural walls PASS in
  both) and the parity record re-frozen under §1.-1187 (Check W PASS). Check G on a temporary index of everything a commit would add: "added
  prose agrees with the live model". Final guard sweep `evidence/guard_sweep_after_A3F4.txt`: 44 PASS / 0 non-PASS / 1 allowed (of 45),
  VERDICT PASS. The dev-tier null control on the new record is the strips' null run (0 sign, 0 move of 208 cells).
- 02:48: the At a Glance page's R0 lines started (`run_glance_r0.sh`, log `evidence/a3/landing/A3F4_glance_r0.log`).
- 03:34: the R0 comparator lines finished ("GLANCE R0: DONE 0 failed rows", probe stamp 2026-11-19 02:47:48 on 78f8eede4933); the At a Glance
  page regenerated (17 figures, 215 panels, 833 parameters parsed) and republished, version 41.
- CLOSE of the A3F4 landing: the record is the full battery A3F4 on joint 78f8eede4933, landed PROVISIONAL under R453 (agent-provisional,
  the principal's to confirm or reverse). NOT COMMITTED: the last commit is 4245f5063 (A3F3 + R452). Still with the principal: R453 and its
  35 pinned long-run rows, the stock term's calibrated value, R444, R438, R436, R429 and the six long-run owners of §1.-1179.
- 2026-11-19 06:33 to 06:44, THE THREE READS (the principal: "agree, run the three reads"; register §1.-1188, measurement only). `tools/a3/a3_reads.sh`
  ran `a3_reads.m` three times in the dev workspace on 78f8eede4933 (0 fallback lines, 0 refused arms); `tools/a3/a3_reads.py` decomposes each
  host exactly (controls 1e-9 or smaller); report `evidence/a3/reads/A3_READS_REPORT.txt`. Read 1: the home-only capital gap is the relative
  price of capital goods (+0.115 %) under a weaker exchange rate, times a long-run elasticity of about 0.8; the global arms (home supply with
  world demand) show no such gap. Read 2: one cost-of-capital channel, -1.2 to -1.5 % of non-mining investment per point-year of the gap on
  all three shocks in R0 and MCE; believed trend inflation opens a gap of -0.47 pp because actual inflation and the policy rate hardly move
  (row PT1's price anchor). Read 3: the MCE dwelling rise after a cost push is the house-price law reading the shock quarter's realised
  inflation as expected inflation (build_joint_mce.m, R370); the landed loading scales it by 3.5. Nothing changed in the model.
- 2026-11-19 07:10, RULING R454 (the principal: "ok, implement what u recommend"; register §1.-1189): R453 confirmed and the batch committed;
  the MCE dwelling real rates to be corrected (dev tier first, a light battery to land); the trend-inflation arm left. Header, rulings index
  (pin 445), the 53 owner texts of `auspac/aux/lr_pin.txt`; guard sweep 44 PASS / 1 allowed. Disclosure line 83 keeps its text until the
  next landing tail (the eight EXAMPLE reports carry it as written).

## Row DW2 landed on the light record DW2L1 (2026-11-19, 07:15 on; R454 item 2, register §1.-1190)

- 07:15 to 08:50, design and workspace test (`tools/a3/apply_DW2.py`, `tools/a3/dw2_ws_test.sh`, evidence `evidence/a3/dw2/`; six predictions in
  `specs/PROGRAMME_A3.md` before the test): one MCE-only state for the inflation expected next quarter, the two dwelling real rates read its
  lag, its initial column set in the forward solve. R0 0 of the dev panel's cells; MCE 1 sign, 5 move, 1 peak-quarter of 403, all on the
  cost push; forward walls as on the record.
- 08:52: `apply_DW2.py` on the live tree, the two files byte-identical to the tested ones.
- 08:53 to 10:03, light battery DW2L1: CONVERGES in R0, MCE and HY, 69 min; pilot PASS, the backward joint unchanged; Check RC PASS; D1
  PASS; D2' NOT MET (R442's cell); D3 PASS, 14 standing, 5 regained; INSIDE 21 / 23 / 20 of 40; against A3F4 2 sign, 3 move of 624.
- 10:04 to 10:12, the world-demand sign line read (`tools/a3/dw2_wdr_read.sh`): a tie, trough -0.03414 % at Q20 against peak +0.03413 % at Q49.
- 10:14 to 10:38, forward walls alone on the live tree (`evidence/a3/dw2/DW2L1_pf_gates.txt`): W1 and W2 true, W3e open on the price host
  only, witness 3.36e-03 against 6.32e-03; the largest change of a host's rho against A3F4 is 0.00045.
- 10:48 to 11:00, the dwelling block with and without the row on one calibration (`tools/a3/dw2_old_new_read.sh`): the appreciation's lower
  later peak is the old path's faster house-price recovery after a spurious first-quarter fall; with the row dwellings still rise 0.21 % in
  the first year after a cost push, on a one-quarter real rate agents hold (the horizon question, read and not built).
- 11:05 to 11:25: every class cell read against A3F4 (R0 and HY last-digit moves only; 23 MCE cells on four arms); the pilot log's one
  fallback line (the 100-year commodity exercise, R0, walls as before); register §1.-1190 and the CURRENT STATE header (Check RH PASS);
  disclosure line 84 and the note on line 83 (Check DN PASS); the allow row's wording (84 lines); KL, DD-DESC, TT and S10T regenerated
  (DD-APP, Check I and Check U unchanged and PASS). No new ruling.
- 11:27 to 11:58, the landing tail (`evidence/t3_close/landing_tail_DW2L1.log`; start 11:02:59 on 78f8eede4933): the eight EXAMPLE reports
  carry all 84 disclosure lines; Check SEC PASS (adding-up 3.7e-13 $bn), IOA PASS (9.1e-13 $bn, 7 arms), CA PASS (1.4e-14 / 3.4e-14). The three
  MCE policy-rate examples (plain, partial credibility, surprise) solve with every wall 1 and their GDP peak equal to the class table's
  (-0.3029 at Q11); against the committed A3F4 reports their largest move is dwellings, 0.006 points; the R0 and HY examples move 2e-4 at
  most (the fresh launch calibration). The tail's sweep: 43 PASS, Check W the one non-PASS (the re-freeze owed).
- 11:59: Check W drift saved (`evidence/check_W_drift_before_refreeze_DW2L1.txt`: five reports differ, no verdict token changed; the
  cutover package's comparator count is the pilot reading A3F4's forward monetary report, 7 of 8, already 7 of 8 since A3F4; the R0
  monetary report's standing P3 peak quarter Q22 -> Q23) and the parity record re-frozen under §1.-1190 (Check W PASS). Guard sweep
  `evidence/guard_sweep_after_DW2L1.txt`: 44 PASS / 0 non-PASS / 1 allowed (of 45), VERDICT PASS. Check G on a temporary index of
  everything a commit would add: "added prose agrees with the live model".
- 12:10, the principal (2026-11-19): the screen may turn off during runs. `caffeinate -dims` -> `caffeinate -ims` in 49 run scripts (133
  calls; the keep-awake helper `auspac_keepawake` in `auspac/aux/auspac_env.sh` among them) and in CLAUDE.md; changed after the tail
  finished, not while it ran. Records that quote `-dims` are history and are not rewritten. Guard sweep after it 44 PASS / 1 allowed; the
  battery key unchanged (the scripts are not in its manifest).
- CLOSE of the DW2L1 landing: the record is the light battery DW2L1 on top of the full battery A3F4, joint 78f8eede4933. NOT COMMITTED:
  the last commit is 0f8cc97ce (A3F4 + R454, not pushed). With the principal: the horizon of the MCE dwelling real rate (the early 0.21 %
  rise after a cost push), R444, R438, R436, R429 and the six long-run owners of §1.-1179.
- 12:30, RULING R455 (the principal: "leasve as is then tell me next steps on modelling improvements"; register §1.-1191): the MCE
  dwelling real rate's horizon is left as it is (the 0.21 % early rise after a cost push stands, disclosed in line 84); nothing queued.
  Rulings index R455 (pin 446), CURRENT STATE header.

## Row FQ (audit 2 finding C1), the next-steps list after R455 (2026-11-19 afternoon; the principal: "ok, get started")

- 12:45 spec `specs/a3/FQ.md` (predictions and the weight rule before any run); `tools/a3/apply_FQ.py`; `tools/a3/fq_ws_test.sh`.
- 13:21 to 13:41, first workspace run VOID: the reference set after `innov0`, so the baseline's reference pass read a stale reference and the
  no-shock path drifted; class panel 0 of 403 regardless. `tools/a3/fq_check.sh` attributed it (switch-off path = the live tree's).
- 13:56 to 14:14, second run with the reference set before `innov0`: no-shock path identical on and off (0.00e+00); panel 0 sign, 0 move,
  0 peak-quarter of 403; mining-trend arm at weights 1 / 0.5 / 0.25 / 0, long-run net foreign assets -12.3 / -4.8 / -1.0 / +2.8, zero at
  0.186 (run: -0.002). Weight CALIBRATED at 0.186 by the rule.
- 14:20 `apply_FQ.py` at 0.186 on the live tree (the two files equal the tested ones but for the weight line); light battery FQL1 started.
- Item 2 (G4): the audit already ran the switch-off test in November (`evidence/audit2/tierD_G4a.txt`); the fix is a block change, parked.
- Item 3 (D4): spec `specs/a3/NI.md` in the principal's form (net interest lowers net lending, real part only); predicted size about -0.04 %
  of consumption per sustained point in the long run, small; put to the principal before any build.

## The household framework review (2026-11-19 afternoon; the principal: "let's spend some more time on the design of the consumption/income framework ...")

- 14:25 to 15:00: three inventories (model equations and about 130 parameters, `evidence/a3/hh/INVENTORY_MODEL.md`; the ABS accounts,
  `INVENTORY_DATA.md`; the reference models, MARTIN and Williams 2010, summarised in the note). Design note `specs/a3/HH_FRAMEWORK.md`:
  the saving gap over-reads income (raw weights 1.315 against 0.826), two household balances that do not meet, no net lending, a wealth
  stock that is not an accumulation identity, a debt block nothing reads, ONE estimated coefficient on the consumption host and target.
  Row NI (`specs/a3/NI.md`) is parked inside this review.
- 15:00, the principal: "you download everything you need". ABS June quarter 2026 releases to `data/abs_rba/hh_accounts_jun2026/` (5206
  Table 20; 5232 Tables 3, 33 to 36, 51, 52; note `data/abs_rba/HH_ACCOUNTS_JUN2026_README.md`).
- 15:10, STAGE 1 DONE: `tools/a3/hh_account.py` -> `evidence/a3/hh/account/` (`hh_account_q.csv`, 268 quarters; `HH_ACCOUNT_REPORT.txt`).
  Fourteen identities, largest residual $2m (income, capital and financial accounts) and $0.4bn (liabilities across two tables).
  Non-property income 77.4 % of disposable income, net property income 9.4 %, the dwelling surplus 13.2 %; net lending 4.4 % (latest four
  quarters), about zero on average since 1988, errors and omissions 4.5 %; net liquid assets -0.83 times annual income, illiquid financial
  assets 3.87, housing 6.70; net interest paid 3.4 % of income, of which about two thirds is inflation compensation [inferred].
- 15:25 to 15:50, STAGE 2, first and second pass (`tools/a3/hh_stage2.py`, `hh_stage2_pass2.py`; `evidence/a3/hh/stage2/`): three candidate
  consumption functions as single-equation error-correction regressions on the stage-1 account. First pass: NO form shows error correction
  (the coefficient on lagged income less consumption is zero or negative in every form and sample); the quarterly income change is zero
  (t under 1; against the model's 0.18, t -5; against ECB-BASE's 0.361, t -10); only the unemployment change is robust (-0.007 to -0.011
  per point, t about -3). Second pass, with an expected-income-growth term (perfect-foresight proxy, 12 quarters): the term is significant
  in every sample (t 2.2 to 4.2) and restores the sign; 1990-2007 speed 0.14 to 0.18 (t 2.5 to 3.0), 2000-2019 speed 0.03 to 0.05 (t 1).
  The three wealth parts are never significant and change sign between the halves (net liquid assets -0.05 / +0.26). PRELIMINARY: no
  credit-conditions term, no forecast-based permanent income, sample from 1990.
- 14:36 to 16:05, light battery FQL1 (row FQ at weight 0.186; `evidence/a3/fq/FQL1_chain.log`): CONVERGES in R0, MCE and HY, 89 min; pilot
  PASS, joint ee2f442d6f41; Check RC PASS (YUP -0.0341437916469); D1 PASS; D2' NOT MET (R442's cell); D3 PASS (14 standing, 5 regained);
  INSIDE 21 / 23 / 20; CLASS DIFF3 0 sign, 0 move of 624 (last-digit moves on 9 / 7 / 10 cells); no fallback line in the pilot this time.
- 15:35 to 16:00 (the principal: "yes, do those three in your recommended order"), items 2 and 1 while MATLAB was busy: design spec
  `specs/a3/HH_STAGE3.md`; the RBA wealth-effect estimates read at source (housing elasticity 0.16, 3 cents; stock-market 0.12, 15 cents;
  Bulletin March 2019), so the proposed propensities are 0.15 / 0.035 / 0.024, not the first draft's 0.15 / 0.02 / 0.012; third pass
  (`tools/a3/hh_stage2_pass3.py`): with a forecast-based income term (R2 0.25) the pass-2 result does not survive (speed zero or negative).
- 16:06 to 16:15, item 3, the short-run legs in the model's own frame (`tools/a3/hh_sr_t0.m`, `evidence/a3/hh/stage2/HH_SR_T0.txt`,
  ex-2020-21): output gap +0.180 (t 3.2; 0.08 not rejected); labour-income change +0.099 (t 1.8; 0.18 borderline, t -1.5); transfers
  change -0.022 (t -2.9; the imposed +0.031 REJECTED, t -6.9; no timing rescues it); an unemployment leg adds nothing beside the output
  gap (t -1.2); speed free 0.056 (sizing). Proposed, not built: the transfers leg to zero by row CF0's rule.
- 16:16: forward walls alone on the live tree started for FQL1.
- 16:20 to 16:35, item 1 continued, fourth pass (`tools/a3/hh_stage2_pass4.py`, `HH_STAGE2_PASS4_REPORT.txt`): a shift in saving behaviour
  allowed for (a step in 2007Q1 as in MARTIN, 2008Q4, or a smooth transition). 1990-2019: nothing identified (speed about zero). 1990-2025
  (2020-21 dummied), step 2007Q1 with the unemployment change: speed +0.06 (t 2.0); long-run shift -0.12 (s.e. 0.04: consumption about 12 %
  lower for given non-property income and wealth after 2007); liquid assets net of debt -0.04 (s.e. 0.05; the proposed 0.15 REJECTED,
  t -3.8; t -2.4 to -3.3 in the other longer-sample variants); illiquid financial +0.006 (s.e. 0.05; 0.035 not rejected); housing +0.010
  (s.e. 0.025; 0.024 not rejected). Reading: debt rose while saving fell before 2007, so without a credit-supply measure the debt term
  picks up borrowing-to-consume; the proposed 0.15 cannot be imposed against this. Spec section 3 to be revised: one propensity on net
  financial wealth (liquid and illiquid alike) unless the principal rules otherwise.
- 16:12 to 16:36, forward walls alone for FQL1 (`evidence/a3/fq/FQL1_pf_gates.txt`): W1 and W2 true, W3e open on the price host only,
  witness 3.36e-03 against 6.32e-03; every host as on DW2L1.
- 16:40 to 16:55, row FQ's paperwork: register §1.-1192 and ruling R456 (agent-provisional; rulings index, pin 447), the CURRENT STATE
  header (Check RH PASS), disclosure line 85 (Check DN PASS), the allow row's wording (85 lines), the shadowing pin (one pair, Check D
  PASS), KL, DD-APP, DD-DESC, TT and S10T regenerated, Check I counts in four paper lines (450 equations unchanged; 229 exogenous, 835
  parameters), Check U PASS.
- 16:56: the landing tail started for FQL1 (`tools/co_landing_tail.sh`).
- 16:30 to 16:50, the household review with the principal: where the interest effect lives. The net-lending route is small at the
  propensity the data allow; the consumption target already carries a direct real-rate term, -0.0115 per %/q (about -0.29 % of consumption
  per sustained point of the annual real rate; ported, not identified here). Australian evidence read at source: the cash-flow channel,
  0.1 to 0.2 % of household spending a year per 100 bp (La Cava, Hughson and Kaplan, RBA RDP 2016-12, household panel); MARTIN's long-run
  0.05 % per 100 bp (imposed). Put to the principal: the direct term as the deliberate home of the interest effect, sized on those two.
- 16:33 to 17:53, the landing tail for FQL1 (`evidence/t3_close/landing_tail_FQL1.log`): the eight EXAMPLE reports carry 85 lines; Check SEC
  PASS (adding-up 5.4e-13 $bn), IOA PASS (9.1e-13 $bn, 7 arms), CA PASS (1.4e-14 / 2.1e-14). The tail's sweep: 43 PASS, Check W the one
  non-PASS.
- 17:54: Check W drift saved (`evidence/check_W_drift_before_refreeze_FQL1.txt`: five reports differ in numbers) and the parity record
  re-frozen under §1.-1192 (Check W PASS). ORDER NOTE: the record was re-frozen before the token comparison was read (the first comparison's
  number mask did not work on this sed); the comparison run straight after shows every pass/fail token of the five reports identical to the
  frozen record committed at A3F4 (31 / 38 / 14 / 9 / 68 tokens). Final guard sweep `evidence/guard_sweep_after_FQL1.txt`: 44 PASS / 0
  non-PASS / 1 allowed. Check G on a temporary index: "added prose agrees with the live model".
- CLOSE of the FQL1 landing: the record is the light battery FQL1, joint ee2f442d6f41, PROVISIONAL under R456. NOT COMMITTED.
- 17:53: the consumption options sweep started (`tools/a3/hh_options_sweep.sh`; the principal: "why dont you test a bunch of different
  consumption options?"): ten parameter and patch variants in the dev tier, R0 and MCE, against the record's panel.
- 17:53 to 19:35, THE OPTIONS SWEEP (`tools/a3/hh_options_sweep.sh`, dev patch `hh_dev_patch_np.py`; `evidence/a3/hh/options/OPTIONS_TABLE.txt`,
  one panel csv a variant): ten variants, R0 (T 200) and MCE (T 100), no pilot and no recalibration. The patch control reads 0 sign, 0 move
  of 403 (its cells within 0.006 of the record's). R0 / MCE consumption per +100 bp: record -0.289 / -0.297; transfers leg zero -0.267 /
  -0.278; short-run legs at estimates -0.508 / -0.489; direct rate term 0.20 -0.280 / -0.280 and 0.05 -0.263 / -0.255; wealth loading 0.232
  -0.423 / -0.415; non-property income -0.258 / -0.245; the design approximated (non-property income, wealth 0.232, rate 0.20, transfers
  zero) -0.364 / -0.324. Commodity-rise consumption (bar 0.72): record +0.889 / +0.755; non-property income +0.889 / +0.801; design +0.875 /
  +0.757; short-run legs at estimates +1.470 / +0.983. READ: the wealth loading is the large lever; the direct rate term hardly moves a
  temporary shock; non-property income does NOT lower the commodity arm's consumption (my earlier inference in `HH_FRAMEWORK.md` section 4
  is refuted by this test); the output-gap leg at its OLS estimate amplifies everything and turns government spending into crowding IN.
- 19:42 to 20:50, the slow checks on the two shortlisted options (the principal: "yes"; `tools/a3/hh_cand.sh`, `evidence/a3/hh/cand/`), dev
  workspace, live launch calibration. TR0 (the transfers leg at zero): W1 and W2 true, W3e open on the price host only, the consumption
  host 0.95799 / 0.96003, witness 3.34e-03 against 6.15e-03 INVARIANT; R0 long-run rows on eighteen arms: 17 failing (FAIL or MOVING), the
  record's 17, no row changes status. DES (non-property income, wealth loading 0.232, rate term 0.20, transfers zero): W1 and W2 true, W3e
  open on the price host only, the consumption host 0.96172 / 0.96270, witness 1.93e-03 against a bar of 2.74e-03 (the plant is smaller on
  this model) INVARIANT; R0 long-run rows 27 failing against 17, twenty rows change status, most of them temporary-shock rows still moving
  at 50 years. At 100 years (eight arms re-read, `DES_lr_R0_q400_report.txt`): 19 of the 21 re-read rows pass; two stay out, both the real
  wage after a global efficiency rise (+1.072 against 1 +- 0.05; +1.050 on the record at 50 years).

## Row TW0 and the tests of the other household options (2026-11-19 evening; the principal: "transfers first then test the others")

- 20:55 to 21:10, row TW0 built (`tools/a3/apply_TW0.py`: the transfers leg joins the block's imposed-zero list) and tested in the workspace
  in its landing form: pilot ALL PASS; the joint differs from the live one in ONE line, the loading at zero, and its hash is ccbcf240bb74,
  the candidate the slow checks read. Applied to the live tree (the file byte-identical to the tested one); light battery TW0L1 started.
- 21:10 to 21:50, while the battery runs: the interest pass-throughs ESTIMATED on the stage-1 account (effective rate on liabilities on the
  mortgage rate 0.583, s.e. 0.033; on deposits on the cash rate 0.622, s.e. 0.061; 4-quarter changes, 1993-2024); the stock-flow design
  written as a workspace prototype (`tools/a3/apply_HH3.py`: six account objects, three references, two switches, every share a data
  moment of the stage-1 account) and its test script (`tools/a3/hh3_ws_test.sh`: the accounting-only path as a null, three sizes of the
  stock propensities, the full design, the walls and long-run rows on the full design). To run after TW0's landing chain.
- 21:17 to 23:09, light battery TW0L1 (`evidence/a3/hh/tw0/TW0L1_chain.log`): CONVERGES in R0, MCE and HY, 112 min (the pilot 26 min: five
  of its long R0 parity runs needed the wrapper's second solver from period 119); pilot PASS, joint ccbcf240bb74; Check RC PASS (YUP
  -0.0341714488623); D1 PASS; D2' NOT MET (R442's cell); D3 PASS, 16 standing, 5 regained, one lobe crossing pinned open (R50); INSIDE 21 /
  22 / 19; CLASS DIFF3 4 sign (all near-ties between two lobes), 4 move of 624. Consumption per +100 bp -0.267 / -0.279 / -0.284 %.
- 23:10 to 23:38, forward walls alone (`evidence/a3/hh/tw0/TW0L1_pf_gates.txt`): W1 and W2 true, W3e open on the price host only, the
  consumption host 0.95488 / 0.97676, witness 3.24e-03 against 6.10e-03.
- 23:40 to 23:58, row TW0's paperwork: register §1.-1193 and ruling R457 (the principal; rulings index, pin 448; the index's cue needs
  "RULING Rn (" in a bullet, so one was added), the CURRENT STATE header (Check RH PASS), disclosure line 86 with a note on line 38 and line
  11 re-quoted to the new table (Check DN PASS), the structure pin (S4, one new expected zero), the allow row's wording (86 lines), KL,
  DD-APP (twice: the first pass stamped the old model), DD-DESC, TT, S10T, the build history's parity-1 business-investment quote 62.57 ->
  62.25 % (Check U PASS), Check I and Check D PASS.
- 23:59: the landing tail started for TW0L1.
- 23:59 to 06:10 (2026-11-20), the landing tail and close (`evidence/t3_close/landing_tail_TW0L1.log`): 86 disclosure lines; Checks SEC, IOA
  and CA PASS; the tail's sweep flagged Check W (re-freeze owed) and DD-DESC (regenerated, PASS). Check W drift saved
  (`evidence/check_W_drift_before_refreeze_TW0L1.txt`, six reports differ in numbers); the verdict tokens compared BEFORE the re-freeze this
  time: all six identical to the frozen record of commit 0f8cc97ce (31 / 44 / 38 / 14 / 9 / 68). Re-frozen under §1.-1193 (Check W PASS).
  The first final sweep found DD-APP stale (parameter table); regenerated, PASS. Final guard sweep `evidence/guard_sweep_after_TW0L1.txt`:
  44 PASS / 0 non-PASS / 1 allowed, VERDICT PASS. Check G on a temporary index: "added prose agrees with the live model".
- CLOSE of the TW0L1 landing: the record is the light battery TW0L1, joint ccbcf240bb74, under R457 (the principal). NOT COMMITTED.
- 06:10 to 08:02, THE STOCK-FLOW PROTOTYPE, v1 (`tools/a3/hh3_ws_test.sh`, `apply_HH3.py` now kept as `apply_HH3_v1.py`; `evidence/a3/hh/hh3/`), dev
  workspace on the live joint ccbcf240bb74. Pilot ALL PASS; 73 joint lines. ACC (account carried, nothing reads it): 0 sign, 0 move of 403, the
  null holds. Consumption per +100 bp R0 / MCE: record -0.267 / -0.279; S1 (1 cent a year on each stock) -0.277 / -0.285; S35 -0.480 / -0.426;
  FULL -0.459 / -0.378; FULLR -0.449 / -0.359; MUE -0.491 / -0.407. Term premium +1 pt: -0.16 -> -0.53 (FULL, R0). Commodity-rise consumption
  (bar 0.72): +0.865 / +0.621 (FULL). A 10 % appreciation: consumption -0.089 -> +0.356 (FULL, R0; sign flip). FULL walls: W1, W2 true, W3e open
  on the price host and on MINING business investment (0.95341 / 0.99661); witness 3.83e-03 against 5.91e-03, INVARIANT. FULL R0 long-run rows:
  32 failing against the record's 17; FOURTEEN super-neutrality rows fail on a permanent trend-inflation rise (consumption -0.457, real wage
  +0.445, policy rate +0.945 against 1). The no-shock path with both switches on moves (relative 7e-2 on the exchange-rate gap) [inferred: from
  the income switch, which has no reference].
- 08:05 to 08:35, v1 DIAGNOSED (prototype errors, not design results): (a) the stocks' denominator read the inflation GAP (net of trend
  inflation) while the interest flows read nominal rates, so trend inflation raised interest paid with no erosion of net debt [stated: the
  equations; the rows' size not decomposed]; (b) the 4-quarter pass-throughs were applied as permanent levels; (c) illiquid assets were eroded
  by inflation as nominal claims, which makes a lower price level raise real wealth (the appreciation flip) [inferred]. The term-premium size is
  the design (illiquid assets 5.0 x income revalued by the ECB-MC weights, which carry the ABS asset shares, at 0.035 with no decay), not a bug.
  Effective-rate SPEEDS estimated on the stage-1 account with the long-run pass-through imposed at one (`tools/a3/hh_rate_speed.py`,
  `evidence/a3/hh/stage2/HH_RATE_SPEED.txt`; 1993-2024):
  liabilities on the standard variable mortgage rate 0.155 (s.e. 0.023), deposits on the cash rate 0.121 (s.e. 0.026); freed, long runs
  0.79 / 0.69 (2000-2024: 0.98 / 0.63).
- 08:36: v2 (`apply_HH3.py`, docstring V2; `tools/a3/hh3v2_ws_test.sh`, `evidence/a3/hh/hh3v2/`) started: total inflation in the net-debt
  denominator, the deposit rate in nominal form, two effective-rate states at the estimated speeds, illiquid assets as real assets; the no-shock
  check with the stocks switch alone.
- 08:36 to 09:50, v2 (`evidence/a3/hh/hh3v2/`, `HH3_TABLE.txt`): pilot ALL PASS; 81 joint lines. ACC 0 sign, 0 move of 403 (the null holds).
  SUPER-NEUTRALITY REPAIRED: no permanent-trend-inflation row fails (fourteen on v1). Consumption per +100 bp R0 / MCE: S1 -0.293 / -0.298,
  S35 -0.522 / -0.474, FULL -0.492 / -0.419, FULLR -0.485 / -0.402, MUE -0.538 / -0.464 (record -0.267 / -0.279); GDP FULL -0.384 / -0.345
  (-0.295 / -0.300). Term premium +1 pt, consumption FULL -0.537 / -0.319 (-0.162 / -0.137). Commodity rise, consumption FULL +0.889 / +0.643
  (bar 0.72; record +0.892 / +0.746). Government spending, consumption FULL -0.748 / -0.355 (-0.534 / -0.275). A 10 % appreciation,
  consumption FULL +0.235 / +0.164 (-0.089 / -0.204) [inferred route, not decomposed: the policy easing that follows lowers the effective
  rates on net debt and raises illiquid-asset values]. The no-shock path with the stocks switch ALONE still moves (relative 7.5e-2 on the
  exchange-rate gap), so v1's inference (the income switch) is REFUTED; [inferred] the switch removes the record's wealth-gap term from the
  target and nothing replaces its no-shock contribution. The panels are shock-minus-own-no-shock, so the sizes stand.
  FULL FORWARD WALLS: W1, W2 true; W3e FAILS on THREE hosts: the price host (open by ruling), MINING business investment 0.95319 / 0.99661 (as
  on v1) and NOW THE CONSUMPTION HOST 0.97902 / 0.99607 (record 0.95488 / 0.97676; bar 0.99288); witness 5.97e-03 against 9.89e-03 INVARIANT.
  A WALL FAILURE: FULL cannot land in this form. The bar is a half-life of 97 quarters (R109); the consumption host's tail reads 0.99607, a
  half-life near 176 quarters. [inferred, arithmetic] A wealth stock's own feedback root in this design is about one minus the quarterly
  propensity (0.035 / 4) when r is close to g, about 0.991 (77 quarters): SLOWER tails than that are measured, so something else is slower
  (the stocks' denominator decay 1/(1+g) = 0.987 alone is faster). NOT TRACED.
  FULL R0 long-run rows: 29 failing against 17; 25 change status, none on the permanent trend-inflation arm; new FAILs include NFA after
  government spending (-0.081) and after a term-premium rise (+0.102), imports and the real wage after a trend-inflation step.
- 09:55 to 12:05, THE SLOW TAIL TRACED (the principal: "Go ahead"; `evidence/a3/hh/hh3v2/tail/`; tools `hh_tail_read.py`, `hh_w3e_read.py`,
  `hh_target_decomp.py`). (i) R0, three temporary shocks, T 400, seven switch variants (`TAIL_R0.txt`): no switch stands out; the tails are
  tiny and the fitted rates noisy. (ii) The class arm eps_tot_perm (the wall's kind of shock), T 260, R0 on six variants and MCE on the full
  design (`tail_tot.csv`; the MCE variants cost an hour each, so the run was STOPPED after the first and the split below made from its solved
  path). The wall's rule on the consumption target: R0 full 0.99277 / 0.96385 (design off 0.99438 / 0.97318); MCE full 0.98442 / 0.99598: the
  wall's own 0.99607 REPRODUCED on the class arm. The mining target on this read 0.96466 / 0.98803 (the wall's 0.99661 NOT reproduced: T 260
  against T* 320; not traced further). (iii) The MCE target split (`TARGET_DECOMP_MCE_full.txt`), mean quarterly change x 1e-6 in the wall's
  three windows: liquid assets net of debt -11.0 / -10.2 / -6.4; illiquid assets +19.3 / +6.7 / +2.9; housing +15.2 / +7.7 / +2.5; income and
  the rate term -19.3 / -4.7 / -0.4; the target +4.2 / -0.5 / -1.4. THE SLOW TERM IS LIQUID ASSETS NET OF DEBT; the target's change is a small
  remainder of offsetting terms. (iv) Why [stated: the path; the reading is mine]: after the permanent commodity rise the household net flow
  settles NEGATIVE, about -0.2 % of quarterly income (consumption x its share +0.70 % against non-property income +0.55 %; interest paid
  +0.34 % against received +0.19 %, the lending rate being permanently +0.034 %/q higher, a property of the record: its long-run report prints
  the policy rate +0.07 pp a year at 50 years on this arm), so the stock moves to a new level near -0.04 of annual income and is pulled there
  only by nominal growth (1.3 % a quarter) and the propensity 0.035; its measured approach is 0.990 to 0.993 a quarter, slower than growth
  alone (0.987), because the flow itself is still drifting (non-property income easing while consumption is flat).
- 11:49 (the files' own times; this line first said 12:07, and the trace above therefore ended before 11:49, not 12:05): the forward walls
  alone on two more variants started (`tools/a3/hh3v2_walls.sh`, `evidence/a3/hh/hh3v2/walls/`): MUE (0.15 on liquid
  assets net of debt: does a stronger pull-back pass?) and S1 (the three stocks at 0.0095: does the structure pass at today's sensitivity?).
- 11:49 to 12:51, MUE (`walls/MUE_pf_gates.txt`, run stamp 2026-11-20 11:49:07, fresh; 62 min, not the 32 expected): W1 and W2 true; W3e
  open on the price host ONLY (0.99595 / 0.99842, open by ruling). The consumption host PASSES, rho1 / rho2 0.94882 / 0.99121 against the
  bar 0.99288 (FULL 0.97902 / 0.99607), E(L2) 6.0e-07 (the record's size); mining investment PASSES, 0.94975 / 0.98075 (FULL 0.95319 /
  0.99661). Witness 2.91e-03 against 5.07e-03, INVARIANT. So the stronger pull-back on liquid assets net of debt clears BOTH hosts FULL
  failed on: the trace's reading is confirmed, and mining's failure was the same tail. The margin on consumption is thin (0.99121 against
  0.99288). S1 started 12:51.
- 12:51 to 13:15, S1 (`walls/S1_pf_gates.txt`, run stamp 2026-11-20 12:51:25, fresh; 24 min): W1 and W2 true; W3e open on the price host
  ONLY (0.99726 / 0.99914). Consumption PASSES with room, 0.98107 / 0.96854 (the record 0.95488 / 0.97676); mining 0.95561 / 0.98363 (the
  record 0.96036 / 0.96054); witness 6.67e-03 against 1.00e-02, INVARIANT. So the stock-flow STRUCTURE passes when the target reads the
  stocks at today's sensitivity, and the failure sits in a middle band: 0.035 on liquid assets net of debt is large enough to carry the
  slow term into the target and too small to pull the stock back. NOT TESTED: S1 has the income switch off; no wall run has the income
  switch on with a low propensity. [inferred, not tested] At 0.15 the consumption host still reads 0.99121, close to the bar, so a slow
  driver remains upstream of the stock; a candidate is the price host's open tail (0.998 to 0.999) arriving through nominal interest on
  debt in the net flow. Two locating runs started 13:17 (same tool): NOINT (the full design with the two interest flows out of the net
  flow, the loadings au_hh_dl and au_hh_dd both set to zero in the variant only: a diagnostic, not a design) and LOWN (the full design with 0.0095 on liquid assets net of debt only).
- 13:15 to 13:52, NOINT (`walls/NOINT_pf_gates.txt`, run stamp 2026-11-20 13:15:51, fresh): W1 and W2 true; W3e FAILS on the same three
  hosts as the full design: consumption 0.97473 / 0.99427 (FULL 0.97902 / 0.99607), mining 0.95558 / 0.99626 (FULL 0.95319 / 0.99661), the
  price host 0.99852 / 0.99877. Witness 4.93e-03 against 7.38e-03, INVARIANT. MY GUESS ABOVE IS WRONG: taking the two interest flows out of
  the net flow barely moves the readings, so nominal interest on debt is not the route of the slow driver. What remains in the net flow is
  the gap between consumption (and dwelling investment) and non-property income. LOWN started 13:52.
- 13:52 to 14:32, LOWN (`walls/LOWN_pf_gates.txt`, run stamp 2026-11-20 13:52:37, fresh): W1 and W2 true; W3e FAILS on FOUR hosts. The
  consumption host now passes (0.98738 / 0.94809) but mining 0.95143 / 0.99808, non-mining investment 0.95211 / 0.99529 and employment
  0.98776 / 0.99488 fail (the price host 0.99904 / 0.99942). Witness 4.93e-03 against 7.15e-03, INVARIANT. So lowering the propensity on
  liquid assets net of debt alone takes the slow term out of the consumption TARGET and leaves a slow tail in the rest of the model: the
  stock's term was where the tail showed, not its source. The five wall runs: S1 (income switch off, 0.0095 x 3) passes; FULL, NOINT and
  LOWN (income switch on, 0.035 and 0.024 on illiquid assets and housing) fail; MUE (the same with 0.15 on net liquid assets) passes
  thinly. NOT SEPARATED: the income switch from the two larger propensities. Two runs to complete the square started 14:35 (chain log
  `walls/WALLS_chain3.log`): S35 (income switch off, the data's propensities) and NPLOW (income switch on, 0.0095 x 3).
  [Correction: they started 14:32, not 14:35.]
- 14:32 to 15:55, THE SQUARE COMPLETED (run stamps 14:32:46 and 15:17:22, fresh). S35 (income switch off, 0.035 / 0.035 / 0.024): W3e FAILS
  on consumption 0.97770 / 0.99777 and mining 0.95479 / 0.99697 (price host open). NPLOW (income switch on, 0.0095 x 3): W3e open on the
  price host ONLY; consumption 0.98047 / 0.96776, mining 0.95661 / 0.98044; witness 7.01e-03 against 8.96e-03, INVARIANT. SEPARATED: the
  non-property income switch is NOT the cause (it passes with low propensities); the stock propensities at the data's values ARE (they fail
  with the income switch off). With LOWN, the illiquid and housing propensities at 0.035 / 0.024 make a slow tail even when the
  net-liquid-asset one is low; only a strong pull-back on net liquid assets (MUE, 0.15) offsets it.
- 15:56 to 16:00, NPLOW's dev panel (`evidence/a3/hh/hh3v2/NPLOW.csv`, `HH3_TABLE_NPLOW.txt`): 6 sign, 29 move of 403 against the record.
  R0 / MCE: consumption per +100 bp -0.263 / -0.246 (record -0.267 / -0.279); term premium consumption -0.168 / -0.130 (-0.162 / -0.137);
  commodity-rise consumption +0.894 / +0.739 (+0.892 / +0.746; bar 0.72); government spending consumption -0.733 / -0.388 (-0.534 /
  -0.275); 10 % appreciation consumption +0.141 / -0.149 (-0.089 / -0.204: the R0 SIGN FLIPS; S1, income switch off, keeps -0.100, so the
  income switch carries it; route not decomposed). NOT RUN on NPLOW: the R0 long-run rows on eighteen arms. [Run next, below.]
- 16:00 to 16:05, NPLOW's R0 long-run rows, eighteen arms (`evidence/a3/hh/hh3v2/NPLOW_lr_R0_report.txt`, `NPLOW_lr_mini.log`): R0 wall
  rows failing 30 against the record's 17 (FULL 29); 24 rows change status, five of them toward PASS (eps_g: AU_K, AU_M, AU_X, AU_IB,
  AU_KB_NM). New FAILs: real wage after a world-efficiency rise (+1.050 -> +1.070), imports after a trend-inflation step (+0.0079 ->
  +0.0139), NFA after a term-premium rise (+0.090 -> +0.098). Most new MOVING rows are small at Q(T) (real wage and the real wage level
  after government spending, a rate shock and a trend-inflation step, about 0.005; NFA after a rate shock +0.022 -> +0.026). A landing
  would meet D0 on about thirteen new rows.

## Row HH3 landing (2026-11-20; RULING R458, the principal: "Land the passing design provisionally (my recommendation")

- Options put at 16:05: (1) land NPLOW provisionally (recommended), (2) 0.15 on liquid assets net of debt, (3) accounts only, (4) trace
  further. The principal chose (1).
- 16:06 to 16:19, the LANDING FORM written (`tools/a3/apply_HH3L.py`). The prototype switched its terms in levels, which moved the
  no-shock path and would move the target's history (and so the estimates). The landing form is GAP FORM as rows CT / RY / DW: the
  target keeps the wealth gap and adds au_hh3_on x (the three stock terms - au_c_w x (wealth gap(-1) - X_AU_HHWREF)); the income switch
  reduces to ONE term on AU_YH_DIS_REP, au_hh_np x ((AU_HH_YNP - X_AU_HHYREF) - (D - X_AU_YHDREF)), because AU_YH_INC_AGG is read by
  AU_YH_DIS_REP alone (asserted) and the prototype's switched disposable income is exactly AU_HH_YNP. In deviations from the own no-shock
  path it is the tested design. Switches 1, propensities 0.0095 x 3. Account objects keep a zero history (deviation objects; disclosed).
- 16:20: the workspace test of the landing form started (`tools/a3/hh3L_ws_test.sh`, `evidence/a3/hh/hh3L/`): checkcode, pilot, joint
  diff; NULL (switches 0) against the record; the landing form against the record and against NPLOW; the no-shock path on against off;
  the R0 long-run rows on eighteen arms.
- 16:20 to 16:51, FIRST RUN (`evidence/a3/hh/hh3L/run1/`). Panels: NULL 0 sign, 0 move against the record; the landing form 0 sign, 0
  move against NPLOW (largest cell 0.005) and 6 / 29 against the record, as NPLOW; R0 long-run rows 30 failing, no row differs from
  NPLOW. TWO DEFECTS: (a) the pilot printed "PILOT GATE: FAIL" (WALL 1, the history replication, worst 0.80 on AU_IV_L against 1e-6),
  which the script's summary line hid behind the battery's "ALL PASS" line; I read it as a pass at first. Cause: with the switches ON
  the replication simulates the new objects from their laws while their references held zero histories. (b) The no-shock path moved,
  switches on against off (NFA 5.4e-03 relative, the exchange-rate gap 2.1e-03). Measured by `tools/a3/hh3_term_probe.m`
  (`run1/term_probe.txt`): every term is zero at Q1 and the stock terms at Q2, but the wealth gap differs from the reference pass by
  1.953e-03 at Q2 (its value at Q1). Cause, a property of the RECORD: row CT's wealth law reads X_AU_YHREF(-1), whose launch-quarter value
  is its history definition (disposable income less the income ratio), so the record's no-shock path carries a one-quarter wealth-gap term
  at Q1 that the all-terms-off reference pass does not (au_rho_wlth = 0, so it lasts one quarter). Earlier gap rows read nothing downstream.
- 16:51 to 16:58, FIXES in `apply_HH3L.py`: (a) HISTORY = THE LAW: each object's history is its own law evaluated on the data, recursively,
  where its inputs are finite (0 before; several inputs start 1995Q2), each reference the object's history; (b) THE SECOND PASS: the row's
  five references are filled last, from the record's own no-shock path (every other reference filled, only au_hh3_on and au_hh_np off),
  so the terms are zero on the no-shock path by construction. A second workspace run started 16:55 was stopped before (a); the third
  started 16:58 (`evidence/a3/hh/hh3L/ws_test.log`), with the term probe added.
- 16:58 to 17:29, THIRD RUN (`evidence/a3/hh/hh3L/run3/`): pilot ALL PASS (WALL 1 replication worst 3.2e-10 on AU_U_GAP, wall 1e-6);
  NULL 0 / 0; the landing form 0 / 0 against NPLOW; long-run rows as NPLOW. The terms are 1e-9 at Q1 to Q4, but the no-shock path still
  moves (disposable income +9.3e-06 at Q2, then everything). Cause: the income term measured D against row DW's X_AU_YHDREF, which is
  the ALL-OFF pass's disposable income, and the record's own D differs from it (the same Q1 wealth-gap term, through the household
  account). Fix: the income term gets its own reference X_AU_HHDREF (history = realised disposable income; projection = the second
  pass's). Fourth run started 17:30.
- 17:30 to 18:02, FOURTH RUN (`evidence/a3/hh/hh3L/`, the landing evidence): pilot ALL PASS (replication worst 3.2e-10); candidate joint
  d64eafbd8867 (82 changed lines); NULL 0 sign, 0 move against the record; the landing form 0 / 0 against NPLOW (largest cell 0.005),
  6 / 29 against the record; the no-shock path, switches on against off, 1e-8 to 3e-5 relative at 50 years (was 5e-3; solver
  tolerance, both runs take the wrapper's second solver from period 119); each switched term 1e-9 at Q1-Q4, at most 3e-7; R0 long-run
  rows 30 failing (record 17), none differs from NPLOW. Disclosed, not this row's: row DW's own term is not zero on the record's
  no-shock path (up to 2.7e-4 at Q18; its reference is the all-off pass's), a level property only.
- 18:03: the landing chain started (`tools/a3/hh3_landing_chain.sh`, log `evidence/a3/hh/hh3L/HHL1_chain.log`): apply to the live tree,
  the two files asserted byte-identical to the tested ones, light battery HHL1, then the forward walls alone.
- 18:02 to 19:33, light battery HHL1 (`evidence/a3/hh/hh3L/HHL1_chain.log`): CONVERGES in R0, MCE and HY, 90 min; pilot PASS, joint
  d64eafbd8867 (the workspace candidate); Check RC PASS (YUP -0.0342158790117); D1 PASS; D2' NOT MET (R442's cell); D3 PASS, 16 standing,
  5 regained; INSIDE 21 / 23 / 20; CLASS DIFF3 11 sign (nine near-ties between two lobes; two are consumption after an appreciation in
  R0 and HY, a real change), 21 move of 624. Consumption per +100 bp -0.263 / -0.246 / -0.273 %.
- 19:33 to 19:51, forward walls alone (`evidence/a3/hh/hh3L/HHL1_pf_gates.txt`, stamp 19:33:35): W1 and W2 true; W3e open on the price
  host only; consumption 0.97986 / 0.97195; mining 0.95637 / 0.98107; witness 6.94e-03 against 9.14e-03, INVARIANT.
- 19:53 to 20:20, row HH3's paperwork. The sweep before it (`evidence/a3/hh/hh3L/sweep_before_paperwork.txt`) 31 PASS / 13 non-PASS.
  Done: provenance (17 new parameters classified in `make_provenance_table.py`'s name sets: two estimated, ten data moments, six
  calibrated; run with --check only, UNCLASSIFIED 41 against pin 43); Check D (three shadowing pairs of au_hh_g pinned EXPECTED);
  disclosure line 87, line 11 re-quoted, a note on line 38 (Check DN PASS); the allow row's wording (87 lines); KL; the build
  history's parity-1 quote 62.25 -> 62.19 % (Check U PASS); DD-DESC, DD-APP, TT, S10T regenerated; Check I counts in four paper files
  (557 / 458 / 235 / 855); register 1.-1194 with RULING R458 (the principal) and the CURRENT STATE header (Check RH PASS; rulings index
  449 against pin 448, not yet re-pinned). CORRECTION to what I told the principal: the long-run rows are NOT pinned at this landing; a
  light battery does not run D0, so they are disclosed and owed at the next full battery. And the landing tail is about an hour, not
  six (the six hours on TW0L1 were the tail plus an overnight gap).
- 20:13: the landing tail started, stopped after its first report to correct three unverified phrases in line 87 (a lobe size, a
  year, a unit), restarted 20:22 (`evidence/t3_close/landing_tail.log`).
- 20:20 to 21:38, the landing tail (`evidence/t3_close/landing_tail_HHL1.log`, sweep `sweep_HHL1_tail.txt`): all eight EXAMPLE reports
  carry the 87 disclosure lines; Checks SEC, IOA and CA PASS; the tail's sweep 43 PASS / 1 non-PASS (Check W, re-freeze owed) / 1 allowed.
- 21:45, Check W. Drift saved (`evidence/check_W_drift_before_refreeze_HHL1.txt`: six reports differ); every verdict token compared with
  the frozen record at HEAD and in the working tree before re-freezing (`evidence/check_W_tokens_HHL1.txt`). TWO tokens changed, both
  read: (i) `monetary_irf_report.txt` "reverts by Q60" false -> true (consumption per +100 bp at Q60 2.67e-02 against 1.05e-01 on
  TW0L1; peak quarter Q16 against Q26; wall P3's peak-quarter line prints false as before); (ii) `cutover_package_report.txt` the sign
  count against the certified battery 47 -> 46 of 56: consumption after a 10 % appreciation, +0.142 at Q45 against the reference's
  -0.295 at Q6. The report computes no wall from that count ("SIGN ONLY"), and its verdict line is unchanged (ALL WALLS PASS); the cell
  is the one disclosure line 87 names. Re-frozen citing 1.-1194; Check W PASS.
- 21:56, final guard sweep `evidence/guard_sweep_after_HHL1.txt`: 44 PASS / 0 non-PASS / 1 allowed (Check SCN, row TX1's allow row to
  2026-11-28). Check G on a temporary index: one finding, on a line of this log (a diagnostic variant's zero written as an equation);
  reworded.
- 22:19 to 22:44, the At a Glance page's R0 lines (`run_glance_r0.sh`, log `evidence/a3/hh/hh3L/glance_r0_HHL1.log`): `GLANCE R0: DONE 0
  failed rows`; `glance_irfs.py` 17 figures, 215 panels on d64eafbd8867; page regenerated and published as version 42 (equations and
  responses both on d64eafbd8867).
- CLOSE of the HHL1 landing: the record is the light battery HHL1 on TW0L1 on FQL1 on DW2L1 on the full battery A3F4, joint
  d64eafbd8867. NOT COMMITTED (last commit 0f8cc97ce, not pushed). R458 is provisional, the principal's to confirm or reverse.

## Full battery HHF1 (2026-11-20 night; the principal: "feel free to run full battery while i sleep")

- 23:00: chain HHF1 started on the live tree (`tools/a3/a3_landing_chain.sh HHF1`, log `evidence/a3/landing/HHF1_chain.log`): pilot,
  export, launch recalibration and Check RC, the forward walls alone, the R0 long-run mini, then the full battery with the pilot reused.
  The long-run pin as it stands saved first (`evidence/a3/landing/HHF1_lr_pin_before.txt`, 61 OPEN lines by grep). PLAN, written before
  the result: if the kill is D0 on long-run rows alone, read them to 100 years in R0, strip the row's switches to attribute them, and
  pin them open with owners under an agent-provisional ruling (the R447 / R453 form); if a correctness wall breaks (D1, D4, D5, W1, W2,
  a W3e host other than the opened price host), stop, pin nothing, report.
- 23:00 to 03:15 (2026-11-21), chain HHF1 complete (`evidence/a3/landing/HHF1_chain.log`, scoreboard copy `HHF1_scoreboard.txt`). Pilot
  PASS, joint d64eafbd8867; Check RC PASS (YUP -0.0342189200593, NADD -0.000403829278903); forward-wall pre-check holds (W1, W2 true;
  five W3e hosts pass, consumption 0.97987 / 0.97195, the opened price host 0.99915; witness 6.94e-03 against 9.14e-03); battery 0 STALE
  lines. SCOREBOARD: `KILL(S): D0; D5 (new wall failure: HY monetary exhibit TIER 1)`. D1 PASS, D2' NOT MET, D3 PASS, D4 PASS.
  D0: 31 new long-run failures (16 HY, 4 MCE, 11 R0; real wage 18, NFA 6, imports 3, dwellings 2, exports 1, non-mining capital 1;
  by shock: trend inflation 9, term premium 4, government 4, world efficiency 4, exchange rate 3, price 3, policy rate 3, consumption 1);
  eight rows pinned open now pass. Guard sweep inside the battery 37 PASS / 7 non-PASS (U, W, KL, DD-DESC, TT, S10T stale after the
  recalibrated class table; RP "1 grown or missing"; SCN allowed).
- 03:20 to 03:35, THE D5 LINE IS AN ABORT, NOT A MEASUREMENT. `auspac/parity/hyb_monetary_irf_report.txt` is 36 lines (338 at HEAD) and
  stops after the compile invariants; `auspac/ledger/logs/HHF1_pf.log` prints `PF BATTERY: ABORTED`: `auspac_baseline` line 1227 (ROW
  HH3's second pass) called from `hyb_monetary_irf` line 188 with 800 quarters; every backward solver failed (default at period 119, the
  known stall; solve_algo 9 at 718, 0 at 783, 2 at 446). The exhibit's five other legs (phase 0, phase 2, the MCE exhibit, E2/E3, the
  forward walls) had finished and print their tokens.
- 03:35 to 04:00, located in R0 (three probes, each a minute; `tools/a3/hh3_long_baseline_probe.m`, `hh3_long_scan_probe.m`,
  `noshock_grid.m`; evidence `HHF1_long_baseline_probe.txt`, `HHF1_long_scan_T600.txt`, `HHF1_noshock_grid_margin.txt`):
  (1) `auspac_baseline` returns at 400, 500 and 600 quarters and throws at 700 and 800. (2) On the 600-quarter no-shock path the levels
  grow at one rate (0.5537 % a quarter) but the non-mining margin `AU_MARGIN_NM` is -1e-6 to Q400 and then rises 0.041 a quarter, exactly
  from Q401 (9.19 at Q600); the path with the row's two switches off is the same to the digits printed. (3) The cause is row IOC2's share
  path: `auspac/parity/sdn_share_path.txt` carries 400 quarters (T=400) and is still rising 0.000186 a quarter at Q400;
  `auspac_baseline.m` line 1046 HOLDS the last value after it. So past Q400 the on-model no-shock path is not the balanced path, and by
  about Q700 no solver follows it. This is NOT the household row's economics and it is in the model before the row (switches off = the
  same path); the row's second pass is the first backward solve that any battery leg asks to run on-model past Q600. The hybrid exhibit
  reads rows 1 to Tn <= 400 of the exogenous matrix only (`hyb_monetary_irf.m` lines 175-176, `pf_solve_auspac.m` line 131).
  NOT ESTABLISHED: why the share path still trends at Q400 (row IOC2's object, before this row); not touched.
- 04:00 to 04:10, FIX 1 to the landing form (`tools/a3/apply_HH3L.py`'s late block; `tools/a3/apply_HH3L_fix1.py` replaces the block in a
  tree that carries the row; the block before in `evidence/a3/landing/HHF1_late_block_before_fix1.m.txt`): the full second pass is tried
  first; only on a throw, and only when the share path is shorter than the horizon asked, the pass is solved to the share path's length
  and the six references beyond it continue on the all-terms-off path, joined at that quarter, with a printed line. TESTED in the dev
  workspace (synced from the live tree first): checkcode 0 parse-class; `tools/a3/baseline_hash.m` before and after
  (`HHF1_baseline_hash_before.txt`, `HHF1_baseline_hash_fix1_ws.txt`): the exogenous matrix and the launch data are MD5-identical at 200,
  400, 520 and 600 quarters; at 800 the baseline returns and prints the line. The joint is not touched (d64eafbd8867).
- 04:10: the hybrid exhibit alone in the fixed workspace (`tools/a3/run_hyb_only.m`, log `HHF1_hyb_only_fix1_ws.log`), running.
- 04:12 to 06:25, NOTE ON TIME: the workspace run of the hybrid exhibit did not start until 06:20 (the machine slept while no caffeinate
  was held between two of my commands; `pmset -g log`). It ran 06:20:34 to 06:25:03.
- 06:25, the hybrid exhibit alone in the fixed workspace (`HHF1_hyb_only_fix1_ws_report.txt`, 338 lines, stamp 06:20:38): `TIER 1
  STRUCTURAL WALLS PASS; 7 of 8 TIER-3 COMPARATORS OUTSIDE BAND`; its 88 verdict tokens are those of the committed A3F4 report, one for
  one (two `false` lines are the two un-armed re-pin lines, false at A3F4 too).
- 06:28 to 06:33, FIX 1 applied to the LIVE tree (`apply_HH3L_fix1.py --root`; `auspac/parity/auspac_baseline.m` byte-identical to the
  tested workspace copy; joint d64eafbd8867 unchanged). The aborted report kept (`HHF1_hyb_monetary_ABORTED.txt`). The hybrid exhibit
  alone in the live tree (`HHF1_hyb_only_fix1_live.log`; stamp 06:28:49): 338 lines, TIER 1 PASS. The scoreboard re-read
  (`HHF1_scoreboard_after_fix1.txt`): `D5: PASS (every open wall is ratcheted)`; `THREE-REGIME SCOREBOARD: KILL(S): D0`.
  The battery's forward-wall report read line by line (`HHF1_pf_gates.txt`, stamp 01:46:29): W1 true, W2 true, W3e open on the price
  host only, the five other hosts PASS at HHL1's values, witness 6.94e-03 against 9.14e-03 INVARIANT.
- 06:34 to 06:53, the two reads owed after a D0 kill (`tools/a3/hh3_d0_reads.sh`, log `HHF1_d0_reads.log`; the battery's long-run report
  put back, byte-identical). R0 WALL ROWS FAILING: battery (50 years) 30; the 100-year read (`HHF1_q400_R0_report.txt`) 7; strips at 50
  years: null 30 (the control, = the battery), both switches off 17 (= the record before the row), the income switch off 24, the stocks
  switch off 29. Of the 11 new R0 failures, 10 PASS at 100 years (real wage after government spending, the policy rate and trend
  inflation; NFA after a price shock and a term-premium shock; imports after trend inflation; exports after the exchange rate): slower
  settling, no level trace. The 7 failing at 100 years are five home-only non-mining capital rows (0.926 to 0.963; standing, pinned) and
  the two world-efficiency real-wage rows. THE ONE LEVEL FINDING: after a 1 % rise in world efficiency the real wage ends +1.070 % in
  R0 (+1.065 at 100 years), +1.068 MCE, +1.078 HY, against +1.046 with both switches off and +1.040 with the income switch off alone;
  the row required 1.000 with tolerance 0.05, and the family was already pinned open (row DW's, R447; pinned values R0 efficiency-unit
  wage 0.056, HY real wage 1.053). The income switch carries it. NOT READ: the 4 MCE and 16 HY new rows at 100 years (a forward read to
  100 years costs hours).
- 06:56: full battery HHF2 started on the fixed live tree (`auspac/run_step_fast.sh HHF2`, the pilot reused from `HHF1_pilot0.log` on
  the same joint; log `evidence/a3/landing/HHF2_chain.log`). WHY a second battery: fix 1 changes a keyed file, so neither HHL1 nor HHF1
  is a battery on the tree as it stands. Nothing is pinned until it ends.
- 09:49: full battery HHF2 ended (2 h 55; `auspac/ledger/HHF2.done`, `evidence/a3/landing/HHF2_chain.log`). 0 `PF BATTERY: ABORTED`, 0 STALE lines.
  Every report is HHF1's but for stamps and timings (the long-run report, the class table, the forward-wall report diff to those lines
  only); the hybrid exhibit measured in the battery (338 lines, TIER 1 STRUCTURAL WALLS PASS). Forward walls read line by line: W1 true,
  W2 true, W3a to W3c true, W3e open on the price host only, the witness 6.94e-03 against 9.14e-03 INVARIANT. Scoreboard before the pin:
  `KILL(S): D0`, 31 new long-run failures, D1 PASS, D2' NOT MET, D3 PASS, D4 PASS, D5 PASS (`evidence/a3/landing/HHF2_scoreboard_before_pin.txt`,
  `HHF2_d0_before_pin.txt`). The machine was on battery power from about 06:40; it was back on the charger when the battery ended.
- 09:50 to 09:56: ruling R459 (agent-provisional): row HH3 stays landed, the rows pinned open. `check_lr_neutrality.py --repin` (94 open of
  1,119; 58 before, `HHF1_lr_pin_before.txt`; 9 healed; 45 added = the 31 and 14 tipped siblings of R96's family; the bare-stub pin in
  `HHF2_lr_pin_after_repin_stubs.txt`), owners by `tools/a3/hhf2_pin_owners.py` (4 level rows, 27 slower-settling rows, 14 family rows, a
  note on the 4 world-efficiency rows pinned before); scoreboard `NO KILL. OPEN: D0 OPEN` (`HHF2_scoreboard_after_pin.txt`). The three-regime
  pin is not re-pinned (one new beyond-2x cell, R0 CPI inflation after the permanent commodity rise, the lobe crossing of row TW0: a
  disclosure). Disclosure line 88 (Check DN PASS); line 87's long-run sentence marked superseded; register §1.-1195 and the CURRENT STATE
  header (Check RH PASS); rulings index R459 (Check RIDX PASS, pin 450); Check RP re-pinned (one row grown: the MCE government-consumption
  relative price 50 years after the permanent commodity rise, 0.332 against a pin of 0.261; 0.290 on A3F4); the build history's live pin
  quote (Check U PASS); KL and DD-DESC regenerated; TT and S10T regenerated (the class table is HHL1's to the printed digit: only the
  stamp line changes); the allow row's wording (88 lines).
- 09:56: the landing tail started (`tools/co_landing_tail.sh`, under caffeinate, on AC power).
- 09:56 to 11:32, the landing tail (`evidence/t3_close/landing_tail_HHF2.log`): all eight EXAMPLE reports carry the 88 disclosure lines;
  Checks SEC, IOA and CA PASS; the tail's sweep 43 PASS / 1 non-PASS (Check W, re-freeze owed) / 1 allowed.
- The principal, on the morning report: "1.07 vs 1.04 seems ok unless you are worried by that change" (the world-efficiency real wage),
  then "confirm all three" (R456, R458, R459), then "commit". RULING R460, register §1.-1196 (`tools/a3/r460_apply.py`, run once after
  the tail: the entry, the CURRENT STATE header, and the 45 owner texts of the long-run pin written at HHF2 now read as confirmed);
  rulings index 451 (Check RIDX PASS); Check RH PASS. Disclosure lines 85, 87 and 88 keep their wording until the next landing tail.
- 11:33, Check W. Drift saved (`evidence/check_W_drift_before_refreeze_HHF2.txt`: nine reports differ in numbers); every verdict token
  compared before re-freezing (`evidence/check_W_tokens_HHF2.txt`): against the freeze taken at HHL1, no token changed; against the
  frozen record at HEAD, the two tokens read at §1.-1194 and no other. Re-frozen citing §1.-1195; Check W PASS.
- 11:33, final guard sweep `evidence/guard_sweep_after_HHF2.txt`: 44 PASS / 0 non-PASS / 1 allowed (Check SCN, row TX1's allow row to
  2026-11-28). One commit follows, on the principal's word; no push.
- 11:34: committed 353358ef5; pushed on the principal's "push and commit" (with 0f8cc97ce).
- 11:41 to 11:50, the principal: "discrecpancy share path check please". `tools/a3/sdn_trend_probe.m` (checkcode clean but for the
  global; the first run stopped on a header print, a cell passed to fprintf, corrected) -> `evidence/a3/sdn/sdn_trend_T400.txt`, R0, T = 400.
  The share's straight-line rise (0.000187 a quarter over Q300 to Q400) is the Baumol government deflator (§1.-638, R110): every
  volume grows 2.21 to 2.22 % a year, every price 2.49 % but the public one, 3.08 %; the expenditure side carries it on all of public
  consumption and investment (0.363 of nominal GDP), the production side on non-market value added only (0.244). The share
  arithmetic closes on the measured rise (-0.0746 points of GDP a year). Register §1.-1197 (a read; no model row, no ruling;
  `tools/a3/sdn_trend_apply.py`); Check RH PASS; Check G clean on a temporary index. Disclosure line 5's rate (0.09 a quarter) is stale
  against 0.144 and is corrected at the next landing tail. Not committed.
- 11:55, the principal: "reopen r110. we cant have any deflator growing<>2.5% in the long-run, check FR-BDF maybe for their equation". ROW PG.
  FR-BDF wp736 eq. 92 reads the EFFICIENT wage, pi_G = 0.54*(pi_W - d ebar) + 0.46*pibar; ECB-BASE makes the public consumption deflator a
  function of the public wage and government-sector productivity. AUSPAC's law is the same form with the productivity term at zero.
- 11:49 to 12:30, Tier D (`tools/a3/dev_patch_pg_eff.py`: the wage term less 100*diff(AU_PROD_LAB); evidence `evidence/a3/pg/`). Null 0 of
  208. R0: 1 sign and 1 move of 208 (CPI after a permanent efficiency rise, +0.18 to -0.18; the class is AGREE-, FR-BDF -0.07,
  ECB-(RE)BASE -0.2). R0 + MCE panel: 2 sign, 3 move of 403, all on that shock. Eighteen long-run arms in R0 against the null: the
  world-efficiency real wage 1.0698 to 1.0205 and `AU_RW_L` +0.0756 to +0.0276, both FAIL to PASS; one label change inside tolerance
  (NFA after the exchange-rate shock). The no-shock path with the share path rebuilt in the workspace (`PG_eff_sdn_trend_T400.txt`): every
  price on both sides grows 2.496 % a year over Q300 to Q400 (2.486 over Q100 to Q200, a tail still closing); the share settles at -0.003.
- History, from `auspac/data/dbase_updated.mat` (133 quarters): the non-market price outran the market price by 0.161 a quarter; the
  record law's residual mean -0.030 (naive t -0.4), the efficient-wage law's +0.211 (t +2.3). The restriction is imposed against that
  mean on the principal's word; it goes in the block report and the disclosures.
- 12:30 to 13:02, the landing form in the workspace (`tools/a3/apply_PG.py`, `tools/a3/pg_ws_test.sh` -> `evidence/a3/pg/pg_ws_test.out`):
  checkcode 0 parse-class; pilot gate ALL PASS; the joint differs in 4 lines (candidate a40e6e78b7e2); switch at 0 against the record 0 of
  403; the landing form against the Tier D prototype 0 of 403; deflator growth and the eighteen-arm rows as the prototype's.
- 13:02: `tools/a3/pg_landing_chain.sh` started on the live tree (apply, light battery PGL1, the forward walls, the R0 long-run read). The
  machine is on battery power (78 %).
- 16:03: `tools/a3/pg_landing_chain.sh` ended (`evidence/a3/pg/pg_landing_chain.out`). Light battery PGL1: `LIGHT VERDICT: CONVERGES` in R0, MCE and HY, joint a40e6e78b7e2, 162 min (L1 pilot PASS; L3 Check RC PASS, no STALE; L4 D1 PASS; D3 PASS; D2' NOT MET 3 instances, as the record). Class table against the record: 3 sign, 0 move of 624 cells: the two `eps_eff_bar` CPI cells Tier D predicted, and `eps_g / govt_investment_pct` HY +0.0284 @Q113 -> -0.0284 @Q45 (unbanded; a peak pick between two extremes of the same size; R0 and MCE read negative in both tables). R0 long-run rows, eighteen arms: 29 failing against the record's 30, the three status changes the workspace test printed. **Forward walls (run stamp 2026-11-21 15:45:29): W1 true, W2 true, W3e false with a NEW failing host: `AU_IB_NM` rho2 0.99594 against the bar 0.99288 (record 0.98730); the price host fails as at the record (0.99942, was 0.99915); witness 4.91e-03 against its bar 5.60e-03, INVARIANT; the host's own witness line reproduces the failure at T* + 60 (E(L2) 5.563e-06).** A wall: the row is NOT landed. The live tree carries row PG and PGL1's artefacts, uncommitted.
- 16:07: `tools/a3/pg_w3e_dump.sh` started (the dump copy of the live PF gate, as the 11-04 W3e diagnosis made it; the dump in the scratchpad, the leg table `evidence/a3/pg/PGL1_w3e_legs.txt`): which leg of `AU_IB_NM_TARGET` carries the slow tail.
- 16:2x: the principal, on the new W3e host: "is 0.9959 very different in any important way from 0.99288? they look almost identical", then **"1. keep and make the wall more of a warning than a fail"** (RULING R462; row PG is kept under R461).
- 17:01: the dump ended (55 min; `evidence/a3/pg/PGL1_w3e_legs.txt`; the dump's own gate report reproduces the wall run: `AU_IB_NM` rho2 0.99594). The three legs of `AU_IB_NM_TARGET` sum to the target to 2e-15. The slow tail is the LEVEL OUTPUT-GAP leg, `au_binv_k*AU_Q_GAP(-1)` (row IQ of programme A3): alone it reads rho2 0.99239 (under the bar), E(L2) 5.9e-06; its growth changes sign near Q140 (a second swing, +50 / +13 / -5.7 / -8.4 / -5.3 millionths a quarter at Q100 / Q125 / Q150 / Q175 / Q200). The other two legs decay faster (0.976, 0.972) and are positive in the middle window, so they CANCEL part of the gap leg there (target E(L1) 6.9e-06 against the gap leg's 8.7e-06): the target's ratio crosses the bar by cancellation in the middle window, as the consumption host's did on 11-04 (§1.-1129). It is NOT the price host's slow mode, which I had guessed; the market price itself reads rho2 1.00000 here (the standing miss). Not compared leg by leg with the record: there is no record dump.
- 17:02: `tools/a3/apply_R462.py --root` applied to the live tree (gate: `W3R_FAIL` 0.999, PASS / WARN / FAIL; the screen's reader reads WARN; its self-test 9 of 9, two stale cases re-pointed); checkcode 0 parse-class; the forward walls alone re-started (`evidence/a3/pg/PGL1_R462_pf_gates.txt`).
- 17:18: the forward walls under R462 (run stamp 17:02:09): the same numbers; `AU_IB_NM` WARN, `AU_PQ_NM` FAIL, W3e false, token WALLS MISS; the screen's reader OPEN-KNOWN.
- 17:19 to 17:22: two reads on the landed model, `tools/a3/pg_ratio_probe.m` (`evidence/a3/pg/PGL1_ratio_T400.txt`) and `tools/a3/sdn_trend_probe.m` (`evidence/a3/pg/PGL1_sdn_trend_T400.txt`): every price 2.4924 to 2.4931 % a year over Q300 to Q400; the discrepancy share flat at -0.003 from Q200; public consumption 0.222 of nominal GDP; the net-foreign-asset ratio settles; `AU_GOV_DEBT_RES` falls 0.82 a quarter in a straight line (read, not explained, not compared with the record). First guard sweep (`evidence/a3/pg/sweep1.txt`): 33 PASS / 11 non-PASS: V, U, W, RH, KL, DD-DESC, TT, S10T, SCN (allowed), IOA / CA / SEC not measured.
- 17:22 to 17:24: `tools/a3/pg_paperwork1.py`: disclosure line 5 rewritten, line 89 added, notes on lines 49, 55, 60, 61, lines 85, 87, 88 confirmed under R460; provenance pin (the switch); the allow row's count; the build history's parity-1 quote 62.20 %; the paper's parameter count 856 in four files. Checks V, U, I PASS. KL, DD-DESC, TT, S10T regenerated and PASS.
- 17:24: the landing tail started (`tools/co_landing_tail.sh`, `evidence/t3_close/landing_tail.log`).
- 17:24 to 18:41: the landing tail (`evidence/t3_close/landing_tail.log`): all eight EXAMPLE reports carry the 89 disclosure lines; Checks SEC, IOA and CA PASS (adding-up 3.7e-13; the market account 9.1e-13 on 7 arms; the NFA identity 3.0e-14); the tail's sweep 41 PASS / 3 non-PASS / 1 allowed (Check RH, Check DD-APP, Check W). Check SCN's 12 findings were the ten allowed S8 rows on the PHASE_* reports and two S2 rows citing §1.-1198 before the entry existed.
- 18:41 to 18:42: the paper's three dd appendices regenerated (`make_dd_appendices.py`: 458 equations, 458 variables, 856 parameters; Check DD-APP PASS, Check I PASS). `tools/a3/pg_paperwork2.py`: register §1.-1198 (rulings R461 and R462) and the CURRENT STATE header. Check W: drift saved (`evidence/check_W_drift_before_refreeze_PGL1.txt`, six reports differ in numbers); every verdict token compared before the re-freeze (`tools/a3/pg_w_tokens.py`, `evidence/check_W_tokens_PGL1.txt`): ten reports identical; the forward-walls report differs only by R462's wording (header WARN and FAIL, the investment host PASS to WARN, the WARN summary line). Re-frozen citing §1.-1198; Check W PASS. Rulings index 453 (R461 and R462 read "principal"; Check RIDX in the sweep).
- 18:42: final guard sweep `evidence/a3/pg/guard_sweep_after_PGL1.txt`: 44 PASS / 0 non-PASS / 1 allowed (Check SCN, 10 findings, row TX1's allow row to 2026-11-28). Check G on a temporary index of the whole tree (175 files): the added prose agrees with the live model. Nothing staged, nothing committed.
- 18:43: `run_glance_r0.sh` started (the At a Glance page's R0 lines on a40e6e78b7e2).
- 18:43 to 19:30: `run_glance_r0.sh` on a40e6e78b7e2: GLANCE R0 DONE, 0 failed rows (run stamp 18:43:13); `glance_irfs.py`: 17 figures, 215 panels. `make_model_glance.py`: `AU_PI_G` added to the prices block's equation list (the law row PG changed was not on the page); the At a Glance page republished, version 43. Guard sweep re-run after it (`evidence/a3/pg/guard_sweep_after_PGL1.txt`, overwritten): 44 PASS / 0 non-PASS / 1 allowed. Row PG's landing is complete; nothing committed.
- 20:13: the principal: "Commit then explore the falling revenue". Commit 33b76c41a (row PG, R461, R462, §1.-1197 and §1.-1198; pre-commit checks PASS; not pushed).
- 20:15 to 20:20: `tools/a3/pg_rev_probe.m` (checkcode clean; the first run stopped in its history block on a date-count bug, fixed; second run stamp 20:17:11, DONE) -> `evidence/a3/pg/PGL1_rev_T400.txt`. `AU_REV_RES_GAP` sits at +0.82 % of GDP on the no-shock path for ever (0.74 at launch, 0.98 at Q20): the reference mining shares (4.80 % and 5.85 %) are set on the history-mean A$ commodity price, the path's shares settle at 8.68 % and 9.43 % because `AU_PCOM_BAR` stays at the launch level. With `au_pg_eff_on` at zero (indicative) the gap fell without end (0.45 at Q400), so the fall predates row PG; row PG made it a straight line. Household transfers net the standing gap out (`X_AU_TGRREF`). Register §1.-1199 (`tools/a3/pg_rev_register.py`), a read: no model change, no ruling. Not committed.
- about 20:22: the principal: "leave it and correct the disclosure ; then investigate the other deflators in the model to make sure there are not other issues like the government consumption deflato". RULING R463. Disclosure line 5's last sentence corrected (text only, 89 lines).
- 20:25 to 20:40, the deflator audit (R0; reads): `tools/a3/defl_audit_probe.m` (four arms; `evidence/a3/pg/defl_audit.txt`, stamp 20:32:09, DONE), `defl_hist_resid.m`, `defl_hist_rel.m`, `defl_launch_probe.m`, `defl_gaps_probe.m` (each checkcode clean, each DONE). Every deflator grows at one rate on the no-shock path (2.4924 to 2.4931 % a year over Q300 to Q400); target +1 point: every price and wage +1.0000; foreign trend inflation +1 point: no domestic price moves. The common rate is 0.007 under the target at year 100 (a slow mode: unemployment gap +0.024 and rising). The trend-off arm did not settle: void. Two reporting-only wedges (`AU_PI_W_M` +0.0098 point a year; the tradable split). History: dwelling investment +0.31 % a quarter against the market price (t 2.9; its residual's trend t 9.8, frozen at 3.018 in the projection), dwelling services +0.31 (t 2.6), business investment -0.385 (t -3.8), non-energy imports -0.49 (t -1.7). The first history read (`defl_hist_resid.txt`) reads residual MEANS, which for a law with an error-correction term are its level constant, not a drift: superseded by `defl_hist_rel.txt` (trend of the residual, and the data's own differentials).
- 20:40: `tools/a3/defl_audit_register.py`: disclosure line 5 (the audit), register §1.-1200 (R463 and the audit), the header. KNOWN_LIMITATIONS regenerated; rulings index 454; guard sweep 44 PASS / 0 non-PASS / 1 allowed. Not committed.
- R464 (the principal: the mining-wage and tradable-split wedges are noted, not addressed) added to register §1.-1200; rulings index 455.
- about 20:50: the principal: "do 3, then 2" (the dwelling-investment deflator; the no-shock path not coming to rest).
- 20:55, item 3, Tier 0 `tools/a3/defl_ih_tier0.m` (`evidence/a3/pg/defl_ih_tier0.txt`): FR-BDF (eq. 53-54) and ECB-MC carry a time trend in the housing-investment deflator's target. Dwelling investment: speed -0.005 with no trend, +0.052 (t 1.5) with one, target trend +1.40 % a year; the model's frozen residual is that trend stopped at launch: nothing to change. Business investment: speed 0.0126 with no trend, 0.118 (t 3.3) with FR-BDF's two trends, 0.150 with free weights.
- 20:56 to 21:04, Tier D `DEV_SET="au_b_ecm_pib=0.118"` (IBEC1) [superseded] (2026-11-22, row IBD: a trial value, not the model's) with its null control (IBECNULL, 0 of 208): 1 sign, 7 moves of 208; the material cell is business investment after a market-price shock. A candidate, not built.
- 21:05 to 21:12, item 2: `tools/a3/rest_dump_probe.m` + `tools/a3/eq_terms.py` (term-by-term evaluation, identity check exact). Guess 1 (the price law's standing exchange-rate level term) REJECTED by experiment (`rest_exp_probe.m`: the gaps grow). Guess 2 (`AU_YHAT_NM` nets mining investment by raw growth, standing -0.00022) is a real law fault but moves the unemployment gap only 0.0241 to 0.0237 (`rest_exp2_probe.m`). THE CAUSE (`rest_expg_probe.m`, `rest_exp3_res_L_O.txt`): the launch calibration's hours constant NADD closes the unemployment gap at Q200 while the slow stocks still move; with the residual at zero the path rests at 2.5001 % a year, unemployment gap +0.0013. The budget's standing gaps: resource revenue +0.0082 and the spending leg +0.0054 (public spending 2 % under its launch share), handed back by the stabiliser.
- 21:13: `tools/a3/rest_register.py`: disclosure line 5 (two sentences), register §1.-1201, the header; KNOWN_LIMITATIONS regenerated; guard sweep 44 PASS / 0 non-PASS / 1 allowed; Check G clean. Not committed.
- about 21:15: the principal: "Yes" (re-estimate the business-investment deflator in FR-BDF's form): RULING R465, row IBD. `tools/a3/defl_ib_tier0b.m` (`evidence/a3/pg/defl_ib_tier0b.txt`; ⚠ its "target trend" columns print the wrong sign, the magnitudes are right): the speed by kink date, 0.026 (2000) to 0.191 (2011Q3, best fit) to 0.035 (2019); 0.09 to 0.19 for a kink in 2007 to 2015; stable to a 2019 sample end and COVID dummies. `tools/a3/apply_IBD.py`, `ibd_ws_test.sh`, `ibd_landing_chain.sh` written, NOT run: nothing applied to any tree.
- 21:17 to 21:51, Tier D `DEV_MCE=1 DEV_SWEEP` (IBD0; `evidence/a3/pg/dev_IBD0.out`; the record panel computed and cached): kink 2011Q3 (speed 0.191) 1 sign, 2 moves, 15 peak-quarter of 403 cells; kink 2008Q3 (0.119) 1 sign, 2 moves, 14 peak-quarter. The same two cells both times: business investment after a market-price shock (R0 +0.209 to -0.195; MCE +0.357 to +0.31). The kink date does not matter for the responses.
- about 21:30: the principal: "this kinked trend, could we use a similar type (with different kink) in other model equtionsa?" then "yes try it across all ECM first before landing the BI row". The landing is HELD.
- 21:51, `tools/a3/ecm_trend_screen.m` (`evidence/a3/pg/ecm_trend_screen.txt`): 23 error-correction equations (resource exports not screenable: its gap is zero in the data base). A SCREEN (hosts carry their own lag only). A linear trend alone moves the speed for dwelling investment (0.057 to 0.142, trend t -2.8, model 0.05) and public investment (0.077 to 0.41, model 0.072); a kink is needed for the business-investment deflator (0.012 to 0.12-0.19), non-energy import prices (0.021 to 0.18-0.25, model 0.018), mining investment (0.039 to 0.07-0.09, model 0.03), public consumption (-0.002 to 0.04-0.12, model 0.05), farm exports (0.18 to 0.30-0.39, model 0.10) and house prices (0.033 to 0.08-0.10, model 0.030). No effect: non-mining business investment, hours, the market price, non-resource exports, imports (event kinks), the consumption deflator, the export deflators, CPI energy and food. Consumption: 0.094 to 0.15-0.24, fit gain 1 to 4 %.

## 2026-11-22 (Sunday): BATCH TR2 (target trends in four fits)

- 07:30, the principal, on the screen's shortlist (dwelling investment; non-energy import prices; public investment and mining investment): "1,2 and 3 all together". Ruling R466 (R465 is row IBD). One batch with the business-investment deflator row.
- 07:35, Tier 0 in the blocks' own frames. `tools/a3/tr_ols_t0.m` (`evidence/a3/tr2/tr_ols_t0.txt`), the two laws their blocks fit by OLS; the no-trend line reproduces the model of record's coefficients in both. Non-energy import prices (prices.m (1a)): speed 0.018 with no trend, 0.008 (t 0.5) with a linear trend, 0.157 (NW t 3.7) with a linear trend and one that stops at 2011Q3, 0.12 to 0.18 for any kink from 2010 to 2017, 0.164 with the kinked trend alone (the target falls 2.6 % a year to 2011Q3, flat after); to 2019Q4 0.26, from 2000Q1 0.11, with three COVID dummies 0.157. Public investment (fiscal.m ROW IGE): speed 0.072 (t 1.9) to 0.435 (t 5.0) with a linear trend (t 4.5), momentum -0.315 to -0.137, roots 0.64 and -0.21; a kink adds nothing (t 1.1 to 1.6); to 2019Q4 0.448; the gap less a linear trend is stationary (Dickey-Fuller t -6.5).
- 07:40, `tools/a3/tr_pac_t0.m` (`tr2_t0.sh`; `evidence/a3/tr2/tr_pac_t0_dwelling.txt`, `tr_pac_t0_mining.txt`): the two PAC hosts by a PAC-consistent concentrated NLS (the h vector re-minted on a 38 x 23 grid; SP.L0's method). Controls: block h at the record point equals the joint's (2.8e-17, 2.3e-13); the hand-built residual at the record point equals the baseline's inverted residual (5.6e-17 and 1.6e-14 over 116 quarters); h moves with the speed. DWELLINGS: optimum speed 0.07 (95 % set 0.03..0.11) with no trend, 0.15 (0.09..0.22) with a linear trend (t -4.7; the target outgrew dwelling investment by 1.1 % a year), the speed of record rejected (LR 8.1); the same with a dummy on each quarter of 2020-21 (0.15, 0.08..0.22) and with the short-run legs held; a kink adds nothing (t -0.2 to -0.6); own lag 0.20 to 0.25. MINING: NOT SUPPORTED in the block's frame. Optimum 0.02 with no trend, 0.05 with a linear trend and a kink at 2011Q3; the two trends are not jointly significant (LR 4.8 against 5.99) and the calibrated speed of record lies inside every 95 % set (record-point LR 2.1 to 3.6). The screen's 0.07 to 0.09 came from a host with only its own lag; the block's commodity-price and capital-stock legs take it away. Mining investment is NOT in the batch.
- 07:42, `tools/a3/apply_TR2.py` written (ROW PMT prices.m (1a), ROW IGT fiscal.m, ROW IHT dwelling.m; switches AUSPAC_PMT / AUSPAC_IGT / AUSPAC_IHT = notrend), with `tr2_ws_test.sh` (workspace pilot; candidate joint kept outside the repository) and `tr2_dev_patch.py` (Tier D on the pilot's joint). Workspace pilot started.
- 07:49, `tr2_ws_test.sh` (`evidence/a3/tr2/tr2_ws_test.out`): both apply scripts in the dev workspace, checkcode clean on the three block files, the workspace pilot PILOT GATE ALL PASS. Estimates as the Tier 0 read them: `au_pmne_ecm` 0.1567 (NW t 3.66; the target moves -2.73 % a year before 2011Q3, +0.30 after), `au_b_ecm_pib` 0.1910 (t 4.29), `au_b_ig` 0.4348 (t 4.97) with `au_rho_ig` -0.1368, `au_ecm_pac_ih` 0.15. Joint diff: 60 lines, all parameter assignments (12 coefficients, the rest the dwelling host's re-minted expectation weights); candidate joint dcf03cf8483b, kept outside the repository; tested block hashes in `evidence/a3/tr2/tested_blocks.sha`.
- 08:01, Tier D TR2A on the pilot's joint (`tr2_dev_patch.py`; R0 + MCE; `evidence/a3/tr2/dev_TR2A.out`): 9 sign, 62 move, 62 peak-quarter of 403 cells. Sign changes: six are a change in which of two opposite extremes is larger (CPI and the policy rate after an efficiency or NAIRU shift; R0 CPI after a commodity rise, +0.150 at Q2 unchanged against a trough -0.150 at Q8 now -0.136, `paths_record.txt` / `paths_variant.txt`), row IBD's cell (R0 business investment after a market-price shock), and two cells under 0.05 % after a world-demand shock in MCE. Moves: dwelling investment responds sooner and more (R0, +100 bp class shock: trough -0.99 at Q12 to -1.09 at Q8; after a NAIRU fall +1.98 to +2.71); public investment follows its target sooner; imports after a market-price shock -0.16 to -0.24. Long-run mini (four arms): 89 PASS, 3 FAIL against 87 and 5 on the null run; the two capital-stock rows that fail are the record's.
- 08:03, `tr2_landing_chain.sh` started (tag TR2L1, unused): apply to the live tree, the light battery, the forward walls alone, the R0 long-run rows on eighteen arms. The Mac is on battery power (98 %); `caffeinate -ims` holds idle sleep only.
- 11:06, the landing chain ended (`evidence/a3/tr2/tr2_landing_chain.out`). Light battery TR2L1: pilot PASS, joint dcf03cf8483b (the tested one), Check RC PASS, LIGHT VERDICT: CONVERGES in R0, MCE and HY (155 min). Class table against PGL1's: 14 sign, 67 move of 624. Forward walls alone (run stamp 10:39:17): W1, W2 and W3e true; W3e with two hosts warned under R462, `AU_PQ_NM` 0.99900 (under 0.999 by less than 0.00001; 0.99942 before) and `AU_HH_COR` 0.99765 (0.98772 before); `AU_IB_NM` 0.964 (0.99594 before). R0 long-run rows, eighteen arms: 39 rows not passing against PGL1's 49; two new failures, net foreign assets after a spending shock (-0.082) and after a rate rise (+0.051).
- 11:10, the same rows at 400 quarters in R0 (`evidence/a3/tr2/TR2L1_q400_R0_report.txt`): both net-foreign-asset rows back to -0.001 and +0.001; five failing arm-regimes, all the standing `AU_KB_NM` row. The record's long-run report restored after each read.
- 11:13, `tools/a3/ct_cells.py` (the two class tables side by side) and `tools/a3/tr2_paperwork1.py` run: disclosure line 90, notes on lines 33, 67 and 88, the Check SCN allow row (90 lines), the build history's parity-1 quote (61.10 %; Check U read 62.20 against a live 61.10 before the edit). `co_landing_tail.sh` started at 11:14. `tools/a3/tr2_paperwork2.py` (register §1.-1202, R465 and R466, the header) written, to run after the tail.
- 13:14, the landing tail ended (`evidence/t3_close/landing_tail.log`): eight EXAMPLE reports with 90 disclosure lines; Checks SEC, IOA and CA PASS. Its sweep: 38 PASS / 6 non-PASS, all paperwork (Check W, the register header, the generated limitations, description and the paper's two generated tables).
- 13:15 to 13:16: `tools/a3/tr2_paperwork2.py`: register §1.-1202 (rulings R465 and R466) and the CURRENT STATE header. Check W: drift saved (`evidence/check_W_drift_before_refreeze_TR2L1.txt`); every verdict token compared before the re-freeze (`evidence/check_W_tokens_TR2L1.txt`): ten reports identical; the forward-walls report differs as §1.-1202 says (W3e false to true, the price host FAIL to WARN, the consumption host PASS to WARN, the investment host WARN to PASS). Re-frozen citing §1.-1202; Check W PASS. Rulings index 457 (R465 and R466 read "principal"). Regenerated: `KNOWN_LIMITATIONS.md`, the model description, the paper's regime table and response tables (generated cells only), the three dd appendices (458 equations, 458 variables, 856 parameters).
- 13:16: guard sweep `evidence/a3/tr2/guard_sweep_after_TR2L1.txt`: 44 PASS / 0 non-PASS / 1 allowed (Check SCN, 10 findings, row TX1's allow row to 2026-11-28). Check G on a temporary index of the whole tree (194 files): one LOG line quoting a Tier D trial value marked, then the added prose agrees with the live model. Nothing staged, nothing committed.
- 13:17 to 13:21: Tier D's null control on the landed model (`evidence/a3/tr2/dev_TR2NULL.out`): 0 sign, 0 band, 0 move of 208 cells against the record dcf03cf8483b.
- 13:21: `run_glance_r0.sh` started (the At a Glance page's R0 lines on dcf03cf8483b).
- 13:21 to 14:17: `run_glance_r0.sh` on dcf03cf8483b: GLANCE R0 DONE, 0 failed rows (run stamp 13:21:15); `glance_irfs.py`: 17 figures, 215 panels. `make_model_glance.py`: `AU_PI_IB` and `AU_PI_M_NE` added to the prices block's equation list (two of the batch's four laws were not on the page); the At a Glance page republished, version 44. Guard sweep re-run after it (`evidence/a3/tr2/guard_sweep_after_TR2L1.txt`, overwritten) and Check G on a temporary index. Batch TR2's landing is complete; nothing committed.

## 2026-11-22 afternoon: REVIEW ITEMS (the principal: "do them in order you want, only do tiny batteries, and work through all of them without pausing unless it seems extremely important")
- 14:20 to 15:20: the whole-model read (my own pass on the demand blocks; four parallel readers on prices / trade / fiscal / financial, supply / identities / long-run rows, the impulse responses against bands and comparators, and the estimation evidence). Ten items put to the principal; the reply above. Evidence folder `evidence/a3/rv/`.
- 15:24 to 15:35, ITEM 1, ROW RK (candidate, NOT landed): `tools/a3/apply_RK.py` adds a launch re-base of the relative price of capital goods to `auspac/parity/auspac_baseline.m` (add-factor `-au_rkb_rpk*AU_RP_K(launch)/100` = +0.137109 on `res_AU_RKB_GAP`; `AUSPAC_REBASE_RPK=0` disables), the rule of rows SP.LD2a / SP.LD3a. Found by `eq_terms.py` on the PGL1 dump: `au_rkb_rpk*AU_RP_K/100` = -0.137 every quarter because `AU_RP_K` is centred on the first history quarter and reads -50.7 at the launch. Tier D RK1 (R0, the patch in the dev workspace; `evidence/a3/rv/dev_RK1.out`): 1 sign, 1 band (in), 12 moves of 208 cells (commodity-rise business investment +2.34 to +2.61; perceived-inflation GDP +0.39 to +0.34; public-spending consumption -0.751 to -0.740, into its band). No-shock path, R0, 400 quarters, STALE launch calibration (dump in the scratchpad, stamp 15:29:40): `AU_RKB_GAP` +0.06 at Q1, +0.17 at Q40, +0.12 at Q400 (-0.07, -1.06, -1.17 before the row, PGL1 dump); business investment to GDP 0.117 to 0.106 (0.122 before); capital per effective labour +0.09 by Q400 (+0.27). Landing needs the launch recalibration, so it waits for a light battery.
- 15:31 to 16:08, ITEM 2, the wage Phillips slope (candidate, NOT landed). `tools/a3/wk_t0.m` -> `evidence/a3/rv/wk_t0.txt` (token DONE): control A reproduces review row 3.5 (kappa 1097.11, t 1.96; Newey-West t 2.03; t against the model's value +1.44); with a constant 1207.5 (t 2.09); full sample 1828 (t 2.74); to 2019Q4 1159 (t 1.81); to 2007Q4 1677; from 2008Q1 622 (t 1.00); free lag, indexation and productivity 1244 (t 2.00; with a constant 1097, t 1.71). Every variant is above the model's value [superseded] (289.8781, a slope of 0.058 % a quarter per point; the variants give 0.12 to 0.37). The reference fitted that kappa on a 14-term present value whose unemployment loading was 0.0633 (register: `au_w_slack` 0.001834); ruling R74 replaced the regressor by `(1-0.98)*AU_U_GAP(-1)` and the kappa was not re-scaled, so the reference's own slope (0.183) corresponds to 917.03 on R74's regressor. Tier D WK1 (R0 + MCE, `evidence/a3/rv/dev_WK1.out`, 36 minutes: the MCE record was not cached): 917.03 gives 7 sign, 44 move of 403 cells (20 in R0, 46 in MCE); the estimate 1097.11 gives 11 sign, 65 move. MCE CPI after +100 bp -0.171 to -0.241 at the estimate; MCE consumption after +100 bp -0.241 to -0.299; R0 consumption after a permanent commodity rise +0.842 to +0.931 at 917. Nothing breaks. Candidate for the batch: 917.03, the reference's slope carried to R74's regressor, which no estimate rejects (the block's estimate is 0.32 standard errors above it); the principal's to confirm.
- ITEM 4 (the income-tax cyclical term, `alpha_tau`): closed by measurement, no change. The block's estimate is 0.0046 (t 0.04; `ROW SP.F tax law` line of the pilot log), a standard error near 0.115, so the ported 0.05 is 0.4 standard errors away: the data do not tell zero from the anchor.
- The model description's consumption and dwelling introductions corrected (`deployment_blockers_workflow_2026-10-07/MODEL_DESCRIPTION_body.md`: the income ratio and the three household stocks of rows A1 and HH3; the dwelling target's user-cost and stock legs of rows IHR and IHK; row IHT's speed; no values quoted); description and dd appendices regenerated, Check DD-DESC PASS.
- 16:08 to 16:15, ITEM 5 (the perceived-inflation shock): EXPLAINED, no model change. Tier D FI0 (R0, `DEV_SET="au_rkb_fisher=0"`, `evidence/a3/rv/dev_FI0.out`): business investment +3.055 to -0.139, GDP +0.388 to +0.037, CPI year-ended +0.163 to +0.052: the whole response is the business user cost's expected-inflation term. A +1 pp belief is a 1 pp fall in the perceived long real rate with almost no policy answer; the size follows from the user-cost elasticity. Committed class tables: business investment +0.47 (2026-11-09) to +1.08 (11-15) to +3.07 (11-19). Disclosure line 29 carried "nearly inert" with GDP +0.04: a dated note added (text only).
- 16:12 to 16:15, ITEM 8 (the NFA valuation leg): `tools/a3/dev_patch_nr.py` (the leg reads the change of `AU_S_GAP + AU_S_BAR`), Tier D NR1 (R0): 0 sign, 0 band, 0 move of 208 cells; long-run rows on seven arms against TR2L1's read: net foreign assets move by 0.001 to 0.002 (the valuation jump decays at `au_theta_nfa`). A consistency fix with no measurable effect on any read; a candidate for the batch.
- 16:16 to 16:22, ITEM 3 (the trend screen's second tier), the two OLS laws: `tools/a3/tr3_ols_t0.m` -> `evidence/a3/rv/tr3_ols_t0.txt` (token DONE; both controls reproduce the blocks: public consumption native -0.0013, house-price speed 0.0303 t 1.86).
  - PUBLIC CONSUMPTION: no change. No trend -0.001; linear trend 0.006; linear + kink 0.044 (2008Q3, t 1.9), 0.076 (2011Q3, t 2.6), 0.120 (2013Q3, t 3.2), 0.108 (2015Q3); the kinked trend alone -0.001. The speed depends on the kink date and the ported 0.05 [the model's value] lies inside the range (0.87 standard errors under the 2011Q3 fit): the block's anchor test (t -3.81) rejected it only because its fit carries no trend. Closed by measurement.
  - HOUSE PRICES: a candidate (row PHT, NOT landed). With a linear trend and a kink the speed is 0.116 (2003Q4, t 4.4, residual sd 0.01487), 0.118 (2008Q3, t 3.3, sd 0.01547; 0.134 on the full sample, 0.108 to 2019Q4), 0.061 (2011Q3), against 0.030 with no trend (sd 0.01668); the free real-rate loading turns from +0.004 (t 0.0) to -0.39 to -0.77 (t -1.3 to -2.5), which is ruling R446's -0.47; the reference's speed 0.184 is no longer rejected at 5 % (t -1.9, -1.5 on the full sample). At the model's speed the long-run rate effect is -0.47/0.030 = -15.5, three and a half times the reference's (-0.8253/0.184 = -4.5); at 0.118 it is -4.0. Tier D PHT1 (R0, `DEV_SET="au_lambda_ph=0.1179,au_rho_ph=0.5949,au_alpha_ph_hd=0.5477"` [superseded] (trial values of a dev-loop run, not the model's), the 2008Q3 ex-2020-21 fit with the housing-demand loading by the block's long-run rule; `evidence/a3/rv/dev_PHT1.out`): 0 sign, 1 band (in), 11 move of 208: dwelling investment per +100 bp -1.109 to -0.974, consumption -0.260 to -0.230, imports -0.406 to -0.355. Long-run rows on six arms against TR2L1's read (`tools/a3/lr_diff.py`): 14 not passing against 13, three label changes inside tolerance.
  - VALUE-ADDED PRICE and CONSUMPTION hosts: no change, closed on the first screen (`evidence/a3/pg/ecm_trend_screen.txt`). The price host's speed is 0.017 to 0.034 (t under 1.2) with or without trends, so there is no trend bias to remove; the calibrated 0.05 against a native 0.025 is the block's disclosed anchor choice. The consumption host reads 0.094 (t 2.6) with no trend and 0.15 to 0.26 with one (trend t 1.1, residual sum cut under 5 %), the model's 0.12 between them; its block has no estimator and building a PAC-consistent one is a row of its own (the expectation `pe_yh` carries a non-minted term). Mining and business investment were covered by batch TR2's Tier 0 and the screen.
- 16:23, ITEM 6 (exports and the exchange rate): EXPLAINED, no change. `tools/a3/shock_dump_probe.m` (R0 response paths of any variables to a class shock) -> `evidence/a3/rv/shock_dump_x.txt`: after a 10 % appreciation non-resource exports fall 2.06 % at Q4 (target elasticity `au_xnr_gamma` 0.536, estimated, NW t 5.8; the gap decays to -1.0 by Q8), resource exports do not respond (+0.17 %, supply-determined, 52 % of exports), farm exports 0.00, total -0.76 %. The comparator band (-2.25 to -3.55) is from economies without a supply-determined resource half. After +100 bp the total's late trough (-0.06 at Q40 to Q60) is resource exports following mining output, not competitiveness (non-resource -0.20 at Q12).
- 16:24 to 16:43, ITEM 7 (unemployment per unit of GDP in the forward regime): EXPLAINED, no change. Tier D LEC1 (MCE only, three shocks, `DEV_SET="au_ecm_pac_l=0.157"` [superseded] (trial values of a dev-loop run, not the model's), the hours fit's native speed; `evidence/a3/rv/dev_LEC1.out`): unemployment after a 10 % appreciation +0.617 to +0.337, after +100 bp +0.170 to +0.129, after a consumption shock -0.388 to -0.189. The forward regime's larger unemployment response is the calibrated hours speed (0.30 against a native 0.157, t 1.53): with model-consistent expectations the host moves at once. R0's response per +100 bp (+0.09) is already under its band, and a slower speed there needs the expectation re-minted (not tested). The calibrated value stays.
- ITEM 9 (the unemployment leg of transfers, `au_alpha_tr_u` 0.3, received by households and paid by no budget): confirmed in the equations (`consumption_joint.mod:3280` against `:3193`; audit 2's row AU2.F1 zeroed the budget's output-gap loading on the same principle). Size, by arithmetic [inferred]: transfers are 14.7 % of non-property income (`au_w_sav_t` over the two weights), near 8.5 % of GDP; the rule's long run is 0.6 % of transfers per point of unemployment gap, so about 0.05 % of GDP per point. NOT fixed (a new budget term for a leak of that size); to be disclosed at the next landing.
- 16:44, `tools/a3/pht_kink_t0.m` -> `evidence/a3/rv/pht_kink_t0.txt` (token DONE), the house-price law on a half-yearly kink grid 1999 to 2019: best fit 2003Q3 on the block's sample (speed 0.1129, t 4.41, t against the reference's 0.184 -2.78; persistence 0.505; free real-rate loading -0.386, t -1.5; housing demand +0.634, t 1.8), 2005Q3 on the full sample (0.136); the speed is 0.09 to 0.135 for any kink from 2002Q3 to 2008Q3 and 0.057 to 0.087 at 2010 to 2012.
- 16:45 to 16:51, BATCH RV assembled in the dev workspace (`tools/a3/rv_ws_test.sh`, `evidence/a3/rv/rv_ws_test.out`; nothing in the live tree): rows RK (`apply_RK.py`), WK (`apply_WK.py`: when review row 3.5's estimate is not adopted the reference's slope ships on the simulated regressor, `au_w_kappa` 917.0283, the estimate 0.32 standard errors above it; `AUSPAC_WK=ported` restores), PHT (`apply_PHT.py`: the house-price fit with a constant, a linear trend and a trend stopping at 2003Q3; `au_lambda_ph` 0.1129, `au_rho_ph` 0.5050, `au_alpha_ph_hd` 0.5246 by the row's long-run rule, the rate loading stays R446's -0.47 with the free estimate 0.33 standard errors from it; the law's roots become a complex pair, modulus 0.711, were 0.92 and 0.61; `AUSPAC_PHT=notrend` restores) and NR (`apply_NR.py`, financial.mod). Checkcode clean on the three .m files; workspace pilot PILOT GATE ALL PASS; joint diff 10 lines (four parameters, the NFA equation, expectation weights none); candidate joint 9d23c01c7b5d kept in the scratchpad.
- 16:52 to 16:56, Tier D RVA on the batch (R0, `tools/a3/rv_dev_patch.py`, eighteen long-run arms; `evidence/a3/rv/dev_RVA.out`): 4 sign, 3 band (2 in, 1 out), 24 move of 208 cells. Dwelling investment per +100 bp -1.109 to -0.941; consumption after a public-spending shock -0.751 to -0.685 (into its band) and CPI year-ended +0.443 to +0.469 (out of its band, edge 0.46 not checked); consumption after a permanent commodity rise +0.842 to +0.939 (further over the plausibility bar 0.72); the sign changes are peak picks (efficiency CPI, exchange-rate consumption +0.143 at Q46 to -0.118 at Q7, term-premium exports, world-demand dwellings under 0.03). Long-run rows against TR2L1's read: 43 not passing against 39; `eps_g / AU_NFA_GDP` -0.082 FAIL to -0.042 MOVING; one new failure, `eps_g / AU_HH_COR` +0.0113 against tolerance 0.01 (+0.0073 before). The MCE run (RVM) started 16:57.
- 16:56 to 17:05, Tier D RVM on the batch (R0 + MCE, `evidence/a3/rv/dev_RVM.out`): every arm solves in both regimes; 17 sign, 71 move, 58 peak-quarter of 403 cells. MCE per +100 bp: CPI year-ended -0.171 to -0.209, dwelling investment -1.016 to -0.893; MCE consumption after a 10 % appreciation -0.148 to -0.216; MCE consumption after a permanent commodity rise +0.664 to +0.621 (R0 +0.842 to +0.939). The sign changes read as picks between two lobes of similar size (permanent-supply CPI and policy-rate cells, exports and the exchange rate after the belief and term-premium shocks, cells under 0.06); read off the printed extremes and quarters, not the paths.
- 16:57 to 16:58, the live tree after the text edits: `KNOWN_LIMITATIONS.md` regenerated (the note on disclosure line 29); guard sweep `evidence/a3/rv/guard_sweep_after_review.txt` 44 PASS / 0 non-PASS / 1 allowed; Check G on a temporary index clean after two dev-loop trial values in this LOG were marked. Batch RV is NOT applied to the live tree: its landing needs one light battery (row RK moves the no-shock path, so the launch recalibration must run). Nothing committed.
- 18:05, the principal: "land the batch and implement decisions as needed" (ruling R467: batch RV lands; the wage slope and the house-price kink follow the agent's recommendation under that delegation). `tools/a3/rv_landing_chain.sh` started (tag RVL1, unused): the four apply scripts on the live tree, one light battery, the forward walls alone, the R0 long-run rows on eighteen arms at 200 and 400 quarters. Charger in (100 %).
- 20:20 to 20:43, LIGHT RVL1 (`auspac/ledger/RVL1.done`, `evidence/a3/rv/rv_landing_chain.out`): `LIGHT VERDICT: CONVERGES` in R0, MCE and HY, joint 9d23c01c7b5d (the workspace test's hash), pilot PASS, Check RC PASS, both no-shock references converged, D1 PASS, D3 PASS, D2' NOT MET (2 instances), 23 sign and 65 move of 624 cells against TR2L1. **The forward walls alone (run stamp 2026-11-22 20:20:15, `evidence/a3/rv/RVL1_pf_gates.txt`): W1 true, W2 true, W3e FALSE on two hosts that pass on the record**: the price host (ratios 0.99871 and 0.99961; record 0.99717 and 0.99900, bar 0.999 under R462) and the employment host (first ratio 1.00000; record 0.96952). The report's own factor table: after the permanent commodity-level rise the wage-growth deviation is 2.7e-4, 3.0e-4, 3.3e-4 a quarter at Q50, Q100, Q190 (record 7.8e-5, 7.2e-5, 7.0e-5), about the ratio of the two wage slopes [inferred: row WK]. R0 long-run rows, eighteen arms: 46 not passing at 200 quarters (record 39), 5 at 400 quarters (record 5, the same rows). The scoreboard prints NO KILL with W3e "OPEN-KNOWN (ratcheted)"; the screen reader prints STOP on the two new hosts. The landing is HELD: no paperwork, no landing tail.
- 20:46, `tools/a3/rv_w3e_diag.sh` started in the dev workspace (the live tree is not written): the forward walls alone with row WK switched off (workspace pilot, `AUSPAC_WK=ported`), then also PHT, then also RK, stopping at the first variant on which W3e prints true. Output `evidence/a3/rv/rv_w3e_diag.out`.
- 20:46 to 21:56, `rv_w3e_diag.sh` variant RVW1 (rows RK, PHT, NR; row WK off; workspace pilot ALL PASS, joint 5949306f3c01, differing from the battery's joint in the wage slope alone; the forward walls alone, run stamp 2026-11-22 20:52:16, setup cache missed, 64 min; launch calibration STALE, a screen-grade read; `evidence/a3/rv/RVW1_pf_gates.txt`): **W3e true** (price host 0.99758 and 0.99864, WARN; employment host 0.96501 and 0.98932) [stated: row WK is what fails W3e]; **W2 FALSE** on the price expectation state alone, late over peak 0.0190 against the wall 0.01 (peak 3.1e-5, late 5.9e-7; record 3.6e-5 and 3.4e-7, 0.0095; with row WK 1.1e-4 and 3.1e-7, 0.0027; the four committed records before it 0.0070 to 0.0086). The monetary shock's consumption deviation at Q190 is 4.6e-3 % (record 4.2e-4 %, with row WK 6.0e-3 %).
- 21:58 to 22:02, `tools/a3/rv_w2_r0_diag.sh` (R0, the dev workspace, `shock_dump_probe.m`, variants written by `rv_variant_joint.py`; `evidence/a3/rv/rv_w2_r0_diag.out`): consumption at Q190 after +100 bp, in % -- no row -0.0025, three rows -0.0062, three less RK -0.0052, three less NR -0.0062, three less PHT -0.0035, four rows -0.0060. No single row owns the R0 tail; row PHT moves it most. The R0 paths carry a slow oscillation (price level +0.08 at Q100, -0.03 at Q190 in every variant).
- 22:06 to 23:15, `tools/a3/rv_w2_diag.sh` variant RVW2 (rows RK and NR alone; rows WK and PHT off; workspace pilot ALL PASS, joint 292bd2c4fdef; the forward walls alone, run stamp 2026-11-22 22:13:10, launch calibration STALE, screen-grade; `evidence/a3/rv/RVW2_pf_gates.txt`): W1 true, W3e true (price host 0.99795 and 0.99879, consumption host 0.99777, both WARN), **W2 FALSE** again on the price expectation state alone, late over peak 0.0131 (peak 3.4e-5, late 4.5e-7). So on screen-grade reads no tested composition of batch RV passes both walls: with row WK W3e fails on two new hosts, without it W2 fails on the state with the smallest peak of the six (0.003 %), which stood at 0.0095 against the wall 0.01 on the record. [inferred] Row WK passes W2 because the price expectation then moves with the monetary shock (peak 1.1e-4) on the same late deviation (3e-7). The live tree is unchanged since the battery: all four rows, converged and calibrated on RVL1, NOT landed (no disclosure line, no register entry, no landing tail, no re-freeze). The choice between the walls is the principal's; put to them at 22:06.
- 23:18, `tools/a3/rv3_ws_battery.sh` started in the dev workspace (the live tree is not written and keeps the four rows): rows RK, PHT and NR at battery grade -- workspace pilot (`AUSPAC_WK=ported`), the launch recalibration (`run_unconditional.sh 200`, Check RC), the forward walls alone on the fresh calibration. It says whether W2's screen-grade miss on the price expectation state survives the recalibration. Output `evidence/a3/rv/rv3_ws_battery.out`. A read: no record, pin or marker moves.
- 2026-11-23 01:15, `rv3_ws_battery.sh` done (`evidence/a3/rv/rv3_ws_battery.out`, `RV3W_pf_gates.txt`, run stamp 2026-11-23 00:28:50; workspace pilot ALL PASS, joint 5949306f3c01; Check RC PASS on a fresh calibration, no STALE line in the wall log): rows RK, PHT and NR at battery grade -- W1 true, W3e true (price host 0.99757 and 0.99864, WARN, the only host over R109's bar), **W2 FALSE** on the price expectation state alone, late over peak 0.01899 (the stale-calibration read 0.0190: the calibration does not move it). The screen-grade reads stand. The landing stays HELD for the principal; the live tree is unchanged since light battery RVL1 (four rows, not landed).
- 2026-11-23 06:20, the principal on the three options: "1. Keep the wage slope and spend more time investigating ita cause" (ruling **R468**: batch RV lands with all four rows on RVL1; forward wall W3e is accepted OPEN on the price and employment hosts; its cause is to be investigated). `tools/a3/rv_paperwork1.py` applied: disclosure line 91, notes on lines 78 and 90, the allow row's count, the README parity quote 59.66 % (`check_auspac_irf.py`). The landing tail started (`tools/co_landing_tail.sh`, log `evidence/t3_close/landing_tail.log`).
- 2026-11-23 14:51, BATCH RV LANDED PROVISIONAL on the light record RVL1 (joint 9d23c01c7b5d; register §1.-1203, rulings R467 and R468, disclosure line 91). The landing tail ended 07:44: eight EXAMPLE reports carry 91 lines; Check SEC and Check IOA PASS. Three checks failed on it and were dealt with, none a model defect: (i) Check CA, the GUARD's valuation leg was still on the exchange-rate gap alone; `auspac/aux/check_ca_account.py` now reads the leg off the compiled equation (row NR) and passes at 2.8e-14 / 3.4e-14, with a new control S6e (the old formula fails at 9.2e-01). (ii) Check V, the wages report printed the carried slope under the shipped parameter's name; the report labels in `auspac/blocks/wages.m` corrected and the pilot re-run (`evidence/a3/rv/RVL1b_pilot.log`, PILOT GATE ALL PASS, joint byte-identical). (iii) Check DN, seven pointers on lines 3, 11 and 12 re-quoted from the RVL1 class table (`tools/a3/rv_paperwork3.py`). The pilot re-run is on the re-calibrated launch, so the parity-1 business-investment share reads 59.70 %, not the light battery pilot's 59.66 [superseded 2026-11-23, the re-run]; line 91, the README and the register corrected. `tools/a3/rv_paperwork2.py` applied (register entry and header; Check RH PASS). Check W re-frozen citing §1.-1203 (W3e true -> false by R468; two comparator sign tokens false -> true in the cutover package). Rulings index 459; limitations, description, appendices, regime table and paper response tables regenerated. Guard sweep 43 PASS / 1 / 1 allowed with Check U on the 59.66 quote, then Check U PASS after the correction; Check G on a temporary index: added prose agrees. ⚠ The machine slept through parts of the unprotected python steps (the sweep took hours of wall time); MATLAB runs were under caffeinate. Owed: a last sweep, the Tier D null control, the glance (v45). The investigation R468 asks for started: `tools/a3/rv_inv_r0.sh` (R0 paths after the permanent commodity rise under parameter overrides), outputs `evidence/a3/rv/inv_r0_*.txt`.
- 2026-11-23 19:14, THE INVESTIGATION OF R468, reads so far (no model change; evidence `evidence/a3/rv/inv_r0_*.txt`, `inv_r0_chain.out`, `RVINV1_dev.out`, `RVINV2_dev.out`, `RVINV2_paths.txt`; tools `tools/a3/rv_inv_r0.sh`, `rv_inv_r0_ws.sh`, `rv_inv_pibar_patch.py`, `rv_inv_walls.sh`; parameter overrides after the compile, launch calibration not re-run). The principal asked during it: why the wage equation reads the target, a comparison with FR-BDF and ECB, and "Great, test those" on three ways to give wages more price feedback. **R0, permanent +10 % commodity rise, at Q400** (unemployment gap pp / inflation against target %/q): live -0.0641 / +0.0150, converged from Q200, the wage level +6.1 % and rising in a straight line; carried slope -0.0556 / +0.0041; user-cost Fisher term off -0.0649 / +0.0152 (not the channel); rule's long-run inflation response 1.5 -0.0629 / +0.0147; unemployment response doubled -0.0606 / +0.0142 (the rule does not close the gap in R0); equilibrium exchange-rate elasticity 0.30 -0.0412 / +0.0096, 0.40 -0.0154 / +0.0036, **0.46 -0.0003 / +0.0001 (closed)**. Wage equation: indexation 0.25 (anchor 0.61) -0.0665 / +0.0181; indexation 0.50 (anchor 0.36) -0.0789 / +0.0340; indexation 0.86 with no anchor EXPLODES (-1.65 / +2.55 at Q400); anchor on the perceived target AU_PIBAR -0.0700 / +0.0226; wage-level correction 0.055 -0.1306 / +0.1007 and 0.125 -0.2463 / +0.2558, both still widening (the price stands above its cost target while the demand gap is open, AU_RW_L -0.8 to -1.25 %, and the term keeps reading it). With the elasticity at 0.46: indexation 0.25 and the perceived-target anchor both close (-0.0004 / +0.0001; -0.0005 / +0.0002); the wage-level correction 0.125 does NOT (-0.040 / +0.055 at Q400 and widening; AU_RW_L stands at -0.2 % with the gap closed). **Dev loop, R0 + MCE** (RVINV2; variant 1 the null control on the landed model: 0 of 403 cells differ): elasticity 0.46 leaves the policy-rate, exchange-rate and public-spending cells within 0.02 of the record and changes the commodity arm: real appreciation 5.4 to 5.5 % at Q2 (2.5 to 2.8), unemployment +0.23 pp at Q8 in R0 and +0.30 at Q5 in MCE, CPI year-ended -0.45 / -0.43 pp at Q9, R0 GDP -0.56 % at Q7; the MCE gap is +0.005 pp at Q80 (-0.141 and widening on the record). Indexation 0.25 alone: MCE CPI trough per +100 bp -0.225 (-0.209), the MCE commodity gap -0.144 at Q80. The wage-level correction 0.125: the forward solve FAILS ("Failed to solve perfect foresight model"), alone and with the others. From RVINV1: with the carried slope the MCE gap peaks at -0.131 at Q67 and turns; with the rule's response 1.5 MCE consumption peaks at Q36 instead of the window's end. Reference equations read today from the PDFs in `references/` (FR-BDF 2019 eq. 52 and Table 4.5.3, eq. 54; FR-BDF 2026 eq. 24, Table 3.4.3, eq. 26; ECB-BASE eq. 45 / B.62, Table D.14, eq. 71 / B.57; ECB-MC eq. 47 and the Appendix E listing). The forward walls on the elasticity 0.46 with indexation 0.25 started (`RVIW1`).
- 2026-11-23 19:56, the forward walls ALONE on the investigation variant (`tools/a3/rv_inv_walls.sh RVIW1`, dev workspace, the equilibrium exchange-rate elasticity 0.46 with CPI indexation 0.25 and the anchor weight 0.61 as parameter overrides on the live joint; no pilot, no re-calibration: screen grade; run stamp 2026-11-23 19:14:13, `evidence/a3/rv/RVIW1_pf_gates.txt`): **W1 true, W2 true, W3e true.** W2 late over peak at most 0.0039 (employment), the price state 0.0029 (wall 0.01). W3e: the price host 0.99658 / 0.99006 (0.99871 / 0.99961 on RVL1) with its envelope 1.5e-05 (3.2e-04); the employment host 0.96456 / 0.99889 (1.00000 on RVL1), a WARN 0.0001 under the failing threshold 0.999 of R462 and not to be read as closed; five hosts are WARN (consumption 0.99564, non-mining investment 0.99617, dwellings 0.99304, employment, price), mining investment passes. A read: nothing landed, the live model is unchanged.
- 2026-11-23 20:12, the principal on the recommendation ("What do you recommend. Think about overall dynamics, econ coherency and empricql fit"; then, to "Shall I build and test it?", **"yes"**): BUILD AND TEST, not land, a candidate ROW AB: the equilibrium real exchange rate follows PRIVATE absorption as it builds (row GA's term widened), the direct commodity elasticity kept at its ported value; then CPI indexation in the wage law at FR-BDF's 0.25. Test patch `tools/a3/rv_abs_patch.py` (dev workspace only: the absorption law of the joint gains au_pa_w x lagged private final demand over potential output; the workspace baseline's reference X_AU_GAREF carries the same part, so the state stays zero on the no-shock path; au_pa_w = 0 is the null control). Bars said to the principal before any run: the long-run gap after commodity, world-demand and public-spending shocks; no early contraction after a commodity rise; the policy-rate and exchange-rate cells within about 0.02 of the record; then the forward walls, then one light battery. First R0 reads queued behind the glance run (`evidence/a3/rv/inv_ab_chain.out`).
- 2026-11-23 20:50, the At a Glance page refreshed on the landed model (`run_glance_r0.sh`: GLANCE R0 DONE, 0 failed rows; 17 figures, 215 panels, model 9d23c01c7b5d) and republished as version 45. The final guard sweep at 19:57: 44 PASS / 0 / 1 allowed. The landing of batch RV is complete; nothing is committed.
- 2026-11-23 21:30, ROW AB candidate, the first reads (dev workspace, R0, T 400; `evidence/a3/rv/inv_ab_chain.out`, `inv_ab2_chain.out`, `inv_ab3_chain.out`). **First form, private absorption (`rv_abs_patch.py`): FAILS its bars.** Null control (weight 0) against the live run 1.1e-03 (the wage level at Q400; the gaps to four decimals). Weight 1 (as public consumption): the commodity gap at Q400 -0.042 pp (-0.064 live), a third closed; weight 2: -0.018; it would need about 2.8. After +100 bp the equilibrium rate moves +0.34 % at Q20 (weight 1) and +0.67 % (weight 2), R0 GDP at Q20 -0.155 and -0.110 against -0.203; with the state's speed 0.98, +0.115 % and -0.187 at weight 1. Dropped, as said before the run. **Second form, a slower part on the commodity trend inside row GA's state (`rv_ab2_patch.py`):** closes the gap at every speed tried (+0.003 pp at Q400); the half-life of about 7 years (0.975) leaves the gap within 0.004 of zero from Q20, with unemployment +0.079 pp at Q8 (+0.067 live). **Third form, its own states (`rv_ab3_patch.py`; mining reads the part):** ⚠ a trap paid: the first drafts named the speed au_pc_rho, an EXISTING parameter (the consumption deflator's persistence), so the "null control" moved the no-shock path; six runs went on wrong guesses before a bisection (`rv_ab_bisect.py`: two inert parameters with those names move the base inflation gap -0.05 %/q at Q1, an inert variable does not). With the names fixed (au_pcib_theta, au_pcib_rho, asserted absent): null control against the live run 3.0e-04; the policy-rate and public-spending arms IDENTICAL to the null (0.0e+00 on five variables); at 0.246 the gap is -0.006 pp at Q400, at **0.273 it closes** (within 0.001 from Q28 to Q400; inflation against target 0.0000; unemployment +0.084 pp at Q8, +0.062 at Q12, +0.003 at Q20; GDP -0.22 % at Q8 against -0.16 live, +0.52 % in the long run against +0.71; the wage level flat). Net foreign assets settle at -12.5 % of quarterly GDP (+1.8 at Q200 on the live model): a long-run row to read at a battery. `shock_dump_probe.m` gained SD_ALGO0, SD_ALGS and SD_BASE (the two level paths). The dev loop in both regimes started (`RVAB1`: the patch at 0.273, alone and with CPI indexation 0.25).
- 2026-11-23 22:46, ROW AB candidate, third form at 0.273 with a half-life of about 7 years (`rv_ab3_patch.py`). **Dev loop, R0 + MCE (RVAB1, `RVAB1_dev.out`, `RVAB1_paths.txt`):** the patch alone moves ONLY the commodity arm (27 cells; every other shock's cells are the record's in both regimes); MCE solves. MCE after the permanent commodity rise: unemployment gap +0.048 pp at Q4 (+0.056 live), -0.032 at Q20, -0.035 at Q40, -0.010 at Q80 (-0.141 and widening live); GDP -0.017 % at Q4 and -0.033 at Q8 (-0.040, -0.054 live), +0.478 at Q80; CPI year-ended -0.008 pp at Q80 (+0.132); the policy rate +0.02 pp at Q80 (+0.32); consumption +0.97 % at Q80 (+0.63). With CPI indexation 0.25 as well: 15 sign, 31 move of 403; consumption after an appreciation -0.248 % in MCE (-0.217) and -0.132 in R0 (-0.118). **Forward walls ALONE, the patch at 0.273 with indexation 0.25 (`RVIW2`, run stamp 2026-11-23 21:54:32, screen grade): W1 true, W2 true (at most 0.0038), W3e FALSE on the price host alone**, rho1 1.00000 (the envelopes of the middle and the first late window both 1.78e-05, eighteen times smaller than RVL1's 3.2e-04), rho2 0.99289; the employment, consumption, dwelling and mining hosts PASS, non-mining investment is WARN 0.99706. The wall's factor table: the wage-growth deviation is +4.5e-05 at Q50, -1.1e-06 at Q100 and -1.1e-05 at Q190, negative and growing: [inferred] 0.273 closes the R0 gap but OVER-closes in MCE (the plain elasticity 0.46 left the MCE gap at +0.005 pp at Q80, and its walls passed, RVIW1). A second wall run at 0.246 started (`RVIW3`).


**2026-11-23 23:59. Row AB candidate, wall run `RVIW3` (the slower part at 0.246, long-run total 0.46, with indexation 0.25; run stamp 2026-11-23 22:46:44, screen grade): W1 true, W2 true (at most 0.0038), W3e FALSE on the price host alone**, rho1 0.99108, rho2 1.00000 (envelopes 3.76e-05, 2.40e-05, 2.40e-05); consumption WARN 0.99332, non-mining investment WARN 0.99733, the others PASS. The factor table: the price target's growth deviation is +3.2e-05, +3.5e-05, +2.6e-05 at Q50/Q100/Q190 (a slow hump), wage growth +7.3e-05, +3.4e-05, +2.8e-05, the unemployment gap -0.034, -0.015, -0.010 pp (UNDER-closed and still closing at Q190; RVIW2 at 0.273: -0.026, -0.003, +0.004, over-closed). So the two runs bracket the forward regime's zero (about 0.265 by a straight line, [inferred]), and BOTH fail the ratio test on a residual of 2e-05 a quarter (0.01 % a year), where the plain elasticity 0.46 (RVIW1) passed at 0.99658. [inferred] the seven-year slow part is itself still arriving in the wall's late windows (8 % of it after Q100) and meets the model's slow stock mode there; not tested in the forward regime. R0 reads of a FASTER slow part at 0.273 with indexation 0.25 (`inv_r0_E1_r944.txt`, half-life 3 years; `inv_r0_E2_r917.txt`, 2 years; grid Q2,4,8,12,20,40,80,120,200,400): the gap closes in both (-0.0001 pp at Q400); the unemployment gap peaks +0.103 pp at Q8 (3 years) and +0.119 (2 years) against +0.084 with 7 years and +0.23 with the plain elasticity; the output gap at Q8 -0.31 % and -0.35 %. No further wall run started: the Mac is on battery (34 % at 23:58). Nothing under `auspac/` was edited.

**2026-11-24 07:18. Row AB candidate at a THREE-year half-life (au_pcib_theta 0.273, au_pcib_rho 0.944, indexation 0.25, anchor 0.61; the principal's "run").** **Forward walls ALONE (`RVIW4`, workspace joint fe656eea2cf2, run stamp 2026-11-24 06:10:43, screen grade): W1 true, W2 true (at most 0.0038), W3e TRUE**; hosts: price WARN rho1 0.99363 (rho2 0.98884; envelopes 2.6e-05, 1.9e-05, 1.1e-05), employment WARN rho2 0.99897 (envelope 1.5e-06; under the FAIL line 0.999 by 0.00003), mining investment WARN 0.99348, non-mining WARN 0.99298, consumption and dwellings PASS. Factor table: wage growth -3.8e-05, -2.5e-05, -1.2e-05 (decaying); the unemployment gap +0.0046, +0.0072, +0.0046 pp at Q50/Q100/Q190 (NOT decaying: a small standing positive gap in MCE, the R0 calibration over-closes there). **Dev loop `RVAB2` (R0 T=200 + MCE T=100, not scoreable; `RVAB2_dev.out`, `RVAB2_paths.txt`):** 17 sign, 32 move, 31 peak-quarter of 403 cells. No eps_i cell moves; eps_s: consumption -0.248 % in MCE (record -0.217) and -0.132 in R0 (-0.118), the indexation; the other moved cells are the commodity arm, plus eps_eff_bar's MCE policy rate (-0.085 pp at Q5 to +0.088 at Q21) and small sign flips on cells under 0.02. The commodity arm (+10 % permanent): R0 GDP -0.28 % at Q8 (record -0.16), back to zero near Q26, +0.51 at Q80; MCE GDP -0.06 at Q6, +0.50 at Q80; unemployment gap peak +0.109 pp at Q9 in R0 and +0.086 at Q6 in MCE (record: -0.067 and -0.141 at the end, widening); CPI year-ended +0.14 at Q1 then -0.25 at Q11 in R0 and -0.19 at Q10 in MCE; the real exchange rate -2.26 % at Q1, -3.86 at Q20, -4.41 at Q80 (R0); consumption +0.98 % (R0) and +1.05 (MCE) at Q80 against the record's +0.63 in MCE. Nothing under `auspac/` was edited; a landing is the principal's.

**2026-11-24 07:49. RULING R469 (the principal: "i dont care as long as the cons rise isnt above 2%").** `auspac/aux/check_three_regime.py`: `IMPLAUS_ABS`, an absolute bar 2.0 for `eps_tot_perm/consumption_pct` in place of 3x the one-edged band (0.72); self-test 27 of 27; on RVL1 D2' now PASS, 0 instances, NO KILL with D0 OPEN. Register §1.-1204 written (R469, the R468 investigation, the row AB tests) and the header; rulings index 460 (⚠ `make_rulings_index.py --help` WRITES the index and the pin: it has no help mode); Check RIDX PASS, Check G clean on the added lines, guard sweep 44 PASS / 0 / 1 allowed. Not committed.

**2026-11-24 08:08. The principal, before landing row AB: "take a step back and think very hard about the exchange rate equation and how it is closing the model".** Read of the joint model and four R0 dumps (`inv_r0_F0_null.txt`, `F1_ab`, `F2_lab`, `F3_nmk`; the candidate at 0.273 / 0.944 without indexation): written up in `ROW_AB_EXCHANGE_RATE_REVIEW_2026-11-24.md`. Main reads: the equilibrium rate is the model's ONLY long-run clearing device for non-mining demand (real rate modelled directly, nominal a residual; foreign assets stationary by dilution; wage law anchored); every permanent arm of the standing long-run report closes the unemployment gap inside 0.008 pp except the commodity arm (-0.043 on HHF2, REPORT, no bar; -0.064 on RVL1); under the candidate the long-run labour move is mining +0.80 %, non-market +0.49 %, market non-mining -0.26 %, total 0; total real-rate elasticity 0.42 against 0.24 live, 0.404 on the model's own series (programme RX's `beer_t0.txt`) and 0.198 / 0.195 on BIS from 1964; the candidate's exchange-rate cell (-4.41 R0) sits 0.09 inside the scoreboard's implausible line 4.5. Nothing under `auspac/` edited.

**2026-11-24 08:46. The principal: compare our real TWI equation with RDP 2000-05 and RDP 2005-11.** Both papers read from their text (downloaded to the scratchpad, not stored in the repository). Section 5 added to `ROW_AB_EXCHANGE_RATE_REVIEW_2026-11-24.md`: long-run terms-of-trade elasticity 0.977 / 0.629, correction speed 0.484 / 0.324 a quarter, impact 1.29 on the terms-of-trade change / 0.607 on the commodity-price change (both overshoot), rate differential 1.2 / 1.8, no foreign-liability and no demand term.

**2026-11-24 08:48. The principal: add the 2018 Bulletin article ("A Forward-looking Model of the Australian Dollar") to the comparison.** Table B1 read from the article's page; section 5b added to the review note: speed 0.21 / 0.34 (1986-2018 baseline / forward) and 0.22 / 0.60 (2003-2018); terms-of-trade elasticity 0.60 / 0.90 and 0.46 / 0.68; impact on the forecast's change 0.45 / 0.35.

**2026-11-24 09:12. THE SOLVED LONG-RUN LEVEL, a prototype (the principal: "prototype it"; R0, dev workspace; `tools/a3/rv_slv_patch.py`, `solved_level_probe.m`, `rv_slv.sh`; evidence `evidence/a3/rv/slv_S1.txt`, run stamp 2026-11-24 09:10:15).** The equilibrium real exchange rate carries a generic shift with a three-year half-life whose long-run size is solved by the secant rule so that the unemployment gap's deviation, mean of Q361-Q400, is zero. Two passes each. (1) permanent +10 % commodity rise: +2.73 % of appreciation, the hand-calibrated loading 0.273 of row AB reproduced (gap -0.0641 to +0.00001 pp). (2) world demand +1 % permanently: the existing leg leaves +0.0046 pp; the trim is -0.20 %. (3) the consumption target +1 % permanently (`res_AU_HH_OCOR`, no leg covers it): the gap stands at -0.060 pp with the policy rate +0.035 pp a quarter and inflation +0.014 % a quarter for ever; solved by +2.69 % of appreciation (consumption +0.93 %, GDP +0.07 %, non-resource exports -0.87 %, imports +1.15 %, foreign assets -21 points). (4) the public consumption target +1 % permanently (`res_AU_G_O`; row GA reads spending ABOVE target and does not see it): -0.016 pp, solved by +0.73 %. Nothing under `auspac/` edited; the forward regimes not prototyped (each pass is a perfect-foresight solve).

**2026-11-24 09:28. The principal: does row AB work without the other legs? (`evidence/a3/rv/slv_S2.txt`; the solved-level probe now takes parameter variants, SL_SETS.)** R0, the long-run shift that closes the unemployment gap, with each extra leg off: commodity +10 %: as built 2.73 %, public absorption off 2.73, world-demand leg off 2.73, inflation differential off 2.73, foreign-asset leg off 2.11, all four off 2.11. World demand +1 %: as built -0.20 %, foreign-asset leg off -0.14, world-demand leg off +0.48, all off +0.53. After the commodity rise the world-demand and public-absorption states do not move (0.0000 / -0.0002). With all four legs off and the shift solved, the path is close to the built one (unemployment +0.097 pp at Q8 against +0.104, GDP +0.51 % at Q400 against +0.52), with the exchange-rate gap back to zero in place of +0.63 %.

**2026-11-24 09:36. The principal: "test removing those three additional legs" (public absorption, inflation differential, foreign-asset leg).** R0 solved-level reads (`evidence/a3/rv/slv_S3.txt`), the unemployment gap at Q361-400 without the solve and the shift that closes it, as built / three legs off: commodity +10 % -0.064 pp, 2.73 % / -0.067, 2.11 %; world demand +1 % +0.005, -0.20 % / +0.004, -0.14 %; government consumption +1 % of GDP sustained (`perm:res_AU_G` = 0.05 x 0.0437, log G +4.3 %) -0.033, 1.61 % / -0.079, 2.74 % (policy rate +0.046 pp a quarter for ever without row GA, +0.019 with it; consumption -1.8 / -1.9 %, households pay the stabiliser); consumption target +1 % -0.060, 2.69 % / -0.050, 1.65 %. Dev loops started: `RVAB3` (row AB 0.273, legs as built, no indexation) and `RVAB4` (row AB 0.211, the three legs off).

**2026-11-24 09:58. Dev loops on the three legs (R0 T=200 + MCE T=100, not scoreable).** `RVAB3` (row AB 0.273, half-life 3 years, legs as built, NO indexation; joint 9389258eaa60): 12 sign, 25 move of 403. `RVAB4` (row AB 0.211, public absorption, inflation differential and foreign-asset leg OFF; joint d4109a3b08df): 22 sign, 85 move. The policy-rate and exchange-rate shocks barely move in RVAB4 (one exports cell each). The temporary government-spending arm moves most: real appreciation -0.33 % (R0) / -0.40 % (MCE) against -1.09 / -1.05 on the record; exports -0.06 / -0.07 % against -0.22 (class band -0.83..-0.28, further short); year-ended CPI +0.52 / +0.51 against +0.47 / +0.44 (band top 0.445, further past); MCE policy rate +0.33 against +0.29 (band 0.22..0.28). New sign cells (not in RVAB3): R0 eps_wdr GDP lead lobe (+0.038 at Q4; record -0.040 at Q75; band AGREE+ 0.105..0.21), eps_g business investment (SPLIT band), and unbanded cells (R0 RER after consumption, inflation-target and term-premium shocks; MCE CPI after efficiency). Dev LR probe: R0 non-mining capital after the population and efficiency rises FAIL in both (0.92), as on the record's own report (0.91 / 0.93). Foreign assets settle without the leg (commodity arm -12.7 at Q400).

**2026-11-24 10:13. Dev loop `RVAB5` (the principal's "yes": row AB 0.211, half-life 3 years, the foreign-asset leg and the inflation differential OFF, public absorption KEPT, no indexation; joint 7bf62cbfcd40; not scoreable): 18 sign, 63 move of 403.** Twelve sign cells are row AB's own (the commodity arm, as in RVAB3). Six others, all small or unbanded: R0 RER after a consumption shock (+0.11 at Q30 to -0.21 at Q12) and after an inflation-target shock (+0.23 at Q50 to -0.10 at Q23); exports after a term-premium shock (+-0.04, both regimes); MCE government consumption after a consumption shock (+-0.006); R0 GDP after world demand now leads positive (+0.038 at Q4, the band's sign). The efficiency and cost-push exchange-rate signs that R275 kept the inflation differential for HOLD (efficiency +0.68 R0 / +0.59 MCE; cost push unchanged). Policy-rate shock: one exports cell. Government spending crowds out a little more through trade (exports -0.26 against -0.22, toward the band). Commodity arm: R0 GDP -0.25 % at Q8, RER -4.20 % at Q80 (R0) and -4.21 (MCE, margin 0.29 to the implausible line 4.5), unemployment gap +0.096 pp at Q8 and +0.0006 at Q80 (R0), MCE -0.003 at Q80. Dev LR: only the two record FAIL rows (non-mining capital, 0.92). ⚠ the commodity arm's year-ended CPI cell (band AGREE+ 0.01..0.10) now has its extremum negative (-0.22 R0 at Q12) with the lead lobe still +0.14 at Q1-Q2: whether D3 reads the lead lobe there is to be checked before a battery.

**2026-11-24 10:36. RULING R470 (the principal: "land"): rows AB (the slower commodity part of the equilibrium real exchange rate, au_pcib_theta 0.211, au_pcib_rho 0.944) and AB2 (the foreign-asset leg and the inflation-differential leg of the gap law to zero).** `tools/a3/apply_AB.py` edits `auspac/model/apply_review_rows.m` (row AB after row GA, zero histories for the two states), `auspac/blocks/financial.m` (au_s_pi, ri_j_alpha_s_nfa) and `auspac/aux/unit_bridges_pin.txt` (the au_s_pi row's factor 0). **Workspace test (`ab_ws_test.sh`, `evidence/a3/rv/ab_ws_test.out`): pilot PILOT GATE ALL PASS; joint d6723eef6c6a, 17 non-weight lines changed (the two states, two parameters, au_s_mom re-estimated 0.209324, au_s_nfa 0, au_s_pi 0); R0 long-run rows on eighteen arms: not passing 46 (RVL1) -> 42**, new FAIL rows eps_g AU_IB -0.0109 (tol 0.01) and eps_g AU_NFA_GDP -0.081 MOVING (tol 0.05); healed among others eps_c NFA, eps_pQ_nm business capital, eps_ustar_B business capital. ⚠ Ruling R208 (2026-09) measured a zero foreign-asset loading failing D0; on this model the eighteen-arm R0 read does not reproduce that (one new NFA row, after a temporary government-spending shock). Live landing chain `ab_landing_chain.sh` started (light battery ABL1, forward walls, R0 long-run reads).- 2026-11-24 10:36 to 12:27, ROWS AB AND AB2 LIVE LANDING CHAIN (`tools/a3/ab_landing_chain.sh`, `evidence/a3/rv/ab_landing_chain.out`; R470). `apply_AB.py` on the live tree; LIGHT ABL1 (`auspac/ledger/ABL1.done`): `LIGHT VERDICT: CONVERGES in R0, MCE and HY`, joint d6723eef6c6a (the workspace test's hash), pilot PASS, Check RC PASS (fresh calibration), D1 PASS, D2' PASS, D3 PASS (21 standing, 5 regained; the commodity CPI cell's lead lobe +0.14 at Q1 keeps the class sign, R58b), class diff 29 sign / 59 move / 0 lost / 0 gained of 624 (the RVAB5 signs). Forward walls alone (run stamp 2026-11-24 12:09:04): W1, W2, W3e TRUE; W3e WARN (R462) on AU_HH_COR 0.99495, AU_IB_NM 0.99369, AU_PQ_NM 0.99672. R0 LR, eighteen arms: Q200 46 -> 42 not passing, two new FAIL rows after eps_g (AU_IB -0.0109, AU_NFA_GDP -0.081 MOVING), both PASS at Q400; Q400 five fail, the same five. ⚠ Permanent commodity rise at Q400: AU_NFA_GDP -12.17 % of GDP (+2.00 on RVL1), converged; trade-balance gap +0.45 (+0.62), income outflow +0.55 (+0.60); [inferred] current-account flow about -0.30 % of GDP a quarter at dilution 0.025. Disclosed, not ruled. `tools/a3/ab_paperwork1.py` applied: disclosure line 92, notes on lines 4, 7, 14, 32, 51 and 91, the allow row's count (92), the README parity quote 59.41 % (Check U live). Check G PASS (temporary index). The landing tail started (`tools/co_landing_tail.sh`).
- 2026-11-24 14:06, the landing tail and paperwork for rows AB and AB2 (light record ABL1, joint d6723eef6c6a; register §1.-1205, ruling R470, disclosure line 92). The tail ended 14:03: eight EXAMPLE reports carry 92 lines; Checks SEC, IOA and CA PASS; Check SCN's findings were the S2 citation of §1.-1205 (not yet written) and the allowed S8. Guard failures dealt with, none a model defect: Check X S4 (au_s_pi and au_s_nfa pinned EXPECTED in `auspac/aux/auspac_structure_pin.txt`, 42 adjudicated); Check RH (`tools/a3/ab_paperwork2.py`: register entry and header); Check W (drift `evidence/check_W_drift_before_refreeze_ABL1.txt`, tokens `evidence/check_W_tokens_ABL1.txt`: seven reports identical; W3e false -> true; the monetary report's strict FX diagnostic false -> true, the Q1 exchange-rate response now exactly 0; tot-parking T2 false -> true; one cutover-package comparator sign true -> false, dwelling investment after the permanent commodity rise +0.14 % at Q27 against the archived reference's -0.48 % at Q8; re-frozen citing §1.-1205); rulings index 461; limitations, description, regime table, paper response tables (14 + 10 rows) and the dd appendices (460 equations, 460 variables, 858 parameters) regenerated. Final guard sweep 44 PASS / 0 / 1 allowed (`evidence/a3/rv/ABL1_final_sweep.txt`); Check G on a temporary index: added prose agrees. Glance v46 published (R0 lines refreshed, 0 failed rows; `evidence/a3/rv/ABL1_glance_r0.log`). Not committed.
