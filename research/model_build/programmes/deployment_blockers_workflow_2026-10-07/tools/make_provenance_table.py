#!/usr/bin/env python3
"""make_provenance_table.py -- ROW DB2.1: the PARAMETER PROVENANCE TABLE of the dd-form model (785 joint parameters), MATLAB-free.

For every parameter of auspac/aux/auspac_model_object.json (freshness asserted against the live joint .mod): name, live value, CLASS,
and the evidence for the class. Classes, decided in this priority order (the first rule that fires wins; the rule is recorded):
  MINTED            h_pac_* belief loadings and pac_*_growth_neutrality_correction: the mint machinery's output (WALL 5/5b)
  ESTIMATED-AU      a block report tags it `<- ESTIMATED (ROW ..., t x)`: an Australian estimate adopted under R89 (t and row kept);
                    or (after the LAUNCH rule) its value MOVED with the data vintage without a tag line: an estimator or a data-derived
                    coefficient (the block report is the pointer; the rule column says which of the two routes fired)
  CALIBRATED        a block report tags it `<- CALIBRATED` / `<- IMPOSED` / `<- BGP*` / `<- LADDER ROW`, or its name is a documented
                    calibration (the register's calibrated legs: price demand leg, UIP loading, capital-gain smoother, Taylor slack
                    weight, consumption real-rate term); the tag text is the pointer
  LAUNCH/NORMALISATION  a block report tags it `<- DERIVED`, or its name is a launch / target-constant / normalisation / share constant
                    (*_launch, *_tar_const, *_norm, *_lvl0/_y0/_rp0, au_ldsh_*, au_share_*), re-computed from the data at every
                    vintage (the look-ahead audit's data-dependent set)
  PORTED            its value equals the frozen reference's value for the same name (with the `au_` prefix stripped) to 1e-9, or a
                    block report tags it `<- production <name>`, 
  PORTED-BY-VALUE (unverified)  after every rule above, its value equals SOME reference value under another name: the audit's
                    'renamed ports' OR a coincidence; the matched reference name is a hint, not provenance (the fresh-reader test of DB6.1 found
                    coincidences such as a tax residual matching a debt parameter); the reference's own inline comment on that name is read (read-only)
                    and summarised as REF-ESTIMATED / REF-CALIBRATED / REF-IMPOSED / REF-UNSTATED
  TYPED/SWITCH      exactly 0 or +/-1 and nothing above claimed it (switches, imposed zeros, unit loadings)
  UNCLASSIFIED      nothing above fired: the count is a shrink-only ratchet (auspac/aux/provenance_table_pin.txt, Check PV-TAB)
Each row also carries DATA-DEPENDENT = yes if the value moved between the L166A object (evidence/db2/model_object_L166A_02da9792.json)
and the live one (E2_LOOKAHEAD_AUDIT.md §4's method; its 109 is the control).
Writes evidence/db2/provenance.tsv and prints the class counts.   --check: compare counts with the pin and exit 1 on growth.
"""
import os, sys, re, glob, json, hashlib, collections
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.abspath(os.path.join(HERE, '..', '..', '..', '..', '..'))
EV = os.path.join(HERE, '..', 'evidence', 'db2'); PIN = os.path.join(ROOT, 'auspac', 'aux', 'provenance_table_pin.txt')   # NOT provenance_pin.txt, which is Check V's own adjudication pin
OBJ = os.path.join(ROOT, 'auspac', 'aux', 'auspac_model_object.json'); REF = os.path.join(ROOT, 'auspac', 'ported', 'model_object.json')
OLD = os.path.join(EV, 'model_object_L166A_02da9792.json'); MOD = os.path.join(ROOT, 'auspac', 'model', 'consumption_joint.mod')
REFMOD = os.path.join(ROOT, 'archive', 'au_pac.mod')
TAG = re.compile(r'^\s*([A-Za-z]\w+)\s*=\s*([-+0-9.eE]+)\s*(?:<-\s*(.*)|((?:ESTIMATED|CALIBRATED|IMPOSED)\b.*))$')   # ROW SP.H2b2 (register §1.-927): also a provenance word right after the value, no arrow (prices.m STAGE 1's tagged lines)
EST_NAMES = {'au_x_do', 'au_gn_rho', 'au_s_mom', 'au_xag_a', 'au_ecm_xag', 'au_pq_c0', 'au_hh_kl', 'au_hh_kd', 'au_sp_rho'}   # ROW UF (R478, register §1.-1210): au_sp_rho, the risk premium's AR(1), OLS on the premium's history (apply_review_rows.m, the root block)   # ROW HH3 (R458, register §1.-1194): the two effective-rate speeds are OLS estimates on the household account (close_out_2026-11-13/tools/a3/hh_rate_speed.py, evidence/a3/hh/stage2/HH_RATE_SPEED.txt; long run one imposed)   # ROW WP3 (R423/R424, register §1.-1156): the markup level of the VA price target, the OLS constant with the unit vector imposed (prices.m); provenance_pin.txt ESTIMATED   # ROW FS3 (R414, register §1.-1136): the farm export host's speeds, OLS in exports.m (t 4.12, 2.66)   # ROW RX1 (R409/R411, register §1.-1131/-1133): the RBA momentum coefficient, OLS in financial.m (NW t 2.83); provenance_pin.txt ESTIMATED
DERIVED_NAMES = {'au_dis_tax_np', 'au_xd_lvl', 'au_km_tgap_c', 'au_xag_const', 'au_mnio_xag', 'w_iad_xres', 'w_iad_xag', 'w_iad_xnr', 'au_tlsp_cnr', 'au_tlsp_crent', 'au_cyx_y1', 'au_cyx_y2', 'au_cyx_p1', 'au_cyx_p2', 'au_ags_cx', 'au_hh_sc', 'au_hh_sih', 'au_hh_sdiv', 'au_hh_simp', 'au_hh_sdw', 'au_hh_dl', 'au_hh_dd', 'au_hh_nla0', 'au_hh_ifa0', 'au_hh_ha0'}   # ROW HH3 (R458, register §1.-1194): the household account's income shares and balance-sheet ratios are data moments (ABS 5206 Table 20, 5232 Tables 33 to 35; latest eight quarters / 2026Q2), written by close_out_2026-11-13/tools/a3/apply_HH3L.py   # ROW IS7 (R416, register §1.-1143): consumption's product-tax content split at the rent line, computed by data/build_io_bridge.m from ABS 5209 Table 4 + the domestic chain (Check V pin DERIVED)   # ROW IS8 (register §1.-1141): the import-demand index's export-leg split, derived in imports.mod from the IO bridge's within-leg shares and contents (Check V pin DERIVED)   # ROW CO2 (register §1.-1174): the income-expectation coefficients au_cyx_y1/y2/p1/p2 are computed from the joint's own income-leg coefficients (apply_review_rows.m: w*(d0-d1)-h_y, -d0*w, d0*(1-w)+d1*w, -d0*(1-w)), no estimate; ROW CO7 (register §1.-1174): au_ags_cx is Check IOA's alpha_xag, the farm VA content of farm exports from the ABS input-output table via data/build_io_division_rows.m   # ROW FS3 (R414, register §1.-1136): the farm export target's share level (range mean of log(X_AG/Q_AG)) and the IO bridge's mining content of farm exports, re-computed from the data
CALIB_NAMES = {'au_yp_rho', 'au_rkb_i10y', 'au_ga_theta', 'au_ga_rho', 'au_ga_sh', 'au_ecm_pac_mining', 'au_w_ag_x', 'au_fw_ve', 'au_fw_vb', 'au_pq_hat_y', 'au_s_uip', 'au_rkb_cg_smooth', 'au_taylor_u_r', 'au_c_tw_i', 'au_c_tw_i_live', 'alpha_c_r', 'au_s_nfa', 'au_ecm_pac_consumption', 'b3_c', 'au_ags_d', 'au_hh_gn', 'au_hh_gi', 'au_hh_gh', 'au_hh_ssup', 'au_hh_g', 'au_hh_dep', 'au_em_b', 'au_c_nfa', 'au_ru_k', 'au_pcib_theta', 'au_pd_theta', 'au_wd_theta'}   # ROW UF (R479, register §1.-1210): AU_S_BAR's commodity, private-demand and world-demand legs, CALIBRATED on R0's own internal balance (stages/S11.md)   # ROW EU (R475, register §1.-1208): au_ru_k, the gap law's UIP loading at 1.0 of the discounted expected sum, is DERIVED from the ruled speed and the reference's discount, imposed and disclosed (line 94)   # ROW EM (R471, register §1.-1206): EMMA's spread-change coefficient and the NFA loading of the private-net-worth aggregate (the household stocks' 0.0095 at the GDP scale) are CALIBRATED and disclosed (line 93)   # ROW HH3 (R458, register §1.-1194): the three stock propensities (the wealth sensitivity before the row), the contribution share (the statutory rate), trend nominal growth and housing depreciation are CALIBRATED and disclosed (line 87)   # ROW CO7 (register §1.-1174): au_ags_d, the farm stock's run-down speed, is CALIBRATED at 0.480509 (diagonal-weight fit with omega=1 imposed, weakly identified, 0.48 to 0.81 by procedure; programme CO LOG stage B)   # ROW FWV (R406, register §1.-1126): the financial-wealth revaluation loadings are CALIBRATED on ABS 5232 / APRA shares   # R380 (register §1.-1079/-1082): b3_c CALIBRATED at 0.08 inside the IV estimate   # ROW SP.D4 (R223): the consumption EC is CALIBRATED at 0.12   # ROW RI.J (register §1.-801): the NFA loading is CALIBRATED; its block report prints the tag in prose, not as a '<- TAG' line   # REVIEW ROWS XP, 1.5, 1.6 (register §1.-1169): au_xd_lvl and au_km_tgap_c are level constants derived in prices.m / mining.m; the mining flow speed is HELD at 0.03 and the farm export-price weight is 0.70, both calibrated and disclosed

def fresh():
    o = json.load(open(OBJ)); live = hashlib.sha1(b'blob %d\0' % os.path.getsize(MOD) + open(MOD, 'rb').read()).hexdigest()
    assert o['stamp']['mod_sha1'] == live, f'model object STALE ({o["stamp"]["mod_sha1"][:12]} vs live {live[:12]}): run the export leg'
    return o

def main(argv):
    o = fresh(); cur = [(p['name'], float(p['value'])) for p in o['param']]
    ref = {p['name']: float(p['value']) for p in json.load(open(REF))['param']}
    old = {p['name']: float(p['value']) for p in json.load(open(OLD))['param']} if os.path.exists(OLD) else {}
    tags = {}
    for f in sorted(glob.glob(os.path.join(ROOT, 'auspac', 'blocks', '*_block_report.txt'))):
        for l in open(f, errors='replace'):
            m = TAG.match(l)
            if m: tags.setdefault(m.group(1), []).append((os.path.basename(f), (m.group(3) or m.group(4)).strip()))
    refcomment = {}
    for l in open(REFMOD, errors='replace'):
        m = re.match(r'^\s*([A-Za-z]\w+)\s*=\s*[-+0-9.eE]+\s*;\s*(//.*)?$', l)
        if m and m.group(1) not in refcomment: refcomment[m.group(1)] = (m.group(2) or '').lstrip('/ ').strip()
    refvals = {round(x, 9): k for k, x in ref.items() if x not in (0.0, 1.0, -1.0)}
    rows, counts = [], collections.Counter()
    for n, v in cur:
        dd = 'yes' if n in old and abs(old[n] - v) > 1e-12 else ('new' if n not in old else 'no')
        t = tags.get(n, []); ttxt = ' | '.join(f'{a}: {b[:110]}' for a, b in t)
        refname = next((c for c in (n, n[3:] if n.startswith('au_') else None) if c and c in ref), None)
        cls = rule = ''
        if n.startswith('h_pac_') or 'growth_neutrality_correction' in n: cls, rule = 'MINTED', 'name family'
        elif any('ESTIMATED' in b for _, b in t): cls, rule = 'ESTIMATED-AU', 'block report tag'
        elif n in EST_NAMES: cls, rule = 'ESTIMATED-AU', 'documented estimate (Check V pin ESTIMATED; the block-report tag is owed)'
        elif any(b.startswith('RE-DERIVED') for _, b in t): cls, rule = 'ESTIMATED-AU', 'block report RE-DERIVED tag: the estimate\'s long-run response held under a calibrated smoothing (R384)'
        elif any(re.match(r'(CALIBRATED|IMPOSED|BGP|LADDER ROW)', b) for _, b in t) or n in CALIB_NAMES: cls, rule = 'CALIBRATED', 'block report tag' if t else 'documented calibrated leg'
        elif any(b.startswith(('DERIVED', 'derived')) for _, b in t) or n in DERIVED_NAMES or re.search(r'_launch$|_tar_const$|_norm$|_(lvl0|y0|rp0)$|^au_ldsh_|^au_share_', n): cls, rule = 'LAUNCH/NORMALISATION', 'block report DERIVED tag' if t else 'name family'
        elif (refname and abs(ref[refname] - v) < 1e-9) or any(b.startswith('production') for _, b in t): cls, rule = 'PORTED', f'reference value match ({refname})' if refname else 'block report production tag'
        elif dd == 'yes' and not re.search(r'_const$|_launch$|_norm$|0$|^au_ldsh_|^au_share_', n): cls, rule = 'ESTIMATED-AU', 'vintage diff: moved with the data, no R89 tag line (an estimator or a data-derived coefficient; see the block report)'
        elif v not in (0.0, 1.0, -1.0) and round(v, 9) in refvals: cls, rule = 'PORTED-BY-VALUE (unverified)', f'value equals SOME reference value ({refvals[round(v, 9)]}): a renamed port OR a coincidence; the name is not verified'; refname = ''
        elif v in (0.0, 1.0, -1.0): cls, rule = 'TYPED/SWITCH', 'exact 0/+-1'
        else: cls, rule = 'UNCLASSIFIED', ''
        refprov = ''
        if cls == 'PORTED' and refname:
            c = refcomment.get(refname, '').lower()
            refprov = 'REF-ESTIMATED' if re.search(r'estimat|ols|nls|t\s*=', c) else 'REF-CALIBRATED' if 'calibr' in c else 'REF-IMPOSED' if re.search(r'impos|typed|fixed', c) else 'REF-UNSTATED'
        counts[cls] += 1
        rows.append((n, repr(v), cls, rule, dd, refname or '', repr(ref[refname]) if refname else '', refprov, ttxt))
    os.makedirs(EV, exist_ok=True)
    with open(os.path.join(EV, 'provenance.tsv'), 'w') as f:
        f.write('# provenance table | model %s | generated from auspac_model_object.json (%s), block reports, auspac/ported/model_object.json, archive/au_pac.mod comments (read-only)\n' % (o['stamp']['mod_sha1'][:12], o['stamp']['generated']))
        f.write('name\tvalue\tclass\trule\tdata_dependent\tref_name\tref_value\tref_provenance\tblock_report_tags\n')
        for r in rows: f.write('\t'.join(r) + '\n')
    ndd = sum(1 for r in rows if r[4] == 'yes'); nunc = counts['UNCLASSIFIED']
    line = ' | '.join(f'{k} {counts[k]}' for k in ('ESTIMATED-AU', 'PORTED', 'PORTED-BY-VALUE (unverified)', 'CALIBRATED', 'LAUNCH/NORMALISATION', 'MINTED', 'TYPED/SWITCH', 'UNCLASSIFIED'))
    if '--check' in argv:
        pinned = int(re.search(r'UNCLASSIFIED\s*=\s*(\d+)', open(PIN).read()).group(1)) if os.path.exists(PIN) else None
        ok = pinned is not None and nunc <= pinned
        print(f'CHECK PV-TAB (provenance table): {"PASS" if ok else "FAIL"} -- {len(rows)} parameters: {line}; data-dependent {ndd} (audit control 109); UNCLASSIFIED pin {pinned}')
        return 0 if ok else 1
    with open(PIN, 'w') as f:
        f.write('# provenance_table_pin.txt -- ROW DB2.1 (Check PV-TAB): the number of joint parameters make_provenance_table.py cannot classify.\n# PIN-CLASS: ADJUDICATED\n# PIN-CLASS-WHY: the count changes only when the classification rules change, which no run writes; shrink-only\n# SHRINK-ONLY ratchet: a new unclassifiable parameter must be classified (or the rule extended) before it lands. Edit only with the row.\n')
        f.write(f'UNCLASSIFIED = {nunc}\n')
    print(f'provenance table: {len(rows)} parameters -> {line}; data-dependent {ndd} (audit control 109; {sum(1 for r in rows if r[4]=="new")} new since L166A)')
    print('ESTIMATED-AU:', [r[0] for r in rows if r[2] == 'ESTIMATED-AU'])
    print('UNCLASSIFIED:', [r[0] for r in rows if r[2] == 'UNCLASSIFIED'][:60])
    return 0
if __name__ == '__main__': sys.exit(main(sys.argv[1:]))
