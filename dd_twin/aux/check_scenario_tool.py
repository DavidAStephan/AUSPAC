#!/usr/bin/env python3
"""check_scenario_tool.py -- CHECK SCN: the dd-form scenario tool is one loop, fresh, walled, and honest about what it cannot do
(row DH6.1, register §1.-675; rulings R132, R136).

  S1  ONE LOOP: dd_twin/scenario/condition_path.m is the only file under dd_twin/ that defines `function ... condition_path`, and the two
      earlier conditioning scripts (research/dd_form_production_workflow_2026-09-25/tools/fc1_forecast_mode.m and
      dd_twin/probes/forecast_mode_smoke.m) CALL it rather than carrying their own inversion loop. A second copy of the loop is how a
      convention (the belief partner) drifts between the tool and the evidence.
  S2  DISCLOSURES: dd_twin/scenario/DISCLOSURES.txt exists, is non-empty, and every line cites a register entry `§1.-N` that exists in
      research/open project issues.md. A disclosure with no owner cannot be closed by anyone.
  S3  FRESH AND WALLED: each dd_twin/scenario/specs/EXAMPLE_*.json has every C-SPEC field, and its out/<name>/report.txt starts
      `SCENARIO <name>: WALLS PASS` and records the md5 of the LIVE dd_twin/model/consumption_joint.mod. A report written on another
      model is not evidence about this one (trap 43).
  S4  DIAGNOSTIC STAYS DIAGNOSTIC: every example report that has a bands.csv carries the text `DIAGNOSTIC -- NOT GATE EVIDENCE`.
Prints one CHECK line; exit 1 on any finding. MATLAB-free."""
import re, sys, json, hashlib, pathlib
R = pathlib.Path(__file__).resolve().parents[2]; T = R/'dd_twin'; SC = T/'scenario'
REG = (R/'research'/'open project issues.md').read_text(encoding='utf-8')
f = []
# S1
defs = [p for p in T.rglob('*.m') if '/+' not in str(p) and re.search(r'(?m)^\s*function\b[^\n]*\bcondition_path\s*\(', p.read_text(errors='replace'))]
if [str(p.relative_to(R)) for p in defs] != ['dd_twin/scenario/condition_path.m']:
    f.append(f'S1 condition_path is defined in {[str(p.relative_to(R)) for p in defs]} (expected exactly dd_twin/scenario/condition_path.m)')
for rel in ('research/dd_form_production_workflow_2026-09-25/tools/fc1_forecast_mode.m', 'dd_twin/probes/forecast_mode_smoke.m'):
    t = (R/rel).read_text(errors='replace') if (R/rel).exists() else ''
    if 'condition_path(' not in t: f.append(f'S1 {rel} does not call condition_path (a second conditioning loop)')
# S2
D = SC/'DISCLOSURES.txt'
lines = [l for l in D.read_text(encoding='utf-8').splitlines() if l.strip() and not l.startswith('#')] if D.exists() else []
if not lines: f.append('S2 DISCLOSURES.txt is missing or empty')
for l in lines:
    m = re.findall(r'§1\.-(\d+)', l)
    if not m: f.append(f'S2 disclosure with no register owner: {l[:70]}')
    for n in m:
        if not re.search(r'(?m)^### 1\.-' + n + r'\b', REG): f.append(f'S2 disclosure cites §1.-{n}, which is not in the register')
# S3 / S4
md5 = hashlib.md5((T/'model'/'consumption_joint.mod').read_bytes()).hexdigest()
specs = sorted((SC/'specs').glob('EXAMPLE_*.json'))
if not specs: f.append('S3 no EXAMPLE_*.json specs')
for sp in specs:
    s = json.loads(sp.read_text()); miss = [k for k in ('name','H','res_carry','trend','beliefs','legs','bands','draws','seed') if k not in s]
    if miss: f.append(f'S3 {sp.name} lacks {miss}'); continue
    rp = SC/'out'/s['name']/'report.txt'
    if not rp.exists(): f.append(f'S3 {sp.name}: no report (run zsh dd_twin/scenario/run_scenario.sh {sp.relative_to(R)})'); continue
    rt = rp.read_text(errors='replace')
    if not rt.startswith(f"SCENARIO {s['name']}: WALLS PASS"): f.append(f"S3 {s['name']}: report does not read WALLS PASS")
    if f'consumption_joint.mod md5 {md5}' not in rt: f.append(f"S3 {s['name']}: report is not on the live model (md5 {md5[:12]})")
    if (SC/'out'/s['name']/'bands.csv').exists() and 'DIAGNOSTIC -- NOT GATE EVIDENCE' not in rt:
        f.append(f"S4 {s['name']}: bands.csv present but the report lacks the DIAGNOSTIC token")
if f:
    for x in f: print('  ' + x)
    print(f'CHECK SCN (scenario tool): FAIL ({len(f)} finding(s))'); sys.exit(1)
print(f'CHECK SCN (scenario tool): PASS -- one conditioning loop; {len(lines)} disclosure(s) owned; {len(specs)} example report(s) fresh and walled')
