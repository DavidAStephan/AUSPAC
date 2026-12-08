#!/usr/bin/env python3
"""make_equation_estimate_tables.py -- the estimates tables of sections 5 and 6 (FR-BDF's per-equation tables, ECB-BASE's two panels:
Target / Dynamic equation; programme RW generator G5, register §1.-1244).

For each principal equation: the parameters ACTIVE in its target equations and in its short-run equation, each with its value, standard error
where an estimate records one, and its provenance class. Sources (compiled or generated, never typed):
  auspac/model/consumption_joint.mod   the equations, by their [name='...'] tag. Terms switched off (a 0/1 switch evaluating to 0) or carrying a
                                       coefficient whose compiled value is exactly zero are pruned (2026-12-08, the principal: zero-coefficient
                                       terms leave the paper's equations), so a parameter is listed only if it acts on the record.
  auspac/aux/auspac_model_object.json  values (freshness asserted against the joint's sha1)
  research/.../evidence/db2/provenance.tsv   class and the block-report tag (DB2.1's table, Check V/PV-TAB)
  auspac/blocks/*_block_report.txt     s.e. (or |value / t|, or a 95% LR set) of each ESTIMATED coefficient, and the estimation notes
  research/.../open_economy_beliefs_2026-12-03/evidence/BV3_P2_bv2_*.txt   the PAC speeds' profile sets, host sample, T, residual sd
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
# Reader-facing wording (programme RW readability pass, 2026-12-07): the paper's tables print a symbol and a description for each coefficient,
# from documentation/rdp/tools/glossary/params_*.tsv (name<TAB>symbol<TAB>description, written with the section text), not the code name;
# Appendix D lists every parameter by its code name. A parameter with no glossary row falls back to its code name.
STATUS = {'ESTIMATED-AU': 'Estimated', 'CALIBRATED': 'Calibrated', 'PORTED': 'Carried over', 'PORTED-BY-VALUE (unverified)': 'Carried over',
          'RESTRICTION': 'Imposed', 'DERIVED-FROM-ESTIMATE': 'Derived', 'LAUNCH/NORMALISATION': 'Normalisation',
          'MINTED': 'Computed', 'UNCLASSIFIED': 'See text'}
GLOSS = os.path.join(REPO, 'documentation', 'rdp', 'tools', 'glossary')


def glossary():
    G = {}
    for fn in sorted(os.listdir(GLOSS)):
        if not (fn.startswith('params_') and fn.endswith('.tsv')):
            continue
        for line in open(os.path.join(GLOSS, fn), encoding='utf-8'):
            if line.startswith('#') or not line.strip():
                continue
            c = line.rstrip('\n').split('\t')
            assert len(c) >= 3, 'make_equation_estimate_tables: %s: expected name<TAB>symbol<TAB>description, got %r' % (fn, line)
            G[c[0].strip()] = (c[1].strip(), c[2].strip())
    return G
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
        # (2026-12-08) the exponent guard is for a numeric literal such as 1e-05 only: an identifier ending in e (au_c_tw_i_live) is a term
        # boundary, which the bare [eE]$ test merged into the next term -- harmless while only switches pruned, wrong once zero coefficients do.
        if depth == 0 and ch in seps and cur.strip() and not re.search(r'(?:^|[^\w.])[0-9]*\.?[0-9]+[eE]$', cur) and cur.strip()[-1] not in '*/^(':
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


def inert(expr, SW):
    """True if every top-level term of expr is zero on the record (see term_inert)."""
    terms = split_top(expr, '+-')
    return bool(terms) and all(term_inert(t, SW) for t in terms)


def term_inert(term, SW):
    """True if a factor of the term is zero on the record: a switch or zero-valued coefficient (factor_value == 0), or a parenthesised sum
    every term of which is itself inert (e.g. AU_X_NR's (au_x_us*...+au_x_fx*...)/(1-au_w_x_res), both coefficients zero)."""
    for f in split_top(term.lstrip('-'), '*/'):
        if factor_value(f, SW) == 0:
            return True
        m = re.fullmatch(r'\((.*)\)', f.strip().lstrip('-'), re.S)
        if m and inert(m.group(1), SW):
            return True
    return False


def prune_values(P, PV):
    """the values that prune a term: every 0/1 switch, and (2026-12-08) every parameter whose compiled value is exactly zero."""
    SW = {n: P[n] for n, d in PV.items() if d['class'] == 'TYPED/SWITCH' and n in P}
    SW.update({n: 0.0 for n, v in P.items() if v == 0})
    return SW


def active_names(expr, SW):
    names = set()
    for term in split_top(expr, '+-'):
        facs = split_top(term.lstrip('-'), '*/')
        if term_inert(term, SW):
            continue   # switched off, or zero, on the record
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
        return ('%.4f' % v).replace('-', '$-$')
    m, e = ('%.2e' % v).split('e')
    return r'$%s\times10^{%d}$' % (m, int(e))


# ---- standard errors, fit statistics and samples: READ from the estimators' own reports, never typed (referee pass, 2026-12-08) ----------------
BLOCKS = os.path.join(REPO, 'auspac', 'blocks')
# The six PAC equations' likelihood profiles and residual statistics (batch BV3, programme OB; cited by W03 and W05 for the confidence sets).
BV3 = os.path.join(REPO, 'research', 'model_build', 'programmes', 'open_economy_beliefs_2026-12-03', 'evidence', 'BV3_P2_bv2_%s.txt')
BV3_NAME = {'pq': 'price', 'l': 'hours', 'consumption': 'consumption', 'binv': 'binv', 'mining': 'mining', 'ih': 'dwelling'}
MONTH = {'1': 'March', '2': 'June', '3': 'September', '4': 'December'}
# rho_yh_aux: the original estimator artefact is not on disk (provenance_pin.txt, ROW CT R404); the 2026-12-08 re-estimate of the same
# autoregression on the current data is (review finding 10). The row read is the specification closest to the original: no constant,
# every observation whose current or lagged quarter falls in 2020-21 dropped; its Newey-West s.e. is printed, and the note says it is a re-estimate.
RHO_YH = os.path.join(REPO, 'research', 'paper_rdp', 'rdp_rewrite_frbdf_2026-12-05', 'evidence', 'open_items', 'pyest', 'rho_yh_output.txt')


def rho_yh_reestimate():
    """(n, rho, Newey-West s.e.) of the re-estimate's headline row."""
    t = open(RHO_YH, encoding='utf-8').read()
    m = re.search(r'^drop t or t-1 in 2020-21\s+const=0 n=(\d+) rho=([0-9.]+) se=[0-9.]+ t=[0-9.]+\s+NWse\(L=\d+\)=([0-9.]+)', t, re.M)
    assert m, 'make_equation_estimate_tables: no headline row in %s' % RHO_YH
    return int(m.group(1)), float(m.group(2)), float(m.group(3))


def qdate(s):
    m = re.fullmatch(r'(\d{4})Q([1-4])', s)
    assert m, 'make_equation_estimate_tables: not a quarter %r' % s
    return '%s quarter %s' % (MONTH[m.group(2)], m.group(1))


def report_lines():
    R = {}
    for fn in sorted(os.listdir(BLOCKS)):
        if fn.endswith('_block_report.txt'):
            R[fn] = open(os.path.join(BLOCKS, fn), encoding='utf-8').read().split('\n')
    return R


def bv3(key):
    """(sample start, end, T, residual sd, {variant: (opt, lo, hi, LR at the model's value)}) of a PAC equation's profile file, or None."""
    if key not in BV3_NAME:
        return None
    t = open(BV3 % BV3_NAME[key], encoding='utf-8').read()
    m = re.search(r'host sample (\d{4}Q\d)\.\.(\d{4}Q\d) \(T (\d+);.*?record residual sd ([0-9.]+)', t)
    assert m, 'make_equation_estimate_tables: no host-sample line in %s' % (BV3 % BV3_NAME[key])
    prof = {}
    for g in re.finditer(r'^BV3K \| \w+ \| DUMMIES \| ([\w+]+) \| opt ([0-9.]+) \| set ([0-9.]+) ([0-9.]+) \| LR0 [0-9.]+ \| LRc ([0-9.]+)', t, re.M):
        prof[g.group(1)] = (float(g.group(2)), g.group(3), g.group(4), float(g.group(5)))
    return m.group(1), m.group(2), int(m.group(3)), float(m.group(4)), prof


def report_stat(p, value, tags, R, key):
    """What the estimator printed for an estimated coefficient: ('se', s.e.) | ('t', s.e. = |value/t|) | ('set', 'lo, hi') | None.
    Order: the PAC speed's likelihood profile (BV3, the variant fitted with the 2020-21 dummies whose LR at the model's value is smallest);
    a 95% LR set on the coefficient's own report line; an s.e. on that line; a t on that line; the report's 'last NLS t' line; a number equal to
    the value (4 dp) followed by '(s.e.' or '(t' in the same report."""
    if p.startswith('au_ecm_pac_') and bv3(key):
        prof = bv3(key)[4]
        if prof:
            v = min(prof.values(), key=lambda x: x[3])
            return ('set', '%s, %s' % (v[1], v[2]))
    if p == 'rho_yh_aux':
        return ('se', rho_yh_reestimate()[2])
    files = []
    lines = []
    for f, n in re.findall(r'(\w+_block_report\.txt):(\d+)', tags):
        if f in R and f not in files:
            files.append(f)
        if f in R and int(n) <= len(R[f]):
            lines.append(R[f][int(n) - 1])
    for f in R:
        lines += [l for l in R[f] if re.match(r'^\s+%s\s+=\s*[-+]?[0-9]' % re.escape(p), l)]
    for l in lines:
        m = re.search(r'95% LR set ([0-9.]+)\.\.([0-9.]+)', l)
        if m:
            return ('set', '%s, %s' % (m.group(1), m.group(2)))
        m = re.search(r's\.e\.\s*([0-9.]+(?:e-?\d+)?)', l)
        if m:
            return ('se', float(m.group(1)))
        m = re.search(r'(?:^|[\s(;,])(?:NW\s+)?t\s+(-?[0-9]+\.[0-9]+)', l)
        if m and float(m.group(1)) != 0 and value:
            return ('t', abs(value / float(m.group(1))))
    for f in R:
        for l in R[f]:
            m = re.match(r'^\s+last NLS t:\s+%s\s+([-+]?[0-9.]+)' % re.escape(p), l)
            if m and float(m.group(1)) != 0 and value:
                return ('t', abs(value / float(m.group(1))))
    v4 = '%.4f' % value
    pat = r'(?<![\d.])%s%s\s*\((?:s\.e\.\s*([0-9.]+)|t\s*(-?[0-9.]+))' % ('' if value < 0 else r'\+?', re.escape(v4))
    for f in files:
        for l in R[f]:
            m = re.search(pat, l)
            if m:
                return ('se', float(m.group(1))) if m.group(1) else ('t', abs(value / float(m.group(2))))
    return None


def se_cell(st):
    if st is None:
        return ''
    if st[0] == 'set':
        return '[%s]' % st[1]
    return fmt(st[1])


# Basis labels the provenance class states too coarsely (referee pass, 2026-12-08: findings on Tables 9, 13, 15, 16 and the supply table).
# name: (the provenance class it must still carry, the label, the source of the finer basis). The class is asserted, so a re-classification
# upstream fails here instead of printing a stale label.
OVERRIDE = {
    'au_pq_hat_y': ('CALIBRATED', 'Carried over', 'prices_block_report.txt:161 PORTED from the earlier version'),
    'au_pq_pitar': ('LAUNCH/NORMALISATION', 'Derived', 'prices_block_report.txt:88 DERIVED from L1, GN and the weights'),
    'au_pq_rer': ('LAUNCH/NORMALISATION', 'Carried over (rescaled)', "prices_block_report.txt:91 the earlier version's loading x speed ratio"),
    'au_w_kappa': ('LAUNCH/NORMALISATION', 'Derived', "wages_block_report.txt:158 DERIVED from the earlier version's slope"),
    'au_w_anchor': ('LAUNCH/NORMALISATION', 'Imposed', 'wages_block_report.txt:14 dynamic homogeneity'),
    'au_w_prod_sr': ('LAUNCH/NORMALISATION', 'Imposed', 'wages_block_report.txt:16 1 - L1, labour-augmenting trend'),
    'au_gamma_m_e_w': ('LAUNCH/NORMALISATION', 'Derived (earlier version)', "imports_block_report.txt:96 w_m_e x the earlier version's elasticity"),
    'au_gamma_m_ne_w': ('LAUNCH/NORMALISATION', 'Derived (earlier version)', "imports_block_report.txt:95 w_m_ne x the earlier version's elasticity"),
    'chi_m_cyc_w': ('PORTED', 'Derived (earlier version)', "imports_block_report.txt:98 the earlier version's chi_m_cyc / w_qn_nm"),
    'au_binv_df': ('CALIBRATED', 'Calibrated (full-sample estimate)', 'business_inv_block_report.txt:21 the full-sample estimate'),
    'au_gn_rho': ('ESTIMATED-AU', 'Estimated (grid)', 'provenance.tsv: ESTIMATED (grid; least squares on the heads history)'),
    # review finding 10 (2026-12-08): the label agrees with W05b ('calibrated at about the Australian point estimate, which is not significant')
    'au_ih_k': ('CALIBRATED', 'Calibrated (about the point estimate)',
                "consumption_joint.mod:2434 comment ('the data's point value about 1.5, not identified'); DISCLOSURES.txt line 86, item 80(b) (t -0.83)"),
}


def basis(p, d):
    if p in OVERRIDE:
        cls, lab, _ = OVERRIDE[p]
        assert d['class'] == cls, 'make_equation_estimate_tables: %s is now %s, not %s -- review its label' % (p, d['class'], cls)
        return lab
    return STATUS.get(d['class'], d['class'].lower())


# Rows a table drops: reporting constants and de-drifting rates that a reader does not need to read the equation (finding on Table 15);
# review finding 10 (2026-12-08): the 1/100 unit conversion of the price target (displayed as 1/100 in the equation), the hours target's unit
# weight on the demand gap (no symbol in the display; the text says hours move one for one with the gap), and the wage slack scale, which the
# table shows as the slope it implies (extras()).
EXCLUDE = {'wages': {'au_wage_tar_const', 'au_g_km', 'au_pi_ss', 'au_w_kappa'}, 'pq': {'au_pq_hat_tw'}, 'l': {'au_n_mkt_w'}}
# Value-added weights are the industry shares of Table tab:rw_partition (tables/gen_supply_partition.tex, make_supply_tables.py), listed there once
# (review finding 10): a table names them in a note. Each maps to the parameter that table prints, and the values are asserted equal.
VA_WEIGHTS = {'au_w_qn_nm': 'au_w_qn_nm', 'bc_w_qn_m': 'au_w_qn_m', 'bc_w_qn_nm': 'au_w_qn_nm', 'bc_w_qn_ag': 'au_w_qn_ag',
              'bc_w_qn_nmk': 'au_w_qn_nmk', 'bc_w_qn_dw': 'bc_w_qn_dw'}
# Normalisation constants (basis 'Normalisation': class LAUNCH/NORMALISATION with no finer label in OVERRIDE) are named in a note, not listed
# (review finding 10); Appendix D (app:parameters) gives their values.
# The growth-neutrality correction, in each PAC equation's own symbol (W05a/W05b).
GN_SYM = {'pq': r'\phi^{gn}_{p}', 'l': r'\phi^{gn}_{n}', 'consumption': r'\phi^{gn}_{c}', 'binv': r'\phi^{gn}_{ib}', 'mining': r'\phi^{gn}_{\secm}',
          'ih': r'\gamma^{h}'}


def literal(E, eq, rx):
    m = re.search(rx, E[eq])
    assert m, 'make_equation_estimate_tables: %s no longer matches %r' % (eq, rx)
    return float(m.group(1))


def extras(key, E, P, PV):
    """(panel, symbol, description, value, s.e. cell, basis) rows for coefficients that are literals of the compiled model, not parameters."""
    X = []
    if key == 'consumption':
        X.append(('Target', r'\omega_{yh}', r'present-value weight on the income ratio, $\rho_{yh}(1-\rho_{P})/(1-\rho_{P}\rho_{yh})$',
                  literal(E, 'AU_PV_YH', r'AU_YH_RATIO\(-1\)\*([0-9.]+)'), '', 'Derived'))
        assert PV['au_yp_rho']['class'] == 'CALIBRATED'
        X.append(('Target', r'\rho_{P}', 'persistence of the permanent component of the income ratio', P['au_yp_rho'], '', 'Calibrated'))
    if key == 'wages':
        # Review finding 11 (2026-12-08): the paper writes the slack term as -kappa_w*u_{t-1}/100 with kappa_w the slope; the model code writes
        # -au_w_kappa*AU_PV_U/100 with AU_PV_U = (1-0.98)*AU_U_GAP(-1)/100, so the slope is au_w_kappa*(1-0.98)/100 exactly. The scale and the
        # factor are not listed (D06a, 'The slope on the unemployment gap', gives the derivation).
        bw = literal(E, 'AU_PV_U', r'\(1-([0-9.]+)\)\*AU_U_GAP\(-1\)')
        assert re.search(r'-au_w_kappa\*AU_PV_U/100', E['AU_W']), 'make_equation_estimate_tables: AU_W no longer carries -au_w_kappa*AU_PV_U/100'
        X.append(('Dynamic equation', r'\kappa_w', 'slope on last quarter\'s unemployment gap: wage growth, per cent a quarter, per percentage point',
                  P['au_w_kappa'] * (1 - bw) / 100, '', 'Derived'))
    return X


def notes(key, R, P):
    """The table's estimation note: estimator, sample, observations and the fit statistics the reports print. Every number is read."""
    S = []
    b = bv3(key)
    if b:
        S.append('The short-run equation\'s sample runs from the %s to the %s (%d quarters); at the coefficients shown, the standard deviation '
                 'of its residual over that sample is %.4f (a quarterly log change, 0.01 being one per cent).'
                 % (qdate(b[0]), qdate(b[1]), b[2], b[3]))

    def grab(fn, rx, what):
        for l in R[fn]:
            m = re.search(rx, l)
            if m:
                return m
        raise AssertionError('make_equation_estimate_tables: %s: no %s line' % (fn, what))
    if key == 'pq':
        S.append(r'$b_1$ is estimated by non-linear least squares with the error-correction speed held at its calibrated value and a dummy for '
                 r'each quarter of 2020 and 2021.')
    if key == 'binv' or key == 'ih':
        S.append('The adjustment speed%s by a likelihood profile that recomputes the expectation weights and the growth-neutrality correction '
                 'at each candidate speed, with %sa dummy for each quarter of 2020 and 2021.'
                 % (' is estimated' if key == 'binv' else ' and the lag coefficient are estimated', 'a linear trend in the target and ' if key == 'ih' else ''))
    if key == 'mining':
        S.append(r'$b^{\secm}_1$, $b^{\secm}_3$ and $b^{\secm}_4$ are estimated jointly by non-linear least squares with the adjustment speed '
                 r'held at %s. Only the product $\theta_{cf}(1-s_{rent}) = %.4f$ enters the model; the two factors are not separately identified.'
                 % (('%.2f' % P['au_ecm_pac_mining']), P['au_ibm_cf_load'] * (1 - P['au_s_rent_m'])))
    if key == 'consumption':
        n, rho, se = rho_yh_reestimate()
        S.append(r'$\rho_{yh}$ is the first-order autoregressive coefficient of the household income ratio. Its standard error is the Newey--West '
                 r'standard error of a re-estimate of that autoregression on the current data, from 1997 to 2026 without 2020 and 2021 (%d observations), '
                 r'which gives %.3f; the value used was estimated on earlier data.' % (n, rho))
    if key == 'l':
        S.append('No coefficient of this equation is estimated.')
    if key == 'wages':
        m = grab('wages_block_report.txt', r'(\d{4}Q\d) on without (\d{4})Q\d-(\d{4})Q\d, T (\d+)', 'sample')
        k = grab('wages_block_report.txt', r'au_w_kappa estimate [0-9.]+ \(s\.e\. [0-9.]+, t ([0-9.]+);.*?= ([0-9.]+) %/q of wage growth per pp', 'slope')
        S.append('No coefficient of this equation is estimated. Least squares on the equation with the other coefficients held, on data from the '
                 '%s onwards, excluding %s and %s (%s observations), gives a slope of %.2f per cent a quarter per percentage point of the unemployment gap '
                 '($t = %s$); we use the value derived from the earlier version of the model.'
                 % (qdate(m.group(1)), m.group(2), m.group(3), m.group(4), float(k.group(2)), k.group(1)))
    if key == 'exports':
        t = grab('exports_block_report.txt', r'one dummy per quarter (\d{4})Q\d-(\d{4})Q\d, Newey-West\((\d+)\)', 'target estimator')
        n = grab('exports_block_report.txt', r'au_xnr_gamma .*?(\d+) obs', 'target observations')
        r = grab('exports_block_report.txt', r'ex (\d{4})Q\d-(\d{4})Q\d\s*: ec .*?(\d+) obs, R2 ([0-9.]+)', 'short-run fit')
        x = grab('exports_block_report.txt', r'resource host ESTIMATED: .*?(\d+) obs', 'resource observations')
        S.append('The non-resource target is estimated by least squares with a dummy for each quarter of %s and %s (%s observations); its '
                 'standard errors are Newey--West with %s lags. The non-resource short-run equation is estimated by least squares excluding %s and %s '
                 '(%s observations, $R^2 = %s$). The farm and resource equations are estimated by least squares without a constant '
                 '(%s observations).' % (t.group(1), t.group(2), n.group(1), t.group(3), r.group(1), r.group(2), r.group(3), r.group(4), x.group(1)))
    if key == 'imports':
        o = grab('imports_block_report.txt', r'au_ecm_pac_m .*?T (\d+) \((\d{4}Q\d)\.\.(\d{4}Q\d); joint OLS', 'speed sample')
        S.append('The error-correction speed is estimated by least squares in the equation\'s form, with the lag coefficient held, on data from '
                 'the %s to the %s (%s observations). The step $\\delta_m$ is estimated by least squares on the level of imports; its standard error '
                 'is the classical one.' % (qdate(o.group(2)), qdate(o.group(3)), o.group(1)))
    return ' '.join(S)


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
    SW = prune_values(P, PV)
    for w, shown in VA_WEIGHTS.items():
        assert P[w] == P[shown], 'make_equation_estimate_tables: %s = %r is not the share %s = %r of tab:rw_partition' % (w, P[w], shown, P[shown])
    E = equations()
    G = glossary()
    R = report_lines()
    files = {}
    for key, title, tgt, sr in SPECS:
        for n in tgt + sr:
            assert n in E, 'make_equation_estimate_tables: no equation tagged %s in the joint' % n
        seen = set(); panels = []; gn = []; va = []; norm = []
        for label, names in (('Target', tgt), ('Dynamic equation', sr)):
            ps = []
            for n in names:
                for p in sorted(active_names(E[n], SW)):
                    if p in P and 'growth_neutrality' in p and label == 'Dynamic equation' and p not in gn:
                        gn.append(p)
                    if p in P and p not in seen and not p.startswith('h_pac_') and 'growth_neutrality' not in p and PV.get(p, {}).get('class') not in SKIP_CLASSES \
                            and not (PV.get(p, {}).get('class') == 'RESTRICTION' and P[p] == 0) and p not in EXCLUDE.get(key, ()):   # a zero restriction is a term imposed off
                        assert p in PV, 'make_equation_estimate_tables: %s has no provenance row' % p
                        seen.add(p)
                        if p in VA_WEIGHTS:
                            va.append(p)            # named in the note: the shares of tab:rw_partition
                        elif basis(p, PV[p]) == 'Normalisation':
                            norm.append(p)          # named in the note; values in Appendix D
                        else:
                            ps.append(p)
            panels.append((label, ps))
        assert len(gn) <= 1, 'make_equation_estimate_tables: %s has %d growth-neutrality terms' % (key, len(gn))
        X = extras(key, E, P, PV)
        L = ['%% GENERATED by documentation/rdp/tools/make_equation_estimate_tables.py -- DO NOT EDIT BY HAND.',
             '%% model %s; equations %s' % (live[:12], ', '.join(tgt + sr)),
             '%% s.e. and estimation notes read from auspac/blocks/*_block_report.txt and, for the PAC equations, %s' % os.path.relpath(BV3 % BV3_NAME.get(key, '*'), REPO),
             r'\begin{table}[htbp]\centering\small',
             r'\caption{Coefficients of %s}\label{tab:rw_est_%s}' % (title, key),
             r'\begin{tabular}{@{}l>{\raggedright\arraybackslash}p{6.0cm}rr>{\raggedright\arraybackslash}p{2.7cm}@{}}', r'\toprule', r'Coefficient & Description & Value & s.e. & Basis \\']
        has_set = False; has_t = False
        for label, ps in panels:
            rows_out = []
            for p in ps:
                d = PV[p]
                st = report_stat(p, P[p], d.get('block_report_tags', '') + ' ' + d.get('rule', ''), R, key) if d['class'] == 'ESTIMATED-AU' else None
                has_set |= bool(st and st[0] == 'set'); has_t |= bool(st and st[0] == 't')
                sym, desc = G.get(p, ('', ''))
                if not desc:
                    desc = r'\texttt{%s}' % p.replace('_', r'\_')
                rows_out.append(r'%s & %s & %s & %s & %s \\' % ('$%s$' % sym if sym else '', desc, fmt(P[p]), se_cell(st), basis(p, d)))
            if label == 'Dynamic equation' and gn and key in GN_SYM:
                rows_out.append(r'$%s$ & growth-neutrality correction & %s &  & Computed \\' % (GN_SYM[key], fmt(P[gn[0]])))
            for pan, sym, desc, val, sec, bas in X:
                if pan == label:
                    rows_out.append(r'$%s$ & %s & %s & %s & %s \\' % (sym, desc, fmt(val), sec, bas))
            if not rows_out:
                continue   # review finding 10 (2026-12-08): an empty panel (the wage equation's target) is not printed
            L.append(r'\midrule')
            L.append(r'\multicolumn{5}{@{}l}{\emph{%s}} \\' % {'Target': 'Long-run target', 'Dynamic equation': 'Short-run equation'}[label])
            L += rows_out
        assert not any(r.endswith(r'& Normalisation \\') for r in L), 'make_equation_estimate_tables: %s still lists a normalisation constant' % key
        est = notes(key, R, P)

        def syms(ps):
            s = []
            for p in ps:
                assert G.get(p, ('', ''))[0], 'make_equation_estimate_tables: %s is named in a note but has no glossary symbol' % p
                s.append('$%s$' % G[p][0])
            return s[0] if len(s) == 1 else '%s and %s' % (', '.join(s[:-1]), s[-1])
        named = ''
        if va:
            named += (r'The value-added weight%s %s %s the industry share%s in Table~\ref{tab:rw_partition}. '
                      % ('s' if len(va) > 1 else '', syms(va), 'are' if len(va) > 1 else 'is', 's' if len(va) > 1 else ''))
        if norm:
            named += (r'The constant%s %s, which align%s the equation with the level of its data, %s not shown. '
                      % ('s' if len(norm) > 1 else '', syms(norm), '' if len(norm) > 1 else 's', 'are' if len(norm) > 1 else 'is'))
        L += [r'\bottomrule', r'\end{tabular}',
              r'\par\smallskip\parbox{0.95\textwidth}{\footnotesize\emph{Notes:} Coefficients of terms that are switched off or have a zero coefficient '
              r'are omitted. ' + named +
              r'Basis: estimated on Australian data; calibrated; carried over from the earlier version of the model; imposed by theory (homogeneity '
              r'or a unit coefficient); derived from other coefficients; or computed from the belief VAR. A standard error is shown where the estimator reports one'
              + (r'; where it reports only a $t$-statistic, the standard error is the coefficient divided by it' if has_t else '')
              + (r'. A bracket gives the 95 per cent confidence set from a likelihood profile' if has_set else '')
              + r'. ' + (est + ' ' if est else '') + r'Appendix~\ref{app:parameters} lists every parameter by its name in the model code.}', r'\end{table}']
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
