#!/usr/bin/env python3
"""make_equation_estimate_tables.py -- the estimates tables of sections 5 and 6 (FR-BDF's per-equation tables, ECB-BASE's two panels:
Target / Dynamic equation; programme RW generator G5, register §1.-1244).

For each principal equation: the parameters ACTIVE in its target equations and in its short-run equation, each with its value, standard error
where an estimate records one, and its provenance class. Sources (compiled or generated, never typed):
  auspac/model/consumption_joint.mod   the equations, by their [name='...'] tag. Terms switched off (a 0/1 switch evaluating to 0) are pruned,
                                       so a parameter is listed only if it acts on the record.
  auspac/aux/auspac_model_object.json  values (freshness asserted against the joint's sha1)
  research/.../evidence/db2/provenance.tsv   class and the block-report tag (DB2.1's table, Check V/PV-TAB): s.e. is read from a tag that
                                       states one ("s.e. x"), or computed as |value / t| from a tag that states the estimate's own t ("t x").
Writes documentation/rdp/tables/gen_est_<key>.tex.   --check: PASS iff every file regenerates byte-identically.
"""
import json, os, re, subprocess, sys

REPO = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..'))
JOINT = os.path.join(REPO, 'auspac', 'model', 'consumption_joint.mod')
OBJ = os.path.join(REPO, 'auspac', 'aux', 'auspac_model_object.json')
PROV = os.path.join(REPO, 'research', 'model_build', 'programmes', 'deployment_blockers_workflow_2026-10-07', 'evidence', 'db2', 'provenance.tsv')
TAB = os.path.join(REPO, 'documentation', 'rdp', 'tables')

# key, title, target equations, short-run equations (joint .mod [name=] tags)
SPECS = [
    ('pq', 'the Non-mining Value-added Price', ['AU_PQ_O', 'AU_PQ_TARGET', 'AU_PQ_HAT'], ['AU_PQ_NM']),
    ('l', 'Market Hours', ['AU_L_O', 'AU_L_TARGET', 'AU_L_HAT'], ['AU_L_MKT']),
    ('consumption', 'Household Consumption', ['AU_HH_OCOR_L', 'AU_HH_TARGET', 'AU_YH_RATIO'], ['AU_HH_COR']),
    ('binv', 'Non-mining Business Investment', ['AU_IB_NM_O', 'AU_IB_NM_TARGET', 'AU_IB_NM_HAT', 'AU_Q_GAP'], ['AU_IB_NM']),
    ('mining', 'Mining Investment', ['AU_IB_M_O', 'AU_CF_IBM_GAP', 'AU_KM_TGAP'], ['AU_IB_M']),
    ('ih', 'Dwelling Investment', ['AU_IH_O', 'AU_IH_TARGET', 'AU_IH_HAT'], ['AU_IH']),
    ('wages', 'Wages', ['AU_W_O', 'AU_RW_L'], ['AU_W']),
    ('exports', 'Exports', ['AU_X_NR_O', 'AU_X_AG_O', 'AU_X_RES_O'], ['AU_X_NR', 'AU_X_AG', 'AU_X_RES']),
    ('imports', 'Imports', ['AU_M_O'], ['AU_M']),
]
STATUS = {'ESTIMATED-AU': 'estimated', 'CALIBRATED': 'calibrated', 'PORTED': 'ported', 'PORTED-BY-VALUE (unverified)': 'ported (by value)',
          'RESTRICTION': 'restriction', 'DERIVED-FROM-ESTIMATE': 'derived from an estimate', 'LAUNCH/NORMALISATION': 'normalisation',
          'MINTED': 'minted', 'UNCLASSIFIED': 'unclassified'}
SKIP_CLASSES = {'TYPED/SWITCH', 'MINTED'}   # switches are evaluated away; minted terms (h-loadings, growth neutrality) are the expectations tables'


def git_hash(path):
    return subprocess.run(['git', '-C', REPO, 'hash-object', path], capture_output=True, text=True, check=True).stdout.strip()


def equations():
    txt = open(JOINT, encoding='utf-8').read()
    E = {}
    for m in re.finditer(r"\[[^\]]*\bname='(\w+)'[^\]]*\]\s*\n\s*([^;]+);", txt):
        E[m.group(1)] = m.group(2)
    return E


def split_top(s, seps):
    out, depth, cur, i = [], 0, '', 0
    while i < len(s):
        ch = s[i]
        if ch == '(':
            depth += 1
        elif ch == ')':
            depth -= 1
        if depth == 0 and ch in seps and cur.strip() and not re.search(r'[eE]$', cur) and cur.strip()[-1] not in '*/^(':
            out.append(cur); cur = ch if ch == '-' else ''
        else:
            cur += ch
        i += 1
    out.append(cur)
    return [o.strip().lstrip('+').strip() for o in out if o.strip().lstrip('+').strip()]


def factor_value(f, SW):
    """the factor's numeric value if it involves only numbers and switches, else None."""
    g = f.strip().lstrip('-')
    names = re.findall(r'[A-Za-z_]\w*', g)
    if not names or any(n not in SW for n in names):
        if names:
            return None
    try:
        return eval(re.sub(r'[A-Za-z_]\w*', lambda m: repr(SW[m.group(0)]), g).replace('^', '**'), {'__builtins__': {}})
    except Exception:
        return None


def active_names(expr, SW):
    names = set()
    for term in split_top(expr, '+-'):
        facs = split_top(term.lstrip('-'), '*/')
        if any(factor_value(f, SW) == 0 for f in facs):
            continue   # switched off on the record
        for f in facs:
            f = f.strip().lstrip('-')
            m = re.fullmatch(r'([A-Za-z_]\w*)?\((.*)\)', f, re.S)
            if m and not (m.group(1) or '').startswith(('AU_', 'X_', 'AUX_')):
                names |= active_names(m.group(2), SW)
            else:
                names |= set(re.findall(r'[A-Za-z_]\w*', f))
    return names


def fmt(v):
    if v is None:
        return ''
    if v == 0:
        return '0'
    if 1e-3 <= abs(v) < 1e4:
        return '%.4f' % v
    m, e = ('%.2e' % v).split('e')
    return r'$%s\times10^{%d}$' % (m, int(e))


def se_of(value, tag):
    m = re.search(r's\.e\.\s*([0-9.]+(?:e-?\d+)?)', tag)
    if m:
        return float(m.group(1))
    m = re.search(r'(?:R89|OLS|NLS|estimate)[^;|]*?\bt\s*(-?[0-9]+\.[0-9]+)', tag)
    if m and float(m.group(1)) != 0 and value:
        return abs(value / float(m.group(1)))
    return None


def build():
    obj = json.load(open(OBJ, encoding='utf-8'))
    sha = obj['stamp']['mod_sha1']; live = git_hash(JOINT)
    assert live.startswith(sha[:12]), 'make_equation_estimate_tables: model object %s is not the compiled joint %s' % (sha[:12], live[:12])
    P = {p['name']: p['value'] for p in obj['param']}
    PV = {}
    with open(PROV, encoding='utf-8') as fh:
        rows = [l.rstrip('\n').split('\t') for l in fh if not l.startswith('#')]
    hdr = rows[0]
    for r in rows[1:]:
        d = dict(zip(hdr, r)); PV[d['name']] = d
    SW = {n: P[n] for n, d in PV.items() if d['class'] == 'TYPED/SWITCH' and n in P}
    E = equations()
    files = {}
    for key, title, tgt, sr in SPECS:
        for n in tgt + sr:
            assert n in E, 'make_equation_estimate_tables: no equation tagged %s in the joint' % n
        seen = set(); panels = []
        for label, names in (('Target', tgt), ('Dynamic equation', sr)):
            ps = []
            for n in names:
                for p in sorted(active_names(E[n], SW)):
                    if p in P and p not in seen and not p.startswith('h_pac_') and 'growth_neutrality' not in p and PV.get(p, {}).get('class') not in SKIP_CLASSES \
                            and not (PV.get(p, {}).get('class') == 'RESTRICTION' and P[p] == 0):   # a zero restriction is a term imposed off
                        assert p in PV, 'make_equation_estimate_tables: %s has no provenance row' % p
                        seen.add(p); ps.append(p)
            panels.append((label, ps))
        L = ['%% GENERATED by documentation/rdp/tools/make_equation_estimate_tables.py -- DO NOT EDIT BY HAND.',
             '%% model %s; equations %s' % (live[:12], ', '.join(tgt + sr)),
             r'\begin{table}[htbp]\centering\small',
             r'\caption{Coefficients of %s}\label{tab:rw_est_%s}' % (title, key),
             r'\begin{tabular}{lrrl}', r'\toprule', r'Parameter & Value & s.e. & Status \\']
        for label, ps in panels:
            L.append(r'\midrule')
            L.append(r'\multicolumn{4}{l}{\emph{%s}} \\' % label)
            if not ps:
                L.append(r'\multicolumn{4}{l}{\quad none} \\')
            for p in ps:
                d = PV[p]
                se = se_of(P[p], d.get('block_report_tags', '') + ' ' + d.get('rule', '')) if d['class'] == 'ESTIMATED-AU' else None
                L.append(r'\texttt{%s} & %s & %s & %s \\' % (p.replace('_', r'\_'), fmt(P[p]), fmt(se), STATUS.get(d['class'], d['class'].lower())))
        L += [r'\bottomrule', r'\end{tabular}',
              r'\par\smallskip\parbox{0.95\textwidth}{\footnotesize\emph{Notes:} Parameters acting on the record (terms switched off, and coefficients restricted to zero, are omitted). '
              r'Status follows the provenance classes of Appendix~D: estimated on Australian data, calibrated (with its source in the text), ported from the '
              r'feature reference, or a theory restriction. Standard errors are those the estimator records; blank where none applies. Expectation loadings '
              r'and the growth-neutrality correction are in the expectations table.}', r'\end{table}']
        files[os.path.join(TAB, 'gen_est_%s.tex' % key)] = '\n'.join(L) + '\n'
    return files


def main():
    files = build()
    if '--check' in sys.argv:
        bad = [os.path.relpath(p, REPO) for p, t in files.items() if not os.path.exists(p) or open(p, encoding='utf-8').read() != t]
        if bad:
            print('CHECK EQ-EST: FAIL (%d finding(s)) -- regenerate: %s' % (len(bad), ', '.join(bad)))
            return 1
        print('CHECK EQ-EST: PASS -- %d equation estimates tables regenerate from the compiled model and the provenance table' % len(files))
        return 0
    for p, t in files.items():
        open(p, 'w', encoding='utf-8').write(t)
    print('make_equation_estimate_tables: wrote %d tables' % len(files))
    return 0


if __name__ == '__main__':
    sys.exit(main())
