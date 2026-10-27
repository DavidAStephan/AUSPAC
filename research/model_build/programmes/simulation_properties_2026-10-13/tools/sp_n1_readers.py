#!/usr/bin/env python3
"""sp_n1_readers.py -- row SP.N1 (R351, register 1.-1042) scoping: the live equations and EVERY reader of the five sector gaps and the
five sector add-factors in auspac/model/consumption_joint.mod. MATLAB-free, read-only. Usage: sp_n1_readers.py <repo>.

For each name: its defining equation (by the [name='X'] tag, else the bare LHS), whether a res_* term is in it, whether the name is
var or varexo, and every OTHER equation that reads it (file line, equation name, the lags it is read at). Also the residual list
(varexo res_*) for the gap laws, and the sector output identities AU_Q_* (the law + AU_QADJ_* split).
"""
import re, sys, hashlib, subprocess

repo = sys.argv[1] if len(sys.argv) > 1 else '.'
f = repo + '/auspac/model/consumption_joint.mod'
L = open(f).read().split('\n')
blob = subprocess.run(['git', '-C', repo, 'hash-object', f], capture_output=True, text=True).stdout.strip()
print('consumption_joint.mod git blob %s, %d lines' % (blob, len(L)))

def section(start_kw, stop_kws):
    out, on = [], False
    for i, s in enumerate(L):
        t = s.strip()
        if t.startswith(start_kw) and (len(t) == len(start_kw) or not t[len(start_kw)].isalnum()):
            on = True; continue
        if on and any(t.startswith(k) for k in stop_kws):
            break
        if on:
            out += [w for w in re.split(r'[\s,;]+', t) if w]
    return set(out)

endo = section('var', ['parameters', 'varexo', 'model;'])
exo = section('varexo', ['parameters', 'model;', 'var '])
m0 = next(i for i, s in enumerate(L) if s.strip() == 'model;')
m1 = next(i for i in range(m0, len(L)) if L[i].strip() == 'end;')
eqs, tag = [], None
for i in range(m0 + 1, m1):
    t = L[i].strip()
    if not t:
        continue
    mt = re.match(r"\[.*name='([^']+)'", t)
    if mt:
        tag = mt.group(1); continue
    if t.startswith('#') or t.startswith('//'):
        continue
    lhs = t.split('=')[0].strip()
    nm = tag or lhs
    eqs.append((i + 1, nm, t)); tag = None

TARGETS = ['AU_YHAT_NM_DEM', 'AU_QM_GAP', 'AU_YHAT_DW_GAP', 'AU_YHAT_NMK_GAP', 'AU_YHAT_AG_GAP',
           'AU_QADJ_M', 'AU_QADJ_NM', 'AU_QADJ_NMK', 'AU_QADJ_DW', 'AU_QADJ_AG',
           'AU_Q_M', 'AU_Q_NM', 'AU_Q_NMK', 'AU_Q_DW', 'AU_Q_AG', 'AU_Q_WEDGE', 'AU_SD', 'AU_TLS',
           'AU_YHAT_NMK_DEM', 'AU_Q_NMK_L', 'AU_YHAT_NM', 'AU_Q_NM_DEM_L']
for v in TARGETS:
    kind = 'var' if v in endo else ('varexo' if v in exo else 'UNDECLARED')
    pat = re.compile(r'(?<![A-Za-z0-9_])' + re.escape(v) + r'(\(\s*-?\d+\s*\))?(?![A-Za-z0-9_])')
    defs = [(ln, nm, t) for ln, nm, t in eqs if nm == v]
    print('\n=== %s  [%s]' % (v, kind))
    for ln, nm, t in defs:
        res = re.findall(r'res_[A-Za-z0-9_]+', t)
        print('  DEF  :%d  residual terms: %s' % (ln, ', '.join(sorted(set(res))) or 'NONE'))
        print('       %s' % (t if len(t) < 400 else t[:400] + ' ...'))
    rd = []
    for ln, nm, t in eqs:
        if nm == v:
            continue
        hits = pat.findall(t)
        if hits:
            lags = sorted(set(h.replace(' ', '') or '(0)' for h in hits))
            rd.append((ln, nm, lags))
    print('  READERS (%d):' % len(rd))
    for ln, nm, lags in rd:
        print('    :%-5d %-34s at %s' % (ln, nm, ' '.join(lags)))
print('\nresidual varexo for the gap laws:', ', '.join(sorted(x for x in exo if re.match(r'res_AU_(QM_GAP|YHAT_(NM_DEM|DW_GAP|NMK_GAP|AG_GAP))$', x))))
print('declared varexo shock eps_* for the sector gaps:', ', '.join(sorted(x for x in exo if re.search(r'(q_dw|q_nmk|ag|qm|q_m)', x, re.I) and x.startswith('eps'))) or 'none')
