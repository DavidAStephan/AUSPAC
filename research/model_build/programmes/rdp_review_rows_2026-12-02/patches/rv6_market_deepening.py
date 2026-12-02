#!/usr/bin/env python3
"""rv6_market_deepening.py <workspace joint> -- TIER D patch: ROW RV6 exactly as apply_review_rows.m builds it. Run with AUSPAC_SCRATCH_ZERO_FILL=1
(AU_KDNM_L has no dbase history in the workspace; only AU_KDEEP's lag is read at launch, and the dbase holds it at zero)."""
import re, sys
p = sys.argv[1]; assert '/AUSPAC_devws/' in p, 'workspace joint only'
t = open(p).read()
lab = '(AU_ELS_L+au_gm_on*(AU_NSTAR_MKT_L(-1)-AU_NSTAR_L(-1)-X_AU_NMSREF))'
ces = 'au_ces_sigma/(au_ces_sigma-1)*log(1-au_ces_alpha+au_ces_alpha*exp((au_ces_sigma-1)/au_ces_sigma*(log(AU_KB_NM)-' + lab + '-au_ces_kl0_nm)))'
q = re.findall(r'\n\tAU_QN_NM_L =  ([^\n]*);', t); assert len(q) == 1
assert q[0].startswith(lab + '+au_ces_gamma_l+' + ces + '+au_kappa_xq*'), 'market potential form'
old = 'AU_KDEEP =  AU_YSTAR_L-AU_ELS_L-X_AU_KDREF;'; assert t.count(old) == 1
t = t.replace(old, 'AU_KDEEP =  AU_KDNM_L-X_AU_KDREF;\n\n\t[blockname=\'\',name=\'AU_KDNM_L\']\n\tAU_KDNM_L =  ' + ces + ';')
n = len(t); t = re.sub(r'(?m)^var\n', 'var\n\tAU_KDNM_L\n', t, count=1); assert len(t) > n
open(p, 'w').write(t); print('PATCH rv6_market_deepening: AU_KDEEP reads the market CES term AU_KDNM_L')
