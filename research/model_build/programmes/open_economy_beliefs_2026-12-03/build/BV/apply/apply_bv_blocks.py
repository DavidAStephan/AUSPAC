#!/usr/bin/env python3
"""apply_bv_blocks.py -- row BV2 (programme OB, register 1.-1238; specs/BV_SPEC.md section 10): the BLOCK side of adopting a re-estimated
belief core. Usage:  python3 apply_bv_blocks.py --root <tree> --set <A|B> [--ev <evidence>]   |   --check

Run AFTER apply_bv_generator.py and make_belief_core.py on the same tree (the blocks then compile the regenerated core). Edits:
  * the five bc_ok asserts (consumption.m, dwelling.m, business_inv.m, employment.m, prices.m) compare the generated core with the value the
    generator EMITTED -- belief_core_est.json's estimate where adopted, else the reference's (new helper auspac/blocks/belief_core_source.m) --
    not with the reference alone (which would now abort every block);
  * consumption.m's belmap: the offline copy `bel` is re-bound to the same source before it is compared;
  * financial.mod: the AU_PV_I and AU_PV_I_UIP equations re-typed from evidence/BV_literals_<set>.json (12 decimals, the record's layout and
    bridges; the AU_PI_US_GAP loading of AU_PV_I_UIP stays ROW MC2's closed form -0.180501838070, which the core does not move);
  * financial.m: r31_coef and r32_coef re-typed from the same values; C5 RE-POINTED to auspac/blocks/belief_literals.json (written here) with
    archive/au_pac.mod's literal kept as a PRINTED comparator; r32_coef asserted against the same file; the C7 anchor follows r31_coef(1);
    the two report fprintfs print r31_coef(8) instead of the typed 0.206162049959.
  * business_inv.m:56, the belief user-cost literal (the AUSPAC_RKBB fallback 0.0442): ONLY when bv_pv.m returned K-RKBB REDERIVE (the set
    moves AU_PV_I's weight on AU_I_GAP(-1) outside [0.1521, 0.2371]) -- the PROVISIONAL DECISION of 2026-12-03: a derived constant follows its
    source, so the set's 'rkbb_ship' (ROW 2.2's derivation on the new w, 4 decimals) is typed; apply_bv_review_rows.py types the same value
    as rkbb_ship. K-RKBB PASS keeps 0.0442 (the house tolerance).
Creates auspac/blocks/belief_core_source.m and auspac/blocks/belief_literals.json. REFUSES a set whose BV_literals_<set>.json did not pass
K-PV, whose K-RKBB is FAIL (the re-derived literal would itself miss a 10 % wall), or whose spectral radius is not below 1 (the only automatic
system wall, BV_SPEC section 7)."""
import datetime, hashlib, json, os, re, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'lib'))
import bv_lib as L
import bv_apply

NAME = 'apply_bv_blocks'
MARKER = 'ROW BV2'
BL = os.path.join('auspac', 'blocks')
FM = os.path.join(BL, 'financial.m')
FMOD = os.path.join(BL, 'financial.mod')
CONS = os.path.join(BL, 'consumption.m')

BC5 = ("bc_ok = abs(pval('bc_a1_i') - pprod('a1_i')) < 1e-12 ...\n"
       "     && abs(pval('bc_beta_u_belief') - pprod('beta_u_belief')) < 1e-12 ...\n"
       "     && abs(pval('bc_lambda_q') - pprod('lambda_q')) < 1e-12 ...\n"
       "     && abs(pval('bc_kappa_pi_belief') - pprod('kappa_pi_belief')) < 1e-12 ...\n"
       "     && abs(pval('bc_okun_map') - pprod('okun_coeff')*(pprod('w_okun_m')+pprod('w_okun_nm')+pprod('w_okun_nmk'))*100) < 1e-12")
BC_SHORT = BC5 + ";\n"
BC_LONG = (BC5 + " ...\n"
           "     && abs(pval('bc_w_qn_m')   - pprod('w_qn_m'))   < 1e-12 ...\n"
           "     && abs(pval('bc_w_qn_nm')  - pprod('w_qn_nm'))  < 1e-12 ...\n"
           "     && abs(pval('bc_w_qn_ag')  - pprod('w_qn_ag'))  < 1e-12 ...\n"
           "     && abs(pval('bc_w_qn_nmk') - pprod('w_qn_nmk')) < 1e-12 ...\n"
           "     && abs(pval('bc_w_qn_dw')  - pprod('w_qn_dw'))  < 1e-12;\n")
BC_FILES = [('consumption.m', BC_LONG), ('dwelling.m', BC_LONG), ('business_inv.m', BC_SHORT), ('employment.m', BC_SHORT), ('prices.m', BC_SHORT)]
BC_PRE = ("bcsrc = belief_core_source(pprod);   % ROW BV2 (programme OB, register 1.-1238): the value make_belief_core.py EMITTED "
          "(belief_core_est.json's estimate where adopted, else the reference's)\n")

A_BELMAP = "belmap = {'lambda_q','bc_lambda_q'; 'sigma_q','bc_sigma_q'; 'a1_i','bc_a1_i'; 'a2_i','bc_a2_i'; ...\n"
N_BELMAP = ("% ROW BV2 (programme OB, register 1.-1238): `bel` is re-bound to the values make_belief_core.py emitted (bcsrc, above), so belmap compares\n"
            "% the compiled core with what was generated -- belief_core_est.json's estimate where one was adopted, else the reference's.\n"
            "for bvk = {'lambda_q','sigma_q','a1_i','a2_i','alpha_i_belief','beta_u_belief','lambda_pi_belief','kappa_pi_belief','rho_u_gap'}, "
            "bel.(bvk{1}) = bcsrc(bvk{1}); end\n"
            "bel.au_okun_map = bcsrc('okun_coeff') * (bcsrc('w_okun_m') + bcsrc('w_okun_nm') + bcsrc('w_okun_nmk')) * 100;\n") + A_BELMAP

A_PVI = ('  AU_PV_I = +0.184840183326*AU_BS_G_GAP(-1)\n          + 0.002967893292*(AU_BS_S_GAP(-1)/100)\n'
         '          - 0.024559316990*(AU_BS_S_GAP_LAG(-1)/100)\n          + 1.314594692433*AU_BS_YHAT_NM(-1)\n'
         '          + 0.035919672713*AU_BS_QM_GAP(-1)\n          + 0.040829900866*AU_BS_YHAT_NMK_GAP(-1)\n'
         '          + 0.106713367904*AU_BS_YHAT_DW_GAP(-1)\n          + 0.206162049959*AU_BS_I_GAP(-1)\n'
         '          + 0.019305785109*AU_BS_PI_GAP(-1)\n          - 4.589843851045*(AU_BS_U_GAP(-1)/100)\n'
         '          + 0.125890785884*(AU_BS_YHAT_US(-1)/100)\n          + 1.000000000000*(AU_IBAR(-1) - au_iss_dom)\n'
         '          + 0.000461181849*(AU_PI_M(-1) - au_pi_ss)\n          + 0.000143220683*(100*AU_DPCOM(-1));\n')
A_UIP = ('  AU_PV_I_UIP = -0.080000000000*(AU_I_US - AU_IBAR_US)\n              + 0.253693928187*AU_BS_G_GAP(-1)\n'
         '              + 0.010729372277*(AU_BS_S_GAP(-1)/100)\n              - 0.038491623043*(AU_BS_S_GAP_LAG(-1)/100)\n'
         '              + 2.049440936593*AU_BS_YHAT_NM(-1)\n              + 0.055964094429*AU_BS_QM_GAP(-1)\n'
         '              + 0.068317768005*AU_BS_YHAT_NMK_GAP(-1)\n              + 0.114143322430*AU_BS_YHAT_DW_GAP(-1)\n'
         '              + 0.432276770508*AU_BS_I_GAP(-1)\n              + 0.034114627263*AU_BS_PI_GAP(-1)\n'
         '              - 7.892865301408*(AU_BS_U_GAP(-1)/100)\n              - 0.042706705601*(AU_BS_YHAT_US(-1)/100)\n'
         '              - 0.180501838070*AU_PI_US_GAP(-1)\n              + 0.000762089630*(AU_PI_M(-1) - au_pi_ss)\n'
         '              + 0.000232911872*(100*AU_DPCOM(-1));\n')
MOD_EXPR = {'AU_BS_G_GAP': 'AU_BS_G_GAP(-1)', 'AU_BS_S_GAP': '(AU_BS_S_GAP(-1)/100)', 'AU_BS_S_GAP_LAG': '(AU_BS_S_GAP_LAG(-1)/100)',
            'AU_BS_YHAT_NM': 'AU_BS_YHAT_NM(-1)', 'AU_BS_QM_GAP': 'AU_BS_QM_GAP(-1)', 'AU_BS_YHAT_NMK_GAP': 'AU_BS_YHAT_NMK_GAP(-1)',
            'AU_BS_YHAT_DW_GAP': 'AU_BS_YHAT_DW_GAP(-1)', 'AU_I_GAP': 'AU_BS_I_GAP(-1)', 'AU_BS_PI_GAP': 'AU_BS_PI_GAP(-1)',
            'AU_BS_U_GAP': '(AU_BS_U_GAP(-1)/100)', 'AU_BS_YHAT_US': '(AU_BS_YHAT_US(-1)/100)', 'AU_IBAR': '(AU_IBAR(-1) - au_iss_dom)',
            'AU_PI_US_GAP': 'AU_PI_US_GAP(-1)', 'AU_PI_M': '(AU_PI_M(-1) - au_pi_ss)', 'AU_DPCOM': '(100*AU_DPCOM(-1))'}
A_RKBB = "rkbb_env = getenv('AUSPAC_RKBB'); if isempty(rkbb_env), rkbb_env = '0.0442'; end\n"   # business_inv.m:56 (owned; edited on REDERIVE only)
MC2_PIUS = -0.180501838070          # ROW MC2's closed form at au_alpha_i_us 1.5 (financial.m asserts it); the core does not move it

A_R31 = ('r31_coef   = [ +0.184840183326; +0.002967893292; -0.024559316990; +1.314594692433; +0.035919672713; ...\n'
         '               +0.040829900866; +0.106713367904; +0.206162049959; +0.019305785109; -4.589843851045; ...\n'
         '               +0.125890785884; +1.000000000000; +0.000461181849; +0.000143220683];\n')
A_R32 = ('r32_coef   = [ +0.253693928187; +0.010729372277; -0.038491623043; +2.049440936593; +0.055964094429; ...\n'
         '               +0.068317768005; +0.114143322430; +0.432276770508; +0.034114627263; -7.892865301408; ...\n'
         '              -0.042706705601; -0.180501838070; +0.000762089630; +0.000232911872];')
R32_TAIL = ("   % ROW MC2 (register 1.-1222): the AU_PI_US_GAP loading re-derived on au_alpha_i_us 1.5, -0.08*alpha*(1/(1-0.92*lambda_pi_us)-1); "
            "[superseded] -0.060167279357 at the ported 0.5 (asserted below)\n")
A_C5 = ("assert(r31_c5worst < 1e-12, 'financial ROW 3.1 (C5): the 14 coefficients differ from au_pac.mod''s pv_i literal, worst |diff| %.3e', r31_c5worst);\n"
        "fprintf('financial ROW 3.1 (C5): 14 coefficients match archive/au_pac.mod:2825''s pv_i literal to %.3e (TEXT-PARSE substitution -- Phi is not in model_object.json)\\n', r31_c5worst);\n")
N_C5 = ("% ROW BV2 (programme OB, register 1.-1238): C5 RE-POINTED. The 14 coefficients are the belief-companion literal re-derived on the re-estimated\n"
        "% core (research/model_build/programmes/open_economy_beliefs_2026-12-03/build/BV/probes/bv_pv.m), typed above and written beside this file\n"
        "% as belief_literals.json; the assert is against that file. archive/au_pac.mod's pv_i literal (the reference core) is a PRINTED comparator\n"
        "% and is expected to differ wherever the core was re-estimated. [superseded] assert(r31_c5worst < 1e-12, ...) against the archived literal.\n"
        "bv2_lit = jsondecode(fileread(fullfile(fileparts(mfilename('fullpath')), 'belief_literals.json')));\n"
        "bv2_c5 = max(abs(r31_coef(:) - bv2_lit.r31_coef(:)));\n"
        "assert(numel(bv2_lit.r31_coef) == 14 && bv2_c5 < 1e-12, 'financial ROW BV2 (C5): r31_coef differs from belief_literals.json (set %s), worst |diff| %.3e', bv2_lit.set, bv2_c5);\n"
        "fprintf('financial ROW BV2 (C5): 14 coefficients match belief_literals.json (set %s) to %.3e; the archived reference literal differs by up to %.3e (comparator, not asserted)\\n', bv2_lit.set, bv2_c5, r31_c5worst);\n")
A_C7 = "r31_start = strfind(r31_own, 'AU_PV_I = +0.184840183326');\n"
N_C7 = "r31_start = strfind(r31_own, sprintf('AU_PV_I = %+.12f', r31_coef(1)));   % ROW BV2: the anchor follows the typed table\n"
A_C7U = "r32_start = strfind(r32_own, 'AU_PV_I_UIP = -0.080000000000');\n"      # asserted, NOT edited: -0.08 is the rule weight 1 - 0.92
A_F1 = "fprintf(fid, '  the SAME regressor (AU_I_GAP(-1)) is now +0.206162049959, PORTED not derived.\\n');\n"
N_F1 = ("fprintf(fid, '  the SAME regressor (AU_I_GAP(-1)) is now %+.12f, re-derived on the belief core (ROW BV2, belief_literals.json).\\n', "
        "r31_coef(8));\n")
A_F2 = "fprintf(fid, '  AU_PV_I''s own PORTED coefficient +0.206162049959 on AU_I_GAP(-1)]. Divergence here is a\\n');\n"
N_F2 = "fprintf(fid, '  AU_PV_I''s own coefficient %+.12f (ROW BV2) on AU_I_GAP(-1)]. Divergence here is a\\n', r31_coef(8));\n"

SOURCE_M = r"""function f = belief_core_source(pprod)
% belief_core_source -- ROW BV2 (programme OB, register 1.-1238; research/model_build/programmes/open_economy_beliefs_2026-12-03/specs/BV_SPEC.md).
% Returns @(nm) the value auspac/aux/make_belief_core.py EMITTED for the reference name nm: the dd-frame estimate in belief_core_est.json (beside
% this file) where one was adopted, else the compiled reference's value pprod(nm). The bc_ok asserts of consumption.m, dwelling.m, business_inv.m,
% employment.m and prices.m and consumption.m's belmap compare the compiled core with THIS, so a generated file that stops being regenerated
% still fails them. Never a default: an estimate file that does not parse, or names a value twice, is an ERROR.
est = containers.Map('KeyType', 'char', 'ValueType', 'double');
p = fullfile(fileparts(mfilename('fullpath')), 'belief_core_est.json');
if isfile(p)
    J = jsondecode(fileread(p));
    assert(isfield(J, 'estimates'), 'belief_core_source: %s carries no estimates list', p);
    E = J.estimates;
    if iscell(E), E = [E{:}]; end
    for k = 1:numel(E)
        assert(~isKey(est, E(k).name), 'belief_core_source: %s is estimated twice in %s', E(k).name, p);
        est(E(k).name) = E(k).value;
    end
end
f = @(nm) local_value(nm, est, pprod);
end

function v = local_value(nm, est, pprod)
if isKey(est, nm)
    v = est(nm);
else
    v = pprod(nm);
end
end
"""


def pvi_block(c):
    ks = L.R31_KEYS
    s = '  AU_PV_I = %+.12f*%s\n' % (c[ks[0]], MOD_EXPR[ks[0]])
    for j, k in enumerate(ks[1:]):
        s += '          %s %.12f*%s%s\n' % ('-' if c[k] < 0 else '+', abs(c[k]), MOD_EXPR[k], ';' if j == len(ks) - 2 else '')
    return s


def uip_block(c):
    ks = L.R32_KEYS
    s = '  AU_PV_I_UIP = -0.080000000000*(AU_I_US - AU_IBAR_US)\n'
    for j, k in enumerate(ks):
        s += '              %s %.12f*%s%s\n' % ('-' if c[k] < 0 else '+', abs(c[k]), MOD_EXPR[k], ';' if j == len(ks) - 1 else '')
    return s


def coef_table(name, c, keys, tail='\n'):
    v = ['%+.12f' % c[k] for k in keys]
    return ('%s   = [ %s; ...\n               %s; ...\n               %s];%s'
            % (name, '; '.join(v[0:5]), '; '.join(v[5:10]), '; '.join(v[10:14]), tail))


def parse_mod_block(txt, keys):
    nums = re.findall(r'([+-]) ?(\d+\.\d{12})\*', txt)
    return {k: float(n) * (-1 if s == '-' else 1) for k, (s, n) in zip(keys, nums)}


def selftest(root):
    """The writers reproduce the record's financial.mod blocks from the record's own values (a formatter null)."""
    c31 = parse_mod_block(A_PVI, L.R31_KEYS)
    c32 = parse_mod_block(A_UIP.split('\n', 1)[1], L.R32_KEYS)
    ok = pvi_block(c31) == A_PVI and uip_block(c32) == A_UIP and len(c31) == 14 and len(c32) == 14
    ok = ok and coef_table('r31_coef', c31, L.R31_KEYS) == A_R31
    return ok


def anchors(root=None):
    a = [(os.path.join(BL, f), BC) for f, BC in BC_FILES] + [(os.path.join(BL, 'business_inv.m'), A_RKBB)]
    a += [(CONS, A_BELMAP), (FMOD, A_PVI), (FMOD, A_UIP), (FM, A_R31), (FM, A_R32 + R32_TAIL), (FM, A_C5), (FM, A_C7), (FM, A_C7U),
          (FM, A_F1), (FM, A_F2)]
    return a


def rounded(d):
    return {k: float('%.12f' % v) for k, v in d.items()}


def build(root, S, ev):
    J = L.literals_json(S, ev)
    assert J.get('set') == S, 'apply_bv_blocks: BV_literals_%s.json is not set %s' % (S, S)
    assert J.get('k_pv') == 'PASS', 'apply_bv_blocks: REFUSED -- K-PV did not pass for set %s (bv_pv.m)' % S
    assert J.get('krkbb') in ('PASS', 'REDERIVE'), 'apply_bv_blocks: REFUSED -- K-RKBB is %s for set %s (the re-derived literal misses a wall)' % (J.get('krkbb'), S)
    assert J.get('spectral_wall') == 'PASS' and float(J['spectral_radius']) < 1, \
        'apply_bv_blocks: REFUSED -- set %s fails the spectral wall (radius %s; the only automatic system wall)' % (S, J.get('spectral_radius'))
    vp = os.path.join(root, L.VALS_REL)
    assert L.vals_set_tag(vp) == S, 'apply_bv_blocks: %s is not the regenerated core of set %s (run apply_bv_generator.py and make_belief_core.py first)' % (vp, S)
    c31 = rounded({k: J['pv_i'][k] for k in L.R31_KEYS if k != 'AU_IBAR'})
    c31['AU_IBAR'] = 1.0
    assert abs(J['pv_i']['AU_IBAR'] - 1.0) < 1e-12, 'apply_bv_blocks: the AU_PV_I anchor loading is not 1 (the closed +1 PV restriction)'
    c32 = rounded({k: J['pv_i_uip'][k] for k in L.R32_KEYS if k != 'AU_PI_US_GAP'})
    c32['AU_PI_US_GAP'] = MC2_PIUS
    pid = rounded({k: J['pv_pid'][k] for k in L.PID_KEYS})
    frb = rounded({k: J['pv_frb'][k] for k in L.FRB_KEYS if k not in L.FRB_CLOSED})
    tag = ('  // ROW BV2 (programme OB, register 1.-1238): re-derived on the re-estimated belief core, set %s (build/BV/probes/bv_pv.m; '
           'auspac/blocks/belief_literals.json)\n' % S)
    hdr31 = ("% ROW BV2 (programme OB, register 1.-1238): r31_coef / r32_coef re-typed from evidence/BV_literals_" + S + ".json (bv_pv.m on the\n"
             "% re-estimated core); [superseded] the reference's pv_i / pv_i_uip literals (archive/au_pac.mod), kept as C5's printed comparator.\n")
    n32 = coef_table('r32_coef', c32, L.R32_KEYS, R32_TAIL) + (
        "bv2_c32 = max(abs(r32_coef(:) - bv2_lit.r32_coef(:)));   % ROW BV2: the AU_PV_I_UIP table against belief_literals.json too\n"
        "assert(numel(bv2_lit.r32_coef) == 14 && bv2_c32 < 1e-12, 'financial ROW BV2: r32_coef differs from belief_literals.json (set %s), worst |diff| %.3e', bv2_lit.set, bv2_c32);\n")
    edits = [(os.path.join(BL, f), BC, BC_PRE + BC.replace('pprod(', 'bcsrc(')) for f, BC in BC_FILES]
    edits += [(CONS, A_BELMAP, N_BELMAP),
              (FMOD, A_PVI, tag + pvi_block(c31)), (FMOD, A_UIP, tag + uip_block(c32)),
              (FM, A_R31, hdr31 + coef_table('r31_coef', c31, L.R31_KEYS)), (FM, A_R32 + R32_TAIL, n32),
              (FM, A_C5, N_C5), (FM, A_C7, N_C7), (FM, A_F1, N_F1), (FM, A_F2, N_F2)]
    if J['krkbb'] == 'REDERIVE':
        ship = '%.4f' % float(J['rkbb_ship'])
        assert ship != '0.0442' and 0 < float(ship) < 1, 'apply_bv_blocks: K-RKBB REDERIVE with rkbb_ship %s' % ship
        edits.append((os.path.join(BL, 'business_inv.m'), A_RKBB, A_RKBB.replace("'0.0442'", "'%s'" % ship).rstrip('\n') +
                      '   %% ROW BV2 (set %s; programme OB, provisional decision 2026-12-03): RE-DERIVED on the re-estimated belief core, '
                      'au_rkb_i10y*(0.25 + 0.75*w) at w %.6f (BV_literals_%s.json); apply_review_rows.m rkbb_ship follows. [superseded] 0.0442\n'
                      % (S, J['w'], S)))
    src = os.path.join(ev, 'BV_literals_%s.json' % S)
    lit = {'set': S, 'source': os.path.relpath(src, L.REPO), 'source_sha1': hashlib.sha1(open(src, 'rb').read()).hexdigest(),
           'written': datetime.date.today().isoformat(),
           'note': 'ROW BV2 (programme OB, register 1.-1238): the typed literals, rounded to 12 decimals exactly as financial.mod / financial.m / '
                   'apply_review_rows.m carry them. r32_coef(12) is ROW MC2\'s closed form, not a companion loading; the AU_PV_FRB US and '
                   'US-inflation loadings are rows MC9 / MC2\'s closed forms, computed in apply_review_rows.m on the root of the joint.',
           'root': J['root'], 'uip_const': float('%.12f' % J['uip_const']),
           'r31_names': L.R31_KEYS, 'r31_coef': [c31[k] for k in L.R31_KEYS],
           'r32_names': L.R32_KEYS, 'r32_coef': [c32[k] for k in L.R32_KEYS],
           'pid_names': L.PID_KEYS, 'pid_coef': [pid[k] for k in L.PID_KEYS],
           'frb_names': [k for k in L.FRB_KEYS if k not in L.FRB_CLOSED], 'frb_coef': [frb[k] for k in L.FRB_KEYS if k not in L.FRB_CLOSED]}
    new = {os.path.join(BL, 'belief_core_source.m'): SOURCE_M, os.path.join(BL, 'belief_literals.json'): json.dumps(lit, indent=1) + '\n'}
    return edits, new


if __name__ == '__main__':
    sys.exit(bv_apply.main(sys.modules[__name__]))
