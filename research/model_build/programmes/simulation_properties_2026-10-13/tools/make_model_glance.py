#!/usr/bin/env python3
"""make_model_glance.py -- a readable one-page "model at a glance" for AUSPAC, generated from documentation/AUSPAC_MODEL_DESCRIPTION.md
(itself generated from the compiled model by make_dd_model_description.py, Check DD-DESC). Equations and coefficient values are READ from
that file, never typed; only the block map, the regime notes and the recent-changes panel are written here (from the register).
Usage: python3 make_model_glance.py <out.html>"""
import re, sys, html, os
HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.abspath(os.path.join(HERE, '..', '..', '..', '..', '..'))
DESC = os.path.join(REPO, 'documentation', 'AUSPAC_MODEL_DESCRIPTION.md')
t = open(DESC, encoding='utf-8').read()
blob = re.search(r'from the compiled model ([0-9a-f]{12})', t).group(1)
dims = re.search(r'^- endogenous (\d+) \((\d+) auxiliaries, (\d+) named\), exogenous (\d+), parameters (\d+), equations (\d+)', t, re.M).groups()

# ---- blocks: prose + equations
blocks = []
for m in re.finditer(r'^### 1\.(\d+) (\w+) \((\d+) equations\)\n(.*?)(?=^### |^## )', t, re.S | re.M):
    num, name, neq, body = m.groups()
    prose = body.strip().split('\n')[0].strip()
    eqs = []
    for e in re.finditer(r'^- \*\*`([^`]+)`\*\* \(`\.mod:(\d+)`\): `(.*)`\s*$', body, re.M):
        eqs.append((e.group(1), int(e.group(2)), e.group(3)))
    blocks.append(dict(num=int(num), name=name, neq=int(neq), prose=prose, eqs=eqs))
# ---- parameters
P = {}
for m in re.finditer(r'^\| `([^`]+)` \| ([^|]+) \| ([^|]+) \| ([^|]+) \| ([^|]*) \|', t, re.M):
    P[m.group(1)] = dict(v=m.group(2).strip(), cls=m.group(3).strip(), ref=m.group(5).strip())

TITLE = {'consumption': 'Household consumption', 'business_inv': 'Business investment', 'dwelling': 'Dwelling investment',
         'mining': 'Mining investment and commodity prices', 'employment': 'Employment: total hours, the firms\' margin', 'wages': 'Wages',
         'prices': 'Prices and inflation', 'exports': 'Exports', 'imports': 'Imports', 'fiscal': 'Fiscal: government and taxes',
         'financial': 'Financial: rates, exchange rate, external position', 'policy': 'Monetary policy anchors', 'supply': 'Supply: potential output and the labour market',
         'identities': 'Accounting identities', 'generated': 'Builder-generated equations'}
EXTRA = {'wages': ['AU_W', 'AU_W_O', 'AU_RW_L', 'AU_PV_U'],
         'financial': ['AU_I_GAP', 'AU_I10Y_GAP', 'AU_S_GAP', 'AU_S_BAR', 'AU_PV_I_UIP', 'AU_NFA_GDP', 'AU_I_AU'],
         'policy': ['AU_PI_GAP', 'AU_PITAR_EFF', 'AU_PIBAR'],
         'supply': ['AU_YSTAR_L', 'AU_ELS_L', 'AU_U_GAP', 'AU_LFP_GAP', 'AU_H_GAP', 'AU_N_LEVEL', 'AU_KB'],
         'fiscal': ['AU_G', 'AU_G_O', 'AU_IG', 'AU_TAU_G_GAP', 'AU_B_G', 'AU_W_G_GAP'],
         'prices': ['AU_PQ_NM', 'AU_PQ_O', 'AU_PQ_HAT', 'AU_PQ_TARGET', 'AU_PI_AU', 'AU_E_L', 'AU_PI_G', 'AU_PI_IB', 'AU_PI_M_NE'],
         'mining': ['AU_IB_M', 'AU_IB_M_O', 'AU_PCOM_L', 'AU_DPCOM', 'AU_CF_IBM_GAP'],
         'identities': ['AU_YER', 'AU_Y_GAP', 'AU_N_MKT', 'AU_N', 'AU_L_TOT', 'AU_YPH_L'],
         'employment': ['AU_L_MKT', 'AU_L_O', 'AU_L_HAT', 'AU_L_TARGET'],
         'generated': []}
def is_host(e): return e[2].startswith('diff(log(') and ('ecm' in e[2] or 'pac_expectation' in e[2])
def pick(b):
    if b['name'] in EXTRA:
        order = EXTRA[b['name']]; d = {e[0]: e for e in b['eqs']}; return [d[n] for n in order if n in d]
    hosts = [e for e in b['eqs'] if is_host(e)]
    fam = set()
    for h in hosts:
        tg = re.search(r'\*\((\w+)\(-1\)-log\(', h[2]); fam |= {tg.group(1)} if tg else set()
    stems = {re.sub(r'_(TARGET|O)$', '', x) for x in fam}
    rel = [e for e in b['eqs'] if e not in hosts and not e[0].startswith('pe_') and not e[0].startswith('pac_expectation')
           and (e[0] in fam or any(e[0] in (s + '_O', s + '_HAT', s + '_TARGET') for s in stems))]
    return hosts + rel[:4]

def split_terms(rhs):
    out, depth, cur = [], 0, ''
    for i, ch in enumerate(rhs):
        if ch == '(': depth += 1
        elif ch == ')': depth -= 1
        if ch in '+-' and depth == 0 and cur.strip() and not cur.rstrip().endswith(('*', '/')) and not re.search(r'(^|[^A-Za-z_])[0-9.]+[eE]$', cur.rstrip()):
            out.append(cur); cur = ch
        else: cur += ch
    if cur.strip(): out.append(cur)
    return out
def render_eq(text):
    lhs, _, rhs = text.partition(' = ')
    terms = split_terms(rhs.strip())
    body = html.escape(lhs) + ' =\n' + '\n'.join('    ' + html.escape(x.strip()) for x in terms)
    return body
def params_in(text):
    names = set(re.findall(r'\b([a-z][a-z0-9_]*)\b', text)) - {'diff', 'log', 'exp'}
    return sorted(n for n in names if n in P and not n.startswith('h_pac_'))

CLS = {'ESTIMATED-AU': ('est', 'estimated (AU data)'), 'PORTED': ('port', 'ported'), 'PORTED-BY-VALUE (unverified)': ('port', 'ported (by value)'),
       'CALIBRATED': ('cal', 'calibrated'), 'LAUNCH/NORMALISATION': ('launch', 'launch constant'), 'MINTED': ('mint', 'minted'),
       'TYPED/SWITCH': ('switch', 'switch / 0 or 1'), 'UNCLASSIFIED': ('uncl', 'unclassified'),
       'RESTRICTION': ('cal', 'theory restriction'), 'DERIVED-FROM-ESTIMATE': ('est', 'derived from an estimate')}   # RDP review D20 (register 1.-1236): the classifier's two new classes
def chip(c):
    k, lab = CLS.get(c, ('uncl', c.lower())); return '<span class="chip %s">%s</span>' % (k, html.escape(lab))

def fmt(v):
    try:
        x = float(v)
        return ('%.4g' % x) if (abs(x) >= 1e-3 or x == 0) else ('%.3e' % x)
    except ValueError: return v


# ---------------------------------------------------------------- ANATOMY (FR-BDF style): targets, components, host terms
import glob as _glob
BLK = os.path.join(REPO, 'auspac', 'blocks'); SEC = os.path.join(REPO, 'documentation', 'rdp', 'sections')
TI = {}   # component name -> (kind, auxname, block); auxname -> component
AUX = {}
for f in sorted(_glob.glob(os.path.join(BLK, '*.mod'))):
    if 'design2' in f: continue
    src = open(f, encoding='utf-8').read()
    for m in re.finditer(r'^pac_target_info\((\w+)\);(.*?)^end;', src, re.S | re.M):
        comp = None
        for line in m.group(2).split('\n'):
            line = line.split('//')[0].strip()
            c = re.match(r'component (\w+);', line); a = re.match(r'auxname (\w+);', line); k = re.match(r'kind (\w+);', line)
            if c: comp = c.group(1); TI[comp] = {'kind': None, 'aux': None, 'model': m.group(1)}
            if a and comp: TI[comp]['aux'] = a.group(1); AUX[a.group(1)] = comp
            if k and comp: TI[comp]['kind'] = k.group(1)
# variable meanings: the paper's notation tables first, then written glosses (read off each defining equation), then the unit class
GL = {}
for f in sorted(_glob.glob(os.path.join(SEC, 'S*.tex'))):
    for line in open(f, encoding='utf-8'):
        if line.lstrip().startswith('%'): continue
        m = re.search(r'&\s*((?:\\texttt\{[^}]+\}[,\s]*(?:and\s*)?)+)&\s*(.*?)\\\\\s*$', line)
        if not m: continue
        if re.match(r'\s*[-+$0-9]', m.group(2)) or '&' in m.group(2): continue   # a parameter-table row, not a notation row
        names = [n.replace('\\_', '_') for n in re.findall(r'\\texttt\{([^}]+)\}', m.group(1))]
        parts = [x.strip() for x in m.group(2).strip().split(';')]
        for i, n in enumerate(names):
            for nn in re.split(r',\s*', n):
                if nn.startswith('AU_') and nn not in GL:
                    d = parts[i] if len(parts) == len(names) else m.group(2).strip()
                    GL[nn] = re.sub(r'\$[^$]*\$', '', d).replace('\\', '').replace('{', '').replace('}', '').strip()
GL.update({k: v for k, v in {
    'AU_PIW_GAP': 'wage inflation net of trend productivity growth and the inflation anchor (% per quarter)',
    'AU_Q_GAP': 'effective labour relative to the business capital stock, adjusted for its user cost (capital accelerator)',
    'AU_ELS_L': 'effective labour supply at the NAIRU (log)', 'AU_YHAT_NM': 'non-mining output gap (fraction)',
    'AU_QM_GAP': 'mining output gap (fraction)', 'AU_RER_PQ_GAP': 'competitor import prices relative to domestic non-mining prices (fraction)',
    'AU_PQ_NM_CYC': 'cyclical part of the non-mining price level (%)', 'AU_PV_U': 'wage slack: the lagged unemployment gap (fraction)',
    'AU_X_NR_O': 'non-resource exports target (log)', 'AU_X_RES_O': 'resource exports target: mining output less domestic use (log)',
    'AU_M_O': 'imports target (log)', 'AU_IB_M_O': 'mining investment target (log)', 'AU_PV_YH': 'belief present value of the household income ratio',
    'AU_L_O': 'trend market hours, the target\'s trend component (log)', 'AU_L_HAT': 'cyclical labour requirement, the target\'s gap component (log deviation)',
    'AU_IB_NM_O': 'trend component: effective labour supply scaled (log)', 'AU_IB_NM_HAT': 'cyclical component: output gap and user cost (log deviation)',
    'AU_IH_O': 'trend component: effective labour supply scaled (log)', 'AU_IH_HAT': 'cyclical component: sector output gaps, rate and inflation gaps (log deviation)',
    'AU_PQ_O': 'trend component: the non-mining price level less its cyclical part (log)', 'AU_PQ_HAT': 'cyclical component: demand, rate, inflation, slack, wage and GST gaps',
    'AU_HH_OCOR_L': 'permanent income: potential private income plus terms-of-trade gains (log)',
    'AU_I_GAP': 'policy (cash) rate gap (% per quarter)', 'AU_PI_GAP': 'inflation gap to the anchor (% per quarter)',
    'AU_CF_IBM_GAP': 'mining cash flow (commodity price net of rent share, log)', 'AU_W_O': 'wage target (log)',
    'AU_WT_H_REAL_GAP': 'real labour income gap: wage bill relative to trend effective labour, plus the personal income-tax (PAYG) leg (fraction)',
    'AU_TR_H_REAL_GAP': 'real transfer income gap: tax, unemployment and personal income-tax (PAYG) legs (fraction)',
    'AU_PROP_H_REAL_GAP': 'real property income gap relative to trend effective labour (fraction)',
    'AU_P_STAR_L': 'domestic price trend: accumulates the inflation anchor (log x100)',
    'AU_UC_H_GAP': 'housing user-cost gap: mortgage rate less expected inflation and house-price growth, plus property tax (fraction)',
    'AU_DLN_PH': 'real house-price growth (expected capital gain)', 'AU_X_NR_GAP': 'non-resource exports target less actual (log)',
    'AU_X_RES_GAP': 'resource exports target less actual (log)', 'AU_IAD_L': 'import-weighted domestic absorption (log)',
    'AU_RPM_NE_GAP': 'relative price of non-energy imports (fraction)', 'AU_QN_GC_TARGET': 'government consumption target path: potential growth',
    'AU_DLN_KM': 'mining capital growth (accumulated from investment)',
    'AU_PQ_NM': 'non-mining price level (the price host)', 'AU_P_IH_L': 'dwelling investment price level (log x100)', 'AU_P_C_L': 'consumer price level (log x100)',
    'AU_LSTAR_MKT_L': 'trend market hours: trend market heads x trend hours per worker (log)',
}.items()})   # the written glosses win: the paper's notation rows sometimes describe two names at once
UC = {m.group(1): m.group(2).strip() for m in re.finditer(r'^\| `(AU_\w+)` \| ([^|]+) \|', t, re.M)}
def means(v):
    g = GL.get(v); u = UC.get(v, '')
    return (g if g else (u if u else '')).strip()
def lvl_or_gap(v):
    if re.search(r'_(GAP|HAT|RATIO|CYC)$', v): return 'gap'
    if re.search(r'_(L|O|TARGET|OCOR_L)$', v): return 'level'
    return ''
KIND = {'dd': 'a trend in logs: agents forecast its growth', 'dl': 'a stationary gap: agents forecast its changes',
        'll': 'a stationary gap: agents forecast its level', None: ''}
EQ = {e[0]: e for b in blocks for e in b['eqs']}
def vars_in(x): return [v for v in dict.fromkeys(re.findall(r'\b(AU_\w+|pe_\w+|pac_expectation_\w+)\b', x))]
def coefs(x): return [(n, P[n]['v'], P[n]['cls']) for n in params_in(x) if 'growth_neutrality' not in n]
def cstr(x):
    c = coefs(x); return ', '.join('<code>%s</code> %s' % (html.escape(n), fmt(v)) for n, v, _ in c) if c else '—'
def role(term, host):
    tt = term.strip(); h = re.escape(host)
    if 'growth_neutrality' in tt: return ('growth neutrality', 'keeps the host on its target\'s growth path')
    m = re.search(r'pe_\w+|pac_expectation_\w+', tt)
    if m:
        comp = AUX.get(m.group(0))
        return ('expectation', 'expected path of %s' % (('<code>%s</code> (%s)' % (comp, html.escape(means(comp)))) if comp else 'the whole target'))
    if re.search(r'\(\w+\(-1\)-log\(%s\(-1\)\)\)' % h, tt): return ('error correction', 'closes the gap between the target and the host')
    if re.search(r'ecm', tt): return ('error correction', 'on %s' % ', '.join('<code>%s</code>' % v for v in vars_in(tt)))
    if re.search(r'diff\(log\(%s\(-1\)\)\)|AU_DLN_' % h, tt): return ('momentum', 'lagged growth of the host')
    if re.fullmatch(r'[+-]?\s*res_\w+', tt): return (None, None)
    if not vars_in(tt): return ('drift', 'constant trend growth')
    return ('short-run leg', '; '.join('<code>%s</code>%s' % (v, (' — ' + html.escape(means(v))) if means(v) else '') for v in vars_in(tt) if not v.startswith('res_')))
def anatomy(host_eq):
    host = re.match(r'diff\(log\((\w+)\)\)', host_eq[2]).group(1)
    lhs, _, rhs = host_eq[2].partition(' = ')
    tg = re.search(r'\*\((\w+)\(-1\)-log\(%s\(-1\)\)\)' % re.escape(host), rhs)
    out = ['<div class="anat"><h4>Anatomy of <code>%s</code></h4>' % host]
    if tg and tg.group(1) in EQ:
        tname = tg.group(1); trhs = EQ[tname][2].partition(' = ')[2]
        rows = []; terms_ = []
        for term in split_terms(trhs):
            ps = tuple(params_in(term))
            if terms_ and ps and terms_[-1][1] == ps: terms_[-1][0].append(term)
            else: terms_.append([[term], ps])
        for grp, _ps in terms_:
            term = ' '.join(grp)
            vs = [v for v in vars_in(term) if not v.startswith('res_')]
            if not vs:
                rows.append('<tr><td>constant</td><td>%s</td><td class="muted">normalisation</td></tr>' % cstr(term)); continue
            comp = next((v for v in vs if v in TI), None)
            if comp: kind = '<span class="pill %s">component · %s</span>' % (lvl_or_gap(comp) or 'gap', 'level' if TI[comp]['kind'] == 'dd' else 'gap')
            else: kind = '<span class="pill %s">%s</span>' % (lvl_or_gap(vs[0]) or 'other', (lvl_or_gap(vs[0]) or 'driver'))
            desc = '; '.join('<code>%s</code>%s' % (v, (' — ' + html.escape(means(v))) if means(v) else '') for v in vs)
            if len(grp) == 2 and len(vs) == 2 and grp[1].lstrip().startswith('-'):
                desc = '<code>%s</code> relative to <code>%s</code>%s' % (vs[0], vs[1], (' — ' + html.escape(means(vs[0]))) if means(vs[0]) else '')
            rows.append('<tr><td>%s</td><td>%s</td><td>%s</td></tr>' % (kind, desc, cstr(term)))
        out.append('<p class="sub">Target <code>%s</code> = the sum of these terms:</p><div class="tablewrap"><table class="atab"><thead><tr><th>type</th><th>term</th><th>coefficients</th></tr></thead><tbody>%s</tbody></table></div>' % (tname, ''.join(rows)))
        comps = [c for c in TI if c in trhs and re.search(r'\b%s\b' % c, trhs)]
        if comps:
            crows = []
            for c in comps:
                law = EQ.get(c)
                drv = [v for v in vars_in(law[2].partition(' = ')[2]) if v != c and not v.startswith('res_')] if law else []
                crows.append('<tr><td><code>%s</code><div class="muted small">%s</div></td><td>%s</td><td><code>%s</code></td><td>%s</td></tr>' % (
                    c, html.escape(means(c)), KIND.get(TI[c]['kind']), TI[c]['aux'] or '', ('; '.join('<code>%s</code>%s' % (v, (' — ' + html.escape(means(v))) if means(v) else '') for v in drv) + ('<pre class="mini">%s</pre>' % render_eq(law[2]))) if law else '<span class="muted">not an equation in the compiled model (the belief VAR\'s own state)</span>'))
            out.append('<p class="sub">Components of the target, each with its own expectation term:</p><div class="tablewrap"><table class="atab"><thead><tr><th>component</th><th>what agents forecast</th><th>expectation term</th><th>its law and drivers</th></tr></thead><tbody>%s</tbody></table></div>' % ''.join(crows))
    elif tg:
        out.append('<p class="sub">Target <code>%s</code> (no separate equation in the model).</p>' % tg.group(1))
    hrows = []; seen = {}
    for term in split_terms(rhs):
        r_, d_ = role(term, host)
        if r_ is None: continue
        key = (r_, d_, cstr(term))
        if r_ == 'short-run leg' and key in seen:
            hrows[seen[key]] = hrows[seen[key]].replace('</td><td>', ' <span class="muted">(in first differences)</span></td><td>', 1).replace('</span> <span class="muted">(in first differences)</span></td><td>', '</span></td><td>', 1) if False else hrows[seen[key]].replace('<td>' + d_ + '</td>', '<td>' + d_ + ' <span class="muted">(in first differences)</span></td>', 1); continue
        seen[key] = len(hrows)
        hrows.append('<tr><td><span class="pill %s">%s</span></td><td>%s</td><td>%s</td></tr>' % (r_.split()[0], r_, d_, cstr(term)))
    out.append('<p class="sub">The host equation, term by term:</p><div class="tablewrap"><table class="atab"><thead><tr><th>role</th><th>what it does</th><th>coefficients</th></tr></thead><tbody>%s</tbody></table></div></div>' % ''.join(hrows))
    return ''.join(out)


SCRUB = [(", `kind dl`, since row DB1.4, §1.-754", ""), (", `kind dd`", ""), (", `kind dl`, row DB1.4", ""), (", disclosure 34", ""),
         (" (the calibrated leg, disclosure 3)", " (a calibrated leg)"), ("the Design II target", "the target"),
         (" is the host whose whole target is of kind `dl` (since row DB1.4 the stationary gap components of consumption, employment, business investment and prices are `dl` too, §1.-754)",
          " has a single-component target"),
         (" (expectation of its changes, `kind dl`, row DB1.4)", " (agents forecast its changes)"), (" (row SP.C, disclosure 35)", "")]
def scrub(x):
    for a, b in SCRUB: x = x.replace(a, b)
    x = re.sub(r'\s*\(disclosures? [0-9, and]+\)', '', x); x = re.sub(r',\s*disclosures? [0-9]+', '', x)
    x = re.sub(r'`?kind (dd|dl|ll)`?', '', x); x = re.sub(r'\b(since )?rows? [A-Z][\w.]*', '', x); x = re.sub(r'§1\.-\d+', '', x)
    x = re.sub(r'\bR\d{2,3}\b', '', x); x = re.sub(r'\bL\d{3}[A-Z]\b', '', x)
    x = re.sub(r'\(\s*[,;]*\s*\)', '', x); x = re.sub(r'\s+([,;.)])', r'\1', x); x = re.sub(r',\s*,', ',', x); x = re.sub(r'\(\s*,\s*', '(', x)
    x = x.replace('CHANGES', 'changes')
    return re.sub(r'\s{2,}', ' ', x).strip()

# ---- per-block HTML
cards = []
nav = []
for b in blocks:
    sel = pick(b)
    bid = 'b-' + b['name']
    nav.append('<a href="#%s">%s</a>' % (bid, html.escape(TITLE.get(b['name'], b['name']))))
    eqhtml = []
    for e in sel:
        tag = ' <span class="tag host">PAC host</span>' if is_host(e) else ''
        eqhtml.append('<div class="eq"><div class="eqhead"><code class="vn">%s</code>%s<span class="line">.mod:%d</span></div><pre>%s</pre></div>'
                      % (html.escape(e[0]), tag, e[1], render_eq(e[2])))
    ps = sorted({p for e in sel for p in params_in(e[2])})
    rows = []
    for p in ps:
        if P[p]['cls'] == 'TYPED/SWITCH' or 'growth_neutrality' in p: continue
        rows.append('<tr><td><code>%s</code></td><td class="num">%s</td><td>%s</td></tr>' % (html.escape(p), fmt(P[p]['v']), chip(P[p]['cls'])))
    ptab = ('<table class="ptab"><thead><tr><th>coefficient</th><th class="num">value</th><th>where it comes from</th></tr></thead><tbody>%s</tbody></table>'
            % ''.join(rows)) if rows else '<p class="muted">No free coefficients in the equations shown (switches and minted terms omitted).</p>'
    more = b['neq'] - len(sel)
    cards.append('''<section class="block" id="%s"><header><span class="bn">%s</span><h2>%s</h2><span class="count">%d equations · %d shown</span></header>
<p class="prose">%s</p>%s<div class="cols"><div class="eqs">%s</div><div class="pcol"><h3>Coefficients in these equations</h3>%s</div></div>
<p class="more">%s</p></section>''' % (bid, html.escape(b['name']), html.escape(TITLE.get(b['name'], b['name'])), b['neq'], len(sel), re.sub(r'`([^`]+)`', r'<code>\1</code>', html.escape(scrub(b['prose']))), ''.join(anatomy(e) for e in b['eqs'] if is_host(e)),
       ''.join(eqhtml), ptab, ('The other %d equations of this block are in the full description (§1.%d).' % (more, b['num'])) if more > 0 else ''))

classcount = {}
for p in P.values(): classcount[p['cls']] = classcount.get(p['cls'], 0) + 1
ccrow = ''.join('<li>%s <span class="num">%d</span></li>' % (chip(k), v) for k, v in sorted(classcount.items(), key=lambda kv: -kv[1]))

MAP = '''flowchart LR
  BEL["Belief VAR<br/>expectations pe = h'z"]:::exp
  subgraph DEM [Demand blocks - PAC hosts]
    C[Consumption]; IB[Business investment]; IH[Dwellings]; IM[Mining investment]; G[Government]; X[Exports]; M[Imports]
  end
  Y["GDP, output gap<br/>identities + supply"]
  N[Employment]; U[Unemployment gap]; W[Wages]; PQ["Prices, CPI"]; R["Policy rule<br/>cash rate"]; FIN["10y rate, exchange rate,<br/>NFA, term premium"]; COM[Commodity prices]
  BEL -.-> DEM
  DEM --> Y --> N --> U --> W --> PQ --> R --> FIN --> DEM
  U --> R
  Y --> PQ
  COM --> IM
  COM --> X
  COM --> FIN
  FIN --> PQ
  classDef exp stroke-dasharray: 4 3'''

CHANGES = [
    ('RI.B', '2026-10-11', 'Financial', 'In MCE and HY the UIP present value lost its slow anchor (ρ 0.995). The forward exchange rate no longer carries a 138-quarter memory of a temporary rate shock.', 'Amendment 12, register §1.-793'),
    ('RI.G', '2026-10-12', 'Wages, prices', 'The wage and price lags are estimated excluding 2020Q1–2021Q4. The wage lag moved from 0.526 to 0.175 (t 2.01, knife-edge); the price lag stays ported. Post-COVID recursive re-estimation now runs.', 'Amendment 13, register §1.-796'),
    ('RI.J', '2026-10-12', 'Financial', 'The exchange rate\'s NFA loading is calibrated at the reference comparator\'s point estimate (long-run 0.084 → 0.050). The temporary inflation-target RER tail is about a third shorter.', 'Amendment 14, register §1.-801'),
    ('SP.A', '2026-10-13', 'Employment', 'No change. The hours-per-worker equation was found to be read by no equation, and the AU estimates of the employment host make monetary unemployment worse. Closed by measurement (R211).', 'register §1.-803'),
    ('SP.B', '2026-10-13', 'Mining, trade', 'Not in the model. Building the commodity history on the US$ index makes the A$ income objects read a US$ price. Held, to be combined with CN1 (R213).', 'register §1.-804'),
    ('SP.C', '2026-10-14', 'Employment, supply', 'Firms choose total hours: the employment host is market total hours, hours per worker follow the output gap (estimated, 0.090), and heads are the residual. Total hours and GDP per hour are model objects and scenario outputs.', 'Amendment 15, register §1.-813'),
]
chg = ''.join('<tr><td class="code">%s</td><td>%s</td><td>%s</td><td>%s</td><td class="muted">%s</td></tr>' % (a, d, html.escape(b), html.escape(c), html.escape(r)) for a, d, b, c, r in CHANGES)

IRF_JS = '''<script>
(function () {
  var D = JSON.parse(document.getElementById('irf-data').textContent);
  var CORE = ['gdp', 'consumption', 'business_investment', 'total_investment', 'exports', 'unemployment_rate', 'employment', 'inflation_cpi', 'policy_rate', 'long_rate_10y', 'exchange_rate', 'real_exchange_rate'];
  var LBL = {gdp: 'GDP', consumption: 'Consumption', business_investment: 'Business investment', total_investment: 'Total investment',
    dwelling_investment: 'Dwelling investment', exports: 'Exports', imports: 'Imports', employment: 'Employment', unemployment_rate: 'Unemployment rate',
    inflation_cpi: 'CPI inflation', inflation_gdp_deflator: 'Value-added price inflation', other_wage_inflation: 'Wage inflation',
    policy_rate: 'Policy rate', long_rate_10y: '10-year rate', exchange_rate: 'Exchange rate', real_exchange_rate: 'Real exchange rate',
    trade_balance: 'Trade balance', output_gap: 'Output gap', potential_output: 'Potential output'};
  var PAL = ['var(--l1)', 'var(--l2)', 'var(--l3)', 'var(--l4)'];
  var NS = 'http://www.w3.org/2000/svg';
  function el(t, a, p) { var e = document.createElementNS(NS, t); for (var k in a) e.setAttribute(k, a[k]); if (p) p.appendChild(e); return e; }
  function h(t, cls, txt) { var e = document.createElement(t); if (cls) e.className = cls; if (txt != null) e.textContent = txt; return e; }
  function ticks(lo, hi) {
    var span = hi - lo || 1, raw = span / 3, mag = Math.pow(10, Math.floor(Math.log10(raw))), st = [1, 2, 2.5, 5, 10].map(function (m) { return m * mag; }).filter(function (m) { return m >= raw; })[0];
    var out = []; for (var v = Math.ceil(lo / st) * st; v <= hi + 1e-12; v += st) out.push(Math.abs(v) < 1e-12 ? 0 : v); return out;
  }
  function fmt(v) { var a = Math.abs(v); return a === 0 ? '0' : a >= 10 ? v.toFixed(0) : a >= 1 ? v.toFixed(1).replace(/\\.0$/, '') : v.toPrecision(2).replace(/0+$/, '').replace(/\\.$/, ''); }
  function panel(p, f, cols) {
    var W = 260, H = 150, L = 36, R = 6, T = 6, B = 18, wrap = h('div', 'pan');
    wrap.appendChild(h('p', 'pt', (LBL[p.var] || p.label) + (p.label.indexOf('AUSPAC:') >= 0 ? ' *' : '')));
    wrap.appendChild(h('p', 'pu', p.unit + (f.fx_held && /exchange_rate/.test(p.var) && !/real/.test(p.var) ? ' · held by construction in AUSPAC' : '')));
    var ys = [0], hm = f.hmax;
    Object.keys(p.paper).forEach(function (v) { p.paper[v].forEach(function (q) { ys.push(q[1]); }); });
    p.auspac.forEach(function (q) { ys.push(q[1]); });
    var lo = Math.min.apply(null, ys), hi = Math.max.apply(null, ys); if (hi - lo < 1e-9) { hi += 0.1; lo -= 0.1; }
    var pad = (hi - lo) * 0.08; lo -= pad; hi += pad;
    var X = function (x) { return L + (W - L - R) * x / hm; }, Y = function (y) { return T + (H - T - B) * (hi - y) / (hi - lo); };
    var svg = el('svg', {viewBox: '0 0 ' + W + ' ' + H, role: 'img'});
    var tk = ticks(lo, hi);
    tk.forEach(function (v) { el('line', {x1: L, x2: W - R, y1: Y(v), y2: Y(v), stroke: v === 0 ? 'var(--zero)' : 'var(--grid)', 'stroke-width': 1}, svg);
      var t = el('text', {x: L - 4, y: Y(v) + 3, 'text-anchor': 'end'}, svg); t.textContent = fmt(v); });
    var xs = hm > 24 ? 10 : hm > 12 ? 4 : 2;
    for (var x = 0; x <= hm + 1e-9; x += xs) { var t = el('text', {x: X(x), y: H - 4, 'text-anchor': 'middle'}, svg); t.textContent = x; }
    var desc = [];
    Object.keys(p.paper).forEach(function (v, i) {
      var pts = p.paper[v]; el('polyline', {points: pts.map(function (q) { return X(q[0]).toFixed(1) + ',' + Y(q[1]).toFixed(1); }).join(' '), fill: 'none', stroke: PAL[i % PAL.length], 'stroke-width': 1.6, 'stroke-linejoin': 'round'}, svg);
      var pk = pts.reduce(function (a, q) { return Math.abs(q[1]) > Math.abs(a[1]) ? q : a; }, [0, 0]); desc.push(f.model + ' ' + v + ' peak ' + fmt(pk[1]) + ' at h=' + pk[0]);
    });
    if (p.auspac.length) {
      el('polyline', {points: p.auspac.map(function (q) { return X(q[0]).toFixed(1) + ',' + Y(q[1]).toFixed(1); }).join(' '), fill: 'none', stroke: 'var(--aus)', 'stroke-width': 2.4, 'stroke-dasharray': '6 3', 'stroke-linejoin': 'round'}, svg);
      var ak = p.auspac.reduce(function (a, q) { return Math.abs(q[1]) > Math.abs(a[1]) ? q : a; }, [0, 0]); desc.push('AUSPAC R0 peak ' + fmt(ak[1]) + ' at h=' + ak[0]);
    }
    svg.setAttribute('aria-label', (LBL[p.var] || p.label) + ', ' + p.unit + ': ' + desc.join('; '));
    wrap.appendChild(svg); return wrap;
  }
  var PCOL = {'ECB-BASE': 'var(--l1)', 'FR-BDF-2019': 'var(--l2)', 'FR-BDF-2026': 'var(--l3)'};
  var PNAME = {'ECB-BASE': 'ECB-BASE', 'FR-BDF-2019': 'FR-BDF 2019', 'FR-BDF-2026': 'FR-BDF 2026'};
  function family(figs) {
    // one card per shock family: every paper's lines and every matched AUSPAC arm on the same panel, keyed by variable and unit
    var c = h('article', 'figcard'), hm = Math.max.apply(null, figs.map(function (f) { return f.hmax; }));
    var dl = h('dl', 'defs');
    figs.forEach(function (f) {
      dl.appendChild(h('dt', null, PNAME[f.model] + ' ' + f.fig.split(' p.')[0]));
      dl.appendChild(h('dd', null, f.paper_def + '. AUSPAC: ' + f.auspac_def + ' (arm ' + f.arm + (f.fx_held ? '; nominal exchange rate held over the paper window' : '') + ').'));
    });
    c.appendChild(dl);
    // AUSPAC arms: one line per distinct arm; coloured as its paper when one paper uses it, in the accent when several share it
    var armUsers = {}; figs.forEach(function (f) { (armUsers[f.arm] = armUsers[f.arm] || []).push(f); });
    var armCol = {}; Object.keys(armUsers).forEach(function (a) { armCol[a] = armUsers[a].length > 1 ? 'var(--aus)' : PCOL[armUsers[a][0].model]; });
    var panels = {}, order = [];
    figs.forEach(function (f) {
      f.panels.forEach(function (p) {
        var k = p.var + '|' + p.unit;
        if (!panels[k]) { panels[k] = {var: p.var, unit: p.unit, label: p.label, star: false, held: false, paper: [], aus: []}; order.push(k); }
        var P = panels[k]; if (p.label.indexOf('AUSPAC:') >= 0) P.star = true;
        if (f.fx_held && p.var === 'exchange_rate') P.held = true;
        Object.keys(p.paper).forEach(function (v, vi) { P.paper.push({pts: p.paper[v], col: PCOL[f.model], sec: vi > 0, name: PNAME[f.model] + ' · ' + v}); });
        if (p.auspac.length && !P.aus.some(function (a) { return a.arm === f.arm; }))
          P.aus.push({pts: p.auspac, col: armCol[f.arm], arm: f.arm, name: 'AUSPAC R0 (' + armUsers[f.arm].map(function (u) { return PNAME[u.model]; }).join(' & ') + ' experiment)'});
      });
    });
    // legend: papers (and their variants), then the AUSPAC arms
    var lg = h('div', 'lgd'), seen = {};
    function sw(col, dash, op, w) { var sv = el('svg', {width: 22, height: 8}); el('line', {x1: 0, x2: 22, y1: 4, y2: 4, stroke: col, 'stroke-width': w, 'stroke-dasharray': dash, 'stroke-opacity': op}, sv); return sv; }
    order.forEach(function (k) { panels[k].paper.forEach(function (l) { if (!seen[l.name]) { seen[l.name] = 1; var s = h('span'); s.appendChild(sw(l.col, 'none', l.sec ? 0.5 : 1, l.sec ? 1.2 : 1.8)); s.appendChild(document.createTextNode(l.name)); lg.appendChild(s); } }); });
    order.forEach(function (k) { panels[k].aus.forEach(function (l) { if (!seen[l.name]) { seen[l.name] = 1; var s = h('span'); s.appendChild(sw(l.col, '6 3', 1, 2.4)); s.appendChild(document.createTextNode(l.name)); lg.appendChild(s); } }); });
    c.appendChild(lg);
    function draw(P) {
      var W = 260, H = 150, L = 36, R = 6, T = 6, B = 18, wrap = h('div', 'pan');
      wrap.appendChild(h('p', 'pt', (LBL[P.var] || P.label) + (P.star ? ' *' : '')));
      wrap.appendChild(h('p', 'pu', P.unit + (P.held ? ' · held by construction in AUSPAC' : '')));
      var ys = [0]; P.paper.concat(P.aus).forEach(function (l) { l.pts.forEach(function (q) { ys.push(q[1]); }); });
      var lo = Math.min.apply(null, ys), hi = Math.max.apply(null, ys); if (hi - lo < 1e-9) { hi += 0.1; lo -= 0.1; }
      var pad = (hi - lo) * 0.08; lo -= pad; hi += pad;
      var X = function (x) { return L + (W - L - R) * x / hm; }, Y = function (y) { return T + (H - T - B) * (hi - y) / (hi - lo); };
      var svg = el('svg', {viewBox: '0 0 ' + W + ' ' + H, role: 'img'});
      ticks(lo, hi).forEach(function (v) { el('line', {x1: L, x2: W - R, y1: Y(v), y2: Y(v), stroke: v === 0 ? 'var(--zero)' : 'var(--grid)', 'stroke-width': 1}, svg);
        var t = el('text', {x: L - 4, y: Y(v) + 3, 'text-anchor': 'end'}, svg); t.textContent = fmt(v); });
      var xs = hm > 24 ? 10 : hm > 12 ? 4 : 2;
      for (var x = 0; x <= hm + 1e-9; x += xs) { var t = el('text', {x: X(x), y: H - 4, 'text-anchor': 'middle'}, svg); t.textContent = x; }
      var desc = [];
      function line(l, attrs) {
        el('polyline', Object.assign({points: l.pts.map(function (q) { return X(q[0]).toFixed(1) + ',' + Y(q[1]).toFixed(1); }).join(' '), fill: 'none', 'stroke-linejoin': 'round'}, attrs), svg);
        var pk = l.pts.reduce(function (a, q) { return Math.abs(q[1]) > Math.abs(a[1]) ? q : a; }, [0, 0]); desc.push(l.name + ' peak ' + fmt(pk[1]) + ' at h=' + pk[0]);
      }
      P.paper.forEach(function (l) { line(l, {stroke: l.col, 'stroke-width': l.sec ? 1.2 : 1.7, 'stroke-opacity': l.sec ? 0.5 : 1}); });
      P.aus.forEach(function (l) { line(l, {stroke: l.col, 'stroke-width': 2.4, 'stroke-dasharray': '6 3'}); });
      svg.setAttribute('aria-label', (LBL[P.var] || P.label) + ', ' + P.unit + ': ' + desc.join('; '));
      wrap.appendChild(svg); return wrap;
    }
    var core = [], rest = [];
    CORE.forEach(function (v) { order.forEach(function (k) { if (panels[k].var === v && core.indexOf(k) < 0) core.push(k); }); });
    core = core.slice(0, 8); order.forEach(function (k) { if (core.indexOf(k) < 0) rest.push(k); });
    var g = h('div', 'pgrid'); core.forEach(function (k) { g.appendChild(draw(panels[k])); }); c.appendChild(g);
    if (rest.length) {
      var g2 = h('div', 'pgrid'); g2.hidden = true; rest.forEach(function (k) { g2.appendChild(draw(panels[k])); });
      var b = h('button', 'more-btn', 'Show the other ' + rest.length + ' panels'); b.type = 'button';
      b.addEventListener('click', function () { g2.hidden = !g2.hidden; b.textContent = (g2.hidden ? 'Show the other ' : 'Hide the other ') + rest.length + ' panels'; });
      c.appendChild(b); c.appendChild(g2);
    }
    if (order.some(function (k) { return panels[k].star; })) { var n = h('p', 'muted', '* FR-BDF’s value-added price is compared with AUSPAC’s non-mining value-added price.'); n.style.cssText = 'font-size:12px;margin:0'; c.appendChild(n); }
    return c;
  }
  var groups = []; D.figures.forEach(function (f) { if (groups.indexOf(f.group) < 0) groups.push(f.group); });
  var tabs = document.getElementById('irf-tabs'), body = document.getElementById('irf-body'), panes = {};
  groups.forEach(function (g, i) {
    var b = h('button', null, g); b.type = 'button'; b.id = 'irf-tab-' + i; b.setAttribute('role', 'tab'); b.setAttribute('aria-selected', i === 0 ? 'true' : 'false');
    var pane = h('div'); pane.setAttribute('role', 'tabpanel'); pane.hidden = i !== 0;
    pane.appendChild(family(D.figures.filter(function (f) { return f.group === g; })));
    b.addEventListener('click', function () { groups.forEach(function (_, j) { document.getElementById('irf-tab-' + j).setAttribute('aria-selected', j === i ? 'true' : 'false'); panes[j].hidden = j !== i; }); });
    tabs.appendChild(b); body.appendChild(pane); panes[i] = pane;
  });
})();
</script>'''

PAGE = '''<title>AUSPAC at a Glance</title>
<link rel="preconnect" href="https://fonts.googleapis.com"><link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Newsreader:opsz,wght@6..72,500;6..72,600&family=Public+Sans:wght@400;500;600&family=JetBrains+Mono:wght@400;500&display=swap">
<style>
/* Layout: a reference sheet -- sticky block index on the left, one section per model block, equations as set code beside their coefficients. */
:root{
  --bg:#f5f6f3; --panel:#ffffff; --ink:#1d2526; --muted:#5d6869; --rule:#d9dedb; --accent:#1f5f63; --accent-soft:#e3eeec; --code-bg:#eef1ee;
  --est:#2f6b3a; --est-bg:#e2efe2; --port:#3d5873; --port-bg:#e2e9f1; --cal:#8a5a14; --cal-bg:#f5ead6; --launch:#55606a; --launch-bg:#e8ebee;
  --mint:#6a4a86; --mint-bg:#ece4f3; --uncl:#7c3b3b; --uncl-bg:#f3e3e1; --switch:#6b6f6f; --switch-bg:#ececea;
  --l1:#b8612f; --l2:#4f7f3a; --l3:#7d5ba6; --l4:#a3842a; --aus:#1f5f63; --grid:#e4e8e5; --zero:#a9b3b1;
  --f-display:"Newsreader", Georgia, "Times New Roman", serif; --f-body:"Public Sans", system-ui, -apple-system, "Segoe UI", sans-serif; --f-mono:"JetBrains Mono", ui-monospace, Menlo, Consolas, monospace;
}
@media (prefers-color-scheme: dark){:root:not([data-theme="light"]){
  --bg:#131819; --panel:#1a2122; --ink:#e3e8e6; --muted:#9aa5a4; --rule:#2c3637; --accent:#7fc3c2; --accent-soft:#1f3233; --code-bg:#1f2829;
  --est:#9fd3a6; --est-bg:#1f3324; --port:#a9c1dc; --port-bg:#1f2b38; --cal:#e6c084; --cal-bg:#352a17; --launch:#b9c2ca; --launch-bg:#262c31;
  --mint:#cdb3e6; --mint-bg:#2d2338; --uncl:#e7a9a4; --uncl-bg:#3a2321; --switch:#b8bbbb; --switch-bg:#272a2a;
  --l1:#e39a6c; --l2:#9cc98a; --l3:#bba0e0; --l4:#d9c071; --aus:#7fc3c2; --grid:#263031; --zero:#4d5a5b; color-scheme:dark}}
:root[data-theme="dark"]{
  --bg:#131819; --panel:#1a2122; --ink:#e3e8e6; --muted:#9aa5a4; --rule:#2c3637; --accent:#7fc3c2; --accent-soft:#1f3233; --code-bg:#1f2829;
  --est:#9fd3a6; --est-bg:#1f3324; --port:#a9c1dc; --port-bg:#1f2b38; --cal:#e6c084; --cal-bg:#352a17; --launch:#b9c2ca; --launch-bg:#262c31;
  --mint:#cdb3e6; --mint-bg:#2d2338; --uncl:#e7a9a4; --uncl-bg:#3a2321; --switch:#b8bbbb; --switch-bg:#272a2a;
  --l1:#e39a6c; --l2:#9cc98a; --l3:#bba0e0; --l4:#d9c071; --aus:#7fc3c2; --grid:#263031; --zero:#4d5a5b; color-scheme:dark}
*{box-sizing:border-box}
body{background:var(--bg);color:var(--ink);font-family:var(--f-body);font-size:15px;line-height:1.55;padding-inline:16px;padding-block:28px 64px}
.wrap{max-width:1180px;margin:0 auto;display:grid;grid-template-columns:220px minmax(0,1fr);gap:40px}
@media (max-width:860px){.wrap{grid-template-columns:minmax(0,1fr)} nav.index{position:static!important;max-height:none!important}}
nav.index{position:sticky;top:calc(env(safe-area-inset-top,0px) + 16px);align-self:start;max-height:calc(100vh - 32px);overflow:auto;display:flex;flex-direction:column;gap:2px;font-size:13.5px}
nav.index .lab{font-size:11px;letter-spacing:.08em;text-transform:uppercase;color:var(--muted);margin:14px 0 6px}
nav.index a{color:var(--ink);text-decoration:none;padding:3px 8px;border-radius:4px}
nav.index a:hover,nav.index a:focus-visible{background:var(--accent-soft);outline:none}
main{min-width:0;display:flex;flex-direction:column;gap:36px}
h1{font-family:var(--f-display);font-weight:600;font-size:clamp(30px,4vw,42px);line-height:1.1;margin:0;text-wrap:balance}
h2{font-family:var(--f-display);font-weight:600;font-size:24px;margin:0;text-wrap:balance}
h3{font-size:12px;letter-spacing:.07em;text-transform:uppercase;color:var(--muted);margin:0 0 8px;font-weight:600}
.lede{max-width:68ch;color:var(--ink);margin:10px 0 0}
.meta{display:flex;flex-wrap:wrap;gap:8px 22px;margin-top:14px;font-size:13px;color:var(--muted)}
.meta b{color:var(--ink);font-family:var(--f-mono);font-weight:500}
.panel{background:var(--panel);border:1px solid var(--rule);border-radius:8px;padding:20px}
.two{display:grid;grid-template-columns:repeat(auto-fit,minmax(280px,1fr));gap:20px}
.regime{display:flex;flex-direction:column;gap:4px}
.regime .k{font-family:var(--f-mono);font-weight:500;color:var(--accent)}
pre.mermaid{background:transparent;margin:0;overflow-x:auto}
.tablewrap{overflow-x:auto}
table{border-collapse:collapse;width:100%;font-size:13.5px}
th{text-align:left;font-weight:600;font-size:12px;color:var(--muted);border-bottom:1px solid var(--rule);padding:6px 10px 6px 0}
td{border-bottom:1px solid var(--rule);padding:7px 10px 7px 0;vertical-align:top}
td.code{font-family:var(--f-mono);font-weight:500;white-space:nowrap}
.num{text-align:right;font-variant-numeric:tabular-nums;font-family:var(--f-mono);font-size:12.5px;white-space:nowrap}
.muted{color:var(--muted)}
section.block{border-top:2px solid var(--ink);padding-top:14px;display:flex;flex-direction:column;gap:12px;scroll-margin-top:16px}
section.block header{display:flex;flex-wrap:wrap;align-items:baseline;gap:6px 14px}
.bn{font-family:var(--f-mono);font-size:12px;color:var(--accent);background:var(--accent-soft);padding:2px 7px;border-radius:4px}
.count{font-size:12.5px;color:var(--muted);margin-left:auto}
.prose{max-width:80ch;margin:0}
.cols{display:grid;grid-template-columns:minmax(0,1.45fr) minmax(0,1fr);gap:22px}
@media (max-width:980px){.cols{grid-template-columns:minmax(0,1fr)}}
.eqs{display:flex;flex-direction:column;gap:12px;min-width:0}
.eq{min-width:0}
.eqhead{display:flex;align-items:center;gap:8px;margin-bottom:4px}
.vn{font-family:var(--f-mono);font-weight:500;font-size:13px}
.line{margin-left:auto;font-family:var(--f-mono);font-size:11px;color:var(--muted)}
.tag{font-size:10.5px;letter-spacing:.06em;text-transform:uppercase;padding:1px 6px;border-radius:3px;background:var(--accent);color:var(--bg);font-weight:600}
pre{margin:0;background:var(--code-bg);border-radius:6px;padding:10px 12px;font-family:var(--f-mono);font-size:12px;line-height:1.55;overflow-x:auto;white-space:pre}
.pcol{min-width:0}
.ptab td:first-child code{font-family:var(--f-mono);font-size:12px}
.chip{display:inline-block;font-size:11px;padding:1px 7px;border-radius:10px;white-space:nowrap;font-weight:500}
.chip.est{color:var(--est);background:var(--est-bg)} .chip.port{color:var(--port);background:var(--port-bg)} .chip.cal{color:var(--cal);background:var(--cal-bg)}
.chip.launch{color:var(--launch);background:var(--launch-bg)} .chip.mint{color:var(--mint);background:var(--mint-bg)} .chip.uncl{color:var(--uncl);background:var(--uncl-bg)} .chip.switch{color:var(--switch);background:var(--switch-bg)}
ul.cc{list-style:none;padding:0;margin:0;display:flex;flex-wrap:wrap;gap:8px 18px}
ul.cc li{display:flex;align-items:center;gap:6px}
.more{font-size:12.5px;color:var(--muted);margin:0}
.anat{border:1px solid var(--rule);border-radius:8px;padding:14px 16px;background:var(--panel);display:flex;flex-direction:column;gap:8px;min-width:0}
.anat h4{margin:0;font-family:var(--f-display);font-weight:600;font-size:17px}
.sub{margin:4px 0 0;font-size:13px;color:var(--muted)}
.atab td{font-size:13px} .atab td code{font-family:var(--f-mono);font-size:12px}
.small{font-size:11.5px} pre.mini{margin:6px 0 0;font-size:11px;padding:6px 8px}
.pill{display:inline-block;font-size:11px;padding:1px 8px;border-radius:10px;white-space:nowrap;font-weight:600;background:var(--accent-soft);color:var(--accent)}
.pill.level{background:var(--port-bg);color:var(--port)} .pill.gap{background:var(--est-bg);color:var(--est)} .pill.other,.pill.driver{background:var(--cal-bg);color:var(--cal)}
.pill.error{background:var(--accent);color:var(--bg)} .pill.expectation{background:var(--mint-bg);color:var(--mint)} .pill.momentum{background:var(--launch-bg);color:var(--launch)}
.pill.short-run{background:var(--cal-bg);color:var(--cal)} .pill.growth,.pill.drift{background:var(--switch-bg);color:var(--switch)}
.form{font-family:var(--f-mono);font-size:12.5px;background:var(--code-bg);border-radius:6px;padding:10px 12px;overflow-x:auto;white-space:pre}
a{color:var(--accent)}
:focus-visible{outline:2px solid var(--accent);outline-offset:2px}
/* standard shocks: tabs per shock family, one card per paper figure, small-multiple SVG panels */
#irfs{display:flex;flex-direction:column;gap:14px;scroll-margin-top:16px}
#irfs .intro{max-width:80ch;margin:0}
.tabs{display:flex;flex-wrap:wrap;gap:6px}
.tabs button{font:inherit;font-size:13px;padding:5px 12px;border-radius:16px;border:1px solid var(--rule);background:var(--panel);color:var(--ink);cursor:pointer}
.tabs button[aria-selected="true"]{background:var(--accent);border-color:var(--accent);color:var(--bg)}
.figcard{background:var(--panel);border:1px solid var(--rule);border-radius:8px;padding:16px;display:flex;flex-direction:column;gap:10px;min-width:0}
.figcard h4{margin:0;font-family:var(--f-display);font-weight:600;font-size:18px;text-wrap:balance}
.figcard .defs{font-size:12.5px;color:var(--muted);display:grid;grid-template-columns:auto minmax(0,1fr);gap:2px 10px;margin:0}
.figcard .defs dt{font-weight:600;color:var(--ink)} .figcard .defs dd{margin:0}
.lgd{display:flex;flex-wrap:wrap;gap:4px 16px;font-size:12px;color:var(--muted)}
.lgd span{display:inline-flex;align-items:center;gap:6px}
.lgd svg{flex:none}
.pgrid{display:grid;grid-template-columns:repeat(auto-fill,minmax(210px,1fr));gap:10px 14px}
.pan{min-width:0} .pan .pt{font-size:12.5px;font-weight:600;margin:0} .pan .pu{font-size:11px;color:var(--muted);margin:0 0 2px}
.pan svg{display:block;width:100%;height:auto;overflow:visible}
.pan svg text{fill:var(--muted);font-family:var(--f-mono);font-size:9px}
.more-btn{align-self:flex-start;font:inherit;font-size:12.5px;background:none;border:none;color:var(--accent);cursor:pointer;padding:2px 0;text-decoration:underline}
</style>
<div class="wrap">
<nav class="index" aria-label="Blocks"><span class="lab">Overview</span><a href="#map">Block map</a><a href="#regimes">Regimes and the PAC form</a><a href="#prov">Where coefficients come from</a>@@IRFNAV@@<span class="lab">Blocks</span>@@NAV@@</nav>
<main>
<header>
<h1>AUSPAC at a Glance</h1>
<p class="lede">A quarterly semi-structural PAC model of Australia in the FR-BDF / ECB-MC family. The equations and coefficient values on this page are read from the description generated from the compiled model, so they match the code. For each block you get its role, its key equations and the coefficients in them, with where each value comes from.</p>
<div class="meta"><span>model record <b>@@BLOB@@</b></span><span>equations <b>@@NEQ@@</b></span><span>named variables <b>@@NV@@</b></span><span>exogenous <b>@@NX@@</b></span><span>parameters <b>@@NP@@</b></span></div>
</header>
<section id="map" class="panel"><h3>How the blocks connect</h3><pre class="mermaid">@@MAP@@</pre>
<p class="muted" style="margin:10px 0 0;font-size:13px">The main loop: demand → output gap → employment → unemployment gap → wages → prices → policy rule → rates and the exchange rate → demand. Every PAC host also reads its belief-VAR expectations (dashed).</p></section>
<section id="regimes" class="two">
<div class="panel"><h3>The PAC form every behavioural host shares</h3>
<div class="form">Δln y = ec·(y*₋₁ − ln y₋₁) + Σ aⱼ·Δln y₋ⱼ + Σ wₖ·peₖ + short-run legs + res</div>
<p style="margin:10px 0 0"><b>Reading each block's anatomy.</b> The target table lists every term of y*: a <span class="pill level">level</span> term is a trend in logs, a <span class="pill gap">gap</span> term is a stationary deviation, and <span class="pill driver">driver</span> marks any other input. Each component of the target has its own expectation term: agents forecast a trend's growth, and a gap's changes or its level. The host table then gives each term of the dynamic equation its role: error correction, momentum, expectation, growth neutrality, or a short-run leg.</p>
<p style="margin:10px 0 0">y* is a composite target: a trend part (<code>_O</code>) plus stationary gap parts (<code>_HAT</code>). Each peₖ = hₖ′z₋₁ is the host's expectation of its target part, a fixed combination of the lagged states of the block's belief VAR. ec is the error-correction speed and the aⱼ are momentum lags.</p></div>
<div class="panel"><h3>Three expectation regimes</h3>
<div class="regime"><span class="k">R0</span><span>Backward: every expectation comes from the belief VAR. The model is simulated from the data-launched baseline. This is the forecast and scenario mode.</span></div>
<div class="regime" style="margin-top:8px"><span class="k">MCE</span><span>Fully model-consistent expectations, solved forward by perfect foresight (T = 200, terminal condition from 2T).</span></div>
<div class="regime" style="margin-top:8px"><span class="k">HY</span><span>Hybrid: financial markets forward, the rest backward.</span></div>
<p class="muted" style="margin:10px 0 0;font-size:13px">MCE and HY publish deviations from their own no-shock path only.</p></div>
</section>
<section id="prov" class="panel"><h3>Where the @@NP@@ coefficients come from</h3><ul class="cc">@@CC@@</ul>
<p class="muted" style="margin:10px 0 0;font-size:13px">Estimated: on Australian data and adopted when |t| ≥ 1.96. Ported: the archived reference model's value. Calibrated: set from a source and disclosed. Launch constant: recomputed from the data at every vintage. Minted: belief loadings written by Dynare's PAC machinery.</p></section>
@@IRF@@
@@CARDS@@
<p class="muted" style="font-size:12.5px">Generated by research/model_build/programmes/simulation_properties_2026-10-13/tools/make_model_glance.py from documentation/AUSPAC_MODEL_DESCRIPTION.md (model @@BLOB@@). The paper, documentation/rdp/main.pdf, carries the prose, the IRFs and the full parameter appendices.</p>
</main></div>
'''
# ---- STANDARD SHOCKS (glance_irfs.py): the papers' own IRFs beside AUSPAC's R0 arm, drawn in the page by the script below
IRFJ = os.path.join(REPO, 'research', 'comparators', 'comparator_overlays_2026-09-29', 'glance_irfs.json')
irf_nav = irf_sec = ''
if os.path.isfile(IRFJ):
    ij = open(IRFJ, encoding='utf-8').read()
    import json as _json; _d = _json.loads(ij)
    irf_nav = '<a href="#irfs">Standard shocks</a>'
    irf_sec = ('<section id="irfs" class="panel"><h3>Standard shocks against FR-BDF and ECB-BASE</h3>'
        '<p class="intro">Each shock family overlays the papers\' published impulse responses (solid lines, digitised from the PDF; one colour per paper) with '
        'AUSPAC\'s matched experiment for each paper in regime <b>R0</b>, where every expectation comes from the belief VAR (dashed, in that paper\'s colour; '
        'in the accent where two papers share one AUSPAC experiment). Each line is drawn '
        'at its own shock size, in the paper\'s units, with no rescaling. Where the paper holds the nominal exchange rate, AUSPAC holds it over '
        'the paper\'s window and releases it after. FR-BDF\'s value-added price panels are matched to AUSPAC\'s non-mining value-added price. '
        'The AUSPAC paths are from the comparator re-run on model <b>%s</b>; the equations below are from model <b>%s</b>.</p>'
        '<div class="tabs" role="tablist" aria-label="Shock family" id="irf-tabs"></div><div id="irf-body"></div>'
        '<p class="muted" style="margin:0;font-size:12.5px">Data: %s; pairing as in overlay_irfs.py (twin_arm_map.csv). '
        'Exported by research/comparators/comparator_overlays_2026-09-29/glance_irfs.py.</p></section>'
        '<script type="application/json" id="irf-data">%s</script>' % (_d['model'], blob, html.escape(_d['source']), ij.replace('</', '<\\/'))
        + IRF_JS)
out = PAGE
for k, v in dict(IRFNAV=irf_nav, IRF=irf_sec, NAV=''.join(nav), BLOB=blob, NEQ=dims[5], NV=dims[2], NX=dims[3], NP=dims[4], MAP=html.escape(MAP), CHG=chg, CC=ccrow, CARDS='\n'.join(cards)).items(): out = out.replace('@@%s@@' % k, v)
assert '@@' not in out, 'unfilled placeholder'
open(sys.argv[1], 'w', encoding='utf-8').write(out)
print('wrote %s: %d blocks, %d parameters parsed, model %s' % (sys.argv[1], len(blocks), len(P), blob))
