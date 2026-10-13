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
         'prices': ['AU_PQ_NM', 'AU_PQ_O', 'AU_PQ_HAT', 'AU_PQ_TARGET', 'AU_PI_AU', 'AU_E_L'],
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
        if ch in '+-' and depth == 0 and cur.strip() and not cur.rstrip().endswith(('*', '/', 'e', 'E')):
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
       'TYPED/SWITCH': ('switch', 'switch / 0 or 1'), 'UNCLASSIFIED': ('uncl', 'unclassified')}
def chip(c):
    k, lab = CLS.get(c, ('uncl', c.lower())); return '<span class="chip %s">%s</span>' % (k, html.escape(lab))

def fmt(v):
    try:
        x = float(v)
        return ('%.4g' % x) if (abs(x) >= 1e-3 or x == 0) else ('%.3e' % x)
    except ValueError: return v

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
<p class="prose">%s</p><div class="cols"><div class="eqs">%s</div><div class="pcol"><h3>Coefficients in these equations</h3>%s</div></div>
<p class="more">%s</p></section>''' % (bid, html.escape(b['name']), html.escape(TITLE.get(b['name'], b['name'])), b['neq'], len(sel), html.escape(b['prose']),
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

PAGE = '''<title>AUSPAC at a Glance</title>
<link rel="preconnect" href="https://fonts.googleapis.com"><link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Newsreader:opsz,wght@6..72,500;6..72,600&family=Public+Sans:wght@400;500;600&family=JetBrains+Mono:wght@400;500&display=swap">
<style>
/* Layout: a reference sheet -- sticky block index on the left, one section per model block, equations as set code beside their coefficients. */
:root{
  --bg:#f5f6f3; --panel:#ffffff; --ink:#1d2526; --muted:#5d6869; --rule:#d9dedb; --accent:#1f5f63; --accent-soft:#e3eeec; --code-bg:#eef1ee;
  --est:#2f6b3a; --est-bg:#e2efe2; --port:#3d5873; --port-bg:#e2e9f1; --cal:#8a5a14; --cal-bg:#f5ead6; --launch:#55606a; --launch-bg:#e8ebee;
  --mint:#6a4a86; --mint-bg:#ece4f3; --uncl:#7c3b3b; --uncl-bg:#f3e3e1; --switch:#6b6f6f; --switch-bg:#ececea;
  --f-display:"Newsreader", Georgia, "Times New Roman", serif; --f-body:"Public Sans", system-ui, -apple-system, "Segoe UI", sans-serif; --f-mono:"JetBrains Mono", ui-monospace, Menlo, Consolas, monospace;
}
@media (prefers-color-scheme: dark){:root:not([data-theme="light"]){
  --bg:#131819; --panel:#1a2122; --ink:#e3e8e6; --muted:#9aa5a4; --rule:#2c3637; --accent:#7fc3c2; --accent-soft:#1f3233; --code-bg:#1f2829;
  --est:#9fd3a6; --est-bg:#1f3324; --port:#a9c1dc; --port-bg:#1f2b38; --cal:#e6c084; --cal-bg:#352a17; --launch:#b9c2ca; --launch-bg:#262c31;
  --mint:#cdb3e6; --mint-bg:#2d2338; --uncl:#e7a9a4; --uncl-bg:#3a2321; --switch:#b8bbbb; --switch-bg:#272a2a; color-scheme:dark}}
:root[data-theme="dark"]{
  --bg:#131819; --panel:#1a2122; --ink:#e3e8e6; --muted:#9aa5a4; --rule:#2c3637; --accent:#7fc3c2; --accent-soft:#1f3233; --code-bg:#1f2829;
  --est:#9fd3a6; --est-bg:#1f3324; --port:#a9c1dc; --port-bg:#1f2b38; --cal:#e6c084; --cal-bg:#352a17; --launch:#b9c2ca; --launch-bg:#262c31;
  --mint:#cdb3e6; --mint-bg:#2d2338; --uncl:#e7a9a4; --uncl-bg:#3a2321; --switch:#b8bbbb; --switch-bg:#272a2a; color-scheme:dark}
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
.form{font-family:var(--f-mono);font-size:12.5px;background:var(--code-bg);border-radius:6px;padding:10px 12px;overflow-x:auto;white-space:pre}
a{color:var(--accent)}
:focus-visible{outline:2px solid var(--accent);outline-offset:2px}
</style>
<div class="wrap">
<nav class="index" aria-label="Blocks"><span class="lab">Overview</span><a href="#map">Block map</a><a href="#regimes">Regimes and the PAC form</a><a href="#changes">Recent changes</a><a href="#prov">Where coefficients come from</a><span class="lab">Blocks</span>@@NAV@@</nav>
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
<p style="margin:10px 0 0">y* is a composite target: a trend part (<code>_O</code>) plus stationary gap parts (<code>_HAT</code>). Each peₖ = hₖ′z₋₁ is the host's expectation of its target part, a fixed combination of the lagged states of the block's belief VAR. ec is the error-correction speed and the aⱼ are momentum lags.</p></div>
<div class="panel"><h3>Three expectation regimes</h3>
<div class="regime"><span class="k">R0</span><span>Backward: every expectation comes from the belief VAR. The model is simulated from the data-launched baseline. This is the forecast and scenario mode.</span></div>
<div class="regime" style="margin-top:8px"><span class="k">MCE</span><span>Fully model-consistent expectations, solved forward by perfect foresight (T = 200, terminal condition from 2T).</span></div>
<div class="regime" style="margin-top:8px"><span class="k">HY</span><span>Hybrid: financial markets forward, the rest backward.</span></div>
<p class="muted" style="margin:10px 0 0;font-size:13px">MCE and HY publish deviations from their own no-shock path only.</p></div>
</section>
<section id="changes" class="panel"><h3>Recent changes (since the 10 October record)</h3><div class="tablewrap"><table><thead><tr><th>row</th><th>date</th><th>block</th><th>what changed</th><th>record</th></tr></thead><tbody>@@CHG@@</tbody></table></div>
<p class="muted" style="margin:10px 0 0;font-size:13px">Older history is in the register (research/open project issues.md) and the declaration's Amendments 1–15.</p></section>
<section id="prov" class="panel"><h3>Where the @@NP@@ coefficients come from</h3><ul class="cc">@@CC@@</ul>
<p class="muted" style="margin:10px 0 0;font-size:13px">Estimated: on Australian data under rule R89 (|t| ≥ 1.96). Ported: the archived reference model's value. Calibrated: set from a source and disclosed. Launch constant: recomputed from the data at every vintage. Minted: belief loadings written by Dynare's PAC machinery.</p></section>
@@CARDS@@
<p class="muted" style="font-size:12.5px">Generated by research/model_build/programmes/simulation_properties_2026-10-13/tools/make_model_glance.py from documentation/AUSPAC_MODEL_DESCRIPTION.md (model @@BLOB@@). The paper, documentation/rdp/main.pdf, carries the prose, the IRFs and the full parameter appendices.</p>
</main></div>
'''
out = PAGE
for k, v in dict(NAV=''.join(nav), BLOB=blob, NEQ=dims[5], NV=dims[2], NX=dims[3], NP=dims[4], MAP=html.escape(MAP), CHG=chg, CC=ccrow, CARDS='\n'.join(cards)).items(): out = out.replace('@@%s@@' % k, v)
assert '@@' not in out, 'unfilled placeholder'
open(sys.argv[1], 'w', encoding='utf-8').write(out)
print('wrote %s: %d blocks, %d parameters parsed, model %s' % (sys.argv[1], len(blocks), len(P), blob))
