#!/usr/bin/env python3
"""apply_PG.py --root <tree> -- ROW PG (the principal, 2026-11-21: "reopen r110. we cant have any deflator growing<>2.5% in the long-run,
check FR-BDF maybe for their equation"; the finding is register 1.-1197).

The non-market (government) price law passed public-wage inflation through with no productivity offset (au_prod_pub is zero, ported), so
the public deflator outran every other price by au_alpha_pg times trend productivity growth for ever (Baumol, kept by R110). FR-BDF
(wp736 eq. 92) reads the EFFICIENT wage, pi_G = 0.54*(pi_W - d ebar) + 0.46*pibar; ECB-BASE makes the public consumption deflator a
function of the public wage and government-sector productivity. The law now reads the efficient wage too:

  prices.mod   AU_PI_G: au_alpha_pg*(AU_PI_W_NMK - au_prod_pub)
                 ->     au_alpha_pg*(AU_PI_W_NMK - au_prod_pub - au_pg_eff_on*100*diff(AU_PROD_LAB))
               AU_PROD_LAB is the trend the wage law itself grows with (AU_PQ_O, AU_PIW_GAP); it is a FRACTION-class log level and the
               law PERCENT a quarter: the 100* is the visible bridge. New parameter au_pg_eff_on (a switch, 1).
  prices.m     the switch is set to 1; the law's history copies (the T13 recursion, row SP.H2b's residual, control T13-C1, row DF (2)'s
               fitted value) read the same term, so res_AU_PI_G is the new law's residual (Check H); row DF (2) reports the residual's
               history mean under the new law and with no offset (the data carry the drift the law no longer projects: disclosed).
au_prod_pub stays declared, ported and zero (control T13-C3b reads production's value)."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from a3_gap_row import root_arg

root = root_arg('apply_PG.py')
f1 = os.path.join(root, 'auspac', 'blocks', 'prices.mod'); t1 = open(f1, encoding='utf-8').read()
f2 = os.path.join(root, 'auspac', 'blocks', 'prices.m'); t2 = open(f2, encoding='utf-8').read()
if 'au_pg_eff_on' in t1 or 'au_pg_eff_on' in t2: sys.exit('REFUSED: row PG is already applied')

def sub(t, old, new, what, n=1):
    assert t.count(old) == n, 'ROW PG %s: anchor occurs %d times (expected %d): %s' % (what, t.count(old), n, old[:90])
    return t.replace(old, new)

# ---------------------------------------------------------------- prices.mod
t1 = sub(t1, '\nau_prod_pub\n', '\nau_prod_pub\nau_pg_eff_on   // ROW PG (2026-11-21): 1 = the non-market price law reads the efficient wage (FR-BDF wp736 eq. 92); set in prices.m\n', 'declaration')
t1 = sub(t1, '          + au_alpha_pg*(AU_PI_W_NMK - au_prod_pub)\n',
         '          // ⭐ ROW PG (the principal, 2026-11-21, re-opening R110; register §1.-1198): the EFFICIENT wage, public-wage inflation less trend productivity growth, as FR-BDF\n'
         '          // (wp736 eq. 92: pi_G = 0.54*(pi_W - d ebar) + 0.46*pibar). AU_PROD_LAB is the trend the wage law grows with; it is a FRACTION-class log level and this law\n'
         '          // PERCENT a quarter: the 100* is the visible bridge. With no offset the non-market price outran every other price for ever (§1.-638, §1.-1197).\n'
         '          // [superseded 2026-11-21, row PG] au_alpha_pg*(AU_PI_W_NMK - au_prod_pub): "a Baumol productivity term", au_prod_pub zero.\n'
         '          + au_alpha_pg*(AU_PI_W_NMK - au_prod_pub - au_pg_eff_on*100*diff(AU_PROD_LAB))\n', 'the law')

# ---------------------------------------------------------------- prices.m
# (1) the switch, beside the ported constants
t2 = sub(t2, "     'be re-derived before this cascade is trusted.'], pprod('rho_pg'), pprod('prod_pub'));\n",
         "     'be re-derived before this cascade is trusted.'], pprod('rho_pg'), pprod('prod_pub'));\n"
         "% ⭐ ROW PG (the principal, 2026-11-21, re-opening R110; register §1.-1198): the law reads the EFFICIENT wage (FR-BDF wp736 eq. 92); a switch, not ported.\n"
         "set_param_value('au_pg_eff_on', 1);\n", 'the switch')
# (2) trend productivity growth on history, before the law's first history copy
t2 = sub(t2, "% ⭐ ROW R426 (ruling R426, register §1.-1157): the government deflator's anchor share reads market VA inflation dpq (100*dlog AU_PQ_NM), not the target path Tq.\n",
         "% ⭐ ROW PG: trend productivity growth, 100*d AU_PROD_LAB (supply's trend, the one AU_PIW_GAP nets off the wage; FRACTION-class level, so the x100 is the bridge).\n"
         "pg_dpl = [NaN; 100*diff(dbase.AU_PROD_LAB.data)];\n"
         "assert(all(isfinite(pg_dpl(g13_ok))), 'prices ROW PG: trend productivity growth is missing inside the government deflator law''s range');\n"
         "% ⭐ ROW R426 (ruling R426, register §1.-1157): the government deflator's anchor share reads market VA inflation dpq (100*dlog AU_PQ_NM), not the target path Tq.\n",
         'history trend')
# (3) the three history copies of the law (the T13 recursion, row SP.H2b's residual, control T13-C1)
t2 = sub(t2, "pval('au_alpha_pg')*(pwn(t) - pval('au_prod_pub'))", "pval('au_alpha_pg')*(pwn(t) - pval('au_prod_pub') - pval('au_pg_eff_on')*pg_dpl(t))", 'history copies', n=3)
# (4) row DF (2): the fitted value, and the residual's history mean reported both ways
old_fit = "df_fit = pval('au_rho_pg')*df_L(df_y) + pval('au_alpha_pg')*(df_pwn - pval('au_prod_pub')) + (1 - pval('au_rho_pg') - pval('au_alpha_pg'))*df_dq;\n"
new_fit = ("pg_dl = [NaN; 100*diff(df_g('AU_PROD_LAB'))];   % ROW PG: trend productivity growth, percent a quarter\n"
           "df_fit = pval('au_rho_pg')*df_L(df_y) + pval('au_alpha_pg')*(df_pwn - pval('au_prod_pub') - pval('au_pg_eff_on')*pg_dl) + (1 - pval('au_rho_pg') - pval('au_alpha_pg'))*df_dq;\n"
           "pg_r1 = df_y(df_t) - df_fit(df_t); pg_r0 = pg_r1 - pval('au_alpha_pg')*pval('au_pg_eff_on')*pg_dl(df_t); pg_k = isfinite(pg_r1) & isfinite(pg_r0);\n"
           "pg_ts = @(x) mean(x)/(std(x)/sqrt(numel(x)));   % a naive t of the mean (no serial-correlation correction)\n")
t2 = sub(t2, old_fit, new_fit, 'DF (2) fitted value')
old_rep = "    'au_alpha_pg', pval('au_alpha_pg'), min(df_ws.fy(df_wsk)), max(df_ws.fy(df_wsk)), std(df_ws.share(df_wsk)))}];\n"
new_rep = (old_rep +
           "df_rep = [df_rep, {sprintf(['    (2) ROW PG (the principal, 2026-11-21, re-opening R110): the law reads the EFFICIENT wage (au_pg_eff_on %g; FR-BDF wp736 eq. 92), IMPOSED so that the non-market price grows with the others. ' ...\n"
           "    'On history (%d quarters) the residual mean is %+.3f %%/q (naive t %.2f); with no productivity offset %+.3f (t %.2f); trend productivity growth %+.3f %%/q: the data carry a drift the law does not project, DISCLOSED'], ...\n"
           "    pval('au_pg_eff_on'), nnz(pg_k), mean(pg_r1(pg_k)), pg_ts(pg_r1(pg_k)), mean(pg_r0(pg_k)), pg_ts(pg_r0(pg_k)), mean(pg_dl(df_t(pg_k))))}];\n")
t2 = sub(t2, old_rep, new_rep, 'DF (2) report')

open(f1, 'w', encoding='utf-8').write(t1); open(f2, 'w', encoding='utf-8').write(t2)
print('ROW PG applied to %s: prices.mod (declaration, the law), prices.m (switch, history trend, 3 history copies, DF (2) fitted value and report)' % root)
