#!/usr/bin/env python3
"""apply_SP_H3.py -- ROW SP.H3 (PREREG_SP_H3.md; audit H3 under R272/R277): the nominal EXPENDITURE layer on the ABS 5206 implicit price deflators. In
build_sector_layer.m the price add-factors of government consumption (new AU_PADJ_G, GG FCE IPD), public investment (new AU_PADJ_IG, public GFCF IPD),
business investment (AU_PADJ_IB) and imports (AU_PADJ_IMP) become TIME-VARYING on history (100*log IPD - its reference-year mean - the model's price level,
carried flat beyond the data; held on the projection) -- the IG7a pattern of AU_PADJ_C. The business-investment and import LAWS are untouched (R282/R283).
Identities: AU_EN_G / AU_EN_IG read AU_PADJ_G / AU_PADJ_IG in place of AU_PADJ_NMK. Usage: apply_SP_H3.py [--root <auspac>] [--dry]."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; E = {}
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_H3: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
SL, IM, IX = 'data/build_sector_layer.m', 'simulation/identities/model.inc', 'simulation/identities/exogenous.inc'
s0 = (root / SL).read_text(encoding='utf-8')
assert 'AU_PADJ_AG' in s0, 'apply_SP_H3: SP.H2b is not applied'
assert 'ROW SP.H3' not in s0, 'apply_SP_H3: sentinel present'
rep(SL, "PL.AG = PL.NM; PA.AG = pa_ag; dbase.AU_PADJ_AG = dseries(pa_ag, d0, 'AU_PADJ_AG');\n",
        "PL.AG = PL.NM; PA.AG = pa_ag; dbase.AU_PADJ_AG = dseries(pa_ag, d0, 'AU_PADJ_AG');\n"
        "% ⭐ ROW SP.H3 (register §1.-929, audit H3): the nominal EXPENDITURE layer on the ABS 5206 implicit price deflators. Government consumption and public\n"
        "% investment were priced at the non-market VA price, business investment and imports at their LAW levels (parked on the laws, R282/R283); each now\n"
        "% reads a TIME-VARYING add-factor on history = 100*log IPD - its reference-year mean - the model's price level, carried flat beyond the data and held on\n"
        "% the projection (the IG7a pattern of AU_PADJ_C). The laws are untouched; only this layer reads the add-factors. [superseded 2026-10-20, row SP.H3]\n"
        "% constant add-factors (AU_PADJ_NMK for G and IG).\n"
        "h3_T = auspac_cut(readtable(fullfile(root, '..', 'data', 'abs_expenditure_deflators_q.csv'), 'TextType', 'string'), 'abs_expenditure_deflators_q.csv');\n"
        "[h3_tf, h3_lo] = ismember(dq, h3_T.date);\n"
        "PL.G = PL.NMK; PL.IG = PL.NMK;\n"
        "for h3_c = {{'G', 'ipd_g', 'AU_PADJ_G'}, {'IG', 'ipd_ig', 'AU_PADJ_IG'}, {'IB', 'ipd_ib', 'AU_PADJ_IB'}, {'IMP', 'ipd_m', 'AU_PADJ_IMP'}}\n"
        "    h3 = h3_c{1}; h3_l = nan(n, 1); h3_l(h3_tf) = 100*log(h3_T.(h3{2})(h3_lo(h3_tf)));\n"
        "    assert(all(isfinite(h3_l(rw))), 'build_sector_layer ROW SP.H3: %s does not cover the reference year', h3{2});\n"
        "    h3_pa = h3_l - mean(h3_l(rw)) - PL.(h3{1}); h3_f1 = find(isfinite(h3_pa), 1); h3_f2 = find(isfinite(h3_pa), 1, 'last');\n"
        "    assert(~isempty(h3_f1) && h3_f2 - h3_f1 > auspac_min_obs(100), 'build_sector_layer ROW SP.H3: %s and the model price overlap in too few quarters', h3{2});\n"
        "    h3_pa(1:h3_f1-1) = h3_pa(h3_f1); h3_pa(h3_f2+1:end) = h3_pa(h3_f2);\n"
        "    PA.(h3{1}) = h3_pa; dbase.(h3{3}) = dseries(h3_pa, d0, h3{3});\n"
        "    fprintf('build_sector_layer ROW SP.H3: %s time-varying on history (%s..%s), range %+.3f..%+.3f; held at %+.4f\\n', h3{3}, char(dq(h3_f1)), char(dq(h3_f2)), min(h3_pa), max(h3_pa), h3_pa(end));\n"
        "end\n")
rep(SL, "g('AU_G').*px('NMK'), g('AU_IG').*px('NMK'),", "g('AU_G').*px('G'), g('AU_IG').*px('IG'),")
rep(IM, "AU_EN_G = AU_G*exp((AU_P_QG_L + AU_P_STAR_L + AU_PADJ_NMK)/100);   // government consumption at the non-market deflator, as production\n",
        "AU_EN_G = AU_G*exp((AU_P_QG_L + AU_P_STAR_L + AU_PADJ_G)/100);   // ROW SP.H3: government consumption at the non-market price plus a time-varying add-factor = the GG FCE IPD on history, held on the projection\n")
rep(IM, "AU_EN_IG = AU_IG*exp((AU_P_QG_L + AU_P_STAR_L + AU_PADJ_NMK)/100);   // government investment: the same deflator (production's proxy)\n",
        "AU_EN_IG = AU_IG*exp((AU_P_QG_L + AU_P_STAR_L + AU_PADJ_IG)/100);   // ROW SP.H3: public investment, the same with the public GFCF IPD on history\n")
rep(IX, "\tAU_PADJ_AG\n", "\tAU_PADJ_AG\n\tAU_PADJ_G\n\tAU_PADJ_IG\n")
# ---- fiscal.m reproduces the nominal layer at its launch quarter e7t1 (it runs before build_sector_layer's final pass; CONTROL C-SHE locks the two):
#      the same time-varying add-factors, same reference year, same carry rule (PREREG_SP_H3 Addendum A)
FS = 'blocks/fiscal.m'
rep(FS, "d2v_px = @(f, pa) exp((d2v_PL.(f)(e7t1) + pa)/100);\n",
        "% ⭐ ROW SP.H3 (register §1.-929): build_sector_layer.m's time-varying expenditure add-factors for G, IG, IB and IMP, reproduced at e7t1 (the same\n"
        "% reference-year mean and boundary-carry rule), so au_she_gx0 equals AU_SHE_G + AU_SHE_IG at e7t1 (CONTROL C-SHE).\n"
        "h3_T = auspac_cut(readtable(fullfile('..', '..', 'data', 'abs_expenditure_deflators_q.csv'), 'TextType', 'string'), 'abs_expenditure_deflators_q.csv');\n"
        "[h3_tf, h3_lo] = ismember(d2v_dq, h3_T.date); d2v_PL.G = d2v_PL.NMK; d2v_PL.IG = d2v_PL.NMK; h3_t1 = struct();\n"
        "for h3_c = {{'G', 'ipd_g'}, {'IG', 'ipd_ig'}, {'IB', 'ipd_ib'}, {'IMP', 'ipd_m'}}\n"
        "    h3 = h3_c{1}; h3_l = nan(nT, 1); h3_l(h3_tf) = 100*log(h3_T.(h3{2})(h3_lo(h3_tf)));\n"
        "    h3_pa = h3_l - mean(h3_l(d2v_rw)) - d2v_PL.(h3{1}); h3_f1 = find(isfinite(h3_pa), 1); h3_f2 = find(isfinite(h3_pa), 1, 'last');\n"
        "    if e7t1 < h3_f1, h3_t1.(h3{1}) = h3_pa(h3_f1); elseif e7t1 > h3_f2, h3_t1.(h3{1}) = h3_pa(h3_f2); else, h3_t1.(h3{1}) = h3_pa(e7t1); end\n"
        "end\n"
        "d2v_px = @(f, pa) exp((d2v_PL.(f)(e7t1) + pa)/100);\n")
rep(FS, "d2v_enIB = dbase.AU_IB.data(e7t1)     * d2v_px('IB', d2v_PA.IB);\n", "d2v_enIB = dbase.AU_IB.data(e7t1)     * d2v_px('IB', h3_t1.IB);    % ROW SP.H3\n")
rep(FS, "d2v_enG  = dbase.AU_G.data(e7t1)      * d2v_px('NMK', d2v_PA.NMK);\n", "d2v_enG  = dbase.AU_G.data(e7t1)      * d2v_px('G', h3_t1.G);      % ROW SP.H3\n")
rep(FS, "d2v_enIG = dbase.AU_IG.data(e7t1)     * d2v_px('NMK', d2v_PA.NMK);\n", "d2v_enIG = dbase.AU_IG.data(e7t1)     * d2v_px('IG', h3_t1.IG);    % ROW SP.H3\n")
rep(FS, "d2v_enM  = dbase.AU_M.data(e7t1)      * d2v_px('IMP', d2v_PA.IMP);\n", "d2v_enM  = dbase.AU_M.data(e7t1)      * d2v_px('IMP', h3_t1.IMP);  % ROW SP.H3\n")
if DRY: print('apply_SP_H3: DRY -- all anchors found once; %s' % ', '.join(sorted(E))); sys.exit(0)
for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_H3: edited', root / rel)
