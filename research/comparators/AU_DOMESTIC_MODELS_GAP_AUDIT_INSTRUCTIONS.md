# AU Domestic-Models Gap Audit — RUN INSTRUCTIONS

> **How to launch (new session):** open a session in `/Users/davidstephan/Documents/AUSPAC` and say:
> *"Execute the gap audit per `research/comparators/AU_DOMESTIC_MODELS_GAP_AUDIT_INSTRUCTIONS.md`."*
>
> **Reasoning level doesn't matter — any works** (higher = more thorough). The only gate is *multi-agent orchestration*, and only for the FULL run:
> - **Full orchestrated run (~20–30-agent Workflow, §8):** needs the multi-agent opt-in — either turn **ultracode ON**, *or* add "**use a workflow** to run it" to the launch prompt (asking for orchestration opts in too; no ultracode required).
> - **Targeted/lighter run (verify the §7 priors with a handful of subagents):** needs **nothing special** — the Agent tool works at any reasoning, no ultracode; also fine solo.
>
> Rationale + a preliminary inventory are in the companion `research/comparators/AU_DOMESTIC_MODELS_GAP_AUDIT_SCOPING_2026-06-23.md`.

## 0. Objective
Produce **`research/AU_DOMESTIC_MODELS_GAP_AUDIT_<YYYY-MM-DD>.md`** — a ranked, adversarially-verified inventory of what AUSPAC is **MISSING / has only PARTIALLY / has deliberately REJECTED / EXCEEDS** versus the Australian domestic peer models (**MARTIN, RBA-DSGE**). Mirror the structure and rigour of the existing European-reference audit **`research/comparators/REFERENCE_MODELS_GAP_AUDIT_2026-06-15.md`** (read it first as the template — same verdict taxonomy, same "genuine gap vs partial vs rejected vs exceeds" discipline).

This is the AU counterpart to that audit, which covered **only** the European refs (ECB-BASE/MC/(RE)BASE, FR-BDF). The AU peers are the most structurally analogous models (small open commodity economy, floating AUD, inflation-targeting RBA) and have never been audited.

---

## 1. ★★ CRITICAL GROUNDING — AUSPAC's CURRENT state (READ FIRST; do NOT re-flag these)
The #1 failure mode is re-discovering already-closed gaps. Verify every candidate against the **current** `dynare/au_pac.mod` (HEAD `f1b51e0` or later). Sources of truth: `research/MODEL_HISTORY_AND_FINDINGS.md`, `research/comparators/REFERENCE_MODELS_GAP_AUDIT_2026-06-15.md` (§4 considered-rejected, §5 exceeds), `research/blocks/financial/TERM_STRUCTURE_BELIEF_REVERSAL_2026-06-23.md`, `research/blocks/trade_fx/TOT_INCOME_CHANNEL_SCOPING_2026-06-23.md`, and `~/.claude/projects/-Users-davidstephan-Documents-AUSPAC/memory/MEMORY.md`.

**Already CLOSED (the W1–W9 work + later — do NOT report as gaps):**
- Business-investment financing cost: `rKB_hat ← uc_k_gap` (full WACC, not just the policy rate).
- Trend-NAIRU (`u_star_gap`, `nairu_rep`, `u_star_ss=4.5`), labour-force participation (`lfp_gap`, discouraged-worker feedback), hours (`lambda_h`, `rho_hstar`).
- Endogenous inflation anchor: `pibar_au` blends realized inflation (`omega_pibar·pi_au(-1)`).
- Term premium: cyclical (`beta1_tp·yhat_au(-1)`) + foreign/US spillover (`beta2_tp·ustp_gap`).
- Income-source MPC split: separate labour (`b_HtM`), transfer (`b_HtM_tr`), property (`b_HtM_pr`) legs.
- Revenue-side automatic stabiliser (`alpha_tau=0.05`); wage-level EC (`lambda_rw`).
- Operational layer (OPS=1): Kalman calib_smoother inversion + shock_decomposition (REGIME=0).
- **Belief/term-structure (Fix-C, 2026-06-23):** the belief policy rate is a **monotone AR(1) at ρ=0.85** (`a1_i=0.85`; the `lambda_i_belief=0.1` detune is RETIRED/unused). Operational design = FR-BDF/ECB-BASE: **VAR (REGIME=0) is production/forecasting**, **HYBRID (2) / MCE (1) are IRF & scenario options**. So forward financial markets (UIP FX, EH bond) ARE available — expectations are aligned.
- **ToT income channel (Option A, 2026-06-23):** `prop_H_real_gap` loads the commodity windfall (`alpha_prop_com·(pcom_gap(-1)/100)`, =0.01) → household property income → consumption. (Small — AU foreign-ownership mute.)

**Deliberately GATED (architecture/BK — flag scope + go-live prerequisites, NOT as oversights):**
- **Live fiscal / government budget**: report-only. `kappa_debt=0.05` debt-rule scaffold exists, but no live debt accumulator → multiplier feedback (live debt = I(1) stock the gap model can't host). *This is the most likely genuine PEER-B gap — see §9 F1.* [superseded]
- **Live current-account / NFA closure**: `kappa_nfa=0.00`; full machinery (`tb_gap`/`nfa_gdp`/`gni_gap`/`inc_out_gap`) built but report-only (I(2)-boundary).

**Deliberately REJECTED on AU data (would be UNFAITHFUL to add — do NOT report as gaps):**
- Financial-wealth→consumption (super-dominated, wrong-signed). Sovereign/country-risk premium (AAA, floating AUD, wrong-signed). Hysteresis (`lambda_hyst=0`, wrong-signed, breaks neutrality). Direct ToT→consumption (`lambda_toti=0`, drifts the level — the *income* route via `prop_H` is the live form). Behavioural Okun (implausible multiplier → identity + belief-VAR).

**Where AUSPAC EXCEEDS the AU peers (document as strengths, not gaps):**
- Industry/sector disaggregation (mining / non-mining-market / non-market / agriculture / dwellings) + I-O VA bridge + GDP=ΣVA. Commodity-content trade splits, mining time-to-build, capital-augmenting mining TFP, resource-fiscal CIT/royalty satellite, foreign-ownership GNI wedge (`inc_out_gap`, `phi_fo=0.70`). Three switchable expectation regimes.

---

## 2. Reference models + source files
| model | PDF | text extract | mine for |
|---|---|---|---|
| **MARTIN** (RBA, Ballantyne et al 2020) | `references/RBA_mon_transmission.pdf` (+ MARTIN content in `peerb.pdf`) | — | unemployment-centric core; policy rule (inflation gap + **U−NAIRU gap** + squared Δcash-rate); wage spiral on U; household debt/DSR; house prices; forward bond yields |
| **PEER-B** (Treasury 2021) | `references/peerb.pdf` | `.scratch_refs/peerb.txt` | **live govt budget** `G+(r−g)B=T^K+T^C+T^N` + debt rule (`B*`); detailed tax/transfer; Ricardian-non-equivalent tax cuts; A-M consumption w/ net-wealth-to-income target; Tobin-Q investment |
| **RBA-DSGE** (Rees-Smith-Hall RDP 2015-07) | `references/rba-dsge.pdf`, `references/dsge-aus.pdf` | `.scratch_refs/rba_dsge.txt` | micro-founded traded/non-traded/resource/imports multi-sector; optimising HH+firms; nominal rigidities; foreign Taylor rule |
| *(adjacent)* PEER-A / DSGE-AUS | `references/PEER-A Doc - Equation Listing EV.docx`, `references/dsge-aus-smaller.pdf` | `.scratch_refs/peera_equations.txt`, `peera_database.txt` | opportunistic cross-checks only |

AUSPAC model: `dynare/au_pac.mod` (HEAD f1b51e0). Verify steady-state/IRFs with `dynare/gate_all_regimes.sh` if testing.

---

## 3. Verdict taxonomy + scoring (per candidate)
- **Verdict:** `genuine-gap` / `partial-present` (mechanism exists, maybe equivalent) / `already-present` / `considered-rejected` (AU-data or BK) / `AUSPAC-exceeds`.
- **Materiality:** HIGH / MED / LOW (economic + AU relevance).
- **Breadth:** how many of the 3 AU models carry the feature.
- **Recommendation:** `CONSIDER` (with a one-line how) / `SKIP` (with why).
- Every `genuine-gap`/`partial` claim must cite the AUSPAC line(s) it checked (e.g. `au_pac.mod:NNNN`) and the source-model equation.

## 4. Dimensions (audit lenses)
Households/consumption · Business investment · Housing investment + household debt · **Labour-market & unemployment-centric core** · Prices/inflation & expectations anchor · **Monetary policy rule** (unemployment vs output; Δi smoothing) · Term structure / FX / credit spreads · **Fiscal / government budget** · External / ToT / commodity / GNI · Sectoral/supply split (traded-non-traded vs industry) · Demographics / participation / productivity trends · Operational tooling (conditional forecasting / scenario / fiscal projection).

## 5. Method & verification discipline
1. **Inventory** each AU model's features/equations per dimension.
2. **Gap-find** per dimension: compare the AU-model feature to AUSPAC, list candidates with a first-pass verdict.
3. **Adversarially verify** each candidate against the CURRENT `au_pac.mod` + the §1 grounding + `MODEL_HISTORY` — *try to refute the gap* (is it actually present / rejected / exceeded?). Default to `already-present`/`considered-rejected` unless the absence is confirmed in the file.
4. **Spot-check** the top 3 highest-materiality `genuine-gap` claims line-by-line against the model file.
5. **Synthesize** into the deliverable, ranked by materiality × breadth.

## 6. Deliverable structure (mirror `REFERENCE_MODELS_GAP_AUDIT_2026-06-15.md`)
1. Executive summary (one-line takeaway + the 3–5 highest-value items). 2. Genuine gaps, ranked. 3. Partial / could-strengthen. 4. Considered & deliberately not done (so nothing looks overlooked). 5. Where AUSPAC exceeds the AU peers. 6. Prioritised next-steps shortlist. Header: note the method + agent count + that claims were verified against `au_pac.mod` HEAD.

---

## 7. Candidate-gap PRIORS (verify these — and actively hunt for NEW ones)
From the scoping pass; treat as hypotheses to confirm/refute, not findings:
- **F1 — live fiscal/government budget (PEER-B), HIGH, gated.** Budget constraint, tax instruments (`T^K/T^C/T^N`), debt-stabilising rule (`B*`), Ricardian-non-equivalence. AUSPAC report-only. Confirm scope + BK go-live prerequisites (Stage 3.3).
- **M1 — policy rule on the unemployment gap + Δi smoothing (MARTIN eq 16), MED.** AUSPAC Taylor uses the OUTPUT gap. Related via Okun; assess whether routing off `u_gap` (a NAIRU now exists) changes transmission. Ties into the Fix-C belief-rate work.
- **C1 — net-wealth-to-income LR consumption target (PEER-B A-M), MED, partial.** AUSPAC has `c_hat` (permanent income) + housing wealth + property income; check whether the explicit wealth/income LR object is missing.
- Plus: MARTIN housing/mortgage-debt depth; PEER-B population×productivity×participation trend spine; RBA-DSGE traded/non-traded production margin. **The expected yield is FOCUSED** (AUSPAC already matches the European refs + exceeds on industries) — so weight effort toward fiscal, the unemployment core, and consumption-wealth; don't expect a broad gap list.

---

## 8. Orchestration (Workflow) — recommended fan-out
Pipeline: **gap-find (per dimension, parallel) → adversarial-verify (per candidate) → synthesize.** Skeleton to adapt to the live Workflow API:

```javascript
export const meta = {
  name: 'au-models-gap-audit',
  description: 'Gap audit of AUSPAC vs MARTIN/RBA-DSGE; ranked verified deliverable',
  phases: [{title:'GapFind'},{title:'Verify'},{title:'Synthesize'}],
}
const GROUNDING = `<<paste §1 CRITICAL GROUNDING here verbatim — every agent must have it>>`;
const SRC = `<<paste §2 source-file table>>`;
const DIMS = ['households-consumption','business-investment','housing-and-household-debt',
  'labour-unemployment-core','prices-inflation-anchor','monetary-policy-rule',
  'term-structure-fx-credit','fiscal-government-budget','external-tot-commodity-gni',
  'sectoral-supply-split','demographics-participation-trends','operational-tooling'];
const CAND = {type:'object',additionalProperties:false,required:['candidates'],properties:{candidates:{type:'array',items:{
  type:'object',additionalProperties:false,
  required:['feature','source_model','source_eq','auspac_lines','first_verdict','materiality','recommendation'],
  properties:{feature:{type:'string'},source_model:{type:'string'},source_eq:{type:'string'},
    auspac_lines:{type:'string'},first_verdict:{type:'string'},materiality:{type:'string'},
    breadth:{type:'string'},recommendation:{type:'string'},note:{type:'string'}}}}}};
const VERD = {type:'object',additionalProperties:false,required:['feature','final_verdict','evidence','materiality','recommendation'],
  properties:{feature:{type:'string'},final_verdict:{type:'string'},evidence:{type:'string'},
    materiality:{type:'string'},breadth:{type:'string'},recommendation:{type:'string'}}};

phase('GapFind');
const found = await parallel(DIMS.map(d => () =>
  agent(`Gap-find dimension "${d}". Read the relevant parts of MARTIN/RBA-DSGE (${SRC}) and compare to AUSPAC dynare/au_pac.mod. List AU-model features AUSPAC may LACK. GROUNDING (do NOT flag already-closed/rejected/exceeded items):\n${GROUNDING}`,
    {label:`find:${d}`, phase:'GapFind', schema:CAND, effort:'high'})));
const cands = found.filter(Boolean).flatMap(r=>r.candidates)
  .filter(c=>/genuine|partial/i.test(c.first_verdict));   // verify only plausible gaps

phase('Verify');
const verified = await parallel(cands.map(c => () =>
  agent(`Adversarially VERIFY this candidate gap against the CURRENT dynare/au_pac.mod (grep the named lines/params) + research/MODEL_HISTORY_AND_FINDINGS.md. Try to REFUTE it — is it actually present, rejected on AU data, gated, or exceeded? Default to already-present/considered-rejected unless absence is confirmed in the file.\nCANDIDATE: ${JSON.stringify(c)}\nGROUNDING:\n${GROUNDING}`,
    {label:`verify:${c.feature}`.slice(0,60), phase:'Verify', schema:VERD, effort:'high'})));

phase('Synthesize');
const audit = await agent(`Write research/AU_DOMESTIC_MODELS_GAP_AUDIT_<date>.md mirroring research/comparators/REFERENCE_MODELS_GAP_AUDIT_2026-06-15.md (exec summary; genuine gaps ranked by materiality×breadth; partial/could-strengthen; considered-rejected; where AUSPAC exceeds; prioritised shortlist). Use ONLY verified findings; cite au_pac.mod lines.\nVERIFIED:\n${JSON.stringify(verified.filter(Boolean),null,2)}`,
  {label:'synthesize', phase:'Synthesize', effort:'high'});
return audit;
```

**Lighter alternative (no full orchestration):** verify just the §7 priors (F1 fiscal, M1 policy rule, C1 wealth/income target, + housing-debt) with ~4 agents → short deliverable. Given the focused yield this captures most of the real findings cheaply.

## 9. Acceptance
- Deliverable written to `research/AU_DOMESTIC_MODELS_GAP_AUDIT_<date>.md`, mirroring the European audit's structure.
- Every genuine/partial gap cites the AUSPAC line(s) checked + the source-model equation.
- No already-closed (§1) item appears as a gap. Gated/rejected items appear only in §4 (considered) with the reason.
- Top-3 high-materiality gaps spot-checked line-by-line.
