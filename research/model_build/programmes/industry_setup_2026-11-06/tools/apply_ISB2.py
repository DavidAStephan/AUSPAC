#!/usr/bin/env python3
"""apply_ISB2.py -- programme IS batch B, the landing batch after B1's bisection (PREREG_ISB.md Addenda B-C): rows IS6 and IS8 on a tree.
  IS6  the AU_QN_G_L history reads au_n_gi from nmk_io_contents() (build_dbase.m), as the joint does since ROW IS2 (Check H's OPEN row)
  IS8  the import-demand index AU_IAD_L un-blends its EXPORT leg (review M5; the measurement §1.-1101 (3) left owed): resource, non-resource non-farm
       and farm exports at the IO bridge's within-leg value shares (s_xres_val, s_xag_val) and import contents (imp_xres, imp_xoth, imp_xag). The leg
       total w_iad_x is kept (so production's CHECK A/B/D and the AU_G_IAD seam are untouched); the non-farm weight is the residual so the three add
       to it exactly. The leg SHARES stay the reference's typed w_* (the other half of (3), disclosed); the consumption leg is NOT split (AU_C_RENT_K
       is built after the index, in supply.m, and has no 1993Q1 -- disclosed); the energy index is unchanged (no energy sub-split on the bridge).
       build_dbase.m moves the BOP export split ahead of the index (it reads only the BOP file, AU_X and AU_X_AG).
Usage: python3 apply_ISB2.py --root <tree>. Every anchor is asserted exactly once; nothing is written unless every edit applies."""
import os, sys
root = sys.argv[sys.argv.index('--root') + 1]
E = {}
def ed(path, old, new): E.setdefault(path, []).append((old, new))
T6 = 'ROW IS6 (programme IS batch B, register §1.-1141)'
T8 = 'ROW IS8 (programme IS batch B, register §1.-1141; review M5)'

# ------------------------------------------------------------------ IS6: build_dbase.m
p = 'auspac/data/build_dbase.m'
ed(p, """for f = {'rho_ig','b_ig','delta_k_g','rho_nt','kappa_qk_g','chi_gnmk','w_nm_g','n_gi'}
    f5.(f{1}) = pprod(f{1});
end
""", """for f = {'rho_ig','b_ig','delta_k_g','rho_nt','kappa_qk_g','chi_gnmk','w_nm_g','n_gi'}
    f5.(f{1}) = pprod(f{1});
end
f5.n_gi = getfield(nmk_io_contents(), 'gi');   % """ + T6 + """: the joint's au_n_gi (ROW IS2); [superseded 2026-11-06] pprod('n_gi'), the s_n-scaled 0.019175
""")

# ------------------------------------------------------------------ IS8: build_dbase.m -- the export split moves ahead of the index
BLOCK = """BG3  = auspac_cut(readtable(fullfile(root, '..', '..', 'data', 'abs_bop_goods_exports_cvm_2026q2.csv'), 'TextType', 'string', 'Delimiter', ','), 'abs_bop_goods_exports_cvm_2026q2.csv');
bk3  = @(s) str2double(extractBefore(s, 5))*4 + str2double(extractAfter(s, 6)) - 1;   % '2026-Q1' -> the qkey of 2026Q1
xr3  = zeros(numel(mk), 1);
for it3 = [1400 1450 1500]
    r3 = BG3.DATA_ITEM == it3 & ~ismissing(BG3.OBS_VALUE);
    assert(sum(r3) > 100, 'build_dbase ROW IG3: BOP item %d has only %d observations', it3, sum(r3));
    xr3 = xr3 + align_on(bk3(BG3.TIME_PERIOD(r3)), BG3.OBS_VALUE(r3), mk);
end
AU_X_RES = xr3 / M_PER_BN;                          % $m -> $bn, NaN wherever any of the three items is missing
AU_X_NR  = AU_X - AU_X_RES - AU_X_AG;   % ROW FS3 (R414, register §1.-1136): non-resource NON-FARM exports
"""
ed(p, "% ⭐ ROW IS3 (programme IS, register §1.-1139): the resource / non-resource export split (ROW IG3, unchanged), built here so AU_YHAT_DOM can read it\n" + BLOCK,
      "% ⭐ ROW IS3 (programme IS, register §1.-1139): AU_YHAT_DOM reads the resource / non-resource export split, built above the import-demand index since " + T8 + "\n")
ed(p, "iadw     = iad_weights();\nAU_IAD_L = iadw.c   *log(AU_HH_COR)",
      "% ⭐ " + T8 + ": the resource / non-resource / farm export split (ROW IG3, unchanged), built HERE because the index's export leg reads it\n"
      + BLOCK + "iadw     = iad_weights();\nAU_IAD_L = iadw.c   *log(AU_HH_COR)")
ed(p, "+ iadw.ih  *log(AU_IH)     + iadw.g   *log(AU_G)     + iadw.x  *log(AU_X) ...\n         + iadw.ig  *log(AU_IG);",
      "+ iadw.ih  *log(AU_IH)     + iadw.g   *log(AU_G) ...\n         + iadw.xres*log(AU_X_RES) + iadw.xnr*log(AU_X_NR) + iadw.xag*log(AU_X_AG) ...   % " + T8 + "\n         + iadw.ig  *log(AU_IG);")

# ------------------------------------------------------------------ IS8: iad_weights.m
p = 'auspac/iad_weights.m'
ed(p, "w.ig   =  mu_ig*w_gi / N;              % ⭑ un-folded; == production's w_iad_ne_ig exactly\n",
      """w.ig   =  mu_ig*w_gi / N;              % ⭑ un-folded; == production's w_iad_ne_ig exactly
% ⭐ """ + T8 + """: the export leg UN-BLENDED within itself, READ from the bridge
% (data/io_bridge_coefficients.csv): value shares s_xres_val / s_xag_val and import contents imp_xres / imp_xag / imp_xoth. The leg total w.x is kept;
% the non-farm weight is the residual, so the three add to w.x exactly (the bridge's 6-decimal rows rebuild mu_x to 3e-7, asserted below 1e-5).
% Per $ against the blend: resource 0.63x, farm 1.17x, non-resource non-farm 1.41x. [superseded 2026-11-06, ROW IS8] one blended mu_x on AU_X.
bc = readtable(fullfile(fileparts(fileparts(mfilename('fullpath'))), 'data', 'io_bridge_coefficients.csv'), 'TextType', 'string');
bv = @(k) bc.value(find(bc.coefficient == k, 1));
sx_res = bv('s_xres_val'); sx_ag = bv('s_xag_val'); mx_res = bv('imp_xres'); mx_ag = bv('imp_xag'); mx_oth = bv('imp_xoth');
assert(abs(sx_res*mx_res + sx_ag*mx_ag + (1 - sx_res - sx_ag)*mx_oth - mu_x) < 1e-5, 'iad_weights ROW IS8: the export sub-contents do not rebuild mu_x');
w.xres = w.x*sx_res*mx_res/mu_x;
w.xag  = w.x*sx_ag*mx_ag/mu_x;
w.xnr  = w.x - w.xres - w.xag;
""")

# ------------------------------------------------------------------ IS8: imports.mod
p = 'auspac/blocks/imports.mod'
ed(p, "AU_X\nAU_IG          // M5 STEP B+C: the un-folded ig leg of the iad index",
      "AU_X\nAU_X_RES       // " + T8 + ": the export leg un-blended\nAU_X_NR\nAU_X_AG\nAU_IG          // M5 STEP B+C: the un-folded ig leg of the iad index")
ed(p, "w_iad_c w_iad_ibnm w_iad_ibm w_iad_ih w_iad_g w_iad_x w_iad_ig\n;",
      "w_iad_c w_iad_ibnm w_iad_ibm w_iad_ih w_iad_g w_iad_x w_iad_ig\nmu_iad_xres mu_iad_xag iad_sx_res iad_sx_ag w_iad_xres w_iad_xnr w_iad_xag   // " + T8 + "\n;")
ed(p, "w_iad_ig   =  mu_iad_ig*iad_w_gi / N_iad_tw;   // == production's w_iad_ne_ig = 0.045731149318288825\n",
      """w_iad_ig   =  mu_iad_ig*iad_w_gi / N_iad_tw;   // == production's w_iad_ne_ig = 0.045731149318288825
// ⭐ """ + T8 + """: the export leg un-blended at the bridge's within-leg value shares and import contents (io_bridge s_xres_val,
// s_xag_val, imp_xres, imp_xag); the leg total w_iad_x is kept and the non-farm weight is the residual. LOCKSTEP with ../iad_weights.m (imports.m
// CHECK C asserts the three to 1e-14; pilot_gate WALL 10 inverts res_AU_IAD_L to machine zero).
mu_iad_xres = 0.076664;    // io_bridge imp_xres
mu_iad_xag  = 0.141590;    // io_bridge imp_xag
iad_sx_res  = 0.515788;    // io_bridge s_xres_val
iad_sx_ag   = 0.040509;    // io_bridge s_xag_val
w_iad_xres = w_iad_x*iad_sx_res*mu_iad_xres/mu_iad_x;
w_iad_xag  = w_iad_x*iad_sx_ag*mu_iad_xag/mu_iad_x;
w_iad_xnr  = w_iad_x - w_iad_xres - w_iad_xag;
""")
ed(p, "+ w_iad_ih*log(AU_IH) + w_iad_g*log(AU_G) + w_iad_x*log(AU_X)\n           + w_iad_ig*log(AU_IG)\n           + res_AU_IAD_L;",
      "+ w_iad_ih*log(AU_IH) + w_iad_g*log(AU_G)\n           + w_iad_xres*log(AU_X_RES) + w_iad_xnr*log(AU_X_NR) + w_iad_xag*log(AU_X_AG)   // " + T8 + "\n           + w_iad_ig*log(AU_IG)\n           + res_AU_IAD_L;")

# ------------------------------------------------------------------ IS8: imports.m CHECK C
p = 'auspac/blocks/imports.m'
ed(p, "okC  = max(abs(W6 - [iw.c iw.ibnm iw.ibm iw.ih iw.g iw.x iw.ig])) < 1e-14;",
      "okC  = max(abs(W6 - [iw.c iw.ibnm iw.ibm iw.ih iw.g iw.x iw.ig])) < 1e-14;\n"
      "WX = [pval('w_iad_xres') pval('w_iad_xnr') pval('w_iad_xag')];   % " + T8 + ": the export leg's three sub-weights\n"
      "okC  = okC && max(abs(WX - [iw.xres iw.xnr iw.xag])) < 1e-14 && abs(sum(WX) - pval('w_iad_x')) < 1e-14;\n"
      "assert(okC, 'imports CHECK C: the .mod index weights (incl. the ROW IS8 export split) disagree with ../iad_weights.m');")

new = {}
for path, edits in E.items():
    t = open(os.path.join(root, path)).read()
    for old, nw in edits:
        c = t.count(old); assert c == 1, '%s: anchor found %d times: %r' % (path, c, old[:90]); t = t.replace(old, nw)
    new[path] = t
for path, t in new.items():
    open(os.path.join(root, path), 'w').write(t); print('apply_ISB2: %-45s %2d edits' % (path, len(E[path])))
print('apply_ISB2: DONE')
