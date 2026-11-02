#!/usr/bin/env python3
"""apply_CT.py -- TEST ROW CT (register §1.-1118): the income ratio on actual income, re-derived PV legs, gap form; the real-wealth leg behind a switch. Clone only. Anchors asserted."""
import os, sys, shutil, importlib.util
root = sys.argv[sys.argv.index('--root') + 1]; src = os.path.dirname(os.path.abspath(__file__)); RHO = 0.9636
def sub(rel, a, b, n=1):
    f = os.path.join(root, rel); s = open(f, encoding='utf-8').read(); assert s.count(a) == n, (rel, a[:70], s.count(a)); open(f, 'w', encoding='utf-8').write(s.replace(a, b))
def suball(rel, a, b):
    f = os.path.join(root, rel); s = open(f, encoding='utf-8').read(); assert s.count(a) >= 1, (rel, a); open(f, 'w', encoding='utf-8').write(s.replace(a, b))
os.chdir(os.path.dirname(root.rstrip('/')))   # the clone's repo root, for ct_pvw's relative reads
sp = importlib.util.spec_from_file_location('ct_pvw', os.path.join(src, 'tools', 'ct_pvw.py')); C = importlib.util.module_from_spec(sp); sp.loader.exec_module(C)
W0 = C.pvw(C.pp('rho_yh_aux'), 0.223, 54.9); assert max(abs(W0[C.ix[k]] - v) for k, v in C.LIT.items()) < 1e-10; C.P['a_yh_y'] = 0.0; C.P['a_yh_u'] = 0.0; W = C.pvw(RHO, 0.223, 54.9)
for k, v in C.LIT.items():
    a, b = '%.12f' % abs(v), '%.12f' % abs(W[C.ix[k]]); [suball(r, a, b) for r in ('blocks/consumption.mod', 'blocks/consumption.m')]
sub('blocks/consumption.m', "yh(t) = port.rho_yh_aux*yh(t-1) + port.a_yh_y*ygap(t-1) + port.a_yh_u*(ugap(t-1)/100);", "yh(t) = pj0('rho_yh_aux')*yh(t-1) + pj0('a_yh_y')*ygap(t-1) + pj0('a_yh_u')*(ugap(t-1)/100);   % TEST ROW CT: the record's history")
a = "pprod = @(nm) PJ.param(find(strcmp({PJ.param.name}, nm), 1)).value;\n"
sub('blocks/consumption.m', a, a + "pj0 = pprod;\npprod = auspac_income_rho_lookup(pprod);   % TEST ROW CT (register §1.-1118)\n")
shutil.copy(os.path.join(src, 'auspac_income_rho_lookup.m'), os.path.join(root, 'auspac_income_rho_lookup.m'))
shutil.copy(os.path.join(src, 'apply_income_ratio_gap.m'), os.path.join(root, 'model', 'apply_income_ratio_gap.m'))
a = "apply_import_income_gap(fullfile(root, 'model', 'consumption_joint.mod'), root);"
sub('model/build_joint.m', a, a + "\napply_income_ratio_gap(fullfile(root, 'model', 'consumption_joint.mod'), root);   % TEST ROW CT\n%")
a = "apply_import_income_gap(fullfile(root, 'model', 'consumption_joint_pf.mod'), root);"
sub('model/build_joint_pf.m', a, a + "\napply_income_ratio_gap(fullfile(root, 'model', 'consumption_joint_pf.mod'), root);   % TEST ROW CT\n%")
B = 'parity/auspac_baseline.m'
sub(B, "if ~isempty(jrp) || ~isempty(jpl)   % R367", "jyh = find(strcmp(exon, 'X_AU_YHREF'), 1); jpc = find(strcmp(exon, 'X_AU_PCREF'), 1);   % TEST ROW CT\nif ~isempty(jrp) || ~isempty(jpl)   % R367")
sub(B, "if ~isempty(jpl), gnm{end+1} = 'au_dwei_on'; end\n", "if ~isempty(jpl), gnm{end+1} = 'au_dwei_on'; end; if ~isempty(jyh), gnm{end+1} = 'au_cty_on'; gnm{end+1} = 'au_ctw_on'; end\n")
sub(B, "        innov0 = dseries(X0, last+1, exon);\n    else\n        if ~isempty(jrp), fprintf('auspac_baseline ROW DB5.3: a forward",
    "        if ~isempty(jyh)   % TEST ROW CT\n            yd = sref.AU_YH_DIS_REP.data; X0(:, jyh) = yd(ilast + (1:T));\n"
    "            rr = (sref.AU_P_C_L.data + sref.AU_P_STAR_L.data + sref.AU_PADJ_C.data - sref.AU_P_QNM_L.data)/100; X0(:, jpc) = rr(ilast + (0:T-1));\n        end\n"
    "        innov0 = dseries(X0, last+1, exon);\n    else\n        if ~isempty(jrp), fprintf('auspac_baseline ROW DB5.3: a forward")
sub('probes/sdn_share_path.m', 'while dmax > 1e-11 && n < 12', 'while dmax > 1e-11 && n < 24')   # the income feedback slows the fixed point
print('apply_CT: PV legs at rho %.4f (yh %+.4f), gap-form income ratio, wealth switch' % (RHO, W[C.ix['yh_ratio_hat']]))
