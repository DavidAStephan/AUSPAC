#!/usr/bin/env python3
"""apply_CF0.py --root <tree> -- programme A3, audit 3 finding 12, the consumption part (2026-11-17; ruling R448; data test
tools/a3/cl_consumption_t0.m, report evidence/a3/cl_consumption_t0.txt).

ROW CF0. The consumption host carried two cash-flow legs, the changes of the debt-service and deposit-income gaps, at the frozen reference's
impact loadings (its own notes: "insig, right-signed" and a calibration), while the host's speed beside them was re-estimated. In the host's
own frame on AUSPAC's history neither is identified and both are WRONG-signed (debt service +0.004 per pp, t +1.0; deposits -0.002, t -0.2;
ex-2020-21; the full sample |t| below 0.3), as in the two earlier reads (SP.D2, the 2026-10-30 Tier 0). No reference model carries either
leg. Both loadings are IMPOSED 0 and disclosed; the transfers leg (au_c_trwb) is untouched. The legs stay written in the host, so a later
estimate can switch them back on by removing the two names from g8_imp0. Not gap form: the host's residual history moves, so the row
needs the pilot and the launch recalibration. Refuses without --root; refuses if applied."""
import os, sys
a = sys.argv[1:]
if len(a) < 2 or a[0] != '--root' or not os.path.isdir(a[1]): sys.exit('usage: apply_CF0.py --root <tree>  (REFUSED: no --root)')
f = os.path.join(a[1], 'auspac', 'blocks', 'consumption.m'); t = open(f, encoding='utf-8').read()
if 'ROW CF0' in t: sys.exit('REFUSED: row CF0 is already applied')
def sub(t, old, new, what):
    assert t.count(old) == 1, 'apply_CF0 %s: anchor occurs %d times: %s' % (what, t.count(old), old[:80])
    return t.replace(old, new)
t = sub(t, "g8names   = {'au_c_dsr', 'au_c_dep', 'au_c_trwb'};\n",
        "g8names   = {'au_c_dsr', 'au_c_dep', 'au_c_trwb'};\n"
        "% ⭐ ROW CF0 (programme A3, audit 3 finding 12; ruling R448; research/model_build/programmes/close_out_2026-11-13/evidence/a3/cl_consumption_t0.txt): the\n"
        "% debt-service and deposit-income legs are IMPOSED 0. Production's loadings were impact values it marked insignificant; in this host's own frame on\n"
        "% AUSPAC's history both are unidentified and wrong-signed (debt service +0.004 per pp, t +1.0; deposits -0.002, t -0.2; ex-2020-21), as in the two\n"
        "% earlier reads, and no reference model carries either leg. The legs stay written in the host: remove a name from g8_imp0 to switch it back on.\n"
        "g8_imp0   = {'au_c_dsr', 'au_c_dep'};\n", 'the imposed list')
t = sub(t, "    if ismember(g8names{k}, g8_zero)\n        set_param_value(g8names{k}, 0);\n",
        "    if ismember(g8names{k}, g8_zero) || ismember(g8names{k}, g8_imp0)   % ROW CF0: the two imposed zeros\n        set_param_value(g8names{k}, 0);\n", 'the set loop')
t = sub(t, "    assert(all(cellfun(@(n) pval(n) ~= 0, g8names)), ...\n        'STEP G2: a wired host cash-flow leg is EXACTLY zero -- the port did not land.');\n",
        "    assert(all(cellfun(@(n) pval(n) ~= 0, setdiff(g8names, g8_imp0))), ...\n        'STEP G2: a wired host cash-flow leg is EXACTLY zero -- the port did not land.');\n"
        "    assert(all(cellfun(@(n) pval(n) == 0, g8_imp0)), 'ROW CF0: an imposed-zero cash-flow leg is not zero.');\n"
        "    fprintf('ROW CF0: au_c_dsr and au_c_dep IMPOSED 0 (production %+.6g, %+.6g overridden; unidentified and wrong-signed on AUSPAC history)\\n', port.au_c_dsr, port.au_c_dep);\n", 'the landed assert')
t = sub(t, "    fprintf(fid, '  %-12s = %+.16g   <- production %s%s\\n', g8names{k}, pval(g8names{k}), ...\n"
           "            g8prov{k}, repmat('   [ZEROED: AUSPAC_S7G2_OFF probe]', 1, double(ismember(g8names{k}, g8_zero))));\n",
        "    if ismember(g8names{k}, g8_imp0) && ~ismember(g8names{k}, g8_zero)   % ROW CF0\n"
        "        fprintf(fid, '  %-12s = %+.16g   <- IMPOSED 0 (ROW CF0): production %s = %+.6g overridden; unidentified and wrong-signed in this host''s frame on AUSPAC history\\n', g8names{k}, pval(g8names{k}), g8prov{k}, port.(g8names{k}));\n"
        "        continue\n"
        "    end\n"
        "    fprintf(fid, '  %-12s = %+.16g   <- production %s%s\\n', g8names{k}, pval(g8names{k}), ...\n"
        "            g8prov{k}, repmat('   [ZEROED: AUSPAC_S7G2_OFF probe]', 1, double(ismember(g8names{k}, g8_zero))));\n", 'the report')
open(f, 'w', encoding='utf-8').write(t); print('apply_CF0: row CF0 in %s' % f)
