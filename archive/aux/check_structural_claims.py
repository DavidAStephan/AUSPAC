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
Usage: python3 archive/aux/check_structural_claims.py [--verbose]
"""
import os
import re
import sys

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
MOD = os.path.join(REPO, 'archive', 'au_pac.mod')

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
    # ---- Section 2 (2026-09-02, ladder row 0.4 / P12): POSITIVE-LIVENESS claims ----
    pos_fail, pos_checked, pos_unparsed = positive_liveness(lines, names, reader_pairs, verbose)
    print(f"  positive-liveness claims checked: {pos_checked}   unparseable (not judged): {pos_unparsed}")
    if pos_fail:
        print(f"\n  *** {len(pos_fail)} FALSIFIED POSITIVE-LIVENESS CLAIM(S) (unpinned) ***")
        for ln, subject, why in pos_fail:
            print(f"    au_pac.mod:{ln} claims {subject} {why}")
        print("\n  Either the comment is stale (fix the comment) or adjudicate it in "
              "archive/aux/liveness_claims_pin.txt (TICKETED <key> | <ticket>).")
        if not failures:
            return 1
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


# =====================================================================================
# Section 2 -- POSITIVE-LIVENESS claims (2026-09-02, dd-auspac ECB-audit ladder row 0.4; P12).
# Check E's original grammar judges ABSENCE claims ("X feeds nothing live"). The 2026-09-02 audit
# (research/model_build/dd_twin_port/dd_twin_ecb_audit_2026-09-02/E_production_errors_vs_ecb.md, P12) found the mirror
# class in au_pac.mod's own comments: POSITIVE claims that name consumers the graph does not have --
# ":2951 rev_res_gap 'Feeds ONLY gov_debt_res'" while it also feeds b_G, w_G_res and tau_G_res, and
# ":2348 piQ_dom 'Consumed by food/trimmed-mean/pi_c SR'" while only rw_gap and pi_au_trim read it.
# GRAMMAR (deliberately narrow, so it has no false positives; a phrase it cannot resolve is
# reported UNPARSED, never judged):
#   "<subject> ... feeds ONLY <X>"          direct readers of <subject> must be exactly {<X>}
#   "consumed by A/B/C" / "read (only) by A/B/C"   every token that resolves to a declared name
#                                            must be a direct reader; with "only", the readers must
#                                            be a subset of the named set. Tokens that are not
#                                            declared names (e.g. "food", "SR") are listed as
#                                            unresolved and do not fail on their own.
# SUBJECT: the LHS of the equation on the same line; for a comment-only line, the nearest
# preceding [name='...'] tag (the :2348 shape, where the comment block sits between tag and
# equation). A RETRACTION line (Check E's own RETRACTION_RE) is never judged.
# RATCHET (the Check M / J / Z doctrine): a falsified claim FAILS unless liveness_claims_pin.txt
# carries a line `TICKETED | <key> | <ticket>` (a known-false claim, production ticket filed) or
# `TRUE | <key> | <reason>` (the claim HOLDS through something this grammar cannot see, e.g. a
# @#define macro indirection) for it, where <key> is the first 10 hex of the
# sha1 of the normalised comment text -- keyed on TEXT, not line number, so the pin survives
# edits elsewhere in the file. A TICKETED claim is printed every run and never re-flagged; the
# guard fires on the NEXT one. archive/ is READ-ONLY for the auspac programme, so the two P12 sites
# are TICKETED (production ticket P12) rather than edited here.
# CONTROLS: --controls runs three synthetic cases that must produce the stated verdicts.
import hashlib
POS_ONLY_RE = re.compile(r'\bfeeds\s+only\s+([A-Za-z_][A-Za-z0-9_]*)', re.I)
POS_BY_RE   = re.compile(r'\b(?:consumed|read|used)\s+(only\s+)?by\s+([A-Za-z_][A-Za-z0-9_/,&+ -]{0,90})', re.I)
LIVENESS_PIN = os.path.join(REPO, 'archive', 'aux', 'liveness_claims_pin.txt')

def _key(comment):
    return hashlib.sha1(re.sub(r'\s+', ' ', comment.strip()).encode('utf-8')).hexdigest()[:10]

def _load_liveness_pin():
    pin = {}
    if not os.path.isfile(LIVENESS_PIN):
        return pin
    for line in open(LIVENESS_PIN, encoding='utf-8'):
        t = line.strip()
        if not t or t.startswith('#'):
            continue
        p = [x.strip() for x in t.split('|')]
        if len(p) >= 2:
            pin[p[1]] = (p[0], p[2] if len(p) > 2 else '')
    return pin

def positive_liveness(lines, names, reader_pairs, verbose=False, pin=None):
    """Returns (failures, checked, unparsed). failures: (line, subject, why) for UNPINNED misses."""
    pin = _load_liveness_pin() if pin is None else pin
    fails, checked, unparsed = [], 0, 0
    last_tag = None
    for i, raw in enumerate(lines, 1):
        tagm = NAME_TAG_RE.search(raw)
        if tagm:
            last_tag = tagm.group(1)
        if '//' not in raw:
            continue
        code, comment = raw.split('//', 1)
        m_only = POS_ONLY_RE.search(comment)
        m_by = POS_BY_RE.search(comment)
        if not (m_only or m_by):
            continue
        if RETRACTION_RE.search(comment):
            continue
        lhsm = LHS_RE.match(code)
        subject = lhsm.group(1) if lhsm else (last_tag if not code.strip() else None)
        if subject is None or subject not in names:
            unparsed += 1
            if verbose:
                print(f"  UNPARSED  line {i}: positive-liveness claim with no resolvable subject")
            continue
        readers = sorted({lhs for _, lhs in reader_pairs.get(subject, [])})
        why = None
        if m_only:
            named = {m_only.group(1)}
            if named != set(readers):
                why = (f"feeds ONLY {m_only.group(1)}, but its direct readers are "
                       f"{{{', '.join(readers) or 'nothing'}}}")
        else:
            only = bool(m_by.group(1))
            toks = [t.strip() for t in re.split(r'[/,&+]|\band\b', m_by.group(2)) if t.strip()]
            toks = [t.split()[0] for t in toks if t.split()]
            resolved = [t for t in toks if t in names]
            unresolved = [t for t in toks if t not in names]
            if not resolved:
                unparsed += 1
                if verbose:
                    print(f"  UNPARSED  line {i}: 'consumed by' names no declared variable ({', '.join(toks)})")
                continue
            missing = [t for t in resolved if t not in readers]
            extra = [r for r in readers if r not in resolved] if only else []
            if missing or extra:
                why = (f"is consumed by {{{', '.join(resolved)}}}"
                       + (f" (unresolved tokens: {', '.join(unresolved)})" if unresolved else '')
                       + f", but its direct readers are {{{', '.join(readers) or 'nothing'}}}"
                       + (f" -- named but NOT a reader: {', '.join(missing)}" if missing else '')
                       + (f" -- reader NOT named under 'only': {', '.join(extra)}" if extra else ''))
        checked += 1
        if why is None:
            if verbose:
                print(f"  OK        line {i}: {subject} positive-liveness claim holds")
            continue
        key = _key(comment)
        if key in pin and pin[key][0] in ('TICKETED', 'TRUE'):
            print(f"  {pin[key][0]:<9} line {i}: {subject} {why}  [pin {key}: {pin[key][1]}]")
            continue
        fails.append((i, subject, why + f"  [pin key {key}]"))
    return fails, checked, unparsed

def _controls():
    names = {'a', 'b', 'c', 'd'}
    rp = {'a': [(10, 'b'), (11, 'c')]}
    ok = True
    L = ["\t[name='a']", "\ta = d;   // feeds ONLY b"]
    f, n, u = positive_liveness(L, names, rp, pin={}); c1 = (len(f) == 1)
    print(f"  C1 'feeds ONLY b' while readers are {{b,c}} -> FAIL : {c1}"); ok &= c1
    L = ["\ta = d;   // consumed by b/c"]
    f, n, u = positive_liveness(L, names, rp, pin={}); c2 = (len(f) == 0 and n == 1)
    print(f"  C2 'consumed by b/c' with readers {{b,c}} -> holds : {c2}"); ok &= c2
    L = ["\ta = d;   // consumed by d/food"]
    f, n, u = positive_liveness(L, names, rp, pin={}); c3 = (len(f) == 1)
    print(f"  C3 'consumed by d/food' where d is not a reader -> FAIL : {c3}"); ok &= c3
    L = ["\ta = d;   // feeds ONLY b"]
    f, n, u = positive_liveness(L, names, rp, pin={_key(' feeds ONLY b'): ('TICKETED', 'P-test')}); c4 = (len(f) == 0)
    print(f"  C4 the same claim TICKETED in the pin -> not re-flagged : {c4}"); ok &= c4
    return ok

if __name__ == '__main__':
    if '--controls' in sys.argv:
        print('POSITIVE-LIVENESS CONTROLS (each must fire as stated):')
        okc = _controls()
        print('CONTROLS: ' + ('ALL FIRE' if okc else 'A CONTROL DID NOT FIRE -- the guard is not shipped'))
        if not okc:
            sys.exit(2)
    sys.exit(main())
