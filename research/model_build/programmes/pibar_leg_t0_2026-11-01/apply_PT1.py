#!/usr/bin/env python3
"""apply_PT1.py -- row PT1 (R398, PREREG_PT1.md): six deflator legs read the inflation target path, not the trend belief. --root <auspac dir>; every anchor asserted."""
import os, sys
root = sys.argv[sys.argv.index('--root') + 1]
def sub(rel, a, b, n=1):
    f = os.path.join(root, rel); s = open(f, encoding='utf-8').read(); assert s.count(a) == n, (rel, a[:60], s.count(a)); open(f, 'w', encoding='utf-8').write(s.replace(a, b))
L = "(au_piss_au + AU_PITAR_DEV)"
C = "   // ROW PT1 (R398, §1.-1105): reads the target path, not the belief AU_PIBAR; a belief shock has no cost behind it"
sub('blocks/prices.mod', "+ (1 - au_rho_pib - au_alpha_pib - au_beta_pib_m)*AU_PIBAR\n", "+ (1 - au_rho_pib - au_alpha_pib - au_beta_pib_m)*%s%s\n" % (L, C))
sub('blocks/prices.mod', "+ (1 - au_rho_pih - au_alpha_pih - au_beta_pih_m)*AU_PIBAR\n", "+ (1 - au_rho_pih - au_alpha_pih - au_beta_pih_m)*%s%s\n" % (L, C))
sub('blocks/prices.mod', "+ (1 - au_rho_px - au_alpha_px)*AU_PIBAR\n", "+ (1 - au_rho_px - au_alpha_px)*%s%s\n" % (L, C))
sub('blocks/prices.mod', "+ (1 - au_pmne_rho - au_pmne_alpha)*AU_PIBAR\n", "+ (1 - au_pmne_rho - au_pmne_alpha)*%s%s\n" % (L, C))
sub('blocks/prices.mod', "+ (1 - au_pme_rho - au_pme_alpha)*AU_PIBAR\n", "+ (1 - au_pme_rho - au_pme_alpha)*%s%s\n" % (L, C))
sub('blocks/prices.mod', "+ (1 - au_rho_pg - au_alpha_pg)*AU_PIBAR\n", "+ (1 - au_rho_pg - au_alpha_pg)*%s%s\n" % (L, C))
sub('blocks/prices.m', "finpm = isfinite(pcmA) & isfinite(pqcyc)", "Tq = port_pib.au_piss_au*ones(size(Bq));   % ROW PT1 (R398, §1.-1105): the target path on history (AU_PITAR_DEV is zero there), read by the six deflator laws' legs\nfinpm = isfinite(pcmA) & isfinite(pqcyc)")
sub('blocks/prices.m', "port_pmx.au_pmne_alpha)*Bq(t)", "port_pmx.au_pmne_alpha)*Tq(t)", 2)
sub('blocks/prices.m', "port_pmx.au_pme_alpha)*Bq(t)", "port_pmx.au_pme_alpha)*Tq(t)", 2)
sub('blocks/prices.m', "w_bar*Bq(t)", "w_bar*Tq(t)", 4)
sub('blocks/prices.m', "wbar_h*Bq(t)", "wbar_h*Tq(t)", 4)
sub('blocks/prices.m', "wbar_x*Bq(t)", "wbar_x*Tq(t)", 4)
sub('blocks/prices.m', "pval('au_alpha_pg'))*Bq(t)", "pval('au_alpha_pg'))*Tq(t)", 3)
print('apply_PT1: six legs and their history laws')
