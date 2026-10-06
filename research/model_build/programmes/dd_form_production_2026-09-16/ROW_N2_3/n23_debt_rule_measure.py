#!/usr/bin/env python3
"""ROW N2.3 -- the debt rule, measured. MATLAB-free; reads an LR report written by lr_probe.m.

Usage: python3 n23_debt_rule_measure.py [path-to-lr_neutrality_report.txt]
Default: dd_twin/probes/lr_neutrality_report.txt (L106A's report).

Produces the three tables the row's ruling rests on:
  T1  AU_W_G_GAP on every LR3 (temporary) arm x 3 regimes -- the row's literal object
  T2  AU_W_G_GAP against AU_Y_GAP -- the cross-sectional gearing
  T3  return speed by regime -- half-life from the printed Q160/Q200 pair
"""
import sys, math, statistics

PATH = sys.argv[1] if len(sys.argv) > 1 else 'dd_twin/probes/lr_neutrality_report.txt'
TOL  = 0.010          # LR3 floor, both objects (lr_probe.m)
SETW = 40             # R70 settlement window, quarters

rows = {}
stamp = ''
for ln in open(PATH):
    s = ln.strip()
    if s.startswith('run stamp:'):
        stamp = s
    if not s.startswith('LRROW'):
        continue
    f = [x.strip() for x in s.split('|')]
    if len(f) < 12 or f[1] != 'LR3':
        continue
    # LRROW | wall | arm | regime | object | unit | required | tol | dev@T/2 | dev@T-40 | dev@T | verdict
    rows.setdefault((f[2], f[3]), {})[f[4]] = (float(f[8]), float(f[9]), float(f[10]), f[11])

print(f"source : {PATH}")
print(f"{stamp}\n")
keys = sorted(rows, key=lambda k: (k[1], k[0]))
passed = lambda v: v.startswith('PASS')

print("=" * 96)
print("T1 -- AU_W_G_GAP on every LR3 arm x 3 regimes (the row's object)")
print("=" * 96)
print(f"{'arm':<15}{'reg':<5}{'Q100':>11}{'Q160':>11}{'Q200':>11}{'x floor':>9}   verdict")
print("-" * 96)
nfail = 0
for k in keys:
    w = rows[k].get('AU_W_G_GAP')
    if not w: continue
    nfail += not passed(w[3])
    print(f"{k[0]:<15}{k[1]:<5}{w[0]:>11.6f}{w[1]:>11.6f}{w[2]:>11.6f}{abs(w[2])/TOL:>9.2f}   {w[3]}")
print("-" * 96)
print(f"FAIL (incl. MOVING) on {nfail} of {len(keys)} rows\n")

print("=" * 96)
print("T2 -- AU_W_G_GAP against AU_Y_GAP: is the debt block adding a parked level of its own?")
print("=" * 96)
Y = [rows[k]['AU_Y_GAP'][2]   for k in keys if 'AU_Y_GAP'   in rows[k] and 'AU_W_G_GAP' in rows[k]]
W = [rows[k]['AU_W_G_GAP'][2] for k in keys if 'AU_Y_GAP'   in rows[k] and 'AU_W_G_GAP' in rows[k]]
n  = len(Y); mx = sum(Y)/n; my = sum(W)/n
b1 = sum((a-mx)*(b-my) for a, b in zip(Y, W)) / sum((a-mx)**2 for a in Y)
b0 = my - b1*mx
ssr = sum((b-(b0+b1*a))**2 for a, b in zip(Y, W)); sst = sum((b-my)**2 for b in W)
print(f"   OLS over all {n} LR3 rows:  W_G_GAP = {b0:+.6f} {b1:+.3f} * Y_GAP     R2 = {1-ssr/sst:.4f}")
print(f"   intercept as a fraction of the 0.010 floor: {abs(b0)/TOL:.3f}x  -- the debt block's OWN parked level")
print(f"   implied Y_GAP budget for W_G_GAP to sit inside its floor: |Y_GAP| <= {TOL/b1:.5f} pp"
      f"  ({TOL/b1/TOL:.3f}x the floor LR3 applies to Y_GAP itself)\n")
g_pass = [abs(rows[k]['AU_W_G_GAP'][2]/rows[k]['AU_Y_GAP'][2]) for k in keys
          if passed(rows[k]['AU_W_G_GAP'][3]) and abs(rows[k]['AU_Y_GAP'][2]) > 1e-5]
g_fail = [abs(rows[k]['AU_W_G_GAP'][2]/rows[k]['AU_Y_GAP'][2]) for k in keys
          if not passed(rows[k]['AU_W_G_GAP'][3]) and abs(rows[k]['AU_Y_GAP'][2]) > 1e-5]
print(f"   median |W/Y| where W_G_GAP PASSES : {statistics.median(g_pass):6.2f}  (n={len(g_pass)})")
print(f"   median |W/Y| where W_G_GAP FAILS  : {statistics.median(g_fail):6.2f}  (n={len(g_fail)})")
print("   -> a gearing present on passing and failing rows alike is STRUCTURAL, not a symptom\n")
print(f"{'arm':<15}{'reg':<5}{'Y_GAP x floor':>15}{'W_G x floor':>13}   which is outside")
print("-" * 96)
for k in sorted(keys, key=lambda k: -abs(rows[k].get('AU_W_G_GAP', (0,0,0,''))[2])):
    if 'AU_Y_GAP' not in rows[k] or 'AU_W_G_GAP' not in rows[k]: continue
    y = abs(rows[k]['AU_Y_GAP'][2])/TOL; w = abs(rows[k]['AU_W_G_GAP'][2])/TOL
    tag = 'BOTH' if y > 1 and w > 1 else ('W_G ONLY' if w > 1 else 'neither')
    print(f"{k[0]:<15}{k[1]:<5}{y:>15.2f}{w:>13.2f}   {tag}")
print()

print("=" * 96)
print("T3 -- return SPEED of AU_W_G_GAP by regime (half-life from the printed Q160 -> Q200 pair)")
print("=" * 96)
hl = {}
print(f"{'arm':<15}{'reg':<5}{'Q160':>11}{'Q200':>11}{'ratio/40q':>11}{'half-life q':>13}   verdict")
print("-" * 96)
for k in keys:
    w = rows[k].get('AU_W_G_GAP')
    if not w: continue
    q160, q200 = w[1], w[2]
    if abs(q160) > 1e-6 and q200*q160 > 0 and 0 < q200/q160 < 1:
        r = q200/q160; h = SETW*math.log(2)/math.log(1/r)
        hl.setdefault(k[1], []).append(h)
        rs, hs = f"{r:.3f}", f"{h:.1f}"
    else:
        rs, hs = "n/a", "not decaying"
    print(f"{k[0]:<15}{k[1]:<5}{q160:>11.6f}{q200:>11.6f}{rs:>11}{hs:>13}   {w[3]}")
print("-" * 96)
for r in ('R0', 'HY', 'MCE'):
    v = sorted(hl.get(r, []))
    print(f"   {r:<4} decaying rows {len(v)}/8   median half-life "
          + (f"{v[len(v)//2]:8.1f} q" if v else "   n/a"))
print("\n   The tax rule, the debt identity and all four fiscal parameters are BYTE-IDENTICAL")
print("   across consumption_joint{,_hyb,_pf,_mce}.mod -- so a regime-dependent speed cannot")
print("   be caused by, or cured by, a fiscal coefficient.")
