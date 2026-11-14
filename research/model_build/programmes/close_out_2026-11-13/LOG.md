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
