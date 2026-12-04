#!/usr/bin/env python3
"""bv_static.py -- row BV, run R1 'BV_static' (BV_SPEC sections 6 and 9). No MATLAB, nothing in the live tree is written.
Usage:  python3 bv_static.py [--out DIR]      (DIR defaults to evidence/; it receives BV_record_literals.json)

Legs, each with its own PASS/FAIL line:
  S1  every apply script's anchors occur exactly once in the live tree and its writers reproduce the record's text (--check + selftest);
  S2  every satellite assignment bv_pv.m overrides occurs exactly once in CODE in archive/aux/aux_consumption.mod (comments stripped of // and
      %; line 52's 'a1_i=0.93' sits in a comment), and the scales of the override map (beta_u_belief x100, okun_coeff = okun_map/100, w_qn_nm =
      bc_w_qn_nm + bc_w_qn_ag) hold on the reference values;
  S3  THE GENERATOR NULL: the patched make_belief_core.py with no estimate file regenerates the five .inc files byte-identically (bv_gen_scratch.py);
  S4  THE PATCH-WRITER NULL: patches/bv_null_patch.py on a copy of the live joint gives a byte-identical file (cmp);
  S5  the closed forms the patches and apply_review_rows.m run reproduce the record (ROW UIP 0.193823687246; MC9 / MC2 FRB loadings to 5e-13);
  S6  THE LITERAL-SITE OWNERSHIP SWEEP: every twelve-decimal number of the joint's four PV lines, grepped in auspac/blocks/*.m, *.mod and
      auspac/model/*.m; each hit line must lie inside an anchor an apply script owns, or be on the stated false-hit / landing-tail list;
  S7  writes <out>/BV_record_literals.json: the record's four literals term by term (key -> value), the root, the US parameters, the sha1 of
      auspac/belief_partner.m and of the five .inc files (the insulation reference bv_ws.sh compares against).
Token: 'BV STATIC: DONE' after the verdict line 'BV STATIC: PASS'; after 'BV STATIC: FAIL (<legs>)' it prints 'BV STATIC: STOP' instead.
Scratch: $BV_SCRATCH, default build/BV/tmp/bv_scratch/ (bv_lib.SCRATCH)."""
import argparse, filecmp, glob, hashlib, importlib.util, json, os, re, shutil, subprocess, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'lib'))
import bv_lib as L

APPLY = ['apply_bv_generator', 'apply_bv_blocks', 'apply_bv_review_rows']
SAT_MAP = [  # (dd name, satellite name, scale): satellite value = scale * dd value (BV_SPEC section 4, the override map)
    ('bc_lambda_q', 'lambda_q', 1), ('bc_sigma_q', 'sigma_q', 1), ('bc_delta', 'delta', 1), ('bc_a1_i', 'a1_i', 1), ('bc_a2_i', 'a2_i', 1),
    ('bc_alpha_i_belief', 'alpha_i', 1), ('bc_beta_u_belief', 'beta_u_belief', 100), ('bc_lambda_q_us_belief', 'lambda_q_us', 1),
    ('bc_lambda_pi_belief', 'lambda_pi', 1), ('bc_kappa_pi_belief', 'kappa_pi', 1), ('bc_beta_pc_m_belief', 'beta_pc_m', 1),
    ('bc_gamma_oil_belief', 'gamma_oil', 1), ('bc_rho_u_gap', 'rho_u_gap', 1), ('bc_okun_coeff', 'okun_coeff', 1),
    ('bc_rho_qm_belief', 'rho_qm', 1), ('bc_psi_qm_wd_belief', 'psi_qm_wd', 1), ('bc_psi_qm', 'psi_qm', 1), ('bc_rho_nmk', 'rho_nmk', 1),
    ('bc_beta_nmk_xed', 'beta_nmk_xed', 1), ('bc_beta_nmk_c', 'beta_nmk_c', 1), ('bc_rho_dw', 'rho_dw', 1), ('W_QN_NM_SUM', 'w_qn_nm', 1),
    ('bc_rho_g_belief', 'rho_g_belief', 1), ('bc_phi_g_belief', 'phi_g_belief', 1), ('bc_rho_s_belief', 'rho_s_belief', 1),
    ('bc_b_pm_s_belief', 'b_pm_s_belief', 1), ('bc_rho_pm', 'rho_pm', 1), ('bc_rho_pcom', 'rho_pcom', 1)]
FALSE_HITS = {  # (file, line): why the hit is not a literal of these lines
    ('auspac/blocks/consumption.m', 818): 'a comment: 1.000000000000000 is a sum, not a literal',
    ('auspac/blocks/financial.mod', 428): 'a comment quoting the record s_gap loading (LANDING TAIL: stale after adoption, listed)',
    ('auspac/blocks/financial.m', 195): 'a comment quoting the record AU_I_GAP(-1) loading (LANDING TAIL: stale after adoption, listed)'}
FALSE_NUMS = {'1.000000000000': 'the +1 anchor restriction', '0.080000000000': 'the UIP rule weight 1 - 0.92'}


def sat_code_count(txt, name):
    n, lines = 0, []
    for i, ln in enumerate(txt.split('\n'), 1):
        cut = [k for k in (ln.find('//'), ln.find('%')) if k >= 0]
        code = ln[:min(cut)] if cut else ln
        c = len(re.findall(r'(?<![A-Za-z0-9_])%s\s*=\s*[-+]?[0-9.]+(?:[eE][-+]?[0-9]+)?\s*;' % re.escape(name), code))
        if c:
            n += c
            lines.append(i)
    return n, lines


def sat_value(txt, name):
    for ln in txt.split('\n'):
        cut = [k for k in (ln.find('//'), ln.find('%')) if k >= 0]
        code = ln[:min(cut)] if cut else ln
        m = re.search(r'(?<![A-Za-z0-9_])%s\s*=\s*([-+]?[0-9.]+(?:[eE][-+]?[0-9]+)?)\s*;' % re.escape(name), code)
        if m:
            return float(m.group(1))
    return None


def load_apply(name):
    spec = importlib.util.spec_from_file_location(name, os.path.join(L.B, 'apply', name + '.py'))
    m = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(m)
    return m


def sha1(p):
    return hashlib.sha1(open(p, 'rb').read()).hexdigest()


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--out', default=L.EV)
    a = ap.parse_args()
    os.makedirs(a.out, exist_ok=True)
    fails = []
    # S1
    for n in APPLY:
        r = subprocess.run([sys.executable, os.path.join(L.B, 'apply', n + '.py'), '--check'], capture_output=True, text=True)
        print(r.stdout.rstrip())
        if 'CHECK %s: PASS' % n not in r.stdout:
            fails.append('S1 ' + n)
    print('S1 apply anchors and selftests: %s' % ('PASS' if not any(f.startswith('S1') for f in fails) else 'FAIL'))
    # S2
    sat = L.rd(os.path.join(L.REPO, 'archive', 'aux', 'aux_consumption.mod'))
    V = L.read_vals(os.path.join(L.REPO, L.VALS_REL))
    V['W_QN_NM_SUM'] = V['bc_w_qn_nm'] + V['bc_w_qn_ag']
    s2 = []
    for dd, sn, sc in SAT_MAP:
        c, lines = sat_code_count(sat, sn)
        sv = sat_value(sat, sn)
        ok = c == 1 and sv is not None and abs(sv - sc * V[dd]) <= 1e-12 * max(1.0, abs(sv))
        if not ok:
            s2.append(sn)
        print('  S2 %-15s code assignments %d (line %s), satellite %r, %g x %s = %r  %s' % (sn, c, lines, sv, sc, dd, sc * V[dd], 'ok' if ok else 'FAIL'))
    om = sat_value(sat, 'okun_coeff') * (sat_value(sat, 'w_okun_m') + sat_value(sat, 'w_okun_nm') + sat_value(sat, 'w_okun_nmk')) * 100
    if abs(om - V['bc_okun_map']) > 1e-12:
        s2.append('okun_map')
    print('  S2 okun_map: satellite okun_coeff x (w_okun sum) x 100 = %r against bc_okun_map %r' % (om, V['bc_okun_map']))
    for n in ['alpha_pc', 'lambda_pi_us', 'kappa_pi_us']:
        c, lines = sat_code_count(sat, n)
        print('  S2 %-15s (read, never overridden) code assignments %d, value %r' % (n, c, sat_value(sat, n)))
        if c != 1:
            s2.append(n)
    if s2:
        fails.append('S2 ' + ','.join(s2))
    print('S2 satellite override map: %s' % ('PASS' if not s2 else 'FAIL ' + ','.join(s2)))
    # S3
    sc = os.environ.get('BV_SCRATCH') or L.SCRATCH
    r = subprocess.run([sys.executable, os.path.join(L.B, 'tools', 'bv_gen_scratch.py'), 'null', '--out', os.path.join(sc, 'gen_null_out')],
                       capture_output=True, text=True)
    g = [ln for ln in r.stdout.splitlines() if ln.startswith('GENERATOR NULL:')]
    print(g[0] if g else r.stdout[-400:] + r.stderr[-800:])
    if not g or 'PASS' not in g[0]:
        fails.append('S3')
    print('S3 generator null: %s' % ('PASS' if g and 'PASS' in g[0] else 'FAIL'))
    # S4
    tmp = os.path.join(os.environ.get('BV_SCRATCH') or L.SCRATCH, 'null_joint')   # the programme's build/BV/tmp/, never the system temp
    if os.path.isdir(tmp):
        shutil.rmtree(tmp)
    os.makedirs(tmp)
    jl = os.path.join(L.REPO, L.JOINT_REL)
    jc = os.path.join(tmp, 'consumption_joint.mod')
    shutil.copy2(jl, jc)
    r = subprocess.run([sys.executable, os.path.join(L.B, 'patches', 'bv_null_patch.py'), jc], capture_output=True, text=True)
    print(r.stdout.rstrip() or r.stderr[-800:])
    s4 = 'BV NULL PATCH: DONE' in r.stdout and filecmp.cmp(jl, jc, shallow=False)
    if not s4:
        fails.append('S4')
    print('S4 patch-writer null (cmp against the live joint): %s' % ('PASS' if s4 else 'FAIL'))
    shutil.rmtree(tmp)
    # S5
    t = L.rd(jl)
    rec, parsed = L.record_literals(t)
    root, rs = L.joint_root(t)
    _, r0, c0 = L.uip_x_line(t)
    fc = L.frb_closed(t, root)
    d5 = [abs(L.uip_const(root) - float(c0)), abs(fc['AU_BS_YHAT_US'] - rec['pv_frb']['AU_BS_YHAT_US']),
          abs(fc['AU_PI_US_GAP'] - rec['pv_frb']['AU_PI_US_GAP']), abs(-0.08 * 1.5 * (1 / (1 - 0.92 * 0.6529) - 1) - rec['pv_i_uip']['AU_PI_US_GAP'])]
    s5 = max(d5) < 5e-13 and r0 == rs
    if not s5:
        fails.append('S5')
    print('S5 closed forms on the record root %s: ROW UIP %.2e, MC9 %.2e, MC2 (FRB) %.2e, MC2 (UIP) %.2e -> %s' % (rs, d5[0], d5[1], d5[2], d5[3], 'PASS' if s5 else 'FAIL'))
    # S6
    nums = set()
    for n in L.LIT_NAMES:
        nums |= set(re.findall(r'\d+\.\d{12}(?!\d)', L.joint_line(t, n)[1]))
    spans = {}
    for n in APPLY:
        for rel, old in load_apply(n).anchors():
            if not rel.startswith(os.path.join('auspac', 'blocks')) and not rel.startswith(os.path.join('auspac', 'model')):
                continue
            txt = L.rd(os.path.join(L.REPO, rel))
            i = txt.find(old)
            s = txt[:i].count('\n') + 1
            spans.setdefault(rel, []).append((s, s + old.rstrip('\n').count('\n'), n))
    files = sorted(glob.glob(os.path.join(L.REPO, 'auspac', 'blocks', '*.m')) + glob.glob(os.path.join(L.REPO, 'auspac', 'blocks', '*.mod'))
                   + glob.glob(os.path.join(L.REPO, 'auspac', 'model', '*.m')))
    nhit, unowned = 0, []
    for f in files:
        rel = os.path.relpath(f, L.REPO)
        for i, ln in enumerate(L.rd(f).split('\n'), 1):
            h = sorted(x for x in nums if x in ln)
            if not h:
                continue
            nhit += 1
            own = [o for (s, e, o) in spans.get(rel, []) if s <= i <= e]
            if own:
                why = 'owned by ' + own[0]
            elif (rel, i) in FALSE_HITS:
                why = 'false hit: ' + FALSE_HITS[(rel, i)]
            elif all(x in FALSE_NUMS for x in h):
                why = 'false hit: ' + '; '.join(FALSE_NUMS[x] for x in h)
            else:
                why = 'UNOWNED'
                unowned.append('%s:%d' % (rel, i))
            print('  S6 %s:%d (%d number(s)) %s' % (rel, i, len(h), why))
    if unowned:
        fails.append('S6')
    print('S6 literal-site ownership: %d numbers, %d hit lines, %d unowned -> %s%s' % (len(nums), nhit, len(unowned), 'PASS' if not unowned else 'FAIL: ',
                                                                                     ', '.join(unowned)))
    print('   NOT SWEPT, stale after adoption (landing tail, BV_SPEC section 10): auspac/probes/m1_prestage_probe.m, auspac/probes/rkb_channel_probe.m')
    # S7
    out = {'joint_sha1': sha1(jl), 'root': root, 'root_s': rs, 'uip_const': float(c0), 'us': L.us_params(t), **rec,
           'belief_partner_sha1': sha1(os.path.join(L.REPO, 'auspac', 'belief_partner.m')),
           'inc_sha1': {f: sha1(os.path.join(L.REPO, 'auspac', 'blocks', f)) for f in
                        ['belief_core_decl.inc', 'belief_core_vals.inc', 'belief_core_eqns.inc', 'belief_state_decl.inc', 'belief_state_eqns.inc']}}
    p = os.path.join(a.out, 'BV_record_literals.json')
    L.wr(p, json.dumps(out, indent=1) + '\n')
    print('S7 wrote %s (%s)' % (p, ', '.join('%s %d terms' % (k, len(rec[k])) for k in rec)))
    print('BV STATIC: %s' % ('PASS' if not fails else 'FAIL (%s)' % '; '.join(fails)))
    print('BV STATIC: DONE' if not fails else 'BV STATIC: STOP -- a leg failed; no DONE token after a failed control')
    return 0 if not fails else 1


if __name__ == '__main__':
    sys.exit(main())
