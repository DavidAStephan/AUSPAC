#!/usr/bin/env python3
"""apply_NL5D3.py -- ROW NL5-D3: EXACT resource revenue (specs/SPEC_NL5-D.md, precedence: the
R104 section at the END [D2 landed in VOLUMES as D2v; D1 landed the exact AU_YEN debt dilution
plus the pre-fiscal layer pass], then REVISION 1 and the two verifier-read notes after it [the
FOUR dead declarations -- AU_PCOM_L's varexo, au_chi_cit_gdp, au_chi_roy_gdp, au_pcom_norm -- all
removed from fiscal.mod; fiscal.m's THREE pval('au_pcom_norm') readers become a fiscal.m LOCAL
(e7_norm) plus a LOCKSTEP against financial.mod's OWN au_pcom_norm copy; the D3 royalty seed
quarter takes the contemporaneous GOS/VN ratio at t == e7t0, mirroring AU_YEN's C-SEED; NL5_RES_OFF
now zeroes au_chi_cit_gos/au_chi_roy_vn, not D1's au_chi_cit_gdp/au_chi_roy_gdp], then original SS1
D3 text).

AU_REV_RES_GAP's law moves off the raw commodity price (AU_PCOM_L, de-meaned by the DECLARED
NORMALISATION au_pcom_norm) onto mining's own EXACT nominal aggregates: au_chi_cit_gos*100*
(AU_GOS_M/AU_YEN - au_gosm_y0) [CIT on profits] + au_chi_roy_vn*100*(AU_VN_M(-1)/AU_YEN(-1) -
au_vnm_y0) [royalties, ad valorem, one-quarter lag as before]. The four new parameters are all
DERIVED at fiscal.m's launch date e7t1 (unit price pass-through, DISCLOSED): s_vn0 = VN_M(e7t1)/
AU_YEN(e7t1); chi' = production's chi_cit_gdp / chi_roy_gdp (READ, never ported into a auspac
parameter -- the two e7map rows that fed them are DELETED) divided by s_vn0; au_gosm_y0 and
au_vnm_y0 are set so REV_new(e7t1) == REV_old(e7t1) EXACTLY (CONTROL C4, <= 1e-12).

Four names go dead and are REMOVED, not zeroed (REVISION 1's verifier-read correction): fiscal.mod's
AU_PCOM_L varexo declaration, au_chi_cit_gdp, au_chi_roy_gdp and au_pcom_norm (all four: declaration,
placeholder and every equation reader -- Check X S2 must stay 0). AU_PCOM_L stays in fiscal.m's e7in
and f7in lists (data reads, off the raw dbase -- unaffected). fiscal.m keeps computing mean(AU_PCOM_L)
as a LOCAL e7_norm (used only to derive au_gosm_y0/au_vnm_y0 above) and asserts it lockstep-equals
financial.mod's OWN au_pcom_norm parameter (parsed from financial's own parameter-values.inc, which
runs at pilot step 7c-ii, before fiscal at 7g).

The NL5_RES_OFF probe switch (built at D1's landing, for CONTROL C5's exact-netting check) is MOVED
in this same edit: it used to zero au_chi_cit_gdp/au_chi_roy_gdp immediately after the e7map port
(before those names existed as an issue); now it zeroes au_chi_cit_gos/au_chi_roy_vn, and MUST run
AFTER those are derived and landed (else the derivation's own set_param_value would silently
overwrite the zero) -- so the switch moves down to immediately after CONTROL C4 (D3), before the
SCC loop that first reads them.

Controls implemented (fiscal.m): C4 (D3): REV_new(e7t1) - REV_old(e7t1) <= 1e-12, s_vn0 in
(0.02, 0.40); the D3 royalty seed quarter (contemporaneous VN_M/AU_YEN at t == e7t0 only, the same
class of workaround as D1's C-SEED, disclosed inline); the financial-lockstep assert on au_pcom_norm.
CONTROL C5 (the full netting check, NL5_RES_OFF exercised) and CONTROL C12 (D3 liveness, eps_s peak
|REV_RES| > 1e-4 pp) are NOT built here -- both are simulation-time checks against the compiled
model and wait on the NL5 battery / research/model_build/programmes/nonlinear_scope_2026-09-26/nl5_d3_controls.m.

No new equation NAME is introduced (AU_REV_RES_GAP already sits in fiscal.m's cherrypick list from
STEP E) -- only its RHS and its four feeding parameters change, so the cherrypick list is untouched.

Usage: python3 apply_NL5D3.py [--root <auspac dir>]"""
import pathlib, sys
R = pathlib.Path(__file__).resolve().parents[2] / 'auspac'
if '--root' in sys.argv: R = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]).resolve()
SENT = 'ROW NL5-D3'
def edit(rel, pairs):
    p = R / rel; t = p.read_text()
    if SENT in t: sys.exit(f'apply_NL5D3: {rel} already carries the sentinel')
    for old, new, n_exp, what in pairs:
        n = t.count(old)
        if n != n_exp: sys.exit(f'apply_NL5D3: {rel}: anchor for {what} found {n} times, expected {n_exp}')
        t = t.replace(old, new)
    p.write_text(t); print(f'apply_NL5D3: edited {rel} ({len(pairs)} anchors)')

# ==================================================================================================
# E1-E7: auspac/blocks/fiscal.mod -- AU_GOS_M/AU_VN_M foreign reads, the four dead-name removals
# (AU_PCOM_L varexo, au_chi_cit_gdp, au_chi_roy_gdp, au_pcom_norm) paired with the four new
# parameter declarations/placeholders, and the REV_RES_GAP law itself.
# ==================================================================================================
edit('blocks/fiscal.mod', [
    # ---- E1: AU_GOS_M/AU_VN_M foreign reads, same PRE-FISCAL layer-pass precedent as AU_YEN ----
    ("AU_YEN                 // ROW NL5-D1: nominal GDP, foreign read -- written by data/build_sector_layer.m's PRE-FISCAL layer pass (run_pilot.m\n"
     "                       // step 6y), so it exists here even though that file itself always ran LAST until this row\n"
     "AU_Q_NMK_DEM_L         // ROW NL2-A3: the EXACT level of the non-market IO-content sum (supply.mod); supersedes the ported ln_Q_nmk_dem framing\n",
     "AU_YEN                 // ROW NL5-D1: nominal GDP, foreign read -- written by data/build_sector_layer.m's PRE-FISCAL layer pass (run_pilot.m\n"
     "                       // step 6y), so it exists here even though that file itself always ran LAST until this row\n"
     "AU_GOS_M               // " + SENT + ": mining GOS (data/build_sector_layer.m), foreign read -- same PRE-FISCAL layer pass\n"
     "                       // precedent as AU_YEN above\n"
     "AU_VN_M                // " + SENT + ": mining value added (data/build_sector_layer.m), foreign read -- ditto\n"
     "AU_Q_NMK_DEM_L         // ROW NL2-A3: the EXACT level of the non-market IO-content sum (supply.mod); supersedes the ported ln_Q_nmk_dem framing\n",
     1, 'AU_GOS_M/AU_VN_M foreign reads'),
    # ---- E2: delete the AU_PCOM_L varexo declaration (dead: no equation reads it after E7 below) ----
    ("AU_NSUP_L\nAU_PCOM_L\nAU_HH_COR\n",
     "AU_NSUP_L\n"
     "// AU_PCOM_L varexo declaration REMOVED here -- " + SENT + " (REVISION 1): no equation in this file reads\n"
     "// AU_PCOM_L any more (AU_REV_RES_GAP moves to AU_GOS_M/AU_VN_M below). fiscal.m keeps reading the RAW\n"
     "// dbase series directly (e7in/f7in, unaffected -- that is a data read, not a model-equation read).\n"
     "AU_HH_COR\n",
     1, 'AU_PCOM_L varexo removal'),
    # ---- E3: mark the STEP E parameter-block prose superseded (au_pcom_norm no longer declared here) ----
    ("// to 1e-12, never typed. au_pcom_norm is the one DECLARED NORMALISATION (see [S16]).\n",
     "// to 1e-12, never typed. [superseded " + SENT + ": au_pcom_norm is REMOVED from this file --\n"
     "// see [S16], now superseded -- and is a fiscal.m LOCAL only, lockstepped against financial.mod's own copy.]\n",
     1, 'STEP E parameter-block prose supersession'),
    # ---- E4: parameter declarations -- remove au_chi_cit_gdp/au_chi_roy_gdp/au_pcom_norm, add the four new ones ----
    ("au_chi_cit_gdp au_chi_roy_gdp au_rho_tau_CIT au_cit_ygap\n"
     "au_rho_cp au_phi_db au_phi_df au_pcom_norm\n",
     "au_rho_tau_CIT au_cit_ygap\n"
     "au_rho_cp au_phi_db au_phi_df\n"
     "au_chi_cit_gos au_chi_roy_vn au_gosm_y0 au_vnm_y0   // " + SENT + ": exact resource-revenue coefficients\n"
     "  // (chi' = production's chi/s_vn0, unit price pass-through DISCLOSED) and launch constants (GOS_M/VN_M\n"
     "  // over AU_YEN at e7t1), set by fiscal.m; DERIVED, never typed. au_chi_cit_gdp, au_chi_roy_gdp and\n"
     "  // au_pcom_norm are REMOVED (REVISION 1): no equation reads them after this row.\n",
     1, 'parameter declarations: remove three, add four'),
    # ---- E5: placeholders -- remove au_chi_cit_gdp/au_chi_roy_gdp values, add the four new placeholders ----
    ("au_chi_cit_gdp = 0.011; au_chi_roy_gdp = 0.009; au_rho_tau_CIT = 0.94; au_cit_ygap = 0.05;\n",
     "au_rho_tau_CIT = 0.94; au_cit_ygap = 0.05;\n"
     "au_chi_cit_gos = 0.0; au_chi_roy_vn = 0.0; au_gosm_y0 = 0.0; au_vnm_y0 = 0.0;   // " + SENT + ": DECLARED\n"
     "  // NORMALISATION placeholders, set by fiscal.m; DERIVED, never typed.\n",
     1, 'placeholders: remove two, add four'),
    # ---- E6: delete the au_pcom_norm placeholder line entirely (REVISION 1: declaration removed) ----
    ("au_pcom_norm = 0.0;   // DECLARED NORMALISATION, set by fiscal.m from the data. See [S16].\n",
     "// au_pcom_norm placeholder REMOVED here -- " + SENT + " (REVISION 1): the parameter no longer exists in\n"
     "// this file. fiscal.m keeps a LOCAL e7_norm (mean(AU_PCOM_L)) for the D3 launch-constant derivation\n"
     "// only, lockstepped against financial.mod's OWN au_pcom_norm copy (see [S16], now superseded).\n",
     1, 'au_pcom_norm placeholder removal'),
    # ---- E7: the [S16] prose block + the REV_RES_GAP law itself ----
    ("  // [S16] RESOURCE-FISCAL FLOW (au_pac.mod:2951), pp of GDP.\n"
     "  // ⛔⛔ THE ONE PLACE A NAME MATCH WOULD HAVE BEEN WRONG. Production's pcom_level has\n"
     "  // SS = 0 (au_pac.mod:3770) — a de-drifted real price. The auspac's AU_PCOM_L is\n"
     "  // log(pcom) RAW (build_dbase.m:153), a level whose mean is of order +4.5. Reading it\n"
     "  // directly would inject 100*4.5 = 450 pp of GDP into AU_REV_RES_GAP and thence into\n"
     "  // AU_B_G. ⭑ au_pcom_norm is a DECLARED NORMALISATION carrying that mean — the\n"
     "  // au_fisc_tar_const / au_ig_tar_const idiom this block already uses twice — set by\n"
     "  // fiscal.m from the data, never typed. x100 is the FRACTION->PERCENT bridge, the same\n"
     "  // one financial.mod's au_s_tot carries on the same series.\n"
     "  [name='AU_REV_RES_GAP']\n"
     "  AU_REV_RES_GAP = au_chi_cit_gdp*100*(AU_PCOM_L - au_pcom_norm)\n"
     "                 + au_chi_roy_gdp*100*(AU_PCOM_L(-1) - au_pcom_norm);\n",
     "  // [S16] RESOURCE-FISCAL FLOW (au_pac.mod:2951), pp of GDP. [superseded " + SENT + ": REV_RES reads\n"
     "  // AU_GOS_M/AU_VN_M; au_pcom_norm is a fiscal.m local -- see below.]\n"
     "  // ⛔⛔ [superseded " + SENT + "] THE ONE PLACE A NAME MATCH WOULD HAVE BEEN WRONG. Production's\n"
     "  // pcom_level has SS = 0 (au_pac.mod:3770) — a de-drifted real price. The auspac's AU_PCOM_L is\n"
     "  // log(pcom) RAW (build_dbase.m:153), a level whose mean is of order +4.5. [This drove the OLD\n"
     "  // law below; au_pcom_norm no longer exists as a parameter of THIS file -- see fiscal.m.]\n"
     "  // " + SENT + " (R104 tail, exact resource revenue): CIT is on mining's PROFITS (AU_GOS_M, gross\n"
     "  // operating surplus) and royalties are AD VALOREM on VALUE ADDED (AU_VN_M), both normalised by\n"
     "  // nominal GDP (AU_YEN) rather than read off the raw commodity price. chi' = production's own\n"
     "  // chi_cit_gdp/chi_roy_gdp divided by s_vn0 = VN_M(e7t1)/AU_YEN(e7t1) -- UNIT PRICE PASS-THROUGH,\n"
     "  // DISCLOSED. au_gosm_y0/au_vnm_y0 are launch constants set so REV_new(e7t1) == REV_old(e7t1)\n"
     "  // EXACTLY (CONTROL C4). x100 is the FRACTION->PERCENT bridge, visible, the same one the old law\n"
     "  // and financial.mod's au_s_tot both carry.\n"
     "  [name='AU_REV_RES_GAP']\n"
     "  AU_REV_RES_GAP = au_chi_cit_gos*100*(AU_GOS_M/AU_YEN - au_gosm_y0)\n"
     "                 + au_chi_roy_vn*100*(AU_VN_M(-1)/AU_YEN(-1) - au_vnm_y0);   // " + SENT + ": x100 FRACTION->PERCENT, visible\n",
     1, 'REV_RES_GAP law and its prose'),
])

# ==================================================================================================
# E8-E14: auspac/blocks/fiscal.m -- e7map deletion, chi_cit0/chi_roy0 READ (replacing the D1-era
# NL5_RES_OFF zeroing at that location), the au_pcom_norm->e7_norm local + financial lockstep, the
# E.AU_GOS_M/E.AU_VN_M loads + finiteness asserts, the D3 launch-constant derivation + CONTROL C4 +
# the RELOCATED NL5_RES_OFF (D3 form), the rev(t) loop's GOS_M/VN_M form with the royalty seed
# quarter, the report-line au_pcom_norm->e7_norm substitution, and the four new DERIVED report lines.
# ==================================================================================================
D3_LAUNCH_BLOCK = """
% ⭐⭐⭐ ROW NL5-D3 (R104 tail, exact resource revenue): chi' = production's chi_cit_gdp/chi_roy_gdp
% (chi_cit0/chi_roy0, READ above) divided by s_vn0 = VN_M(e7t1)/AU_YEN(e7t1) -- UNIT PRICE PASS-THROUGH,
% DISCLOSED. au_gosm_y0/au_vnm_y0 are launch constants set so REV_new(e7t1) == REV_old(e7t1) EXACTLY
% (CONTROL C4) -- e7t1 is the SAME launch date as D2v's au_rs0/au_she_gx0 above.
E.AU_GOS_M = dbase.AU_GOS_M.data;   % ROW NL5-D3: loaded AFTER e7ok, on the AU_YEN precedent -- written by
    % data/build_sector_layer.m's PRE-FISCAL layer pass (run_pilot.m step 6y)
E.AU_VN_M  = dbase.AU_VN_M.data;    % ROW NL5-D3: ditto
assert(all(isfinite(E.AU_GOS_M(e7t0:e7t1))), 'fiscal ROW NL5-D3: AU_GOS_M is not finite over the fiscal window');
assert(all(isfinite(E.AU_VN_M(e7t0:e7t1))),  'fiscal ROW NL5-D3: AU_VN_M is not finite over the fiscal window');
d3_s_vn0 = E.AU_VN_M(e7t1) / E.AU_YEN(e7t1);
assert(d3_s_vn0 > 0.02 && d3_s_vn0 < 0.40, 'fiscal ROW NL5-D3 (C4): s_vn0 %.6f outside (0.02,0.40)', d3_s_vn0);
au_chi_cit_gos = chi_cit0 / d3_s_vn0;
au_chi_roy_vn  = chi_roy0 / d3_s_vn0;
au_gosm_y0 = E.AU_GOS_M(e7t1)/E.AU_YEN(e7t1)     - d3_s_vn0*(E.AU_PCOM_L(e7t1)   - e7_norm);
au_vnm_y0  = E.AU_VN_M(e7t1-1)/E.AU_YEN(e7t1-1)  - d3_s_vn0*(E.AU_PCOM_L(e7t1-1) - e7_norm);
set_param_value('au_chi_cit_gos', au_chi_cit_gos); set_param_value('au_chi_roy_vn', au_chi_roy_vn);
set_param_value('au_gosm_y0', au_gosm_y0);         set_param_value('au_vnm_y0', au_vnm_y0);
assert(abs(pval('au_chi_cit_gos') - au_chi_cit_gos) < 1e-12, 'fiscal ROW NL5-D3: au_chi_cit_gos did not land');
assert(abs(pval('au_chi_roy_vn') - au_chi_roy_vn) < 1e-12, 'fiscal ROW NL5-D3: au_chi_roy_vn did not land');
assert(abs(pval('au_gosm_y0') - au_gosm_y0) < 1e-12, 'fiscal ROW NL5-D3: au_gosm_y0 did not land');
assert(abs(pval('au_vnm_y0') - au_vnm_y0) < 1e-12, 'fiscal ROW NL5-D3: au_vnm_y0 did not land');
% CONTROL C4 (D3): REV_new(e7t1) == REV_old(e7t1) to 1e-12, using chi_cit0/chi_roy0 (production's OWN
% values -- the OLD law's au_chi_cit_gdp/au_chi_roy_gdp auspac parameters no longer exist to read).
d3_rev_old_T = chi_cit0*100*(E.AU_PCOM_L(e7t1) - e7_norm) + chi_roy0*100*(E.AU_PCOM_L(e7t1-1) - e7_norm);
d3_rev_new_T = au_chi_cit_gos*100*(E.AU_GOS_M(e7t1)/E.AU_YEN(e7t1) - au_gosm_y0) ...
             + au_chi_roy_vn*100*(E.AU_VN_M(e7t1-1)/E.AU_YEN(e7t1-1) - au_vnm_y0);
assert(abs(d3_rev_new_T - d3_rev_old_T) <= 1e-12, ...
    'fiscal ROW NL5-D3 (C4): REV_new(e7t1) - REV_old(e7t1) = %.3e, not <= 1e-12', d3_rev_new_T - d3_rev_old_T);
fprintf('fiscal ROW NL5-D3 (C4): REV_new(e7t1) %.10f == REV_old(e7t1) %.10f (diff %.3e); s_vn0 = %.6f\\n', ...
    d3_rev_new_T, d3_rev_old_T, d3_rev_new_T - d3_rev_old_T, d3_s_vn0);

% ⭐ PROBE SWITCH NL5_RES_OFF (SPEC_NL5-D.md, CONTROL C5), RELOCATED here from D1's landing (D1 zeroed
% au_chi_cit_gdp/au_chi_roy_gdp right after the e7map port; those names are REMOVED by this row). MUST
% run AFTER the derivation above lands the D3 parameters, or this zero would be silently overwritten.
if isequal(getenv('NL5_RES_OFF'), '1')
    set_param_value('au_chi_cit_gos', 0); set_param_value('au_chi_roy_vn', 0);
    fprintf('fiscal NL5_RES_OFF=1: au_chi_cit_gos and au_chi_roy_vn zeroed (probe switch, CONTROL C5)\\n');
end
"""

edit('blocks/fiscal.m', [
    # ---- E8: delete the chi_cit_gdp/chi_roy_gdp e7map row (those auspac parameters no longer exist) ----
    ("    'chi_cit_gdp','au_chi_cit_gdp'; 'chi_roy_gdp','au_chi_roy_gdp'; ...\n",
     "    ... % " + SENT + ": the chi_cit_gdp/chi_roy_gdp e7map row is DELETED here -- au_chi_cit_gdp and\n"
     "    % au_chi_roy_gdp no longer exist as auspac parameters (REV_RES_GAP moved to AU_GOS_M/AU_VN_M).\n"
     "    % production's values are instead READ directly below (chi_cit0/chi_roy0), never ported.\n",
     1, 'e7map chi_cit_gdp/chi_roy_gdp row deletion'),
    # ---- E9: replace the D1-era NL5_RES_OFF block (right after the e7worst assert) with the
    # chi_cit0/chi_roy0 READ + assert (REVISION 1's verifier-read fix item 1's precondition) ----
    ("assert(e7worst < 1e-12, 'fiscal STEP E: port failed, worst |diff| %.3e on %s', e7worst, e7worstname);\n"
     "\n"
     "% ⭐ PROBE SWITCH NL5_RES_OFF (SPEC_NL5-D.md, for CONTROL C5 at D3's landing): on THIS row (D1, before D3\n"
     "% lands) it zeroes the CIT/royalty commodity-windfall coefficients so the resource auspac carries zero\n"
     "% revenue while the exact dilution law is still live. NOT exercised by the default battery.\n"
     "if isequal(getenv('NL5_RES_OFF'), '1')\n"
     "    set_param_value('au_chi_cit_gdp', 0); set_param_value('au_chi_roy_gdp', 0);\n"
     "    fprintf('fiscal NL5_RES_OFF=1: au_chi_cit_gdp and au_chi_roy_gdp zeroed (probe switch, CONTROL C5 at D3''s landing)\\n');\n"
     "end\n",
     "assert(e7worst < 1e-12, 'fiscal STEP E: port failed, worst |diff| %.3e on %s', e7worst, e7worstname);\n"
     "\n"
     "% " + SENT + ": production's OWN chi_cit_gdp/chi_roy_gdp, READ (not ported into a auspac parameter --\n"
     "% au_chi_cit_gdp/au_chi_roy_gdp and the e7map row that fed them are REMOVED by this row) and used only\n"
     "% to derive chi' = chi/s_vn0 below (unit price pass-through, DISCLOSED). The NL5_RES_OFF probe switch\n"
     "% (CONTROL C5) MOVES to after the D3 derivation, further down this file -- see there for why.\n"
     "chi_cit0 = pprod_e('chi_cit_gdp'); chi_roy0 = pprod_e('chi_roy_gdp');\n"
     "assert(isfinite(chi_cit0) && chi_cit0 > 0 && isfinite(chi_roy0) && chi_roy0 > 0, ...\n"
     "    'fiscal " + SENT + ": production chi_cit_gdp/chi_roy_gdp not READ');\n",
     1, 'D1 NL5_RES_OFF block -> chi_cit0/chi_roy0 read'),
    # ---- E10: au_pcom_norm -> a fiscal.m LOCAL (e7_norm), lockstepped against financial.mod's copy ----
    ("% ⭐ au_pcom_norm — THE ONE DECLARED NORMALISATION. Production's pcom_level has SS = 0\n"
     "% (au_pac.mod:3770); the auspac's AU_PCOM_L is RAW log(pcom) (build_dbase.m:153) with a mean of\n"
     "% order +4.5. Without this, AU_REV_RES_GAP would carry a constant of ~100*4.5 = 450 pp of GDP\n"
     "% straight into AU_B_G. Set from the DATA, from the same series the equation reads.\n"
     "e7_pcl  = dbase.AU_PCOM_L.data;\n"
     "e7_norm = mean(e7_pcl(isfinite(e7_pcl)));\n"
     "set_param_value('au_pcom_norm', e7_norm);\n"
     "assert(abs(pval('au_pcom_norm') - e7_norm) < 1e-12, 'fiscal STEP E: au_pcom_norm did not land');\n",
     "% ⭐ au_pcom_norm — [superseded " + SENT + " (REVISION 1): REV_RES_GAP no longer reads AU_PCOM_L, and\n"
     "% au_pcom_norm is REMOVED from fiscal.mod. e7_norm stays a fiscal.m LOCAL, used only to derive the D3\n"
     "% launch constants au_gosm_y0/au_vnm_y0 further down (matching REV_new(e7t1) to the OLD law's value at\n"
     "% the same date, CONTROL C4).] Production's pcom_level has SS = 0 (au_pac.mod:3770); the auspac's\n"
     "% AU_PCOM_L is RAW log(pcom) (build_dbase.m:153) with a mean of order +4.5. Set from the DATA, from\n"
     "% the same series the OLD equation read.\n"
     "e7_pcl  = dbase.AU_PCOM_L.data;\n"
     "e7_norm = mean(e7_pcl(isfinite(e7_pcl)));\n"
     "% " + SENT + ": LOCKSTEP instead of set_param_value -- financial.mod carries its OWN au_pcom_norm\n"
     "% (financial.m, pilot step 7c-ii, BEFORE fiscal at 7g), computed the same way over the same series.\n"
     "% Assert the two independent means agree; e7_norm itself stays local (the multi-block au_pcom_norm\n"
     "% pattern financial.mod:289-291 already documents, now one-sided on fiscal's side of the pair).\n"
     "e7_fin_pv = fileread(fullfile('..', 'simulation', 'estimation', 'financial', 'parameter-values.inc'));\n"
     "e7_fin_tok = regexp(e7_fin_pv, 'au_pcom_norm\\s*=\\s*([-+0-9.eE]+)\\s*;', 'tokens', 'once');\n"
     "assert(~isempty(e7_fin_tok), 'fiscal " + SENT + ": au_pcom_norm not found in financial''s parameter-values.inc');\n"
     "e7_fin_norm = str2double(e7_fin_tok{1});\n"
     "assert(abs(e7_norm - e7_fin_norm) < 1e-12, ...\n"
     "    'fiscal " + SENT + ": fiscal''s own mean(AU_PCOM_L) (%.16g) does not match financial''s au_pcom_norm (%.16g)', e7_norm, e7_fin_norm);\n",
     1, 'au_pcom_norm -> local e7_norm + financial lockstep'),
    # ---- E11: the D3 launch-constant derivation, CONTROL C4, and the relocated NL5_RES_OFF -- inserted
    # right after D2v's own CONTROL C4 (spending-share launch constant), before the state arrays ----
    ("c4_spend_t1 = - pval('au_she_gx0')*((E.AU_G(e7t1) + E.AU_IG(e7t1))/E.AU_YER(e7t1)/pval('au_rs0') - 1);\n"
     "assert(abs(c4_spend_t1) < 1e-12, 'fiscal ROW NL5-D2v (C4): spending leg at e7t1 is %.3e, not 0', c4_spend_t1);\n"
     "\n"
     "Z   = @() nan(nT,1);\n",
     "c4_spend_t1 = - pval('au_she_gx0')*((E.AU_G(e7t1) + E.AU_IG(e7t1))/E.AU_YER(e7t1)/pval('au_rs0') - 1);\n"
     "assert(abs(c4_spend_t1) < 1e-12, 'fiscal ROW NL5-D2v (C4): spending leg at e7t1 is %.3e, not 0', c4_spend_t1);\n"
     + D3_LAUNCH_BLOCK +
     "\nZ   = @() nan(nT,1);\n",
     1, 'D3 launch-constant derivation + CONTROL C4 + relocated NL5_RES_OFF'),
    # ---- E12: rev(t) -- GOS_M/VN_M form, royalty seed quarter (contemporaneous at t == e7t0 only) ----
    ("    rev(t)  = pval('au_chi_cit_gdp')*100*(E.AU_PCOM_L(t)   - e7_norm) ...\n"
     "            + pval('au_chi_roy_gdp')*100*(E.AU_PCOM_L(t-1) - e7_norm);\n",
     "    if t == e7t0, vr = E.AU_VN_M(t)/E.AU_YEN(t); else, vr = E.AU_VN_M(t-1)/E.AU_YEN(t-1); end   % "
     + SENT + ": contemporaneous at the seed quarter only (the D-SEED class, mirrors AU_YEN's C-SEED)\n"
     "    rev(t)  = pval('au_chi_cit_gos')*100*(E.AU_GOS_M(t)/E.AU_YEN(t) - pval('au_gosm_y0')) ...   % "
     + SENT + ": exact resource revenue\n"
     "            + pval('au_chi_roy_vn')*100*(vr - pval('au_vnm_y0'));\n",
     1, 'rev(t) loop: GOS_M/VN_M form + royalty seed'),
    # ---- E13: report -- au_pcom_norm -> e7_norm (the two remaining pval('au_pcom_norm') readers) ----
    ("fprintf(fid, '  %-24s = %+.16g   <- mean(AU_PCOM_L) over the finite sample. DECLARED\\n', 'au_pcom_norm', pval('au_pcom_norm'));\n"
     "fprintf(fid, '    NORMALISATION: production''s pcom_level has SS = 0 (au_pac.mod:3770) where the\\n');\n"
     "fprintf(fid, '    auspac''s AU_PCOM_L is RAW log(pcom) (build_dbase.m:153). Without it a constant of\\n');\n"
     "fprintf(fid, '    ~%.0f pp of GDP enters AU_REV_RES_GAP and thence AU_B_G.\\n', 100*pval('au_pcom_norm'));\n",
     "fprintf(fid, '  %-24s = %+.16g   <- mean(AU_PCOM_L) over the finite sample -- " + SENT + ": now a fiscal.m\\n', 'au_pcom_norm (LOCAL)', e7_norm);\n"
     "fprintf(fid, '    LOCAL (e7_norm), not a auspac parameter, lockstepped against financial.mod''s own copy.\\n');\n"
     "fprintf(fid, '    Used only to derive au_gosm_y0/au_vnm_y0 below (CONTROL C4, REV_new(e7t1) == REV_old(e7t1)).\\n');\n"
     "fprintf(fid, '    Formerly [superseded]: a constant of ~%.0f pp of GDP would enter AU_REV_RES_GAP raw.\\n', 100*e7_norm);\n",
     1, 'report: au_pcom_norm -> e7_norm'),
    # ---- E14: report -- the four new DERIVED lines, beside au_she_gx0/au_rs0/au_prop_launch ----
    ("fprintf(fid, '  %-24s = %+.16g   <- DERIVED, ROW NL5-D2v (R104): the launch REAL volume share (AU_G+AU_IG)/AU_YER at e7t1\\n', 'au_rs0', pval('au_rs0'));\n",
     "fprintf(fid, '  %-24s = %+.16g   <- DERIVED, ROW NL5-D2v (R104): the launch REAL volume share (AU_G+AU_IG)/AU_YER at e7t1\\n', 'au_rs0', pval('au_rs0'));\n"
     "fprintf(fid, '  %-24s = %+.16g   <- DERIVED, " + SENT + ": s_vn0 = VN_M(e7t1)/AU_YEN(e7t1); production''s\\n', 'au_chi_cit_gos', pval('au_chi_cit_gos'));\n"
     "fprintf(fid, '    chi_cit_gdp %.6f / s_vn0 %.6f (unit price pass-through, DISCLOSED).\\n', chi_cit0, d3_s_vn0);\n"
     "fprintf(fid, '  %-24s = %+.16g   <- DERIVED, " + SENT + ": production''s chi_roy_gdp %.6f / s_vn0 (ditto)\\n', 'au_chi_roy_vn', pval('au_chi_roy_vn'), chi_roy0);\n"
     "fprintf(fid, '  %-24s = %+.16g   <- DERIVED, " + SENT + ": launch constant, GOS_M/AU_YEN(e7t1) - s_vn0*(PCOM_L(e7t1)-e7_norm)\\n', 'au_gosm_y0', pval('au_gosm_y0'));\n"
     "fprintf(fid, '    so that REV_new(e7t1) == REV_old(e7t1) EXACTLY (CONTROL C4, diff %.3e).\\n', d3_rev_new_T - d3_rev_old_T);\n"
     "fprintf(fid, '  %-24s = %+.16g   <- DERIVED, " + SENT + ": launch constant, VN_M/AU_YEN(e7t1-1) - s_vn0*(PCOM_L(e7t1-1)-e7_norm)\\n', 'au_vnm_y0', pval('au_vnm_y0'));\n",
     1, 'report: four new DERIVED lines'),
])

print('apply_NL5D3: done')
print('apply_NL5D3: NOT BUILT HERE: CONTROL C5 (the full netting check exercising NL5_RES_OFF) and')
print('  CONTROL C12 (D3 liveness, eps_s peak |REV_RES| > 1e-4 pp) -- both wait on the NL5 battery /')
print('  research/model_build/programmes/nonlinear_scope_2026-09-26/nl5_d3_controls.m.')
