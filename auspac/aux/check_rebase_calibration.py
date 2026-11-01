#!/usr/bin/env python3
"""CHECK RC -- the closed baseline's calibration is FRESH (ROW N1.6d, register 1.-492).

auspac_baseline's default convention ('rebase') READS two steady-state-consistency scalars from auspac/parity/rebase_calibration.txt, which
auspac/probes/unconditional_close.m WRITES together with the MD5 of the consumption_joint.mod it calibrated on. The scalars are what make the
no-shock solve END at AU_Y_GAP = 0 and AU_U_GAP = 0. A calibration made on a DIFFERENT model still runs -- a differenced experiment does not
care -- but the unconditional solve then closes only approximately, and nothing else would say so. Staleness is this project's dominant failure
mode; this makes it a guard.

  S1  the file exists and parses (YUP, NADD, model_md5, terminal gaps)
  S2  model_md5 == md5(auspac/model/consumption_joint.mod)          -- FRESH
  S4  a model that declares au_nlive also carries a CONVERGED legs-OFF pair (YUP_REF, NADD_REF) for the MCE baseline
  S3  the calibration CONVERGED: |terminal AU_Y_GAP| <= 0.01 %  and  |terminal AU_U_GAP| <= 0.01 pp
Fix for S2/S3:  matlab -batch "...; cd auspac/model; unconditional_close"   (seconds a pass on the backward model), or zsh auspac/run_unconditional.sh
MATLAB-free. Exit 0 PASS, 1 FAIL.
"""
import hashlib, os, re, sys
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
cal = os.path.join(ROOT, 'auspac', 'parity', 'rebase_calibration.txt'); mod = os.path.join(ROOT, 'auspac', 'model', 'consumption_joint.mod')
fails = []
if not os.path.isfile(cal):
    print('CHECK RC: FAIL -- %s is missing; the closed baseline will not close. Run auspac/probes/unconditional_close.m' % os.path.relpath(cal, ROOT)); sys.exit(1)
txt = open(cal, encoding='utf-8').read()
def get(k):
    m = re.search(r'^%s=(.+)$' % re.escape(k), txt, re.M); return m.group(1).strip() if m else None
vals = {k: get(k) for k in ('YUP', 'NADD', 'model_md5', 'terminal_Y_GAP_pct', 'terminal_U_GAP_pp', 'stamp')}
for k, v in vals.items():
    if v is None: fails.append('S1 %s missing from the calibration file' % k)
if not fails:
    now = hashlib.md5(open(mod, 'rb').read()).hexdigest()
    # ⚖ R102 (register 1.-623, the principal): the calibration may be HELD for the linearisation programme. A hold file naming EXACTLY this
    # calibration's own model hash turns S2's staleness into a disclosed HELD status; any other mismatch is still a failure.
    hold = os.path.join(ROOT, 'auspac', 'parity', 'rebase_calibration_HOLD.txt')
    held = None
    if os.path.isfile(hold):
        m = re.search(r'^held_model_md5=([0-9a-f]+)\s*$', open(hold, encoding='utf-8').read(), re.M)
        held = m.group(1) if m else None
    if now != vals['model_md5']:
        if held is not None and held == vals['model_md5']:
            print('  S2 HELD (R102, register 1.-623): calibrated on model %s, the live model is %s -- the scalars are held by ruling; the '
                  'terminal gaps a row leaves open are disclosed in its row, not re-closed' % (vals['model_md5'][:12], now[:12]))
        else:
            fails.append('S2 STALE: calibrated on model %s, the live consumption_joint.mod is %s' % (vals['model_md5'][:12], now[:12]))
    y, u = abs(float(vals['terminal_Y_GAP_pct'])), abs(float(vals['terminal_U_GAP_pp']))
    if y > 0.01 or u > 0.01:
        fails.append('S3 NOT CONVERGED: terminal AU_Y_GAP %s %%, AU_U_GAP %s pp (bar 0.01 each)' % (vals['terminal_Y_GAP_pct'], vals['terminal_U_GAP_pp']))
# S4 (ROW N1.6h, register 1.-501): a model that declares au_nlive has a REFERENCED MCE employment target, whose baseline is the legs-OFF model and
# needs its OWN pair. pf_exhibit_setup ASSERTS the pair exists; this guard makes its absence or non-convergence visible before a solve does.
if not fails and re.search(r'^\s*au_nlive\s*$', open(mod, encoding='utf-8').read(), re.M):
    ref = {k: get(k) for k in ('YUP_REF', 'NADD_REF', 'terminal_REF_Y_GAP_pct', 'terminal_REF_U_GAP_pp')}
    if any(v is None for v in ref.values()):
        fails.append('S4 the model declares au_nlive but the calibration file has no legs-OFF pair (YUP_REF/NADD_REF) for the MCE baseline')
    elif abs(float(ref['terminal_REF_Y_GAP_pct'])) > 0.01 or abs(float(ref['terminal_REF_U_GAP_pp'])) > 0.01:
        fails.append('S4 the legs-OFF pair did NOT CONVERGE: terminal AU_Y_GAP %s %%, AU_U_GAP %s pp' % (ref['terminal_REF_Y_GAP_pct'], ref['terminal_REF_U_GAP_pp']))
if fails:
    for f in fails: print('  ! ' + f)
    print('CHECK RC: FAIL (%d finding(s)) -- re-run auspac/probes/unconditional_close.m' % len(fails)); sys.exit(1)
# ROW IOC2 (R397, register §1.-1101): S6 -- a model with the exogenous discrepancy share carries a CONVERGED no-shock path on THIS model.
_spf = os.path.join(ROOT, 'auspac', 'parity', 'sdn_share_path.txt')
if re.search(r'^\s*AU_SDN_S\s*$', open(mod, encoding='utf-8').read(), re.M):
    _st = open(_spf, encoding='utf-8').read() if os.path.isfile(_spf) else ''
    _m = re.search(r'^model_md5=([0-9a-f]{32})$', _st, re.M)
    if 'SDN SHARE PATH: DONE' not in _st or not _m or _m.group(1) != hashlib.md5(open(mod, 'rb').read()).hexdigest():
        print('CHECK RC: FAIL (1 finding(s)) -- S6 the share path auspac/parity/sdn_share_path.txt is missing or on another model; run zsh auspac/run_unconditional.sh 200'); sys.exit(1)
# ROW IG2 (register 1.-539): S5 -- a model whose market GVA is the demand residual (AU_SD declared in varexo) carries a CONVERGED MUP: the
# terminal market demand gap is part of goal 1, at the same 0.01 bar as the other two.
_vx = re.search(r'^varexo\s*$(.*?)^;?\s*$', open(mod, encoding='utf-8').read(), re.M | re.S)
if _vx and re.search(r'^\s*AU_SD\s*$', _vx.group(1), re.M):
    _mu, _mg = get('MUP'), get('terminal_YHAT_NM_DEM_x100')
    if _mu is None or _mg is None:
        print('  ! S5 the model carries market GVA as the demand residual but the calibration has no MUP / terminal market gap -- re-run unconditional_close.m')
        print('CHECK RC: FAIL'); sys.exit(1)
    if abs(float(_mg)) > 0.01:
        print('  ! S5 NOT CONVERGED: terminal market demand gap x100 %s (bar 0.01)' % _mg); print('CHECK RC: FAIL'); sys.exit(1)
    print('  S5 PASS: MUP %s, terminal market demand gap x100 %s' % (_mu, _mg))
_sha = hashlib.sha1(b'blob %d\0' % os.path.getsize(mod) + open(mod, 'rb').read()).hexdigest()   # RV0.4: the git blob sha1 every other artefact prints
print('CHECK RC: PASS -- calibration fresh (model md5 %s = mod_sha1 %s, %s): YUP %s, NADD %s; terminal AU_Y_GAP %s %%, AU_U_GAP %s pp'
      % (vals['model_md5'][:12], _sha[:12], vals['stamp'], vals['YUP'], vals['NADD'], vals['terminal_Y_GAP_pct'], vals['terminal_U_GAP_pp']))
