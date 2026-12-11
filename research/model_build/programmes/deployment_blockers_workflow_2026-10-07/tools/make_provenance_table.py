#!/usr/bin/env python3
"""make_provenance_table.py -- ROW DB2.1: the PARAMETER PROVENANCE TABLE of the dd-form model (785 joint parameters), MATLAB-free.

For every parameter of auspac/aux/auspac_model_object.json (freshness asserted against the live joint .mod): name, live value, CLASS,
and the evidence for the class.

EVIDENCE SOURCES (D20, review memo research/audits_reviews/rdp_feedback_2026-12-02/RULINGS_MEMO.md, 2026-12-02), read in this order:
  N  this file's hand-adjudicated name sets (EST_NAMES / CALIB_NAMES / DERIVED_NAMES), each entry citing its row and ruling
  J  the joint's own inline comment on the parameter's assignment line (auspac/model/consumption_joint.mod, `name = value;  // ...`),
     the text before the first `[superseded]` only. Rows applied in auspac/model/apply_review_rows.m reach no block report; this is
     where they state their provenance. An assignment whose right-hand side is an EXPRESSION of other parameters is derived.
  B  the block reports' value lines (`name = value <anything>`), with the provenance word found ANYWHERE in the text after the value
     (parenthetical, after `<-`, after other text). Lines whose printed value equals the live one are preferred (a report also prints
     natives and pre-row values); among them the strongest class wins (ESTIMATED-AU > DERIVED-FROM-ESTIMATE > CALIBRATED > RESTRICTION
     > LAUNCH/NORMALISATION), file order breaking ties
  V  Check V's adjudicated pin auspac/aux/provenance_pin.txt (`VERDICT name # why`): read before the PORTED and value fallbacks
In a text, the FIRST provenance word decides (`DERIVED from the reference's slope, the estimate NOT adopted` is DERIVED); the
words are upper-case only (prose like "the AU estimate was rejected" is not a tag): RE-DERIVED, ESTIMATED, CALIBRATED, HELD, BGP*,
LADDER ROW, IMPOSED, DERIVED; a block-report text that OPENS with a t-statistic, `(t 16.57)`, is an adopted estimate.

CLASSES, decided in this priority order (the first rule that fires wins; the rule column records which, and from which source):
  MINTED            h_pac_* belief loadings and pac_*_growth_neutrality_correction: the mint machinery's output (WALL 5/5b). The mint
                    computes them from the belief VAR and the PAC speeds; it is kept a class of its own (not folded into
                    DERIVED-FROM-ESTIMATE) because the paper and the glance page count it separately
  ESTIMATED-AU      tagged ESTIMATED (N, J, B or V) or a block-report line opening with its t: an Australian estimate adopted
  DERIVED-FROM-ESTIMATE  computed from estimated coefficients, not itself fitted: a RE-DERIVED tag (R384: the estimate's long-run
                    response held under a calibrated smoothing); a DERIVED tag whose text says it is computed from an estimate; an
                    expression assignment in the joint whose comment says ESTIMATED or which reads a parameter classed ESTIMATED-AU /
                    DERIVED-FROM-ESTIMATE
  CALIBRATED        tagged CALIBRATED / HELD / BGP* / LADDER ROW, or IMPOSED at a value other than 0 or +/-1, or a CALIB_NAMES entry
  RESTRICTION       a theory restriction imposed at exactly 0 or +/-1 (a zeroed leg, a unit loading): tagged IMPOSED (J, B or V) at
                    0/+-1, or (after the PORTED rules) exactly 0/+-1 with a ruling or row cited in its comment, block-report line or pin
                    row and a name and comment that are not a switch (`*_on`, `0 switches`, `1 = ...`, `(0: ...)`)
  LAUNCH/NORMALISATION  tagged DERIVED (from the data or a normalisation, not from an estimate), a DERIVED_NAMES entry, an expression
                    assignment in the joint that reads no estimate, or a launch / target-constant / normalisation / share name
                    (*_launch, *_tar_const, *_norm, *_lvl0/_y0/_rp0, au_ldsh_*, au_share_*), re-computed from the data at every vintage
  PORTED            its value equals the frozen reference's value for the same name (the `au_` prefix stripped) to 1e-9; or a block
                    report names a reference parameter after `<-` (`<- b1_ib`) and the value equals it to 1e-9; or the Check V pin
                    says PORTED. A block report's `production <name>` text is NOT enough on its own any more: when the value differs from
                    the named reference value the row falls through (it used to print 'reference value match' for six such rows)
  PORTED-BY-VALUE (unverified)  after every rule above, its value equals SOME reference value under another name: the audit's
                    'renamed ports' OR a coincidence; the matched reference name is a hint, not provenance (the fresh-reader test of DB6.1 found
                    coincidences such as a tax residual matching a debt parameter); the reference's own inline comment on that name is read (read-only)
                    and summarised as REF-ESTIMATED / REF-CALIBRATED / REF-IMPOSED / REF-UNSTATED
  TYPED/SWITCH      exactly 0 or +/-1 and nothing above claimed it (switches, typed zeros and units with no ruling cited)
  UNCLASSIFIED      nothing above fired: the count is a shrink-only ratchet (auspac/aux/provenance_table_pin.txt, Check PV-TAB)

VINTAGE FLAG, NOT A CLASS (D20 defect 1). The column data_dependent (name kept for make_dd_model_description.py) is `yes` when the value
differs from the L166A object (evidence/db2/model_object_L166A_02da9792.json, October 2026), `new` when the name did not exist then,
else `no`. It is a CHANGED-SINCE-L166A flag: it moves on rulings and row landings as well as on the data, so it is never evidence of an
estimate. Until 2026-12-02 a changed value with no tag was classed ESTIMATED-AU (33 of the 95 ESTIMATED-AU labels).

USAGE (read this before running: the pin is shrink-only and was rewritten by accident twice, 2026-11-06)
  make_provenance_table.py --out DIR          write provenance.tsv into DIR only; NOTHING tracked is written (the safe read)
  make_provenance_table.py --check [--out DIR]  Check PV-TAB: UNCLASSIFIED against auspac/aux/provenance_table_pin.txt, exit 1 on growth.
                                              Without --out it regenerates the TRACKED evidence/db2/provenance.tsv (the guard's
                                              historical side effect); with --out it writes only into DIR. It never writes the pin.
  make_provenance_table.py --regenerate [--write-pin]  regenerate the tracked evidence/db2/provenance.tsv; the pin is written only with
                                              --write-pin, and only when UNCLASSIFIED does not grow (shrink-only: a growth is refused)
  make_provenance_table.py -h | --help        this text; writes nothing
  Any other argument, or none, is refused (exit 2) and writes nothing.
"""
import os, sys, re, glob, json, hashlib, collections
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.abspath(os.path.join(HERE, '..', '..', '..', '..', '..'))
EV = os.path.join(HERE, '..', 'evidence', 'db2'); PIN = os.path.join(ROOT, 'auspac', 'aux', 'provenance_table_pin.txt')   # NOT provenance_pin.txt, which is Check V's own adjudication pin
OBJ = os.path.join(ROOT, 'auspac', 'aux', 'auspac_model_object.json'); REF = os.path.join(ROOT, 'auspac', 'ported', 'model_object.json')
OLD = os.path.join(EV, 'model_object_L166A_02da9792.json'); MOD = os.path.join(ROOT, 'auspac', 'model', 'consumption_joint.mod')
REFMOD = os.path.join(ROOT, 'archive', 'au_pac.mod')
TAG = re.compile(r'^\s*([A-Za-z]\w+)\s*=\s*([-+0-9.eE]+)\s*(.*?)\s*$')   # D20 (2026-12-02): ANY text after the value; the provenance word is searched in it (was: only `<- TAG` or a word right after the value, which missed `(ROW X, R250: ...)` and `<- 0.09/w_qn_nm (ROW DH4.3: ... CALIBRATED ...)`)
PVPIN = os.path.join(ROOT, 'auspac', 'aux', 'provenance_pin.txt')   # Check V's adjudicated pin, READ (never written) since D20
WORD = re.compile(r'\b(RE-DERIVED|ESTIMATED|CALIBRATED|HELD|BGP\w*|LADDER ROW|IMPOSED|DERIVED)\b')   # upper case only: prose is not a tag
FROM_EST = re.compile(r'\b(estimate[sd]?|ESTIMATED|OLS|NLS|regression|fit)\b', re.I); NOT_ADOPTED = re.compile(r'\b(NOT adopted|not adopted|rejected|REFUSED)\b')
RULING = re.compile(r'\bR\d{2,}\b|\bROW\b|\brow [A-Z0-9]|register\s*(?:§\s*)?1\.-?\d|§\s*1\.-\d')
SWITCHY = re.compile(r'switch|\b[01] = |\(0: |\b[01]: ', re.I)
EST_NAMES = {'au_x_do', 'au_gn_rho', 'au_s_mom', 'au_xag_a', 'au_ecm_xag', 'au_pq_c0', 'au_hh_kl', 'au_hh_kd', 'au_sp_rho', 'au_pq_mgn_m', 'au_pq_mgn_c'}   # ROW MB (R512, register §1.-1249): the market VA price's short-run margin legs, conditional NLS in prices.m on the ex-2020Q1-2021Q4 sample (t -2.53, 2.51), kept at |t| >= 1.96   #ROW UF (R478, register §1.-1210): au_sp_rho, the risk premium's AR(1), OLS on the premium's history (apply_review_rows.m, the root block)   # ROW HH3 (R458, register §1.-1194): the two effective-rate speeds are OLS estimates on the household account (close_out_2026-11-13/tools/a3/hh_rate_speed.py, evidence/a3/hh/stage2/HH_RATE_SPEED.txt; long run one imposed)   # ROW WP3 (R423/R424, register §1.-1156): the markup level of the VA price target, the OLS constant with the unit vector imposed (prices.m); provenance_pin.txt ESTIMATED   # ROW FS3 (R414, register §1.-1136): the farm export host's speeds, OLS in exports.m (t 4.12, 2.66)   # ROW RX1 (R409/R411, register §1.-1131/-1133): the RBA momentum coefficient, OLS in financial.m (NW t 2.83); provenance_pin.txt ESTIMATED
DERIVED_NAMES = {'au_dis_tax_np', 'au_xd_lvl', 'au_km_tgap_c', 'au_xag_const', 'au_mnio_xag', 'w_iad_xres', 'w_iad_xag', 'w_iad_xnr', 'au_tlsp_cnr', 'au_tlsp_crent', 'au_cyx_y1', 'au_cyx_y2', 'au_cyx_p1', 'au_cyx_p2', 'au_ags_cx', 'au_hh_sc', 'au_hh_sih', 'au_hh_sdiv', 'au_hh_simp', 'au_hh_sdw', 'au_hh_dl', 'au_hh_dd', 'au_hh_nla0', 'au_hh_ifa0', 'au_hh_ha0'}   # ROW HH3 (R458, register §1.-1194): the household account's income shares and balance-sheet ratios are data moments (ABS 5206 Table 20, 5232 Tables 33 to 35; latest eight quarters / 2026Q2), written by close_out_2026-11-13/tools/a3/apply_HH3L.py   # ROW IS7 (R416, register §1.-1143): consumption's product-tax content split at the rent line, computed by data/build_io_bridge.m from ABS 5209 Table 4 + the domestic chain (Check V pin DERIVED)   # ROW IS8 (register §1.-1141): the import-demand index's export-leg split, derived in imports.mod from the IO bridge's within-leg shares and contents (Check V pin DERIVED)   # ROW CO2 (register §1.-1174): the income-expectation coefficients au_cyx_y1/y2/p1/p2 are computed from the joint's own income-leg coefficients (apply_review_rows.m: w*(d0-d1)-h_y, -d0*w, d0*(1-w)+d1*w, -d0*(1-w)), no estimate; ROW CO7 (register §1.-1174): au_ags_cx is Check IOA's alpha_xag, the farm VA content of farm exports from the ABS input-output table via data/build_io_division_rows.m   # ROW FS3 (R414, register §1.-1136): the farm export target's share level (range mean of log(X_AG/Q_AG)) and the IO bridge's mining content of farm exports, re-computed from the data
CALIB_NAMES = {'au_binv_df', 'au_c_tw_pi', 'au_c_tw_pi_live', 'au_yp_rho', 'au_rkb_i10y', 'au_ga_theta', 'au_ga_rho', 'au_ga_sh', 'au_ecm_pac_mining', 'au_w_ag_x', 'au_fw_ve', 'au_fw_vb', 'au_pq_hat_y', 'au_s_uip', 'au_rkb_cg_smooth', 'au_taylor_u_r', 'au_c_tw_i', 'au_c_tw_i_live', 'alpha_c_r', 'au_s_nfa', 'au_ecm_pac_consumption', 'b3_c', 'au_ags_d', 'au_hh_gn', 'au_hh_gi', 'au_hh_gh', 'au_hh_ssup', 'au_hh_g', 'au_hh_dep', 'au_em_b', 'au_c_nfa', 'au_ru_k', 'au_pcib_theta', 'au_pd_theta', 'au_wd_theta'}   # programme RW (register §1.-1244): au_binv_df CALIBRATED at the SP.K4 Tier 0 full-sample estimate 0.7762 (R244, register §1.-858; business_inv.m:307; insignificant ex 2020-21, sp_k4_t0b.txt:11-14); au_c_tw_pi / au_c_tw_pi_live = a_c_pi/100, the real-rate pair of the calibrated au_c_tw_i (consumption.m:258)   # ROW UF (R479, register §1.-1210): AU_S_BAR's commodity, private-demand and world-demand legs, CALIBRATED on R0's own internal balance (stages/S11.md)   # ROW EU (R475, register §1.-1208): au_ru_k, the gap law's UIP loading at 1.0 of the discounted expected sum, is DERIVED from the ruled speed and the reference's discount, imposed and disclosed (line 94)   # ROW EM (R471, register §1.-1206): EMMA's spread-change coefficient and the NFA loading of the private-net-worth aggregate (the household stocks' 0.0095 at the GDP scale) are CALIBRATED and disclosed (line 93)   # ROW HH3 (R458, register §1.-1194): the three stock propensities (the wealth sensitivity before the row), the contribution share (the statutory rate), trend nominal growth and housing depreciation are CALIBRATED and disclosed (line 87)   # ROW CO7 (register §1.-1174): au_ags_d, the farm stock's run-down speed, is CALIBRATED at 0.480509 (diagonal-weight fit with omega=1 imposed, weakly identified, 0.48 to 0.81 by procedure; programme CO LOG stage B)   # ROW FWV (R406, register §1.-1126): the financial-wealth revaluation loadings are CALIBRATED on ABS 5232 / APRA shares   # R380 (register §1.-1079/-1082): b3_c CALIBRATED at 0.08 inside the IV estimate   # ROW SP.D4 (R223): the consumption EC is CALIBRATED at 0.12   # ROW RI.J (register §1.-801): the NFA loading is CALIBRATED; its block report prints the tag in prose, not as a '<- TAG' line   # REVIEW ROWS XP, 1.5, 1.6 (register §1.-1169): au_xd_lvl and au_km_tgap_c are level constants derived in prices.m / mining.m; the mining flow speed is HELD at 0.03 and the farm export-price weight is 0.70, both calibrated and disclosed
# D20 (2026-12-02, review memo RULINGS_MEMO.md D20 / evidence/verify_provenance.md comment 10): parameters the vintage-diff rule used to
# call ESTIMATED-AU whose block report states the provenance only in a SECTION HEADER or a note (never on the value line), adjudicated
# by hand from the cited line. A header is not read mechanically (its scope is ambiguous: financial report:257 prints au_rkb_ar_L1 under
# "estimated (dyn_ols):" and :260 under "IMPOSED (calibrated ...)"), so each is listed here with its source.
EST_NAMES |= {'au_ecm_pac_binv'}   # ROW BV3 (programme OB, R505 context, register §1.-1240/-1241): ESTIMATED, the form K profile optimum 0.08 (LR against zero 4.77, set 0.020..0.150; marginal: 3.89 at 0.010, disclosure 109 (g)); was CALIBRATED at 0.07 (SP.K6b, R250); moved after programme OB's WF-3 review
EST_NAMES |= {'au_ecm_pac_ih', 'au_lambda_ph', 'au_rho_ph', 'au_ecm_pac_x', 'au_x_pac_L1', 'rho_tau_PAYG'}   # au_ecm_pac_ih: dwelling report:13 (ROW IHT, R466: the LR profile with a target trend, 95% set 0.09..0.22); au_lambda_ph / au_rho_ph: dwelling report:204 (REVIEW ROW 4.3, register §1.-1173: "ESTIMATED speeds"); au_ecm_pac_x / au_x_pac_L1: exports report:9 (REVIEW ROW 1.7b, register 1.-1170: ESTIMATED, t 5.33 / -2.74); rho_tau_PAYG: consumption report:27 (ROW SP.F: ESTIMATED, adopted iff |t| >= 1.96, rho t 13.30)
CALIB_NAMES |= {'au_c_w', 'au_alpha_ph_r', 'au_alpha_ph_hd', 'au_rkb_ar_L1', 'au_kappa_ph', 'au_kappa_debt', 'au_kappa_fw'}   # au_ecm_pac_binv: business_inv report:24 (ROW SP.K6b, R250: the top of the AU PAC-consistent interval); au_alpha_ph_r / au_alpha_ph_hd: dwelling report:204 (REVIEW ROW 4.3: "CALIBRATED loadings (long run held)"); au_rkb_ar_L1: financial report:260 (IMPOSED (calibrated, ROW SP.H2aR4, R326, register §1.-985)) and :265 ("the SP.H2aR4 calibration"); au_kappa_ph / _debt / _fw: typed ABS 5232 shares 0.6887 / 0.2016 / 0.5129 at fiscal.m:550 (row NW, R405), not the reference's 1 / 0.3 / 0.5; au_c_w: the wealth weight 0.100, a host-frame estimate at t 0.74, not identified (register, row NW entry: 'weight 0.100 (host-frame estimate, t 0.74, not identified ...)'), not the reference's a_c_w 0.1193
CALIB_NAMES |= {'au_phi_lfp', 'au_alpha_lfp_u'}   # ROW UGID (R508, register §1.-1245, 2026-12-08): the unemployment identity counts the whole participation gap (au_phi_lfp 1, the labour-force accounting); au_alpha_lfp_u -0.075 holds phi*alpha at the reference's product (supply.m); not rejected on history (followups/runs/p2_lfp_law_ols.txt)
DERIVED_NAMES |= {'au_rkb_fisher', 'au_pq_rer', 'au_ces_gamma_l', 'au_theta_nfa', 'au_mnio_xnr'}   # au_rkb_fisher: financial report:159 (= 1 - au_rkb_ar_L1); au_pq_rer: prices report:91 (theta_rer x imposed speed / the reference speed); au_ces_gamma_l: supply report:52 (pinned by the wp1044 §3.1.2 normalisation); au_theta_nfa: financial.m:907 (ROW EM, R471: the accounting dilution au_g_y + au_pi_ss); au_mnio_xnr: exports.m:115 (the IO bridge's mining content of non-farm exports, ROW FS3)
DERIVED_NAMES |= {'au_rp_qm0', 'au_rp_qg0'}   # ROW AMR (register §1.-1246, 2026-12-10): the first-quarter (1993Q2) relative price of imports and of public demand in the IO-bridge consumption-price target, data moments set in prices.m (the DF section)
RESTRICT_NAMES = {'au_s_pi', 'au_x_fx', 'au_rho_wlth', 'au_kappa_ihq', 'au_alpha_fw_i'}   # au_rho_wlth / au_kappa_ihq: fiscal.m:550 (row NW, R405; register: 'no smoother, no flow leg'); au_alpha_fw_i: fiscal.m:551 (row FWV, R406; register: Check X zero EXPECTED); au_s_pi: financial.m:281 (ROW AB2, R470, §1.-1205: ZERO, the leg is removed); au_x_fx: exports.m:48 (REVIEW ROW 1.7a, R434, §1.-1168: the exchange-rate level in the growth law is off)

def fresh():
    o = json.load(open(OBJ)); live = hashlib.sha1(b'blob %d\0' % os.path.getsize(MOD) + open(MOD, 'rb').read()).hexdigest()
    assert o['stamp']['mod_sha1'] == live, f'model object STALE ({o["stamp"]["mod_sha1"][:12]} vs live {live[:12]}): run the export leg'
    return o

ZOU = (0.0, 1.0, -1.0)
NUM = re.compile(r'^[-+]?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?$')
BPRI = ['ESTIMATED-AU', 'DERIVED-FROM-ESTIMATE', 'CALIBRATED', 'RESTRICTION', 'LAUNCH/NORMALISATION']   # block-report lines: the strongest class wins

def word_class(txt, v, expr=False):
    """(class, word) given by the FIRST provenance word of txt, or (None, None). expr: the value is an expression of other parameters,
    so an ESTIMATED word there means 'computed from an estimate', not 'fitted'."""
    m = WORD.search(txt or '')
    if not m:
        ml = re.match(r'^(?:<-\s*)?derived\b', txt or '')   # a lower-case `derived:` OPENING the text is a tag (wages report: `<- derived: 1 - au_w_pac_L1 ...`)
        if not ml: return None, None
        return ('DERIVED-FROM-ESTIMATE' if FROM_EST.search(txt[ml.end():]) and not NOT_ADOPTED.search(txt) else 'LAUNCH/NORMALISATION'), 'derived'
    w, after = m.group(1), txt[m.end():]
    if w == 'RE-DERIVED': return 'DERIVED-FROM-ESTIMATE', w
    if w == 'ESTIMATED': return ('DERIVED-FROM-ESTIMATE' if expr else 'ESTIMATED-AU'), w
    if w == 'IMPOSED': return ('RESTRICTION' if v in ZOU else 'CALIBRATED'), w
    if w == 'DERIVED':
        return ('DERIVED-FROM-ESTIMATE' if FROM_EST.search(after) and not NOT_ADOPTED.search(after) else 'LAUNCH/NORMALISATION'), w
    return 'CALIBRATED', w   # CALIBRATED, HELD, BGP*, LADDER ROW

def read_joint():
    """{param: (rhs, comment-before-[superseded])} from the joint's assignment lines; the LAST assignment wins (Dynare's rule)"""
    out = {}
    for l in open(MOD, errors='replace'):
        m = re.match(r'^([A-Za-z]\w*)\s*=\s*([^;]*);\s*(?://(.*))?$', l.rstrip('\n'))
        if m: out[m.group(1)] = (m.group(2).strip(), (m.group(3) or '').split('[superseded]')[0].strip(' /'))
    return out

def read_vpin():
    """{param: (VERDICT, why)} from Check V's pin; commented ([superseded]) rows are skipped, the last live row wins"""
    out = {}
    if os.path.exists(PVPIN):
        for l in open(PVPIN, errors='replace'):
            m = re.match(r'^(ESTIMATED|IMPOSED|PORTED|DERIVED|MINTED|OPEN)\s+([A-Za-z]\w*)\s*(?:#\s*(.*))?$', l.strip())
            if m: out[m.group(2)] = (m.group(1), (m.group(3) or '').strip())
    return out

def parse_args(argv):
    known = {'--check', '--regenerate', '--write-pin', '--out', '-h', '--help'}
    a = {'check': False, 'regenerate': False, 'write_pin': False, 'out': None, 'help': False}; i = 0
    while i < len(argv):
        x = argv[i]
        if x not in known: return None, f'unknown argument {x!r}'
        if x in ('-h', '--help'): a['help'] = True
        elif x == '--out':
            if i + 1 >= len(argv): return None, '--out needs a directory'
            a['out'] = argv[i + 1]; i += 1
        else: a[x.lstrip('-').replace('-', '_')] = True
        i += 1
    if a['help']: return a, None
    if a['check'] and a['regenerate']: return None, '--check and --regenerate are exclusive'
    if a['write_pin'] and not a['regenerate']: return None, '--write-pin only with --regenerate'
    if a['regenerate'] and a['out']: return None, '--regenerate writes the tracked table; use --out without it for a scratch read'
    if not (a['check'] or a['regenerate'] or a['out']): return None, 'no mode given (nothing written)'
    return a, None

def main(argv):
    a, err = parse_args(argv)
    if a is None:
        print(f'make_provenance_table.py: {err}. Usage: --out DIR | --check [--out DIR] | --regenerate [--write-pin] | --help. NOTHING WRITTEN.', file=sys.stderr)
        return 2
    if a['help']: print(__doc__); return 0
    o = fresh(); cur = [(p['name'], float(p['value'])) for p in o['param']]
    ref = {p['name']: float(p['value']) for p in json.load(open(REF))['param']}
    old = {p['name']: float(p['value']) for p in json.load(open(OLD))['param']} if os.path.exists(OLD) else {}
    tags = {}   # name -> [(report:line, text, printed value)], every value line with text after the value, in file order
    for f in sorted(glob.glob(os.path.join(ROOT, 'auspac', 'blocks', '*_block_report.txt'))):
        for i, l in enumerate(open(f, errors='replace'), 1):
            m = TAG.match(l)
            if m and m.group(3):
                try: pv = float(m.group(2))
                except ValueError: pv = None
                tags.setdefault(m.group(1), []).append((f'{os.path.basename(f)}:{i}', m.group(3).strip(), pv))
    joint, vpin = read_joint(), read_vpin()
    refcomment = {}
    for l in open(REFMOD, errors='replace'):
        m = re.match(r'^\s*([A-Za-z]\w+)\s*=\s*[-+0-9.eE]+\s*;\s*(//.*)?$', l)
        if m and m.group(1) not in refcomment: refcomment[m.group(1)] = (m.group(2) or '').lstrip('/ ').strip()
    refvals = {round(x, 9): k for k, x in ref.items() if x not in ZOU}
    pnames = {n for n, _ in cur}
    res, pending = {}, {}   # name -> [cls, rule, refname]; pending: expression assignments whose estimate content is decided in pass 2
    for n, v in cur:
        t = tags.get(n, []); jrhs, jcom = joint.get(n, ('', ''))
        jexpr = bool(jrhs) and not NUM.match(jrhs.replace(' ', ''))
        refname = next((c for c in (n, n[3:] if n.startswith('au_') else None) if c and c in ref), None)
        cls = rule = ''
        if n.startswith('h_pac_') or 'growth_neutrality_correction' in n: cls, rule = 'MINTED', 'name family'
        elif n in EST_NAMES: cls, rule = 'ESTIMATED-AU', 'N: documented estimate (EST_NAMES; the source is cited at the set)'
        elif n in CALIB_NAMES: cls, rule = 'CALIBRATED', 'N: documented calibrated leg (CALIB_NAMES)'
        elif n in DERIVED_NAMES: cls, rule = 'LAUNCH/NORMALISATION', 'N: documented data moment / derived constant (DERIVED_NAMES)'
        elif n in RESTRICT_NAMES and v in ZOU: cls, rule = 'RESTRICTION', 'N: documented zeroed leg (RESTRICT_NAMES)'
        if not cls:
            c, w = word_class(jcom, v, jexpr)
            if jexpr and c in (None, 'LAUNCH/NORMALISATION', 'DERIVED-FROM-ESTIMATE'):   # an expression: what it READS decides (pass 2), not the comment's word
                cls, rule = 'LAUNCH/NORMALISATION', f'J: joint assigns an expression of parameters ({jrhs[:60]})' + (f'; comment {w}: {jcom[:70]}' if c else ''); pending[n] = jrhs
            elif c: cls, rule = c, f'J: joint comment {w}' + (f' on an expression ({jrhs[:60]})' if jexpr else '') + f': {jcom[:90]}'
        if not cls and t:   # prefer the lines whose printed value is the live value (a report also prints natives and pre-row values);
            # among them the strongest class wins (ESTIMATED-AU > DERIVED-FROM-ESTIMATE > CALIBRATED > RESTRICTION > LAUNCH/NORMALISATION),
            # file order breaking ties: a report reprints shipped values later as `<- production x`, which carries no word
            same = [x for x in t if x[2] is not None and abs(x[2] - v) <= 1e-6 * max(1.0, abs(v))]
            cand = []
            for k, (rep, txt, _) in enumerate(same or t):
                c, w = word_class(txt, v)
                if not c and re.match(r'^\(?\s*t\s*[-+]?\d', txt) and v not in ZOU: c, w = 'ESTIMATED-AU', 'opening t'
                if c: cand.append((BPRI.index(c), k, c, w, rep))
            if cand:
                _, _, c, w, rep = min(cand); cls, rule = c, f'B: block report {w} ({rep}' + ('' if same else ', printed value differs from the live one') + ')'
        if not cls and n in vpin:
            vd, why = vpin[n]
            if vd == 'ESTIMATED': cls = 'ESTIMATED-AU'
            elif vd == 'IMPOSED': cls = 'RESTRICTION' if v in ZOU else 'CALIBRATED'
            elif vd == 'DERIVED': cls = 'DERIVED-FROM-ESTIMATE' if FROM_EST.search(why) and not NOT_ADOPTED.search(why) else 'LAUNCH/NORMALISATION'
            elif vd == 'PORTED' and not (refname and abs(ref[refname] - v) >= 1e-9): cls = 'PORTED'   # a PORTED verdict whose value no longer equals the reference is stale: skipped
            elif vd == 'MINTED': cls = 'MINTED'
            if cls: rule = f'V: provenance_pin.txt {vd}: {why[:90]}'
        if not cls and re.search(r'_launch$|_tar_const$|_norm$|_(lvl0|y0|rp0)$|^au_ldsh_|^au_share_', n): cls, rule = 'LAUNCH/NORMALISATION', 'name family'
        if not cls and refname and abs(ref[refname] - v) < 1e-9: cls, rule = 'PORTED', f'reference value match ({refname})'
        if not cls:   # a block report NAMES a reference parameter (`<- b1_ib`, `production b1_ib`) and the value equals it
            for rep, txt, _ in t:
                named = re.findall(r'^<-\s*(?:production\s+)?([A-Za-z]\w*)', txt) + re.findall(r'\bproduction\s+([A-Za-z]\w*)', txt)
                hit = next((x for x in named if x in ref and abs(ref[x] - v) < 1e-9), None)
                if hit: cls, rule, refname = 'PORTED', f'B: block report names reference {hit}, value equal ({rep})', hit; break
        if not cls and v in ZOU and not re.search(r'_on$', n):
            txts = [jcom] + [x[1] for x in t] + [vpin.get(n, ('', ''))[1]]
            cite = next((x for x in txts if x and RULING.search(x)), None)
            if cite and not any(SWITCHY.search(x) for x in txts if x): cls, rule = 'RESTRICTION', f'exact {v:g} with a ruling cited: {cite[:90]}'
        if not cls and v not in ZOU and round(v, 9) in refvals: cls, rule = 'PORTED-BY-VALUE (unverified)', f'value equals SOME reference value ({refvals[round(v, 9)]}): a renamed port OR a coincidence; the name is not verified'; refname = ''
        if not cls and v in ZOU: cls, rule = 'TYPED/SWITCH', 'exact 0/+-1'
        if not cls: cls, rule = 'UNCLASSIFIED', ''
        if cls == 'RESTRICTION' and re.search(r'_on$', n): cls, rule = 'TYPED/SWITCH', rule + ' -- a switch by name (*_on), not a restriction'
        res[n] = [cls, rule, refname]
    for n, rhs in pending.items():   # pass 2: an ALIAS (`a = b;`) takes b's class; an expression reading an estimate is DERIVED-FROM-ESTIMATE
        if rhs in pnames and rhs != n: res[n][0], res[n][1] = res[rhs][0], f'J: joint aliases it to {rhs} ({res[rhs][0]}: {res[rhs][1][:60]})'; continue
        est = sorted(x for x in set(re.findall(r'\b([A-Za-z]\w*)\b', rhs)) & pnames if res[x][0] in ('ESTIMATED-AU', 'DERIVED-FROM-ESTIMATE'))
        if est and res[n][0] == 'LAUNCH/NORMALISATION': res[n][0], res[n][1] = 'DERIVED-FROM-ESTIMATE', res[n][1] + f'; reads the estimate(s) {", ".join(est)}'
    rows, counts = [], collections.Counter()
    for n, v in cur:
        cls, rule, refname = res[n]
        dd = 'yes' if n in old and abs(old[n] - v) > 1e-12 else ('new' if n not in old else 'no')
        ttxt = ' | '.join(f'{a_}: {b[:110]}' for a_, b, _ in tags.get(n, []))
        if n in joint and joint[n][1]: ttxt = (f'joint: {joint[n][1][:110]}' + (' | ' + ttxt if ttxt else ''))
        refprov = ''
        if cls == 'PORTED' and refname:
            c = refcomment.get(refname, '').lower()
            refprov = 'REF-ESTIMATED' if re.search(r'estimat|ols|nls|t\s*=', c) else 'REF-CALIBRATED' if 'calibr' in c else 'REF-IMPOSED' if re.search(r'impos|typed|fixed', c) else 'REF-UNSTATED'
        counts[cls] += 1
        rows.append((n, repr(v), cls, rule.replace('\t', ' '), dd, refname or '', repr(ref[refname]) if refname else '', refprov, ttxt.replace('\t', ' ')))
    outdir = os.path.abspath(a['out']) if a['out'] else EV
    os.makedirs(outdir, exist_ok=True)
    with open(os.path.join(outdir, 'provenance.tsv'), 'w') as f:
        f.write('# provenance table | model %s | generated from auspac_model_object.json (%s), the joint .mod inline comments, block reports, auspac/aux/provenance_pin.txt (read), auspac/ported/model_object.json, archive/au_pac.mod comments (read-only) | data_dependent = value CHANGED SINCE the L166A object (Oct 2026): a vintage flag that also moves on rulings, never a class\n' % (o['stamp']['mod_sha1'][:12], o['stamp']['generated']))
        f.write('name\tvalue\tclass\trule\tdata_dependent\tref_name\tref_value\tref_provenance\tblock_report_tags\n')
        for r in rows: f.write('\t'.join(r) + '\n')
    ndd = sum(1 for r in rows if r[4] == 'yes'); nunc = counts['UNCLASSIFIED']
    line = ' | '.join(f'{k} {counts[k]}' for k in ('ESTIMATED-AU', 'DERIVED-FROM-ESTIMATE', 'PORTED', 'PORTED-BY-VALUE (unverified)', 'CALIBRATED', 'RESTRICTION', 'LAUNCH/NORMALISATION', 'MINTED', 'TYPED/SWITCH', 'UNCLASSIFIED'))
    pinned = int(re.search(r'UNCLASSIFIED\s*=\s*(\d+)', open(PIN).read()).group(1)) if os.path.exists(PIN) else None
    if a['check']:
        ok = pinned is not None and nunc <= pinned
        print(f'CHECK PV-TAB (provenance table): {"PASS" if ok else "FAIL"} -- {len(rows)} parameters: {line}; changed since L166A {ndd} (a vintage flag, not a class; audit control 109); UNCLASSIFIED pin {pinned}' + (f'; table written to {outdir} only' if a['out'] else ''))
        return 0 if ok else 1
    print(f'provenance table -> {os.path.join(outdir, "provenance.tsv")}: {len(rows)} parameters -> {line}; changed since L166A {ndd} ({sum(1 for r in rows if r[4]=="new")} new since L166A)')
    print('ESTIMATED-AU:', [r[0] for r in rows if r[2] == 'ESTIMATED-AU'])
    print('UNCLASSIFIED:', [r[0] for r in rows if r[2] == 'UNCLASSIFIED'][:60])
    if a['write_pin']:
        if pinned is not None and nunc > pinned:
            print(f'PIN NOT WRITTEN: UNCLASSIFIED {nunc} > pinned {pinned}; the pin is shrink-only -- classify the new names (or extend a rule) instead', file=sys.stderr); return 1
        with open(PIN, 'w') as f:
            f.write('# provenance_table_pin.txt -- ROW DB2.1 (Check PV-TAB): the number of joint parameters make_provenance_table.py cannot classify.\n# PIN-CLASS: ADJUDICATED\n# PIN-CLASS-WHY: the count changes only when the classification rules change, which no run writes; shrink-only\n# SHRINK-ONLY ratchet: a new unclassifiable parameter must be classified (or the rule extended) before it lands. Edit only with the row.\n')
            f.write(f'UNCLASSIFIED = {nunc}\n')
        print(f'pin written: UNCLASSIFIED = {nunc} (was {pinned})')
    return 0
if __name__ == '__main__': sys.exit(main(sys.argv[1:]))
