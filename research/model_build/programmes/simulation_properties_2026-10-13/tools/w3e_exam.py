#!/usr/bin/env python3
"""w3e_exam.py -- R283 (examine the W3e witness): from the per-host witness prints of every run (evidence/sp_h2/w3e_exam/witness_prints.txt) compute, per host and
horizon (T* 320, T*+60 380), the decay roots rho1 = (E(L1)/E(M))^(1/50), rho2 = (E(L2)/E(L1))^(1/50) (windows M Q96-105, L1 Q146-155, L2 Q196-205), the W3e
verdict max(rho1, rho2) <= 0.99288 at each horizon, the root's horizon move, today's witness (max over windows |dE|/E(T*+60), bar 1e-2) and two candidates:
(i) VERDICT INVARIANCE + the root move against the host's own margin (|d rho| <= margin/2); (ii) the move normalised by the PEAK window E(M). REPORTS only."""
import re, pathlib
E = pathlib.Path(__file__).resolve().parents[1] / 'evidence' / 'sp_h2' / 'w3e_exam'
RB = 0.99288; DW = 50
runs, cur = {}, None
for l in open(E / 'witness_prints.txt'):
    if l.startswith('##'): cur = l[2:].strip().split(' ')[0]; runs[cur] = {}; continue
    m = re.search(r'witness (\S+)\s+dust (\d)/(\d)\s+E\(T\*\) (\S+) (\S+) (\S+)\s+E\(T\*\+60\) (\S+) (\S+) (\S+)\s+rel move (\S+)', l)
    if m and cur: runs[cur][m.group(1)] = (int(m.group(2)), [float(x) for x in m.group(4, 5, 6)], [float(x) for x in m.group(7, 8, 9)], float(m.group(10)))
out = []; p = out.append
p('R283 W3e examination | rho-bar 0.99288 | per run: host  rho(T*)  rho(T*+60)  margin(T*)  |d rho|  verdict T*/T*+60  witness-now  move/E(M)')
for run, H in runs.items():
    p(f'\n=== {run}')
    wnow = 0; wpk = 0; inv = True; rmove = 0; cand = True
    for h, (dust, a, b, w) in H.items():
        if dust: p(f'  {h:10s} DUST'); continue
        ra = max((a[1]/a[0])**(1/DW), (a[2]/a[1])**(1/DW)); rb = max((b[1]/b[0])**(1/DW), (b[2]/b[1])**(1/DW))
        va, vb = ra <= RB, rb <= RB; inv &= (va == vb); pk = max(abs(b[i] - a[i]) for i in range(3)) / b[0]
        wnow = max(wnow, w); wpk = max(wpk, pk); rmove = max(rmove, abs(rb - ra)); cand &= (va == vb) and (abs(rb - ra) <= max(RB - ra, 0) / 2 or not va)
        p(f'  {h:10s} {ra:.5f}  {rb:.5f}  {RB - ra:+.5f}  {abs(rb - ra):.2e}  {"PASS" if va else "FAIL"}/{"PASS" if vb else "FAIL"}  {w:.2e}  {pk:.2e}')
    v2 = max((max(abs(b[i] - a[i]) for i in range(3)) / a[0]) for (dust, a, b, w) in H.values() if not dust) if any(not v[0] for v in H.values()) else 0.0
    p(f'  -> v2 (peak-normalised, PREREG_W3E_V2) {v2:.3e} ({"FIRES" if v2 >= 1e-2 else "pass"})')
    p(f'  -> witness now {wnow:.2e} ({"FAIL" if wnow >= 1e-2 else "pass"}) | verdict invariant {inv} | max |d rho| {rmove:.2e} | max move/E(M) {wpk:.2e} | CANDIDATE (invariant verdict, |d rho| <= margin/2): {"pass" if cand else "FIRES"}')
p('\nW3E EXAM: DONE'); (E / 'w3e_exam.txt').write_text('\n'.join(out) + '\n'); print('\n'.join(out))
