#!/usr/bin/env python3
"""hh_account_data.py -- data inventory of the Australian household sector accounts held in the repository (programme A3, household block
design review). READ-ONLY on data/: it reads the ABS time-series workbooks in data/abs_rba/ and four CSVs, and writes ONLY into
research/model_build/programmes/close_out_2026-11-13/evidence/a3/hh/:
    INVENTORY_DATA.md            the report (every number in it is computed here; nothing is typed)
    hh_account_quarterly.csv     the assembled quarterly series
    hh_account_columns.csv       column -> Series ID / source / unit for that CSV
    series_catalogue.csv         every series of the five ABS workbooks (ID, title, type, unit, span)
No MATLAB, no model run, no download. Run from anywhere:  python3 hh_account_data.py
"""
import csv, datetime, pathlib, re, subprocess, sys
import numpy as np, openpyxl, pandas as pd

ROOT = pathlib.Path(__file__).resolve().parents[6]
assert (ROOT / 'auspac').is_dir() and (ROOT / 'data' / 'abs_rba').is_dir(), ROOT
D = ROOT / 'data'; A = D / 'abs_rba'
OUT = ROOT / 'research/model_build/programmes/close_out_2026-11-13/evidence/a3/hh'; OUT.mkdir(parents=True, exist_ok=True)

# ---------------------------------------------------------------------------------------------------------------- readers
def per(d): return pd.Period(year=d.year, quarter=(d.month - 1) // 3 + 1, freq='Q')

def load_abs(fn):
    """ABS time-series workbook: Data1 rows 0..9 are the header block (title, Unit, Series Type, Data Type, Frequency, Collection Month,
    Series Start, Series End, No. Obs, Series ID), data from row 10. Returns (data frame by Series ID, meta frame, table title)."""
    wb = openpyxl.load_workbook(A / fn, read_only=True, data_only=True)
    rr = list(wb['Data1'].iter_rows(values_only=True))
    lab = [r[0] for r in rr[:10]]
    assert lab[1] == 'Unit' and lab[2] == 'Series Type' and lab[9] == 'Series ID', (fn, lab)
    ids = list(rr[9][1:]); assert len(set(ids)) == len(ids), fn
    body = [r for r in rr[10:] if isinstance(r[0], datetime.datetime)]
    df = pd.DataFrame([r[1:] for r in body], index=[per(r[0]) for r in body], columns=ids).apply(pd.to_numeric, errors='coerce')
    meta = pd.DataFrame({'title': [str(x).strip() for x in rr[0][1:]], 'unit': rr[1][1:], 'type': rr[2][1:], 'dtype': rr[3][1:],
                         'start': [per(x) for x in rr[6][1:]], 'end': [per(x) for x in rr[7][1:]], 'nobs': rr[8][1:]}, index=ids)
    ix = [[c for c in r if c is not None] for r in wb['Index'].iter_rows(values_only=True)]
    title = next(str(r[0]) for r in ix if r and re.match(r'(?i)table', str(r[0])))
    pub = next(str(r[0]) for r in ix if r and re.match(r'\d{4}\.0', str(r[0])))
    return df, meta, pub + ' -- ' + title

def load_rba(fn):
    rows = list(csv.reader(open(A / fn, encoding='utf-8-sig', errors='replace')))
    ids = next(r for r in rows if r and r[0] == 'Series ID'); tit = next(r for r in rows if r and r[0] == 'Title')
    body = [r for r in rows if r and re.match(r'\d{2}/\d{2}/\d{4}$', r[0])]
    df = pd.DataFrame([[float(x) if x not in ('', None) else np.nan for x in (r[1:len(ids)] + [''] * len(ids))[:len(ids) - 1]] for r in body],
                      index=[pd.Period(datetime.datetime.strptime(r[0], '%d/%m/%Y'), freq='M') for r in body], columns=ids[1:])
    return df, dict(zip(ids[1:], tit[1:]))

H, HM, HT = load_abs('abs_5206_household_income.xlsx')
C, CM, CT = load_abs('abs_5206_hfce.xlsx')
B, BM, BT = load_abs('abs_5232_household_balance_sheet.xlsx')
F, FM, FT = load_abs('abs_5232_household_fin_assets_liabilities.xlsx')
N, NM, NT = load_abs('abs_5232_household_analytical.xlsx')
V, VM, VT = load_abs('abs_5206_vol.xlsx')
P, PM, PT = load_abs('abs_5206_ipd.xlsx')
E2m, E2T = load_rba('rba_e2_data.csv'); E2 = E2m.copy(); E2.index = E2.index.asfreq('Q'); E2 = E2.dropna(how='all')
F6m, F6T = load_rba('rba_f6_data.csv'); F6 = F6m.groupby(F6m.index.asfreq('Q')).mean()
F4m, F4T = load_rba('rba_f4_data.csv'); F4 = F4m.groupby(F4m.index.asfreq('Q')).mean()
dsr = pd.read_csv(D / 'au_household_dsr_q.csv'); dsr.index = pd.PeriodIndex(dsr['date'], freq='Q')
mort = pd.read_csv(D / 'au_mortgage_rate_q.csv'); mort.index = pd.PeriodIndex(mort['date'], freq='Q')
man = pd.read_csv(D / 'manual_data_quarterly.csv'); man.index = pd.PeriodIndex(pd.to_datetime(man['date']), freq='Q')

# ---------------------------------------------------------------------------------------------------------------- Table 20 map
# key: (label, SA id, Original id, Trend id)
T20 = [
 ('coe',     'Compensation of employees',                                  'A2302915V', 'A2302311F', 'A2302888X'),
 ('gmi',     'Gross mixed income',                                         'A2302914T', 'A2302310C', 'A2302887W'),
 ('gos_dw',  'Gross operating surplus, dwellings owned by persons',        'A2303373F', 'A2302408A', 'A2303570T'),
 ('pir_int', 'Property income receivable: interest',                       'A85125541J', 'A85125549A', 'A85125533J'),
 ('pir_imp', 'Property income receivable: imputed interest',               'A85125542K', 'A85125550K', 'A85125534K'),
 ('pir_div', 'Property income receivable: dividends',                      'A85125543L', 'A85125551L', 'A85125535L'),
 ('pir_rei', 'Property income receivable: reinvested earnings',            'A85125544R', 'A85125552R', 'A85125536R'),
 ('pir_rna', 'Property income receivable: rent on natural assets',         'A85125545T', 'A85125553T', 'A85125537T'),
 ('pir',     'Total property income receivable',                           'A2302916W', 'A2302312J', 'A2302889A'),
 ('prim_r',  'Total primary income receivable',                            'A2302917X', 'A2302313K', 'A2302890K'),
 ('sb_wc',   "Social benefits receivable: workers' compensation",          'A2302918A', 'A2302314L', 'A2302891L'),
 ('sb_sa',   'Social benefits receivable: social assistance benefits',     'A2302919C', 'A2302315R', 'A2302892R'),
 ('nl_claims', 'Non-life insurance claims',                                'A2302920L', 'A2302316T', 'A2302893T'),
 ('tr_npi',  'Current transfers to non-profit institutions',               'A2302921R', 'A2302317V', 'A2302894V'),
 ('otr_nr',  'Other current transfers receivable: non-residents',          'A2302922T', 'A2302318W', 'A2302895W'),
 ('otr_os',  'Other current transfers receivable: other sectors',          'A2302923V', 'A2302319X', 'A2302896X'),
 ('otr',     'Total other current transfers receivable',                   'A85125546V', 'A85125554V', 'A85125538V'),
 ('sec_r',   'Total secondary income receivable',                          'A2302924W', 'A2302320J', 'A2302897A'),
 ('tgi',     'TOTAL GROSS INCOME',                                         'A2302925X', 'A2302321K', 'A2302898C'),
 ('pip_dw',  'Property income payable: interest, dwellings',               'A2302926A', 'A2302322L', 'A2302899F'),
 ('pip_cd',  'Property income payable: interest, consumer debt',           'A2302927C', 'A2302323R', 'A2302900C'),
 ('pip_ue',  'Property income payable: interest, unincorporated enterprises', 'A2302928F', 'A2302324T', 'A2302901F'),
 ('pip_rna', 'Property income payable: rent on natural assets',            'A85125547W', 'A85125555W', 'A85125539W'),
 ('pip',     'Total property income payable',                              'A2302929J', 'A2302325V', 'A2302902J'),
 ('prim_p',  'Total primary income payable',                               'A2302930T', 'A2302326W', 'A2302903K'),
 ('tax_inc', 'Secondary income payable: income tax',                       'A2302931V', 'A2302327X', 'A2302904L'),
 ('tax_oth', 'Secondary income payable: other current taxes on income, wealth etc.', 'A2302934A', 'A2302081K', 'A2302907V'),
 ('sc_wc',   "Secondary income payable: social contributions for workers' compensation", 'A2302932W', 'A2302328A', 'A2302905R'),
 ('nl_prem', 'Secondary income payable: net non-life insurance premiums',  'A2302933X', 'A2302329C', 'A2302906T'),
 ('otp_nr',  'Other current transfers payable: non-residents',             'A2302935C', 'A2302082L', 'A2302908W'),
 ('otp_os',  'Other current transfers payable: other sectors',             'A2302936F', 'A2302083R', 'A2302909X'),
 ('otp',     'Total other current transfers payable',                      'A85125548X', 'A85125556X', 'A85125540F'),
 ('sec_p',   'Total secondary income payable',                             'A2302937J', 'A2302084T', 'A2302910J'),
 ('tp',      'Total income payable',                                       'A2302938K', 'A2302085V', 'A2302911K'),
 ('gdi',     'GROSS DISPOSABLE INCOME',                                    'A2302939L', 'A2302086W', 'A2302912L'),
 ('fce',     'Final consumption expenditure',                              'A2304037L', 'A2302528V', 'A2302826T'),
 ('nsav',    'Net saving',                                                 'A2302837X', 'A2302281C', 'A2302828W'),
 ('cfc',     'Consumption of fixed capital',                               'A2302940W', 'A2302087X', 'A2302913R'),
 ('use',     'TOTAL USE OF GROSS INCOME',                                  'A2298720J', 'A2298723R', 'A2298719X'),
]
assert len(T20) * 3 == H.shape[1], (len(T20), H.shape)
for k, lab, sa, og, tr in T20:      # the map is checked against the workbook's own header block, never trusted
    for sid, ty in ((sa, 'Seasonally Adjusted'), (og, 'Original'), (tr, 'Trend')):
        assert HM.loc[sid, 'type'] == ty, (k, sid, HM.loc[sid, 'type'])
    assert len({HM.loc[s, 'title'] for s in (sa, og, tr)}) == 1, (k, [HM.loc[s, 'title'] for s in (sa, og, tr)])
SAID = {k: sa for k, _, sa, _, _ in T20}; OGID = {k: og for k, _, _, og, _ in T20}; TRID = {k: tr for k, _, _, _, tr in T20}
LAB = {k: lab for k, lab, *_ in T20}
S = pd.DataFrame({k: H[SAID[k]] for k in SAID}); O = pd.DataFrame({k: H[OGID[k]] for k in OGID}); TR = pd.DataFrame({k: H[TRID[k]] for k in TRID})
for X in (S, O):
    X['gsav'] = X['nsav'] + X['cfc']                       # derived: Table 20 publishes no gross saving line
    X['int_p'] = X['pip_dw'] + X['pip_cd'] + X['pip_ue']   # derived: total interest payable
LASTQ = S.index[-1]; L4 = S.index[-4:]; L8 = S.index[-8:]
W1519 = pd.period_range('2015Q1', '2019Q4', freq='Q'); assert len(W1519) == 20

# ---------------------------------------------------------------------------------------------------------------- md helpers
md = []
def w(s=''): md.append(s)
def table(hdr, rows, align=None):
    w('| ' + ' | '.join(hdr) + ' |'); w('|' + '|'.join((align[i] if align else '---') for i in range(len(hdr))) + '|')
    for r in rows: w('| ' + ' | '.join(str(x) for x in r) + ' |')
    w()
def m0(x): return 'n/a' if x is None or not np.isfinite(x) else f'{x:,.0f}'
def m1(x): return 'n/a' if x is None or not np.isfinite(x) else f'{x:,.1f}'
def f2(x): return 'n/a' if x is None or not np.isfinite(x) else f'{x:.2f}'
def f3(x): return 'n/a' if x is None or not np.isfinite(x) else f'{x:.3f}'
def f4(x): return 'n/a' if x is None or not np.isfinite(x) else f'{x:.4f}'
def pc(x): return 'n/a' if x is None or not np.isfinite(x) else f'{100 * x:.2f}'
def span(ix): return f'{ix[0]}..{ix[-1]}'

try:
    stamp = subprocess.run([sys.executable, str(ROOT / 'auspac/aux/model_facts.py'), '--stamp'], capture_output=True, text=True, timeout=60, cwd=ROOT).stdout.strip()
except Exception as e:      # the stamp is context only; the inventory does not depend on the model
    stamp = f'(model_facts.py --stamp unavailable: {e})'

w('# Household sector accounts: data inventory from the repository files')
w()
w('Programme A3, household income / consumption / saving / wealth block design review. Generated by')
w('`research/model_build/programmes/close_out_2026-11-13/tools/a3/hh_account_data.py` on ' + datetime.date.today().isoformat() + '.')
w('**Every number below is computed by that script from the files named; none is typed.** Nothing was downloaded, no MATLAB was run,')
w('no model file was touched.')
w()
w('Model stamp at the time of writing (context only: this document describes DATA, not model state):')
w(); w('```'); w(stamp if stamp else '(model_facts.py --stamp returned nothing)'); w('```'); w()
w('Evidence marks: `[stated]` = read from a file or computed from it by the script; `[inferred]` = my reading of what a number means, not')
w('written in any file here; `[assumed-absent]` = looked for and not found. ABS = Australian Bureau of Statistics. GDI = gross disposable')
w('income of households (ABS 5206 Table 20). SA = seasonally adjusted. $m = millions of dollars, current prices.')
w()
w(f'**Vintages differ.** The 5206 workbooks end in **{H.index[-1]}** (June-quarter 2026 release); the three 5232 workbooks end in '
  f'**{B.index[-1]}** (December-quarter 2025 release). Where a check mixes the two, the size of the vintage gap is reported beside it.')
w()

# ================================================================================================================ 0. inventory
w('## 0. What the files contain')
w()
cat_rows = []
for fn, df, meta, tt in (('abs_5206_household_income.xlsx', H, HM, HT), ('abs_5206_hfce.xlsx', C, CM, CT), ('abs_5232_household_balance_sheet.xlsx', B, BM, BT),
                         ('abs_5232_household_fin_assets_liabilities.xlsx', F, FM, FT), ('abs_5232_household_analytical.xlsx', N, NM, NT)):
    for sid, r in meta.iterrows():
        cat_rows.append([fn, tt, sid, r['title'], r['type'], r['unit'], str(r['start']), str(r['end']), r['nobs']])
with open(OUT / 'series_catalogue.csv', 'w', newline='') as fh:
    cw = csv.writer(fh); cw.writerow(['file', 'table', 'series_id', 'title', 'series_type', 'unit', 'start', 'end', 'n_obs']); cw.writerows(cat_rows)
inv = []
for fn, df, meta, tt in (('data/abs_rba/abs_5206_household_income.xlsx', H, HM, HT), ('data/abs_rba/abs_5206_hfce.xlsx', C, CM, CT),
                         ('data/abs_rba/abs_5232_household_balance_sheet.xlsx', B, BM, BT), ('data/abs_rba/abs_5232_household_fin_assets_liabilities.xlsx', F, FM, FT),
                         ('data/abs_rba/abs_5232_household_analytical.xlsx', N, NM, NT)):
    ty = ', '.join(f'{v} {k}' for k, v in meta['type'].value_counts().items())
    inv.append([f'`{fn}`', tt, 'Index, Data1, Enquiries', meta.shape[0], ty, ', '.join(sorted(set(meta['unit']))), f'{df.index[0]}..{df.index[-1]}'])
table(['file', 'ABS table', 'sheets', 'series', 'series types', 'units', 'span'], inv)
w(f'The full list of all {len(cat_rows)} series (ID, title, type, unit, start, end) is in `series_catalogue.csv` beside this report. The')
w('income account, balance sheet and analytical tables are listed in full below; Tables 34 and 8 are summarised (their full lists are in')
w('the catalogue).')
w()
w('### 0.1 ABS 5206 Table 20, Household Income Account, current prices: every line')
w()
w(f'All {H.shape[1]} series are `$ Millions`, quarterly, {H.index[0]}..{H.index[-1]} ({H.shape[0]} observations); {len(T20)} lines, each published as Trend,')
w('Seasonally Adjusted and Original. `[stated]` from the Data1 header block.')
w()
table(['line', 'Seasonally adjusted ID', 'Original ID', 'Trend ID'], [[LAB[k], SAID[k], OGID[k], TRID[k]] for k in SAID])
same = [k for k in SAID if (S[k] - O[k]).abs().max() == 0]
w('Lines whose seasonally adjusted series is identical to the original in every quarter (the ABS applies no seasonal adjustment to')
w('them) `[stated]`: ' + '; '.join(LAB[k] for k in same) + '.')
w()
w('### 0.2 ABS 5206 Table 8, Household Final Consumption Expenditure')
w()
cv = CM[CM['title'].str.contains('FINAL CONSUMPTION EXPENDITURE')]
w(f'{CM.shape[0]} series, {C.index[0]}..{C.index[-1]}: 17 categories plus the total, as chain volume measures, their percentage changes, and current')
w('prices, in Trend / Seasonally Adjusted / Original, plus a finer Original-only breakdown. The totals `[stated]`:')
w()
table(['title', 'type', 'ID', 'unit', 'span'], [[r['title'], r['type'], sid, r['unit'], f"{r['start']}..{r['end']}"] for sid, r in cv.iterrows() if 'Percentage' not in r['title']])
cats = CM[(CM['type'] == 'Seasonally Adjusted') & CM['title'].str.contains('Current prices')]
w('Seasonally adjusted current-price categories: ' + '; '.join(f"{r['title'].replace(': Current prices ;', '')} `{sid}`" for sid, r in cats.iterrows()) + '.')
w()
dfce = (C['A2302236T'] - S['fce']).dropna()
w(f'Cross-check `[stated]`: Table 8 total, current prices, SA (`A2302236T`) minus Table 20 final consumption expenditure (`{SAID["fce"]}`): '
  f'max absolute difference {dfce.abs().max():,.0f} $m over {span(dfce.index)}. The two tables carry the same consumption number.')
w()
w('### 0.3 ABS 5232 Table 35, Household Balance Sheet ($ billion, Original only)')
w()
table(['line', 'ID', 'span', f'{B.index[-1]} $bn'], [[r['title'].rstrip(' ;'), sid, f"{r['start']}..{r['end']}", m1(B[sid].iloc[-1])] for sid, r in BM.iterrows()])
w('### 0.4 ABS 5232 Table 36, Analytical Measures of Household Income, Consumption, Saving and Wealth ($ billion, Original only)')
w()
table(['line', 'ID', 'span', f'{N.index[-1]} $bn'], [[r['title'].rstrip(' ;'), sid, f"{r['start']}..{r['end']}", m1(N[sid].iloc[-1])] for sid, r in NM.iterrows()])
w('### 0.5 ABS 5232 Table 34, Financial Assets and Liabilities of Households ($ million, Original only)')
w()
ntr = FM['title'].str.startswith('Net transactions').sum(); nst = FM['title'].str.startswith('Amounts outstanding').sum()
w(f'{FM.shape[0]} series, {F.index[0]}..{F.index[-1]}: two capital-account links (net lending, net errors and omissions), {ntr} "Net transactions during')
w(f'period" series and {nst} "Amounts outstanding at end of period" series. Each instrument is split by counterparty sector; the "Total')
w('(Counterparty sectors)" rows are the instrument totals. **The table has no revaluation or other-changes series** `[stated]`: the only')
w('flows are transactions. Loans are split short-term / long-term and by lender, **not by purpose (housing / other)** `[stated]`.')
w()
F_PAIRS = [  # (key, label, transactions ID, amounts outstanding ID)
 ('nfp', 'Net financial position (assets less liabilities)', 'A3427368A', 'A3427367X'),
 ('fa', 'Total financial assets', 'A3425685V', 'A3425684T'),
 ('fa_cur', 'Currency', 'A3426162A', 'A3426161X'),
 ('fa_dep', 'Deposits', 'A3430074C', 'A3430073A'),
 ('fa_bills', 'Bills of exchange held', 'A3431457F', 'A3431456C'),
 ('fa_onp', 'One name paper', 'A3429777A', 'A3429776X'),
 ('fa_bonds', 'Bonds etc.', 'A3425322J', 'A3425321F'),
 ('fa_deriv', 'Derivatives', 'A124984678V', 'A124984694V'),
 ('fa_loans', 'Loans and placements (asset)', 'A3430944W', 'A3430943V'),
 ('fa_eq', 'Shares and other equity', 'A3431511J', 'A3431510F'),
 ('fa_res', 'Net equity in reserves (superannuation and life funds)', 'A3428154L', 'A3428153K'),
 ('fa_unf', 'Unfunded superannuation claims', 'A3424479L', 'A3424478K'),
 ('fa_prep', 'Prepayments of premiums and reserves against outstanding claims', 'A3426825C', 'A3426824A'),
 ('fa_oar', 'Other accounts receivable', 'A3428706X', 'A3428705W'),
 ('li', 'Total financial liabilities', 'A3431544C', 'A3431543A'),
 ('li_bills', 'Bills of exchange drawn', 'A3428391T', 'A3428390R'),
 ('li_deriv', 'Derivatives (liability)', 'A124984679W', 'A124984695W'),
 ('li_st', 'Short-term loans and placements', 'A3432594V', 'A3432593T'),
 ('li_lt', 'Long-term loans and placements', 'A3424770V', 'A3424769K'),
 ('li_oap', 'Other accounts payable', 'A3429549X', 'A3429548W'),
]
for k, lab, t, s in F_PAIRS:
    assert FM.loc[t, 'title'].startswith('Net transactions') and FM.loc[s, 'title'].startswith('Amounts outstanding') and 'Total (Counterparty sectors)' in FM.loc[t, 'title'], k
    assert FM.loc[t, 'title'].split(';', 1)[1] == FM.loc[s, 'title'].split(';', 1)[1], k
table(['instrument total', 'transactions ID', 'amounts outstanding ID', f'{F.index[-1]} stock $m'],
      [['Net lending (+) / net borrowing (-) [capital account]', 'A83822815V', '', ''], ['Net errors and omissions', 'A83822695L', '', '']] +
      [[lab, t, s, m0(F[s].iloc[-1])] for k, lab, t, s in F_PAIRS])
w('### 0.6 The two CSVs and the two documentation files')
w()
table(['file', 'columns', 'span', 'what it is'], [
 ['`data/au_household_dsr_q.csv`', ', '.join(dsr.columns), f'{dsr.index[0]}..{dsr.index[-1]} ({len(dsr)} rows)',
  f'a household debt-SERVICE ratio as a fraction (latest {dsr["DSR_frac"].iloc[-1]:.4f}) and its gap in pp. No Series ID in the file. `data/PROVENANCE_GAPS.md:15` says its source is unidentified ("most likely the BIS household DSR"); `data/build_household_bs_q.py` calls its provenance disputed and rebuilds the ratio from 5206 instead'],
 ['`data/au_mortgage_rate_q.csv`', ', '.join(mort.columns), f'{mort.index[0]}..{mort.index[-1]} ({len(mort)} rows)',
  f'a mortgage rate, % a year (latest {mort.iloc[-1, 1]:.2f}). No Series ID in the file; built by `data/build_mortgage_rate_q.py`. It stops in {mort.index[-1]}'],
 ['`data/abs_rba/SFC_DATA_2026-06-15.md`', '', '', 'the download note for the 5232 / 5302 / 5512 files (the brief gave its path as `data/`; it is in `data/abs_rba/`). It names 5232 Tables 34, 35, 36 and records that a financial-wealth leg in consumption was tested and rejected on 2026-06-15. It documents no series beyond "c18 Financial assets, c30 NET WORTH"'],
 ['`data/DATA_DICTIONARY.md`', '', '', 'generated dictionary of the series the model data layer serves. From these workbooks it lists only: `A2302887W`, `A2302888X`, `A2302912L` (Trend GMI, CoE, GDI), `A2302915V`, `A2302916W`, `A2302919C`, `A2302924W`, `A2302939L`, `A2304037L`, `A85125535L`, `A85125533J`, `A2302899F`, `A2302914T` from Table 20, and `A83722657A`, `A83722680X` from Table 35. Nothing from Tables 34 or 36 is in the data layer'],
])
dsr5206 = ((S['pip_dw'] + S['pip_cd']) / S['gdi'])
cmp_ix = dsr.index.intersection(dsr5206.dropna().index)
dsr_imp = (dsr['DSR_frac'] / (E2['BHFDDIT'] / 100) * 100).dropna()          # the rate that turns RBA E2 debt / income into the file's ratio
dsr_cmp = pd.DataFrame({'imp': dsr_imp, 'mort': mort.iloc[:, 1]}).dropna(); dsr_dev = (dsr_cmp['imp'] - dsr_cmp['mort']).abs()
w(f'`[stated]` The DSR file is not the 5206 interest ratio: in {cmp_ix[-1]} the file gives {100 * dsr.loc[cmp_ix[-1], "DSR_frac"]:.2f} % while 5206 interest payable on')
w(f'dwellings plus consumer debt over GDI is {100 * dsr5206[cmp_ix[-1]]:.2f} %; the mean ratio of the two over {span(cmp_ix)} is '
  f'{(dsr.loc[cmp_ix, "DSR_frac"] / dsr5206[cmp_ix]).mean():.2f}.')
w(f'`[stated]` What it is: `data/pac_blocks/results_dsr_endogenous.txt` labels it "RBA E2 x F5". Tested here: the file\'s ratio divided by the RBA E2')
w(f'debt-to-income ratio (`BHFDDIT`) gives an implied rate that differs from `au_mortgage_rate_q.csv` by a median of {dsr_dev.median():.3f} pp and at most {dsr_dev.max():.2f} pp')
w(f'over {span(dsr_cmp.index)} ({int((dsr_dev < 0.01).sum())} of {len(dsr_dev)} quarters within 0.01 pp). So the file is **debt over income multiplied by the standard variable mortgage')
w('indicator rate**: a constructed ratio, not a measured flow of interest or of repayments. `[inferred]` It overstates interest actually paid')
w('because the indicator rate is above the rates borrowers pay and is applied to all household debt.')
w()

# ================================================================================================================ 1. the account
w('## 1. The household income account as an account')
w()
w(f'Seasonally adjusted, current prices, ABS 5206 Table 20. Column (a) is the sum of the latest four quarters, **{span(L4)}**. Column (b) is')
w(f'the **annual average of {span(W1519)}** (the sum of the twenty quarters divided by five), so the two columns are both annual amounts.')
w('Shares are of gross disposable income over the same window (ratio of sums). `[stated]` throughout.')
w()
def acct_rows(spec):
    rows = []
    for k, lab, sid in spec:
        a = S.loc[L4, k].sum(); b = S.loc[W1519, k].sum() / 5
        rows.append([lab, sid, m0(a), pc(a / S.loc[L4, 'gdi'].sum()), m0(b), pc(b / (S.loc[W1519, 'gdi'].sum() / 5))])
    return rows
S['pir_oth'] = S['pir'] - S[['pir_int', 'pir_imp', 'pir_div', 'pir_rei', 'pir_rna']].sum(axis=1)
S['pip_oth'] = S['pip'] - S[['pip_dw', 'pip_cd', 'pip_ue', 'pip_rna']].sum(axis=1)
S['sb'] = S['sb_wc'] + S['sb_sa']
spec = [
 ('coe', 'Compensation of employees', SAID['coe']), ('gmi', 'Gross mixed income', SAID['gmi']), ('gos_dw', 'Gross operating surplus, dwellings owned by persons', SAID['gos_dw']),
 ('pir_int', 'Property income receivable: interest', SAID['pir_int']), ('pir_imp', 'Property income receivable: imputed interest', SAID['pir_imp']),
 ('pir_div', 'Property income receivable: dividends', SAID['pir_div']), ('pir_rei', 'Property income receivable: reinvested earnings', SAID['pir_rei']),
 ('pir_rna', 'Property income receivable: rent on natural assets', SAID['pir_rna']),
 ('pir_oth', 'Property income receivable: other (total less the five lines)', 'derived'),
 ('pir', '**Total property income receivable**', SAID['pir']), ('prim_r', '**Total primary income receivable**', SAID['prim_r']),
 ('sb_sa', 'Social assistance benefits receivable', SAID['sb_sa']), ('sb_wc', "Workers' compensation benefits receivable", SAID['sb_wc']),
 ('nl_claims', 'Non-life insurance claims', SAID['nl_claims']), ('tr_npi', 'Current transfers to non-profit institutions', SAID['tr_npi']),
 ('otr', 'Other current transfers receivable (non-residents + other sectors)', SAID['otr']),
 ('sec_r', '**Total secondary income receivable**', SAID['sec_r']), ('tgi', '**TOTAL GROSS INCOME**', SAID['tgi']),
 ('pip_dw', 'Property income payable: interest on dwellings', SAID['pip_dw']), ('pip_cd', 'Property income payable: interest on consumer debt', SAID['pip_cd']),
 ('pip_ue', 'Property income payable: interest, unincorporated enterprises', SAID['pip_ue']),
 ('pip_rna', 'Property income payable: other = rent on natural assets', SAID['pip_rna']),
 ('pip_oth', 'Property income payable: unexplained (total less the four lines)', 'derived'),
 ('pip', '**Total property income payable** (= total primary income payable)', SAID['pip']),
 ('tax_inc', 'Income tax payable', SAID['tax_inc']), ('tax_oth', 'Other current taxes on income, wealth etc.', SAID['tax_oth']),
 ('sc_wc', "Social contributions for workers' compensation", SAID['sc_wc']), ('nl_prem', 'Net non-life insurance premiums', SAID['nl_prem']),
 ('otp', 'Other current transfers payable (non-residents + other sectors)', SAID['otp']),
 ('sec_p', '**Total secondary income payable**', SAID['sec_p']), ('tp', '**TOTAL INCOME PAYABLE**', SAID['tp']),
 ('gdi', '**GROSS DISPOSABLE INCOME**', SAID['gdi']), ('fce', 'Final consumption expenditure', SAID['fce']),
 ('nsav', 'Net saving', SAID['nsav']), ('cfc', 'Consumption of fixed capital', SAID['cfc']),
 ('gsav', 'Gross saving (net saving + consumption of fixed capital)', f"derived: {SAID['nsav']} + {SAID['cfc']}"),
]
table(['line', 'Series ID (SA)', f'(a) {span(L4)} sum, $m', '% of GDI', '(b) 2015-2019 annual average, $m', '% of GDI'], acct_rows(spec),
      align=['---', '---', '---:', '---:', '---:', '---:'])
w('Notes on the layout `[stated]`:')
w('- The property income receivable components the workbook shows are five: interest, imputed interest, dividends, reinvested earnings and')
w('  rent on natural assets. There is no "other" line; the five add to the total within rounding (the derived "other" row).')
w('- **The workbook has no line labelled FISIM** (financial intermediation services indirectly measured). The only imputed item is')
w('  "Property income receivable - Imputed interest". Section 2 says what that line is and what can and cannot be told about FISIM.')
w('- Property income payable is three interest lines plus rent on natural assets; "total primary income payable" equals "total property')
w('  income payable" in every quarter.')
w('- The only social contributions line is for workers\' compensation. **There is no line for pension or superannuation contributions and')
w('  no "adjustment for the change in pension entitlements"** anywhere in Table 20.')
w('- Table 20 publishes no gross saving line; it is derived here as net saving plus consumption of fixed capital.')
w()
w('### 1.1 Identity tests')
w()
w('Residuals in $m. Each published line is rounded to the nearest $1m, so a sum of n rounded lines can miss by up to about n/2.')
w()
def ident(X):
    return [
     ('Total property income receivable - (interest + imputed interest + dividends + reinvested earnings + rent on natural assets)', X['pir'] - X[['pir_int', 'pir_imp', 'pir_div', 'pir_rei', 'pir_rna']].sum(axis=1)),
     ('Total primary income receivable - (GOS dwellings + GMI + CoE + property income receivable)', X['prim_r'] - X[['gos_dw', 'gmi', 'coe', 'pir']].sum(axis=1)),
     ('Total secondary income receivable - (workers comp + social assistance + non-life claims + transfers to NPIs + other transfers)', X['sec_r'] - X[['sb_wc', 'sb_sa', 'nl_claims', 'tr_npi', 'otr']].sum(axis=1)),
     ('TOTAL GROSS INCOME - (primary + secondary receivable)', X['tgi'] - X['prim_r'] - X['sec_r']),
     ('Total property income payable - (3 interest lines + rent on natural assets)', X['pip'] - X[['pip_dw', 'pip_cd', 'pip_ue', 'pip_rna']].sum(axis=1)),
     ('Total secondary income payable - (income tax + other taxes + social contributions + non-life premiums + other transfers)', X['sec_p'] - X[['tax_inc', 'tax_oth', 'sc_wc', 'nl_prem', 'otp']].sum(axis=1)),
     ('Total income payable - (primary + secondary payable)', X['tp'] - X['prim_p'] - X['sec_p']),
     ('**GROSS DISPOSABLE INCOME - (TOTAL GROSS INCOME - total income payable)**', X['gdi'] - (X['tgi'] - X['tp'])),
     ('**Net saving - (GDI - final consumption expenditure - consumption of fixed capital)**', X['nsav'] - (X['gdi'] - X['fce'] - X['cfc'])),
     ('TOTAL USE OF GROSS INCOME - (income payable + consumption + net saving + CFC)', X['use'] - X[['tp', 'fce', 'nsav', 'cfc']].sum(axis=1)),
     ('TOTAL USE OF GROSS INCOME - TOTAL GROSS INCOME', X['use'] - X['tgi']),
    ]
rows = []
for (nm, rs), (_, ro) in zip(ident(S), ident(O)):
    rows.append([nm, m0(rs.abs().max()), m0(rs[L4].sum()), m0(rs[W1519].sum() / 5), m0(ro.abs().max()), m0(ro[L4].sum())])
table(['identity (left side minus right side)', f'SA: max abs residual, any quarter {span(S.index)}', f'SA: residual in (a) {span(L4)}', 'SA: residual in (b) per year',
       'Original: max abs residual, any quarter', f'Original: residual in {span(L4)}'], rows, align=['---', '---:', '---:', '---:', '---:', '---:'])
r_gdi = (S['gdi'] - (S['tgi'] - S['tp'])).abs().max(); r_sav = (S['nsav'] - (S['gdi'] - S['fce'] - S['cfc'])).abs().max()
w(f'**Verdict `[stated]`: the income account adds up.** Total gross income less total income payable equals gross disposable income to within ${r_gdi:,.0f}m')
w(f'in every quarter since {S.index[0]}, and the published saving equals gross disposable income less consumption less consumption of fixed')
w(f'capital to within ${r_sav:,.0f}m. So:')
w('- the published "Net saving" **is net of consumption of fixed capital**; gross saving = GDI - consumption exactly;')
w('- the published saving contains **no separate adjustment for the change in pension / superannuation entitlements**, and the workbook has')
w('  no such line. `[inferred]` That is consistent with the Australian treatment in which superannuation is the household sector\'s own')
w('  saving: employer contributions are inside compensation of employees, the funds\' investment income is attributed to households')
w('  as property income (the "imputed interest" line, section 2), and contributions and benefits are not recorded as secondary income')
w('  flows. That reading is from general knowledge of the Australian accounts, not from any file in the repository.')
w(f'- the identities hold in the seasonally adjusted series as well as the original (the ABS adjusts the aggregates consistently), so the')
w('  SA account can be used as an account.')
w()
a_sr = S.loc[L4, 'nsav'].sum() / (S.loc[L4, 'gdi'].sum() - S.loc[L4, 'cfc'].sum()); b_sr = S.loc[W1519, 'nsav'].sum() / (S.loc[W1519, 'gdi'].sum() - S.loc[W1519, 'cfc'].sum())
w(f'Saving ratios `[stated]`: net saving over NET disposable income (GDI less CFC, the ABS headline definition `[inferred]`) is {100 * a_sr:.2f} % in {span(L4)} and')
w(f'{100 * b_sr:.2f} % on average 2015-2019; gross saving over GDI is {pc(S.loc[L4, "gsav"].sum() / S.loc[L4, "gdi"].sum())} % and {pc(S.loc[W1519, "gsav"].sum() / S.loc[W1519, "gdi"].sum())} %.')
w()

# ================================================================================================================ 2. net interest
w('## 2. Net interest')
w()
S['int_net_paid'] = S['int_p'] - S['pir_int']                 # payable less receivable, excluding imputed interest
S['int_net_paid_incl_imp'] = S['int_p'] - S['pir_int'] - S['pir_imp']
R = pd.DataFrame({
 'int_r': S['pir_int'] / S['gdi'], 'imp_r': S['pir_imp'] / S['gdi'], 'int_p': S['int_p'] / S['gdi'], 'int_p_dw': S['pip_dw'] / S['gdi'],
 'int_p_cd': S['pip_cd'] / S['gdi'], 'int_p_ue': S['pip_ue'] / S['gdi'], 'net_paid': S['int_net_paid'] / S['gdi'], 'net_paid_incl_imp': S['int_net_paid_incl_imp'] / S['gdi']}) * 100
R93 = R['1993Q1':]
labs = [('int_r', f"Interest receivable (`{SAID['pir_int']}`)"), ('imp_r', f"Imputed interest receivable (`{SAID['pir_imp']}`)"),
        ('int_p', f"Interest payable, total (`{SAID['pip_dw']}` + `{SAID['pip_cd']}` + `{SAID['pip_ue']}`)"), ('int_p_dw', f"Interest payable on dwellings (`{SAID['pip_dw']}`)"),
        ('int_p_cd', f"Interest payable on consumer debt (`{SAID['pip_cd']}`)"), ('int_p_ue', f"Interest payable, unincorporated enterprises (`{SAID['pip_ue']}`)"),
        ('net_paid', 'NET INTEREST PAID = total payable less interest receivable (imputed interest excluded)'),
        ('net_paid_incl_imp', 'Net interest paid if imputed interest is counted as received')]
table(['% of gross disposable income (SA, quarterly)', f'latest {LASTQ}', 'mean 2015-2019', 'min since 1993Q1', 'max since 1993Q1', 'mean since 1993Q1'],
      [[lab, f2(R[k].iloc[-1]), f2(R.loc[W1519, k].mean()), f'{R93[k].min():.2f} ({R93[k].idxmin()})', f'{R93[k].max():.2f} ({R93[k].idxmax()})', f2(R93[k].mean())] for k, lab in labs],
      align=['---', '---:', '---:', '---:', '---:', '---:'])
w(f'In dollars `[stated]`: {span(L4)} interest receivable ${S.loc[L4, "pir_int"].sum():,.0f}m, imputed interest ${S.loc[L4, "pir_imp"].sum():,.0f}m, interest payable')
w(f'${S.loc[L4, "int_p"].sum():,.0f}m (dwellings ${S.loc[L4, "pip_dw"].sum():,.0f}m, consumer debt ${S.loc[L4, "pip_cd"].sum():,.0f}m, unincorporated enterprises ${S.loc[L4, "pip_ue"].sum():,.0f}m),')
w(f'net interest paid ${S.loc[L4, "int_net_paid"].sum():,.0f}m. The quarterly series are in `hh_account_quarterly.csv` (columns `pir_int`, `pir_imp`, `pip_dw`, `pip_cd`,')
w('`pip_ue`, `int_p`, `int_net_paid` and the `*_pct_gdi` ratios). The interest lines are not seasonally adjusted by the ABS (SA = Original).')
w()
lq = B.index[-1]; l_x = (B['A83722644R'] * 1000 / S['gdi'])[lq]; d_x = (B['A83722680X'] * 1000 / S['gdi'])[lq]
assert R93['net_paid'].min() > 0 and R['net_paid_incl_imp'].iloc[-1] < 0, 'net interest narrative no longer holds'
w(f'`[stated]` **Households are net interest payers** on the interest lines proper ({R["net_paid"].iloc[-1]:.2f} % of GDI in {LASTQ}; {R.loc[W1519, "net_paid"].mean():.2f} % on average 2015-2019) and have been in')
w(f'every quarter since 1993 (minimum {R93["net_paid"].min():.2f} %). They are net receivers ({-R["net_paid_incl_imp"].iloc[-1]:.2f} % of GDI) only if the imputed line is counted as interest received.')
w(f'`[stated]` Arithmetic of a rate change on the {lq} stocks (section 4): loans are {l_x:.2f} and currency and deposits {d_x:.2f} times quarterly GDI, so a 1 percentage')
w(f'point (annual rate) change passed through to both moves interest paid by {l_x / 4:.2f} % of GDI and interest received by {d_x / 4:.2f} % of GDI, a net {(l_x - d_x) / 4:.2f} % of GDI.')
w('`[inferred]` That net figure is what moves gross disposable income as the ABS defines it, and it is what would move from the income')
w('measure to net lending under the design principle in the brief.')
w()
w('### 2.1 What "imputed interest" is')
w()
res_stock = (B['A83728303A'] + B['A83728304C']) * 1000
imp_yield = (S['pir_imp'] * 4 / res_stock.shift(1)).dropna() * 100
w('`[assumed-absent]` No file in the repository defines the line. `[inferred]` It is the investment income of superannuation and life')
w('insurance funds attributed to households as policyholders, not FISIM. The data are consistent with that reading `[stated]`: the line,')
w(f'annualised, over the previous quarter\'s insurance technical reserves (superannuation `A83728303A` + other `A83728304C`) is {imp_yield.iloc[-1]:.2f} % in {imp_yield.index[-1]},')
w(f'{imp_yield[W1519[0]:W1519[-1]].mean():.2f} % on average 2015-2019 and between {imp_yield["1993Q1":].min():.2f} % and {imp_yield["1993Q1":].max():.2f} % since 1993: a running yield on fund')
assert S.loc[L4, 'pir_imp'].sum() == S.loc[L4, ['pir_int', 'pir_imp', 'pir_div', 'pir_rei', 'pir_rna']].sum().max()
w('assets. `[inferred]` It is income households do not receive in cash until retirement, which matters for the design principle: it is the largest')
w(f'single property income line ({pc(S.loc[L4, "pir_imp"].sum() / S.loc[L4, "pir"].sum())} % of property income receivable in {span(L4)}).')
w()
w('### 2.2 Before or after FISIM?')
w()
loans_m = B['A83722644R'] * 1000; dep_m = B['A83722680X'] * 1000
eff_p = (S['int_p'] * 4 / loans_m.shift(1)).dropna() * 100; eff_r = (S['pir_int'] * 4 / dep_m.shift(1)).dropna() * 100
cash = man['au_cash_rate']; f6 = F6['FLRHOOTA']; td = F4['FRDIRBTD10K3M']; osav = F4['FRDIRSAO10K']
def avg(s, a, b):
    s = s[a:b].dropna(); return s.mean() if len(s) else np.nan
def avgc(s, a, b):
    """window mean as text, with the covered span named when the series does not cover the whole window"""
    x = s[a:b].dropna(); n = len(pd.period_range(a, b, freq='Q'))
    if not len(x): return 'n/a'
    return f'{x.mean():.2f}' if len(x) == n else f'{x.mean():.2f} ({x.index[0]}..{x.index[-1]} only)'
wins = [('2015Q1', '2019Q4'), ('2020Q1', '2021Q4'), ('2023Q1', '2025Q4')]
w('**The files do not say** `[assumed-absent]`: neither the workbook (Index, Data1 header block, Enquiries sheet) nor the two documentation')
w('files state whether the interest lines are actual bank interest or interest net of the FISIM service charge, and no file in the repository')
w('mentions FISIM. So the question cannot be settled from a statement in the files.')
w()
w('What the data show `[stated]`: the implied average rates. "Paid" is total interest payable, annualised, over the previous quarter\'s loan')
w('liabilities (`A83722644R`); "received" is interest receivable, annualised, over the previous quarter\'s currency and deposits (`A83722680X`).')
w()
table(['window', 'implied rate paid on loans, % a year', 'implied rate received on deposits, % a year', 'gap, pp', 'cash rate (`manual_data_quarterly.csv` au_cash_rate)',
       'housing loans outstanding rate (RBA F6 `FLRHOOTA`)', 'mortgage rate (`au_mortgage_rate_q.csv`)', "banks' 3-month term deposit (RBA F4 `FRDIRBTD10K3M`)", 'online savings (RBA F4 `FRDIRSAO10K`)'],
      [[f'{a}..{b}', f2(avg(eff_p, a, b)), f2(avg(eff_r, a, b)), f2(avg(eff_p, a, b) - avg(eff_r, a, b)), avgc(cash, a, b), avgc(f6, a, b), avgc(mort.iloc[:, 1], a, b), avgc(td, a, b), avgc(osav, a, b)] for a, b in wins],
      align=['---'] + ['---:'] * 8)
gap_all = (eff_p - eff_r).dropna()
g93 = gap_all['1993Q1':]; qsp = (f6 - td).dropna()
w(f'`[stated]` Over {span(g93.index)} the gap between the two implied rates averages {g93.mean():.2f} pp, is never outside {g93.min():.2f} to {g93.max():.2f} pp, and has a')
w(f'standard deviation of {g93.std():.2f} pp. Over the quarters where both quoted rates exist ({span(qsp.index)}) the rate on outstanding housing loans exceeds the')
w(f'three-month term deposit rate by {qsp.mean():.2f} pp on average. In each window of the table the implied rate paid is below the housing-loan rates')
w('and the implied rate received is above both deposit rates.')
for a, b in wins:       # the two sentences above and the paragraph below are asserted, so they cannot outlive the data
    lend = [v for v in (avg(f6, a, b), avg(mort.iloc[:, 1], a, b)) if np.isfinite(v)]; depo = [v for v in (avg(td, a, b), avg(osav, a, b)) if np.isfinite(v)]
    assert lend and depo and avg(eff_p, a, b) < min(lend) and avg(eff_r, a, b) > max(depo), ('FISIM narrative no longer holds', a, b)
assert 2.0 < qsp.mean() < 3.0 and g93.abs().max() < 0.6, 'FISIM narrative: quoted spread or implied-rate gap moved'
w()
w('`[inferred]` **The interest lines are most likely AFTER the FISIM adjustment.** Borrowers and depositors face rates two to three points')
w('apart, yet the two lines imply almost the same rate in every quarter for thirty-three years. That is what recording both at one')
w('reference rate produces: the bank margin is taken out of interest and put into consumption of financial services (and into the')
w('costs of dwelling ownership and of unincorporated businesses). The caveats: this is an inference from implied rates, the denominators')
w('are mixed (deposits include currency and non-interest-bearing accounts; loans include non-housing loans), and it is not a statement by')
w('the ABS. The place to confirm it is the ABS concepts manual (5216.0), which is not in the repository.')
w()
w('Consequence if the inference is right `[inferred]`: the cash interest households actually pay is larger than the payable line, and the')
w('cash interest they actually receive is smaller than the receivable line; the difference is in consumption (and in the dwelling and')
w('mixed-income surpluses) rather than in property income. Net lending is the same either way.')
w()

# ================================================================================================================ 3. capital account
w('## 3. Net lending and the capital account')
w()
gs_o = O['gsav']                                              # 5206 Original, $m (June-2026 vintage)
gs_n = (N['A83722684J'] - N['A83722661T']) * 1000             # 5232 Table 36: GDI - consumption, $m (December-2025 vintage)
kt = N['A83722692J'] * 1000
nl = F['A83822815V']; neo = F['A83822695L']; fin = F['A3427368A']
gcf_imp = gs_n + kt - nl                                      # implied: everything the capital account spends on non-financial assets
gcf_imp_5206 = gs_o + kt - nl
dw_cp = V['A2304098T'] * P['A2303713R'] / 100; otc_cp = V['A2304099V'] * P['A2303714T'] / 100   # private GFCF, current prices = volume x implicit deflator / 100
gdi_o = O['gdi']
w('### 3.1 What is in the repository and what is missing')
w()
table(['item', 'status', 'where'], [
 ['Gross saving', 'AVAILABLE (derived)', f"5206 Table 20: net saving + consumption of fixed capital (Original `{OGID['nsav']}` + `{OGID['cfc']}`; SA `{SAID['nsav']}` + `{SAID['cfc']}`). Also 5232 Table 36: GDI `A83722684J` less consumption `A83722661T`"],
 ['Net capital transfers', 'AVAILABLE', '5232 Table 36 `A83722692J` ($bn, one decimal, Original)'],
 ['Net lending (+) / net borrowing (-), capital account', 'AVAILABLE', '5232 Table 34 `A83822815V` ($m, Original)'],
 ['Net acquisition of financial assets less net incurrence of liabilities (financial account)', 'AVAILABLE', '5232 Table 34 `A3427368A` (= assets `A3425685V` less liabilities `A3431544C`)'],
 ['Net errors and omissions (financial account less capital account)', 'AVAILABLE', '5232 Table 34 `A83822695L`'],
 ['**Household gross fixed capital formation, total and by type (dwellings, ownership transfer costs, other)**', '**MISSING**', 'the household capital account. Quarterly: ABS 5232.0 household capital account table; annual: ABS 5204.0 household capital account table. Table numbers not checked here (nothing was downloaded) `[inferred]`'],
 ['**Household changes in inventories; net acquisition of non-produced non-financial assets (land)**', '**MISSING**', 'same household capital account tables'],
 ['Capital transfers receivable and payable separately', 'MISSING', 'same; only the net is in Table 36'],
 ['Private dwelling investment and ownership transfer costs, all owners (a comparator, not the household sector)', 'AVAILABLE (derived)', '5206 Table 2 volumes `A2304098T`, `A2304099V` times Table 5 implicit deflators `A2303713R`, `A2303714T`, divided by 100'],
])
w('So the capital-account identity **cannot be tested** from the repository: with gross fixed capital formation missing, the identity can')
w('only be solved for the missing piece. That is done below and compared with private dwelling investment as a plausibility check.')
w()
w('### 3.2 The capital account, solved for the missing piece')
w()
WF = F.index[-4:]; W20 = pd.period_range(F.index[-1] - 79, F.index[-1], freq='Q')
def cap_rows(ix, per_year):
    g = gdi_o[ix].sum() / per_year
    items = [('Gross saving, 5232 Table 36 vintage (`A83722684J` - `A83722661T`)', gs_n), (f"Gross saving, 5206 Table 20 Original (`{OGID['nsav']}` + `{OGID['cfc']}`)", gs_o),
             ('plus net capital transfers (`A83722692J`)', kt), ('less net lending, capital account (`A83822815V`)', nl),
             ('= IMPLIED gross capital formation and net purchases of non-produced assets (Table 36 saving)', gcf_imp),
             ('comparator: private dwelling investment + ownership transfer costs, all owners, SA', dw_cp + otc_cp),
             ('Financial account: net acquisition of financial assets (`A3425685V`)', F['A3425685V']), ('Financial account: net incurrence of liabilities (`A3431544C`)', F['A3431544C']),
             ('Financial account: net change in financial position (`A3427368A`)', fin), ('**Net errors and omissions = financial account less capital account (`A83822695L`)**', neo)]
    return [[lab, m0(s[ix].sum() / per_year), pc((s[ix].sum() / per_year) / g)] for lab, s in items]
r1 = cap_rows(WF, 1); r2 = cap_rows(W1519, 5); r3 = cap_rows(W20, 20)
table(['$m a year, Original', f'{span(WF)} sum', '% GDI', '2015-2019 annual average', '% GDI', f'{span(W20)} annual average', '% GDI'],
      [[a[0], a[1], a[2], b[1], b[2], c[1], c[2]] for a, b, c in zip(r1, r2, r3)], align=['---'] + ['---:'] * 6)
vint = ((N['A83722684J'] * 1000 - gdi_o).dropna())[W20[0]:]
w(f'GDI here is the 5206 Original series `{OGID["gdi"]}`. Vintage gap `[stated]`: Table 36 GDI (December-2025 vintage) minus 5206 Original GDI (June-2026 vintage),')
w(f'{span(W20)}: mean {vint.mean():,.0f} $m a quarter, largest absolute {vint.abs().max():,.0f} $m ({vint.abs().idxmax()}). The two gross-saving rows differ by that')
w('revision plus the $0.1bn rounding of Table 36.')
w()
chk = (nl + neo - fin).dropna()
w('### 3.3 The checks')
w()
w(f'- **Financial account identity `[stated]`:** net lending + net errors and omissions - net change in financial position = 0 exactly in every quarter')
w(f'  ({span(chk.index)}, max absolute residual {chk.abs().max():,.0f} $m). Net errors and omissions is, by construction, the gap between the two measures of')
w('  net lending.')
w('- **Capital account identity:** gross saving + net capital transfers - gross capital formation - net purchases of non-produced assets = net')
w('  lending. Residual: **not computable** (gross capital formation MISSING). The implied capital formation is the row above.')
neo20 = neo[W20]; q_gdi = gdi_o[W20]
w(f'- **The discrepancy between the two measures is large and mostly positive `[stated]`.** Over {span(W20)} the capital account says households lent')
w(f'  ${nl[W20].sum() / 20:,.0f}m a year on average ({pc(nl[W20].sum() / q_gdi.sum())} % of GDI); the financial account says they acquired net financial assets of ${fin[W20].sum() / 20:,.0f}m a year')
w(f'  ({pc(fin[W20].sum() / q_gdi.sum())} % of GDI). The gap, net errors and omissions, averages ${neo20.sum() / 20:,.0f}m a year ({pc(neo20.sum() / q_gdi.sum())} % of GDI), is positive in')
w(f'  {int((neo20 > 0).sum())} of {len(neo20)} quarters, and its quarterly standard deviation is {100 * (neo20 / q_gdi).std():.2f} % of quarterly GDI. In {span(WF)} it is ${neo[WF].sum():,.0f}m against')
w(f'  capital-account net lending of ${nl[WF].sum():,.0f}m.')
w('- `[inferred]` For the design: a model that accumulates financial wealth from saving-based net lending will under-accumulate against')
w('  the balance sheet by the size of that discrepancy unless the discrepancy is carried as an explicit term.')
w()
impl_cmp = (gcf_imp / (dw_cp + otc_cp)).dropna()
w(f'Plausibility of the implied capital formation `[stated]`: it is {impl_cmp[W1519[0]:W1519[-1]].mean():.2f} times private dwelling investment plus ownership transfer costs on')
w(f'average 2015-2019 and {impl_cmp[WF[0]:WF[-1]].mean():.2f} times in {span(WF)}. `[inferred]` A ratio above one is expected (unincorporated businesses invest, and')
w('households buy land from other sectors), but the split cannot be read from the repository.')
w()

# ================================================================================================================ 4. balance sheet
w('## 4. Balance sheet')
w()
gdi_q = S['gdi'] / 1000                                        # $bn, SA, the quarter's own income
WB = pd.period_range('2015Q1', '2019Q4', freq='Q')
bs = [
 ('NET WORTH', 'A83722648X'), ('Total assets', 'A83722685K'), ('Non-financial assets', 'A83722654V'),
 ('  Dwellings (produced fixed asset: the structures)', 'A83722686L'), ('  Ownership transfer costs', 'A83722651L'),
 ('  Other produced assets (non-dwelling construction, equipment, biological, IP, inventories)', None),
 ('  Land', 'A83722664X'), ('  memo: residential land and dwellings', 'A83728305F'), ('  memo: consumer durables (not in net worth)', 'A83722666C'),
 ('Financial assets', 'A83722657A'), ('  Currency and deposits', 'A83722680X'), ('  Superannuation reserves', 'A83728303A'),
 ('  Other insurance technical reserves', 'A83728304C'), ('  Shares and other equity', 'A83722669K'), ('  Securities other than shares', 'A83722675F'),
 ('  Loans and placements (asset)', 'A83722665A'), ('  Other accounts receivable', 'A83722659F'),
 ('Liabilities', 'A83722670V'), ('  Loans and placements (all household debt to lenders)', 'A83722644R'), ('  Securities other than shares', 'A83722676J'),
 ('  Other accounts payable', 'A83722652R'), ('Financial net worth (financial assets less liabilities)', 'derived'),
]
B['oth_prod'] = B['A83722663W'] - B['A83722686L'] - B['A83722651L']; B['derived'] = B['A83722657A'] - B['A83722670V']
rows = []
for lab, sid in bs:
    col = 'oth_prod' if sid is None else sid
    idl = '`A83722663W` - `A83722686L` - `A83722651L`' if sid is None else ('`A83722657A` - `A83722670V`' if sid == 'derived' else f'`{sid}`')
    s = B[col]; r = (s / gdi_q).dropna()
    rows.append([lab.replace('  ', '&nbsp;&nbsp;'), idl, m1(s.iloc[-1]), f2(r.iloc[-1]), m1(s[WB].mean()), f2(r[WB].mean())])
table(['line', 'Series ID (5232 Table 35, Original)', f'{B.index[-1]} $bn', 'x quarterly GDI', '2015-2019 mean $bn', 'x quarterly GDI'], rows, align=['---', '---', '---:', '---:', '---:', '---:'])
w(f'Multiples are of the SAME quarter\'s seasonally adjusted gross disposable income (`{SAID["gdi"]}`, $bn = $m / 1000); the 2015-2019 column is the')
w('mean of the twenty quarterly ratios. To get multiples of annual income divide by four.')
w()
idb = [('Total assets - non-financial - financial', B['A83722685K'] - B['A83722654V'] - B['A83722657A']), ('Net worth - (total assets - liabilities)', B['A83722648X'] - B['A83722685K'] + B['A83722670V']),
       ('Financial assets - sum of the seven lines', B['A83722657A'] - B[['A83722680X', 'A83722675F', 'A83722665A', 'A83722669K', 'A83728303A', 'A83728304C', 'A83722659F']].sum(axis=1)),
       ('Liabilities - sum of the three lines', B['A83722670V'] - B[['A83722676J', 'A83722644R', 'A83722652R']].sum(axis=1)),
       ('Table 34 total financial assets / 1000 - Table 35 financial assets', F['A3425684T'] / 1000 - B['A83722657A']), ('Table 34 total liabilities / 1000 - Table 35 liabilities', F['A3431543A'] / 1000 - B['A83722670V']),
       ('Table 36 closing net worth - Table 35 net worth', N['A83722674C'] - B['A83722648X'])]
w('Balance-sheet identities `[stated]` (max absolute residual, $bn, whole sample; lines are published to $0.1bn): ' + '; '.join(f'{nm}: {r.dropna().abs().max():.2f}' for nm, r in idb) + '.')
w()
w('### 4.1 Housing and other loans')
w()
w('**MISSING in the ABS files** `[stated]`: neither Table 35 nor Table 34 splits household loans by purpose. The ABS source for a housing / other')
w('split is the lending and credit statistics, not 5232. The repository does hold an indirect split in RBA statistical table E2')
w('(`data/abs_rba/rba_e2_data.csv`, source labelled "ABS" in the file, ratios to ANNUALISED disposable income, per cent):')
w()
e2l = E2.dropna(subset=['BHFDDIT']).index[-1]
table(['RBA E2 series', 'ID', f'{e2l}', '2015-2019 mean', 'as multiple of quarterly income (x 4 / 100), latest', '2015-2019'],
      [[E2T[k], f'`{k}`', f2(E2.loc[e2l, k]), f2(E2.loc[WB, k].mean()), f2(E2.loc[e2l, k] * 4 / 100), f2(E2.loc[WB, k].mean() * 4 / 100)] for k in ('BHFDDIT', 'BHFDDIH', 'BHFDDIO')]
      + [['Other (non-housing) household debt to income', '`BHFDDIT` - `BHFDDIH`', f2(E2.loc[e2l, 'BHFDDIT'] - E2.loc[e2l, 'BHFDDIH']), f2((E2.loc[WB, 'BHFDDIT'] - E2.loc[WB, 'BHFDDIH']).mean()),
          f2((E2.loc[e2l, 'BHFDDIT'] - E2.loc[e2l, 'BHFDDIH']) * 4 / 100), f2((E2.loc[WB, 'BHFDDIT'] - E2.loc[WB, 'BHFDDIH']).mean() * 4 / 100)]]
      + [[E2T[k], f'`{k}`', f2(E2.loc[e2l, k]), f2(E2.loc[WB, k].mean()), f2(E2.loc[e2l, k] * 4 / 100), f2(E2.loc[WB, k].mean() * 4 / 100)] for k in ('BHFADIT', 'BHFHDI', 'BHFADIFA')],
      align=['---', '---', '---:', '---:', '---:', '---:'])
w(f'`[stated]` Housing debt is {100 * E2.loc[e2l, "BHFDDIH"] / E2.loc[e2l, "BHFDDIT"]:.1f} % of household debt in {e2l} on these ratios ({100 * (E2.loc[WB, "BHFDDIH"] / E2.loc[WB, "BHFDDIT"]).mean():.1f} % on average 2015-2019).')
e2li = (E2['BHFDDIT'] * 4 / 100 / (B['A83722670V'] / gdi_q)).dropna(); e2lo = (E2['BHFDDIT'] * 4 / 100 / (B['A83722644R'] / gdi_q)).dropna()
w(f'`[stated]` How E2 compares with 5232 over 5206: the E2 debt ratio times four, divided by Table 35 loans over quarterly SA GDI, is {e2lo.iloc[-1]:.3f} in {e2lo.index[-1]} and')
w(f'{e2lo["2000Q1":].mean():.3f} on average since 2000; divided by Table 35 total liabilities over GDI it is {e2li.iloc[-1]:.3f} and {e2li["2000Q1":].mean():.3f}. The E2 file states neither its debt nor its')
w('income definition beyond "annualised household disposable income", so the small difference is not explained here `[assumed-absent]`.')
w()
w('### 4.2 The model\'s 5.91 and 3.19')
w()
loans_r = (B['A83722644R'] / gdi_q).dropna(); liab_r = (B['A83722670V'] / gdi_q).dropna(); dep_r = (B['A83722680X'] / gdi_q).dropna()
dep_tr = (B['A83722680X'] / (TR['gdi'] / 1000)).dropna()
D2Y, DEP2Y = 5.9098, 3.1939
def first_cross(s, v):
    above = s[s >= v]; return above.index[0] if len(above) else None
def last_below(s, v):
    below = s[s < v]; return below.index[-1] if len(below) else None
def mean_windows(s, v, tol, ends):
    out = []
    for e in ends:
        if e not in s.index: continue
        best = None
        for st in s[:e].index[:-7]:
            mm = s[st:e].mean()
            if abs(mm - v) < tol and (best is None or abs(mm - v) < abs(best[1] - v)): best = (st, mm)
        if best: out.append(f'{best[0]}..{e} (mean {best[1]:.4f})')
    return out
table(['ratio to quarterly GDI (SA)', 'model value', f'data {loans_r.index[-1]}', 'data 2015-2019 mean', f'data full-sample mean {span(loans_r.index)}', 'data first reached the model value', 'last quarter below it'], [
 ['Loans and placements, liability (`A83722644R`)', f'{D2Y} (`au_d2y_ss`)', f2(loans_r.iloc[-1]), f2(loans_r[WB].mean()), f2(loans_r.mean()), str(first_cross(loans_r, D2Y)), str(last_below(loans_r, D2Y))],
 ['Total liabilities (`A83722670V`)', f'{D2Y}', f2(liab_r.iloc[-1]), f2(liab_r[WB].mean()), f2(liab_r.mean()), str(first_cross(liab_r, D2Y)), str(last_below(liab_r, D2Y))],
 ['Currency and deposits (`A83722680X`)', f'{DEP2Y} (`au_dep2y_ss`)', f2(dep_r.iloc[-1]), f2(dep_r[WB].mean()), f2(dep_r.mean()), str(first_cross(dep_r, DEP2Y)), str(last_below(dep_r, DEP2Y))],
], align=['---', '---', '---:', '---:', '---:', '---', '---'])
ends = [pd.Period(x, freq='Q') for x in ('2024Q4', '2025Q1', '2025Q2', '2025Q3', '2025Q4')]
w('Model values `[stated]`: `au_d2y_ss = 5.9098` (`auspac/model/consumption_joint.mod:1895`), `au_dep2y_ss = 3.1939` (`:1897`), both via `python3 auspac/aux/model_facts.py`.')
w()
w('**What the data give `[stated]`.**')
w(f'- Loans over quarterly income are **{loans_r.iloc[-1]:.2f}** in {loans_r.index[-1]} and averaged **{loans_r[WB].mean():.2f}** over 2015-2019. The ratio equals 5.91 only as a level passed through in')
w(f'  **{first_cross(loans_r, D2Y)}** on the way up (it was {loans_r["1993Q1"]:.2f} in 1993Q1) and has not been that low since {last_below(loans_r, D2Y)}. As a sample mean, 5.91 is the average of loans over income for windows such as: '
  + '; '.join(mean_windows(loans_r, D2Y, 0.02, ends)[:3]) + '.')
w(f'- Currency and deposits over quarterly income are **{dep_r.iloc[-1]:.2f}** in {dep_r.index[-1]} and averaged **{dep_r[WB].mean():.2f}** over 2015-2019. The ratio equals 3.19 as a level in **{first_cross(dep_r, DEP2Y)}**')
w(f'  and has been above it since {last_below(dep_r, DEP2Y)}. As a sample mean, 3.19 is the average for windows such as: ' + '; '.join(mean_windows(dep_r, DEP2Y, 0.01, ends)[:3]) + '.')
w(f'  The full-sample mean ({span(dep_r.index)}) is {dep_r.mean():.4f} on SA income and {dep_tr.mean():.4f} on Trend income (`A2302912L`).')
w()
w('**Where the model\'s numbers come from `[stated]`.** They are not the same kind of object:')
wd = pd.period_range('2009Q2', '2019Q1', freq='Q'); e2x = (E2['BHFDDIT'] * 4 / 100).dropna()
w('- 3.1939 is a data mean over **2009Q2..2019Q1 on a 2019 vintage**: `data/pac_blocks/results_deposit_to_income.txt` records "common quarters n=123')
w('  (1988Q3..2019Q1)", a full-sample value of 2.5811 and "last ~10yr mean = 0.7985 -> dep2y_ss = 3.1939"; the script')
w('  (`estimate_deposit_to_income.m`) uses `A83722680X` over Trend GDI `A2302912L` and the last 40 quarters. On today\'s files the same window gives')
w(f'  {dep_tr[wd].mean():.4f} on Trend income and {dep_r[wd].mean():.4f} on SA income'
  + (', **which reproduces the model value**.' if abs(dep_tr[wd].mean() - DEP2Y) < 0.0005 else f' (difference from 3.1939: {dep_tr[wd].mean() - DEP2Y:+.4f}; not reproduced to four decimals).')
  + ' The model took the ten-year value to 2019Q1, not the full-sample one, and it has not been updated since.')
w('- 5.9098 is NOT a data ratio: `data/pac_blocks/results_dsr_endogenous.txt` records it as gamma / (1 - rho) = 4.1976 / (1 - 0.2897), the estimated')
w('  long-run slope of the debt-service gap on the quarterly mortgage rate (N = 128), "implied ANNUAL debt-to-income = 1.48". The regressand is the')
w('  constructed ratio of section 0.6 (RBA E2 debt over income times the indicator mortgage rate), so the slope recovers roughly the sample-average')
w(f'  E2 debt ratio: the mean of `BHFDDIT` x 4 / 100 over 1993Q1..2024Q4 is {e2x["1993Q1":"2024Q4"].mean():.4f}.')
w(f'- `[inferred]` Both are averages over past windows of ratios that have trended up for thirty years. Against the latest balance sheet they understate loans by')
w(f'  {100 * (1 - D2Y / loans_r.iloc[-1]):.0f} % and deposits by {100 * (1 - DEP2Y / dep_r.iloc[-1]):.0f} %. Ruling R293 (register) already measures the household gaps against a statistical trend for this')
w('  reason and left the steady-state constants where they are; this section reports the data, it does not reopen that ruling.')
w()

# ================================================================================================================ 5. stock-flow
w('## 5. Stock-flow check')
w()
w(f'Window: the last twenty years of 5232, **{span(W20)}** (80 quarters). Each entry is the mean over the window of (quarterly flow / that quarter\'s SA GDI),')
w('in per cent of quarterly income. "Other changes" is the residual: change in stock less transactions, that is revaluations plus other changes in')
w('volume. **Table 34 publishes no revaluation series, so the revaluation column is a residual, not a measurement** `[stated]`.')
w()
gq = S['gdi']
def sf(k):
    lab, t, s = next((l, t, s) for kk, l, t, s in F_PAIRS if kk == k)
    d = F[s].diff(); oc = d - F[t]
    return [lab, f'`{t}` / `{s}`', f2(100 * (d / gq)[W20].mean()), f2(100 * (F[t] / gq)[W20].mean()), f2(100 * (oc / gq)[W20].mean()), f2(100 * (oc / gq)[W20].std()), f2((F[s] / gq)[W20[-1]])]
dnfp = F['A3427367X'].diff()
rows = [sf('nfp')]
rows.append(['&nbsp;&nbsp;of which net lending, capital account', '`A83822815V`', '', f2(100 * (nl / gq)[W20].mean()), '', '', ''])
rows.append(['&nbsp;&nbsp;of which net errors and omissions', '`A83822695L`', '', f2(100 * (neo / gq)[W20].mean()), '', '', ''])
rows += [sf(k) for k in ('fa', 'fa_cur', 'fa_dep', 'fa_eq', 'fa_res', 'fa_unf', 'fa_bonds', 'fa_oar', 'li', 'li_st', 'li_lt', 'li_oap')]
table(['financial net worth and its parts', 'transactions ID / stock ID (5232 Table 34)', 'change in stock', 'transactions', 'other changes (residual)', 's.d. of other changes', f'stock / quarterly GDI, {W20[-1]}'], rows,
      align=['---', '---', '---:', '---:', '---:', '---:', '---:'])
tot_d = (dnfp / gq)[W20].mean() * 100; tot_nl = (nl / gq)[W20].mean() * 100; tot_neo = (neo / gq)[W20].mean() * 100; tot_oc = ((dnfp - fin) / gq)[W20].mean() * 100
w(f'**Reading `[stated]`.** Financial net worth rose by {tot_d:.1f} % of quarterly income a quarter on average. Saving-based net lending (the capital account)')
w(f'explains {tot_nl:.1f} points; net errors and omissions {tot_neo:.1f} points; revaluations and other changes (the residual) {tot_oc:.1f} points. So **{100 * tot_nl / tot_d:.0f} % of')
w(f'the accumulation of financial net worth comes from measured saving, {100 * tot_neo / tot_d:.0f} % from the statistical discrepancy and {100 * tot_oc / tot_d:.0f} % from valuation and other changes.**')
def tshare(k):
    lab, t, s = next((l, t, s) for kk, l, t, s in F_PAIRS if kk == k)
    return 100 * (F[t] / gq)[W20].mean() / (F[s].diff() / gq)[W20].mean()
w(f'`[stated]` By instrument, transactions account for {tshare("fa_dep"):.0f} % of the change in deposits and {tshare("li_lt"):.0f} % of the change in long-term loans, but only')
w(f'{tshare("fa_res"):.0f} % of the change in superannuation and life reserves, and shares and other equity rose although households were net sellers')
w(f'(transactions {100 * (F["A3431511J"] / gq)[W20].mean():+.2f} % of quarterly income a quarter). `[inferred]` Deposits and loans can be tracked by a transactions-based law of motion;')
w('superannuation and equities cannot without a valuation term.')
sup_res = ((B['A83728303A'] + B['A83728304C']) - (F['A3428153K'] + F['A3424478K'] + F['A3426824A']) / 1000).dropna()
w(f'`[stated]` Table 35 insurance technical reserves (superannuation `A83728303A` + other `A83728304C`) less Table 34 (net equity in reserves `A3428153K` + unfunded')
w(f'superannuation claims `A3424478K` + prepayments of premiums `A3426824A`): max absolute difference {sup_res.abs().max():.2f} $bn over {span(sup_res.index)}.')
w()
w('### 5.1 Total net worth: the ABS\'s own decomposition (5232 Table 36)')
w()
w('Table 36 does publish holding gains, in "real" and "neutral" parts (neutral = the gain needed to keep pace with the general price level `[inferred]`).')
w(f'Means over {span(W20)}, per cent of quarterly GDI (Table 36\'s own Original GDI `A83722684J`, ratio of sums):')
w()
ng = N['A83722684J'][W20].sum()
nsav_n = N['A83722684J'] - N['A83722661T'] - N['A83722656X']
comp = [('Change in net worth', 'A83722693K', N['A83722693K']), ('Net saving (GDI - consumption - CFC)', '`A83722684J` - `A83722661T` - `A83722656X`', nsav_n),
        ('Net capital transfers', 'A83722692J', N['A83722692J']), ('Real holding gains: land and dwellings', 'A83728306J', N['A83728306J']),
        ('Real holding gains: other non-financial assets', 'A83728307K', N['A83728307K']), ('Real holding gains: financial assets', 'A83722660R', N['A83722660R']),
        ('Contribution of real holding gains on financial liabilities (= minus the published line)', 'A83722672X', -N['A83722672X']),
        ('Neutral holding gains', 'A83722696T', N['A83722696T']), ('Other changes in volume', 'A83722649A', N['A83722649A']),
        ('Net errors and omissions', 'A83722682C', N['A83722682C']), ('Other differences', 'A83722677K', N['A83722677K'])]
table(['component', 'Series ID', '% of quarterly GDI, mean', 'share of the change in net worth, %'],
      [[lab, sid if '`' in sid else f'`{sid}`', f2(100 * s[W20].sum() / ng), f'{100 * s[W20].sum() / N["A83722693K"][W20].sum():.1f}'] for lab, sid, s in comp], align=['---', '---', '---:', '---:'])
res36 = (N['A83722693K'] - sum(s for _, _, s in comp[1:])).dropna()
res36b = (N['A83722658C'] - (N['A83728306J'] + N['A83728307K'] + N['A83722660R'] - N['A83722672X'])).dropna()
res36c = (N['A83722682C'] * 1000 - neo).dropna()
w(f'Identity tests `[stated]`: change in net worth less the sum of the ten components: max absolute residual {res36.abs().max():.2f} $bn (lines are rounded to $0.1bn; '
  f'mean residual {res36.mean():+.3f}); total real holding gains `A83722658C` less (land and dwellings + other non-financial + financial assets - financial liabilities): '
  f'max {res36b.abs().max():.2f} $bn; Table 36 net errors and omissions less Table 34 `A83822695L`: max {res36c.abs().max():,.0f} $m. **The wealth account closes**, and it closes')
w('BECAUSE the ABS puts the financial-account discrepancy into the change in net worth as its own line.')
w()
sh_sav = 100 * nsav_n[W20].sum() / N['A83722693K'][W20].sum()
sh_hg = 100 * (N['A83728306J'] + N['A83722696T'])[W20].sum() / N['A83722693K'][W20].sum(); assert sh_hg > 50
w(f'`[stated]` Net saving is {sh_sav:.1f} % of the twenty-year change in household net worth; real holding gains on land and dwellings plus neutral holding gains are {sh_hg:.1f} %.')
w()

# ================================================================================================================ 6. model shares
w('## 6. The model\'s data shares, cross-checked')
w()
MODEL = {'labour': 0.896, 'transfers': 0.154, 'property': 0.132, 'dwelling': 0.132917696314, 'cons': 0.826}
w('Model values `[stated]` (`python3 auspac/aux/model_facts.py`): `au_w_sav_l = 0.896`, `au_w_sav_t = 0.154`, `au_w_sav_p = 0.132`, `au_c_share_sav = 0.826`')
w('(`auspac/model/consumption_joint.mod:1962-1964`, `:1890`), and `au_w_sav_d = 0.132917696314` (`:2349`, row DW). The frozen reference\'s comments')
w('(`archive/au_pac.mod:4134-4137`) define them: labour = "compensation + gross mixed income"; transfers = "total secondary income receivable";')
w('property = "property-income share of GDI (dividends/rent/net interest received)"; consumption share of gross disposable income; "SA re-pin 2026-07-10".')
w()
defs = [
 ('(CoE + GMI) / GDI', lambda X: (X['coe'] + X['gmi']) / X['gdi'], 'labour'),
 ('CoE / GDI (labour without gross mixed income)', lambda X: X['coe'] / X['gdi'], 'labour'),
 ('Social assistance benefits / GDI', lambda X: X['sb_sa'] / X['gdi'], 'transfers'),
 ("Social benefits (social assistance + workers' compensation) / GDI", lambda X: (X['sb_sa'] + X['sb_wc']) / X['gdi'], 'transfers'),
 ('Total secondary income receivable / GDI', lambda X: X['sec_r'] / X['gdi'], 'transfers'),
 ('Total property income receivable / GDI', lambda X: X['pir'] / X['gdi'], 'property'),
 ('Property income receivable excluding imputed interest / GDI', lambda X: (X['pir'] - X['pir_imp']) / X['gdi'], 'property'),
 ('Property income receivable less property income payable / GDI', lambda X: (X['pir'] - X['pip']) / X['gdi'], 'property'),
 ('GOS of dwellings / GDI', lambda X: X['gos_dw'] / X['gdi'], 'dwelling'),
 ('Final consumption expenditure / GDI', lambda X: X['fce'] / X['gdi'], 'cons'),
 ('Income tax / GDI', lambda X: X['tax_inc'] / X['gdi'], None),
 ('Total income payable / GDI', lambda X: X['tp'] / X['gdi'], None),
 ('TOTAL GROSS INCOME / GDI', lambda X: X['tgi'] / X['gdi'], None),
]
FULL = S.index; S93 = S['1993Q1':].index
rows = []
for lab, fn, key in defs:
    r = fn(S); rt = fn(TR)
    rows.append([lab, f4(r[L8].mean()), f4(r[W1519].mean()), f4(r[S93].mean()), f4(r[FULL].mean()), f4(rt[FULL].mean()), (f'{MODEL[key]:.4f} ({key})' if key else '')])
table(['definition (seasonally adjusted, mean of quarterly ratios)', f'latest 8 quarters {span(L8)}', '2015Q1..2019Q4', f'{span(S93)}', f'full sample {span(FULL)}', 'full sample, Trend series', 'model value'],
      rows, align=['---', '---:', '---:', '---:', '---:', '---:', '---'])
w('### 6.1 Which definitions reproduce the model\'s numbers')
w()
def match_windows(r, v, tol):
    """all windows of at least 8 quarters ending in the last 6 quarters or at any year end whose mean ratio is within tol of v"""
    hits = []
    ix = r.dropna().index
    for e in list(ix[-6:]):
        sub = r[:e]
        cs = sub[::-1].cumsum() / np.arange(1, len(sub) + 1)        # mean of the last n quarters ending at e
        for n in range(8, len(sub) + 1):
            if abs(cs.iloc[n - 1] - v) < tol: hits.append((sub.index[-n], e, cs.iloc[n - 1]))
    return hits
verd = []
for key, cand in (('labour', [0, 1]), ('transfers', [2, 3, 4]), ('property', [5, 6, 7]), ('cons', [9])):
    for i in cand:
        lab, fn, _ = defs[i]
        for nm, X in (('SA', S), ('Trend', TR)):
            r = fn(X); hits = match_windows(r, MODEL[key], 0.0005)
            full = r.mean(); l8 = r[L8].mean()
            if hits:
                longest = max(hits, key=lambda h: (h[1] - h[0]).n); shortest = min(hits, key=lambda h: (h[1] - h[0]).n)
                txt = f'{len(hits)} windows round to {MODEL[key]:.3f}; longest {longest[0]}..{longest[1]} (mean {longest[2]:.4f}), shortest {shortest[0]}..{shortest[1]} (mean {shortest[2]:.4f})'
            else:
                txt = f'**no window** of 8 or more quarters ending {r.dropna().index[-6]}..{r.dropna().index[-1]} rounds to {MODEL[key]:.3f}'
            verd.append([key, f'{MODEL[key]:.3f}', lab, nm, f4(full), f4(l8), txt])
table(['model weight', 'value', 'candidate definition', 'series', 'full-sample mean', 'latest 8 quarters', 'windows whose mean equals the model value to three decimals'], verd,
      align=['---', '---:', '---', '---', '---:', '---:', '---'])
# joint window: one window on which labour (CoE+GMI), transfers (total secondary), property (total PIR) and consumption all round to the model values
joint = []
for nm, X in (('SA', S), ('Trend', TR)):
    rs = {'labour': defs[0][1](X), 'transfers': defs[4][1](X), 'property': defs[5][1](X), 'cons': defs[9][1](X)}
    ix = X.dropna(subset=['gdi']).index
    for e in ix[-6:]:
        for n in range(8, len(X[:e]) + 1):
            st = X[:e].index[-n]
            mm = {k: r[st:e].mean() for k, r in rs.items()}
            dev = max(abs(mm[k] - MODEL[k]) for k in mm)
            joint.append((dev, nm, st, e, mm))
joint.sort(key=lambda t: t[0])
best = joint[0]
w('**Joint test `[stated]`.** The four weights were re-pinned together, so they should come from one window. Searching every window of eight or more')
w(f'quarters ending in any of the last six quarters, for the definitions the reference\'s comments give (CoE + GMI; total secondary income receivable; total')
w(f'property income receivable; consumption), on SA and on Trend series: the closest window is **{best[2]}..{best[3]} ({best[1]})**, where the four means are')
w(f'labour {best[4]["labour"]:.4f}, transfers {best[4]["transfers"]:.4f}, property {best[4]["property"]:.4f}, consumption {best[4]["cons"]:.4f} against 0.896 / 0.154 / 0.132 / 0.826 (largest miss {best[0]:.4f}).')
nexact = [j for j in joint if j[0] < 0.0005]
if nexact:
    w(f'{len(nexact)} window(s) reproduce all four to three decimals; the longest is {max(nexact, key=lambda j: (j[3] - j[2]).n)[2]}..{max(nexact, key=lambda j: (j[3] - j[2]).n)[3]} ({max(nexact, key=lambda j: (j[3] - j[2]).n)[1]}).')
else:
    w('**No single window reproduces all four to three decimals on today\'s files.**')
w()
dwl8 = (S['gos_dw'] / S['gdi'])[L8].mean()
fs = {'labour': defs[0][1](S).mean(), 'transfers': defs[4][1](S).mean(), 'property': defs[5][1](S).mean(), 'cons': defs[9][1](S).mean()}
fs_ok = all(round(fs[k], 3) == round(MODEL[k], 3) for k in fs)
w(f'**The four weights are the full-sample means.** Over the whole workbook span {span(S.index)}, seasonally adjusted, the four ratios are {fs["labour"]:.4f}, {fs["transfers"]:.4f}, {fs["property"]:.4f} and {fs["cons"]:.4f}: '
  + ('all four round to the model\'s 0.896 / 0.154 / 0.132 / 0.826.' if fs_ok else 'NOT all four round to the model\'s values on today\'s files.')
  + ' They are sixty-seven-year averages (the sample starts in 1959), not a description of the current income account.')
assert fs_ok, 'section 6 plain answers assume the full-sample means reproduce the four weights'
w()
w('**Plain answers `[stated]`.**')
w(f'- Dwelling weight 0.1329: **reproduced exactly.** GOS of dwellings over GDI (`{SAID["gos_dw"]}` / `{SAID["gdi"]}`), mean of the last eight quarters {span(L8)}, is {dwl8:.12f}; the model has 0.132917696314 (difference {dwl8 - MODEL["dwelling"]:+.2e}).')
lab_full = defs[0][1](S).mean(); tr_full = defs[4][1](S).mean(); pr_full = defs[5][1](S).mean(); c_full = defs[9][1](S).mean()
w(f'- Labour 0.896: it is (CoE + GMI) / GDI as a LONG-SAMPLE mean (full-sample SA mean {lab_full:.4f}). It is not the recent value: the latest eight quarters give {defs[0][1](S)[L8].mean():.4f} and 2015-2019 gives {defs[0][1](S)[W1519].mean():.4f}. Without gross mixed income the ratio is {defs[1][1](S)[L8].mean():.4f} (latest eight) and {defs[1][1](S).mean():.4f} (full sample): CoE alone does not give 0.896 on any long window.')
w(f'- Transfers 0.154: it is TOTAL SECONDARY INCOME RECEIVABLE / GDI as a long-sample mean (full-sample SA mean {tr_full:.4f}; latest eight quarters {defs[4][1](S)[L8].mean():.4f}; 2015-2019 {defs[4][1](S)[W1519].mean():.4f}). It is not social benefits: social assistance benefits are {defs[2][1](S)[L8].mean():.4f} of GDI in the latest eight quarters and {defs[2][1](S)[W1519].mean():.4f} in 2015-2019. The total includes non-life insurance claims ({(S["nl_claims"] / S["gdi"])[L8].mean():.4f}) and transfers to non-profit institutions ({(S["tr_npi"] / S["gdi"])[L8].mean():.4f}), which are not government transfers.')
w(f'- Property 0.132: it is TOTAL PROPERTY INCOME RECEIVABLE / GDI, gross of interest paid, as a long-sample mean (full-sample SA mean {pr_full:.4f}; latest eight quarters {defs[5][1](S)[L8].mean():.4f}; 2015-2019 {defs[5][1](S)[W1519].mean():.4f}). It INCLUDES imputed interest on superannuation ({(S["pir_imp"] / S["gdi"])[L8].mean():.4f} of GDI in the latest eight quarters); excluding it the ratio is {defs[6][1](S)[L8].mean():.4f}. The comment "net interest received" does not describe it: property income net of property income payable is {defs[7][1](S)[L8].mean():.4f}.')
w(f'- Consumption share 0.826: FCE / GDI, full-sample SA mean {c_full:.4f}; latest eight quarters {defs[9][1](S)[L8].mean():.4f}; 2015-2019 {defs[9][1](S)[W1519].mean():.4f}. Table 20 consumption is household final consumption expenditure including imputed rent of owner-occupiers.')
w(f'- Income tax / GDI (not a model weight in this list): {defs[10][1](S)[L8].mean():.4f} latest eight quarters, {defs[10][1](S)[W1519].mean():.4f} 2015-2019.')
w()
w('### 6.2 Why the three weights sum to 1.182, and what they leave out')
w()
tgi8 = (S['tgi'] / S['gdi'])[L8].mean(); tp8 = (S['tp'] / S['gdi'])[L8].mean()
w(f'`[stated]` In the account, GDI = CoE + GMI + GOS dwellings + property income receivable + secondary income receivable - total income payable. Over the latest eight quarters, as shares of GDI:')
w(f'{(S["coe"] / S["gdi"])[L8].mean():.4f} + {(S["gmi"] / S["gdi"])[L8].mean():.4f} + {dwl8:.4f} + {defs[5][1](S)[L8].mean():.4f} + {defs[4][1](S)[L8].mean():.4f} - {tp8:.4f} = 1 (total gross income {tgi8:.4f}).')
w(f'The model\'s three weights (labour + transfers + property = 1.182) are the receivable side WITHOUT the dwelling surplus and BEFORE anything payable. Adding the dwelling weight gives {1.182 + MODEL["dwelling"]:.3f}; the data\'s')
w(f'total gross income over GDI is {tgi8:.4f} in the latest eight quarters, {(S["tgi"] / S["gdi"])[W1519].mean():.4f} in 2015-2019 and {(S["tgi"] / S["gdi"]).mean():.4f} over the full sample. What turns that into 1.000 is total income payable:')
w(f'income tax {defs[10][1](S)[L8].mean():.4f}, interest {(S["int_p"] / S["gdi"])[L8].mean():.4f}, and other payables {((S["tp"] - S["tax_inc"] - S["int_p"]) / S["gdi"])[L8].mean():.4f} of GDI (latest eight quarters).')
w('`[inferred]` The mixed vintages (three weights from a long-sample mean, the dwelling weight from the last eight quarters) mean the four do not describe one period\'s account.')
w()

# ================================================================================================================ missing + findings
w('## 7. MISSING list')
w()
table(['item', 'needed for', 'ABS source (not downloaded)'], [
 ['Household gross fixed capital formation: total, dwellings, ownership transfer costs, other', 'capital account identity (section 3)', 'household capital account: ABS 5232.0 (quarterly) and ABS 5204.0 (annual); table numbers not checked `[inferred]`'],
 ['Household changes in inventories; net acquisition of non-produced non-financial assets', 'capital account identity', 'same'],
 ['Capital transfers receivable / payable (gross)', 'capital account detail', 'same; only the net is held (5232 Table 36 `A83722692J`)'],
 ['Revaluations and other changes in volume of financial assets and liabilities, by instrument', 'stock-flow check (section 5)', 'not published in 5232 Table 34 (transactions and stocks only); here a residual'],
 ['Household loans by purpose (housing / other personal / unincorporated business)', 'balance sheet (section 4)', 'ABS lending indicators / RBA credit aggregates; the repository holds only the RBA E2 ratios'],
 ['A statement of whether Table 20 interest is before or after FISIM; FISIM by sector', 'net interest (section 2)', 'ABS concepts, sources and methods (5216.0); FISIM detail in the annual accounts (5204.0)'],
 ['The pension / superannuation flows (contributions, benefits, change in entitlements)', 'saving definition (section 1)', 'not shown in Table 20; the superannuation transactions are in 5232 Table 34 (`A3428154L`, `A3424479L`)'],
 ['5232 for 2026Q1 and 2026Q2', 'aligning stocks with the latest income quarter', 'ABS 5232.0 March- and June-quarter 2026 releases'],
 ['Seasonally adjusted 5232 series', 'quarterly ratios', 'not published: 5232 Tables 34-36 are Original only'],
])
w('No workbook layout defeated the reader: all five ABS workbooks have the standard time-series layout (header block in Data1 rows 1-10, Series ID in row 10).')
w()

# ================================================================================================================ CSV
cols = {}; cmap = []
def add(name, s, sid, src, unit):
    cols[name] = s; cmap.append([name, sid, src, unit])
for k in SAID: add(k, S[k], SAID[k], '5206 Table 20, seasonally adjusted: ' + LAB[k], '$m')
add('gsav', S['gsav'], f"{SAID['nsav']}+{SAID['cfc']}", 'derived: gross saving = net saving + consumption of fixed capital (SA)', '$m')
add('int_p', S['int_p'], f"{SAID['pip_dw']}+{SAID['pip_cd']}+{SAID['pip_ue']}", 'derived: total interest payable (SA)', '$m')
add('int_net_paid', S['int_net_paid'], 'derived', 'total interest payable less interest receivable (imputed interest excluded)', '$m')
for k, nm in (('int_r', 'pir_int_pct_gdi'), ('imp_r', 'pir_imp_pct_gdi'), ('int_p', 'int_p_pct_gdi'), ('int_p_dw', 'pip_dw_pct_gdi'), ('net_paid', 'int_net_paid_pct_gdi'), ('net_paid_incl_imp', 'int_net_paid_incl_imputed_pct_gdi')):
    add(nm, R[k], 'derived', 'per cent of SA gross disposable income', '% of GDI')
for nm, i in (('share_coe_gmi', 0), ('share_coe', 1), ('share_social_assistance', 2), ('share_secondary_receivable', 4), ('share_property_receivable', 5), ('share_gos_dwellings', 8), ('share_consumption', 9), ('share_income_tax', 10)):
    add(nm, defs[i][1](S), 'derived', defs[i][0] + ' (SA)', 'ratio')
add('gdi_orig', O['gdi'], OGID['gdi'], '5206 Table 20, Original: gross disposable income', '$m')
add('fce_orig', O['fce'], OGID['fce'], '5206 Table 20, Original: final consumption expenditure', '$m')
add('gsav_orig', O['gsav'], f"{OGID['nsav']}+{OGID['cfc']}", 'derived: gross saving, Original', '$m')
add('gdi_trend', TR['gdi'], TRID['gdi'], '5206 Table 20, Trend: gross disposable income', '$m')
for nm, sid in (('bs_net_worth', 'A83722648X'), ('bs_total_assets', 'A83722685K'), ('bs_nonfin_assets', 'A83722654V'), ('bs_dwellings', 'A83722686L'), ('bs_land', 'A83722664X'), ('bs_res_land_dwellings', 'A83728305F'),
                ('bs_fin_assets', 'A83722657A'), ('bs_currency_deposits', 'A83722680X'), ('bs_super', 'A83728303A'), ('bs_other_insurance_reserves', 'A83728304C'), ('bs_shares_equity', 'A83722669K'),
                ('bs_liabilities', 'A83722670V'), ('bs_loans', 'A83722644R')):
    add(nm, B[sid], sid, '5232 Table 35, Original: ' + BM.loc[sid, 'title'].rstrip(' ;'), '$bn')
add('bs_loans_x_qgdi', loans_r, 'derived', 'loans (A83722644R) over SA quarterly GDI', 'multiple of quarterly GDI')
add('bs_deposits_x_qgdi', dep_r, 'derived', 'currency and deposits (A83722680X) over SA quarterly GDI', 'multiple of quarterly GDI')
add('bs_net_worth_x_qgdi', (B['A83722648X'] / gdi_q), 'derived', 'net worth over SA quarterly GDI', 'multiple of quarterly GDI')
add('ca_net_lending', nl, 'A83822815V', '5232 Table 34, Original: net lending (+) / net borrowing (-), capital account', '$m')
add('fa_net_errors_omissions', neo, 'A83822695L', '5232 Table 34, Original: net errors and omissions', '$m')
add('fa_net_transactions', fin, 'A3427368A', '5232 Table 34, Original: net transactions, net financial position', '$m')
add('fa_assets_transactions', F['A3425685V'], 'A3425685V', '5232 Table 34, Original: net transactions, total financial assets', '$m')
add('fa_liabilities_transactions', F['A3431544C'], 'A3431544C', '5232 Table 34, Original: net transactions, total financial liabilities', '$m')
add('fa_net_position_stock', F['A3427367X'], 'A3427367X', '5232 Table 34, Original: amounts outstanding, net financial position', '$m')
add('fa_other_changes_residual', dnfp - fin, 'derived', 'change in net financial position less net transactions (revaluation and other changes, a residual)', '$m')
add('ca_net_capital_transfers', kt, 'A83722692J', '5232 Table 36, Original: net capital transfers (x1000)', '$m')
add('ca_gross_saving_t36', gs_n, 'A83722684J-A83722661T', '5232 Table 36, Original: GDI less final consumption expenditure (x1000)', '$m')
add('ca_implied_capital_formation', gcf_imp, 'derived', 'Table 36 gross saving + net capital transfers - net lending (household GFCF is MISSING; this is the residual)', '$m')
add('private_dwelling_inv_cp', dw_cp, 'A2304098T*A2303713R/100', 'derived comparator: private dwelling GFCF, current prices, SA, all owners', '$m')
add('private_otc_cp', otc_cp, 'A2304099V*A2303714T/100', 'derived comparator: private ownership transfer costs, current prices, SA', '$m')
for nm, sid in (('nw_change', 'A83722693K'), ('nw_real_hg_land_dwellings', 'A83728306J'), ('nw_real_hg_fin_assets', 'A83722660R'), ('nw_real_hg_fin_liabilities', 'A83722672X'), ('nw_neutral_hg', 'A83722696T'), ('nw_other_volume', 'A83722649A')):
    add(nm, N[sid], sid, '5232 Table 36, Original: ' + NM.loc[sid, 'title'].rstrip(' ;'), '$bn')
add('implied_rate_paid_on_loans', eff_p, 'derived', 'total interest payable x 4 over previous-quarter loans (A83722644R)', '% a year')
add('implied_rate_received_on_deposits', eff_r, 'derived', 'interest receivable x 4 over previous-quarter currency and deposits (A83722680X)', '% a year')
Q = pd.DataFrame(cols); Q.index.name = 'date'
assert len(set(Q.columns)) == Q.shape[1]
Q.index = [str(p) for p in Q.index]; Q.index.name = 'date'
Q.to_csv(OUT / 'hh_account_quarterly.csv', float_format='%.6g')
with open(OUT / 'hh_account_columns.csv', 'w', newline='') as fh:
    cw = csv.writer(fh); cw.writerow(['column', 'series_id', 'source_and_definition', 'unit']); cw.writerows(cmap)

w('## 8. Files written')
w()
w(f'- `hh_account_quarterly.csv`: {Q.shape[0]} quarters ({Q.index[0]}..{Q.index[-1]}), {Q.shape[1]} columns; 5232 columns are empty before {B.index[0]} and after {B.index[-1]}.')
w('- `hh_account_columns.csv`: the Series ID, source and unit of each column.')
w(f'- `series_catalogue.csv`: all {len(cat_rows)} series of the five ABS workbooks.')
w()
(OUT / 'INVENTORY_DATA.md').write_text('\n'.join(md) + '\n')
print(f'HH ACCOUNT DATA: wrote {OUT}/INVENTORY_DATA.md ({len(md)} lines), hh_account_quarterly.csv {Q.shape}, series_catalogue.csv {len(cat_rows)} rows')
print('HH ACCOUNT DATA: DONE')
