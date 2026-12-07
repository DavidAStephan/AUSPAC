#!/usr/bin/env python3
"""check_paper_dims.py -- Check I: the paper's DIMENSION claims vs the compiled model.

Motivation (register §1.-14(D), 2026-08-06): the paper carried "410 endogenous / 642
parameters" in five places including the abstract for a week after the counts became
421/700, because Check F reads IRF pins and Check G reads parameter VALUES, and neither
reads a dimension. A same-day sweep (2026-08-07) then found FIVE MORE stale sites the
hand sweep had missed (C_variables 410, S11 410/642, S07 410/93/642, D_parameters
507/642, S01 "359 equations"). A claim class with no guard rots; this is its guard.

Authority: auspac/ported/model_object.json (counts + param names). Derived quantities:
  endo 421 = declared 373 + auxiliaries 48 (35 endogenous-lag + 13 diff-operator);
  param 700 = 565 non-h-vector (Appendix D Table 1) + 135 h_pac_* weights (Table 2);
  authored equations = declared endo count (one tagged equation per declared variable).

Scans documentation/rdp .tex prose (main.tex, sections/, appendix/ top level; NOT
appendix/gen -- generated, guarded by check_appendix_tables -- and NOT appendix/B_parts
-- equation maths, guarded by check_appendix_b). LaTeX comments are stripped; a line
containing [superseded] is exempt (Check G's convention for deliberate historical
quotes), and "then-<n>" constructions are exempt as self-declared history.

Exit 0 = PASS, 1 = FAIL, 2 = WARN (stale model object -- claims checked against a
stamp that predates the current au_pac.mod).

Run: python3 auspac/aux/check_paper_dims.py
"""
import json, re, os, sys, glob, subprocess

ROOT = os.getcwd()
def rp(*a): return os.path.join(ROOT, *a)

MODEL_OBJ = rp('auspac', 'ported', 'model_object.json')
# ⭑ THE SECOND MODEL OBJECT (§1.-133). Since the cutover the RDP describes TWO forms, and its
# §2.7 "Two Model Forms" subsection states the dd/PF AUSPAC's own dimensions. Check I had no
# concept of a second model and read them as stale PRODUCTION claims: on its first run after
# that subsection landed it reported four FAILs -- "claims 129 endogenous; live [378, 430]" --
# which are not defects but a guard asking the wrong authority.
# ⛔ THE FIX IS A RE-SCOPE, NOT A WEAKENING, and it is §1.-127's own move for Checks J and M:
# a AUSPAC-SCOPED claim is checked against the AUSPAC object, with FULL teeth -- it must match the
# AUSPAC's compiled counts exactly. Removing AUSPAC's dimensions from the paper (hiding the
# AUSPAC again) or re-pointing Check I wholesale (losing the 36 production claims it correctly
# guards) were the two alternatives, and both are worse.
AUSPAC_OBJ = rp('auspac', 'aux', 'auspac_model_object.json')
MOD_FILE = rp('archive', 'au_pac.mod')
AUSPAC_MOD = rp('auspac', 'model', 'consumption_joint.mod')
# ⭐ RE-POINTED 2026-09-29 (register §1.-696). (1) The dd object's FRESHNESS is now checked against consumption_joint.mod, as the
# reference's always was: until today a stale AUSPAC object would have certified the paper's dd counts against the wrong model.
# (2) The scope marker is no longer only the word 'AUSPAC': since RDP1 the paper names the model of record 'the dd model',
# 'dd-form' or 'model of record'. A dd claim written without 'AUSPAC' would have been judged against the reference and failed loud;
# the markers below scope it correctly. The reference is FROZEN (§1.-695), so its counts can no longer move.
AUSPAC_MARKERS = re.compile(r'\bauspac\b|\bdd[- ]form\b|\bdd model\b|model of record', re.I)
REF_MARKERS = re.compile(r'\bll\b|feature reference|au_pac', re.I)
RDP = rp('documentation', 'rdp')


def tex_files():
    out = [os.path.join(RDP, 'main.tex')]
    out += sorted(glob.glob(os.path.join(RDP, 'sections', '*.tex')))
    out += sorted(glob.glob(os.path.join(RDP, 'appendix', '*.tex')))
    # programme RW (register §1.-1244, 2026-12-07): the FR-BDF-ordered rewrite (main_rw.tex over sections_rw/ and appendix/detail/) is
    # checked now, not only at its landing, so its dimension claims cannot drift while both papers exist.
    out += [os.path.join(RDP, 'main_rw.tex')]
    out += sorted(glob.glob(os.path.join(RDP, 'sections_rw', '*.tex')))
    out += sorted(glob.glob(os.path.join(RDP, 'appendix', 'detail', '*.tex')))
    return [f for f in out if os.path.exists(f)]


def normalize(line):
    # strip comments (unescaped %), unwrap emphasis, tie ~, drop math dollars
    line = re.sub(r'(?<!\\)%.*$', '', line)
    line = re.sub(r'\\(?:textbf|mathbf|emph|textit|textsc)\{([^{}]*)\}', r'\1', line)
    return line.replace('~', ' ').replace('$', '')


def auspac_scoped(lines, i):
    """Is the dimension claim on line i a claim about the AUSPAC?

    The marker is the word 'auspac' on the claim's own line or the two above it -- the same
    context-window convention `check_auspac_irf` uses for `[superseded]`, and needed for the
    same reason: a claim wraps across lines, and this one does. ('AUSPAC compiles to
    \textbf{129 endogenous variables} (80 declared, 49 preprocessor / auxiliaries),
    \textbf{47 exogenous shocks} and \textbf{240 parameters}' spans two lines, and only the
    first says 'auspac'.)

    ⚠ DELIBERATELY OVER-INCLUSIVE IN THE SAFE DIRECTION, the Check M / Check J doctrine: a
    PRODUCTION dimension claim never contains the word 'auspac', so a false scope-in costs a
    claim being checked against AUSPAC object -- where it then FAILS unless it happens to
    match AUSPAC exactly. It cannot silently pass.
    """
    # When a window names BOTH models ("This subsection describes the ll feature reference; the model of record's dimensions are
    # stated in ..."), the marker NEAREST the claim decides. Measured 2026-09-29: S02_overview.tex:293 is the one such site.
    win = ' '.join(lines[max(0, i - 3):i])
    dd = [m.end() for m in AUSPAC_MARKERS.finditer(win)]
    ref = [m.end() for m in REF_MARKERS.finditer(win)]
    if not dd:
        return False
    return not ref or max(dd) > max(ref)


def build_rules(mo):
    counts = mo['counts']
    hvec = sum(1 for p in mo['param'] if p['name'].startswith('h_pac_'))
    endo, orig, aux, exo, param = (counts['endo'], counts['orig_endo'], counts['aux'],
                                   counts['exo'], counts['param'])
    # AUSPAC object records aux NAMES but not Dynare's type codes, so the split is derived
    # from the name prefix there -- stated rather than silently defaulted.
    if mo['aux'] and 'type' in mo['aux'][0]:
        aux_diff = sum(1 for a in mo['aux'] if a['type'] in (8, 9))
    else:
        aux_diff = sum(1 for a in mo['aux'] if a['name'].startswith('AUX_DIFF'))
    aux_lag = aux - aux_diff
    N = r'(?<![\d.])(\d+)'   # standalone integer: not a decimal fragment
    return [
        # (rule name, regex with ONE capturing group, allowed values)
        ('endogenous', re.compile(N + r'\s+(?:compiled\s+)?endogenous\b(?!-lag)'),
         {endo, orig}),
        ('declared', re.compile(N + r'(?:\s+are)?\s+declared\s+(?:endogenous|in\b)'), {orig}),
        ('auxiliaries', re.compile(N + r'(?:\s+\w+){0,2}\s+auxiliar'), {aux}),
        ('aux-lag', re.compile(N + r'\s+(?:for\s+)?endogenous[- ]lag'), {aux_lag}),
        ('aux-diff', re.compile(N + r'\s+(?:for\s+)?(?:\\texttt\{)?diff'), {aux_diff}),
        ('exogenous', re.compile(N + r'\s+exogenous'), {exo}),
        ('shocks', re.compile(N + r'\s+(?:exogenous\s+)?shocks'), {exo}),
        ('parameters', re.compile(N + r'\s+(?:\\texttt\{[^}]*\}\s+)?parameters'),
         {param, param - hvec, hvec}),
        ('h-vector weights', re.compile(N + r'\s+belief-VAR\s+.?h.?-vector'), {hvec}),
        ('equations', re.compile(N + r'\s+(?:authored\s+)?equations'), {orig}),
        ('dims-triple', re.compile(N + r'/(\d+)/(\d+)\s+dimensions'),
         {(endo, exo, param)}),
    ]


def main():
    if not os.path.exists(MODEL_OBJ):
        print(f"[FAIL] Check I: {MODEL_OBJ} missing -- run export_model_object.m")
        return 1
    mo = json.load(open(MODEL_OBJ))
    rules = build_rules(mo)
    auspac_rules = None
    if os.path.exists(AUSPAC_OBJ):
        auspac_rules = build_rules(json.load(open(AUSPAC_OBJ)))

    stale = False
    proc = subprocess.run(['git', 'hash-object', MOD_FILE], capture_output=True, text=True)
    if proc.stdout.strip() != mo['stamp']['mod_sha1']:
        stale = True
    auspac_stale = False
    if auspac_rules is not None:
        tproc = subprocess.run(['git', 'hash-object', AUSPAC_MOD], capture_output=True, text=True)
        auspac_stale = tproc.stdout.strip() != (json.load(open(AUSPAC_OBJ)).get('stamp') or {}).get('mod_sha1')

    failures = []
    checked = 0
    auspac_checked = 0
    for path in tex_files():
        rel = os.path.relpath(path, ROOT)
        lines = open(path).read().split('\n')
        for i, raw in enumerate(lines, 1):
            if '[superseded]' in raw:
                continue
            line = normalize(raw)
            line = re.sub(r'then-\d+', 'then-', line)  # self-declared historical count
            use = rules
            is_auspac = auspac_rules is not None and auspac_scoped(lines, i)
            if is_auspac:
                use = auspac_rules
            for name, rx, allowed in use:
                for m in rx.finditer(line):
                    checked += 1
                    got = tuple(int(g) for g in m.groups()) if len(m.groups()) > 1 \
                        else int(m.group(1))
                    if is_auspac:
                        auspac_checked += 1
                    if got not in allowed:
                        failures.append((rel, i, name, got, sorted(allowed, key=str),
                                         raw.strip()[:100], is_auspac))
    for rel, i, name, got, allowed, ctx, is_auspac in failures:
        which = 'auspac_model_object.json' if is_auspac else 'model_object.json'
        print(f"[FAIL] Check I: {rel}:{i} claims {got} {name}; live {allowed} [{which}]\n"
              f"       | {ctx}")
    if failures:
        return 1
    if stale:
        print(f"[WARN] Check I: {checked} dimension claims consistent, but model_object.json "
              "is STALE vs au_pac.mod -- re-run export_model_object and re-check")
        return 2
    if auspac_stale:
        print(f"[WARN] Check I: {checked} dimension claims consistent, but auspac_model_object.json is STALE vs "
              "auspac/model/consumption_joint.mod -- re-run export_auspac_model_object (the battery's export leg) and re-check")
        return 2
    # ⭑ NEGATIVE CONTROL, non-negotiable 7: a re-scope that cannot be seen FAILING is
    # indistinguishable from an exemption. Assert AUSPAC rules reject production's counts.
    ctrl = 'n/a'
    if auspac_rules is not None:
        tc = json.load(open(AUSPAC_OBJ))['counts']
        prod_endo = mo['counts']['endo']
        endo_rule = next(a for n, _, a in auspac_rules if n == 'endogenous')
        ctrl = str(prod_endo not in endo_rule and tc['endo'] in endo_rule)
    print(f"[PASS] Check I: {checked} dimension claims checked ({auspac_checked} of them "
          f"AUSPAC-scoped against auspac_model_object.json), all consistent")
    print(f"       negative control -- AUSPAC rules REJECT production's endo count "
          f"and ACCEPT AUSPAC's : {ctrl}")
    return 0


if __name__ == '__main__':
    sys.exit(main())
