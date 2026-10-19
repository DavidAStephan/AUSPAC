#!/usr/bin/env python3
"""apply_SP_H5R.py -- ROW SP.H5R (R288, PREREG_SP_H5R.md; register §1.-924): on top of SP.H5, the ACCUMULATING A$ income objects (outward income, which the
NFA integrates; GNI; the fiscal resource-revenue launch constants) read the A$ commodity price at the EQUILIBRIUM real exchange rate,
    AU_PCOM_AUD_EQ = AU_PCOM_L + AU_S_BAR/100 + AU_XUSD_W,
so a transitory shock's real-exchange-rate GAP tail is not accumulated into the NFA (SPH5L1's D0 kill). The A$ norm au_pcom_aud_norm becomes its mean (on history
AU_PCOM_AUD_EQ = AU_PCOM_AUD_BAR, the NFA anchor's object). Mining cash flow and its short-run leg keep AU_PCOM_AUD_L (the GAP conversion). Requires apply_SP_H5.py.
Usage: apply_SP_H5R.py [--root <auspac>] [--dry]."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; E = {}
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_H5R: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
FM, FD, FS, IM, IN = 'blocks/financial.m', 'blocks/financial.mod', 'blocks/fiscal.m', 'simulation/identities/model.inc', 'simulation/identities/endogenous.inc'
assert 'ROW SP.H5' in (root / FD).read_text(encoding='utf-8'), 'apply_SP_H5R: SP.H5 is not applied'
assert 'ROW SP.H5R' not in (root / FD).read_text(encoding='utf-8'), 'apply_SP_H5R: sentinel present'

rep(IN, "\tAU_PCOM_AUD_BAR;", "\tAU_PCOM_AUD_BAR\n\tAU_PCOM_AUD_EQ;")
rep(IM, "[name='AU_COE', type='longrun']\n",
        "[name='AU_PCOM_AUD_EQ']\n"
        "AU_PCOM_AUD_EQ = AU_PCOM_L + AU_S_BAR/100 + AU_XUSD_W;   // ROW SP.H5R (R288, register §1.-924): the A$ price at the EQUILIBRIUM real rate, read by the ACCUMULATING income objects\n\n"
        "[name='AU_COE', type='longrun']\n")
rep(FD, "AU_PCOM_AUD_L\nAU_PCOM_AUD_BAR\nAU_WDR_DD   //", "AU_PCOM_AUD_BAR\nAU_PCOM_AUD_EQ\nAU_WDR_DD   //")   # AU_PCOM_AUD_L is no longer read here (a declared-but-unread exogenous is a Dynare error)
rep(FD, "  AU_INC_OUT_GAP = au_phi_fo*au_wqn_m*(100*(AU_PCOM_AUD_L - au_pcom_aud_norm) + 100*AU_QM_GAP)   // ROW SP.H5: A$\n",
        "  AU_INC_OUT_GAP = au_phi_fo*au_wqn_m*(100*(AU_PCOM_AUD_EQ - au_pcom_aud_norm) + 100*AU_QM_GAP)   // ROW SP.H5R: A$ at the EQUILIBRIUM real rate (the NFA integrates it)\n")
rep(FD, "  AU_GNI_GAP = 100*AU_Y_GAP + au_w_x_res*au_w_x*100*(AU_PCOM_AUD_L - au_pcom_aud_norm) - AU_INC_OUT_GAP;   // ROW SP.H5: A$\n",
        "  AU_GNI_GAP = 100*AU_Y_GAP + au_w_x_res*au_w_x*100*(AU_PCOM_AUD_EQ - au_pcom_aud_norm) - AU_INC_OUT_GAP;   // ROW SP.H5R: A$ at the equilibrium real rate\n")
rep(FM, "h5_al = dbase.AU_PCOM_AUD_L.data; h5_norm = mean(h5_al(isfinite(h5_al)));\n",
        "% ⭐ ROW SP.H5R (R288, register §1.-924): the accumulating income objects read the A$ price at the EQUILIBRIUM real rate; the norm is its mean.\n"
        "dbase.AU_PCOM_AUD_EQ = dseries(dbase.AU_PCOM_L.data + dbase.AU_S_BAR.data/100 + dbase.AU_XUSD_W.data, dbase.dates(1), 'AU_PCOM_AUD_EQ');\n"
        "h5_al = dbase.AU_PCOM_AUD_EQ.data; h5_norm = mean(h5_al(isfinite(h5_al)));\n")
rep(FM, "pf_gni = 100*dbase.AU_Y_GAP.data + pval('au_w_x_res')*pval('au_w_x')*100*(dbase.AU_PCOM_AUD_L.data - pval('au_pcom_aud_norm')) - r37_z;   % ROW SP.H5: A$\n",
        "pf_gni = 100*dbase.AU_Y_GAP.data + pval('au_w_x_res')*pval('au_w_x')*100*(dbase.AU_PCOM_AUD_EQ.data - pval('au_pcom_aud_norm')) - r37_z;   % ROW SP.H5R: A$ at the equilibrium real rate\n")
rep(FS, "e7_pcl  = dbase.AU_PCOM_AUD_L.data;   % ROW SP.H5 (register §1.-920): resource revenue is an A$ income object\n",
        "e7_pcl  = dbase.AU_PCOM_AUD_EQ.data;   % ROW SP.H5R (register §1.-924): resource revenue at the A$ equilibrium-rate price (as the NFA's income)\n")
if DRY: print('apply_SP_H5R: DRY -- all anchors found once; %s' % ', '.join(sorted(E))); sys.exit(0)
for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_H5R: edited', root / rel)
