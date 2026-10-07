#!/usr/bin/env python3
"""reverify_ir0.py -- IR0.4: re-derive every numeric R (and V) claim of FINDINGS.md from the comparator CSV with ir_paths.

Each claim names candidate arms (the real-held arm AND its '_neer' clone where the reviewer did not say which -- SUMMARY_peaks.md reads
the '_neer' arm wherever the paper holds the nominal rate), regimes, a variable, a unit and a statistic. A claim MATCHES if some
candidate reproduces the reviewer's number within rounding: |auspac - claim| <= max(ATOL, RTOL*|claim|) and, for min/max claims with a
stated h, the same h within +/-1. Every candidate's value is printed, so a MATCH says WHICH arm/regime the reviewer read.

  python3 reverify_ir0.py > ../evidence/ir0/reverify_numbers.md
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import ir_paths as P

ATOL, RTOL = 0.0055, 0.03
D = P.load(P.DEFAULT_CSV)
R3 = ['R0', 'HY', 'MCE']


def nr(a):  # real-held and nominal-held candidates
    return [a, a + '_neer'] if (a, 'gdp') in D['units'] and (a + '_neer', 'gdp') in D['units'] else [a]


def path(arm, reg, var, unit):
    try:
        return P.path_of(D, arm, reg, var, unit)[1]
    except P.Refuse:
        return None


def stat(x, s):
    k = s[0]
    if k == 'at':
        return x[s[1]], s[1]
    H = s[1] if len(s) > 1 else 40
    w = x[:H + 1]
    if k == 'min':
        h = min(range(len(w)), key=lambda i: w[i]); return w[h], h
    if k == 'max':
        h = max(range(len(w)), key=lambda i: w[i]); return w[h], h
    if k == 'absmax':
        h = max(range(len(w)), key=lambda i: abs(w[i])); return w[h], h
    raise ValueError(k)


OUT = []


def claim(fid, text, arms, regs, var, unit, s, val, hclaim=None):
    """val: the reviewer's number. hclaim: the reviewer's h for min/max claims (None = not stated)."""
    cands = []
    for a in arms:
        for r in regs:
            for u in ([unit] if unit else sorted(D['units'].get((a, var), []))):
                x = path(a, r, var, u)
                if x is None:
                    continue
                v, h = stat(x, s)
                ok = abs(v - val) <= max(ATOL, RTOL * abs(val)) and (hclaim is None or abs(h - hclaim) <= 1)
                cands.append((ok, a, r, u, v, h))
    m = [c for c in cands if c[0]]
    verdict = 'MATCH' if m else ('NO DATA' if not cands else 'DIFFERS')
    sdesc = f"{s[0]}@{s[1]}" if s[0] == 'at' else f"{s[0]} h<={s[1] if len(s) > 1 else 40}"
    best = m if m else sorted(cands, key=lambda c: abs(c[4] - val))[:3]
    got = '; '.join(f"{a} {r} {u} {v:+.3f}@{h}" for _, a, r, u, v, h in best)
    OUT.append((fid, verdict, text, var, sdesc, f"{val:+.3f}" + (f"@{hclaim}" if hclaim is not None else ''), got))


# ------------------------------------------------------------------------------------------------ M1
A = 'prod_1pct_sustained_fxfix'
for h, v in zip([1, 2, 4, 6, 7, 10], [-0.118, -0.146, -0.038, 0.112, 0.137, 0.074]):
    claim('M1 V', 'CPI y/y R0', [A], ['R0'], 'inflation_cpi', 'pct_yoy_pp', ('at', h), v)
for h, v in zip([1, 2, 4, 6, 7], [-0.103, -0.096, 0.033, 0.111, 0.104]):
    claim('M1 V', 'CPI y/y MCE', [A], ['MCE'], 'inflation_cpi', 'pct_yoy_pp', ('at', h), v)
claim('M1 R', 'GDP-deflator infl R0 +0.11@4', nr(A), ['R0'], 'inflation_gdp_deflator', None, ('at', 4), 0.11)
claim('M1 R', 'GDP-deflator infl MCE +0.14@2', nr(A), ['MCE'], 'inflation_gdp_deflator', None, ('at', 2), 0.14)
claim('M1 R', 'GDP-deflator infl positive from Q1 (R0 h=1)', nr(A), ['R0'], 'inflation_gdp_deflator', 'pct_yoy_pp', ('at', 1), 0.0)
claim('M1 R', 'policy cut R0 -0.10', nr(A), ['R0'], 'policy_rate', 'pp_ann', ('min',), -0.10)
claim('M1 R', 'policy cut MCE -0.02', nr(A), ['MCE'], 'policy_rate', 'pp_ann', ('min',), -0.02)
claim('M1 R', 'R0 output gap -0.75 at Q1 (h=1)', nr(A), ['R0'], 'output_gap', 'pp', ('at', 1), -0.75)
claim('M1 R', 'R0 output gap -0.75 at Q1 (h=0)', nr(A), ['R0'], 'output_gap', 'pp', ('at', 0), -0.75)
for h, v in zip([0, 1, 4], [0.47, 0.74, 0.94]):
    claim('M1 R', 'nominal wage level', nr(A), R3, 'nominal_wage', 'pct_dev_level', ('at', h), v)
claim('M1 R', 'FR-BDF 5.2.7 auspac CPI +0.04@11', nr('prod_1pct_phased_ruleoff'), ['R0'], 'inflation_cpi', 'pct_yoy_pp', ('at', 11), 0.04)
claim('M1 R', 'Fig 9 anticipated auspac CPI +0.14@26', nr('prod_1pct_ant20_fxfix'), R3, 'inflation_cpi', 'pct_yoy_pp', ('at', 26), 0.14)
# ------------------------------------------------------------------------------------------------ M2
A = 'mon_100bp'
for (r, h, v) in [('R0', 8, -0.157), ('R0', 20, 0.156), ('HY', 8, -0.18), ('HY', 20, 0.177), ('MCE', 4, -0.137), ('MCE', 16, 0.105)]:
    claim('M2 V', f'CPI y/y {r}', [A], [r], 'inflation_cpi', 'pct_yoy_pp', ('at', h), v)
for h, v in zip([12, 20, 30, 40], [-0.292, -0.032, 0.091, -0.027]):
    claim('M2 V', 'price level R0', [A], ['R0'], 'price_level', 'pct_dev_level', ('at', h), v)
claim('M2 V', 'unemployment R0', [A], ['R0'], 'unemployment_rate', 'pp', ('at', 12), 0.259)
claim('M2 V', 'unemployment R0', [A], ['R0'], 'unemployment_rate', 'pp', ('at', 24), -0.135)
claim('M2 V', 'policy R0', [A], ['R0'], 'policy_rate', 'pp_ann', ('at', 20), 0.215)
claim('M2 V', 'policy R0 re-tightens', [A], ['R0'], 'policy_rate', 'pp_ann', ('at', 24), 0.243)
claim('M2 R', 'wage inflation HY overshoot +0.23', [A], ['HY'], 'other_wage_inflation', None, ('max',), 0.23)
claim('M2 R', 'wage inflation HY fall -0.23', [A], ['HY'], 'other_wage_inflation', None, ('min',), -0.23)
claim('M2 V', 'nominal FX R0 +0.012@40', [A], ['R0'], 'exchange_rate', 'pct_dev_level', ('at', 40), 0.012)
# ------------------------------------------------------------------------------------------------ M3
for (r, h, v) in [('MCE', 1, 0.44), ('MCE', 20, -0.078), ('MCE', 30, -0.114), ('HY', 1, 0.398)]:
    claim('M3 V', f'nominal FX {r}', [A], [r], 'exchange_rate', 'pct_dev_level', ('at', h), v)
claim('M3 V', 'nominal FX MCE peak', [A], ['MCE'], 'exchange_rate', 'pct_dev_level', ('max',), 0.624, 4)
claim('M3 V', 'nominal FX HY peak', [A], ['HY'], 'exchange_rate', 'pct_dev_level', ('max',), 0.559, 4)
claim('M3 V', 'policy MCE +0.203@30', [A], ['MCE'], 'policy_rate', 'pp_ann', ('at', 30), 0.203)
claim('M3 R', 'FR-BDF 6.2.5 easing auspac HY FX -0.24 at impact (h=0)', ['mon_m100bp'], ['HY'], 'exchange_rate', 'pct_dev_level', ('at', 0), -0.24)
claim('M3 R', 'FR-BDF 6.2.5 easing auspac HY FX -0.24 at impact (h=1)', ['mon_m100bp'], ['HY'], 'exchange_rate', 'pct_dev_level', ('at', 1), -0.24)
# ------------------------------------------------------------------------------------------------ M4
A = 'tp_100bp_rho06'
claim('M4 R', '|FX| <= 0.07 (largest |FX|, R0)', [A], ['R0'], 'exchange_rate', 'pct_dev_level', ('absmax',), 0.07)
claim('M4 R', '|FX| <= 0.07 (HY)', [A], ['HY'], 'exchange_rate', 'pct_dev_level', ('absmax',), 0.07)
claim('M4 R', '|FX| <= 0.07 (MCE)', [A], ['MCE'], 'exchange_rate', 'pct_dev_level', ('absmax',), 0.07)
claim('M4 R', 'exports +0.05', [A], R3, 'exports', 'pct_dev_level', ('absmax',), 0.05)
claim('M4 R', 'imports -0.49', [A], R3, 'imports', 'pct_dev_level', ('min',), -0.49)
claim('M4 R', 'GDP -0.27', [A], R3, 'gdp', 'pct_dev_level', ('min',), -0.27)
claim('M4 R', 'business investment -1.4', [A], R3, 'business_investment', 'pct_dev_level', ('min',), -1.4)
# ------------------------------------------------------------------------------------------------ M5
A = 'oil_10pct_8q_ruleoff'
for (var, h, v) in [('consumption', 1, 0.044), ('consumption', 2, 0.048), ('consumption', 4, 0.036), ('gdp', 1, 0.019), ('gdp', 3, 0.040), ('imports', 1, 0.020), ('imports', 3, 0.036)]:
    claim('M5 V', f'{var} R0', [A], ['R0'], var, 'pct_dev_level', ('at', h), v)
claim('M5 R', 'sustained oil consumption -0.005@40', nr('oil_10pct_sustained_fxfix'), R3, 'consumption', 'pct_dev_level', ('at', 40), -0.005)
claim('M5 R', 'sustained oil consumption -0.022@99', nr('oil_10pct_sustained_fxfix'), R3, 'consumption', 'pct_dev_level', ('at', 99), -0.022)
# ------------------------------------------------------------------------------------------------ M6
A = 'mon_100bp'
claim('M6 V', 'consumption R0 trough -0.65 (@12 claimed)', [A], ['R0'], 'consumption', 'pct_dev_level', ('min',), -0.65, 12)
for (r, v) in [('R0', -0.297), ('HY', -0.348), ('MCE', -0.239)]:
    claim('M6 V', f'consumption {r} @40', [A], [r], 'consumption', 'pct_dev_level', ('at', 40), v)
claim('M6 R', 'consumption -0.03@99', [A], R3, 'consumption', 'pct_dev_level', ('at', 99), -0.03)
for (r, v) in [('R0', -0.11), ('HY', -0.15), ('MCE', -0.09)]:
    claim('M6 R', f'GDP {r} @40', [A], [r], 'gdp', 'pct_dev_level', ('at', 40), v)
A = 'fisc_1pct_sustained_fxfix'
for var, unit, vals in [('output_gap', 'pp', (0.54, 0.49, 0.67)), ('policy_rate', 'pp_ann', (0.44, 0.39, 0.33)),
                        ('potential_output', 'pct_dev_level', (-0.20, -0.60, -0.38)), ('business_investment', 'pct_dev_level', (-0.9, -3.2, -2.0))]:
    for r, v in zip(R3, vals):
        claim('M6 R', f'sustained G {var} {r} @99', nr(A), [r], var, unit, ('at', 99), v)
claim('M6 R', 'sustained G HY GDP @39 +0.11', nr(A), ['HY'], 'gdp', 'pct_dev_level', ('at', 39), 0.11)
# ------------------------------------------------------------------------------------------------ M7
for arm, var, regs, pts in [
    ('costpush_1pct_ruleoff', 'unemployment_rate', ['R0'], [(5, -0.38), (10, 0.34)]),
    ('prod_1pct_sustained_fxfix', 'employment', R3, [(7, -0.30), (12, 0.17)]),
    ('inv_1pctgdp_fxfix', 'unemployment_rate', R3, [(2, -0.44), (13, 0.47)]),
    ('inv_1pctgdp_fxfix', 'employment', R3, [(2, -0.44), (13, 0.47)]),
    ('fisc_1pct_rho09_ruleoff', 'unemployment_rate', R3, [(1, -0.38), (4, -0.17), (7, -0.41), (13, 0.195)]),
    ('fisc_1pct_rho09_ruleoff', 'gdp', R3, [(13, 0.03)]),
    ('tp_100bp_16q_ruleoff', 'employment', R3, [(12, -0.51), (29, 0.45)]),
]:
    for h, v in pts:
        claim('M7 R', f'{arm} {var}', nr(arm), regs, var, None, ('at', h), v)
claim('M7 R', 'term premium R0 unemployment +0.27 (max)', nr('tp_100bp_rho091_ruleoff'), ['R0'], 'unemployment_rate', 'pp', ('max',), 0.27)
claim('M7 R', 'term premium R0 unemployment -0.15 (min)', nr('tp_100bp_rho091_ruleoff'), ['R0'], 'unemployment_rate', 'pp', ('min',), -0.15)
# ------------------------------------------------------------------------------------------------ M8
W = nr('wdr_1pct_rho09_ruleoff') + nr('wdr_ar09_1pctgdp_fxfix') + ['wdr_1pct_permanent'] + nr('wdr_1pct_16q_ruleoff')
claim('M8 R', 'exports +0.005@0', W, R3, 'exports', 'pct_dev_level', ('at', 0), 0.005)
claim('M8 R', 'exports +0.17@1', W, R3, 'exports', 'pct_dev_level', ('at', 1), 0.17)
claim('M8 R', 'GDP +0.001@0', W, R3, 'gdp', 'pct_dev_level', ('at', 0), 0.001)
# ------------------------------------------------------------------------------------------------ M9
claim('M9 R', 'dwelling R0 +0.32@3', nr('oil_10pct_8q_ruleoff'), ['R0'], 'dwelling_investment', 'pct_dev_level', ('at', 3), 0.32)
claim('M9 R', 'dwelling R0 -0.14@8', nr('oil_10pct_8q_ruleoff'), ['R0'], 'dwelling_investment', 'pct_dev_level', ('at', 8), -0.14)
# ------------------------------------------------------------------------------------------------ M10
claim('M10 R', 'MCE business inv -2.19@15', nr('mon_100bp_ant20'), ['MCE'], 'business_investment', 'pct_dev_level', ('at', 15), -2.19)
claim('M10 R', 'MCE business inv -2.15@20', nr('mon_100bp_ant20'), ['MCE'], 'business_investment', 'pct_dev_level', ('at', 20), -2.15)
# ------------------------------------------------------------------------------------------------ M11
A = 'mon_100bp_16q_ruleoff'
claim('M11 R', 'R0 10y +1.41@16', nr(A), ['R0'], 'long_rate_10y', 'pp_ann', ('at', 16), 1.41)
claim('M11 R', 'R0 10y max', nr(A), ['R0'], 'long_rate_10y', 'pp_ann', ('max',), 1.41)
claim('M11 R', 'R0 policy held +1.00@15', nr(A), ['R0'], 'policy_rate', 'pp_ann', ('at', 15), 1.00)
claim('M11 R', 'HY/MCE 10y +0.40@0', nr(A), ['HY', 'MCE'], 'long_rate_10y', 'pp_ann', ('at', 0), 0.40)
claim('M11 R', 'R0 GDP -1.53', nr(A), ['R0'], 'gdp', 'pct_dev_level', ('min',), -1.53)
claim('M11 R', 'R0 consumption -1.76', nr(A), ['R0'], 'consumption', 'pct_dev_level', ('min',), -1.76)
for h, v in [(0, 0.0), (1, 0.206), (30, -0.005)]:
    claim('M11 R', 'mon_100bp R0 10y', ['mon_100bp'], ['R0'], 'long_rate_10y', 'pp_ann', ('at', h), v)
claim('M11 R', 'mon_100bp R0 policy +0.235@30', ['mon_100bp'], ['R0'], 'policy_rate', 'pp_ann', ('at', 30), 0.235)
# ------------------------------------------------------------------------------------------------ M12 / C3
claim('M12 R', 'cost-push GDP-defl y/y +0.27@0', nr('costpush_1pct_ruleoff'), ['R0'], 'inflation_gdp_deflator', 'pct_yoy_pp', ('at', 0), 0.27)
claim('M12 R', 'cost-push GDP-defl y/y peak +0.44', nr('costpush_1pct_ruleoff'), ['R0'], 'inflation_gdp_deflator', 'pct_yoy_pp', ('max',), 0.44)
claim('M12 R', 'D.9 GDP-defl pp_ann +0.28@0', ['costpush_025_endo'], R3, 'inflation_gdp_deflator', 'pp_ann', ('at', 0), 0.28)
# ------------------------------------------------------------------------------------------------ M13
F = nr('fisc_1pct_rho09_ruleoff') + nr('fisc_1pct_16q_ruleoff') + nr('fisc_1pct_sustained_fxfix')
claim('M13 R', 'fiscal GDP-defl pp_ann -0.074@0', F, R3, 'inflation_gdp_deflator', 'pp_ann', ('at', 0), -0.074)
claim('M13 R', 'fiscal GDP-defl pp_ann +0.17@1', F, R3, 'inflation_gdp_deflator', 'pp_ann', ('at', 1), 0.17)
claim('M13 R', 'fiscal consumption R0/HY +0.12@1', F, ['R0', 'HY'], 'consumption', 'pct_dev_level', ('at', 1), 0.12)
claim('M13 R', 'fiscal consumption R0/HY -0.055@2', F, ['R0', 'HY'], 'consumption', 'pct_dev_level', ('at', 2), -0.055)
# ------------------------------------------------------------------------------------------------ M14
C = nr('costpush_1pct_ruleoff')
claim('M14 R', 'cost-push business inv +0.23@14', C, ['R0'], 'business_investment', 'pct_dev_level', ('at', 14), 0.23)
claim('M14 R', 'cost-push dwelling +0.55@3', C, ['R0'], 'dwelling_investment', 'pct_dev_level', ('at', 3), 0.55)
claim('M14 R', 'cost-push dwelling -0.55@8', C, ['R0'], 'dwelling_investment', 'pct_dev_level', ('at', 8), -0.55)
claim('M14 R', 'cost-push real_wage -1.00@0', C, ['R0'], 'real_wage', 'pct_dev_level', ('at', 0), -1.00)
claim('M14 R', 'cost-push real_wage +0.42@9', C, ['R0'], 'real_wage', 'pct_dev_level', ('at', 9), 0.42)
# ------------------------------------------------------------------------------------------------ M15 / M16
for r, v in [('R0', -0.02), ('HY', -0.03)]:
    claim('M15 R', f'cons shock potential {r} @20', nr('cons_1pctgdp_fxfix'), [r], 'potential_output', 'pct_dev_level', ('at', 20), v)
    claim('M15 R', f'cons shock potential {r} @40', nr('cons_1pctgdp_fxfix'), [r], 'potential_output', 'pct_dev_level', ('at', 40), v)
claim('M16 R', 'cons policy 0.00@0', nr('cons_1pctgdp_fxfix'), R3, 'policy_rate', 'pp_ann', ('at', 0), 0.0)
claim('M16 R', 'inv policy 0.00@0', nr('inv_1pctgdp_fxfix'), R3, 'policy_rate', 'pp_ann', ('at', 0), 0.0)
claim('M16 R', 'inv policy peak +0.32@9', nr('inv_1pctgdp_fxfix'), R3, 'policy_rate', 'pp_ann', ('max',), 0.32, 9)
# ------------------------------------------------------------------------------------------------ M17
A = nr('fisc_1pct_16q_ruleoff')
claim('M17 R', 'consumption -0.41', A, R3, 'consumption', 'pct_dev_level', ('min', 15), -0.41)
claim('M17 R', 'total investment ~ -0.4', A, R3, 'total_investment', 'pct_dev_level', ('min', 15), -0.4)
claim('M17 R', 'price level +0.27@8', A, R3, 'price_level', 'pct_dev_level', ('at', 8), 0.27)
claim('M17 R', 'price level +0.15@15', A, R3, 'price_level', 'pct_dev_level', ('at', 15), 0.15)
claim('M17 R', 'output gap +0.62', A, R3, 'output_gap', 'pp', ('max', 15), 0.62)
claim('M17 R', 'GDP -0.56@17', A, R3, 'gdp', 'pct_dev_level', ('at', 17), -0.56)
claim('M17 R', 'unemployment +0.42@24', A, R3, 'unemployment_rate', 'pp', ('at', 24), 0.42)
# ------------------------------------------------------------------------------------------------ M18 / C1
A = 'fx_10pct_8q_ruleoff_neer'
for var, vals in [('real_exchange_rate', (15.76, 12.90, 11.04)), ('gdp', (-2.645, -0.632, -0.464)), ('exports', (-6.29, -3.15, -2.61))]:
    for h, v in zip((8, 40, 99), vals):
        claim('M18 V', f'{var} R0', [A], ['R0'], var, 'pct_dev_level', ('at', h), v)
claim('M18 R', 'real-held arm GDP +0.27@40', ['fx_10pct_8q_ruleoff'], ['R0'], 'gdp', 'pct_dev_level', ('at', 40), 0.27)
A = ['wdr_ar09_1pctgdp_fxfix_neer']
claim('C1 R', 'wdr real gap -4.4@39', A, R3, 'real_exchange_rate', 'pct_dev_level', ('at', 39), -4.4)
claim('C1 R', 'wdr real gap -4.2@99', A, R3, 'real_exchange_rate', 'pct_dev_level', ('at', 99), -4.2)
claim('C1 R', 'wdr exports +1.0@99', A, R3, 'exports', 'pct_dev_level', ('at', 99), 1.0)
claim('C1 R', 'wdr output gap +0.16..0.20@99 (0.18)', A, R3, 'output_gap', 'pp', ('at', 99), 0.18)
claim('C1 R', 'wdr policy +0.10..0.14@99 (0.12)', A, R3, 'policy_rate', 'pp_ann', ('at', 99), 0.12)
claim('C1 R', 'wdr HY potential -0.23@99', A, ['HY'], 'potential_output', 'pct_dev_level', ('at', 99), -0.23)
claim('C1 R', 'cost-push real gap +0.29@40', ['costpush_1pct_ruleoff_neer'], R3, 'real_exchange_rate', 'pct_dev_level', ('at', 40), 0.29)
claim('C1 R', 'cost-push real gap +0.25@99', ['costpush_1pct_ruleoff_neer'], R3, 'real_exchange_rate', 'pct_dev_level', ('at', 99), 0.25)
claim('C1 R', 'wdr GDP nominal-held +0.98 (max)', ['wdr_ar09_1pctgdp_fxfix_neer'], R3, 'gdp', 'pct_dev_level', ('max',), 0.98)
claim('C1 R', 'wdr GDP real-held +0.64 (max)', ['wdr_ar09_1pctgdp_fxfix'], R3, 'gdp', 'pct_dev_level', ('max',), 0.64)
# ------------------------------------------------------------------------------------------------ C3 / C4 / C5 / C6
claim('C3 R', 'productivity potential +0.66@0', nr('prod_1pct_sustained_fxfix'), R3, 'potential_output', 'pct_dev_level', ('at', 0), 0.66)
claim('C4 R', 'FR-BDF 5.2.1 auspac real FX +0.589@5', ['mon_100bp'], ['R0'], 'real_exchange_rate', 'pct_dev_level', ('at', 5), 0.589)
claim('C4 R', 'FR-BDF 5.2.1 auspac nominal FX +0.478@5', ['mon_100bp'], ['R0'], 'exchange_rate', 'pct_dev_level', ('at', 5), 0.478)
claim('C4 R', 'FR-BDF 5.2.1 auspac price level -0.151@5', ['mon_100bp'], ['R0'], 'price_level', 'pct_dev_level', ('at', 5), -0.151)
claim('C4 R', 'sustained oil trade balance +0.02', nr('oil_10pct_sustained_fxfix'), R3, 'trade_balance', 'pp', ('at', 40), 0.02)
A = nr('mon_100bp_16q_ruleoff')
claim('C5 R', 'Fig 9 R0 employment +0.50@34', A, ['R0'], 'employment', 'pct_dev_level', ('at', 34), 0.50)
claim('C5 R', 'Fig 9 R0 employment trough -0.86', A, ['R0'], 'employment', 'pct_dev_level', ('min',), -0.86)
claim('C5 R', 'Fig 9 R0 price level +0.396@40', A, ['R0'], 'price_level', 'pct_dev_level', ('at', 40), 0.396)
claim('C5 R', 'Fig 9 R0 total inv +1.07@40', A, ['R0'], 'total_investment', 'pct_dev_level', ('at', 40), 1.07)
claim('C5 R', 'Fig 9 R0 total inv trough -6.6', A, ['R0'], 'total_investment', 'pct_dev_level', ('min',), -6.6)
claim('C5 R', 'Fig 9 HY real FX -0.254@99', A, ['HY'], 'real_exchange_rate', 'pct_dev_level', ('at', 99), -0.254)
claim('C5 R', 'D.8 world demand FX +0.66', ['wdr_1pct_permanent'], R3, 'exchange_rate', 'pct_dev_level', ('max',), 0.66)
claim('C5 R', 'D.8 world demand CPI -0.04', ['wdr_1pct_permanent'], R3, 'inflation_cpi', None, ('min',), -0.04)
claim('C5 R', 'sustained G +4.373@0', nr('fisc_1pct_sustained_fxfix'), R3, 'gov_consumption', 'pct_dev_level', ('at', 0), 4.373)
claim('C5 R', 'sustained G HY 3.90@99', nr('fisc_1pct_sustained_fxfix'), ['HY'], 'gov_consumption', 'pct_dev_level', ('at', 99), 3.90)
for r in R3:
    claim('C5 R', f'sustained G {r} @39 (4.22..4.33)', nr('fisc_1pct_sustained_fxfix'), [r], 'gov_consumption', 'pct_dev_level', ('at', 39), 4.275)
claim('C6 R', 'ECB-MC Fig 11 GDP real-held -1.96', ['fx_10pct_16q_ruleoff_fxfix'], R3, 'gdp', 'pct_dev_level', ('min',), -1.96)
claim('C6 R', 'ECB-MC Fig 11 GDP nominal-held -2.84', ['fx_10pct_16q_ruleoff_fxfix_neer'], R3, 'gdp', 'pct_dev_level', ('min',), -2.84)
claim('C7 R', 'comparator fiscal unemployment R0 -0.41', nr('fisc_1pct_rho09_ruleoff'), ['R0'], 'unemployment_rate', 'pp', ('min',), -0.41)
claim('C7 R', 'comparator fiscal unemployment HY -0.41', nr('fisc_1pct_rho09_ruleoff'), ['HY'], 'unemployment_rate', 'pp', ('min',), -0.41)
claim('C7 R', 'comparator fiscal unemployment MCE -0.30', nr('fisc_1pct_rho09_ruleoff'), ['MCE'], 'unemployment_rate', 'pp', ('min',), -0.30)

# ------------------------------------------------------------------------------------------------ output
print(f"# IR0.4 re-verification, auspac side (generated by tools/reverify_ir0.py)\n\nCSV `{D['csv']}` (mtime {D['mtime']:.0f}).")
print(f"Tolerance: |auspac - claim| <= max({ATOL}, {RTOL:.0%} x |claim|); min/max claims with a stated h must agree on h to +/-1.")
print("Arms tried: the arm named and its `_neer` clone wherever the finding does not say which; every regime the finding allows.\n")
print('| finding | verdict | claim | variable | statistic | claimed | auspac (matching candidates, else nearest 3) |\n|---|---|---|---|---|---|---|')
for r in OUT:
    print('| ' + ' | '.join(r) + ' |')
n = {k: sum(1 for r in OUT if r[1] == k) for k in ('MATCH', 'DIFFERS', 'NO DATA')}
print(f"\n**{len(OUT)} claims: {n['MATCH']} MATCH, {n['DIFFERS']} DIFFERS, {n['NO DATA']} NO DATA.**")
