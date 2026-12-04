#!/usr/bin/env python3
"""apply_bv_review_rows.py -- row BV2 (programme OB, register 1.-1238; specs/BV_SPEC.md section 10): the JOINT-SIDE typed literals of
auspac/model/apply_review_rows.m and the ROW RV104 pin, re-typed for a re-estimated belief core. Usage:
    python3 apply_bv_review_rows.py --root <tree> --set <A|B> [--ev <evidence>]   |   --check
Run AFTER apply_bv_generator.py + make_belief_core.py (it reads the tree's regenerated belief_core_vals.inc to predict the pin) and with the
set's evidence/BV_literals_<set>.json (bv_pv.m; K-PV and K-RKBB passed). Edits, every anchor a full literal line asserted once:
  * ROW UIP: the literal-string assert on the US-gap loading (line 420) re-typed; the AR(0.8954) assert (421) REPLACED by a READ of the root
    from the joint's AU_BS_YHAT_US law, cross-checked against the generated bc_lambda_q_us_belief; the au_uip_us_x assignment (425) built on
    that root string with the ROW UIP constant re-derived (typed from the JSON, asserted against the closed form on the root to 1e-11);
  * the other ten 0.8954 sites (rows MC2, MC9; comments and code), each by its full line, now read bv_root; line 772's comment follows;
  * ROW EU: eu_pid (the AU_PV_PID line itself) and eu_c (its second typed copy, used for the history) re-typed from the JSON, and eu_c ASSERTED
    equal to eu_pid's coefficients with the same bridges (a re-typed eu_pid with a stale eu_c would give a history off its law);
  * ROW UF: the twelve companion loadings of uf_t re-typed (the US-gap and US-inflation loadings stay rows MC9 / MC2's closed forms);
  * ROW MC5: the literal-string assert on AU_PV_I's weight on AU_I_GAP(-1) (line 952) re-typed;
  * auspac/aux/uf_belief_rows_pin.txt RE-CUT (ROW RV104's instruction): the ten belief laws as the joint will print them, predicted from the
    regenerated core (bv_lib.pin_lines); tools/bv_ws.sh verifies them against the pilot and tools/bv_pin_recut.py repairs a print-form miss.
  * ROW 2.2: rkbb_ship (line 171) and the ROW MC5 comment (948) that quotes it -- ONLY on K-RKBB REDERIVE (the PROVISIONAL DECISION of
    2026-12-03: the set moves AU_PV_I's weight on AU_I_GAP(-1) outside [0.1521, 0.2371], so the derived literal follows its source; the same
    value apply_bv_blocks.py types at business_inv.m:56). On K-RKBB PASS both stay 0.0442 (the house tolerance, BV_SPEC section 7).
SELFTEST and ANCHORS read the --root tree only (never the repository): the pin null rebuilds the record's ten laws from the REFERENCE values of
root's belief_core_vals.inc (bv_lib.read_ref_vals: an overlaid line gives back its 'reference <v>'), so it holds in the LAND order too, after
make_belief_core.py regenerated the live vals; it is compared with root's pin, which this script is what re-cuts."""
import os, re, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'lib'))
import bv_lib as L
import bv_apply

NAME = 'apply_bv_review_rows'
MARKER = 'ROW BV2'
AR = os.path.join('auspac', 'model', 'apply_review_rows.m')
PIN = L.PIN_REL

A420 = ("assert(numel(strfind(upl, 'AU_BS_YHAT_US(-1)/100*0.042706705601')) == 1, 'apply_review_rows ROW UIP: the literal''s US-gap loading is not "
        "the one the split was derived from');\n")
A421 = ("assert(numel(strfind(txt, sprintf('\\n\\tAU_BS_YHAT_US =  AU_BS_YHAT_US(-1)*0.8954+res_bs_yhat_us;'))) == 1, 'apply_review_rows ROW UIP: "
        "the belief US-gap law is not the AR(0.8954) the loading is derived on');\n")
A425 = ("n0 = numel(txt); txt = regexprep(txt, '^model;', [sprintf('au_uipus_on = 1;   // ROW UIP: the R0 exchange-rate present value prices the live "
        "US rule (0: the frozen literal alone)\\n') sprintf('au_uip_us_x = -(0.08)*(au_alpha_i_us*(0.92*au_kappa_pi_us/((1-0.92*au_lambda_pi_us)*"
        "(1-0.92*0.8954)))+au_beta_i_us*(1/(1-0.92*0.8954)-1))+0.193823687246/100;   // ROW UIP: DERIVED, the live rule US leg per percent of gap "
        "less the part the literal carries\\n') 'model;'], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_uipus_on / "
        "au_uip_us_x not assigned');\n")
N421 = r"""bv_usl = regexp(txt, '\n\tAU_BS_YHAT_US =  ([^\n]*)\+res_bs_yhat_us;', 'tokens'); assert(numel(bv_usl) == 1, 'apply_review_rows ROW BV2: the belief US-gap law occurs %d times', numel(bv_usl));   % ROW BV2 (programme OB, register 1.-1238): the belief US-gap root is READ from its law; twelve sites typed 0.8954
bv_rs = strrep(strrep(bv_usl{1}{1}, 'AU_BS_YHAT_US(-1)*', ''), '*AU_BS_YHAT_US(-1)', ''); bv_root = str2double(bv_rs); bv_vr = regexp(fileread(fullfile(fileparts(fileparts(modpath)), 'blocks', 'belief_core_vals.inc')), '(?m)^bc_lambda_q_us_belief\s*=\s*([-+0-9.eE]+)\s*;', 'tokens', 'once');
assert(isfinite(bv_root) && bv_root > 0 && bv_root < 1 && ~isempty(bv_vr) && abs(str2double(bv_vr{1}) - bv_root) < 1e-12, 'apply_review_rows ROW BV2 (ROW UIP): the belief US-gap law %s is not an AR(1) in the generated root bc_lambda_q_us_belief', bv_usl{1}{1});
"""
N425 = r"""bv_uipc_s = '__UIPC__'; bv_uipc = 0.08*(0.5*0.92*0.0131/((1-0.92*0.6529)*(1-0.92*bv_root)) + 0.5*(1/(1-0.92*bv_root)-1));   % ROW BV2: the reference rule leg of the literal US loading (0.5, 0.5 on the reference companion US block; bv_pv.m), re-derived on the root
assert(abs(bv_uipc - str2double(bv_uipc_s)) < 1e-11, 'apply_review_rows ROW BV2 (ROW UIP): the typed constant %s is not the reference-rule leg %.12f at the root %s', bv_uipc_s, bv_uipc, bv_rs);
n0 = numel(txt); txt = regexprep(txt, '^model;', [sprintf('au_uipus_on = 1;   // ROW UIP: the R0 exchange-rate present value prices the live US rule (0: the frozen literal alone)\n') sprintf('au_uip_us_x = -(0.08)*(au_alpha_i_us*(0.92*au_kappa_pi_us/((1-0.92*au_lambda_pi_us)*(1-0.92*%s)))+au_beta_i_us*(1/(1-0.92*%s)-1))+%s/100;   // ROW UIP: DERIVED, the live rule US leg per percent of gap less the part the literal carries\n', bv_rs, bv_rs, bv_uipc_s) 'model;'], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_uipus_on / au_uip_us_x not assigned');
"""
A738 = ("assert(numel(strfind(txt, sprintf('\\tAU_BS_YHAT_US =  AU_BS_YHAT_US(-1)*0.8954+res_bs_yhat_us;'))) == 1, 'apply_review_rows ROW MC2: the belief "
        "US-gap law is not AR(0.8954)');\n")
N738 = "assert(isfinite(bv_root) && bv_root > 0 && bv_root < 1, 'apply_review_rows ROW MC2: the belief US-gap root (read at ROW UIP, ROW BV2) is not in (0, 1)');\n"
ROOT_LINES = [   # the other sites of the typed root: each full line, 0.8954 -> bv_root (comments too: they state the formula the code runs)
    "% kappa = au_kappa_pi_us, the belief US-gap root 0.8954): AU_PI_US_GAP (lambda - 0.92*alpha)/(1 - 0.92*lambda); AU_BS_YHAT_US the stored loading plus\n",
    "% -100*(alpha - 0.5)*0.92^2*kappa/((1-0.92*lambda)*(1-0.92*0.8954)) (the *100 puts a per-PERCENT loading on the /100 form; the live rule reads the gap in percent,\n",
    "mc2_fpi = @(a) (mc2_lam - 0.92*a)/(1 - 0.92*mc2_lam); mc2_fy = @(a) -100*(a - 0.5)*0.92^2*mc2_kap/((1 - 0.92*mc2_lam)*(1 - 0.92*0.8954));\n",
    "% archive/aux/build_pv_var.m) and priced a small part of the live rule's output-gap leg (au_beta_i_us on the gap in PERCENT, row RV2.2). Closed form per percent of the belief US gap y (root 0.8954),\n",
    "% on SUM's timing (this quarter's states; the current US rate is the explicit term): the rule's gap leg -0.92*beta/(1-0.92*0.8954), plus US inflation's response to the gap net of the rule's response\n",
    "% to that inflation, kappa*(1-0.92^2*alpha)/((1-0.92*lambda)*(1-0.92*0.8954)); *100 puts it on the /100 form. Its alpha derivative is mc2_fy's (asserted). No standard shock moves the belief US gap,\n",
    "mc9_fy = 100*(-0.92*mc9_be/(1 - 0.92*0.8954) + mc2_kap*(1 - 0.92^2*mc2_al)/((1 - 0.92*mc2_lam)*(1 - 0.92*0.8954)));\n",
    "mc9_f5 = 100*(-0.92*mc9_be/(1 - 0.92*0.8954) + mc2_kap*(1 - 0.92^2*0.5)/((1 - 0.92*mc2_lam)*(1 - 0.92*0.8954)));\n",
    "for mc9_j = 0:4000, mc9_pn = mc2_lam*mc9_p + mc2_kap*mc9_y; mc9_s = mc9_s + 0.92^mc9_j*(mc9_pn - mc9_i); mc9_i = mc9_be*mc9_y + mc2_al*mc9_p; mc9_y = 0.8954*mc9_y; mc9_p = mc9_pn; end\n",
]
A772 = ("    'AU_BS_YHAT_US', 'd100', mc9_fy; ...   % ROW MC9: -115.088559310983 on the live US laws; [superseded] -17.792622685325 (ROW MC2: the stored "
        "-2.037272256055 + mc2_fy)\n")
N772 = ("    'AU_BS_YHAT_US', 'd100', mc9_fy; ...   % ROW MC9: on the live US laws and the belief root bv_root (ROW BV2; -115.088559310983 at the "
        "reference root 0.8954); [superseded] -17.792622685325 (ROW MC2: the stored -2.037272256055 + mc2_fy)\n")
A773 = "    'AU_PI_US_GAP', 'lev', mc2_fpi(mc2_al); ...   % ROW MC2: -1.820790720503 at 1.5; [superseded] +0.483056704697 at the ported 0.5\n"   # owned, not edited
UF_REC = [('AU_BS_G_GAP', 'lev', '2.094509348596'), ('AU_BS_S_GAP', 'd100', '-0.337781017609'), ('AU_BS_S_GAP_LAG', 'd100', '1.211789400674'),
          ('AU_BS_YHAT_NM', 'lev', '12.967013075982'), ('AU_BS_QM_GAP', 'lev', '-1.289191363060'), ('AU_BS_YHAT_NMK_GAP', 'lev', '-0.786599900937'),
          ('AU_BS_YHAT_DW_GAP', 'lev', '-3.593448582921'), ('AU_I_GAP', 'lev', '6.240296825252'), ('AU_BS_PI_GAP', 'lev', '0.012963261464'),
          ('AU_BS_U_GAP', 'd100', '-94.858752352689'), ('AU_PI_M', 'pim', '-0.023992028999'), ('AU_DPCOM', 'x100', '-0.007332508113')]
A_EUPID = ("eu_pid = [sprintf('\\tAU_PV_PID =  0.071562680483*AU_BS_G_GAP(-1)+0.040101634678*AU_BS_S_GAP(-1)/100-0.143864614406*AU_BS_S_GAP_LAG(-1)/100"
           "+0.652924298682*AU_BS_YHAT_NM(-1)') ...\n"
           "          '+0.115550508608*AU_BS_QM_GAP(-1)+0.054426004609*AU_BS_YHAT_NMK_GAP(-1)+0.385315463554*AU_BS_YHAT_DW_GAP(-1)-0.023401214297*AU_I_GAP(-1)' ...\n"
           "          '+0.010569995831*AU_BS_PI_GAP(-1)+0.355721859695*AU_BS_U_GAP(-1)/100+0.095586534056*AU_BS_YHAT_US(-1)/100-0.085398297156*AU_PI_US_GAP(-1)' ...\n"
           "          '+0.001170092152*(AU_PI_M(-1)-au_pi_ss)+0.000453129969*100*AU_DPCOM(-1);'];\n")
A_EUC = ("    eu_c = [0.071562680483, 0.040101634678/100, -0.143864614406/100, 0.652924298682, 0.115550508608, 0.054426004609, 0.385315463554, "
         "-0.023401214297, 0.010569995831, 0.355721859695/100, 0.095586534056/100, -0.085398297156, 0.001170092152, 0.000453129969*100];\n")
EUC_ASSERT = r"""    bv_pn = cellfun(@(c) str2double(c{1}), regexp(eu_pid, '([-+]?[0-9]+\.[0-9]{12})\*', 'tokens')); bv_sc = ones(1, 14); bv_sc([2 3 10 11]) = 1/100; bv_sc(14) = 100;   % ROW BV2: eu_c is a SECOND typed copy of AU_PV_PID's coefficients
    assert(numel(bv_pn) == 14 && max(abs(bv_pn.*bv_sc - eu_c)) < 1e-15, 'apply_review_rows ROW BV2: eu_c is not the AU_PV_PID coefficients with their bridges (the history would be off its law)');
"""
A171 = "rkbb_ship = 0.0442;\n"
A948 = ("% The history is rebuilt on the same law in the root block below. NOT RE-DERIVED: business_inv.m's belief user-cost literal 0.0442 "
        "(checked within 10 % here).\n")
A952 = ("assert(numel(strfind(mc5_rhs, mc5_ib)) == 1 && numel(strfind(mc5_rhs, '+0.206162049959*AU_I_GAP(-1)')) == 1 && numel(strfind(mc5_rhs, '(-1)')) "
        "== 14, 'apply_review_rows ROW MC5: the AU_PV_I literal is not the fourteen lagged states of ladder row 3.1 (after ROW 2.1)');\n")
A_PINHDR = "# Written from joint 547db798bba7.\n"
PID_EXPR = {'AU_BS_G_GAP': 'AU_BS_G_GAP(-1)', 'AU_BS_S_GAP': 'AU_BS_S_GAP(-1)/100', 'AU_BS_S_GAP_LAG': 'AU_BS_S_GAP_LAG(-1)/100',
            'AU_BS_YHAT_NM': 'AU_BS_YHAT_NM(-1)', 'AU_BS_QM_GAP': 'AU_BS_QM_GAP(-1)', 'AU_BS_YHAT_NMK_GAP': 'AU_BS_YHAT_NMK_GAP(-1)',
            'AU_BS_YHAT_DW_GAP': 'AU_BS_YHAT_DW_GAP(-1)', 'AU_I_GAP': 'AU_I_GAP(-1)', 'AU_BS_PI_GAP': 'AU_BS_PI_GAP(-1)',
            'AU_BS_U_GAP': 'AU_BS_U_GAP(-1)/100', 'AU_BS_YHAT_US': 'AU_BS_YHAT_US(-1)/100', 'AU_PI_US_GAP': 'AU_PI_US_GAP(-1)',
            'AU_PI_M': '(AU_PI_M(-1)-au_pi_ss)', 'AU_DPCOM': '100*AU_DPCOM(-1)'}


def rec_pin_block(root):
    """The record's ten pinned law lines, as they stand in the pin file (one contiguous block)."""
    t = L.rd(os.path.join(root, PIN))
    lines = [ln for ln in t.splitlines() if ln.startswith('AU_BS_')]
    assert len(lines) == 10, 'apply_bv_review_rows: the pin carries %d law lines' % len(lines)
    return '\n'.join(lines) + '\n'


def uf_line(k, kind, v, last=False):
    return "    '%s', '%s', %s%s" % (k, kind, v if isinstance(v, str) else '%.12f' % v, '};' if last else '; ...')


def pid_terms(c):
    t = ['%+.12f*%s' % (c[k], PID_EXPR[k]) for k in L.PID_KEYS]
    if t[0].startswith('+'):
        t[0] = t[0][1:]
    return t


def eupid_text(c):
    t = pid_terms(c)
    return ("eu_pid = [sprintf('\\tAU_PV_PID =  %s') ...\n          '%s' ...\n          '%s' ...\n          '%s;'];\n"
            % (''.join(t[0:4]), ''.join(t[4:8]), ''.join(t[8:12]), ''.join(t[12:14])))


def euc_text(c):
    suf = {'AU_BS_S_GAP': '/100', 'AU_BS_S_GAP_LAG': '/100', 'AU_BS_U_GAP': '/100', 'AU_BS_YHAT_US': '/100', 'AU_DPCOM': '*100'}
    return '    eu_c = [%s];\n' % ', '.join('%.12f%s' % (c[k], suf.get(k, '')) for k in L.PID_KEYS)


def rec_pid():
    nums = re.findall(r'([-+]?\d+\.\d{12})\*', A_EUPID)
    assert len(nums) == 14
    return {k: float(n) for k, n in zip(L.PID_KEYS, nums)}


def selftest(root):
    c = rec_pid()
    ok = eupid_text(c) == A_EUPID and euc_text(c) == A_EUC
    ok = ok and all(uf_line(k, kd, v, i == len(UF_REC) - 1) + '\n' in L.rd(os.path.join(root, AR)) for i, (k, kd, v) in enumerate(UF_REC))
    ok = ok and all(uf_line(k, kd, float(v), i == len(UF_REC) - 1) == uf_line(k, kd, v, i == len(UF_REC) - 1) for i, (k, kd, v) in enumerate(UF_REC))
    # the pin-predictor null, on THIS tree: the record's laws from the reference values of root's vals (overlay or not) against root's pin
    pl, _ = L.pin_lines(L.read_ref_vals(os.path.join(root, L.VALS_REL)))
    ok = ok and '\n'.join(pl) + '\n' == rec_pin_block(root)
    return ok


def anchors(root=None):
    root = root or L.REPO
    a = [(AR, x) for x in [A420, A421, A425, A738] + ROOT_LINES + [A772, A773, A_EUPID, A_EUC, A952, A171, A948]]
    a += [(AR, uf_line(k, kd, v, i == len(UF_REC) - 1) + '\n') for i, (k, kd, v) in enumerate(UF_REC)]
    a += [(PIN, A_PINHDR), (PIN, rec_pin_block(root))]
    return a


def build(root, S, ev):
    J = L.literals_json(S, ev)
    assert J.get('set') == S and J.get('k_pv') == 'PASS' and J.get('krkbb') in ('PASS', 'REDERIVE'), \
        'apply_bv_review_rows: REFUSED -- BV_literals_%s.json is not a K-PV passed set %s with K-RKBB PASS or REDERIVE' % (S, S)
    assert J.get('spectral_wall') == 'PASS' and float(J['spectral_radius']) < 1, \
        'apply_bv_review_rows: REFUSED -- set %s fails the spectral wall (radius %s)' % (S, J.get('spectral_radius'))
    vp = os.path.join(root, L.VALS_REL)
    assert L.vals_set_tag(vp) == S, 'apply_bv_review_rows: %s is not the regenerated core of set %s' % (vp, S)
    V = L.read_vals(vp)
    uipc = '%.12f' % J['uip_const']
    assert abs(float(uipc) - L.uip_const(V['bc_lambda_q_us_belief'])) < 1e-11, 'apply_bv_review_rows: the set ROW UIP constant is not the closed form on its root'
    us_uip = abs(J['pv_i_uip']['AU_BS_YHAT_US'])
    w = J['pv_i']['AU_I_GAP']
    tag = '   % ROW BV2 (set ' + S + ')'
    edits = [(AR, A420, A420.replace('0.042706705601', '%.12f' % us_uip).replace(');\n', ');' + tag + ': re-typed from BV_literals_' + S + '.json\n')),
             (AR, A421, N421), (AR, A425, N425.replace('__UIPC__', uipc)), (AR, A738, N738)]
    edits += [(AR, x, x.replace('0.8954', 'bv_root')) for x in ROOT_LINES]
    edits += [(AR, A772, N772)]
    pid = {k: J['pv_pid'][k] for k in L.PID_KEYS}
    edits += [(AR, A_EUPID, "% ROW BV2 (set " + S + "): eu_pid re-typed from BV_literals_" + S + ".json (bv_pv.m on the re-estimated core)\n" + eupid_text(pid)),
              (AR, A_EUC, euc_text(pid) + EUC_ASSERT)]
    for i, (k, kd, v) in enumerate(UF_REC):
        last = i == len(UF_REC) - 1
        nv = J['pv_frb'][k]
        edits.append((AR, uf_line(k, kd, v, last) + '\n', uf_line(k, kd, nv, last) + tag + '; [superseded] ' + v + '\n'))
    edits.append((AR, A952, A952.replace("'+0.206162049959*AU_I_GAP(-1)'", "'%+.12f*AU_I_GAP(-1)'" % w)
                  .replace(');\n', ');' + tag + ': re-typed from BV_literals_' + S + '.json\n')))
    if J['krkbb'] == 'REDERIVE':   # the provisional decision of 2026-12-03: the derived literal follows its source (apply_bv_blocks.py types business_inv.m:56)
        ship = '%.4f' % float(J['rkbb_ship'])
        assert ship != '0.0442' and 0 < float(ship) < 1, 'apply_bv_review_rows: K-RKBB REDERIVE with rkbb_ship %s' % ship
        edits.append((AR, A171, 'rkbb_ship = %s;   %% ROW BV2 (set %s; provisional decision 2026-12-03): RE-DERIVED with business_inv.m:56 on the re-estimated '
                                'core, au_rkb_i10y*(0.25 + 0.75*w) at w %.6f (BV_literals_%s.json); [superseded] 0.0442\n' % (ship, S, J['w'], S)))
        edits.append((AR, A948, A948.replace("NOT RE-DERIVED: business_inv.m's belief user-cost literal 0.0442 (checked within 10 % here).",
                                             "business_inv.m's belief user-cost literal (rkbb_ship) RE-DERIVED to %s by ROW BV2 for set %s on the new "
                                             "companion [superseded: NOT RE-DERIVED, 0.0442]; checked within 10 %% here." % (ship, S))))
    pl, unc = L.pin_lines(V)
    edits.append((PIN, A_PINHDR, ('# Re-cut by ROW BV2 (programme OB, register 1.-1238) for set %s: the ten laws as the joint will print them, predicted from the\n'
                                  '# regenerated core (build/BV/lib/bv_lib.py pin_lines); verified against the pilot by build/BV/tools/bv_ws.sh. [superseded] %s'
                                  % (S, A_PINHDR[2:]))))
    edits.append((PIN, rec_pin_block(root), '\n'.join(pl) + '\n'))
    if unc:
        print('apply_bv_review_rows: NOTE the print form of %s is uncertain (negative value); bv_ws.sh re-cuts the pin from the pilot if RV104 aborts' % unc)
    return edits, {}


if __name__ == '__main__':
    sys.exit(bv_apply.main(sys.modules[__name__]))
