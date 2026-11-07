#!/usr/bin/env python3
"""apply_M9b.py -- row M9b (ruling R418, register §1.-1146; DESIGNS_FOR_PRINCIPAL.md §8; measured PREREG_ISB.md Addendum J): the oil and fuel A$
prices read the REAL A$ rate, as the mining VA price does since M9(a), in place of the REAL US$ price at the NOMINAL TWI.
  prices.mod  AU_P_FUEL_AUD_L / AU_P_OIL_AUD_L = the US$ price + AU_S_GAP + AU_S_BAR + 100*AU_XUSD_W + AU_PQ_NM_CYC + au_m9b_lvl
              (the real A$ rate, R368's object, nominalised by domestic cyclical inflation; PERCENT class, the *100 visible on the FRACTION wedge);
              au_m9b_lvl declared, value set by prices.m.
  prices.m    the two histories built by the same law (m9b_ra = 100*(AU_PCOM_AUD_L - AU_PCOM_L) + pqcyc, which IS AU_S_GAP + AU_S_BAR + 100*AU_XUSD_W
              + AU_PQ_NM_CYC on history: M9(a)'s m9_ra, built here because the fuel history comes first); au_m9b_lvl = eL - m9b_ra at the last quarter
              both are finite, so the LAUNCH levels are unchanged (the m9_all level-base artefact, Addendum J); the controls C1 / EF-1 read the new law.
The four laws that read them (export price, energy-import target and short-run term, food target) are untouched; the pilot re-fits them.
Usage: python3 apply_M9b.py --root <tree>. Every anchor is asserted; nothing is written unless every edit applies."""
import os, sys
root = sys.argv[sys.argv.index('--root') + 1]
E = {}
def ed(path, old, new, n=1): E.setdefault(path, []).append((old, new, n))
T = 'ROW M9b (ruling R418, register §1.-1146; review M9)'
RA = 'AU_S_GAP + AU_S_BAR + 100*AU_XUSD_W + AU_PQ_NM_CYC + au_m9b_lvl'

p = 'auspac/blocks/prices.mod'
ed(p, "  [name='AU_P_FUEL_AUD_L']\n  AU_P_FUEL_AUD_L = AU_P_FUEL_USD_L + AU_E_L;\n",
      "  // ⭐ " + T + ": the REAL US$ fuel price at the REAL A$ rate (S_GAP + S_BAR + the cross-rate wedge, FRACTION -> *100) plus domestic\n"
      "  // cyclical inflation, + a launch constant (prices.m) so the launch level is unchanged. [superseded 2026-11-07, ROW M9b] + AU_E_L, the NOMINAL\n"
      "  // TWI: a foreign price-level rise read as an A$ fuel price fall (Addendum J).\n"
      "  [name='AU_P_FUEL_AUD_L']\n  AU_P_FUEL_AUD_L = AU_P_FUEL_USD_L + " + RA + ";\n")
ed(p, "  [name='AU_P_OIL_AUD_L']\n  AU_P_OIL_AUD_L = AU_P_OIL_USD_L + AU_E_L;\n",
      "  // ⭐ " + T + ": as AU_P_FUEL_AUD_L. [superseded 2026-11-07, ROW M9b] + AU_E_L.\n"
      "  [name='AU_P_OIL_AUD_L']\n  AU_P_OIL_AUD_L = AU_P_OIL_USD_L + " + RA + ";\n")
ed(p, "\nau_pme_w\n", "\nau_pme_w\nau_m9b_lvl\n")
ed(p, "au_pme_w      = 0.8000;   // = beta0_pm_e\n",
      "au_pme_w      = 0.8000;   // = beta0_pm_e\nau_m9b_lvl    = 0;        // " + T + ": SET by prices.m (eL - the real A$ rate at the last history quarter; PERCENT)\n")

p = 'auspac/blocks/prices.m'
ed(p, "fuelaud = fuelusd + eL;\n",
      "% ⭐ " + T + ": the REAL A$ rate, nominalised by domestic cyclical inflation (M9(a)'s m9_ra; financial.m's R368 identity makes it\n"
      "% AU_S_GAP + AU_S_BAR + 100*AU_XUSD_W + AU_PQ_NM_CYC on history), and the launch constant that keeps the oil and fuel A$ LEVELS unchanged at launch.\n"
      "% [superseded 2026-11-07, ROW M9b] fuelaud = fuelusd + eL (the REAL US$ price at the NOMINAL TWI).\n"
      "m9b_ra = 100*(dbase.AU_PCOM_AUD_L.data - dbase.AU_PCOM_L.data) + pqcyc;\n"
      "m9b_iL = find(isfinite(m9b_ra) & isfinite(eL), 1, 'last'); m9b_lvl = eL(m9b_iL) - m9b_ra(m9b_iL);\n"
      "set_param_value('au_m9b_lvl', m9b_lvl);\n"
      "fprintf('prices ROW M9b: au_m9b_lvl = %+.4f (eL - the real A$ rate at %s); the rate is finite from index %d, eL from %d\\n', m9b_lvl, char(dbase.dates(m9b_iL)), find(isfinite(m9b_ra), 1), find(isfinite(eL), 1));\n"
      "fuelaud = fuelusd + m9b_ra + m9b_lvl;\n")
ed(p, "chk_c1 = fuelaud - (fuelusd + eL);\n", "chk_c1 = fuelaud - (fuelusd + m9b_ra + m9b_lvl);   % " + T + " [superseded] (fuelusd + eL)\n")
ed(p, "oilaud  = oilusd + eL;                                                   % [E0] :2653\n",
      "oilaud  = oilusd + m9b_ra + m9b_lvl;                                     % [E0] :2653; " + T + " [superseded] oilusd + eL\n")
ed(p, "oilaud(~isfinite(oilusd) | ~isfinite(eL)) = NaN;\n", "oilaud(~isfinite(oilusd) | ~isfinite(m9b_ra)) = NaN;   % " + T + "\n")
ed(p, "ef1 = oilaud - (oilusd + eL); ef1 = ef1(isfinite(ef1));", "ef1 = oilaud - (oilusd + m9b_ra + m9b_lvl); ef1 = ef1(isfinite(ef1));   % " + T)

new = {}
for path, edits in E.items():
    t = open(os.path.join(root, path)).read()
    for old, nw, n in edits:
        c = t.count(old); assert c == n, '%s: anchor found %d times (want %d): %r' % (path, c, n, old[:90]); t = t.replace(old, nw)
    new[path] = t
for path, t in new.items():
    open(os.path.join(root, path), 'w').write(t); print('apply_M9b: %-30s %2d edits' % (path, len(E[path])))
print('apply_M9b: DONE')
