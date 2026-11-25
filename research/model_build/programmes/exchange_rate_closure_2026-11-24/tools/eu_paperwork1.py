#!/usr/bin/env python3
"""eu_paperwork1.py -- ROW EU's landing paperwork, part 1 (2026-11-25/26; rulings R475 and R476, register 1.-1208), BEFORE the landing tail: the
texts the scenario reports and the generators read.
  auspac/scenario/DISCLOSURES.txt   Check DN's failing pointers re-quoted to the live class table (EUL1); notes on lines 18 and 93; line 94 added
  auspac/aux/guard_sweep_allow.txt  the Check SCN allow row's count, 94 lines since EUL1
  auspac/README_BUILD_HISTORY.md    the parity-1 business-investment quote (Check U), 58.41 % on EUL1
Run once: every anchor is asserted, and it stops if line 94 is already there."""
import os, re, sys
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..', '..', '..'))
sys.path.insert(0, os.path.join(ROOT, 'auspac', 'aux'))
from check_disclosure_numbers import table, PTR, NUM   # the guard's own parser, so the re-quote reads what Check DN reads
def rd(p): return open(os.path.join(ROOT, p), encoding='utf-8').read()
def wr(p, t): open(os.path.join(ROOT, p), 'w', encoding='utf-8').write(t)
def sub(t, old, new, what):
    assert t.count(old) == 1, '%s: anchor occurs %d times: %s' % (what, t.count(old), old[:80]); return t.replace(old, new)

D = 'auspac/scenario/DISCLOSURES.txt'; t = rd(D); assert '\n94. ' not in t
T = table(rd('auspac/probes/class_table_report.txt'))
ok = lambda q, v: abs(q - v) <= 0.0051 + 0.02 * abs(v)   # Check DN's S2

lines = t.split('\n'); nre = 0
for i, l in enumerate(lines):
    out, pos, touched = '', 0, False
    for m in PTR.finditer(l):
        live = T[(m.group(1), m.group(2))][m.group(3)]
        nums = [n for n in NUM.finditer(l, pos, m.start())]
        assert nums, 'no number before %s' % m.group(0)
        n = nums[-1]; q = float(n.group(0).replace('−', '-'))
        if ok(q, live):
            continue
        dec = len(n.group(0).split('.')[1]); minus = '−' if '−' in n.group(0) else '-'
        s = ('%+.*f' % (dec, live)).replace('-', minus)
        if not n.group(0).startswith(('+', '-', '−')) and live >= 0: s = s.lstrip('+')
        out += l[pos:n.start()] + s + l[n.end():m.start()] + m.group(0) + ' (%s before row EU [superseded])' % n.group(0)
        pos = m.end(); touched = True; nre += 1
        assert ok(float(s.replace('−', '-')), live)
    if touched:
        lines[i] = out + l[pos:]
t = '\n'.join(lines); assert nre == 8, 'expected eight re-quotes, made %d' % nre

t = sub(t, "smaller than the papers' jumps because the UIP loading is the reference's calibrated 0.0185",
        "smaller than the papers' jumps because the UIP loading is the reference's calibrated 0.0185 [superseded 2026-11-25, row EU, line 94: in deviations "
        "from the no-shock path the UIP leg now prices the REAL rate-gap spread at 1.0 of its discounted expected sum (loading 0.028125); the real rate "
        "appreciates 0.96 % in MCE and 1.08 % in HY after +100 bp] [superseded]", 'line 18 note (UIP loading)')
i93 = t.index('\n93. '); j93 = t.index('\n', i93 + 1)
t = t[:j93] + (' [ROW EU, line 94, §1.-1208, 2026-11-25: the integral now reads the RULE\'s rate (the policy rule without its residual), the hard-coded jump '
               '(au_em_b) is zero and the gap law carries an explicit expectation of the real rate-gap spread. The policy-shock numbers on this line (real '
               'exchange rate, GDP, CPI, imports, exports, unemployment, the ten-year tail, net foreign assets after a rate rise) are [superseded]; the '
               'permanent-shock closure and the external balance after a permanent commodity rise are unchanged]') + t[j93:]

L94 = (
"94. The exchange rate's expectation is explicit, and the closure reads the rule's rate (row EU; programme SW, "
"research/model_build/programmes/exchange_rate_closure_2026-11-24, stages/S4.md; register §1.-1207 and §1.-1208; ruling R475, the principal, 2026-11-25: "
"\"1. use 1.0; 2. real spread for a real exchange rate (unless you disagree), 3. once 1, 2 done move onto landing\"; R476, the same night: \"push through "
"all remaining batteries and do the full landing when ready\"), on the LIGHT record EUL1 (joint 23fbb13836c9; converges in R0, MCE and HY; fresh launch "
"calibration, Check RC PASS). PROVISIONAL and reversible. "
"WHY. Row EM (line 93) copied EMMA's backward equation. Its level term read the REALISED policy rate, and an integral returns to zero only when the "
"cumulated sum of what it reads is zero, so a policy shock (the rule's residual, or a scenario's rate path) had to be repaid by an equal cumulated easing: "
"after a one-quarter +100 bp the real exchange rate was still 1.1 % appreciated at ten years, the price level ended 1.27 % lower for good, imports rose and "
"net foreign assets fell 9.8 % of quarterly GDP at thirty years, whatever the size of the coefficients (smaller ones stretched the same repayment over "
"more decades; register §1.-1207). Its jump coefficient, 3 quarters of spread, is a hard-coded expectation for EMMA's own policy rule (smoothing 0.7; ours "
"0.92) [inferred]. And the integral used no expectation in any regime. "
"THE ROW, THREE PARTS. (a) The closure reads the RULE's rate: AU_I_SYS is the policy rule's own equation without its residual, and the spread AU_SPR reads "
"it (au_em_s 1). For every shock that does not move the rule's residual the two rates deviate alike, so the long-run closure of line 93 is unchanged. "
"(b) The hard-coded jump goes (au_em_b 0; 3.0 before [superseded]). (c) UIP with an explicit expectation of the REAL rate-gap spread: the gap law gains "
"-au_ru_on*100*(AU_RUX - X_AU_RUREF), with AU_RUX = (au_ru_k - au_s_uip)*AU_PV_I_UIP - au_ru_k*AU_PV_PID and au_ru_k = (1 - au_s_rho)/(1 - 0.92)/100, "
"DERIVED: 1.0 of the discounted expected sum. AU_PV_I_UIP is the model's existing discounted (0.92) expectation of the policy-rate gap spread; AU_PV_PID is "
"the same for the inflation-gap differential, ex-ante (home less US, a quarter ahead). In R0 both are the belief layer's forecasts: AU_PV_PID's "
"coefficients come from the reference's belief companion by the construction that minted the existing literal (a scratch build; its control reproduced "
"the stored AU_PV_I_UIP literal to 12 digits). In MCE and HY both are model-consistent forward recursions; the inflation gap there is the gap to the "
"TARGET, the object the policy-rate gap is net of. The increment is in GAP form: history, the gap law's estimated momentum (0.2093, t 2.85, unchanged) and "
"the no-shock path are unchanged, and the momentum stays the estimate made at the ported loading. "
"EFFECTS. Class table against EML3: 16 sign changes and 61 moves of 624 cells, 0 lost, 0 gained; D2' PASS. PER +100 BP (R0 / MCE / HY; EML3 in "
"brackets): the real exchange rate -0.88 / -0.96 / -1.08 % (-2.32 / -1.92 / -2.17; -0.55 / -0.54 / -0.60 on ABL1, before row EM), inside the class band "
"-0.40..-2.4; GDP -0.31 / -0.35 / -0.34 % (-0.52 / -0.42 / -0.48); consumption -0.24 / -0.29 / -0.26; business investment -1.22 / -1.33 / -1.40; dwellings "
"-0.95 / -0.91 / -0.95; IMPORTS FALL AGAIN, -0.44 / -0.51 / -0.56 % (+0.26 / +0.24 / +0.29), so the cutover package's wall C1 holds with imports counted "
"(the exclusion of ruling R474 no longer binds; it is kept until ruled); exports -0.09 / +0.09 / -0.11 % (in MCE the largest move is a late rise at Q29, "
"under the class band's nearer edge 0.16 and not a kill); unemployment +0.10 / +0.21 / +0.12 pp (+0.18 / +0.28 / +0.17); CPI year-ended -0.18 / -0.23 / "
"-0.20 pp (-0.35 / -0.40 / -0.33), back INSIDE the RBA comparator band -0.10..-0.25 in all three regimes; the 10-year yield +0.21 / +0.26 / +0.26 pp "
"(+0.21 / +0.09 / +0.12). The three regimes agree on the policy shock. In R0 after a one-quarter +100 bp the real rate is back by about Q14 and overshoots "
"+0.4 % around Q20 (the closure depreciates while the slack the tightening made is open), the price level returns to its path and net foreign assets "
"stay within 2.3 % of quarterly GDP (read on the nominal-spread prototypes of the same closure in the dev workspace, stages/S4.md sections 6 and 8; on "
"this record the long-run mini has net foreign assets +0.71 % at Q200, -8.84 on EML3). "
"⚠ OTHER SHOCKS: the UIP leg at the real spread moves the real exchange rate more on demand and cost shocks. After a cost-push shock it appreciates -0.79 / "
"-0.92 / -1.05 % (-0.79 / -0.55 / -0.65): once the price jump is past, the ex-ante real rate is higher. These are the two class signs ruling R472 accepted "
"(MCE and HY; D3 prints them as newly lost again, and they are the only two), now LARGER. After a consumption shock -0.90 / -0.96 / -0.95 % (-0.87 / -0.76 / "
"-0.77); after public spending -1.54 / -1.24 / -1.58 % (-1.47 / -1.03 / -1.32). After a term-premium shock the MCE real rate's largest move is now a "
"depreciation (+0.30 %, -0.25 before) and MCE CPI year-ended +0.07 pp (-0.07): changes in which of two lobes is larger, not class cells. After a "
"trend-inflation belief shock the MCE policy rate is positive again (+0.09, as on ABL1). The permanent commodity arm is unchanged to 0.02 (HY CPI "
"year-ended reads -0.148 where it read +0.147: two lobes of equal size). "
"LONG-RUN ROWS, R0, eighteen arms: 77 rows not passing at Q200 (87 on EML3, 42 on ABL1); 9 failing at Q400 (11; 5): the five standing non-mining capital "
"rows, exports on the global efficiency arm at 1.050 (tolerance 0.05) and net foreign assets after an exchange-rate, a NAIRU and a term-premium shock "
"(+0.22, -0.30, -0.13 % of quarterly GDP; tolerance 0.05; the stock's dilution is slow). After a permanent +10 % commodity rise at Q400 the unemployment "
"gap is +0.0002 pp and ⚠ net foreign assets are -24.4 % of quarterly GDP and still moving, as on EML3: this row does not touch the external balance "
"(not ruled). THE FORWARD WALLS (run stamp 2026-11-25 22:59:15): W1, W2 and W3e TRUE; W3e WARN under R462 on mining investment 0.99617 and the price "
"host 0.99762. Light battery: D1 PASS, D2' PASS, D3 only R472's two cells. Pilot: the replication wall and the cutover package pass. "
"STATED LIMITS. The momentum estimate is conditional on the ported UIP loading (a block-level re-estimation is owed if the form is kept). The US "
"inflation leg of the R0 forecast is the reference's (the correction row UIP made for the live US rule is not made on it). The discount 0.92 is the "
"reference's. In a scenario that pins the policy-rate path through the rule's residual, the closure does not read the pinned deviation (the UIP leg does). "
"One light battery: long-run rows in R0 only; the forward walls run alone; HY's class table read, its walls not separately run. Way back: delete the ROW "
"EU block and its history lines in auspac/model/apply_review_rows.m (the harness lines are inert without the row), then a pilot, a launch "
"recalibration and a light battery: the model is then row EM as landed on EML3.\n")
assert t.endswith('\n'); t += L94; wr(D, t)

p = 'auspac/aux/guard_sweep_allow.txt'; s = rd(p)
wr(p, sub(s, "(50 disclosure lines against 93 since EML3, register §1.-1206)", "(50 disclosure lines against 94 since EUL1, register §1.-1208)", 'allow row'))
p = 'auspac/README_BUILD_HISTORY.md'; s = rd(p)
wr(p, sub(s, "parity-1 business inv **74.07 %** (EML3, joint 426d9158728e, 2026-11-25, register §1.-1206: row EM, the spread integral in the equilibrium real "
             "exchange rate and NFA in the private-net-worth aggregate), [superseded] 59.41 %",
          "parity-1 business inv **58.41 %** (EUL1, joint 23fbb13836c9, 2026-11-25, register §1.-1208: row EU, the closure on the rule's rate and the explicit "
          "real-rate UIP expectation), [superseded] 74.07 % (EML3, joint 426d9158728e, 2026-11-25, register §1.-1206: row EM, the spread integral in the "
          "equilibrium real exchange rate and NFA in the private-net-worth aggregate), [superseded] 59.41 %", 'README quote'))
print('EU paperwork 1: %d Check DN re-quotes, notes on lines 18 and 93, line 94, allow row, README quote written' % nre)
