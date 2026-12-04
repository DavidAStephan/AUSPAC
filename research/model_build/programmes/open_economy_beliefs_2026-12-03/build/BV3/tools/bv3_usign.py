#!/usr/bin/env python3
"""bv3_usign.py -- row BV3 kill K1 (R378's test, relative to the base) and adoption clause 5 (the sign legs on +100 bp), read from dev panel PATHS files
(specs/BV3_SPEC.md sections 6, 7 and 10). No MATLAB; reads, never writes the files it reads.

PATHS format (auspac/probes/dev_panel.m local_write): one row per (regime, shock, leg),
    '%-4s %-12s %-28s' regime cert leg, then ' Q<k> %+.4f' at the grid 1 2 3 4 6 8 12 16 20 24 32 40 60 80 (cut at the horizon).
dev_panel.m APPENDS and prints no variant header, so a file holding several panels is split into BLOCKS at each recurrence of the file's FIRST row
key (regime, cert, leg); the caller states how many blocks the file must hold and the reader asserts it. (The arm is not printed: eps_ustar's two
arms share a key; eps_i, the only shock read here, has one row per leg.)

K1, on eps_i unemployment_rate_pp, in R0 and in MCE, read against base:
  (a) the value of largest absolute size over the path is POSITIVE (wall P17's statistic on the panel's leg);
  (b) at every grid quarter Q1 2 3 4 6 8 12 16 20: read >= base - 0.010 pp;
  (c) min over the grid Q1..Q40 of read >= min over the grid Q1..Q40 of base - 0.010 pp.
  K1 FIRES if (a), (b) or (c) is false in either regime.
Clause 5 (printed for the READ block, the same largest-absolute-value statistic on the path): real_exchange_rate_pct < 0, unemployment_rate_pp > 0,
  gdp_pct < 0, consumption_pct < 0, cpi_inflation_yy_pp < 0, in each regime present (HY is read at the landing).

USAGE
  bv3_usign.py BASEFILE:k/N READFILE:k/N [--plant]
      k = the block to read (1-based), N = the number of blocks the file must hold (asserted).
      --plant  PL1b: add R378's measured fall (-0.035 pp at Q12, Q16 and Q20) to the READ path of R0 and MCE before the test.
  D0 (record base): PL1   bv3_usign.py evidence/BV3_D0_paths.txt:1/2 evidence/BV3_D0_paths.txt:2/2      must FIRE
                    null  bv3_usign.py evidence/BV3_D0_paths.txt:1/2 evidence/BV3_D0_paths.txt:1/2      must NOT FIRE
                    PL1b  bv3_usign.py evidence/BV3_D0_paths.txt:1/2 evidence/BV3_D0_paths.txt:1/2 --plant   must FIRE
Tokens: 'K1: FIRES' or 'K1: DOES NOT FIRE'; 'CLAUSE 5: PASS' or 'CLAUSE 5: FAIL'; last line 'BV3 USIGN: DONE'.
"""
import re, sys

GRID_B = [1, 2, 3, 4, 6, 8, 12, 16, 20]
GRID_C_MAX = 40
MARGIN = 0.010
PLANT = {12: -0.035, 16: -0.035, 20: -0.035}
SIGN_LEGS = [('real_exchange_rate_pct', -1), ('unemployment_rate_pp', +1), ('gdp_pct', -1), ('consumption_pct', -1), ('cpi_inflation_yy_pp', -1)]
ROW = re.compile(r'^(R0|MCE|HY)\s+(eps_\w+)\s+(\w+)((?:\s+Q\d+\s+[-+]\d+\.\d+)+)\s*$')


def parse_spec(s):
    m = re.match(r'^(.*):(\d+)/(\d+)$', s)
    if not m:
        sys.exit(f'bv3_usign: STOP -- "{s}" is not FILE:k/N')
    return m.group(1), int(m.group(2)), int(m.group(3))


def read_blocks(path, nexp):
    rows, bad = [], 0
    for l in open(path, encoding='utf-8'):
        if not l.strip():
            continue
        m = ROW.match(l.rstrip('\n'))
        if not m:
            bad += 1
            continue
        qs = re.findall(r'Q(\d+)\s+([-+]\d+\.\d+)', m.group(4))
        rows.append(((m.group(1), m.group(2), m.group(3)), {int(q): float(v) for q, v in qs}))
    if bad:
        sys.exit(f'bv3_usign: STOP -- {bad} line(s) of {path} are not in the PATHS row format')
    if not rows:
        sys.exit(f'bv3_usign: STOP -- {path} holds no PATHS rows')
    first = rows[0][0]
    blocks = []
    for key, path_ in rows:
        if key == first:
            blocks.append({})
        blocks[-1].setdefault(key, path_)   # a repeated key inside a block (eps_ustar's two arms) keeps the first
    if len(blocks) != nexp:
        sys.exit(f'bv3_usign: STOP -- {path} holds {len(blocks)} block(s) (split at the first row key {first}), expected {nexp}')
    return blocks


def get(block, reg, cert, leg):
    return block.get((reg, cert, leg))


def maxabs(path_):
    q = max(path_, key=lambda k: abs(path_[k]))
    return path_[q], q


def k1(base_b, read_b, plant=False, out=print):
    fires, regs = False, []
    for reg in ('R0', 'MCE'):
        b, r = get(base_b, reg, 'eps_i', 'unemployment_rate_pp'), get(read_b, reg, 'eps_i', 'unemployment_rate_pp')
        if b is None and r is None:
            continue
        if b is None or r is None:
            out(f'K1 {reg}: STOP -- the eps_i unemployment_rate_pp row is missing from the {"base" if b is None else "read"} block')
            sys.exit(2)
        r = dict(r)
        if plant:
            for q, d in PLANT.items():
                if q in r:
                    r[q] += d
        regs.append(reg)
        va, qa = maxabs(r)
        a = va > 0
        bfail = [q for q in GRID_B if q in r and q in b and r[q] < b[q] - MARGIN]
        gb = [q for q in b if q <= GRID_C_MAX]; gr = [q for q in r if q <= GRID_C_MAX]
        mb, mr = min(b[q] for q in gb), min(r[q] for q in gr)
        c = mr >= mb - MARGIN
        out(f'K1 {reg} base: ' + ' '.join(f'Q{q} {b[q]:+.4f}' for q in sorted(b)))
        out(f'K1 {reg} read: ' + ' '.join(f'Q{q} {r[q]:+.4f}' for q in sorted(r)) + ('   [PL1b: R378 fall planted]' if plant else ''))
        out(f'K1 {reg} (a) largest |value| {va:+.4f} at Q{qa} > 0: {a} | (b) read >= base - {MARGIN:.3f} at Q{",".join(map(str, GRID_B))}: '
            f'{not bfail}' + (f' (fails at Q{",Q".join(map(str, bfail))})' if bfail else '') +
            f' | (c) min Q1..Q{GRID_C_MAX} read {mr:+.4f} >= base {mb:+.4f} - {MARGIN:.3f}: {c}')
        if not (a and not bfail and c):
            fires = True
    if not regs:
        out('K1: STOP -- no R0 or MCE eps_i unemployment row in either block')
        sys.exit(2)
    out(f'K1 ({"+".join(regs)}): {"FIRES" if fires else "DOES NOT FIRE"}')
    return fires


def clause5(read_b, out=print):
    ok_all, seen = True, False
    for reg in ('R0', 'MCE', 'HY'):
        cells = []
        for leg, sgn in SIGN_LEGS:
            pth = get(read_b, reg, 'eps_i', leg)
            if pth is None:
                continue
            seen = True
            v, q = maxabs(pth)
            ok = (v * sgn) > 0
            ok_all &= ok
            cells.append(f'{leg} {v:+.4f}@Q{q} {"ok" if ok else "WRONG SIGN"}')
        if cells:
            out(f'CLAUSE 5 {reg}: ' + ' | '.join(cells))
    if not seen:
        out('CLAUSE 5: STOP -- no eps_i sign leg in the read block')
        sys.exit(2)
    out(f'CLAUSE 5: {"PASS" if ok_all else "FAIL"}')
    return ok_all


def main(argv):
    args = [a for a in argv if not a.startswith('--')]
    if len(args) != 2:
        sys.exit(__doc__)
    plant = '--plant' in argv
    (bf, bk, bn), (rf, rk, rn) = parse_spec(args[0]), parse_spec(args[1])
    bb, rb = read_blocks(bf, bn), read_blocks(rf, rn)
    if not (1 <= bk <= bn and 1 <= rk <= rn):
        sys.exit('bv3_usign: STOP -- block index out of range')
    print(f'BV3 USIGN | base {bf} block {bk}/{bn} | read {rf} block {rk}/{rn}' + (' | --plant (PL1b)' if plant else ''))
    k1(bb[bk - 1], rb[rk - 1], plant)
    clause5(rb[rk - 1])
    print('BV3 USIGN: DONE')


if __name__ == '__main__':
    main(sys.argv[1:])
