#!/usr/bin/env python3
"""make_coverage_inventory.py -- GENERATE dd_twin/aux/coverage_inventory.csv, one row per
production equation, from the compiled-build sources. Never hand-maintained.

WHY THIS EXISTS (register §1.-170; workflow research/WORKFLOW_dd_twin_FULL_FIDELITY_PORT.md §4).
The twin's ledger is a LICENCE list -- it records which DIFFERENCES are excused. Under the charter
reset the mandate is to have no differences, so the artefact that is actually needed is a COVERAGE
list: for every equation production carries, does the twin carry it, and if not, what blocks it.
Its absence is why four consecutive sessions inferred the work-list from IRF residuals instead of
reading it off the specification (§1.-166/-167/-168/-169).

WHAT IT DOES NOT DO. It does not decide the twin<->production MAPPING. A name match is a
HYPOTHESIS: production's `ln_c_level` and the twin's `AU_HH_COR` are the same equation and share no
characters, while `pQ_level` and `AU_PQ` look alike and are a CPI-for-VA-deflator substitution
(build_dbase.m:57). So the generator emits a CANDIDATE and reads the ADJUDICATED mapping from
coverage_map_pin.txt; anything unpinned reports UNADJUDICATED and is counted as such. That is the
same generated-plus-pinned shape as every other guard in dd_twin/aux/.

COLUMNS
  eq_name        the [name='...'] tag in au_pac.mod
  line           au_pac.mod line of the equation body -- the citation every later claim must carry
  lhs            left-hand-side variable
  section        nearest preceding banner comment (orientation only, never a verdict)
  in_regime0     TRUE if the equation survives the certified preprocessor build
  liveness       LIVE | REPORTING-ONLY | REGIME-GATED  (mechanical; see below)
  twin_eq        the ADJUDICATED twin counterpart, or ABSENT, or UNADJUDICATED
  relation       PORT (same object, production's coefficients) | SUBST (a DIFFERENT object stands in
                 -- counterpart present, fidelity NOT achieved) | PARTIAL (some terms only) |
                 MINT (production's INSULATED BELIEF VAR, reproduced in belief_core_eqns.inc, which
                 the joint model never cherrypicks -- the mint sees it, the simulated model does not) |
                 DDFORM (the `ll -> dd` rewrite folds production's equation into a named twin one:
                 the QUANTITY is reproduced, the EQUATION is not -- gate G9, 2026-08-27) | ABSENT.
                 ⭑ COVERAGE COUNTS **PORT** ONLY. This column exists because "an equation is present"
                 and "production is reproduced" are different claims, and conflating them is how a
                 22 %-coverage model came to be described as a port (§1.-170).
  twin_candidate the generator's name-normalisation guess -- a hypothesis, never a verdict
  blocker        NONE (every variable it reads already exists in the twin -> PORTABLE NOW)
                 | UPSTREAM:<var,...> | DATA:<series> (from the pin) | REGIME | -- (already ported)
  wave           the PORT ORDER, computed by topological levelling on the reference graph, NOT by
                 judgement: wave 1 = every variable it reads already exists in the twin; wave k = it
                 becomes portable once waves 1..k-1 have landed. `wave 0` = already ported.
                 ⭑ This is the second half of the fix for "we inferred the work-list from IRF
                 residuals" (§1.-166..-169): the order falls out of the graph.
  n_reads        how many declared variables the RHS reads
  reads          those variables

LIVENESS is the transitive test dynare/aux/check_structural_claims.py already implements and the
pre-commit hook already trusts: a variable is DYNAMIC if it appears under a lead/lag operator, or is
read by something dynamic (fixpoint). An equation is REPORTING-ONLY when its LHS reaches no dynamic
variable through the reader graph. ⚠ Production's own comments have been WRONG about this twice
(ln_K_g, and the 2026-07-28 case) -- which is why the algorithm decides and no comment is trusted.
⚠ REPORTING-ONLY is a SORT ORDER, not an exemption: under the charter reset it still ports.
"""
import csv, os, re, sys

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
PROD = os.path.join(REPO, 'dynare', 'au_pac.mod')
TWIN = os.path.join(REPO, 'dd_twin', 'model', 'consumption_joint.mod')
OUT  = os.path.join(REPO, 'dd_twin', 'aux', 'coverage_inventory.csv')
PIN  = os.path.join(REPO, 'dd_twin', 'aux', 'coverage_map_pin.txt')

# the CERTIFIED build's flags -- au_pac.mod:19-58 @#ifndef defaults, verified against
# model_object.json's stamp ("DYN_FLAGS empty => .mod @#ifndef defaults").
FLAGS = dict(REGIME=0, STRONG_TAYLOR=0, OPS=0, COMFX=0, PPPANCHOR=1, PFMODE=0, PF_T=400,
             PVMODE_yh=0, PVMODE_ugap=0, PVMODE_i=0, PVMODE_iuip=0, PVMODE_rlh=0)

# ⚠ MUST NOT require the closing ']' right after the name: the twin tags a renamed target as
# [blockname='',name='AU_HH_TARGET', rename='AU_HH_TARGET_tmp->AU_HH_TARGET']. A first pass did
# require it and SILENTLY MISSED 18 of the twin's 103 equations -- and the 85 it reported was
# published as a "hard bound of <=22 % coverage" in register §1.-170(8) before the miss was found.
# Corrected here and in the record. A parser that drops rows quietly is worse than one that fails.
TAG_RE  = re.compile(r"\[[^\]]*?\bname='([^']+)'")
DECL_RE = re.compile(r'^\s*(?:var|varexo|parameters)\b')
# ⚠ ONLY a delimited banner (// === TITLE === / // --- TITLE ---) counts. A first pass matched any
# capitalised comment line and produced a section column that was WRONG and confident -- one stray
# comment held for 56 equations. `section` is orientation only and must never be a verdict, so a
# blank is correct where the file has no banner. au_pac.mod carries ~11 real banners for 377
# equations, which is itself the honest answer about how sectioned the file is.
BANNER  = re.compile(r'^\s*//\s*(?:={3,}|-{5,})\s*([^=\-][^\n]{6,80}?)\s*(?:={3,}|-{5,})?\s*$')


def strip_comment(s):
    return s.split('//')[0]


def preprocess(lines):
    """Return a bool per line: does it survive the certified @#if build?
    Directive lines themselves are marked False."""
    live, stack = [], []          # stack of (branch_taken_now, any_branch_taken_yet)
    for raw in lines:
        t = raw.strip()
        if t.startswith('@#'):
            d = t[2:].strip()
            if d.startswith(('if ', 'if(')):
                cond = _eval(d[2:])
                stack.append((cond, cond))
            elif d.startswith(('ifndef', 'ifdef')):
                stack.append((True, True))          # defaults already folded into FLAGS
            elif d.startswith('elseif'):
                if stack:
                    _, taken = stack[-1]
                    c = (not taken) and _eval(d[6:])
                    stack[-1] = (c, taken or c)
            elif d.startswith('else'):
                if stack:
                    _, taken = stack[-1]
                    stack[-1] = (not taken, True)
            elif d.startswith('endif'):
                if stack:
                    stack.pop()
            live.append(False)
            continue
        live.append(all(c for c, _ in stack))
    return live


def _eval(expr):
    e = expr.strip().replace('&&', ' and ').replace('||', ' or ').replace('!', ' not ')
    e = e.replace(' not =', ' !=')                  # undo damage to '!='
    try:
        return bool(eval(e, {'__builtins__': {}}, dict(FLAGS)))
    except Exception:
        return True                                  # unknown condition -> assume live, never silently drop


def declared(lines, live):
    """Declared endogenous + exogenous names."""
    names, in_decl = set(), False
    for raw, ok in zip(lines, live):
        code = strip_comment(raw)
        if DECL_RE.match(code):
            in_decl = code.strip().startswith(('var', 'varexo'))
        if in_decl and ok:
            for t in re.findall(r'[A-Za-z_][A-Za-z0-9_]*', re.sub(r'\([^)]*\)', '', code)):
                if t not in ('var', 'varexo', 'parameters', 'log_deflator'):
                    names.add(t)
        if in_decl and ';' in code:
            in_decl = False
    return names


def equations(lines, live, names):
    """[(eq_name, line, lhs, reads set, section)] -- a tag, then the body up to its ';'."""
    eqs, section, in_decl = [], '', False
    i = 0
    while i < len(lines):
        raw = lines[i]
        code = strip_comment(raw)
        b = BANNER.match(raw)
        if b:
            section = b.group(1).strip()
        if DECL_RE.match(code):
            in_decl = True
        if in_decl:
            if ';' in code:
                in_decl = False
            i += 1
            continue
        m = TAG_RE.search(code)
        if m and live[i]:
            body, j = '', i + 1
            while j < len(lines) and j < i + 60:
                c = strip_comment(lines[j])
                if live[j]:
                    body += ' ' + c
                # ⚠ MUST only terminate on a ';' that is LIVE. The six pac_expectation_* equations
                # are tagged BEFORE their `@#if REGIME == 1 ... @#else ... @#endif`, so a first pass
                # stopped at the REGIME==1 branch's ';' -- a DEAD line -- and captured an EMPTY body.
                # They reported `reads 0` and REPORTING-ONLY: the belief layer, the single largest
                # item in the port, silently classified as inert. Found by reading wave 1, not by a
                # test. This is the §1.-170(7) lesson again: read the numbers, not the diff.
                if live[j] and ';' in c:
                    break
                j += 1
            lhs = body.split('=')[0].strip() if '=' in body else ''
            lhs = re.sub(r'^(diff|log)\s*\(\s*|\s*\)\s*$', '', lhs).strip()
            rhs = body.split('=', 1)[1] if '=' in body else body
            reads = {t for t in re.findall(r'[A-Za-z_][A-Za-z0-9_]*', rhs)
                     if t in names and t != lhs}
            eqs.append(dict(name=m.group(1), line=j + 1, lhs=lhs, reads=reads, section=section))
            i = j + 1
            continue
        i += 1
    return eqs


def dynamic_set(lines, live, names):
    """check_structural_claims.py's algorithm: lead/lag seeds, then backward fixpoint."""
    dyn, in_decl = set(), False
    lhs_of = {}
    for raw, ok in zip(lines, live):
        code = strip_comment(raw)
        if DECL_RE.match(code):
            in_decl = True
        if in_decl:
            if ';' in code:
                in_decl = False
            continue
        if not ok:
            continue
        for t in re.findall(r'([A-Za-z_][A-Za-z0-9_]*)\s*\(\s*[-+]\s*\d+\s*\)', code):
            if t in names:
                dyn.add(t)
        if '=' in code and not code.strip().startswith('['):
            lhs = code.split('=')[0].strip()
            lhs = re.sub(r'^(diff|log)\s*\(\s*|\s*\)\s*$', '', lhs).strip()
            if lhs in names:
                lhs_of.setdefault(lhs, set()).update(
                    t for t in re.findall(r'[A-Za-z_][A-Za-z0-9_]*', code.split('=', 1)[1])
                    if t in names)
    changed = True
    while changed:
        changed = False
        for lhs, rhs in lhs_of.items():
            if lhs in dyn:
                for t in rhs:
                    if t not in dyn:
                        dyn.add(t)
                        changed = True
    return dyn


def reaches_dynamic(start, readers, dyn, maxdepth=10):
    seen, frontier = {start}, [start]
    for _ in range(maxdepth):
        nxt = []
        for n in frontier:
            for consumer in readers.get(n, ()):
                if consumer in seen:
                    continue
                seen.add(consumer)
                if consumer in dyn:
                    return True
                nxt.append(consumer)
        frontier = nxt
        if not frontier:
            break
    return False


def norm(n):
    n = n.lower()
    if n.startswith('au_'):
        n = n[3:]
    n = re.sub(r'^(ln_|dln_|diff_|d_)', '', n)
    n = re.sub(r'_(level|lvl|l)$', '', n)
    return n


def read_pin():
    m = {}
    if not os.path.isfile(PIN):
        return m
    for raw in open(PIN):
        if raw.strip().startswith('#') or '|' not in raw:
            continue
        p = [x.strip() for x in raw.split('|')]
        if len(p) >= 2 and p[0]:
            m[p[0]] = dict(twin_eq=p[1], relation=p[2] if len(p) > 2 else '',
                           note=p[3] if len(p) > 3 else '')
    return m


def main():
    pl = open(PROD).read().splitlines()
    plive = preprocess(pl)
    pnames = declared(pl, plive)
    peqs = equations(pl, plive, pnames)
    pdyn = dynamic_set(pl, plive, pnames)

    readers = {}
    for e in peqs:
        for r in e['reads']:
            readers.setdefault(r, set()).add(e['lhs'])

    tl = open(TWIN).read().splitlines()
    tlive = [True] * len(tl)
    tnames = declared(tl, tlive)
    teqs = equations(tl, tlive, tnames)
    tvars = {e['lhs'] for e in teqs} | tnames
    # ⛔⛔ SORTED, AND THAT IS LOAD-BEARING. `tvars` is a SET, so iterating it directly makes
    # this dict comprehension's last-writer-wins NON-DETERMINISTIC whenever two twin names
    # normalise to the same key -- and norm() strips a trailing `_L` (line above), so
    # AU_IAD and AU_IAD_L both normalise to `iad`. The result was a 2-CYCLE: the generator
    # alternated `twin_candidate` between the two on successive runs, which made Check C's
    # S1 ("committed == regenerated") IMPOSSIBLE TO SATISFY -- it reported "STALE, commit it"
    # forever, including immediately after committing. A guard that can never go green
    # trains you to ignore it (§1.-181(8)'s lesson, second occurrence).
    # ⭑ reverse=True makes the LEXICOGRAPHICALLY SMALLEST name the final writer, i.e. the
    # SHORTER un-suffixed one (AU_IAD over AU_IAD_L) -- deterministic, and the better guess.
    # ⚠ twin_candidate is documented as "a hypothesis, never a verdict", so WHICH name wins
    # matters far less than that the same one wins every run.
    tnorm = {norm(v): v for v in sorted(tvars, reverse=True)}

    pin = read_pin()
    rows = []
    for e in peqs:
        cand = tnorm.get(norm(e['lhs'] or e['name']), '')
        p = pin.get(e['name'], {})
        twin_eq = p.get('twin_eq') or ('UNADJUDICATED' if not p else 'ABSENT')
        relation = p.get('relation') or ('UNADJUDICATED' if not p else 'ABSENT')
        liveness = 'LIVE' if (e['lhs'] in pdyn or reaches_dynamic(e['lhs'], readers, pdyn)) \
                   else 'REPORTING-ONLY'
        # blocker: mechanical part only. DATA:* comes from the pin.
        if twin_eq not in ('ABSENT', 'UNADJUDICATED'):
            blocker = '--'
        elif p.get('relation', '').startswith('DATA'):
            blocker = p['relation']
        else:
            missing = sorted(r for r in e['reads'] if norm(r) not in tnorm)
            blocker = 'NONE' if not missing else 'UPSTREAM:' + ','.join(missing[:6])
        rows.append(dict(eq_name=e['name'], line=e['line'], lhs=e['lhs'], section=e['section'],
                         in_regime0='TRUE', liveness=liveness, twin_eq=twin_eq,
                         relation=relation, twin_candidate=cand, blocker=blocker,
                         wave='', n_reads=len(e['reads']), reads=' '.join(sorted(e['reads']))))

    # ---- topological levelling: wave 1 is portable now; wave k needs waves 1..k-1 -------------
    have = {v for v in tnorm}                       # normalised names the twin already carries

    byname = {r['eq_name']: r for r in rows}
    lhs_norm = {r['eq_name']: norm(r['lhs']) for r in rows}
    reads_norm = {r['eq_name']: {norm(x) for x in r['reads'].split()} for r in rows}
    for r in rows:
        r['wave'] = 0 if r['relation'] == 'PORT' else None
        if r['relation'] == 'PORT':
            have.add(lhs_norm[r['eq_name']])
    w = 0
    while True:
        w += 1
        newly = [r for r in rows if r['wave'] is None and reads_norm[r['eq_name']] <= have]
        if not newly or w > 40:
            break
        for r in newly:
            r['wave'] = w
        for r in newly:
            have.add(lhs_norm[r['eq_name']])
    for r in rows:
        if r['wave'] is None:
            r['wave'] = 'CYCLE'                      # simultaneous block -- ports together, not in order

    with open(OUT, 'w', newline='') as f:
        w = csv.DictWriter(f, fieldnames=list(rows[0].keys()))
        w.writeheader()
        w.writerows(rows)

    n = len(rows)
    liv = sum(r['liveness'] == 'LIVE' for r in rows)
    adj = sum(r['twin_eq'] not in ('UNADJUDICATED',) for r in rows)
    prt = sum(r['relation'] == 'PORT' for r in rows)
    sub = sum(r['relation'].startswith('SUBST') for r in rows)
    par = sum(r['relation'].startswith('PARTIAL') for r in rows)
    ddf = sum(r['relation'].startswith('DDFORM') for r in rows)
    mnt = sum(r['relation'].startswith('MINT') for r in rows)
    now = sum(r['blocker'] == 'NONE' for r in rows)
    print(f"coverage_inventory.csv written: {n} production equations in the REGIME=0 build")
    print(f"  LIVE {liv}   REPORTING-ONLY {n-liv}")
    print(f"  mapping ADJUDICATED {adj}/{n}   (UNADJUDICATED {n-adj})")
    print(f"  COVERAGE (relation=PORT) {prt}/{n} = {100.0*prt/n:.1f} %"
          f"   [+ SUBST {sub}, PARTIAL {par} -- counterpart present, fidelity NOT achieved]")
    print(f"  DDFORM {ddf} -- the `ll -> dd` rewrite folds production's equation into a named twin"
          f" one (gate G9); the QUANTITY is reproduced, not the EQUATION. NEVER added to COVERAGE.")
    print(f"  MINT {mnt} -- production's INSULATED BELIEF VAR (au_pac.mod:2075-2109), reproduced in"
          f" dd_twin/blocks/belief_core_eqns.inc, which the joint model NEVER cherrypicks (M6 STAGE"
          f" 8a). The mint sees production's equation; the simulated model does not. NOT COVERAGE.")
    print(f"  PORTABLE NOW (every variable it reads already exists in the twin) {now}")
    print(f"  ⚠ PORTABLE NOW is the `blocker == NONE` TEXT column and fails in BOTH directions"
          f" (six measured cases). A one-hop closure over the reference graph returns ~44, not {now}."
          f" DO NOT SCOPE FROM IT.")
    from collections import Counter
    wc = Counter(str(r['wave']) for r in rows)
    order = sorted((k for k in wc if k.isdigit()), key=int)
    print("  PORT ORDER (topological levelling on the reference graph):")
    print("    " + '  '.join(f"wave {k}: {wc[k]}" for k in order)
          + (f"  |  CYCLE (simultaneous block, ports together): {wc.get('CYCLE',0)}" if wc.get('CYCLE') else ''))
    print(f"  twin equations parsed: {len(teqs)}")
    return 0


if __name__ == '__main__':
    sys.exit(main())
