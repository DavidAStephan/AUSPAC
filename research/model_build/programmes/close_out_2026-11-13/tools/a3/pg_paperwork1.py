#!/usr/bin/env python3
"""pg_paperwork1.py -- ROW PG's landing paperwork, part 1 (2026-11-21; rulings R461 and R462, register 1.-1198), BEFORE the landing tail: the
texts the scenario reports and the generators read.
  auspac/scenario/DISCLOSURES.txt   line 5 rewritten (the Baumol drift is gone; R205's use limit stays); line 89 added (row PG, R462); notes on
                                    lines 49, 55, 60 and 61 (the clauses row PG and R462 supersede); lines 85, 87 and 88 drop their provisional
                                    wording (R460, register 1.-1196, owed to this landing tail)
  auspac/aux/provenance_pin.txt     IMPOSED au_pg_eff_on (a switch set in prices.m; Check V)
  auspac/aux/guard_sweep_allow.txt  the Check SCN allow row's count, 89 lines since PGL1
  auspac/README_BUILD_HISTORY.md    the parity-1 business-investment quote (Check U), 62.20 % on PGL1
  documentation/rdp (four files)    the parameter count 855 -> 856 (Check I; no prose)
Run once: every anchor is asserted, and it stops if line 89 is already there."""
import os
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..', '..', '..', '..'))
def rd(p): return open(os.path.join(ROOT, p), encoding='utf-8').read()
def wr(p, t): open(os.path.join(ROOT, p), 'w', encoding='utf-8').write(t)
def sub(t, old, new, what):
    assert t.count(old) == 1, '%s: anchor occurs %d times: %s' % (what, t.count(old), old[:80]); return t.replace(old, new)

# ---------------------------------------------------------------- disclosures
D = 'auspac/scenario/DISCLOSURES.txt'; t = rd(D); assert '\n89. ' not in t
t = sub(t, "5. Nominal ratios drift in the baseline: the government deflator runs about 0.09 pp/q above target (Baumol, kept by ruling R110), so debt and NFA ratios drift over long horizons (§1.-638). Nominal, fiscal-sustainability, NFA and deflator paths beyond about ten years are a RULED USE LIMIT of the model of record (R205, §1.-781): read them as not fit, whatever the regime.\n",
    "5. Nominal paths in the baseline: since row PG (line 89, register §1.-1198, ruling R461) no deflator drifts away from the target. On the backward no-shock path every price grows at the target rate once the launch transition is over (the GDP deflator 3.00 % a year over the first ten years, 2.65 % over Q40 to Q100, 2.50 % over Q100 to Q200, 2.49 % over Q300 to Q400), the nominal shares of GDP settle (public consumption 0.222, row IOC2's discrepancy share -0.003, both flat from Q200) and the net-foreign-asset ratio settles (2.0 at Q200, 0.05 at Q400). [superseded 2026-11-21, row PG: \"the government deflator runs about 0.09 pp/q above target (Baumol, kept by ruling R110), so debt and NFA ratios drift over long horizons (§1.-638)\"; the rate had been 0.144 since programme DF, register §1.-1197.] Nominal, fiscal-sustainability, NFA and deflator paths beyond about ten years REMAIN a RULED USE LIMIT of the model of record (R205, §1.-781), which row PG does not lift: read them as not fit, whatever the regime. Read, not explained: the reported cumulated revenue residual AU_GOV_DEBT_RES falls in a straight line on that path (0.82 a quarter), because the mining shares of nominal GDP sit above the reference values in its law; whether it did before the row is not measured.\n", 'line 5')
t = sub(t, "(Baumol, kept by ruling R110, line 5)", "(Baumol, kept by ruling R110, line 5) [superseded 2026-11-21, row PG, line 89: -0.01 % in R0; the forward regimes are not re-read]", 'line 55 note')
t = sub(t, "Baumol, line 5), and Check RP is re-pinned", "Baumol, line 5) [superseded 2026-11-21, row PG, line 89: hours or efficiency -0.01 % in R0], and Check RP is re-pinned", 'line 60 note')
t = sub(t, "(from 0.55; Baumol, line 5)", "(from 0.55; Baumol, line 5) [superseded 2026-11-21, row PG, line 89: -0.01 % in R0]", 'line 61 note')
t = sub(t, "ITS 0.99288 BAR NOT MOVED:", "ITS 0.99288 BAR NOT MOVED [since ruling R462 (2026-11-21, line 89) a host over that bar and under 0.999 is a WARNING, printed and disclosed, and does not fail the wall]:", 'line 49 note')
t = sub(t, "ruling R456, agent-recommended and PROVISIONAL, the principal's to confirm or reverse)", "ruling R456, agent-recommended, CONFIRMED by the principal on 2026-11-21 (R460, register §1.-1196))", 'line 85')
t = sub(t, "Check RC PASS). PROVISIONAL. BEFORE: the income", "Check RC PASS). Landed provisionally, CONFIRMED by the principal on 2026-11-21 (R460, register §1.-1196). BEFORE: the income", 'line 87')
t = sub(t, "ruling R459, AGENT-PROVISIONAL, the principal's to confirm or reverse)", "ruling R459, agent-recommended, CONFIRMED by the principal on 2026-11-21 (R460, register §1.-1196))", 'line 88')
L89 = ("89. The public (non-market) price law reads the EFFICIENT wage, so no deflator grows away from the target in the long run (row PG; register §1.-1198; ruling R461, the principal, 2026-11-21: "
       "\"reopen r110. we cant have any deflator growing<>2.5% in the long-run, check FR-BDF maybe for their equation\"; R110 is superseded), on the LIGHT record PGL1 (joint a40e6e78b7e2; converges in R0, MCE and HY; "
       "fresh launch calibration, Check RC PASS). PROVISIONAL and reversible by one switch. BEFORE: the law passed its share of public-wage inflation into the non-market price with no productivity offset, so that price, which also "
       "deflates public consumption and public investment, outran every other by 0.585 points a year for ever; public consumption rose from 0.234 to 0.324 of nominal GDP over 100 years and row IOC2's discrepancy share never "
       "settled (register §1.-1197). NOW the wage term is public-wage inflation LESS trend labour-productivity growth: FR-BDF's form (wp736 equation 92, the efficient wage); ECB-BASE likewise makes the public consumption deflator "
       "a function of the public wage and government-sector productivity. The pass-through share is unchanged. MEASURED (R0 no-shock path, 400 quarters): every price on both sides of the nominal account grows 2.493 % a year over "
       "Q300 to Q400, the rate the market prices already grew at (the public deflator 3.08 before); the shares settle (line 5). ⚠ IMPOSED AGAINST THE HISTORY, DISCLOSED: over 1993 to 2026 the non-market price did outrun the market price, by 0.16 % a quarter. The law's "
       "residual now averages +0.208 % a quarter on history (130 quarters, naive t 2.28; -0.025, t -0.32, with no offset): the data carry a drift the law does not project, and a forecast starts from a law that under-predicts "
       "the public deflator's recent growth by that much. EFFECTS. Class table against the record before the row (HHF2): 3 sign changes and 0 moves of 624 cells, all three a change in which of two opposite extremes is larger: "
       "after a permanent +1 % efficiency rise, CPI inflation in R0 reads the early fall (-0.18 pp year-ended at Q4; the later rise, +0.18 at Q15, was the larger) and in MCE's quarterly cell -0.039 at Q3 (+0.037 at Q12); "
       "hybrid public investment after a spending shock -0.028 % at Q45 (+0.028 at Q113). Long-run rows, R0, eighteen arms, against HHF2: after a permanent hours or efficiency rise the non-market relative price ends -0.01 % "
       "(+0.85, lines 55, 60 and 61); after +1 % world efficiency the real wage ends 1.02 % higher (1.07, line 88: now inside tolerance); net foreign assets after an exchange-rate shock read +0.002 % of GDP, inside tolerance "
       "but still moving (-0.007 and converging before): it needs an owner at the next full battery. NOT RUN: the full long-run probe, so the long-run pin and Check RP stand on HHF2's report; the forward regimes at 100 years; "
       "the comparator. THE FORWARD WALLS, run alone on this model: W1 and W2 hold; W3e stays open on the price host (0.99942; 0.99915 on HHF2), and the non-mining business-investment host reads 0.99594 against R109's bar "
       "0.99288 (0.98730 on HHF2). RULING R462 (the principal, 2026-11-21: \"1. keep and make the wall more of a warning than a fail\"): a host over R109's bar and under 0.999 is a WARNING, printed by the gate and disclosed "
       "here, and no longer fails the wall; at or over 0.999, what the gate's planted permanent growth change must read, it still fails (the agent's reading of \"more of a warning\": the price host keeps failing). The warned "
       "tail is small and decaying: after a permanent +10 % commodity rise the investment target's growth is still off by about 0.0006 % a quarter at Q200, with a half-life near 170 quarters. It is the target's level "
       "output-gap leg (row IQ, line 83) on a second swing, partly cancelled in the middle window by the other two legs (the gate's own solves, split by leg); not compared leg by leg with the record. NOT BUILT: ECB-BASE prices "
       "public investment on the GDP and import deflators (here it carries the public deflator), and the market content of public spending is not split (line 61). Way back: the switch au_pg_eff_on at zero and a pilot restore "
       "the law before the row; W3R_FAIL set to W3R_RHO in auspac/gates/pf_gates_auspac.m restores the two-way verdict.\n")
assert t.endswith('\n'); t += L89; wr(D, t)

# ---------------------------------------------------------------- provenance pin, the allow row, the README quote, the paper's count
p = 'auspac/aux/provenance_pin.txt'; t = rd(p); assert 'au_pg_eff_on' not in t and t.endswith('\n')
wr(p, t + "IMPOSED  au_pg_eff_on   # ROW PG (2026-11-21, R461, §1.-1198): a switch, 1 -- the non-market price law reads the efficient wage (FR-BDF wp736 eq. 92); set in prices.m, 0 restores the law before the row\n")
p = 'auspac/aux/guard_sweep_allow.txt'; t = rd(p)
wr(p, sub(t, "(50 disclosure lines against 88 since HHF2, register §1.-1195)", "(50 disclosure lines against 89 since PGL1, register §1.-1198)", 'allow row'))
p = 'auspac/README_BUILD_HISTORY.md'; t = rd(p)
wr(p, sub(t, "parity-1 business inv **62.19 %** (HHL1, joint d64eafbd8867, 2026-11-20, register §1.-1194: row HH3, non-property income and the household stocks in the consumption target) (was 62.25 % at TW0L1",
          "parity-1 business inv **62.20 %** (PGL1, joint a40e6e78b7e2, 2026-11-21, register §1.-1198: row PG, the public price law on the efficient wage) (was 62.19 % at HHL1 [superseded 2026-11-21, PGL1: row HH3, non-property income and the household stocks in the consumption target]; was 62.25 % at TW0L1", 'README quote'))
for p in ('documentation/rdp/main.tex', 'documentation/rdp/sections/S01_intro.tex', 'documentation/rdp/sections/S02_overview.tex', 'documentation/rdp/appendix/H_record.tex'):
    wr(p, sub(rd(p), '855 parameters', '856 parameters', p))
print('PG paperwork 1: disclosures (line 5, line 89, six notes), provenance pin, allow row, README quote, four parameter counts written')
