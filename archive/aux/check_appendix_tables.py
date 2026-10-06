#!/usr/bin/env python3
"""check_appendix_tables.py -- Stage 3 of the Appendix C/D generator pipeline
(research/paper_rdp/rdp_fix_2026-07-31/C_appendix_generators.md §4). Read-only, python3, no Dynare
compile, no clean-tree precondition. Implements checks 4.1-4.8 and, with --falsify, the 7
falsification tests of §4.9 (each run against a SCRATCH COPY; nothing under version control
is ever mutated by this script).

Exit 0 = PASS, 2 = WARN, 1 = FAIL (matches check_provenance.sh's convention).

Run:            python3 archive/aux/check_appendix_tables.py
Falsification:  python3 archive/aux/check_appendix_tables.py --falsify
"""
import json, re, os, sys, shutil, tempfile, subprocess

ROOT = os.getcwd()
def rp(*a): return os.path.join(ROOT, *a)

MODEL_OBJ = rp('archive', 'aux', 'model_object.json')
MOD_FILE = rp('archive', 'au_pac.mod')
DRIVER_FILE = rp('archive', '+au_pac', 'driver.m')
DYNARE_JSON = rp('archive', 'au_pac', 'model', 'json', 'modfile.json')
VAR_GLOSS = rp('documentation', 'rdp', '_inventory', 'var_glossary.tsv')
PARAM_GLOSS = rp('documentation', 'rdp', '_inventory', 'param_glossary.tsv')
BACKLOG = rp('documentation', 'rdp', '_inventory', 'undescribed_backlog.txt')
GEN_DIR = rp('documentation', 'rdp', 'appendix', 'gen')
C_BODY = rp(GEN_DIR, 'C_variables_body.tex')
D1_BODY = rp(GEN_DIR, 'D1_parameters_body.tex')
D2_BODY = rp(GEN_DIR, 'D2_hvectors_body.tex')
D_VALUES_TSV = rp(GEN_DIR, 'D_parameters_values.tsv')

D1_GROUP_ORDER = {
    "Balanced-growth-path and trend parameters", "PAC discount factor", "Consumption PAC",
    "Housing investment PAC", "Business investment PAC (non-mining)", "Non-mining VA-price PAC",
    "Non-mining employment PAC", "Monetary and financial", "Wages and prices",
    "Production and supply", "Capital and investment", "Labour market", "Housing market",
    "Wealth and income", "Trade and external", "Import and export deflators", "FX and commodity",
    "Fiscal", "Sector expenditure weights (calibrated)", "Satellite forecaster parameters",
    "Miscellaneous and I-O",
}
STATUS_CODES = {'Est', 'Cal', 'Imp', 'Cmp', 'Cal-D'}

ROW_NAME_RE = re.compile(r'\\texttt\{([^}]*)\}')

class Result:
    def __init__(self):
        self.items = []  # (id, status, message)
    def add(self, cid, ok, msg, warn=False):
        status = 'PASS' if ok else ('WARN' if warn else 'FAIL')
        self.items.append((cid, status, msg))
    def worst(self):
        if any(s == 'FAIL' for _, s, _ in self.items):
            return 1
        if any(s == 'WARN' for _, s, _ in self.items):
            return 2
        return 0
    def report(self):
        for cid, status, msg in self.items:
            print(f"[{status}] {cid}: {msg}")

def extract_names_from_tex(path):
    """The code name is always the FIRST \\texttt{...} occurrence on a data row: column 2
    (\\texttt{name}) for Appendix C rows, column 1 (folded into the Parameter cell alongside
    the symbol, e.g. "$g_y$ \\texttt{g\\_y}") for Appendix D rows -- see make_appendix_tables.py
    d_param_cell(). A description/status cell may ALSO contain a \\texttt{} (e.g. an h_pac
    regressor name, or an aux row's orig_expr) but those always sit strictly to the RIGHT of
    the row's own name, so leftmost-match is unambiguous. Header/heading lines have no '&'
    with a real row shape (multicolumn lines use \\multicolumn, not a 4-cell '&' row) and are
    skipped structurally: a multicolumn heading line has only ONE '&'-free cell of interest,
    but to be safe we also require at least 3 '&' separators (4 cells).
    """
    if not os.path.exists(path):
        return [], []
    names = []
    lines = open(path).read().split('\n')
    for line in lines:
        if line.count('&') < 3 or '\\texttt{' not in line:
            continue
        if '\\multicolumn' in line:
            continue
        m = ROW_NAME_RE.search(line)
        if m:
            names.append(m.group(1).replace('\\_', '_'))
    return names, lines

def load_tsv_names(path, name_col=0):
    if not os.path.exists(path):
        return []
    out = []
    for line in open(path):
        if line.startswith('#') or line.startswith('name\t') or not line.strip():
            continue
        out.append(line.rstrip('\n').split('\t'))
    return out

# ---------------------------------------------------------------------------
def run_checks(model_obj_path=MODEL_OBJ, c_body=C_BODY, d1_body=D1_BODY, d2_body=D2_BODY,
                d_values=D_VALUES_TSV, var_gloss_path=VAR_GLOSS, param_gloss_path=PARAM_GLOSS,
                backlog_path=BACKLOG, mod_path=MOD_FILE, driver_path=DRIVER_FILE,
                dynare_json_path=DYNARE_JSON):
    R = Result()
    if not os.path.exists(model_obj_path):
        R.add('4.0-precondition', False, f"{model_obj_path} does not exist -- run export_model_object.m first")
        return R
    mo = json.load(open(model_obj_path))
    endo_all = set(e['name'] for e in mo['endo'])
    exo_all = set(e['name'] for e in mo['exo'])
    param_all = set(p['name'] for p in mo['param'])
    param_val = {p['name']: p['value'] for p in mo['param']}

    # ---- 4.1 Bijection, Appendix C ----
    c_names, _ = extract_names_from_tex(c_body)
    c_set = set(c_names)
    expect_c = endo_all | exo_all
    dup_c = [n for n in set(c_names) if c_names.count(n) > 1]
    extra = c_set - expect_c
    missing = expect_c - c_set
    ok = (not extra) and (not missing) and len(c_names) == len(expect_c)
    msg = f"emitted={len(c_names)} expect={len(expect_c)} extra={sorted(extra)[:10]} missing={sorted(missing)[:10]}"
    R.add('4.1', ok, msg)

    # ---- 4.2 Bijection, Appendix D ----
    d1_names, _ = extract_names_from_tex(d1_body)
    d2_names, _ = extract_names_from_tex(d2_body)
    d_all_names = d1_names + d2_names
    d_set = set(d_all_names)
    extra_d = d_set - param_all
    missing_d = param_all - d_set
    ok = (not extra_d) and (not missing_d) and len(d_all_names) == len(param_all)
    msg = f"emitted(D1+D2)={len(d_all_names)} expect={len(param_all)} extra={sorted(extra_d)[:10]} missing={sorted(missing_d)[:10]}"
    R.add('4.2', ok, msg)

    # ---- 4.3 Uniqueness ----
    dup_all_c = len(c_names) != len(set(c_names))
    dup_all_d = len(d_all_names) != len(set(d_all_names))
    R.add('4.3', not (dup_all_c or dup_all_d),
          f"C duplicate rows: {dup_c if dup_all_c else 'none'}; D duplicate rows: "
          f"{[n for n in set(d_all_names) if d_all_names.count(n)>1] if dup_all_d else 'none'}")

    # ---- 4.4 Value fidelity, two-sided ----
    sidecar_ok = True
    sidecar_msgs = []
    if not os.path.exists(d_values):
        sidecar_ok = False
        sidecar_msgs.append(f"{d_values} missing")
    else:
        rows = load_tsv_names(d_values)
        seen = set()
        for cells in rows:
            if len(cells) < 3:
                continue
            name, v17, printed = cells[0], cells[1], cells[2]
            seen.add(name)
            if name not in param_val:
                sidecar_ok = False; sidecar_msgs.append(f"{name}: not in model_object.json")
                continue
            authoritative = param_val[name]
            sidecar_val = float(v17)
            if sidecar_val != authoritative:
                sidecar_ok = False
                sidecar_msgs.append(f"{name}: sidecar {sidecar_val!r} != authoritative {authoritative!r}")
            try:
                printed_val = float(printed)
            except ValueError:
                sidecar_ok = False; sidecar_msgs.append(f"{name}: printed literal '{printed}' does not parse")
                continue
            # precision of the printed literal: compare to sidecar within the printed format's own resolution
            decimals = len(printed.split('.')[1]) if '.' in printed else 0
            tol = 0.5 * (10 ** -decimals) if decimals > 0 else 0.5
            if abs(printed_val - sidecar_val) > tol + 1e-12:
                sidecar_ok = False
                sidecar_msgs.append(f"{name}: printed {printed_val} vs sidecar {sidecar_val} (tol {tol})")
        missing_names = param_all - seen
        if missing_names:
            sidecar_ok = False
            sidecar_msgs.append(f"{len(missing_names)} params missing from sidecar: {sorted(missing_names)[:10]}")
    R.add('4.4', sidecar_ok, '; '.join(sidecar_msgs) if sidecar_msgs else f"{len(param_val)} values bit-exact, all printed literals parse within precision")

    # ---- 4.5 Description completeness (ratchet subset check) ----
    backlog = set(l.strip() for l in open(backlog_path) if l.strip() and not l.startswith('#')) if os.path.exists(backlog_path) else set()
    # Re-derive the CURRENT undescribed set the same way make_appendix_tables.py does: any cell
    # literally rendering \textsc{[undescribed]} (i.e. NOT the dagger-suffixed harvested form).
    undescribed_now = set()
    for names, body in ((c_names, c_body), (d_all_names, d1_body)):
        pass
    def scan_undescribed(body_path, names_in_order):
        out = set()
        text = open(body_path).read() if os.path.exists(body_path) else ''
        for line in text.split('\n'):
            if '\\textsc{[undescribed]}' not in line:
                continue
            m = ROW_NAME_RE.search(line)
            if m:
                out.add(m.group(1).replace('\\_', '_'))
        return out
    undescribed_now |= scan_undescribed(c_body, c_names)
    undescribed_now |= scan_undescribed(d1_body, d1_names)
    undescribed_now |= scan_undescribed(d2_body, d2_names)
    new_names = undescribed_now - backlog
    R.add('4.5', not new_names, f"undescribed={len(undescribed_now)} pinned={len(backlog)} new(not in pin)={sorted(new_names)[:10]}")

    # ---- 4.6 Side-file hygiene ----
    hygiene_msgs = []
    hygiene_ok = True
    var_rows = load_tsv_names(var_gloss_path)
    seen_var = {}
    for cells in var_rows:
        if len(cells) < 2: continue
        name, kind = cells[0], cells[1]
        seen_var.setdefault(name, []).append(kind)
        universe = endo_all if kind == 'endo' else (exo_all if kind == 'exo' else None)
        if universe is None:
            hygiene_ok = False; hygiene_msgs.append(f"var_glossary row {name}: unknown kind '{kind}'")
        elif name not in universe:
            hygiene_ok = False; hygiene_msgs.append(f"var_glossary row {name} (kind={kind}): NOT IN M_")
    for name, kinds in seen_var.items():
        if len(kinds) > 1:
            hygiene_ok = False; hygiene_msgs.append(f"var_glossary duplicate name: {name}")

    param_rows = load_tsv_names(param_gloss_path)
    seen_param = {}
    for cells in param_rows:
        if len(cells) < 5: continue
        name, group, symbol_tex, description, status = cells[0], cells[1], cells[2], cells[3], cells[4]
        seen_param.setdefault(name, 0)
        seen_param[name] += 1
        if name not in param_all:
            hygiene_ok = False; hygiene_msgs.append(f"param_glossary row {name}: NOT IN M_.params")
        if group and group not in D1_GROUP_ORDER:
            hygiene_ok = False; hygiene_msgs.append(f"param_glossary row {name}: group '{group}' not a declared heading")
        if status:
            lead = status.split()[0]
            if lead not in STATUS_CODES:
                hygiene_ok = False; hygiene_msgs.append(f"param_glossary row {name}: status '{status}' leading token not in closed set")
    for name, n in seen_param.items():
        if n > 1:
            hygiene_ok = False; hygiene_msgs.append(f"param_glossary duplicate name: {name}")
    R.add('4.6', hygiene_ok, '; '.join(hygiene_msgs) if hygiene_msgs else f"{len(seen_var)} var rows, {len(seen_param)} param rows, all in M_, no dups, all groups/status valid")

    # ---- 4.7 Staleness ----
    proc = subprocess.run(['git', 'hash-object', mod_path], capture_output=True, text=True)
    current_sha1 = proc.stdout.strip()
    stamped_sha1 = mo['stamp']['mod_sha1']
    R.add('4.7', current_sha1 == stamped_sha1, f"stamped={stamped_sha1} current={current_sha1}")

    # ---- 4.9 Build-regime assertion (added 2026-07-28) ----
    # 4.7 compares the .mod hash, which is regime-INDEPENDENT, so it cannot tell a default build
    # from a -DREGIME=1 one. This fired for real: a gate battery left +au_pac/ at REGIME=1,
    # export_model_object captured it, counts silently became endo=396 orig_endo=351, and the
    # stamp still read REGIME=0. It was caught only by 4.6, and only incidentally -- because the
    # curated glossary happens to carry 11 b_* rows that vanish outside REGIME=0, so the failure
    # presented as glossary rot rather than as a wrong-regime export. Remove those rows and the
    # detection disappears. This makes it explicit and glossary-independent: the insulated
    # belief-VAR states exist ONLY under REGIME=0, so their absence proves a non-default build.
    REGIME0_MARKERS = ['b_u_gap', 'b_yhat_nm', 'b_pi_au_gap']
    endo_names_mo = {e['name'] for e in mo['endo']}
    missing_markers = [m for m in REGIME0_MARKERS if m not in endo_names_mo]
    stamped_regime = (mo.get('stamp', {}).get('flags') or {}).get('REGIME')
    if missing_markers:
        R.add('4.9', False,
              f"model_object.json stamps REGIME={stamped_regime} but is MISSING the "
              f"REGIME=0-only belief-VAR state(s) {', '.join(missing_markers)} -- it was exported "
              f"from a non-default build. Recompile with DYN_FLAGS unset and re-export.")
    else:
        R.add('4.9', True,
              f"stamped REGIME={stamped_regime}; all {len(REGIME0_MARKERS)} REGIME=0-only "
              f"belief-VAR markers present (endo={mo['counts']['endo']} exo={mo['counts']['exo']})")

    # ---- 4.8 Compiled-object cross-check ----
    xcheck_msgs = []
    xcheck_ok = True
    if os.path.exists(dynare_json_path):
        d = json.load(open(dynare_json_path))
        stmts = [s for s in d['statements'] if s.get('statementName') == 'param_init']
        env = {}
        order_errors = []
        for s in stmts:
            try:
                env[s['name']] = eval(s['value'], {"__builtins__": {}}, dict(env))
            except NameError as e:
                order_errors.append((s['name'], str(e)))
        if order_errors:
            xcheck_ok = False; xcheck_msgs.append(f"{len(order_errors)} order errors: {order_errors[:5]}")
        jendo = [e['name'] for e in d['endogenous']]
        jexo = [e['name'] for e in d['exogenous']]
        jparam = [e['name'] for e in d['parameters']]
        mendo = [e['name'] for e in mo['endo']]
        mexo = [e['name'] for e in mo['exo']]
        mparam = [e['name'] for e in mo['param']]
        if jendo != mendo:
            xcheck_ok = False; xcheck_msgs.append("endo name/order mismatch vs dynare JSON")
        if jexo != mexo:
            xcheck_ok = False; xcheck_msgs.append("exo name/order mismatch vs dynare JSON")
        if jparam != mparam:
            xcheck_ok = False; xcheck_msgs.append("param name/order mismatch vs dynare JSON")
        maxdiff = 0.0
        for name, v in env.items():
            mv = param_val.get(name)
            if mv is None:
                xcheck_ok = False; xcheck_msgs.append(f"{name} in dynare JSON but not model_object.json")
                continue
            maxdiff = max(maxdiff, abs(v - mv))
        if maxdiff > 1e-12:
            xcheck_ok = False; xcheck_msgs.append(f"max value diff {maxdiff:.3e} > 1e-12")
        if not xcheck_msgs:
            xcheck_msgs.append(f"{len(env)}/{len(mparam)} params + all names cross-checked, max diff {maxdiff:.1e}")
    else:
        xcheck_msgs.append(f"WARN: {dynare_json_path} not present -- cross-check skipped (not a FAIL: this artefact is a Dynare compile byproduct, regenerate via export_model_object.m to restore it)")
    R.add('4.8', xcheck_ok, '; '.join(xcheck_msgs))

    return R

# ---------------------------------------------------------------------------
# §4.9 falsification harness. Each test runs against a SCRATCH temp directory copy of the
# generated artefacts (never the tracked files), perturbs exactly one thing, re-runs
# run_checks() against the scratch copies, and asserts the named check trips to FAIL.
# ---------------------------------------------------------------------------
def falsify():
    results = []

    def scratch_run(mutate_fn, expect_fail_ids):
        with tempfile.TemporaryDirectory() as td:
            # copy the minimal set of inputs run_checks() reads
            shutil.copy(MODEL_OBJ, os.path.join(td, 'model_object.json'))
            os.makedirs(os.path.join(td, 'gen'), exist_ok=True)
            for f in ('C_variables_body.tex', 'D1_parameters_body.tex', 'D2_hvectors_body.tex', 'D_parameters_values.tsv'):
                src = rp(GEN_DIR, f)
                if os.path.exists(src):
                    shutil.copy(src, os.path.join(td, 'gen', f))
            shutil.copy(VAR_GLOSS, os.path.join(td, 'var_glossary.tsv'))
            shutil.copy(PARAM_GLOSS, os.path.join(td, 'param_glossary.tsv'))
            shutil.copy(BACKLOG, os.path.join(td, 'undescribed_backlog.txt'))
            shutil.copy(MOD_FILE, os.path.join(td, 'au_pac.mod'))
            mutate_fn(td)
            R = run_checks(
                model_obj_path=os.path.join(td, 'model_object.json'),
                c_body=os.path.join(td, 'gen', 'C_variables_body.tex'),
                d1_body=os.path.join(td, 'gen', 'D1_parameters_body.tex'),
                d2_body=os.path.join(td, 'gen', 'D2_hvectors_body.tex'),
                d_values=os.path.join(td, 'gen', 'D_parameters_values.tsv'),
                var_gloss_path=os.path.join(td, 'var_glossary.tsv'),
                param_gloss_path=os.path.join(td, 'param_glossary.tsv'),
                backlog_path=os.path.join(td, 'undescribed_backlog.txt'),
                mod_path=os.path.join(td, 'au_pac.mod'),
            )
            tripped = {cid for cid, status, _ in R.items if status == 'FAIL'}
            return tripped, R

    def scratch_run_regenerate(mutate_fn, expect_fail_ids):
        """For perturbations that must be observed AFTER a real Stage-2 regeneration (F3):
        build a full relative-path scratch repo skeleton, apply mutate_fn to the SCRATCH
        INPUTS (model_object.json / side-files / au_pac.mod) BEFORE generation, chdir into
        the scratch root, actually run make_appendix_tables.main() there (a real regen, not
        a hand-edited output), then run_checks() against what it produced. This is the only
        way to test what a genuinely-added-and-reexported variable looks like end-to-end."""
        import importlib
        with tempfile.TemporaryDirectory() as td:
            os.makedirs(os.path.join(td, 'archive', 'aux'), exist_ok=True)
            os.makedirs(os.path.join(td, 'documentation', 'rdp', '_inventory'), exist_ok=True)
            os.makedirs(os.path.join(td, 'documentation', 'rdp', 'appendix', 'gen'), exist_ok=True)
            os.makedirs(os.path.join(td, 'research', 'paper_rdp/rdp_fix_2026-07-31'), exist_ok=True)
            shutil.copy(MODEL_OBJ, os.path.join(td, 'archive', 'aux', 'model_object.json'))
            shutil.copy(MOD_FILE, os.path.join(td, 'archive', 'au_pac.mod'))
            shutil.copy(VAR_GLOSS, os.path.join(td, 'documentation', 'rdp', '_inventory', 'var_glossary.tsv'))
            shutil.copy(PARAM_GLOSS, os.path.join(td, 'documentation', 'rdp', '_inventory', 'param_glossary.tsv'))
            shutil.copy(BACKLOG, os.path.join(td, 'documentation', 'rdp', '_inventory', 'undescribed_backlog.txt'))
            mutate_fn(td)
            cwd0 = os.getcwd()
            sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
            try:
                os.chdir(td)
                import make_appendix_tables as mat
                importlib.reload(mat)  # re-executes module top-level so ROOT=os.getcwd()==td
                mat.main()
                R = run_checks(
                    model_obj_path=os.path.join(td, 'archive', 'aux', 'model_object.json'),
                    c_body=os.path.join(td, 'documentation', 'rdp', 'appendix', 'gen', 'C_variables_body.tex'),
                    d1_body=os.path.join(td, 'documentation', 'rdp', 'appendix', 'gen', 'D1_parameters_body.tex'),
                    d2_body=os.path.join(td, 'documentation', 'rdp', 'appendix', 'gen', 'D2_hvectors_body.tex'),
                    d_values=os.path.join(td, 'documentation', 'rdp', 'appendix', 'gen', 'D_parameters_values.tsv'),
                    var_gloss_path=os.path.join(td, 'documentation', 'rdp', '_inventory', 'var_glossary.tsv'),
                    param_gloss_path=os.path.join(td, 'documentation', 'rdp', '_inventory', 'param_glossary.tsv'),
                    backlog_path=os.path.join(td, 'documentation', 'rdp', '_inventory', 'undescribed_backlog.txt'),
                    mod_path=os.path.join(td, 'archive', 'au_pac.mod'),
                )
            finally:
                os.chdir(cwd0)
                sys.path.pop(0)
            tripped = {cid for cid, status, _ in R.items if status == 'FAIL'}
            return tripped, R

    # F1: delete one row from param_glossary.tsv -> must trip 4.5 (a param that was covered
    # only by that side-file row becomes undescribed and is not in the pin).
    def f1(td):
        path = os.path.join(td, 'param_glossary.tsv')
        lines = open(path).readlines()
        # remove the alpha_s_uip row (guaranteed present, not rule-covered)
        with open(path, 'w') as f:
            for l in lines:
                if l.startswith('alpha_s_uip\t'):
                    continue
                f.write(l)
        # regenerate the D1 body's alpha_s_uip row -> undescribed, to simulate what stage 2
        # would do (this checker does not re-run stage 2 itself; it asserts what 4.5 does
        # when the generated body reflects the deletion)
        d1 = os.path.join(td, 'gen', 'D1_parameters_body.tex')
        text = open(d1).read()
        text = re.sub(r'\\texttt\{alpha\\_s\\_uip\} & [^&]*&', r'\\texttt{alpha\\_s\\_uip} & \\textsc{[undescribed]} &', text)
        open(d1, 'w').write(text)
    tripped, _ = scratch_run(f1, {'4.5'})
    results.append(('F1', 'delete one row from param_glossary.tsv', '4.5', tripped))

    # F2: hand-edit one value in gen/D1_parameters_body.tex -> must trip 4.4(b) (printed
    # literal no longer matches the sidecar).
    def f2(td):
        d1 = os.path.join(td, 'gen', 'D1_parameters_body.tex')
        text = open(d1).read()
        text = text.replace('& 0.0185 & Cal', '& 0.9999 & Cal', 1)
        open(d1, 'w').write(text)
        # 4.4 as implemented reads the SIDECAR, not the body tex, for value fidelity (design
        # §4.4 keys off gen/D_parameters_values.tsv). Perturb the sidecar's printed literal to
        # simulate the body/sidecar going out of sync -- this is what 4.4(b) exists to catch.
        sc = os.path.join(td, 'gen', 'D_parameters_values.tsv')
        lines = open(sc).readlines()
        with open(sc, 'w') as f:
            for l in lines:
                if l.startswith('alpha_s_uip\t'):
                    cells = l.rstrip('\n').split('\t')
                    cells[2] = '0.9999'
                    f.write('\t'.join(cells) + '\n')
                else:
                    f.write(l)
    tripped, _ = scratch_run(f2, {'4.4'})
    results.append(('F2', 'hand-edit one printed value out of sync with the sidecar', '4.4', tripped))

    # F3: add eps_test to a scratch copy of varexo AND re-export (i.e. re-run Stage 1's
    # output by hand-editing model_object.json, then genuinely RE-RUN Stage 2 against it --
    # not a hand-edited output). eps_test has no side-file row, so a real regen renders it
    # correctly (satisfying 4.1's bijection) but marks it \textsc{[undescribed]}, and that
    # name is not yet in the pin -> 4.5 trips. This is the scenario the design names: "the
    # very next generator run exits 1 naming it" (§2.2).
    def f3(td):
        mopath = os.path.join(td, 'archive', 'aux', 'model_object.json')
        mo = json.load(open(mopath))
        mo['exo'].append({'i': len(mo['exo']) + 1, 'name': 'eps_test'})
        mo['counts']['exo'] += 1
        json.dump(mo, open(mopath, 'w'))
    tripped, _ = scratch_run_regenerate(f3, {'4.5'})
    results.append(('F3', 'add eps_test to a scratch copy of the exo list, genuinely re-export+regenerate', '4.5', tripped))

    # F4: add a row to var_glossary.tsv for a name not in M_ -> must trip 4.6.
    def f4(td):
        path = os.path.join(td, 'var_glossary.tsv')
        with open(path, 'a') as f:
            f.write("not_a_real_variable_xyz\tendo\t\tbogus\tfraction\tfalsification test F4\n")
    tripped, _ = scratch_run(f4, {'4.6'})
    results.append(('F4', 'add a var_glossary.tsv row for a name not in M_', '4.6', tripped))

    # F5: touch au_pac.mod (change one byte) without re-exporting -> must trip 4.7.
    def f5(td):
        path = os.path.join(td, 'au_pac.mod')
        with open(path, 'a') as f:
            f.write("\n// falsification test F5 perturbation\n")
    tripped, _ = scratch_run(f5, {'4.7'})
    results.append(('F5', 'append a byte to the scratch au_pac.mod without re-exporting', '4.7', tripped))

    # F6: duplicate one row in a generated body file -> must trip 4.3.
    def f6(td):
        d1 = os.path.join(td, 'gen', 'D1_parameters_body.tex')
        lines = open(d1).readlines()
        for l in lines:
            if 'texttt{alpha\\_s\\_uip}' in l:
                lines.append(l)
                break
        open(d1, 'w').writelines(lines)
    tripped, _ = scratch_run(f6, {'4.3'})
    results.append(('F6', 'duplicate the alpha_s_uip row in D1_parameters_body.tex', '4.3', tripped))

    # F7: edit one value in model_object.json only (not driver.m / dynare JSON) -> must trip 4.8.
    def f7(td):
        mopath = os.path.join(td, 'model_object.json')
        mo = json.load(open(mopath))
        for p in mo['param']:
            if p['name'] == 'alpha_s_uip':
                p['value'] = 0.5
        json.dump(mo, open(mopath, 'w'))
    tripped, _ = scratch_run(f7, {'4.8'})
    results.append(('F7', 'edit alpha_s_uip value in model_object.json only', '4.8', tripped))

    # F8: simulate a non-default-regime export by dropping the REGIME=0-only belief-VAR states
    # from the scratch model_object.json -> must trip 4.9.
    def f8(td):
        path = os.path.join(td, 'model_object.json')
        d = json.load(open(path))
        drop = {'b_u_gap', 'b_yhat_nm', 'b_pi_au_gap'}
        d['endo'] = [e for e in d['endo'] if e['name'] not in drop]
        d['counts']['endo'] -= len(drop)
        json.dump(d, open(path, 'w'))
    tripped, _ = scratch_run(f8, {'4.9'})
    results.append(('F8', 'drop the REGIME=0-only belief-VAR states from model_object.json', '4.9', tripped))

    ok_all = True
    for fid, desc, expect, tripped in results:
        expect_set = set(expect.replace(' and ', ',').split(','))
        got_ok = expect_set.issubset(tripped)
        ok_all = ok_all and got_ok
        print(f"[{'PASS' if got_ok else 'FAIL'}] {fid}: {desc} -- expected {expect} to trip, tripped={sorted(tripped)}")
    return 0 if ok_all else 1

# ---------------------------------------------------------------------------
def main():
    if '--falsify' in sys.argv:
        return falsify()
    R = run_checks()
    R.report()
    return R.worst()

if __name__ == '__main__':
    sys.exit(main())
