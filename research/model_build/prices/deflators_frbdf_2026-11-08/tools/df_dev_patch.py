# df_dev_patch.py -- programme DF (ruling R427, register §1.-1158): Tier D only, on the GENERATED joint. The structural edits of items 1b, 3a, 3b and 4
# with the Tier 0 estimates as literals (evidence/df_tier0.txt); the value-only edits (1a, 2, 3b, 3c) go through DEV_SET (df_dev_set.txt).
#  1b energy import price = the A$ fuel price, one for one (the 6457 SITC-3 index IS both histories)
#  3a consumption deflator: FR-BDF form (anchor share), EC on the IO sector-content target (non-market, dwellings, imports+taxes; market the rest)
#  3b business-investment deflator: the market VA inflation leg FR-BDF 2026 carries (estimated 0.253)
#  4  export deflator: EC on the IO content target (mining VA 0.406, imports+taxes 0.132; market the rest), short run on mining VA and import inflation
# Each new target's launch constant keeps the EC gap at the last history quarter equal to the record's (so the baseline's initial push is unchanged).
import sys, numpy as np, scipy.io as sio
p = sys.argv[1]; t = open(p).read()
m = sio.loadmat('/Users/davidstephan/Documents/AUSPAC/auspac/data/dbase_updated.mat')
N = [str(x[0][0]) for x in m['NAMES__']]; D = m['DATA__']
def last(n):
    x = D[:, N.index(n)]; return x[np.where(np.isfinite(x))[0][-1]]
def par(n):
    import re; h = re.findall(r'^\s*' + n + r'\s*=\s*([^;]+);', t, re.M); assert len(h) == 1, n; return float(h[0])
QNM, QG, STAR, QDW, TR, ML, CL, XL, QM, OIL, CYC = (last(v) for v in ('AU_P_QNM_L', 'AU_P_QG_L', 'AU_P_STAR_L', 'AU_P_QDW_LEVEL', 'AU_PTREND_L', 'AU_P_M_L',
                                                                  'AU_P_C_L', 'AU_P_X_L', 'AU_P_QM_L', 'AU_P_OIL_AUD_L', 'AU_PQ_NM_CYC'))
# consumption: the record's gap at launch, and the new constant that reproduces it
om, l0 = par('au_pc_omega'), par('au_pc_lvl0')
gap_old = QNM*(1 - om) + ML*om - CL - STAR*(1 - om) - l0
n_, d_, l_ = 0.079612, 0.176550, 0.229063
star_c = (1 - n_ - d_ - l_)*QNM + n_*(QG + STAR) + d_*(QDW + TR) + l_*(ML + STAR)
c0 = star_c - (CL + STAR) - gap_old
# exports: the record's star and gap, the new constant
wva = par('au_px_wva'); xstar_old = QNM + (1 - wva)*(OIL - CYC); gapx_old = xstar_old - STAR - XL
wqm, wm = 0.406014, 0.131705
xstar_new0 = QNM + wqm*(QM + TR - QNM) + wm*(ML + STAR - QNM); x0 = xstar_new0 - xstar_old   # subtract x0: the new star equals the old at launch
print('DF patch: launch gaps kept -- consumption %+.4f (const %+.4f), exports %+.4f (const %+.4f)' % (gap_old, c0, gapx_old, x0))
T_ = '(au_piss_au+AU_PITAR_DEV)'
E = [
 # 1b
 ('AU_PI_M_E =  au_pme_rho*AU_PI_M_E(-1)+100*diff(log(AU_PQ_NM))*au_pme_alpha+(au_piss_au+AU_PITAR_DEV)*(1-au_pme_rho-au_pme_alpha)+au_pme_sr*(AU_P_FUEL_AUD_L-AU_P_FUEL_AUD_L(-1))+au_pme_ecm*(AU_P_M_E_STAR_L(-1)-AU_P_STAR_L(-1)-AU_P_M_E_L(-1))+res_AU_PI_M_E;',
  'AU_PI_M_E =  AU_P_FUEL_AUD_L-AU_P_FUEL_AUD_L(-1)+au_piss_au+AU_PITAR_DEV+res_AU_PI_M_E;'),
 # 3b: the piQ leg
 ('AU_PI_IB =  au_rho_pib*AU_PI_IB(-1)+AU_PI_M*au_beta_pib_m+',
  'AU_PI_IB =  au_rho_pib*AU_PI_IB(-1)+AU_PI_M*au_beta_pib_m+100*diff(log(AU_PQ_NM))*au_alpha_pib+'),
 # 4: the export star and law
 ('AU_P_X_STAR_L =  AU_P_QNM_L+(1-au_px_wva)*(AU_P_OIL_AUD_L-AU_PQ_NM_CYC);',
  'AU_P_X_STAR_L =  AU_P_QNM_L+%.6f*(AU_P_QM_L+AU_PTREND_L-AU_P_QNM_L)+%.6f*(AU_P_M_L+AU_P_STAR_L-AU_P_QNM_L)-(%.10f);' % (wqm, wm, x0)),
 ('AU_PI_X =  au_rho_px*AU_PI_X(-1)+diff(log(AU_PQ_NM))*100*au_alpha_px+(au_piss_au+AU_PITAR_DEV)*(1-au_rho_px-au_alpha_px)+au_b_sr_px*(AU_P_OIL_AUD_L-AU_P_OIL_AUD_L(-1))+au_b_ecm_px*(AU_P_X_STAR_L(-1)-AU_P_STAR_L(-1)-AU_P_X_L(-1))+res_AU_PI_X;',
  'AU_PI_X =  0.012*AU_PI_X(-1)+diff(log(AU_PQ_NM))*100*0.216+0.456*(AU_PI_Q_M+%s)+0.289*AU_PI_M+%s*(1-0.012-0.216-0.456-0.289)+0.042*(AU_P_X_STAR_L(-1)-AU_P_STAR_L(-1)-AU_P_X_L(-1))+res_AU_PI_X;' % (T_, T_)),
]
# 3a: the whole consumption law
i = t.index('AU_PI_C =  au_pc_rho*AU_PI_C(-1)'); j = t.index(';', i)
E.append((t[i:j+1],
  'AU_PI_C =  0.153*AU_PI_C(-1)+0.297*100*diff(log(AU_PQ_NM))+0.021*AU_PI_M+%s*(1-0.153-0.297-0.021)+AU_TAU_GST_GAP*au_pc_gst'
  '+0.056*(%.6f*AU_P_QNM_L(-1)+%.6f*(AU_P_QG_L(-1)+AU_P_STAR_L(-1))+%.6f*(AU_P_QDW_LEVEL(-1)+AU_PTREND_L(-1))+%.6f*(AU_P_M_L(-1)+AU_P_STAR_L(-1))-AU_P_C_L(-1)-AU_P_STAR_L(-1)-(%.10f))'
  '+0.043*(AU_PI_AU_EN-AU_PIBAR)+0.089*(AU_PI_AU_FOOD-AU_PIBAR)+res_AU_PI_C;' % (T_, 1 - n_ - d_ - l_, n_, d_, l_, c0)))
for old, new in E:
    assert t.count(old) == 1, 'DF patch: anchor found %d times: %r' % (t.count(old), old[:70]); t = t.replace(old, new)
open(p, 'w').write(t); print('DF patch: 1b energy identity, 3a consumption FR-BDF/IO, 3b piQ leg, 4 export IO target -- applied')
