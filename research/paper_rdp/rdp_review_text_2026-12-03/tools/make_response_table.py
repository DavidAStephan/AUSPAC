#!/usr/bin/env python3
"""make_response_table.py -- RESPONSE_TO_REVIEW.md: every comment of the 2026-12-02 review with what was done about it, from the model batch
(947d9170b, worklist.json 'batch') and the text pass (evidence/workflow_result.json). Run from the repo root."""
import json, os, re, collections as C
H = os.path.dirname(os.path.abspath(__file__)); D = os.path.dirname(H)
w = {x['n']: x for x in json.load(open(os.path.join(D, 'worklist.json')))}
r = json.load(open(os.path.join(D, 'evidence', 'workflow_result.json')))
disp = {d['n']: d for d in r['dispositions'] if d['n'] > 0}
cell = lambda s: (s or '').replace('|', '\\|').replace('\n', ' ').strip()
cnt = C.Counter(d['disposition'] for d in disp.values())
out = ['# Response to the review of 2026-12-02', '',
       'Every comment of `documentation/rdp/feedback-auspac-*.md` (358), with what was done. "Model" is what the model batch committed as 947d9170b',
       '(register §1.-1236) did; "Text" is the text pass of 2026-12-03 (register §1.-1237; `DESIGN.md`). Dispositions: ' +
       ', '.join(f'{k} {v}' for k, v in cnt.most_common()) + '. "Owed" is what still waits on a run, the phase close or the principal.', '',
       '| n | importance | title | model | text | response | owed |', '|---|---|---|---|---|---|---|']
# applied after the run (2026-12-03, principal: "apply the 10 synopsis corrections too"): MODEL_DESCRIPTION_body.md, make_dd_appendices.py,
# and the routed main-text sentences for 51 (F_solution), 82 (S02 dimensions table) and 194 (S03); regenerated, Checks DD-DESC and DD-APP PASS
GEN_APPLIED = {g['n'] for g in (r.get('generator_changes') or [])}
for n in GEN_APPLIED:
    d0 = disp.get(n, {'n': n}); disp[n] = dict(d0, disposition='EDITED', owed='',
        response=(d0.get('response', '').split(' Replace')[0].split(' Generator:')[0].split(' replace')[0].split(' At make_dd')[0].split(' Append to')[0] +
                  ' Applied: the generated appendix synopsis (and, where routed, the main-text sentence) corrected and regenerated.').strip())
cnt = C.Counter(d['disposition'] for d in disp.values())
for n in sorted(w):
    x = w[n]; d = disp.get(n, {})
    owed = cell(d.get('owed'))
    if re.search(r'\bau_\w+\s*=\s*-?[\d.]', owed): owed += ' (trial settings) [superseded]'   # proposed test values, not model state (Check G)
    out.append(f"| {n} | {x['importance']} | {cell(x['title'])} | {cell(x['batch'])} | {d.get('disposition', 'NONE')} | {cell(d.get('response'))} | {owed} |")
gc = r.get('generator_changes') or []
if gc:
    out += ['', '## Changes to the generated appendices (MODEL_DESCRIPTION_body.md, make_dd_appendices.py), applied 2026-12-03', '']
    out += [f"- {g['n']}: {cell(g.get('target'))}: {cell(g.get('request'))}" for g in gc]
out[3] = out[3].split('Dispositions: ')[0] + 'Dispositions: ' + ', '.join(f'{k} {v}' for k, v in cnt.most_common()) + '. "Owed" is what still waits on a run, the phase close or the principal.'
open(os.path.join(D, 'RESPONSE_TO_REVIEW.md'), 'w').write('\n'.join(out) + '\n')
print('rows', len(w), 'with disposition', sum(1 for n in w if n in disp), dict(cnt))
