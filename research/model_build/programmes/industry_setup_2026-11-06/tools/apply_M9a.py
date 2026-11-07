#!/usr/bin/env python3
"""apply_M9a.py -- row M9(a) (ruling R416 item (2), register §1.-1142; review M9; PREREG_ISB.md Addendum J): the mining value-added price law reads
the REAL A$ commodity price plus domestic cyclical inflation, in place of the real US$ commodity price converted at the NOMINAL TWI.
  prices.mod  the law's driver 100dDPCOM + 100dPCOM_BAR + dAU_E_L  ->  100dDPCOM + 100dPCOM_BAR + d(S_GAP+S_BAR) + 100dXUSD_W + dPQ_NM_CYC
              (and the lag term the same, without dBAR); AU_XUSD_W declared a foreign read (the identities layer owns it, exogenous in the joint);
              the stale "(a0 + a1)/(1 - rho) = 1.53" comment corrected.
  prices.m    the history regressor, the evaluability mask, the history law, its data-overlay residual and CONTROL MQ-C1 read
              m9_ra = 100*(AU_PCOM_AUD_L - AU_PCOM_L) + pqcyc, which IS AU_S_GAP + AU_S_BAR + 100*AU_XUSD_W + AU_PQ_NM_CYC on history (financial.m's
              R368 identity; the pilot runs prices before financial, so the wedge is not yet in dbase). alpha0/alpha1 are re-scaled on it by the
              unchanged h2b2_mining_scale rule (R292: "on the regressor as the model uses it").
Usage: python3 apply_M9a.py --root <tree>. Every anchor is asserted; nothing is written unless every edit applies."""
import os, sys
root = sys.argv[sys.argv.index('--root') + 1]
E = {}
def ed(path, old, new, n=1): E.setdefault(path, []).append((old, new, n))
T9 = 'ROW M9a (ruling R416, register §1.-1142/-1144; review M9)'

# ------------------------------------------------------------------ prices.mod: the law
p = 'auspac/blocks/prices.mod'
ed(p, """            + au_pqm_alpha0*(100*AU_DPCOM     + AU_E_L     - AU_E_L(-1)
                             + 100*(AU_PCOM_BAR - AU_PCOM_BAR(-1)))
            + au_pqm_alpha1*(100*AU_DPCOM(-1) + AU_E_L(-1) - AU_E_L(-2))
""", """  // ⭐ """ + T9 + """: the driver is the REAL A$ commodity price (R368's object: the real US$ index at the total real rate
  // S_GAP + S_BAR and the cross-rate wedge AU_XUSD_W, FRACTION -> *100) plus domestic cyclical inflation AU_PQ_NM_CYC, i.e. the A$ commodity
  // price net of the inflation trend. [superseded 2026-11-07, ROW M9a] AU_E_L - AU_E_L(-1): the REAL US$ price at the NOMINAL TWI, which
  // subtracted the foreign price level dAU_PCM_F_L (a +3.57 % foreign price level left the mining VA price -4.2 % permanently; PREREG_ISB Addendum J).
            + au_pqm_alpha0*(100*AU_DPCOM + 100*(AU_PCOM_BAR - AU_PCOM_BAR(-1))
                             + (AU_S_GAP + AU_S_BAR) - (AU_S_GAP(-1) + AU_S_BAR(-1)) + 100*(AU_XUSD_W - AU_XUSD_W(-1))
                             + AU_PQ_NM_CYC - AU_PQ_NM_CYC(-1))
            + au_pqm_alpha1*(100*AU_DPCOM(-1) + (AU_S_GAP(-1) + AU_S_BAR(-1)) - (AU_S_GAP(-2) + AU_S_BAR(-2))
                             + 100*(AU_XUSD_W(-1) - AU_XUSD_W(-2)) + AU_PQ_NM_CYC(-1) - AU_PQ_NM_CYC(-2))
""")
ed(p, "  // pass-through is (a0 + a1)/(1 - rho) = 1.53, the commodity leverage, which must apply to the RELATIVE commodity price only)\n",
      "  // pass-through is (a0 + a1)/(1 - rho), the commodity leverage -- 1.17 on the ISCL1 record [superseded: 1.53, the ported values] -- which must apply\n"
      "  // to the RELATIVE commodity price only)\n")
ed(p, "AU_PCOM_BAR\n// ⭑⭑ STAGE 3a: a SIXTH foreign read.",
      "AU_PCOM_BAR\n// ⭐ " + T9 + ": AU_XUSD_W, the cross-rate wedge (FRACTION), a foreign read on the same footing. The identities layer\n"
      "// declares it exogenous in the joint (simulation/identities/exogenous.inc); financial.m builds its history (R368).\nAU_XUSD_W\n"
      "// ⭑⭑ STAGE 3a: a SIXTH foreign read.")

# ------------------------------------------------------------------ prices.m: the history side
p = 'auspac/blocks/prices.m'
ed(p, "finqm = isfinite(dpcom_f) & isfinite(eL) & isfinite(eps_id);\n",
      "% ⭐ " + T9 + ": the law's exchange-rate leg on history. m9_ra = AU_S_GAP + AU_S_BAR + 100*AU_XUSD_W + AU_PQ_NM_CYC, built as\n"
      "% 100*(AU_PCOM_AUD_L - AU_PCOM_L) + pqcyc because financial.m's R368 identity makes the two equal on history and financial runs after this block.\n"
      "% [superseded 2026-11-07, ROW M9a] eL, the nominal TWI.\n"
      "m9_ra = 100*(dbase.AU_PCOM_AUD_L.data - dbase.AU_PCOM_L.data) + pqcyc;\n"
      "% The block model now reads AU_XUSD_W (to its second lag), so the PAC NLS's auxiliary series need its history HERE: financial.m's own R368 formula,\n"
      "% which financial.m rebuilds identically later (it assigns, it does not assume absence).\n"
      "dbase.AU_XUSD_W = dseries(dbase.AU_PCOM_AUD_L.data - dbase.AU_PCOM_L.data - (dbase.AU_S_GAP.data + dbase.AU_S_BAR.data)/100, dbase.dates(1), 'AU_XUSD_W');\n"
      "finqm = isfinite(dpcom_f) & isfinite(m9_ra) & isfinite(eps_id);\n")
ed(p, "okqm(3:end) = finqm(3:end) & finqm(2:end-1) & isfinite(eL(1:end-2)) &",
      "okqm(3:end) = finqm(3:end) & finqm(2:end-1) & isfinite(m9_ra(1:end-2)) &")
ed(p, "i1qm  = find(okqm, 1);                           % first quarter the LAW is evaluable\n",
      "i1qm  = find(okqm, 1);                           % first quarter the LAW is evaluable\n"
      "fprintf('prices " + "ROW M9a: the mining law is evaluable from %s (index %d); m9_ra finite from index %d, eL from %d\\n', char(dbase.dates(i1qm)), i1qm, find(isfinite(m9_ra), 1), find(isfinite(eL), 1));\n")
ed(p, "h2b2_x0 = [NaN; 100*diff(dbase.AU_PCOM_L.data)] + [NaN; diff(eL)];\nh2b2_x1 = [NaN; 100*dpcom_f(1:end-1)] + [NaN; NaN; diff(eL(1:end-1))];\n",
      "h2b2_x0 = [NaN; 100*diff(dbase.AU_PCOM_L.data)] + [NaN; diff(m9_ra)];             % " + T9 + " [superseded] diff(eL)\n"
      "h2b2_x1 = [NaN; 100*dpcom_f(1:end-1)] + [NaN; NaN; diff(m9_ra(1:end-1))];\n")
ed(p, "*(100*dpcom_f(t)   + eL(t)   - eL(t-1) + 100*eps_id(t))", "*(100*dpcom_f(t)   + m9_ra(t)   - m9_ra(t-1) + 100*eps_id(t))", 3)
ed(p, "*(100*dpcom_f(t-1) + eL(t-1) - eL(t-2))", "*(100*dpcom_f(t-1) + m9_ra(t-1) - m9_ra(t-2))", 3)

new = {}
for path, edits in E.items():
    t = open(os.path.join(root, path)).read()
    for old, nw, n in edits:
        c = t.count(old); assert c == n, '%s: anchor found %d times (want %d): %r' % (path, c, n, old[:90]); t = t.replace(old, nw)
    new[path] = t
for path, t in new.items():
    open(os.path.join(root, path), 'w').write(t); print('apply_M9a: %-30s %2d edits' % (path, len(E[path])))
print('apply_M9a: DONE')
