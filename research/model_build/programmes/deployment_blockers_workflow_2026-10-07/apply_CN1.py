#!/usr/bin/env python3
"""apply_CN1.py -- ROW CN1 (register §1.-785; PREREG_CN1.md): AUD commodity income in gap form. (1) installs
auspac/model/apply_commodity_aud_income.m from staged/; (2) wires it into build_joint.m / build_joint_pf.m right after
apply_dwelling_expected_inflation (DW1 must have landed); (3) extends auspac_baseline's all-gap-terms-off reference fill (DW1's) with the gate
au_cnx_on and the column X_AU_SREF = the all-off no-shock AU_S_GAP + AU_S_BAR (v2, the real exchange rate). Anchors asserted once. Usage: python3 apply_CN1.py [--root <auspac dir>]"""
import sys, pathlib, shutil
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
def rep(rel, old, new):
    p = root / rel; s = p.read_text(encoding='utf-8'); assert s.count(old) == 1, (rel, old[:90]); p.write_text(s.replace(old, new), encoding='utf-8'); print('edited', p)
shutil.copy(HERE / 'staged' / 'apply_commodity_aud_income.m', root / 'model' / 'apply_commodity_aud_income.m'); print('installed apply_commodity_aud_income.m')
rep('model/build_joint.m',
    "apply_dwelling_expected_inflation(fullfile(root, 'model', 'consumption_joint.mod'), root);   % ROW DW1 (register §1.-784): dwelling real rates on expected inflation, gap form\n",
    "apply_dwelling_expected_inflation(fullfile(root, 'model', 'consumption_joint.mod'), root);   % ROW DW1 (register §1.-784): dwelling real rates on expected inflation, gap form\n"
    "apply_commodity_aud_income(fullfile(root, 'model', 'consumption_joint.mod'), root);   % ROW CN1 (register §1.-785): AUD commodity income, gap form\n")
rep('model/build_joint_pf.m',
    "apply_dwelling_expected_inflation(fullfile(root, 'model', 'consumption_joint_pf.mod'), root);   % ROW DW1 (register §1.-784)\n",
    "apply_dwelling_expected_inflation(fullfile(root, 'model', 'consumption_joint_pf.mod'), root);   % ROW DW1 (register §1.-784)\n"
    "apply_commodity_aud_income(fullfile(root, 'model', 'consumption_joint_pf.mod'), root);   % ROW CN1 (register §1.-785)\n")
B = 'parity/auspac_baseline.m'
rep(B, "jrp = find(strcmp(exon, 'X_AU_RPREF'), 1); jpw = find(strcmp(exon, 'X_AU_PIWEDGE'), 1); jpl = find(strcmp(exon, 'X_AU_PIWEDGE_L'), 1);\n"
       "if ~isempty(jrp) || ~isempty(jpw)\n",
       "jrp = find(strcmp(exon, 'X_AU_RPREF'), 1); jpw = find(strcmp(exon, 'X_AU_PIWEDGE'), 1); jpl = find(strcmp(exon, 'X_AU_PIWEDGE_L'), 1);\n"
       "jer = find(strcmp(exon, 'X_AU_SREF'), 1);   % ROW CN1 (register §1.-785): the reference REAL exchange rate, same all-off simulation\n"
       "if ~isempty(jrp) || ~isempty(jpw) || ~isempty(jer)\n")
rep(B, "assert(~isempty(jpl), 'auspac_baseline ROW DW1: X_AU_PIWEDGE without X_AU_PIWEDGE_L'); end\n",
       "assert(~isempty(jpl), 'auspac_baseline ROW DW1: X_AU_PIWEDGE without X_AU_PIWEDGE_L'); end\n"
       "    if ~isempty(jer), gnm{end+1} = 'au_cnx_on'; end\n")
rep(B, "        innov0 = dseries(X0, last+1, exon);\n    else\n        if ~isempty(jrp), fprintf('auspac_baseline ROW DB5.3: a forward model is loaded",
       "        if ~isempty(jer)\n"
       "            X0(:, jer) = sref.AU_S_GAP.data(ilast + (1:T)) + sref.AU_S_BAR.data(ilast + (1:T));\n"
       "            fprintf('auspac_baseline ROW CN1: X_AU_SREF filled from the all-terms-off no-shock path (Q1 %.4f, Q%d %.4f)\\n', X0(1, jer), T, X0(T, jer));\n"
       "        end\n"
       "        innov0 = dseries(X0, last+1, exon);\n    else\n        if ~isempty(jrp), fprintf('auspac_baseline ROW DB5.3: a forward model is loaded")
