#!/usr/bin/env python3
"""make_pac_policy_tables.py -- the "Expectations" tables of section 5 (FR-BDF's policy-function tables; programme RW generator G6, §1.-1244).

For each PAC host: one table whose rows are the belief states its expectation terms load on and whose columns are the target's components
(each with its own expectation term and kind). Sources, all compiled or generated:
  auspac/model/consumption_joint.mod        the expectation equations pe_* = h_pac_* x state(-1) + ...  (parsed: the state behind every loading)
  auspac/aux/auspac_model_object.json       the loadings' values (export of the compiled model; freshness asserted against the joint's sha1)
  auspac/blocks/<block>.mod                 pac_target_info: component, auxname, kind (component order = h_pac_<host>_componentN)
Writes documentation/rdp/tables/gen_pac_policy_<host>.tex.   --check: PASS iff every file regenerates byte-identically.
A state with no label below STOPS the generator (a new belief state must be named before it is published).
"""
import json, os, re, subprocess, sys

REPO = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..'))
JOINT = os.path.join(REPO, 'auspac', 'model', 'consumption_joint.mod')
OBJ = os.path.join(REPO, 'auspac', 'aux', 'auspac_model_object.json')
TAB = os.path.join(REPO, 'documentation', 'rdp', 'tables')

# host key in h_pac_<key>, block file, section title, the paper's order (section 5)
HOSTS = [('pq', 'prices', 'the non-mining value-added price'), ('l', 'employment', 'market hours'),
         ('consumption', 'consumption', 'household consumption'), ('binv', 'business_inv', 'non-mining business investment'),
         ('mining', None, 'mining investment'), ('ih', 'dwelling', 'dwelling investment')]
# every state an expectation term may load on: (symbol, description, unit class). TREND_GROWTH is the dd component's own growth.
LABEL = {
    'TREND_GROWTH': (r'\Delta y^{O}_{t-1}', "growth of the equation's own trend component", 'fraction'),
    'AU_YHAT_NM': (r'b^{\secnm}', 'non-mining market output gap', 'fraction'),
    'AU_I_GAP': (r'b^{i}', 'cash-rate gap', '\\%/q'), 'AU_I_GAP_LAG': (r'b^{i}_{-1}', 'cash-rate gap, second lag', '\\%/q'),
    'AU_PI_GAP': (r'b^{\pi}', 'inflation gap', '\\%/q'), 'AU_U_GAP': (r'b^{u}', 'unemployment gap', 'pp'),
    'AU_QM_GAP': (r'b^{\secm}', 'mining output gap', 'fraction'), 'AU_YHAT_NMK_GAP': (r'b^{\secnmk}', 'non-market output gap', 'fraction'),
    'AU_YHAT_DW_GAP': (r'b^{\secdw}', 'dwellings output gap', 'fraction'), 'AU_S_GAP': (r'b^{s}', 'real exchange-rate gap', '\\%'),
    'AU_S_GAP_LAG': (r'b^{s}_{-1}', 'real exchange-rate gap, second lag', '\\%'), 'AU_G_GAP': (r'b^{g}', 'fiscal-demand gap', 'fraction'),
    'AU_YHAT_US': (r'b^{us}', 'US output gap', '\\%'), 'AU_DPCOM': (r'\Delta p^{com}', 'commodity-price growth', 'fraction'),
    'AU_PIBAR': (r'\trend{\pi}', 'inflation anchor', '\\%/q'), 'AU_PI_M': (r'\pi^{m}', 'imported inflation', '\\%/q'),
    'AU_YH_RATIO': (r'y^{h}/y', 'household income ratio', 'fraction'), 'AU_TAU_PAYG_GAP': (r'\tau^{payg}', 'income-tax gap', 'fraction'),
    'AU_TAU_GST_GAP': (r'\tau^{gst}', 'consumption-tax gap', 'fraction'), 'AU_IB_NM_HAT': (r'\gap{i}^{b}', 'business-investment target gap component', 'fraction'),
    'AU_RKB_GAP': (r'\gap{r}^{k}', 'user-cost gap', 'fraction'), 'AU_IH_HAT': (r'\gap{i}^{h}', 'dwelling-investment target gap component', 'fraction'),
    'AU_HD_GAP': (r'\gap{h}^{d}', 'housing-demand gap', 'fraction'), 'AU_L_HAT': (r'\gap{l}', 'hours target gap component', 'fraction'),
    'AU_DPOP_BAR': (r'\Delta\trend{pop}', 'trend population growth', 'fraction'), 'AU_PQ_HAT': (r'\gap{p}^{Q}', 'price target gap component', 'fraction'),
    'AU_PIW_GAP': (r'\pi^{w}-\trend{\pi}', 'wage-inflation gap', '\\%/q'),
    'AU_IB_M_O': (r'i^{\secm *}', "mining investment's target (composite)", 'fraction'),
    'AU_PCOM_GAP': (r'\gap{p}^{com}', 'commodity-price gap', 'fraction'), 'AU_PCOM_BAR': (r'\trend{p}^{com}', 'commodity-price trend', 'fraction'),
    # terms OUTSIDE the belief VAR (switch x coefficient x live series), keyed VAR@lag
    'AU_YHD@1': (r'd^{yh}_{t-1}', 'income-ratio gap (live, outside the VAR)', 'fraction'),
    'AU_YHD@2': (r'd^{yh}_{t-2}', 'income-ratio gap, second lag (live, outside the VAR)', 'fraction'),
    'AU_YHP@1': (r'p^{yh}_{t-1}', 'smoothed income-ratio gap (live, outside the VAR)', 'fraction'),
    'AU_YHP@2': (r'p^{yh}_{t-2}', 'smoothed income-ratio gap, second lag (live, outside the VAR)', 'fraction'),
}


def git_hash(path):
    return subprocess.run(['git', '-C', REPO, 'hash-object', path], capture_output=True, text=True, check=True).stdout.strip()


def split_top(rhs):
    terms, depth, cur = [], 0, ''
    for ch in rhs:
        if ch == '(':
            depth += 1
        elif ch == ')':
            depth -= 1
        if ch in '+' and depth == 0:
            terms.append(cur.strip()); cur = ''
        else:
            cur += ch
    terms.append(cur.strip())
    return [t for t in terms if t]


def parse_joint():
    txt = open(JOINT, encoding='utf-8').read()
    eqs = {}
    for m in re.finditer(r'^\s*(pe_\w+|pac_expectation_pac_mining)\s*=\s*(h_pac_[^;]+);', txt, re.M):
        lhs, rhs = m.group(1), m.group(2)
        terms = []
        for t in split_top(rhs):
            hs = re.findall(r'\bh_pac_\w+', t)
            if not hs:   # a term outside the belief VAR: switch*(c1*X(-k)+...) -- each product becomes its own row
                m = re.fullmatch(r'(\w+)\*\((.*)\)', t.replace(' ', ''))
                assert m, 'make_pac_policy_tables: unparsed non-VAR term in %s: %s' % (lhs, t[:80])
                for prod in split_top(m.group(2)):
                    q = re.fullmatch(r'(\w+)\*(AU_\w+)\(-(\d+)\)', prod)
                    assert q, 'make_pac_policy_tables: unparsed product %s in %s' % (prod, lhs)
                    terms.append((('NONVAR', m.group(1), q.group(1)), '%s@%s' % (q.group(2), q.group(3))))
                continue
            assert len(hs) == 1, 'make_pac_policy_tables: term without exactly one loading in %s: %s' % (lhs, t[:80])
            expr = re.sub(r'\s*\*?\s*\b%s\b\s*\*?\s*' % hs[0], '', t, count=1).strip()
            terms.append((hs[0], expr))
        eqs[lhs] = terms
    return eqs


def components(block):
    if block is None:
        return [('pac_expectation_pac_mining', 'AU_IB_M_O', 'dl', None)]
    txt = open(os.path.join(REPO, 'auspac', 'blocks', block + '.mod'), encoding='utf-8').read()
    txt = re.sub(r'//[^\n]*', '', txt)   # a retired component quoted in a comment is not a component
    blk = re.search(r'pac_target_info\(.*?\);(.*?)\nend;', txt, re.S)
    assert blk, 'no pac_target_info in %s.mod' % block
    out = []
    for m in re.finditer(r'component (\w+);\s*auxname (\w+);\s*kind (\w+);(\s*growth ([^;]+);)?', blk.group(1)):
        out.append((m.group(2), m.group(1), m.group(3), m.group(5)))
    return out


def state_of(hname, expr, growth):
    if isinstance(hname, tuple):
        return expr
    m = re.search(r'_var_(\w+)_lag_1$', hname)
    if not m:
        assert hname.endswith('_constant'), hname
        return 'CONSTANT'
    st = m.group(1)
    if st.startswith('AUX_DIFF'):
        assert expr.replace(' ', '') == (growth or '').replace(' ', ''), 'make_pac_policy_tables: %s multiplies %s, not the growth %s' % (hname, expr, growth)
        return 'TREND_GROWTH'
    return st


def fmt(v):
    if v == 0:
        return ''
    if abs(v) >= 1e-3:
        return '%.4f' % v
    m, e = ('%.2e' % v).split('e')
    return r'$%s\times10^{%d}$' % (m, int(e))


def build():
    obj = json.load(open(OBJ, encoding='utf-8'))
    sha = obj['stamp'].get('mod_sha1', '') if isinstance(obj.get('stamp'), dict) else ''
    live = git_hash(JOINT)
    assert sha and live.startswith(sha[:12]), 'make_pac_policy_tables: the model object (%s) is not the compiled joint (%s): re-export it first' % (sha[:12], live[:12])
    P = {p['name']: p['value'] for p in obj['param']}
    eqs = parse_joint()
    files = {}
    for key, block, title in HOSTS:
        comps = components(block)
        cols, rows = [], {}
        hg = [g for _, _, _, g in comps if g]
        assert len(hg) <= 1, 'make_pac_policy_tables: host %s declares %d growth terms' % (key, len(hg))
        for aux, comp, kind, _g in comps:
            growth = hg[0] if hg else None   # the host's one dd growth, a state of EVERY component's expectation
            assert aux in eqs, 'make_pac_policy_tables: no expectation equation %s in the joint' % aux
            cols.append((aux, comp, kind))
            for h, expr in eqs[aux]:
                st = state_of(h, expr, growth)
                if isinstance(h, tuple):
                    assert h[1] in P and h[2] in P, 'make_pac_policy_tables: %s not in the model object' % (h,)
                    rows.setdefault(st, {})[aux] = P[h[1]] * P[h[2]]
                    continue
                assert h in P, 'make_pac_policy_tables: %s not in the model object' % h
                rows.setdefault(st, {})[aux] = P[h]
        missing = [s for s in rows if s not in LABEL and s != 'CONSTANT']
        assert not missing, 'make_pac_policy_tables: unlabelled belief state(s) %s in host %s: name them in LABEL first' % (missing, key)
        order = ['CONSTANT', 'TREND_GROWTH'] + [s for s in LABEL if s != 'TREND_GROWTH']
        L = ['%% GENERATED by documentation/rdp/tools/make_pac_policy_tables.py -- DO NOT EDIT BY HAND.',
             '%% model %s; loadings from auspac/aux/auspac_model_object.json, states from the expectation equations of auspac/model/consumption_joint.mod' % live[:12],
             r'\begin{table}[htbp]\centering\footnotesize\setlength{\tabcolsep}{3pt}',
             r'\caption{Expectation Weights for %s}\label{tab:rw_policy_%s}' % (' '.join(w if w in ('the', 'of') else w[0].upper() + w[1:] for w in title.split(' ')).replace('The ', 'the ', 0), key),
             r'\begin{tabular}{lp{%.1fcm}' % (5.2 if len(cols) <= 2 else 3.6) + 'r' * len(cols) + '}', r'\toprule',
             'State & Description & ' + ' & '.join(r'\texttt{%s}' % a.replace('_', r'\_') + {'dd': ' (trend)', 'dl': ' (stationary)'}.get(k, '') for a, c, k in cols) + r' \\', r'\midrule']
        for s in order:
            if s not in rows or all(abs(rows[s].get(a, 0)) == 0 for a, _, _ in cols):
                continue
            sym, desc, unit = ('', 'constant', '') if s == 'CONSTANT' else LABEL[s]
            L.append(r'%s & %s%s & ' % ('$%s$' % sym if sym else '', desc, ' (%s)' % unit if unit else '') + ' & '.join(fmt(rows[s].get(a, 0)) for a, _, _ in cols) + r' \\')
        L += [r'\bottomrule', r'\end{tabular}',
              r'\par\smallskip\parbox{0.95\textwidth}{\footnotesize\emph{Notes:} Each column is one expectation term of the target, $pe_t = h_0 + h^{\prime} z_{t-1}$, '
              r'headed by its name in the model code. A trend term is the expected growth of the trend component of the target; a stationary term is the expected '
              r'change in a stationary component. Weights multiply each state of the belief VAR in its own units. Blank cells are zero. The weights are computed '
              r'from the belief VAR of Section~\ref{sec:rw_var} and the equation\textquotesingle s discount factor and adjustment speed.}', r'\end{table}']
        files[os.path.join(TAB, 'gen_pac_policy_%s.tex' % key)] = '\n'.join(L) + '\n'
    return files


def main():
    files = build()
    if '--check' in sys.argv:
        bad = [os.path.relpath(p, REPO) for p, t in files.items() if not os.path.exists(p) or open(p, encoding='utf-8').read() != t]
        if bad:
            print('CHECK PAC-POLICY: FAIL (%d finding(s)) -- regenerate: %s' % (len(bad), ', '.join(bad)))
            return 1
        print('CHECK PAC-POLICY: PASS -- %d host policy-function tables regenerate from the compiled model' % len(files))
        return 0
    for p, t in files.items():
        open(p, 'w', encoding='utf-8').write(t)
    print('make_pac_policy_tables: wrote %d tables' % len(files))
    return 0


if __name__ == '__main__':
    sys.exit(main())
