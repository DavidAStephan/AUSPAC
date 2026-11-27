#!/usr/bin/env python3
"""xn_nfx_patch.py (programme XN, 2026-11-27, register 1.-1212; DESIGN.md section B) <workspace joint.mod> -- AN FRB/US-STYLE NET-FOREIGN-ASSET
TERM AND A LEARNING NEUTRAL RATE, A TEST PATCH FOR THE DEV WORKSPACE ONLY (asserted). It edits the workspace joint AND the workspace copy of
parity/auspac_baseline.m (a zero history for the one new state). BOTH SWITCHES ARE OFF AS PATCHED: the 'as built' variant is the live model;
xn_solve.m's SL_SETS turns them on.
  (1) FRB/US (references/pyfrbus/models/model.xml): log(fpxr) - log(fpxrr) = ... + 0.5*(fnin/xgdpn), NFA over ANNUAL GDP, higher NFA appreciates.
      In AUSPAC's units (AU_S_BAR in %, + = depreciation; NFA in % of QUARTERLY GDP) the loading is 100*0.5/4/100 = 0.125 % per point.
      The term reads row EM's AU_NFD_L = AU_NFA_BAR(-1) - AU_NFA_GDP(-1) - X_AU_NFREF, the NFA SHORTFALL against the no-shock reference
      (zero on the no-shock path: GAP form), so a shortfall depreciates:
          AU_S_BAR = ... + au_nfx_on*au_nfx_k*AU_NFD_L
      and the mining PAC expectation, which nets every leg out of the AUD commodity price, nets it too (- au_nfx_on*au_nfx_k*AU_NFD_L(-1)/100).
  (2) FRB/US's rstar = rstar(-1) + 0.05*(rrff - rstar(-1)): a neutral rate that learns the realised real policy rate. In gaps:
          AU_RSN   = AU_RSN(-1) + au_rsl_g*((AU_I_GAP(-1) - AU_PI_GAP_TAR(-1)) - AU_RSN(-1))      (%/q)
          AU_I_GAP = ... + au_rsl_on*(1 - au_taylor_rho)*AU_RSN + res_AU_I_GAP
      GAP form (run XB1 learned the launch path's own standing real-rate gap, -0.78 %/q at Q1000 on the no-shock path): it learns the
      DEVIATION of the real-rate gap from the all-terms-off reference path, X_AU_RSREF, filled by the baseline from that pass.
  BOTH switches are gated OFF on the baseline's reference pass (gnm), as row EM's au_em_on and au_nfw_on are: in run XB1 they were not,
  so on that pass AU_NFD_L read the NFA LEVEL (its reference column still zero) and the no-shock path's NFA moved +9.5 at Q1000.
ENV (optional): NFX_K (au_nfx_k, default 0.125), RSL_G (au_rsl_g, default 0.05). Every new name is asserted absent."""
import os, re, sys
p = sys.argv[1]; assert '/AUSPAC_devws/' in p, 'this patch is for the dev workspace only'
k = float(os.environ.get('NFX_K', '0.125')); g = float(os.environ.get('RSL_G', '0.05'))
t = open(p, encoding='utf-8').read()
def sub(t, old, new, what):
    assert t.count(old) == 1, '%s: anchor occurs %d times' % (what, t.count(old)); return t.replace(old, new)
for name in ('au_nfx_on', 'au_nfx_k', 'au_rsl_on', 'au_rsl_g', 'AU_RSN', 'X_AU_RSREF'):
    assert not re.search(r'\b' + name + r'\b', t), 'the name %s already exists in the joint' % name
assert re.search(r'\n\s*AU_NFD_L =  AU_NFA_BAR\(-1\)-AU_NFA_GDP\(-1\)-X_AU_NFREF;', t), 'row EM\'s NFA shortfall is not in the joint as expected'
t = sub(t, '+au_wd_on*100*au_wd_theta*AU_FEERW_L;', '+au_wd_on*100*au_wd_theta*AU_FEERW_L+au_nfx_on*au_nfx_k*AU_NFD_L;', 'the equilibrium rate (after row UF)')
t = sub(t, '-au_wd_on*au_wd_theta*AU_FEERW_L(-1)))', '-au_wd_on*au_wd_theta*AU_FEERW_L(-1)-au_nfx_on*au_nfx_k*AU_NFD_L(-1)/100))', 'the mining PAC expectation\'s netted legs')
t = sub(t, '+au_taylor_u_r*AU_U_GAP(-1)+res_AU_I_GAP;', '+au_taylor_u_r*AU_U_GAP(-1)+au_rsl_on*(1-au_taylor_rho)*AU_RSN+res_AU_I_GAP;', 'the policy rule')
t = sub(t, '\nend;', "\n\t[blockname='',name='AU_RSN']\n"
        '\tAU_RSN =  AU_RSN(-1)+au_rsl_g*((AU_I_GAP(-1)-AU_PI_GAP_TAR(-1)-X_AU_RSREF)-AU_RSN(-1));\n\nend;', 'the new law, the last equation')
t = sub(t, '\n\tpe_yh\n;\n', '\n\tpe_yh\n\tAU_RSN\n;\n', 'the variable declarations, the last')
t = sub(t, '\n\tX_AU_NFREF\n', '\n\tX_AU_NFREF\n\tX_AU_RSREF\n', 'the exogenous declarations (beside row EM\'s reference)')
t = sub(t, '\n\tau_ga_sh\n', '\n\tau_ga_sh\n\tau_nfx_on\n\tau_nfx_k\n\tau_rsl_on\n\tau_rsl_g\n', 'the parameter declarations')
t = sub(t, '\nau_ga_sh = 0.2233;', '\nau_nfx_on = 0;\nau_nfx_k = %.10g;\nau_rsl_on = 0;\nau_rsl_g = %.10g;\nau_ga_sh = 0.2233;' % (k, g), 'the parameter values')
open(p, 'w', encoding='utf-8').write(t)
b = os.path.join(os.path.dirname(os.path.dirname(p)), 'parity', 'auspac_baseline.m'); s = open(b, encoding='utf-8').read()
anc = "if strcmp(getenv('AUSPAC_SCRATCH_ZERO_FILL'), '1')"
if 'LEARNING NEUTRAL RATE (programme XN)' not in s:
    s = sub(s, anc, "if any(strcmp(M_.endo_names, 'AU_RSN')) && ~any(strcmp(dbase.name, 'AU_RSN'))   % LEARNING NEUTRAL RATE (programme XN): the new state starts at zero\n"
            "    dbase.AU_RSN = dseries(zeros(dbase.nobs, 1), dbase.dates(1), 'AU_RSN');\nend\n" + anc, 'the baseline zero history')
    s = sub(s, "if ~isempty(jse), gnm{end+1} = 'au_em_on'; gnm{end+1} = 'au_nfw_on'; end",
            "if ~isempty(jse), gnm{end+1} = 'au_em_on'; gnm{end+1} = 'au_nfw_on'; end; if any(strcmp(M_.param_names, 'au_nfx_on')), gnm{end+1} = 'au_nfx_on'; gnm{end+1} = 'au_rsl_on'; end", 'the reference-pass gates (NO trailing comment: the line continues with row EU\'s jru)')
    nfl = "nfq = sref.AU_NFA_BAR.data - sref.AU_NFA_GDP.data; X0(:, jnr) = nfq(ilast + (0:T-1));"
    s = sub(s, nfl, nfl + "\n            jrs = find(strcmp(exon, 'X_AU_RSREF'), 1); if ~isempty(jrs), rsq = sref.AU_I_GAP.data - sref.AU_PI_GAP_TAR.data; X0(:, jrs) = rsq(ilast + (0:T-1)); end   % PROGRAMME XN: the real-rate gap of quarter t-1 on the reference pass", 'the reference fill')
    open(b, 'w', encoding='utf-8').write(s)
print('programme XN patch: au_nfx_k %.6g, au_rsl_g %.6g (both switches off)' % (k, g))
