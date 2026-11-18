"""inv_common.py -- shared helpers for the programme A3 group INV Tier D patches (dev_patch_inv_f1/f2/f3.py, dev_patch_inv.py).
Not a patch itself. Every edit asserts its anchor occurs exactly once; every new parameter is declared after `parameters` and assigned
before `model;`; launch references are read from the workspace's dbase_updated.mat (scipy), overridable by an environment variable."""
import os, re, sys


def once(t, old, what):
    n = t.count(old)
    assert n == 1, 'INV %s: anchor occurs %d times (expected 1): %s' % (what, n, old[:120])


def line_of(t, lhs, what):
    """The single model line whose LHS is `lhs` (tab-indented, two spaces after '=' as the joint prints it)."""
    rx = re.compile(r'(?m)^\t' + re.escape(lhs) + r' =  [^\n]*;$')
    hits = rx.findall(t)
    assert len(hits) == 1, 'INV %s: the %s line occurs %d times (expected 1)' % (what, lhs, len(hits))
    return hits[0]


def append_term(t, lhs, term, what):
    """Append `term` (starting with + or -) before the closing ';' of the LHS line."""
    ln = line_of(t, lhs, what)
    return t.replace(ln, ln[:-1] + term + ';'), ln


def declare_params(t, names, what):
    for nm in names:
        assert not re.search(r'(?m)^\t' + re.escape(nm) + r'$', t), 'INV %s: parameter %s already declared (patch applied twice?)' % (what, nm)
    t2, n = re.subn(r'(?m)^parameters\n', 'parameters\n' + ''.join('\t%s\n' % nm for nm in names), t, count=1)
    assert n == 1, 'INV %s: the parameters block anchor not found' % what
    return t2


def assign_params(t, pairs, what):
    txt = ''.join('%s = %s;   // %s\n' % (nm, val, why) for nm, val, why in pairs)
    t2, n = re.subn(r'(?m)^model;', txt + 'model;', t, count=1)
    assert n == 1, 'INV %s: the model; anchor not found' % what
    return t2


def declare_var(t, name, what):
    assert not re.search(r'(?m)^\t' + re.escape(name) + r'$', t), 'INV %s: variable %s already declared' % (what, name)
    t2, n = re.subn(r'(?m)^var\n', 'var\n\t%s\n' % name, t, count=1)
    assert n == 1, 'INV %s: the var block anchor not found' % what
    return t2


def param_value(t, name):
    m = re.findall(r'(?m)^' + re.escape(name) + r'\s*=\s*([-+0-9.eE]+)\s*;', t)
    assert len(m) == 1, 'INV: %s has %d numeric assignment lines (expected 1)' % (name, len(m))
    return float(m[0])


def set_param(t, name, value, what):
    t2, n = re.subn(r'(?m)^(' + re.escape(name) + r'\s*=\s*)[^;]+;', lambda m: m.group(1) + str(value) + ';', t)
    assert n == 1, 'INV %s: %s has %d assignment lines (expected 1)' % (what, name, n)
    return t2


def envf(name, default):
    v = os.environ.get(name, '').strip()
    if v == '':
        return default
    return float(v)


def dbase_series(joint, names):
    """Read series from the dbase the workspace pipeline left: <root>/auspac/data/dbase_updated.mat next to <root>/auspac/model/<joint>.
    INV_DBASE overrides the path. Returns {name: list of floats} and the start quarter."""
    import numpy as np
    import scipy.io as sio
    p = os.environ.get('INV_DBASE') or os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(joint))), 'data', 'dbase_updated.mat')
    assert os.path.isfile(p), 'INV: no dbase at %s (set INV_DBASE, or the reference by its INV_*_REF variable)' % p
    m = sio.loadmat(p)
    nm = [str(x[0]) for x in np.ravel(m['NAMES__'])]
    D = m['DATA__']
    out = {}
    for k in names:
        assert k in nm, 'INV: dbase %s lacks %s' % (p, k)
        out[k] = D[:, nm.index(k)].astype(float)
    return out, str(np.ravel(m['INIT__'])[0]), p


def last_finite(x):
    import numpy as np
    ok = np.where(np.isfinite(x))[0]
    assert ok.size, 'INV: no finite value'
    return int(ok[-1]), float(x[ok[-1]])


def write(p, t, tag):
    open(p, 'w', encoding='utf-8').write(t)
    print('%s: written %s' % (tag, p))
