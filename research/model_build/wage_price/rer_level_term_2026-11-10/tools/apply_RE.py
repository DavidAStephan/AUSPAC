# apply_RE.py --root <repo> -- ROW RE (ruling R433, the principal 2026-11-10: "Land the RER fix", FINDINGS.md §1-§3; register §1.-1165).
# The market VA price law's real-exchange-rate leg au_pq_rer*AU_RER_PQ_GAP(-1) (theta_rer, PORTED; prices.mod: "the gap's SS is 0 and the
# leg is a pure error correction") reads the PPP real rate, which since RX1 (R409) is AU_S_GAP + AU_S_BAR + a launch constant. With AU_S_BAR
# moving permanently (R429's FEER, theta_rer_com), the leg became a permanent constant in a GROWTH equation, held off only by a permanent
# markup gap. Now the leg reads a new fold, AU_RER_PQ_EQ = AU_RER_PQ_GAP - (AU_S_BAR - AU_S_BAR_REF)/100: the real rate NET OF THE
# EQUILIBRIUM RATE's move from its reference, i.e. S_GAP/100 in deviations. AU_S_BAR_REF is a new EXOGENOUS equal to AU_S_BAR on history
# (build_dbase.m, the AU_ELSQ_BAR idiom; asserted in prices.m), so the fold's history IS AU_RER_PQ_GAP's and nothing estimated moves;
# auspac_baseline holds it at launch on the projection, so the no-shock path is unchanged. AU_RER_PQ_GAP itself is unchanged (the non-resource
# export target reads its LEVEL, correctly). Tier D: tools/rer_eq_patch.py (the same algebra with the launch value as a literal).
import sys, os
root = sys.argv[sys.argv.index('--root') + 1]
def edit(rel, pairs):
    p = os.path.join(root, rel); t = open(p, encoding='utf-8').read()
    for o, n in pairs:
        assert t.count(o) == 1, f'apply_RE: {rel}: anchor found {t.count(o)} times: {o[:80]!r}'; t = t.replace(o, n)
    open(p, 'w', encoding='utf-8').write(t); print(f'apply_RE: {rel}: {len(pairs)} edit(s)')

edit('auspac/data/build_dbase.m', [
 ("AU_S_GAP = rx1_real - rx1_sbar;\n",
  "AU_S_GAP = rx1_real - rx1_sbar;\n"
  "% ROW RE (R433, register §1.-1165): the market price law's RER leg REFERENCE -- an EXOGENOUS equal to AU_S_BAR on history (financial_anchors.m's\n"
  "% series; RX-C1 holds the two equal), the AU_ELSQ_BAR idiom, so prices.mod's fold AU_RER_PQ_EQ is AU_RER_PQ_GAP here; auspac_baseline holds\n"
  "% it at launch on the projection (not res_*), so the no-shock path is unchanged and only the equilibrium rate's MOVES are netted out.\n"
  "AU_S_BAR_REF = rx1_sbar;\n"),
 ("         'AU_ELSQ_BAR', ...   % ROW XC (R429a): the FEER's relative-supply reference\n",
  "         'AU_ELSQ_BAR', ...   % ROW XC (R429a): the FEER's relative-supply reference\n"
  "         'AU_S_BAR_REF', ...   % ROW RE (R433): the price law's RER-leg reference\n"),
 ("                 AU_ELSQ_BAR ...   % ROW XC (R429a): the FEER's relative-supply reference\n",
  "                 AU_ELSQ_BAR ...   % ROW XC (R429a): the FEER's relative-supply reference\n"
  "                 AU_S_BAR_REF ...   % ROW RE (R433): the price law's RER-leg reference\n"),
])

edit('auspac/blocks/prices.mod', [
 ("res_AU_E_L\nAU_S_BAR\nAU_PCM_F_L\n",
  "res_AU_E_L\nAU_S_BAR\n"
  "AU_S_BAR_REF   // ROW RE (R433, register §1.-1165): AU_S_BAR on history (build_dbase.m), held at launch on the projection -- the RER leg's reference\n"
  "AU_PCM_F_L\n"),
 ("// AU_PI_M composite (imports.mod), the joint stage §1.-266(5) scoped.\nAU_RER_PQ_GAP\n",
  "// AU_PI_M composite (imports.mod), the joint stage §1.-266(5) scoped.\nAU_RER_PQ_GAP\n"
  "AU_RER_PQ_EQ   // ROW RE (R433): the fold the price law reads -- AU_RER_PQ_GAP net of the equilibrium rate's move from its reference\n"),
 ("  + au_pq_rer*AU_RER_PQ_GAP(-1)\n",
  "  // ⭐ ROW RE (R433, register §1.-1165): the leg reads AU_RER_PQ_EQ, the real rate NET OF THE EQUILIBRIUM RATE's move (S_GAP/100 in deviations).\n"
  "  // Since RX1 (R409) the PPP real rate is S_GAP + S_BAR, and S_BAR moves permanently (R429, theta_rer_com): read whole, the leg was a permanent\n"
  "  // constant in this growth law, held off only by a permanent markup gap (the R0/HY real-wage / U gap of §1.-1164). [superseded] AU_RER_PQ_GAP(-1).\n"
  "  + au_pq_rer*AU_RER_PQ_EQ(-1)\n"),
 ("  [name='AU_RER_PQ_GAP']\n  AU_RER_PQ_GAP = (AU_PCM_AUD_L - AU_PQ_NM_CYC)/100;\n",
  "  [name='AU_RER_PQ_GAP']\n  AU_RER_PQ_GAP = (AU_PCM_AUD_L - AU_PQ_NM_CYC)/100;\n"
  "  // ⭐ ROW RE (R433, register §1.-1165): the price law's fold. Its SS is 0 again, as the reference intended: AU_S_BAR_REF equals AU_S_BAR on\n"
  "  // history (so this IS AU_RER_PQ_GAP there) and is held at launch on the projection. Both inputs PERCENT; the /100 is the visible bridge.\n"
  "  // RESIDUAL-FREE; Check H reads it against this line.\n"
  "  [name='AU_RER_PQ_EQ']\n  AU_RER_PQ_EQ = AU_RER_PQ_GAP - (AU_S_BAR - AU_S_BAR_REF)/100;\n"),
])

edit('auspac/blocks/prices.m', [
 ("dbase.AU_RER_PQ_GAP = dseries(rerg, dbase.dates(1), 'AU_RER_PQ_GAP');\n",
  "dbase.AU_RER_PQ_GAP = dseries(rerg, dbase.dates(1), 'AU_RER_PQ_GAP');\n"
  "% ⭐ ROW RE (R433, register §1.-1165): the price law reads AU_RER_PQ_EQ = AU_RER_PQ_GAP - (AU_S_BAR - AU_S_BAR_REF)/100. The reference equals\n"
  "% AU_S_BAR on history (build_dbase.m) -- ASSERTED, so the fold's history IS AU_RER_PQ_GAP's and nothing estimated moves (where either is\n"
  "% missing the fold carries AU_RER_PQ_GAP, so no estimation sample shrinks).\n"
  "re_sb = dbase.AU_S_BAR.data; re_ref = dbase.AU_S_BAR_REF.data; re_ok = isfinite(re_sb) & isfinite(re_ref);\n"
  "assert(any(re_ok) && max(abs(re_sb(re_ok) - re_ref(re_ok))) < 1e-10, ...\n"
  "    'prices ROW RE: AU_S_BAR_REF is not AU_S_BAR on history (max %.3e) -- the RER fold would move there', max(abs(re_sb(re_ok) - re_ref(re_ok))));\n"
  "rereq = rerg; rereq(re_ok) = rerg(re_ok) - (re_sb(re_ok) - re_ref(re_ok))/100;\n"
  "assert(max(abs(rereq(isfinite(rereq)) - rerg(isfinite(rereq)))) < 1e-12, 'prices ROW RE: the RER fold''s history differs from AU_RER_PQ_GAP''s');\n"
  "dbase.AU_RER_PQ_EQ = dseries(rereq, dbase.dates(1), 'AU_RER_PQ_EQ');\n"),
 ("     'AU_RER_PQ_GAP'}, false);\n",
  "     'AU_RER_PQ_GAP', ...\n"
  "     ... % ---- ROW RE (R433): the price law's fold. RULE 15 -- the name goes in THIS list in the SAME EDIT as the equation.\n"
  "     'AU_RER_PQ_EQ'}, false);\n"),
 ("                'AU_RER_PQ_GAP', ...\n",
  "                'AU_RER_PQ_GAP', ...\n"
  "                ... % ⭐ ROW RE (R433): the price law's fold joins the same two-way guard.\n"
  "                'AU_RER_PQ_EQ', ...\n"),
])
