#!/usr/bin/env python3
"""bv_param_diff.py -- row BV, runs R7 / R8 (BV_SPEC sections 7 and 10): the record joint against the workspace joint after a set's pilot.
Usage:  python3 bv_param_diff.py --set <A|B> [--ws ~/AUSPAC_devws] [--record <live joint>] [--ev <evidence>]

Prints every numeric parameter assignment that moved (h_pac_* summarised host by host, everything else name by name, so a pinned constant
BV_SPEC section 8 did not find surfaces here), and judges three kill clauses, each with its own token line:
  K-ZERO  the set of EXACTLY-ZERO minted loadings (h_pac_*) is unchanged (a restriction moved, or a channel went weightless: Check J's class);
  K-GN    (a) every *growth_neutrality_correction scalar (and any *_gn parameter) equals the record's to 1e-12, OR the change is TRACED to a host
          re-estimate and REPORTED (BV_SPEC section 7). Dynare's correction is cc/gamma with cc from hVectors.m's lrcp = 1 - sum(AR) - d, d built
          from the host's own ECM/AR polynomial and beta only (pac-tools/hVectors.m:70; +pac/+update/parameters.m:256-317) -- never from the
          auxiliary companion. So a moved scalar is TRACED when a parameter on its host's own equation line moved too (listed); a moved scalar
          whose host equation moved nothing is UNTRACED and FAILS; (b) for every GAP component of the record (its constant satisfies the identity there and it
          loads AU_PIBAR / AU_PI_M) h_constant + bc_pi_ss_au*(h_AU_PIBAR + h_AU_PI_M) = 0 to 1e-12 in the workspace; (c) the trending
          components' constants and the mining constant are REPORTED (rows MC14 / MC15 assert their own walls in the pilot);
  K-LIT   the joint carries the set: the four literals equal evidence/BV_literals_<set>.json to 5e-13 (AU_PV_I_UIP's AU_PI_US_GAP loading the
          record's ROW MC2 value; AU_PV_FRB's US loadings rows MC9 / MC2's closed forms on the workspace root); the root of AU_BS_YHAT_US equals
          the generated bc_lambda_q_us_belief and au_uip_us_x carries that root string and the set's ROW UIP constant; the RV104 pin equals the
          joint's ten laws; each of the twelve AU_BS_* laws equals the regenerated core numerically; and nothing typed that depends on a changed
          law stayed the record's (each PV line and au_uip_us_x must differ from the record when a law moved). Exempt (house tolerance, K-RKBB):
          business_inv.m's 0.0442 -- its two reduced forms are printed.
Token: 'BV PARAM DIFF: DONE' after the three verdict lines."""
import argparse, os, re, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'lib'))
import bv_lib as L


def params(t):
    out = {}
    for n, v in re.findall(r'(?m)^([A-Za-z_]\w*)\s*=\s*([-+]?[0-9.]+(?:[eE][-+]?[0-9]+)?)\s*;', t):
        out[n] = float(v)
    return out


def host_moved(t, gname, pr, pw):
    """The parameters of gname's HOST equation (every model-block line that reads gname, outside its own assignment) that moved, as
    'name old -> new'; h_pac_* loadings and the scalar itself are not evidence of a host re-estimate (they move with the companion)."""
    out = []
    for ln in t.splitlines():
        if not ln.startswith('\t') or '=' not in ln or not re.search(r'(?<![A-Za-z0-9_])%s(?![A-Za-z0-9_])' % re.escape(gname), ln):
            continue
        for n in sorted(set(re.findall(r'(?<![A-Za-z0-9_])([A-Za-z_]\w*)(?![A-Za-z0-9_(])', ln))):
            if n == gname or n.startswith('h_pac_') or n not in pr or n not in pw:
                continue
            if pr[n] != pw[n]:
                out.append('%s %.12g -> %.12g' % (n, pr[n], pw[n]))
    return out


def rkbb_lits(root):
    """business_inv.m's default literal (the AUSPAC_RKBB fallback) and apply_review_rows.m's rkbb_ship, as strings, from a tree."""
    b = re.findall(r"if isempty\(rkbb_env\), rkbb_env = '([0-9.]+)'; end", L.rd(os.path.join(root, 'auspac', 'blocks', 'business_inv.m')))
    s = re.findall(r'(?m)^rkbb_ship = ([0-9.]+);', L.rd(os.path.join(root, 'auspac', 'model', 'apply_review_rows.m')))
    assert len(b) == 1 and len(s) == 1, 'bv_param_diff: the 0.0442 literal sites are not each found once (business_inv.m %d, apply_review_rows.m %d)' % (len(b), len(s))
    return b[0], s[0]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--set', required=True)
    ap.add_argument('--ws', default=os.path.join(os.path.expanduser('~'), 'AUSPAC_devws'))
    ap.add_argument('--record', default=os.path.join(L.REPO, L.JOINT_REL))
    ap.add_argument('--ev', default=L.EV)
    a = ap.parse_args()
    S = a.set
    tr, tw = L.rd(a.record), L.rd(os.path.join(a.ws, L.JOINT_REL))
    pr, pw = params(tr), params(tw)
    Vw = L.read_vals(os.path.join(a.ws, L.VALS_REL))
    print('BV PARAM DIFF set %s: record %s (%d parameters), workspace %s (%d parameters)' % (S, a.record, len(pr), a.ws, len(pw)))
    only_r, only_w = sorted(set(pr) - set(pw)), sorted(set(pw) - set(pr))
    if only_r or only_w:
        print('  parameters only in the record: %s; only in the workspace: %s' % (only_r, only_w))
    moved = sorted(n for n in set(pr) & set(pw) if pr[n] != pw[n])
    hosts = {}
    for n in [n for n in set(pr) & set(pw) if n.startswith('h_pac_')]:
        k = re.sub(r'_(var_\w+|constant)$', '', n)
        c = hosts.setdefault(k, [0, 0, 0.0])
        c[0] += 1
        if pr[n] != pw[n]:
            c[1] += 1
            c[2] = max(c[2], abs(pw[n] - pr[n]))
    print('  minted loadings (h_pac_*), host by host: moved / total, max |change|')
    for k in sorted(hosts):
        print('    %-28s %4d / %4d   %.3e%s' % (k, hosts[k][1], hosts[k][0], hosts[k][2], '   <- UNCHANGED while the core moved' if hosts[k][1] == 0 else ''))
    other = [n for n in moved if not n.startswith('h_pac_')]
    print('  every other parameter that moved (%d):' % len(other))
    for n in other:
        print('    %-48s %.15g -> %.15g' % (n, pr[n], pw[n]))
    # K-ZERO
    zr = {n for n in pr if n.startswith('h_pac_') and pr[n] == 0}
    zw = {n for n in pw if n.startswith('h_pac_') and pw[n] == 0}
    kz = zr == zw
    print('K-ZERO: %s (exactly-zero minted loadings: record %d, workspace %d%s)' % (
        'PASS' if kz else 'FAIL', len(zr), len(zw), '' if kz else '; newly zero %s; no longer zero %s' % (sorted(zw - zr), sorted(zr - zw))))
    # K-GN
    gn = sorted(n for n in set(pr) & set(pw) if 'growth_neutrality_correction' in n or re.search(r'_gn$|_gn_', n))
    ga, gt = [], []
    for n in gn:
        if abs(pr[n] - pw[n]) <= 1e-12:
            print('  K-GN (a) %-56s %.15g -> %.15g' % (n, pr[n], pw[n]))
            continue
        hm = host_moved(tw, n, pr, pw)
        if hm:
            gt.append(n)
            print('  K-GN (a) %-56s %.15g -> %.15g   CHANGED, TRACED to a host re-estimate (REPORTED): %s' % (n, pr[n], pw[n], '; '.join(hm)))
        else:
            ga.append(n)
            print('  K-GN (a) %-56s %.15g -> %.15g   CHANGED, UNTRACED (no parameter of its host equation moved): FAIL' % (n, pr[n], pw[n]))
    pss = Vw['bc_pi_ss_au']
    gb, nb = [], 0
    for n in sorted(x for x in pr if re.fullmatch(r'h_pac_\w+_constant', x)):
        base = n[:-len('constant')]
        hp, hm = base + 'var_AU_PIBAR_lag_1', base + 'var_AU_PI_M_lag_1'
        if hp not in pr or hm not in pr:
            print('  K-GN (c) %-44s %.15g -> %.15g   (no AU_PIBAR / AU_PI_M slot: reported)' % (n, pr[n], pw.get(n, float('nan'))))
            continue
        rr = pr[n] + pss * (pr[hp] + pr[hm])
        if abs(rr) < 1e-12 and (pr[hp] != 0 or pr[hm] != 0):
            nb += 1
            rw = pw[n] + pss * (pw[hp] + pw[hm])
            print('  K-GN (b) %-44s %.15g -> %.15g   identity residual record %.1e, workspace %.1e%s' % (n, pr[n], pw[n], rr, rw, '' if abs(rw) < 1e-12 else '   FAIL'))
            if abs(rw) >= 1e-12:
                gb.append(n)
        else:
            print('  K-GN (c) %-44s %.15g -> %.15g   (trending / level component: reported; rows MC14 / MC15 wall it in the pilot)' % (n, pr[n], pw.get(n, float('nan'))))
    kg = not ga and not gb and nb > 0
    print('K-GN: %s ((a) %d scalars, %d changed and traced (reported)%s, %d untraced%s; (b) %d gap components, %d fail%s)' % (
        'PASS' if kg else 'FAIL', len(gn), len(gt), (': ' + ', '.join(gt)) if gt else '', len(ga), (': ' + ', '.join(ga)) if ga else '',
        nb, len(gb), (': ' + ', '.join(gb)) if gb else ''))
    # K-LIT
    J = L.literals_json(S, a.ev)
    lit = []
    root, rs = L.joint_root(tw)
    if abs(root - Vw['bc_lambda_q_us_belief']) > 1e-15:
        lit.append('root %s is not bc_lambda_q_us_belief %r' % (rs, Vw['bc_lambda_q_us_belief']))
    _, r0, c0 = L.uip_x_line(tw)
    if r0 != rs or c0 != '%.12f' % J['uip_const']:
        lit.append('au_uip_us_x carries root %s / constant %s, expected %s / %.12f' % (r0, c0, rs, J['uip_const']))
    rec, _ = L.record_literals(tr)
    wsl, _ = L.record_literals(tw)
    closed = L.frb_closed(tw, root)
    exp = {'pv_i': {k: J['pv_i'][k] for k in L.R31_KEYS if k != 'AU_IBAR'},
           'pv_i_uip': dict({k: J['pv_i_uip'][k] for k in L.R32_KEYS if k != 'AU_PI_US_GAP'}, AU_PI_US_GAP=rec['pv_i_uip']['AU_PI_US_GAP']),
           'pv_pid': {k: J['pv_pid'][k] for k in L.PID_KEYS},
           'pv_frb': dict({k: J['pv_frb'][k] for k in L.FRB_KEYS if k not in L.FRB_CLOSED}, **closed)}
    for k, e in exp.items():
        d = max(abs(wsl[k][x] - e[x]) for x in e) if set(e) == set(wsl[k]) else float('inf')
        print('  K-LIT %-9s %d terms, max |joint - set| %.2e' % (k, len(e), d))
        if not d <= 5.1e-13:
            lit.append('%s differs from the set by %.2e' % (k, d))
    pin = [ln for ln in L.rd(os.path.join(a.ws, L.PIN_REL)).splitlines() if ln.startswith('AU_BS_')]
    jl = ['%s =  %s;' % (n, L.joint_line(tw, n)[1]) for n in L.PIN_ORDER]
    if pin != jl:
        lit.append('the RV104 pin is not the joint\'s ten laws')
    pred, _ = L.bs_rhs(Vw)
    law_moved = False
    for n in L.BS_NAMES:
        _, rw = L.joint_line(tw, n)
        _, rr = L.joint_line(tr, n)
        if not L.same_law(rw, pred[n]):
            lit.append('%s is not the regenerated core numerically' % n)
        if not L.same_law(rw, rr):
            law_moved = True
    if law_moved:
        for n in L.LIT_NAMES:
            if L.joint_line(tw, n)[1] == L.joint_line(tr, n)[1]:
                lit.append('%s is the record text although a belief law moved' % n)
        if root != L.joint_root(tr)[0] and L.uip_x_line(tw)[0] == L.uip_x_line(tr)[0]:
            lit.append('au_uip_us_x is the record although the root moved')
    w = wsl['pv_i']['AU_I_GAP']
    rkb = pw.get('au_rkb_i10y', float('nan'))
    bl, sl = rkbb_lits(a.ws)
    br, sr = rkbb_lits(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(a.record)))))
    ship = float(sl)
    exp_ship = '%.4f' % float(J.get('rkbb_ship', 0.0442))
    if bl != sl or sl != exp_ship:
        lit.append('the user-cost literal: business_inv.m %s, rkbb_ship %s, set %s ships %s (K-RKBB %s)' % (bl, sl, S, exp_ship, J.get('krkbb')))
    if J.get('krkbb') == 'PASS' and (bl != br or sl != sr):
        lit.append('K-RKBB PASS kept the record literal %s, but the workspace carries %s / %s' % (br, bl, sl))
    rf22, rf5 = rkb * (0.25 + 0.75 * w), rkb * (0.25 + 0.75 * (0.03 + 0.97 * w))
    print('  K-LIT %s: business_inv.m %s (record %s) -- ROW 2.2 reduced form %.5f, ROW MC5 %.5f (au_rkb_i10y %.6f, w %.6f; walls %.4f..%.4f)%s'
          % ('exempt (house tolerance)' if J.get('krkbb') == 'PASS' else 'RE-DERIVED (K-RKBB REDERIVE, provisional decision 2026-12-03)',
             sl, sr, rf22, rf5, rkb, w, 0.9 * ship, 1.1 * ship,
             '' if abs(rf22 - ship) <= 0.1 * ship and abs(rf5 - ship) <= 0.1 * ship else '   OUTSIDE A WALL (the pilot would have aborted)'))
    print('K-LIT: %s%s' % ('PASS' if not lit else 'FAIL', '' if not lit else ' (' + '; '.join(lit) + ')'))
    print('BV PARAM DIFF: DONE')


if __name__ == '__main__':
    main()
