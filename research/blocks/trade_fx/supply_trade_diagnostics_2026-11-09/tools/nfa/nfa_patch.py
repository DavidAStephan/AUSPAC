# nfa_patch.py <joint.mod> -- Tier D only (§1.-1162 follow-up): the NFA anchor's response to the REAL exchange rate. NFA_VARIANT selects:
#   usd : the anchor's commodity leg reads the US$ equilibrium price at a FIXED real rate (S_BAR's no-shock value from Q40, -3.8334), so a
#         permanent FEER move leaves the anchor alone; commodity-price moves act exactly as on the record.
#   net : as usd, PLUS the real-rate part at the RESIDENT share: +(1-phi_fo)*w_qn_m (receipts 100 % less the foreign owners' phi_fo).
# Deviations are what Tier D reads; the no-shock NFA path moves slightly before Q40 (S_BAR's baseline drift), disclosed, not a landing form.
import sys, os
v = os.environ.get('NFA_VARIANT', ''); assert v in ('usd', 'net'), 'set NFA_VARIANT=usd|net'
p = sys.argv[1]; t = open(p).read()
old = '-100*au_phi_fo*au_wqn_m*(AU_PCOM_AUD_BAR-au_pcom_aud_norm)+res_AU_NFA_BAR;'
assert t.count(old) == 1, 'nfa_patch: anchor found %d times' % t.count(old)
SREF = '3.8334241036855263'
new = f'-100*au_phi_fo*au_wqn_m*(AU_PCOM_AUD_BAR-(AU_S_BAR+{SREF})/100-au_pcom_aud_norm)'
if v == 'net': new += f'+100*(1-au_phi_fo)*au_wqn_m*(AU_S_BAR+{SREF})/100'
t = t.replace(old, new + '+res_AU_NFA_BAR;'); open(p, 'w').write(t); print(f'nfa_patch[{v}]: {new}')
