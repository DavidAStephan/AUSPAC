#!/usr/bin/env python3
"""rv3_real_dilution.py <workspace joint> -- TIER D patch: ROW RV3 exactly as apply_review_rows.m builds it (gate au_hh3_on). Workspace only."""
import sys
p = sys.argv[1]; assert '/AUSPAC_devws/' in p, 'workspace joint only'
t = open(p).read()
E = [('+AU_HH_IFT/4;', '+AU_HH_IFT/4+au_hh3_on*(1/(1+au_g_y/100)-1/(1+au_hh_g))*(AU_HH_IFA(-1)-X_AU_HHIREF);'),
     ('+au_hh_sih*(log(AU_IH)-AU_ELS_L)/4;', '+au_hh_sih*(log(AU_IH)-AU_ELS_L)/4+au_hh3_on*(1-au_hh_dep)*(1/(1+au_g_y/100)-1/(1+au_hh_g))*(AU_HH_HA(-1)-X_AU_HHHREF);')]
for a, b in E:
    assert t.count(a) == 1, a; t = t.replace(a, b)
open(p, 'w').write(t); print('PATCH rv3_real_dilution: 2 anchors (gate au_hh3_on)')
