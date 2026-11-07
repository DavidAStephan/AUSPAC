# isb1_dev_patch_tls.py -- programme IS batch B1, Tier D for row IS7 (review M4) in the generated joint: the consumption leg of AU_TLS and AU_TLS_N split
# at the rent line with the clone bridge's measured rates (tlsp_cnr 0.096257, tlsp_crent 0.019415; evidence/isb1_clone/chain.log). Tier D keeps the
# record's AU_XR_TLS (no re-launch), so the no-shock tax LEVEL shifts; the IRFs are deviations and read the marginal rate. Run by run_dev.sh.
import sys
p = sys.argv[1]; t = open(p).read()
for old, new in (('AU_TLS =  AU_XR_TLS*(au_tlsp_c*AU_HH_COR + ', 'AU_TLS =  AU_XR_TLS*(0.096257*(AU_HH_COR-AU_C_RENT_K) + 0.019415*AU_C_RENT_K + '),
                 ('AU_TLS_N =  AU_XR_TLS*(au_tlsp_c*AU_EN_C + ', 'AU_TLS_N =  AU_XR_TLS*((0.096257 + (0.019415 - 0.096257)*AU_C_RENT_K/AU_HH_COR)*AU_EN_C + ')):
    assert t.count(old) == 1, 'anchor %r found %d times' % (old[:50], t.count(old)); t = t.replace(old, new)
open(p, 'w').write(t); print('IS7 patch: AU_TLS / AU_TLS_N consumption leg split at the rent line')
