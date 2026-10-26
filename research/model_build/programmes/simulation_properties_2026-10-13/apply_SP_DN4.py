#!/usr/bin/env python3
"""apply_SP_DN4.py -- ROW SP.DN4 (R349, register §1.-1038; PREREG_SP_D.md; SCOPE_SP_D_N4_N6.md N4): AU_PIW_GAP's history is the live LAW evaluated on the data,
  AU_PIW_GAP = 100*(diff(log(AU_W)) - diff(AU_PROD_LAB)) - AU_PIBAR      (consumption_joint.mod AU_PIW_LIVE, prices.mod:871; AU_PROD_LAB = AU_EFF_L + AU_LSUP_L - AU_NSUP_L)
not 100*dlog(AU_W) less its sample mean (R272: history = actual data). All three inputs are dbase series, so res_AU_PIW_GAP == 0 on history by construction.
Edits: data/build_dbase.m (the construction, after the trend labour inputs exist: ~line 791; the old demeaned line stays, marked [superseded]; switch AUSPAC_DN4_PIW_GAP,
default ON, '0' reproduces the record -- control C0), blocks/prices.m (control SP.DN4-C1 beside the AU_PQ_HAT history: the law to 1e-12 over the WHOLE series against
dbase.AU_PROD_LAB, res_AU_PIW_GAP absent or zero; it fails on the old history), blocks/prices.mod (the stale P50 COMMENT only -- no equation text).
NOTE the scope placed the AU_PROD_LAB identity at build_dbase.m:789-791; AU_PROD_LAB itself is materialised in blocks/supply.m:1455, build_dbase has its three
components (AU_EFF_L, AU_LSUP_L, AU_NSUP_L at :789-791), so the construction uses those. Readers of AU_PIW_GAP (dwelling_deflator.m, dwelling.m C2, prices.m) take it from the dbase.
Independent of the other SP.D scripts (build_dbase.m / prices.m / prices.mod anchors disjoint). Usage: apply_SP_DN4.py [--root <auspac>] [--dry]."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; E = {}
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_DN4: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
BD, PM, PD = 'data/build_dbase.m', 'blocks/prices.m', 'blocks/prices.mod'
for rel in (BD, PM, PD): assert 'ROW SP.DN4' not in (root / rel).read_text(encoding='utf-8'), 'apply_SP_DN4: sentinel present in ' + rel
rep(BD, "%                DOMINANT price-target loading a_pQ_w = 0.4367 on pi_w_gap.\n",
        "%                DOMINANT price-target loading a_pQ_w = 0.4367 on pi_w_gap.\n"
        "% ⭐ ROW SP.DN4 (R349, register §1.-1038): [superseded 2026-10-27] the \"demeaned\" definition above -- the history is now the live LAW on the data, 100*(dlog AU_W - d AU_PROD_LAB) - AU_PIBAR,\n"
        "%   built where the trend labour inputs exist (below, after AU_EFF_L); AUSPAC_DN4_PIW_GAP=0 keeps the demeaned form (control C0).\n")
rep(BD, "AU_PIW_GAP  = pi_w_q - mean(pi_w_q, 'omitnan');\n",
        "AU_PIW_GAP  = pi_w_q - mean(pi_w_q, 'omitnan');   % [superseded 2026-10-27, row SP.DN4] wage growth less its sample mean; overwritten below (AUSPAC_DN4_PIW_GAP ~= '0') by the law on the data\n")
rep(BD, "AU_EFF_L   = lEbar;                                                      % log trend efficiency\n",
        "AU_EFF_L   = lEbar;                                                      % log trend efficiency\n"
        "% ⭐ ROW SP.DN4 (R349, register §1.-1038; PREREG_SP_D.md): AU_PIW_GAP = the LAW (consumption_joint.mod AU_PIW_LIVE) EVALUATED ON THE DATA: 100*(dlog AU_W - d AU_PROD_LAB) - AU_PIBAR, with\n"
        "% AU_PROD_LAB = AU_EFF_L + AU_LSUP_L - AU_NSUP_L (supply.m:1455 materialises the same identity). All inputs are step-1 series, so res_AU_PIW_GAP is identically zero on history. NaN where an\n"
        "% input is NaN. [superseded 2026-10-27, row SP.DN4] 100*dlog(AU_W) less its sample mean (above). The COVID trend steps in AU_PROD_LAB (-3.49 / +5.08 / -1.37 %/q) are in the data.\n"
        "if ~strcmp(getenv('AUSPAC_DN4_PIW_GAP'), '0')\n"
        "    dn4_pl = AU_EFF_L + AU_LSUP_L - AU_NSUP_L;\n"
        "    AU_PIW_GAP = [NaN; 100*(diff(log(AU_W)) - diff(dn4_pl))] - AU_PIBAR;\n"
        "    dn4_f = isfinite(AU_PIW_GAP);\n"
        "    assert(nnz(dn4_f) > auspac_min_obs(100), 'build_dbase ROW SP.DN4: the wage-gap law covers only %d quarters', nnz(dn4_f));\n"
        "    fprintf('build_dbase ROW SP.DN4: AU_PIW_GAP = 100*(dlog AU_W - d AU_PROD_LAB) - AU_PIBAR on the data -- %d quarters, mean %+.4f sd %.4f %%/q (the demeaned form had sd %.4f)\\n', ...\n"
        "        nnz(dn4_f), mean(AU_PIW_GAP(dn4_f)), std(AU_PIW_GAP(dn4_f)), std(pi_w_q(isfinite(pi_w_q))));\n"
        "end\n")
rep(PM, "Up = dbase.AU_U_GAP.data; Wp = dbase.AU_PIW_GAP.data;\n",
        "Up = dbase.AU_U_GAP.data; Wp = dbase.AU_PIW_GAP.data;\n"
        "% ⭐ CONTROL SP.DN4-C1 (R349, register §1.-1038): AU_PIW_GAP's history IS the joint law (prices.mod AU_PIW_LIVE) evaluated on dbase.AU_W, dbase.AU_PROD_LAB (supply, 4c) and AU_PIBAR, to 1e-12 over\n"
        "% the WHOLE series (same finite set), and res_AU_PIW_GAP is absent or zero. It fails on the demeaned history (AUSPAC_DN4_PIW_GAP=0 skips it). B1: 1995Q1+ mean +0.0104, sd 1.0884, launch +0.5444.\n"
        "if ~strcmp(getenv('AUSPAC_DN4_PIW_GAP'), '0')\n"
        "    dn4_law = [NaN; 100*(diff(log(dbase.AU_W.data)) - diff(dbase.AU_PROD_LAB.data))] - dbase.AU_PIBAR.data;\n"
        "    assert(isequal(isfinite(dn4_law), isfinite(Wp)), 'prices ROW SP.DN4 (C1): AU_PIW_GAP and its law are finite on different quarters');\n"
        "    dn4_d = max(abs(Wp(isfinite(Wp)) - dn4_law(isfinite(Wp))));\n"
        "    assert(dn4_d < 1e-12, 'prices ROW SP.DN4 (C1): AU_PIW_GAP is not 100*(dlog AU_W - d AU_PROD_LAB) - AU_PIBAR (max |diff| %.3e) -- the history is not the live law', dn4_d);\n"
        "    if any(strcmp(dbase.name, 'res_AU_PIW_GAP')), assert(max(abs(dbase.res_AU_PIW_GAP.data(isfinite(dbase.res_AU_PIW_GAP.data)))) < 1e-12, 'prices ROW SP.DN4 (C1): res_AU_PIW_GAP is on the dbase and not zero'); end\n"
        "    dn4_i95 = find(dbase.dates == dates('1995Q1'), 1); dn4_w = Wp(dn4_i95:end); dn4_w = dn4_w(isfinite(dn4_w));\n"
        "    fprintf('prices ROW SP.DN4 (C1): AU_PIW_GAP == the law to %.1e over %d quarters; 1995Q1+ mean %+.4f sd %.4f, launch %+.4f %%/q\\n', dn4_d, nnz(isfinite(Wp)), mean(dn4_w), std(dn4_w), Wp(find(isfinite(Wp), 1, 'last')));\n"
        "end\n")
rep(PD, "  // consistent construction nets it: mean +0.025 ≈ 0, corr 0.9988 with the dbase's\n  // demeaned series.\n",
        "  // consistent construction nets it: mean +0.025 ≈ 0, corr 0.9988 with the dbase's\n  // demeaned series.\n"
        "  // ROW SP.DN4 (R349, register 1.-1038): the dbase history of AU_PIW_GAP is now THIS law evaluated on the data (build_dbase.m), not the demeaned series. The numbers above are\n"
        "  // superseded: they predate SP.H7 (measured before AU_W became compensation per employee); on the record 1995Q1+ the law has mean +0.0104, sd 1.0884.\n")
if DRY: print('apply_SP_DN4: DRY -- all anchors found once; %s' % ', '.join(sorted(E)))
else:
    for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_DN4: edited', root / rel)
