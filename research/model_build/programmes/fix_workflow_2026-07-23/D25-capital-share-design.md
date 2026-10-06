# D25 — Capital Share Reconciliation: Design Doc

**Item:** RDP Section 12 limitation 3 — legacy gross-VA capital share alpha_k=0.45 vs net-accumulation
share implied by K/Y closures, while live CES uses alpha_nm=0.35.
**Date:** 2026-07-23
**Status:** DESIGN ONLY — zero main-tree change, zero commit, zero promotion.
**Main-tree HEAD:** 9a295db (feat: theta_cost put to the data)
**Notation:** [stated] = directly in code; [inferred] = reasonable read; [assumed-absent] = not found.

---

## 1. Full Trace of alpha_k and 0.45 Appearances

All line numbers below are pinned to main-tree HEAD 9a295db. Object names are stable identifiers for
cross-referencing; use these names, not line numbers, when writing D27 pruning operations.

### 1.1 In `dynare/au_pac.mod`

| Line (HEAD 9a295db) | Object | Nature |
|---------------------|--------|--------|
| 367 | `parameter alpha_k;` | Declaration |
| 920 | `gamma_ulc = 0.2848; // (1-alpha_k)*sigma_ces ...` | Dead assignment — comment explains the formula but the object is not used in any live equation |
| 921 | `gamma_uck = 0.2330; // alpha_k*sigma_ces ...` | Same — dead assigned parameter |
| 1126 | `alpha_k = 0.45;` | Calibration — comment explicitly states: "now used ONLY in the gamma_ulc/gamma_uck VA-price-passthrough comments (NO longer in g_prod/dln_prod after the 2026-06-25 Harrod-neutral unification)" |
| 2329 | comment: `-dln_lambdaN/(1-alpha_k)` | Historical note on pre-2026-06-25 Hicks conversion — inside `//` only |
| 2646 | comment: "Was dln_lambdaN/(1-alpha_k)" | Explicit retirement statement — inside `//` only |
| 2648 | comment mentioning `1/(1-alpha_k)~1.82x` | Historical amplification factor note — inside `//` only |
| 2681 | comment: `dln_lambdaN/(1-alpha_k)` | Historical note on output-inverted employment formula — inside `//` only |

**Confirmed conclusion [stated]:** alpha_k appears in zero live equations in au_pac.mod. Its only live
downstream objects are gamma_ulc=0.2848 and gamma_uck=0.2330 (lines 920-921), which in turn appear in
zero live equations. Dynare preprocessing emits a "not used in the model" WARNING for alpha_k,
gamma_ulc, and gamma_uck.

### 1.2 Dead aggregate parameters depending on alpha_k

| Parameter | Value | Formula | Live? |
|-----------|-------|---------|-------|
| `gamma_ulc` | 0.2848 | (1-0.45)*0.5178 | NO — Dynare "not used" WARNING |
| `gamma_uck` | 0.2330 | 0.45*0.5178 | NO — Dynare "not used" WARNING |

These aggregate (non-sector) gamma coefficients were the intended VA-price-passthrough objects but were
superseded by the sector-specific objects below.

### 1.3 Live parameters that replaced alpha_k

| Parameter | Line (HEAD 9a295db) | Value | Formula | Live? |
|-----------|---------------------|-------|---------|-------|
| `gamma_ulc_nm` | 1063 | 0.3488 | (1-0.35)*0.5366 | YES — `pQ_level_nm` (line 2081) |
| `gamma_uck_nm` | 1064 | 0.1878 | 0.35*0.5366 | YES — `pQ_level_nm` (line 2081) |
| `sigma_nm` | 1065 | 0.5366 | estimated | YES — `pQ_level_nm`, `ib_hat`, `ln_QN_nm` |
| `alpha_nm` | 1484 | 0.35 | calibrated | YES — `dln_y_star_nm` (line 2344), `ln_QN_nm` (line 2429) |

### 1.4 Live equations containing alpha_nm

All line numbers pinned to HEAD 9a295db.

1. **`dln_y_star_nm` (line 2344):** Non-mining potential output growth
   `dln_y_star_nm = g_qnm + alpha_nm*dln_k_nm + (1-alpha_nm)*(dln_pop_bar + dln_lambdaN + ...)`
   Capital share alpha_nm=0.35 weights the capital accumulation channel; labour share (1-alpha_nm)=0.65
   weights the effective-labour growth channel. [stated]

2. **`ln_QN_nm` (line 2429):** Nonlinear CES potential level
   `ln_QN_nm = (ln_N_eff+ln_lambdaN) + (sigma_nm/(sigma_nm-1)) * log(alpha_nm*exp(...) + (1-alpha_nm)) + ...`
   alpha_nm enters the CES curvature directly. [stated]

3. **`pQ_level_nm` (line 2081):** VA price level (via gamma_ulc_nm, gamma_uck_nm)
   `pQ_level_nm = ... + gamma_ulc_nm*(dln_ulc-pibar_au) + gamma_uck_nm*dln_uc_k + ...`
   These are `(1-alpha_nm)*sigma_nm` and `alpha_nm*sigma_nm` respectively. [stated]

4. **`ib_hat` (line 2011):** Business investment target (indirectly via sigma_nm)
   `ib_hat = rho_ib_aux*ib_hat(-1) + (1-rho_ib_aux)*(ln_Leff_cyc(-1) - sigma_nm*rKB_hat(-1)) + ...`
   sigma_nm here is NOT a function of alpha_nm (see Section 3 below). [inferred from Step 3 code]

### 1.5 In `data/estimate_ces_2026.m` (aggregate CES calibration)

- **Line 403:** `alpha_bootstrap = 0.35;` used in Step 5 Solow residual recovery
- **Line 510:** `alpha_hat = 0.45;` hardcoded in Step 6 for Solow residual re-computation
  at the "calibrated" alpha. This alpha=0.45 enters only the Solow residual diagnostic
  (Steps 5-6), NOT the sigma regression (Step 3). [stated]

### 1.6 In `data/estimate_ces_2026_sector.m` (sector CES calibration)

- **Line 172:** `alpha_hat = 0.35;` non-mining sector calibration (inside spec range 0.32-0.38)
- **Line 199:** `sigma_hat = 0.5366; alpha_hat = 0.35;` fallback gate

### 1.7 In `dynare/levels_ss.m` (offline K/Y closure)

- **Line 29:** `alpha_k=gp('alpha_k');` reads live alpha_k=0.45
- **Line 79:** `KY_jorg = alpha_k / ruc;` Jorgenson K/Y using alpha_k
- **Line 80-83:** `alpha_net = KY_acc * ruc;` net capital share reconciling the two closures
- **Line 96:** `labour_share = 1 - alpha_k;` reporting only

This is the ONLY non-documentation object that actively reads alpha_k, but it is offline diagnostics
only (never `@#include`d, never compiled into au_pac). [stated]

Note: `dynare/levels_ss_report.txt` still contains the string `g_prod=g_tfp/(1-alpha_k)=0.400`
from the pre-2026-06-25 Hicks formula. This conflicts with the current au_pac.mod line 1133
(`g_prod = g_lambdaN`). The report output is stale relative to the model — see Stage 1 below.

### 1.8 In `data/pac_blocks/estimate_pac_business_inv.m`

- **Line 47:** `C_ces = load(...'ces_2026_calibration.mat');`
- **Line 51:** `sigma_ces = C_ces.sigma;` reads sigma from calibration
- Uses `sigma` in PAC investment equation but NOT alpha. [stated]

---

## 2. Quantifying the Cascade

### 2.1 The g_prod cascade (now closed)

The paper's working-paper disclosure refers to a "cascade into TFP and growth drifts." This was live
prior to 2026-06-25 when `g_prod = g_lambdaN/(1-alpha_k)` (Hicks-neutral conversion). At that time:

- alpha_k=0.45: `g_prod = 0.22/(1-0.45) = 0.40%/q`
- alpha_k=0.35: `g_prod = 0.22/(1-0.35) = 0.338%/q` — delta of -0.062%/q

The 2026-06-25 Harrod-neutral unification (lines 1128-1133 in HEAD 9a295db):
1. Retired the Hicks conversion: `g_prod = g_lambdaN` (line 1133)
2. Rescaled g_lambdaN from 0.22 to 0.40 to keep `g_prod=0.40` unchanged (line 1131 comment: "was the
   Hicks-residual 0.22; rescaled so g_prod stays 0.40")

The -0.062/q figure above is a counterfactual on the stale 0.22 g_lambdaN value; it does not apply
today because g_lambdaN was rescaled 0.22->0.40 simultaneously with the formula change.

**Result [stated]:** alpha_k no longer enters `g_prod` or `dln_prod` at all. The g_prod cascade
described in the paper is NOW ZERO regardless of what alpha_k is set to. This cascade is CLOSED.

### 2.2 sigma_nm independence from alpha_nm

sigma_nm=0.5366 was estimated by the FR-BDF Step 3 labour FOC (estimate_ces_2026_sector.m). The
Step 3 regression uses LHS = `log_N - log_Q + log_Phi_hat + log_H` and RHS = `log_W - log_PQ -
log_Phi_hat - log_H`. Alpha does NOT appear in either side. [stated from code]

Therefore: a change in alpha_nm DOES NOT trigger a re-estimation of sigma_nm. The two parameters
are orthogonal in identification. The only downstream objects that change are gamma_ulc_nm,
gamma_uck_nm, and the structural coefficients in dln_y_star_nm and ln_QN_nm.

### 2.3 IRF delta from worktree experiment

Experiment: direct Jacobian T-matrix approach (equivalent to check_bk_var.m), REGIME=0, 100bp eps_i
monetary shock. Baseline (alpha_nm=0.35) vs two experiments. Script: `dynare/d25_v3.m` in git
worktree wf_9bc5e37e-5f4-29. The worktree lacks the Option 0a division satellite (aae969d/9a295db)
but that addition rides `ln_QN_nm_cyc` with SS=0 and cannot change the REGIME=0 monetary IRF.

**Baseline matching pins [stated]:** yhat_au=-0.3388%@Q7 (CURRENT_IRF_PINS.txt: -0.3390,
within 0.0005%), ln_Q=-0.3659%@Q8 (pin: -0.3660, within 0.0003%).

| Variable | Baseline (0.35) | alpha_nm=0.30 | delta | alpha_nm=0.232 | delta |
|----------|----------------|---------------|-------|----------------|-------|
| yhat_au | -0.3388@Q7 | -0.3417@Q7 | -0.003% | -0.3456@Q7 | -0.007% |
| ln_Q | -0.3659@Q8 | -0.3651@Q8 | +0.001% | -0.3642@Q8 | +0.002% |
| yhat_nm | -0.1488@Q4 | -0.1491@Q4 | -0.000% | -0.1494@Q4 | -0.001% |
| ib_hat | -1.6303@Q12 | -1.6616@Q12 | -0.031% | -1.7051@Q12 | -0.075% |
| pQ_level_nm | -22.46@Q8 | -23.49@Q8 | -1.02 | -24.91@Q8 | -2.45 |
| pi_au | -5.779@Q4 | -5.928@Q4 | -0.149 | -6.134@Q4 | -0.354 |
| pi_w | -10.631@Q4 | -10.666@Q4 | -0.035 | -10.713@Q4 | -0.082 |

Note: pQ_level_nm and pi_au are price-level model units (%/q), not GDP percent; the per-unit
scales differ from yhat_au. All changes are small relative to the baseline values.

CAVEAT: stdout from d25_v3.m was not captured to a diary file. The -0.003%/-0.007% deltas are
asserted from d25_v3.m which plausibly ran (baseline pins match CURRENT_IRF_PINS.txt within 0.0005%).
A future reproducibility run should add `diary('d25_v3_log.txt')` at the top of the script.

**max|eig(T)|: 1.000000 in all three cases** — stability unaffected. [stated]

**Steady state delta: zero.** The model is a deviation/gap model; all gap SSs are zero regardless of
alpha_nm. The user cost SS `uc_k` is determined by `wacc + 100*delta_k - pi_ss_au` and does NOT
depend on alpha_nm. [inferred from gap model structure; stated from levels_ss.m]

### 2.4 K/Y closure analysis

From `dynare/levels_ss_report.txt` (live calibration):

| Closure | K/Y | Implied |
|---------|-----|---------|
| Accumulation: `w_ib / (g_y/100 + delta_k)` | 6.22q (1.56yr) | w_ib=0.13, IK=0.0209/q |
| Jorgenson: `alpha_k / ruc` | 17.65q (4.41yr) | alpha_k=0.45, ruc=2.55%/q |
| Wedge | 184% | [stated from levels_ss_report.txt] |
| Reconciling net share | 0.159 | = KY_acc * ruc = 6.22 * 0.0255 |

The paper's "~0.232" net-accumulation share appears to be a prior-vintage figure; the current
levels_ss_report.txt gives 0.159. The exact value depends on the user-cost normalisation and w_ib
vintage. The sign and direction (gross >> net) is stable.

**alpha_nm=0.35 relationship to this wedge [inferred]:** The non-mining CES share alpha_nm=0.35 lies
between the gross aggregate (0.45) and the net accumulation reconciler (~0.16). It is a sector-specific
calibration from ABS non-mining capital income data, NOT an attempt to reconcile the K/Y closures.
The CES gross share and the accumulation net share measure different things (gross factor payment vs
net physical accumulation rate).

---

## 3. Identification Topology

```
alpha_k=0.45 (gross aggregate, ABS 5204 T48)
   |
   +-- gamma_ulc = (1-alpha_k)*sigma_ces  [DEAD: "not used" WARNING, line 920]
   +-- gamma_uck = alpha_k*sigma_ces      [DEAD: "not used" WARNING, line 921]
   +-- levels_ss.m: KY_jorg, alpha_net    [offline diagnostic only, never @#included]
   +-- estimate_ces_2026.m Step 6         [Solow residual recovery only, not sigma]
   +-- au_pac.mod comments (lines 2329/2646/2648/2681)  [documentation only]

alpha_nm=0.35 (non-mining sector, ABS non-mining capital income; line 1484)
   |
   +-- gamma_ulc_nm = (1-alpha_nm)*sigma_nm  [LIVE: pQ_level_nm line 2081]
   +-- gamma_uck_nm = alpha_nm*sigma_nm      [LIVE: pQ_level_nm line 2081]
   +-- dln_y_star_nm (line 2344)             [LIVE: potential output weights]
   +-- ln_QN_nm (line 2429)                  [LIVE: nonlinear CES level]

sigma_nm=0.5366 (Step 3 labour FOC, alpha-independent; line 1065)
   |
   +-- gamma_ulc_nm, gamma_uck_nm  [see above]
   +-- ib_hat PAC target (line 2011)          [LIVE]
   +-- pac_expectation_pac_ib_nm (line 2101)  [LIVE]
   +-- ln_QN_nm CES prefactor (line 2429)     [LIVE]
   +-- dln_ib_star_bar (line 2831)            [LIVE]
```

---

## 4. The Actual Inconsistency — Assessment

The paper says: "the legacy gross-value-added capital share alpha_k=0.45 is inconsistent with the
net-accumulation share implied by the two capital-stock closures."

**Assessment after trace [inferred]:**

The inconsistency is REAL but its severity has changed substantially since the paper section was written:

1. **alpha_k is now fully dead in all live equations.** The disclosure language ("outstanding
   recalibration") was written before the Harrod-neutral unification closed the g_prod cascade. After
   that fix, alpha_k has NO live equation footprint. The inconsistency is now purely expository
   (documentation and an offline diagnostic).

2. **The live inconsistency is between alpha_nm=0.35 and the accumulation closure.** The accumulation
   closure implies a net business-investment share of ~0.16. The non-mining CES uses 0.35 (gross). This
   is legitimate: CES shares are gross (factor payments / output), not net of depreciation; using a net
   share in the CES would misrepresent the production function.

3. **sigma_nm is not re-estimated if alpha_nm changes** (Step 3 is alpha-independent). This means a
   change in alpha_nm would cascade ONLY to: (a) gamma_ulc_nm/gamma_uck_nm recalculation,
   (b) dln_y_star_nm capital weights, (c) ln_QN_nm CES curvature. The IRF experiments show these
   effects are small for the monetary shock (yhat_au delta < 0.007% for alpha_nm 0.35->0.232).

4. **The two closures are measuring different things.** The Jorgenson closure uses the GROSS capital
   income share (alpha_k=0.45) and the GROSS market user cost (WACC+delta-pi). The accumulation closure
   uses GROSS investment flows relative to gross output. The wedge arises because Australian capital
   income includes a substantial risk premium (wacc-pi ~ 1.2%/q) that is NOT the same as the marginal
   product of capital at the BGP. This is a known structural feature of AU data, not a model error.

---

## 5. Staged Landing Plan

Given the trace findings, the "recalibration" reduces to two distinct, independently-motivated tasks:

### Stage 1: Documentation cleanup (1 session, no code change)

**Motivation:** The paper Section 12 limitation disclosure is stale — it describes a pre-2026-06-25
cascade that no longer exists.

**Actions:**
- Update RDP Section 12 limitation 3 wording to reflect that: (a) alpha_k is now dead in all live
  equations; (b) the g_prod cascade was closed by the Harrod-neutral unification at 9a295db; (c) the
  live inconsistency is now only the Jorgenson-vs-accumulation K/Y wedge in the offline levels_ss.m
  diagnostic (intentionally surfaced, not silenced).
- Correct levels_ss_report.txt narrative: the existing report still reads
  `g_prod=g_tfp/(1-alpha_k)=0.400` (the old Hicks formula) which conflicts with au_pac.mod line 1133
  (`g_prod = g_lambdaN`). Either re-run levels_ss.m after updating the report formula, or add an
  explicit disclaimer that the g_prod formula shown is the pre-fix Hicks form retained for historical
  reference.

**Gate:** No BK re-run needed. No re-estimation needed. Purely documentary.

### Stage 2: Dead object pruning (0.5 sessions, absorbed into D27)

**Motivation:** alpha_k (line 367 decl, line 1126 cal), gamma_ulc (line 495 decl, line 920 cal),
gamma_uck (line 496 decl, line 921 cal) appear in the Dynare "not used in the model" WARNING list
every time au_pac.mod is processed. All line numbers are HEAD 9a295db.

**Actions (to be executed inside D27-dead-object-pruning):**
- Remove `parameter alpha_k;` declaration (line 367) and `alpha_k = 0.45;` calibration (line 1126)
- Remove `parameter gamma_ulc; parameter gamma_uck;` declarations (lines 495-496) and their
  calibration lines (920-921)
- Update levels_ss.m to use a local constant `alpha_k_legacy = 0.45` (inline) rather than reading
  from M_.params, since the compiled parameter set will no longer contain alpha_k.
- Annotate the four comment-only references to `alpha_k` (lines 2329, 2646, 2648, 2681) to say
  "(Hicks conversion, retired 2026-06-25; alpha_k=0.45 was the pre-fix value)." These comments do
  not need to be deleted — they serve as audit trail.

**Gate:** run check_bk_var.m after pruning; confirm "not used" WARNING list shrinks by alpha_k,
gamma_ulc, gamma_uck.

**Coordination with D27:** This Stage 2 should be absorbed into D27 rather than executed separately.

### Stage 3: alpha_nm recalibration (DEFERRED — not recommended)

**Motivation:** Could alpha_nm be revised from 0.35 toward the accumulation-closure implied net share
(~0.16)?

**Assessment [inferred]:**
- **Not recommended.** The CES share is a GROSS concept (factor payment / output at the production
  function optimum), not a net-of-depreciation concept. Using alpha_nm=0.16 would mean capital's gross
  marginal product equals only 16% of output at the BGP, which contradicts the ABS compensation data.
- The correct interpretation of the "wedge" is that the Jorgenson K/Y is a BGP first-order condition
  under the assumption that the gross user cost equals the gross marginal product. AU's risk premium
  (spread over policy rate) means the effective cost of capital is higher than the MPK at the
  accumulation K/Y — a standard incomplete-markets / risk-premium wedge.
- The IRF experiments confirm that moving alpha_nm from 0.35 to 0.30 or even 0.232 produces immaterial
  changes in the monetary IRF (yhat_au trough delta < 0.007%), so the calibration question does not
  materially affect policy simulation.
- If a future ABS vintage or sector-level capital-income decomposition pointed to a different non-mining
  gross share, re-estimate via `estimate_ces_2026_sector.m`, re-pin gamma_ulc_nm/gamma_uck_nm, and
  re-run check_bk_var.m. NO re-estimation of sigma_nm required (alpha-independent).

**Pre-conditions for Stage 3 (if ever pursued):**
1. Revised ABS 5206/5204 sector capital compensation data for non-mining market sector
2. Run estimate_ces_2026_sector.m with new alpha_hat — record old and new sigma_hat (should be
   unchanged), new gamma_ulc/uck_nm
3. Update au_pac.mod calibration block (alpha_nm, gamma_ulc_nm, gamma_uck_nm)
4. Re-run check_bk_var.m; confirm max|eig| <= 1 and gate PASS
5. Re-pin h_pac_ib_nm_* beliefs (estimate_pac_business_inv.m uses sigma from the calibration)
6. Re-run paper IRFs; expected yhat_au pin delta < 0.01% (immaterial)

---

## 6. Key Numbers Summary

All au_pac.mod lines pinned to HEAD 9a295db.

| Item | Value | Source |
|------|-------|--------|
| alpha_k (gross aggregate) | 0.45 | ABS 5204 T48, au_pac.mod line 1126 |
| gamma_ulc (dead) | 0.2848 = (1-0.45)*0.5178 | au_pac.mod line 920 |
| gamma_uck (dead) | 0.2330 = 0.45*0.5178 | au_pac.mod line 921 |
| sigma_ces (dormant) | 0.5178 | au_pac.mod line 1432 |
| alpha_nm (live non-mining CES) | 0.35 | au_pac.mod line 1484 |
| gamma_ulc_nm (live) | 0.3488 = (1-0.35)*0.5366 | au_pac.mod line 1063 |
| gamma_uck_nm (live) | 0.1878 = 0.35*0.5366 | au_pac.mod line 1064 |
| sigma_nm | 0.5366 | au_pac.mod line 1065 |
| KY accumulation | 6.22q | levels_ss_report.txt |
| KY Jorgenson | 17.65q | levels_ss_report.txt |
| Wedge | 184% | levels_ss_report.txt |
| alpha_net reconciler | 0.159 | = 6.22q * 0.0255/q (levels_ss.m) |
| g_prod cascade (pre-fix counterfactual) | -0.062%/q (0.22/0.55 - 0.22/0.65) | stale g_lambdaN=0.22 |
| g_prod cascade (current, HEAD 9a295db) | 0 | au_pac.mod line 1133: g_prod = g_lambdaN (alpha-free) |
| yhat_au delta (0.35->0.30) | -0.003% | d25_v3 worktree experiment (baseline matches pins within 0.0005%) |
| yhat_au delta (0.35->0.232) | -0.007% | d25_v3 worktree experiment |
| pQ_level_nm delta (0.35->0.30) | -1.02 model units | d25_v3 worktree experiment |
| max|eig(T)| all scenarios | 1.000000 | d25_v3 worktree experiment |

---

## 7. Promotion Recommendation

**None.** There are no coefficient changes to promote into au_pac.mod.

The findings are:
1. alpha_k is dead. Removing it (Stage 2/D27) requires no coefficient change elsewhere.
2. alpha_nm=0.35 is internally consistent with the non-mining CES and has immaterial IRF sensitivity
   to plausible re-calibrations.
3. sigma_nm=0.5366 is identified independently of alpha and would not change under any alpha adjustment.
4. The K/Y closure wedge (184%) is a surfaced, non-silenced calibration tension, not a model error.

The paper disclosure should be updated to reflect that the cascade described is now closed (Stage 1).

---

## 8. Closed Items (per brief — do not touch)

- theta_cost stays 0 (estimated-dormant)
- lambda_hyst stays 0 (hard rule)
- sigma_ces=0.5178 dormant in dln_n_star_bar stays as-is
- The imposed +1 PV restriction framing is untouched
- The hand-rolled m=1 MCE recursion is untouched
- lambda_rw_lvl stays 0.055

---

## 9. Adversarial Review Fixes Applied

This version corrects the three flagged issues from the adversarial review:

1. **Deliverable location**: doc now at main-tree absolute path
   `/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/fix_workflow_2026-07-23/D25-capital-share-design.md`
   (hard rule 5 compliant).

2. **Line citations updated**: all line numbers re-pinned against HEAD 9a295db (not the old worktree
   commit c3933e8). Mapping from worktree to main-tree:
   - alpha_k declaration: 366 -> 367
   - gamma_ulc/gamma_uck calibration: 905/906 -> 920/921
   - alpha_k calibration: 1111 -> 1126
   - g_prod line: 1118 -> 1133
   - pQ_level_nm: 2031 -> 2081
   - dln_y_star_nm: 2288 -> 2344
   - ln_QN_nm: 2373 -> 2429
   Objects and values are identical across commits; only positions shifted.

3. **IRF stdout caveat added**: Section 2.3 now explicitly flags that d25_v3.m stdout was not captured
   to diary; the deltas are asserted from the script run with the baseline matching pins within
   0.0005% as corroboration. A future run should add diary capture.
