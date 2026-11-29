#!/usr/bin/env python3
"""xt_mce_patch.py (2026-11-28, the TRYM / AUS-M terminal: xf_mce_patch.py with the equilibrium stepped to a SOLVED steady-state value at Q1
(X_AU_QSS) and the gap pinned to its reference value in the LAST quarter by an exogenous switch (X_AU_QTSW, X_AU_QTERM)). Below, xf's own header.
XT2 (after XT1: the nominal-rate-held reference carried a real gap of -30 %, drifting with the inflation differential, and its terminal value jumped
between horizons): gate OFF is now the REAL gap decaying at au_fr_rho plus the premium, the nominal rate following by its identity.
xf_mce_patch.py <workspace consumption_joint_mce.mod> -- programme XN, OPTION 1 candidate (2026-11-28; the principal: "try option 2 then
implement option 1"): ECB-(RE)BASE's forward NOMINAL parity (eq. 10; EMMA eq. 18) in the forward regimes, with NO equilibrium terms. Stage S8's
nu_mce_patch.py and row UF's first build (S11, chain UF2), re-anchored on today's generated forward model (after rows UF and XN). DEV WORKSPACE
ONLY (asserted); run by a hook in the workspace pf_exhibit_setup right after build_joint_mce.
  UIP     au_em_on*(AU_DE_L(+1) - AU_SPR + AU_S_PREM) + (1-au_em_on)*AU_DE_L = 0     (gate off on the reference pass: the nominal rate held)
  CHANGE  AU_DE_L = AU_E_L - AU_E_L(-1); the real gap AU_S_GAP is then set by AU_E_L's own identity
  PREMIUM AU_S_PREM as row UF built it (AR at au_sp_rho on res_AU_S_GAP)
  EQUIL.  AU_S_BAR = AU_S_BAR(-1): no commodity, FEER, leg or integral term; the level is found by the jump
  MINING  the target's exchange-rate slot reads the actual rate: every netted offset is cut
  KEEPS   X_AU_RUREF used (on the dead integral, at au_em_b = 0); AU_PV_FRB and its reference stay as equations nothing reads."""
import re, sys
p = sys.argv[1]; assert '/AUSPAC_devws/' in p and p.endswith(('consumption_joint_mce.mod', 'consumption_joint_hyb.mod')), 'dev workspace forward model only'
t = open(p, encoding='utf-8').read()
def line(rx, repl, what):
    global t
    hits = list(re.finditer(rx, t, flags=re.M)); assert len(hits) == 1, '%s: %d anchor(s)' % (what, len(hits))
    m = hits[0]; t = t[:m.start()] + repl(m) + t[m.end():]; print('XF patch: %s' % what)
def cut(s, what):
    global t
    assert t.count(s) == 1, '%s: %d occurrence(s)' % (what, t.count(s)); t = t.replace(s, ''); print('XF patch: %s' % what)
assert 'AU_DE_L' not in t
line(r'^[ \t]*AU_S_GAP =  \(1-au_frb_on\)\*\(au_s_rho\*AU_S_GAP\(-1\).*\+AU_S_PREM;[ \t]*$',
     lambda m: "\tau_em_on*((1-X_AU_QTSW)*(AU_DE_L(+1)-AU_SPR+AU_S_PREM)+X_AU_QTSW*(AU_S_GAP-X_AU_QTERM))+(1-au_em_on)*(AU_S_GAP-au_fr_rho*AU_S_GAP(-1)-AU_S_PREM) =  0;\n\t[blockname='',name='AU_DE_L']\n\tAU_DE_L =  AU_E_L-AU_E_L(-1);",
     'the gap law -> the forward nominal parity on the change, and the change')
line(r'^\tAU_SEI_L[ \t]*$', lambda m: m.group(0) + '\n\tAU_DE_L', 'AU_DE_L declared beside AU_SEI_L')
line(r'^[ \t]*AU_S_BAR =  100\*\(-au_theta_rer_com\).*;[ \t]*$', lambda m: '\tAU_S_BAR =  AU_S_BAR(-1)+X_AU_QSS;', 'the equilibrium -> its launch value plus the solved steady-state step')
line(r'^varexo[ \t]*$', lambda m: m.group(0) + '\n\tX_AU_QTSW\n\tX_AU_QTERM\n\tX_AU_QSS', 'the terminal switch, the terminal gap and the steady-state step declared')
line(r'^([ \t]*AU_SEI_L =  au_em_lk\*AU_SEI_L\(-1\)-au_em_a\*AU_SPR-au_em_b\*\(AU_SPR-AU_SPR\(-1\)\));[ \t]*$',
     lambda m: m.group(1) + '+au_em_b*X_AU_RUREF;', 'X_AU_RUREF kept used on the dead integral (au_em_b = 0)')
cut('+au_theta_feer*AU_FEER_L(-1)+au_ga_on*au_ga_theta*AU_ABS_L(-1)-au_em_on*AU_SEI_L(-1)/100+au_pd_on*au_pd_theta*AU_PDS(-1)-au_wd_on*au_wd_theta*AU_FEERW_L(-1)',
    'the mining target: every netted offset removed (it reads the actual rate)')
assert t.count('X_AU_RUREF') == 2 and t.count('AU_DE_L(+1)') == 1 and 'AU_E_L(+1)' not in t
open(p, 'w', encoding='utf-8').write(t); assert t.count('X_AU_QTSW') == 3 and t.count('X_AU_QTERM') == 2 and t.count('X_AU_QSS') == 2
print('XF patch: DONE')
