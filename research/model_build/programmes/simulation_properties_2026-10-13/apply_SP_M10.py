#!/usr/bin/env python3
"""apply_SP_M10.py -- ROW SP.M10 (PREREG_SP_M10.md; RULINGS R298/R299, register §1.-942): the dwelling block reads data/house_price_q.csv (ABS RPPI + 6432
from 2003Q3, back-chained on the BIS Australian index before -- data/build_house_price_q.py) instead of data/house_price_spliced_ext.csv (whose pre-2003Q3
segment is the undocumented data/house_price_history_long.csv). The gap's definition (CPI-deflated, linearly detrended over the window) is unchanged (R299).
Also: the battery key covers every data/*.csv (it missed the data files rows SP.H2..SP.M1d added -- a data-only change would not have re-keyed a battery).
Usage: apply_SP_M10.py [--root <auspac>] [--dry]."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; E = {}
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_M10: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
DM, BK = 'blocks/dwelling.m', 'aux/battery_key.py'
assert 'ROW SP.M10' not in (root / DM).read_text(encoding='utf-8'), 'apply_SP_M10: sentinel present'
rep(DM, "ph_T   = auspac_cut(readtable(fullfile('..', '..', 'data', 'house_price_spliced_ext.csv')), 'house_price_spliced_ext.csv');   % E1 (register 1.-715)\n",
        "% ⭐ ROW SP.M10 (register §1.-942/-943, R298): the level is data/house_price_q.csv -- ABS 6416 RPPI + 6432 from 2003Q3, back-chained on the BIS\n"
        "% Australian residential property price index (Q:AU:N:628) before it (data/build_house_price_q.py). [superseded 2026-10-22, row SP.M10]\n"
        "% data/house_price_spliced_ext.csv, whose pre-2003Q3 segment was the undocumented data/house_price_history_long.csv.\n"
        "ph_T   = auspac_cut(readtable(fullfile('..', '..', 'data', 'house_price_q.csv')), 'house_price_q.csv');   % E1 (register 1.-715)\n")
rep(DM, "'ALIGNMENT failure, not a data gap (the file carries 267 obs to 2026Q1).'], ...",
        "'ALIGNMENT failure, not a data gap (the file carries 226 obs, 1970Q1 to 2026Q2).'], ...")
rep(BK, "    'data/io_bridge_coefficients.csv', 'data/abs_rba/abs_5206_vol.csv', 'data/abs_bop_goods_exports_cvm_2026q2.csv',\n",
        "    'data/io_bridge_coefficients.csv', 'data/abs_rba/abs_5206_vol.csv', 'data/abs_bop_goods_exports_cvm_2026q2.csv',\n"
        "    # ROW SP.M10 (register §1.-943): EVERY data/*.csv -- the list above missed the files rows SP.H2..SP.M1d added for the blocks to read\n"
        "    # (household_bs_q, govt_accounts_q, deposits_q, house_price_q, ...), so a data-only change would not have re-keyed a battery.\n"
        "    'data/*.csv',\n")
if DRY: print('apply_SP_M10: DRY -- all anchors found once; %s' % ', '.join(sorted(E))); sys.exit(0)
for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_M10: edited', root / rel)
