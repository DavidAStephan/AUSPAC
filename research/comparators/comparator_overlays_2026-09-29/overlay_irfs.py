#!/usr/bin/env python3
"""overlay_irfs.py -- one chart per paper figure (and per shock inside multi-shock figures), the paper's own digitised lines
(solid) with the dd-form auspac's matched arm overlaid (dashed, thick), one panel per variable the two share, in the paper's unit.

Inputs (beside this script unless given):
  ../comparator_irfs_2026-09-26/all_models.csv   the digitised paper lines (regenerate with combine.py if absent)
  auspac_ddform.csv                              the auspac's paths from comparator_arms_probe.m
  twin_arm_map.csv                               arm_id -> (model, figure prefix, paper variants, auspac regimes)
Outputs: overlays/<model>_<figure>_<shock>.png and overlays/INDEX.md.
Usage: python3 overlay_irfs.py [--models ECB-REBASE,FR-BDF-2026] [--horizon 40]
Nothing is rescaled: each line is drawn at its paper's (or the auspac arm's) own shock size, which the title states.

ROW MW1.2/MW1.3 (R149, register §1.-701): where twin_arm_map.csv names a `neer_arm` (the paper holds, or leaves flat, the NOMINAL
exchange rate; column `fx_held` carries the paper's own statement and page), that arm is the auspac's main line (dashed, thick) and the
real-held arm (`arm_id`, AU_S_GAP held) is drawn thin and dotted as "real-held". A neer arm with no rows falls back to the real-held
arm as the main line, and the figure title says so.

IR1 (2026-10-05, research/model_build/programmes/irf_issues_workflow_2026-10-01, R160/R161):
- `neerw_arm` (IR1.1, R161 option (a)): the nominal rate held over the paper's window only, then released -- drawn dash-dot beside the
  full-horizon `_neer` line (option (b), dashed) for one cycle.
- like-for-like objects (IR1.4): FR-BDF's "GDP deflator" panels are its market-branch VALUE-ADDED price inflation, so they are matched to
  the auspac's `inflation_va` (non-mining VA price), not AU_PGDP (AUSPACVAR); renamed/added auspac variables are in the README.
- display (IR1.5): ECB-MC figures are drawn to h = 40 with the paper's 16-quarter window shaded (the post-shock dynamics were hidden);
  R0 is drawn LAST with markers so it stays visible where it equals HY; FR-BDF 2019 6.3.1 also draws the auspac's GDP and CPI responses
  (AUSPAC_ONLY; the paper publishes only the rate path); several arms in one figure share the regime colour and differ by line style;
  nominal-held exchange-rate panels are labelled "held by construction"; titles are wrapped, never truncated.
"""
import argparse, csv, os, re, sys, textwrap
from collections import defaultdict, OrderedDict
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt

HERE = os.path.dirname(os.path.abspath(__file__))
PAPER = os.path.join(HERE, '..', '..', 'comparators/comparator_irfs_2026-09-26', 'all_models.csv')
AUSPAC = os.path.join(HERE, 'auspac_ddform.csv')
MAP = os.path.join(HERE, 'twin_arm_map.csv')
OUT = os.path.join(HERE, 'overlays')
REGIME_STYLE = {'R0': ('black', '--'), 'HY': ('#e6194b', '--'), 'MCE': ('#1f4eff', '--')}   # colours no paper line uses
PAPER_COLOURS = ['tab:orange', 'tab:green', 'tab:purple', 'tab:brown', 'tab:pink', 'tab:gray', 'tab:olive', 'tab:cyan', 'gold', 'lime']
AUSPACVAR = {('FR-BDF-2019', 'inflation_gdp_deflator'): 'inflation_va', ('FR-BDF-2026', 'inflation_gdp_deflator'): 'inflation_va'}
AUSPAC_ONLY = {('FR-BDF-2019', 'Fig 6.3.1'): [('gdp', 'pct_dev_level'), ('inflation_cpi', 'pct_yoy_pp')]}
EXTEND = {'ECB-MC': 40.0}            # draw to this h; the paper's own window is shaded
ARM_LS = ['--', '-.', ':', (0, (5, 1)), (0, (3, 1, 1, 1, 1, 1))]


def slug(s):
    return re.sub(r'[^A-Za-z0-9.]+', '_', s).strip('_')


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--models'); ap.add_argument('--horizon', type=float, default=None)
    ap.add_argument('--auspac', default=AUSPAC); ap.add_argument('--out', default=OUT)
    a = ap.parse_args()
    if not os.path.isfile(PAPER):
        sys.exit('missing %s -- run comparator_irfs_2026-09-26/combine.py first' % PAPER)
    paper = list(csv.DictReader(open(PAPER, encoding='utf-8')))
    auspac = list(csv.DictReader(open(a.auspac, encoding='utf-8')))
    amap = list(csv.DictReader(open(MAP, encoding='utf-8')))
    keepm = set(a.models.split(',')) if a.models else None
    os.makedirs(a.out, exist_ok=True)
    auspac_by_arm = defaultdict(list)
    for r in auspac: auspac_by_arm[r['source_ref']].append(r)
    arm_def = {r['source_ref']: r['shock_definition'] for r in auspac}
    arm_shock = {r['source_ref']: r['shock'] for r in auspac}
    # group map rows by (model, figure prefix, shock)
    groups = OrderedDict()
    for m in amap:
        if keepm and m['model'] not in keepm: continue
        m = dict(m); m['real_arm'] = ''; m['win_arm'] = ''
        # R164 (2026-10-06): the WINDOW-held arm is the main nominal-held line; the 100-quarter '_neer' arm (R161 (b)) is no longer drawn.
        if m.get('neerw_arm') and m['neerw_arm'] in auspac_by_arm:
            m['neer_arm'] = m['neerw_arm']
        if m.get('neer_arm') and m['neer_arm'] in auspac_by_arm:
            m['real_arm'] = m['arm_id'] if m['arm_id'] in auspac_by_arm else ''; m['arm_id'] = m['neer_arm']
        elif m.get('neer_arm'):
            print('neer arm %s has no rows -- real-held arm drawn for %s %s' % (m['neer_arm'], m['model'], m['source_ref_prefix']))
        if m['arm_id'] not in auspac_by_arm:
            print('no auspac rows for arm %s (not solved?) -- skipped for %s %s' % (m['arm_id'], m['model'], m['source_ref_prefix']))
            continue
        key = (m['model'], m['source_ref_prefix'], (m.get('paper_shock') or '').strip() or arm_shock[m['arm_id']])
        groups.setdefault(key, []).append(m)
    index = ['# Overlay index\n', 'One PNG per paper figure and shock. Paper lines solid (digitised from the PDF), auspac lines dashed '
             '(R0 black, HY red, MCE blue). Where the paper holds (or leaves flat) the NOMINAL exchange rate, the dashed auspac line is the '
             'nominal-held arm held over the paper\'s window and released after it (`_neerw`, R161 option (a), made the convention by R164, register §1.-719; the 100-quarter `_neer` arms are retired), and the real-held arm is drawn thin and dotted (R149, register §1.-701). R0 carries markers. ECB-MC panels run to h = 40 with the paper window shaded. Panels are the variables '
             'both sides carry, in the paper\'s unit.\n']
    for (model, prefix, shock), rows in groups.items():
        prow = [r for r in paper if r['model'] == model and r['source_ref'].startswith(prefix) and r['shock'] == shock]
        variants = []
        for m in rows:
            for v in m['paper_variants'].split(';'):
                if v not in variants: variants.append(v)
        prow = [r for r in prow if r['variant'] in variants]
        if not prow:
            print('no paper rows for', model, prefix, shock); continue
        pdefs = sorted({r['shock_definition'] for r in prow})
        # panels: (variable, unit) present in the paper, keep only those the auspac has in that unit
        panels = []
        for r in prow:
            k = (r['variable'], r['unit'])
            if k not in panels: panels.append(k)
        trows_all = []; trows_real = []
        for m in rows:
            regs = m['auspac_regimes'].split(';')
            for r in auspac_by_arm[m['arm_id']]:
                if r['variant'] in regs: trows_all.append((m['arm_id'], r))
            if m['real_arm']:
                for r in auspac_by_arm[m['real_arm']]:
                    if r['variant'] in regs: trows_real.append((m['real_arm'], r))
        trows_win = []
        for m in rows:
            if m['win_arm']:
                regs = m['auspac_regimes'].split(';')
                for r in auspac_by_arm[m['win_arm']]:
                    if r['variant'] in regs: trows_win.append((m['win_arm'], r))
        thave = {(r['variable'], r['unit']) for _, r in trows_all}
        tv = lambda var: AUSPACVAR.get((model, var), var)
        skipped = [k for k in panels if (tv(k[0]), k[1]) not in thave]
        panels = [k for k in panels if (tv(k[0]), k[1]) in thave]
        tonly = [k for fk, ks in AUSPAC_ONLY.items() if fk[0] == model and prefix.startswith(fk[1]) for k in ks if k in thave and k not in panels]
        if not panels:
            print('no shared variable for', model, prefix, shock, '-- paper has', sorted({k[0] for k in skipped})); continue
        pmax = min(100.0, max(float(r['h']) for r in prow))
        hmax = a.horizon or max(pmax, EXTEND.get(model, 0.0))
        allp = panels + tonly
        ncol = min(4, len(allp)); nrow = (len(allp) + ncol - 1) // ncol
        fig, axes = plt.subplots(nrow, ncol, figsize=(max(11.0, 4.4 * ncol), 3.1 * nrow + 1.0), squeeze=False)
        cmap = plt.get_cmap('tab10')
        pcol = {v: PAPER_COLOURS[i % len(PAPER_COLOURS)] for i, v in enumerate(variants)}
        multi_arm = len(rows) > 1
        arms_here = list(OrderedDict((m['arm_id'], 1) for m in rows))
        for ax, (var, unit) in zip(axes.flat, allp):
            tvar = tv(var); is_tonly = (var, unit) in tonly
            if not is_tonly:
                for v in variants:
                    pts = sorted((float(r['h']), float(r['value'])) for r in prow if r['variable'] == var and r['unit'] == unit and r['variant'] == v and float(r['h']) <= hmax)
                    if pts: ax.plot(*zip(*pts), '-', color=pcol[v], lw=1.4, label='%s [%s]' % (model, v))
            seen = set()
            for i, arm in enumerate(arms_here):
                for reg in ('HY', 'MCE', 'R0'):               # R0 LAST, with markers, so it stays visible where it equals HY
                    pts = sorted((float(r['h']), float(r['value'])) for aid, r in trows_all if aid == arm and r['variant'] == reg and r['variable'] == tvar and r['unit'] == unit and float(r['h']) <= hmax)
                    if not pts: continue
                    col, ls = REGIME_STYLE[reg]
                    if multi_arm: ls = ARM_LS[i % len(ARM_LS)]
                    mk = dict(marker='o', ms=2.8, markevery=4) if reg == 'R0' else {}
                    lab = 'AUSPAC-DD %s%s' % (reg, (' ' + arm) if multi_arm else '')
                    ax.plot(*zip(*pts), linestyle=ls, color=col, lw=2.2, label=lab if lab not in seen else None, **mk); seen.add(lab)
                    if not multi_arm:
                        for trs, sty, lw, tag in ((trows_win, '-.', 1.5, 'window-held (a)'), (trows_real, ':', 1.1, 'real-held')):
                            rp = sorted((float(r['h']), float(r['value'])) for aid, r in trs if r['variant'] == reg and r['variable'] == tvar and r['unit'] == unit and float(r['h']) <= hmax)
                            if rp:
                                lr = 'AUSPAC-DD %s %s' % (reg, tag)
                                ax.plot(*zip(*rp), linestyle=sty, color=col, lw=lw, label=lr if lr not in seen else None); seen.add(lr)
            if hmax > pmax:
                ax.axvspan(0, pmax, color='0.93', zorder=0); ax.axvline(pmax, color='0.5', lw=0.7, ls='--')
            ax.axhline(0, color='0.6', lw=0.6)
            ttl = '%s [%s]' % (var, unit)
            if tvar != var: ttl += '\n(auspac: %s, like-for-like)' % tvar
            if is_tonly: ttl += '\n(auspac only: the paper publishes no such panel)'
            if var == 'exchange_rate' and any(m['arm_id'].endswith(('_neer', '_neerw')) for m in rows): ttl += '\n(nominal held over the paper window in the dashed arm)'
            ax.set_title(ttl, fontsize=8.5)
            ax.tick_params(labelsize=8); ax.set_xlabel('quarters since impact' + (' (shaded: paper window)' if hmax > pmax else ''), fontsize=8)
        for ax in list(axes.flat)[len(allp):]: ax.axis('off')
        handles, labels = axes.flat[0].get_legend_handles_labels()
        for ax in axes.flat[1:]:
            h2, l2 = ax.get_legend_handles_labels()
            for h, l in zip(h2, l2):
                if l not in labels: handles.append(h); labels.append(l)
        fig.legend(handles, labels, loc='lower center', ncol=min(4, max(1, len(labels))), fontsize=7.5, frameon=False)
        fxh = '; '.join(sorted({m.get('fx_held', '') for m in rows if m.get('fx_held')}))
        tdef = '; '.join('%s: %s' % (m['arm_id'], arm_def[m['arm_id']]) for m in rows)
        wrap = lambda t: textwrap.fill(t, width=int(17 * fig.get_size_inches()[0]))   # ~17 characters per inch at 7.5 pt
        head = '%s %s -- %s\n%s\n%s' % (model, prefix, shock, wrap('paper: %s  [FX: %s]' % (pdefs[0], fxh)), wrap('auspac: ' + tdef))
        nl = head.count('\n') + 1
        fig.suptitle(head, fontsize=7.5)
        fig.tight_layout(rect=(0, 0.03 + 0.025 * ((len(labels) + 3) // 4), 1, 1 - 0.14 * nl / fig.get_size_inches()[1]))
        fn = '%s_%s_%s.png' % (slug(model), slug(prefix.split(' (')[0]), slug(shock))
        fig.savefig(os.path.join(a.out, fn), dpi=110); plt.close(fig)
        index.append('- `%s` -- %s %s, %s; arms %s%s; FX %s; panels %d%s' % (fn, model, prefix, shock, ','.join(m['arm_id'] for m in rows),
                     (' (real-held dotted: ' + ','.join(m['real_arm'] for m in rows if m['real_arm']) + ')') if any(m['real_arm'] for m in rows) else '', fxh or 'n/a', len(panels),
                     ('; paper-only variables not drawn: ' + ', '.join(sorted({k[0] for k in skipped}))) if skipped else ''))
        print('wrote', fn)
    open(os.path.join(a.out, 'INDEX.md'), 'w').write('\n'.join(index) + '\n')


if __name__ == '__main__':
    main()
