export const meta = {
  name: 'port-estimation-to-matlab-plan',
  description: 'Deep-recon all 16 Python estimators + the shared data-I/O and MATLAB conventions, then synthesize a sequenced plan to port the whole estimation layer into MATLAB (so estimation + Dynare solve are one toolchain), validated against the committed results_*.txt.',
  phases: [
    { title: 'Recon', detail: 'One agent per Python estimator -> structured port-spec; plus 3 shared-infra agents (data I/O, MATLAB conventions, econometric-method equivalence)' },
    { title: 'Synthesize', detail: 'Consolidate into a sequenced porting plan (shared MATLAB helper lib, batching, validation harness, risks, acceptance criteria)' },
  ],
}

const ROOT = '/Users/davidstephan/Documents/AUSPAC'
const PB   = ROOT + '/data/pac_blocks'

const CONTEXT = `
# AUSPAC estimation-port-to-MATLAB — shared context (use exact paths)
Goal: port ALL Python estimators in ${PB}/estimate_*.py into MATLAB so the estimation layer and the
Dynare/MATLAB solver are ONE toolchain (today it is MATLAB + Python + Dynare; target is MATLAB + Dynare).
The model solver (au_pac.mod, Dynare 7.0 / MATLAB R2026a) is NOT being ported — only the single-equation
estimation scripts.

Key facts:
- The 16 Python estimators are plain hand-rolled numpy OLS/ECM (NO statsmodels); they read ABS/RBA Excel
  (via openpyxl), CSV (dataset.csv at repo root, data/*.csv), and .mat (scipy.io). Each writes a
  results_*.txt (and sometimes a .mat) under ${PB}/.
- There are ALREADY 56 MATLAB estimators (${PB}/estimate_*.m) following the same wp1044 single-equation OLS
  methodology — the ported scripts MUST match their conventions / output format, NOT reinvent them.
- The committed ${PB}/results_*.txt are the REGRESSION-TEST TARGETS: a ported MATLAB estimator must
  reproduce the SAME coefficients/t-stats/N the live model uses (the values pasted into au_pac.mod).
- Coefficient policy: OLS point estimates are written back verbatim; a coeff is reverted to a wp1044
  reference only on a BK violation. So fidelity to results_*.txt matters.
- Known data gotcha (project memory): ABS spreadsheets carry a "Series Type" row (Trend vs Seasonally
  Adjusted) — reading the wrong column caused a real bug (spurious AR -> IRF oscillation). Any data-loading
  port must preserve which series/column each script actually uses.
- Some estimators are EXPLORATORY or produced REJECTED/dead channels (e.g. lambda_toti=0 ToT channel;
  L1/L2 mining levers rejected) — their outputs are NOT in the live model. Distinguish "live" (params used
  in au_pac.mod) from "exploratory/rejected/reporting-only" so the plan can prioritise.
- Toolchain: MATLAB R2026a (RBA likely has Statistics + Econometrics toolboxes). Cointegration here is
  two-step Engle-Granger with EG-ADF on residuals.
`

const ESTIMATORS = [
  'estimate_coupling1_toti.py',
  'estimate_dwelling_supply.py',
  'estimate_houseinv_deflator_ecm.py',
  'estimate_houseprice_ecm.py',
  'estimate_housing_investment_structural.py',
  'estimate_housing_wealth_consumption.py',
  'estimate_inventories_ecm.py',
  'estimate_mining_capital_elasticity.py',
  'estimate_mining_employment.py',
  'estimate_mining_employment_accelerator.py',
  'estimate_mining_investment_ecm.py',
  'estimate_mining_structural_tests.py',
  'estimate_mining_supply.py',
  'estimate_nmk_employment.py',
  'estimate_nmk_gap.py',
  'estimate_tot_fiscal_channels.py',
]

const PORTSPEC = {
  type: 'object',
  additionalProperties: false,
  properties: {
    script: { type: 'string' },
    block: { type: 'string', description: 'the economic block/equation, e.g. "mining-investment ECM"' },
    used_in_model: { type: 'string', enum: ['live', 'exploratory', 'rejected', 'reporting-only', 'mixed'], description: 'are its outputs used in au_pac.mod?' },
    live_params: { type: 'array', items: { type: 'string' }, description: 'parameter names this script feeds into au_pac.mod (empty if exploratory/rejected)' },
    method: { type: 'string', description: 'econometric method: OLS / two-step EG-ECM / EG-ADF cointegration / AR / accelerator / CES-FOC / structural-tests / etc.' },
    data_sources: { type: 'array', items: { type: 'object', additionalProperties: false, properties: {
      file: { type: 'string' }, format: { type: 'string', enum: ['csv', 'xlsx', 'mat', 'other'] },
      read_method: { type: 'string', description: 'openpyxl sheet/cell range, scipy.io key, pandas/csv cols, etc.' },
      matlab_loader: { type: 'string', description: 'readtable/readcell/readmatrix/load + how to get the SAME columns/series' },
    }, required: ['file', 'format', 'read_method', 'matlab_loader'] } },
    outputs: { type: 'array', items: { type: 'string' }, description: 'results_*.txt / .mat it writes' },
    test_target: { type: 'string', description: 'the exact coefficients/t-stats/N in the results file the MATLAB port must reproduce' },
    matlab_equiv: { type: 'string', description: 'concrete MATLAB approach: functions (regress/fitlm/adftest/egcitest/...) or hand-roll to match numpy exactly' },
    gotchas: { type: 'array', items: { type: 'string' }, description: 'sample alignment, lag/gap construction (e.g. pcom_gap AR accumulator), dummies, clamps, NaN handling, Series-Type column, provenance reconciliations, iterative loops' },
    deps: { type: 'array', items: { type: 'string' }, description: 'upstream data files or other scripts whose output it consumes' },
    effort: { type: 'string', enum: ['S', 'M', 'L'] },
    risk: { type: 'string', enum: ['low', 'med', 'high'] },
    risk_reason: { type: 'string' },
  },
  required: ['script', 'block', 'used_in_model', 'live_params', 'method', 'data_sources', 'outputs', 'test_target', 'matlab_equiv', 'gotchas', 'deps', 'effort', 'risk', 'risk_reason'],
}

phase('Recon')

const reconPrompt = (file) => `${CONTEXT}

You are reconning ONE Python estimator for the MATLAB port plan: ${PB}/${file}

Do this:
1. Read the ENTIRE script ${PB}/${file}.
2. Read its output/results file(s) under ${PB}/ (e.g. results_<block>.txt) — these are the test targets.
3. Inspect (head/grep, don't fully read big files) each DATA SOURCE it reads to record exactly which
   file/sheet/columns/series it uses (preserve the ABS "Series Type" Trend-vs-SA distinction).
4. Check whether the parameters it estimates appear in the live model: grep ${ROOT}/dynare/au_pac.mod for
   the param names — classify used_in_model (live / exploratory / rejected / reporting-only / mixed).
5. Determine the MATLAB equivalent for its method and each data load.
Return the structured PortSpec. Be concrete and exact (real file names, real param names, real coefficient
targets). Flag every gotcha that could make the MATLAB port produce DIFFERENT numbers than results_*.txt.`

const specs = await parallel(ESTIMATORS.map(f => () =>
  agent(reconPrompt(f), { label: `recon:${f.replace('estimate_','').replace('.py','')}`, phase: 'Recon', schema: PORTSPEC })
    .then(r => ({ file: f, spec: r }))
))

// Shared-infrastructure recon (3 agents, run in the same phase)
const INFRA_SCHEMA = {
  type: 'object', additionalProperties: false,
  properties: { area: { type: 'string' }, findings: { type: 'string' }, recommendations: { type: 'string' } },
  required: ['area', 'findings', 'recommendations'],
}
const infra = await parallel([
  () => agent(`${CONTEXT}

SHARED-INFRA RECON — DATA I/O. Survey how the 16 Python estimators (${PB}/estimate_*.py) read their data,
so we can design ONE reusable MATLAB data-loading layer. Specifically:
- Catalogue every distinct data source: dataset.csv (${ROOT}/dataset.csv) structure/columns; data/*.csv;
  the ABS/RBA Excel files under ${ROOT}/data/abs_rba/*.xlsx (sheet names, header-row offsets, the
  "Series Type" row, which column index each script reads — recall the Trend-vs-SA bug); .mat files.
- For each, give the EXACT MATLAB loader (readtable/readcell/readmatrix/detectImportOptions/load) that
  returns the SAME series/columns the Python uses, including how to pick the right column by header text
  rather than fragile index.
- Recommend a small MATLAB helper library spec (e.g. load_series.m, align_quarters.m) that mirrors the
  Python data plumbing so each ported estimator is thin.
Return area="data-io".`, { label: 'infra:data-io', phase: 'Recon', schema: INFRA_SCHEMA }),

  () => agent(`${CONTEXT}

SHARED-INFRA RECON — EXISTING MATLAB CONVENTIONS. There are already 56 MATLAB estimators
(${PB}/estimate_*.m). Read a representative sample (e.g. estimate_consumption_deflator_ecm.m,
estimate_import_price_ecm.m, estimate_cpi_phillips.m, estimate_foreign_block.m, estimate_pac_business_inv.m
and 3-4 others) and determine the house conventions the PORTED scripts must MATCH:
- How they run OLS / ECM / cointegration (regress vs fitlm vs hand-rolled; how they compute t-stats, R², N).
- Any shared helper functions already in ${PB} or ${ROOT}/dynare (an ols helper, ECM helper, results-file
  writer) that the ports should REUSE rather than reinvent.
- The exact results_*.txt output FORMAT (so ported files write identically and stay diffable/regression-testable).
- Whether the Econometrics Toolbox is used (adftest/egcitest) or cointegration is hand-rolled.
Return area="matlab-conventions" with a concrete recommended shared-helper design + output-format spec.`,
    { label: 'infra:matlab-conventions', phase: 'Recon', schema: INFRA_SCHEMA }),

  () => agent(`${CONTEXT}

SHARED-INFRA RECON — ECONOMETRIC-METHOD EQUIVALENCE & REPRODUCIBILITY. Across the 16 Python estimators the
methods are: hand-rolled numpy OLS, two-step Engle-Granger ECMs, EG-ADF cointegration tests on residuals,
AR(p) persistence, accelerator/leverage regressions, CES-from-FOC, and "structural test" grids. For EACH
method, specify the MATLAB equivalent that will reproduce the numpy results to machine precision or explain
where they may legitimately differ and how to control it:
- numpy OLS (np.linalg.lstsq / normal equations) -> MATLAB regress/fitlm: identical? t-stat/se conventions
  (HAC? dof?).
- EG-ADF on residuals: numpy hand-roll vs MATLAB adftest/egcitest — lag-length selection, deterministic
  terms, and critical-value tables can differ; how to match the reported EG-ADF stats.
- AR(p), accelerators, CES-FOC: any nonlinear solves (scipy.optimize) -> fminunc/lsqnonlin/fsolve; seeds.
Return area="method-equivalence" with a per-method equivalence table + the 3-4 places reproduction is at
risk and the mitigation (e.g. hand-roll EG-ADF in MATLAB to match the Python exactly).`,
    { label: 'infra:method-equivalence', phase: 'Recon', schema: INFRA_SCHEMA }),
]).then(rs => rs.filter(Boolean))

const goodSpecs = specs.filter(s => s && s.spec)
log(`Recon complete: ${goodSpecs.length}/${ESTIMATORS.length} estimator specs + ${infra.length}/3 infra surveys.`)

phase('Synthesize')

const plan = await agent(`${CONTEXT}

You are the PLAN SYNTHESIZER. You have (a) a structured PortSpec for each of the 16 Python estimators and
(b) three shared-infrastructure surveys (data-I/O, existing-MATLAB-conventions, method-equivalence). Produce
a single, sequenced, actionable PORTING PLAN in GitHub-flavoured Markdown.

ESTIMATOR PORT-SPECS (JSON):
${JSON.stringify(goodSpecs.map(s => s.spec), null, 1)}

SHARED-INFRA SURVEYS (JSON):
${JSON.stringify(infra, null, 1)}

The plan MUST contain, in this order:
1. **Objective & scope** — collapse MATLAB+Python+Dynare -> MATLAB+Dynare; solver untouched; 16 estimators in scope.
2. **Guiding principles** — match the existing 56 .m estimators' conventions; reproduce results_*.txt as the
   acceptance test; keep Python until each MATLAB port is validated, then retire.
3. **Phase 0 — shared MATLAB infrastructure to build FIRST** — a concrete helper-library spec (data loaders
   that handle CSV/ABS-RBA-xlsx/.mat with header-text column selection and the Series-Type guard; an
   OLS/ECM/EG-ADF helper that reproduces the numpy numerics; a results_*.txt writer matching the house
   format). Name the .m files to create and what each does. Reuse anything the conventions survey found.
4. **Phase 1..N — porting batches** — group the 16 estimators into batches by similarity/shared infra
   (e.g. mining block; housing block; nmk block; exploratory/dead-channel last). For EACH batch give:
   the scripts, the live params they feed, the method, the specific gotchas, effort (S/M/L), and the order.
   Lead with ONE template estimator (pick the cleanest representative) ported end-to-end as the pattern.
   Put a compact per-estimator table (script | used_in_model | live params | method | effort | key gotcha).
5. **Validation & acceptance** — a diff harness: run the MATLAB port, write results, compare coefficients/
   t-stats/N against the committed results_*.txt to a stated tolerance; what counts as PASS; how to handle
   the places method-equivalence flagged as at-risk (esp. EG-ADF). A go/no-go per estimator.
6. **Risks & mitigations** — toolbox dependencies, cointegration-test equivalence, sample-alignment/provenance
   reconciliations, nonlinear-solver seeds, the Series-Type data gotcha, reproducibility.
7. **Effort & sequencing summary** — rough total effort, a suggested order, and what can be parallelised.
8. **Rollout / retirement** — keep .py until the .m passes; then move .py to archive/; update any docs/READMEs
   that reference the Python pipeline.

Be concrete (real script names, real params, real data files, real MATLAB function names). Prefer tables.
Distinguish LIVE estimators (must reproduce, do first) from exploratory/rejected (lower priority / optional).
Return ONLY the finished Markdown plan (it will be written to a file verbatim).`,
  { label: 'synthesize-plan', phase: 'Synthesize' }
)

return { plan, estimatorCount: goodSpecs.length, infraCount: infra.length,
         liveCount: goodSpecs.filter(s => s.spec.used_in_model === 'live' || s.spec.used_in_model === 'mixed').length }
