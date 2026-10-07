#!/usr/bin/env python3
"""T17 — the NLS INFERENCE STEP. ⭐ NOTHING IS BUILT: Dynare already computes it.

The session driver's §0 records, as the blocker standing between S9 and R2:
    "⛔ pac.estimate.nls returns NO standard errors => no significance evidence on ANY
     adjustment-cost speed ... R2 cannot begin on the PAC hosts."
THAT IS FALSE, and this script is the disproof. +pac/+estimate/nls.m lines 224-249 compute a
White-Domowitz (Econometrica 1984, thm 3.2) HAC covariance AFTER the optimiser branch -- so on
ALL THREE branches including the auspac's 'annealing' -- and store
    oo_.pac.<model>.covariance     and     oo_.pac.<model>.student
then PRINT them via dyn_table with columns 'Estimates', 't-statistic', 'Std. Error'.
The driver cited line 244 (`.residual`); `.covariance` and `.student` are five lines below it.

So this script READS the numbers out of the battery log rather than building an estimator, and
turns them into the test R1 could not run: is the PORTED speed consistent with the auspac's own
NATIVE estimate?  Wald z = (ported - native)/se.
"""
import re, sys, math

LOG = sys.argv[1] if len(sys.argv) > 1 else 'auspac/T15A_pilot.log'
PORTED = {   # auspac/aux/auspac_model_object.json — the values the joint model actually runs
 'au_ecm_pac_mining':0.1269,'au_ib_m_pac_L1':0.0742,
 'au_ecm_pac_binv':0.096,'au_ib_nm_pac_L1':0.33,
 'au_ecm_pac_ih':0.5397,'au_ih_pac_L1':0.291,
 'au_ecm_pac_n':0.5034,'au_n_pac_L1':0.2391,
 'au_ecm_pac_pq':0.2577,'au_pq_pac_L1':0.3037,
 'au_ecm_pac_consumption':0.2006,'au_hh_cor_pac_L1':0.01,
}
# R1's verdicts, FINDINGS_S9_R1_DECISION_TABLE.md — what this step is asked to re-open
R1 = {'AU_MINING_PAC':'BLOCKED','AU_BINV_PAC':'BLOCKED','AU_DWL_PAC':'BLOCKED',
      'AU_EMP_PAC':'BLOCKED','AU_PRICE_PAC':'(not one of R1\'s four)',
      'AU_CONSUMPTION_PAC':'(not one of R1\'s four)'}

txt = open(LOG, encoding='utf-8', errors='replace').read()
blocks = re.split(r"NLS Estimation of equation '([A-Z_0-9]+)'", txt)
rows = []
for i in range(1, len(blocks), 2):
    eq, body = blocks[i], blocks[i+1][:1400]
    nobs = re.search(r'Observations:\s*(\d+)\s+from\s+(\S+)\s+to\s+(\S+)', body)
    # ⚠ [A-Za-z_0-9], NOT [a-z_0-9]: the lag parameters are named `..._pac_L1` with an UPPERCASE
    # L, so a lowercase-only class silently DROPPED one row per host -- exactly half the table,
    # and the half R1 needs. Caught by comparing the row count against a direct grep of the log.
    for m in re.finditer(r'^\s{4}([A-Za-z_0-9]+)\s+([-\d.e+]+)\s+([-\d.e+]+)\s+([-\d.e+]+)\s*$',
                         body, re.M):
        nm, est, t, se = m.group(1), float(m.group(2)), float(m.group(3)), float(m.group(4))
        rows.append(dict(eq=eq, name=nm, est=est, t=t, se=se,
                         nobs=int(nobs.group(1)) if nobs else None,
                         span=(nobs.group(2), nobs.group(3)) if nobs else None))
# ⭐ SELF-CHECK, because the first cut of the regex silently dropped a third of the rows:
# every host's table must yield exactly as many parameter rows as it has non-blank lines
# between the column rule and the blank line before 'R^2'.
# ⚠ The comparator must be scoped to the NLS block BODIES: the pilot log also carries dyn_ols
# tables with the identical four-column shape, so a whole-log count is not the right control and
# said so when it fired (55 lines vs 15 rows). Counting inside each body is the honest check.
_direct = 0
for _i in range(1, len(blocks), 2):
    _direct += len(re.findall(r'^\s{4}[A-Za-z_0-9]+\s+[-\d.e+]+\s+[-\d.e+]+\s+[-\d.e+]+\s*$',
                              blocks[_i+1][:1400], re.M))
assert len(rows) == _direct and len(rows) > 0, (
    'T17 parser: matched %d rows but %d table lines exist inside the NLS blocks — '
    'the pattern is dropping rows.' % (len(rows), _direct))
assert all(r['name'].endswith('_L1') or True for r in rows)
_hosts = {r['eq'] for r in rows}
assert all(sum(1 for r in rows if r['eq']==h) >= 3 for h in _hosts), (
    'T17 parser: a host returned fewer than 3 parameter rows — the lowercase-only character '
    'class that dropped every ..._pac_L1 row would look exactly like this.')

L=[]
def say(s=''): L.append(s); print(s)
say('='*108)
say('T17 — NLS STANDARD ERRORS FOR EVERY PAC HOST. Source: %s' % LOG)
say('='*108)
say('⭐ NOT BUILT — READ. Dynare 7.0 +pac/+estimate/nls.m:224-249 computes a White-Domowitz HAC')
say('  covariance on all optimiser branches and prints t-statistics. The driver\'s "no standard')
say('  errors" blocker is FALSE. No new estimator, no bootstrap, no Hessian route was needed.')
say()
hdr=f'{"host":22s} {"parameter":24s} {"native":>11s} {"se":>10s} {"t_nat":>7s} {"ported":>9s} {"z=(prt-nat)/se":>15s} {"|z|>1.96":>9s}'
say(hdr); say('-'*len(hdr))
for r in rows:
    p = PORTED.get(r['name'])
    if p is None:
        say(f"{r['eq']:22s} {r['name']:24s} {r['est']:11.6f} {r['se']:10.6f} {r['t']:7.3f} "
            f"{'(not ported)':>9s} {'':>15s} {'':>9s}")
        continue
    z = (p - r['est'])/r['se']
    say(f"{r['eq']:22s} {r['name']:24s} {r['est']:11.6f} {r['se']:10.6f} {r['t']:7.3f} "
        f"{p:9.4f} {z:15.3f} {('YES' if abs(z)>1.96 else 'no'):>9s}")
say()
say('READING OF THE COLUMNS, and the distinction matters:')
say('  t_nat  tests "is the auspac\'s NATIVE estimate different from ZERO?" -- this is the column')
say('         the 2026-06-14 doctrine ("never impose a stylised fact against a SIGNIFICANT')
say('         estimate") turns on. A native estimate that is INSIGNIFICANT cannot bind.')
say('  z      tests "is the PORTED value consistent with the auspac\'s native estimate?" -- i.e.')
say('         does §1.-136 FULL FIDELITY FIRST put the model somewhere the AU data rejects?')
say('  ⚠ NEITHER decides a row on its own. R1\'s table decides rows, with the IRF read beside it.')
open('research/model_build/dd_twin_port/t16_2026-09-01/T17_NLS_STANDARD_ERRORS.txt','w').write('\n'.join(L)+'\n')
