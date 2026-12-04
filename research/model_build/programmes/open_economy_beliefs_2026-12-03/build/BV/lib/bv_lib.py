#!/usr/bin/env python3
"""bv_lib.py -- shared helpers of row BV (programme OB, register 1.-1238; specs/BV_SPEC.md sections 3, 4, 6, 10).

Read-only on the repository. Every writer here RETURNS TEXT; the callers (the Tier D patches, the apply scripts, the tools) decide where it
goes. One module so that the null controls test the same code the real edits run:
  * read_vals            the bc_* values of a belief_core_vals.inc (live, or a scratch regeneration of make_belief_core.py)
  * bs_rhs / pin_lines   the twelve AU_BS_* laws in the joint's print form (Dynare orders a commutative product by node age: the record's
                         orientation of each slot is kept; a NEGATIVE value is written in parentheses and flagged, its print form is uncertain)
  * parse_lit / rebuild_lit   the four typed present-value literals of the joint (AU_PV_I, AU_PV_I_UIP, AU_PV_PID, AU_PV_FRB), term by term,
                         with each term's orientation, so a rebuild with the record's own coefficients is byte-identical
  * mc9_fy / mc2_fpi / uip_const   the closed forms of apply_review_rows.m rows MC9, MC2 and UIP on a given US-gap root
  * eval_rhs             a numerical evaluator of a law's right-hand side (the pin re-cut compares two print forms of one law)
"""
import json, os, random, re

HERE = os.path.dirname(os.path.abspath(__file__))
B = os.path.dirname(HERE)                                  # build/BV
P = os.path.dirname(os.path.dirname(B))                    # the programme folder
REPO = os.path.abspath(os.path.join(P, '..', '..', '..', '..'))
SCRATCH = os.path.join(B, 'tmp', 'bv_scratch')            # every temporary tree of the row (the programme's run contract: build/BV/tmp/ only)
EV = os.environ.get('BV_EV') or os.path.join(P, 'evidence')   # BV_EV: a dry run's evidence folder (the coder's tests); unset in every real run

JOINT_REL = os.path.join('auspac', 'model', 'consumption_joint.mod')
VALS_REL = os.path.join('auspac', 'blocks', 'belief_core_vals.inc')
PIN_REL = os.path.join('auspac', 'aux', 'uf_belief_rows_pin.txt')

# the twelve simulated belief laws, in the joint's order; the pin carries ten of them (apply_review_rows.m ROW RV104)
BS_NAMES = ['AU_BS_YHAT_NM', 'AU_BS_G_GAP', 'AU_BS_S_GAP', 'AU_BS_S_GAP_LAG', 'AU_BS_QM_GAP', 'AU_BS_YHAT_NMK_GAP', 'AU_BS_YHAT_DW_GAP',
            'AU_BS_I_GAP', 'AU_BS_I_GAP_LAG', 'AU_BS_PI_GAP', 'AU_BS_U_GAP', 'AU_BS_YHAT_US']
PIN_ORDER = ['AU_BS_G_GAP', 'AU_BS_S_GAP', 'AU_BS_S_GAP_LAG', 'AU_BS_YHAT_NM', 'AU_BS_QM_GAP', 'AU_BS_YHAT_NMK_GAP', 'AU_BS_YHAT_DW_GAP',
             'AU_BS_PI_GAP', 'AU_BS_U_GAP', 'AU_BS_YHAT_US']

# the reference names make_belief_core.py may overlay with a dd-frame estimate (BV_SPEC section 2). NOT here, by ruling or construction:
# phi_g_belief / rho_g_belief (the AU_G_GAP frozen-state verdict), a1_i (imposed, re-adjudicated 08-18), a2_i / psi_qm (zero restrictions),
# the sector and Okun weights (shares), lambda_pibar and the steady-state constants (anchors), the US block (not a core row).
ESTIMABLE = ['lambda_q', 'sigma_q', 'delta', 'rho_s_belief', 'rho_qm_belief', 'psi_qm_wd_belief', 'alpha_i_belief', 'beta_u_belief',
             'lambda_pi_belief', 'kappa_pi_belief', 'gamma_oil_belief', 'beta_pc_m_belief', 'rho_u_gap', 'okun_coeff',
             'lambda_q_us_belief', 'rho_nmk', 'beta_nmk_xed', 'beta_nmk_c', 'rho_dw', 'rho_pcom', 'rho_pm', 'b_pm_s_belief']

# literal term keys (the state each coefficient multiplies, as the joint names it after ROW 2.1: the rate state is the LIVE AU_I_GAP)
R31_KEYS = ['AU_BS_G_GAP', 'AU_BS_S_GAP', 'AU_BS_S_GAP_LAG', 'AU_BS_YHAT_NM', 'AU_BS_QM_GAP', 'AU_BS_YHAT_NMK_GAP', 'AU_BS_YHAT_DW_GAP',
            'AU_I_GAP', 'AU_BS_PI_GAP', 'AU_BS_U_GAP', 'AU_BS_YHAT_US', 'AU_IBAR', 'AU_PI_M', 'AU_DPCOM']          # financial.m r31_names order
R32_KEYS = R31_KEYS[:11] + ['AU_PI_US_GAP', 'AU_PI_M', 'AU_DPCOM']                                           # financial.m r32_names order
PID_KEYS = R32_KEYS                                                                                          # apply_review_rows.m eu_h order
FRB_KEYS = ['AU_BS_G_GAP', 'AU_BS_S_GAP', 'AU_BS_S_GAP_LAG', 'AU_BS_YHAT_NM', 'AU_BS_QM_GAP', 'AU_BS_YHAT_NMK_GAP', 'AU_BS_YHAT_DW_GAP',
            'AU_I_GAP', 'AU_BS_PI_GAP', 'AU_BS_U_GAP', 'AU_BS_YHAT_US', 'AU_PI_US_GAP', 'AU_PI_M', 'AU_DPCOM']      # uf_t order
FRB_CLOSED = ['AU_BS_YHAT_US', 'AU_PI_US_GAP']           # rows MC9 and MC2: closed forms, not companion loadings
KIND = {'AU_BS_S_GAP': 'd100', 'AU_BS_S_GAP_LAG': 'd100', 'AU_BS_U_GAP': 'd100', 'AU_BS_YHAT_US': 'd100', 'AU_PI_M': 'pim', 'AU_DPCOM': 'x100'}
LIT_NAMES = ['AU_PV_I', 'AU_PV_I_UIP', 'AU_PV_PID', 'AU_PV_FRB']
LIT_JSON = {'AU_PV_I': 'pv_i', 'AU_PV_I_UIP': 'pv_i_uip', 'AU_PV_PID': 'pv_pid', 'AU_PV_FRB': 'pv_frb'}
NUM12 = r'\d+\.\d{12}'
UIP_X_ANCHOR = ('au_uip_us_x = -(0.08)*(au_alpha_i_us*(0.92*au_kappa_pi_us/((1-0.92*au_lambda_pi_us)*(1-0.92*{R})))'
                '+au_beta_i_us*(1/(1-0.92*{R})-1))+{C}/100;')


def rd(path):
    with open(path, encoding='utf-8') as f:
        return f.read()


def wr(path, text):
    with open(path, 'w', encoding='utf-8') as f:
        f.write(text)


def read_vals(path):
    """bc_<name> -> float, from a belief_core_vals.inc (a trailing // comment is allowed after the semicolon)."""
    out = {}
    for n, v in re.findall(r'(?m)^(bc_\w+)\s*=\s*([-+0-9.eE]+)\s*;', rd(path)):
        assert n not in out, 'bv_lib.read_vals: %s assigned twice in %s' % (n, path)
        out[n] = float(v)
    assert len(out) >= 40, 'bv_lib.read_vals: only %d bc_* values in %s' % (len(out), path)
    return out


def read_ref_vals(path):
    """The REFERENCE bc_* values of a vals file: the file's own values, except each line the ROW BV2 overlay marked
    ('// ESTIMATED (ROW BV2); reference <v>' or, on a satellite line, '; ESTIMATED (ROW BV2), reference <v>'), which gives back <v>. On the
    reference's own file this is read_vals. Lets an apply script run its record null on the --root tree after make_belief_core.py regenerated
    it (the LAND order) without reading another tree. bc_okun_map is derived and carries no marker: callers must not read it from here."""
    out = read_vals(path)
    for n, v in re.findall(r'(?m)^(bc_\w+)\s*=\s*[-+0-9.eE]+\s*;.*?ESTIMATED \(ROW BV2\)[;,] reference ([-+0-9.eE]+)\s*$', rd(path)):
        out[n] = float(v)
    return out


def vals_set_tag(path):
    """The set name of a regenerated vals file (its ROW BV2 overlay banner), or None for the reference's."""
    m = re.search(r'ROW BV2 ESTIMATE OVERLAY \(set ([A-Za-z0-9_]+),', rd(path))
    return m.group(1) if m else None


def lit(x):
    """A literal the generator wrote (repr of the value); Dynare prints it as written. Negative -> parenthesised (print form UNCERTAIN)."""
    s = repr(float(x))
    if s.endswith('.0'):
        s = s[:-2]
    return s if x >= 0 else '(' + s + ')'


def fold(x):
    """A constant Dynare folds at parse time ((w_qn_nm + w_qn_ag), 100*(okun_coeff)); printed with 16 significant digits."""
    s = '%.16g' % x
    return s if x >= 0 else '(' + s + ')'


def bs_rhs(V):
    """The twelve AU_BS_* right-hand sides in the joint's print form, from bc_* values V. Returns (dict, uncertain-slot list)."""
    g = lambda n: V['bc_' + n]
    assert g('psi_qm') == 0 and g('a2_i') == 0, 'bv_lib.bs_rhs: psi_qm and a2_i are zero restrictions (BV_SPEC section 2)'
    unc = []
    for n in ['lambda_q', 'sigma_q', 'delta', 'phi_g_belief', 'rho_g_belief', 'rho_s_belief', 'rho_qm_belief', 'psi_qm_wd_belief', 'rho_nmk',
              'beta_nmk_xed', 'beta_nmk_c', 'rho_dw', 'a1_i', 'alpha_i_belief', 'beta_u_belief', 'lambda_pi_belief', 'kappa_pi_belief',
              'beta_pc_m_belief', 'gamma_oil_belief', 'rho_u_gap', 'lambda_q_us_belief']:
        if g(n) < 0:
            unc.append(n)
    if g('okun_coeff') > 0:
        unc.append('okun_coeff')
    p = lambda n: lit(g(n))
    wnm = fold(g('w_qn_nm') + g('w_qn_ag'))
    okm = '+' + fold(100 * g('okun_coeff'))                  # the record prints '+(-11.43)*('
    r = {
        'AU_BS_YHAT_NM': '%s*AU_BS_YHAT_NM(-1)-%s*(AU_BS_I_GAP(-1)-AU_BS_PI_GAP(-1))+%s*AU_BS_YHAT_US(-1)/100+%s*AU_BS_G_GAP(-1)+res_bs_yhat_nm'
                         % (p('lambda_q'), p('sigma_q'), p('delta'), p('phi_g_belief')),
        'AU_BS_G_GAP': 'AU_BS_G_GAP(-1)*%s+res_bs_g_gap' % p('rho_g_belief'),
        'AU_BS_S_GAP': '%s*AU_BS_S_GAP(-1)+res_bs_s_gap' % p('rho_s_belief'),
        'AU_BS_S_GAP_LAG': 'AU_BS_S_GAP(-1)+res_bs_s_gap_lag',
        'AU_BS_QM_GAP': '%s*AU_BS_QM_GAP(-1)+AU_BS_YHAT_US(-1)/100*%s+res_bs_qm_gap' % (p('rho_qm_belief'), p('psi_qm_wd_belief')),
        'AU_BS_YHAT_NMK_GAP': '%s*AU_BS_YHAT_NMK_GAP(-1)+AU_BS_YHAT_US(-1)/100*%s+AU_BS_YHAT_NM(-1)*%s+res_bs_yhat_nmk_gap'
                              % (p('rho_nmk'), p('beta_nmk_xed'), p('beta_nmk_c')),
        'AU_BS_YHAT_DW_GAP': '%s*AU_BS_YHAT_DW_GAP(-1)+res_bs_yhat_dw_gap' % p('rho_dw'),
        'AU_BS_I_GAP': 'AU_BS_I_GAP(-1)*%s+AU_BS_PI_GAP(-1)*%s-%s*AU_BS_U_GAP+res_bs_i_gap' % (p('a1_i'), p('alpha_i_belief'), p('beta_u_belief')),
        'AU_BS_I_GAP_LAG': 'AU_BS_I_GAP(-1)+res_bs_i_gap_lag',
        'AU_BS_PI_GAP': ('AU_BS_PI_GAP(-1)*%s+%s*(AU_BS_QM_GAP(-1)*%s+AU_BS_YHAT_NM(-1)*%s+AU_BS_YHAT_NMK_GAP(-1)*%s+AU_BS_YHAT_DW_GAP(-1)*%s)'
                         '+(AU_PI_M(-1)-AU_PIBAR(-1))*%s+100*AU_DPCOM(-1)*%s+res_bs_pi_gap'
                         % (p('lambda_pi_belief'), p('kappa_pi_belief'), p('w_qn_m'), wnm, p('w_qn_nmk'), p('w_qn_dw'), p('beta_pc_m_belief'),
                            p('gamma_oil_belief'))),
        'AU_BS_U_GAP': '%s*AU_BS_U_GAP(-1)%s*(AU_BS_QM_GAP*%s+AU_BS_YHAT_NM*%s+AU_BS_YHAT_NMK_GAP*%s)+res_bs_u_gap'
                       % (p('rho_u_gap'), okm, p('w_okun_m'), p('w_okun_nm'), p('w_okun_nmk')),
        'AU_BS_YHAT_US': 'AU_BS_YHAT_US(-1)*%s+res_bs_yhat_us' % p('lambda_q_us_belief'),
    }
    return r, unc


def pin_lines(V):
    r, unc = bs_rhs(V)
    return ['%s =  %s;' % (n, r[n]) for n in PIN_ORDER], unc


def joint_line(t, name):
    """The one joint line '\\t<name> =  <rhs>;' -> (full line without newline, rhs). Asserted exactly once."""
    m = re.findall(r'(?m)^\t%s =  ([^\n]*);$' % re.escape(name), t)
    assert len(m) == 1, 'bv_lib.joint_line: %s has %d law lines in the joint' % (name, len(m))
    return '\t%s =  %s;' % (name, m[0]), m[0]


def set_joint_line(t, name, rhs):
    old, _ = joint_line(t, name)
    new = '\t%s =  %s;' % (name, rhs)
    assert t.count(old + '\n') == 1, 'bv_lib.set_joint_line: the %s line is not unique' % name
    return t.replace(old + '\n', new + '\n')


def joint_param(t, name):
    m = re.findall(r'(?m)^%s\s*=\s*([-+0-9.eE]+)\s*;' % re.escape(name), t)
    assert len(m) == 1, 'bv_lib.joint_param: %s has %d numeric assignments in the joint' % (name, len(m))
    return float(m[0])


def joint_root(t):
    """The belief US-gap root, READ from the joint's AU_BS_YHAT_US law (either print orientation) -> (float, its own string)."""
    _, rhs = joint_line(t, 'AU_BS_YHAT_US')
    assert rhs.endswith('+res_bs_yhat_us'), 'bv_lib.joint_root: the AU_BS_YHAT_US law has another residual form: %s' % rhs
    s = rhs[:-len('+res_bs_yhat_us')].replace('AU_BS_YHAT_US(-1)*', '').replace('*AU_BS_YHAT_US(-1)', '')
    assert re.fullmatch(r'[0-9.eE+-]+', s), 'bv_lib.joint_root: the AU_BS_YHAT_US law is not an AR(1) in a numeric root: %s' % rhs
    v = float(s)
    assert 0 < v < 1, 'bv_lib.joint_root: root %s is not in (0, 1)' % s
    return v, s


# ---------------------------------------------------------------- the typed literals, term by term
def split_top(s):
    """Split an expression at its depth-0 '+'/'-' -> [(sign, body)]; sign '' for an unsigned leading term. Exponent signs are kept."""
    out, depth, cur, sign = [], 0, '', ''
    for i, ch in enumerate(s):
        if ch == '(':
            depth += 1
        elif ch == ')':
            depth -= 1
        if depth == 0 and ch in '+-':
            if i == 0:
                sign = ch
                continue
            if s[i - 1] in 'eE' and i >= 2 and s[i - 2].isdigit():
                cur += ch
                continue
            out.append((sign, cur))
            sign, cur = ch, ''
            continue
        cur += ch
    out.append((sign, cur))
    assert depth == 0, 'bv_lib.split_top: unbalanced parentheses in %s' % s
    return out


def term_key(expr):
    e = expr.replace('(-1)', '')
    if e.startswith('100*'):
        k, kind = e[4:], 'x100'
    elif e.endswith('/100'):
        k, kind = e[:-4], 'd100'
    elif e.startswith('(AU_PI_M-au_pi_ss)'):
        k, kind = 'AU_PI_M', 'pim'
    else:
        k, kind = e, 'lev'
    assert re.fullmatch(r'AU_\w+', k), 'bv_lib.term_key: cannot name the state of the term expression %s' % expr
    assert kind == KIND.get(k, 'lev'), 'bv_lib.term_key: %s carries bridge %s, the house map says %s' % (k, kind, KIND.get(k, 'lev'))
    return k


def parse_terms(s):
    terms = []
    for sign, body in split_top(s):
        m = re.fullmatch(r'(%s)\*(.+)' % NUM12, body)
        if m:
            terms.append({'sign': sign, 'coef': float(m.group(1)), 'expr': m.group(2), 'orient': 'cf', 'key': term_key(m.group(2))})
            continue
        m = re.fullmatch(r'(.+)\*(%s)' % NUM12, body)
        if m and not m.group(1).startswith('('):
            terms.append({'sign': sign, 'coef': float(m.group(2)), 'expr': m.group(1), 'orient': 'vf', 'key': term_key(m.group(1))})
            continue
        m = re.fullmatch(r'(\(AU_PI_M(?:\(-1\))?-au_pi_ss\))\*(%s)' % NUM12, body)
        if m:
            terms.append({'sign': sign, 'coef': float(m.group(2)), 'expr': m.group(1), 'orient': 'vf', 'key': 'AU_PI_M'})
            continue
        terms.append({'sign': sign, 'fixed': body})
    keys = [x['key'] for x in terms if 'key' in x]
    assert len(keys) == len(set(keys)), 'bv_lib.parse_terms: a state is loaded twice: %s' % keys
    return terms


def rebuild_terms(terms, new=None):
    new = new or {}
    out = ''
    for j, x in enumerate(terms):
        if 'fixed' in x:
            out += x['sign'] + x['fixed']
            continue
        v = new.get(x['key'], (-1 if x['sign'] == '-' else 1) * x['coef'])
        a = '%.12f' % abs(v)
        body = (a + '*' + x['expr']) if x['orient'] == 'cf' else (x['expr'] + '*' + a)
        if v < 0:
            sg = '-'
        else:
            sg = '' if (j == 0 and x['sign'] == '') else '+'
        out += sg + body
    return out


PVI_RX = re.compile(r'^0\.03\*AU_I_GAP\+0\.97\*\((.*)\)\+1\.000000000000\*\(AU_IBAR-au_iss_dom\)$')


def parse_lit(name, rhs):
    """-> {'name', 'terms', 'wrap'}: AU_PV_I is the MC5 form 0.03*AU_I_GAP+0.97*( ... )+1*(AU_IBAR-au_iss_dom); the others are flat."""
    if name == 'AU_PV_I':
        m = PVI_RX.match(rhs)
        assert m, 'bv_lib.parse_lit: AU_PV_I is not the ROW MC5 form'
        return {'name': name, 'terms': parse_terms(m.group(1)), 'wrap': ('0.03*AU_I_GAP+0.97*(', ')+1.000000000000*(AU_IBAR-au_iss_dom)')}
    return {'name': name, 'terms': parse_terms(rhs), 'wrap': ('', '')}


def rebuild_lit(L, new=None):
    return L['wrap'][0] + rebuild_terms(L['terms'], new) + L['wrap'][1]


def lit_values(L):
    return {x['key']: (-1 if x['sign'] == '-' else 1) * x['coef'] for x in L['terms'] if 'key' in x}


def record_literals(t):
    """The four literals of a joint -> {json name: {key: value}} plus the parsed structures."""
    out, parsed = {}, {}
    for n in LIT_NAMES:
        _, rhs = joint_line(t, n)
        L = parse_lit(n, rhs)
        assert rebuild_lit(L) == rhs, 'bv_lib.record_literals: %s does not rebuild byte-identically from its own terms' % n
        parsed[n] = L
        out[LIT_JSON[n]] = lit_values(L)
    return out, parsed


# ---------------------------------------------------------------- the closed forms (apply_review_rows.m rows MC2, MC9, UIP)
def mc9_fy(root, be, kap, lam, al):
    return 100 * (-0.92 * be / (1 - 0.92 * root) + kap * (1 - 0.92 ** 2 * al) / ((1 - 0.92 * lam) * (1 - 0.92 * root)))


def mc2_fpi(al, lam):
    return (lam - 0.92 * al) / (1 - 0.92 * lam)


def uip_const(root, lam=0.6529, kap=0.0131):
    """The reference rule's leg of the UIP literal's US loading (0.5, 0.5 on the reference companion's US block), per fraction of gap."""
    return 0.08 * (0.5 * 0.92 * kap / ((1 - 0.92 * lam) * (1 - 0.92 * root)) + 0.5 * (1 / (1 - 0.92 * root) - 1))


def us_params(t):
    return {n: joint_param(t, n) for n in ['au_alpha_i_us', 'au_beta_i_us', 'au_lambda_pi_us', 'au_kappa_pi_us']}


def frb_closed(t, root):
    u = us_params(t)
    return {'AU_BS_YHAT_US': mc9_fy(root, u['au_beta_i_us'], u['au_kappa_pi_us'], u['au_lambda_pi_us'], u['au_alpha_i_us']),
            'AU_PI_US_GAP': mc2_fpi(u['au_alpha_i_us'], u['au_lambda_pi_us'])}


def uip_x_line(t):
    """The joint's au_uip_us_x assignment line (ROW UIP), and its root string and constant string."""
    m = re.findall(r'(?m)^au_uip_us_x = [^\n]*$', t)
    assert len(m) == 1, 'bv_lib.uip_x_line: au_uip_us_x is assigned %d times' % len(m)
    rx = re.escape(UIP_X_ANCHOR).replace(re.escape('{R}'), r'([0-9.eE+-]+)').replace(re.escape('{C}'), r'(\d+\.\d{12})')
    mm = re.match(rx, m[0])
    assert mm and mm.group(1) == mm.group(2), 'bv_lib.uip_x_line: au_uip_us_x is not the ROW UIP form: %s' % m[0][:160]
    return m[0], mm.group(1), mm.group(3)


def set_uip_x(t, root_s, const):
    line, r0, c0 = uip_x_line(t)
    head = UIP_X_ANCHOR.format(R=r0, C=c0)
    assert line.startswith(head)
    new = UIP_X_ANCHOR.format(R=root_s, C='%.12f' % const) + line[len(head):]
    assert t.count(line + '\n') == 1
    return t.replace(line + '\n', new + '\n')


# ---------------------------------------------------------------- set inputs
def est_json(set_name, ev=EV):
    return json.load(open(os.path.join(ev, 'bv_est_%s.json' % set_name)))


def literals_json(set_name, ev=EV):
    return json.load(open(os.path.join(ev, 'BV_literals_%s.json' % set_name)))


def gen_vals_path(set_name, ev=EV):
    return os.path.join(ev, 'BV_gen_%s' % set_name, 'belief_core_vals.inc')


def estimated_entries(set_name, ev=EV):
    """The ESTIMATED entries of evidence/bv_est_<set>.json as reference names (bc_ stripped), refused outside ESTIMABLE."""
    j = est_json(set_name, ev)
    out = []
    for e in j['coefficients']:
        if e['status'] != 'ESTIMATED':
            continue
        n = e['name'][3:] if e['name'].startswith('bc_') else e['name']
        assert n in ESTIMABLE, 'bv_lib.estimated_entries: %s is not estimable (BV_SPEC section 2)' % n
        out.append({'name': n, 'value': float(e['value']), 'ported': float(e['ported']), 'se': e.get('se'), 't0': e.get('t0'),
                    't_anchor': e.get('t_anchor'), 'row': e.get('row')})
    names = [x['name'] for x in out]
    assert len(names) == len(set(names)), 'bv_lib.estimated_entries: a name is estimated twice'
    return out


# ---------------------------------------------------------------- numerical evaluation of a law's right-hand side
def eval_rhs(rhs, env):
    e = re.sub(r'(AU_\w+)\(-1\)', r'L_\1', rhs)
    e = re.sub(r'\bres_\w+\b', '0', e)
    return eval(e, {'__builtins__': {}}, env)


def same_law(rhs1, rhs2, draws=5, tol=1e-12):
    names = set(re.findall(r'AU_\w+', rhs1 + ' ' + rhs2))
    for _ in range(draws):
        env = {}
        for n in names:
            env[n] = random.uniform(-2, 2)
            env['L_' + n] = random.uniform(-2, 2)
        a, b = eval_rhs(rhs1, env), eval_rhs(rhs2, env)
        if abs(a - b) > tol * max(1.0, abs(a)):
            return False
    return True
