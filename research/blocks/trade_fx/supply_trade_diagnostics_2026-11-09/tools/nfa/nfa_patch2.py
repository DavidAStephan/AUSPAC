# nfa_patch2.py <joint.mod> -- Tier D only (§1.-1162 follow-up, second design). nfa_patch.py (v1) changed the ANCHOR alone and was VOID: the
# actual stock AU_NFA_GDP accumulates AU_INC_OUT_GAP/AU_TB_GAP, which the anchor mirrors, so editing one side opened a permanent NFA gap that
# fed AU_S_GAP (au_s_nfa). Every variant here edits the FLOW and the ANCHOR identically. NFA_VARIANT:
#   usd2     : the foreign owners' outflow at a FIXED real rate in both AU_INC_OUT_GAP and AU_NFA_BAR (a FEER move leaves NFA alone)
#   rcpt_fx  : keep the outflow (R279); ADD the resident receipts of the real-rate move, w_x_res*w_x (GNI's own weight, AU_GNI_GAP), to
#              AU_TB_GAP and to the anchor -- the FX part only
#   rcpt_all : as rcpt_fx but on the whole A$ equilibrium commodity price (US$ trend + real rate), as GNI counts it; the US$ CYCLE stays in
#              AU_TB_GAP's existing term, so it is not counted twice
#   paid_fx  : the foreign owners are PAID OUT OF the receipts and residents spend their share: receipts weighted phi_fo*w_qn_m, so the
#              current account (and NFA) is unchanged by a real-rate move while AU_INC_OUT_GAP (and GNI, R279) keep the outflow
#   paid_all : as paid_fx on the whole A$ equilibrium commodity price
# References are the no-shock values from Q40 (S_BAR -3.8334, PCOM_AUD_BAR -0.15350): deviations are exact, the no-shock path moves before Q40.
import sys, os
v = os.environ.get('NFA_VARIANT', ''); assert v in ('usd2', 'rcpt_fx', 'rcpt_all', 'paid_fx', 'paid_all'), 'NFA_VARIANT=usd2|rcpt_fx|rcpt_all|paid_fx|paid_all'
p = sys.argv[1]; t = open(p).read()
def rep(old, new):
    global t; assert t.count(old) == 1, 'nfa_patch2: anchor found %d times: %s' % (t.count(old), old[:60]); t = t.replace(old, new)
SR, PR = '(AU_S_BAR+3.8334241036855263)/100', '(AU_PCOM_AUD_BAR+0.1534987095504946)'
INC = 'AU_INC_OUT_GAP =  au_phi_fo*au_wqn_m*(100*(AU_PCOM_AUD_EQ-au_pcom_aud_norm)'
ANC = '-100*au_phi_fo*au_wqn_m*(AU_PCOM_AUD_BAR-au_pcom_aud_norm)+res_AU_NFA_BAR;'
TB = '*100*au_w_x_res*(1-exp(AU_PCOM_BAR-AU_PCOM_L))+res_AU_TB_GAP;'
if v == 'usd2':
    rep(INC, f'AU_INC_OUT_GAP =  au_phi_fo*au_wqn_m*(100*(AU_PCOM_AUD_EQ-{SR}-au_pcom_aud_norm)')
    rep(ANC, f'-100*au_phi_fo*au_wqn_m*(AU_PCOM_AUD_BAR-{SR}-au_pcom_aud_norm)+res_AU_NFA_BAR;')
else:
    W = 'au_w_x_res*au_w_x' if v.startswith('rcpt') else 'au_phi_fo*au_wqn_m'
    R = f'100*{W}*{SR}' if v.endswith('_fx') else f'100*{W}*{PR}'
    rep(TB, f'*100*au_w_x_res*(1-exp(AU_PCOM_BAR-AU_PCOM_L))+{R}+res_AU_TB_GAP;')
    rep(ANC, f'-100*au_phi_fo*au_wqn_m*(AU_PCOM_AUD_BAR-au_pcom_aud_norm)+{R}+res_AU_NFA_BAR;')
open(p, 'w').write(t); print(f'nfa_patch2[{v}] applied to the flow and the anchor')
