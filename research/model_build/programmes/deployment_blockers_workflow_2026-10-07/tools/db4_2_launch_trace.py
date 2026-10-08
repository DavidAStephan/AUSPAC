#!/usr/bin/env python3
"""db4_2_launch_trace.py -- ROW DB4.2: the launch unemployment dive, TRACED on the record model at historical launches (R0, no shock; the
dumps evidence/probe/db42_<YYYYQn>/dump/eps_i_R0_s0.csv written by ir_probe under AUSPAC_LAUNCH=<YYYYQn>; only the no-shock path s0 is read).

For each launch: the first eight quarters of the no-shock path's unemployment AU_U, decomposed through the model's own identities
(consumption_joint.mod:3023/3020/3101/3326):  AU_U = AU_UBAR_EFF + AU_U_GAP;  AU_U_GAP = 100(1-UBAR_EFF/100)(1-exp(N_LEVEL - phi*LFP_GAP));
N_LEVEL = log(AU_N) - AU_NSTAR_L;  AU_N = N_MKT + N_M + N_NMK + N_AG.  Quarter-by-quarter changes are attributed by exact first
differences of the identity (the exp() term is attributed by evaluating it with one argument moved at a time; the cross term is printed).
The market employment host's own growth (dlog AU_N_MKT) is accounted term by term with ir_terms on s0 (every top-level term of the
compiled equation; the EC term split into the launch-distance closing  ecm*(TARGET(-1) - log N(-1))  and the rest), so the candidate
mechanisms REPORT.md §6 names are the columns: the EC closing of the launch distance, the momentum terms (L1/L2/L3), the minted
expectations (pe_n_o + GN, pe_n_hat), the short-run legs (demand gap, market GVA growth), the public/other employment, participation
(phi*LFP_GAP), the NAIRU path, and the reconstituted level AU_U at launch beside the data where a column exists.
Writes evidence/db4/launch_trace.md.  Usage: db4_2_launch_trace.py [--launches 2010Q1,2012Q1,...]
"""
import os, sys, argparse, numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
import ir_terms as it
EV = os.path.join(HERE, '..', 'evidence')
LAUNCHES = ['2010Q1', '2012Q1', '2014Q1', '2016Q1', '2018Q1', '2023Q1']
H = list(range(0, 9))

def trace(q, out):
    dump = os.path.join(EV, 'probe', f'db42_{q}', 'dump')
    if not os.path.isfile(os.path.join(dump, 'eps_i_R0_s0.csv')): out.append(f'## launch {q}: NO DUMP\n'); return
    h, D = it.load_dump(dump, 'eps_i', 'R0', 's0'); model, P = it.load_params(dump, 'eps_i', 'R0'); eqs, _ = it.load_eqs(model)
    ix = {int(v): i for i, v in enumerate(h)}; g = lambda v, k: D[v][ix[k]]
    phi = P['au_phi_lfp']
    out.append(f'## launch {q}  (model {model}; the no-shock R0 path; h = 0 is the launch quarter, the first projected quarter is h = 1)')
    out.append('AU_U path and the exact attribution of each quarter\'s change through the identities (pp):')
    out.append(f'  {"h":>3s} {"AU_U":>8s} {"dU":>8s} | {"dUBAR":>8s} {"via N_MKT":>10s} {"via N_oth":>10s} {"via NSTAR":>10s} {"via LFP":>9s} {"cross":>8s}')
    tot = dict(ubar=0, nmkt=0, noth=0, nstar=0, lfp=0, cross=0)
    def ugap(ub, nl, lf): return 100*(1 - ub/100)*(1 - np.exp(nl - phi*lf))
    for k in H[1:]:
        ub1, ub0 = g('AU_UBAR_EFF', k), g('AU_UBAR_EFF', k-1); lf1, lf0 = g('AU_LFP_GAP', k), g('AU_LFP_GAP', k-1)
        N1, N0 = g('AU_N', k), g('AU_N', k-1); nm1, nm0 = g('AU_N_MKT', k), g('AU_N_MKT', k-1); ns1, ns0 = g('AU_NSTAR_L', k), g('AU_NSTAR_L', k-1)
        nl0 = np.log(N0) - ns0; nl1 = np.log(N1) - ns1
        dU = g('AU_U', k) - g('AU_U', k-1); dub = ub1 - ub0
        base = ugap(ub0, nl0, lf0)
        # one-at-a-time moves of the gap's arguments
        d_nl_mkt = ugap(ub0, np.log(N0 + (nm1 - nm0)) - ns0, lf0) - base
        d_nl_oth = ugap(ub0, np.log(N1) - ns0, lf0) - base - d_nl_mkt
        d_ns = ugap(ub0, np.log(N1) - ns1, lf0) - ugap(ub0, np.log(N1) - ns0, lf0)
        d_lf = ugap(ub0, nl1, lf1) - ugap(ub0, nl1, lf0)
        d_ub_gap = ugap(ub1, nl1, lf1) - ugap(ub0, nl1, lf1)
        cross = dU - (dub + d_ub_gap + d_nl_mkt + d_nl_oth + d_ns + d_lf)
        tot['ubar'] += dub + d_ub_gap; tot['nmkt'] += d_nl_mkt; tot['noth'] += d_nl_oth; tot['nstar'] += d_ns; tot['lfp'] += d_lf; tot['cross'] += cross
        out.append(f'  {k:3d} {g("AU_U", k):8.3f} {dU:+8.3f} | {dub + d_ub_gap:+8.3f} {d_nl_mkt:+10.3f} {d_nl_oth:+10.3f} {d_ns:+10.3f} {d_lf:+9.3f} {cross:+8.3f}')
    out.append(f'  {"1..8":>3s} {"":8s} {g("AU_U", 8) - g("AU_U", 0):+8.3f} | {tot["ubar"]:+8.3f} {tot["nmkt"]:+10.3f} {tot["noth"]:+10.3f} {tot["nstar"]:+10.3f} {tot["lfp"]:+9.3f} {tot["cross"]:+8.3f}')
    d12 = g('AU_U', 2) - g('AU_U', 0); out.append(f'  the Q1-Q2 move: {d12:+.3f} pp')
    # the market employment host, term by term on s0
    e = [x for x in eqs if x.get('tags', {}).get('name') == 'AU_N_MKT'][0]
    lhs = it.to_ast(e['lhs']); T = it.terms(it.to_ast(e['rhs']), 1.0, 1); E = it.Ev(D, P); n = len(h)
    out.append('\nThe market employment host on the no-shock path (dlog AU_N_MKT, x100 per quarter; the EC term split into the launch-distance closing and the own-level pull):')
    L = E(lhs); vals = [(it.label(nd, s), s*E(nd)*np.ones(n)) for s, nd in T]
    out.append(f'  {"term":66s}' + ''.join(f'{"h="+str(k):>9s}' for k in H[1:]) + f'{"sum1..8":>10s}')
    out.append(f'  {"dlog N_MKT":66s}' + ''.join(f'{100*L[ix[k]]:+9.4f}' for k in H[1:]) + f'{100*sum(L[ix[k]] for k in H[1:]):+10.4f}')
    for lbl, v in vals:
        if np.nanmax(np.abs([v[ix[k]] for k in H[1:]])) < 1e-6: continue
        out.append(f'  {lbl[:66]:66s}' + ''.join(f'{100*v[ix[k]]:+9.4f}' for k in H[1:]) + f'{100*sum(v[ix[k]] for k in H[1:]):+10.4f}')
    ecm = P['au_ecm_pac_n']; dist = [ecm*(g('AU_N_TARGET', k-1) - np.log(g('AU_N_MKT', k-1))) for k in H[1:]]
    out.append(f'  {"   of which EC = ecm*(TARGET(-1) - log N(-1)); launch distance D_n":66s}' + ''.join(f'{100*x:+9.4f}' for x in dist) + f'{100*sum(dist):+10.4f}')
    out.append(f'  launch distance D_n = TARGET - log N at h = 0: {100*(g("AU_N_TARGET", 0) - np.log(g("AU_N_MKT", 0))):+.4f} % ; res_AU_N_O at h = 1..4: ' + ', '.join(f'{g("res_AU_N_O", k):+.5f}' for k in (1, 2, 3, 4)) + ' (the R184 launch add-factor)')
    r = L - sum(v for _, v in vals); out.append(f'  identity residual max|LHS - sum| over h >= 0: {np.nanmax(np.abs(r[h >= 0])):.2e}\n')

def main(argv=None):
    a = argparse.ArgumentParser(); a.add_argument('--launches', default=','.join(LAUNCHES)); a = a.parse_args(argv)
    out = ['# DB4.2 -- the launch unemployment dive traced at historical launches (R0 no-shock path, record model)', '']
    for q in a.launches.split(','): trace(q, out)
    os.makedirs(os.path.join(EV, 'db4'), exist_ok=True)
    with open(os.path.join(EV, 'db4', 'launch_trace.md'), 'w') as f: f.write('\n'.join(out) + '\n')
    print('\n'.join(out))
if __name__ == '__main__': main()
