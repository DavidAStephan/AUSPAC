#!/usr/bin/env python3
"""rescore_ir1.py -- IR1.7: re-derive every M finding's headline statistic on the IR1 comparator CSV beside the L169A as-is CSV.

For each finding, each candidate arm (real-held, '_neer' full-horizon pin = R161 (b), '_neerw' window pin = R161 (a)) and each regime,
prints  L169A value | IR1 value.  Renamed variables are mapped back for the L169A side (IR1.4: real_exchange_rate -> rer_gap_plus_bar,
real_wage -> wage_to_productivity, trade_balance -> trade_balance_volume). An arm absent from a CSV prints '-'. The verdict
(SURVIVES / GONE (instrument) / CHANGED) is written by hand in evidence/ir1/rescore.md from this table; this tool states numbers only.

  python3 rescore_ir1.py [--new CSV] [--old CSV] > ../evidence/ir1/rescore_numbers.md
"""
import argparse, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import ir_paths as P

HERE = os.path.dirname(os.path.abspath(__file__))
COMP = os.path.abspath(os.path.join(HERE, '..', '..', '..', '..', 'comparators/comparator_overlays_2026-09-29'))
OLDNAME = {'rer_gap_plus_bar': 'real_exchange_rate', 'wage_to_productivity': 'real_wage', 'trade_balance_volume': 'trade_balance'}
R3 = ('R0', 'HY', 'MCE')


def val(D, arm, reg, var, unit, st, old=False):
    v = OLDNAME.get(var, var) if old else var
    try:
        _, x = P.path_of(D, arm, reg, v, unit)
    except P.Refuse:
        return None
    k = st[0]
    if k == 'at':
        return (x[st[1]], st[1])
    lo, hi = (st[1], st[2]) if len(st) > 2 else (0, 40)
    w = list(range(lo, hi + 1))
    h = (min if k == 'min' else max)(w, key=lambda i: x[i])
    return (x[h], h)


def fmt(t):
    return '-' if t is None else f'{t[0]:+.3f}@{t[1]}'


ROWS = [
 ('M1', 'CPI y/y positive lobe after year 1', 'prod_1pct_sustained_fxfix', 'inflation_cpi', 'pct_yoy_pp', ('max', 4, 16)),
 ('M1', 'CPI y/y first lobe', 'prod_1pct_sustained_fxfix', 'inflation_cpi', 'pct_yoy_pp', ('min', 0, 6)),
 ('M1', 'GDP-deflator y/y max h<=8', 'prod_1pct_sustained_fxfix', 'inflation_gdp_deflator', 'pct_yoy_pp', ('max', 0, 8)),
 ('M1', 'potential at impact (C3 sizing)', 'prod_1pct_sustained_fxfix', 'potential_output', 'pct_dev_level', ('at', 0)),
 ('M1', 'FR-BDF 5.2.7 arm CPI y/y max h 6..16', 'prod_1pct_phased_ruleoff', 'inflation_cpi', 'pct_yoy_pp', ('max', 6, 16)),
 ('M2', 'CPI y/y overshoot h 12..30', 'mon_100bp', 'inflation_cpi', 'pct_yoy_pp', ('max', 12, 30)),
 ('M2', 'price level @30', 'mon_100bp', 'price_level', 'pct_dev_level', ('at', 30)),
 ('M2', 'unemployment second lobe h 16..30', 'mon_100bp', 'unemployment_rate', 'pp', ('min', 16, 30)),
 ('M3', 'nominal FX h=0', 'mon_100bp', 'exchange_rate', 'pct_dev_level', ('at', 0)),
 ('M3', 'nominal FX trough h 12..40', 'mon_100bp', 'exchange_rate', 'pct_dev_level', ('min', 12, 40)),
 ('M4', 'TP shock nominal FX max', 'tp_100bp_rho06', 'exchange_rate', 'pct_dev_level', ('max', 0, 40)),
 ('M4', 'TP shock business inv trough', 'tp_100bp_rho06', 'business_investment', 'pct_dev_level', ('min', 0, 40)),
 ('M4', 'TP shock total inv trough (paper object)', 'tp_100bp_rho06', 'total_investment', 'pct_dev_level', ('min', 0, 40)),
 ('M5', 'fuel 8q consumption max h<=8', 'oil_10pct_8q_ruleoff', 'consumption', 'pct_dev_level', ('max', 0, 8)),
 ('M5', 'fuel 8q GDP max h<=8', 'oil_10pct_8q_ruleoff', 'gdp', 'pct_dev_level', ('max', 0, 8)),
 ('M5', 'fuel sustained consumption @99', 'oil_10pct_sustained_fxfix', 'consumption', 'pct_dev_level', ('at', 99)),
 ('M6', 'mon consumption @40', 'mon_100bp', 'consumption', 'pct_dev_level', ('at', 40)),
 ('M6', 'sustained G output gap @99', 'fisc_1pct_sustained_fxfix', 'output_gap', 'pp', ('at', 99)),
 ('M6', 'sustained G potential @99', 'fisc_1pct_sustained_fxfix', 'potential_output', 'pct_dev_level', ('at', 99)),
 ('M6', 'sustained G policy @99', 'fisc_1pct_sustained_fxfix', 'policy_rate', 'pp_ann', ('at', 99)),
 ('M6', 'sustained G gov_consumption @99 (G pin)', 'fisc_1pct_sustained_fxfix', 'gov_consumption', 'pct_dev_level', ('at', 99)),
 ('M7', 'cost-push unemployment min', 'costpush_1pct_ruleoff', 'unemployment_rate', 'pp', ('min', 0, 8)),
 ('M7', 'cost-push unemployment max h 8..20', 'costpush_1pct_ruleoff', 'unemployment_rate', 'pp', ('max', 8, 20)),
 ('M7', 'productivity employment min h<=10', 'prod_1pct_sustained_fxfix', 'employment', 'pct_dev_level', ('min', 0, 10)),
 ('M7', 'productivity employment max h 10..20', 'prod_1pct_sustained_fxfix', 'employment', 'pct_dev_level', ('max', 10, 20)),
 ('M7', 'investment unemployment min h<=6', 'inv_1pctgdp_fxfix', 'unemployment_rate', 'pp', ('min', 0, 6)),
 ('M7', 'investment unemployment max h 8..20', 'inv_1pctgdp_fxfix', 'unemployment_rate', 'pp', ('max', 8, 20)),
 ('M7', 'fiscal rho0.9 unemployment max h 8..20', 'fisc_1pct_rho09_ruleoff', 'unemployment_rate', 'pp', ('max', 8, 20)),
 ('M7', 'ECB-MC TP employment min h<=15', 'tp_100bp_16q_ruleoff', 'employment', 'pct_dev_level', ('min', 0, 15)),
 ('M7', 'ECB-MC TP employment max h 16..40', 'tp_100bp_16q_ruleoff', 'employment', 'pct_dev_level', ('max', 16, 40)),
 ('M8', 'wdr AR0.9 exports h=0', 'wdr_ar09_1pctgdp_fxfix', 'exports', 'pct_dev_level', ('at', 0)),
 ('M8', 'wdr rho0.9 exports h=0', 'wdr_1pct_rho09_ruleoff', 'exports', 'pct_dev_level', ('at', 0)),
 ('M9', 'fuel 8q dwelling @3', 'oil_10pct_8q_ruleoff', 'dwelling_investment', 'pct_dev_level', ('at', 3)),
 ('M10', 'anticipated rate: business inv min h<19', 'mon_100bp_ant20', 'business_investment', 'pct_dev_level', ('min', 0, 18)),
 ('M11', 'R0 10y @16 (rate held 16q)', 'mon_100bp_16q_ruleoff', 'long_rate_10y', 'pp_ann', ('at', 16)),
 ('M11', 'R0 GDP trough (rate held 16q)', 'mon_100bp_16q_ruleoff', 'gdp', 'pct_dev_level', ('min', 0, 40)),
 ('M12', 'D.9 GDP-deflator pp_ann h0 (C3 sizing)', 'costpush_gdpd1pp_fiscfix', 'inflation_gdp_deflator', 'pp_ann', ('at', 0)),
 ('M12', 'D.9 VA inflation pp_ann h0', 'costpush_gdpd1pp_fiscfix', 'inflation_va', 'pp_ann', ('at', 0)),
 ('M12', 'FR-BDF 5.2.6 GDP-deflator y/y h0', 'costpush_1pct_ruleoff', 'inflation_gdp_deflator', 'pct_yoy_pp', ('at', 0)),
 ('M12', 'FR-BDF 5.2.6 VA inflation y/y h0 (like-for-like)', 'costpush_1pct_ruleoff', 'inflation_va', 'pct_yoy_pp', ('at', 0)),
 ('M12', 'FR-BDF 5.2.6 VA inflation y/y peak', 'costpush_1pct_ruleoff', 'inflation_va', 'pct_yoy_pp', ('max', 0, 12)),
 ('M13', 'fiscal rho0.9 GDP-defl pp_ann h0', 'fisc_1pct_rho09_ruleoff', 'inflation_gdp_deflator', 'pp_ann', ('at', 0)),
 ('M13', 'fiscal rho0.9 GDP-defl pp_ann h1', 'fisc_1pct_rho09_ruleoff', 'inflation_gdp_deflator', 'pp_ann', ('at', 1)),
 ('M13', 'fiscal rho0.9 consumption h1', 'fisc_1pct_rho09_ruleoff', 'consumption', 'pct_dev_level', ('at', 1)),
 ('M13', 'fiscal rho0.9 consumption h2', 'fisc_1pct_rho09_ruleoff', 'consumption', 'pct_dev_level', ('at', 2)),
 ('M14', 'cost-push business inv @14', 'costpush_1pct_ruleoff', 'business_investment', 'pct_dev_level', ('at', 14)),
 ('M14', 'cost-push dwelling @3', 'costpush_1pct_ruleoff', 'dwelling_investment', 'pct_dev_level', ('at', 3)),
 ('M14', 'cost-push dwelling @8', 'costpush_1pct_ruleoff', 'dwelling_investment', 'pct_dev_level', ('at', 8)),
 ('M14', 'cost-push wage/productivity @9', 'costpush_1pct_ruleoff', 'wage_to_productivity', 'pct_dev_level', ('at', 9)),
 ('M15', 'consumption shock potential @40', 'cons_1pctgdp_fxfix', 'potential_output', 'pct_dev_level', ('at', 40)),
 ('M16', 'investment shock policy h0', 'inv_1pctgdp_fxfix', 'policy_rate', 'pp_ann', ('at', 0)),
 ('M16', 'investment shock policy peak', 'inv_1pctgdp_fxfix', 'policy_rate', 'pp_ann', ('max', 0, 20)),
 ('M17', 'G 16q consumption min h<=15', 'fisc_1pct_16q_ruleoff', 'consumption', 'pct_dev_level', ('min', 0, 15)),
 ('M17', 'G 16q total investment min h<=15', 'fisc_1pct_16q_ruleoff', 'total_investment', 'pct_dev_level', ('min', 0, 15)),
 ('M17', 'G 16q price level @8', 'fisc_1pct_16q_ruleoff', 'price_level', 'pct_dev_level', ('at', 8)),
 ('M17', 'G 16q price level @15', 'fisc_1pct_16q_ruleoff', 'price_level', 'pct_dev_level', ('at', 15)),
 ('M17', 'G 16q output gap @15', 'fisc_1pct_16q_ruleoff', 'output_gap', 'pp', ('at', 15)),
 ('M18', 'FX 8q real gap state @99', 'fx_10pct_8q_ruleoff', 'rer_gap_plus_bar', 'pct_dev_level', ('at', 99)),
 ('M18', 'FX 8q price-deflated real FX @99 (new object)', 'fx_10pct_8q_ruleoff', 'real_exchange_rate', 'pct_dev_level', ('at', 99)),
 ('M18', 'FX 8q GDP @99', 'fx_10pct_8q_ruleoff', 'gdp', 'pct_dev_level', ('at', 99)),
 ('C1', 'wdr AR0.9 real gap state @99', 'wdr_ar09_1pctgdp_fxfix', 'rer_gap_plus_bar', 'pct_dev_level', ('at', 99)),
 ('C1', 'wdr AR0.9 GDP peak', 'wdr_ar09_1pctgdp_fxfix', 'gdp', 'pct_dev_level', ('max', 0, 40)),
 ('C1', 'wdr AR0.9 output gap @99', 'wdr_ar09_1pctgdp_fxfix', 'output_gap', 'pp', ('at', 99)),
 ('C1', 'cost-push real gap state @99', 'costpush_1pct_ruleoff', 'rer_gap_plus_bar', 'pct_dev_level', ('at', 99)),
]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--new', default=os.path.join(COMP, 'auspac_ddform.csv'))
    ap.add_argument('--old', default=os.path.join(COMP, 'asis_L169A', 'auspac_ddform_L169A_asis.csv'))
    a = ap.parse_args()
    N, O = P.load(a.new), P.load(a.old)
    print(f'# IR1.7 re-score numbers (tools/rescore_ir1.py)\n\nL169A: `{O["csv"]}`  \nIR1: `{N["csv"]}`\n')
    print('Cells: `L169A | IR1`. Conventions: real = the arm as named; neer = full-horizon nominal pin (R161 b); neerw = window pin (R161 a).\n')
    print('| finding | statistic | arm | variable | R0 | HY | MCE |\n|---|---|---|---|---|---|---|')
    for fid, lab, arm, var, unit, st in ROWS:
        for suf in ('', '_neer', '_neerw'):
            A = arm + suf
            cells = []
            for r in R3:
                o, n = val(O, A, r, var, unit, st, old=True), val(N, A, r, var, unit, st)
                cells.append('-' if o is None and n is None else f'{fmt(o)} \\| {fmt(n)}')
            if all(c == '-' for c in cells):
                continue
            print(f'| {fid} | {lab} | {A} | {var} [{unit}] | ' + ' | '.join(cells) + ' |')


if __name__ == '__main__':
    main()
