#!/usr/bin/env python3
"""apply_R410.py -- ruling R410 (register §1.-1132; PREREG_RX1.md Addendum A): the W3E-R planted control gains a SECOND planted terminal defect of the same
class -- row 7.5(i)'s superseded lead-auxiliary terminal 'flat', seeded from the T* control -- and FIRES iff max(plant 1, plant 2) >= 3e-3 (the wall's own bar,
unchanged). No bar moves. Every anchor is asserted once. Usage: python3 apply_R410.py --root <tree> [--live]."""
import pathlib, sys
REPO = pathlib.Path('/Users/davidstephan/Documents/AUSPAC').resolve()
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]).resolve() if '--root' in sys.argv else None
assert root is not None, 'apply_R410: --root is required'
assert root != REPO or '--live' in sys.argv, 'apply_R410: refusing to edit the live repo without --live'
p = root / 'auspac/gates/pf_gates_auspac.m'; t = p.read_text()
E = [
 ("w3pz = {W3R_T, w3sol{1, 2}, w3opz.endo_simul};\n",
  "w3pz = {W3R_T, w3sol{1, 2}, w3opz.endo_simul};\n"
  "% ⚖ R410 (register §1.-1132; research/model_build/programmes/rba_exchange_rate_2026-11-05/PREREG_RX1.md Addendum A): A SECOND PLANTED TERMINAL DEFECT, the same\n"
  "% class: row 7.5(i)'s superseded lead-auxiliary terminal 'flat', seeded from the T* CONTROL (the pre-7.5(i) gate's warm start; 7.5(i): \"a permanent shock\n"
  "% seeded from the no-shock path kept the no-shock policy gap\", L86A W3e 0.387). The planted control FIRES iff the larger plant >= 3e-3, the wall's own bar\n"
  "% (C-H12/R371/R407, unchanged). WHY: with one real exchange rate (row RX1) the UIP-PV plant reverts with the gap and read 1.27e-03 (the record 9.64e-03).\n"
  "% A plant-2 solve that does not converge is REPORTED and does not void the gate's other legs; the control then rests on plant 1.\n"
  "w3b = S.fullb; w3b.guess = w3sol{1, 2}; w3b.leadterm = 'flat';\n"
  "[w3opf, w3d] = pf_solve_auspac(W3R_T, aP, w3b); w3pfs = w3d.relres < 1e-10;\n"
  "w3pf = {W3R_T, w3sol{1, 2}, w3opf.endo_simul};\n"),
 ("w3pcok = w3pc >= 3e-3;   % R371/R407: the wall's own bar (W3E-R witness v2 < 3e-3)\n",
  "w3pcf = NaN;   % R410: plant 2, the 'flat' lead terminal seeded from the control\n"
  "if w3pfs\n"
  "    w3pcf = 0;\n"
  "    for w3k = 1:w3n\n"
  "        if w3dust(1,w3k), continue, end\n"
  "        w3it = find(strcmp(M_.endo_names, S.binfo.target{w3k}), 1);\n"
  "        w3dv = w3pf{3}(w3it, S.mlP+(1:w3pf{1})) - w3pf{2}(w3it, S.mlP+(1:w3pf{1})); w3g = [w3dv(1), diff(w3dv)];\n"
  "        w3Epf = arrayfun(@(w) max(abs(w3g(W3R_W(w,1):W3R_W(3,2)))), 1:3);\n"
  "        w3pcf = max(w3pcf, max(abs(squeeze(w3E(1,w3k,:))' - w3Epf)) / w3E(1,w3k,1));\n"
  "    end\n"
  "end\n"
  "w3pcok = max(w3pc, w3pcf) >= 3e-3;   % R371/R407: the wall's own bar (W3E-R witness v2 < 3e-3); R410: either plant (max ignores a NaN plant 2)\n"
  "if w3pfs, w3pft = sprintf('v2 %.2e', w3pcf); else, w3pft = 'NOT SOLVED (relres >= 1e-10)'; end\n"),
 ("frep('  W3E-R WITNESS-NEG (R365) PLANTED terminal wedge (UIP-PV 0 pin in the T* permanent) vs T*: v2 %.2e >= 3e-3 (the wall bar, R371/R407) -- %s\\n', w3pc, strrep(strrep(char(string(w3pcok)), 'true', 'FIRES'), 'false', 'DOES NOT FIRE'))",
  "frep('  W3E-R WITNESS-NEG (R365) PLANTED terminal wedge 1 (UIP-PV 0 pin in the T* permanent) vs T*: v2 %.2e | wedge 2 (R410: lead terminal ''flat'' seeded from the control) %s -- max >= 3e-3 (the wall bar, R371/R407): %s\\n', w3pc, w3pft, strrep(strrep(char(string(w3pcok)), 'true', 'FIRES'), 'false', 'DOES NOT FIRE'))"),
]
for old, new in E:
    n = t.count(old); assert n == 1, f'apply_R410: anchor found {n} times: {old[:90]!r}'
    t = t.replace(old, new)
p.write_text(t); print('apply_R410: auspac/gates/pf_gates_auspac.m: 3 edits; DONE')
