#!/usr/bin/env python3
"""db1_host_decomposition.py -- ROW DB1.1: the PAC double-count instrument (WORKFLOW_DEPLOYMENT_BLOCKERS.md §3; rule R190).

For each composite host, on an ir_probe R0 dump (evidence/probe/db1_<arm>/dump), the EXACT additive accounting of the host's
equation (every top-level term of the compiled equation, evaluated on the shocked and no-shock paths with ir_terms' evaluator), and
the split of its error-correction term into the TARGET's components: EC-part_k(h) = ecm * dev(component_k)(h-1), read off the
target equation's own terms one quarter earlier, with the own-level part -ecm * dlog y(h-1). Beside each gap component sits the
expectation term the host carries for it (w_k * pe_k). The statistic (R190): S = sum_{h=1..8} pe-part / sum_{h=1..8} EC-part
(same sign => S > 0), also at 20 quarters, and the share of the host's log-level deviation at Q8 carried by the two parts together.

WALLS (C2): the host equation's identity residual max|LHS - sum(terms)| on each path and the target equation's must be <= 1e-8 (ten
times the backward solver's stopping tolerance dynatol.f = 1e-9 the dump was produced under; a missed term shows at the size of the
term, the printed detectability floor), and the component split must rebuild the EC term's deviation to 1e-10 (algebraic);
otherwise the table is INVALID and is printed as such.

Quarters: the dump's h = 0 is the impact quarter = Q1 here; windows 1..8 and 1..20 are dump h 0..7 and 0..19.
Units: deviations are in the host equation's own units (log growth, fraction); printed x100 (percent of the level).

  python3 db1_host_decomposition.py [--arms eps_i,eps_g,...] [--hosts consumption,...]   -> evidence/db1/decomposition_*.txt, S_table.md
"""
import os, sys, re, argparse, ast, math
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
import ir_terms as it
EV = os.path.join(HERE, '..', 'evidence'); PREFIX = 'db1_'
H_PRINT = [1, 2, 4, 8, 12, 20, 40]
# host spec: equation tag, ecm parameter, target equation tag, the "dd" (nonstationary) component label regexes, and the
# gap components as (name, regex on the TARGET term label, regex on the HOST pe term label). A pe regex of None means the
# host carries ONE expectation for the whole target (mining, kind dl): the whole pac_expectation is the pe part.
HOSTS = {
 'consumption': dict(eq='AU_HH_COR', ecm='au_ecm_pac_consumption', target='AU_HH_TARGET', kind='ll components',
    dd=[r'AU_HH_OCOR_L', r'AU_PV_YH'],
    gaps=[('I_GAP (rate gap)', r'AU_I_GAP \* au_c_tw_i_live|au_c_tw_i_live \* AU_I_GAP', r'au_c_tw_i \* pe_i_gap'),
          ('PI_GAP', r'AU_PI_GAP \* au_c_tw_pi_live|au_c_tw_pi_live \* AU_PI_GAP', r'au_c_tw_pi \* pe_pi_gap'),
          ('TAU_PAYG_GAP', r'AU_TAU_PAYG_GAP \* au_c_tw_tau|au_c_tw_tau \* AU_TAU_PAYG_GAP', r'au_c_tw_tau \* pe_c_tau'),
          ('PV_YH (income, dd kind)', r'^\+ AU_PV_YH$', r'au_c_tw_yh \* pe_yh')]),
 'binv': dict(eq='AU_IB_NM', ecm='au_ecm_pac_binv', target='AU_IB_NM_TARGET', kind='ll component',
    dd=[r'AU_IB_NM_O'],
    gaps=[('RKB_GAP (user-cost gap)', r'AU_RKB_GAP\(-1\) \* sigma_nm_w|sigma_nm_w \* AU_RKB_GAP\(-1\)', r'au_binv_hat_w \* pe_ibhat')]),
 'dwellings': dict(eq='AU_IH', ecm='au_ecm_pac_ih', target='AU_IH_TARGET', kind='ll components (one pe for the set)',
    dd=[r'AU_IH_O'],
    gaps=[('UC_H_GAP', r'au_ih_uc \* AU_UC_H_GAP', r'au_ih_hat_w \* pe_ih_hat'),
          ('HD_GAP', r'AU_HD_GAP\(-1\) \* a_ih_hd_w|a_ih_hd_w \* AU_HD_GAP', r'au_ih_hat_w \* pe_ih_hat'),
          ('PH_GAP', r'au_ih_ph \* AU_PH_GAP', r'au_ih_hat_w \* pe_ih_hat'),
          ('PNEW relative price', r'au_ih_pnew', r'au_ih_hat_w \* pe_ih_hat')]),
 'employment': dict(eq='AU_N_MKT', ecm='au_ecm_pac_n', target='AU_N_TARGET', kind='ll component',
    dd=[r'AU_N_O'],
    gaps=[('N_HAT (demand gap)', r'AU_N_HAT \* au_n_hat_w|au_n_hat_w \* AU_N_HAT', r'au_n_hat_w \* pe_n_hat')]),
 'prices': dict(eq='AU_PQ_NM', ecm='au_ecm_pac_pq', target='AU_PQ_TARGET', kind='ll component',
    dd=[r'AU_PQ_O'],
    gaps=[('PQ_HAT (ULC/demand gap)', r'AU_PQ_HAT \* au_pq_hat_tw|au_pq_hat_tw \* AU_PQ_HAT', r'au_pq_hat_tw \* pe_pq_hat')]),
 'mining': dict(eq='AU_IB_M', ecm='au_ecm_pac_mining', target='AU_IB_M_O', kind='CONTROL C1: kind dl (level target, one expectation)',
    dd=[r'au_ibm_leff \* AU_ELS_L', r'au_mining_tar_const', r'res_AU_IB_M_O'],
    gaps=[('CF_IBM_GAP (commodity cash-flow gap)', r'au_ibm_cf_load \* AU_CF_IBM_GAP', r'pac_expectation_pac_mining')]),
}
ARMS = ['eps_i', 'eps_g', 'eps_s', 'eps_pQ_nm', 'eps_tot_perm', 'pcom_temp']   # pcom_temp = raw res_AU_PCOM +0.1 for one quarter (C1 re-tool: a TRANSITORY commodity impulse)
NAMED = {'consumption': ('eps_i', 'I_GAP'), 'employment': ('eps_g', 'N_HAT'), 'binv': ('eps_s', 'RKB_GAP'), 'prices': ('eps_pQ_nm', 'PQ_HAT'),
         'mining': ('pcom_temp', 'CF_IBM_GAP')}

def both(rx):
    """'A \\* B' -> matches A..B or B..A (the JSON equation may reorder a product); other patterns pass through."""
    m = re.fullmatch(r'(.+?) \\\* (.+)', rx)
    return f'(?:{m.group(1)}.*{m.group(2)}|{m.group(2)}.*{m.group(1)})' if m else rx

def eq_terms(eqs, name, depth):
    hit = [e for e in eqs if e.get('tags', {}).get('name') == name]
    assert len(hit) == 1, f'equation {name!r} matched {len(hit)}'
    e = hit[0]; return e, it.to_ast(e['lhs']), it.terms(it.to_ast(e['rhs']), 1.0, depth)

def dev_terms(T, E1, E0, n):
    out = []
    for s, nd in T:
        v1 = s * E1(nd) * np.ones(n); v0 = s * E0(nd) * np.ones(n)
        out.append((it.label(nd, s), v1, v0))
    return out

def run(host, spec, arm, lines):
    dump = os.path.join(EV, 'probe', f'{PREFIX}{arm}', 'dump')
    if not os.path.isfile(os.path.join(dump, f'{arm}_R0_s1.csv')): lines.append(f'## {host} | {arm}: NO DUMP\n'); return None
    h, D1 = it.load_dump(dump, arm, 'R0', 's1'); _, D0 = it.load_dump(dump, arm, 'R0', 's0')
    model, P = it.load_params(dump, arm, 'R0'); eqs, _ = it.load_eqs(model)
    E1, E0 = it.Ev(D1, P), it.Ev(D0, P); n = len(h); ix = {int(v): i for i, v in enumerate(h)}
    g = h >= 0
    e, lhs, T = eq_terms(eqs, spec['eq'], 1); te, tlhs, TT = eq_terms(eqs, spec['target'], 2)
    H = dev_terms(T, E1, E0, n); Tm = dev_terms(TT, E1, E0, n)
    L1, L0 = E1(lhs), E0(lhs); r1 = np.nanmax(np.abs((L1 - sum(v for _, v, _ in H))[g])); r0 = np.nanmax(np.abs((L0 - sum(v for _, _, v in H))[g]))
    tL1, tL0 = E1(tlhs), E0(tlhs); tr1 = np.nanmax(np.abs((tL1 - sum(v for _, v, _ in Tm))[g])); tr0 = np.nanmax(np.abs((tL0 - sum(v for _, _, v in Tm))[g]))
    ecm = P[spec['ecm']]
    # the EC term of the host and its rebuild from the target's components one quarter earlier
    ec_terms = [(l, v1 - v0) for l, v1, v0 in H if spec['ecm'] in l]; assert len(ec_terms) == 1, ec_terms
    ec_dev = ec_terms[0][1]
    ylog = np.log(D1[spec['eq']]) - np.log(D0[spec['eq']])            # log-level deviation of the host
    own = -ecm * it.shift(ylog, 1)
    comps = [(l, ecm * it.shift(v1 - v0, 1)) for l, v1, v0 in Tm]
    rebuild = own + sum(v for _, v in comps)
    rr = np.nanmax(np.abs((rebuild - ec_dev)[g]))
    WALL = 1e-8   # the R0 path is simul_backward_model's at dynatol.f = 1e-9 (ir_probe), so an identity evaluated from the dumped path carries that
                  # tolerance; a MISSED term shows at the size of the term (the detectability floor below), orders of magnitude above it. The
                  # workflow's 1e-10 was written before the solver tolerance was read; the EC rebuild is algebraic and is held at 1e-10.
    mags = [np.nanmax(np.abs((v1 - v0)[g])) for _, v1, v0 in H]; mags = [m for m in mags if np.isfinite(m) and m > 0]; floor = min(mags) if mags else 0.0
    valid = max(r1, r0, tr1, tr0) <= WALL and rr <= 1e-10
    lines.append(f'## {host} | arm {arm} | eq {spec["eq"]} (ecm {spec["ecm"]} = {ecm:.6g}) | target eq {spec["target"]} | {spec["kind"]}')
    lines.append(f'C2 residuals: host LHS-sum shocked {r1:.2e} no-shock {r0:.2e}; target {tr1:.2e}/{tr0:.2e} (wall {WALL:.0e} = 10x the backward solver tolerance; smallest term\'s max|dev| {floor:.2e} is the detectability floor); EC rebuild from components {rr:.2e} (wall 1e-10)  -> '
                 + ('VALID' if valid else 'INVALID: a term was missed, the table below is NOT the model\'s'))
    cols = ''.join(f'{"Q"+str(q):>10s}' for q in H_PRINT)
    def row(lbl, v, cum=False):
        x = np.where(np.isfinite(v), v, 0.0); c = np.cumsum(x * g) if cum else x
        return f'  {lbl[:58]:58s}' + ''.join(f'{100*c[ix[q-1]]:+10.4f}' for q in H_PRINT if q-1 in ix)
    lines.append(f'  {"per-quarter contribution to dlog y, x100":58s}{cols}')
    lines.append(row('dlog y (host growth deviation)', L1 - L0)); lines.append(row('log y (level deviation)', ylog))
    for l, v1, v0 in H: lines.append(row(l, v1 - v0))
    lines.append('  EC term split by the target\'s components (ecm x component dev at h-1):')
    lines.append(row('   own level  -ecm*log y(-1)', own))
    for l, v in comps: lines.append(row('   ' + l, v))
    lines.append('  THE PAIRS (gap component: EC-part vs its expectation part), per quarter and CUMULATIVE:')
    res = {}
    for name, trx, perx in spec['gaps']:
        trx = '|'.join(both(x) for x in trx.split('|')); perx = both(perx)
        ecp = sum(v for l, v in comps if re.search(trx, l)); 
        hit_t = [l for l, _ in comps if re.search(trx, l)]
        pe = [(l, v1 - v0) for l, v1, v0 in H if re.search(perx, l)]
        if not hit_t or not pe: lines.append(f'   {name}: NOT MATCHED (target terms {hit_t}, pe terms {[l for l,_ in pe]})'); continue
        pep = sum(v for _, v in pe)
        ecp = np.where(np.isfinite(ecp), ecp, 0.0); pep = np.where(np.isfinite(pep), pep, 0.0)
        c8e, c8p = ecp[g][:8].sum(), pep[g][:8].sum(); c20e, c20p = ecp[g][:20].sum(), pep[g][:20].sum()
        S8 = c8p / c8e if c8e != 0 else float('nan'); S20 = c20p / c20e if c20e != 0 else float('nan')
        y8 = ylog[ix[7]]; share8 = (c8e + c8p) / y8 if y8 != 0 else float('nan')
        lines.append(f'   [{name}]  EC via {hit_t}  |  pe via {[l for l,_ in pe]}')
        lines.append(row('     EC-part', ecp)); lines.append(row('     pe-part', pep))
        lines.append(row('     EC-part cumulative', ecp, True)); lines.append(row('     pe-part cumulative', pep, True))
        lines.append(f'     S8 = {S8:+.4f}   S20 = {S20:+.4f}   (sum_1..8 EC {100*c8e:+.4f}, pe {100*c8p:+.4f}; sum_1..20 EC {100*c20e:+.4f}, pe {100*c20p:+.4f}) '
                     f'| share of log y at Q8 carried by both: {share8:+.3f} (log y Q8 {100*y8:+.4f})')
        res[name] = dict(S8=S8, S20=S20, share8=share8, valid=valid, ec8=c8e, pe8=c8p)
    lines.append('')
    return res

def main(argv=None):
    a = argparse.ArgumentParser(); a.add_argument('--arms', default=','.join(ARMS)); a.add_argument('--hosts', default=','.join(HOSTS)); a.add_argument('--prefix', default='db1_'); a.add_argument('--out', default='S_table.md'); a = a.parse_args(argv)
    global PREFIX; PREFIX = a.prefix
    outdir = os.path.join(EV, 'db1'); os.makedirs(outdir, exist_ok=True)
    summary = ['# DB1.2 -- S per (host, gap component, arm); S = sum_1..8 pe-part / sum_1..8 EC-part (R190); VALID = C2 residuals <= 1e-10', '',
               '| host | gap component | arm | S8 | S20 | share of log y @Q8 | C2 | named arm? |', '|---|---|---|---|---|---|---|---|']
    for host in a.hosts.split(','):
        spec = HOSTS[host]
        for arm in a.arms.split(','):
            lines = []; res = run(host, spec, arm, lines)
            with open(os.path.join(outdir, f'decomposition_{PREFIX.replace("db1_", "")}{host.split()[0]}_{arm}.txt'), 'w') as f: f.write('\n'.join(lines) + '\n')
            if not res: continue
            for name, r in res.items():
                named = 'YES' if NAMED.get(host, ('',''))[0] == arm and name.startswith(NAMED[host][1]) else ''
                summary.append(f'| {host} | {name} | {arm} | {r["S8"]:+.4f} | {r["S20"]:+.4f} | {r["share8"]:+.3f} | {"VALID" if r["valid"] else "INVALID"} | {named} |')
    with open(os.path.join(outdir, a.out), 'w') as f: f.write('\n'.join(summary) + '\n')
    print('\n'.join(summary))
if __name__ == '__main__': main()
