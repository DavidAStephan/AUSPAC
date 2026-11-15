#!/usr/bin/env python3
"""apply_AU2.py --root <tree> [--rows G1,G2,...] -- audit 2 (2026-11-15) rows, at their SOURCE (research/model_build/programmes/close_out_2026-11-13/evidence/audit2/FINDINGS.md).
The Tier D form of the same edits, on the GENERATED joint, is tools/dev_patch_audit2.py; this script makes them where a rebuild (auspac/run_pilot.m) regenerates them.

<tree> is the directory that CONTAINS auspac/ (the repo root, or a workspace copy). --root is REQUIRED and every path is resolved from it, never from __file__, so the script
cannot touch the live tree unless it is NAMED as the root. Every anchor is asserted to match exactly once; every file is computed in memory first and written only if every anchor of
every selected row held; a selected row that is already applied (its 'ROW AU2.<id>' marker is in one of its files) REFUSES the whole run. Rows are independent: --rows leaves one out.
Applies on a tree where apply_FC.py, apply_AF1.py and apply_TX1.py have already been applied (rows F1 and F6 sit beside FC2's edits).

Rows (files):
  G1  blocks/dwelling.mod       the dwelling hat component AU_IH_HAT: kind ll -> dl (the row DB1.4 defect, never extended to dwellings)
  G2  blocks/mining.mod         pac_model growth = diff(AU_IB_M_O(-1)) -> diff(AU_ELS_L(-1)): the growth-neutrality term multiplies the trend part of the target only
      blocks/mining.m           assert au_ibm_leff == 1 beside the BGP1 asserts (the growth term stands for the target's trend part only because of it); report line
  G3  model/apply_review_rows.m the joint's pac_expectation_pac_mining slot also nets the public-absorption part of AU_S_BAR (row GA), as it nets the FEER part (row MF)
  F1  blocks/fiscal.m           au_alpha_bG_y IMPOSED 0 (set with FC2's au_cit_ygap, before every history that reads the budget law), report tag
      blocks/fiscal.mod         placeholder 0.3 -> 0, equation note (the term and the parameter stay)
  B4  blocks/prices.mod         AU_PI_AU_RENT = au_piss_au + AU_PITAR_DEV + AU_PI_Q_DW + res (was AU_PIBAR + AU_PI_Q_DW + res)
      blocks/prices.m           the history twin (res_AU_PI_AU_RENT, AU_PI_AU_RENT, the pre-overlay AU_PI_AU, control AG-C3b) reads the same right-hand side
  B1  blocks/prices.m           au_pq_rer = theta_rer x (imposed speed au_ecm_pac_pq 0.05 / the reference speed b0_pQ) = 0.0013 (was theta_rer 1:1); asserts and report tag restated
      blocks/prices.mod         placeholder 0.0067 -> 0.0013 (REQUIRED: prices.m asserts each placeholder within 1e-3 relative of the port value)
  A5  blocks/fiscal.mod         AU_S_H_GAP carries the income-tax payable leg (w_sav sum x au_dis_tax x AU_TAU_PAYG_GAP) that AU_YH_DIS_REP carries
      blocks/fiscal.m           the history shg carries the same term
  F6  blocks/prices.m           au_pq_hat_gst IMPOSED 0 (set before any history of AU_PQ_HAT); the history coefficient agst_pqh reads the model value; report tag
      blocks/prices.mod         placeholder 0.05 -> 0, equation note
  F2  simulation/identities/model.inc   AU_TLS_N = AU_XR_TLS*(...) + AU_TAU_GST_GAP*AU_EN_C
      data/build_sector_layer.m         the history of AU_TLS_N carries the same term (AU_XR_TLS is NOT changed: it is the REAL ratio, fitted to the real ABS series)
NOT TOUCHED (owed at landing): every *_pin.txt, *_report.txt, the generated joints, auspac_model_object.json, simulation/estimation/*, ledger/, the paper.
"""
import argparse, re, sys
from pathlib import Path

ALL_ROWS = ['G1', 'G2', 'G3', 'F1', 'B4', 'B1', 'A5', 'F6', 'F2']
ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
ap.add_argument('--root', required=True, help='directory that contains auspac/ (REQUIRED; never defaults, never __file__)')
ap.add_argument('--rows', default=','.join(ALL_ROWS), help='comma list of rows to apply (default: all nine: %s)' % ','.join(ALL_ROWS))
args = ap.parse_args()
ROOT = Path(args.root).expanduser().resolve()
A = ROOT / 'auspac'
if not (A / 'blocks' / 'fiscal.m').is_file():
    sys.exit('REFUSED: %s/auspac/blocks/fiscal.m not found -- --root must be the directory that contains auspac/' % ROOT)
ROWS = [r.strip() for r in args.rows.split(',') if r.strip()]
bad = [r for r in ROWS if r not in ALL_ROWS]
if bad or not ROWS or len(set(ROWS)) != len(ROWS):
    sys.exit('REFUSED: --rows must be a comma list of distinct rows from %s (got %s)' % (ALL_ROWS, args.rows))

REL = dict(
    dwmod='blocks/dwelling.mod', mnmod='blocks/mining.mod', mnm='blocks/mining.m', arr='model/apply_review_rows.m',
    fis='blocks/fiscal.m', fismod='blocks/fiscal.mod', prm='blocks/prices.m', prmod='blocks/prices.mod',
    ident='simulation/identities/model.inc', sec='data/build_sector_layer.m')
ROW_FILES = dict(G1=['dwmod'], G2=['mnmod', 'mnm'], G3=['arr'], F1=['fis', 'fismod'], B4=['prmod', 'prm'], B1=['prm', 'prmod'],
                 A5=['fismod', 'fis'], F6=['prm', 'prmod'], F2=['ident', 'sec'])
NEED = sorted({k for r in ROWS for k in ROW_FILES[r]})
FILES = {k: A / REL[k] for k in NEED}
T = {}
for k, p in FILES.items():
    if not p.is_file():
        sys.exit('REFUSED: %s not found under --root' % p)
    T[k] = p.read_text(encoding='utf-8')
for r in ROWS:
    for k in ROW_FILES[r]:
        if re.search(r'ROW AU2\.%s(?![0-9A-Za-z])' % r, T[k]):
            sys.exit('REFUSED: row %s is already applied (%s contains "ROW AU2.%s")' % (r, FILES[k], r))
LOG = []
CUR = [None]


def cite(r):
    return 'ROW AU2.%s (2026-11-15, audit 2: research/model_build/programmes/close_out_2026-11-13/evidence/audit2/FINDINGS.md)' % r


def once(key, old, new, what):
    n = T[key].count(old)
    assert n == 1, 'AU2.%s anchor for "%s" in %s matched %d times (want 1)' % (CUR[0], what, FILES[key].name, n)
    T[key] = T[key].replace(old, new)
    LOG.append('%-4s %-26s %s' % (CUR[0], FILES[key].name, what))


# ------------------------------------------------------------------------------------------------------------------------------------------------ G1  dwelling.mod
def row_G1():
    once('dwmod', "    auxname pe_ih_hat;\n    kind ll;\n",
         "    auxname pe_ih_hat;\n"
         "    kind dl;   // " + cite('G1') + ": was ll (the row DB1.4 defect, business_inv.mod:223, never extended to dwellings). The ll form loaded the hat's LEVEL into the expectation\n"
         "               // with the sign of the error correction: own-state h +0.0074313 where dl gives -0.0425687 [superseded 2026-11-15, row AU2.G1]. dl mints the forecast of the hat's future CHANGES\n"
         "               // (BDT A.74); the EC on the full target keeps its level pull (§1.-74).\n",
         'AU_IH_HAT component kind ll -> dl')


# ------------------------------------------------------------------------------------------------------------------------------------------------ G2  mining
def row_G2():
    once('mnmod',
         "// kind = dl is DECLARED, never inferred (§1.-46).\n"
         "pac_model(auxiliary_model_name = esat_mining, discount = au_beta_discount_mining,\n"
         "          model_name = pac_mining, kind = dl, growth = diff(AU_IB_M_O(-1)));\n",
         "// kind = dl is DECLARED, never inferred (§1.-46).\n"
         "// " + cite('G2') + ": the growth-neutrality term multiplies the TREND part of the target only. It was diff(AU_IB_M_O(-1)), the whole target, whose changes are mostly A$ commodity-price\n"
         "// and exchange-rate moves the minted expectation already forecasts: after a step x in the target R0 added 0.2437*x next quarter [superseded 2026-11-15, row AU2.G2] against MCE's 0.03*x.\n"
         "// AU_ELS_L is the target's trend part (the target reads au_ibm_leff*AU_ELS_L, au_ibm_leff = 1 IMPOSED above and asserted in mining.m); it is varexo in THIS block and endogenous in the joint.\n"
         "// The form is diff(<one variable>(-1)) so build_joint_mce.m (row 4b-M5) still reads the host's trend half off the generated term; there it pins the terminal expectation to AU_ELS_L's drift.\n"
         "pac_model(auxiliary_model_name = esat_mining, discount = au_beta_discount_mining,\n"
         "          model_name = pac_mining, kind = dl, growth = diff(AU_ELS_L(-1)));\n",
         'pac_model growth = diff(AU_ELS_L(-1)) (was diff(AU_IB_M_O(-1)))')
    once('mnm',
         "assert(abs(pval('au_ibm_cf_load')*(1 - pval('au_s_rent_m')) - pval('theta_ibm')) < 1e-12, ...\n"
         "    'mining BGP1 patch: the joint-side bridge cf_load*(1-s_rent) no longer equals theta_ibm');\n",
         "assert(abs(pval('au_ibm_cf_load')*(1 - pval('au_s_rent_m')) - pval('theta_ibm')) < 1e-12, ...\n"
         "    'mining BGP1 patch: the joint-side bridge cf_load*(1-s_rent) no longer equals theta_ibm');\n"
         "% ⭐ " + cite('G2') + ": pac_mining's growth-neutrality term reads diff(AU_ELS_L(-1)) (mining.mod), the trend part of the target, NOT the whole target. That is the target's trend part ONLY because\n"
         "% the target carries AU_ELS_L at au_ibm_leff = 1 (its other term, au_ibm_cf_load*AU_CF_IBM_GAP, is the commodity component the companion forecasts). Any other au_ibm_leff makes the term the wrong fraction of the drift.\n"
         "assert(pval('au_ibm_leff') == 1, 'mining ROW AU2.G2: au_ibm_leff = %g, want exactly 1 -- the growth-neutrality term diff(AU_ELS_L(-1)) stands for the target trend part only at unit loading', pval('au_ibm_leff'));\n",
         'assert au_ibm_leff == 1 beside the BGP1 bridge assert')
    once('mnm',
         "fprintf(fid, '  the A$ conversion the companion forecasts; FEER_L reaches mining through the EC.\\n');\n",
         "fprintf(fid, '  the A$ conversion the companion forecasts; FEER_L reaches mining through the EC.\\n');\n"
         "fprintf(fid, '  ROW AU2.G2 (2026-11-15): the growth-neutrality term is %.7f*diff(AU_ELS_L(-1)), the trend part of the target, not the whole target (au_ibm_leff = %g, asserted 1).\\n', pval('pac_mining_pac_growth_neutrality_correction'), pval('au_ibm_leff'));\n",
         'report line: the growth term reads AU_ELS_L')


# ------------------------------------------------------------------------------------------------------------------------------------------------ G3  apply_review_rows.m
def row_G3():
    once('arr',
         "assert(numel(txt) > n0, 'apply_review_rows: au_ga_* not assigned');\n",
         "assert(numel(txt) > n0, 'apply_review_rows: au_ga_* not assigned');\n"
         "% ---- " + cite('G3') + ": THE MINING EXPECTATION'S TARGET SLOT NETS THE PUBLIC-ABSORPTION PART OF AU_S_BAR. The slot of pac_expectation_pac_mining (mining.m, BGP1 patch) holds the A$ commodity component the\n"
         "% companion forecasts: AU_S_BAR(-1)/100 with the FEER part netted by +au_theta_feer*AU_FEER_L(-1) (row MF). Row GA then added -au_ga_on*100*au_ga_theta*AU_ABS_L to AU_S_BAR, a target driver the\n"
         "% companion does not carry, so the slot kept it: R0 and HY mining followed 57 % of that part of the target (government consumption +1 % of GDP: mining target -1.19 %, R0 and HY -0.68 %). The slot now\n"
         "% nets it the same way: AU_S_BAR(-1)/100 carries -au_ga_on*au_ga_theta*AU_ABS_L(-1), so the term to add is +au_ga_on*au_ga_theta*AU_ABS_L(-1). It reaches mining through the EC, as the FEER part does.\n"
         "g3_old = '+au_theta_feer*AU_FEER_L(-1)))'; g3_new = '+au_theta_feer*AU_FEER_L(-1)+au_ga_on*au_ga_theta*AU_ABS_L(-1)))';\n"
         "g3_at = strfind(txt, g3_old);\n"
         "assert(numel(g3_at) == 1, 'apply_review_rows ROW AU2.G3: expected exactly one \"%s\" in the joint, found %d', g3_old, numel(g3_at));\n"
         "g3_nl = find(txt(1:g3_at) == newline, 1, 'last'); if isempty(g3_nl), g3_nl = 0; end\n"
         "assert(~isempty(regexp(txt(g3_nl+1:g3_at-1), '^\\s*pac_expectation_pac_mining\\s*=', 'once')), 'apply_review_rows ROW AU2.G3: the anchor is not on the pac_expectation_pac_mining line');\n"
         "txt = strrep(txt, g3_old, g3_new);\n",
         'pac_expectation_pac_mining slot nets au_ga_on*au_ga_theta*AU_ABS_L(-1) (after row GA)')


# ------------------------------------------------------------------------------------------------------------------------------------------------ F1  au_alpha_bG_y
def row_F1():
    once('fis',
         "fprintf('ROW FC2: au_cit_ygap = %g (imposed; the ported alpha_tau 0.05 overridden)\\n', pval('au_cit_ygap'));\n",
         "fprintf('ROW FC2: au_cit_ygap = %g (imposed; the ported alpha_tau 0.05 overridden)\\n', pval('au_cit_ygap'));\n"
         "% ⭐ " + cite('F1') + ": au_alpha_bG_y, the budget's loading on the output gap (AU_B_G, fiscal.mod), is IMPOSED 0. It was ported from production (0.30), where it was the WHOLE cyclical semi-elasticity because the\n"
         "% reference's spending leg was in growth form. Since row NL5-D2v (R104) the budget carries the automatic stabiliser exactly, as the real spending share -au_she_gx0*((G+IG)/YER/au_rs0 - 1) (0.274 per 1 % of GDP),\n"
         "% and no private account pays the 0.30: it counted the stabiliser twice (long-run budget response to a 1 % output gap 0.59 with it, 0.44 without; class 0.3 to 0.5). [superseded 2026-11-15, row AU2.F1] the e7map\n"
         "% port of production's alpha_bG_y = 0.3 (kept exact above, then overridden). The history residual of the budget law (res_AU_B_G, the SCC loop below, and its C7 control) reads the model value, so law = history.\n"
         "% The term and the parameter stay in fiscal.mod (a zero loading, not a deleted leg); au_tauG_ygap and alpha_tau are not touched.\n"
         "set_param_value('au_alpha_bG_y', 0);\n"
         "assert(pval('au_alpha_bG_y') == 0, 'ROW AU2.F1: au_alpha_bG_y = %g, want 0 (imposed).', pval('au_alpha_bG_y'));\n"
         "fprintf('ROW AU2.F1: au_alpha_bG_y = %g (imposed; the ported 0.30 overridden)\\n', pval('au_alpha_bG_y'));\n",
         'au_alpha_bG_y imposed 0 after FC2 (before the SCC loop and the C7 control)')
    once('fis',
         "    fprintf(fid, '  %-24s = %+.16g   <- %s\\n', e7map{k,2}, pval(e7map{k,2}), src_);\n",
         "    if strcmp(e7map{k,2}, 'au_alpha_bG_y'), src_ = 'IMPOSED 0 (ROW AU2.F1: the automatic stabiliser is the exact spending-share leg au_she_gx0 since row NL5-D2v; the ported 0.30 duplicated it)'; end   % ROW AU2.F1\n"
         "    fprintf(fid, '  %-24s = %+.16g   <- %s\\n', e7map{k,2}, pval(e7map{k,2}), src_);\n",
         'e7map report loop: au_alpha_bG_y tag IMPOSED 0 (ROW AU2.F1)')
    once('fis',
         "fprintf(fid, '\\n=== DERIVED (computed from the data by this script, not read and not typed) ===\\n');\n",
         "fprintf(fid, '  ROW AU2.F1 also overrides au_alpha_bG_y after the exact port above (imposed 0): the value printed on its line is the model value.\\n');\n"
         "fprintf(fid, '\\n=== DERIVED (computed from the data by this script, not read and not typed) ===\\n');\n",
         'e7map report: override note line')
    once('fismod',
         "au_tauG_ygap = 0.05; au_kappa_wG_stab = 0.25; au_alpha_bG_y = 0.3;\n",
         "au_tauG_ygap = 0.05; au_kappa_wG_stab = 0.25; au_alpha_bG_y = 0;   // " + cite('F1') + ": IMPOSED 0 (fiscal.m sets it); [superseded 2026-11-15, row AU2.F1] the ported alpha_bG_y 0.3\n",
         'placeholder au_alpha_bG_y = 0 (ROW AU2.F1)')
    once('fismod',
         "           + au_alpha_bG_y*AU_Y_GAP\n",
         "           + au_alpha_bG_y*AU_Y_GAP   // ROW AU2.F1 (2026-11-15): au_alpha_bG_y is IMPOSED 0 (fiscal.m): the stabiliser is the exact spending-share leg above; the term stays as a zero loading\n",
         'AU_B_G equation note (the term stays)')


# ------------------------------------------------------------------------------------------------------------------------------------------------ B4  CPI rent leg
def row_B4():
    once('prmod',
         "  [name='AU_PI_AU_RENT']\n  AU_PI_AU_RENT = AU_PIBAR + AU_PI_Q_DW + res_AU_PI_AU_RENT;\n",
         "  // " + cite('B4') + ": the rent leg adds the inflation TARGET (au_piss_au + AU_PITAR_DEV, the object every deflator law adds) to the dwelling price inflation, not the belief anchor AU_PIBAR. Since R426\n"
         "  // AU_PI_Q_DW is net of the TARGET, so with the anchor here the rent LEVEL drifted by the cumulated gap between anchor and target (an anchor impulse of 1 lifted it about 14 and the CPI level about 0.93).\n"
         "  // [superseded 2026-11-15, row AU2.B4] AU_PIBAR + AU_PI_Q_DW + res_AU_PI_AU_RENT. The history twin in prices.m reads the same right-hand side, so the residual is this equation's residual on history.\n"
         "  [name='AU_PI_AU_RENT']\n  AU_PI_AU_RENT = au_piss_au + AU_PITAR_DEV + AU_PI_Q_DW + res_AU_PI_AU_RENT;\n",
         'AU_PI_AU_RENT = au_piss_au + AU_PITAR_DEV + AU_PI_Q_DW + res')
    once('prm',
         "       + port_ag.au_cpi_w_rent*(Bq + dbase.AU_PI_Q_DW.data) + ag_core_w*picore;\n",
         "       + port_ag.au_cpi_w_rent*(Tq + dbase.AU_PITAR_DEV.data + dbase.AU_PI_Q_DW.data) + ag_core_w*picore;   % ROW AU2.B4: the rent leg adds the target path (Tq = au_piss_au, AU_PITAR_DEV zero on history), as prices.mod's AU_PI_AU_RENT; [superseded 2026-11-15] Bq + AU_PI_Q_DW\n",
         'pre-overlay AU_PI_AU (piau): rent leg reads Tq + AU_PITAR_DEV')
    once('prm',
         "res_AU_PI_AU_RENT = rents - (AU_PIBAR + AU_PI_Q_DW).\n",
         "res_AU_PI_AU_RENT = rents - (au_piss_au + AU_PITAR_DEV + AU_PI_Q_DW) (ROW AU2.B4, 2026-11-15; [superseded] rents - (AU_PIBAR + AU_PI_Q_DW)).\n",
         'ROW SP.DN6 comment: the residual definition')
    once('prm',
         "dn6_res_core = zeros(size(pic)); dn6_res_rent = zeros(size(pic)); dn6_m = false(size(pic));\n",
         "dn6_res_core = zeros(size(pic)); dn6_res_rent = zeros(size(pic)); dn6_m = false(size(pic));\n"
         "dn6_tar = Tq + dbase.AU_PITAR_DEV.data;   % ROW AU2.B4 (2026-11-15): the target path on history (the rent equation's own anchor, au_piss_au + AU_PITAR_DEV; zero deviation on history), defined OUTSIDE the AUSPAC_DN6_CPI switch because the record path below reads it too\n",
         'dn6_tar defined before the AUSPAC_DN6_CPI switch')
    once('prm',
         "    dn6_res_rent(dn6_m) = dn6_r(dn6_m) - (Bq(dn6_m) + dbase.AU_PI_Q_DW.data(dn6_m));\n",
         "    dn6_res_rent(dn6_m) = dn6_r(dn6_m) - (dn6_tar(dn6_m) + dbase.AU_PI_Q_DW.data(dn6_m));   % ROW AU2.B4: the mask keeps isfinite(Bq), so no estimation or launch sample moves; [superseded 2026-11-15] Bq(dn6_m) + AU_PI_Q_DW\n",
         'dn6_res_rent = rents - (target path + AU_PI_Q_DW)')
    once('prm',
         "           + port_ag.au_cpi_w_rent*(Bq + dbase.AU_PI_Q_DW.data + dn6_res_rent) + ag_core_w*picore;\n",
         "           + port_ag.au_cpi_w_rent*(dn6_tar + dbase.AU_PI_Q_DW.data + dn6_res_rent) + ag_core_w*picore;   % ROW AU2.B4: the target path; with the residual on, this is the rents data wherever dn6_m holds\n",
         'DN6 piau reads dn6_tar')
    once('prm',
         "dbase.AU_PI_AU_RENT     = dseries(Bq + dbase.AU_PI_Q_DW.data + dn6_res_rent, dbase.dates(1), 'AU_PI_AU_RENT');\n",
         "dbase.AU_PI_AU_RENT     = dseries(dn6_tar + dbase.AU_PI_Q_DW.data + dn6_res_rent, dbase.dates(1), 'AU_PI_AU_RENT');   % ROW AU2.B4: the target path, as prices.mod's AU_PI_AU_RENT\n",
         'dbase.AU_PI_AU_RENT = target path + AU_PI_Q_DW + residual')
    once('prm',
         "      + port_ag.au_cpi_w_rent*dbase.AU_PI_AU_RENT.data + ag_core_w*picore);   % ROW SP.DN6: the rent term is AU_PI_AU_RENT = AU_PIBAR + AU_PI_Q_DW + res_AU_PI_AU_RENT\n",
         "      + port_ag.au_cpi_w_rent*dbase.AU_PI_AU_RENT.data + ag_core_w*picore);   % ROW SP.DN6: the rent term is AU_PI_AU_RENT = au_piss_au + AU_PITAR_DEV + AU_PI_Q_DW + res_AU_PI_AU_RENT (ROW AU2.B4; [superseded 2026-11-15] AU_PIBAR + AU_PI_Q_DW)\n",
         'AG-C3 comment')
    once('prm',
         "ag3r = dbase.AU_PI_AU_RENT.data - (Bq + dbase.AU_PI_Q_DW.data + dbase.res_AU_PI_AU_RENT.data); ag3r = ag3r(isfinite(ag3r));\n",
         "ag3r = dbase.AU_PI_AU_RENT.data - (Tq + dbase.AU_PITAR_DEV.data + dbase.AU_PI_Q_DW.data + dbase.res_AU_PI_AU_RENT.data); ag3r = ag3r(isfinite(ag3r));   % ROW AU2.B4: the equation's own right-hand side; [superseded 2026-11-15] Bq + AU_PI_Q_DW + res\n",
         'control AG-C3b reads the target path')


# ------------------------------------------------------------------------------------------------------------------------------------------------ B1  au_pq_rer
def row_B1():
    once('prm',
         "    'au_pq_rer',     pprod('theta_rer'));                             % ROW 2.1: 1:1, the /100 is INSIDE the fold AU_RER_PQ_GAP\n",
         "    'au_pq_rer',     pprod('theta_rer')*port_host.au_ecm_pac_pq/pprod('b0_pQ'));   % " + cite('B1') + ": the reference's LONG-RUN loading theta_rer kept at the imposed speed, x (imposed speed au_ecm_pac_pq / the reference speed b0_pQ), the rule of row CO4 = 0.0013; the /100 is INSIDE the fold AU_RER_PQ_GAP. [superseded 2026-11-15, row AU2.B1] pprod('theta_rer'), 1:1 = 0.0067, which with the speed at 0.05 (row WP3) was 5.3 times the reference's long-run effect\n",
         'port_new au_pq_rer = theta_rer x speed / b0_pQ')
    once('prm',
         "the fold, so au_pq_rer = theta_rer carries 1:1. ⛔ TRAP 17: above every dyn_ols / NLS call.\n",
         "the fold, so au_pq_rer carries theta_rer's long-run loading with no further bridge: ROW AU2.B1 (2026-11-15) scales it by the imposed speed over the reference speed, au_pq_rer = theta_rer x au_ecm_pac_pq / b0_pQ [superseded 2026-11-15, row AU2.B1: au_pq_rer = theta_rer 1:1 = 0.0067]. ⛔ TRAP 17: above every dyn_ols / NLS call.\n",
         'comment above the fold: the loading rule')
    once('prm',
         "rer_contrib = pprod('theta_rer')*rer_rng;\n",
         "rer_contrib = port_new.au_pq_rer*rer_rng;   % ROW AU2.B1: the leg's loading is the scaled one (port_new; the .mod placeholder is only set to it at the apply loop below)\n",
         'CR-2 contribution reads port_new.au_pq_rer')
    once('prm',
         "    'prices ROW 2.1 (CR-3): production''s theta_rer is ZERO -- the leg is a structural zero and should be written OUT');\n",
         "    'prices ROW 2.1 (CR-3): production''s theta_rer is ZERO -- the leg is a structural zero and should be written OUT');\n"
         "% ⭐ CONTROL AU2.B1-C1 (ROW AU2.B1, 2026-11-15) -- the loading is the reference's long-run loading at the imposed speed, theta_rer x au_ecm_pac_pq / b0_pQ = 0.0067*0.05/0.2577 = 0.0013, and it is not zero.\n"
         "assert(port_new.au_pq_rer ~= 0 && abs(port_new.au_pq_rer - pprod('theta_rer')*port_host.au_ecm_pac_pq/pprod('b0_pQ')) < 1e-15 && abs(port_new.au_pq_rer - 0.0013) < 1e-6, ...\n"
         "    'prices ROW AU2.B1: au_pq_rer = %.10f, want theta_rer x au_ecm_pac_pq / b0_pQ = 0.0013 (0.0067 x 0.05 / 0.2577)', port_new.au_pq_rer);\n",
         'CR-3 neighbour: new assert of the rule and the value')
    once('prm',
         "       && abs(pval('au_pq_rer')     - pprod('theta_rer'))       < 1e-15;\n",
         "       && abs(pval('au_pq_rer')     - port_new.au_pq_rer)       < 1e-15;   % ROW AU2.B1: the scaled loading; [superseded 2026-11-15] pprod('theta_rer')\n",
         'port_ok reads port_new.au_pq_rer')
    once('prm',
         "fprintf(fid, '  %-24s = %+.12f <- theta_rer (1:1; ladder row 2.1, the /100 is inside AU_RER_PQ_GAP)\\n', ...\n",
         "fprintf(fid, '  %-24s = %+.12f <- theta_rer x (imposed speed 0.05 / the reference speed b0_pQ): the reference''s long-run loading kept (ROW AU2.B1, the rule of row CO4)\\n', ...\n",
         'block report tag for au_pq_rer')
    once('prm',
         "fprintf(fid, '  CR-3 theta_rer = %.4f nonzero PASS; CR-4 au_pq_rer substring-free in this block, theta_rer_com = %.4f distinct PASS\\n', pprod('theta_rer'), pprod('theta_rer_com'));\n",
         "fprintf(fid, '  CR-3 theta_rer = %.4f nonzero PASS; CR-4 au_pq_rer substring-free in this block, theta_rer_com = %.4f distinct PASS\\n', pprod('theta_rer'), pprod('theta_rer_com'));\n"
         "fprintf(fid, '  ROW AU2.B1 (2026-11-15): au_pq_rer = theta_rer %.4f x au_ecm_pac_pq %.4f / b0_pQ %.4f = %.10f; its long-run effect au_pq_rer/au_ecm_pac_pq = %.4f equals the reference''s theta_rer/b0_pQ = %.4f. NOT estimated here: no regression in this block reads AU_RER_PQ_EQ or AU_RER_PQ_GAP, and the conditional NLS holds the loading fixed.\\n', ...\n"
         "        pprod('theta_rer'), port_host.au_ecm_pac_pq, pprod('b0_pQ'), port_new.au_pq_rer, port_new.au_pq_rer/port_host.au_ecm_pac_pq, pprod('theta_rer')/pprod('b0_pQ'));\n",
         'report line: the rule and the long-run effect')
    once('prmod',
         "au_pq_rer     = 0.0067;     // placeholder; = theta_rer, READ in prices.m (ladder row 2.1)\n",
         "au_pq_rer     = 0.0013;     // placeholder; = theta_rer x au_ecm_pac_pq / b0_pQ, SET in prices.m (ROW AU2.B1, 2026-11-15; prices.m asserts it within 1e-3 relative of the port value). [superseded 2026-11-15, row AU2.B1] = theta_rer 0.0067, 1:1 (ladder row 2.1)\n",
         'placeholder au_pq_rer = 0.0013 (the prices.m placeholder assert needs it)')
    once('prmod',
         "  + au_pq_rer*AU_RER_PQ_EQ(-1)\n",
         "  + au_pq_rer*AU_RER_PQ_EQ(-1)   // ROW AU2.B1 (2026-11-15): au_pq_rer = theta_rer x au_ecm_pac_pq / b0_pQ (prices.m), the reference's long-run loading at the imposed speed; [superseded 2026-11-15, row AU2.B1] theta_rer 1:1\n",
         'equation note on the leg')


# ------------------------------------------------------------------------------------------------------------------------------------------------ A5  AU_S_H_GAP
def row_A5():
    once('fismod',
         "             + au_w_sav_p*AU_PROP_H_REAL_GAP\n             - au_c_share_sav*(log(AU_HH_COR) - AU_HH_OCOR_L);\n",
         "             + au_w_sav_p*AU_PROP_H_REAL_GAP\n"
         "             + (au_w_sav_l + au_w_sav_t + au_w_sav_p)*au_dis_tax*AU_TAU_PAYG_GAP   // " + cite('A5') + ": the income-tax payable leg that AU_YH_DIS_REP carries (row TX1's au_dis_tax); without it a tax rise RAISED household financial wealth (model +0.18 per unit of the tax gap, accounting -0.16)\n"
         "             - au_c_share_sav*(log(AU_HH_COR) - AU_HH_OCOR_L);\n",
         'AU_S_H_GAP carries the income-tax payable leg')
    once('fis',
         "    shg(t)  = pval('au_w_sav_l')*wth(t) + pval('au_w_sav_t')*trh(t) + pval('au_w_sav_p')*prh(t) ...\n"
         "            - pval('au_c_share_sav')*(log(E2.AU_HH_COR(t)) - E2.AU_HH_OCOR_L(t));   % STEP G3: the x100 removed, see fiscal.mod [H12]\n",
         "    shg(t)  = pval('au_w_sav_l')*wth(t) + pval('au_w_sav_t')*trh(t) + pval('au_w_sav_p')*prh(t) ...\n"
         "            + (pval('au_w_sav_l') + pval('au_w_sav_t') + pval('au_w_sav_p'))*pval('au_dis_tax')*E2.AU_TAU_PAYG_GAP(t) ...   % ROW AU2.A5 (2026-11-15): the payable leg, as fiscal.mod's AU_S_H_GAP and this loop's yhd; the history is the law's value\n"
         "            - pval('au_c_share_sav')*(log(E2.AU_HH_COR(t)) - E2.AU_HH_OCOR_L(t));   % STEP G3: the x100 removed, see fiscal.mod [H12]\n",
         'shg history carries the income-tax payable leg')


# ------------------------------------------------------------------------------------------------------------------------------------------------ F6  au_pq_hat_gst
def row_F6():
    once('prm',
         "set_param_value('au_pq_hat_gst',  pprod('a_pQ_GST'));\n",
         "% ⭐ " + cite('F6') + ": au_pq_hat_gst, the belief companion's loading of the market price's target on the GST gap, is IMPOSED 0. A value-added price at BASIC prices carries no GST, and the ported\n"
         "% a_pQ_GST = 0.05 [superseded 2026-11-15, row AU2.F6] read a FRACTION-class gap (AU_TAU_GST_GAP, row FC3) in a PERCENT-class law (AU_PQ_HAT is percent, no x100 bridge). Set HERE, before the history of AU_PQ_HAT\n"
         "% below (agst_pqh) is built, so the history is the law the joint carries. The gap itself, its persistence au_tau_gst_rho and the consumer-price leg au_pc_gst*100*AU_TAU_GST_GAP (row FC3) are not touched.\n"
         "set_param_value('au_pq_hat_gst',  0);\n",
         'au_pq_hat_gst imposed 0')
    once('prm',
         "assert(abs(pval('au_pq_hat_gst') - pprod('a_pQ_GST')) < 1e-15 ...\n",
         "assert(pval('au_pq_hat_gst') == 0 ...   % ROW AU2.F6: imposed 0; [superseded 2026-11-15] abs(pval('au_pq_hat_gst') - pprod('a_pQ_GST')) < 1e-15\n",
         'port assert: au_pq_hat_gst must be the imposed 0')
    once('prm',
         "    'M6 S7D / ROW FC2: the tau_GST port did not take (au_tau_gst_y must be the imposed 0)');\n",
         "    'M6 S7D / ROW FC2 / ROW AU2.F6: the tau_GST port did not take (au_tau_gst_y and au_pq_hat_gst must be the imposed 0)');\n",
         'port assert message')
    once('prm',
         "agst_pqh = pprod('a_pQ_GST');\n",
         "agst_pqh = pval('au_pq_hat_gst');   % ROW AU2.F6: the model value (imposed 0), so the companion history is the law the joint carries. [superseded 2026-11-15, row AU2.F6] pprod('a_pQ_GST') = 0.05\n",
         'history coefficient agst_pqh reads the model value')
    once('prm',
         "fprintf(fid, '  %-24s = %+.10f   PORTED a_pQ_GST — M6 S7D, the LAST loading of this vector\\n', ...\n",
         "fprintf(fid, '  %-24s = %+.10f   <- IMPOSED 0 (ROW AU2.F6: a value-added price at basic prices carries no GST; the ported 0.05 read a fraction-class gap in a percent-class law)\\n', ...\n",
         'block report tag for au_pq_hat_gst')
    once('prmod',
         "au_pq_hat_gst = 0.05;  au_tau_gst_rho = 0.90;  au_tau_gst_y = 0;   // ROW FC2: au_tau_gst_y IMPOSED 0 (prices.m sets it); [superseded 2026-11-14] alpha_tau 0.05\n",
         "au_pq_hat_gst = 0;  au_tau_gst_rho = 0.90;  au_tau_gst_y = 0;   // ROW FC2: au_tau_gst_y IMPOSED 0 (prices.m sets it); [superseded 2026-11-14] alpha_tau 0.05. " + cite('F6') + ": au_pq_hat_gst IMPOSED 0 (prices.m sets it); [superseded 2026-11-15, row AU2.F6] a_pQ_GST 0.05\n",
         'placeholder au_pq_hat_gst = 0 (ROW AU2.F6)')
    once('prmod',
         "            + au_pq_hat_gst*AU_TAU_GST_GAP(-1) + res_b_pqhat;\n",
         "            + au_pq_hat_gst*AU_TAU_GST_GAP(-1) + res_b_pqhat;   // ROW AU2.F6 (2026-11-15): au_pq_hat_gst is IMPOSED 0 (prices.m): a value-added price at basic prices carries no GST; the term stays as a zero loading\n",
         'AU_PQ_HAT equation note (the term stays)')


# ------------------------------------------------------------------------------------------------------------------------------------------------ F2  AU_TLS_N reads the GST gap
def row_F2():
    once('ident',
         "au_tlsp_inv*AU_IV_L*AU_PGDP);   // NOMINAL taxes less subsidies, the same weights",
         "au_tlsp_inv*AU_IV_L*AU_PGDP) + AU_TAU_GST_GAP*AU_EN_C;   // " + cite('F2') + ": product taxes read the GST gap (a FRACTION, row FC3) on nominal consumption, so a GST change is booked as the tax it is and not as market surplus (AU_VN_NM is the residual of AU_YEN); AU_XR_TLS and the real AU_TLS are unchanged. NOMINAL taxes less subsidies, the same weights",
         'AU_TLS_N = AU_XR_TLS*(...) + AU_TAU_GST_GAP*AU_EN_C')
    once('sec',
         "tlsn = xr .* ((tw.cnr*(1 - crs) + tw.crent*crs).*EN(:, 1) + tw.ibx*EN(:, 2) + tw.ih*EN(:, 3) + tw.gc*EN(:, 4) + tw.gi*EN(:, 5) + tw.x*EN(:, 6) + tw.inv*ivl .* (yen ./ ygdp));\n",
         "% ⭐ " + cite('F2') + ": AU_TLS_N carries the GST gap on nominal consumption (simulation/identities/model.inc: + AU_TAU_GST_GAP*AU_EN_C), so its history does too (law = history). AU_XR_TLS is NOT changed: it is the REAL ratio, fitted above\n"
         "% to the real ABS series (qtls ./ dem), and AU_TLS is real; the nominal AU_TLS_N is derived from it and so absorbs the term here, and the nominal discrepancy AU_SD_N = AU_YEN - AU_GVAN - AU_TLS_N (and AU_SDN_S) take the\n"
         "% opposite sign on history (the income account still closes: AU_GDPI_N carries tlsn). AU_TAU_GST_GAP is built by prices.m (PILOT 7c, before both passes of this file, finite from the first quarter) and is a FRACTION.\n"
         "gst_f2 = g('AU_TAU_GST_GAP'); assert(all(isfinite(gst_f2(isfinite(xr)))), 'build_sector_layer ROW AU2.F2: AU_TAU_GST_GAP is not finite wherever AU_XR_TLS is -- prices.m (PILOT 7c) must run before this file');\n"
         "tlsn = xr .* ((tw.cnr*(1 - crs) + tw.crent*crs).*EN(:, 1) + tw.ibx*EN(:, 2) + tw.ih*EN(:, 3) + tw.gc*EN(:, 4) + tw.gi*EN(:, 5) + tw.x*EN(:, 6) + tw.inv*ivl .* (yen ./ ygdp)) + gst_f2 .* EN(:, 1);   % ROW AU2.F2: + the GST gap on nominal consumption, as the identity\n",
         'tlsn history carries + AU_TAU_GST_GAP * AU_EN_C (AU_XR_TLS unchanged)')


FUNCS = dict(G1=row_G1, G2=row_G2, G3=row_G3, F1=row_F1, B4=row_B4, B1=row_B1, A5=row_A5, F6=row_F6, F2=row_F2)
for r in ROWS:
    CUR[0] = r
    FUNCS[r]()

# ------------------------------------------------------------------------------------------------------------------------------------------------ write
for k, p in FILES.items():
    p.write_text(T[k], encoding='utf-8')
print('apply_AU2: rows %s applied under %s' % (','.join(ROWS), A))
for l in LOG:
    print('  edit  ' + l)
print('OWED AT LANDING (not touched): rebuild the blocks and joints (run_pilot.m: dwelling, mining, prices, fiscal blocks re-mint/re-run; build_sector_layer), Tier D / light battery,')
print('  provenance_pin / auspac_structure_pin S4 (au_alpha_bG_y, au_pq_hat_gst become exactly-zero IMPOSED parameters), unit_bridges_pin au_pq_rer row (factor 1 no longer holds),')
print('  minted_loadings_pin + verdicts (prices_c2:AU_TAU_GST_GAP), identity_history_pin (AU_S_H_GAP HEAD), coverage_map_pin au_pq_rer, every *_report.txt, auspac_model_object.json,')
print('  probes/mce_native_xcheck_probe.m (expects an ll component on pac_ih), probes/mce_wedge_probe.m (dwelling kinds), probes/pf_price_host_rate_probe.m (A-C1: mining trend = its own target).')
