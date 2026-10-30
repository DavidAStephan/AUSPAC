#!/usr/bin/env python3
"""apply_RVO.py -- consumption option 4 (principal 2026-10-30, after R380/R381; ruling R383): the LIVE consumption target carries ACTUAL household
income, au_c_yinc*AU_YH_INC_AGG (the pre-tax aggregate real household income gap, fiscal.mod; pre-tax because the target already has its own
income-tax leg), outside the PAC expectation like the wealth leg. ESTIMATED on AU data ex-2020-21 (tools/cons_htm_tier0.m, the SP.D2 frame at
the record speeds): w 0.266 (se 0.057, t 4.69), BIC better by 18.2 (after-tax: 0.256, t 4.78). The full sample hides it (0.283, t 1.52).
Distinct from SP.E's composition tilts and SP.G's income-ratio term (R226/R227/R233): those were judged by BIC and this leg wins on BIC.
Edits blocks/consumption.mod. Usage: apply_RVO.py --root <...>/auspac [--dry]."""
import sys, pathlib
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else None
assert root is not None and (root / 'blocks' / 'consumption.mod').is_file(), 'apply_RVO: --root <...>/auspac is required'
DRY = '--dry' in sys.argv
p = root / 'blocks' / 'consumption.mod'; s = p.read_text(encoding='utf-8'); assert 'R383' not in s, 'apply_RVO: already applied'
pairs = [
 ("               + au_c_w *AU_WEALTH_GAP(-1);\n",
  "               + au_c_w *AU_WEALTH_GAP(-1)\n"
  "  // ⭐ R383 (register §1.-1081): ACTUAL household income in the target, outside the PAC expectation like wealth; ESTIMATED ex-2020-21, w 0.266 t 4.69\n"
  "               + au_c_yinc*AU_YH_INC_AGG;\n"),
 ("AU_WEALTH_GAP   // ROW SP.E:", "AU_YH_INC_AGG   // R383: the live target's actual-income leg (defined in fiscal.mod)\nAU_WEALTH_GAP   // ROW SP.E:"),
 ("\nau_c_w\n", "\nau_c_w\nau_c_yinc\n"),
]
for o, n in pairs:
    assert s.count(o) == 1, f'apply_RVO: anchor x{s.count(o)}: {o[:60]!r}'; s = s.replace(o, n)
# value: right after au_c_w's assignment
o4 = 'beta_cl = 0.51; beta_ct = 0.27; beta_cp = 0.09; au_c_w = 0.12;\n'; assert s.count(o4) == 1, 'apply_RVO: au_c_w assignment'
s = s.replace(o4, o4 + 'au_c_yinc = 0.266;   // R383: ESTIMATED ex-2020-21 (cons_htm_tier0.m), t 4.69\n')
if DRY: print('would write blocks/consumption.mod')
else: p.write_text(s, encoding='utf-8'); print('apply_RVO: wrote blocks/consumption.mod')
