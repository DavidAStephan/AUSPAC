#!/usr/bin/env python3
"""apply_R426.py -- ruling R426 (the principal, 2026-11-08, "2. fix (your recommendation)"; register §1.-1157): after row WP3 the market price level
drifts (base drift), and deflator_t0.m found exactly two deflator laws that do not follow it one for one (every other deflator error-corrects on
a level that carries it):
  (1) the DWELLING VA price law is written in the RELATIVE price: AU_PI_Q_DW - m = rho*(AU_PI_Q_DW(-1) - m(-1)) + phi*AU_PIW_GAP + res, with
      m = diff(AU_PQ_NM_CYC), the market VA price's detrended inflation (the same detrending as AU_PI_Q_DW). rho is RE-ESTIMATED on the relative
      series (pdw_ols, constant out of the law); phi stays IMPOSED 0 (R420). The history's m (pdw_market.m) is built exactly as prices.m builds
      AU_PQ_NM_CYC, so the law holds on history with res = data minus the law on data lags (h2b_dwelling_overlay.m).
  (2) the GOVERNMENT (non-market VA) deflator's (1 - rho_pg - alpha_pg) share reads market VA inflation 100*diff(log(AU_PQ_NM)) instead of the
      target path (row PT1's reading); alpha_pg and rho_pg stay ported.
Usage: python3 apply_R426.py --root <tree>. Every anchor is asserted; nothing is written unless every edit applies.
"""
import os, sys
ROOT = sys.argv[sys.argv.index('--root') + 1]
T = 'ROW R426 (ruling R426, register §1.-1157)'
FILES = {}
def ed(rel, old, new, n=1):
    p = os.path.join(ROOT, rel)
    if p not in FILES: FILES[p] = [open(p).read(), 0]
    c = FILES[p][0].count(old)
    assert c == n, '%s: anchor found %d times (want %d): %r' % (rel, c, n, old[:90])
    FILES[p][0] = FILES[p][0].replace(old, new); FILES[p][1] += 1

# ---- dwelling.mod: the law in the relative price; AU_PQ_NM_CYC a foreign read (prices owns it)
p = 'auspac/blocks/dwelling.mod'
ed(p, "res_AU_PI_Q_DW\nAU_PIW_GAP\n",
      "res_AU_PI_Q_DW\nAU_PIW_GAP\nAU_PQ_NM_CYC   // " + T + ": prices' detrended market VA price level, a foreign read, for the dwelling price law's relative form\n")
ed(p, "  AU_PI_Q_DW = au_rho_pdw*AU_PI_Q_DW(-1) + au_phi_w_pdw*AU_PIW_GAP + res_AU_PI_Q_DW;",
      "  // ⭐ " + T + ": the law is written in the RELATIVE price, so the dwelling VA price follows the market VA price level one for one (row\n"
      "  // WP3 made that level drift after every shock; Check RP read the dwelling price staying on its trend path). diff(AU_PQ_NM_CYC) is the\n"
      "  // market's detrended inflation, the same detrending as AU_PI_Q_DW. rho ESTIMATED on the relative series (pdw_ols), phi IMPOSED 0 (R420).\n"
      "  // [superseded 2026-11-08, R426] AU_PI_Q_DW = au_rho_pdw*AU_PI_Q_DW(-1) + au_phi_w_pdw*AU_PIW_GAP + res_AU_PI_Q_DW (anchored on the trend path).\n"
      "  AU_PI_Q_DW = diff(AU_PQ_NM_CYC) + au_rho_pdw*(AU_PI_Q_DW(-1) - diff(AU_PQ_NM_CYC(-1))) + au_phi_w_pdw*AU_PIW_GAP + res_AU_PI_Q_DW;")

# ---- h2b_dwelling_overlay.m: the residual on the relative law; returns m
p = 'auspac/blocks/h2b_dwelling_overlay.m'
ed(p, "function [pq, pl, res] = h2b_dwelling_overlay(pq, pl, pw, rho, phi, d0, d1, dbase)\n",
      "function [pq, pl, res] = h2b_dwelling_overlay(pq, pl, pw, rho, phi, d0, d1, dbase, mk)\n"
      "% ⭐ " + T + ": the law is relative to the market VA price, AU_PI_Q_DW = m + rho*(AU_PI_Q_DW(-1) - m(-1)) + phi*AU_PIW_GAP + res, with\n"
      "% m = diff(AU_PQ_NM_CYC) on history, passed in by the caller (pdw_market.m; pprod is the pilot's workspace handle, so the caller builds it). [superseded 2026-11-08, R426] res = data - (rho*pq(t-1) + phi*pw(t)).\n")
ed(p, "res = zeros(size(pq));\n",
      "res = zeros(size(pq)); mkl = mk; mkl(~isfinite(mkl)) = 0;   % the lag before the market series starts is the zero seed, as pq's\n")
ed(p, "    res(t) = dat(t) - (rho*pq(t-1) + phi*pw(t));\n",
      "    assert(isfinite(mk(t)), 'h2b_dwelling_overlay ROW R426: the market VA inflation is missing at %s, inside the law''s range', char(dbase.dates(t)));\n"
      "    res(t) = dat(t) - (mk(t) + rho*(pq(t-1) - mkl(t-1)) + phi*pw(t));\n")

# ---- pdw_market.m (new): m on history, exactly diff(AU_PQ_NM_CYC) as prices.m builds it
NEW = {'auspac/blocks/pdw_market.m':
"function mk = pdw_market(dbase, pprod)\n"
"% pdw_market -- " + T + ": the market VA price's detrended inflation on history, m = 100*dlog AU_PQ_NM - pi_ss_au - AU_PITAR_DEV, which is\n"
"% diff(AU_PQ_NM_CYC) exactly as prices.m builds that level (pqcyc: the same 100*dlog, the same pprod('pi_ss_au'); AU_PITAR_DEV is zero on history).\n"
"% pprod is the pilot's parameter handle (the belief_core_dbase idiom). The dwelling VA price law reads it (dwelling.mod, the relative form); h2b_dwelling_overlay.m and the two pdw_ols call sites use it on history.\n"
"mk = [NaN; 100*diff(log(dbase.AU_PQ_NM.data))] - pprod('pi_ss_au') - dbase.AU_PITAR_DEV.data;\n"
"end\n"}

# ---- dwelling_deflator.m (pilot 7a) and dwelling.m (the rebuild): rho estimated on the relative series
p = 'auspac/blocks/dwelling_deflator.m'
ed(p, "[pq, pl, h2b_res_dw] = h2b_dwelling_overlay(pq, pl, pw, rho_pdw, phi_w_pdw, d0, d1, dbase);   % ROW SP.H2b: the data overlay\n",
      "dw_mk = pdw_market(dbase, pprod);   % " + T + ": the market VA price's detrended inflation on history\n"
      "[pq, pl, h2b_res_dw] = h2b_dwelling_overlay(pq, pl, pw, rho_pdw, phi_w_pdw, d0, d1, dbase, dw_mk);   % ROW SP.H2b: the data overlay\n")
ed(p, "[pq, pl, h2b_res_dw] = h2b_dwelling_overlay(pq, pl, pw, rho_pdw, phi_w_pdw, d0, d1, dbase);   % ROW DW-E",
      "[pq, pl, h2b_res_dw] = h2b_dwelling_overlay(pq, pl, pw, rho_pdw, phi_w_pdw, d0, d1, dbase, dw_mk);   % ROW DW-E")
ed(p, "[rho_pdw, phi_w_pdw, dwe_st] = pdw_ols(pq, pw, d0, d1, 'phi0');\n",
      "[rho_pdw, phi_w_pdw, dwe_st] = pdw_ols(pq - dw_mk, pw, d0, d1, 'phi0');   % " + T + ": on the RELATIVE series (dwelling minus market detrended inflation)\n")
p = 'auspac/blocks/dwelling.m'
ed(p, "[dwe_rho, dwe_phi, dwe_st] = pdw_ols(dbase.AU_PI_Q_DW.data, dwe_pw, dwe_ok(1), dwe_ok(end), 'phi0');",
      "[dwe_rho, dwe_phi, dwe_st] = pdw_ols(dbase.AU_PI_Q_DW.data - pdw_market(dbase, pprod), dwe_pw, dwe_ok(1), dwe_ok(end), 'phi0');   % " + T + ": the relative series")
ed(p, "[pq, pl, h2b_res_dw] = h2b_dwelling_overlay(pq, pl, pw, pval('au_rho_pdw'), pval('au_phi_w_pdw'), d0, d1, dbase);",
      "[pq, pl, h2b_res_dw] = h2b_dwelling_overlay(pq, pl, pw, pval('au_rho_pdw'), pval('au_phi_w_pdw'), d0, d1, dbase, pdw_market(dbase, pprod));")
ed(p, "  %-24s = %+.16g   <- ESTIMATED (NW t %.2f; n %d; the ported rho_pdw %.4f, superseded)\\n', 'au_rho_pdw'",
      "  %-24s = %+.16g   <- ESTIMATED (R426: on the dwelling price RELATIVE to the market VA price; NW t %.2f; n %d; the ported rho_pdw %.4f, superseded)\\n', 'au_rho_pdw'")

# ---- prices.mod / prices.m: the government deflator's anchor share on market VA inflation
p = 'auspac/blocks/prices.mod'
ed(p, "          + (1 - au_rho_pg - au_alpha_pg)*(au_piss_au + AU_PITAR_DEV)   // ROW PT1 (R398, §1.-1105): reads the target path, not the belief AU_PIBAR; a belief shock has no cost behind it\n",
      "          // ⭐ " + T + ": the anchor share reads MARKET VA INFLATION, so the non-market price follows the market price level one for one (row WP3\n"
      "          // made that level drift; with the target here it followed only the wage share alpha). A cost, not a belief, so PT1's reason holds.\n"
      "          // [superseded 2026-11-08, R426] (1 - au_rho_pg - au_alpha_pg)*(au_piss_au + AU_PITAR_DEV), ROW PT1 (R398, §1.-1105): the target path.\n"
      "          + (1 - au_rho_pg - au_alpha_pg)*100*diff(log(AU_PQ_NM))\n")
p = 'auspac/blocks/prices.m'
ed(p, "(1 - pval('au_rho_pg') - pval('au_alpha_pg'))*Tq(t)", "(1 - pval('au_rho_pg') - pval('au_alpha_pg'))*dpq(t)", n=3)
ed(p, "pgg = nan(size(Bq)); pgg(1:g13_i0-1) = 0;\n",
      "% ⭐ " + T + ": the government deflator's anchor share reads market VA inflation dpq (100*dlog AU_PQ_NM), not the target path Tq.\n"
      "assert(all(isfinite(dpq(g13_ok))), 'prices ROW R426: market VA inflation is missing inside the government deflator law''s range');\n"
      "pgg = nan(size(Bq)); pgg(1:g13_i0-1) = 0;\n")

for p, (txt, n) in FILES.items():
    open(p, 'w').write(txt); print('apply_R426: %-40s %d edits' % (os.path.relpath(p, ROOT), n))
for rel, txt in NEW.items():
    p = os.path.join(ROOT, rel); assert not os.path.exists(p), rel + ' exists'
    open(p, 'w').write(txt); print('apply_R426: %-40s NEW' % rel)
print('apply_R426: DONE')
