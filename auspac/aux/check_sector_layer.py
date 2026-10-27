#!/usr/bin/env python3
"""check_sector_layer.py -- CHECK SEC, the multi-industry layer's guard (research/blocks/industry/multi_industry_layer_2026-09-21; register 1.-510..-512).
READS auspac/probes/sector_layer_report.txt (written by auspac/probes/sector_layer_probe.m via auspac/run_sector_probe.sh); RUNS NOTHING.
  S0  the report is COMPLETE and was made on the LIVE consumption_joint.mod (md5) -- a stale or truncated report is NOT MEASURED, never a pass
  S1  ADDING-UP: |AU_YER - sum(five sectors) - wedge| <= 1e-8 $bn
  S2  the five nominal VA shares and the eight expenditure shares sum to 1 to 1e-8 on the no-shock, productivity and terms-of-trade paths
  S3  after a PERMANENT +1 % productivity shock every sector's output is within 0.85..1.15 at Q200 and no nominal VA share moves > 0.25 pp
  S4  after a PERMANENT terms-of-trade RISE the mining nominal share is HIGHER at Q200 (the response a first-order solve returns as zero)
STATED LIMITS: S3's band is a WALL ON SCALING, not on convergence speed (dwellings converges on its capital stock: 0.93 at Q200 is inside it).
The wedge's DRIFT on the no-shock path is PRINTED by the probe and is a disclosure, not a wall -- it measures the baseline, not the layer."""
import os, re, sys, hashlib
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.dirname(HERE)
rep = os.path.join(ROOT, 'probes', 'sector_layer_report.txt'); mod = os.path.join(ROOT, 'model', 'consumption_joint.mod')
if not os.path.isfile(rep):
    print('CHECK SEC: NOT MEASURED -- %s is missing; run zsh auspac/run_sector_probe.sh' % os.path.relpath(rep, os.path.dirname(ROOT))); sys.exit(2)
t = open(rep, encoding='utf-8').read(); F = []
m = re.search(r'model_md5=([0-9a-f]{32})', t); live = hashlib.md5(open(mod, 'rb').read()).hexdigest()
if 'SECTOR LAYER PROBE: DONE' not in t: print('CHECK SEC: NOT MEASURED -- the report is truncated (no DONE token)'); sys.exit(2)
if not m or m.group(1) != live:
    print('CHECK SEC: NOT MEASURED -- the report was made on model %s, the live consumption_joint.mod is %s; re-run auspac/run_sector_probe.sh' % (m.group(1)[:12] if m else '?', live[:12])); sys.exit(2)
num = r'([-+]?[0-9.]+(?:[eE][-+]?[0-9]+)?)'
a = re.search(r'ADDING-UP \(S1\): max .*? = ' + num, t)
if not a or float(a.group(1)) > 1e-8: F.append('S1 adding-up %s $bn > 1e-8' % (a.group(1) if a else 'ABSENT'))
s2 = re.findall(r'^(no-shock|productivity|terms of trade)\s+VA shares ' + num + r'\s+expenditure shares \(imports negative\) ' + num, t, re.M)
if len(s2) < 3: F.append('S2 only %d of 3 paths reported' % len(s2))
for lab, v, e in s2:
    if float(v) > 1e-8 or float(e) > 1e-8: F.append('S2 %s: shares sum to 1 only to %s / %s' % (lab, v, e))
blk = re.search(r'=== \(B\) PERMANENT .*?\n(.*?)\n\n', t, re.S)
for ln in (blk.group(1).splitlines() if blk else []):
    f = ln.split()
    if f and f[0] in ('mining', 'market', 'non-market', 'dwellings', 'agriculture') and not (0.85 <= float(f[-1]) <= 1.15):
        F.append('S3 %s output %+.4f at the last horizon for a +1 %% productivity shock (wall 0.85..1.15)' % (f[0], float(f[-1])))
s3 = re.search(r'=== \(S3\) NOMINAL VA SHARES.*?\n(.*?)\nAU_PGDP', t, re.S); mining_tot = None
for ln in (s3.group(1).splitlines() if s3 else []):
    parts = [x.strip() for x in ln.split('|')]
    if len(parts) >= 3:
        nm = parts[0].split()[0]; dv = float(parts[1].split()[0])
        if abs(dv) > 0.25: F.append('S3 the %s nominal share moves %+.4f pp after a productivity shock (wall 0.25)' % (nm, dv))
        if nm == 'mining' and parts[2].split(): mining_tot = float(parts[2].split()[-1])
if not s3: F.append('S3/S4 the nominal-share block is ABSENT from the report')
elif mining_tot is None or mining_tot <= 0: F.append('S4 the mining nominal share is not higher at the last horizon after a permanent terms-of-trade rise (%s)' % mining_tot)
# ROW IG2 (register 1.-539): S5 -- THE DISCREPANCY WALL, ENFORCED. The probe reads AU_SD back through AU_Q_WEDGE - AU_TLS on the no-shock path and on
# every leak arm; an absent line is a FAILURE, never a pass (an incomplete artefact is not a measurement).
s5 = re.search(r'^DISCREPANCY WALL \(S5, ENFORCED since ROW IG2\): .*? = ' + num + r' against 1e-12 : (PASS|FAIL)$', t, re.M)
if not s5: F.append('S5 the ENFORCED discrepancy wall line is ABSENT from the report')
elif s5.group(2) != 'PASS' or float(s5.group(1)) >= 1e-12: F.append('S5 DISCREPANCY WALL: max |AU_SD|/AU_YER = %s (wall 1e-12)' % s5.group(1))
if F:
    for f in F: print('  ! ' + f)
    print('CHECK SEC: FAIL (%d finding(s))' % len(F)); sys.exit(1)
print('CHECK SEC: PASS -- adding-up %s $bn; shares sum to one on three paths; every sector scales on a productivity shock; mining share %+.3f pp on a permanent terms-of-trade rise (model md5 %s = mod_sha1 %s)' % (a.group(1), mining_tot, live[:12], hashlib.sha1(b'blob %d\0' % os.path.getsize(mod) + open(mod, 'rb').read()).hexdigest()[:12]))
