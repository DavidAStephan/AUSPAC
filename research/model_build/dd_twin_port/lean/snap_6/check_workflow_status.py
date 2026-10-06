#!/usr/bin/env python3
"""check_workflow_status.py -- CHECK O: the dd-twin ECB-audit workflow ledger is consistent with
the plan it tracks, with the batteries it cites, and with the register.

WHY THIS EXISTS (2026-09-02). research/model_build/dd_twin_port/dd_twin_ecb_audit_2026-09-02/SYNTHESIS_AND_WORKFLOW.md §7
is a seven-phase plan. A plan in prose has no status, so a session cannot tell what is done, and a
"done" written in prose decays exactly like every other claim in this repo (§1.-166, §1.-245). The
ledger WORKFLOW_STATUS.md is the checklist; this guard makes a ledger row that claims LANDED /
REVERTED / RULED without its evidence a FAILURE rather than a sentence.

CHECKS
  S1  every ledger row has a valid status and its id is mentioned in the SYNTHESIS §7 (a row for a
      stage the plan does not contain is a silent plan change -- supersede in the plan first)
  S2  a LANDED or REVERTED row cites a battery tag whose dd_twin/<TAG>.done exists, and a register
      entry `§1.-N` that exists in research/open project issues.md
  S3  a RULED row cites a register entry that exists
  S4  a BLOCKED row names the row it waits on, and that row is not LANDED (else the block is stale)
  S5  no id appears twice

Prints one CHECK line; exit 1 on any finding. Judge by the printed line (§1.-66).
"""
import re, sys, pathlib
ROOT = pathlib.Path(__file__).resolve().parents[2]
AUD  = ROOT / 'research' / 'model_build' / 'dd_twin_port' / 'dd_twin_ecb_audit_2026-09-02'
LED  = AUD / 'WORKFLOW_STATUS.md'
SYN  = AUD / 'SYNTHESIS_AND_WORKFLOW.md'
REG  = ROOT / 'research' / 'open project issues.md'
OK   = {'OPEN','IN-PROGRESS','LANDED','REVERTED','RULED','BLOCKED'}

def rows():
    for ln in LED.read_text().splitlines():
        if not ln.startswith('|'): continue
        c = [x.strip() for x in ln.strip().strip('|').split('|')]
        if len(c) < 7 or c[0] in ('id','---') or set(c[0]) <= set('-'): continue
        yield dict(id=c[0], stage=c[1], status=c[2], battery=c[3], register=c[4], date=c[5], note=c[6])

def main():
    f = []
    syn = SYN.read_text(); reg = REG.read_text()
    sec7 = syn[syn.find('## §7'):] if '## §7' in syn else syn
    seen = {}
    R = list(rows())
    for r in R:
        i = r['id']
        if i in seen: f.append(f"S5 duplicate id {i}")
        seen[i] = r
        if r['status'] not in OK: f.append(f"S1 {i}: status '{r['status']}' not in {sorted(OK)}")
        # Phase-5 rows are the numbered items under §7.6 and row 6 is §7.7; the plan does not
        # number them '5.k', so their presence test is the SECTION's, stated here rather than
        # relaxed silently. 4x-rows are keyed on their B/M/H id; R-rows on §8.
        if re.fullmatch(r'5\.\d', i):        key = '### 7.6'
        elif i == '6':                        key = '### 7.7'
        elif i.startswith('4'):               key = i.split('-')[-1]
        else:                                 key = i
        if not re.search(r'(?<![\w.])' + re.escape(key) + r'(?![\w])', sec7) and not i.startswith('R'):
            f.append(f"S1 {i}: not mentioned in SYNTHESIS §7 -- supersede the plan before adding a row")
        if r['status'] in ('LANDED','REVERTED'):
            tag = r['battery']
            if not tag or not (ROOT/'dd_twin'/f'{tag}.done').exists():
                f.append(f"S2 {i}: {r['status']} cites battery '{tag}' but dd_twin/{tag}.done does not exist")
        if r['status'] in ('LANDED','REVERTED','RULED'):
            m = re.search(r'§1\.-(\d+)', r['register'])
            if not m or not re.search(r'^### 1\.-' + m.group(1) + r'\b', reg, re.M):
                f.append(f"S{2 if r['status']!='RULED' else 3} {i}: {r['status']} cites register '{r['register']}' which does not exist")
            if not re.fullmatch(r'\d{4}-\d{2}-\d{2}', r['date']): f.append(f"S2 {i}: {r['status']} row has no ISO date")
    for r in R:
        if r['status'] == 'BLOCKED':
            deps = re.findall(r'\b(\d\.\d|R\d|[0-9][a-d]-[A-Z]\d|Phase \d|[MHB]\d)\b', r['note'])
            if not deps: f.append(f"S4 {r['id']}: BLOCKED but names no row in note")
            for d in deps:
                dd = d if d in seen else next((k for k in seen if k.endswith('-'+d)), None)
                if dd and seen[dd]['status'] == 'LANDED':
                    f.append(f"S4 {r['id']}: BLOCKED on {dd}, which is LANDED -- stale block")
    n = len(R); done = sum(r['status'] in ('LANDED','RULED') for r in R)
    if f:
        for x in f: print('  ' + x)
        print(f"CHECK O (workflow ledger): FAIL ({len(f)} finding(s)) -- {done}/{n} rows LANDED/RULED"); sys.exit(1)
    print(f"CHECK O (workflow ledger): PASS -- {done}/{n} rows LANDED/RULED, "
          f"{sum(r['status']=='OPEN' for r in R)} OPEN, {sum(r['status']=='BLOCKED' for r in R)} BLOCKED")

if __name__ == '__main__': main()
