#!/usr/bin/env python3
"""check_scenario_tool.py -- CHECK SCN: the dd-form scenario tool is one loop, fresh, walled, and honest about what it cannot do
(row DH6.1, register §1.-675; rulings R132, R136).

  S1  ONE LOOP: auspac/scenario/condition_path.m is the only file under auspac/ that defines `function ... condition_path`, and the two
      earlier conditioning scripts (research/model_build/programmes/dd_form_production_workflow_2026-09-25/tools/fc1_forecast_mode.m and
      auspac/probes/forecast_mode_smoke.m) CALL it rather than carrying their own inversion loop. A second copy of the loop is how a
      convention (the belief partner) drifts between the tool and the evidence.
  S2  DISCLOSURES: auspac/scenario/DISCLOSURES.txt exists, is non-empty, and every line cites a register entry `§1.-N` that exists in
      research/open project issues.md. A disclosure with no owner cannot be closed by anyone.
  S3  FRESH AND WALLED, IN TWO CLASSES (row DB0.5, register §1.-737, 2026-10-07; auspac/BATTERY_TIERS.md §4): each
      auspac/scenario/specs/EXAMPLE_*.json (the LANDING set, bands none, about 15 min in all) has every C-SPEC field and its
      out/<name>/report.txt starts `SCENARIO <name>: WALLS PASS` and records the md5 of the LIVE auspac/model/consumption_joint.mod;
      each PHASE_EXAMPLE_*.json (the band-bearing twins, about 30 min each) is walled the same way but is fresh against the RECORD
      model: the `mod_sha1` of the newest auspac/ledger/*.done whose `BATTERY TIER` is close or record (a token with no TIER line is
      history and counts as record; a landing-tier token never moves this anchor), so a landing row re-runs the cheap EXAMPLE_* set and the
      phase close (T3) regenerates the rest. A report written on another model is not evidence about this one (trap 43).
  S4  DIAGNOSTIC STAYS DIAGNOSTIC: every example report that has a bands.csv carries the text `DIAGNOSTIC -- NOT GATE EVIDENCE`.
  S5  FORWARD REGIMES (register §1.-697, 2026-09-29). One LEG CONVENTION: auspac/scenario/condition_legs.m is the only definition of
      condition_legs and BOTH loops (condition_path.m, R0; condition_path_fwd.m, MCE/HY) call it -- the loops are different algorithms,
      the meaning of a leg is not. condition_path_fwd is defined only in auspac/scenario/condition_path_fwd.m and called only by
      scenario_run_fwd.m and (since §1.-713, to impose a scenario before optimising) optcontrol_run.m: two callers of ONE loop. Every forward example (regime MCE or HY) carries the R9-P token `DEVIATIONS ONLY (R9-P` in its report and has
      NO level file (baseline.csv, scenario.csv) and no bands.csv in its out/ folder (R9-P, register §1.-314).
  S6  OPTIMAL CONTROL (register §1.-712, 2026-09-30). ONE FORWARD SETUP: fwd_setup is defined only in auspac/scenario/fwd_setup.m and
      called by exactly scenario_run_fwd.m and optcontrol_run.m, so a scenario and an optimal plan cannot solve against different
      no-shock paths; optcontrol_run.m takes its instrument and belief partner from condition_legs (the one leg convention). Each
      auspac/scenario/specs/PHASE_OC_*.json has every optimal-control C-SPEC field and tool 'optcontrol'; its out/<name>/report.txt starts
      `OPTIMAL CONTROL <name>: WALLS PASS` and records the sha1 of the RECORD model (the S3 record class; DB0.5); a forward one (MCE, HY) carries the
      R9-P token and has no level file (baseline.csv, optimal.csv, forecast.csv). Every spec carries `scenario` ([] or legs, §1.-713).
  S7  RULE REFUSAL (row DB3.5): scenario_run.m and optcontrol_run.m refuse a spec carrying a policy-rule, anchor or r* field (C-RULE);
      specs/REFUSE_rule_change.json is the test spec and must never yield a WALLS PASS report.
  S8  DISCLOSURE COUNT (row DB6.7): every example and optimal-control report carries exactly as many numbered disclosure lines as
      DISCLOSURES.txt has; a report written before the list changed is stale and must be re-run.
  S9  SURPRISE SEQUENCE (row DB8, register §1.-766, 2026-10-09). condition_path_surprise is defined only in
      auspac/scenario/condition_path_surprise.m and called only by scenario_run_fwd.m and the probe that walls it (probes/surprise_probe.m,
      the K = 1 identity control); it wraps condition_path_fwd, so S5's caller list names it and the probe. Every spec with
      `credibility: surprise` is a forward spec whose report carries the token `SEQUENCE OF UNANNOUNCED SURPRISES`, the wall `C-EQ-S 1`
      and a `C-SEQ` block, and whose out/ folder holds deviations_announced.csv (the announced twin) and no level file; at least one
      landing-set example (EXAMPLE_*.json) is a surprise spec, so the identity wall is run on the live model at every landing.
Prints one CHECK line; exit 1 on any finding. MATLAB-free."""
import re, sys, json, hashlib, pathlib
R = pathlib.Path(__file__).resolve().parents[2]; T = R/'auspac'; SC = T/'scenario'
REG = (R/'research'/'open project issues.md').read_text(encoding='utf-8')
f = []
# S1
defs = [p for p in T.rglob('*.m') if '/+' not in str(p) and re.search(r'(?m)^\s*function\b[^\n]*\bcondition_path\s*\(', p.read_text(errors='replace'))]
if [str(p.relative_to(R)) for p in defs] != ['auspac/scenario/condition_path.m']:
    f.append(f'S1 condition_path is defined in {[str(p.relative_to(R)) for p in defs]} (expected exactly auspac/scenario/condition_path.m)')
# S5 (one leg convention; the forward loop has one caller)
def definers(name):
    return [str(p.relative_to(R)) for p in T.rglob('*.m') if '/+' not in str(p)
            and re.search(r'(?m)^\s*function\b[^\n]*\b' + name + r'\s*\(', p.read_text(errors='replace'))]
if definers('condition_legs') != ['auspac/scenario/condition_legs.m']:
    f.append(f"S5 condition_legs is defined in {definers('condition_legs')} (expected exactly auspac/scenario/condition_legs.m)")
if definers('condition_path_fwd') != ['auspac/scenario/condition_path_fwd.m']:
    f.append(f"S5 condition_path_fwd is defined in {definers('condition_path_fwd')} (expected exactly auspac/scenario/condition_path_fwd.m)")
for loop in ('condition_path.m', 'condition_path_fwd.m'):
    t = (SC/loop).read_text(errors='replace') if (SC/loop).exists() else ''
    if not re.search(r'(?m)^[^%\n]*\bcondition_legs\(', t): f.append(f'S5 {loop} does not call condition_legs (its own leg convention)')
callers = sorted(str(p.relative_to(R)) for p in T.rglob('*.m') if '/+' not in str(p) and p.name != 'condition_path_fwd.m'
                 and re.search(r'(?m)^[^%\n]*\bcondition_path_fwd\(', p.read_text(errors='replace')))
if callers != ['auspac/probes/surprise_probe.m', 'auspac/scenario/condition_path_surprise.m', 'auspac/scenario/optcontrol_run.m', 'auspac/scenario/scenario_run_fwd.m']:
    f.append(f'S5 condition_path_fwd is called from {callers} (expected scenario_run_fwd.m, optcontrol_run.m, the surprise sequencer and its probe; S9)')
for rel in ('research/model_build/programmes/dd_form_production_workflow_2026-09-25/tools/fc1_forecast_mode.m', 'auspac/probes/forecast_mode_smoke.m'):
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
# S3 / S4 -- two freshness classes (DB0.5): EXAMPLE_* on the live model, PHASE_* on the record model
md5 = hashlib.md5((T/'model'/'consumption_joint.mod').read_bytes()).hexdigest()
def record_model():
    """(mod_sha1[:12], tag) of the newest auspac/ledger/*.done that is a phase-close or record battery: a token with no `BATTERY TIER`
    line is history (every pre-DB0.5 battery) and counts; `BATTERY TIER landing` never moves the anchor."""
    for p in sorted((T/'ledger').glob('*.done'), key=lambda q: q.stat().st_mtime, reverse=True):
        txt = p.read_text(errors='replace')
        tier = re.search(r'(?m)^BATTERY TIER (\w+)', txt)
        if tier and tier.group(1) not in ('close', 'record'): continue
        m = re.search(r'mod_sha1 ([0-9a-f]{12})', txt)
        if m: return m.group(1), p.stem
    return None, None
rec12, rectag = record_model()
if rec12 is None: f.append('S3 no auspac/ledger/*.done records a mod_sha1 for the record class')
def fresh(rt, cls):
    if cls == 'live': return f'consumption_joint.mod md5 {md5}' in rt
    m = re.search(r'model sha1 ([0-9a-f]{40})', rt)
    return bool(m and rec12 and m.group(1).startswith(rec12))
def whichmodel(cls): return f'the live model (md5 {md5[:12]})' if cls == 'live' else f'the record model ({rec12}, battery {rectag})'
specs = sorted((SC/'specs').glob('EXAMPLE_*.json')) + sorted((SC/'specs').glob('PHASE_EXAMPLE_*.json'))
nlive = sum(sp.name.startswith('EXAMPLE_') for sp in specs); nphase = len(specs) - nlive
if not nlive: f.append('S3 no EXAMPLE_*.json specs (the landing set)')
for sp in specs:
    cls = 'live' if sp.name.startswith('EXAMPLE_') else 'record'
    s = json.loads(sp.read_text()); miss = [k for k in ('name','regime','H','res_carry','trend','beliefs','legs','bands','draws','seed') if k not in s]
    if miss: f.append(f'S3 {sp.name} lacks {miss}'); continue
    if cls == 'live' and s['bands'] != 'none': f.append(f"S3 {sp.name}: a landing-set example must set bands none (its band twin is PHASE_EXAMPLE_*_bands)")
    rp = SC/'out'/s['name']/'report.txt'
    if not rp.exists(): f.append(f'S3 {sp.name}: no report (run zsh auspac/scenario/run_scenario.sh {sp.relative_to(R)})'); continue
    rt = rp.read_text(errors='replace')
    if not rt.startswith(f"SCENARIO {s['name']}: WALLS PASS"): f.append(f"S3 {s['name']}: report does not read WALLS PASS")
    if not fresh(rt, cls): f.append(f"S3 {s['name']} ({cls} class): report is not on {whichmodel(cls)}")
    if (SC/'out'/s['name']/'bands.csv').exists() and 'DIAGNOSTIC -- NOT GATE EVIDENCE' not in rt:
        f.append(f"S4 {s['name']}: bands.csv present but the report lacks the DIAGNOSTIC token")
    if s['regime'] in ('MCE', 'HY'):
        nfwd = globals().get('nfwd', 0) + 1; globals()['nfwd'] = nfwd
        if 'DEVIATIONS ONLY (R9-P' not in rt: f.append(f"S5 {s['name']}: forward report lacks the R9-P token")
        for lvl in ('baseline.csv', 'scenario.csv', 'bands.csv'):
            if (SC/'out'/s['name']/lvl).exists(): f.append(f"S5 {s['name']}: forward regime has {lvl} (R9-P publishes deviations only)")
# S6
if definers('fwd_setup') != ['auspac/scenario/fwd_setup.m']:
    f.append(f"S6 fwd_setup is defined in {definers('fwd_setup')} (expected exactly auspac/scenario/fwd_setup.m)")
fcallers = sorted(str(p.relative_to(R)) for p in T.rglob('*.m') if '/+' not in str(p) and p.name != 'fwd_setup.m'
                  and re.search(r'(?m)^[^%\n]*\bfwd_setup\(', p.read_text(errors='replace')))
if fcallers != ['auspac/probes/surprise_probe.m', 'auspac/scenario/optcontrol_run.m', 'auspac/scenario/scenario_run_fwd.m']:
    f.append(f'S6 fwd_setup is called from {fcallers} (expected optcontrol_run.m, scenario_run_fwd.m and the surprise probe, which walls the sequencer on the same setup; S9)')
oc = (SC/'optcontrol_run.m').read_text(errors='replace') if (SC/'optcontrol_run.m').exists() else ''
if not re.search(r'(?m)^[^%\n]*\bcondition_legs\(', oc): f.append('S6 optcontrol_run.m does not take its instrument from condition_legs')
ocspecs = sorted((SC/'specs').glob('PHASE_OC_*.json'))
# R417 (register §1.-1145, the T3 trim): a PHASE_OC report solved on an older model is record-class FRESH when it carries a CITED line naming the
# record AND oc_cite.py's test passes NOW (its inputs unchanged, its regime's class table and, for R0, the forecast of record within tolerance).
def oc_cited(sp, s, rt):
    if not (rec12 and re.search(r'(?m)^CITED at T3 \S+ on the record %s ' % rec12, rt)): return False
    import importlib.util as _iu
    _s = _iu.spec_from_file_location('oc_cite', str(SC/'oc_cite.py')); _m = _iu.module_from_spec(_s); _s.loader.exec_module(_m)
    return _m.check_one(str(sp), s)[0]
for sp in sorted((SC/'specs').glob('OC_*.json')): f.append(f'S6 {sp.name}: an optimal-control spec outside the PHASE_OC_* tier (DB0.5)')
for sp in ocspecs:
    s = json.loads(sp.read_text())
    miss = [k for k in ('name','tool','regime','H','Hc','Hl','beta','activity','weights','elb','u_floor','res_carry','trend','beliefs','sensitivity','scenario') if k not in s]
    if miss or s.get('tool') != 'optcontrol': f.append(f"S6 {sp.name} lacks {miss} or is not tool 'optcontrol'"); continue
    rp = SC/'out'/s['name']/'report.txt'
    if not rp.exists(): f.append(f'S6 {sp.name}: no report (run zsh auspac/scenario/run_scenario.sh {sp.relative_to(R)})'); continue
    rt = rp.read_text(errors='replace')
    if not rt.startswith(f"OPTIMAL CONTROL {s['name']}: WALLS PASS"): f.append(f"S6 {s['name']}: report does not read WALLS PASS")
    if not fresh(rt, 'record') and not oc_cited(sp, s, rt): f.append(f"S6 {s['name']} (record class): report is not on {whichmodel('record')}, nor CITED on it (oc_cite.py, R417)")
    if s['regime'] in ('MCE', 'HY'):
        if 'DEVIATIONS ONLY (R9-P' not in rt: f.append(f"S6 {s['name']}: forward report lacks the R9-P token")
        for lvl in ('baseline.csv', 'optimal.csv', 'forecast.csv'):
            if (SC/'out'/s['name']/lvl).exists(): f.append(f"S6 {s['name']}: forward regime has {lvl} (R9-P publishes deviations only)")
# S7 (row DB3.5, 2026-10-07, register §1.-743): the tool REFUSES a spec that would change the policy rule, the anchor or add an r* path.
KEYS = ('au_taylor_rho', 'au_taylor_pi_r', 'au_taylor_u_r', 'au_omega_pibar', 'au_lambda_pibar', 'rstar', 'r_star', 'params', 'set', 'switches')
for w in ('scenario_run.m', 'optcontrol_run.m'):
    wt = (SC/w).read_text(errors='replace')
    if 'C-RULE' not in wt or any(f"'{k}'" not in wt for k in KEYS): f.append(f'S7 {w} lacks the C-RULE refusal of {KEYS}')
fwd = (SC/'scenario_run_fwd.m').read_text(errors='replace')
if 'jsondecode' in fwd: f.append('S7 scenario_run_fwd.m decodes its own spec (it must receive S from scenario_run, which refuses)')
rspec = SC/'specs'/'REFUSE_rule_change.json'
if not rspec.exists(): f.append('S7 specs/REFUSE_rule_change.json is missing')
else:
    rs = json.loads(rspec.read_text())
    if not any(k in rs for k in KEYS): f.append('S7 REFUSE_rule_change.json carries no forbidden field')
    rrp = SC/'out'/rs['name']/'report.txt'
    if rrp.exists() and rrp.read_text(errors='replace').startswith(f"SCENARIO {rs['name']}: WALLS PASS"): f.append('S7 the REFUSE spec produced a WALLS PASS report: the refusal did not fire')
# S8 (row DB6.7, 2026-10-07): a report's disclosure block must carry every line of DISCLOSURES.txt -- the examples go stale the moment
# the list changes (16 of 28 did, REVIEW §3.7), so the count is checked on every example and optimal-control report.
import re as _re
ndisc = len(lines)
s8b_stale = []
for sp in specs + ocspecs:
    s = json.loads(sp.read_text()); rp = SC/'out'/s['name']/'report.txt'
    if not rp.exists(): continue
    rt = rp.read_text(errors='replace'); blk = rt[rt.find('DISCLOSURES (auspac/scenario/DISCLOSURES.txt'):] if 'DISCLOSURES (auspac/scenario/DISCLOSURES.txt' in rt else rt[rt.find('standing model properties'):]
    got = len(_re.findall(r'(?m)^\d+\. ', blk))
    if got != ndisc: f.append(f"S8 {s['name']}: report carries {got} disclosure line(s), DISCLOSURES.txt has {ndisc} -- re-run it (run_scenario.sh)")
    # S8b (row RV0, 2026-10-27, register §1.-1049): S8 counts lines; a refreshed line with the same count left 18 reports publishing superseded
    # text with nothing to say so. S8b compares the TEXT and NOTES the stale reports (printed in the verdict; not a failure -- re-running every
    # PHASE report is a phase-close act, BATTERY_TIERS §4).
    if got == ndisc and set(l.strip() for l in lines) - set(x.strip() for x in blk.splitlines()): s8b_stale.append(s['name'])
# S9 (row DB8, register §1.-766): the surprise sequencer is one file with two callers; every surprise spec is walled and carries its twin.
if definers('condition_path_surprise') != ['auspac/scenario/condition_path_surprise.m']:
    f.append(f"S9 condition_path_surprise is defined in {definers('condition_path_surprise')} (expected exactly auspac/scenario/condition_path_surprise.m)")
scallers = sorted(str(p.relative_to(R)) for p in T.rglob('*.m') if '/+' not in str(p) and p.name != 'condition_path_surprise.m'
                  and re.search(r'(?m)^[^%\n]*\bcondition_path_surprise\(', p.read_text(errors='replace')))
if scallers != ['auspac/probes/surprise_probe.m', 'auspac/scenario/scenario_run_fwd.m']:
    f.append(f'S9 condition_path_surprise is called from {scallers} (expected scenario_run_fwd.m and probes/surprise_probe.m)')
nsurp = 0
for sp in sorted((SC/'specs').glob('*.json')):
    s = json.loads(sp.read_text())
    cr = s.get('credibility', 'announced')
    if isinstance(cr, (int, float)) and not isinstance(cr, bool):   # ROW PC1 (register §1.-783): partial credibility
        if not (0 < cr < 1): f.append(f"S9 {sp.name}: numeric credibility {cr} outside (0, 1)"); continue
        if s.get('regime') not in ('MCE', 'HY'): f.append(f"S9 {sp.name}: partial credibility on regime {s.get('regime')}"); continue
        rp = SC/'out'/s['name']/'report.txt'
        if rp.exists():
            rt = rp.read_text(errors='replace')
            for tok, why in (('PARTIALLY CREDIBLE ANNOUNCEMENT', 'the partial token'), ('C-EQ-S 1 (', 'the passing identity wall C-EQ-S 1'), ('C-SEQ (no bar)', 'the C-SEQ block')):
                if tok not in rt: f.append(f"S9 {s['name']}: report lacks {why}")
            if not (SC/'out'/s['name']/'deviations_announced.csv').exists(): f.append(f"S9 {s['name']}: no deviations_announced.csv")
        continue
    if cr != 'surprise': continue
    if s.get('regime') not in ('MCE', 'HY'): f.append(f"S9 {sp.name}: credibility surprise on regime {s.get('regime')} (forward regimes only)"); continue
    if sp.name.startswith('EXAMPLE_'): nsurp += 1
    rp = SC/'out'/s['name']/'report.txt'
    if not rp.exists(): continue                      # S3 already reports a missing landing-set report
    rt = rp.read_text(errors='replace')
    if 'SEQUENCE OF UNANNOUNCED SURPRISES' not in rt: f.append(f"S9 {s['name']}: report lacks the surprise token")
    if 'C-EQ-S 1 (' not in rt: f.append(f"S9 {s['name']}: report lacks the passing identity wall C-EQ-S 1")
    if 'C-SEQ (no bar)' not in rt: f.append(f"S9 {s['name']}: report lacks the C-SEQ block")
    if not (SC/'out'/s['name']/'deviations_announced.csv').exists(): f.append(f"S9 {s['name']}: no deviations_announced.csv (the announced twin)")
if nsurp == 0: f.append('S9 no landing-set example carries credibility surprise (the identity wall is not run at a landing)')
if f:
    for x in f: print('  ' + x)
    print(f'CHECK SCN (scenario tool): FAIL ({len(f)} finding(s))'); sys.exit(1)
print(f'CHECK SCN (scenario tool): PASS -- one leg convention, one loop per regime class; {len(lines)} disclosure(s) owned; '
      f'{nlive} landing example report(s) fresh on the live model and {nphase} band twin(s) on the record model {rec12} ({rectag}) '
      f'({globals().get("nfwd", 0)} forward, deviations only, {nsurp} surprise sequence(s) walled by the K = 1 identity); {len(ocspecs)} optimal-control report(s) on the record model, one forward setup; '
      f'S8b note: {len(s8b_stale)} report(s) carry superseded disclosure text (re-run at the next landing / phase close)')
