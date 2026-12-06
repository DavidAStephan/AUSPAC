#!/usr/bin/env python3
"""make_martin_overlay.py -- AUSPAC's responses overlaid on MARTIN's (and MSM's) for the shocks of RDP 2019-07, "MARTIN Has Its Place"
(Ballantyne et al 2019), Figures 12, 13, 15 and 16, from the RBA's published graph data (references/rdp-2019-07-graph-data.xlsx).
Programme RW, register §1.-1244; the principal 2026-12-06: "make the same charts overlayed on each other for the specific shocks from the
MARTIN RDP".

AUSPAC runs the same experiments through the scenario tool (specs research/comparators/martin_rdp2019_07_2026-12-06/specs/, outputs in its
evidence/out_MARTIN_*), in R0, MCE and HY, deviations from each regime's own no-shock path (R9-P):
  mp     the cash rate +100 bp for four quarters, then the model's rule                        (MARTIN Figures 12 and 13)
  fx     a 10 per cent real depreciation for four quarters, then free                            (MARTIN Figure 15)
  hpfix  house prices on MARTIN's fixed-cash-rate path, cash rate held                            (MARTIN Figure 16, fixed)
  hpflex house prices on MARTIN's flexible-cash-rate path, the rule free                          (MARTIN Figure 16, flexible)
Timing: MARTIN's quarter t is AUSPAC's quarter t+1 (both experiments start in their first quarter). Concepts that differ are mapped and named
in each panel title: MARTIN's trimmed-mean inflation <- AUSPAC's headline CPI inflation; WPI growth <- compensation per employee growth;
MARTIN's real TWI (up = appreciation) <- minus AUSPAC's real exchange rate (AUSPAC: negative = appreciation); nominal house prices <- AUSPAC's
real house-price gap. Year-ended growth deviations are dev(t) - dev(t-4), zero before the shock.
Writes documentation/rdp/figures/dd_martin_{mp_agg,mp_comp,fx,hpfix,hpflex}.pdf and figures/martin_manifest.txt.
  --check  PASS iff every AUSPAC run is WALLS PASS on the compiled joint and the manifest matches the inputs.
"""
import csv, glob, hashlib, os, subprocess, sys
import numpy as np

REPO = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..'))
XLSX = os.path.join(REPO, 'references', 'rdp-2019-07-graph-data.xlsx')
EV = os.path.join(REPO, 'research', 'comparators', 'martin_rdp2019_07_2026-12-06', 'evidence')
FIG = os.path.join(REPO, 'documentation', 'rdp', 'figures')
MAN = os.path.join(FIG, 'martin_manifest.txt')
JOINT = 'auspac/model/consumption_joint.mod'
REGIMES = [('R0', 'AUSPAC R0', '-', '#1f6fb4'), ('HY', 'AUSPAC HY', '--', '#d9601a'), ('MCE', 'AUSPAC MCE', ':', '#5a9e2f')]
REF = {'MARTIN': ('-', '#1a1a1a', 2.0), 'MSM': ((0, (5, 2, 1, 2)), '#8c8c8c', 1.4),
       'Fixed cash rate': ('-', '#1a1a1a', 2.0), 'Flexible cash rate': ('-', '#1a1a1a', 2.0)}


def yy(v):   # year-ended change of a level deviation: dev(t) - dev(t-4), zero before the shock
    v = np.asarray(v, float); return v - np.concatenate([np.zeros(4), v[:-4]])


AUS = {   # panel key -> (AUSPAC column transform on the deviations table)
    'cash': lambda d: d['policy_rate_ann_pp'], 'gdp': lambda d: d['gdp_pct'], 'u': lambda d: d['unemployment_rate_pp'],
    'infl': lambda d: d['cpi_inflation_yy_pp'], 'wage': lambda d: yy(d['wages_pct']), 'rer': lambda d: -d['real_exchange_rate_pct'],
    'c': lambda d: d['consumption_pct'], 'ih': lambda d: d['dwelling_investment_pct'], 'ib': lambda d: d['business_investment_pct'],
    'xnr': lambda d: d['x_nonresource_pct'], 'xr': lambda d: d['x_resource_pct'], 'm': lambda d: d['imports_pct'],
    'hp': lambda d: d['house_price_gap_pct'],
}
TITLE = {'cash': 'Cash rate (ppt)', 'gdp': 'GDP (%)', 'u': 'Unemployment rate (ppt)',
         'infl': 'Inflation, year-ended (ppt)\nMARTIN trimmed mean; AUSPAC CPI', 'wage': 'Wage growth, year-ended (ppt)\nMARTIN WPI; AUSPAC per employee',
         'rer': 'Real exchange rate (%)\nup = appreciation', 'c': 'Consumption (%)', 'ih': 'Dwelling investment (%)', 'ib': 'Business investment (%)',
         'xnr': 'Non-resource exports (%)', 'xr': 'Resource exports (%)', 'm': 'Imports (%)', 'hp': 'House prices (%)\nAUSPAC: real gap'}
# figure key, sheet, AUSPAC run key, [(panel key, MARTIN column header, first data column index)], reference series names
FIGS = [
    ('mp_agg', 'Figure 12', 'mp', ['cash', 'gdp', 'u', 'infl', 'wage', 'rer'],
     {'cash': 'Cash rate', 'gdp': 'GDP', 'u': 'Unemployment rate', 'infl': 'Trimmed mean inflation; year-ended', 'wage': 'WPI growth; year-ended', 'rer': 'Real exchange rate'}),
    ('mp_comp', 'Figure 13', 'mp', ['c', 'ih', 'ib', 'xnr', 'xr', 'm'],
     {'c': 'Consumption', 'ih': 'Dwelling investment', 'ib': 'Business investment', 'xnr': 'Non-resource exports', 'xr': 'Resource exports', 'm': 'Imports'}),
    ('fx', 'Figure 15', 'fx', ['rer', 'gdp', 'u', 'infl', 'wage', 'cash'],
     {'rer': 'Real TWI', 'gdp': 'GDP', 'u': 'Unemployment rate', 'infl': 'Trimmed mean inflation; year-ended', 'wage': 'WPI growth; year-ended', 'cash': 'Cash rate'}),
    ('hpfix', 'Figure 16', 'hpfix', ['hp', 'gdp', 'infl', 'u', 'c', 'cash'],
     {'hp': 'Housing prices', 'gdp': 'GDP', 'infl': 'Trimmed mean inflation; year-ended', 'u': 'Unemployment rate', 'c': 'Consumption', 'cash': 'Cash rate'}),
    ('hpflex', 'Figure 16', 'hpflex', ['hp', 'gdp', 'infl', 'u', 'c', 'cash'],
     {'hp': 'Housing prices', 'gdp': 'GDP', 'infl': 'Trimmed mean inflation; year-ended', 'u': 'Unemployment rate', 'c': 'Consumption', 'cash': 'Cash rate'}),
]


def martin(sheet, header, wanted):
    """MARTIN's series for one panel: the columns under `header` in row 11, labelled by row 12 (MARTIN, MSM, Fixed/Flexible cash rate)."""
    import openpyxl, warnings
    warnings.filterwarnings('ignore')
    ws = openpyxl.load_workbook(XLSX, data_only=True)[sheet]
    r11 = [c for c in next(ws.iter_rows(min_row=11, max_row=11, values_only=True))]
    r12 = [c for c in next(ws.iter_rows(min_row=12, max_row=12, values_only=True))]
    data = [r for r in ws.iter_rows(min_row=14, max_row=ws.max_row, values_only=True) if r[0] is not None]
    j = r11.index(header)
    out = {}
    k = j
    while k < len(r12) and (k == j or r11[k] is None):
        lab = r12[k]
        if wanted is None or lab in wanted:
            out[lab] = [float(r[k]) for r in data]
        k += 1
    assert out, 'make_martin_overlay: no MARTIN columns under %s in %s' % (header, sheet)
    return out


def aus(run, reg):
    d = os.path.join(EV, 'out_MARTIN_%s_%s' % (run, reg))
    rep = open(os.path.join(d, 'report.txt'), encoding='utf-8').read()
    first = rep.splitlines()[0]
    sha = rep.split('model sha1 ')[1][:12]
    rows = list(csv.DictReader(open(os.path.join(d, 'deviations.csv'), encoding='utf-8')))
    D = {k: np.array([float(r[k]) for r in rows]) for k in rows[0] if k != 'Row'}
    return first, sha, D


def inputs():
    files = [XLSX] + sorted(glob.glob(os.path.join(EV, 'out_MARTIN_*', 'deviations.csv'))) + sorted(glob.glob(os.path.join(EV, 'out_MARTIN_*', 'report.txt')))
    return '\n'.join('%s %s' % (os.path.relpath(f, REPO), hashlib.sha256(open(f, 'rb').read()).hexdigest()[:16]) for f in files)


def manifest(shas, verdicts):
    return ('# GENERATED by documentation/rdp/tools/make_martin_overlay.py -- DO NOT EDIT BY HAND.\nmod_sha1 %s\n%s\n%s\n'
            % (','.join(sorted(shas)), '\n'.join(verdicts), inputs()))


def collect():
    shas, verdicts = set(), []
    for run in ['mp', 'fx', 'hpfix', 'hpflex']:
        for reg, *_ in REGIMES:
            first, sha, _ = aus(run, reg); shas.add(sha); verdicts.append('%s %s | %s' % (run, reg, first))
    return shas, verdicts


def check():
    try:
        shas, verdicts = collect()
    except (FileNotFoundError, IndexError) as ex:
        print('CHECK MARTIN-OVERLAY: FAIL -- an AUSPAC run is missing (%s): run research/comparators/martin_rdp2019_07_2026-12-06/tools/martin_chain.sh' % ex); return 1
    bad = [v for v in verdicts if 'WALLS PASS' not in v]
    live = subprocess.run(['git', '-C', REPO, 'hash-object', JOINT], capture_output=True, text=True).stdout.strip()[:12]
    if shas != {live}: bad.append('the runs are on model(s) %s, the compiled joint is %s' % (','.join(sorted(shas)), live))
    if not os.path.exists(MAN) or open(MAN, encoding='utf-8').read() != manifest(shas, verdicts): bad.append('figures/martin_manifest.txt does not match the inputs: regenerate')
    if bad:
        print('CHECK MARTIN-OVERLAY: FAIL (%d finding(s)) -- %s' % (len(bad), '; '.join(bad))); return 1
    print('CHECK MARTIN-OVERLAY: PASS -- 5 MARTIN overlay figures from 12 WALLS PASS runs on model %s' % live); return 0


def draw():
    import matplotlib
    matplotlib.use('Agg')
    import matplotlib.pyplot as plt
    matplotlib.rcParams.update({'font.size': 7.5, 'axes.titlesize': 7.8, 'pdf.fonttype': 42, 'axes.spines.top': False, 'axes.spines.right': False})
    prev = os.environ.get('MARTIN_PREVIEW')
    out = prev if prev else FIG
    if not prev: shas, verdicts = collect()
    for key, sheet, run, panels, heads in FIGS:
        fig, axes = plt.subplots(2, 3, figsize=(10.5, 5.8))
        refs = None
        for ax, p in zip(axes.flat, panels):
            want = ['Fixed cash rate'] if run == 'hpfix' else ['Flexible cash rate'] if run == 'hpflex' else ['MARTIN', 'MSM']
            M = martin(sheet, heads[p], want)
            refs = refs or list(M)
            n = len(next(iter(M.values())))
            for lab, y in M.items():
                ls, col, lw = REF[lab]
                ax.plot(range(n), y, ls=ls, color=col, lw=lw, zorder=4)
            for reg, _, ls, col in REGIMES:
                if os.environ.get('MARTIN_PREVIEW') and not os.path.exists(os.path.join(EV, 'out_MARTIN_%s_%s' % (run, reg), 'deviations.csv')):
                    continue   # PREVIEW ONLY (draws to a scratch folder, writes no manifest): a run still in progress is skipped
                _, _, D = aus(run, reg)
                y = AUS[p](D)[:n]
                ax.plot(range(len(y)), y, ls=ls, color=col, lw=1.7, zorder=3)
            lo, hi = ax.dataLim.y0, ax.dataLim.y1
            if hi - lo < 1e-6: ax.set_ylim(-0.1, 0.1)   # a panel held at zero (the fixed cash rate): do not autoscale solver round-off
            ax.axhline(0, color='0.45', lw=0.6, ls=(0, (2, 2)), zorder=1)
            ax.grid(True, color='0.9', lw=0.5, zorder=0)
            ax.set_title(TITLE[p], loc='left')
            ax.set_xlim(0, n - 1)
            ax.set_xlabel('quarters', fontsize=7)
        name = {'MARTIN': 'MARTIN', 'MSM': 'MSM', 'Fixed cash rate': 'MARTIN (fixed cash rate)', 'Flexible cash rate': 'MARTIN (flexible cash rate)'}
        handles = [plt.Line2D([], [], ls=REF[r][0], color=REF[r][1], lw=REF[r][2]) for r in refs] + \
                  [plt.Line2D([], [], ls=ls, color=col, lw=1.7) for _, _, ls, col in REGIMES]
        labels = [name[r] for r in refs] + [lab for _, lab, _, _ in REGIMES]
        fig.legend(handles, labels, loc='lower center', ncol=len(labels), frameon=False, fontsize=7.5)
        fig.tight_layout(rect=(0, 0.05, 1, 1))
        fig.savefig(os.path.join(out, 'dd_martin_%s.%s' % (key, 'png' if prev else 'pdf')), dpi=110)
        plt.close(fig)
    if prev: return
    with open(MAN, 'w', encoding='utf-8') as f:
        f.write(manifest(shas, verdicts))
    print(manifest(shas, verdicts))


if __name__ == '__main__':
    sys.exit(check() if '--check' in sys.argv else (draw() or 0))
