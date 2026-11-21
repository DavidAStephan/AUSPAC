#!/usr/bin/env python3
"""apply_DW2.py [--root <tree>] -- ROW DW2 (ruling R454 item 2, the principal 2026-11-19; register §1.-1190): THE MCE DWELLING REAL RATES ARE EX-ANTE.

THE DEFECT (register §1.-1188, read 3). Row DW1 gave the two dwelling real rates (AU_UC_TREND, AU_DLN_PH) the form  i(t-1) - E(t-1)[pi(t)].  R0 and HY
read the belief layer's expectation for E. Full MCE (R370) wrote AU_PI_GAP itself, on the argument that under perfect foresight the expectation
formed at t-1 of quarter t's inflation IS quarter t's inflation. That holds in every quarter but the one a surprise lands in: there the law read
the shock quarter's REALISED inflation as if it had been expected the quarter before (a cost push: a real rate of -1.87 pp nobody held, house
prices +0.8 %, dwellings +0.46 % at Q5 where R0 and HY fall).

THE ROW. One MCE-only state,  AU_PIE_DW = AU_PI_GAP(+1)  (the expectation formed in quarter t of next quarter's inflation gap), and the two laws read
AU_PIE_DW(-1). After the shock quarter this is the old form exactly (AU_PIE_DW(-1) = AU_PI_GAP). In the shock quarter the law reads the expectation
held BEFORE the shock: the state's initial column. That column is the launch quarter's realised inflation gap, which is what R0's law reads in
quarter 1 on its no-shock path (X_AU_PIWEDGE_L(1) + AU_BS_PI_GAP(0) = AU_PI_GAP(0), auspac_baseline ROW DW1). A surprise step k >= 2 of the
scenario tool takes it from the realised path (pf_solve_auspac's initAll, ROW PC1b), i.e. the expectation formed the quarter before the surprise.
Consumption's real rate already reads the lead (review row 4.1) and is not touched. R0 and HY are not touched (HY keeps belief expectations).

Two files, each anchor asserted exactly once; re-running on an applied tree stops."""
import os, sys
root = sys.argv[sys.argv.index('--root') + 1] if '--root' in sys.argv else os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..', '..', '..', '..'))


def rep(t, a, b, what):
    assert t.count(a) == 1, 'apply_DW2 (%s): anchor count %d: %s' % (what, t.count(a), a[:80]); return t.replace(a, b)


# ---- 1. the generator: the state, and the two laws read its lag
p = os.path.join(root, 'auspac', 'model', 'build_joint_mce.m'); t = open(p, encoding='utf-8').read()
assert 'AU_PIE_DW' not in t, 'apply_DW2: already applied (build_joint_mce.m)'
t = rep(t, "    dwn = '(au_dwei_on*AU_PI_GAP+(1-au_dwei_on)*AU_PI_GAP(-1))';\n",
        "    % ⭐ ROW DW2 (R454 item 2, register §1.-1190): the expectation is carried as a STATE, AU_PIE_DW = AU_PI_GAP(+1), and the laws read its lag.\n"
        "    % [superseded 2026-11-19, ROW DW2] the laws read AU_PI_GAP itself: right in every quarter but the one a surprise lands in, where the shock\n"
        "    % quarter's realised inflation was read as if expected the quarter before (register §1.-1188 read 3: a cost push gave a real rate of\n"
        "    % -1.87 pp nobody held and MCE dwellings ROSE). With the state the shock quarter reads the expectation held before the shock (its initial\n"
        "    % column: the launch quarter's realised gap, R0's own quarter-1 value, set in pf_solve_auspac); every later quarter is the old form.\n"
        "    dwn = '(au_dwei_on*AU_PIE_DW(-1)+(1-au_dwei_on)*AU_PI_GAP(-1))';\n", 'the MCE deflator')
t = rep(t, "    assert(numel(kxw) == 1, 'build_joint_mce R370: expected ONE X_AU_PIWEDGE_L declaration, found %d', numel(kxw)); lines(kxw) = [];\n",
        "    assert(numel(kxw) == 1, 'build_joint_mce R370: expected ONE X_AU_PIWEDGE_L declaration, found %d', numel(kxw)); lines(kxw) = [];\n"
        "    newvars = [newvars(:); {'AU_PIE_DW'}];   % ROW DW2: declared and defined with the PAC states below\n"
        "    neweqs  = [neweqs(:); {sprintf('\\t[blockname='''',name=''AU_PIE_DW'']\\n\\tAU_PIE_DW =  AU_PI_GAP(+1);\\n')}];\n"
        "    nrw     = numel(newvars);\n", 'the state')
open(p, 'w', encoding='utf-8').write(t)

# ---- 2. the solve: the state's initial column
p = os.path.join(root, 'auspac', 'model', 'pf_solve_auspac.m'); t = open(p, encoding='utf-8').read()
assert 'AU_PIE_DW' not in t, 'apply_DW2: already applied (pf_solve_auspac.m)'
t = rep(t, "% ROW PC1b (register §1.-783): a problem launched from a REALISED path (a surprise / partial-credibility step k >= 2) takes EVERY\n",
        "% ROW DW2 (R454 item 2, register §1.-1190): AU_PIE_DW (the MCE dwelling real rates' expected inflation, = AU_PI_GAP(+1)) is an MCE-only STATE,\n"
        "% so the by-name map carries no history for it. Its initial column is the expectation held at launch of quarter 1's inflation gap: the\n"
        "% launch quarter's REALISED gap, the value R0's law reads in quarter 1 on its no-shock path (auspac_baseline ROW DW1). Set after the\n"
        "% guess and the mapped history, before PC1b's realised-path override (a surprise step reads the expectation formed the quarter before).\n"
        "ipd = find(strcmp(M_.endo_names, 'AU_PIE_DW'), 1);\n"
        "if ~isempty(ipd)\n"
        "    ipg = find(strcmp(M_.endo_names, 'AU_PI_GAP'), 1); assert(numel(ipg) == 1, 'pf_solve_auspac ROW DW2: AU_PI_GAP is not in the forward model');\n"
        "    oo.endo_simul(ipd, 1:a.mlP) = oo.endo_simul(ipg, 1:a.mlP);\n"
        "end\n"
        "% ROW PC1b (register §1.-783): a problem launched from a REALISED path (a surprise / partial-credibility step k >= 2) takes EVERY\n", 'the initial column')
open(p, 'w', encoding='utf-8').write(t)
print('apply_DW2: applied to', root)
