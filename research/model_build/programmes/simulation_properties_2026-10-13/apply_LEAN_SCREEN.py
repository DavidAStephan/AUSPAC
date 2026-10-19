#!/usr/bin/env python3
"""apply_LEAN_SCREEN.py -- ROW LS1 (R284, DESIGN_LEAN_ROW_SCREEN.md; register §1.-921): the instrument edits the ROW SCREEN needs.
  1. class_table_probe.m: CT_REGIMES=R0 runs the R0 column only and writes it to auspac/probes/class_table_r0_screen.txt (the record's
     class_table_report.txt is never opened in this mode), then returns before any PF/HY solve.
  2. pf_gates_auspac.m: the W3E-R witness printed PER HOST (a diagnostic line; the wall and its verdict are unchanged).
Usage: apply_LEAN_SCREEN.py [--root <auspac>] [--dry]."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; E = {}
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_LEAN_SCREEN: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
CT, PG = 'probes/class_table_probe.m', 'gates/pf_gates_auspac.m'
assert 'ROW LS1' not in (root / CT).read_text(encoding='utf-8'), 'apply_LEAN_SCREEN: sentinel present'
rep(CT, "fid  = fopen(report, 'w');\n",
        "% ⭐ ROW LS1 (R284, register §1.-921): CT_REGIMES=R0 is the ROW SCREEN's R0 critical-response panel -- the R0 column only, written to its OWN report;\n"
        "% the record's class_table_report.txt is never opened in this mode, and no PF/HY solve runs (the script returns after the R0 column).\n"
        "ct_r0only = strcmp(getenv('CT_REGIMES'), 'R0');\n"
        "if ct_r0only, report = fullfile(root, 'probes', 'class_table_r0_screen.txt'); end\n"
        "fid  = fopen(report, 'w');\n")
rep(CT, "% ================================================================ THE PF COLUMN (per arm/leg)\n",
        "if ct_r0only   % ROW LS1: the screen's dump, keyed as the full report's headers (cert + arm) and leg names\n"
        "    frep('CLASS TABLE R0 SCREEN (CT_REGIMES=R0, ROW LS1): the R0 column only, T = %d; MCE and HY NOT RUN\\n', T);\n"
        "    for k = 1:nA\n"
        "        sh = ARMS(k); fk = field_key(sh); if SKIP(k), continue, end\n"
        "        for j = 1:nL\n"
        "            cname = LEGNAMES{j}; if ~isfield(R0.(fk), cname), continue, end\n"
        "            v = R0.(fk).(cname);\n"
        "            frep('R0SCREEN | %s%s | %s | %+.6f | %d | %+.6f | %d\\n', sh.cert, sh.arm, cname, v.val, v.q, v.lead, v.leadq);\n"
        "        end\n"
        "    end\n"
        "    frep('CLASS TABLE R0 SCREEN: DONE\\n'); fclose(fid); return\n"
        "end\n"
        "% ================================================================ THE PF COLUMN (per arm/leg)\n")
rep(PG, "         w3h{w3k}, w3ec(w3k), w3rho(1,w3k,1), w3rho(1,w3k,2), w3E(1,w3k,1), w3E(1,w3k,2), w3E(1,w3k,3), w3n2, w3v);\nend\n",
        "         w3h{w3k}, w3ec(w3k), w3rho(1,w3k,1), w3rho(1,w3k,2), w3E(1,w3k,1), w3E(1,w3k,2), w3E(1,w3k,3), w3n2, w3v);\n"
        "    % ROW LS1 (register §1.-921): the witness PER HOST, so a W3e failure names its host (R283's examination needed it on every run)\n"
        "    frep('      witness %-12s dust %d/%d  E(T*) %.3e %.3e %.3e  E(T*+60) %.3e %.3e %.3e  rel move %.3e\\n', w3h{w3k}, w3dust(1,w3k), w3dust(2,w3k), ...\n"
        "         squeeze(w3E(1,w3k,:)), squeeze(w3E(2,w3k,:)), max(abs(squeeze(w3E(2,w3k,:) - w3E(1,w3k,:))) ./ squeeze(w3E(2,w3k,:))));\n"
        "end\n")
if DRY: print('apply_LEAN_SCREEN: DRY -- all anchors found once; %s' % ', '.join(sorted(E))); sys.exit(0)
for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_LEAN_SCREEN: edited', root / rel)
