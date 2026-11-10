# feer_slot_patch.py <joint.mod> -- Tier D only (§1.-1162 side finding, R0 mining blind to a FEER move). The mining PAC expectation's own-target
# slot (mining.m BGP1 patch, R369) is fed the A$ commodity price at the TOTAL real rate, AU_S_GAP + AU_S_BAR. The companion (mining.m:150) carries
# AU_S_BAR's COMMODITY part only (-theta_rer_com*(AU_PCOM_BAR - norm)); AU_S_BAR's other part, -100*au_theta_feer*AU_FEER_L (R429), is a driver the
# companion does not carry, so h = -ecm on it cancels the EC and its long-run effect on mining investment is zero in R0 (BGP1's named failure).
# MINE_VARIANT:
#   feer_out : the slot reads AU_S_BAR net of its FEER part (= the companion's own A$ conversion), so FEER_L reaches mining through the EC in
#              full, as AU_ELS_L and AU_XUSD_W already do. FEER_L is exactly 0 on the data-launched no-shock path, so the baseline is untouched.
import sys, os
v = os.environ.get('MINE_VARIANT', 'feer_out'); assert v in ('feer_out',), 'MINE_VARIANT=feer_out'
p = sys.argv[1]; t = open(p).read()
def rep(old, new):
    global t; assert t.count(old) == 1, 'feer_slot_patch: anchor found %d times: %s' % (t.count(old), old[:70]); t = t.replace(old, new)
rep('h_pac_mining_var_AU_IB_M_O_lag_1*(au_ibm_cf_load*(1-au_s_rent_m)*(AU_PCOM_L(-1)+(AU_S_GAP(-1)+AU_S_BAR(-1))/100))',
    'h_pac_mining_var_AU_IB_M_O_lag_1*(au_ibm_cf_load*(1-au_s_rent_m)*(AU_PCOM_L(-1)+(AU_S_GAP(-1)+AU_S_BAR(-1))/100+au_theta_feer*AU_FEER_L(-1)))')
open(p, 'w').write(t); print(f'feer_slot_patch[{v}] applied to the mining PAC expectation own-target slot')
