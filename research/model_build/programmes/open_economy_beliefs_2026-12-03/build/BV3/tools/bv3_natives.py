#!/usr/bin/env python3
"""bv3_natives.py -- PROBE BV3-P1 and the candidate rule (row BV3, specs/BV3_SPEC.md sections 1, 2, 4, 7 K3 and 10). No MATLAB; writes only --out.

P1 (always). For the nine error-correction hosts of the base tree:
  * the native and its s.e. from the block report's 'ANCHOR TEST <param>' line ONLY (exports: the report's 'ex 2020Q1-2021Q4 : ec ...' line, its
    shipped fit); the ANCHOR value on that line is the PORTED value the estimate was once tested against, never the compiled one, and is not read;
  * the compiled value from the base tree's joint (`<root>/auspac/model/consumption_joint.mod`, the parameter's one assignment line) and, when the
    root is the repository, from `python3 auspac/aux/model_facts.py --value` as well (the two must agree to 1e-12);
  * SELF-CHECK (a STOP): every '<param> = <value>' line the report prints for the host's speed and lags equals the compiled value to 1e-9;
  * t vs 0 = native / s.e.; t vs compiled = (native - compiled) / s.e.;
  * K3: the roots of the host's own homogeneous polynomial at the compiled (speed, every lag); SELF-CHECK (a STOP): the employment host's
    roots equal the `employment` row of auspac/aux/host_roots_pin.txt (0.660253 c x2, 0.214728 c x2) to 1e-6;
  * the hours host's ex-2020-21 native set from a pilot log's 'employment R379:' line, when --pilot-log is given (the record: RDRL1_ws_pilot.log).
  The table is disclosure 30's refresh.

THE CANDIDATE RULE (--p2 DIR): reads DIR/BV3_P2<tag>_<host>.txt for the six PAC hosts (each must carry 'BV3 PROFILE (<host>): DONE'), applies
section 2's rule table MECHANICALLY and writes --out (default DIR/BV3_candidates<tag>.txt), one line per run:
  CANDIDATE | <host> | <run> | OWED | NOT OWED | FOR THE PRINCIPAL | form <K|S> | <param>=<value> ... | <reason>
  'Significant' = LR(0.002) > 3.84 on the ADOPTION spec (the with-dummies form K profile; dwellings: dummies + constant + linear trend).
  A host whose FULL and DUMMIES 95 % sets (same spec) do not overlap is FOR THE PRINCIPAL. K3 at each candidate is printed beside it.
  The workspace edit scripts read their value from this file and refuse a run that is not OWED. Token: 'BV3 CANDIDATES: DONE'.

USAGE
  python3 bv3_natives.py [--root <tree root>] [--pilot-log <pilot log>]                     # P1 only
  python3 bv3_natives.py [--root ...] [--pilot-log ...] --p2 <evidence dir> [--tag _bv2] [--out <file>]
Token: 'BV3 NATIVES: DONE' (P1), and 'BV3 NATIVES: STOP <why>' on a failed self-check.
"""
import cmath, math, os, re, subprocess, sys
import numpy as np

REPO = '/Users/davidstephan/Documents/AUSPAC'
PIN = os.path.join(REPO, 'auspac', 'aux', 'host_roots_pin.txt')
HOSTS = [  # key, label, report stem, speed, lags in order, companions printed from the report (native only)
    ('consumption', 'consumption AU_HH_COR', 'consumption', 'au_ecm_pac_consumption', ['au_hh_cor_pac_L1'], []),
    ('binv', 'business investment AU_IB_NM', 'business_inv', 'au_ecm_pac_binv', ['au_ib_nm_pac_L1', 'au_ib_nm_pac_L2'], ['au_binv_df']),
    ('dwelling', 'dwellings AU_IH', 'dwelling', 'au_ecm_pac_ih', ['au_ih_pac_L1'], ['au_ih_dy']),
    ('mining', 'mining AU_IB_M', 'mining', 'au_ecm_pac_mining', ['au_ib_m_pac_L1'], ['au_ib_m_pcom_sr']),
    ('hours', 'market hours AU_L_MKT', 'employment', 'au_ecm_pac_l', ['au_l_pac_L1', 'au_l_pac_L2', 'au_l_pac_L3'], ['au_l_dy']),
    ('price', 'value-added price AU_PQ_NM', 'prices', 'au_ecm_pac_pq', ['au_pq_pac_L1'], ['au_pq_ulc_sr']),
    ('exports', 'non-resource exports AU_X_NR', 'exports', 'au_ecm_pac_x', ['au_x_pac_L1'], []),
    ('imports', 'imports AU_M', 'imports', 'au_ecm_pac_m', ['au_m_pac_L1'], []),
    ('govt', 'public consumption AU_G', 'fiscal', 'au_ecm_pac_g', ['au_g_pac_L1'], []),
]
CARRIED = {'consumption': 0.12, 'binv': 0.07, 'price': 0.05, 'dwelling': 0.15, 'hours': 0.30, 'mining': 0.03}   # only to NAME the rule; the rule reads LRc from P2
STEP = 0.01   # one grid step
CRIT = 3.84


def stop(msg):
    print(f'BV3 NATIVES: STOP {msg}')
    sys.exit(2)


def joint_values(root):
    t = open(os.path.join(root, 'auspac', 'model', 'consumption_joint.mod'), encoding='utf-8', errors='replace').read()
    out = {}
    for m in re.finditer(r'(?m)^\s*([A-Za-z]\w*)\s*=\s*([-+]?[0-9.]+(?:[eE][-+]?\d+)?)\s*;', t):
        out.setdefault(m.group(1), []).append(float(m.group(2)))
    return out


def compiled(name, jv, use_mf):
    v = jv.get(name)
    if not v or len(v) != 1:
        stop(f'{name} has {0 if not v else len(v)} assignment line(s) in the joint (expected 1)')
    if use_mf:
        r = subprocess.run([sys.executable, os.path.join(REPO, 'auspac', 'aux', 'model_facts.py'), '--value', name], capture_output=True, text=True, cwd=REPO)
        if r.returncode != 0:
            stop(f'model_facts.py --value {name} failed (exit {r.returncode}: {r.stdout.strip()[:120]} {r.stderr.strip()[:120]})')
        mf = float(r.stdout.strip().split()[-1])
        if abs(mf - v[0]) > 1e-12:
            stop(f'{name}: the joint says {v[0]!r}, model_facts.py says {mf!r}')
    return v[0]


def roots(ec, a):
    m = len(a)
    c = [1 - ec + a[0]] + [a[k] - a[k - 1] for k in range(1, m)] + [-a[m - 1]]
    C = np.zeros((m + 1, m + 1)); C[0, :] = c; C[1:, :-1] = np.eye(m)
    return sorted(np.linalg.eigvals(C), key=lambda z: -abs(z))


def rdesc(rs):
    return ', '.join(f'{abs(z):.6f}' + (f'c(period {2 * math.pi / abs(cmath.phase(z)):.1f}q)' if abs(z.imag) > 1e-9 else ('r' if z.real >= 0 else 'r-')) for z in rs)


def k3(rs):
    cx = [abs(z) for z in rs if abs(z.imag) > 1e-9]
    return (not cx) or max(cx) <= 0.70


def anchor(rep, p):
    m = re.search(r'ANCHOR TEST ' + re.escape(p) + r'\s+native\s+([-+0-9.]+)\s+s\.e\.\s+([0-9.]+)', rep)
    return (float(m.group(1)), float(m.group(2))) if m else None


def eq_line(rep, p):
    m = re.findall(r'(?m)^\s+' + re.escape(p) + r'\s+=\s+([-+]?[0-9.]+)', rep)
    return [float(x) for x in m]


def p1(root, pilot_log):
    use_mf = os.path.realpath(root) == os.path.realpath(REPO)
    jv = joint_values(root)
    blk = os.path.join(root, 'auspac', 'blocks')
    print(f'BV3 NATIVES (P1) | root {root} | compiled values from {"the joint AND model_facts.py" if use_mf else "the joint of this tree (model_facts.py reads the live tree only)"}')
    print(f'{"host":30s} {"param":24s} {"compiled":>10s} {"native":>10s} {"s.e.":>9s} {"t vs 0":>7s} {"t vs comp":>9s}  source')
    natives, shipped_roots = {}, {}
    for key, lab, stem, sp, lags, comp in HOSTS:
        f = os.path.join(blk, f'{stem}_block_report.txt')
        rep = open(f, encoding='utf-8', errors='replace').read()
        for p in [sp] + lags:   # SELF-CHECK: the report's '=' lines against the compiled value
            for v in eq_line(rep, p):
                c = compiled(p, jv, use_mf)
                if abs(v - c) > 1e-9:
                    stop(f'{stem}_block_report.txt prints {p} = {v!r}, compiled {c!r}')
        natives[key] = {}
        for p in [sp] + lags[:1] + comp:
            c = compiled(p, jv, use_mf)
            a = anchor(rep, p); src = f'{stem}_block_report.txt ANCHOR TEST'
            if a is None and key == 'exports':
                m = re.search(r'ex 2020Q1-2021Q4\s*:\s*ec ([-+0-9.]+) \(s\.e\. ([0-9.]+)', rep) if p == sp else None
                if m:
                    a = (float(m.group(1)), float(m.group(2))); src = 'exports_block_report.txt ex 2020Q1-2021Q4 line (SHIPPED fit)'
            if a is None:
                na = 'NOT ESTIMABLE HERE' if 'NOT ESTIMABLE HERE' in rep and p in rep else 'no native printed'
                print(f'{lab:30s} {p:24s} {c:+10.4f} {"":>10s} {"":>9s} {"":>7s} {"":>9s}  {na}')
                continue
            nat, se = a; tz = nat / se if se > 0 else float('nan'); tc = (nat - c) / se if se > 0 else float('nan')
            natives[key][p] = (nat, se, tz, tc)
            print(f'{lab:30s} {p:24s} {c:+10.4f} {nat:+10.6f} {se:9.6f} {tz:+7.2f} {tc:+9.2f}  {src}')
        e = compiled(sp, jv, use_mf); a_ = [compiled(x, jv, use_mf) for x in lags]
        shipped_roots[key] = roots(e, a_)
    if pilot_log:
        t = open(pilot_log, encoding='utf-8', errors='replace').read()
        m = re.findall(r'ex-2020-21 native EC ([-+0-9.]+) \(t ([-+0-9.]+)\), L1 ([-+0-9.]+) \(t ([-+0-9.]+)\), dy ([-+0-9.]+) \(t ([-+0-9.]+)\)', t)
        if m:
            x = [float(v) for v in m[-1]]
            print(f'{"market hours, ex 2020-21":30s} set from {os.path.basename(pilot_log)} (last employment R379 line): EC {x[0]:+.4f} (t {x[1]:.2f}), L1 {x[2]:+.4f} (t {x[3]:.2f}), dy {x[4]:+.4f} (t {x[5]:.2f})'
                  f' -> set rule (every |t| >= 1.96, EC > 0): {"PASSES" if min(abs(x[1]), abs(x[3]), abs(x[5])) >= 1.96 and x[0] > 0 else "FAILS"}')
        else:
            print(f'hours ex-2020-21: no employment R379 line in {pilot_log}')
    print('\nK3 host roots at the compiled (speed, every lag):')
    for key, lab, *_ in HOSTS:
        print(f'  {lab:30s} {rdesc(shipped_roots[key])}  K3 {"PASS" if k3(shipped_roots[key]) else "FAIL"}')
    pin = {}
    for l in open(PIN, encoding='utf-8'):
        m = re.match(r'^(\S[^|]*?)\s*\|\s*(.*)$', l.strip())
        if m and not l.startswith('#'):
            pin[m.group(1)] = [float(x.split(':')[0]) for x in m.group(2).split()]
    emp = [abs(z) for z in shipped_roots['hours']]
    if 'employment' not in pin or len(pin['employment']) != 4 or max(abs(a - b) for a, b in zip(emp, pin['employment'])) > 1e-6:
        stop(f'K3 self-check: the employment roots {emp} do not reproduce host_roots_pin.txt {pin.get("employment")}')
    print(f'K3 SELF-CHECK: the employment roots reproduce host_roots_pin.txt ({", ".join(f"{x:.6f}" for x in pin["employment"])}) -- PASS')
    print('\nclause 1 at the block NLS (|t vs 0| >= 1.96 on the speed):')
    for key, lab, stem, sp, *_ in HOSTS:
        n = natives[key].get(sp)
        print(f'  {lab:30s} ' + ('no native in the block' if n is None else f'{n[0]:+.4f} t {n[2]:+.2f} -> {"significant" if abs(n[2]) >= 1.96 else "not significant"}; t vs compiled {n[3]:+.2f}'))
    print('BV3 NATIVES: DONE')
    return jv, natives, use_mf


def read_p2(path, host):
    if not os.path.exists(path):
        stop(f'no P2 output {path}')
    t = open(path, encoding='utf-8', errors='replace').read()
    if f'BV3 PROFILE ({host}): DONE' not in t:
        stop(f'{path} has no DONE token (a STOP or a crash): {[l for l in t.splitlines() if l.startswith("BV3 PROFILE (")][-1:]}')
    K, S, TR, MC = {}, {}, {}, {}
    for l in t.splitlines():
        f = [x.strip() for x in l.split('|')]
        if f[0] == 'BV3K':
            d = {'opt': float(f[4].split()[1]), 'lo': float(f[5].split()[1]), 'hi': float(f[5].split()[2]), 'LR0': float(f[6].split()[1]),
                 'LRc': float(f[7].split()[1]), 'carried': float(f[8].split()[1]), 'teq': float(f[9].split()[1]), 'edge': int(f[10].split()[1])}
            K[(f[2], f[3])] = d
        elif f[0] == 'BV3S' and len(f) >= 6:
            S[(f[2], f[3])] = (float(f[4]), float(f[5].split()[1]))
        elif f[0] == 'BV3TR':
            TR[(f[2], f[3])] = float(f[4].split()[2])
        elif f[0] == 'BV3MC' and len(f) >= 7:   # rows MC14/MC15 (fix round 2026-12-03): speed -> (apply_review_rows assert holds, its text)
            MC[round(float(f[2]), 3)] = (f[6] == 'OK', f[5])
    return K, S, TR, MC


def rule(evdir, tag, outf, jv, natives, use_mf):
    L = []
    def emit(host, run, status, form, kv, reason, k3txt=''):
        L.append(f'CANDIDATE | {host} | {run} | {status} | form {form} | ' + (' '.join(f'{k}={v:.10g}' for k, v in kv) or '-') + f' | {reason}' + (f' | {k3txt}' if k3txt else ''))
    def k3at(host, sp_val, lag_over=None):
        h = next(x for x in HOSTS if x[0] == host)
        a = [compiled(x, jv, use_mf) for x in h[4]]
        if lag_over is not None:
            a[0] = lag_over
        rs = roots(sp_val, a)
        return f'K3 at the candidate: {rdesc(rs)} -> {"PASS" if k3(rs) else "FAIL"}'
    adopt = {'consumption': 'none', 'binv': 'none', 'price': 'none', 'dwelling': 'const+trend', 'hours': 'none', 'mining': 'none'}
    P = {}
    for h in adopt:
        P[h] = read_p2(os.path.join(evdir, f'BV3_P2{tag}_{h}.txt'), h)
    # rows MC14/MC15 (finding BV3.3): apply_review_rows.m:993 asserts 0.4*c0 < c1 < c0 on the derived constant (MC15 :1005, the share in (0.001, 0.005));
    # a candidate speed at which it fails would abort its pilot inside build_joint, so it goes to the principal instead of a workspace read
    for h in ('consumption', 'binv', 'dwelling', 'mining'):
        mc = P[h][3]
        if not mc:
            stop(f'{h}: no BV3MC line in its P2 output (a P2 file written before the MC14/MC15 fix round)')
        bad = sorted(s for s, (ok, _) in mc.items() if not ok)
        rc = mc.get(round(CARRIED[h], 3))
        print(f'P2 {h:12s} MC14/MC15 assert: {len(mc) - len(bad)} of {len(mc)} grid speeds hold it; at the carried {CARRIED[h]:g}: {rc[1] + (" OK" if rc[0] else " FAIL") if rc else "not on the grid"}'
              + (f'; FAILS at {", ".join(f"{s:.3f}" for s in bad)}' if bad else ''))

    def mc_gate(h, v):
        r = P[h][3].get(round(v, 3))
        if r is None:
            stop(f'{h}: the candidate speed {v:.3f} has no BV3MC line in its P2 output')
        return r

    def owed(host, run, kv, reason, k3txt):
        v = kv[0][1]
        if host in ('consumption', 'binv', 'dwelling'):
            ok, txt = mc_gate(host, v)
            if not ok:
                emit(host, run, 'FOR THE PRINCIPAL', 'K', kv, f'{reason}; BUT the ROW MC14 assert (apply_review_rows.m:993) fails at {v:.3f} ({txt}): '
                     'its pilot would abort inside build_joint, so no read is spent (finding BV3.3)', k3txt)
                return
            reason = f'{reason}; ROW MC14 assert at {v:.3f}: {txt} OK'
        emit(host, run, 'OWED', 'K', kv, reason, k3txt)
    for h, sp in adopt.items():
        K = P[h][0]; dk, fk = K.get(('DUMMIES', sp)), K.get(('FULL', sp))
        if dk is None or fk is None:
            stop(f'{h}: the {sp} profile is missing for FULL or DUMMIES')
        print(f'P2 {h:12s} adoption spec {sp:12s} DUMMIES opt {dk["opt"]:.3f} set {dk["lo"]:.3f}..{dk["hi"]:.3f}{" (grid edge)" if dk["edge"] else ""} LR(0.002) {dk["LR0"]:.2f} '
              f'LR(carried {dk["carried"]:.4g}) {dk["LRc"]:.2f} t-equiv {dk["teq"]:+.2f} | FULL opt {fk["opt"]:.3f} set {fk["lo"]:.3f}..{fk["hi"]:.3f}')
    def overlap(h, sp):
        K = P[h][0]; a, b = K[('DUMMIES', sp)], K[('FULL', sp)]
        return not (a['hi'] < b['lo'] or b['hi'] < a['lo'])
    sig = lambda d: d['LR0'] > CRIT
    # consumption: significant AND LR(0.12) > 3.84
    d = P['consumption'][0][('DUMMIES', 'none')]
    if not overlap('consumption', 'none'):
        emit('consumption', 'W3', 'FOR THE PRINCIPAL', 'K', [], 'the FULL and DUMMIES 95 % sets do not overlap')
    elif sig(d) and d['LRc'] > CRIT:
        owed('consumption', 'W3', [('au_ecm_pac_consumption', d['opt'])], f'significant (LR0 {d["LR0"]:.2f}) and 0.12 rejected (LR {d["LRc"]:.2f})', k3at('consumption', d['opt']))
    else:
        emit('consumption', 'W3', 'NOT OWED', 'K', [], f'LR0 {d["LR0"]:.2f}, LR(0.12) {d["LRc"]:.2f}: the condition (both > 3.84) fails')
    st = P['consumption'][0].get(('DUMMIES', 'step2008Q4'))
    if st:
        print(f'P2 consumption sensitivity (2008Q4 target step, disclosed, not the statistic): opt {st["opt"]:.3f} set {st["lo"]:.3f}..{st["hi"]:.3f} LR(0.12) {st["LRc"]:.2f}')
    # business investment: significant AND |opt - 0.07| >= one grid step; LR(0.07) reported
    d = P['binv'][0][('DUMMIES', 'none')]
    if not overlap('binv', 'none'):
        emit('binv', 'W1', 'FOR THE PRINCIPAL', 'K', [], 'the FULL and DUMMIES 95 % sets do not overlap')
    elif sig(d) and abs(d['opt'] - d['carried']) >= STEP - 1e-9:
        owed('binv', 'W1', [('au_ecm_pac_binv', d['opt'])], f'significant (LR0 {d["LR0"]:.2f}); optimum {d["opt"]:.3f} differs from 0.07 by >= 0.01; LR(0.07) {d["LRc"]:.2f}; R250 set re-derived {d["lo"]:.3f}..{d["hi"]:.3f}', k3at('binv', d['opt']))
    else:
        emit('binv', 'W1', 'NOT OWED', 'K', [], f'LR0 {d["LR0"]:.2f}, optimum {d["opt"]:.3f} (carried 0.07): the condition fails; R250 set re-derived {d["lo"]:.3f}..{d["hi"]:.3f}')
    # price: significant AND |opt - 0.05| >= one grid step; the block native stands in iff within one grid step of the optimum (K2)
    d = P['price'][0][('DUMMIES', 'none')]; nat = natives['price'].get('au_ecm_pac_pq')
    if not overlap('price', 'none'):
        emit('price', 'W2', 'FOR THE PRINCIPAL', 'K', [], 'the FULL and DUMMIES 95 % sets do not overlap')
    elif sig(d) and abs(d['opt'] - d['carried']) >= STEP - 1e-9:
        if nat and abs(nat[0] - d['opt']) <= STEP + 1e-9:
            v, why = nat[0], f'the block native {nat[0]:.6f} stands in (within 0.01 of the form K optimum {d["opt"]:.3f}; K2), labelled form K'
        else:
            v, why = d['opt'], f'the form K optimum {d["opt"]:.3f} (the block native {nat[0] if nat else float("nan"):.6f} is more than 0.01 away: not read)'
        emit('price', 'W2', 'OWED', 'K', [('au_ecm_pac_pq', v)], f'significant (LR0 {d["LR0"]:.2f}); LR(0.05) {d["LRc"]:.2f}; {why}', k3at('price', v))
    else:
        emit('price', 'W2', 'NOT OWED', 'K', [], f'LR0 {d["LR0"]:.2f}, optimum {d["opt"]:.3f} (carried 0.05): the condition fails')
    # dwellings: dummies + constant + linear trend: significant AND LR(0.15) > 3.84 AND |trend t| >= 1.96 (R466's test)
    d = P['dwelling'][0][('DUMMIES', 'const+trend')]; tt = P['dwelling'][2].get(('DUMMIES', 'const+trend'))
    if tt is None:
        stop('dwelling: no BV3TR line for DUMMIES const+trend')
    if not overlap('dwelling', 'const+trend'):
        emit('dwelling', 'W6', 'FOR THE PRINCIPAL', 'K', [], 'the FULL and DUMMIES 95 % sets do not overlap')
    elif sig(d) and d['LRc'] > CRIT and abs(tt) >= 1.96:
        owed('dwelling', 'W6', [('au_ecm_pac_ih', d['opt'])], f'significant, 0.15 rejected (LR {d["LRc"]:.2f}), trend t {tt:+.2f}', k3at('dwelling', d['opt']))
    else:
        emit('dwelling', 'W6', 'NOT OWED', 'K', [], f'LR0 {d["LR0"]:.2f}, LR(0.15) {d["LRc"]:.2f}, trend t {tt:+.2f}: the condition fails')
    if not (abs(d['opt'] - 0.15) <= STEP + 1e-9 and d['lo'] <= 0.15 <= d['hi']):
        print(f'C-D WARNING (a result, not a tool failure): the dwelling with-trend optimum {d["opt"]:.3f} / set {d["lo"]:.3f}..{d["hi"]:.3f} does not hold 0.15 as expected')
    # hours, form K: significant AND LR(0.30) > 3.84
    d = P['hours'][0][('DUMMIES', 'none')]
    if not overlap('hours', 'none'):
        emit('hours', 'W4K', 'FOR THE PRINCIPAL', 'K', [], 'the FULL and DUMMIES 95 % sets do not overlap')
    elif sig(d) and d['LRc'] > CRIT:
        emit('hours', 'W4K', 'OWED', 'K', [('au_ecm_pac_l', d['opt'])], f'significant (LR0 {d["LR0"]:.2f}) and 0.30 rejected (LR {d["LRc"]:.2f}); lags 0.40, -0.0048, 0.0201 held', k3at('hours', d['opt']))
    else:
        emit('hours', 'W4K', 'NOT OWED', 'K', [], f'LR0 {d["LR0"]:.2f}, LR(0.30) {d["LRc"]:.2f}: the condition fails')
    # hours, form S: the ex-2020-21 joint set (the adoption sample); every |t| >= 1.96 and the speed > 0
    S = P['hours'][1]
    xs = [S.get(('XCOVID', p)) for p in ('au_ecm_pac_l', 'au_l_pac_L1', 'au_l_dy')]
    fs = [S.get(('FULL', p)) for p in ('au_ecm_pac_l', 'au_l_pac_L1', 'au_l_dy')]
    if None in xs:
        stop('hours: the XCOVID set is missing from the P2 output')
    full_pass = None not in fs and fs[0][0] > 0 and min(abs(x[1]) for x in fs) >= 1.96
    if xs[0][0] > 0 and min(abs(x[1]) for x in xs) >= 1.96:
        if full_pass:
            emit('hours_set', 'W4', 'FOR THE PRINCIPAL', 'S', [], 'the FULL-sample set also passes, so employment.m adopts the FULL set by its own rule and the HOLD_DY edit is not read')
        else:
            emit('hours_set', 'W4', 'OWED', 'S', [('au_ecm_pac_l', xs[0][0]), ('au_l_pac_L1', xs[1][0]), ('au_l_dy', xs[2][0])],
                 'the ex-2020-21 set passes the set rule (reopens R379: the lag is replaced)', k3at('hours', xs[0][0], xs[1][0]))
    else:
        emit('hours_set', 'W4', 'NOT OWED', 'S', [], 'ex-2020-21 set: ' + ', '.join(f'{p} {v:+.4f} (t {t:+.2f})' for p, (v, t) in zip(('EC', 'L1', 'dy'), xs)) + ' -- the set rule fails')
    # mining: control only
    d = P['mining'][0][('DUMMIES', 'none')]
    if sig(d) and d['LRc'] > CRIT:
        emit('mining', '-', 'FOR THE PRINCIPAL', 'K', [], f'significant (LR0 {d["LR0"]:.2f}) and 0.03 rejected (LR {d["LRc"]:.2f}); row 1.5 test not carried here')
    else:
        emit('mining', '-', 'NOT OWED', 'K', [], f'control C-D: LR0 {d["LR0"]:.2f}, LR(0.03) {d["LRc"]:.2f}, set {d["lo"]:.3f}..{d["hi"]:.3f}')
    if not (d['lo'] <= 0.03 <= d['hi']):
        print(f'C-D WARNING: the carried mining speed 0.03 is outside the set {d["lo"]:.3f}..{d["hi"]:.3f}')
    owed = [l for l in L if '| OWED |' in l]
    L.append(f'BV3 CANDIDATES: {len(owed)} read(s) owed ({", ".join(l.split("|")[2].strip() for l in owed) or "none"}); W5 (joint) is owed iff two or more hosts survive alone')
    L.append('BV3 CANDIDATES: DONE')
    with open(outf, 'w', encoding='utf-8') as fh:
        fh.write('\n'.join(L) + '\n')
    print('\n'.join(L))
    print(f'written: {outf}')


def main(argv):
    def opt(name, default=None):
        return argv[argv.index(name) + 1] if name in argv else default
    root = opt('--root', REPO); plog = opt('--pilot-log'); evd = opt('--p2'); tag = opt('--tag', '')
    jv, natives, use_mf = p1(root, plog)
    if evd:
        rule(evd, tag, opt('--out', os.path.join(evd, f'BV3_candidates{tag}.txt')), jv, natives, use_mf)


if __name__ == '__main__':
    main(sys.argv[1:])
