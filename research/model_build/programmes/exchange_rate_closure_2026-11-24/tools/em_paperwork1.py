#!/usr/bin/env python3
"""em_paperwork1.py -- ROW EM's landing paperwork, part 1 (2026-11-25; rulings R471-R474, register 1.-1206), BEFORE the EXAMPLE re-run:
the texts the scenario reports and the generators read.
  auspac/scenario/DISCLOSURES.txt   Check DN's eleven pointers re-quoted to the live class table (EML3); notes on lines 70 and 92 (what row EM
                                    supersedes); line 93 added (the row)
  auspac/aux/guard_sweep_allow.txt  the Check SCN allow row's count, 93 lines since EML3
Run once: every anchor is asserted, and it stops if line 93 is already there."""
import os, re, sys
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..', '..', '..'))
sys.path.insert(0, os.path.join(ROOT, 'auspac', 'aux'))
from check_disclosure_numbers import table, PTR, NUM   # the guard's own parser, so the re-quote reads what Check DN reads
def rd(p): return open(os.path.join(ROOT, p), encoding='utf-8').read()
def wr(p, t): open(os.path.join(ROOT, p), 'w', encoding='utf-8').write(t)
def sub(t, old, new, what):
    assert t.count(old) == 1, '%s: anchor occurs %d times: %s' % (what, t.count(old), old[:80]); return t.replace(old, new)

D = 'auspac/scenario/DISCLOSURES.txt'; t = rd(D); assert '\n93. ' not in t
T = table(rd('auspac/probes/class_table_report.txt'))
ok = lambda q, v: abs(q - v) <= 0.0051 + 0.02 * abs(v)   # Check DN's S2

# ---------------------------------------------------------------- Check DN: re-quote each failing pointer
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
        mid = re.sub(r'\bon [A-Z][A-Z0-9]*\d\b', 'on EML3', l[n.end():m.start()])
        out += l[pos:n.start()] + s + mid + m.group(0) + ' (%s before row EM [superseded])' % n.group(0)
        pos = m.end(); touched = True; nre += 1
        assert ok(float(s.replace('−', '-')), live)
    if touched:
        lines[i] = out + l[pos:]
t = '\n'.join(lines); assert nre == 11, 'expected eleven re-quotes, made %d' % nre

# ---------------------------------------------------------------- notes on the lines row EM supersedes
i70 = t.index('\n70. '); j70 = t.index('\n', i70 + 1)
t = t[:j70] + (' [ROW EM, line 93, §1.-1206, 2026-11-25: the public-absorption part is ZERO (au_ga_theta 0); the spread integral closes the '
               'sustained-public-spending arm by itself; values on this line are [superseded]]') + t[j70:]
i92 = t.index('\n92. '); j92 = t.index('\n', i92 + 1)
t = t[:j92] + (' [ROW EM, line 93, §1.-1206, 2026-11-25: the slower commodity part is ZERO (au_pcib_theta 0) and the spread integral closes the '
               'permanent-commodity arm; the R0 unemployment gap after it is +0.0002 pp at Q400. ⚠ Net foreign assets after it now reach -24.4 % of '
               'quarterly GDP at Q400, still moving (-12.2 on ABL1); values on this line are [superseded]]') + t[j92:]

L93 = (
"93. The exchange-rate closure of EMMA and AUS-M (row EM; programme SW, research/model_build/programmes/exchange_rate_closure_2026-11-24, "
"stages S2N and S3E; register §1.-1206; rulings R471, the principal, 2026-11-25, \"Commit then undertake the landing\", R472, R473 and R474), on the "
"LIGHT record EML3 (joint 426d9158728e; converges in R0, MCE and HY; fresh launch calibration, Check RC PASS). PROVISIONAL and reversible. "
"WHY. The equilibrium real exchange rate was the model's only long-run clearing device and carried one calibrated leg per permanent shock (rows GA "
"and AB, lines 70 and 92), because UIP is weak here and the policy rule cannot deliver a permanent real-rate change. EMMA (Treasury) and AUS-M "
"(Murphy) instead let the exchange rate integrate the policy-rate spread and close external balance through wealth in consumption. "
"THE ROW. (a) AU_S_BAR gains AU_SEI_L, the integral of the policy-rate spread over the world rate: AU_SEI_L = AU_SEI_L(-1) - au_em_a*AU_SPR - "
"au_em_b*(AU_SPR - AU_SPR(-1)), with EMMA's coefficients au_em_a 1.0 and au_em_b 3.0 in %/q units (CALIBRATED: EMMA's). A positive spread "
"appreciates. It keeps moving until the rate is back at neutral, so it closes the unemployment and inflation gaps on every permanent demand shock "
"without a per-shock leg: rows GA and AB are set to zero (au_ga_theta and au_pcib_theta 0; their code is kept). The mining slot nets AU_SEI_L. "
"(b) The consumption target reads net foreign assets' shortfall from their anchor, AU_NFD_L, inside ONE private-net-worth aggregate (AUS-M's VMZ; "
"the principal, 2026-11-25): au_c_nfa 0.0197, the household stocks' common loading 0.0095 per unit of annual non-property income rescaled to GDP "
"(x 2.076, ABS 5206, 2026Q2; CALIBRATED); a visible /400 bridges % of quarterly GDP to a fraction of annual GDP. It REOPENS the closed "
"kappa_nfa = 0 (register §5) on the principal's word of 2026-11-24. The NFA dilution au_theta_nfa is the accounting value 0.0118. Both parts are "
"in gap form: their references are the spread and the NFA gap on the no-shock path (and the realised values on history), so the three new states "
"are zero on history and on the no-shock path; in MCE and HY the reference is the forward regime's own no-shock path with the row off "
"(auspac/model/pf_emref_attach.m), since an integral turns any regime gap into unbounded drift. "
"RULINGS. R472: the cost-push shock now APPRECIATES the real exchange rate in MCE and HY (-0.55 / -0.65 %; +0.14 / +0.15 on ABL1), two class "
"signs D3 reads as lost; ACCEPTED by the principal. R473: forward wall W3e's level-fed sanity control reads the US$ commodity component (the row "
"broke its former premise). R474: in the cutover package's wall C1 (the ruled property of §1.-56) imports are READ, not walled; the class is split "
"on their sign. "
"EFFECTS. Class table against ABL1: 46 sign changes, 126 moves of 624 cells; D2' PASS. PER +100 BP (R0 / MCE / HY; ABL1 in brackets): the real "
"exchange rate -2.32 / -1.92 / -2.17 % (-0.55 / -0.54 / -0.60), inside the class band -0.40..-2.4 near its deep end; GDP -0.52 / -0.42 / -0.48 % "
"(-0.27 / -0.27 / -0.28), about twice; business investment -1.54 / -0.97 / -1.33; consumption -0.27 / -0.23 / -0.24; exports -0.60 / -0.41 / -0.60 "
"(-0.05 / -0.06 / -0.06); unemployment +0.18 / +0.28 / +0.17 pp (+0.09 / +0.16 / +0.09); ⚠ CPI year-ended -0.35 / -0.40 / -0.33 pp (-0.15 / -0.21 / "
"-0.16), OUTSIDE the RBA comparator band -0.10..-0.25 by 0.10 / 0.15 / 0.08 (a comparator, disclosed); ⚠ IMPORTS RISE, +0.26 / +0.24 / +0.29 % "
"(-0.38 / -0.35 / -0.40): the spread integral holds the exchange rate appreciated long after the spread closes and expenditure switching outweighs "
"the demand fall (R474). On the policy-rate scenario (+100 bp for four quarters, R0) the real exchange rate is -2.9 % at its peak and still -1.4 % "
"ten years on, and GDP is -0.37 % ten years on (-0.16). AFTER A PERMANENT +10 % COMMODITY RISE: real appreciation 3.82 / 4.15 / 3.83 % (4.25); "
"consumption +0.96 / +0.96 / +0.93 %; exports +0.93 / +1.20 / +1.66 %; CPI year-ended +0.15 / +0.16 / +0.15 pp (it fell, -0.22 / -0.15 / -0.20); "
"the policy rate rises in MCE and HY (+0.14 / +0.09; it fell). After a consumption shock the exchange rate appreciates -0.87 / -0.76 / -0.77 % "
"(-0.21 / -0.25 / -0.24). The parity-1 business-investment share reads 74.07 % (59.41). "
"LONG-RUN ROWS, R0, eighteen arms: 87 rows not passing at Q200 (42 on ABL1), mostly net foreign assets and the exchange rate still converging; "
"11 at Q400 (5): the five standing non-mining capital rows, NFA tails decaying with a half-life of about 100 quarters (after a rate rise -8.8 % of "
"quarterly GDP at Q200, -2.9 at Q400), small settled offsets after a rate rise (real exchange rate +0.017 %, imports -0.012 %) and exports on the "
"global efficiency arm at 1.050 (tolerance 0.05). After the permanent commodity rise at Q400 the unemployment gap is +0.0002 pp (internal balance "
"closes) but ⚠ NET FOREIGN ASSETS ARE -24.4 % OF QUARTERLY GDP AND STILL MOVING (-22.8 at Q360; -12.2 and settled on ABL1): at the coherent "
"loading the wealth channel is too weak to hold external balance on this arm; after a permanent world-demand rise +3.2 % (+0.3). Not ruled. "
"THE FORWARD WALLS (run stamp 2026-11-25 10:00:57): W1, W2 and W3e TRUE; W2 read at T = 400 at production's window 5.5e-4; W3e WARN under R462 on "
"business investment 0.99752 and the price host 0.99762. Light battery: D1 PASS, D2' PASS, D3 only R472's two cells. Landing tail: Checks SEC, IOA "
"and CA PASS. STATED LIMITS. The household-financed part of NFA is also inside the household net-lending stock (no sector split of the foreign "
"position), so it is counted twice in the aggregate; one light battery (long-run rows in R0 only, on eighteen arms); the forward references are "
"exact at the horizon they are solved at. Way back: delete the ROW EM block of auspac/model/apply_review_rows.m (au_ga_theta 1.8, au_pcib_theta "
"0.211 return) and au_theta_nfa's row EM line in auspac/blocks/financial.m (0.025), then a pilot, a launch recalibration and a light battery; "
"pf_emref_attach is inert without the row. Values of the rows it supersedes on this line are [superseded].\n")
assert t.endswith('\n'); t += L93; wr(D, t)

p = 'auspac/aux/guard_sweep_allow.txt'; s = rd(p)
wr(p, sub(s, "(50 disclosure lines against 92 since ABL1, register §1.-1205)", "(50 disclosure lines against 93 since EML3, register §1.-1206)", 'allow row'))
print('EM paperwork 1: eleven Check DN re-quotes, notes on lines 70 and 92, line 93, allow row written')
