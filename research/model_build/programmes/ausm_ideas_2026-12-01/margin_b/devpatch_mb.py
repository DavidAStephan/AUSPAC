"""ROW MB Tier D patch: the short-run margin legs in the market VA price host (joint), at the MB1 ex-covid estimates.
usage: python3 devpatch_mb.py <workspace joint path>.  Anchors asserted once each."""
import sys, os
p = sys.argv[1]; t = open(p).read()
M = float(os.environ.get('MB_M', '-0.02582')); C = float(os.environ.get('MB_C', '0.01540'))
a1 = '\tau_pq_rer\n'
assert t.count(a1) == 1, 'parameter anchor'
t = t.replace(a1, a1 + '\tau_pq_mgn_m\n\tau_pq_mgn_c\n')
a2 = 'au_pq_rer = 0.001299961195188203;\n'
assert t.count(a2) == 1, 'value anchor'
t = t.replace(a2, a2 + f'au_pq_mgn_m = {M!r};\nau_pq_mgn_c = {C!r};\n')
a3 = '+au_pq_rer*AU_RER_PQ_EQ(-1)+'
assert t.count(a3) == 1, 'host anchor'
leg = ('+au_pq_mgn_m*(AU_RER_PQ_GAP(-1)-AU_RER_PQ_GAP(-2))'
       '+au_pq_mgn_c*(AU_PCOM_L(-1)-AU_PCOM_L(-2)+(AU_S_GAP(-1)+AU_S_BAR(-1)-AU_S_GAP(-2)-AU_S_BAR(-2))/100-(AU_PQ_NM_CYC(-1)-AU_PQ_NM_CYC(-2))/100)')
t = t.replace(a3, a3[:-1] + leg + '+')
open(p, 'w').write(t)
print(f'devpatch_mb: au_pq_mgn_m {M}, au_pq_mgn_c {C}; host leg added')
