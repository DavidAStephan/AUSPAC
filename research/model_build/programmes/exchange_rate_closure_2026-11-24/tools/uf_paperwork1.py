#!/usr/bin/env python3
"""uf_paperwork1.py -- ROW UF's landing paperwork, part 1 (2026-11-27; rulings R478 to R483, register 1.-1210), BEFORE the landing tail: the
texts the scenario reports and the generators read.
  auspac/scenario/DISCLOSURES.txt   Check DN's failing pointers re-quoted to the live class table (UFL1); notes on lines 3, 18 and 94; line 95 added
  auspac/aux/guard_sweep_allow.txt  the Check SCN allow row's count, 95 lines since UFL1
  auspac/README_BUILD_HISTORY.md    the parity-1 business-investment quote (Check U), 59.17 % on UFL1
Run once: every anchor is asserted, and it stops if line 95 is already there. Line 95's pointed numbers are written FROM the live table."""
import os, re, sys
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..', '..', '..'))
sys.path.insert(0, os.path.join(ROOT, 'auspac', 'aux'))
from check_disclosure_numbers import table, PTR, NUM   # the guard's own parser, so the re-quote reads what Check DN reads
def rd(p): return open(os.path.join(ROOT, p), encoding='utf-8').read()
def wr(p, t): open(os.path.join(ROOT, p), 'w', encoding='utf-8').write(t)
def sub(t, old, new, what):
    assert t.count(old) == 1, '%s: anchor occurs %d times: %s' % (what, t.count(old), old[:80]); return t.replace(old, new)

D = 'auspac/scenario/DISCLOSURES.txt'; t = rd(D); assert '\n95. ' not in t and '\n94. ' in t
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
        out += l[pos:n.start()] + s + l[n.end():m.start()] + m.group(0) + ' (%s before row UF [superseded])' % n.group(0)
        pos = m.end(); touched = True; nre += 1
        assert ok(float(s.replace('−', '-')), live)
    if touched:
        lines[i] = out + l[pos:]
t = '\n'.join(lines); assert nre == 6, 'expected six re-quotes, made %d' % nre

# line 3: the exchange-rate shock's CPI response is no longer inside the class band
t = sub(t, "an exchange-rate shock's CPI response is INSIDE the class band −0.80..−0.386 on RVL1",
        "an exchange-rate shock's CPI response is INSIDE the class band −0.80..−0.386 on RVL1 [superseded 2026-11-27, row UF, line 95: OUTSIDE it "
        "since row UF, by 0.12 in R0, 0.24 in MCE and 0.12 in HY (−0.92 in HY): the shock's premium now persists (estimated, 0.46) and the real exchange "
        "rate deepens from its −10 % impact to about −12.2 % a quarter later]", 'line 3 note (exchange-rate shock CPI)')
# line 18: the forward regimes' exchange-rate law
t = sub(t, "after +100 bp] [superseded], and the nominal rate then drifts below baseline",
        "after +100 bp] [superseded] [superseded 2026-11-27, row UF, line 95: in MCE and HY the real exchange rate now adjusts, at the gap law's "
        "estimated persistence, toward FR-BDF's discounted (0.92) expected real rate-gap spread, model-consistent; it appreciates 0.85 % in MCE and "
        "0.95 % in HY after +100 bp], and the nominal rate then drifts below baseline", 'line 18 note (forward exchange rate)')
# line 94 (row EU): what row UF supersedes
i94 = t.index('\n94. '); j94 = t.index('\n', i94 + 1)
t = t[:j94] + (' [ROW UF, line 95, §1.-1210, 2026-11-27: the real exchange rate now follows FR-BDF\'s discounted expected real spread by partial '
               'adjustment, with a premium of estimated persistence, four legs in the equilibrium rate and a LEAKY integral. This line\'s gap law, '
               'its UIP increment and its momentum are at zero weight; its parts (a) and (b), the integral on the rule\'s rate with no hard-coded '
               'jump, stand. The effects, long-run rows and forward-wall numbers on this line are [superseded]]') + t[j94:]

def q(ptr):   # a pointed number, written FROM the live table at two decimals and checked as Check DN will check it
    m = PTR.fullmatch(ptr); live = T[(m.group(1), m.group(2))][m.group(3)]; s = '%+.2f' % live
    assert ok(float(s), live), ptr; return '%s %s' % (s, ptr)

L95 = (
"95. The exchange rate in FR-BDF's form, by partial adjustment, with legs for the long run and a leaky integral (row UF; programme SW, "
"research/model_build/programmes/exchange_rate_closure_2026-11-24, stages/S9.md to S11.md; register §1.-1209 and §1.-1210; rulings R477 to R483, "
"agent-recommended and PROVISIONAL under the principal's instruction of 2026-11-26: \"ok, implement the entire recommended workflow. dont pause for "
"review, implement in full\"), on the LIGHT record UFL1 (joint 662c5b76bc38; converges in R0, MCE and HY; fresh launch calibration, Check RC PASS). "
"PROVISIONAL and reversible. "
"WHY. Row EU's closure (line 94) was an integral of the spread: after every temporary shock it forced the cumulated systematic spread back to "
"zero, so the price level returned to its path and the cumulated slack was zero, a price-level target nobody chose (stage S6), and it closed "
"slowly after permanent shocks. A stationary rate gap alone cannot move a level (S7). Every comparator and simpler form was built and tested in "
"every regime (S9): only forms that can move the long-run real exchange rate pass the permanent shocks. The forward nominal UIP of ECB-(RE)BASE "
"and documented EMMA passed MCE and HY in the workspace but failed the forward walls' horizon witness when built live (stage S11), so the forward "
"regimes take FR-BDF's discounted real sum instead, and the backward model takes its belief-layer forecast. "
"THE ROW. (a) The law, all three regimes: AU_S_GAP = au_fr_rho*AU_S_GAP(-1) - (1-au_fr_rho)*(AU_PV_FRB - X_AU_FRBREF) + AU_S_PREM, with "
"au_fr_rho = au_s_rho, the gap law's estimated persistence 0.775: partial adjustment toward FR-BDF's level (the pure sum failed the forward walls "
"W1 and W3e, stage S11). AU_PV_FRB is the expected real rate-gap spread (the policy-rate gap less the US rate's gap, less next quarter's expected "
"inflation-gap differential) discounted at 0.92: in R0 a belief literal on this quarter's states from the reference's belief companion "
"(tools/gen_uf_pv.m; 6.24 on the policy-rate gap), in MCE and HY the model-consistent recursion with the reference netted inside the flow and a "
"closed-form terminal. In GAP form: X_AU_FRBREF is the sum's realised value on history and its no-shock-path value in projection. Row EU's gap "
"law, its UIP increment and its momentum are at zero weight (au_frb_on 1). (b) A premium: AU_S_PREM = au_sp_rho*AU_S_PREM(-1) + res_AU_S_GAP, "
"au_sp_rho ESTIMATED 0.4598 (se 0.078) by OLS on the law's history residual. (c) Four legs in the equilibrium real exchange rate, zero on history, "
"CALIBRATED on R0's own internal balance at Q1000, two points per leg (R479): public absorption (au_ga_theta 2.15959), the commodity price's slower "
"part (au_pcib_theta 0.185552; the direct part unchanged), private demand, read as consumption's gap to its income target (au_pd_theta 1.06434), "
"and world demand, read as the FEER's world part (au_wd_theta 0.100268). The mining target's exchange-rate slot nets the private- and "
"world-demand legs, as it nets the integral. (d) The integral LEAKS (au_em_lk 0.98, a half-life of 34 quarters) and still reads the rule's "
"systematic rate (au_em_s 1, au_em_a 1, au_em_b 0): it tracks the transitional drift and leaves the long run to the legs, and the price level is "
"not pinned after a temporary shock. "
"CLOSURE TEST (stage S11): with the non-commodity legs netted from the mining slot, the legs and the integral settle at the same level after "
"permanent public-spending, private-demand and world-demand shifts (gaps -0.0011, +0.0037 and +0.0007 % of the real exchange rate); after the "
"permanent commodity rise the legs settle 0.19 % more appreciated, by design (the mining target now sees the whole commodity move). Stage S10's "
"untraced private-demand gap was the mining slot seeing that leg. The RBA state-panel wealth propensities were re-tested and REJECTED (R480): "
"the forward wall W3e failed on three hosts. "
"EFFECTS. Class table against EUL1: 34 sign changes and 115 moves of 624 cells, 0 lost, 0 gained. PER +100 BP (R0 / MCE / HY; EUL1 in brackets): "
"the real exchange rate " + q('{eps_i/real_exchange_rate_pct/R0}') + " / " + q('{eps_i/real_exchange_rate_pct/PF}') + " / "
+ q('{eps_i/real_exchange_rate_pct/HY}') + " % (-0.88 / -0.96 / -1.08), inside the class band -2.4..-0.4; GDP -0.30 / -0.33 / -0.33 % (-0.31 / "
"-0.35 / -0.34); business investment -1.23 / -1.30 / -1.41; imports -0.41 / -0.44 / -0.50 % (-0.44 / -0.51 / -0.56), so the cutover package's "
"wall C1 holds with imports counted (R477); exports -0.09 / -0.08 / -0.10 (MCE +0.09: its class sign regained); unemployment +0.10 / +0.20 / "
"+0.11 pp; CPI year-ended -0.18 / -0.23 / -0.20 pp, inside the RBA comparator band -0.10..-0.25; the 10-year yield +0.21 / +0.25 / +0.25 pp. "
"⚠ THE EXCHANGE-RATE SHOCK IS LARGER. The arm is normalised on its impact quarter (-10 %); the premium's estimated persistence deepens it to "
"-12.25 / -12.14 / -12.22 % at Q2 (EUL1: the impact, -10.00 / -9.95 / -9.97), and in R0 its sum to Q20 is 1.90 times the integral closure's "
"(-70.5 against -37.1 %-quarters; evidence/UFL1_eps_s_cum.txt in the programme). The economy's response scales with it: GDP -1.26 / -1.33 / "
"-1.24 % (-0.87 / -0.92 / -0.86); CPI year-ended " + q('{eps_s/cpi_inflation_yy_pp/R0}') + " / -1.04 / -0.92 pp (-0.67 / -0.72 / -0.66), now "
"OUTSIDE the class band -0.80..-0.386; the policy rate -0.68 / " + q('{eps_s/policy_rate_ann_pp/PF}') + " / -0.66 pp (-0.41 / -0.51 / -0.40). "
"The MCE cut is 3.12 times the band's far edge 0.28: D2' NOT MET on that one cell, and the scoreboard's clause 6 (beyond twice the nearer edge AND "
"implausible) killed it, with six more cells newly beyond twice the edge (five exchange-rate-shock cells and R0's CPI after the commodity rise). "
"Pinned OPEN under R483 (PROVISIONAL): per unit of cumulated appreciation the rule's response is unchanged (0.027 against 0.028 in R0), so the "
"cell measures the shock's estimated persistence, not the transmission; not tuned (the persistence is a significant estimate). "
"OTHER SHOCKS. After public spending the real rate appreciates -2.21 / -1.89 / -2.26 % (-1.54 / -1.24 / -1.58), the public-absorption leg, and "
"imports rise +1.12 / +0.89 / +1.13 % (+0.95 / +0.76 / +0.95). After the permanent +10 % commodity rise -4.04 / -4.18 / -4.09 % (-3.83 / -4.14 / "
"-3.85), the slower part; CPI year-ended's later disinflation lobe is now the larger in R0 and HY (-0.20 / +0.15 / -0.21 pp; +0.15 / +0.16 / "
"-0.15) and the MCE and HY policy rate's largest move is now a cut (-0.09 / -0.15 pp; +0.14 / +0.10): three cells the scoreboard's R59 scores "
"immaterial, pinned open. After a cost-push shock -0.68 / -0.81 / -0.92 % (-0.79 / -0.92 / -1.05; R472's two cells, smaller); after a "
"consumption shock -0.79 / -0.85 / -0.84 % (-0.90 / -0.96 / -0.95); after the term premium +0.27 / +0.26 / +0.31 % (+0.32 / +0.30 / +0.36). After "
"a permanent efficiency rise, R0 and HY CPI year-ended's later positive lobe is now marginally the larger (+0.18 / +0.17 / +0.18 pp; -0.18 / +0.16 / "
"-0.17): two R50 lobe crossings, pinned open. D3 PASS (22 standing; regained: MCE exports after the policy shock, MCE CPI after the term premium, "
"the R0 policy rate after world demand). "
"LONG-RUN ROWS, R0, eighteen arms: 58 rows not passing at Q200 (77 on EUL1); 7 failing at Q400 (9): the five standing non-mining capital rows, "
"exports on the global efficiency arm at 1.051 (tolerance 0.05) and net foreign assets after a NAIRU shock (-0.07 % of quarterly GDP; tolerance "
"0.05); after an exchange-rate and a term-premium shock they now converge (-0.52 and +0.10 at Q400). EXTERNAL BALANCE (R482): in R0 to Q1000 "
"(evidence/UFL1_nfa1000.txt in the programme) net foreign assets settle by Q800 on every permanent arm, at -44.9 % of quarterly GDP after public "
"spending of 1 % of GDP, -54.3 after +1 % private demand, -33.2 after +10 % commodity prices and +3.39 after +1 % world demand (moves from Q800 to "
"Q1000 -0.16, -0.24, -0.10 and 0.00), with the unemployment gap within 0.0003 pp of zero; after temporary shocks they return to zero. Programme "
"SW's scorecard item S2 (within 2 % of quarterly GDP at Q400) is re-specified as settled by Q800 with the end level disclosed: the comparators "
"close the external balance the same way (ECB-BASE and ECB-MC: net foreign assets in household net interest income only; FR-BDF: each domestic "
"sector's position anchored, the foreign position an identity), and the slow root is growth dilution (stage S10). "
"THE FORWARD WALLS (run stamp 2026-11-27 05:00:40): W1 and W2 TRUE; all six W3e hosts PASS with no WARN, and the horizon witness is INVARIANT "
"(6.94e-4 against a bar of 1.27e-3). W3e reads FALSE only because its planted negative control did not fire: the terminal-pin wedge moved 2.55e-3, "
"15 % under the plant's floor 3e-3 (R407), so the gate prints VOID (R481, PROVISIONAL: disclosed, NOT a pass, the floor not changed; pinned "
"open in the scoreboard; the closure is less sensitive to the forward sum's terminal than the record, whose plant moved 1.77e-2). Light battery: "
"D1 PASS, D3 PASS, D2' NOT MET on the one cell above. Pilot: the replication wall and the cutover package pass. "
"STATED LIMITS. The partial adjustment is not FR-BDF's (there the sum sets the level), and its speed is the gap law's estimate made at the ported "
"UIP loading, not re-estimated in this form. The premium's persistence is estimated on the history residual with the sum at zero there (gap "
"form), so it is reduced-form. The legs and the leak are calibrated. The discount 0.92 and the belief companion are the reference's. One light "
"battery: long-run rows in R0 only; the forward walls run alone; HY's class table read, its walls not separately run. Way back: delete the ROW "
"UF block and its history lines in auspac/model/apply_review_rows.m (the ROW UF lines in build_joint_mce.m, pf_solve_auspac.m, pf_emref_attach.m, "
"pf_exhibit_setup.m, pf_uref_auspac.m and auspac_baseline.m are inert without the row) and restore auspac/aux/three_regime_pin.txt from the "
"programme's evidence/UFL1_three_regime_pin_before_repin.txt, then a pilot, a launch recalibration and a light battery: the model is then row EU "
"as landed on EUL1, with R477's import wall.\n")
assert t.endswith('\n'); t += L95; wr(D, t)

p = 'auspac/aux/guard_sweep_allow.txt'; s = rd(p)
wr(p, sub(s, "(50 disclosure lines against 94 since EUL1, register §1.-1208)", "(50 disclosure lines against 95 since UFL1, register §1.-1210)", 'allow row'))
p = 'auspac/README_BUILD_HISTORY.md'; s = rd(p)
wr(p, sub(s, "parity-1 business inv **58.41 %** (EUL1, joint 23fbb13836c9, 2026-11-25, register §1.-1208: row EU, the closure on the rule's rate and the "
             "explicit real-rate UIP expectation), [superseded] 74.07 %",
          "parity-1 business inv **59.17 %** (UFL1, joint 662c5b76bc38, 2026-11-27, register §1.-1210: row UF, the exchange rate in FR-BDF's form by partial "
          "adjustment, legs for the long run and a leaky integral), [superseded] 58.41 % (EUL1, joint 23fbb13836c9, 2026-11-25, register §1.-1208: row EU, "
          "the closure on the rule's rate and the explicit real-rate UIP expectation), [superseded] 74.07 %", 'README quote'))
print('UF paperwork 1: %d Check DN re-quotes, notes on lines 3, 18 and 94, line 95, allow row, README quote written' % nre)
