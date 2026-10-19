#!/usr/bin/env python3
"""apply_W3E_V2.py -- R287 (principal: "Adopt v2, re-run H5"; PREREG_W3E_V2.md; register §1.-923): W3E-R's witness becomes v2 -- the T*-vs-T*+60 move of
each non-dust host's window envelopes as a fraction of that host's PEAK envelope E_T*(M), bar 1e-2 (v1 divided each window by itself, so the decayed deep
tail E(L2) was the binding denominator). Its truncation control is now IN the gate: the permanent path is also solved at T* - 60 = 260 (warm from the grown
control already solved there) and v2 between 260 and T* must FIRE by >= 2e-2 (the pre-registered C-V2/C-V3 margin), else the gate is VOID. v1 stays
printed per host as REPORTED. Usage: apply_W3E_V2.py [--root <auspac>] [--dry]."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; E = {}
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_W3E_V2: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
PG = 'gates/pf_gates_auspac.m'
assert 'R287' not in (root / PG).read_text(encoding='utf-8'), 'apply_W3E_V2: sentinel present'
rep(PG, "w3ok = true; w3sol = cell(0, 3); w3C = ooC.endo_simul; w3Tc = T;\n",
        "w3ok = true; w3sol = cell(0, 3); w3C = ooC.endo_simul; w3Tc = T; w3s26 = {};   % R287: w3s26 = the truncation control's permanent at T* - 60\n")
rep(PG, "        w3sol(end+1, :) = {w3T, w3C, w3op.endo_simul}; %#ok<AGROW>\n    end\nend\n",
        "        w3sol(end+1, :) = {w3T, w3C, w3op.endo_simul}; %#ok<AGROW>\n    end\n"
        "    if w3T == W3R_T - 60   % ⚖ R287: the in-gate truncation control -- the permanent at T* - 60, warm from the grown control\n"
        "        w3b = S.fullb; w3b.guess = w3C;\n"
        "        [w3op, w3d] = pf_solve_auspac(w3T, aP, w3b); w3ok = w3ok && w3d.relres < 1e-10;\n"
        "        w3s26 = {w3T, w3C, w3op.endo_simul};\n"
        "    end\nend\n"
        "assert(~isempty(w3s26), 'pf_gates_auspac R287: the T* - 60 truncation control was not solved');\n")
rep(PG, "        w3inv = max(w3inv, max(abs(squeeze(w3E(2,w3k,:) - w3E(1,w3k,:))) ./ squeeze(w3E(2,w3k,:))));\n",
        "        % ⚖ R287 (register §1.-923): v2 -- the move as a fraction of the host's PEAK envelope E_T*(M). [superseded 2026-10-19, R287] v1:\n"
        "        % max(abs(squeeze(w3E(2,w3k,:) - w3E(1,w3k,:))) ./ squeeze(w3E(2,w3k,:))), each window against itself.\n"
        "        w3inv = max(w3inv, max(abs(squeeze(w3E(2,w3k,:) - w3E(1,w3k,:)))) / w3E(1,w3k,1));\n")
rep(PG, "    frep('      witness %-12s dust %d/%d  E(T*) %.3e %.3e %.3e  E(T*+60) %.3e %.3e %.3e  rel move %.3e\\n', w3h{w3k}, w3dust(1,w3k), w3dust(2,w3k), ...\n"
        "         squeeze(w3E(1,w3k,:)), squeeze(w3E(2,w3k,:)), max(abs(squeeze(w3E(2,w3k,:) - w3E(1,w3k,:))) ./ squeeze(w3E(2,w3k,:))));\n",
        "    frep('      witness %-12s dust %d/%d  E(T*) %.3e %.3e %.3e  E(T*+60) %.3e %.3e %.3e  rel move %.3e  v2 %.3e\\n', w3h{w3k}, w3dust(1,w3k), w3dust(2,w3k), ...\n"
        "         squeeze(w3E(1,w3k,:)), squeeze(w3E(2,w3k,:)), max(abs(squeeze(w3E(2,w3k,:) - w3E(1,w3k,:))) ./ squeeze(w3E(2,w3k,:))), ...\n"
        "         max(abs(squeeze(w3E(2,w3k,:) - w3E(1,w3k,:)))) / w3E(1,w3k,1));   % rel move = v1 (REPORTED), v2 = the wall's statistic (R287)\n")
rep(PG, "frep('  W3E-R WITNESS T* vs T*+60: max envelope move %.2e (bar 1e-2) -- %s\\n', w3inv, ...\n",
        "% ⚖ R287: the truncation control -- v2 between T* - 60 and T* must FIRE (>= 2e-2), or the witness cannot see the case it exists for\n"
        "w3tc = 0;\n"
        "for w3k = 1:w3n\n"
        "    if w3dust(1,w3k), continue, end\n"
        "    w3it = find(strcmp(M_.endo_names, S.binfo.target{w3k}), 1);\n"
        "    w3dv = w3s26{3}(w3it, S.mlP+(1:w3s26{1})) - w3s26{2}(w3it, S.mlP+(1:w3s26{1})); w3g = [w3dv(1), diff(w3dv)];\n"
        "    w3E26 = arrayfun(@(w) max(abs(w3g(W3R_W(w,1):W3R_W(3,2)))), 1:3);\n"
        "    w3tc = max(w3tc, max(abs(squeeze(w3E(1,w3k,:))' - w3E26)) / w3E26(1));\n"
        "end\n"
        "w3tcok = w3tc >= 2e-2;\n"
        "frep('  W3E-R WITNESS-NEG (R287) truncation control T* - 60 vs T*: v2 %.2e >= 2e-2 -- %s\\n', w3tc, strrep(strrep(char(string(w3tcok)), 'true', 'FIRES'), 'false', 'DOES NOT FIRE'));\n"
        "frep('  W3E-R WITNESS (v2, R287: the move as a fraction of each host''s PEAK envelope) T* vs T*+60: %.2e (bar 1e-2) -- %s\\n', w3inv, ...\n")
rep(PG, "if ~(w3ok && w3invok && w3k5 && w3k5n && w3nc4 && w3ncr), void = true; w3e = false; end\n",
        "if ~(w3ok && w3invok && w3tcok && w3k5 && w3k5n && w3nc4 && w3ncr), void = true; w3e = false; end   % R287: + the truncation control\n")
if DRY: print('apply_W3E_V2: DRY -- all anchors found once; %s' % ', '.join(sorted(E))); sys.exit(0)
for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_W3E_V2: edited', root / rel)
