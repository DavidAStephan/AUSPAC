#!/usr/bin/env python3
"""apply_WT.py -- row WT (PREREG.md Addendum B): the wage anchor, the price block's wage gap and the rule read the target path. --root <auspac dir>; every anchor asserted. Clone only."""
import os, sys
root = sys.argv[sys.argv.index('--root') + 1]
def sub(rel, a, b, n=1):
    f = os.path.join(root, rel); s = open(f, encoding='utf-8').read(); assert s.count(a) == n, (rel, a[:70], s.count(a)); open(f, 'w', encoding='utf-8').write(s.replace(a, b))
C = "   // ROW WT: reads the target path, not the belief AU_PIBAR"
sub('blocks/wages.mod', "  + au_w_anchor*AU_PIBAR/100\n", "  + au_w_anchor*(au_pi_ss + AU_PITAR_DEV)/100" + C + "\n")
sub('blocks/wages.mod', "\nAU_PIBAR\n", "\nAU_PITAR_DEV\n")   # the block no longer reads the belief; Dynare's strict mode refuses a declared, unread name
sub('blocks/wages.m', "nomW = @(r) dbase.AU_PIBAR(r).data/100 + dbase.AU_PROD_LAB(r).data - dbase.AU_PROD_LAB(r-1).data;", "nomW = @(r) (pprod('pi_ss_au') + dbase.AU_PITAR_DEV(r).data)/100 + dbase.AU_PROD_LAB(r).data - dbase.AU_PROD_LAB(r-1).data;   % ROW WT")
sub('blocks/wages.m', "- dbase.AU_PIBAR(rangeOLS).data)/100;", "- pprod('pi_ss_au') - dbase.AU_PITAR_DEV(rangeOLS).data)/100;   % ROW WT")
sub('blocks/prices.mod', "AU_PIW_tmp = 100*(diff(log(AU_W)) - diff(AU_PROD_LAB)) - AU_PIBAR + res_AU_PIW_GAP;", "AU_PIW_tmp = 100*(diff(log(AU_W)) - diff(AU_PROD_LAB)) - (au_piss_au + AU_PITAR_DEV) + res_AU_PIW_GAP;")
sub('blocks/prices.m', "dn4_law = [NaN; 100*(diff(log(dbase.AU_W.data)) - diff(dbase.AU_PROD_LAB.data))] - dbase.AU_PIBAR.data;", "dn4_law = [NaN; 100*(diff(log(dbase.AU_W.data)) - diff(dbase.AU_PROD_LAB.data))] - pprod('pi_ss_au') - dbase.AU_PITAR_DEV.data; dn4_law(~isfinite(dbase.AU_PIBAR.data)) = NaN;   % ROW WT")
sub('data/build_dbase.m', "AU_PIW_GAP = [NaN; 100*(diff(log(AU_W)) - diff(dn4_pl))] - AU_PIBAR;", "AU_PIW_GAP = [NaN; 100*(diff(log(AU_W)) - diff(dn4_pl))] - pi_ss_au; AU_PIW_GAP(~isfinite(AU_PIBAR)) = NaN;   % ROW WT: nets the target; AU_PITAR_DEV is zero on history")
sub('blocks/policy.mod', "var AU_I_GAP AU_I_GAP_LAG AU_PIBAR AU_PI_GAP AU_PITAR_EFF;", "var AU_I_GAP AU_I_GAP_LAG AU_PIBAR AU_PI_GAP AU_PI_GAP_TAR AU_PITAR_EFF;")
sub('blocks/policy.mod', "           + au_taylor_pi_r*AU_PI_GAP(-1)\n", "           + au_taylor_pi_r*AU_PI_GAP_TAR(-1)" + C + "\n")
sub('blocks/policy.mod', "  [name='AU_PITAR_EFF']\n", "  [name='AU_PI_GAP_TAR']\n  AU_PI_GAP_TAR = 100*diff(log(AU_PQ)) - au_pi_ss - AU_PITAR_DEV;   // ROW WT: read by the rule alone\n\n  [name='AU_PITAR_EFF']\n")
sub('blocks/policy.m', "dyn_ols(dbase, {}, {'AU_I_GAP_RULE'}, {}, ...", "dbase.AU_PI_GAP_TAR = dseries(dbase.AU_PI_GAP.data + dbase.AU_PIBAR.data - pprod('pi_ss_au') - dbase.AU_PITAR_DEV.data, dbase.dates(1), 'AU_PI_GAP_TAR');   % ROW WT\ndyn_ols(dbase, {}, {'AU_I_GAP_RULE'}, {}, ...")
sub('blocks/policy.m', "Xc = [dbase.AU_I_GAP(rangeOLS-1).data, dbase.AU_PI_GAP(rangeOLS-1).data];", "Xc = [dbase.AU_I_GAP(rangeOLS-1).data, dbase.AU_PI_GAP_TAR(rangeOLS-1).data];   % ROW WT")
sub('blocks/policy.m', "{'AU_I_GAP_RULE', 'AU_I_GAP_LAG', 'AU_PIBAR', 'AU_PI_GAP', 'AU_PITAR_EFF'}", "{'AU_I_GAP_RULE', 'AU_I_GAP_LAG', 'AU_PIBAR', 'AU_PI_GAP', 'AU_PI_GAP_TAR', 'AU_PITAR_EFF'}")
print('apply_WT: wage anchor, wage gap, rule')
