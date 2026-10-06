#!/usr/bin/env python3
"""nc_m4b_control.py -- THE M4 STEP B CONTROLS, pre-registered in DECISION_RULE_M4B.md §3.

⭑ WHY THIS EXISTS. Landing `pi_m` in the shared belief core makes `AU_S_GAP` READ by a core
equation for the first time. `belief_core_decl.inc` has been labelling it `fraction`; it is
`percent`. That mislabel has been INERT only because nothing read the state -- and this change
is what removes the inertness. Production's `b_pm_s_belief = 54.9` is calibrated against a
FRACTION `s_gap`, so without a visible /100 the twin's FX->import-price belief channel is
100x too strong.

⛔⛔ AND IT IS A COMPENSATING PAIR (Check B's own `yhat_us` comment documents the class in
capitals): the /100 in the EQUATION and the x100 in Check B's BRIDGE_CONST must land TOGETHER.
Fixing either alone is WORSE than fixing neither.

MATLAB-free. Run BEFORE anything is scored.
    python3 dd_twin/aux/nc_m4b_control.py
    python3 dd_twin/aux/nc_m4b_control.py --negative   # must FAIL: the /100 stripped
"""
import csv, json, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
G = lambda *p: os.path.join(ROOT, *p)
NEG = '--negative' in sys.argv
ok = True

def leg(name, passed, detail):
    global ok
    ok = ok and passed
    print(f"  {'PASS' if passed else 'FAIL':4}  {name:34} {detail}")

print("NC-M4B — the M4 STEP B controls (DECISION_RULE_M4B.md §3)")
if NEG:
    print("  ⚠ NEGATIVE CONTROL MODE: the emitted /100 is stripped in memory. THIS MUST FAIL.")

# ---------------------------------------------------------------- A. the unit class, twice
db = open(G('dd_twin', 'data', 'build_dbase.m')).read()
m = re.search(r'^\s*ln_twi\s*=\s*([^;]+);', db, re.M)
sg = re.search(r'^\s*AU_S_GAP\s*=\s*([^;]+);', db, re.M)
built_percent = bool(m and '100*log' in m.group(1).replace(' ', '')) and bool(sg and 'ln_twi' in sg.group(1))
leg('A1 construction says PERCENT', built_percent,
    f"build_dbase.m: ln_twi = {m.group(1).strip() if m else '?'}  ->  AU_S_GAP = -(ln_twi - mean)")

row = next(r for r in csv.DictReader(open(G('research','comparators/standard_shocks_2026-08-19','csv','shock_index.csv')))
           if r['shock'] == 'eps_s')
tgt, imp = abs(float(row['target_size'])), abs(float(row['impulse_R0']))
# a 10 % appreciation reads ~10 in PERCENT and ~0.10 in FRACTION. The ratio of the twin's
# normalisation target to production's own impulse on the SAME object IS the unit ratio.
cert_percent = 30.0 < tgt / imp < 300.0
leg('A2 certified normalisation agrees', cert_percent,
    f"twin target {tgt:.4f} vs production impulse_R0 {imp:.6f}  ->  ratio {tgt/imp:.1f} (~100 = two unit classes)")
leg('A3 the two determinations AGREE', built_percent and cert_percent,
    "construction and certificate both say PERCENT -- neither is a comment")

# ---------------------------------------------------------------- B. the emitted core
decl = open(G('dd_twin','blocks','belief_core_decl.inc')).read()
eqns = open(G('dd_twin','blocks','belief_core_eqns.inc')).read()
if NEG:
    eqns = eqns.replace('(AU_S_GAP(-1) - AU_S_GAP_LAG(-1))/100', '(AU_S_GAP(-1) - AU_S_GAP_LAG(-1))')

for st in ('AU_S_GAP', 'AU_S_GAP_LAG'):
    d = re.search(r'^' + st + r'\s+// (\S+)\s+(\w+)', decl, re.M)
    leg(f'B1 {st} declared percent', bool(d) and d.group(2) == 'percent',
        f"belief_core_decl.inc says `{d.group(2) if d else '?'}`")

has_pim = "[name='AU_PI_M']" in eqns
leg('B2 AU_PI_M is emitted', has_pim, 'the M4 milestone state')
if has_pim:
    body = re.search(r"\[name='AU_PI_M'\](.*?);", eqns, re.S).group(1)
    bridged = re.search(r'\(\s*AU_S_GAP\(-1\)\s*-\s*AU_S_GAP_LAG\(-1\)\s*\)\s*/\s*100', body.replace('\n', ' '))
    leg('B3 the /100 bridge is VISIBLE', bool(bridged),
        "b_pm_s_belief is calibrated on production's FRACTION s_gap; AU_S_GAP is PERCENT")
    leg('B4 no stray bridge on the AR or constant legs',
        '/100' not in body.replace('(AU_S_GAP(-1) - AU_S_GAP_LAG(-1))/100', '')
        and '*100' not in body,
        'AU_PI_M and bc_pi_ss_au are BOTH percent -- a bridge there would be an error')
    pig = re.search(r"\[name='AU_PI_GAP'\](.*?);", eqns, re.S).group(1).replace('\n', ' ')
    leg('B5 the pi_m leg reaches AU_PI_GAP', 'bc_beta_pc_m_belief' in pig and 'AU_PI_M(-1)' in pig,
        "aux_consumption.mod:192 -- beta_pc_m*(pi_m(-1) - pibar_au(-1))")
    leg('B6 that leg carries NO bridge',
        not re.search(r'bc_beta_pc_m_belief\s*\*\s*\(?\s*100', pig)
        and not re.search(r'AU_PI_M\(-1\)\s*/\s*100', pig),
        'AU_PI_M and AU_PIBAR are BOTH percent')

# ---------------------------------------------------------------- C. the compensating half
cb = open(G('dd_twin','aux','check_belief_fidelity.py')).read()
bc = re.search(r'BRIDGE_CONST = \{(.*?)\}', cb, re.S).group(1)
for st in ('s_gap', 's_gap_lag'):
    leg(f'C1 Check B bridges {st} x100',
        re.search(r"'" + st + r"':\s*\(\s*'x100'\s*,\s*100\.0\s*\)", bc) is not None,
        'the OTHER half of the compensating pair -- it must land in the SAME change')
st_map = re.search(r'STATE = \{(.*?)\n\}', cb, re.S).group(1)
for tw, pr in (('AU_S_GAP', 's_gap'), ('AU_S_GAP_LAG', 's_gap_lag'),
               ('AU_PIBAR', 'pibar_au'), ('AU_PI_M', 'pi_m')):
    # ⚠ whitespace-tolerant: a control that fails on COLUMN ALIGNMENT is testing the wrong thing.
    leg(f'C2 STATE maps {tw}', re.search(r"'" + tw + r"':\s*'" + pr + r"'", st_map) is not None,
        'without it the state is counted TWICE in OPPOSITE directions (EXTRA + MISSING)')
for st in ('pibar_au', 'pi_m'):
    leg(f'C3 NO bridge for {st}', f"'{st}':" not in bc, 'PERCENT on both sides')

# ---------------------------------------------------------------- D. mining gets nothing
par = {p['name']: p['value'] for p in json.load(open(G('dd_twin','ported','model_object.json')))['param']}
zero = all(par.get(f'h_pac_ib_m_var_{s}_lag_1', 0) == 0
           for s in ('pi_m', 's_gap', 's_gap_lag', 'pibar_au'))
mining = open(G('dd_twin','blocks','mining.mod')).read()
tags = re.search(r'var_model\([^)]*eqtags\s*=\s*\[(.*?)\]', mining, re.S)
tagtxt = tags.group(1) if tags else ''
leg('D1 production loads mining at EXACTLY 0', zero, 'all four states, h_pac_ib_m_var_*')
leg('D2 mining is given NONE of them',
    not any(f"'{s}'" in tagtxt for s in ('AU_PI_M', 'AU_S_GAP', 'AU_S_GAP_LAG', 'AU_PIBAR')),
    'KILL-4: a wired-and-weightless channel is not shipped')

# ---------------------------------------------------------------- E. the generator refuses a default
gen = open(G('dd_twin','aux','make_belief_core.py')).read()
SAT = G('archive', 'aux', 'aux_consumption.mod')
leg('E1 satellite values are PARSED, never typed',
    'SAT_PARAMS' in gen and re.search(r"aux_consumption\.mod", gen) is not None,
    'the never-hand-copy rule, extended rather than relaxed')
# ⭑ E2 is RUN, not grepped for: strip rho_pm from a TEMP COPY of the satellite, point the
# generator at it via DD_TWIN_SAT_FILE, and require a non-zero exit. ⛔ PRODUCTION IS NEVER
# WRITTEN -- an earlier version of this leg edited archive/aux/aux_consumption.mod in place and
# restored it, which worked and was still the wrong shape for a READ-ONLY file.
import subprocess, tempfile
with tempfile.TemporaryDirectory() as td:
    hacked = os.path.join(td, 'aux_consumption.mod')
    open(hacked, 'w').write(re.sub(r'(?<![A-Za-z0-9_])rho_pm(\s*=)', r'rho_pm_DISABLED\1',
                                   open(SAT).read()))
    env = dict(os.environ, DD_TWIN_SAT_FILE=hacked)
    r = subprocess.run([sys.executable, G('dd_twin','aux','make_belief_core.py')],
                       capture_output=True, text=True, env=env)
leg('E2 the generator ERRORS on an absent satellite value', r.returncode != 0,
    f"exit {r.returncode}: {(r.stderr.strip().splitlines() or [''])[-1][:78]}")
if r.returncode != 0:
    # the failed run must NOT have left the .inc files half-written
    subprocess.run([sys.executable, G('dd_twin','aux','make_belief_core.py')],
                   capture_output=True, text=True)
leg('E3 every satellite value prints a compiled cross-check',
    'SAT_CROSSCHECK' in gen, 'condition 2 of the §0 ruling -- divergence must be VISIBLE')

# ---------------------------------------------------------------- F. declared == used
# ⭑ ADDED AFTER IT FIRED FOR REAL. The first M4 STEP B core emitted bc_rho_pm's VALUE but not
# its DECLARATION, and Dynare killed the whole prices block with `Unknown symbol`. A MATLAB-free
# leg catches that in milliseconds instead of three minutes. Recorded as an amendment.
declared = set(re.findall(r'^\s*(bc_\w+)', decl, re.M))
used = set(re.findall(r'\b(bc_\w+)\b', eqns))
valued = set(re.findall(r'^\s*(bc_\w+)\s*=', open(G('dd_twin','blocks','belief_core_vals.inc')).read(), re.M))
leg('F1 every bc_* USED is DECLARED', not (used - declared),
    f"{len(used)} used, {len(used - declared)} undeclared" + (f": {sorted(used - declared)}" if used - declared else ""))
leg('F2 every bc_* USED has a VALUE', not (used - valued),
    f"{len(used - valued)} valueless" + (f": {sorted(used - valued)}" if used - valued else ""))
leg('F3 every bc_* DECLARED has a VALUE', not (declared - valued),
    f"{len(declared - valued)} valueless" + (f": {sorted(declared - valued)}" if declared - valued else ""))

print()
if NEG:
    print("NC-M4B NEGATIVE CONTROL: " + ("⛔ DID NOT FAIL — the control is worthless" if ok
                                          else "✅ FAILED as required (the stripped /100 was caught)"))
    sys.exit(0 if not ok else 1)
print("NC-M4B: " + ("PASS" if ok else "FAIL"))
sys.exit(0 if ok else 1)
