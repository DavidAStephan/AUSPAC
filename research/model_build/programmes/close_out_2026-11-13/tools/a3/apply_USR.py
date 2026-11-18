#!/usr/bin/env python3
"""apply_USR.py --root <tree> -- programme A3, ROW USR (found while designing finding 11; specs/a3/TRADE.md X1.1 "Related"; data test
tools/a3/tr_us_rule_t0.py, evidence/a3/tr_us_rule_t0.txt).

The US policy rule reads the US output gap in PERCENT at the reference's 0.5 with no bridge (row RV2.2, R354 provisional): 0.5 %/q of the
federal funds rate per 1 % of gap, 2 pp a year. In the reference the gap was a fraction, so its rule moved the rate by a hundredth of that.
On the series the model carries (the funds rate over four less its anchor, on the lagged inflation gap and the lagged gap, the law's own form,
1995Q1 on) the gap coefficient is 0.21 (NW t 6.8): the live 0.5 is rejected (t -9.3), and so is the reference's effective 0.005.

  financial.m   after the US block's data overlay: OLS of (AU_I_US - AU_IBAR_US) on the lagged inflation gap and the lagged output gap, no
                constant (the law's form), 1995Q1 on, Newey-West(4). RULE: au_beta_i_us is re-set to the estimate only if the estimate rejects
                the ported value (|t against it| >= 1.96) and is positive and significant (t >= 1.96); else the ported value stays. The
                residual history res_AU_I_US is then the shipped law's. au_alpha_i_us is reported, not moved (its estimate is not positive)."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from a3_gap_row import root_arg
root = root_arg('apply_USR.py')
f = os.path.join(root, 'auspac', 'blocks', 'financial.m'); t = open(f, encoding='utf-8').read()
if 'ROW USR' in t: sys.exit('REFUSED: row USR is already applied')
def sub(t, old, new, what):
    assert t.count(old) == 1, 'ROW USR %s: anchor occurs %d times: %s' % (what, t.count(old), old[:90])
    return t.replace(old, new)
old = "m7_rpi = zeros(nT,1); m7_riu = zeros(nT,1); m7_ib = dbase.AU_IBAR_US.data;\n"
new = (old +
"% ⭐ ROW USR (programme A3): the US rule's output-gap coefficient on the model's own series. The law's form, no constant: (i_us - ibar_us) on the\n"
"% lagged inflation gap and the lagged output gap (PERCENT, no bridge: row RV2.2), 1995Q1 on, Newey-West(4). The estimate ships only if it rejects\n"
"% the ported value and is positive and significant; else the ported value stays. [superseded 2026-11-17, row USR] the ported 0.5 on the percent gap.\n"
"usr_y = iu - m7_ib; usr_X = [[NaN; pg(1:end-1)], [NaN; yv(1:end-1)]];\n"
"usr_k = find(m7_kr(:) >= 1995*4 & isfinite(usr_y) & all(isfinite(usr_X), 2) & [false; fin(1:end-1)] & [false; isfinite(usr_y(1:end-1))]);\n"
"assert(numel(usr_k) >= 100, 'financial ROW USR: only %d quarters', numel(usr_k));\n"
"usr_XX = usr_X(usr_k, :); usr_b = usr_XX \\ usr_y(usr_k); usr_e = usr_y(usr_k) - usr_XX*usr_b; usr_Q = inv(usr_XX'*usr_XX); usr_S = (usr_XX.*usr_e)'*(usr_XX.*usr_e);\n"
"for usr_L = 1:4, usr_G = (usr_XX(usr_L+1:end, :).*usr_e(usr_L+1:end))'*(usr_XX(1:end-usr_L, :).*usr_e(1:end-usr_L)); usr_S = usr_S + (1 - usr_L/5)*(usr_G + usr_G'); end\n"
"usr_se = sqrt(diag(usr_Q*usr_S*usr_Q)); usr_port = port_f.au_beta_i_us;\n"
"if abs((usr_b(2) - usr_port)/usr_se(2)) >= 1.96 && usr_b(2)/usr_se(2) >= 1.96\n"
"    port_f.au_beta_i_us = usr_b(2); set_param_value('au_beta_i_us', usr_b(2));\n"
"    usr_tag = sprintf('ESTIMATED (ROW USR, programme A3: the rule''s own form on the funds rate, %d obs from 1995Q1, NW t %.2f; t against the ported %.2f: %.2f)', numel(usr_k), usr_b(2)/usr_se(2), usr_port, (usr_b(2) - usr_port)/usr_se(2));\n"
"else\n"
"    usr_tag = sprintf('PORTED (ROW USR: the estimate %+.4f, NW t %.2f, does not reject it, t %.2f, or is not positive and significant)', usr_b(2), usr_b(2)/usr_se(2), (usr_b(2) - usr_port)/usr_se(2));\n"
"end\n"
"fprintf('financial ROW USR: US rule on data -- inflation gap %+.4f (NW t %.2f; ported %.2f kept), output gap %+.4f (NW t %.2f; t against the ported %.2f: %.2f) -> au_beta_i_us %.4f\\n', ...\n"
"    usr_b(1), usr_b(1)/usr_se(1), port_f.au_alpha_i_us, usr_b(2), usr_b(2)/usr_se(2), usr_port, (usr_b(2) - usr_port)/usr_se(2), pval('au_beta_i_us'));\n")
t = sub(t, old, new, 'estimation')
old = "fprintf(fid, '  worst |auspac - production| over the twelve = %.3e\\n', fworst);\n"
new = (old +
"fprintf(fid, '  (the list above prints the SHIPPED values; the port check was taken before ROW USR, which then set:)\\n');\n"
"fprintf(fid, '  %-24s = %+.10f   <- %s\\n', 'au_beta_i_us', pval('au_beta_i_us'), usr_tag);\n")
t = sub(t, old, new, 'report')
open(f, 'w', encoding='utf-8').write(t)
print('row USR applied in %s' % f)
