#!/usr/bin/env python3
"""make_dd_irf_figs.py -- the paper's impulse-response figures for the model of record (dd form), all three regimes.

GENERATED FIGURES, NOT HAND-DRAWN (row RDP-IRF, 2026-12-05, register §1.-1243). The source is
auspac/probes/class_table_paths.csv, which auspac/probes/class_table_probe.m writes beside
class_table_report.txt on every light or full battery: the same paths the class table, scoreboard D2/D3
and tables/tab_s11_auspac_three_regime.tex are scored from (R0 by simul_backward_model, MCE and HY by
perfect foresight, each a deviation from its own no-shock path, R9-P).

Writes documentation/rdp/figures/dd_irf_<name>.pdf and figures/dd_irf_manifest.txt (the model hash and
the run stamp the figures were drawn from).

  python3 documentation/rdp/tools/make_dd_irf_figs.py           # regenerate
  python3 documentation/rdp/tools/make_dd_irf_figs.py --check   # PASS iff the manifest matches the CSV and
                                                                # the CSV's mod_sha1 is the compiled joint's
The archived reference's figures (figures/irf_*.pdf, Appendix R) are NOT touched: they are the frozen
levels model's, drawn by archive/paper/make_rdp_irf_figs.m.
"""
import csv, hashlib, os, subprocess, sys

REPO = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..'))
SRC = os.path.join(REPO, 'auspac', 'probes', 'class_table_paths.csv')
FIG = os.path.join(REPO, 'documentation', 'rdp', 'figures')
MAN = os.path.join(FIG, 'dd_irf_manifest.txt')
TAB = os.path.join(REPO, 'documentation', 'rdp', 'tables')
JOINT = 'auspac/model/consumption_joint.mod'

# (file stem, arm key in the CSV, title, horizon in quarters)
SHOCKS = [
    ('monetary',  'eps_i',        'A 100 Basis Point Innovation to the Cash Rate Rule',              40),
    ('commodity', 'eps_tot_perm', 'Permanent 10 Per Cent Rise in Commodity Prices',                       80),
    ('for_demand','eps_wdr',      'Permanent 1 Per Cent Rise in World Demand',                            80),
    ('exchange',  'eps_s',        'Exchange-Rate Appreciation of 10 Per Cent',                     40),
    ('govt',      'eps_g',        'Rise in Government Consumption of 1 Per Cent of GDP at Peak',               40),
    ('cost_push', 'eps_pQ_nm',    'Cost-Push Shock of 1 Percentage Point to the Non-Mining Value-Added Deflator',         40),
    ('term_prem', 'eps_tp',       'Term-Premium Shock of 100 Basis Points',                                40),
    ('tfp',       'eps_eff_bar',  'Permanent 1 Per Cent Rise in Labour Efficiency',                 80),
]
# (leg in the CSV, panel title, unit)
PANELS = [
    ('gdp_pct',                 'Real GDP',                   '%'),
    ('consumption_pct',         'Household consumption',      '%'),
    ('business_investment_pct', 'Business investment',        '%'),
    ('dwelling_investment_pct', 'Dwelling investment',        '%'),
    ('exports_pct',             'Exports',                    '%'),
    ('imports_pct',             'Imports',                    '%'),
    ('unemployment_rate_pp',    'Unemployment rate',          'pp'),
    ('cpi_inflation_yy_pp',     'CPI inflation, year-ended',  'pp'),
    ('policy_rate_ann_pp',      'Cash rate (annualised)',     'pp'),
    ('i10y_ann_pp',             '10-year yield (annualised)', 'pp'),
    ('real_exchange_rate_pct',  'Real exchange rate', '%'),
    ('govt_consumption_pct',    'Government consumption',     '%'),
]
REGIMES = [('R0', 'Backward-looking (R0)', '-', '#1f6fb4'),
           ('HY', 'Hybrid (HY)', '--', '#d9601a'),
           ('MCE', 'Model-consistent (MCE)', ':', '#5a9e2f')]
# The compact chart of Section 2 (label fig:rw_headline; programme RW readability pass, 2026-12-07): the two headline experiments,
# four panels each, from the same paths as the full figures. (row title, arm, horizon, [(leg, panel title, unit)])
HEADLINE = [('A 100 basis point rise in the cash rate for one quarter', 'eps_i', 40,
             [('gdp_pct', 'Real GDP', '%'), ('unemployment_rate_pp', 'Unemployment rate', 'pp'),
              ('cpi_inflation_yy_pp', 'CPI inflation, year-ended', 'pp'), ('real_exchange_rate_pct', 'Real exchange rate', '%')]),
            ('A permanent 10 per cent rise in commodity prices', 'eps_tot_perm', 80,
             [('gdp_pct', 'Real GDP', '%'), ('business_investment_pct', 'Business investment', '%'),
              ('real_exchange_rate_pct', 'Real exchange rate', '%'), ('cpi_inflation_yy_pp', 'CPI inflation, year-ended', 'pp')])]


def git_hash(path):
    return subprocess.run(['git', '-C', REPO, 'hash-object', path], capture_output=True, text=True, check=True).stdout.strip()


def read_src():
    with open(SRC, encoding='utf-8') as f:
        head = f.readline().strip()
        rows = list(csv.reader(f))
    assert head.startswith('# class_table_probe paths, mod_sha1 '), 'unexpected header: ' + head
    sha = head.split('mod_sha1 ')[1].split(',')[0].strip()
    stamp = head.split('report run stamp ')[1].split(',')[0].strip()
    P = {}
    for r in rows[1:]:
        P[(r[0], r[1], r[2])] = [float(v) for v in r[3:]]
    return sha, stamp, P


NOTE = ('Deviations from baseline; per cent for quantities and the real exchange rate, percentage points for rates and inflation. '
        'Point responses; no uncertainty bands are shown. Peaks quoted in the text and tables are taken over 160 quarters. '
        'A fall in the real exchange rate is an appreciation. '
        'Solid lines: backward-looking expectations (R0); dashed: hybrid, with forward-looking financial markets (HY); dotted: '
        'model-consistent expectations (MCE).')


def headline_text(sha, stamp):
    return '\n'.join(['%% GENERATED by documentation/rdp/tools/make_dd_irf_figs.py -- DO NOT EDIT BY HAND.',
                      '%% model of record %s, class-table run %s (auspac/probes/class_table_paths.csv)' % (sha[:12], stamp),
                      '\\begin{figure}[tbp]', '\\centering', '\\includegraphics[width=\\textwidth]{dd_irf_headline}',
                      '\\caption{Two Headline Experiments: A Monetary Tightening and a Commodity Price Rise}', '\\label{fig:rw_headline}',
                      '\\par\\smallskip{\\footnotesize\\emph{Notes:} %s Horizontal axes are quarters after the shock; the upper row '
                      'shows ten years and the lower row twenty. Sections~\\ref{sec:rw_prop_regimes} and~\\ref{sec:rw_prop_irf} show '
                      'the full set of responses.}' % NOTE, '\\end{figure}', ''])


def floats_text(sha, stamp, stems):
    out = ['%% GENERATED by documentation/rdp/tools/make_dd_irf_figs.py -- DO NOT EDIT BY HAND.',
           '%% model of record %s, class-table run %s (auspac/probes/class_table_paths.csv)' % (sha[:12], stamp)]
    for stem, arm, title, H in SHOCKS:
        if stem not in stems:
            continue
        out += ['\\begin{figure}[htbp]', '\\centering', '\\includegraphics[width=\\textwidth]{dd_irf_%s}' % stem,
                '\\caption{%s: Impulse Responses in the Three Regimes}' % title.replace('%', '\\%'),
                '\\label{fig:dd_irf_%s}' % stem,
                '\\par\\smallskip{\\footnotesize\\emph{Notes:} %s Horizon %d quarters.}' % (NOTE, H),
                '\\end{figure}', '']
    return '\n'.join(out)


FLOATS = {'fig_dd_irf_monetary.tex': ['monetary'],
          'fig_dd_irf_other.tex': ['commodity', 'for_demand', 'exchange', 'govt', 'cost_push', 'term_prem', 'tfp']}
# One wrapper per shock as well (programme RW readability pass, 2026-12-07): the rewritten Section 7 places each figure beside the
# paragraph that discusses it. The two combined files above stay for main.tex (sections/S11_properties.tex) until landing.
FLOATS.update({'fig_dd_irf_one_%s.tex' % stem: [stem] for stem, _, _, _ in SHOCKS})


def manifest_text(sha, stamp, digest):
    lines = ['# GENERATED by documentation/rdp/tools/make_dd_irf_figs.py -- DO NOT EDIT BY HAND.',
             'source auspac/probes/class_table_paths.csv',
             'mod_sha1 %s' % sha[:12],
             'run_stamp %s' % stamp,
             'source_sha256 %s' % digest]
    lines += ['figure dd_irf_%s.pdf %s' % (stem, arm) for stem, arm, _, _ in SHOCKS]
    return '\n'.join(lines) + '\n'


def check():
    sha, stamp, _ = read_src()
    digest = hashlib.sha256(open(SRC, 'rb').read()).hexdigest()
    bad = []
    live = git_hash(JOINT)
    if not live.startswith(sha[:12]):
        bad.append('the paths are from model %s, the compiled joint is %s: re-run the class table (a battery) and regenerate' % (sha[:12], live[:12]))
    if not os.path.exists(MAN) or open(MAN, encoding='utf-8').read() != manifest_text(sha, stamp, digest):
        bad.append('figures/dd_irf_manifest.txt does not match auspac/probes/class_table_paths.csv: regenerate the figures')
    for fn, stems in FLOATS.items():
        fp = os.path.join(TAB, fn)
        if not os.path.exists(fp) or open(fp, encoding='utf-8').read() != floats_text(sha, stamp, stems):
            bad.append('tables/%s does not regenerate byte-identically' % fn)
    for stem, _, _, _ in SHOCKS:
        if not os.path.exists(os.path.join(FIG, 'dd_irf_%s.pdf' % stem)):
            bad.append('missing figures/dd_irf_%s.pdf' % stem)
    fp = os.path.join(TAB, 'fig_dd_irf_headline.tex')
    if not os.path.exists(fp) or open(fp, encoding='utf-8').read() != headline_text(sha, stamp):
        bad.append('tables/fig_dd_irf_headline.tex does not regenerate byte-identically')
    if not os.path.exists(os.path.join(FIG, 'dd_irf_headline.pdf')):
        bad.append('missing figures/dd_irf_headline.pdf')
    if bad:
        print('CHECK DD-IRF: FAIL (%d finding(s))' % len(bad))
        for b in bad:
            print('  ' + b)
        return 1
    print('CHECK DD-IRF: PASS -- %d figures drawn from the class-table paths of model %s (run %s)' % (len(SHOCKS), sha[:12], stamp))
    return 0


def main():
    import matplotlib
    matplotlib.use('Agg')
    import matplotlib.pyplot as plt
    matplotlib.rcParams.update({'font.size': 7.5, 'axes.titlesize': 8.5, 'pdf.fonttype': 42,
                                'svg.hashsalt': 'auspac', 'axes.spines.top': False, 'axes.spines.right': False})
    sha, stamp, P = read_src()
    digest = hashlib.sha256(open(SRC, 'rb').read()).hexdigest()
    live = git_hash(JOINT)
    if not live.startswith(sha[:12]):
        sys.exit('make_dd_irf_figs: the paths are from model %s but the compiled joint is %s -- re-run the class table first' % (sha[:12], live[:12]))
    for stem, arm, title, H in SHOCKS:
        fig, axes = plt.subplots(3, 4, figsize=(8.2, 6.3))
        for ax, (leg, ptitle, unit) in zip(axes.flat, PANELS):
            got = False
            for reg, _, ls, col in REGIMES:
                y = P.get((arm, leg, reg))
                if y is None:
                    continue
                got = True
                y = y[:H]
                ax.plot(range(1, len(y) + 1), y, ls, color=col, lw=1.5)
            ax.axhline(0, color='0.45', lw=0.6, ls=(0, (2, 2)))
            ax.set_title(ptitle)
            ax.set_ylabel(unit, labelpad=1)
            ax.set_xlim(0, H)
            ax.grid(True, color='0.88', lw=0.5)
            if not got:
                ax.text(0.5, 0.5, 'not carried', ha='center', va='center', transform=ax.transAxes, color='0.4')
        for ax in axes[-1]:
            ax.set_xlabel('Quarters')
        handles = [plt.Line2D([], [], ls=ls, color=col, lw=1.5) for _, _, ls, col in REGIMES]
        fig.legend(handles, [lab for _, lab, _, _ in REGIMES], loc='lower center', ncol=3, frameon=False, fontsize=8.5)
        fig.tight_layout(rect=(0, 0.045, 1, 1), w_pad=0.8)
        fig.savefig(os.path.join(FIG, 'dd_irf_%s.pdf' % stem), metadata={'CreationDate': None, 'ModDate': None,
                    'Subject': 'AUSPAC dd model %s, class-table run %s' % (sha[:12], stamp)})
        plt.close(fig)
    fig, axes = plt.subplots(2, 4, figsize=(8.2, 4.7))
    for r, (rtitle, arm, H, panels) in enumerate(HEADLINE):
        for ax, (leg, ptitle, unit) in zip(axes[r], panels):
            for reg, _, ls, col in REGIMES:
                y = P[(arm, leg, reg)][:H]
                ax.plot(range(1, len(y) + 1), y, ls, color=col, lw=1.5)
            ax.axhline(0, color='0.45', lw=0.6, ls=(0, (2, 2)))
            ax.set_title(ptitle)
            ax.set_ylabel(unit, labelpad=1)
            ax.set_xlim(0, H)
            ax.grid(True, color='0.88', lw=0.5)
        fig.text(0.012, 0.965 - 0.457 * r, rtitle, fontweight='bold', fontsize=9, ha='left', va='center')
    for ax in axes[-1]:
        ax.set_xlabel('Quarters')
    handles = [plt.Line2D([], [], ls=ls, color=col, lw=1.5) for _, _, ls, col in REGIMES]
    fig.legend(handles, [lab for _, lab, _, _ in REGIMES], loc='lower center', ncol=3, frameon=False, fontsize=8.5)
    fig.tight_layout(rect=(0, 0.055, 1, 0.935), h_pad=3.4, w_pad=0.8)
    fig.savefig(os.path.join(FIG, 'dd_irf_headline.pdf'), metadata={'CreationDate': None, 'ModDate': None,
                'Subject': 'AUSPAC dd model %s, class-table run %s' % (sha[:12], stamp)})
    plt.close(fig)
    open(os.path.join(TAB, 'fig_dd_irf_headline.tex'), 'w', encoding='utf-8').write(headline_text(sha, stamp))
    open(MAN, 'w', encoding='utf-8').write(manifest_text(sha, stamp, digest))
    for fn, stems in FLOATS.items():
        open(os.path.join(TAB, fn), 'w', encoding='utf-8').write(floats_text(sha, stamp, stems))
    print('make_dd_irf_figs: wrote %d figures from model %s (class-table run %s)' % (len(SHOCKS), sha[:12], stamp))


if __name__ == '__main__':
    sys.exit(check() if '--check' in sys.argv else main())
