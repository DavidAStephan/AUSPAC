#!/usr/bin/env python3
"""check_structural_claims.py -- verify falsifiable structural claims made in au_pac.mod comments.

WHY THIS EXISTS
A comment saying "X feeds nothing live" or "reporting-only" is not commentary; it is a
FALSIFIABLE CLAIM about the reference graph, and nothing in the repo checks it. Two have
already been wrong:

  * au_pac.mod:2569 asserted "ln_K_g feeds nothing live". ln_QN_nmk reads
    kappa_qk_g*ln_K_g(-1), and that block's ln_N_nmk leaf feeds ln_n_level at share_n_nmk --
    which the file itself flags as NOT IRF-neutral. Found and corrected 2026-07-28.
  * au_pac.mod:1411 records an earlier instance: a "(feeds nothing live) -> zero IRF" claim
    that "is FALSE and was contradicted 30 lines below".

Both were found by a human reading closely. This makes it mechanical.

WHAT IT CHECKS -- and the distinction that matters
"Feeds no dynamics" is NOT "is read by nothing". A reporting variable may be read by other
reporting variables and the claim still holds. A first draft of this script tested mere
readership and produced two false positives: ln_IB and ln_IH are read (by share_ib_nom,
ln_IBN, then share_E_sum_nom) but that closure is entirely nominal reporting and terminates,
so their "feeds no dynamics" comments are correct.

So the real test is transitive: a claim is FALSIFIED only when the transitive closure of
readers reaches a DYNAMIC variable. Dynamic is seeded from variables that appear with a
lead/lag operator -- name(-k) or name(+k), the only way Dynare state/jumper dynamics arise --
and propagated backwards through readership to a fixpoint. ln_K_g failed this properly: its
closure reaches ln_n_level, which is lagged, hence dynamic.

"Read" excludes:
  * its own declaration (including inside a multi-line var/varexo block)
  * the LHS of its own defining equation
  * equation [name='...'] tags
  * the stoch_simul reporting list  (being reported is precisely what "reporting-only" means)

CONSERVATIVE BY DESIGN. It only judges claims where it can identify the subject variable with
confidence; anything ambiguous is reported as UNPARSED and never as a failure. A false PASS is
much cheaper here than a false FAIL that trains people to ignore the check.

Exit 0 = no falsified claim. Exit 1 = at least one claim contradicted by the code.
Usage: python3 dynare/aux/check_structural_claims.py [--verbose]
"""
import os
import re
import sys

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
MOD = os.path.join(REPO, 'dynare', 'au_pac.mod')

# Claims of the form "<name> feeds nothing live" / "<name> feeds no dynamics" / "<name> is
# reporting-only". The subject must be an identifier immediately before the phrase, otherwise
# we cannot attribute the claim and will not judge it.
CLAIM_RE = re.compile(
    r'\b([A-Za-z_][A-Za-z0-9_]*)\b\s+'
    r'(?:feeds\s+nothing(?:\s+live)?|feeds\s+no\s+(?:dynamics|live)|'
    r'is\s+reporting[- ]only|is\s+read\s+by\s+nothing|is\s+never\s+read)',
    re.I)
# WIDENED 2026-08-12. The claim can also appear as a BARE TRAILING PARENTHETICAL with no
# adjacent subject -- "... mean-reverts (stationary) (report-only)". CLAIM_RE cannot attribute
# that, so it was silently not judged, and one such tag on the nfa_gdp equation was FALSE for an
# unknown period: nfa_gdp drives s_gap through the alpha_s_nfa FEER leg in both branches. The
# subject is recovered from the equation the comment sits on -- its LHS, else the nearest
# preceding [name='...'] tag.
PAREN_CLAIM_RE = re.compile(r'\((?:report|reporting)[-\s]?only\)', re.I)
NAME_TAG_RE = re.compile(r"name\s*=\s*'([A-Za-z_][A-Za-z0-9_]*)'")
LHS_RE = re.compile(r'^\s*([A-Za-z_][A-Za-z0-9_]*)\s*=')

# A correction note quotes the old wording; never re-flag our own retraction.
RETRACTION_RE = re.compile(
    r'CORRECTED|previously read|That is false|(?:is|was|were)\s+FALSE|'
    r'NOT\s+report[-\s]?only|tag\s+removed', re.I)   # widened 2026-08-12: a retraction that
# says "was FALSE" or "NOT report-only" quotes the old wording and must not be re-flagged.

DECL_OPEN = re.compile(r'^\s*(?:var|varexo|parameters)\b')
TAG_RE = re.compile(r'^\s*\[')
STOCH_RE = re.compile(r'^\s*stoch_simul\b')


def main():
    verbose = '--verbose' in sys.argv
    lines = open(MOD).read().splitlines()

    # declared endogenous/exogenous names
    names, in_decl = set(), False
    for raw in lines:
        code = raw.split('//')[0]
        if DECL_OPEN.match(code):
            in_decl = code.strip().startswith(('var', 'varexo'))
        if in_decl:
            for t in re.findall(r'[A-Za-z_][A-Za-z0-9_]*', re.sub(r'\([^)]*\)', '', code)):
                if t not in ('var', 'varexo', 'parameters', 'log_deflator'):
                    names.add(t)
            if ';' in code:
                in_decl = False

    # real reads, by name
    reads, reader_pairs, in_decl = {}, {}, False
    for i, raw in enumerate(lines, 1):
        code = raw.split('//')[0]
        if DECL_OPEN.match(code):
            in_decl = True
        if in_decl:
            if ';' in code:
                in_decl = False
            continue
        if TAG_RE.match(code) or STOCH_RE.match(code) or not code.strip():
            continue
        lhs = code.split('=')[0].strip() if '=' in code else None
        rhs = code.split('=', 1)[1] if '=' in code else code
        for t in set(re.findall(r'[A-Za-z_][A-Za-z0-9_]*', rhs)):
            if t in names and t != lhs:
                reads.setdefault(t, []).append(i)
                if lhs in names:
                    reader_pairs.setdefault(t, []).append((i, lhs))

    # --- seed: variables used with a lead/lag operator are DYNAMIC ---
    dynamic = set()
    in_decl = False
    for raw in lines:
        code = raw.split('//')[0]
        if DECL_OPEN.match(code):
            in_decl = True
        if in_decl:
            if ';' in code:
                in_decl = False
            continue
        for t in re.findall(r'([A-Za-z_][A-Za-z0-9_]*)\s*\(\s*[-+]\s*\d+\s*\)', code):
            if t in names:
                dynamic.add(t)

    # --- propagate: anything read BY a dynamic variable is itself dynamic (fixpoint) ---
    lhs_of = {}
    in_decl = False
    for i, raw in enumerate(lines, 1):
        code = raw.split('//')[0]
        if DECL_OPEN.match(code):
            in_decl = True
        if in_decl:
            if ';' in code:
                in_decl = False
            continue
        if TAG_RE.match(code) or STOCH_RE.match(code) or '=' not in code:
            continue
        lhs = code.split('=')[0].strip()
        rhs = code.split('=', 1)[1]
        if lhs in names:
            lhs_of.setdefault(lhs, set()).update(
                t for t in re.findall(r'[A-Za-z_][A-Za-z0-9_]*', rhs) if t in names)
    changed = True
    while changed:
        changed = False
        for lhs, rhs_names in lhs_of.items():
            if lhs in dynamic:
                for t in rhs_names:
                    if t not in dynamic:
                        dynamic.add(t)
                        changed = True

    def reaches_dynamic(start, reads_map, dyn, maxdepth=8):
        """BFS over readers; return the first dynamic variable reached, else None."""
        seen, frontier = {start}, [start]
        for _ in range(maxdepth):
            nxt = []
            for n in frontier:
                for ln, consumer in reader_pairs.get(n, []):
                    if consumer in seen:
                        continue
                    seen.add(consumer)
                    if consumer in dyn:
                        return (consumer, ln)
                    nxt.append(consumer)
            frontier = nxt
            if not frontier:
                break
        return None

    failures, checked, unparsed = [], 0, 0
    last_tag = None
    for i, raw in enumerate(lines, 1):
        tagm = NAME_TAG_RE.search(raw)
        if tagm:
            last_tag = tagm.group(1)
        if '//' not in raw:
            continue
        code, comment = raw.split('//', 1)[0], raw.split('//', 1)[1]
        m = CLAIM_RE.search(comment)
        if m:
            subject = m.group(1)
        elif PAREN_CLAIM_RE.search(comment):
            # Bare parenthetical: attribute ONLY to this line's own equation LHS. The nearest
            # preceding [name='...'] tag is deliberately NOT used as a fallback -- a section
            # header such as "=== DWELLINGS ... (report-only) ===" makes no claim about any one
            # variable, and attributing it to whatever equation happened to precede it produces
            # a confident false positive. No LHS, no judgement.
            lhsm = LHS_RE.match(code)
            if lhsm is None:
                unparsed += 1
                if verbose:
                    print(f"  UNPARSED  line {i}: '(report-only)' not attached to an equation")
                continue
            subject = lhsm.group(1)
        else:
            continue
        if RETRACTION_RE.search(comment):
            continue
        if subject not in names:
            unparsed += 1
            if verbose:
                print(f"  UNPARSED  line {i}: subject {subject!r} is not a declared variable")
            continue
        checked += 1
        hit = reaches_dynamic(subject, reads, dynamic)
        if hit:
            failures.append((i, subject, hit))
        elif verbose:
            r = reads.get(subject, [])
            note = "read by nothing" if not r else "read only within a reporting closure"
            print(f"  OK        line {i}: {subject} -- {note}")

    print(f"  claims checked: {checked}   unparseable (not judged): {unparsed}")
    if failures:
        print(f"\n  *** {len(failures)} FALSIFIED CLAIM(S) ***")
        for ln, name, (reached, at) in failures:
            print(f"    au_pac.mod:{ln} claims {name} feeds no dynamics, but its reader "
                  f"closure reaches the DYNAMIC variable {reached} (au_pac.mod:{at})")
        print("\n  Either the comment is stale (fix the comment) or the wiring changed "
              "(fix the model).")
        return 1
    print("  STRUCTURAL CLAIMS: PASS (no comment contradicted by the reference graph)")
    return 0


if __name__ == '__main__':
    sys.exit(main())
