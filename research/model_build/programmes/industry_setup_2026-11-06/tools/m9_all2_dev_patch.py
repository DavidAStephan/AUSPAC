# m9_all2_dev_patch.py -- MEASUREMENT ONLY (not a ruled row): as m9_all_dev_patch.py, but LAUNCH-PRESERVING. Each nominal-rate conversion of a REAL US$
# price reads AU_E_L + (AU_PCM_F_L - au_m9_pcmf0) + 100*(AU_XUSD_W - au_m9_xusd0): the nominalised real A$ rate in deviations (off history
# dE_L + dPCM_F_L + 100*dXUSD_W = d(S_GAP+S_BAR) + dPQ_NM_CYC + 100*dXUSD_W) with the LAUNCH LEVEL of AU_P_OIL_AUD_L / AU_P_FUEL_AUD_L unchanged, so the
# two ECM targets they feed do not jump (m9_all's level-base artefact). The two constants are set to their launch values by m9_t0(..., 'launch').
import sys, runpy, os
runpy.run_path(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'm9_dev_patch.py'), run_name='__main__')
p = sys.argv[1]; t = open(p).read()
N = '(AU_E_L+AU_PCM_F_L-au_m9_pcmf0+100*(AU_XUSD_W-au_m9_xusd0))'
NL = '(AU_E_L(-1)+AU_PCM_F_L(-1)-au_m9_pcmf0+100*(AU_XUSD_W(-1)-au_m9_xusd0))'
E = [('AU_P_OIL_AUD_L =  AU_E_L+AU_P_OIL_USD_L;', 'AU_P_OIL_AUD_L =  ' + N + '+AU_P_OIL_USD_L;'),
     ('AU_P_FUEL_AUD_L =  AU_E_L+AU_P_FUEL_USD_L;', 'AU_P_FUEL_AUD_L =  ' + N + '+AU_P_FUEL_USD_L;'),
     ('(AU_E_L+100*AU_DPCOM-AU_E_L(-1))*au_delta_trad_pcom', '(' + N + '+100*AU_DPCOM-' + NL + ')*au_delta_trad_pcom'),
     ('\nmodel;\n', '\nparameters au_m9_pcmf0 au_m9_xusd0;\nau_m9_pcmf0 = 0;\nau_m9_xusd0 = 0;\n\nmodel;\n')]
for old, new in E:
    assert t.count(old) == 1, 'm9_all2 anchor found %d times: %r' % (t.count(old), old[:60]); t = t.replace(old, new)
open(p, 'w').write(t); print('M9-ALL2 patch: oil, fuel and the CPI tradables leg read the real A$ rate, launch level preserved (measurement only)')
