#!/usr/bin/env python3
"""fix_ir1_quotes.py -- IR1.7 repair: the first IR1 batches wrote four variable definitions with UNESCAPED double quotes
(`was "real_wage"`, `was "real_exchange_rate"`, `was "trade_balance"`, `was "current_account"`), which breaks CSV parsing. The probe
was fixed at 18:4x on 2026-10-05 (single quotes); this rewrites the affected strings in the given files, in place, mechanically.
Usage: fix_ir1_quotes.py FILE [FILE ...]"""
import sys
for f in sys.argv[1:]:
    s = open(f, encoding='utf-8').read(); n = 0
    for nm in ('real_wage', 'real_exchange_rate', 'trade_balance', 'current_account'):
        a, b = f'was "{nm}"', f"was '{nm}'"; n += s.count(a); s = s.replace(a, b)
    if n:   # write ONLY when something changed: a rewrite moves the mtime, and merge_batches.py orders batches by mtime (2026-10-06 trap)
        open(f, 'w', encoding='utf-8').write(s)
    print(f'{f}: {n} replacements')
