#!/usr/bin/env python3
"""apply_CHECKX_S2.py -- GUARD FIX for the principal (PROMPT_NEXT_SESSION workstream 7; register 1.-634's finding).

Two blind spots in Check X S2 (declared-but-unread names in the hand-written auspac/blocks/*.mod):
 (1) a parameter's own PLACEHOLDER ASSIGNMENT (`au_w_m = 0.23;`) counted as a use, so a parameter whose last equation
     reader was removed still passed as live -- how a dead au_w_m in financial.mod passed during NL6-C1b;
 (2) found while testing (1): the block files carry `;` inside `//` comments within their declaration lists, so S2's
     `^parameters\\b(.*?);` stopped at the first commented `;`. Every name after it was never collected as DECLARED
     (763 of 1882), and its declaration line then counted as a use.
The fix answers Dynare's question exactly: comments are stripped BEFORE any statement is located; a declared name is USED
if it appears in the model block or in any non-assignment statement (pac_model, var_model, shocks, ...), or on the
right-hand side of the assignment of a parameter that is itself used (closed transitively). A parameter's own assignment
LHS is never liveness.

Direction: STRICTER. Measured on the tree at L155A: 0 of 1119 -> 38 of 1882 declared names:
  exports.mod        au_g_c au_g_g au_g_ib au_g_ih au_gamma_x au_x_qm_sr au_x_wdr_eff au_x_xdd
  fiscal.mod         au_g_c au_g_ib au_kappa_nfa au_spread_dep
  financial.mod      au_s_coe_ss
  mining.mod         au_g_y
  supply.mod         au_n_xag
  *_design2.mod      beta_i beta_i_belief lambda_i in six mint blocks (18); rho_ibm_aux (business_inv_m_design2);
                     a_ib_CIT a_ib_pi a_ib_u a_ib_y (business_inv_nm_design2)
These are NL7-F1 retirement candidates; this script deletes none of them.

Edits (each anchor asserted exactly once; a sentinel refuses a second run):
  check_auspac_structure.py   module-level s2_strip() and s2_used(); S2 reads through both; NC4 calls the SAME path (it
                            re-implemented it before); a new NC4b re-creates the au_w_m case on a text copy of
                            financial.mod and must report it
  auspac_structure_pin.txt    S2:count n=0 -> n=38 with the list: a principal's re-pin (the pin is a ratchet)
Then runs Check X with --controls and exits non-zero unless NC4b is True and Check X PASSES.
Run from the repo root:  python3 research/model_build/programmes/nonlinear_scope_2026-09-26/apply_CHECKX_S2.py"""
import pathlib, subprocess, sys
ROOT = pathlib.Path(__file__).resolve().parents[2]; AUX = ROOT / 'auspac' / 'aux'
SENT = 'S2 placeholder-assignment fix (workstream 7, 2026-09-26)'


def edit(p, pairs):
    t = p.read_text()
    if SENT in t:
        sys.exit(f'apply_CHECKX_S2: {p.name} already carries the sentinel')
    for old, new, what in pairs:
        n = t.count(old)
        if n != 1:
            sys.exit(f'apply_CHECKX_S2: {p.name}: anchor for {what} found {n} times, expected 1')
        t = t.replace(old, new)
    p.write_text(t)
    print(f'apply_CHECKX_S2: edited {p.name} ({len(pairs)} anchors)')


HELPERS = r'''

def s2_strip(src):
    """X-S2: remove // and /* */ comments and @# directives BEFORE any statement is located
    (@@SENT@@). A `;` inside a comment in a declaration list ended the statement early and hid
    763 declared names from S2."""
    return re.sub(r"@#.*", "", re.sub(r"/\*.*?\*/", "", re.sub(r"//.*", "", src), flags=re.S))


def s2_used(bsrc):
    """X-S2's liveness set for one block file (@@SENT@@).
    A name is USED if it appears in the model block, in any non-assignment statement outside it
    (pac_model, var_model, shocks, ...), or on the right of the assignment of a parameter that is
    itself used, closed transitively. A parameter's own assignment LHS is NEVER a use: counting it
    let a declared-and-assigned au_w_m with no equation reader pass (register 1.-634)."""
    bsrc = s2_strip(bsrc)
    pars = set()
    for m in re.finditer(r"^parameters\b(.*?);", bsrc, re.S | re.M):
        pars |= {t for t in re.split(r"[\s,]+", m.group(1)) if t and t[0].isalpha()}
    body = bsrc
    for m in re.finditer(r"^(var|varexo|parameters)\b(.*?);", bsrc, re.S | re.M):
        body = body.replace(m.group(0), " ")
    keep, asg = [], {}
    for part in re.split(r"(^model\b[^;]*;.*?^end\s*;)", body, flags=re.S | re.M):
        if re.match(r"model\b", part):
            keep.append(part)
            continue
        for stm in part.split(";"):
            m = re.match(r"\s*([A-Za-z_][A-Za-z0-9_]*)\s*=(?!=)(.*)$", stm, re.S)
            if m and m.group(1) in pars:
                asg.setdefault(m.group(1), set()).update(re.findall(r"\b[A-Za-z_][A-Za-z0-9_]*\b", m.group(2)))
            else:
                keep.append(stm)
    used = set(re.findall(r"\b[A-Za-z_][A-Za-z0-9_]*\b", " ".join(keep)))
    grew = True
    while grew:
        grew = False
        for lhs, rhs in asg.items():
            if lhs in used and not rhs <= used:
                used |= rhs
                grew = True
    return used
'''.replace('@@SENT@@', SENT)

OLD_S2_BODY = '''        body = bsrc
        for m in re.finditer(r"^(var|varexo|parameters)\\b(.*?);", bsrc, re.S | re.M):
            body = body.replace(m.group(0), " ")
        body = re.sub(r"//.*", "", body)                    # comments are NOT liveness
        body = re.sub(r"@#.*", "", body)                    # nor preprocessor directives
        used = set(re.findall(r"\\b[A-Za-z_][A-Za-z0-9_]*\\b", body))'''
OLD_NC4_BODY = '''        pbody = probe
        for m in re.finditer(r"^(var|varexo|parameters)\\b(.*?);", probe, re.S | re.M):
            pbody = pbody.replace(m.group(0), " ")
        pbody = re.sub(r"//.*", "", pbody)
        pbody = re.sub(r"@#.*", "", pbody)
        pused = set(re.findall(r"\\b[A-Za-z_][A-Za-z0-9_]*\\b", pbody))'''
OLD_NC4_PRINT = '''              f"reported : {'au_synthetic_dead_param' in pnames and 'au_synthetic_dead_param' not in pused}")'''
NC4B = OLD_NC4_PRINT + '''
        # NC4b (''' + SENT + '''): the au_w_m case. Remove financial.mod's only equation read of
        # au_w_m on a TEXT COPY; its declaration and placeholder assignment remain, and S2 must now
        # report it (the pre-fix rule counted the assignment and passed it).
        fin = open(os.path.join(BLK, "financial.mod")).read()
        fin2 = fin.replace("au_w_m*(AU_M_O", "(AU_M_O", 1)
        nc4b = fin2 != fin and "au_w_m" in s2_used(fin) and "au_w_m" not in s2_used(fin2)
        print(f"  NC4b a parameter left with ONLY its declaration and placeholder assignment is "
              f"reported (the au_w_m case, register 1.-634) : {nc4b}")'''

edit(AUX / 'check_auspac_structure.py', [
    ('''def refs(rhs):
    return set(re.findall(r"\\bAU_[A-Z0-9_]+\\b", rhs))
''', '''def refs(rhs):
    return set(re.findall(r"\\bAU_[A-Z0-9_]+\\b", rhs))
''' + HELPERS, 'helpers'),
    ('''        bsrc = open(os.path.join(BLK, f)).read()''',
     '''        bsrc = s2_strip(open(os.path.join(BLK, f)).read())   # ''' + SENT, 'S2 read'),
    (OLD_S2_BODY, '''        used = s2_used(bsrc)''', 'S2 liveness'),
    (OLD_NC4_BODY, '''        pused = s2_used(probe)                              # the SAME path S2 runs''', 'NC4 path'),
    (OLD_NC4_PRINT, NC4B, 'NC4b'),
])

edit(AUX / 'auspac_structure_pin.txt', [
    ('S2:count | EXPECTED | n=0 of 927 declared names across 19 hand-written block files; NC4 proves the path can fail.',
     '# ⭑ ' + SENT + ': the n=0 above had two blind spots -- a parameter\'s own placeholder\n'
     '#   assignment counted as a use, and a `;` inside a // comment ended a declaration list early (763 of 1882\n'
     '#   declared names were never collected). Re-measured: 38 of 1882 declared names are declared and assigned with\n'
     '#   no equation reader in their block -- exports.mod au_g_c au_g_g au_g_ib au_g_ih au_gamma_x au_x_qm_sr\n'
     '#   au_x_wdr_eff au_x_xdd; fiscal.mod au_g_c au_g_ib au_kappa_nfa au_spread_dep; financial.mod au_s_coe_ss;\n'
     '#   mining.mod au_g_y; supply.mod au_n_xag; beta_i beta_i_belief lambda_i in the six *_design2.mod mint blocks;\n'
     '#   business_inv_m_design2 rho_ibm_aux; business_inv_nm_design2 a_ib_CIT a_ib_pi a_ib_u a_ib_y.\n'
     '#   NL7-F1 retirement candidates. Re-pinned by the principal; NC4b proves the fixed path reports the au_w_m case.\n'
     'S2:count | EXPECTED | n=38 of 1882 declared names across 19 hand-written block files (re-pinned, ' + SENT
     + '); NC4 and NC4b prove the path can fail.',
     'S2 pin'),
])

r = subprocess.run([sys.executable, str(AUX / 'check_auspac_structure.py'), '--controls'], capture_output=True, text=True, cwd=ROOT)
out = r.stdout
for ln in out.splitlines():
    if 'swept' in ln and 'block' in ln or 'UNREAD' in ln or ('ratchet' in ln and 'S2' in ln) or 'NC4' in ln or 'CHECK X' in ln:
        print(ln[:220])
ok = ('(the au_w_m case, register 1.-634) : True' in out and 'NC4 a synthetic declared-but-unread parameter injected into a '
      'REAL block is reported : True' in out and out.rstrip().splitlines()[-1].startswith('CHECK X: PASS'))
if not ok:
    sys.exit('apply_CHECKX_S2: Check X did not PASS with NC4 and NC4b True after the edit -- inspect before committing')
print('apply_CHECKX_S2: DONE -- Check X PASS, NC4 and NC4b True')
