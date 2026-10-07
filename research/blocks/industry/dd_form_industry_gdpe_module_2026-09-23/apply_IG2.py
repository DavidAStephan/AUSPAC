#!/usr/bin/env python3
"""apply_IG2.py -- ROW IG2 (register 1.-539, ruling A-prime): market non-mining GVA is the exact demand residual; AU_SD is data on history and
ZERO on every projection; the demand gap is derived from the residual; MUP, a third calibrated steady-state scalar on market potential.
Spec: ROW_IG2_SPEC.md beside this file. Every anchor is asserted to occur exactly once; the script REFUSES a tree that already carries its
sentinel (register 1.-522). Usage: python3 apply_IG2.py [--root <AUSPAC repo root>]   (never with stderr suppressed)."""
import os, sys

root = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..', '..'))
if '--root' in sys.argv: root = os.path.abspath(sys.argv[sys.argv.index('--root') + 1])
DD = os.path.join(root, 'auspac')
SENT = 'ROW IG2 (register 1.-539)'


def edit(rel, pairs, sent=True, guard=None):
    p = os.path.join(DD, rel); s = open(p, encoding='utf-8').read()
    assert SENT not in s, '%s already carries IG2 -- refusing to re-apply' % rel
    if guard: assert guard not in s, '%s already carries %r -- refusing to re-apply' % (rel, guard)
    for old, new in pairs:
        n = s.count(old)
        assert n == 1, '%s: anchor found %d times (expected 1): %r' % (rel, n, old[:90])
        s = s.replace(old, new)
    assert (not sent) or SENT in s, '%s: the edit did not carry the sentinel' % rel
    open(p, 'w', encoding='utf-8').write(s); print('apply_IG2: edited', rel)


_mi = open(os.path.join(DD, 'simulation/identities/model.inc'), encoding='utf-8').read()
_i = _mi.find("[name='AU_SD', type='longrun']\nAU_SD = AU_Q_WEDGE - AU_TLS;"); assert _i >= 0, 'AU_SD equation not found'
_j = _mi.find('\n\n', _i); assert _j > _i, 'AU_SD block end not found'
SD_EQ = _mi[_i:_j + 2]; assert SD_EQ.count('\n') == 3 and '[' not in SD_EQ.split('\n')[1], 'AU_SD block is not tag + equation + blank'
# ---------------------------------------------------------------- 1. the identities block: AU_SD -> exogenous; AU_Q_NM the residual; the gap
edit('simulation/identities/endogenous.inc', [('\tAU_TLS\n\tAU_SD\n\tAU_SD_GDP\n', '\tAU_TLS\n\tAU_YHAT_NM_DEM\n\tAU_SD_GDP\n')], sent=False)
edit('simulation/identities/exogenous.inc', [('\tAU_XR_TLS;', '\tAU_XR_TLS\n\tAU_SD;')], sent=False, guard='\tAU_SD;')
edit('simulation/identities/model.inc', [
    ('AU_Q_NM = exp(AU_QN_NM_L + AU_YHAT_NM_DEM/au_w_qn_nm + AU_QADJ_NM);   // non-mining MARKET: the CES potential + the demand gap in the sector\'s OWN units (it is carried in GDP units)\n',
     'AU_Q_NM = AU_YER - AU_TLS - AU_SD - AU_Q_M - AU_Q_NMK - AU_Q_DW - AU_Q_AG;   // ROW IG2 (register 1.-539): non-mining MARKET GVA IS THE DEMAND RESIDUAL (P-8, PEER-A sfsup made single-sector). With AU_SD exogenous and ZERO on the projection, GDP(E) = sum GVA + TLS holds EXACTLY in every simulation (the principal\'s invariant, register 1.-527). History: AU_SD is the ABS discrepancy, so this reproduces the ABS market series. AU_SD is EXOGENOUS since IG2 -- its equation AU_SD = AU_Q_WEDGE - AU_TLS is SUPERSEDED and now holds by construction. SUPERSEDED here: exp(AU_QN_NM_L + AU_YHAT_NM_DEM/au_w_qn_nm + AU_QADJ_NM), which made market GVA the accumulator\'s and let every unmatched expenditure dollar leak into the discrepancy\n'
     '\n'
     '[name=\'AU_YHAT_NM_DEM\', type=\'longrun\']\n'
     'AU_YHAT_NM_DEM = au_w_qn_nm*(log(AU_Q_NM) - AU_QN_NM_L - AU_QADJ_NM);   // ROW IG2: the MARKET DEMAND GAP, DERIVED from the residual -- market GVA against its CES potential, in GDP-weighted units (fraction class). Its 16 readers read it as a gap, as before. Lives HERE, not in supply.mod, because build_sector_layer.m derives AU_QADJ_NM\'s history FROM this gap\'s history after every block has run; supply.mod keeps the accumulator form as the HISTORY LAW. On history the two agree exactly, by AU_QADJ_NM\'s construction. The launch discrepancy and MUP, the calibrated market-potential scalar, reach this equation through AU_QADJ_NM\'s projection in auspac_baseline.m\n'),
    (SD_EQ, ''),
])

# ---------------------------------------------------------------- 2. supply block: the gap is no longer cherrypicked (the accumulator form stays as the history law)
edit('blocks/supply.m', [("     'AU_YHAT_NM_DEM', 'AU_YHAT_NMK_GAP', 'AU_YHAT_DW_GAP', ...   % M5 STEP B+C\n",
                          "     'AU_YHAT_NMK_GAP', 'AU_YHAT_DW_GAP', ...   % M5 STEP B+C. ROW IG2 (register 1.-539): AU_YHAT_NM_DEM LEFT this list -- the joint model derives it from market GVA in simulation/identities/model.inc; this block's accumulator equation is its HISTORY LAW only\n")])
edit('blocks/supply.mod', [("  [name='AU_YHAT_NM_DEM']\n",
                            "  // ROW IG2 (register 1.-539): this equation is the demand gap's HISTORY LAW and is NO LONGER CHERRYPICKED. The joint model\n"
                            "  // derives the gap from market GVA, the exact demand residual, in simulation/identities/model.inc; on history the two agree exactly.\n"
                            "  [name='AU_YHAT_NM_DEM']\n")])

# ---------------------------------------------------------------- 3. the baseline: AU_SD = 0 on the projection, the launch discrepancy into the market level, MUP
edit('parity/auspac_baseline.m', [
    ("nmshift = 0;   % ROW N1.6b: set inside the rebase block, applied to init at the end of the function\n",
     "nmshift = 0;   % ROW N1.6b: set inside the rebase block, applied to init at the end of the function\n"
     "mup = 0;       % ROW IG2 (register 1.-539): MUP, the market-potential steady-state scalar -- READ inside the rebase block, applied with the AU_SD block below\n"),
    ("        yup = str2double(ty{1}); nadd = str2double(tn{1});\n",
     "        yup = str2double(ty{1}); nadd = str2double(tn{1});\n"
     "        tm = regexp(ctx, '(?m)^MUP=([-+0-9.eE]+)', 'tokens', 'once'); if ~isempty(tm), mup = str2double(tm{1}); end   % ROW IG2: absent on a pre-IG2 file -> 0\n"),
    ("            yup = str2double(tyr{1}); nadd = str2double(tnr{1});\n",
     "            yup = str2double(tyr{1}); nadd = str2double(tnr{1});\n"
     "            tmr = regexp(ctx, '(?m)^MUP_REF=([-+0-9.eE]+)', 'tokens', 'once'); if ~isempty(tmr), mup = str2double(tmr{1}); end\n"),
    ("    if ~isempty(getenv('AUSPAC_REBASE_NADD')), nadd = str2double(getenv('AUSPAC_REBASE_NADD')); calsrc = 'environment'; end\n",
     "    if ~isempty(getenv('AUSPAC_REBASE_NADD')), nadd = str2double(getenv('AUSPAC_REBASE_NADD')); calsrc = 'environment'; end\n"
     "    if ~isempty(getenv('AUSPAC_REBASE_MUP')),  mup  = str2double(getenv('AUSPAC_REBASE_MUP'));  calsrc = 'environment'; end\n"
     "    assert(isfinite(mup), 'auspac_baseline rebase: AUSPAC_REBASE_MUP / MUP must be numeric');\n"),
    ("\ninnov0 = dseries(X0, last+1, exon);\n",
     "\n% ⭐ ROW IG2 (register 1.-539): THE DISCREPANCY IS ZERO ON THE PROJECTION, IN EVERY res_carry MODE. AU_SD is exogenous (history = the ABS\n"
     "% discrepancy) and market GVA is the demand residual, so AU_SD = 0 makes GDP(E) = sum GVA + TLS exact. The LAUNCH discrepancy moves into the\n"
     "% market LEVEL: AU_QADJ_NM rises by log((Q_NM + SD)/Q_NM) at launch, so the GAP (market GVA against its potential) does not jump. MUP (rebase\n"
     "% mode only, READ from rebase_calibration.txt, calibrated by unconditional_close.m) re-bases market potential so the no-shock market gap\n"
     "% ENDS closed -- measured need: the rebase removes the launch output gap from the demand targets but not the market's own level (§1.-538).\n"
     "% No assert on a model that still carries AU_SD as endogenous: the sector probe's ENFORCED discrepancy wall (Check SEC S5) is the guard.\n"
     "jsd = find(strcmp(exon, 'AU_SD'), 1);\n"
     "if ~isempty(jsd)\n"
     "    jqn = find(strcmp(exon, 'AU_QADJ_NM'), 1); assert(~isempty(jqn), 'auspac_baseline ROW IG2: AU_QADJ_NM is not an exogenous of the joint model');\n"
     "    sdl = dbase_full{'AU_SD'}(last).data; qnl = dbase_full{'AU_Q_NM'}(last).data;\n"
     "    assert(isfinite(sdl) && isfinite(qnl) && qnl > 0 && qnl + sdl > 0, 'auspac_baseline ROW IG2: no finite launch AU_SD / AU_Q_NM');\n"
     "    X0(:, jsd) = 0;\n"
     "    X0(:, jqn) = X0(:, jqn) + log((qnl + sdl)/qnl) + mup;\n"
     "    fprintf('auspac_baseline ROW IG2: AU_SD -> 0 on the projection (launch %.4f $bn into the market level, AU_QADJ_NM %+.6f) and MUP %+.6f\\n', sdl, log((qnl + sdl)/qnl), mup);\n"
     "elseif mup ~= 0\n"
     "    error('auspac_baseline ROW IG2: a MUP is set but AU_SD is not an exogenous of this model -- the calibration belongs to an IG2 model');\n"
     "end\n"
     "\ninnov0 = dseries(X0, last+1, exon);\n"),
])

# ---------------------------------------------------------------- 4. the calibrator: MUP beside YUP / NADD, both passes
edit('probes/unconditional_close.m', [
    ("inl_uc = find(strcmp(M_.param_names, 'au_nlive'), 1); PAIR = nan(2,4);\n",
     "inl_uc = find(strcmp(M_.param_names, 'au_nlive'), 1); PAIR = nan(2,6);\n"
     "% ⭐ ROW IG2 (register 1.-539): a THIRD scalar, MUP, on market potential (AU_QADJ_NM's projection), iterated only on a model whose market GVA is the\n"
     "% demand residual (AU_SD exogenous). YHAT = w*(log Q_NM - QN - QADJ), so raising QADJ by x lowers the market gap by w*x: mup += YHAT(T)/w.\n"
     "mupOn = ismember('AU_SD', M_.exo_names); wqn_uc = M_.params(strcmp(M_.param_names, 'au_w_qn_nm'));\n"),
    ("yup = 0; nadd = 0;\nfprintf(fid,'unconditional_close",
     "yup = 0; nadd = 0; mup = 0;\nfprintf(fid,'unconditional_close"),
    ("    M_.params = P0; setenv('AUSPAC_REBASE_YUP', sprintf('%.10g', yup)); setenv('AUSPAC_REBASE_NADD', sprintf('%.10g', nadd));\n",
     "    M_.params = P0; setenv('AUSPAC_REBASE_YUP', sprintf('%.10g', yup)); setenv('AUSPAC_REBASE_NADD', sprintf('%.10g', nadd)); setenv('AUSPAC_REBASE_MUP', sprintf('%.10g', mup));\n"),
    ("    g = @(v) sim0{v}(rs).data; yg = g('AU_Y_GAP'); ug = g('AU_U_GAP');\n",
     "    g = @(v) sim0{v}(rs).data; yg = g('AU_Y_GAP'); ug = g('AU_U_GAP'); mg = g('AU_YHAT_NM_DEM');\n"),
    ("    if abs(100*yg(end)) < 0.005 && abs(ug(end)) < 0.005, break, end\n",
     "    fprintf(fid,'     MUP %+12.8f | AU_YHAT_NM_DEM(T) x100 %+10.5f%s\\n', mup, 100*mg(end), repmat(' (MUP not iterated: pre-IG2 model)', 1, ~mupOn));\n"
     "    if abs(100*yg(end)) < 0.005 && abs(ug(end)) < 0.005 && (~mupOn || abs(100*mg(end)) < 0.005), break, end\n"),
    ("    nadd = nadd + 1.5*ug(end)/100;    % u = -100*N_LEVEL/(1-G), G = -0.5 (§1.-486): a negative u-gap lowers the employment target\n",
     "    nadd = nadd + 1.5*ug(end)/100;    % u = -100*N_LEVEL/(1-G), G = -0.5 (§1.-486): a negative u-gap lowers the employment target\n"
     "    if mupOn, mup = mup + mg(end)/wqn_uc; end   % ROW IG2\n"),
    ("PAIR(pass_uc,:) = [yup, nadd, 100*yg(end), ug(end)];\n",
     "PAIR(pass_uc,:) = [yup, nadd, 100*yg(end), ug(end), mup, 100*mg(end)];\n"),
    ("sim0 = sim0_on; it = it_on; yup = PAIR(1,1); nadd = PAIR(1,2); yg = PAIR(1,3)/100; ug = PAIR(1,4);   % the record below describes PASS 1\n",
     "sim0 = sim0_on; it = it_on; yup = PAIR(1,1); nadd = PAIR(1,2); yg = PAIR(1,3)/100; ug = PAIR(1,4); mup = PAIR(1,5); mg = PAIR(1,6)/100;   % the record below describes PASS 1\n"),
    ("if all(isfinite(PAIR(2,:))), fprintf(fcal,'YUP_REF=%.12g\\nNADD_REF=%.12g\\nterminal_REF_Y_GAP_pct=%+.6f\\nterminal_REF_U_GAP_pp=%+.6f\\n', PAIR(2,1), PAIR(2,2), PAIR(2,3), PAIR(2,4)); end\n",
     "if all(isfinite(PAIR(2,:))), fprintf(fcal,'YUP_REF=%.12g\\nNADD_REF=%.12g\\nterminal_REF_Y_GAP_pct=%+.6f\\nterminal_REF_U_GAP_pp=%+.6f\\n', PAIR(2,1), PAIR(2,2), PAIR(2,3), PAIR(2,4)); end\n"
     "if mupOn && all(isfinite(PAIR(2,:))), fprintf(fcal,'MUP_REF=%.12g\\nterminal_REF_YHAT_NM_DEM_x100=%+.6f\\n', PAIR(2,5), PAIR(2,6)); end   % ROW IG2 (register 1.-539)\n"
     "if mupOn, fprintf(fcal,'MUP=%.12g\\nterminal_YHAT_NM_DEM_x100=%+.6f\\n', PAIR(1,5), PAIR(1,6)); end\n"),
    ("fprintf(fid,'\\nCALIBRATED: AUSPAC_REBASE_YUP=%.10g AUSPAC_REBASE_NADD=%.10g ",
     "fprintf(fid,'\\nROW IG2 (register 1.-539): MUP=%.10g, terminal market gap x100 %+.6f%s\\n', mup, 100*mg(end), repmat(' (not iterated: pre-IG2 model)', 1, ~mupOn));\n"
     "fprintf(fid,'\\nCALIBRATED: AUSPAC_REBASE_YUP=%.10g AUSPAC_REBASE_NADD=%.10g "),
], sent=True)

# ---------------------------------------------------------------- 5. Check RC S5
edit('aux/check_rebase_calibration.py', [
    ("print('CHECK RC: PASS -- calibration fresh",
     "# ROW IG2 (register 1.-539): S5 -- a model whose market GVA is the demand residual (AU_SD declared in varexo) carries a CONVERGED MUP: the\n"
     "# terminal market demand gap is part of goal 1, at the same 0.01 bar as the other two.\n"
     "_vx = re.search(r'^varexo\\s*$(.*?)^;?\\s*$', open(os.path.join(ROOT, 'model', 'consumption_joint.mod'), encoding='utf-8').read(), re.M | re.S)\n"
     "if _vx and re.search(r'^\\s*AU_SD\\s*$', _vx.group(1), re.M):\n"
     "    _mu, _mg = get('MUP'), get('terminal_YHAT_NM_DEM_x100')\n"
     "    if _mu is None or _mg is None:\n"
     "        print('  ! S5 the model carries market GVA as the demand residual but the calibration has no MUP / terminal market gap -- re-run unconditional_close.m')\n"
     "        print('CHECK RC: FAIL'); sys.exit(1)\n"
     "    if abs(float(_mg)) > 0.01:\n"
     "        print('  ! S5 NOT CONVERGED: terminal market demand gap x100 %s (bar 0.01)' % _mg); print('CHECK RC: FAIL'); sys.exit(1)\n"
     "    print('  S5 PASS: MUP %s, terminal market demand gap x100 %s' % (_mu, _mg))\n"
     "print('CHECK RC: PASS -- calibration fresh"),
], sent=True)

# ---------------------------------------------------------------- 6. the sector probe: SD by the endogenous route, the wall ENFORCED
edit('probes/sector_layer_probe.m', [
    ("if has('AU_SD')\n    sd0 = G(sim0,'AU_SD'); tl0 = G(sim0,'AU_TLS');\n",
     "if has('AU_TLS')   % ROW IG2 (register 1.-539): AU_SD is EXOGENOUS since IG2, so it is read back through the ENDOGENOUS route AU_Q_WEDGE - AU_TLS -- a future edit that re-opened a leak shows here\n"
     "    sd0 = G(sim0,'AU_Q_WEDGE') - G(sim0,'AU_TLS'); tl0 = G(sim0,'AU_TLS'); sdmax = max(abs(sd0./yer));\n"),
    ("    fprintf(fid,'DISCREPANCY WALL (row IG2''s exit; NOT YET ENFORCED): max |AU_SD|/AU_YER on the no-shock path = %.3e against 1e-12 : %s\\n', wsd, ternary(wsd < 1e-12, 'PASS', 'FAIL'));\n",
     "    fprintf(fid,'DISCREPANCY no-shock: max |AU_SD|/AU_YER on the no-shock path = %.3e against 1e-12 : %s\\n', wsd, ternary(wsd < 1e-12, 'PASS', 'FAIL'));\n"),
    ("dsd = G(s3,'AU_SD') - sd0;", "dsd = (G(s3,'AU_Q_WEDGE') - G(s3,'AU_TLS')) - sd0; sdmax = max(sdmax, max(abs((G(s3,'AU_Q_WEDGE') - G(s3,'AU_TLS'))./G(s3,'AU_YER'))));"),
    ("(the wall on this arm, not yet enforced)\\n'", "(inside the ENFORCED wall below)\\n'"),
    ("    fprintf(fid,'  mining is NOT an arm here:",
     "    fprintf(fid,'DISCREPANCY WALL (S5, ENFORCED since ROW IG2): max |AU_SD|/AU_YER over the no-shock path and every leak arm = %.3e against 1e-12 : %s\\n', sdmax, ternary(sdmax < 1e-12, 'PASS', 'FAIL'));\n"
     "    fprintf(fid,'  mining is NOT an arm here:"),
], sent=True)

# ---------------------------------------------------------------- 7. Check SEC S5
edit('aux/check_sector_layer.py', [
    ("if F:\n    for f in F: print('  ! ' + f)\n    print('CHECK SEC: FAIL",
     "# ROW IG2 (register 1.-539): S5 -- THE DISCREPANCY WALL, ENFORCED. The probe reads AU_SD back through AU_Q_WEDGE - AU_TLS on the no-shock path and on\n"
     "# every leak arm; an absent line is a FAILURE, never a pass (an incomplete artefact is not a measurement).\n"
     "s5 = re.search(r'^DISCREPANCY WALL \\(S5, ENFORCED since ROW IG2\\): .*? = ' + num + r' against 1e-12 : (PASS|FAIL)$', t, re.M)\n"
     "if not s5: F.append('S5 the ENFORCED discrepancy wall line is ABSENT from the report')\n"
     "elif s5.group(2) != 'PASS' or float(s5.group(1)) >= 1e-12: F.append('S5 DISCREPANCY WALL: max |AU_SD|/AU_YER = %s (wall 1e-12)' % s5.group(1))\n"
     "if F:\n    for f in F: print('  ! ' + f)\n    print('CHECK SEC: FAIL"),
], sent=True)

# ---------------------------------------------------------------- 8. pilot WALL 1: AU_SD is data now; the residual and the gap are what the law must reproduce
edit('gates/pilot_gate.m', [
    ("           'AU_TLS', true; 'AU_SD', false; 'AU_GDPI_N', true};\n",
     "           'AU_TLS', true; 'AU_GDPI_N', true; ...\n"
     "           ... % ROW IG2 (register 1.-539): AU_SD is EXOGENOUS (data) since IG2; the market RESIDUAL and the demand gap DERIVED from it take its row\n"
     "           'AU_Q_NM', true; 'AU_YHAT_NM_DEM', false};\n"),
], sent=True)

# ---------------------------------------------------------------- 9. the coverage map
edit('aux/coverage_map_pin.txt', [
    ("ln_Q | AU_YER | SUBST | ⚠ CORRECTED 2026-09-22",
     "ln_Q | AU_YER | DDFORM | ⭐ ROW IG2 (register 1.-539): SUBST -> DDFORM. Market non-mining GVA is now the exact demand residual, so sum GVA = GDP(E) - TLS holds EXACTLY with AU_SD zero on the projection -- production's bottom-up direction (au_pac.mod:2552) made exact from the expenditure side, PEER-A's sfsup made single-sector; every sector gap now reaches GDP or displaces market GVA, none leaks. PREVIOUSLY SUBST, on the ground below: ⚠ CORRECTED 2026-09-22"),
    ("sup_rec_E |  | ABSENT | DESIGN: [R78 2026-09-22, was DEFERRED]",
     "sup_rec_E | AU_SD | DDFORM | ⭐ ROW IG2 (register 1.-539): ABSENT -> DDFORM. AU_SD = 0 on every projection IS the supply-side reconciliation: production's sup_rec_E carries the eps_q / eps_nmk supply shocks into GDP(E); here market GVA is the residual, so no supply move can open a gap between the two measures. PREVIOUSLY ABSENT, on the ground below: DESIGN: [R78 2026-09-22, was DEFERRED]"),
], sent=True)
print('apply_IG2: DONE')
