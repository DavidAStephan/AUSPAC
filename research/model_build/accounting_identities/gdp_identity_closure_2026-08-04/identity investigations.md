# Handoff prompt — identity investigations: the follow-ups from the content-class split

Paste everything below the line into a fresh session.

---

## The task

I'm working on AUSPAC (read `CLAUDE.md` first). The requirement, unchanged: **an identity in
simulation — ΔGDP-E ≡ ΔGDP-P, shock by shock, horizon by horizon.**

The last session did not build anything. It **interrogated the identity table** and re-split the
wedge by content class, and the result changed the worklist: two of the three items everyone
thought were open are mis-sized or closed, a third block nobody was looking at turns out to
dominate, and a term that is a pure normalisation is worth a quarter of the census. Your job is
the follow-up list at §4 — most of which is *adjudication*, not construction.

Read in this order:

1. **`research/model_build/accounting_identities/gdp_identity_closure_2026-08-04/FINDINGS_table_interrogation.md`** — the
   measurement record. Everything below is a compression of it.
2. `SPEC.md` §6 (the same, in the implementation record's voice); §5a–§5d for Stages M and N.
3. `research/open project issues.md` — the register, for **rulings only, never for values**.

State: tree **clean**, last commit `47d18d34`, `au_pac.mod sha1=0e53efd5…`, dims
**419 endo / 93 exo / 693 param**. The whole `research/model_build/accounting_identities/gdp_identity_closure_2026-08-04/` folder
is gitignored and on disk only.

**⚠ SCOPE, RESTATED AND STILL BINDING: I care about the ACCOUNTING ONLY.**
- Do **not** benchmark against ABS data. That is not the test.
- **I do not care about the standard deviation of anything.** Not `std(yhat_au)`, not
  `std(sd_gap)`, not variance shares, not shock `stderr`s. If `sd_gap_decomp.m`'s M1 assert
  needs re-pinning, re-pin it and say "re-pinned", nothing more.

## 1. The instrument you have inherited

`probe_table_interrogation.m` → `table_interrogation.txt`, one compile. It re-splits the raw
per-period wedge `dW` by **content class** instead of by mechanism, because G1 mixes content
that *can* be routed with content that *cannot*:

| bucket | what it is | census mean, as % of `max|yhat_au|` |
|---|---|---|
| **UNROUTED-VA** | mining+dwellings+agric content of uncovered demand **+ G3a + G3b** | **8.7** (median 7.0) |
| **LEAK** | import+product-tax content **+ G2 + G2b** | 13.7 |
| **BASIS** | the `s_m`/`s_n` closure rescale | 2.7 |
| **RECON** | G4+G5+G6 | 0.0 |
| — | live headline `WORST%` | 13.4 (median 8.9) |

The four sum to `dW` exactly. Three asserts make a transcription error impossible to hide: the
filtered G groups must reproduce `sd_gap` (<1e-8, all 76 shocks), the content re-split must
reproduce G1 (<1e-10), the buckets must reproduce `dW` (<1e-12). **Reuse it. Do not re-derive
the G algebra by hand** — it has been mis-transcribed five times in this programme and every
time the asserts caught it.

Per-dollar content partition it establishes (the numbers the whole worklist now turns on):

| leg | U=1−m−n | mining | dwellings | agric | leak | basis |
|---|---|---|---|---|---|---|
| c non-rent | 0.2876 | 0.0123 | **0.0000** | **0.0235** | 0.2816 | −0.0298 |
| c rent | 0.8543 | 0.0029 | 0.8115 | 0.0006 | 0.0402 | −0.0010 |
| ib | 0.3532 | 0.0248 | 0.0000 | 0.0121 | 0.3234 | −0.0071 |
| x other | 0.2799 | **0.0597** | 0.0208 | 0.0324 | 0.1854 | −0.0185 |
| x resource | 0.8170 | 0.7351 | 0.0000 | 0.0012 | 0.0829 | −0.0022 |

## 2. What is now CLOSED — do not re-chase

- **`eps_iv`.** `iv_gap` is 83.6× its wedge and appears in **no** G row: it cancels exactly, as
  §5a ruled. The wedge is wholly *induced* (impact `dln_c` −0.146 pp, `dln_m` −0.077 pp) and
  carries the ordinary content-vs-import residual. Nothing owed.
- **The ten no-output shocks.** Nine are **bitwise zero** in `yhat_au`/`sd_gap`/`D`/`ln_Q_E`;
  `eps_v` is 6e-21. All have `max|R(:,j)|=1` and move 1–6 endos, so none is a dead shock.
- **The collinearity hypothesis.** Max off-diagonal |cos| over the whole-model shape basis is
  0.9946; **zero** exactly-collinear pairs. No two shocks are the same shock rescaled.
- **`WORST%` is a function of demand COMPOSITION alone** — not size, not origin, and (when both
  maxima share a horizon) not persistence. This is why apparent clusters exist at all.
- **The inverted-ordering puzzle from the previous handoff.** `0.4109` is the *average*
  consumption dollar; the model routes the **non-rent** dollar, U = **0.2876 < ib 0.3532**. No
  persistence story is needed. (The *magnitude* is still owed — §4.6.)
- **Dwellings-via-consumption is not a hole.** `dw_cnr = 0.000000`; the entire 0.1766 sits on
  the rent dollar, whose driver is the dwelling *stock* (`dln_k_dw_use`, which moves 0.019×
  `dln_c`). Net dwellings bucket on `eps_c` = **0.1%** of `max|yhat_au|`; census mean 1.3%.
  ⚠ this rests on one [inferred] step — see §4.2, which is a cheap falsifier and should be run
  before the removal is treated as final.

## 3. The three findings that reshaped the list

**(i) The unrouted block that bites on domestic demand is AGRICULTURE, not dwellings.** At
`eps_c`'s wedge peak the unrouted-VA bucket (+0.0317 pp of a +0.0568 pp wedge) splits
**agriculture 65% / mining 34% / dwellings 0.6%**, because `ag_cnr = 0.0235` against
`mn_cnr = 0.0123` and `dw_cnr = 0`. `w_c·ag_cnr = 0.0129` of GDP is unrouted *completely*:
`yhat_ag_gap` (`au_pac.mod:3644`) is a pure AR(1) in `eps_ag`, acyclical by construction, with
no demand term of any kind. This is SPEC §5d's farm→domestic-absorption item arriving from the
opposite direction, independently, and agreeing.

**(ii) Mining-via-exports is 6.8× smaller than quoted AND architecturally blocked.** Under
`eps_x`, `dln_x_res_use` is **identically zero** — Stage G made resource exports
supply-determined, so an export-*demand* shock moves only the `xoth` leg. The marginal
coefficient is `w_x·mn_xoth = 0.0149`, not the average `w_x·mn_x = 0.1015`. And `q_m_gap`
(`au_pac.mod:3306`) has no export-demand and no domestic-demand term at all, so routing demand
*into* mining VA reverses Stage G's causality.

**(iii) The closure rescale is worth 0.24 of the average wedge and 46% of `eps_c`'s.** `BASIS`
enters `eps_c`'s peak at −0.0261 pp against a +0.0568 pp wedge — the `s_m`/`s_n` rescale
*shrinks* the wedge by nearly half. It is a deliberate nominal-vs-chain-volume reconciliation
and cannot simply be zeroed (that breaks `Σ w_j m_j = w_qn_nm`), but it is a **normalisation,
not a missing channel**, and it had never been measured. Same class of caveat as `theta_E`.

## 4. The follow-ups — this is the worklist

Ordered by what I think matters. **Where I give a mechanism it is a lead, not a conclusion;
confirm or kill it before building on it.**

### 4.1 ⚠ THE FRAMING QUESTION, and I want it answered before anything is built

Three VA blocks are unrouted: mining 0.1180, dwellings 0.0928, agriculture 0.0213 — 0.2321 of
GVA. The last session found that in **all three** cases the block is unrouted because it is
genuinely **supply-determined**: mining by commodity prices and world demand, dwellings by a
predetermined capital stock, agriculture by rainfall. Routing demand into them would be
economically wrong even though it closes the accounting.

**So the hypothesis to test is that the absorber for a supply-determined VA block belongs on
the EXPENDITURE side, not the production side.** Stage M is already exactly that — `iv_ag`
books an unsold harvest as an inventory position rather than making farm output cyclical — and
Stage N is its capacity-side mirror through exports. If that generalises, the remaining work is
*inventory and trade positions*, not demand feeds, and the `beta_dw_c`-style demand term is the
wrong template.

Test it, don't adopt it. Specifically: does the generalisation survive for **mining** (which
has no inventory leg at all) and for **dwellings** (a service, which cannot have one)? If it
does not generalise, say so and say what the alternative is. **A negative answer here is worth
more than a Stage O built on the wrong template.**

### 4.2 Falsify `dw_cnr = 0` at source — cheap, and a whole worklist item rests on it

An entire item was removed from the worklist on the strength of `dw_cnr = 0.000000` in
`data/io_bridge_coefficients.csv`. The reasoning: `con = @(D,M,grp) sum(B(grp+1,:)*D)/(sum(D)+sum(M))`
(`data/build_io_bridge.m:245`) uses the **total-requirements** matrix, so an exact zero means
the dwellings/real-estate group has essentially no intermediate sales into any other product.

That is plausible for "ownership of dwellings" and **implausible for real-estate services**,
which `DWELL_CODES` also contains — and the CSV is internally odd about it: `dw_xoth = 0.0208`
and `dw_g = 0.000516` are nonzero while `dw_cnr`, `dw_ibx`, `dw_ih_io`, `dw_gi_io` and
`dw_xres` are all exactly zero. Either those nonzeros are direct final purchases (consistent) or
the bridge is dropping indirect dwellings content somewhere (a defect).

**Check `B(dwell_pos, :)` directly** — row sums off the dwellings columns. It is one small
MATLAB script against the same workbook `build_io_bridge.m` reads. Two outcomes, both useful:
confirmed ⇒ the dwellings removal is final and `dw_c = 0.1766` should carry a comment saying it
is an average that must never be used marginally; refuted ⇒ the content basis has a defect and
§3(i)'s 65/34/0.6 split is wrong.

### 4.3 Agriculture ↔ domestic food demand — the largest structural item, and it is TWO directions

SPEC §5d quantified it one way (43.7% of agriculture VA reaches final demand through
consumption, and there is no farm→consumption channel). §3(i) quantified it the other way
(2.35% of every non-rent consumption dollar is farm VA, unrouted). **These are the same missing
link and they are not the same equation**, and no session has yet said which direction the model
needs:

- **production → expenditure** (`eps_y_ag`, WORST 93.6%, FLOOR **82.2%**, dominant term
  `AGRva −0.0043`): farm potential rises, farm VA enters GDP-P, nothing on the expenditure side
  moves. §5d ruled the price→real-income→consumption route is the *right* channel here because
  `eps_y_ag` is permanent and therefore has quarters. Not built.
- **expenditure → production** (the agriculture content of every consumption-led shock): domestic
  food demand rises, farm VA does not follow because `yhat_ag_gap` is acyclical.

⚠ **`chi_ivag = 1` is a load-bearing interaction.** SPEC §5a is explicit: `chi_ivag = 1` is
correct *only because* no farm→demand channel exists, so nothing is double-counted. **If you
build either direction, `chi_ivag` must come down by the share the new channel absorbs**
(`ag_absorption_probe.txt`: 64.3% intermediate use by food manufacturing, 12.6% household
consumption, 19.7% raw exports — and §5d corrects the export reading: 23.4% direct farm-product
exports + 17.0% processed food inside `xoth`). Get this wrong and Stage M silently double-counts.

⚠ And the **acyclicality** of `yhat_ag_gap` is a modelling claim, not an oversight. Australian
farm output really is weather-driven. Adding a `beta_ag_c`-style demand term to make the
accounting close would be imposing a stylised fact against the model's own characterisation —
see the standing rule. §4.1 is the question that decides whether that is the right instrument
at all.

### 4.4 The product-tax row — the floor may be understated, and by a knowable amount

The `LEAK` bucket is labelled "avoidable", because in principle an import equation can reproduce
it. But it is **import + net product taxes**, and `ln_Q` has no product-tax row at all: the model
writes GDP = Σ GVA (+ inventories), so the tax content of a demand dollar can never be absorbed
by anything.

Measured: basket-weighted leak **0.2440** against the model's `w_m = 0.2300`, so **0.0140** of
every demand dollar is tax content plus import-content mismatch that no import equation can
reach. Two questions:

1. **Split it.** How much of 0.0140 is net product taxes and how much is a genuine import-content
   mismatch? The CSV publishes them lumped (`leak_*` is a residual). The workbook has the rows.
2. **If it is mostly tax, the floor is not 8.7% — it is higher**, and part of what is currently
   filed as import-block work is unreachable without a product-tax term in `ln_Q`. Say by how
   much before anyone budgets Stage L against a floor of 8.7.

⚠ Tax rates differ enormously by leg (GST on consumption, ~zero on exports), so **do not
pro-rate**. Type it per leg from the workbook or say it cannot be typed.

### 4.5 The metric ruling I now need: the buckets OFFSET

`FLOOR% ≥ WORST%` for **26 of 76** shocks. Mean |bucket|/|sd_gap| at the peak: LEAK **1.04**,
UNROUTED-VA 0.69, BASIS 0.24. So **a model with a worse import block can post a lower
`WORST%`**, and `FLOOR%` is *not* a lower bound on the achievable headline — it is the size of
the wedge that no import-side work can touch.

This is the same pathology Phase 4's `FREE%` was built for, one level down, and it now bites in
a way that affects what "improvement" means. Stage N was already kept on a split verdict
(accounting improved, headline worsened). **I want a stated rule for which object governs when
they disagree**, argued rather than asserted, and written into the register as a ruling. Candidates:
the raw wedge `D`; the sum of |buckets| rather than the net; `FREE%`; something else. Whatever it
is, it must be one that cannot be improved by a damping knob or by an offsetting error.

### 4.6 The magnitude gap in the composition story

Composition explains the *ordering* of the clusters (`U_ib 0.3532 / U_cnr 0.2876 = 1.23`) but
not the *magnitude* (observed 21/9.2 = **2.3**). The ~19–22% group is a 40/35
consumption/investment mix peaking 7–13 quarters out, against a pure-consumption group peaking
at h=0, so the import absorber has had time to move in one case and not the other. **That is a
lead, not a finding.** The instrument prints the composition at the wedge peak; extend it to
print the ratio at *matched* horizons and see whether the residual 2.3/1.23 = 1.9 is the
absorber's timing or something else.

### 4.7 Stage L keeps its priority, now with an attribution

All five price/wage outliers are **leak-dominated by 2.5–5× over their floor**:

| shock | WORST% | FLOOR% | LEAK% |
|---|---|---|---|
| `eps_wnmk` | 83.0 | 19.2 | **96.0** |
| `eps_pg` | 72.7 | 16.9 | **83.2** |
| `eps_w` | 43.4 | 16.5 | **57.0** |
| `eps_pdw` | 46.1 | 6.3 | **43.6** |
| `eps_pQ_nm` | 32.8 | 15.2 | **44.6** |

So a fix inside the import block can in principle take them most of the way — which the
`G1-LED`/`G2-LED` labels never established (they split this set two ways; the content split does
not). Scope is unchanged from SPEC §4w(i): a shadow EC recursion per import twin, ≈6 new state
variables, `probe_price_cluster.m` is the harness, 21 configurations off one compile.

⚠ `phi_msub` is **monotone** on the census (0 → 16.70 … 1.00 → 9.82). No interior optimum. Do
not re-run that grid and do not propose a scaled `phi_msub`.

### 4.8 Hygiene: a label that is wrong on 64 of 76 shocks

`dynare/diagnostics/sd_gap_irf_decomp.m:518` hardcodes `'content G1-LED (exports)'` onto every
G1-dominant shock. The census applies it to **64 of 76**, including `eps_c`, `eps_DSR`, `eps_dep`
and `eps_iv`, whose export leg does not move at all (composition x = 0.00). The code's
justification is a *per-dollar* fact ("uncovered content per export dollar is 0.625, worst of any
component") promoted to a *per-shock* claim — the falsifiable-comment class. The worklist
grouping it emits is therefore misleading: it files the five pure-consumption shocks under
"exports".

Fix: label from the leg that actually moves. `probe_table_interrogation.m` already computes the
sign-normalised composition vector; lift it. Cheap, and it makes the census's own worklist honest.

## 5. Tools

All in `research/model_build/accounting_identities/gdp_identity_closure_2026-08-04/`. **Every candidate mechanism carries a disable
switch that reproduces the prior model bit-identically**, so a whole design space is measurable
off ONE compile.

| file | what it does |
|---|---|
| **`probe_table_interrogation.m`** | **the content-class split, the floor, the composition test, Q3/Q4/Q5 — start here** |
| `probe_identity_table.m` | the headline table (+ raw `D` as a 4th column) |
| `probe_free_metric.m` | the WORST%-vs-FREE% levels probe |
| `probe_ag_disposition.m` | where agriculture VA lands in final demand (closes to 4e-09) |
| `probe_closure_attrib.m` | term-by-term attribution of the closure sum |
| `probe_price_cluster.m` | 21 import-block configurations, one compile |
| `probe_leontief_basis.m`, `probe_corrected_bridge.m` | the Phase 1 bridge diagnosis + Table 17 falsifier |
| `derive_phase1_pins.m` | reads the CSV at run time, re-derives `s_m`/`s_n`, asserts closure at 1e-12 |
| `probe_ag_absorption.m` | ⚠ farm GROSS OUTPUT disposition — **wrong object** for the identity |
| `sweep_identity_levers.m` | ⚠ its `phi_iad_ig` row is INVALID (derived-parameter trap) |

Invocation (note the absolute-path form — a relative `-sd dynare` fails if the shell CWD has moved):

    matlab -sd /Users/davidstephan/Documents/AUSPAC/dynare -batch \
      "addpath('../research/model_build/accounting_identities/gdp_identity_closure_2026-08-04'); probe_table_interrogation"

REGIME=0 is purely backward, so `resol()` **cannot** re-solve after `set_param_value` (dies in
`stochastic_solvers` on `dr.eigval`). Build the transition from the dynamic Jacobian,
`T = -J0\Jm1`, exactly as `gates/check_bk_var.m:33-43` does.

⚠ **DERIVED-PARAMETER TRAP.** `N_iad_*`, `w_iad_*`, `s_iad_*`, `om_iad_*`, `phi_mcapex_dom`,
`phi_mcapex_nmk` are DERIVED in the `.mod` parameter block. `set_param_value` on an upstream `mu`
(or `chi_mcapex`, `phi_iad_ig`) does **not** re-derive them — the sweep then measures a model
where nothing moved. Reuse `setiad()`/`setva()` in `sweep_stage_j.m`.

## 6. Live switches (all verified bit-identical at their disable value)

`phi_cap_rec` 1/0 (Stage A `ln_Q_E` mirror) · `phi_sup_rec` 1/0 (Stage E) · `phi_msub` 1/0
(Stage F) · `chi_xsup` 1/0 (Stage G) · `chi_csup` 1/0 (Stage H) · `chi_xag` 1/0 (Stage I) ·
`chi_mcapex` 1/0 (Stage J) · `chi_iad_ih` 1.464597/1 (Stage K) · `phi_iad_ig` 1/0 ·
`chi_ivag` 1/0 (Stage M, farm inventory, EXPENDITURE SIDE ONLY — see §4.3) ·
`chi_xagcap` 1/0 (Stage N) · `eta_xag` 1.0 (identity value 4.19, deliberately NOT imposed) ·
`theta_E` 0.1 ⚠ **NOT A LEVER — do not touch it.**

⚠ **`chi_xagcap` remains an open judgment call.** Stage N cuts the raw wedge 15.6% and improves
FREE% (56.6 → 53.0) but worsens WORST% (84.1 → 93.6) because the denominator falls faster. Kept
on the accounting; `chi_xagcap = 0` reverses it exactly. **§4.5's ruling should settle this too.**

## 7. Standing constraints

- **Never commit, push, branch or stash unless I ask.** Leave the tree dirty and report.
- Never run two Dynare-compiling scripts concurrently — they share `dynare/au_pac/`.
- ⚠ **After any change to an accumulator's driver or coefficient, check that BOTH
  `sd_gap_decomp.m` AND `sd_gap_irf_decomp.m` were updated.** The (B)/(C)/(D)/M3 asserts have
  caught this **five** times.
- ⚠ **THE CLOSURE IS TRANSCRIBED IN THREE PLACES**: `aux/check_weight_closure.py`,
  `gates/check_identities.m` (its own independent copy), and any sweep's `closure()`.
- `drift_ok` in `gates/check_bk.m` is a two-sided tripwire against a pinned measured root, not a
  veto. Determinacy is `bk_ok` (`n_exp == nsfwrd`), holding to `max|eig| ≈ 1.1183`. Pins
  **R2 = 1.090163**, **R1 = 2.216602**. **Never widen `EIG_DRIFT_TOL`.**
- **Check H (h)** is a text hash over the two demand-accumulator RHS. Re-pin deliberately with
  `--print-eq-hashes`; confirm **(a)/(b)** still pass — those are the substantive tests.
- **Type the `*res`/`*ag` content legs, derive the `*nr`/`*oth` legs as residuals.**
- ⚠ `export_model_object.m` refuses to run if `au_pac.mod` is newer than `+au_pac/driver.m`, or
  if the last compile was at a non-default REGIME. Recompile at REGIME=0 first.
- Two invocation bugs, same class (missing `gates/` on the path since the 2026-07-27 restructure):

      matlab -batch "addpath('dynare'); addpath('dynare/gates'); check_gn_residuals"
      matlab -batch "addpath('dynare'); addpath('dynare/gates'); addpath('dynare/diagnostics'); run('research/model_build/programmes/fix_workflow_2026-07-23/C21_fragility_register_run.m')"

- ⚠ **A report on disk is not proof the run happened.** `sd_gap_irf_decomp_report.txt` was found
  last session stamped `56128dfe…` — an uncommitted mid-Stage-N state — while the handoff listed
  it as passing at `47d18d34`. It is `.gitignore`d, so it is a working artefact rather than
  committed evidence, and it has been regenerated at the live model. **Check the sha1 stamp on
  any `_report.txt` you are about to trust.**

## 8. Gate battery (register §3), ALL PASS at `47d18d34`

`check_bk_var` · `check_bk` REGIME=2 · `check_bk` REGIME=1 · `check_identities` · `check_nl` ·
`check_weight_closure.py` 10/10 · `check_structural_claims.py` · `find_dead_names.py` 0/0/0 ·
`check_gn_residuals` 1.11e-16 · `check_tier3_sync.sh` 11/11 · C21 (5 PASS / 3 FAIL both arms, all
eight verdicts unchanged) · `repin_irf` + `derive_nominal_pins` 4/4 + `derive_supply_pins` ·
`irf_uncertainty_bands` p59.0 inside the band · Check F 0 mismatches · paper builds ·
`sd_gap_decomp` · `sd_gap_irf_decomp` (regenerated at `0e53efd5…`; its WORST% column agrees
digit-for-digit with the independent transcription in `probe_table_interrogation.m`).

## 9. Closed — do not re-litigate

- Everything in §2 above.
- **The I-O bridge basis.** Table 7 is the industry×industry inverse of Table 5 and reproduces
  `inv(I−A)` from Table 5's own flows to 1.19e-06. The builder closes to 6e-09 product-by-product
  and **asserts** it. The ABS data are sound. (§4.2 is a question about one *row*, not about the
  basis.)
- **`s_m` is no longer a fudge** (0.9854 → 1.0040); the residual is the nominal-vs-chain-volume
  basis of the 0.583 target itself. Stage K is not exposed to the old bridge defect.
- **The Phase 1 census regression is explained and was not reverted** (§4y).
- **`iv_gap` in `ln_Q` is NOT the defect** (§5a).
- **The farm price→income→consumption channel cannot fix `eps_ag`** (wedge peaks at h=0). It IS
  the right channel for `eps_y_ag`, which is permanent. Do not re-refute it — the refutation was
  shock-specific.
- Register §5: `theta_cost=0`, `lambda_hyst=0`, `kappa_nfa=0`, `beta_s_tot=0.0003`, `b_fill_n=0`,
  `a_to_stamp=1.50`, the imposed +1 PV restriction, the insulated belief VAR, the hand-rolled m=1
  MCE recursion. `alpha_c_r=0` is load-bearing.
