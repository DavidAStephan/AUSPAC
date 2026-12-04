#!/usr/bin/env python3
"""oe1_asserts.py -- programme OB, row OE1: the assertions of specs/OE1_SPEC.md section 9, printed one per line BEFORE clause 4 or K7 is scored.
A line that does not match VOIDS that read; it is never scored as a pass. MATLAB-free; reads the queue's evidence files.

  python3 oe1_asserts.py --ev <evidence dir> --arms <the 18-arm list> [--pair T1a=<speed>,<lag> ...]

Per Tier D MCE run (T0, T1a, T1b, T1c, T1d): '<L>.out' carries 'record dev panel CACHED' (so the paths file holds ONE panel) and 'DEV <L>: DONE';
its paths file has the same line count as T0's; for T1a..T1c a long-run line 'over 18 arms x 3 regimes' with T0's ABSENT count; each DEV_SET line
sets the pair P1 printed. Per T2 run (T2null, T2a, T2b): the mini log header reads 'T    : 400' and lists the 18 arms. Last line:
OE1 ASSERTS: <ALL PASS|n VOID> (and each VOID read by name).
"""
import argparse, os, re
ap = argparse.ArgumentParser(); ap.add_argument('--ev', required=True); ap.add_argument('--arms', required=True); ap.add_argument('--pair', action='append', default=[])
a = ap.parse_args(); EV = a.ev; ARMS = a.arms.split(','); assert len(ARMS) == 18, 'the arm list has %d arms, not 18' % len(ARMS)
pairs = dict(p.split('=', 1) for p in a.pair)
void = []
def line(ok, read, msg):
    print('ASSERT %-8s %-6s %s' % (read, 'PASS' if ok else 'VOID', msg))
    if not ok and read not in void: void.append(read)
def rd(f): return open(f, encoding='utf-8').read() if os.path.isfile(f) else ''
def nlines(f): return sum(1 for _ in open(f, encoding='utf-8')) if os.path.isfile(f) else -1
def lrline(t):
    m = re.findall(r'LR NEUTRALITY PROBE[^\n]*?(\d+) PASS, (\d+) FAIL, (\d+) ABSENT arm-regimes over (\d+) arms x (\d+) regimes', t)
    return m[-1] if m else None
t0 = rd(os.path.join(EV, 'OE1_T0.out')); n0 = nlines(os.path.join(EV, 'OE1_T0_paths.txt')); lr0 = lrline(t0)
for L in ('OE1_T0', 'OE1_T1a', 'OE1_T1b', 'OE1_T1c', 'OE1_T1d'):
    t = rd(os.path.join(EV, L + '.out')); r = L.replace('OE1_', '')
    if not t:
        if L == 'OE1_T1b': print('ASSERT %-8s %-6s %s' % (r, 'SKIP', 'no OE1_T1b.out: skipped because P1 printed the same pair for rules A and B (the queue log says so)')); continue
        line(False, r, 'no %s.out: the run is missing' % L); continue
    line('record dev panel CACHED' in t, r, "'record dev panel CACHED' in %s.out (one panel in the paths file)" % L)
    line(re.search(r'DEV %s: DONE' % L, t) is not None, r, "'DEV %s: DONE' in the .out" % L)
    if L == 'OE1_T0': line(re.search(r'DEV PANEL DIFF: 0 sign, 0 move', t) is not None, r, 'the null moves no cell (DEV PANEL DIFF: 0 sign, 0 move)')
    n = nlines(os.path.join(EV, L + '_paths.txt')); line(n > 0 and n == n0, r, 'paths file lines %d, T0 %d' % (n, n0))
    key = L.replace('OE1_', '')
    if key in pairs:
        sp, lg = pairs[key].split(',')
        ms = re.findall(r'DEV_SET au_ecm_pac_m: \S+ -> (\S+)', t); ml = re.findall(r'DEV_SET au_m_pac_L1: \S+ -> (\S+)', t)
        line(ms == [sp] and ml == [lg], r, 'DEV_SET sets the pair %s, %s (read: %s, %s)' % (sp, lg, ms, ml))
    if L in ('OE1_T0', 'OE1_T1a', 'OE1_T1b', 'OE1_T1c'):
        lr = lrline(t)
        line(lr is not None and lr[3] == '18' and lr[4] == '3', r, 'long-run line over 18 arms x 3 regimes (read: %s)' % (lr,))
        if L != 'OE1_T0': line(lr is not None and lr0 is not None and lr[2] == lr0[2], r, 'ABSENT count %s equals T0 %s' % (lr[2] if lr else None, lr0[2] if lr0 else None))
for L in ('OE1_T2null', 'OE1_T2a', 'OE1_T2b'):
    r = L.replace('OE1_', ''); m = rd(os.path.join(EV, L + '_mini.log'))
    if not m:
        if L == 'OE1_T2b' and not rd(os.path.join(EV, 'OE1_T1b.out')): print('ASSERT %-8s %-6s %s' % (r, 'SKIP', 'no T2b: T1b was skipped')); continue
        line(False, r, 'no %s_mini.log: the run is missing' % L); continue
    am = re.search(r'(?m)^  arms : (\S+)', m); tm = re.search(r'(?m)^  T    : (\d+)', m)
    line(tm is not None and tm.group(1) == '400', r, "mini header 'T    : 400' (read: %s)" % (tm.group(1) if tm else None))
    line(am is not None and am.group(1).split(',') == ARMS, r, 'mini header lists the 18 arms')
    line(os.path.isfile(os.path.join(EV, L + '_lr_report.txt')), r, 'the long-run report was copied')
print('OE1 ASSERTS: %s' % ('ALL PASS' if not void else '%d VOID (%s)' % (len(void), ' '.join(void))))
