#!/usr/bin/env python3
"""apply_N4_2c.py -- ROW N4.2, second amendment (same day): the FEER leg reads a SMOOTHED state, AU_FEER_L, at production's own world-demand
smoothing speed rho_wdrcap (READ; supply.mod's AU_WDR_CAP uses the same), instead of the fundamental itself.
MEASURED WHY (R0, world demand +1 % permanent, scratch copies): the unsmoothed leg makes the equilibrium rate -- and through AU_E_L's law the
nominal rate -- JUMP 0.59 % at Q1, which kills the short-run transmission (GDP peak +0.098 -> +0.017; exports peak +0.48 -> +0.25, below the
class band 0.34..0.95). Smoothed: GDP +0.082 at Q4, exports peak +0.37 (inside the band), and the SAME long run (gap +0.012, S_BAR -0.59).
Runs on the tree apply_N4_2b.py left."""
import os, sys
R = os.path.abspath(sys.argv[1]) if len(sys.argv) > 1 else os.getcwd()
def edit(rel, pairs):
    p = os.path.join(R, rel); s = open(p, encoding='utf-8').read()
    for old, new in pairs:
        assert s.count(old) == 1, (rel, old[:70], s.count(old))
        s = s.replace(old, new, 1)
    open(p, 'w', encoding='utf-8').write(s); print('edited', rel)
edit('dd_twin/blocks/financial.mod', [
 ("AU_WDR_DD   // ROW N4.2: the FEER's fundamental, supply.mod:577 (de-drifted world demand; FRACTION)\n",
  "AU_WDR_DD   // ROW N4.2: the FEER's fundamental, supply.mod:577 (de-drifted world demand; FRACTION) -- a FOREIGN READ, hence varexo here\n"),
 ("AU_CA_GAP\nAU_GNI_GAP\n", "AU_CA_GAP\nAU_GNI_GAP\nAU_FEER_L   // ROW N4.2: the SMOOTHED fundamental the FEER leg reads (FRACTION; zero on history)\n"),
 ("au_theta_feer   // ROW N4.2: DERIVED in financial.m (feer_theta.m)\n",
  "au_theta_feer au_rho_wdrcap   // ROW N4.2: theta DERIVED in financial.m (feer_theta.m); rho_wdrcap READ (ALSO declared in supply.mod -- the au_pcom_norm multi-block pattern)\n"),
 ("au_theta_feer = 0.0;   // ROW N4.2: cold-build placeholder, SET in financial.m",
  "au_theta_feer = 0.0; au_rho_wdrcap = 0.90;   // ROW N4.2: cold-build placeholders, SET in financial.m"),
 ("           - au_theta_feer * 100 * (AU_WDR_DD - AU_WDR_DD_BAR);",
  "           - au_theta_feer * 100 * AU_FEER_L;\n"
  "  // The fundamental reaches the equilibrium rate SMOOTHED at production's own world-demand speed rho_wdrcap (supply.mod:583 smooths AU_WDR_DD\n"
  "  // the same way for the capacity leg). MEASURED WHY: an unsmoothed leg makes AU_E_L jump 0.59 % at Q1 and kills the short-run transmission\n"
  "  // (GDP peak +0.098 -> +0.017 %, exports +0.48 -> +0.25, below the class band); smoothed, GDP +0.082 at Q4, exports +0.37, the SAME long run.\n"
  "  // RESIDUAL-FREE; identically zero on history because its input is.\n"
  "  [name='AU_FEER_L']\n  AU_FEER_L = au_rho_wdrcap*AU_FEER_L(-1) + (1 - au_rho_wdrcap)*(AU_WDR_DD - AU_WDR_DD_BAR);"),
])
edit('dd_twin/blocks/financial.m', [
 ("set_param_value('au_theta_feer', n42_theta);\nassert(abs(pval('au_theta_feer') - n42_theta) < 1e-12, 'financial ROW N4.2: au_theta_feer did not land');\n",
  "set_param_value('au_theta_feer', n42_theta); set_param_value('au_rho_wdrcap', pprod('rho_wdrcap'));\n"
  "assert(abs(pval('au_theta_feer') - n42_theta) < 1e-12 && abs(pval('au_rho_wdrcap') - pprod('rho_wdrcap')) < 1e-12, 'financial ROW N4.2: the FEER parameters did not land');\n"),
 ("assert(isequal(isfinite(n42_wdd), isfinite(n42_ref)), 'financial ROW N4.2: AU_WDR_DD_BAR has a different NaN pattern from AU_WDR_DD');\n",
  "assert(isequal(isfinite(n42_wdd), isfinite(n42_ref)), 'financial ROW N4.2: AU_WDR_DD_BAR has a different NaN pattern from AU_WDR_DD');\n"
  "n42_fz = zeros(size(n42_wdd)); n42_fz(~n42_ok) = NaN;   % AU_FEER_L's history: zero by its own law (its input is zero), on the fundamental's NaN pattern\n"
  "dbase.AU_FEER_L = dseries(n42_fz, dbase.dates(1), 'AU_FEER_L');\n"),
 ("     'AU_CA_GAP', 'AU_GNI_GAP', ...                                          % PHASE F (2026-09-22)\n",
  "     'AU_CA_GAP', 'AU_GNI_GAP', ...                                          % PHASE F (2026-09-22)\n     'AU_FEER_L', ...                                                        % ROW N4.2 (the FEER state)\n"),
])
