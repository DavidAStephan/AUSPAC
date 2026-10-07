#!/usr/bin/env python3
"""apply_NL3B1.py -- ROW NL3-B1: the EXACT unemployment gap (specs/SPEC_NL3-B1.md, verifier read (a) PASS with six amendments, folded here).
AU_U_GAP = 100*(1 - AU_UBAR_EFF/100)*(1 - exp(AU_N_LEVEL - au_phi_lfp*AU_LFP_GAP)) replaces the first-order form 100*(-AU_N_LEVEL +
au_phi_lfp*AU_LFP_GAP). The trend side was already exact (AU_NSTAR_L = AU_NSUP_L + log(1 - AU_UBAR_EFF/100)); phi_lfp = 0.5 stays inside the
exponent (production's behavioural half-weight on participation -- a disclosed hybrid). Law = history: build_dbase builds the same form with
AU_UBAR (== AU_UBAR_EFF on history, supply.m U2). Ported per-pp u-gap coefficients are NOT rescaled (SPEC §5b).
Usage: python3 apply_NL3B1.py [--root <auspac dir>]"""
import pathlib, sys
R = pathlib.Path(__file__).resolve().parents[2] / 'auspac'
if '--root' in sys.argv: R = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]).resolve()
SENT = 'ROW NL3-B1'
def edit(rel, pairs):
    p = R / rel; t = p.read_text()
    if SENT in t: sys.exit(f'apply_NL3B1: {rel} already carries the sentinel')
    for old, new, n_exp, what in pairs:
        n = t.count(old)
        if n != n_exp: sys.exit(f'apply_NL3B1: {rel}: anchor for {what} found {n} times, expected {n_exp}')
        t = t.replace(old, new)
    p.write_text(t); print(f'apply_NL3B1: edited {rel} ({len(pairs)} anchors)')

EXACT_MOD = 'AU_U_GAP = 100*(1 - AU_UBAR_EFF/100)*(1 - exp(AU_N_LEVEL - au_phi_lfp*AU_LFP_GAP))'

# ---- E1 supply.mod -------------------------------------------------------------------------------------------------------------------------
edit('blocks/supply.mod', [
    ("  AU_U_GAP = 100*( -AU_N_LEVEL + au_phi_lfp*AU_LFP_GAP ) + res_AU_U_GAP;",
     "  // " + SENT + " (2026-09-26): the EXACT gap. u/100 = 1 - (1-u*/100)*N/(LF_trend) gives u - u* = 100(1-u*/100)(1 - exp(N_LEVEL - LFP_GAP));\n"
     "  // phi_lfp stays inside the exponent (production's half-weight on participation, a disclosed hybrid). First order = (1-u*/100) x the\n"
     "  // retired form [superseded: AU_U_GAP = 100*( -AU_N_LEVEL + au_phi_lfp*AU_LFP_GAP )]. Ported per-pp u-gap coefficients are not rescaled.\n"
     "  " + EXACT_MOD + " + res_AU_U_GAP;", 1, 'the u-gap equation'),
    ("  // ⛔ UNITS — ONE VISIBLE 100x, AND IT IS THE ONLY BRIDGE IN THIS EQUATION.",
     "  // ⛔ UNITS — TWO VISIBLE BRIDGES SINCE " + SENT + ": AU_UBAR_EFF/100 (percent -> fraction) and the outer 100x (fraction -> percent).\n"
     "  // [superseded 2026-09-26: ONE VISIBLE 100x, AND IT IS THE ONLY BRIDGE IN THIS EQUATION.]", 1, 'units prose'),
    ("  // ⭑ ONE PLACE FOR THE CONCEPT. The NAIRU is read in THREE equations below; three separate",
     "  // ⭑ ONE PLACE FOR THE CONCEPT. The NAIRU is read in FOUR equations below (" + SENT + ": AU_U_GAP); separate", 1, 'NAIRU-reader prose'),
])

# ---- E2/E3 build_dbase.m (+ amendment: the :550 prose) ---------------------------------------------------------------------------------------
edit('data/build_dbase.m', [
    ("% ⛔ THE 100x IS HERE, VISIBLE, AND IT IS THE ONLY ONE. AU_N_LEVEL and AU_LFP_GAP are",
     "% ⛔ " + SENT + ": TWO VISIBLE BRIDGES NOW -- AU_UBAR/100 and the outer 100x (the exact gap). [superseded 2026-09-26: THE 100x IS HERE,\n"
     "% VISIBLE, AND IT IS THE ONLY ONE.] AU_N_LEVEL and AU_LFP_GAP are", 1, 'bridge prose'),
    ("AU_U_GAP     = 100*( -AU_N_LEVEL + au_phi_lfp*AU_LFP_GAP );    % au_pac.mod:2684; PERCENT",
     "% " + SENT + ": the EXACT gap, the same form as supply.mod (AU_UBAR == AU_UBAR_EFF on history). ugap_lin_ctl is the RETIRED first-order\n"
     "% form, kept for controls only and never saved.\n"
     "ugap_lin_ctl = 100*( -AU_N_LEVEL + au_phi_lfp*AU_LFP_GAP );     % au_pac.mod:2684 [superseded form]; controls only\n"
     "AU_U_GAP     = 100*(1 - AU_UBAR/100).*(1 - exp(AU_N_LEVEL - au_phi_lfp*AU_LFP_GAP));   % PERCENT\n"
     "assert(isequal(isfinite(AU_U_GAP), isfinite(ugap_lin_ctl)), ...\n"
     "    'build_dbase " + SENT + " C-NaN: the exact u-gap''s finite range differs from the retired form''s (AU_UBAR coverage?)');\n"
     "fprintf('build_dbase " + SENT + ": exact vs retired u-gap max|d| %.4f pp, sd ratio %.4f\\n', ...\n"
     "    max(abs(AU_U_GAP - ugap_lin_ctl), [], 'omitnan'), std(AU_U_GAP, 'omitnan')/std(ugap_lin_ctl, 'omitnan'));", 1, 'u-gap history'),
    ("[~, ibase] = min(abs(AU_U_GAP(cand)));  ibase = cand(ibase);",
     "[~, ibase] = min(abs(AU_U_GAP(cand)));  ibase = cand(ibase);\n"
     "% " + SENT + " C-IB: the CES base quarter must not move with the exact gap (a moved base re-normalises potential; SPEC §5a).\n"
     "cand_l = find(isfinite(ugap_lin_ctl) & isfinite(AU_K) & isfinite(L_act) & isfinite(AU_YER));\n"
     "[~, ib_l] = min(abs(ugap_lin_ctl(cand_l)));  ib_l = cand_l(ib_l);\n"
     "assert(ib_l == ibase, 'build_dbase " + SENT + " C-IB: the CES base quarter MOVED (%d exact vs %d retired) -- STOP, SPEC §5(a)', ibase, ib_l);", 1, 'C-IB'),
])

# ---- E4/E5/E6 supply.m ---------------------------------------------------------------------------------------------------------------------
edit('blocks/supply.m', [
    ("idty  = 100*( -dbase.AU_N_LEVEL.data(c1ok) + pval('au_phi_lfp')*dbase.AU_LFP_GAP.data(c1ok) );",
     "% " + SENT + ": arm A tests the EXACT identity; idlin is the RETIRED first-order form, which the history must now FAIL (arm L).\n"
     "idty  = 100*(1 - dbase.AU_UBAR.data(c1ok)/100).*(1 - exp(dbase.AU_N_LEVEL.data(c1ok) - pval('au_phi_lfp')*dbase.AU_LFP_GAP.data(c1ok)));\n"
     "idlin = 100*( -dbase.AU_N_LEVEL.data(c1ok) + pval('au_phi_lfp')*dbase.AU_LFP_GAP.data(c1ok) );", 1, 'C1 identity'),
    ("assert(std(c1_B) > 100*std(c1_A) && std(c1_B) > 0.05, ...",
     "c1_L  = dbase.AU_U_GAP.data(c1ok) - idlin;                                 % " + SENT + " arm L: the retired law\n"
     "fprintf('supply C1 arm L (" + SENT + "): the history against the RETIRED linear law, max %.4f pp (must exceed 0.1)\\n', max(abs(c1_L)));\n"
     "assert(max(abs(c1_L)) > 0.1, ['supply C1 arm L DID NOT FAIL (max %.3e pp): the history still satisfies the retired first-order ' ...\n"
     "    'u-gap, so the exact form did not reach build_dbase (" + SENT + ")'], max(abs(c1_L)));\n"
     "assert(std(c1_B) > 100*std(c1_A) && std(c1_B) > 0.05, ...", 1, 'arm L'),
    ("assert(count(sk_code, 'log(1 - AU_UBAR/100)') == 0 && count(sk_code, 'AU_U = AU_UBAR + AU_U_GAP') == 0, ...\n"
     "    ['supply STEP K (U4): a NAIRU consumer still reads the BARE AU_UBAR. All three -- AU_NSTAR_L, ' ...\n"
     "     'AU_ELS_L and AU_U -- must read AU_UBAR_EFF or the shock reaches only part of the model.']);",
     "assert(count(sk_code, '(1 - AU_UBAR/100)') == 0 && count(sk_code, 'AU_U = AU_UBAR + AU_U_GAP') == 0, ...\n"
     "    ['supply STEP K (U4): a NAIRU consumer still reads the BARE AU_UBAR. All four -- AU_NSTAR_L, ' ...\n"
     "     'AU_ELS_L, AU_U and AU_U_GAP (" + SENT + ") -- must read AU_UBAR_EFF or the shock reaches only part of the model.']);\n"
     "assert(count(sk_code, '" + EXACT_MOD + "') == 1, ...\n"
     "    'supply STEP K (U4, " + SENT + "): the exact u-gap is not defined exactly once in supply.mod.');", 1, 'U4'),
    ("fprintf(fid, '  ln_n_level = ln_N - ln_N_star. Both halves already existed in the auspac.\\n');",
     "fprintf(fid, '  ln_n_level = ln_N - ln_N_star. Both halves already existed in the auspac.\\n');\n"
     "fprintf(fid, '  " + SENT + ": the identity is now EXACT, u_gap = 100(1-u*/100)(1-exp(ln_n_level - phi_lfp*lfp_gap));\\n');\n"
     "fprintf(fid, '  its first order is (1-u*/100) x the form above. Ported per-pp slack coefficients are not rescaled.\\n');", 1, 'report line'),
])

# ---- E7 phase_attribution.m (retired from the battery, runnable by hand) ------------------------------------------------------------------
edit('parity/phase_attribution.m', [
    ("    a   = -100 * (dn - dns);\n    c   = zeros(size(du));\n    b   =  100 * phi * dl;",
     "    % " + SENT + ": the gap is EXACT, U = 100(1-ub/100)(1-exp(X)), X = N_LEVEL - phi*LFP_GAP. Exact two-run split with the secant\n"
     "    % slope m = (e^X1 - e^X0)/(X1 - X0): du = -100(1-ub1/100)m[(dn-dns) - phi*dl] - (1-e^X0)(ub1-ub0). Leg c is the NAIRU scale.\n"
     "    ub0 = s0.AU_UBAR_EFF(rs).data;  ub1 = s1.AU_UBAR_EFF(rs).data;\n"
     "    X0  = s0.AU_N_LEVEL(rs).data - phi*s0.AU_LFP_GAP(rs).data;\n"
     "    dX  = (dn - dns) - phi*dl;\n"
     "    m   = exp(X0);  nz = abs(dX) > 1e-12;  m(nz) = (exp(X0(nz) + dX(nz)) - exp(X0(nz)))./dX(nz);\n"
     "    a   = -100 * (1 - ub1/100) .* m .* (dn - dns);\n"
     "    c   = -(1 - exp(X0)) .* (ub1 - ub0);\n"
     "    b   =  100 * (1 - ub1/100) .* m * phi .* dl;", 1, 'split'),
    ("    eqtxt = ['AU_U_GAP = 100*( -AU_N_LEVEL + au_phi_lfp*AU_LFP_GAP ), AU_N = sum of the industries (au_pac.mod:2684; ROW IG5 retired the M4 composite)' ...",
     "    eqtxt = ['AU_U_GAP = 100*(1 - AU_UBAR_EFF/100)*(1 - exp(AU_N_LEVEL - au_phi_lfp*AU_LFP_GAP)), AU_N = sum of the industries (" + SENT + "; ROW IG5 retired the M4 composite)' ...", 1, 'eqtxt'),
    ("    tab = {'-100*AU_N_LEVEL        [employment gap, the sum]',  a(q), a(q)/du(q), 'AU_N'\n"
     "           '(sector leaves reach it through AU_N)', c(q), c(q)/du(q), 'AU_NLEAF'",
     "    tab = {'employment gap (exact, secant)  [the sum]',  a(q), a(q)/du(q), 'AU_N'\n"
     "           'NAIRU scale (1-u*/100)', c(q), c(q)/du(q), 'AU_UBAR_EFF'", 1, 'tab'),
])
print('apply_NL3B1: done')
