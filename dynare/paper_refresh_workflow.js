export const meta = {
  name: 'auspac-paper-refresh',
  description: 'Comprehensively update AUSPAC working paper (.md→.tex→.pdf) to the current model state: overturn the stale full-MCE-catastrophe verdict, add the new MCE-PAC dampening result, and sweep all stale numbers/tables/equations.',
  phases: [
    { title: 'Ground-truth', detail: 'Lock the canonical fact sheet from the session docs + live model' },
    { title: 'Audit', detail: '10 parallel agents: 1 MCE-narrative author + 9 section auditors find every stale number/claim/equation' },
    { title: 'Apply', detail: 'Consolidate, dedup, conflict-resolve, and apply all edits to the .md' },
    { title: 'Build', detail: 'Regenerate .tex (pandoc) and .pdf (tectonic); fix any LaTeX errors' },
    { title: 'Verify', detail: 'Adversarially re-read changed sections + grep for residual stale markers; final fix pass' },
  ],
}

// ---------------------------------------------------------------------------
// Canonical ground-truth, embedded so every agent works from ONE source of
// truth. Derived from the gate-verified session docs (all on `main`, pushed):
//   THREE_REGIME_EXPECTATIONS_RESULT.md, ECB_REBASE_vs_AUSPAC_expectations_2026-06-09.md,
//   NEXT_REBUILD_PLAN.md, dynare/paper_numbers_manifest_2026-06-09.md,
//   dynare/paper_reframe_spec_2026-06-09.md.
// Production (REGIME=0 VAR-dl) is BYTE-IDENTICAL after the afternoon fixes
// (both regime-gated), so production IRFs/dims are UNCHANGED from the morning paper.
// ---------------------------------------------------------------------------
const GROUND_TRUTH = `
# AUSPAC PAPER-REFRESH — CANONICAL GROUND TRUTH (use these EXACTLY; never invent numbers)

## 0. WHAT CHANGED (the delta to encode into the paper)
The working paper (commit cf90d5f, this morning) already reflects: the path-B CURE, the s_gap re-spec
(beta_s_tot=0.0012), the trending-dl ECB-BASE rebuild, 264/65/488 dimensions, and the production VAR
monetary numbers. Those are CURRENT — do NOT change them.
The STALE part is the AFTERNOON work, which the paper does NOT yet reflect:
  (A) The full-MCE "intrinsically catastrophic / s_gap -99% / unusable / diagnostic-only" verdict is
      OVERTURNED. Full MCE is now bounded, determinate, gate-passing.
  (B) A NEW result: the model-consistent PAC (MCE-PAC, REGIME=2) produces genuine dampening.
  (C) A few leftover PRE-CURE numbers the morning pass missed (e.g. an O2 trough cited as -1.41%
      instead of -0.36%).
Production paths are BYTE-IDENTICAL after the afternoon fixes (both regime-gated), so all production
VAR (REGIME=0) IRFs, Table 7.2, dimensions, coefficients are UNCHANGED.

## 1. THE THREE EXPECTATION REGIMES (100bp eps_i monetary tightening) — NEW canonical table
| Regime | ECB-(RE)BASE analogue | yhat_au peak | s_gap peak | dln_c | BK / gate |
| VAR (REGIME=0, PRODUCTION) | Backward (VAR-based) | -0.36% @Q5 | -0.38% @Q2 | -0.53% @Q4 | backward, max|eig(T)|=1.0; check_bk_var PASS, full gate 10/10 |
| O2 (REGIME=1, rate/UIP/mortgage PVs demoted) | Backward + financial MCE -> Hybrid | -0.36% | -0.38% | -0.53% | n_exp=2=nsfwrd, max|eig|=1.0526; check_bk PASS |
| Full MCE (REGIME=1, all 5 PVs forward) | Full MCE | -0.37% | -2.51% | -0.55% | n_exp=5, max|eig|=1.087; check_bk PASS (NOW bounded) |
Real side (yhat_au, dln_c): VAR ~= O2 ~= full MCE (observationally close). Nominal/FX side: full MCE has a
larger but BOUNDED FX response (s_gap -2.51% vs -0.38%) from the forward UIP jumper pricing the full
expected rate-differential path; O2 differs from VAR only on inflation/wage via the surviving forward pv_u_gap.
full-MCE nfa_gdp +16% (reverts slowly).
This reproduces the ECB-(RE)BASE finding: "no obvious one-directional change when switching from backward
to forward expectations"; MCE does NOT amplify the monetary shock.

## 2. THE TWO FIXES THAT OVERTURNED THE CATASTROPHE (both regime-gated; production byte-identical)
- D2 — clean ECB one-period UIP jumper (the binding amplifier). The blow-up was the forward UIP present
  value pv_i_uip: an un-normalized cumulant of the policy-rate gap with loading 1/(1-beta_uip*lambda_i)
  ~= 1/(1-0.92*0.9576) ~= 8.4, feeding s_gap through a backward-inertial (rho_s=0.775) host with a
  commodity term and a GE feedback loop. Two edits (au_pac.mod:2415, :2419):
  (1) Normalize the jumper -> (1-beta_uip)*(i_au-ibar) + beta_uip*pv_i_uip(+1) — a discounted AVERAGE
      rate gap, loading 8.4 -> ~1.0.
  (2) Clean ECB UIP s_gap path for the forward regime (WP2965 Eq 10): no rho_s inertia, no commodity term
      (foreign exogenous; FX = pure forward rate differential). Production keeps both terms.
  Effect on full-MCE monetary s_gap: -99.10% -> -7.98% (normalize) -> -2.51% (clean path); nfa_gdp
  +822% -> +16%. (commit 6c2cf64)
- D1 — demote the real-rate Euler channel. Consumption carried a direct real-rate present-value term
  alpha_c_r * pv_r_lh_gap with alpha_c_r = -0.95 — exactly the "explicit and overly powerful
  real-interest-rate channel" ECB-(RE)BASE avoids. Demoting it to 0 (au_pac.mod:1099):
  full-MCE yhat_au -1.43% -> -0.37% (dln_c -3.38% -> -0.55%); production essentially unchanged
  (-0.3559% -> -0.3646%, ~0.01pp — the channel was nearly inert in the backward regime). (commit 320ec58)

## 3. ECB-(RE)BASE REFERENCE (the diagnostic source)
ECB-(RE)BASE = ECB WP 2965, Adjemian, Bokan, Darracq Pariès, Müller, Zimic (2024), "ECB-(RE)BASE:
Heterogeneity in expectation formation and macroeconomic dynamics". The model-consistent version of
ECB-BASE, by the same ECB-BASE/Dynare-PAC team. It runs full and hybrid MCE successfully — bounded, and
for the monetary shock DAMPENING (output trough shallower, consumption smoother; Figs 1, 3). Three
structural devices keep its present-value resolvent (I - beta*Phi)^-1 bounded:
  (A) the trend is pulled OUT of every PV sum; the resolvent acts only on stationary gaps (BGP gaps = 0);
  (B) NO explicit real-interest-rate Euler channel in spending -> "no forward guidance puzzle" -> MCE
      dampens rather than amplifies;
  (C) even "full MCE" keeps the term premium VAR-based and the foreign block exogenous.
AUSPAC's catastrophe came from violating (B) and (C); the D1/D2 fixes restore them.

## 4. THE NEW MCE-PAC (REGIME=2) DAMPENING RESULT (entirely new to the paper)
Background: in EVERY regime the 5 PAC ADJUSTMENT terms (pac_expectation_pac_*) are frozen-VAR (the Eq-26
"Z_t = h'*x_{t-1}" projection). ECB-(RE)BASE's monetary dampening comes mainly from making the PAC
adjustment itself model-consistent (Eq 27) — the unbuilt "Part C". AUSPAC has now BUILT it (Part A):
- New REGIME==2: the Eq-27 forward PAC recursion is HAND-ROLLED as an m=1 forward recursion behind
  REGIME==2 for all FIVE behavioral blocks (consumption, housing, VA-price, business-inv, employment):
  pac_expectation_pac_c = (1-b0_c)*beta_pac*pac_expectation_pac_c(+1) + b0_c*(c_hat - c_hat(-1))  (and likewise per block).
  Production REGIME 0/1 keep the frozen Eq-26 path, BYTE-IDENTICAL.
- Why hand-rolled: Dynare's native pac_expectation operator + pac_target_info (the exact Eq 27) CRASHES
  the Dynare 7.0 preprocessor on the monolith (an upstream optional<int> assertion bug), because the PAC
  targets load the trending potential-output accumulator ln_QN and are not yet clean I(1) components.
  The native path (= Path B, the trending-target "dl" upgrade) is DEFERRED; the m=1 hand-roll is what
  ships on main.
- RESULT (100bp eps_i, all bounded / BK-determinate n_exp=10==nfwd, max|eig|=2.55 [housing's legitimate
  jumper root; check_bk eig band widened to 3.0 for REGIME==2], gate PASS, production bit-identical,
  non-monetary bounded):
    REGIME=0 VAR (production):            yhat_au -0.36%, dln_c -0.53%
    REGIME=1 full MCE (no MCE-PAC):       yhat_au -0.37%, dln_c -0.55%
    REGIME=2 full MCE + MCE-PAC:          yhat_au -0.27%, dln_c -0.46%   <-- DAMPENS
  Per-block dampening (REGIME=1 frozen -> REGIME=2 MCE-PAC):
    yhat -0.37%->-0.27%, dln_c -0.55%->-0.46%, dln_ib -0.78%->-0.54%, dln_n -0.07%->-0.01%,
    dln_ih -7.08%->-5.63%.
  Interpretation: consumption (and every block) now LOOKS THROUGH the temporary shock, pulling yhat
  SHALLOWER than even VAR — the ECB Fig-3 dampening signature, the FIRST genuine MCE != VAR result in AUSPAC.
- Path B (native pac_target_info, exact Eq 27, expected ~50% bigger dampening with a genuine I(1) dd
  target) is DEFERRED, blocked by the upstream Dynare preprocessor bug. This is the bridge to the
  project's stated ultimate goal (the ECB-MC trending-target kind='dl' model).

## 5. HONEST LIMITATIONS / NUANCE (for §7.5/§7.6/§8.5)
- The catastrophe was NOT intrinsic to the PAC family — it was two specific divergences from
  ECB-(RE)BASE (the un-normalized UIP cumulant D2; the real-rate Euler channel D1).
- Demoting the financial PVs alone (D1/D2) makes full MCE NON-AMPLIFYING (~= VAR) but not dampening; the
  genuine dampening comes from the MCE-PAC (REGIME=2). AUSPAC's permanent-income proxy yh_ratio_hat is
  output-driven and reaches consumption only at weight kappa_inc=0.05, so the forward permanent-income
  channel is weak; the dampening that appears is from making the PAC ADJUSTMENT model-consistent, not
  from the financial PVs.
- full-MCE nfa_gdp +16% reverts only slowly (a residual of the trending-dl NFA accumulator, independent
  of the expectation fixes).
- Production model is UNCHANGED, so the 3-regime + MCE-PAC results sit ALONGSIDE the VAR-dl production
  paper; production stays VAR. (If the optional ECB unit permanent-income elasticity a_c_yh=0.10->0.419
  were adopted it would deepen the production response ~0.10pp and need a §4.7 refresh — it is NOT
  adopted; mention only as an available option if the paper already discusses it.)

## 6. PRODUCTION VAR NUMBERS (UNCHANGED — for cross-checking, do NOT alter these)
Dimensions: 264 endogenous, 65 shocks, 488 parameters (REGIME=0). Production purely backward,
max|eig(T)|=1.0, max|steady_state|=0, long-run money-neutral (lambda_hyst=0).
Table 7.2 / monetary headline (100bp eps_i): ln_Q -0.58% @~Q40 (Q200 -0.296, ->0 by ~Q1000), yhat_au
-0.36% @Q5, pi_au -0.001 %/q @Q8, piQ -0.002 %/q, pi_c -0.001 %/q, pi_w -0.002 %/q, dln_c -0.53%,
dln_ib -0.74%, dln_ih -7.10% @Q4, dln_n -0.083%, ln_N -0.59%, ln_ib_level -4.49% @Q12, ln_ih_level
-27.99% @Q8, s_gap -0.38% @Q2, i_10y +0.0008 %/q @Q2, i_au +0.25 %/q @Q1.
Non-monetary (production-grade, gate 10/10): govt 1pp (persistent ~+6.65% govt level/+1.6% GDP) yhat_au
+0.23% @Q1; commodity 10% ln_Q +4.00% @Q21, yhat_au +0.68% @Q13, pi_au +0.81 %/q @Q1, s_gap -5.41% @Q5,
dln_ib +35.5% @Q2; foreign demand 1pp ln_Q +0.42% @Q24, yhat_au -0.23% @Q5, s_gap -4.41% @Q7; cost-push
eps_pQ_nm 1pp piQ +0.69 %/q, pi_au +0.078 %/q, s_gap +1.05% @Q5; term premium 100bp i_10y +0.25 %/q,
s_gap -0.043% @Q14.
s_gap production equation (UNCHANGED): s_gap = rho_s*s_gap(-1) - alpha_s_uip*pv_i_uip
+ alpha_s_pi*(pi_au_gap - pi_us_gap) - beta_s_tot*pcom_gap + eps_s; rho_s=0.775, alpha_s_uip=0.15,
alpha_s_pi=0.05, beta_s_tot=0.0012.
Units convention (DO NOT re-introduce the old 100x error): rate/inflation vars (pi_*, piQ, i_*, i_gap)
are PERCENT PER QUARTER (%/q, x1); real-quantity vars (ln_Q, yhat_au, s_gap, ln_N, dln_*, ln_*_level)
are FRACTIONS reported x100 as %.

## 7. AUTHORITATIVE SOURCE DOCS (read for any detail not above)
- /Users/davidstephan/Documents/AUSPAC/THREE_REGIME_EXPECTATIONS_RESULT.md  (the result; §8 = MCE-PAC)
- /Users/davidstephan/Documents/AUSPAC/ECB_REBASE_vs_AUSPAC_expectations_2026-06-09.md  (ECB comparison)
- /Users/davidstephan/Documents/AUSPAC/NEXT_REBUILD_PLAN.md  (Path B deferred / future work)
- /Users/davidstephan/Documents/AUSPAC/dynare/paper_numbers_manifest_2026-06-09.md  (production numbers)
- /Users/davidstephan/Documents/AUSPAC/dynare/paper_reframe_spec_2026-06-09.md  (the cure reframe)
- Live model: /Users/davidstephan/Documents/AUSPAC/dynare/au_pac.mod  (REGIME switch, pv_i_uip, alpha_c_r)
`

const PAPER = '/Users/davidstephan/Documents/AUSPAC/dynare/AUSPAC_WORKING_PAPER.md'

// Schema: each auditor returns a list of surgical edits.
const EDIT_ITEM = {
  type: 'object',
  additionalProperties: false,
  properties: {
    mode: { type: 'string', enum: ['replace', 'insert_after'], description: 'replace: swap exact_old for proposed_new. insert_after: keep exact_old (the anchor) and place proposed_new immediately after it.' },
    exact_old: { type: 'string', description: 'For replace: the VERBATIM substring from the live .md to be replaced, copied character-for-character (incl. unicode minus "−", $...$ math, backticks). For insert_after: the verbatim unique anchor string after which to insert. MUST occur EXACTLY ONCE in the .md; keep it as short as possible while staying unique (prefer <200 chars).' },
    proposed_new: { type: 'string', description: 'The replacement text (replace) or the new text to insert (insert_after).' },
    reason: { type: 'string', description: 'One sentence: why this edit, citing the ground-truth fact it encodes.' },
    category: { type: 'string', enum: ['stale-number', 'overturned-claim', 'new-content', 'equation', 'dimension', 'consistency', 'other'] },
    confidence: { type: 'string', enum: ['high', 'medium', 'low'] },
  },
  required: ['mode', 'exact_old', 'proposed_new', 'reason', 'category', 'confidence'],
}
const AUDIT_SCHEMA = {
  type: 'object',
  additionalProperties: false,
  properties: {
    section: { type: 'string' },
    edits: { type: 'array', items: EDIT_ITEM },
    notes: { type: 'string', description: 'Anything notable: MCE claims you SKIPPED (owned by the MCE author), ambiguities, or text you judged already-correct.' },
  },
  required: ['section', 'edits', 'notes'],
}

const auditCommon = `
You are auditing ONE region of the AUSPAC working paper (markdown source of truth):
  ${PAPER}
against the canonical ground truth below. Your job: find EVERY stale number, table cell, equation,
coefficient, dimension, and factual claim in your region that disagrees with the ground truth, and
return surgical edits to fix them.

RULES:
- READ your assigned region of the .md first (use Read with offset/limit, or grep for your headings).
  Copy exact_old strings VERBATIM from what you read — character-for-character, including the unicode
  minus sign "−" (U+2212, used in the paper's tables/prose), "%/q" vs "%" units, $...$ math, and backticks.
- Each exact_old MUST occur EXACTLY ONCE in the whole .md. If a phrase repeats, extend it with
  surrounding context until unique. Prefer short uniques (<200 chars). You may grep to check uniqueness.
- Production VAR (REGIME=0) numbers, dimensions (264/65/488), Table 7.2, and the s_gap production
  equation are CURRENT — do NOT "fix" them unless they actually disagree with §6 of the ground truth.
- DO NOT touch the full-MCE / three-regime / "catastrophic"/"-99%"/"unusable"/"diagnostic-only" /
  O2-vs-VAR / MCE-PAC narrative — that entire thesis is owned by a separate MCE-narrative author. If you
  see such a claim in your region, note it in "notes" but DO NOT edit it (to avoid conflicts).
- Don't rewrite prose for style. Only fix things that are factually stale/wrong vs the ground truth.
- If your region is already fully correct, return an empty edits array and say so in notes.

${GROUND_TRUTH}
`

phase('Ground-truth')
// One agent verifies/augments the embedded ground truth against the live docs+model and flags any
// discrepancy (a guard against an error in the embedded constant). Cheap insurance.
const gt = await agent(
  `Verify the embedded GROUND TRUTH for the AUSPAC paper refresh against the live session docs and model.
Read these and confirm the key numbers/claims match; report ANY discrepancy you find (a wrong number,
a superseded claim, a missing fact) so downstream agents don't propagate an error:
- /Users/davidstephan/Documents/AUSPAC/THREE_REGIME_EXPECTATIONS_RESULT.md
- /Users/davidstephan/Documents/AUSPAC/ECB_REBASE_vs_AUSPAC_expectations_2026-06-09.md
- /Users/davidstephan/Documents/AUSPAC/NEXT_REBUILD_PLAN.md
- /Users/davidstephan/Documents/AUSPAC/dynare/paper_numbers_manifest_2026-06-09.md
Spot-check the live model for the two fixes: grep /Users/davidstephan/Documents/AUSPAC/dynare/au_pac.mod
around lines 1099 (alpha_c_r), 2415/2419 (pv_i_uip / s_gap), and the REGIME switch + REGIME==2 MCE-PAC
recursion. Also read /Users/davidstephan/Documents/AUSPAC/dynare/check_bk_report.txt and
check_bk_var_report.txt for the gate state.
Return: a concise list of CONFIRMED facts and any CORRECTIONS to the ground truth (with the corrected
value and source). If everything matches, say "GROUND TRUTH CONFIRMED, no corrections."

${GROUND_TRUTH}`,
  { label: 'verify-ground-truth', phase: 'Ground-truth' }
)
log('Ground-truth locked. Corrections (if any) will be honored by the MCE author + consolidator.')

phase('Audit')
const auditors = [
  { key: 'mce-narrative', phase: 'Audit', label: 'author:MCE-narrative', prompt: `
You are the MCE-NARRATIVE AUTHOR for the AUSPAC working-paper refresh. You OWN the entire
three-expectation-regime / full-MCE / O2 / MCE-PAC thesis across the WHOLE paper. This is the centerpiece
of the update. Source of truth (markdown): ${PAPER}.

THE THESIS REVERSAL you must encode (see ground truth below):
- The paper currently says full MCE is "intrinsically catastrophic" (s_gap ~-99%, "unusable", "retained
  only as a diagnostic", "no production-grade forward-looking configuration"). This is OVERTURNED.
- NEW: two ECB-(RE)BASE-diagnosed fixes — D1 (demote the alpha_c_r=-0.95 real-rate Euler channel) and
  D2 (clean one-period UIP jumper: normalize pv_i_uip loading 8.4->~1.0, drop rho_s/commodity on the
  forward path) — make full MCE BOUNDED, determinate, gate-passing: yhat_au -0.37%, s_gap -2.51%
  (NOT -99%), ~= VAR on the real side. The catastrophe was two specific divergences (violating ECB
  devices B and C), NOT intrinsic to the PAC family. This reproduces ECB-(RE)BASE's "no obvious
  one-directional change switching backward->forward".
- NEW result, not in the paper at all: the model-consistent PAC (MCE-PAC, REGIME=2) — the previously
  "unbuilt Part C" — now built (hand-rolled m=1, all 5 blocks) produces GENUINE dampening:
  yhat -0.37%->-0.27%, dln_c -0.55%->-0.46% (the ECB Fig-3 signature, the first genuine MCE!=VAR result).
  The exact native Eq-27 (Path B) is deferred (upstream Dynare preprocessor bug) -> future work toward
  the dl trending-target goal.
- Production STAYS VAR (byte-identical); the MCE/MCE-PAC results sit ALONGSIDE the production paper.

YOUR DELIVERABLES — surgical edits (replace / insert_after) covering EVERY MCE location:
  1. Abstract (the big para, ~L15): replace the "full MCE is determinate but intrinsically catastrophic
     ... retained only as a diagnostic" clause with the overturned, bounded result + a clause on the
     MCE-PAC dampening; keep the rest of the abstract (production VAR is the recognisable end-state) intact.
  2. §1 Introduction (~L29 and ~L131 the (i)/(ii)/(iii) facts): rewrite the catastrophe framing; FIX the
     stale O2 trough "-1.41%" -> "-0.36%" and s_gap "-0.39%"->"-0.38%"; reframe (i) as "full MCE is now
     bounded after two fixes", keep (ii) O2 real-side-redundant (still true: O2 ~= VAR on real side),
     (iii) production VAR is still the production default but no longer because forward configs are
     unusable — rather because production aligns with the ECB-BASE documented default and the MCE results
     sit alongside.
  3. Table 1.1 (~L40) and Table 2.1 (~L123-129, "Three expectation regimes"): change "full MCE
     (diagnostic only)" / "diagnostic only (catastrophic)" to the bounded/gate-passing status with the
     new numbers; add the REGIME=2 MCE-PAC row or note if it fits.
  4. §3 references to the regimes (where it says O2/full-MCE selected subset becomes jumpers) — update
     only if a claim is now false.
  5. §7.3 (the THREE-REGIME section, ~L2147-2206): this is the main rewrite. Replace the regime IRF table
     cells (Real GDP, output gap, consumption, s_gap, CPI) with the bounded full-MCE numbers; rewrite the
     three prose paragraphs ("Full MCE is intrinsically catastrophic", "O2 is sane but real-side-redundant"
     [keep, lightly update], "The verdict"). The new verdict: full MCE is achievable and bounded after the
     D1/D2 fixes (~= VAR on the real side, reproducing ECB-(RE)BASE), and making the PAC adjustment itself
     model-consistent (MCE-PAC, REGIME=2) delivers genuine dampening; production stays VAR. ADD a new
     paragraph (or short subsection) presenting the D1/D2 fixes and the MCE-PAC dampening table
     (VAR/MCE/MCE-PAC: yhat -0.36/-0.37/-0.27; dln_c -0.53/-0.55/-0.46) with the per-block dampening, the
     ECB-(RE)BASE Fig-3 connection, and Path B as deferred future work. Cite ECB WP 2965 (Adjemian, Bokan,
     Darracq Pariès, Müller, Zimic 2024).
  6. §7.5 (O2-vs-VAR nominal-side divergence): keep the result; ensure it doesn't say full MCE is unusable.
  7. §8 Conclusion (~L2221-2232): update the "rebuild's central choice is the expectation regime" passage
     — the regime comparison is still a finding, but the finding is now "full MCE is achievable/bounded
     and MCE-PAC dampens", not "MCE is catastrophic".
  8. §8.5 Open extensions / future work: ADD Path B (native pac_target_info / exact Eq 27 -> the dl
     trending-target model) as the next step; if the old text lists "MCE is catastrophic" as a limitation,
     remove/replace it.

STYLE: match the paper's existing register (formal, ECB-faithful, candid about limitations). Keep
sentences self-consistent — do not leave a surviving sentence that contradicts the new result. Where you
ADD a reference (ECB WP 2965), check whether it's already in the bibliography (grep the .md) and add it if
missing (as a small insert_after edit in the references list).

HOW TO WORK: Read each location in the .md FIRST (so your exact_old strings are verbatim, incl. the
unicode minus "−"). Keep exact_old short-but-unique (extend with context if a phrase repeats). For genuine
NEW content use mode "insert_after" with a unique anchor. Prefer several small surgical edits over one
giant multi-paragraph replace (giant exact_old strings are fragile).

${GROUND_TRUTH}` },

  { key: 'abstract-intro', phase: 'Audit', label: 'audit:abstract+§1', prompt: auditCommon + `
YOUR REGION: the Abstract and §1 Introduction and Table 1.1 (roughly the first ~540 lines of the .md, up
to "## 2. Bird's-Eye View"). NON-MCE staleness only (the MCE author owns the regime/MCE claims):
- dimensions (264/65/488), production monetary headline (-0.58%/-0.36%/-0.38%, %/q units), cure framing,
  perm-FX pass-through numbers (import 0.56, energy 0.80, export 0.68, VA 0.025, consumer 0.15),
  commodity 10% headline (s_gap -5.41%, etc.), beta_s_tot=0.0012. Fix anything that disagrees with §6.
  Flag (don't edit) any MCE/regime/catastrophe claim in your notes.` },

  { key: 'birdseye', phase: 'Audit', label: 'audit:§2', prompt: auditCommon + `
YOUR REGION: §2 Bird's-Eye View — §2.1 model structure, §2.2 expectation regimes (TABLE 2.1 is MCE-owned,
skip it), §2.3 key transmission channels, Table 2.2 (monetary transmission channels), Table 2.3
(permanent FX pass-through Q200). NON-MCE staleness: check the transmission-channel magnitudes and the
perm-FX table against §6 ground truth.` },

  { key: 'pac-framework', phase: 'Audit', label: 'audit:§3', prompt: auditCommon + `
YOUR REGION: §3 Expectation Formation, PAC Framework, Phase-L2 estimation (Tables 3.1-3.6). Check the PAC
microfoundations, E-SAT, var_model companion, and the iterative-OLS pipeline for stale claims. Note any
mention of "Part C not built" / pac_expectation regimes (the MCE author may update those) but you may fix
purely-factual estimation details (coefficients, R², N) that disagree with the committed results.` },

  { key: 'model-spec', phase: 'Audit', label: 'audit:§4', prompt: auditCommon + `
YOUR REGION: §4 Model Specification (§4.1 notation through §4.13 AU adaptations). Focus on EQUATIONS and
COEFFICIENTS: the supply block / CES (sigma_nm=0.545), VA-price, wages/employment, consumption, business
& housing investment, trade, DEFLATORS (§4.9 two-step ECMs), FINANCIAL (§4.10), and the s_gap /
currency-commodity equation (§4.11). Verify the s_gap equation matches §6 EXACTLY (rho_s=0.775,
alpha_s_uip=0.15, alpha_s_pi=0.05, beta_s_tot=0.0012) and the pv_i_uip ~8.4 loading description is the
PRODUCTION form. Note (don't edit) any regime/MCE claim.` },

  { key: 'crossblock', phase: 'Audit', label: 'audit:§5', prompt: auditCommon + `
YOUR REGION: §5 Cross-block findings (§5.1-§5.6 — ECM speeds, wp1044 validation, BI rejection, ERPT, the
commodity->domestic-demand transmission, implications for IRFs). Check the IRF-implication bullets and the
"moderate/central-of-suite" framing against §6. Flag (don't edit) MCE claims.` },

  { key: 'estimation', phase: 'Audit', label: 'audit:§6', prompt: auditCommon + `
YOUR REGION: §6 Estimation (§6.1 data through §6.9 forecast eval). Check coefficient tables, sample
spans/N, the four FR-BDF two-step ECMs, mining supply block, trade SA-fix coefficients (b1_x=0.092,
b1_m_ne=0.185), commodity-currency (beta_s_tot OLS 0.0624 rescaled to 0.0012), against the committed
results / ground truth. Don't re-derive — just catch stale values.` },

  { key: 'props-nonmce', phase: 'Audit', label: 'audit:§7(non-MCE)', prompt: auditCommon + `
YOUR REGION: §7 Model Properties EXCEPT §7.3 (which is MCE-owned). Specifically §7.1 (steady state/great
ratios/BGP), §7.2 (monetary transmission — the headline production numbers + RBA suite comparison), §7.4
(permanent FX pass-through), §7.6 (disclosed divergences from ECB-BASE), §7.7 (summary). Verify ALL
production numbers against §6 (monetary -0.58%/-0.36%/-0.38%/%/q units; non-monetary gate 10/10; commodity
+4.00%/-5.41%; etc.) and the RBA-suite "central, not upper-end" framing. SKIP §7.3 and any MCE/regime
prose (note it).` },

  { key: 'au-specific', phase: 'Audit', label: 'audit:§9', prompt: auditCommon + `
YOUR REGION: §9 Australia-Specific Features (§9.1 variable-rate transmission, §9.2 ERPT/deflator, §9.3
commodity/commodity-currency, §9.4 endogenous monetary policy, §9.5 US foreign bloc). Check magnitudes and
the commodity-currency / ERPT claims against §6. Flag MCE claims.` },

  { key: 'appendices', phase: 'Audit', label: 'audit:appendices', prompt: auditCommon + `
YOUR REGION: Appendices A-G (complete variable list / counts, shock list, growth- & money-neutrality
proofs incl. the neutrality IRF table, identification analysis, BI PAC-rejection study). CRITICAL: verify
the variable/shock/parameter COUNTS sum to 264/65/488 and the money-neutrality table cells match the
production Table 7.2 (the morning final_cleanup updated these; confirm they're consistent). Flag MCE
claims. Note: the variable/shock subsection counts (e.g. "13 vars", "8 shocks") should still sum
correctly — if the afternoon REGIME=2 added declared variables, the PRODUCTION count the paper cites is
still 264 (REGIME=0); do not change counts unless they are internally inconsistent.` },
]

const auditResults = await parallel(auditors.map(a => () =>
  agent(a.prompt, { label: a.label, phase: a.phase, schema: AUDIT_SCHEMA }).then(r => ({ key: a.key, r }))
))
const audits = auditResults.filter(Boolean)
const totalEdits = audits.reduce((n, x) => n + ((x.r && x.r.edits) ? x.r.edits.length : 0), 0)
log(`Audit complete: ${audits.length}/${auditors.length} auditors returned, ${totalEdits} proposed edits.`)

phase('Apply')
const APPLY_SCHEMA = {
  type: 'object',
  additionalProperties: false,
  properties: {
    applied: { type: 'number' },
    missed: { type: 'array', items: { type: 'string' }, description: 'edits whose exact_old was not found / not unique, with a short note each' },
    conflicts_resolved: { type: 'array', items: { type: 'string' } },
    diff_stat: { type: 'string', description: 'output of git diff --stat for the paper md' },
    summary: { type: 'string' },
  },
  required: ['applied', 'missed', 'conflicts_resolved', 'diff_stat', 'summary'],
}
const applyReport = await agent(
  `You are the CONSOLIDATE + APPLY agent for the AUSPAC paper refresh. You receive proposed edits from a
MCE-narrative author and 9 section auditors. Consolidate them and apply them to the markdown source:
  ${PAPER}

GROUND-TRUTH VERIFICATION NOTE from the ground-truth agent (honor any correction it found):
${typeof gt === 'string' ? gt : JSON.stringify(gt)}

ALL PROPOSED EDITS (JSON, grouped by auditor key):
${JSON.stringify(audits, null, 1)}

STEPS:
1. SAFETY: cp the paper to ${PAPER}.bak first. The pre-edit state is committed (git cf90d5f) and
   recoverable. Do NOT git commit.
2. Read the live .md as needed. Build ONE consolidated, de-duplicated edit list:
   - Drop exact duplicates (same exact_old).
   - CONFLICT RULE: if a section auditor and the MCE author target overlapping text, the MCE author's
     edit WINS (the MCE thesis is authoritative); drop the conflicting auditor edit and record it in
     conflicts_resolved.
   - For each "replace" edit, verify exact_old occurs EXACTLY ONCE in the live .md (grep -F / count). If
     0 times: try to repair (the agent may have mis-copied a unicode minus "−" vs "-", a "%/q" vs "%", or
     whitespace) by reading the intended location; if still not found, put it in "missed". If >1 time:
     extend exact_old with surrounding context to make it unique, then apply.
   - For "insert_after" edits, implement as a single replace of the anchor with anchor+proposed_new.
3. Apply via a Python script (longest exact_old first to avoid substring clobbering), writing the file in
   place (like the repo's existing apply_paper_edits.py pattern), OR via the Edit tool for a handful.
   Prefer the Python approach for >15 edits; report applied/missed/ambiguous.
4. Do a SECOND pass on any "missed" edits: read the intended location, reconstruct the correct exact_old,
   and apply with the Edit tool. Only leave in "missed" what genuinely cannot be located.
5. INTERNAL CONSISTENCY: after applying, grep the .md for residual PRE-fix markers and fix any obvious
   stragglers the auditors missed: "−99", "-99", "catastrophic", "unusable", "diagnostic only",
   "intrinsically", "−1.41", "-1.41" (stale O2), "−4.1\\%" (stale MCE GDP) — BUT only where they are the
   OLD claim; some may legitimately survive (e.g. describing the PRE-fix state historically). Use judgment;
   if unsure, leave it and note it.
6. Run: cd /Users/davidstephan/Documents/AUSPAC && git --no-pager diff --stat -- dynare/AUSPAC_WORKING_PAPER.md
   and return its output in diff_stat.
Return the APPLY report. Do NOT build the PDF (a later phase does that). Do NOT commit.`,
  { label: 'consolidate+apply', phase: 'Apply', schema: APPLY_SCHEMA }
)
log(`Applied ${applyReport.applied} edits; ${applyReport.missed.length} missed; ${applyReport.conflicts_resolved.length} conflicts resolved.`)

phase('Build')
const BUILD_SCHEMA = {
  type: 'object',
  additionalProperties: false,
  properties: {
    tex_ok: { type: 'boolean' },
    pdf_ok: { type: 'boolean' },
    pdf_bytes: { type: 'number' },
    fixes_made: { type: 'array', items: { type: 'string' } },
    errors: { type: 'string' },
    summary: { type: 'string' },
  },
  required: ['tex_ok', 'pdf_ok', 'pdf_bytes', 'fixes_made', 'errors', 'summary'],
}
const buildReport = await agent(
  `You are the BUILD agent for the AUSPAC paper. The markdown ${PAPER} has just been edited. Regenerate the
.tex and .pdf and confirm a clean build.

COMMANDS (run from /Users/davidstephan/Documents/AUSPAC/dynare):
  pandoc AUSPAC_WORKING_PAPER.md -o AUSPAC_WORKING_PAPER.tex --standalone --mathjax --include-in-header=paper_header.tex
  tectonic AUSPAC_WORKING_PAPER.tex

REQUIREMENTS:
- The figure paper_artifacts/irf_eps_i_v3.png is referenced and already current (production IRFs are
  byte-identical) — do NOT regenerate charts.
- If pandoc or tectonic ERRORS (e.g. a newly-introduced unescaped LaTeX special char, a broken $...$ math
  span, an unbalanced brace, or a malformed markdown table from the edits), locate the offending text in
  the .md, FIX it in the .md (minimally — preserve meaning/numbers), and rebuild. Repeat until both
  pandoc and tectonic succeed. Record each fix in fixes_made.
- tectonic warnings (overfull boxes, font substitutions) are OK; only hard errors block.
- Confirm AUSPAC_WORKING_PAPER.pdf was freshly written (check its byte size with ls -la) and report
  pdf_bytes.
Return the BUILD report.`,
  { label: 'build:pandoc+tectonic', phase: 'Build', schema: BUILD_SCHEMA }
)
log(`Build: tex ${buildReport.tex_ok ? 'OK' : 'FAIL'}, pdf ${buildReport.pdf_ok ? 'OK' : 'FAIL'} (${buildReport.pdf_bytes} bytes).`)

phase('Verify')
const VERIFY_SCHEMA = {
  type: 'object',
  additionalProperties: false,
  properties: {
    verdict: { type: 'string', enum: ['clean', 'issues-found'] },
    residual_stale: { type: 'array', items: { type: 'string' }, description: 'remaining stale numbers/claims, each with location' },
    inconsistencies: { type: 'array', items: { type: 'string' }, description: 'internal contradictions or cross-section number mismatches' },
    confirmed: { type: 'array', items: { type: 'string' }, description: 'key facts confirmed correct' },
  },
  required: ['verdict', 'residual_stale', 'inconsistencies', 'confirmed'],
}
const verifiers = await parallel([
  () => agent(
    `ADVERSARIAL REVIEW of the refreshed AUSPAC paper ${PAPER}. Read the MCE/three-regime/MCE-PAC sections
that were just rewritten: the Abstract, §1 (incl. the (i)/(ii)/(iii) facts), Table 1.1, §2.2/Table 2.1,
§7.3, §7.5, §8 conclusion, §8.5 future work. Check, against the ground truth:
 (a) every MCE number matches (full MCE yhat -0.37%, s_gap -2.51%; MCE-PAC yhat -0.27%, dln_c -0.46%; the
     per-block dampening; D1/D2 effects);
 (b) NO surviving sentence still calls full MCE "catastrophic / -99% / unusable / diagnostic-only", and no
     surviving sentence contradicts the new bounded result;
 (c) the new MCE-PAC content is internally consistent and the ECB WP 2965 citation is present;
 (d) production stays VAR and the MCE results are framed as sitting alongside it.
Report residual_stale, inconsistencies, and confirmed facts.

${GROUND_TRUTH}`,
    { label: 'verify:MCE-narrative', phase: 'Verify', schema: VERIFY_SCHEMA }
  ),
  () => agent(
    `RESIDUAL-STALE SWEEP of the refreshed AUSPAC paper ${PAPER}. Grep the WHOLE .md for stale markers and
judge each hit (some may legitimately survive as a historical description of the PRE-fix state — use
judgment, and when a hit is the OLD live claim, report it):
  grep -nE "−99|-99|catastroph|unusable|diagnostic only|intrinsically|−1\\.41|-1\\.41|−4\\.1\\\\%|−0\\.99|−2\\.35|−1\\.40" the md
Also CROSS-SECTION consistency: confirm the dimensions (264/65/488) appear consistently; the production
monetary headline (-0.58%/-0.36%/-0.38%) is consistent across abstract/§2/§7.2; the s_gap equation
coefficients are consistent wherever stated; and the §7.3 regime table agrees with the abstract/§1
summary of the regimes. Report residual_stale, inconsistencies, confirmed.

${GROUND_TRUTH}`,
    { label: 'verify:residual-sweep', phase: 'Verify', schema: VERIFY_SCHEMA }
  ),
]).then(rs => rs.filter(Boolean))

const allResidual = verifiers.flatMap(v => [...(v.residual_stale || []), ...(v.inconsistencies || [])])
let fixReport = null
if (allResidual.length > 0) {
  log(`Verify found ${allResidual.length} residual issue(s); running a fix pass + rebuild.`)
  fixReport = await agent(
    `FINAL FIX PASS for the AUSPAC paper ${PAPER}. The verifiers flagged these residual issues — fix each in
the .md (only genuine stale claims/numbers; leave legitimate historical descriptions of the pre-fix state).
Use the ground truth for correct values. Then REBUILD: rerun the pandoc + tectonic commands (from
/Users/davidstephan/Documents/AUSPAC/dynare) and confirm a clean build.

ISSUES:
${JSON.stringify(allResidual, null, 1)}

${GROUND_TRUTH}

Report what you fixed and whether the rebuild succeeded.`,
    { label: 'verify:fix+rebuild', phase: 'Verify' }
  )
}

return {
  done: true,
  audits: audits.map(a => ({ key: a.key, edits: a.r ? a.r.edits.length : 0, notes: a.r ? a.r.notes : null })),
  apply: applyReport,
  build: buildReport,
  verify: verifiers,
  finalFix: fixReport,
}
