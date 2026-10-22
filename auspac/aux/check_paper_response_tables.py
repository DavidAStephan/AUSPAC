#!/usr/bin/env python3
"""check_paper_response_tables.py -- CHECK S10T (ROW SP.M5, register §1.-951): two RDP response tables were TYPED -- Section 10's policy, fiscal and
term-premium peaks (S10_fiscal_monetary.tex, tab:dd_fiscal_monetary_responses) and Section 11's monetary extremum-and-quarter table
(S11_properties.tex, tab:properties_dd_monetary). The first was sourced to "a class-table run of
2026-10-15", and no guard read it -- it was found a vintage stale at SP.M5 (the term-premium rows −0.12 / −1.09 against a live −0.04 / −0.44).
Now their R0 / MCE / HY cells (and S11's quarters) are GENERATED from auspac/probes/class_table_report.txt through check_three_regime.parse_table (the scoreboard's own
parser, so a table and D2 cannot disagree about a cell), and so is S10's source-line run stamp.
  default : regenerate in memory and FAIL if the .tex differs (wired into auspac/aux/run_guard_sweep.sh)
  --write : rewrite the tables' value cells and the stamp in place
The class-band column is NOT generated (the paper's rounded rendering of class_bands.txt v2; bands do not move with the model) -- stated, not hidden."""
import os, re, sys
HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.abspath(os.path.join(HERE, '..', '..'))
sys.path.insert(0, HERE)
import check_three_regime as C  # noqa: E402
TEX = os.path.join(REPO, 'documentation', 'rdp', 'sections', 'S10_fiscal_monetary.tex')
REP = os.path.join(REPO, 'auspac', 'probes', 'class_table_report.txt')
LEG = {'GDP (\\%)': 'gdp_pct', 'Unemployment rate (pp)': 'unemployment_rate_pp', 'CPI inflation, year-ended (pp)': 'cpi_inflation_yy_pp',
       'Ten-year yield (pp)': 'i10y_ann_pp', 'Real exchange rate (\\%)': 'real_exchange_rate_pct', 'Consumption (\\%)': 'consumption_pct',
       'Business investment (\\%)': 'business_investment_pct', 'Policy rate, annual (pp)': 'policy_rate_ann_pp'}
BLOCK = {'Policy rate $+100$\\,bp for one quarter': 'eps_i', 'Government consumption $+1$ per cent of GDP': 'eps_g', 'Term premium $+100$\\,bp': 'eps_tp'}
def build(tex, rep):
    cells = C.parse_table(rep)
    stamp = re.search(r'^run stamp: (\d{4}-\d{2}-\d{2})', rep, re.M)
    assert stamp, 'CHECK S10T: no run stamp in the class table report'
    i0 = tex.index('\\label{tab:dd_fiscal_monetary_responses}'); i1 = tex.index('\\end{table}', i0)
    body = tex[i0:i1]; out = []; shock = None; n = 0
    for line in body.split('\n'):
        m = re.match(r'\\multicolumn\{5\}\{l\}\{\\emph\{(.*)\}\} \\\\$', line)
        if m:
            shock = BLOCK[m.group(1)]; out.append(line); continue
        m = re.match(r'^(.*?) & (.*?) & \$[^$]*\$ & \$[^$]*\$ & \$[^$]*\$ \\\\$', line)
        if m and shock and m.group(1) in LEG:
            c = cells[(shock, LEG[m.group(1)])]
            v = [c[k][0] for k in ('R0', 'PF', 'HY')]
            assert all(x is not None for x in v), 'CHECK S10T: %s/%s has an absent regime' % (shock, LEG[m.group(1)])
            out.append('%s & %s & $%+.2f$ & $%+.2f$ & $%+.2f$ \\\\' % (m.group(1), m.group(2), *v)); n += 1; continue
        out.append(re.sub(r'run of \d{4}-\d{2}-\d{2}\.', 'run of %s.' % stamp.group(1), line))
    return tex[:i0] + '\n'.join(out) + tex[i1:], n
S11 = os.path.join(REPO, 'documentation', 'rdp', 'sections', 'S11_properties.tex')
LEG11 = {'GDP (\\%)': 'gdp_pct', 'Consumption (\\%)': 'consumption_pct', 'Business investment (\\%)': 'business_investment_pct',
         'Dwelling investment (\\%)': 'dwelling_investment_pct', 'Exports (\\%)': 'exports_pct', 'Imports (\\%)': 'imports_pct',
         'Unemployment rate (pp)': 'unemployment_rate_pp', 'CPI inflation, year-ended (pp)': 'cpi_inflation_yy_pp',
         'Real exchange rate (\\%, $-$ = appreciation)': 'real_exchange_rate_pct', 'Ten-year rate (pp ann.)': 'i10y_ann_pp'}
def build11(tex, rep):
    cells = C.parse_table(rep)
    i0 = tex.index('\\label{tab:properties_dd_monetary}'); i1 = tex.index('\\end{table}', i0)
    out = []; n = 0
    for line in tex[i0:i1].split('\n'):
        m = re.match(r'^(.*?) & (.*?) & \$[^$]*\$ \(Q\d+\) & \$[^$]*\$ \(Q\d+\) & \$[^$]*\$ \(Q\d+\) \\\\$', line)
        if m and m.group(1) in LEG11:
            c = cells[('eps_i', LEG11[m.group(1)])]
            v = [(c[k][0], c['q'][k]) for k in ('R0', 'PF', 'HY')]
            assert all(x[0] is not None and x[1] is not None for x in v), 'CHECK S10T: eps_i/%s has an absent regime' % LEG11[m.group(1)]
            out.append('%s & %s & $%+.2f$ (Q%d) & $%+.2f$ (Q%d) & $%+.2f$ (Q%d) \\\\' % (m.group(1), m.group(2), v[0][0], v[0][1], v[1][0], v[1][1], v[2][0], v[2][1])); n += 1
        else:
            out.append(line)
    return tex[:i0] + '\n'.join(out) + tex[i1:], n
rep = open(REP, encoding='utf-8').read()
tex = open(TEX, encoding='utf-8').read(); new, n = build(tex, rep)
t11 = open(S11, encoding='utf-8').read(); new11, n11 = build11(t11, rep)
if '--write' in sys.argv:
    open(TEX, 'w', encoding='utf-8').write(new); open(S11, 'w', encoding='utf-8').write(new11)
    print('CHECK S10T: WROTE %d + %d rows from the class table' % (n, n11))
elif new == tex and new11 == t11:
    print('CHECK S10T (paper response tables): PASS -- S10 %d rows and S11 %d rows regenerate byte-identically from the live class table' % (n, n11))
else:
    stale = [os.path.relpath(p, REPO) for p, a, b in ((TEX, new, tex), (S11, new11, t11)) if a != b]
    print('CHECK S10T (paper response tables): FAIL -- STALE: %s differ(s) from a regeneration off the live class table; run with --write' % ', '.join(stale)); sys.exit(1)
