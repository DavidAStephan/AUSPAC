#!/usr/bin/env python3
"""make_coverage_inventory.py -- GENERATE auspac/aux/coverage_inventory.csv, one row per
production equation, from the compiled-build sources. Never hand-maintained.

WHY THIS EXISTS (register §1.-170; workflow research/model_build/dd_twin_port/WORKFLOW_dd_twin_FULL_FIDELITY_PORT.md §4).
AUSPAC's ledger is a LICENCE list -- it records which DIFFERENCES are excused. Under the charter
reset the mandate is to have no differences, so the artefact that is actually needed is a COVERAGE
list: for every equation production carries, does AUSPAC carry it, and if not, what blocks it.
Its absence is why four consecutive sessions inferred the work-list from IRF residuals instead of
reading it off the specification (§1.-166/-167/-168/-169).

WHAT IT DOES NOT DO. It does not decide the auspac<->production MAPPING. A name match is a
HYPOTHESIS: production's `ln_c_level` and AUSPAC's `AU_HH_COR` are the same equation and share no
characters, while `pQ_level` and `AU_PQ` look alike and are a CPI-for-VA-deflator substitution
(build_dbase.m:57). So the generator emits a CANDIDATE and reads the ADJUDICATED mapping from
coverage_map_pin.txt; anything unpinned reports UNADJUDICATED and is counted as such. That is the
same generated-plus-pinned shape as every other guard in auspac/aux/.

COLUMNS
  eq_name        the [name='...'] tag in au_pac.mod
  line           au_pac.mod line of the equation body -- the citation every later claim must carry
  lhs            left-hand-side variable
  section        nearest preceding banner comment (orientation only, never a verdict)
  in_regime0     TRUE if the equation survives the certified preprocessor build
  liveness       LIVE | REPORTING-ONLY | REGIME-GATED  (mechanical; see below)
  auspac_eq        the ADJUDICATED auspac counterpart, or ABSENT, or UNADJUDICATED
  relation       PORT (same object, production's coefficients) | SUBST (a DIFFERENT object stands in
                 -- counterpart present, fidelity NOT achieved) | PARTIAL (some terms only) |
                 MINT (production's INSULATED BELIEF VAR, reproduced in belief_core_eqns.inc, which
                 the joint model never cherrypicks -- the mint sees it, the simulated model does not) |
                 DDFORM (the `ll -> dd` rewrite folds production's equation into a named auspac one:
                 the QUANTITY is reproduced, the EQUATION is not -- gate G9, 2026-08-27) | ABSENT.
                 ⭑ COVERAGE COUNTS **PORT** ONLY. This column exists because "an equation is present"
                 and "production is reproduced" are different claims, and conflating them is how a
                 22 %-coverage model came to be described as a port (§1.-170).
  auspac_candidate the generator's name-normalisation guess -- a hypothesis, never a verdict
  blocker        NONE (every variable it reads already exists in AUSPAC -> PORTABLE NOW)
                 | UPSTREAM:<var,...> | UPSTREAM-LAG:<var,...> | DATA:<series> (from the pin)
                 | REGIME | -- (already ported)
                 ⛔⛔ THIS COLUMN HAS THREE DOCUMENTED FAILURE MODES, NOT ONE. Two are now fixed
                 mechanically; the first cannot be and must be checked by hand every time.
                   (1) ⚖ IT IS TEXT, NOT VALUES -- and it fails in BOTH directions. Seven measured
                       cases: `i_lh`(omega_lh=1 => the leg is x0), `ph_eq`(beta_phy=beta_phuc=
                       beta_rent_ph=0), `b_N`/`w_N`/`yf_N`(w_N_ss=0), `nfa_gdp`(kappa_nfa=0),
                       `dln_ib_star_bar` and `dln_ih_star_bar`(lambda_hyst=0), `dln_Q_nmk_dem`
                       (theta_dem_nmk=0).
                       ✅ THE ZERO DIRECTION IS NOW MECHANISED (2026-08-30, successor session).
                       `live_reads()` substitutes the COMPILED parameter values and DIFFERENTIATES:
                       an edge survives only if perturbing the variable moves the RHS. All SEVEN
                       cases above are re-derived with no hand input (control NC-E), including that
                       `dln_Q_nmk_dem`'s edge is a LAG. ⚠ ONE REFINEMENT: `w_N` does NOT read `i_N`
                       (:3278 reads `b_N`); it reaches it only through `b_N`. Prose was loose.
                       ⛔⛔ THE INVERSE DIRECTION IS **NOT** MECHANISED AND CANNOT BE FROM HERE:
                       a NON-ZERO coefficient proving a leg MISSING (`dln_c`'s chi_csup*s_crent,
                       `pi_w`'s kappa_spill*share_n_m) is a claim about the AUSPAC's equation, not
                       production's. Those stay hand-adjudicated from `model_facts.py`.
                       ⭐ WHY IT BELONGS IN `blocker` TOO, THOUGH §2(2) FORBIDS RELAXING IT FOR LAGS:
                       a lag is not a relaxation because `AU_X(-1)` still needs `AU_X` declared -- but
                       a ZERO COEFFICIENT IS NOT A LAG. The term is not in the equation at any lag,
                       so no name is needed. Both columns get the pruned set.
                   (2) ✅ FIXED: LAG-BLINDNESS. See `reads_contemp` -- it is fixed in `wave`, and
                       DELIBERATELY NOT in the existence test; a lag-only blocker is reported as
                       `UPSTREAM-LAG:` so it is visibly separable without being called portable.
                   (3) ✅ FIXED: SHOCK NAMES COUNTED AS UNPORTABLE READS. A production `eps_*` maps
                       to a auspac `res_*` residual and is NEVER a blocker. Six UNADJUDICATED rows
                       listed only shocks: `ln_nmk_resid` `pcm_f_level` `p_oil_usd_level`
                       `p_fuel_usd_level` `dln_wdr` `sup_rec_E`. Production `varexo` names are now
                       excluded from both the blocker and the wave computation.
  wave           the PORT ORDER, computed by topological levelling on the reference graph, NOT by
                 judgement: wave 1 = every variable it reads already exists in AUSPAC; wave k = it
                 becomes portable once waves 1..k-1 have landed. `wave 0` = already ported.
                 ⭑ This is the second half of the fix for "we inferred the work-list from IRF
                 residuals" (§1.-166..-169): the order falls out of the graph.
  n_reads        how many declared variables the RHS reads
  reads          those variables
  reads_contemp  ⭐⭐⭐ THE SAME SET WITH LAG INFORMATION KEPT (M6 STAGE 8 DEEP PUSH, 2026-08-30).
                 A name is CONTEMPORANEOUS if SOME occurrence in the RHS is not immediately followed
                 by a `(-k)`. `reads` is a plain token scan and records NO lag information, so a
                 predetermined reference was indistinguishable from a simultaneous one -- and
                 `reads` drove `blocker`, `wave` and Check C's `PORTABLE NOW`. Register §1.-206(2):
                 the only edge closing `dln_Q_nmk_dem -> ln_Q_nmk_dem -> yhat_nmk_dem ->
                 dln_Q_nmk_dem` is `- theta_dem_nmk*yhat_nmk_dem(-1)`, a LAG, and a predetermined
                 reference CAN NEVER BE A SIMULTANEITY. ONE such edge was reporting TWELVE rows
                 blocked.
                 ⛔⛔ WHICH COLUMN THE FIX BELONGS IN IS NOT THE SAME QUESTION FOR `wave` AND
                 `blocker`, AND THE DEEP-PUSH DRIVER'S A1 CONFLATED THEM. Amended before the edit
                 with the reason given (PREREG_DEEP_PUSH_PHASE_A.md):
                   `wave`    asks "must these port TOGETHER?"  -> a lag edge IS a relaxation. FIXED.
                   `blocker` asks "does AUSPAC CARRY the name?" -> a lag is NOT a relaxation:
                             `AU_X(-1)` cannot be written unless `AU_X` is declared.
                 ⭐ The decisive evidence is that `dln_Q_nmk_dem` LANDED `PARTIAL`: its
                 `blocker = UPSTREAM:yhat_nmk_dem` was CORRECT -- the leg had to be DROPPED for want
                 of `AU_YHAT_NMK_DEM` -- while its `wave = CYCLE` was false. Collapsing that blocker
                 to NONE would have replaced a true warning with a false all-clear.
  n_reads_contemp how many of them are contemporaneous

LIVENESS is the transitive test archive/aux/check_structural_claims.py already implements and the
pre-commit hook already trusts: a variable is DYNAMIC if it appears under a lead/lag operator, or is
read by something dynamic (fixpoint). An equation is REPORTING-ONLY when its LHS reaches no dynamic
variable through the reader graph. ⚠ Production's own comments have been WRONG about this twice
(ln_K_g, and the 2026-07-28 case) -- which is why the algorithm decides and no comment is trusted.
⚠ REPORTING-ONLY is a SORT ORDER, not an exemption: under the charter reset it still ports.
"""
import csv, json, math, os, random, re, sys

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
PROD = os.path.join(REPO, 'archive', 'au_pac.mod')
AUSPAC = os.path.join(REPO, 'auspac', 'model', 'consumption_joint.mod')
OUT  = os.path.join(REPO, 'auspac', 'aux', 'coverage_inventory.csv')
PIN  = os.path.join(REPO, 'auspac', 'aux', 'coverage_map_pin.txt')
# ⛔ THE COMPILED production object. Parameter VALUES are read from HERE and never parsed out of
# the .mod -- CLAUDE.md's "look model state up, don't grep for it". Production is READ-ONLY and
# frozen, so this cannot drift under us; the freshness question belongs to model_facts.py --check.
POBJ = os.path.join(REPO, 'auspac', 'ported', 'model_object.json')

# the CERTIFIED build's flags -- au_pac.mod:19-58 @#ifndef defaults, verified against
# model_object.json's stamp ("DYN_FLAGS empty => .mod @#ifndef defaults").
FLAGS = dict(REGIME=0, STRONG_TAYLOR=0, OPS=0, COMFX=0, PPPANCHOR=1, PFMODE=0, PF_T=400,
             PVMODE_yh=0, PVMODE_ugap=0, PVMODE_i=0, PVMODE_iuip=0, PVMODE_rlh=0)

# ⚠ MUST NOT require the closing ']' right after the name: AUSPAC tags a renamed target as
# [blockname='',name='AU_HH_TARGET', rename='AU_HH_TARGET_tmp->AU_HH_TARGET']. A first pass did
# require it and SILENTLY MISSED 18 of AUSPAC's 103 equations -- and the 85 it reported was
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


def macros(lines):
    """@#define NAME = "value" collected under the SAME condition stack preprocess() uses.

    ⚠ preprocess() marks EVERY `@#` line False -- they are directives, not equations -- so the
    defines cannot be recovered from its output. Missing this left `pi_w`'s `@{WAGE_PV}`
    unexpanded, and `pi_w` is the equation whose `gamma_w = 0` breaks SCC0 apart.
    """
    out, stack = {}, []
    for raw in lines:
        t = raw.strip()
        if not t.startswith('@#'):
            continue
        d = t[2:].strip()
        if d.startswith(('if ', 'if(')):
            c = _eval(d[2:])
            stack.append((c, c))
        elif d.startswith(('ifndef', 'ifdef')):
            stack.append((True, True))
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
        elif d.startswith('define') and all(c for c, _ in stack):
            m = re.match(r'define\s+(\w+)\s*=\s*"([^"]*)"', d)
            if m:
                out[m.group(1)] = m.group(2)
    return out


# ---- THE ZERO-EDGE PRUNE ----------------------------------------------------------------------
# ⭐⭐⭐ A TEXT EDGE MULTIPLIED BY EXACTLY ZERO IS NOT AN EDGE. §6.1 of the STAGE 8 driver
# catalogues seven cases where the `blocker` column read TEXT and a coefficient VALUE refuted it.
# `wave` and `scc` are built from the same text and nobody had asked them the same question --
# which is how `SCC0` was reported as ONE simultaneous block of FIFTEEN equations when
# `gamma_w = 0` (`pi_w` <- `pi_c`) and `alpha_pib = 0` (`pi_ib` <- `piQ`) make it FIVE and ten
# singletons.
#
# METHOD: substitute the compiled parameter values, evaluate the RHS at two points differing in
# ONE variable, keep the edge iff the value MOVES. The equations are linear in the variables, so
# the finite difference is EXACT -- this is a derivative, not a heuristic.
#
# ⚠ FAIL-SAFE, NOT FAIL-QUIET. An equation that cannot be differentiated keeps EVERY text edge and
# is COUNTED in the run summary. A pruner that silently drops rows is worse than one that fails
# (the TAG_RE lesson, register §1.-170(8)).
LAGSYM_RE = re.compile(r'([A-Za-z_]\w*)\s*\(\s*([+-]\s*\d+)\s*\)')
# `diff(x)` is Dynare's difference operator. Modelled as the IDENTITY: it preserves dependence on
# the contemporaneous symbol, which is the only thing this pass asks about. Four equations
# (ln_c_level, ln_ih_level, ln_ib_level_nm, ln_n_level_nm) die without it.
_FUNCS = {'log': math.log, 'exp': math.exp, 'sqrt': math.sqrt, 'abs': abs, 'diff': (lambda z: z)}


def _param_values():
    """the COMPILED production parameters. ⛔ Never parsed from the .mod -- CLAUDE.md's rule."""
    with open(POBJ) as fh:
        return {p['name']: p['value'] for p in json.load(fh)['param']}


def dead_reads(rhs, lhs, names, pval, macro):
    """Names in `rhs` whose coefficient is EXACTLY ZERO. (set, None) or (None, reason)."""
    expr = rhs.replace(';', ' ')
    for k, v in macro.items():
        expr = expr.replace('@{%s}' % k, v)
    if '@{' in expr:
        return None, 'unexpanded macro'
    expr = LAGSYM_RE.sub(lambda m: '%s__%s%d' % (m.group(1),
                                                 'L' if '-' in m.group(2) else 'F',
                                                 abs(int(m.group(2).replace(' ', '')))), expr)
    syms = sorted({t for t in re.findall(r'[A-Za-z_]\w*', expr)})
    unknown = [t for t in syms if t not in pval and t not in _FUNCS]
    rng = random.Random(1731)
    base = {t: rng.uniform(1.0, 2.0) for t in unknown}
    env = dict(pval); env.update(base); env.update(_FUNCS)
    try:
        f0 = eval(expr, {'__builtins__': {}}, env)
    except Exception as exc:
        return None, 'eval:%s' % type(exc).__name__
    # ⭐ ACCOUNT PER ROOT NAME, NOT PER SYMBOL. `x` and `x(-1)` are two symbols of ONE edge in the
    # reference graph, and the graph asks "does this equation depend on x AT ALL". So a root is
    # DEAD only if EVERY one of its occurrences is dead -- LIVE AT ANY LAG WINS. Getting this
    # backwards would prune `pi_w` off `pi_w(-1)`-style rows and understate the graph.
    live_root, seen_root = set(), set()
    for t in unknown:
        root = re.sub(r'__[LF]\d+$', '', t)
        if root not in names or root == lhs:
            continue
        seen_root.add(root)
        env2 = dict(env); env2[t] = base[t] + 1.0
        try:
            f1 = eval(expr, {'__builtins__': {}}, env2)
        except Exception:
            live_root.add(root)           # undifferentiable term -> FAIL SAFE, keep the edge
            continue
        if f1 != f0:
            live_root.add(root)
    return seen_root - live_root, None


def _eval(expr):
    e = expr.strip().replace('&&', ' and ').replace('||', ' or ').replace('!', ' not ')
    e = e.replace(' not =', ' !=')                  # undo damage to '!='
    try:
        return bool(eval(e, {'__builtins__': {}}, dict(FLAGS)))
    except Exception:
        return True                                  # unknown condition -> assume live, never silently drop


def declared(lines, live, kinds=('var', 'varexo')):
    """Declared names. `kinds` selects the declaration blocks to read.

    ⚠ `varexo` startswith-matches `var` too, so ORDER THE TEST LONGEST-FIRST when asking for one
    kind. `_decl_kind` below does that; do not inline a bare startswith here."""
    names, in_decl = set(), False
    for raw, ok in zip(lines, live):
        code = strip_comment(raw)
        if DECL_RE.match(code):
            in_decl = _decl_kind(code) in kinds
        if in_decl and ok:
            for t in re.findall(r'[A-Za-z_][A-Za-z0-9_]*', re.sub(r'\([^)]*\)', '', code)):
                if t not in ('var', 'varexo', 'parameters', 'log_deflator'):
                    names.add(t)
        if in_decl and ';' in code:
            in_decl = False
    return names


def _decl_kind(code):
    """'var' | 'varexo' | 'parameters' | None -- LONGEST KEYWORD FIRST."""
    t = code.strip()
    for k in ('varexo', 'parameters', 'var'):
        if t.startswith(k) and (len(t) == len(k) or not (t[len(k)].isalnum() or t[len(k)] == '_')):
            return k
    return None


# ⭐⭐⭐ THE LAG-AWARE READ SCAN (M6 STAGE 8 DEEP PUSH). A name counts as CONTEMPORANEOUS if SOME
# occurrence of it is NOT immediately followed by a `(-k)`. ⚠ "SOME", not "every": a RHS carrying
# both `x` and `x(-1)` is genuinely simultaneous in `x`, and a rule that demanded every occurrence
# be contemporaneous would DROP real simultaneity and understate the cycle. Control NC-C.
LAGREF_RE = re.compile(r'\b([A-Za-z_]\w*)\b(\s*\(\s*-\s*\d+\s*\))?')


def contemp_reads(rhs, lhs, names):
    out = set()
    for m in LAGREF_RE.finditer(rhs):
        if not m.group(2) and m.group(1) != lhs and m.group(1) in names:
            out.add(m.group(1))
    return out


def equations(lines, live, names, pval=None, macro=None):
    """[(eq_name, line, lhs, reads set, section)] -- a tag, then the body up to its ';'.

    ⭐ WITH `pval`/`macro` GIVEN, EDGES WHOSE COEFFICIENT IS EXACTLY ZERO ARE PRUNED from both
    `reads` and `reads_contemp` (see dead_reads). Without them the behaviour is the old pure-text
    scan -- which is what audit_port_claims.py wants, since it audits COEFFICIENTS and needs the
    unpruned token set. Each row carries `dead` (what was pruned) and `undiff` (fail-safe: the
    body could not be differentiated, so every text edge was KEPT and is counted in the summary).
    """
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
            contemp = contemp_reads(rhs, lhs, names) & reads
            dead, undiff = set(), ''
            if pval is not None:
                d, why = dead_reads(rhs, lhs, names, pval, macro or {})
                if d is None:
                    undiff = why                 # FAIL SAFE: keep every text edge, and COUNT it
                else:
                    dead = d & reads
                    reads = reads - dead
                    contemp = contemp - dead
            eqs.append(dict(name=m.group(1), line=j + 1, lhs=lhs, reads=reads,
                            reads_contemp=contemp, dead=dead, undiff=undiff,
                            section=section))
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



def _pin_duplicates():
    """{production eq_name: [auspac_eq(relation), ...]} for names pinned more than once."""
    seen = {}
    for raw in open(PIN):
        if raw.strip().startswith('#') or '|' not in raw:
            continue
        p = [x.strip() for x in raw.split('|')]
        if len(p) >= 2 and p[0]:
            seen.setdefault(p[0], []).append(f"{p[1]}({p[2] if len(p) > 2 else '?'})")
    return {k: v for k, v in seen.items() if len(v) > 1}


def read_pin():
    # ⚠⚠ LAST WRITER WINS, AND THAT IS A SILENT DEFECT WHEN A NAME IS PINNED TWICE.
    # The map is keyed by PRODUCTION equation name, so two rows for one production equation
    # leave only the second visible and the first is discarded WITHOUT A WORD. Measured
    # 2026-08-30 (M6 STAGE 8 DEEP PUSH): `ln_QN_gc_target` is pinned twice, at pin L119
    # against AU_G_O and at L157 against AU_QN_GC_TARGET. Both are PORT, so COVERAGE is
    # unaffected TODAY -- but if the two ever disagreed on `relation`, the file's own
    # adjudication would be decided by line order. Reported below; deliberately NOT made
    # blocking in the same session that found it, because a new failing leg has to be
    # validated against a clean baseline first. See DEEP_PUSH_LOG.md.
    m = {}
    if not os.path.isfile(PIN):
        return m
    for raw in open(PIN):
        if raw.strip().startswith('#') or '|' not in raw:
            continue
        p = [x.strip() for x in raw.split('|')]
        if len(p) >= 2 and p[0]:
            m[p[0]] = dict(auspac_eq=p[1], relation=p[2] if len(p) > 2 else '',
                           note=p[3] if len(p) > 3 else '')
    return m



def _scc(nodes, edges):
    """Strongly-connected components (iterative Tarjan). Singletons included, size 1."""
    idx, low, on, stk, out, counter = {}, {}, {}, [], [], [0]
    for root in nodes:
        if root in idx:
            continue
        work = [(root, iter(edges.get(root, ())))]
        idx[root] = low[root] = counter[0]; counter[0] += 1
        stk.append(root); on[root] = True
        while work:
            v, it = work[-1]
            pushed = False
            for wnode in it:
                if wnode not in idx:
                    idx[wnode] = low[wnode] = counter[0]; counter[0] += 1
                    stk.append(wnode); on[wnode] = True
                    work.append((wnode, iter(edges.get(wnode, ()))))
                    pushed = True
                    break
                if on.get(wnode):
                    low[v] = min(low[v], idx[wnode])
            if pushed:
                continue
            work.pop()
            if work:
                low[work[-1][0]] = min(low[work[-1][0]], low[v])
            if low[v] == idx[v]:
                comp = []
                while True:
                    x = stk.pop(); on[x] = False; comp.append(x)
                    if x == v:
                        break
                out.append(comp)
    return out


def main():
    pl = open(PROD).read().splitlines()
    plive = preprocess(pl)
    pnames = declared(pl, plive)
    # ⭐ A PRODUCTION SHOCK IS NEVER A BLOCKER. `eps_*` maps to an AUSPAC `res_*` residual by
    # construction, so a `varexo` name in the RHS says nothing about portability. Before this,
    # SIX UNADJUDICATED rows were reported blocked by shocks alone.
    pexo = declared(pl, plive, kinds=('varexo',))
    # ⭐ PRODUCTION equations are pruned of zero-coefficient edges; the AUSPAC's are NOT -- `teqs` is
    # used only to collect the names AUSPAC DECLARES, and pruning would drop declared names.
    pmac = macros(pl)
    pval = _param_values()
    peqs = equations(pl, plive, pnames, pval, pmac)
    pdyn = dynamic_set(pl, plive, pnames)

    readers = {}
    for e in peqs:
        for r in e['reads']:
            readers.setdefault(r, set()).add(e['lhs'])

    tl = open(AUSPAC).read().splitlines()
    tlive = [True] * len(tl)
    tnames = declared(tl, tlive)
    teqs = equations(tl, tlive, tnames)
    tvars = {e['lhs'] for e in teqs} | tnames
    # ⛔⛔ SORTED, AND THAT IS LOAD-BEARING. `tvars` is a SET, so iterating it directly makes
    # this dict comprehension's last-writer-wins NON-DETERMINISTIC whenever two AUSPAC names
    # normalise to the same key -- and norm() strips a trailing `_L` (line above), so
    # AU_IAD and AU_IAD_L both normalise to `iad`. The result was a 2-CYCLE: the generator
    # alternated `auspac_candidate` between the two on successive runs, which made Check C's
    # S1 ("committed == regenerated") IMPOSSIBLE TO SATISFY -- it reported "STALE, commit it"
    # forever, including immediately after committing. A guard that can never go green
    # trains you to ignore it (§1.-181(8)'s lesson, second occurrence).
    # ⭑ reverse=True makes the LEXICOGRAPHICALLY SMALLEST name the final writer, i.e. the
    # SHORTER un-suffixed one (AU_IAD over AU_IAD_L) -- deterministic, and the better guess.
    # ⚠ auspac_candidate is documented as "a hypothesis, never a verdict", so WHICH name wins
    # matters far less than that the same one wins every run.
    tnorm = {norm(v): v for v in sorted(tvars, reverse=True)}

    pin = read_pin()
    # production VARIABLE -> the relation pinned for the equation that DEFINES it. Keyed on the
    # LHS, not the equation name: `blocker` lists variables, and def_p_IB_level defines p_IB_level.
    pin_rel = {}
    for e in peqs:
        p = pin.get(e['name'], {})
        rel = (p.get('relation') or '').split('-')[0]
        if rel in ('PORT', 'SUBST', 'PARTIAL', 'DDFORM') and e['lhs']:
            pin_rel[e['lhs']] = rel
    rows = []
    for e in peqs:
        cand = tnorm.get(norm(e['lhs'] or e['name']), '')
        p = pin.get(e['name'], {})
        auspac_eq = p.get('auspac_eq') or ('UNADJUDICATED' if not p else 'ABSENT')
        relation = p.get('relation') or ('UNADJUDICATED' if not p else 'ABSENT')
        liveness = 'LIVE' if (e['lhs'] in pdyn or reaches_dynamic(e['lhs'], readers, pdyn)) \
                   else 'REPORTING-ONLY'
        # blocker: mechanical part only. DATA:* comes from the pin.
        if auspac_eq not in ('ABSENT', 'UNADJUDICATED'):
            blocker = '--'
        elif p.get('relation', '').startswith('DATA'):
            blocker = p['relation']
        else:
            # ⭐ EXISTENCE, not simultaneity: a name read only at a LAG still has to be DECLARED,
            # so it stays in `missing`. It is reported under a DISTINCT prefix so the two are
            # separable without either being called portable. See the `blocker` column doc.
            #
            # ⭐⭐⭐ EXISTENCE IS DECIDED BY THE PIN FIRST, AND BY norm() ONLY AS A FALLBACK
            # (2026-08-30, successor session). `norm()` strips AUSPAC's `AU_` PREFIX but not
            # production's `_au` SUFFIX, so norm('pibar_au')='pibar_au' never matched
            # norm('AU_PIBAR')='pibar' -- and `pibar_au` has been pinned PORT to AU_PIBAR, live in
            # policy.mod:142, throughout. MEASURED: 92 blocker entries across 66 equations named an
            # upstream the pin ITSELF asserts is present. Larger than all three Phase-A defects
            # combined. ⛔ NOT CIRCULAR: coverage_map_pin.txt is a hand-adjudicated RULING file and
            # Check C's S2 independently verifies every name it cites is real on BOTH sides. The
            # heuristic about names is what failed; the adjudication is what is trusted.
            missing = sorted(r for r in e['reads']
                             if norm(r) not in tnorm and r not in pexo
                             and pin_rel.get(r, '') not in ('PORT', 'DDFORM'))
            # ⛔⛔ AND THE SPLIT THAT MUST NOT BE COLLAPSED. The pin's `relation` says WHAT KIND of
            # counterpart exists, and PORT is the only kind that makes the upstream usable:
            #   PORT/DDFORM  the name is there AND faithful               -> not a blocker
            #   SUBST        the name is there, THE OBJECT IS NOT PRODUCTION'S  -> still blocks
            #   PARTIAL      the name is there, THE EQUATION IS INCOMPLETE      -> still blocks
            # The last two get their own prefix rather than being folded into plain UPSTREAM:,
            # because "AUSPAC has no such name" and "AUSPAC has a SUBSTITUTE for it" are
            # different problems with different fixes. ⭐ Same idiom, and same reason, as
            # UPSTREAM-LAG: §2(2)'s decisive case was that collapsing dln_Q_nmk_dem's blocker to
            # NONE "would have replaced a true warning with a false all-clear".
            # ⚠ 21 of these are pQ_level_nm / pQ_level_nm_cyc -- THE VA-DEFLATOR IMPOSSIBILITY.
            # Naming it in the column is the point: not "blocked", but "blocked by the one thing
            # AUSPAC's panel cannot supply" (build_dbase.m:57, AU_PQ is au_cpi).
            subst_only = missing and all(pin_rel.get(r, '') in ('SUBST', 'PARTIAL')
                                         for r in missing)
            lag_only = missing and not (set(missing) & e['reads_contemp'])
            blocker = ('NONE' if not missing else
                       ('UPSTREAM-SUBST:' if subst_only else
                        'UPSTREAM-LAG:' if lag_only else 'UPSTREAM:') + ','.join(missing[:6]))
        rows.append(dict(eq_name=e['name'], line=e['line'], lhs=e['lhs'], section=e['section'],
                         in_regime0='TRUE', liveness=liveness, auspac_eq=auspac_eq,
                         relation=relation, auspac_candidate=cand, blocker=blocker,
                         wave='', n_reads=len(e['reads']), reads=' '.join(sorted(e['reads'])),
                         n_reads_contemp=len(e['reads_contemp']),
                         reads_contemp=' '.join(sorted(e['reads_contemp'])),
                         dead_edges=' '.join(sorted(e['dead'])), undiff=e['undiff']))

    # ---- topological levelling on the CONDENSATION -------------------------------------------
    # ⭐⭐⭐ WAVE IS COMPUTED FROM THE CONTEMPORANEOUS SET, AND FROM NOTHING ELSE. `wave` asks
    # "must these equations port TOGETHER?", and a predetermined reference can never be a
    # simultaneity -- so a lag edge must not manufacture a `CYCLE`. Production shocks are excluded
    # for the same reason they are excluded from `blocker`: they are never ported, they are
    # re-issued as AUSPAC `res_*`.
    #
    # ⭐⭐⭐ AND `CYCLE` IS NOT ONE VERDICT, IT IS THREE, WHICH IS WHY THE OLD COLUMN WAS UNUSABLE
    # FOR SCOPING (M6 STAGE 8 DEEP PUSH, 2026-08-30). Levelling alone cannot separate
    #   (a) an equation genuinely inside a simultaneous block -- it ports WITH the block;
    #   (b) an equation merely QUEUED BEHIND one -- it ports on its own, AFTER the block;
    #   (c) an equation reading a name NOTHING defines -- genuinely, structurally blocked.
    # The old column called all three `CYCLE`. Measured here: of 83 such rows, exactly ONE
    # 19-equation block is real (the nominal price/cost core) and 64 were only queued behind it.
    # So: condense the strongly-connected components FIRST, then level the condensation. Every
    # row then gets a finite wave, `scc` names the block it must port with, and `BLOCKED` means
    # what it says.
    have = {v for v in tnorm}                       # normalised names AUSPAC already carries
    lhs_norm = {r['eq_name']: norm(r['lhs']) for r in rows}
    reads_norm = {r['eq_name']: {norm(x) for x in r['reads_contemp'].split()
                                 if x not in pexo} for r in rows}
    for r in rows:
        r['wave'] = 0 if r['relation'] == 'PORT' else None
        r['scc'] = ''
        if r['relation'] == 'PORT':
            have.add(lhs_norm[r['eq_name']])

    todo = [r for r in rows if r['wave'] is None]
    defines = {}                                    # normalised lhs -> the rows that define it
    for r in todo:
        defines.setdefault(lhs_norm[r['eq_name']], []).append(r['eq_name'])
    byname = {r['eq_name']: r for r in rows}

    # dependency edges among the not-yet-ported rows, on names AUSPAC does NOT already carry
    dep = {r['eq_name']: {t for x in reads_norm[r['eq_name']] if x not in have
                          for t in defines.get(x, []) if t != r['eq_name']} for r in todo}
    # a read that neither AUSPAC carries nor any production equation defines can never be met
    unmet = {r['eq_name']: {x for x in reads_norm[r['eq_name']]
                            if x not in have and x not in defines} for r in todo}

    comp = _scc([r['eq_name'] for r in todo], dep)
    cid, cname = {}, {}
    for k, c in enumerate(sorted(comp, key=lambda c: (-len(c), sorted(c)[0]))):
        for n in c:
            cid[n] = k
        cname[k] = c
    # a component is BLOCKED if any member has an unmeetable read, or depends on a blocked one
    blocked = {k for k, c in cname.items() if any(unmet[n] for n in c)}
    changed = True
    while changed:
        changed = False
        for k, c in cname.items():
            if k in blocked:
                continue
            if any(cid[t] in blocked for n in c for t in dep[n]):
                blocked.add(k); changed = True

    w, done = 0, set()
    while True:
        w += 1
        newly = [k for k, c in cname.items()
                 if k not in done and k not in blocked
                 and all(cid[t] in done or t in c for n in c for t in dep[n])]
        if not newly or w > 60:
            break
        for k in newly:
            for n in cname[k]:
                byname[n]['wave'] = w
                if len(cname[k]) > 1:
                    byname[n]['scc'] = f'SCC{k}({len(cname[k])})'
            done.add(k)
    for k in blocked:
        for n in cname[k]:
            byname[n]['wave'] = 'BLOCKED'
            byname[n]['scc'] = f'SCC{k}({len(cname[k])})' if len(cname[k]) > 1 else ''
    for r in rows:
        if r['wave'] is None:
            r['wave'] = 'BLOCKED'                    # levelling stalled: report it, never hide it

    with open(OUT, 'w', newline='') as f:
        w = csv.DictWriter(f, fieldnames=list(rows[0].keys()))
        w.writeheader()
        w.writerows(rows)

    n = len(rows)
    liv = sum(r['liveness'] == 'LIVE' for r in rows)
    adj = sum(r['auspac_eq'] not in ('UNADJUDICATED',) for r in rows)
    prt = sum(r['relation'] == 'PORT' for r in rows)
    sub = sum(r['relation'].startswith('SUBST') for r in rows)
    par = sum(r['relation'].startswith('PARTIAL') for r in rows)
    ddf = sum(r['relation'].startswith('DDFORM') for r in rows)
    mnt = sum(r['relation'].startswith('MINT') for r in rows)
    now = sum(r['blocker'] == 'NONE' for r in rows)
    print(f"coverage_inventory.csv written: {n} production equations in the REGIME=0 build")
    print(f"  LIVE {liv}   REPORTING-ONLY {n-liv}")
    # ⭐ THE ZERO-EDGE PRUNE, REPORTED. A text edge multiplied by exactly 0 is not an edge; these
    # counts are how you see the prune working rather than trusting that it did.
    ndead = sum(len(r['dead_edges'].split()) for r in rows)
    neqd  = sum(1 for r in rows if r['dead_edges'])
    nund  = sum(1 for r in rows if r['undiff'])
    print(f"  ZERO-EDGE PRUNE: {ndead} edge(s) in {neqd} equation(s) dropped -- production's"
          f" coefficient is EXACTLY 0, so the edge is not in the graph (see `dead_edges`)")
    if nund:
        print(f"  ⚠ FAIL-SAFE: {nund} equation(s) could not be differentiated and KEPT every text"
              f" edge: {' '.join(r['eq_name'] for r in rows if r['undiff'])}")
    else:
        print(f"  ✅ every equation differentiated; 0 fail-safe rows")
    print(f"  mapping ADJUDICATED {adj}/{n}   (UNADJUDICATED {n-adj})")
    print(f"  COVERAGE (relation=PORT) {prt}/{n} = {100.0*prt/n:.1f} %"
          f"   [+ SUBST {sub}, PARTIAL {par} -- counterpart present, fidelity NOT achieved]")
    print(f"  DDFORM {ddf} -- the `ll -> dd` rewrite folds production's equation into a named auspac"
          f" one (gate G9); the QUANTITY is reproduced, not the EQUATION. NEVER added to COVERAGE.")
    print(f"  MINT {mnt} -- production's INSULATED BELIEF VAR (au_pac.mod:2075-2109), reproduced in"
          f" auspac/blocks/belief_core_eqns.inc, which the joint model NEVER cherrypicks (M6 STAGE"
          f" 8a). The mint sees production's equation; the simulated model does not. NOT COVERAGE.")
    print(f"  PORTABLE NOW (every variable it reads already exists in AUSPAC) {now}")
    print(f"  ⚠ PORTABLE NOW is the `blocker == NONE` TEXT column and fails in BOTH directions"
          f" (six measured cases). A one-hop closure over the reference graph returns ~44, not {now}."
          f" DO NOT SCOPE FROM IT.")
    from collections import Counter
    wc = Counter(str(r['wave']) for r in rows)
    order = sorted((k for k in wc if k.isdigit()), key=int)
    print("  PORT ORDER (topological levelling on the SCC CONDENSATION of the contemporaneous graph):")
    print("    " + '  '.join(f"wave {k}: {wc[k]}" for k in order)
          + (f"  |  BLOCKED (reads a name nothing defines): {wc.get('BLOCKED',0)}"
             if wc.get('BLOCKED') else '  |  BLOCKED: 0'))
    blocks = Counter(r['scc'] for r in rows if r['scc'])
    if blocks:
        print("  SIMULTANEOUS BLOCKS (these port TOGETHER; every other row ports on its own):")
        for k, n in sorted(blocks.items(), key=lambda kv: -kv[1]):
            waves = {str(r['wave']) for r in rows if r['scc'] == k}
            print(f"    {k}  {n} equation(s)  at wave {'/'.join(sorted(waves))}")
    else:
        print("  SIMULTANEOUS BLOCKS: none -- the contemporaneous graph is a DAG")
    dupes = _pin_duplicates()
    if dupes:
        print(f"  ⚠ ADVISORY -- {len(dupes)} production equation(s) pinned MORE THAN ONCE in "
              f"coverage_map_pin.txt. read_pin() is last-writer-wins, so the earlier row(s) are")
        print(f"    silently discarded. Not blocking, but the file is adjudicating by line order:")
        for k, v in sorted(dupes.items()):
            print(f"      {k}  ->  {' | '.join(v)}")
    print(f"  auspac equations parsed: {len(teqs)}")
    return 0


if __name__ == '__main__':
    sys.exit(main())
