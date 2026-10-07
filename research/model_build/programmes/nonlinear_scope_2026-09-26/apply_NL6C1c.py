#!/usr/bin/env python3
"""apply_NL6C1c.py -- ROW NL6-C1c: EXACT nominal-GDP dilution, theta' DERIVED (specs/SPEC_NL6-C.md
§1 C1c; Amendment 2 §A2.4 edit list, verbatim anchors re-checked against the C1b tree; Amendment 3
resolves the two STOP lines Amendment 2's own verifier read found -- both are honoured below).

THE CHANGE (SPEC_NL6-C.md §1 C1c). The NFA law's own anchor
    AU_NFA_GDP = AU_NFA_GDP(-1) - au_theta_nfa*AU_NFA_GDP(-1)
becomes
    AU_NFA_GDP = AU_NFA_GDP(-1)*AU_YEN(-1)/AU_YEN
               - AU_NFA_GDP(-1)*(au_nfa_carry*exp(-(au_g_y + au_pi_ss + AU_PITAR_DEV)/100) - au_nfa_rho0)
and the INC_OUT interest leg
    - au_chi_nfa_i*((au_i_ss + au_tp_ss)/100)*AU_NFA_GDP(-1)
gains *AU_YEN(-1)/AU_YEN. theta'_t (the bracket) is DERIVED: at PITAR_DEV=0 it is 0.0132139
(SPEC_NL6-C.md sec0), strictly inside (0, au_theta_nfa); the compiled SS root stays EXACTLY
au_nfa_rho0 (= h7_ero, production's OLD NFA root, UNCHANGED) for ANY PITAR_DEV -- C-NL6-5,
verified post-build in nl6_c1c_controls.m, not here.

AMENDMENT 3 clause 1 (2026-09-27, resolving a verifier STOP on Amendment 2): the params (:303-305)
and placeholders (:321-322) anchors BOTH end in a `//` comment. Appending text at end-of-string
would land INSIDE that comment -- loud at :303 (an undeclared parameter), SILENT at :321 (masked
by financial.m's set_param_value). Both edits below therefore INSERT A NEW LINE after the anchor's
own trailing newline (never append to the anchor's last line), and `edit_newline()` asserts this
mechanically for every pair so tagged.

AMENDMENT 3 clause 2 (STRUCK): the A2.3 "max adverse share" table is not reproduced by this row --
nothing here depends on it (W3E-R is a separate, principal-only battery item; C1c's own build does
not touch consumption.mod/business_inv.mod, the hosts that table named).

Usage: python3 apply_NL6C1c.py [--root <auspac dir>]"""
import difflib
import json
import pathlib
import re
import sys

R = pathlib.Path(__file__).resolve().parents[2] / 'auspac'
if '--root' in sys.argv:
    R = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]).resolve()
SENT = 'ROW NL6-C1c'
PRIOR_SENT = 'ROW NL6-C1b'

# ======================================================================================================
# Check T (auspac/aux/check_auspac_claims.py) phrase lists, REPRODUCED verbatim (not imported: this
# script must also work against a scratch clone that may not carry a fully-wired aux/ path). A hit in
# NEWLY INSERTED text refuses the whole apply -- SPEC_NL6-C.md's own build instruction.
# ======================================================================================================
CLASS_D_PHRASES = [
    r'\bno\s+term\s+structure\b', r'\bresidual\s+alone\b', r'\bown\s+residual\b',
    r'\bthere\s+is\s+no\b', r'\bthere\s+was\s+no\b', r'\bhas\s+no\b', r'\bhad\s+no\b',
    r'\bhave\s+no\b', r'\bnothing\s+(?:reads|drives|feeds|pulls)\b', r'\bnot\s+wired\b',
    r'\bno\s+driver\b', r'\bis\s+absent\b', r'\bwas\s+absent\b', r'\bare\s+absent\b',
    r'\bdid\s+not\s+exist\b', r'\bdoes\s+not\s+exist\b', r'\bcannot\s+reach\b',
    r'\breach\w*\s+.{0,30}through\s+nothing\b', r'\bby\s+no\s+path\b', r'\bnever\s+moves\b',
    r'\bno\s+channel\b', r'\bno\s+transmission\b', r'\bstill\s+no\b', r'\bstill\s+absent\b',
]
CLASS_X_PHRASES = [
    r'\bis\s+exogenous\b', r'\bstays\s+exogenous\b', r'\bremains\s+exogenous\b',
    r'\bheld\s+(?:constant|fixed|flat)\b', r'\bis\s+not\s+endogenous\b',
]
CLASS_R_PHRASES = [
    r'\bread\s+by\s+nothing\b', r'\bnothing\s+reads\b', r'\bno\s+reader\b', r'\bnot\s+read\s+by\s+any\b',
]
CLASS_C_PHRASES = [
    r'\bno\s+supply\s+block\b', r'\bno\s+wage\s+block\b', r'\bno\s+fiscal\s+block\b',
    r'\bno\s+financial\s+block\b', r'\bno\s+term\s+structure\b', r'\bno\s+(?:Taylor|policy)\s+rule\b',
    r'\bno\s+inflation\s+target\b', r'\bno\s+exchange\s+rate\b',
    r'carries\s+no\s+population|no\s+population\s+(?:trend|state|object)',
    r'\bno\s+(?:unemployment|slack)\s+(?:rate|gap)\b',
    r'cannot\s+construct|could\s+not\s+construct|CANNOT\s+CONSTRUCT',
]
ALL_PHRASES = CLASS_D_PHRASES + CLASS_X_PHRASES + CLASS_R_PHRASES + CLASS_C_PHRASES
CHECK_T_RE = re.compile('|'.join('(?:%s)' % p for p in ALL_PHRASES), re.I)


def added_text(old, new):
    """The substrings present in `new` but not `old`, via SequenceMatcher opcodes -- so a scan of
    NEWLY INSERTED prose does not also re-trip on OLD text being restated/quoted verbatim (the
    [superseded] convention keeps the old sentence in place)."""
    sm = difflib.SequenceMatcher(a=old, b=new, autojunk=False)
    chunks = []
    for tag, i1, i2, j1, j2 in sm.get_opcodes():
        if tag in ('insert', 'replace'):
            chunks.append(new[j1:j2])
    return ''.join(chunks)


def scan_check_t(rel, old, new, what):
    added = added_text(old, new)
    m = CHECK_T_RE.search(added)
    if m:
        sys.exit(f'apply_NL6C1c: {rel} ({what}): Check T claim phrase {m.group(0)!r} found in NEWLY INSERTED '
                  f'text -- refusing (auspac/aux/check_auspac_claims.py phrase list)')


def edit(rel, pairs, newline_only=()):
    """pairs: (old, new, n_exp, what). newline_only: set of `what` labels for which the inserted
    text must start on its OWN NEW LINE (Amendment 3 clause 1) -- checked as: old ends with '\\n'
    AND new == old + <something that does not itself start by continuing old's last char>."""
    p = R / rel
    t = p.read_text()
    if SENT in t:
        sys.exit(f'apply_NL6C1c: {rel} already carries the sentinel -- refusing a second run')
    for old, new, n_exp, what in pairs:
        n = t.count(old)
        if n != n_exp:
            sys.exit(f'apply_NL6C1c: {rel}: anchor for {what!r} found {n} times, expected {n_exp}')
        if what in newline_only:
            assert old.endswith('\n'), f'apply_NL6C1c: {rel} ({what}): anchor does not end in a newline'
            assert new.startswith(old) and new[len(old):], \
                f'apply_NL6C1c: {rel} ({what}): newline_only edit must APPEND after the anchor''s own trailing newline'
            inserted = new[len(old):]
            assert not inserted.startswith('//'), \
                f'apply_NL6C1c: {rel} ({what}): inserted text starts with `//` immediately after a newline -- check by eye'
        scan_check_t(rel, old, new, what)
        t = t.replace(old, new)
    p.write_text(t)
    print(f'apply_NL6C1c: edited {rel} ({len(pairs)} anchors)')


# ======================================================================================================
# GATE: refuse unless C1b is in the tree; refuse a second run (edit() checks SENT, this checks PRIOR_SENT).
# ======================================================================================================
finmod_text = (R / 'blocks' / 'financial.mod').read_text()
if PRIOR_SENT not in finmod_text:
    sys.exit(f'apply_NL6C1c: {PRIOR_SENT} not found in blocks/financial.mod -- C1b must land first (SPEC_NL6-C.md '
              f'§1: "build order C1b -> C1c -> C2")')

# ======================================================================================================
# Re-check the three genuinely-new names + the two already-live ones against auspac_model_object.json,
# in BOTH directions (SPEC_NL6-C.md §1 C1c / §6.5, A2.4's own "names" row).
# ======================================================================================================
obj_path = R / 'aux' / 'auspac_model_object.json'
if obj_path.is_file():
    obj = json.loads(obj_path.read_text())
    names = []
    for k in ('endo', 'exo', 'param', 'aux'):
        for item in obj.get(k, []) or []:
            if isinstance(item, dict) and 'name' in item:
                names.append(item['name'])
            elif isinstance(item, str):
                names.append(item)
    for target, expect_exists in (('AU_YEN', True), ('AU_PITAR_DEV', True), ('au_g_y', True),
                                   ('au_nfa_rho0', False), ('au_nfa_carry', False)):
        exact = target in names
        contains_others = [n for n in names if target in n and n != target]
        contained_in_others = [n for n in names if n in target and n != target]
        if contains_others or contained_in_others:
            sys.exit(f'apply_NL6C1c: {target} collides by SUBSTRING with {contains_others + contained_in_others} '
                      f'in auspac_model_object.json -- dyn_ols resolves parameters by substring (parse_ols_style_'
                      f'equation.m:322); refusing (G18/Check D)')
        if exact != expect_exists:
            print(f'apply_NL6C1c: WARNING: {target} exact-match-exists={exact}, expected {expect_exists} '
                  f'against auspac_model_object.json (a stale object? re-export before trusting this)')
    print('apply_NL6C1c: substring check (both directions) against auspac_model_object.json: PASS '
          '(AU_YEN/AU_PITAR_DEV/au_g_y already live elsewhere, expected; au_nfa_rho0/au_nfa_carry collide with '
          'nothing, either direction)')
else:
    print(f'apply_NL6C1c: WARNING: {obj_path} not found -- substring check SKIPPED, said plainly rather than assumed')

# ======================================================================================================
# REPORT ONLY (not asserted): pre-build joint counts, whitespace-stripped (C-NL6-4, §6.1 restated).
# ======================================================================================================
def ws_strip_count(text, needle):
    code = re.sub(r'//.*', '', text)
    code_ws = re.sub(r'\s+', '', code)
    needle_ws = re.sub(r'\s+', '', needle)
    return code_ws.count(needle_ws)


print('apply_NL6C1c: PRE-BUILD joint-side counts (whitespace-stripped, report only -- C-NL6-4 §6.1):')
for jointmod in ('consumption_joint.mod', 'consumption_joint_pf.mod', 'consumption_joint_mce.mod'):
    jp = R / 'model' / jointmod
    if not jp.is_file():
        print(f'  {jointmod}: NOT FOUND -- SKIPPED, said plainly rather than assumed')
        continue
    jt = jp.read_text()
    n_yen = ws_strip_count(jt, 'AU_YEN(-1)/AU_YEN')
    n_theta = ws_strip_count(jt, 'AU_NFA_GDP(-1)*au_theta_nfa')
    print(f'  {jointmod}: AU_YEN(-1)/AU_YEN = {n_yen}x (post-build expect 2x, was already >=2x pre-C1c per A2.4) | '
          f'AU_NFA_GDP(-1)*au_theta_nfa = {n_theta}x (post-build expect 0x)')

# ======================================================================================================
# F1-F6: auspac/blocks/financial.mod -- ONE edit() call (varexo, params, placeholders, [H4], [H5],
# the equations themselves) so the sentinel check at the TOP of edit() sees the file exactly once --
# five separate calls would have the FIRST call's write make the SECOND call see SENT already present
# and wrongly refuse (measured on this script's own first cut, on the scratch clone, before this fix).
# ======================================================================================================
finmod_pairs = []
finmod_newline_only = set()

# ---- F1: varexo AU_YEN / AU_PITAR_DEV, inserted between the AU_SHE_M comment and res_AU_TB_GAP
# (A2.4 row "varexo"; the anchor text is IDENTICAL to what A2.4 quotes).
finmod_pairs.append((
    "AU_SHE_M               // ROW NL6-C1b: nominal import share of GDP -- ditto (identities/model.inc's own\n"
    "                       // AU_SHE_M=AU_EN_M/AU_YEN)\n"
    "res_AU_TB_GAP\n",
    "AU_SHE_M               // ROW NL6-C1b: nominal import share of GDP -- ditto (identities/model.inc's own\n"
    "                       // AU_SHE_M=AU_EN_M/AU_YEN)\n"
    "AU_YEN                 // " + SENT + ": nominal GDP level -- varexo HERE only because financial.mod's OWN\n"
    "                       // equations never define it; identities/model.inc's own AU_YEN identity makes it\n"
    "                       // ENDOGENOUS at the joint-model level regardless of this declaration -- the SAME\n"
    "                       // block-local-fiction class as AU_SHE_X/AU_SHE_M above (C1b's own precedent)\n"
    "AU_PITAR_DEV           // " + SENT + ": the inflation target's deviation, %/q -- fiscal.mod:123's own\n"
    "                       // varexo, IDENTICALLY ZERO in history and on every baseline (fiscal.m:299-303);\n"
    "                       // GENUINELY exogenous at the joint level (never an equation's LHS), unlike AU_YEN\n"
    "res_AU_TB_GAP\n",
    1, 'varexo AU_YEN/AU_PITAR_DEV',
))

# ---- F2/F3: params (:303-305) and placeholders (:321-322) -- AMENDMENT 3 clause 1: INSERT A NEW
# LINE, never append to the `//`-terminated anchor line.
finmod_newline_only.update({'params declaration (NEW LINE after :303-305)', 'placeholders (NEW LINE after :321-322)'})
finmod_pairs.append((
    "au_s_nfa au_nfa_reval au_w_x au_w_x_res   // ROW NL6-C1b: au_w_m REMOVED here -- no equation in this file\n"
    "                                          // reads it any more (the old TB_GAP law, just replaced); supply.mod\n"
    "                                          // keeps its own independent copy (CALIBRATED 0.23), untouched\n",
    "au_s_nfa au_nfa_reval au_w_x au_w_x_res   // ROW NL6-C1b: au_w_m REMOVED here -- no equation in this file\n"
    "                                          // reads it any more (the old TB_GAP law, just replaced); supply.mod\n"
    "                                          // keeps its own independent copy (CALIBRATED 0.23), untouched\n"
    "au_g_y au_nfa_rho0 au_nfa_carry   // " + SENT + ": au_g_y = auspac_bgp_rate() (R69 single source, the\n"
    "                                  // au_g_y multi-block pattern -- fiscal.mod/mining.mod carry their own);\n"
    "                                  // au_nfa_rho0/au_nfa_carry are NEW, checked as substrings against\n"
    "                                  // auspac_model_object.json in both directions at apply time (G18/Check D)\n",
    1, 'params declaration (NEW LINE after :303-305)',
))
finmod_pairs.append((
    "au_s_nfa = 0.0001899; au_nfa_reval = 0.45; au_w_x = 0.25; au_w_x_res = 0.515788;   // ROW NL6-C1b: au_w_m\n"
    "  // placeholder REMOVED here (declaration removed above)\n",
    "au_s_nfa = 0.0001899; au_nfa_reval = 0.45; au_w_x = 0.25; au_w_x_res = 0.515788;   // ROW NL6-C1b: au_w_m\n"
    "  // placeholder REMOVED here (declaration removed above)\n"
    "au_g_y = 0.75; au_nfa_rho0 = 0.98; au_nfa_carry = 1.0;   // " + SENT + ": cold-build placeholders (the\n"
    "  // fiscal.mod:281 precedent for 0.75), SET in financial.m from auspac_bgp_rate() / h7_ero / the\n"
    "  // dilution*interest-carry constant, and ASSERTED there (C-NL6-1)\n",
    1, 'placeholders (NEW LINE after :321-322)',
))

# ---- F4: [H4] +1 line after :865 (the NFA_BAR law is NOT touched; a pointer to where theta' now lives).
finmod_pairs.append((
    "  // \u2b51 The (i_ss + tp_ss)/100 factor is PRODUCTION'S OWN visible bridge, ported unchanged.\n",
    "  // \u2b51 The (i_ss + tp_ss)/100 factor is PRODUCTION'S OWN visible bridge, ported unchanged.\n"
    "  // \u2b50 " + SENT + " (2026-09-26, SPEC_NL6-C.md sec1 C1c): this AU_NFA_BAR law above STAYS AS WRITTEN --\n"
    "  // it already carries the constant-theta convention on the trend. The dilution law two equations down\n"
    "  // (AU_NFA_GDP) gains the INDEXED theta', built on the SAME expression as AU_W_G_GAP (consumption_joint.mod).\n",
    1, '[H4] +1 line',
))

# ---- F5: [H5] prose -- mark the two now-stale sentences [superseded, ROW NL6-C1c] WITHOUT deleting
# them (the repo's own convention; apply_NL6C1b.py's own precedent for this exact comment block).
finmod_pairs.append((
    "  // paragraph below for the EXACT form that replaces it. AU_INC_OUT_GAP and AU_NFA_GDP two equations down\n"
    "  // are UNCHANGED by this row and this header still describes them.]: PRODUCTION'S NFA BLOCK, au_pac.mod:2934-2938, the stock\n",
    "  // paragraph below for the EXACT form that replaces it. AU_INC_OUT_GAP and AU_NFA_GDP two equations down\n"
    "  // are UNCHANGED by this row and this header still describes them. [superseded, " + SENT + " (2026-09-26,\n"
    "  // SPEC_NL6-C.md sec1 C1c): AU_INC_OUT_GAP and AU_NFA_GDP two equations down ARE CHANGED by THIS row --\n"
    "  // the INC_OUT interest leg gains the AU_YEN(-1)/AU_YEN dilution ratio and AU_NFA_GDP's own law is\n"
    "  // REPLACED. See the new paragraph after this header for the exact dilution law.]]: PRODUCTION'S NFA BLOCK, au_pac.mod:2934-2938, the stock\n",
    1, '[H5] prose: INC_OUT_GAP/NFA_GDP "UNCHANGED" sentence',
))
finmod_pairs.append((
    "  //   nfa_gdp_ss = 0 (asserted), so production's -theta_nfa*(nfa_gdp(-1) - nfa_gdp_ss) is -au_theta_nfa*AU_NFA_GDP(-1).\n",
    "  //   nfa_gdp_ss = 0 (asserted), so production's -theta_nfa*(nfa_gdp(-1) - nfa_gdp_ss) is -au_theta_nfa*AU_NFA_GDP(-1).\n"
    "  //   [superseded, " + SENT + " (2026-09-26, SPEC_NL6-C.md sec1 C1c): AU_NFA_GDP's own-lag coefficient is\n"
    "  //   REPLACED by the indexed theta' dilution law two paragraphs below -- see the new [H5] paragraph.]\n",
    1, '[H5] prose: nfa_gdp_ss/-au_theta_nfa sentence',
))

# ---- F6: the AU_TB_GAP/AU_INC_OUT_GAP/AU_NFA_GDP equations themselves.
finmod_pairs.append((
    "                 - au_chi_nfa_i*((au_i_ss + au_tp_ss)/100)*AU_NFA_GDP(-1)\n",
    "                 - au_chi_nfa_i*((au_i_ss + au_tp_ss)/100)*AU_NFA_GDP(-1)*AU_YEN(-1)/AU_YEN   // " + SENT + ": gains the dilution ratio\n",
    1, 'INC_OUT_GAP interest leg gains AU_YEN(-1)/AU_YEN',
))
finmod_pairs.append((
    "  AU_NFA_GDP = AU_NFA_GDP(-1) - au_theta_nfa*AU_NFA_GDP(-1)\n"
    "             + AU_TB_GAP - AU_INC_OUT_GAP\n",
    "  AU_NFA_GDP = AU_NFA_GDP(-1)*AU_YEN(-1)/AU_YEN   // " + SENT + ": EXACT nominal-GDP dilution, theta' DERIVED\n"
    "             - AU_NFA_GDP(-1)*(au_nfa_carry*exp(-(au_g_y + au_pi_ss + AU_PITAR_DEV)/100) - au_nfa_rho0)\n"
    "             + AU_TB_GAP - AU_INC_OUT_GAP\n",
    1, 'AU_NFA_GDP own law replaced',
))

edit('blocks/financial.mod', finmod_pairs, newline_only=finmod_newline_only)

# ======================================================================================================
# F7: auspac/blocks/financial.m -- the C1c compute block, right after h7_win (SPEC_NL6-C.md sec1 C1c).
# h7_ero (financial.m:812) precedes this line (A2.4's own note); au_pi_ss/au_g_y/au_nfa_rho0/au_nfa_carry
# are all set+asserted here, C-NL6-1. C-NL6-8 (cold-dbase): NOTHING below reads dbase.AU_YEN / .AU_SHE_X /
# .AU_SHE_M / .AU_GOS_M history -- those are built by build_sector_layer AFTER the blocks.
# ======================================================================================================
edit('blocks/financial.m', [
    (
        "h7_win = sprintf('%s..%s', char(dbase.dates(h0)), char(dbase.dates(h1)));\n",
        "h7_win = sprintf('%s..%s', char(dbase.dates(h0)), char(dbase.dates(h1)));\n"
        "\n"
        "% ==================================================================================================\n"
        "% " + SENT + " (SPEC_NL6-C.md sec1 C1c; Amendment 2 sec A2.4): exact nominal-GDP dilution, theta' DERIVED.\n"
        "% au_pi_ss is set HERE TOO -- an INTENTIONAL EARLIER DUPLICATE (sec6.3(iii)): the .mod's OLS-style\n"
        "% regressor text (AU_PI_M(-1) - au_pi_ss, financial.mod:449/:562) may parse before financial.m:1041's own\n"
        "% canonical read; both set the SAME value (pprod('pi_ss_au')), so the first reader never sees a\n"
        "% placeholder. financial.m:1041 is KEPT, not removed (A2.4's own instruction).\n"
        "% \u26d4 C-NL6-8 (cold-dbase pilot): nothing below reads dbase.AU_YEN / .AU_SHE_X / .AU_SHE_M / .AU_GOS_M\n"
        "% HISTORY -- build_sector_layer builds those AFTER the blocks compile.\n"
        "set_param_value('au_pi_ss', pprod('pi_ss_au'));\n"
        "assert(abs(pval('au_pi_ss') - pprod('pi_ss_au')) < 1e-12, ...\n"
        "    'financial " + SENT + " (C-NL6-1): au_pi_ss did not land from pprod(''pi_ss_au'')');\n"
        "set_param_value('au_g_y', auspac_bgp_rate());\n"
        "assert(abs(pval('au_g_y') - auspac_bgp_rate()) < 1e-15, 'financial " + SENT + " (C-NL6-1): au_g_y ~= auspac_bgp_rate() to 1e-15');\n"
        "% h7_ero (ABOVE, financial.m:812) is production's OLD NFA root, rho0 = 1-theta_nfa+chi_nfa_i*(i_ss+tp_ss)/100\n"
        "% -- UNCHANGED by this row (C-NL6-5: the compiled SS root stays exactly this value, for ANY PITAR_DEV;\n"
        "% verified post-build in nl6_c1c_controls.m, not here).\n"
        "set_param_value('au_nfa_rho0', h7_ero);\n"
        "assert(abs(pval('au_nfa_rho0') - h7_ero) < 1e-15, 'financial " + SENT + " (C-NL6-1): au_nfa_rho0 ~= h7_ero to 1e-15');\n"
        "c1c_carry = 1 + pval('au_chi_nfa_i')*((pval('au_i_ss') + pval('au_tp_ss'))/100);   % dilution*interest-carry constant\n"
        "set_param_value('au_nfa_carry', c1c_carry);\n"
        "assert(pval('au_nfa_carry') == c1c_carry, 'financial " + SENT + " (C-NL6-1): au_nfa_carry did not land');\n"
        "c1c_Dbar = exp(-(pval('au_g_y') + pval('au_pi_ss'))/100);   % at PITAR_DEV = 0 (SPEC_NL6-C.md sec0)\n"
        "c1c_theta_prime = pval('au_nfa_carry')*c1c_Dbar - pval('au_nfa_rho0');\n"
        "assert(c1c_theta_prime > 0 && c1c_theta_prime < pval('au_theta_nfa'), ...\n"
        "    'financial " + SENT + " (C-NL6-1): theta_prime_ss %.7f is not inside (0, au_theta_nfa=%.7f)', ...\n"
        "    c1c_theta_prime, pval('au_theta_nfa'));\n"
        "c1c_halflife = log(0.5) / log(pval('au_nfa_rho0'));\n"
        "fprintf('financial " + SENT + ": theta_prime_ss = %.7f (au_theta_nfa = %.7f) ; root stays au_nfa_rho0 = %.7f (half-life %.2f q)\\n', ...\n"
        "        c1c_theta_prime, pval('au_theta_nfa'), pval('au_nfa_rho0'), c1c_halflife);\n"
        "\n",
        1, 'C1c compute block after h7_win',
    ),
    (
        "fprintf(fid_fc, '\\nFINANCIAL BLOCK: PORTED\\n');\n",
        "fprintf(fid_fc, '\\n=== " + SENT + ": exact nominal-GDP dilution, theta'' derived (SPEC_NL6-C.md sec1 C1c) ===\\n');\n"
        "fprintf(fid_fc, '  %-16s = %+.16g   <- derived, auspac_bgp_rate() (R69 single source, the D1 precedent)\\n', 'au_g_y', pval('au_g_y'));\n"
        "fprintf(fid_fc, '  %-16s = %+.16g   <- derived, = h7_ero (C-NL6-1; production''s OLD NFA root, UNCHANGED)\\n', 'au_nfa_rho0', pval('au_nfa_rho0'));\n"
        "fprintf(fid_fc, '  %-16s = %+.16g   <- derived, 1 + au_chi_nfa_i*(au_i_ss+au_tp_ss)/100\\n', 'au_nfa_carry', pval('au_nfa_carry'));\n"
        "fprintf(fid_fc, '  theta_prime_ss (DERIVED, at PITAR_DEV=0, not itself a parameter) = %.7f ; half-life at au_nfa_rho0 = %.2f q\\n', c1c_theta_prime, c1c_halflife);\n"
        "fprintf(fid_fc, '\u2b50 CONTROL C-NL6-1 asserted above (not merely printed): au_pi_ss set here too (an intentional\\n');\n"
        "fprintf(fid_fc, '  earlier duplicate of financial.m:1041, the SAME value); au_g_y == auspac_bgp_rate(); au_nfa_rho0\\n');\n"
        "fprintf(fid_fc, '  == h7_ero; 0 < theta_prime_ss < au_theta_nfa.\\n');\n"
        "fprintf(fid_fc, '\\nFINANCIAL BLOCK: PORTED\\n');\n",
        1, 'derived report section for Check V',
    ),
])

# ======================================================================================================
# F8: auspac/aux/coverage_map_pin.txt :789-790 -- keep PORT, add an NL6-C1c note.
# ======================================================================================================
edit('aux/coverage_map_pin.txt', [
    (
        "inc_out_gap | AU_INC_OUT_GAP | PORT | au_pac.mod:2936. \u2b50 BUILT by dd-form ROW N2.1 (\u00a71.-472); ABSENT/DEFERRED until 2026-09-21 (\u00a71.-507). phi_fo*w_qn_m*(pcom_level + 100*q_m_gap) - chi_nfa_i*((i_ss+tp_ss)/100)*nfa_gdp(-1): the auspac's 100*(AU_PCOM_L - au_pcom_norm) IS production's percent pcom_level, the *100 bridge visible; coefficients READ.\n",
        "inc_out_gap | AU_INC_OUT_GAP | PORT | au_pac.mod:2936. \u2b50 BUILT by dd-form ROW N2.1 (\u00a71.-472); ABSENT/DEFERRED until 2026-09-21 (\u00a71.-507). " + SENT + " (2026-09-26, SPEC_NL6-C.md): the interest leg gains *AU_YEN(-1)/AU_YEN (the dilution ratio); relation STAYS PORT, coefficients still READ. phi_fo*w_qn_m*(pcom_level + 100*q_m_gap) - chi_nfa_i*((i_ss+tp_ss)/100)*nfa_gdp(-1): the auspac's 100*(AU_PCOM_L - au_pcom_norm) IS production's percent pcom_level, the *100 bridge visible; coefficients READ.\n",
        1, 'inc_out_gap NL6-C1c note',
    ),
    (
        "nfa_gdp | AU_NFA_GDP | PORT | au_pac.mod:2938. \u2b50 BUILT by dd-form ROW N2.1 (\u00a71.-472); ABSENT/DEFERRED until 2026-09-21 (\u00a71.-507). The NIIP/GDP stock law: own lag, the theta_nfa stock-EC (production's nfa_gdp_ss is 0, so -theta_nfa*nfa_gdp(-1) is the same term), tb_gap - inc_out_gap, and the revaluation leg on the change in the FX gap (AU_S_GAP is percent, as production's 100*s_gap). kappa_nfa = 0 is untouched (CLAUDE.md closed item).\n",
        "nfa_gdp | AU_NFA_GDP | PORT | au_pac.mod:2938. \u2b50 BUILT by dd-form ROW N2.1 (\u00a71.-472); ABSENT/DEFERRED until 2026-09-21 (\u00a71.-507). " + SENT + " (2026-09-26, SPEC_NL6-C.md): the own-lag term moves off the CONSTANT theta_nfa-EC onto an EXACT AU_YEN(-1)/AU_YEN dilution with an INDEXED theta' (R101(b)); the compiled SS root is UNCHANGED (C-NL6-5). [superseded, " + SENT + ": the equation below is no longer the compiled form] The NIIP/GDP stock law: own lag, the theta_nfa stock-EC (production's nfa_gdp_ss is 0, so -theta_nfa*nfa_gdp(-1) is the same term), tb_gap - inc_out_gap, and the revaluation leg on the change in the FX gap (AU_S_GAP is percent, as production's 100*s_gap). kappa_nfa = 0 is untouched (CLAUDE.md closed item).\n",
        1, 'nfa_gdp NL6-C1c note',
    ),
])

print('apply_NL6C1c: done')
print('apply_NL6C1c: financial.mod -- varexo AU_YEN/AU_PITAR_DEV, params au_g_y/au_nfa_rho0/au_nfa_carry declared')
print('  + placeholders, [H4]/[H5] prose superseded in part, AU_TB_GAP unaffected, INC_OUT_GAP/NFA_GDP laws changed.')
print('apply_NL6C1c: financial.m -- C1c compute block after h7_win (C-NL6-1 asserted), derived report section for Check V.')
print('apply_NL6C1c: coverage_map_pin.txt -- inc_out_gap/nfa_gdp keep PORT, NL6-C1c notes added.')
print('apply_NL6C1c: NOT DONE HERE (deferred to nl6_c1c_controls.m, post-build): C-NL6-2/3/4(post)/5/6/7/8,')
print('  the joint POST-build counts, the SS-root Jacobian measurement, and the T=400 no-shock arm.')
