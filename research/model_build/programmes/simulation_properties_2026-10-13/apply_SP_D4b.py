#!/usr/bin/env python3
"""apply_SP_D4b.py -- ROW SP.D4 hand acts ruled by R224 (register §1.-825), applied BEFORE the battery: (1) model/pf_termpe.m's prose 'four of the
six retain under 1 % at 20 quarters' -> three (check_mce_form S5f reads it; consumption's EC 0.2006 -> 0.12); (2) aux/lr_pin.txt gains the
re-judged slow row LR3/eps_pibar_au/R0/AU_W_G_GAP as LR_OPEN (owner R224) with its LR_VAL. Usage: python3 apply_SP_D4b.py [--root <auspac dir>]."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
r = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
p = r / 'model/pf_termpe.m'; s = p.read_text(encoding='utf-8'); a = "four of the six retain under 1 % at 20 quarters."; assert s.count(a) == 1, 'pf_termpe anchor'
p.write_text(s.replace(a, "three of the six retain under 1 % at 20 quarters [ROW SP.D4 (R223/R224): was four -- consumption's EC 0.2006 -> 0.12]."), encoding='utf-8')
p = r / 'aux/lr_pin.txt'; s = p.read_text(encoding='utf-8'); assert 'AU_W_G_GAP | Row SP.D4' not in s, 'sentinel'
a = "LR_OPEN | LR4 | eps_pibar_perm | MCE | AU_KB_NM |"; assert s.count(a) == 1, 'lr_pin anchor 1'
s = s.replace(a, "LR_OPEN | LR3 | eps_pibar_au | R0 | AU_W_G_GAP | Row SP.D4 (R224 re-judgement, register §1.-825: slow oscillating row, 0.0516 vs tol 0.05 at T=200, settles at -0.035 by T=300; the record was at 0.0474)\n" + a)
a = "LR_VAL | LR3 | eps_pibar_au | HY | AU_HH_COR |"; assert s.count(a) == 1, 'lr_pin anchor 2'
p.write_text(s.replace(a, "LR_VAL | LR3 | eps_pibar_au | R0 | AU_W_G_GAP | -0.013334\n" + a), encoding='utf-8'); print('apply_SP_D4b: edited', r / 'model/pf_termpe.m', r / 'aux/lr_pin.txt')
