#!/usr/bin/env python3
"""oe3_lr_diff.py -- programme OB, row OE3 (specs/OE3_SPEC.md sections 5, 5b, 6 C5 and 7 K1/K2). A READ of Tier D long-run reports; no MATLAB.

  oe3_lr_diff.py <run N report> <variant report> [--label A|IO|C]
      every R0 LRROW of the variant against run N's (the null patch, control C1), row by row: rows whose dev@T moved by more than 0.001 or
      whose verdict changed; one ARMDIFF line per arm (rows that differ at the printed precision, largest |change of dev@T|); the rows that
      NEWLY FAIL (adoption rule item 4); K1 and K2 computed and printed PASS or KILL; the eps_tot_perm rows section 5 predicts.
  oe3_lr_diff.py --pair <IO report> <C report> [--null <N report>] [--panel-pair <IO panel csv> <C panel csv>]
      control C5: every R0 row that differs between IO and C at the printed precision (only eps_tot_perm rows may); the AU_NFA_GDP rows of
      section 5b with each run's value and verdict; with --panel-pair, every dev_panel cell (regime, shock, leg) whose printed value or peak
      quarter differs between the two CSVs outside eps_tot_perm (dev_panel_diff.py reports only moves over 10 %, so this is the exact form).
      Closing line: 'OE3 C5 PAIR: DONE (...)' only when C5 LR (and, with --panel-pair, C5 PANEL) PASS; otherwise 'OE3 C5 PAIR: STOP C5 FAIL ...' and
      exit status 1. In the single form the closing line is 'OE3 LR DIFF (<label>): ...'; K1 and K2 there are VERDICTS (KILL is a result), not controls.
Report format (auspac/probes/lr_probe.m): LRROW | wall | arm | regime | object | unit | required | tol | dev@T/2 | dev@T-40 | dev@T | verdict"""
import csv, sys

K1_ARMS = ('eps_tot_perm', 'eps_wdr_perm', 'eps_eff_bar')   # R491's well-posed permanent arms (spec section 7, K1)
K1_BAR, K2_BAR = 0.005, 0.02                                  # pp; pp a year
LR_TOL, PANEL_ABS, PANEL_REL = 2e-6, 1e-6, 1e-5               # C5 equality: the printed precision plus solver noise


def rows(path, regime='R0'):
    d = {}
    for line in open(path, encoding='utf-8', errors='replace'):
        if not line.strip().startswith('LRROW'):
            continue
        p = [x.strip() for x in line.split('|')]
        if len(p) < 12 or p[3] != regime:
            continue
        d[(p[2], p[4])] = {'wall': p[1], 'unit': p[5], 'req': p[6], 'tol': p[7], 'half': p[8], 't40': p[9], 'T': p[10], 'v': p[11]}
    assert d, f'oe3_lr_diff: no {regime} LRROW lines in {path}'
    return d


def num(s):
    try:
        return float(s)
    except ValueError:
        return float('nan')


def stamp(path):
    for line in open(path, encoding='utf-8', errors='replace'):
        if line.startswith('run stamp:'):
            return line.strip()
    return 'run stamp: (none)'


def failing(v):
    """not passing, in close_out_2026-11-13/tools/a3/lr_diff.py's convention: anything but PASS, REPORT or ABSENT (FAIL, MOVING, CONVERGING)"""
    return bool(v) and not v.startswith(('PASS', 'REPORT', 'ABSENT'))


def single(null_p, var_p, label):
    N, V = rows(null_p), rows(var_p)
    print(f'OE3 LR DIFF -- {label} against run N (the null patch), R0 rows; a READ')
    print(f'  N: {null_p}\n     {stamp(null_p)}\n  {label}: {var_p}\n     {stamp(var_p)}')
    arms = sorted({k[0] for k in V})
    missing = sorted(set(N) - set(V)); extra = sorted(set(V) - set(N))
    if missing or extra:
        print(f'  rows only in N: {len(missing)} {missing[:6]} | rows only in {label}: {len(extra)} {extra[:6]}')
    print('\n  rows whose dev@T moved by more than 0.001 or whose verdict changed:')
    print('  %-15s %-18s %-7s %12s %12s %10s  %s' % ('arm', 'object', 'unit', 'N dev@T', f'{label} dev@T', 'change', 'verdict N -> ' + label))
    nchg = 0
    for k in sorted(set(N) & set(V)):
        a, b = N[k], V[k]; d = num(b['T']) - num(a['T'])
        if abs(d) > 0.001 or a['v'] != b['v']:
            nchg += 1
            print('  %-15s %-18s %-7s %12s %12s %+10.6f  %s -> %s' % (k[0], k[1], b['unit'], a['T'], b['T'], d, a['v'], b['v']))
    if not nchg:
        print('  none')
    print('\n  per arm (rows differing at the printed precision; the largest |change of dev@T|):')
    for arm in arms:
        ks = [k for k in V if k[0] == arm and k in N]
        dif = [k for k in ks if (N[k]['half'], N[k]['t40'], N[k]['T'], N[k]['v']) != (V[k]['half'], V[k]['t40'], V[k]['T'], V[k]['v'])]
        mx = max([abs(num(V[k]['T']) - num(N[k]['T'])) for k in dif] or [0.0])
        print(f'  ARMDIFF {arm:<15} {len(dif):3d} of {len(ks):3d} rows differ | max |change of dev@T| {mx:.6f}')
    newfail = [k for k in set(N) & set(V) if failing(V[k]['v']) and not failing(N[k]['v'])]
    print(f'\n  NEWLY FAILING rows (adoption rule item 4: none may; not passing = anything but PASS, REPORT, ABSENT): {len(newfail)}')
    for k in sorted(newfail):
        print('    %-15s %-18s %s -> %s (dev@T %s -> %s, tol %s)' % (k[0], k[1], N[k]['v'], V[k]['v'], N[k]['T'], V[k]['T'], V[k]['tol']))
    wch = [k for k in set(N) & set(V) if failing(V[k]['v']) and failing(N[k]['v']) and V[k]['v'].split()[0] != N[k]['v'].split()[0]]
    print(f'  verdict-word changes among rows not passing in both (e.g. CONVERGING -> FAIL): {len(wch)}')
    for k in sorted(wch):
        print('    %-15s %-18s %s -> %s (dev@T %s -> %s)' % (k[0], k[1], N[k]['v'], V[k]['v'], N[k]['T'], V[k]['T']))
    print('\n  section 5 reads, eps_tot_perm (dev@T = Q200):')
    for obj in ('RER', 'AU_U_GAP', 'cpi_infl', 'AU_I_AU', 'AU_NFA_GDP', 'AU_YER', 'AU_HH_COR'):
        k = ('eps_tot_perm', obj)
        if k in V and k in N:
            print('    %-12s %-7s N %12s | %s %12s | change %+.6f' % (obj, V[k]['unit'], N[k]['T'], label, V[k]['T'], num(V[k]['T']) - num(N[k]['T'])))
    # K1, K2 (spec section 7)
    k1 = []
    for arm in K1_ARMS:
        k = (arm, 'AU_U_GAP')
        if k not in V or k not in N:
            k1.append((arm, None)); print(f'K1 {arm}: AU_U_GAP row ABSENT -- cannot be read'); continue
        a, b = num(N[k]['T']), num(V[k]['T']); further = abs(b) - abs(a)
        ok = further <= K1_BAR
        k1.append((arm, ok))
        print(f'K1 {arm}: AU_U_GAP at Q200 N {a:+.6f} | {label} {b:+.6f} | further from zero by {further:+.6f} pp (bar {K1_BAR}) -> {"PASS" if ok else "KILL"}')
    k = ('eps_tot_perm', 'cpi_infl')
    if k in V:
        c = num(V[k]['T']); k2 = abs(c) <= K2_BAR
        print(f'K2 eps_tot_perm: |CPI inflation| at Q200 {abs(c):.6f} pp a year (N {num(N[k]["T"]):+.6f}; bar {K2_BAR}) -> {"PASS" if k2 else "KILL"}')
    else:
        k2 = None; print('K2 eps_tot_perm: cpi_infl row ABSENT -- cannot be read')
    k1v = 'ABSENT' if any(o is None for _, o in k1) else ('PASS' if all(o for _, o in k1) else 'KILL')
    k2v = 'ABSENT' if k2 is None else ('PASS' if k2 else 'KILL')
    print(f'OE3 LR DIFF ({label}): {nchg} row(s) moved or re-verdicted over {len(arms)} arms; NEWLY FAILING {len(newfail)}; K1 {k1v}; K2 {k2v}'
          + ('' if label == 'IO' else ' (K1/K2 bind IO only; printed for the record)'))


def panel_load(p):
    D = {}
    for r in csv.DictReader(open(p)):
        key = (r['regime'], r['cert'] + (('/' + r['arm']) if r['arm'] else ''), r['leg'])
        D[key] = (r['val'], r['q'], r['status'])
    return D


def pair(io_p, c_p, null_p, panels):
    I, C = rows(io_p), rows(c_p); Nn = rows(null_p) if null_p else {}
    print('OE3 C5 -- IO against C (they differ only in au_oe3_k, which multiplies the change of the commodity trend); R0 rows; a READ')
    print(f'  IO: {stamp(io_p)}\n  C:  {stamp(c_p)}')
    # equal = the same verdict and the three dev columns within LR_TOL (the report prints %.6f: one unit in the last digit plus solver noise,
    # since IO and C are separate compiles whose Jacobians differ in the au_oe3_k entry)
    same = lambda a, b: a['v'] == b['v'] and all(abs(num(a[c]) - num(b[c])) <= LR_TOL for c in ('half', 't40', 'T'))
    dif = [k for k in sorted(set(I) | set(C)) if k not in I or k not in C or not same(I[k], C[k])]
    out = [k for k in dif if k[0] != 'eps_tot_perm']
    for k in dif:
        a, b = I.get(k), C.get(k)
        print('  %-15s %-18s IO %12s %-22s | C %12s %-22s%s' % (k[0], k[1], a['T'] if a else '-', a['v'] if a else 'ABSENT', b['T'] if b else '-',
                                                               b['v'] if b else 'ABSENT', '' if k[0] == 'eps_tot_perm' else '   <-- OUTSIDE eps_tot_perm'))
    print(f'C5 LR: {"PASS" if not out else "FAIL"} -- {len(dif)} row(s) differ (tolerance {LR_TOL:g} on dev@T/2, dev@T-40, dev@T; verdict equal), {len(out)} outside eps_tot_perm' + (f' (arms {sorted({k[0] for k in out})})' if out else ''))
    print('\n  section 5b, AU_NFA_GDP at Q200 (R0): value and verdict per run')
    for arm in sorted({k[0] for k in I}):
        k = (arm, 'AU_NFA_GDP')
        if k not in I:
            continue
        n = Nn.get(k)
        print('    %-15s N %12s %-24s | IO %12s %-24s | C %12s %-24s' % (arm, n['T'] if n else '-', n['v'] if n else '-', I[k]['T'], I[k]['v'],
                                                                        C[k]['T'] if k in C else '-', C[k]['v'] if k in C else '-'))
    if panels:
        P1, P2 = panel_load(panels[0]), panel_load(panels[1])
        keys = sorted(set(P1) | set(P2)); bad = []; qnote = []
        for k in keys:
            if k[1].split('/')[0] == 'eps_tot_perm':
                continue
            a, b = P1.get(k), P2.get(k)
            if a is None or b is None or a[2] != b[2]:
                bad.append(k); continue
            if a[2] != 'ok':
                continue
            va, vb = num(a[0]), num(b[0])
            if abs(va - vb) > max(PANEL_ABS, PANEL_REL * abs(va)):
                bad.append(k)
            elif a[1] != b[1]:
                qnote.append(k)
        for k in bad[:40]:
            print(f'    PANEL {k[0]:<4} {k[1]:<16} {k[2]:<28} IO {P1.get(k)} | C {P2.get(k)}')
        for k in qnote[:20]:
            print(f'    PANEL-Q {k[0]:<4} {k[1]:<16} {k[2]:<28} the same value, peak quarter IO {P1[k][1]} | C {P2[k][1]} (a flat peak; not a failure)')
        print(f'C5 PANEL: {"PASS" if not bad else "FAIL"} -- (tolerance max({PANEL_ABS:g}, {PANEL_REL:g} x |value|); the official C5 instrument is dev_panel_diff.py) {len(bad)} of {sum(1 for k in keys if k[1].split("/")[0] != "eps_tot_perm")} cells outside eps_tot_perm differ at the printed precision')
        return (not out) and (not bad)
    return not out


def main(argv):
    if '--pair' in argv:
        i = argv.index('--pair'); io_p, c_p = argv[i + 1], argv[i + 2]
        null_p = argv[argv.index('--null') + 1] if '--null' in argv else None
        panels = None
        if '--panel-pair' in argv:
            j = argv.index('--panel-pair'); panels = (argv[j + 1], argv[j + 2])
        ok = pair(io_p, c_p, null_p, panels)
        # the closing line (oe3_dev.sh X stops on a file without it); after a failed C5 it is a STOP with status 1, never DONE (fixer pass 2, 2026-12-03)
        if not ok:
            print('OE3 C5 PAIR: STOP C5 FAIL -- au_oe3_k reaches something other than the commodity trend\'s change (the C5 lines and the OUTSIDE / PANEL rows above)')
            return 1
        print(f'OE3 C5 PAIR: DONE ({"C5 LR PASS, C5 PANEL PASS" if panels else "C5 LR PASS; no --panel-pair, so C5 PANEL was not read"})')
        return 0
    pos = [a for a in argv if not a.startswith('--')]
    label = argv[argv.index('--label') + 1] if '--label' in argv else 'variant'
    pos = [a for a in pos if a != label]
    if len(pos) != 2:
        print(__doc__); return 2
    single(pos[0], pos[1], label)
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
