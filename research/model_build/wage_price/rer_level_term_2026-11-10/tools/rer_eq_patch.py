# rer_eq_patch.py <joint.mod> -- Tier D only (row RE, 2026-11-10). The market VA price law's real-exchange-rate leg au_pq_rer*AU_RER_PQ_GAP(-1)
# (theta_rer, PORTED; prices.mod: "the gap's SS is 0 and the leg is a pure error correction") reads the PPP real rate, which since RX1 (R409) is
# S_GAP + S_BAR + a launch constant. With S_BAR moving permanently (R429 FEER, theta_rer_com) the leg is a permanent constant in a GROWTH equation,
# held off only by a permanent markup gap (RW_L) -- the seed of the R0/HY wage-price-hours gap (§1.-1164). Variant:
#   eq : the leg reads the real rate NET OF THE EQUILIBRIUM RATE's move from launch, AU_RER_PQ_GAP - (AU_S_BAR - S_BAR_launch)/100. In deviations
#        that is S_GAP/100 (the pure error correction the reference intended); on the no-shock path S_BAR is constant at its launch value
#        (-3.8334241036855263, range 0 over h=-1..199 on MFL1), so the baseline is unchanged. Tier D only: the landing form is decided after.
import sys
p = sys.argv[1]; t = open(p).read()
o = 'au_pq_rer*AU_RER_PQ_GAP(-1)'; n = 'au_pq_rer*(AU_RER_PQ_GAP(-1)-(AU_S_BAR(-1)+3.8334241036855263)/100)'
assert t.count(o) == 1, 'rer_eq_patch: anchor found %d times' % t.count(o)
open(p, 'w').write(t.replace(o, n)); print('rer_eq_patch[eq] applied to the market VA price law')
