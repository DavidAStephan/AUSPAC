#!/usr/bin/env python3
"""build_worklist.py -- the text pass's work list: every comment of the 2026-12-02 RDP review, where its quote sits in the paper sources,
the verdict the model workflow gave it (RULINGS_MEMO.md section 6, or UNREAD), what the RDRL1 batch did about it, the bucket that sets what
an editor may do, and the unit (file group) that owns it. Run from the repo root after tools/locate_quotes.py. Writes ../worklist.json."""
import json, os, re, collections as C
H = os.path.dirname(os.path.abspath(__file__)); R = os.path.abspath(os.path.join(H, '../../../..'))
com = json.load(open(os.path.join(H, 'comments_located.json')))
memo = open(R + '/research/audits_reviews/rdp_feedback_2026-12-02/RULINGS_MEMO.md').read()
for l in memo[memo.index('## 6. All comments read'):].splitlines():
    r = re.match(r'\|\s*(\d+)\s*\|\s*([A-Z]+)\s*\|\s*(\w+)\s*\|\s*(.*)\|\s*$', l)
    if r and str(int(r[1])) in com: com[str(int(r[1]))].update(verdict=r[2], memo_imp=r[3], memo_action=r[4].strip())

# what the RDRL1 batch (register 1.-1236, commit 947d9170b) did, by comment [stated: PLAN.md of rdp_review_rows_2026-12-02]
BATCH = {
 26: 'LANDED RV1: the price-demand slope 0.09 now multiplies the market gap CONTRIBUTION (no /0.583)', 14: 'LANDED RV1 (see 26)',
 85: 'LANDED RV2: AU_S_BAR history built with the two-part commodity law (sbar_two_part.m); au_sp_rho 0.354', 111: 'LANDED RV2 (see 85)', 180: 'LANDED RV2 (see 85)',
 105: 'LANDED RV3: household illiquid and housing stocks carry deviations at REAL trend growth', 30: 'LANDED RV5: MCE consumption labour leg reads effective-labour growth with no reference',
 145: 'READ, NOT ADOPTED (D4): au_theta_feer 0.5895 kept and now recorded as a CALIBRATION, not derived', 47: 'WITHDRAWN (D6): market-sector CES deepening breaks the MCE terminal condition; aggregate form kept',
 41: 'LANDED RV15: visible /100 on fiscal property income (reporting only)', 104: 'LANDED RV104: assert on the belief laws behind AU_PV_FRB', 202: 'LANDED RV202: R69 assert covers au_g_g',
 215: 'LANDED RV17: R0 scored on its own extremum; Q200 a separate long-run read', 185: 'LANDED RV18: unemployment-gap rows sign-only', 274: 'LANDED RV19: monetary class bands from one digitisation',
 10: 'LANDED D20: provenance classifier fixed (au_ecm_pac_binv, au_pq_ygap_sr now CALIBRATED)',
 255: 'OPEN FOR THE PRINCIPAL (D7): public-hiring share form; disclosed', 98: 'OPEN FOR THE PRINCIPAL (D8): fuel tie to the commodity index; disclosed',
 206: 'OPEN FOR THE PRINCIPAL (D11): import sample; kept (a)', 254: 'OPEN FOR THE PRINCIPAL (D11)',
 99: 'READ (D12): native price speed 0.0251 fails wall W3e; 0.05 kept', 140: 'READ (D12): native business-investment speed 0.052 passes; 0.07 kept',
 108: 'KEPT (D9): 0.0095 = 0.12 on log net worth; 0.0079 read as sensitivity', 270: 'KEPT (D9)', 19: 'KEPT (D10): smoothing 0.92', 203: 'DISCLOSE (D13)', 101: 'DISCLOSE (D14)', 116: 'NO MODEL CHANGE (D16)',
 11: 'RECORD CORRECTED (5.8): disclosure 9', 46: 'RECORD CORRECTED (5.8): disclosure 13', 83: 'RECORD CORRECTED (5.8): disclosure 98', 246: 'RECORD CORRECTED (5.8): disclosure 1',
 54: 'RECORD CORRECTED (5.8): disclosure 33', 264: 'RECORD CORRECTED (5.8): disclosure 60', 296: 'RECORD CORRECTED (5.8): disclosure 60', 184: 'RECORD CORRECTED (5.8): wages.m print', 256: 'RECORD CORRECTED (5.8): financial.m label',
}
FORECAST = {2, 22, 31, 33, 118, 178}            # forecast validation: not taken up (standing priority; TRIAGE.md)
VERIFY_FIRST = {233, 271, 304, 320}              # memo 5.7: unread comments that touch the model
OWED_RUN = {1, 7, 9, 28, 117, 93, 192, 151, 213, 62}   # memo 5.1/5.2: need the phase-close battery or a probe re-run

def bucket(n, c):
    if n in FORECAST: return 'FORECAST'
    if n in BATCH and BATCH[n].startswith(('LANDED RV1', 'LANDED RV2', 'LANDED RV3', 'LANDED RV5', 'LANDED RV15', 'READ, NOT ADOPTED', 'LANDED D20')): return 'MODEL-SYNC'
    if n in BATCH and BATCH[n].startswith('OPEN FOR THE PRINCIPAL'): return 'PRINCIPAL'
    if n in OWED_RUN: return 'OWED-RUN'
    if n in VERIFY_FIRST: return 'VERIFY-FIRST'
    v = c.get('verdict', 'UNREAD')
    return {'PAPER': 'TEXT-FACT', 'RULED': 'DISCLOSE', 'DEFECT': 'DISCLOSE', 'TEST': 'NARROW', 'EMP': 'NARROW', 'MISREAD': 'CLARIFY'}.get(v,
           'TEXT' if c['cat'] == 'Presentation' else 'TEXT-FACT')

UNIT = {'main.tex': 'FRONT', 'S01_intro.tex': 'FRONT', 'S12_conclusion.tex': 'FRONT', 'E_data.tex': 'EG', 'G_oos.tex': 'EG', 'F_solution.tex': 'FH', 'H_record.tex': 'FH',
        'ddB_equations.tex': 'GEN', 'ddD_parameters.tex': 'GEN', 'A_pac.tex': 'A'}
MANUAL = {133: 'EG', 138: 'EG', 207: 'EG', 247: 'EG', 341: 'EG', 251: 'EG', 118: 'EG', 318: 'GEN', 149: 'EG', 298: 'EG'}  # tables the locator could not place
out = []
for k, c in sorted(com.items(), key=lambda x: int(x[0])):
    n = int(k); f = c.get('file') or ''
    base = os.path.basename(f)
    unit = MANUAL.get(n) or UNIT.get(base) or (re.match(r'(S\d\d)_', base).group(1) if re.match(r'S\d\d_', base) else 'EG')
    out.append(dict(n=n, title=c['title'], importance=c['imp'], category=c['cat'], effort=c['eff'], file=f or None, line=c.get('line'),
                    match=c.get('match'), verdict=c.get('verdict', 'UNREAD'), memo_action=c.get('memo_action', ''), batch=BATCH.get(n, ''),
                    bucket=bucket(n, c), unit=unit, quote=c['quote'], feedback=c['feedback']))
json.dump(out, open(os.path.join(H, '..', 'worklist.json'), 'w'), indent=1, ensure_ascii=False)
print(len(out), 'comments'); print('by unit', sorted(C.Counter(x['unit'] for x in out).items()))
print('by bucket', C.Counter(x['bucket'] for x in out).most_common())
