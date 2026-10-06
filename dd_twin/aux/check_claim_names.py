#!/usr/bin/env python3
"""check_claim_names.py -- CHECK R: a MODEL-STATE CLAIM in a rule or ruling must name a
variable or parameter that actually EXISTS in the compiled model.

WHY THIS EXISTS (register §1.-158; the third instance in one session)
CLAUDE.md's doctrine is that the register is authoritative for VERDICTS, never for VALUES or
MODEL STATE. Check T enforces the twin side of that for dd_twin/*.m|.mod comments. Nothing
enforced it for the RULE and RULING documents under research/, and three separate decisions
were built on model-state claims that were false:

  * ledger C-3 (§1.-142(4))  -- asserted "production's exogenous pibar_au"; pibar_au is
                                ENDOGENOUS, and the licence it justified stood for weeks.
  * P65 (§1.-157)            -- the staged rule mapped alpha_s_uip onto the twin's long-rate
                                gap; pv_i_uip is a BELIEF-VAR PV, a different object. Four
                                walls failed, including a ruled SIGN.
  * P67A (§1.-158)           -- §1.-149 attributed nine DEFECTs to a belief state
                                `b_pibar_au` that DOES NOT EXIST (grep count 0), and R4's
                                whole ordering argument inherited it.

Each was cheap to check and expensive to miss. This guard checks them mechanically.

WHAT IT CHECKS
Every backtick-quoted identifier in the scanned documents that LOOKS like a model name (it
matches one of the naming families below) must exist in dd_twin/ported/model_object.json (endo,
exo or param) or dd_twin/aux/twin_model_object.json. Families are deliberately narrow, because
prose is prose: `b_*` / `pv_*` / `h_pac_*` / `AU_*` / `res_*` / `eps_*` and the production
Greek-parameter families (alpha_/beta_/gamma_/kappa_/lambda_/rho_/sigma_/theta_/chi_/psi_/
delta_/omega_/phi_/mu_/tau_/nu_). A name that matches nothing is IGNORED, not guessed at.

⛔ WHAT IT DOES NOT DO: it does not judge whether a claim is TRUE -- only whether the object it
names exists. `pv_i_uip` exists and was still mis-mapped at P65, so this guard would NOT have
caught that one. It would have caught C-3's and P67A's. Stated plainly because a guard that is
sold as more than it is becomes the next false premise.

RATCHET: claim_names_pin.txt carries an adjudicated verdict per (file, name) -- a name that is
deliberately hypothetical, proposed, or quoted as historically-false is pinned once.

NEGATIVE CONTROLS: NC1 a synthetic doc naming `b_pibar_au` must FAIL (the case it was built
for); NC2 a synthetic doc naming a real state (`b_pi_au_gap`) must PASS.

Usage: python3 dd_twin/aux/check_claim_names.py [--verbose]
"""
import json
import os
import re
import sys

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
PROD = os.path.join(REPO, 'dd_twin', 'ported', 'model_object.json')
TWIN = os.path.join(REPO, 'dd_twin', 'aux', 'twin_model_object.json')
PIN = os.path.join(REPO, 'dd_twin', 'aux', 'claim_names_pin.txt')
SCAN_DIRS = [os.path.join(REPO, 'research', 'model_build/dd_twin_port/dd_twin_irf_replication_2026-08-24')]

GREEK = r'alpha|beta|gamma|kappa|lambda|rho|sigma|theta|chi|psi|delta|omega|phi|mu|tau|nu'
FAMILIES = re.compile(
    r'^(b_[a-z0-9_]+|pv_[a-z0-9_]+|h_pac_[a-z0-9_]+|AU_[A-Z0-9_]+|res_[A-Za-z0-9_]+'
    r'|eps_[a-z0-9_]+|(?:' + GREEK + r')_[a-z0-9_]+)$')
TICKED = re.compile(r'`([A-Za-z_][A-Za-z0-9_]*)`')


def load_names(path):
    if not os.path.isfile(path):
        return set()
    with open(path) as fh:
        o = json.load(fh)
    out = set()
    for k in ('endo', 'exo', 'param', 'aux'):
        for e in o.get(k, []) or []:
            if isinstance(e, dict) and 'name' in e:
                out.add(e['name'])
            elif isinstance(e, str):
                out.add(e)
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


def scan(known, docs):
    bad = []
    for path in docs:
        rel = os.path.relpath(path, REPO)
        try:
            txt = open(path, encoding='utf-8').read()
        except Exception:
            continue
        seen = set()
        for m in TICKED.finditer(txt):
            nm = m.group(1)
            if nm in seen or nm in known:
                continue
            if not FAMILIES.match(nm):
                continue
            seen.add(nm)
            line = txt[:m.start()].count('\n') + 1
            bad.append((rel, nm, line))
    return bad


def main():
    known = load_names(PROD) | load_names(TWIN)
    if not known:
        print('CHECK R: cannot run — no model object found')
        return 2
    docs = []
    for d in SCAN_DIRS:
        if not os.path.isdir(d):
            continue
        for f in sorted(os.listdir(d)):
            if f.endswith('.md'):
                docs.append(os.path.join(d, f))
    print('CHECK R -- a model-state claim in a rule or ruling must name an object that EXISTS')
    print(f'  known names : {len(known)} (production + twin compiled objects)')
    print(f'  documents   : {len(docs)} rule/ruling/findings .md under research/')

    findings = scan(known, docs)
    pin = read_pin()
    unpinned = [f for f in findings if (f[0], f[1]) not in pin]

    # negative controls
    import tempfile
    with tempfile.TemporaryDirectory() as td:
        p1 = os.path.join(td, 'nc1.md'); open(p1, 'w').write('the state `b_pibar_au` anticipates')
        p2 = os.path.join(td, 'nc2.md'); open(p2, 'w').write('the state `b_pi_au_gap` exists')
        nc1 = len(scan(known, [p1])) == 1
        nc2 = len(scan(known, [p2])) == 0
    print(f'  NEGATIVE CONTROL NC1: a doc naming `b_pibar_au` FAILS (the §1.-158 case) : {nc1}')
    print(f'  NEGATIVE CONTROL NC2: a doc naming the real `b_pi_au_gap` passes        : {nc2}')

    if findings:
        print(f'\n  {len(findings)} model-shaped name(s) in prose that exist in NEITHER compiled object:')
        for rel, nm, line in findings:
            mark = 'PINNED ' if (rel, nm) in pin else 'OPEN   '
            print(f'    {mark} {rel}:{line}  `{nm}`')

    ok = nc1 and nc2 and not unpinned
    if unpinned:
        print(f'\nFAIL -- {len(unpinned)} unadjudicated name(s). A decision built on an object that does')
        print('  not exist is the §1.-142(4) / §1.-157 / §1.-158 failure, three times over.')
        print('  ⛔ STATED LIMIT: this checks EXISTENCE, not correctness. P65 mis-mapped `pv_i_uip`,')
        print('  which DOES exist — this guard would not have caught it, and says so.')
        print('  pin line format:   <relpath> | <name> | <why it is deliberate>')
    if not (nc1 and nc2):
        print('\nFAIL -- a negative control did not fire; the guard cannot be trusted.')
    print(f'\nCHECK R: {"PASS" if ok else "FAIL"}')
    return 0 if ok else 1


if __name__ == '__main__':
    sys.exit(main())
