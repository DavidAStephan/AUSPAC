#!/usr/bin/env python3
"""abs_index.py <workbook.xlsx> [filter-regex] -- print the Index sheet of an ABS time-series workbook: description | series type | Series ID |
start | end | unit. Run as `python3 -I abs_index.py <path>` (the workbook is downloaded data: its folder is never on the import path)."""
import sys, site, re
sys.path.append(site.getusersitepackages())
import openpyxl
wb = openpyxl.load_workbook(sys.argv[1], read_only=True, data_only=True)
rx = re.compile(sys.argv[2], re.I) if len(sys.argv) > 2 else None
ws = wb['Index']; rows = list(ws.iter_rows(values_only=True))
hdr = next(i for i, r in enumerate(rows) if r and any(isinstance(c, str) and c.strip() == 'Series ID' for c in r))
cols = {str(c).strip(): j for j, c in enumerate(rows[hdr]) if c}
print('sheets:', wb.sheetnames, '| title:', next((str(c) for r in rows[:8] for c in r if isinstance(c, str) and 'TABLE' in c.upper()), '?'))
n = 0
for r in rows[hdr + 1:]:
    if not r or not r[cols['Series ID']]: continue
    d = str(r[cols['Data Item Description']]).strip()
    if rx and not rx.search(d): continue
    f = lambda k: r[cols[k]] if k in cols else ''
    st, en = f('Series Start'), f('Series End')
    print('%-105s | %-10s | %-10s | %s..%s | %s' % (d[:105], str(f('Series Type'))[:10], f('Series ID'), str(st)[:7], str(en)[:7], f('Unit')))
    n += 1
print(n, 'series')
