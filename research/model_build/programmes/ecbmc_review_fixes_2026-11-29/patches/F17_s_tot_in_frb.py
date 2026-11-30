#!/usr/bin/env python3
"""F17 (2026-12-01): the commodity-cycle leg of the exchange-rate gap law, -au_s_tot*(AU_PCOM_L-AU_PCOM_BAR), restored inside row UF's branch
(it sat only in row EU's branch, at zero weight since au_frb_on = 1). The reference's closed value beta_s_tot 0.0003 (au_s_tot 3). Tier D read of
DEVIATIONS only: history, the premium's AR and the no-shock path are not rebuilt here. Usage: python3 F17_s_tot_in_frb.py <joint .mod>"""
import sys
p = sys.argv[1]; t = open(p).read()
old = "+au_frb_on*(au_fr_rho*AU_S_GAP(-1)-(1-au_fr_rho)*au_frs_on*(AU_PV_FRB-X_AU_FRBREF))+AU_S_PREM;"
new = "+au_frb_on*(au_fr_rho*AU_S_GAP(-1)-(1-au_fr_rho)*au_frs_on*(AU_PV_FRB-X_AU_FRBREF)-au_s_tot*(AU_PCOM_L-AU_PCOM_BAR))+AU_S_PREM;"
assert t.count(old) == 1, 'F17: the row UF branch occurs %d times' % t.count(old)
open(p, 'w').write(t.replace(old, new)); print('F17: commodity-cycle leg restored in the row UF branch (1 line)')
