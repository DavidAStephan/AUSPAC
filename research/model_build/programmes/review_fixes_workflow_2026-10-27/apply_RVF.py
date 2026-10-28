#!/usr/bin/env python3
"""apply_RVF.py -- PROGRAMME RV, batch F (PREREG_RVF.md; principal's rulings R368 + R369, register §1.-1059).
  R368 (RVQ1, E1): the A$ commodity price reads the TOTAL real exchange rate,
        AU_PCOM_AUD_L = AU_PCOM_L + (AU_S_GAP + AU_S_BAR)/100 + AU_XUSD_W,
      and the cross-rate wedge AU_XUSD_W is rebuilt NET of AU_S_BAR (financial.m, where AU_S_BAR's history exists; build_dbase no longer
      builds it). On history AU_PCOM_AUD_L is still the data; AU_PCOM_AUD_EQ = data - AU_S_GAP/100 (the A$ price at the equilibrium rate)
      and AU_PCOM_AUD_BAR stop double-counting AU_S_BAR. W3E-R's K5a reconstruction gains the AU_S_BAR term.
  R369 (RVQ7, I4): the mining companion forecasts the A$ commodity component: its target law prices
        theta_ibm*(AU_PCOM_GAP(-1) + AU_PCOM_BAR(-1) - au_bm_theta_rer*(AU_PCOM_BAR(-1) - au_bm_pcom_norm) + AU_S_GAP(-1)/100)
      (AU_S_BAR's commodity leg written out -- a member AU_S_BAR would be collinear with AU_PCOM_BAR, mining.mod's own SUR warning), with a
      belief member AU_S_GAP = au_bm_s_rho*AU_S_GAP(-1) (rho_s ported); the BGP1 own-target slot prices
        au_ibm_cf_load*(1-au_s_rent_m)*(AU_PCOM_L(-1) + (AU_S_GAP(-1) + AU_S_BAR(-1))/100),
      the A$ commodity component net of the exogenous wedge. SP.DN8-P2 (h unchanged run to run) skips exactly the re-mint run.
Usage: apply_RVF.py --root <clone>/auspac [--dry]."""
import sys, pathlib
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else None
assert root is not None and (root / 'model' / 'consumption_joint.mod').is_file(), 'apply_RVF: --root <...>/auspac is required'
DRY = '--dry' in sys.argv; E = {}; REG = 'register §1.-1059'
def txt(rel): return E.get(rel) or (root / rel).read_text(encoding='utf-8')
def rep(rel, old, new, n=1):
    s = txt(rel); c = s.count(old)
    assert c == n, 'apply_RVF: %s anchor found %dx (want %d): %r' % (rel, c, n, old[:100]); E[rel] = s.replace(old, new.replace('@REG@', REG))
assert 'R368' not in (root / 'simulation/identities/model.inc').read_text(encoding='utf-8'), 'apply_RVF: already applied'

# =================================== R368 ===================================
# .inc comment: NO square brackets (a bracket in any .inc line is read as an equation tag, Dynare 7 trap)
rep('simulation/identities/model.inc', "AU_PCOM_AUD_L = AU_PCOM_L + AU_S_GAP/100 + AU_XUSD_W;   // ROW SP.H5",
    "AU_PCOM_AUD_L = AU_PCOM_L + (AU_S_GAP + AU_S_BAR)/100 + AU_XUSD_W;   // R368 (@REG@): the A$ price at the TOTAL real rate, the wedge net of AU_S_BAR; ROW SP.H5")
rep('data/build_dbase.m', "dbase.AU_XUSD_W = dseries(h5_audr - dbase.AU_PCOM_L.data - dbase.AU_S_GAP.data/100, dbase.dates(1), 'AU_XUSD_W');\n"
    "h5_ok = isfinite(dbase.AU_XUSD_W.data); h5_c = max(abs(dbase.AU_PCOM_L.data(h5_ok) + dbase.AU_S_GAP.data(h5_ok)/100 + dbase.AU_XUSD_W.data(h5_ok) - h5_audr(h5_ok)));\n"
    "assert(sum(h5_ok) >= auspac_min_obs(100) && h5_c < 1e-12, 'build_dbase ROW SP.H5: the A$ commodity identity misses its history by %.3e (or covers %d quarters)', h5_c, sum(h5_ok));   % SP.FE1: cut-aware floor\n"
    "fprintf('build_dbase ROW SP.H5: real US$ commodity price launch %+.4f; real A$ %+.4f; wedge %+.4f (%d quarters)\\n', dbase.AU_PCOM_L.data(find(h5_ok, 1, 'last')), h5_audr(find(h5_ok, 1, 'last')), dbase.AU_XUSD_W.data(find(h5_ok, 1, 'last')), sum(h5_ok));",
    "% ⭐ R368 (@REG@): the cross-rate wedge AU_XUSD_W is built in financial.m, NET of AU_S_BAR (AU_PCOM_AUD_L = AU_PCOM_L + (AU_S_GAP + AU_S_BAR)/100\n"
    "% + AU_XUSD_W), where AU_S_BAR's history exists. [superseded] AU_XUSD_W = h5_audr - AU_PCOM_L - AU_S_GAP/100 here.\n"
    "h5_ok = isfinite(h5_audr) & isfinite(dbase.AU_PCOM_L.data);\n"
    "assert(sum(h5_ok) >= auspac_min_obs(100), 'build_dbase ROW SP.H5: the real A$ commodity price covers %d quarters', sum(h5_ok));   % SP.FE1: cut-aware floor\n"
    "fprintf('build_dbase ROW SP.H5: real US$ commodity price launch %+.4f; real A$ %+.4f (%d quarters; the wedge is built in financial.m, R368)\\n', dbase.AU_PCOM_L.data(find(h5_ok, 1, 'last')), h5_audr(find(h5_ok, 1, 'last')), sum(h5_ok));")
rep('blocks/financial.m', "dbase.AU_PCOM_AUD_EQ = dseries(dbase.AU_PCOM_L.data + dbase.AU_S_BAR.data/100 + dbase.AU_XUSD_W.data, dbase.dates(1), 'AU_PCOM_AUD_EQ');",
    "% ⭐ R368 (@REG@): the wedge NET of AU_S_BAR, so AU_PCOM_AUD_L = AU_PCOM_L + (AU_S_GAP + AU_S_BAR)/100 + AU_XUSD_W holds on history and\n"
    "% AU_PCOM_AUD_EQ = data - AU_S_GAP/100 and AU_PCOM_AUD_BAR stop counting AU_S_BAR twice. [superseded] built in build_dbase as data - AU_PCOM_L - AU_S_GAP/100.\n"
    "dbase.AU_XUSD_W = dseries(dbase.AU_PCOM_AUD_L.data - dbase.AU_PCOM_L.data - (dbase.AU_S_GAP.data + dbase.AU_S_BAR.data)/100, dbase.dates(1), 'AU_XUSD_W');\n"
    "r368_ok = isfinite(dbase.AU_XUSD_W.data);\n"
    "r368_c = max(abs(dbase.AU_PCOM_L.data(r368_ok) + (dbase.AU_S_GAP.data(r368_ok) + dbase.AU_S_BAR.data(r368_ok))/100 + dbase.AU_XUSD_W.data(r368_ok) - dbase.AU_PCOM_AUD_L.data(r368_ok)));\n"
    "assert(sum(r368_ok) >= auspac_min_obs(100) && r368_c < 1e-12, 'financial R368: the A$ commodity identity misses its history by %.3e (or covers %d quarters)', r368_c, sum(r368_ok));\n"
    "fprintf('financial R368: the A$ commodity wedge net of AU_S_BAR -- launch %+.4f (identity %.1e, %d quarters)\\n', dbase.AU_XUSD_W.data(find(r368_ok, 1, 'last')), r368_c, sum(r368_ok));\n"
    "dbase.AU_PCOM_AUD_EQ = dseries(dbase.AU_PCOM_L.data + dbase.AU_S_BAR.data/100 + dbase.AU_XUSD_W.data, dbase.dates(1), 'AU_PCOM_AUD_EQ');")
PG = 'gates/pf_gates_auspac.m'
rep(PG, "w3cP = w3cf*w3dvx('AU_PCOM_L'); w3cS = 0*w3cP; if w3aud, w3cS = w3cf*w3dvx('AU_S_GAP')/100; end",
        "w3cP = w3cf*w3dvx('AU_PCOM_L'); w3cS = 0*w3cP; if w3aud, w3cS = w3cf*(w3dvx('AU_S_GAP') + w3dvx('AU_S_BAR'))/100; end   % R368: the TOTAL real rate")

# =================================== R369 ===================================
D = 'blocks/mining.mod'
rep(D, "\nAU_PCOM_GAP\n", "\nAU_PCOM_GAP\nAU_S_GAP   // R369 (@REG@): a BELIEF member of esat_mining only (its law below is not cherrypicked; the joint keeps financial's)\n")
rep(D, "\nres_AU_IB_M_O\n", "\nres_AU_IB_M_O\nres_bm_s_gap   // R369: the belief exchange-rate member's innovation (block-local)\n")
rep(D, "\nau_rho_pcomgap\n", "\nau_rho_pcomgap\nau_bm_s_rho\nau_bm_theta_rer\nau_bm_pcom_norm\n")
rep(D, "au_rho_pcomgap      = 0.90;", "au_rho_pcomgap      = 0.90;\nau_bm_s_rho = 0.775; au_bm_theta_rer = 0.214; au_bm_pcom_norm = 0;   // R369: placeholders, set by mining.m (rho_s, theta_rer_com, the AU_PCOM_BAR mean)")
rep(D, "          eqtags = ['AU_IB_M_O', 'AU_PCOM_GAP', 'AU_PCOM_BAR', 'AU_DPCOM']);",
       "          eqtags = ['AU_IB_M_O', 'AU_PCOM_GAP', 'AU_PCOM_BAR', 'AU_DPCOM', 'AU_S_GAP_BM']);   // R369: + the belief exchange rate")
rep(D, "  [name='AU_IB_M_O']\n  AU_IB_M_O = theta_ibm*(AU_PCOM_GAP(-1) + AU_PCOM_BAR(-1)) + res_AU_IB_M_O;",
       "  // ⭐ R369 (@REG@, RVQ7): the companion forecasts the A$ COMMODITY COMPONENT the target reads since SP.H5 (and at the TOTAL real rate since\n"
       "  // R368): the US$ price plus the exchange rate, AU_S_BAR's commodity leg written out (-theta_rer*(AU_PCOM_BAR - norm), percent/100) and\n"
       "  // AU_S_GAP a belief member. [superseded] AU_IB_M_O = theta_ibm*(AU_PCOM_GAP(-1) + AU_PCOM_BAR(-1)) + res_AU_IB_M_O; (production's var_ib_m, US$)\n"
       "  [name='AU_IB_M_O']\n"
       "  AU_IB_M_O = theta_ibm*(AU_PCOM_GAP(-1) + AU_PCOM_BAR(-1) - au_bm_theta_rer*(AU_PCOM_BAR(-1) - au_bm_pcom_norm) + AU_S_GAP(-1)/100) + res_AU_IB_M_O;\n\n"
       "  // ⭐ R369: the BELIEF exchange-rate gap, an AR(1) at the live law's ported persistence rho_s (its commodity, UIP and NFA legs omitted: the\n"
       "  // companion carries no rate or NFA state). Not cherrypicked -- AU_S_GAP's live law stays financial.mod's.\n"
       "  [name='AU_S_GAP_BM']\n"
       "  AU_S_GAP = au_bm_s_rho*AU_S_GAP(-1) + res_bm_s_gap;")
M = 'blocks/mining.m'
rep(M, "set_param_value('au_rho_pcomgap', 1 - pprod('lambda_pcom'));",
       "set_param_value('au_rho_pcomgap', 1 - pprod('lambda_pcom'));\n"
       "% ⭐ R369 (@REG@): the A$ companion's three constants -- the live law's persistence rho_s, AU_S_BAR's commodity loading theta_rer_com and its\n"
       "% norm (the mean of the finite AU_PCOM_BAR history, financial_anchors.m's rule) -- READ, never typed.\n"
       "set_param_value('au_bm_s_rho', pprod('rho_s')); set_param_value('au_bm_theta_rer', pprod('theta_rer_com'));\n"
       "r369_pcb = dbase.AU_PCOM_BAR.data; set_param_value('au_bm_pcom_norm', mean(r369_pcb(isfinite(r369_pcb))));\n"
       "assert(abs(pval('au_bm_s_rho') - pprod('rho_s')) < 1e-12 && abs(pval('au_bm_theta_rer') - pprod('theta_rer_com')) < 1e-12, 'mining R369: the A$ companion constants did not land');")
rep(M, "if isfile('mining_block_report.txt')\n    dn8_txt = fileread('mining_block_report.txt'); dn8_w = 0; dn8_n = 0;",
       "% ⭐ R369 (@REG@) IS the legitimate re-mint this control names: it is skipped exactly when the prior report predates the A$ companion (no\n"
       "% h_pac_mining_var_AU_S_GAP_lag_1 line), and runs again from the next pilot on.\n"
       "r369_prior = ''; if isfile('mining_block_report.txt'), r369_prior = fileread('mining_block_report.txt'); end\n"
       "if isfile('mining_block_report.txt') && ~contains(r369_prior, 'h_pac_mining_var_AU_S_GAP_lag_1')\n"
       "    fprintf('mining ROW SP.DN8 (P2): SKIPPED -- the R369 re-mint run (the prior report predates the A$ companion)\\n');\n"
       "elseif isfile('mining_block_report.txt')\n    dn8_txt = fileread('mining_block_report.txt'); dn8_w = 0; dn8_n = 0;")
rep(M, "newterm = 'h_pac_mining_var_AU_IB_M_O_lag_1*(au_ibm_cf_load*(1-au_s_rent_m)*AU_PCOM_L(-1))';",
       "newterm = 'h_pac_mining_var_AU_IB_M_O_lag_1*(au_ibm_cf_load*(1-au_s_rent_m)*(AU_PCOM_L(-1)+(AU_S_GAP(-1)+AU_S_BAR(-1))/100))';   % R369: the A$ component (TOTAL real rate) net of the exogenous wedge")
# R369 consequence for mining.m's STEP L1 control C1 (RVF Addendum A): the control asserts the BELIEF law still carries theta_ibm (the unfold
# left the companion alone). R369 keeps theta_ibm and adds the A$ terms inside its bracket, so the control asserts R369's law, exactly.
rep(M, "assert(count(l1_code, 'AU_IB_M_O = theta_ibm*(AU_PCOM_GAP(-1) + AU_PCOM_BAR(-1))') == 1, ...",
       "assert(count(l1_code, 'AU_IB_M_O = theta_ibm*(AU_PCOM_GAP(-1) + AU_PCOM_BAR(-1) - au_bm_theta_rer*(AU_PCOM_BAR(-1) - au_bm_pcom_norm) + AU_S_GAP(-1)/100)') == 1, ...   % R369 (@REG@): the A$ companion law")
if DRY:
    for k in E: print('would write', k)
else:
    for k, v in E.items(): (root / k).write_text(v, encoding='utf-8'); print('apply_RVF: wrote', k)
