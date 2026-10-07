#!/usr/bin/env python3
"""apply_7_5i.py -- ROW 7.5(i): the LEAD AUXILIARIES' terminal condition becomes a STATED ONE-STEP FIXED POINT on the SOLVED path.
Driver row 7.5(i): "AU_I_GAP(T+1) from a one-step fixed point on the solved AU_I_GAP(T)". Register §1.-429 (row 10.4's revert) names it.
THE DEFECT IT REPAIRS [stated, pf_solve_auspac.m:198-211 at HEAD]: the pre-registered FLAT rule sets every AUX_ENDO_LEAD_* terminal to the led
variable's own column T+1 -- and that column is NEVER SOLVED (sim1 writes only 1..T, §1.-81), so it is the GUESS's value. Two consequences
[inferred, measured by this row's smoke]: (a) two guesses give two terminal conditions (W1 A-vs-B 8.9e-5 at L86A); (b) a permanent-shock solve
seeded from the no-shock path carries the no-shock policy gap as its terminal (W3e PE_MCE_AU_IB_NM 0.387 at L86A).
THE RULE (default 'fp'): y_root(T+1) = y_root(T) and every lead auxiliary of depth h carries y_root(T+1+h) = y_root(T), with y_root(T) the
SOLVED value -- iterated inside the call (the 10.0b PESTAR device) with one Newton step per boundary update, to 1e-14. Negative controls
(opt.maxit without opt.polish) get ONE pass and NO step (L83A). opt.leadterm 'flat'/'ar' stay reachable, byte-for-byte, for attribution.
A no-op on a build with no lead auxiliaries (fin-OFF MCE, R0). Usage: python3 apply_7_5i.py --root <repo-root> [--apply]"""
import argparse, os
ap = argparse.ArgumentParser(); ap.add_argument('--root', required=True); ap.add_argument('--apply', action='store_true'); A = ap.parse_args()
P = os.path.join(os.path.abspath(A.root), 'auspac', 'model', 'pf_solve_auspac.m')
E = [
# 1. resolve the chains ONCE; 'flat'/'ar' keep their pre-loop assignment; 'fp' is assigned inside the fixed-point loop
("""    leadterm = 'flat'; leadrho = 1;
    if isfield(opt, 'leadterm') && ~isempty(opt.leadterm), leadterm = opt.leadterm; end
    if strcmp(leadterm, 'ar'), leadrho = opt.leadrho; end
    isLead = [M_.aux_vars.type] == 0;              % Dynare type 0 = endogenous lead
    for av = M_.aux_vars(isLead)""",
"""    % ⭐ ROW 7.5(i) (2026-09-15): DEFAULT 'fp' -- the one-step FIXED POINT on the SOLVED path: y_root(T+1) = y_root(T) and every lead
    % auxiliary carries y_root(T) too, assigned INSIDE the terminal fixed-point loop below. [superseded] DEFAULT 'flat' copied the led
    % variable's column T+1, which sim1 never solves -- the GUESS's value: two guesses gave two terminals (L86A W1 8.9e-5) and a permanent
    % shock seeded from the no-shock path kept the no-shock policy gap (L86A W3e 0.387). 'flat' and 'ar' stay reachable for attribution.
    leadterm = 'fp'; leadrho = 1;
    if isfield(opt, 'leadterm') && ~isempty(opt.leadterm), leadterm = opt.leadterm; end
    assert(any(strcmp(leadterm, {'fp', 'flat', 'ar'})), 'pf_solve_auspac: unknown opt.leadterm ''%s''', leadterm);
    if strcmp(leadterm, 'ar'), leadrho = opt.leadrho; end
    isLead = [M_.aux_vars.type] == 0;              % Dynare type 0 = endogenous lead
    for av = M_.aux_vars(isLead)"""),
("""        assert(~isempty(src), 'pf_solve_auspac: cannot resolve lead auxiliary %s', av.orig_expr);
        oo.endo_simul(av.endo_index, end) = leadrho^depth * oo.endo_simul(src, end);
    end
end""",
"""        assert(~isempty(src), 'pf_solve_auspac: cannot resolve lead auxiliary %s', av.orig_expr);
        ilaux(end+1) = av.endo_index; ilsrc(end+1) = src;                          %#ok<AGROW>
        if ~strcmp(leadterm, 'fp'), oo.endo_simul(av.endo_index, end) = leadrho^depth * oo.endo_simul(src, end); end
    end
    if ~strcmp(leadterm, 'fp'), ilaux = []; ilsrc = []; end
end
ilroot = unique(ilsrc);"""),
# 2. declare the index vectors before the aux block (so a model with no aux_vars leaves them empty)
("""if isfield(M_, 'aux_vars') && ~isempty(M_.aux_vars)
    % ⚠ Dynare 7 lead auxiliaries carry NO orig_index""",
"""ilaux = []; ilsrc = [];                            % ROW 7.5(i): lead auxiliaries and their resolved roots ('fp' only)
if isfield(M_, 'aux_vars') && ~isempty(M_.aux_vars)
    % ⚠ Dynare 7 lead auxiliaries carry NO orig_index"""),
# 3. the loop runs when EITHER forward terminal exists, and assigns the lead terminal from the solved column T
("""ntermfp = 0;
for kfp = 1:(1 + 20*~isempty(iyhT))
if ~isempty(iyhT), oo.endo_simul(iyhT, end) = oo.endo_simul(iyhD, end-1); end
oo = perfect_foresight_solver(M_, options_, oo);""",
"""ntermfp = 0; hasfp = ~isempty(iyhT) || ~isempty(ilaux);   % ROW 7.5(i): the lead auxiliaries join the 10.0b fixed point
for kfp = 1:(1 + 20*hasfp)
if ~isempty(iyhT), oo.endo_simul(iyhT, end) = oo.endo_simul(iyhD, end-1); end
if ~isempty(ilaux)
    oo.endo_simul(ilroot, end) = oo.endo_simul(ilroot, end-1);          % y_root(T+1) = SOLVED y_root(T)
    oo.endo_simul(ilaux, end)  = oo.endo_simul(ilsrc, end-1);           % each lead aux carries y_root(T+1+h) = y_root(T)
end
oo = perfect_foresight_solver(M_, options_, oo);"""),
("""if isempty(iyhT) || ~polish, break; end   % ⛔ NEGATIVE CONTROLS""",
 """if ~hasfp || ~polish, break; end   % ⛔ NEGATIVE CONTROLS"""),
("""ntermfp = kfp;
if abs(oo.endo_simul(iyhD, end-1) - oo.endo_simul(iyhT, end)) <= 1e-14 * max(1, abs(oo.endo_simul(iyhD, end-1))), break; end
end""",
"""ntermfp = kfp;
fpmv = 0;                                                               % ROW 7.5(i): the worst boundary move over EVERY fixed-point terminal
if ~isempty(iyhT), fpmv = abs(oo.endo_simul(iyhD, end-1) - oo.endo_simul(iyhT, end)) / max(1, abs(oo.endo_simul(iyhD, end-1))); end
if ~isempty(ilaux)
    fpmv = max([fpmv; abs(oo.endo_simul(ilsrc, end-1) - oo.endo_simul(ilaux, end)) ./ max(1, abs(oo.endo_simul(ilsrc, end-1)))]);
end
if fpmv <= 1e-14, break; end
end"""),
("""d.termfp = ntermfp;""",
 """d.termfp = ntermfp;
d.nleadfp = numel(ilaux);                                               % ROW 7.5(i): lead auxiliaries on the fixed-point terminal (0 = no-op)"""),
]
s = open(P, encoding='utf-8').read(); n = 0
for a, b in E:
    if s.count(b) == 1: print('NOOP'); continue
    assert s.count(a) == 1, 'anchor count %d: %s' % (s.count(a), a[:60]); s = s.replace(a, b); n += 1; print('OK')
if A.apply: open(P, 'w', encoding='utf-8').write(s); print('APPLIED %d' % n)
else: print('DRY RUN %d' % n)
