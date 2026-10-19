#!/usr/bin/env python3
"""apply_SP_H5.py -- ROW SP.H5 (R279, PREREG_SP_H5.md; register §1.-920): the commodity price's history is the REAL US$ price (the RBA US$ index over the
US CPI, data/real_commodity_prices_q.csv); the A$ income objects read the REAL A$ commodity price
    AU_PCOM_AUD_L   = AU_PCOM_L   + AU_S_GAP/100 + AU_XUSD_W     (the real exchange-rate GAP: a current-price income object)
    AU_PCOM_AUD_BAR = AU_PCOM_BAR + AU_S_BAR/100 + AU_XUSD_W     (the equilibrium real exchange rate S_BAR: the NFA anchor's equilibrium object)
with AU_XUSD_W an exogenous cross-rate wedge whose history makes AU_PCOM_AUD_L = log(A$ index / AU CPI) exactly, held at launch forward; AU_S_GAP and AU_S_BAR
are PERCENT, so the /100 bridges are visible. A$ objects: mining cash flow (the live target) and its short-run leg, outward income, GNI, the NFA anchor, the
fiscal resource-revenue launch constants; each with the A$ norm au_pcom_aud_norm = mean(AU_PCOM_AUD_L). US$ stays (world, real): the AU_DPCOM law, oil/fuel,
AU_PCM_F_L, the RER's terms-of-trade leg, S_BAR's FEER term (au_pcom_norm), AU_QM_GAP, AU_TB_GAP, the mining PAC expectation (mining.m writes it on
AU_PCOM_L(-1): the random-walk exchange-rate belief). No comment or square bracket on any .inc line. Usage: apply_SP_H5.py [--root <auspac>] [--dry]."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; E = {}
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_H5: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
BD, MM, MD, FM, FD, FS = 'data/build_dbase.m', 'blocks/mining.m', 'blocks/mining.mod', 'blocks/financial.m', 'blocks/financial.mod', 'blocks/fiscal.m'
IM, IN, IX = 'simulation/identities/model.inc', 'simulation/identities/endogenous.inc', 'simulation/identities/exogenous.inc'
assert 'ROW SP.H5' not in (root / BD).read_text(encoding='utf-8'), 'apply_SP_H5: sentinel present'

# 1. build_dbase: the REAL US$ history; the A$ index kept for the A$ objects
rep(BD, "pcom      = align_on(qkey(P.date), P.GRCPAIAD, mk);\nAU_PCOM_L = log(pcom);\n",
        "% ⭐ ROW SP.H5 (R279, register §1.-920, audit H5): the model's AU_PCOM_L is a REAL world price (its law has no inflation drift), so its history is the\n"
        "% REAL US$ commodity price -- the RBA US$ index over the US CPI (data/real_commodity_prices_q.csv, data/build_real_commodity_q.py). [superseded\n"
        "% 2026-10-19, row SP.H5] log(GRCPAIAD), the NOMINAL A$ index, whose inflation drift the random-walk AU_PCOM_BAR absorbed on history.\n"
        "h5_R = auspac_cut(readtable(fullfile(root, '..', '..', 'data', 'real_commodity_prices_q.csv'), 'TextType', 'string'), 'real_commodity_prices_q.csv');\n"
        "h5_k = str2double(extractBefore(h5_R.date, 'Q'))*4 + str2double(extractAfter(h5_R.date, 'Q')) - 1;\n"
        "AU_PCOM_L = align_on(h5_k, h5_R.pcom_usd_real, mk);\n"
        "h5_aud = align_on(qkey(P.date), P.GRCPAIAD, mk);   % the A$ index, deflated by the AU CPI below for the A$ objects' history\n")
rep(BD, "addpath(fileparts(root)); es = emp_division_shares(dbase.dates(1), dbase.nobs); nall = dbase.AU_N.data;\n",
        "% ⭐ ROW SP.H5: the REAL A$ commodity price (the A$ index over the AU CPI) and the cross-rate wedge that makes the identity\n"
        "% AU_PCOM_AUD_L = AU_PCOM_L + AU_S_GAP/100 + AU_XUSD_W hold on history (AU_S_GAP PERCENT: the visible /100).\n"
        "h5_audr = log(h5_aud) - log(dbase.AU_PQ.data);\n"
        "dbase.AU_PCOM_AUD_L = dseries(h5_audr, dbase.dates(1), 'AU_PCOM_AUD_L');\n"
        "dbase.AU_XUSD_W = dseries(h5_audr - dbase.AU_PCOM_L.data - dbase.AU_S_GAP.data/100, dbase.dates(1), 'AU_XUSD_W');\n"
        "h5_ok = isfinite(dbase.AU_XUSD_W.data); h5_c = max(abs(dbase.AU_PCOM_L.data(h5_ok) + dbase.AU_S_GAP.data(h5_ok)/100 + dbase.AU_XUSD_W.data(h5_ok) - h5_audr(h5_ok)));\n"
        "assert(sum(h5_ok) >= 100 && h5_c < 1e-12, 'build_dbase ROW SP.H5: the A$ commodity identity misses its history by %.3e', h5_c);\n"
        "fprintf('build_dbase ROW SP.H5: real US$ commodity price launch %+.4f; real A$ %+.4f; wedge %+.4f (%d quarters)\\n', dbase.AU_PCOM_L.data(find(h5_ok, 1, 'last')), h5_audr(find(h5_ok, 1, 'last')), dbase.AU_XUSD_W.data(find(h5_ok, 1, 'last')), sum(h5_ok));\n"
        "addpath(fileparts(root)); es = emp_division_shares(dbase.dates(1), dbase.nobs); nall = dbase.AU_N.data;\n")

# 2. identities
rep(IN, "\tAU_C_RDEV;", "\tAU_C_RDEV\n\tAU_PCOM_AUD_L\n\tAU_PCOM_AUD_BAR;")
rep(IX, "\tAU_SD\n", "\tAU_SD\n\tAU_XUSD_W\n")
rep(IM, "[name='AU_COE', type='longrun']\n",
        "[name='AU_PCOM_AUD_L']\n"
        "AU_PCOM_AUD_L = AU_PCOM_L + AU_S_GAP/100 + AU_XUSD_W;   // ROW SP.H5 (R279, register §1.-920): the REAL A$ commodity price, read by the A$ income objects\n\n"
        "[name='AU_PCOM_AUD_BAR']\n"
        "AU_PCOM_AUD_BAR = AU_PCOM_BAR + AU_S_BAR/100 + AU_XUSD_W;   // ROW SP.H5: its equilibrium counterpart at the FEER, read by the NFA anchor\n\n"
        "[name='AU_COE', type='longrun']\n")

# 3. mining: the live target's cash flow and the short-run leg in A$ (the PAC expectation stays on US$ states, mining.m:573)
rep(MD, "varexo\nAU_ELS_L\n", "varexo\nAU_PCOM_AUD_L\nAU_ELS_L\n")
rep(MD, "  + au_ib_m_pcom_sr*diff(AU_PCOM_L)\n", "  + au_ib_m_pcom_sr*diff(AU_PCOM_AUD_L)   // ROW SP.H5: the A$ price (an appreciation lowers it on impact)\n")
rep(MD, "  AU_CF_IBM_GAP = (1 - au_s_rent_m)*AU_PCOM_L;\n", "  AU_CF_IBM_GAP = (1 - au_s_rent_m)*AU_PCOM_AUD_L;   // ROW SP.H5: mining cash flow in REAL A$\n")
rep(MM, "l1_cf = (1 - pval('au_s_rent_m')) * dbase.AU_PCOM_L.data;\n",
        "l1_cf = (1 - pval('au_s_rent_m')) * dbase.AU_PCOM_AUD_L.data;   % ROW SP.H5 (register §1.-920): cash flow in REAL A$\n")

# 4. financial: the A$ norm, NFA anchor, outward income, GNI
rep(FD, "AU_PCOM_L\nAU_PCOM_BAR\nAU_WDR_DD   //", "AU_PCOM_L\nAU_PCOM_BAR\nAU_PCOM_AUD_L\nAU_PCOM_AUD_BAR\nAU_WDR_DD   //")
rep(FD, "au_i_ss au_tp_ss au_pcom_norm\n", "au_i_ss au_tp_ss au_pcom_norm au_pcom_aud_norm\n")
rep(FD, "au_tp_ss = 0.3; au_pcom_norm = 0.0;", "au_tp_ss = 0.3; au_pcom_norm = 0.0; au_pcom_aud_norm = 0.0;")
rep(FD, "             - au_phi_fo*au_wqn_m*100*(AU_PCOM_BAR - au_pcom_norm);\n",
        "             - au_phi_fo*au_wqn_m*100*(AU_PCOM_AUD_BAR - au_pcom_aud_norm);   // ROW SP.H5: the A$ equilibrium commodity price\n")
rep(FD, "  AU_INC_OUT_GAP = au_phi_fo*au_wqn_m*(100*(AU_PCOM_L - au_pcom_norm) + 100*AU_QM_GAP)\n",
        "  AU_INC_OUT_GAP = au_phi_fo*au_wqn_m*(100*(AU_PCOM_AUD_L - au_pcom_aud_norm) + 100*AU_QM_GAP)   // ROW SP.H5: A$\n")
rep(FD, "  AU_GNI_GAP = 100*AU_Y_GAP + au_w_x_res*au_w_x*100*(AU_PCOM_L - au_pcom_norm) - AU_INC_OUT_GAP;\n",
        "  AU_GNI_GAP = 100*AU_Y_GAP + au_w_x_res*au_w_x*100*(AU_PCOM_AUD_L - au_pcom_aud_norm) - AU_INC_OUT_GAP;   // ROW SP.H5: A$\n")
rep(FM, "set_param_value('au_pcom_norm', h7_norm);\nassert(abs(pval('au_pcom_norm') - h7_norm) < 1e-12, 'financial STEP H: au_pcom_norm did not land');\n",
        "set_param_value('au_pcom_norm', h7_norm);\nassert(abs(pval('au_pcom_norm') - h7_norm) < 1e-12, 'financial STEP H: au_pcom_norm did not land');\n"
        "% ⭐ ROW SP.H5 (R279, register §1.-920): the A$ objects' norm and the NFA anchor's A$ equilibrium price (S_BAR is built above).\n"
        "h5_al = dbase.AU_PCOM_AUD_L.data; h5_norm = mean(h5_al(isfinite(h5_al)));\n"
        "set_param_value('au_pcom_aud_norm', h5_norm);\n"
        "assert(abs(pval('au_pcom_aud_norm') - h5_norm) < 1e-12, 'financial ROW SP.H5: au_pcom_aud_norm did not land');\n"
        "dbase.AU_PCOM_AUD_BAR = dseries(dbase.AU_PCOM_BAR.data + dbase.AU_S_BAR.data/100 + dbase.AU_XUSD_W.data, dbase.dates(1), 'AU_PCOM_AUD_BAR');\n")
rep(FM, "h7in = {'AU_Y_GAP','AU_USTP_GAP','AU_I_AU','AU_I10Y_GAP','AU_PCOM_BAR'};\n",
        "h7in = {'AU_Y_GAP','AU_USTP_GAP','AU_I_AU','AU_I10Y_GAP','AU_PCOM_BAR','AU_PCOM_AUD_BAR'};   % ROW SP.H5: + the A$ equilibrium price\n")
rep(FM, "    nfa(t) = h7_ero*nfa(t-1) - pval('au_phi_fo')*pval('au_wqn_m')*100*(H.AU_PCOM_BAR(t) - h7_norm);\n",
        "    nfa(t) = h7_ero*nfa(t-1) - pval('au_phi_fo')*pval('au_wqn_m')*100*(H.AU_PCOM_AUD_BAR(t) - h5_norm);   % ROW SP.H5: A$\n")
rep(FM, "pf_gni = 100*dbase.AU_Y_GAP.data + pval('au_w_x_res')*pval('au_w_x')*100*(dbase.AU_PCOM_L.data - pval('au_pcom_norm')) - r37_z;\n",
        "pf_gni = 100*dbase.AU_Y_GAP.data + pval('au_w_x_res')*pval('au_w_x')*100*(dbase.AU_PCOM_AUD_L.data - pval('au_pcom_aud_norm')) - r37_z;   % ROW SP.H5: A$\n")

# 5. fiscal: the resource-revenue launch constants on the A$ price and its norm (read from financial's parameter values, as before)
rep(FS, "e7_pcl  = dbase.AU_PCOM_L.data;\n", "e7_pcl  = dbase.AU_PCOM_AUD_L.data;   % ROW SP.H5 (register §1.-920): resource revenue is an A$ income object\n")
rep(FS, "e7_fin_tok = regexp(e7_fin_pv, 'au_pcom_norm\\s*=\\s*([-+0-9.eE]+)\\s*;', 'tokens', 'once');\n",
        "e7_fin_tok = regexp(e7_fin_pv, 'au_pcom_aud_norm\\s*=\\s*([-+0-9.eE]+)\\s*;', 'tokens', 'once');   % ROW SP.H5: the A$ norm\n")
rep(FS, "au_gosm_y0 = E.AU_GOS_M(e7t1)/E.AU_YEN(e7t1)     - d3_s_vn0*(E.AU_PCOM_L(e7t1)   - e7_norm);\n"
        "au_vnm_y0  = E.AU_VN_M(e7t1-1)/E.AU_YEN(e7t1-1)  - d3_s_vn0*(E.AU_PCOM_L(e7t1-1) - e7_norm);\n",
        "au_gosm_y0 = E.AU_GOS_M(e7t1)/E.AU_YEN(e7t1)     - d3_s_vn0*(e7_pcl(e7t1)   - e7_norm);   % ROW SP.H5: the A$ price\n"
        "au_vnm_y0  = E.AU_VN_M(e7t1-1)/E.AU_YEN(e7t1-1)  - d3_s_vn0*(e7_pcl(e7t1-1) - e7_norm);\n")
rep(FS, "d3_rev_old_T = chi_cit0*100*(E.AU_PCOM_L(e7t1) - e7_norm) + chi_roy0*100*(E.AU_PCOM_L(e7t1-1) - e7_norm);\n",
        "d3_rev_old_T = chi_cit0*100*(e7_pcl(e7t1) - e7_norm) + chi_roy0*100*(e7_pcl(e7t1-1) - e7_norm);   % ROW SP.H5\n")
if DRY: print('apply_SP_H5: DRY -- all anchors found once; %s' % ', '.join(sorted(E))); sys.exit(0)
for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_H5: edited', root / rel)
