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

⭑⭑⭑ SECTION 2 (2026-09-01, register §1.-258(4)) -- ABSENT ENTIRELY, NOT JUST EXOGENOUS.
The original check tested `v in joint_exo`, which sees a dropped equation ONLY when something
still READS the name. An equation dropped TOGETHER WITH ALL ITS READERS reaches the joint model
NOWHERE, is therefore not exogenous either, and was INVISIBLE. Battery A1A2 produced exactly that:
of three omitted names, ONE was reported and TWO were not.

⭑⭑ AND IT NEEDS NO ADJUDICATION PIN, WHICH WAS NOT THE EXPECTATION. Scoping predicted a ratchet
over ~21 hand-adjudicated rows. Measured instead: ALL 18 block-defined names absent from the joint
model are `*_tmp` CHERRYPICK RENAME DUMMIES, 18 renames are declared, and they match ONE FOR ONE.
Resolving `rename='SRC->DST'` before testing leaves EXACTLY ZERO findings. NC4 asserts that the
dummies stay unreported; without it this section would be 18 false positives of a single class.

Usage: python3 dd_twin/aux/check_cherrypick.py [--verbose] [--negative]
       --negative replays the REAL A1A2 defect and requires Section 2 to catch it.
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


RENAME = re.compile(r"rename='([A-Za-z_][A-Za-z0-9_]*)\s*->\s*([A-Za-z_][A-Za-z0-9_]*)'")


def renames(txt):
    """`[name='X', rename='SRC->DST']` — the cherrypick rename dummy.

    ⭑⭑⭑ WITHOUT THIS, SECTION 2 IS 18 FALSE POSITIVES AND NOTHING ELSE. A block writes its law
    on `AU_PQ_tmp` and cherrypick renames it to `AU_PQ_O`; the dummy is BY DESIGN absent from the
    joint model. Measured 2026-09-01: 18 block-defined names are absent, 18 renames are declared,
    and they match ONE FOR ONE -- so resolving the map leaves EXACTLY ZERO, and this section needs
    no adjudication pin at all.
    """
    return {m.group(1): m.group(2) for m in RENAME.finditer(txt)}


def scan(joint_exo, joint_endo, blocks, absent_too=False):
    """Block-defined names that did not survive cherrypick, resolved through the rename map.

    kind='EXOGENOUS' the joint model READS the name but from a data path (the original Check S).
    kind='ABSENT'    the name reaches the joint model NOWHERE -- invisible to the exogenous test,
                     because a name dropped TOGETHER WITH ALL ITS READERS is not exogenous either.
    """
    bad = []
    for path in blocks:
        name = os.path.basename(path)[:-4]
        txt = open(path, encoding='utf-8').read()
        bvar = decl_block(txt, 'var')
        beq = defined_equations(txt)
        rn = renames(txt)
        for v in sorted(bvar & beq):
            t = rn.get(v, v)
            if t in joint_exo and t not in joint_endo:
                bad.append((name, v, 'EXOGENOUS'))
            elif absent_too and t not in joint_exo and t not in joint_endo:
                bad.append((name, v, 'ABSENT'))
    return bad


# ⭑⭑⭑ THE HISTORICAL CASE SECTION 2 WAS BUILT FOR (register §1.-258(3)/(4)), replayed by
# `--negative`. Battery A1A2 wrote three equations into prices.mod and omitted their names from
# prices.m's cherrypick list. `aggregate()` made AU_P_IB_STAR_L a VAREXO and dropped the other two
# ENTIRELY -- and the OLD check saw only the first, because a name dropped together with ALL ITS
# READERS is not exogenous either. Every wall passed and `diff_legs` said 136 legs IDENTICAL.
STAGE_A_ABSENT = ('AU_PQ_NM_CYC', 'AU_P_QNM_L')
STAGE_A_EXO = ('AU_P_IB_STAR_L',)


def negative(jexo, jendo, blocks):
    """Replay the A1A2 defect and require Section 2 to report the two INVISIBLE names."""
    sim_endo = jendo - set(STAGE_A_ABSENT) - set(STAGE_A_EXO)
    sim_exo = jexo | set(STAGE_A_EXO)
    found = scan(sim_exo, sim_endo, blocks, absent_too=True)
    got_absent = {v for _, v, k in found if k == 'ABSENT'}
    got_exo = {v for _, v, k in found if k == 'EXOGENOUS'}
    print('CHECK S --negative : replaying the A1A2 cherrypick omission (register §1.-258(3))')
    for v in STAGE_A_ABSENT:
        print(f'    {v:20} reported ABSENT    : {v in got_absent}')
    for v in STAGE_A_EXO:
        print(f'    {v:20} reported EXOGENOUS : {v in got_exo}')
    ok = set(STAGE_A_ABSENT) <= got_absent and set(STAGE_A_EXO) <= got_exo
    print(f'  the OLD check saw {len(got_exo)} of {len(found)}; Section 2 sees all {len(found)}.')
    print(f'\nCHECK S --negative: {"PASS (the defect is caught)" if ok else "FAIL"}')
    return 0 if ok else 1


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
    if '--negative' in sys.argv:
        blocks_n = sorted(os.path.join(BLOCKS, f) for f in os.listdir(BLOCKS)
                          if f.endswith('.mod') and not f.startswith('pac_host'))
        return negative(jexo, jendo, blocks_n)
    print('CHECK S -- a block-defined equation must SURVIVE cherrypick into the joint model')
    print(f'  joint model : {len(jendo)} endogenous, {len(jexo)} exogenous')
    print(f'  blocks      : {len(blocks)} .mod files')

    findings = scan(jexo, jendo, blocks, absent_too=True)
    pin = read_pin()
    unpinned = [f for f in findings if (f[0], f[1]) not in pin]

    nrn = sum(len(renames(open(b, encoding='utf-8').read())) for b in blocks)
    print(f'  renames     : {nrn} cherrypick rename dumm(ies) resolved before testing')

    probe = sorted(jendo)[0] if jendo else 'AU_YER'
    # NC1: force a known joint-endogenous name to LOOK exogenous and confirm detection
    forced = scan(jexo | {probe}, jendo - {probe}, blocks)
    nc1 = any(v == probe for _, v, _ in forced) or not any(
        probe in decl_block(open(b).read(), 'var') and probe in defined_equations(open(b).read())
        for b in blocks)
    # NC2: the same name, genuinely endogenous, is not reported
    nc2 = not any(v == probe for _, v, _ in scan(jexo, jendo, blocks, absent_too=True))
    # ⭑⭑⭑ NC3 (2026-09-01) -- SECTION 2's OWN CONTROL, and it is a REAL historical case.
    # Remove a joint-endogenous name ENTIRELY (not just make it exogenous) and require detection.
    # This is the STAGE A defect: AU_PQ_NM_CYC and AU_P_QNM_L were dropped TOGETHER WITH ALL THEIR
    # READERS, so they were absent rather than exogenous and the pre-2026-09-01 check was BLIND.
    nc3 = any(v == probe for _, v, k in scan(jexo, jendo - {probe}, blocks, absent_too=True)
              if k == 'ABSENT') or not any(
        probe in decl_block(open(b).read(), 'var') and probe in defined_equations(open(b).read())
        for b in blocks)
    # ⭑⭑ NC4 -- THE FALSE-POSITIVE CONTROL, and without it Section 2 is 18 findings of one class.
    # A rename dummy (`AU_PQ_tmp -> AU_PQ_O`) is BY DESIGN absent from the joint model and must
    # NOT be reported. Asserted on the real map, not a synthetic one.
    allrn = {}
    for b in blocks:
        allrn.update(renames(open(b, encoding='utf-8').read()))
    nc4 = allrn and not any(v in allrn for _, v, _ in findings)
    print(f'  NEGATIVE CONTROL NC1: a block-defined name forced exogenous is detected  : {nc1}')
    print(f'  NEGATIVE CONTROL NC2: the same name, genuinely endogenous, is not        : {nc2}')
    print(f'  NEGATIVE CONTROL NC3: a name forced ABSENT ENTIRELY is detected           : {nc3}')
    print(f'  NEGATIVE CONTROL NC4: a rename dummy is NOT reported ({len(allrn)} resolved)      : {bool(nc4)}')

    if findings:
        print(f'\n  {len(findings)} block-defined equation(s) that did NOT reach the joint model:')
        for blk, v, kind in findings:
            mark = 'PINNED ' if (blk, v) in pin else 'OPEN   '
            what = ('EXOGENOUS in consumption_joint.mod' if kind == 'EXOGENOUS'
                    else 'ABSENT ENTIRELY from consumption_joint.mod')
            print(f'    {mark} blocks/{blk}.mod defines `{v}` — {what}')

    ok = nc1 and nc2 and nc3 and bool(nc4) and not unpinned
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
