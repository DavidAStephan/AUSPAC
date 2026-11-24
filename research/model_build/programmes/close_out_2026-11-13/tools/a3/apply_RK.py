#!/usr/bin/env python3
"""apply_RK.py -- ROW RK (2026-11-22, the review after batch TR2): the relative price of capital goods in the business user cost is RE-BASED AT THE
LAUNCH, the rule of rows SP.LD2a / SP.LD3a. One edit, auspac/parity/auspac_baseline.m: an add-factor -au_rkb_rpk*AU_RP_K(launch)/100 on res_AU_RKB_GAP.
AUSPAC_REBASE_RPK=0 in the environment disables it (the model before the row).
    python3 apply_RK.py --root <tree>          apply to a tree
    python3 apply_RK.py <workspace joint>      the run_dev.sh DEV_PATCH form: the tree is two folders above the joint
Every anchor is asserted; it stops if the row is already there."""
import os, sys
if sys.argv[1] == '--root': ROOT = os.path.abspath(sys.argv[2])
else: ROOT = os.path.abspath(os.path.join(os.path.dirname(sys.argv[1]), '..', '..'))
p = os.path.join(ROOT, 'auspac', 'parity', 'auspac_baseline.m'); t = open(p, encoding='utf-8').read()
assert 'ROW RK' not in t, 'ROW RK is already in ' + p
anc = "    % ⭐⭐ ROW SP.LD5a (R346, register §1.-1031; PREREG_SP_LD5a.md): THE LAUNCH REAL EXCHANGE RATE IS HELD"
assert t.count(anc) == 1, 'anchor (ROW SP.LD5a) occurs %d times' % t.count(anc)
new = (
"    % ⭐⭐ ROW RK (2026-11-22): THE RELATIVE PRICE OF CAPITAL GOODS IN THE USER COST IS RE-BASED AT THE LAUNCH -- the SP.LD2a / SP.LD3a rule. AU_RP_K is centred on the\n"
"    % FIRST history quarter (financial.m, au_rpk_launch) and capital goods have cheapened since: at the launch it reads about -50 log points. The user-cost\n"
"    % history is data and does not carry that level, so the law's history residual absorbs it. Zeroed at the launch, the term au_rkb_rpk*AU_RP_K/100 pulled\n"
"    % AU_RKB_GAP from -0.07 to -1.17 within five years (steady-state user cost 2.47 % a quarter) and the business-investment target up 0.25 log points.\n"
"    % The host carries the add-factor -au_rkb_rpk*AU_RP_K(launch)/100, so only the CHANGE of the relative price from the launch moves the user cost.\n"
"    % OUTSIDE the demand loop. AUSPAC_REBASE_RPK=0 disables it.\n"
"    jrk = find(strcmp(exon, 'res_AU_RKB_GAP'), 1);\n"
"    if ~isempty(jrk) && ~strcmp(getenv('AUSPAC_REBASE_RPK'), '0')\n"
"        Grk = dbase_full{'AU_RP_K'}(last).data;\n"
"        assert(isfinite(Grk), 'auspac_baseline ROW RK: no finite launch-quarter AU_RP_K');\n"
"        afrk = -M_.params(strcmp(M_.param_names, 'au_rkb_rpk')) * Grk/100; X0(:, jrk) = X0(:, jrk) + afrk;\n"
"        fprintf('  %-14s G = %+8.4f  the relative price of capital goods re-based at the launch (ROW RK): add-factor %+.6f on res_AU_RKB_GAP\\n', 'AU_RP_K', Grk, afrk);\n"
"    end\n")
open(p, 'w', encoding='utf-8').write(t.replace(anc, new + anc))
print('ROW RK applied to %s: auspac_baseline.m, the launch re-base of AU_RP_K in the user cost' % ROOT)
