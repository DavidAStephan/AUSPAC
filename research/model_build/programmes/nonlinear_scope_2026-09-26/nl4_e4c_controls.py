#!/usr/bin/env python3
"""nl4_e4c_controls.py -- ROW NL4-E4c: NEG-LOCK (SPEC_NL4-E4c_AMENDMENT.md §3 item 4) and C-LIVE
(§3 item 5), both MATLAB-free. Run AFTER a battery has rebuilt model/consumption_joint*.mod with
the new AU_IV_L law (dynare('consumption_joint', ...) regenerates it from blocks/supply.mod, the
same event nl4_e4a_controls.m's own C-LIVE piece waits for -- this script reads the TEXT the battery
already produced, so it needs no Dynare/MATLAB session of its own).

NEG-LOCK (the lockstep's negative, §3 item 4): imports dd_twin/aux/check_identity_histories.py's
own parse_mod/translate/make_env/load_dbase (never re-implemented) and evaluates the NEW joint
AU_IV_L equation on evidence_E4c/pre/dbase_updated.mat -- the FROZEN pre-row history, which
satisfies the OLD law (AU_IV_GAP*exp(AU_YSTAR_L) + AU_BUF_M), not the new one. It MUST breach:
old-law-history minus new-law-formula equals exactly -IV_STOCK(-1)*(e^{Y*}-e^{Y*(-1)}), the same
cross term E0 computed as H, so the max residual here must equal H to 1e-9 relative. If it does
NOT breach, either the pre-row dbase already carries the new law (stale snapshot) or the joint's
AU_IV_L text was not actually rebuilt from the new blocks/supply.mod -- both are STOPs.

C-LIVE (order-independent token counts on the compiled joint's own `[name='AU_IV_L']`/
`[blockname='',name='AU_IV_L']` equation line -- Dynare's aggregation reorders operands, F3(c)'s
lesson, so counting substrings rather than matching the source string verbatim is deliberate):
A5's counts (AU_IV_GAP 0x; AU_IV_STOCK(-1) 1x; AU_YSTAR_L(-1) 1x; AU_IV_STOCK 2x; exp( 2x; AU_BUF_M
1x) PLUS, outside that one line, AU_IV_GAP must still be read on >= 2 OTHER model lines (it keeps
its other readers -- AU_YHAT_DOM, AU_Q_DIV_L -- spec sec0 "AU_IV_GAP keeps readers").

Usage:
  python3 nl4_e4c_controls.py [--dd-root <dd_twin dir>] [--joint <path to a consumption_joint*.mod>]
                              [--dbase <path to the frozen pre-row dbase_updated.mat>]
Defaults: --dd-root resolves like the apply script (parents[2]/dd_twin unless overridden);
--joint defaults to <dd-root>/model/consumption_joint.mod; --dbase defaults to
<repo>/research/model_build/programmes/nonlinear_scope_2026-09-26/evidence_E4c/pre/dbase_updated.mat.
Exit 0 = both controls PASS/fired as required; 1 = a STOP."""
import argparse
import importlib.util
import pathlib
import re
import sys

import numpy as np

SENT = 'ROW NL4-E4c'


def load_check_h(dd_root):
    p = dd_root / 'aux' / 'check_identity_histories.py'
    if not p.is_file():
        sys.exit(f'nl4_e4c_controls: {p} not found -- cannot import parse_mod/translate/evaluate')
    spec = importlib.util.spec_from_file_location('check_identity_histories', str(p))
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


def fin(x):
    return np.nan_to_num(x, nan=0.0)


def compute_h(db, T):
    """The SAME formula E0 (apply_NL4E4c.py) computes: max_t |fin(IV_STOCK(t-1))*(e^{Y*(t)} -
    e^{Y*(t-1)})| over quarters where both Y* values are finite -- recomputed here independently
    (raw numpy, not translate/eval) so NEG-LOCK's "max residual = H to 1e-9 relative" has something
    to compare against."""
    IVS, YS = db['AU_IV_STOCK'], db['AU_YSTAR_L']
    IVSlag = fin(np.concatenate(([np.nan], IVS[:-1])))
    YSlag = np.concatenate(([np.nan], YS[:-1]))
    both_fin = np.isfinite(YS) & np.isfinite(YSlag)
    wedge = IVSlag * (np.exp(YS) - np.exp(YSlag))
    return float(np.max(np.abs(wedge[both_fin])))


def neg_lock(cih, joint_path, dbase_path):
    endo, exo, params, pv, eqs = cih.parse_mod(str(joint_path))
    iv_eqs = [e for e in eqs if e[0] == 'AU_IV_L']
    if not iv_eqs:
        sys.exit(f'nl4_e4c_controls: NEG-LOCK: no [name=\'AU_IV_L\'] equation found in {joint_path}')
    db, T, init = cih.load_dbase(str(dbase_path))
    ev, noeval = cih.evaluate(db, T, iv_eqs, pv)
    if noeval:
        sys.exit(f'nl4_e4c_controls: NEG-LOCK: AU_IV_L not evaluable against {dbase_path}: {noeval}')
    if not ev:
        sys.exit('nl4_e4c_controls: NEG-LOCK: evaluate() returned nothing for AU_IV_L '
                  '-- res_ term present? (unexpected, this equation carries no residual)')
    resid = ev[0]['max']
    scale = ev[0]['scale']
    wall = cih.wall_of(scale)
    H = compute_h(db, T)
    rel = abs(resid - H) / max(H, 1e-300)
    breach = resid > wall
    print(f'nl4_e4c_controls: NEG-LOCK: max residual (old-row history vs NEW joint AU_IV_L law) '
          f'= {resid:.6e} (Check H wall {wall:.6e}) -- breach: {breach}')
    print(f'nl4_e4c_controls: NEG-LOCK: independently recomputed H = {H:.6e}; '
          f'|residual - H|/H = {rel:.3e} (bar 1e-9)')
    ok = breach and rel <= 1e-9
    if not breach:
        print('nl4_e4c_controls: NEG-LOCK STOP: the NEW law does NOT breach Check H''s wall against the '
              'PRE-ROW dbase -- either the dbase already carries the new law (stale snapshot) or the '
              'joint text was not actually rebuilt from the new blocks/supply.mod')
    elif rel > 1e-9:
        print(f'nl4_e4c_controls: NEG-LOCK STOP: max residual {resid:.6e} does not equal H {H:.6e} to '
              f'1e-9 relative (got {rel:.3e})')
    else:
        print('nl4_e4c_controls: NEG-LOCK PASS: breaches as required, max residual == H to 1e-9 relative')
    return ok


def c_live(joint_text):
    m = re.search(r"\[(?:blockname='',)?name='AU_IV_L'\](.*?;)", joint_text, re.S)
    if not m:
        print('nl4_e4c_controls: C-LIVE STOP: [name=\'AU_IV_L\'] equation not found')
        return False
    eq = m.group(1)
    counts = {
        'AU_IV_GAP': (eq.count('AU_IV_GAP'), 0),
        'AU_IV_STOCK(-1)': (eq.count('AU_IV_STOCK(-1)'), 1),
        'AU_YSTAR_L(-1)': (eq.count('AU_YSTAR_L(-1)'), 1),
        'AU_IV_STOCK': (eq.count('AU_IV_STOCK'), 2),
        'exp(': (eq.count('exp('), 2),
        'AU_BUF_M': (eq.count('AU_BUF_M'), 1),
    }
    bad = {k: v for k, v in counts.items() if v[0] != v[1]}
    ok1 = not bad
    for k, (got, exp) in counts.items():
        print(f'nl4_e4c_controls: C-LIVE token {k!r}: {got}x (expect {exp}x)')
    if not ok1:
        print(f'nl4_e4c_controls: C-LIVE STOP on the AU_IV_L line: {bad}')

    # AU_IV_GAP must still be read on >= 2 OTHER model lines (outside this equation's own text).
    outside = joint_text.replace(m.group(0), '', 1)
    other_lines_with_gap = [ln for ln in outside.splitlines() if re.search(r'\bAU_IV_GAP\b', ln)]
    ok2 = len(other_lines_with_gap) >= 2
    print(f'nl4_e4c_controls: C-LIVE: AU_IV_GAP read on {len(other_lines_with_gap)} other model '
          f'line(s) (expect >= 2): {"PASS" if ok2 else "STOP"}')
    return ok1 and ok2


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--dd-root', default=None)
    ap.add_argument('--joint', default=None)
    ap.add_argument('--dbase', default=None)
    a = ap.parse_args()

    dd_root = (pathlib.Path(a.dd_root).resolve() if a.dd_root
               else pathlib.Path(__file__).resolve().parents[2] / 'dd_twin')
    repo = dd_root.parent
    joint_path = pathlib.Path(a.joint).resolve() if a.joint else dd_root / 'model' / 'consumption_joint.mod'
    dbase_path = (pathlib.Path(a.dbase).resolve() if a.dbase else
                  repo / 'research' / 'model_build' / 'programmes' / 'nonlinear_scope_2026-09-26' / 'evidence_E4c' / 'pre' / 'dbase_updated.mat')

    if not joint_path.is_file():
        sys.exit(f'nl4_e4c_controls: {joint_path} not found -- the joint has not been (re)built yet')
    if not dbase_path.is_file():
        sys.exit(f'nl4_e4c_controls: {dbase_path} not found -- run the evidence_E4c/pre/ hand-act snapshot first')

    cih = load_check_h(dd_root)
    joint_text = joint_path.read_text()

    ok_live = c_live(joint_text)
    ok_neg = neg_lock(cih, joint_path, dbase_path)

    print(f'nl4_e4c_controls: C-LIVE {"PASS" if ok_live else "STOP"}; NEG-LOCK {"PASS" if ok_neg else "STOP"}')
    sys.exit(0 if (ok_live and ok_neg) else 1)


if __name__ == '__main__':
    main()
