#!/usr/bin/env python3
"""ab_paperwork1.py -- ROWS AB + AB2's landing paperwork, part 1 (2026-11-24; ruling R470, register 1.-1205), BEFORE the landing tail: the
texts the scenario reports and the generators read.
  auspac/scenario/DISCLOSURES.txt   line 92 added (the two rows); notes on lines 4, 7, 14, 32, 51 and 91 (what the rows supersede)
  auspac/aux/guard_sweep_allow.txt  the Check SCN allow row's count, 92 lines since ABL1
  auspac/README_BUILD_HISTORY.md    the parity-1 business-investment quote (Check U), 59.41 % on ABL1
Run once: every anchor is asserted, and it stops if line 92 is already there."""
import os
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..', '..', '..', '..'))
def rd(p): return open(os.path.join(ROOT, p), encoding='utf-8').read()
def wr(p, t): open(os.path.join(ROOT, p), 'w', encoding='utf-8').write(t)
def sub(t, old, new, what):
    assert t.count(old) == 1, '%s: anchor occurs %d times: %s' % (what, t.count(old), old[:80]); return t.replace(old, new)

# ---------------------------------------------------------------- disclosures
D = 'auspac/scenario/DISCLOSURES.txt'; t = rd(D); assert '\n92. ' not in t
t = sub(t, "the principal ACCEPTED the excess on 2026-11-16 (R442, §1.-1180); GDP rises +0.64 / +0.57 / +0.67 %.]",
        "the principal ACCEPTED the excess on 2026-11-16 (R442, §1.-1180); GDP rises +0.64 / +0.57 / +0.67 %.] [As of ABL1 (rows AB and AB2, line 92, §1.-1205) "
        "the peaks are +1.10 / +1.07 / +1.10 %, and since ruling R469 (§1.-1204) the bar on this cell is an absolute 2 %: D2' is MET.]", 'line 4 note (D2\' bar)')
t = sub(t, "the permanent commodity gap (LD1, +0.35 pp at Q200 in R0) is now 85 per cent non-mining demand above potential (SP.T2)",
        "the permanent commodity gap (LD1, +0.35 pp at Q200 in R0) is now 85 per cent non-mining demand above potential (SP.T2) [superseded 2026-11-24, row AB, line 92: "
        "the equilibrium real exchange rate's slower commodity part closes the R0 unemployment gap after a permanent commodity rise, +0.0002 pp at Q400 (-0.061 on RVL1); "
        "the output gap keeps +0.15 % at Q400 (+0.38) [superseded]]", 'line 7 note (commodity gap)')
t = sub(t, "CALIBRATED at 0.2 -- on the real TWI it is -0.94, t -1.57",
        "CALIBRATED at 0.2 [superseded 2026-11-24, row AB2, line 92: the leg is ZERO, removed] [superseded] -- on the real TWI it is -0.94, t -1.57", 'line 14 note (inflation leg)')
t = sub(t, "the NFA loading at 0.5x/2x moves every headline by at most 0.004)",
        "the NFA loading at 0.5x/2x moves every headline by at most 0.004 [superseded 2026-11-24, row AB2, line 92: the NFA loading is ZERO, so that leg has no "
        "sensitivity to read] [superseded])", 'line 32 note (NFA loading)')
t = sub(t, "theta_rer_com 0.214, BIS-corroborated and ruled;",
        "theta_rer_com 0.214, BIS-corroborated and ruled; [since row AB, line 92, §1.-1205, the equilibrium also carries a second, slower commodity part: 0.211 on the "
        "change of the commodity trend since the launch, smoothed at a three-year half-life, so the long-run elasticity is 0.425 and the direct part keeps the impact; "
        "row AB2 sets the inflation-differential and foreign-asset legs to zero and the momentum term re-estimates at 0.2093 (t 2.85); leg values on this line written "
        "before 2026-11-24 are [superseded]]", 'line 51 note (the slower part)')
t = sub(t, "⚠ FORWARD WALL W3e IS OPEN ON THIS RECORD, BY RULING R468: see THE FORWARD WALLS below.",
        "⚠ FORWARD WALL W3e IS OPEN ON THIS RECORD, BY RULING R468: see THE FORWARD WALLS below. [superseded 2026-11-24, rows AB and AB2, line 92: W3e is TRUE on "
        "ABL1, and D2' is MET under R469's absolute 2 % bar] [superseded]", 'line 91 note (W3e)')
L92 = ("92. The equilibrium real exchange rate gets a second, slower commodity part, and two legs of the exchange-rate gap law are removed (rows AB and AB2; register "
       "§1.-1205; ruling R470, the principal, 2026-11-24, \"land\"; review research/model_build/programmes/close_out_2026-11-13/ROW_AB_EXCHANGE_RATE_REVIEW_2026-11-24.md), "
       "on the LIGHT record ABL1 (joint d6723eef6c6a; converges in R0, MCE and HY; fresh launch calibration, Check RC PASS). PROVISIONAL and reversible. WHY. After a "
       "permanent commodity rise the model kept a standing unemployment gap (-0.061 pp at 100 years in R0 on RVL1), and the wage law, anchored on the inflation target, "
       "turned it into standing inflation (+0.057 pp a year), which forward wall W3e read (ruling R468, line 91). The policy rule is proportional and the neutral rate is "
       "not modelled (R321), so the equilibrium real exchange rate is the only long-run clearing device for non-mining demand in this model. "
       "ROW AB. AU_S_BAR gains -100*au_pcib_theta*AU_PCIB_L, where AU_PCIB_L smooths, at au_pcib_rho, the change of the commodity trend AU_PCOM_BAR since the launch. "
       "au_pcib_rho is 0.944, a three-year half-life, CALIBRATED (the forward walls fail at a seven-year half-life, W3e on the price host). au_pcib_theta is 0.211, "
       "CALIBRATED by a stated rule, the SOLVED LONG-RUN LEVEL: the value at which the R0 unemployment gap's deviation after a permanent +10 % commodity rise is zero over "
       "Q361 to Q400 (tools/a3/solved_level_probe.m, a secant search; it is a calibration device, not run in simulation). The direct part (0.214) keeps the impact, so the "
       "long-run elasticity is 0.425, between our own levels regression on the real TWI (0.40) and the RBA's estimates (0.60 to 0.98 in RDP 2000-05, RDP 2005-11 and the "
       "December 2018 Bulletin). Both new states are zero on history and on the no-shock path, and no other shock moves the commodity trend. The mining slot reads the "
       "whole commodity part. ROW AB2. The inflation-differential leg (au_s_pi, CALIBRATED 0.2 before) and the foreign-asset leg (ri_j_alpha_s_nfa, 5.0e-4 before) "
       "[superseded] are set to zero: the inflation leg's own estimate on the real TWI has the opposite sign; the foreign-asset leg was never identified (the NFA gap is "
       "zero on history); the RBA's small-model equations carry neither; and with the foreign-asset leg the slower part had to over-appreciate to offset it (0.273 "
       "against 0.211). The efficiency and cost-push exchange-rate class signs that the inflation leg was kept for (R275) hold without it. The momentum term "
       "re-estimates at 0.2093 (t 2.85). Row GA (public absorption, line 70) is kept: without it the gap after sustained public spending doubles. "
       "EFFECTS. Class table against RVL1: 29 sign changes and 59 moves of 624 cells, 0 lost, 0 gained; D2' PASS, D3 PASS (21 standing, 5 regained). Per +100 bp "
       "(R0 / MCE / HY): GDP -0.27 / -0.27 / -0.28 %, unchanged to 0.003; consumption -0.24 / -0.25 / -0.25; business investment -1.24 / -1.15 / -1.35; unemployment "
       "+0.086 / +0.162 / +0.091 pp; CPI year-ended -0.154 / -0.205 / -0.163 pp; the real exchange rate -0.55 / -0.54 / -0.60 % (-0.56 / -0.55 / -0.61). "
       "AFTER A PERMANENT +10 % COMMODITY RISE: the real exchange rate appreciates 4.25 % in all three regimes (2.36 / 2.89 / 2.59 on RVL1); consumption +1.10 / +1.07 / "
       "+1.10 % (+0.95 / +0.60 / +0.85), under the absolute 2 % bar of R469; business investment +2.49 / +2.41 / +2.73 %; exports +0.93 / +0.93 / +1.17 % (+1.72 / +1.77 / "
       "+1.89); imports +2.75 / +2.67 / +2.75 %; R0 GDP +0.51 % at Q200 (+0.71). ⚠ THE EARLY MONTHS NOW CONTRACT NON-MINING ACTIVITY: unemployment RISES first, +0.100 / "
       "+0.080 / +0.087 pp at Q11 / Q6 / Q9, then closes (on RVL1 it fell, -0.067 pp in R0 and -0.129 in MCE at the end of the window, still widening). ⚠ CPI year-ended "
       "rises +0.14 pp at Q1 (the fuel leg) and then FALLS, -0.22 / -0.15 / -0.20 pp at about Q10, as the appreciation passes through; the comparator class band "
       "(+0.01..+0.10) is read on the lead lobe (R58b) and keeps its sign, but the extreme is now negative and outside it. The policy rate now FALLS: -0.001 pp in R0 at "
       "Q200, -0.088 in MCE at Q13 and -0.144 in HY at Q16 (it rose, +0.15 / +0.30 / +0.16). R0 dwelling investment +0.17 % (-0.13). OTHER SIGN CHANGES: after a "
       "consumption shock the real exchange rate now APPRECIATES in R0, -0.21 % (+0.11; MCE and HY -0.25 and -0.24, from -0.14 and -0.13); after a shock to the "
       "inflation target it appreciates in R0 and HY, -0.10 and -0.16 % (+0.23 and +0.26), and depreciates less in MCE, +0.16 (+0.26): both were the foreign-asset and "
       "inflation legs; after public spending it appreciates more, -1.23 / -1.14 / -1.26 % (-1.09 / -1.05 / -1.14), and exports fall more, -0.26 % (-0.22); exports after a "
       "term-premium shock turn small and positive (+0.04, from -0.03 to -0.05). The share of the reference's R0 business-investment trough after a rate rise reads 59.41 % "
       "(59.70). LONG-RUN ROWS, R0, eighteen arms, against RVL1: 42 rows not passing at Q200 (46). Two NEW failures at Q200, both passing at Q400: business investment "
       "after a public-spending shock -0.0109 (tolerance 0.01; -0.00006 at Q400) and net foreign assets after it -0.081 % of GDP, moving (tolerance 0.05; -0.008 at Q400). "
       "At 100 years five rows fail, the same five as before (the standing non-mining capital row). After the permanent commodity rise at Q400: unemployment gap +0.0002 "
       "pp (-0.061), inflation -0.0001 pp a year (+0.057), output gap +0.15 % (+0.38), real wage +0.16 % (-0.48). ⚠ NET FOREIGN ASSETS SETTLE AT -12.2 % OF GDP at Q400 "
       "(+2.0 on RVL1), converged. The trade-balance gap stays positive (+0.45 % of GDP, from +0.62) and income paid abroad barely moves (+0.55, from +0.60); [inferred] from "
       "the NFA law at the dilution rate 0.025, the standing current-account flow is about -0.30 % of GDP a quarter, the larger appreciation's effect on the effective "
       "trade balance, and the foreign-asset leg removed by AB2 would have leaned against it. The slower part is calibrated on internal balance alone; external balance is "
       "the residual. THE FORWARD WALLS, run alone on this model (run stamp 2026-11-24 12:09:04): W1, W2 and W3e TRUE (W3e false on RVL1, R468). W3e WARN under R462 on "
       "three hosts: consumption 0.99495, non-mining investment 0.99369, price 0.99672. NOT COVERED: a permanent private-demand shift (none carries an equilibrium-rate "
       "part); the history keeps the ported 0.214 alone, since both new states are zero there. NOT RUN: the full long-run probe in three regimes, so the long-run pin and "
       "Check RP stand on HHF2's report; the forward regimes at 100 years; the sensitivity leg; the comparator. Way back: delete the ROW AB block in "
       "auspac/model/apply_review_rows.m and the two ROW AB2 lines in auspac/blocks/financial.m (tools/a3/apply_AB.py), then a pilot and a light battery.\n")
assert t.endswith('\n'); t += L92; wr(D, t)

# ---------------------------------------------------------------- the allow row, the README quote
p = 'auspac/aux/guard_sweep_allow.txt'; t = rd(p)
wr(p, sub(t, "(50 disclosure lines against 91 since RVL1, register §1.-1203)", "(50 disclosure lines against 92 since ABL1, register §1.-1205)", 'allow row'))
p = 'auspac/README_BUILD_HISTORY.md'; t = rd(p)
wr(p, sub(t, "parity-1 business inv **59.70 %** (RVL1, joint 9d23c01c7b5d, 2026-11-22, register §1.-1203: batch RV, the user-cost launch level, the wage slope, "
             "the house-price law and the valuation of net foreign assets) (was 61.10 % at TR2L1",
          "parity-1 business inv **59.41 %** (ABL1, joint d6723eef6c6a, 2026-11-24, register §1.-1205: rows AB and AB2, the slower commodity part of the equilibrium "
          "real exchange rate and the two removed legs of its gap law) (was 59.70 % at RVL1 [superseded 2026-11-24, ABL1: batch RV, the user-cost launch level, the wage "
          "slope, the house-price law and the valuation of net foreign assets]; was 61.10 % at TR2L1", 'README quote'))
print('AB paperwork 1: disclosures (line 92, six notes), allow row, README quote written')
