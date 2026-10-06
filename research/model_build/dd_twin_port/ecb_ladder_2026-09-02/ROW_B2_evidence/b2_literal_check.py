"""b2_literal_check.py -- ROW B2 control C1: the re-point is a PURE NAME SUBSTITUTION.

For AU_PV_YH (consumption.mod) and AU_PV_U (wages.mod), read the equation at git HEAD and in the working tree, evaluate
both (linear, b1_check.coeffs), and require: every eleven BELIEF slot now reads AU_BS_<X> with EXACTLY HEAD's coefficient
on AU_<X>; the REALISED terms (AU_YH_RATIO, AU_DPCOM, AU_PI_M) unchanged; no live belief-slot name left; nothing else.
    python3 research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_B2_evidence/b2_literal_check.py [--joint] [--negative] [--only AU_PV_YH]
--joint reads dd_twin/model/consumption_joint.mod (HEAD vs working) instead of the block files -- what is simulated.
--negative plants one slot left LIVE (AU_BS_U_GAP -> AU_U_GAP in AU_PV_U) and requires the check to report it.
"""
import re, subprocess, sys
sys.path.insert(0, 'research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_B1_evidence')
from b1_check import coeffs  # noqa: E402

BELIEF = ['AU_YHAT_NM', 'AU_U_GAP', 'AU_YHAT_DW_GAP', 'AU_QM_GAP', 'AU_YHAT_US', 'AU_YHAT_NMK_GAP', 'AU_G_GAP',
          'AU_I_GAP', 'AU_PI_GAP', 'AU_S_GAP_LAG', 'AU_S_GAP']
REALISED = {'AU_PV_YH': {'AU_YH_RATIO', 'AU_DPCOM'}, 'AU_PV_U': {'AU_PI_M', 'AU_DPCOM'}}


def eq(text, name):
    m = re.search(r"name='%s'\]\s*\n\s*%s\s*=(.*?);" % (name, name), re.sub(r'//[^\n]*', '', text), re.S)
    return m.group(1)


def base(r):
    return r[:-4] if r.endswith('(-1)') else r


def check(name, old_txt, new_txt, label):
    _, co = coeffs(eq(old_txt, name), {'au_pi_ss': 0.625})
    _, cn = coeffs(eq(new_txt, name), {'au_pi_ss': 0.625})
    bad = []
    for r, c in co.items():
        b = base(r)
        want = r if b not in BELIEF else r.replace(b, 'AU_BS_' + b[3:])
        if cn.get(want) != c:
            bad.append(f'{r} -> {want}: HEAD {c!r}, now {cn.get(want)!r}')
    extra = [r for r in cn if base(r) not in {base(x) if base(x) not in BELIEF else 'AU_BS_' + base(x)[3:] for x in co}]
    live_left = [r for r in cn if base(r) in BELIEF]
    ok = not bad and not extra and not live_left
    nb = sum(1 for r in co if base(r) in BELIEF); nr = sum(1 for r in co if base(r) in REALISED[name])
    print(f'  {label} {name}: {len(co)} terms at HEAD ({nb} belief slots, {nr} realised) ; re-pointed exactly: '
          f'{"YES" if ok else "NO"}' + (f' ; differ {bad}' if bad else '') + (f' ; extra {extra}' if extra else '')
          + (f' ; LIVE belief slot left {live_left}' if live_left else ''))
    return 0 if ok else 1


def main():
    joint = '--joint' in sys.argv
    files = ([('dd_twin/model/consumption_joint.mod', 'AU_PV_YH'), ('dd_twin/model/consumption_joint.mod', 'AU_PV_U')]
             if joint else [('dd_twin/blocks/consumption.mod', 'AU_PV_YH'), ('dd_twin/blocks/wages.mod', 'AU_PV_U')])
    fails = 0
    only = sys.argv[sys.argv.index('--only') + 1] if '--only' in sys.argv else None   # ROW B2a: one literal
    print('B2 LITERAL CHECK (' + ('aggregated joint model' if joint else 'block files') + ', HEAD vs working tree'
          + (f', {only} only' if only else '') + '):')
    for f, n in files:
        if only and n != only:
            # the literal NOT re-pointed must be byte-identical to HEAD's (its equation text, comments stripped)
            old = subprocess.check_output(['git', 'show', 'HEAD:' + f], text=True)
            same = eq(old, n) == eq(open(f).read(), n)
            print(f'  C1 {n}: NOT re-pointed by this row -- equation identical to HEAD: {"YES" if same else "NO"}')
            fails += 0 if same else 1
            continue
        old = subprocess.check_output(['git', 'show', 'HEAD:' + f], text=True)
        fails += check(n, old, open(f).read(), 'C1')
    if '--negative' in sys.argv:
        f, n = files[1]
        old = subprocess.check_output(['git', 'show', 'HEAD:' + f], text=True)
        planted = open(f).read().replace('(AU_BS_U_GAP(-1)/100)', '(AU_U_GAP(-1)/100)', 1)
        r = check(n, old, planted, 'NEGATIVE (one slot left LIVE)')
        print('  NEGATIVE CONTROL: ' + ('FIRED (as it must)' if r else '⛔ DID NOT FIRE'))
        fails += 0 if r else 1
    print('B2 LITERAL CHECK: ' + ('PASS' if fails == 0 else f'FAIL ({fails})'))
    return 1 if fails else 0


if __name__ == '__main__':
    sys.exit(main())
