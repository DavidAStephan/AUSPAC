<!-- model-sha1: 8e5eca8ce1626a1f44a3c8b5c117a473b3d5499f | repo-head: e675dac | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-08 -->

# Implementation workflow — cross-model comparison shortlist

Companion to `SYNTHESIS.md`. This is the execution design: what gets done, in what
order, by what orchestration, with what verification. Nothing here re-opens a §5
verdict; the owed §1.-21 riders (chi_m_cyc re-est, expected-gap instrument) are
folded into Phase 5.

## Why this order

Three constraints drive the sequencing, ahead of any promise-ranking:

1. **`au_pac.mod` is a monolith and the battery is expensive.** Structural work must
   land as packages — one package, one full §3 battery, one repin, one human commit.
   Parallelism goes into design, diagnostics, data-builds and review, never into
   concurrent `.mod` edits or concurrent gate runs (the preprocessor writes `au_pac/`
   alongside the `.mod`). Worktree-isolated agents cannot run gates at all —
   `estimation_data.mat` is gitignored and unrecoverable from git.
2. **Dependency spine.** The income package (P1) is upstream of everything on the
   household side: the fiscal transfer rule only bites once `tr_H_real_gap` reads
   `tau_G` (P1 leg b), and the stock-flow wealth accumulation (P4) reads the saving
   flow that P1's income legs recondition. The estimation pass (P5) must come after
   all structure is settled, or it runs twice.
3. **Cheap information first.** Several Tier-1 designs hinge on facts we don't have
   yet (which rate series `rho_lh` was estimated on; whether the saving-ratio weights
   are units-clean; an AU fiscal SS vector; a measured partner-demand series). All
   are read-only or data-side — get them in parallel before touching the model.

Phase order: **P0 diagnostics/data → P1 household income → P2 fiscal arithmetic →
P3 world demand → P4 stock-flow wealth → P5 estimation pass → P6 mechanical batch →
P7 RDP text.** P3 is orthogonal to P1/P2 and can be pulled forward if P1 stalls on
the principal's ruling; its data leg (P0.5) starts immediately regardless.

---

## Phase 0 — Diagnostics, provenance, data (read-only; parallel; no ruling needed)

Six independent tasks, no `.mod` mutation, runnable as one fan-out workflow today.

| # | Task | Feeds | Source finding |
|---|---|---|---|
| 0.1 | **`rho_lh` provenance hunt**: locate the `i_lh` estimation artefact; determine the rate series (outstanding-average vs new-loan SVR) and the smoothing term's significance. Verdict: *stands (doctrine)* vs *re-estimate in P5*. | P5 | monetary F1 |
| 0.2 | **FR-BDF intercept-consistency audit**: one-shot script (Python off `model_object.json` where possible) comparing theoretical CES-FOC intercepts from (alpha_nm, sigma_nm, μ) to the live `ib_hat`/`n_hat`/`piQ_hat` intercepts. Read-only; publishable either way. | RDP / possibly a new ticket | supply F1 |
| 0.3 | **Saving-ratio identity diagnostic**: `s_H_gap` vs the ABS household saving-ratio gap; validates w_sav_L/T/P and c_share_sav or catches a units seam. | P1 leg c | households F7 |
| 0.4 | **AU fiscal steady-state vector**: pull ABS 5512 (GFS), derive AU replacements for the six France-verbatim constants (w_G_ss=−1.6, tau_G_ss=0.16, w_F_ss, tau_F_ss, tau_N_ss, rho_stab_1). Disclose as calibration. | P2 | fiscal F3 |
| 0.5 | **Partner world-demand series build**: export-weighted partner import volumes (or RBA export-weighted MTP GDP) to 2026Q1; includes the market-share fold-in so the series is "demand addressed to Australia". ABS for AU trade weights, FRED for partner imports (sourcing policy). | P3 | trade F1/F2 |
| 0.6 | **Adding-up derivation note**: the Σ(propensity×income-share) homogeneity algebra across beta_cl/ct/cp, a_c_yh, a_c_w — ECB-BASE Ση=1 discipline, *imposed* not estimated (FR-BDF's "nonsensical estimates" warning); identify which coefficient becomes the residual re-derived one. | P1 leg c | households F3 |

Data acquisition (0.4, 0.5) may hit network/API blockers; agents report what they
could not fetch rather than substituting proxies silently.

**Workflow script (ready to launch):**

```js
export const meta = {
  name: 'xmodel-phase0',
  description: 'Cross-model P0: parallel read-only diagnostics, provenance and data-builds',
  phases: [{ title: 'P0 fan-out' }],
}
phase('P0 fan-out')
const COMMON = `AUSPAC repo at /Users/davidstephan/Documents/AUSPAC. Read CLAUDE.md first.
HARD RULES: read-only w.r.t. the model — never edit dynare/au_pac.mod, never run gates,
never commit. New files go under research/comparators/cross_model_comparison_2026-08-08/phase0/.
Open any new doc with the model_facts.py --stamp front matter. Cite file:line.
Mark claims [stated]/[inferred]/[assumed-absent]. Context: `
const TASKS = [
  { key: 'rho_lh',   prompt: 'Locate the estimation artefact for the mortgage rate equation i_lh (au_pac.mod:3188; rho_lh=0.7996, omega_lh=0.8829, spread_lh). Search research/, estimation scripts, results_*.txt. Determine which rate series it was estimated on (outstanding-average vs new-loan SVR) and whether the smoothing coefficient is significant. Deliver phase0/rho_lh_provenance.md with a verdict: ESTIMATE-STANDS (genuine SVR smoothing, doctrine protects it) or RE-ESTIMATE-P5 (wrong series / insignificant), with evidence.' },
  { key: 'ces_foc',  prompt: 'Supply F1 in research/comparators/cross_model_comparison_2026-08-08/supply_longrun.md: write and run a one-shot intercept-consistency audit comparing the theoretical CES-FOC intercepts implied by (alpha_nm, sigma_nm, markup mu) against the live ib_hat/n_hat/piQ_hat intercepts in the compiled model. Use python3 dynare/aux/model_facts.py and dynare/aux/model_object.json (MATLAB-free preferred). Deliver phase0/ces_intercept_audit.md + the script beside it. FR-BDF calls this cross-restriction critical for long-run convergence; report pass/fail per intercept with the algebra shown.' },
  { key: 'saving',   prompt: 'Households F7: diagnostic comparing the model s_H_gap construction (au_pac.mod:3356, weights w_sav_L/T/P, c_share_sav=0.826) against the measured ABS household saving-ratio gap over history, using data already in the repo (data/manual_data_quarterly.csv, data/ raw ABS files; builders read raw, estimators read get_series). Deliver phase0/saving_ratio_diag.md: do the weights reproduce saving-ratio movements, and is there a units seam (percent vs fraction class)? Diagnostic only — no equation change.' },
  { key: 'fiscal_ss',prompt: 'Fiscal F3: derive an Australian replacement for the fiscal satellite steady-state vector, currently France verbatim (w_G_ss=-1.6, tau_G_ss=0.16, w_F_ss=-2.8, tau_F_ss=0.026, tau_N_ss=0.00026, rho_stab_1=0.1; au_pac.mod:3221-3251 region). Source: ABS 5512 GFS (general government net financial worth, transfer share) — check data/ first, then try the ABS API recipes referenced in the repo. If the data cannot be fetched from this environment, deliver the exact series IDs and the derivation formulas so the pull is mechanical. Deliver phase0/au_fiscal_ss_vector.md with the proposed six values in model units (quarterly-GDP ratios — note w_G_ss=-1.6 quarterly = -40% annual).' },
  { key: 'wdr_data', prompt: 'Trade F1/F2: build an export-weighted partner import-volume series ("demand addressed to Australia") to 2026Q1 as a candidate ln_wdr observable. Weights: AU export shares by partner (ABS trade data). Partner import volumes: FRED (foreign data policy). Fold the market-share trend into the series per trade F2 so no share regressor is needed in ln_x_eq. Write the builder under phase0/ (do NOT touch data/build_from_manual.m or the estimation panel). Deliver phase0/wdr_observable.md: construction, weights table, the series as CSV, and a plot-free summary of its cyclical properties vs yhat_us. If partner data cannot be fetched, deliver the exact FRED codes + weight table so the pull is mechanical.' },
  { key: 'addup',    prompt: 'Households F3: pure desk derivation. Write the adding-up/homogeneity constraint across the LR income-category propensities in c_hat (au_pac.mod:2149 — beta_cl=0.0716, beta_ct, beta_cp, a_c_yh=0.419 on yh_ratio_hat, a_c_w=0.1193 on wealth_gap) in the ECB-BASE Sum(eta)=1 form (WP2315 p.15 eq.5, App B.1), using the income shares already in the model (w_sav_L/T/P; cross-check against the phase0 saving diagnostic when reasoning about shares). Decide which coefficient should be the residually re-derived one and show the algebra. IMPOSE, do not estimate (FR-BDF wp736 p.54 fn.45). Deliver phase0/adding_up_derivation.md ready for the P1 implementer.' },
]
const results = await parallel(TASKS.map(t => () =>
  agent(COMMON + t.prompt, { label: `p0:${t.key}`, phase: 'P0 fan-out' })))
return TASKS.map((t, i) => ({ task: t.key, report: results[i] }))
```

---

## Phase 1 — Household income re-plumbing (Tier 1 #1) — the package

One package, one battery, one repin, one commit. FR-BDF-update precedent
(Δlog(wages+transfers) replacing the output-gap proxy).

**Legs** (all forcing-side; `wt_H_real_gap`/`tr_H_real_gap` are outside the belief
VAR — documented seams, no h_pac regen from a/b; leg c touches `c_hat` coefficients
and therefore may trigger the Tier-3 h_pac/PV-literal legs — the sync gate is the
authority):

- **a.** Real wage-bill leg into `wt_H_real_gap` (`:3333`): built from
  `(pi_w − pi_c)/100` and `Δln_n_level` — percent-class inputs into a fraction-class
  gap, so **visible /100 bridges mandatory**. Loading estimated (speeds are
  estimated), spec per labour F1.
- **b.** `−alpha_tr_tauG·(tau_G(−1) − tau_G_ss)` into `tr_H_real_gap` (`:3338`)
  — lagged like every financing read; calibrated loading, disclosed (fiscal F2).
- **c.** Adding-up constraint imposed across the LR propensities per the P0.6
  derivation; one coefficient re-derived residually. No free estimation of the split.
- **d.** Reporting-only disposable-income bridge (share-weighted sum of the five
  income channels minus the PAYG leg) + a check that its cyclical elasticity is
  consistent with `alpha_bG_y=0.30` (fiscal F5, minimal version).

**Orchestration** (main-loop driven, sequential edits; tiered agents):
1. *Spec*: one high-effort design agent turns labour F1 + fiscal F2 + P0.3/P0.6 into
   exact equation edits (names, priors, unit bridges, estimator changes). Principal
   reviews the spec — this is the ruling point.
2. *Implement*: `impl-estimation-identification`-class agent applies edits + writes
   the loading estimator; sequential, main tree.
3. *Review*: `change-reviewer` against the spec, then an **independent** verification
   agent re-deriving the unit-class algebra of every new bridge (the 100× seam is the
   repo's repeat offender).
4. *Sign guard before the battery*: `.mod:3916` warns large income loadings sign-flip
   the monetary IRF — run the cheap monetary-IRF sign check first, fail fast.
5. *Battery*: full §3, strictly sequential (three BK gates incl. full-MCE, tier3
   sync on a clean-enough tree per its git-mutating requirement, C21, GN, repin +
   derive_nominal_pins/derive_supply_pins, C18 bands, appendix checks A/B/I,
   Check E/G sweeps). Watch the **full-MCE** gate specifically — MCE is currently the
   shallowest regime and this package deepens income feedback.
6. *Report*: pin diffs read from `CURRENT_IRF_PINS.txt` (never hardcoded), dirty
   tree, human commits.

**Exit criteria**: battery PASS ×3 regimes; monetary IRF sign preserved; pin drift
explained line-by-line; wage → consumption and fiscal-consolidation → consumption
channels demonstrably live (new IRF evidence cited to artefacts).

## Phase 2 — Fiscal satellite made arithmetic-capable (Tier 1 #2 + F3 + F4)

After P1 because leg b gave the transfer rule demand-side bite; now make the debt
arithmetic real. cp_gap → i_10y_eh → UIP is a **live seam**: battery mandatory,
watch determinacy (the chi_i10y_u ray-killer history is adjacent).

- Debt identity: `w_G = w_G(−1) + b_G` with the FR-BDF nominal-growth denominator
  correction (wp736 eq. 120); delete the 0.98 pull-back (an invisible off-model
  consolidation). `kappa_debt_fiscal` does the stabilising — FR-BDF proves speed 0.1
  suffices.
- Service leg in `b_G` on `w_G(−1)`, not `w_G_ss` (restores r−g).
- Minimal revenue side: instrument legs in `b_G` with expenditure-share weights
  (−w_c·tau_GST_gap, labour-share·tau_PAYG_gap, profit-share·tau_CIT_gap) — fiscal F4.
- AU SS vector from P0.4, disclosed as calibration (fiscal F3).

Same orchestration pattern as P1 (spec → implement → review → battery). Note the
repo's own prerequisite doc: `research/blocks/fiscal/GOVERNMENT_STAGE3_DEBT_RULE_SCOPE_2026-06-15.md`.

## Phase 3 — World demand measured (Tier 1 #3)

Orthogonal to P1/P2; data leg starts in P0.5. Measurement, not respecification:

- Map the P0.5 series to `ln_wdr` + `eps_wdr` as a new observable (varobs addition,
  panel rebuild in MANUAL mode; `prepare_estimation_data` refuses to shorten the
  panel). `ln_wdr` stays MP-exogenous (monetary bit-identity, `:1322`); do **not**
  touch `yhat_us` (belief-companion state — replacing it triggers full belief/h_pac
  regen; out of scope).
- Market-share trend arrives inside the measured series (trade F2's cheapest
  defensible version — zero equation changes).
- Optional `cn_gap` leg in `dln_x`: estimated, kept only if significant (doctrine).
- Phase-5 lesson stands: no dd migration of trending `ln_wdr` (I(2)).

Battery + repin (observables changed ⇒ estimation artefacts move).

## Phase 4 — Stock-flow wealth (Tier 1 #5)

Reads the saving flow P1 reconditioned; ECB-MC GHW/NFW template, kept in gap space:

- `fwstock_gap` AR core → linearised accumulation:
  `fwstock_gap = (1−δ_eff)·fwstock_gap(−1) + s_share·s_H_gap(−1) + revaluation leg`.
- `ih`-flow leg into the housing-wealth component of `wealth_gap` (a dwelling boom
  must raise housing wealth).
- Each new state not in the belief VAR = one more documented seam; the equity-proxy
  revaluation leg is the known thin spot (PEER-A endogenises the All Ords — out of
  scope; use the honest reduced-form and disclose).
- Interacts with, does not reopen, `kappa_nfa=0`.

Battery + repin. Consider the households F4 rent-vs-price wealth split here **only**
if the principal rules it in — it is separable and can wait for P5 evidence.

## Phase 5 — The owed estimation pass (Tier 2, one panel, one pass)

All estimation-side, no architecture. Run after P1–P4 so nothing is estimated twice.
Single-equation estimators can run as a small fan-out (they read the panel via
`get_series` and don't compile the model); adoption is doctrine-gated
(keep-only-if-significant; never impose against a significant estimate).

Items: chi_m_cyc re-est + expected-gap instrument (**owed**, §1.-21) · P1 loading
re-estimates · NAIRU re-derived PEER-B-style (wage-equation-consistent Kalman state →
`nairu_bar.mat` rebuild; labour F4/supply F4) · Δu_gap speed-limit in the wage PC
(labour F3) · alpha_lfp_u re-try, employment-growth form (labour F5) · gamma_w
constrained NKWPC re-try, disclosed zero acceptable (prices F2) · b0_c/b2_c
FR-BDF-update re-tests (households F6) · mining hurdle-rate slow smoother on the
real 10y (investment F3) · policy-rule Δu leg (monetary F4; belief rule untouched —
insulated VAR is closed, document the seam) · sigma_nm identification provenance
(investment F4b) · `rho_lh` re-estimation iff P0.1 said RE-ESTIMATE-P5, evaluated
jointly with the counter-cyclical mortgage spread (monetary F2).

One battery after the adopted subset lands; single commit.

## Phase 6 — Tier-3 mechanical batch (one battery for the lot)

alpha_CIT re-derived structurally from `uc_k_ss/(1−τ)` (+ settle tau_CIT_gap's unit
class first) · capital-gains smoothing AR in `uc_k` · WACC weights from AU financial
accounts (monetary F3; pins move — disclose) · `pcm_f` disciplined (measured or
drift tied to `pibar_us`+commodities; re-verify the `:3016` neutrality comment) ·
report-only i×NFA leg in `inc_out_gap` (⚠ `nfa_reval` unit-class trap — visible
/4-class bridge; HYBRID BK re-check; flag the `alpha_s_nfa`/M7 interaction) ·
`q_nc_rep` profitability satellite. Cheap items, but several touch live chains —
they share one battery, not zero.

## Phase 7 — RDP text (Tier 4 + §3 "ahead of family" claims)

All prose: wp736 §4.9 pinning-doctrine precedent · `eps_gprod` innovation note ·
leverage-spread family-standard note · FR-BDF multiplier footnote with the
monetary-union caveat (closes §1.-11's owed item) · RE-BASE premium-under-MCE note ·
frozen-shares forecast caveat · claim the §3 leads (DSR channel, semi-endogenous
anchor, premium synthesis, productive public capital, Divisia term, non-market
sector, GN gate, supply taxonomy). Then `build.sh` + check_paper_pins +
check_paper_dims + appendix A/B checks + Check G on added lines.

---

## Standing rules for every phase

- Agents leave the tree dirty; the human commits. One commit per phase.
- No concurrent gates; no worktree agents for anything needing the gitignored
  `.mat` panel; MATLAB runs get 600000 ms timeouts or background+poll.
- Every new cross-unit-class coupling carries a visible /100 or ×100 (or /4) bridge.
- Pins are read from `dynare/pins/CURRENT_IRF_PINS.txt`, never hardcoded.
- New docs open with a `model_facts.py --stamp`; measurements cite artefacts or are
  `[unverified]`.
- Anything parked in SYNTHESIS.md §2 "Parked" (hours buffer, services split,
  min-wage leg, admin-price satellite, PAYG wedge, trend-break dating, inventories
  term) stays parked unless the principal rules otherwise; the hours buffer (labour
  F2) is explicitly sequenced *after* P1 if ever adopted.
