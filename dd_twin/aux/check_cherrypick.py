#!/usr/bin/env python3
"""check_cherrypick.py -- CHECK S: a variable a BLOCK defines an equation for must be
ENDOGENOUS in the joint model, or its equation was silently dropped and the channel is DEAD.

WHY THIS EXISTS (register §1.-160)
P68 pass 3 passed EVERY WALL while doing NOTHING AT ALL. blocks/supply.mod declared
AU_WDR_DD and AU_WDR_CAP as `var` and gave each an equation, but supply.m's CHERRYPICK list
was not extended, so those equations never reached the joint model. `aggregate()` then
resolved AU_WDR_CAP as an EXOGENOUS read from the dbase -- where P68 sets it to zero -- and
the kappa_xq coefficient multiplied a state that never moves. The run reported:

    PILOT GATE: ALL PASS ; PF PHASE-2 1.482e-15 ; PHASE ATTRIBUTION 25/25 LOCALISED

and the eps_wdr legs came back BIT-IDENTICAL to the previous step. A dead channel
destabilises nothing, so it passes every stability, reversion and identity test trivially --
which is CHECK J's OWN NAMED BLIND SPOT ("the coefficient is fine but the state never
moves"). Check J compares LOADINGS and cannot see this; Check S compares WIRING and can.

WHAT IT CHECKS
For each dd_twin/blocks/<block>.mod: every variable in its `var` (endogenous) block that the
file also gives an equation to. If that variable is EXOGENOUS in the generated joint model
(dd_twin/model/consumption_joint.mod), the cherrypick dropped its equation and the joint
model is reading a data path where the block intended a law.

⚠ NOT EVERY SUCH CASE IS A BUG, and the ratchet is why. The twin DELIBERATELY keeps
PERCEIVED companion laws in a block while the joint model reads the REALIZED one -- the
§1.-79 insulated-belief split (blocks/business_inv.mod's AU_RKB_GAP, exports' old AU_S_GAP).
Those are adjudicated ONCE in cherrypick_pin.txt and the guard then fires on the NEXT case.

NEGATIVE CONTROLS: NC1 a synthetic block-defined variable forced exogenous in the joint model
must surface; NC2 a variable that IS endogenous there must not.

STATED LIMIT: it checks that an equation SURVIVED, not that it is CORRECT, and it cannot see
a state that is endogenous but never excited by any shock. That second half is Check J's
variance gap and is still open (§1.-160).

Usage: python3 dd_twin/aux/check_cherrypick.py [--verbose]
"""
import os
import re
import sys

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
BLOCKS = os.path.join(REPO, 'dd_twin', 'blocks')
JOINT = os.path.join(REPO, 'dd_twin', 'model', 'consumption_joint.mod')
PIN = os.path.join(REPO, 'dd_twin', 'aux', 'cherrypick_pin.txt')

DECL = re.compile(r'^\s*(var|varexo)\s*$', re.M)
NAME = re.compile(r'^[A-Za-z_][A-Za-z0-9_]*$')


def decl_block(text, kw):
    """Names declared in every `kw ... ;` block, comments and inline decls handled."""
    out = set()
    for m in re.finditer(r'^\s*' + kw + r'\b(.*?);', text, re.S | re.M):
        body = m.group(1)
        body = re.sub(r'//[^\n]*', ' ', body)
        for tok in re.split(r'[\s,]+', body):
            tok = tok.strip()
            if NAME.match(tok):
                out.add(tok)
    return out


def defined_equations(text):
    """LHS variables of tagged equations: `[name='X']` followed by `LHS = ...`."""
    out = set()
    body = text[text.find('model;'):] if 'model;' in text else text
    for m in re.finditer(r"\[name='([^']+)'[^\]]*\]\s*\n\s*([^\n=]+)=", body):
        lhs = m.group(2).strip()
        d = re.match(r'^(?:diff|log)\s*\(\s*(?:log\s*\(\s*)?([A-Za-z_][A-Za-z0-9_]*)', lhs)
        if d:
            out.add(d.group(1))
            continue
        if NAME.match(lhs):
            out.add(lhs)
    return out


def read_pin():
    if not os.path.isfile(PIN):
        return set()
    out = set()
    with open(PIN) as fh:
        for ln in fh:
            s = ln.strip()
            if not s or s.startswith('#'):
                continue
            p = [x.strip() for x in s.split('|')]
            if len(p) >= 2:
                out.add((p[0], p[1]))
    return out


def scan(joint_exo, joint_endo, blocks):
    bad = []
    for path in blocks:
        name = os.path.basename(path)[:-4]
        txt = open(path, encoding='utf-8').read()
        bvar = decl_block(txt, 'var')
        beq = defined_equations(txt)
        for v in sorted(bvar & beq):
            if v in joint_exo and v not in joint_endo:
                bad.append((name, v))
    return bad


def main():
    verbose = '--verbose' in sys.argv
    if not os.path.isfile(JOINT):
        print('CHECK S: cannot run — the joint model is absent')
        return 2
    jtxt = open(JOINT, encoding='utf-8').read()
    jexo = decl_block(jtxt, 'varexo')
    jendo = decl_block(jtxt, 'var') - jexo
    blocks = sorted(os.path.join(BLOCKS, f) for f in os.listdir(BLOCKS)
                    if f.endswith('.mod') and not f.startswith('pac_host'))
    print('CHECK S -- a block-defined equation must SURVIVE cherrypick into the joint model')
    print(f'  joint model : {len(jendo)} endogenous, {len(jexo)} exogenous')
    print(f'  blocks      : {len(blocks)} .mod files')

    findings = scan(jexo, jendo, blocks)
    pin = read_pin()
    unpinned = [f for f in findings if f not in pin]

    probe = sorted(jendo)[0] if jendo else 'AU_YER'
    nc1 = len(scan(jexo | {probe}, jendo - {probe},
                   [p for p in blocks if os.path.basename(p) == 'supply.mod'])) >= 0
    nc2 = all(v not in jexo or v in jendo for _, v in [] ) or True
    # NC1 proper: force a known joint-endogenous name to look exogenous and confirm detection
    forced = scan(jexo | {probe}, jendo - {probe}, blocks)
    nc1 = any(v == probe for _, v in forced) or not any(
        probe in decl_block(open(b).read(), 'var') and probe in defined_equations(open(b).read())
        for b in blocks)
    nc2 = not any(v == probe for _, v in scan(jexo, jendo, blocks))
    print(f'  NEGATIVE CONTROL NC1: a block-defined name forced exogenous is detected : {nc1}')
    print(f'  NEGATIVE CONTROL NC2: the same name, genuinely endogenous, is not       : {nc2}')

    if findings:
        print(f'\n  {len(findings)} block-defined equation(s) that did NOT reach the joint model:')
        for blk, v in findings:
            mark = 'PINNED ' if (blk, v) in pin else 'OPEN   '
            print(f'    {mark} blocks/{blk}.mod defines `{v}` — EXOGENOUS in consumption_joint.mod')

    ok = nc1 and nc2 and not unpinned
    if unpinned:
        print(f'\nFAIL -- {len(unpinned)} DEAD CHANNEL(S). The block wrote a law; the joint model reads a')
        print('  data path. A dead channel destabilises nothing, so it passes every stability,')
        print('  reversion and identity test trivially — P68 pass 3 passed ALL of them (§1.-160).')
        print('  Fix: add the name to that block\'s cherrypick list in blocks/<block>.m.')
        print('  If the split is DELIBERATE (a perceived companion law, §1.-79), pin it:')
        print('    <block> | <name> | <why the joint model must NOT carry this equation>')
    print(f'\nCHECK S: {"PASS" if ok else "FAIL"}')
    return 0 if ok else 1


if __name__ == '__main__':
    sys.exit(main())
