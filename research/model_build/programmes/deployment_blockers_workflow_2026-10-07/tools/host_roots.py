#!/usr/bin/env python3
"""host_roots.py -- ROW DB2.3: the roots of each PAC host's OWN homogeneous polynomial at the shipped (ec, ar) and, where a block
report prints a native fit, at the native (ec, ar). MATLAB-free: values from auspac/aux/auspac_model_object.json (freshness asserted).

The host's own dynamics with its target held fixed:  dy_t = -ec*y_{t-1} + sum_j a_j*dy_{t-j}  (y in logs), i.e.
  y_t = (1 - ec + a_1) y_{t-1} + sum_{k=2..m} (a_k - a_{k-1}) y_{t-k} - a_m y_{t-m-1};  roots = eigenvalues of the companion matrix.
Modulus > 1 is explosive; a complex pair of modulus r and angle th oscillates with period 2*pi/|th| quarters.
Lag structures read from auspac/model/consumption_joint.mod (equation line cited per host): a_2 on AU_DLN_IB1(-1) = dlog y(-2) (binv);
a_2 on AU_DLN_N2 = dlog y(-2), a_3 on AU_DLN_N2(-1) = dlog y(-3) (employment). Native (ec, ar) from the block reports' NATIVE FIT
lines (consumption has none: the block carries no NLS call, review §3.3); native a_2/a_3 are not printed, so the shipped ones are held.
  python3 host_roots.py            -> prints the table and writes auspac/aux/host_roots_pin.txt (the shipped set, MEASURED pin)
  python3 host_roots.py --check    -> Check ROOTS: a shipped root crossing real->complex or a modulus rising by > 0.05 vs the pin FAILS
"""
import os, sys, re, json, hashlib, cmath, math, glob
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.abspath(os.path.join(HERE, '..', '..', '..', '..', '..'))
OBJ = os.path.join(ROOT, 'auspac', 'aux', 'auspac_model_object.json'); MOD = os.path.join(ROOT, 'auspac', 'model', 'consumption_joint.mod')
PIN = os.path.join(ROOT, 'auspac', 'aux', 'host_roots_pin.txt'); BLK = os.path.join(ROOT, 'auspac', 'blocks')
HOSTS = [  # host, ec param, ar params in lag order, joint .mod line, block report file
 ('consumption', 'au_ecm_pac_consumption', ['au_hh_cor_pac_L1'], 2180, 'consumption'),
 ('mining', 'au_ecm_pac_mining', ['au_ib_m_pac_L1'], 2261, 'mining'),
 ('business investment', 'au_ecm_pac_binv', ['au_ib_nm_pac_L1', 'au_ib_nm_pac_L2'], 2357, 'business_inv'),
 ('dwellings', 'au_ecm_pac_ih', ['au_ih_pac_L1'], 2483, 'dwelling'),
 ('employment', 'au_ecm_pac_l', ['au_l_pac_L1', 'au_l_pac_L2', 'au_l_pac_L3'], 2531, 'employment'),   # ROW SP.C3: the host is market total hours (R212)
 ('prices', 'au_ecm_pac_pq', ['au_pq_pac_L1'], 2561, 'prices'),
 ('wages', 'au_ecm_pac_w', ['au_w_pac_L1'], 2729, 'wages'),
 ('exports', 'au_ecm_pac_x', ['au_x_pac_L1'], 2741, 'exports'),
 ('imports', 'au_ecm_pac_m', ['au_m_pac_L1'], 2783, 'imports'),
 ('government', 'au_ecm_pac_g', ['au_g_pac_L1'], 2804, 'fiscal'),
]
def roots(ec, a):
    m = len(a); c = [1 - ec + a[0]] + [a[k] - a[k-1] for k in range(1, m)] + [-a[m-1]]
    C = np.zeros((m+1, m+1)); C[0, :] = c; C[1:, :-1] = np.eye(m)
    return sorted(np.linalg.eigvals(C), key=lambda z: -abs(z))
def describe(rs):
    out = []
    for z in rs:
        r, th = abs(z), abs(cmath.phase(z))
        out.append(f'{r:.4f}' + (f'∠{2*math.pi/th:.1f}q' if abs(z.imag) > 1e-9 else ('r' if z.real >= 0 else 'r-')))
    return out
def native(block, ec, a):
    f = os.path.join(BLK, f'{block}_block_report.txt')
    if not os.path.exists(f): return None
    t = open(f, errors='replace').read(); nec = re.search(re.escape(ec) + r'\s+native\s+([-+0-9.]+)', t)
    if not nec: return None
    na = list(a[1])
    for k, nm in enumerate(a[0]):
        m = re.search(re.escape(nm) + r'\s+native\s+([-+0-9.]+)', t)
        if m: na[k] = float(m.group(1))
    return float(nec.group(1)), na
def main(argv):
    o = json.load(open(OBJ)); live = hashlib.sha1(b'blob %d\0' % os.path.getsize(MOD) + open(MOD, 'rb').read()).hexdigest()
    assert o['stamp']['mod_sha1'] == live, 'model object STALE'
    P = {p['name']: float(p['value']) for p in o['param']}
    rows = []
    for host, ec, ars, line, blk in HOSTS:
        e, a = P[ec], [P[x] for x in ars]; rs = roots(e, a)
        nat = native(blk, ec, (ars, a)); nrs = roots(*nat) if nat else None
        rows.append((host, e, a, rs, nat, nrs, line))
    hdr = f'{"host":22s} {"ec":>8s} {"ar lags":>22s}  {"shipped roots (modulus, period)":40s} {"native ec":>9s} {"native roots":40s}'
    lines = [hdr]
    for host, e, a, rs, nat, nrs, line in rows:
        lines.append(f'{host:22s} {e:8.4f} {str([round(x,4) for x in a]):>22s}  {", ".join(describe(rs)):40s} ' + (f'{nat[0]:9.4f} {", ".join(describe(nrs)):40s}' if nat else f'{"none":>9s} (no native fit printed)') + f'  [joint .mod:{line}]')
    pin_rows = {h: [(round(abs(z), 6), abs(z.imag) > 1e-9) for z in rs] for h, _, _, rs, _, _, _ in rows}
    if '--check' in argv:
        if not os.path.exists(PIN): print('CHECK ROOTS: FAIL -- no pin'); return 1
        pinned = {}
        for l in open(PIN):
            m = re.match(r'^(\S[^|]*?)\s*\|\s*(.*)$', l.strip())
            if m and not l.startswith('#'): pinned[m.group(1)] = [(float(x.split(':')[0]), x.split(':')[1] == 'c') for x in m.group(2).split()]
        f = []
        for h, cur in pin_rows.items():
            old = pinned.get(h)
            if old is None: f.append(f'{h}: not in the pin'); continue
            for k, ((r, c), (r0, c0)) in enumerate(zip(cur, old)):
                if c and not c0: f.append(f'{h}: root {k+1} crossed real->complex (modulus {r:.4f})')
                if r - r0 > 0.05: f.append(f'{h}: root {k+1} modulus rose {r0:.4f} -> {r:.4f} (> 0.05)')
        for x in f: print('  ' + x)
        print(f'CHECK ROOTS (host roots): {"PASS" if not f else "FAIL"} -- {len(pin_rows)} hosts against auspac/aux/host_roots_pin.txt' + ('' if not f else f' ({len(f)} finding(s))'))
        return 1 if f else 0
    print('\n'.join(lines))
    with open(PIN, 'w') as fh:
        fh.write('# host_roots_pin.txt -- ROW DB2.3 (Check ROOTS). PIN-CLASS: MEASURED (host_roots.py from the live model object).\n# PIN-CLASS: MEASURED\n# PIN-CLASS-WHY: every row is computed by host_roots.py from the live model object (a battery regenerates the object); a changing commit carries that battery token\n')
        fh.write('# Per host: the roots of the host\'s own homogeneous polynomial at the shipped (ec, ar): modulus:r|c (real|complex), largest first.\n')
        fh.write('# RATCHET: a root crossing real->complex, or a modulus rising by more than 0.05, is a disclosure the landing row must own. Re-pin only with that row.\n')
        fh.write(f'# model {o["stamp"]["mod_sha1"][:12]}\n')
        for h, cur in pin_rows.items(): fh.write(f'{h} | ' + ' '.join(f'{r:.6f}:{"c" if c else "r"}' for r, c in cur) + '\n')
    print(f'pin written: {PIN}')
    return 0
if __name__ == '__main__': sys.exit(main(sys.argv[1:]))
