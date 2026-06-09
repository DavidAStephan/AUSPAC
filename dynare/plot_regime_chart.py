#!/usr/bin/env python3
"""AU-PAC recreation of FR-BDF (wp736 p.3) 2-panel 'expectations' chart.
Left: output-gap response; Right: VA-price inflation (annualized). Four AU-PAC
expectation regimes to a 100bp cash-rate tightening. Reads regime_irf_*.csv
(from extract_regime_irfs.m). Outputs auspac_expectations_chart.{png,pdf}."""
import csv
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.ticker import MultipleLocator

def load(tag):
    rows = list(csv.DictReader(open(f'regime_irf_{tag}.csv')))
    q   = [int(r['quarter'])        for r in rows]
    yh  = [float(r['yhat_au_pct'])  for r in rows]
    pq  = [float(r['piQ_ann_pp'])   for r in rows]
    return q, yh, pq

# regime -> (label, color, linestyle, linewidth, z, marker-every for dotted feel)
# VAR vs MCE: the "MCE" line is AU-PAC's fullest model-consistent regime (REGIME=2,
# MCE-PAC) -- the one that differs most from the VAR (full MCE without the model-consistent
# PAC adjustment is observationally ~= VAR), and the direct analogue of FR-BDF's MCE.
REGIMES = [
    ('VAR',    'VAR-based', '#1f77b4', (0,(1,1.2)), 2.8, 3),
    ('MCEPAC', 'MCE',       '#2ca02c', '-',         2.6, 2),
]

data = {tag: load(tag) for tag, *_ in REGIMES}
Q = data['VAR'][0]
XT = [1,11,21,31,41,51,61,71,81]

plt.rcParams.update({'font.family':'DejaVu Sans','font.size':12,
                     'axes.edgecolor':'#444','axes.linewidth':0.8})
fig, (axL, axR) = plt.subplots(1, 2, figsize=(13.5, 5.2))

def panel(ax, idx, title, ylab):
    for tag, label, color, ls, lw, _ in REGIMES:
        y = data[tag][idx]
        ax.plot(Q, y, color=color, linestyle=ls, linewidth=lw, label=label,
                solid_capstyle='round', dash_capstyle='round')
    ax.axhline(0, color='#000', linewidth=0.8)
    ax.set_title(title, fontsize=13, fontweight='bold', pad=10)
    ax.set_xlabel('Quarters', fontsize=11)
    ax.set_ylabel(ylab, fontsize=11)
    ax.set_xlim(1, 81); ax.set_xticks(XT)
    ax.grid(True, which='both', color='#dcdcdc', linewidth=0.6)
    ax.set_axisbelow(True)
    for s in ('top','right'): ax.spines[s].set_visible(False)

panel(axL, 1, 'Output gap\n(deviation from baseline, in %)',
      'Output gap (%)')
panel(axR, 2, 'VA price inflation\n(annualized, deviation from baseline, in pp)',
      'VA price inflation (pp, annualized)')

# shared legend at the bottom, FR-BDF style
handles, labels = axL.get_legend_handles_labels()
fig.legend(handles, labels, loc='lower center', ncol=2, frameon=False,
           fontsize=12.5, bbox_to_anchor=(0.5, -0.005))

fig.suptitle('AU-PAC: Monetary policy responses under VAR-based vs model-consistent expectations',
             fontsize=15, fontweight='bold', y=1.0)
fig.text(0.5, 0.935, '100 basis-point cash-rate tightening',
         ha='center', fontsize=11, color='#555')
fig.text(0.012, -0.055,
         'VAR-based: all expectations formed from the frozen VAR companion (the production regime). MCE: AU-PAC\'s fullest model-consistent '
         'regime (REGIME=2), in which\nthe present-value objects and the PAC adjustment itself are model-consistent — the direct analogue of '
         'FR-BDF\'s MCE, and the configuration that differs most from the VAR\n(with only the financial present values forward-looking, MCE is '
         'observationally close to the VAR). AU-PAC analogue of Lemoine et al. (2019, BdF wp736), Fig. p.3.',
         ha='left', fontsize=8.2, color='#555')

fig.tight_layout(rect=(0, 0.04, 1, 0.93))
for ext in ('png','pdf'):
    fig.savefig(f'auspac_expectations_chart.{ext}', dpi=200, bbox_inches='tight')
print('WROTE auspac_expectations_chart.png / .pdf')
