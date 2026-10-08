<!-- model-sha1: 3ccc44b8f67598b087c466f3abcf4408c64c9b5b | repo-head: 16c0272 | flags:  | written 2026-10-07 BEFORE apply_DB1_4.py ran anywhere | R190 (§1.-738) | STANDING_CLAUSES sha 1b94706e7502 -->
# Pre-registration: DB1.4 — remedy (i) for the confirmed PAC double count: the gap components of the four confirmed hosts become `kind dl`

## §0 The object
`WORKFLOW_DEPLOYMENT_BLOCKERS.md` §3 DB1.4, remedy (i). At §1.-738 the decomposition confirmed (R190) that in consumption, employment,
business investment and prices the expectation term minted for each stationary gap component (`kind ll`: a forecast of the component's
future LEVELS, BDT A.84) carries the SAME sign as the EC term's pull through that component. The reference's own mining satellite
fixed the same mechanism with `dl` (`archive/aux/aux_business_inv_m.mod:238-245`); the mining host of the dd model is `dl` today and
its control reads S < 0 on a transitory arm. **This row declares the seven `kind ll` components of the four confirmed hosts `kind dl`**
(consumption: AU_I_GAP, AU_PI_GAP, AU_YH_RATIO, AU_TAU_PAYG_GAP; employment: AU_N_HAT; business investment: AU_IB_NM_HAT; prices:
AU_PQ_HAT). Each is a level member of its block's `var_model` (the README's condition for `dl`). Dwellings (not confirmed) and mining
(already `dl`) are untouched. The EC stays on the FULL target (§1.-74 is not reopened); no parameter value moves; the h-vector
literals are re-minted by the pilot (the mint machinery's output, WALL 5/5b). Remedy (ii) (EC on `pac_target_nonstationary`) is built
only if (i) fails a named STOP.

## Build
`apply_DB1_4.py [--root <auspac dir>] [--dry]`: seven anchors (`component X; auxname Y; kind ll;`) each asserted exactly once; a sentinel
`ROW DB1.4` refuses a second run. First in a scratch clone (`tools/db1_4_clone.sh`: rsync clone, apply on the clone, the pilot in the
clone, then `tools/db1_4_t0.m`); on the live tree only after the Tier-0 STOPs below pass.

## What this row touches (the files the battery key hashes)
`auspac/blocks/{consumption,employment,business_inv,prices}.mod`; through the pilot, `auspac/model/consumption_joint.mod` (the seven
components' `h_pac_*` literals and pe equations) and its `_mce`/`_hyb` variants; the model object; every report. `battery_key.py --diff
DB0L3` names them after the live apply.

## Reachable shocks (§0 0.4): EVERY arm
The four hosts are consumption, employment, business investment and prices; every shock in the model reaches at least one of them, so
the 16 LR arms, all 12 class-table arms × 3 regimes, the four LR walls' arms in the mini, and every comparator family are reachable.
Nothing is local.

## Per-row STOPs (a failed NAMED STOP reverts the row; clauses by reference to STANDING_CLAUSES.md sha 1b94706e7502)
1. **STOP P1:** `PILOT: ABORTED`, or PILOT GATE not ALL PASS, in the clone or on the live tree.
2. **STOP C-Q1 (Tier 0, in the clone, BEFORE recalibration; §0 0.5. ⚠ The prereg first cited "R147's specification-row reading"; R147 is WITHDRAWN at §1.-694, whose surviving rule reads C-Q1 before recalibration for EVERY row — verifier read (a), finding 3. Citation corrected, substance unchanged.)** the no-shock R0 projection's
   100·Δlog AU_YER at Q1 moves by more than 0.005 % against the record, or consumption's level at Q20 or Q200 by more than 0.05 %.
   Printed by `db1_4_t0.m` beside the whole no-shock path (GDP, consumption, investment, employment, prices, unemployment to Q200).
3. **STOP P2:** Check H FAIL on the live tree after the pilot.
4. **STOP P4:** recalibration (`run_unconditional.sh 200`) then Check RC not PASS.
5. **STOP P6 (mini, `run_mini.sh DB1_4`):** a NEW kill-class LR row under R75/R96/R99, or any arm not SOLVED.
6. **STOP P7:** `pf_phase2` not PASS or the PF gates not ALL WALLS PASS (battery).
7. **The phase battery `run_step_fast.sh DB1L1` (landing tier):** kill clauses D1, D3 and D5 by reference (the scoreboard's KILL line).
   D3: a NEW sign loss on any (cell, regime) with a class consensus is a kill; the 12 standing disagreements are ratcheted, a regained
   one is fine. D2 is a disclosure ratchet (inside counts 19/24/17 today): an inside→outside move is disclosed, never a kill, unless D2′
   (R58) fires. D4 ordering: disclosure.
8. **C-EQ / C-CT:** the scenario tool re-tied to the new class table by the six landing examples (Check SCN) after the battery.
9. **Clause 4:** any control of the row's own instruments failing ⇒ STOP (the T0 script's two models must compile; peaks must be finite).

## What is measured (no expected numbers are stated, §0 0.7)
- Tier 0 in the clone: C-Q1; the four named arms' R0 peaks and Q8 values (GDP, consumption, business investment, VA prices,
  unemployment) record vs clone; the sign of each.
- The mini: LR1–LR4 one arm each, three regimes.
- The battery: the scoreboard; every class-table cell in three regimes; the LR report; the PF walls.
- Landing exhibits: the six landing examples; the comparator sentinel (`run_rerun_sentinel.sh DB1_4` + `sentinel_compare.py`) and a
  full re-run of the eps_i, eps_g and eps_s families.
- After landing: the DB1.1 decomposition re-run on the landed model (S must read ≤ 0 on the four named cells; this is a CONTROL of the
  remedy, printed, and a positive S on the landed model is a clause-4 STOP).

## Class-table cells named in advance (inside→outside = disclosure; a NEW sign loss = D3 kill)
eps_i/consumption_pct (the −0.30..−0.12 band; today −0.654 R0, outside); eps_i/gdp_pct; eps_i/business_investment_pct;
eps_i/unemployment_rate_pp; eps_g/unemployment_rate_pp and gdp_pct; eps_s/business_investment_pct (SPLIT, reported); every
eps_pQ_nm cell; and, through employment, every unemployment cell. The 12 standing D3 disagreements are read for regain or loss.

## What the row may not do
Move consumption into the class band by any means other than the specification change itself. If the remedy lands and consumption
is still outside −0.30..−0.12, that is disclosed, not followed by a parameter move. No value in any block changes.

## Hand acts if it lands (§3 DB1.4)
re-mint/re-freeze WALL 5/5b literals (the pilot); lr and three-regime re-pins; the class table (battery); `make_auspac_regime_table.py`;
DISCLOSURES lines 1 and 11 rewritten with the new numbers and the row cited; the parity record re-frozen; the regime table;
`README.md` §6.2; the six landing examples; the sentinel and the three named comparator families; the DB1.1 decomposition re-run;
register entry (heading says it touches §1.-74 and the transmission half of R155); declaration note; REVIEW.md §3.2b marked.

## If it fails
A STOP reverts the clone (nothing on the live tree) or the live apply (`git checkout` of the four block files, the pilot re-run to the
record blob 3ccc44b8f675), and B1 ends DISCLOSED with the test and the numbers in DISCLOSURES line 11 and the limitations note.
