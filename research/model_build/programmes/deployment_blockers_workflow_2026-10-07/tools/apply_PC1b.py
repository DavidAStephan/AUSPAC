#!/usr/bin/env python3
"""apply_PC1b.py -- ROW PC1 part b (register §1.-783): the SURPRISE SEQUENCER's reference hand-over defect, found by PC1's C-CRED1 wall.
pf_solve_auspac sets the first projection column (and the mlP initial columns) of X_AU_YGAPREF / X_AU_RWREF from the problem's own initial
state (AU_Y_GAP / AU_RW_L at column mlP) -- right for a launch-quarter problem (the state is the unshocked launch), WRONG for a surprise
problem k >= 2, whose initial state is the realised (shocked) quarter k-1: the reference then carries the shock. Fix: an OPTIONAL field
a.refInit (struct ygap, rw: values for columns 1..mlP+1) that, when present, overrides those columns; absent = byte-identical to today.
condition_path_surprise fills it for k >= 2 with the ORIGINAL run's values at quarters k-mlP..k (q <= 1: the launch value; q >= 2: the
reference at q-1). Anchors asserted once each. Usage: python3 apply_PC1b.py [--root <repo>]"""
import sys, pathlib
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else pathlib.Path(__file__).resolve().parents[5]
def rep(rel, old, new):
    p = root / rel; s = p.read_text(encoding='utf-8'); assert s.count(old) == 1, (rel, old[:90]); p.write_text(s.replace(old, new), encoding='utf-8'); print('edited', rel)

P = 'auspac/model/pf_solve_auspac.m'
rep(P, "        oo.exo_simul(:, idr) = a.uref(Tn,2); oo.exo_simul(1:a.mlP, idr) = d0; oo.exo_simul(a.mlP+1:a.mlP+Tn, idr) = rl;\n",
       "        oo.exo_simul(:, idr) = a.uref(Tn,2); oo.exo_simul(1:a.mlP, idr) = d0; oo.exo_simul(a.mlP+1:a.mlP+Tn, idr) = rl;\n"
       "        % ROW PC1b (register §1.-783): a problem launched from a REALISED (shocked) state -- a surprise / partial-credibility step k >= 2 --\n"
       "        % must read the ORIGINAL run's reference at its initial and first columns, not its own shocked state. a.refInit carries them\n"
       "        % (columns 1..mlP+1); absent, this block is byte-identical to the launch-quarter convention above.\n"
       "        if isfield(a, 'refInit') && ~isempty(a.refInit), oo.exo_simul(1:a.mlP+1, idr) = a.refInit.ygap(:); end\n")
rep(P, "            oo.exo_simul(:, irr) = a.uref(Tn,3); oo.exo_simul(1:a.mlP, irr) = r0; oo.exo_simul(a.mlP+1:a.mlP+Tn, irr) = [r0; a.uref(1:Tn-1,3)];\n",
       "            oo.exo_simul(:, irr) = a.uref(Tn,3); oo.exo_simul(1:a.mlP, irr) = r0; oo.exo_simul(a.mlP+1:a.mlP+Tn, irr) = [r0; a.uref(1:Tn-1,3)];\n"
       "            if isfield(a, 'refInit') && ~isempty(a.refInit), oo.exo_simul(1:a.mlP+1, irr) = a.refInit.rw(:); end   % ROW PC1b\n")

S = 'auspac/scenario/condition_path_surprise.m'
rep(S, "Fk = F; nsolves = 0; legi = cell(K, 1); passes = zeros(K, 1); condJ = zeros(K, 1);\n",
       "Fk = F; nsolves = 0; legi = cell(K, 1); passes = zeros(K, 1); condJ = zeros(K, 1);\n"
       "% ROW PC1b (register §1.-783): the ORIGINAL run's output-gap and real-wage reference by quarter, for the hand-over (pf_solve_auspac's\n"
       "% a.refInit): quarter q <= 1 reads the launch value (the state at column mlP of the original problem), q >= 2 the reference at q-1.\n"
       "iyg = find(strcmp(F.enames, 'AU_Y_GAP'), 1); irw = find(strcmp(F.enames, 'AU_RW_L'), 1);\n"
       "refq = @(col, launch, q) (q <= 1)*launch + (q > 1)*uref0(max(q - 1, 1), col);\n")
rep(S, "    if ~isempty(uref0), nu = size(uref0, 1); ak.uref = [uref0(k:nu, :); repmat(uref0(nu, :), k - 1, 1)]; end\n",
       "    if ~isempty(uref0), nu = size(uref0, 1); ak.uref = [uref0(k:nu, :); repmat(uref0(nu, :), k - 1, 1)]; end\n"
       "    if ~isempty(uref0) && k >= 2 && size(uref0, 2) >= 3 && ~isempty(iyg) && ~isempty(irw)   % ROW PC1b: the original run's reference columns\n"
       "        qs = (k - mlP):k; y0 = F.oo0.endo_simul(iyg, mlP); r0 = F.oo0.endo_simul(irw, mlP);\n"
       "        ak.refInit = struct('ygap', arrayfun(@(q) refq(2, y0, q), qs), 'rw', arrayfun(@(q) refq(3, r0, q), qs));\n"
       "    end\n")
