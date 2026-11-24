#!/usr/bin/env python3
"""rv_paperwork1.py -- BATCH RV's landing paperwork, part 1 (2026-11-23; rulings R467 and R468, register 1.-1203), BEFORE the landing tail: the
texts the scenario reports and the generators read.
  auspac/scenario/DISCLOSURES.txt   line 91 added (the batch); notes on lines 78 and 90 (what the batch supersedes)
  auspac/aux/guard_sweep_allow.txt  the Check SCN allow row's count, 91 lines since RVL1
  auspac/README_BUILD_HISTORY.md    the parity-1 business-investment quote (Check U), 59.66 % on RVL1
Run once: every anchor is asserted, and it stops if line 91 is already there."""
import os
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..', '..', '..', '..'))
def rd(p): return open(os.path.join(ROOT, p), encoding='utf-8').read()
def wr(p, t): open(os.path.join(ROOT, p), 'w', encoding='utf-8').write(t)
def sub(t, old, new, what):
    assert t.count(old) == 1, '%s: anchor occurs %d times: %s' % (what, t.count(old), old[:80]); return t.replace(old, new)

# ---------------------------------------------------------------- disclosures
D = 'auspac/scenario/DISCLOSURES.txt'; t = rd(D); assert '\n91. ' not in t
t = sub(t, "its persistence (0.5645, t 6.9) and its error-correction speed (0.0303) are now ESTIMATED on Australian data",
        "its persistence (0.5645, t 6.9) and its error-correction speed (0.0303) [superseded 2026-11-23, row PHT, line 91: persistence 0.505, speed 0.113, t 4.4, the fit with a constant and two target trends] are now ESTIMATED on Australian data", 'line 78 note (house prices)')
t = sub(t, "is four times the shipped one but t is 1.956, so the reference's ships (R89);",
        "is four times the shipped one but t is 1.956, so the reference's ships (R89) [superseded 2026-11-23, row WK, line 91: the reference's slope ships re-expressed on the simulated regressor, 3.2 times the carried value];", 'line 78 note (wage slope)')
t = sub(t, "it passes by less than 0.00001 and is NOT to be read as closed.",
        "it passes by less than 0.00001 and is NOT to be read as closed [superseded 2026-11-23, line 91: on RVL1 W3e prints FALSE on the price host, 0.99961, and on the employment host].", 'line 90 note (W3e)')
L91 = ("91. Four rows from the whole-model review land together (batch RV; register §1.-1203; rulings R467, the principal, 2026-11-22, \"land the batch and implement decisions as needed\", and R468, 2026-11-23, \"Keep the wage "
       "slope and spend more time investigating its cause\"), on the LIGHT record RVL1 (joint 9d23c01c7b5d; converges in R0, MCE and HY; fresh launch calibration, Check RC PASS). PROVISIONAL and reversible row by row. "
       "⚠ FORWARD WALL W3e IS OPEN ON THIS RECORD, BY RULING R468: see THE FORWARD WALLS below. THE FOUR ROWS. (i) Row RK, the launch level of the business user cost. The relative price of capital goods in the user cost is centred "
       "on the first history quarter and reads about -51 log points at the launch; the user-cost history is data and does not carry that level, so from the launch the term pulled the user-cost gap down by 0.137 a quarter "
       "(before the row the gap fell from -0.07 to -1.17 within five years on a steady-state user cost of 2.47 % a quarter) and lifted the business-investment target by 0.25 log points. The baseline now carries the add-factor +0.137109 on the "
       "user-cost law (the rule of the launch re-basing, line 5), so only the CHANGE of the relative price from the launch moves the user cost. It changes the no-shock path, not the law: the launch calibration is re-run. "
       "(ii) Row WK, the wage Phillips slope. The reference's slope multiplied a present value whose unemployment loading is 0.0633; the joint model's regressor loads 0.02, and the slope had been carried one for one, so the "
       "wage response to unemployment was 3.2 times flatter than the reference's own: 0.058 % a quarter per percentage point of gap. The reference's slope now ships re-expressed on the simulated regressor, 0.183 % a quarter "
       "per point. The block's own estimate in the simulated form is 0.219 (t 1.96, so not adopted under the rule of R89) and lies 0.32 standard errors above the shipped value; twelve Tier 0 variants (constant, full sample, "
       "Newey-West, free dynamics, split samples) give 0.12 to 0.37 and none rejects it. ⚠ A CHOICE THE AGENT MADE under R467: the reference's slope, not the estimate. (iii) Row PHT, the house-price law, re-estimated with a "
       "constant, a linear trend and a trend that stops at 2003Q3 in the fit (batch TR2's method, line 90; regressors of the fit, not in the law): speed 0.113 (t 4.4; 0.030 before; t against the reference's 0.184 -2.8), persistence "
       "0.505 (0.565), the housing-demand loading 0.525 (the reference's long-run loading held, so it moves with the speed); the real-rate loading stays -0.47 (free estimate -0.39, 0.33 standard errors from it). The law's roots "
       "are now COMPLEX, 0.696 +/- 0.143i (modulus 0.711; 0.92 and 0.61 before): house prices overshoot slightly on the way back. ⚠ A CHOICE THE AGENT MADE under R467: the kink date 2003Q3, the best fit on a half-yearly grid "
       "1999 to 2019; the speed is 0.09 to 0.135 for any kink from 2002Q3 to 2008Q3 and 0.057 to 0.087 at 2010 to 2012. (iv) Row NR, the valuation of net foreign assets: the term read the change of the exchange-rate GAP alone and now "
       "reads the change of the whole real exchange rate (gap plus equilibrium), so an equilibrium appreciation revalues foreign assets as a cyclical one does. No class-table cell moved in its own Tier D run. "
       "EFFECTS. Class table against the record before the batch (TR2L1): 23 sign changes and 65 moves of 624 cells. In 20 of the 23 the new extreme has the opposite sign and a size within a quarter of the old one (a change in "
       "which of two opposite extremes is the larger); the other three are cells after a world-demand shock, all under 0.03 %. Per +100 bp (R0 / MCE / HY): GDP -0.27 / -0.27 / -0.29 % "
       "(-0.29 / -0.29 / -0.31); consumption -0.24 / -0.25 / -0.24 (-0.26 / -0.24 / -0.27); business investment -1.24 / -1.13 / -1.34 (-1.28 / -1.19 / -1.38); dwelling investment -0.94 / -0.89 / -0.94 "
       "(-1.11 / -1.02 / -1.10); unemployment +0.086 / +0.162 / +0.091 pp (+0.091 / +0.170 / +0.095); CPI year-ended -0.156 / -0.209 / -0.165 pp (-0.156 / -0.171 / -0.164): the steeper wage slope shows in MCE alone. After a "
       "10 % appreciation consumption -0.12 / -0.22 / -0.10 % at Q7 / Q6 / Q7 (+0.14 at Q46 / -0.15 / +0.12 at Q45: the early fall is now the larger extreme in R0 and HY) and MCE CPI year-ended -0.75 pp (-0.70). After a "
       "public-spending shock consumption -0.69 / -0.37 / -0.66 % (-0.75 / -0.40 / -0.72) and CPI year-ended +0.47 / +0.44 / +0.45 pp (+0.44 / +0.39 / +0.42). After a permanent +10 % commodity rise: consumption "
       "+0.95 / +0.60 / +0.85 % (+0.84 / +0.66 / +0.79), further over the plausibility bar 0.72 in R0 and HY, so D2' prints NOT MET on the same two cells; business investment +2.62 / +1.65 / +2.32 % (+2.34 / +1.47 / +2.12); R0 GDP "
       "+0.71 % at Q200, the end of the window and still rising (+0.66), a NEW cell beyond twice its band's nearer edge (the MCE policy rate after an appreciation leaves that list); and the MCE unemployment gap is -0.129 pp at "
       "Q160, the END of its solve window and still widening (-0.110 at Q55 before). The share of the reference's R0 business-investment trough after a rate rise reads 59.66 % (61.10). LONG-RUN ROWS, R0, eighteen arms, against "
       "TR2L1: 46 rows not passing at Q200 (39); read at 100 years, five fail, the same five as before (the standing non-mining capital row). One NEW failure at Q200: consumption after a public-spending shock +0.0113 "
       "(tolerance 0.01; +0.0073, moving, before). Net foreign assets after a public-spending shock -0.042 % of GDP, printed as moving (-0.082, a failure, before). THE FORWARD WALLS, run alone on this model (run stamp 2026-11-22 20:20:15): "
       "W1 and W2 hold. ⚠ W3e PRINTS FALSE on two hosts that pass on TR2L1. The price host reads 0.99871 and 0.99961 against the failing threshold 0.999 of ruling R462 (0.99717 and 0.99900); the employment host's first ratio "
       "reads 1.00000 (0.96952). The mining-investment host is warned at 0.99568; the consumption host, warned on TR2L1, passes. THE CAUSE IS ROW WK, MEASURED: the same three rows without it give W3e true at battery grade in the "
       "dev workspace (price host 0.99757 and 0.99864). The wall's own factor table: after the permanent +10 % commodity rise the wage-growth deviation is 2.7e-4, 3.0e-4 and 3.3e-4 a quarter at Q50, Q100 and Q190 "
       "(7.8e-5, 7.2e-5, 7.0e-5 on TR2L1), 0.13 % a year at Q190 and still rising. [inferred] It is the standing gap of line 7 (a permanent commodity rise leaves the unemployment gap open, rulings R108 and R321) multiplied by the "
       "steeper slope; the investigation ruling R468 asks for is OPEN and this sentence is its starting hypothesis, not its finding. ⚠ WITHOUT ROW WK THE OTHER FORWARD WALL FAILS: rows RK, PHT and NR alone give W2 false on the "
       "price expectation state, late deviation over peak 0.0190 against the wall 0.01 after a temporary +100 bp (0.0095 on TR2L1; 0.0027 on this record), because its peak is then 0.003 %, the smallest of the six states. The "
       "principal chose this record over that one (R468). READ A PERMANENT COMMODITY SCENARIO IN THE FORWARD REGIMES WITH THIS IN MIND: wage and price growth do not return to the no-shock path inside 50 years. "
       "NOT FIXED, DISCLOSED: the transfers law's unemployment leg (0.3) is paid by no budget, about 0.05 % of GDP per percentage point of unemployment [inferred]; the forward regime's larger unemployment response "
       "(+0.16 against +0.09 pp per +100 bp) is the calibrated hours speed 0.30 (with the estimated 0.157 in MCE the response to an appreciation falls from +0.62 to +0.34 pp). NOT RUN: the full long-run probe, so the long-run "
       "pin and Check RP stand on HHF2's report; the forward regimes at 100 years; the sensitivity leg; the comparator. Ways back: AUSPAC_REBASE_RPK=0 (row RK, at run time), AUSPAC_WK=ported or AUSPAC_PHT=notrend and a pilot "
       "(rows WK and PHT), and undoing the one-line edit of tools/a3/apply_NR.py in the financial block (row NR).\n")
assert t.endswith('\n'); t += L91; wr(D, t)

# ---------------------------------------------------------------- the allow row, the README quote
p = 'auspac/aux/guard_sweep_allow.txt'; t = rd(p)
wr(p, sub(t, "(50 disclosure lines against 90 since TR2L1, register §1.-1202)", "(50 disclosure lines against 91 since RVL1, register §1.-1203)", 'allow row'))
p = 'auspac/README_BUILD_HISTORY.md'; t = rd(p)
wr(p, sub(t, "parity-1 business inv **61.10 %** (TR2L1, joint dcf03cf8483b, 2026-11-22, register §1.-1202: batch TR2, four speeds re-estimated with target trends in the fit) (was 62.20 % at PGL1",
          "parity-1 business inv **59.66 %** (RVL1, joint 9d23c01c7b5d, 2026-11-22, register §1.-1203: batch RV, the user-cost launch level, the wage slope, the house-price law and the valuation of net foreign assets) (was 61.10 % at TR2L1 [superseded 2026-11-23, RVL1: batch TR2, four speeds re-estimated with target trends in the fit]; was 62.20 % at PGL1", 'README quote'))
print('RV paperwork 1: disclosures (line 91, three notes), allow row, README quote written')
