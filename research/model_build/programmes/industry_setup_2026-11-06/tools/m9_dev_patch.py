# m9_dev_patch.py -- Tier D for row M9 (ruling R416 option (a), register §1.-1142; review M9): the mining VA price law reads the REAL A$ commodity
# price (R368's object, AU_PCOM_AUD_L = AU_PCOM_L + (AU_S_GAP+AU_S_BAR)/100 + AU_XUSD_W) plus domestic cyclical inflation, in place of the real US$
# price converted at the NOMINAL TWI. Written without AU_E_L: dE_L = d(S_GAP+S_BAR) + dPQ_NM_CYC - dPCM_F_L + res_AU_E_L (joint :2704), so the edit is
# the old driver + dPCM_F_L + 100*dXUSD_W (res_AU_E_L is zero off history). The lag term keeps its trend-free form (no dBAR, as now). Coefficients
# are the record's (Tier D does not re-estimate; the pilot re-scales a0/a1 on the new regressor). Units: AU_PCOM_* and AU_XUSD_W FRACTION -> *100;
# AU_S_*, AU_PQ_NM_CYC PERCENT. The homogeneity term is unchanged: dPQ_NM_CYC enters the new driver with the same weight as through dE_L.
import sys
p = sys.argv[1]; t = open(p).read()
old = ("au_pqm_alpha0*(AU_E_L+100*AU_DPCOM-AU_E_L(-1)+100*(AU_PCOM_BAR-AU_PCOM_BAR(-1)))"
       "+au_pqm_alpha1*(100*AU_DPCOM(-1)+AU_E_L(-1)-AU_E_L(-2))")
new = ("au_pqm_alpha0*(100*AU_DPCOM+100*(AU_PCOM_BAR-AU_PCOM_BAR(-1))+(AU_S_GAP+AU_S_BAR)-(AU_S_GAP(-1)+AU_S_BAR(-1))+100*(AU_XUSD_W-AU_XUSD_W(-1))+AU_PQ_NM_CYC-AU_PQ_NM_CYC(-1))"
       "+au_pqm_alpha1*(100*AU_DPCOM(-1)+(AU_S_GAP(-1)+AU_S_BAR(-1))-(AU_S_GAP(-2)+AU_S_BAR(-2))+100*(AU_XUSD_W(-1)-AU_XUSD_W(-2))+AU_PQ_NM_CYC(-1)-AU_PQ_NM_CYC(-2))")
assert t.count(old) == 1, 'M9 anchor found %d times' % t.count(old)
open(p, 'w').write(t.replace(old, new)); print('M9 patch: the mining VA price reads the real A$ commodity price + domestic cyclical inflation')
