#!/usr/bin/env python3
"""apply_10_0.py -- ROW 10.0 (harness, filed 2026-09-14 by row 10.1's smoke test): a STATED terminal condition for forward PV states.
MEASURED NEED: with 10.1's forward AU_PV_YH the 2T ramp seed EXPLODES (AU_YH_RATIO 5.7, AU_HH_COR 3e7 by Q300) and the T=200 'solve'
is already unbounded (AU_HH_COR x15 between Q150 and Q200). The forward PV's T+1 column has NO rule: it is whatever the warm start
carried, and pf_grow_continue extrapolates positive series GEOMETRICALLY (up to 5 %/q), which drives the path onto the explosive root.
PE_MCE_* states (termPE) and lead auxiliaries (the flat rule) already have stated conditions; forward PVs did not.
RULE: every endogenous named AU_PV_* that CARRIES A LEAD in the compiled model is set to 0 at T+1 -- production's own stated fixed
point for every forward pv_* branch ("cycle-anchored -> fixed point 0", au_pac.mod:2866; "SS-exact zeros", :3465). Variables without
a lead (the R0 literals) are untouched, so R0 and every build without a forward PV is byte-identical.
Usage: python3 apply_10_0.py --root <root> [--apply]"""
import argparse, os, sys
ap = argparse.ArgumentParser(); ap.add_argument('--root', required=True); ap.add_argument('--apply', action='store_true'); A = ap.parse_args()
P = os.path.join(os.path.abspath(A.root), 'auspac', 'model', 'pf_solve_auspac.m')
OLD = """if isfield(opt, 'termPE') && ~isempty(opt.termPE)
    oo.endo_simul(a.ipe, end) = opt.termPE(:);
else
    oo.endo_simul(a.ipe, end) = 0;
end
"""
NEW = """if isfield(opt, 'termPE') && ~isempty(opt.termPE)
    oo.endo_simul(a.ipe, end) = opt.termPE(:);
else
    oo.endo_simul(a.ipe, end) = 0;
end
% ⭐ ROW 10.0 (2026-09-14): a STATED terminal condition for FORWARD PV states. Every AU_PV_* that carries a lead in the compiled model
% (the forward branches written by build_joint_mce: rows 9.2, 10.1, 10.2) is pinned to 0 at T+1 -- production's own fixed point for
% every forward pv_* ("cycle-anchored -> fixed point 0", au_pac.mod:2866). MEASURED NEED: without it the T+1 column is the warm start's
% geometric extrapolation and row 10.1's 2T seed exploded (AU_HH_COR 3e7). No lead => untouched (R0 literals, fin-OFF builds).
if M_.maximum_lead > 0 && ~isempty(M_.lead_lag_incidence)
    ipvf = find(startsWith(M_.endo_names(:), 'AU_PV_') & M_.lead_lag_incidence(end, :)' > 0);   % last ROW = the lead
    oo.endo_simul(ipvf, end) = 0;
end
"""
s = open(P, encoding='utf-8').read()
if s.count(NEW) == 1: print('NOOP'); sys.exit(0)
assert s.count(OLD) == 1, 'anchor count %d' % s.count(OLD)
s = s.replace(OLD, NEW)
if A.apply: open(P, 'w', encoding='utf-8').write(s); print('APPLIED')
else: print('DRY RUN OK')
