#!/usr/bin/env python3
"""oe2_theta.py -- PROGRAMME OB, ROW OE2.T (register 1.-1238; specs/OE2_SPEC.md sections 3, 4 'Theta', 6 'Arithmetic'). READS ONLY.

The FEER coefficient by Marshall-Lerner at internal balance (blocks/feer_theta.m:7-18), on the LIVE values:
    theta = w_x*s_nr*b_wdr / (w_x*s_nr*gamma_xnr - w_m*(g_ne*pt_ne + g_e*pt_e)),   s_nr = 1 - au_w_x_res - au_w_x_ag_val,
b_wdr = au_xnr_wdr, gamma_xnr = au_xnr_gamma, g_ne / g_e = au_gamma_m_ne_w / au_gamma_m_e_w (negative), pt_ne = 1 - au_pmne_w and pt_e = 1: the live
energy import deflator is an IDENTITY on the A$ fuel price (consumption_joint.mod AU_PI_M_E; prices.m ROW DF (1b)), and au_pme_w is read by no live
equation. Its delta-method standard error treats the three regressions (exports E1/E4, imports I2/I3, pass-through T2) as independent (disclosed);
inside the import regression the covariance of the two slopes is used.

Prints, always, the three labelled lines of spec section 6:
    THETA reference = 0.5894640047  feer_theta.m's own formula at the frozen reference's elasticities (auspac/ported/model_object.json): the CALIBRATED value
    THETA rvt4      = 0.67477...    CONTROL, NOT THE LIVE THETA: RVT4's formula, energy pass-through at au_pme_w (0.8)
    THETA live      = 0.67195...    every input live, energy pass-through 1 (the no-elasticity-moves set)
then, with --estimates, one line per candidate set (none, X, M, P and their unions) with theta, the denominator, the delta-method s.e., the t against
0.5894640047 and the derivatives.

Usage (repo root or anywhere; paths are absolute or self-located):
    python3 oe2_theta.py [--estimates <OE2_P1_estimates.txt>] [--root <tree root, default the repo this file sits in>]
Importable: theta_of(inputs) and live_inputs(root) are used by oe2_devset.py.
"""
import argparse, json, math, os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, *(['..'] * 7)))      # tools -> OE2 -> build -> programme -> programmes -> model_build -> research -> repo
REF_THETA = 0.5894640047284505                                  # asserted below against feer_theta.m's formula on the ported object, never trusted


def params(path):
    return {p['name']: p['value'] for p in json.load(open(path))['param']}


def live_inputs(root=REPO):
    P = params(os.path.join(root, 'auspac', 'aux', 'auspac_model_object.json'))
    return dict(w_x=P['au_w_x'], w_m=P['au_w_m'], s_nr=1 - P['au_w_x_res'] - P['au_w_x_ag_val'], b_wdr=P['au_xnr_wdr'], gx=P['au_xnr_gamma'],
                g_ne=P['au_gamma_m_ne_w'], g_e=P['au_gamma_m_e_w'], pt_ne=1 - P['au_pmne_w'], pt_e=1.0, pme_w=P['au_pme_w'],
                theta_joint=P['au_theta_feer'])


def theta_of(I):
    """theta, denominator and the partial derivatives at the inputs I (dict as live_inputs returns)."""
    A = I['w_x'] * I['s_nr'] * I['b_wdr']
    den = I['w_x'] * I['s_nr'] * I['gx'] - I['w_m'] * (I['g_ne'] * I['pt_ne'] + I['g_e'] * I['pt_e'])
    th = A / den
    d = {'gx': -A * I['w_x'] * I['s_nr'] / den ** 2, 'g_ne': A * I['w_m'] * I['pt_ne'] / den ** 2, 'g_e': A * I['w_m'] * I['pt_e'] / den ** 2,
         'pt_ne': A * I['w_m'] * I['g_ne'] / den ** 2}
    return th, den, d


def reference_theta(root=REPO):
    """blocks/feer_theta.m's own formula, verbatim, on the frozen reference's compiled values (no fuel-share lookup: financial.m passes pprod)."""
    p = params(os.path.join(root, 'auspac', 'ported', 'model_object.json'))
    x = (1 - p['w_x_res'] - p['w_x_ag']) * p['beta_x'] + p['w_x_ag']
    den = p['w_x'] * p['gamma_x'] - p['w_m'] * (p['w_m_ne'] * p['gamma_m_pne'] * (1 - p['beta0_pm']) + p['w_m_e'] * p['gamma_m_pe'] * p['beta0_pm_e'])
    assert den > 0, 'feer_theta: denominator not positive'
    return p['w_x'] * x / den


def read_estimates(path):
    E, SC = {}, {}
    lines = open(path).read().splitlines()
    assert lines and lines[-1].strip() == 'OE2 PROBE: DONE', f'{path}: the last line is not "OE2 PROBE: DONE" -- an incomplete artefact is not a measurement'
    for ln in lines:
        if ln.startswith('SELFCHECK '):
            k, v = ln[len('SELFCHECK '):].split(':', 1); SC[k.strip()] = v.strip()
        elif ' = ' in ln and not ln.startswith('#'):
            k, v = ln.split(' = ', 1)
            try:
                E[k.strip()] = float(v)
            except ValueError:
                E[k.strip()] = v.strip()
    return E, SC


PART_KEYS = {'X': ('E1', ('E4_gamma', 'E4_gamma_se')), 'P': ('T1', ('T2_b', 'T2_b_se'))}


def part_void(E, SC, part, m_form=None):
    """None if the part's estimates exist and its self-check PASSED, else the reason (fix round 2026-12-03, build finding 2: spec K1, a part whose
    self-check fails yields NO CANDIDATE; it must not stop the row, whose D3 is unconditional)."""
    if part == 'M':
        sc, keys = 'I1', tuple(f'{p}{m_form or "s"}_{k}' for p, k in (('I2', 'bne'), ('I2', 'be'), ('I2', 'bne_se'), ('I2', 'be_se'), ('I2', 'cov_ne_e'),
                                                                     ('I3', 'bc'), ('I3', 'bc_se'))) + ('rec_au_wm_ne',)
    else:
        sc, keys = PART_KEYS[part]
    if SC.get(sc) != 'PASS':
        return f'self-check {sc} {SC.get(sc, "ABSENT")}'
    miss = [k for k in keys if k not in E]
    return f'keys absent: {",".join(miss)}' if miss else None


def set_inputs(I0, E, moves, m_form=None, m_comp=False):
    """The inputs and their standard errors for a candidate set. moves: a subset of {'X','M','P'}. m_form 's' or 'c'; m_comp the composite slope."""
    I = dict(I0); se = {'gx': E['E1_gamma_se'], 'g_ne': 0.0, 'g_e': 0.0, 'pt_ne': 0.0}; cov_ne_e = 0.0; comp = None
    if 'X' in moves:
        I['gx'] = E['E4_gamma']; se['gx'] = E['E4_gamma_se']
    if 'M' in moves:
        f = m_form
        if m_comp:
            w = E['rec_au_wm_ne']; b = E[f'I3{f}_bc']; I['g_ne'] = b * w; I['g_e'] = b * (1 - w); comp = (w, E[f'I3{f}_bc_se'])
        else:
            I['g_ne'] = E[f'I2{f}_bne']; I['g_e'] = E[f'I2{f}_be']; se['g_ne'] = E[f'I2{f}_bne_se']; se['g_e'] = E[f'I2{f}_be_se']; cov_ne_e = E[f'I2{f}_cov_ne_e']
    if 'P' in moves:
        I['pt_ne'] = E['T2_b']; se['pt_ne'] = E['T2_b_se']
    th, den, d = theta_of(I)
    var = (d['gx'] * se['gx']) ** 2 + (d['pt_ne'] * se['pt_ne']) ** 2
    if comp:
        w, sb = comp; var += ((d['g_ne'] * w + d['g_e'] * (1 - w)) * sb) ** 2
    else:
        var += (d['g_ne'] * se['g_ne']) ** 2 + (d['g_e'] * se['g_e']) ** 2 + 2 * d['g_ne'] * d['g_e'] * cov_ne_e
    s = math.sqrt(var)
    return dict(theta=th, den=den, se=s, t=(th - REF_THETA) / s if s > 0 else float('nan'), d=d, inputs=I)


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('--estimates'); ap.add_argument('--root', default=REPO)
    a = ap.parse_args()
    ref = reference_theta(a.root)
    assert abs(ref - REF_THETA) < 1e-12, f'the reference theta from feer_theta.m\'s formula is {ref!r}, not {REF_THETA!r}: the reference inputs moved'
    I = live_inputs(a.root)
    print(f'THETA reference = {ref:.10f}   feer_theta.m\'s own formula at the frozen reference\'s elasticities (auspac/ported/model_object.json): the CALIBRATED value; the joint carries {I["theta_joint"]:.10f}')
    Ir = dict(I); Ir['pt_e'] = I['pme_w']; tr, dr, _ = theta_of(Ir)
    print(f'THETA rvt4      = {tr:.10f}   CONTROL, NOT THE LIVE THETA: RVT4\'s formula, energy pass-through at au_pme_w = {I["pme_w"]} (a parameter no live equation reads); denominator {dr:.6f}')
    tl, dl, dd = theta_of(I)
    print(f'THETA live      = {tl:.10f}   every input live, energy pass-through 1 (the no-elasticity-moves set); denominator {dl:.6f}; live - rvt4 = {tl - tr:+.6f}')
    print('derivatives at the live point: ' + ', '.join(f'd theta/d {k} {v:+.4f}' for k, v in dd.items()))
    assert dl > 0 and 0.1 < tl < 3, 'K8: feer_theta\'s asserts fail at the live point'
    if not a.estimates:
        print('(no --estimates: the standard errors need the probe)'); return
    E, SC = read_estimates(a.estimates)
    for nm in ('E1', 'I1', 'T1'):
        print(f'SELFCHECK {nm}: {SC.get(nm, "ABSENT")}')
    sets = [('none', set())]
    for mv in (('X',), ('M',), ('P',), ('X', 'M'), ('X', 'P'), ('M', 'P'), ('X', 'M', 'P')):
        sets.append(('+'.join(mv), set(mv)))
    if 'E1_gamma_se' not in E:
        raise SystemExit('OE2 THETA: STOP -- the estimates file carries no E1_gamma_se (written before every self-check): not this probe\'s output')
    forms = ['s'] + (['c'] if 'I2c_bne' in E else [])
    for name, mv in sets:
        for f in (forms if 'M' in mv else [None]):
            void = [f'{p} ({why})' for p in sorted(mv) for why in [part_void(E, SC, p, f)] if why]
            if void:   # K1: no candidate from a void part; the set is skipped, never a KeyError (the no-elasticity-moves set never is)
                lab = name + (f' (imports form {f})' if 'M' in mv else '')
                print(f'SET {lab:<44s} VOID: {"; ".join(void)} -- no candidate (K1)')
                continue
            for comp in ((False, True) if 'M' in mv else (False,)):
                r = set_inputs(I, E, mv, f, comp)
                lab = name + (f' (imports form {f}{", composite" if comp else ", two slopes"})' if 'M' in mv else '')
                k8 = 'K8 PASS' if (r['den'] > 0 and 0.1 < r['theta'] < 3) else 'K8 FAIL'
                print(f'SET {lab:<44s} theta {r["theta"]:.6f}  denominator {r["den"]:.6f}  delta-method s.e. {r["se"]:.4f}  t against {REF_THETA:.10f}: {r["t"]:+.2f}  {k8}')
    print('OE2 THETA: DONE')


if __name__ == '__main__':
    main()
