#!/usr/bin/env python3
"""apply_MI6.py -- ROW MI6 (register §1.-522): the ENERGY absorption index becomes an EQUATION, as production's `iad_e` is.
WHAT WAS WRONG. `AU_IAD_E_L` was a varexo held at launch on the projection, so `AU_IAD_E` was INERT in every IRF, where production's
`iad_e` (au_pac.mod:2996) is a live I-O-weighted function of seven final-demand levels. The coverage note claimed "same construction".
WHY IT IS CHEAP. The HISTORY is ALREADY the law: data/build_dbase.m:877 builds AU_IAD_E_L as exactly this weighted sum from iad_weights().
So only the .mod side was missing, and the residual is zero on history BY CONSTRUCTION -- the same deliberate duplication AU_IAD_L carries,
guarded the same way (pilot_gate WALL 10, extended here to the energy index). Every primitive is production's own compiled value, cited.
Run from the repo root (or pass the root)."""
import os, sys
R = os.path.abspath(sys.argv[1]) if len(sys.argv) > 1 else os.getcwd()
def edit(rel, pairs):
    import re as _re
    p = os.path.join(R, rel); s = open(p, encoding='utf-8').read()
    for old, new in pairs:
        if old.startswith('^') and old.endswith('$'):     # a WHOLE-LINE anchor: the bare name appears in several blocks
            pat = _re.compile(old, _re.M)
            assert len(pat.findall(s)) == 1, (rel, old, len(pat.findall(s)))
            s = pat.sub(lambda m: new, s, count=1)
        else:
            assert s.count(old) == 1, (rel, old[:70], s.count(old))
            s = s.replace(old, new, 1)
    open(p, 'w', encoding='utf-8').write(s); print('edited', rel)

edit('auspac/blocks/imports.mod', [
 # the owning block declares it endogenous, with its own residual
 ("^AU_IAD_L$", "AU_IAD_L\nAU_IAD_E_L   // ROW MI6: the ENERGY absorption index, an EQUATION here from 2026-09-22 (was a varexo held at launch)"),
 ("^res_AU_IAD_L$", "res_AU_IAD_L\nres_AU_IAD_E_L   // ROW MI6: zero on history BY CONSTRUCTION (build_dbase builds the series from the same iad_weights() call)"),
 # the energy primitives and weights, in lockstep with auspac/iad_weights.m
 ("mu_iad_c mu_iad_ib chi_iad_ih mu_iad_ih mu_iad_g chi_iad_x mu_iad_x mu_iad_ig om_iad_ibm\n",
  "mu_iad_c mu_iad_ib chi_iad_ih mu_iad_ih mu_iad_g chi_iad_x mu_iad_x mu_iad_ig om_iad_ibm\n"
  "// ROW MI6: the ENERGY set, au_pac.mod:1710/1721- (mu_iad_e_*), and its own normaliser.\n"
  "mu_iad_e_c mu_iad_e_ib mu_iad_e_ih mu_iad_e_g mu_iad_e_x mu_iad_e_ig om_iad_e_ibm N_iad_e\n"
  "w_iad_e_c w_iad_e_ibnm w_iad_e_ibm w_iad_e_ih w_iad_e_g w_iad_e_x w_iad_e_ig\n"),
 ("N_iad_tw = mu_iad_c*iad_w_c + mu_iad_ib*iad_w_ib*(1 - iad_w_ib_m)",
  "// ⭐ ROW MI6 (2026-09-22, register 1.-522): THE ENERGY WEIGHT SET. Values are production's own compiled primitives, the SAME ones\n"
  "// auspac/iad_weights.m carries (its `e.*` fields), and this file must stay IN LOCKSTEP with it exactly as the non-energy set does --\n"
  "// pilot_gate WALL 10 now inverts res_AU_IAD_E_L to machine zero beside res_AU_IAD_L and is the guard on BOTH duplications.\n"
  "mu_iad_e_c  = 0.030144870466;        // au_pac.mod:1721  mu_iad_e_c\n"
  "mu_iad_e_ib = 0.007960344203;        // au_pac.mod:1722  mu_iad_e_ib\n"
  "mu_iad_e_ih = 0.001132838509317;     // mu_iad_e_ih\n"
  "mu_iad_e_g  = 0.008145933962;        // mu_iad_e_g\n"
  "mu_iad_e_x  = 0.005038089020776;     // mu_iad_e_x\n"
  "mu_iad_e_ig = 0.006677766304;        // au_pac.mod:1710  mu_iad_e_ig\n"
  "om_iad_e_ibm = 0.007960344203;       // om_iad_e_ibm ( == mu_iad_e_ib, as om_ibm == mu_ib )\n"
  "N_iad_e = mu_iad_e_c*iad_w_c + mu_iad_e_ib*iad_w_ib*(1 - iad_w_ib_m)\n"
  "        + om_iad_e_ibm*iad_w_ib*iad_w_ib_m\n"
  "        + mu_iad_e_ih*iad_w_ih + mu_iad_e_g*iad_w_gc + mu_iad_e_x*iad_w_x\n"
  "        + mu_iad_e_ig*iad_w_gi;\n"
  "w_iad_e_c    =  mu_iad_e_c*iad_w_c / N_iad_e;\n"
  "w_iad_e_ibnm =  mu_iad_e_ib*iad_w_ib*(1 - iad_w_ib_m) / N_iad_e;\n"
  "w_iad_e_ibm  =  om_iad_e_ibm*iad_w_ib*iad_w_ib_m / N_iad_e;\n"
  "w_iad_e_ih   =  mu_iad_e_ih*iad_w_ih / N_iad_e;\n"
  "w_iad_e_g    =  mu_iad_e_g*iad_w_gc / N_iad_e;\n"
  "w_iad_e_x    =  mu_iad_e_x*iad_w_x / N_iad_e;\n"
  "w_iad_e_ig   =  mu_iad_e_ig*iad_w_gi / N_iad_e;\n\n"
  "N_iad_tw = mu_iad_c*iad_w_c + mu_iad_ib*iad_w_ib*(1 - iad_w_ib_m)"),
 # the equation, mirroring AU_IAD_L exactly
 ("           + w_iad_ig*log(AU_IG)\n           + res_AU_IAD_L;\n",
  "           + w_iad_ig*log(AU_IG)\n           + res_AU_IAD_L;\n\n"
  "  // ⭐ ROW MI6: THE ENERGY COUNTERPART OF THE INDEX ABOVE -- production's `iad_e` (au_pac.mod:2996), the SAME seven legs on the energy weight\n"
  "  // set. Until 2026-09-22 AU_IAD_E_L was a VAREXO held at launch, so AU_IAD_E = diff(AU_IAD_E_L) - AU_G_IAD (supply.mod) was INERT in\n"
  "  // every IRF while production's moved -- 5 %% of the import-content add-back (au_w_m_e = 0.05), and the coverage note wrongly said\n"
  "  // 'same construction'. It needed NO new data: `iad_e` is a weighted sum of FINAL-DEMAND levels, not an import volume, which is why\n"
  "  // the missing energy-import volume series (DATA-BLOCKED) was never the blocker this row was held open behind.\n"
  "  [name='AU_IAD_E_L']\n"
  "  AU_IAD_E_L = w_iad_e_c*log(AU_HH_COR) + w_iad_e_ibnm*log(AU_IB_NM) + w_iad_e_ibm*log(AU_IB_M)\n"
  "             + w_iad_e_ih*log(AU_IH) + w_iad_e_g*log(AU_G) + w_iad_e_x*log(AU_X)\n"
  "             + w_iad_e_ig*log(AU_IG)\n"
  "             + res_AU_IAD_E_L;\n"),
])
# the owning block cherrypicks it (RULE 15: the name goes in the list in the SAME edit as the equation)
edit('auspac/blocks/imports.m', [
 ("    {'AU_IMP_ECM', 'AU_IMP_TARGET', 'AU_IAD_L', 'AU_RPM_NE_GAP', 'AU_RPM_E_GAP', ...   % ROW 3.5m: RULE 15, the two new identities",
  "    {'AU_IMP_ECM', 'AU_IMP_TARGET', 'AU_IAD_L', 'AU_IAD_E_L', 'AU_RPM_NE_GAP', 'AU_RPM_E_GAP', ...   % ROW 3.5m: RULE 15, the two new identities; AU_IAD_E_L ROW MI6"),
])
# supply.mod reads it as a foreign varexo -- now that it is endogenous elsewhere, the comment must not claim it is held
edit('auspac/blocks/supply.mod', [
 ("// iad_dedrift_mode, with AU_IAD_E_L extended at the same rate (the paired half).",
  "// iad_dedrift_mode, with AU_IAD_E_L extended at the same rate (the paired half). SUPERSEDED at ROW MI6 (2026-09-22, register 1.-522):\n"
  "// AU_IAD_E_L is an EQUATION in imports.mod from that row, so it is endogenous in the JOINT model and the projection no longer extends it;\n"
  "// it stays varexo HERE because this block does not own it, which is the ordinary foreign-read convention.")
])
print('MI6 applied')
