# apply_NF.py --root <repo> -- ROW NF (register §1.-1163; Tier D variant paid_all, §1.-1162): the foreign owners of mining are PAID OUT OF the
# commodity export receipts. AU_TB_GAP gains the receipts the A$ equilibrium commodity price brings, at the foreign owners' weight
# phi_fo*w_qn_m (residents spend their own share), so a permanent move in the A$ equilibrium commodity price -- the US$ trend or the real
# rate -- leaves the current account and NFA unchanged; AU_NFA_BAR's commodity leg, which that receipts leg now cancels exactly, is removed.
# The cyclical receipts (AU_TB_GAP's US$-cycle term) and AU_INC_OUT_GAP / AU_GNI_GAP (R279) are untouched. Anchors asserted once.
import sys, os
root = sys.argv[sys.argv.index('--root') + 1]
def edit(rel, pairs):
    p = os.path.join(root, rel); t = open(p).read()
    for o, n in pairs:
        assert t.count(o) == 1, f'apply_NF: {rel}: anchor found {t.count(o)} times: {o[:70]!r}'; t = t.replace(o, n)
    open(p, 'w').write(t); print(f'apply_NF: {rel}: {len(pairs)} edit(s)')
edit('auspac/blocks/financial.mod', [
 ("  AU_NFA_BAR = (1 - au_theta_nfa + au_chi_nfa_i*((au_i_ss + au_tp_ss)/100))*AU_NFA_BAR(-1)\n"
  "             - au_phi_fo*au_wqn_m*100*(AU_PCOM_AUD_BAR - au_pcom_aud_norm)   // ROW SP.H5: the A$ equilibrium commodity price\n",
  "  // ROW NF (register §1.-1163): the commodity leg -phi_fo*w_qn_m*100*(AU_PCOM_AUD_BAR - norm) is REMOVED -- AU_TB_GAP now carries the\n"
  "  // receipts that pay the foreign owners, which cancel it exactly, so the equilibrium NFA no longer drifts with the A$ commodity price.\n"
  "  AU_NFA_BAR = (1 - au_theta_nfa + au_chi_nfa_i*((au_i_ss + au_tp_ss)/100))*AU_NFA_BAR(-1)\n"),
 ("            + 100*au_w_x_res*AU_SHE_X*exp(AU_X_GAP)*(1 - exp(AU_PCOM_BAR - AU_PCOM_L))\n            + res_AU_TB_GAP;",
  "            + 100*au_w_x_res*AU_SHE_X*exp(AU_X_GAP)*(1 - exp(AU_PCOM_BAR - AU_PCOM_L))\n"
  "            + au_phi_fo*au_wqn_m*100*(AU_PCOM_AUD_BAR - au_pcom_aud_norm)   // ROW NF (§1.-1163): the receipts that pay the foreign owners of mining\n"
  "            // (AU_INC_OUT_GAP's equilibrium outflow, same weight and A$ price): residents spend their own share, so a permanent A$ commodity\n"
  "            // price move -- US$ trend or real rate -- leaves the current account and NFA unchanged; the US$ cycle stays in the term above\n"
  "            + res_AU_TB_GAP;"),
])
edit('auspac/blocks/financial.m', [
 ("l4_pcb = dbase.AU_PCOM_AUD_BAR.data; l4_rb = zeros(dbase.nobs, 1);", "l4_rb = zeros(dbase.nobs, 1);"),
 ("    if t > 1 && l4_fin(t-1), l4_rb(t) = l4_bar(t) - (l4_rho*l4_bar(t-1) - pval('au_phi_fo')*pval('au_wqn_m')*100*(l4_pcb(t) - pval('au_pcom_aud_norm'))); end",
  "    if t > 1 && l4_fin(t-1), l4_rb(t) = l4_bar(t) - l4_rho*l4_bar(t-1); end   % ROW NF (§1.-1163): the anchor's commodity leg is gone (AU_TB_GAP pays the owners)"),
])
