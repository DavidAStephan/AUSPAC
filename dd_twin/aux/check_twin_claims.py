#!/usr/bin/env python3
"""check_twin_claims.py -- the dd-twin's analogue of production's Check E, for the one class
of claim the twin battery cannot see: an ABSENCE CLAIM about a variable's drivers.

WHY THIS EXISTS (register §1.-97)
`dd_twin/parity/monetary_irf.m` asserted, in the report every parity read starts from:

    "NONE of that response comes from a rate channel, because the twin has none for
     investment ... AU_RKB_GAP, whose law in the twin is driven by its own residual alone.
     THERE IS STILL NO TERM STRUCTURE IN THE TWIN."

True when written at §1.-72/-73. FALSE from §1.-74, when blocks/financial.mod gave
AU_RKB_GAP a realized law on AU_I10Y_GAP at an estimated 0.6811. It stood for FIVE SESSIONS
-- three screens below the same report's own WALL P13/P14, which were reading the twin's 10y
response. Two further stale claims sat in the same file.

The reason it survived is structural, not carelessness: the twin has ten guards and every one
of them reads the reports' NUMBERS. Not one reads their PROSE. An attribution paragraph is
the least-guarded text in the twin, and it is exactly where a reader forms their model of
what the twin can and cannot do.

Production answers this class with archive/aux/check_structural_claims.py (Check E), which
tests "X feeds nothing live" against the reference graph. This is the twin's version, and it
tests the mirror-image claim: "X has no driver / is driven by its own residual alone" against
the COMPILED JOINT MODEL's own equations.

WHAT IT CHECKS
Section 1. Every dd_twin source line matching one of the ABSENCE PHRASES below, in a
  three-line window that also names an AU_* variable, is resolved against
  dd_twin/model/consumption_joint.mod: the variable's defining equation is parsed and its
  DRIVER SET computed (RHS endogenous/exogenous names, minus the variable itself and minus
  its own residual). A claim whose subject variable HAS drivers is a CANDIDATE CONTRADICTION.
Section 1c. CAPABILITY claims -- "the twin has no <X> block", "cannot construct <Y>" -- which
  name no AU_* variable and were therefore INVISIBLE to the first version. That blind spot was
  stated in this header and met in practice ONE SESSION LATER (§1.-99), so it is closed here:
  each phrase is paired with the ARTEFACT whose existence refutes it (a block file, a driven
  variable, a compiled parameter, a bridge series), which keeps the test mechanical.
Section 2. A RATCHET, not a threshold -- the Check M / Check J doctrine. Detection is
  deliberately OVER-INCLUSIVE (prose is prose); every candidate carries a hand-adjudicated
  verdict in dd_twin/aux/twin_claims_pin.txt, so the guard fires on the NEXT case rather than
  restating the known ones. A candidate with no pin entry FAILS; a pin entry marked OPEN FAILS.

VERDICTS in the pin
  TRUE        the claim is correct as written -- the variable genuinely has no driver
  SUPERSEDED  a dated historical record, kept deliberately (the repo's [superseded] convention)
  SCOPED      the phrase is not a claim about this variable's drivers in the joint model
              (it is about production, about a different property, or about a counterfactual)
  OPEN        a live contradiction -- the check FAILS until it is fixed or re-adjudicated

STATED LIMITS, because a guard that oversells itself is worse than none:
  * CLASS C closes the "no <X> block" half of the English-phrased problem, but only for the
    phrases in its table. A claim like "the O-target is built on observed GDP" or "the twin's
    policy process is a reduced-form AR" (both stale and both corrected at §1.-97) names
    neither a variable nor a listed capability, and stays invisible. EXTEND THE TABLE when a new
    fossil turns up; do not pretend the class is closed.
  * It tests DRIVER-SET NON-EMPTINESS, not magnitude. "X is driven by its own residual alone"
    and "X's driver is negligible" are different claims; only the first is checkable here.
    WALL 6 / Check J are the magnitude side.
  * It reads the GENERATED joint model, so it is only as current as the last build_joint.

Exit 0 = every candidate adjudicated and none OPEN. Exit 1 = otherwise.
Usage: python3 dd_twin/aux/check_twin_claims.py [--verbose]
"""
import os
import re
import sys
import glob
import hashlib

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
TWIN = os.path.join(REPO, 'dd_twin')
JOINT = os.path.join(TWIN, 'model', 'consumption_joint.mod')
PIN = os.path.join(TWIN, 'aux', 'twin_claims_pin.txt')

# ---------------------------------------------------------------- the claim phrases
# TWO CLASSES, and the distinction is Check E's own: "is exogenous" is NOT "has no driver".
# A first draft tested driver-set non-emptiness for everything and produced false positives on
# supply.mod's `AU_ELS_L is exogenous` and `AU_NSTAR_L is exogenous` -- both correct claims
# about objects that ARE defined by an equation, over drivers that are themselves all
# exogenous trends. So the resolver is transitive for CLASS X, exactly as production's Check E
# is transitive for "feeds nothing live".
#
# CLASS D -- "there is no driver at all". Violated if the variable's equation has ANY driver.
CLASS_D_PHRASES = [
    r'\bno\s+term\s+structure\b', r'\bresidual\s+alone\b', r'\bown\s+residual\b',
    r'\bthere\s+is\s+no\b', r'\bthere\s+was\s+no\b', r'\bhas\s+no\b', r'\bhad\s+no\b',
    r'\bhave\s+no\b', r'\bnothing\s+(?:reads|drives|feeds|pulls)\b', r'\bnot\s+wired\b',
    r'\bno\s+driver\b', r'\bis\s+absent\b', r'\bwas\s+absent\b', r'\bare\s+absent\b',
    r'\bdid\s+not\s+exist\b', r'\bdoes\s+not\s+exist\b', r'\bcannot\s+reach\b',
    r'\breach\w*\s+.{0,30}through\s+nothing\b', r'\bby\s+no\s+path\b', r'\bnever\s+moves\b',
    r'\bno\s+channel\b', r'\bno\s+transmission\b', r'\bstill\s+no\b', r'\bstill\s+absent\b',
]
# CLASS X -- "exogenous / held fixed / not endogenous to the cycle". Violated only if the
# variable's TRANSITIVE driver closure reaches something that is not exogenous.
CLASS_X_PHRASES = [
    r'\bis\s+exogenous\b', r'\bstays\s+exogenous\b', r'\bremains\s+exogenous\b',
    r'\bheld\s+(?:constant|fixed|flat)\b', r'\bis\s+not\s+endogenous\b',
]
# CLASS R -- READER claims: "read by nothing", "nothing reads it", "no reader". ⭐ ADDED 2026-09-22 (register 1.-520) AFTER THE GUARD MISSED ONE.
# CLASS D tests the DRIVER graph ("is anything pushing this?"); a reader claim is about the graph's OTHER DIRECTION ("is anything pulling from
# this?"), and NOTHING here tested it -- production's Check E does exactly this and the twin's analogue had only half of it. MEASURED MISS:
# simulation/identities/model.inc:17 said the five STAGE-M1 sector levels were "EXACT, RESIDUAL-FREE, READ BY NOTHING", which STAGES M3/M4 made
# false LATER THE SAME DAY (AU_Q_M / AU_Q_NMK / AU_Q_AG each feed a live employment leaf into AU_U_GAP at au_nsec = 1). It survived a landing
# battery and two guard sweeps and was found by a hand audit on 2026-09-22 -- which is the definition of a guard that cannot see its own case.
# ⚠ STRICT, and deliberately so: the claim is "read by NOTHING", so ANY reader refutes it. Production's Check E asks the weaker, transitive
# question ("does the reader closure reach a DYNAMIC variable?") because its claims are "reporting-only"; those phrases are NOT in this list.
CLASS_R_PHRASES = [
    r'\bread\s+by\s+nothing\b', r'\bnothing\s+reads\b', r'\bno\s+reader\b', r'\bnot\s+read\s+by\s+any\b',
]
# CLASS C -- CAPABILITY claims: "the twin has no <X> block", "cannot construct <Y>". These
# name no AU_* variable, which is why CLASS D and CLASS X cannot see them -- the stated blind
# spot of the first version, MET IN PRACTICE one session after it was written (§1.-99:
# employment.mod said the population leg was unported because "the bridge carries no population
# trend", false since §1.-96, and the guard was blind to it). Each entry pairs a phrase with the
# ARTEFACT whose existence refutes it, so the test stays mechanical rather than linguistic.
# Over-inclusive by the same doctrine: extend the table, never narrow it.
#   (phrase regex, label, refuter kind, refuter argument)
# ⚠ THE LABEL MUST BE SPACE-FREE. The pin file is whitespace-delimited, so a label with
# spaces silently truncates the key at the first space and every entry collides on the same
# prefix -- measured on the first CLASS C run, where 21 entries all keyed to "...|no".
# refuter kinds: 'file'  -> a path under the repo exists
#                'var'   -> a name is an endogenous of the joint model WITH drivers
#                'param' -> a name is a parameter of the joint model
#                'bridge'-> a name appears in data/build_dbase.m
CLASS_C_CLAIMS = [
    (r'\bno\s+supply\s+block\b',                 'no-supply-block',        'file',  'dd_twin/blocks/supply.mod'),
    (r'\bno\s+wage\s+block\b',                   'no-wage-block',          'file',  'dd_twin/blocks/wages.mod'),
    (r'\bno\s+fiscal\s+block\b',                 'no-fiscal-block',        'file',  'dd_twin/blocks/fiscal.mod'),
    (r'\bno\s+financial\s+block\b',              'no-financial-block',     'file',  'dd_twin/blocks/financial.mod'),
    (r'\bno\s+term\s+structure\b',               'no-term-structure',      'var',   'AU_I10Y_GAP'),
    (r'\bno\s+(?:Taylor|policy)\s+rule\b',       'no-policy-rule',         'param', 'au_taylor_rho'),
    (r'\bno\s+inflation\s+target\b',             'no-inflation-target',    'var',   'AU_PIBAR'),
    (r'\bno\s+exchange\s+rate\b',                'no-exchange-rate',       'var',   'AU_S_GAP'),
    (r'carries\s+no\s+population|no\s+population\s+(?:trend|state|object)',
                                                  'no-population-object',   'bridge', 'AU_POP_L'),
    (r'\bno\s+(?:unemployment|slack)\s+(?:rate|gap)\b', 'no-slack-object',  'var',   'AU_U_GAP'),
    (r'cannot\s+construct|could\s+not\s+construct|CANNOT\s+CONSTRUCT',
                                                  'cannot-construct-output-gap', 'var', 'AU_Y_GAP'),
]
CLASS_C_RE = re.compile('|'.join('(?:%s)' % c[0] for c in CLASS_C_CLAIMS), re.I)

CLASS_D_RE = re.compile('|'.join(CLASS_D_PHRASES), re.I)
CLASS_X_RE = re.compile('|'.join(CLASS_X_PHRASES), re.I)
CLASS_R_RE = re.compile('|'.join(CLASS_R_PHRASES), re.I)
# A line the author has already marked as a dated historical quote is not a live claim. This
# is Check G's own convention, reused rather than re-invented.
# ⚠ 2026-09-22 (register 1.-520): the bare forms SUPERSEDED:/HISTORICAL: are accepted BECAUSE THE BRACKETED ONES ARE ILLEGAL IN A .inc FILE --
# Dynare's aggregate() parses ANY [..] on a model.inc line as an EQUATION TAG and then refuses the file ('An equation tag must be followed by
# an equation'). MEASURED: marking model.inc:17 with [superseded] aborted the PF battery's build_joint_pf. A marker convention that cannot be
# written in a file the guard reads is not a convention. Check G's bracketed form stays the repo default everywhere else.
SUPERSEDED_RE = re.compile(r'\[superseded\]|\[historical\]|\bSUPERSEDED:|\bHISTORICAL:', re.I)
VAR_RE = re.compile(r'\bAU_[A-Z0-9_]+\b')
NAME_RE = re.compile(r'\b[A-Za-z_][A-Za-z0-9_]*\b')


def read(path):
    with open(path, errors='replace') as fh:
        return fh.read()


# ---------------------------------------------------------------- the joint model
def parse_joint():
    """Return (endo, exo, drivers) from the generated joint .mod.

    drivers[V] = the endogenous/exogenous names on V's own equation's RHS, minus V itself and
    minus res_V. A variable absent from `drivers` is either exogenous or has no equation.
    """
    if not os.path.isfile(JOINT):
        sys.exit('check_twin_claims: %s not found -- run build_joint first' % JOINT)
    txt = read(JOINT)

    def block(kw):
        m = re.search(r'^\s*%s\s*$(.*?)^\s*;\s*$' % kw, txt, re.M | re.S)
        if not m:
            m = re.search(r'^\s*%s\b(.*?);' % kw, txt, re.M | re.S)
        return set(NAME_RE.findall(m.group(1))) if m else set()

    endo = block('var')
    exo = block('varexo')

    body = re.search(r'^model;(.*?)^end;', txt, re.M | re.S)
    if not body:
        sys.exit('check_twin_claims: no model block in the joint .mod')
    # equations are separated by ';'; a leading [ ... ] tag may precede each
    drivers = {}
    for chunk in body.group(1).split(';'):
        eq = re.sub(r'\[[^\]]*\]', ' ', chunk)          # drop the tag
        eq = re.sub(r'//.*', ' ', eq)                   # drop comments
        if '=' not in eq:
            continue
        lhs, rhs = eq.split('=', 1)
        lhs_names = [n for n in NAME_RE.findall(lhs) if n in endo]
        if not lhs_names:
            continue
        v = lhs_names[0]
        rhs_names = set(NAME_RE.findall(rhs))
        drv = {n for n in rhs_names if (n in endo or n in exo)}
        drv.discard(v)
        drv.discard('res_' + v)
        drv -= {n for n in lhs_names}
        drivers[v] = drv
    return endo, exo, drivers


def readers_of(drivers):
    """ROW 1.-520: the transpose of `drivers` -- readers[V] = the equations (by LHS name) whose RHS names V.

    `drivers` already excludes a variable's own lag and its own residual, so a variable never reads itself here.
    """
    out = {}
    for v, drv in drivers.items():
        for d in drv:
            out.setdefault(d, set()).add(v)
    return out


# ---------------------------------------------------------------- the sources
def twin_sources():
    out = []
    # ⭐ '*.inc' ADDED 2026-09-22 (register 1.-520): simulation/identities/*.inc carry EQUATIONS and their comments carry CLAIMS, and this
    # walk never looked at them -- which is how model.inc:17's "READ BY NOTHING" survived. A guard's file set is part of its coverage.
    for ext in ('*.m', '*.mod', '*.inc'):
        for p in glob.glob(os.path.join(TWIN, '**', ext), recursive=True):
            # 2026-09-06 (§1.-331 docs step): the M7 certificate probe (row 4b-M7) writes REGENERATED
            # scratch copies of a block (mce_xcheck_*_native.mod) under dd_twin/probes/ on every run;
            # their comment claims are the real block's, already adjudicated under the real path, and
            # a hash keyed to an ephemeral file would go stale every run. Generated scratches are
            # out of scope; they are gitignored and never a file of record.
            if os.path.basename(p).startswith('mce_xcheck_') and p.endswith('_native.mod'):
                continue
            rel = os.path.relpath(p, REPO)
            if '/+' in rel or '/simulation/' in rel or 'consumption_joint' in rel:
                continue
            out.append(rel)
    return sorted(out)


def claim_id(rel, var, line_text):
    """Stable id: file + variable + a hash of the NORMALISED claim text.

    Normalised so that reflowing or re-indenting a paragraph does not silently retire a pin
    entry, while an actual REWORDING does -- which is the behaviour we want: rewritten prose
    is a new claim and must be re-adjudicated.
    """
    norm = re.sub(r'\s+', ' ', re.sub(r'[^A-Za-z0-9 ]', ' ', line_text)).strip().lower()
    return '%s|%s|%s' % (rel, var, hashlib.sha1(norm.encode()).hexdigest()[:10])


def capability_exists(kind, arg, drivers, endo):
    """True when the artefact that REFUTES a capability claim is present."""
    if kind == 'file':
        return os.path.isfile(os.path.join(REPO, arg))
    if kind == 'var':
        return bool(drivers.get(arg))
    if kind == 'param':
        txt = read(JOINT)
        return re.search(r'\b%s\b' % re.escape(arg), txt) is not None
    if kind == 'bridge':
        bp = os.path.join(TWIN, 'data', 'build_dbase.m')
        return os.path.isfile(bp) and re.search(r'\b%s\b' % re.escape(arg), read(bp)) is not None
    return False


def closure(var, drivers, seen=None):
    """Transitive driver closure of `var`. Names with no equation are leaves (exogenous)."""
    if seen is None:
        seen = set()
    for d in drivers.get(var, ()):
        if d in seen:
            continue
        seen.add(d)
        closure(d, drivers, seen)
    return seen


def scan(endo, exo, drivers, sources=None):
    """Return CANDIDATE CONTRADICTIONS: (id, rel, lineno, var, cls, detail, text).

    Attribution prefers a variable named on the CLAIM LINE ITSELF and only widens to the
    three-line window when the line names none -- a first draft used the window always and
    mis-attributed four claims to a neighbour's variable.
    """
    cands = []
    readers = readers_of(drivers)   # ROW 1.-520: CLASS R reads the graph's other direction
    for rel in (sources if sources is not None else twin_sources()):
        lines = read(os.path.join(REPO, rel)).split('\n')
        for i, line in enumerate(lines):
            is_d = bool(CLASS_D_RE.search(line))
            is_x = bool(CLASS_X_RE.search(line))
            is_c = bool(CLASS_C_RE.search(line))
            is_r = bool(CLASS_R_RE.search(line))
            if not (is_d or is_x or is_c or is_r):
                continue
            if SUPERSEDED_RE.search(line):
                continue                      # a dated historical quote is not a live claim
            if is_c:
                for rx, label, kind, arg in CLASS_C_CLAIMS:
                    if not re.search(rx, line, re.I):
                        continue
                    if not capability_exists(kind, arg, drivers, endo):
                        continue              # the claim is still TRUE -- nothing to adjudicate
                    cands.append((claim_id(rel, label, line), rel, i + 1, label, 'C',
                                  'refuted by %s %s' % (kind, arg), line.strip()))
            names = sorted(set(VAR_RE.findall(line)))
            if not names:
                names = sorted(set(VAR_RE.findall('\n'.join(lines[max(0, i - 1):i + 2]))))
            for var in names:
                if is_d:
                    drv = drivers.get(var)
                    if drv:
                        cands.append((claim_id(rel, var, line), rel, i + 1, var, 'D',
                                      'drivers: ' + ', '.join(sorted(drv)), line.strip()))
                        continue
                if is_r:
                    rd = readers.get(var)
                    if rd:
                        cands.append((claim_id(rel, var, line), rel, i + 1, var, 'R',
                                      'read by: ' + ', '.join(sorted(rd)), line.strip()))
                        continue
                if is_x:
                    clos = closure(var, drivers)
                    cyc = sorted(n for n in clos if n in drivers)
                    if cyc:
                        cands.append((claim_id(rel, var, line), rel, i + 1, var, 'X',
                                      'closure reaches endogenous: ' + ', '.join(cyc[:6]),
                                      line.strip()))
    return cands


def load_pin():
    if not os.path.isfile(PIN):
        return {}
    out = {}
    for raw in read(PIN).split('\n'):
        line = raw.split('#', 1)[0].strip()
        if not line:
            continue
        parts = line.split(None, 1)
        if len(parts) != 2:
            continue
        out[parts[1].strip()] = parts[0].strip()
    return out


def main():
    verbose = '--verbose' in sys.argv
    endo, exo, drivers = parse_joint()
    cands = scan(endo, exo, drivers)
    pin = load_pin()

    print('CHECK T -- dd-twin absence-claim guard (the twin analogue of production Check E)')
    print('  joint model : %s' % os.path.relpath(JOINT, REPO))
    print('  parsed      : %d endogenous, %d exogenous, %d equations with a driver set'
          % (len(endo), len(exo), len(drivers)))
    print('  sources     : %d tracked .m/.mod files under dd_twin/' % len(twin_sources()))
    print('  candidates  : %d claims contradicted by the compiled joint model / the repo' % len(cands))

    unpinned, open_ = [], []
    for cid, rel, ln, var, cls, detail, text in cands:
        verdict = pin.get(cid)
        if verdict is None:
            unpinned.append((cid, rel, ln, var, cls, detail, text))
        elif verdict == 'OPEN':
            open_.append((cid, rel, ln, var, cls, detail, text))
        if verbose:
            print('    [%-10s] %s:%d  %s  class %s' % (verdict or 'UNPINNED', rel, ln, var, cls))

    # ---------------------------------------------------------- the negative control
    # A guard that cannot be seen failing proves nothing (§1.-56). The control re-runs the
    # SAME detector and resolver over a synthetic source that restates, verbatim, the sentence
    # this check exists because of -- so what fires is the real machinery, not a mock.
    ctrl_path = os.path.join(TWIN, 'aux', '.check_twin_claims_control.m')
    ctrl_text = ("% NEGATIVE CONTROL for check_twin_claims.py -- the verbatim §1.-72 sentence\n"
                 "% that stood in parity/monetary_irf.m until §1.-97. It MUST be detected.\n"
                 "frep('AU_RKB_GAP, whose law in the twin is driven by its own residual alone.');\n"
                 "% and the CLASS C control: the twin has no supply block.\n"
                 "% and the CLASS R control (register 1.-520), the verbatim shape of the sentence that survived a\n"
                 "% landing battery in simulation/identities/model.inc: AU_Q_M is read by nothing.\n")
    with open(ctrl_path, 'w') as fh:
        fh.write(ctrl_text)
    try:
        ctrl = scan(endo, exo, drivers, sources=[os.path.relpath(ctrl_path, REPO)])
    finally:
        os.remove(ctrl_path)
    ctrl_fires = any(c[3] == 'AU_RKB_GAP' for c in ctrl)
    ctrl_c_fires = any(c[4] == 'C' for c in ctrl)
    ctrl_r_fires = any(c[4] == 'R' and c[3] == 'AU_Q_M' for c in ctrl)
    print('  NEGATIVE CONTROL: the §1.-72 sentence "AU_RKB_GAP ... driven by its own residual')
    print('    alone" is re-detected by the live detector+resolver : %s (AU_RKB_GAP has %d'
          % (ctrl_fires, len(drivers.get('AU_RKB_GAP', ()))))
    print('    drivers in the compiled joint model: %s)'
          % ', '.join(sorted(drivers.get('AU_RKB_GAP', ()))))
    print('  NEGATIVE CONTROL (CLASS C): the synthetic claim "the twin has no supply block" is')
    print('    re-detected and refuted by blocks/supply.mod : %s' % ctrl_c_fires)
    # ⭐ CLASS R's control (register 1.-520): the class exists BECAUSE a reader claim survived a landing battery and two guard sweeps,
    # so the control restates that sentence's shape and must see it. AU_Q_M's live readers are printed beside it.
    print('  NEGATIVE CONTROL (CLASS R): the synthetic claim "AU_Q_M is read by nothing" is')
    print('    re-detected and refuted by its live readers : %s (%s)'
          % (ctrl_r_fires, ', '.join(sorted(readers_of(drivers).get('AU_Q_M', ()))) or 'NONE -- the control is inert, investigate'))

    # ---------------------------------------------------------- dead pin entries
    # A pin keyed on the claim TEXT retires itself when the text is rewritten -- which is the
    # behaviour we want (rewritten prose is a new claim) but leaves cruft behind. Report it so
    # pruning is a visible act rather than a silent accumulation. ADVISORY: a dead entry is not
    # a failure, because a claim can legitimately come and go between builds.
    live = {c[0] for c in cands}
    dead = sorted(k for k in pin if k not in live)
    if dead:
        print('  ADVISORY: %d pin entr%s no longer match any candidate (the prose was rewritten\n'
              '    or removed). Safe to prune:' % (len(dead), 'y' if len(dead) == 1 else 'ies'))
        for k in dead:
            print('      %-11s %s' % (pin[k], k))

    ok = True
    if unpinned:
        ok = False
        print('\nFAIL -- %d candidate(s) with no verdict in %s:'
              % (len(unpinned), os.path.relpath(PIN, REPO)))
        for cid, rel, ln, var, cls, detail, text in unpinned:
            print('  %s:%d  %s  [class %s] %s' % (rel, ln, var, cls, detail))
            print('      %s' % text[:150])
            print('      pin line to add, once adjudicated:')
            print('      TRUE|SUPERSEDED|SCOPED   %s' % cid)
    if open_:
        ok = False
        print('\nFAIL -- %d candidate(s) adjudicated OPEN (a live contradiction):' % len(open_))
        for cid, rel, ln, var, cls, detail, text in open_:
            print('  %s:%d  %s' % (rel, ln, var))
    if not (ctrl_fires and ctrl_c_fires and ctrl_r_fires):   # CLASS R joined 2026-09-22 (register 1.-520)
        ok = False
        print('\nFAIL -- a negative control did NOT fire. The detector or the resolver is')
        print('  broken, and a passing run would mean nothing.')

    print('\nCHECK T: %s' % ('PASS' if ok else 'FAIL'))
    return 0 if ok else 1


if __name__ == '__main__':
    sys.exit(main())
