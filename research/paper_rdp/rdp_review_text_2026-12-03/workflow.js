export const meta = {
  name: 'rdp-review-text-pass',
  description: 'Answer the text side of the 2026-12-02 RDP review (358 comments): per paper unit edit -> independent verify -> fix, then cross-file consistency',
  whenToUse: 'After a model batch has landed and the principal wants the paper-side review comments (wording, notation, facts, disclosure, style) handled',
  phases: [
    { title: 'Units', detail: 'one pipeline per file group: edit + copy-edit, adversarial verify, fix' },
    { title: 'Generated', detail: 'comments on the generated appendices: route or propose generator changes (no edits)' },
    { title: 'Consistency', detail: 'cross-file requests and terminology applied serially, then verified' },
  ],
}

// args: { model_sync: bool (default false), copyedit: bool (default true), units: [keys] (optional subset) }
const A = args || {}
const MODEL_SYNC = A.model_sync === true
const COPYEDIT = A.copyedit !== false
const P = 'research/paper_rdp/rdp_review_text_2026-12-03'

const BRIEF = `
You are answering an external referee's review of AUSPAC's Research Discussion Paper (documentation/rdp/, native LaTeX; the abridged
version main_slim.tex uses the same section files). Repo root /Users/davidstephan/Documents/AUSPAC; run every command from there.

THE REVIEW: documentation/rdp/feedback-auspac-*.md, 358 numbered comments (quote + feedback). The model-side comments were handled by the
batch committed as 947d9170b (register 1.-1236; research/model_build/programmes/rdp_review_rows_2026-12-02/PLAN.md). The verdicts of that
workflow, with a one-line "fact for the paper" per comment, are in research/audits_reviews/rdp_feedback_2026-12-02/RULINGS_MEMO.md
section 6 (decisions D1-D22 in section 2). YOUR WORK LIST is ${P}/worklist.json: one object per comment with its location (file, line),
verdict, memo_action (the fact the model workflow established), batch (what the model batch did), and bucket (what you may do, below).
Extract yours with: python3 -c "import json;[print(json.dumps(x,ensure_ascii=False)) for x in json.load(open('${P}/worklist.json')) if x['unit']=='<UNIT>']"
Read every one of your comments' quote and feedback in full. A quote may have moved since the review; find it with grep. A comment is a
pointer, not a finding: check it against the source before you change the text, and decline it (with the reason) if the source shows
the text is right.

WHICH RECORD THE PAPER DESCRIBES. The main text was written on compiled model 547db798bba7 (commit bf1ff926c). The model of record is now
b7e77fdc54fb (light battery RDRL1); the generated tables and appendices are already on it. The principal's standing rule: paper prose
waits for a settled model, so this pass DOES NOT REFRESH NUMBERS. A number may change only (i) to correct one that is wrong on the record
the sentence cites, with the source in your return, or (ii) under MODEL-SYNC when enabled (below). Never mix records inside one sentence.

SOURCES (values from the compiled model, never from prose or memory): documentation/AUSPAC_MODEL_DESCRIPTION.md (generated on
b7e77fdc54fb: equations by block, variables, parameters); python3 auspac/aux/model_facts.py <name>; auspac/blocks/*_block_report.txt;
auspac/scenario/DISCLOSURES.txt (108 numbered lines: check line N before citing "disclosure N"); research/RULINGS_INDEX.tsv and
"research/open project issues.md" (quote the path) for WHY, never for values; documentation/rdp/_design/DESIGN.md sections 1, 7, 8 (voice,
LaTeX conventions, fact discipline).

BUCKETS (what you may do for a comment):
- TEXT: presentation: clarity, notation, definitions, cross-references, labels, table and figure captions, ordering, grammar.
- TEXT-FACT: the description is wrong or loose; memo_action states the fact. Check it against the source, then correct the text.
- DISCLOSE: a design choice with a ruling, or a known defect: state the choice, its reason and its consequence plainly where the comment
  points; no ruling numbers, row names or dates in the text.
- NARROW: the claim lacks a test on this build. Narrow the claim to what is shown, or say what it rests on; add no number; name the owed
  test in your return.
- OWED-RUN: needs the phase-close battery or a probe re-run. At most say which record a figure comes from, if the text does not; no number.
- MODEL-SYNC: the model batch changed what the sentence describes (batch field). ${MODEL_SYNC
  ? 'ENABLED: rewrite the equation or description to the landed form from the model description and model_facts; do not refresh any response number (those wait for the phase close); say in a LaTeX %% comment that the response numbers nearby are on 547db798bba7.'
  : 'DISABLED in this run: do not edit; disposition DEFERRED, owed "model-sync at the phase close".'}
- PRINCIPAL: an open design question (D7, D8, D11): disclose that the choice is open and what it moves, neutrally; choose nothing.
- FORECAST: forecast validation, not taken up: wording only, no new validation claim.
- VERIFY-FIRST: check the claim against the compiled model first; then treat it as TEXT-FACT, or report a possible model defect (no model edit).
- CLARIFY: the referee misread; change the text so it cannot be misread.
${COPYEDIT ? `
COPY-EDIT (after the comments): one pass over your whole file(s) for grammar, spelling (Australian: per cent, -ise), the RBA voice of
DESIGN.md section 1 (academic third person, no bullet lists in main text, integers one to nine in words), no audit-trail voice (row names,
register numbers, battery tags, "previously", "now", "landed", "provisional"), and consistent terms and symbols with the notation table in
S02. Copy-edits must not change a number, an equation, a \\label, a citation key, a table cell or the meaning of a sentence. Keep the diff
small: never re-wrap or re-flow lines you do not change, so a reader can see every edit in git diff.` : ''}

HARD LIMITS: edit ONLY your unit's files. Never edit documentation/rdp/tables/*, documentation/rdp/appendix/gen/*,
documentation/rdp/appendix/reference/* (frozen), anything under auspac/, archive/, research/ or data/. Inside sections, generated
tables are not hand-edited (S10 tab:dd_fiscal_monetary_responses; S11 tab:properties_dd_monetary and tab:properties_dd_scoreboard; any
\\input{tables/...}); rewrite prose around them. Keep every \\label; if a fix needs another file (the notation table, a definition in
another section), do not edit it: return a cross_file request. No MATLAB, no Dynare, no tectonic, no git command that changes anything
(git diff/log/show are fine). Read-only Python tools are fine: model_facts.py, python3 auspac/aux/check_prose_staleness.py --files <f>,
python3 auspac/aux/check_paper_dims.py. Run check_prose_staleness on each of your files before returning and fix findings on lines you wrote.
`

const UNITS = [
  { key: 'FRONT', files: ['documentation/rdp/main.tex (abstract only)', 'documentation/rdp/main_slim.tex (abstract only, keep it identical to main.tex)', 'documentation/rdp/sections/S01_intro.tex', 'documentation/rdp/sections/S12_conclusion.tex'] },
  { key: 'S02', files: ['documentation/rdp/sections/S02_overview.tex'] },
  { key: 'S03', files: ['documentation/rdp/sections/S03_expectations.tex'] },
  { key: 'S04', files: ['documentation/rdp/sections/S04_supply.tex'] },
  { key: 'S05', files: ['documentation/rdp/sections/S05_households.tex'] },
  { key: 'S06', files: ['documentation/rdp/sections/S06_investment.tex'] },
  { key: 'S07', files: ['documentation/rdp/sections/S07_labour.tex'] },
  { key: 'S08', files: ['documentation/rdp/sections/S08_prices.tex'] },
  { key: 'S09', files: ['documentation/rdp/sections/S09_trade.tex'] },
  { key: 'S10', files: ['documentation/rdp/sections/S10_fiscal_monetary.tex'] },
  { key: 'S11', files: ['documentation/rdp/sections/S11_properties.tex'] },
  { key: 'A', files: ['documentation/rdp/appendix/A_pac.tex'] },
  { key: 'EG', files: ['documentation/rdp/appendix/E_data.tex', 'documentation/rdp/appendix/G_oos.tex'] },
  { key: 'FH', files: ['documentation/rdp/appendix/F_solution.tex', 'documentation/rdp/appendix/H_record.tex'] },
].filter(u => !A.units || A.units.includes(u.key))

const DISP = { type: 'object', properties: {
  n: { type: 'integer' },
  disposition: { type: 'string', enum: ['EDITED', 'DISCLOSED', 'NARROWED', 'DEFERRED', 'DECLINED', 'ROUTED'] },
  where: { type: 'string', description: 'file:line of the edit, or empty' },
  response: { type: 'string', description: 'one or two plain sentences to the referee: what was done, or why not' },
  owed: { type: 'string', description: 'the run, decision or other-file change still owed, or empty' },
  source: { type: 'string', description: 'for any fact or number written: the source (file:line or command)' },
}, required: ['n', 'disposition', 'response'] }

const XFILE = { type: 'object', properties: {
  n: { type: 'integer' }, file: { type: 'string' }, request: { type: 'string', description: 'the exact change wanted in that file, with its source' },
}, required: ['file', 'request'] }

const EDIT_SCHEMA = { type: 'object', properties: {
  dispositions: { type: 'array', items: DISP },
  cross_file: { type: 'array', items: XFILE },
  terms: { type: 'array', items: { type: 'string' }, description: 'terms or symbols you standardised, "old -> new", for the cross-file pass' },
  copyedit_summary: { type: 'string' },
}, required: ['dispositions', 'cross_file', 'terms', 'copyedit_summary'] }

const VERIFY_SCHEMA = { type: 'object', properties: {
  verdict: { type: 'string', enum: ['PASS', 'FIX'] },
  findings: { type: 'array', items: { type: 'object', properties: {
    n: { type: 'integer', description: 'the comment, or 0 for a copy-edit or other defect' },
    file: { type: 'string' }, line: { type: 'integer' }, quote: { type: 'string' },
    problem: { type: 'string' }, evidence: { type: 'string' }, fix: { type: 'string' } }, required: ['file', 'problem', 'evidence', 'fix'] } },
}, required: ['verdict', 'findings'] }

const FIX_SCHEMA = { type: 'object', properties: {
  applied: { type: 'integer' }, rejected: { type: 'array', items: { type: 'string' } },
  revised: { type: 'array', items: DISP, description: 'dispositions that changed because of a fix' },
}, required: ['applied', 'rejected', 'revised'] }

const files = u => u.files.join(', ')
const editPrompt = u => BRIEF + `
YOUR UNIT: ${u.key}. YOUR FILES: ${files(u)}.
Steps: (1) extract your comments from the work list (unit '${u.key}') and read each in full; (2) read your file(s) in full; (3) for each
comment, check it against the source and act within its bucket; (4) ${COPYEDIT ? 'the copy-edit pass' : 'no copy-edit in this run'};
(5) check_prose_staleness on each file; (6) return one disposition for EVERY comment of your unit (none skipped), the cross-file requests
and the terms you standardised.`

const verifyPrompt = (u, e) => BRIEF + `
YOU ARE THE INDEPENDENT VERIFIER for unit ${u.key} (${files(u)}). Another agent has just edited these files for the comments of unit
'${u.key}' in the work list. Its dispositions: ${JSON.stringify(e ? e.dispositions : [], null, 0)}
Do NOT edit anything. Read git diff 947d9170b -- <each file> and the comments, and try to REFUTE the edit: a disposition the diff does not
bear out; a comment answered in words but not in substance; a fact or number written without a source that shows it (check model_facts,
the model description, block reports, DISCLOSURES lines); any number changed outside the two allowed cases; an equation changed; a
\\label, \\ref, citation or generated table touched; a copy-edit that changes meaning or re-flows untouched lines; audit-trail voice; a
DECLINED or DEFERRED that a text change within the bucket would have answered; broken LaTeX (unbalanced braces, environments). Run
check_prose_staleness --files on each file. Report only defects you can show, each with its evidence. verdict PASS if none.`

const fixPrompt = (u, v) => BRIEF + `
YOU ARE THE FIXER for unit ${u.key} (${files(u)}). An independent verifier reported: ${JSON.stringify(v.findings, null, 0)}
For each finding check the evidence yourself; apply the fix if the source confirms it, reject it with a reason if not. Edit only these
files. Return every disposition whose outcome changed. Run check_prose_staleness --files on each file.`

phase('Units')
const unitsP = pipeline(UNITS,
  u => agent(editPrompt(u), { label: `edit:${u.key}`, phase: 'Units', schema: EDIT_SCHEMA }),
  (e, u) => agent(verifyPrompt(u, e), { label: `verify:${u.key}`, phase: 'Units', schema: VERIFY_SCHEMA }).then(v => ({ e, v })),
  async (ev, u) => {
    if (!ev || !ev.v || ev.v.verdict === 'PASS' || !ev.v.findings.length) return { key: u.key, ...ev, f: null }
    const f = await agent(fixPrompt(u, ev.v), { label: `fix:${u.key}`, phase: 'Units', schema: FIX_SCHEMA })
    return { key: u.key, ...ev, f }
  })

const GEN_SCHEMA = { type: 'object', properties: {
  items: { type: 'array', items: { type: 'object', properties: {
    n: { type: 'integer' }, action: { type: 'string', enum: ['ROUTE-TO-TEXT', 'GENERATOR-CHANGE', 'DECLINE', 'DEFER'] },
    target: { type: 'string', description: 'the main-text file to change, or the generator file:line' },
    request: { type: 'string', description: 'the exact change, with its source' }, response: { type: 'string' } },
    required: ['n', 'action', 'response'] } },
}, required: ['items'] }
const genP = A.units && !A.units.includes('GEN') ? Promise.resolve(null) : agent(BRIEF + `
YOUR UNIT: GEN, the comments on the GENERATED appendices (appendix/gen/ddB_equations.tex, ddD_parameters.tex; made by
research/model_build/programmes/deployment_blockers_workflow_2026-10-07/tools/make_dd_appendices.py from the model description). You EDIT
NOTHING. For each comment of unit 'GEN': ROUTE-TO-TEXT (the answer belongs in a main-text sentence: name the file and the exact change),
GENERATOR-CHANGE (a gloss, label or layout change in the generator: give file:line and the change; the equations themselves are the
compiled model's and are never edited), DECLINE (the generated text is right: say why) or DEFER (it waits for a model change or run).`,
  { label: 'route:GEN', phase: 'Generated', schema: GEN_SCHEMA })

const [units, gen] = await Promise.all([unitsP, genP])
const done = units.filter(Boolean)
log(`units: ${done.length} of ${UNITS.length} returned; generated-appendix items: ${gen ? gen.items.length : 0}`)

// Consistency: needs every unit's cross-file requests and terms together (a genuine barrier)
const xreq = done.flatMap(r => (r.e && r.e.cross_file || []).map(x => ({ from: r.key, ...x })))
  .concat((gen && gen.items || []).filter(i => i.action === 'ROUTE-TO-TEXT').map(i => ({ from: 'GEN', n: i.n, file: i.target, request: i.request })))
const terms = done.flatMap(r => (r.e && r.e.terms || []).map(t => `${r.key}: ${t}`))
phase('Consistency')
let cons = null, consV = null, consF = null
if (xreq.length || terms.length) {
  const C_SCHEMA = { type: 'object', properties: { applied: { type: 'array', items: DISP }, rejected: { type: 'array', items: { type: 'string' } }, files_changed: { type: 'array', items: { type: 'string' } } }, required: ['applied', 'rejected', 'files_changed'] }
  cons = await agent(BRIEF + `
YOU ARE THE CONSISTENCY EDITOR. Every unit has finished. You may edit any documentation/rdp/sections/*.tex, appendix/{A_pac,E_data,F_solution,G_oos,H_record}.tex
and the abstracts of main.tex / main_slim.tex (identical), within the same hard limits.
(1) Apply each cross-file request below if its source confirms it (reject with a reason if not):
${JSON.stringify(xreq, null, 0)}
(2) Make terms and symbols consistent across the paper using the standardisations the units reported (the notation table in S02 is the
reference; where two units chose differently, pick one and apply it everywhere, with minimal diffs):
${JSON.stringify(terms, null, 0)}
Return one disposition per applied request (n = the comment number) and the files you changed.`, { label: 'consistency', phase: 'Consistency', schema: C_SCHEMA })
  if (cons && cons.files_changed.length) {
    consV = await agent(BRIEF + `
YOU ARE THE INDEPENDENT VERIFIER of the consistency pass. It applied: ${JSON.stringify(cons.applied, null, 0)} in ${cons.files_changed.join(', ')}.
Edit nothing. Read git diff 947d9170b on those files, focusing on the hunks this pass explains, and try to refute: a term changed in one place
and not another, a change of meaning, a number or equation touched, a broken \\ref or \\label, a request applied without its source. Report
only defects you can show.`, { label: 'verify:consistency', phase: 'Consistency', schema: VERIFY_SCHEMA })
    if (consV && consV.verdict === 'FIX' && consV.findings.length)
      consF = await agent(BRIEF + `YOU ARE THE FIXER of the consistency pass. Findings: ${JSON.stringify(consV.findings, null, 0)}
Check each, apply if confirmed, reject with a reason if not. You may edit the files the consistency pass changed.`, { label: 'fix:consistency', phase: 'Consistency', schema: FIX_SCHEMA })
  }
}

// one disposition per comment: the unit's, overridden by its fixer's revisions, then by the consistency pass
const disp = {}
for (const r of done) {
  for (const d of (r.e && r.e.dispositions) || []) disp[d.n] = { unit: r.key, ...d }
  for (const d of (r.f && r.f.revised) || []) disp[d.n] = { unit: r.key, ...d }
}
for (const i of (gen && gen.items) || []) if (!disp[i.n]) disp[i.n] = { unit: 'GEN', n: i.n, disposition: i.action === 'DECLINE' ? 'DECLINED' : i.action === 'DEFER' ? 'DEFERRED' : 'ROUTED', response: i.response, owed: i.action === 'GENERATOR-CHANGE' ? `generator: ${i.target}: ${i.request}` : '' }
for (const d of (cons && cons.applied) || []) if (d.n) disp[d.n] = { ...(disp[d.n] || {}), ...d, unit: (disp[d.n] && disp[d.n].unit) || 'CONSISTENCY' }

return {
  dispositions: Object.values(disp).sort((a, b) => a.n - b.n),
  units: done.map(r => ({ key: r.key, n_disp: r.e ? r.e.dispositions.length : 0, copyedit: r.e && r.e.copyedit_summary,
    verdict: r.v && r.v.verdict, n_findings: r.v ? r.v.findings.length : null, applied: r.f && r.f.applied, rejected: r.f && r.f.rejected })),
  generator_changes: ((gen && gen.items) || []).filter(i => i.action === 'GENERATOR-CHANGE'),
  consistency: cons && { applied: cons.applied.length, rejected: cons.rejected, files: cons.files_changed, verdict: consV && consV.verdict, fixed: consF && consF.applied },
}
