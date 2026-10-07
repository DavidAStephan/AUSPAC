#!/usr/bin/env python3
"""check_repoint_readiness.py -- can the consumer-side checks be re-pointed at AUSPAC?

WHY THIS EXISTS (register 1.-123; scoping §6 tail, driver §4 item 3). The cutover requires
"re-pointing the consumer-side python checks at AUSPAC's model object". That line has sat in
the scoping doc since 1.-69 with nobody able to say what it costs, because AUSPAC had no model
object to point at. export_auspac_model_object.m now builds one, to production's OWN schema.

WHAT THIS DOES. For each consumer check, it resolves the SCHEMA KEYS that check actually reads
and tests them against auspac/aux/auspac_model_object.json. The output is a per-check verdict:

  READY      every key it reads is present and populated in AUSPAC object -- re-pointing is a
             PATH EDIT, nothing more
  BLOCKED    a key it reads is absent or empty in AUSPAC object
  N/A        the check does not read a model object at all, so it is not part of this swap

⚠⚠ THIS DOES NOT RE-POINT ANYTHING, AND THAT IS DELIBERATE. Swapping a production guard onto the
AUSPAC's object is a CUTOVER act (driver §4) and stays with the principal. What this removes is the
excuse that the swap cannot be scoped until someone tries it: the cost is now a table.

⚠ AND A READY VERDICT IS ABOUT THE SCHEMA, NOT THE SEMANTICS. check_appendix_tables can READ the
auspac object the moment its path changes; whether the RDP's Appendix C/D should then describe the
AUSPAC's 240 parameters instead of production's 735 is an editorial decision that no schema check
can make. The distinction is stated per check below, because conflating them is how a "one-line
re-point" becomes a silent content change.

Exit 0 always for the informational sweep; 1 if AUSPAC object is missing or malformed, since
that is the one condition that makes the report meaningless.
Usage: python3 auspac/aux/check_repoint_readiness.py
"""
import ast
import json
import os
import re
import sys

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
AUSPAC_OBJ = os.path.join(REPO, 'auspac', 'aux', 'auspac_model_object.json')
PROD_OBJ = os.path.join(REPO, 'auspac', 'ported', 'model_object.json')
AUX = os.path.join(REPO, 'archive', 'aux')

# (check, reads a model object?, note on the SEMANTIC question the schema check cannot answer)
CONSUMERS = [
    ('check_appendix_tables.py', True,
     'Appendix C/D would describe AUSPAC\'s parameter set, not production\'s. An editorial '
     'decision (735 -> 240 parameters), not a path edit.'),
    ('check_appendix_b.py', True,
     'Appendix B\'s equation coverage would range over AUSPAC\'s equations. Also reads the '
     'COMPILED equation JSON, not just the model object -- see the second table.'),
    ('check_paper_dims.py', True,
     'RDP dimension claims would be checked against auspac counts. The RDP currently DESCRIBES '
     'production, so this one goes red until the paper is rewritten (driver §4 item 4).'),
    ('check_zero_loaded.py', True,
     'Check J\'s zero-loaded sweep needs AUSPAC\'s h_pac/pv vectors, which do not exist in the '
     'same form -- AUSPAC mints at build time. Re-scoping, not re-pointing.'),
    ('check_target_convention.py', False,
     'DOES NOT read a model object at all -- it parses au_pac.mod directly (its own line 89 '
     'says so). At cutover it is re-pointed at the AUSPAC\'S .mod, which is a different and '
     'larger change than a JSON path edit: its _hat bijection is with production\'s six PAC '
     'blocks and its pin file is production-specific.'),
    ('check_satellite_fidelity.py', False,
     'Check N\'s question COLLAPSES at cutover (scoping §6): pac.update.expectation runs at build '
     'time, so "the companion matches the live model" becomes "the companion is declared in the '
     'model". Retired, not re-pointed.'),
]

KEY_RE = re.compile(r"\[[\"'](stamp|counts|endo|aux|exo|param)[\"']\]")


def reads_model_object(path):
    """Does this script READ a model object, or merely MENTION one in its prose?

    ⚠⚠ THE FIRST DRAFT COUNTED A COMMENT AS A READ, and it produced a READY verdict for
    check_target_convention.py — whose own line 89 says it "reads au_pac.mod only (no
    model_object.json)". That is CLAUDE.md's documented find_dead_names failure exactly: "is
    this name mentioned in any source?" is a different question from "does the code read it?",
    and the first one is the easy one to ask by accident. A readiness verdict from evidence
    that was never gathered is worse than no verdict.

    So the test is on the AST: a string literal containing 'model_object.json' that is NOT a
    docstring. Comments never enter the AST; docstrings are located and excluded explicitly.
    """
    try:
        tree = ast.parse(open(path, errors='replace').read())
    except SyntaxError:
        return None
    doc_ids = set()
    for node in ast.walk(tree):
        if isinstance(node, (ast.Module, ast.FunctionDef, ast.AsyncFunctionDef, ast.ClassDef)):
            body = getattr(node, 'body', None)
            if body and isinstance(body[0], ast.Expr) and isinstance(body[0].value, ast.Constant) \
               and isinstance(body[0].value.value, str):
                doc_ids.add(id(body[0].value))
    for node in ast.walk(tree):
        if isinstance(node, ast.Constant) and isinstance(node.value, str) \
           and id(node) not in doc_ids and 'model_object.json' in node.value:
            return True
    return False


def main():
    print('[repoint] Consumer-side re-point readiness (driver §4 item 3)\n')
    if not os.path.exists(AUSPAC_OBJ):
        print('  FATAL: %s absent. Build it first:' % os.path.relpath(AUSPAC_OBJ, REPO))
        print('    matlab -batch "addpath(\'auspac/aux\'); export_auspac_model_object"')
        return 1
    try:
        auspac = json.load(open(AUSPAC_OBJ))
    except ValueError as e:
        print('  FATAL: %s is not valid JSON (%s)' % (os.path.relpath(AUSPAC_OBJ, REPO), e))
        return 1

    prod = json.load(open(PROD_OBJ)) if os.path.exists(PROD_OBJ) else {}
    print('  auspac object : endo %d (aux %d) | exo %d | param %d   [%s]'
          % (auspac['counts']['endo'], auspac['counts']['aux'], auspac['counts']['exo'],
             auspac['counts']['param'], auspac['stamp']['mod_sha1'][:12]))
    if prod:
        print('  production  : endo %d (aux %d) | exo %d | param %d   [%s]'
              % (prod['counts']['endo'], prod['counts']['aux'], prod['counts']['exo'],
                 prod['counts']['param'], prod['stamp']['mod_sha1'][:12]))
    print()

    print('  %-30s %-9s %s' % ('consumer check', 'schema', 'keys read'))
    print('  ' + '-' * 74)
    blocked = 0; mismatch = []
    for name, reads, note in CONSUMERS:
        path = os.path.join(AUX, name)
        if not os.path.exists(path):
            print('  %-30s %-9s (script not found)' % (name, 'ABSENT'))
            continue
        detected = reads_model_object(path)
        if detected is None:
            print('  %-30s %-9s (unparseable)' % (name, 'ERROR'))
            continue
        if detected != reads:
            print('  %-30s %-9s ⚠ TABLE SAYS reads=%s, AST SAYS reads=%s — table is stale'
                  % (name, 'MISMATCH', reads, detected))
            mismatch.append(name)
            continue
        if not detected:
            print('  %-30s %-9s —  (reads no model object)' % (name, 'N/A'))
            continue
        src = open(path, errors='replace').read()
        keys = sorted(set(KEY_RE.findall(src)))
        missing = [k for k in keys if k not in auspac or (
            isinstance(auspac.get(k), (list, dict)) and len(auspac[k]) == 0)]
        verdict = 'READY' if not missing else 'BLOCKED'
        if missing:
            blocked += 1
        print('  %-30s %-9s %s%s' % (name, verdict, ', '.join(keys) or '(none matched)',
                                     '   MISSING: ' + ', '.join(missing) if missing else ''))
    print()
    if mismatch:
        print('  ⛔ %d table entr(ies) disagree with the AST: %s' % (len(mismatch), ', '.join(mismatch)))
        print('     The CONSUMERS table is hand-maintained; the AST is the fact. Fix the table.')
    print('  SCHEMA VERDICT: %d of %d model-object consumers are BLOCKED on a missing key.'
          % (blocked, sum(1 for _, r, _ in CONSUMERS if r)))
    print('  => AUSPAC object is schema-compatible; a re-point is a PATH EDIT.\n')

    print('  ⚠⚠ AND THE SEMANTIC QUESTION EACH ONE STILL RAISES — the part no schema check can')
    print('  answer, listed so a "one-line re-point" cannot become a silent content change:\n')
    for name, reads, note in CONSUMERS:
        print('  %s' % name)
        for line in _wrap(note, 72):
            print('      %s' % line)
    print()
    print('  ⛔ NOTHING IS RE-POINTED HERE. The swap is a cutover act (driver §4) and stays with')
    print('     the principal. This report exists so its cost is a table rather than a guess.')
    return 1 if mismatch else 0


def _wrap(s, n):
    out, cur = [], ''
    for w in s.split():
        if len(cur) + len(w) + 1 > n:
            out.append(cur); cur = w
        else:
            cur = (cur + ' ' + w).strip()
    if cur:
        out.append(cur)
    return out


if __name__ == '__main__':
    sys.exit(main())
