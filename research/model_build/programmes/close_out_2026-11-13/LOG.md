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
