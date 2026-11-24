#!/usr/bin/env python3
"""rv_paperwork3.py -- BATCH RV's landing paperwork, part 3 (2026-11-23; register 1.-1203): Check DN after the landing tail. Seven disclosure
pointers on lines 3, 11 and 12 disagreed with RVL1's class table; each is re-quoted from the live table (auspac/probes/class_table_report.txt) with
the earlier number kept and marked. Check SCN S8 counts lines, so the EXAMPLE reports stay valid (S8b notes the superseded text).
Run once: every anchor is asserted."""
import os
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..', '..', '..', '..'))
D = os.path.join(ROOT, 'auspac/scenario/DISCLOSURES.txt'); t = open(D, encoding='utf-8').read()
def sub(old, new, what):
    global t
    assert t.count(old) == 1, '%s: anchor occurs %d times: %s' % (what, t.count(old), old[:80]); t = t.replace(old, new)

S = '[superseded 2026-11-23, RVL1]'
sub("−0.153 pp in R0 {eps_i/cpi_inflation_yy_pp/R0}, −0.174 in MCE {eps_i/cpi_inflation_yy_pp/PF} and −0.159 in HY {eps_i/cpi_inflation_yy_pp/HY} on the A3F4 record (programme A3's investment batch, line 83, §1.-1187: MCE and HY are past the comparator band's edge −0.157; ",
    "−0.156 pp in R0 {eps_i/cpi_inflation_yy_pp/R0}, −0.209 in MCE {eps_i/cpi_inflation_yy_pp/PF} and −0.165 in HY {eps_i/cpi_inflation_yy_pp/HY} on the RVL1 record (batch RV, line 91, §1.-1203: the steeper wage slope shows in MCE; MCE and HY are past the comparator band's edge −0.157, MCE by 0.052; "
    "−0.153 / −0.174 / −0.159 on A3F4, programme A3's investment batch, line 83, §1.-1187 " + S + "; ", 'line 3, policy rate')
sub("(+0.432 pp in R0 on A3F3 {eps_g/cpi_inflation_yy_pp/R0}, +0.392 in MCE and +0.414 in HY: all three INSIDE the class band 0.147..0.445, with the equilibrium real rate's loading on public absorption re-calibrated by its rule, line 82; ",
    "(+0.468 pp in R0 on RVL1 {eps_g/cpi_inflation_yy_pp/R0}, +0.442 in MCE and +0.445 in HY, batch RV, line 91: R0 is PAST the class band 0.147..0.445 by 0.023 and HY by 0.0004, MCE inside; "
    "+0.432 / +0.392 / +0.414 on A3F3, all three inside, with the equilibrium real rate's loading on public absorption re-calibrated by its rule, line 82 " + S + "; ", 'line 3, public spending')
sub("INSIDE the class band −0.80..−0.386 on AUL1 (−0.69 in R0 {eps_s/cpi_inflation_yy_pp/R0}, −0.71 in MCE {eps_s/cpi_inflation_yy_pp/PF}, −0.67 in HY: the market",
    "INSIDE the class band −0.80..−0.386 on RVL1 (−0.68 in R0 {eps_s/cpi_inflation_yy_pp/R0}, −0.75 in MCE {eps_s/cpi_inflation_yy_pp/PF}, −0.66 in HY, batch RV, line 91; −0.69 / −0.71 / −0.67 on AUL1 " + S + ": the market", 'line 3, exchange rate')
sub("-0.263 % in R0 {eps_i/consumption_pct/R0}, -0.246 % in MCE {eps_i/consumption_pct/PF} and -0.273 % in HY {eps_i/consumption_pct/HY} at Q10 / Q12 / Q17 on the HHL1 record (R0 read at the comparator's quarter; its own trough is at Q16) (row HH3,",
    "-0.236 % in R0 {eps_i/consumption_pct/R0}, -0.247 % in MCE {eps_i/consumption_pct/PF} and -0.244 % in HY {eps_i/consumption_pct/HY} at Q10 / Q10 / Q13 on the RVL1 record (R0 read at the comparator's quarter; its own trough is at Q13) "
    "(batch RV, line 91, §1.-1203; all three inside the band; -0.263 / -0.246 / -0.273 at Q10 / Q12 / Q17 on HHL1 " + S + ", row HH3,", 'line 11')
sub("business investment's largest move is -0.118 % at Q29 {eps_wdr/business_investment_pct/R0} and long-run consumption is +0.039 % {eps_wdr/consumption_pct/R0}, lower since batch TR",
    "business investment's largest move is -0.145 % {eps_wdr/business_investment_pct/R0} on RVL1 (read at Q41, the comparator's quarter; its own extreme is at Q33; -0.118 % at Q29 before batch RV " + S + ") "
    "and long-run consumption is +0.033 % {eps_wdr/consumption_pct/R0} (+0.039 % before batch RV " + S + "), lower since batch TR", 'line 12')
open(D, 'w', encoding='utf-8').write(t)
print('RV paperwork 3: lines 3 (three sentences), 11 and 12 re-quoted from the RVL1 class table')
