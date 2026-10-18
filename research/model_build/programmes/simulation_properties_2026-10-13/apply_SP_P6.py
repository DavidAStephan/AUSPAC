#!/usr/bin/env python3
"""apply_SP_P6.py -- ROW SP.P6 (R272/R273, PREREG_SP_P3.md Addendum M; register §1.-902): the exchange rate's HISTORY becomes the ACTUAL REAL TWI
(RBA F15 FRERTWI, data/abs_rba/rba_f15_real_exchange.csv, read raw) instead of the nominal TWI (audit H6); the law's inflation-differential leg au_s_pi
-> 0 (on the real TWI it is -0.94, t -1.57: insignificant; the ported +1 rejected; a NOMINAL-PPP term has no place in a REAL-rate law). Persistence
au_s_rho 0.775 and au_s_uip stay ported (rho CALIBRATED against the F15 estimate 0.98; the UIP estimate is wrong-signed). Requires apply_SP_P3.py.
Usage: apply_SP_P6.py [--root <auspac>] [--dry]."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; E = {}
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_P6: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
D, F = 'data/build_dbase.m', 'blocks/financial.m'
assert 'ROW SP.P6' not in (root / D).read_text(encoding='utf-8'), 'apply_SP_P6: sentinel present'
rep(D, "twi         = align_on(qkey(P.date), P.FXRTWI_full, mk);\n",
       "% ⭐ ROW SP.P6 (R272/R273, register §1.-902): the history is the ACTUAL REAL TWI (RBA F15 FRERTWI, the TWI adjusted for relative consumer price\n"
       "% levels), read raw from data/abs_rba/rba_f15_real_exchange.csv -- the model reads AU_S_GAP as the REAL exchange rate. [superseded 2026-10-18,\n"
       "% row SP.P6] the NOMINAL TWI P.FXRTWI_full (the object mismatch disclosed in this file's header).\n"
       "f15_txt = fileread(fullfile(root, '..', '..', 'data', 'abs_rba', 'rba_f15_real_exchange.csv'));\n"
       "f15_tok = regexp(f15_txt, '(?m)^(\\d{2})/(\\d{2})/(\\d{4}),([0-9.]+)', 'tokens');\n"
       "f15_d = datetime(cellfun(@(c) str2double(c{3}), f15_tok), cellfun(@(c) str2double(c{2}), f15_tok), cellfun(@(c) str2double(c{1}), f15_tok));\n"
       "f15_v = cellfun(@(c) str2double(c{4}), f15_tok);\n"
       "twi         = align_on(qkey(f15_d(:)), f15_v(:), mk);\n"
       "assert(sum(isfinite(twi)) > 100, 'build_dbase ROW SP.P6: the F15 real TWI covers only %d panel quarters', sum(isfinite(twi)));\n")
rep(F, "    'au_s_pi',            pprod('alpha_s_pi') * S_BRIDGE_PI);   % au_pac.mod:2877, the DIFFERENTIAL leg",
       "    'au_s_pi',            0 * S_BRIDGE_PI);   % ⭐ ROW SP.P6 (R273, §1.-902): ZERO -- on the actual REAL TWI (F15) the leg is -0.94 (t -1.57) and\n"
       "    ... % the ported alpha_s_pi x 100 = +1 is rejected (t -3.25); a nominal-PPP differential has no place in a REAL-rate law. [superseded 2026-10-18,\n"
       "    ... % row SP.P6] pprod('alpha_s_pi') * S_BRIDGE_PI, au_pac.mod:2877, the DIFFERENTIAL leg")
if DRY: print('apply_SP_P6: DRY -- all anchors found once; %s' % ', '.join(sorted(E))); sys.exit(0)
for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_P6: edited', root / rel)
