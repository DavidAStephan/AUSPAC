export const meta = {
  name: 'ecbmc-rearch-sketch',
  description: 'Sketch the ECB-MC-style gap re-architecture for AU-PAC: ground it in the actual component error-correction structure, the yhat_E-drift cause, ECB-MC\'s stationarity closure, and the BK implications; synthesize a concrete phased design and adversarially check feasibility.',
  phases: [
    { title: 'Ground', detail: 'Parallel: AU-PAC component EC structure, yhat_E-drift cause, ECB-MC stationarity closure, BK/stability implications' },
    { title: 'Synthesize', detail: 'Write the concrete phased re-architecture sketch' },
    { title: 'Stress', detail: 'Adversarially check feasibility; finalize' },
  ],
}

const ROOT = '/Users/davidstephan/Documents/AUSPAC'
const MOD = ROOT + '/dynare/au_pac.mod'

const EVIDENCE = `
# CONTEXT — the re-architecture target (established, with evidence)

## The problem (from ECBMC_vs_AUSPAC_gap_architecture.md + MONETARY_MUTING_AUDIT.md, this session)
AU-PAC computes the output gap BACKWARDS vs ECB-MC:
- ECB-MC (ECB WP3119 App E): GDP = the expenditure-component Divisia aggregate (PRIMITIVE); potential =
  Cobb-Douglas production fn; output gap = the IDENTITY 100*(log GDP - log potential), a RESIDUAL. The gap
  is stationary BY CONSTRUCTION because the components error-correct IN LEVELS so GDP cointegrates with potential.
- AU-PAC: the gap is a BEHAVIOURAL damped accumulator yhat_nm = rho_ynm*yhat_nm(-1) + yhat_dom (au_pac.mod:2007,
  rho_ynm=0.30); GDP is DERIVED ln_Q = ln_QN + yhat_au (:2371). yhat_dom = expenditure flow (:2988). It ALSO
  carries the ECB-MC-style object yhat_E = yhat_E(-1) + yhat_dom (:3010, pure accumulator = cumulative demand)
  and sd_gap = yhat_E - yhat_au (:3011, the wedge), but only as diagnostics.

## The yhat_E test results (dynare/test_yhat_E.m, this session) — the binding constraints
- (A) The rho_ynm=0.30 damping discards ~88% of the demand signal: 100bp monetary gives yhat_E (cumulative
  demand) -0.628% (RBA-suite-consistent!) but the live damped yhat_au only -0.081%.
- (B) yhat_E is NON-stationary for PERSISTENT demand shocks: govt (eps_g) drifts to +0.14% permanent;
  world-demand (eps_wdr) +0.085% permanent. The components do NOT fully offset for those shocks.
- (C) The pure-accumulator ECB-MC design (rho_ynm=1.0) is EXPLOSIVE: max|eig(T)|=1.0146 (>1), monetary drifts
  to -275%. There is a STABILITY CEILING: rho_ynm=0.6959 passes the gate, 0.95 fails (commodity +2.44% out of
  band), 1.0 explodes. So a suite-consistent stationary gap is NOT reachable by tuning rho_ynm.

## The goal of the sketch
Design how AU-PAC would move to the ECB-MC residual gap (gap = GDP - potential, GDP built bottom-up from
components error-correcting in levels, NO rho_ynm damping, NO sd_gap wedge) so the monetary gap is BOTH
suite-consistent (~-0.3 to -0.6%) AND stationary AND stable (max|eig(T)|<=1), with the non-monetary shocks
still in band. This is the project's stated ultimate goal: a model "the ECB-BASE authors would recognise".

## Key files / anchors
- Model: ${MOD}. Components: dln_c (:1780), dln_ib, dln_ih, dln_g, dln_x, dln_m + targets c_hat/ib_hat/ih_hat.
  Potential: ln_QN/ln_QN_nm (production fn, dln_y_star_nm :2228). Gap: yhat_nm :2007, yhat_au :1969.
  Expenditure flow yhat_dom :2988; yhat_E :3010; sd_gap :3011.
- ECB-MC equations (Dynare form): ${ROOT}/.scratch_refs/ecb_mc_equations.txt (DE_YER GDP, DE_T_YER potential,
  DE_G_YER gap=identity; component levels-EC like diff(log(DE_HH_COR))=de_gamma_cons*(de_ecm_pac_cons*(log(target)-log(level))...).
- The note: ${ROOT}/ECBMC_vs_AUSPAC_gap_architecture.md.
- The gate: ${ROOT}/dynare/check_bk_var.m (REGIME=0: backward, max|eig(T)|<=1, monetary IRF band, reversion;
  NONMON=1 non-monetary bands yhat<2%, s_gap<6%).
`

phase('Ground')
const GSCHEMA = {
  type: 'object', additionalProperties: false,
  properties: {
    area: { type: 'string' },
    findings: { type: 'string', description: 'concrete, with au_pac.mod line refs / equation forms / param names' },
    implication_for_rearch: { type: 'string', description: 'what this means for the re-architecture design' },
  },
  required: ['area', 'findings', 'implication_for_rearch'],
}

const ground = await parallel([
  () => agent(`${EVIDENCE}

GROUND #1 — AU-PAC component error-correction structure. Read each demand component's equation and target in
${MOD}: consumption diff(ln_c_level) (:1780) -> c_hat; business inv dln_ib_nm -> ib_hat; housing dln_ih ->
ih_hat; govt dln_g; exports dln_x; imports dln_m; inventories iv_gap. For EACH determine: (i) does it
error-correct IN LEVELS to a target (so its level cointegrates with the target), or is it a free growth/AR
process? (ii) is the target a function of POTENTIAL (ln_QN-linked) or permanent income, so the component
would cointegrate with potential? (iii) what is its de-drift trend (g_c, g_ib, ...) and does the set of
trends sum to potential's trend g_y? The cointegration condition for an ECB-MC residual gap is: GDP (= the
weighted component aggregate) cointegrates with potential. Report which components SATISFY this (level-EC to
a potential-linked target) and which DON'T (the gap-destabilising ones). area="components-EC".`,
    { label: 'ground:components-EC', phase: 'Ground', schema: GSCHEMA }),

  () => agent(`${EVIDENCE}

GROUND #2 — the yhat_E-drift root cause. The test showed yhat_E (= cumulative demand) drifts to a PERMANENT
offset for govt (+0.14%) and world-demand (+0.085%) but reverts for transitory shocks. Diagnose WHY for each:
read the govt block (dln_g, eps_g, its persistence; does govt error-correct to anything or is it a free
AR/exogenous process?) and the world-demand/export block (dln_x, ln_x_eq, ln_wdr, eps_wdr). Determine the
mechanism: is the drift because (a) govt spending is a free persistent process with NO level-EC to potential
(so a permanent govt rise permanently raises demand), (b) the OTHER components' crowding-out is incomplete
(consumption/investment don't fall enough), (c) the monetary/Taylor reaction is too weak to close it, or (d)
a de-drift/trend inconsistency? Be specific with line refs. This pins what the re-architecture must FIX for
stationarity. area="drift-cause".`,
    { label: 'ground:drift-cause', phase: 'Ground', schema: GSCHEMA }),

  () => agent(`${EVIDENCE}

GROUND #3 — ECB-MC's stationarity closure. From ${ROOT}/.scratch_refs/ecb_mc_equations.txt, work out HOW
ECB-MC makes GDP cointegrate with potential so its gap (DE_G_YER = 100*(log DE_YER - log DE_T_YER)) is
stationary. Specifically: (i) the GDP aggregation diff(log(DE_YER)) = sum of component growths (find the
weights / are they shares?); (ii) how the components error-correct in LEVELS (e.g. consumption
diff(log(DE_HH_COR)) = de_gamma_cons*(de_ecm_pac_cons*(log(DE_HH_OCOR(-1))-log(DE_HH_COR(-1)))+...); find the
consumption, business-inv, housing, govt targets DE_HH_OCOR / DE_BU_OITR / DE_HH_OIHR / etc. and whether they
are tied to potential / permanent income; (iii) the govt closure (is DE_GO_COR a share of trend output? does
it grow with potential?); (iv) any explicit great-ratios / cointegration device. Summarise the ONE structural
mechanism AU-PAC is missing that gives ECB-MC a free stationary gap. area="ecbmc-closure".`,
    { label: 'ground:ecbmc-closure', phase: 'Ground', schema: GSCHEMA }),

  () => agent(`${EVIDENCE}

GROUND #4 — BK / stability implications of switching AU-PAC to a residual gap. If AU-PAC dropped the
rho_ynm accumulator and instead made the LIVE output gap = GDP - potential (i.e. promote yhat_E / a clean
GDP-minus-potential object to be THE gap that feeds the wage/price Phillips curves, the Taylor rule, the
factor demands), what changes for stability? The current production gate (${ROOT}/dynare/check_bk_var.m,
REGIME=0) requires backward + max|eig(T)|<=1 + IRF band + reversion. We KNOW the pure accumulator (rho_ynm=1.0)
gave max|eig(T)|=1.0146 (explosive) BECAUSE the gap feeds back into the demand components (a resonant loop).
Question: does an ECB-MC-style LEVELS error-correction architecture AVOID that explosive root, and why? (In
ECB-MC the components EC to fixed targets, so the feedback gain is bounded; the gap is a residual, not an
accumulator with unit-coefficient feedback.) What are the concrete stability conditions the re-architecture
must meet, what I(1) cointegration relations must hold, and what is the risk it just relocates the resonance?
Read the relevant feedback paths in ${MOD} (where yhat_au re-enters the components: e.g. consumption b3_c*yhat_au,
the Phillips curves, the Taylor rule). area="bk-stability".`,
    { label: 'ground:bk-stability', phase: 'Ground', schema: GSCHEMA }),
]).then(rs => rs.filter(Boolean))

log(`Ground: ${ground.length}/4 strands returned.`)

phase('Synthesize')
const sketch = await agent(`${EVIDENCE}

You are the ARCHITECT. Using the four grounding strands below, WRITE a concrete, phased re-architecture
SKETCH to ${ROOT}/ECBMC_REARCH_SKETCH.md (use the Write tool). Audience: the model author (David, RBA). This
is a design sketch, not a full implementation — but it must be concrete (real au_pac.mod equations, real line
refs, real params), honest about difficulty, and de-risked.

GROUNDING STRANDS:
${JSON.stringify(ground, null, 1)}

The sketch MUST contain:
1. **The target end-state** — the equations AU-PAC would have: GDP built bottom-up (dln_Q = Σ w_i·dln_component
   in levels), potential unchanged (production fn), output gap = the IDENTITY gap = 100·(ln_Q − ln_QN) as a
   RESIDUAL, the components error-correcting in LEVELS to potential-linked targets, NO rho_ynm, NO sd_gap.
   Show the before/after for the 3-4 key equations.
2. **What has to change in au_pac.mod** — a concrete change list: (a) which equations to REMOVE (the yhat_nm
   accumulator :2007, sd_gap, the rho_ynm machinery), (b) which to ADD (the GDP identity gap; a true expenditure
   GDP level), (c) which to MODIFY (re-point the gap that feeds the Phillips curves / Taylor rule / factor
   demands from yhat_au to the residual gap). Note the belief-VAR / h_pac regen consequences.
3. **The hard part — making GDP cointegrate with potential** — the component-by-component work the grounding
   identified: which components already level-EC to a potential-linked target (low effort) and which need a
   new level-EC closure (the drifters: govt, world-demand). Spell out the govt closure (a long-run govt share
   of potential) and any great-ratios that must be imposed so the component targets sum to potential.
4. **Stability plan** — how the levels-EC design avoids the rho_ynm=1.0 explosive root (bounded feedback gain
   vs unit-coefficient accumulator), the cointegration relations that must hold, and how to verify (the
   check_bk_var gate, a cointegration/BK check).
5. **Phased, de-risked rollout** — order the work so each step is independently testable against the gate and
   the data, lowest-risk first (e.g. Phase 0: promote yhat_E to a reported residual gap and verify it equals
   GDP−potential; Phase 1: add the govt closure; Phase 2: re-point the Phillips/Taylor to the residual gap
   behind a flag; …). Each phase: what changes, how to test, the expected effect on the monetary gap.
6. **Payoff and risks** — what success looks like (suite-consistent stationary gap, no sd_gap, ECB-faithful),
   the honest risks (the resonance may relocate; the govt closure may over/under-crowd; data identification of
   the new level-ECs), and a rough effort estimate. Be candid that this is a structural project.

Be concrete and honest. Prefer the actual equation forms. After writing, return a 6-8 line executive summary.`,
  { label: 'write-sketch', phase: 'Synthesize' })

phase('Stress')
const stress = await agent(`${EVIDENCE}

ADVERSARIAL FEASIBILITY REVIEW of the re-architecture sketch just written to ${ROOT}/ECBMC_REARCH_SKETCH.md
(read it). Challenge it hard and report whether each challenge is ANSWERED in the sketch or a GAP:
1. "The explosive root at rho_ynm=1.0 came from the gap feeding back into demand. A residual gap STILL feeds
   the Phillips curve, Taylor rule and factor demands — so the resonance just relocates into the levels
   system. Does the sketch actually show why the levels-EC design is bounded, or does it assume it?"
2. "yhat_E drifts for govt because govt is a free persistent process. Adding a 'govt share of potential'
   closure changes the fiscal block's behaviour and the eps_g IRF — does the sketch acknowledge that it
   re-specifies fiscal policy, not just the accounting?"
3. "The components already level-EC to targets, yet yhat_E still drifts — so the problem may be that the
   TARGETS don't sum to potential (a great-ratios inconsistency), which is deep. Does the sketch confront
   that, or hand-wave it?"
4. "Is Phase 0 (promote yhat_E to the live gap) even a no-op-safe first step, given yhat_E is non-stationary?
   Could the very first phase break the gate?"
5. "Effort realism — is this a few-weeks change or a model rebuild? Does the sketch set honest expectations?"
Return: a list {challenge, answered_or_gap, note}, plus an overall verdict on whether the sketch is a sound,
honest basis for the work or needs a specific revision.`,
  { label: 'stress-feasibility', phase: 'Stress' })

return { sketch, stress, groundStrands: ground.map(g => g.area) }
