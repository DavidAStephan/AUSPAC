#!/usr/bin/env python3
"""check_frozen_states.py -- CHECK F: a belief state the LIVE MODEL CANNOT MOVE.

⭑⭑⭑ WHY THIS EXISTS, and it is a gap two sessions walked past.
Check B asks "does the twin's h EQUAL production's h?". It does NOT ask "can the twin MOVE the
states that h multiplies?". Those are different claims -- the PRESENT-vs-REPRODUCED distinction
(register 1.-173) one level up -- and nothing read the second one. Measured 2026-08-27:
`pQ_nm` REPRODUCES 95.13 % of production's belief vector and **14.04 % of it is carried by
states that are `varexo` in the joint model**; `ih` reproduces 99.98 % with 11.71 % frozen.

⛔ A FROZEN STATE CONTRIBUTES **EXACTLY 0.000e+00** TO ANY IRF. That is measured, not argued:
dd_twin/probes/m4a_hprobe.m recorded max|shocked - unshocked| = 0.000e+00 over the varexo core
states in ALL ELEVEN of its variants. A shock cannot move them, so their h cancels in the
difference exactly, however faithfully it was minted.

⭑ THIS IS PRODUCTION'S CHECK J, ONE LEVEL UP. Check J catches "the channel is wired and its
coefficient is zero". Check F catches "the coefficient is RIGHT and the state cannot move".
Both are ways to ship a channel that transmits nothing while every stability gate stays green.

⚠⚠ STATED LIMIT, and it is the same one Check J carries: AN |h| SHARE IS NOT A VARIANCE
CONTRIBUTION. This guard says "this much weight cannot move", NOT "this much of the IRF is
wrong". A frozen state with a large share may still matter little if it would barely have moved.

RATCHET, NOT THRESHOLD. frozen_states_pin.txt carries an EXPECTED/OPEN verdict per state, each
naming the milestone that owns it, and pins the worst per-block inert share. The guard fails on
the NEXT frozen state, or on a share that RISES -- never by restating the known ones.

    python3 dd_twin/aux/check_frozen_states.py
    python3 dd_twin/aux/check_frozen_states.py --negative   # must FAIL: a LIVE state faked frozen
"""
import json, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
G = lambda *p: os.path.join(ROOT, *p)
NEG = '--negative' in sys.argv
PIN = G('dd_twin', 'aux', 'frozen_states_pin.txt')
SHARE_TOL = 0.005   # the pin is stated to 2 dp; enforce the ratchet at that precision

# twin core state -> production state name in the h_pac_* literals. Reuses Check B's own map so
# the two instruments cannot disagree about what a state IS.
sys.path.insert(0, G('dd_twin', 'aux'))
from check_belief_fidelity import STATE as CHECKB_STATE   # noqa: E402

BLOCKS = ['c', 'ih', 'ib_nm', 'n_nm', 'pQ_nm', 'ib_m']
# production carries s_gap(-2) as a SECOND LAG of s_gap, not as a variable: its literal is
# h_pac_*_var_s_gap_lag_lag_1. The twin's AU_S_GAP_LAG is that object.
HNAME = {'s_gap_lag': 's_gap_lag_lag_1'}


def core_states():
    decl = open(G('dd_twin', 'blocks', 'belief_core_decl.inc')).read()
    body = re.search(r'\bvar\b(.*?);', decl, re.S).group(1)
    return [m.group(1) for m in re.finditer(r'^(AU_\w+)', body, re.M)]


def joint_liveness():
    body = re.sub(r'//[^\n]*', '', open(G('dd_twin', 'model', 'consumption_joint.mod')).read())
    var, exo = set(), set()
    for m in re.finditer(r'^\s*(var|varexo)\b(.*?);', body, re.S | re.M):
        (var if m.group(1) == 'var' else exo).update(re.findall(r'[A-Za-z_]\w*', m.group(2)))
    has_eq = {s for s in var | exo if re.search(r'^\s*' + s + r'\s*=', body, re.M)}
    return var, exo, has_eq


def read_pin():
    v, shares = {}, {}
    if not os.path.exists(PIN):
        return v, shares
    for L in open(PIN):
        L = L.split('#')[0].strip()
        if not L:
            continue
        p = [x.strip() for x in L.split('|')]
        if p[0] == 'SHARE' and len(p) >= 3:
            shares[p[1]] = float(p[2])
        elif len(p) >= 3:
            v[p[1]] = (p[0], p[2])
    return v, shares


def main():
    par = {p['name']: p['value'] for p in json.load(open(G('dynare', 'aux', 'model_object.json')))['param']}
    var, exo, has_eq = joint_liveness()
    states = core_states()

    frozen = []
    for s in states:
        live = (s in var) and (s in has_eq)
        # ⭑⭑⭑ M5 STEP E: REPOINTED FROM AU_Y_GAP TO AU_YHAT_NM. The core state was renamed,
        # so this control would have named a state that is no longer in core_states() and
        # would have SILENTLY STOPPED FIRING -- a control that cannot fail is worse than no
        # control (driver §6 trap 9). DECISION_RULE_M5E.md P6 is the positive test of it.
        if NEG and s == 'AU_YHAT_NM':    # the negative control: fake the busiest LIVE state frozen
            live = False
        if not live:
            frozen.append(s)

    verdicts, pinned_shares = read_pin()
    ok = True
    print("dd-twin CHECK F -- the FROZEN-BELIEF-STATE guard (production's Check J, one level up)")
    if NEG:
        print("  ⚠ NEGATIVE CONTROL MODE: AU_YHAT_NM -- ENDOGENOUS and the busiest state in every")
        print("    vector -- is forced frozen in memory. THIS MUST FAIL.")
    print(f"  core declares {len(states)} state(s); {len(frozen)} are NOT endogenous in the joint model\n")

    print("  F1 EVERY FROZEN STATE NEEDS A VERDICT (EXPECTED names its milestone; OPEN is a debt)")
    for s in frozen:
        vd, why = verdicts.get(s, (None, ''))
        if vd is None:
            ok = False
            print(f"    ✗ {s:18} UNADJUDICATED -- add a line to frozen_states_pin.txt")
        else:
            mark = ' ' if vd == 'EXPECTED' else '!'
            if vd != 'EXPECTED':
                ok = False
            print(f"    {mark} {s:18} {vd:8} {why[:88]}")
    for s in verdicts:
        if s not in frozen:
            print(f"    ⭑ {s:18} NO LONGER FROZEN -- it went live; prune its pin line")

    print("\n  F2 PRODUCTION'S |h| SHARE THE TWIN CANNOT MOVE (ratchet: monotone DOWNWARD)")
    print(f"    {'block':8} {'sum|h|':>10} {'INERT %':>9}  {'pinned':>8}   carried by")
    worst = {}
    for b in BLOCKS:
        tot = sum(abs(v) for k, v in par.items() if k.startswith(f'h_pac_{b}_var_'))
        if tot == 0:
            continue
        s_in, names = 0.0, []
        for st in frozen:
            pn = CHECKB_STATE.get(st)
            if not pn:
                continue
            key = f"h_pac_{b}_var_{HNAME.get(pn, pn + '_lag_1')}"
            x = abs(par.get(key, 0.0))
            if x > 0:
                s_in += x
                names.append(f"{pn} {100*x/tot:.2f}%")
        pct = 100 * s_in / tot
        worst[b] = pct
        pinv = pinned_shares.get(b)
        flag = ' '
        # ⚠ THE RATCHET IS ENFORCED AT THE PIN'S OWN PRECISION, and the first version of this
        # guard was not: it pinned 2-dp values and compared at full precision, so a share that
        # had NOT risen failed on the 3rd decimal. A guard that fails on its own rounding
        # trains you to ignore it. The pin states 2 dp, so a rise smaller than HALF THE LAST
        # PRINTED DIGIT is not a rise. Caught by running it, 2026-08-27.
        if pinv is not None and pct > pinv + SHARE_TOL:
            ok = False
            flag = '✗'
        print(f"  {flag} {b:8} {tot:10.5f} {pct:8.2f}% {('' if pinv is None else f'{pinv:7.2f}%'):>9}   "
              + (", ".join(names) if names else "-"))

    print("\n  ⚠ STATED LIMIT: an |h| SHARE IS NOT A VARIANCE CONTRIBUTION. This says 'this weight")
    print("    cannot move', NOT 'this much of the IRF is wrong'. Check J's own limit, inherited.")

    print("\n  NEGATIVE CONTROL (must behave as stated)")
    print(f"    NC1 a state with a var declaration but NO equation counts as FROZEN : "
          f"{bool(exo) and all(s not in has_eq for s in frozen)}")

    print()
    if NEG:
        print("CHECK F NEGATIVE CONTROL: " + ("⛔ DID NOT FAIL -- the guard is worthless" if ok
                                              else "✅ FAILED as required"))
        return 0 if not ok else 1
    print("CHECK F: " + ("PASS" if ok else "FAIL"))
    return 0 if ok else 1


if __name__ == '__main__':
    sys.exit(main())
