#!/usr/bin/env python3
"""check_disclosure_numbers.py -- CHECK DN (row RV0.5, 2026-10-27, register §1.-1049): DISCLOSURE NUMBERS AGAINST THE LIVE CLASS TABLE.

WHY. The 2026-10-27 review found four standing disclosure lines a landing or more behind the published IRF table, one of them
asserting "inside the RBA band" for a cell that had moved outside it. DISCLOSURES.txt is printed at the foot of every scenario
report, so a stale number there is published. Check G guards PARAMETER values in prose; nothing guarded IRF numbers in the
disclosures.

WHAT. A disclosure line may carry pointers `{shock/leg/REG}` (REG = R0, PF (the MCE column) or HY) placed right AFTER the number they
check. For every pointer the guard takes the nearest signed decimal number before it in the same line and compares it with the
live peak in auspac/probes/class_table_report.txt:
  S1  the pointer resolves (shock block, leg row and regime column all exist)          -- else FAIL
  S2  |quoted - live| <= 0.0051 + 0.02*|live|  (two-decimal rounding plus 2 %)         -- else FAIL: re-quote the number
  S3  the class table is on the live model (its P5 line names the live mod_sha1)       -- else NOT MEASURED (exit 2)
USAGE  python3 auspac/aux/check_disclosure_numbers.py [--selftest]
"""
import os, re, subprocess, sys
ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..'))
DISC = os.path.join(ROOT, 'auspac/scenario/DISCLOSURES.txt')
CT = os.path.join(ROOT, 'auspac/probes/class_table_report.txt')
MOD = os.path.join(ROOT, 'auspac/model/consumption_joint.mod')
PTR = re.compile(r'\{(eps_[A-Za-z0-9_]+)/([a-z0-9_]+)/(R0|PF|HY)\}')
NUM = re.compile(r'[+\-−]?\d+\.\d+')
VAL = re.compile(r'([+-]\d+\.\d+) @Q')


def table(text):
    T, shock = {}, None
    for l in text.splitlines():
        m = re.match(r'^-- (eps_[A-Za-z0-9_]+) ', l)
        if m: shock = m.group(1); continue
        if l.startswith('====') : shock = None
        m = re.match(r'^  ([a-z0-9_]+)\s', l)
        if shock and m and not l.strip().startswith(('LEAD', 'CAUSE', 'leg ')):
            v = VAL.findall(l)
            if len(v) >= 3: T[(shock, m.group(1))] = {'R0': float(v[0]), 'PF': float(v[1]), 'HY': float(v[2])}
    return T


def quoted_before(line, pos):
    nums = [m for m in NUM.finditer(line[:pos])]
    return float(nums[-1].group(0).replace('−', '-')) if nums else None


def check(lines, T):
    F, n = [], 0
    for l in lines:
        for m in PTR.finditer(l):
            n += 1; key = (m.group(1), m.group(2)); reg = m.group(3)
            if key not in T: F.append(f'S1 {m.group(0)} does not resolve in the class table'); continue
            live = T[key][reg]; q = quoted_before(l, m.start())
            if q is None: F.append(f'S1 {m.group(0)} has no number before it'); continue
            if abs(q - live) > 0.0051 + 0.02 * abs(live):
                F.append(f'S2 {m.group(0)}: the line says {q:+.4f}, the live table {live:+.4f} -- re-quote it (line "{l[:50]}...")')
    return F, n


def selftest():
    ct = "-- eps_i (100bp) ----\n  leg  band R0 v PF v HY\n  gdp_pct  -0.68..-0.147   -0.2770 @Q9(c) INSIDE  -0.3322 @Q8  INSIDE  -0.3491 @Q9 (INSIDE)\n"
    T = table(ct); assert T[('eps_i', 'gdp_pct')]['PF'] == -0.3322, T
    F, n = check(['1. GDP falls −0.28 % in R0 {eps_i/gdp_pct/R0} and -0.33 in MCE {eps_i/gdp_pct/PF}.'], T); assert not F and n == 2, F
    F, _ = check(['1. GDP falls -0.20 % in R0 {eps_i/gdp_pct/R0}.'], T); assert F and F[0].startswith('S2'), F
    F, _ = check(['1. x -0.2 {eps_i/nope/R0}'], T); assert F and F[0].startswith('S1'), F
    print('CHECK DN selftest: PASS (resolve, tolerance, stale quote, unknown leg)')


def main():
    if '--selftest' in sys.argv: selftest(); return 0
    ct = open(CT, encoding='utf-8').read()
    sha = subprocess.run(['git', 'hash-object', MOD], capture_output=True, text=True, cwd=ROOT).stdout.strip()
    m = re.search(r'P5 PASS -- mod_sha1 entry=([0-9a-f]{12})', ct)
    if not m or not sha.startswith(m.group(1)):
        print(f'CHECK DN: NOT MEASURED -- the class table was made on {m.group(1) if m else "?"}, the live model is {sha[:12]}; re-run the class table'); return 2
    lines = [l for l in open(DISC, encoding='utf-8').read().splitlines() if re.match(r'^\d+\. ', l)]
    F, n = check(lines, table(ct))
    for f in F: print('  ! ' + f)
    if F: print(f'CHECK DN: FAIL -- {len(F)} of {n} disclosure pointer(s) disagree with the live class table'); return 1
    print(f'CHECK DN: PASS -- {n} disclosure pointer(s) on {sum(bool(PTR.search(l)) for l in lines)} line(s) agree with the live class table (model {sha[:12]})')
    return 0


if __name__ == '__main__':
    sys.exit(main())
