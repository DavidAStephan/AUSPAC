#!/usr/bin/env python3
"""make_appendix_tables.py -- Stage 2 of the Appendix C/D generator pipeline
(research/paper_rdp/rdp_fix_2026-07-31/C_appendix_generators.md §2.2-2.5).

python3, MATLAB-free, no Dynare compile. Reads:
  archive/aux/model_object.json                       (Stage 1 output -- names + values, authoritative)
  documentation/rdp/_inventory/var_glossary.tsv       (curated side-file: endo/exo descriptions)
  documentation/rdp/_inventory/param_glossary.tsv     (curated side-file: parameter descriptions/status)
  archive/au_pac.mod                                    (R5/P4 fallback: inline comments, read-only)
  documentation/rdp/_inventory/undescribed_backlog.txt (shrink-only ratchet pin; see §2.2)

Writes:
  documentation/rdp/appendix/gen/C_variables_body.tex
  documentation/rdp/appendix/gen/D1_parameters_body.tex
  documentation/rdp/appendix/gen/D2_hvectors_body.tex
  documentation/rdp/appendix/gen/D_parameters_values.tsv   (sidecar for check 4.4)
  research/paper_rdp/rdp_fix_2026-07-31/appendix_completeness.txt

Run: python3 archive/aux/make_appendix_tables.py [--repin]
Exit 0 = PASS, 2 = WARN (known [undescribed] debt, build proceeds), 1 = FAIL.
"""
import json, re, os, sys, subprocess

ROOT = os.getcwd()
def rp(*a): return os.path.join(ROOT, *a)

MODEL_OBJ = rp('archive', 'aux', 'model_object.json')
MOD_FILE = rp('archive', 'au_pac.mod')
VAR_GLOSS = rp('documentation', 'rdp', '_inventory', 'var_glossary.tsv')
PARAM_GLOSS = rp('documentation', 'rdp', '_inventory', 'param_glossary.tsv')
BACKLOG = rp('documentation', 'rdp', '_inventory', 'undescribed_backlog.txt')
GEN_DIR = rp('documentation', 'rdp', 'appendix', 'gen')
COMPLETENESS = rp('research', 'paper_rdp/rdp_fix_2026-07-31', 'appendix_completeness.txt')

STATUS_CODES = {'Est', 'Cal', 'Imp', 'Cmp', 'Cal-D'}

D1_GROUP_ORDER = [
    "Balanced-growth-path and trend parameters", "PAC discount factor", "Consumption PAC",
    "Housing investment PAC", "Business investment PAC (non-mining)", "Non-mining VA-price PAC",
    "Non-mining employment PAC", "Monetary and financial", "Wages and prices",
    "Production and supply", "Capital and investment", "Labour market", "Housing market",
    "Wealth and income", "Trade and external", "Import and export deflators", "FX and commodity",
    "Fiscal", "Sector expenditure weights (calibrated)", "Satellite forecaster parameters",
    "Miscellaneous and I-O",
]

PAC_BLOCK_LABEL = {
    'c': 'consumption', 'ih': 'housing investment', 'ib_nm': 'business investment (non-mining)',
    'ib_m': 'mining investment', 'n_nm': 'employment (non-mining)', 'pQ_nm': 'non-mining VA-price',
}

# ---------------------------------------------------------------------------
def esc_tt(name):
    """Escape a bare code name for \\texttt{}: only '_' -> '\\_'."""
    return name.replace('_', '\\_')

def esc_prose(s):
    """R5/P4 fallback text is harvested live from raw .mod comments (NOT authored LaTeX,
    unlike a curated side-file row or the original C/D content) -- escape the LaTeX-special
    characters seen in that corpus (%, &, #, $, bare _) so a live-harvested comment cannot
    silently break a row. Mirrors seed_side_files.py's tex_escape_prose (kept as a separate
    copy: this path runs at GENERATION time on names with no side-file row at all, so it
    cannot depend on the seeder having already run).

    $ was added 2026-08-06: ag_xag_c's .mod comment reads "VA content per $ of farm
    exports", and a bare $ opens math mode, so check_balanced() aborted the whole
    generation run. That is the guard working as designed -- but the fix belongs here,
    because the next currency-denominated comment would hit it again."""
    s = s.replace('\\', r'\textbackslash{}')
    s = s.replace('%', r'\%').replace('&', r'\&').replace('#', r'\#').replace('$', r'\$')
    return s.replace('_', r'\_')

# --- Unicode -> LaTeX transliteration -------------------------------------
# Descriptions reach this generator from three corpora (curated side-file rows,
# parameters_db.md, raw .mod comments) that are all UTF-8 prose, not LaTeX. The paper
# builds with the T1/ec fonts, which have no glyph for U+2190/2192/2212/0394/03C0/03C1/
# 2248/00B1/2014. TeX does not fail on those -- it emits "Missing character" to the log
# and DROPS THEM FROM THE PDF. That is silent corruption of meaning, not just of
# typography: a dropped U+2212 turns "= -a_c_pi" into "= a_c_pi" and "PV(dq)~-5" into
# "PV(dq)~5". Measured on the 2026-07-27 generation: 67 characters dropped across 59
# rows of D1, 15 of them minus signs. So every emitted row is transliterated here, and
# any UNMAPPED non-ASCII codepoint raises rather than being written -- silent dropping is
# the exact defect this function exists to prevent.
TRANSLIT_SEQ = [
    ('π̂', r'$\hat{\pi}$'),   # pi + combining circumflex
    ('q̂',      r'$\hat{q}$'),
]
TRANSLIT = {
    '−': r'$-$',        '←': r'$\leftarrow$',  '→': r'$\rightarrow$',
    'Δ': r'$\Delta$',   'π': r'$\pi$',         'ρ': r'$\rho$',
    '≈': r'$\approx$',  '±': r'$\pm$',         '—': '---',
    '–': '--',          '×': r'$\times$',      '÷': r'$\div$',
    '²': r'$^{2}$',     'ŷ': r'$\hat{y}$',     '≤': r'$\leq$',
    '≥': r'$\geq$',     '≠': r'$\neq$',        'λ': r'$\lambda$',
    '§': r'\S{}',
    'β': r'$\beta$',    'α': r'$\alpha$',      'σ': r'$\sigma$',
    'θ': r'$\theta$',   'κ': r'$\kappa$',      'φ': r'$\varphi$',
    ' ': ' ',           '’': "'",              '‘': "'",
    '“': "``",          '”': "''",             '…': r'\ldots{}',
    # the .mod's own caution marker. No T1 glyph, so it is rendered as a word rather
    # than dropped -- in these comments the marker carries meaning, not decoration.
    '⚠': r'\textbf{NB:}',
}
def translit(s):
    """Replace every non-ASCII codepoint with a T1-safe LaTeX equivalent; raise on any
    codepoint with no mapping (see the note above -- never drop silently)."""
    for seq, rep in TRANSLIT_SEQ:
        s = s.replace(seq, rep)
    out = []
    for ch in s:
        if ord(ch) < 128:
            out.append(ch)
        elif ch in TRANSLIT:
            out.append(TRANSLIT[ch])
        else:
            raise SystemExit(
                f"make_appendix_tables: unmapped non-ASCII U+{ord(ch):04X} ({ch!r}) in a row "
                f"about to be written. Add it to TRANSLIT rather than letting TeX drop it.\n"
                f"  offending row: {s[:200]}")
    return ''.join(out)

BRACE_DOLLAR_RE = re.compile(r'[${}]')
def check_balanced(cell, ctx):
    """R3/§3: validate balanced $ and {} per cell. FAIL (raise) on imbalance."""
    depth = 0
    dollar_open = False
    i = 0
    while i < len(cell):
        c = cell[i]
        if c == '\\' and i + 1 < len(cell):
            i += 2; continue
        if c == '{':
            depth += 1
        elif c == '}':
            depth -= 1
            if depth < 0:
                raise ValueError(f"UNBALANCED BRACES in {ctx}: {cell!r}")
        elif c == '$':
            dollar_open = not dollar_open
        i += 1
    if depth != 0:
        raise ValueError(f"UNBALANCED BRACES in {ctx}: {cell!r}")
    if dollar_open:
        raise ValueError(f"UNBALANCED $ in {ctx}: {cell!r}")

# ---------------------------------------------------------------------------
def load_model_object():
    return json.load(open(MODEL_OBJ))

def load_tsv(path, ncols):
    rows = {}
    if not os.path.exists(path):
        return rows
    with open(path) as f:
        for line in f:
            line = line.rstrip('\n')
            if not line or line.startswith('#') or line.startswith('name\t'):
                continue
            cells = line.split('\t')
            cells = cells + [''] * (ncols - len(cells))
            rows[cells[0]] = cells[1:ncols]
    return rows

def load_backlog():
    if not os.path.exists(BACKLOG):
        return set()
    return set(l.strip() for l in open(BACKLOG) if l.strip() and not l.startswith('#'))

# ---------------------------------------------------------------------------
# R5 (endo/exo single-name declaration-line comment) and P4 (parameter assignment-line
# comment) fallback harvesters. Both require the WHOLE line to be "identifier [attrs] [;]
# [,] // comment" -- i.e. nothing else on the line -- so a comment shared by several names
# on one line can never match (design §2.2 R5 / §7.3).
# ---------------------------------------------------------------------------
DECL_LINE_RE = re.compile(
    r'^\s*(?:var|varexo|parameters)?\s*([A-Za-z_][A-Za-z0-9_]*)\s*(?:\([^)]*\))?\s*;?\s*,?\s*//\s*(.+?)\s*$'
)
ASSIGN_LINE_RE = re.compile(
    r'^([A-Za-z_][A-Za-z0-9_]*)\s*=\s*[^;]*;\s*//\s*(.+?)\s*$'
)

def scan_mod_fallbacks(mod_text):
    decl = {}
    assign = {}
    for line in mod_text.split('\n'):
        m = DECL_LINE_RE.match(line)
        if m and '=' not in line.split('//')[0]:
            name, comment = m.group(1), m.group(2)
            decl.setdefault(name, comment)
        m2 = ASSIGN_LINE_RE.match(line)
        if m2:
            name, comment = m2.group(1), m2.group(2)
            assign.setdefault(name, comment)
    return decl, assign


# ---------------------------------------------------------------------------
# R5b (added 2026-07-28): equation-tag trailing comment.
#
# R5 can only see a comment on a SINGLE-NAME declaration line. 27 endogenous names are
# declared in grouped `var(log_deflator = LT_YEN) ln_YEN ln_XN ln_MN ...;` lines, where the
# grouping carries real meaning (a shared deflator) and must not be split apart just to make
# a comment harvestable. Measured: 11 of those 27 ALREADY carry a good description on their
# own equation line -- `ln_CN = ln_C + p_C_level/100;   // nominal consumption` -- which R5
# structurally cannot reach.
#
# So: for an equation tagged [ ... name='X' ... ], take the trailing comment on the equation
# line that assigns X. Ranks BELOW the curated side-file and below R5, and is flagged with the
# same dagger as any harvested text, because an equation comment sometimes describes the
# EQUATION rather than the VARIABLE (measured counter-example: p_Qg_level's comment reads
# "+pi_ss_au offset cancels the detrend => dynamics unchanged"). Treat harvested rows as debt
# to be replaced by curated glossary entries, not as finished prose.
# ---------------------------------------------------------------------------
EQ_TAG_RE = re.compile(r"name\s*=\s*'([A-Za-z_][A-Za-z0-9_]*)'")

# An equation comment is written to explain the EQUATION, which is not always a description of
# the VARIABLE. Measured on the first R5b pass: 22 names became described, and ~6 of those were
# unusable -- a dated changelog note ("P2 (2026-06-25): ..."), a cryptic fragment ("adding-up
# trap: == 0", emitted identically for two different variables), pure preprocessor mechanics
# ("+pi_ss_au offset cancels the detrend => dynamics unchanged"), and one comment that actually
# discussed a DIFFERENT variable. A wrong description in the paper is worse than [undescribed],
# so R5b rejects these shapes and lets the name stay in the ratchet where it remains visible.
R5B_REJECT = [
    re.compile(r'^\s*(?:P\d|D\d|C\d|M\d|W\d|Tier-\d|[A-Z]\d+)\b[:\s(]'),  # changelog/item prefix
    re.compile(r'\(\s*20\d\d-\d\d-\d\d\s*\)'),                            # dated note
    re.compile(r'^\s*20\d\d-\d\d-\d\d'),
    re.compile(r'\b(?:cancels?|unchanged|bit-identical|no-op|inert by construction)\b', re.I),
    re.compile(r'^\s*(?:see|cf\.|as above|as below|ditto)\b', re.I),      # cross-reference only
    re.compile(r'^\s*[^A-Za-z]*==?\s*0\s*$'),                             # bare "== 0"
    re.compile(r'\btrap\b', re.I),
]
R5B_MIN_WORDS = 2   # 'nominal consumption' is a perfectly good description; 3 rejected it


def r5b_usable(comment):
    """True if an equation comment reads as a description of the variable itself."""
    if len(comment.split()) < R5B_MIN_WORDS:
        return False
    return not any(rx.search(comment) for rx in R5B_REJECT)


def scan_eqtag_comments(mod_text, window=4):
    """name -> trailing comment on the tagged equation's own assignment line."""
    lines = mod_text.split('\n')
    out = {}
    for i, line in enumerate(lines):
        m = EQ_TAG_RE.search(line)
        if not m:
            continue
        name = m.group(1)
        if name in out:
            continue
        # the tag sits on its own line just above the equation; scan a short window for the
        # line that actually assigns this name AND carries a trailing comment
        for j in range(i, min(i + window + 1, len(lines))):
            cand = lines[j]
            if '//' not in cand:
                continue
            code, comment = cand.split('//', 1)
            if not re.search(r'\b%s\b' % re.escape(name), code):
                continue
            if '=' not in code:
                continue
            comment = comment.strip()
            if len(comment) >= 8 and r5b_usable(comment):
                out[name] = comment
            break
    return out

# ---------------------------------------------------------------------------
# Parameter literal harvesting (for D value formatting -- trailing-zero preservation).
# Sourced from archive/au_pac/model/json/modfile.json's param_init statements (Dynare's own
# JSON AST, name-keyed, independent of driver.m) if present; else falls back to %.4g only.
# ---------------------------------------------------------------------------
def load_param_literals():
    path = rp('archive', 'au_pac', 'model', 'json', 'modfile.json')
    out = {}
    if not os.path.exists(path):
        return out
    d = json.load(open(path))
    for s in d.get('statements', []):
        if s.get('statementName') != 'param_init':
            continue
        out[s['name']] = s['value']
    return out

PLAIN_LITERAL_RE = re.compile(r'^\(?(-?\d+)(\.(\d+))?\)?$')

def fmt_value(name, value, fmt_override, literal_text):
    if fmt_override:
        return fmt_override % value
    if literal_text is not None:
        m = PLAIN_LITERAL_RE.match(literal_text.strip())
        if m:
            ndec = len(m.group(3)) if m.group(3) else 0
            if ndec == 0:
                return f'{value:.0f}'
            return f'{value:.{ndec}f}'
    return f'{value:.4g}'

# ---------------------------------------------------------------------------
def resolve_var_description(name, kind, aux_info, endo_by_i, var_gloss, decl_comments,
                            eqtag_comments=None):
    """Returns (description, marker) where marker in {None, 'rule', 'seeded', 'harvested', 'undescribed'}."""
    # R1: long_name -- inert (0/503 measured in this pass; kept for forward compat only).
    # R2: aux rule.
    if aux_info is not None:
        t = aux_info['type']
        if t in (8, 9):
            return (f"Dynare auxiliary: \\texttt{{{esc_tt(aux_info['orig_expr'])}}}", 'rule')
        elif t == 1:
            k = abs(aux_info['orig_lead_lag'])
            parent = endo_by_i.get(aux_info['orig_index'], f"?{aux_info['orig_index']}?")
            return (f"Dynare auxiliary: lag {k} of \\texttt{{{esc_tt(parent)}}}", 'rule')
        else:
            return (f"Dynare auxiliary: unrecognised type {t} (orig\\_index={aux_info['orig_index']})", 'rule')
    # R3: pac_expectation_pac_* mechanical rule.
    m = re.match(r'^pac_expectation_pac_(.+)$', name)
    if m:
        block = m.group(1)
        return (f"PAC expectation term for the {esc_tt(block)} block", 'rule')
    # R4: curated side-file.
    if name in var_gloss:
        desc = var_gloss[name][2]  # description column (kind, symbol_tex, description, units, note)
        if desc:
            return (desc, 'seeded')
    # R5: inline .mod declaration comment (single-name line only).
    if name in decl_comments:
        return (esc_prose(decl_comments[name]), 'harvested')
    # R5b: trailing comment on the [name='X'] tagged equation (reaches names declared in
    # grouped var(...) lines, which R5 structurally cannot). Same 'harvested' dagger.
    if eqtag_comments and name in eqtag_comments:
        return (esc_prose(eqtag_comments[name]), 'harvested')
    # R6.
    return ('\\textsc{[undescribed]}', 'undescribed')

def resolve_param_description(name, param_gloss, assign_comments):
    """P1(inert) -> P2 side-file -> P3 rule (h_pac_*/b_covid_*) -> P4 assignment comment -> P5."""
    # P2: curated side-file (outranks P3 per §2.3, so a manual override always wins).
    if name in param_gloss:
        desc = param_gloss[name][2]  # (group, symbol_tex, description, status, fmt, note)
        if desc:
            return (desc, 'seeded')
    # P3: rule-derived, the two large mechanical families.
    m = re.match(r'^h_pac_(.+?)_(var_.+|constant)$', name)
    if m:
        block, rest = m.groups()
        blabel = PAC_BLOCK_LABEL.get(block, block)
        if rest == 'constant':
            return (f"Belief-VAR h-vector constant, {blabel} block", 'rule')
        mm = re.match(r'^var_(.+)_lag_(\d+)$', rest)
        if mm:
            regressor, lag = mm.groups()
            return (f"Belief-VAR h-vector weight: {blabel} block, regressor \\texttt{{{esc_tt(regressor)}}}, lag {lag}", 'rule')
        return (f"Belief-VAR h-vector weight: {blabel} block ({esc_tt(rest)})", 'rule')
    m2 = re.match(r'^b_covid_(crash|bounce)_(.+)$', name)
    if m2:
        phase, block = m2.groups()
        blabel = PAC_BLOCK_LABEL.get(block, block)
        return (f"COVID {phase} dummy coefficient, {blabel} PAC", 'rule')
    # P4: assignment-line inline comment (cleaned).
    if name in assign_comments:
        return (esc_prose(assign_comments[name]), 'harvested')
    # P5.
    return ('\\textsc{[undescribed]}', 'undescribed')

# ---------------------------------------------------------------------------
def main():
    repin = '--repin' in sys.argv
    mo = load_model_object()
    flags = mo['stamp']['flags']
    if not flags:
        print("FAIL: model_object.json has no 'flags' block -- refusing to emit (see §2.1)", file=sys.stderr)
        return 1

    mod_text = open(MOD_FILE).read()
    decl_comments, assign_comments = scan_mod_fallbacks(mod_text)
    eqtag_comments = scan_eqtag_comments(mod_text)
    literals = load_param_literals()

    var_gloss = load_tsv(VAR_GLOSS, 6)      # name, kind, symbol_tex, description, units, note
    param_gloss = load_tsv(PARAM_GLOSS, 7)  # name, group, symbol_tex, description, status, fmt, note
    old_backlog = load_backlog()

    endo_by_i = {e['i']: e['name'] for e in mo['endo']}
    aux_by_i = {a['i']: a for a in mo['aux']}

    os.makedirs(GEN_DIR, exist_ok=True)
    os.makedirs(os.path.dirname(COMPLETENESS), exist_ok=True)

    stamp_line1 = f"% GENERATED FILE -- DO NOT EDIT. Regenerate: python3 archive/aux/make_appendix_tables.py"
    stamp_line2 = (f"% Source: archive/aux/model_object.json (mod_sha1 {mo['stamp']['mod_sha1'][:10]}..., "
                   f"HEAD {mo['stamp']['repo_head'][:10]}, flags "
                   + " ".join(f"{k}={v}" for k, v in flags.items()) + ", "
                   f"exported {mo['stamp']['generated']})")
    stamp_line3 = "% Descriptions: documentation/rdp/_inventory/{var,param}_glossary.tsv"
    stamp_line4 = "% Checks: archive/aux/check_appendix_tables.sh (see research/paper_rdp/rdp_fix_2026-07-31/C_appendix_generators.md §4)"
    HEADER = "\n".join([stamp_line1, stamp_line2, stamp_line3, stamp_line4]) + "\n\n"

    undescribed = set()
    harvested = set()
    ruled = set()
    seeded = set()

    # =========================== APPENDIX C ===========================
    endo_rows = []  # (name, symbol_tex, description, units)
    for e in sorted((e for e in mo['endo'] if not e['aux']), key=lambda x: x['name']):
        name = e['name']
        desc, marker = resolve_var_description(name, 'endo', None, endo_by_i, var_gloss, decl_comments, eqtag_comments)
        if marker == 'undescribed':
            undescribed.add(name)
        elif marker == 'harvested':
            harvested.add(name); desc = desc + '\\,\\textsuperscript{\\dag}'
        elif marker == 'rule':
            ruled.add(name)
        elif marker == 'seeded':
            seeded.add(name)
        symbol_tex = var_gloss.get(name, ('', '', '', '', ''))[1] or f"\\texttt{{{esc_tt(name)}}}"
        units = var_gloss.get(name, ('', '', '', '', ''))[3] or '\\textsc{[units?]}'
        for cell in (symbol_tex, desc, units):
            check_balanced(cell, f"C row {name}")
        endo_rows.append((name, symbol_tex, desc, units))

    aux_rows = []
    for i in sorted(aux_by_i):
        a = aux_by_i[i]
        name = endo_by_i[i]
        desc, marker = resolve_var_description(name, 'endo', a, endo_by_i, var_gloss, decl_comments, eqtag_comments)
        ruled.add(name)
        units_src = None
        if a['type'] in (1,):
            parent = endo_by_i.get(a['orig_index'])
            units_src = var_gloss.get(parent, ('', '', '', '', ''))[3] if parent else ''
        units = units_src or 'see parent'
        symbol_tex = f"\\texttt{{{esc_tt(name)}}}"
        for cell in (symbol_tex, desc, units):
            check_balanced(cell, f"C aux row {name}")
        aux_rows.append((name, symbol_tex, desc, units))

    exo_rows = []
    for e in sorted(mo['exo'], key=lambda x: x['name']):
        name = e['name']
        desc, marker = resolve_var_description(name, 'exo', None, endo_by_i, var_gloss, decl_comments, eqtag_comments)
        if marker == 'undescribed':
            undescribed.add(name)
        elif marker == 'harvested':
            harvested.add(name); desc = desc + '\\,\\textsuperscript{\\dag}'
        elif marker == 'rule':
            ruled.add(name)
        elif marker == 'seeded':
            seeded.add(name)
        symbol_tex = var_gloss.get(name, ('', '', '', '', ''))[1] or f"\\texttt{{{esc_tt(name)}}}"
        units = var_gloss.get(name, ('', '', '', '', ''))[3] or '\\textsc{[units?]}'
        for cell in (symbol_tex, desc, units):
            check_balanced(cell, f"C exo row {name}")
        exo_rows.append((name, symbol_tex, desc, units))

    with open(rp(GEN_DIR, 'C_variables_body.tex'), 'w') as f:
        f.write(HEADER)
        f.write("\\multicolumn{4}{l}{\\textbf{Endogenous variables}}\\\\[2pt]\n\n")
        for name, sym, desc, units in endo_rows:
            f.write(translit(f"{sym} & \\texttt{{{esc_tt(name)}}} & {desc} & {units} \\\\\n"))
        f.write("\n\\midrule[0.4pt]\n")
        f.write("\\multicolumn{4}{l}{\\textbf{Auxiliary variables (Dynare-generated)}}\\\\[2pt]\n\n")
        for name, sym, desc, units in aux_rows:
            f.write(translit(f"{sym} & \\texttt{{{esc_tt(name)}}} & {desc} & {units} \\\\\n"))
        f.write("\n\\midrule[0.4pt]\n")
        f.write("\\multicolumn{4}{l}{\\textbf{Exogenous variables (innovations / shocks)}}\\\\[2pt]\n\n")
        for name, sym, desc, units in exo_rows:
            f.write(translit(f"{sym} & \\texttt{{{esc_tt(name)}}} & {desc} & {units} \\\\\n"))

    # =========================== APPENDIX D ===========================
    d1_rows = {g: [] for g in D1_GROUP_ORDER}
    d2_by_block = {}
    values_sidecar = []
    for p in sorted(mo['param'], key=lambda x: x['name']):
        name, value = p['name'], p['value']
        gloss_row = param_gloss.get(name)  # (group, symbol_tex, description, status, fmt, note)
        desc, marker = resolve_param_description(name, param_gloss, assign_comments)
        if marker == 'undescribed':
            undescribed.add(name)
        elif marker == 'harvested':
            harvested.add(name); desc = desc + '\\,\\textsuperscript{\\dag}'
        elif marker == 'rule':
            ruled.add(name)
        elif marker == 'seeded':
            seeded.add(name)

        status = (gloss_row[3] if gloss_row else '') or ''
        if status:
            lead = status.split()[0]
            if lead not in STATUS_CODES:
                print(f"FAIL: {name} has status '{status}' -- leading token '{lead}' not in closed set {STATUS_CODES}", file=sys.stderr)
                return 1
        else:
            status = '\\textsc{[status?]}'

        fmt_override = (gloss_row[4] if gloss_row else '') or None
        literal_text = literals.get(name)
        valstr = fmt_value(name, value, fmt_override, literal_text)
        values_sidecar.append((name, f"{value:.17g}", valstr))

        symbol_tex = (gloss_row[1] if gloss_row else '') or f"\\texttt{{{esc_tt(name)}}}"
        for cell in (symbol_tex, desc, status):
            check_balanced(cell, f"D row {name}")

        m = re.match(r'^h_pac_(.+?)_(var_.+|constant)$', name)
        if m:
            block = m.group(1)
            d2_by_block.setdefault(block, []).append((name, symbol_tex, desc, valstr, status))
        else:
            group = (gloss_row[0] if gloss_row else '') or 'Miscellaneous and I-O'
            if group not in d1_rows:
                d1_rows.setdefault(group, [])
            d1_rows[group].append((name, symbol_tex, desc, valstr, status))

    # Appendix D's root-cause defect (§1.3) is that it has NEVER carried a code name --
    # only a hand-written LaTeX symbol -- so no join key to M_ has ever existed. The fix
    # keeps D's 4-column skeleton (Parameter | Description | Value | Status) but folds
    # \texttt{<name>} into the Parameter cell alongside the symbol, exactly as Appendix C's
    # own Code-name column does -- giving D a join key for the first time, which is what
    # makes checks 4.2/4.3/4.6 possible on D at all (§1.3's "no mechanical check of D has
    # ever been possible" is what this line fixes).
    def d_param_cell(sym, name):
        tt = f"\\texttt{{{esc_tt(name)}}}"
        if sym == tt:
            # no curated symbol_tex existed, so `sym` already IS the bare-name fallback --
            # don't print the join key twice.
            return tt
        return f"{sym} {tt}"

    with open(rp(GEN_DIR, 'D1_parameters_body.tex'), 'w') as f:
        f.write(HEADER)
        for group in D1_GROUP_ORDER + sorted(g for g in d1_rows if g not in D1_GROUP_ORDER):
            rows = d1_rows.get(group, [])
            if not rows:
                continue
            f.write(f"\\multicolumn{{4}}{{l}}{{\\textit{{{group}}}}}\\\\[2pt]\n")
            for name, sym, desc, valstr, status in rows:
                f.write(translit(f"{d_param_cell(sym, name)} & {desc} & {valstr} & {status} \\\\\n"))
            f.write("\n")

    with open(rp(GEN_DIR, 'D2_hvectors_body.tex'), 'w') as f:
        f.write(HEADER)
        for block in sorted(d2_by_block):
            rows = d2_by_block[block]
            blabel = PAC_BLOCK_LABEL.get(block, block)
            f.write(f"\\multicolumn{{4}}{{l}}{{\\textit{{Belief-VAR h-vector: {blabel} block}}}}\\\\[2pt]\n")
            for name, sym, desc, valstr, status in sorted(rows):
                f.write(translit(f"{d_param_cell(sym, name)} & {desc} & {valstr} & {status} \\\\\n"))
            f.write("\n")

    with open(rp(GEN_DIR, 'D_parameters_values.tsv'), 'w') as f:
        f.write("name\tvalue_17g\tprinted_literal\n")
        for name, v17, printed in sorted(values_sidecar):
            f.write(f"{name}\t{v17}\t{printed}\n")

    # =========================== ratchet + completeness ===========================
    n_endo_total = mo['counts']['endo'] - mo['counts']['aux']
    n_exo_total = mo['counts']['exo']
    n_param_total = mo['counts']['param']
    n_aux_total = mo['counts']['aux']

    is_subset = undescribed.issubset(old_backlog)
    exit_code = 0
    ratchet_note = ''
    if repin:
        if not is_subset:
            new_names = sorted(undescribed - old_backlog)
            print(f"FAIL: --repin refused -- current [undescribed] set is NOT a subset of the pin. "
                  f"New names: {new_names}", file=sys.stderr)
            return 1
        with open(BACKLOG, 'w') as f:
            f.write("# undescribed_backlog.txt -- shrink-only ratchet pin for Appendix C/D [undescribed] cells.\n")
            f.write("# Regenerated by: python3 archive/aux/make_appendix_tables.py --repin\n")
            for n in sorted(undescribed):
                f.write(n + '\n')
        ratchet_note = f"REPINNED: {len(old_backlog)} -> {len(undescribed)}"
        exit_code = 0
    elif not old_backlog and undescribed:
        # first run ever, no pin file exists yet: create it (this pass's bootstrap), WARN.
        with open(BACKLOG, 'w') as f:
            f.write("# undescribed_backlog.txt -- shrink-only ratchet pin for Appendix C/D [undescribed] cells.\n")
            f.write("# Regenerated by: python3 archive/aux/make_appendix_tables.py --repin\n")
            for n in sorted(undescribed):
                f.write(n + '\n')
        ratchet_note = f"BOOTSTRAPPED pin with {len(undescribed)} names (first run)"
        exit_code = 2
    elif undescribed == old_backlog:
        ratchet_note = f"WARN: [undescribed] set unchanged at {len(undescribed)} names (known debt)"
        exit_code = 2
    elif is_subset:
        ratchet_note = (f"PASS + ratchet notice: [undescribed] shrank {len(old_backlog)} -> {len(undescribed)}; "
                         f"run --repin to lock in the smaller set")
        exit_code = 0
    else:
        new_names = sorted(undescribed - old_backlog)
        print(f"FAIL: new [undescribed] name(s) not in the pin: {new_names}", file=sys.stderr)
        return 1

    with open(COMPLETENESS, 'w') as f:
        f.write("Appendix C/D completeness report (generated by make_appendix_tables.py)\n")
        f.write("=" * 78 + "\n")
        f.write(f"stamp: mod_sha1={mo['stamp']['mod_sha1']} repo_head={mo['stamp']['repo_head']}\n")
        f.write(f"flags: {flags}\n\n")
        f.write("APPENDIX C\n")
        f.write(f"  endogenous: {len(endo_rows)}/{n_endo_total} present (100% by construction -- generator iterates M_ index)\n")
        f.write(f"  auxiliary:  {len(aux_rows)}/{n_aux_total} present, all rule-described (R2), 0 curation needed\n")
        f.write(f"  exogenous:  {len(exo_rows)}/{n_exo_total} present\n")
        f.write(f"  phantom rows: 0 (impossible by construction -- see §2.2)\n")
        f.write(f"  duplicate rows: 0 (impossible by construction -- see §2.2)\n\n")
        f.write("APPENDIX D\n")
        n_d1 = sum(len(v) for v in d1_rows.values())
        n_d2 = sum(len(v) for v in d2_by_block.values())
        f.write(f"  D1 (non-h_pac) rows: {n_d1}\n")
        f.write(f"  D2 (h_pac_*) rows: {n_d2}\n")
        f.write(f"  D1+D2 total: {n_d1 + n_d2} / {n_param_total} (must equal param_nbr; enforced by check 4.2)\n\n")
        f.write("DESCRIPTION COMPLETENESS (all 3 classes)\n")
        f.write(f"  rule-derived (R2/R3/P3, no curation needed): {len(ruled)}\n")
        f.write(f"  seeded from curated side-file (R4/P2): {len(seeded)}\n")
        f.write(f"  harvested from .mod inline comment, auto-flagged with dagger (R5/P4): {len(harvested)}\n")
        f.write(f"  [undescribed] (R6/P5): {len(undescribed)}\n")
        f.write(f"  ratchet: {ratchet_note}\n\n")
        f.write("  Full [undescribed] name list (also the ratchet pin candidate):\n")
        for n in sorted(undescribed):
            f.write(f"    {n}\n")

    print(f"make_appendix_tables: endo={len(endo_rows)} aux={len(aux_rows)} exo={len(exo_rows)} "
          f"D1={n_d1} D2={n_d2}  undescribed={len(undescribed)}  ratchet={ratchet_note}")
    print(f"  wrote {COMPLETENESS}")
    return exit_code

if __name__ == '__main__':
    sys.exit(main())
