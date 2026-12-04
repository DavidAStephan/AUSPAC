#!/usr/bin/env python3
"""oe3_rule_decomp.py <DEV_PATHS file> [--label N] [--arm eps_tot_perm|all] [--c3 <A_vsN panel diff>] [--lr-diff <A_vsN lr diff>]
Programme OB, row OE3, run OE3-R (specs/OE3_SPEC.md sections 3e, 5 'item 3' and 6 C3). No MATLAB; a READ of a dev_panel DEV_PATHS file.

Section 3e, the rule's two legs on deviations from the no-shock path (R0 and MCE alike; the rule's own residual is zero on eps_tot_perm):
    AU_I_GAP(t) = sum_{k>=0} rho^k * (a_pi*PIGAP(t-1-k) + a_u*UGAP(t-1-k))   <=>   L(t) = rho*L(t-1) + a*X(t-1), L(1) = 0
PIGAP is read as the panel's cpi_inflation_qtr_pp (100*dlog(AU_PQ) less the no-shock path, %/q): the rule's input AU_PI_GAP_TAR is
100*diff(log(AU_PQ)) - au_pi_ss - AU_PITAR_DEV (consumption_joint.mod:2597), the same object up to the target, which no arm but eps_pibar_perm
moves [inferred]. UGAP is unemployment_gap_pp. DEV_PATHS holds a quarter GRID (Q1 2 3 4 6 8 12 16 20 24 32 40 60 80; dev_panel.m:91), so the
script interpolates linearly between grid quarters and prints the CLOSURE ERROR (policy rate less the two legs) at the read quarters; when it is
over 10 % of the policy trough the legs are labelled APPROXIMATE. OE3-S (oe3_spread_probe.m) prints the same legs EXACTLY on every quarter in R0.
Rule coefficients are read from auspac/aux/auspac_model_object.json (au_taylor_rho, au_taylor_pi_r, au_taylor_u_r).
--c3: control C3 on run A (D-A): the real rate at Q4 after eps_tot_perm within 0.15 of -100*au_theta_rer_com*impulse (the spec's -2.04 % for a
log 0.0953102 rise, times the arm's own size ratio; impulse from the ARM line of auspac/probes/class_table_report.txt), in R0 and MCE; and 0
flagged cells outside eps_tot_perm in the panel diff against N (and, with --lr-diff, 0 differing long-run rows outside eps_tot_perm).
--signlegs <the run's panel csv>: adoption item 5 on eps_i in R0 and MCE (the peak's sign from the CSV, the largest opposite lobe from the paths
grid) and K3's exchange-rate leg printed PASS or KILL; the D3-class reading of the other banded cells stays the adjudicator's (spec section 7 K3).
Last line: 'OE3 RULE DECOMP (<label>): DONE ...', or, when --c3 is given and C3 fails, 'OE3 RULE DECOMP (<label>): STOP C3 FAIL ...' with exit status 1
(no DONE after a failed control). A K3 KILL under --signlegs is a VERDICT, not a control: the DONE line still prints and the K3 line carries it."""
import json, os, re, sys

REPO = '/Users/davidstephan/Documents/AUSPAC'
READ_Q = (2, 8, 12, 20, 40)


def params():
    J = json.load(open(os.path.join(REPO, 'auspac', 'aux', 'auspac_model_object.json')))
    P = {p['name']: p['value'] for p in J['param']}
    return P, J['stamp']['mod_sha1'][:12]


def load_paths(path):
    """{(reg, cert#occ, leg): {q: value}}; a shock with two arms (eps_ustar A, B) appears twice with the same cert and is numbered #1, #2 in file order"""
    D, seen = {}, {}
    for line in open(path):
        tok = line.split()
        if len(tok) < 5 or tok[0] not in ('R0', 'MCE'):
            continue
        reg, cert, leg = tok[0], tok[1], tok[2]
        n = seen.get((reg, cert, leg), 0) + 1; seen[(reg, cert, leg)] = n
        vals = {}
        for i in range(3, len(tok) - 1, 2):
            assert tok[i].startswith('Q'), f'oe3_rule_decomp: unexpected token {tok[i]!r} in {line[:60]}'
            vals[int(tok[i][1:])] = float(tok[i + 1])
        D[(reg, f'{cert}#{n}', leg)] = vals
    assert D, f'oe3_rule_decomp: no R0/MCE path lines in {path}'
    # one panel per file: a cert may repeat only as often as the class report has ARM lines for it (eps_ustar A and B); more means a second
    # panel was APPENDED (dev_panel APPENDS; a record panel computed with DEV_PATHS set lands in the same file, spec section 9)
    txt = open(os.path.join(REPO, 'auspac', 'probes', 'class_table_report.txt')).read()
    narm = {}
    for m in re.finditer(r'(?m)^ARM (eps_\w+)\s', txt):
        narm[m.group(1)] = narm.get(m.group(1), 0) + 1
    over = sorted({k[1] for k, n in seen.items() if n > narm.get(k[1], 1)})
    assert not over, f'oe3_rule_decomp: STOP -- {path} holds more than one panel (repeated: {over[:5]}); remove it and re-run the Tier D call'
    return D


def interp(g, T):
    """linear interpolation of a grid {q: v} onto quarters 1..T (no extrapolation past the last grid quarter: NaN)"""
    qs = sorted(g); out = [float('nan')] * (T + 1)
    for t in range(1, T + 1):
        if t in g:
            out[t] = g[t]; continue
        lo = max([q for q in qs if q < t], default=None); hi = min([q for q in qs if q > t], default=None)
        if lo is not None and hi is not None:
            out[t] = g[lo] + (g[hi] - g[lo]) * (t - lo) / (hi - lo)
    return out


def legs(D, reg, arm, P):
    k = lambda leg: (reg, arm, leg)
    need = ('cpi_inflation_qtr_pp', 'unemployment_gap_pp', 'policy_rate_qtr_pp')
    if not all(k(x) in D for x in need):
        return None
    T = max(D[k('policy_rate_qtr_pp')])
    pi, u, pol = (interp(D[k(x)], T) for x in need)
    rho, api, au = P['au_taylor_rho'], P['au_taylor_pi_r'], P['au_taylor_u_r']
    Lp, Lu = [0.0] * (T + 1), [0.0] * (T + 1)
    for t in range(2, T + 1):
        Lp[t] = rho * Lp[t - 1] + api * pi[t - 1]; Lu[t] = rho * Lu[t - 1] + au * u[t - 1]
    return T, pi, u, pol, Lp, Lu


def decomp(D, reg, arm, P):
    r = legs(D, reg, arm, P)
    if r is None:
        print(f'  {reg} {arm}: the three legs are not all in the paths file'); return None
    T, pi, u, pol, Lp, Lu = r
    qtr = min(range(1, T + 1), key=lambda t: pol[t] if pol[t] == pol[t] else 9e9)   # the trough of the policy path
    qpk = max(range(1, T + 1), key=lambda t: abs(pol[t]) if pol[t] == pol[t] else -1)
    print(f'  {reg} {arm}: policy-rate trough {4 * pol[qtr]:+.4f} pp a year @Q{qtr}; largest |deviation| {4 * pol[qpk]:+.4f} @Q{qpk}')
    print('    %-5s %12s %12s %12s %12s %12s   (pp a year)' % ('Q', 'L_pi', 'L_u', 'sum', 'policy', 'closure'))
    cerr = 0.0
    for q in sorted(set(READ_Q) | {qtr}):
        if q > T or pol[q] != pol[q]:
            continue
        s = Lp[q] + Lu[q]; ce = pol[q] - s; cerr = max(cerr, abs(ce))
        print('    Q%-4d %+12.4f %+12.4f %+12.4f %+12.4f %+12.4f' % (q, 4 * Lp[q], 4 * Lu[q], 4 * s, 4 * pol[q], 4 * ce))
    s = Lp[qtr] + Lu[qtr]; sh = Lp[qtr] / s if s else float('nan')
    rel = cerr / abs(pol[qtr]) if pol[qtr] else float('inf')
    neg = [t for t in range(2, T + 1) if Lp[t] < 0 and Lu[t] < 0]
    print(f'    at the trough Q{qtr}: inflation leg {100 * sh:.0f} % of the two legs, unemployment leg {100 * (1 - sh):.0f} %; both legs negative from Q{neg[0] if neg else "-"}; '
          f'closure error {rel * 100:.1f} % of the trough -> {"APPROXIMATE (over 10 %)" if rel > 0.10 else "the legs close the path"}')
    print(f'    the lead: policy at Q2 {4 * pol[2]:+.4f} pp a year = L_pi {4 * Lp[2]:+.4f} + L_u {4 * Lu[2]:+.4f} (CPI at Q1 {pi[1]:+.4f} %/q, unemployment gap at Q1 {u[1]:+.4f} pp)')
    return sh, rel


def c3(D, P, panel_diff, lr_diff):
    txt = open(os.path.join(REPO, 'auspac', 'probes', 'class_table_report.txt')).read()
    m = re.search(r'(?m)^ARM eps_tot_perm\s+kind=\w+\s+exo=\{[^}]*\} impulse=(\S+)', txt)
    assert m, 'oe3_rule_decomp C3: no ARM eps_tot_perm line in class_table_report.txt'
    imp = float(m.group(1)); th = P['au_theta_rer_com']; tgt = -100 * th * imp
    print(f'\n  C3 (planted): eps_tot_perm impulse {imp:g} (log); the immediate part alone -100*{th:g}*{imp:g} = {tgt:+.4f} % '
          f'(the spec\'s -2.04 % x the size ratio {imp / 0.0953102:.4f} = {-2.04 * imp / 0.0953102:+.4f} %); bar 0.15')
    ok = True
    for reg in ('R0', 'MCE'):
        g = D.get((reg, 'eps_tot_perm#1', 'real_exchange_rate_pct'))
        if not g or 4 not in g:
            print(f'C3 {reg}: real_exchange_rate_pct at Q4 ABSENT'); ok = False; continue
        hit = abs(g[4] - tgt) <= 0.15; ok &= hit
        print(f'C3 {reg}: real rate at Q4 {g[4]:+.4f} % against {tgt:+.4f} % -> {"PASS" if hit else "FAIL"} (|d| {abs(g[4] - tgt):.4f})')
    flagged = [l for l in open(panel_diff) if re.match(r'^\s+(R0|MCE)\s+\S+', l) and ('record' in l) and not re.match(r'^\s+\S+\s+eps_tot_perm\b', l)]
    print(f'C3 panel: {len(flagged)} flagged cell(s) outside eps_tot_perm in {os.path.basename(panel_diff)} -> {"PASS" if not flagged else "FAIL"}')
    for l in flagged[:10]:
        print('    ' + l.rstrip())
    ok &= not flagged
    if lr_diff:
        bad = [l for l in open(lr_diff) if l.strip().startswith('ARMDIFF') and l.split()[1] != 'eps_tot_perm' and int(l.split()[2]) > 0]
        print(f'C3 long run: {len(bad)} arm(s) outside eps_tot_perm with differing rows -> {"PASS" if not bad else "FAIL"}')
        for l in bad:
            print('    ' + l.strip())
        ok &= not bad
    print(f'C3: {"PASS" if ok else "FAIL"}')
    return ok


def signlegs(D, panel):
    """adoption rule item 5 / K3 on +100 bp (eps_i), from the run's own panel CSV (the peak, dev_panel's statistic) and paths grid (the lobes)"""
    import csv
    P = {(r['regime'], r['leg']): r for r in csv.DictReader(open(panel)) if r['cert'] == 'eps_i' and r['status'] == 'ok'}
    want = (('real_exchange_rate_pct', -1), ('unemployment_gap_pp', +1), ('gdp_pct', -1), ('consumption_pct', -1), ('cpi_inflation_yy_pp', -1), ('cpi_inflation_qtr_pp', -1))
    print(f'\n  SIGN LEGS on eps_i (+100 bp), from {os.path.basename(panel)} (peak) and the paths grid Q1..Q80 (largest lobe of the other sign)')
    fx = True
    for reg in ('R0', 'MCE'):
        for leg, sg in want:
            r = P.get((reg, leg)); g = D.get((reg, 'eps_i#1', leg), {})
            if r is None:
                print(f'SIGNLEG {reg} {leg}: ABSENT'); fx &= leg != 'real_exchange_rate_pct'; continue
            pk = float(r['val']); opp = [v for v in g.values() if v * sg < 0]; lobe = max(opp, key=abs) if opp else 0.0
            ok = pk * sg > 0; okl = abs(lobe) < abs(pk)
            tag = 'HOLDS' if ok and okl else ('LOST (peak sign)' if not ok else 'LOBE (an opposite lobe as large as the peak)')
            if leg == 'real_exchange_rate_pct':
                fx &= ok and okl
            print(f'SIGNLEG {reg} {leg}: peak {pk:+.4f} @Q{r["q"]}, largest opposite lobe on the grid {lobe:+.4f} -> {tag}')
    print(f'K3 exchange-rate leg (eps_i real rate appreciates in R0 and MCE, no opposite lobe as large): {"PASS" if fx else "KILL"} (the D3-class reading of banded cells is the adjudicator\'s)')


def main(argv):
    pos = [a for a in argv if not a.startswith('--')]
    opt = {a: argv[i + 1] for i, a in enumerate(argv) if a.startswith('--') and i + 1 < len(argv)}
    for v in opt.values():
        if v in pos:
            pos.remove(v)
    if len(pos) != 1:
        print(__doc__); return 2
    label, armsel = opt.get('--label', 'N'), opt.get('--arm', 'eps_tot_perm')
    P, sha = params(); D = load_paths(pos[0])
    print(f'OE3 RULE DECOMP ({label}) -- {pos[0]}\n  rule (auspac_model_object.json, joint {sha}): rho {P["au_taylor_rho"]:g}, a_pi {P["au_taylor_pi_r"]:.7g}, a_u {P["au_taylor_u_r"]:.7g}')
    arms = sorted({k[1] for k in D}) if armsel == 'all' else [f'{armsel}#1']
    res = {}
    for arm in arms:
        for reg in ('R0', 'MCE'):
            res[(reg, arm)] = decomp(D, reg, arm, P)
    if '--signlegs' in opt:
        signlegs(D, opt['--signlegs'])
    if '--c3' in opt and not c3(D, P, opt['--c3'], opt.get('--lr-diff')):
        # a failed planted control prints STOP and no DONE, and the status is 1 (fixer pass 2, 2026-12-03: it printed DONE after 'C3: FAIL')
        print(f'OE3 RULE DECOMP ({label}): STOP C3 FAIL -- the switch reaches another arm, or the read cannot see the immediate part (the C3 lines above)')
        return 1
    r0 = res.get(('R0', 'eps_tot_perm#1'))
    print(f'OE3 RULE DECOMP ({label}): DONE' + (f' -- R0 eps_tot_perm: inflation leg {100 * r0[0]:.0f} % at the trough, closure error {100 * r0[1]:.1f} %' if r0 else ''))
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
