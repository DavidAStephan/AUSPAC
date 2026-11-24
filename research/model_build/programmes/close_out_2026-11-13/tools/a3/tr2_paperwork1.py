#!/usr/bin/env python3
"""tr2_paperwork1.py -- BATCH TR2's landing paperwork, part 1 (2026-11-22; rulings R465 and R466, register 1.-1202), BEFORE the landing tail: the
texts the scenario reports and the generators read.
  auspac/scenario/DISCLOSURES.txt   line 90 added (the batch); notes on lines 33, 67 and 88 (the speeds the batch supersedes)
  auspac/aux/guard_sweep_allow.txt  the Check SCN allow row's count, 90 lines since TR2L1
  auspac/README_BUILD_HISTORY.md    the parity-1 business-investment quote (Check U), 61.10 % on TR2L1
Run once: every anchor is asserted, and it stops if line 90 is already there."""
import os
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..', '..', '..', '..'))
def rd(p): return open(os.path.join(ROOT, p), encoding='utf-8').read()
def wr(p, t): open(os.path.join(ROOT, p), 'w', encoding='utf-8').write(t)
def sub(t, old, new, what):
    assert t.count(old) == 1, '%s: anchor occurs %d times: %s' % (what, t.count(old), old[:80]); return t.replace(old, new)

# ---------------------------------------------------------------- disclosures
D = 'auspac/scenario/DISCLOSURES.txt'; t = rd(D); assert '\n90. ' not in t
t = sub(t, "a PAC-consistent fit gives EC 0.05 (95 % interval 0.020-0.080;",
        "a PAC-consistent fit gives EC 0.05 [superseded 2026-11-22, row IHT, line 90: 0.15, the fit with a linear target trend] (95 % interval 0.020-0.080;", 'line 33 note')
t = sub(t, "EC 0.018 (t 2.3), own lag 0.113, market VA 0.076 (t 0.3). (1b)",
        "EC 0.018 (t 2.3), own lag 0.113, market VA 0.076 (t 0.3) [superseded 2026-11-22, row PMT, line 90: pass-through 0.638, EC 0.157, own lag 0.138, market VA 0.206, the fit with two target trends]. (1b)", 'line 67 note (1a)')
t = sub(t, "(3b) Business investment: EC 0.012 (t 3.3; the ported 0.07), own lag 0.317, market VA 0.250 (the leg FR-BDF 2026 carries, absent before), imports 0.153;",
        "(3b) Business investment: EC 0.012 (t 3.3; the ported 0.07), own lag 0.317, market VA 0.250 (the leg FR-BDF 2026 carries, absent before), imports 0.153 [superseded 2026-11-22, row IBD, line 90: EC 0.191, own lag 0.232, market VA 0.301, imports 0.150, the fit with two target trends];", 'line 67 note (3b)')
t = sub(t, "error correction 0.072, t 1.89, BELOW 2 and kept as the estimate because the alternative is the ported value it does not differ from, t +0.58); the roots are real.",
        "error correction 0.072, t 1.89, BELOW 2 and kept as the estimate because the alternative is the ported value it does not differ from, t +0.58); the roots are real [superseded 2026-11-22, row IGT, line 90: momentum -0.137, error correction 0.435, the fit with a linear target trend; roots 0.64 and -0.21].", 'line 88 note')
L90 = ("90. Four error-correction speeds are re-estimated with a deterministic trend in the TARGET GAP of the fit (batch TR2; register §1.-1202; rulings R465, the principal, 2026-11-21, \"Yes\" to re-estimating the "
       "business-investment deflator in FR-BDF's form, and R466, 2026-11-22, \"1,2 and 3 all together\"), on the LIGHT record TR2L1 (joint dcf03cf8483b; converges in R0, MCE and HY; fresh launch calibration, Check RC PASS). "
       "PROVISIONAL and reversible row by row. WHY: where a target less its variable trended over the sample, a fit with no trend reads the trend as slow adjustment and its speed is biased to zero. FR-BDF 2026 (equations 52 to 55) "
       "and ECB-MC carry time trends in such targets. HERE the trends are regressors of the FIT only, like the constant: no model equation changes, and the projection holds each target's trend at zero from the launch, where the "
       "baseline re-bases the law (line 5: relative prices are flat on the no-shock path). THE FOUR ROWS. (i) Row IBD, the business-investment deflator: a linear trend and one that stops at 2011Q3; EC 0.191 (t 4.3; 0.012 before), "
       "own lag 0.232, market VA 0.301, imports 0.150; the target trends -1.49 % a year before 2011Q3 and -0.33 after. (ii) Row PMT, non-energy import prices: the same two trends; EC 0.157 (Newey-West t 3.7; 0.018 before), "
       "pass-through of the A$ foreign price 0.638 (0.647), own lag 0.138, market VA 0.206; the target trends -2.73 % a year before 2011Q3 and +0.30 after. (iii) Row IGT, public investment: a linear trend (+2.29 % a year in the "
       "target gap, t 4.5); error correction 0.435 (t 5.0; 0.072 before), momentum -0.137 (t -1.6; -0.315 before); roots 0.64 and -0.21, real, one of them negative. (iv) Row IHT, the dwelling-investment host: its PAC-consistent profile "
       "(the expectation re-minted at each speed) with a linear trend has its optimum at 0.15 (95 % set 0.09 to 0.22; the gap trends +1.14 % a year, t -4.7 on the trend term) and rejects the 0.05 of row SP.L1 (likelihood ratio "
       "8.1 against 3.84); with no trend the optimum is 0.07 (0.03 to 0.11). The speed is SET at 0.15 in the block, the profile's optimum, and is not re-fitted at each pilot; the own lag stays 0.20 (the profile's optimum is 0.25, and the speed at 0.20 is the same 0.15); the host's roots are 0.80 "
       "and 0.25 (0.94 and 0.21). ⚠ CHOICES THE AGENT MADE, DISCLOSED. The kink date 2011Q3 is FR-BDF's form with an Australian date (the end of the first mining-price rise), chosen for row IBD and carried to row PMT. Import "
       "prices: 0.12 to 0.18 for any kink from 2010 to 2017 (best fit 2014Q1, 0.172), 0.087 (t 2.1) at 2008Q3, and with a LINEAR trend alone 0.008 (t 0.5): the result needs the kinked form. Business-investment deflator: 0.119 "
       "at 2008Q3. Public investment: kinks add nothing (t 1.1 to 1.6); 0.448 on the sample to 2019Q4. Dwellings: the same with a dummy on each quarter of 2020 and 2021; a kink adds nothing. The dwelling host's output-gap "
       "accelerator is NOT touched, though the profile's free value is 1.1 to 2.0 against the model's 0.2179 (row SP.L1, ruling R260). ⚠ TRENDS THE PROJECTION DOES NOT CARRY: the public-investment and dwelling gaps trend to the "
       "end of the sample (+2.29 and +1.14 % a year) and the two price targets keep a small trend after 2011Q3; the model projects none of them, so a forecast's level path rests on the launch re-basing and its add-factors. "
       "Deviations from the no-shock path are not affected. TESTED AND NOT CHANGED: mining investment. In the mining block's own frame (its commodity-price and capital-stock legs kept) the trends are not jointly significant "
       "(likelihood ratio 4.8 against 5.99) and the calibrated 0.03 is inside every 95 % set; a first screen that kept only the own lag had read 0.07 to 0.09. EFFECTS. Class table against the record before the batch (PGL1): "
       "14 sign changes and 67 moves of 624 cells. All 14 sign changes are a change in which of two opposite extremes is the larger (ten after permanent supply shocks or in cells under 0.1; R0 business investment after a "
       "market-price shock reads -0.20 % at Q10, the later +0.21 at Q34 was the larger; hybrid business investment after a public-spending shock reads -0.77 % at Q19, as R0 does, the early +0.75 at Q3 was the larger; hybrid "
       "dwelling investment after a commodity rise -0.11 % at Q53, as the other two regimes). Per +100 bp (R0 / MCE / HY): dwelling investment -1.11 / -1.02 / -1.10 % at Q7 / Q8 / Q9 (-0.99 / -0.94 / -0.98 at Q7 / Q11 / Q11); "
       "GDP -0.29 / -0.29 / -0.31 (-0.30 / -0.29 / -0.31); CPI year-ended -0.16 / -0.17 / -0.16 pp (unchanged to two decimals); imports -0.41 / -0.36 / -0.43 % (-0.45 / -0.41 / -0.48). After a 10 % appreciation CPI year-ended "
       "-0.67 / -0.70 / -0.66 pp (-0.68 / -0.70 / -0.67): the first-quarter pass-through dominates, so the faster error correction changes little. After a permanent rise in labour supply or efficiency dwelling investment peaks "
       "at +1.8 to +2.7 % (+1.1 to +2.0). After a permanent +10 % commodity rise consumption +0.84 / +0.66 / +0.79 % (+0.90 / +0.74 / +0.85): the plausibility read D2' prints NOT MET on two cells (R0 and HY; three before, "
       "MCE is now inside its bar 0.72). The share of the reference's R0 business-investment trough after a rate rise reads 61.10 % (62.20). LONG-RUN ROWS, R0, eighteen arms, against PGL1: 39 rows not passing (49). Two rows "
       "are NEW failures at Q200: net foreign assets after a public-spending shock -0.082 % of GDP (-0.048; tolerance 0.05) and after a rate rise +0.051 (+0.034). Both are timing: read at 100 years they are -0.001 and "
       "+0.001, and every net-foreign-asset row after a temporary shock passes there (five failing arm-regimes at 100 years, all the standing non-mining capital row at 0.928 of its required 1). They need an owner at the next "
       "full battery. Two rows heal (non-mining capital after a market-price shock; imports after an inflation-anchor shock). THE FORWARD WALLS, run alone on this model: W1 and W2 hold, and W3e PRINTS TRUE, with two hosts warned "
       "under ruling R462 (line 89). ⚠ The price host reads 0.99900 against the failing threshold 0.999 (0.99942 before): it passes by less than 0.00001 and is NOT to be read as closed. The consumption host reads 0.99765 "
       "(0.98772, a pass, before) on an envelope of 7e-06 the gate itself prints as ill-conditioned. The non-mining business-investment host, warned at 0.99594 on PGL1, reads 0.964. NOT RUN: the full long-run probe, so the "
       "long-run pin and Check RP stand on HHF2's report; the forward regimes at 100 years; the sensitivity leg; the comparator. Ways back: AUSPAC_PIB=notrend, AUSPAC_PMT=notrend, AUSPAC_IGT=notrend or AUSPAC_IHT=notrend in "
       "the environment and a pilot restore each row's fit before the batch.\n")
assert t.endswith('\n'); t += L90; wr(D, t)

# ---------------------------------------------------------------- the allow row, the README quote
p = 'auspac/aux/guard_sweep_allow.txt'; t = rd(p)
wr(p, sub(t, "(50 disclosure lines against 89 since PGL1, register §1.-1198)", "(50 disclosure lines against 90 since TR2L1, register §1.-1202)", 'allow row'))
p = 'auspac/README_BUILD_HISTORY.md'; t = rd(p)
wr(p, sub(t, "parity-1 business inv **62.20 %** (PGL1, joint a40e6e78b7e2, 2026-11-21, register §1.-1198: row PG, the public price law on the efficient wage) (was 62.19 % at HHL1",
          "parity-1 business inv **61.10 %** (TR2L1, joint dcf03cf8483b, 2026-11-22, register §1.-1202: batch TR2, four speeds re-estimated with target trends in the fit) (was 62.20 % at PGL1 [superseded 2026-11-22, TR2L1: row PG, the public price law on the efficient wage]; was 62.19 % at HHL1", 'README quote'))
print('TR2 paperwork 1: disclosures (line 90, four notes), allow row, README quote written')
