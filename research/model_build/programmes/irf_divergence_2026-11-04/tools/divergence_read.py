#!/usr/bin/env python3
"""divergence_read.py -- programme IRD step 1 (register §1.-1130): every Glance panel (glance_irfs.json, R0) against the paper's lead variant, by peak
(largest |value| within the figure's horizon). Writes evidence/divergence.txt (one line per panel) and prints the family x variable aggregation.
Flags: SIGN (ratio < 0), >2x, <0.5x. A ratio is a COMPARATOR reading (bands are warnings), never a landing criterion."""
import json, numpy as np, pathlib, collections, sys
H = pathlib.Path(__file__).resolve().parents[1]; G = H.parents[2]/'comparators'/'comparator_overlays_2026-09-29'/'glance_irfs.json'
# programme RX follow-up (2026-11-05): --glance <json> --out <txt> score another Glance export (e.g. an R0-only re-run on a new record); defaults unchanged
if '--glance' in sys.argv: G = pathlib.Path(sys.argv[sys.argv.index('--glance') + 1])
OUTF = pathlib.Path(sys.argv[sys.argv.index('--out') + 1]) if '--out' in sys.argv else H/'evidence'/'divergence.txt'
d = json.load(open(G)); out = open(OUTF, 'w'); agg = collections.defaultdict(list)
print('model', d['model'], file=out)
for f in d['figures']:
    for p in f['panels']:
        if not p.get('auspac') or not p.get('paper'): continue
        a = np.array(p['auspac']); Hm = min(f.get('hmax', 40), a[:, 0].max()); a = a[a[:, 0] <= Hm]; ia = np.argmax(np.abs(a[:, 1]))
        pv = [(k, np.array(s)) for k, s in p['paper'].items()]; pv = [(k, s[s[:, 0] <= Hm]) for k, s in pv]; pv = [(k, s) for k, s in pv if len(s)]
        if not pv: continue
        k0, s0 = pv[0]; i0 = np.argmax(np.abs(s0[:, 1])); r = a[ia, 1]/s0[i0, 1] if abs(s0[i0, 1]) > 1e-9 else np.nan
        fl = '' if not np.isfinite(r) else ('SIGN' if r < 0 else ('>2x' if r > 2 else ('<0.5x' if r < 0.5 else '')))
        print(f"{fl:5} {f['group'][:16]:16} {f['model'][:12]:12} {f['fig'][:16]:16} {f['arm'][:30]:30} {p['var'][:22]:22} auspac {a[ia,1]:+.3f}@{a[ia,0]:.0f} | paper[{k0[:10]}] {s0[i0,1]:+.3f}@{s0[i0,0]:.0f} | ratio {r:+.2f}", file=out)
        if np.isfinite(r): agg[(f['group'], p['var'])].append(r)
for k, v in sorted(agg.items()):
    m = np.median(v); fl = 'SIGN' if m < 0 else ('>2x' if m > 2 else ('<0.5x' if m < 0.5 else ''))
    print(f'{k[0][:16]:16} {k[1][:24]:24} n {len(v):2} median {m:+6.2f} min {min(v):+6.2f} max {max(v):+6.2f} {fl}')
