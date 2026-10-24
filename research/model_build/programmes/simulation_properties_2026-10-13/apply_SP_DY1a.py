#!/usr/bin/env python3
"""apply_SP_DY1a.py -- ROW SP.DY1a (RULING R335, register §1.-1004; PREREG_SP_DY1a.md): the employment hat companion's forcing is an ESTIMATED Okun
map on its member AU_U_GAP (`au_l_hat_y*au_l_hat_okun*(AU_U_GAP(-1)/100)`) in place of the reference's var_n forcing AU_YHAT_NM; employment.m estimates
au_l_hat_okun (OLS of AU_Y_GAP on AU_U_GAP/100, 1995Q1.., ex 2020Q1-2021Q4; b < 0 and t < -3 asserted), sets it before the hat history and the mint,
builds the history with the same forcing and reports it. Blocks only; the live hat law is untouched. Usage: apply_SP_DY1a.py [--root <auspac>] [--dry]."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; E = {}
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_DY1a: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
M = 'blocks/employment.mod'; F = 'blocks/employment.m'
assert 'ROW SP.DY1a' not in (root / M).read_text(encoding='utf-8'), 'apply_SP_DY1a: already applied'
rep(M, "au_l_hat_rho\nau_l_hat_y\nau_l_hat_pop\n", "au_l_hat_rho\nau_l_hat_y\nau_l_hat_okun\nau_l_hat_pop\n")
rep(M, "au_l_hat_y       = 0.257;    // = a_n_y   (NOT a_n_y/w_qn_nm -- see above)\n",
       "au_l_hat_y       = 0.257;    // = a_n_y   (NOT a_n_y/w_qn_nm -- see above)\n"
       "au_l_hat_okun    = -0.87;    // ROW SP.DY1a (R335): PLACEHOLDER -- ESTIMATED in employment.m (set_param_value, asserted) before the hat history and the mint\n")
rep(M, "  AU_L_HAT = au_l_hat_rho*AU_L_HAT(-1) + au_l_hat_y*AU_YHAT_NM(-1)\n",
       "  // ⭑⭑⭑ ROW SP.DY1a (R335, register §1.-1004; PREREG_SP_DY1a.md): THE FORCING IS AN ESTIMATED OKUN MAP ON THE MEMBER AU_U_GAP, not AU_YHAT_NM\n"
       "  // [the M5 STEP E note above is superseded 2026-10-25]. The live hat law is forced by AU_Y_GAP(-1) (N1.13), which this VAR cannot read; on history\n"
       "  // the reference's forcing AU_YHAT_NM explains 5 % of AU_Y_GAP (R2 0.053), AU_U_GAP 29 % (SP.DY1 Tier 0, §1.-1003), and with AU_YHAT_NM the\n"
       "  // companion expected the hat target to RISE for the ten quarters a rate rise makes it fall (§1.-1001). au_l_hat_okun is the OLS projection of\n"
       "  // AU_Y_GAP on AU_U_GAP/100 (employment.m); /100 is the visible pp -> fraction bridge (AU_U_GAP is percent class, the target fraction).\n"
       "  AU_L_HAT = au_l_hat_rho*AU_L_HAT(-1) + au_l_hat_y*au_l_hat_okun*(AU_U_GAP(-1)/100)\n")
rep(F, "assert(pval('au_l_hat_pop') == 1, 'var_n: a_n_pop is no longer exactly 1 -- re-derive the bridge');\n",
       "assert(pval('au_l_hat_pop') == 1, 'var_n: a_n_pop is no longer exactly 1 -- re-derive the bridge');\n"
       "% ⭑⭑⭑ ROW SP.DY1a (R335, register §1.-1004; PREREG_SP_DY1a.md): THE COMPANION's HAT FORCING IS AN ESTIMATED OKUN MAP ON ITS MEMBER AU_U_GAP.\n"
       "% The live hat law is forced by AU_Y_GAP(-1) (N1.13), which the belief VAR cannot read; the reference's var_n forcing AU_YHAT_NM explains 5 % of\n"
       "% AU_Y_GAP on history. The projection of AU_Y_GAP on AU_U_GAP/100 (pp -> fraction, the visible bridge), 1995Q1 to the dbase end, ex 2020Q1-2021Q4\n"
       "% (the block's pandemic exclusion, R153). ESTIMATED, not calibrated; the speeds stay held (HOLD_N). Set BEFORE the hat history and the mint.\n"
       "dy1_d = dbase.dates; dy1_y = dbase.AU_Y_GAP.data; dy1_u = dbase.AU_U_GAP.data/100;\n"
       "dy1_k = isfinite(dy1_y) & isfinite(dy1_u) & dy1_d >= dates('1995Q1') & ~(dy1_d >= dates('2020Q1') & dy1_d <= dates('2021Q4')); dy1_k = dy1_k(:);\n"
       "dy1_n = nnz(dy1_k); dy1_X = [ones(dy1_n, 1), dy1_u(dy1_k)]; dy1_b = dy1_X \\ dy1_y(dy1_k); dy1_e = dy1_y(dy1_k) - dy1_X*dy1_b;\n"
       "dy1_se = sqrt(diag(((dy1_e'*dy1_e)/(dy1_n - 2)) * inv(dy1_X'*dy1_X))); dy1_t = dy1_b(2)/dy1_se(2);   %#ok<MINV>\n"
       "dy1_r2 = 1 - (dy1_e'*dy1_e)/sum((dy1_y(dy1_k) - mean(dy1_y(dy1_k))).^2); dy1_dd = dy1_d(find(dy1_k)); dy1_s0 = char(dy1_dd(1)); dy1_s1 = char(dy1_dd(end));\n"
       "assert(dy1_b(2) < 0 && dy1_t < -3, 'employment ROW SP.DY1a: the Okun map is not a significant negative projection (b %+.4f, t %.2f) -- re-read before minting', dy1_b(2), dy1_t);\n"
       "set_param_value('au_l_hat_okun', dy1_b(2)); assert(abs(pval('au_l_hat_okun') - dy1_b(2)) < 1e-15, 'employment ROW SP.DY1a: au_l_hat_okun not set');\n"
       "fprintf('employment ROW SP.DY1a: companion hat forcing au_l_hat_okun %+.6f (t %.2f, R2 %.3f, N %d, %s..%s ex 2020Q1-2021Q4)\\n', dy1_b(2), dy1_t, dy1_r2, dy1_n, dy1_s0, dy1_s1);\n")
rep(F, "% ⭑⭑⭑ M5 STEP E: THE FORCING IS AU_YHAT_NM, matching the equation, which now reads",
       "% [superseded 2026-10-25, ROW SP.DY1a: the forcing is the estimated Okun map on AU_U_GAP, below] ⭑⭑⭑ M5 STEP E: THE FORCING IS AU_YHAT_NM, matching the equation, which now reads")
rep(F, "fy = dbase.AU_YHAT_NM.data;  fp = dbase.AU_DPOP_BAR.data;",
       "fy = pval('au_l_hat_okun')*dbase.AU_U_GAP.data/100;  fp = dbase.AU_DPOP_BAR.data;   % ROW SP.DY1a: the companion's forcing (the equation and its history agree)")
rep(F, "directly, and the core substitutes b_yhat_nm -> AU_Y_GAP 1:1. Both = a double bridge of %.3fx.\\n', 1/pprod('w_qn_nm'));\n",
       "directly, and the core substitutes b_yhat_nm -> AU_Y_GAP 1:1. Both = a double bridge of %.3fx.\\n', 1/pprod('w_qn_nm'));\n"
       "fprintf(fid, '  %-24s = %+.10f   <- ESTIMATED (ROW SP.DY1a, R335): OLS of AU_Y_GAP on AU_U_GAP/100, t %.2f, R2 %.3f, N %d, %s..%s ex 2020Q1-2021Q4;\\n', 'au_l_hat_okun', pval('au_l_hat_okun'), dy1_t, dy1_r2, dy1_n, dy1_s0, dy1_s1);\n"
       "fprintf(fid, '       the companion''s hat forcing au_l_hat_y*au_l_hat_okun*AU_U_GAP(-1)/100 (was the reference var_n''s AU_YHAT_NM; register §1.-1004)\\n');\n")
L = 'model/apply_live_n_target.m'
rep(L, "anc  = 'AU_YHAT_NM(-1)*au_l_hat_y';   % ROW SP.C1: the hours host's hat\n",
       "anc  = 'AU_YHAT_NM(-1)*au_l_hat_y';   % ROW SP.C1: the hours host's hat\n"
       "ancO = 'au_l_hat_y*au_l_hat_okun*AU_U_GAP(-1)/100';   % ROW SP.DY1a (R335, register §1.-1004): the companion's forcing since the estimated Okun map\n"
       "if isempty(strfind(txt, anc)) && numel(strfind(txt, ancO)) == 1, anc = ancO; end   % exactly one of the two spellings; the nhit assert below still holds\n")
rep(L, "txt = strrep(txt, anc, live);\n",
       "txt = strrep(txt, anc, live);\n"
       "if strcmp(anc, ancO)   % ROW SP.DY1a: the Okun map is the BELIEF companion's forcing only (it reaches the joint model through the minted h_pac_l_component2_*\n"
       "    % literals); the live law replaces it here, so its parameter would be declared and read by nothing. Remove both lines; assert nothing reads it.\n"
       "    nd = numel(regexp(txt, '^\\tau_l_hat_okun\\n', 'lineanchors')); na = numel(regexp(txt, '^au_l_hat_okun = [^\\n]*\\n', 'lineanchors'));\n"
       "    assert(nd == 1 && na == 1, 'apply_live_n_target ROW SP.DY1a: au_l_hat_okun declared %d / assigned %d times (expected 1 / 1)', nd, na);\n"
       "    txt = regexprep(txt, '^\\tau_l_hat_okun\\n', '', 'once', 'lineanchors'); txt = regexprep(txt, '^au_l_hat_okun = [^\\n]*\\n', '', 'once', 'lineanchors');\n"
       "    assert(isempty(regexp(txt, '(?<![A-Za-z0-9_])au_l_hat_okun(?![A-Za-z0-9_])', 'once')), 'apply_live_n_target ROW SP.DY1a: au_l_hat_okun still referenced');\n"
       "end\n")
if DRY: print('apply_SP_DY1a: DRY -- all anchors found once; %s' % ', '.join(sorted(E)))
else:
    for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_DY1a: edited', root / rel)
