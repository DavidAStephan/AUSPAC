# m9_all_dev_patch.py -- MEASUREMENT ONLY (not a ruled row; R416 item (2) covers the mining law alone): m9_dev_patch.py's mining edit PLUS the three
# other laws that convert a REAL US$ price at the NOMINAL rate AU_E_L (found by the M9(a) Tier 0, PREREG_ISB Addendum J result):
#   AU_P_OIL_AUD_L  = AU_E_L + AU_P_OIL_USD_L     (oil_usd_real, mining.m; read by the export price target AU_P_X_STAR_L and AU_PI_X)
#   AU_P_FUEL_AUD_L = AU_E_L + AU_P_FUEL_USD_L    (fuel_usd_real; read by the energy import price target AU_P_M_E_STAR_L and AU_PI_M_E)
#   AU_PI_AU_TRAD   ... (AU_E_L + 100*AU_DPCOM - AU_E_L(-1))*au_delta_trad_pcom   (the CPI tradables' commodity leg)
# Each AU_E_L is replaced by the nominalised REAL A$ rate X = AU_S_GAP + AU_S_BAR + 100*AU_XUSD_W + AU_PQ_NM_CYC (PERCENT; AU_XUSD_W FRACTION -> *100).
# Off history dX = dE_L + dPCM_F_L + 100*dXUSD_W; the LEVEL differs from AU_E_L by a constant base (the two oil/fuel levels feed ECM targets, so the
# no-shock path moves and is NOT a measurement here; the shocked-minus-base deviations are). AU_PCM_AUD_L = AU_E_L + AU_PCM_F_L is a nominal foreign
# price at the nominal rate and is left alone.
import sys, runpy, os
runpy.run_path(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'm9_dev_patch.py'), run_name='__main__')   # sys.argv[1] is the joint
p = sys.argv[1]; t = open(p).read()
X = '(AU_S_GAP+AU_S_BAR+100*AU_XUSD_W+AU_PQ_NM_CYC)'
XL = '(AU_S_GAP(-1)+AU_S_BAR(-1)+100*AU_XUSD_W(-1)+AU_PQ_NM_CYC(-1))'
E = [('AU_P_OIL_AUD_L =  AU_E_L+AU_P_OIL_USD_L;', 'AU_P_OIL_AUD_L =  ' + X + '+AU_P_OIL_USD_L;'),
     ('AU_P_FUEL_AUD_L =  AU_E_L+AU_P_FUEL_USD_L;', 'AU_P_FUEL_AUD_L =  ' + X + '+AU_P_FUEL_USD_L;'),
     ('(AU_E_L+100*AU_DPCOM-AU_E_L(-1))*au_delta_trad_pcom', '(' + X + '+100*AU_DPCOM-' + XL + ')*au_delta_trad_pcom')]
for old, new in E:
    assert t.count(old) == 1, 'm9_all anchor found %d times: %s' % (t.count(old), old[:60]); t = t.replace(old, new)
open(p, 'w').write(t); print('M9-ALL patch: oil, fuel and the CPI tradables commodity leg also read the real A$ rate (measurement only)')
