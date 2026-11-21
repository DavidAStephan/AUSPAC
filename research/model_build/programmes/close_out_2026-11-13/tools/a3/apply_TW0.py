#!/usr/bin/env python3
"""apply_TW0.py --root <tree> -- ROW TW0 (the household framework review; ruling R457, the principal, 2026-11-19: "transfers first then test the
others"; data test tools/a3/hh_sr_t0.m, report evidence/a3/hh/stage2/HH_SR_T0.txt).

THE CONSUMPTION HOST'S TRANSFERS LEG IS IMPOSED 0. The host carried the lagged change of the real transfers gap at au_c_trwb = +0.0309 (the
frozen reference's wage-bill loading 0.18 times the transfers-to-labour income ratio: never estimated). In the host's own frame on AUSPAC's
history, ex-2020-21, the estimate is -0.022 (OLS t -2.9, Newey-West t -4.3): SIGNIFICANT WITH THE OPPOSITE SIGN, the imposed value rejected at
t -6.9. No timing rescues it (current-quarter change -0.002, t -0.3). The rule row CF0 used for the two cash-flow legs (keep an estimate only if
it is significant WITH the theory sign; otherwise zero and disclose) gives zero: the negative sign reads as transfers rising in downturns, not
as households cutting spending when paid. The leg stays written in the host; remove the name from g8_imp0 to switch it back on. Not gap form:
the host's residual history moves, so the row needs the pilot and the launch recalibration. Refuses without --root; refuses if applied."""
import os, sys
a = sys.argv[1:]
if len(a) < 2 or a[0] != '--root' or not os.path.isdir(a[1]): sys.exit('usage: apply_TW0.py --root <tree>  (REFUSED: no --root)')
f = os.path.join(a[1], 'auspac', 'blocks', 'consumption.m'); t = open(f, encoding='utf-8').read()
if 'ROW TW0' in t: sys.exit('REFUSED: row TW0 is already applied')
assert 'ROW CF0' in t, 'apply_TW0: row CF0 must be applied first (the imposed-zero list is its)'


def sub(t, old, new, what):
    assert t.count(old) == 1, 'apply_TW0 %s: anchor occurs %d times: %s' % (what, t.count(old), old[:80])
    return t.replace(old, new)


t = sub(t, "g8_imp0   = {'au_c_dsr', 'au_c_dep'};\n",
        "% ⭐ ROW TW0 (ruling R457, the principal 2026-11-19; research/model_build/programmes/close_out_2026-11-13/evidence/a3/hh/stage2/HH_SR_T0.txt): the\n"
        "% transfers leg is IMPOSED 0 as well. Its loading was the reference's wage-bill loading times an income ratio, never estimated; in this host's own\n"
        "% frame, ex-2020-21, the estimate is -0.022 (OLS t -2.9, Newey-West t -4.3) and the imposed +0.0309 is rejected (t -6.9): significant with the\n"
        "% opposite sign, so by row CF0's rule it is zero and disclosed.\n"
        "g8_imp0   = {'au_c_dsr', 'au_c_dep', 'au_c_trwb'};\n", 'the imposed list')
t = sub(t, "    fprintf('ROW CF0: au_c_dsr and au_c_dep IMPOSED 0 (production %+.6g, %+.6g overridden; unidentified and wrong-signed on AUSPAC history)\\n', port.au_c_dsr, port.au_c_dep);\n",
        "    fprintf('ROW CF0: au_c_dsr and au_c_dep IMPOSED 0 (production %+.6g, %+.6g overridden; unidentified and wrong-signed on AUSPAC history)\\n', port.au_c_dsr, port.au_c_dep);\n"
        "    fprintf('ROW TW0: au_c_trwb IMPOSED 0 (the ported %+.6g overridden; the host-frame estimate is significant with the opposite sign)\\n', port.au_c_trwb);\n", 'the landed print')
t = sub(t, "        fprintf(fid, '  %-12s = %+.16g   <- IMPOSED 0 (ROW CF0): production %s = %+.6g overridden; unidentified and wrong-signed in this host''s frame on AUSPAC history\\n', g8names{k}, pval(g8names{k}), g8prov{k}, port.(g8names{k}));\n",
        "        g8why = 'ROW CF0): production %s = %+.6g overridden; unidentified and wrong-signed in this host''s frame on AUSPAC history';\n"
        "        if strcmp(g8names{k}, 'au_c_trwb'), g8why = 'ROW TW0): production %s = %+.6g overridden; the host-frame estimate ex-2020-21 is -0.022 (t -2.9), the imposed value rejected (t -6.9)'; end\n"
        "        fprintf(fid, ['  %-12s = %+.16g   <- IMPOSED 0 (' g8why '\\n'], g8names{k}, pval(g8names{k}), g8prov{k}, port.(g8names{k}));\n", 'the report')
open(f, 'w', encoding='utf-8').write(t)
print('row TW0 applied in', f)
