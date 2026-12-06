#!/usr/bin/env python3
"""make_contrib_figs.py -- the dynamic-contribution charts of the nine principal equations (FR-BDF's per-equation charts; programme RW
generator G7, register §1.-1244; the principal 2026-12-06: "Build all nine now").

Each equation is the model's own, read from the compiled joint's ORIGINAL-form JSON (auspac/model/consumption_joint/model/json/
modfile-original.json: the equation as written, with diff() and lags, before Dynare's auxiliary variables). Its right-hand side is split into
top-level additive terms; each term is evaluated on the model's HISTORY after the residual inversion (auspac/probes/contrib_history.csv, written
by auspac/probes/run_contrib_dump.m: auspac_baseline's init plus the inverted residuals) with the compiled parameters (contrib_params.csv).
The terms are grouped (error correction, PAC expectation, own lags, growth-neutrality correction, the equation's short-run regressors, trend,
residual) and summed by calendar year: a bar is the year's sum of quarterly contributions to the change in log y (Q4-on-Q4, percentage
points), and the black line is the actual Q4-on-Q4 log change.

EXACTNESS. On every history quarter the groups, residual included, sum to the actual change to 1e-10, or the generator stops. One correction is
made and recorded: auspac_baseline (ROW BL1b, register 1.-570) shifts each rebased target's level in init by a constant over the whole history
(the launch add-factor carried on the target state, auspac_baseline.m:1076-1093), while the inversion ran on the unshifted target. The
resulting gap is constant (asserted to 1e-9) and is put back into the error-correction term, which reads that target; the implied shift is
written to the manifest.

Writes documentation/rdp/figures/dd_contrib_<key>.pdf, figures/contrib_tables/<key>.csv (the table view: every bar's numbers) and
figures/contrib_manifest.txt.
  --check  PASS iff the dump is the compiled joint's, every identity closes, and the manifest matches what the inputs give.
"""
import csv, hashlib, json, os, re, subprocess, sys
import numpy as np

REPO = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..'))
HIST = os.path.join(REPO, 'auspac', 'probes', 'contrib_history.csv')
PARS = os.path.join(REPO, 'auspac', 'probes', 'contrib_params.csv')
EQJ = os.path.join(REPO, 'auspac', 'model', 'consumption_joint', 'model', 'json', 'modfile-original.json')
FIG = os.path.join(REPO, 'documentation', 'rdp', 'figures')
TAB = os.path.join(FIG, 'contrib_tables')
MAN = os.path.join(FIG, 'contrib_manifest.txt')
JOINT = 'auspac/model/consumption_joint.mod'
ZERO = 1e-9                  # pp: a group whose every annual bar is below this is zero on history (a zero coefficient); not drawn, listed
Y0, Y1 = 1998, 2025          # complete calendar years of the history (it starts 1997Q2; the longest lag is two quarters)

# group -> fixed categorical slot (the dataviz reference palette, validated light: all checks pass, contrast WARN relieved by the legend and
# the CSV table view). Colour follows the group in every chart.
SLOT = {'Error correction': '#257de0', 'PAC expectation': '#f47230', 'Own lags': '#00b894', 'Growth-neutrality correction': '#f2a600',
        'S1': '#ee7fac', 'S2': '#008a17', 'Other short-run terms': '#6a4ce2', 'Trend growth': '#ec4647', 'Residual': '#9c9c9c'}
ORDER = ['Error correction', 'PAC expectation', 'Own lags', 'Growth-neutrality correction', 'S1', 'S2', 'Other short-run terms', 'Trend growth',
         'Residual']

# key, equation name, chart title, {named short-run group: [term substrings]} (S1/S2 are the two named regressor groups of that equation)
EQS = [
    ('pq', 'AU_PQ_NM', 'Non-mining value-added price', {'S1': ('Unit labour costs', ['au_pq_ulc_sr']), 'S2': ('Demand gap', ['au_pq_ygap_sr'])}),
    ('l', 'AU_L_MKT', 'Market hours', {'S1': ('Demand gap', ['au_l_ygap_sr', 'au_l_dy'])}),
    ('c', 'AU_HH_COR', 'Household consumption', {'S1': ('Output gap', ['b3_c']), 'S2': ('Real wage income', ['alpha_c_wb'])}),
    ('ib', 'AU_IB_NM', 'Non-mining business investment', {'S1': ('Accelerator', ['au_binv_kacc']), 'S2': ('Financial conditions', ['au_binv_df'])}),
    ('ibm', 'AU_IB_M', 'Mining investment', {'S1': ('Commodity prices', ['au_ib_m_pcom_sr']), 'S2': ('Capital-stock gap', ['au_ib_m_kgap'])}),
    ('ih', 'AU_IH', 'Dwelling investment', {'S1': ('Activity', ['au_ih_ygap_sr', 'au_ih_dy']), 'S2': ('Population', ['au_ih_pop'])}),
    ('w', 'AU_W', 'Wages (compensation per employee)', {'S1': ('Unemployment gap', ['au_w_kappa']),
                                                        'S2': ('Prices and inflation anchor', ['au_w_anchor', 'au_w_index'])}),
    ('x', 'AU_X_NR', 'Non-resource exports', {'S1': ('World demand and exchange rate', ['au_x_us', 'au_x_fx']), 'S2': ('Target growth', ['au_x_do'])}),
    ('m', 'AU_M', 'Imports', {'S1': ('Import-weighted demand', ['AU_IAD_L', 'AU_G_IAD'])}),
]


def sha256(p):
    return hashlib.sha256(open(p, 'rb').read()).hexdigest()


def load():
    P = {r['name']: float(r['value']) for r in csv.DictReader(open(PARS, encoding='utf-8'))}
    with open(HIST, encoding='utf-8') as f:
        head = f.readline()
        rd = csv.reader(f); hdr = next(rd); rows = list(rd)
    H = {h: np.array([float(r[i]) for r in rows]) for i, h in enumerate(hdr) if i}
    dates = [r[0] for r in rows]
    sha = head.split('mod_sha1 ')[1].split(',')[0].strip()
    E = {e.get('tags', {}).get('name'): e for e in json.load(open(EQJ, encoding='utf-8'))['model']}
    return P, H, dates, sha, E


def lag(a, k):
    b = np.full_like(a, np.nan)
    if k > 0: b[k:] = a[:-k]
    elif k < 0: b[:k] = a[-k:]
    else: b = a.copy()
    return b


def evaluator(P, H):
    fun = {'log': 'np.log', 'exp': 'np.exp', 'diff': 'D'}

    def rep(m):
        name, l = m.group(1), m.group(2)
        if name in fun: return fun[name]
        if name in P: return repr(P[name])
        if name in H: return 'lag(H[%r],%d)' % (name, -int(l) if l else 0)
        raise KeyError('make_contrib_figs: %s is neither a parameter nor a dumped series' % name)

    def ev(expr):
        code = re.sub(r'\b([A-Za-z_][A-Za-z0-9_]*)\b(?:\((-?\d+)\))?', rep, expr)
        return eval(code, {'np': np, 'lag': lag, 'D': lambda a: a - lag(a, 1), 'H': H})
    return ev


def split(rhs):
    out, d, cur = [], 0, ''
    for c in rhs:
        if c == '(': d += 1
        elif c == ')': d -= 1
        if d == 0 and c in '+-' and cur and not (len(cur) > 1 and cur[-1] in 'eE' and cur[-2].isdigit()):
            out.append(cur); cur = c; continue
        cur += c
    out.append(cur)
    return [t for t in out if t.strip()]


def group_of(t, named, lhsvar):
    if 'res_' in t: return 'Residual'
    if 'ecm' in t: return 'Error correction'
    if 'growth_neutrality' in t: return 'Growth-neutrality correction'
    if re.search(r'\bpe_|pac_expectation', t): return 'PAC expectation'
    for g, (_, keys) in named.items():
        if any(k in t for k in keys): return g
    if '_pac_L' in t: return 'Own lags'
    if not re.search(r'\b(AU|X_AU)_', t): return 'Trend growth'
    return 'Other short-run terms'


def decompose(key, name, named, P, H, dates, E):
    ev = evaluator(P, H)
    e = E[name]
    lhsvar = re.search(r'log\((AU_[A-Z0-9_]+)\)', e['lhs']).group(1)
    lhs = ev(e['lhs'])
    G = {}
    terms = split(e['rhs'])
    for t in terms:
        g = group_of(t, named, lhsvar)
        v = ev(t)
        v = np.full(len(dates), float(v)) if np.ndim(v) == 0 else v   # a constant term (trend growth) is a scalar
        G[g] = G.get(g, 0) + v
    gap = lhs - sum(G.values())
    ok = np.isfinite(gap)
    shift = 0.0
    if np.nanmax(np.abs(gap[ok])) > 1e-10:   # ROW BL1b's constant target shift in init (module docstring)
        assert np.nanstd(gap[ok]) < 1e-9, '%s: the identity gap is not constant (sd %.2e): not the BL1b shift' % (name, np.nanstd(gap[ok]))
        assert 'Error correction' in G, '%s: a constant identity gap and no error-correction term to carry it' % name
        ecm = [P[p] for p in re.findall(r'\b(au_ecm_pac_[a-z0-9_]+)\b', e['rhs'])]
        assert len(ecm) == 1 and ecm[0] != 0, '%s: the error-correction speed did not parse' % name
        c = float(np.nanmean(gap[ok])); shift = -c / ecm[0]
        G['Error correction'] = G['Error correction'] + c
        gap = lhs - sum(G.values())
    err = float(np.nanmax(np.abs(gap[ok])))
    assert err < 1e-10, '%s: the contributions do not sum to the actual change (max %.2e)' % (name, err)
    yrs = list(range(Y0, Y1 + 1))
    idx = {y: [i for i, d in enumerate(dates) if int(d[:4]) == y] for y in yrs}
    assert all(len(v) == 4 for v in idx.values()), '%s: a year in %d..%d is not complete in the dump' % (name, Y0, Y1)
    ann = {g: [100 * float(np.sum(v[idx[y]])) for y in yrs] for g, v in G.items()}
    act = [100 * float(np.sum(lhs[idx[y]])) for y in yrs]
    assert all(np.isfinite(a) for a in act) and all(np.isfinite(x) for v in ann.values() for x in v), '%s: a NaN in %d..%d' % (name, Y0, Y1)
    return yrs, ann, act, shift, err, len(terms)


def label(g, named):
    return named[g][0] if g in named else g


def manifest(sha, res):
    s = ('# GENERATED by documentation/rdp/tools/make_contrib_figs.py -- DO NOT EDIT BY HAND.\nmod_sha1 %s\nhistory_sha256 %s\nparams_sha256 %s\n'
         'equations_sha256 %s\nyears %d-%d\n' % (sha[:12], sha256(HIST), sha256(PARS), sha256(EQJ), Y0, Y1))
    for key, name, terms, shift, err, ann, act in res:
        named = {k: nm for k, _, _, nm in EQS}[key]
        zero = [label(g, named) for g in ORDER if g in ann and max(abs(x) for x in ann[g]) < ZERO]
        s += '%s %s terms %d | BL1b target shift %+.6e | identity max %.1e | sum of %d-%d bars %+.4f vs actual %+.4f | zero on history (not drawn): %s\n' % (
            key, name, terms, shift, err, Y0, Y1, sum(sum(v) for v in ann.values()), sum(act), ', '.join(zero) or 'none')
    return s


def run(write):
    P, H, dates, sha, E = load()
    res, out = [], []
    for key, name, title, named in EQS:
        yrs, ann, act, shift, err, nt = decompose(key, name, named, P, H, dates, E)
        res.append((key, name, nt, shift, err, ann, act)); out.append((key, title, named, yrs, ann, act))
    man = manifest(sha, res)
    if not write:
        return sha, man
    import matplotlib
    matplotlib.use('Agg')
    import matplotlib.pyplot as plt
    matplotlib.rcParams.update({'font.size': 8, 'pdf.fonttype': 42, 'axes.spines.top': False, 'axes.spines.right': False})
    os.makedirs(TAB, exist_ok=True)
    for key, title, named, yrs, ann, act in out:
        gs = [g for g in ORDER if g in ann]                                   # the table keeps every group
        gd = [g for g in gs if max(abs(x) for x in ann[g]) >= ZERO]           # the chart draws the non-zero ones (zeros: manifest)
        with open(os.path.join(TAB, key + '.csv'), 'w', newline='', encoding='utf-8') as f:
            w = csv.writer(f); w.writerow(['year'] + [label(g, named) for g in gs] + ['actual'])
            for i, y in enumerate(yrs): w.writerow([y] + ['%.4f' % ann[g][i] for g in gs] + ['%.4f' % act[i]])
        fig, ax = plt.subplots(figsize=(6.3, 3.3))
        pos = np.zeros(len(yrs)); neg = np.zeros(len(yrs))
        for g in gd:
            v = np.array(ann[g]); b = np.where(v >= 0, pos, neg)
            ax.bar(yrs, v, 0.78, bottom=b, color=SLOT[g], edgecolor='white', linewidth=0.6, label=label(g, named), zorder=2)
            pos += np.where(v >= 0, v, 0); neg += np.where(v < 0, v, 0)
        ax.plot(yrs, act, '-', color='#1a1a1a', lw=1.4, zorder=3)
        ax.plot(yrs, act, 'o', color='#1a1a1a', ms=3.2, mec='white', mew=0.6, zorder=4, label='Actual change')
        ax.axhline(0, color='#6b6b6b', lw=0.6, zorder=1)
        ax.grid(axis='y', color='#e3e3e3', lw=0.5, zorder=0)
        ax.set_ylabel('percentage points (log, Q4 on Q4)')
        ax.set_xlim(Y0 - 0.7, Y1 + 0.7)
        ax.tick_params(colors='#444444', length=2)
        ax.legend(loc='upper center', bbox_to_anchor=(0.5, -0.1), ncol=4, frameon=False, fontsize=6.8, handlelength=1.2, columnspacing=1.0)
        fig.tight_layout()
        fig.savefig(os.path.join(FIG, 'dd_contrib_%s.pdf' % key))
        plt.close(fig)
    with open(MAN, 'w', encoding='utf-8') as f:
        f.write(man)
    return sha, man


def check():
    bad = []
    try:
        sha, man = run(False)
    except (AssertionError, KeyError, FileNotFoundError) as ex:
        print('CHECK CONTRIB-FIGS: FAIL -- %s' % ex); return 1
    live = subprocess.run(['git', '-C', REPO, 'hash-object', JOINT], capture_output=True, text=True).stdout.strip()
    if not live.startswith(sha[:12]):
        bad.append('the history dump is model %s, the compiled joint is %s: re-run auspac/probes/run_contrib_dump.m' % (sha[:12], live[:12]))
    if not os.path.exists(MAN) or open(MAN, encoding='utf-8').read() != man:
        bad.append('figures/contrib_manifest.txt does not match the inputs: regenerate the charts')
    for key, *_ in EQS:
        if not os.path.exists(os.path.join(FIG, 'dd_contrib_%s.pdf' % key)): bad.append('figures/dd_contrib_%s.pdf is missing' % key)
    if bad:
        print('CHECK CONTRIB-FIGS: FAIL (%d finding(s)) -- %s' % (len(bad), '; '.join(bad))); return 1
    print('CHECK CONTRIB-FIGS: PASS -- 9 dynamic-contribution charts drawn from the inverted history of model %s; every identity closes to 1e-10' % sha[:12])
    return 0


if __name__ == '__main__':
    if '--check' in sys.argv:
        sys.exit(check())
    sha, man = run(True)
    print(man)
