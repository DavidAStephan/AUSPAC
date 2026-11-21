#!/usr/bin/env python3
"""hh_account.py <abs folder> <out folder> -- STAGE 1 of the household framework review (specs/a3/HH_FRAMEWORK.md, 2026-11-19):
THE HOUSEHOLD ACCOUNT ON HISTORY, line for line with the ABS, every identity asserted and its residual printed.

Run as  python3 -I hh_account.py data/abs_rba/hh_accounts_jun2026 <out>   (the workbooks are downloaded data; their folder is never on the path).
Reads (June quarter 2026 releases, downloaded 2026-11-19 from abs.gov.au):
  5206020_Household_Income.xlsx  ABS 5206 Table 20, household income account, seasonally adjusted, $m
  5232033.xlsx                   ABS 5232 Table 33, household capital account, seasonally adjusted, $m
  5232034.xlsx                   ABS 5232 Table 34, financial assets and liabilities of households: stocks and net transactions, original, $m
  5232035.xlsx                   ABS 5232 Table 35, household balance sheet, original, $bn
  5232036.xlsx                   ABS 5232 Table 36, analytical measures: holding gains, errors and omissions, original, $bn
Writes hh_account_q.csv (one row a quarter, $m unless named) and HH_ACCOUNT_REPORT.txt.

THE ACCOUNT (the split the review proposes; nothing here is behaviour):
  non-property income   YNP  = compensation of employees + gross mixed income + secondary income receivable - secondary income payable
  net property income   NPI  = property income receivable - property income payable     (interest, dividends, imputed, reinvested, rent)
  dwelling surplus      GOSD = gross operating surplus of dwellings owned by persons
  disposable income     GDI  = YNP + NPI + GOSD                                          (asserted against the ABS line)
  saving                GS   = GDI - consumption ;  net saving = GS - consumption of fixed capital
  net lending           NL   = GS + net capital transfers - gross fixed capital formation - inventories - non-produced assets
  balance sheet in three parts (Muellbauer): net liquid assets NLA = currency and deposits - liabilities;
      illiquid financial assets IFA = financial assets - currency and deposits;  housing HA = residential land and dwellings.
"""
import sys, site, re, csv, os
sys.path.append(site.getusersitepackages())
import openpyxl

SRC, OUT = sys.argv[1], sys.argv[2]; os.makedirs(OUT, exist_ok=True)


def load(fn):
    """-> ({series id: {(year, quarter): value}}, [(description, type, id)]) from an ABS time-series workbook."""
    wb = openpyxl.load_workbook(os.path.join(SRC, fn), read_only=True, data_only=True)
    rows = list(wb['Index'].iter_rows(values_only=True))
    h = next(i for i, r in enumerate(rows) if r and any(isinstance(c, str) and c.strip() == 'Series ID' for c in r))
    col = {str(c).strip(): j for j, c in enumerate(rows[h]) if c}
    idx = [(str(r[col['Data Item Description']]).strip(), str(r[col['Series Type']]).strip(), str(r[col['Series ID']]).strip())
           for r in rows[h + 1:] if r and r[col['Series ID']]]
    data = {}
    for sn in [s for s in wb.sheetnames if s.startswith('Data')]:
        R = list(wb[sn].iter_rows(values_only=True))
        k = next(i for i, r in enumerate(R) if r and r[0] == 'Series ID')
        ids = R[k]
        for r in R[k + 1:]:
            if r[0] is None or not hasattr(r[0], 'year'): continue
            key = (r[0].year, (r[0].month - 1) // 3 + 1)
            for j in range(1, len(ids)):
                if ids[j] and j < len(r) and isinstance(r[j], (int, float)): data.setdefault(ids[j], {})[key] = float(r[j])
    return data, idx


def find(idx, rx, typ):
    m = [i for d, t, i in idx if t.startswith(typ) and re.search(rx, d)]
    assert len(m) == 1, 'series not unique (%d): %s [%s]' % (len(m), rx, typ)
    return m[0]


INC, _ = load('5206020_Household_Income.xlsx'); CAP, _ = load('5232033.xlsx'); FIN, FIDX = load('5232034.xlsx')
BAL, _ = load('5232035.xlsx'); ANA, _ = load('5232036.xlsx')
I = dict(COE='A2302915V', GMI='A2302914T', GOSD='A2303373F', PI_INT='A85125541J', PI_IMP='A85125542K', PI_DIV='A85125543L', PI_REINV='A85125544R',
         PI_RENT='A85125545T', PI_TOT='A2302916W', SEC_REC='A2302924W', SOC_ASSIST='A2302919C', TOT_GROSS='A2302925X', PP_INT_DW='A2302926A',
         PP_INT_CONS='A2302927C', PP_INT_UNINC='A2302928F', PP_RENT='A85125547W', PP_TOT='A2302929J', TAX='A2302931V', SEC_PAY='A2302937J',
         TOT_PAY='A2302938K', GDI='A2302939L', C='A2304037L', NS='A2302837X', CFC='A2302940W')
K = dict(K_NS='A83822524V', K_CFC='A83822379K', K_KT='A83822317C', K_GFCF='A83822330W', K_INV='A83822455A', K_NPNFA='A83822395K', K_NL='A83822402W')
B = dict(B_NFA='A83722654V', B_FA='A83722657A', B_DEP='A83722680X', B_SHARES='A83722669K', B_SUPER='A83728303A', B_LIAB='A83722670V', B_LOANS='A83722644R',
         B_NW='A83722648X', B_RLD='A83728305F', B_DURABLES='A83722666C')
A = dict(A_RHG_FA='A83722660R', A_RHG_FL='A83722672X', A_RHG_LD='A83728306J', A_NEUTRAL='A83722696T', A_EO='A83722682C', A_GDI_ORIG='A83722684J')
T_ = 'Net transactions during period ;  '; S_ = 'Amounts outstanding at end of period ;  '; TOT = ' ;  Total \\(Counterparty sectors\\)'
F = dict(F_NETPOS=find(FIDX, '^' + T_ + 'Change in/Net financial position' + TOT, 'Original'),
         F_ASSETS=find(FIDX, '^' + T_ + 'Assets ;  Total financial assets' + TOT, 'Original'),
         F_CUR=find(FIDX, '^' + T_ + 'Assets ;  Currency accepted by:' + TOT, 'Original'),
         F_DEP=find(FIDX, '^' + T_ + 'Assets ;  Deposits accepted by:' + TOT, 'Original'),
         F_LIAB=find(FIDX, '^' + T_ + 'Liabilities ;  Total financial liabilities' + TOT, 'Original'),
         S_CUR=find(FIDX, '^' + S_ + 'Assets ;  Currency accepted by:' + TOT, 'Original'),
         S_DEP=find(FIDX, '^' + S_ + 'Assets ;  Deposits accepted by:' + TOT, 'Original'),
         S_ASSETS=find(FIDX, '^' + S_ + 'Assets ;  Total financial assets' + TOT, 'Original'),
         S_LIAB=find(FIDX, '^' + S_ + 'Liabilities ;  Total financial liabilities' + TOT, 'Original'),
         F_NL=find(FIDX, '^Net lending', 'Original'), F_EO=find(FIDX, '^Net errors and omissions', 'Original'))
SRCS = [(INC, I), (CAP, K), (BAL, B), (ANA, A), (FIN, F)]
quarters = sorted(set(INC[I['GDI']]))
X = {}
for q in quarters:
    r = {}
    for D, M in SRCS:
        for n, sid in M.items(): r[n] = D.get(sid, {}).get(q)
    X[q] = r
rep = open(os.path.join(OUT, 'HH_ACCOUNT_REPORT.txt'), 'w', encoding='utf-8')


def P(s=''):
    print(s); rep.write(s + '\n')


def resid(name, f, need, unit='$m'):
    v = [(abs(f(X[q])), q) for q in quarters if all(X[q].get(k) is not None for k in need)]
    m, mq = max(v); P('  %-86s max |residual| %10.3f %s at %dQ%d over %d quarters (%dQ%d..%dQ%d)' % (name, m, unit, mq[0], mq[1], len(v), *v[0][1], *v[-1][1]))
    return m


P('THE HOUSEHOLD ACCOUNT ON HISTORY -- stage 1 of specs/a3/HH_FRAMEWORK.md. ABS June quarter 2026 releases (5206 Table 20; 5232 Tables 33-36).')
P('Income and capital accounts seasonally adjusted, $m; balance sheet and financial transactions original. Quarters %dQ%d..%dQ%d.' % (*quarters[0], *quarters[-1]))
P(); P('1. IDENTITIES (each line: the largest absolute residual on history)')
resid('income: GOS dwellings + mixed income + employees + property + secondary = total gross income', lambda r: r['GOSD'] + r['GMI'] + r['COE'] + r['PI_TOT'] + r['SEC_REC'] - r['TOT_GROSS'], ['GOSD', 'GMI', 'COE', 'PI_TOT', 'SEC_REC', 'TOT_GROSS'])
resid('income: property payable + secondary payable = total payable', lambda r: r['PP_TOT'] + r['SEC_PAY'] - r['TOT_PAY'], ['PP_TOT', 'SEC_PAY', 'TOT_PAY'])
resid('income: total gross income - total payable = gross disposable income', lambda r: r['TOT_GROSS'] - r['TOT_PAY'] - r['GDI'], ['TOT_GROSS', 'TOT_PAY', 'GDI'])
resid('use: disposable income - consumption - consumption of fixed capital = net saving', lambda r: r['GDI'] - r['C'] - r['CFC'] - r['NS'], ['GDI', 'C', 'CFC', 'NS'])
resid('THE SPLIT: non-property income + net property income + dwelling surplus = disposable income', lambda r: (r['COE'] + r['GMI'] + r['SEC_REC'] - r['SEC_PAY']) + (r['PI_TOT'] - r['PP_TOT']) + r['GOSD'] - r['GDI'], ['COE', 'GMI', 'SEC_REC', 'SEC_PAY', 'PI_TOT', 'PP_TOT', 'GOSD', 'GDI'])
resid('property receivable: interest + imputed + dividends + reinvested + rent = total', lambda r: r['PI_INT'] + r['PI_IMP'] + r['PI_DIV'] + r['PI_REINV'] + r['PI_RENT'] - r['PI_TOT'], ['PI_INT', 'PI_IMP', 'PI_DIV', 'PI_REINV', 'PI_RENT', 'PI_TOT'])
resid('property payable: interest (dwellings, consumer, unincorporated) + rent = total', lambda r: r['PP_INT_DW'] + r['PP_INT_CONS'] + r['PP_INT_UNINC'] + r['PP_RENT'] - r['PP_TOT'], ['PP_INT_DW', 'PP_INT_CONS', 'PP_INT_UNINC', 'PP_RENT', 'PP_TOT'])
resid('across publications: net saving, 5206 Table 20 against 5232 Table 33', lambda r: r['NS'] - r['K_NS'], ['NS', 'K_NS'])
resid('capital: net saving + fixed-capital consumption + capital transfers - GFCF - inventories - non-produced = net lending', lambda r: r['K_NS'] + r['K_CFC'] + r['K_KT'] - r['K_GFCF'] - r['K_INV'] - r['K_NPNFA'] - r['K_NL'], ['K_NS', 'K_CFC', 'K_KT', 'K_GFCF', 'K_INV', 'K_NPNFA', 'K_NL'])
resid('financial: transactions in assets - transactions in liabilities = change in net financial position', lambda r: r['F_ASSETS'] - r['F_LIAB'] - r['F_NETPOS'], ['F_ASSETS', 'F_LIAB', 'F_NETPOS'])
resid('financial: net lending (Table 34, original) + errors and omissions = change in net financial position', lambda r: r['F_NL'] + r['F_EO'] - r['F_NETPOS'], ['F_NL', 'F_EO', 'F_NETPOS'])
resid('balance sheet: non-financial + financial assets - liabilities = net worth', lambda r: r['B_NFA'] + r['B_FA'] - r['B_LIAB'] - r['B_NW'], ['B_NFA', 'B_FA', 'B_LIAB', 'B_NW'], '$bn')
resid('across tables: financial assets, Table 35 ($bn) against Table 34 ($m)', lambda r: r['B_FA'] - r['S_ASSETS'] / 1000, ['B_FA', 'S_ASSETS'], '$bn')
resid('across tables: liabilities, Table 35 ($bn) against Table 34 ($m)', lambda r: r['B_LIAB'] - r['S_LIAB'] / 1000, ['B_LIAB', 'S_LIAB'], '$bn')

# ---- derived lines
for q in quarters:
    r = X[q]
    r['YNP'] = r['COE'] + r['GMI'] + r['SEC_REC'] - r['SEC_PAY']; r['NPI'] = r['PI_TOT'] - r['PP_TOT']
    r['INT_PAID'] = r['PP_INT_DW'] + r['PP_INT_CONS'] + r['PP_INT_UNINC']; r['NET_INT_PAID'] = r['INT_PAID'] - r['PI_INT']
    r['GS'] = r['GDI'] - r['C']
    if r['B_DEP'] is not None:
        r['NLA'] = r['B_DEP'] - r['B_LIAB']; r['IFA'] = r['B_FA'] - r['B_DEP']; r['HA'] = r['B_RLD']
        r['OTHER_NW'] = r['B_NW'] - r['NLA'] - r['IFA'] - r['HA']


def mean(k, qs, den='GDI', scale=100.0):
    v = [scale * X[q][k] / X[q][den] for q in qs if X[q].get(k) is not None and X[q].get(den)]
    return sum(v) / len(v) if v else float('nan')


L4 = quarters[-4:]; L8 = quarters[-8:]; PRE = [q for q in quarters if 2015 <= q[0] <= 2019]; ALL = quarters
P(); P('2. THE INCOME ACCOUNT, % of gross disposable income (means)          latest 4q   latest 8q   2015-2019   1959Q3-latest')
for lab, k in [('compensation of employees', 'COE'), ('gross mixed income', 'GMI'), ('secondary income receivable', 'SEC_REC'), ('  of which social assistance benefits', 'SOC_ASSIST'),
               ('less secondary income payable', 'SEC_PAY'), ('  of which income tax', 'TAX'), ('= NON-PROPERTY INCOME (YNP)', 'YNP'),
               ('property income receivable', 'PI_TOT'), ('  interest', 'PI_INT'), ('  imputed interest', 'PI_IMP'), ('  dividends', 'PI_DIV'), ('  reinvested earnings', 'PI_REINV'), ('  rent on natural assets', 'PI_RENT'),
               ('less property income payable', 'PP_TOT'), ('  interest on dwellings', 'PP_INT_DW'), ('  interest on consumer debt', 'PP_INT_CONS'), ('  interest, unincorporated enterprises', 'PP_INT_UNINC'),
               ('= NET PROPERTY INCOME (NPI)', 'NPI'), ('  memo: net interest PAID (payable less receivable, imputed excluded)', 'NET_INT_PAID'),
               ('DWELLING SURPLUS (GOSD)', 'GOSD'), ('consumption', 'C'), ('gross saving', 'GS'), ('consumption of fixed capital', 'CFC'), ('net saving', 'NS')]:
    P('  %-70s %9.2f   %9.2f   %9.2f   %9.2f' % (lab, mean(k, L4), mean(k, L8), mean(k, PRE), mean(k, ALL)))
KQ = [q for q in quarters if X[q].get('K_NL') is not None]; K4 = KQ[-4:]; K8 = KQ[-8:]; KPRE = [q for q in KQ if 2015 <= q[0] <= 2019]
P(); P('3. THE CAPITAL ACCOUNT, %% of gross disposable income (means)        latest 4q   latest 8q   2015-2019   %dQ%d-latest' % KQ[0])
for lab, k in [('net saving', 'K_NS'), ('consumption of fixed capital', 'K_CFC'), ('net capital transfers', 'K_KT'), ('less gross fixed capital formation', 'K_GFCF'),
               ('less changes in inventories', 'K_INV'), ('less net non-produced assets', 'K_NPNFA'), ('= NET LENDING (capital account, s.a.)', 'K_NL')]:
    P('  %-70s %9.2f   %9.2f   %9.2f   %9.2f' % (lab, mean(k, K4), mean(k, K8), mean(k, KPRE), mean(k, KQ)))
FQ = [q for q in quarters if X[q].get('F_NETPOS') is not None and X[q].get('A_GDI_ORIG')]
for q in FQ: X[q]['GDIO'] = 1000 * X[q]['A_GDI_ORIG']
P('  financial account, original, %% of original disposable income: net lending %.2f | errors and omissions %.2f | change in net financial position %.2f (means %dQ%d-latest)' % (
    mean('F_NL', FQ, 'GDIO'), mean('F_EO', FQ, 'GDIO'), mean('F_NETPOS', FQ, 'GDIO'), *FQ[0]))
SQ = [q for q in quarters if X[q].get('NLA') is not None]
P(); P('4. THE BALANCE SHEET IN THREE PARTS, multiples of ANNUAL disposable income (the stock over the four-quarter sum of s.a. income)')


def ann(q):
    i = quarters.index(q); return sum(X[p]['GDI'] for p in quarters[i - 3:i + 1]) / 1000.0


P('                                                    %dQ%d   %dQ%d   2015-2019 mean   2005Q2   1995Q2' % (*SQ[-1], *SQ[0]))
for lab, k in [('currency and deposits', 'B_DEP'), ('less liabilities (loans and other)', 'B_LIAB'), ('  of which loans', 'B_LOANS'), ('= NET LIQUID ASSETS (NLA)', 'NLA'),
               ('ILLIQUID FINANCIAL ASSETS (IFA)', 'IFA'), ('  of which superannuation reserves', 'B_SUPER'), ('  of which shares and other equity', 'B_SHARES'),
               ('HOUSING: residential land and dwellings (HA)', 'HA'), ('other (non-residential non-financial assets)', 'OTHER_NW'), ('NET WORTH', 'B_NW')]:
    pre = [X[q][k] / ann(q) for q in SQ if 2015 <= q[0] <= 2019]
    P('  %-48s %7.3f  %7.3f  %12.3f  %9.3f  %7.3f' % (lab, X[SQ[-1]][k] / ann(SQ[-1]), X[SQ[0]][k] / ann(SQ[0]), sum(pre) / len(pre), X[(2005, 2)][k] / ann((2005, 2)), X[(1995, 2)][k] / ann((1995, 2))))
P(); P('5. STOCK-FLOW: the change in each part = transactions + revaluation and other changes (the residual). $bn a quarter, means; and %% of quarterly original income')
SF = [q for q in SQ[1:] if X[q].get('F_DEP') is not None and X[q].get('F_CUR') is not None and X[q].get('GDIO')]
for per, qs in [('%dQ%d-latest' % SF[0], SF), ('2006Q1-latest', [q for q in SF if q[0] >= 2006]), ('2015-2019', [q for q in SF if 2015 <= q[0] <= 2019])]:
    def d(k, q): return X[q][k] - X[quarters[quarters.index(q) - 1]][k]
    n = len(qs); g = sum(X[q]['GDIO'] for q in qs) / n / 1000
    dNLA = sum(d('NLA', q) for q in qs) / n; tNLA = sum((X[q]['F_CUR'] + X[q]['F_DEP'] - X[q]['F_LIAB']) / 1000 for q in qs) / n
    dIFA = sum(d('IFA', q) for q in qs) / n; tIFA = sum((X[q]['F_ASSETS'] - X[q]['F_CUR'] - X[q]['F_DEP']) / 1000 for q in qs) / n
    dHA = sum(d('HA', q) for q in qs) / n
    P('  %-14s net liquid assets: change %+7.2f = transactions %+7.2f + other %+7.2f | illiquid financial: change %+7.2f = transactions %+7.2f + revaluation %+7.2f | housing: change %+7.2f' % (
        per, dNLA, tNLA, dNLA - tNLA, dIFA, tIFA, dIFA - tIFA, dHA))
    P('  %-14s   as %% of quarterly income: NLA change %+.1f (transactions %+.1f) | IFA change %+.1f (transactions %+.1f, revaluation %+.1f) | housing change %+.1f' % (
        '', 100 * dNLA / g, 100 * tNLA / g, 100 * dIFA / g, 100 * tIFA / g, 100 * (dIFA - tIFA) / g, 100 * dHA / g))
P(); P('6. NET INTEREST AND THE INFLATION LOSS ON NET LIQUID ASSETS (latest four quarters and 2015-2019)')
for per, qs in [('latest 4q', L4), ('2015-2019', PRE)]:
    P('  %-10s interest paid %.2f %% of income, received %.2f, net paid %.2f | net liquid assets %.2f x annual income' % (
        per, mean('INT_PAID', qs), mean('PI_INT', qs), mean('NET_INT_PAID', qs), sum(X[q]['NLA'] / ann(q) for q in qs if X[q].get('NLA') is not None) / max(1, len([q for q in qs if X[q].get('NLA') is not None]))))
AQ = [q for q in quarters if X[q].get('A_RHG_FL') is not None and X[q].get('GDIO')]
P('  ABS real holding gains, %% of original income, means %dQ%d-latest: financial liabilities %+.2f | financial assets %+.2f | land and dwellings %+.2f' % (
    *AQ[0], 100 * sum(1000 * X[q]['A_RHG_FL'] / X[q]['GDIO'] for q in AQ) / len(AQ), 100 * sum(1000 * X[q]['A_RHG_FA'] / X[q]['GDIO'] for q in AQ) / len(AQ), 100 * sum(1000 * X[q]['A_RHG_LD'] / X[q]['GDIO'] for q in AQ) / len(AQ)))
cols = ['YNP', 'NPI', 'INT_PAID', 'NET_INT_PAID', 'GS', 'NLA', 'IFA', 'HA', 'OTHER_NW'] + [n for _, M in SRCS for n in M]
with open(os.path.join(OUT, 'hh_account_q.csv'), 'w', newline='') as f:
    w = csv.writer(f); w.writerow(['quarter'] + cols)
    for q in quarters: w.writerow(['%dQ%d' % q] + ['' if X[q].get(c) is None else repr(X[q][c]) for c in cols])
P(); P('series: ' + ' '.join('%s=%s' % (n, s) for _, M in SRCS for n, s in M.items()))
P('HH ACCOUNT: DONE (%d quarters, %d columns)' % (len(quarters), len(cols)))
rep.close()
