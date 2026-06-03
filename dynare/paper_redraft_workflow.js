// paper_redraft_workflow.js — parallel-agent rewrite of the AUSPAC working paper to match `main`
// (industry split + FR-BDF pricing port). Run via the Workflow tool: Workflow({scriptPath: this file}).
//
// STAGING (pass via args, default runs all phases):
//   args = { stopAfter: 'manifest' }   -> Phase 0 only (cheap; eyeball the manifest first)
//   args = { only: ['4-9-deflators','7-properties'] }  -> derisk on the two highest-value heavy units
//   args = {}                          -> full Phase 0->1->2->3 sweep
//
// EDITORIAL DEFAULTS (see PAPER_REDRAFT_PLAN.md): E1 = consolidate the Round 1-8 / 6.6-6.14 patch log into a
// clean current-state narrative + a "Methodology evolution" appendix; E2 = one redraft (split + pricing); E3 =
// dims pinned by Phase 0. Override E1 with args.keepPatchLog = true.
//
// Section agents WRITE their rewritten markdown to dynare/paper_redraft/<id>.md and return a structured
// summary; Phase 3 stitches those files. The live paper is only touched in Phase 3 assembly.

export const meta = {
  name: 'paper-redraft',
  description: 'Rewrite the AUSPAC working paper to match main (industry split + FR-BDF pricing) via parallel section agents',
  phases: [
    { title: 'Manifest', detail: 'pin authoritative dims/IRFs/estimates + per-section structural delta map' },
    { title: 'Rewrite',  detail: 'one agent per section/appendix -> paper_redraft/<id>.md' },
    { title: 'Verify',   detail: 'numeric, cross-reference, and narrative consistency (adversarial)' },
    { title: 'Assemble', detail: 'stitch sections, renumber, build the PDF' },
  ],
}

const ROOT = '/Users/davidstephan/Documents/AUSPAC'
const PAPER = `${ROOT}/dynare/AUSPAC_WORKING_PAPER.md`
const OUT = `${ROOT}/dynare/paper_redraft`
const MANIFEST = `${ROOT}/dynare/paper_redraft_manifest.md`
const keepPatchLog = !!(args && args.keepPatchLog)

// ---------- schemas ----------
const MANIFEST_SCHEMA = {
  type: 'object', additionalProperties: false,
  properties: {
    file: { type: 'string' },
    dims: { type: 'object', additionalProperties: true, properties: {
      endo: { type: 'number' }, shocks: { type: 'number' }, params: { type: 'number' } } },
    headlineIRFs: { type: 'string', description: 'monetary trough/CPI, permanent-FX pass-through per price, Q200 neutrality — as a compact table' },
    openIssues: { type: 'array', items: { type: 'string' } },
  },
  required: ['file', 'dims', 'headlineIRFs'],
}
const SECTION_SCHEMA = {
  type: 'object', additionalProperties: false,
  properties: {
    id: { type: 'string' },
    file: { type: 'string', description: 'path written, dynare/paper_redraft/<id>.md' },
    numbersUsed: { type: 'array', items: { type: 'string' }, description: 'every dim/IRF/coef cited, with its manifest/source' },
    changeLog: { type: 'array', items: { type: 'string' } },
    openIssues: { type: 'array', items: { type: 'string' } },
  },
  required: ['id', 'file', 'changeLog'],
}
const VERDICT_SCHEMA = {
  type: 'object', additionalProperties: false,
  properties: {
    dimension: { type: 'string' },
    ok: { type: 'boolean' },
    issues: { type: 'array', items: { type: 'object', additionalProperties: true,
      properties: { section: { type: 'string' }, problem: { type: 'string' }, fix: { type: 'string' } } } },
  },
  required: ['dimension', 'ok', 'issues'],
}

// ---------- the unit map (section -> agent) ----------
// reads = the model code / docs that section must reconcile against (beyond the manifest + its own current text).
const SECTIONS = [
  { id: '2-birdseye',     title: '2. Bird’s-Eye View', lines: '105-166', weight: 'med',
    reads: 'au_pac.mod transmission channels; next_session.md §0.FRBDF (FX->price channel)',
    task: 'Update the model-structure overview, transmission-channel tables (ADD the exchange-rate->import->consumer price channel), and expectation regimes for the two-sector + FR-BDF-pricing model.' },
  { id: '3-pac-method',   title: '3. Expectation/PAC/L2 methodology', lines: '167-360', weight: 'light',
    reads: 'dynare/aux/aux_pQ_nm.mod (belief-VAR carries yhat_nm + q_m_gap); next_session.md §0 P3.6',
    task: 'Mostly stable. Update the belief-VAR state description to yhat_nm + q_m_gap; note the FR-BDF pricing port left the PAC belief layer UNTOUCHED (P-F used a backward ECM bypassing piQ_hat).' },
  { id: '4-2-supply',     title: '4.2 Supply (TWO-SECTOR)', lines: '378-464', weight: 'HEAVY',
    reads: 'au_pac.mod supply block (ln_QN_m/nm/nmk/dw, mining capacity ratchet, kappa_qk_m, q_m_gap, CES per sector); INDUSTRY_SPLIT_AUDIT_2026-06-02.md; data/build_market_sector_capital.py, build_io_bridge.py; results_mining_*.txt',
    task: 'REWRITE for the mining/non-mining split: per-sector CES, mining capacity ratchet + utilisation gap, capital-augmenting effminc (kappa_qk_m=0.51), additive narrowing of yhat_nm, I-O VA bridge, GDP-vs-GDI. This is one of the two heaviest, entirely-new sections.' },
  { id: '4-3-vaprice',    title: '4.3 Value-added price', lines: '465-523', weight: 'med',
    reads: 'au_pac.mod pQ_level_nm/piQ_hat/pQ_level composite; P-F theta_rer RER closure; results_va_price_rer_ecm.txt',
    task: 'Update for the pQ_level composite (non-mining + mining) and ADD the P-F VA-price<->real-RER closure (theta_rer=0.0067, backward ECM, no belief regen).' },
  { id: '4-4-labour',     title: '4.4 Wages and employment', lines: '524-613', weight: 'light',
    reads: 'au_pac.mod wage Phillips + employment composite (share_n_m)',
    task: 'Refresh; note the sector employment composite ln_n_level = share_n_nm*ln_n_level_nm + share_n_m*ln_N_m.' },
  { id: '4-5-consumption',title: '4.5 Consumption', lines: '614-681', weight: 'med',
    reads: 'au_pac.mod pac_c + pi_c; P-A ECM activation; results_consumption_deflator_ecm.txt; ToT-income lambda_toti=0',
    task: 'Refresh consumption PAC; note the P-A consumption-deflator ECM (b_ECM_pc=0.089 AU-estimated) and the dead ToT-income channel (lambda_toti=0).' },
  { id: '4-6-businv',     title: '4.6 Business investment', lines: '682-773', weight: 'med',
    reads: 'au_pac.mod mining vs non-mining inv; results_business_inv_nm.txt, results_mining_investment_ecm.txt',
    task: 'Update for the mining/non-mining investment split (ex-mining GFCF series; wp1044 retained for non-mining; mining-inv ECM b0_ibm=0.1408).' },
  { id: '4-7-housing',    title: '4.7 Housing investment', lines: '774-832', weight: 'light',
    reads: 'au_pac.mod pi_ih ECM + p_IH_star_level',
    task: 'Refresh; note pi_ih/pi_ib inherit FX permanently via p_M_level (free, no re-point).' },
  { id: '4-8-trade',      title: '4.8 External trade', lines: '833-907', weight: 'med',
    reads: 'au_pac.mod resource/non-resource export split, mining-capex import nexus (omega_m_imp); results_exports.txt, results_imports.txt',
    task: 'Update for dln_x_res/dln_x_nonres split and the C2 mining-capex import nexus.' },
  { id: '4-9-deflators',  title: '4.9 Deflators (FR-BDF TWO-STEP ECM)', lines: '908-1020', weight: 'HEAVY',
    reads: 'au_pac.mod pi_m_ne/pi_m_e/pi_x/pi_c/pi_ib/pi_ih/pi_g + the FX-bearing levels (pcm_aud_level/e_level/p_oil_aud_level) + ECM targets; next_session.md §0.FRBDF; results_{import,export,va_price_rer,consumption}_*ecm*.txt',
    task: 'FULL REWRITE: replace the old "AU reduced-form simplification" with the FR-BDF two-step ECM deflator SYSTEM: FX-bearing price levels off the gap manifold, import/energy/export/consumption ECMs with permanent + short-run pass-through, mechanical govt deflator, and the permanent-pass-through<->monetary-neutrality reconciliation. The second heaviest, entirely-new section. Use the AU-estimated coefficients (import beta0_pm=0.44/b_sr_pm=0.55/b_ECM=0.026; energy 0.80; export; b_ECM_pc=0.089; theta_rer=0.0067).' },
  { id: '4-10-financial', title: '4.10 Financial', lines: '1021-1083', weight: 'light',
    reads: 'au_pac.mod WACC, NFC accelerator on leverage gap; results_nfc_*.txt',
    task: 'Refresh; NFC accelerator now on the business-credit leverage gap (kappa_lev>0).' },
  { id: '4-11-govt-gdp',  title: '4.11 Govt/GDP + Rounds 4-8', lines: '1084-1191', weight: 'med',
    reads: 'au_pac.mod GDP identity with sector VA (ln_QN_recon), s_gap commodity-currency term (beta_s_tot)',
    task: 'Update the GDP identity for the sector VA reconciliation and the commodity-currency s_gap term (beta_s_tot=0.0624).' },
  { id: '4-12-choices',   title: '4.12-4.13 Choices & FR-BDF deviations', lines: '1192-1283', weight: 'med',
    reads: 'next_session.md §0.FRBDF design lesson; au_pac.mod ln_P_star idiom',
    task: 'ADD the key design adaptations: FX-bearing price LEVELS as backward RW accumulators off the gap manifold (ln_P_star idiom); permanent pass-through <-> Q200 monetary neutrality coexist because the permanent FX channel is orthogonal to eps_i.' },
  { id: '5-crossblock',   title: '5. Cross-block findings', lines: '1284-1363', weight: 'med',
    reads: 'next_session.md §0.FRBDF KEY FINDING + §0.P3.7 commodity diagnosis',
    task: 'ADD the ERPT finding (AU border pass-through fast/near-complete; consumer-level low via the 0.23 import weight) and the commodity-transmission story.' },
  { id: '6-estimation',   title: '6. Estimation', lines: '1364-2067', weight: 'HEAVY',
    reads: 'data/pac_blocks/estimate_{import,export,va_price_rer,consumption}_*ecm*.m + results; the §6.6-6.14 patch subsections',
    task: keepPatchLog
      ? 'Add the 4 new ECM estimations; keep the chronological §6.6-6.14 patch log as-is.'
      : 'Add the 4 new ECM estimations AND consolidate the §6.6-6.14 / Round 1-8 patch log into a clean current-state estimation description; move the audit trail to a new "Methodology evolution" appendix (E1).' },
  { id: '7-properties',   title: '7. Model Properties (IRFs)', lines: '2068-2324', weight: 'HEAVY',
    reads: 'THE MANIFEST IRF numbers (authoritative); paper_irf_peaks.txt; validate_wave1_report.txt; the permanent-FX IRF',
    task: 'REFRESH EVERY IRF NUMBER from the manifest (monetary trough ~-0.115%, CPI ~-0.024%, Q200 neutral); ADD a permanent-FX-shock subsection (import +0.56, energy +0.80, export +0.68, VA +0.025, consumer +0.15 permanent); update the RBA-suite comparison.' },
  { id: '8-conclusion',   title: '8. Conclusion', lines: '2325-2360', weight: 'light',
    reads: 'the rewritten §1 abstract draft + §7 + next_session.md §0.FRBDF',
    task: 'Update the headline story: two-sector + the low-FX-pass-through problem fixed via the FR-BDF deflator port.' },
  { id: '9-au-specific',  title: '9. Australia-Specific Features', lines: '2361-2396', weight: 'light',
    reads: 'next_session.md §0.FRBDF/§0.P3.7',
    task: 'Add the ERPT + commodity-currency features; keep VRM / foreign-bloc / endogenous-policy.' },
  { id: 'appendix-ABE',   title: 'Appendices A,B,E (var/shock/param lists)', lines: '2397-2627', weight: 'med',
    reads: 'the compiled au_pac.mod var/varexo/parameters blocks (authoritative) + the manifest dims',
    task: 'MECHANICALLY regenerate the complete variable list, shock list, and parameter list from the compiled model (add the sector vars, FX-bearing levels, new deflator params/shocks). Group by block.' },
  { id: 'appendix-CDFG',  title: 'Appendices C,D,F,G (proofs/identification/BI)', lines: '2564-2788', weight: 'light',
    reads: 'au_pac.mod neutrality (FX levels revert under eps_i); Appendix G BI rejection (stable)',
    task: 'Update the growth/money-neutrality proofs to include the FX-bearing levels (revert under eps_i => Q200 neutral); light refresh of identification + BI-rejection (mostly stable).' },
]

// ---------- prompts ----------
const rewritePrompt = (s) => `You are rewriting one section of the AUSPAC academic working paper so it matches the CURRENT model on \`main\` (which now has the mining/non-mining INDUSTRY SPLIT and the FR-BDF PRICING PORT — the current paper reflects neither).

SECTION: "${s.title}"  (current text: ${PAPER} lines ${s.lines})

READ FIRST (in order):
1. The authoritative MANIFEST: ${MANIFEST} — it has the pinned dimensions, IRF numbers, and estimation coefficients. CITE ONLY NUMBERS THAT APPEAR IN THE MANIFEST (or that you read directly from a committed results_*.txt / the compiled model). Never carry a number from the stale current paper text.
2. The current section text (${PAPER}, the lines above) — to preserve voice, table style, and what is still correct.
3. Section-specific sources: ${s.reads}.

TASK: ${s.task}

RULES:
- Output GitHub-flavored markdown, SAME heading levels and table formatting as the surrounding paper.
- Academic register, matching the existing paper's voice. Keep equations in the existing LaTeX/$...$ style.
- Every quantitative claim must trace to the manifest or a committed artifact; list them in numbersUsed with their source.
- Do NOT touch other sections. Do NOT invent results that aren't in the model/estimations.

WRITE the rewritten section to ${OUT}/${s.id}.md (create the dir if needed). Then RETURN the structured summary (id, file, numbersUsed, changeLog of what changed vs the old text, openIssues for anything you couldn't reconcile).`

// ---------- run ----------
const only = (args && Array.isArray(args.only)) ? args.only : null
const units = only ? SECTIONS.filter(s => only.includes(s.id)) : SECTIONS

// Phase 0 — Manifest (sequential, load-bearing)
phase('Manifest')
log('Phase 0: pinning authoritative dimensions, IRFs, and estimation coefficients...')
const manifest = await agent(
  `Build the authoritative CHANGE MANIFEST for the AUSPAC working-paper redraft and WRITE it to ${MANIFEST}.
Steps:
1. Compile the model and pin EXACT dimensions: from ${ROOT}/dynare, run \`/Applications/MATLAB_R2026a.app/bin/matlab -batch "cd('${ROOT}/dynare'); run('check_bk.m')"\` and read the model var/varexo/parameters blocks of au_pac.mod for exact endo/shock/param counts.
2. Pin authoritative IRFs: run \`...run('validate_wave1.m')\` (monetary trough + Q200 neutrality) and \`...run('regen_all_artifacts.m')\` (-> paper_irf_peaks.txt for monetary/foreign/commodity/cost-push/govt/term-premium peaks). Also compute the permanent-FX IRF (scale eps_e_perm) for the permanent pass-through to import/energy/export/VA/consumer price levels. Capture the numbers.
3. Harvest ALL committed estimation results: ${ROOT}/data/pac_blocks/results_*.txt (esp. the 4 new ECMs: import, export, va_price_rer, consumption_deflator) into one coefficient table with t-stats and samples.
4. Build a per-section STRUCTURAL DELTA MAP (what changed vs the current paper) from: ${ROOT}/INDUSTRY_SPLIT_AUDIT_2026-06-02.md, ${ROOT}/next_session.md (§0.FRBDF + §0.P3.7 + §0 P3.6), and \`git -C ${ROOT} log --oneline\`.
Write all of this into ${MANIFEST} as a single reference doc. Return {file, dims:{endo,shocks,params}, headlineIRFs (compact table), openIssues}.`,
  { label: 'manifest', phase: 'Manifest', schema: MANIFEST_SCHEMA })

log(`Manifest: ${manifest && manifest.dims ? `${manifest.dims.endo} endo / ${manifest.dims.shocks} shocks / ${manifest.dims.params} params` : 'built'}`)
if (args && args.stopAfter === 'manifest') {
  return { stoppedAfter: 'manifest', manifest }
}

// Phase 1 — Rewrite (parallel fan-out) + Phase 2 self-verify, pipelined per unit
const results = await pipeline(
  units,
  (s) => agent(rewritePrompt(s), { label: `rewrite:${s.id}`, phase: 'Rewrite', schema: SECTION_SCHEMA }),
  (r, s) => r ? agent(
    `Self-check the rewritten section ${s.id} you/your colleague produced at ${r.file}. Read it + the manifest ${MANIFEST}. Confirm: (a) every number traces to the manifest/a committed artifact; (b) it covers the required task "${s.task}"; (c) markdown/heading/table style matches the paper. If you find a defect, FIX the file in place. Return a verdict (dimension="selfcheck:${s.id}", ok, issues).`,
    { label: `selfcheck:${s.id}`, phase: 'Rewrite', schema: VERDICT_SCHEMA }) : null,
)
const ok = results.filter(Boolean)   // each unit's final-stage self-check verdict (section .md already on disk)
log(`Rewrote ${ok.length}/${units.length} sections to ${OUT}/`)

if (only) {
  return { mode: 'derisk', sections: units.map(u => u.id), wrote: ok.length, manifest: manifest && manifest.file }
}

// Phase 2 — cross-cutting adversarial verification (needs ALL sections together)
phase('Verify')
const DIMENSIONS = [
  { key: 'numeric',   prompt: `Read the manifest ${MANIFEST} and EVERY file in ${OUT}/. Find any dimension/IRF/coefficient cited in a section that does NOT match the manifest or a committed results_*.txt. Report each as an issue {section, problem, fix}.` },
  { key: 'crossref',  prompt: `Read every file in ${OUT}/. Check that section/table/equation numbers, internal §/Table references, and notation are mutually consistent across sections. Report mismatches.` },
  { key: 'narrative', prompt: `Read ${OUT}/4-9-deflators.md, 5-crossblock.md, 7-properties.md, 8-conclusion.md (and the manifest). Check the abstract/intro headline story (two-sector + FX-pass-through-fixed) is told consistently with the same headline numbers across body and conclusion. Report inconsistencies.` },
]
const verdicts = await parallel(DIMENSIONS.map(d => () =>
  agent(`Adversarial consistency check (${d.key}) for the redrafted paper sections in ${OUT}/. ${d.prompt} Default to flagging anything not traceable.`,
    { label: `verify:${d.key}`, phase: 'Verify', schema: VERDICT_SCHEMA })))
const allIssues = verdicts.filter(Boolean).flatMap(v => v.issues || [])
log(`Verification: ${allIssues.length} cross-cutting issue(s) found`)

// Phase 3 — Assemble + abstract/intro + build (sequential)
phase('Assemble')
const assembly = await agent(
  `Assemble the redrafted AUSPAC working paper.
1. Read the manifest ${MANIFEST} and all section files in ${OUT}/ (ids: ${units.map(u=>u.id).join(', ')}).
2. Apply these cross-cutting fixes first: ${JSON.stringify(allIssues).slice(0, 4000)}.
3. Write Section 1 (Abstract + Introduction + outline) LAST, now that all numbers are fixed: headline = two-sector industry-split model + the FR-BDF pricing port that fixed the ~0 FX->CPI pass-through; use the manifest dims and IRF numbers.
4. Stitch all sections in paper order into a single rebuilt ${PAPER} (preserve the title block; renumber tables/sections consistently). Keep a backup of the old paper at ${PAPER}.pre-redraft.bak.
5. Build the PDF: from ${ROOT}/dynare run \`pandoc AUSPAC_WORKING_PAPER.md -o AUSPAC_WORKING_PAPER.tex --standalone --mathjax --include-in-header=paper_header.tex\` then \`tectonic AUSPAC_WORKING_PAPER.tex\`. If the build errors on new math, fix the offending markdown and retry once.
Return a verdict (dimension="assembly", ok, issues) noting build success and any unresolved openIssues.`,
  { label: 'assemble', phase: 'Assemble', schema: VERDICT_SCHEMA })

return {
  manifest: manifest && manifest.file,
  sectionsWritten: ok.length,
  crossCuttingIssues: allIssues.length,
  assembly,
  note: 'Old paper backed up at AUSPAC_WORKING_PAPER.md.pre-redraft.bak; review the diff before committing.',
}
