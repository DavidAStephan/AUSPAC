#!/usr/bin/env python3
"""class_table_diff3.py -- THE LIGHT BATTERY's IRF read (ruling R418, register §1.-1146): every class cell of a new class_table_report.txt against
the RECORD's, in all THREE regimes (R0 / PF = MCE / HY). class_table_diff.py does the same for the R0 screen dump only.
  usage: class_table_diff3.py <record report> <new report> [--top N]
Prints, per (arm, leg, regime):
  SIGN     the value changed sign (both |values| > 1e-4)
  MOVE     |new - record| > max(0.01, 10 % of |record|)
  LOST     a cell the record has and the new report lacks (an arm or regime that no longer solves: the convergence question)
  GAINED   a cell the new report has and the record lacks
A READ, not a wall (R418: convergence is the wall, the IRFs are read). Exit 0; exit 2 if a file is unreadable or has no DONE-like content.
Token: 'CLASS DIFF3: <s> sign, <m> move, <l> lost, <g> gained | <n> cells compared'."""
import re, sys
CELL = re.compile(r'([+-]?\d+\.\d+) @Q(\d+)')
REG = ('R0', 'MCE', 'HY')
def parse(path):
    cells, arm = {}, None
    for line in open(path, encoding='utf-8', errors='replace'):
        m = re.match(r'^-- (eps_\w+) \(', line)
        if m: arm = m.group(1); continue
        if arm is None or not line.startswith('  ') or line.startswith('   ') or 'LEAD:' in line or line.startswith('  leg '): continue
        leg = line.split()[0] if line.split() else ''
        if not re.match(r'^[a-z][a-z0-9_]*$', leg) or 'NULL LEG' in line: continue
        vals = CELL.findall(line)
        for r, v in zip(REG, vals): cells[(arm, leg, r)] = float(v[0])
    return cells
def main(a):
    if len(a) < 2: print(__doc__); return 2
    top = int(a[a.index('--top') + 1]) if '--top' in a else 40
    try: R, N = parse(a[0]), parse(a[1])
    except OSError as e: print('CLASS DIFF3: NOT MEASURED -- %s' % e); return 2
    if not R or not N: print('CLASS DIFF3: NOT MEASURED -- no cells parsed (%d record, %d new)' % (len(R), len(N))); return 2
    sign, move, lost, gained = [], [], sorted(set(R) - set(N)), sorted(set(N) - set(R))
    for k in sorted(set(R) & set(N)):
        r, n = R[k], N[k]
        if abs(r) > 1e-4 and abs(n) > 1e-4 and (r > 0) != (n > 0): sign.append((k, r, n))
        elif abs(n - r) > max(0.01, 0.10 * abs(r)): move.append((k, r, n))
    for tag, rows in (('SIGN', sign), ('MOVE', sorted(move, key=lambda x: -abs(x[2] - x[1])))):
        for (arm, leg, reg), r, n in rows[:top]:
            print('  %-6s %-14s %-30s %-3s %+9.4f -> %+9.4f  (%+.4f)' % (tag, arm, leg, reg, r, n, n - r))
        if len(rows) > top: print('  ... %d more %s rows' % (len(rows) - top, tag))
    for tag, rows in (('LOST', lost), ('GAINED', gained)):
        for arm, leg, reg in rows[:top]: print('  %-6s %-14s %-30s %s' % (tag, arm, leg, reg))
    print('CLASS DIFF3: %d sign, %d move, %d lost, %d gained | %d cells compared' % (len(sign), len(move), len(lost), len(gained), len(set(R) & set(N))))
    return 0
if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
