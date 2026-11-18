"""a3_gap_row.py -- programme A3 (2026-11-17): the shared plumbing of a GAP-FORM review row, as rows CT / RY / IHK / DW wrote it by hand.
A gap-form row adds a term that is zero on history and on the no-shock path: it reads an object less a reference exogenous X_AU_<..>REF,
which is the realised object on history (written to the dbase in apply_review_rows.m) and the all-terms-off no-shock path on the projection
(filled in auspac_baseline.m, where the row's switch joins the list of gates the reference pass turns off). So history, the estimates and the
no-shock path do not move, and the switch at zero is the model before the row.

apply(root, name, guard, row_m, hist_m, gate_m, fill_m): inserts the four MATLAB texts at the four anchors the earlier rows used, each asserted
to occur exactly once. `guard` is a string that must NOT be in either file (the row is not applied twice). Every caller refuses without --root."""
import os, sys

ANC_ROW = "% ---- ROW CO7 (programme CO, register 1.-1174; the farm-harvest finding of 1.-1173)."
ANC_HIST = "    assert(any(strcmp(db.name, 'AU_TAU_CIT_GAP')), 'apply_review_rows ROW CT: dbase_updated lacks the company-tax gap');"
ANC_GATE = "    jci = find(strcmp(exon, 'X_AU_CITREF'), 1); if ~isempty(jci), gnm{end+1} = 'au_cti_on'; end"
ANC_FILL = "        if ~isempty(jci)   % ROW CT (register 1.-1181): the company-tax gap, the same quarter"

def root_arg(name):
    a = sys.argv[1:]
    if len(a) < 2 or a[0] != '--root' or not os.path.isdir(a[1]): sys.exit('usage: %s --root <tree>  (REFUSED: no --root)' % name)
    return a[1]

def _sub(t, old, new, what):
    assert t.count(old) == 1, '%s: anchor occurs %d times: %s' % (what, t.count(old), old[:80])
    return t.replace(old, new)

def apply(root, name, guard, row_m, hist_m, gate_m, fill_m):
    f1 = os.path.join(root, 'auspac', 'model', 'apply_review_rows.m'); t1 = open(f1, encoding='utf-8').read()
    f2 = os.path.join(root, 'auspac', 'parity', 'auspac_baseline.m'); t2 = open(f2, encoding='utf-8').read()
    if guard in t1 or guard in t2: sys.exit('REFUSED: row %s is already applied (%s found)' % (name, guard))
    assert 'X_AU_DWHREF' in t1 and 'X_AU_DWHREF' in t2, 'row %s: row DW must be applied first (the tree is not the DWF2 record)' % name
    for txt in (row_m, hist_m, gate_m, fill_m): assert txt.endswith('\n'), 'row %s: each inserted text must end with a newline' % name
    t1 = _sub(t1, ANC_ROW, row_m + ANC_ROW, name + ' row text')
    t1 = _sub(t1, ANC_HIST, hist_m + ANC_HIST, name + ' history fill')
    t2 = _sub(t2, ANC_GATE, gate_m + ANC_GATE, name + ' gate')
    t2 = _sub(t2, ANC_FILL, fill_m + ANC_FILL, name + ' fill')
    open(f1, 'w', encoding='utf-8').write(t1); open(f2, 'w', encoding='utf-8').write(t2)
    print('row %s applied in %s and %s' % (name, f1, f2))

def declare(kind, names):
    """MATLAB text declaring names under 'var' / 'varexo' / 'parameters' in the joint text `txt` (the regexprep idiom of the earlier rows)."""
    lst = ''.join('\\t%s\\n' % n for n in names)
    return ("n0 = numel(txt); txt = regexprep(txt, '^%s\\n', ['%s' newline sprintf('%s')], 'once', 'lineanchors'); "
            "assert(numel(txt) > n0, 'apply_review_rows: %s not declared');\n" % (kind, kind, lst, ' / '.join(names)))

def assign(lines):
    """MATLAB text inserting parameter assignment lines before 'model;'. lines: list of (text, comment)."""
    body = ' '.join("sprintf('%s   // %s\\n')" % (a, c.replace("'", "''")) for a, c in lines)
    return ("n0 = numel(txt); txt = regexprep(txt, '^model;', [%s 'model;'], 'once', 'lineanchors'); "
            "assert(numel(txt) > n0, 'apply_review_rows: %s not assigned');\n" % (body, ' / '.join(a.split('=')[0].strip() for a, _ in lines)))
