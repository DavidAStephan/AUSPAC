export const meta = {
  name: 'monetary-muting-audit',
  description: 'Full audit: why is the live AU-PAC monetary->real-GDP response so muted (yhat -0.081% vs the paper -0.36%)? Verify the vintage regression, adjudicate each /100 seam fix as genuine-bug-fix vs over-correction, trace every transmission channel, compare to the RBA suite, and write the audit report.',
  phases: [
    { title: 'Investigate', detail: 'Parallel: vintage trajectory, /100 seam-fix adjudication, consumption channel, gap+potential channel, suite/theory plausibility' },
    { title: 'Adjudicate', detail: 'Synthesize a ranked diagnosis; adversarially challenge bug-vs-over-correction' },
    { title: 'Report', detail: 'Write the audit report (MONETARY_MUTING_AUDIT.md)' },
  ],
}

const ROOT = '/Users/davidstephan/Documents/AUSPAC'
const MOD = ROOT + '/dynare/au_pac.mod'

const EVIDENCE = `
# EVIDENCE PACK (verified this session — build on it, don't re-derive the basics)

## A. The live model's 100bp monetary IRF (REGIME=0, commit 8cdcd8e, n=290) — TRIPLE-VERIFIED
(my T/R propagation == Dynare's own oo_.irfs == the committed dynare/regime_irf_VAR.csv):
- yhat_au (output GAP) trough  -0.081% @Q4
- ln_Q (real GDP)      trough  -0.379% @Q57   (impact Q1 ~-0.00; Q1-8 only ~-0.05..-0.08%)
- dln_c                trough  -0.183% @Q2
- dln_ib               trough  -0.45%  @Q6
- s_gap                trough  -0.384% @Q2     (UNCHANGED vs the paper)
- pi_au                trough  -0.001 %/q @Q8  (UNCHANGED; the flat AU Phillips)
- i_au +0.25 %/q @Q1 (the shock); i_10y +0.0008; uc_k (cost of capital) -0.0017 @Q4

## B. The discrepancy with the documented model
The paper / manifest / THREE_REGIME doc say n=264 and quote yhat -0.36% / ln_Q -0.58% / dln_c -0.53%.
The LIVE model is n=290 and gives yhat -0.081% / ln_Q -0.379% / dln_c -0.183%. So the real-demand side
muted ~4x while s_gap and pi_au are unchanged. KEY: a279d01 (the manifest's own claimed vintage) ALREADY
contains the dln_ph /100 seam (au_pac.mod:3040 alpha_ph_r*((i_gap-pi_au_gap)/100)), so the -0.36% was
ALREADY STALE when the manifest was written — it predates the dimensional-honesty seam fixes and was
carried forward into the paper unverified (commit 3ae85bd: "refresh to the post-rescale vintage (partial;
§7.3-7.5 tables PENDING)").

## C. The muting cause: a SERIES of user-ratified "/100 dimensional-honesty seam fixes"
Each fix found a PERCENT-class quantity multiplied into a FRACTION-class equation (effectively x100) and
divided it by 100. Documented waypoints (from project memory): paper/manifest -0.36 (stale) -> tier-1
-0.1217 -> tier-2/coupling-rescale -0.0810 (current).
- dln_ph seam (e9b7110, USER-RATIFIED): alpha_ph_r multiplied the PERCENT real-rate gap straight into the
  FRACTION house-price growth dln_ph; house prices were falling -96% per 100bp -> fixed with /100 -> -0.6%
  @Q4 (RBA range); monetary yhat -0.1847 -> -0.1217. CLEARLY a genuine x100 bug.
- coupling-rescale (fd89846): the MINING real block made fraction-internal (/100 on mining-inv inputs,
  resource-export & mining-employment legs; x100 at the capacity ratchet & ln_Q_m). Its stated purpose was
  the COMMODITY IRF (the +-1% GDP lobes were x100 export/import leaks); mining is rate-insensitive so it
  should barely touch MONETARY. Verify that.
- f896960 "dimensional-honesty pass -- explicit /100 seams"; T1.2 DSR /100; a_ih_i (percent rate into
  fraction ih_hat aux target; h_pac-locked, regenerated in tier-2).

## D. Expenditure decomposition of the ln_Q response (contributions at the GDP trough Q57)
weights: C=0.55 IB=0.13 IH=0.06 G=0.24 X=0.25 M=0.23.
  C  own -0.365% x0.55 = -0.201   (consumption: biggest weight, modest own-fall)
  IB own -1.653% x0.13 = -0.215   (business inv: LARGEST contribution; rate-sensitive but 13% weight)
  IH own -0.688% x0.06 = -0.041   (housing: small contribution despite rate-sensitivity, 6% weight)
  G  own +0.183% x0.24 = +0.044
  X  ~0 ; M -0.453% x(-0.23) = +0.104 (imports fall -> add back)
  SUM of contribs -0.309 vs ln_Q -0.379 (resid -0.07 = potential/capital channel).

## E. Sensitivity sweeps (re-solve at modified params; ln_Q trough / yhat trough)
- rho_ynm (realized gap AR; currently 0.30, comment says "sweep 0.60-0.85", belief lambda_q=0.6959):
    0.30 -> -0.379/-0.081   0.70 -> -0.325/-0.139   0.85 -> -0.227/-0.203   0.95 -> -0.310/-0.333
  Raising rho_ynm DEEPENS the gap toward the suite (yhat -0.08 -> -0.33) but the LEVEL stays ~flat (it is
  potential-dominated). So rho_ynm=0.30 is a prime reason the GAP is dead.
- b2_c (consumption<-rate gap; -0.71): x3 -> yhat -0.081 -> -0.188 (consumption rate-sensitivity matters).
- alpha_c_r (real-rate Euler; 0): INERT (-0.081 regardless) -- the Euler is genuinely dead in backward VAR.
- alpha_s_uip (FX; 0.15): -> 1.0 gives yhat -0.096 (small).
- sigma_ibm (mining<-rate; 0): 0.10 gives ln_Q -0.416 (modest).
- kappa_inc (perm-income wt; 0.05): INERT.

## F. Structural transmission architecture
- Realized output gap is DEMAND-driven, NOT an IS-curve: yhat_nm = rho_ynm*yhat_nm(-1) + (yhat_dom -
  mining-capex-adj + eps_q) at au_pac.mod:2007. yhat_dom is the expenditure identity. There is NO direct
  -sigma_q*(i-pi) real-rate term in the REALIZED gap (that term lives only in the belief VAR companion,
  line 1693, lambda_q=0.6959, sigma_q=0.0648). So monetary->gap runs ENTIRELY through how the expenditure
  components respond to rates, then an AR(0.30) that reverts in <1 quarter.
- Consumption (55% of GDP), dln_c at au_pac.mod:1780: rate enters via (i_gap/100)*b2_c (b2_c=-0.71),
  yhat_au*b3_c (b3_c=0.0265), alpha_c_r*pv_r_lh_gap (alpha_c_r=0, OFF), and the c_hat target driven by
  yh_ratio_hat (a_c_yh=0.10) + permanent income pv_yh at kappa_inc=0.05. ECB-style "no Euler" design.
- RBA suite (100bp): Beckers VAR -1.5%, MARTIN -0.45/-0.50%, DINGO -0.60/-0.75%, Murphy -0.30%. The live
  ln_Q -0.379% sits inside the GDP range BUT troughs at Q57 (the suite troughs Q4-Q8); at Q4-Q8 the live
  model is only ~-0.07%. The output GAP -0.081% is an order of magnitude below the suite.

## G. The central question to ADJUDICATE
Part of the muting is CORRECT (removing genuine x100 artifacts like the -96% house-price crash). But the
end state -- output gap -0.081% (10x below the suite), GDP trough at Q57 (14 years, vs suite Q4-Q8),
demand channel nearly dead while the GDP fall is a slow capital/potential drift -- is structurally
implausible. Is -0.081% the HONEST response (the old -0.36% was mostly artifact + the model's genuine
demand transmission is just weak: rho_ynm=0.30 + no-Euler consumption + small rate-sensitive weights), or
did the seam fixes OVER-CORRECT (e.g. /100'd a leg that wasn't truly x100)? That is the verdict.
`

phase('Investigate')

const FIND = {
  type: 'object', additionalProperties: false,
  properties: {
    topic: { type: 'string' },
    findings: { type: 'string', description: 'what you verified, with specific au_pac.mod line refs / numbers' },
    verdict: { type: 'string', description: 'your call on the sub-question (e.g. genuine-bug-fix vs over-correction; load-bearing vs minor)' },
    confidence: { type: 'string', enum: ['high', 'medium', 'low'] },
  },
  required: ['topic', 'findings', 'verdict', 'confidence'],
}

const agents = [
  { label: 'vintage-trajectory', prompt: `${EVIDENCE}

YOUR TASK — nail the VINTAGE TRAJECTORY of the monetary response and settle whether -0.36% was ever real.
1. The repo has git worktrees at /tmp/wt_a279d01 (a279d01), /tmp/wt_fd89846_1 (dc8c675, pre-coupling-rescale),
   /tmp/wt_fd89846 (fd89846). My earlier batch compile of them produced NO output (they errored). Diagnose
   why (likely a missing aux/include or a Dynare error at that vintage) and, IF feasible, compile each and
   extract the 100bp monetary yhat_au/ln_Q (copy the method from ${ROOT}/dynare/diag_baseline.m: dynare
   au_pac.mod -DREGIME=0, build T=-J0\\Jm1 / R=-J0\\Jexo, propagate eps_i, scale 0.25/std_eps_i, x100).
   Run via: /Applications/MATLAB_R2026a.app/bin/matlab -sd <worktree>/dynare -batch "<inline or run(...)>".
   If a vintage won't compile cleanly in a reasonable attempt, say so and fall back to (2).
2. Whether or not the compiles succeed, establish from git history + the static evidence WHEN the monetary
   response muted from -0.36 to ~-0.08: list the commits between a279d01 and 8cdcd8e that touch au_pac.mod
   demand/gap/housing/mining equations with /100 or x100 seams (git log/show), and confirm the claim that
   a279d01 ALREADY contains the dln_ph /100 seam (so -0.36 was already stale).
Return topic="vintage-trajectory": the per-vintage yhat numbers you obtained (or why not), and a verdict on
whether the documented -0.36% ever matched a live model or was a stale carried-forward number.` },

  { label: 'seam-fix-adjudication', prompt: `${EVIDENCE}

YOUR TASK — ADJUDICATE each "/100 dimensional-honesty seam fix" as genuine-x100-bug-fix vs over-correction.
This is the core bug-vs-feature question. For EACH of these, read the actual diff and the unit-class
argument, and judge whether the leg was GENUINELY percent-into-fraction (x100, correct to /100) or whether
the /100 over-muted a real channel:
- dln_ph seam (commit e9b7110): git show e9b7110 -- dynare/au_pac.mod. alpha_ph_r*(rate gap)/100. Is the
  rate-gap (i_gap-pi_au_gap) genuinely percent-class while dln_ph is fraction-class? (house prices -96% ->
  -0.6% strongly suggests yes). VERDICT.
- coupling-rescale (commit fd89846): the mining block /100 + x100 changes. Confirm these are mining-only and
  quantify whether they touch the MONETARY yhat at all (mining is rate-insensitive). git show fd89846.
- f896960 "dimensional-honesty pass": git show f896960 -- dynare/au_pac.mod | grep the /100 seams. Adjudicate
  the load-bearing ones (which legs, are they genuinely x100?).
- a_ih_i (housing-investment aux target): percent rate into fraction ih_hat. Check it's correct.
Cross-check the unit convention: in au_pac.mod, rate/inflation vars (i_gap, pi_*, pcom_gap) are PERCENT per
quarter; quantity vars (yhat, dln_*, ln_*_level, s_gap) are FRACTION (log-dev) reported x100. A percent rate
multiplied into a fraction equation IS a genuine x100 and SHOULD be /100'd. Flag any seam where this logic
does NOT hold (a real over-correction). Return topic="seam-fix-adjudication" with a per-fix verdict.` },

  { label: 'consumption-channel', prompt: `${EVIDENCE}

YOUR TASK — trace and quantify the CONSUMPTION channel (55% of GDP; the dominant weight). Read dln_c
(au_pac.mod:1780), c_hat / the PAC target, yh_ratio_hat, pv_yh, pv_r_lh_gap, and the params b0_c, b1_c,
b2_c, b3_c, alpha_c_r, a_c_yh, kappa_inc, b_HtM. Explain WHY consumption (the biggest component) barely
responds to a 100bp tightening (dln_c only -0.18%): which rate channels are live vs off, how strong each is,
and how much of the weak response is the ECB-style no-Euler design (alpha_c_r=0) vs the down-calibrated
permanent-income elasticity (a_c_yh=0.10, vs the ECB unit 0.419 that "breaks BK edim 5->7") vs the small
direct-rate loading (b2_c=-0.71 entering as i_gap/100*b2_c). Quote the sim sweep (b2_c x3 -> yhat -0.188;
alpha_c_r inert; kappa_inc inert). VERDICT: is the muted consumption response defensible (ECB-faithful) or
is it a degenerate channel (the 55%-weight component is nearly rate-inert)? topic="consumption-channel".` },

  { label: 'gap-potential-channel', prompt: `${EVIDENCE}

YOUR TASK — trace the OUTPUT-GAP accumulator + the POTENTIAL/CAPITAL channel that produces the implausible
Q57 GDP trough. Read: the realized gap law yhat_nm = rho_ynm*yhat_nm(-1) + yhat_dom (au_pac.mod:2007), the
aggregate gap yhat_au (line 1969), yhat_dom (the expenditure identity), and the potential-output blocks
(ln_QN, ln_QN_nm, the capital accumulation / business-investment -> capital -> potential chain). Answer:
(1) Why does the output GAP trough at only -0.081% @Q4 and revert almost immediately (rho_ynm=0.30 vs belief
lambda_q=0.6959 -- is the realized gap UNDER-persistent relative to the model's own beliefs)? Quote the sim
sweep (rho_ynm 0.30->0.95 deepens yhat -0.081 -> -0.333). (2) Why does ln_Q keep falling to -0.379% @Q57 --
trace the potential/capital channel (investment -> capital -> potential output) that drives the late trough,
and assess whether a 14-year trough is credible for a transitory monetary shock. (3) Is the GDP response
"demand-driven" (gap) or "supply-driven" (potential)? topic="gap-potential-channel" with a verdict on
rho_ynm=0.30 and the Q57 timing.` },

  { label: 'suite-plausibility', prompt: `${EVIDENCE}

YOUR TASK — judge PLAUSIBILITY of the live response against external benchmarks. Compare the live 100bp
monetary IRF (ln_Q -0.379% but @Q57; output gap -0.081%; near-term Q4-Q8 ln_Q ~-0.07%) against: the RBA
model suite (Beckers VAR -1.5%, MARTIN -0.45/-0.50% @~Q8-12, DINGO -0.60/-0.75%, Murphy -0.30%), ECB-BASE /
ECB-MC, and the empirical AU monetary-VAR literature on the peak GDP/output response and its TIMING. Read
${ROOT}/dynare/AUSPAC_WORKING_PAPER.md §7.2.3 (RBA suite comparison) for the paper's own benchmark table.
Assess: (a) is the GDP magnitude -0.379% defensible? (b) is the Q57 trough timing defensible (the suite peaks
Q4-Q12)? (c) is the output-gap -0.081% defensible (it is ~10x below the suite)? Give a plausibility verdict:
is the live model's monetary transmission credible, weak-but-defensible, or implausibly muted? Be specific
about WHICH aspect (magnitude vs timing vs gap-vs-level composition) is the problem. topic="suite-plausibility".` },
]

const found = await parallel(agents.map(a => () =>
  agent(a.prompt, { label: a.label, phase: 'Investigate', schema: FIND }).then(r => ({ label: a.label, r }))
)).then(rs => rs.filter(x => x && x.r))

log(`Investigate: ${found.length}/${agents.length} strands returned.`)

phase('Adjudicate')
const VERDICT = {
  type: 'object', additionalProperties: false,
  properties: {
    is_muted_vs_paper: { type: 'string' },
    bug_or_feature: { type: 'string', enum: ['honest-correct', 'partly-over-corrected', 'over-corrected', 'mixed'] },
    ranked_causes: { type: 'array', items: { type: 'string' }, description: 'the muting causes, ranked by leverage, each with the evidence' },
    over_correction_suspects: { type: 'array', items: { type: 'string' } },
    challenges_survived: { type: 'string', description: 'the adversarial challenges you ran and how the diagnosis held up' },
  },
  required: ['is_muted_vs_paper', 'bug_or_feature', 'ranked_causes', 'over_correction_suspects', 'challenges_survived'],
}
const verdict = await agent(`${EVIDENCE}

You are the ADJUDICATOR. Here are the 5 investigation strands:
${JSON.stringify(found.map(f => f.r), null, 1)}

Synthesize a single ranked diagnosis of WHY the live monetary->GDP response is muted, and ADVERSARIALLY
challenge it before committing:
- Rank the muting causes by leverage (use the sim sweeps as the empirical ranking: rho_ynm and b2_c move the
  gap; alpha_c_r/kappa_inc/alpha_s_uip barely do; the seam fixes removed x100 artifacts).
- Decide bug_or_feature: was the muting an HONEST correction of x100 artifacts (so -0.081% is the true-but-
  weak response), or did some seam fix OVER-CORRECT? List specific over-correction suspects to re-check.
- Run these adversarial challenges and report how the diagnosis survives: (i) "-0.379% GDP is inside the RBA
  suite, so nothing is wrong" -- rebut using the Q57 timing + the dead gap. (ii) "the -96% house price proves
  the /100 was right, so all the seams are right" -- is that inference valid for the OTHER seams? (iii) "the
  user perceives muting in GDP but the real problem is the output gap / near-term response" -- which is it?
  (iv) "rho_ynm=0.30 is the fix for the non-monetary blow-up, so raising it is not free" -- what breaks?
Return the structured verdict.`,
  { label: 'adjudicate', phase: 'Adjudicate', schema: VERDICT })

phase('Report')
const report = await agent(`${EVIDENCE}

Write the final audit report to ${ROOT}/MONETARY_MUTING_AUDIT.md (use the Write tool). Audience: the model
author (David, RBA). It must answer "why does monetary policy have such a muted impact on real GDP in the
current version" decisively and with evidence.

Investigation strands:
${JSON.stringify(found.map(f => f.r), null, 1)}

Adjudicated verdict:
${JSON.stringify(verdict, null, 1)}

Structure (GitHub-flavoured Markdown, tables where useful):
1. **Headline answer** (3-4 sentences): the live 100bp response (yhat -0.081%, ln_Q -0.379% @Q57, dln_c
   -0.18%), that it is ~4x more muted than the paper's stale -0.36%, the cause in one line, and the verdict.
2. **The model is more muted than its own documentation** -- the vintage trajectory (-0.36 stale ->
   -0.1217 tier-1 -> -0.0810 live), that a279d01 already had the seam, and the paper-staleness consequence.
3. **The muting mechanism: the /100 dimensional-honesty seam fixes** -- per-fix adjudication table
   (fix | what it did | genuine x100 bug? | monetary effect), led by dln_ph (-96% house prices).
4. **Why the genuine response is structurally weak** -- the demand-driven gap with rho_ynm=0.30, the
   no-Euler 55%-weight consumption block, the small rate-sensitive weights; the expenditure decomposition;
   the sim sensitivity table (what un-mutes it).
5. **The Q57 trough: demand-dead, potential-driven** -- the gap reverts by Q10, GDP keeps falling via the
   slow capital channel; why that composition is implausible vs the suite (peaks Q4-Q8).
6. **Plausibility verdict vs the RBA suite** -- magnitude vs timing vs gap composition.
7. **Bug or feature** -- the adjudicated verdict + the over-correction suspects to re-check.
8. **Recommendations** -- ranked, concrete, each with the expected effect from the sim (re-pin the paper
   IRFs first; the rho_ynm question; the consumption rate channel; audit the suspect seams; the capital-
   channel timing). Distinguish "must do" (paper is wrong) from "model-design decisions for the author".

Be concrete (real line numbers, real params, real sim numbers). Do not overclaim where evidence is thin.
After writing, return a 6-8 line executive summary of the report.`,
  { label: 'write-report', phase: 'Report' })

return { verdict, report, strands: found.map(f => f.label) }
