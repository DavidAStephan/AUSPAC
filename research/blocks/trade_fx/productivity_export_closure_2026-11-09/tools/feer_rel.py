# feer_rel.py -- Tier D only (§1.-1160 follow-up): the equilibrium real exchange rate reads world demand RELATIVE TO domestic effective labour
# (Australian potential's labour leg), the symmetric form of ROW N4.2's FEER. The term is (AU_ELS_L - AU_QM_TREND) less its launch value
# 9.0527800352, which is flat on the no-shock path from h = -1 (evidence/prod_arm_decomposition.txt), so the baseline is unchanged.
import sys
p = sys.argv[1]; t = open(p).read()
old = 'AU_FEER_L =  au_rho_wdrcap*AU_FEER_L(-1)+(1-au_rho_wdrcap)*(AU_WDR_DD-AU_WDR_DD_BAR);'
new = 'AU_FEER_L =  au_rho_wdrcap*AU_FEER_L(-1)+(1-au_rho_wdrcap)*(AU_WDR_DD-AU_WDR_DD_BAR-(AU_ELS_L-AU_QM_TREND-9.0527800352));'
assert t.count(old) == 1, 'feer_rel: anchor found %d times' % t.count(old)
open(p, 'w').write(t.replace(old, new)); print('feer_rel: FEER reads world demand relative to domestic effective labour')
