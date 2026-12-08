#!/usr/bin/env python3
"""fu_tierd_paths_table.py <DEV_PATHS file> <labels comma-separated, in panel order> [legs comma-separated]
Tabulates a run_dev.sh DEV_PATHS file (dev_panel.m:88-93 appends each leg's path at a quarter grid, panel after panel: the record panel when it
is computed, then each variant). Panels are split by the repeat of the first (regime, cert, leg) key. Prints each leg per regime per panel and
the difference of every panel from the FIRST label given (the null-set), with the share of the null's peak."""
import sys, re, collections
f, labels = sys.argv[1], sys.argv[2].split(',')
legs = sys.argv[3].split(',') if len(sys.argv) > 3 else None
panels = []; cur = collections.OrderedDict(); first = None
for ln in open(f):
    m = re.match(r'(\S+)\s+(\S+)\s+(\S+)\s+(.*)$', ln.rstrip())
    if not m: continue
    reg, cert, leg, rest = m.groups()
    key = (reg, cert, leg)
    if first is None: first = key
    elif key == first:
        panels.append(cur); cur = collections.OrderedDict()
    pts = re.findall(r'Q(\d+)\s+([-+0-9.eE]+)', rest)
    cur[key] = [(int(q), float(v)) for q, v in pts]
panels.append(cur)
if len(panels) != len(labels):
    print(f'NOTE: {len(panels)} panels in the file, {len(labels)} labels given; labelling the LAST {len(labels)} panels'); panels = panels[-len(labels):]
base = panels[0]
for key in base:
    if legs and key[2] not in legs: continue
    qs = [q for q, _ in base[key]]
    print(f'\n{key[0]} {key[1]} {key[2]}')
    print(f'  {"panel":38s}' + ''.join(f'{"Q"+str(q):>9s}' for q in qs) + f'{"peak":>10s}{"@":>4s}')
    for lab, p in zip(labels, panels):
        if key not in p: continue
        vals = [v for _, v in p[key]]; k = max(range(len(vals)), key=lambda i: abs(vals[i]))
        print(f'  {lab:38s}' + ''.join(f'{v:+9.4f}' for v in vals) + f'{vals[k]:+10.4f}{qs[k]:4d}')
    b = [v for _, v in base[key]]; kb = max(range(len(b)), key=lambda i: abs(b[i]))
    for lab, p in list(zip(labels, panels))[1:]:
        if key not in p: continue
        vals = [v for _, v in p[key]]
        print(f'  {"  diff " + lab:38s}' + ''.join(f'{v - w:+9.4f}' for v, w in zip(b, vals)) + f'   share of null peak at Q{qs[kb]}: {100*(b[kb]-vals[kb])/b[kb]:+.1f}%  (null minus variant)')
