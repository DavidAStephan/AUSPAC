# wp2_dev_patch_v4.py -- WP2 V4 (R424, register §1.-1154): Tier D only, on the GENERATED joint. The full EMMA / FR-BDF structure:
#  (1) the price target a PURE markup over trend ULC: AU_PQ_O = res + c0 + log AU_W(-1) - AU_PROD_LAB(-1), c0 = 7.764180 (the mean of
#      log P - log W(-1) + prod(-1) over 1995Q1..2026Q2 ex-2020-21; Tier D takes res_AU_PQ_O's history as zero, so c0 must carry the level);
#  (2) labour demand's real-wage leg on the SAME markup gap: AU_RW_L = AU_PQ_O - log(AU_PQ_NM) (desired minus actual price: the same sign as the
#      real-wage gap it replaces; its long-run zero is the price host's growth-neutral EC, no typed constant);
#  (3) AU_RW_REB retired (its launch rebase would shift that zero; auspac_baseline skips it when absent).
# The wage correction (au_ecm_pac_w, au_w_rw_gap) and the host coefficients are set by DEV_SET / DEV_SWEEP. The PAC expectation is not re-minted.
import sys
p = sys.argv[1]; t = open(p).read()
E = [('AU_PQ_O =  res_AU_PQ_O+log(AU_PQ_NM)-AU_PQ_NM_CYC/100;', 'AU_PQ_O =  res_AU_PQ_O+7.764180+log(AU_W(-1))-AU_PROD_LAB(-1);'),
     ('AU_RW_L =  log(AU_W)-log(AU_PQ_NM)-AU_PROD_LAB-au_wage_tar_const-AU_RW_REB;', 'AU_RW_L =  AU_PQ_O-log(AU_PQ_NM);'),
     ('\n\tAU_RW_REB\n', '\n')]
for old, new in E:
    assert t.count(old) == 1, 'V4 patch: anchor found %d times: %r' % (t.count(old), old[:60]); t = t.replace(old, new)
open(p, 'w').write(t); print('V4 patch: pure markup target; AU_RW_L = the markup gap; AU_RW_REB retired')
