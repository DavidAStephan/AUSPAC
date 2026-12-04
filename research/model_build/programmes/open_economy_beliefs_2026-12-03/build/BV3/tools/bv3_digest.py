#!/usr/bin/env python3
"""bv3_digest.py -- row BV3: NUMBERS ONLY, each kill clause's inputs per workspace read, for WF-2's adjudication (specs/BV3_SPEC.md sections 6, 7, 10).
It prints a mechanical reading beside each number (the clause's own arithmetic); the verdict is WF-2's. Also the N1 / C-V control of bv3_ws_read.sh.

  bv3_digest.py n1 <base joint .mod> <workspace joint .mod> <host> [<host> ...]
      N1: every changed non-comment line of the joint is a NUMERIC parameter assignment of a name the read's hosts may move (the speed and, for a set,
      its members; h_pac_<host>_* (the MC14 derived constant included); the host's growth-neutrality parameter; price also au_pq_rer and au_pq_pitar;
      consumption also ROW CO2's au_cyx_y1/y2/p1/p2, derived from the speed). Anything else, an added or a
      dropped line included, is a STOP. C-V: each host's h vector differs from the base (max |diff| > 1e-6), else STOP (the voided parameter-only read).
      hosts: binv price consumption dwelling hours_k hours_set.   Tokens 'BV3 N1: PASS|STOP', 'BV3 C-V: PASS|STOP'.
  bv3_digest.py read <label> --base record|bv2 [--hosts h1,h2]
      reads research/.../open_economy_beliefs_2026-12-03/evidence/BV3_<label>_* against its own base's files (never the other base's) and prints:
      clause 2 (pilot), N1/C-V, clause 3 (panel cells, W1, W2, W3e, the W3e host rows, the planted W3e controls firing), K4, clause 4 (Q200 rows
      newly not passing; Q400 rows newly MOVING; fix round 2: over the BASE report's arms, an arm the read did not solve counted NEWLY NOT SOLVED), K6, K7, K1 and clause 5 (bv3_usign.py), K5's inputs (the panel diff's sign cells).
      Token 'BV3 DIGEST (<label>): DONE'.
"""
import difflib, os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bv3_usign as U

REPO = '/Users/davidstephan/Documents/AUSPAC'
EV = os.environ.get('BV3_EV') or os.path.join(REPO, 'research', 'model_build', 'programmes', 'open_economy_beliefs_2026-12-03', 'evidence')   # BV3_EV: a dry run only
RD = os.path.join(REPO, 'research', 'model_build', 'programmes', 'rdp_review_rows_2026-12-02', 'evidence')
NUM = re.compile(r'^\s*([A-Za-z]\w*)\s*=\s*([-+]?[0-9.]+(?:[eE][-+]?\d+)?)\s*;')
ALLOW = {
    'binv': (['au_ecm_pac_binv', 'pac_binv_component1_pac_growth_neutrality_correction'], 'h_pac_binv_'),
    'price': (['au_ecm_pac_pq', 'pac_pq_component1_pac_growth_neutrality_correction', 'au_pq_rer', 'au_pq_pitar', 'au_pq_pac_L1'], 'h_pac_pq_'),   # RUN-1 R1-8: L1 is NLS-estimated conditional on the speed (prices.m:2304) and au_pq_pitar = 1 - L1 - ... (prices.m:2332)
    # consumption: ROW CO2's four coefficients are COMPUTED from the speed by apply_review_rows.m:577-594 (d0 = au_ecm_pac_consumption; joint :2470-2473),
    # so a new consumption speed moves them (fix round 2026-12-03, finding BV3.2). au_cyx_on is a switch and stays out of the list.
    'consumption': (['au_ecm_pac_consumption', 'pac_consumption_component1_pac_growth_neutrality_correction', 'au_cyx_y1', 'au_cyx_y2', 'au_cyx_p1', 'au_cyx_p2'], 'h_pac_consumption_'),
    'dwelling': (['au_ecm_pac_ih', 'pac_ih_component1_pac_growth_neutrality_correction'], 'h_pac_ih_'),
    'hours_k': (['au_ecm_pac_l', 'pac_l_component1_pac_growth_neutrality_correction'], 'h_pac_l_'),
    'hours_set': (['au_ecm_pac_l', 'au_l_pac_L1', 'au_l_dy', 'pac_l_component1_pac_growth_neutrality_correction'], 'h_pac_l_'),
}
EDIT_HOST = {'binv': 'binv', 'pq': 'price', 'cons': 'consumption', 'ih': 'dwelling', 'hours_k': 'hours_k', 'hours_set': 'hours_set'}


def code_lines(path):
    return [l.rstrip('\n') for l in open(path, encoding='utf-8', errors='replace') if not l.lstrip().startswith('//')]


def n1(base, ws, hosts):
    for h in hosts:
        if h not in ALLOW:
            sys.exit(f'bv3_digest n1: unknown host {h}')
    names = set(); prefixes = []
    for h in hosts:
        names.update(ALLOW[h][0]); prefixes.append(ALLOW[h][1])
    ok_name = lambda n: n in names or any(n.startswith(p) for p in prefixes)
    a, b = code_lines(base), code_lines(ws)
    bad, moved = [], {}
    for op, i1, i2, j1, j2 in difflib.SequenceMatcher(None, a, b, autojunk=False).get_opcodes():
        if op == 'equal':
            continue
        if op != 'replace' or (i2 - i1) != (j2 - j1):
            bad.extend([f'{op}: base {l[:150]}' for l in a[i1:i2]] + [f'{op}: read {l[:150]}' for l in b[j1:j2]])
            continue
        for la, lb in zip(a[i1:i2], b[j1:j2]):
            ma, mb = NUM.match(la), NUM.match(lb)
            if not (ma and mb and ma.group(1) == mb.group(1) and ok_name(ma.group(1))):
                bad.append(f'changed line not allowed: base {la[:150]} | read {lb[:150]}')
                continue
            moved[ma.group(1)] = (float(ma.group(2)), float(mb.group(2)))
    print(f'N1 hosts {",".join(hosts)}: {len(moved)} parameter line(s) changed, {len(bad)} line(s) not allowed')
    for n in sorted(moved):
        if not any(n.startswith(p) for p in prefixes):
            print(f'  {n:60s} {moved[n][0]:+.10g} -> {moved[n][1]:+.10g}')
    for x in bad[:40]:
        print('  STOP ' + x)
    print(f'BV3 N1: {"PASS" if not bad else "STOP"}')
    pa = {m.group(1): float(m.group(2)) for m in map(NUM.match, a) if m}
    pb = {m.group(1): float(m.group(2)) for m in map(NUM.match, b) if m}
    cv_ok = True
    for h in hosts:
        p = ALLOW[h][1]; ks = [k for k in pa if k.startswith(p)]
        d = max([abs(pb.get(k, float('nan')) - pa[k]) for k in ks] or [0.0])
        ok = bool(ks) and d > 1e-6
        cv_ok &= ok
        print(f'C-V {h}: {len(ks)} {p}* parameters, max |h_read - h_base| {d:.3e} -> {"moved" if ok else "DID NOT MOVE"}')
    print(f'BV3 C-V: {"PASS" if cv_ok else "STOP"}')


def lrrows(path):
    d = {}
    for l in open(path, encoding='utf-8', errors='replace'):
        if l.strip().startswith('LRROW'):
            p = [x.strip() for x in l.split('|')]
            d[(p[2], p[3], p[4])] = p
    return d


def lrbase(path):
    d = {}
    for l in open(path, encoding='utf-8', errors='replace'):
        if l.strip().startswith('LRBASE'):
            p = [x.strip() for x in l.split('|')]
            d[p[2]] = float(p[-1])
    return d


def lrarms(path):
    """{arm: 'SOLVED' | 'ABSENT'} for the R0 regime, from the 'LRARM | <arm> | R0 | <status> | ...' lines (lr_probe.m:385, :390)."""
    d = {}
    for l in open(path, encoding='utf-8', errors='replace'):
        if l.strip().startswith('LRARM |'):
            p = [x.strip() for x in l.split('|')]
            if len(p) >= 4 and p[2] == 'R0':
                d[p[1]] = p[3]
    return d


def lrtoken(path):
    """the probe's final token line ('^LR NEUTRALITY PROBE ...', lr_probe.m:485), or '' for a report cut short (only the header is written first)."""
    t = [l.rstrip('\n') for l in open(path, encoding='utf-8', errors='replace') if l.startswith('LR NEUTRALITY PROBE')]
    return t[-1] if t else ''


def bad_v(v):
    # fix round 2: a bare 'ABSENT' is a WALL object missing from the model, which lr_probe.m:395-398 says 'still FAILS'; only 'REPORT ABSENT'
    # (first word REPORT) is skipped, as every REPORT row is
    return not v.startswith(('PASS', 'REPORT'))


def fail_v(v):
    return v.startswith('FAIL') or v == 'ABSENT'


def fval(s):
    try:
        return float(s)
    except ValueError:
        return float('nan')


def read(label, base, hosts):
    f = lambda suf: os.path.join(EV, f'BV3_{label}_{suf}')
    if base == 'record':
        B = {'lr': os.path.join(RD, 'RDRL1_lr_R0_report.txt'), 'q400': os.path.join(RD, 'RDRL1_q400_R0_report.txt'), 'pf': os.path.join(RD, 'RDRL1_pf_gates.txt'),
             'paths': os.path.join(EV, 'BV3_D0_paths.txt') + ':1/2'}
    else:
        B = {'lr': os.path.join(EV, 'BV3_base_lr_R0_report.txt'), 'q400': os.path.join(EV, 'BV3_base_q400_R0_report.txt'), 'pf': os.path.join(EV, 'BV3_base_pf_gates.txt'),
             'paths': os.path.join(EV, 'BV3_base_paths.txt') + ':1/1'}
    print(f'BV3 DIGEST ({label}) | base {base} | hosts {",".join(hosts) or "?"} | numbers only; the verdict is WF-2\'s')
    for k, v in B.items():
        print(f'  base {k}: {v}')
    # clause 2: the pilot
    pl = open(f('ws_pilot.log'), encoding='utf-8', errors='replace').read() if os.path.exists(f('ws_pilot.log')) else ''
    pg = open(f('pilot_gate.txt'), encoding='utf-8', errors='replace').read() if os.path.exists(f('pilot_gate.txt')) else ''
    print(f'\nCLAUSE 2 pilot: log {"present" if pl else "MISSING"}; "PILOT: ABORTED" {"PRESENT" if "PILOT: ABORTED" in pl else "absent"}; gate report "PILOT GATE: ALL PASS" {"present" if "PILOT GATE: ALL PASS" in pg else "ABSENT"}')
    for nm in ('n1.txt', 'n2.txt'):
        if os.path.exists(f(nm)):
            for l in open(f(nm), encoding='utf-8'):
                if l.startswith(('BV3 N1', 'BV3 C-V', 'C-V', 'N2', 'N1')):
                    print('  ' + l.rstrip())
    # clause 3: panel cells and walls
    if os.path.exists(f('panel.csv')):
        rows = [l.rstrip('\n').split(',') for l in open(f('panel.csv'), encoding='utf-8')][1:]
        nok = [r for r in rows if r and r[-1] != 'ok']
        print(f'\nCLAUSE 3 panel: {len(rows)} cells, {len(nok)} not ok' + ''.join(f'\n  {",".join(r)[:160]}' for r in nok[:12]))
    else:
        print('\nCLAUSE 3 panel: MISSING')
    if os.path.exists(f('panel_diff.txt')):
        t = open(f('panel_diff.txt'), encoding='utf-8', errors='replace').read().splitlines()
        sg = [l for l in t if 'SIGN' in l.upper()]
        print(f'K5 inputs: panel diff last line: {t[-1] if t else "(empty)"}; {len(sg)} line(s) mention a sign change' + ''.join(f'\n  {l[:180]}' for l in sg[:20]))
    for tag, path in (('read', f('pf_gates.txt')), ('base', B['pf'])):
        if not os.path.exists(path):
            print(f'walls {tag}: MISSING {path}')
            continue
        t = open(path, encoding='utf-8', errors='replace').read()
        st = re.search(r'run stamp: (.*)', t)
        w = {k: (re.search(r'WALL ' + re.escape(k) + r' : (\w+)', t) or [None, '?'])[1] for k in ('W1', 'W2', 'W3e')}
        print(f'walls {tag} (stamp {st.group(1) if st else "?"}): W1 {w["W1"]}, W2 {w["W2"]}, W3e {w["W3e"]}')
        for m in re.finditer(r'(?m)^\s+(AU_\w+)\s+ec ([0-9.]+) rho1 ([0-9.]+) rho2 ([0-9.]+) .*?E\(L2\) ([0-9.eE+-]+) .*?(PASS|SMALL|WARN|FAIL)\s*$', t):
            k4 = ' (K4: E(L2) < 9.531e-06 ' + ('yes' if float(m.group(5)) < 9.531e-6 else 'NO') + ')' if m.group(1) in ('AU_PQ_NM', 'AU_HH_COR') else ''
            print(f'  W3e {tag} {m.group(1):10s} ec {m.group(2)} rho1 {m.group(3)} rho2 {m.group(4)} E(L2) {m.group(5)} {m.group(6)}{k4}')
        if tag == 'read':
            for key in ('WITNESS-NEG', 'NC4', 'NC-R'):
                ln = [l for l in t.splitlines() if key in l]
                print(f'  planted control {key}: {"FIRES" if ln and "FIRES" in ln[0] else "NOT SEEN FIRING"}')
    # clause 4: the eighteen R0 arms at Q200 and the Q400 read, against the base's own reports
    for tag, rf, bf in (('Q200', f('lr_R0_report.txt'), B['lr']), ('Q400', f('q400_R0_report.txt'), B['q400'])):
        if not (os.path.exists(rf) and os.path.exists(bf)):
            print(f'\nCLAUSE 4 {tag}: MISSING {rf if not os.path.exists(rf) else bf}')
            continue
        a, b = lrrows(bf), lrrows(rf)
        # fix round 2: the arm set comes from the BASE report (a read arm that did not solve has no LRROW lines and would otherwise vanish from the
        # clause); a base arm the read did not solve, or one absent from the read, is NEWLY NOT SOLVED and counts with NEWLY FAIL (Q200) / NEWLY
        # MOVING (Q400); so does a base row (of an arm solved in both) missing from a read report cut short
        ma, mb = lrarms(bf), lrarms(rf)
        arms = set(ma)
        if not lrtoken(rf):
            print(f'\n  {tag} READ REPORT CUT SHORT: no final "LR NEUTRALITY PROBE" line in {rf}; every row below is incomplete')
        ns = sorted(x for x in arms if ma[x] == 'SOLVED' and mb.get(x) != 'SOLVED')
        a = {k: v for k, v in a.items() if k[0] in arms and k[1] == 'R0'}
        b = {k: v for k, v in b.items() if k[1] == 'R0'}
        miss = sorted(k for k in a if k not in b and ma.get(k[0]) == 'SOLVED' and mb.get(k[0]) == 'SOLVED')
        if tag == 'Q200':
            new = [k for k in b if bad_v(b[k][-1]) and not (k in a and bad_v(a[k][-1]))]
            nf = [k for k in b if fail_v(b[k][-1]) and not (k in a and fail_v(a[k][-1]))]
            cl = [f'{k[0]} {k[2]}' for k in sorted(nf)] + [f'{x} NOT SOLVED' for x in ns] + [f'{k[0]} {k[2]} ROW MISSING' for k in miss]
            print(f'\nCLAUSE 4 Q200: {len(arms)} base arms ({sum(v == "SOLVED" for v in ma.values())} solved in the base, {sum(v == "SOLVED" for v in mb.values())} in the read); '
                  f'not passing base {sum(bad_v(v[-1]) for v in a.values())} -> read {sum(bad_v(v[-1]) for v in b.values())}; '
                  f'NEWLY FAIL {len(cl)} (the clause: {", ".join(cl) or "none"}); newly not passing in any form {len(new)} (listed)')
        else:
            new = [k for k in b if 'MOVING' in b[k][-1] and not (k in a and 'MOVING' in a[k][-1])]
            print(f'CLAUSE 4 Q400: NEWLY MOVING {len(new) + len(ns) + len(miss)} ({len(new)} rows newly MOVING, {len(ns)} arms NEWLY NOT SOLVED, {len(miss)} base rows missing from the read)')
        for x in ns:
            print(f'  NEWLY NOT SOLVED {x:16s} base {ma[x]} -> read {mb.get(x, "NOT IN THE READ REPORT")}')
        for k in miss:
            print(f'  ROW MISSING      {k[0]:16s} {k[2]:22s} base {a[k][-1]} -> read (no row)')
        for k in sorted(new):
            print(f'  {k[0]:16s} {k[2]:22s} Q(T) base {a[k][10] if k in a else "-":>11s} read {b[k][10]:>11s} | {a[k][-1] if k in a else "-"} -> {b[k][-1]}')
    # finding BV3.7b: which launch calibration each leg ran on. auspac_baseline prints 'scalars from rebase_calibration.txt (model hash MATCHES)' or
    # '... STALE -- calibrated on a DIFFERENT consumption_joint.mod' on every call; the workspace reads do not recalibrate, so their legs run STALE
    # for an edited joint while the record's RDRL1 reports ran after recalibration. A differenced read is unaffected; a level read (K7) is not.
    print('\nCALIBRATION (finding BV3.7b; read beside K7: auspac_baseline\'s rebase line per leg, counts of MATCHES / STALE / other):')
    if base == 'record':
        cb = [('pilot', os.path.join(RD, 'RDRL1_ws_pilot.log')), ('walls', os.path.join(RD, 'RDRL1_pfg.log')), ('Q200', os.path.join(RD, 'RDRL1_lr_mini.log')), ('Q400', os.path.join(RD, 'RDRL1_q400_R0.log'))]
    else:
        cb = [(k, os.path.join(EV, f'BV3_B0_{s}')) for k, s in (('pilot', 'ws_pilot.log'), ('panel', 'panel.log'), ('walls', 'pfg.log'), ('Q200', 'lr_R0_matlab.log'), ('Q400', 'q400_R0_matlab.log'))]
    cr = [(k, f(s)) for k, s in (('pilot', 'ws_pilot.log'), ('panel', 'panel.log'), ('walls', 'pfg.log'), ('Q200', 'lr_R0_matlab.log'), ('Q400', 'q400_R0_matlab.log'))]
    for tag, lst in (('base', cb), ('read', cr)):
        for k, path in lst:
            if not os.path.exists(path):
                print(f'  {tag} {k:6s} log missing: {path}')
                continue
            ls = [l for l in open(path, encoding='utf-8', errors='replace') if 'auspac_baseline rebase: scalars from' in l]
            nm = sum('MATCHES' in l for l in ls); ns = sum('STALE' in l for l in ls)
            print(f'  {tag} {k:6s} MATCHES {nm} STALE {ns} other {len(ls) - nm - ns}' + ('' if ls else ' (no rebase line in this log)') + f'  [{os.path.basename(path)}]')
    # K6 and K7 (from the Q200 report)
    if os.path.exists(f('lr_R0_report.txt')) and os.path.exists(B['lr']):
        a, b = lrrows(B['lr']), lrrows(f('lr_R0_report.txt'))
        print('\nK6 (Q200, R0, demand arms):')
        for arm in ('eps_g', 'eps_c'):
            for obj, applies in (('AU_PQ_NM', 'price'), ('AU_N', 'hours'), ('AU_HH_COR', 'consumption')):
                ka = (arm, 'R0', obj)
                if ka not in a or ka not in b:
                    print(f'  {arm} {obj}: row missing (base {ka in a}, read {ka in b})')
                    continue
                va, vb = fval(a[ka][10]), fval(b[ka][10])
                if obj == 'AU_PQ_NM':
                    rd = f'same sign {va * vb > 0}, |read| <= 2 |base| {abs(vb) <= 2 * abs(va)}'
                else:
                    rd = f'verdict {b[ka][-1]}, |Q200| <= 0.010 {abs(vb) <= 0.010}'
                print(f'  {arm:6s} {obj:10s} base {va:+.6f} read {vb:+.6f} | {rd}  [leg applies to the {applies} read and any joint read]')
        la, lb = lrbase(B['lr']), lrbase(f('lr_R0_report.txt'))
        print('K7 (LRBASE, R0, value at T):')
        for obj in ('AU_U_GAP', 'AU_Y_GAP', 'AU_YHAT_NM_DEM'):
            vb = lb.get(obj, float('nan'))
            print(f'  {obj:16s} base {la.get(obj, float("nan")):+.6f} read {vb:+.6f} | |read| < 0.010 {abs(vb) < 0.010}')
    # K1 and clause 5
    if os.path.exists(f('paths.txt')):
        bf, bk, bn = U.parse_spec(B['paths']); bb = U.read_blocks(bf, bn); rb = U.read_blocks(f('paths.txt'), 1)
        print('\nK1 (R378, relative to the base) and CLAUSE 5:')
        U.k1(bb[bk - 1], rb[0], False, out=lambda s: print('  ' + s))
        U.clause5(rb[0], out=lambda s: print('  ' + s))
    else:
        print('\nK1 / CLAUSE 5: MISSING paths file')
    print(f'BV3 DIGEST ({label}): DONE')


def main(argv):
    if not argv:
        sys.exit(__doc__)
    if argv[0] == 'n1' and len(argv) >= 4:
        n1(argv[1], argv[2], argv[3:])
    elif argv[0] == 'read' and len(argv) >= 2:
        base = argv[argv.index('--base') + 1] if '--base' in argv else 'record'
        hosts = argv[argv.index('--hosts') + 1].split(',') if '--hosts' in argv else []
        if base not in ('record', 'bv2'):
            sys.exit('bv3_digest: --base must be record or bv2')
        read(argv[1], base, hosts)
    else:
        sys.exit(__doc__)


if __name__ == '__main__':
    main(sys.argv[1:])
