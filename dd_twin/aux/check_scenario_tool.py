#!/usr/bin/env python3
"""check_scenario_tool.py -- CHECK SCN: the dd-form scenario tool is one loop, fresh, walled, and honest about what it cannot do
(row DH6.1, register §1.-675; rulings R132, R136).

  S1  ONE LOOP: dd_twin/scenario/condition_path.m is the only file under dd_twin/ that defines `function ... condition_path`, and the two
      earlier conditioning scripts (research/model_build/programmes/dd_form_production_workflow_2026-09-25/tools/fc1_forecast_mode.m and
      dd_twin/probes/forecast_mode_smoke.m) CALL it rather than carrying their own inversion loop. A second copy of the loop is how a
      convention (the belief partner) drifts between the tool and the evidence.
  S2  DISCLOSURES: dd_twin/scenario/DISCLOSURES.txt exists, is non-empty, and every line cites a register entry `§1.-N` that exists in
      research/open project issues.md. A disclosure with no owner cannot be closed by anyone.
  S3  FRESH AND WALLED: each dd_twin/scenario/specs/EXAMPLE_*.json has every C-SPEC field, and its out/<name>/report.txt starts
      `SCENARIO <name>: WALLS PASS` and records the md5 of the LIVE dd_twin/model/consumption_joint.mod. A report written on another
      model is not evidence about this one (trap 43).
  S4  DIAGNOSTIC STAYS DIAGNOSTIC: every example report that has a bands.csv carries the text `DIAGNOSTIC -- NOT GATE EVIDENCE`.
  S5  FORWARD REGIMES (register §1.-697, 2026-09-29). One LEG CONVENTION: dd_twin/scenario/condition_legs.m is the only definition of
      condition_legs and BOTH loops (condition_path.m, R0; condition_path_fwd.m, MCE/HY) call it -- the loops are different algorithms,
      the meaning of a leg is not. condition_path_fwd is defined only in dd_twin/scenario/condition_path_fwd.m and called only by
      scenario_run_fwd.m and (since §1.-713, to impose a scenario before optimising) optcontrol_run.m: two callers of ONE loop. Every forward example (regime MCE or HY) carries the R9-P token `DEVIATIONS ONLY (R9-P` in its report and has
      NO level file (baseline.csv, scenario.csv) and no bands.csv in its out/ folder (R9-P, register §1.-314).
  S6  OPTIMAL CONTROL (register §1.-712, 2026-09-30). ONE FORWARD SETUP: fwd_setup is defined only in dd_twin/scenario/fwd_setup.m and
      called by exactly scenario_run_fwd.m and optcontrol_run.m, so a scenario and an optimal plan cannot solve against different
      no-shock paths; optcontrol_run.m takes its instrument and belief partner from condition_legs (the one leg convention). Each
      dd_twin/scenario/specs/OC_*.json has every optimal-control C-SPEC field and tool 'optcontrol'; its out/<name>/report.txt starts
      `OPTIMAL CONTROL <name>: WALLS PASS` and records the md5 of the LIVE consumption_joint.mod; a forward one (MCE, HY) carries the
      R9-P token and has no level file (baseline.csv, optimal.csv, forecast.csv). Every spec carries `scenario` ([] or legs, §1.-713).
Prints one CHECK line; exit 1 on any finding. MATLAB-free."""
import re, sys, json, hashlib, pathlib
R = pathlib.Path(__file__).resolve().parents[2]; T = R/'dd_twin'; SC = T/'scenario'
REG = (R/'research'/'open project issues.md').read_text(encoding='utf-8')
f = []
# S1
defs = [p for p in T.rglob('*.m') if '/+' not in str(p) and re.search(r'(?m)^\s*function\b[^\n]*\bcondition_path\s*\(', p.read_text(errors='replace'))]
if [str(p.relative_to(R)) for p in defs] != ['dd_twin/scenario/condition_path.m']:
    f.append(f'S1 condition_path is defined in {[str(p.relative_to(R)) for p in defs]} (expected exactly dd_twin/scenario/condition_path.m)')
# S5 (one leg convention; the forward loop has one caller)
def definers(name):
    return [str(p.relative_to(R)) for p in T.rglob('*.m') if '/+' not in str(p)
            and re.search(r'(?m)^\s*function\b[^\n]*\b' + name + r'\s*\(', p.read_text(errors='replace'))]
if definers('condition_legs') != ['dd_twin/scenario/condition_legs.m']:
    f.append(f"S5 condition_legs is defined in {definers('condition_legs')} (expected exactly dd_twin/scenario/condition_legs.m)")
if definers('condition_path_fwd') != ['dd_twin/scenario/condition_path_fwd.m']:
    f.append(f"S5 condition_path_fwd is defined in {definers('condition_path_fwd')} (expected exactly dd_twin/scenario/condition_path_fwd.m)")
for loop in ('condition_path.m', 'condition_path_fwd.m'):
    t = (SC/loop).read_text(errors='replace') if (SC/loop).exists() else ''
    if not re.search(r'(?m)^[^%\n]*\bcondition_legs\(', t): f.append(f'S5 {loop} does not call condition_legs (its own leg convention)')
callers = sorted(str(p.relative_to(R)) for p in T.rglob('*.m') if '/+' not in str(p) and p.name != 'condition_path_fwd.m'
                 and re.search(r'(?m)^[^%\n]*\bcondition_path_fwd\(', p.read_text(errors='replace')))
if callers != ['dd_twin/scenario/optcontrol_run.m', 'dd_twin/scenario/scenario_run_fwd.m']:
    f.append(f'S5 condition_path_fwd is called from {callers} (expected scenario_run_fwd.m and optcontrol_run.m)')
for rel in ('research/model_build/programmes/dd_form_production_workflow_2026-09-25/tools/fc1_forecast_mode.m', 'dd_twin/probes/forecast_mode_smoke.m'):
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
    s = json.loads(sp.read_text()); miss = [k for k in ('name','regime','H','res_carry','trend','beliefs','legs','bands','draws','seed') if k not in s]
    if miss: f.append(f'S3 {sp.name} lacks {miss}'); continue
    rp = SC/'out'/s['name']/'report.txt'
    if not rp.exists(): f.append(f'S3 {sp.name}: no report (run zsh dd_twin/scenario/run_scenario.sh {sp.relative_to(R)})'); continue
    rt = rp.read_text(errors='replace')
    if not rt.startswith(f"SCENARIO {s['name']}: WALLS PASS"): f.append(f"S3 {s['name']}: report does not read WALLS PASS")
    if f'consumption_joint.mod md5 {md5}' not in rt: f.append(f"S3 {s['name']}: report is not on the live model (md5 {md5[:12]})")
    if (SC/'out'/s['name']/'bands.csv').exists() and 'DIAGNOSTIC -- NOT GATE EVIDENCE' not in rt:
        f.append(f"S4 {s['name']}: bands.csv present but the report lacks the DIAGNOSTIC token")
    if s['regime'] in ('MCE', 'HY'):
        nfwd = globals().get('nfwd', 0) + 1; globals()['nfwd'] = nfwd
        if 'DEVIATIONS ONLY (R9-P' not in rt: f.append(f"S5 {s['name']}: forward report lacks the R9-P token")
        for lvl in ('baseline.csv', 'scenario.csv', 'bands.csv'):
            if (SC/'out'/s['name']/lvl).exists(): f.append(f"S5 {s['name']}: forward regime has {lvl} (R9-P publishes deviations only)")
# S6
if definers('fwd_setup') != ['dd_twin/scenario/fwd_setup.m']:
    f.append(f"S6 fwd_setup is defined in {definers('fwd_setup')} (expected exactly dd_twin/scenario/fwd_setup.m)")
fcallers = sorted(str(p.relative_to(R)) for p in T.rglob('*.m') if '/+' not in str(p) and p.name != 'fwd_setup.m'
                  and re.search(r'(?m)^[^%\n]*\bfwd_setup\(', p.read_text(errors='replace')))
if fcallers != ['dd_twin/scenario/optcontrol_run.m', 'dd_twin/scenario/scenario_run_fwd.m']:
    f.append(f'S6 fwd_setup is called from {fcallers} (expected optcontrol_run.m and scenario_run_fwd.m)')
oc = (SC/'optcontrol_run.m').read_text(errors='replace') if (SC/'optcontrol_run.m').exists() else ''
if not re.search(r'(?m)^[^%\n]*\bcondition_legs\(', oc): f.append('S6 optcontrol_run.m does not take its instrument from condition_legs')
ocspecs = sorted((SC/'specs').glob('OC_*.json'))
for sp in ocspecs:
    s = json.loads(sp.read_text())
    miss = [k for k in ('name','tool','regime','H','Hc','Hl','beta','activity','weights','elb','u_floor','res_carry','trend','beliefs','sensitivity','scenario') if k not in s]
    if miss or s.get('tool') != 'optcontrol': f.append(f"S6 {sp.name} lacks {miss} or is not tool 'optcontrol'"); continue
    rp = SC/'out'/s['name']/'report.txt'
    if not rp.exists(): f.append(f'S6 {sp.name}: no report (run zsh dd_twin/scenario/run_scenario.sh {sp.relative_to(R)})'); continue
    rt = rp.read_text(errors='replace')
    if not rt.startswith(f"OPTIMAL CONTROL {s['name']}: WALLS PASS"): f.append(f"S6 {s['name']}: report does not read WALLS PASS")
    if f'consumption_joint.mod md5 {md5}' not in rt: f.append(f"S6 {s['name']}: report is not on the live model (md5 {md5[:12]})")
    if s['regime'] in ('MCE', 'HY'):
        if 'DEVIATIONS ONLY (R9-P' not in rt: f.append(f"S6 {s['name']}: forward report lacks the R9-P token")
        for lvl in ('baseline.csv', 'optimal.csv', 'forecast.csv'):
            if (SC/'out'/s['name']/lvl).exists(): f.append(f"S6 {s['name']}: forward regime has {lvl} (R9-P publishes deviations only)")
if f:
    for x in f: print('  ' + x)
    print(f'CHECK SCN (scenario tool): FAIL ({len(f)} finding(s))'); sys.exit(1)
print(f'CHECK SCN (scenario tool): PASS -- one leg convention, one loop per regime class; {len(lines)} disclosure(s) owned; '
      f'{len(specs)} example report(s) fresh and walled ({globals().get("nfwd", 0)} forward, deviations only); '
      f'{len(ocspecs)} optimal-control report(s) fresh and walled, one forward setup')
