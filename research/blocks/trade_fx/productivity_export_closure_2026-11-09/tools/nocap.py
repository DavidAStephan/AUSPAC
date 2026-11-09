# nocap.py -- Tier D only (§1.-1160 follow-up): switch off the world-demand -> non-mining potential spillover (au_kappa_xq 0.24 on AU_WDR_CAP)
# for SHOCKS only. AU_WDR_CAP smooths AU_WDR_DD; on every no-shock path AU_WDR_DD == AU_WDR_DD_BAR, so smoothing the reference instead leaves
# the baseline bit-identical and removes only the shock's spillover. AU_WDR_CAP has one reader (AU_QN_NM_L).
import sys
l_ok = lambda l: l.strip().startswith('AU_QN_NM_L =')
p = sys.argv[1]; t = open(p).read()
old = 'AU_WDR_CAP =  au_rho_wdrcap*AU_WDR_CAP(-1)+AU_WDR_DD*(1-au_rho_wdrcap);'
new = 'AU_WDR_CAP =  au_rho_wdrcap*AU_WDR_CAP(-1)+AU_WDR_DD_BAR*(1-au_rho_wdrcap);'
assert t.count(old) == 1, 'nocap: anchor found %d times' % t.count(old)
rd = [l for l in t.splitlines() if 'AU_WDR_CAP' in l and '=' in l and not l.strip().startswith('AU_WDR_CAP =') and 'name=' not in l]
assert len(rd) == 1 and l_ok(rd[0]), 'nocap: AU_WDR_CAP readers: %r' % rd
open(p, 'w').write(t.replace(old, new)); print('nocap: the capacity state reads the world-demand REFERENCE (shock spillover off)')
