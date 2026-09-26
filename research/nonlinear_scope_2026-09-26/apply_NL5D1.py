#!/usr/bin/env python3
"""apply_NL5D1.py -- ROW NL5-D1: the EXACT debt-ratio dilution (specs/SPEC_NL5-D.md, precedence: the R104
section at the END [D2 landed in VOLUMES as D2v; D1's the pre-fiscal layer pass NOW moves to THIS row,
since D2v reads only AU_G/AU_IG/AU_YER, already in dbase history], then REVISION 1 + its verifier-read
amendments [C-SEED, the recalibrated C8 with NC-a/NC-b, the extended C3], then the original SS1 D1 text).

AU_W_G_GAP's SS-rate erosion factor exp(-(g_y+pi_ss+PITAR_DEV)/100) is replaced by the ACTUAL nominal-GDP
dilution AU_YEN(-1)/AU_YEN (SS path subtracted, deviation form); the interest leg on AU_B_G reads the
ACTUAL rate (i_ss+tp_ss+PITAR_DEV+I_G_GAP) and the same exact dilution. AU_W_G_RES gets its own stock leg
AU_B_G_RES (was folded into its law); AU_TAU_G_RES's stabiliser reads AU_B_G_RES directly. D3 (resource
revenue in GOS_M/VN_M) is NOT built here -- REV_RES_GAP stays on au_chi_cit_gdp/au_chi_roy_gdp/AU_PCOM_L.

PLUS the pre-fiscal layer pass this row now carries (run_pilot.m runs build_sector_layer.m a SECOND time,
via the new data/run_isolated.m wrapper, BEFORE fiscal -- so AU_YEN/AU_SHE_G/AU_SHE_IG/AU_GOS_M/AU_VN_M
exist when fiscal.m reads AU_YEN). build_sector_layer.m gets: (a) an AU_Q_NMK_L placeholder branch (that
series is FISCAL's own compiled output, absent on the pre-fiscal pass's cold dbase); (b) CONTROL C3, the
layer lockstep (pre-pass saves five series + two identities-file SHA-1s; final pass asserts both, plus the
AU_QADJ_NMK placeholder did NOT survive, then deletes the sidecar); (c) CONTROL C-SHE (ROW NL5-D2v) GATED
to the FINAL pass only -- at PRE-pass time fiscal's parameter-values.inc still holds the PREVIOUS pilot
run's au_she_gx0 (or a placeholder), which the lockstep would otherwise fail on every pre-pass. CONTROL
C-A3-3 (ROW NL2-A3) is left UNGATED: its inputs (AU_C_RENT_K/AU_YHAT_DW_GAP from supply, step 4c; supply's
own parameter-values.inc; the panel) do not depend on fiscal's state, so it holds in both passes -- verified
by inspection, not by a pilot run (none was permitted for this build).

Controls implemented (fiscal.m): C-SEED (AU_YEN NaN at e7t0-1, asserted); C2 restated (e7in unchanged, this
row does not touch it -- no new anchor needed); C3 (build_sector_layer.m, above); C7 (D1 liveness: the OLD
[pre-D1] debt law replayed alongside the new one on the SAME drivers, in the SAME loop's outputs, must
differ by > 1e-6); C8 (the rule's max|eig| < 1 from compiled pval values, with NC-a [kappa=rho2=0] and NC-b
[kappa=-0.25] negative controls, the exact companion-matrix formula nl5_t0.m validated: M = [a c; -a, A-c]);
the NL5_RES_OFF probe switch (zeroes au_chi_cit_gdp/au_chi_roy_gdp on this row, for the C5 netting check at
D3's landing, not exercised by the default battery).

Also deleted (coordinator instruction, same edit() call): fiscal.m's SCC-loop dlnG/dlnIG -- dead since ROW
NL5-D2v. dlnIG has no reader anywhere in the file; dlnG is silently REASSIGNED at :571 (the B1 section)
before any read in between (checked by grep: only :250-251 and :571/:574-575 mention either name).

Usage: python3 apply_NL5D1.py [--root <dd_twin dir>]"""
import pathlib, sys
R = pathlib.Path(__file__).resolve().parents[2] / 'dd_twin'
if '--root' in sys.argv: R = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]).resolve()
SENT = 'ROW NL5-D1'
def edit(rel, pairs):
    p = R / rel; t = p.read_text()
    if SENT in t: sys.exit(f'apply_NL5D1: {rel} already carries the sentinel')
    for old, new, n_exp, what in pairs:
        n = t.count(old)
        if n != n_exp: sys.exit(f'apply_NL5D1: {rel}: anchor for {what} found {n} times, expected {n_exp}')
        t = t.replace(old, new)
    p.write_text(t); print(f'apply_NL5D1: edited {rel} ({len(pairs)} anchors)')

# ==================================================================================================
# E1-E6: dd_twin/blocks/fiscal.mod -- declarations, the interest leg, the two exact laws
# ==================================================================================================
edit('blocks/fiscal.mod', [
    ("AU_W_G_GAP\nAU_W_H_GAP\nAU_W_N_GAP\nAU_W_G_RES\nAU_TAU_G_RES\n",
     "AU_W_G_GAP\nAU_W_H_GAP\nAU_W_N_GAP\nAU_B_G_RES   // " + SENT + ": the resource twin's own stock leg (was folded into AU_W_G_RES's law)\n"
     "AU_W_G_RES\nAU_TAU_G_RES\n",
     1, 'AU_B_G_RES var declaration'),
    ("AU_YER                 // ROW NL5-D2v (R104): real GDP, foreign read -- built by data/build_dbase.m, already in dbase at fiscal.m time (unlike AU_YEN)\n",
     "AU_YER                 // ROW NL5-D2v (R104): real GDP, foreign read -- built by data/build_dbase.m, already in dbase at fiscal.m time (unlike AU_YEN)\n"
     "AU_YEN                 // " + SENT + ": nominal GDP, foreign read -- written by data/build_sector_layer.m's PRE-FISCAL layer pass (run_pilot.m\n"
     "                       // step 6y), so it exists here even though that file itself always ran LAST until this row\n",
     1, 'AU_YEN foreign read'),
    ("au_i_ss au_lh_anchor au_g_ih\n",
     "au_i_ss au_lh_anchor au_g_ih\n"
     "au_tp_ss   // " + SENT + ": production's own term-premium steady state, PORTED via e7map (a cross-block duplicate at an\n"
     "           // equal value has au_i_ss as precedent -- financial.mod may carry its own tp_ss)\n",
     1, 'au_tp_ss parameter declaration'),
    ("au_i_ss = 1.0491; au_lh_anchor = 0.0; au_g_ih = 0.75;\n",
     "au_i_ss = 1.0491; au_lh_anchor = 0.0; au_g_ih = 0.75;\n"
     "au_tp_ss = 0.3;   // " + SENT + ": placeholder, fiscal.m overwrites from the compiled model (production's tp_ss)\n",
     1, 'au_tp_ss placeholder'),
    ("  // AU_I_G_GAP/100*(au_w_G_ss + AU_W_G_GAP(-1)) is exact in BOTH.\n",
     "  // AU_I_G_GAP/100*(au_w_G_ss + AU_W_G_GAP(-1)) is exact in BOTH. [superseded " + SENT + ": the deviation x LEVEL\n"
     "  // product above is now ALSO multiplied by the exact AU_YEN dilution AU_YEN(-1)/AU_YEN, replacing the SS-rate\n"
     "  // erosion factor, and the rate itself is now ACTUAL (i_ss+tp_ss+PITAR_DEV+I_G_GAP), not i_ss+tp_ss+I_G_GAP\n"
     "  // implicit in the deviation form -- see the law below.]\n",
     1, 'AU_I_G_GAP comment supersession'),
    ("           + AU_I_G_GAP/100*(au_w_G_ss + AU_W_G_GAP(-1))\n",
     "           + (au_i_ss + au_tp_ss + AU_PITAR_DEV + AU_I_G_GAP)/100*(au_w_G_ss + AU_W_G_GAP(-1))*AU_YEN(-1)/AU_YEN   // "
     + SENT + ": exact dilution, ACTUAL rate\n"
     "           - (au_i_ss + au_tp_ss + AU_PITAR_DEV)/100*au_w_G_ss*exp(-(au_g_y + au_pi_ss + AU_PITAR_DEV)/100)   // "
     + SENT + ": SS path subtracted (deviation form)\n",
     1, 'AU_B_G interest leg'),
    ("  [name='AU_W_G_GAP']\n  AU_W_G_GAP = exp(-(au_g_y + au_pi_ss + AU_PITAR_DEV)/100)*AU_W_G_GAP(-1) + AU_B_G;   // ROW N3.1: nominal growth at the TARGET\n",
     "  [name='AU_W_G_GAP']\n"
     "  // " + SENT + ": the SS-rate erosion factor above [superseded: exp(-(au_g_y + au_pi_ss + AU_PITAR_DEV)/100)*AU_W_G_GAP(-1)\n"
     "  // + AU_B_G] is replaced by the ACTUAL nominal-GDP dilution AU_YEN(-1)/AU_YEN, SS path subtracted (deviation form):\n"
     "  // w_t = w_ss + W_t, W_t = (w_ss+W_{t-1})*D_t - w_ss*D_ss + B_G_t.\n"
     "  AU_W_G_GAP = (au_w_G_ss + AU_W_G_GAP(-1))*AU_YEN(-1)/AU_YEN - au_w_G_ss*exp(-(au_g_y + au_pi_ss + AU_PITAR_DEV)/100) + AU_B_G;"
     "   // " + SENT + ": exact ratio, ACTUAL nominal-GDP dilution, SS path subtracted\n",
     1, 'AU_W_G_GAP law'),
    ("  [name='AU_W_G_RES']\n"
     "  AU_W_G_RES = exp(-(au_g_y + au_pi_ss + AU_PITAR_DEV)/100)*AU_W_G_RES(-1)   // ROW N3.1\n"
     "             - AU_TAU_G_RES\n"
     "             + AU_REV_RES_GAP/100;\n"
     "\n"
     "  [name='AU_TAU_G_RES']\n"
     "  AU_TAU_G_RES = (1 - au_rho_stab_1)*AU_TAU_G_RES(-1)\n"
     "               + au_rho_stab_2*(-AU_TAU_G_RES + AU_REV_RES_GAP/100)\n"
     "               + au_rho_stab_1*au_kappa_wG_stab*AU_W_G_RES(-1);\n",
     "  // " + SENT + ": AU_W_G_RES now reads the EXACT AU_YEN dilution via its own new stock leg AU_B_G_RES, mirroring\n"
     "  // AU_W_G_GAP -- the P2 linear-superposition proof still holds because D_t is the SAME AU_YEN ratio in both twins.\n"
     "  [name='AU_B_G_RES']\n"
     "  AU_B_G_RES = AU_REV_RES_GAP/100 - AU_TAU_G_RES + (au_i_ss + au_tp_ss + AU_PITAR_DEV + AU_I_G_GAP)/100*AU_W_G_RES(-1)*AU_YEN(-1)/AU_YEN;\n"
     "\n"
     "  [name='AU_W_G_RES']\n"
     "  AU_W_G_RES = AU_W_G_RES(-1)*AU_YEN(-1)/AU_YEN + AU_B_G_RES;   // " + SENT + ", R101(a)\n"
     "\n"
     "  [name='AU_TAU_G_RES']\n"
     "  AU_TAU_G_RES = (1 - au_rho_stab_1)*AU_TAU_G_RES(-1)\n"
     "               + au_rho_stab_2*AU_B_G_RES\n"
     "               + au_rho_stab_1*au_kappa_wG_stab*AU_W_G_RES(-1);\n",
     1, 'AU_W_G_RES/AU_B_G_RES/AU_TAU_G_RES block'),
])

# ==================================================================================================
# E7-E17: dd_twin/blocks/fiscal.m -- e7map port, NL5_RES_OFF, E.AU_YEN + C-SEED, i_ss/tp_ss/Jss +
# the AU_PITAR_DEV=0 assert, the loop's dil/Jt/interest-leg/exact-law/resource-twin edits, dead
# dlnG/dlnIG removal, CONTROL C7, CONTROL C8, the cherrypick addition.
# ==================================================================================================
C8_BLOCK = """
% \u2b50\u2b50 CONTROL C8 (""" + SENT + """): the {tau_G, w_G} rule's companion matrix M = [a c; -a, A-c] (nl5_t0.m's
% validated form) from the COMPILED values -- max|eig| < 1 on the positive case, negative controls NC-a
% (kappa=rho2=0) and NC-b (kappa=-0.25) both > 1.
c8_D = ero; c8_A = c8_D*(1 + Jss/100);
c8_fn = @(rho1, rho2, kappa) deal((1-rho1)/(1+rho2), (rho1*kappa + rho2*(Jss/100)*c8_D)/(1+rho2), c8_D*(1+Jss/100));
c8_mods = @(a, c, Amat) sort(abs(eig([a c; -a, Amat-c])), 'descend');
[c8_a, c8_c, c8_Am] = c8_fn(r1, r2, kap);       c8_m  = c8_mods(c8_a, c8_c, c8_Am);
[c8_aa, c8_ca, c8_Aa] = c8_fn(r1, 0, 0);        c8_ma = c8_mods(c8_aa, c8_ca, c8_Aa);   % NC-a: kappa=rho2=0
[c8_ab, c8_cb, c8_Ab] = c8_fn(r1, r2, -0.25);   c8_mb = c8_mods(c8_ab, c8_cb, c8_Ab);   % NC-b: kappa=-0.25
fprintf('fiscal """ + SENT + """ CONTROL C8: positive a=%.6f c=%.6f A=%.6f max|eig|=%.4f (expect ~0.9053, <1)\\n', c8_a, c8_c, c8_Am, c8_m(1));
fprintf('  NC-a (kappa=rho2=0)  : a=%.6f c=%.6f A=%.6f max|eig|=%.4f (expect ~1.0016, >1)\\n', c8_aa, c8_ca, c8_Aa, c8_ma(1));
fprintf('  NC-b (kappa=-0.25)   : a=%.6f c=%.6f A=%.6f max|eig|=%.4f (expect ~1.0883, >1)\\n', c8_ab, c8_cb, c8_Ab, c8_mb(1));
assert(c8_m(1) < 1, 'fiscal """ + SENT + """ CONTROL C8 FAILED: the positive case is not stable (max|eig| %.6f)', c8_m(1));
assert(c8_ma(1) > 1, 'fiscal """ + SENT + """ CONTROL C8 FAILED: negative control NC-a did not fire (max|eig| %.6f)', c8_ma(1));
assert(c8_mb(1) > 1, 'fiscal """ + SENT + """ CONTROL C8 FAILED: negative control NC-b did not fire (max|eig| %.6f)', c8_mb(1));
"""

C7_BLOCK = """
% \u2b50\u2b50 CONTROL C7 (D1 liveness, """ + SENT + """): the OLD (pre-D1) debt law replayed ALONGSIDE the NEW
% one on the SAME drivers (bG/tG/rev/tCIT already built by the loop above) -- the two accumulators must
% differ by more than a rounding artefact, or the exact-dilution law is not actually being exercised.
bG_old = Z(); tG_old = Z(); wG_old = Z();
bG_old(p0) = 0; tG_old(p0) = 0; wG_old(p0) = 0;
for t = e7t0:e7t1
    c7_yg = E.AU_Y_GAP(t);
    c7_X = - pval('au_she_gx0')*((E.AU_G(t) + E.AU_IG(t))/E.AU_YER(t)/pval('au_rs0') - 1) ...
        + pval('au_alpha_bG_y')*c7_yg ...
        + iG(t)/100*(wGss + wG_old(t-1)) ...          % C7: the OLD (pre-D1) interest leg -- no dilution
        + pval('au_w_c')*E.AU_TAU_GST_GAP(t) ...
        + pval('au_w_bG_payg')*E.AU_TAU_PAYG_GAP(t) ...
        + pval('au_w_bG_cit')*tCIT(t) ...
        + rev(t)/100;
    bG_old(t) = (c7_X - (1-r1)*tG_old(t-1) + pval('au_tauG_ygap')*c7_yg - r1*kap*wG_old(t-1)) / (1 + r2);
    tG_old(t) = (1-r1)*tG_old(t-1) - pval('au_tauG_ygap')*c7_yg + r2*bG_old(t) + r1*kap*wG_old(t-1);
    wG_old(t) = ero*wG_old(t-1) + bG_old(t);           % C7: the OLD (pre-D1) erosion-only law
end
c7_diff = max(abs(wG(e7t0:e7t1) - wG_old(e7t0:e7t1)));
assert(c7_diff > 1e-6, ...
    'fiscal """ + SENT + """ CONTROL C7 FAILED: the new (exact-dilution) W_G_GAP history differs from the OLD-LAW replay by only %.3e -- D1 is not live', c7_diff);
fprintf('fiscal """ + SENT + """ CONTROL C7 (liveness): new vs OLD-LAW W_G_GAP history max|diff| = %.6e (must exceed 1e-6)\\n', c7_diff);
"""

edit('blocks/fiscal.m', [
    ("    dlnG  = log(E.AU_G(t))  - log(E.AU_G(t-1));\n"
     "    dlnIG = log(E.AU_IG(t)) - log(E.AU_IG(t-1));\n"
     "    % \u2b50 M6 STAGE 8 ITEM B:",
     "    % " + SENT + ": dlnG/dlnIG deleted here -- dead since ROW NL5-D2v (AU_B_G's spending legs moved to\n"
     "    % the exact volume-share form and stopped reading them). dlnIG had no reader anywhere in this file;\n"
     "    % dlnG was silently REASSIGNED at the B1 section below before any read in between (checked by grep).\n"
     "    % \u2b50 M6 STAGE 8 ITEM B:",
     1, 'dead dlnG/dlnIG loop lines'),
    ("    'rho_cp','au_rho_cp'; 'phi_db','au_phi_db'; 'phi_df','au_phi_df' };\n",
     "    'rho_cp','au_rho_cp'; 'phi_db','au_phi_db'; 'phi_df','au_phi_df'; ...\n"
     "    'i_ss','au_i_ss'; 'tp_ss','au_tp_ss' };   % " + SENT + ": ported early (STEP E), not just at f7map,\n"
     "    % so the SCC loop's Jt/dil read production's live values rather than fiscal.mod's placeholders\n"
     "    % (au_i_ss's own value happens to already equal its placeholder -- the 'ero trap' class of silent bug).\n",
     1, 'e7map i_ss/tp_ss'),
    ("assert(e7worst < 1e-12, 'fiscal STEP E: port failed, worst |diff| %.3e on %s', e7worst, e7worstname);\n",
     "assert(e7worst < 1e-12, 'fiscal STEP E: port failed, worst |diff| %.3e on %s', e7worst, e7worstname);\n"
     "\n"
     "% \u2b50 PROBE SWITCH NL5_RES_OFF (SPEC_NL5-D.md, for CONTROL C5 at D3's landing): on THIS row (D1, before D3\n"
     "% lands) it zeroes the CIT/royalty commodity-windfall coefficients so the resource twin carries zero\n"
     "% revenue while the exact dilution law is still live. NOT exercised by the default battery.\n"
     "if isequal(getenv('NL5_RES_OFF'), '1')\n"
     "    set_param_value('au_chi_cit_gdp', 0); set_param_value('au_chi_roy_gdp', 0);\n"
     "    fprintf('fiscal NL5_RES_OFF=1: au_chi_cit_gdp and au_chi_roy_gdp zeroed (probe switch, CONTROL C5 at D3''s landing)\\n');\n"
     "end\n",
     1, 'NL5_RES_OFF probe switch'),
    ("E.AU_YER = dbase.AU_YER.data;   % ROW NL5-D2v (R104): loaded AFTER e7ok, on the AU_DLN_C precedent -- AU_YER is not one of e7in's window-defining series\n",
     "E.AU_YER = dbase.AU_YER.data;   % ROW NL5-D2v (R104): loaded AFTER e7ok, on the AU_DLN_C precedent -- AU_YER is not one of e7in's window-defining series\n"
     "E.AU_YEN = dbase.AU_YEN.data;   % " + SENT + ": loaded AFTER e7ok, on the AU_YER precedent -- written by data/build_sector_layer.m's\n"
     "    % PRE-FISCAL layer pass (run_pilot.m step 6y), so it exists here even though that file itself runs LAST\n",
     1, 'E.AU_YEN load'),
    ("e7t0 = find(e7ok, 1, 'first'); e7t1 = find(e7ok, 1, 'last');\n",
     "e7t0 = find(e7ok, 1, 'first'); e7t1 = find(e7ok, 1, 'last');\n"
     "% " + SENT + " C-SEED: the window is NOT moved for AU_YEN. AU_YEN is finite 1993Q2..2025Q4 exactly like\n"
     "% every other e7in series, so YEN(e7t0-1) is NaN -- the seed quarter is handled inside the loop (dil=ero there).\n"
     "assert(all(isfinite(E.AU_YEN(e7t0:e7t1))), 'fiscal " + SENT + ": AU_YEN is not finite over the fiscal window');\n"
     "assert(isnan(E.AU_YEN(e7t0-1)), 'fiscal " + SENT + " C-SEED: AU_YEN now exists at e7t0-1 -- REMOVE the seed-quarter D_ss special case (a stale workaround)');\n",
     1, 'C-SEED asserts'),
    ("wFss = pval('au_w_F_ss'); wGss = pval('au_w_G_ss'); wNss = pval('au_w_N_ss');\n",
     "wFss = pval('au_w_F_ss'); wGss = pval('au_w_G_ss'); wNss = pval('au_w_N_ss');\n"
     "% " + SENT + ": i_ss/tp_ss are constants (no history), so read them once here, before the loop.\n"
     "i_ss = pval('au_i_ss'); tp_ss = pval('au_tp_ss'); Jss = i_ss + tp_ss;\n"
     "% " + SENT + ": the .m recursion's Jt/dil omit AU_PITAR_DEV (it is a VAREXO, not part of E) -- valid only\n"
     "% because it is identically zero on history. Asserted, not assumed (the ero trap's class).\n"
     "pitar_h = dbase.AU_PITAR_DEV.data; pitar_h = pitar_h(isfinite(pitar_h));\n"
     "assert(isempty(pitar_h) || max(abs(pitar_h)) < 1e-12, ...\n"
     "    'fiscal " + SENT + ": AU_PITAR_DEV is not identically zero on history -- the .m recursion''s Jt/dil must read it too');\n",
     1, 'i_ss/tp_ss/Jss + AU_PITAR_DEV assert'),
    ("    dlnIH = log(E.AU_IH(t)) - log(E.AU_IH(t-1));\n"
     "\n"
     "    % --- SCC 1: {b_G, tau_G, w_G} solved in closed form (see fiscal.mod [S7]/[S8]/[S13])\n",
     "    dlnIH = log(E.AU_IH(t)) - log(E.AU_IH(t-1));\n"
     "\n"
     "    % " + SENT + ": the ACTUAL nominal-GDP dilution (not the SS erosion factor) and the ACTUAL (not\n"
     "    % SS-target) short rate driving the interest leg -- both read at their own dates.\n"
     "    if t == e7t0, dil = ero; else, dil = E.AU_YEN(t-1)/E.AU_YEN(t); end   % D_ss at the seed quarter only (C-SEED)\n"
     "    Jt = Jss + iG(t);\n"
     "\n"
     "    % --- SCC 1: {b_G, tau_G, w_G} solved in closed form (see fiscal.mod [S7]/[S8]/[S13])\n",
     1, 'loop dil/Jt'),
    ("        + iG(t)/100*(wGss + wG(t-1)) ...\n",
     "        + Jt/100*(wGss + wG(t-1))*dil - Jss/100*wGss*ero ...   % " + SENT + ": exact dilution, SS path subtracted\n",
     1, 'interest leg in X'),
    ("    wG(t) = ero*wG(t-1) + bG(t);\n",
     "    wG(t) = (wGss + wG(t-1))*dil - wGss*ero + bG(t);   % " + SENT + ": exact AU_YEN dilution, SS path subtracted\n",
     1, 'wG(t) exact law'),
    ("    % --- SCC 2: {tau_G_res, w_G_res}, same closed form on the resource-only twins\n"
     "    tGr(t) = ((1-r1)*tGr(t-1) + r2*rev(t)/100 + r1*kap*wGr(t-1)) / (1 + r2);\n"
     "    wGr(t) = ero*wGr(t-1) - tGr(t) + rev(t)/100;\n",
     "    % --- SCC 2: {tau_G_res, w_G_res}, same closed form on the resource-only twins -- " + SENT + ":\n"
     "    % Xr replaces rev(t)/100 alone with the interest leg AU_B_G_RES now carries (exact AU_YEN dilution,\n"
     "    % same dil/Jt as SCC 1, so the P2 linear-superposition proof still holds: D_t is identical).\n"
     "    Xr = rev(t)/100 + Jt/100*wGr(t-1)*dil;\n"
     "    tGr(t) = ((1-r1)*tGr(t-1) + r2*Xr + r1*kap*wGr(t-1)) / (1 + r2);\n"
     "    bGr(t) = Xr - tGr(t);   % " + SENT + ": AU_B_G_RES's own history (was implicit; now cherrypicked)\n"
     "    wGr(t) = wGr(t-1)*dil + bGr(t);\n",
     1, 'SCC2 resource twin Xr/bGr'),
    ("wGr=Z(); tGr=Z(); trH=Z(); bROW=Z(); rev=Z(); gdr=Z(); tCIT=Z(); cp=Z();\n",
     "wGr=Z(); tGr=Z(); bGr=Z(); trH=Z(); bROW=Z(); rev=Z(); gdr=Z(); tCIT=Z(); cp=Z();   % " + SENT + ": bGr added\n",
     1, 'Z() bGr'),
    ("         'wGr','tGr','trH','bROW','rev','gdr','tCIT','cp','yfF','yfG','yfH','yfN'}\n",
     "         'wGr','tGr','bGr','trH','bROW','rev','gdr','tCIT','cp','yfF','yfG','yfH','yfN'}   % " + SENT + ": bGr added\n",
     1, 'p0 seed loop bGr'),
    ("    yfN(t) = iN(t)*wNss - tN(t);\nend\n\n% \u2b50 LADDER ROW 2.4b (2026-09-03) CONTROL C2c:",
     "    yfN(t) = iN(t)*wNss - tN(t);\nend\n" + C7_BLOCK + "\n% \u2b50 LADDER ROW 2.4b (2026-09-03) CONTROL C2c:",
     1, 'CONTROL C7 insertion'),
    ("     'accounts are inert; this is a failed port, not a clean one.'], e7_bG_std);\n"
     "e7_win = sprintf('%s..%s', char(dbase.dates(e7t0)), char(dbase.dates(e7t1)));\n",
     "     'accounts are inert; this is a failed port, not a clean one.'], e7_bG_std);\n"
     + C8_BLOCK +
     "e7_win = sprintf('%s..%s', char(dbase.dates(e7t0)), char(dbase.dates(e7t1)));\n",
     1, 'CONTROL C8 insertion'),
    ("           'AU_W_G_RES',wGr; 'AU_TAU_G_RES',tGr; 'AU_TR_H_FISC',trH; 'AU_B_ROW',bROW; ...\n",
     "           'AU_B_G_RES',bGr; 'AU_W_G_RES',wGr; 'AU_TAU_G_RES',tGr; 'AU_TR_H_FISC',trH; 'AU_B_ROW',bROW; ...   % "
     + SENT + ": AU_B_G_RES added\n",
     1, 'e7names AU_B_G_RES'),
    ("     'AU_W_G_RES', 'AU_TAU_G_RES', 'AU_TR_H_FISC', 'AU_B_ROW', ...\n",
     "     'AU_B_G_RES', 'AU_W_G_RES', 'AU_TAU_G_RES', 'AU_TR_H_FISC', 'AU_B_ROW', ...   % " + SENT + " (RULE 15)\n",
     1, 'cherrypick AU_B_G_RES'),
])

# ==================================================================================================
# E18: dd_twin/run_pilot.m -- the pre-fiscal layer pass (a SECOND, isolated build_sector_layer.m run,
# before fiscal), and the DD_TWIN_LAYER_PASS env var that gates C-SHE inside that file.
# ==================================================================================================
edit('run_pilot.m', [
    ("    fprintf('=== PILOT step 7g: fiscal block (\u00a71.-75, the last \u00a74 block) ===\\n');\n",
     "    fprintf('=== PILOT step 6y: pre-fiscal layer pass (" + SENT + ": AU_YEN/AU_SHE_G/AU_SHE_IG/AU_GOS_M/AU_VN_M\\n"
     "             must exist before fiscal reads AU_YEN; run_isolated keeps its locals off this script''s workspace) ===\\n');\n"
     "    setenv('DD_TWIN_LAYER_PASS', 'pre');\n"
     "    run_isolated(fullfile(root, 'data', 'build_sector_layer.m'));\n"
     "\n"
     "    fprintf('=== PILOT step 7g: fiscal block (\u00a71.-75, the last \u00a74 block) ===\\n');\n",
     1, 'pre-fiscal layer pass call'),
    ("    run(fullfile(root, 'data', 'build_sector_layer.m'));\n",
     "    setenv('DD_TWIN_LAYER_PASS', 'final');\n"
     "    run(fullfile(root, 'data', 'build_sector_layer.m'));\n",
     1, 'final pass env var'),
])

# ==================================================================================================
# E19: dd_twin/data/run_isolated.m -- NEW FILE, a 3-line function wrapper. build_sector_layer.m
# computes its own `here`/`root` from mfilename('fullpath') (CWD-independent) but does not `clear`
# its dozens of short generic locals (n, g, m, k, q, x, i, ...) at entry; run_pilot.m and every block
# it chains to SHARE one script workspace (script-calls-script), so a bare run() of the pre-fiscal
# pass would spill those names into it. A function workspace is isolated from its caller's.
# ==================================================================================================
RUN_ISOLATED = R / 'run_isolated.m'   # dd_twin root: on the pilot's path (run_pilot.m:99), like pval.m; data/ is NOT on the path
if RUN_ISOLATED.exists():
    sys.exit('apply_NL5D1: run_isolated.m already exists')
RUN_ISOLATED_TEXT = """function run_isolated(script_path)
% run_isolated -- """ + SENT + """: run a script in ITS OWN function workspace, so its locals do not
% leak into the caller's shared script workspace (run_pilot.m chains every block via a bare script
% call, so they all share ONE workspace; build_sector_layer.m's short generic names -- n, g, m, k,
% q, x, i, ... -- would otherwise collide with a sibling block's own locals on the PRE-FISCAL pass,
% which now runs it a second time, before fiscal, where it never ran before this row).
run(script_path);
end
"""
RUN_ISOLATED.write_text(RUN_ISOLATED_TEXT)
print('apply_NL5D1: wrote run_isolated.m (dd_twin root)')

# ==================================================================================================
# E20-E23: dd_twin/data/build_sector_layer.m -- the AU_Q_NMK_L placeholder branch (PRE-pass has no
# fiscal-written series yet), CONTROL C3 (the layer lockstep), gating CONTROL C-SHE to the FINAL pass
# only. CONTROL C-A3-3 is left UNGATED (its inputs do not depend on fiscal's state -- verified above).
# ==================================================================================================
C3_BLOCK = """
% \u2b50\u2b50 CONTROL C3 (""" + SENT + """, the layer lockstep): the PRE-FISCAL pass (run_pilot.m step 6y) and the
% FINAL pass (step 6z, after fiscal) must compute an IDENTICAL layer -- the five series this row's
% pre-pass exists to provide, and the two identities parameter files this pass writes whole (above).
dd_pass = getenv('DD_TWIN_LAYER_PASS');
c3_sidecar = fullfile(here, 'nl5_prepass_layer.mat');
c3_series = {'AU_YEN','AU_SHE_G','AU_SHE_IG','AU_GOS_M','AU_VN_M'};
if strcmp(dd_pass, 'pre')
    c3_vals = struct();
    for c3_k = 1:numel(c3_series), c3_vals.(c3_series{c3_k}) = dbase.(c3_series{c3_k}).data; end
    c3_hash_params = dd_sha1(fullfile(idd, 'parameters.inc'));
    c3_hash_pvals  = dd_sha1(fullfile(idd, 'parameter-values.inc'));
    save(c3_sidecar, 'c3_vals', 'c3_hash_params', 'c3_hash_pvals');
    fprintf('build_sector_layer C3 (""" + SENT + """): PRE-FISCAL PASS -- saved %s\\n', c3_sidecar);
elseif strcmp(dd_pass, 'final')
    assert(isfile(c3_sidecar), 'build_sector_layer C3: the PRE-FISCAL PASS sidecar is missing at the FINAL pass');
    c3_pre = load(c3_sidecar);
    for c3_k = 1:numel(c3_series)
        c3_nm = c3_series{c3_k}; c3_a = c3_pre.c3_vals.(c3_nm); c3_b = dbase.(c3_nm).data;
        assert(isequal(isfinite(c3_a), isfinite(c3_b)), ...
            'build_sector_layer C3: %s NaN pattern differs between the pre-fiscal and final layer passes', c3_nm);
        c3_ok = isfinite(c3_a); c3_scale = max(1, max(abs(c3_a(c3_ok))));
        assert(max(abs(c3_a(c3_ok) - c3_b(c3_ok))) <= 1e-12*c3_scale, ...
            'build_sector_layer C3: %s differs between the pre-fiscal and final layer passes by more than 1e-12*scale', c3_nm);
    end
    assert(strcmp(dd_sha1(fullfile(idd, 'parameters.inc')), c3_pre.c3_hash_params), ...
        'build_sector_layer C3: identities parameters.inc hash differs between the pre-fiscal and final layer passes');
    assert(strcmp(dd_sha1(fullfile(idd, 'parameter-values.inc')), c3_pre.c3_hash_pvals), ...
        'build_sector_layer C3: identities parameter-values.inc hash differs between the pre-fiscal and final layer passes');
    c3_qadj = dbase.AU_QADJ_NMK.data; c3_qadj_ok = isfinite(c3_qadj);
    assert(max(abs(c3_qadj(c3_qadj_ok))) > 1e-8, ...
        'build_sector_layer C3: AU_QADJ_NMK looks like the PRE-FISCAL placeholder (max|x| too small) -- the FINAL pass must see the real AU_Q_NMK_L');
    delete(c3_sidecar);
    fprintf('build_sector_layer C3 (""" + SENT + """): FINAL PASS -- five series + two identities-file hashes match the pre-fiscal pass; AU_QADJ_NMK placeholder did not survive (max|x| %.4e); sidecar deleted\\n', max(abs(c3_qadj(c3_qadj_ok))));
else
    fprintf('build_sector_layer C3: skipped (standalone)\\n');
end
"""
edit('data/build_sector_layer.m', [
    ("lawNMK = g('AU_Q_NMK_L');\n",
     "if any(strcmp(dbase.name, 'AU_Q_NMK_L')), lawNMK = g('AU_Q_NMK_L'); else, lawNMK = log(QNMK); "
     "fprintf('build_sector_layer: PRE-FISCAL PASS (" + SENT + ") -- AU_QADJ_NMK placeholder, the final pass overwrites\\n'); end   % "
     + SENT + ": AU_Q_NMK_L is fiscal's OWN compiled output, absent on the cold pre-fiscal-pass dbase\n",
     1, 'AU_Q_NMK_L placeholder branch'),
    ("% \u2b50\u2b50 CONTROL C-SHE (ROW NL5-D2v, R104): fiscal.m's au_she_gx0 is a launch-time DERIVATION duplicating\n"
     "% THIS file's own STAGE M2 nominal identity (fiscal runs BEFORE this file, so it cannot read AU_SHE_G/AU_SHE_IG\n"
     "% directly). Recompute fiscal's OWN e7t1 here from the SAME e7in list and lag rule (SPEC_NL5-D.md C2) -- this\n"
     "% file has no access to fiscal.m's workspace -- and assert the two independent computations agree to 1e-10.\n"
     "c_she_ein = {'AU_I10Y_GAP','AU_Y_GAP','AU_TAU_GST_GAP','AU_TAU_PAYG_GAP','AU_PCOM_L','AU_HH_COR','AU_IB','AU_IH','AU_G','AU_IG'};\n"
     "c_she_ok = true(n, 1);\n"
     "for c_she_k = 1:numel(c_she_ein), c_she_ok = c_she_ok & isfinite(g(c_she_ein{c_she_k})); end\n"
     "c_she_ok(2:end) = c_she_ok(2:end) & c_she_ok(1:end-1); c_she_ok(1) = false;\n"
     "c_she_t1 = find(c_she_ok, 1, 'last');\n"
     "assert(~isempty(c_she_t1), 'build_sector_layer C-SHE: no finite fiscal window recomputed');\n"
     "c_she_fis = regexp(fileread(fullfile(root, 'simulation', 'estimation', 'fiscal', 'parameter-values.inc')), 'au_she_gx0 = ([-+0-9.eE]+);', 'tokens', 'once');\n"
     "assert(~isempty(c_she_fis), 'build_sector_layer C-SHE: au_she_gx0 not found in the fiscal block''s parameter-values.inc');\n"
     "c_she_val = str2double(c_she_fis{1});\n"
     "c_she_id = dbase.AU_SHE_G.data(c_she_t1) + dbase.AU_SHE_IG.data(c_she_t1);\n"
     "assert(abs(c_she_val - c_she_id) < 1e-10, ...\n"
     "    'build_sector_layer C-SHE (ROW NL5-D2v): fiscal.m''s au_she_gx0 (%.12f) does not equal (AU_SHE_G+AU_SHE_IG) at its own e7t1 (%s, %.12f)', ...\n"
     "    c_she_val, char(dbase.dates(c_she_t1)), c_she_id);\n"
     "fprintf('build_sector_layer C-SHE (ROW NL5-D2v): au_she_gx0 %.12f == SHE_G+SHE_IG(%s) %.12f (diff %.3e)\\n', c_she_val, char(dbase.dates(c_she_t1)), c_she_id, abs(c_she_val-c_she_id));\n",
     "% \u2b50\u2b50 CONTROL C-SHE (ROW NL5-D2v, R104), GATED to the FINAL pass (" + SENT + "): at PRE-pass time fiscal's\n"
     "% parameter-values.inc still holds the PREVIOUS pilot run's au_she_gx0 (or a placeholder on a cold checkout) --\n"
     "% fiscal has not run YET this pilot, so the lockstep would fail on every pre-pass rather than test anything.\n"
     "if ~strcmp(getenv('DD_TWIN_LAYER_PASS'), 'pre')\n"
     "c_she_ein = {'AU_I10Y_GAP','AU_Y_GAP','AU_TAU_GST_GAP','AU_TAU_PAYG_GAP','AU_PCOM_L','AU_HH_COR','AU_IB','AU_IH','AU_G','AU_IG'};\n"
     "c_she_ok = true(n, 1);\n"
     "for c_she_k = 1:numel(c_she_ein), c_she_ok = c_she_ok & isfinite(g(c_she_ein{c_she_k})); end\n"
     "c_she_ok(2:end) = c_she_ok(2:end) & c_she_ok(1:end-1); c_she_ok(1) = false;\n"
     "c_she_t1 = find(c_she_ok, 1, 'last');\n"
     "assert(~isempty(c_she_t1), 'build_sector_layer C-SHE: no finite fiscal window recomputed');\n"
     "c_she_fis = regexp(fileread(fullfile(root, 'simulation', 'estimation', 'fiscal', 'parameter-values.inc')), 'au_she_gx0 = ([-+0-9.eE]+);', 'tokens', 'once');\n"
     "assert(~isempty(c_she_fis), 'build_sector_layer C-SHE: au_she_gx0 not found in the fiscal block''s parameter-values.inc');\n"
     "c_she_val = str2double(c_she_fis{1});\n"
     "c_she_id = dbase.AU_SHE_G.data(c_she_t1) + dbase.AU_SHE_IG.data(c_she_t1);\n"
     "assert(abs(c_she_val - c_she_id) < 1e-10, ...\n"
     "    'build_sector_layer C-SHE (ROW NL5-D2v): fiscal.m''s au_she_gx0 (%.12f) does not equal (AU_SHE_G+AU_SHE_IG) at its own e7t1 (%s, %.12f)', ...\n"
     "    c_she_val, char(dbase.dates(c_she_t1)), c_she_id);\n"
     "fprintf('build_sector_layer C-SHE (ROW NL5-D2v): au_she_gx0 %.12f == SHE_G+SHE_IG(%s) %.12f (diff %.3e)\\n', c_she_val, char(dbase.dates(c_she_t1)), c_she_id, abs(c_she_val-c_she_id));\n"
     "else\n"
     "fprintf('build_sector_layer C-SHE: skipped on the PRE-FISCAL PASS (" + SENT + ") -- fiscal has not run yet this pilot, so parameter-values.inc is stale\\n');\n"
     "end\n",
     1, 'C-SHE gated to final pass'),
    ("dbase.save(fullfile(here, 'dbase_updated'), 'mat');\n",
     C3_BLOCK + "dbase.save(fullfile(here, 'dbase_updated'), 'mat');\n",
     1, 'CONTROL C3 insertion before dbase.save'),
    ("function v = local_col(x, tf, loc, n)\nv = nan(n, 1); v(tf) = double(x(loc(tf)));\nend\n",
     "function v = local_col(x, tf, loc, n)\nv = nan(n, 1); v(tf) = double(x(loc(tf)));\nend\n"
     "\n"
     "function h = dd_sha1(path)   % " + SENT + ": the twin_baseline.m / unconditional_close.m MessageDigest idiom, SHA-1\n"
     "fid = fopen(path, 'rb'); bytes = fread(fid, Inf, '*uint8'); fclose(fid);\n"
     "md = java.security.MessageDigest.getInstance('SHA-1'); md.update(bytes);\n"
     "h = sprintf('%02x', typecast(md.digest(), 'uint8'));\n"
     "end\n",
     1, 'dd_sha1 helper function'),
])

print('apply_NL5D1: done')
print('apply_NL5D1: NOT BUILT HERE: D3 (resource revenue on AU_GOS_M/AU_VN_M) and CONTROL C5 (the netting')
print('  check that exercises NL5_RES_OFF) -- both wait on D3''s own row. Order: D2v -> mini -> D1 (this row,')
print('  with the layer pass) -> mini -> D3 -> mini -> the NL5 battery.')
