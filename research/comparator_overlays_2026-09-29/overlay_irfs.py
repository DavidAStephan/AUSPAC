#!/usr/bin/env python3
"""overlay_irfs.py -- one chart per paper figure (and per shock inside multi-shock figures), the paper's own digitised lines
(solid) with the dd-form twin's matched arm overlaid (dashed, thick), one panel per variable the two share, in the paper's unit.

Inputs (beside this script unless given):
  ../comparator_irfs_2026-09-26/all_models.csv   the digitised paper lines (regenerate with combine.py if absent)
  auspac_ddform.csv                              the twin's paths from comparator_arms_probe.m
  twin_arm_map.csv                               arm_id -> (model, figure prefix, paper variants, twin regimes)
Outputs: overlays/<model>_<figure>_<shock>.png and overlays/INDEX.md.
Usage: python3 overlay_irfs.py [--models ECB-REBASE,FR-BDF-2026] [--horizon 40]
Nothing is rescaled: each line is drawn at its paper's (or the twin arm's) own shock size, which the title states.

ROW MW1.2/MW1.3 (R149, register §1.-701): where twin_arm_map.csv names a `neer_arm` (the paper holds, or leaves flat, the NOMINAL
exchange rate; column `fx_held` carries the paper's own statement and page), that arm is the twin's main line (dashed, thick) and the
real-held arm (`arm_id`, AU_S_GAP held) is drawn thin and dotted as "real-held". A neer arm with no rows falls back to the real-held
arm as the main line, and the figure title says so.
"""
import argparse, csv, os, re, sys
from collections import defaultdict, OrderedDict
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt

HERE = os.path.dirname(os.path.abspath(__file__))
PAPER = os.path.join(HERE, '..', 'comparator_irfs_2026-09-26', 'all_models.csv')
TWIN = os.path.join(HERE, 'auspac_ddform.csv')
MAP = os.path.join(HERE, 'twin_arm_map.csv')
OUT = os.path.join(HERE, 'overlays')
REGIME_STYLE = {'R0': ('black', '--'), 'HY': ('#e6194b', '--'), 'MCE': ('#1f4eff', '--')}   # colours no paper line uses
PAPER_COLOURS = ['tab:orange', 'tab:green', 'tab:purple', 'tab:brown', 'tab:pink', 'tab:gray', 'tab:olive', 'tab:cyan', 'gold', 'lime']


def slug(s):
    return re.sub(r'[^A-Za-z0-9.]+', '_', s).strip('_')


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--models'); ap.add_argument('--horizon', type=float, default=None)
    a = ap.parse_args()
    if not os.path.isfile(PAPER):
        sys.exit('missing %s -- run comparator_irfs_2026-09-26/combine.py first' % PAPER)
    paper = list(csv.DictReader(open(PAPER, encoding='utf-8')))
    twin = list(csv.DictReader(open(TWIN, encoding='utf-8')))
    amap = list(csv.DictReader(open(MAP, encoding='utf-8')))
    keepm = set(a.models.split(',')) if a.models else None
    os.makedirs(OUT, exist_ok=True)
    twin_by_arm = defaultdict(list)
    for r in twin: twin_by_arm[r['source_ref']].append(r)
    arm_def = {r['source_ref']: r['shock_definition'] for r in twin}
    arm_shock = {r['source_ref']: r['shock'] for r in twin}
    # group map rows by (model, figure prefix, shock)
    groups = OrderedDict()
    for m in amap:
        if keepm and m['model'] not in keepm: continue
        m = dict(m); m['real_arm'] = ''
        if m.get('neer_arm') and m['neer_arm'] in twin_by_arm:
            m['real_arm'] = m['arm_id'] if m['arm_id'] in twin_by_arm else ''; m['arm_id'] = m['neer_arm']
        elif m.get('neer_arm'):
            print('neer arm %s has no rows -- real-held arm drawn for %s %s' % (m['neer_arm'], m['model'], m['source_ref_prefix']))
        if m['arm_id'] not in twin_by_arm:
            print('no twin rows for arm %s (not solved?) -- skipped for %s %s' % (m['arm_id'], m['model'], m['source_ref_prefix']))
            continue
        key = (m['model'], m['source_ref_prefix'], (m.get('paper_shock') or '').strip() or arm_shock[m['arm_id']])
        groups.setdefault(key, []).append(m)
    index = ['# Overlay index\n', 'One PNG per paper figure and shock. Paper lines solid (digitised from the PDF), twin lines dashed '
             '(R0 black, HY red, MCE blue). Where the paper holds (or leaves flat) the NOMINAL exchange rate, the dashed twin line is the '
             'nominal-held `_neer` arm and the real-held arm is drawn thin and dotted (R149, register §1.-701). Panels are the variables '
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
        # panels: (variable, unit) present in the paper, keep only those the twin has in that unit
        panels = []
        for r in prow:
            k = (r['variable'], r['unit'])
            if k not in panels: panels.append(k)
        trows_all = []; trows_real = []
        for m in rows:
            regs = m['twin_regimes'].split(';')
            for r in twin_by_arm[m['arm_id']]:
                if r['variant'] in regs: trows_all.append((m['arm_id'], r))
            if m['real_arm']:
                for r in twin_by_arm[m['real_arm']]:
                    if r['variant'] in regs: trows_real.append((m['real_arm'], r))
        thave = {(r['variable'], r['unit']) for _, r in trows_all}
        skipped = [k for k in panels if k not in thave]
        panels = [k for k in panels if k in thave]
        if not panels:
            print('no shared variable for', model, prefix, shock, '-- paper has', sorted({k[0] for k in skipped})); continue
        hmax = a.horizon or min(100.0, max(float(r['h']) for r in prow))
        ncol = min(4, len(panels)); nrow = (len(panels) + ncol - 1) // ncol
        fig, axes = plt.subplots(nrow, ncol, figsize=(max(11.0, 4.4 * ncol), 3.1 * nrow + 1.0), squeeze=False)
        cmap = plt.get_cmap('tab10')
        pcol = {v: PAPER_COLOURS[i % len(PAPER_COLOURS)] for i, v in enumerate(variants)}
        multi_arm = len(rows) > 1
        for ax, (var, unit) in zip(axes.flat, panels):
            for v in variants:
                pts = sorted((float(r['h']), float(r['value'])) for r in prow if r['variable'] == var and r['unit'] == unit and r['variant'] == v and float(r['h']) <= hmax)
                if pts: ax.plot(*zip(*pts), '-', color=pcol[v], lw=1.4, label='%s [%s]' % (model, v))
            seen = set()
            for i, (arm, _) in enumerate(OrderedDict((m['arm_id'], 1) for m in rows).items()):
                for reg in ('R0', 'HY', 'MCE'):
                    pts = sorted((float(r['h']), float(r['value'])) for aid, r in trows_all if aid == arm and r['variant'] == reg and r['variable'] == var and r['unit'] == unit and float(r['h']) <= hmax)
                    if not pts: continue
                    col, ls = REGIME_STYLE[reg]
                    if multi_arm: col = ['black', '#e6194b', '#1f4eff', 'darkviolet', 'saddlebrown'][i % 5]
                    lab = 'AUSPAC-DD %s%s' % (reg, (' ' + arm) if multi_arm else '')
                    ax.plot(*zip(*pts), ls, color=col, lw=2.2, label=lab if lab not in seen else None); seen.add(lab)
                    if not multi_arm:
                        rp = sorted((float(r['h']), float(r['value'])) for aid, r in trows_real if r['variant'] == reg and r['variable'] == var and r['unit'] == unit and float(r['h']) <= hmax)
                        if rp:
                            lr = 'AUSPAC-DD %s real-held' % reg
                            ax.plot(*zip(*rp), ':', color=col, lw=1.1, label=lr if lr not in seen else None); seen.add(lr)
            ax.axhline(0, color='0.6', lw=0.6); ax.set_title('%s [%s]' % (var, unit), fontsize=9)
            ax.tick_params(labelsize=8); ax.set_xlabel('quarters since impact', fontsize=8)
        for ax in list(axes.flat)[len(panels):]: ax.axis('off')
        handles, labels = axes.flat[0].get_legend_handles_labels()
        for ax in axes.flat[1:]:
            h2, l2 = ax.get_legend_handles_labels()
            for h, l in zip(h2, l2):
                if l not in labels: handles.append(h); labels.append(l)
        fig.legend(handles, labels, loc='lower center', ncol=min(4, max(1, len(labels))), fontsize=7.5, frameon=False)
        tdef = '; '.join('%s: %s' % (m['arm_id'], arm_def[m['arm_id']][:120]) for m in rows)
        fxh = '; '.join(sorted({m.get('fx_held', '') for m in rows if m.get('fx_held')}))
        fig.suptitle('%s %s -- %s\npaper: %s  [FX: %s]\ntwin: %s' % (model, prefix, shock, pdefs[0][:120], fxh[:60], tdef[:170]), fontsize=8.5)
        fig.tight_layout(rect=(0, 0.03 + 0.025 * ((len(labels) + 3) // 4), 1, 0.955))
        fn = '%s_%s_%s.png' % (slug(model), slug(prefix.split(' (')[0]), slug(shock))
        fig.savefig(os.path.join(OUT, fn), dpi=110); plt.close(fig)
        index.append('- `%s` -- %s %s, %s; arms %s%s; FX %s; panels %d%s' % (fn, model, prefix, shock, ','.join(m['arm_id'] for m in rows),
                     (' (real-held dotted: ' + ','.join(m['real_arm'] for m in rows if m['real_arm']) + ')') if any(m['real_arm'] for m in rows) else '', fxh or 'n/a', len(panels),
                     ('; paper-only variables not drawn: ' + ', '.join(sorted({k[0] for k in skipped}))) if skipped else ''))
        print('wrote', fn)
    open(os.path.join(OUT, 'INDEX.md'), 'w').write('\n'.join(index) + '\n')


if __name__ == '__main__':
    main()
