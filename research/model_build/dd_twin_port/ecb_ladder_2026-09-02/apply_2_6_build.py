#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""apply_2_6_build.py -- LADDER ROW 2.6, the PORT TRANCHE half: five reporting-only equations in
prices.mod ([F3]-[F5] the nominal levels, [T1]-[T2] the tradables pair), their histories and
controls in prices.m, and four Check BR registry rows. Every anchor asserted EXACTLY ONCE; DRY RUN
by default, --apply to write. Prereg: PREREG_2_6_UNADJUDICATED_ADJUDICATION.md §3-§6.
"""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, '..', '..', '..', '..'))
MOD  = os.path.join(REPO, 'auspac', 'blocks', 'prices.mod')
M    = os.path.join(REPO, 'auspac', 'blocks', 'prices.m')
BR   = os.path.join(REPO, 'auspac', 'aux', 'unit_bridges_pin.txt')
APPLY = '--apply' in sys.argv

def once(s, old):
    n = s.count(old)
    assert n == 1, f'anchor found {n} times, expected exactly once: {old[:90]!r}'

def sub(s, old, new):
    once(s, old); return s.replace(old, new)

mod = open(MOD, encoding='utf-8').read()
m   = open(M,   encoding='utf-8').read()
br  = open(BR,  encoding='utf-8').read()

# ============================== prices.mod ==================================================
# (1) var list
mod = sub(mod, "AU_P_QG_L\nAU_GN_L\n;\n",
"AU_P_QG_L\nAU_GN_L\n"
"// ---- LADDER ROW 2.6 (2026-09-03, §1.-300): three nominal levels [F3]-[F5] + the tradables pair [T] ----\n"
"AU_XN_L\nAU_CN_L\nAU_IHN_L\nAU_PI_AU_TRAD\nAU_PI_AU_NONTRAD\n;\n")
# (2) varexo: the three real levels the nominal rows multiply by a deflator
mod = sub(mod, "// even though fiscal.mod -- which carries its LAW in the joint model -- runs after this block.\nAU_G\n",
"// even though fiscal.mod -- which carries its LAW in the joint model -- runs after this block.\nAU_G\n"
"// ⭑ ROW 2.6 [F3]-[F5]: the three REAL levels the new nominal rows multiply by a deflator. All three\n"
"// are build_dbase.m series (AU_X :893, AU_HH_COR :890, AU_IH :891), so a COLD pilot has their\n"
"// histories here even though exports.mod / consumption.mod / dwelling.mod carry their LAWS.\n"
"// AU_S_GAP, AU_DPCOM, AU_PIBAR and AU_PI_M, which [T1] reads, come from belief_core_decl.inc.\n"
"AU_X\nAU_HH_COR\nAU_IH\n")
# (3) parameters
mod = sub(mod, "au_cpi_w_food au_cpi_w_en au_cpi_w_rent\n",
"au_cpi_w_food au_cpi_w_en au_cpi_w_rent\n"
"// ⭑ ROW 2.6 [T]: the tradables-inflation proxy's four constants (au_pac.mod:3319 / :3322), READ via\n"
"// pprod and asserted to 1e-12 (prices.m R26-C7). au_cpi_trad_w is production's w_cpi_trad; it is NOT\n"
"// named au_w_cpi_trad because au_w_c is a SUBSTRING of that name and dyn_ols resolves by substring\n"
"// (Check D) -- caught by the pre-build sweep, not by a battery.\n"
"au_delta_trad_pm au_delta_trad_pcom au_delta_trad_s au_cpi_trad_w\n")
# (4) the [F] header sentence this stage falsifies (§8.10)
mod = sub(mod,
"  // ⛔ PORTED UNWIRED: nothing in the auspac reads either. Their five overlay siblings\n"
"  // (ln_YEN/XN/CN/IHN/GN) are NOT here and cannot be -- p_C_level, p_X_level, p_IH_level and\n",
"  // ⛔ PORTED UNWIRED: nothing in the auspac reads either. [superseded 2026-09-03, ladder row 2.6: the\n"
"  // sentence that follows was TRUE when written and is FALSE since rows 2.3a/2.4a built AU_P_C_L,\n"
"  // AU_P_IH_L and AU_P_X_L (and T13 built AU_P_QG_L / AU_GN_L). ln_XN, ln_CN and ln_IHN LAND as\n"
"  // [F3]-[F5] below; only ln_YEN cannot follow, because pQ_level is the §1.-245(7) substitute.]\n"
"  // Their five overlay siblings\n"
"  // (ln_YEN/XN/CN/IHN/GN) are NOT here and cannot be -- p_C_level, p_X_level, p_IH_level and\n")
# (5) the equations
mod = sub(mod,
"  [name='AU_IBN_L']\n  AU_IBN_L = log(AU_IB) + AU_P_IB_L/100;\n",
"  [name='AU_IBN_L']\n  AU_IBN_L = log(AU_IB) + AU_P_IB_L/100;\n"
"\n"
"  // ⭐ LADDER ROW 2.6 (2026-09-03, §1.-300) [F3]-[F5]: the three overlay siblings whose deflator now\n"
"  // exists -- AU_P_X_L (row 2.4a), AU_P_C_L and AU_P_IH_L (row 2.3a). Same idiom, same two controls\n"
"  // (prices.m R26-C1 growth decomposition, R26-C3 the /100 VISIBLE, asserted structurally), same\n"
"  // level-base disclosure: AU_X / AU_HH_COR / AU_IH are ACTUAL levels (DDFORM for ln_x_level / ln_C /\n"
"  // ln_IH), so each row carries the auspac's base and its FIRST DIFFERENCE is production's exactly.\n"
"  // ⛔ PORTED UNWIRED: nothing in the auspac reads any of the three, and nothing live reads them in\n"
"  // production either (REPORTING-ONLY: share_*_nom closures, tbn_gdp). AU_HH_COR IS total consumption\n"
"  // (its growth law carries the rent leg since M6 STAGE 8 ITEM B), which is what makes it ln_C.\n"
"  // ⚠ AU_CN_L sits one suffix from AU_CN_GAP, the CHINA IP gap (mining.mod): two objects, trap 42.\n"
"  // [F3] au_pac.mod:2910  ln_XN  = ln_x_level + p_X_level/100.\n"
"  [name='AU_XN_L']\n  AU_XN_L = log(AU_X) + AU_P_X_L/100;\n"
"  // [F4] au_pac.mod:2915  ln_CN  = ln_C + p_C_level/100.\n"
"  [name='AU_CN_L']\n  AU_CN_L = log(AU_HH_COR) + AU_P_C_L/100;\n"
"  // [F5] au_pac.mod:2919  ln_IHN = ln_IH + p_IH_level/100.\n"
"  [name='AU_IHN_L']\n  AU_IHN_L = log(AU_IH) + AU_P_IH_L/100;\n"
"\n"
"  // ⭐ LADDER ROW 2.6 [T]: production's TRADABLES / NON-TRADABLES inflation proxies (au_pac.mod:3319,\n"
"  // :3322), reporting-only there and PORTED UNWIRED here (read by nothing in the auspac).\n"
"  // ⛔⛔ TWO BRIDGES, BOTH VISIBLE, BOTH PRODUCTION'S OWN CLASS. (i) The commodity leg reads\n"
"  // 100*AU_DPCOM + AU_E_L - AU_E_L(-1): the auspac's AU_DPCOM is FRACTION where production's dln_pcom is\n"
"  // PERCENT -- the STAGE 1 AU_PI_Q_M idiom (:2455's bracket), asserted structurally by R26-C4.\n"
"  // (ii) Production writes delta_trad_s*(100*s_gap) because ITS s_gap is FRACTION; the auspac's AU_S_GAP\n"
"  // is ALREADY PERCENT, so the x100 DISAPPEARS -- the e_level precedent: a bridge that vanishes needs\n"
"  // the comment and NOT the multiplier, and R26-C4 asserts the ABSENCE of any multiplier on AU_S_GAP\n"
"  // here. Every other term is PERCENT (AU_PI_M, AU_PIBAR, AU_E_L, AU_PI_AU). Check BR: factor 1 x4.\n"
"  // [T1] au_pac.mod:3319  pi_au_trad = delta_trad_pm*pi_m + (1-delta_trad_pm)*pibar_au\n"
"  //                        + delta_trad_pcom*(dln_pcom + e_level - e_level(-1)) + delta_trad_s*(100*s_gap).\n"
"  [name='AU_PI_AU_TRAD']\n"
"  AU_PI_AU_TRAD = au_delta_trad_pm*AU_PI_M + (1 - au_delta_trad_pm)*AU_PIBAR\n"
"                + au_delta_trad_pcom*(100*AU_DPCOM + AU_E_L - AU_E_L(-1))\n"
"                + au_delta_trad_s*AU_S_GAP;\n"
"  // [T2] au_pac.mod:3322  pi_au_nontrad = (pi_au - w_cpi_trad*pi_au_trad)/(1 - w_cpi_trad).\n"
"  [name='AU_PI_AU_NONTRAD']\n"
"  AU_PI_AU_NONTRAD = (AU_PI_AU - au_cpi_trad_w*AU_PI_AU_TRAD)/(1 - au_cpi_trad_w);\n")

# ============================== prices.m ====================================================
# (6) the histories + controls, right after AU_P_C_L is built (pcl exists only from there)
m = sub(m, "pcl_rng = max(pcl(isfinite(pcl))) - min(pcl(isfinite(pcl)));\n",
"pcl_rng = max(pcl(isfinite(pcl))) - min(pcl(isfinite(pcl)));\n"
"\n"
"% ======================================================================\n"
"% ⭐ LADDER ROW 2.6 (2026-09-03, §1.-300) -- FIVE REPORTING-ONLY EQUATIONS, PORTED UNWIRED.\n"
"% Prereg research/model_build/dd_twin_port/ecb_ladder_2026-09-02/PREREG_2_6_UNADJUDICATED_ADJUDICATION.md §3-§6.\n"
"% ⛔ STILL ABOVE EVERY dyn_ols CALL (trap 17 / rule 13). Placed HERE because pcl (AU_P_C_L) exists\n"
"% only from this point; pxl (AU_P_X_L), pihl (AU_P_IH_L), AU_E_L, AU_PI_M's composite history and\n"
"% AU_PI_AU are all built ABOVE. Every other input is a build_dbase series (cold-safe).\n"
"% [F3]-[F5]: NO NEW PARAMETER. [T]: four constants READ via pprod (R26-C7).\n"
"r26_fin = @(v) v(isfinite(v));\n"
"r26_d   = @(v) v(2:end) - v(1:end-1);\n"
"r26_x  = dbase.AU_X.data;  r26_c = dbase.AU_HH_COR.data;  r26_ih = dbase.AU_IH.data;\n"
"xnl  = log(r26_x)  + pxl  / 100;          % [F3] the percent->log /100 bridge, VISIBLE (trap 40)\n"
"cnl  = log(r26_c)  + pcl  / 100;          % [F4]\n"
"ihnl = log(r26_ih) + pihl / 100;          % [F5]\n"
"% ⭐ CONTROL R26-C1 -- the GROWTH decomposition, LEVEL-BASE INVARIANT (the T9B-C1 idiom, wall 1e-12):\n"
"% fails on a missing or folded /100, a dropped term or a wrong operand; a std() test would not.\n"
"r26_c1 = max([ max(abs(r26_fin(r26_d(xnl)  - r26_d(log(r26_x))  - r26_d(pxl)/100))), ...\n"
"               max(abs(r26_fin(r26_d(cnl)  - r26_d(log(r26_c))  - r26_d(pcl)/100))), ...\n"
"               max(abs(r26_fin(r26_d(ihnl) - r26_d(log(r26_ih)) - r26_d(pihl)/100))) ]);\n"
"assert(numel(r26_fin(xnl)) > 8 && numel(r26_fin(cnl)) > 8 && numel(r26_fin(ihnl)) > 8, ...\n"
"    'prices ROW 2.6 (R26-C1): a nominal row is nowhere evaluable');\n"
"assert(r26_c1 < 1e-12, ...\n"
"    'prices ROW 2.6 (R26-C1): a nominal row does not decompose into its own terms (max %.3e)', r26_c1);\n"
"% ⭐ CONTROL R26-C3 -- the /100 bridge VISIBLE in prices.mod, asserted STRUCTURALLY on code lines\n"
"% (the T9B-C3 idiom; regex built by concatenation, never sprintf -- rule 56).\n"
"r26_src  = splitlines(fileread('prices.mod'));\n"
"r26_code = r26_src(~startsWith(strtrim(r26_src), '//'));\n"
"r26_txt  = strjoin(r26_code, ' ');\n"
"for r26k = {{'AU_XN_L', 'AU_X', 'AU_P_X_L'}, {'AU_CN_L', 'AU_HH_COR', 'AU_P_C_L'}, {'AU_IHN_L', 'AU_IH', 'AU_P_IH_L'}}\n"
"    nm = r26k{1}{1}; rl = r26k{1}{2}; df = r26k{1}{3};\n"
"    need = [nm '\\s*=\\s*log\\(' rl '\\)\\s*\\+\\s*' df '/100\\s*;'];\n"
"    assert(~isempty(regexp(r26_txt, need, 'once')), ...\n"
"        ['prices ROW 2.6 (R26-C3): %s is not written as `log(%s) + %s/100`. The percent->log ' ...\n"
"         'bridge must be VISIBLE -- folding it into a literal is trap 40''s class.'], nm, rl, df);\n"
"end\n"
"% ---- [T] the tradables pair. The four constants, READ and asserted (R26-C7).\n"
"port_r26 = struct('au_delta_trad_pm',   pprod('delta_trad_pm'), ...\n"
"                  'au_delta_trad_pcom', pprod('delta_trad_pcom'), ...\n"
"                  'au_delta_trad_s',    pprod('delta_trad_s'), ...\n"
"                  'au_cpi_trad_w',      pprod('w_cpi_trad'));\n"
"fn_r26 = fieldnames(port_r26);\n"
"for k = 1:numel(fn_r26), set_param_value(fn_r26{k}, port_r26.(fn_r26{k})); end\n"
"r26worst = 0; r26name = '';\n"
"for k = 1:numel(fn_r26)\n"
"    d = abs(pval(fn_r26{k}) - port_r26.(fn_r26{k}));\n"
"    if d > r26worst, r26worst = d; r26name = fn_r26{k}; end\n"
"end\n"
"assert(r26worst < 1e-12, 'prices ROW 2.6 (R26-C7): port failed, worst |diff| %.3e on %s', r26worst, r26name);\n"
"assert(pval('au_delta_trad_s') ~= 0 && pval('au_delta_trad_pcom') ~= 0, ...\n"
"    'prices ROW 2.6 (R26-C7): a tradables leg is ZERO in production -- write it OUT, do not carry it (trap 11)');\n"
"assert(pval('au_cpi_trad_w') > 0 && pval('au_cpi_trad_w') < 1, 'prices ROW 2.6 (R26-C7): w_cpi_trad outside (0,1)');\n"
"% ⭐ CONTROL R26-C5 -- Check D, both directions, over the live list.\n"
"all_r26 = pnames();\n"
"for k = 1:numel(fn_r26)\n"
"    for j = 1:numel(all_r26)\n"
"        if strcmp(all_r26{j}, fn_r26{k}), continue; end\n"
"        assert(isempty(strfind(all_r26{j}, fn_r26{k})) && isempty(strfind(fn_r26{k}, all_r26{j})), ...\n"
"            'prices ROW 2.6 (R26-C5): parameter name collision -- %s and %s (Check D)', fn_r26{k}, all_r26{j});\n"
"    end\n"
"end\n"
"% ---- the histories, generated BY THE LAW on prices-built and dbase inputs; NaN wherever any input\n"
"% is NaN (§8.4: never a carried or flat-filled value). Residual-free; Check H reads both against the\n"
"% joint equations.\n"
"r26_pim = dbase.AU_PI_M.data;   r26_eL = dbase.AU_E_L.data;   r26_dpc = dbase.AU_DPCOM.data;\n"
"r26_sg  = dbase.AU_S_GAP.data;  r26_piau = dbase.AU_PI_AU.data;\n"
"r26_eLlag = [NaN; r26_eL(1:end-1)];\n"
"% ⛔ 100*AU_DPCOM: the auspac's AU_DPCOM is FRACTION, production's dln_pcom PERCENT (the AU_PI_Q_M idiom).\n"
"% ⛔ NO multiplier on AU_S_GAP: it is ALREADY PERCENT, so production's x100 on its FRACTION s_gap vanishes.\n"
"pitrad = port_r26.au_delta_trad_pm*r26_pim + (1 - port_r26.au_delta_trad_pm)*Bq ...\n"
"       + port_r26.au_delta_trad_pcom*(100*r26_dpc + r26_eL - r26_eLlag) ...\n"
"       + port_r26.au_delta_trad_s*r26_sg;\n"
"pinon  = (r26_piau - port_r26.au_cpi_trad_w*pitrad)/(1 - port_r26.au_cpi_trad_w);\n"
"% ⭐ CONTROL R26-C2 -- an IDENTITY the pair must satisfy, not the law re-evaluated by the loop that\n"
"% wrote it (§6: a control that can only see the region it wrote is not a control): the weighted sum\n"
"% of the two proxies must return the headline EXACTLY, on every evaluable date.\n"
"r26_c2 = port_r26.au_cpi_trad_w*pitrad + (1 - port_r26.au_cpi_trad_w)*pinon - r26_piau;\n"
"assert(numel(r26_fin(r26_c2)) > 8, 'prices ROW 2.6 (R26-C2): the tradables pair is nowhere evaluable');\n"
"r26_c2 = max(abs(r26_fin(r26_c2)));\n"
"assert(r26_c2 < 1e-12, 'prices ROW 2.6 (R26-C2): w*trad + (1-w)*nontrad != AU_PI_AU (max %.3e)', r26_c2);\n"
"r26_tradstd = std(r26_fin(pitrad)); r26_nontradstd = std(r26_fin(pinon));\n"
"assert(r26_tradstd > 1e-4 && r26_nontradstd > 1e-4, ...\n"
"    'prices ROW 2.6 (R26-C2): a tradables proxy does not move (std %.3e / %.3e)', r26_tradstd, r26_nontradstd);\n"
"% ⭐ CONTROL R26-C4 -- the two bridges asserted STRUCTURALLY in prices.mod: 100*AU_DPCOM PRESENT in [T1],\n"
"% and NO multiplier or divisor on AU_S_GAP anywhere in the [T1] equation text (the vanishing bridge\n"
"% asserted as an ABSENCE, so that a later `100*AU_S_GAP` copied from production fires here).\n"
"r26_t1 = regexp(r26_txt, '\\[name=''AU_PI_AU_TRAD''\\].*?;', 'match', 'once');\n"
"assert(~isempty(r26_t1), 'prices ROW 2.6 (R26-C4): could not locate the AU_PI_AU_TRAD equation');\n"
"assert(~isempty(regexp(r26_t1, 'au_delta_trad_pcom\\*\\(100\\*AU_DPCOM', 'once')), ...\n"
"    'prices ROW 2.6 (R26-C4): the 100*AU_DPCOM bridge is not VISIBLE in [T1] (trap 40)');\n"
"assert(isempty(regexp(r26_t1, '100\\s*\\*\\s*AU_S_GAP|AU_S_GAP\\s*\\*\\s*100|AU_S_GAP\\s*/\\s*100', 'once')), ...\n"
"    'prices ROW 2.6 (R26-C4): AU_S_GAP carries a multiplier in [T1] -- it is ALREADY PERCENT; production''s x100 must vanish here');\n"
"dbase.AU_XN_L          = dseries(xnl,    dbase.dates(1), 'AU_XN_L');\n"
"dbase.AU_CN_L          = dseries(cnl,    dbase.dates(1), 'AU_CN_L');\n"
"dbase.AU_IHN_L         = dseries(ihnl,   dbase.dates(1), 'AU_IHN_L');\n"
"dbase.AU_PI_AU_TRAD    = dseries(pitrad, dbase.dates(1), 'AU_PI_AU_TRAD');\n"
"dbase.AU_PI_AU_NONTRAD = dseries(pinon,  dbase.dates(1), 'AU_PI_AU_NONTRAD');\n"
"r26_nnan = sum(~isfinite(pitrad));\n"
"fprintf(['ROW 2.6 prices: AU_XN_L / AU_CN_L / AU_IHN_L + AU_PI_AU_TRAD / AU_PI_AU_NONTRAD built UNWIRED. ' ...\n"
"         'R26-C1 %.3e, R26-C2 %.3e (walls 1e-12); C3/C4 bridges present structurally; %d NaN quarter(s) on the pair\\n'], ...\n"
"        r26_c1, r26_c2, r26_nnan);\n"
"% ======================================================================\n")
# (7) the report: restate the falsified [F] sentence, then the row-2.6 section
m = sub(m,
"fprintf(fid, '  ⛔ PORTED UNWIRED. Their five overlay siblings (ln_YEN/XN/CN/IHN/GN) CANNOT follow:\\n');\n",
"fprintf(fid, '  [superseded 2026-09-03, ladder row 2.6: the next three lines were TRUE when written and are\\n');\n"
"fprintf(fid, '  FALSE since rows 2.3a/2.4a (AU_P_C_L, AU_P_IH_L, AU_P_X_L) and T13 (AU_P_QG_L / AU_GN_L);\\n');\n"
"fprintf(fid, '  ln_XN / ln_CN / ln_IHN LAND in the ROW 2.6 section below. Only ln_YEN cannot follow.]\\n');\n"
"fprintf(fid, '  ⛔ PORTED UNWIRED. Their five overlay siblings (ln_YEN/XN/CN/IHN/GN) CANNOT follow:\\n');\n")
m = sub(m,
"fprintf(fid, '  the auspac carries no pi_c / pi_x / pi_ih / pi_g.\\n');\n",
"fprintf(fid, '  the auspac carries no pi_c / pi_x / pi_ih / pi_g.\\n');\n"
"\n"
"fprintf(fid, '\\n=== LADDER ROW 2.6 (§1.-300): THREE NOMINAL LEVELS [F3]-[F5] + THE TRADABLES PAIR [T] -- PORTED, READ from model_object.json ===\\n');\n"
"fprintf(fid, '  au_pac.mod:2910 ln_XN         -> AU_XN_L           (PORT)\\n');\n"
"fprintf(fid, '  au_pac.mod:2915 ln_CN         -> AU_CN_L           (PORT)\\n');\n"
"fprintf(fid, '  au_pac.mod:2919 ln_IHN        -> AU_IHN_L          (PORT)\\n');\n"
"fprintf(fid, '  au_pac.mod:3319 pi_au_trad    -> AU_PI_AU_TRAD     (PORT)\\n');\n"
"fprintf(fid, '  au_pac.mod:3322 pi_au_nontrad -> AU_PI_AU_NONTRAD  (PORT)\\n');\n"
"for nmr = {'au_delta_trad_pm','au_delta_trad_pcom','au_delta_trad_s','au_cpi_trad_w'}\n"
"    fprintf(fid, '  %-24s = %+.10f   PORTED from model_object.json via pprod (asserted 1e-12)\\n', ...\n"
"            nmr{1}, pval(nmr{1}));\n"
"end\n"
"fprintf(fid, '  [F3]-[F5]: NO NEW PARAMETER; the ln_MN/ln_IBN/ln_GN idiom on deflators rows 2.3a/2.4a built.\\n');\n"
"fprintf(fid, '  CONTROL R26-C1 (GROWTH decomposition, LEVEL-BASE INVARIANT, all three: max %.3e, wall 1e-12) : PASS\\n', r26_c1);\n"
"fprintf(fid, '  CONTROL R26-C3 (the percent->log /100 bridge VISIBLE in prices.mod, structurally, x3)   : PASS\\n');\n"
"fprintf(fid, '  CONTROL R26-C2 (w*trad + (1-w)*nontrad == AU_PI_AU on every evaluable date: max %.3e)  : PASS\\n', r26_c2);\n"
"fprintf(fid, '  CONTROL R26-C4 (100*AU_DPCOM PRESENT in [T1]; NO multiplier on AU_S_GAP -- production''s\\n');\n"
"fprintf(fid, '                  x100 on a FRACTION s_gap VANISHES on the auspac''s PERCENT AU_S_GAP)         : PASS\\n');\n"
"fprintf(fid, '  CONTROL R26-C5 (Check D both directions over the live list, four names)              : PASS\\n');\n"
"fprintf(fid, '  CONTROL R26-C7 (four constants READ, asserted 1e-12; delta_trad_s and _pcom NON-ZERO)   : PASS\\n');\n"
"fprintf(fid, '  std(AU_PI_AU_TRAD) = %.6e   std(AU_PI_AU_NONTRAD) = %.6e   (floor 1e-4); %d NaN quarter(s), held NaN (§8.4)\\n', r26_tradstd, r26_nontradstd, r26_nnan);\n"
"fprintf(fid, '  ⛔ ALL FIVE PORTED UNWIRED: nothing in the auspac reads any of them, and all five are\\n');\n"
"fprintf(fid, '  REPORTING-ONLY in production too. The prediction they share is 0 of 145 legs (trap 25).\\n');\n"
"fprintf(fid, '  ⚠ AU_CN_L (nominal consumption) sits one suffix from AU_CN_GAP (the CHINA IP gap): trap 42.\\n');\n")
# (8) the cherrypick list (RULE 15)
m = sub(m, "     'AU_MN_L', 'AU_IBN_L', ...\n",
"     'AU_MN_L', 'AU_IBN_L', ...\n"
"     ... % ---- LADDER ROW 2.6: three nominal levels + the tradables pair. RULE 15 (R26-C6 asserts it two-way).\n"
"     'AU_XN_L', 'AU_CN_L', 'AU_IHN_L', 'AU_PI_AU_TRAD', 'AU_PI_AU_NONTRAD', ...\n")
# (9) the two-way guard list (CONTROL R26-C6 = A-C7's loop over the extended list)
m = sub(m, "                'AU_RER_PQ_GAP'};\n",
"                'AU_RER_PQ_GAP', ...\n"
"                ... % ⭐ ROW 2.6's five join the same two-way guard (CONTROL R26-C6).\n"
"                'AU_XN_L', 'AU_CN_L', 'AU_IHN_L', 'AU_PI_AU_TRAD', 'AU_PI_AU_NONTRAD'};\n")

# ============================== unit_bridges_pin.txt ========================================
br = br.rstrip('\n') + (
"\n# ladder row 2.6 (2026-09-03, §1.-300): the tradables-inflation proxy [T], reporting-only, PORTED UNWIRED. Every term PERCENT on\n"
"# both sides. au_delta_trad_s: production writes delta_trad_s*(100*s_gap) because ITS s_gap is FRACTION; the auspac's AU_S_GAP is\n"
"# ALREADY PERCENT so the x100 vanishes and the REGRESSOR is percent both sides -> factor 1 (prices.m R26-C4 asserts the absence).\n"
"# au_delta_trad_pcom: the regressor is (100*AU_DPCOM + dAU_E_L), percent, as production's (dln_pcom + de_level) is -> factor 1.\n"
"au_delta_trad_pm   | delta_trad_pm   | pct | pct | pct | pct | 1 | EXPECTED | ROW 2.6 [T1]: a weight between two PERCENT inflations (AU_PI_M, AU_PIBAR), no bridge\n"
"au_delta_trad_pcom | delta_trad_pcom | pct | pct | pct | pct | 1 | EXPECTED | ROW 2.6 [T1]: PERCENT commodity-in-AUD change both sides; the auspac's 100*AU_DPCOM bridge is on the VARIABLE (R26-C4)\n"
"au_delta_trad_s    | delta_trad_s    | pct | pct | pct | pct | 1 | EXPECTED | ROW 2.6 [T1]: per-pp of the FX gap both sides; production's x100 on s_gap vanishes on the percent AU_S_GAP (R26-C4)\n"
"au_cpi_trad_w      | w_cpi_trad      | pct | pct | pct | pct | 1 | EXPECTED | ROW 2.6 [T2]: the tradables SHARE of the headline CPI, a weight, no bridge\n")

print(f'[prices.mod] +{len(mod)-len(open(MOD,encoding="utf-8").read())} chars, 5 anchors')
print(f'[prices.m]   +{len(m)-len(open(M,encoding="utf-8").read())} chars, 4 anchors')
print(f'[BR pin]     +4 rows')
if APPLY:
    open(MOD, 'w', encoding='utf-8').write(mod)
    open(M,   'w', encoding='utf-8').write(m)
    open(BR,  'w', encoding='utf-8').write(br)
    print('WRITTEN', MOD, M, BR)
else:
    print('DRY RUN -- nothing written. Re-run with --apply.')
