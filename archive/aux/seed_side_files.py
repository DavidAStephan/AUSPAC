#!/usr/bin/env python3
"""seed_side_files.py -- ONE-TIME bootstrap for the two curated side-files that
make_appendix_tables.py reads (C_appendix_generators.md §2.4). Not part of the regular
regeneration loop: run once to seed var_glossary.tsv / param_glossary.tsv from the existing
corpora (Appendix C/D's own surviving rows, variables_db.md, parameters_db.md, and the
au_pac.mod assignment-line comments), then those two TSVs become hand-curated files that a
human edits directly. Re-running this script OVERWRITES any hand edits -- it is meant to be
run exactly once per repo, at bootstrap, which is what this pass is.

Usage: python3 archive/aux/seed_side_files.py   (run from repo root)

Inputs (read-only):
  archive/aux/model_object.json                          -- authoritative name lists (Stage 1)
  archive/au_pac.mod                                      -- assignment-line comments (P4), single-name
                                                             declaration-line comments (R5)
  documentation/rdp/appendix/C_variables.tex             -- existing curated var rows
  documentation/rdp/appendix/D_parameters.tex            -- existing curated param rows (NOT
                                                             name-keyed -- read for prose harvest only,
                                                             not used as a seed; see §2.4)
  documentation/rdp/_inventory/variables_db.md           -- curated var corpus
  documentation/rdp/_inventory/parameters_db.md          -- curated param corpus

Outputs:
  documentation/rdp/_inventory/var_glossary.tsv
  documentation/rdp/_inventory/param_glossary.tsv
  research/paper_rdp/rdp_fix_2026-07-31/seed_report.txt            -- what came from where, what's still blank
"""
import json, re, sys, os

ROOT = os.getcwd()
def rp(*a): return os.path.join(ROOT, *a)

MODEL_OBJ = rp('archive', 'aux', 'model_object.json')
MOD_FILE = rp('archive', 'au_pac.mod')
# C_variables.tex was rewritten (this pass) into a hand-owned wrapper that \input{}s the
# generated body -- it no longer contains row data to seed from. A frozen snapshot of the
# PRE-generator content (git HEAD cf435f0's version, the one actually measured in
# C_appendix_generators.md §1.2) is kept here so this bootstrap seeder stays re-runnable
# without depending on git history. This snapshot is a ONE-TIME bootstrap input, never
# read by make_appendix_tables.py or check_appendix_tables.py.
C_TEX = rp('documentation', 'rdp', '_inventory', '_pre_generator_snapshot', 'C_variables_ORIGINAL_2026-07-27.tex')
VAR_DB = rp('documentation', 'rdp', '_inventory', 'variables_db.md')
PARAM_DB = rp('documentation', 'rdp', '_inventory', 'parameters_db.md')
VAR_OUT = rp('documentation', 'rdp', '_inventory', 'var_glossary.tsv')
PARAM_OUT = rp('documentation', 'rdp', '_inventory', 'param_glossary.tsv')
REPORT_OUT = rp('research', 'paper_rdp/rdp_fix_2026-07-31', 'seed_report.txt')

D_GROUPS = [
    "Balanced-growth-path and trend parameters", "PAC discount factor", "Consumption PAC",
    "Housing investment PAC", "Business investment PAC (non-mining)", "Non-mining VA-price PAC",
    "Non-mining employment PAC", "Monetary and financial", "Wages and prices",
    "Production and supply", "Capital and investment", "Labour market", "Housing market",
    "Wealth and income", "Trade and external", "Import and export deflators", "FX and commodity",
    "Fiscal", "Belief-VAR h-vector parameters (detail)", "Sector expenditure weights (calibrated)",
    "Satellite forecaster parameters", "Miscellaneous and I-O",
]

def tex_escape_prose(s):
    """Raw prose from markdown DB files / .mod comments is NOT authored LaTeX (unlike
    C_variables.tex/D_parameters.tex's own rows, which are passed through verbatim). Escape
    the LaTeX-special characters that appear in this corpus so a harvested description cannot
    silently break a generated table row. Order matters: backslash first.
    - %, &, # -- measured directly (30 cells in the first seed pass; see seed_report.txt).
    - bare '_' -- measured SEPARATELY and more widely: parameters_db.md's prose routinely
      mentions OTHER parameter/variable names in plain text (e.g. "b_i_gap_lag inert",
      "= 1 - rho_c_aux") with no \\texttt{} wrapper. A bare '_' outside math mode is a LaTeX
      compile error (dozens of rows measured affected), not a cosmetic gap, so it is escaped
      here even though it sits outside \\texttt{} -- unlike symbol_tex (real math, `_` is a
      deliberate subscript there and is NEVER run through this function)."""
    s = s.replace('\\', r'\textbackslash{}')
    s = s.replace('%', r'\%').replace('&', r'\&').replace('#', r'\#')
    s = s.replace('_', r'\_')
    return s

def load_model_object():
    d = json.load(open(MODEL_OBJ))
    endo = {e['name'] for e in d['endo'] if not e['aux']}
    exo = {e['name'] for e in d['exo']}
    params = {p['name']: p['value'] for p in d['param']}
    return d, endo, exo, params

# ---------------------------------------------------------------------------
# Parse C_variables.tex: rows of the form
#   <symbol_tex> & \texttt{<name>} & <description> & <units> \\
# Track section (endogenous vs exogenous) via the group-heading markers.
# ---------------------------------------------------------------------------
def parse_c_variables():
    text = open(C_TEX).read()
    lines = text.split('\n')
    rows = []  # (name, kind, symbol_tex, description, units, tex_lineno)
    kind = None
    row_re = re.compile(r'^(.*?)&\s*\\texttt\{([^}]*)\}\s*&\s*(.*?)&\s*(.*?)\s*\\\\\s*$')
    for i, line in enumerate(lines, start=1):
        if 'Endogenous variables' in line and '\\textbf' in line:
            kind = 'endo'; continue
        if 'Exogenous variables' in line and '\\textbf' in line:
            kind = 'exo'; continue
        m = row_re.match(line.strip())
        if not m or kind is None:
            continue
        symbol_tex, texname, desc, units = m.groups()
        name = texname.replace('\\_', '_').strip()
        rows.append((name, kind, symbol_tex.strip(), desc.strip(), units.strip(), i))
    return rows

# ---------------------------------------------------------------------------
# Parse variables_db.md: pipe tables, 4-5 columns for endogenous (Symbol | Code name |
# Description | Units | ...), 4 columns for exogenous (Symbol | Description | Std dev |
# Units class) where Symbol IS the code name.
# ---------------------------------------------------------------------------
def parse_variables_db():
    text = open(VAR_DB).read()
    lines = text.split('\n')
    rows = []
    section = None
    for line in lines:
        if line.startswith('## ENDOGENOUS'):
            section = 'endo'; continue
        if line.startswith('## EXOGENOUS'):
            section = 'exo'; continue
        if line.startswith('## COUNT'):
            section = None; continue
        if not line.startswith('|') or section is None:
            continue
        cells = [c.strip() for c in line.strip('|').split('|')]
        if len(cells) < 3:
            continue
        if cells[0] in ('Symbol',) or set(cells[0]) <= {'-', ':'}:
            continue
        def unbacktick(s):
            s = s.strip()
            if s.startswith('`') and s.endswith('`'):
                return s[1:-1]
            return s
        if section == 'endo':
            if len(cells) < 4:
                continue
            symbol, codename, desc, units = cells[0], cells[1], cells[2], cells[3]
            name = unbacktick(codename)
        else:  # exo: Symbol | Description | Std dev | Units class
            symbol, desc, stdv, unitsclass = cells[0], cells[1], cells[2], cells[3]
            name = unbacktick(symbol)
            units = unitsclass.lower()
        if not re.match(r'^[A-Za-z_][A-Za-z0-9_]*$', name):
            continue
        rows.append((name, section, None, tex_escape_prose(desc), tex_escape_prose(units)))
    return rows

# ---------------------------------------------------------------------------
# Parse parameters_db.md: pipe tables | Parameter | Value | Status | Description |
# under ## GROUP headers. Map GROUP header text -> one of D_GROUPS by best-effort.
# ---------------------------------------------------------------------------
GROUP_MAP = {
    "BGP / TREND PARAMETERS": "Balanced-growth-path and trend parameters",
    "PAC STRUCTURAL PARAMETERS": None,  # split by name prefix later; fallback below
    "MONETARY AND FINANCIAL PARAMETERS": "Monetary and financial",
    "WAGES AND PRICES PARAMETERS": "Wages and prices",
    "PRODUCTION / SUPPLY PARAMETERS": "Production and supply",
    "CAPITAL AND INVESTMENT PARAMETERS": "Capital and investment",
    "LABOUR MARKET PARAMETERS": "Labour market",
    "HOUSING MARKET PARAMETERS": "Housing market",
    "WEALTH AND INCOME PARAMETERS": "Wealth and income",
    "TRADE AND EXTERNAL PARAMETERS": "Trade and external",
    "FX AND COMMODITY PARAMETERS": "FX and commodity",
    "FISCAL PARAMETERS": "Fiscal",
    "BELIEF VAR / H-VECTOR PARAMETERS": "Belief-VAR h-vector parameters (detail)",
    "SECTOR EXPENDITURE WEIGHTS (CALIBRATED)": "Sector expenditure weights (calibrated)",
    "SATELLITE FORECASTER PARAMETERS": "Satellite forecaster parameters",
    "MISCELLANEOUS / I-O PARAMETERS": "Miscellaneous and I-O",
}

def parse_parameters_db():
    text = open(PARAM_DB).read()
    lines = text.split('\n')
    rows = []
    group_hdr = None
    for line in lines:
        if line.startswith('## '):
            group_hdr = line[3:].strip()
            continue
        if not line.startswith('|') or group_hdr is None:
            continue
        cells = [c.strip() for c in line.strip('|').split('|')]
        if len(cells) < 3:
            continue
        if cells[0] in ('Parameter',) or set(cells[0]) <= {'-', ':'}:
            continue
        def unbacktick(s):
            s = s.strip()
            if s.startswith('`') and s.endswith('`'):
                return s[1:-1]
            return s
        STATUS_WORDS = {'Estimated', 'Calibrated', 'Imposed', 'Computed'}
        # Two row shapes coexist in this file, INTERLEAVED WITHIN THE SAME SECTION in at least
        # one case (SECTOR EXPENDITURE WEIGHTS mixes both): [Parameter, Value, Status,
        # Description] (4-col, the norm) and [Parameter, Status, Description] (3-col, used when
        # no literal is quoted in the DB row). Some 4-col rows additionally use the STATUS WORD
        # ITSELF as a value-column sentinel for "no literal quoted" (e.g. FX section:
        # `| rho_s | Estimated | Estimated | RER gap AR persistence |`) -- content-sniffing on
        # column 1 therefore CANNOT disambiguate (it would misread the real description out of
        # column 3 as if it were column 2). Disambiguate on CELL COUNT ALONE.
        if len(cells) >= 4:
            param, status, desc = cells[0], cells[2], cells[3]
        elif len(cells) == 3:
            param, status, desc = cells[0], cells[1], cells[2]
        else:
            continue
        name = unbacktick(param)
        if not re.match(r'^[A-Za-z_][A-Za-z0-9_]*$', name):
            continue  # comma-separated multi-name rows deliberately dropped -- see module docstring
        group = GROUP_MAP.get(group_hdr) or "Consumption PAC"  # PAC structural rows re-grouped below
        CODE_MAP = {'Estimated': 'Est', 'Calibrated': 'Cal', 'Imposed': 'Imp', 'Computed': 'Cmp'}
        lead, _, rest = status.partition(' ')
        status_code = CODE_MAP.get(lead, lead) + ((' ' + tex_escape_prose(rest)) if rest else '')
        rows.append((name, group_hdr, group, tex_escape_prose(desc), status_code))
    return rows

# ---------------------------------------------------------------------------
# Parse au_pac.mod for parameter assignment-line inline comments (P4) and for
# endogenous/exogenous single-name declaration-line comments (R5 fallback -- used ONLY by
# make_appendix_tables.py at generation time, not seeded here; but we report the count so
# the seed report's coverage arithmetic is checkable against §1.4's measured 25+1).
# ---------------------------------------------------------------------------
def scan_mod_assignment_comments():
    text = open(MOD_FILE).read()
    out = {}
    # name = value;  // comment      (single assignment per line, 655/663 per design measurement)
    pat = re.compile(r'^([A-Za-z_][A-Za-z0-9_]*)\s*=\s*[^;]*;\s*//\s*(.+?)\s*$', re.MULTILINE)
    for m in pat.finditer(text):
        name, comment = m.group(1), m.group(2)
        out.setdefault(name, comment)
    return out


def main():
    mo_json, endo_names, exo_names, param_values = load_model_object()

    # ---- variables ----
    c_rows = parse_c_variables()
    db_rows = parse_variables_db()

    var_seed = {}  # name -> dict
    c_phantom = []
    c_seeded = 0
    for name, kind, sym, desc, units, lineno in c_rows:
        in_model = (name in endo_names) if kind == 'endo' else (name in exo_names)
        if not in_model:
            c_phantom.append((name, kind, lineno))
            continue
        if name in var_seed:
            var_seed[name]['note'] = (var_seed[name].get('note', '') + f'; DUPLICATE in C_variables.tex (kept first occurrence, also at C:{lineno})').strip('; ')
            continue
        var_seed[name] = {'kind': kind, 'symbol_tex': sym, 'description': desc, 'units': units, 'note': f'seeded from C_variables.tex:{lineno}'}
        c_seeded += 1

    db_added = 0
    for name, kind, sym, desc, units in db_rows:
        in_model = (name in endo_names) if kind == 'endo' else (name in exo_names)
        if not in_model:
            continue
        if name in var_seed:
            continue
        var_seed[name] = {'kind': kind, 'symbol_tex': sym or '', 'description': desc, 'units': units, 'note': 'seeded from variables_db.md'}
        db_added += 1

    with open(VAR_OUT, 'w') as f:
        f.write("name\tkind\tsymbol_tex\tdescription\tunits\tnote\n")
        f.write("# kind in {endo, exo}; aux rows are NOT curated here (rule R2 in make_appendix_tables.py supplies them)\n")
        f.write("# SEEDED ONCE by archive/aux/seed_side_files.py on 2026-07-27 from C_variables.tex + variables_db.md.\n")
        f.write("# This file is hand-curated from here on; re-running the seeder OVERWRITES hand edits.\n")
        for name in sorted(var_seed):
            r = var_seed[name]
            f.write(f"{name}\t{r['kind']}\t{r['symbol_tex']}\t{r['description']}\t{r['units']}\t{r.get('note','')}\n")

    # ---- parameters ----
    db_prows = parse_parameters_db()
    assign_comments = scan_mod_assignment_comments()

    param_seed = {}
    db_phantom = []
    for name, group_hdr, group, desc, status in db_prows:
        if name not in param_values:
            db_phantom.append((name, group_hdr))
            continue
        if name in param_seed:
            continue
        param_seed[name] = {'group': group, 'symbol_tex': '', 'description': desc, 'status': status, 'fmt': '', 'note': f'seeded from parameters_db.md [{group_hdr}]'}

    comment_added = 0
    for name, comment in assign_comments.items():
        if name not in param_values or name in param_seed:
            continue
        # skip if it's an h_pac_* or b_covid_* -- those are rule-described (P3) at generation
        # time, not seeded here, to avoid the side-file and the rule racing.
        if name.startswith('h_pac_') or name.startswith('b_covid_'):
            continue
        param_seed[name] = {'group': 'Miscellaneous and I-O', 'symbol_tex': '', 'description': tex_escape_prose(comment), 'status': '', 'fmt': '', 'note': 'seeded from au_pac.mod assignment-line comment (P4); group is a PLACEHOLDER, needs human re-filing'}
        comment_added += 1

    with open(PARAM_OUT, 'w') as f:
        f.write("name\tgroup\tsymbol_tex\tdescription\tstatus\tfmt\tnote\n")
        f.write("# group must be one of D's 22 existing headings (see C_appendix_generators.md §2.4), or a new one added deliberately\n")
        f.write("# fmt: optional printf spec; blank = the default rule (%.4g with trailing-zero preservation)\n")
        f.write("# SEEDED ONCE by archive/aux/seed_side_files.py on 2026-07-27 from parameters_db.md + au_pac.mod assignment comments.\n")
        f.write("# This file is hand-curated from here on; re-running the seeder OVERWRITES hand edits.\n")
        for name in sorted(param_seed):
            r = param_seed[name]
            f.write(f"{name}\t{r['group']}\t{r['symbol_tex']}\t{r['description']}\t{r['status']}\t{r['fmt']}\t{r.get('note','')}\n")

    # ---- report ----
    endo_covered = sum(1 for n, r in var_seed.items() if r['kind'] == 'endo')
    exo_covered = sum(1 for n, r in var_seed.items() if r['kind'] == 'exo')
    param_covered = len(param_seed)
    with open(REPORT_OUT, 'w') as f:
        f.write("seed_side_files.py -- bootstrap report\n")
        f.write("=======================================\n")
        f.write(f"var_glossary.tsv:   {endo_covered}/{len(endo_names)} endo, {exo_covered}/{len(exo_names)} exo seeded\n")
        f.write(f"  from C_variables.tex: {c_seeded} rows (of {len(c_rows)} parsed; {len(c_phantom)} phantom rows in C dropped, not in M_)\n")
        f.write(f"  additional from variables_db.md: {db_added} rows\n")
        f.write(f"  C phantom rows dropped: {sorted(set(n for n,k,l in c_phantom))}\n")
        f.write(f"param_glossary.tsv: {param_covered}/{len(param_values)} params seeded\n")
        f.write(f"  from parameters_db.md: {len(param_seed) - comment_added} rows (of {len(db_prows)} parsed; {len(db_phantom)} phantom rows dropped, not in M_.params)\n")
        f.write(f"  additional from au_pac.mod assignment-line comments (P4, placeholder group): {comment_added}\n")
        f.write(f"  parameters_db.md phantom rows dropped: {sorted(set(n for n,g in db_phantom))}\n")
    print(f"wrote {VAR_OUT} ({len(var_seed)} rows)")
    print(f"wrote {PARAM_OUT} ({len(param_seed)} rows)")
    print(f"wrote {REPORT_OUT}")

if __name__ == '__main__':
    main()
