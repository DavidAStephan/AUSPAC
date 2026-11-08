# wp2_dev_patch_target.py -- WP2 (R423, register §1.-1153): Tier D only. The market VA price target in the GENERATED joint becomes the markup over
# trend ULC through AUSPAC's CES (the labour FOC; SCOPE.md §3), the launch level carried by res_AU_PQ_O (calibrated on history by the baseline).
# c0 = +7.7347, WP1's mean markup (evidence/wp1_t0.txt (a), sign flipped: target = price + markup gap): Tier D takes res_AU_PQ_O's history from the
# dbase (zero), so without it the EC sees a 7.7 log-point gap and the baseline diverges (the first run, DEV_WP2A2, measured that).
# The PAC expectation is NOT re-minted here (Tier D's stated limit): pe_pq_o keeps its old loadings on the new target's growth.
import sys
p = sys.argv[1]; t = open(p).read()
old = 'AU_PQ_O =  res_AU_PQ_O+log(AU_PQ_NM)-AU_PQ_NM_CYC/100;'
new = ('AU_PQ_O =  res_AU_PQ_O+7.7347+log(AU_W(-1))-AU_PROD_LAB(-1)-1/(au_ces_sigma-1)*log(1-au_ces_alpha+au_ces_alpha*'
       'exp((au_ces_sigma-1)/au_ces_sigma*(log(AU_KB_NM(-1))-AU_ELS_L(-1)-au_ces_kl0_nm)));')
assert t.count(old) == 1, 'WP2 patch: anchor found %d times' % t.count(old)
open(p, 'w').write(t.replace(old, new)); print('WP2 patch: AU_PQ_O = the markup over trend ULC (CES FOC)')
