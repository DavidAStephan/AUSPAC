#!/usr/bin/env python3
"""apply_IGE.py --root <tree> -- programme A3, audit 3 finding 8 (2026-11-17; ruling R448; data test tools/a3/fiscal_ig_t0.m).

ROW IGE. The public-investment law diff(log(AU_IG)) = g + au_rho_ig*(lagged growth - g) + au_b_ig*(target - level) carried the frozen
reference's pair, whose roots are complex (0.9 +- 0.2i): an impulse overshot threefold and then undershot by a third. Row F1 removed the
same pair from government consumption. On AUSPAC's history the momentum is NEGATIVE and significant (-0.32, t -4.8; against the ported
value t -17.8) and the error correction 0.07 to 0.08 (t 2.8; not different from the ported value): the block now ESTIMATES both, by OLS of
the law in its own form over its range, asserts real stable roots, and sets them after the exact port. The level normalisation
au_ig_tar_const is the data stage's and is not re-estimated. Not gap form: the no-shock path of public investment changes, so the row
needs the pilot and the launch recalibration. Refuses without --root; refuses if applied."""
import os, sys
a = sys.argv[1:]
if len(a) < 2 or a[0] != '--root' or not os.path.isdir(a[1]): sys.exit('usage: apply_IGE.py --root <tree>  (REFUSED: no --root)')
f = os.path.join(a[1], 'auspac', 'blocks', 'fiscal.m'); t = open(f, encoding='utf-8').read()
if 'ROW IGE' in t: sys.exit('REFUSED: row IGE is already applied')
def sub(t, old, new, what):
    assert t.count(old) == 1, 'apply_IGE %s: anchor occurs %d times: %s' % (what, t.count(old), old[:80])
    return t.replace(old, new)
anc = "assert(f5worst < 1e-12, 'fiscal: TIER B port failed, worst |diff| %.3e on %s', f5worst, f5worstname);\n"
est = r"""% ⭐ ROW IGE (programme A3, audit 3 finding 8; ruling R448; research/model_build/programmes/close_out_2026-11-13/tools/a3/fiscal_ig_t0.m): the two speeds of
% the public-investment law are ESTIMATED on AUSPAC's history and set HERE, after the exact port above (a declared override, like ROW FC2). Production's
% pair gave the law complex roots (an impulse overshot threefold, then undershot by a third); ROW F1 removed the same pair from government consumption.
% OLS of the law in its own form over the block's range, with a constant (au_ig_tar_const is the data stage's normalisation and is not re-estimated).
assert(all(ismember({'AU_IG', 'AU_QN_G_TARGET'}, dbase.name)), 'ROW IGE: the dbase lacks AU_IG or AU_QN_G_TARGET');
ige_g  = pval('au_g_g')/100;   % %/q -> fraction (the /100 bridge)
ige_l  = log(dbase.AU_IG(rangeOLS).data); ige_l1 = log(dbase.AU_IG(rangeOLS-1).data); ige_l2 = log(dbase.AU_IG(rangeOLS-2).data);
ige_t1 = dbase.AU_QN_G_TARGET(rangeOLS-1).data;
ige_y  = (ige_l - ige_l1) - ige_g; ige_X = [ones(numel(ige_y), 1), (ige_l1 - ige_l2) - ige_g, ige_t1 - ige_l1];
ige_k  = isfinite(ige_y) & all(isfinite(ige_X), 2); ige_b = ige_X(ige_k, :)\ige_y(ige_k);
ige_e  = ige_y(ige_k) - ige_X(ige_k, :)*ige_b; ige_se = sqrt(diag(((ige_e'*ige_e)/(sum(ige_k) - 3))*inv(ige_X(ige_k, :)'*ige_X(ige_k, :)))); %#ok<MINV>
ige_port = [pval('au_rho_ig'), pval('au_b_ig')]; ige_T = sum(ige_k);
ige_r = roots([1, -(1 + ige_b(2) - ige_b(3)), ige_b(2)]);
assert(ige_T >= 100 && ige_b(3) > 0 && all(abs(imag(ige_r)) < 1e-12) && all(abs(ige_r) < 1), ...
    'ROW IGE: the estimated public-investment law is not a stable law with real roots (T %d, momentum %+.4f, error correction %+.4f)', ige_T, ige_b(2), ige_b(3));
set_param_value('au_rho_ig', ige_b(2)); set_param_value('au_b_ig', ige_b(3));
assert(pval('au_rho_ig') == ige_b(2) && pval('au_b_ig') == ige_b(3), 'ROW IGE: the estimates did not land');
ige_tp = (ige_b(2:3)' - ige_port)./ige_se(2:3)';
fprintf('ROW IGE: au_rho_ig %+.4f -> %+.4f (t %+.2f; against the ported value t %+.2f), au_b_ig %+.4f -> %+.4f (t %+.2f; against the ported value t %+.2f); roots %+.4f, %+.4f; T %d\n', ...
    ige_port(1), ige_b(2), ige_b(2)/ige_se(2), ige_tp(1), ige_port(2), ige_b(3), ige_b(3)/ige_se(3), ige_tp(2), ige_r(1), ige_r(2), ige_T);
"""
t = sub(t, anc, anc + est, 'estimate')
anc2 = "fprintf(fid, '    and a one-quarter res_AU_G overshot 32 %% below baseline; the class G shock is an AR(1) in the level (FR-BDF s4.4).\\n');\n"
rep = ("fprintf(fid, 'estimated (ROW IGE, programme A3): the public-investment law, OLS in its own form, T %d\\n', ige_T);\n"
       "fprintf(fid, '  %-24s = %+.10f   <- ESTIMATED (ROW IGE): t %+.2f; the ported momentum is rejected (t %+.2f against it)\\n', 'au_rho_ig', pval('au_rho_ig'), ige_b(2)/ige_se(2), ige_tp(1));\n"
       "fprintf(fid, '  %-24s = %+.10f   <- ESTIMATED (ROW IGE): t %+.2f; t %+.2f against the ported value\\n', 'au_b_ig', pval('au_b_ig'), ige_b(3)/ige_se(3), ige_tp(2));\n"
       "fprintf(fid, '    roots of the law %+.4f and %+.4f (the ported pair: complex, 0.9 +- 0.2i)\\n', ige_r(1), ige_r(2));\n")
t = sub(t, anc2, anc2 + rep, 'report')
open(f, 'w', encoding='utf-8').write(t); print('apply_IGE: row IGE in %s' % f)
