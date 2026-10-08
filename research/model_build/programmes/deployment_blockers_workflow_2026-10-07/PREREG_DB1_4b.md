<!-- model-sha1: 3ccc44b8f67598b087c466f3abcf4408c64c9b5b | repo-head: 2e55f7e1 | flags:  | written 2026-10-08 BEFORE apply_DB1_4b.py ran anywhere | R195 (§1.-753), R190 (§1.-738), first attempt §1.-739 | STANDING_CLAUSES sha 1b94706e7502 -->
# Pre-registration: DB1.4 (re-scoped under R195) — the seven `kind ll` gap components of the four confirmed hosts become `kind dl`, the employment host's estimated coefficients HELD, C-Q1 REPORTED

## §0 The object and what changed since `PREREG_DB1_4.md`
The specification change is the first attempt's: the seven `kind ll` gap components of consumption (AU_I_GAP, AU_PI_GAP, AU_YH_RATIO,
AU_TAU_PAYG_GAP), employment (AU_N_HAT), business investment (AU_IB_NM_HAT) and prices (AU_PQ_HAT) become `kind dl` (BDT A.74: the
forecast of the component's future CHANGES; the EC on the full target keeps the level pull, §1.-74 not reopened). The mining host is
the precedent (`dl` today, S < 0 on its transitory control). The first attempt (§1.-739) stopped on verifier read (a):
1. **the employment host's conditional NLS re-estimated its two coefficients off the re-minted `pe_n_hat` regressor** (a value moved
   through a specification row);
2. **C-Q1 failed in the clone** (no-shock GDP Q1 −0.047 %, consumption Q20 −0.14 %, both before recalibration; after recalibration
   −0.045 % and −0.18 %);
3. a stale R147 citation (corrected in place).
Ruling R195 (b) (DECISIONS block 2, §1.-753) re-scopes the row on the IR6.2/R184 precedent: a row that re-mints four hosts' expectation
terms moves the launch path on purpose, so **C-Q1 is REPORTED, with the whole no-shock path, and is not a STOP**; the employment
coefficients are **HELD at their record values** (`au_n_pac_L1` 0.7979630648079559, `au_n_dy` 0.2313605526606332; L169A, §1.-588) by an
`HOLD_N` switch in the clone's and then the live `employment.m`, with the native and conditional NLS still printed as comparators; the
business-investment pairing is **left as built** (R195 condition (2c), the principal's answer 2026-10-08) and the partial repair of
that host DISCLOSED. The declaration gains an amendment line that the row moved the launch path and by how much.

## Build
`apply_DB1_4b.py [--root <auspac dir>] [--dry]`: the seven anchors asserted once (sentinel `ROW DB1.4`), plus the `HOLD_N` insert in
`employment.m` (anchors: the `L1_live = pprod('b1_n')` line and the `if abs(tdy) >= 1.96` line, each asserted once; a second run refuses
on `HOLD_N`). First in the scratch clone (`tools/db1_4b_clone.sh`: rsync clone, apply, pilot, Tier-0 reads, the four control dumps and
the S table, recalibration, the post-recalibration T0 re-read, the mini); on the live tree only after read (a) PASS on this prereg and
the clone evidence.

## What this row touches (the battery key)
`auspac/blocks/{consumption,employment,business_inv,prices}.mod`, `auspac/blocks/employment.m`; through the pilot
`auspac/model/consumption_joint.mod` (+ `_mce`, `_hyb`), the model object, every block report, the baseline calibration file after
recalibration. `battery_key.py --diff DB7L1` names them after the live apply. The live joint blob must equal the clone's (printed in the
clone log) or the live apply is not the tested change (STOP).

## Reachable shocks (§0 0.4): EVERY arm
Every shock reaches at least one of the four hosts: all 16 LR arms, all 12 class-table arms × 3 regimes, every comparator family. Nothing is local.

## STOPs (a failed NAMED STOP reverts the row; clauses by reference to STANDING_CLAUSES.md sha 1b94706e7502)
1. **STOP P1:** `PILOT: ABORTED` or PILOT GATE not ALL PASS, in the clone or on the live tree.
2. **STOP HOLD:** the clone's employment block report does not tag both `au_n_pac_L1` and `au_n_dy` HELD at the record values, or the
   compiled values differ from 0.7979630648079559 / 0.2313605526606332 (model_facts after the live pilot). Any OTHER estimated value in
   any block report moving against the record by more than print precision is a STOP (the row is a specification row; `battery_key.py
   --diff` + a diff of the four block reports' ESTIMATED lines is the test).
3. **STOP P2:** Check H FAIL on the live tree after the pilot. **STOP P4:** recalibration then Check RC not PASS.
4. **STOP P6 (mini `run_mini.sh DB1_4b`, clone and live):** a NEW kill-class LR row under R75/R96/R99, or any arm not SOLVED.
5. **The phase battery `run_step_fast.sh DB1L1` (landing tier):** D0 (the LR probe: a NEW kill-class row), D1, D3 and D5 by reference
   (the scoreboard's KILL line). D3: a NEW sign loss on any (cell, regime) with a class consensus is a kill; the 12 standing
   disagreements are ratcheted. D2 is a disclosure ratchet (inside counts 19/24/17 today); D4 ordering a disclosure. **STOP P7:**
   `pf_phase2` not PASS or the PF gates not ALL WALLS PASS.
6. **Clause 4 (controls of the row's own instruments):** the T0 script's two models compile and every peak is finite; the S table's C2
   residual column VALID on every row; the landed model's S on the three named cells (consumption/I_GAP/eps_i, employment/N_HAT/eps_g,
   prices/PQ_HAT/eps_pQ_nm) must read ≤ 0 (a positive S there means the remedy did not act: STOP). Business investment's cell
   (binv/RKB_GAP/eps_i) is REPORTED: under (2c) its `dl` switch acts on the hat, not the live target's RKB gap, so S there may stay
   positive; this is the disclosed partial repair, not a STOP.
7. **C-EQ / C-CT:** the scenario tool re-tied by the six landing examples (Check SCN) after the battery.

## REPORTED (not STOPs), with the test that would have made each a STOP under the old reading
- **C-Q1 (Tier 0 in the clone, before and after recalibration):** no-shock 100·Δlog AU_YER at Q1 and consumption's level at Q20 and
  Q200, clone − record, printed beside the whole path (GDP, consumption, investment, employment, prices, unemployment to Q200). The
  first attempt read −0.047 / −0.139 / −0.013 before recalibration; the re-scoped row expects the same order (nothing in the hold
  changes the launch mechanism) and REPORTS whatever it reads, into the declaration amendment and DISCLOSURES.
- The four named arms' R0 peaks and Q8 values (record vs clone) and the sign of each.
- The S table on the clone (`S_table_clone_b.md`), every (host, component, arm).

## Class-table cells named in advance (inside→outside = disclosure; a NEW sign loss = D3 kill)
eps_i/consumption_pct (−0.30..−0.12; today −0.654 R0, outside); eps_i/gdp_pct; eps_i/business_investment_pct; eps_i/unemployment_rate_pp;
eps_g/unemployment_rate_pp and gdp_pct; eps_s/business_investment_pct (SPLIT, reported); every eps_pQ_nm cell; through employment,
every unemployment cell. The 12 standing D3 disagreements are read for regain or loss.

## What the row may not do
Move consumption into the class band by any means other than the specification change itself; move any estimated value (the hold is
the mechanism, and its two comparators are printed so the next estimation row can read them); change the investment pairing (declined
at (2c)); touch the mining or dwellings hosts; rebase anything by hand before the T0 read.

## Hand acts if it lands (§3 DB1.4)
the pilot's re-mint (WALL 5/5b); lr and three-regime re-pins; the class table (battery); `make_auspac_regime_table.py`; DISCLOSURES
lines 1 and 11 rewritten with the new numbers, plus a new line for the business-investment partial repair and the held employment
coefficients; the parity record re-frozen; `README.md` §6.2; the six landing examples; the sentinel and the eps_i, eps_g, eps_s families;
the DB1.1 decomposition re-run on the landed model; the declaration amendment (launch path moved, the C-Q1 numbers); register entry
(heading cites R195, §1.-74 and the transmission half of R155); REVIEW.md §3.2b marked; the Check-O inventory of HOLD_N.

## If it fails
A STOP reverts the clone (nothing on the live tree) or the live apply (`git checkout` of the five block files and the calibration
file, the pilot re-run to the record blob 3ccc44b8f675), and B1 ends DISCLOSED with the test and the numbers.

## §5 Adjudication (2026-10-08, after battery DB1L1; register §1.-754)
Every STOP named above was read and none fired: P1 PASS (both trees), HOLD PASS (exact values, no other estimated line moved), P2/P4 PASS,
P6 PASS (one standing FAIL, none new), battery NO KILL (D0 22 standing none new; D1; D3 9 standing, 4 regained; D5), clause 4 PASS on the
three named cells (−0.320 / −0.221 / −0.438) with business investment REPORTED (+2.402), C-EQ/C-CT PASS. C-Q1 reported as promised
(−0.045 pp; −0.22 % / −0.17 %). The named cells moved as listed in `rows/ROW_DB1_4.md`; one surprise outside the prereg's reading:
monetary unemployment fell BELOW the class band in R0/HY (over-response → under-response), disclosed in DISCLOSURES line 1. Verdict: LAND.

